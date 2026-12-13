--!strict
-- Careers (Milestone 9; docs/gameplay/MILESTONE_9_PLAN.md): skill levels, training courses and
-- certifications. The rules are pure and Lune-tested (Util/SkillLevels, Config/Qualifications,
-- Util/Qualifications, Config/CareerCenters); this is the server's part.
--
--   * Skill levels (9.1): worked out from saved skill XP. After each finished job (JobService's
--     confirmed completion, once per job) a skill that went up a level is announced.
--   * Training (9.2): a ProximityPrompt at each open center's Training desk opens its courses. A
--     course counts the next qualifying finished assignments (Util/Qualifications.recordJob);
--     other jobs are done and paid as usual. Progress is saved (Training) and kept between
--     sessions. Free; can be dropped any time, from the desk or the Skills app.
--   * Certification (9.3): the Certification desk checks the requirements and issues a permanent
--     certificate.
--
-- Every action is checked here: the player must be loaded and, to enrol or be certified, standing
-- at the desk. Nothing here gives or takes cash, XP, skill XP or stars, or opens or closes a job.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CareerCenters = require(ReplicatedStorage.Shared.Config.CareerCenters)
local QualConfig = require(ReplicatedStorage.Shared.Config.Qualifications)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Net = require(ReplicatedStorage.Shared.Net)
local Qualifications = require(ReplicatedStorage.Shared.Util.Qualifications)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local AchievementService = require(script.Parent.AchievementService)
local JobService = require(script.Parent.JobService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProfessionalService = require(script.Parent.ProfessionalService)

local CareerService = {}

local DESK_REACH = 14 -- studs from the desk to enrol or be certified (the prompt shows at 8)

type Desk = { center: CareerCenters.Center, kind: string, part: BasePart }
local desks: { Desk } = {}
local open: { [Player]: Desk } = {} -- the desk sheet each player has open

local skillById: { [string]: any } = {}
for _, s in Skills.LIST do
	skillById[s.id] = s
end

local function skillLabel(id: string): string
	local s = skillById[id]
	return if s then `{s.icon} {s.name}` else id
end

local function skillName(id: string): string
	local s = skillById[id]
	return if s then s.name else id
end

local function levelOf(data: any, skill: string): number
	return SkillLevels.ofSkill(data, skill)
end

local function toast(player: Player, text: string)
	Net.event("CareerUpdate"):FireClient(player, "Toast", text)
end

-- What a desk shows this player: every course or certification the center offers and where the
-- player stands with it.
local function deskView(data: any, desk: Desk): { [string]: any }
	local rows = {}
	local activeId, activeJobs = Qualifications.active(data, QualConfig.courseById)
	if desk.kind == "Training" then
		for _, course in QualConfig.coursesAt(desk.center.id) do
			local level = levelOf(data, course.skill)
			local ok, reason = Qualifications.canEnroll(data, course, level, QualConfig.courseById)
			local state, text
			if reason == "Trained" then
				state, text = "Done", "Finished. Trained for good."
			elseif reason == "Active" then
				state, text = "Active", `In progress: {activeJobs} of {course.jobs} assignments`
			elseif ok then
				state, text =
					"Open", `Ready · the next {course.jobs} assignments at {course.minPercent}% or better`
			elseif reason == "Busy" then
				state, text = "Busy", "One course at a time: finish or drop yours first"
			else
				state, text =
					"Locked",
					`Needs {skillName(course.skill)} level {course.skillLevel} (you're level {level})`
			end
			table.insert(rows, {
				id = course.id,
				skill = course.skill,
				label = skillLabel(course.skill),
				name = course.name,
				state = state,
				text = text,
			})
		end
	else
		for _, cert in QualConfig.certificationsAt(desk.center.id) do
			local level = levelOf(data, cert.skill)
			local ok, reason = Qualifications.canCertify(data, cert, level, QualConfig.courseById)
			table.insert(rows, {
				id = cert.id,
				skill = cert.skill,
				label = skillLabel(cert.skill),
				name = cert.name,
				state = if reason == "Certified" then "Done" elseif ok then "Open" else "Locked",
				checks = Qualifications.certChecks(data, cert, level, QualConfig.courseById),
			})
		end
	end
	local active = if activeId then QualConfig.courseById[activeId] else nil
	return {
		kind = desk.kind,
		center = desk.center.name,
		title = if desk.kind == "Training" then "Training Center" else "Certification Office",
		active = if active
			then { id = active.id, name = active.name, jobs = activeJobs, of = active.jobs }
			else nil,
		rows = rows,
	}
end

local function sendDesk(player: Player, desk: Desk)
	local data = PlayerDataService.get(player)
	if data then
		Net.event("CareerUpdate"):FireClient(player, "Desk", deskView(data, desk))
	end
end

local function nearDesk(player: Player, desk: Desk?): boolean
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return desk ~= nil and root ~= nil and (root.Position - desk.part.Position).Magnitude <= DESK_REACH
end

-- After any change: the open desk sheet and the Skills app.
local function refresh(player: Player)
	local desk = open[player]
	if desk and nearDesk(player, desk) then
		sendDesk(player, desk)
	elseif desk then
		open[player] = nil -- walked off: a job finished elsewhere doesn't pop the sheet up
	end
	ProfessionalService.send(player)
end

local function enroll(player: Player, courseId: unknown)
	local desk = open[player]
	local course = if type(courseId) == "string" then QualConfig.courseById[courseId] else nil
	if
		not course
		or not desk
		or desk.kind ~= "Training"
		or course.center ~= desk.center.id
		or not nearDesk(player, desk)
	then
		return
	end
	local started = false
	PlayerDataService.update(player, function(data)
		local ok = Qualifications.canEnroll(data, course, levelOf(data, course.skill), QualConfig.courseById)
		if ok then
			Qualifications.enroll(data, course)
			started = true
		end
	end)
	if started then
		toast(player, `Course started: {course.name}`)
		print(`[Career] {player.Name} started {course.id}`)
	end
	refresh(player)
end

local function drop(player: Player)
	local dropped: string? = nil
	PlayerDataService.update(player, function(data)
		local id = Qualifications.active(data, QualConfig.courseById)
		if id then
			Qualifications.drop(data)
			dropped = id
		end
	end)
	if dropped then
		toast(player, `Course dropped: {QualConfig.courseById[dropped].name}`)
		print(`[Career] {player.Name} dropped {dropped}`)
	end
	refresh(player)
end

local function certify(player: Player, certId: unknown)
	local desk = open[player]
	local cert = if type(certId) == "string" then QualConfig.certificationById[certId] else nil
	if
		not cert
		or not desk
		or desk.kind ~= "Certification"
		or cert.center ~= desk.center.id
		or not nearDesk(player, desk)
	then
		return
	end
	local issued = false
	PlayerDataService.update(player, function(data)
		local ok = Qualifications.canCertify(data, cert, levelOf(data, cert.skill), QualConfig.courseById)
		if ok then
			Qualifications.certify(data, cert, os.time())
			issued = true
		end
	end)
	if issued then
		Net.event("CareerUpdate")
			:FireClient(player, "Certified", { id = cert.id, name = cert.name, skill = cert.skill })
		print(`[Career] {player.Name} certified {cert.id}`)
		AchievementService.check(player)
		CareerService.certificatesChanged()
	end
	refresh(player)
end

-- A finished job: skill level-ups, then the course in progress.
local function onJob(player: Player, info: { [string]: any })
	local data = PlayerDataService.get(player)
	if not data or type(info.skills) ~= "table" then
		return
	end
	local after, before = {}, {}
	for id, gained in info.skills do
		local total = (data :: any).SkillXP[id]
		if type(total) == "number" and type(gained) == "number" then
			after[id] = total
			before[id] = math.max(0, total - gained)
		end
	end
	local raised = SkillLevels.raised(before, after)
	for _, r in raised do
		toast(player, `{skillLabel(r.id)} is now level {r.to}`)
	end

	local result: string?, jobs, courseId: string? = nil, 0, nil
	PlayerDataService.update(player, function(d)
		courseId = Qualifications.active(d, QualConfig.courseById)
		result, jobs = Qualifications.recordJob(d, info, os.time(), QualConfig.courseById)
	end)
	if result and courseId then
		local course = QualConfig.courseById[courseId]
		if result == "Finished" then
			toast(player, `Course complete: you're trained in {skillName(course.skill)}`)
			print(`[Career] {player.Name} finished {course.id}`)
		else
			toast(player, `{course.name}: {jobs} of {course.jobs} assignments`)
		end
	end
	if #raised > 0 or result == "Finished" then
		AchievementService.check(player) -- Skilled, Expert, a first course
	end
	if result then
		refresh(player)
	end
end

-- (9.3) Called when anyone in the server is newly certified; the certificate wall listens.
local certificateCallbacks: { () -> () } = {}
function CareerService.certificatesChanged()
	for _, callback in certificateCallbacks do
		task.spawn(callback)
	end
end
function CareerService.onCertificatesChanged(callback: () -> ())
	table.insert(certificateCallbacks, callback)
end

-- Finds the open centers' desks in the world and puts a prompt on each.
local function setUpDesks()
	for _, center in CareerCenters.open() do
		for kind, service in center.desks do
			for _, part in Workspace:GetDescendants() do
				if
					part:IsA("BasePart")
					and part.Name == "ServicePoint"
					and part:GetAttribute("PlaceId") == center.place
					and part:GetAttribute("Service") == service
				then
					local desk: Desk = { center = center, kind = kind, part = part }
					table.insert(desks, desk)
					local attachment = Instance.new("Attachment")
					attachment.Name = "CareerPrompt"
					attachment.Parent = part
					local prompt = Instance.new("ProximityPrompt")
					prompt.ActionText = if kind == "Training" then "Training courses" else "Get certified"
					prompt.ObjectText = if kind == "Training"
						then "Training Center"
						else "Certification Office"
					prompt.MaxActivationDistance = 8
					prompt.RequiresLineOfSight = false
					prompt.Parent = attachment
					prompt.Triggered:Connect(function(player)
						open[player] = desk
						sendDesk(player, desk)
					end)
				end
			end
		end
	end
	print(`[Career] {#desks} desks ready`)
end

-- Studio testing (DevService): takes the player to a desk ("Training" or "Certification") and
-- opens it, as the prompt does.
function CareerService.devOpen(player: Player, kind: string): boolean
	for _, desk in desks do
		if desk.kind == kind then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				root.CFrame = CFrame.new(desk.part.Position + Vector3.new(0, 1, 0))
			end
			open[player] = desk
			sendDesk(player, desk)
			return true
		end
	end
	return false
end

function CareerService.Start()
	setUpDesks()
	JobService.onCompleted(onJob)
	local limiter = RateLimiter.new(6, 0.5)
	Net.event("CareerAction").OnServerEvent:Connect(function(player: Player, action: unknown, arg: unknown)
		if not limiter:allow(player) or not PlayerDataService.get(player) then
			return
		end
		if action == "Enroll" then
			enroll(player, arg)
		elseif action == "Drop" then
			drop(player)
		elseif action == "Certify" then
			certify(player, arg)
		elseif action == "Close" then
			open[player] = nil
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		open[player] = nil
	end)
end

return CareerService
