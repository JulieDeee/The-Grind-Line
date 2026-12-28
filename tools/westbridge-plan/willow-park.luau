--!nocheck
-- (PROPOSED, 2026-12-28) The neighbourhood park inside Willow Crescent (site 30's park): the plan, its
-- checks and its picture. Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/willow-park
-- Writes docs/world/westbridge/43-willow-crescent-park.svg. Coordinates are studs, north is -Z (drawn up).
--
-- The ground is everything inside the crescent's inner sidewalk (WillowCrescent.luau, 13 from its centre
-- line on the park's side) and north of Market Street's north sidewalk (z -1056): about 32,500 square
-- studs, 8,100 mowing marks of 2 x 2. The greybox's planning slab (WC.PARK, 152 x 120, the "4,560 marks")
-- is only its middle.
local fs = require("@lune/fs")
local WC = require("../westbridge-build/WillowCrescent")

local sub, add, mul, dot, len, unit = WC.sub, WC.add, WC.mul, WC.dot, WC.len, WC.unit

----------------------------------------------------------------------------------------------------
-- The design
----------------------------------------------------------------------------------------------------
local PK = {}
PK.AXIS = -388 -- the north-south axis: the middle of the Market Street frontage and of the north tip
PK.WALK = 6 -- the loop: 6 wide, so four dogs (about 6 studs) or two runners side by side pass a bench
PK.LOOP = { x0 = -447, x1 = -309, z0 = -1210, z1 = -1087, r = 24 } -- the loop's centre line, a rounded rectangle
PK.LINK = 5 -- the walks in from the sidewalks, and the axis walk
-- The walks in: from the sidewalk's back edge to the loop's outer edge
PK.LINKS = {
	{ name = "South gate (Market Street)", from = { PK.AXIS, WC.MARKET_BACK }, to = { PK.AXIS, -1087 + 3 } },
	{ name = "West walk (homes 1 and 2)", from = "inner", at = -1104, side = "west" },
	{ name = "East walk (homes 8 and 9)", from = "inner", at = -1150, side = "east" },
	-- (Residential, 2026-12-28: the crossing here sat 1.2 from home 5's kerb cut; it moves along the
	-- street to the middle between homes 5's and 6's drives, and the walk meets it along the sidewalk)
	{ name = "North walk (homes 5 and 6)", from = "inner", atX = PK.AXIS, side = "north", between = { 5, 6 } },
}
-- Crossings over the crescent's street where the west, north and east walks meet it (Gameplay,
-- 2026-12-27: the dog walks go home that way), each 6 wide with a kerb ramp at both sidewalks
PK.CROSSING_W = 6
-- each crossing at least this far along the street from any kerb cut (Residential, 2026-12-28)
PK.CUT_CLEAR = 3
-- the kerb ramps on the homes' sidewalk leave its back 0.8, where the front walks and drives meet it
PK.RAMP_BACK = 0.8
-- The axis walk across the middle, from the loop's south side to its north side (inner edges)
PK.AXIS_WALK = { x = PK.AXIS, z0 = -1210 + 3, z1 = -1087 - 3 }
-- The south gate's forecourt at the sidewalk, with the park sign on sandstone piers
PK.FORECOURT = { x0 = PK.AXIS - 12, x1 = PK.AXIS + 12, z0 = -1066, z1 = WC.MARKET_BACK }
PK.SIGN = { x = PK.AXIS, z = -1059.5, w = 12 }
-- The beds: the Maplewood bed (dense, raised, a warm sandstone edge), one each side of the south walk and
-- one round bed at the axis's north end
PK.BEDS = {
	-- (Gameplay, 2026-12-27: reachable from the walk, so each bed's edge is the south walk's edge)
	{ kind = "rect", x0 = PK.AXIS - PK.LINK / 2 - 8, x1 = PK.AXIS - PK.LINK / 2, z0 = -1078, z1 = -1072 },
	{ kind = "rect", x0 = PK.AXIS + PK.LINK / 2, x1 = PK.AXIS + PK.LINK / 2 + 8, z0 = -1078, z1 = -1072 },
	{ kind = "round", x = PK.AXIS, z = -1226, r = 4 },
}
-- Planting triangles per square stud of bed: Residential measured about 73,600 a house for its two beds
-- (about 82 square studs, SH.BEDS 4 deep), so about 900
PK.BED_TRI = 900
-- The north garden: a paved circle round the round bed, which the north walk runs into
PK.GARDEN = { x = PK.AXIS, z = -1226, r = 8 }
-- The playground, in the loop's south-east corner: a poured rubber surface with a low edge, its outer
-- corner rounded along the loop's (r is the loop's inner radius)
-- (its west and north edges are the lawns' mowing edges, so no strip of grass is left between: Gameplay, 2026-12-27)
PK.PLAY = { x0 = -364, x1 = -309 - 3, z0 = -1132, z1 = -1087 - 3, r = 24 - 3 }
PK.PLAY_ITEMS = {
	{ "PlayStructure", -346, -1106, "wooden tower, slide" },
	{ "SwingSet", -326, -1120, "two swings" },
	{ "SpringRider", -357, -1124 }, { "SpringRider", -357, -1117 },
}
-- A maple in each of the lawns' three other inside corners, on a mulch ring (the lawn's mowing
-- rectangles stop short of the corners' curves, so the corners are planted, not left half-mown)
PK.CORNER_TREES = { { -431, -1103 }, { -431, -1195 }, { -325, -1195 } }
-- The dog run, on the west side between the loop and the sidewalk: a 4-high black railing, a double gate
PK.DOGRUN = { x0 = -475, x1 = -455, z0 = -1180, z1 = -1118, gate = -1149 }
-- The picnic tables, under the east side's maples
PK.PICNIC = { { -291, -1119 }, { -287, -1180 }, { -297, -1185 } }
-- Benches { x, z, facing x, facing z }: on pads beside the loop, facing the lawns, the playground, the dogs
-- Each stands on a paver pad joined to a walk's edge, or on the playground's rubber at its edge: nothing
-- solid stands out on a lawn, and no strip of grass under 4 is left behind one (Gameplay, 2026-12-27)
PK.BENCHES = {
	{ -418, -1083.3, -418, -1100 }, { -358, -1083.3, -358, -1100 }, -- south side, outside the loop, facing in
	{ -443.2, -1150, -420, -1150 }, -- west lawn, inside the loop
	{ -350, -1131.2, -350, -1120 }, { -326, -1131.2, -326, -1120 }, -- facing the playground, on its rubber
	{ -363.2, -1112, -355, -1112 }, -- facing the playground from its west, on its rubber
	{ -312.8, -1160, -340, -1160 }, -- east lawn
	{ -418, -1206.2, -418, -1180 }, { -358, -1206.2, -358, -1180 }, -- north side, facing the lawns
	{ -460, -1124, -470, -1124 }, -- in the dog run, against its railing
	{ -382.8, -1229, -388, -1226 }, { -393.2, -1229, -388, -1226 }, -- on the north garden's paving
}
-- Lamps (the Westbridge street lamp at 0.75, 9.8 high; one light each, no shadows), at most 16
-- Each on a small pad joined to a walk, as the benches are
local function cornerLamp(sx, sz)
	local L, d = PK.LOOP, (PK.LOOP.r + PK.WALK / 2 + 0.9) / math.sqrt(2)
	local cx = if sx < 0 then L.x0 + L.r else L.x1 - L.r
	local cz = if sz < 0 then L.z0 + L.r else L.z1 - L.r
	return { cx + sx * d, cz + sz * d }
end
PK.LAMPS = {
	cornerLamp(-1, 1), cornerLamp(1, 1), cornerLamp(-1, -1), cornerLamp(1, -1), -- the loop's corners (outside)
	{ PK.AXIS - 4.5, -1063 }, { PK.AXIS + 4.5, -1063 }, -- the forecourt
	{ -453, -1104 + PK.LINK / 2 + 0.9 }, { -303, -1150 + PK.LINK / 2 + 0.9 }, { PK.AXIS + PK.LINK / 2 + 0.9, -1216 }, -- where the west, east and north walks meet the loop
	{ -363.2, -1131.2 }, -- the playground, on its rubber
	{ -452.5, -1154.2 }, -- the dog run's gate, on its pad
}
-- The pad from the loop to the dog run's gate, with the bag dispenser, a bin and the lamp on it
PK.GATEPAD = { x0 = -455, x1 = -450, z0 = -1155, z1 = -1143 }
-- Litter bins beside benches, and the dogs' bag dispenser and bin at the run's gate
PK.BINS = { { -414.5, -1083.2 }, { -354.5, -1083.2 }, { -338, -1131.2 }, { -312.8, -1156.5 }, { -414.5, -1206.2 }, { -452.5, -1144 } }
-- Trees. Maples (8,558 triangles each, the lightest leaf tree) are the park's own tree; a few oaks
-- (32,079) give big shade; pines (8,416) round the north tip. Near the sidewalks, homes and walks they are
-- street trees (a quarter smaller, Julie, 2026-12-26); `big` keeps the kind's size.
PK.TREES = {
	-- the Market Street frontage
	{ "Maple", -446, -1070 }, { "Maple", -424, -1066 }, { "Maple", -352, -1066 }, { "Maple", -330, -1070 },
	-- the west side (outside the dog run)
	-- (Residential, 2026-12-28: the first stood 1.6 off the line from home 1's door; moved from -466,-1094)
	{ "Maple", -462, -1084 }, { "Maple", -458, -1199 },
	-- in the dog run, for shade
	{ "Maple", -468, -1134 }, { "Maple", -466, -1172 },
	-- the north side and tip
	-- (Residential, 2026-12-28: the last stood 3.6 off home 6's door line; moved from -344,-1222)
	{ "Pine", -428, -1219 }, { "Pine", -408, -1231 }, { "Pine", -368, -1231 }, { "Pine", -352, -1222 },
	-- the east side: the picnic grove
	{ "Maple", -296, -1104 }, { "Maple", -286, -1170 }, { "Maple", -298, -1194 },
	{ "Maple", -318, -1076 },
	-- the oaks: big shade over the south benches and the picnic grove
	{ "Oak", -436, -1078, big = true }, { "Oak", -340, -1077, big = true }, { "Oak", -291, -1128, big = true },
}
for _, c in PK.CORNER_TREES do table.insert(PK.TREES, { "Maple", c[1], c[2], corner = true }) end
PK.TRI = { Maple = 8558, Oak = 32079, Pine = 8416, Birch = 36188, Dogwood = 133958 }
PK.CANOPY = { Maple = 5.5, Oak = 9, Pine = 4.5 } -- radius in the plan, as street trees (oak as given)

----------------------------------------------------------------------------------------------------
-- Geometry
----------------------------------------------------------------------------------------------------
-- The ground: the inner sidewalk's back edge, closed along Market Street's north sidewalk
local GROUND = {}
for s = 0, WC.LENGTH, 1 do
	local p = (WC.offset(s, -WC.EDGE))
	if p[2] <= WC.MARKET_BACK then table.insert(GROUND, p) end
end
local function polyArea(poly)
	local a = 0
	for i = 1, #poly do
		local p, q = poly[i], poly[i % #poly + 1]
		a += p[1] * q[2] - q[1] * p[2]
	end
	return math.abs(a) / 2
end
local function inside(poly, p)
	local c = false
	local j = #poly
	for i = 1, #poly do
		local a, b = poly[i], poly[j]
		if (a[2] > p[2]) ~= (b[2] > p[2]) and p[1] < (b[1] - a[1]) * (p[2] - a[2]) / (b[2] - a[2]) + a[1] then c = not c end
		j = i
	end
	return c
end
local function distToPoly(p, poly, closed)
	local best = math.huge
	local n = if closed then #poly else #poly - 1
	for i = 1, n do
		local a, b = poly[i], poly[i % #poly + 1]
		local d = sub(b, a)
		local t = math.clamp(dot(sub(p, a), d) / dot(d, d), 0, 1)
		best = math.min(best, len(sub(p, add(a, mul(d, t)))))
	end
	return best
end
-- The ground's edge only along the sidewalk (not along Market Street, which has its own check)
local EDGE = {}
for _, p in GROUND do table.insert(EDGE, p) end
local function toEdge(p) return distToPoly(p, EDGE, false) end
local function toMarket(p) return p[2] - WC.MARKET_BACK end -- negative inside; |.| is the distance
local function clear(p) return math.min(toEdge(p), math.abs(toMarket(p))) end

-- The loop's centre line, a rounded rectangle, as points
local function roundRect(L, off)
	local pts = {}
	local r = L.r + off
	local cs = { { L.x1 - L.r, L.z1 - L.r, 0 }, { L.x0 + L.r, L.z1 - L.r, 90 }, { L.x0 + L.r, L.z0 + L.r, 180 }, { L.x1 - L.r, L.z0 + L.r, 270 } }
	for _, c in cs do
		for a = c[3], c[3] + 90, 5 do
			table.insert(pts, { c[1] + r * math.cos(math.rad(a)), c[2] + r * math.sin(math.rad(a)) })
		end
	end
	return pts
end
local LOOP_C = roundRect(PK.LOOP, 0)
local LOOP_OUT = roundRect(PK.LOOP, PK.WALK / 2)
local LOOP_IN = roundRect(PK.LOOP, -PK.WALK / 2)
local function loopLength()
	local l = 0
	for i = 1, #LOOP_C do l += len(sub(LOOP_C[i % #LOOP_C + 1], LOOP_C[i])) end
	return l
end

-- The walks in, as { a, b } centre lines
local function linkLine(k)
	if type(k.from) == "table" then return k.from, k.to end
	if k.side == "west" or k.side == "east" then
		-- along z = at, from the ground's edge to the loop's outer edge
		local x0 = if k.side == "west" then -490 else -260
		local xL = if k.side == "west" then PK.LOOP.x0 - PK.WALK / 2 else PK.LOOP.x1 + PK.WALK / 2
		local best
		for x = x0, xL, (if k.side == "west" then 0.1 else -0.1) do
			if inside(GROUND, { x, k.at }) then best = x break end
		end
		return { best, k.at }, { xL, k.at }
	else
		local zL = PK.LOOP.z0 - PK.WALK / 2
		local best
		for z = -1260, zL, 0.1 do
			if inside(GROUND, { k.atX, z }) then best = z break end
		end
		return { k.atX, best }, { k.atX, zL }
	end
end

-- The crossings: where each walk from the inner sidewalk meets it, the crescent's s there
local function crossingS(k)
	if k.between then
		local lo, hi
		for _, c in WC.CUTS do
			for _, h in c.homes do
				if h == k.between[1] then lo = c end
				if h == k.between[2] then hi = c end
			end
		end
		if lo.s0 > hi.s0 then lo, hi = hi, lo end
		return (lo.s1 + hi.s0) / 2
	end
	local a = (linkLine(k))
	local best, bs = math.huge, 0
	for s = 0, WC.LENGTH, 0.25 do
		local d = len(sub((WC.offset(s, -WC.EDGE)), a))
		if d < best then best, bs = d, s end
	end
	return bs
end
-- Whether a piece at p stands on a hard surface or at a walk's edge (within `reach` of it)
local function onHard(p, reach)
	local P, G, D, F, Q = PK.PLAY, PK.GARDEN, PK.DOGRUN, PK.FORECOURT, PK.GATEPAD
	local function inRect(r) return p[1] >= r.x0 - reach and p[1] <= r.x1 + reach and p[2] >= math.min(r.z0, r.z1) - reach and p[2] <= math.max(r.z0, r.z1) + reach end
	if inRect(P) or inRect(D) or inRect(F) or inRect(Q) then return true end
	if len(sub(p, { G.x, G.z })) <= G.r + reach then return true end
	if distToPoly(p, LOOP_OUT, true) <= reach or distToPoly(p, LOOP_IN, true) <= reach then return true end
	for _, k in PK.LINKS do
		local a, b = linkLine(k)
		if distToPoly(p, { a, b }, false) <= PK.LINK / 2 + reach then return true end
	end
	return distToPoly(p, { { PK.AXIS, PK.AXIS_WALK.z0 }, { PK.AXIS, PK.AXIS_WALK.z1 } }, false) <= PK.LINK / 2 + reach
end

----------------------------------------------------------------------------------------------------
-- Checks
----------------------------------------------------------------------------------------------------
local fails = 0
local function check(ok, what)
	if not ok then fails += 1 print("  FAIL: " .. what) end
end
local function f1(x) return string.format("%.1f", x) end

print("Willow Crescent's park (proposed)")
local A = polyArea(GROUND)
print(string.format("1. The ground: %.0f square studs, %.0f marks; x %.1f..%.1f", A, A / 4, -482, -273.1))

-- the loop clear of the sidewalk: its outer edge at least 6 from the inner sidewalk's back edge
local minLoop, at = math.huge, nil
for _, p in LOOP_OUT do
	local d = clear(p)
	if d < minLoop then minLoop, at = d, p end
	check(inside(GROUND, p), "the loop leaves the ground at " .. f1(p[1]) .. ", " .. f1(p[2]))
end
print(string.format("2. The loop: %.0f long (a lap), %d wide; its outer edge at least %.1f from the sidewalk (at %s, %s)", loopLength(), PK.WALK, minLoop, f1(at[1]), f1(at[2])))
check(minLoop >= 6, "the loop is under 6 from the sidewalk")

-- the walks in
for _, k in PK.LINKS do
	local a, b = linkLine(k)
	print(string.format("   %s: %s,%s to %s,%s, %.1f long", k.name, f1(a[1]), f1(a[2]), f1(b[1]), f1(b[2]), len(sub(b, a))))
end

-- the lawns, as plain rectangles for mowing (Gameplay's rule): each inside the loop's inner edge, clear
-- of the walks, beds and the playground
local L = PK.LOOP
local inX0, inX1, inZ0, inZ1 = L.x0 + PK.WALK / 2, L.x1 - PK.WALK / 2, L.z0 + PK.WALK / 2, L.z1 - PK.WALK / 2
local ri = L.r - PK.WALK / 2 -- the inner corners' radius
local axW0, axW1 = PK.AXIS - PK.LINK / 2, PK.AXIS + PK.LINK / 2
local P = PK.PLAY
-- The inner corners are round (radius ri, round the corners' centres cx, cz): a lawn is a rectangle
-- between the corners' centres the whole depth, and a strip on the loop's side between them. What's left
-- in each corner, a quarter circle, is planted (PK.CORNER_TREES), so no mown edge ends in a curve.
local cx0, cx1, cz0, cz1 = L.x0 + L.r, L.x1 - L.r, L.z0 + L.r, L.z1 - L.r
PK.MOW = {
	{ name = "West lawn", x0 = cx0, x1 = axW0, z0 = inZ0, z1 = inZ1 },
	{ name = "West lawn, loop side", x0 = inX0, x1 = cx0, z0 = cz0, z1 = cz1 },
	{ name = "East lawn, by the axis", x0 = axW1, x1 = P.x0, z0 = inZ0, z1 = inZ1 },
	{ name = "East lawn, north of the playground", x0 = P.x0, x1 = cx1, z0 = inZ0, z1 = P.z0 },
	{ name = "East lawn, loop side", x0 = cx1, x1 = inX1, z0 = cz0, z1 = P.z0 },
}
for _, m in PK.MOW do
	for _, q in { { m.x0, m.z0 }, { m.x0, m.z1 }, { m.x1, m.z0 }, { m.x1, m.z1 } } do
		check(distToPoly(q, LOOP_IN, true) < 0.05 or inside(LOOP_IN, q), m.name .. ": a corner is on the loop")
	end
	check(m.x1 <= axW0 + 1e-6 or m.x0 >= axW1 - 1e-6, m.name .. " crosses the axis walk")
	check(m.x1 <= P.x0 + 1e-6 or m.z1 <= P.z0 + 1e-6, m.name .. " runs onto the playground")
end
for _, c in PK.CORNER_TREES do
	local inAny = false
	for _, m in PK.MOW do
		if c[1] > m.x0 - 3 and c[1] < m.x1 + 3 and c[2] > m.z0 - 3 and c[2] < m.z1 + 3 then inAny = true end
	end
	check(not inAny, "a corner tree is within 3 of a mowing rectangle")
	check(distToPoly(c, LOOP_IN, true) >= 4, "a corner tree is within 4 of the loop")
end
print("3. The lawns for mowing (rectangles; marks are 2 x 2):")
local marks = 0
for _, m in PK.MOW do
	local w, d = m.x1 - m.x0, m.z1 - m.z0
	local mk = math.floor(w / 2) * math.floor(d / 2)
	marks += mk
	print(string.format("   %s: x %s..%s z %s..%s, %s x %s, %d marks", m.name, f1(m.x0), f1(m.x1), f1(m.z0), f1(m.z1), f1(w), f1(d), mk))
	check(w > 0 and d > 0, m.name .. " is empty")
end
print(string.format("   inside the loop, all together: %d marks", marks))

-- the dog run clear of the sidewalk and the loop
local D = PK.DOGRUN
for _, p in { { D.x0, D.z0 }, { D.x0, D.z1 }, { D.x1, D.z0 }, { D.x1, D.z1 } } do
	check(inside(GROUND, p) and toEdge(p) >= 2, "the dog run's corner " .. f1(p[1]) .. "," .. f1(p[2]) .. " is within 2 of the sidewalk")
end
check(D.x1 <= L.x0 - PK.WALK / 2 - 1.5, "the dog run's railing is within 1.5 of the loop")
local dogMin = math.huge
for _, p in { { D.x0, D.z0 }, { D.x0, D.z1 }, { D.x1, D.z0 }, { D.x1, D.z1 } } do dogMin = math.min(dogMin, toEdge(p)) end
print(string.format("4. The dog run: %s x %s (%.0f square studs), its railing at least %.1f from the sidewalk, the gate at z %d", f1(D.x1 - D.x0), f1(D.z1 - D.z0), (D.x1 - D.x0) * (D.z1 - D.z0), dogMin, D.gate))

-- the playground inside the loop's east half, clear of the walks
-- it fills the loop's south-east corner to the loop's inner edge (a low rubber kerb between); its west and
-- north edges are the lawns' mowing edges, and it is at least 4 from the axis walk
check(P.x0 >= axW1 + 4 and math.abs(P.x1 - inX1) < 1e-6 and math.abs(P.z1 - inZ1) < 1e-6 and math.abs(P.r - ri) < 1e-6, "the playground doesn't meet the loop's inner edge, or is within 2 of the axis walk")
print(string.format("5. The playground: %s x %s, poured rubber", f1(P.x1 - P.x0), f1(P.z1 - P.z0)))

-- trees: each on the ground, its trunk at least 4 from a sidewalk and 2.5 from a walk; their cost
local tris, counts = 0, {}
local walks = { LOOP_OUT }
for _, t in PK.TREES do
	local p = { t[2], t[3] }
	check(inside(GROUND, p), t[1] .. " at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is off the ground")
	check(clear(p) >= 4, t[1] .. " at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is " .. f1(clear(p)) .. " from a sidewalk")
	local dl = math.min(distToPoly(p, LOOP_OUT, true), distToPoly(p, LOOP_IN, true))
	check(dl >= 2.5 or not (inside(LOOP_OUT, p) and not inside(LOOP_IN, p)), t[1] .. " stands on the loop")
	check(dl >= 2.5, t[1] .. " at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is " .. f1(dl) .. " from the loop")
	tris += PK.TRI[t[1]]
	counts[t[1]] = (counts[t[1]] or 0) + 1
end
local parts = {}
for k, n in counts do table.insert(parts, n .. " " .. k:lower() .. "s") end
table.sort(parts)
print(string.format("6. Trees: %d (%s), about %d triangles drawn in full within 250 studs", #PK.TREES, table.concat(parts, ", "), tris))
local bedArea = 0
for _, b in PK.BEDS do bedArea += if b.kind == "rect" then (b.x1 - b.x0) * (b.z1 - b.z0) else math.pi * b.r * b.r end
print(string.format("   Beds: %d, %.0f square studs of flowers, about %d triangles (at Residential's measured %d a square stud)", #PK.BEDS, bedArea, math.floor(bedArea * PK.BED_TRI / 1000 + 0.5) * 1000, PK.BED_TRI))
-- (Executive Development, 2026-12-28) the preview is built two ways for Julie to compare: as drawn, and
-- lighter: the three oaks as maples in the same places, and the beds planted with half the clumps, each
-- about 1.4 times bigger, so they still look full
local bedTri = math.floor(bedArea * PK.BED_TRI / 1000 + 0.5) * 1000
local light = 0
for _, t in PK.TREES do light += PK.TRI[if t[1] == "Oak" then "Maple" else t[1]] end
local lightBeds = bedTri / 2
print(string.format("   As drawn: trees and beds about %d triangles. Lighter (oaks as maples, half the clumps): about %d (%d less)", tris + bedTri, light + lightBeds, tris + bedTri - light - lightBeds))
print(string.format("7. Lamps: %d (at most 16), benches %d, bins %d, picnic tables %d", #PK.LAMPS, #PK.BENCHES, #PK.BINS, #PK.PICNIC))
check(#PK.LAMPS <= 16, "more than 16 lights")
-- everything placed is on the ground
for _, list in { PK.LAMPS, PK.BINS, PK.PICNIC } do
	for _, p in list do check(inside(GROUND, p) and clear(p) >= 2, "a piece at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is within 2 of a sidewalk") end
end
for _, b in PK.BENCHES do check(inside(GROUND, { b[1], b[2] }), "a bench at " .. f1(b[1]) .. "," .. f1(b[2]) .. " is off the ground") end
-- benches, bins and lamps on a hard surface or on a pad joined to a walk's edge (a bench is 1.2 deep, a
-- bin or a lamp's foot about 1.6 across)
for _, b in PK.BENCHES do check(onHard({ b[1], b[2] }, 0.9), "the bench at " .. f1(b[1]) .. "," .. f1(b[2]) .. " stands out on a lawn") end
for _, list in { PK.BINS, PK.LAMPS } do
	for _, q in list do check(onHard(q, 1.0), "the piece at " .. f1(q[1]) .. "," .. f1(q[2]) .. " stands out on a lawn") end
end
-- the beds' edges on the south walk's edges
for i = 1, 2 do
	local b = PK.BEDS[i]
	check(math.abs(b.x1 - (PK.AXIS - PK.LINK / 2)) < 1e-6 or math.abs(b.x0 - (PK.AXIS + PK.LINK / 2)) < 1e-6, "a gate bed is off the walk")
end
-- the north garden's paving clear of the loop and the sidewalk by 4 or more
local G = PK.GARDEN
check(distToPoly({ G.x, G.z }, LOOP_OUT, true) - G.r >= 4 and toEdge({ G.x, G.z }) - G.r >= 4, "the north garden's paving leaves a strip under 4")
print("8. Crossings over the crescent (6 wide, a kerb ramp each side), where they land on the homes' sidewalk:")
for _, k in PK.LINKS do
	if k.from == "inner" then
		local cs = crossingS(k)
		local o = (WC.offset(cs, WC.EDGE))
		local near = math.huge
		for _, c in WC.CUTS do
			local h = PK.CROSSING_W / 2
			near = math.min(near, math.max(c.s0 - (cs + h), (cs - h) - c.s1))
		end
		local walkEnd = (linkLine(k))
		local park = (WC.offset(cs, -WC.EDGE))
		print(string.format("   %s: at s %.1f, the homes' sidewalk's back edge at %s,%s; %s from the nearest kerb cut; %s along the park's sidewalk from the walk", k.name, cs, f1(o[1]), f1(o[2]), f1(near), f1(len(sub(park, walkEnd)))))
		check(near >= PK.CUT_CLEAR, k.name .. "'s crossing is within " .. PK.CUT_CLEAR .. " of a kerb cut")
	end
end
print(fails == 0 and "All checks pass." or (fails .. " checks FAIL"))

----------------------------------------------------------------------------------------------------
-- The picture
----------------------------------------------------------------------------------------------------
local C = {
	grass = "#8fb26a", lawn = "#9cc46f", mown = "#a9cf7c", asphalt = "#5f6064", walk = "#cfd2d6", pavers = "#d9cbb0",
	sandstone = "#c6a47c", bed = "#8a6a4a", flowers = "#e9c7d8", tree = "#3f6b32", oak = "#355f2a", pine = "#2c4f2f",
	rubber = "#b86a4b", dogrun = "#c9c08e", rail = "#222222", lamp = "#f2c14e", bench = "#6b4a2e", bin = "#2f3a33",
	home = "#e4dcc6", roof = "#6f6a63", text = "#1d1d1d", shop = "#ffffff",
}
local X0, Z0, X1, Z1, S = -585, -1312, -195, -1012, 3
local out = {}
local W, H = math.floor((X1 - X0) * S), math.floor((Z1 - Z0) * S)
local TOP = 64
local function px(x) return (x - X0) * S end
local function pz(z) return (z - Z0) * S + TOP end
local function emit(s) table.insert(out, s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function poly(pts, fill, extra)
	local t = {}
	for _, q in pts do table.insert(t, string.format("%.1f,%.1f", px(q[1]), pz(q[2]))) end
	emit(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
end
local function line(pts, color, w, extra)
	local t = {}
	for _, q in pts do table.insert(t, string.format("%.1f,%.1f", px(q[1]), pz(q[2]))) end
	emit(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" stroke-linecap="butt" %s/>', table.concat(t, " "), color, w * S, extra or ""))
end
local function rect(x0, z0, x1, z1, fill, extra)
	emit(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', px(math.min(x0, x1)), pz(math.min(z0, z1)), math.abs(x1 - x0) * S, math.abs(z1 - z0) * S, fill, extra or ""))
end
local function circle(x, z, r, fill, extra)
	emit(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', px(x), pz(z), r * S, fill, extra or ""))
end
local function text(x, z, s, size, extra)
	extra = extra or ""
	local fill = if extra:find("fill=") then "" else string.format('fill="%s" ', C.text)
	local stroke = if extra:find("stroke=") then "" else 'stroke="#ffffff" stroke-width="3" paint-order="stroke" '
	emit(string.format('<text x="%.1f" y="%.1f" font-size="%d" text-anchor="middle" dominant-baseline="central" %s%s%s>%s</text>', px(x), pz(z), size or 12, fill, stroke, extra, esc(s)))
end

-- streets: Market Street and the crescent
rect(X0, -1051, X1, -1023, C.asphalt)
rect(X0, WC.MARKET_BACK, X1, -1051, C.walk)
local function band(o0, o1, color)
	local a, b = {}, {}
	for s = 0, WC.LENGTH, 1 do
		table.insert(a, (WC.offset(s, o0)))
		table.insert(b, 1, (WC.offset(s, o1)))
	end
	local pts = {}
	for _, p in a do table.insert(pts, p) end
	for _, p in b do table.insert(pts, p) end
	poly(pts, color)
end
band(-WC.EDGE, WC.EDGE, C.walk)
band(-WC.HALF, WC.HALF, C.asphalt)
-- the crossings: white bars across the street, and a kerb ramp (lighter) on each sidewalk
local function quad(s0, s1, o0, o1, fill)
	poly({ (WC.offset(s0, o0)), (WC.offset(s1, o0)), (WC.offset(s1, o1)), (WC.offset(s0, o1)) }, fill)
end
for _, k in PK.LINKS do
	if k.from == "inner" then
		local cs, h = crossingS(k), PK.CROSSING_W / 2
		for o = -WC.HALF + 1, WC.HALF - 1, 2 do quad(cs - h, cs + h, o - 0.55, o + 0.55, "#f4f4f2") end
		quad(cs - h, cs + h, -WC.EDGE, -WC.HALF, "#e9ebed")
		quad(cs - h, cs + h, WC.HALF, WC.EDGE - PK.RAMP_BACK, "#e9ebed")
	end
end
text(-400, -1037, "MARKET STREET", 13, 'font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2"')
local lab = (WC.offset(300, 0))
text(lab[1], lab[2], "WILLOW CRESCENT", 11, 'font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2"')

-- the nine homes (Residential's, for context)
local HOMES = {
	{ c = { -548, -1092 }, f = { 1, 0 }, fwd = 2 }, { c = { -548, -1150 }, f = { 1, 0 }, fwd = 2 }, { c = { -548, -1208 }, f = { 1, 0 }, fwd = 2 },
	{ c = { -505, -1272 }, a = 29.5 }, { c = { -420, -1296 }, f = { 0, 1 }, fwd = 5 }, { c = { -340, -1294 }, f = { 0, 1 }, fwd = 3 },
	{ c = { -262, -1284 }, a = 127.8, fwd = 4.5 }, { c = { -218, -1215 }, f = { -1, 0 } }, { c = { -218, -1150 }, f = { -1, 0 } },
}
for n, h in HOMES do
	local f = if h.a then { math.cos(math.rad(h.a)), math.sin(math.rad(h.a)) } else h.f
	local ahead = 12 + (h.fwd or 0) - 13
	local c = { h.c[1] + f[1] * ahead, h.c[2] + f[2] * ahead }
	local p = { -f[2], f[1] }
	local pts = {}
	for _, k in { { 13, 16 }, { 13, -16 }, { -13, -16 }, { -13, 16 } } do
		table.insert(pts, { c[1] + f[1] * k[1] + p[1] * k[2], c[2] + f[2] * k[1] + p[2] * k[2] })
	end
	poly(pts, C.home, 'stroke="#8a8478" stroke-width="1"')
	text(c[1], c[2], tostring(n), 14, 'font-weight="700"')
end
-- the corner shop's greybox site (Maple Market Westbridge, picture 44)
rect(-245, -1085, -215, -1060, C.shop, 'stroke="#7a1fa2" stroke-width="2" stroke-dasharray="6 4" fill-opacity="0.6"')
text(-230, -1072.5, "Maple Market", 11)
text(-230, -1066, "(picture 44)", 10)

-- the park
poly(GROUND, C.lawn)
-- the mowing rectangles
for _, m in PK.MOW do
	rect(m.x0, m.z0, m.x1, m.z1, C.mown, 'stroke="#ffffff" stroke-opacity="0.75" stroke-width="0.8" stroke-dasharray="3 4"')
end
-- the playground
-- the playground: square at three corners, the fourth (south-east) rounded along the loop
emit(string.format('<path d="M %.1f %.1f L %.1f %.1f L %.1f %.1f A %.1f %.1f 0 0 1 %.1f %.1f L %.1f %.1f Z" fill="%s" stroke="#7d4a35" stroke-width="2"/>',
	px(P.x0), pz(P.z0), px(P.x1), pz(P.z0), px(P.x1), pz(P.z1 - P.r), P.r * S, P.r * S, px(P.x1 - P.r), pz(P.z1), px(P.x0), pz(P.z1), C.rubber))
-- the corner trees' mulch rings
for _, c in PK.CORNER_TREES do circle(c[1], c[2], 3, C.bed) end
-- the dog run
rect(D.x0, D.z0, D.x1, D.z1, C.dogrun, string.format('stroke="%s" stroke-width="2.5"', C.rail))
rect(D.x1 - 0.3, D.gate - 4, D.x1 + 3.3, D.gate + 4, C.dogrun, string.format('stroke="%s" stroke-width="2"', C.rail))
-- walks
local LOOP_CL = {}
for _, p in LOOP_C do table.insert(LOOP_CL, p) end
table.insert(LOOP_CL, LOOP_C[1])
line(LOOP_CL, C.pavers, PK.WALK)
for _, k in PK.LINKS do
	local a, b = linkLine(k)
	line({ a, b }, C.pavers, PK.LINK)
end
line({ { PK.AXIS, PK.AXIS_WALK.z0 }, { PK.AXIS, PK.AXIS_WALK.z1 } }, C.pavers, PK.LINK)
rect(PK.FORECOURT.x0, PK.FORECOURT.z0, PK.FORECOURT.x1, PK.FORECOURT.z1, C.pavers)
-- the north garden's paving and the dog run's gate pad
circle(PK.GARDEN.x, PK.GARDEN.z, PK.GARDEN.r, C.pavers)
rect(PK.GATEPAD.x0, PK.GATEPAD.z0, PK.GATEPAD.x1, PK.GATEPAD.z1, C.pavers)
-- the pads under benches, bins and lamps that stand on a lawn, joined to the walk's edge
local function onRubber(q) return q[1] >= P.x0 and q[1] <= P.x1 and q[2] >= P.z0 and q[2] <= P.z1 end
for _, b in PK.BENCHES do
	if not onRubber({ b[1], b[2] }) then
		local f = unit({ b[3] - b[1], b[4] - b[2] })
		local q = { -f[2], f[1] }
		local pts = {}
		for _, k in { { 1.0, 3.0 }, { 1.0, -3.0 }, { -1.0, -3.0 }, { -1.0, 3.0 } } do
			table.insert(pts, { b[1] + f[1] * k[1] + q[1] * k[2], b[2] + f[2] * k[1] + q[2] * k[2] })
		end
		poly(pts, C.pavers)
	end
end
for _, list in { PK.BINS, PK.LAMPS } do
	for _, q in list do if not onRubber(q) then circle(q[1], q[2], 1.4, C.pavers) end end
end
-- beds
for _, b in PK.BEDS do
	if b.kind == "rect" then
		rect(b.x0 - 0.6, b.z0 - 0.6, b.x1 + 0.6, b.z1 + 0.6, C.sandstone)
		rect(b.x0, b.z0, b.x1, b.z1, C.bed)
		for x = b.x0 + 1, b.x1 - 0.5, 1.6 do
			for z = b.z0 + 1, b.z1 - 0.5, 1.6 do circle(x, z, 0.65, if (x + z) % 3 < 1 then "#f4f0f4" elseif (x + z) % 3 < 2 then C.flowers else "#b9a6d6") end
		end
	else
		circle(b.x, b.z, b.r + 0.6, C.sandstone)
		circle(b.x, b.z, b.r, C.bed)
		for a = 0, 330, 30 do
			for _, rr in { 1.5, 3.2, 4.5 } do circle(b.x + rr * math.cos(math.rad(a + rr * 20)), b.z + rr * math.sin(math.rad(a + rr * 20)), 0.65, if a % 60 == 0 then C.flowers else "#b9a6d6") end
		end
	end
end
-- the sign on its piers
rect(PK.SIGN.x - PK.SIGN.w / 2, PK.SIGN.z - 0.6, PK.SIGN.x + PK.SIGN.w / 2, PK.SIGN.z + 0.6, "#3b3b3b")
rect(PK.SIGN.x - PK.SIGN.w / 2 - 1, PK.SIGN.z - 1, PK.SIGN.x - PK.SIGN.w / 2 + 0.5, PK.SIGN.z + 1, C.sandstone)
rect(PK.SIGN.x + PK.SIGN.w / 2 - 0.5, PK.SIGN.z - 1, PK.SIGN.x + PK.SIGN.w / 2 + 1, PK.SIGN.z + 1, C.sandstone)
-- playground pieces
for _, it in PK.PLAY_ITEMS do
	if it[1] == "PlayStructure" then
		rect(it[2] - 7, it[3] - 6, it[2] + 7, it[3] + 6, "#a8784f", 'stroke="#3d6b35" stroke-width="2"')
		text(it[2], it[3], "tower and slide", 10)
	elseif it[1] == "SwingSet" then
		rect(it[2] - 6, it[3] - 2.5, it[2] + 6, it[3] + 2.5, "none", 'stroke="#3d6b35" stroke-width="3"')
		text(it[2], it[3], "swings", 10)
	else
		circle(it[2], it[3], 1.2, "#d33b2c", 'stroke="#222" stroke-width="1"')
	end
end
-- picnic tables
for _, t in PK.PICNIC do
	rect(t[1] - 3, t[2] - 1.4, t[1] + 3, t[2] + 1.4, "#a07a52", 'stroke="#5b4026" stroke-width="1.5"')
end
-- benches
for _, b in PK.BENCHES do
	local f = unit({ b[3] - b[1], b[4] - b[2] })
	local p = { -f[2], f[1] }
	local pts = {}
	for _, k in { { 0.6, 2.4 }, { 0.6, -2.4 }, { -0.6, -2.4 }, { -0.6, 2.4 } } do
		table.insert(pts, { b[1] + f[1] * k[1] + p[1] * k[2], b[2] + f[2] * k[1] + p[2] * k[2] })
	end
	poly(pts, C.bench)
end
-- bins
for _, b in PK.BINS do circle(b[1], b[2], 0.8, C.bin) end
-- trees (canopies, drawn translucent so the walks show)
for _, t in PK.TREES do
	local r = PK.CANOPY[t[1]]
	local col = if t[1] == "Oak" then C.oak elseif t[1] == "Pine" then C.pine else C.tree
	circle(t[2], t[3], r, col, 'fill-opacity="0.78" stroke="#24401d" stroke-width="1"')
	circle(t[2], t[3], 0.6, "#4a3424")
end
-- lamps
for _, l in PK.LAMPS do circle(l[1], l[2], 1.1, C.lamp, 'stroke="#222" stroke-width="1.2"') end

-- labels
text(-418, -1150, "OPEN LAWN", 15, 'font-weight="700" letter-spacing="1"')
text(-418, -1140, "games, picnics, events", 11)
text(-350, -1172, "LAWN", 14, 'font-weight="700" letter-spacing="1"')
text(-362, -1124, "PLAYGROUND", 13, 'font-weight="700"')
text(-465.5, -1152, "DOG", 12, 'font-weight="700"')
text(-465.5, -1145, "RUN", 12, 'font-weight="700"')
text(PK.AXIS, -1052, "", 10)
text(PK.AXIS, -1072, "park sign, beds", 10)
text(-294, -1150, "picnic", 11)
text(-294, -1144, "grove", 11)
text(PK.AXIS, -1236.5, "garden bed", 10)
text(-378, -1199, "loop " .. string.format("%.0f", loopLength()) .. " studs", 11, 'font-style="italic"')

-- title, legend, north arrow and scale
local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="%s"/>', W, H + TOP + 120, W, H + TOP + 120, W, H + TOP + 120, C.grass)
local title = string.format('<rect width="%d" height="%d" fill="#ffffff"/><text x="14" y="24" font-size="20" font-weight="700">%s</text><text x="14" y="42" font-size="12.5" fill="#444">%s</text><text x="14" y="57" font-size="12.5" fill="#444">%s</text>',
	W, TOP, "43. Willow Crescent's park: proposed plan (World Development, 2026-12-28)",
	esc(string.format("The whole inside of the crescent, %.0f square studs: a %.0f-stud loop, an open lawn, a playground, a dog run, a picnic grove,", A, loopLength())),
	esc(string.format("%d trees, %d lamps (lights without shadows), %d benches. The lawns' mowing rectangles are dashed white (%d marks inside the loop).", #PK.TREES, #PK.LAMPS, #PK.BENCHES, marks)))
local ly = H + TOP + 18
local legend = { string.format('<rect x="0" y="%d" width="%d" height="120" fill="#ffffff"/>', H + TOP, W) }
local items = {
	{ "rect", C.pavers, "pavers: loop 6 wide, walks 5" }, { "rect", C.mown, "lawn (mowing rectangles dashed)" }, { "rect", C.rubber, "playground's rubber surface" },
	{ "rect", C.dogrun, "dog run (black railing, double gate)" }, { "rect", C.sandstone, "sandstone-edged flower bed" }, { "circle", C.tree, "maple (street size)" },
	{ "circle", C.oak, "oak (full size)" }, { "circle", C.pine, "pine" }, { "circle", C.lamp, "lamp, light without shadow" },
	{ "rect", C.bench, "bench" }, { "circle", C.bin, "litter bin" }, { "rect", "#a07a52", "picnic table" },
}
for i, it in items do
	local col, row = (i - 1) % 3, (i - 1) // 3
	local x, y = 20 + col * (W / 3), ly + row * 24
	if it[1] == "rect" then
		table.insert(legend, string.format('<rect x="%.0f" y="%.0f" width="22" height="14" fill="%s" stroke="#555" stroke-width="0.6"/>', x, y - 7, it[2]))
	else
		table.insert(legend, string.format('<circle cx="%.0f" cy="%.0f" r="8" fill="%s" stroke="#333" stroke-width="0.8"/>', x + 11, y, it[2]))
	end
	table.insert(legend, string.format('<text x="%.0f" y="%.0f" font-size="12.5" dominant-baseline="central">%s</text>', x + 32, y, esc(it[3])))
end
local bar = 50 * S
local tail = string.format('<g transform="translate(%d,%d)"><polygon points="0,-18 8,5 0,0 -8,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g><g transform="translate(%d,%d)"><rect width="%.0f" height="7" fill="#fff" stroke="#222"/><rect width="%.0f" height="7" fill="#222"/><text x="%.0f" y="-5" font-size="11" text-anchor="end">50 studs</text></g>',
	W - 30, TOP + 34, W - 30 - bar, H + TOP - 20, bar, bar / 2, bar)
local path = "docs/world/westbridge/43-willow-crescent-park.svg"
fs.writeFile(path, head .. table.concat(out, "\n") .. title .. table.concat(legend, "") .. tail .. "</svg>")
print(path, W .. "x" .. (H + TOP + 120))
