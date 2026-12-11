--!strict
-- The customers' bodies (Milestone 4A, docs/world/CHARACTER_STANDARD.md): which character model
-- each customer has, the places on their property they spend time, the walks between them and
-- what they do there. Keyed by the customer's id in Config/NPCs: a resident is never a new
-- customer record, only that customer's body (tested). Their name, portrait, jobs, relationship
-- and saved stats stay in Config/NPCs and the player's data, untouched.
--
-- ResidentService (server) picks what each resident does next and writes it as a plan
-- (Util/Routine); every player's screen draws them from it (ResidentController). Places are world
-- x and z; the screen finds the ground. Facing is a point to look toward.
--
-- All 17 customers. Mrs. Henderson was the prototype and set the standard for the rest.

export type Activity = {
	id: string,
	at: string, -- a node in `nodes`
	pose: string, -- an animation in `animations`
	seconds: { number }, -- how long, at least and at most
	weight: number, -- how likely it's picked next (never the same one twice in a row)
	face: { number }?, -- a point to face while doing it (x, z)
	-- Waiting spots (`safe`) only: another spot off the work they move over to now and then, and
	-- whether there's room for a small step about (open ground: not behind a counter or on a porch).
	also: string?,
	roam: boolean?,
}

export type Resident = {
	npcId: string, -- Config/NPCs id
	model: string, -- ReplicatedStorage.Residents.<model>
	property: string, -- the address their jobs reserve (Config/NPCs address)
	walkSpeed: number, -- studs a second
	animations: { [string]: string }, -- pose name -> animation asset id ("Walk", "Idle" required)
	-- How fast each animation plays (1 = as made). The walk is matched to the walk speed.
	animationSpeeds: { [string]: number }?,
	-- The walk animation's own pace: studs a second at which its feet don't slide.
	walkAnimationPace: number,
	-- Degrees to straighten their back while walking, if the walk leans more than suits them.
	walkUpright: number?,
	-- How much of the walk animation shows (0-1). Below 1 their standing pose stays mixed in
	-- underneath, for shorter, gentler steps and calmer arms. walkAnimationPace is measured with it.
	walkWeight: number?,
	nodes: { [string]: { number } }, -- named spots (x, z)
	links: { { string } }, -- which spots connect by a straight walk
	activities: { Activity },
	-- On longer walks, sometimes a short pause partway (looking about).
	pause: { chance: number, seconds: { number }, pose: string, minWalk: number },
	-- While a player has an accepted job at their property: where they go instead (by job id,
	-- or `default`), keeping out of the way. They walk there; they never vanish or jump.
	safe: { [string]: Activity },
}

-- Mrs. Henderson, 16 Oak Ln (a Cape Cod). Her lot runs x 22-86, z 22-108; the front walk is
-- x 42-47, the porch steps start at z 63, the beds lie either side of the porch at z 64.4-68.6.
local HENDERSON: Resident = {
	npcId = "Henderson",
	model = "Henderson",
	property = "16 Oak Ln",
	walkSpeed = 3.6, -- about 1 m/s, a relaxed pace for her age
	-- Walk: Roblox's default R15 walk (free for any game), softened for her age: shown at 60% over
	-- her standing pose, which shortens the steps and lowers the foot lift from 2 studs to 0.8.
	-- Measured on her body that way, its feet don't slide at 4.9 studs a second, so at her 3.6 it
	-- plays at 0.73 speed. It leans about 14 degrees more than she stands; 10 degrees (scaled by
	-- the 60%) straightens her, keeping a slight lean. The generated walks took steps too short
	-- for her pace (docs/world/characters/HENDERSON.md).
	walkAnimationPace = 4.9,
	walkWeight = 0.6,
	walkUpright = 10,
	animations = {
		Walk = "rbxassetid://507777826",
		-- The rest were made for her with Roblox's animation generator.
		Idle = "rbxassetid://75408011142073",
		Tend = "rbxassetid://119012900387769",
		Mail = "rbxassetid://131419049457166",
		Look = "rbxassetid://96723954034422",
	},
	nodes = {
		Porch = { 44.5, 65.6 }, -- on the porch by the front door
		Stoop = { 44.5, 61.4 }, -- the foot of the porch steps
		Watch = { 44.5, 56.5 }, -- on the walk, where she watches work on her beds
		WalkMid = { 44.5, 42 },
		WalkEnd = { 44.5, 25.5 },
		Sidewalk = { 44.5, 18.5 },
		SidewalkWest = { 26.5, 18.5 },
		Mailbox = { 26.3, 21.4 }, -- in front of her mailbox, on the sidewalk
		WestBed = { 35, 62 }, -- her roses
		EastBed = { 55.5, 62 },
		GardenView = { 37, 51 }, -- on the lawn, looking back at the house and beds
		SideFront = { 64.6, 62 }, -- by the driveway, at the corner of the house
		SideYard = { 64.6, 76 },
		BackCorner = { 64.6, 99 },
		BackYard = { 47, 102.5 },
	},
	links = {
		{ "Porch", "Stoop" },
		{ "Stoop", "Watch" },
		{ "Watch", "WalkMid" },
		{ "WalkMid", "WalkEnd" },
		{ "WalkEnd", "Sidewalk" },
		{ "Sidewalk", "SidewalkWest" },
		{ "SidewalkWest", "Mailbox" },
		{ "Stoop", "WestBed" },
		{ "Stoop", "EastBed" },
		{ "Watch", "GardenView" },
		{ "WalkMid", "GardenView" },
		{ "WestBed", "GardenView" },
		{ "EastBed", "SideFront" },
		{ "SideFront", "SideYard" },
		{ "SideYard", "BackCorner" },
		{ "BackCorner", "BackYard" },
	},
	activities = {
		{
			id = "Porch",
			at = "Porch",
			pose = "Idle",
			seconds = { 18, 40 },
			weight = 2.5,
			face = { 44.5, 20 },
		},
		{ id = "Roses", at = "WestBed", pose = "Tend", seconds = { 20, 40 }, weight = 3, face = { 35, 70 } },
		{
			id = "EastBed",
			at = "EastBed",
			pose = "Tend",
			seconds = { 15, 30 },
			weight = 2,
			face = { 55.5, 70 },
		},
		{
			id = "Mail",
			at = "Mailbox",
			pose = "Mail",
			seconds = { 7, 10 },
			weight = 1.5,
			face = { 26.3, 30 },
		},
		{
			id = "GardenView",
			at = "GardenView",
			pose = "Look",
			seconds = { 8, 16 },
			weight = 1.5,
			face = { 40, 70 },
		},
		{
			id = "BackYard",
			at = "BackYard",
			pose = "Look",
			seconds = { 15, 30 },
			weight = 1,
			face = { 55.6, 109 },
		},
		{ id = "Street", at = "WalkEnd", pose = "Idle", seconds = { 8, 15 }, weight = 1, face = { 44.5, 5 } },
	},
	pause = { chance = 0.35, seconds = { 2, 4 }, pose = "Look", minWalk = 14 },
	safe = {
		-- garden, window and grocery work: she watches from the lawn, off the front walk the
		-- player comes up and clear of the beds and door
		default = {
			id = "Safe",
			at = "GardenView",
			pose = "Idle",
			seconds = { 3600, 3600 },
			weight = 0,
			face = { 44.5, 64 },
			roam = true,
		},
		-- leaf blowing covers the lawn and the walk: she waits by the driveway corner
		LeafBlowing = {
			id = "Safe",
			at = "SideFront",
			pose = "Idle",
			seconds = { 3600, 3600 },
			weight = 0,
			face = { 44.5, 40 },
			roam = true,
		},
	},
}

-- The animations everyone shares: Roblox's default R15 walk and the ones made for Mrs. Henderson
-- (they fit any of the customers' bodies, which share one joint layout).
local SHARED_ANIMATIONS = {
	Walk = "rbxassetid://507777826",
	Idle = "rbxassetid://75408011142073",
	Tend = "rbxassetid://119012900387769",
	Mail = "rbxassetid://131419049457166",
	Look = "rbxassetid://96723954034422",
}

local LOOK_ABOUT = { chance = 0.3, seconds = { 2, 4 }, pose = "Look", minWalk = 14 }

local function hold(
	id: string,
	at: string,
	pose: string,
	seconds: { number },
	weight: number,
	face: { number }
): Activity
	return { id = id, at = at, pose = pose, seconds = seconds, weight = weight, face = face }
end

-- Waiting out of the way while a player works at their property (ResidentService breaks the wait
-- into short moments, Residents.WAITING). `also`: another spot off the work to move over to now
-- and then; `roam`: room for a small step about.
local function waitAt(at: string, face: { number }, also: string?, roam: boolean?): Activity
	return {
		id = "Safe",
		at = at,
		pose = "Idle",
		seconds = { 3600, 3600 },
		weight = 0,
		face = face,
		also = also,
		roam = roam,
	}
end

-- How a customer walks (the walk settings above). Adults walk at 5 studs a second (about 1.4 m/s)
-- showing 70% of the default walk over their standing pose; older customers take Mrs. Henderson's
-- gentler walk (60%, 3.4 studs a second). `pace` is measured on each body at its weight
-- (docs/world/CHARACTER_STANDARD.md), as legs differ in length.
type Gait = { walkSpeed: number, walkAnimationPace: number, walkWeight: number?, walkUpright: number? }

local function adult(pace: number): Gait
	return { walkSpeed = 5, walkAnimationPace = pace, walkWeight = 0.7, walkUpright = 8 }
end

-- `speed`: a little quicker for long legs, so their steps don't drag (about 1.6 steps a second).
local function older(pace: number, speed: number?): Gait
	return { walkSpeed = speed or 3.4, walkAnimationPace = pace, walkWeight = 0.6, walkUpright = 10 }
end

-- A house lot's front. Every lot on Oak Ln and Birch Ct is laid out alike (tools/build-map.luau):
-- the front walk runs straight from the sidewalk to the porch steps, the mailbox stands 18.5
-- studs west of it at the street edge, the driveway lies to the east and there's a bed either
-- side of the porch. `walkX`: the front walk's middle; `endZ`: where it meets the porch;
-- `westBed`, `eastBed`: the beds' middles. Mrs. Henderson's lot is the same (her own spots are
-- written out in full above).
local function houseFront(walkX: number, endZ: number, westBed: { number }, eastBed: { number })
	local x, z = walkX, endZ
	local nodes = {
		Porch = { x, z + 9.6 }, -- on the porch by the front door
		Stoop = { x, z + 3 }, -- the top of the front walk, at the porch steps
		WalkMid = { x, z - 14 },
		WalkEnd = { x, z - 30.5 },
		Sidewalk = { x, z - 37.5 },
		SidewalkWest = { x - 18, z - 37.5 },
		Mailbox = { x - 18.2, z - 34.6 }, -- in front of the mailbox, on the sidewalk
		WestBed = { westBed[1], westBed[2] - 4.6 },
		EastBed = { eastBed[1], eastBed[2] - 4.6 },
		GardenView = { x - 7.5, z - 5 }, -- on the lawn, looking back at the house
		Lawn = { x + 9, z - 16 },
		SideFront = { x + 20.1, z + 6 }, -- by the driveway, at the corner of the house
		Driveway = { x + 28, z - 14 },
	}
	local links = {
		{ "Porch", "Stoop" },
		{ "Stoop", "WalkMid" },
		{ "WalkMid", "WalkEnd" },
		{ "WalkEnd", "Sidewalk" },
		{ "Sidewalk", "SidewalkWest" },
		{ "SidewalkWest", "Mailbox" },
		{ "Stoop", "WestBed" },
		{ "Stoop", "EastBed" },
		{ "Stoop", "GardenView" },
		{ "WalkMid", "GardenView" },
		{ "WalkMid", "Lawn" },
		{ "EastBed", "SideFront" },
		{ "SideFront", "Driveway" },
		{ "Lawn", "Driveway" },
	}
	-- points to face: the front door, the street, each bed, the mailbox, along the driveway
	local face = {
		door = { x, z + 20 },
		street = { x, z - 60 },
		westBed = { westBed[1], westBed[2] + 4 },
		eastBed = { eastBed[1], eastBed[2] + 4 },
		mailbox = { x - 18.2, z - 25 },
		house = { x, z + 8 },
		lawn = { x - 4, z - 24 },
		driveway = { x + 32, z + 2 },
	}
	-- waiting during a job: on the lawn facing the house; for lawn work, by the driveway corner and
	-- now and then out on the driveway (lot x 48-62: never mowed or blown, the lawn is x 2-46)
	local safe = {
		default = waitAt("GardenView", face.house, nil, true),
		LawnMowing = waitAt("SideFront", { x, z - 16 }, "Driveway", true),
		LeafBlowing = waitAt("SideFront", { x, z - 16 }, "Driveway", true),
	}
	return nodes, links, face, safe
end

local function homeowner(
	id: string,
	property: string,
	gait: Gait,
	lot: { any },
	routine: (face: { [string]: { number } }) -> { Activity }
): Resident
	local nodes, links, face, safe = houseFront(lot[1], lot[2], lot[3], lot[4])
	-- a lot's own exceptions (a tree where a spot would be)
	for name, at in lot[5] or {} do
		nodes[name] = at
	end
	return {
		npcId = id,
		model = id,
		property = property,
		walkSpeed = gait.walkSpeed,
		walkAnimationPace = gait.walkAnimationPace,
		walkWeight = gait.walkWeight,
		walkUpright = gait.walkUpright,
		animations = SHARED_ANIMATIONS,
		nodes = nodes,
		links = links,
		activities = routine(face),
		pause = LOOK_ABOUT,
		safe = safe,
	}
end

-- Each body's walk pace at its walk weight (studs a second; see `adult` and `older`).
local PACE = {
	Alvarez = 7.6,
	Priya = 8.3,
	Brooks = 6.3,
	Rivera = 8,
	Nguyen = 7.9,
	Grant = 7.2,
	Kim = 7.6,
	Morgan = 5,
	Davis = 7.6,
	Reed = 7.1,
	Russo = 6.8,
	Cooper = 7.3,
	Harper = 8,
	Wilson = 7.6, -- set from his body once generated
	Collins = 7.3,
	Foster = 7.6,
}

local OTHERS: { [string]: Resident } = {
	-- Busy dad and youth soccer coach: always heading somewhere, short stops.
	Alvarez = homeowner(
		"Alvarez",
		"12 Oak Ln",
		adult(PACE.Alvarez),
		{ -135.5, 56, { -144.5, 60.1 }, { -125.1, 67.1 } },
		function(f)
			return {
				hold("Porch", "Porch", "Idle", { 10, 20 }, 2, f.street),
				hold("Driveway", "Driveway", "Look", { 10, 18 }, 2.5, f.driveway),
				hold("Street", "WalkEnd", "Idle", { 8, 14 }, 1.5, f.street),
				hold("Mail", "Mailbox", "Mail", { 6, 9 }, 1.5, f.mailbox),
				hold("Lawn", "Lawn", "Look", { 8, 14 }, 2, f.lawn),
			}
		end
	),
	-- Young architect who loves her car: checks it over, notices every detail of the house.
	Priya = homeowner(
		"Priya",
		"14 Oak Ln",
		adult(PACE.Priya),
		{ -63.5, 56, { -77, 66.1 }, { -50, 66.1 } },
		function(f)
			return {
				hold("Car", "Driveway", "Look", { 14, 26 }, 3, f.driveway),
				hold("Porch", "Porch", "Idle", { 14, 28 }, 2, f.street),
				hold("House", "GardenView", "Look", { 8, 14 }, 1.5, f.house),
				hold("Mail", "Mailbox", "Mail", { 6, 9 }, 1, f.mailbox),
				hold("Street", "WalkEnd", "Idle", { 8, 14 }, 1, f.street),
			}
		end
	),
	-- Retired mail carrier with a bad knee: likes his porch, still checks the mail like clockwork.
	Brooks = homeowner(
		"Brooks",
		"18 Oak Ln",
		older(PACE.Brooks),
		{ 116.5, 56, { 107.5, 60.1 }, { 126.9, 67.1 } },
		function(f)
			return {
				hold("Porch", "Porch", "Idle", { 25, 45 }, 3, f.street),
				hold("Mail", "Mailbox", "Mail", { 8, 12 }, 2, f.mailbox),
				hold("EastBed", "EastBed", "Tend", { 15, 30 }, 2, f.eastBed),
				hold("WestBed", "WestBed", "Tend", { 15, 25 }, 1.5, f.westBed),
				hold("Street", "WalkEnd", "Idle", { 8, 15 }, 1, f.street),
			}
		end
	),
	-- Cheerful night-shift nurse who loves bright flowers: mostly in her beds.
	Rivera = homeowner(
		"Rivera",
		"3 Birch Ct",
		adult(PACE.Rivera),
		{ -135.5, 178, { -149, 188.1 }, { -122, 188.1 } },
		function(f)
			return {
				hold("WestBed", "WestBed", "Tend", { 18, 35 }, 3, f.westBed),
				hold("EastBed", "EastBed", "Tend", { 18, 35 }, 3, f.eastBed),
				hold("Porch", "Porch", "Idle", { 14, 28 }, 2, f.street),
				hold("Flowers", "GardenView", "Look", { 8, 14 }, 1.5, f.house),
				hold("Mail", "Mailbox", "Mail", { 6, 9 }, 1, f.mailbox),
			}
		end
	),
	-- Calm, methodical engineer: inspects his lawn's lines and his driveway.
	Nguyen = homeowner(
		"Nguyen",
		"5 Birch Ct",
		adult(PACE.Nguyen),
		{ -63.5, 178, { -73, 188.6 }, { -52.5, 188.6 } },
		function(f)
			return {
				hold("Lawn", "Lawn", "Look", { 12, 22 }, 3, f.lawn),
				hold("Driveway", "Driveway", "Look", { 10, 18 }, 2, f.driveway),
				hold("Porch", "Porch", "Idle", { 14, 28 }, 2, f.street),
				hold("Mail", "Mailbox", "Mail", { 6, 9 }, 1, f.mailbox),
				hold("Street", "WalkEnd", "Idle", { 8, 14 }, 1, f.street),
			}
		end
	),
	-- Grandmother with high standards: tends her beds, watches the street from the porch.
	Grant = homeowner(
		"Grant",
		"7 Birch Ct",
		older(PACE.Grant, 3.8),
		-- her tree stands just behind the mailbox: she stands at its street side
		{ 44.5, 178, { 35.5, 182.1 }, { 54.9, 189.1 }, { Mailbox = { 26.3, 141.6 } } },
		function(f)
			return {
				hold("Porch", "Porch", "Idle", { 20, 40 }, 2.5, f.street),
				hold("WestBed", "WestBed", "Tend", { 18, 35 }, 2.5, f.westBed),
				hold("EastBed", "EastBed", "Tend", { 15, 30 }, 2, f.eastBed),
				hold("House", "GardenView", "Look", { 8, 16 }, 1.5, f.house),
				hold("Mail", "Mailbox", "Mail", { 7, 10 }, 1.5, f.mailbox),
			}
		end
	),
	-- Travel blogger, just back from somewhere: takes in the street, snaps the house.
	Kim = homeowner(
		"Kim",
		"9 Birch Ct",
		adult(PACE.Kim),
		{ 116.5, 178, { 103, 188.1 }, { 130, 188.1 } },
		function(f)
			return {
				hold("Porch", "Porch", "Idle", { 12, 24 }, 2, f.street),
				hold("Street", "WalkEnd", "Look", { 10, 18 }, 2, f.street),
				hold("Photos", "GardenView", "Look", { 8, 14 }, 1.5, f.house),
				hold("Mail", "Mailbox", "Mail", { 6, 9 }, 1.5, f.mailbox),
				hold("Driveway", "Driveway", "Idle", { 8, 14 }, 1, f.driveway),
			}
		end
	),
}

-- Maplewood Apartments. The front faces Oak Ln: a stoop three steps up (y 2.4; its deck x -78.5
-- to -61.5, only 2.4 studs deep, z -26 to -23.6) with the two front doors in its back wall
-- (x -75.9 and -67.9), raised beds along the wall either side and the plaza and sidewalk to the
-- street (z -22 to -14). Each of the three has their own spots, so they never stand in the same
-- place. Only Mrs. Morgan spends time on the stoop, at its east end by the column, clear of both
-- doors: anyone else standing there blocked the doors players walk out of.
local APARTMENT_LINKS = {
	{ "Stoop", "Steps" },
	{ "Steps", "Curb" },
	{ "Steps", "BedWest" },
	{ "Steps", "BedEast" },
	{ "BedWest", "WalkWest" },
	{ "BedEast", "WalkEast" },
}

local function apartment(
	id: string,
	property: string,
	gait: Gait,
	spots: { [string]: { number } },
	activities: { Activity },
	safe: Activity
): Resident
	return {
		npcId = id,
		model = id,
		property = property,
		walkSpeed = gait.walkSpeed,
		walkAnimationPace = gait.walkAnimationPace,
		walkWeight = gait.walkWeight,
		walkUpright = gait.walkUpright,
		animations = SHARED_ANIMATIONS,
		nodes = spots,
		links = APARTMENT_LINKS,
		activities = activities,
		pause = LOOK_ABOUT,
		-- an apartment job is indoors: they wait out front
		safe = { default = safe },
	}
end

-- z of a point across Oak Ln (north of the apartment front), to face the street
local ACROSS_OAK = 40

-- Main Street's shops (Milestone 4D): each owner works inside their own shop, mostly at the till
-- behind the counter (the side away from the customers' purchase point), now and then out on the
-- floor at the displays. The sales floors run from just inside the glass front doors (z -38.5)
-- back to z -63; the owners never go out, so their doors stay shut for them. Their spots and walks
-- keep clear of the counters' purchase points and of the doorway. During a job at the shop
-- (window cleaning, pressure washing and leaf blowing all work outside) they stay at the till.
local function shop(
	id: string,
	property: string,
	gait: Gait,
	spots: { [string]: { number } },
	links: { { string } },
	activities: { Activity },
	tillFace: { number }
): Resident
	return {
		npcId = id,
		model = id,
		property = property,
		walkSpeed = gait.walkSpeed,
		walkAnimationPace = gait.walkAnimationPace,
		walkWeight = gait.walkWeight,
		walkUpright = gait.walkUpright,
		animations = SHARED_ANIMATIONS,
		nodes = spots,
		links = links,
		activities = activities,
		pause = LOOK_ABOUT,
		safe = { default = waitAt("Till", tillFace) },
	}
end

OTHERS.Morgan = apartment("Morgan", "Maplewood Apts 1B", older(PACE.Morgan), {
	Stoop = { -64.4, -24.6 }, -- east end, between the east door (edge -66.4) and the column (-62.9)
	Steps = { -64.4, -20 },
	Curb = { -75, -15.5 },
	BedWest = { -93, -20.5 },
	BedEast = { -58, -20.5 },
	WalkWest = { -97, -17.5 },
	WalkEast = { -44, -17.5 },
}, {
	hold("Stoop", "Stoop", "Idle", { 20, 40 }, 2.5, { -64.4, ACROSS_OAK }),
	hold("Flowers", "BedWest", "Look", { 10, 18 }, 2, { -93, -26 }),
	hold("Park", "WalkWest", "Look", { 10, 18 }, 1.5, { -130, -30 }),
	hold("Street", "Curb", "Idle", { 8, 14 }, 1, { -75, ACROSS_OAK }),
}, waitAt("Stoop", { -64.4, ACROSS_OAK }))

OTHERS.Davis = apartment("Davis", "Maplewood Apts 2A", adult(PACE.Davis), {
	Stoop = { -70.8, -24.6 }, -- not used (the stoop is Mrs. Morgan's); between the doors
	Steps = { -67, -20 },
	Curb = { -65, -15.5 },
	BedWest = { -82, -20.5 },
	BedEast = { -48, -20.5 },
	WalkWest = { -90, -17.5 },
	WalkEast = { -41, -17.5 },
}, {
	hold("Break", "Curb", "Idle", { 18, 35 }, 3, { -20, -15.5 }), -- looking down Oak Ln
	hold("Street", "Curb", "Look", { 8, 14 }, 1.5, { -65, ACROSS_OAK }),
	hold("Corner", "WalkEast", "Idle", { 8, 14 }, 1.5, { -20, -17.5 }),
	hold("Flowers", "BedEast", "Look", { 6, 10 }, 1, { -48, -26 }),
}, waitAt("Curb", { -67, -25 }))

OTHERS.Reed = apartment("Reed", "Maplewood Apts 2B", adult(PACE.Reed), {
	Stoop = { -73, -24.6 }, -- not used (the stoop is Mrs. Morgan's); between the doors
	Steps = { -70, -20 },
	Curb = { -70, -15.5 },
	BedWest = { -86, -20.5 },
	BedEast = { -54, -20.5 },
	WalkWest = { -94, -17.5 },
	WalkEast = { -46, -17.5 },
}, {
	hold("EastBed", "BedEast", "Tend", { 18, 35 }, 3, { -54, -26 }),
	hold("WestBed", "BedWest", "Tend", { 15, 30 }, 2, { -86, -26 }),
	hold("Street", "WalkEast", "Look", { 8, 14 }, 1.5, { -46, ACROSS_OAK }),
	hold("Sidewalk", "WalkWest", "Look", { 8, 14 }, 1, { -94, ACROSS_OAK }),
}, waitAt("WalkWest", { -70, -25 }, nil, true))

-- Maple Market: the counter stands by the west wall just inside the door (the purchase point on its
-- east side, x 34.9-37.7), with the till behind it. Two aisles of shelves (x 36-43 and 55-62),
-- canned goods on the west wall, cereal on the east, the dairy case, bakery and drinks cooler
-- along the back, produce tables in the windows. He reaches the floor round the counter's south
-- end and down the canned-goods aisle.
OTHERS.Russo = shop("Russo", "Maple Market", adult(PACE.Russo), {
	Till = { 30, -43.5 },
	TillSouth = { 30.5, -48.3 },
	CannedAisle = { 31.8, -56.5 },
	Dairy = { 35, -57.5 },
	BackAisle = { 49, -56.5 }, -- in front of the bakery
	Center = { 49, -46 },
	Shelves = { 52.5, -50.5 },
	Doorway = { 49, -42.5 }, -- just inside the door
	Produce = { 62, -41.5 }, -- the east produce table
}, {
	{ "Till", "TillSouth" },
	{ "TillSouth", "CannedAisle" },
	{ "CannedAisle", "Dairy" },
	{ "Dairy", "BackAisle" },
	{ "BackAisle", "Center" },
	{ "Center", "Shelves" },
	{ "Center", "Doorway" },
	{ "Doorway", "Produce" },
}, {
	hold("Till", "Till", "Idle", { 25, 50 }, 5, { 40, -43.5 }),
	hold("Shelves", "Shelves", "Look", { 10, 18 }, 1.5, { 57, -50.5 }),
	hold("Produce", "Produce", "Look", { 10, 16 }, 1.2, { 62, -37 }),
	hold("Dairy", "Dairy", "Look", { 8, 14 }, 1, { 35, -63 }),
	hold("Bakery", "BackAisle", "Look", { 8, 14 }, 1, { 49, -63 }),
	hold("Doorway", "Doorway", "Idle", { 8, 14 }, 1, { 49, -30 }),
}, { 40, -43.5 })

-- Spoke & Pedal: the counter across the back right (the purchase point for bicycles on its north
-- side, x 106-114), the till behind it, bicycles on the floor (x 88, 94 and 100) and more in the
-- window. He goes round the counter's west end to inspect the floor bikes from their west side
-- (shoppers look from the east) and to tidy the window.
OTHERS.Cooper = shop("Cooper", "Spoke & Pedal", adult(PACE.Cooper), {
	Till = { 110, -58.8 },
	Behind = { 103.5, -58.8 },
	Side = { 103.5, -51.5 },
	Floor = { 97.5, -51.5 },
	InspectNear = { 97.5, -47 }, -- beside the bike at x 100
	FloorWest = { 85.5, -51.5 },
	InspectFar = { 85.5, -47 }, -- beside the bike at x 88
	Front = { 103.5, -42 },
	Window = { 92, -41.5 },
	Doorway = { 111.5, -42.5 },
}, {
	{ "Till", "Behind" },
	{ "Behind", "Side" },
	{ "Side", "Floor" },
	{ "Floor", "InspectNear" },
	{ "Floor", "FloorWest" },
	{ "FloorWest", "InspectFar" },
	{ "Side", "Front" },
	{ "Front", "Window" },
	{ "Front", "Doorway" },
}, {
	hold("Till", "Till", "Idle", { 25, 50 }, 5, { 110, -45 }),
	hold("InspectNear", "InspectNear", "Tend", { 12, 22 }, 1.5, { 100, -47 }),
	hold("InspectFar", "InspectFar", "Tend", { 12, 22 }, 1.5, { 88, -47 }),
	hold("Window", "Window", "Look", { 8, 14 }, 1, { 92, -37 }),
	hold("Doorway", "Doorway", "Idle", { 8, 14 }, 1, { 111.5, -30 }),
}, { 110, -45 })

-- Threads: the counter at the back left (the purchase point on its north side, x 134-142), the
-- till behind it, two rows of three clothing racks (z -46.5 and -52.5) and the mannequins in the
-- window. She goes round the counter's east end, up between the racks.
OTHERS.Harper = shop("Harper", "Threads", adult(PACE.Harper), {
	Till = { 138, -61.2 },
	Behind = { 145.5, -61.2 },
	Side = { 143, -49.5 },
	Racks = { 147.5, -49.5 },
	Front = { 143, -42 },
	Window = { 152, -41 },
	Doorway = { 135.5, -42.5 },
}, {
	{ "Till", "Behind" },
	{ "Behind", "Side" },
	{ "Side", "Racks" },
	{ "Side", "Front" },
	{ "Front", "Window" },
	{ "Front", "Doorway" },
}, {
	hold("Till", "Till", "Idle", { 25, 50 }, 5, { 138, -50 }),
	hold("Racks", "Racks", "Look", { 10, 18 }, 2, { 147.5, -47 }),
	hold("Window", "Window", "Look", { 10, 16 }, 1.5, { 152, -37 }),
	hold("Doorway", "Doorway", "Idle", { 8, 14 }, 1, { 135, -30 }),
}, { 138, -50 })

-- Hartwell Hardware (2026-12-11): the counter at the back right (the purchase point on its north
-- side, x 208-215), the till behind it, two aisles of shelving on the west side (rows at z -45.5
-- and -52.5), mowers and pressure washers on a low stand in the middle (x 197-203) and gear in the
-- window. He goes round the counter's west end, past the stand, to the aisles and the window.
OTHERS.Wilson = shop("Wilson", "Hartwell Hardware", adult(PACE.Wilson), {
	Till = { 211.5, -59.5 },
	Behind = { 205.5, -59.5 },
	Side = { 205.5, -52.5 },
	Gear = { 205.5, -46.5 },
	Front = { 205.5, -41.5 },
	Doorway = { 211, -42.5 },
	AisleMouth = { 195.5, -41.5 },
	AisleEnd = { 195.5, -49 },
	Shelves = { 189, -49 },
	Window = { 192, -40.5 },
}, {
	{ "Till", "Behind" },
	{ "Behind", "Side" },
	{ "Side", "Gear" },
	{ "Gear", "Front" },
	{ "Front", "Doorway" },
	{ "Front", "AisleMouth" },
	{ "AisleMouth", "Window" },
	{ "AisleMouth", "AisleEnd" },
	{ "AisleEnd", "Shelves" },
}, {
	hold("Till", "Till", "Idle", { 25, 50 }, 5, { 211.5, -50 }),
	hold("Gear", "Gear", "Tend", { 12, 22 }, 1.5, { 201, -46.5 }),
	hold("Shelves", "Shelves", "Look", { 10, 18 }, 1.5, { 189, -46 }),
	hold("Window", "Window", "Look", { 8, 14 }, 1, { 192, -37 }),
	hold("Doorway", "Doorway", "Idle", { 8, 14 }, 1, { 211, -30 }),
}, { 211.5, -50 })

-- The Community Center faces west: the portico (y 1.4) and its steps, the brick forecourt with a
-- bench either side and the flagpole, the walk down the south side to the south garden. Inside the
-- front door, the lobby (Milestone 4D): his reception spot just inside, beside the way in, where he
-- greets visitors, and the job board on the north wall (he stands back from its service point,
-- which the career milestones will use). The front door opens for him (DoorwayService).
OTHERS.Collins = {
	npcId = "Collins",
	model = "Collins",
	property = "Community Center",
	walkSpeed = adult(PACE.Collins).walkSpeed,
	walkAnimationPace = PACE.Collins,
	walkWeight = adult(PACE.Collins).walkWeight,
	walkUpright = adult(PACE.Collins).walkUpright,
	animations = SHARED_ANIMATIONS,
	nodes = {
		Portico = { 42, -118 },
		Steps = { 31, -118 },
		Greet = { 30.5, -113 },
		Flag = { 31.5, -132 },
		Street = { 21, -118 },
		SouthWalk = { 29.5, -100 },
		SouthGarden = { 34.5, -97 }, -- on the lawn by the south garden bed, clear of the maple
		Lobby = { 51, -118 }, -- just inside the front door
		Reception = { 51.5, -112.5 }, -- beside the way in, facing the door
		Board = { 56.5, -129.5 }, -- in front of the job board
	},
	links = {
		{ "Portico", "Steps" },
		{ "Steps", "Greet" },
		{ "Steps", "Flag" },
		{ "Steps", "Street" },
		{ "Greet", "SouthWalk" },
		{ "SouthWalk", "SouthGarden" },
		{ "Portico", "Lobby" },
		{ "Lobby", "Reception" },
		{ "Lobby", "Board" },
	},
	activities = {
		hold("Reception", "Reception", "Idle", { 20, 40 }, 4, { 46, -118 }),
		hold("Board", "Board", "Look", { 8, 14 }, 1, { 56.5, -134 }),
		hold("Door", "Portico", "Idle", { 12, 24 }, 1.5, { 20, -118 }),
		hold("Greet", "Greet", "Idle", { 10, 20 }, 1, { 10, -113 }),
		hold("Flag", "Flag", "Look", { 6, 12 }, 1, { 29, -128 }),
		hold("Garden", "SouthGarden", "Look", { 10, 18 }, 1, { 40, -97 }),
		hold("Street", "Street", "Idle", { 8, 14 }, 0.7, { 0, -118 }),
	},
	pause = LOOK_ABOUT,
	-- every job there works the gardens, lawns, forecourt or windows: he waits at reception
	safe = { default = waitAt("Reception", { 46, -118 }) },
}

-- Maplewood Park: the main path in from the street, between the two planted flower beds by the
-- entrance (x -175 to -155 and -145 to -125, z -42 to -32), on past the two bare garden beds (the
-- park's garden-job sites, x -160 and -140 at z -68) to the fountain, and the side path from the
-- street to the playground. She tends the planted beds, standing on the path at their edge; she
-- used to tend the bare job-site soil, which looked like bending over nothing. Low tree branches
-- over the loop path and the benches round the fountain leave those out of her walks.
OTHERS.Foster = {
	npcId = "Foster",
	model = "Foster",
	property = "Maplewood Park",
	walkSpeed = adult(PACE.Foster).walkSpeed,
	walkAnimationPace = PACE.Foster,
	walkWeight = adult(PACE.Foster).walkWeight,
	walkUpright = adult(PACE.Foster).walkUpright,
	animations = SHARED_ANIMATIONS,
	nodes = {
		Sidewalk = { -150, -20 },
		SidewalkEast = { -103, -20 },
		Entrance = { -150, -28 },
		BedsMid = { -150, -37 }, -- on the path between the planted beds
		WestBed = { -153.5, -37 }, -- at the west bed's edge (it ends at x -155.1)
		EastBed = { -146.5, -37 }, -- at the east bed's edge (it starts at x -145.4)
		PathTop = { -150, -52 },
		FountainNorth = { -150, -96 },
		Playground = { -103, -66 }, -- on the side path, by the playground
	},
	links = {
		{ "Sidewalk", "Entrance" },
		{ "Entrance", "BedsMid" },
		{ "BedsMid", "WestBed" },
		{ "BedsMid", "EastBed" },
		{ "BedsMid", "PathTop" },
		{ "PathTop", "FountainNorth" },
		{ "Sidewalk", "SidewalkEast" },
		{ "SidewalkEast", "Playground" },
	},
	activities = {
		hold("Entrance", "Entrance", "Idle", { 10, 20 }, 1.5, { -150, 0 }),
		hold("WestBed", "WestBed", "Tend", { 10, 18 }, 2, { -160, -37 }),
		hold("EastBed", "EastBed", "Tend", { 10, 18 }, 2, { -140, -37 }),
		hold("Fountain", "FountainNorth", "Look", { 10, 18 }, 2, { -150, -108 }),
		hold("Lawns", "PathTop", "Look", { 8, 14 }, 1.5, { -175, -60 }),
		hold("Playground", "Playground", "Look", { 8, 14 }, 1, { -89, -85 }),
	},
	pause = LOOK_ABOUT,
	safe = {
		-- garden work on the beds, leaves and washing on the main path (z -92 to -32): she waits
		-- at the fountain
		default = waitAt("FountainNorth", { -150, -80 }, nil, true),
		-- mowing covers the lawns from z -30 south: she waits at the entrance
		GroundsMowing = waitAt("Entrance", { -150, -60 }, nil, true),
	},
}

local Residents = {
	-- Every resident, by customer id.
	list = (function()
		local list: { [string]: Resident } = { Henderson = HENDERSON }
		for id, def in OTHERS do
			list[id] = def
		end
		return list
	end)(),
	-- How far from a player a resident is drawn and animated (studs). Farther ones are hidden.
	DRAW_DISTANCE = 160,
	-- Each screen starts at the first level and steps down while its frames run slow (the median
	-- frame time over a few seconds above SLOW_FRAME), and back up once they're quick again
	-- (below QUICK_FRAME). `count` is how many residents are drawn at most, nearest first.
	DRAW_LEVELS = {
		{ distance = 160, count = 16 },
		{ distance = 110, count = 10 },
		{ distance = 80, count = 6 },
	},
	SLOW_FRAME = 1 / 30,
	QUICK_FRAME = 1 / 45,
	-- Farther residents are updated less often (times a second): beyond NEAR their position and
	-- turning update at MID_RATE and a softened walk drops its standing-pose underlay; beyond FAR
	-- they update at FAR_RATE, and anyone standing still stands in their resting pose without
	-- animating.
	NEAR = 60,
	FAR = 110,
	MID_RATE = 20,
	FAR_RATE = 10,
	-- A resident who goes out of range keeps their body for this long (seconds), ready to come
	-- straight back, before it's let go.
	KEEP_SECONDS = 120,
	-- How often the server checks whether a job has started or ended at a resident's property.
	CHECK_SECONDS = 1,
	-- Waiting out of the way during a job at their property (their `safe` spot): short moments
	-- one after another, never the same kind twice running, so nobody stands frozen for a whole
	-- job. All of them use the animations they already have.
	WAITING = {
		watch = { weight = 3, pose = "Idle", seconds = { 5, 9 } }, -- turned to watch the player work
		lookAround = { weight = 2, pose = "Look", seconds = { 3, 5 } }, -- looking about them
		rest = { weight = 2, pose = "Idle", seconds = { 5, 9 } }, -- at ease, facing their usual way
		step = { weight = 2, pose = "Idle", seconds = { 4, 8 } }, -- a small step about first (`roam`)
		move = { weight = 1, pose = "Idle", seconds = { 6, 10 } }, -- over to their `also` spot and back
	},
	STEP = { 0.6, 1.3 }, -- how far a small step takes them from their waiting spot (studs)
	WATCH_RANGE = 70, -- they only turn to watch a player who is this near (studs)
	-- A plan that ran out this long ago (seconds) without a next one: moved on (a lost timer).
	OVERDUE = 3,
}

return Residents
