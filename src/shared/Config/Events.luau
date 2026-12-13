--!strict
-- Community events (Milestone 5A, docs/gameplay/MILESTONE_5A_PLAN.md): activities players join
-- together on a real-world schedule, the same on every server. Each event is one entry here; the
-- server's EventService runs them all, and an activity `kind` (a plug-in) decides how taking part
-- works: "Route" = reach checkpoints in order (runs; later cycling clubs); "Gathering" (Milestone
-- 8.2) = stay at the meeting point until the end (the Evening Social; later markets, festivals,
-- car meets).
--
-- Rules for every event (SOCIAL_ROADMAP.md): always optional, nothing lost for missing or leaving
-- one, never interrupts a job, and rewards only for a completion the server confirmed. Rewards can
-- only be Fitness XP and player XP (a Lune test refuses anything else).

local Events = {}

export type Phase = "Upcoming" | "Gathering" | "Active" | "Completed"

-- A point on a route, on the ground (x, z). `name`: a landmark the screens call it by ("the
-- gazebo"). `cross`: the stretch into this point crosses that crosswalk (Config/Pedestrians
-- CROSSWALKS id), so traffic gives way to the pacers there. `lane`: how far right of the middle the
-- pacers keep on the stretch into this point (Pedestrians.LANE unless it says; 0 where the way is
-- tight).
export type Checkpoint = { x: number, z: number, name: string?, cross: string?, lane: number? }

export type Route = {
	name: string,
	radius: number, -- studs across from a checkpoint that count as reaching it
	rise: number, -- studs up or down from its ground
	checkpoints: { Checkpoint },
}

-- NPC pacers for a "Route" event (borrowed from the neighborhood's pedestrians, PedestrianService;
-- never extra people): one leads at `leadSpeed`, one runs toward the back at `sweepSpeed`,
-- `sweepDelay` seconds behind. Both are slower than players' base speed (16), so anyone can keep
-- up; finishing never depends on them.
export type Pacers = {
	leadSpeed: number,
	sweepSpeed: number,
	sweepDelay: number,
	via: string, -- the walking-network node (Config/Pedestrians) they come to the meeting point by
	waitSpots: { { number } }, -- where they stand during the gathering (lead, sweep)
}

-- (Milestone 8.2) Residents borrowed from the pedestrians for a "Gathering" (never extra people):
-- they come over by `via` (a walking-network node, Config/Pedestrians), stand at `spots` facing
-- `look`, and go back to their routines when it's over. They keep their own clothes.
export type Guests = {
	via: string,
	spots: { { number } },
	look: { number },
}

export type Event = {
	id: string, -- saved statistics key; never rename
	displayName: string,
	-- The Community app's listing (Milestone 5A.4): a picture (a small banner, 2:1), an emoji
	-- for where there's no room for it, and one line about the event.
	image: string?,
	icon: string,
	blurb: string,
	kind: "Route" | "Gathering",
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
	route: Route?, -- kind "Route": checkpoints reached in order
	pacers: Pacers?,
	guests: Guests?, -- kind "Gathering": residents who come along
	-- A temporary banner over the way in to the meeting point while the event is on (the screens
	-- build it): its middle on the ground, and the yaw it faces (0 faces -Z).
	banner: { x: number, z: number, yaw: number, width: number }?,
}

-- Fastest a player can really move (studs/s): above the top Fitness speed (21, Milestone 5A.3).
-- A checkpoint reached sooner than the straight distance at this speed doesn't count.
Events.MAX_SPEED = 24
-- A runner this far from the route for this long has left the event (no penalty).
Events.WANDER_STUDS = 150
-- How long that is. Generous: a player who respawns at the apartment has time to get back.
Events.WANDER_SECONDS = 30

-- The Maplewood Running Club's route (Milestone 5A.2), on the paths and sidewalks, using the
-- crosswalks. Main Street runs east-west along z = 0, Maple Ave north-south along x = 0, north is
-- -z. From the fountain: north past the gazebo, round the east side of the park loop, out by the
-- side path; east along Main Street and across Maple Ave;
-- up Maple Ave to the Community Center's front, round its south walk and down its path to Main
-- Street by the shops; across Main Street and west along the Oak Ln homes, across Maple Ave and
-- back across Main Street, and west home through the park gate to the fountain. About 990 studs:
-- a run never takes more than 2 minutes (your call, 2026-12-12), about 62 s at walking speed.
local RUNNING_CLUB_ROUTE: { Checkpoint } = {
	-- Maplewood Park (the loop: an oval round the fountain at (-150, -108), 30 by 56)
	{ x = -150, z = -127 },
	{ x = -150, z = -165, name = "the gazebo" },
	{ x = -138.5, z = -159.7 },
	{ x = -128.8, z = -147.6 },
	{ x = -122.3, z = -129.4 },
	{ x = -120, z = -108, name = "the park loop" },
	{ x = -122.3, z = -86.6 },
	{ x = -128, z = -70 },
	{ x = -104.5, z = -70 },
	-- (no longer up the playground path and back: a dead end where runners had to turn right
	-- round to find the next ring, 2026-12-12)
	{ x = -103, z = -48 },
	{ x = -103, z = -21 },
	-- Main Street (north sidewalk) and across Maple Ave
	{ x = -60, z = -19 },
	{ x = -20, z = -19 }, -- (2 studs clear of the street-name post on the corner)
	{ x = 20, z = -19, cross = "MapleNorth" },
	-- Maple Ave (east sidewalk) to the Community Center, round its south walk to Main Street
	{ x = 18, z = -30 },
	{ x = 18, z = -75 },
	{ x = 18, z = -118 },
	{ x = 28.5, z = -118, name = "the Community Center" },
	{ x = 31.5, z = -111, lane = 0 }, -- round the forecourt's bench and lamp, by the portico steps
	{ x = 28, z = -100, lane = 0 },
	{ x = 27.5, z = -68.3 },
	{ x = 52, z = -68.3 },
	{ x = 76, z = -68.3 },
	{ x = 76, z = -45 },
	-- out at the Main Street shops, then across Main Street
	{ x = 74, z = -19, name = "Main Street shops" }, -- (west of the street lamp by the crosswalk)
	{ x = 74, z = 19, cross = "Shops" },
	-- the Oak Ln homes (Main Street's south sidewalk), across Maple Ave
	{ x = 44, z = 18.5, name = "Oak Ln" },
	{ x = 20, z = 19 },
	{ x = -20, z = 19, cross = "MapleSouth" },
	-- back across Main Street, west home through the park gate to the fountain
	{ x = -19, z = -19, cross = "MainWest", lane = 0 }, -- (the corner's street-name post)
	{ x = -60, z = -19 },
	{ x = -103, z = -19 },
	{ x = -150, z = -20 },
	{ x = -150, z = -55 },
	{ x = -150, z = -93, name = "the fountain" },
}

Events.LIST = {
	{
		id = "RunningClub",
		displayName = "Maplewood Running Club",
		-- the fountain plaza (captures/atmosphere/3_park_fountain_wide.jpg, 600 x 300)
		image = "rbxassetid://120921303415903",
		icon = "🏃",
		blurb = "A friendly group run round Maplewood Park and Main Street, every hour on the hour. Go at your own pace.",
		kind = "Route",
		requires = { level = 3 },
		schedule = { period = 3600, offset = 0 }, -- every hour, on the hour
		notifyBefore = 300, -- at :55
		gatherSeconds = 60,
		-- Time allowed: 2 minutes at most. About 66 s at walking speed (16), so a player well below
		-- it still finishes. Nobody fails for not keeping up with the pacers.
		durationSeconds = 120,
		completedSeconds = 30,
		meetingPoint = { name = "the Maplewood Park fountain", x = -150, y = 0.35, z = -108, radius = 22 },
		minPlayers = 1,
		rewards = { fitnessXp = 100, playerXp = 25 },
		route = { name = "the Running Club route", radius = 9, rise = 12, checkpoints = RUNNING_CLUB_ROUTE },
		pacers = {
			leadSpeed = 14,
			sweepSpeed = 12, -- about 91 s round: done well inside the 2 minutes
			sweepDelay = 3,
			via = "PL_S",
			-- at the plaza's north side, facing the way the run sets off (to the gazebo)
			waitSpots = { { -148.5, -122 }, { -151.5, -121 } },
		},
		-- over the promenade where it reaches the plaza: the start and finish
		banner = { x = -150, z = -84, yaw = 0, width = 15 },
	},
	-- (Milestone 8.2; docs/gameplay/MILESTONE_8_PLAN.md, section 5C) Maplewood's second scheduled
	-- community activity: a few minutes with the neighbors at the park gazebo. Stay to the end and it
	-- counts towards the Community achievements. No XP or money (your call, 2026-12-13).
	{
		id = "EveningSocial",
		displayName = "Evening Social",
		icon = "🎶",
		blurb = "Meet the neighbors at the park gazebo for a few minutes, every hour at a quarter to. Say hello, chat and dance with Roblox's emotes.",
		kind = "Gathering",
		requires = { level = 2 },
		schedule = { period = 3600, offset = 2700 }, -- every hour at :45 (the Running Club is at :00)
		notifyBefore = 300, -- at :40
		gatherSeconds = 60,
		durationSeconds = 180, -- 3 minutes
		completedSeconds = 30,
		-- the gazebo's round pad (Park: the gazebo at (-150, -177), its pad 10 studs across from the
		-- middle) and the path just in front of its opening
		meetingPoint = { name = "the park gazebo", x = -150, y = 0.35, z = -175, radius = 15 },
		minPlayers = 1,
		rewards = {},
		guests = {
			via = "P_Gazebo",
			-- on the pad either side of the way in, and one inside
			spots = { { -156, -168.5 }, { -144, -168.5 }, { -152, -177 } },
			look = { -150, -173 },
		},
	},
} :: { Event }

Events.byId = {} :: { [string]: Event }
for _, event in Events.LIST do
	Events.byId[event.id] = event
end

return Events
