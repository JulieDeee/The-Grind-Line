--!strict
-- Vehicle traffic (Milestone 4C): the cars, SUVs, pickups and delivery vans driving through
-- Maplewood. They aren't anyone's: each one comes in at the end of a street, drives a random way
-- through town (keeping right, stopping at the stop lines, giving way to people on the
-- crosswalks and to whoever was at the junction first) and leaves at the end of another street.
--
-- TrafficService (server) drives them, a few times a second, with no physics: each vehicle is a
-- distance along its route and a speed. It writes each one's route once (as it comes in) and its
-- speed plan only when it changes (speed up, hold, slow to a speed); every player's screen works
-- out where it is from those and the server clock (TrafficController, Util/Drive). So everyone sees
-- the same traffic, and nothing is sent while a vehicle cruises.
--
-- They never collide with anything (they're drawn on each screen and nothing can touch them), so
-- they can't hurt, push or trap anyone. They slow and stop for players and people in the road,
-- and ease past someone who stays in the way. Places are world x and z on the road surface.
--
-- Built to grow: a vehicle is a type (TYPES, a body in ReplicatedStorage.Vehicles), a paint color
-- and a route. Player-owned vehicles, delivery and taxi jobs, business fleets and bigger districts
-- would add types, lanes and junctions here and their own owners in the service, not new drivers.

local Traffic = {}

----------------------------------------------------------------------------------------------------
-- How many are on the road at once, and how long before the next comes in after one leaves: set
-- per district in Config/Districts (Maplewood: 3).
----------------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------------
-- The vehicle library: ReplicatedStorage.Vehicles.<model>, each built from a Roblox vehicle at 75%
-- size with its seats, scripts, sounds and badges taken out (see docs/world/TRAFFIC.md). Sizes are
-- the body's, measured: length bumper to bumper, width mirror to mirror, axle distances from the
-- middle of the body (the screen reads the rest from the model). `weight` is how often each comes.
----------------------------------------------------------------------------------------------------
export type VehicleType = {
	model: string,
	length: number,
	width: number,
	frontAxle: number, -- how far ahead of the middle the front wheels are
	rearAxle: number, -- how far behind the middle the rear wheels are
	weight: number,
	colors: { string }, -- picked from at random (COLORS)
}

local ALL_COLORS = { "White", "Silver", "Black", "Charcoal", "Navy", "Burgundy", "DarkGreen" }

Traffic.TYPES = {
	Sedan = {
		model = "Sedan",
		length = 15.44,
		width = 6.44,
		frontAxle = 4.67,
		rearAxle = 4.6,
		weight = 4,
		colors = ALL_COLORS,
	},
	SUV = {
		model = "SUV",
		length = 15.66,
		width = 7.38,
		frontAxle = 4.73,
		rearAxle = 4.88,
		weight = 3,
		colors = ALL_COLORS,
	},
	Pickup = {
		model = "Pickup",
		length = 19.94,
		width = 7.94,
		frontAxle = 6.25,
		rearAxle = 6.02,
		weight = 2,
		colors = { "White", "Silver", "Black", "Charcoal", "Navy", "DarkGreen" },
	},
	Van = { -- a plain commercial delivery van: mostly white, as they are
		model = "Van",
		length = 19.65,
		width = 8.73,
		frontAxle = 6.45,
		rearAxle = 5.66,
		weight = 1,
		colors = { "White", "White", "White", "Silver", "Charcoal" },
	},
} :: { [string]: VehicleType }

-- Neutral, real-car paint.
Traffic.COLORS = {
	White = { 234, 234, 230 },
	Silver = { 168, 172, 178 },
	Black = { 24, 25, 28 },
	Charcoal = { 60, 62, 66 },
	Navy = { 30, 42, 74 },
	Burgundy = { 98, 24, 34 },
	DarkGreen = { 36, 60, 44 },
} :: { [string]: { number } }

----------------------------------------------------------------------------------------------------
-- Driving, in studs and seconds. A walker covers about 8 studs a second, so 26 is a steady
-- residential pace for this town's scale.
----------------------------------------------------------------------------------------------------
Traffic.SPEED = 26 -- cruising on the streets
Traffic.JUNCTION_SPEED = 16 -- going straight across a junction
Traffic.RIGHT_TURN_SPEED = 9
Traffic.LEFT_TURN_SPEED = 11
Traffic.CREEP_SPEED = 4 -- easing past someone who stays in the way
Traffic.ACCELERATION = 6
Traffic.BRAKING = 7 -- comfortable braking, planned for
Traffic.HARD_BRAKING = 28 -- the most it will ever brake (someone steps out right in front)
Traffic.GAP = 2 -- from a vehicle's front to the one it queues behind, beyond their half widths
Traffic.FOLLOW = 0.45 -- closes the gap to the vehicle ahead at this much of the gap a second
Traffic.STOP_SECONDS = 1.2 -- the full stop at a stop line before going on
Traffic.SIGNAL_AHEAD = 45 -- studs before a turn that the turn signal goes on

-- Someone standing in the road: wait this long for them to move, then ease past at CREEP_SPEED
-- (they can't be hurt or pushed; the vehicle doesn't touch anything) for EASE_SECONDS.
Traffic.PLAYER_WAIT = 5
Traffic.PERSON_WAIT = 8 -- the neighborhood's own people (customers, pedestrians)
Traffic.EASE_SECONDS = 6
-- Waiting on purpose (at a stop line for its turn, for people on a crosswalk, in a queue behind a
-- vehicle that's waiting too) takes seconds. A vehicle that hasn't moved for STUCK_SECONDS, far
-- longer than any of those, is stuck: first it's let through the junction it's held at, if that's
-- what holds it (a standing player is already eased past after PLAYER_WAIT). If it still
-- hasn't moved after STUCK_SECONDS more, it leaves and another comes in elsewhere, but only once
-- no player is within STUCK_SEEN studs of it, so nobody sees it vanish.
Traffic.STUCK_SECONDS = 25
Traffic.STUCK_SEEN = 90
-- Come in at the end of a street no player is within this many studs of, if there is one, and
-- never within ENTRY_CLEAR studs of another vehicle.
Traffic.ENTRY_UNSEEN = 110
Traffic.ENTRY_CLEAR = 40

Traffic.TICK = 0.1 -- seconds between the server's driving decisions

----------------------------------------------------------------------------------------------------
-- The streets. Every lane is a straight line from one end of a street to the other; vehicles keep
-- right (a lane's `at` is its line: z for east-west lanes, x for north-south ones). North is -z.
-- Main Street and Maple Avenue are 28 studs wide, Birch Court 20; the road surface is at ROAD_Y.
----------------------------------------------------------------------------------------------------
Traffic.ROAD_Y = 0.2
Traffic.EDGE = 242 -- where every street ends

export type Lane = {
	id: string,
	dx: number, -- the direction it runs
	dz: number,
	at: number,
}

Traffic.LANES = {
	{ id = "MainEast", dx = 1, dz = 0, at = 4.5 },
	{ id = "MainWest", dx = -1, dz = 0, at = -4.5 },
	{ id = "MapleSouth", dx = 0, dz = 1, at = -4.5 },
	{ id = "MapleNorth", dx = 0, dz = -1, at = 4.5 },
	{ id = "BirchEast", dx = 1, dz = 0, at = 130 },
	{ id = "BirchWest", dx = -1, dz = 0, at = 122 },
} :: { Lane }

-- Where streets cross: the box between the curbs. At an all-way stop everyone stops at the stop
-- line (stopBack studs before the box: the painted lines at Main and Maple are 21.9 from the
-- middle, past the crosswalks) before going on; elsewhere they slow and give way, stopping just
-- short of the box if they must.
export type Junction = {
	id: string,
	x: number,
	z: number,
	hx: number, -- half its size, east-west
	hz: number, -- and north-south
	allStop: boolean,
	stopBack: number,
}

Traffic.JUNCTIONS = {
	{ id = "MainMaple", x = 0, z = 0, hx = 14, hz = 14, allStop = true, stopBack = 8.3 },
	{ id = "MapleBirch", x = 0, z = 126, hx = 14, hz = 10, allStop = false, stopBack = 1 },
} :: { Junction }

-- How a vehicle chooses at a junction.
Traffic.TURN_CHANCE = { straight = 0.5, right = 0.25, left = 0.25 }

-- The painted crosswalks (the ids are Config/Pedestrians CROSSWALKS, whose walkers are asked about
-- through PedestrianService.crossing), as the stretch of road they cover. A vehicle stops with its
-- front `stopGap` short of one while anyone is on it or about to step onto it.
export type Crosswalk = {
	id: string,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	stopGap: number,
}

Traffic.CROSSWALKS = {
	{ id = "MapleNorth", x0 = -14, x1 = 14, z0 = -20, z1 = -14, stopGap = 2.3 },
	{ id = "MapleSouth", x0 = -14, x1 = 14, z0 = 14, z1 = 20, stopGap = 2.3 },
	{ id = "MainWest", x0 = -20, x1 = -14, z0 = -14, z1 = 14, stopGap = 2.3 },
	{ id = "MainEast", x0 = 14, x1 = 20, z0 = -14, z1 = 14, stopGap = 2.3 },
	{ id = "Shops", x0 = 73, x1 = 79, z0 = -14, z1 = 14, stopGap = 3.8 }, -- stop lines at 69.6, 82.4
} :: { Crosswalk }

----------------------------------------------------------------------------------------------------
-- Drawing, on each screen. Vehicles are drawn within DRAW_DISTANCE of the camera; beyond NEAR their
-- wheels, lights and signals aren't updated and they move FAR_RATE times a second. While frames
-- run slow (above SLOW_FRAME over a few seconds) the distance steps down through DRAW_LEVELS, and
-- back up when they're quick again (Config/Residents SLOW_FRAME and QUICK_FRAME). A body out of
-- range is kept for KEEP_SECONDS for the next vehicle of its type.
----------------------------------------------------------------------------------------------------
Traffic.DRAW_LEVELS = { 420, 260, 160 }
Traffic.NEAR = 150
Traffic.FAR_RATE = 20
Traffic.KEEP_SECONDS = 120
Traffic.SIGNAL_RATE = 1.5 -- turn signal flashes a second

-- A quiet engine, louder and higher as it speeds up, heard within SOUND_DISTANCE (the idle of the
-- Roblox vehicles the bodies come from).
Traffic.ENGINE_SOUND = "rbxassetid://6417198859"
Traffic.ENGINE_VOLUME = 0.35
Traffic.SOUND_DISTANCE = 70

return Traffic
