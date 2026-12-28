--!strict
-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md, section 5) Courses taught at a place, in stages, that end with a
-- credential: the T&L Academy's forklift course is the first (Config/Training). The rules are pure and
-- Lune-tested (Util/TrainingRules, Util/ForkliftTasks); this is the server's part.
--
--   * A ProximityPrompt at the course's counter sends the player its card (TrainingUpdate "Open"); Start and
--     Leave come back on TrainingAction. The player has to be at the counter to start. Skills and the job card
--     follow the same table ("State"), sent on joining, at each new level and after every change.
--   * While a course is under way calls wait, as they do for a community event, and the player has a forklift
--     and pallets of their own (ForkliftLink). A player with a job, or at an event, finishes it first.
--   * A stage that's passed is saved at once. Leaving, going away from the place or closing the game only ends
--     the stage they're in. Nothing is timed and nobody fails.
--   * The last stage gives the credential and the course's XP in the same moment, once; taking the course
--     again gives nothing.
--   * (Julie, 2026-12-28) Passing brings the course's certificate up on the player's screen, instead of a line of
--     words. It's sent with the course's state until the screen says it has been up ("Seen"), so one that never
--     got there comes at the next visit. A player who passed before there were certificates gets it the same
--     way, with no XP a second time.
--   * Its one message (Config/Training `message`) goes out when the player reaches the course's level.
--
-- Nothing here runs until Config/Training.OPEN: Level 14's switch and Config/Levels.FORKLIFTS.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local MessageTexts = require(ReplicatedStorage.Shared.Config.MessageTexts)
local Net = require(ReplicatedStorage.Shared.Net)
local ForkliftTasks = require(ReplicatedStorage.Shared.Util.ForkliftTasks)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local TrainingRules = require(ReplicatedStorage.Shared.Util.TrainingRules)
local CallService = require(script.Parent.CallService)
local EventService = require(script.Parent.EventService)
local ForkliftLink = require(script.Parent.ForkliftLink)
local JobService = require(script.Parent.JobService)
local MessageService = require(script.Parent.MessageService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)

local TrainingService = {}

local COUNTER_REACH = 14 -- studs from the counter to start (the prompt shows at 8)

type Session = {
	course: Training.Course,
	stage: number,
	run: ForkliftTasks.Run,
	awaySince: number?, -- when they were last seen leaving the course's grounds
}

local sessions: { [Player]: Session } = {}
local counters: { [string]: { BasePart } } = {} -- course id -> its counter on the map
local sentAt: { [Player]: number } = {} -- the level each player was last sent their courses at
local justPassed: { [Player]: { [string]: boolean } } = {} -- passed on this visit: the certificate names the XP

local function rootOf(player: Player): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function atCounter(player: Player, course: Training.Course): boolean
	local root = rootOf(player)
	for _, part in if root then counters[course.id] or {} else {} do
		if (part.Position - (root :: BasePart).Position).Magnitude <= COUNTER_REACH then
			return true
		end
	end
	return false
end

local function nowFor(player: Player, course: Training.Course): TrainingRules.Now
	local session = sessions[player]
	local mine = if session and session.course == course then session else nil
	local task = if mine then ForkliftTasks.next(mine.run) else nil
	return {
		level = ProgressionService.getLevel(player),
		onJob = JobService.onJob(player),
		atEvent = EventService.isTakingPart(player),
		room = ForkliftLink.isFree(course.building),
		ready = ForkliftLink.ready(),
		justPassed = justPassed[player] ~= nil and justPassed[player][course.id] == true,
		underway = if mine
			then {
				stage = mine.stage,
				say = if task then mine.run.tasks[task].say else nil,
				done = ForkliftTasks.count(mine.run),
				of = #mine.run.tasks,
			}
			else nil,
	}
end

-- The course as it stands. "Open": they're at the counter, so its card comes up.
local function send(player: Player, course: Training.Course, message: string?, why: string?)
	local data = PlayerDataService.get(player)
	if data then
		local view = TrainingRules.view(data, course, nowFor(player, course))
		Net.event("TrainingUpdate"):FireClient(player, why or "State", view, message)
	end
end

-- Calls wait while they're on it. The phone says "Calls paused while you're at the forklift course".
local function holdCalls(player: Player, course: Training.Course)
	CallService.setPaused(player, string.lower(course.name))
end

-- Ends the course for now: the forklift and pallets go, calls carry on, the passed stages stay passed.
local function stop(player: Player, message: string?)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	ForkliftLink.finish(player)
	if not EventService.isTakingPart(player) then
		CallService.setPaused(player, nil) -- (an event they've joined has its own pause)
	end
	send(player, session.course, message)
end

-- Sets out a stage: its pallets, and the forklift in its bay. False: every forklift is in use.
local function setOut(player: Player, course: Training.Course, stage: number): boolean
	local def = course.stages[stage]
	if not ForkliftLink.begin(player, course.building, def.load) then
		return false
	end
	local run = ForkliftTasks.new(def.tasks)
	sessions[player] = { course = course, stage = stage, run = run }
	ForkliftLink.show(player, run)
	return true
end

local function start(player: Player, course: Training.Course)
	local data = PlayerDataService.get(player)
	if not data or sessions[player] then
		return
	elseif not atCounter(player, course) then
		-- (the card stays up a few steps longer than this)
		send(player, course, `Go up to the {course.center}'s counter to start`)
		return
	end
	if TrainingRules.why(course, nowFor(player, course)) then
		send(player, course) -- the card says why
		return
	end
	local stage = TrainingRules.startAt(data, course)
	if not setOut(player, course, stage) then
		send(player, course, "Every forklift is in use. Try again in a minute")
		return
	end
	holdCalls(player, course) -- a call ringing now is declined at no cost
	MetricsService.event(player, "CourseStarted", 1, course.id)
	send(player, course)
end

-- A stage is done: saved, then the next one's pallets, or the credential.
local function passed(player: Player, session: Session)
	local course, stage = session.course, session.stage
	local result = "Stage"
	local saved = PlayerDataService.update(player, function(data)
		result = TrainingRules.pass(data, course, stage, os.time())
	end)
	if not saved then
		stop(player, nil) -- their save is closing: nothing was recorded, so nothing is given
		return
	end
	if stage < #course.stages then
		if setOut(player, course, stage + 1) then
			send(player, course, `{course.stages[stage].name}: passed`)
		else
			stop(player, "Every forklift is in use. The stages you passed are kept")
		end
		return
	end
	if result ~= "Held" then
		stop(player, "Course finished again. Well driven")
		return
	end
	-- the credential's first time: the XP goes with it, once
	ProgressionService.addXp(player, course.xp)
	MetricsService.event(player, "CourseFinished", 1, course.id)
	MetricsService.event(player, "Certified", 1, course.id)
	local passes = justPassed[player] or {}
	justPassed[player] = passes
	passes[course.id] = true
	stop(player, nil) -- the course's state brings the certificate
end

-- The certificate has been on their screen.
local function certificateSeen(player: Player, course: Training.Course)
	local data = PlayerDataService.get(player)
	if not data or not TrainingRules.certificateDue(data, course) then
		return
	end
	local saved = PlayerDataService.update(player, function(save)
		TrainingRules.seen(save, course)
	end)
	if saved then
		send(player, course)
	end
end

local function onForklift(player: Player, event: ForkliftTasks.Event)
	local session = sessions[player]
	if not session then
		return
	elseif event.kind == "Gone" then
		stop(player, "The forklift was put away. The stages you passed are kept")
		return
	elseif not ForkliftTasks.hear(session.run, event) then
		return
	end
	if ForkliftTasks.finished(session.run) then
		passed(player, session)
	else
		ForkliftLink.show(player, session.run)
		send(player, session.course)
	end
end

-- Players who have gone off, or joined an event, have left the course.
local function watch()
	local clock = os.clock()
	for player, session in table.clone(sessions) do
		local grounds = session.course.grounds
		local root = rootOf(player)
		local at = if root then root.Position else nil
		local here = at ~= nil
			and at.X >= grounds.x0
			and at.X <= grounds.x1
			and at.Z >= grounds.z0
			and at.Z <= grounds.z1
		if EventService.isTakingPart(player) then
			stop(player, "You joined an event. The stages you passed are kept")
			continue
		end
		-- (events share the one pause, and an event that's over lets go of it: hold it again, well before the
		-- next call could ring)
		holdCalls(player, session.course)
		if here then
			session.awaySince = nil
		elseif not session.awaySince then
			session.awaySince = clock
		elseif clock - (session.awaySince :: number) >= Training.AWAY_SECONDS then
			stop(player, `You left {session.course.center}. The stages you passed are kept`)
		end
	end
end

-- The one message that a course is open, from somebody the player has met.
local function tell(player: Player)
	local data = PlayerDataService.get(player) :: any
	if not data or not ForkliftLink.ready() then
		return
	end
	for _, course in Training.COURSES do
		local message = MessageTexts.MILESTONES[course.message]
		if
			message
			and Levels.ofData(data).level >= course.level
			and not TrainingRules.holds(data, course.id)
			and not MessageService.milestoneSent(player, course.message)
			and TrainingRules.knows(data, message.from)
		then
			MessageService.milestone(player, course.message)
		end
	end
end

-- On joining, and at each new level: how their courses stand, for Skills.
local function keepUp(player: Player)
	local level = ProgressionService.getLevel(player)
	if sentAt[player] ~= level and PlayerDataService.get(player) then
		sentAt[player] = level
		for _, course in Training.COURSES do
			send(player, course)
		end
	end
end

local function setUpCounters()
	for _, part in Workspace:GetDescendants() do
		if not part:IsA("BasePart") or part.Name ~= "ServicePoint" then
			continue
		end
		for _, course in Training.COURSES do
			if
				part:GetAttribute("PlaceId") ~= course.counter.place
				or part:GetAttribute("Service") ~= course.counter.service
			then
				continue
			end
			local list = counters[course.id] or {}
			counters[course.id] = list
			table.insert(list, part)
			local attachment = Instance.new("Attachment")
			attachment.Name = "TrainingPrompt"
			attachment.Parent = part
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = course.name
			prompt.ObjectText = course.center
			prompt.MaxActivationDistance = 8
			prompt.RequiresLineOfSight = false
			prompt.Parent = attachment
			prompt.Triggered:Connect(function(player)
				send(player, course, nil, "Open")
			end)
		end
	end
	for _, course in Training.COURSES do
		if not counters[course.id] then
			warn(`[TrainingService] no counter for {course.id} on the map`)
		end
	end
end

function TrainingService.Start()
	if not Training.OPEN then
		return
	end
	setUpCounters()
	ForkliftLink.onEvent(onForklift)
	local limiter = RateLimiter.new(4, 1)
	Net.event("TrainingAction").OnServerEvent:Connect(function(player: Player, action: unknown, id: unknown)
		local course = if type(id) == "string" then Training.byId[id] else nil
		if not course or not limiter:allow(player) then
			return
		elseif action == "Start" then
			start(player, course)
		elseif action == "Leave" and sessions[player] and sessions[player].course == course then
			stop(player, "The stages you passed are kept")
		elseif action == "Seen" then
			certificateSeen(player, course)
		end
	end)
	-- The player is leaving: their forklift goes (the stages passed are saved already).
	local function gone(player: Player)
		sentAt[player] = nil
		justPassed[player] = nil
		if sessions[player] then
			sessions[player] = nil
			ForkliftLink.finish(player)
		end
	end
	Players.PlayerRemoving:Connect(gone)
	PlayerDataService.beforeRelease(gone)
	while true do
		task.wait(1)
		-- one error skips this second, never the loop for the whole server
		local ok, problem = pcall(function()
			watch()
			for _, player in Players:GetPlayers() do
				tell(player)
				keepUp(player)
			end
		end)
		if not ok then
			warn(`[TrainingService] {problem}`)
		end
	end
end

return TrainingService
