--!nocheck
-- Willow Crescent Park's design and geometry: the one source the plan (tools/westbridge-plan/willow-park.luau,
-- its checks and picture) and the builder (WillowCrescentPark.luau) both read, so what's built is what was
-- agreed (docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md section 1). Plain Luau, no Roblox types: it runs in Lune
-- and in ServerStorage.WestbridgeKit. Coordinates are studs, north is -Z; points are { x, z } tables.
local WC = if typeof(script) == "Instance" then require(script.Parent.WillowCrescent) else require("./WillowCrescent")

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

return {
	PK = PK, GROUND = GROUND, EDGE = EDGE,
	polyArea = polyArea, inside = inside, distToPoly = distToPoly,
	toEdge = toEdge, toMarket = toMarket, clear = clear,
	roundRect = roundRect, LOOP_C = LOOP_C, LOOP_OUT = LOOP_OUT, LOOP_IN = LOOP_IN, loopLength = loopLength,
	linkLine = linkLine, crossingS = crossingS, onHard = onHard,
}
