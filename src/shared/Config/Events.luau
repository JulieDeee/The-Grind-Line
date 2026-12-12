--!strict
-- Community events (Milestone 5A, docs/gameplay/MILESTONE_5A_PLAN.md): activities players join
-- together on a real-world schedule, the same on every server. Each event is one entry here; the
-- server's EventService runs them all, and an activity `kind` (a plug-in) decides how taking part
-- works: "Route" = reach checkpoints in order (runs; later cycling clubs). Future kinds: "Attend"
-- (be there for a while: markets, festivals, car meets) and others.
--
-- Rules for every event (SOCIAL_ROADMAP.md): always optional, nothing lost for missing or leaving
-- one, never interrupts a job, and rewards only for a completion the server confirmed. Rewards can
-- only be Fitness XP and player XP (a Lune test refuses anything else).

local Events = {}

export type Phase = "Upcoming" | "Gathering" | "Active" | "Completed"

export type Checkpoint = { x: number, z: number }

export type Event = {
	id: string, -- saved statistics key; never rename
	displayName: string,
	kind: "Route",
	requires: { level: number },
	-- Real-world (UTC) seconds: a run starts at every multiple of `period` after `offset`.
	schedule: { period: number, offset: number },
	notifyBefore: number?, -- optional reminder this many seconds before the gathering
	gatherSeconds: number,
	durationSeconds: number, -- time allowed for the activity once it starts
	completedSeconds: number, -- how long "Completed" shows before the next Upcoming
	meetingPoint: { name: string, x: number, y: number, z: number, radius: number },
	minPlayers: number, -- real players needed (the run goes ahead with this many)
	rewards: { fitnessXp: number?, playerXp: number? },
	-- kind "Route": checkpoints reached in order, each within `radius` studs across and `rise` up
	-- or down; `name` is what the screens call it.
	route: { name: string, radius: number, rise: number, checkpoints: { Checkpoint } }?,
}

-- Fastest a player can really move (studs/s): above the top Fitness speed (21, Milestone 5A.3).
-- A checkpoint reached sooner than the straight distance at this speed doesn't count.
Events.MAX_SPEED = 24
-- A runner this far from the route for this long has left the event (no penalty).
Events.WANDER_STUDS = 150
Events.WANDER_SECONDS = 20

-- Maplewood Park's oval loop path around the fountain (Config/Pedestrians: centered (-150, -108),
-- 30 studs east to west, 56 north to south). TEMPORARY route until Phase 5A.2 lays the real one
-- through Maplewood: 7 laps, 8 checkpoints a lap, starting by Main Street (north) and running
-- clockwise seen from above. About 1,950 studs: 2 minutes at the base speed of 16.
local function parkLoop(laps: number): { Checkpoint }
	local list = {}
	for _ = 1, laps do
		for i = 1, 8 do
			local a = math.rad(i * 45)
			table.insert(list, {
				x = math.floor((-150 + 30 * math.sin(a)) * 10 + 0.5) / 10,
				z = math.floor((-108 + 56 * math.cos(a)) * 10 + 0.5) / 10,
			})
		end
	end
	return list
end

Events.LIST = {
	{
		id = "RunningClub",
		displayName = "Maplewood Running Club",
		kind = "Route",
		requires = { level = 3 },
		schedule = { period = 3600, offset = 0 }, -- every hour, on the hour
		notifyBefore = 300, -- at :55
		gatherSeconds = 60,
		durationSeconds = 240,
		completedSeconds = 30,
		meetingPoint = { name = "the Maplewood Park fountain", x = -150, y = 0.35, z = -108, radius = 22 },
		minPlayers = 1,
		rewards = { fitnessXp = 100, playerXp = 25 },
		route = { name = "the park loop", radius = 9, rise = 12, checkpoints = parkLoop(7) },
	},
} :: { Event }

Events.byId = {} :: { [string]: Event }
for _, event in Events.LIST do
	Events.byId[event.id] = event
end

return Events
