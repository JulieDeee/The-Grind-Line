--!strict
-- (Level 14) The working forklifts: their figures, and in each building the floor they may work on, the
-- places their pallets go and the marked boxes to stop in (docs/world/FORKLIFT_DRIVING_PROPOSAL.md). Who
-- may drive one is Gameplay's (the credential, or the course under way); how it moves is
-- Util/ForkliftDrive. The speeds are starting figures: Julie sets them on a phone before it opens.
--
-- The names of the buildings, places and boxes are shared with Gameplay (Config/Training and the jobs'
-- `pallets`): never change one that's in use.
--
-- Everything is measured from the builders (tools/westbridge-build: Academy, Produce, Junction). x and z are
-- world studs; heights are over the building's work floor. Move a rack or a dock there and it changes here.
--
-- No requires and no Roblox APIs (Lune tests).

local Forklifts = {}

export type Place = { id: string, x: number, z: number, y: number, heading: number, open: number? }
export type Box = { x: number, z: number, hx: number, hz: number }
export type Solid = { x: number, z: number, hx: number, hz: number, turn: number?, y0: number, y1: number }
export type Rect = { x0: number, x1: number, z0: number, z1: number }
export type Building = {
	map: { string }, -- the building on the map, under Workspace
	floor: number, -- the work floor's height in the world
	shelf: number, -- the first shelf's, over the floor
	most: number, -- forklifts out at once
	bay: { x: number, z: number, heading: number }, -- where it starts (the drive axle's middle)
	area: { Rect }, -- the marked work area
	room: Rect, -- how far the camera may go: inside the walls
	rises: { { x0: number, x1: number, z0: number, z1: number, y0: number, y1: number } }?,
	solids: { Solid },
	places: { [string]: Place },
	boxes: { [string]: Box },
	-- What's set aside on the driver's own screen while they work here: the parked forklift (it's the one
	-- they drive) and anything standing in the way. Whatever stands in a named place is set aside too.
	aside: { Rect },
	props: { { string } }, -- the folders under the building that those things are in
	cones: { { x: number, z: number } }?, -- put out for the driver only, while they have no pallets
	stowed: { { x: number, z: number, y: number } }?, -- pallets already in the trailer, for the driver only
	-- A trailer at the dock with its doors open, for the driver only: its inside, from the tail (z0) to the
	-- nose (z1), its floor and ceiling over the work floor, and where the dock plate starts (`plate`).
	-- The closed one on the map, its strip curtain and the flat plate (`hide`) are out of sight meanwhile, and
	-- let the driver through: its body is one solid block to theirs, the open end too (found in Studio).
	trailer: { x0: number, x1: number, z0: number, z1: number, floor: number, ceiling: number, plate: number }?,
	hide: { { string } }?, -- folders under the building; the last name may be a part's
}

Forklifts.HANDLING = {
	wheelbase = 4.35, -- as built (VEHICLE_LIBRARY.md 1.3)
	tightest = 0.9, -- as every aisle and yard was checked
	topSpeed = 8, -- about 5 mph, as the Academy's sign says
	slowSpeed = 3,
	accel = 8, -- a second to full speed
	brake = 16, -- 2 studs to stop from full speed
	turnRate = 1.2, -- a quarter turn in about 1.3 s, however sharp
	steerTime = 0.5,
	touchSteerTime = 0.6,
	steerCurve = 1.2,
	liftSpeed = 2.4, -- the first shelf in about 3 s
}

-- Every pallet, the usual way round (CPKit.PALLET_STANDARD): the 3.4 side faces the forks. The height
-- is the pallet's and its load's, the most a rack level is spaced for.
Forklifts.LOAD = { width = 3.4, depth = 4.0, height = 4.4 }

-- How many may be out at once in one building.
Forklifts.AT_ONCE = 4

-- The forks' stops where a building's first shelf is `shelf` over its floor. The upper shelves wait
-- for Level 15.
function Forklifts.stops(shelf: number): { { name: string, y: number, floor: boolean? } }
	return {
		{ name = "Floor", y = 0, floor = true },
		{ name = "Carry", y = 0.6 },
		{ name = "Shelf1", y = shelf },
	}
end

----------------------------------------------------------------------------------------------------
-- What the buildings are written with
----------------------------------------------------------------------------------------------------
local EAST, SOUTH, WEST, NORTH = 0, math.pi / 2, math.pi, -math.pi / 2
local SHELF = 6.1 -- every rack's first shelf, over its floor
local HIGH = 20 -- higher than a raised mast

local function solid(x0: number, x1: number, z0: number, z1: number, y0: number?, y1: number?): Solid
	return { x = (x0 + x1) / 2, z = (z0 + z1) / 2, hx = (x1 - x0) / 2, hz = (z1 - z0) / 2, y0 = y0 or 0, y1 = y1 or HIGH }
end

-- One run of racks: bays of 9 from `a0` along x (or z), two pallets to a bay on each level, reached facing
-- `open`. `ours`: the slots that are a job's places, by name; every other slot counts as full.
type Run = {
	alongZ: boolean?,
	a0: number,
	bays: number,
	b0: number, -- its front and back
	b1: number,
	middle: number, -- the pallets' middle, across the run
	open: number,
	ours: { [string]: { slot: number, shelf: number } },
}
local BAY, UPRIGHT, BEAM = 9, 0.2, 0.6 -- a bay's length; half an upright; a beam's height

local function rack(b: Building, run: Run)
	local function put(a0: number, a1: number, b0: number, b1: number, y0: number, y1: number)
		table.insert(b.solids, if run.alongZ then solid(b0, b1, a0, a1, y0, y1) else solid(a0, a1, b0, b1, y0, y1))
	end
	local a1 = run.a0 + run.bays * BAY
	for i = 0, run.bays do
		local a = run.a0 + i * BAY
		put(a - UPRIGHT, a + UPRIGHT, run.b0, run.b1, 0, HIGH)
	end
	for level = 1, 2 do
		put(run.a0, a1, run.b0, run.b1, SHELF * level - BEAM, SHELF * level)
	end
	local named: { [number]: boolean } = {}
	for id, at in run.ours do
		-- (two pallets of 3.4 to a bay, 0.6 from the uprights and from each other: CPKit.rackRun)
		local a = run.a0 + math.floor((at.slot - 1) / 2) * BAY + (if at.slot % 2 == 1 then 2.5 else 6.5)
		named[at.slot * 10 + at.shelf] = true
		b.places[id] = {
			id = id,
			x = if run.alongZ then run.middle else a,
			z = if run.alongZ then a else run.middle,
			y = SHELF * at.shelf,
			heading = run.open,
			open = run.open,
		}
	end
	for slot = 1, run.bays * 2 do
		for shelf = 0, 1 do
			if not named[slot * 10 + shelf] then
				local a = run.a0 + math.floor((slot - 1) / 2) * BAY + (if slot % 2 == 1 then 2.5 else 6.5)
				put(a - 1.7, a + 1.7, run.b0, run.b1, SHELF * shelf, SHELF * shelf + 4.4)
			end
		end
	end
end

-- A place on the floor (or a trailer's), its pallet's length lying along `heading`.
local function place(b: Building, id: string, x: number, z: number, heading: number, y: number?)
	b.places[id] = { id = id, x = x, z = z, y = y or 0, heading = heading }
end

----------------------------------------------------------------------------------------------------
-- The T&L Academy: the training warehouse's dock floor. Dock 2's trailer is worked from inside the building.
-- Its floor is 0.7 over the dock's, with the dock plate tilted up to it.
----------------------------------------------------------------------------------------------------
local TAIL = -779 -- the trailer's tail, its box running south from there
local TRAILER = { x0 = -676.2, x1 = -667.8, floor = 0.7, ceiling = 9.45 } -- its inside
local academy: Building = {
	map = { "Westbridge", "CommercePark", "TransportAcademy" },
	room = { x0 = -693, x1 = -649, z0 = -830.5, z1 = -782 },
	floor = 4.0,
	shelf = SHELF,
	most = Forklifts.AT_ONCE,
	bay = { x = -679, z = -787.95, heading = NORTH },
	area = {
		{ x0 = -694, x1 = -667.4, z0 = -831.5, z1 = -781 },
		{ x0 = -668, x1 = -661.5, z0 = -804.5, z1 = -781 }, -- beside dock 2, up to the edge's guardrail
		{ x0 = TRAILER.x0, x1 = TRAILER.x1, z0 = -782, z1 = -767 }, -- through the door, into the trailer
	},
	rises = {
		{ x0 = -676.5, x1 = -667.5, z0 = -787, z1 = -781, y0 = 0, y1 = TRAILER.floor },
		{ x0 = -676.5, x1 = -667.5, z0 = -781, z1 = -750, y0 = TRAILER.floor, y1 = TRAILER.floor },
	},
	solids = {
		solid(-694, -676.5, -781, -780), -- the dock wall, either side of door 2
		solid(-667.5, -661, -781, -780),
		solid(-677, TRAILER.x0, TAIL, -751), -- the trailer's sides and roof
		solid(TRAILER.x1, -667, TAIL, -751),
		solid(-677, -667, TAIL, -751, TRAILER.ceiling),
		solid(-680.2, -677.8, -781.8, -781, 1.6, 5.2), -- the charger
		solid(-666.6, -666.4, -805.2, -805), -- the ramp sign's post
	},
	places = {},
	boxes = {
		["Box A"] = { x = -682.2, z = -817, hx = 3, hz = 6.5 }, -- in the rack aisle
		["Box B"] = { x = -686, z = -787.5, hx = 3.5, hz = 6.5 }, -- in dock 1's lane, backed into
		Bay = { x = -679, z = -787.5, hx = 2.5, hz = 6.5 },
	},
	aside = {
		{ x0 = -681.6, x1 = -676.4, z0 = -794, z1 = -782.3 }, -- the parked forklift
		{ x0 = -690.5, x1 = -677, z0 = -826, z1 = -821 }, -- the one shown working in the aisle
		{ x0 = -690.5, x1 = -686, z0 = -794, z1 = -787 }, -- the pallet jack at dock 1
	},
	props = { { "Warehouse", "Racks" }, { "Warehouse", "Forklifts" } },
	cones = { { x = -679, z = -800.5 }, { x = -686.5, z = -803 }, { x = -677.5, z = -807.5 } },
	stowed = {},
	trailer = { x0 = TRAILER.x0, x1 = TRAILER.x1, z0 = TAIL, z1 = -751.4, floor = TRAILER.floor, ceiling = TRAILER.ceiling, plate = -787 },
	hide = {
		{ "Docks", "Dock2", "Strip" },
		{ "Docks", "Dock2", "Leveler" },
		{ "Fleet", "TractorTrailer2", "AcademyPup" },
	},
}
rack(academy, { -- the west run
	alongZ = true,
	a0 = -830,
	bays = 2,
	b0 = -694,
	b1 = -690,
	middle = -692,
	open = WEST,
	ours = { ["Rack A shelf 1"] = { slot = 3, shelf = 1 } },
})
rack(academy, { -- the east run
	alongZ = true,
	a0 = -830,
	bays = 2,
	b0 = -674.4,
	b1 = -670.4,
	middle = -672.4,
	open = EAST,
	ours = { ["Rack B shelf 1"] = { slot = 3, shelf = 1 } },
})
-- The staging lanes: two pallets side by side at each door, 2.4 either side of its middle.
place(academy, "Dock 1 west", -688.4, -789.4, SOUTH)
place(academy, "Dock 1 east", -683.6, -789.4, SOUTH)
place(academy, "Dock 2 west", -674.4, -789.4, SOUTH)
place(academy, "Dock 2 east", -669.6, -789.4, SOUTH)
-- In the trailer: the row by its doors, the rest already loaded. Left is the west side, the driver's right
-- going in, so each pallet goes straight ahead from its place at dock 2.
place(academy, "Trailer left", -673.9, -771, SOUTH, TRAILER.floor)
place(academy, "Trailer right", -670.1, -771, SOUTH, TRAILER.floor)
for _, z in { -766.5, -762.2, -757.9, -753.6 } do
	for _, x in { -673.9, -670.1 } do
		table.insert(academy.stowed :: { { x: number, z: number, y: number } }, { x = x, z = z, y = TRAILER.floor })
	end
end
table.insert(academy.solids, solid(-676.2, -667.8, -768.5, -751)) -- those rows

----------------------------------------------------------------------------------------------------
-- Westbridge Produce: docks 1 to 3 and the two rack aisles. A and B face each other in the north aisle,
-- C and D in the south, so two players can work at once. Dock 4 isn't used: it's too tight.
----------------------------------------------------------------------------------------------------
local produce: Building = {
	map = { "Westbridge", "CommercePark", "Produce" },
	room = { x0 = -550, x1 = -454, z0 = -542, z1 = -491 },
	floor = 0.8,
	shelf = SHELF,
	most = Forklifts.AT_ONCE,
	bay = { x = -459.6, z = -516.5, heading = EAST },
	area = { { x0 = -547.5, x1 = -453.6, z0 = -543, z1 = -495.8 } },
	solids = {
		solid(-460.6, -454.1, -530.8, -528.2, 0, 5), -- the pallet jack's spot
		solid(-479, -467, -498.2, -492.5, 0, 5), -- the sorting line
	},
	places = {},
	boxes = { Bay = { x = -460, z = -516.5, hx = 6.5, hz = 2.5 } },
	aside = {
		{ x0 = -466.5, x1 = -453.2, z0 = -518.6, z1 = -514.4 }, -- the parked forklift
		{ x0 = -478.5, x1 = -473.5, z0 = -543, z1 = -538.5 }, -- the stack of empties, in the way of dock 1's north place
	},
	props = { { "Interior", "Warehouse" } },
}
local PRODUCE_X, PRODUCE_BAYS = -544, 7
rack(produce, { -- run 1, against the north wall
	a0 = PRODUCE_X,
	bays = PRODUCE_BAYS,
	b0 = -543,
	b1 = -539,
	middle = -541,
	open = NORTH,
	ours = { ["Rack A floor"] = { slot = 12, shelf = 0 }, ["Rack A shelf 1"] = { slot = 11, shelf = 1 } },
})
rack(produce, { -- run 2's north side
	a0 = PRODUCE_X,
	bays = PRODUCE_BAYS,
	b0 = -523.4,
	b1 = -519.4,
	middle = -521.4,
	open = SOUTH,
	ours = { ["Rack B floor"] = { slot = 10, shelf = 0 }, ["Rack B shelf 1"] = { slot = 9, shelf = 1 } },
})
rack(produce, { -- run 2's south side
	a0 = PRODUCE_X,
	bays = PRODUCE_BAYS,
	b0 = -519.4,
	b1 = -515.4,
	middle = -517.4,
	open = NORTH,
	ours = { ["Rack C floor"] = { slot = 12, shelf = 0 }, ["Rack C shelf 1"] = { slot = 11, shelf = 1 } },
})
rack(produce, { -- run 3
	a0 = PRODUCE_X,
	bays = PRODUCE_BAYS,
	b0 = -499.8,
	b1 = -495.8,
	middle = -497.8,
	open = SOUTH,
	ours = { ["Rack D floor"] = { slot = 10, shelf = 0 }, ["Rack D shelf 1"] = { slot = 9, shelf = 1 } },
})
for i, z in { -536, -523, -510 } do -- the docks' middles
	place(produce, `Dock {i} north`, -462, z - 2.4, EAST)
	place(produce, `Dock {i} south`, -462, z + 2.4, EAST)
end

----------------------------------------------------------------------------------------------------
-- Junction Freight & Parcel: the dock aisle, the freight lanes and the rack aisle. Rack A is the north
-- row and B the south. The pallets already in the outbound lanes stay: ours go in front of them.
----------------------------------------------------------------------------------------------------
local junction: Building = {
	map = { "Westbridge", "CommercePark", "JunctionFreight" },
	room = { x0 = -290, x1 = -228, z0 = -858, z1 = -802 },
	floor = 0.8,
	shelf = SHELF,
	most = Forklifts.AT_ONCE,
	bay = { x = -267.1, z = -808.4, heading = EAST },
	area = {
		{ x0 = -290.4, x1 = -271, z0 = -858.6, z1 = -804.3 },
		{ x0 = -272, x1 = -249.5, z0 = -858.6, z1 = -834 },
		{ x0 = -272, x1 = -261, z0 = -828.3, z1 = -804.3 },
	},
	solids = {
		solid(-290.4, -284.1, -847.7, -845.3, 0, 5), -- the pallet jacks
		solid(-290.4, -284.1, -818.7, -816.3, 0, 5),
		solid(-291, -282.7, -805.8, -801), -- the drivers' room
		solid(-271.2, -260.3, -828.7, -828.3, 0, 3.7), -- the rails along the walkways
		solid(-271.2, -249.4, -834, -828.7, 0, 5), -- the induction belts
		solid(-265.2, -261.2, -826.7, -823.3, 0, 4.8), -- the pallets already in the outbound lanes
		solid(-265.2, -261.2, -815.7, -812.3, 0, 4.8),
	},
	places = {},
	boxes = { Bay = { x = -266.75, z = -807.7, hx = 6.5, hz = 3.4 } },
	aside = { { x0 = -273, x1 = -260.9, z0 = -811, z1 = -806.8 } },
	props = { { "Warehouse", "Racks" }, { "Warehouse", "FreightLanes" }, { "Warehouse", "ForkliftBay" } },
}
rack(junction, {
	a0 = -271,
	bays = 2,
	b0 = -858.4,
	b1 = -854.2,
	middle = -856.2,
	open = NORTH,
	ours = { ["Rack A shelf 1"] = { slot = 2, shelf = 1 } },
})
rack(junction, {
	a0 = -271,
	bays = 2,
	b0 = -838.2,
	b1 = -834,
	middle = -836.2,
	open = SOUTH,
	ours = { ["Rack B shelf 1 west"] = { slot = 2, shelf = 1 }, ["Rack B shelf 1 east"] = { slot = 3, shelf = 1 } },
})
place(junction, "Receiving", -263.2, -819.5, EAST)
place(junction, "Outbound dock 3", -268.4, -825, EAST)
place(junction, "Outbound dock 4", -268.4, -814, EAST)

Forklifts.BUILDINGS = {
	Academy = academy,
	Produce = produce,
	Junction = junction,
} :: { [string]: Building }

return Forklifts
