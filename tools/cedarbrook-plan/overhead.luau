--!nocheck
-- (APPROVED by Julie, 2026-12-28, as drawn with its five choices; drawn 2026-12-27) Cedarbrook (Levels 21 to 30): the overhead plan to scale, its checks and its picture.
-- Planning only: nothing in the game reads this, and nothing goes into the map before Westbridge is finished.
--   lune run tools/cedarbrook-plan/overhead
-- Writes docs/world/cedarbrook/cedarbrook-overhead-plan.svg. Studs; x is east, north is -z (drawn up).
--
-- Sources: docs/world/CEDARBROOK_MASTER_PLAN.md (Julie's plan, unchanged), CEDARBROOK_PLAN_REVIEW.md (what Julie has
-- decided since; it wins where they differ), Julie's two maps in docs/world/cedarbrook/ (the layout, approved), the
-- seven Rowing Club pictures (assets/Rowing Club/, on Julie's computer), WESTBRIDGE_MASTER_BLUEPRINT.md (the reserve,
-- Cedarbrook Road, the Eastgate Connector, the trail, the farmland) and the tree-weight readings of 2026-12-26.
local fs = require("@lune/fs")

local sqrt, abs, max, min, floor, ceil, exp, sin, cos, rad =
	math.sqrt, math.abs, math.max, math.min, math.floor, math.ceil, math.exp, math.sin, math.cos, math.rad

local fails, checks = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("  CHECK FAILS: " .. what)
	end
end
local function n0(v)
	local s = string.format("%.0f", v)
	local neg = string.sub(s, 1, 1) == "-"
	if neg then s = string.sub(s, 2) end
	local out = (string.gsub(string.reverse(s), "(%d%d%d)", "%1,"))
	out = string.reverse(out)
	if string.sub(out, 1, 1) == "," then out = string.sub(out, 2) end
	return (if neg then "-" else "") .. out
end
local function f1(v) return string.format("%.1f", v) end

local function R(x0, z0, x1, z1) return { x0 = min(x0, x1), z0 = min(z0, z1), x1 = max(x0, x1), z1 = max(z0, z1) } end
local function area(r) return (r.x1 - r.x0) * (r.z1 - r.z0) end
local function gap(a, b) -- the clear distance between two rectangles; negative when they overlap
	local dx = max(a.x0 - b.x1, b.x0 - a.x1)
	local dz = max(a.z0 - b.z1, b.z0 - a.z1)
	if dx < 0 and dz < 0 then return max(dx, dz) end
	return sqrt(max(dx, 0) ^ 2 + max(dz, 0) ^ 2)
end
local function inside(a, b) return a.x0 >= b.x0 - 1e-6 and a.x1 <= b.x1 + 1e-6 and a.z0 >= b.z0 - 1e-6 and a.z1 <= b.z1 + 1e-6 end
local function mid(r) return (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2 end
local function dist(ax, az, bx, bz) return sqrt((ax - bx) ^ 2 + (az - bz) ^ 2) end
local function plen(pts)
	local s = 0
	for i = 2, #pts do s += dist(pts[i - 1][1], pts[i - 1][2], pts[i][1], pts[i][2]) end
	return s
end
local function inRect(r, x, z, pad) pad = pad or 0; return x >= r.x0 - pad and x <= r.x1 + pad and z >= r.z0 - pad and z <= r.z1 + pad end
-- the shortest distance from a point to a polyline
local function toLine(pts, x, z, closed)
	local best = math.huge
	local n = #pts
	for i = 1, (if closed then n else n - 1) do
		local a, b = pts[i], pts[(i % n) + 1]
		local vx, vz = b[1] - a[1], b[2] - a[2]
		local l2 = vx * vx + vz * vz
		local t = if l2 > 0 then math.clamp(((x - a[1]) * vx + (z - a[2]) * vz) / l2, 0, 1) else 0
		best = min(best, dist(x, z, a[1] + t * vx, a[2] + t * vz))
	end
	return best
end
-- where a polyline crosses the line z = const (half-open, so a shared vertex counts once)
local function crossings(pts, z, closed)
	local xs = {}
	local n = #pts
	for i = 1, (if closed then n else n - 1) do
		local a, b = pts[i], pts[(i % n) + 1]
		if (a[2] <= z and z < b[2]) or (b[2] <= z and z < a[2]) then
			table.insert(xs, a[1] + (z - a[2]) / (b[2] - a[2]) * (b[1] - a[1]))
		end
	end
	table.sort(xs)
	return xs
end
-- the length of a polyline that lies inside a rectangle (sampled every stud)
local function lengthIn(pts, r)
	local s = 0
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		local l = dist(a[1], a[2], b[1], b[2])
		local n = max(1, ceil(l))
		for k = 0, n - 1 do
			local t = (k + 0.5) / n
			if inRect(r, a[1] + t * (b[1] - a[1]), a[2] + t * (b[2] - a[2])) then s += l / n end
		end
	end
	return s
end

----------------------------------------------------------------------------------------------------
-- 1. The land
----------------------------------------------------------------------------------------------------
local RESERVE = R(760, -1360, 2000, 300) -- reserved for Cedarbrook (blueprint, section 7): 1,240 x 1,660
local FARM = { -- kept free for farming (Julie, 2026-12-19); roads farms can use may cross it
	{ name = "the Maple Creek Valley", r = R(600, -1360, 760, -420) },
	{ name = "the land east of Maplewood", r = R(312, -285, 760, 300) },
}
local WESTBRIDGE = R(-590, -1346, 590, -372) -- its town for comparison: the Loop's outer edges, North Avenue to Maple Creek
local MAPLEWOOD = R(-312, -285, 312, 300) -- inside its tree lines (for the small map only)
local LOOP = R(580, -1360, 600, -372) -- Westbridge Loop's east side (drawn for where things meet)
-- speeds from the blueprint, section 6: 1,184 studs take 74 s on foot, 46 s by bike, 30 s by car
local SPEED = { walk = 1184 / 74, bike = 1184 / 46, car = 1184 / 30 }

-- The town: inside its ring road. What's left of the reserve is kept free (Julie: smaller than Westbridge).
local TOWN = R(844, -1312, 1572, 16)
local WEST_GREEN = R(760, -1312, 844, -16) -- between the connector and the town: the way in, the creek, the trail
local FREE = {
	{ id = "east", r = R(1572, -1360, 2000, 300) },
	{ id = "south", r = R(760, 16, 1572, 300) },
	{ id = "north", r = R(760, -1360, 1572, -1312) },
}

----------------------------------------------------------------------------------------------------
-- 2. Streets. Cedarbrook's own are Market Street's section: 22 of road and bike lanes, a 5 sidewalk each side, 32 in
-- all. Cedarbrook Road and the Eastgate Connector are Transportation & Logistics' roads between towns (53-ft rig).
----------------------------------------------------------------------------------------------------
local WALK = 5
local STREETS = {
	{ id = "road", name = "Cedarbrook Road", r = R(560, -16, 1572, 16), axis = "x", walk = WALK },
	{ id = "connW", name = "Eastgate Connector", r = R(600, -512, 760, -488), axis = "x", walk = 0, between = true },
	{ id = "conn", name = "Eastgate Connector", r = R(736, -512, 760, -16), axis = "z", walk = 0, between = true },
	{ id = "ringW", name = "the ring road, west side", r = R(844, -1312, 876, -16), axis = "z", walk = WALK, own = true },
	{ id = "ringN", name = "the ring road, north side", r = R(844, -1312, 1572, -1280), axis = "x", walk = WALK, own = true },
	{ id = "ringE", name = "the ring road, east side", r = R(1540, -1312, 1572, -16), axis = "z", walk = WALK, own = true },
	{ id = "cross", name = "the lower cross road", r = R(876, -286, 1540, -254), axis = "x", walk = WALK, own = true },
	{ id = "stubW", name = "the west lake road", r = R(876, -856, 958, -824), axis = "x", walk = WALK, own = true, head = { 958, -840, 18 } },
	{ id = "stubE", name = "the east lake road", r = R(1414, -856, 1540, -824), axis = "x", walk = WALK, own = true, head = { 1414, -840, 18 } },
}
local STREET = {}
for _, s in STREETS do STREET[s.id] = s end

local JUNCTIONS = {
	{ id = "J1", x = 748, z = 0, radius = 30, what = "the Eastgate Connector meets Cedarbrook Road" },
	{ id = "J2", x = 860, z = 0, radius = 20, what = "the way in: the ring road meets Cedarbrook Road" },
	{ id = "J3", x = 860, z = -270, radius = 20, what = "the lower cross road, west end" },
	{ id = "J4", x = 860, z = -840, radius = 20, what = "the west lake road" },
	{ id = "J5", x = 860, z = -1296, radius = 20, what = "the north-west corner" },
	{ id = "J6", x = 1556, z = -1296, radius = 20, what = "the north-east corner" },
	{ id = "J7", x = 1556, z = -840, radius = 20, what = "the east lake road" },
	{ id = "J8", x = 1556, z = -270, radius = 20, what = "the lower cross road, east end" },
	{ id = "J9", x = 1556, z = 0, radius = 20, what = "the south-east corner (Cedarbrook Road can run on east later)" },
	{ id = "J10", x = 748, z = -500, radius = 45, what = "the Eastgate Connector's bend" },
}

----------------------------------------------------------------------------------------------------
-- 3. Cedar Lake and the race course
----------------------------------------------------------------------------------------------------
-- A long lake with full ends (a superellipse), a gentle natural edge, Stillwater Point on the east shore, and a
-- straight stone quay at the north end where the Rowing Club's apron meets the water.
local LAKE = { cx = 1180, cz = -731, a = 170, b = 409, n = 3, quay = -1122 }
LAKE.tip = LAKE.cz + LAKE.b -- its south end, z -322
local POINT = { z = -930, depth = 40, spread = 45 } -- Stillwater Point reaches 40 into the lake
local function half(z)
	local t = abs(z - LAKE.cz) / LAKE.b
	if t >= 1 then return 0 end
	return LAKE.a * (1 - t ^ LAKE.n) ^ (1 / LAKE.n)
end
local function wob(z, side)
	local k = min(1, half(z) / 80)
	if side < 0 then return k * (5 * sin(0.0123 * z + 0.7) + 2.5 * sin(0.031 * z + 2.1)) end
	return k * (4 * sin(0.0141 * z + 1.9) + 2 * sin(0.027 * z + 0.4))
end
local function westX(z) return LAKE.cx - half(z) - wob(z, -1) end
local function eastX(z) return LAKE.cx + half(z) + wob(z, 1) - POINT.depth * exp(-((z - POINT.z) / POINT.spread) ^ 2) end

local SHORE = {} -- west side from the quay down to the south end, then the east side back up
do
	local zs = {}
	local z = LAKE.quay
	while z < LAKE.tip - 12 do
		table.insert(zs, z)
		z += 6
	end
	for _, d in { 12, 8, 5, 3, 1.5, 0.5 } do table.insert(zs, LAKE.tip - d) end
	for _, zz in zs do table.insert(SHORE, { westX(zz), zz }) end
	table.insert(SHORE, { LAKE.cx, LAKE.tip })
	for i = #zs, 1, -1 do table.insert(SHORE, { eastX(zs[i]), zs[i] }) end
end
local function polyArea(pts)
	local s = 0
	for i = 1, #pts do
		local a, b = pts[i], pts[(i % #pts) + 1]
		s += a[1] * b[2] - b[1] * a[2]
	end
	return abs(s) / 2
end
local LAKE_AREA = polyArea(SHORE)
local LAKE_EDGE = plen(SHORE) + (SHORE[#SHORE][1] - SHORE[1][1]) -- the shore plus the quay

-- The race course (provisional until Gameplay gives its length): four lanes side by side, rowed north from the start
-- to a finish in front of the club's terrace; a line-up behind the start, a run-out after the finish ending at the
-- docks' ends.
local COURSE = { cx = 1180, lanes = 4, lane = 30, side = 30, finish = -1022, length = 600, lineup = 80, runout = 60 }
COURSE.width = COURSE.lanes * COURSE.lane + 2 * COURSE.side -- 180 of clear water
COURSE.start = COURSE.finish + COURSE.length -- -422
COURSE.lineupEnd = COURSE.start + COURSE.lineup -- -342
COURSE.runoutEnd = COURSE.finish - COURSE.runout -- -1082
local LANES_HALF = COURSE.lanes * COURSE.lane / 2 -- 60

----------------------------------------------------------------------------------------------------
-- 4. The Rowing Club (Julie's pictures: two storeys, four boathouse doors onto a stone apron, three docks, a café
-- terrace on top with a glass rail; reception, the boathouse, rowing machines, a small gym, the café, locker rooms)
----------------------------------------------------------------------------------------------------
local CLUB = R(1096, -1204, 1264, -1148)
CLUB.boathouse = R(1150, -1204, 1264, -1148) -- four bays of 28.5 with doors to the lake
CLUB.wing = R(1096, -1204, 1150, -1148) -- reception and locker rooms below; the café, rowing machines and gym above
local APRON = R(1100, -1148, 1260, LAKE.quay) -- stone; boats carried out on racks
local DOCKS = {}
for _, x in { 1135, 1180, 1225 } do table.insert(DOCKS, R(x - 4, LAKE.quay, x + 4, COURSE.runoutEnd)) end
local CLUB_FORECOURT = R(1078, -1220, 1282, -1204) -- the front door, bike racks, drop-off; the trail passes

----------------------------------------------------------------------------------------------------
-- 5. The trail round the lake, the trail in from Westbridge, the spur, and Maple Creek
----------------------------------------------------------------------------------------------------
local TRAIL_W = 8 -- Maple Creek Trail's width
local TRAIL_OFF = 14 -- its centre from the water's edge
local function offsetPts(pts, d)
	local out = {}
	for i = 1, #pts do
		local a, b = pts[max(1, i - 1)], pts[min(#pts, i + 1)]
		local tx, tz = b[1] - a[1], b[2] - a[2]
		local l = sqrt(tx * tx + tz * tz)
		tx, tz = tx / l, tz / l
		out[i] = { pts[i][1] - tz * d, pts[i][2] + tx * d }
	end
	return out
end
local RING = {}
do
	local off = offsetPts(SHORE, TRAIL_OFF)
	for i, p in off do
		if SHORE[i][2] >= -1100 then table.insert(RING, p) end
	end
	-- round the club's north side: past its front door, between it and its car park
	for _, p in { { 1292, -1150 }, { 1282, -1214 }, { 1078, -1214 }, { 1068, -1150 } } do table.insert(RING, p) end
end
local RING_LEN = plen(RING) + dist(RING[#RING][1], RING[#RING][2], RING[1][1], RING[1][2])
local function ringWestAt(z) local xs = crossings(RING, z, true); return xs[1] end
local function ringEastAt(z) local xs = crossings(RING, z, true); return xs[#xs] end
local RING_SOUTH = -math.huge
for _, p in RING do RING_SOUTH = max(RING_SOUTH, p[2]) end

-- Maple Creek ends at x 700 today (Entrance.luau). Suggested: it runs on into Cedar Lake, and the trail comes with it,
-- 11 back from its south bank, as it does in Westbridge.
local function creekZ(x) return -360 + 4 * sin(0.014 * (x - 700)) end
local CREEK_HALF = 13 -- the banks' tops
local CREEK = {}
do
	local x = 700
	while true do
		local z = creekZ(x)
		if x >= westX(z) + 4 then
			table.insert(CREEK, { westX(z) + 4, z })
			break
		end
		table.insert(CREEK, { x, z })
		x += 6
	end
end
local CREEK_MOUTH = CREEK[#CREEK]
local TRAIL_Z = -331 -- the trail's centre where it reaches Cedarbrook (Westbridge's TRAIL is z -335 to -327)
local JOIN_X = crossings(RING, TRAIL_Z, true)[1]
local TRAIL_IN = { { 580, TRAIL_Z }, { JOIN_X, TRAIL_Z } }
local SPUR = { { LAKE.cx, RING_SOUTH }, { LAKE.cx, -16 } } -- Julie's map's trail down the middle

local CROSSINGS = {
	{ id = "C1", x = 748, z = TRAIL_Z, road = "conn", what = "the trail over the Eastgate Connector: lights on a button, beside the creek's bridge" },
	{ id = "C2", x = 860, z = TRAIL_Z, road = "ringW", what = "the trail over the ring road, beside the creek's bridge" },
	{ id = "C3", x = LAKE.cx, z = -270, road = "cross", what = "the spur over the lower cross road" },
}
local BRIDGES = { -- road decks level with the road, the creek sunk below, as Westbridge Bridge
	{ id = "B1", road = "conn", x0 = 736, x1 = 760, what = "the Eastgate Connector over Maple Creek" },
	{ id = "B2", road = "ringW", x0 = 844, x1 = 876, what = "the ring road over Maple Creek" },
}

----------------------------------------------------------------------------------------------------
-- 6. Lots, buildings and the rest of the ground
----------------------------------------------------------------------------------------------------
local function westLotEdge(z0, z1) -- a lot on the west shore ends 6 short of the trail's edge
	local e = math.huge
	for z = z0 - 12, z1 + 12, 2 do
		local x = ringWestAt(z)
		if x then e = min(e, x - TRAIL_W / 2 - 7.5) end
	end
	return floor(e)
end
local function eastLotEdge(z0, z1)
	local e = -math.huge
	for z = z0 - 12, z1 + 12, 2 do
		local x = ringEastAt(z)
		if x then e = max(e, x + TRAIL_W / 2 + 7.5) end
	end
	return ceil(e)
end

local LOTS, B = {}, {}
local function lot(t) table.insert(LOTS, t); return t end
local function bld(t) table.insert(B, t); return t end

-- Caps for each building's outside (triangles), proposed so the busiest views stay under the limit; the insides load
-- on demand, as Westbridge's homes do, and count nothing at these distances. Glass: square studs of it on the outside.
-- The Reserve: two mansions, two floor plans (G, H)
do
	local a = lot({ id = "R1", hood = "The Reserve", r = R(876, -1070, westLotEdge(-1070, -880), -880), m = 3, p = 2, side = "west" })
	local b = lot({ id = "R2", hood = "The Reserve", r = R(876, -1280, westLotEdge(-1280, -1084), -1084), m = 3, p = 2, side = "west" })
	local _, za = mid(a.r)
	local _, zb = mid(b.r)
	a.house = bld({ id = "M1", name = "Mansion (plan G)", hood = "The Reserve", r = R(916, za - 38, 968, za + 38), storeys = 2, cap = 26000, glass = 900, homes = 1, plan = "G", kind = "home", lake = true })
	b.house = bld({ id = "M2", name = "Mansion (plan H)", hood = "The Reserve", r = R(920, zb - 35, 976, zb + 35), storeys = 2, cap = 26000, glass = 900, homes = 1, plan = "H", kind = "home", lake = true })
end
-- Stillwater Point: three lake houses, one floor plan (F), on the east shore round the point
for i, zz in { { -1272, -1140 }, { -1140, -1005 }, { -1005, -880 } } do
	local l = lot({ id = "S" .. i, hood = "Stillwater Point", r = R(eastLotEdge(zz[1], zz[2]), zz[1], 1540, zz[2]), m = ({ 2, 2, 3 })[i], p = ({ 2, 1, 2 })[i], side = "east" })
	local _, zc = mid(l.r)
	l.house = bld({ id = "LH" .. i, name = "Lake house (plan F)", hood = "Stillwater Point", r = R(l.r.x0 + 30, zc - 26, l.r.x0 + 76, zc + 26), storeys = 2, cap = 18000, glass = 700, homes = 1, plan = "F", kind = "home", lake = true })
end
-- Cedar Grove: four executive homes, one floor plan (E), facing the ring road, their gardens to the lake trail
for i, zz in { { -552, -490 }, { -490, -428 }, { -428, -366 }, { -366, -304 } } do
	local l = lot({ id = "G" .. i, hood = "Cedar Grove", r = R(max(1360, eastLotEdge(zz[1], zz[2])), zz[1], 1540, zz[2]), m = ({ 1, 1, 1, 2 })[i], p = ({ 2, 3, 1, 3 })[i], side = "east" })
	local _, zc = mid(l.r)
	l.house = bld({ id = "EH" .. i, name = "Executive home (plan E)", hood = "Cedar Grove", r = R(1472, zc - 20, 1516, zc + 20), storeys = 2, cap = 12000, glass = 300, homes = 1, plan = "E", kind = "home" })
end
-- Cedar Heights: six condos (plan A) and four townhomes (plan B), at the way in from Westbridge
bld({ id = "CO", name = "Condos (6, plan A)", hood = "Cedar Heights", r = R(896, -110, 976, -60), storeys = 3, cap = 20000, glass = 900, homes = 6, plan = "A", kind = "home" })
for i = 0, 3 do
	bld({ id = "TH" .. (i + 1), name = "Townhome (plan B)", hood = "Cedar Heights", r = R(1000 + 26 * i, -240, 1026 + 26 * i, -196), storeys = 3, cap = 5000, glass = 120, homes = 1, plan = "B", kind = "home" })
end
-- The Waterfront: one block, four storeys; Maison Vale and the bakery below, four condos (plan C) and a penthouse (plan D)
local WF_BLOCK = bld({ id = "WF", name = "The Waterfront block", hood = "The Waterfront", r = R(936, -560, 982, -470), storeys = 4, cap = 32000, glass = 1100, homes = 5, plan = "C, D", kind = "mixed", places = { 3, 6 } })
WF_BLOCK.maison = R(936, -560, 982, -520)
WF_BLOCK.lobby = R(936, -520, 982, -508)
WF_BLOCK.bakery = R(936, -508, 982, -478)
WF_BLOCK.service = R(936, -478, 982, -470)
-- The places (the review's list, section 3)
local P = {}
P[1] = bld({ id = "P1", name = "Cedarbrook Rowing Club", hood = "Rowing Club", r = CLUB, storeys = 2, cap = 60000, glass = 2800, kind = "place", place = 1 })
P[2] = bld({ id = "P2", name = "Pilates studio", hood = "Recreation and Wellness", r = R(1392, -656, 1442, -616), storeys = 1, cap = 9000, glass = 450, kind = "place", place = 2 })
P[4] = bld({ id = "P4", name = "Salon and spa", hood = "Recreation and Wellness", r = R(1392, -598, 1446, -562), storeys = 1, cap = 11000, glass = 300, kind = "place", place = 4 })
P[5] = bld({ id = "P5", name = "Waterfront restaurant", hood = "The Waterfront", r = R(934, -660, 984, -616), storeys = 1, cap = 16000, glass = 700, kind = "place", place = 5 })
P[7] = bld({ id = "P7", name = "Business center", hood = "Town Center", r = R(1212, -244, 1292, -184), storeys = 3, cap = 20000, glass = 1800, kind = "place", place = 7 })
P[8] = bld({ id = "P8", name = "Technology store", hood = "Town Center", r = R(1332, -244, 1382, -204), storeys = 1, cap = 9000, glass = 450, kind = "place", place = 8 })
P[9] = bld({ id = "P9", name = "Tennis courts (scenery)", hood = "Recreation and Wellness", r = R(1400, -796, 1522, -674), storeys = 0, cap = 5000, glass = 0, kind = "courts", place = 9 })
local PLACE_NAMES = {
	"Cedarbrook Rowing Club, with its gym and the café",
	"Pilates studio (Julie)",
	"Maison Vale: jewelry and professional clothes",
	"Salon and spa",
	"Waterfront restaurant",
	"Bakery",
	"Business center",
	"Technology store",
	"Tennis courts, scenery with the painting job (Julie)",
}
local PLACE_SIZE = {
	"168 x 56, 2 storeys; apron 160 x 26; 3 docks 8 x 40",
	"50 x 40, 1 storey, its class seen from the lake trail",
	"46 x 40, the Waterfront block's ground floor",
	"54 x 36, 1 storey",
	"50 x 44, 1 storey, a terrace 50 x 20 beside it",
	"46 x 30, the Waterfront block's ground floor",
	"80 x 60, 3 storeys",
	"50 x 40, 1 storey",
	"2 courts, fenced 122 x 122",
}

local GROUND = { -- drawn; most are checked for room
	{ id = "terrace", kind = "paved", r = R(934, -680, 984, -660), name = "the restaurant's terrace" },
	{ id = "wfPark", kind = "park", r = R(880, -818, 990, -690), name = "the Waterfront park: lawns, picnic tables, a playground" },
	{ id = "wfFree", kind = "free", r = R(900, -444, 990, -392), name = "kept for one or two more shops" },
	{ id = "loading", kind = "paved", r = R(918, -470, 936, -450), name = "the Waterfront block's delivery bay" },
	{ id = "courtyard", kind = "park", r = R(1000, -160, 1150, -40), name = "Cedar Heights' courtyard (room for more homes later)" },
	{ id = "plaza", kind = "paved", r = R(1292, -244, 1332, -184), name = "the Town Center's plaza" },
	{ id = "tcFree", kind = "free", r = R(1404, -244, 1530, -30), name = "kept for two or three businesses" },
	{ id = "tcDrive", kind = "drive", r = R(1296, -100, 1320, -16), name = "the Town Center's drive" },
	{ id = "forecourt", kind = "paved", r = CLUB_FORECOURT, name = "the club's forecourt" },
	{ id = "apron", kind = "stone", r = APRON, name = "the stone apron" },
}
local PUBLIC_DOCK = R(westX(-720) - 4, -724, westX(-720) + 30, -716)
local VIEW_DECK = R(PUBLIC_DOCK.x1, -728, PUBLIC_DOCK.x1 + 12, -712)
local START_DOCK = R(westX(COURSE.start) - 2, COURSE.start - 3, westX(COURSE.start) + 18, COURSE.start + 3) -- the starter's platform

-- Car parks: bays 10 x 18, an aisle of 24. along = the direction the rows run.
local CARPARKS = {
	{ id = "K1", name = "the Rowing Club", r = R(1100, -1280, 1260, -1220), along = "x" },
	{ id = "K2", name = "the Waterfront", r = R(876, -610, 936, -470), along = "z" },
	{ id = "K3", name = "the west lake road", rows = { R(882, -874, 952, -856), R(882, -824, 952, -806) }, along = "x" },
	{ id = "K4", name = "the east lake road", rows = { R(1432, -874, 1502, -856), R(1432, -824, 1502, -806) }, along = "x" },
	{ id = "K5", name = "Recreation and Wellness", r = R(1462, -656, 1522, -562), along = "z" },
	{ id = "K6", name = "the Town Center", r = R(1232, -160, 1382, -100), along = "x" },
	{ id = "K7", name = "Cedar Heights' condos", r = R(896, -196, 976, -136), along = "x" },
}
local function bays(k)
	if k.rows then
		local n = 0
		for _, r in k.rows do n += floor(((if k.along == "x" then r.x1 - r.x0 else r.z1 - r.z0)) / 10) end
		return n
	end
	local l = if k.along == "x" then k.r.x1 - k.r.x0 else k.r.z1 - k.r.z0
	return 2 * floor(l / 10)
end

----------------------------------------------------------------------------------------------------
-- 7. Trees: library maples and pines only, the two lightest kinds far off (tree-weight readings, 2026-12-26). The
-- shore gets pines, the cedar look of Julie's pictures; maples go where people walk and live.
----------------------------------------------------------------------------------------------------
local TREE_COST = { maple = { 8558, 6523, 5701 }, pine = { 8416, 4208, 2103 } } -- under 250, 250 to 500, beyond 500
local TREES = {}
local function tree(x, z, kind, where) table.insert(TREES, { x = x, z = z, kind = kind, where = where }) end
local function blocked(x, z, pad)
	for _, s in STREETS do if inRect(s.r, x, z, pad) then return true end end
	for _, b in B do if inRect(b.r, x, z, pad + 2) then return true end end
	for _, k in CARPARKS do
		if k.r and inRect(k.r, x, z, pad) then return true end
		for _, r in k.rows or {} do if inRect(r, x, z, pad) then return true end end
	end
	for _, g in GROUND do if g.kind ~= "park" and g.kind ~= "free" and g.id ~= "plaza" and inRect(g.r, x, z, pad) then return true end end
	return false
end
-- the shore: a pine every 44 along the lake trail's land side, 12 out from it, with the views left open
do
	local pts = table.clone(RING)
	table.insert(pts, RING[1])
	local acc, nextAt = 0, 22
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		local l = dist(a[1], a[2], b[1], b[2])
		while nextAt <= acc + l do
			local t = (nextAt - acc) / l
			local x, z = a[1] + t * (b[1] - a[1]), a[2] + t * (b[2] - a[2])
			local tx, tz = (b[1] - a[1]) / l, (b[2] - a[2]) / l
			local qx, qz = x - tz * 12, z + tx * 12
			local skip = qz < -1140 -- the club
				or (qx < 1060 and qz > -690 and qz < -440) -- the Waterfront promenade stays open
				or (abs(qx - LAKE.cx) < 70 and qz > -340) -- the race start's view
				or (qx < 1070 and qz > -745 and qz < -695) -- the public dock
				or (qx < 1110 and qz > -402) -- where the creek and the trail come in
				or blocked(qx, qz, 6)
			for _, l2 in LOTS do -- the lake-side homes keep their view
				local _, zc = mid(l2.house.r)
				if l2.house.lake and abs(qz - zc) < 24 then skip = true end
			end
			if not skip then tree(qx, qz, "pine", "shore") end
			nextAt += 50
		end
		acc += l
	end
end
-- clumps of three pines at the town's outer corners and in the west green (screening the connector's trucks)
for _, c in { { 812, -1336 }, { 1596, -1336 }, { 1596, 40 }, { 800, -1000 }, { 800, -560 } } do
	for _, o in { { 0, 0 }, { 9, 5 }, { -2, 10 } } do tree(c[1] + o[1], c[2] + o[2], "pine", if c[1] < 840 and c[2] > -1300 then "west green" else "corners") end
end
-- the avenue on Cedarbrook Road, the way in
for _, x in { 892, 956, 1020, 1084, 1148, 1240, 1368, 1432, 1496 } do tree(x, -24, "maple", "avenue") end
for _, x in { 800, 892 } do tree(x, 24, "maple", "avenue") end
-- two to five a home lot, front and back (Westbridge's rule): maples by the house, pines at the back
for _, l in LOTS do
	local r = l.r
	local front = if l.side == "west" then r.x0 + 14 else r.x1 - 12
	local back = if l.side == "west" then r.x1 - 14 else r.x0 + 14
	local spots = { { front, r.z0 + 12 }, { front, r.z1 - 12 }, { back, r.z0 + 14 }, { back, r.z1 - 14 }, { (front + back) / 2, r.z0 + 10 } }
	local k = 1
	for _ = 1, l.m do tree(spots[k][1], spots[k][2], "maple", "lots"); k += 1 end
	for _ = 1, l.p do tree(spots[k][1], spots[k][2], "pine", "lots"); k += 1 end
end
-- parks and places
for _, t in {
	{ 905, -800, "maple" }, { 950, -760, "pine" }, { 915, -715, "maple" }, { 975, -805, "pine" },
	{ 888, -742, "pine" }, { 936, -700, "pine" }, { 968, -785, "pine" }, -- the Waterfront park
	{ 1086, -1240, "maple" }, { 1274, -1240, "maple" }, -- the club's car park
	{ 1388, -760, "maple" }, { 1388, -712, "maple" }, -- by the tennis courts
	{ 1030, -140, "maple" }, { 1120, -140, "maple" }, { 1040, -60, "maple" }, { 1110, -60, "maple" }, -- Cedar Heights' courtyard
	{ 1302, -234, "maple" }, { 1322, -194, "maple" }, -- the Town Center's plaza
	{ 930, -388, "maple" }, { 1010, -390, "maple" }, { 920, -306, "pine" }, { 1030, -306, "pine" }, -- the creek and the trail
} do tree(t[1], t[2], t[3], "parks") end

----------------------------------------------------------------------------------------------------
-- 8. The busiest views: what each would draw, counted from the plan (nothing hidden behind buildings is taken off,
-- so a real reading should come in lower)
----------------------------------------------------------------------------------------------------
local LIMIT = 800000 -- Roblox's guide for 60 frames a second on phones, used here as the design limit from the start
local FOV = 110 -- across, a phone held sideways at Roblox's default field of view
local ALLOW = { small = 60000, ground = 20000, player = 12000, townsperson = 10000 }
-- small: lamps, benches, signs, bins, bike racks, the lane buoys and the boats at the docks; ground: ground, roads,
-- the water and its edge (parts); a player's avatar at a distance; townspeople drawn only near the viewer, as Maplewood's
local VIEWS = {
	{ id = "V1", name = "the Rowing Club's terrace, looking south down the lake", x = 1180, z = -1160, dx = 0, dz = 1, players = 8, towns = 2 },
	{ id = "V2", name = "the south end at the race start, looking north to the club", x = 1180, z = RING_SOUTH, dx = 0, dz = -1, players = 8, towns = 2 },
	{ id = "V3", name = "the Waterfront promenade, looking east across the lake", x = 998, z = -590, dx = 1, dz = 0, players = 4, towns = 4 },
	{ id = "V4", name = "Stillwater Point, looking west across the lake", x = ringEastAt(-930) - 4, z = -930, dx = -1, dz = 0, players = 4, towns = 2 },
	{ id = "V5", name = "coming in on Cedarbrook Road, looking east", x = 790, z = 0, dx = 1, dz = 0, players = 4, towns = 2 },
}
local COSH = cos(rad(FOV / 2))
local function seen(v, x, z)
	local ex, ez = x - v.x, z - v.z
	local d = sqrt(ex * ex + ez * ez)
	if d < 1 then return false, 0 end
	return (ex * v.dx + ez * v.dz) / d >= COSH, d
end
local function band(d) return if d < 250 then 1 elseif d < 500 then 2 else 3 end
for _, v in VIEWS do
	v.trees, v.nTrees, v.maples, v.pines, v.bld, v.glass, v.nBld = 0, 0, 0, 0, 0, 0, 0
	for _, t in TREES do
		local ok, d = seen(v, t.x, t.z)
		if ok then
			v.trees += TREE_COST[t.kind][band(d)]
			v.nTrees += 1
			if t.kind == "maple" then v.maples += 1 else v.pines += 1 end
		end
	end
	for _, b in B do
		local r = b.r
		if inRect(r, v.x, v.z) then -- standing on it (the club's terrace): about half of it is round the viewer
			v.bld += b.cap / 2
			v.nBld += 1
		else
			local any = false
			for _, c in { { r.x0, r.z0 }, { r.x1, r.z0 }, { r.x0, r.z1 }, { r.x1, r.z1 }, { mid(r) } } do
				if seen(v, c[1], c[2]) then any = true end
			end
			if any then
				v.bld += b.cap
				v.glass += b.glass
				v.nBld += 1
			end
		end
	end
	v.fixed = ALLOW.small + ALLOW.ground + v.players * ALLOW.player + v.towns * ALLOW.townsperson
	v.total = v.trees + v.bld + v.fixed
end

----------------------------------------------------------------------------------------------------
-- 9. Checks
----------------------------------------------------------------------------------------------------
print("Cedarbrook's overhead plan (approved by Julie, 2026-12-28)")
print("")
-- 9.1 The land
local townArea, wbArea, resArea = area(TOWN), area(WESTBRIDGE), area(RESERVE)
local freeArea = 0
for _, f in FREE do freeArea += area(f.r) end
print(string.format("1. The land: the reserve %s x %s = %s square studs. The town (inside its ring road) %s x %s = %s, %d%% of",
	n0(RESERVE.x1 - RESERVE.x0), n0(RESERVE.z1 - RESERVE.z0), n0(resArea), n0(TOWN.x1 - TOWN.x0), n0(TOWN.z1 - TOWN.z0), n0(townArea), floor(100 * townArea / resArea + 0.5)))
print(string.format("   the reserve; Westbridge's town is %s x %s = %s, so Cedarbrook's is %d%% of it (%d%% leaving the lake out).",
	n0(WESTBRIDGE.x1 - WESTBRIDGE.x0), n0(WESTBRIDGE.z1 - WESTBRIDGE.z0), n0(wbArea), floor(100 * townArea / wbArea + 0.5), floor(100 * (townArea - LAKE_AREA) / wbArea + 0.5)))
print(string.format("   Kept free: %s (%d%% of the reserve): the east %s x %s, the south %s x %s, the north edge %s deep. The west green, %s wide,",
	n0(freeArea), floor(100 * freeArea / resArea + 0.5), n0(FREE[1].r.x1 - FREE[1].r.x0), n0(FREE[1].r.z1 - FREE[1].r.z0), n0(FREE[2].r.x1 - FREE[2].r.x0), n0(FREE[2].r.z1 - FREE[2].r.z0), n0(FREE[3].r.z1 - FREE[3].r.z0), n0(WEST_GREEN.x1 - WEST_GREEN.x0)))
print("   is the way in. The farmland west of x 760 has only the roads and the trail on it.")
check(inside(TOWN, RESERVE) and inside(WEST_GREEN, RESERVE), "the town and the west green are inside the reserve")
check(townArea < wbArea, "the town is smaller than Westbridge's")
check(freeArea >= 0.45 * resArea, "at least 45% of the reserve is kept free")
for _, s in STREETS do if s.own then check(inside(s.r, TOWN), s.name .. " is inside the town") end end
for _, b in B do check(inside(b.r, TOWN), b.name .. " is inside the town") end
for _, l in LOTS do check(inside(l.r, TOWN), "lot " .. l.id .. " is inside the town") end
for _, f in FARM do
	for _, b in B do check(gap(b.r, f.r) > 0, b.name .. " stays off " .. f.name) end
	for _, t in TREES do check(not inRect(f.r, t.x, t.z, 7), "no tree on " .. f.name) end
end
local fb = 0
for _, f in FREE do
	for _, b in B do if gap(b.r, f.r) < 0 then fb += 1 end end
end
check(fb == 0, "no building on the free land")

-- 9.2 The lake and the course
print("")
print(string.format("2. Cedar Lake: %s long (the quay at z %s to the south end at %s) and %s across at its widest; %s square studs of",
	n0(LAKE.tip - LAKE.quay), n0(LAKE.quay), n0(LAKE.tip), n0(2 * LAKE.a), n0(LAKE_AREA)))
print(string.format("   water; its edge %s long. The course (provisional, Gameplay to confirm): %d lanes of %d, %d clear each side,",
	n0(LAKE_EDGE), COURSE.lanes, COURSE.lane, COURSE.side))
print(string.format("   %s wide; %s long from the start (z %s) to the finish (z %s); %d to line up behind the start; %d to slow",
	n0(COURSE.width), n0(COURSE.length), n0(COURSE.start), n0(COURSE.finish), COURSE.lineup, COURSE.runout))
print("   down after the finish, ending at the club's docks.")
local least = { course = math.huge, lineup = math.huge, runout = math.huge, point = math.huge }
for z = COURSE.finish, COURSE.start, 2 do least.course = min(least.course, LAKE.cx - COURSE.width / 2 - westX(z), eastX(z) - (LAKE.cx + COURSE.width / 2)) end
for z = COURSE.start, COURSE.lineupEnd, 2 do least.lineup = min(least.lineup, LAKE.cx - (LANES_HALF + 10) - westX(z), eastX(z) - (LAKE.cx + LANES_HALF + 10)) end
for z = COURSE.runoutEnd, COURSE.finish, 2 do least.runout = min(least.runout, LAKE.cx - (LANES_HALF + 20) - westX(z), eastX(z) - (LAKE.cx + LANES_HALF + 20)) end
for z = POINT.z - 120, POINT.z + 120, 2 do least.point = min(least.point, eastX(z) - (LAKE.cx + COURSE.width / 2)) end
print(string.format("   The shore stands at least %s outside the course's clear water, %s outside the line-up (the lanes plus 10 each side) and",
	f1(least.course), f1(least.lineup)))
print(string.format("   %s outside the run-out (the lanes plus 20). Stillwater Point reaches %d into the lake and stays %s clear of it. Beyond the",
	f1(least.runout), POINT.depth, f1(least.point)))
print(string.format("   line-up the lake goes on %s to its south end. The lake is sized to the course: a longer or shorter one moves its",
	n0(LAKE.tip - COURSE.lineupEnd)))
print(string.format("   south end, and the town's south half, by the same. At the Westbridge boat's 9 studs a second, %s takes %d s.", n0(COURSE.length), floor(COURSE.length / 9 + 0.5)))
check(least.course >= 0, "the course's clear water is inside the lake")
check(least.lineup >= 0, "the line-up is inside the lake")
check(least.runout >= 0, "the run-out is inside the lake")
check(least.point >= 20, "Stillwater Point stays 20 clear of the course")
check(LAKE.tip - COURSE.lineupEnd >= 15, "water beyond the line-up")
for _, d in DOCKS do check(abs(d.z1 - COURSE.runoutEnd) < 1e-6 and d.x0 >= APRON.x0 and d.x1 <= APRON.x1, "a dock ends at the run-out's end, off the apron") end
check(westX(LAKE.quay) <= APRON.x0 and eastX(LAKE.quay) >= APRON.x1, "the quay is at least as wide as the apron")
check(inRect(R(westX(COURSE.start) - 30, COURSE.start - 10, westX(COURSE.start) + 30, COURSE.start + 10), START_DOCK.x0, START_DOCK.z0), "the starter's platform is at the start line")

-- 9.3 Buildings: room between them, from the roads, the lake and the trail
print("")
local minB, minBwhat = math.huge, ""
for i = 1, #B do
	for j = i + 1, #B do
		local a, b = B[i], B[j]
		if not (a.id:sub(1, 2) == "TH" and b.id:sub(1, 2) == "TH") then
			local g = gap(a.r, b.r)
			if g < minB then minB, minBwhat = g, a.name .. " and " .. b.name end
			check(g >= 16, a.name .. " and " .. b.name .. " stand 16 apart (" .. f1(g) .. ")")
		end
	end
end
local minRoad, minRoadWhat = math.huge, ""
for _, b in B do
	for _, s in STREETS do
		local g = gap(b.r, s.r)
		if g < minRoad then minRoad, minRoadWhat = g, b.name .. " and " .. s.name end
		check(g >= 8, b.name .. " stands 8 back from " .. s.name .. " (" .. f1(g) .. ")")
	end
end
local minLake, minTrail, minTrailWhat = math.huge, math.huge, ""
for _, b in B do
	for _, c in { { b.r.x0, b.r.z0 }, { b.r.x1, b.r.z0 }, { b.r.x0, b.r.z1 }, { b.r.x1, b.r.z1 } } do
		minLake = min(minLake, toLine(SHORE, c[1], c[2], false))
	end
	-- the trail's edge to the building (sampled along the building's sides)
	local r = b.r
	for k = 0, 20 do
		local t = k / 20
		for _, p in { { r.x0 + t * (r.x1 - r.x0), r.z0 }, { r.x0 + t * (r.x1 - r.x0), r.z1 }, { r.x0, r.z0 + t * (r.z1 - r.z0) }, { r.x1, r.z0 + t * (r.z1 - r.z0) } } do
			local d = min(toLine(RING, p[1], p[2], true), toLine(TRAIL_IN, p[1], p[2], false), toLine(SPUR, p[1], p[2], false)) - TRAIL_W / 2
			if d < minTrail then minTrail, minTrailWhat = d, b.name end
		end
	end
	check(not inRect(R(LAKE.cx - LAKE.a, LAKE.quay, LAKE.cx + LAKE.a, LAKE.tip), mid(b.r)) or b == P[1], b.name .. " is not in the lake")
end
print(string.format("3. Room: buildings stand at least %s apart (%s), %s back from a street (%s),", f1(minB), minBwhat, f1(minRoad), minRoadWhat))
print(string.format("   %s from the water, and %s from a trail's edge (%s). The rules: 16, 8, 10 and 6.", f1(minLake), f1(minTrail), minTrailWhat))
check(minLake >= 10, "every building is 10 from the water")
check(minTrail >= 6, "every building is 6 from a trail's edge")
for _, l in LOTS do
	check(inside(l.house.r, l.r), l.house.name .. " is inside its lot " .. l.id)
	for _, s in STREETS do check(gap(l.r, s.r) >= -1e-6, "lot " .. l.id .. " stays off " .. s.name) end
	local d = math.huge
	for z = l.r.z0, l.r.z1, 2 do d = min(d, toLine(RING, if l.side == "west" then l.r.x1 else l.r.x0, z, true) - TRAIL_W / 2) end
	check(d >= 5.9, "lot " .. l.id .. " stays off the lake trail")
end
for i = 1, #LOTS do for j = i + 1, #LOTS do check(gap(LOTS[i].r, LOTS[j].r) >= -1e-6, "lots " .. LOTS[i].id .. " and " .. LOTS[j].id .. " don't overlap") end end
for _, k in CARPARKS do
	for _, r in (k.rows or { k.r }) do
		for _, b in B do check(gap(r, b.r) >= 0, "car park " .. k.id .. " stays off " .. b.name) end
		for _, l in LOTS do check(gap(r, l.r) >= 0, "car park " .. k.id .. " stays off lot " .. l.id) end
		check(toLine(RING, mid(r)) > 20, "car park " .. k.id .. " is off the lake trail")
	end
end
for _, g in GROUND do
	if g.kind == "free" or g.id == "plaza" or g.id == "courtyard" or g.id == "terrace" then
		for _, b in B do if not (g.id == "plaza" and (b.id == "P7" or b.id == "P8")) and not (g.id == "terrace" and b.id == "P5") then check(gap(g.r, b.r) >= 0, g.name .. " stays off " .. b.name) end end
	end
end

-- 9.4 Streets, junctions and crossings
print("")
local minJ, minJwhat = math.huge, ""
for i = 1, #JUNCTIONS do
	for j = i + 1, #JUNCTIONS do
		local a, b = JUNCTIONS[i], JUNCTIONS[j]
		if a.x == b.x or a.z == b.z then
			local d = dist(a.x, a.z, b.x, b.z)
			if d < minJ then minJ, minJwhat = d, a.id .. " and " .. b.id end
		end
	end
end
local roadLen = 0
for _, s in STREETS do if s.own then roadLen += max(s.r.x1 - s.r.x0, s.r.z1 - s.r.z0) end end
roadLen += 1572 - 844 -- Cedarbrook Road's stretch along the town's south side
print(string.format("4. Streets: %s of Cedarbrook's own (the ring, the cross road, two lake roads and Cedarbrook Road's town stretch).", n0(roadLen)))
print(string.format("   %d junctions; the closest two on one road are %s apart (%s). J1, where the connector meets Cedarbrook Road, is",
	#JUNCTIONS, n0(minJ), minJwhat))
print(string.format("   %s from the way in (J2), so a car waiting at one never blocks the other; its corners are rounded to 30 for the 53-ft",
	n0(JUNCTIONS[2].x - JUNCTIONS[1].x)))
print("   highway rig, the town's to 20 for box trucks and vans. Highway rigs stay on the connector and Cedarbrook Road.")
check(minJ >= 100, "junctions on one road stand 100 apart")
check(JUNCTIONS[2].x - JUNCTIONS[1].x >= 100, "the way in stands 100 from the connector's junction")
-- every place a trail crosses a street is a listed crossing
local trailLines = { { pts = TRAIL_IN, name = "the trail in" }, { pts = SPUR, name = "the spur" } }
local found = {}
for _, tl in trailLines do
	for _, s in STREETS do
		local l = lengthIn(tl.pts, s.r)
		if l > 0.5 then
			local ok = false
			for _, c in CROSSINGS do if c.road == s.id then ok = true; found[c.id] = true end end
			check(ok, tl.name .. " crosses " .. s.name .. " only at a listed crossing")
		end
	end
end
local ringOnRoad = 0
for _, s in STREETS do ringOnRoad += lengthIn((function() local p = table.clone(RING); table.insert(p, RING[1]); return p end)(), s.r) end
check(ringOnRoad < 0.5, "the lake trail never crosses a street (" .. f1(ringOnRoad) .. ")")
for _, c in CROSSINGS do check(found[c.id] == true, c.id .. " is where a trail meets " .. STREET[c.road].name) end
-- the creek passes under the two roads it meets, at their bridges, and nowhere else
for _, s in STREETS do
	local l = lengthIn(CREEK, s.r)
	if l > 0.5 then
		local ok = false
		for _, br in BRIDGES do if br.road == s.id then ok = true end end
		check(ok, "Maple Creek passes " .. s.name .. " under a bridge")
	end
end
local creekTrail = math.huge
for _, p in CREEK do if p[1] < JOIN_X - 30 then creekTrail = min(creekTrail, abs(p[2] - TRAIL_Z) - CREEK_HALF - TRAIL_W / 2) end end
check(creekTrail >= 6, "the trail stays 6 from the creek's bank (" .. f1(creekTrail) .. ")")
local creekLen = plen(CREEK)
print(string.format("   Crossings: %d where a trail crosses a street (lights on a button at the connector), and zebras on every junction's legs.", #CROSSINGS))
print(string.format("   Maple Creek runs on %s from x 700 to the lake, under the connector and the ring road (bridges B1, B2); the trail keeps", n0(creekLen)))
print(string.format("   %s from its bank.", f1(creekTrail)))

-- 9.5 The trail and how far apart things stand
print("")
local trailInLen = plen(TRAIL_IN)
print(string.format("5. The lake trail is %s round (%d s by bike, %d s on foot); the trail in from Westbridge's Loop is %s to it, and", n0(RING_LEN), floor(RING_LEN / SPEED.bike + 0.5), floor(RING_LEN / SPEED.walk + 0.5), n0(trailInLen)))
print(string.format("   the spur down the middle %s.", n0(plen(SPUR))))
local function walkTo(name, ax, az, bx, bz, how)
	-- by street: along the axes (the town's grid)
	local d = abs(ax - bx) + abs(az - bz)
	print(string.format("   %-58s %5s studs, %3d s %s", name, n0(d), floor(d / SPEED[how] + 0.5), (if how == "car" then "by car" elseif how == "bike" then "by bike" else "on foot")))
	return d
end
walkTo("Cedarbrook Road at x 760 to the Rowing Club's car park", 760, 0, 1180, -1280, "car")
walkTo("Cedarbrook Road at x 760 to the Waterfront's car park", 760, 0, 876, -540, "car")
walkTo("Cedarbrook Road at x 760 to the Town Center", 760, 0, 1308, -16, "car")
walkTo("Cedar Heights' condos to the Waterfront block", 936, -110, 936, -470, "walk")
walkTo("The Town Center to the race start, by the spur", 1252, -184, 1180, RING_SOUTH, "walk")
print(string.format("   %-58s %5s studs, %3d s by bike", "The trail from the Loop (x 580) to the lake", n0(trailInLen), floor(trailInLen / SPEED.bike + 0.5)))
local clubByTrail = trailInLen + RING_LEN / 2
print(string.format("   %-58s %5s studs, %3d s by bike", "The trail from the Loop to the Rowing Club (half the ring)", n0(clubByTrail), floor(clubByTrail / SPEED.bike + 0.5)))
for _, l in LOTS do
	local x, z = mid(l.house.r)
	l.toLake = toLine(SHORE, x, z, false)
end
local lakeMin, lakeMax = math.huge, 0
for _, l in LOTS do lakeMin, lakeMax = min(lakeMin, l.toLake), max(lakeMax, l.toLake) end
print(string.format("   The lake-side homes stand %s to %s from the water (each house's middle).", n0(lakeMin), n0(lakeMax)))
local function lotRange(prefix)
	local wmin, wmax, dmin, dmax, amin, amax = math.huge, 0, math.huge, 0, math.huge, 0
	for _, l in LOTS do
		if string.sub(l.id, 1, 1) == prefix then
			local w, d = l.r.z1 - l.r.z0, l.r.x1 - l.r.x0 -- along the street, and back from it
			wmin, wmax, dmin, dmax = min(wmin, w), max(wmax, w), min(dmin, d), max(dmax, d)
			amin, amax = min(amin, area(l.r)), max(amax, area(l.r))
		end
	end
	local function rg(a, b) return if abs(a - b) < 1 then n0(a) else n0(a) .. " to " .. n0(b) end
	return string.format("%s wide, %s deep, %s to %s square studs", rg(wmin, wmax), rg(dmin, dmax), n0(amin), n0(amax))
end
LOT_TEXT = { R = lotRange("R"), S = lotRange("S"), G = lotRange("G") }
print("   Lots: The Reserve " .. LOT_TEXT.R .. "; Stillwater Point " .. LOT_TEXT.S .. "; Cedar Grove " .. LOT_TEXT.G .. ".")

-- 9.6 Homes, places, parking, docks
print("")
local homes, plans = 0, {}
for _, b in B do
	homes += b.homes or 0
	if b.plan then for p in string.gmatch(b.plan, "%a") do plans[p] = true end end
end
local nPlans = 0
for _ in plans do nPlans += 1 end
local nPlaces = 0
for i = 1, 9 do if P[i] or i == 3 or i == 6 then nPlaces += 1 end end
local totalBays = 0
for _, k in CARPARKS do k.bays = bays(k); totalBays += k.bays end
print(string.format("6. Homes: %d in %d floor plans. Places: %d. Parking: %d spaces in %d car parks, besides the homes' own drives.", homes, nPlans, nPlaces, totalBays, #CARPARKS))
for _, k in CARPARKS do print(string.format("     %s %-26s %3d", k.id, k.name, k.bays)) end
print(string.format("   Docks: the club's 3 (8 x 40); a public dock and viewing deck on the Waterfront (%s x 8, deck 12 x 16); the starter's", n0(PUBLIC_DOCK.x1 - PUBLIC_DOCK.x0)))
print("   platform at the start line.")
print("   Where each building stands (x, z, size, storeys):")
for _, b in B do
	print(string.format("     %-4s %-30s x %5s to %5s, z %6s to %6s, %3s x %3s, %d", b.id, b.name, n0(b.r.x0), n0(b.r.x1), n0(b.r.z0), n0(b.r.z1), n0(b.r.x1 - b.r.x0), n0(b.r.z1 - b.r.z0), b.storeys))
end
print(string.format("   The starter's platform x %s to %s; the public dock x %s to %s at z -724 to -716; the trail in meets the ring at x %s;", n0(START_DOCK.x0), n0(START_DOCK.x1), n0(PUBLIC_DOCK.x0), n0(PUBLIC_DOCK.x1), n0(JOIN_X)))
print(string.format("   the creek meets the lake at (%s, %s); the ring's south end is at z %s.", n0(CREEK_MOUTH[1]), n0(CREEK_MOUTH[2]), n0(RING_SOUTH)))
check(homes == 24, "24 homes")
check(nPlans == 8, "8 floor plans")
check(nPlaces == 9, "9 places")
check(least.course >= 0 and PUBLIC_DOCK.x1 + 12 <= LAKE.cx - COURSE.width / 2 - 20, "the public dock and its deck stay 20 clear of the course")
check(START_DOCK.x1 <= LAKE.cx - COURSE.width / 2, "the starter's platform stays outside the course")
check(P[1].glass > 0 and APRON.z1 == LAKE.quay, "the apron meets the water at the quay")

-- 9.7 Trees and the views
print("")
local nMaple, nPine, byWhere = 0, 0, {}
for _, t in TREES do
	if t.kind == "maple" then nMaple += 1 else nPine += 1 end
	byWhere[t.where] = (byWhere[t.where] or 0) + 1
end
print(string.format("7. Trees: %d (%d maples, %d pines): shore %d, avenue %d, home lots %d, parks %d, west green %d, corners %d.",
	#TREES, nMaple, nPine, byWhere.shore or 0, byWhere.avenue or 0, byWhere.lots or 0, byWhere.parks or 0, byWhere["west green"] or 0, byWhere.corners or 0))
for i = 1, #TREES do
	for j = i + 1, #TREES do
		local a, b = TREES[i], TREES[j]
		check(dist(a.x, a.z, b.x, b.z) >= 8, string.format("trees at (%d, %d) and (%d, %d) stand 8 apart", a.x, a.z, b.x, b.z))
	end
	local t = TREES[i]
	check(not blocked(t.x, t.z, 3), string.format("the tree at (%d, %d) is off the streets, buildings and car parks", t.x, t.z))
	check(toLine(SHORE, t.x, t.z, false) >= 6 or t.where == "lots", string.format("the tree at (%d, %d) is 6 from the water", t.x, t.z))
	check(min(toLine(RING, t.x, t.z, true), toLine(TRAIL_IN, t.x, t.z, false), toLine(SPUR, t.x, t.z, false)) >= TRAIL_W / 2 + 4, string.format("the tree at (%d, %d) is off the trail", t.x, t.z))
end
print(string.format("   The busiest views, counted from the plan against a limit of %s (field of view %d across):", n0(LIMIT), FOV))
for _, v in VIEWS do
	print(string.format("   %s %-60s %s", v.id, v.name, n0(v.total)))
	print(string.format("        trees %s (%d: %d maples, %d pines), buildings' outsides %s (%d), small things %s, ground and water %s,",
		n0(v.trees), v.nTrees, v.maples, v.pines, n0(v.bld), v.nBld, n0(ALLOW.small), n0(ALLOW.ground)))
	print(string.format("        %d players %s, %d townspeople %s; glass in view %s square studs", v.players, n0(v.players * ALLOW.player), v.towns, n0(v.towns * ALLOW.townsperson), n0(v.glass)))
	check(v.total <= LIMIT, v.id .. " stays under the limit (" .. n0(v.total) .. ")")
end
local bldCaps = 0
for _, b in B do bldCaps += b.cap end
print(string.format("   The buildings' caps add up to %s; the trees to %s seen from close up (%s beyond 500).", n0(bldCaps),
	n0((function() local s = 0; for _, t in TREES do s += TREE_COST[t.kind][1] end; return s end)()),
	n0((function() local s = 0; for _, t in TREES do s += TREE_COST[t.kind][3] end; return s end)())))
print(string.format("   Water: one surface of %s square studs; drawn opaque, as deep water looks, with only a 10-stud see-through edge", n0(LAKE_AREA)))
print(string.format("   (%s square studs) the glass would stack with.", n0(10 * LAKE_EDGE)))

----------------------------------------------------------------------------------------------------
-- 10. The picture
----------------------------------------------------------------------------------------------------
local S = 0.6
local MX0, MZ0, MX1, MZ1 = 560, -1400, 2030, 330
local OX, OY = 24, 92
local function px(x) return OX + (x - MX0) * S end
local function py(z) return OY + (z - MZ0) * S end
local MAP_W, MAP_H = (MX1 - MX0) * S, (MZ1 - MZ0) * S
local PX = OX + MAP_W + 26
local WPX, HPX = floor(PX + 470), floor(OY + MAP_H + 36)
local out = {}
local function add(s) table.insert(out, s) end
local function esc(s) return (string.gsub(string.gsub(string.gsub(tostring(s), "&", "&amp;"), "<", "&lt;"), ">", "&gt;")) end
local function rect(r, fill, extra)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(px(r.x0)), f1(py(r.z0)), f1((r.x1 - r.x0) * S), f1((r.z1 - r.z0) * S), fill, extra or ""))
end
local function poly(pts, fill, extra)
	local t = {}
	for _, p in pts do table.insert(t, f1(px(p[1])) .. "," .. f1(py(p[2]))) end
	add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
end
local function line(pts, stroke, w, extra)
	local t = {}
	for _, p in pts do table.insert(t, f1(px(p[1])) .. "," .. f1(py(p[2]))) end
	add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, f1(w), extra or ""))
end
local function circle(x, z, r, fill, extra) add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" %s/>', f1(px(x)), f1(py(z)), f1(r * S), fill, extra or "")) end
local function textAt(x, y, s, size, extra) add(string.format('<text x="%s" y="%s" font-size="%s" %s>%s</text>', f1(x), f1(y), size, extra or "", esc(s))) end
local function label(x, z, s, size, extra) textAt(px(x), py(z), s, size, 'paint-order="stroke" stroke="#ffffff" stroke-width="3" stroke-opacity="0.85" ' .. (extra or "")) end

local C = {
	outside = "#eceee6", reserve = "#e1e9d2", town = "#d7e5c0", green = "#cfe1b5", lot = "#d2e6b3", park = "#bfdb9d",
	farm = "#f1e7c2", free = "#e9efdc", walk = "#dcd8cf", road = "#8e9196", water = "#8cc4d8", waterEdge = "#5d9fb8",
	trail = "#b0613f", creek = "#8cc4d8", bank = "#b9d3a1", stone = "#d9d2c2", dock = "#b49b76", parking = "#b8bbbf",
	place = "#9b7f66", shop = "#c9a77c", home = "#f4efe4", mixed = "#d9b98c", courts = "#5f9a6e", maple = "#6f9a4c", pine = "#3c6a3a",
	view = "#c0392b", ink = "#2d3436", grey = "#636e72", ask = "#2d6cdf",
}
add('<defs><pattern id="hatch" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="' .. C.farm .. '"/><line x1="0" y1="0" x2="0" y2="8" stroke="#d9c98f" stroke-width="2"/></pattern>'
	.. '<pattern id="freeh" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(-45)"><rect width="10" height="10" fill="' .. C.free .. '"/><line x1="0" y1="0" x2="0" y2="10" stroke="#d3dcc2" stroke-width="1.5"/></pattern>'
	.. '<clipPath id="map"><rect x="' .. OX .. '" y="' .. OY .. '" width="' .. f1(MAP_W) .. '" height="' .. f1(MAP_H) .. '"/></clipPath></defs>')
textAt(OX, 34, "Cedarbrook: the overhead plan, to scale", 24, 'font-weight="700" fill="' .. C.ink .. '"')
textAt(OX, 58, "APPROVED by Julie, 2026-12-28, as drawn. On paper until Westbridge is finished. Julie's approved layout, drawn to the land, with the review's places, the 24 homes,", 12.5, 'fill="' .. C.grey .. '"')
textAt(OX, 76, "the road and the trail from Westbridge's side, the race course (its length provisional until Gameplay's answer) and a triangle count for the busiest views.", 12.5, 'fill="' .. C.grey .. '"')

add('<g clip-path="url(#map)">')
rect(R(MX0, MZ0, MX1, MZ1), C.outside)
rect(RESERVE, C.reserve)
for _, f in FARM do rect(f.r, "url(#hatch)") end
for _, f in FREE do rect(f.r, "url(#freeh)", 'stroke="#8a9c6e" stroke-width="1.2" stroke-dasharray="7 5"') end
rect(TOWN, C.town)
rect(WEST_GREEN, C.green)
rect(LOOP, C.road)
-- Maple Creek: today's part (to x 700) and the suggested part on into the lake
local creekOld = {}
for x = MX0, 700, 10 do table.insert(creekOld, { x, -357 + 3 * sin(0.0158 * x + 0.9) }) end
line(creekOld, C.bank, 2 * CREEK_HALF * S + 4, 'opacity="0.7"')
line(creekOld, C.creek, 2 * (CREEK_HALF - 4) * S, 'opacity="0.7"')
line(CREEK, C.bank, 2 * CREEK_HALF * S + 4)
-- lots and green ground
for _, l in LOTS do rect(l.r, C.lot, 'stroke="#8aa06a" stroke-width="0.8" stroke-dasharray="4 3"') end
for _, g in GROUND do
	if g.kind == "park" then rect(g.r, C.park)
	elseif g.kind == "free" then rect(g.r, "url(#freeh)", 'stroke="#8a9c6e" stroke-width="1" stroke-dasharray="5 4"')
	end
end
-- streets: sidewalks, then asphalt, then the centre lines
for _, s in STREETS do if s.walk > 0 then rect(s.r, C.walk) end end
for _, s in STREETS do if s.head then circle(s.head[1], s.head[2], s.head[3], C.walk) end end
for _, s in STREETS do
	local r = s.r
	local a = if s.axis == "x" then R(r.x0, r.z0 + s.walk, r.x1, r.z1 - s.walk) else R(r.x0 + s.walk, r.z0, r.x1 - s.walk, r.z1)
	rect(a, C.road)
	if s.head then circle(s.head[1], s.head[2], s.head[3] - WALK, C.road) end
end
for _, s in STREETS do
	local r = s.r
	local cx, cz = mid(r)
	if s.axis == "x" then line({ { r.x0 + 8, cz }, { r.x1 - 8, cz } }, "#f4f1e8", 1, 'stroke-dasharray="6 6"')
	else line({ { cx, r.z0 + 8 }, { cx, r.z1 - 8 } }, "#f4f1e8", 1, 'stroke-dasharray="6 6"') end
end
-- bridges over the creek
for _, br in BRIDGES do
	local zc = creekZ((br.x0 + br.x1) / 2)
	rect(R(br.x0 - 2, zc - CREEK_HALF - 3, br.x1 + 2, zc + CREEK_HALF + 3), "#c9c3b5", 'stroke="#6d6a62" stroke-width="1"')
	rect(R(br.x0, zc - CREEK_HALF, br.x1, zc + CREEK_HALF), C.road)
end
line(CREEK, C.creek, 2 * (CREEK_HALF - 4) * S)
-- the lake, the quay, the course
poly(SHORE, C.water, 'stroke="' .. C.waterEdge .. '" stroke-width="1.4"')
line({ { westX(LAKE.quay), LAKE.quay }, { eastX(LAKE.quay), LAKE.quay } }, "#8f8676", 2)
rect(R(LAKE.cx - COURSE.width / 2, COURSE.finish, LAKE.cx + COURSE.width / 2, COURSE.start), "#ffffff", 'fill-opacity="0.10" stroke="#ffffff" stroke-opacity="0.7" stroke-width="1" stroke-dasharray="3 4"')
rect(R(LAKE.cx - LANES_HALF - 10, COURSE.start, LAKE.cx + LANES_HALF + 10, COURSE.lineupEnd), "#ffffff", 'fill-opacity="0.06" stroke="#ffffff" stroke-opacity="0.6" stroke-width="0.8" stroke-dasharray="2 3"')
rect(R(LAKE.cx - LANES_HALF - 20, COURSE.runoutEnd, LAKE.cx + LANES_HALF + 20, COURSE.finish), "#ffffff", 'fill-opacity="0.06" stroke="#ffffff" stroke-opacity="0.6" stroke-width="0.8" stroke-dasharray="2 3"')
for k = 0, COURSE.lanes do
	local x = LAKE.cx - LANES_HALF + k * COURSE.lane
	line({ { x, COURSE.finish }, { x, COURSE.start } }, "#ffffff", 0.9, 'stroke-dasharray="5 6" opacity="0.9"')
	for z = COURSE.finish, COURSE.start, 50 do circle(x, z, 1.6, "#e74c3c") end
end
line({ { LAKE.cx - LANES_HALF, COURSE.finish }, { LAKE.cx + LANES_HALF, COURSE.finish } }, "#ffffff", 2.4)
line({ { LAKE.cx - LANES_HALF, COURSE.start }, { LAKE.cx + LANES_HALF, COURSE.start } }, "#ffffff", 2.4)
for k = 1, COURSE.lanes do label(LAKE.cx - LANES_HALF + (k - 0.5) * COURSE.lane - 2.5, COURSE.start + 16, tostring(k), 10, 'fill="#1f5f78" font-weight="700"') end
label(LAKE.cx - 23, COURSE.finish + 14, "FINISH", 10, 'fill="#1f5f78" font-weight="700"')
label(LAKE.cx - 18, COURSE.start - 6, "START", 10, 'fill="#1f5f78" font-weight="700"')
label(LAKE.cx - 44, -720, "CEDAR LAKE", 15, 'fill="#1f5f78" font-weight="700"')
label(LAKE.cx - 52, -698, "four lanes of 30, 600 long", 10.5, 'fill="#1f5f78"')
label(LAKE.cx - 47, -684, "(provisional: Gameplay)", 10.5, 'fill="#1f5f78"')
-- the club: apron, docks, building
rect(APRON, C.stone, 'stroke="#8f8676" stroke-width="0.8"')
for _, d in DOCKS do rect(d, C.dock, 'stroke="#6d5a3e" stroke-width="0.6"') end
rect(PUBLIC_DOCK, C.dock, 'stroke="#6d5a3e" stroke-width="0.6"')
rect(VIEW_DECK, C.dock, 'stroke="#6d5a3e" stroke-width="0.6"')
rect(START_DOCK, C.dock, 'stroke="#6d5a3e" stroke-width="0.6"')
for _, g in GROUND do if g.kind == "paved" or g.kind == "drive" then rect(g.r, if g.kind == "drive" then C.road else C.stone) end end
-- car parks
for _, k in CARPARKS do
	for _, r in (k.rows or { k.r }) do
		rect(r, C.parking, 'stroke="#8b8f94" stroke-width="0.6"')
		if k.rows then
			for x = r.x0 + 10, r.x1 - 1, 10 do line({ { x, r.z0 }, { x, r.z1 } }, "#ffffff", 0.6) end
		elseif k.along == "x" then
			for x = r.x0 + 10, r.x1 - 1, 10 do
				line({ { x, r.z0 }, { x, r.z0 + 18 } }, "#ffffff", 0.6)
				line({ { x, r.z1 - 18 }, { x, r.z1 } }, "#ffffff", 0.6)
			end
		else
			for z = r.z0 + 10, r.z1 - 1, 10 do
				line({ { r.x0, z }, { r.x0 + 18, z } }, "#ffffff", 0.6)
				line({ { r.x1 - 18, z }, { r.x1, z } }, "#ffffff", 0.6)
			end
		end
	end
end
-- the trails
line((function() local p = table.clone(RING); table.insert(p, RING[1]); return p end)(), C.trail, TRAIL_W * S)
line(TRAIL_IN, C.trail, TRAIL_W * S)
line(SPUR, C.trail, TRAIL_W * S)
-- crossings
for _, c in CROSSINGS do
	local s = STREET[c.road]
	local r = s.r
	local zr = if s.axis == "z" then R(r.x0, c.z - TRAIL_W / 2, r.x1, c.z + TRAIL_W / 2) else R(c.x - TRAIL_W / 2, r.z0, c.x + TRAIL_W / 2, r.z1)
	rect(zr, "#ffffff", 'stroke="#2d3436" stroke-width="0.6"')
	if s.axis == "z" then
		for x = zr.x0 + 2, zr.x1 - 1, 4 do line({ { x, zr.z0 + 0.8 }, { x, zr.z1 - 0.8 } }, "#2d3436", 1.1) end
	else
		for z = zr.z0 + 2, zr.z1 - 1, 4 do line({ { zr.x0 + 0.8, z }, { zr.x1 - 0.8, z } }, "#2d3436", 1.1) end
	end
end
-- buildings
for _, b in B do
	local fill = if b.kind == "place" then C.place elseif b.kind == "mixed" then C.mixed elseif b.kind == "courts" then C.courts else C.home
	rect(b.r, fill, 'stroke="#3d3d3d" stroke-width="0.9"')
end
for _, b in B do
	if b.kind == "courts" then
		local r = b.r
		local cx = (r.x0 + r.x1) / 2
		for _, x0 in { r.x0 + 8, cx + 4 } do rect(R(x0, r.z0 + 20, x0 + 49, r.z1 - 20), "#4f8a5f", 'stroke="#ffffff" stroke-width="0.8"') end
	end
end
for _, part in { CLUB.wing } do rect(part, "#86694f", 'stroke="#3d3d3d" stroke-width="0.6"') end
for k = 1, 3 do local x = CLUB.boathouse.x0 + k * 28.5; line({ { x, CLUB.r and CLUB.z0 or CLUB.z0 }, { x, CLUB.z1 } }, "#5c4a39", 0.6) end
rect(WF_BLOCK.lobby, "#c4a578")
-- driveways
for _, l in LOTS do
	local h = l.house.r
	local _, zc = mid(h)
	if l.side == "west" then rect(R(876, zc - 5, h.x0, zc + 5), C.walk) else rect(R(h.x1, zc - 5, 1540, zc + 5), C.walk) end
end
for i = 0, 3 do rect(R(1007 + 26 * i, -254, 1019 + 26 * i, -240), C.walk) end
-- trees
for _, t in TREES do
	if t.kind == "maple" then circle(t.x, t.z, 7, C.maple, 'stroke="#3f5f2a" stroke-width="0.8" fill-opacity="0.92"')
	else circle(t.x, t.z, 5.5, C.pine, 'stroke="#203b1f" stroke-width="0.8" fill-opacity="0.95"') end
end
-- the views
for _, v in VIEWS do
	local a = math.atan2(v.dz, v.dx)
	local r = 62
	local pts = { { v.x, v.z } }
	for k = -6, 6 do
		local t = a + rad(FOV / 2) * k / 6
		table.insert(pts, { v.x + r * cos(t), v.z + r * sin(t) })
	end
	poly(pts, C.view, 'fill-opacity="0.13" stroke="' .. C.view .. '" stroke-width="0.9" stroke-opacity="0.7"')
	circle(v.x, v.z, 4, C.view, 'stroke="#ffffff" stroke-width="1"')
	label(v.x + 6 * (if v.dx ~= 0 then -v.dx else 1) + (if v.dx < 0 then 2 else 0), v.z + (if v.dz ~= 0 then -v.dz * 10 else -8), v.id, 11, 'fill="' .. C.view .. '" font-weight="700"')
end
-- junction and crossing tags
for _, j in JUNCTIONS do
	if j.id ~= "J10" or true then label(j.x + 18, j.z - 20, j.id, 9.5, 'fill="#4b4b4b"') end
end
for _, c in CROSSINGS do label(c.x + 10, c.z - 12, c.id, 9.5, 'fill="#1d1d1d" font-weight="700"') end
for _, br in BRIDGES do label(br.x0 - 2, creekZ(br.x0) + 34, br.id, 9.5, 'fill="#4b4b4b"') end
-- place numbers
local function tag(x, z, n)
	circle(x, z, 9, "#ffffff", 'stroke="#2d3436" stroke-width="1.2"')
	add(string.format('<text x="%s" y="%s" font-size="10.5" font-weight="700" text-anchor="middle" fill="#2d3436">%d</text>', f1(px(x)), f1(py(z) + 3.6), n))
end
tag(1123, -1176, 1)
local function tagR(r, n) local x, z = mid(r); tag(x, z, n) end
tagR(P[2].r, 2); tag(959, -540, 3); tagR(P[4].r, 4); tagR(P[5].r, 5); tag(959, -493, 6)
tagR(P[7].r, 7); tagR(P[8].r, 8); tag(1461, -735, 9)
-- neighbourhood and other labels
local function hood(x, z, a, b)
	label(x, z, a, 12.5, 'font-weight="700" fill="#2f3e2c" letter-spacing="0.6"')
	if b then label(x, z + 21, b, 10.5, 'fill="#2f3e2c"') end
end
hood(884, -1296 + 46, "THE RESERVE", "2 mansions")
hood(1320, -1296 + 46, "STILLWATER POINT", "3 lake houses")
hood(1052, -1252, "ROWING CLUB", nil)
hood(882, -778, "THE WATERFRONT", nil)
label(882, -763, "shops and dining;", 10.5, 'fill="#2f3e2c"')
label(882, -750, "4 condos, 1 penthouse", 10.5, 'fill="#2f3e2c"')
hood(1582, -748, "RECREATION", nil)
label(1582, -727, "& WELLNESS", 12.5, 'font-weight="700" fill="#2f3e2c" letter-spacing="0.6"')
label(1582, -710, "Pilates, salon and spa,", 10.5, 'fill="#2f3e2c"')
label(1582, -697, "tennis courts", 10.5, 'fill="#2f3e2c"')
hood(1384, -400, "CEDAR GROVE", "4 executive homes")
hood(884, -38, "CEDAR HEIGHTS", nil)
label(1000, -170, "6 condos, 4 townhomes", 10.5, 'fill="#2f3e2c"')
hood(1206, -60, "TOWN CENTER", "business and work")
label(1410, -140, "kept for", 10, 'fill="#5d6b4b"'); label(1410, -126, "2 or 3 businesses", 10, 'fill="#5d6b4b"')
label(902, -420, "kept for 1 or 2 shops", 9.5, 'fill="#5d6b4b"')
label(884, -700, "park", 10, 'fill="#3f5f2a"')
label(1660, -470, "KEPT FREE", 16, 'font-weight="700" fill="#6f8257" letter-spacing="1"')
label(1660, -446, "east of the town: " .. n0(FREE[1].r.x1 - FREE[1].r.x0) .. " x " .. n0(FREE[1].r.z1 - FREE[1].r.z0), 10.5, 'fill="#6f8257"')
label(1660, -432, "open meadow; nothing planned", 10.5, 'fill="#6f8257"')
label(1040, 160, "KEPT FREE", 16, 'font-weight="700" fill="#6f8257" letter-spacing="1"')
label(1040, 184, "south of Cedarbrook Road: " .. n0(FREE[2].r.x1 - FREE[2].r.x0) .. " x " .. n0(FREE[2].r.z1 - FREE[2].r.z0), 10.5, 'fill="#6f8257"')
label(1040, 198, "(the place for a freight terminal, should one come)", 10.5, 'fill="#6f8257"')
label(604, -900, "FARMLAND", 11, 'font-weight="700" fill="#8f7d3c"')
label(604, -886, "kept free", 10, 'fill="#8f7d3c"')
label(604, 150, "FARMLAND (kept free)", 11, 'font-weight="700" fill="#8f7d3c"')
label(566, -40, "Cedarbrook Road", 10.5, 'fill="#3d3d3d" font-weight="600"')
label(566, -27, "to Maplewood", 9.5, 'fill="#3d3d3d"')
label(604, -526, "Eastgate Connector", 10.5, 'fill="#3d3d3d" font-weight="600"')
label(604, -476, "to Gateway Drive", 9.5, 'fill="#3d3d3d"')
add(string.format('<text x="%s" y="%s" font-size="10.5" fill="#3d3d3d" font-weight="600" transform="rotate(-90 %s %s)">Eastgate Connector</text>', f1(px(730)), f1(py(-250)), f1(px(730)), f1(py(-250))))
add(string.format('<text x="%s" y="%s" font-size="10" fill="#3d3d3d" transform="rotate(-90 %s %s)">Westbridge Loop</text>', f1(px(576)), f1(py(-640)), f1(px(576)), f1(py(-640))))
label(604, -300, "Maple Creek Trail", 10.5, 'fill="' .. C.trail .. '" font-weight="600"')
label(604, -382, "Maple Creek", 10, 'fill="#2f6f87"')
label(688, -398, "(today it ends at x 700)", 9, 'fill="#2f6f87"')
label(1036, -1280 - 22, "ring road", 9.5, 'fill="#3d3d3d"')
label(LAKE.cx + 100, -270 + 4, "lower cross road", 9.5, 'fill="#3d3d3d"')
label(1590, -1150, "ring road", 9.5, 'fill="#3d3d3d"')
label(1318, -902, "the point: a public lawn", 9.5, 'fill="#2f3e2c"')
label(WEST_GREEN.x0 + 2, -1240, "WEST", 9.5, 'font-weight="700" fill="#3f5f2a"')
label(WEST_GREEN.x0 + 2, -1227, "GREEN", 9.5, 'font-weight="700" fill="#3f5f2a"')
label(780, -64, "sign", 9, 'fill="#3d3d3d"')
rect(R(790, -50, 826, -44), "#6d5a3e")
-- coordinates along the edges
for x = 600, 2000, 200 do add(string.format('<text x="%s" y="%s" font-size="9" fill="#7f8c8d" text-anchor="middle">x %d</text>', f1(px(x)), f1(OY + MAP_H - 4), x)) end
for z = -1200, 200, 200 do add(string.format('<text x="%s" y="%s" font-size="9" fill="#7f8c8d">z %d</text>', f1(OX + 3), f1(py(z) + 3), z)) end
-- the reserve's outline
rect(RESERVE, "none", 'stroke="#55704a" stroke-width="1.6" stroke-dasharray="10 5"')
label(RESERVE.x0 + 6, RESERVE.z0 + 18, "the reserve, x 760 to 2,000, z -1,360 to 300", 10.5, 'fill="#55704a" font-weight="600"')
add('</g>')
add(string.format('<rect x="%d" y="%d" width="%s" height="%s" fill="none" stroke="#b2bec3" stroke-width="1"/>', OX, OY, f1(MAP_W), f1(MAP_H)))
-- scale bar and north
do
	local x0, y0 = px(1640), py(260)
	add(string.format('<rect x="%s" y="%s" width="%s" height="26" fill="#ffffff" fill-opacity="0.85"/>', f1(x0 - 6), f1(y0 - 16), f1(300 * S + 40)))
	for k = 0, 2 do
		add(string.format('<rect x="%s" y="%s" width="%s" height="5" fill="%s"/>', f1(x0 + k * 100 * S), f1(y0), f1(100 * S), if k % 2 == 0 then "#2d3436" else "#ffffff"))
	end
	add(string.format('<rect x="%s" y="%s" width="%s" height="5" fill="none" stroke="#2d3436" stroke-width="0.8"/>', f1(x0), f1(y0), f1(300 * S)))
	for k = 0, 3 do add(string.format('<text x="%s" y="%s" font-size="9" text-anchor="middle" fill="#2d3436">%d</text>', f1(x0 + k * 100 * S), f1(y0 - 3), k * 100)) end
	add(string.format('<text x="%s" y="%s" font-size="9" fill="#2d3436">studs</text>', f1(x0 + 300 * S + 6), f1(y0 + 6)))
	local nx, ny = px(1960), py(-1320)
	add(string.format('<path d="M%s %s l-7 18 l7 -5 l7 5 z" fill="#2d3436"/><text x="%s" y="%s" font-size="12" font-weight="700" text-anchor="middle" fill="#2d3436">N</text>', f1(nx), f1(ny), f1(nx), f1(ny + 32)))
end

-- The panel
local y = OY
local function ptext(s, size, extra, dy)
	textAt(PX, y + (size or 11.5), s, size or 11.5, extra or ('fill="' .. C.ink .. '"'))
	y += dy or ((size or 11.5) + 5)
end
local function head(s) y += 6; ptext(s, 13.5, 'font-weight="700" fill="' .. C.ink .. '"', 21) end
-- where it sits
head("Where it sits")
do
	local s, x0, z0 = 0.13, -700, -1440
	local function ix(x) return PX + (x - x0) * s end
	local function iz(z) return y + (z - z0) * s end
	local function ir(r, fill, extra) add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(ix(r.x0)), f1(iz(r.z0)), f1((r.x1 - r.x0) * s), f1((r.z1 - r.z0) * s), fill, extra or "")) end
	ir(R(-700, -1440, 2060, 330), "#f4f5f0", 'stroke="#d0d6d9" stroke-width="0.8"')
	for _, f in FARM do ir(f.r, "url(#hatch)") end
	ir(MAPLEWOOD, "#dbe4cf", 'stroke="#7f8c8d" stroke-width="0.8"')
	ir(WESTBRIDGE, "#d9dde6", 'stroke="#7f8c8d" stroke-width="0.8"')
	ir(RESERVE, C.reserve, 'stroke="#55704a" stroke-width="0.8" stroke-dasharray="4 2"')
	ir(TOWN, C.town, 'stroke="#55704a" stroke-width="0.8"')
	add(string.format('<polygon points="%s" fill="%s"/>', (function()
		local t = {}
		for i = 1, #SHORE, 4 do table.insert(t, f1(ix(SHORE[i][1])) .. "," .. f1(iz(SHORE[i][2]))) end
		return table.concat(t, " ")
	end)(), C.water))
	add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.6"/>', f1(ix(-240)), f1(iz(0)), f1(ix(1572)), f1(iz(0)), C.road))
	add(string.format('<polyline points="%s,%s %s,%s %s,%s" fill="none" stroke="%s" stroke-width="1.4"/>', f1(ix(600)), f1(iz(-500)), f1(ix(748)), f1(iz(-500)), f1(ix(748)), f1(iz(0)), C.road))
	add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.4"/>', f1(ix(-300)), f1(iz(-331)), f1(ix(JOIN_X)), f1(iz(-331)), C.trail))
	add(string.format('<text x="%s" y="%s" font-size="10" fill="#2d3436" font-weight="600">Maplewood</text>', f1(ix(-280)), f1(iz(40))))
	add(string.format('<text x="%s" y="%s" font-size="10" fill="#2d3436" font-weight="600">Westbridge</text>', f1(ix(-250)), f1(iz(-850))))
	add(string.format('<text x="%s" y="%s" font-size="10" fill="#2d3436" font-weight="600">Cedarbrook</text>', f1(ix(1600)), f1(iz(-1380))))
	y += (330 + 1440) * s + 8
end
ptext(string.format("The reserve: %s x %s. The town: %s x %s, %d%% of the reserve and", n0(RESERVE.x1 - RESERVE.x0), n0(RESERVE.z1 - RESERVE.z0), n0(TOWN.x1 - TOWN.x0), n0(TOWN.z1 - TOWN.z0), floor(100 * townArea / resArea + 0.5)), 11)
ptext(string.format("%d%% of Westbridge's land (%d%% leaving the lake out), with 9 places and", floor(100 * townArea / wbArea + 0.5), floor(100 * (townArea - LAKE_AREA) / wbArea + 0.5)), 11)
ptext("24 homes against Westbridge's 35 sites and 33 homes. Kept free: " .. floor(100 * freeArea / resArea + 0.5) .. "%.", 11)
-- the key
head("Key")
local function swatch(fill, s, extra)
	add(string.format('<rect x="%s" y="%s" width="16" height="11" fill="%s" %s/>', f1(PX), f1(y + 1), fill, extra or 'stroke="#7f8c8d" stroke-width="0.6"'))
	textAt(PX + 24, y + 10.5, s, 11, 'fill="' .. C.ink .. '"')
	y += 17
end
swatch(C.place, "a place (numbered); the Rowing Club's darker part is its wing")
swatch(C.mixed, "the Waterfront block: shops below, homes above")
swatch(C.home, "homes: condos, townhomes, houses")
swatch(C.lot, "a home's lot", 'stroke="#8aa06a" stroke-width="0.8" stroke-dasharray="4 3"')
swatch(C.park, "parks and courtyards")
swatch(C.trail, "Maple Creek Trail (8 wide), 14 from the water")
swatch(C.water, "Cedar Lake and Maple Creek (suggested: on into the lake)")
swatch(C.parking, "parking, bays 10 x 18")
swatch(C.dock, "docks, the viewing deck, the starter's platform")
swatch("url(#freeh)", "kept free for later", 'stroke="#8a9c6e" stroke-width="0.8" stroke-dasharray="4 3"')
swatch("url(#hatch)", "farmland, kept free (2026-12-19)")
add(string.format('<circle cx="%s" cy="%s" r="4.6" fill="%s" stroke="#3f5f2a" stroke-width="0.8"/>', f1(PX + 4), f1(y + 6), C.maple))
add(string.format('<circle cx="%s" cy="%s" r="3.6" fill="%s" stroke="#203b1f" stroke-width="0.8"/>', f1(PX + 13), f1(y + 6), C.pine))
textAt(PX + 24, y + 10.5, string.format("a maple, a pine (%d trees: %d maples, %d pines)", #TREES, nMaple, nPine), 11, 'fill="' .. C.ink .. '"')
y += 17
add(string.format('<polygon points="%s,%s %s,%s %s,%s" fill="%s" fill-opacity="0.2" stroke="%s" stroke-width="0.8"/>', f1(PX), f1(y + 6), f1(PX + 16), f1(y), f1(PX + 16), f1(y + 12), C.view, C.view))
textAt(PX + 24, y + 10.5, "a view counted for triangles (V1 to V5)", 11, 'fill="' .. C.ink .. '"')
y += 17
textAt(PX, y + 10.5, "J junction   C trail crossing   B bridge over the creek", 11, 'fill="' .. C.ink .. '"')
y += 17
-- the places
head("The places (the review's section 3)")
for i = 1, 9 do
	ptext(string.format("%d  %s", i, PLACE_NAMES[i]), 11, 'fill="' .. C.ink .. '" font-weight="600"', 14)
	ptext("    " .. PLACE_SIZE[i], 10.5, 'fill="' .. C.grey .. '"', 15)
end
head("The 24 homes, 8 floor plans")
ptext("Cedar Heights: 6 condos (A), 4 townhomes (B)", 11)
ptext("The Waterfront: 4 condos (C) and a penthouse (D) over the shops", 11)
ptext("Cedar Grove: 4 executive homes (E)", 11)
ptext("Stillwater Point: 3 lake houses (F)", 11)
ptext("The Reserve: 2 mansions (G, H)", 11)
ptext("Lots (wide along the street x deep): Cedar Grove " .. string.gsub(LOT_TEXT.G, " square studs", ""), 10.5, 'fill="' .. C.grey .. '"', 14)
ptext("Stillwater Point " .. string.gsub(LOT_TEXT.S, " square studs", "") .. "; The Reserve", 10.5, 'fill="' .. C.grey .. '"', 14)
ptext(string.gsub(LOT_TEXT.R, " square studs", "") .. " square studs", 10.5, 'fill="' .. C.grey .. '"', 16)
head("The busiest views (triangles; the limit " .. n0(LIMIT) .. ")")
for _, v in VIEWS do
	ptext(string.format("%s  %s", v.id, v.name), 10.5, 'fill="' .. C.ink .. '"', 14)
	ptext(string.format("      %s: trees %s, buildings %s, the rest %s", n0(v.total), n0(v.trees), n0(v.bld), n0(v.fixed)), 10.5, 'fill="' .. (if v.total <= LIMIT then "#27ae60" else "#c0392b") .. '"', 15)
end
add("</svg>")
HPX = max(HPX, floor(y + 24))
table.insert(out, 1, string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif">', WPX, HPX, WPX, HPX))
table.insert(out, 3, string.format('<rect width="%d" height="%d" fill="#ffffff"/>', WPX, HPX))
fs.writeFile("docs/world/cedarbrook/cedarbrook-overhead-plan.svg", table.concat(out, "\n"))
print("")
print(string.format("Panel ends at y %d of %d.", floor(y), HPX))
print("Wrote docs/world/cedarbrook/cedarbrook-overhead-plan.svg")
print(if fails == 0 then string.format("All checks pass (%d).", checks) else string.format("%d checks FAIL (of %d).", fails, checks))
