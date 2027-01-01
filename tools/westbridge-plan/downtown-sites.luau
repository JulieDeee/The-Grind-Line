--!nocheck
-- (PROPOSED, 2026-12-30: designs only) Three downtown Westbridge sites, drawn for Julie's yes before anything is
-- built (docs/world/APPROVALS_2026-12-30.md, items 3 and 4):
--   48  Restaurant Row (site 17): a coffee shop, a bakery and two restaurants facing Bridge Square, their
--       terraces on the square's south walk, a service lane behind
--   49  the bank branch and the pet daycare (site 18) on Commerce Way, the daycare's play yard toward the Commons
--   50  the small business premises (site 22): six units for players' businesses, the car park, one empty unit
-- Each sheet: the plan from above with the neighbours, the front at street level, and short notes. The proposal
-- is docs/world/DOWNTOWN_SITES_17_18_22.md. Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/downtown-sites
-- Studs; north is -Z, drawn up. The neighbours come from their own plans and builders (BridgeSquarePlan.luau, the
-- greybox's Build.luau, CommercePark.luau's Commerce Way, Commons.luau, office-park.luau), not from Studio.

local fs = require("@lune/fs")
local BSP = require("../westbridge-build/BridgeSquarePlan")
local SQ = BSP.SQ

----------------------------------------------------------------------------------------------------
-- The designs
----------------------------------------------------------------------------------------------------
-- Streets round them (as built)
local BLVD = { median = { -3, 3 }, east = { 3, 24 }, west = { -24, -3 }, walkE = { 24, 30 }, walkW = { -30, -24 }, bike = 5 }
local COMMERCE = { road = { -786, -754 }, north = { -791, -786 }, south = { -754, -749 } } -- 32 wide (CommercePark.luau)

-- Restaurant Row (site 17, x 40..190, z -905..-862): four places facing the square (north)
-- (Gameplay's list, 2026-12-30) van bays of 22 x 9, so the back yards are 10 deep and the places 33
local ROW = { x0 = 40, x1 = 190, front = -905, back = -872, yard = -862 }
local FRONTAGE = { z0 = -910, z1 = -905 } -- the row's own walk, in the square's pavers
local TERR = { z0 = -926, z1 = -911.5 } -- the terraces, on the square's south walk (6 left before the tree grates)
local TERR_ROWS = { -923.15, -914.35 } -- (Gameplay) the two rows of tables 8.8 apart, so each table is reached from both sides
local SET = 5.7 -- a café set across, its chairs (walk-through, as inside)
local BAY = { z0 = -871, z1 = -862 } -- the van bays along the yards, 9 deep (1 off the back wall), 22 long
local DROP = { w = 6, d = 3 } -- (Gameplay) a clear spot just inside each back door, for deliveries in and out
local LANE = { z0 = -862, z1 = -851, kerb = -850, x0 = 24, x1 = 196 } -- the service lane: one way, east
local DRIVE = { x0 = 196, x1 = 212, z0 = -874, z1 = -786 } -- two way, Commerce Way to the lane and the units' car park
local FOOT = { x0 = 212, x1 = 215 } -- a walk beside the drive, along the units' west end
-- Transportation & Logistics' three kerbs (RESTAURANT_ROW_VANS.md; Executive Development's ruling, 2026-12-31, as small fits
-- to the approved drawing): the lane's south corner at the boulevard cut back 16 along the lane and 4 along the boulevard,
-- its inside corner at the drive cut back 3, and the planted strip beside the drive stopping 3 short of the lane
local KERBS = { flare = { 16, 4 }, corner = 3, strip = 3 }
local PLACES = {
	{
		key = "coffee", title = "The coffee shop", x0 = 40, x1 = 70, door = 43.5, h = 24, tint = "#e9d3c9",
		terr = { { 47, 69 } }, parasol = "#2f5a44",
		back = { 51, 55 }, bins = { 41.5, 48.5 }, bike = { 55.5, 57.5 }, -- (Gameplay) its bay is the bakery's, shared: a 22-long bay, the door and the bins don't all fit in 30
		rooms = { { 40, 70, -905, -889, "seats" }, { 40, 70, -889, -882, "the counter" }, { 40, 58, -882, -872, "kitchen, store", -2 }, { 58, 70, -882, -872, "WC", -2 } },
	},
	{
		key = "bakery", title = "The bakery", x0 = 70, x1 = 110, door = 90, h = 20, tint = "#f3ead2",
		terr = { { 71, 87 }, { 93, 109 } }, parasol = "#5f88aa",
		bay = { 58, 80 }, back = { 81, 85 }, bins = { 101.5, 108.5 }, bike = { 85.5, 87.5 }, -- the bay shared with the coffee shop
		rooms = { { 70, 110, -905, -893, "the shop" }, { 70, 110, -893, -888, "counter, bread racks" }, { 70, 110, -888, -879, "bakehouse, behind glass" }, { 70, 92, -879, -872, "cake dispatch, store", -2 }, { 92, 110, -879, -872, "cold room, WC", -2 } },
	},
	{
		key = "trattoria", title = "The trattoria", x0 = 110, x1 = 150, door = 130, h = 22, tint = "#f0d7bf",
		terr = { { 111, 127 }, { 133, 149 } }, parasol = "#e9dfc6",
		bay = { 110.5, 132.5 }, back = { 133, 137 }, bins = { 141.5, 148.5 }, bike = { 137.5, 139.5 },
		rooms = { { 110, 150, -905, -885, "dining room" }, { 110, 150, -885, -880, "pizza oven, the pass" }, { 110, 140, -880, -872, "kitchen, cold room", -2 }, { 140, 150, -880, -872, "WCs", -2 } },
	},
	{
		key = "grill", title = "The grill", x0 = 150, x1 = 190, door = 185, h = 26, tint = "#d9cfcb",
		terr = { { 151, 181 } }, parasol = nil, -- a black steel frame with festoon lights instead
		bay = { 150.5, 172.5 }, back = { 173, 177 }, bins = { 181.5, 188.5 }, bike = { 177.5, 179.5 },
		rooms = { { 150, 190, -905, -885, "bar, booths, tables" }, { 150, 190, -885, -879, "the open grill" }, { 150, 180, -879, -872, "kitchen, cold room", -2 }, { 180, 190, -879, -872, "WCs", -2 } },
	},
}
local DOOR_GAP = 6 -- a clear way through the terraces at every front door
local TABLE_PITCH = 7.2 -- terrace tables (Bridge Square's café set, 5.7 across, with room to pass)
-- Bridge Square's two bins on the south walk move into the tree line, between the grates (the movable benches go)
local BINS_TO = { { 71, -934 }, { 151, -934 } }

-- The bank branch and the pet daycare (site 18, x -190..-45, z -748..-695; Commerce Way north of it)
local S18 = { x0 = -190, x1 = -45, z0 = -748, z1 = -695 }
local FRONT18 = { -748, -742 } -- the front strip: beds and paving, and Commerce Way's two moved lamps
local BANK = {
	x0 = -94, x1 = -45, z0 = -742, z1 = -702, h = 30, porch = { -75.5, -63.5 }, windows = { -89, -80.5, -58.5, -50 },
	rooms = { { -94, -45, -742, -716, "banking hall" }, { -76, -63, -742, -736, "lobby" }, { -58, -45, -736, -716, "advisers" },
		{ -94, -58, -716, -711, "teller counter" }, { -94, -76, -711, -702, "strongroom" }, { -76, -58, -711, -702, "back office" }, { -58, -45, -716, -702, "staff, WC" } },
}
local CARE = {
	x0 = -186, x1 = -140, z0 = -742, z1 = -718, h = 16, door = -147, gable = { -153, -141 },
	rooms = { { -186, -160, -742, -728, "big play room" }, { -160, -140, -742, -733, "reception" }, { -186, -173, -728, -718, "small dogs" },
		{ -173, -160, -728, -718, "nap room" }, { -160, -150, -733, -718, "grooming" }, { -150, -140, -733, -718, "staff, WC" } },
}
local YARD = { x0 = -189, x1 = -139, z0 = -718, z1 = -696, fence = 5, gateIn = -180, gateOut = { -143, -696 } }
local DOGPATH = { x0 = -146, x1 = -140, z0 = -696, z1 = -673 } -- option A: to the Commons Loop (Gameplay: the gate and the path 6 wide)
local DOGWAIT = { A = { -146, -702, -140, -696 }, B = { -144.4, -748, -138.4, -742 } } -- (Gameplay) 6 x 6 where two dogs wait: by the walk-out gate, or beside the front door (not in its way)
-- The car park as Julie approved it (2026-12-31, "Yes, five spaces", APPROVALS_2026-12-31.md item 15): Transportation &
-- Logistics' plan A (BANK_AND_DAYCARE_VANS.md). As first drawn, parked cars stood in the drive of 12 and the cargo van
-- couldn't reach the bay. Now: the drive 16 wide (4 more on its west side), its two corners at Commerce Way cut back 4;
-- one drop-off space, parallel to the drive along the daycare's walk; the bay at the car park's end. Deliveries back in
-- from Commerce Way and drive out forwards. The east row's four stalls stay.
local PARK18 = { x0 = -137, x1 = -94, z0 = -742, z1 = -696, aisle = { -125, -109 }, stallEnd = -706, mouth = 4 }
local DROP18 = { x0 = -137, x1 = -129, z0 = -742, z1 = -725 } -- the drop-off space, a car parked along the drive
-- (Gameplay) one bay of 11 x 22 for the daycare's deliveries and the bank's courier, at the car park's end
local BAY18 = { x0 = -132, x1 = -121, z0 = -718, z1 = -696 }
local CARE_STAFF = { -727, -723 } -- the daycare's staff door on its east wall, 4 wide, about 10 from the bay
local DOOR_MIN = 4 -- (Gameplay) every door a job goes through is 4 wide (the guide's usual search needs 3.5); the bank's courier door stays 3, the wall ends there
local BANK_COURIER = { -706, -703 } -- the bank's courier door on its west wall, by the strongroom, off the turning space
local POOLPAD = { -181.5, -705, -170.5, -697 } -- (Gameplay) paving round the splash pool: the yard washer's place
local BOWLS = { { -168, -717.3 }, { -165.4, -717.3 } } -- water bowls by the back wall, 3 clear before each
local LAMPS18 = { { -132, -745.5 }, { -54.25, -745.5 } } -- Commerce Way's south-walk lamps, moved into the strip behind (the east one 2 west, before a pier of the bank)
local LOOP = { z = -670, w = 6, xEnd = -33, cornerX = -166, r = 24 } -- the Commons Loop's north side
local LAKE = { x0 = -175, x1 = -45, z0 = -655, r = 14 }

-- The small business premises (site 22): six units, the car park behind
local UNITS = { x0 = 215, x1 = 395, front = -797, back = -830, w = 30, h = 14 }
local FWALK = { -797, -791 } -- the front walk to Commerce Way's sidewalk (6: a ladder or the pole)
local BWALK = { -836, -830 } -- the back walk
local LOT = { x0 = 215, x1 = 395, rowA = { -858, -836 }, aisle = { -874, -858 }, rowB = { -896, -874 }, strip = { -900, -896 }, turn = 369 }
local WORK = { w = 11, n = 14 } -- row B: stalls for work vehicles, nosed in from the aisle
local VAN = { len = 19.65, w = 8.73 } -- the cargo van (VEHICLE_LIBRARY.md)
local PICKUP = { len = 21.1, w = 6.8 } -- the standard work pickup, as built (VEHICLE_LIBRARY.md section 14)
local BOXTRUCK = { len = 30.81 } -- the 26-ft box truck: longer than a bay (T&L to check if a business needs one)
local DOORW = { 12.5, 17.5 } -- each unit's front double door, from its west wall (the same in all six)
local LANDING = { x = { 9, 21 } } -- a landing of 12 x 6 at every front door, on the front walk
local PLANTERS22 = { 3, 27 } -- two small planters on each unit's front walk, clear of the landing
local STRIP_TREES = { 230, 260, 290, 320, 350, 380 } -- maples in grates along the car park's south edge
local STRIP_CROWN = 10 -- (Gameplay) their leaves start this high, clear of row B's vans (at Star Laundry leaves down to 4.63 cost a stall)
local VAN_H = 7.26 -- the cargo van's height (VEHICLE_LIBRARY.md)
local STRIP_LAMPS = { 245, 305, 365 }
local OFFICE_A = { x0 = 410, x1 = 480, z0 = -855, z1 = -805 } -- site 23 (approved, not built)

----------------------------------------------------------------------------------------------------
-- Checks
----------------------------------------------------------------------------------------------------
local fails = 0
local function check(ok, what) if not ok then fails += 1 print("  FAIL: " .. what) end end
local function tablesOn(seg) -- table centres along a terrace segment
	local n = math.floor((seg[2] - seg[1]) / TABLE_PITCH)
	local out = {}
	local x = (seg[1] + seg[2]) / 2 - (n - 1) * TABLE_PITCH / 2
	for _ = 1, n do
		for _, z in TERR_ROWS do table.insert(out, { x, z }) end
		x += TABLE_PITCH
	end
	return out
end

print("Downtown sites 17, 18 and 22 (proposed)")
print("Restaurant Row")
local wsum, tablesAll = 0, 0
for _, p in PLACES do
	wsum += p.x1 - p.x0
	local n = 0
	for _, seg in p.terr do
		n += #tablesOn(seg)
		check(seg[1] >= p.x0 and seg[2] <= p.x1, p.key .. ": its terrace stays in front of it")
		check(seg[2] <= p.door - DOOR_GAP / 2 or seg[1] >= p.door + DOOR_GAP / 2, p.key .. ": its terrace keeps the door's way clear")
	end
	p.tables = n
	tablesAll += n
	print(string.format("  %-14s %d wide x %d deep, %d high; terrace %d tables (%d seats)", p.title, p.x1 - p.x0, ROW.back - ROW.front, p.h, n, n * 4))
	check(n >= 6 and n <= 8, p.key .. ": its terrace is one job of 6 to 8 tables")
	-- the back yard: the bay, door, bins and bike stop side by side, the clear spot inside the door in one room
	local dc = (p.back[1] + p.back[2]) / 2
	check(p.back[2] - p.back[1] >= DOOR_MIN, p.key .. ": its back door is 4 wide")
	local inRoom = false
	for _, r in p.rooms do
		if r[1] <= dc - DROP.w / 2 and r[2] >= dc + DROP.w / 2 and r[3] <= ROW.back - DROP.d and r[4] == ROW.back then inRoom = true end
	end
	check(inRoom, p.key .. ": the clear 6 x 3 inside its back door is in one room")
end
local yardRuns = {}
for _, p in PLACES do
	for _, k in { "back", "bins", "bike", "bay" } do
		if p[k] then table.insert(yardRuns, { p.key .. "'s " .. k, p[k][1], p[k][2] }) end
	end
	if p.bay then check(p.bay[2] - p.bay[1] >= VAN.len + 2, p.key .. ": its bay takes the van with 2 to spare") end
end
for i, a in yardRuns do
	check(a[2] >= ROW.x0 and a[3] <= ROW.x1, a[1] .. " stays in the row's yard")
	for j = i + 1, #yardRuns do
		local b = yardRuns[j]
		check(a[3] <= b[2] or b[3] <= a[2], a[1] .. " and " .. b[1] .. " don't overlap (no van in front of a door)")
	end
end
check(BAY.z1 - BAY.z0 >= VAN.w + 0.25 and BAY.z0 >= ROW.back + 0.5 and BAY.z1 <= ROW.yard, "the bays are 9 deep, inside the yards")
check(TERR_ROWS[2] - TERR_ROWS[1] >= 8.8 - 0.01, "the terrace rows are 8.8 apart")
check(TERR_ROWS[1] - SET / 2 >= TERR.z0 - 0.01 and TERR_ROWS[2] + SET / 2 <= TERR.z1 + 0.01, "the café sets stay on the terrace")
check(wsum == ROW.x1 - ROW.x0, "the four places fill the row")
for _, t in SQ.TREES do
	if t[3] > -940 and t[3] < -930 then check(TERR.z0 >= t[3] + 2 + 6, "the terraces leave 6 before the tree grate at " .. t[2]) end
end
for _, b in BINS_TO do
	for _, t in SQ.TREES do check(math.abs(b[1] - t[2]) > 4 or math.abs(b[2] - t[3]) > 4, "a moved bin is clear of the grate at " .. t[2]) end
	for _, l in SQ.LAMPS do check(math.abs(b[1] - l[1]) > 3 or math.abs(b[2] - l[2]) > 3, "a moved bin is clear of the lamp at " .. l[1]) end
end
print(string.format("  terraces: %d tables on z %.1f..%.1f; the walk past them %d; the frontage walk and the band %.1f", tablesAll, TERR.z0, TERR.z1, TERR.z0 - (-932), ROW.front - TERR.z1 + 0))
print(string.format("  service lane: %d wide (one way, east), back yards %d deep, 3 van bays of 22 x %d (the coffee shop and the bakery share one)", LANE.z1 - LANE.z0, ROW.yard - ROW.back, BAY.z1 - BAY.z0))
print(string.format("  terrace rows %.1f apart: %.1f between the café sets, %.1f between the tabletops", TERR_ROWS[2] - TERR_ROWS[1], TERR_ROWS[2] - TERR_ROWS[1] - SET, TERR_ROWS[2] - TERR_ROWS[1] - 2.4))
check(LANE.z1 <= LANE.kerb - 1 and LANE.kerb <= -850, "the lane stays clear of site 34 (z -850)")
check(LANE.x0 + KERBS.flare[1] < 45, "the boulevard corner's cut stays clear of site 34 (x 45)")
check(ROW.x1 + 0 <= DRIVE.x0 - KERBS.corner, "the drive corner's cut stays east of the row")

print("The bank branch and the pet daycare")
check(BANK.x1 <= S18.x1 and CARE.x0 >= S18.x0 and YARD.x0 >= S18.x0 and YARD.z1 <= S18.z1, "both fit site 18")
check(YARD.x1 < PARK18.x0, "the yard keeps clear of the car park")
for _, l in LAMPS18 do
	check(l[1] < PARK18.aisle[1] - 3 or l[1] > PARK18.aisle[2] + 3, "a moved lamp keeps clear of the car park's drive")
	-- where it stands now too (on the walk, 0.7 from the road): clear of the drive's cut corners
	check(l[1] + 0.6 <= PARK18.aisle[1] - PARK18.mouth - 2 or l[1] - 0.6 >= PARK18.aisle[2] + PARK18.mouth + 2,
		"a lamp keeps 2 clear of the drive's cut corners")
	check(l[1] < BANK.porch[1] - 3 or l[1] > BANK.porch[2] + 3, "a moved lamp keeps clear of the bank's porch")
end
local stalls18 = 1 + 4 -- the drop-off space along the daycare's walk, the east row's four
check(BAY18.x0 >= PARK18.x0 and BAY18.z1 == PARK18.z1 and BAY18.z0 >= DROP18.z1 + 5, "the delivery bay is at the car park's end, south of the drop-off space")
check(DROP18.x0 >= PARK18.x0 and DROP18.x1 <= PARK18.aisle[1] - 4 and DROP18.z1 - DROP18.z0 >= 15.87 + 1 and DROP18.x1 - DROP18.x0 >= 7.38 + 0.5,
	"the drop-off space takes the library's SUV (15.87 x 7.38) along the drive, clear of it")
check(BAY18.z1 - BAY18.z0 >= PICKUP.len + 0.5 and BAY18.x1 - BAY18.x0 >= VAN.w + 2, "a van or a pickup fits the delivery bay")
local toStaff = math.sqrt((BAY18.x0 - CARE.x1) ^ 2 + (BAY18.z0 - CARE_STAFF[2]) ^ 2) -- the bay's corner to the door
check(CARE_STAFF[1] >= CARE.z0 and CARE_STAFF[2] <= CARE.z1 and toStaff <= 11, "the daycare's staff door is about 10 from the bay")
check(BANK_COURIER[1] >= BANK.z0 and BANK_COURIER[2] <= BANK.z1 and BANK_COURIER[1] >= PARK18.stallEnd, "the bank's courier door opens off the car park's end")
check(DOGPATH.x1 - DOGPATH.x0 >= 6, "option A's gate and path are 6 wide")
check(CARE_STAFF[2] - CARE_STAFF[1] >= DOOR_MIN, "the daycare's staff door is 4 wide")
local wb = DOGWAIT.B
check(wb[1] >= CARE.door + 2.5 or wb[3] <= CARE.door - 2.5, "option B's waiting place is beside the front door, not in front of it")
check(wb[1] >= CARE.x0 and wb[3] <= PARK18.x0 and wb[2] >= FRONT18[1] and wb[4] <= FRONT18[2], "option B's waiting place is on the daycare's paved front")
local wa = DOGWAIT.A
check(wa[1] >= YARD.x0 and wa[3] <= YARD.x1 and wa[2] >= YARD.z0 and wa[4] <= YARD.z1 and wa[3] - wa[1] >= 6 and wa[4] - wa[2] >= 6, "the dogs' 6 x 6 by the walk-out gate is in the yard")
check(POOLPAD[1] <= -176 - 2.6 - 1 and POOLPAD[3] >= -176 + 2.6 + 1 and POOLPAD[2] <= -701 - 2.6 - 1 and POOLPAD[4] >= -701 + 2.6 + 1 and POOLPAD[4] <= YARD.z1, "the paved pad goes round the splash pool")
for _, b in BOWLS do check(b[2] + 0.6 + 3 <= -712, "a bowl has 3 clear before it, short of the ramp") end
print(string.format("  bank %d x %d x %d; daycare %d x %d x %d; yard %d x %d, fenced %d high", BANK.x1 - BANK.x0, BANK.z1 - BANK.z0, BANK.h, CARE.x1 - CARE.x0, CARE.z1 - CARE.z0, CARE.h, YARD.x1 - YARD.x0, YARD.z1 - YARD.z0, YARD.fence))
print(string.format("  car park: %d spaces (1 for the daycare's drop-off, 1 accessible) and a delivery bay of %d x %d at the end, %.1f from the daycare's staff door; drive %d wide, its corners cut %d", stalls18, BAY18.x1 - BAY18.x0, BAY18.z1 - BAY18.z0, toStaff, PARK18.aisle[2] - PARK18.aisle[1], PARK18.mouth))
print(string.format("  option A, the dogs' path to the Commons Loop: %d wide, %d long", DOGPATH.x1 - DOGPATH.x0, DOGPATH.z1 - DOGPATH.z0))

print("The small business premises")
local unitsN = (UNITS.x1 - UNITS.x0) / UNITS.w
check(unitsN == 6, "six units of 30")
local rowAD, rowBD, aisleW = LOT.rowA[2] - LOT.rowA[1], LOT.rowB[2] - LOT.rowB[1], LOT.aisle[2] - LOT.aisle[1]
print(string.format("  %d units, each %d x %d x %d, the same inside (doors, windows and services in the same places)", unitsN, UNITS.w, UNITS.front - UNITS.back, UNITS.h))
print(string.format("  row A: 12 stalls (2 accessible) and %d loading bays of 12 x %d; aisle %d; row B: %d work-vehicle stalls of %d x %d; drive %d wide", unitsN, rowAD, aisleW, WORK.n, WORK.w, rowBD, DRIVE.x1 - DRIVE.x0))
print(string.format("  a landing of %d x %d at every front door; the planted strip %d deep", LANDING.x[2] - LANDING.x[1], FWALK[2] - FWALK[1], LOT.strip[2] - LOT.strip[1]))
check(UNITS.x1 < OFFICE_A.x0 - 8, "the units stay clear of the offices' west walk")
check(LOT.x0 + WORK.n * WORK.w <= LOT.turn, "the work-vehicle stalls end before the turning head")
check(LOT.x1 - LOT.turn >= 20, "the turning head is at least 20 long")
check(rowAD >= PICKUP.len + 0.5 and rowAD >= VAN.len + 0.5, "a van or a pickup fits a loading bay and row A's stalls")
check(rowBD >= PICKUP.len + 0.5 and WORK.w >= VAN.w + 2, "a van or a pickup fits a work-vehicle stall, with room for its doors")
check(aisleW >= 16, "the aisle is 16 for vans backing in")
check(LOT.strip[1] >= -900 and LOT.rowA[2] <= BWALK[1], "the car park stays inside site 22's lot (z -900 to -836)")
check(DRIVE.z0 <= LOT.aisle[1] and DRIVE.z0 <= LANE.z0, "the drive reaches the lane and the car park's aisle")
check(LANDING.x[1] <= DOORW[1] - 3 and LANDING.x[2] >= DOORW[2] + 3, "each landing reaches 3 past its door on both sides")
for _, px in PLANTERS22 do check(px + 1.2 <= LANDING.x[1] or px - 1.2 >= LANDING.x[2], "the planters keep clear of the landing") end
for _, t in STRIP_TREES do for _, l in STRIP_LAMPS do check(math.abs(t - l) >= 10, "the strip's lamps keep clear of its trees") end end
check(STRIP_CROWN >= VAN_H + 2, "the strip's maples keep their leaves 2 above a van in row B")

-- What the game looks for (section 3.6; Gameplay, 2026-12-31): one door point a unit, the working leaves, the sign
do
	local REACH, NEAR = 8, 14 -- Config/Companies: the button shows from 8, the card works to 14
	local POINT = { x = 15, z = -794, half = 2, y0 = 0.8, y1 = 6.8 } -- ServicePoint, PlaceId "BusinessUnits"
	local LEAVES = { west = { 12.5, 14.95 }, east = { 15.05, 17.5 } } -- the front double door's two leaves, 0.1 apart (Gameplay: DoorPairs pairs up to 0.3, and 0.3 itself rounds over)
	local HINGES = { 12.5, 17.5 } -- the middle of each leaf's Hinge, on its outer edge: DoorPairs measures from there
	local STAFF = { 23, 27, hinge = 27 } -- the staff door in the back wall, hinged at its east side
	local WASH = { x = { 0.5, 9.5 }, z = { UNITS.back + 0.4, UNITS.back + 9.4 } } -- the washroom and tea point
	local SIGN = { w = 26, h = 2.4, margin = 0.2 }
	local NAMES = { "BusinessUnits", "Unit1", "Unit6", "Front", "Staff" }
	print(string.format("  door points at +%d, z %d, 30 apart (button %d, card %d); front leaves %.2f long, %.2f apart", POINT.x, POINT.z, REACH, NEAR, LEAVES.west[2] - LEAVES.west[1], LEAVES.east[1] - LEAVES.west[2]))
	check(POINT.x - POINT.half >= LANDING.x[1] and POINT.x + POINT.half <= LANDING.x[2], "each door point stands on its landing")
	check(POINT.z - POINT.half >= FWALK[1] and POINT.z + POINT.half <= FWALK[2], "and on the front walk, outside the door")
	check(math.abs((POINT.y0 + POINT.y1) / 2 - (POINT.y0 + 3)) < 0.01, "its middle about 3 above the landing")
	check(UNITS.w >= 2 * NEAR, "no unit's card reaches the next unit's door point")
	check(UNITS.w >= 2 * REACH, "nor does its button")
	check(LEAVES.west[1] == DOORW[1] and LEAVES.east[2] == DOORW[2], "the two leaves fill the double door")
	check(LEAVES.east[1] - LEAVES.west[2] <= 0.2 + 1e-6, "the leaves' free edges are 0.2 apart at the most")
	check(HINGES[1] == LEAVES.west[1] and HINGES[2] == LEAVES.east[2], "each Hinge's middle is on its leaf's outer edge")
	for i = 1, 6 do -- DoorPairs' distance at each unit's real x, hinge to hinge less the two leaves
		local x0 = UNITS.x0 + (i - 1) * UNITS.w
		local gap = (x0 + HINGES[2]) - (x0 + HINGES[1]) - (LEAVES.west[2] - LEAVES.west[1]) - (LEAVES.east[2] - LEAVES.east[1])
		check(gap < 0.3 - 0.1, "Unit " .. i .. "'s leaves pair as one door, well inside DoorPairs' 0.3")
	end
	for _, l in LEAVES do check(l[2] - l[1] <= 3, "a front leaf swings inside the 3 kept clear") end
	check(STAFF[2] - STAFF[1] >= 4 and STAFF.hinge == STAFF[2], "the staff door is 4 wide, hinged at its east side")
	check(UNITS.w - STAFF.hinge >= 2, "its open leaf stands clear of the east wall")
	local staffClear = { x = { STAFF[1], STAFF[2] }, z = { UNITS.back, UNITS.back + (STAFF[2] - STAFF[1]) + 3 } }
	check(staffClear.x[1] >= WASH.x[2] or staffClear.z[1] >= WASH.z[2], "the staff door's swing and 3 beyond miss the washroom")
	check(DOORW[1] >= WASH.x[2] or UNITS.front - 3 >= WASH.z[2], "the 3 inside the front door miss the washroom")
	check(STAFF[1] >= 20, "the staff door stays clear of the roller door (+10 to +20)")
	check(SIGN.w - 2 * SIGN.margin > 0 and math.abs((SIGN.w - 2 * SIGN.margin) / SIGN.w - 0.985) < 0.001 and math.abs((SIGN.h - 2 * SIGN.margin) / SIGN.h - 0.833) < 0.001, "the sign's label fills the panel but for 0.2")
	for _, n in NAMES do check(#n <= 50, "attribute strings stay inside Roblox's 50") end
end
print(fails == 0 and "All checks pass." or (fails .. " checks FAIL."))

----------------------------------------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------------------------------------
local C = {
	bg = "#f6f5f1", sky = "#e7eef4", grass = "#8fb86a", grassDark = "#7ba05b", tree = "#3f6b32", treeEdge = "#2d4f24",
	asphalt = "#6f6f73", walk = "#c9ccd1", pavers = "#d8cdb4", band = "#cdb98f", concrete = "#bdb8ae", bike = "#5aa469",
	water = "#5b9bd5", loop = "#9c5b45", greybox = "#e1e1e4", text = "#1d1d1d", grey = "#666666", job = "#d9822b",
	brick = "#9c4a3a", brickDark = "#7a3628", stone = "#d6cebe", stoneDark = "#b3a88f", granite = "#3b3c42",
	green = "#2f4a3a", gold = "#d9b45a", cream = "#efe3c6", creamLight = "#f6efdc", blue = "#86a9c4", navy = "#2b3f5c",
	ochre = "#d3975f", terracotta = "#a6533a", shutter = "#41603f", charBrick = "#4d3f3a", steel = "#2a2b2f",
	whiteBrick = "#eceae4", sage = "#7d9a7a", bronze = "#5c4a33", glass = "#8fb3c9", glassDark = "#6d8fa3", frost = "#e2e9ec",
	cladding = "#c9ccd0", roller = "#9a9ea4", frame = "#f4f1ea", accessible = "#2f6db5",
}
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local DEFS = [[<defs>
<pattern id="hatch" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="7" height="7" fill="#6f6f73"/><rect width="2.6" height="7" fill="#e8c547"/></pattern>
<pattern id="hatchw" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="6" fill="#6f6f73"/><rect width="2" height="6" fill="#f2f2f2"/></pattern>
<pattern id="pavers" width="9" height="9" patternUnits="userSpaceOnUse"><rect width="9" height="9" fill="#d8cdb4"/><path d="M0 0.3H9M0 4.8H9M4.5 0V4.5M0 4.5V9" stroke="#c7b998" stroke-width="0.6" fill="none"/></pattern>
<pattern id="turf" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#7fae5c"/><circle cx="1.5" cy="1.5" r="0.7" fill="#93c16c"/><circle cx="4.5" cy="4.2" r="0.7" fill="#6f9e4e"/></pattern>
<pattern id="slats" width="4" height="3" patternUnits="userSpaceOnUse"><rect width="4" height="3" fill="#9a9ea4"/><rect y="2.3" width="4" height="0.7" fill="#7f838a"/></pattern>
<pattern id="tiles" width="5" height="4" patternUnits="userSpaceOnUse"><rect width="5" height="4" fill="#a6533a"/><rect y="3" width="5" height="1" fill="#8a4330"/><rect x="2.3" width="0.6" height="3" fill="#b8644a"/></pattern>
<pattern id="brickp" width="8" height="4" patternUnits="userSpaceOnUse"><rect width="8" height="4" fill="none"/><path d="M0 3.7H8M4 0V3.7" stroke="#000" stroke-opacity="0.12" stroke-width="0.5"/></pattern>
<pattern id="rib" width="4" height="10" patternUnits="userSpaceOnUse"><rect width="4" height="10" fill="#c9ccd0"/><rect width="0.9" height="10" fill="#b2b6bb"/></pattern>
<linearGradient id="skyg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#d9e6f0"/><stop offset="1" stop-color="#f3f6f8"/></linearGradient>
</defs>]]

local function Sheet(W)
	local sh = { out = {}, W = W, clips = 0 }
	function sh.add(s) table.insert(sh.out, s) end
	function sh.rect(x, y, w, h, fill, extra)
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', x, y, w, h, fill, extra or ""))
	end
	function sh.text(x, y, str, size, extra)
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" %s>%s</text>', x, y, size or 12, extra or "", esc(str)))
	end
	-- a block of lines: "# " starts a bold heading line, "~ " an orange one; returns the y after it
	function sh.lines(x, y, list, size, gap)
		for _, l in list do
			local head, s = string.sub(l, 1, 2), l
			local extra = 'fill="#333"'
			if head == "# " then s, extra = string.sub(l, 3), 'font-weight="700" fill="#1d1d1d"' end
			if head == "~ " then s, extra = string.sub(l, 3), 'font-weight="700" fill="' .. C.job .. '"' end
			if s ~= "" then sh.text(x, y, s, size, extra) end
			y += gap
		end
		return y
	end
	function sh.panel(x, y, w, h, title)
		sh.rect(x, y, w, h, "#ffffff", 'rx="8" stroke="#d8d8d8" stroke-width="1.5"')
		if title then sh.text(x + 14, y + 24, title, 15, 'font-weight="700"') end
	end
	function sh.clip(x, y, w, h)
		sh.clips += 1
		local id = "c" .. sh.clips
		sh.add(string.format('<clipPath id="%s"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f"/></clipPath><g clip-path="url(#%s)">', id, x, y, w, h, id))
	end
	function sh.unclip() sh.add("</g>") end
	function sh.tag(x, y, label, color)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="9" fill="%s" stroke="#ffffff" stroke-width="2"/><text x="%.1f" y="%.1f" font-size="%d" font-weight="700" fill="#ffffff" text-anchor="middle" dominant-baseline="central">%s</text>', x, y, color or C.job, x, y, #label > 1 and 8 or 10, esc(label)))
	end
	function sh.finish(path, H, title, sub)
		H = math.ceil(H)
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif">%s<rect width="%d" height="%d" fill="%s"/>', sh.W, H, sh.W, H, DEFS, sh.W, H, C.bg)
		local t = string.format('<text x="24" y="36" font-size="24" font-weight="700">%s</text><text x="24" y="58" font-size="13" fill="#444">%s</text>', esc(title), esc(sub))
		fs.writeFile(path, head .. t .. table.concat(sh.out, "\n") .. "</svg>")
		print(path, sh.W .. "x" .. H)
	end
	return sh
end

-- A plan from above: region R (studs) at s px a stud, its top-left at (ox, oy)
local function Plan(sh, ox, oy, R, s)
	local p = { s = s, W = (R.x1 - R.x0) * s, H = (R.z1 - R.z0) * s, ox = ox, oy = oy }
	function p.X(x) return ox + (x - R.x0) * s end
	function p.Y(z) return oy + (z - R.z0) * s end
	function p.rect(x0, z0, x1, z1, fill, extra)
		sh.rect(p.X(math.min(x0, x1)), p.Y(math.min(z0, z1)), math.abs(x1 - x0) * s, math.abs(z1 - z0) * s, fill, extra)
	end
	function p.circle(x, z, r, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', p.X(x), p.Y(z), r * s, fill, extra or ""))
	end
	function p.line(pts, color, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", p.X(q[1]), p.Y(q[2]))) end
		sh.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" %s/>', table.concat(t, " "), color, w, extra or ""))
	end
	function p.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", p.X(q[1]), p.Y(q[2]))) end
		sh.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function p.text(x, z, str, size, extra)
		extra = extra or ""
		local halo = if extra:find("stroke=") then "" else 'stroke="#ffffff" stroke-width="3" paint-order="stroke" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" %s%s>%s</text>', p.X(x), p.Y(z), size or 11, halo, extra, esc(str)))
	end
	function p.tag(x, z, label, color) sh.tag(p.X(x), p.Y(z), label, color) end
	function p.tree(x, z, r) p.circle(x, z, r or 6, C.tree, 'fill-opacity="0.88" stroke="' .. C.treeEdge .. '" stroke-width="1"') end
	function p.lamp(x, z) p.circle(x, z, 0.9, "#f5c242", 'stroke="#222" stroke-width="1"') end
	function p.arrow(x0, z0, x1, z1, color)
		local a, b, c, d = p.X(x0), p.Y(z0), p.X(x1), p.Y(z1)
		local ang = math.atan2(d - b, c - a)
		local h1x, h1y = c - 7 * math.cos(ang - 0.45), d - 7 * math.sin(ang - 0.45)
		local h2x, h2y = c - 7 * math.cos(ang + 0.45), d - 7 * math.sin(ang + 0.45)
		sh.add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="2"/><polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>', a, b, c, d, color or "#ffffff", c, d, h1x, h1y, h2x, h2y, color or "#ffffff"))
	end
	function p.rooms(list, outline, fill)
		p.rect(outline[1], outline[2], outline[3], outline[4], fill or "#ffffff")
		for _, r in list do
			p.rect(r[1], r[3], r[2], r[4], "none", 'stroke="#7a7a7a" stroke-width="1"')
		end
		for _, r in list do
			local w = math.abs(r[2] - r[1]) * s
			local size = if w < 60 then 8 else 9.5
			p.text((r[1] + r[2]) / 2, (r[3] + r[4]) / 2 + (r[6] or 0), r[5], size, 'fill="#444"') -- r[6]: the label moved (clear of a door's spot)
		end
		p.rect(outline[1], outline[2], outline[3], outline[4], "none", 'stroke="#333" stroke-width="2.4"')
	end
	function p.compass(x, y)
		sh.add(string.format('<g transform="translate(%.1f,%.1f)"><circle r="17" fill="#ffffff" fill-opacity="0.9"/><polygon points="0,-13 6,5 0,1 -6,5" fill="#222"/><text y="13" font-size="10" font-weight="700" text-anchor="middle">N</text></g>', x, y))
	end
	function p.scale(x, y, studs)
		local w = studs * s
		sh.add(string.format('<g transform="translate(%.1f,%.1f)"><rect x="-6" y="-18" width="%.1f" height="30" rx="4" fill="#ffffff" fill-opacity="0.9"/><rect width="%.1f" height="6" fill="#fff" stroke="#222"/><rect width="%.1f" height="6" fill="#222"/><text x="%.1f" y="-6" font-size="10" text-anchor="end">%d studs</text></g>', x, y, w + 12, w, w / 2, w, studs))
	end
	return p
end

-- A front at street level: world x from x0 to x1 at s px a stud, the ground at gy. mirror: looking south (+Z),
-- so east is on the left of the picture.
local function Elev(sh, ox, gy, x0, x1, s, mirror)
	local e = { s = s, W = (x1 - x0) * s, gy = gy }
	function e.X(x) return if mirror then ox + (x1 - x) * s else ox + (x - x0) * s end
	function e.Y(h) return gy - h * s end
	function e.box(xa, xb, h0, h1, fill, extra)
		local a, b = e.X(xa), e.X(xb)
		sh.rect(math.min(a, b), e.Y(math.max(h0, h1)), math.abs(b - a), math.abs(h1 - h0) * s, fill, extra)
	end
	function e.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", e.X(q[1]), e.Y(q[2]))) end
		sh.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function e.line(pts, color, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", e.X(q[1]), e.Y(q[2]))) end
		sh.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" %s/>', table.concat(t, " "), color, w, extra or ""))
	end
	function e.text(x, h, str, size, extra)
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" %s>%s</text>', e.X(x), e.Y(h), size or 11, extra or "", esc(str)))
	end
	function e.circle(x, h, r, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', e.X(x), e.Y(h), r * s, fill, extra or ""))
	end
	-- a round-headed opening: straight sides from h0 to hs, a half circle above
	function e.arch(xc, w, h0, hs, fill, extra)
		local a, b = e.X(xc - w / 2), e.X(xc + w / 2)
		local l, r = math.min(a, b), math.max(a, b)
		local rad = (r - l) / 2
		sh.add(string.format('<path d="M %.1f %.1f L %.1f %.1f A %.1f %.1f 0 0 1 %.1f %.1f L %.1f %.1f Z" fill="%s" %s/>', l, e.Y(h0), l, e.Y(hs), rad, rad, r, e.Y(hs), r, e.Y(h0), fill, extra or ""))
	end
	-- a scallop hanging below h (an awning's edge)
	function e.scallop(xa, xb, h, depth, fill)
		local a, b = e.X(xa), e.X(xb)
		local l, r = math.min(a, b), math.max(a, b)
		sh.add(string.format('<path d="M %.1f %.1f A %.1f %.1f 0 0 0 %.1f %.1f Z" fill="%s"/>', l, e.Y(h), (r - l) / 2, depth * s, r, e.Y(h), fill))
	end
	function e.window(xc, w, h0, h1, o)
		o = o or {}
		local fw, frame = o.fw or 0.32, o.frame or C.frame
		e.box(xc - w / 2, xc + w / 2, h0, h1, frame)
		e.box(xc - w / 2 + fw, xc + w / 2 - fw, h0 + fw, h1 - fw, o.glass or C.glass)
		if o.bars then
			for k = 1, o.bars - 1 do
				local x = xc - w / 2 + w * k / o.bars
				e.box(x - fw / 2, x + fw / 2, h0, h1, frame)
			end
		end
		for _, rh in o.rails or {} do e.box(xc - w / 2, xc + w / 2, rh - fw / 2, rh + fw / 2, frame) end
		if o.blind then e.box(xc - w / 2 + fw, xc + w / 2 - fw, h1 - fw - (h1 - h0) * o.blind, h1 - fw, "#e9e4d8", 'opacity="0.92"') end
		e.poly({ { xc - w / 2 + fw + 0.15, h1 - fw - 0.15 }, { xc - w / 2 + fw + w * 0.3, h1 - fw - 0.15 }, { xc - w / 2 + fw + 0.15, h1 - fw - (h1 - h0) * 0.45 } }, "#ffffff", 'opacity="0.2"')
	end
	function e.awning(xa, xb, h0, h1, c1, c2, n)
		local w = (xb - xa) / n
		for k = 0, n - 1 do
			local col = if k % 2 == 0 then c1 else c2
			e.box(xa + k * w, xa + (k + 1) * w, h0, h1, col)
			e.scallop(xa + k * w, xa + (k + 1) * w, h0, 0.55, col)
		end
		e.box(xa, xb, h1 - 0.15, h1, "#000000", 'opacity="0.15"')
	end
	function e.person(x, shirt, kid)
		local k = kid and 0.72 or 1
		e.box(x - 0.55 * k, x - 0.08, 0, 2.3 * k, "#3b3f46")
		e.box(x + 0.08, x + 0.55 * k, 0, 2.3 * k, "#3b3f46")
		e.box(x - 0.8 * k, x + 0.8 * k, 2.2 * k, 4.3 * k, shirt or "#5b7fa6", 'rx="2"')
		e.circle(x, 4.8 * k, 0.5 * k, "#c99a78")
	end
	function e.dog(x, col, dir)
		dir = dir or 1
		e.box(x - 0.9, x + 0.9, 0.75, 1.5, col or "#8a6a4a", 'rx="2"')
		for _, lx in { -0.7, -0.35, 0.35, 0.7 } do e.box(x + lx - 0.1, x + lx + 0.1, 0, 0.8, col or "#8a6a4a") end
		e.circle(x + 1.05 * dir, 1.75, 0.42, col or "#8a6a4a")
	end
	function e.tree(x, clear, top, r, dashed)
		if dashed then
			sh.add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#5a4a3a" stroke-width="2" stroke-dasharray="4 3" opacity="0.7"/>', e.X(x), e.Y(0), e.X(x), e.Y(clear + 1)))
			sh.add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#3f6b32" fill-opacity="0.08" stroke="#3f6b32" stroke-width="1.6" stroke-dasharray="6 4"/>', e.X(x), e.Y((clear + top) / 2), r * s, (top - clear) / 2 * s))
		else
			e.box(x - 0.35, x + 0.35, 0, clear + 1, "#5a4a3a")
			sh.add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s" fill-opacity="0.92"/>', e.X(x), e.Y((clear + top) / 2), r * s, (top - clear) / 2 * s, C.tree))
		end
	end
	function e.lamp(x)
		e.box(x - 0.22, x + 0.22, 0, 11.4, "#2b2b2e")
		e.box(x - 0.55, x + 0.55, 0, 0.9, "#2b2b2e")
		e.poly({ { x - 0.75, 11.4 }, { x + 0.75, 11.4 }, { x + 0.5, 12.8 }, { x - 0.5, 12.8 } }, "#f3d98a", 'stroke="#2b2b2e" stroke-width="1.2"')
		e.poly({ { x - 0.6, 12.8 }, { x + 0.6, 12.8 }, { x, 13.4 } }, "#2b2b2e")
	end
	function e.parasol(x, col)
		e.box(x - 0.1, x + 0.1, 0, 7.7, "#4a4a4a")
		e.poly({ { x - 3.1, 7.3 }, { x + 3.1, 7.3 }, { x, 8.9 } }, col, 'opacity="0.9"')
		e.box(x - 3.1, x + 3.1, 6.95, 7.3, col, 'opacity="0.9"')
		e.box(x - 1.3, x + 1.3, 2.4, 2.6, "#5a5a5a")
		e.box(x - 0.1, x + 0.1, 0, 2.4, "#5a5a5a")
	end
	function e.car(x, col, len)
		len = len or 15
		e.box(x - len / 2, x + len / 2, 1.2, 3.6, col, 'rx="3"')
		e.poly({ { x - len * 0.3, 3.6 }, { x + len * 0.22, 3.6 }, { x + len * 0.12, 5.4 }, { x - len * 0.2, 5.4 } }, col)
		e.poly({ { x - len * 0.26, 3.7 }, { x + len * 0.18, 3.7 }, { x + len * 0.1, 5.15 }, { x - len * 0.17, 5.15 } }, "#b9cbd6")
		for _, wx in { -len * 0.3, len * 0.3 } do e.circle(x + wx, 1.2, 1.15, "#222") end
	end
	function e.ticks(xAt, list)
		for _, t in list do
			local y = e.Y(t[1])
			sh.add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#999" stroke-width="1"/><text x="%.1f" y="%.1f" font-size="10" fill="#777" text-anchor="end" dominant-baseline="central">%s</text>', xAt - 4, y, xAt + 4, y, xAt - 7, y, esc(t[2])))
		end
	end
	function e.label(xa, xb, lines, y)
		local xc = (e.X(xa) + e.X(xb)) / 2
		for i, l in lines do
			sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" text-anchor="middle" %s>%s</text>', xc, y + (i - 1) * 15, i == 1 and "13" or "10.5", i == 1 and 'font-weight="700"' or 'fill="#555"', esc(l)))
		end
	end
	return e
end

local function jobLegend(sh, x, y, list, size)
	for _, j in list do
		sh.tag(x + 9, y, j[1], j[3])
		local yy = y
		for i, l in j[2] do
			sh.text(x + 24, yy + 4 + (i - 1) * (size + 3), l, size, i == 1 and 'font-weight="700"' or 'fill="#444"')
		end
		y += math.max(26, #j[2] * (size + 3) + 10)
	end
	return y
end

----------------------------------------------------------------------------------------------------
-- 48: Restaurant Row
----------------------------------------------------------------------------------------------------
do
	local sh = Sheet(1640)
	local R = { x0 = -4, x1 = 228, z0 = -988, z1 = -842 }
	local s = 6
	sh.panel(24, 76, 1592, 40 + (R.z1 - R.z0) * s + 18, "From above: the row on the square's south side, its terraces, the service lane behind")
	local p = Plan(sh, 38, 116, R, s)
	sh.clip(p.ox, p.oy, p.W, p.H)
	p.rect(R.x0, R.z0, R.x1, R.z1, C.grass)
	-- the boulevard (east half) and its sidewalk
	p.rect(R.x0, R.z0, BLVD.east[2], R.z1, C.asphalt)
	p.rect(BLVD.median[1], R.z0, BLVD.median[2], R.z1, C.grassDark)
	p.rect(BLVD.east[2] - BLVD.bike, R.z0, BLVD.east[2], R.z1, C.bike, 'opacity="0.75"')
	for z = R.z0, R.z1, 14 do p.rect(13.3, z, 13.7, z + 7, "#ffffff") end
	p.rect(BLVD.walkE[1], R.z0, BLVD.walkE[2], R.z1, C.walk)
	p.text(12, -960, "Westbridge Boulevard (northbound)", 11, 'transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(12), p.Y(-960)) .. ')" fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	-- Bridge Square (built): pavers, its band, the fountain, planters, trees, lamps, benches, bins
	p.rect(SQ.x0, R.z0, SQ.x1, SQ.z1, "url(#pavers)")
	p.rect(SQ.x0, SQ.z1 - SQ.KERB, SQ.x1, SQ.z1, C.band)
	p.rect(SQ.x1 - SQ.KERB, R.z0, SQ.x1, SQ.z1, C.band)
	local F = SQ.FOUNTAIN
	p.circle(F.x, F.z, F.r + F.ring, "#cbbd9c")
	p.circle(F.x, F.z, F.r, "#c9bfa6", 'stroke="#9b8f73" stroke-width="2"')
	p.circle(F.x, F.z, F.r - 1.4, C.water)
	p.circle(F.x, F.z, 2.4, "#d9d2bf")
	p.text(F.x, F.z - F.r - F.ring - 3.5, "the fountain (the row's door-to-door axis is x 111)", 10, 'fill="#555"')
	p.rect(SQ.EVENT.x0, R.z0, SQ.EVENT.x1, SQ.EVENT.z1, "none", 'stroke="#9b8f73" stroke-width="1" stroke-dasharray="5 4"')
	p.text((SQ.EVENT.x0 + SQ.EVENT.x1) / 2, -970, "the event space", 10, 'fill="#555"')
	for _, pl in SQ.PLANTERS do p.rect(pl[2], pl[3], pl[4], pl[5], "#cdb98f", 'stroke="#9b8f73" stroke-width="1"') p.rect(pl[2] + 0.8, pl[3] + 0.8, pl[4] - 0.8, pl[5] - 0.8, "#6f9a4f") end
	for _, t in SQ.TABLES do p.circle(t[1], t[2], 2.2, "#ffffff", 'stroke="#8a7a5a" stroke-width="1"') end
	-- (the square as it stood: its walk benches and two bins before the terraces, BridgeSquarePlan's SQ.TERRACES)
	local benches = table.clone(SQ.BENCHES)
	if SQ.TERRACES then
		for _, b in SQ.WALK_BENCHES do table.insert(benches, b) end
	end
	for _, b in benches do
		local south = b[2] > -930 and b[2] < -920 and (b[1] == 53 or b[1] == 89 or b[1] == 133 or b[1] == 169)
		local dx, dz = math.abs(b[3] - b[1]), math.abs(b[4] - b[2])
		local w, d = if dx > dz then 1.4 else 4.2, if dx > dz then 4.2 else 1.4
		if south then
			p.rect(b[1] - w / 2, b[2] - d / 2, b[1] + w / 2, b[2] + d / 2, "none", 'stroke="#8a3a2a" stroke-width="1.5" stroke-dasharray="3 2"')
		else
			p.rect(b[1] - w / 2, b[2] - d / 2, b[1] + w / 2, b[2] + d / 2, "#7a5a3a")
		end
	end
	for i, b0 in SQ.BINS do
		local b = (SQ.BINS_BEFORE or {})[i] or b0
		local moved = (b[1] == 72 or b[1] == 151) and b[2] == -926
		p.circle(b[1], b[2], 0.9, moved and "none" or "#3a3a3a", moved and 'stroke="#8a3a2a" stroke-width="1.5" stroke-dasharray="2 2"' or "")
	end
	for _, b in BINS_TO do p.circle(b[1], b[2], 0.9, "#3a3a3a", 'stroke="#d9822b" stroke-width="2"') end
	for _, t in SQ.TREES do
		p.rect(t[2] - 2, t[3] - 2, t[2] + 2, t[3] + 2, "#5d5a52")
		p.tree(t[2], t[3], 5.2)
	end
	for _, l in SQ.LAMPS do p.lamp(l[1], l[2]) end
	-- the terraces (z -926..-911.5) and the row's own frontage walk
	p.rect(SQ.x0, FRONTAGE.z0, ROW.x1, FRONTAGE.z1, "url(#pavers)")
	p.rect(BLVD.walkE[2], ROW.front, ROW.x0, LANE.z0, "url(#pavers)") -- the corner strip
	for _, pl in PLACES do
		for _, seg in pl.terr do
			p.rect(seg[1], TERR.z0, seg[2], TERR.z1, "#efe6d0", 'stroke="#b39b6a" stroke-width="1"')
			for _, t in tablesOn(seg) do
				p.circle(t[1], t[2], 1.2, "#ffffff", 'stroke="#555" stroke-width="1"')
				for _, o in { { -1.9, 0 }, { 1.9, 0 }, { 0, -1.9 }, { 0, 1.9 } } do p.circle(t[1] + o[1], t[2] + o[2], 0.55, "#7a7a7a") end
			end
			if pl.parasol then
				for i, t in tablesOn(seg) do
					if i % 2 == 1 then p.circle(t[1], (TERR.z0 + TERR.z1) / 2, 3.1, pl.parasol, 'fill-opacity="0.35" stroke="' .. pl.parasol .. '" stroke-width="1"') end
				end
			else -- the grill's steel frame
				p.rect(seg[1] + 0.5, TERR.z0 + 0.5, seg[2] - 0.5, TERR.z1 - 0.5, "none", 'stroke="#2a2b2f" stroke-width="2.5"')
				for x = seg[1] + 0.5, seg[2] - 0.5, 7.25 do p.rect(x - 0.4, TERR.z0 + 0.1, x + 0.4, TERR.z0 + 0.9, "#2a2b2f") p.rect(x - 0.4, TERR.z1 - 0.9, x + 0.4, TERR.z1 - 0.1, "#2a2b2f") end
			end
		end
	end
	p.text(110, -929, "the walk past the terraces: 6 wide, to the tree grates", 10, 'fill="#5a4a2a"')
	-- the four places: rooms, walls and doors
	for _, pl in PLACES do
		p.rooms(pl.rooms, { pl.x0, ROW.front, pl.x1, ROW.back }, pl.tint)
		p.rect(pl.door - 2.5, ROW.front - 0.6, pl.door + 2.5, ROW.front + 0.6, "#ffffff", 'stroke="#333" stroke-width="1"')
		p.text((pl.x0 + pl.x1) / 2, ROW.front + 4.2, pl.title, 12, 'font-weight="700"')
	end
	-- the coffee shop's corner door and windows on the boulevard side
	p.rect(ROW.x0 - 0.6, -900, ROW.x0 + 0.6, -892, C.glass, 'stroke="#333" stroke-width="1"')
	-- back yards (10 deep, plain concrete), van bays of 22 x 9 (the coffee shop's and the bakery's shared), bin stores,
	-- bike stops, back doors, and the clear 6 x 3 just inside each door (dashed blue)
	p.rect(ROW.x0, ROW.back, ROW.x1, ROW.yard, C.concrete)
	for _, pl in PLACES do
		if pl.bay then
			p.rect(pl.bay[1], BAY.z0, pl.bay[2], BAY.z1, "url(#hatch)", 'opacity="0.85"')
			p.text((pl.bay[1] + pl.bay[2]) / 2, BAY.z0 + 2.6, "van bay 22 × 9", 8, 'fill="#444"')
		end
		p.rect(pl.bins[1], ROW.back + 0.5, pl.bins[2], ROW.back + 4.5, "#8f8b84", 'stroke="#555" stroke-width="1"')
		for k = 0, 2 do p.rect(pl.bins[1] + 0.5 + k * 2.2, ROW.back + 1, pl.bins[1] + 2.3 + k * 2.2, ROW.back + 3.2, k == 2 and "#3d6f9e" or "#3a3a3a") end
		p.rect(pl.bike[1], ROW.back + 0.5, pl.bike[2], ROW.back + 5.5, "#dfe8f2", 'stroke="#2f6db5" stroke-width="1.2" stroke-dasharray="3 2"')
		local bx, bz = (pl.bike[1] + pl.bike[2]) / 2, ROW.back + 3
		p.text(bx, bz, "bike", 7, 'fill="#2f6db5" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(bx), p.Y(bz)) .. ')"')
		local dc = (pl.back[1] + pl.back[2]) / 2
		p.rect(dc - DROP.w / 2, ROW.back - DROP.d, dc + DROP.w / 2, ROW.back, "#e3edf7", 'stroke="#2f6db5" stroke-width="1.5" stroke-dasharray="4 3"')
		p.rect(pl.back[1], ROW.back - 0.6, pl.back[2], ROW.back + 0.6, "#ffffff", 'stroke="#333" stroke-width="1"')
	end
	-- the service lane, the drive, site 34 behind, with the three kerbs Transportation & Logistics moved (red, 1 to 3)
	p.rect(LANE.x0, LANE.z0, DRIVE.x1, LANE.z1, C.asphalt)
	local fx, fz = LANE.x0 + KERBS.flare[1], LANE.z1 + KERBS.flare[2] -- the taper runs from (40, -851) to (24, -847)
	local fzWalk = LANE.z1 + KERBS.flare[2] * (1 - (BLVD.walkE[2] - LANE.x0) / KERBS.flare[1]) -- where it meets the walk
	p.poly({ { BLVD.walkE[2], LANE.z1 }, { fx, LANE.z1 }, { BLVD.walkE[2], fzWalk } }, C.asphalt)
	p.poly({ { DRIVE.x0 - KERBS.corner, LANE.z1 }, { DRIVE.x0, LANE.z1 }, { DRIVE.x0, LANE.z1 + KERBS.corner } }, C.asphalt)
	p.rect(fx, LANE.z1, DRIVE.x0 - KERBS.corner, LANE.kerb, C.concrete)
	for x = 50, 180, 40 do p.arrow(x, (LANE.z0 + LANE.z1) / 2, x + 9, (LANE.z0 + LANE.z1) / 2) end
	p.text(118, (LANE.z0 + LANE.z1) / 2 + 0.2, "service lane: one way, 11 wide", 10, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	p.rect(BLVD.walkE[1], LANE.z0, BLVD.walkE[1] + 2, fz, "#b5b8bd") -- the sloped kerb, 15 wide: the sidewalk runs straight across
	p.rect(DRIVE.x0, DRIVE.z0, DRIVE.x1, R.z1, C.asphalt)
	p.rect(FOOT.x0, LOT.rowA[1], FOOT.x1, R.z1, C.walk)
	p.rect(ROW.x1, ROW.front, DRIVE.x0, LANE.z0 - KERBS.strip, C.grassDark)
	p.rect(ROW.x1, LANE.z0 - KERBS.strip, DRIVE.x0, LANE.z0, C.asphalt)
	local red = "#c0392b"
	p.line({ { fx, LANE.z1 }, { BLVD.walkE[2], fzWalk } }, red, 2)
	p.line({ { DRIVE.x0 - KERBS.corner, LANE.z1 }, { DRIVE.x0, LANE.z1 + KERBS.corner } }, red, 2)
	p.line({ { ROW.x1, LANE.z0 - KERBS.strip }, { DRIVE.x0, LANE.z0 - KERBS.strip } }, red, 2)
	p.text(43, -848.2, "1", 10, 'font-weight="700" fill="' .. red .. '"')
	p.text(191.4, -847.6, "2", 10, 'font-weight="700" fill="' .. red .. '"')
	p.text(198.6, -865.6, "3", 10, 'font-weight="700" fill="' .. red .. '"')
	-- the signs: "Service lane · Deliveries only" south of the mouth, "No entry" at the lane's east end, facing the drive
	p.rect(31.5, -846.3, 36.5, -845.7, "#1e563e")
	p.text(34, -843.9, "lane sign", 7, 'fill="#1e563e"')
	p.circle(193.5, -866, 1.2, "#c4242a", 'stroke="#ffffff" stroke-width="1"')
	p.rect(45, LANE.kerb, 190, R.z1, C.greybox, 'stroke="#999" stroke-dasharray="6 4"')
	p.text(118, (LANE.kerb + R.z1) / 2, "34  Bicycle parts supplier (greybox, kept): could share the lane later", 10, 'fill="#666"')
	p.text((DRIVE.x0 + DRIVE.x1) / 2, -852, "new drive", 9, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	p.arrow(204, -846, 204, -843.5)
	p.text(204, -868, "to Commerce Way", 9, 'fill="#444"')
	-- the units' car park beyond the drive (sheet 50)
	p.rect(LOT.x0, LOT.rowB[1], R.x1, LOT.rowA[2], C.asphalt)
	for x = LOT.x0, R.x1, WORK.w do p.line({ { x, LOT.rowB[1] }, { x, LOT.rowB[2] } }, "#ffffff", 1) end
	p.rect(LOT.x0, LOT.strip[1], R.x1, LOT.strip[2], C.grassDark)
	p.text(221.5, -890, "the units' car park (sheet 50)", 9, 'transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(221.5), p.Y(-890)) .. ')" fill="#444"')
	-- job markers
	p.tag(69, -864.6, "D") p.tag(117, -864.6, "D") p.tag(161.5, -864.6, "D")
	p.tag(87, -864.6, "O") p.tag(139.5, -864.6, "O") p.tag(179.5, -864.6, "O")
	p.tag(96.5, -864.6, "Y")
	p.tag(45, -864.6, "B")
	p.tag(126, -864.6, "L")
	p.tag(60, -907.5, "W") p.tag(100, -907.5, "W") p.tag(140, -907.5, "W") p.tag(176, -907.5, "W")
	p.tag(35, -895, "S") p.tag(150, -907.5, "S")
	p.tag(58, -919, "T") p.tag(98, -919, "T") p.tag(140, -919, "T") p.tag(166, -919, "T")
	p.tag(43.5, -902.6, "I") p.tag(99.5, -902.6, "I") p.tag(140, -902.6, "I") p.tag(185, -902.6, "I")
	p.text(55, -945, "Bridge Square (built)", 13, 'font-weight="700" fill="#5a4a2a"')
	p.compass(p.X(R.x1) - 26, p.Y(R.z0) + 26)
	p.scale(p.X(R.x0) + 14, p.Y(R.z1) - 14, 20)
	sh.unclip()
	-- the legend column
	local lx = p.ox + p.W + 14
	local y = 124
	sh.text(lx, y, "Room for jobs", 14, 'font-weight="700"')
	y = jobLegend(sh, lx, y + 22, {
		{ "D", { "Deliveries in", "a van bay of 22 x 9 (the", "coffee shop and bakery", "share one); 6 x 3 clear", "inside each back door" } },
		{ "O", { "Meals and cakes out", "the back doors, a bike", "stop beside each" } },
		{ "L", { "Linens", "Restaurant Row Round's", "linen, the back doors" } },
		{ "W", { "Windows", "shopfronts, glass to 12,", "from the frontage walk", "(its first 4 kept clear)" } },
		{ "S", { "Sweeping", "frontage walk, corner", "strip (10 wide: the way", "to the back yards)" } },
		{ "T", { "Terraces to wipe", "each place's its own", "job (6 to 8 tables);", "the rows 8.8 apart" } },
		{ "Y", { "Back yards to wash", "plain concrete, clear", "when no van is there" } },
		{ "I", { "Inside", "sweep, wipe the tables;", "in by the front door,", "never behind a counter" } },
		{ "B", { "Bins", "a bin store in each", "yard (no job yet)" } },
	}, 11)
	y += 8
	sh.text(lx, y, "On the square", 14, 'font-weight="700"')
	y = sh.lines(lx, y + 20, {
		"Dashed red: the four", "movable benches go and", "two bins move 8 south,", "into the tree line", "(orange ring). The café", "room (x 95 to 127) joins", "the bakery's and the", "trattoria's terraces.",
	}, 11, 15)
	y += 6
	sh.text(lx, y, "Behind", 14, 'font-weight="700"')
	sh.lines(lx, y + 20, { "Vans come in from the", "boulevard, back into the", "bays and leave by the", "new drive. Red 1 to 3:", "kerbs T&L moved for the", "cargo van. Sidewalks run", "straight across both", "openings." }, 11, 15)

	-- the front, from the square (looking south: east on the left)
	local py = 76 + 40 + (R.z1 - R.z0) * s + 18 + 16
	sh.panel(24, py, 1592, 372, "The front, from Bridge Square (looking south): four places, each its own look, drawn to size")
	local es = 7.2
	local e = Elev(sh, 64, py + 40 + 34 * es, 22, 232, es, true)
	sh.rect(e.X(232), py + 40, e.W, 34 * es, "url(#skyg)")
	-- behind: site 34 (greybox, 30 high) and the units (14), far back
	e.box(45, 190, 0, 30, C.greybox, 'stroke="#aaa" stroke-dasharray="6 4" opacity="0.85"')
	e.text(117.5, 28.6, "34 Bicycle parts supplier (greybox, kept), 43 behind", 10, 'fill="#888"')
	e.box(215, 232, 0, 15, C.greybox, 'stroke="#aaa" stroke-dasharray="6 4" opacity="0.85"')
	e.text(223.5, 16.2, "22, far back", 9, 'fill="#888"')
	-- the coffee shop: red brick, two storeys, a green shopfront, a striped awning
	do
		local x0, x1 = 40, 70
		e.box(x0, x1, 0, 24, C.brick)
		e.box(x0, x1, 0, 24, "url(#brickp)")
		e.box(x0 - 0.4, x1 + 0.4, 22.4, 23.2, C.stone)
		e.box(x0, x1, 23.2, 25, C.brickDark)
		e.box(x0 - 0.4, x1 + 0.4, 25, 25.6, C.stone)
		for _, xc in { 46, 55, 64 } do
			e.box(xc - 2.9, xc + 2.9, 20.9, 21.7, C.stone)
			e.window(xc, 4.4, 14.2, 20.9, { rails = { 17.6 }, bars = 2 })
			e.box(xc - 2.7, xc + 2.7, 13.6, 14.2, C.stone)
		end
		e.box(x0, x1, 12.4, 13.0, C.stone)
		e.box(x0 + 0.3, x1 - 0.3, 0, 12.4, C.green)
		e.box(x0 + 0.6, x1 - 0.6, 10.0, 12.0, "#25392e")
		e.text(55, 11.0, "COFFEE", 13, 'fill="' .. C.gold .. '" font-weight="700" letter-spacing="3" font-family="Georgia, serif"')
		e.window(43.6, 4.6, 0, 8.6, { frame = C.green, rails = { 7.4 } })
		e.window(52.6, 9.2, 2.0, 8.4, { frame = C.green, bars = 3 })
		e.window(63.4, 10.4, 2.0, 8.4, { frame = C.green, bars = 3 })
		e.box(47.4, 69.2, 8.4, 9.0, "#25392e")
		e.awning(47.6, 69.0, 8.3, 9.9, C.green, C.creamLight, 9)
	end
	-- the bakery: cream render under a curved Dutch gable, a powder-blue shopfront
	do
		local x0, x1 = 70, 110
		e.box(x0, x1, 0, 20, C.cream)
		e.poly({ { 78, 20 }, { 80.5, 21.2 }, { 82, 23 }, { 84, 24.2 }, { 84, 26.2 }, { 86.2, 27.2 }, { 88.2, 27.2 }, { 90, 28.8 }, { 91.8, 27.2 }, { 93.8, 27.2 }, { 96, 26.2 }, { 96, 24.2 }, { 98, 23 }, { 99.5, 21.2 }, { 102, 20 } }, C.cream, 'stroke="' .. C.stoneDark .. '" stroke-width="2.5" stroke-linejoin="round"')
		e.circle(90, 24.4, 1.4, C.glass, 'stroke="#ffffff" stroke-width="2"')
		e.box(x0 - 0.3, x1 + 0.3, 19.5, 20.2, "#ffffff")
		for _, xc in { 75, 85, 95, 105 } do
			e.window(xc, 3.6, 13.6, 18.4, { rails = { 16 } })
			e.box(xc - 3.5, xc - 1.9, 13.6, 18.4, C.blue)
			e.box(xc + 1.9, xc + 3.5, 13.6, 18.4, C.blue)
			e.box(xc - 2.1, xc + 2.1, 12.9, 13.6, "#6f5a42")
			for k = -1, 1 do e.circle(xc + k * 1.2, 13.75, 0.45, "#c2414b") end
		end
		e.box(x0, x1, 11.9, 12.4, "#ffffff")
		e.box(x0 + 0.4, x1 - 0.4, 0, 11.9, C.blue)
		e.box(x0 + 0.8, x1 - 0.8, 9.8, 11.6, C.navy)
		e.text(90, 10.7, "BAKERY", 13, 'fill="' .. C.creamLight .. '" font-weight="700" letter-spacing="4" font-family="Georgia, serif"')
		e.window(90, 5, 0, 8.4, { frame = C.navy, rails = { 7.2 } })
		e.window(79, 13, 1.8, 8.4, { frame = "#ffffff", bars = 3 })
		e.window(101, 13, 1.8, 8.4, { frame = "#ffffff", bars = 3 })
		e.awning(72.5, 85.5, 8.6, 9.7, C.blue, "#ffffff", 7)
		e.awning(94.5, 107.5, 8.6, 9.7, C.blue, "#ffffff", 7)
	end
	-- the trattoria: ochre plaster, three arched doors, green shutters, a tile roof on brackets
	do
		local x0, x1 = 110, 150
		e.box(x0, x1, 0, 22, C.ochre)
		e.poly({ { x0 - 1.2, 22 }, { x1 + 1.2, 22 }, { x1 - 3.5, 27.5 }, { x0 + 3.5, 27.5 } }, "url(#tiles)")
		e.box(x0 - 1.2, x1 + 1.2, 21.7, 22.2, C.terracotta)
		for x = x0 + 1, x1 - 1, 3.25 do e.box(x - 0.25, x + 0.25, 21.0, 21.7, "#5a3a2a") end
		for _, xc in { 115, 125, 135, 145 } do
			e.window(xc, 3.3, 13.4, 19, { rails = { 16.6 } })
			for _, sx in { -1, 1 } do
				local a = xc + sx * 2.55
				e.box(a - 0.85, a + 0.85, 13.4, 19, C.shutter)
				for hh = 13.8, 18.6, 0.6 do e.box(a - 0.75, a + 0.75, hh, hh + 0.12, "#2f4a2e") end
			end
			e.line({ { xc - 1.9, 14.6 }, { xc + 1.9, 14.6 } }, "#222", 1.5)
			for k = -2, 2 do e.line({ { xc + k * 0.9, 13.3 }, { xc + k * 0.9, 14.6 } }, "#222", 1) end
		end
		e.box(x0, x1, 0, 0.8, "#b98552")
		for _, xc in { 117, 130, 143 } do
			e.arch(xc, 7.4, 0.8, 8.4, "#e8d2b4")
			e.arch(xc, 6.6, 0.8, 8.4, C.shutter)
			e.arch(xc, 5.8, 0.8, 8.4, C.glassDark)
			e.box(xc - 0.15, xc + 0.15, 0.8, 11.3, C.shutter)
			-- (Gameplay) the door leaves between fixed side lights, a transom, a fixed fanlight above (top 11.3): the fixed panes are washed
			e.box(xc - 2.9, xc + 2.9, 8.15, 8.5, C.shutter)
			for _, sx in { -1.65, 1.65 } do e.box(xc + sx - 0.13, xc + sx + 0.13, 0.8, 8.15, C.shutter) end
		end
		for _, xc in { 123.5, 136.5 } do
			e.box(xc - 0.12, xc + 0.12, 7.6, 8.4, "#222")
			e.poly({ { xc - 0.55, 7.0 }, { xc + 0.55, 7.0 }, { xc + 0.4, 7.9 }, { xc - 0.4, 7.9 } }, "#f3d98a", 'stroke="#222" stroke-width="1"')
		end
		e.text(130, 12.2, "TRATTORIA", 12, 'fill="#5a2a1c" font-weight="700" letter-spacing="3" font-family="Georgia, serif"')
	end
	-- the grill: dark brick, a stone cornice, black steel windows and canopy
	do
		local x0, x1 = 150, 190
		e.box(x0, x1, 0, 26.4, C.charBrick)
		e.box(x0, x1, 0, 26.4, "url(#brickp)")
		e.box(x0 - 0.4, x1 + 0.4, 24.0, 24.9, C.stone)
		e.box(x0 - 0.4, x1 + 0.4, 26.4, 27, C.stone)
		e.box(x0, x1, 0, 0.8, C.granite)
		for _, xc in { 157, 170, 183 } do
			e.arch(xc, 9.4, 13.4, 20.6, "#6a5650")
			e.arch(xc, 8.4, 13.6, 20.6, C.steel)
			e.window(xc, 8.0, 13.8, 21.0, { frame = C.steel, bars = 4, rails = { 16.2, 18.6 }, fw = 0.22 })
		end
		e.window(167, 31, 0.8, 10.4, { frame = C.steel, bars = 10, rails = { 8.2 }, fw = 0.25 })
		e.window(185.2, 4.6, 0, 9.0, { frame = C.steel, rails = { 8.2 } })
		e.box(x0 + 0.5, x1 - 0.5, 10.6, 11.3, C.steel)
		e.text(170, 12.3, "GRILL", 15, 'fill="#ffd99a" font-weight="800" letter-spacing="6"')
	end
	-- the corner strip and the boulevard on the right
	e.lamp(25.3)
	-- in front: the square's lamps (faint, so the names read) and maples (dashed), parasols, people
	sh.add('<g opacity="0.3">')
	for _, l in SQ.LAMPS do if l[2] == -934 then e.lamp(l[1]) end end
	sh.add("</g>")
	for _, t in SQ.TREES do if t[3] == -934 then e.tree(t[2], 8, 22, 6.2, true) end end
	for _, pl in PLACES do
		for _, seg in pl.terr do
			for i, t in tablesOn(seg) do
				if i % 2 == 1 and pl.parasol then e.parasol(t[1], pl.parasol) end
			end
		end
	end
	do -- the grill's terrace frame and its festoon lights
		e.box(151, 151.4, 0, 8.6, C.steel) e.box(180.6, 181, 0, 8.6, C.steel) e.box(151, 181, 8.3, 8.6, C.steel)
		for x = 152, 180, 2 do e.circle(x, 8.0 - 0.25 * math.sin((x - 152) / 4), 0.25, "#ffe29a") end
	end
	e.person(36, "#a65a4a") e.person(58, "#4f6f8f") e.dog(61, "#c49a64", -1) e.person(92, "#7a8a5a") e.person(94, "#c08a5a", true)
	e.person(128, "#6a5a8a") e.person(163, "#3f6f6f") e.person(176, "#8a6a4a")
	sh.rect(e.X(232), e.gy, e.W, 6, C.pavers)
	sh.rect(e.X(30), e.gy, e.X(22) - e.X(30), 6, C.walk)
	e.ticks(e.X(232) - 6, { { 0, "0" }, { 10, "10" }, { 20, "20" }, { 24, "24" }, { 28, "28" } })
	local ly = e.gy + 22
	e.label(40, 70, { "Coffee shop · 30 wide", "red brick, 24 high, a green front" }, ly)
	e.label(70, 110, { "Bakery · 40 wide", "cream, a Dutch gable to 28" }, ly)
	e.label(110, 150, { "Trattoria · 40 wide", "ochre, a tile roof to 27" }, ly)
	e.label(150, 190, { "Grill · 40 wide", "dark brick, steel, 27 high" }, ly)
	sh.text(e.X(22) - 4, e.gy + 22, "the boulevard", 10, 'text-anchor="end" fill="#666"')
	sh.text(e.X(232) + 2, py + 58, "In front, faint: the square's maples (dashed, their crowns start 8 up) and its lamps. The names on the fronts wait for Julie.", 10.5, 'fill="#666"')

	-- the four places
	local cy = py + 372 + 16
	sh.panel(24, cy, 1592, 300, nil)
	local cols = {
		{ "# The coffee shop · 30 × 33", "Names: Bridge Square Coffee, or Fountain Coffee House", "Ms. Sterling, kept for it (her role is Julie's to give)", "Red brick, two storeys, a deep green shopfront with",
			"gold letters, a green-and-cream striped awning; its", "door on the corner, windows on the boulevard side", "", "# Inside", "Seats by the windows and two soft chairs; the counter:",
			"coffee machine, cake case, till; a small kitchen, the", "store and a washroom", "", "# Terrace", string.format("%d tables under green parasols", PLACES[1].tables) },
		{ "# The bakery · 40 × 33", "Names: Morning Loaf Bakery, or Bridge Square Bakery", "", "Cream render under a curved Dutch gable, a powder-",
			"blue shopfront, blue-and-white scalloped awnings,", "window boxes", "", "# Inside", "The shop: bread racks, the cake case, the till; behind",
			"glass the bakehouse (oven, mixer, proofer, bench),", "the store, a cold room, cake dispatch at the back.", "The Cake job's cakes come from here once it's built", "# Terrace", string.format("%d tables under blue parasols", PLACES[2].tables) },
		{ "# The trattoria · 40 × 33", "Names: Trattoria Fontana, or Piazza Kitchen", "", "Warm ochre plaster, three tall arched doors (fixed",
			"side lights and fanlights), green shutters, a terracotta", "tile roof on brackets, lanterns", "", "# Inside", "The dining room (about 32 seats) round a wood-fired",
			"pizza oven at the pass; the kitchen, cold room,", "store and two washrooms behind", "", "# Terrace", string.format("%d tables under cream parasols", PLACES[3].tables) },
		{ "# The grill · 40 × 33", "Names: Westbridge Grill, or The Square Grill", "", "Dark brick with a stone cornice, black steel windows",
			"and canopy, its name in warm letters on the canopy", "(lit by its material: no light)", "", "# Inside", "A bar along one wall, booths along the other, tables",
			"between; the open grill at the back; the kitchen,", "cold room and washrooms", "", "# Terrace", string.format("%d tables under a steel frame with festoon lights", PLACES[4].tables) },
	}
	for i, col in cols do sh.lines(24 + 16 + (i - 1) * 396, cy + 28, col, 11.5, 17.5) end
	-- what it takes, and what's Julie's
	local dy = cy + 300 + 16
	sh.panel(24, dy, 1592, 196, nil)
	sh.lines(40, dy + 28, {
		"# Built as Westbridge builds",
		"• Each place under 2,000 parts and 16 lights, none casting shadows; the upper floors closed (blinds and a lamp, as Town Hall's).",
		"• Signs, the awnings' stripes and the festoon lights glow by their material; no Metal on anything seen (it reads brass on phones).",
		"• The greybox's row and its twelve terrace tables are set aside, not deleted. Nothing on the square moves without Julie's yes.",
		"• From the library: the café sets, Copper Spoon's kitchen and cakes, the place settings, Maple Market's bread racks, the Travel Center's",
		"  brewer, coolers and till, the bins. New: a coffee machine, a pastry case, parasols, bar stools, booths, a pizza oven (the list: the proposal, section 5).",
		"• Each place its own model, its fixed panes named Glass (washed where their tops are 12 or lower); awnings 6 deep at most; swept floors",
		"  no darker than RGB 145; a WorkEntrance at each front door, and inside the way to the work never goes behind the counter.",
	}, 12, 19)
	sh.lines(830, dy + 28, {
		"~ For Julie",
		"1. The order along the row: coffee shop on the boulevard corner, then the bakery,",
		"   the trattoria and the grill by the event space (the morning places where people",
		"   arrive, the evening ones by the events).",
		"2. The terraces on the square's south walk, and the benches and bins that give way.",
		"3. A name for each place (two each, checked against real companies).",
		"4. The service lane behind, in from the boulevard and out by a new drive.",
	}, 12, 19)
	sh.finish("docs/world/westbridge/48-restaurant-row.svg", dy + 196 + 24, "48 · Restaurant Row (site 17): the plan and the front (approved)",
		"A coffee shop, a bakery and two restaurants facing Bridge Square, each with its terrace on the square and its own door at the back. Approved as drawn (Julie, 2026-12-31), with Transportation & Logistics' three kerbs.")
end

----------------------------------------------------------------------------------------------------
-- 49: the bank branch and the pet daycare
----------------------------------------------------------------------------------------------------
do
	local sh = Sheet(1640)
	local R = { x0 = -212, x1 = -14, z0 = -796, z1 = -642 }
	local s = 6
	local panelH = 40 + (R.z1 - R.z0) * s + 18
	sh.panel(24, 76, 1592, panelH, "From above: the bank on the boulevard corner, the shared car park, the daycare and its yard toward the Commons")
	local p = Plan(sh, 38, 116, R, s)
	sh.clip(p.ox, p.oy, p.W, p.H)
	p.rect(R.x0, R.z0, R.x1, R.z1, C.grass)
	-- Commerce Way and the boulevard (built)
	p.rect(R.x0, COMMERCE.road[1], R.x1, COMMERCE.road[2], C.asphalt)
	p.rect(R.x0, COMMERCE.road[1], R.x1, COMMERCE.road[1] + BLVD.bike, C.bike, 'opacity="0.75"')
	p.rect(R.x0, COMMERCE.road[2] - BLVD.bike, R.x1, COMMERCE.road[2], C.bike, 'opacity="0.75"')
	for x = R.x0, R.x1, 14 do p.rect(x, -770.2, x + 7, -769.8, "#e8c547") end
	p.rect(R.x0, COMMERCE.north[1], R.x1, COMMERCE.north[2], C.walk)
	p.rect(R.x0, COMMERCE.south[1], R.x1, COMMERCE.south[2], C.walk)
	p.text(-178, -770, "Commerce Way", 12, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke" font-weight="700"')
	p.rect(BLVD.west[1], R.z0, R.x1, R.z1, C.asphalt)
	p.rect(BLVD.west[1], COMMERCE.south[2], BLVD.west[1] + BLVD.bike, R.z1, C.bike, 'opacity="0.75"')
	p.rect(BLVD.walkW[1], COMMERCE.south[2], BLVD.walkW[2], R.z1, C.walk)
	p.rect(BLVD.walkW[1], R.z0, BLVD.walkW[2], COMMERCE.north[2], C.walk)
	for z = COMMERCE.road[1] + 1, COMMERCE.road[2] - 2, 2 do p.rect(BLVD.walkW[1], z, BLVD.walkW[2], z + 1, "#f2f2f2") end
	p.text(-19, -700, "Westbridge Boulevard", 11, 'transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(-19), p.Y(-700)) .. ')" fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	-- north of Commerce Way: the infill (site 35, greybox)
	p.rect(-190, R.z0, -45, COMMERCE.north[1] - 1, C.greybox, 'stroke="#999" stroke-dasharray="6 4"')
	p.text(-118, -793.6, "35 Printing company (greybox, kept)", 9, 'fill="#666"')
	-- west: Commerce Park's east lot
	p.rect(R.x0, COMMERCE.south[2], -205, R.z1, C.asphalt)
	p.text(-208.5, -700, "Commerce Park's east lot", 9, 'transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(-208.5), p.Y(-700)) .. ')" fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	-- the Commons: the Loop, the lake path and the lake
	local pts = { { LOOP.xEnd, LOOP.z } }
	table.insert(pts, { LOOP.cornerX, LOOP.z })
	for k = 1, 8 do
		local a = math.rad(270 - k * 90 / 8)
		table.insert(pts, { LOOP.cornerX + LOOP.r * math.cos(a), LOOP.z + LOOP.r + LOOP.r * math.sin(a) })
	end
	table.insert(pts, { -190, R.z1 })
	p.rect(LAKE.x0 - 5.5, LAKE.z0 - 5.5, LAKE.x1 + 5.5, R.z1, C.walk, 'rx="' .. (LAKE.r + 5) * s .. '"')
	p.rect(LAKE.x0, LAKE.z0, LAKE.x1, R.z1 + 20, C.water, 'rx="' .. LAKE.r * s .. '"')
	p.line(pts, C.loop, LOOP.w * s)
	p.text(-100, LOOP.z, "the Commons Loop (cycling and running)", 10, 'fill="#ffffff" stroke="#9c5b45" stroke-width="3" paint-order="stroke"')
	p.text(-110, -648, "Commons Lake", 12, 'fill="#ffffff" stroke="#3f74a8" stroke-width="3" paint-order="stroke" font-weight="700"')
	p.tree(-42, -663, 4.5)
	-- the boulevard's street trees (as built, about every 30)
	for _, z in { -735, -705, -675 } do p.tree(-37, z, 5) end
	-- the front strip: beds and paving, the moved lamps
	p.rect(S18.x0, FRONT18[1], S18.x1, FRONT18[2], "#6f9a4f")
	p.rect(CARE.x0, FRONT18[1], PARK18.x0, FRONT18[2], "url(#pavers)") -- (Gameplay) paved before the daycare's long windows: they're washed from 2.5 to 5 out
	p.rect(BANK.x0, FRONT18[1], BANK.x1, FRONT18[2], "url(#pavers)")
	p.rect(S18.x1, FRONT18[1], BLVD.walkW[1], -728, "url(#pavers)") -- the corner
	for _, l in LAMPS18 do p.lamp(l[1], l[2]) end
	-- the bank
	p.rooms(BANK.rooms, { BANK.x0, BANK.z0, BANK.x1, BANK.z1 }, "#efe9dc")
	p.rect(BANK.porch[1], BANK.z0 - 3, BANK.porch[2], BANK.z0, C.stone, 'stroke="#8a7f68" stroke-width="1"')
	for _, x in { BANK.porch[1] + 1.4, BANK.porch[2] - 1.4 } do p.circle(x, BANK.z0 - 1.6, 0.8, "#ffffff", 'stroke="#555" stroke-width="1"') end
	p.rect(BANK.x1 - 0.6, -740, BANK.x1 + 0.6, -737, "#3b3c42")
	p.text(-40.5, -738.5, "cash", 8, 'fill="#333"')
	p.rect(BANK.x0, BANK.z1, BANK.x1, S18.z1, "#7fa35d")
	-- the car park
	p.rect(PARK18.x0, PARK18.z0, PARK18.x1, PARK18.z1, C.asphalt)
	-- the drive: Commerce Way's sidewalk runs straight across it in its own material, its kerb sloped, 4 wider each side
	p.rect(PARK18.aisle[1], COMMERCE.south[2], PARK18.aisle[2], PARK18.z0, C.asphalt)
	local m = PARK18.mouth
	p.rect(PARK18.aisle[1] - m, COMMERCE.south[1], PARK18.aisle[2] + m, COMMERCE.south[1] + 2, "#b5b8bd")
	p.poly({ { PARK18.aisle[1] - m, COMMERCE.south[1] }, { PARK18.aisle[1], COMMERCE.south[1] }, { PARK18.aisle[1], COMMERCE.south[1] + m } }, "#b5b8bd")
	p.poly({ { PARK18.aisle[2] + m, COMMERCE.south[1] }, { PARK18.aisle[2], COMMERCE.south[1] }, { PARK18.aisle[2], COMMERCE.south[1] + m } }, "#b5b8bd")
	p.rect(CARE.x1, PARK18.z0, PARK18.x0, CARE.z1, C.walk) -- the daycare's walk, along its east wall
	p.rect(BAY18.x1, PARK18.stallEnd, PARK18.x1, PARK18.z1, "url(#hatchw)", 'opacity="0.35"')
	p.text((BAY18.x1 + PARK18.x1) / 2, (PARK18.stallEnd + PARK18.z1) / 2, "the end: to the courier door", 8, 'fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke"')
	p.rect(BANK.x0 - 0.6, BANK_COURIER[1], BANK.x0 + 0.6, BANK_COURIER[2], "#ffffff", 'stroke="#333" stroke-width="1"') -- the bank's courier door
	p.text(BANK.x0 - 6.5, (BANK_COURIER[1] + BANK_COURIER[2]) / 2, "courier door", 7.5, 'fill="#333"')
	-- (Gameplay) the delivery bay, 11 x 22, beside the drive: the daycare's food and bedding, the bank's courier
	p.rect(BAY18.x0, BAY18.z0, BAY18.x1, BAY18.z1, "url(#hatch)", 'opacity="0.85"')
	p.rect(BAY18.x0, BAY18.z0, BAY18.x1, BAY18.z1, "none", 'stroke="#ffffff" stroke-width="1.5"')
	do
		local bx, bz = (BAY18.x0 + BAY18.x1) / 2, (BAY18.z0 + BAY18.z1) / 2
		p.text(bx, bz, "delivery bay 11 × 22", 8, 'fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(bx), p.Y(bz)) .. ')"')
	end
	-- from the bay to the daycare's staff door, about 10
	p.line({ { BAY18.x0, BAY18.z0 + 1 }, { CARE.x1 + 1.5, BAY18.z0 + 1 }, { CARE.x1 + 1.5, (CARE_STAFF[1] + CARE_STAFF[2]) / 2 } }, "#2f6db5", 1.5, 'stroke-dasharray="4 3"')
	-- the drop-off space along the daycare's walk, and the east row's four stalls (the first accessible)
	p.rect(DROP18.x0, DROP18.z0, DROP18.x1, DROP18.z1, "none", 'stroke="#ffffff" stroke-width="1.2"')
	do
		local dx, dz = (DROP18.x0 + DROP18.x1) / 2, (DROP18.z0 + DROP18.z1) / 2
		p.text(dx, dz, "drop-off", 8, 'fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(dx), p.Y(dz)) .. ')"')
	end
	for k = 0, 3 do
		local xa, xb, za = PARK18.aisle[2], PARK18.x1 - 1, PARK18.z0 + k * 9
		p.rect(xa, za, xb, za + 9, "none", 'stroke="#ffffff" stroke-width="1.2"')
		if k == 0 then p.rect(xa + 1, za + 1, xb - 1, za + 8, C.accessible, 'opacity="0.8"') end
	end
	p.arrow(-121, -752, -121, -744) p.arrow(-113, -744, -113, -752)
	-- the daycare and its yard
	p.rooms(CARE.rooms, { CARE.x0, CARE.z0, CARE.x1, CARE.z1 }, "#f4f2ec")
	p.rect(CARE.door - 2.5, CARE.z0 - 0.6, CARE.door + 2.5, CARE.z0 + 0.6, "#ffffff", 'stroke="#333" stroke-width="1"')
	p.rect(CARE.x1 - 0.6, CARE_STAFF[1], CARE.x1 + 0.6, CARE_STAFF[2], "#ffffff", 'stroke="#333" stroke-width="1"') -- its staff door, to the bay
	p.rect(YARD.x0, YARD.z0, YARD.x1, YARD.z1, "url(#turf)")
	p.rect(YARD.x0, YARD.z0, YARD.x1, YARD.z1, "none", 'stroke="#1f1f1f" stroke-width="3"')
	p.rect(YARD.gateIn - 3, YARD.z0 - 0.2, YARD.gateIn + 3, YARD.z0 + 3, "#d9d2bf", 'stroke="#1f1f1f" stroke-width="1.5"')
	p.text(YARD.gateIn, YARD.z0 + 1.5, "two gates", 7.5, 'fill="#333" stroke="none"')
	-- agility pieces, splash pool, shade sail, bench
	p.line({ { -183, -706 }, { -180, -710 }, { -176, -711 }, { -172, -709 } }, "#c0392b", 1.5 * s, 'stroke-linecap="round" opacity="0.9"')
	p.rect(-166, -712, -157, -709.5, "#d9a441", 'stroke="#7a5a1a" stroke-width="1"')
	for _, x in { -152, -148, -144 } do p.rect(x - 1.6, -712.5, x + 1.6, -712, "#2f6db5") end
	p.rect(POOLPAD[1], POOLPAD[2], POOLPAD[3], POOLPAD[4], "url(#pavers)", 'stroke="#8a7f68" stroke-width="1"') -- (Gameplay) paving for the yard's washer
	p.circle(-176, -701, 2.6, "#7fc4e6", 'stroke="#3f7fa6" stroke-width="1.5"')
	for _, b in BOWLS do
		p.rect(b[1] - 1.2, b[2] + 0.6, b[1] + 1.2, b[2] + 3.6, "none", 'stroke="#2f6db5" stroke-width="1" stroke-dasharray="3 2"')
		p.circle(b[1], b[2], 0.6, "#c0c6cc", 'stroke="#555" stroke-width="1"')
	end
	p.text(-171.6, -716.6, "bowls", 7, 'fill="#2f6db5"')
	p.poly({ { -165, -704 }, { -150, -699 }, { -156, -708 } }, "#ffffff", 'fill-opacity="0.55" stroke="#999" stroke-width="1"')
	p.rect(-186.5, -716, -185.5, -712, "#7a5a3a")
	p.text(-158.5, -697.5, "agility · splash pool · shade sail", 7.5, 'fill="#333"')
	-- the walk-out gate and option A's path to the Loop
	p.rect(YARD.gateOut[1] - 3, YARD.z1 - 0.6, YARD.gateOut[1] + 3, YARD.z1 + 0.6, "#d9d2bf", 'stroke="#1f1f1f" stroke-width="1.5"')
	p.rect(DOGPATH.x0, DOGPATH.z0 + 0.6, DOGPATH.x1, DOGPATH.z1 + 3, "#d8cdb4", 'stroke="#8a3a2a" stroke-width="1.5" stroke-dasharray="4 3"')
	p.text(-122, -684, "option A: a path 6 wide, 23 long, to the Loop", 9, 'fill="#8a3a2a"')
	for k, w in { DOGWAIT.A, DOGWAIT.B } do
		p.rect(w[1], w[2], w[3], w[4], "none", 'stroke="' .. C.job .. '" stroke-width="1.8" stroke-dasharray="4 3"')
		p.text((w[1] + w[3]) / 2, (w[2] + w[4]) / 2, k == 1 and "dogs wait (A)" or "dogs wait (B)", 7, 'fill="' .. C.job .. '"')
	end
	-- job markers
	p.tag(-70, -745, "W") p.tag(-172, -745, "W")
	p.tag(-40, -745, "S") p.tag(-160, -706, "S")
	p.tag(-134.5, -721.5, "D")
	p.tag(-136.5, -690, "DG", C.job) p.tag(-186, -699, "DG", C.job)
	p.tag(-98, -699, "B")
	p.tag(-60, -728, "I")
	p.text(-162, -735, "Pet daycare", 12, 'font-weight="700"')
	p.text(-79, -725, "Bank branch", 12, 'font-weight="700"')
	p.compass(p.X(R.x1) - 26, p.Y(R.z0) + 26)
	p.scale(p.X(R.x0) + 14, p.Y(R.z1) - 14, 20)
	sh.unclip()
	local lx = p.ox + p.W + 18
	local y = 126
	sh.text(lx, y, "Room for jobs", 14, 'font-weight="700"')
	y = jobLegend(sh, lx, y + 22, {
		{ "W", { "Windows", "the bank's lower panes, to 11.6 under a bronze bar", "(the arches above are their own pieces and stay", "clean); the daycare's long windows, washed from", "the paved front" } },
		{ "S", { "Sweeping", "the bank's forecourt and corner; the front strip;", "leaves in the yard" } },
		{ "I", { "Inside", "sweeping the banking hall (its queue posts", "walk-through)" } },
		{ "D", { "Deliveries", "one bay of 11 × 22 at the car park's end, backed into", "from Commerce Way: the daycare's food and bedding to", "its staff door, about 10 away; the bank's courier to", "its side door, across the end" } },
		{ "DG", { "Dogs", "walk two dogs to the Commons and back; they wait", "on a clear 6 × 6 (A: by the walk-out gate; B: beside", "the front door); fill the bowls (3 clear before each);", "hose the paved pad round the splash pool" } },
		{ "B", { "Bins", "a bin store at the car park's end (no job yet)" } },
	}, 11.5)
	y += 10
	sh.text(lx, y, "The dogs' way in and out", 14, 'font-weight="700"')
	y = sh.lines(lx, y + 20, {
		"Dogs come and go through the reception:",
		"owners park in the drop-off space by the",
		"door. Inside, two gates in a row lead",
		"to the yard, so no dog slips out (collected",
		"in the yard, no job uses them).",
		"~ Julie's choice: the walk to the Commons",
		"A (recommended): a walk-out gate at the",
		"yard's south-east corner and a path, both",
		"6 wide, 23 across the grass to the Commons",
		"Loop, then the lake path. New on the",
		"Commons, so it needs her yes.",
		"B: out of the front door, along Commerce",
		"Way's and the boulevard's sidewalks to",
		"the Loop (about 200): nothing new.",
	}, 11.5, 16)
	y += 8
	sh.text(lx, y, "What moves", 14, 'font-weight="700"')
	sh.lines(lx, y + 20, {
		"Commerce Way's two south-walk lamps",
		"(x -132 and -52) step into the strip",
		"behind them, as agreed on 2026-12-24 (the",
		"bank's one 2 west, before a pier, not a",
		"window).",
		"The south sidewalk runs straight across",
		"the car park's drive, its kerb sloped. The",
		"greybox block is set aside, not deleted.",
	}, 11.5, 16)

	-- the front on Commerce Way (looking south: the bank on the left)
	local py = 76 + panelH + 16
	sh.panel(24, py, 1592, 380, "The front on Commerce Way (looking south), drawn to size")
	local es = 7.8
	local e = Elev(sh, 64, py + 40 + 33 * es, -200, -20, es, true)
	sh.rect(e.X(-20), py + 40, e.W, 33 * es, "url(#skyg)")
	-- behind: the Commons' trees beyond the yard
	for _, x in { -182, -166, -150 } do e.tree(x, 6, 19, 5, false) end
	-- the bank: limestone over granite, four arched windows, a columned porch with a clock
	do
		local x0, x1 = BANK.x0, BANK.x1
		e.box(x0, x1, 0, 27.2, C.stone)
		e.box(x0, x1, 0, 3.2, C.granite)
		e.box(x0, x1, 23.8, 25.8, "#cfc6b2")
		e.text(-69.5, 24.8, "BANK", 14, 'fill="#6a5c44" font-weight="700" letter-spacing="8" font-family="Georgia, serif"')
		e.box(x0 - 0.6, x1 + 0.6, 25.8, 27.2, C.stoneDark)
		e.box(x0, x1, 27.2, 29.4, C.stone)
		for x = x0 + 1, x1 - 1, 1.6 do e.box(x - 0.35, x + 0.35, 27.5, 29.0, "#c4b99f") end
		e.box(x0 - 0.3, x1 + 0.3, 29.0, 30.0, C.stoneDark)
		for _, xc in BANK.windows do
			e.box(xc - 3.4, xc + 3.4, 3.2, 3.9, C.stoneDark)
			e.arch(xc, 6.2, 4.2, 15.5, "#c4b99f")
			e.arch(xc, 5, 4.6, 15.5, C.bronze)
			e.arch(xc, 4.4, 4.9, 15.5, C.glassDark)
			e.box(xc - 0.12, xc + 0.12, 4.9, 18, C.bronze)
			e.box(xc - 2.2, xc + 2.2, 11.45, 11.85, C.bronze) -- (Gameplay) the bar at 11.6: the panes below are washed, the arch above is its own piece
		end
		for _, x in { -84.75, -54.25 } do e.box(x - 0.6, x + 0.6, 3.2, 23.8, "#ddd6c6") end
		-- the porch
		local a, b = BANK.porch[1], BANK.porch[2]
		e.box(a - 0.5, b + 0.5, 0, 1.6, C.stoneDark)
		e.box(a + 1.8, b - 1.8, 1.6, 12.2, C.bronze)
		e.box(a + 2.1, b - 2.1, 1.6, 11.9, "#6a5640")
		e.box((a + b) / 2 - 0.1, (a + b) / 2 + 0.1, 1.6, 11.9, "#3a2e22")
		e.arch((a + b) / 2, b - a - 4, 12.2, 13.2, C.glassDark)
		for _, x in { a + 0.9, b - 0.9 } do
			e.box(x - 0.75, x + 0.75, 1.6, 17.6, "#e6dfcf")
			e.box(x - 1.0, x + 1.0, 17.4, 18.2, C.stoneDark)
		end
		e.box(a - 0.5, b + 0.5, 18.2, 19.6, C.stone, 'stroke="#a89c82" stroke-width="1"')
		e.poly({ { a - 0.8, 19.6 }, { b + 0.8, 19.6 }, { (a + b) / 2, 23.6 } }, C.stone, 'stroke="#a89c82" stroke-width="1.5"')
		e.circle((a + b) / 2, 21.0, 1.05, "#f7f2e4", 'stroke="#3a2e22" stroke-width="1.5"')
		e.line({ { (a + b) / 2, 21.0 }, { (a + b) / 2, 21.7 } }, "#3a2e22", 1.2)
		e.line({ { (a + b) / 2, 21.0 }, { (a + b) / 2 + 0.5, 21.0 } }, "#3a2e22", 1.2)
	end
	-- the car park's entrance, its cars, the moved lamps
	e.box(PARK18.x0, PARK18.aisle[1], 0, 1.6, "#5d7f45", 'rx="3"')
	e.box(PARK18.aisle[2], PARK18.x1, 0, 1.6, "#5d7f45", 'rx="3"')
	-- the drop-off car stands along the drive (seen end on); the east row's cars nose in (seen side on)
	e.box(DROP18.x0 + 0.3, DROP18.x1 - 0.3, 0.7, 3.6, "#8a2f2f", 'rx="2"')
	e.poly({ { DROP18.x0 + 1.0, 3.6 }, { DROP18.x1 - 1.0, 3.6 }, { DROP18.x1 - 1.8, 5.4 }, { DROP18.x0 + 1.8, 5.4 } }, "#8a2f2f")
	e.poly({ { DROP18.x0 + 1.3, 3.7 }, { DROP18.x1 - 1.3, 3.7 }, { DROP18.x1 - 2.0, 5.15 }, { DROP18.x0 + 2.0, 5.15 } }, "#b9cbd6")
	e.box(DROP18.x0 + 0.5, DROP18.x0 + 1.7, 0, 0.9, "#222") e.box(DROP18.x1 - 1.7, DROP18.x1 - 0.5, 0, 0.9, "#222")
	e.car(-102, "#2f3f5a", 14)
	-- the car park's sign, in the bed on the bank's side, 2.8 from the drive
	e.box(-104.6, -104.2, 0, 7.2, "#2b2b2e")
	e.box(-106.2, -102.6, 6.2, 8.4, C.accessible)
	e.text(-104.4, 7.3, "P", 11, 'fill="#ffffff" font-weight="700"')
	-- the daycare: white brick, low steel windows, a sage awning, a timber sign, a gabled porch
	do
		local x0, x1 = CARE.x0, CARE.x1
		e.box(x0, x1, 0, 15.2, C.whiteBrick)
		e.box(x0, x1, 0, 15.2, "url(#brickp)")
		e.box(x0 - 0.3, x1 + 0.3, 15.2, 15.8, "#b9b6ae")
		e.window(-172.5, 25, 1.0, 9.0, { frame = C.steel, bars = 5, rails = { 7.4 }, fw = 0.25 })
		e.awning(-185.2, -159.8, 9.3, 10.8, C.sage, "#eef0e6", 11)
		e.box(-182, -163, 11.6, 14.0, "#b07a4a", 'rx="2"')
		e.text(-172.5, 12.8, "DOG DAYCARE", 12, 'fill="#3a2a1a" font-weight="700" letter-spacing="2"')
		-- the porch gable
		local a, b = CARE.gable[1], CARE.gable[2]
		e.box(a, b, 0, 15.2, "#f4f3ef")
		e.poly({ { a - 0.8, 15.2 }, { b + 0.8, 15.2 }, { (a + b) / 2, 21.4 } }, "#f4f3ef", 'stroke="#55524b" stroke-width="2"')
		e.circle((a + b) / 2, 17.6, 1.5, C.sage, 'stroke="#ffffff" stroke-width="2"')
		e.circle(CARE.door + 0.0, 17.75, 0.45, "#ffffff") e.circle(CARE.door - 0.55, 17.25, 0.28, "#ffffff") e.circle(CARE.door + 0.55, 17.25, 0.28, "#ffffff")
		e.window(CARE.door, 5.2, 0, 8.4, { frame = C.sage, rails = { 7.2 } })
		e.box(a + 0.5, b - 0.5, 8.8, 9.6, C.steel)
		e.window(-157.5, 4.0, 1.0, 9.0, { frame = C.steel, rails = { 7.4 } })
		-- the yard's fence beside it
		for x = -190, -186.4, 0.6 do e.box(x - 0.06, x + 0.06, 0, 5, "#1f1f1f") end
		e.box(-190, -186.2, 4.7, 5, "#1f1f1f") e.box(-190, -186.2, 0.4, 0.6, "#1f1f1f")
	end
	for _, l in LAMPS18 do e.lamp(l[1]) end
	for _, z in { -36.5 } do e.tree(z, 7, 22, 6.5, false) end
	e.lamp(-25.3)
	e.person(-66, "#3f5f7f") e.person(-40, "#8a5a3a") e.person(-148, "#6a8a5a") e.dog(-145.6, "#c49a64", 1) e.dog(-151.4, "#3a3a3a", -1)
	e.person(-176, "#a05a6a") e.dog(-173.4, "#e0d6c2", 1)
	sh.rect(e.X(-20), e.gy, e.W, 6, C.walk)
	e.ticks(e.X(-20) - 6, { { 0, "0" }, { 10, "10" }, { 16, "16" }, { 22, "22" }, { 30, "30" } })
	local ly = e.gy + 22
	e.label(BANK.x0, BANK.x1, { "Bank branch · 49 × 40, 30 high", "limestone, granite base, bronze doors" }, ly)
	e.label(PARK18.x0, PARK18.x1, { "Car park · 5 spaces", "and a delivery bay" }, ly)
	e.label(CARE.x0, CARE.x1, { "Pet daycare · 46 × 24, 16 high", "white brick, the yard behind" }, ly)
	sh.text(e.X(-20) + 2, py + 58, "The boulevard and its trees on the left; the Commons' trees behind the daycare. The names on the fronts wait for Julie.", 10.5, 'fill="#666"')

	local cy = py + 380 + 16
	sh.panel(24, cy, 1592, 290, nil)
	sh.lines(40, cy + 28, {
		"# The bank branch · 49 × 40, 30 high",
		"Names: First Westbridge Bank, or Maplewood Savings Bank",
		"Limestone over a charcoal granite base, four tall arched",
		"windows, a columned porch with a clock in its pediment,",
		"bronze doors, the name cut in the frieze (Merriweather,",
		"as Town Hall's); a cash machine on the boulevard corner",
		"# Inside",
		"The banking hall: three teller windows behind glass, two",
		"advisers' glass offices, a waiting bench; the strongroom",
		"door (closed, to look at), back office, staff room, WC.",
		"Money stays in the phone's Wallet: this is the place you",
		"can walk into.",
	}, 11.5, 17.5)
	sh.lines(570, cy + 28, {
		"# The pet daycare · 46 × 24, 16 high, the yard 50 × 22",
		"Names: Commons Dog Daycare, or Lakeside Dog Daycare",
		"White painted brick, black steel windows low enough to",
		"see the dogs play inside, a sage awning, a timber sign,",
		"a gabled porch with a paw over the door",
		"# Inside",
		"Reception with a shelf of treats and leads; the big play",
		"room on the street; a room for small dogs; the nap room",
		"with low kennels; grooming and a bath; the staff room.",
		"# The yard",
		"Fenced 5 high, two gates in a row from the building;",
		"artificial grass, a tunnel, a ramp, jumps, a splash pool",
		"on a paved pad, a shade sail, water bowls, a tap and a",
		"dog-waste bin",
	}, 11.5, 17.5)
	sh.lines(1100, cy + 28, {
		"# The car park, shared",
		"5 spaces (1 drop-off by the daycare, 1 accessible by",
		"the bank) and a delivery bay of 11 × 22 at the end, which",
		"a van or a pickup backs into from Commerce Way; one",
		"two-way drive of 16 (Julie: \"Yes, five spaces\").",
		"~ Asked of Julie, all answered (APPROVALS_2026-12-31)",
		"1. The bank on the corner, the daycare to the west",
		"   with its yard toward the Commons.",
		"2. The dogs' walk: A, the gate and path to the Loop",
		"   (recommended), or B, the sidewalks.",
		"3. A name each for the bank and the daycare.",
		"4. The two lamps stepping back, as agreed.",
	}, 11.5, 17.5)
	sh.finish("docs/world/westbridge/49-bank-and-pet-daycare.svg", cy + 290 + 24, "49 · The bank branch and the pet daycare (site 18): the plan and the front (approved)",
		"On Commerce Way between the boulevard and Commerce Park, the Commons behind. The daycare takes the pet shop's place. Approved as drawn (Julie, 2026-12-31), with five spaces and a drive of 16.")
end

----------------------------------------------------------------------------------------------------
-- 50: the small business premises
----------------------------------------------------------------------------------------------------
do
	local sh = Sheet(1640)
	local R = { x0 = 182, x1 = 432, z0 = -912, z1 = -744 }
	local s = 5.6
	local panelH = 40 + (R.z1 - R.z0) * s + 18
	sh.panel(24, 76, 1592, panelH, "From above: six units on Commerce Way, the car park with its loading bays and work-vehicle stalls behind, the new drive at the west end")
	local p = Plan(sh, 38, 116, R, s)
	sh.clip(p.ox, p.oy, p.W, p.H)
	p.rect(R.x0, R.z0, R.x1, R.z1, C.grass)
	-- Commerce Way (built) and Motor Row's service yard beyond it
	p.rect(R.x0, COMMERCE.road[1], R.x1, COMMERCE.road[2], C.asphalt)
	p.rect(R.x0, COMMERCE.road[1], R.x1, COMMERCE.road[1] + BLVD.bike, C.bike, 'opacity="0.75"')
	p.rect(R.x0, COMMERCE.road[2] - BLVD.bike, R.x1, COMMERCE.road[2], C.bike, 'opacity="0.75"')
	for x = R.x0, R.x1, 14 do p.rect(x, -770.2, x + 7, -769.8, "#e8c547") end
	p.rect(R.x0, COMMERCE.north[1], R.x1, COMMERCE.north[2], C.walk)
	p.rect(R.x0, COMMERCE.south[1], R.x1, COMMERCE.south[2], C.walk)
	p.rect(215, -748, 390, R.z1, C.concrete)
	p.text(300, -746, "13 Auto service's yard (Motor Row)", 9, 'fill="#555"')
	p.text(300, -770, "Commerce Way", 12, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke" font-weight="700"')
	-- west: Restaurant Row's grill and its yard, site 34, the lane, the new drive
	p.rect(R.x0, ROW.front, ROW.x1, ROW.back, "#d9cfcb", 'stroke="#333" stroke-width="2"')
	p.text(186, -888, "the grill", 9, 'fill="#444"')
	p.rect(R.x0, ROW.back, ROW.x1, ROW.yard, C.concrete)
	p.rect(R.x0, SQ.z1, ROW.x1, ROW.front, "url(#pavers)")
	p.rect(R.x0, LANE.z0, DRIVE.x0, LANE.z1, C.asphalt)
	p.rect(R.x0, LANE.kerb, 190, COMMERCE.north[1] - 1, C.greybox, 'stroke="#999" stroke-dasharray="6 4"')
	p.text(186, -822, "34", 9, 'fill="#666"')
	p.rect(ROW.x1, LANE.kerb, DRIVE.x0, COMMERCE.north[1], C.grassDark)
	p.rect(DRIVE.x0, DRIVE.z0, DRIVE.x1, COMMERCE.north[2], C.asphalt)
	p.rect(DRIVE.x0, COMMERCE.north[1], DRIVE.x1, COMMERCE.north[2], "#b5b8bd") -- the sidewalk carried across (a dropped kerb)
	p.rect(204 - 0.2, DRIVE.z0 + 2, 204 + 0.2, COMMERCE.north[1] - 2, "#ffffff", 'stroke-dasharray="4 4"')
	p.arrow(200, -800, 200, -812) p.arrow(208, -812, 208, -800)
	p.text(200, -835, "new drive · 16", 9, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(200), p.Y(-835)) .. ')"')
	p.rect(FOOT.x0, BWALK[1], FOOT.x1, FWALK[2], C.walk)
	-- the units: front walk, the six units (all the same, not mirrored), the back walk
	p.rect(UNITS.x0, FWALK[1], UNITS.x1, FWALK[2], C.walk)
	p.rect(UNITS.x0, BWALK[1], UNITS.x1, BWALK[2], C.walk)
	for i = 1, 6 do
		local x0 = UNITS.x0 + (i - 1) * UNITS.w
		p.rect(x0, UNITS.back, x0 + UNITS.w, UNITS.front, "#ecebe7", 'stroke="#333" stroke-width="2"')
		p.rect(x0 + 2, UNITS.front - 0.6, x0 + 28, UNITS.front + 0.6, C.frost, 'stroke="#333" stroke-width="0.8"')
		p.rect(x0 + DOORW[1], UNITS.front - 0.8, x0 + DOORW[2], UNITS.front + 0.8, "#ffffff", 'stroke="#333" stroke-width="1"')
		p.rect(x0 + 10, UNITS.back - 0.8, x0 + 20, UNITS.back + 0.8, C.roller, 'stroke="#333" stroke-width="1"')
		p.rect(x0 + 23, UNITS.back - 0.6, x0 + 27, UNITS.back + 0.6, "#ffffff", 'stroke="#333" stroke-width="1"')
		p.rect(x0 + 0.5, UNITS.back + 0.4, x0 + 9.5, UNITS.back + 9.4, "#dcdad4", 'stroke="#888" stroke-width="1"')
		p.text(x0 + 5, UNITS.back + 4.9, "WC, tea", 8, 'fill="#555"')
		p.text(x0 + 15, -814, "Unit " .. i, 12, 'font-weight="700"')
		p.text(x0 + 15, -808.5, "30 × 33", 9, 'fill="#666"')
		-- the landing at the front door, and the back walk at the staff door
		p.rect(x0 + LANDING.x[1], FWALK[1], x0 + LANDING.x[2], FWALK[2], C.accessible, 'fill-opacity="0.12" stroke="' .. C.accessible .. '" stroke-width="1.5" stroke-dasharray="4 3"')
		p.rect(x0 + 21, BWALK[1], x0 + 29, BWALK[2], C.accessible, 'fill-opacity="0.12" stroke="' .. C.accessible .. '" stroke-width="1.5" stroke-dasharray="4 3"')
		for _, px in PLANTERS22 do p.rect(x0 + px - 1.2, -794.6, x0 + px + 1.2, -792.6, "#b7ab91") p.circle(x0 + px, -793.6, 0.8, "#6f9a4f") end
	end
	-- the car park: row A (a stall, the loading bay, a stall for each unit), the aisle, row B (work vehicles), the strip
	p.rect(LOT.x0, LOT.rowB[1], LOT.x1, LOT.rowA[2], C.asphalt)
	for i = 1, 6 do
		local x0 = UNITS.x0 + (i - 1) * UNITS.w
		p.rect(x0 + 9, LOT.rowA[1], x0 + 21, LOT.rowA[2], "url(#hatch)", 'opacity="0.85"')
		for _, sx in { x0, x0 + 21 } do
			p.rect(sx, LOT.rowA[1], sx + 9, LOT.rowA[2], "none", 'stroke="#ffffff" stroke-width="1.2"')
		end
		if i == 3 then p.rect(x0 + 22, LOT.rowA[1] + 1, x0 + 29, LOT.rowA[2] - 1, C.accessible, 'opacity="0.8"') end
		if i == 4 then p.rect(x0 + 1, LOT.rowA[1] + 1, x0 + 8, LOT.rowA[2] - 1, C.accessible, 'opacity="0.8"') end
	end
	local function vehicle(xc, z0, len, w, col)
		p.rect(xc - w / 2, z0, xc + w / 2, z0 + len, col, 'rx="4" stroke="#333" stroke-width="1"')
		p.rect(xc - w / 2 + 0.6, z0 + 0.8, xc + w / 2 - 0.6, z0 + 3.0, "#9fb6c4")
	end
	-- a van backed into unit 2's loading bay, its nose to the aisle
	vehicle(UNITS.x0 + 30 + 15, LOT.rowA[1] + 1, VAN.len, VAN.w, "#f2f2f2")
	for k = 0, WORK.n - 1 do
		local x = LOT.x0 + k * WORK.w
		p.rect(x, LOT.rowB[1], x + WORK.w, LOT.rowB[2], "none", 'stroke="#ffffff" stroke-width="1.2"')
	end
	-- a pickup and a van in two of the work-vehicle stalls (nosed in from the aisle)
	vehicle(LOT.x0 + 1.5 * WORK.w, LOT.rowB[2] - PICKUP.len - 0.4, PICKUP.len, PICKUP.w, "#5d6b7a")
	vehicle(LOT.x0 + 12.5 * WORK.w, LOT.rowB[2] - VAN.len - 0.4, VAN.len, VAN.w, "#f2f2f2")
	p.rect(LOT.turn, LOT.rowB[1], LOT.x1, LOT.rowB[2], "url(#hatchw)", 'opacity="0.45"')
	p.text((LOT.turn + LOT.x1) / 2, (LOT.rowB[1] + LOT.rowB[2]) / 2, "turn", 8, 'fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke"')
	p.text(300, (LOT.aisle[1] + LOT.aisle[2]) / 2, string.format("aisle %d, two way: in and out by the drive", LOT.aisle[2] - LOT.aisle[1]), 10, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	p.text(292, LOT.rowB[1] + 3, string.format("work vehicles: %d stalls of %d × %d (a van or a pickup)", WORK.n, WORK.w, LOT.rowB[2] - LOT.rowB[1]), 9, 'fill="#ffffff" stroke="#6f6f73" stroke-width="3" paint-order="stroke"')
	p.rect(LOT.x0, LOT.strip[1], LOT.x1, LOT.strip[2], "#86b061")
	for _, x in STRIP_TREES do p.rect(x - 2, LOT.strip[1] + 0.5, x + 2, LOT.strip[2] - 0.5, "#5d5a52") p.tree(x, (LOT.strip[1] + LOT.strip[2]) / 2, 4.6) end
	for _, x in STRIP_LAMPS do p.lamp(x, (LOT.strip[1] + LOT.strip[2]) / 2) end
	for _, x in { 245, 305, 365 } do p.lamp(x, -833) end -- on the back walk, at the piers between units
	-- east: the office park's strip, walk, drive and office A (approved, not built)
	p.rect(398, R.z0, 404, -791, "#86b061")
	p.rect(404, -863, 410, -799, C.walk)
	p.rect(410, R.z0, 423, -863, C.asphalt)
	p.rect(423, R.z0, R.x1, -863, C.asphalt)
	p.rect(404, -863, R.x1, -855, C.walk)
	p.rect(OFFICE_A.x0, OFFICE_A.z0, R.x1, OFFICE_A.z1, "#a9acb3", 'stroke="#333" stroke-width="2"')
	p.rect(404, -805, R.x1, -799, C.walk)
	p.rect(404, -799, R.x1, -791, "#86b061")
	p.text(421, -830, "Office A (23)", 10, 'font-weight="700" fill="#222"')
	p.text(416.5, -885, "the offices' drive", 8, 'fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(416.5), p.Y(-885)) .. ')"')
	-- job markers
	for i = 1, 6 do p.tag(UNITS.x0 + (i - 1) * 30 + 6.5, -794, "W") end
	p.tag(330, -833, "S") p.tag(213.5, -815, "S")
	p.tag(UNITS.x0 + 30 + 15, LOT.rowA[1] - 2.2, "D") p.tag(UNITS.x0 + 120 + 15, (LOT.rowA[1] + LOT.rowA[2]) / 2, "D")
	p.tag(LOT.x0 + 6.5 * WORK.w, (LOT.rowB[1] + LOT.rowB[2]) / 2, "C") p.tag(LOT.x0 + 12.5 * WORK.w, (LOT.rowB[1] + LOT.rowB[2]) / 2, "C")
	p.tag(275, (LOT.strip[1] + LOT.strip[2]) / 2, "G")
	p.compass(p.X(R.x1) - 26, p.Y(R.z0) + 26)
	p.scale(p.X(R.x0) + 14, p.Y(R.z0) + 30, 20)
	sh.unclip()
	local lx = p.ox + p.W + 14
	local y = 126
	sh.text(lx, y, "Room for jobs", 14, 'font-weight="700"')
	y = jobLegend(sh, lx, y + 22, {
		{ "W", { "Windows", "six shopfronts from", "the front walk (6)" } },
		{ "S", { "Sweeping", "front and back walks" } },
		{ "D", { "Deliveries", "a loading bay of", "12 × 22 at each", "roller door" } },
		{ "C", { "Car care", "the units' cars and", "work vehicles join", "the car care contract" } },
		{ "G", { "Grounds", "the strip, trees in", "grates: leaves only", "(nothing to mow)" } },
	}, 11)
	y += 6
	sh.text(lx, y, "Shared units", 14, 'font-weight="700"')
	sh.lines(lx, y + 20, {
		"Dashed blue: a landing", "of 12 × 6 at every front", "door and 8 × 6 at every", "staff door, room for a", "few players at once.",
		"", "Row A, at the units: a", "stall, the loading bay", "and a stall for each,", "22 deep (the work pickup", "is 21.1 long).",
		"", "Row B: 14 stalls for", "work vehicles, 11 wide", "(a van is 8.73 wide,", "19.65 long). The strip's", "maples keep their leaves", "above 10, clear of the", "vans (7.26 high).",
	}, 11, 15)

	-- the front on Commerce Way (looking north: west on the left), and the back on the car park
	local py = 76 + panelH + 16
	sh.panel(24, py, 1592, 226, "The front on Commerce Way (looking north), drawn to size: what everyone sees")
	local es = 6.4
	local e = Elev(sh, 64, py + 40 + 18 * es, 205, 405, es, false)
	sh.rect(e.X(205), py + 40, e.W, 18 * es, "url(#skyg)")
	for i = 1, 6 do
		local x0 = UNITS.x0 + (i - 1) * UNITS.w
		e.box(x0, x0 + 30, 0, 14.4, "#d9d3c5")
		e.box(x0 + 0.8, x0 + 29.2, 0, 1.0, C.charBrick)
		e.window(x0 + 6.8, 9.6, 1.0, 9.0, { frame = C.bronze, bars = 2, glass = C.frost, fw = 0.25 })
		e.window(x0 + 23.2, 9.6, 1.0, 9.0, { frame = C.bronze, bars = 2, glass = C.frost, fw = 0.25 })
		e.window(x0 + 15, 5.0, 0, 8.6, { frame = C.bronze, rails = { 7.4 }, glass = C.frost, fw = 0.25 })
		e.box(x0 + 2, x0 + 28, 10.3, 12.7, C.bronze)
		e.text(x0 + 15, 11.5, "UNIT " .. i, 10, 'fill="#f1e6cf" font-weight="700" letter-spacing="2"')
	end
	for i = 0, 6 do
		local x = UNITS.x0 + i * 30
		e.box(x - 0.8, x + 0.8, 0, 15.0, "#e6dfcf")
	end
	e.box(UNITS.x0 - 0.8, UNITS.x1 + 0.8, 9.1, 9.8, C.bronze)
	e.box(UNITS.x0 - 1, UNITS.x1 + 1, 14.4, 15.0, "#cfc6b2")
	e.car(204, "#4a4a52", 13) e.person(214, "#5a7a9a")
	e.tree(400, 7, 18, 5, false)
	-- a few players at unit 2's door at once, two at unit 5's
	e.person(257.6, "#8a5a5a") e.person(260.2, "#4a6a5a") e.person(262.8, "#c0a070") e.person(347.4, "#6a5a8a") e.person(352.6, "#5a7a9a")
	sh.rect(e.X(205), e.gy, e.W, 6, C.walk)
	e.ticks(e.X(205) - 6, { { 0, "0" }, { 9, "9" }, { 14, "14" } })
	do -- the sign panel: what everyone sees, and what its owner sees
		local ix = e.X(405) + 16
		sh.text(ix, py + 64, "Each unit's sign panel (26 × 2.4):", 11.5, 'font-weight="700"')
		sh.rect(ix, py + 74, 218, 24, C.bronze, 'rx="2"')
		sh.text(ix + 109, py + 90.5, "UNIT 3", 12, 'fill="#f1e6cf" font-weight="700" letter-spacing="3" text-anchor="middle"')
		sh.text(ix, py + 112, "what everyone else sees", 11, 'fill="#444"')
		sh.rect(ix, py + 122, 218, 24, C.bronze, 'rx="2"')
		sh.text(ix + 109, py + 138.5, "THE OWNER'S BUSINESS NAME", 11, 'fill="#f1e6cf" font-weight="700" letter-spacing="1.5" text-anchor="middle"')
		sh.text(ix, py + 160, "what each owner sees: their own name", 11, 'fill="#444"')
		sh.lines(ix, py + 184, { "Frosted glass, the same for everyone:", "each owner's inside is their own." }, 11, 15)
	end

	local by = py + 226 + 16
	sh.panel(24, by, 1592, 226, "The back on the car park (looking south), drawn to size")
	local b = Elev(sh, 64, by + 40 + 18 * es, 205, 405, es, true)
	sh.rect(b.X(405), by + 40, b.W, 18 * es, "url(#skyg)")
	for i = 1, 6 do
		local x0 = UNITS.x0 + (i - 1) * UNITS.w
		b.box(x0, x0 + 30, 3, 14.2, "url(#rib)")
		b.box(x0, x0 + 30, 0, 3, C.charBrick)
		b.box(x0 + 10, x0 + 20, 0, 10, "url(#slats)", 'stroke="#6a6e74" stroke-width="1.5"')
		b.box(x0 + 23, x0 + 27, 0, 7.6, C.bronze)
		b.box(x0 + 22.6, x0 + 27.4, 7.8, 8.3, C.steel)
		b.circle(x0 + 25, 8.8, 0.35, "#ffe29a")
		b.window(x0 + 4.5, 7, 10.8, 12.6, { frame = "#8a8e94", glass = C.frost })
		b.text(x0 + 15, 12.2, tostring(i), 16, 'fill="#3a3a3a" font-weight="800"')
	end
	b.box(UNITS.x0 - 0.5, UNITS.x1 + 0.5, 14.2, 14.8, "#cfc6b2")
	do -- a van backed into unit 2's bay, seen nose on
		local xc = UNITS.x0 + 30 + 15
		b.box(xc - VAN.w / 2, xc + VAN.w / 2, 0.9, 7.26, "#f2f2f2", 'stroke="#555" stroke-width="1"')
		b.box(xc - VAN.w / 2 + 0.6, xc + VAN.w / 2 - 0.6, 4.4, 6.5, "#9fb6c4")
		b.box(xc - VAN.w / 2 + 0.3, xc + VAN.w / 2 - 0.3, 1.6, 2.4, "#c9ccd0")
		for _, wx in { -VAN.w / 2 + 0.9, VAN.w / 2 - 0.9 } do b.box(xc + wx - 0.6, xc + wx + 0.6, 0, 1.2, "#222") end
	end
	b.car(232.5, "#7a2f2f", 14) b.car(380, "#d9d9d9", 14)
	b.person(283, "#5a7a9a") b.person(347, "#8a6a4a") b.person(349.5, "#4a6a5a")
	sh.rect(b.X(405), b.gy, b.W, 6, C.walk)
	b.ticks(b.X(405) - 6, { { 0, "0" }, { 10, "10" }, { 14, "14" } })
	sh.lines(b.X(205) + 12, by + 66, { "Each unit: a roller door, 10 x 10, with", "its own loading bay of 12 x 22 (a van", "or a pickup backs in); a staff door", "under a small canopy (its light glows", "by its material); a high frosted window", "over the washroom; the unit's number.", "Light grey ribbed cladding over a", "charcoal brick base." }, 11.5, 16)

	-- one empty unit's shell
	local uy = by + 226 + 16
	local uh = 476
	sh.panel(24, uy, 1592, uh, "One empty unit's shell, the same in all six (each owner sees their own inside), and what the premises are")
	local us = 9
	local u = Plan(sh, 60, uy + 76, { x0 = 0, x1 = 30, z0 = 0, z1 = 33 }, us)
	u.rect(0, 0, 30, 33, "#e9e6df")
	for gx = 0, 30, 2 do u.line({ { gx, 0 }, { gx, 33 } }, "#d9d5cc", 0.6) end
	u.rect(0, 0, 30, 33, "none", 'stroke="#333" stroke-width="4"')
	u.rect(0.4, 0, 9.5, 9, "#dcdad4", 'stroke="#555" stroke-width="2"')
	u.rect(0.4, 0, 5, 9, "none", 'stroke="#888" stroke-width="1"')
	u.text(2.7, 4.5, "WC", 10, 'fill="#444"')
	u.text(7.3, 3, "tea", 9, 'fill="#444"')
	u.text(7.3, 5, "point", 9, 'fill="#444"')
	u.rect(10, -0.6, 20, 0.6, C.roller, 'stroke="#333" stroke-width="1"')
	u.text(15, 1.8, "roller door 10 × 10", 9, 'fill="#333"')
	u.rect(23, -0.4, 27, 0.4, "#ffffff", 'stroke="#333" stroke-width="1"')
	u.text(25, 1.8, "staff", 8, 'fill="#333"')
	u.rect(2, 32.4, 28, 33.6, C.frost, 'stroke="#333" stroke-width="1"')
	u.rect(DOORW[1], 32.2, DOORW[2], 33.8, "#ffffff", 'stroke="#333" stroke-width="1.2"')
	u.rect(LANDING.x[1], 33.8, LANDING.x[2], 39.8, C.accessible, 'fill-opacity="0.12" stroke="' .. C.accessible .. '" stroke-width="1.5" stroke-dasharray="4 3"')
	u.text(15, 36.8, "landing 12 × 6", 9, 'fill="#2f4f7a"')
	u.text(15, 41.6, "the shopfront on Commerce Way: frosted glass, a double door", 9, 'fill="#333"')
	u.text(15, -2.4, "the car park (north)", 9, 'fill="#333"')
	for _, q in { { 7.5, 12 }, { 22.5, 15 }, { 7.5, 22.5 }, { 22.5, 27 } } do u.rect(q[1] - 3, q[2] - 2, q[1] + 3, q[2] + 2, "none", 'stroke="#5b9bd5" stroke-width="1.2" stroke-dasharray="4 3"') end
	for _, q in { { 7.5, 17.5 }, { 22.5, 21 }, { 15, 11 }, { 15, 26.5 } } do u.circle(q[1], q[2], 0.6, "#f5c242", 'stroke="#333" stroke-width="1"') end
	u.text(15, 18.6, "clear floor about 30 × 24", 12, 'font-weight="700" fill="#555"')
	u.text(15, 20.8, "for the owner's own inside", 10, 'fill="#666"')
	sh.lines(400, uy + 60, {
		"# The shell, the same in all six",
		"• Every unit is the same size and shape inside (30 × 33, 14 high),",
		"  with its doors, windows and services in the same places, not",
		"  mirrored: one empty room serves all six, and each owner's own",
		"  inside is set into it.",
		"• Concrete floor, white painted block walls, steel roof beams,",
		"  four roof lights (dashed blue), four ceiling lights (yellow).",
		"• At the back: the roller door and the staff door. At the front:",
		"  the shopfront and its double door (5 wide). Frosted glass in",
		"  every pane, front and back.",
		"• A washroom and a tea point (sink, worktop, room for a fridge)",
		"  in a 9 × 9 block, always the back west corner; sockets along",
		"  the walls.",
		"• Nothing inside belongs to a kind of business: how a business",
		"  works at Level 17 (kinds, cost, hiring) isn't planned yet.",
	}, 12, 19)
	sh.lines(1010, uy + 60, {
		"# Shared, as homes (Julie, 2026-12-30: \"Yes, share units\")",
		"• Several players have the same unit. Each sees their own inside;",
		"  only the owner and their guests go in.",
		"• Outside, all is the same for everyone except the sign panel:",
		"  each owner sees their own business's name, everyone else",
		"  the unit's number.",
		"• Frosted glass, so no one sees an inside that isn't theirs. (The",
		"  homes' glass fronts aren't used unless Interior Design finds",
		"  they work with several owners.)",
		"• Up to 36 players a server, 72 businesses with a second each:",
		"  Gameplay's count, LANDSCAPING_AND_CAR_CARE_JOBS.md section 8.",
		"~ For Julie",
		"1. The six units on Commerce Way, the car park behind.",
		"2. The new drive at the west end (also Restaurant Row's way out).",
		"3. The car park's east end: a turning head (drawn), or a short",
		"   link to the offices' drive (it touches site 23).",
	}, 12, 19)
	sh.finish("docs/world/westbridge/50-small-business-premises.svg", uy + uh + 24, "50 · The small business premises (site 22): the plan, both fronts and an empty unit (for Julie's choice)",
		"Six units for players' businesses on Commerce Way, beside the offices (23) and behind Restaurant Row, shared as homes are. Designs only: nothing is built.")
end
