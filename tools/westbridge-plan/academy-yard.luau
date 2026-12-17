-- (FOR APPROVAL) Westbridge Transportation & Logistics Academy, site 36: the yard for Class A and
-- Class B. Draws the layout (academy-layout.luau) to scale with the swept paths the truck
-- simulator found (academy-check.luau runs first and prints every check), the fleet to scale, the
-- checks and what they mean. Planning only; nothing in the game reads this, and nothing is built.
--   lune run tools/westbridge-plan/academy-yard
-- Writes docs/world/westbridge/16-transport-academy-yard.svg.
-- World studs: north is -Z (drawn up), east is +X. Roads were read from Grind Line Test on 2026-12-16.

local fs = require("@lune/fs")
local sim = require("./truck-sim")
local L = require("./academy-layout")
local best = require("./academy-check")
local V = sim.vehicles

local C = {
	grass = "#7BA05B", lawn = "#8FB86A", park = "#6F9A52", asphalt = "#6F6F73", walk = "#C9CCD1",
	court = "#A9ADB2", pad = "#8E9297", hedge = "#4F7A3B", warehouse = "#E1E6EA", acad = "#F4E9D4",
	roof = "#5E6670", line = "#F5D76E", cone = "#F08A24", text = "#1D1D1D", white = "#FFFFFF",
	truck = "#F4F4F2", A = "#1F7A3A", void = "#3A3F47",
}
local PATH = { inn = "#2F6FB0", out = "#7B3FA0", dock = "#D2691E", offset = "#1F8A70", bay = "#B03A48" }

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local function sheet(W, H)
	local s = { out = {}, W = W, H = H }
	function s.add(str) table.insert(s.out, str) end
	function s.text(x, y, str, size, extra)
		s.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" xml:space="preserve" %s>%s</text>', x, y, tostring(size or 12), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function s.lines(x, y, list, size, gap, extra)
		for i, str in list do s.text(x, y + (i - 1) * gap, str, size, extra) end
		return y + #list * gap
	end
	function s.write(path)
		local defs = {}
		for name, col in PATH do
			table.insert(defs, string.format('<marker id="ah-%s" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="%s"/></marker>', name, col))
		end
		table.insert(defs, '<marker id="ah-flow" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="4" markerHeight="4" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#ffffff"/></marker>')
		table.insert(defs, '<pattern id="void" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="10" height="10" fill="#3A3F47"/><path d="M0,0 V10" stroke="#555B64" stroke-width="2"/></pattern>')
		table.insert(defs, '<pattern id="hatchAcc" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V6" stroke="#2E5FA8" stroke-width="1.2" opacity="0.7"/></pattern>')
		table.insert(defs, '<pattern id="canopy" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V8" stroke="#5E6670" stroke-width="1" opacity="0.35"/></pattern>')
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s</defs><rect width="%d" height="%d" fill="#fbfaf7"/>', s.W, s.H, s.W, s.H, table.concat(defs), s.W, s.H)
		fs.writeFile(path, head .. table.concat(s.out, "\n") .. "</svg>")
		print(path, s.W .. "x" .. s.H)
	end
	return s
end

-- A plan panel: X(a) = ox + a * sc, Y(b) = oy + b * sc (world z, north up).
local function panel(sh, left, top, x0, z0, sc)
	local p = { sc = sc }
	local ox, oy = left - x0 * sc, top - z0 * sc
	local function X(a) return ox + a * sc end
	local function Y(b) return oy + b * sc end
	p.X, p.Y = X, Y
	function p.rect(a0, b0, a1, b1, fill, extra)
		local xa, xb = X(math.min(a0, a1)), X(math.max(a0, a1))
		local ya, yb = Y(math.min(b0, b1)), Y(math.max(b0, b1))
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', xa, ya, xb - xa, yb - ya, fill, extra or ""))
	end
	function p.box(r, fill, extra) p.rect(r.x0, r.z0, r.x1, r.z1, fill, extra) end
	function p.line(pts, stroke, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, w, extra or ""))
	end
	function p.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function p.dot(a, b, rpx, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(a), Y(b), rpx, fill, extra or ""))
	end
	function p.text(a, b, str, size, extra)
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(a), Y(b), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.vtext(a, b, str, size, extra)
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" text-anchor="middle" dominant-baseline="central" transform="rotate(-90 %.1f %.1f)" %s>%s</text>', X(a), Y(b), tostring(size or 10), X(a), Y(b), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.tag(a, b, n, col, rpx)
		p.dot(a, b, rpx or 8, col, 'stroke="#ffffff" stroke-width="1.8"')
		p.text(a, b, n, (rpx or 8) * 1.2, 'fill="#ffffff" font-weight="800"')
	end
	-- a vehicle's outline at a pose (tractor and trailer)
	function p.vehicle(v, pose, fill, stroke, extra, sw)
		for _, poly in sim.bodies(v, pose) do
			p.poly(poly, fill, string.format('stroke="%s" stroke-width="%.1f" %s', stroke, sw or 1, extra or ""))
		end
	end
	-- the swept path of a run: outlines every `stride` poses, the end pose drawn solid
	function p.swept(v, poses, col, stride)
		for _, poly in sim.footprints(v, poses, stride) do
			p.poly(poly, "none", string.format('stroke="%s" stroke-width="0.8" opacity="0.45"', col))
		end
	end
	return p
end

local function north(sh, x, y)
	sh.add(string.format('<g transform="translate(%.0f,%.0f)"><circle r="17" cy="-2" fill="#ffffff" opacity="0.85"/><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="16" font-size="11" font-weight="700" text-anchor="middle">N</text></g>', x, y))
end
local function scaleBar(sh, x, y, px, label)
	sh.add(string.format('<g transform="translate(%.0f,%.0f)"><rect width="%.1f" height="6" fill="#fff" stroke="#222"/><rect width="%.1f" height="6" fill="#222"/><text x="%.1f" y="-4" font-size="11" text-anchor="end">%s</text></g>', x, y, px, px / 2, px, label))
end

local function fmt(c) return if c then string.format("%.1f", c) else "no" end

------------------------------------------------------------------------------------------------
local sh = sheet(1760, 1580)
sh.text(20, 36, "Westbridge Transportation & Logistics Academy: the yard for Class A and Class B (approved 2026-12-16; rechecked for the 28-ft pup 2026-12-17)", 22, 'font-weight="700"')
sh.text(20, 60, "Site 36 (approved 2026-12-16), 104 × 416. Fleet: 2 vans, 2 box trucks, 2 tractor-trailers for Class A (a day cab with a 28-ft pup trailer, 40.5 long; it replaced a 33-ft trailer on 2026-12-16).", 12.5, 'fill="#444"')
sh.text(20, 79, "Every move was checked with a truck turning simulator against the buildings, columns, fences, kerbs and parked trucks. Drawn to scale; north is up. Nothing is built.", 12.5, 'fill="#444"')

-- Panel 1: the yard ------------------------------------------------------------------------------
local X0, Z0, X1, Z1 = -708, -888, -560, -440
local S = 3.0
local T1 = 112
sh.text(20, 102, "The layout, with the checked paths of a tractor-trailer", 15, 'font-weight="700"')
sh.add(string.format('<clipPath id="clip1"><rect x="20" y="%d" width="%.0f" height="%.0f"/></clipPath><g clip-path="url(#clip1)">', T1, (X1 - X0) * S, (Z1 - Z0) * S))
local p = panel(sh, 20, T1, X0, Z0, S)
local function base(p, X0, Z0, X1, Z1, docked)
p.rect(X0, Z0, X1, Z1, C.grass)
p.rect(X0, Z0, L.EDGE, Z1, "url(#void)")
p.vtext(-704, -560, "the world's edge (invisible wall)", 9, 'fill="#ffffff"')
-- roads
p.rect(-594, Z0, -572, -451, C.asphalt) -- the Loop
p.rect(-594, -451, X1, -419, C.asphalt) -- Gateway Drive
p.rect(-594, -786, X1, -754, C.asphalt) -- Commerce Way
p.line({ { -583, Z0 }, { -583, -786 } }, C.line, 1, 'stroke-dasharray="6 5"')
p.line({ { -583, -754 }, { -583, -451 } }, C.line, 1, 'stroke-dasharray="6 5"')
p.line({ { -572, -770 }, { X1, -770 } }, C.line, 1)
p.line({ { -572, -435 }, { X1, -435 } }, C.line, 1)
p.rect(-572, -791, X1, -786, C.walk)
p.rect(-572, -754, X1, -749, C.walk)
p.rect(-572, -456, X1, -451, C.walk)
p.rect(-572, -884, X1, -791, "#DCD6CA", 'opacity="0.6"')
p.vtext(-564, -838, "Sawyer (site 9)", 8, 'fill="#333"')
p.rect(-572, -749, X1, -656, "#DCD6CA", 'opacity="0.6"')
p.vtext(-564, -702, "The Copper Spoon", 8, 'fill="#333"')
p.rect(-572, -650, X1, -556, "#DCD6CA", 'opacity="0.6"')
p.vtext(-564, -603, "Keystone Foods", 8, 'fill="#333"')
p.rect(-572, -550, X1, -456, "#DCD6CA", 'opacity="0.6"')
p.vtext(-564, -503, "WB Produce", 8, 'fill="#333"')
p.vtext(-588, -620, "Westbridge Loop", 9.5, 'fill="#ffffff" font-weight="700"')
p.text(-566, -775, "Commerce", 6.5, 'fill="#ffffff" font-weight="700"')
p.text(-566, -765, "Way", 6.5, 'fill="#ffffff" font-weight="700"')
p.text(-576, -445.5, "Gateway Drive", 6.5, 'fill="#ffffff" font-weight="700"')

-- the site: planting and fence on the west, the frontage walk on the east
p.rect(L.PLANT.x0, L.SITE.z0, L.PLANT.x1, L.SITE.z1, C.hedge)
p.line({ { L.SITE.x0, L.SITE.z0 }, { L.SITE.x0, L.SITE.z1 } }, "#2b3a22", 1.6)
p.rect(L.WALK.x0, L.SITE.z0, L.WALK.x1, L.SITE.z1, C.walk)
p.rect(L.PLANT.x1, L.SITE.z1 - 0.01, L.FENCE, L.SITE.z1 + 4, C.hedge) -- south hedge to Gateway Drive
-- paving: the yard and the truck court
p.rect(L.PAVE.x0, L.LOT_FENCE, L.PAVE.x1, L.SITE.z1, C.court)
p.rect(L.WH.x1, L.WH.z1, L.PAVE.x1, L.LOT_FENCE, C.court)
-- the building: academy (north) and training warehouse, one building
p.box(L.ACAD, C.acad, 'stroke="#5E4329" stroke-width="1.4"')
p.box(L.WH, C.warehouse, 'stroke="#333" stroke-width="1.4"')
p.text(-671, -862, "academy building", 9, 'fill="#222" font-weight="800"')
p.text(-671, -853, "classrooms · offices", 7.5, 'fill="#333"')
p.text(-671, -845, "48 × 44, two storeys", 7.5, 'fill="#333"')
p.text(-671, -818, "training warehouse", 9, 'fill="#222" font-weight="800"')
p.text(-671, -809, "48 × 52 · racks · 13 aisles", 7.5, 'fill="#333"')
p.text(-671, -801, "forklift bay and practice lane", 7.5, 'fill="#333"')
for i, x in L.DOCKS do
	p.rect(x - 4.5, L.DOCK_FACE - 1.5, x + 4.5, L.DOCK_FACE + 0.5, "#3D4146")
	p.text(x, L.DOCK_FACE - 6, "dock " .. i, 6.5, 'fill="#7a5c00" font-weight="700"')
end
p.rect(L.GROUND_DOOR - 4.5, L.DOCK_FACE - 1, L.GROUND_DOOR + 4.5, L.DOCK_FACE + 1, "#f5c242")
p.text(L.GROUND_DOOR, L.DOCK_FACE - 6, "ground door", 6.5, 'fill="#7a5c00"')
-- car park, gate 1
p.box(L.LOT, C.asphalt)
for i = 0, 9 do
	local z = L.LOT.z0 + 2 + i * 9
	if z <= L.LOT.z1 - 1 then p.line({ { L.LOT.x0, z }, { L.LOT.x0 + 16, z } }, "#ffffff", 0.7) end
end
for _, z in { -874, -865, -856, -847, -838, -816, -807, -798 } do
	p.line({ { L.LOT.x1 - 16, z }, { L.LOT.x1, z } }, "#ffffff", 0.7)
end
p.rect(L.LOT.x0, -874, L.LOT.x0 + 16, -865, "#2e5fa8", 'opacity="0.6"')
p.rect(L.LOT.x0, -865, L.LOT.x0 + 16, -860, "url(#hatchAcc)")
p.rect(L.LOT.x0, -860, L.LOT.x0 + 16, -851, "#2e5fa8", 'opacity="0.6"')
p.vtext(-620, -846, "parking · 16 spaces", 7.5, 'fill="#ffffff"')
p.line({ { L.WH.x1, L.LOT_FENCE }, { L.FENCE, L.LOT_FENCE } }, "#333", 1.2)
p.line({ { L.FENCE, L.SITE.z0 }, { L.FENCE, L.GATE1.z0 } }, "#333", 1.2)
p.line({ { L.FENCE, L.GATE1.z1 }, { L.FENCE, L.GATE2.z0 } }, "#333", 1.2)
p.line({ { L.FENCE, L.GATE2.z1 }, { L.FENCE, L.SITE.z1 } }, "#333", 1.2)
p.rect(L.FENCE, L.GATE1.z0, -594, L.GATE1.z1, C.asphalt)
p.rect(L.FENCE, L.GATE2.z0, -594, L.GATE2.z1, C.court)

-- the skills pad
p.box(L.PAD, C.pad)
for _, r in { L.ALLEY, L.OFFSET } do
	p.box(r, "none", 'stroke="#ffffff" stroke-width="1"')
end
for z = L.ALLEY.z0, L.ALLEY.z1, 10 do
	p.dot(L.ALLEY.x0, z, 1.8, C.cone)
	p.dot(L.ALLEY.x1, z, 1.8, C.cone)
	p.dot(L.OFFSET.x1, z, 1.8, C.cone)
end
p.vtext(-688, -633, "alley 14 × 134", 8.5, 'fill="#ffffff" font-weight="700"')
p.vtext(-674, -633, "offset lane 14 × 134", 8.5, 'fill="#ffffff" font-weight="700"')
p.text(-678, -564, "skills pad 34 × 172", 7.5, 'fill="#ffffff" font-weight="700"')
-- the return lane
p.box(L.RETURN, "#9FA3A8")
for z = L.RETURN.z1 - 20, L.RETURN.z0 + 20, -40 do
	p.line({ { (L.RETURN.x0 + L.RETURN.x1) / 2, z }, { (L.RETURN.x0 + L.RETURN.x1) / 2, z - 14 } }, "#ffffff", 1.6, 'marker-end="url(#ah-flow)"')
end
p.vtext(-653.5, -590, "return lane, one way", 7.5, 'fill="#ffffff" font-weight="700"')
-- the inspection and securement bay
p.rect(L.INSPECT.x0, L.INSPECT.z0, L.SECURE.x1, L.INSPECT.z1, "url(#canopy)", 'stroke="#5E6670" stroke-width="1.2" stroke-dasharray="4 2"')
for _, z in { L.INSPECT.z0, L.INSPECT.z0 + 30, L.INSPECT.z1 } do
	for _, x in { L.INSPECT.x0 - 0.5, L.INSPECT.x1 + 0.5 } do p.rect(x - 0.6, z - 0.6, x + 0.6, z + 0.6, "#333") end
end
p.box(L.DECK, "#8B6B4A", 'stroke="#4a3520" stroke-width="0.8"')
p.rect(-601, L.SECURE.z0 + 4, -599, L.SECURE.z1 - 4, "#C98B26")
p.vtext(-635, -620, "inspection bay 20 × 60", 7.5, 'fill="#222" font-weight="700"')
p.vtext(-611.25, -644.5, "flatbed deck", 6.5, 'fill="#ffffff"')
p.text(-611, -673, "securement", 7, 'fill="#222" font-weight="700"')
-- the fleet shed and its vehicles
p.box(L.SHED, "#8E949A", 'stroke="#444" stroke-width="1.2"')
for _, b in L.BAYS do
	p.line({ { b.x0, L.SHED.z0 }, { b.x0, L.SHED.z1 } }, "#ffffff", 0.8)
	local v = V[b.key]
	local cx = (b.x0 + b.x1) / 2
	p.vehicle(v, sim.poseFromRear(v, cx, L.SHED.z1 - 3, -90), C.truck, "#2F6FB0")
end
p.text(-647, -514.5, "fleet shed · 6 covered bays 16 wide", 7.5, 'fill="#222" font-weight="700"')
-- trucks at the docks: a tractor-trailer at dock 1, a box truck at dock 2
if docked then
p.vehicle(V.pup, sim.poseFromRear(V.pup, L.DOCKS[1], L.DOCK_FACE + 0.5, 90), C.truck, "#2F6FB0")
p.vehicle(V.box, sim.poseFromRear(V.box, L.DOCKS[2], L.DOCK_FACE + 0.5, 90), C.truck, "#2F6FB0")
end
end
base(p, X0, Z0, X1, Z1, true)

-- the checked paths (tractor-trailer)
local function path(key, col)
	local f = best[key]
	if f then p.swept(V.pup, f.poses, col, 4) end
end
path("in_pup", PATH.inn)
path("out_pup", PATH.out)
path("offset_pup", PATH.offset)
local d1 = best.dock1_pup
if d1 then p.swept(V.pup, d1.poses, PATH.dock, 4) end
local b2 = best.bay2
if b2 then p.swept(V.pup, b2.poses, PATH.bay, 4) end

-- gates and tags
p.tag(-591, (L.GATE2.z0 + L.GATE2.z1) / 2, "2", PATH.inn, 8)
p.tag(-591, (L.GATE1.z0 + L.GATE1.z1) / 2, "1", "#6A4C93", 8)
p.text(-596, -878, "site 36", 9, 'fill="#ffffff" font-weight="800" stroke="#1F7A3A" stroke-width="2.5" paint-order="stroke" text-anchor="end"')
sh.add("</g>")
north(sh, 20 + (X1 - X0) * S - 26, T1 + 30)
scaleBar(sh, 24, T1 + (Z1 - Z0) * S + 22, 50 * S, "50 studs")

-- the key under panel 1
do
	local ky = T1 + (Z1 - Z0) * S + 44
	local keys = {
		{ PATH.inn, "In at gate 2 from Commerce Way, straight into the inspection bay" },
		{ PATH.out, "Out: up the return lane, right through gate 2 into the eastbound lane" },
		{ PATH.dock, "Backing onto dock 1 (sight side), with a truck at dock 2" },
		{ PATH.offset, "Offset backing on the pad, from the alley into the next lane" },
		{ PATH.bay, "Backing into fleet bay 2, every other bay full" },
	}
	for i, k in keys do
		local y = ky + (i - 1) * 17
		sh.add(string.format('<rect x="24" y="%d" width="26" height="9" fill="none" stroke="%s" stroke-width="2"/>', y - 7, k[1]))
		sh.text(58, y + 1, k[2], 10.5, 'fill="#222"')
	end
end

-- Right side --------------------------------------------------------------------------------------
local RX = 492
local y = 112

-- The answer
sh.add(string.format('<rect x="%d" y="%d" width="1250" height="168" fill="#EEF5EA" stroke="#1F7A3A" stroke-width="1.5" rx="6"/>', RX - 10, y - 4))
sh.text(RX, y + 18, "Yes: Class A and Class B both fit in 104 × 416, with tractor-trailers (a day cab and a 28-ft pup) and these changes inside the site", 15, 'font-weight="700" fill="#1F7A3A"')
sh.lines(RX, y + 42, {
	"1. The academy building and the training warehouse become one building at the quiet north end. Its two docks face the yard.",
	"2. The yard runs one way: in at gate 2, down through a covered inspection bay to the fleet shed; out of the shed, up a return lane and out at gate 2.",
	"3. The skills pad becomes two 14-wide coned lanes, 134 long, on the west side. Its north end is shared with the docks, so the pad and the docks take turns.",
	"4. The fleet parks under a six-bay shed at the Gateway Drive end, with the tractor-trailers in bays 2 and 3.",
	"The site doesn't need to grow. Gates 1 and 2, the planting along the world's edge and the 4-wide frontage walk stay as approved.",
	"A highway tractor-trailer (a 48- or 53-ft trailer) doesn't fit: it can't leave by gate 2, and the pad would need about 260. That would need a bigger site.",
}, 11.5, 19, 'fill="#222"')
y = y + 186

-- The fleet, to scale
sh.text(RX, y + 6, "The fleet, to scale (studs)", 14, 'font-weight="700"')
do
	local fp = panel(sh, RX, y + 22, 0, -12, S)
	local x = 0
	local fleet = {
		{ V.van, "van ×2", "8.7 × 19.7" },
		{ V.box, "box truck ×2", "9.5 × 35 (Class B)" },
		{ V.pup, "day cab + 28-ft pup ×2", "9.5 × 40.5 (Class A)" },
		{ V.wb62, "highway rig, 48-ft trailer", "67.5 long: does not fit" },
	}
	for i, f in fleet do
		local v = f[1]
		local pose = sim.poseFromRear(v, x, 0, 0)
		fp.vehicle(v, pose, if i == 4 then "none" else C.truck, if i == 4 then "#999" else "#2F6FB0", if i == 4 then 'stroke-dasharray="3 2"' else "")
		fp.text(x + v.length / 2, 9, f[2], 9.5, 'fill="#222" font-weight="700"')
		fp.text(x + v.length / 2, 14.5, f[3], 9, 'fill="#555"')
		x += v.length + 14
	end
end
y = y + 112

-- The checks
sh.text(RX, y + 6, "Every move checked: the smallest gap in studs to anything solid (\"no\" = it doesn't fit)", 14, 'font-weight="700"')
do
	local cols = { RX, RX + 520, RX + 610, RX + 715, RX + 860 }
	local hy = y + 30
	for i, h in { "Move", "Van", "Box truck", "Pup (Class A)", "Highway rig (comparison)" } do
		sh.text(cols[i], hy, h, 11, 'font-weight="700" fill="#222"')
	end
	local function c(key) local f = best[key]; return if f then f.c else nil end
	local rows = {
		{ "Gate 2 in, from Commerce Way into the inspection bay", c("in_van"), c("in_box"), c("in_pup"), c("in_wb62") },
		{ "Through the inspection bay (20 wide), to the columns", 4.7, 4.2, 4.2, "—" },
		{ "Gate 2 out, from the return lane into the eastbound lane", c("out_van"), c("out_box"), c("out_pup"), c("out_wb62") },
		{ "Backing onto dock 1, a tractor-trailer at dock 2", "—", c("dock1_box"), c("dock1_pup"), c("dock1_wb62") },
		{ "Backing onto dock 2, a tractor-trailer at dock 1", "—", c("dock2_box"), c("dock2_pup"), c("dock2_wb62") },
		{ "Straight-line backing in the 14-wide alley, each side", 2.7, 2.2, 2.2, "—" },
		{ "Offset backing into the next lane, within the pad", c("offset_van"), c("offset_box"), c("offset_pup"), c("offset_wb62") },
		{ "Backing into its own fleet bay, the other bays full", math.min(c("bay1") or 0, c("bay6") or 0), math.min(c("bay4") or 0, c("bay5") or 0), math.min(c("bay2") or 0, c("bay3") or 0), "—" },
		{ "U-turn on the open yard: width needed (97 available)", best.uturn_van, best.uturn_box, best.uturn_pup, best.uturn_wb62 },
	}
	for r, row in rows do
		local ry = hy + 20 + (r - 1) * 18
		if r % 2 == 1 then sh.add(string.format('<rect x="%d" y="%.0f" width="1240" height="18" fill="#f0eee8"/>', RX - 6, ry - 13)) end
		sh.text(cols[1], ry, row[1], 11, 'fill="#333"')
		for i = 2, 5 do
			local v = row[i]
			local s = if type(v) == "number" then string.format("%.1f", v) elseif v == nil then "no" else tostring(v)
			local col = if v == nil then 'fill="#B03A48" font-weight="700"' else 'fill="#222"'
			sh.text(cols[i], ry, s, 11, col)
		end
	end
	y = hy + 20 + #rows * 18 + 4
	sh.lines(RX, y, {
		"Gaps of 1.5 or more count as clear. Trucks are the game's widths (9.5; vans 8.7). Turning is from the standard US design vehicles (AASHTO), which turn",
		"wider than the game's trucks will, so these results are on the safe side. Backing is checked by driving the same path forwards: a truck backing in",
		"passes through exactly the same positions. Every check sits in tools/westbridge-plan/academy-check.luau and can be run again.",
	}, 10.5, 15, 'fill="#555"')
	y = y + 3 * 15 + 10
end

-- What else was asked
do
	local half = 620
	local col1 = {
		{ "The two docks take both", true },
		"Dock height 3.8 (about 46 in) is the standard height for dry trailers",
		"and city delivery trucks alike, so box trucks and tractor-trailers both",
		"back onto the same docks. Doors 9 × 10.8, 14 apart.",
		"A truck backs onto either dock with a tractor-trailer on the other,",
		"using up to 80 of the yard in front of the docks.",
		{ "Inspection and securement", true },
		"A covered drive-through bay (20 × 60) just inside gate 2: the walk-",
		"round inspection, under lights on a level floor. Beside it, a",
		"securement station: a flatbed deck (9.5 × 33) for straps, chains and",
		"binders, and a gear rack. Box trucks and trailers practise load bars",
		"and straps at the docks, where the forklift course loads them.",
		{ "The Certified Forklift Operator credential", true },
		"Unchanged: the same course, its three stages and its rules, one",
		"credential for every Commerce Park warehouse. The forklift course",
		"uses the training warehouse and the docks, as approved.",
	}
	local col2 = {
		{ "Mobile-friendly widths", true },
		"Pad lanes 14 for a 9.5-wide truck (2.2 each side; the real test gives",
		"1.75 ft). Inspection bay 20. Shed bays 16. Return lane 15. Every move",
		"above leaves at least 1.5; the gates and the inspection bay 4.2 or more.",
		{ "On the road (outside the site)", true },
		"Commerce Park's square corners A, B and C, and gate 2's (G), are",
		"approved for rounding (picture 17; not built), so Class A can drive",
		"the streets too. For the pup, A and B can be smaller (12 and 13",
		"instead of 15), for your approval; C (20) and G (12) stay. The",
		"round the other way (left turns) already works on today's streets.",
		"Vans make every turn today; box trucks touch the kerb at B and C.",
		{ "Not done", true },
		"Nothing is built or changed in Grind Line Test. No new gameplay,",
		"pay or XP; Maplewood and Server Authority unchanged; Sawyer's",
		"construction is not affected.",
	}
	local function block(x, list)
		local yy = y + 14
		for _, item in list do
			if type(item) == "table" then
				yy += 6
				sh.text(x, yy, item[1], 13, 'font-weight="700" fill="#222"')
			else
				sh.text(x, yy, item, 11, 'fill="#333"')
			end
			yy += 15.5
		end
		return yy
	end
	local a = block(RX, col1)
	local b = block(RX + half, col2)
	y = math.max(a, b) + 6
end

-- How the courses would use it, and what changed from picture 15
do
	sh.add(string.format('<rect x="%d" y="%.0f" width="1240" height="1" fill="#bbb"/>', RX - 6, y))
	y += 24
	sh.text(RX, y, "How the courses would use it (a later design; no mechanics now)", 14, 'font-weight="700"')
	sh.text(RX + 620, y, "What changed from the approved location picture (15)", 14, 'font-weight="700"')
	sh.lines(RX, y + 22, {
		"Forklift (unchanged): the training warehouse, then loading a truck at a dock.",
		"Driving, in the order of the real skills test, for Class B (box truck) and",
		"Class A (tractor-trailer); vans are the first step:",
		"1. Walk-round inspection in the inspection bay.",
		"2. Straight-line and offset backing on the pad, both directions (one",
		"    direction is the sight side, the other the blind side).",
		"3. Alley docking at the two real docks.",
		"4. Cargo securement at the deck or at a dock.",
		"5. Road practice round Commerce Park: vans and box trucks only, as above.",
	}, 11, 15.5, 'fill="#333"')
	sh.lines(RX + 620, y + 22, {
		"· The academy building and the warehouse are joined (they were two",
		"   buildings). The car park moves to the east side, still off gate 1.",
		"· The docks still face the yard, now beside the way out.",
		"· The pad is two long lanes instead of a wide pad and separate",
		"   parallel-parking boxes. The current test folds parallel parking into",
		"   offset backing; it can still be practised in the offset lane.",
		"· New: the inspection and securement bay, the return lane, the shed.",
		"· Gates 1 and 2, the planting, the walk and the site's size: unchanged.",
	}, 11, 15.5, 'fill="#333"')
	y = y + 22 + 9 * 15.5 + 14
end

-- Close-ups: the two docks and the fleet shed, every checked path ------------------------------
do
	sh.add(string.format('<rect x="%d" y="%.0f" width="1240" height="1" fill="#bbb"/>', RX - 6, y))
	y += 24
	sh.text(RX, y, "Close-ups: backing onto each dock with a tractor-trailer at the other, and into every fleet bay", 14, 'font-weight="700"')
	local DS = 2.75
	local views = {
		{ title = "Dock 1: tractor-trailer (orange), box truck (blue)", x0 = -702, z0 = -794, x1 = -594, z1 = -676,
			paths = { { "dock1_pup", V.pup, PATH.dock }, { "dock1_box", V.box, PATH.inn } }, parked = { { V.pup, L.DOCKS[2] } } },
		{ title = "Dock 2: tractor-trailer (orange), box truck (blue)", x0 = -702, z0 = -794, x1 = -594, z1 = -676,
			paths = { { "dock2_pup", V.pup, PATH.dock }, { "dock2_box", V.box, PATH.inn } }, parked = { { V.pup, L.DOCKS[1] } } },
		{ title = "The six fleet bays, each with the others full", x0 = -702, z0 = -576, x1 = -594, z1 = -456, paths = {}, shed = true },
	}
	for i, vw in views do
		local left = RX + (i - 1) * 330
		local top = y + 26
		sh.text(left, y + 18, vw.title, 10.5, 'fill="#333" font-weight="700"')
		local id = "clipd" .. i
		sh.add(string.format('<clipPath id="%s"><rect x="%d" y="%.0f" width="%.0f" height="%.0f"/></clipPath><g clip-path="url(#%s)">', id, left, top, (vw.x1 - vw.x0) * DS, (vw.z1 - vw.z0) * DS, id))
		local q = panel(sh, left, top, vw.x0, vw.z0, DS)
		base(q, vw.x0, vw.z0, vw.x1, vw.z1, false)
		if vw.parked then
			for _, pk in vw.parked do
				q.vehicle(pk[1], sim.poseFromRear(pk[1], pk[2], L.DOCK_FACE + 0.5, 90), C.truck, "#2F6FB0")
			end
		end
		for _, pa in vw.paths do
			local f = best[pa[1]]
			if f then
				q.swept(pa[2], f.poses, pa[3], 3)
				q.vehicle(pa[2], f.poses[1], "none", pa[3], nil, 1.6)
			end
		end
		if vw.shed then
			for bi, b in L.BAYS do
				local f = best["bay" .. bi]
				if f then q.swept(V[b.key], f.poses, if bi % 2 == 1 then PATH.bay else PATH.out, 4) end
			end
		end
		sh.add("</g>")
		sh.add(string.format('<rect x="%d" y="%.0f" width="%.0f" height="%.0f" fill="none" stroke="#999"/>', left, top, (vw.x1 - vw.x0) * DS, (vw.z1 - vw.z0) * DS))
	end
	local bottom = y + 26 + math.max((-676 + 794), (-456 + 576)) * DS
	sh.lines(RX, bottom + 18, {
		string.format("Dock 1 uses up to %.0f of the yard in front of the dock, dock 2 up to %.0f, so the docks share the pad's north end. Bays: the van and the first tractor-trailer back in from the", best.dock1_pup and best.dock1_pup.depth or 0, best.dock2_pup and best.dock2_pup.depth or 0),
		"blind side (bays 1 and 2, next to the west fence); the others from the sight side. The pups need 46–48 in front of the shed, which the yard keeps clear.",
	}, 10.5, 15, 'fill="#555"')
	y = bottom + 18 + 2 * 15 + 8
end

-- Sources
sh.add(string.format('<rect x="%d" y="%.0f" width="1240" height="1" fill="#bbb"/>', RX - 6, y))
sh.lines(RX, y + 18, {
	"Sources: AASHTO design vehicles WB-40, WB-62, WB-67 and SU-30 (Chester County Planning Commission; Iowa DOT Design Manual 6A-2). Dock heights and apron",
	"depth (Rite-Hite, citing the American Trucking Associations; Link Logistics). The CDL skills test pad (Pennsylvania CDL manual, section 12; Georgia DDS; Massachusetts RMV).",
	"The 28-ft pup: its kingpin setting from the Wabash operator's manual; its length, width and single axle from dealer listings of 28-ft pups.",
}, 10.5, 15, 'fill="#555"')

sh.H = math.max(sh.H, math.ceil(y + 76))
sh.write("docs/world/westbridge/16-transport-academy-yard.svg")
