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
--
-- (Gameplay 12ad, Julie's approval of 2026-12-21) A running club has several routes of different
-- lengths, taken in turn: one a run, the same on every server (Util/EventClock.routeAt). Each route
-- has its own time limit (2 minutes at most) and its own rewards, the same per minute of running.
-- Players don't choose; the Community app says which route the next run takes. Two clubs: the
-- Maplewood Running Club on the hour, the Westbridge Running Club at half past.

local Events = {}

export type Phase = "Upcoming" | "Gathering" | "Active" | "Completed"

-- A point on a route, on the ground (x, z). `name`: a landmark the screens call it by ("the
-- gazebo"). `cross`: the stretch into this point crosses that crosswalk (Config/Pedestrians
-- CROSSWALKS id), so traffic gives way to the pacers there. `lane`: how far right of the middle the
-- pacers keep on the stretch into this point (Pedestrians.LANE unless it says; 0 where the way is
-- tight).
export type Checkpoint = { x: number, z: number, name: string?, cross: string?, lane: number? }

export type Rewards = { fitnessXp: number?, playerXp: number? }

export type Route = {
	id: string, -- (12ad) for tests and the Studio tools; never saved
	name: string, -- what the screens call it ("The Park Loop")
	radius: number, -- studs across from a checkpoint that count as reaching it
	rise: number, -- studs up or down from its ground
	checkpoints: { Checkpoint },
	-- (12ad) this route's time limit once the run starts, and its rewards for finishing
	durationSeconds: number,
	rewards: Rewards,
	-- (12ad) where the pacers come in by and wait when this route sets off the other way from the
	-- club's usual start (the event's Pacers `via` and `waitSpots` otherwise)
	pacerStart: { via: string, waitSpots: { { number } } }?,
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
	-- (2026-12-23) a second, shorter notice this many seconds before it (with notifyBefore)
	notifyAgain: number?,
	gatherSeconds: number,
	-- time allowed for the activity once it starts (kind "Route": each route has its own; this is
	-- the longest of them)
	durationSeconds: number,
	completedSeconds: number, -- how long "Completed" shows before the next Upcoming
	meetingPoint: { name: string, x: number, y: number, z: number, radius: number },
	minPlayers: number, -- real players needed (the run goes ahead with this many)
	rewards: Rewards, -- (kind "Route": each route has its own, so this is empty)
	-- kind "Route": the routes, taken in turn (12ad), each checkpoints reached in order
	routes: { Route }?,
	pacers: Pacers?, -- (they run whichever route the run takes)
	guests: Guests?, -- kind "Gathering": residents who come along
	-- A temporary banner over the way in to the meeting point while the event is on (the screens
	-- build it): its middle on the ground, and the yaw it faces (0 faces -Z). (2026-12-23) Its title
	-- is the event's name in capitals.
	banner: { x: number, z: number, yaw: number, width: number }?,
}

-- Fastest a player can really move (studs/s): above the top Fitness speed (21, Milestone 5A.3).
-- A checkpoint reached sooner than the straight distance at this speed doesn't count.
Events.MAX_SPEED = 24
-- A runner this far from the route for this long has left the event (no penalty).
Events.WANDER_STUDS = 150
-- How long that is. Generous: a player who respawns at the apartment has time to get back.
Events.WANDER_SECONDS = 30

-- (Julie, 2026-12-22: "i was on a job. i like the idea of a small notice for 10 sec or so and then
-- maybe another notice 1 min before the run starts") A small notice on the game screen, shown for
-- this long: notifyBefore seconds before the start, and again notifyAgain seconds before it. It
-- shows during a job too, and never pauses, covers or cancels it.
Events.NOTICE_SECONDS = 10
-- How often the server offers a notice again until the player's screen says it has shown it.
Events.NOTICE_RESEND = 10

-- The Maplewood Running Club's routes (12ad: four, in turn), on the paths and sidewalks, using the
-- crosswalks. Main Street runs east-west along z = 0, Maple Ave north-south along x = 0, north is
-- -z. Maplewood Park's loop is an oval round the fountain at (-150, -108), 30 by 56.

-- 1. The Park Loop (about 630 studs, no roads): north past the gazebo, a whole lap of the park loop
-- (east side down, west side up), down the east side again and out by the side path; along Main
-- Street's north sidewalk to the park gate, home up the promenade.
local PARK_LOOP_ROUTE: { Checkpoint } = {
	{ x = -150, z = -127 },
	{ x = -150, z = -165, name = "the gazebo" },
	{ x = -138.5, z = -159.7 },
	{ x = -128.8, z = -147.6 },
	{ x = -122.3, z = -129.4 },
	{ x = -120, z = -108 },
	{ x = -122.3, z = -86.6 },
	{ x = -128.8, z = -68.4 },
	{ x = -138.5, z = -56.3 },
	{ x = -150, z = -52 },
	{ x = -161.5, z = -56.3 },
	{ x = -171.2, z = -68.4 },
	{ x = -177.7, z = -86.6 },
	{ x = -180, z = -108 },
	{ x = -177.7, z = -129.4 },
	{ x = -171.2, z = -147.6 },
	{ x = -161.5, z = -159.7 },
	{ x = -150, z = -164 },
	{ x = -138.5, z = -159.7 },
	{ x = -128.8, z = -147.6 },
	{ x = -122.3, z = -129.4 },
	{ x = -120, z = -108 },
	{ x = -122.3, z = -86.6 },
	{ x = -128, z = -70 },
	{ x = -104.5, z = -70 },
	{ x = -103, z = -48 },
	{ x = -103, z = -21 },
	{ x = -127, z = -20, name = "the park gate" },
	{ x = -150, z = -20 },
	{ x = -150, z = -55 },
	{ x = -150, z = -93, name = "the fountain" },
}

-- 3. Main Street Shops (about 790 studs): route 2 the other way round without the Community
-- Center. Out the promenade and the park gate, east along Main Street, across it and along the Oak
-- Ln homes to the shops, back across, west across Maple Ave, and home through the park by the side
-- path, the park loop's east side and the gazebo.
local SHOPS_ROUTE: { Checkpoint } = {
	{ x = -150, z = -55 },
	{ x = -150, z = -20, name = "the park gate" },
	{ x = -103, z = -19 },
	{ x = -60, z = -19 },
	{ x = -19, z = -19 },
	{ x = -20, z = 19, cross = "MainWest", lane = 0 }, -- (the corner's street-name post)
	{ x = 20, z = 19, cross = "MapleSouth" },
	{ x = 44, z = 18.5, name = "Oak Ln" },
	{ x = 74, z = 19 },
	{ x = 74, z = -19, name = "Main Street shops", cross = "Shops" },
	{ x = 45, z = -19.5 },
	{ x = 20, z = -19 },
	{ x = -20, z = -19, cross = "MapleNorth" },
	{ x = -60, z = -19 },
	{ x = -103, z = -21 },
	{ x = -103, z = -48 },
	{ x = -104.5, z = -70 },
	{ x = -128, z = -70 },
	{ x = -122.3, z = -86.6 },
	{ x = -120, z = -108, name = "the park loop" },
	{ x = -122.3, z = -129.4 },
	{ x = -128.8, z = -147.6 },
	{ x = -138.5, z = -159.7 },
	{ x = -150, z = -165, name = "the gazebo" },
	{ x = -150, z = -124, name = "the fountain" },
}

-- 4. The Green and Birch Ct (about 1,050 studs): out the promenade and the park gate, across Main
-- Street, west to the green and across it to Birch Ct, east along Birch Ct, up Maple Ave's west
-- sidewalk, back across Main Street and home through the park gate.
local GREEN_BIRCH_ROUTE: { Checkpoint } = {
	{ x = -150, z = -80 },
	{ x = -150, z = -50 },
	{ x = -150, z = -20, name = "the park gate" },
	{ x = -103, z = -19 },
	{ x = -60, z = -19 },
	{ x = -20, z = -19 },
	{ x = -19, z = 19, cross = "MainWest", lane = 0 }, -- (the corner's street-name post)
	{ x = -60, z = 19 },
	{ x = -110, z = 19 },
	{ x = -160, z = 19 },
	{ x = -200, z = 19 },
	{ x = -200, z = 65, name = "the green" },
	{ x = -200, z = 113 },
	{ x = -150, z = 113, name = "Birch Ct" },
	{ x = -100, z = 113 },
	{ x = -60, z = 113 },
	{ x = -19.5, z = 113 },
	{ x = -19, z = 75 },
	{ x = -19, z = 40 },
	{ x = -19, z = 19 },
	{ x = -19, z = -19, cross = "MainWest", lane = 0 }, -- (the corner's street-name post)
	{ x = -60, z = -19 },
	{ x = -103, z = -19 },
	{ x = -150, z = -20 },
	{ x = -150, z = -55 },
	{ x = -150, z = -93, name = "the fountain" },
}

-- 2. Main Street and the Community Center (Milestone 5A.2's route, unchanged): from the fountain,
-- north past the gazebo, round the east side of the park loop, out by the side path; east along
-- Main Street and across Maple Ave;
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

-- The Westbridge Running Club's routes (12ad: five, in turn), from the running arch on the
-- Commons plaza (62, -515): the boulevard runs north-south along x = 0 (asphalt x -24..24), the
-- Commons loop path round the event lawn and the lake, Gateway Drive east-west at z -451..-419.
-- North is -z. Westbridge has no traffic yet; `cross` names the painted crosswalk a stretch uses
-- (Transport & Logistics' rectangles, checked by a Lune test), for when it does. No pacers yet.
-- Each route finishes 2.5 studs past the running arch, the way it comes in: a checkpoint's ground
-- is found from above (EventService, EventController), and the arch's banner frame, over
-- (62, -515) at 12.5 studs up, would be taken for it, so the finish could never count (Studio
-- Play, 2026-12-21). Its ring still reaches the arch.

-- 1. Over the Bridge (about 520 studs): north up the boulevard's east sidewalk, across Gateway
-- Drive, over the bridge, across the Maple Creek Trail crossing, back down the west sidewalk (round
-- the truck-route sign and the street-name post), across Gateway Drive and the boulevard, home.
local WB_BRIDGE_ROUTE: { Checkpoint } = {
	{ x = 40, z = -497 },
	{ x = 28.5, z = -490 },
	{ x = 28.5, z = -460 },
	{ x = 27.5, z = -452 },
	{ x = 27.5, z = -414, name = "Gateway Drive", cross = "GatewayEast" },
	{ x = 27.5, z = -405 },
	{ x = 28.5, z = -392 },
	{ x = 28.5, z = -385 },
	{ x = 25.5, z = -374 },
	{ x = 25.5, z = -340, name = "the bridge" },
	{ x = 25.5, z = -331 },
	{ x = -25.5, z = -331, name = "the Maple Creek Trail crossing", cross = "TrailCrossing" },
	{ x = -25.5, z = -340 },
	{ x = -25.5, z = -374 },
	{ x = -28.5, z = -385 },
	{ x = -28.5, z = -387.5 },
	{ x = -26.5, z = -392.5 },
	{ x = -26.5, z = -396 },
	{ x = -27.5, z = -405 },
	{ x = -27.5, z = -414 },
	{ x = -27.5, z = -456, name = "Gateway Drive", cross = "GatewayWest" },
	{ x = -27.5, z = -460 },
	{ x = -28.5, z = -464 },
	{ x = -28.5, z = -516 },
	{ x = 31.5, z = -515, cross = "LoopSouth" },
	{ x = 64.5, z = -515, name = "the running arch" },
}

-- 2. The Commons Loop (about 1,050 studs): the whole loop path, west past Town Hall, round the west
-- side, across the boulevard at the north crosswalk, round the east side past the event lawn, home.
local WB_LOOP_ROUTE: { Checkpoint } = {
	{ x = 55, z = -515 },
	{ x = 31.5, z = -515 },
	{ x = -31.5, z = -515, cross = "LoopSouth" },
	{ x = -90, z = -515 },
	{ x = -142.5, z = -515, name = "Town Hall" },
	{ x = -166, z = -515 },
	{ x = -175.2, z = -516.8 },
	{ x = -183, z = -522 },
	{ x = -188.2, z = -529.8 },
	{ x = -190, z = -539 },
	{ x = -190, z = -592, name = "the quarter mark" },
	{ x = -190, z = -646 },
	{ x = -188.2, z = -655.2 },
	{ x = -183, z = -663 },
	{ x = -175.2, z = -668.2 },
	{ x = -166, z = -670 },
	{ x = -100, z = -670 },
	{ x = -56, z = -670, name = "halfway" },
	{ x = -31.5, z = -670 },
	{ x = 31.5, z = -670, cross = "LoopNorth" },
	{ x = 100, z = -670 },
	{ x = 172, z = -670 },
	{ x = 181.2, z = -668.2 },
	{ x = 189, z = -663 },
	{ x = 194.2, z = -655.2 },
	{ x = 196, z = -646 },
	{ x = 196, z = -592, name = "the three-quarter mark" },
	{ x = 196, z = -539 },
	{ x = 194.2, z = -529.8 },
	{ x = 189, z = -522 },
	{ x = 181.2, z = -516.8 },
	{ x = 172, z = -515 },
	{ x = 110, z = -515 },
	{ x = 59.5, z = -515, name = "the running arch" },
}

-- 3. Commons East (about 630 studs, no roads): the east half of the loop round the event lawn,
-- past the bandstand, back down the boulevard's east sidewalk.
local WB_EAST_ROUTE: { Checkpoint } = {
	{ x = 69, z = -515 },
	{ x = 110, z = -515 },
	{ x = 172, z = -515 },
	{ x = 181.2, z = -516.8 },
	{ x = 189, z = -522 },
	{ x = 194.2, z = -529.8 },
	{ x = 196, z = -539 },
	{ x = 196, z = -592, name = "the event lawn" },
	{ x = 196, z = -646 },
	{ x = 194.2, z = -655.2 },
	{ x = 189, z = -663 },
	{ x = 181.2, z = -668.2 },
	{ x = 172, z = -670 },
	{ x = 110, z = -670, name = "the bandstand" },
	{ x = 31.5, z = -670 },
	{ x = 28.5, z = -668 },
	{ x = 28.5, z = -614 },
	{ x = 28.5, z = -560 },
	{ x = 28.5, z = -517 },
	{ x = 31.5, z = -515 },
	{ x = 64.5, z = -515, name = "the running arch" },
}

-- 4. Commons West (about 830 studs): across the boulevard, past Town Hall, round the west half of
-- the loop, by the lake's east path and the boulevard's west sidewalk, back across, home.
local WB_WEST_ROUTE: { Checkpoint } = {
	{ x = 55, z = -515 },
	{ x = 31.5, z = -515 },
	{ x = -31.5, z = -515, cross = "LoopSouth" },
	{ x = -90, z = -515 },
	{ x = -142.5, z = -515, name = "Town Hall" },
	{ x = -166, z = -515 },
	{ x = -175.2, z = -516.8 },
	{ x = -183, z = -522 },
	{ x = -188.2, z = -529.8 },
	{ x = -190, z = -539 },
	{ x = -190, z = -592, name = "the west side" },
	{ x = -190, z = -646 },
	{ x = -188.2, z = -655.2 },
	{ x = -183, z = -663 },
	{ x = -175.2, z = -668.2 },
	{ x = -166, z = -670 },
	{ x = -100, z = -670 },
	{ x = -31.5, z = -670 },
	{ x = -28.5, z = -668 },
	{ x = -28.5, z = -628 },
	{ x = -42, z = -628, name = "the lake" },
	{ x = -42, z = -600 },
	{ x = -42, z = -572 },
	{ x = -28.5, z = -572 },
	{ x = -28.5, z = -516 },
	{ x = 31.5, z = -515, cross = "LoopSouth" },
	{ x = 64.5, z = -515, name = "the running arch" },
}

-- 5. Town Hall and the Lake (about 750 studs): across the boulevard, past Town Hall, right round
-- the lake path past the deck, back by the boulevard's west sidewalk, across, home.
local WB_LAKE_ROUTE: { Checkpoint } = {
	{ x = 55, z = -515 },
	{ x = 31.5, z = -515 },
	{ x = -31.5, z = -515, cross = "LoopSouth" },
	{ x = -90, z = -515 },
	{ x = -142.5, z = -515, name = "Town Hall" },
	{ x = -142.5, z = -537, name = "the lake" },
	{ x = -161, z = -537 },
	{ x = -169.5, z = -539.3 },
	{ x = -175.7, z = -545.5 },
	{ x = -178, z = -554 },
	{ x = -178, z = -600 },
	{ x = -178, z = -641 },
	{ x = -175.7, z = -649.5 },
	{ x = -169.5, z = -655.7 },
	{ x = -161, z = -658 },
	{ x = -110, z = -658, name = "the deck" },
	{ x = -59, z = -658 },
	{ x = -50.5, z = -655.7 },
	{ x = -44.3, z = -649.5 },
	{ x = -42, z = -641 },
	{ x = -42, z = -600 },
	{ x = -42, z = -572 },
	{ x = -28.5, z = -572 },
	{ x = -28.5, z = -516 },
	{ x = 31.5, z = -515, cross = "LoopSouth" },
	{ x = 64.5, z = -515, name = "the running arch" },
}

-- A route of a club: checkpoints 9 studs across, 12 up or down. Time limits: the length at 9
-- studs/s (well below walking speed), up to the next 15 s, 2 minutes at most. Rewards: today's
-- rate per minute of running (100 Fitness XP and 25 XP for the 58.6 s Main Street route at walking
-- speed), times the route's own measured time; Fitness XP to the nearest 5 (Julie, 2026-12-21).
local function route(
	id: string,
	name: string,
	checkpoints: { Checkpoint },
	seconds: number,
	fitnessXp: number,
	playerXp: number
): Route
	return {
		id = id,
		name = name,
		radius = 9,
		rise = 12,
		checkpoints = checkpoints,
		durationSeconds = seconds,
		rewards = { fitnessXp = fitnessXp, playerXp = playerXp },
	}
end

-- The Maplewood routes that set off up the promenade: the pacers wait on the plaza's Main Street
-- side, so they don't run through the fountain (benches on every side: no way round it).
local FROM_PROMENADE = { via = "PL_N", waitSpots = { { -148.5, -94 }, { -151.5, -95 } } }
local SHOPS = route("Shops", "Main Street Shops", SHOPS_ROUTE, 90, 80, 20)
SHOPS.pacerStart = FROM_PROMENADE
local GREEN_BIRCH = route("GreenBirch", "The Green and Birch Ct", GREEN_BIRCH_ROUTE, 120, 110, 27)
GREEN_BIRCH.pacerStart = FROM_PROMENADE

Events.LIST = {
	{
		id = "RunningClub",
		displayName = "Maplewood Running Club",
		-- the fountain plaza (captures/atmosphere/3_park_fountain_wide.jpg, 600 x 300)
		image = "rbxassetid://120921303415903",
		icon = "🏃",
		blurb = "A friendly group run from the park fountain, every hour on the hour: four routes round Maplewood Park and Main Street, taken in turn. Go at your own pace.",
		kind = "Route",
		requires = { level = 3 },
		schedule = { period = 3600, offset = 0 }, -- every hour, on the hour
		notifyBefore = 300, -- at :55
		notifyAgain = 60, -- and at :59
		gatherSeconds = 60,
		-- Time allowed: each route's own, 2 minutes at most (your call, 2026-12-12). Nobody fails for
		-- not keeping up with the pacers.
		durationSeconds = 120,
		completedSeconds = 30,
		meetingPoint = { name = "the Maplewood Park fountain", x = -150, y = 0.35, z = -108, radius = 22 },
		minPlayers = 1,
		rewards = {},
		-- in turn, one a run (Util/EventClock.routeAt): midnight UTC the first, 1:00 the second, ...
		routes = {
			route("ParkLoop", "The Park Loop", PARK_LOOP_ROUTE, 75, 65, 16),
			route("MainStreet", "Main Street and the Community Center", RUNNING_CLUB_ROUTE, 120, 100, 25),
			SHOPS,
			GREEN_BIRCH,
		},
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
	-- (12ad, Julie's approval of 2026-12-21) Westbridge's own club, every hour at half past (the
	-- Maplewood club's 30-minute mark), from Level 11 (Westbridge's level). Its own statistics in
	-- the save; its runs count towards the Running Club achievements too. No pacers yet: the running
	-- arch on the Commons plaza is its start and finish. (2026-12-23, Julie: "are you going to put up
	-- the same sign you have for the maplewood run with the countdown?") Its own banner.
	{
		id = "WestbridgeRunningClub",
		displayName = "Westbridge Running Club",
		image = "rbxassetid://98036991062078",
		icon = "🏃",
		blurb = "Westbridge's own group run from the running arch on the Commons, every hour at half past: five routes round the Commons and the lake and over the bridge, taken in turn. No pacers yet, so go at your own pace.",
		kind = "Route",
		requires = { level = 11 },
		schedule = { period = 3600, offset = 1800 }, -- every hour at :30
		notifyBefore = 300, -- at :25
		notifyAgain = 60, -- and at :29
		gatherSeconds = 60,
		durationSeconds = 120, -- (each route's own; 2 minutes at most)
		completedSeconds = 30,
		-- the plaza in front of the running arch (its posts at (62, -509.5) and (62, -520.5))
		meetingPoint = {
			name = "the running arch on Westbridge Commons",
			x = 62,
			y = 0.8,
			z = -500,
			radius = 14,
		},
		minPlayers = 1,
		rewards = {},
		routes = {
			route("Bridge", "Over the Bridge", WB_BRIDGE_ROUTE, 60, 55, 14),
			route("CommonsLoop", "The Commons Loop", WB_LOOP_ROUTE, 120, 110, 28),
			route("CommonsEast", "Commons East", WB_EAST_ROUTE, 75, 65, 17),
			route("CommonsWest", "Commons West", WB_WEST_ROUTE, 105, 85, 22),
			route("Lake", "Town Hall and the Lake", WB_LAKE_ROUTE, 90, 80, 19),
		},
		-- (World, 2026-12-23) at the club plaza's north edge, over the way up from the running arch
		-- (the walk x 58..66), 7 studs from the arch's south post, both feet on the plaza's pavers
		-- (ground 0.8), inside the meeting circle; no tree, lamp or sign within reach
		banner = { x = 62, z = -502.5, yaw = 0, width = 15 },
	},
	-- (Milestone 8.2; docs/gameplay/MILESTONE_8_PLAN.md, section 5C) Maplewood's second scheduled
	-- community activity: a few minutes with the neighbors at the park gazebo. Stay to the end and it
	-- counts towards the Community achievements. No XP or money (your call, 2026-12-13).
	{
		id = "EveningSocial",
		displayName = "Evening Social",
		image = "rbxassetid://113374064310764",
		icon = "🎶",
		blurb = "Meet the neighbors at the park gazebo for a few minutes, every hour at a quarter to. Say hello, chat and dance with Roblox's emotes.",
		kind = "Gathering",
		requires = { level = 2 },
		schedule = { period = 3600, offset = 2700 }, -- every hour at :45 (the Running Club is at :00)
		notifyBefore = 300, -- at :40
		notifyAgain = 60, -- and at :44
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

-- (12ad) The route a run takes: `index` is the run's place in the club's turn (EventClock's
-- Run.route). nil for an event without routes.
function Events.routeFor(event: Event, index: number?): Route?
	local list = event.routes
	if not list or #list == 0 then
		return nil
	end
	return list[index or 1] or list[1]
end

-- (12ad) What finishing a run gives: its route's rewards, or the event's.
function Events.rewardsFor(event: Event, index: number?): Rewards
	local r = Events.routeFor(event, index)
	return if r then r.rewards else event.rewards
end

-- (12ad) The Running Clubs (every "Route" event): their runs all count towards the Running Club
-- achievements and the People app's runs.
Events.RUNNING_CLUBS = {} :: { string }
for _, event in Events.LIST do
	if event.kind == "Route" then
		table.insert(Events.RUNNING_CLUBS, event.id)
	end
end

return Events
