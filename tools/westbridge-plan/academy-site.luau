-- (APPROVED 2026-12-16) Westbridge Transportation & Logistics Academy: where it goes. Its yard zoning
-- (scaled for box trucks) is replaced by academy-yard.luau, picture 16, for Class A and Class B.
-- Draws one sheet: Commerce Park and the land west of Westbridge Loop with the candidate sites, the
-- recommended site's zoning (the yard, the training warehouse, the docks, the trucks, the classrooms),
-- the gates and truck routes, a key map of all of Westbridge, and the comparison of the candidates.
-- Planning only; nothing in the game reads this, and nothing is built.
--   lune run tools/westbridge-plan/academy-site
-- Writes docs/world/westbridge/15-transport-academy-location.svg.
-- World studs as in the greybox: north is -Z (drawn up), east is +X. Ground top is 0.
-- Roads, plots and the world's edge were read from Grind Line Test on 2026-12-16.

local fs = require("@lune/fs")

-- The world (studs) ------------------------------------------------------------------------------
local EDGE = -700 -- the world's west edge: an invisible wall; nothing is built or drawn beyond it
local LOOP = { x0 = -594, x1 = -572 } -- Westbridge Loop (west), z -1341..-451
local GATEWAY = { z0 = -451, z1 = -419 } -- Gateway Drive
local COMMERCE = { z0 = -786, z1 = -754 } -- Commerce Way
local SERVICE = { x0 = -412, x1 = -388, z0 = -856, z1 = -451, r = 22 } -- the Service Road, turning circle at its north end
local LINEAR = { x0 = -600, x1 = -200, z0 = -910, z1 = -880 } -- the Linear Park buffer
local BOUNDARY = -600 -- Westbridge's district line (the greybox's boundary kerb)

-- Commerce Park's plots (MILESTONE_12_3_PLAN.md section 3); state as of 2026-12-16
local PLOTS = {
	{ n = "5", name = "WB Produce", x0 = -572, x1 = -412, z0 = -550, z1 = -456, state = "built" },
	{ n = "31", name = "Keystone Foods", x0 = -572, x1 = -412, z0 = -650, z1 = -556, state = "built" },
	{ n = "7", name = "The Copper Spoon", x0 = -572, x1 = -412, z0 = -754, z1 = -656, state = "built" },
	{ n = "9", name = "Sawyer Lumber (being built)", x0 = -572, x1 = -412, z0 = -880, z1 = -791, state = "building" },
	{ n = "6", name = "Star Laundry", x0 = -388, x1 = -205, z0 = -550, z1 = -456, state = "built" },
	{ n = "32", name = "Brightwater Linen", x0 = -388, x1 = -205, z0 = -650, z1 = -556, state = "built" },
	{ n = "8", name = "Event equipment rental", x0 = -388, x1 = -205, z0 = -754, z1 = -656, state = "planned" },
	{ n = "10", name = "Logistics and warehousing", x0 = -388, x1 = -205, z0 = -880, z1 = -791, state = "planned" },
}

-- The candidates
local SITE = { x0 = -698, x1 = -594, z0 = -876, z1 = -460 } -- A, recommended: site 36, 104 x 416
local CAND_B = { x0 = -392, x1 = -200, z0 = -754, z1 = -656 } -- B: site 8's plot, 192 x 98
local CAND_C = { x0 = 594, x1 = 698, z0 = -760, z1 = -460 } -- C: the east edge beside Motor Row, 104 x 300
local ANNEX = { x0 = -130, x1 = -55, z0 = -1314, z1 = -1240 } -- 16a, the reserved training annex (released)

-- The recommended site's zones (all inside SITE; the inner fence is at x -598) --------------------
local FENCE = -598
local PAD = { x0 = -698, x1 = -652, z0 = -616, z1 = -476 } -- skills pad 46 x 140
local ALLEY = { x0 = -666, x1 = -652, z0 = -571, z1 = -521 } -- the 14-wide alley, 50 long, in the pad
local PARK = { x0 = -648, x1 = -598, z0 = -616, z1 = -476 } -- parallel parking 50 x 140
local BOX_A = { x0 = -648, x1 = -634, z0 = -569, z1 = -522 } -- driver side, 14 x 47
local BOX_B = { x0 = -612, x1 = -598, z0 = -569, z1 = -522 } -- conventional, 14 x 47
local ACCESS = { z0 = -640, z1 = -616 } -- the range's access lane, 24 wide
local BAYS = { x0 = -698, x1 = -614, z0 = -680, z1 = -640 } -- six fleet bays 14 x 40
local APRON = { x0 = -698, x1 = -598, z0 = -744, z1 = -680 } -- in front of the docks, 64 deep
local SIDE = { x0 = -614, x1 = -598, z0 = -744, z1 = -616 } -- the lane between the court and the range
local WH = { x0 = -698, x1 = -634, z0 = -792, z1 = -744 } -- training warehouse 64 x 48
local DOCKS = { -684, -670 } -- dock door centres (x) on its south face, 9 wide, 14 apart
local THROAT = { x0 = -634, x1 = -598, z0 = -792, z1 = -744 } -- Gate 2's lane into the court
local GATE2 = { z0 = -784, z1 = -756 } -- straight across from Commerce Way
local LOT = { x0 = -698, x1 = -658, z0 = -872, z1 = -796 } -- parking, 14 spaces (2 accessible)
local LANE1 = { x0 = -658, x1 = -598, z0 = -832, z1 = -818 } -- Gate 1's car lane
local GATE1 = { z0 = -832, z1 = -818 } -- opposite Sawyer's customer entrance
local ACAD = { x0 = -654, x1 = -606, z0 = -872, z1 = -838 } -- academy building 48 x 34, two storeys

local C = {
	grass = "#7BA05B", lawn = "#8FB86A", park = "#6F9A52", asphalt = "#6F6F73", walk = "#C9CCD1",
	apron = "#B8B8B8", pad = "#8E9297", court = "#A3A7AB", built = "#DCD6CA", planned = "#F4F2EC",
	homes = "#EFE3BF", void = "#3A3F47", hedge = "#4F7A3B", warehouse = "#E1E6EA", acad = "#F4E9D4",
	text = "#1D1D1D", white = "#FFFFFF", cone = "#F08A24", line = "#F5D76E",
	A = "#1F7A3A", B = "#D9822B", Cc = "#8E44AD", annex = "#7A7A7A",
	district = { commons = "#A9CF8A", commerce = "#F3C99A", motor = "#E8A3A0", downtown = "#A9C4E6", business = "#9ED6CF", residential = "#F1E2A6" },
}
local FLOW = { truck = "#2F6FB0", practice = "#B8622A", car = "#6A4C93", walk = "#2E8B57", fork = "#3B464E" }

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
		for name, col in FLOW do
			table.insert(defs, string.format('<marker id="ah-%s" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="%s"/></marker>', name, col))
		end
		table.insert(defs, '<pattern id="hatchA" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V8" stroke="#1F7A3A" stroke-width="1.4" opacity="0.35"/></pattern>')
		table.insert(defs, '<pattern id="hatchB" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(-45)"><path d="M0,0 V8" stroke="#D9822B" stroke-width="1.4" opacity="0.45"/></pattern>')
		table.insert(defs, '<pattern id="hatchAcc" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V6" stroke="#2E5FA8" stroke-width="1.2" opacity="0.6"/></pattern>')
		table.insert(defs, '<pattern id="void" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="10" height="10" fill="#3A3F47"/><path d="M0,0 V10" stroke="#555B64" stroke-width="2"/></pattern>')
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
	function p.circle(a, b, r, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(a), Y(b), r * sc, fill, extra or ""))
	end
	function p.dot(a, b, rpx, fill, extra) -- a fixed-size dot (cones, tags)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(a), Y(b), rpx, fill, extra or ""))
	end
	function p.text(a, b, str, size, extra)
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(a), Y(b), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.vtext(a, b, str, size, extra) -- reads upwards
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" text-anchor="middle" dominant-baseline="central" transform="rotate(-90 %.1f %.1f)" %s>%s</text>', X(a), Y(b), tostring(size or 10), X(a), Y(b), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.flow(pts, kind, dashed, w)
		p.line(pts, FLOW[kind], w or 2.8, string.format('marker-end="url(#ah-%s)" %s opacity="0.92"', kind, dashed and ('stroke-dasharray="' .. dashed .. '"') or ""))
	end
	function p.tag(a, b, n, col, rpx)
		p.dot(a, b, rpx or 8, col, 'stroke="#ffffff" stroke-width="1.8"')
		p.text(a, b, n, (rpx or 8) * 1.25, 'fill="#ffffff" font-weight="800"')
	end
	return p
end

local function north(sh, x, y)
	sh.add(string.format('<g transform="translate(%.0f,%.0f)"><circle r="17" cy="-2" fill="#ffffff" opacity="0.85"/><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="16" font-size="11" font-weight="700" text-anchor="middle">N</text></g>', x, y))
end

local function scaleBar(sh, x, y, px, label)
	sh.add(string.format('<g transform="translate(%.0f,%.0f)"><rect width="%.1f" height="6" fill="#fff" stroke="#222"/><rect width="%.1f" height="6" fill="#222"/><text x="%.1f" y="-4" font-size="11" text-anchor="end">%s</text></g>', x, y, px, px / 2, px, label))
end

------------------------------------------------------------------------------------------------
local sh = sheet(1760, 1530)
sh.text(20, 36, "Westbridge Transportation & Logistics Academy: the location, approved 2026-12-16", 22, 'font-weight="700"')
sh.text(20, 60, "Forklift training and commercial driving (CDL) in one academy, sharing a training warehouse, loading docks, training trucks and an outdoor maneuvering yard.", 12.5, 'fill="#444"')
sh.text(20, 79, "Approved: the empty land between Westbridge Loop and the world's west edge (A, site 36), now part of Commerce Park. The yard zoning here is replaced by picture 16 (Class A and Class B). Nothing is built.", 12.5, 'fill="#444"')

-- Panel 1: Commerce Park and the land west of the Loop -------------------------------------------
local X0, Z0, X1, Z1 = -724, -964, -184, -404
local S1 = 1.6
sh.text(20, 102, "Where: Commerce Park and the land west of Westbridge Loop", 15, 'font-weight="700"')
local p = panel(sh, 20, 112, X0, Z0, S1)
p.rect(X0, Z0, X1, Z1, C.grass)
p.rect(X0, Z0, EDGE, Z1, "url(#void)") -- beyond the world's edge
p.vtext(-712, -700, "the world ends here today (invisible wall at x -700)", 10, 'fill="#ffffff"')
-- Westbridge Residential and the Linear Park
p.rect(BOUNDARY, Z0, X1, LINEAR.z0, C.homes)
p.rect(-572, -940, -412, -918, "#E2CD8E", 'stroke="#8a7440" stroke-width="1"')
p.rect(-572, -964, -412, -942, "#E2CD8E", 'stroke="#8a7440" stroke-width="1"')
p.text(-492, -929, "townhomes (site 27)", 9.5, 'fill="#5a4a1e" font-weight="700"')
p.text(-300, -940, "Westbridge Residential", 11, 'fill="#5a4a1e" font-weight="700"')
p.box(LINEAR, C.park)
p.rect(-600, LINEAR.z0, -594, LINEAR.z1, C.park)
p.text(-330, -895, "Linear Park (buffer to the homes)", 10, 'fill="#ffffff" font-weight="700"')
-- roads
p.rect(LOOP.x0, Z0, LOOP.x1, GATEWAY.z0, C.asphalt)
p.line({ { -583, Z0 }, { -583, -452 } }, C.line, 1, 'stroke-dasharray="7 6"')
p.rect(LOOP.x0, GATEWAY.z0, X1, GATEWAY.z1, C.asphalt)
p.line({ { -594, -435 }, { X1, -435 } }, C.line, 1)
p.rect(LOOP.x0, COMMERCE.z0, X1, COMMERCE.z1, C.asphalt)
p.line({ { -572, -770 }, { X1, -770 } }, C.line, 1)
p.rect(SERVICE.x0, SERVICE.z0, SERVICE.x1, SERVICE.z1, C.asphalt)
p.circle(-400, SERVICE.z0, SERVICE.r, C.asphalt)
p.circle(-400, SERVICE.z0, 6, C.lawn)
p.rect(-572, -456, X1, -451, C.walk)
p.rect(-572, -754, X1, -749, C.walk)
p.rect(-572, -791, X1, -786, C.walk)
p.vtext(-583, -900, "Westbridge Loop", 10, 'fill="#ffffff" font-weight="700"')
p.text(-300, -435, "Gateway Drive (from the bridge and the Commons)", 10.5, 'fill="#ffffff" font-weight="700"')
p.text(-300, -770, "Commerce Way", 10.5, 'fill="#ffffff" font-weight="700"')
p.vtext(-400, -600, "Service Road", 10, 'fill="#ffffff" font-weight="700"')
-- the district line
p.line({ { BOUNDARY, Z1 }, { BOUNDARY, LINEAR.z0 } }, "#7d4fa0", 1.6, 'stroke-dasharray="3 4"')
-- Commerce Park's plots
for _, q in PLOTS do
	local fill = (q.state == "built") and C.built or C.planned
	local extra = (q.state == "built") and 'stroke="#555" stroke-width="1.4"' or 'stroke="#555" stroke-width="1.4" stroke-dasharray="6 4"'
	p.rect(q.x0, q.z0, q.x1, q.z1, fill, extra)
	local cx, cz = (q.x0 + q.x1) / 2, (q.z0 + q.z1) / 2
	p.text(cx, cz - 6, q.n, 13, 'fill="#333" font-weight="800"')
	p.text(cx, cz + 9, q.name, 9.5, 'fill="#333"')
end
-- the loading aprons and parking strips (as built)
for _, z in { { -550, -456 }, { -650, -556 }, { -749, -656 } } do
	p.rect(-452, z[1], -412, z[2], C.apron, 'opacity="0.75"')
	p.rect(-388, z[1], -348, z[2], C.apron, 'opacity="0.75"')
	p.rect(-572, z[1], -556, z[2], "#8a8a8e", 'opacity="0.75"')
end
-- Sawyer's concept footprint (store and timber shed) and site 10's greybox block
p.rect(-516, -854, -452, -810, "#B9875A", 'opacity="0.55"')
p.rect(-564, -880, -520, -844, "#B9875A", 'opacity="0.35"')
p.rect(-376, -880, -230, -831, "#c7c2b6", 'opacity="0.7"')
p.rect(-388, -826, -205, -791, C.apron, 'opacity="0.6"')
p.text(-300, -808, "site 10's truck court", 9, 'fill="#333"')
-- candidate B
p.box(CAND_B, "url(#hatchB)", 'stroke="' .. C.B .. '" stroke-width="3" stroke-dasharray="9 5"')
p.tag(-216, -671, "B", C.B, 9)
-- candidate A, the recommendation
p.box(SITE, "url(#hatchA)", 'stroke="' .. C.A .. '" stroke-width="3.2"')
p.rect(SITE.x0, SITE.z0, SITE.x1, SITE.z1, C.A, 'opacity="0.10"')
local W3 = 'fill="#ffffff" font-weight="800" stroke="#1F7A3A" stroke-width="3" paint-order="stroke"'
local W2 = 'fill="#ffffff" font-weight="700" stroke="#1F7A3A" stroke-width="2.5" paint-order="stroke"'
p.tag(-646, -612, "A", C.A, 11)
p.text(-646, -590, "recommended", 10.5, W3)
p.text(-646, -578, "site 36", 10.5, W3)
p.text(-646, -566, "104 × 416", 10.5, W3)
p.text(-646, -510, "the yard", 9.5, W2)
p.text(-646, -718, "warehouse · docks", 9.5, W2)
p.text(-646, -706, "training trucks", 9.5, W2)
p.text(-646, -840, "classrooms · offices", 9.5, W2)
p.text(-646, -828, "parking", 9.5, W2)
-- routes: the road-practice round (Commerce Way, the Service Road, Gateway Drive, the Loop)
p.flow({ { -604, -759 }, { -405, -759 }, { -405, -441 }, { -578, -441 }, { -578, -778 }, { -604, -778 } }, "practice", nil, 3.2)
-- trucks: straight across from Commerce Way to site 10's truck court
p.flow({ { -560, -767 }, { -300, -767 }, { -300, -792 } }, "truck", "7 4", 2.6)
-- gates
p.tag(-596, -770, "2", FLOW.truck, 8)
p.tag(-596, -825, "1", FLOW.car, 8)
p.vtext(-606, -660, "Westbridge's district line", 9, 'fill="#5d3a7a"')
north(sh, 20 + (X1 - X0) * S1 - 24, 140)
scaleBar(sh, 24, 112 + (Z1 - Z0) * S1 + 22, 100 * S1, "100 studs")

-- the key for panel 1
do
	local ky = 112 + (Z1 - Z0) * S1 + 44
	local kx = 24
	local keys = {
		{ "practice", nil, "Road practice round Commerce Park: about 1,050 studs; Commerce Way, the Service Road, Gateway Drive, the Loop" },
		{ "truck", "7 4", "Trucks to the real docks: site 10's truck court about 300 along Commerce Way, Sawyer's docks about 260" },
	}
	for i, k in keys do
		local y = ky + (i - 1) * 19
		sh.add(string.format('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="3" %s marker-end="url(#ah-%s)"/>', kx, y, kx + 34, y, FLOW[k[1]], k[2] and ('stroke-dasharray="' .. k[2] .. '"') or "", k[1]))
		sh.text(kx + 44, y + 4, k[3], 11, 'fill="#222"')
	end
	local y = ky + 2 * 19
	sh.add(string.format('<rect x="%d" y="%d" width="22" height="11" fill="%s" stroke="#555"/>', kx + 6, y - 6, C.built))
	sh.text(kx + 44, y + 4, "built and approved", 11, 'fill="#222"')
	sh.add(string.format('<rect x="%d" y="%d" width="22" height="11" fill="%s" stroke="#555" stroke-dasharray="4 3"/>', kx + 186, y - 6, C.planned))
	sh.text(kx + 216, y + 4, "planned or being built", 11, 'fill="#222"')
	sh.add(string.format('<rect x="%d" y="%d" width="22" height="11" fill="url(#hatchA)" stroke="%s" stroke-width="2"/>', kx + 380, y - 6, C.A))
	sh.text(kx + 410, y + 4, "A: recommended", 11, 'fill="#222"')
	sh.add(string.format('<rect x="%d" y="%d" width="22" height="11" fill="url(#hatchB)" stroke="%s" stroke-width="2" stroke-dasharray="5 3"/>', kx + 520, y - 6, C.B))
	sh.text(kx + 550, y + 4, "B: site 8's plot", 11, 'fill="#222"')
	sh.text(kx + 660, y + 4, "C: on the key map", 11, 'fill="#222"')
end

-- Panel 2: the recommended site's zoning --------------------------------------------------------
local QX0, QZ0, QX1, QZ1 = -708, -884, -584, -440
local S2 = 2.45
local L2, T2 = 906, 112
sh.text(L2, 102, "A: site 36, first zoning (replaced by picture 16)", 15, 'font-weight="700"')
local g = panel(sh, L2, T2, QX0, QZ0, S2)
g.rect(QX0, QZ0, QX1, QZ1, C.grass)
g.rect(QX0, QZ0, EDGE, QZ1, "url(#void)")
g.rect(LOOP.x0, QZ0, QX1, QZ1, C.asphalt) -- the Loop
g.rect(LOOP.x0, GATEWAY.z0, QX1, QZ1, C.asphalt) -- Gateway Drive
g.rect(-594, COMMERCE.z0, QX1, COMMERCE.z1, C.asphalt)
g.rect(-600, QZ0, -594, LINEAR.z1, C.park)
g.vtext(-589, -660, "Westbridge Loop", 9.5, 'fill="#ffffff" font-weight="700"')
g.text(-640, -445.5, "Gateway Drive", 9.5, 'fill="#ffffff" font-weight="700"')
g.text(-589, -770, "→", 12, 'fill="#ffffff" font-weight="700"')
g.text(-640, -880, "Linear Park", 8.5, 'fill="#ffffff"')
-- site, fence, frontage walk
g.box(SITE, "#c9d7b8")
g.rect(FENCE, SITE.z0, SITE.x1, SITE.z1, C.walk)
g.rect(SITE.x0, SITE.z1 - 4, FENCE, SITE.z1, C.hedge)
g.rect(SITE.x0, SITE.z0, FENCE, SITE.z0 + 4, C.hedge)
g.rect(SITE.x0, SITE.z0, SITE.x0 + 2, SITE.z1, C.hedge)
-- the range: skills pad and parallel parking
g.box(PAD, C.pad)
g.box(PARK, C.pad)
g.rect(PAD.x0, ACCESS.z0, FENCE, ACCESS.z1, C.court)
g.rect(ALLEY.x0, ALLEY.z0, ALLEY.x1, ALLEY.z1, "none", 'stroke="#ffffff" stroke-width="1.4"')
g.rect(ALLEY.x0, ALLEY.z0, ALLEY.x1, ALLEY.z0 + 3, "#ffffff", 'opacity="0.45"')
g.rect(ALLEY.x0, ALLEY.z1 - 3, ALLEY.x1, ALLEY.z1, "#ffffff", 'opacity="0.45"')
for z = ALLEY.z0, ALLEY.z1, 10 do
	g.dot(ALLEY.x0, z, 2.2, C.cone)
	g.dot(ALLEY.x1, z, 2.2, C.cone)
end
g.line({ { PAD.x0 + 1, PAD.z0 + 4 }, { PAD.x0 + 1, PAD.z1 - 4 } }, "#ffffff", 1.2, 'stroke-dasharray="5 4"')
for z = PAD.z0 + 4, PAD.z1 - 4, 20 do g.dot(PAD.x0 + 1, z, 2.2, C.cone) end
for _, b in { BOX_A, BOX_B } do
	g.box(b, "none", 'stroke="#ffffff" stroke-width="1.4"')
	for _, q in { { b.x0, b.z0 }, { b.x1, b.z0 }, { b.x0, b.z1 }, { b.x1, b.z1 } } do g.dot(q[1], q[2], 2.2, C.cone) end
end
g.vtext(-682, -546, "skills pad 46 × 140", 10.5, 'fill="#ffffff" font-weight="800"')
g.vtext(-659, -546, "alley 14 × 50", 8, 'fill="#ffffff"')
g.vtext(-641, -546, "driver side 14 × 47", 8, 'fill="#ffffff"')
g.vtext(-605, -546, "conventional 14 × 47", 8, 'fill="#ffffff"')
g.vtext(-623, -546, "parallel parking 50 × 140", 9.5, 'fill="#ffffff" font-weight="800"')
g.text(-694, -628, "access lane 24", 8.5, 'fill="#333" text-anchor="start"')
g.text(-675, -508, "forward stop · straight-line", 7.5, 'fill="#ffffff"')
g.text(-675, -498, "and offset backing", 7.5, 'fill="#ffffff"')
-- the truck court: fleet bays, inspection bay, the dock apron
g.box(APRON, C.court)
g.box(SIDE, C.court)
g.box(BAYS, C.court)
for i = 0, 5 do
	local x = BAYS.x0 + i * 14
	g.line({ { x, BAYS.z0 + 1 }, { x, BAYS.z1 - 1 } }, "#ffffff", 1)
	if i < 4 then
		g.rect(x + 2.25, -677, x + 11.75, -642, "#F4F4F2", 'stroke="#2F6FB0" stroke-width="1" rx="2"')
	else
		g.rect(x + 2.65, -662, x + 11.35, -642.3, "#F4F4F2", 'stroke="#6A4C93" stroke-width="1" rx="2"')
	end
end
g.line({ { BAYS.x1, BAYS.z0 + 1 }, { BAYS.x1, BAYS.z1 - 1 } }, "#ffffff", 1)
g.rect(BAYS.x0, BAYS.z0, BAYS.x0 + 14, BAYS.z1, "none", 'stroke="#C98B26" stroke-width="2" stroke-dasharray="4 3"')
g.text(-696, -696, "6 fleet bays: 4 box trucks, 2 vans", 8, 'fill="#222" font-weight="700" text-anchor="start"')
g.text(-696, -686, "bay 1 has the inspection canopy", 7.5, 'fill="#7a5410" text-anchor="start"')
g.text(-660, -723, "dock apron 64 deep", 8.5, 'fill="#222" font-weight="700" text-anchor="start"')
g.text(-660, -713, "alley docking at the real docks", 7.5, 'fill="#333" text-anchor="start"')
-- a training truck at dock 1, where the forklift course loads it
g.rect(DOCKS[1] - 4.75, WH.z1 + 0.5, DOCKS[1] + 4.75, WH.z1 + 35.5, "#F4F4F2", 'stroke="#2F6FB0" stroke-width="1" rx="2"')
-- the training warehouse
g.box(WH, C.warehouse, 'stroke="#333" stroke-width="1.6"')
for i, x in DOCKS do
	g.rect(x - 4.5, WH.z1 - 1.5, x + 4.5, WH.z1 + 0.5, "#3D4146")
	g.rect(x - 4.5, WH.z1 - 14.5, x + 4.5, WH.z1 - 1.5, "none", 'stroke="#d4a017" stroke-width="1.2"')
	g.text(x, WH.z1 - 8, tostring(i), 8, 'fill="#7a5c00" font-weight="700"')
end
g.rect(-657, WH.z1 - 1, -653, WH.z1 + 1, "#f5c242")
g.text(-662, -782, "training warehouse 64 × 48", 8.5, 'fill="#222" font-weight="800"')
g.text(-662, -773, "racks · 13-wide aisles", 7.5, 'fill="#333"')
g.text(-662, -765, "forklift bay · practice lane", 7.5, 'fill="#333"')
-- gate 2's throat
g.box(THROAT, C.court)
g.rect(FENCE, GATE2.z0, LOOP.x0, GATE2.z1, C.court)
-- the campus
-- 14 spaces 9 wide: 8 along the west side; 4 on the east side north of the lane's entry; 2
-- accessible spaces with a shared hatched aisle south of it
g.box(LOT, C.asphalt)
for i = 0, 8 do
	local z = LOT.z0 + i * 9
	g.line({ { LOT.x0 + 2, z }, { -684.5, z } }, "#ffffff", 0.8)
	if z <= GATE1.z0 - 4 then g.line({ { -671.5, z }, { LOT.x1, z } }, "#ffffff", 0.8) end
end
g.rect(-671.5, -805, -658, -796, "#2e5fa8", 'opacity="0.6"')
g.rect(-671.5, -808.6, -658, -805, "url(#hatchAcc)")
g.rect(-671.5, -817.6, -658, -808.6, "#2e5fa8", 'opacity="0.6"')
g.vtext(-691, -812, "14 spaces", 7.5, 'fill="#ffffff"')
g.box(LANE1, C.asphalt)
g.rect(FENCE, GATE1.z0, LOOP.x0, GATE1.z1, C.asphalt)
g.box(ACAD, C.acad, 'stroke="#5E4329" stroke-width="1.6"')
g.text(-630, -859, "academy building", 9, 'fill="#222" font-weight="800"')
g.text(-630, -850, "classrooms · offices", 7.5, 'fill="#333"')
g.text(-630, -843, "48 × 34, two storeys", 7.5, 'fill="#333"')
g.rect(-606, -872, -598, -838, "#D9D2C3")
g.rect(-654, -816, -598, -796, C.lawn)
g.line({ { -650, -838 }, { -650, -792 } }, "#C98B26", 2.2, 'stroke-dasharray="3 2"')
g.text(-626, -806, "garden · bike racks", 7.5, 'fill="#2f4a22"')
-- flows
-- gate 2 keeps right: in on the gate's north half and down the throat's west side, out on the east
g.flow({ { -588, -777 }, { -624, -777 }, { -624, -738 } }, "truck", nil, 2.6) -- in at gate 2
g.flow({ { -606, -740 }, { -606, -763 }, { -588, -763 } }, "truck", nil, 2.2) -- out at gate 2
g.flow({ { -612, -734 }, { -648, -734 }, { -668, -742 } }, "truck", "5 3", 2.2) -- backing onto dock 2
g.flow({ { -606, -704 }, { -606, -628 }, { -640, -628 } }, "truck", nil, 2.2) -- to the range
g.flow({ { -588, -825 }, { -678, -825 }, { -678, -850 } }, "car", nil, 2.2)
g.flow({ { -596, -790 }, { -596, -838 }, { -603, -846 } }, "walk", "2 3", 2.2)
g.flow({ { -694, -786 }, { -694, -760 }, { -688, -752 } }, "fork", "4 3", 2)
g.tag(-591, -770, "2", FLOW.truck, 9)
g.tag(-591, -825, "1", FLOW.car, 9)
north(sh, L2 + (QX1 - QX0) * S2 - 22, T2 + 34)
scaleBar(sh, L2, T2 + (QZ1 - QZ0) * S2 + 22, 50 * S2, "50 studs")

-- Key map: all of Westbridge -----------------------------------------------------------------------
local KX0, KZ0, KX1, KZ1 = -724, -1464, 724, -276
local S3 = 0.33
local L3, T3 = 1236, 112
sh.text(L3, 102, "Key map: the three candidates and the old annex", 15, 'font-weight="700"')
local k = panel(sh, L3, T3, KX0, KZ0, S3)
k.rect(KX0, KZ0, KX1, KZ1, C.grass)
k.rect(KX0, KZ0, -700, KZ1, "url(#void)")
k.rect(700, KZ0, KX1, KZ1, "url(#void)")
k.rect(-700, KZ0, 700, -1440, "url(#void)")
for _, d in { -- area, colour, name and where its name goes (clear of the roads)
	{ -200, -680, 200, -420, C.district.commons, "Commons", 110, -600 },
	{ -600, -880, -200, -420, C.district.commerce, "Commerce Park", -490, -600 },
	{ 200, -770, 600, -420, C.district.motor, "Motor Row", 400, -600 },
	{ -200, -1360, 200, -680, C.district.downtown, "Downtown", 110, -900 },
	{ 200, -1360, 600, -770, C.district.business, "Business District", 400, -900 },
	{ -600, -1360, -200, -910, C.district.residential, "Residential", -400, -980 },
} do
	k.rect(d[1], d[2], d[3], d[4], d[5])
	k.text(d[7], d[8], d[6], 9.5, 'fill="#333" font-weight="700"')
end
k.rect(-600, -910, -200, -880, C.park)
k.rect(-700, -372, 700, -342, "#5b9bd5")
k.text(300, -357, "Maple Creek", 8.5, 'fill="#ffffff"')
for _, r in {
	{ -24, -1240, 24, -280 }, { -594, -451, 594, -419 }, { -594, -786, 594, -754 }, { -588, -1051, 588, -1029 },
	{ -588, -1346, 588, -1314 }, { -594, -1341, -572, -451 }, { 572, -1341, 594, -451 }, { -412, -856, -388, -451 },
} do
	k.rect(r[1], r[2], r[3], r[4], C.asphalt)
end
k.rect(-55, -1305, 55, -1240, "#5d7fa8")
k.text(0, -1272, "16", 8, 'fill="#ffffff" font-weight="700"')
k.box(ANNEX, "#d0d0d0", 'stroke="' .. C.annex .. '" stroke-width="1.6" stroke-dasharray="4 3"')
k.text(-150, -1218, "16a annex (released)", 8.5, 'fill="#444"')
k.box(SITE, "url(#hatchA)", 'stroke="' .. C.A .. '" stroke-width="2.4"')
k.box(CAND_B, "url(#hatchB)", 'stroke="' .. C.B .. '" stroke-width="2.2" stroke-dasharray="5 3"')
k.box(CAND_C, "#e7d4f0", 'stroke="' .. C.Cc .. '" stroke-width="2.2" stroke-dasharray="5 3"')
k.tag(-646, -668, "A", C.A, 8)
k.tag(-296, -705, "B", C.B, 8)
k.tag(646, -610, "C", C.Cc, 8)
k.text(0, -300, "to Maplewood ↓", 8.5, 'fill="#ffffff" font-weight="700"')

-- Right column: why A, the yard sizes, the gates --------------------------------------------------
do
	local x = L3
	local y = T3 + (KZ1 - KZ0) * S3 + 34
	sh.text(x, y, "Why A", 14, 'font-weight="700" fill="' .. C.A .. '"')
	y = sh.lines(x, y + 20, {
		"· Empty land: grass between Westbridge Loop and the world's west",
		"   edge. No trees and nothing built there; nothing has to move.",
		"· Truck gate 2 sits straight across from Commerce Way: trucks",
		"   cross the Loop without turning tightly.",
		"· The noisy yard is at the Gateway Drive end, about 280 from the",
		"   nearest home. The quiet academy building faces the Linear Park.",
		"· One street from the real docks: site 10's truck court about 300",
		"   along Commerce Way, Sawyer's docks about 260.",
		"· Gateway Drive's line, the Maple Creek corridor and the land kept",
		"   for Belmont and Rosewood Hills (x −760 onward) all stay open.",
		"· A planted screen along the west fence will hide the world's",
		"   edge, which is bare today.",
	}, 11, 15.5, 'fill="#333"') + 14
	sh.text(x, y, "The yard, scaled from the real CDL skills test", 14, 'font-weight="700"')
	y = sh.lines(x, y + 20, {
		"Real test pad (Pennsylvania CDL manual, section 12): a 12-ft alley",
		"100 ft long, 40 ft wide overall, 80 ft clear at each end (at least",
		"260 × 40 ft), laid out for tractor-trailers of about 70 ft.",
		"Scaled to the game's box truck (9.5 × 35): widths from its width",
		"(9.5 studs = 8.5 ft), lengths from its length (35 for 70 ft).",
		"· Skills pad 46 × 140: alley 14 × 50, offset lane 32, 45 clear at",
		"   each end. Forward stop, straight-line and offset backing.",
		"· Parallel parking 50 × 140: two boxes 14 × 47 (a truck plus 12),",
		"   driver side and conventional, either side of a 22-wide lane.",
		"· Alley docking at the two training docks: 64 from the dock face,",
		"   as at WB Produce. Doors 9 × 10.8.",
		"· Fleet bays 14 × 40: box truck 9.5 × 35, van 8.7 × 19.7.",
		"   Forklift 3.9 × 10.9, aisles 13, to the warehouse standard.",
	}, 11, 15.5, 'fill="#333"') + 14
	sh.text(x, y, "Gates", 14, 'font-weight="700"')
	sh.lines(x, y + 20, {
		"1  Cars, on foot, bicycles: off the Loop, opposite Sawyer's",
		"    customer entrance. Walkers cross at Commerce Way.",
		"2  Trucks and vans: straight across from Commerce Way; in and out",
		"    the same way. Training trucks never use the Loop past the homes.",
	}, 11, 15.5, 'fill="#333"')
	-- the flow key for panel 2
	local fy = y + 20 + 4 * 15.5 + 14
	local keys = {
		{ "truck", nil, "Trucks and vans (dashed: backing onto a dock)" },
		{ "car", nil, "Cars to the parking" },
		{ "walk", "2 3", "On foot from Commerce Way" },
		{ "fork", "4 3", "Forklifts: inside the warehouse and onto the docks" },
	}
	for i, kk in keys do
		local yy = fy + (i - 1) * 18
		sh.add(string.format('<line x1="%.0f" y1="%.0f" x2="%.0f" y2="%.0f" stroke="%s" stroke-width="3" %s marker-end="url(#ah-%s)"/>', x, yy, x + 34, yy, FLOW[kk[1]], kk[2] and ('stroke-dasharray="' .. kk[2] .. '"') or "", kk[1]))
		sh.text(x + 44, yy + 4, kk[3], 11, 'fill="#222"')
	end
end

-- Bottom band: the candidates compared, what it replaces ------------------------------------------
do
	local y = 1262
	sh.add(string.format('<rect x="16" y="%d" width="1728" height="1" fill="#bbb"/>', y - 22))
	sh.text(20, y, "The candidates compared", 15, 'font-weight="700"')
	local cols = { 20, 250, 420, 640, 860, 1080, 1370 }
	local heads = { "Candidate", "Size", "Truck access", "Homes", "Link to Commerce Park", "What would have to move", "Verdict" }
	for i, h in heads do sh.text(cols[i], y + 24, h, 11.5, 'font-weight="700" fill="#222"') end
	local rows = {
		{ C.A, {
			{ "A  West of Westbridge Loop", "(site 36, recommended)" },
			{ "104 × 416", "x −698..−594, z −876..−460" },
			{ "Own truck gate straight across", "from Commerce Way" },
			{ "Yard about 280 from the", "nearest home; classrooms nearest" },
			{ "One street from every dock;", "site 10 about 300 away" },
			{ "Nothing: empty grass,", "no trees, nothing built" },
			{ "Recommended: everything fits,", "with room to spare" },
		} },
		{ C.B, {
			{ "B  Site 8's plot", "(event equipment rental)" },
			{ "192 × 98", "x −392..−200, z −754..−656" },
			{ "The Service Road, shared", "with live deliveries" },
			{ "About 160 from homes", "" },
			{ "In the middle of it,", "across from site 10" },
			{ "Event equipment rental (planned,", "not built) needs a new site" },
			{ "Too small: the yard alone needs", "100 × 176, so it would split" },
		} },
		{ C.Cc, {
			{ "C  East edge beside Motor Row", "(by the van dealer, site 12)" },
			{ "104 × 300", "x 594..698, z −760..−460" },
			{ "Westbridge Loop (east),", "Gateway Drive" },
			{ "Far from homes", "" },
			{ "About 1,200 by road, across", "the boulevard: not adjacent" },
			{ "Nothing, but it is where the road", "to Brookhaven will leave" },
			{ "Not near Commerce Park's", "warehouses" },
		} },
		{ C.annex, {
			{ "16a  Training annex (as planned)", "beside the Enterprise Center" },
			{ "75 × 74", "downtown, on North Avenue" },
			{ "Through Downtown", "" },
			{ "Near Residential", "" },
			{ "About 1,000 by road", "" },
			{ "Nothing", "" },
			{ "No room for trucks; released", "if you approve A" },
		} },
	}
	for r, row in rows do
		local ry = y + 52 + (r - 1) * 40
		sh.add(string.format('<rect x="16" y="%d" width="6" height="30" fill="%s"/>', ry - 13, row[1]))
		for i, cell in row[2] do
			sh.text(cols[i] + (i == 1 and 10 or 0), ry, cell[1], 11, i == 1 and 'font-weight="700" fill="#222"' or 'fill="#333"')
			if cell[2] ~= "" then sh.text(cols[i] + (i == 1 and 10 or 0), ry + 14, cell[2], 10.5, 'fill="#555"') end
		end
	end
	local ny = y + 52 + 4 * 40 + 8
	sh.lines(20, ny, {
		"Replaces: the training annex planned for the Enterprise Center (site 16a) as the forklift course's home, and gives commercial driving, until now only a future course, its home. The course rules and the one Certified Forklift Operator credential stay as approved.",
		"Nothing is built and nothing changes in Grind Line Test. No new gameplay, pay or XP; Maplewood and Server Authority are unchanged; Sawyer's construction is not affected. The academy's own design comes to you later.",
	}, 11.5, 17, 'fill="#333"')
end

sh.write("docs/world/westbridge/15-transport-academy-location.svg")
