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
local MetricsService = require(script.Parent.MetricsService)
local RetentionService = require(script.Parent.RetentionService)
local ProfessionalService = require(script.Parent.ProfessionalService)

local CareerService = {}

local DESK_REACH = 14 -- studs from the desk to enrol or be certified (the prompt shows nearer)
-- How near a player has to be for a desk's prompt: to its middle, where a customer stands. The Certification Office's
-- side door is beside its desk, and at 8 the desk's prompt showed in place of the door's Open. 5.5 covers the desk's
-- whole front (its far corners are 4.8 away) and stops short of the way out (QA, 2026-12-31; measured in Studio).
local PROMPT_REACH: { [string]: number } = { Training = 8, Certification = 5.5 }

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
		MetricsService.event(player, "CourseStarted", 1, course.skill) -- (10.1)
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
		MetricsService.event(player, "CourseDropped", 1, QualConfig.courseById[dropped].skill) -- (10.1)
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
		MetricsService.event(player, "Certified", 1, cert.skill) -- (10.1)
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
		RetentionService.record(player, { "Course" }, info.key) -- (10.4) a weekly goal may count it
		local course = QualConfig.courseById[courseId]
		if result == "Finished" then
			toast(player, `Course complete: you're trained in {skillName(course.skill)}`)
			MetricsService.event(player, "CourseFinished", 1, course.skill) -- (10.1)
			print(`[Career] {player.Name} finished {course.id}`)
		else
			toast(player, `{course.name}: {jobs} of {course.jobs} assignments`)
		end
	end
	if #raised > 0 or result == "Finished" then
		AchievementService.check(player) -- Skilled, Expert
	else
		AchievementService.jobFinished(player, info.npcId) -- Known Around Westbridge, the work medals
	end
	if result then
		refresh(player)
	end
end

-- (9.3) The certificate wall in the Certification Office: its six frames show the certified
-- players in this server (Util/Qualifications.wall: one frame each, newest certificate first).
-- Their display names are already public in the server; nothing else from the save is shown. An
-- empty frame stays a plain Maplewood certificate.
local WALL_PPS = 100 -- the 2 x 1.4 stud certificates are 200 x 140 pixels
local WALL_INK = Color3.fromRGB(60, 52, 40)
local WALL_GOLD = Color3.fromRGB(122, 88, 26) -- dark enough to read on the cream paper
local WALL_FOREST = Color3.fromRGB(20, 83, 45)
local wallFrames: { { [string]: TextLabel } } = {}
local wallQueued = false

local function wallText(
	parent: Instance,
	y: number,
	h: number,
	size: number,
	color: Color3,
	font: Enum.Font
): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(8, y)
	t.Size = UDim2.new(1, -16, 0, h)
	t.Font = font
	t.TextSize = size
	t.TextColor3 = color
	t.TextWrapped = true
	t.TextScaled = false
	t.Text = ""
	t.Parent = parent
	return t
end

local function buildWall()
	local office = Workspace:FindFirstChild("CertificationOffice", true)
	if not office then
		return
	end
	local parts = {}
	for _, p in office:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Certificate" then
			table.insert(parts, p)
		end
	end
	-- top row first, then left to right as you face the wall from the office (looking toward -Z,
	-- so left is the lower X)
	table.sort(parts, function(a, b)
		if math.abs(a.Position.Y - b.Position.Y) > 0.5 then
			return a.Position.Y > b.Position.Y
		end
		return a.Position.X < b.Position.X
	end)
	for _, part in parts do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "CertificateWall"
		gui.Face = Enum.NormalId.Back -- the office side
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = WALL_PPS
		gui.LightInfluence = 0.2
		gui.Parent = part
		table.insert(wallFrames, {
			top = wallText(gui, 10, 16, 12, WALL_GOLD, Enum.Font.BuilderSansExtraBold),
			name = wallText(gui, 30, 44, 22, WALL_INK, Enum.Font.BuilderSansBold),
			title = wallText(gui, 76, 32, 13, WALL_FOREST, Enum.Font.BuilderSansBold),
			foot = wallText(gui, 112, 16, 11, WALL_GOLD, Enum.Font.BuilderSansBold),
		})
	end
end

local function drawWall()
	wallQueued = false
	local people = {}
	for _, p in Players:GetPlayers() do
		local data = PlayerDataService.get(p)
		if data then
			table.insert(people, { name = p.DisplayName, certified = (data :: any).Certified })
		end
	end
	local entries = Qualifications.wall(people, QualConfig.certificationById, #wallFrames)
	for i, frame in wallFrames do
		local e = entries[i]
		if e then
			frame.top.Text = "CERTIFIED PROFESSIONAL"
			frame.name.Text = e.name
			frame.title.Text = QualConfig.certificationById[e.id].name
			frame.foot.Text = if e.more > 0
				then `+{e.more} more · Maplewood Community Center`
				else "Maplewood Community Center"
		else
			frame.top.Text = "CERTIFICATE"
			frame.name.Text = ""
			frame.title.Text = "of Professional Standing"
			frame.foot.Text = "Maplewood Community Center"
		end
	end
end

-- Called when certificates or the players in the server change; draws once per frame at most.
function CareerService.certificatesChanged()
	if not wallQueued and #wallFrames > 0 then
		wallQueued = true
		task.defer(drawWall)
	end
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
					prompt.MaxActivationDistance = PROMPT_REACH[kind] or 8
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
	buildWall()
	CareerService.certificatesChanged()
	PlayerDataService.onLoaded(function()
		CareerService.certificatesChanged()
	end)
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
		task.delay(1, CareerService.certificatesChanged) -- once they've gone from GetPlayers
	end)
end

return CareerService
