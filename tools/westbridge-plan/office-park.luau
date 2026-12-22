--!nocheck
-- (World Development, 2026-12-22) Site 23, the Business District's offices: the home of Julie's
-- office cleaning gig (sweep, parking-lot trash, windows, pressure-wash the lot, leaves; about Level
-- 16, one task added per level from Level 11). Julie approved World's proposal (2026-12-22): site 23;
-- three two-storey offices about 45 x 35 and 26 high in place of the greybox's one block 60 high; a
-- shared lot of about 50 spaces entered from Market Street and the Loop. Her words: "yes draw them
-- but as we level up i want to be able to wash all the windows 2 stories to sky scrapers. we try to
-- make it happen". So the upper storey's windows are drawn washable too, with room along every face
-- for a ladder or a lift.
-- Planning only: nothing in the game reads this, and nothing is built.
--   lune run tools/westbridge-plan/office-park
-- Writes docs/world/westbridge/36-office-park-plan.svg and 37-office-park-concept.svg. Coordinates
-- are studs, as in the greybox (tools/westbridge-greybox/Build.luau): north is -Z, drawn up.

local fs = require("@lune/fs")

local C = {
	ink = "#1d1d1d", grey = "#555", light = "#8a8d92",
	asphalt = "#6f6f73", walk = "#c9ccd1", pavers = "#d8cdb4", lawn = "#6f9a4c", ground = "#86a85f",
	tree = "#4f8a3c", treeEdge = "#2f5226", trunk = "#6b5440", mulch = "#7a6248", hedge = "#4f7d3c",
	stone = "#ddd5c4", stoneDark = "#b9b09e", frame = "#3a3d42", glass = "#8fb3cc", glassDark = "#5f8aa8",
	spandrel = "#cfc6b3", roof = "#8d8f93", canopy = "#2e3135", paint = "#f4f4ee", yellow = "#d6b03e",
	blue = "#2f6fb5", sky = "#eef3f6", car = { "#b8bcc2", "#3d4a5c", "#8a2f2f", "#e6e6e2", "#2f3a33", "#5a5f66" },
	lift = "#e0a020", reach = "#E07B00", person = "#2f5f8f", skin = "#c58c6c",
}

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function f1(n) return string.format("%.1f", n) end

----------------------------------------------------------------------------------------------------
-- The layout (studs)
----------------------------------------------------------------------------------------------------
-- Streets (the greybox's and what's built): Commerce Way's north sidewalk and Market Street's south
-- sidewalk, the Loop (east)'s asphalt (CommercePark.luau's LOOP_E, x 572 to 594)
local COMMERCE = { walk = { -786, -781 }, road = { -781, -759 } }
local MARKET = { road = { -1051, -1029 }, walk = { -1029, -1024 } }
local LOOP = { 572, 594 }
local LOOP_WALK = { 566, 572 } -- new: a 6-wide sidewalk on the Loop's west side, as ask A's strip

-- The three offices: 45 x 35, two storeys of 13, 26 high to the coping
local OFFICES = {
	{ name = "A", x0 = 410, x1 = 455, accent = "#3f6f8f" },
	{ name = "B", x0 = 465, x1 = 510, accent = "#8f6a3f" },
	{ name = "C", x0 = 520, x1 = 565, accent = "#4f7f5a" },
}
local ZFRONT, ZBACK = -800, -835 -- the Commerce Way face (south) and the lot face (north)
local H = { floor2 = 13, coping = 26, glass1 = { 1, 10 }, glass2 = { 15, 23 } }
local BAY = 5 -- piers every 5: 9 bays on the long faces, 7 on the short
local ENTRY = { 487.5 - 2, 487.5 + 2 } -- each office's entrance bay, from its centre (lx)

-- Walks round every face (also the standing for a ladder or a lift, at least 6 wide)
local FRONT_WALK = { -800, -794 } -- z
local LAWN = { -794, -786 } -- the front lawn to Commerce Way's sidewalk
local BACK_WALK = { -843, -835 } -- z, the entrances' side
local WEST_WALK = { 404, 410 } -- x
local GAPS = { { 455, 465 }, { 510, 520 } } -- walks between the offices

-- The lot: rows of 9 x 15 stalls either side of 13-wide aisles, an island with trees between the
-- two halves, a drive at each end; a marked walkway across it to office B's entrance
local LOT = { x0 = 410, x1 = 566, z0 = -937, z1 = -843 }
local DRIVE_W, DRIVE_E = { 410, 423 }, { 553, 566 }
local ROWS = { { -858, -843 }, { -886, -871 }, { -909, -894 }, { -937, -922 } } -- A, B, C, D (z)
local AISLES = { { -871, -858 }, { -922, -909 } }
local ISLAND = { -894, -886 }
local STALL0, STALLW, STALLS = 423, 9, 13 -- 13 a row from x 423; the 8th is the walkway
local WALKWAY = 8
local ROW_END = { 540, 553 } -- each row's planted end island
local ACCESSIBLE = { 7, 9 } -- in row A, either side of the walkway
-- The green between the lot and Market Street (room for a fourth office later), its walk, the trees
local GREEN = { x0 = 404, x1 = 566, z0 = -1024, z1 = -937 }
local TREES = {
	front = { { 418, -790 }, { 460, -790 }, { 515, -790 }, { 558, -790 } },
	island = { { 436, -890 }, { 458, -890 }, { 478, -890 }, { 503, -890 }, { 525, -890 } },
	rowEnds = { { 546.5, -850.5 }, { 546.5, -878.5 }, { 546.5, -901.5 }, { 546.5, -929.5 } },
	green = { { 440, -982 }, { 470, -1004 }, { 520, -990 }, { 550, -1008 } },
}
local LAMPS = { { 427, -890 }, { 447, -890 }, { 514, -890 }, { 549, -890 }, { 460, -841 }, { 515, -841 } }
-- the elevation looks south from the lot, so east is on the left
local function MX(x) return 400 + 572 - x end

local function stallX(i) return STALL0 + (i - 1) * STALLW end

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
		for i, str in list do
			local bold = string.sub(str, 1, 1) == "#"
			s.text(x, y + (i - 1) * (gap or 16), bold and string.sub(str, 2) or str, size, bold and ('font-weight="700" fill="' .. C.ink .. '"') or extra)
		end
	end
	function s.write(path)
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#ffffff"/>', w, h, w, h, w, h)
		local t = string.format('<text x="24" y="34" font-size="22" font-weight="800" fill="%s">%s</text><text x="24" y="56" font-size="13" fill="%s">%s</text>', C.ink, esc(title), C.grey, esc(sub))
		fs.writeFile(path, head .. t .. table.concat(s.out, "\n") .. "</svg>")
		print(path)
	end
	return s
end

-- a view: world (a, b) to the page; flipB draws b upward (elevations and sections)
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
	function v.poly(pts, fill, extra)
		local t = {}
		for _, p in pts do table.insert(t, f1(v.px(p[1])) .. "," .. f1(v.py(p[2]))) end
		s.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function v.label(a, b, str, size, extra)
		local look = extra or ('fill="' .. C.ink .. '"')
		local halo = if string.find(look, "stroke=", 1, true) then 'stroke-width="3" paint-order="stroke"' else 'stroke="#ffffff" stroke-width="3" paint-order="stroke"'
		s.add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" %s %s>%s</text>', f1(v.px(a)), f1(v.py(b)), tostring(size or 11), halo, look, esc(str)))
	end
	function v.dim(a0_, b0_, a1, b1, str, size, off)
		v.line({ { a0_, b0_ }, { a1, b1 } }, C.grey, 1.2)
		for _, p in { { a0_, b0_ }, { a1, b1 } } do v.circle(p[1], p[2], 0.35 * 3.5 / k, C.grey) end
		v.label((a0_ + a1) / 2 + (off and off[1] or 0), (b0_ + b1) / 2 + (off and off[2] or 0), str, size or 10, 'fill="' .. C.grey .. '" font-weight="700"')
	end
	return v
end

local function panel(s, x, y, w, h, title)
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="#ffffff" stroke="#c9ccd1" stroke-width="1.5" rx="6"/>', x, y, w, h))
	if title then s.text(x + 14, y + 24, title, 15, 'font-weight="700" fill="' .. C.ink .. '"') end
end

local function tree(v, x, z, r)
	v.circle(x, z, r, C.tree, 'fill-opacity="0.8" stroke="' .. C.treeEdge .. '" stroke-width="1"')
	v.circle(x, z, 0.6, C.trunk)
end

-- A car seen from above, 6.5 x 13, nosing toward `dir` (+1: +z, -1: -z)
local function carTop(v, x, z, dir, col)
	v.rect(x - 3.2, z - 6.5, x + 3.2, z + 6.5, col, 'rx="1.6" stroke="#222" stroke-width="0.6"')
	local wz = z + dir * 2.8
	v.rect(x - 2.6, wz - 1.4, x + 2.6, wz + 1.4, "#2b3440", 'rx="0.6"')
end

----------------------------------------------------------------------------------------------------
-- Sheet 36: the plan and the section
----------------------------------------------------------------------------------------------------
local function plan(s, ox, oy, k)
	local x0, z0, x1, z1 = 392, -1052, 600, -754
	local v = view(s, ox, oy, x0, z0, k, false)
	v.rect(x0, z0, x1, z1, C.ground)
	-- streets
	v.rect(x0, MARKET.road[1], x1, MARKET.road[2], C.asphalt)
	v.label(470, (z0 + MARKET.road[2]) / 2, "Market Street", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.rect(x0, MARKET.walk[1], LOOP[1], MARKET.walk[2], C.walk)
	v.rect(x0, COMMERCE.road[1], x1, z1, C.asphalt)
	v.label(470, (COMMERCE.road[1] + z1) / 2, "Commerce Way", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.rect(x0, COMMERCE.walk[1], LOOP[1], COMMERCE.walk[2], C.walk)
	v.rect(x0, -759, x1, z1, C.walk)
	v.rect(LOOP[1], MARKET.road[2], LOOP[2], COMMERCE.road[1], C.asphalt)
	v.label((LOOP[1] + LOOP[2]) / 2, -960, "Westbridge Loop", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((LOOP[1] + LOOP[2]) / 2)) .. " " .. f1(v.py(-960)) .. ')"')
	v.rect(LOOP_WALK[1], MARKET.walk[2], LOOP_WALK[2], COMMERCE.walk[1], C.walk, 'stroke="' .. C.reach .. '" stroke-width="1.2" stroke-dasharray="5 3"')
	v.label(398, -905, "site 22 (small business premises)", 9, 'fill="' .. C.grey .. '" transform="rotate(-90 ' .. f1(v.px(398)) .. " " .. f1(v.py(-905)) .. ')"')

	-- the green, its walk and trees
	v.rect(GREEN.x0, GREEN.z0, GREEN.x1, GREEN.z1, C.lawn)
	v.rect(486, GREEN.z0, 495, GREEN.z1, C.pavers)
	-- the front lawn, the walks round the offices (the ladder and lift standing, hatched)
	v.rect(WEST_WALK[1], LAWN[1], GREEN.x1, LAWN[2], C.lawn)
	for _, o in OFFICES do v.rect((o.x0 + o.x1) / 2 - 2, LAWN[1], (o.x0 + o.x1) / 2 + 2, LAWN[2], C.pavers) end
	s.add('<defs><pattern id="standing" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="6" fill="' .. C.pavers .. '"/><line x1="0" y1="0" x2="0" y2="6" stroke="' .. C.reach .. '" stroke-width="1.2" stroke-opacity="0.55"/></pattern></defs>')
	local hatch = "url(#standing)"
	v.rect(WEST_WALK[1], FRONT_WALK[1], GREEN.x1, FRONT_WALK[2], hatch)
	v.rect(WEST_WALK[1], BACK_WALK[1], GREEN.x1, BACK_WALK[2], hatch)
	v.rect(WEST_WALK[1], BACK_WALK[1], WEST_WALK[2], FRONT_WALK[2], hatch)
	for _, g in GAPS do v.rect(g[1], BACK_WALK[1], g[2], FRONT_WALK[2], hatch) end
	v.rect(565, BACK_WALK[1], 566, FRONT_WALK[2], hatch)

	-- the lot
	v.rect(LOT.x0, LOT.z0, LOT.x1, LOT.z1, C.asphalt)
	v.rect(DRIVE_W[1], GREEN.z0, DRIVE_W[2], LOT.z0, C.asphalt) -- the way in from Market Street
	v.rect(LOT.x1, AISLES[2][1], LOOP[1], AISLES[2][2], C.asphalt) -- the way in from the Loop
	v.rect(DRIVE_W[1], MARKET.walk[1], DRIVE_W[2], MARKET.walk[2], C.walk, 'stroke="' .. C.paint .. '" stroke-width="1" stroke-dasharray="3 2"')
	v.rect(LOOP_WALK[1], AISLES[2][1], LOOP_WALK[2], AISLES[2][2], C.walk, 'stroke="' .. C.paint .. '" stroke-width="1" stroke-dasharray="3 2"')
	v.rect(STALL0, ISLAND[1], ROW_END[2], ISLAND[2], C.lawn, 'stroke="#ffffff" stroke-width="1"')
	local cars = 0
	for r, row in ROWS do
		v.rect(ROW_END[1], row[1], ROW_END[2], row[2], C.lawn, 'stroke="#ffffff" stroke-width="1"')
		local nose = if r % 2 == 1 then 1 else -1 -- rows A and C nose south, B and D north
		for i = 1, STALLS do
			local xa = stallX(i)
			if i == WALKWAY then
				-- the marked walkway across the row
				for zz = row[1] + 1, row[2] - 2, 3 do v.rect(xa + 1, zz, xa + STALLW - 1, zz + 1.4, C.paint) end
			else
				v.line({ { xa, row[1] }, { xa, row[2] } }, C.paint, 1)
				v.line({ { xa + STALLW, row[1] }, { xa + STALLW, row[2] } }, C.paint, 1)
				if r == 1 and (i == ACCESSIBLE[1] or i == ACCESSIBLE[2]) then
					v.rect(xa + 0.3, row[1] + 0.3, xa + STALLW - 0.3, row[2] - 0.3, C.blue)
					v.label(xa + STALLW / 2, (row[1] + row[2]) / 2, "♿", 11, 'fill="#ffffff" stroke="' .. C.blue .. '"')
				elseif (i * 3 + r * 5) % 4 ~= 0 then
					carTop(v, xa + STALLW / 2, (row[1] + row[2]) / 2, nose, C.car[(i + r) % #C.car + 1])
					cars += 1
				end
			end
		end
	end
	for _, a in AISLES do
		local xa = stallX(WALKWAY)
		for xx = xa + 1, xa + STALLW - 2, 2.2 do v.rect(xx, a[1] + 0.5, xx + 1.1, a[2] - 0.5, C.paint) end
	end
	local xa = stallX(WALKWAY)
	v.rect(xa, ISLAND[1], xa + STALLW, ISLAND[2], C.pavers)
	-- the arrows on the ways in
	v.label((DRIVE_W[1] + DRIVE_W[2]) / 2, -980, "IN / OUT", 9, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((DRIVE_W[1] + DRIVE_W[2]) / 2)) .. " " .. f1(v.py(-980)) .. ')"')

	-- the offices
	for _, o in OFFICES do
		v.rect(o.x0, ZBACK, o.x1, ZFRONT, C.roof, 'stroke="' .. C.frame .. '" stroke-width="1.5"')
		v.rect(o.x0 + 0.6, ZBACK + 0.6, o.x1 - 0.6, ZFRONT - 0.6, "#a3a5a9")
		-- glass all round (the ground storey and the upper storey line up)
		for _, e in { { o.x0, ZBACK, o.x1, ZBACK + 0.6 }, { o.x0, ZFRONT - 0.6, o.x1, ZFRONT }, { o.x0, ZBACK, o.x0 + 0.6, ZFRONT }, { o.x1 - 0.6, ZBACK, o.x1, ZFRONT } } do
			v.rect(e[1], e[2], e[3], e[4], C.glassDark)
		end
		local cx = (o.x0 + o.x1) / 2
		v.rect(cx - 4, ZBACK - 4, cx + 4, ZBACK, C.canopy) -- the entrance canopy on the lot side
		v.rect(cx - 2, ZFRONT, cx + 2, ZFRONT + 1.5, C.canopy) -- the Commerce Way door
		v.label(cx, (ZBACK + ZFRONT) / 2 - 4, "Office " .. o.name, 13, 'fill="#ffffff" stroke="#333" font-weight="700"')
		v.label(cx, (ZBACK + ZFRONT) / 2 + 3, "45 × 35 · 2 storeys · 26 high", 9, 'fill="#ffffff" stroke="#333"')
		v.rect(o.x0 + 2, ZBACK + 2, o.x0 + 6, ZBACK + 6, "#6f7277") -- the roof hatch and its ladder
	end

	-- trees and lamps
	for _, group in { TREES.front, TREES.island, TREES.rowEnds, TREES.green } do
		for _, t in group do tree(v, t[1], t[2], group == TREES.front and 3.6 or 5) end
	end
	for _, l in LAMPS do v.circle(l[1], l[2], 0.9, "#ffd27a", 'stroke="#2b2b2b" stroke-width="1.2"') end

	-- labels and dimensions
	v.label(470, -1012, "the green (room for a fourth office later)", 10, 'fill="#ffffff" stroke="#3d5f2c"')
	v.dim(LOT.x0, LOT.z0 - 4, LOT.x1, LOT.z0 - 4, "the lot: 48 spaces (2 accessible)", 10, { 0, -2.2 })
	v.label((LOOP_WALK[1] + LOOP_WALK[2]) / 2, -1000, "new sidewalk", 8, 'fill="' .. C.reach .. '" font-weight="700" transform="rotate(-90 ' .. f1(v.px((LOOP_WALK[1] + LOOP_WALK[2]) / 2)) .. " " .. f1(v.py(-1000)) .. ')"')
	v.label(487.5, (LAWN[1] + LAWN[2]) / 2, "front lawn: 4 trees", 8, 'fill="#ffffff" stroke="#3d5f2c"')
	-- north arrow, scale bar
	s.add(string.format('<g transform="translate(%s,%s)"><circle r="22" cy="2" fill="#ffffff" fill-opacity="0.85"/><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g>', f1(v.px(x1) - 22), f1(v.py(z0) + 46)))
	s.add(string.format('<g transform="translate(%s,%s)"><rect x="-6" y="-18" width="%s" height="30" fill="#ffffff" fill-opacity="0.85" rx="4"/><rect width="%s" height="6" fill="#fff" stroke="#222"/><rect width="%s" height="6" fill="#222"/><text x="%s" y="-4" font-size="11" text-anchor="end">20 studs</text></g>', f1(v.px(x0) + 12), f1(v.py(z1) - 16), f1(20 * k + 12), f1(20 * k), f1(10 * k), f1(20 * k)))
	return cars
end

-- A person (5 tall) standing at (a, 0) in an elevation or section, an arm up to `reach`
local function person(v, a, y0, reach, dir)
	dir = dir or 1
	v.rect(a - 0.55, y0, a + 0.55, y0 + 3.9, C.person)
	v.circle(a, y0 + 4.5, 0.55, C.skin)
	if reach then
		v.line({ { a + dir * 0.3, y0 + 3.6 }, { a + dir * 0.9, reach } }, C.skin, 2)
		v.rect(a + dir * 0.5, reach - 0.15, a + dir * 1.6, reach + 0.25, C.frame)
	end
end

-- A scissor lift on the walk at a, its platform at `deck`
local function lift(v, a, deck)
	v.rect(a - 2.5, 0.3, a + 2.5, 1.6, C.lift, 'stroke="#7a5a10" stroke-width="0.8"')
	local n = math.max(2, math.floor(deck / 3))
	local h = (deck - 1.6) / n
	for i = 0, n - 1 do
		local y = 1.6 + i * h
		v.line({ { a - 2.1, y }, { a + 2.1, y + h } }, "#7a5a10", 1.4)
		v.line({ { a + 2.1, y }, { a - 2.1, y + h } }, "#7a5a10", 1.4)
	end
	v.rect(a - 2.6, deck, a + 2.6, deck + 0.4, C.lift)
	v.line({ { a - 2.6, deck + 0.4 }, { a - 2.6, deck + 3.6 }, { a + 2.6, deck + 3.6 }, { a + 2.6, deck + 0.4 } }, C.lift, 1.4)
end

-- The section through office B, looking west: Commerce Way's sidewalk to row A
local function section(s, ox, oy, k)
	local z0, z1 = -872, -782 -- drawn with z running left (north) to right (south)
	local v = view(s, ox, oy, z0, 0, k, true)
	v.rect(z0, 0, z1, 32, C.sky)
	v.rect(z0, -1, z1, 0, "#8a7356")
	v.rect(COMMERCE.walk[1], 0, z1, 0.8, C.walk)
	v.rect(LAWN[1], 0, LAWN[2], 0.3, C.lawn)
	v.rect(FRONT_WALK[1], 0, FRONT_WALK[2], 0.32, C.pavers)
	v.rect(BACK_WALK[1], 0, BACK_WALK[2], 0.32, C.pavers)
	v.rect(ROWS[1][1] - 13, 0, ROWS[1][2], 0.2, C.asphalt)
	-- the office: slabs, piers seen in section as the end wall, the glass each storey
	v.rect(ZBACK, 0, ZFRONT, H.coping, C.stone, 'stroke="' .. C.frame .. '" stroke-width="1"')
	v.rect(ZBACK + 0.6, 0.6, ZFRONT - 0.6, H.floor2 - 0.6, "#f2efe8")
	v.rect(ZBACK + 0.6, H.floor2 + 0.4, ZFRONT - 0.6, H.coping - 3.4, "#f2efe8")
	for _, z in { ZBACK, ZFRONT - 0.6 } do
		v.rect(z, H.glass1[1], z + 0.6, H.glass1[2], C.glass)
		v.rect(z, H.glass2[1], z + 0.6, H.glass2[2], C.glass)
	end
	v.rect(ZBACK - 0.3, H.coping - 0.4, ZFRONT + 0.3, H.coping, C.stoneDark)
	-- reach: a player washing the ground glass from the front walk; a lift on the back walk at the
	-- upper glass (the cut is a bay away from the entrances, so no canopy is in the way)
	person(v, ZFRONT + 1.6, 0.32, 9.6, -1)
	lift(v, ZBACK - 3, 13.4)
	person(v, ZBACK - 1.7, 13.8, 21.5, 1)
	-- dimensions, on the lot side
	local function hdim(y0, y1, str)
		local z = -868
		v.line({ { z, y0 }, { z, y1 } }, C.reach, 1.4)
		for _, y in { y0, y1 } do v.line({ { z - 0.6, y }, { BACK_WALK[1] - 0.5, y } }, C.reach, 0.8, 'stroke-dasharray="3 3" stroke-opacity="0.7"') end
		s.text(v.px(z) + 6, v.py((y0 + y1) / 2) + 4, str, 10, 'fill="' .. C.reach .. '" font-weight="700"')
	end
	hdim(H.glass1[1], H.glass1[2], "ground glass 1–10: from the walk")
	hdim(H.glass2[1], H.glass2[2], "upper glass 15–23: ladder or lift")
	v.dim(ZBACK, 28.5, ZFRONT, 28.5, "35 deep · 26 high to the coping", 9, { 0, 1.2 })
	v.label((BACK_WALK[1] + BACK_WALK[2]) / 2, -2.6, "back walk 8", 9, 'fill="' .. C.grey .. '"')
	v.label((FRONT_WALK[1] + FRONT_WALK[2]) / 2, -2.6, "front walk 6", 9, 'fill="' .. C.grey .. '"')
	v.label((LAWN[1] + LAWN[2]) / 2, -2.6, "lawn", 9, 'fill="' .. C.grey .. '"')
	v.label((ROWS[1][1] + ROWS[1][2]) / 2 - 5, -2.6, "the lot", 9, 'fill="' .. C.grey .. '"')
	v.label(-855, 30.4, "north (the lot)", 9, 'fill="' .. C.grey .. '"')
	v.label(-790, 30.4, "south (Commerce Way)", 9, 'fill="' .. C.grey .. '"')
end

local s = sheet(1640, 1200, "36 · The offices on site 23: the plan (for your approval)",
	"Julie approved site 23 for the office cleaning gig: three two-storey offices round one shared lot. Every window is washable as players level up. World Development's drawing; nothing is built.")
panel(s, 24, 72, 790, 1112, "The plan")
local cars = plan(s, 40, 108, 3.55)
panel(s, 830, 72, 786, 430, "Section through office B a bay from its entrances, looking east")
section(s, 846, 446, 8.4)
panel(s, 830, 518, 786, 666, "What each office has")
s.lines(846, 562, {
	"#A floor to sweep",
	"• The ground floor: lobby, open-plan office, corridor, break room; hard floors. Interior Design furnishes it,",
	"  and the glass shows it; the upper floor shows through its glass too (furnished, or blinds).",
	"#Windows: every one washable as players level up",
	"• 32 window bays a storey (9 on each long face, 7 on each end) between stone piers 5 apart, two panes each;",
	"  the two entrance bays are doors. About 62 windows a building, all regular.",
	"• Ground storey, glass 1 to 10 high: reached from the walk (the early rungs).",
	"• Upper storey, glass 15 to 23 high: reached later by a ladder or a lift standing on the walks.",
	"• Every face has a paved walk at least 6 wide for that (hatched on the plan): front 6, back 8, the walks",
	"  between the offices 10, the west walk 6, the Loop's new sidewalk on the east.",
	"• A roof hatch with a fixed ladder inside, for later work from the roof.",
	"#The parking lot: litter and the pressure wash",
	string.format("• 48 spaces, 2 accessible beside the marked walkway to office B (drawn with %d cars).", cars),
	"• In from Market Street (through the green) and from the Loop; the sidewalks stay level across both.",
	"• Islands and kerbs where litter collects; open asphalt and the entrance walks for the stains.",
	"• 6 lot lamps, no shadows.",
	"#Trees for leaves",
	"• 17 library trees (maples and oaks, scaled to their spots): 5 on the lot's island, 4 at the rows' ends,",
	"  4 on the front lawn along Commerce Way, 4 on the green. Leaves fall on the lot, the walks and the lawns.",
	"#Also",
	"• The green between the lot and Market Street keeps room for a fourth office later.",
	"• A 6-wide sidewalk on the Loop's west side, like ask A's strip on the other side of town.",
	"• Gameplay places the task spots (sweep areas, panes, litter, stains, leaf areas); T&L the equipment.",
}, 12, 20, 'fill="' .. C.ink .. '"')
s.write("docs/world/westbridge/36-office-park-plan.svg")

----------------------------------------------------------------------------------------------------
-- Sheet 37: the concept (the lot side, and one bay close up)
----------------------------------------------------------------------------------------------------
-- An office's lot-side face (north), drawn as an elevation from x0 to x1 (looking south, so east is
-- on the left): piers every 5, the glass, the spandrel band, the coping, the canopy
local function facade(v, o)
	local X = MX
	v.rect(X(o.x0), 0, X(o.x1), H.coping, C.stone, 'stroke="' .. C.frame .. '" stroke-width="1"')
	local bays = math.floor((o.x1 - o.x0) / BAY)
	for b = 0, bays - 1 do
		local a0, a1 = o.x0 + b * BAY + 0.5, o.x0 + (b + 1) * BAY - 0.5
		for _, g in { H.glass1, H.glass2 } do
			v.rect(X(a1), g[1], X(a0), g[2], C.glass, 'stroke="' .. C.frame .. '" stroke-width="1.2"')
			v.line({ { X((a0 + a1) / 2), g[1] }, { X((a0 + a1) / 2), g[2] } }, C.frame, 0.8)
			v.poly({ { X(a1) + 0.6, g[2] - 0.6 }, { X(a1) + 2.2, g[2] - 0.6 }, { X(a1) + 0.6, g[1] + 3 } }, "#ffffff", 'fill-opacity="0.35"')
		end
	end
	v.rect(X(o.x0), 10.2, X(o.x1), 14.8, C.spandrel)
	v.rect(X(o.x0) + 0.3, H.coping - 0.6, X(o.x1) - 0.3, H.coping, C.stoneDark)
	local cx = (o.x0 + o.x1) / 2
	v.rect(X(cx + 4), 10.4, X(cx - 4), 11.2, C.canopy)
	v.rect(X(cx + 4.2), 11.2, X(cx - 4.2), 12.4, o.accent)
	v.label(X(cx), 11.8, "OFFICE " .. o.name, 9, 'fill="#ffffff" font-weight="700" stroke="' .. o.accent .. '"')
	v.rect(X(cx + 1.8), 0.3, X(cx - 1.8), 8.6, C.glassDark, 'stroke="' .. C.frame .. '" stroke-width="1.4"')
	-- the accent pier at the entrance
	v.rect(X(cx + 2.6), 0, X(cx + 2.0), H.coping - 0.6, o.accent)
end

local function carSide(v, a, col)
	v.rect(a - 6.5, 0.9, a + 6.5, 3.6, col, 'rx="1.2" stroke="#222" stroke-width="0.6"')
	v.poly({ { a - 3.8, 3.6 }, { a - 2.4, 5.6 }, { a + 2.8, 5.6 }, { a + 4.4, 3.6 } }, col, 'stroke="#222" stroke-width="0.6"')
	v.poly({ { a - 3.2, 3.7 }, { a - 2.1, 5.3 }, { a + 2.5, 5.3 }, { a + 3.8, 3.7 } }, "#3a4656")
	for _, w in { a - 4.2, a + 4.2 } do v.circle(w, 1.0, 1.0, "#222") end
end

local function elevationTree(v, a, h, w)
	v.rect(a - 0.4, 0, a + 0.4, h * 0.42, C.trunk)
	v.ellipse(a, h * 0.66, w / 2, h * 0.34, C.tree, 'fill-opacity="0.88" stroke="' .. C.treeEdge .. '" stroke-width="1"')
end

local function concept(s, ox, oy, k)
	-- looking south from the lot at the three lot-side faces: east (office C) on the left
	local a0, a1 = 400, 572
	local v = view(s, ox, oy, a0, 0, k, true)
	local X = MX
	v.rect(a0, 0, a1, 36, C.sky)
	v.rect(a0, -1.2, a1, 0, "#6f6f73")
	v.rect(a0, 0, a1, 0.32, C.pavers)
	-- the front lawn's trees, seen through the gaps between the offices
	for _, x in { 460, 515 } do elevationTree(v, X(x), 21, 9) end
	for _, o in OFFICES do facade(v, o) end
	-- a few of row A's cars in front (none in the accessible stalls by office B)
	for i, x in { 445.5, 463.5, 517.5, 535.5 } do carSide(v, X(x), C.car[i % #C.car + 1]) end
	-- the gig, early and late: a player washing ground glass at office B; a lift at office A's upper
	-- glass; a ladder at office C's
	person(v, X(478), 0.32, 9.4)
	lift(v, X(425), 13.4)
	person(v, X(424.5), 13.8, 21.6)
	local lx = X(550)
	for _, r in { lx - 0.6, lx + 0.6 } do v.line({ { r, 0.32 }, { r, 23.5 } }, "#9a9a9a", 2) end
	for y = 1.5, 23, 1.5 do v.line({ { lx - 0.6, y }, { lx + 0.6, y } }, "#9a9a9a", 1.2) end
	v.label(X(425), 30.6, "later: the upper storey from a lift", 11, 'fill="' .. C.reach .. '" font-weight="700"')
	v.label(X(550), 30.6, "or a ladder", 11, 'fill="' .. C.reach .. '" font-weight="700"')
	v.label(X(478), -2.6, "early rungs: the ground storey from the walk", 11, 'fill="' .. C.reach .. '" font-weight="700"')
	for _, o in OFFICES do v.label(X((o.x0 + o.x1) / 2), 34, "Office " .. o.name, 12, 'font-weight="700" fill="' .. C.ink .. '"') end
end

-- One bay close up, with its heights
-- From above the lot: an orthographic view from the north-east, 32 degrees down (east on the left,
-- the lot in front, Commerce Way at the back). Ground first, then every object far to near.
local PHI = math.rad(32)
local CP, SP, R2 = math.cos(PHI), math.sin(PHI), math.sqrt(0.5)
local function proj(x, y, z) return (-x - z) * R2, y * CP + (z - x) * R2 * SP end
local function depth(x, y, z) return (z - x) * R2 * CP - y * SP end

local function axon(s, ox, oy, w, h)
	local REGION = { x0 = 398, x1 = 596, z0 = -948, z1 = -768 }
	local sx0, sx1, sy0, sy1 = math.huge, -math.huge, math.huge, -math.huge
	for _, c in { { REGION.x0, REGION.z0 }, { REGION.x1, REGION.z0 }, { REGION.x1, REGION.z1 }, { REGION.x0, REGION.z1 } } do
		for _, y in { 0, 30 } do
			local a, b = proj(c[1], y, c[2])
			sx0, sx1, sy0, sy1 = math.min(sx0, a), math.max(sx1, a), math.min(sy0, b), math.max(sy1, b)
		end
	end
	local k = math.min(w / (sx1 - sx0), h / (sy1 - sy0))
	local cx, cy = ox + (w - (sx1 - sx0) * k) / 2, oy + (h - (sy1 - sy0) * k) / 2
	local function pt(x, y, z)
		local a, b = proj(x, y, z)
		return cx + (a - sx0) * k, cy + (sy1 - b) * k
	end
	local function poly(pts, fill, extra)
		local t = {}
		for _, p in pts do
			local a, b = pt(p[1], p[2], p[3])
			table.insert(t, f1(a) .. "," .. f1(b))
		end
		return string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or "")
	end
	local function line(p, q, stroke, wd, extra)
		local a, b = pt(p[1], p[2], p[3])
		local c, d = pt(q[1], q[2], q[3])
		return string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" stroke-linecap="round" %s/>', f1(a), f1(b), f1(c), f1(d), stroke, f1(wd), extra or "")
	end
	local function ground(x0, z0, x1, z1, fill, y, extra)
		y = y or 0
		return poly({ { x0, y, z0 }, { x1, y, z0 }, { x1, y, z1 }, { x0, y, z1 } }, fill, extra)
	end
	-- a box's three faces seen from the north-east: the north face, the east face, the top
	local function box(x0, y0, z0, x1, y1, z1, top, north, east, extra)
		return poly({ { x0, y0, z0 }, { x1, y0, z0 }, { x1, y1, z0 }, { x0, y1, z0 } }, north, extra)
			.. poly({ { x1, y0, z0 }, { x1, y0, z1 }, { x1, y1, z1 }, { x1, y1, z0 } }, east, extra)
			.. poly({ { x0, y1, z0 }, { x1, y1, z0 }, { x1, y1, z1 }, { x0, y1, z1 } }, top, extra)
	end

	s.add(string.format('<clipPath id="axclip"><rect x="%d" y="%d" width="%d" height="%d" rx="4"/></clipPath><g clip-path="url(#axclip)">', ox, oy, w, h))
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="%s"/>', ox, oy, w, h, "#dfe9ef"))

	-- the ground
	local G = {}
	local function g(str) table.insert(G, str) end
	g(ground(REGION.x0 - 40, REGION.z0 - 40, REGION.x1 + 40, REGION.z1 + 40, C.ground))
	g(ground(REGION.x0 - 40, COMMERCE.road[1], LOOP[2], REGION.z1 + 40, C.asphalt))
	g(ground(REGION.x0 - 40, COMMERCE.walk[1], LOOP[1], COMMERCE.walk[2], C.walk, 0.8))
	g(ground(LOOP[1], REGION.z0 - 40, LOOP[2], COMMERCE.road[1], C.asphalt))
	g(ground(LOOP[2], REGION.z0 - 40, LOOP[2] + 5, COMMERCE.walk[2], C.walk, 0.8))
	for z = REGION.z0 - 40, COMMERCE.road[1] - 8, 14 do g(line({ 583, 0.02, z }, { 583, 0.02, z + 7 }, C.yellow, 0.35 * k)) end
	for x = REGION.x0 - 40, LOOP[1] - 8, 14 do g(line({ x, 0.02, -770 }, { x + 7, 0.02, -770 }, C.yellow, 0.35 * k)) end
	g(ground(LOOP_WALK[1], REGION.z0 - 40, LOOP_WALK[2], COMMERCE.walk[1], C.walk, 0.8))
	g(ground(GREEN.x0, REGION.z0 - 40, GREEN.x1, GREEN.z1, C.lawn, 0.3))
	g(ground(486, REGION.z0 - 40, 495, GREEN.z1, C.pavers, 0.32))
	g(ground(WEST_WALK[1], LAWN[1], GREEN.x1, LAWN[2], C.lawn, 0.3))
	for _, o in OFFICES do local m = (o.x0 + o.x1) / 2; g(ground(m - 2, LAWN[1], m + 2, LAWN[2], C.pavers, 0.32)) end
	g(ground(WEST_WALK[1], FRONT_WALK[1], GREEN.x1, FRONT_WALK[2], C.pavers, 0.32))
	g(ground(WEST_WALK[1], BACK_WALK[1], GREEN.x1, BACK_WALK[2], C.pavers, 0.32))
	g(ground(WEST_WALK[1], BACK_WALK[1], WEST_WALK[2], FRONT_WALK[2], C.pavers, 0.32))
	for _, gp in GAPS do g(ground(gp[1], BACK_WALK[1], gp[2], FRONT_WALK[2], C.pavers, 0.32)) end
	g(ground(LOT.x0, LOT.z0, LOT.x1, LOT.z1, C.asphalt, 0.2))
	g(ground(LOT.x1, AISLES[2][1], LOOP[1], AISLES[2][2], C.asphalt, 0.21))
	g(ground(DRIVE_W[1], REGION.z0 - 40, DRIVE_W[2], LOT.z0, C.asphalt, 0.21))
	g(ground(STALL0, ISLAND[1], ROW_END[2], ISLAND[2], C.lawn, 0.4, 'stroke="#d8d8d0" stroke-width="1"'))
	for r, row in ROWS do
		g(ground(ROW_END[1], row[1], ROW_END[2], row[2], C.lawn, 0.4, 'stroke="#d8d8d0" stroke-width="1"'))
		for i = 1, STALLS do
			local xa = stallX(i)
			if i == WALKWAY then
				for zz = row[1] + 1, row[2] - 2, 3 do g(ground(xa + 1, zz, xa + STALLW - 1, zz + 1.4, C.paint, 0.22)) end
			else
				g(line({ xa, 0.22, row[1] }, { xa, 0.22, row[2] }, C.paint, 0.25 * k))
				g(line({ xa + STALLW, 0.22, row[1] }, { xa + STALLW, 0.22, row[2] }, C.paint, 0.25 * k))
				if r == 1 and (i == ACCESSIBLE[1] or i == ACCESSIBLE[2]) then
					g(ground(xa + 0.3, row[1] + 0.3, xa + STALLW - 0.3, row[2] - 0.3, C.blue, 0.22))
				end
			end
		end
	end
	for _, a in AISLES do
		local xa = stallX(WALKWAY)
		for xx = xa + 1, xa + STALLW - 2, 2.2 do g(ground(xx, a[1] + 0.5, xx + 1.1, a[2] - 0.5, C.paint, 0.22)) end
	end
	g(ground(stallX(WALKWAY), ISLAND[1], stallX(WALKWAY) + STALLW, ISLAND[2], C.pavers, 0.42))
	s.add(table.concat(G, "\n"))

	-- the objects, far to near
	local items = {}
	local function item(d, str) table.insert(items, { d = d, s = str }) end
	local function office(o)
		local x0, x1, zb, zf = o.x0, o.x1, ZBACK, ZFRONT
		local t = {}
		local function add(str) table.insert(t, str) end
		add(box(x0, 0, zb, x1, H.coping, zf, C.roof, "#cfc7b6", "#e4dccb", 'stroke="' .. C.frame .. '" stroke-width="0.8"'))
		-- the coping and a roof hatch
		add(poly({ { x0, H.coping, zb }, { x1, H.coping, zb }, { x1, H.coping, zf }, { x0, H.coping, zf } }, "none", 'stroke="' .. C.stoneDark .. '" stroke-width="' .. f1(0.6 * k) .. '"'))
		add(box(x0 + 2, H.coping, zb + 2, x0 + 6, H.coping + 1.2, zb + 6, "#77797d", "#6a6c70", "#8a8c90"))
		add(box(x1 - 12, H.coping, zf - 12, x1 - 4, H.coping + 3, zf - 6, "#9a9ca0", "#86888c", "#a8aaae")) -- the plant on the roof
		-- the bands
		add(poly({ { x0, 10.2, zb }, { x1, 10.2, zb }, { x1, 14.8, zb }, { x0, 14.8, zb } }, "#c4bba8"))
		add(poly({ { x1, 10.2, zb }, { x1, 10.2, zf }, { x1, 14.8, zf }, { x1, 14.8, zb } }, "#d6cdb9"))
		-- the glass: the north face (9 bays) and the east face (7)
		local mid = (x0 + x1) / 2
		for b = 0, math.floor((x1 - x0) / BAY) - 1 do
			local a0, a1 = x0 + b * BAY + 0.5, x0 + (b + 1) * BAY - 0.5
			for gi, gl in { H.glass1, H.glass2 } do
				local door = gi == 1 and a0 < mid and a1 > mid
				add(poly({ { a0, gl[1], zb - 0.05 }, { a1, gl[1], zb - 0.05 }, { a1, gl[2], zb - 0.05 }, { a0, gl[2], zb - 0.05 } }, door and C.glassDark or C.glass, 'stroke="' .. C.frame .. '" stroke-width="0.8"'))
				add(line({ (a0 + a1) / 2, gl[1], zb - 0.06 }, { (a0 + a1) / 2, gl[2], zb - 0.06 }, C.frame, 0.6))
				if not door then add(poly({ { a0 + 0.5, gl[2] - 0.6, zb - 0.07 }, { a0 + 1.8, gl[2] - 0.6, zb - 0.07 }, { a0 + 0.5, gl[1] + 3, zb - 0.07 } }, "#ffffff", 'fill-opacity="0.3"')) end
			end
		end
		for b = 0, math.floor((zf - zb) / BAY) - 1 do
			local c0, c1 = zb + b * BAY + 0.5, zb + (b + 1) * BAY - 0.5
			for _, gl in { H.glass1, H.glass2 } do
				add(poly({ { x1 + 0.05, gl[1], c0 }, { x1 + 0.05, gl[1], c1 }, { x1 + 0.05, gl[2], c1 }, { x1 + 0.05, gl[2], c0 } }, "#a3c3d8", 'stroke="' .. C.frame .. '" stroke-width="0.8"'))
				add(line({ x1 + 0.06, gl[1], (c0 + c1) / 2 }, { x1 + 0.06, gl[2], (c0 + c1) / 2 }, C.frame, 0.6))
			end
		end
		-- the entrance: the accent pier, the canopy, the sign
		add(poly({ { mid - 3.1, 0, zb - 0.1 }, { mid - 2.5, 0, zb - 0.1 }, { mid - 2.5, H.coping - 0.6, zb - 0.1 }, { mid - 3.1, H.coping - 0.6, zb - 0.1 } }, o.accent))
		add(box(mid - 4, 10.4, zb - 4, mid + 4, 11, zb, "#3e4247", C.canopy, "#45494e"))
		add(poly({ { mid - 4.2, 11.1, zb - 0.15 }, { mid + 4.2, 11.1, zb - 0.15 }, { mid + 4.2, 12.4, zb - 0.15 }, { mid - 4.2, 12.4, zb - 0.15 } }, o.accent))
		local lx, ly = pt(mid, 11.75, zb - 0.2)
		add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="#ffffff" font-weight="700">OFFICE %s</text>', f1(lx), f1(ly), f1(0.95 * k), o.name))
		item(depth(mid, 13, (zb + zf) / 2), table.concat(t, "\n"))
	end
	for _, o in OFFICES do office(o) end
	-- trees: a trunk and a two-tone crown (maples and oaks from the library)
	local function treeAt(x, z, r, hgt, tone)
		local t = { line({ x, 0, z }, { x, hgt * 0.5, z }, C.trunk, 0.7 * k) }
		local a, b = pt(x, hgt * 0.68, z)
		table.insert(t, string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="1"/>', f1(a), f1(b), f1(r * k), tone, C.treeEdge))
		table.insert(t, string.format('<circle cx="%s" cy="%s" r="%s" fill="#ffffff" fill-opacity="0.12"/>', f1(a - r * k * 0.3), f1(b - r * k * 0.3), f1(r * k * 0.55)))
		item(depth(x, 0, z) - 0.01, table.concat(t))
	end
	local tones = { "#5b8f3e", "#4f8436", "#6a9a45", "#55893a" }
	local n = 0
	for _, group in { TREES.front, TREES.island, TREES.rowEnds } do
		for _, t in group do
			n += 1
			treeAt(t[1], t[2], group == TREES.front and 3.8 or 4.8, group == TREES.front and 18 or 20, tones[n % #tones + 1])
		end
	end
	-- lamps
	for _, l in LAMPS do
		item(depth(l[1], 0, l[2]), line({ l[1], 0, l[2] }, { l[1], 16, l[2] }, "#3b3d40", 0.35 * k) .. box(l[1] - 0.6, 15.6, l[2] - 1.5, l[1] + 0.6, 16.2, l[2] + 1.5, "#3b3d40", "#2b2d30", "#45474a"))
	end
	-- cars, in the same stalls as the plan
	for r, row in ROWS do
		for i = 1, STALLS do
			if i ~= WALKWAY and not (r == 1 and (i == ACCESSIBLE[1] or i == ACCESSIBLE[2])) and (i * 3 + r * 5) % 4 ~= 0 then
				local x, z = stallX(i) + STALLW / 2, (row[1] + row[2]) / 2
				local col = C.car[(i + r) % #C.car + 1]
				local cz = z + (r % 2 == 1 and 1.2 or -1.2)
				item(depth(x, 0, z), box(x - 3.2, 0.6, z - 6.5, x + 3.2, 3.2, z + 6.5, col, col, col, 'stroke="#222" stroke-width="0.5"')
					.. box(x - 2.8, 3.2, cz - 3.2, x + 2.8, 4.8, cz + 3.2, col, "#2b3440", "#34404e", 'stroke="#222" stroke-width="0.5"'))
			end
		end
	end
	-- the gig, early and late: a player at office B's ground glass, a lift at office A's upper glass,
	-- a ladder on office C's east face
	local function personAt(x, y, z, reachY)
		local t = { line({ x, y, z }, { x, y + 3.6, z }, C.person, 1.1 * k) }
		local a, b = pt(x, y + 4.4, z)
		table.insert(t, string.format('<circle cx="%s" cy="%s" r="%s" fill="%s"/>', f1(a), f1(b), f1(0.55 * k), C.skin))
		table.insert(t, line({ x, y + 3.4, z }, { x + 0.4, reachY, ZBACK - 0.3 }, C.skin, 0.35 * k))
		return table.concat(t)
	end
	item(depth(478, 0, ZBACK - 1.4), personAt(478, 0.32, ZBACK - 1.4, 9.2))
	local LX, LZ = 425, ZBACK - 3
	local lift = { box(LX - 2.5, 0.3, LZ - 1.3, LX + 2.5, 1.6, LZ + 1.3, C.lift, "#c98c16", "#e9b23a") }
	for i = 0, 3 do
		local y0, y1 = 1.6 + i * 2.95, 1.6 + (i + 1) * 2.95
		table.insert(lift, line({ LX - 2.1, y0, LZ - 1.3 }, { LX + 2.1, y1, LZ - 1.3 }, "#7a5a10", 0.3 * k))
		table.insert(lift, line({ LX + 2.1, y0, LZ - 1.3 }, { LX - 2.1, y1, LZ - 1.3 }, "#7a5a10", 0.3 * k))
	end
	table.insert(lift, box(LX - 2.6, 13.4, LZ - 1.4, LX + 2.6, 13.8, LZ + 1.4, C.lift, "#c98c16", "#e9b23a"))
	table.insert(lift, personAt(LX + 0.5, 13.8, LZ + 0.3, 21.4))
	for _, xr in { LX - 2.6, LX + 2.6 } do table.insert(lift, line({ xr, 13.8, LZ - 1.4 }, { xr, 17, LZ - 1.4 }, C.lift, 0.25 * k)) end
	table.insert(lift, line({ LX - 2.6, 17, LZ - 1.4 }, { LX + 2.6, 17, LZ - 1.4 }, C.lift, 0.25 * k))
	item(depth(LX, 0, LZ), table.concat(lift))
	local ladder = {}
	for _, zr in { -818.6, -817.4 } do table.insert(ladder, line({ 568.5, 0.8, zr }, { 565.3, 23.5, zr }, "#9a9a9a", 0.3 * k)) end
	for y = 2, 23, 2 do
		local xx = 568.5 - (y - 0.8) / (23.5 - 0.8) * 3.2
		table.insert(ladder, line({ xx, y, -818.6 }, { xx, y, -817.4 }, "#9a9a9a", 0.2 * k))
	end
	item(depth(567, 0, -818), table.concat(ladder))

	table.sort(items, function(a, b) return a.d > b.d end)
	for _, it in items do s.add(it.s) end

	-- numbered markers, and their legend in the empty corner
	local function marker(x, y, z, n, dx, dy)
		local a, b = pt(x, y, z)
		s.add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.6"/>', f1(a), f1(b), f1(a + dx), f1(b + dy), C.reach))
		s.add(string.format('<circle cx="%s" cy="%s" r="11" fill="%s" stroke="#ffffff" stroke-width="2"/><text x="%s" y="%s" font-size="13" font-weight="800" text-anchor="middle" dominant-baseline="central" fill="#ffffff">%d</text>', f1(a + dx), f1(b + dy), C.reach, f1(a + dx), f1(b + dy), n))
	end
	marker(478, 9, ZBACK - 1.4, 1, 40, 46)
	marker(LX + 0.5, 21, LZ, 2, 46, -34)
	marker(566.5, 20, -818, 3, -40, -30)
	local legend = { "1  early rungs: the ground storey's glass, from the walk", "2  later: the upper storey's glass, from a lift", "3  or from a ladder" }
	s.add(string.format('<rect x="%d" y="%d" width="390" height="84" rx="6" fill="#ffffff" fill-opacity="0.9" stroke="#c9ccd1"/>', ox + 14, oy + 14))
	for i, str in legend do
		s.add(string.format('<text x="%d" y="%d" font-size="13" font-weight="700" fill="%s">%s</text>', ox + 28, oy + 14 + 24 * i, C.reach, esc(str)))
	end
	local function tag(x, y, z, str, size)
		local a, b = pt(x, y, z)
		s.add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" font-weight="700" fill="#ffffff" stroke="#333" stroke-width="3" paint-order="stroke">%s</text>', f1(a), f1(b), tostring(size or 13), esc(str)))
	end
	tag(432.5, H.coping + 4, -817.5, "Office A")
	tag(487.5, H.coping + 4, -817.5, "Office B")
	tag(542.5, H.coping + 4, -817.5, "Office C")
	tag(600, 0.3, -768, "Commerce Way", 12)
	tag(583, 0.3, -930, "Westbridge Loop", 12)
	tag(470, 0.4, -955, "the green", 12)
	s.add("</g>")
end

local function bay(s, ox, oy, k)
	local v = view(s, ox, oy, 0, 0, k, true)
	v.rect(-2, 0, 13, 28, C.sky)
	v.rect(-2, -0.6, 13, 0, "#8a7356")
	v.rect(0, 0, 11, H.coping, C.stone, 'stroke="' .. C.frame .. '" stroke-width="1"')
	for _, b in { { 0.5, 5 }, { 6, 10.5 } } do
		for _, g in { H.glass1, H.glass2 } do
			v.rect(b[1], g[1], b[2], g[2], C.glass, 'stroke="' .. C.frame .. '" stroke-width="1.4"')
			v.line({ { (b[1] + b[2]) / 2, g[1] }, { (b[1] + b[2]) / 2, g[2] } }, C.frame, 1)
		end
	end
	v.rect(0, 10.2, 11, 14.8, C.spandrel)
	v.rect(-0.3, H.coping - 0.6, 11.3, H.coping, C.stoneDark)
	local function mark(y, str)
		v.line({ { 11.6, y }, { 12.4, y } }, C.reach, 1.2)
		s.text(v.px(12.6), v.py(y) + 4, str, 10, 'fill="' .. C.reach .. '" font-weight="700"')
	end
	mark(1, "1"); mark(10, "10"); mark(15, "15"); mark(23, "23"); mark(26, "26 coping")
	s.text(v.px(-2), oy + 22, "Two bays: stone piers 5 apart, the glass in two panes", 11, 'fill="' .. C.grey .. '"')
end

local s2 = sheet(1640, 1520, "37 · The offices on site 23: the concept (for your approval)",
	"From above the lot, and the lot side: three two-storey offices in light stone with dark bronze frames and blue-grey glass, each with its own colour at the door. World Development's drawing; nothing is built.")
panel(s2, 24, 72, 1592, 660, "From above the lot (looking south-west)")
axon(s2, 40, 108, 1560, 610)
panel(s2, 24, 748, 1592, 420, "The lot side (looking south)")
concept(s2, 60, 1132, 8.6)
panel(s2, 24, 1184, 420, 320, "A bay close up")
bay(s2, 70, 1462, 8.6)
panel(s2, 460, 1184, 1156, 320, "Washing every window, as players level up (Julie, 2026-12-22)")
s2.lines(476, 1226, {
	"#Here, on site 23",
	"• The ground storey's glass (1 to 10 high) is within reach from the walks: the early rungs of the gig.",
	"• The upper storey's glass (15 to 23) is washable too, later: from a ladder or a lift standing on the walks,",
	"  which are at least 6 wide on every face. Gameplay and T&L decide the equipment and its level.",
	"• Regular panes everywhere (5-stud bays, two panes each) so a task spot fits any of them.",
	"#The towers and the campus (sites 19, 20 and 26): noted in their plans",
	"• Regular panes on every face, so platform washing works the same at any height.",
	"• A roof edge or parapet a gondola can hang from, with roof room for its davits.",
	"• Room at the base along each face for the gondola to land and for a lift.",
	"• No change to the approved skyline.",
	"#The look",
	"• Light limestone piers and bands, dark bronze frames, blue-grey glass, a stone coping; flat roofs.",
	"• Each office has its own colour at the entrance (A blue, B bronze, C green) under a dark canopy.",
	"• Lot lamps like Westbridge's streets, no shadows; trees from the library.",
}, 12, 19, 'fill="' .. C.ink .. '"')
s2.write("docs/world/westbridge/37-office-park-concept.svg")
