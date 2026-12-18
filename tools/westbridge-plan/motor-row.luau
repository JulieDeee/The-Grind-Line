--!nocheck
-- (FOR APPROVAL, Milestone 12.4) Draws the revised Motor Row site plan from motor-row-plan.luau, with
-- the truck paths found by motor-row-moves.luau (the 53-ft rig's swept paths are the simulator's own).
-- Planning only: nothing in the game reads this, nothing is built.
--   lune run tools/westbridge-plan/motor-row          (about a minute: it runs the drawn truck paths)
-- Writes docs/world/westbridge/22-motor-row-site-plan.svg. World studs (1 stud is about 1 ft), north up.
local fs = require("@lune/fs")
local sim = require("./truck-sim")
local P = require("./motor-row-plan")
local M = require("./motor-row-moves")
local V = sim.vehicles

local C = {
	grass = "#8FB86A", lawn = "#9BC277", hedge = "#4F7A3B", tree = "#3F6B32", treeL = "#5E8C46",
	asphalt = "#6F6F73", truckA = "#66676B", lotA = "#7C7D81", concrete = "#C3C6CA", walk = "#CDD0D4",
	roof = "#A4AAB1", roofE = "#4A4E53", glass = "#9DB7C6", water = "#5B9BD5", built = "#E2E0DA",
	white = "#F6F6F4", truck = "#F4F4F2", text = "#1D1D1D", door = "#4E5257", island = "#3E3C40",
	yellow = "#F2C230", outside = "#BDBDB5", red = "#B8282E",
}
local FLOW = { rig = "#2F6FB0", town = "#B07A2A", car = "#A8327A", walk = "#2E8B57" }
local CARS = { "#F4F4F2", "#C9CDD2", "#B8282E", "#2F5D8C", "#2F3236", "#8A8F96", "#E2C044", "#5B7F5E" }

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

-- The sheet ---------------------------------------------------------------------------------------
local W, H = 1680, 1100
local out = {}
local function add(str) table.insert(out, str) end
local function text(x, y, str, size, extra)
	add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %s>%s</text>', x, y, tostring(size or 12), extra or 'fill="#1d1d1d"', esc(str)))
end
local function lines(x, y, list, size, gap, extra)
	for i, str in list do text(x, y + (i - 1) * gap, str, size, extra) end
	return y + #list * gap
end
local function box(x, y, w, h, fill, extra)
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', x, y, w, h, fill, extra or ""))
end

-- The plan panel: X(x) = OX + (x - X0) * S, Y(z) = OY + (z - ZN) * S
local OX, OY, S, X0, X1, ZN, ZS = 20, 84, 2.0, 185, 775, -850, -372
local function X(x) return OX + (x - X0) * S end
local function Y(z) return OY + (z - ZN) * S end
local p = {}
function p.rect(xa, za, xb, zb, fill, extra)
	local x, z = math.min(xa, xb), math.min(za, zb)
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', X(x), Y(z), math.abs(xb - xa) * S, math.abs(zb - za) * S, fill, extra or ""))
end
function p.R(r, fill, extra) p.rect(r.x0, r.z0, r.x1, r.z1, fill, extra) end
function p.poly(pts, fill, extra)
	local t = {}
	for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
	add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
end
function p.line(pts, stroke, w, extra)
	local t = {}
	for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
	add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, w, extra or ""))
end
function p.circle(x, z, r, fill, extra)
	add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(x), Y(z), r * S, fill, extra or ""))
end
local HALO = 'stroke="#ffffff" stroke-width="3" paint-order="stroke"'
function p.text(x, z, str, size, extra, rot)
	local tr = if rot then string.format(' transform="rotate(%d %.1f %.1f)"', rot, X(x), Y(z)) else ""
	local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
	add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central"%s %s>%s</text>', X(x), Y(z), tostring(size or 10), anchor, tr, extra or ('fill="#1d1d1d" ' .. HALO), esc(str)))
end
function p.label(x, z, str, size, weight, rot)
	p.text(x, z, str, size, string.format('fill="#1d1d1d" font-weight="%s" %s', weight or "600", HALO), rot)
end
function p.flow(pts, kind, dashed, w)
	p.line(pts, FLOW[kind], w or 2.6, string.format('marker-end="url(#ah-%s)" %s opacity="0.95"', kind, dashed and ('stroke-dasharray="' .. dashed .. '"') or ""))
end
function p.tag(x, z, n)
	add(string.format('<circle cx="%.1f" cy="%.1f" r="10" fill="%s" stroke="#ffffff" stroke-width="1.6"/>', X(x), Y(z), C.red))
	add(string.format('<text x="%.1f" y="%.1f" font-size="11" text-anchor="middle" dominant-baseline="central" fill="#ffffff" font-weight="800">%s</text>', X(x), Y(z), esc(n)))
end
function p.tree(x, z, r)
	r = r or 5
	p.circle(x, z, r, C.tree, 'fill-opacity="0.8"')
	p.circle(x - r * 0.3, z - r * 0.3, r * 0.55, C.treeL, 'fill-opacity="0.65"')
end
-- A turned rectangle (a car or truck seen from above): centre, heading (0 east, 90 south), length, width
local function turned(x, z, h, L, Wd)
	local c, s = math.cos(math.rad(h)), math.sin(math.rad(h))
	local pts = {}
	for _, k in { { 1, 1 }, { 1, -1 }, { -1, -1 }, { -1, 1 } } do
		local a, b = k[1] * L / 2, k[2] * Wd / 2
		table.insert(pts, { x + a * c - b * s, z + a * s + b * c })
	end
	return pts
end
local carN = 0
local function car(x, z, h, col, L, Wd)
	carN += 1
	p.poly(turned(x, z, h, L or 15, Wd or 7), col or CARS[carN % #CARS + 1], 'stroke="#33363a" stroke-width="0.6"')
	-- the windscreen, towards the front
	local c, s = math.cos(math.rad(h)), math.sin(math.rad(h))
	local f = (L or 15) * 0.16
	p.poly(turned(x + c * f, z + s * f, h, (L or 15) * 0.18, (Wd or 7) * 0.8), "#5d7383", 'fill-opacity="0.85"')
end
local function rowCars(xa, xb, z, h, step, skip0, skip1, L, Wd)
	local x = xa
	for _ = 1, 40 do
		if x > xb then break end
		if not (skip0 and x + 4 > skip0 and x - 4 < skip1) then car(x, z, h, nil, L, Wd) end
		x += step
	end
end
-- Parking-stall lines across x (cars parked north-south) from xa, w apart, n stalls, between za and zb
local function stalls(xa, w, n, za, zb)
	for k = 0, n do p.line({ { xa + k * w, za }, { xa + k * w, zb } }, "#ffffff", 1.2) end
end
local function stallsZ(za, w, n, xa, xb) -- cars parked east-west
	for k = 0, n do p.line({ { xa, za + k * w }, { xb, za + k * w } }, "#ffffff", 1.2) end
end
local function building(r, label, sub, size)
	p.R(r, C.roof, string.format('stroke="%s" stroke-width="1.4"', C.roofE))
	if label then
		local cx, cz = (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2
		p.label(cx, cz - (if sub then 3.5 else 0), label, size or 10.5, "700")
		if sub then p.text(cx, cz + 4.5, sub, 8.5, 'fill="#1d1d1d" ' .. HALO) end
	end
end
local function doorsH(xa, xb, z, n, w) -- bay doors along a face running east-west
	for k = 0, n - 1 do
		local cx = xa + (xb - xa) * (k + 0.5) / n
		p.rect(cx - w / 2, z - 1, cx + w / 2, z + 1, "url(#rollup)", 'stroke="#2f3236" stroke-width="0.5"')
	end
end
local function doorsV(x, za, zb, n, w) -- along a face running north-south
	for k = 0, n - 1 do
		local cz = za + (zb - za) * (k + 0.5) / n
		p.rect(x - 1, cz - w / 2, x + 1, cz + w / 2, "url(#rollup)", 'stroke="#2f3236" stroke-width="0.5"')
	end
end
local function glassH(xa, xb, z) p.rect(xa, z - 0.9, xb, z + 0.9, C.glass, 'stroke="#5d7383" stroke-width="0.5"') end
local function drive(x0, x1, z0, z1) p.rect(x0, z0, x1, z1, C.concrete, 'stroke="#9a9ea3" stroke-width="0.6"') end
-- A rounded kerb corner: corner (fx, fz), into the quadrant (sx, sz), radius r; road outside the arc,
-- a 5-wide walk just inside it
local function filletPts(fx, fz, sx, sz, r)
	local cx, cz = fx + sx * r, fz + sz * r
	local pts = { { fx, fz } }
	for i = 0, 16 do
		local t = math.rad(90 * i / 16)
		table.insert(pts, { cx - sx * r * math.cos(t), cz - sz * r * math.sin(t) })
	end
	return pts, cx, cz
end
local function walkArc(cx, cz, sx, sz, r0, r1)
	local pts = {}
	for i = 0, 16 do
		local t = math.rad(90 * i / 16)
		table.insert(pts, { cx - sx * r1 * math.cos(t), cz - sz * r1 * math.sin(t) })
	end
	for i = 16, 0, -1 do
		local t = math.rad(90 * i / 16)
		table.insert(pts, { cx - sx * r0 * math.cos(t), cz - sz * r0 * math.sin(t) })
	end
	return pts
end

-- The truck paths drawn (the simulator's best ways, as checked in motor-row-checks.luau) ----------
-- the junction's corners (motor-row-checks.luau and motor-row-entrance.luau, 2026-12-17): the connector's
-- corner at 30 for rigs going home; the Travel Center's corner kerb at 20 for cars, with a mountable
-- truck apron out to 40 for town trucks' trailers
local CORNER_RIG, CORNER_TOWN, CORNER_APRON = 30, 20, 40
-- with traffic waiting at red lights: rigs use the connector's westbound lane only to x 660 (its stop
-- line at 663), town trucks Gateway Drive's eastbound lane only from x 524 (its stop line at 518)
local STOP_CONNECTOR, STOP_GATEWAY_EB = 663, 518
local rigIn = M.gateIn("wb67", P.LANES[3], "connector")
local rigOut = M.laneOut("wb67", P.LANES[3])
local rigHome = M.junction("wb67", "connector", CORNER_RIG, M.RIG_SWING, STOP_CONNECTOR - 3)
local dieselIn = M.gateIn("wb67", P.LANES[8], "connector")
local townIn = M.gateIn("box", P.LANES[5], "town")
local townHome = M.junction("box", "gateway", CORNER_APRON, 19, STOP_GATEWAY_EB + 6)
assert(rigIn and rigOut and rigHome and dieselIn and townIn and townHome, "a drawn truck path no longer fits")
local function centre(poses, stride, from, to)
	local pts = {}
	for i = from or 1, to or #poses, stride or 4 do table.insert(pts, { poses[i].x, poses[i].z }) end
	table.insert(pts, { poses[to or #poses].x, poses[to or #poses].z })
	return pts
end
local function swept(vkey, poses, col, op)
	add(string.format('<g opacity="%.2f">', op or 0.2))
	for _, poly in sim.footprints(V[vkey], poses, 3) do p.poly(poly, col) end
	add("</g>")
end
local function parked(vkey, lane, northEnd, behind)
	local v = V[vkey]
	local back = if v.wb2 then v.wb2 + v.tro else v.ro
	local z = if northEnd then P.LANE_Z0 + 2 + v.fo + v.wb else P.LANE_Z1 - 2 - back - (behind or 0)
	for _, poly in sim.bodies(v, sim.pose(lane.x, z, 270)) do
		p.poly(poly, C.truck, 'stroke="#33363a" stroke-width="0.8"')
	end
	-- the cab in the company red
	local cab = sim.bodies(v, sim.pose(lane.x, z, 270))[1]
	p.poly(cab, C.red, 'fill-opacity="0.85" stroke="#6d1a1d" stroke-width="0.8"')
end

------------------------------------------------------------------------------------------------
-- The plan
------------------------------------------------------------------------------------------------
add(string.format('<clipPath id="planclip"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f"/></clipPath>', X(X0), Y(ZN), (X1 - X0) * S, (ZS - ZN) * S))
add('<g clip-path="url(#planclip)">')
p.rect(X0, ZN, X1, ZS, C.grass)

-- outside today's world (east of the edge at x 700)
p.rect(700, ZN, X1, ZS, C.outside, 'fill-opacity="0.55"')
-- Maple Creek, south of Gateway Drive
p.rect(X0, -398, X1, ZS, C.water)
p.rect(X0, -400, X1, -398, "#7d6a4a", 'fill-opacity="0.6"')
p.text(250, -386, "Maple Creek", 11, 'fill="#ffffff" font-style="italic" font-weight="600"')
-- Commerce Park (built), north of Commerce Way
p.rect(X0, ZN, 572, -791, C.built)
p.label(380, -822, "Commerce Park (built, unchanged)", 12, "600")
-- the Commons (west edge)
p.rect(X0, -749, 204, -456, C.lawn)
p.label(194, -600, "Westbridge Commons", 10.5, "600", -90)

-- The streets as built
local G = P.GATEWAY
p.rect(X0, G.z0, 594, G.z1, C.asphalt)
p.rect(X0, -786, 594, -754, C.asphalt) -- Commerce Way
p.R(P.LOOP_EAST, C.asphalt)
p.rect(572, ZN, 594, -786, C.asphalt) -- Loop East north of Commerce Way
-- markings: Gateway's bike lanes and centre line, Commerce Way's and Loop East's centre lines
p.rect(X0, -451, 594, -447, "#4f7d58", 'fill-opacity="0.55"')
p.rect(X0, -423, 594, -419, "#4f7d58", 'fill-opacity="0.55"')
p.line({ { X0, -447 }, { 572, -447 } }, "#ffffff", 1)
p.line({ { X0, -423 }, { 594, -423 } }, "#ffffff", 1)
p.line({ { X0, -435.6 }, { 572, -435.6 } }, C.yellow, 1)
p.line({ { X0, -434.4 }, { 572, -434.4 } }, C.yellow, 1)
p.line({ { X0, -770 }, { 572, -770 } }, C.yellow, 1.2)
p.line({ { 583, -754 }, { 583, -456 } }, C.yellow, 1.2, 'stroke-dasharray="8 8"')
p.line({ { 583, ZN }, { 583, -786 } }, C.yellow, 1.2, 'stroke-dasharray="8 8"')
p.text(260, -441, "Gateway Drive", 12, 'fill="#ffffff" font-weight="700"')
p.text(260, -770, "Commerce Way", 12, 'fill="#ffffff" font-weight="700"')
p.text(583, -688, "Westbridge Loop (east side)", 10.5, 'fill="#ffffff" font-weight="700"', -90)
p.text(583, -822, "Westbridge Loop", 10.5, 'fill="#ffffff" font-weight="700"', -90)

-- The Eastgate Connector (later): Gateway's east end out to x 760, then south to Brookhaven Road
local LATER = 'fill-opacity="0.38" stroke="#2f3236" stroke-width="1.2" stroke-dasharray="6 5"'
p.poly({ { 594, -451 }, { 742, -451 }, { 760, -440 }, { 772, -410 }, { 776, ZS }, { 744, ZS }, { 740, -410 }, { 728, -419 }, { 594, -419 } }, C.asphalt, LATER)
p.text(660, -435, "Eastgate Connector (later)", 11, 'fill="#ffffff" font-weight="700"')
p.text(752, -392, "to Brookhaven Road", 9, 'fill="#ffffff" font-weight="600"', -80)
p.line({ { 700, ZN }, { 700, ZS } }, "#2f3236", 1.4, 'stroke-dasharray="10 6"')
p.label(737, -640, "today's world edge (x 700)", 10, "600", -90)

-- Sidewalks
p.rect(X0, -456, 572, -451, C.walk)
p.rect(X0, -419, 572, -414, C.walk)
p.rect(X0, -754, 572, -749, C.walk)
p.rect(X0, -791, 572, -786, C.walk)
local NEW = 'stroke="#2E8B57" stroke-width="1.6" stroke-dasharray="5 3"'
p.R(P.WALK_LOOP_W, C.walk, NEW)
p.R(P.WALK_LOOP_E, C.walk, NEW)
p.rect(599, -456, 700, -451, C.walk, LATER) -- the connector's north walk, later
-- existing street trees on Gateway's south side
for x = 214, 566, 44 do p.tree(x, -406, 6) end

------------------------------------------------------------------------------------------------
-- The west lots: Premier Automotive and Economy Motors on Gateway Drive
------------------------------------------------------------------------------------------------
for _, lot in P.LOTS do p.R(lot, C.lawn) end
p.R(P.MIDWALK, "url(#pavers)")
for x = 216, 352, 30 do p.tree(x, -600, 4.2) end

-- 2. Premier Automotive: glass showroom, a display plaza with a turntable podium, display row
do
	p.rect(208, -524, 283, -462, C.lotA)
	drive(264, 282, -462, -451)
	rowCars(213, 256, -471, 90, 9)
	stalls(208, 9, 6, -524, -506)
	p.rect(253, -524, 262, -506, "url(#hatchB)")
	car(217, -515, 270) car(235, -515, 270)
	car(268, -515, 300) car(278, -513, 300)
	p.rect(208, -546, 283, -524, "url(#pavers)")
	p.circle(245, -535, 8, "#E9E6E1", 'stroke="#8a8a8a" stroke-width="0.8"')
	car(245, -535, 330, C.red)
	car(222, -535, 20) car(269, -535, 160)
	building(P.R(212, 279, -590, -546), "Premier Automotive", "glass showroom")
	glassH(212, 279, -546)
	for _, x in { 216, 238 } do p.tree(x, -459, 4.5) end
	p.line({ { 206, -594 }, { 283, -594 } }, C.hedge, 3)
end

-- 1. Economy Motors: a big display lot, a small sales office and a prep garage
do
	p.rect(287, -568, 359, -462, C.lotA)
	drive(300, 318, -462, -451)
	rowCars(291, 355, -471, 90, 9, 300, 318)
	rowCars(291, 355, -515, 90, 9)
	stalls(287, 9, 8, -542, -524)
	car(296, -533, 270) car(314, -533, 270) car(341, -533, 270)
	building(P.R(325, 357, -594, -570), "sales", nil, 9)
	glassH(325, 357, -570)
	building(P.R(289, 321, -594, -574), "prep (2 bays)", nil, 8.5)
	doorsH(289, 321, -574, 2, 9)
	for _, x in { 333, 355 } do p.tree(x, -459, 4.5) end
	p.label(323, -555, "Economy Motors", 10.5, "700")
end

------------------------------------------------------------------------------------------------
-- The west lots on Commerce Way: Westbridge Auto Service and Motor Row Collision & Recovery
------------------------------------------------------------------------------------------------
-- 4. Westbridge Auto Service: 5 service bays, customer parking, a yard for cars waiting and done
do
	p.rect(208, -743, 283, -700, C.lotA)
	p.rect(268, -700, 283, -611, C.lotA)
	p.rect(208, -641, 283, -607, C.lotA)
	drive(264, 282, -754, -743)
	stalls(208, 9, 6, -743, -725)
	car(213, -734, 270) car(231, -734, 270) car(249, -734, 270)
	building(P.R(212, 266, -698, -645), "Westbridge Auto Service", "office + 5 service bays")
	doorsH(214, 264, -698, 5, 7)
	rowCars(213, 262, -632, 270, 9.5)
	rowCars(213, 262, -616, 90, 9.5)
	for _, x in { 216, 240 } do p.tree(x, -746, 4.5) end
	p.line({ { 206, -605 }, { 283, -605 } }, C.hedge, 3)
end

-- 6. Motor Row Collision & Recovery: repair bays, a paint booth, a fenced yard for the tow trucks
do
	p.rect(287, -743, 359, -700, C.lotA)
	p.rect(345, -700, 359, -611, C.lotA)
	p.rect(287, -646, 359, -607, C.lotA)
	drive(334, 356, -754, -743)
	stalls(287, 9, 5, -743, -725)
	car(292, -734, 270) car(310, -734, 270)
	building(P.R(289, 343, -698, -650), "Collision & Recovery", "3 repair bays + paint booth")
	doorsH(289, 343, -698, 4, 8)
	rowCars(292, 338, -637, 270, 9.2, nil, nil, 15, 7)
	for _, x in { 306, 338 } do
		p.poly(turned(x, -617, 0, 30, 8.5), "#E8E3D6", 'stroke="#33363a" stroke-width="0.7"')
		p.poly(turned(x + 11.5, -617, 0, 7, 8.5), "#E0A020", 'stroke="#33363a" stroke-width="0.7"')
	end
	p.text(322, -611, "tow trucks", 8, 'fill="#1d1d1d" ' .. HALO)
	p.rect(287, -646, 359, -607, "none", 'stroke="#2f3236" stroke-width="1.2" stroke-dasharray="3 2"')
	for _, x in { 292, 316 } do p.tree(x, -746, 4.5) end
	p.line({ { 287, -605 }, { 359, -605 } }, C.hedge, 3)
end

------------------------------------------------------------------------------------------------
-- 7. Westbridge Travel Center
------------------------------------------------------------------------------------------------
do
	-- the planted buffer beside Economy Motors and Collision & Recovery
	p.rect(361, -747, 366, -462, C.lawn)
	p.line({ { 363.5, -745 }, { 363.5, -464 } }, C.hedge, 4)
	-- truck side
	p.R(P.APRON, C.truckA)
	p.R(P.APRON_FLARE, C.truckA)
	p.rect(366, P.LANE_Z0, P.LANES_X1, P.LANE_Z1, C.truckA)
	p.R(P.EXIT_COURT, C.truckA)
	drive(P.TRUCK_GATE.x0, P.TRUCK_GATE.x1, -456, -451)
	drive(567, 572, P.EXIT_GATE.z0, P.EXIT_GATE.z1)
	p.line({ { 368, -749 + 1 }, { 566, -749 + 1 } }, "#8a8478", 2.5) -- a low wall along Commerce Way
	for _, l in P.LANES do
		if l.kind == "park" then
			p.line({ { l.x0, P.LANE_Z0 }, { l.x0, P.LANE_Z1 } }, "#ffffff", 1.2)
			if l.n == 7 then p.line({ { l.x1, P.LANE_Z0 }, { l.x1, P.LANE_Z1 } }, "#ffffff", 1.2) end
		end
		p.text(l.x, P.LANE_Z1 - 4, (if l.kind == "park" then "P" else "D") .. l.n, 8.5, 'fill="#ffffff" font-weight="700"')
	end
	for _, i in P.ISLANDS do p.R(i, C.island) end
	-- the lane board over the lane mouths (a gantry, 16 clear) and the light poles (none in a truck's path)
	p.line({ { 363, P.LANE_Z1 + 1 }, { P.LANES_X1 + 2, P.LANE_Z1 + 1 } }, "#2f3236", 2.2)
	for _, q in { { 364, -520 }, { 364, -600 }, { 364, -660 }, { 364, -720 }, { 507, -610 }, { 507, -650 }, { 511, -560 }, { 533, -500 }, { 440, -746 }, { 520, -746 } } do
		p.circle(q[1], q[2], 1.6, "#FFF6C8", 'stroke="#2f3236" stroke-width="1"')
	end
	-- trucks parked, one to a lane (a second truck behind would be blocked in, so it isn't counted):
	-- 53-ft, 48-ft, (free), 53-ft, (free), a pup, a box truck; a 53-ft at diesel 2
	parked("wb67", P.LANES[1])
	parked("wb62", P.LANES[2])
	parked("wb67", P.LANES[4])
	parked("pup", P.LANES[6])
	parked("box", P.LANES[7])
	parked("wb67", P.LANES[9], true)
	p.text(P.LANES[3].x, -625, "free", 8.5, 'fill="#ffffff" font-style="italic"')
	p.text(P.LANES[5].x, -625, "free", 8.5, 'fill="#ffffff" font-style="italic"')
	p.R(P.DIESEL_CANOPY, "#ffffff", 'fill-opacity="0.22" stroke="#ffffff" stroke-width="1.4" stroke-dasharray="4 3"')
	p.label((P.DIESEL_CANOPY.x0 + P.DIESEL_CANOPY.x1) / 2, P.DIESEL_CANOPY.z0 + 6, "diesel canopy", 8.5, "700")
	-- car side
	p.R(P.DRIVERS_WALK, C.walk)
	building(P.BUILDING, "Travel Center", "store, restrooms, showers, lounge", 10)
	p.rect(P.BUILDING.x0 - 1, -633, P.BUILDING.x0 + 1, -625, C.glass) -- the drivers' door
	glassH(530, 550, P.BUILDING.z1) -- the customer door
	p.rect(512, -600, 567, -514, C.lotA)
	stalls(516, 9.8, 5, -600, -582)
	car(521, -591, 270) car(550, -591, 270)
	drive(567, 572, P.CAR_IN.z0, P.CAR_IN.z1)
	drive(567, 572, P.CAR_OUT.z0, P.CAR_OUT.z1)
	for _, i in P.CAR_ISLANDS do p.R(i, C.island) end
	car(522, -546, 90) car(541, -540, 90) car(557, -546, 90)
	p.R(P.CANOPY, "#ffffff", 'fill-opacity="0.25" stroke="#ffffff" stroke-width="1.4" stroke-dasharray="4 3"')
	p.label(539.5, -527, "car pumps", 8.5, "700")
	p.line({ { 511, -580 }, { 511, -512 } }, C.hedge, 3) -- kerb and planting between trucks and cars
	p.rect(512, -514, 567, -510, C.lawn)
	p.R(P.CORNER, C.lawn)
	-- the entrance (motor-row-entrance.luau): a raised planted island where no truck comes, and a
	-- mountable textured apron where only trailers sweep; the sidewalk marked across the entrance
	p.R(P.ENTRANCE_ISLAND, C.lawn, 'stroke="#E2E0DA" stroke-width="1.4"')
	p.R(P.ENTRANCE_APRON, "url(#mountable)")
	for x = P.TRUCK_GATE.x0 + 1, P.TRUCK_GATE.x1 - 2, 4 do p.rect(x, -455.6, x + 2, -451.4, "#ffffff") end
	p.rect(524.5, -476, 537.5, -474, "#2F5A3C") -- the monument sign
	p.text(531, -480, "sign", 7, 'fill="#1d1d1d" ' .. HALO)
	p.rect(546, -481, 554, -479, "#2f3236") -- the price sign
	p.text(550, -485, "price sign", 7.5, 'fill="#1d1d1d" ' .. HALO)
	p.tree(553, -503, 4.5)
	p.tree(530, -500, 3.5)
	p.label(438, -722, "exit court", 10, "600")
	p.label(438, -520, "truck apron", 10, "600")
	p.label(437, -505, "trucks turn in from Gateway Drive and drive straight into a lane", 8.5, "500")
end

------------------------------------------------------------------------------------------------
-- East of Loop East: 5. Precision Auto Spa, 3. Westbridge Commercial Motors
------------------------------------------------------------------------------------------------
do -- the spa: pay lanes, an express wash tunnel, vacuums, detailing bays
	p.rect(599, -558, 696, -540, C.lotA)
	p.line({ { 601, -549 }, { 676, -549 } }, "#ffffff", 1, 'stroke-dasharray="4 3"')
	p.rect(664, -551, 667, -547, C.island)
	p.rect(599, -540, 634, -526, C.lotA)
	p.rect(599, -526, 620, -490, C.lotA) -- the vacuum bays
	p.rect(620, -526, 634, -462, C.lotA)
	p.rect(620, -474, 696, -462, C.lotA)
	drive(594, 599, -558, -544)
	drive(594, 599, -540, -526)
	building(P.R(678, 694, -540, -474))
	p.text(686, -507, "wash tunnel", 8.5, 'fill="#1d1d1d" font-weight="700" ' .. HALO, -90)
	building(P.R(638, 674, -536, -480), "Precision", "Auto Spa", 9.5)
	doorsV(638, -532, -484, 3, 9)
	stallsZ(-524, 8, 4, 601, 618)
	car(610, -520, 180) car(610, -504, 180)
	car(646, -553, 0) car(626, -553, 0) car(626, -544.5, 0)
	-- the junction's rounded corner (later) takes the lot's south-west corner: kept as planting
	local fp, fcx, fcz = filletPts(594, -451, 1, -1, CORNER_RIG)
	p.poly(fp, C.asphalt, LATER)
	p.poly(walkArc(fcx, fcz, 1, -1, CORNER_RIG - 5, CORNER_RIG), C.walk, LATER)
	p.tree(611, -478, 5)
	p.tree(667, -459, 4.5)
	p.tree(688, -459, 4.5)
end

do -- commercial motors (motor-row-commercial.luau): a showroom, a 3-bay truck service building, one
	-- driveway, and one of each commercial vehicle on show in 3 rows south of every truck move
	local CM = P.CM
	p.rect(599, -747, 698, -570, C.lotA)
	drive(594, 599, CM.DRIVE.z0, CM.DRIVE.z1)
	building(CM.SHOWROOM, "Commercial Motors", "sales showroom", 9.5)
	glassH(CM.SHOWROOM.x0, CM.SHOWROOM.x1, CM.SHOWROOM.z1)
	p.R(CM.SHOW_WALK, C.walk)
	building(CM.SERVICE, "truck service", "bays 1–2 trucks, 3 light duty", 9.5)
	for _, bx in CM.BAYS do p.rect(bx - CM.DOOR / 2, CM.SERVICE.z1 - 1, bx + CM.DOOR / 2, CM.SERVICE.z1 + 1, "url(#rollup)", 'stroke="#2f3236" stroke-width="0.5"') end
	-- 4 customer spaces, nose in to the showroom: the first accessible, with its hatched aisle
	local sz0, sz1 = CM.STALL_Z[1], CM.STALL_Z[2]
	p.rect(CM.STALL_X[1] + CM.STALL_W, sz0, CM.STALL_X[2], sz1, "url(#hatchB)")
	p.rect(CM.STALL_X[1] + 2.5, sz0 + 6, CM.STALL_X[1] + 6.5, sz0 + 10, "#2F5DA8")
	for k, sx in CM.STALL_X do
		p.line({ { sx, sz0 }, { sx, sz1 } }, "#ffffff", 1.2)
		p.line({ { sx + CM.STALL_W, sz0 }, { sx + CM.STALL_W, sz1 } }, "#ffffff", 1.2)
		if k > 1 and k < 4 then car(sx + CM.STALL_W / 2, sz0 + 9, 270) end
	end
	-- the vehicles on show (facing the Loop)
	local SHORT = {
		["Box truck"] = "box", ["Refrigerated box truck"] = "reefer box", ["Day cab tractor"] = "day cab",
		["Sleeper tractor"] = "sleeper", ["Heavy-duty pickup"] = "HD pickup", ["Utility truck"] = "utility",
		["Courier van"] = "courier", ["Standard pickup"] = "pickup", ["Cargo van"] = "cargo van",
		["28-ft pup trailer"] = "pup trailer",
	}
	for _, v in CM.SHOW do
		local name, cx, cz, h, len, wid = v[1], v[2], v[3], v[4], v[5], v[6]
		p.poly(turned(cx, cz, h, len, wid), if name == "28-ft pup trailer" then "#E8E3D6" else C.truck, 'stroke="#33363a" stroke-width="0.7"')
		if name ~= "28-ft pup trailer" then
			local cab = math.min(9, len * 0.32)
			p.poly(turned(cx - len / 2 + cab / 2, cz, h, cab, wid), "#1F3A5F", 'fill-opacity="0.85"')
		end
		p.text(cx + 2, cz, SHORT[name] or name, 6.5, 'fill="#1d1d1d" font-weight="600"')
	end
	p.label(648, -617, "one of each on show", 8.5, "700")
	p.rect(599, -568, 698, -560, C.lawn)
	for x = 612, 690, 26 do p.tree(x, -564, 4.2) end
end

-- The commercial fleet yard: reserved (2026-12-17), not to be built yet; the Commerce Way corridor kept open
p.rect(599, -786, 698, -749, "url(#spare)")
p.rect(599, ZN, 698, -791, "url(#spare)")
p.rect(599, ZN, 698, -786, "none", 'stroke="#7a6b3a" stroke-width="1.4" stroke-dasharray="6 4"')
p.label(648, -767.5, "kept open: Commerce Way's future extension", 8.5, "600")
p.label(648, -834, "reserved: commercial fleet yard", 10.5, "700")
p.label(648, -822, "(not built yet) 99 × 238, to z −1029", 9, "600")
p.line({ { 648, -806 }, { 648, -846 } }, "#7a6b3a", 2, 'marker-end="url(#ah-spare)"')

-- The junction of Gateway Drive, Loop East and the connector: traffic control (motor-row-entrance.luau)
do
	-- the Travel Center's corner: a mountable truck apron out to radius 40 for town trucks' trailers,
	-- the kerb for cars at radius 20, and the sidewalk carried round behind the apron
	local ap, acx, acz = filletPts(572, -451, -1, -1, CORNER_APRON)
	p.poly(ap, "url(#mountable)")
	local fp = filletPts(572, -451, -1, -1, CORNER_TOWN)
	p.poly(fp, C.asphalt)
	p.poly(walkArc(acx, acz, -1, -1, CORNER_APRON - 5, CORNER_APRON), C.walk, NEW)
	-- the crossing over the Loop, just north of the apron, and the keep-clear box on the northbound lane
	p.rect(572, -497, 594, -491, C.asphalt)
	for x = 573, 592, 3 do p.rect(x, -496.5, x + 1.5, -491.5, "#ffffff") end
	p.rect(583.3, -490, 593.7, -452, "url(#keepclear)")
	p.text(588.5, -471, "KEEP CLEAR", 6.5, 'fill="#ffffff" font-weight="800"', -90)
	-- stop lines: the Loop southbound, Gateway Drive eastbound (set back to x 518), the connector
	-- westbound (later: set back to x 663, beyond the rig's swing)
	p.line({ { 572.5, -499 }, { 582.5, -499 } }, "#ffffff", 2.2)
	p.line({ { STOP_GATEWAY_EB, -434.5 }, { STOP_GATEWAY_EB, -423.5 } }, "#ffffff", 2.2)
	p.text(STOP_GATEWAY_EB - 3, -413, "stop line", 7.5, 'fill="#1d1d1d" text-anchor="end" ' .. HALO)
	p.line({ { STOP_CONNECTOR, -446.5 }, { STOP_CONNECTOR, -435.5 } }, "#ffffff", 2.2, 'stroke-dasharray="3 2"')
	p.text(STOP_CONNECTOR, -456, "stop line (later)", 7.5, 'fill="#1d1d1d" ' .. HALO)
	-- the signals (with the connector)
	for _, q in { { 569.5, -500 }, { 566, -416 }, { 628, -456 } } do p.circle(q[1], q[2], 2, "#2f3236", 'stroke="#F2C230" stroke-width="1"') end
end

------------------------------------------------------------------------------------------------
-- Circulation
------------------------------------------------------------------------------------------------
swept("wb67", rigIn.poses, FLOW.rig, 0.17)
swept("wb67", rigOut.poses, FLOW.rig, 0.17)
swept("wb67", rigHome.poses, FLOW.rig, 0.17)
p.flow(centre(rigIn.poses, 4), "rig", nil, 2.4)
p.flow(centre(dieselIn.poses, 4), "rig", "7 4", 1.8)
p.flow(centre(rigOut.poses, 4), "rig", nil, 2.4)
p.flow(centre(rigHome.poses, 4), "rig", nil, 2.4)
p.flow(centre(townIn.poses, 4), "town", "7 4", 2.2)
p.flow(centre(townHome.poses, 4), "town", "7 4", 2.2)
-- cars at the Travel Center: in from Loop East, the store or the pumps, out by the south driveway
p.flow({ { 588.5, -470 }, { 588.5, -573 }, { 545, -573 } }, "car", nil, 2)
p.flow({ { 545, -570 }, { 534, -566 }, { 534, -522 }, { 566, -522 }, { 577, -518 }, { 577.5, -500 } }, "car", nil, 2)
-- cars into the dealerships and shops
p.flow({ { 230, -429 }, { 268, -429 }, { 273, -445 }, { 273, -490 } }, "car", nil, 1.8)
p.flow({ { 280, -429 }, { 305, -429 }, { 309, -445 }, { 309, -490 } }, "car", nil, 1.8)
p.flow({ { 230, -762 }, { 268, -762 }, { 273, -748 }, { 273, -712 } }, "car", nil, 1.8)
p.flow({ { 320, -762 }, { 340, -762 }, { 345, -748 }, { 345, -712 } }, "car", nil, 1.8)
p.flow({ { 588.5, -500 }, { 588.5, -551 }, { 610, -551 } }, "car", nil, 1.8)
p.flow({ { 588.5, -600 }, { 588.5, -642 }, { 606, -642 }, { 606, -696 } }, "car", nil, 1.8) -- into Commercial Motors
p.flow({ { 577.5, -735 }, { 577.5, -658 }, { 600, -655 }, { 640, -662 }, { 656.5, -690 }, { 656.5, -735 } }, "town", "7 4", 2) -- a truck into bay 1
p.label(596.5, -649, "driveway", 6.5, "600", -90)
-- people walking
p.flow({ { 196, -600 }, { 356, -600 } }, "walk", "5 4", 2)
p.flow({ { 509, -598 }, { 509, -626 }, { 512, -629 } }, "walk", "5 4", 2)

------------------------------------------------------------------------------------------------
-- Lot lines and tags
------------------------------------------------------------------------------------------------
local LOTLINE = 'stroke="#1d1d1d" stroke-width="1.3"'
for _, lot in P.LOTS do p.R(lot, "none", LOTLINE) end
p.tag(214, -583, "2")
p.tag(323, -582, "1")
p.tag(217, -717, "4")
p.tag(299, -716, "6")
p.tag(529, -614, "7")
p.tag(606, -484, "5")
p.tag(640, -688, "3")
p.label(465, -700, "Westbridge Travel Center", 12, "800")

-- north arrow and scale bar
add(string.format('<g transform="translate(%.1f,%.1f)"><circle r="17" fill="#ffffff" fill-opacity="0.9"/><polygon points="0,-14 7,6 0,1 -7,6" fill="#222"/><text y="-19" font-size="12" font-weight="800" text-anchor="middle">N</text></g>', X(764) - 16, Y(-835)))
do
	local bx, by = X(196), Y(-380)
	box(bx - 6, by - 22, 100 * S + 30, 32, "#ffffff", 'fill-opacity="0.9" rx="3"')
	for k = 0, 3 do box(bx + k * 25 * S, by, 25 * S, 6, if k % 2 == 0 then "#222" else "#fff", 'stroke="#222" stroke-width="0.8"') end
	text(bx, by - 6, "0", 10)
	text(bx + 100 * S, by - 6, "100 studs (≈ 100 ft)", 10, 'text-anchor="end" fill="#1d1d1d"')
end
add("</g>")
add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" stroke="#2f3236" stroke-width="1.2"/>', X(X0), Y(ZN), (X1 - X0) * S, (ZS - ZN) * S))

------------------------------------------------------------------------------------------------
-- Title and the key
------------------------------------------------------------------------------------------------
text(20, 32, "Motor Row: the revised site plan (Milestone 12.4, for your approval)", 22, 'fill="#1d1d1d" font-weight="800"')
text(20, 56, "Seven businesses on Gateway Drive, Commerce Way and Westbridge Loop (east side). Drawn to scale from the place's own street positions; the truck paths are the simulator's (53-ft rig shown). Nothing is built yet.", 12, 'fill="#444"')
text(20, 72, "No change to gameplay, pay, XP or progression.", 12, 'fill="#444"')

local KX, ky = 1222, 96
text(KX, ky, "Key", 15, 'fill="#1d1d1d" font-weight="800"')
ky += 14
local function sw(fill, extra, label, kind)
	if kind then
		add(string.format('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="2.6" %s marker-end="url(#ah-%s)"/>', KX, ky + 7, KX + 30, ky + 7, FLOW[kind], extra or "", kind))
	else
		box(KX, ky, 30, 14, fill, extra)
	end
	text(KX + 40, ky + 11, label, 11.5)
	ky += 20
end
sw(C.roof, 'stroke="#4A4E53" stroke-width="1.2"', "building (bay doors shown as dark bars)")
sw(C.lotA, "", "display lot, parking and drives (white lines: parking spaces)")
sw("url(#pavers)", "", "plaza and the walk from the Commons")
sw(C.truckA, "", "Travel Center truck apron, lanes and exit court")
sw("url(#mountable)", "", "mountable truck apron (only trailer wheels cross it)")
sw("#ffffff", 'fill-opacity="0.4" stroke="#888" stroke-dasharray="4 3"', "fuel canopy (pump islands dark)")
sw(C.walk, NEW, "new sidewalk; white bars: a marked crossing")
sw(C.concrete, 'stroke="#9a9ea3"', "driveway across a sidewalk")
sw(C.lawn, "", "planting; trees and hedges in dark green; lights: pale dots")
sw("url(#spare)", 'stroke="#7a6b3a" stroke-dasharray="6 4"', "reserved land (fleet yard; Commerce Way's extension)")
sw(C.asphalt, LATER, "the Eastgate Connector and its corner (later)")
sw(FLOW.rig, 'fill-opacity="0.4"', "53-ft rig's swept path (the simulator's)")
sw(nil, nil, "highway rigs: in, park, out, home to the connector", "rig")
sw(nil, 'stroke-dasharray="7 4"', "town trucks (pup, box truck)", "town")
sw(nil, nil, "cars", "car")
sw(nil, 'stroke-dasharray="5 4"', "people walking", "walk")

ky += 6
text(KX, ky, "The seven businesses (concepts approved 2026-12-17)", 14, 'fill="#1d1d1d" font-weight="800"')
ky += 6
local function biz(n, name, size, what)
	ky += 14
	add(string.format('<circle cx="%d" cy="%d" r="9" fill="%s"/><text x="%d" y="%d" font-size="10.5" text-anchor="middle" dominant-baseline="central" fill="#fff" font-weight="800">%s</text>', KX + 9, ky - 4, C.red, KX + 9, ky - 4, n))
	text(KX + 26, ky, name, 12, 'fill="#1d1d1d" font-weight="700"')
	text(1640, ky, size, 11, 'fill="#444" text-anchor="end"')
	ky = lines(KX + 26, ky + 15, what, 10.5, 13, 'fill="#333"')
end
local function dims(r) return string.format("%d × %d", math.floor(r.x1 - r.x0 + 0.5), math.floor(r.z1 - r.z0 + 0.5)) end
local L = P.LOTS
biz("1", "Economy Motors", dims(L.economy), { "about 13 cars on show, sales office, 2-bay prep garage" })
biz("2", "Premier Automotive", dims(L.premier), { "glass showroom, display plaza with a turntable podium" })
biz("3", "Westbridge Commercial Motors", dims(L.commercial), {
	"one of each commercial vehicle on show (10), showroom,",
	"3 service bays (2 truck, 1 light duty), one driveway",
})
biz("4", "Westbridge Auto Service", dims(L.service), { "5 service bays, customer parking, a waiting yard" })
biz("5", "Precision Auto Spa", dims(L.spa), { "express wash tunnel, 2 pay lanes, vacuums, 3 detail bays" })
biz("6", "Motor Row Collision & Recovery", dims(L.collision), { "3 repair bays, paint booth, fenced tow-truck yard" })
biz("7", "Westbridge Travel Center", dims(L.travel), {
	"7 truck parking lanes (one truck each) and 2 diesel lanes,",
	"4 car pumps, store, restrooms, showers, drivers' lounge;",
	"trucks by Gateway Drive, cars by their own driveways",
})

ky += 8
text(KX, ky, "Checked in the simulator", 14, 'fill="#1d1d1d" font-weight="800"')
ky = lines(KX, ky + 17, {
	"Travel Center: all 9 lanes in and out for the 53-ft and 48-ft",
	"rigs, the pup and the box truck, trucks parked either side;",
	"7 independent spaces (no truck parked behind another).",
	"Entrance: cabs use x 367–514; the rest is apron and island.",
	"Commercial Motors: box, reefer box, sleeper, day cab into and",
	"out of bays 1–2, vans all 3, past the vehicles on show.",
	"Junction (signals, with the connector): rigs turn home on",
	"their own green; the connector's stop line set back to",
	"x 663, a keep-clear box on the Loop; town trucks turn",
	"right onto Gateway Drive over the corner's truck apron,",
	"with its eastbound stop line set back to x 518.",
}, 10.5, 13, 'fill="#333"')

ky += 6
text(KX, ky, "For your decision", 14, 'fill="#1d1d1d" font-weight="800"')
ky = lines(KX, ky + 17, {
	"• Town trucks turning right onto Gateway Drive: the truck",
	"   apron on the corner and the stop line set back (as drawn)",
	"• The divided truck entrance (picture 24)",
}, 10.5, 13, 'fill="#333"')

-- write
local defs = {}
FLOW.spare = "#7a6b3a"
for name, col in FLOW do
	table.insert(defs, string.format('<marker id="ah-%s" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="%s"/></marker>', name, col))
end
local pats = {
	'<pattern id="pavers" width="8" height="8" patternUnits="userSpaceOnUse"><rect width="8" height="8" fill="#D8CDB4"/><path d="M0,7.6 H8 M7.6,0 V8" stroke="#B8AD94" stroke-width="0.7"/></pattern>',
	'<pattern id="rollup" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#4E5257"/><path d="M0,2.6 H10" stroke="#2f3236" stroke-width="0.7"/></pattern>',
	'<pattern id="spare" width="9" height="9" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="9" height="9" fill="#E9E1C0"/><path d="M0,0 V9" stroke="#C8B979" stroke-width="2"/></pattern>',
	'<pattern id="mountable" width="6" height="4" patternUnits="userSpaceOnUse"><rect width="6" height="4" fill="#9A5B45"/><rect width="2.6" height="1.6" fill="#A8664F"/><rect x="3" y="2" width="2.6" height="1.6" fill="#8E523E"/></pattern>',
	'<pattern id="keepclear" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="6" fill="#6F6F73"/><path d="M0,0 V6" stroke="#F2C230" stroke-width="1.4"/></pattern>',
	'<pattern id="hatchB" width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="5" height="5" fill="#7C7D81"/><path d="M0,0 V5" stroke="#5B8BD6" stroke-width="1.6"/></pattern>',
}
local svg = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s%s</defs><rect width="%d" height="%d" fill="#ffffff"/>', W, H, W, H, table.concat(defs), table.concat(pats), W, H)
local path = "docs/world/westbridge/22-motor-row-site-plan.svg"
fs.writeFile(path, svg .. table.concat(out, "\n") .. "</svg>")
print(path, W .. "x" .. H)

-- the land table for the plan document
local total = 0
for key, lot in P.LOTS do
	local a = (lot.x1 - lot.x0) * (lot.z1 - lot.z0)
	total += a
	print(string.format("%-12s %-34s %s  %6.0f sq studs", key, lot.name, dims(lot), a))
end
print(string.format("all seven lots: %.0f sq studs", total))
