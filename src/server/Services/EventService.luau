--!strict
-- Community events (Milestone 5A.1, docs/gameplay/MILESTONE_5A_PLAN.md). Runs every event in
-- Config/Events on the real-world schedule (Util/EventClock), the same on every server:
--   * Upcoming: an optional reminder notifyBefore seconds ahead, only to players who can join and
--     aren't on a call or job. (2026-12-23, Julie) Two small notices instead, notifyBefore and
--     notifyAgain seconds ahead, to players who can take part, on a job or not: the screen shows
--     each beside the job (EventController) and says so, and only then is it counted as sent.
--   * Gathering: an eligible player standing at the meeting point is gathered; their job calls
--     pause (CallService.setPaused), and stepping away undoes it.
--   * Active: everyone gathered is signed in. The activity (a plug-in by `kind`; "Route" today)
--     follows each one on the server and decides when they've completed it.
--   * Completed: the run is over; everyone's calls come back.
-- Always optional and never costs anything: leaving, respawning, wandering off or disconnecting
-- just ends that player's part. Rewards only for a completion the server confirmed, once per run
-- per player (in memory and in the save), and only Fitness XP and player XP.
--
-- Milestone 5A.2: a Route event can have pacers, two runners borrowed from the neighborhood's
-- pedestrians (PedestrianService) for the run: to the meeting point during the gathering, round the
-- route when the run starts (if anyone signed in), and back to their routines afterwards.
--
-- Milestone 8.2: everyone's view lists who else is taking part; the finish card names who finished
-- before you; finishing a run another player also finished counts once as a run together
-- (Events.RunningClub.Together). A second kind, "Gathering" (the Evening Social): stay at the
-- meeting point until the end, with residents borrowed from the pedestrians as guests.
--
-- (Gameplay 12ad) A Route event has several routes taken in turn (Config/Events `routes`,
-- Util/EventClock.routeAt): each run its route's checkpoints, time limit and rewards. Two clubs:
-- Maplewood's on the hour, Westbridge's (no pacers) at half past.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Events = require(ReplicatedStorage.Shared.Config.Events)
local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local EventClock = require(ReplicatedStorage.Shared.Util.EventClock)
local EventRoute = require(ReplicatedStorage.Shared.Util.EventRoute)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local PlayerDataService = require(script.Parent.PlayerDataService)
local AchievementService = require(script.Parent.AchievementService)
local MetricsService = require(script.Parent.MetricsService)
local RetentionService = require(script.Parent.RetentionService)
local ProgressionService = require(script.Parent.ProgressionService)
local JobService = require(script.Parent.JobService)
local CallService = require(script.Parent.CallService)
local PedestrianService = require(script.Parent.PedestrianService)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)

type Event = Events.Event
type Phase = Events.Phase

-- A player's part in one run.
--   Gathered: at the meeting point during the gathering (not signed in yet)
--   Running:  signed in and taking part
--   Finished: completed, confirmed by the server (rewarded)
--   Left:     stopped taking part (left, wandered off or ran out of time); no penalty
type Status = "Gathered" | "Running" | "Finished" | "Left"
type Part = {
	status: Status,
	route: Events.Route?, -- (12ad) the route this run takes (a Route event)
	progress: EventRoute.Progress?,
	stayed: number?, -- (8.2, "Gathering") seconds spent at the meeting point
	lastAt: number?,
	farSince: number?,
	note: string?, -- why they stopped, for the screen
}

type RunState = {
	event: Event,
	key: string,
	run: EventClock.Run,
	phase: Phase,
	people: { [Player]: Part },
	rewarded: { [number]: boolean }, -- user ids rewarded this run
	-- Pressed Leave during the gathering: not gathered again until they step out and back in.
	left: { [Player]: boolean },
	-- (2026-12-23) user id -> the latest notice (1 or 2) their screen says it showed this run, and
	-- the last time one was offered (EventClock.toRemind)
	shown: { [number]: number },
	offered: { [number]: EventClock.Offer },
	remindAt: number?, -- the next reminder check (once a second while the window is open)
	started: boolean,
	ended: boolean,
	pacers: { string }?, -- pedestrians borrowed for this run (Route events with pacers)
	guests: { string }?, -- (8.2) pedestrians borrowed as guests (Gathering events)
	together: boolean?, -- (8.2) runs together already counted for this run
}

-- An activity: how taking part works for one `kind` of event. New kinds plug in here.
export type Activity = {
	-- A player is signed in when the activity starts.
	begin: (event: Event, part: Part, now: number) -> (),
	-- Each tick while Active, for a signed-in player whose character is at `pos`. True = completed.
	step: (event: Event, part: Part, pos: Vector3, now: number) -> boolean,
	-- How far the player is from where they should be (for wandering off), in studs.
	away: (event: Event, part: Part, pos: Vector3) -> number,
	-- Saved distance for a completion (studs), and the screen's progress (done, total).
	distance: (event: Event, part: Part) -> number,
	progress: (event: Event, part: Part) -> (number, number),
	-- Where to go next, for the screen.
	nextSpot: (event: Event, part: Part) -> Vector3?,
	-- Optional, for the whole run: each tick of the gathering; the activity starts (`anyone`:
	-- somebody signed in); the run is over.
	gather: ((event: Event, rs: RunState) -> ())?,
	start: ((event: Event, rs: RunState, t: number, anyone: boolean) -> ())?,
	finish: ((event: Event, rs: RunState) -> ())?,
}

local EventService = {}

local runs: { [string]: RunState } = {} -- event id -> its current run
-- Studio testing: a start time that replaces the schedule for one run, its own run key, and
-- (12ad) the route it takes (nil: that run's turn).
local overrides: { [string]: { start: number, key: string, route: number? } } = {}
local overrideCount = 0
local activities: { [string]: Activity } = {}

-- The ground under a checkpoint: the first solid surface below a point 20 studs above the
-- event's meeting point height. Solid only (RespectCanCollide), so tree leaves over a path, which
-- players walk through, are never taken for the ground.
local groundCache: { [string]: number } = {}
local function groundAt(x: number, z: number, nearY: number): number
	local key = `{x},{z}`
	local cached = groundCache[key]
	if cached then
		return cached
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore = {}
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(Vector3.new(x, nearY + 20, z), Vector3.new(0, -60, 0), params)
	local y = if hit then hit.Position.Y else nearY
	groundCache[key] = y
	return y
end

-- "Route": checkpoints reached in order (Util/EventRoute), along the run's route (part.route).
activities.Route = {
	begin = function(event, part, now)
		local m = event.meetingPoint
		part.progress = EventRoute.start(m.x, m.z, now)
	end,
	step = function(event, part, pos, now)
		local route = part.route :: any
		local p = part.progress :: EventRoute.Progress
		local cp = EventRoute.nextCheckpoint(route, p)
		if not cp then
			return true
		end
		local groundY = groundAt(cp.x, cp.z, event.meetingPoint.y)
		EventRoute.step(route, p, pos.X, pos.Y - 3, pos.Z, groundY, now, Events.MAX_SPEED)
		return EventRoute.finished(route, p)
	end,
	away = function(_event, part, pos)
		local route = part.route :: any
		local p = part.progress :: EventRoute.Progress
		local cp = EventRoute.nextCheckpoint(route, p)
		local d = math.sqrt((pos.X - p.lastX) ^ 2 + (pos.Z - p.lastZ) ^ 2)
		if cp then
			d = math.min(d, math.sqrt((pos.X - cp.x) ^ 2 + (pos.Z - cp.z) ^ 2))
		end
		return d
	end,
	distance = function(_event, part)
		return if part.progress then part.progress.distance else 0
	end,
	progress = function(_event, part)
		local total = if part.route then #part.route.checkpoints else 0
		return if part.progress then part.progress.reached else 0, total
	end,
	nextSpot = function(event, part)
		local p = part.progress
		local cp = p and part.route and EventRoute.nextCheckpoint(part.route :: any, p)
		return if cp then Vector3.new(cp.x, groundAt(cp.x, cp.z, event.meetingPoint.y), cp.z) else nil
	end,
}

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- (Milestone 8.2) "Gathering": stay at the meeting point until the end. Time spent inside it is
-- counted; the activity is done once the player has been there for all but GATHERING_GRACE seconds
-- of it (a moment away, to wave someone over, doesn't spoil it). Walking off for good is the same
-- as wandering off a run: no penalty.
local GATHERING_GRACE = 15
local function insideMeeting(event: Event, pos: Vector3): boolean
	local m = event.meetingPoint
	local dx, dz = pos.X - m.x, pos.Z - m.z
	return dx * dx + dz * dz <= m.radius * m.radius and math.abs(pos.Y - 3 - m.y) <= 12
end

activities.Gathering = {
	begin = function(_event, part, t)
		part.stayed = 0
		part.lastAt = t
	end,
	step = function(event, part, pos, t)
		local dt = math.clamp(t - (part.lastAt or t), 0, 1)
		part.lastAt = t
		if insideMeeting(event, pos) then
			part.stayed = (part.stayed or 0) + dt
		end
		return (part.stayed or 0) >= event.durationSeconds - GATHERING_GRACE
	end,
	away = function(event, _part, pos)
		local m = event.meetingPoint
		local d = math.sqrt((pos.X - m.x) ^ 2 + (pos.Z - m.z) ^ 2) - m.radius
		-- far enough to count as leaving: a third of the way a runner may stray
		return if d > Events.WANDER_STUDS / 3 then Events.WANDER_STUDS + 1 else 0
	end,
	distance = function()
		return 0
	end,
	progress = function(event, part)
		local total = math.max(event.durationSeconds - GATHERING_GRACE, 1)
		return math.min(math.floor(part.stayed or 0), total), total
	end,
	nextSpot = function()
		return nil
	end,
}

local function statsOf(data: any, eventId: string): any
	data.Events = data.Events or {}
	local s = data.Events[eventId]
	if not s then
		s = { Joined = 0, Completed = 0, Distance = 0 }
		data.Events[eventId] = s
	end
	return s
end

-- Can this player take part right now? (Level, a loaded save, and not on an accepted call or job:
-- an assignment is never interrupted.)
local function canJoin(player: Player, event: Event): boolean
	return PlayerDataService.isLoaded(player)
		and ProgressionService.getLevel(player) >= event.requires.level
		and JobService.getJob(player) == nil
		and CallService.getActive(player) == nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function atMeetingPoint(event: Event, pos: Vector3): boolean
	local m = event.meetingPoint
	local dx, dz = pos.X - m.x, pos.Z - m.z
	return dx * dx + dz * dz <= m.radius * m.radius and math.abs(pos.Y - 3 - m.y) <= 12
end

-- Is this player's reminder for this event on? (Settings.EventReminders turns them all off;
-- Settings.RemindersOff turns off one event's, from the Community app, Milestone 5A.4.)
local function remindersOn(data: any, eventId: string): boolean
	local settings = data and data.Settings
	if not settings or settings.EventReminders == false then
		return false
	end
	local off = settings.RemindersOff
	return not (type(off) == "table" and off[eventId] == true)
end

-- What one player's screen needs about one event. `stats` and `reminder` come from the save
-- (the Community app's My Fitness and reminder switch, Milestone 5A.4).
local function viewFor(player: Player, rs: RunState): { [string]: any }
	local event = rs.event
	local m = event.meetingPoint
	local data = PlayerDataService.get(player)
	local saved = data and (data :: any).Events and (data :: any).Events[event.id]
	local rewards = Events.rewardsFor(event, rs.run.route)
	local view: { [string]: any } = {
		id = event.id,
		kind = event.kind,
		loaded = data ~= nil,
		stats = {
			joined = saved and saved.Joined or 0,
			completed = saved and saved.Completed or 0,
			distance = saved and saved.Distance or 0,
		},
		reminder = remindersOn(data, event.id),
		name = event.displayName,
		phase = rs.phase,
		start = rs.run.start,
		activeAt = rs.run.activeAt,
		endsAt = rs.run.endsAt,
		doneAt = rs.run.doneAt,
		level = event.requires.level,
		canJoin = ProgressionService.getLevel(player) >= event.requires.level,
		meeting = { name = m.name, x = m.x, y = m.y, z = m.z, radius = m.radius },
		rewards = { fitnessXp = rewards.fitnessXp, playerXp = rewards.playerXp },
	}
	-- (12ad) the route this run takes: the Community app's "Next run" line and the run's guide
	local route = Events.routeFor(event, rs.run.route)
	if route then
		view.route = {
			index = rs.run.route or 1,
			count = #(event.routes :: { Events.Route }),
			name = route.name,
			length = math.floor(EventRoute.length(route :: any, m.x, m.z) + 0.5),
			seconds = route.durationSeconds,
		}
	end
	local part = rs.people[player]
	if part then
		local activity = activities[event.kind]
		local done, total = activity.progress(event, part)
		local spot = if part.status == "Running" then activity.nextSpot(event, part) else nil
		view.me = {
			status = part.status,
			done = done,
			total = total,
			next = if spot then { x = spot.X, y = spot.Y, z = spot.Z } else nil,
			note = part.note,
		}
	end
	-- (8.2) Who else is taking part (display names, never more than 3, and how many in all),
	-- and who has finished.
	local others, finished, count = {}, {}, 0
	for other, p in rs.people do
		if p.status ~= "Left" and other.Parent == Players then
			count += 1
			if other ~= player then
				if #others < 3 then
					table.insert(others, other.DisplayName)
				end
				if p.status == "Finished" and #finished < 3 then
					table.insert(finished, other.DisplayName)
				end
			end
		end
	end
	view.together = { count = count, others = others, finished = finished }
	return view
end

local function viewsFor(player: Player): { { [string]: any } }
	local list = {}
	for _, event in Events.LIST do
		local rs = runs[event.id]
		if rs then
			table.insert(list, viewFor(player, rs))
		end
	end
	return list
end

local function sendTo(player: Player)
	Net.event("EventUpdate"):FireClient(player, viewsFor(player))
end

local function sendAll()
	for _, player in Players:GetPlayers() do
		sendTo(player)
	end
end

-- Ends a player's part (no penalty) and gives their calls back.
local function stop(rs: RunState, player: Player, note: string?)
	local part = rs.people[player]
	if not part then
		return
	end
	if part.status == "Gathered" then
		rs.people[player] = nil
	elseif part.status == "Running" then
		part.status = "Left"
		part.note = note
	end
	CallService.endPause(player, rs.event.displayName)
end

-- A completion the server confirmed: the event's rewards, once per run, in one save update with
-- the run's key, so no server can reward the same run twice.
local function reward(rs: RunState, player: Player, part: Part)
	local uid = player.UserId
	if rs.rewarded[uid] then
		return
	end
	rs.rewarded[uid] = true
	local event = rs.event
	local rewards = Events.rewardsFor(event, rs.run.route) -- (12ad) the run's route's
	local fitnessXp = rewards.fitnessXp or 0
	local playerXp = rewards.playerXp or 0
	local route = Events.routeFor(event, rs.run.route)
	local distance = math.floor(activities[event.kind].distance(event, part) + 0.5)
	local given, before, after, completed = false, 1, 1, 0
	local fitBefore, fitAfter = Fitness.fromXp(0), Fitness.fromXp(0)
	PlayerDataService.update(player, function(data: any)
		local stats = statsOf(data, event.id)
		if stats.LastRewarded == rs.key then
			return
		end
		given = true
		stats.LastRewarded = rs.key
		stats.Completed += 1
		completed = stats.Completed
		stats.Distance += distance
		fitBefore, fitAfter = Fitness.addTo(data, fitnessXp)
		before = Levels.ofData(data).level
		data.TotalXP += playerXp
		after = Levels.ofData(data).level
	end)
	part.status = "Finished"
	CallService.endPause(player, event.displayName)
	if given then
		MetricsService.event(player, "EventFinished", 1, event.id) -- (10.1)
		task.spawn(RetentionService.record, player, { "Event" }, `{event.id}-{rs.key}`) -- (10.4)
		-- (8.2) who finished this run before you
		local with = {}
		for other, p in rs.people do
			if other ~= player and p.status == "Finished" and other.Parent == Players and #with < 3 then
				table.insert(with, other.DisplayName)
			end
		end
		Net.event("EventUpdate"):FireClient(player, "Reward", {
			eventId = event.id,
			kind = event.kind,
			with = with,
			name = event.displayName,
			route = if route then route.name else nil, -- (12ad)
			fitnessXp = fitnessXp,
			playerXp = playerXp,
			level = after,
			leveledUp = after > before,
			completed = completed,
			distance = distance,
			fitnessLevel = fitAfter.level,
			fitnessLevelUp = fitAfter.level > fitBefore.level,
			walkSpeed = fitAfter.speed,
		})
		-- The finished run may have earned an achievement (Milestone 5A.5).
		AchievementService.check(player)
	end
end

-- The gathering is over: everyone gathered is signed in (their "joined" count is saved).
local function signIn(rs: RunState, t: number)
	local event = rs.event
	for player, part in rs.people do
		if part.status ~= "Gathered" then
			continue
		end
		if not canJoin(player, event) then
			stop(rs, player)
			continue
		end
		part.status = "Running"
		part.route = Events.routeFor(event, rs.run.route)
		activities[event.kind].begin(event, part, t)
		PlayerDataService.update(player, function(data: any)
			local stats = statsOf(data, event.id)
			if stats.LastJoined ~= rs.key then
				stats.LastJoined = rs.key
				stats.Joined += 1
			end
		end)
		MetricsService.event(player, "EventJoined", 1, event.id) -- (10.1)
	end
end

-- (8.2) A Route run that two or more players finished: each of them gets one run together (in the
-- save with the run's key, so it counts once).
local function countTogether(rs: RunState)
	if rs.together or rs.event.kind ~= "Route" then
		return
	end
	local finishers = {}
	for player, part in rs.people do
		if part.status == "Finished" and player.Parent == Players then
			table.insert(finishers, player)
		end
	end
	if #finishers < 2 then
		return
	end
	rs.together = true
	for _, player in finishers do
		local added = false
		PlayerDataService.update(player, function(data: any)
			local stats = statsOf(data, rs.event.id)
			if stats.LastTogether ~= rs.key then
				stats.LastTogether = rs.key
				stats.Together = (stats.Together or 0) + 1
				added = true
			end
		end)
		if added then
			AchievementService.check(player)
		end
	end
end

local function finishRun(rs: RunState)
	if rs.ended then
		return
	end
	rs.ended = true
	countTogether(rs)
	for player, part in rs.people do
		if part.status == "Running" then
			stop(rs, player, "Time's up")
		elseif part.status == "Gathered" then
			stop(rs, player)
		end
	end
	local activity = activities[rs.event.kind]
	if activity.finish then
		activity.finish(rs.event, rs)
	end
end

-- (2026-12-17) Checked every second while the reminder window is open, not only as it opens.
-- (2026-12-23, Julie: "i was on a job") A job or a call no longer holds it back: it went out only
-- once the player was free, and showed for 8 seconds as the job's reward card came up, so a player
-- on jobs could miss it. Now the screen gets it whenever the player can take part (a loaded save,
-- the level), shows it beside the job once a ringing call or the reward card has gone, and says
-- so ("Shown"). Until then it's offered again every NOTICE_RESEND seconds: a notice that arrived
-- before the screen had the events, or was dropped, isn't lost. The second notice replaces a first
-- one still waiting. ("Reminder", event id, notice 1 or 2, the run's start.)
local function remind(rs: RunState, due: number, t: number)
	local candidates: { EventClock.ReminderCandidate } = {}
	local byId: { [number]: Player } = {}
	for _, player in Players:GetPlayers() do
		local data = PlayerDataService.get(player)
		if data and remindersOn(data, rs.event.id) then
			byId[player.UserId] = player
			table.insert(candidates, {
				id = player.UserId,
				on = true,
				free = PlayerDataService.isLoaded(player)
					and ProgressionService.getLevel(player) >= rs.event.requires.level,
			})
		end
	end
	for _, id in EventClock.toRemind(candidates, rs.shown, rs.offered, due, t, Events.NOTICE_RESEND) do
		Net.event("EventUpdate"):FireClient(byId[id], "Reminder", rs.event.id, due, rs.run.start)
	end
end

local function tickEvent(event: Event, t: number)
	local override = overrides[event.id]
	if override and t >= EventClock.runAt(event, override.start, override.route).doneAt then
		overrides[event.id] = nil -- the test run is over; the schedule carries on
		override = nil
	end
	local at = EventClock.at(event, t, override and override.start, override and override.route)
	local key = if override and at.run.start == override.start
		then override.key
		else EventClock.key(event.id, at.run)
	local rs = runs[event.id]
	if not rs or rs.key ~= key then
		if rs then
			finishRun(rs)
			-- Anyone still paused by the old run gets their calls back.
			for player in rs.people do
				CallService.endPause(player, event.displayName)
			end
		end
		rs = {
			event = event,
			key = key,
			run = at.run,
			phase = at.phase,
			people = {},
			rewarded = {},
			left = {},
			-- (2026-12-17) Nobody reminded yet; a server that first sees the run partway through its
			-- reminder window still reminds the players who haven't had it.
			shown = {},
			offered = {},
			started = false,
			ended = false,
		}
		runs[event.id] = rs
		sendAll()
	end
	assert(rs, "the event's run")
	rs.run = at.run
	local changed = rs.phase ~= at.phase
	rs.phase = at.phase

	if at.phase == "Upcoming" then
		if EventClock.reminderOpen(event.notifyBefore, at.run, t) and t >= (rs.remindAt or 0) then
			rs.remindAt = t + 1
			remind(rs, EventClock.noticeDue(event.notifyBefore, event.notifyAgain, at.run, t), t)
		end
	elseif at.phase == "Gathering" then
		local gatherHook = activities[event.kind].gather
		if gatherHook then
			gatherHook(event, rs)
		end
		for _, player in Players:GetPlayers() do
			local part = rs.people[player]
			local root = rootOf(player)
			local inside = root ~= nil and atMeetingPoint(event, root.Position)
			local here = inside and canJoin(player, event)
			-- Someone who left signs in again only after walking out of the gathering area and back
			-- in. Only being outside clears it: not a job or a call that stopped them joining for a
			-- while (that cleared it before, so finishing a job at the fountain signed them back in).
			if not inside then
				rs.left[player] = nil
			end
			-- (8.2) everyone's screen, as the list of who's coming changes
			if here and not part and not rs.left[player] then
				rs.people[player] = { status = "Gathered", route = Events.routeFor(event, rs.run.route) }
				CallService.setPaused(player, event.displayName)
				changed = true
			elseif not here and part and part.status == "Gathered" then
				stop(rs, player)
				changed = true
			end
		end
	elseif at.phase == "Active" then
		if not rs.started then
			rs.started = true
			signIn(rs, t)
			changed = true
			local startHook = activities[event.kind].start
			if startHook then
				local anyone = false
				for _, part in rs.people do
					anyone = anyone or part.status == "Running"
				end
				startHook(event, rs, t, anyone)
			end
		end
		local activity = activities[event.kind]
		for player, part in rs.people do
			if part.status ~= "Running" then
				continue
			end
			local root = rootOf(player)
			if not root then
				continue -- respawning: carries on from the same checkpoint
			end
			local before = activity.progress(event, part)
			if activity.step(event, part, root.Position, t) then
				reward(rs, player, part)
				changed = true -- (8.2) the others see who's finished
				continue
			end
			if activity.away(event, part, root.Position) > Events.WANDER_STUDS then
				part.farSince = part.farSince or t
				if t - part.farSince >= Events.WANDER_SECONDS then
					stop(rs, player, "Left the route")
					sendTo(player)
					continue
				end
			else
				part.farSince = nil
			end
			if activity.progress(event, part) ~= before then
				sendTo(player)
			end
		end
	else -- Completed
		if not rs.ended then
			finishRun(rs)
			changed = true
		end
	end
	if changed then
		sendAll()
	end
end

-- Pacers (Route events with `pacers`): borrowed during the gathering if anyone in the server could
-- take part; round the route when the run starts if somebody signed in (the leader first, the
-- other a few seconds behind); given back once they've finished, or when the run is over.
local function releasePacer(rs: RunState, id: string)
	local list = rs.pacers
	local i = list and table.find(list, id)
	if list and i then
		table.remove(list, i)
		PedestrianService.releaseRunner(id)
	end
end

local function releasePacers(rs: RunState)
	local list = rs.pacers
	while list and #list > 0 do
		releasePacer(rs, list[1])
	end
end

local function borrowPacers(event: Event, rs: RunState)
	local cfg = event.pacers
	if not cfg or rs.pacers then
		return
	end
	rs.pacers = PedestrianService.borrowRunners(#cfg.waitSpots)
end

activities.Route.gather = function(event, rs)
	local cfg = event.pacers
	if not cfg or rs.pacers then
		return
	end
	local someone = false
	for _, player in Players:GetPlayers() do
		someone = someone
			or (
				PlayerDataService.isLoaded(player)
				and ProgressionService.getLevel(player) >= event.requires.level
			)
	end
	if not someone then
		return
	end
	borrowPacers(event, rs)
	local route = Events.routeFor(event, rs.run.route) :: Events.Route
	local first = route.checkpoints[1]
	-- (12ad) a route that sets off the other way has its own place to wait
	local via = if route.pacerStart then route.pacerStart.via else cfg.via
	local spots = if route.pacerStart then route.pacerStart.waitSpots else cfg.waitSpots
	for i, id in rs.pacers :: { string } do
		local spot = spots[i] or spots[1]
		local face = Routine.yaw(spot[1], spot[2], first.x, first.z)
		PedestrianService.pacerGather(id, via, spot[1], spot[2], face, rs.run.activeAt)
	end
end

activities.Route.start = function(event, rs, t, anyone)
	local cfg = event.pacers
	if not cfg then
		return
	end
	if not anyone then
		releasePacers(rs) -- nobody to run with
		return
	end
	borrowPacers(event, rs) -- (a Studio "Start run" with no gathering)
	local points = (Events.routeFor(event, rs.run.route) :: Events.Route).checkpoints
	local last = points[#points]
	local m = event.meetingPoint
	local face = Routine.yaw(last.x, last.z, m.x, m.z)
	for i, id in rs.pacers :: { string } do
		local speed = if i == 1 then cfg.leadSpeed else cfg.sweepSpeed
		local at = t + (if i == 1 then 0 else cfg.sweepDelay)
		local finish = PedestrianService.pacerRun(id, points, speed, at, face)
		if finish then
			-- a moment's cool-down at the finish, then back to their routine
			task.delay(math.max(finish - now(), 0) + 6, function()
				releasePacer(rs, id)
			end)
		end
	end
end

activities.Route.finish = function(_event, rs)
	releasePacers(rs)
end

-- (8.2) Guests for a "Gathering": borrowed during the gathering if anyone in the server could come,
-- walked over to their spots; kept if somebody signed in, given back when it's over.
local function releaseGuests(rs: RunState)
	local list = rs.guests
	rs.guests = nil
	for _, id in list or {} do
		PedestrianService.releaseRunner(id)
	end
end

activities.Gathering.gather = function(event, rs)
	local cfg = event.guests
	if not cfg or rs.guests then
		return
	end
	local someone = false
	for _, player in Players:GetPlayers() do
		someone = someone
			or (
				PlayerDataService.isLoaded(player)
				and ProgressionService.getLevel(player) >= event.requires.level
			)
	end
	if not someone then
		return
	end
	rs.guests = PedestrianService.borrowGuests(#cfg.spots)
	for i, id in rs.guests :: { string } do
		local spot = cfg.spots[i]
		local face = Routine.yaw(spot[1], spot[2], cfg.look[1], cfg.look[2])
		-- unhurried: they may arrive a little after it starts
		PedestrianService.pacerGather(id, cfg.via, spot[1], spot[2], face, rs.run.activeAt + 45, "Walk")
	end
end

activities.Gathering.start = function(_event, rs, _t, anyone)
	if not anyone then
		releaseGuests(rs) -- nobody came
	end
end

activities.Gathering.finish = function(_event, rs)
	releaseGuests(rs)
end

-- Lets a future activity kind plug in without changing the scheduler.
function EventService.registerActivity(kind: string, activity: Activity)
	activities[kind] = activity
end

-- Is this player taking part in an event right now (gathered or running)?
function EventService.isTakingPart(player: Player): boolean
	for _, rs in runs do
		local part = rs.people[player]
		if part and (part.status == "Gathered" or part.status == "Running") then
			return true
		end
	end
	return false
end

-- (Milestone 8) Can players be invited to this event now? From its reminder (notifyBefore ahead)
-- until its gathering ends. Returns what an invitation needs, or nil when it's closed.
function EventService.inviteWindow(eventId: string): { [string]: any }?
	local event = Events.byId[eventId]
	if not event then
		return nil
	end
	local t = Workspace:GetServerTimeNow()
	local override = overrides[event.id]
	local at = EventClock.at(event, t, override and override.start, override and override.route)
	local lead = event.notifyBefore or 0
	local open = at.phase == "Gathering" or (at.phase == "Upcoming" and at.run.start - t <= lead)
	if not open then
		return nil
	end
	local m = event.meetingPoint
	return {
		eventId = event.id,
		name = event.displayName,
		icon = event.icon,
		level = event.requires.level,
		startsAt = at.run.activeAt,
		closesAt = at.run.activeAt,
		meeting = { name = m.name, x = m.x, y = m.y, z = m.z, radius = m.radius },
	}
end

-- (Milestone 8) Could this player take part now (level, not on a job or call)?
function EventService.canJoin(player: Player, eventId: string): boolean
	local event = Events.byId[eventId]
	return event ~= nil and canJoin(player, event)
end

-- Studio testing (DevService): sends the player's views again after a test changed their save.
function EventService.devResend(player: Player)
	sendTo(player)
end

-- Studio testing (DevService): the gathering starts now on this server, or (skip) the activity
-- starts now, keeping whoever has gathered. (12ad) `route`: which of its routes the test run
-- takes (1 to the number of routes; nil: that run's turn).
function EventService.devStart(eventId: string, mode: "now" | "run" | "soon", route: number?): boolean
	local event = Events.byId[eventId]
	if not event then
		return false
	end
	if route ~= nil and not (event.routes and event.routes[route]) then
		return false
	end
	local t = now()
	local current = overrides[eventId]
	if mode == "soon" then
		-- the gathering in (reminder time + 5) seconds: the reminder comes in 5 seconds
		overrideCount += 1
		overrides[eventId] =
			{ start = t + (event.notifyBefore or 0) + 5, key = `{eventId}:dev{overrideCount}`, route = route }
	elseif mode == "now" and current and current.start > t then
		current.start = t -- a test run waiting to start: now (it keeps its key and its reminder)
		current.route = route or current.route
	elseif mode == "run" then
		local rs = runs[eventId]
		local gathering = rs and rs.phase == "Gathering"
		local key = if rs and gathering then rs.key else nil
		if not key then
			overrideCount += 1
			key = `{eventId}:dev{overrideCount}`
		end
		-- the gathering's own route unless another was asked for
		local pick = route or (if rs and gathering then rs.run.route else nil)
		overrides[eventId] = { start = t - event.gatherSeconds, key = key, route = pick }
	elseif mode == "now" and not current then
		overrideCount += 1
		overrides[eventId] = { start = t, key = `{eventId}:dev{overrideCount}`, route = route }
	end
	return true
end

function EventService.Start()
	local getLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetEvents").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		return viewsFor(player)
	end
	local limiter = RateLimiter.new(4, 1)
	Net.event("EventAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, eventId: unknown, on: unknown, start: unknown)
			if type(eventId) ~= "string" or not limiter:allow(player) then
				return
			end
			-- (2026-12-23) The screen showed a notice (1 or 2) for the run starting at `start`: it
			-- counts as sent only now, and only for the notice due now in that run.
			if action == "Shown" then
				local rs = runs[eventId]
				if rs and type(on) == "number" and type(start) == "number" and start == rs.run.start then
					local event = rs.event
					local due = EventClock.noticeDue(event.notifyBefore, event.notifyAgain, rs.run, now())
					EventClock.noticeShown(rs.shown, player.UserId, on, due)
				end
				return
			end
			-- The Community app's reminder switch (Milestone 5A.4): saved per event.
			if action == "Remind" and Events.byId[eventId] and type(on) == "boolean" then
				PlayerDataService.update(player, function(data: any)
					local settings = data.Settings
					settings.RemindersOff = settings.RemindersOff or {}
					settings.RemindersOff[eventId] = if on then nil else true
					if on then
						settings.EventReminders = true
					end
				end)
				sendTo(player)
				return
			end
			if action ~= "Leave" then
				return
			end
			local rs = runs[eventId]
			if rs and rs.people[player] then
				if rs.phase == "Gathering" then
					rs.left[player] = true
				end
				stop(rs, player, "You left")
				sendTo(player)
			end
		end)
	-- The save has loaded: the screens get this player's statistics and reminder settings.
	PlayerDataService.onLoaded(function(player)
		sendTo(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		for _, rs in runs do
			rs.people[player] = nil -- nothing saved, nothing lost
			rs.left[player] = nil
		end
		task.defer(sendAll) -- (8.2) the others' lists of who's taking part
	end)
	-- One loop for every event, 5 times a second.
	task.spawn(function()
		while true do
			local t = now()
			for _, event in Events.LIST do
				local ok, err = pcall(tickEvent, event, t)
				if not ok then
					warn(`[EventService] {event.id}: {err}`)
				end
			end
			task.wait(0.2)
		end
	end)
end

return EventService
