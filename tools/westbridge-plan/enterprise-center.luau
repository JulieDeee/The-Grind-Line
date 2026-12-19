--!nocheck
-- (Downtown, World Development, 2026-12-18) The Westbridge Enterprise Center (site 16): the concept
-- pictures for Julie's approval (docs/world/ENTERPRISE_CENTER_PLAN.md). Planning only; nothing in the
-- game reads this, and nothing is built.
--   28  the concept: the south elevation from the forecourt, the view from Westbridge Bridge,
--       the materials and the budget
--   29  the layout: the site plan (the boulevard's turning circle, the forecourt, North Avenue,
--       the neighbours) and the ground floor with its six desks
-- Run (from the repository root): lune run tools/westbridge-plan/enterprise-center
-- Coordinates are studs, as in the greybox (tools/westbridge-greybox/Build.luau): north is -Z,
-- drawn up; the building's front faces south (+Z), down the boulevard.

local fs = require("@lune/fs")

local C = {
	lime = "#D6CEBE", limeDark = "#C2B79F", granite = "#3B3D42", bronze = "#5E4A33", glass = "#7FA2A6",
	glassDeep = "#5F8589", lantern = "#F2D9A0", sky = "#EEF3F6", ink = "#1d1d1d", grey = "#555",
	asphalt = "#6f6f73", walk = "#c9ccd1", paving = "#d8cdb4", lawn = "#8fb86a", tree = "#3f6b32",
	bike = "#5f9e6e", mulch = "#7a6248", dash = "#8a8d92", access = "#2F6FB0", room = "#f1ece0",
}

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function f1(n) return string.format("%.1f", n) end

-- One SVG sheet with a white background and a title.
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
	local v = {}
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
		s.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" %s/>', table.concat(t, " "), stroke, f1(w), extra or ""))
	end
	function v.label(a, b, str, size, extra)
		-- A white halo by default; a label that names its own stroke (white text on a dark road) keeps that one.
		local look = extra or ('fill="' .. C.ink .. '"')
		local halo = if string.find(look, "stroke=", 1, true) then 'stroke-width="3" paint-order="stroke"' else 'stroke="#ffffff" stroke-width="3" paint-order="stroke"'
		s.add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" %s %s>%s</text>', f1(v.px(a)), f1(v.py(b)), tostring(size or 11), halo, look, esc(str)))
	end
	function v.arc(cx, cz, r, deg0, deg1, stroke, w, extra) -- angles in degrees, 0 = +x, 90 = +z
		local pts = {}
		for d = deg0, deg1, 3 do
			local t = math.rad(d)
			table.insert(pts, { cx + r * math.cos(t), cz + r * math.sin(t) })
		end
		v.line(pts, stroke, w, extra)
	end
	return v
end

local function panel(s, x, y, w, h, title)
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="#ffffff" stroke="#c9ccd1" stroke-width="1.5" rx="6"/>', x, y, w, h))
	if title then s.text(x + 14, y + 24, title, 15, 'font-weight="700" fill="' .. C.ink .. '"') end
end

----------------------------------------------------------------------------------------------------
-- 28. The concept
----------------------------------------------------------------------------------------------------
do
	local s = sheet(1600, 1200, "28 · Westbridge Enterprise Center: the concept (for your approval)",
		"Site 16, at the head of Westbridge Boulevard. The south front, drawn to size from the forecourt. Planning only: nothing is built.")

	-- The elevation: 5 px a stud, ground at y 1110, the building's centre line at x 500.
	panel(s, 24, 72, 952, 1110, "The south front, from the forecourt")
	s.add('<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#dfe9ef"/><stop offset="1" stop-color="#f7f9fa"/></linearGradient>'
		.. '<linearGradient id="gl" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#93b4b7"/><stop offset="1" stop-color="#6b9195"/></linearGradient>'
		.. '<linearGradient id="lan" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f7e6bd"/><stop offset="1" stop-color="#e8c47e"/></linearGradient></defs>')
	s.add('<rect x="30" y="104" width="940" height="1006" fill="url(#sky)"/>')
	local e = view(s, 500, 1110, 0, 0, 5, true)

	-- the neighbours, as the greybox has them (dashed: not designed yet)
	e.rect(-92, 0, -70, 26, "none", 'stroke="' .. C.dash .. '" stroke-width="1.5" stroke-dasharray="6 4"')
	e.label(-81, 30, "infill (16a, released)", 10, 'fill="' .. C.grey .. '"')
	e.rect(70, 0, 92, 70, "none", 'stroke="' .. C.dash .. '" stroke-width="1.5" stroke-dasharray="6 4"')
	e.label(81, 74, "hotel (later)", 10, 'fill="' .. C.grey .. '"')

	-- forecourt paving and the base
	e.rect(-92, -2, 92, 0, C.paving)
	e.rect(-55, 0, 55, 2, C.granite)

	-- the podium: limestone, 11 bays of 10 between piers
	e.rect(-55, 2, 55, 36, C.lime)
	for i = 0, 10 do
		local x0 = -55 + i * 10
		local entrance = i >= 4 and i <= 6
		-- ground storey glass between piers
		e.rect(x0 + 1.3, 2, x0 + 8.7, 21, if entrance then "url(#gl)" else C.glassDeep, 'stroke="' .. C.bronze .. '" stroke-width="1.6"')
		if not entrance then
			e.line({ { x0 + 1.3, 15 }, { x0 + 8.7, 15 } }, C.bronze, 1.4)
			e.line({ { x0 + 5, 2 }, { x0 + 5, 21 } }, C.bronze, 1.1)
		end
		-- the gallery windows above the frieze
		e.rect(x0 + 2.2, 29.6, x0 + 7.8, 33.6, C.glassDeep, 'stroke="' .. C.bronze .. '" stroke-width="1.2"')
	end
	for i = 0, 11 do -- piers, the corner ones wider
		local x = -55 + i * 10
		local w = if i == 0 or i == 11 then 1.8 else 1.3
		e.rect(x - w, 2, x + w, 22, C.lime, 'stroke="' .. C.limeDark .. '" stroke-width="0.6"')
	end
	-- the entrance: two sliding doors under a thin bronze canopy
	e.rect(-15, 2, 15, 21, "none", 'stroke="' .. C.bronze .. '" stroke-width="2.4"')
	for _, d in { { -13, -5 }, { 5, 13 } } do
		e.rect(d[1], 2, d[2], 12, "#a9c3c5", 'stroke="' .. C.bronze .. '" stroke-width="1.6"')
		e.line({ { (d[1] + d[2]) / 2, 2 }, { (d[1] + d[2]) / 2, 12 } }, C.bronze, 1)
	end
	e.rect(-21, 13.6, 21, 15.2, C.bronze)
	e.rect(-21, 13.2, 21, 13.6, "#3a2e20")
	-- the frieze with the name, the cornice
	e.rect(-55, 22, 55, 29, C.lime)
	e.line({ { -55, 22 }, { 55, 22 } }, C.limeDark, 1.2)
	s.add(string.format('<text x="%s" y="%s" font-size="22" font-weight="700" text-anchor="middle" letter-spacing="3" fill="%s" font-family="Merriweather, Georgia, serif">WESTBRIDGE ENTERPRISE CENTER</text>', f1(e.px(0)), f1(e.py(23.6)), C.bronze))
	e.rect(-56.5, 34, 56.5, 36, C.limeDark)
	e.rect(-55, 33.6, 55, 34, "#a99d84")

	-- the tower: blue-green glass between limestone fins, a floor line every 12
	e.rect(-35, 36, 35, 130, "url(#gl)")
	for y = 48, 120, 12 do
		e.rect(-35, y - 0.5, 35, y + 0.5, C.bronze, 'opacity="0.85"')
		e.rect(-33, y + 9.6, 33, y + 10.1, "#f6e8c6", 'opacity="0.45"') -- office lights behind the glass
	end
	e.rect(-33, 37, 33, 37.5, "#f6e8c6", 'opacity="0.45"')
	for _, y in { 60, 96 } do e.rect(-15, y + 1, 5, y + 7, "#e7e1d3", 'opacity="0.55"') end -- a few blinds down
	e.rect(5, 85, 25, 91, "#e7e1d3", 'opacity="0.55"')
	for _, x in { -25, -15, -5, 5, 15, 25 } do e.rect(x - 0.8, 36, x + 0.8, 130, C.lime, 'stroke="' .. C.limeDark .. '" stroke-width="0.6"') end
	e.rect(-35, 36, -32, 130, C.lime, 'stroke="' .. C.limeDark .. '" stroke-width="0.6"')
	e.rect(32, 36, 35, 130, C.lime, 'stroke="' .. C.limeDark .. '" stroke-width="0.6"')
	-- the setback ledge and the lantern crown
	e.rect(-36.5, 130, 36.5, 132.5, C.limeDark)
	e.rect(-25, 132.5, 25, 148, "url(#lan)")
	for x = -25, 25, 5 do e.rect(x - 0.6, 132.5, x + 0.6, 148, C.lime, 'stroke="' .. C.limeDark .. '" stroke-width="0.5"') end
	e.rect(-26.5, 148, 26.5, 150, C.limeDark)
	-- the spire: a bronze base, a small glowing drum, the needle
	e.rect(-5, 150, 5, 156, C.bronze)
	e.rect(-3.5, 156, 3.5, 164, C.lantern, 'stroke="' .. C.bronze .. '" stroke-width="1.4"')
	e.poly({ { -2.2, 164 }, { 2.2, 164 }, { 0, 190 } }, C.bronze)

	-- the forecourt in front: planters, a person and a bicycle for scale, street trees in outline
	for _, p in { { -32, -16 }, { 16, 32 } } do
		e.rect(p[1], 0, p[2], 2.2, C.lime, 'stroke="' .. C.limeDark .. '" stroke-width="0.8"')
		for x = p[1] + 1.5, p[2] - 1.5, 2.2 do e.circle(x, 2.6, 1.1, "#4f7a3b") end
	end
	local function person(x)
		e.circle(x, 5.0, 0.55, "#33363b")
		e.rect(x - 0.6, 2.4, x + 0.6, 4.4, "#33363b")
		e.rect(x - 0.5, 0, x - 0.1, 2.4, "#33363b")
		e.rect(x + 0.1, 0, x + 0.5, 2.4, "#33363b")
	end
	person(2.5) person(-6)
	e.circle(19.5, 1.05, 1.05, "none", 'stroke="#33363b" stroke-width="1.4"')
	e.circle(23.3, 1.05, 1.05, "none", 'stroke="#33363b" stroke-width="1.4"')
	e.line({ { 19.5, 1.05 }, { 21.2, 2.6 }, { 23.3, 1.05 } }, "#33363b", 1.4)
	for _, x in { -50, -38, 38, 50 } do
		e.line({ { x, 0 }, { x, 8 } }, "#6b5a3e", 2, 'opacity="0.7"')
		e.circle(x, 14, 6.5, "none", 'stroke="' .. C.tree .. '" stroke-width="1.6" stroke-dasharray="4 3"')
	end

	-- dimensions, left of the building
	local dx = -64
	e.line({ { dx, 0 }, { dx, 190 } }, C.grey, 1)
	for _, d in { { 0, "0" }, { 36, "36: the podium, 3 storeys" }, { 132, "132: 8 office floors" }, { 150, "150: the lantern crown" }, { 190, "190: the spire" } } do
		e.line({ { dx - 1.2, d[1] }, { dx + 1.2, d[1] } }, C.grey, 1)
		s.add(string.format('<text x="%s" y="%s" font-size="11" text-anchor="end" dominant-baseline="central" fill="%s" stroke="#ffffff" stroke-width="3" paint-order="stroke">%s</text>', f1(e.px(dx - 2)), f1(e.py(d[1])), C.grey, esc(d[2])))
	end
	e.label(0, -5.2, "110 wide at the podium · the tower 70 × 45 · the crown 50 × 30 · studs", 11, 'fill="' .. C.grey .. '"')
	e.label(48, 84, "office floors seen", 10, 'fill="' .. C.grey .. '"')
	e.label(48, 81.4, "through the glass", 10, 'fill="' .. C.grey .. '"')
	e.label(48, 78.8, "only (closed)", 10, 'fill="' .. C.grey .. '"')
	e.label(0, 42, "the name keeps no draw limit", 10, 'fill="' .. C.grey .. '"')

	-- The view from the bridge (one-point perspective sketch).
	panel(s, 996, 72, 580, 400, "Seen from Westbridge Bridge, about 880 studs south")
	local vx, vy = 1286, 290
	s.add(string.format('<rect x="1006" y="106" width="560" height="356" fill="url(#sky)"/>'))
	s.add(string.format('<polygon points="1006,462 1566,462 %d,%d" fill="%s"/>', vx, vy, "#9BC277"))
	s.add(string.format('<polygon points="1110,462 1462,462 %d,%d" fill="%s"/>', vx, vy, C.walk))
	s.add(string.format('<polygon points="1130,462 1442,462 %d,%d" fill="%s"/>', vx, vy, C.asphalt))
	s.add(string.format('<polygon points="1276,462 1296,462 %d,%d" fill="%s"/>', vx, vy, C.lawn))
	for i = 0, 7 do -- street trees, shrinking toward the Center
		local t = 1 - (i / 8) ^ 0.7
		for _, side in { -1, 1 } do
			local x = vx + side * (210 * t + 8)
			local y = vy + 172 * t
			local r = 4 + 30 * t
			s.add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#6b5a3e" stroke-width="%s"/>', f1(x), f1(y), f1(x), f1(y - r * 1.2), f1(math.max(1, r / 8))))
			s.add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" opacity="0.95"/>', f1(x), f1(y - r * 1.6), f1(r), C.tree))
		end
	end
	-- the office towers either side (greybox massing, later) and the Center on the axis
	s.add(string.format('<rect x="%d" y="%d" width="62" height="96" fill="#d9dbde" stroke="%s" stroke-dasharray="5 3"/>', vx - 150, vy - 96, C.dash))
	s.add(string.format('<rect x="%d" y="%d" width="62" height="104" fill="#d9dbde" stroke="%s" stroke-dasharray="5 3"/>', vx + 88, vy - 104, C.dash))
	local k = 0.62 -- px a stud at that distance
	local function r2(x0, y0, x1, y1, fill, extra)
		s.add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(vx + x0 * k), f1(vy - y1 * k), f1((x1 - x0) * k), f1((y1 - y0) * k), fill, extra or ""))
	end
	r2(-55, 0, 55, 36, C.lime)
	r2(-35, 36, 35, 130, "url(#gl)")
	for _, x in { -35, -25, -15, -5, 5, 15, 25 } do r2(x, 36, x + 1.6, 130, C.lime) end
	r2(33.4, 36, 35, 130, C.lime)
	r2(-36.5, 130, 36.5, 132.5, C.limeDark)
	r2(-25, 132.5, 25, 148, "url(#lan)")
	r2(-26.5, 148, 26.5, 150, C.limeDark)
	r2(-5, 150, 5, 156, C.bronze)
	s.add(string.format('<polygon points="%s,%s %s,%s %s,%s" fill="%s"/>', f1(vx - 2.2 * k), f1(vy - 156 * k), f1(vx + 2.2 * k), f1(vy - 156 * k), f1(vx), f1(vy - 190 * k), C.bronze))
	s.lines(1010, 448, { "The boulevard runs on the Center's axis: its spire stands straight ahead from the bridge." }, 11, 15, 'fill="#ffffff" stroke="#3a3d41" stroke-width="2.4" paint-order="stroke"')

	-- Materials.
	panel(s, 996, 488, 580, 250, "Materials and colours")
	local mats = {
		{ C.lime, "Limestone", "Town Hall's, warm (214, 206, 190)" },
		{ C.granite, "Charcoal granite", "the base course" },
		{ C.bronze, "Dark bronze", "frames, the canopy, letters, spire" },
		{ "#7FA2A6", "Blue-green glass", "calm, not a mirror, like the water" },
		{ C.lantern, "Lantern glass", "glows by its material: no lights" },
		{ C.paving, "Forecourt paving", "Bridge Square's warm pavers" },
	}
	for i, m in mats do
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		local x, y = 1012 + col * 284, 524 + row * 66
		s.add(string.format('<rect x="%d" y="%d" width="56" height="50" fill="%s" stroke="#9aa0a6"/>', x, y, m[1]))
		s.text(x + 66, y + 20, m[2], 13, 'font-weight="700" fill="' .. C.ink .. '"')
		s.text(x + 66, y + 38, m[3], 11, 'fill="' .. C.grey .. '"')
	end
	s.text(1012, 726, "Lettering: Merriweather Bold, as Town Hall, so Westbridge's civic buildings share one face.", 11, 'fill="' .. C.grey .. '"')

	-- The idea and the budget.
	panel(s, 996, 754, 580, 428, "The idea, and what it costs")
	s.lines(1012, 790, {
		"Civic at the bottom, like Town Hall; modern above, like Premier Automotive.",
		"A three-storey limestone podium the street can use, a glass tower between",
		"limestone fins, and a lantern crown with a bronze spire: the city's front door,",
		"seen from the bridge, and the tallest building in Westbridge.",
	}, 12, 17, 'fill="' .. C.ink .. '"')
	s.lines(1012, 870, {
		"Inside (picture 29): a three-storey atrium and six desks on one step-free floor,",
		"inert until Gameplay opens the center (Config/CareerCenters says Planned).",
		"Upper floors are seen through the glass only, as at WB Produce and Town Hall.",
	}, 12, 17, 'fill="' .. C.ink .. '"')
	s.lines(1012, 940, {
		"Budget (the Westbridge standard):",
		"·  parts: at most 2,000. The whole tower shell is about 120: each glass face is",
		"   one piece, and every fin, floor line and ledge runs its full width or height.",
		"·  lights: at most 16, none casting shadows; the lantern and spire glow by material.",
		"·  planting: at most 200,000 triangles (about 105,000 planned), lighter boxwood",
		"   and grass; eight maples, trees not counted.",
		"·  no new generated meshes planned: desks, chairs and boards from the library.",
		"·  four new fixed views: the bridge, the town line, Market Street, the forecourt.",
	}, 12, 17, 'fill="' .. C.ink .. '"')
	s.text(1012, 1090, "Levels it serves later: 14 (courses and guidance), 15–19 (registration,", 12, 'fill="' .. C.ink .. '"')
	s.text(1012, 1107, "licensing, recruitment, contracts), 20 (the business milestone).", 12, 'fill="' .. C.ink .. '"')
	s.text(1012, 1135, "On January 8: a landmark you can walk into. No new gameplay, pay or XP.", 12, 'font-weight="700" fill="' .. C.ink .. '"')
	s.write("docs/world/westbridge/28-enterprise-center-concept.svg")
end

----------------------------------------------------------------------------------------------------
-- 29. The layout
----------------------------------------------------------------------------------------------------
do
	local s = sheet(1600, 1240, "29 · Westbridge Enterprise Center: the site and the ground floor (for your approval)",
		"North is up. The site from the greybox (x −55 to 55, z −1,240 to −1,305), the boulevard's end and North Avenue. Planning only.")

	-- The site plan: x -200..200, z -1350..-1150 at 2.8 px a stud.
	panel(s, 24, 72, 1140, 600, "The site")
	local p = view(s, 34, 104, -200, -1350, 2.8, false)
	p.rect(-200, -1350, 200, -1150, C.lawn)
	-- North Avenue (22 of road with bike lanes, 5-stud sidewalks)
	p.rect(-200, -1346, 200, -1314, C.walk)
	p.rect(-200, -1341, 200, -1319, C.asphalt)
	p.rect(-200, -1341, 200, -1337, C.bike) p.rect(-200, -1323, 200, -1319, C.bike)
	p.line({ { -200, -1330 }, { 200, -1330 } }, "#f2c230", 1.2, 'stroke-dasharray="10 8"')
	p.label(-150, -1330, "North Avenue", 12, 'fill="#ffffff" stroke="#3a3d41" font-style="italic"')
	-- the van lay-by on North Avenue, the sidewalk taken round behind it
	-- 40 × 10, for the game's van (8.7 × 19.7, TRANSPORT_ACADEMY_PLAN.md); the walk behind it narrows to 4
	p.rect(9, -1319, 49, -1309, C.asphalt)
	p.rect(9, -1309, 49, -1305, C.walk)
	p.label(29, -1314, "van lay-by", 9, 'fill="#ffffff" stroke="#3a3d41"')
	-- a path from the staff door to North Avenue's sidewalk
	p.rect(-35, -1314, -27, -1305, C.walk)

	-- neighbours (greybox; dashed)
	local dash = 'stroke="' .. C.dash .. '" stroke-width="1.5" stroke-dasharray="6 4"'
	p.rect(-185, -1180, -60, -1150, "#e4e5e7", dash) p.label(-122, -1166, "office towers (west), later", 10, 'fill="' .. C.grey .. '"')
	p.rect(60, -1180, 185, -1150, "#e4e5e7", dash) p.label(122, -1166, "office towers (east), later", 10, 'fill="' .. C.grey .. '"')
	p.rect(-185, -1310, -130, -1240, "#e4e5e7", dash) p.label(-157, -1275, "infill", 10, 'fill="' .. C.grey .. '"')
	p.rect(-130, -1282, -72, -1240, "#e4e5e7", dash) p.label(-101, -1261, "16a: released, infill", 10, 'fill="' .. C.grey .. '"')
	p.rect(72, -1310, 185, -1240, "#e4e5e7", dash)
	p.label(128, -1270, "hotel and event venue, later", 10, 'fill="' .. C.grey .. '"')
	p.label(128, -1258, "(its west wall moves to x 72)", 10, 'fill="' .. C.grey .. '"')

	-- the boulevard and the turning circle. (2026-12-19) Outer radius 28, centred at (0, -1188): the
	-- game's van needs 27.3 to turn round (enterprise-circle-check.luau; it overran the drawn 24 by
	-- 2.3). The kerbs flare out 4 over the last 16 studs; the north kerb stays at z -1216
	p.poly({ { -30, -1150 }, { 30, -1150 }, { 34, -1166 }, { 34, -1188 }, { -34, -1188 }, { -34, -1166 } }, C.walk)
	p.circle(0, -1188, 34, C.walk)
	p.poly({ { -24, -1150 }, { 24, -1150 }, { 28, -1166 }, { 28, -1188 }, { -28, -1188 }, { -28, -1166 } }, C.asphalt)
	p.circle(0, -1188, 28, C.asphalt)
	p.rect(-24, -1166, -20, -1150, C.bike) p.rect(20, -1166, 24, -1150, C.bike)
	p.rect(-3, -1158, 3, -1150, C.lawn)
	p.circle(0, -1188, 10, C.lawn, 'stroke="' .. C.lime .. '" stroke-width="3"')
	p.rect(-8, -1189, 8, -1187, C.lime, 'stroke="' .. C.bronze .. '" stroke-width="1"')
	p.label(0, -1182, "monument", 9)
	p.arc(0, -1188, 19, 20, 160, "#ffffff", 1.4, 'stroke-dasharray="6 5"')
	p.arc(0, -1188, 19, 200, 340, "#ffffff", 1.4, 'stroke-dasharray="6 5"')
	-- direction arrows: in on the east (northbound), round anticlockwise as seen from above, out on the west
	p.line({ { 12, -1152 }, { 12, -1172 } }, "#ffffff", 2, 'marker-end="url(#ah)"')
	p.line({ { -12, -1172 }, { -12, -1152 } }, "#ffffff", 2, 'marker-end="url(#ah)"')
	s.add('<defs><marker id="ah" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#ffffff"/></marker></defs>')
	-- drop-off at the forecourt kerb: two accessible places either side of the kerb ramp
	p.arc(0, -1188, 24.5, 248, 264, C.access, 7 * 2.8, 'opacity="0.55"')
	p.arc(0, -1188, 24.5, 276, 292, C.access, 7 * 2.8, 'opacity="0.55"')
	p.rect(-2.5, -1217, 2.5, -1213.5, "#f2c230")
	p.label(-44, -1205, "drop-off: 2 accessible places", 10, 'fill="' .. C.access .. '"')
	p.label(-44, -1198, "and a kerb ramp (yellow)", 10, 'fill="' .. C.access .. '"')
	p.label(0, -1158, "Westbridge Boulevard", 12, 'fill="#ffffff" stroke="#3a3d41" font-style="italic"')
	p.label(58, -1196, "turning circle", 11, 'font-weight="700"')
	p.label(58, -1189, "cars and vans; trucks", 10, 'fill="' .. C.grey .. '"')
	p.label(58, -1183, "use North Avenue", 10, 'fill="' .. C.grey .. '"')

	-- the forecourt, side walks and the building
	p.rect(-60, -1240, 60, -1215, C.paving)
	p.rect(-72, -1314, -55, -1240, C.paving)
	p.rect(55, -1314, 72, -1240, C.paving)
	for _, x in { -50, -38, 38, 50 } do p.circle(x, -1222, 4.2, C.tree, 'fill-opacity="0.9"') end
	for _, z in { -1262, -1290 } do p.circle(-63.5, z, 4.2, C.tree, 'fill-opacity="0.9"') end
	for _, z in { -1262, -1290 } do p.circle(63.5, z, 4.2, C.tree, 'fill-opacity="0.9"') end
	for _, pl in { { -32, -16 }, { 16, 32 } } do p.rect(pl[1], -1236, pl[2], -1232, "#4f7a3b", 'stroke="' .. C.lime .. '" stroke-width="2"') end
	for i = 0, 5 do p.rect(41 + i * 2.6, -1236, 42 + i * 2.6, -1229, "#33363b") end
	p.label(79, -1232.5, "← 12 bike racks", 9)
	for _, x in { -27, -21, 21, 27 } do p.rect(x - 2, -1229.6, x + 2, -1228.4, C.bronze) end
	for _, x in { -37, 37 } do p.circle(x, -1238, 1.2, "#f5c242", 'stroke="#222" stroke-width="1"') end
	p.label(0, -1226, "forecourt", 11, 'font-weight="700"')

	p.rect(-55, -1305, 55, -1240, "#e9e2d2", 'stroke="#5b4f3c" stroke-width="2.5"')
	p.rect(-35, -1295, 35, -1250, "none", 'stroke="#5b4f3c" stroke-width="1.5" stroke-dasharray="7 4"')
	p.rect(-25, -1287, 25, -1257, "none", 'stroke="#5b4f3c" stroke-width="1.2" stroke-dasharray="2 3"')
	p.circle(0, -1272, 3, C.bronze)
	p.label(0, -1300, "Westbridge Enterprise Center", 12, 'font-weight="800"')
	p.label(0, -1245, "entrance (step-free)", 9)
	p.line({ { 0, -1222 }, { 0, -1238 } }, "#2E8B57", 2.2, 'marker-end="url(#ahg)"')
	s.add('<defs><marker id="ahg" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#2E8B57"/></marker></defs>')
	p.rect(26, -1306, 32, -1304.5, "#f2c230") p.label(29, -1307.2, "service door", 8)
	p.rect(-34, -1306, -28, -1304.5, "#f2c230") p.label(-31, -1309, "staff door", 8)
	-- the key to the dashed and dotted outlines sits on the lawn west of the forecourt, clear of the walls
	p.label(-96, -1233, "- - -  the tower above (70 × 45)", 9, 'fill="#5b4f3c"')
	p.label(-96, -1227.5, "· · ·  the crown above (50 × 30)", 9, 'fill="#5b4f3c"')
	-- north arrow and a 50-stud scale bar
	s.add(string.format('<g transform="translate(%d,%d)"><polygon points="0,-18 8,5 0,0 -8,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g>', 1130, 140))
	s.add(string.format('<g transform="translate(%d,%d)"><rect width="%s" height="7" fill="#fff" stroke="#222"/><rect width="%s" height="7" fill="#222"/><text x="%s" y="-5" font-size="11" text-anchor="end">50 studs</text></g>', 44, 652, f1(50 * 2.8), f1(25 * 2.8), f1(50 * 2.8)))

	-- Notes beside the site plan.
	panel(s, 1180, 72, 396, 600, "What the site plan proposes")
	s.lines(1194, 118, {
		"The boulevard ends in a turning circle",
		"round a low monument. Today it runs into",
		"the forecourt with no way for a car to turn.",
		"The circle is 56 across: the kerbs flare out",
		"4 each side, so the game's van can turn",
		"round (it needs 54.6; checked on disk).",
		"",
		"Drop-off at the forecourt kerb, the two",
		"places nearest the kerb ramp accessible.",
		"",
		"Deliveries by van from a lay-by on North",
		"Avenue to the service door at the back.",
		"The 9 studs behind the building are kept",
		"for it. Box trucks don't come here.",
		"",
		"Walks on both sides to North Avenue. The",
		"hotel (not designed) moves its west wall",
		"to x 72, so the east walk is 17 wide.",
		"",
		"Riders reach the 12 racks from the",
		"boulevard's bike lanes.",
		"",
		"Planting: eight maples, two limestone",
		"planters of the lighter boxwood and grass,",
		"the island in low beds. Trees: StoreMaple.",
		"",
		"Checked before it's built: cars and vans",
		"round the circle, the step-free route, the",
		"view from the bridge, staff reach.",
	}, 12, 17, 'fill="' .. C.ink .. '"')

	-- The ground floor: x -55..55, z -1305..-1240 at 6.6 px a stud.
	panel(s, 24, 688, 760, 530, "The ground floor (one step-free working floor)")
	local g = view(s, 44, 728, -55, -1305, 6.6, false)
	g.rect(-55, -1305, 55, -1240, "#fbfaf7", 'stroke="#3d3a35" stroke-width="3"')
	local rooms = {
		{ -12, -1248, 12, -1240, "#dfe9ec", "vestibule" },
		{ -24, -1290, 24, -1248, C.room, "" },
		{ -14, -1305, 14, -1290, "#e6e2d8", "lifts (scenery)" },
		{ -55, -1262, -24, -1240, "#e8efe4", "" },
		{ -55, -1276, -24, -1262, "#e8efe4", "" },
		{ -55, -1294, -24, -1276, "#e3eaf3", "" },
		{ -55, -1305, -40, -1294, "#e2e2e2", "stair to the gallery" },
		{ -40, -1305, -24, -1294, "#e2e2e2", "store" },
		{ 24, -1262, 55, -1240, "#f3e9dc", "" },
		{ 24, -1276, 55, -1262, "#f3e9dc", "" },
		{ 24, -1294, 55, -1276, "#f3e9dc", "" },
		{ 24, -1305, 34, -1294, "#e2e2e2", "service" },
		{ 34, -1305, 46, -1294, "#e2e2e2", "restrooms" },
		{ 46, -1305, 55, -1294, "#e2e2e2", "staff room" },
		{ 14, -1305, 24, -1290, "#e2e2e2", "" },
		{ -24, -1305, -14, -1290, "#e2e2e2", "" },
	}
	for _, r in rooms do
		g.rect(r[1], r[2], r[3], r[4], r[5], 'stroke="#6d675c" stroke-width="1.2"')
		if r[6] ~= "" then g.label((r[1] + r[3]) / 2, (r[2] + r[4]) / 2, r[6], 9, 'fill="' .. C.grey .. '"') end
	end
	-- openings from each room to the atrium (10 wide), shown as gaps in the atrium wall
	for _, side in { -1, 1 } do
		for _, z in { -1256, -1269, -1285 } do g.rect(side * 24 - 0.6, z - 5, side * 24 + 0.6, z + 5, C.room) end
	end
	g.rect(-6, -1248.6, 6, -1247.4, C.room) -- vestibule into the atrium
	g.rect(-13, -1240.8, -5, -1239.2, "#a9c3c5") g.rect(5, -1240.8, 13, -1239.2, "#a9c3c5") -- sliding doors
	g.rect(-5, -1290.6, 5, -1289.4, C.room) -- atrium to the lifts
	-- the atrium: welcome desk, two lounge groups, the gallery's edge
	g.rect(-8, -1265, 8, -1262, C.bronze)
	g.label(0, -1268, "welcome desk", 10)
	for _, x in { -18, 18 } do
		g.rect(x - 4, -1256, x + 4, -1254, "#8d8478") g.rect(x - 4, -1252, x + 4, -1250, "#8d8478")
		g.rect(x - 1.5, -1254, x + 1.5, -1252, "#c9b38f")
	end
	g.rect(-24, -1290, 24, -1248, "none", 'stroke="#9a8f7c" stroke-width="1.2" stroke-dasharray="4 3"')
	g.label(0, -1278, "three-storey atrium", 12, 'font-weight="700"')
	g.label(0, -1273, "galleries above on three sides: offices, closed for now", 9, 'fill="' .. C.grey .. '"')
	g.circle(0, -1284, 1.4, "#f5c242", 'stroke="#222" stroke-width="0.8"')
	g.label(0, -1286.6, "light sculpture", 8, 'fill="' .. C.grey .. '"')
	-- Each desk's service point (blue: 8 wide on the public side, PlaceId "EnterpriseCenter") and the
	-- 8 studs of clear floor in front of it (pale blue), as Gameplay asked on 2026-12-19. Every clear
	-- floor reaches its room's 10-wide opening onto the atrium.
	local function servicePoint(x0, z0, x1, z1, cx0, cz0, cx1, cz1)
		g.rect(cx0, cz0, cx1, cz1, C.access, 'fill-opacity="0.13"')
		g.rect(x0, z0, x1, z1, C.access)
	end
	-- west wing, desk 1: three advisers' desks facing north, the advisers by the front glass
	for i = 0, 2 do
		local x = -50 + i * 9
		servicePoint(x - 1, -1247.6, x + 7, -1247, x - 1, -1255.6, x + 7, -1247.6)
		g.rect(x, -1247, x + 6, -1244, "#b69a73") g.circle(x + 3, -1242.4, 0.9, "#333")
	end
	-- desk 2: the certification counter along the west wall, its staff behind it
	servicePoint(-49, -1273, -48.4, -1265, -48.4, -1273, -40.4, -1265)
	g.rect(-51, -1274, -49, -1264, "#b69a73") g.rect(-50.5, -1271.5, -49.5, -1270.5, "#fff") g.rect(-50.5, -1267.5, -49.5, -1266.5, "#fff")
	-- desk 3: the classroom's 12 seats facing the board, the instructor's desk to the east
	for row = 0, 2 do for col = 0, 3 do g.rect(-53 + col * 4.5, -1287 + row * 3.6, -49.5 + col * 4.5, -1285.6 + row * 3.6, "#9aa6b3") end end
	g.rect(-52, -1292, -40, -1291.2, "#333")
	servicePoint(-34.5, -1289.5, -26.5, -1288.9, -34.5, -1288.9, -26.5, -1280.9)
	g.rect(-33, -1291.5, -28, -1289.5, "#b69a73")
	-- east wing, desk 4: the two windows 10 apart, so their service points don't overlap
	servicePoint(32, -1251.6, 40, -1251, 32, -1259.6, 40, -1251.6)
	servicePoint(42, -1251.6, 50, -1251, 42, -1259.6, 50, -1251.6)
	g.rect(30, -1251, 52, -1249, "#b69a73") g.rect(35.5, -1250.5, 36.5, -1249.5, "#fff") g.rect(45.5, -1250.5, 46.5, -1249.5, "#fff")
	-- desk 5: the jobs board on the east wall, and the two interview booths
	servicePoint(53.4, -1273, 54, -1265, 45.4, -1273, 53.4, -1265)
	g.rect(54, -1274, 54.6, -1264, "#333")
	g.rect(28, -1274, 35, -1268, "#fff", 'stroke="#6d675c"') g.rect(37, -1274, 44, -1268, "#fff", 'stroke="#6d675c"')
	-- desk 6: the contracts desk facing the opening, the whiteboard and the meeting table for 8
	servicePoint(32.4, -1290, 33, -1282, 24.4, -1290, 32.4, -1282)
	g.rect(33, -1291, 35, -1281, "#b69a73") g.circle(36.2, -1286, 0.9, "#333")
	g.rect(54, -1292, 54.6, -1284, "#333")
	g.rect(40, -1291, 50, -1286, "#b69a73") for _, x in { 41.5, 44.5, 47.5 } do g.circle(x, -1292.3, 0.8, "#555") g.circle(x, -1284.7, 0.8, "#555") end
	-- Gameplay's optional free wall: 19 studs of the atrium's north wall, east of the lift lobby
	g.line({ { 5.5, -1289.3 }, { 23.5, -1289.3 } }, "#8a5a2b", 2, 'stroke-dasharray="3 2"')
	g.label(14.5, -1287.2, "wall kept clear", 8, 'fill="#8a5a2b"')
	-- the six desks, numbered
	local desks = { { -29, -1258.5, 1 }, { -36, -1269, 2 }, { -30.5, -1278.6, 3 }, { 52.5, -1257, 4 }, { 40.5, -1265, 5 }, { 45, -1279.5, 6 } }
	for _, d in desks do
		g.circle(d[1], d[2], 2.1, "#ffffff", 'stroke="#222" stroke-width="1.6"')
		g.label(d[1], d[2], tostring(d[3]), 10, 'font-weight="800" fill="#1d1d1d"')
	end
	g.label(-43, -1259.5, "CAREERS AND TRAINING", 10, 'font-weight="800" fill="#3f6b32"')
	g.label(39.5, -1243, "BUSINESS SERVICES", 10, 'font-weight="800" fill="#8a5a2b"')
	g.label(0, -1236.6, "from the forecourt ↑", 10, 'fill="#2E8B57"')
	s.add(string.format('<g transform="translate(%d,%d)"><rect width="%s" height="7" fill="#fff" stroke="#222"/><rect width="%s" height="7" fill="#222"/><text x="%s" y="-5" font-size="11" text-anchor="end">10 studs</text></g>', 44, 1204, f1(10 * 6.6), f1(5 * 6.6), f1(10 * 6.6)))

	-- The desks and the checks.
	panel(s, 800, 688, 776, 530, "The six desks (from Config/CareerCenters)")
	local rows = {
		{ "1", "Career guidance", "advisers' desks: where to go next, the academy too", "14" },
		{ "2", "Specialized certifications", "the certification counter", "14+" },
		{ "3", "Advanced training", "a classroom for 12", "14+" },
		{ "4", "Business registration and licensing", "a two-window counter", "15" },
		{ "5", "Employee recruitment", "the jobs board and two interview booths", "16" },
		{ "6", "Commercial contracts", "the contracts desk, a whiteboard, a meeting room", "17, 19" },
	}
	s.text(818, 750, "Desk", 12, 'font-weight="700" fill="' .. C.grey .. '"')
	s.text(860, 750, "Service", 12, 'font-weight="700" fill="' .. C.grey .. '"')
	s.text(1140, 750, "What's there", 12, 'font-weight="700" fill="' .. C.grey .. '"')
	s.text(1500, 750, "Levels", 12, 'font-weight="700" fill="' .. C.grey .. '"')
	for i, r in rows do
		local y = 774 + (i - 1) * 24
		s.text(826, y, r[1], 13, 'font-weight="800" fill="' .. C.ink .. '"')
		s.text(860, y, r[2], 12, 'fill="' .. C.ink .. '"')
		s.text(1140, y, r[3], 11, 'fill="' .. C.grey .. '"')
		s.text(1500, y, r[4], 12, 'fill="' .. C.ink .. '"')
	end
	s.lines(818, 936, {
		"Each desk is an invisible service point (blue), as at Town Hall: PlaceId EnterpriseCenter, 8 wide",
		"and 6 high on the public side, with 8 studs of clear floor in front (pale blue). Nothing appears",
		"until Gameplay opens the center; it stays Planned through January 8.",
		"",
		"One question for you and Business Development: desk 4 overlaps the business services",
		"building (site 25: registrar, business bank, co-working). Proposed: registration and licensing",
		"here, where Config/CareerCenters puts them; site 25 keeps the business bank and co-working.",
		"",
		"The rules every interior keeps: doors at least 8 wide, the atrium and openings at least 10,",
		"ceilings at least 16, no stair on a working route (the stair only reaches the closed gallery).",
		"Every counter has a staff side; wheelchair routes from the drop-off to every desk.",
		"The atrium's north wall east of the lifts stays clear, for a possible board later.",
		"",
		"Lights (16, none casting shadows): the atrium's sculpture 3, the two wings 6, the classroom 2,",
		"the meeting room 1, the restrooms 1, the canopy 2, the service door 1.",
	}, 12, 17, 'fill="' .. C.ink .. '"')
	s.write("docs/world/westbridge/29-enterprise-center-layout.svg")
end
