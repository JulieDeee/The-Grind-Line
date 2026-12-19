--!nocheck
-- (Residential Development, 2026-12-19) Westbridge Residential's homes (sites 27-29): the plan's
-- pictures for Julie's approval (docs/world/WESTBRIDGE_RESIDENTIAL_PLAN.md). Planning only; nothing in
-- the game reads this, and nothing is built.
--   30  the site plan: the 16 townhomes, the two apartment blocks (10 flats), the 9 small homes, their
--       gardens, courtyards and parking, and the street changes asked of World Development
--   31  the fronts: a run of four townhomes, apartment block A, two small homes; colours, materials
--       and the budget
--   32  the floor plans: TH-1 (three floors), AP-1 and AP-2 (one flat each), SH-1 (two floors), with
--       the studio for comparison, and the swappable-interior standard
-- Run (from the repository root): lune run tools/westbridge-plan/residential
-- Coordinates are studs, as in the greybox (tools/westbridge-greybox/Build.luau): north is -Z, drawn up.

local fs = require("@lune/fs")

local C = {
	ink = "#1d1d1d", grey = "#555", lightGrey = "#8a8d92", sky = "#EEF3F6",
	asphalt = "#6f6f73", walk = "#c9ccd1", lawn = "#8fb86a", lawnDark = "#7ba05b", tree = "#3f6b32",
	treeEdge = "#2f5226", hedge = "#4f7d3c", mulch = "#7a6248", paving = "#d8cdb4", patio = "#cfc6b2",
	stall = "#ffffff", ask = "#E07B00", askFill = "#FFE3BF", dash = "#8a8d92", roof = "#4a4a50",
	room = "#f4efe4", wall = "#3a3a3a", stair = "#d9d3c4", spot = "#2F6FB0", glass = "#8fb3c9",
	glassDeep = "#5f8589", iron = "#2b2b2b", stone = "#d6cebe", stoneDark = "#8c857a", trim = "#f2ede0",
	core = "#b9b4aa", bike = "#5f9e6e", access = "#2F6FB0",
}

-- Townhome brick and door colours: no two neighbours alike (each home its own, as in Maplewood).
local BRICK = {
	{ "Red brick", "#9c4a3a" }, { "Buff brick", "#c9a77c" }, { "Brown brick", "#7d4b3a" }, { "Painted cream", "#e4dcc6" },
	{ "Deep red brick", "#843d30" }, { "Grey brick", "#8b8680" }, { "Terracotta brick", "#a8603f" }, { "Painted sage", "#a9b39a" },
}
local DOOR = { "#1f3a5f", "#2f5a3a", "#222222", "#6b2228", "#2f6f73", "#c59a2b", "#4f6475", "#5a3b2a" }
-- Small home colours: nine, one each.
local SIDING = {
	{ "Sage", "#8a9a7b" }, { "Slate blue", "#5f7487" }, { "Clay red", "#9b5a46" }, { "Cream", "#e4dcc6" }, { "Olive", "#7a7a4f" },
	{ "Warm grey", "#9a958c" }, { "Ochre", "#c49a52" }, { "Deep green", "#3f5a46" }, { "Dusk blue", "#4b5d78" },
}

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function f1(n) return string.format("%.1f", n) end

local function sheet(w, h, title, sub)
	local s = { out = {}, w = w, h = h }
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

-- A drawing area mapping studs to pixels: (x, z) for plans, (x, y) for elevations.
local function view(s, ox, oy, a0, b0, k, flipB)
	local v = { k = k }
	function v.px(a) return ox + (a - a0) * k end
	function v.py(b) return if flipB then oy - (b - b0) * k else oy + (b - b0) * k end
	function v.rect(a0_, b0_, a1, b1, fill, extra)
		local x, y = math.min(v.px(a0_), v.px(a1)), math.min(v.py(b0_), v.py(b1))
		s.add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(x), f1(y), f1(math.abs(v.px(a1) - v.px(a0_))), f1(math.abs(v.py(b1) - v.py(b0_))), fill, extra or ""))
	end
	function v.circle(a, b, r, fill, extra)
		s.add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" %s/>', f1(v.px(a)), f1(v.py(b)), f1(r * k), fill, extra or ""))
	end
	function v.poly(pts, fill, extra)
		local t = {}
		for _, p in pts do table.insert(t, f1(v.px(p[1])) .. "," .. f1(v.py(p[2]))) end
		s.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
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
	return v
end

local function panel(s, x, y, w, h, title)
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="#ffffff" stroke="#c9ccd1" stroke-width="1.5" rx="6"/>', x, y, w, h))
	if title then s.text(x + 14, y + 24, title, 15, 'font-weight="700" fill="' .. C.ink .. '"') end
end

local function swatch(s, x, y, color, label)
	s.add(string.format('<rect x="%s" y="%s" width="16" height="16" rx="3" fill="%s" stroke="#999" stroke-width="0.8"/>', f1(x), f1(y), color))
	s.text(x + 22, y + 12.5, label, 11)
end

----------------------------------------------------------------------------------------------------
-- The layout (shared by the pictures; studs)
----------------------------------------------------------------------------------------------------
-- Streets as the greybox has them (World Development's): asphalt and sidewalks.
local MARKET = { z0 = -1051, z1 = -1029, walk = 5 } -- Market Street (22 of asphalt, 5-stud sidewalks)
local NORTH = { z0 = -1341, z1 = -1319, walk = 5 } -- North Avenue
local LOOP = { x0 = -588, x1 = -572 } -- Westbridge Loop (west), no sidewalk in the greybox
local LINDEN = { x0 = -407, x1 = -393, walk = 5 } -- Linden Court, from Market Street to the Linear Park
-- Willow Crescent's centre line: the greybox's, and the proposed one (its north side 12 south).
local CRES_GREYBOX = { { -470, -1051 }, { -495, -1110 }, { -495, -1185 }, { -462, -1240 }, { -400, -1268 }, { -325, -1262 }, { -272, -1220 }, { -258, -1155 }, { -275, -1095 }, { -310, -1051 } }
local CRES = { { -470, -1051 }, { -495, -1110 }, { -495, -1185 }, { -462, -1230 }, { -400, -1256 }, { -325, -1250 }, { -272, -1211 }, { -258, -1155 }, { -275, -1095 }, { -310, -1051 } }
local CRES_HALF = 8 -- 16 of asphalt
local CRES_WALK = 5 -- a sidewalk each side (asked of World Development)

-- Townhomes (TH-1): two rows of 8, each home 19 wide and 30 deep, three storeys, both rows facing the
-- shared courtyard between them. x -566..-414 (a 6-stud sidewalk strip on the Loop side).
local TH = { w = 19, d = 30, x0 = -566, n = 8 }
local TH_NORTH = { back = -1020, front = -990 } -- the row beside Market Street; its front faces south (+z)
local TH_SOUTH = { back = -914, front = -944 } -- the row beside the Linear Park; its front faces north (-z)
local COURT = { z0 = -984, z1 = -950 } -- the shared courtyard, between the two rows' front gardens

-- Apartments: the greybox's two blocks, three storeys, two flats a floor round a middle core; the
-- ground floor has the lobby and the bike room in one flat's place, so five flats a block.
local BLOCK_A = { x0 = -388, x1 = -300, z0 = -1022, z1 = -985, core0 = -351, core1 = -337, entrance = "south" } -- AP-1 flats 37 x 37
local BLOCK_B = { x0 = -300, x1 = -215, z0 = -960, z1 = -918, core0 = -264, core1 = -251, entrance = "north" } -- AP-2 flats 36 x 42
local APT_COURT = { x0 = -388, x1 = -305, z0 = -980, z1 = -918 }
local PARKING = { x0 = -295, x1 = -215, z0 = -1022, z1 = -965 }

-- Small homes (SH-1): 32 wide, 24 deep, two storeys, a 5-deep front porch, each facing the crescent.
-- c is the body's centre; f the way the front faces (towards the street); s the driveway's side.
local SH = { w = 32, d = 24, porch = 5 }
local HOMES = {
	{ id = "1", c = { -548, -1092 }, f = { 1, 0 }, s = 1 },
	{ id = "2", c = { -548, -1150 }, f = { 1, 0 }, s = -1 },
	{ id = "3", c = { -548, -1208 }, f = { 1, 0 }, s = 1 },
	{ id = "4", c = { -505, -1272 }, a = 29.5, s = -1 },
	{ id = "5", c = { -420, -1296 }, f = { 0, 1 }, s = 1 },
	{ id = "6", c = { -340, -1294 }, f = { 0, 1 }, s = -1 },
	{ id = "7", c = { -262, -1284 }, a = 127.8, s = -1 },
	{ id = "8", c = { -218, -1215 }, f = { -1, 0 }, s = 1 },
	{ id = "9", c = { -218, -1150 }, f = { -1, 0 }, s = -1 },
}
local TREES_PER_LOT = { 3, 2, 4, 5, 3, 4, 2, 3, 5 } -- 2 to 5 a lot, front and back together

for _, h in HOMES do
	if h.a then h.f = { math.cos(math.rad(h.a)), math.sin(math.rad(h.a)) } end
	h.r = { -h.f[2], h.f[1] } -- the home's side direction
	h.p = { h.c[1] + h.f[1] * SH.d / 2, h.c[2] + h.f[2] * SH.d / 2 } -- the middle of the front wall
end
-- A point in a home's own frame: lx across the front, lz back from the front wall (porch is -5..0).
local function homePt(h, lx, lz) return { h.p[1] + h.r[1] * lx - h.f[1] * lz, h.p[2] + h.r[2] * lx - h.f[2] * lz } end
local function homeQuad(h, x0, z0, x1, z1) return { homePt(h, x0, z0), homePt(h, x1, z0), homePt(h, x1, z1), homePt(h, x0, z1) } end

local function distToPolyline(px, pz, line)
	local best = math.huge
	for i = 1, #line - 1 do
		local a, b = line[i], line[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((px - a[1]) * dx + (pz - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		local qx, qz = a[1] + dx * t, a[2] + dz * t
		best = math.min(best, math.sqrt((px - qx) ^ 2 + (pz - qz) ^ 2))
	end
	return best
end
-- How far each home's front wall is from the crescent's asphalt, along a driveway on side s.
local function reachOf(h, s)
	local lx = s * 23 -- the driveway's middle
	local lz = 0
	while lz > -200 do
		local q = homePt(h, lx, lz)
		if distToPolyline(q[1], q[2], CRES) <= CRES_HALF then break end
		lz -= 0.5
	end
	return -lz
end
for _, h in HOMES do
	-- the driveway goes on the side nearer the asphalt (the listed side when they're about equal)
	local here, other = reachOf(h, h.s), reachOf(h, -h.s)
	if other < here - 4 then h.s = -h.s end
	h.reach = math.min(here, other + 4) -- the driveway runs from the front wall's line to the asphalt
	h.reach = reachOf(h, h.s)
	local mid = homePt(h, 0, -SH.porch)
	h.yard = distToPolyline(mid[1], mid[2], CRES) - CRES_HALF - CRES_WALK -- porch edge to the sidewalk
end

-- A check that no two homes, driveways or the townhomes overlap (printed; the picture shows them).
local function quadBox(q)
	local x0, z0, x1, z1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in q do x0 = math.min(x0, p[1]); x1 = math.max(x1, p[1]); z0 = math.min(z0, p[2]); z1 = math.max(z1, p[2]) end
	return x0, z0, x1, z1
end
do
	local boxes = {}
	for _, h in HOMES do
		table.insert(boxes, { "home " .. h.id, quadBox(homeQuad(h, -16, -SH.porch, 16, SH.d)) })
	end
	local clashes = 0
	for i = 1, #boxes do
		for j = i + 1, #boxes do
			local a, b = boxes[i], boxes[j]
			if a[2] < b[4] and b[2] < a[4] and a[3] < b[5] and b[3] < a[5] then
				clashes += 1
				print("overlap (bounding boxes):", a[1], b[1])
			end
		end
	end
	for _, h in HOMES do
		print(string.format("home %s: front yard %.1f to the sidewalk, driveway %.1f long", h.id, h.yard, h.reach))
	end
	print("home bounding-box overlaps:", clashes)

	-- Ask C's kerb cuts, for World Development: where each driveway's middle line meets the
	-- asphalt's edge, the driveway's width (10), the cut (the driveway plus 1 each side, 12) and how
	-- long the cut is along the kerb (longer where the driveway meets the crescent at an angle).
	print("| Home | Driveway meets the asphalt at (x, z) | Driveway runs toward | Angle off square | Cut along the kerb |")
	print("|---|---|---|---|---|")
	for _, h in HOMES do
		local q = homePt(h, h.s * 23, -h.reach)
		local best, t = math.huge, nil
		for i = 1, #CRES - 1 do
			local a, b = CRES[i], CRES[i + 1]
			local dx, dz = b[1] - a[1], b[2] - a[2]
			local u = math.clamp(((q[1] - a[1]) * dx + (q[2] - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
			local d = math.sqrt((q[1] - a[1] - dx * u) ^ 2 + (q[2] - a[2] - dz * u) ^ 2)
			if d < best then
				local len = math.sqrt(dx * dx + dz * dz)
				best, t = d, { dx / len, dz / len }
			end
		end
		local sin = math.abs(t[1] * h.f[2] - t[2] * h.f[1]) -- the driveway against the kerb line
		local angle = math.deg(math.acos(math.clamp(sin, 0, 1)))
		print(string.format("| %s | (%.1f, %.1f) | (%.2f, %.2f) | %.0f° | %.1f |", h.id, q[1], q[2], h.f[1], h.f[2], angle, 12 / sin))
	end
end

----------------------------------------------------------------------------------------------------
-- 30. The site plan
----------------------------------------------------------------------------------------------------
do
	local s = sheet(1640, 1330, "30 · Westbridge Residential: the site plan (for your approval)",
		"Sites 27–29, west of Downtown. 35 homes: 16 townhomes, 10 flats in two blocks, 9 small homes. North is up. Planning only: nothing is built.")
	panel(s, 24, 72, 1040, 1240, nil)
	local K = 2.35
	local v = view(s, 34, 82, -615, -1372, K, false)

	-- ground
	v.rect(-600, -1360, -200, -910, C.lawn)
	v.rect(-600, -910, -200, -872, C.lawnDark)
	v.label(-470, -893, "Linear Park buffer (World Development)", 11, 'fill="#ffffff" stroke="#3d5f2c"')
	v.rect(-200, -1365, -190, -872, "#e6e6e6")
	v.line({ { -200, -1365 }, { -200, -872 } }, C.dash, 1.5, 'stroke-dasharray="8 5"')
	v.label(-196, -1180, "Downtown", 11, 'fill="' .. C.grey .. '" transform="rotate(-90 ' .. f1(v.px(-196)) .. " " .. f1(v.py(-1180)) .. ')"')

	-- streets: the Loop, Market Street, North Avenue, Linden Court
	v.rect(LOOP.x0, -1365, LOOP.x1, -872, C.asphalt)
	v.label((LOOP.x0 + LOOP.x1) / 2, -1180, "Westbridge Loop", 10, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((LOOP.x0 + LOOP.x1) / 2)) .. " " .. f1(v.py(-1180)) .. ')"')
	for _, st in { MARKET, NORTH } do
		v.rect(LOOP.x1, st.z0 - st.walk, -200, st.z0, C.walk)
		v.rect(LOOP.x1, st.z1, -200, st.z1 + st.walk, C.walk)
		v.rect(LOOP.x0, st.z0, -190, st.z1, C.asphalt)
	end
	v.label(-330, (MARKET.z0 + MARKET.z1) / 2, "Market Street", 12, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.label(-470, (NORTH.z0 + NORTH.z1) / 2, "North Avenue", 12, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.rect(LINDEN.x0 - LINDEN.walk, MARKET.z1 + MARKET.walk, LINDEN.x1 + LINDEN.walk, -910, C.walk)
	v.rect(LINDEN.x0, MARKET.z1, LINDEN.x1, -910, C.asphalt)
	v.label(-400, -932, "Linden Court", 9, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px(-400)) .. " " .. f1(v.py(-932)) .. ')"')

	-- Willow Crescent: sidewalks, asphalt; the greybox's north side dashed
	v.line(CRES, C.walk, (CRES_HALF + CRES_WALK) * 2 * K)
	v.line(CRES, C.asphalt, CRES_HALF * 2 * K)
	v.line(CRES_GREYBOX, C.ask, 1.6, 'stroke-dasharray="6 4"')
	v.label(-497, -1150, "Willow Crescent", 10, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px(-497)) .. " " .. f1(v.py(-1150)) .. ')"')

	-- World Development's park and corner shop (site 30), outlined only
	v.rect(-455, -1218, -285, -1095, "#9cc47a", 'stroke="' .. C.dash .. '" stroke-width="1.2" stroke-dasharray="6 4"')
	v.label(-370, -1160, "Neighbourhood park", 12)
	v.label(-370, -1146, "site 30 · World Development", 10, 'fill="' .. C.grey .. '"')
	v.rect(-245, -1085, -215, -1060, "#e9e4d8", 'stroke="' .. C.dash .. '" stroke-width="1.2" stroke-dasharray="6 4"')
	v.label(-230, -1072.5, "corner shop", 9, 'fill="' .. C.grey .. '"')

	-- the asks of World Development, marked
	v.rect(-572, -1024, -566, -910, C.askFill, 'stroke="' .. C.ask .. '" stroke-width="1.4"')
	local function ask(x, z, n)
		v.circle(x, z, 5.2, C.ask)
		v.label(x, z, n, 11, 'fill="#ffffff" stroke="' .. C.ask .. '" font-weight="700"')
	end
	ask(-579, -960, "A")
	ask(-370, -1270, "B")
	ask(-262, -1122, "C")
	ask(-226, -1000, "D")

	-- Townhomes: courtyard, front gardens, homes, stoops, back gardens
	v.rect(TH.x0, COURT.z0, TH.x0 + TH.w * TH.n, COURT.z1, C.lawn)
	v.rect(TH.x0, -969.5, -412, -964.5, C.paving) -- the courtyard walk, out to Linden Court
	v.rect(-572, -969.5, TH.x0, -964.5, C.paving)
	for i = 0, 5 do
		local x = TH.x0 + 12 + i * 25.6
		v.circle(x, if i % 2 == 0 then -976 else -958, 4.6, C.tree, 'stroke="' .. C.treeEdge .. '" stroke-width="1"')
	end
	for i = 0, 2 do
		v.rect(TH.x0 + 30 + i * 50, -972, TH.x0 + 36 + i * 50, -971, "#6b4a2a") -- benches
	end
	for r, row in { TH_NORTH, TH_SOUTH } do
		local dir = if row.front > row.back then 1 else -1 -- the way the front faces
		for i = 0, TH.n - 1 do
			local x0 = TH.x0 + i * TH.w
			local col = BRICK[(i + (r - 1) * 3) % #BRICK + 1][2]
			v.rect(x0, row.back, x0 + TH.w, row.front, col, 'stroke="#4a3a30" stroke-width="0.8"')
			v.rect(x0 + 0.3, row.back, x0 + TH.w - 0.3, row.back + (if dir > 0 then 1.4 else -1.4), C.roof, 'opacity="0.45"') -- parapet line at the back
			-- front garden behind a railing, the stoop on the door side
			v.rect(x0, row.front, x0 + TH.w, row.front + dir * 6, "#9cc47a")
			v.line({ { x0, row.front + dir * 6 }, { x0 + TH.w, row.front + dir * 6 } }, C.iron, 1)
			v.rect(x0 + 2.6, row.front, x0 + 6.6, row.front + dir * 4, C.stone)
			v.label(x0 + TH.w / 2, (row.back + row.front) / 2, tostring((r - 1) * 8 + i + 1), 9, 'fill="#ffffff" stroke="#333"')
		end
		-- the back strip: a low brick wall and planting along the street or the park
		v.rect(TH.x0, row.back, TH.x0 + TH.w * TH.n, row.back - dir * 4, C.hedge)
	end
	v.label(-490, -976.5, "townhomes 1–8 face south, 9–16 face north", 9)
	v.label(-490, -957.5, "shared courtyard 152 × 34", 9)

	-- Apartments: courtyard, parking, the two blocks with their cores
	v.rect(APT_COURT.x0, APT_COURT.z0, APT_COURT.x1, APT_COURT.z1, C.lawn)
	v.line({ { -344, -985 }, { -344, -960 }, { -300, -960 } }, C.paving, 4 * K)
	v.line({ { -388, -972 }, { -344, -972 } }, C.paving, 4 * K)
	for _, t in { { -378, -935 }, { -360, -952 }, { -322, -930 }, { -380, -962 }, { -316, -965 } } do
		v.circle(t[1], t[2], 4.6, C.tree, 'stroke="' .. C.treeEdge .. '" stroke-width="1"')
	end
	v.rect(PARKING.x0, PARKING.z0, PARKING.x1, PARKING.z1, C.asphalt)
	for i = 0, 8 do
		local x = PARKING.x0 + 4 + i * 9
		v.line({ { x, PARKING.z0 + 1 }, { x, PARKING.z0 + 18 } }, C.stall, 0.9)
		v.line({ { x, PARKING.z1 - 1 }, { x, PARKING.z1 - 18 } }, C.stall, 0.9)
	end
	v.rect(PARKING.x0 + 4, PARKING.z1 - 18, PARKING.x0 + 13, PARKING.z1 - 1, C.access, 'opacity="0.55"')
	v.rect(-262, MARKET.z1, -248, PARKING.z0, C.asphalt) -- the way in from Market Street
	v.label(-255, -993, "residents' parking · 16 spaces", 9, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	for _, b in { BLOCK_A, BLOCK_B } do
		v.rect(b.x0, b.z0, b.x1, b.z1, "#c9a77c", 'stroke="#5a4632" stroke-width="1"')
		v.rect(b.core0, b.z0, b.core1, b.z1, C.core)
		local ez = if b.entrance == "south" then b.z1 else b.z0
		local dir = if b.entrance == "south" then 1 else -1
		v.rect(b.core0 - 2, ez, b.core1 + 2, ez + dir * 5, C.iron, 'opacity="0.75"') -- the entrance canopy
	end
	-- balconies (upper floors) on each flat's front
	for _, bal in { { -381, -359, -985 }, { -329, -307, -985 } } do
		v.rect(bal[1], bal[3], bal[2], bal[3] + 4, "#ffffff", 'stroke="#555" stroke-width="0.8" opacity="0.8"')
	end
	v.label((BLOCK_A.x0 + BLOCK_A.x1) / 2, -1012, "Block A · flats A1–A5 (AP-1)", 10, 'fill="#ffffff" stroke="#5a4632"')
	v.label((BLOCK_A.x0 + BLOCK_A.x1) / 2, -1002, "3 storeys", 9, 'fill="#ffffff" stroke="#5a4632"')
	v.label((BLOCK_B.x0 + BLOCK_B.x1) / 2, -942, "Block B · flats B1–B5 (AP-2)", 10, 'fill="#ffffff" stroke="#5a4632"')
	v.label((BLOCK_B.x0 + BLOCK_B.x1) / 2, -932, "3 storeys", 9, 'fill="#ffffff" stroke="#5a4632"')
	v.label(-346, -926, "apartment courtyard", 9)

	-- Small homes: lots' driveways, porches, homes, trees
	for i, h in HOMES do
		local col = SIDING[i][2]
		v.poly(homeQuad(h, h.s * 18, -h.reach, h.s * 28, 16), C.paving) -- the driveway and its parking pad
		v.poly(homeQuad(h, -2, -h.reach + 0.1, 2, -SH.porch), C.patio) -- the front walk
		v.poly(homeQuad(h, -14, -SH.porch, 14, 0), C.trim, 'stroke="#777" stroke-width="0.7"')
		v.poly(homeQuad(h, -16, 0, 16, SH.d), col, 'stroke="#3a3a3a" stroke-width="0.9"')
		local ridge = { homePt(h, 0, 0.6), homePt(h, 0, SH.d - 0.6) }
		v.line(ridge, "#ffffff", 1.1, 'opacity="0.7"') -- the front gable's ridge
		local m = homePt(h, 0, SH.d / 2)
		v.label(m[1], m[2], h.id, 10, 'fill="#ffffff" stroke="#333"')
		-- trees: front first (opposite the driveway), then the back
		local spots = { { -h.s * 9, -SH.porch - 7 }, { -h.s * 15, -SH.porch - 3 }, { -10, SH.d + 4 }, { 6, SH.d + 4.5 }, { h.s * 14, SH.d + 3.5 } }
		for t = 1, TREES_PER_LOT[i] do
			local q = homePt(h, spots[t][1], spots[t][2])
			v.circle(q[1], q[2], if t <= 2 then 4.2 else 3.6, C.tree, 'stroke="' .. C.treeEdge .. '" stroke-width="1" opacity="0.92"')
		end
	end

	-- area labels

	-- scale bar
	v.rect(-590, -1366, -540, -1363, C.ink)
	v.label(-565, -1369.5, "50 studs", 9)

	-- the side panel
	local X = 1080
	panel(s, X, 72, 536, 1240, nil)
	s.text(X + 16, 100, "What's on the plan", 17, 'font-weight="800" fill="' .. C.ink .. '"')
	local rows = {
		{ "Townhomes 1–16", "TH-1 · 19 × 30 · 3 storeys", "two rows of 8 round a shared courtyard" },
		{ "Flats A1–A5", "AP-1 · 37 × 37 · one floor", "block A, 3 storeys, lobby on the ground floor" },
		{ "Flats B1–B5", "AP-2 · 36 × 42 · one floor", "block B, 3 storeys, bike room on the ground floor" },
		{ "Small homes 1–9", "SH-1 · 32 × 24 · 2 storeys", "a porch, a driveway and a garden each" },
	}
	local y = 128
	for _, r in rows do
		s.text(X + 16, y, r[1], 13, 'font-weight="700" fill="' .. C.ink .. '"')
		s.text(X + 150, y, r[2], 12)
		s.text(X + 150, y + 16, r[3], 11, 'fill="' .. C.grey .. '"')
		y += 40
	end
	s.text(X + 16, y + 2, "35 homes in all, plus the 16 residents' parking spaces.", 12, 'font-weight="700" fill="' .. C.ink .. '"')
	y += 30
	s.lines(X + 16, y, {
		"Every home is one of four floor plans (picture 32), so one Premium Home",
		"Design Kit fits every home of its type. Each repeat gets its own colours.",
		"Sizes are the outside walls, in studs. The studio is 26 × 33, one room.",
	}, 11, 15, 'fill="' .. C.grey .. '"')
	y += 62

	s.text(X + 16, y, "Changes from the approved greybox", 15, 'font-weight="800" fill="' .. C.ink .. '"')
	y += 22
	s.lines(X + 16, y, {
		"• Townhomes 20 × 22, 2 storeys → 19 × 30, 3 storeys. At the game's furniture",
		"  size the greybox home would be smaller than the studio. Courtyard 56 → 34.",
		"• Small homes 26 × 22, 1 storey → 32 × 24, 2 storeys, for the same reason.",
		"• Apartment blocks: the same footprints, 48 → about 38 high (3 storeys).",
		"• Small homes 4 and 7 turned to face the crescent's corners.",
	}, 11, 15)
	y += 92

	s.text(X + 16, y, "Asked of World Development (orange): all agreed", 15, 'font-weight="800" fill="' .. C.ask .. '"')
	y += 22
	s.lines(X + 16, y, {
		"A  A 6-stud sidewalk strip on the Loop's east side, beside the townhomes",
		"    (the greybox puts the end homes against the asphalt).",
		"B  Willow Crescent's north side 12 studs south (the dashed line is today's),",
		"    so homes 5 and 6 get front yards (13–18 instead of 1–7). The park",
		"    grows north to the new inner sidewalk (about z −1,243).",
		"C  A 5-stud sidewalk on both sides of the crescent, and a kerb cut at each",
		"    driveway (positions with the approved plan).",
		"D  The parking's way in from Market Street, 14 wide.",
		"World Development agreed all four on 2026-12-19, once you approve.",
	}, 11, 15)
	y += 150

	s.text(X + 16, y, "The first build (once you approve)", 15, 'font-weight="800" fill="' .. C.ink .. '"')
	y += 22
	s.lines(X + 16, y, {
		"Outsides only: the homes, gardens, trees and walks, doors closed,",
		"blinds down in the windows. Nothing for sale, no interiors.",
		"In order, each measured as it's built: the townhomes, the small homes,",
		"the apartment blocks, then the finishing and the phone check. The",
		"apartments are last: if the phone budget runs short, they stay greybox.",
	}, 11, 15)
	y += 92

	s.text(X + 16, y, "Not decided here", 15, 'font-weight="800" fill="' .. C.ink .. '"')
	y += 22
	s.lines(X + 16, y, {
		"Prices, levels, buying, renting and moving: the housing plan, next.",
		"Gameplay's framework proposes a flat at Level 14, a townhome at 17 and a",
		"house at 19; those are yours to approve with that plan.",
		"Names and addresses: proposed in the plan (Linden Court, Willow Crescent).",
	}, 11, 15, 'fill="' .. C.grey .. '"')
	y += 76

	s.text(X + 16, y, "Legend", 13, 'font-weight="700" fill="' .. C.ink .. '"')
	y += 12
	swatch(s, X + 16, y, C.tree, "a tree (2–5 a lot; library maples, oaks, birches)")
	swatch(s, X + 16, y + 22, C.paving, "walks, driveways and parking pads")
	swatch(s, X + 16, y + 44, C.askFill, "asked of World Development")
	swatch(s, X + 280, y, C.core, "stair and lift core")
	swatch(s, X + 280, y + 22, C.iron, "entrance canopy")
	swatch(s, X + 280, y + 44, C.access, "accessible space")

	s.write("docs/world/westbridge/30-residential-site-plan.svg")
end

----------------------------------------------------------------------------------------------------
-- 31. The fronts
----------------------------------------------------------------------------------------------------
-- A sash window with a stone lintel and sill.
local function window(e, x0, y0, x1, y1, frame, lintel)
	e.rect(x0 - 0.5, y1, x1 + 0.5, y1 + 0.8, lintel or C.stone)
	e.rect(x0 - 0.4, y0 - 0.6, x1 + 0.4, y0, lintel or C.stone)
	e.rect(x0, y0, x1, y1, "#e8e2d6") -- drawn blinds, until the interiors exist
	e.rect(x0 + 0.25, y0 + 0.25, x1 - 0.25, (y0 + y1) / 2 - 0.15, C.glass, 'opacity="0.7"')
	e.rect(x0, y0, x1, y1, "none", 'stroke="' .. frame .. '" stroke-width="1.6"')
	e.line({ { x0, (y0 + y1) / 2 }, { x1, (y0 + y1) / 2 } }, frame, 1.2)
	e.line({ { (x0 + x1) / 2, y0 }, { (x0 + x1) / 2, y1 } }, frame, 0.8)
end

local function townhome(e, x0, i)
	local brick, door = BRICK[i][2], DOOR[i]
	local frame = "#222"
	e.rect(x0, 0, x0 + 19, 2.4, C.stoneDark) -- plinth
	e.rect(x0, 2.4, x0 + 19, 36.4, brick)
	e.rect(x0 - 0.3, 36.4, x0 + 19.3, 37.8, C.trim) -- cornice
	e.rect(x0, 37.8, x0 + 19, 39.2, brick)
	e.rect(x0 - 0.2, 39.2, x0 + 19.2, 39.7, C.stone) -- coping
	e.line({ { x0, 0 }, { x0, 39.7 } }, "#3a2e26", 0.8)
	-- the stoop: three steps up to the door, black iron rails
	for st = 0, 2 do e.rect(x0 + 1.8 + st * 0.0, st * 0.8, x0 + 7.6, (st + 1) * 0.8, C.stone, 'stroke="#a49a87" stroke-width="0.4"') end
	e.line({ { x0 + 1.8, 2.4 }, { x0 + 1.8, 5.6 } }, C.iron, 1.1)
	e.line({ { x0 + 7.6, 2.4 }, { x0 + 7.6, 5.6 } }, C.iron, 1.1)
	-- the door with its transom and a stone surround
	e.rect(x0 + 2.4, 2.4, x0 + 7.0, 12.0, C.stone)
	e.rect(x0 + 2.9, 2.4, x0 + 6.5, 9.8, door)
	e.rect(x0 + 2.9, 10.1, x0 + 6.5, 11.5, C.glass)
	e.circle(x0 + 6.0, 6.0, 0.22, "#c9a24a")
	e.rect(x0 + 3.6, 12.6, x0 + 5.8, 13.4, "#f6e3a8") -- the porch light, no shadow
	-- ground floor: a wide window
	window(e, x0 + 9.4, 4.2, x0 + 16.8, 11.6, frame)
	-- the upper floors: two windows each, window boxes on the first floor
	for _, f in { { 16.4, 23.6, true }, { 27.4, 34.2, false } } do
		for _, wx in { 2.8, 11.6 } do
			window(e, x0 + wx, f[1], x0 + wx + 4.6, f[2], frame)
			if f[3] then
				e.rect(x0 + wx - 0.2, f[1] - 1.6, x0 + wx + 4.8, f[1] - 0.6, "#5a3b2a")
				for k = 0, 4 do e.circle(x0 + wx + 0.4 + k * 1.0, f[1] - 0.4, 0.55, if k % 2 == 0 then "#c8384a" else "#f2f2f2") end
			end
		end
	end
	-- the front garden's railing
	e.line({ { x0 + 8.2, 2.6 }, { x0 + 19, 2.6 } }, C.iron, 1)
	for k = 0, 10 do e.line({ { x0 + 8.4 + k, 0 }, { x0 + 8.4 + k, 2.6 } }, C.iron, 0.6) end
end

local function smallHome(e, x0, colour, mirror)
	local W = 32
	local function X(a) return if mirror then x0 + W - a else x0 + a end
	local function R(a0, b0, a1, b1, fill, extra) e.rect(X(a0), b0, X(a1), b1, fill, extra) end
	local trim = C.trim
	-- the stone base and walls
	R(0, 0, W, 2.0, C.stoneDark)
	R(0, 2.0, W, 23.5, colour)
	for yy = 3.0, 13.0, 1.1 do e.line({ { X(0), yy }, { X(W), yy } }, "#000000", 0.35, 'opacity="0.16"') end -- lap siding
	-- the front gable: shingles, deep eaves, exposed rafter tails
	local ridge = 23.5 + 16 * math.tan(math.rad(30))
	e.poly({ { X(-1.6), 22.6 }, { X(W / 2), ridge + 0.9 }, { X(W + 1.6), 22.6 } }, C.roof)
	e.poly({ { X(0.4), 23.5 }, { X(W / 2), ridge - 0.6 }, { X(W - 0.4), 23.5 } }, colour)
	for yy = 24.2, ridge - 1.2, 0.9 do e.line({ { X(0.6), yy }, { X(W - 0.6), yy } }, "#000000", 0.3, 'opacity="0.18"') end
	e.rect(X(W / 2 - 2.2), 26.2, X(W / 2 + 2.2), 29.6, "#e8e2d6", 'stroke="' .. trim .. '" stroke-width="1.4"') -- gable window
	R(0, 13.0, W, 13.8, trim) -- the band between the floors
	-- the porch: low hipped roof, three tapered columns on stone piers, three steps
	R(1.0, 11.2, W - 1.0, 12.6, C.roof)
	R(1.4, 10.6, W - 1.4, 11.2, trim)
	for _, cx in { 2.6, 16.0, 29.4 } do
		R(cx - 1.4, 2.0, cx + 1.4, 5.6, C.stoneDark)
		e.poly({ { X(cx - 1.0), 5.6 }, { X(cx - 0.55), 10.6 }, { X(cx + 0.55), 10.6 }, { X(cx + 1.0), 5.6 } }, trim)
	end
	R(4.2, 4.6, 14.6, 5.0, trim) -- porch rail, left
	R(17.4, 4.6, 27.8, 5.0, trim)
	for st = 0, 2 do R(16.6 - 0.0, st * 0.66, 20.4, (st + 1) * 0.66, C.stone) end
	-- the door (off centre, at the hall) and the ground-floor windows
	R(16.8, 2.0, 20.2, 9.4, "#5a3b2a")
	R(17.3, 7.4, 19.7, 8.9, C.glass)
	window(e, math.min(X(3.0), X(13.0)), 4.0, math.max(X(3.0), X(13.0)), 9.6, trim, trim)
	e.line({ { X(6.3), 4.0 }, { X(6.3), 9.6 } }, trim, 1.2)
	e.line({ { X(9.7), 4.0 }, { X(9.7), 9.6 } }, trim, 1.2)
	window(e, math.min(X(23.0), X(29.0)), 4.0, math.max(X(23.0), X(29.0)), 9.6, trim, trim)
	-- upstairs: the bedrooms' windows
	window(e, math.min(X(3.5), X(12.5)), 15.8, math.max(X(3.5), X(12.5)), 21.4, trim, trim)
	e.line({ { X(8.0), 15.8 }, { X(8.0), 21.4 } }, trim, 1.2)
	window(e, math.min(X(23.5), X(28.5)), 15.8, math.max(X(23.5), X(28.5)), 21.4, trim, trim)
	R(18.0, 16.4, 20.6, 20.6, "#e8e2d6", 'stroke="' .. trim .. '" stroke-width="1.2"') -- the landing window
	R(17.8, 10.0, 19.2, 10.5, "#f6e3a8") -- porch light
end

local function apartmentBlockA(e)
	local W = 88
	local brick, frame = "#c9a77c", "#2b2b2b"
	e.rect(0, 0, W, 1.2, C.stoneDark)
	e.rect(0, 1.2, W, 35.6, brick)
	e.rect(0, 1.2, W, 13.4, "#b48f62") -- a darker ground storey
	e.rect(-0.3, 35.6, W + 0.3, 36.8, "#3a3a3a") -- the parapet's cap
	e.rect(0, 36.8, W, 37.6, "#3a3a3a")
	-- the core: charcoal panels with the stair's tall window, the entrance and its canopy
	e.rect(37, 1.2, 51, 37.6, "#4a4c50")
	e.rect(40, 14.6, 48, 33.8, C.glassDeep, 'stroke="' .. frame .. '" stroke-width="1.6"')
	for yy = 18.6, 30, 4.2 do e.line({ { 40, yy }, { 48, yy } }, frame, 1) end
	e.rect(39.0, 1.2, 49.0, 10.2, "#a9c3c5", 'stroke="' .. frame .. '" stroke-width="1.8"')
	e.line({ { 44, 1.2 }, { 44, 10.2 } }, frame, 1.2)
	e.rect(36, 10.8, 52, 11.8, "#2b2b2b") -- the canopy
	e.rect(38.6, 12.0, 49.4, 13.2, "#2b2b2b")
	e.label(44, 12.6, "LINDEN COURT APARTMENTS", 7, 'fill="#ffffff" stroke="#2b2b2b" font-weight="700"')
	-- flats: big living-room windows at the front, a balcony on each upper flat
	for _, fx in { 0, 51 } do
		for f, y0 in { 1.2, 13.4, 24.6 } do
			local ground = f == 1
			if ground and fx == 51 then
				-- the bike room: a glazed front with double doors
				e.rect(fx + 4, 2.0, fx + 33, 10.6, C.glass, 'stroke="' .. frame .. '" stroke-width="1.6"')
				for k = 1, 4 do e.line({ { fx + 4 + k * 5.8, 2.0 }, { fx + 4 + k * 5.8, 10.6 } }, frame, 1) end
				e.label(fx + 18.5, 11.8, "bikes", 7, 'fill="#ffffff" stroke="#6a5030"')
			else
				window(e, fx + 3.0, y0 + 2.6, fx + 12.4, y0 + 9.4, frame, "#e9e2d2")
				window(e, fx + 15.6, y0 + 2.6, fx + 33.0, y0 + 9.4, frame, "#e9e2d2")
				e.line({ { fx + 21.4, y0 + 2.6 }, { fx + 21.4, y0 + 9.4 } }, frame, 1.2)
				e.line({ { fx + 27.2, y0 + 2.6 }, { fx + 27.2, y0 + 9.4 } }, frame, 1.2)
				if not ground then
					e.rect(fx + 8, y0 - 0.4, fx + 30, y0 + 0.2, "#3a3a3a") -- balcony slab
					e.rect(fx + 8, y0 + 0.2, fx + 30, y0 + 3.6, "#b9d0d6", 'opacity="0.55" stroke="#2b2b2b" stroke-width="1"')
					e.line({ { fx + 8, y0 + 3.6 }, { fx + 30, y0 + 3.6 } }, "#2b2b2b", 1.4)
				end
			end
		end
	end
	-- the floor lines
	for _, yy in { 13.4, 24.6 } do
		e.line({ { 0, yy }, { 37, yy } }, "#8f7350", 0.8)
		e.line({ { 51, yy }, { W, yy } }, "#8f7350", 0.8)
	end
end

do
	local s = sheet(1640, 1250, "31 · Westbridge Residential: the fronts (for your approval)",
		"Drawn to size from the street. Each repeat gets its own colours. Doors stay closed and blinds stay down until the interiors are built.")
	s.add('<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#dfe9ef"/><stop offset="1" stop-color="#f7f9fa"/></linearGradient></defs>')

	-- the townhomes: a run of four
	panel(s, 24, 72, 820, 520, "Townhomes (TH-1): a run of four, facing the courtyard")
	s.add('<rect x="30" y="104" width="808" height="440" fill="url(#sky)"/>')
	local e = view(s, 52, 530, 0, 0, 10, true)
	e.rect(-2, -1.2, 78, 0, "#9cc47a")
	for i = 1, 4 do townhome(e, (i - 1) * 19, i) end
	s.lines(40, 560, {
		"Three storeys of brick, each home its own colour: red, buff, brown, painted cream, deep red, grey, terracotta, painted sage, round the rows.",
		"Cast-stone lintels and sills, black sash windows, a cornice and parapet, a stoop with iron rails, a railed front garden, window boxes.",
	}, 11, 15, 'fill="' .. C.grey .. '"')

	-- the small homes: two, the second mirrored
	panel(s, 860, 72, 756, 520, "Small homes (SH-1): two of the nine, the second mirrored")
	s.add('<rect x="866" y="104" width="744" height="440" fill="url(#sky)"/>')
	local h = view(s, 884, 530, 0, 0, 9.2, true)
	h.rect(-2, -1.2, 76, 0, "#9cc47a")
	smallHome(h, 0, SIDING[1][2], false)
	smallHome(h, 40, SIDING[2][2], true)
	s.lines(876, 560, {
		"Two storeys under a front gable with deep eaves and shingles; lap siding; a full-width porch on stone piers.",
		"Nine colours, one each: sage, slate blue, clay red, cream, olive, warm grey, ochre, deep green, dusk blue.",
	}, 11, 15, 'fill="' .. C.grey .. '"')

	-- the apartment block
	panel(s, 24, 608, 820, 620, "Apartments: block A's front (block B is the same, 85 wide), facing the courtyard")
	s.add('<rect x="30" y="640" width="808" height="430" fill="url(#sky)"/>')
	local a = view(s, 52, 1060, 0, 0, 8.6, true)
	a.rect(-2, -1.2, 90, 0, C.paving)
	apartmentBlockA(a)
	s.lines(40, 1092, {
		"Three storeys: warm buff brick over a darker ground storey, black window frames, a balcony with a glass rail for each upper flat.",
		"The middle core in charcoal panels: the stair's tall window, glass entrance doors, a canopy with the building's name (proposed).",
		"Ground floor: the accessible flat on one side, the bike room behind glass on the other. Flat roof behind a low parapet.",
		"Block B's entrance faces the residents' parking.",
	}, 11, 15, 'fill="' .. C.grey .. '"')

	-- materials, lighting, budget
	panel(s, 860, 608, 756, 620, "Materials, lighting and the budget")
	local y = 650
	s.text(876, y, "Materials (the Westbridge textures and the Maplewood house kit's pieces, restyled)", 12, 'font-weight="700" fill="' .. C.ink .. '"')
	y += 14
	local mats = {
		{ "#9c4a3a", "townhome brick (eight colours)" }, { C.stone, "cast stone: lintels, sills, stoops" },
		{ "#c9a77c", "apartment buff brick" }, { "#4a4c50", "charcoal panels, the cores" },
		{ "#8a9a7b", "small-home lap siding (nine colours)" }, { C.stoneDark, "fieldstone piers and bases" },
		{ C.roof, "asphalt shingles, dark grey" }, { C.trim, "cream trim and porch columns" },
		{ C.iron, "black iron rails and canopies" }, { "#b9d0d6", "glass balcony rails" },
	}
	for i, m in mats do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		swatch(s, 876 + col * 370, y + row * 24, m[1], m[2])
	end
	y += 5 * 24 + 18
	s.text(876, y, "Lighting (your approval)", 12, 'font-weight="700" fill="' .. C.ink .. '"')
	s.lines(876, y + 18, {
		"A small light over each front door and the two entrances, as on Maplewood's porches: no shadows.",
		"A few low lamps on the courtyard walks, Westbridge's dark iron. No change to the place's lighting.",
		"Trees cast shadows, as always.",
	}, 11, 15)
	y += 78
	s.text(876, y, "The budget (measured at each checkpoint)", 12, 'font-weight="700" fill="' .. C.ink .. '"')
	s.lines(876, y + 18, {
		"Parts: about 16,000 in all (townhomes 4,000, small homes 6,300, apartments 3,600, gardens 2,000).",
		"One model per home type, copied, so the copies share their meshes.",
		"Lights: about 40, none casting a shadow.",
		"Planting: at most 30,000 triangles a lot (the landscaping standard); library trees only.",
		"If the phone readings leave no room, the apartment blocks wait: they're built last.",
	}, 11, 15)
	y += 100
	s.text(876, y, "Until the interiors exist (the first build)", 12, 'font-weight="700" fill="' .. C.ink .. '"')
	s.lines(876, y + 18, {
		"Front doors closed. Each window shows drawn blinds (one shared panel), so no empty room shows.",
		"Every stoop, porch, walk and driveway can be walked; nothing is for sale.",
		"The floor plans (picture 32) already fix where every window and door goes.",
	}, 11, 15)

	s.write("docs/world/westbridge/31-residential-fronts.svg")
end

----------------------------------------------------------------------------------------------------
-- 32. The floor plans
----------------------------------------------------------------------------------------------------
-- A floor plan in its own frame: x across the front (left to right), z back from the front wall (down).
local function floorPlan(s, ox, oy, k, plan, floor, title)
	local v = view(s, ox, oy, 0, 0, k, false)
	-- the title sits above anything drawn in front of the plan (garden, stoop, porch, balcony)
	local top = 0
	for _, x in plan.extra or {} do top = math.min(top, x[2]) end
	s.text(ox, oy + top * k - 9, title, 12, 'font-weight="700" fill="' .. C.ink .. '"')
	if plan.extra then
		for _, x in plan.extra do
			v.rect(x[1], x[2], x[3], x[4], x[5] or "#e9e4d8", 'stroke="#777" stroke-width="0.8" stroke-dasharray="3 2"')
			if x.name then v.label((x[1] + x[3]) / 2, (x[2] + x[4]) / 2 + 0.9, x.name, 7.5, 'fill="#555"') end
		end
	end
	v.rect(0, 0, plan.w, plan.d, C.wall)
	for _, r in floor.rooms do
		local fill = if r.kind == "stair" then C.stair elseif r.kind == "core" then C.core else C.room
		v.rect(r[1] + 0.25, r[2] + 0.25, r[3] - 0.25, r[4] - 0.25, fill)
		if r.kind == "stair" then
			local n = 8
			for i = 1, n - 1 do
				local z = r[2] + (r[4] - r[2]) * i / n
				v.line({ { r[1] + 0.5, z }, { r[3] - 0.5, z } }, "#8f877a", 0.8)
			end
		end
	end
	for _, w in floor.windows or {} do
		if w.wall == "front" then v.rect(w[1], -0.2, w[2], 1.0, C.glass)
		elseif w.wall == "back" then v.rect(w[1], plan.d - 1.0, w[2], plan.d + 0.2, C.glass)
		elseif w.wall == "left" then v.rect(-0.2, w[1], 1.0, w[2], C.glass)
		else v.rect(plan.w - 1.0, w[1], plan.w + 0.2, w[2], C.glass) end
	end
	for _, d in floor.doors or {} do
		if d.wall == "front" then v.rect(d[1], -0.2, d[2], 1.0, "#a0522d")
		elseif d.wall == "back" then v.rect(d[1], plan.d - 1.0, d[2], plan.d + 0.2, "#a0522d")
		elseif d.wall == "left" then v.rect(-0.2, d[1], 1.0, d[2], "#a0522d")
		else v.rect(plan.w - 1.0, d[1], plan.w + 0.2, d[2], "#a0522d") end
	end
	for _, sp in floor.spots or {} do
		v.rect(sp[1], sp[2], sp[3], sp[4], "#dce8f5", 'stroke="' .. C.spot .. '" stroke-width="1" stroke-dasharray="3 2" opacity="0.9"')
		v.label((sp[1] + sp[3]) / 2, (sp[2] + sp[4]) / 2, sp.name, 8, 'fill="' .. C.spot .. '"')
	end
	for _, r in floor.rooms do
		if r.name then
			local cx, cz = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
			local labelZ = if r.lz then r[2] + r.lz else cz
			v.label(cx, labelZ - (if r.size == false then 0 else 4.2 / k * 3), r.name, 9.5, 'fill="' .. C.ink .. '" font-weight="600"')
			if r.size ~= false then
				v.label(cx, labelZ + 3.6 / k * 3, string.format("%g × %g", r[3] - r[1], r[4] - r[2]), 8.5, 'fill="' .. C.grey .. '"')
			end
		end
	end
	return v
end

local TH1 = {
	w = 19, d = 30,
	extra = { { 2.6, -4, 6.6, 0, C.stone }, { 7, -4, 19, -1.2, "#cfe3b8", name = "railed front garden" } },
	floors = {
		{
			title = "Ground floor",
			rooms = {
				{ 1, 1, 18, 12, name = "Living room" }, { 1, 12, 5, 20, name = "WC", size = false }, { 5, 12, 9, 20, name = "Hall", size = false },
				{ 9, 12, 18, 20, name = "Stair", kind = "stair", size = false }, { 1, 20, 18, 29, name = "Kitchen and dining" },
			},
			windows = { { 9.4, 16.8, wall = "front" }, { 2.8, 7.8, wall = "back" } },
			doors = { { 2.9, 6.5, wall = "front" }, { 11, 14.6, wall = "back" } },
			spots = {
				{ 12.6, 1.4, 17.8, 11.6, name = "sofa" }, { 1.2, 2.4, 3.3, 10.4, name = "TV" }, { 7.4, 4.0, 10.4, 9.0, name = "table" },
				{ 7.0, 21.6, 12.0, 26.4, name = "dining" }, { 1.2, 26.6, 18, 29, name = "kitchen units" },
			},
		},
		{
			title = "First floor",
			rooms = {
				{ 1, 1, 18, 12, name = "Bedroom 2" }, { 1, 12, 9, 20, name = "Bathroom", size = false },
				{ 9, 12, 18, 20, name = "Stair", kind = "stair", size = false }, { 1, 20, 18, 29, name = "Bedroom 3" },
			},
			windows = { { 2.8, 7.4, wall = "front" }, { 11.6, 16.2, wall = "front" }, { 2.8, 7.4, wall = "back" }, { 11.6, 16.2, wall = "back" } },
			spots = { { 3.0, 1.6, 15.7, 10.3, name = "bed" }, { 3.0, 20.2, 15.7, 28.9, name = "bed" } },
		},
		{
			title = "Second floor",
			rooms = {
				{ 1, 1, 18, 12, name = "Main bedroom" }, { 1, 12, 9, 20, name = "En-suite", size = false },
				{ 9, 12, 18, 20, name = "Landing", kind = "stair", size = false }, { 1, 20, 18, 29, name = "Study" },
			},
			windows = { { 2.8, 7.4, wall = "front" }, { 11.6, 16.2, wall = "front" }, { 2.8, 7.4, wall = "back" }, { 11.6, 16.2, wall = "back" } },
			spots = { { 3.0, 1.6, 15.7, 10.3, name = "bed" }, { 3.0, 24.8, 10.0, 28.6, name = "desk" } },
		},
	},
}

local SH1 = {
	w = 32, d = 24,
	extra = { { 2, -5, 30, 0, "#efe9da", name = "porch" } },
	floors = {
		{
			title = "Ground floor",
			rooms = {
				{ 1, 1, 16, 14, name = "Living room" }, { 16, 1, 21, 23, name = "Hall", kind = "stair", size = false, lz = 4 },
				{ 21, 1, 31, 14, name = "Den or bedroom" }, { 1, 14, 16, 23, name = "Kitchen and dining" }, { 21, 14, 31, 23, name = "Bath and laundry" },
			},
			windows = { { 3, 13, wall = "front" }, { 23, 29, wall = "front" }, { 3, 11, wall = "back" }, { 24, 28, wall = "back" }, { 4, 10, wall = "left" } },
			doors = { { 16.8, 20.2, wall = "front" }, { 12.4, 15.6, wall = "back" } },
			spots = {
				{ 1.3, 2.2, 6.5, 12.8, name = "sofa" }, { 13.8, 3.0, 15.9, 11.0, name = "TV" }, { 8.0, 5.0, 11.0, 10.0, name = "table" },
				{ 21.6, 1.2, 30.3, 13.9, name = "bed" }, { 6.0, 15.0, 11.0, 20.0, name = "dining" }, { 1.2, 20.6, 10.0, 23, name = "kitchen units" },
			},
		},
		{
			title = "First floor",
			rooms = {
				{ 1, 1, 16, 14, name = "Bedroom 1" }, { 16, 1, 21, 23, name = "Landing", kind = "stair", size = false, lz = 4 }, { 21, 1, 31, 14, name = "Bedroom 2" },
				{ 1, 14, 9, 23, name = "Bathroom", size = false }, { 9, 14, 16, 23, name = "Dressing", size = false }, { 21, 14, 31, 23, name = "Study" },
			},
			windows = { { 3.5, 7.8, wall = "front" }, { 8.2, 12.5, wall = "front" }, { 23.5, 28.5, wall = "front" }, { 3, 7, wall = "back" }, { 24, 28, wall = "back" }, { 18, 20.6, wall = "front" } },
			spots = { { 2.0, 1.4, 14.7, 10.1, name = "bed" }, { 21.6, 1.2, 30.3, 13.9, name = "bed" }, { 22.0, 19.0, 29.0, 22.5, name = "desk" } },
		},
	},
}

local AP1 = {
	w = 37, d = 37,
	extra = { { 8, -6, 30, 0, "#e6edf0", name = "balcony" }, { 37, 14, 42, 26, C.core } },
	floors = {
		{
			title = "AP-1: one flat (block A, 37 × 37)",
			rooms = {
				{ 1, 1, 36, 16, name = "Living, kitchen and dining" }, { 14, 16, 36, 24, name = "Hall", size = false },
				{ 1, 16, 14, 36, name = "Bedroom 1" }, { 14, 24, 23, 36, name = "Bathroom", size = false }, { 23, 24, 36, 36, name = "Bedroom 2" },
			},
			windows = { { 2, 13, wall = "front" }, { 16, 30, wall = "front" }, { 3, 11, wall = "back" }, { 25, 33, wall = "back" }, { 16.5, 20.5, wall = "back" } },
			doors = { { 18, 21.6, wall = "right" }, { 13.2, 15.6, wall = "front" } },
			spots = {
				{ 2.0, 3.0, 7.2, 13.6, name = "sofa" }, { 24.0, 6.0, 29.0, 11.0, name = "dining" }, { 33.4, 2.0, 36.0, 15.0, name = "kitchen" },
				{ 2.6, 18.6, 11.3, 31.3, name = "bed" }, { 23.3, 25.4, 36.0, 34.1, name = "bed" },
			},
		},
	},
}

local AP2 = {
	w = 36, d = 42,
	extra = { { 7, -6, 29, 0, "#e6edf0", name = "balcony" }, { 36, 17, 41, 29, C.core } },
	floors = {
		{
			title = "AP-2: one flat (block B, 36 × 42)",
			rooms = {
				{ 1, 1, 35, 17, name = "Living, kitchen and dining" }, { 14, 17, 35, 25, name = "Hall", size = false },
				{ 1, 17, 14, 41, name = "Bedroom 1" }, { 14, 25, 23, 41, name = "Bathroom", size = false }, { 23, 25, 35, 41, name = "Bedroom 2" },
			},
			windows = { { 2, 13, wall = "front" }, { 16, 30, wall = "front" }, { 3, 11, wall = "back" }, { 25, 33, wall = "back" }, { 16.5, 20.5, wall = "back" } },
			doors = { { 19, 22.6, wall = "right" }, { 12.6, 15.0, wall = "front" } },
			spots = {
				{ 2.0, 3.0, 7.2, 13.6, name = "sofa" }, { 23.0, 6.0, 28.0, 11.0, name = "dining" }, { 32.4, 2.0, 35.0, 16.0, name = "kitchen" },
				{ 2.6, 19.6, 11.3, 32.3, name = "bed" }, { 24.6, 27.0, 33.3, 39.7, name = "bed" },
			},
		},
	},
}

-- The studio, for comparison (Config/Lifestyle HOMES.Studio1A, front wall drawn at the top).
local STUDIO = {
	w = 26.4, d = 33.6,
	floors = {
		{
			title = "The studio today (1A, Maplewood)",
			rooms = { { 0.35, 0.35, 26.05, 33.25, name = "One room" } },
			doors = { { 20.4, 24.9, wall = "front" } },
			spots = {
				{ 0.3, 20.1, 9.0, 33.2, name = "bed" }, { 10.2, 26.9, 17.2, 33.2, name = "desk" }, { 22.9, 19.0, 26.1, 33.2, name = "kitchen" },
				{ 8.6, 3.0, 13.8, 13.6, name = "sofa" },
			},
		},
	},
}

do
	local s = sheet(1640, 1280, "32 · Westbridge Residential: the floor plans (for your approval)",
		"One plan per home type, so one Premium Home Design Kit fits every home of its type. Fronts at the top. Blue: furniture spots, at the game's furniture sizes.")
	local k = 7.2
	-- TH-1: three floors
	panel(s, 24, 72, 760, 330, "TH-1 townhome · 19 × 30 · three storeys · 16 homes · about 1,710 in all")
	for i, f in TH1.floors do floorPlan(s, 50 + (i - 1) * 245, 160, k, TH1, f, f.title) end
	-- SH-1: two floors
	panel(s, 800, 72, 816, 330, "SH-1 small home · 32 × 24 · two storeys · 9 homes · about 1,540 in all")
	for i, f in SH1.floors do floorPlan(s, 830 + (i - 1) * 290, 166, k, SH1, f, f.title) end
	s.lines(1392, 150, {
		"The den is a third bedroom or a",
		"home office: the player decides.",
		"",
		"The bath and laundry are by the",
		"back door, for the garden.",
		"",
		"Homes on the other side of their",
		"drive use the plan mirrored",
		"(picture 30).",
	}, 12, 18)

	-- the flats, the studio
	panel(s, 24, 418, 1592, 500, "The flats · two a floor round the stair and lift core · 10 flats · and the studio for comparison")
	floorPlan(s, 60, 520, 8.2, AP1, AP1.floors[1], AP1.floors[1].title)
	floorPlan(s, 440, 520, 8.2, AP2, AP2.floors[1], AP2.floors[1].title)
	floorPlan(s, 860, 486, 8.2, STUDIO, STUDIO.floors[1], STUDIO.floors[1].title)
	s.lines(1110, 470, {
		"Grey, beside each flat: the core it opens onto.",
		"Light blue, in front: the balcony (upper flats).",
		"Flats A1 and B1 are on the ground floor, step-free",
		"from the entrance, with a terrace instead of a balcony.",
		"",
		"How big each home is, outside walls:",
		"• the studio: 26 × 33, one room (about 860)",
		"• a flat: 1,370 (AP-1) or 1,510 (AP-2), one floor",
		"• a small home: 1,540 over two floors, its own garden",
		"• a townhome: 1,710 over three floors",
		"",
		"Each type is a clear step from the studio. The flat is",
		"the first step; the small home's own garden and drive",
		"are what make it the top of Westbridge.",
	}, 12, 18)

	-- the standard
	panel(s, 24, 934, 1592, 330, "The swappable-interior standard (what every home is built with, so a Design Collection can replace a whole interior)")
	s.lines(44, 984, {
		"1. Named rooms: Living, Kitchen, Dining, Hall, Bedroom 1–3, Bathroom, En-suite, WC, Study, Den. Each room is its own model inside the home.",
		"2. Named furniture spots in every room, in the studio's shape (Config/Lifestyle HOMES: id, name, x, z, w, d, which way it faces). Cash furniture and Design Collections use the same spots.",
		"3. Separate surfaces in every room: each wall face, the floor and the ceiling are their own parts, so paint, wallpaper and flooring change as a set and can change back.",
		"4. Separate sets: kitchen units and counters, bathroom fixtures, light fittings, window treatments, picture hooks. A collection replaces a set, never the building.",
		"5. One plan per type: the 16 townhomes share TH-1, the 9 small homes SH-1 (mirrored where needed; a kit mirrors with the home), each block's flats AP-1 or AP-2.",
		"6. The shell is fixed: outside walls, windows, doors, stairs and the core never change, so the fronts in picture 31 stay as approved whatever is inside.",
		"",
		"The first build is the shells only (doors closed, blinds down). The rooms, spots and surfaces follow with the interiors, built by Interior Design",
		"or by Residential Development if you give it the standard (your decision). The furniture sizes here are the studio's; a bed spot is 8.7 × 12.7.",
	}, 12, 20)

	s.write("docs/world/westbridge/32-residential-floor-plans.svg")
end
