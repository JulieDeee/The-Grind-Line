--!strict
-- (FOR PLANNING, Milestone 12.3f) Site 10, the logistics hub (concept, not built): the plan in world
-- studs, shared by logistics-checks.luau and logistics.luau (the pictures). North is -z, east is +x.
-- Planning only: nothing in the game reads this.
local P = {}

-- The site: between the Service Road's north arm (x -412..-388), Commerce Way's north sidewalk (its
-- back edge z -791), the Linear Park buffer (z -910..-880, the apartments beyond it) and unassigned
-- grass (x -205..-190, then the infill block).
P.SITE = { x0 = -388, x1 = -205, z0 = -880, z1 = -791 }
P.ARM = { x0 = -412, x1 = -388, z0 = -856, z1 = -786 } -- the north arm, its turning circle at (-400, -856) r 22
P.CIRCLE = { x = -400, z = -856, r = 22, island = 6 }
P.SAWYER_WELL = { x0 = -452, x1 = -412, z0 = -843, z1 = -817 } -- across the arm; its trucks swing 12-28 over site 10's ground
P.COMMERCE = { z0 = -786, z1 = -754 } -- Commerce Way; its north sidewalk z -791..-786
P.CORNER = { x = -388, z = -786, r = 20 } -- site 10's corner (corner 3), rounded to 20 with the academy's road changes

-- The hub's west wall is the dock face; the truck court in front of it is 96 deep to the arm (at
-- least 95, approved 2026-12-17) and stays open to the arm along its west side (no kerb or fence),
-- so it is also the open strip Sawyer's trucks swing over.
P.FACE = -292
P.HUB = { x0 = -292, x1 = -226, z0 = -860, z1 = -800 } -- the high bay, 66 x 60, parapet 32 (28 clear)
P.OFFICE = { x0 = -258, x1 = -226, z0 = -822, z1 = -800 } -- two storeys in the hub's south-east corner, glazed on both street faces
P.COURT = { x0 = -388, z0 = -860, z1 = -795 } -- trucks; z -795..-791 is the planted strip and low wall along the sidewalk
P.REAR = { z0 = -878, z1 = -860 } -- the rear lane (couriers, one way west, 18 wide), a hedge and trees behind it to z -880
P.LANE = { x0 = -226, x1 = -207 } -- the courier lane (one way north) under the load-out canopy
P.CANOPY = { x0 = -226, x1 = -212, z0 = -858, z1 = -822, h = 13 } -- over the two van stands
P.STANDS = { -- along the hub's east wall, 9 wide
	{ n = "A", z0 = -858, z1 = -840, use = "van" },
	{ n = "B", z0 = -840, z1 = -822, use = "van" },
	{ n = "C", z0 = -820, z1 = -804, use = "car and bicycle pickup, at the counter window" },
}
P.FRONT = { z0 = -800, z1 = -791 } -- the forecourt: the entrance, the parcel lockers, the bicycle rack, trees

-- Docks 14 apart (doors 9 x 10.8, as at Lakeside), numbered from the north
P.DOCKS = {
	{ n = "1", z = -852, use = "INBOUND", side = "L" },
	{ n = "2", z = -838, use = "INBOUND", side = "L" },
	{ n = "3", z = -824, use = "OUTBOUND", side = "L" },
	{ n = "4", z = -810, use = "OUTBOUND", side = "R" },
}

-- (Construction, approved 2026-12-17 with operational requirements) The layout as built. The
-- pictures (20-21) keep the concept's values above; Junction.luau builds this, and logistics-checks
-- checks it. Changes from the concept: the rack aisle 16 wide (it was 13; at least 15.5 asked), the
-- docks 13 apart with a wider gap between the inbound and outbound pairs (for the parcel crossing
-- and the induction line), ten sort lanes (Motor Row added, two spare for new towns, one for
-- exceptions), the drivers' check-in at the hub's south-west corner from outside, an end-of-aisle
-- turning space so a forklift reaches the last rack slots.
P.BUILD = {
	FLOOR = 0.8, -- the hub's floor (dock height above the well's pad)
	IN = { x0 = -291, x1 = -227, z0 = -859, z1 = -801 }, -- inside the walls
	DOCKS = {
		{ n = 1, z = -853, use = "INBOUND", what = "freight" },
		{ n = 2, z = -840, use = "INBOUND", what = "parcels and freight" },
		{ n = 3, z = -824, use = "OUTBOUND", what = "freight" },
		{ n = 4, z = -811, use = "OUTBOUND", what = "freight" },
	},
	DOOR = 4.5, -- half a dock door's width
	-- the truck well (WB Produce's standard, 3.8 deep): a 20 ramp down from the court and a 20 pad,
	-- the whole court's width, its walls' inner faces on the court's edges
	WELL = { x0 = -332, rampTo = -312, x1 = -292, zN = -860, zS = -795, pad = -3.0 },
	LEVELERS = { x0 = -291, x1 = -285 }, -- inside each door, 8 wide
	DOCKAISLE = { x0 = -285, x1 = -271 }, -- forklifts travel along the docks
	RACKS = { x0 = -271, x1 = -253, bay = 9, depth = 4.2,
		rows = { { n = "N", z0 = -858.4, z1 = -854.2, face = -854.2 }, { n = "S", z0 = -838.2, z1 = -834.0, face = -838.2 } }, -- row N 0.6 off the north wall
		levels = { 0, 6.1, 12.2, 18.3 }, -- each level's load bottom above the floor (0.5 under every beam above a 5.0 load)
		slots = { -268.5, -264.5, -259.5, -255.5 } }, -- two pallets to a bay, about 0.6 either side
	RACKAISLE = { x0 = -271, x1 = -249.4, z0 = -854.2, z1 = -838.2 }, -- 16 wide; its east end a guard rail with turning room
	INDUCTION = { x0 = -271, x1 = -249.4, z0 = -834.0, z1 = -828.5, belt = -832.6 }, -- the induction line (people only)
	-- the marked crossing over the dock aisle, from dock 2's door (the parcel cages off the trucks) to
	-- the induction line: the one place people cross the forklifts' area; forklifts stop at its lines
	CROSSING = { x0 = -285, x1 = -271, z0 = -832.5, z1 = -828.5 },
	-- the parcel floor (people and roll cages only): the sorter belt along its west side (fed by the
	-- induction line at its south end), the sort walkway beside it where the sorters stand, the ten
	-- destination lanes (a lane sign and roll cages each), the courier bays along the east wall to the
	-- four load-out doors (two to each van stand), the exception area at its south end
	SORTER = { x0 = -249, x1 = -246.6, z0 = -858.6, z1 = -829.8 },
	SORTWALK = { x0 = -246.6, x1 = -243.6 },
	LANES = { x0 = -243.6, x1 = -233.4, z0 = -858.6, pitch = 2.88, n = 10 }, -- from the north
	MARSHAL = { x0 = -233.4, x1 = -227 }, -- the courier bays (rentable later) along the east wall
	LOADOUT = { { n = "A1", z = -853 }, { n = "A2", z = -845 }, { n = "B1", z = -835 }, { n = "B2", z = -827 } }, -- 5.2 wide, as the concept
	EXCEPTIONS = { x0 = -249.4, x1 = -240.5, z0 = -826.6, z1 = -822.4 }, -- damaged, misrouted, undeliverable
	-- the freight lanes off the dock aisle, each a row of three pallets: outbound for docks 3 and 4 (in
	-- line with their doors; cross-docked freight goes straight here) and, between them, receiving
	-- and inspection (inbound freight set down to be checked, then put away or cross-docked)
	STAGING = { { dock = 3, x0 = -271, x1 = -261, z0 = -827.5, z1 = -822.5 }, { dock = 4, x0 = -271, x1 = -261, z0 = -816.5, z1 = -811.5 } },
	RECEIVING = { x0 = -271, x1 = -261, z0 = -822, z1 = -817 },
	BUFFER = { x0 = -271, x1 = -258, z0 = -828.5, z1 = -827.5 }, -- hatched, between the induction line's rail and the freight lanes
	-- the forklift's parking bay (it drives in forwards from the dock aisle; LPG, so no charger)
	FORKBAY = { x0 = -273, x1 = -260.5, z0 = -811, z1 = -804.1 }, -- parked with its forks 0.5 off the checker's aisle rail
	-- the walkways (people only, behind yellow rails): along the south wall from the drivers' room to
	-- the office, and the checker's aisle up the office's west wall past the freight lanes' ends (where
	-- receiving checks the pallets) to the induction line
	SOUTHWALK = { x0 = -283, x1 = -258, z0 = -803.8, z1 = -801 },
	CHECKWALK = { x0 = -260.5, x1 = -258, z0 = -827.5, z1 = -801 },
	-- the pallet jacks, beside the docks they load trucks at (one between docks 1 and 2, one between 3 and 4)
	JACKS = { { x0 = -291, x1 = -285, z0 = -847.7, z1 = -845.3 }, { x0 = -291, x1 = -285, z0 = -818.7, z1 = -816.3 } },
	-- the drivers' room (check-in with receiving) at the south-west corner, as in the concept: its
	-- DRIVERS door on the south face (drivers climb steel steps out of the truck well's south-east
	-- corner), a counter between the drivers' side and receiving's, receiving's door onto the south walkway
	DOCKOFFICE = { x0 = -291, x1 = -283, z0 = -805.5, z1 = -801 },
	DRIVERSTEPS = { x0 = -303, x1 = -292, z0 = -798.6, z1 = -795.2 }, -- in the well, rising east to the forecourt (3.0 clear)
	PARCEL = { x0 = -249.4, x1 = -227, z0 = -859, z1 = -822 }, -- the parcel area: people and roll cages, no forklifts
}

-- The sort lanes' destinations: one table, so a destination can be renamed, added or moved without
-- rebuilding anything (each lane's sign and its Destination attribute come from here).
P.DESTINATIONS = {
	{ lane = 1, name = "MAPLEWOOD", kind = "Destination" },
	{ lane = 2, name = "WESTBRIDGE COMMONS", kind = "Destination" },
	{ lane = 3, name = "COMMERCE PARK", kind = "Destination" },
	{ lane = 4, name = "MOTOR ROW", kind = "Destination" },
	{ lane = 5, name = "DOWNTOWN", kind = "Destination" },
	{ lane = 6, name = "RESIDENTIAL HOMES", kind = "Destination" },
	{ lane = 7, name = "OTHER TOWNS", kind = "Destination" },
	{ lane = 8, name = "SPARE", kind = "Spare" }, -- for Brookhaven, Wellington, Crownridge and later towns
	{ lane = 9, name = "SPARE", kind = "Spare" },
	{ lane = 10, name = "COLLECTIONS", kind = "Collection" }, -- for the counter and the lockers (nearest them)
}
-- Parcels the scanners can't read, or that can't be sorted, ride past the last lane into the reject
-- bin at the sorter's end and go to the exception area (damaged, misrouted, undeliverable).

return P
