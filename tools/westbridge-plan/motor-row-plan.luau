--!strict
-- (FOR APPROVAL, Milestone 12.4) Motor Row, the revised concept: seven businesses on Gateway Drive,
-- Commerce Way and Loop East. The layout data shared by motor-row-moves.luau (the truck checks) and
-- motor-row.luau (the site plan). Planning only: nothing in the game reads this, nothing is built.
-- World studs as in the greybox: x east, z south (north is -z, drawn up); 1 stud is about 1 ft.
-- Streets read from Grind Line Test (2026-12-17): Gateway Drive z -451..-419 (bike lanes 4, lanes 12),
-- Commerce Way z -786..-754, Loop East x 572..594 (22, no sidewalks), the sidewalks 5 wide.

local P = {}

export type Rect = { x0: number, x1: number, z0: number, z1: number, name: string? }
local function R(x0: number, x1: number, z0: number, z1: number, name: string?): Rect
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, name = name }
end
P.R = R

-- The streets as built
P.GATEWAY = R(-594, 594, -451, -419, "Gateway Drive")
P.COMMERCE = R(-594, 594, -786, -754, "Commerce Way")
P.LOOP_EAST = R(572, 594, -754, -451, "Loop East")
P.LOOP_EAST_N = R(572, 594, -1029, -786, "Loop East (north)")
P.WALK_GATEWAY = R(30, 572, -456, -451) -- Gateway's north sidewalk
P.WALK_COMMERCE = R(30, 572, -754, -749) -- Commerce Way's south sidewalk
-- (later) the Eastgate Connector: Gateway's east end out to x 760, then south to Brookhaven Road:
-- two 12 lanes (the blueprint's 24) in line with Gateway's travel lanes, and 4 shoulders where
-- Gateway has its bike lanes, so its kerbs line up with Gateway's
P.CONNECTOR = R(594, 760, -451, -419, "the Eastgate Connector (later)")

-- New with Motor Row: sidewalks on both sides of Loop East, and the connector's north walk later
P.WALK_LOOP_W = R(567, 572, -749, -456)
P.WALK_LOOP_E = R(594, 599, -749, -456)

-- The land: the block (the Commons' east path and lamps end at x 202.3) and the strip east of Loop
-- East (open ground to the world's edge at x 700, outside the original district line at x 600)
P.BLOCK = R(204, 567, -749, -456)
P.STRIP = R(599, 698, -749, -456)

-- The lots
P.LOTS = {
	premier = R(204, 285, -597, -456, "Premier Automotive"),
	economy = R(285, 361, -597, -456, "Economy Motors"),
	service = R(204, 285, -749, -603, "Westbridge Auto Service"),
	collision = R(285, 361, -749, -603, "Motor Row Collision & Recovery"),
	travel = R(364, 567, -749, -456, "Westbridge Travel Center"),
	spa = R(599, 698, -560, -456, "Precision Auto Spa"),
	commercial = R(599, 698, -749, -566, "Westbridge Commercial Motors"),
}
P.MIDWALK = R(204, 361, -603, -597) -- the walk from the Commons into Motor Row

-- The Travel Center's truck side: drive-through lanes, all 14 wide and pointing north. A truck turns
-- in off Gateway Drive onto the truck apron, lines up with its lane, drives straight in, and leaves
-- by driving straight out to the north, round the exit court and out onto Loop East. No reversing.
-- (The simulator, 2026-12-17: a 53-ft rig needs about 120 of straight run after its turn off Gateway
-- Drive to line up between parked rigs, and the exit court 83 to turn round.)
P.LANE_W = 14
P.LANE_Z1 = -580 -- the lanes' south end
P.LANE_Z0 = P.LANE_Z1 - 84 -- each lane 84 long: one truck, up to a 53-ft rig (one vehicle per lane: a second one behind
-- it would be blocked in, so it is not counted)
P.APRON = R(366, 510, P.LANE_Z1, -456, "the truck apron") -- trucks line up for their lane here
P.APRON_FLARE = R(510, 540, -510, -456, "the apron's east flare") -- for the turn into the diesel lanes
P.LANES = {} -- { x = centre, kind = "park" | "diesel", n }
do
	local x = 368
	for n = 1, 7 do -- 7 parking lanes (your choice, 2026-12-17)
		table.insert(P.LANES, { x = x + 7, kind = "park", n = n, x0 = x, x1 = x + 14 })
		x += 14
	end
	x += 3 -- a pump island
	for n = 1, 2 do -- 2 diesel lanes
		table.insert(P.LANES, { x = x + 7, kind = "diesel", n = n, x0 = x, x1 = x + 14 })
		x += 14 + 3
	end
end
P.ISLANDS = {} -- the pump islands between and beside the diesel lanes (3 wide)
for _, l in P.LANES do
	if l.kind == "diesel" then
		-- beside the cab of a rig drawn up to the lane's north end
		table.insert(P.ISLANDS, R(l.x0 - 3, l.x0, P.LANE_Z0 + 4, P.LANE_Z0 + 44, "a pump island"))
		if l.n == 2 then table.insert(P.ISLANDS, R(l.x1, l.x1 + 3, P.LANE_Z0 + 4, P.LANE_Z0 + 44, "a pump island")) end
	end
end
P.LANES_X1 = P.ISLANDS[#P.ISLANDS].x1 -- the east end of the lanes, the last pump island included
P.DIESEL_CANOPY = R(P.LANES[8].x0 - 3, P.LANES_X1, P.LANE_Z0, P.LANE_Z0 + 48, "the diesel canopy")
-- the lines between parking lanes are paint only; a low kerb runs between the parking lanes and the
-- diesel lanes
P.EXIT_COURT = R(366, 567, -747, P.LANE_Z0, "the exit court") -- trucks turn here and leave by Loop East

-- The car side, east of the truck lanes: cars never use the truck apron (a kerb and planting between)
P.DRIVERS_WALK = R(P.LANES_X1, 512, P.LANE_Z0, P.LANE_Z1, "the drivers' walk") -- from the lanes to the drivers' door
P.BUILDING = R(514, 565, -654, -600, "the travel center building") -- store, restrooms, showers, lounge
P.STORE_STALLS = R(516, 565, -600, -582) -- 5 parking spaces in front of the store
P.CAR_AISLE = R(512, 567, -582, -558)
P.CAR_IN = R(567, 572, -582, -564, "the car entrance (both ways)")
P.CANOPY = R(516, 563, -556, -530, "the car fuel canopy")
P.CAR_ISLANDS = { R(527, 530, -552, -534), R(549, 552, -552, -534) } -- 2 dispensers on each
P.CAR_EXIT_LANE = R(512, 567, -530, -514)
P.CAR_OUT = R(567, 572, -530, -514, "the car exit")
P.CORNER = R(540, 567, -510, -456, "the corner: planting and the price sign")

-- Where the trucks cross the sidewalks (from motor-row-checks.luau's swept paths, 2026-12-17)
P.TRUCK_GATE = R(366, 538, -456, -451, "the truck entrance") -- across Gateway's sidewalk
P.EXIT_GATE = R(567, 572, -739, -655, "the truck exit onto Loop East")
-- The entrance divided (motor-row-entrance.luau, 2026-12-17): cabs and box trucks cross the sidewalk
-- only between x 367 and 514, trailers alone x 514..535, and no truck comes within 2 of x 521..540 north
-- of z -472. So the east end is a mountable textured apron (low rounded edge: trailer wheels only) and
-- behind it a raised, planted island with the monument sign; the black asphalt opening is x 366..512.
P.ENTRANCE_APRON = R(512, 538, -472, -456, "the mountable apron (trailers only)")
P.ENTRANCE_ISLAND = R(522, 540, -510, -472, "the planted island and monument sign")

-- Westbridge Commercial Motors (revised 2026-12-17: one of each kind of commercial vehicle on show,
-- not 13 pickups). One driveway on the Loop (both ways, trucks and cars). North: the sales showroom
-- (on the Loop's corner) with 4 customer spaces in front, and the truck service building with 3 bays
-- facing south onto a paved apron. South: the vehicles on show. Trucks drive into a bay forwards and
-- back out onto the apron (motor-row-commercial.luau checks every move).
P.CM = {
	SHOWROOM = R(601, 645, -746, -725, "the sales showroom"),
	SHOW_WALK = R(601, 645, -725, -721), -- the walk in front of the showroom
	SERVICE = R(648, 697, -746, -700, "the truck service building"),
	BAYS = { 656.5, 672.5, 688.5 }, -- bay centres: doors 14 wide on the south face, bays 16 wide, 45 deep
	DOOR = 14,
	BACK = -745, -- the bays' back wall (inside face)
	-- 4 customer spaces, nose in to the showroom: 9 wide, 18 deep; the first is the accessible space
	-- with its 5-wide hatched aisle beside it
	STALL_X = { 601, 615, 624, 633 },
	STALL_W = 9,
	STALL_Z = { -721, -703 },
	-- the one driveway across the Loop's east sidewalk: the narrowest that serves every vehicle in its
	-- bays, in and out (motor-row-commercial.luau, 2026-12-17: z -663.9..-635.5)
	DRIVE = R(594, 599, -664, -635, "the driveway"),
	-- the vehicles on show, in 3 rows facing the Loop, south of every truck move (z -612 to -573):
	-- { kind, centre x, centre z, heading (180 = facing west, to the Loop), length, width }
	SHOW = {},
}
do
	-- as built (CommercialMotors.luau's SHOW, 2026-12-18): rows 13 deep from z -612, each space the
	-- library vehicle's length and 1.5 at each end, from x 603.5. The traffic cargo van is left out
	-- (rejected from the collection 2026-12-18); the work pickup replaces the standard pickup.
	local rows = {
		{ -605.5, { { "Box truck", 30.8, 9.5 }, { "Refrigerated box truck", 30.8, 9.5 }, { "Day cab tractor", 16.3, 10.45 } } },
		{ -592.5, { { "Sleeper tractor", 26, 8.84 }, { "28-ft pup trailer", 28.1, 8.8 }, { "Utility truck", 22.3, 8.5 } } },
		{ -579.5, { { "Courier van", 17, 7.0 }, { "Work pickup", 21.1, 8.0 }, { "Heavy-duty pickup", 21.1, 8.4 } } },
	}
	for _, row in rows do
		local x = 603.5
		for _, v in row[2] do
			table.insert(P.CM.SHOW, { v[1], x + 1.5 + v[2] / 2, row[1], 180, v[2], v[3] })
			x += v[2] + 3
		end
	end
end

-- Motor Row Collision & Recovery (lot 6, x 285..361, z -749..-603), revised 2026-12-18 for the
-- flatbed tow truck as built. The lot (76 wide) is narrower than the tow truck's turning circle, so
-- it can't turn round without reversing: it comes in forwards, swings west across the front lot,
-- then backs down the east lane into its space, and leaves forwards (motor-row-collision.luau finds
-- and checks every move). That lane needs 25 of width, so the shop is 47 wide, not the plan's 54.
P.CR = {
	LOT = R(285, 361, -749, -603, "the lot"),
	DRIVE = R(334, 356, -754, -749, "the driveway"), -- Commerce Way's walk carried across it, level
	SHOP = R(289, 336, -698, -650, "the shop"),
	RECEPTION = R(289, 301.5, -700, -686, "the reception"), -- glazed north and west, 2 forward of the shop
	BAYS = { 307.25, 318.75, 330.25 }, -- bay centres, 11.5 wide; doors 10 wide on the north face
	DOOR_W = 10,
	BAY_Z = -674, -- the bays' back wall: 24 deep
	BOOTH = R(323, 336, -674, -650, "the paint booth"), -- doors north (from bay 3) and south (the yard)
	BOOTH_DOOR = 330.25,
	WEST_WALK = R(285, 289, -749, -686), -- from Commerce Way's sidewalk to the reception's west door
	FRONT_STRIP = R(289, 334, -749, -745, "the frontage planting"),
	ISLAND = R(330, 334, -745, -727, "the painted island by the driveway"), -- flush, hatched: the tow trucks swing over it turning in (raised, it costs two more reverses)
	-- the customer spaces, nose to the street: the hatch, the accessible space, 3 more
	STALL_X = { 289, 294, 303, 312, 321, 330 },
	STALL_Z = { -745, -727 },
	-- the front lot is paved to the east lot line (a kerb on it): the tow trucks swing their rear
	-- overhang over it coming in from the west (a planting strip there costs two more reverses)
	EAST_KERB = R(360.3, 361, -749, -698, "the kerb on the east lot line"),
	LANE = R(336, 361, -698, -650, "the tow trucks' lane"),
	GATE_Z = -698, -- the yard's gate across the lane, its two leaves open against the shop and the fence
	FENCE_E = 360.3, -- the fence's inside face on the east lot line
	YARD = R(285, 361, -650, -605, "the recovery yard"),
	-- the two approved 13 x 33 spaces (VEHICLE_LIBRARY.md section 7), nose north, side by side at the
	-- yard's east end: 1.75 each side of a truck (with its mirrors), 1.6 at each end
	TOW = { R(334.3, 347.3, -640, -607, "tow truck space 1"), R(347.3, 360.3, -640, -607, "tow truck space 2") },
	YARD_STALLS = { 289, 298, 307, 316, 325 }, -- damaged cars, nose north, 9 wide, z -625..-607
	CONTAINER = R(286, 294, -649, -629, "the recovery equipment container"),
}

-- Westbridge Auto Service (lot 4, x 204..285, z -749..-603; proposed 2026-12-18, for approval). The
-- approved concept (picture 23) with the passenger bay doors at 10 x 10: the building grows from 54
-- to 67 wide. West to east: a hedge on the Commons' side, the one-lane drive to the yard, the
-- building (5 bays, the office at the east end), a hedge to Collision & Recovery. North to south:
-- the frontage planting, the customer spaces (nose to the street), the apron in front of the bays
-- (35 deep: cars drive straight in), the building (bays 28 deep, the back rooms behind them), the
-- yard for cars waiting and finished (fenced, its gate on the drive).
P.AS = {
	LOT = R(204, 285, -749, -603, "the lot"),
	DRIVE = R(205, 225, -754, -749, "the driveway"), -- 20 wide, two-way; Commerce Way's walk carried across it level
	WEST_HEDGE = R(204, 205, -745, -605), -- on the Commons' side
	YARD_DRIVE = R(205, 216, -692, -647, "the drive to the yard"), -- one lane, 11 wide, along the west wall
	BUILDING = R(216, 283, -692, -647, "the service building"), -- 67 x 45, red brick, cream trim (45 deep, not 53: the yard behind needs a 24-deep aisle)
	OFFICE = R(273.2, 283, -692, -647, "the office"), -- the reception and waiting room at the front
	BAYS = { 222.2, 233.4, 244.6, 255.8, 267.0 }, -- bay centres, 11.2 apart: doors 10 wide, brick piers 1.2
	DOOR_W = 10,
	BAY_Z = -668, -- the bays' back wall: 24 deep (as Collision & Recovery's); the back rooms 21
	EAST_HEDGE = R(283, 285, -745, -605), -- to the next lot (Collision & Recovery's walk beyond)
	FRONT_STRIP = R(225, 278, -749, -745, "the frontage planting"),
	WALK = R(278, 283, -749, -692), -- Commerce Way's sidewalk to the office door, flat
	-- the customer spaces, 9 x 18 nose to the street (as at Collision & Recovery): 4, the accessible
	-- one, its hatched aisle with the kerb ramp up to the walk (the walk itself stays flat)
	STALL_X = { 227, 236, 245, 254, 263, 272 },
	HATCH = R(272, 278, -745, -727),
	STALL_Z = { -745, -727 },
	APRON = R(205, 278, -727, -692, "the apron"),
	GATE_Z = -692, -- the yard's gate across the drive at the building's front line
	YARD = R(205, 283, -647, -605, "the yard"), -- the stalls 18 deep, the aisle 24
	YARD_STALLS = { 207, 216, 225, 234, 243, 252, 261 }, -- cars waiting and finished, 9 x 18, z -623..-605, backed in (they leave forwards);
	-- seven since 2026-12-18 (the user's review): the eighth (x 270, at the dead end) took 6 to 8 changes
	-- of direction; its corner is a hatched turning area
	SOUTH_FENCE_Z = -605, -- the yard's fence, the hedge beyond it to the walk from the Commons
}

-- Precision Auto Spa (lot 5, x 599..698, z -560..-456, east of Loop East; proposed 2026-12-18, for
-- approval). The approved concept (picture 22's site plan, picture 23's look) checked and drawn to
-- size. Everything flows one way, forwards: in off the Loop, east along the two pay lanes, round
-- the north-east corner into the express wash tunnel (south), out of it west along the south side,
-- then north up the aisle past the vacuums and the detailing studio, and out onto the Loop beside
-- the way in. Detailing starts with the tunnel wash: the car turns off the aisle into a bay.
P.SPA = {
	LOT = R(599, 698, -560, -456, "the lot"),
	IN = R(594, 599, -556, -540, "the way in"), -- 16 wide (into either pay lane), across Loop East's east walk
	OUT = R(594, 599, -532, -519, "the way out"), -- 13 wide; the walk carried between them
	-- the pay lanes, eastbound, 10 wide: lane 1 (north) and lane 2, each with its pay station on the
	-- driver's (left) side: lane 1's on a narrow island at the lot's north edge, lane 2's on the
	-- island between. The island ends at x 648 so lane 2's cars can move over before the turn.
	PAY = R(599, 677, -560, -536, "the pay lanes"), -- lane 1 10 wide at its pay station, lane 2 10.5
	KIOSK1 = R(630, 640, -560, -558.5, "lane 1's pay station"),
	ISLAND2 = R(624, 648, -548.5, -546.5, "the island between the pay lanes"),
	KIOSK_X = { 635, 644 }, -- where each lane's driver pays
	LANE1_Z = -553.5, -- the lanes' centre lines
	LANE2_Z = -541.25,
	CANOPY = R(620, 652, -560, -536.5, "the pay lane canopy"),
	TURN = R(668, 698, -560, -536.5, "the turn into the tunnel"),
	-- the express wash tunnel: 17 wide inside (x 678..695), 60 long (the concept's 66 less 6: the
	-- check found a car leaving a 66-long tunnel has no room to turn along the south side), the cars
	-- going south; its first 22 is the loading area, where the car lines up on the conveyor
	TUNNEL = R(677, 696, -536.5, -476.5, "the wash tunnel"),
	TUNNEL_IN = R(678, 695, -536.5, -476.5),
	TUNNEL_X = 685.5, -- the conveyor's line (the cars' centre line)
	CONVEYOR = { -514.5, -484.5 }, -- where the front wheels join and leave the conveyor
	EXIT = R(619.5, 698, -476.5, -456.3, "the exit lane"), -- west along the south side
	AISLE = R(619.5, 634, -536.5, -476.5, "the aisle"), -- one way, north
	-- the walk in from Loop East along the pay lanes' south kerb to the studio's door; the lane out
	WALK_IN = R(599, 634, -536, -532.5, "the walk in from Loop East"), -- 3.5 wide
	OUTLANE = R(599, 634, -532.5, -519, "the lane out"), -- west to the way out
	BED = R(638, 677, -536, -534.5, "the studio's front bed"),
	-- (construction, 2026-12-18) the walk in arrives at a raised landing at the reception's door (0.8,
	-- level from the Loop's walk), which ramps down (1 in 12) to the flush front walk along the bays
	LANDING = R(634, 638, -536, -522.9, "the landing and its ramp"), LANDING_RAMP = { -529.5, -522.9 }, -- (0.55 in 6.6: 1 in 12)
	RECEPTION_DOOR = { -533.9, -529.9 },
	CROSSWALK = R(619.5, 634, -500, -496, "the crossing from the vacuums"), -- (flush, painted)
	-- the vacuum stations: stall 1's at the head of its hatched aisle (on the driver's side), the
	-- others ahead of their stall's nose, on its right (the stalls are 9 apart square to them)
	VAC_PED = { { 601.5, -508.2 }, { 601.3, -501.8 }, { 601.3, -491.4 } },
	BAY_BACK = 666, -- the detailing bays' back wall (28 deep; the supplies and the wash plant behind)
	BAY_REAR = 3.5, -- a car backed in stops 3.5 off it
	-- the tunnel's equipment, at rest, keeps to the sides: a car (7.6 wide, on the line x 685.5) has 0.5
	WASH_WEST = R(678, 681.2, -513, -480, "the tunnel's equipment"), WASH_EAST = R(689.8, 695, -513, -480, "the tunnel's equipment"),
	-- the detailing studio (36 x 56, the approved size): the reception and lounge at the north end,
	-- three bays behind with 10 x 10 doors on the aisle side, the flush walk in front of them
	STUDIO = R(638, 674, -534.5, -478.5, "the detailing studio"),
	OFFICE_Z = { -534.5, -523.5 },
	DETAIL_DOORS = { -516, -501, -486 }, -- door centres, each bay 15 x 35
	DETAIL_DOOR_W = 12, -- 12 x 10 glazed doors; staff back the cars in (10 wide left bay 3 unusable)
	FRONT_WALK = R(634, 638, -522.9, -478.5, "the flush walk along the studio"),
	SIDE = R(674, 677, -534.5, -478.5, "the service walk (staff)"),
	SOUTH_BED = R(634, 677, -478.5, -476.5, "the studio's south bed"),
	-- the vacuum stalls: 3, angled 60 (cars turn left off the aisle, nose west-north-west), 9 x 18;
	-- the first (nearest the walk) the accessible one, its hatched aisle beside it
	VAC_AREA = R(599, 619.5, -519, -471, "the vacuum stalls"),
	VAC = { -511.0, -494.8, -484.4 }, -- (2026-12-18: 0.8 south, so an SUV at stall 1 keeps 0.5 off the way out) -- each parked car's centre z, at x 609.8, heading 210
	VAC_X = 609.8,
	CORNER = R(599, 619.5, -471, -456, "the corner: the birch grove"), -- and the connector's later fillet
}

-- Economy Motors (lot 1, x 285..361, z -597..-456, on Gateway Drive; proposed 2026-12-18, for
-- approval). The approved concept (picture 23: a cream stucco sales pavilion with an orange fascia, a
-- ribbed-metal prep garage with 2 bays, a navy pylon, pennants) on the lot drawn to the approved
-- display size (10 x 22, section 9). One two-way driveway in the middle of the frontage leads
-- straight up a 24-wide aisle between two rows of cars on show (backed in, so they face the aisle
-- and leave forwards on a test drive), to an apron in front of the buildings: the prep garage
-- (west) and the sales pavilion (east), with the customer spaces in front of the pavilion. People
-- on foot come up a walk along the east edge, off Gateway Drive's sidewalk, with no lane to cross.
P.EM = {
	LOT = R(285, 361, -597, -456, "the lot"),
	DRIVE = R(311, 331, -456, -451, "the driveway"), -- 20 wide, two-way; Gateway's walk carried across it level, the bike lane dashed
	WEST_HEDGE = R(285, 287, -597, -456, "the low hedge on Premier Automotive's side"),
	FRONT_BED_W = R(287, 309, -459, -456, "the frontage bed"),
	FRONT_BED_E = R(333, 355, -459, -456, "the frontage bed"),
	PYLON = { 307.6, -457.5 }, -- the navy pylon's post, in the bed beside the driveway
	AISLE = R(309, 333, -529, -456, "the aisle"),
	-- the cars on show: 10 x 22 spaces, backed in from the aisle (noses to it); the west row 7, the
	-- east row 6 and, at its north end, a hatched turning area, kept clear. A customer space there
	-- couldn't be reached from the aisle, and its car left the SUV 3 to 5 shunts out of customer
	-- spaces 2 and 3, not 1 (motor-row-economy.luau, 2026-12-18)
	COL_W = R(287, 309, -529, -459), COL_E = R(333, 355, -529, -459),
	SHOW_W = { -464, -474, -484, -494, -504, -514, -524 }, -- centres z (west row: x 287..309)
	SHOW_E = { -464, -474, -484, -494, -504, -514 }, -- (east row: x 333..355)
	SHOW_FRONT = 1.5, -- a car's nose this far off the aisle's edge
	TURN_AREA = R(333, 355, -529, -519, "the turning area (kept clear)"),
	EAST_STRIP = R(355, 357, -529, -459, "the planting strip along the walk"),
	EAST_WALK = R(357, 361, -597, -456, "the walk from Gateway Drive"), -- 4 wide, level with the sidewalk (0.8)
	APRON = R(287, 357, -551, -529, "the apron"),
	PREP_APRON = R(287, 316, -573, -551, "in front of the prep garage"),
	-- the customer spaces in front of the pavilion, nose to its porch: 3, the accessible one, its
	-- hatched aisle by the walk (a kerb ramp up to the porch at its north end)
	CUST_X = { 316, 325, 334 }, ACCESS_X = 343, HATCH = R(352, 357, -569, -551, "the accessible space's aisle"),
	CUST_Z = { -569, -551 },
	HATCH_RAMP = R(353, 357, -569, -561.8, "the kerb ramp up to the porch"), -- (4 wide, 0.6 up at 1 in 12; the rest of the aisle is flush paint, 1 of it beside the space)
	PORCH = R(325, 357, -573, -569, "the pavilion's porch"), -- level with the walk (0.8), under the orange canopy
	SALES = R(325, 357, -597, -573, "the sales pavilion"), -- 32 x 24, as approved
	SALES_DOOR = { 346, 350 }, -- x: the glazed doors, near the walk and the accessible space
	GAP = R(319, 325, -597, -573, "between the buildings"),
	PREP = R(287, 319, -597, -573, "the prep garage"), -- 32 x 24: 2 bays 15 wide, doors 10 x 10 on the south face
	PREP_DOORS = { 295, 311 }, -- door centres
	PREP_DOOR_W = 10,
	PREP_BACK = -596.5, -- the bays' back wall (inside face)
}

-- Premier Automotive (lot 2, x 204..285, z -597..-456, on Gateway Drive: for the design proposal,
-- 2026-12-18). The approved concept (picture 23: quiet luxury, a glass showroom 67 x 44 with a
-- travertine end wall under a floating white roof blade, a black granite monument sign, ornamental
-- grasses, clipped hedging, maples) on the lot, with section 3's paved display plaza and turntable
-- podium, the display row on Gateway Drive and 6 customer spaces (one accessible). The driveway is at
-- the lot's east end; the lane behind it is 23 wide (as Economy Motors' aisle behind its 20-wide
-- mouth), so a car turning left in off Gateway Drive has room. Cars turn west into the aisle: customers
-- into their spaces, staff on to the aisle's west end and up the plaza's ramp, by the showroom's
-- vehicle door (and to the turntable). The accessible space is at the row's east end, straight across
-- the plaza from the main doors. People on foot: the walk up the lot's west edge (from Gateway Drive,
-- later the Commons) to the lounge's side door and the plaza; from the customer spaces straight
-- across the plaza to the main doors.
P.PA = {
	LOT = R(204, 285, -597, -456, "the lot"),
	WALK = R(204, 208, -597, -456, "the walk from Gateway Drive"), -- 4 wide, level with the sidewalk (0.8), on to the walk from the Commons
	SIGN_BED = R(208, 222, -482, -456, "the sign bed"), -- the granite monument sign at its front, a maple behind
	SIGN = R(209.5, 220.5, -460.2, -459, "the monument sign"), -- (a low black granite slab, 4.4 high, set 3 back from the sidewalk)
	MAPLE = { 215, -472 }, -- (the library's maple: its crown about 12 wide stays inside the bed)
	FRONT_BED = R(222, 262, -460, -456, "the frontage bed"), -- low grasses and clipped hedging in front of the display row
	DRIVE = R(263, 283, -456, -451, "the driveway"), -- 20 wide, two-way; Gateway's walk carried across it level, the bike lane dashed
	LANE_IN = R(262, 285, -482, -456, "the driveway's lane"), -- (23 wide, up to Economy Motors' hedge)
	-- the display row on Gateway Drive: 4 spaces 10 x 22, driven in nose first from the aisle, so the
	-- cars face the street; out with one reverse
	SHOW = R(222, 262, -482, -460),
	SHOW_X = { 227, 237, 247, 257 }, -- centres x
	SHOW_FRONT = 1.5, -- a car's nose this far off the frontage bed
	AISLE = R(208, 285, -506, -482, "the aisle"),
	-- north of the aisle: the plaza's ramp (west), the customer spaces nose in to the plaza's kerb (five,
	-- then the accessible space nearest the main doors, its hatched aisle on the east with a kerb ramp up
	-- to the plaza at its north end), and a bed by the lane
	PLAZA_LANE = R(208, 222, -524, -506, "the plaza's ramp lane"), -- (staff only)
	PLAZA_RAMP = R(208, 222, -524, -516.8, "the plaza's drive-on ramp"), -- (0.6 up at 1 in 12)
	CUST_X = { 222, 231, 240, 249, 258 }, ACCESS_X = 267, -- each 9 wide; the row x 222..281
	HATCH = R(276, 281, -524, -506, "the accessible space's aisle"),
	HATCH_RAMP = R(276.5, 280.5, -524, -516.8, "the kerb ramp up to the plaza"), -- (4 wide, 0.6 up at 1 in 12; set 0.5 inside the hatch, so a car in the space keeps its 0.8 margin)
	LANE_BED = R(281, 285, -524, -506, "the bed by the lane"),
	CUST_Z = { -524, -506 },
	PLAZA = R(208, 285, -553, -524, "the display plaza"), -- paved in stone, level with the walk (0.8)
	TURNTABLE = { 253, -538.5, 10 }, -- centre x, z, radius: the turntable podium, 0.4 up
	SHOWROOM = R(212, 279, -597, -553, "the showroom"), -- 67 x 44, as approved
	TRAVERTINE = { 212, 228 }, -- x: the travertine end (west), the lounge inside it; glass from 228 to 279
	CAR_DOOR = { 229, 239 }, -- x: the glazed vehicle door (10 x 10, the approved passenger size), by the ramp
	DOORS = { 272, 277 }, -- x: the main glazed doors, by the accessible space
	SIDE_DOOR = { -566, -562 }, -- z: the lounge's side door on the west face, off the walk
	-- inside (approved 2026-12-18): the lounge in the travertine end; the hall (polished stone) in
	-- three parts: the handover bay inside the vehicle door, the two lit plinths (their cars side-on to
	-- the glass, facing east, as showrooms show them), the sales area by the main doors (the reception
	-- desk and three sales desks); the back rooms. Staff drive in through the vehicle door and turn
	-- onto either plinth (motor-row-premier.luau's plinth modes: a car can't turn round in the hall to
	-- face the glass)
	HALL = R(228, 278.4, -585, -553.6, "the showroom's hall"),
	LOUNGE = R(212.6, 228, -585, -553.6, "the lounge"),
	BACK_Z = -585, -- the back rooms' wall
	HANDOVER = R(229, 239, -576, -553.6, "the handover bay"),
	PLINTHS = { R(243, 263, -567, -557, "plinth 1"), R(243, 263, -581, -571, "plinth 2") }, -- each 20 x 10, 0.3 high, a lit edge
	DESKS_Z = { -567, -573.5, -580 }, DESK_X = { 272.8, 274.8 }, -- the sales desks (2 x 4) down the east glass: customers west, staff east
	DESK_ZONE = R(270.8, 277, -582.2, -564.8, "the sales desks and their chairs"),
	RECEPTION = R(266, 271, -562, -558, "the reception desk"), -- (just inside the main doors, its staff side north)
	SIDE_W = R(208, 212, -597, -553, "beside the showroom (west)"), -- (paved, level with the walk)
	SIDE_E = R(279, 285, -597, -553, "beside the showroom (east)"),
}

-- The future commercial fleet yard (reserved 2026-12-17, not to be built yet): the land east of the
-- Loop between Commerce Way's line and Market Street's line, open ground to the world's edge
P.FLEET_YARD = R(599, 698, -1029, -791, "reserved: the future commercial fleet yard")

return P
