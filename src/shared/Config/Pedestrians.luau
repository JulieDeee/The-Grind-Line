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
--
-- Since Milestone 4D they also go inside: the three Main Street shops (browsing, then often the
-- counter before they leave) and the Community Center lobby, through the front doors, which open
-- for them (DOORS, DoorwayService). And they sit on the park and forecourt benches now and then.

local Pedestrians = {}

----------------------------------------------------------------------------------------------------
-- How many are out at once, by role, and how long before someone new walks in after one leaves:
-- set per district in Config/Districts (Maplewood: 6 at once).
----------------------------------------------------------------------------------------------------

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
	-- Sitting (Milestone 4D): how high their root sits above the seat, so the backs of their thighs
	-- rest on it. Measured on each body in the sitting pose: the hips and knees come level about a
	-- stud below the root, and the thigh's thickness takes it the rest of the way.
	sitLift: number,
}

local function template(
	model: string,
	kind: string,
	roles: { string },
	walkPace: number,
	runPace: number?,
	sitLift: number?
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
		sitLift = sitLift or 1.35,
	}
end

-- Paces measured on each body (Roblox's default R15 walk and run), and how high each sits.
Pedestrians.TEMPLATES = {
	ManVest = template("ManVest", "man", { "casual", "dog" }, 7.7, nil, 1.4),
	ManHoodie = template("ManHoodie", "man", { "casual", "shopper", "dog" }, 7.8, nil, 1.3),
	ManRunner = template("ManRunner", "man", { "jogger" }, 7.7, 9.8, 1.4),
	WomanCardigan = template("WomanCardigan", "woman", { "casual", "dog", "shopper" }, 7.9, 10.3, 1.35),
	WomanTote = template("WomanTote", "woman", { "casual", "shopper" }, 8.2, nil, 1.35),
	WomanRunner = template("WomanRunner", "woman", { "jogger" }, 8.2, 10.7, 1.35),
	TeenBoy = template("TeenBoy", "teen", { "casual", "jogger" }, 7.6, 10, 1.25),
	TeenGirl = template("TeenGirl", "teen", { "casual", "shopper" }, 7.3, nil, 1.35),
	SeniorMan = template("SeniorMan", "senior", { "casual", "dog" }, 6.6, nil, 1.5),
	SeniorWoman = template("SeniorWoman", "senior", { "casual", "shopper" }, 5.3, nil, 1.55),
}

-- The animations they all share: Roblox's default R15 walk, run and sit (free for any game) and
-- the standing ones made for the customers.
Pedestrians.ANIMATIONS = {
	Walk = "rbxassetid://507777826",
	Run = "rbxassetid://507767714",
	Idle = "rbxassetid://75408011142073",
	Look = "rbxassetid://96723954034422",
	Sit = "rbxassetid://2506281703",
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

----------------------------------------------------------------------------------------------------
-- Inside (Milestone 4D). Each building's front door has a spot out front and one just inside; the
-- link between them is a doorway, walked down the middle (no keeping right) so nobody brushes the
-- frame. The spots inside keep to the aisles, clear of the fixtures, and away from the counters'
-- purchase points and the Community Center's service points (KEEP_CLEAR), which later milestones
-- use. The owners have their own spots (Config/Residents), so nobody stands where they work.
----------------------------------------------------------------------------------------------------
local inside: { [string]: { number } } = {
	-- Maple Market (the door at x 49; the counter by the west wall, two aisles of shelves, the
	-- dairy case, bakery and cooler along the back, cereal on the east wall, produce in the windows)
	M_Out = { 49, -30 },
	M_In = { 49, -41.5 },
	M_Mid = { 49, -46 },
	M_Back = { 49, -57.5 },
	M_Produce = { 65, -41.5 },
	M_Aisle = { 45.5, -50.5 },
	M_Bakery = { 45, -58 },
	M_Dairy = { 38, -58 },
	M_Drinks = { 63, -58 },
	M_Canned = { 31.5, -53 },
	M_Cereal = { 66.5, -50 },
	M_Checkout = { 39.2, -43.5 }, -- beside the purchase point (x 34.9-37.7), facing the till
	-- Spoke & Pedal (the door at x 111.5; bicycles on the floor at x 88, 94 and 100 and up on the
	-- back wall, the counter at the back right)
	K_Out = { 111.5, -30 },
	K_In = { 111.5, -41.5 },
	K_Window = { 100, -40.8 },
	K_BikeNear = { 102.5, -47 },
	K_BikeFar = { 90.5, -47 },
	K_FarNorth = { 91, -41.5 }, -- round the bicycle at x 94
	K_FarSouth = { 91, -52.5 },
	K_Wall = { 95, -58.5 },
	K_Counter = { 103.6, -52.2 }, -- west of the purchase point (x 106-114)
	-- Threads (the door at x 135; two rows of three racks, the counter at the back left)
	T_Out = { 135, -30 },
	T_In = { 135, -41.5 },
	T_Window = { 148, -40.8 },
	T_North = { 143, -44 },
	T_NorthEast = { 152.5, -44 },
	T_Mid = { 143, -50 },
	T_MidEast = { 152.5, -50 },
	T_SouthEast = { 152.5, -55.8 },
	T_Rack1 = { 157.5, -43.8 },
	T_Rack2 = { 157.5, -50 },
	T_Rack3 = { 137.5, -50 },
	T_Rack4 = { 157.5, -55.8 },
	T_Counter = { 144.2, -55.5 }, -- east of the purchase point (x 134-142)
	-- The Community Center: the front walk, the portico and the lobby (the door at z -118)
	C_Front = { 31, -118 },
	C_Porch = { 41, -118 },
	C_Lobby = { 52, -118 },
	C_Board = { 59.5, -128.9 }, -- the job board (its service point ends at z -130.5)
	C_Notices = { 56.5, -106.5 }, -- the notice board over the south bench
}
for name, p in inside do
	nodes[name] = p
end
for _, l in
	{
		-- Maple Market
		{ "N_Groc", "M_Out" },
		{ "M_In", "M_Mid" },
		{ "M_In", "M_Produce" },
		{ "M_In", "M_Checkout" },
		{ "M_Mid", "M_Aisle" },
		{ "M_Mid", "M_Back" },
		{ "M_Back", "M_Bakery" },
		{ "M_Back", "M_Dairy" },
		{ "M_Back", "M_Drinks" },
		{ "M_Dairy", "M_Canned" },
		{ "M_Drinks", "M_Cereal" },
		-- Spoke & Pedal
		{ "N_Bike", "K_Out" },
		{ "K_In", "K_Window" },
		{ "K_In", "K_BikeNear" },
		{ "K_Window", "K_FarNorth" },
		{ "K_FarNorth", "K_BikeFar" },
		{ "K_BikeFar", "K_FarSouth" },
		{ "K_FarSouth", "K_Wall" },
		{ "K_Wall", "K_Counter" },
		{ "K_BikeNear", "K_Counter" },
		-- Threads
		{ "N_Cloth", "T_Out" },
		{ "T_In", "T_Window" },
		{ "T_In", "T_North" },
		{ "T_North", "T_NorthEast" },
		{ "T_NorthEast", "T_Rack1" },
		{ "T_North", "T_Mid" },
		{ "T_Mid", "T_Rack3" },
		{ "T_Mid", "T_Counter" },
		{ "T_NorthEast", "T_MidEast" },
		{ "T_MidEast", "T_Rack2" },
		{ "T_MidEast", "T_SouthEast" },
		{ "T_SouthEast", "T_Rack4" },
		-- the Community Center
		{ "E_CC", "C_Front" },
		{ "C_Front", "C_Porch" },
		{ "C_Lobby", "C_Board" },
		{ "C_Lobby", "C_Notices" },
	}
do
	table.insert(links, l)
end

-- The front doors: walked straight through the middle. `door` is the door model's path under
-- Workspace; DoorwayService opens it for anyone (a pedestrian or a customer) about to pass.
export type Doorway = { a: string, b: string, door: { string }, x: number, z: number }
Pedestrians.DOORWAYS = {
	{
		a = "M_Out",
		b = "M_In",
		door = { "MainStreet", "Grocery", "Building", "FrontWall", "Entrance", "Door" },
		x = 49,
		z = -38.5,
	},
	{
		a = "K_Out",
		b = "K_In",
		door = { "MainStreet", "BikeShop", "Building", "FrontWall", "Entrance", "Door" },
		x = 111.5,
		z = -38.6,
	},
	{
		a = "T_Out",
		b = "T_In",
		door = { "MainStreet", "Clothing", "Building", "FrontWall", "Entrance", "Door" },
		x = 135,
		z = -38.5,
	},
	{
		a = "C_Porch",
		b = "C_Lobby",
		door = { "CommunityCenter", "CenterBlock", "Building", "FrontWall", "Door" },
		x = 46.5,
		z = -118,
	},
} :: { Doorway }
for _, d in Pedestrians.DOORWAYS do
	table.insert(links, { d.a, d.b })
end
-- How near (studs) someone comes before the door opens for them, and how far ahead (seconds) it
-- looks, so it's open before they reach it.
Pedestrians.DOOR_REACH = 4
Pedestrians.DOOR_AHEAD = 1.5

-- Other tight ways that are walked down the middle too (no keeping right): between Threads' racks
-- to its counter.
Pedestrians.NARROW = { { "T_Mid", "T_Counter" } }

-- Where nobody stands or walks (x0, z0, x1, z1): the counters, their purchase points and the
-- Community Center's desk and service points, kept clear for players (tested, with every
-- customer's spots too).
Pedestrians.KEEP_CLEAR = {
	{ 32.1, -47.2, 37.7, -39.8 }, -- Maple Market: the counter and its checkout point
	{ 105.8, -56.4, 114.2, -50.8 }, -- Spoke & Pedal: the counter and the bicycle purchase point
	{ 133.8, -59.4, 142.2, -53.8 }, -- Threads: the counter and its checkout point
	{ 207.8, -57.4, 215.2, -51.8 }, -- Hartwell Hardware: the counter and its purchase point
	{ 72.4, -125, 78.3, -111 }, -- the City Contracts desk and its service point
	{ 52, -134, 61, -130.5 }, -- the job board's service point
}

----------------------------------------------------------------------------------------------------
-- Benches (Milestone 4D): somewhere to sit for a while. Each bench is where it stands in the place
-- (its pivot on the ground, x and z) and the way a sitter faces (its look direction). They walk to
-- a spot just in front, turn round, sit down on the seat just in front of the backrest, and
-- stand up at the front spot again when they go. The park's are on the loop path's outer edge,
-- facing in; the Community Center's either side of its front walk.
----------------------------------------------------------------------------------------------------
export type Bench = { id: string, x: number, z: number, lx: number, lz: number, from: string? }
Pedestrians.BENCHES = {
	{ id = "P_BenchNE", x = -118.8, z = -83.3, lx = -0.97, lz = -0.24 },
	{ id = "P_BenchNW", x = -181.2, z = -83.3, lx = 0.97, lz = -0.24 },
	{ id = "P_BenchSW", x = -181.2, z = -132.7, lx = 0.97, lz = 0.24 },
	{ id = "P_BenchSE", x = -118.8, z = -132.7, lx = -0.97, lz = 0.24 },
	{ id = "P_BenchN1", x = -133, z = -55.6, lx = -0.7, lz = -0.71 },
	{ id = "P_BenchN2", x = -167, z = -55.6, lx = 0.7, lz = -0.71 },
	{ id = "P_BenchS2", x = -167, z = -160.4, lx = 0.7, lz = 0.71 },
	{ id = "P_BenchS1", x = -133, z = -160.4, lx = -0.7, lz = 0.71 },
	{ id = "C_BenchNorth", x = 27, z = -110.5, lx = 0, lz = -1, from = "C_Front" },
	{ id = "C_BenchSouth", x = 27, z = -125.5, lx = 0, lz = 1, from = "C_Front" },
} :: { Bench }
Pedestrians.BENCH_FRONT = 1.3 -- studs in front of the bench where they stand, off the seat edge
Pedestrians.BENCH_SEAT = 0.2 -- studs in front of the bench's middle where they sit
-- The bench's front spot and its seat.
function Pedestrians.benchSpots(b: Bench): ({ number }, { number })
	local f, s = Pedestrians.BENCH_FRONT, Pedestrians.BENCH_SEAT
	return { round(b.x + b.lx * f), round(b.z + b.lz * f) }, { b.x + b.lx * s, b.z + b.lz * s }
end
for _, b in Pedestrians.BENCHES do
	local front = Pedestrians.benchSpots(b)
	nodes[b.id] = front
	-- reached from the nearest point of the park loop, unless it says where from
	local from = b.from
	if not from then
		local best = math.huge
		for i = 0, RING - 1 do
			local r = nodes[`R{i}`]
			local d = (r[1] - front[1]) ^ 2 + (r[2] - front[2]) ^ 2
			if d < best then
				from, best = `R{i}`, d
			end
		end
	end
	table.insert(links, { from :: string, b.id })
end

Pedestrians.nodes = nodes
Pedestrians.links = links
Pedestrians.PARK = PARK

-- Where pedestrians leave and come into the neighborhood (off the ends of the streets).
Pedestrians.EDGES = { "N_W", "N_E", "S_W", "S_E", "W_N", "E_N", "B_W", "B_E" }
-- (How long they're away before coming back in as someone else: Config/Districts pedestrianAway.)

-- Someone with nowhere to go next (no way there from where they stand): they look around where
-- they are for a moment and try again (WAIT seconds). After TRIES goes they head off out of the
-- neighborhood, out of sight: only once no player is within SEEN studs, so nobody sees them
-- vanish. Someone holding still at a stop, on a bench or at a curb is waiting on purpose, not
-- stuck.
Pedestrians.STUCK = { WAIT = { 3, 6 }, TRIES = 3, SEEN = 90 }
-- A plan that ran out this long ago (seconds) without a next one counts as stuck too.
Pedestrians.OVERDUE = 3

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
	-- Milestone 4D:
	area: string?, -- inside a building: after it they often stay for another stop there (STAY)
	checkout: boolean?, -- a shop's counter: after it they leave the building
	busyWith: string?, -- a job (Config/Jobs id) that keeps them away while anyone has one running
	sit: { number }?, -- a bench seat: they sit there facing `face`, then stand up at `at`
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

-- Inside (Milestone 4D): browsing the shops and the Community Center lobby. Shoppers mostly; a
-- stroller now and then. Dog walkers stay out (no dogs in the shops).
local function browse(
	area: string,
	property: string,
	at: string,
	face: { number },
	seconds: { number },
	weights: { [string]: number }
): Stop
	local s = stop(at, "Look", seconds, face, property, weights)
	s.area = area
	return s
end
local SHOPPING = { shopper = 1, casual = 0.12 }
local LOBBY = { shopper = 0.3, casual = 0.3 }
local function scaled(w: { [string]: number }, k: number): { [string]: number }
	local out = {}
	for role, n in w do
		out[role] = n * k
	end
	return out
end
for _, s in
	{
		-- Maple Market
		browse("Market", "Maple Market", "M_Produce", { 65, -37 }, { 8, 15 }, scaled(SHOPPING, 1)),
		browse("Market", "Maple Market", "M_Aisle", { 41, -50.5 }, { 8, 15 }, scaled(SHOPPING, 0.8)),
		browse("Market", "Maple Market", "M_Bakery", { 45, -63 }, { 6, 12 }, scaled(SHOPPING, 0.8)),
		browse("Market", "Maple Market", "M_Dairy", { 38, -63 }, { 6, 12 }, scaled(SHOPPING, 0.7)),
		browse("Market", "Maple Market", "M_Drinks", { 63, -63 }, { 6, 12 }, scaled(SHOPPING, 0.7)),
		browse("Market", "Maple Market", "M_Canned", { 27, -53 }, { 6, 12 }, scaled(SHOPPING, 0.5)),
		browse("Market", "Maple Market", "M_Cereal", { 71, -50 }, { 6, 12 }, scaled(SHOPPING, 0.5)),
		-- Spoke & Pedal
		browse("Bikes", "Spoke & Pedal", "K_Window", { 100, -37 }, { 8, 15 }, scaled(SHOPPING, 0.8)),
		browse("Bikes", "Spoke & Pedal", "K_BikeNear", { 100, -47 }, { 10, 18 }, scaled(SHOPPING, 1)),
		browse("Bikes", "Spoke & Pedal", "K_BikeFar", { 88, -47 }, { 10, 18 }, scaled(SHOPPING, 0.8)),
		browse("Bikes", "Spoke & Pedal", "K_Wall", { 95, -63 }, { 6, 12 }, scaled(SHOPPING, 0.5)),
		-- Threads
		browse("Clothes", "Threads", "T_Window", { 148, -37 }, { 8, 15 }, scaled(SHOPPING, 0.8)),
		browse("Clothes", "Threads", "T_Rack1", { 157.5, -47 }, { 8, 15 }, scaled(SHOPPING, 0.8)),
		browse("Clothes", "Threads", "T_Rack2", { 157.5, -53 }, { 8, 15 }, scaled(SHOPPING, 0.8)),
		browse("Clothes", "Threads", "T_Rack3", { 137.5, -47 }, { 8, 15 }, scaled(SHOPPING, 0.8)),
		browse("Clothes", "Threads", "T_Rack4", { 157.5, -53 }, { 8, 15 }, scaled(SHOPPING, 0.6)),
		-- the Community Center lobby
		browse("Center", "Community Center", "C_Board", { 59.5, -134 }, { 8, 16 }, LOBBY),
		browse("Center", "Community Center", "C_Notices", { 56.5, -102 }, { 6, 12 }, LOBBY),
	}
do
	table.insert(Pedestrians.STOPS, s)
end
-- The shop counters: after browsing, they often step up to the counter for a moment, then leave.
-- (Nobody buys anything yet.) The market's stays free while a grocery order waits there, and
-- Threads' while one of its orders does.
for _, c in
	{
		{ "Market", "Maple Market", "M_Checkout", { 33, -43.5 }, "GroceryDelivery" },
		{ "Bikes", "Spoke & Pedal", "K_Counter", { 110, -52.2 } },
		{ "Clothes", "Threads", "T_Counter", { 138, -55.2 }, "ThreadsDelivery" },
	}
do
	local s = stop(c[3], "Idle", { 5, 10 }, c[4], c[2], { shopper = 0.1 })
	s.area, s.checkout, s.busyWith = c[1], true, c[5]
	table.insert(Pedestrians.STOPS, s)
end
-- Chance, after a stop inside a building, of another stop in there (a shop's counter included).
Pedestrians.STAY = 0.7
-- Of those, the chance it is the shop's counter (when there is one and it's free).
Pedestrians.TO_COUNTER = 0.45

-- The benches: a sit of a while. Strollers like them most; some dog walkers rest too (the dog sits
-- by them); now and then a shopper.
for _, b in Pedestrians.BENCHES do
	local front, seat = Pedestrians.benchSpots(b)
	local park = string.sub(b.id, 1, 2) == "P_"
	local s = stop(
		b.id,
		"Sit",
		{ 15, 35 },
		{ front[1] + b.lx * 10, front[2] + b.lz * 10 },
		if park then "Maplewood Park" else "Community Center",
		if park then { casual = 0.6, dog = 0.35, shopper = 0.15 } else { casual = 0.4, shopper = 0.2 }
	)
	s.sit = seat
	table.insert(Pedestrians.STOPS, s)
end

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
