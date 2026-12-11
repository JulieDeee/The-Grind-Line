--!strict
-- Neighborhood pedestrians (Milestone 4B): the people out walking around Maplewood who aren't
-- customers. No names, phones, records, jobs or schedules: each one is a body from a small library
-- (TEMPLATES), a role (casual walk, dog walk, jog, shopping) and the next place they're headed.
--
-- PedestrianService (server) picks where each pedestrian goes next and writes it as a plan
-- (Util/Routine), exactly like the customers' plans; every player's screen draws them from it
-- (ResidentController, which draws both). So everyone in a server sees the same people in the
-- same places, and nothing is sent while they walk.
--
-- They keep to the public walking network below: sidewalks, park paths and the Community Center
-- walks, crossing streets only on the painted crosswalks (and looking both ways first). They never
-- go onto anyone's lot. Places are world x and z; the screen finds the ground.

local Pedestrians = {}

----------------------------------------------------------------------------------------------------
-- How many are out at once, by role. Raise these to fill the streets more.
----------------------------------------------------------------------------------------------------
Pedestrians.POPULATION = {
	casual = 5, -- strolling between the park, the shops, the corners and the green
	dog = 2, -- walking a dog (their own dog, nothing to do with the dog-walking job)
	jogger = 2, -- running laps of the park and the block
	shopper = 2, -- looking in the shop windows on Main Street
}

----------------------------------------------------------------------------------------------------
-- The body library: ReplicatedStorage.Pedestrians.<model>. A pedestrian takes one whose `roles`
-- include their role, preferring one nobody else is using.
----------------------------------------------------------------------------------------------------
export type Template = {
	model: string,
	kind: string, -- "man", "woman", "teen" or "senior": sets their walking speed
	roles: { [string]: boolean },
	-- The walk animation's own pace: studs a second at which its feet don't slide, measured on the
	-- body at its walkWeight (the customers' method, CHARACTER_STANDARD.md). The run's, for joggers.
	walkAnimationPace: number,
	runAnimationPace: number,
	-- How much of the walk shows over their standing pose, for natural-length steps, like the
	-- customers: 0.7 for adults and teenagers, 0.6 for seniors.
	walkWeight: number,
	-- Their size against the body as generated: teenagers 93%, as the generator makes them full
	-- adult height.
	size: number,
}

local function template(
	model: string,
	kind: string,
	roles: { string },
	walkPace: number,
	runPace: number?
): Template
	local set = {}
	for _, r in roles do
		set[r] = true
	end
	return {
		model = model,
		kind = kind,
		roles = set,
		walkAnimationPace = walkPace,
		runAnimationPace = runPace or 10.3,
		walkWeight = if kind == "senior" then 0.6 else 0.7,
		size = if kind == "teen" then 0.93 else 1,
	}
end

-- Paces measured on each body (Roblox's default R15 walk and run).
Pedestrians.TEMPLATES = {
	ManVest = template("ManVest", "man", { "casual", "dog" }, 7.7),
	ManHoodie = template("ManHoodie", "man", { "casual", "shopper", "dog" }, 7.8),
	ManRunner = template("ManRunner", "man", { "jogger" }, 7.7, 9.8),
	WomanCardigan = template("WomanCardigan", "woman", { "casual", "dog", "shopper" }, 7.9, 10.3),
	WomanTote = template("WomanTote", "woman", { "casual", "shopper" }, 8.2),
	WomanRunner = template("WomanRunner", "woman", { "jogger" }, 8.2, 10.7),
	TeenBoy = template("TeenBoy", "teen", { "casual", "jogger" }, 7.6, 10),
	TeenGirl = template("TeenGirl", "teen", { "casual", "shopper" }, 7.3),
	SeniorMan = template("SeniorMan", "senior", { "casual", "dog" }, 6.6),
	SeniorWoman = template("SeniorWoman", "senior", { "casual", "shopper" }, 5.3),
}

-- The animations they all share: Roblox's default R15 walk and run (free for any game) and the
-- standing ones made for the customers.
Pedestrians.ANIMATIONS = {
	Walk = "rbxassetid://507777826",
	Run = "rbxassetid://507767714",
	Idle = "rbxassetid://75408011142073",
	Look = "rbxassetid://96723954034422",
}

-- Walking speed (studs a second) by kind, at least and at most: each pedestrian gets their own.
Pedestrians.SPEEDS = {
	man = { 4.4, 5.2 },
	woman = { 4.2, 5 },
	teen = { 4.8, 5.6 },
	senior = { 3.4, 3.8 },
}
Pedestrians.DOG_PACE = 0.85 -- dog walkers stroll a little slower, the dog sets the pace
Pedestrians.SHOP_PACE = 0.92 -- window shoppers amble
Pedestrians.RUN_SPEED = { 9, 11 } -- joggers
-- Bodies come a little taller or shorter than the template (scale, at least and at most).
Pedestrians.SCALE = { 0.95, 1.05 }

-- A dog walker's dog: a breed from Config/DogWalks (the same models as the job's dogs, but its own
-- copy, drawn by itself: nothing to do with a job), a coat and a size.
Pedestrians.DOG_SIZE = { 0.85, 1.1 }

----------------------------------------------------------------------------------------------------
-- The walking network. Sidewalk lines: Main Street z -19.8 (north side: in from the street lamps
-- and planters at the curb) and 19 (south), Maple Ave x -19 (west) and 19 (east), Birch Ct z 113
-- (north side, toward the street, clear of the back-yard trees' low branches). The corners sit a
-- little back from the street-name posts, so people round them clear of the post. Crosswalk links
-- are listed in CROSSWALKS.
----------------------------------------------------------------------------------------------------
export type Link = { string } -- two node names
export type Crosswalk = { id: string, a: string, b: string }

local nodes: { [string]: { number } } = {
	-- Main Street, north sidewalk (west to east)
	N_W = { -226, -19.8 }, -- off the west end
	N_Park = { -150, -19.8 }, -- the park gate
	N_NW = { -19, -19 }, -- corner of Main St and Maple Ave
	N_NE = { 19, -19 },
	N_NE2 = { 21, -19.8 }, -- just past the corner, before the first street lamp
	N_Groc = { 57, -19.8 },
	N_CC = { 74.2, -19.8 }, -- the shop crosswalk (west of its lamp post) and the path to the center
	N_Bike = { 104, -19.8 },
	N_Cloth = { 129, -19.8 },
	N_E = { 226, -19.8 }, -- off the east end
	-- Main Street, south sidewalk
	S_W = { -226, 19 },
	S_Green = { -200, 19 }, -- the footpath across the green
	S_SW = { -19, 19 },
	S_SE = { 19, 19 },
	S_Shop = { 74.2, 19 },
	S_E = { 226, 19 },
	-- Maple Ave
	W_N = { -19, -226 }, -- off the north end, west side
	E_N = { 19, -226 }, -- east side
	E_CC = { 19, -118 }, -- in front of the Community Center
	W_Birch = { -19.5, 113 }, -- corners at Birch Ct (north side: there's no crosswalk over Birch Ct)
	E_Birch = { 19.5, 114 }, -- (east of Maple Ave a stud farther out: back-yard maples)
	-- Birch Ct, north sidewalk, and the footpath across the green to it
	B_Green = { -200, 113 },
	B_W = { -226, 113 },
	B_E = { 226, 114 },
	G_Mid = { -200, 65 },
	-- The Community Center: the path from Main Street to its south walk (a big maple overhangs the
	-- walks beyond, so they stop here)
	C_Corner = { 76, -68 },
	-- Shop windows (just off the sidewalk, clear of the owners' own spots)
	W_Groc = { 57, -27.5 },
	W_Bike = { 104, -26 },
	W_Cloth = { 129, -27 },
	-- Maplewood Park: the gazebo (the loop and the fountain below)
	P_Gazebo = { -150, -167 },
}

local links: { Link } = {
	-- Main Street north
	{ "N_W", "N_Park" },
	{ "N_Park", "N_NW" },
	{ "N_NE", "N_NE2" },
	{ "N_NE2", "N_Groc" },
	{ "N_Groc", "N_CC" },
	{ "N_CC", "N_Bike" },
	{ "N_Bike", "N_Cloth" },
	{ "N_Cloth", "N_E" },
	-- Main Street south
	{ "S_W", "S_Green" },
	{ "S_Green", "S_SW" },
	{ "S_SE", "S_Shop" },
	{ "S_Shop", "S_E" },
	-- Maple Ave
	{ "W_N", "N_NW" },
	{ "E_N", "E_CC" },
	{ "E_CC", "N_NE" },
	{ "S_SW", "W_Birch" },
	{ "S_SE", "E_Birch" },
	-- Birch Ct north and the green
	{ "B_W", "B_Green" },
	{ "B_Green", "W_Birch" },
	{ "E_Birch", "B_E" },
	{ "S_Green", "G_Mid" },
	{ "G_Mid", "B_Green" },
	-- Community Center
	{ "N_CC", "C_Corner" },
	-- shop windows
	{ "N_Groc", "W_Groc" },
	{ "N_Bike", "W_Bike" },
	{ "N_Cloth", "W_Cloth" },
}

-- The crosswalks (painted on the road, Roads in tools/build-map.luau). Pedestrians cross only here,
-- keeping CROSS_LANE to the right of the middle so both ways stay on the paint.
Pedestrians.CROSSWALKS = {
	{ id = "MapleNorth", a = "N_NW", b = "N_NE" }, -- across Maple Ave, north of Main St
	{ id = "MapleSouth", a = "S_SW", b = "S_SE" }, -- across Maple Ave, south of Main St
	{ id = "MainWest", a = "N_NW", b = "S_SW" }, -- across Main St, west of Maple Ave
	{ id = "MainEast", a = "N_NE", b = "S_SE" }, -- across Main St, east of Maple Ave
	{ id = "Shops", a = "N_CC", b = "S_Shop" }, -- across Main St at the shops
} :: { Crosswalk }
for _, c in Pedestrians.CROSSWALKS do
	table.insert(links, { c.a, c.b })
end

-- The park loop: an oval path around the fountain, centered (-150, -108), 30 studs across east to
-- west and 56 north to south, as 32 short straight stretches so walkers stay on it. R0 is nearest
-- Main Street, numbered clockwise seen from above (R8 east, R16 by the gazebo, R24 west).
local PARK = { x = -150, z = -108, rx = 30, rz = 56 }
local RING = 32
local function round(n: number): number
	return math.floor(n * 10 + 0.5) / 10
end
for i = 0, RING - 1 do
	local a = math.rad(i * 360 / RING)
	nodes[`R{i}`] = { round(PARK.x + PARK.rx * math.sin(a)), round(PARK.z + PARK.rz * math.cos(a)) }
	table.insert(links, { `R{i}`, `R{(i + 1) % RING}` })
end
-- The fountain: a place on each of its four sides, where the paths come in (between the benches;
-- there's no room to walk right round it). PL_N is nearest Main Street.
local PLAZA = 12.5
nodes.PL_N = { PARK.x, PARK.z + PLAZA }
nodes.PL_E = { PARK.x + PLAZA, PARK.z }
nodes.PL_S = { PARK.x, PARK.z - PLAZA }
nodes.PL_W = { PARK.x - PLAZA, PARK.z }
for _, l in
	{
		{ "N_Park", "R0" }, -- the path in from Main Street...
		{ "R0", "PL_N" }, -- ...on to the fountain
		{ "R8", "PL_E" }, -- the cross paths east and west
		{ "R24", "PL_W" },
		{ "PL_S", "R16" }, -- south to the gazebo
		{ "R16", "P_Gazebo" },
	}
do
	table.insert(links, l)
end

Pedestrians.nodes = nodes
Pedestrians.links = links
Pedestrians.PARK = PARK

-- Where pedestrians leave and come into the neighborhood (off the ends of the streets).
Pedestrians.EDGES = { "N_W", "N_E", "S_W", "S_E", "W_N", "E_N", "B_W", "B_E" }
-- Seconds away before coming back in (as someone else), at least and at most.
Pedestrians.AWAY_SECONDS = { 6, 20 }

-- Studs to the right of a path's middle they keep to, so people walking opposite ways pass each
-- other instead of walking through each other. On crosswalks a little less, to stay on the paint.
Pedestrians.LANE = 1.1
Pedestrians.CROSS_LANE = 0.8

----------------------------------------------------------------------------------------------------
-- Where they stop, by role. `face`: a point to look toward. `property`: a job there (Config/NPCs
-- address) keeps them from stopping there until it's done. Only one pedestrian stops at a place
-- at a time.
----------------------------------------------------------------------------------------------------
export type Stop = {
	at: string,
	pose: string,
	seconds: { number },
	face: { number }?,
	property: string?,
	weights: { [string]: number }, -- by role
}

local FOUNTAIN = { PARK.x, PARK.z }
local function stop(
	at: string,
	pose: string,
	seconds: { number },
	face: { number }?,
	property: string?,
	weights: { [string]: number }
): Stop
	return { at = at, pose = pose, seconds = seconds, face = face, property = property, weights = weights }
end

Pedestrians.STOPS = {
	-- the fountain, from four sides
	stop("PL_N", "Look", { 6, 14 }, FOUNTAIN, "Maplewood Park", { casual = 2, dog = 1 }),
	stop("PL_E", "Idle", { 6, 14 }, FOUNTAIN, "Maplewood Park", { casual = 1.5, dog = 1 }),
	stop("PL_S", "Look", { 6, 14 }, FOUNTAIN, "Maplewood Park", { casual = 1.5, shopper = 0.5 }),
	stop("PL_W", "Idle", { 6, 14 }, FOUNTAIN, "Maplewood Park", { casual = 1, dog = 1 }),
	-- around the park
	stop("P_Gazebo", "Look", { 6, 12 }, { -150, -177 }, "Maplewood Park", { casual = 1.5, dog = 1 }),
	stop("R8", "Look", { 4, 9 }, { -90, -95 }, "Maplewood Park", { casual = 1, dog = 1.5 }),
	stop("R20", "Idle", { 4, 9 }, FOUNTAIN, "Maplewood Park", { dog = 1.5, casual = 0.5 }),
	stop("R28", "Look", { 4, 9 }, { -200, -90 }, "Maplewood Park", { dog = 1.5, casual = 0.5 }),
	stop("N_Park", "Idle", { 3, 7 }, { -150, -60 }, nil, { casual = 0.7, dog = 0.7 }),
	-- shop windows
	stop("W_Groc", "Look", { 8, 18 }, { 57, -34 }, "Maple Market", { shopper = 3, casual = 0.7 }),
	stop("W_Bike", "Look", { 8, 18 }, { 104, -34 }, "Spoke & Pedal", { shopper = 2, casual = 0.7 }),
	stop("W_Cloth", "Look", { 8, 18 }, { 129, -34 }, "Threads", { shopper = 3, casual = 0.7 }),
	-- the Community Center and the streets
	stop(
		"C_Corner",
		"Look",
		{ 5, 10 },
		{ 76, -90 },
		"Community Center",
		{ casual = 1, shopper = 0.5, dog = 0.5 }
	),
	stop("G_Mid", "Look", { 4, 8 }, { -170, 65 }, nil, { casual = 0.7, dog = 1.5 }),
	stop("S_Shop", "Idle", { 3, 7 }, { 76, -40 }, nil, { casual = 0.5, shopper = 0.7 }),
	stop("E_CC", "Look", { 4, 8 }, { 40, -118 }, nil, { casual = 0.7, dog = 0.7 }),
	stop("E_Birch", "Idle", { 3, 7 }, { 18, 160 }, nil, { casual = 0.5, dog = 1 }),
	stop("W_Birch", "Idle", { 3, 7 }, { -60, 112 }, nil, { dog = 1 }),
}

-- Joggers run on from one of these to another, with no stops (now and then a short breather).
Pedestrians.JOG_TO = {
	"R0",
	"R8",
	"R16",
	"R24",
	"N_Park",
	"S_Green",
	"B_Green",
	"W_Birch",
	"S_SW",
	"N_NE",
	"E_Birch",
}
Pedestrians.JOG_BREATHER = { chance = 0.15, seconds = { 4, 8 } }

-- How each role behaves between stops.
export type Manner = {
	exit: number, -- chance, after a stop, of heading off out of the neighborhood
	pause: number, -- chance of a short pause partway along a longer walk
	pausePose: string,
	pauseSeconds: { number },
	lookBothWays: { number }, -- seconds stood at the curb before a crosswalk
}
Pedestrians.MANNERS = {
	casual = {
		exit = 0.12,
		pause = 0.3,
		pausePose = "Look",
		pauseSeconds = { 2, 4 },
		lookBothWays = { 1, 2.2 },
	},
	dog = { exit = 0.08, pause = 0.6, pausePose = "Idle", pauseSeconds = { 2, 5 }, lookBothWays = { 1, 2.2 } },
	shopper = {
		exit = 0.15,
		pause = 0.15,
		pausePose = "Look",
		pauseSeconds = { 2, 3 },
		lookBothWays = { 1, 2 },
	},
	jogger = { exit = 0.1, pause = 0, pausePose = "Idle", pauseSeconds = { 0, 0 }, lookBothWays = { 0.4, 1 } },
} :: { [string]: Manner }
Pedestrians.PAUSE_MIN_WALK = 24 -- studs: shorter walks go straight there

----------------------------------------------------------------------------------------------------
-- Drawing (ResidentController): pedestrians have their own distance and count, stepped down with
-- the customers' when a screen's frames run slow (Config/Residents DRAW_LEVELS, same levels).
----------------------------------------------------------------------------------------------------
Pedestrians.DRAW_LEVELS = {
	{ distance = 180, count = 12 },
	{ distance = 120, count = 6 },
	{ distance = 80, count = 3 },
}
-- On screen they step around customers and each other when they'd otherwise touch (studs).
Pedestrians.PERSONAL_SPACE = 2.2

-- The definition a screen draws a pedestrian with: the template's model and paces, the shared
-- animations.
function Pedestrians.look(templateName: string): Template?
	return Pedestrians.TEMPLATES[templateName]
end

return Pedestrians
