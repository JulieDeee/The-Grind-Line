--!nocheck
-- (World Development, 2026-12-21) Linden Court's townhome courtyard at the deeper townhomes' depth.
-- Julie chose the deeper townhomes ("Make them deeper"): 7 a row, each 21.714 wide and 38 deep
-- (Residential's numbers, 2026-12-21), growing into the front gardens and the courtyard, so the
-- courtyard between the rows' front gardens goes from 152 x 32 to 152 x 20. This draws World's proposal for it, for her approval from pictures:
-- the plan (the walks, the lawn, the trees, the benches, the lamps, the beds) and a section through
-- it. Planning only; nothing in the game reads this, and nothing is built. The same layout was built
-- as a mock-up in Studio for pictures (ServerStorage.LandscapingCandidates.LindenCourtyard19, with
-- stand-in fronts) and taken out of the Workspace again. It was built at 19 deep, before Residential
-- settled the depth at 38 (fronts half a stud further back each side); the courtyard is centred on
-- the same line, z -967, so only the walks move out by half a stud each.
--   lune run tools/westbridge-plan/linden-courtyard
-- Writes docs/world/westbridge/35-linden-court-courtyard.svg. Coordinates are studs, as in the greybox
-- (tools/westbridge-greybox/Build.luau): north is -Z, drawn up.

local fs = require("@lune/fs")

local C = {
	ink = "#1d1d1d", grey = "#555", lightGrey = "#8a8d92",
	asphalt = "#6f6f73", walk = "#c9ccd1", lawn = "#6f9a4c", ground = "#86a85f", pavers = "#d8cdb4",
	tree = "#3f6b32", treeEdge = "#2f5226", birch = "#5f8f45", dogwood = "#d9a6b8", mulch = "#7a6248",
	hedge = "#4f7d3c", stone = "#d6cebe", iron = "#2b2b2b", bench = "#6b4a2a", lamp = "#2b2b2b",
	roof = "#4a4a50", sky = "#eef3f6", trunk = "#6b5440", ask = "#E07B00",
}
-- Townhome brick: Julie's eight (2026-12-20), round the rows in this order (Residential.luau).
local BRICK = { "#9c4a3a", "#7b5038", "#c9a77c", "#56575b", "#b8693f", "#e4dcc6", "#6d2a2c", "#8f8a84" }

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function f1(n) return string.format("%.1f", n) end

----------------------------------------------------------------------------------------------------
-- The layout (studs)
----------------------------------------------------------------------------------------------------
-- Streets (the greybox's, and what World agreed with Residential): Market Street's south sidewalk,
-- the Loop, ask A's strip, Linden Court with its planned sidewalks, the Linear Park buffer.
local MARKET_WALK = { z0 = -1029, z1 = -1024 }
local LOOP = { x0 = -588, x1 = -572 }
local ASK_A = { x0 = -572, x1 = -566 } -- 6 wide, z -1024 to -910 (agreed 2026-12-19, not built)
local LINDEN = { walkW = { -412, -407 }, road = { -407, -393 }, walkE = { -393, -388 } }
local PARK = { z0 = -910, z1 = -880 }
local BLOCK_A = { x0 = -388, x1 = -300, z0 = -1022, z1 = -985 } -- apartment block A (built)

-- The deeper townhomes (Residential's re-plan, Julie 2026-12-21; Residential's numbers): 7 a row
-- from x -566, each 152/7 = 21.714 wide and 38 deep; the backs stay (Market Street's sidewalk and the
-- Linear Park), the fronts come 6 towards the courtyard (-982 and -952). Front gardens stay 5 deep,
-- walled and railed on the courtyard side.
local TH = { w = 152 / 7, d = 38, x0 = -566, n = 7, garden = 5, parapet = 38.4 }
local NORTH = { back = -1020, front = -1020 + TH.d, dir = 1 } -- faces south (+z)
local SOUTH = { back = -914, front = -914 - TH.d, dir = -1 } -- faces north (-z)
local COURT = { z0 = NORTH.front + TH.garden, z1 = SOUTH.front - TH.garden } -- -977 to -957
local XEND = TH.x0 + TH.w * TH.n -- -414.0
local DOOR = { 1.5, 7.1 } -- the stoop and garden path (lx; the door 2.2 to 6.4), Residential's numbers

-- World's proposal
local WALK = 4 -- a paver walk along each row's garden walls: every gate opens onto paving
local CX = { x0 = -566, x1 = LINDEN.walkW[1] } -- the courtyard's paving and lawn run to ask A's strip and Linden Court's sidewalk
local LAWN = { z0 = COURT.z0 + WALK, z1 = COURT.z1 - WALK } -- 11 deep
local CROSS = { x0 = -492, x1 = -488 } -- a 4-wide paver path across the lawn, joining the two walks
-- The trees: StoreBirch, the library's tree for groups. Measured on the mock-up in Studio (12af):
-- crowns about 11.5 across, 20 to 21.5 high, the leaves over the walks from 6.5 up, every crown 8.6
-- or more clear of the mock-up's fronts (9.1 at the fronts of 38). The library's maple (32 across)
-- and dogwood (23 across) are too wide for a 20-deep courtyard at their own size.
local TREES = { -- { x, kind, crown width, crown base over the walks, height }
	{ -549, "birch", 11.5, 6.5, 20 }, { -526.5, "birch", 11.5, 6.5, 21.5 }, { -504, "birch", 11.5, 6.5, 20 },
	{ -476, "birch", 11.5, 6.5, 21.5 }, { -453, "birch", 11.5, 6.5, 20 }, { -430, "birch", 11.5, 6.5, 21.5 },
}
local BENCHES = { -- { x, z, facing: +1 south / -1 north }: on paver pads at the lawn's edges, between the trees
	{ -537.8, LAWN.z0 + 1.3, 1 }, { -464.5, LAWN.z0 + 1.3, 1 },
	{ -515.3, LAWN.z1 - 1.3, -1 }, { -441.5, LAWN.z1 - 1.3, -1 },
}
-- low lamps (the StreetLamp at 0.75, no shadows), each across the lawn from a bench
local LAMPS = { { -515.3, LAWN.z0 + 0.7 }, { -441.5, LAWN.z0 + 0.7 }, { -537.8, LAWN.z1 - 0.7 }, { -464.5, LAWN.z1 - 0.7 } }
local ENTRY_BEDS = { { -566, -561 }, { -417, -412 } } -- x ranges, the lawn's ends (density at the entrances)

----------------------------------------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------------------------------------
local function sheet(w, h, title, sub)
	local s = { out = {} }
	function s.add(str) table.insert(s.out, str) end
	function s.text(x, y, str, size, extra)
		s.add(string.format('<text x="%s" y="%s" font-size="%s" %s>%s</text>', f1(x), f1(y), tostring(size or 12), extra or ('fill="' .. C.ink .. '"'), esc(str)))
	end
	function s.lines(x, y, list, size, gap, extra)
		for i, str in list do s.text(x, y + (i - 1) * (gap or 16), str, size, extra) end
	end
	function s.write(path)
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#ffffff"/>', w, h, w, h, w, h)
		local t = string.format('<text x="24" y="34" font-size="22" font-weight="800" fill="%s">%s</text><text x="24" y="56" font-size="13" fill="%s">%s</text>', C.ink, esc(title), C.grey, esc(sub))
		fs.writeFile(path, head .. t .. table.concat(s.out, "\n") .. "</svg>")
		print(path)
	end
	return s
end

local function view(s, ox, oy, a0, b0, k, flipB)
	local v = { k = k }
	function v.px(a) return ox + (a - a0) * k end
	function v.py(b) return if flipB then oy - (b - b0) * k else oy + (b - b0) * k end
	function v.rect(xa, za, xb, zb, fill, extra)
		local x, y = math.min(v.px(xa), v.px(xb)), math.min(v.py(za), v.py(zb))
		s.add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(x), f1(y), f1(math.abs(v.px(xb) - v.px(xa))), f1(math.abs(v.py(zb) - v.py(za))), fill, extra or ""))
	end
	function v.circle(a, b, r, fill, extra)
		s.add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" %s/>', f1(v.px(a)), f1(v.py(b)), f1(r * k), fill, extra or ""))
	end
	function v.ellipse(a, b, ra, rb, fill, extra)
		s.add(string.format('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" %s/>', f1(v.px(a)), f1(v.py(b)), f1(ra * k), f1(rb * k), fill, extra or ""))
	end
	function v.line(pts, stroke, w, extra)
		local t = {}
		for _, p in pts do table.insert(t, f1(v.px(p[1])) .. "," .. f1(v.py(p[2]))) end
		s.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, f1(w), extra or ""))
	end
	function v.label(a, b, str, size, extra)
		local look = extra or ('fill="' .. C.ink .. '"')
		local halo = if string.find(look, "stroke=", 1, true) then 'stroke-width="3" paint-order="stroke"' else 'stroke="#ffffff" stroke-width="3" paint-order="stroke"'
		s.add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" %s %s>%s</text>', f1(v.px(a)), f1(v.py(b)), tostring(size or 11), halo, look, esc(str)))
	end
	-- a dimension line between two points with its length written beside it
	function v.dim(a0_, b0_, a1, b1, str, size, off)
		v.line({ { a0_, b0_ }, { a1, b1 } }, C.grey, 1.2)
		for _, p in { { a0_, b0_ }, { a1, b1 } } do v.circle(p[1], p[2], 0.35, C.grey) end
		v.label((a0_ + a1) / 2 + (off and off[1] or 0), (b0_ + b1) / 2 + (off and off[2] or 0), str, size or 10, 'fill="' .. C.grey .. '" font-weight="700"')
	end
	return v
end

local function panel(s, x, y, w, h, title)
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="#ffffff" stroke="#c9ccd1" stroke-width="1.5" rx="6"/>', x, y, w, h))
	if title then s.text(x + 14, y + 24, title, 15, 'font-weight="700" fill="' .. C.ink .. '"') end
end

local function bench(v, x, z, facing)
	-- 5 x 1.6 on a 6 x 2.6 paver pad
	if facing == "e" or facing == "w" then
		v.rect(x - 1.3, z - 3, x + 1.3, z + 3, C.pavers)
		v.rect(x - 0.8, z - 2.5, x + 0.8, z + 2.5, C.bench)
		local bx = if facing == "e" then x - 0.8 else x + 0.8
		v.line({ { bx, z - 2.5 }, { bx, z + 2.5 } }, C.ink, 1.5)
	else
		local dz = if facing == 1 then 1 else -1
		v.rect(x - 3, z - 1.3 * dz, x + 3, z + 1.3 * dz, C.pavers)
		v.rect(x - 2.5, z - 0.8, x + 2.5, z + 0.8, C.bench)
		v.line({ { x - 2.5, z - 0.8 * dz }, { x + 2.5, z - 0.8 * dz } }, C.ink, 1.5)
	end
end

local function plan(s, ox, oy, k)
	local x0, z0, x1, z1 = -592, -1032, -384, -904
	local v = view(s, ox, oy, x0, z0, k, false)
	v.rect(x0, z0, x1, z1, C.ground)
	-- streets
	v.rect(LOOP.x0, z0, LOOP.x1, z1, C.asphalt)
	v.label((LOOP.x0 + LOOP.x1) / 2, -935, "Westbridge Loop", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((LOOP.x0 + LOOP.x1) / 2)) .. " " .. f1(v.py(-935)) .. ')"')
	v.rect(LOOP.x1, MARKET_WALK.z0, x1, MARKET_WALK.z1, C.walk)
	v.rect(x0, z0, x1, MARKET_WALK.z0, C.asphalt)
	v.label(-470, (z0 + MARKET_WALK.z0) / 2, "Market Street", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.rect(ASK_A.x0, MARKET_WALK.z1, ASK_A.x1, PARK.z0, C.walk, 'stroke="' .. C.ask .. '" stroke-width="1.5" stroke-dasharray="6 4"')
	v.label((ASK_A.x0 + ASK_A.x1) / 2, -1003, "ask A's strip (agreed, 6 wide)", 9, 'fill="' .. C.ask .. '" font-weight="700" transform="rotate(-90 ' .. f1(v.px((ASK_A.x0 + ASK_A.x1) / 2)) .. " " .. f1(v.py(-1003)) .. ')"')
	v.rect(LINDEN.walkW[1], MARKET_WALK.z1, LINDEN.walkW[2], PARK.z0, C.walk, 'stroke="' .. C.ask .. '" stroke-width="1.5" stroke-dasharray="6 4"')
	v.rect(LINDEN.road[1], MARKET_WALK.z0, LINDEN.road[2], PARK.z0, C.asphalt)
	v.rect(LINDEN.walkE[1], MARKET_WALK.z1, LINDEN.walkE[2], PARK.z0, C.walk)
	v.label((LINDEN.road[1] + LINDEN.road[2]) / 2, -950, "Linden Court", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((LINDEN.road[1] + LINDEN.road[2]) / 2)) .. " " .. f1(v.py(-950)) .. ')"')
	v.rect(BLOCK_A.x0, BLOCK_A.z0, x1, BLOCK_A.z1, "#b9b4aa")
	v.label(-386 + 0.5 * (x1 + 386), -1003.5, "flats A", 9)
	v.rect(x0, PARK.z0, x1, z1, "#7ba05b")
	v.label(-470, (PARK.z0 + z1) / 2, "Linear Park buffer", 11, 'fill="#ffffff" stroke="#3d5f2c"')

	-- the courtyard: walks, lawn, the cross path, the ends
	v.rect(CX.x0, COURT.z0, CX.x1, COURT.z1, C.pavers)
	v.rect(CX.x0, LAWN.z0, CX.x1, LAWN.z1, C.lawn)
	v.rect(CROSS.x0, LAWN.z0, CROSS.x1, LAWN.z1, C.pavers)
	for _, b in ENTRY_BEDS do
		v.rect(b[1], LAWN.z0 + 0.6, b[2], LAWN.z1 - 0.6, C.mulch, 'rx="6"')
		for i = 0, 3 do v.circle((b[1] + b[2]) / 2 + (if i % 2 == 0 then -1 else 1), LAWN.z0 + 2.2 + i * 2.2, 1.0, C.hedge) end
	end
	-- the rows, their gardens and stoops
	for r, row in { NORTH, SOUTH } do
		for i = 0, TH.n - 1 do
			local hx0 = TH.x0 + i * TH.w
			local col = BRICK[(i + (r - 1) * 3) % #BRICK + 1]
			v.rect(hx0, row.back, hx0 + TH.w, row.front, col, 'stroke="#4a3a30" stroke-width="0.8"')
			v.rect(hx0, row.front, hx0 + TH.w, row.front + row.dir * TH.garden, "#9cc47a")
			v.line({ { hx0, row.front + row.dir * (TH.garden - 0.2) }, { hx0 + TH.w, row.front + row.dir * (TH.garden - 0.2) } }, C.iron, 1.4)
			-- the stoop and path on the door side (the south row is mirrored: its lx 0 is its east side)
			local d0, d1 = DOOR[1], DOOR[2]
			local a, b = if row.dir > 0 then hx0 + d0 else hx0 + TH.w - d1, if row.dir > 0 then hx0 + d1 else hx0 + TH.w - d0
			v.rect(a, row.front, b, row.front + row.dir * TH.garden, C.stone)
			v.label(hx0 + TH.w / 2, (row.back + row.front) / 2, tostring((r - 1) * TH.n + i + 1), 12, 'fill="#ffffff" stroke="#333" font-weight="700"')
		end
		v.rect(TH.x0, row.back, XEND, row.back - row.dir * 4, C.hedge) -- the back terrace strip (unchanged)
	end
	-- trees, benches, lamps
	local fz = (LAWN.z0 + LAWN.z1) / 2
	for _, b in BENCHES do bench(v, b[1], b[2], b[3]) end
	for _, t in TREES do
		v.circle(t[1], fz, 1.6, C.mulch)
		v.circle(t[1], fz, t[3] / 2, C.birch, 'fill-opacity="0.55" stroke="' .. C.treeEdge .. '" stroke-width="1.2"')
		v.circle(t[1], fz, 0.5, "#e8e4dc", 'stroke="' .. C.trunk .. '" stroke-width="0.8"')
	end
	for _, l in LAMPS do v.circle(l[1], l[2], 0.7, "#ffd27a", 'stroke="' .. C.lamp .. '" stroke-width="1.5"') end

	-- dimensions and labels
	v.dim(-404, NORTH.front, -404, SOUTH.front, string.format("fronts %d apart", math.floor(SOUTH.front - NORTH.front + 0.5)), 10, { 0, 0 })
	v.dim(-578.5, COURT.z0, -578.5, COURT.z1, tostring(math.floor(COURT.z1 - COURT.z0 + 0.5)), 11, { 0, 0 })
	v.dim(TH.x0, -1022, XEND, -1022, "7 × 21.71 = 152 (x −566 to −414)", 10, { 0, 0 })
	v.label(-530, (COURT.z0 + LAWN.z0) / 2, "walk 4", 9, 'fill="' .. C.grey .. '"')
	v.label(-530, (LAWN.z1 + COURT.z1) / 2, "walk 4", 9, 'fill="' .. C.grey .. '"')
	v.label(-490, LAWN.z0 - 6.5, "townhomes 1–7 face south", 10)
	v.label(-490, LAWN.z1 + 6.5, "townhomes 8–14 face north", 10)
	v.label(-464.5, fz, string.format("lawn %d", math.floor(LAWN.z1 - LAWN.z0 + 0.5)), 9, 'fill="#ffffff" stroke="#3d5f2c"')
	v.dim(-526.5, fz + 7.2, -504, fz + 7.2, "22.5", 9, { 0, 0 })
	-- north arrow and a 20-stud scale bar
	s.add(string.format('<g transform="translate(%s,%s)"><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g>', f1(v.px(x1) - 22), f1(v.py(z0) + 30)))
	s.add(string.format('<g transform="translate(%s,%s)"><rect width="%s" height="6" fill="#fff" stroke="#222"/><rect width="%s" height="6" fill="#222"/><text x="%s" y="-4" font-size="11" text-anchor="end">20 studs</text></g>', f1(v.px(x0) + 12), f1(v.py(z1) - 16), f1(20 * k), f1(10 * k), f1(20 * k)))
	return v
end

-- Two sections through the courtyard at a tree, looking west (north on the left), at the same scale:
-- today's approved plan (fronts 42 apart, courtyard 32, one walk, trees alternating) and the deeper
-- townhomes (fronts 30 apart, courtyard 20, World's proposal).
local function section(s, ox, oy, k, deep, caption)
	local z0, z1 = -1003, -931
	local v = view(s, ox, oy, z0, 0, k, true)
	local nf, sf = if deep then NORTH.front else -988, if deep then SOUTH.front else -946
	local c0, c1 = nf + TH.garden, sf - TH.garden
	v.rect(z0, 0, z1, 44, C.sky)
	v.rect(z0, -1.2, z1, 0, "#8a7356")
	for _, r in { { -1020, nf, 1 }, { -914, sf, -1 } } do
		local a, b = math.max(math.min(r[1], r[2]), z0), math.min(math.max(r[1], r[2]), z1)
		v.rect(a, 0, b, TH.parapet, "#b8693f", 'stroke="#4a3a30" stroke-width="1"')
		for _, f in { 13.4, 24.4 } do v.line({ { a, f }, { b, f } }, "#4a3a30", 0.8, 'stroke-dasharray="4 3"') end
		local g1 = r[2] + r[3] * TH.garden
		v.rect(math.min(r[2], g1), 0, math.max(r[2], g1), 0.3, "#9cc47a")
		local wall = g1 - r[3] * 0.2
		v.rect(wall - 0.2, 0, wall + 0.2, 1.12, C.stone)
		v.line({ { wall, 1.12 }, { wall, 2.6 } }, C.iron, 1.2)
	end
	local function person(z)
		v.rect(z - 0.6, 0.32, z + 0.6, 4.2, "#2f5f8f")
		v.circle(z, 4.75, 0.6, "#c58c6c")
	end
	local function tree(z, w, base, h, col, edge)
		v.rect(z - 0.35, 0, z + 0.35, base + 2, C.trunk)
		v.ellipse(z, (base + h) / 2, w / 2, (h - base) / 2, col, 'fill-opacity="0.85" stroke="' .. edge .. '" stroke-width="1"')
	end
	if deep then
		local l0, l1 = c0 + WALK, c1 - WALK
		v.rect(c0, 0, l0, 0.32, C.pavers)
		v.rect(l1, 0, c1, 0.32, C.pavers)
		v.rect(l0, 0, l1, 0.3, C.lawn)
		local t = TREES[1]
		tree((l0 + l1) / 2, t[3], t[4], t[5], C.birch, C.treeEdge)
		person((c0 + l0) / 2)
		person((l1 + c1) / 2)
		v.line({ { l0 + 0.6, 0.3 }, { l0 + 0.6, 9.7 } }, C.lamp, 1.6)
		v.circle(l0 + 0.6, 9.7, 0.5, "#ffd27a")
	else
		v.rect(c0, 0, c1, 0.3, C.lawn)
		v.rect(-969.5, 0, -964.5, 0.32, C.pavers)
		local t = TREES[1]
		tree(-976, t[3], t[4], t[5], C.birch, C.treeEdge)
		person(-967)
	end
	v.dim(nf, 41.5, sf, 41.5, string.format("fronts %d apart", math.floor(sf - nf + 0.5)), 10, { 0, 1.7 })
	v.dim(c0, 0.9, c1, 0.9, string.format("courtyard %d", math.floor(c1 - c0 + 0.5)), 10, { 0, -1.6 })
	v.label((z0 + nf) / 2, 30, "north row", 10, 'fill="#ffffff" stroke="#4a3a30"')
	v.label((sf + z1) / 2, 30, "south row", 10, 'fill="#ffffff" stroke="#4a3a30"')
	v.label((z0 + nf) / 2, 36.4, "38.4 high", 9, 'fill="#ffffff" stroke="#4a3a30"')
	s.text(v.px(z0), oy + 22, caption, 12, 'font-weight="700" fill="' .. C.ink .. '"')
	return v
end

local s = sheet(1640, 1330, "35 · Linden Court's courtyard at the deeper townhomes (for your approval)",
	"Julie chose the deeper townhomes: 7 a row, 21.7 × 38 (Residential's numbers). The courtyard between the front gardens is 152 × 20 (it was 152 × 32). World Development's proposal; nothing is built.")
panel(s, 24, 72, 1180, 742, "The plan")
plan(s, 40, 108, 5.4)
panel(s, 24, 830, 1180, 478, "Sections at a tree, looking west, at the same scale")
section(s, 40, 1282, 7.8, false, "The approved plan: fronts 42 apart, courtyard 32")
section(s, 622, 1282, 7.8, true, "The deeper townhomes: fronts 30 apart, courtyard 20 (World's proposal)")
panel(s, 1220, 72, 396, 1236, "World's proposal")
s.lines(1236, 122, {
	"The walks",
	"• A 4-wide paver walk along each row's",
	"  garden walls, so every front gate opens",
	"  straight onto paving.",
	"• Both join ask A's strip (west) and",
	"  Linden Court's sidewalk (east) with",
	"  no step.",
	"• A 4-wide path across the lawn in the",
	"  middle links them.",
	"",
	"The lawn and trees",
	"• A 12-deep lawn down the middle.",
	"• 6 birches on its centre line, about 22.5",
	"  apart, each in a mulch ring.",
	"• Crowns about 11.5 across, 20 to 21.5",
	"  high; 9 or more clear of the fronts,",
	"  leaves over the walks from 6.5 up.",
	"• The maple (32 across) and the dogwood",
	"  (23) are too wide here at their size.",
	"",
	"Benches, lamps and beds",
	"• 4 benches on paver pads at the lawn's",
	"  edges, between the trees, facing in.",
	"• 4 low lamps, each across the lawn from",
	"  a bench; no shadows (as approved",
	"  2026-12-19).",
	"• A planted bed at each end where the",
	"  walks come in: boxwood, grasses, salvia.",
	"",
	"The front gardens (Residential's)",
	"• 5 deep, walled and railed as today, each",
	"  home's path out to the walk.",
	"",
	"Unchanged",
	"• Ask A's strip and Linden Court's",
	"  sidewalks, as agreed.",
	"• The backs: Market Street and the",
	"  Linear Park.",
}, 12, 19)
s.write("docs/world/westbridge/35-linden-court-courtyard.svg")
