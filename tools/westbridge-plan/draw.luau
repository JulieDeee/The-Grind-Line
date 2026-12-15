-- (Milestone 12.3, PROPOSED) Draws the 12.3 plan's pictures from the data below: the Westbridge
-- Commons site plan, the Commerce Park site plan, and the visual-direction sheet (front views,
-- materials, colours). Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/draw
-- Writes docs/world/westbridge/7-commons-site-plan.svg, 8-commerce-park-site-plan.svg and
-- 9-visual-direction.svg. Coordinates are studs (north is −Z, drawn up), as in the greybox.

local fs = require("@lune/fs")

local P = { -- palette
	grass = "#7ba05b", lawn = "#8fb86a", water = "#5b9bd5", asphalt = "#6f6f73", walk = "#c9ccd1",
	plaza = "#d8cdb4", loop = "#9c5b45", brick = "#9c4a3a", stone = "#d9cfb8", timber = "#f2efe6",
	shingle = "#4a4a50", panel = "#e9ecee", rib = "#a7adb3", glass = "#8fb3c9", door = "#5a5f66",
	dock = "#3d4146", tree = "#3f6b32", bed = "#6b5a3e", text = "#1d1d1d", gravel = "#bdb39c",
}

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

-- A plan canvas over studs (x0..x1, z0..z1) at s px per stud, with a margin for the title.
local function canvas(x0, z0, x1, z1, s, title, sub)
	local c = { out = {}, x0 = x0, z0 = z0, s = s, top = 56 }
	c.W = math.floor((x1 - x0) * s)
	c.H = math.floor((z1 - z0) * s) + c.top
	function c.px(x) return (x - x0) * s end
	function c.pz(z) return (z - z0) * s + c.top end
	function c.add(str) table.insert(c.out, str) end
	function c.rect(xa, za, xb, zb, fill, extra)
		local x, z = math.min(xa, xb), math.min(za, zb)
		c.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', c.px(x), c.pz(z), math.abs(xb - xa) * s, math.abs(zb - za) * s, fill, extra or ""))
	end
	function c.circle(x, z, r, fill, extra)
		c.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', c.px(x), c.pz(z), r * s, fill, extra or ""))
	end
	function c.line(pts, color, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", c.px(q[1]), c.pz(q[2]))) end
		c.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" %s/>', table.concat(t, " "), color, w * s, extra or ""))
	end
	function c.text(x, z, str, size, extra)
		extra = extra or ""
		local fill = if extra:find("fill=") then "" else string.format('fill="%s" ', P.text)
		local stroke = if extra:find("stroke=") then "" else 'stroke="#ffffff" stroke-width="3" paint-order="stroke" '
		c.add(string.format('<text x="%.1f" y="%.1f" font-size="%d" text-anchor="middle" dominant-baseline="central" %s%s%s>%s</text>', c.px(x), c.pz(z), size or 12, fill, stroke, extra, esc(str)))
	end
	function c.tag(x, z, n) -- a numbered site marker
		c.add(string.format('<circle cx="%.1f" cy="%.1f" r="10" fill="#fff" stroke="#222" stroke-width="2"/><text x="%.1f" y="%.1f" font-size="10" font-weight="700" text-anchor="middle" dominant-baseline="central">%s</text>', c.px(x), c.pz(z), c.px(x), c.pz(z), esc(n)))
	end
	function c.finish(path)
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="%s"/>', c.W, c.H, c.W, c.H, c.W, c.H, P.grass)
		local t = string.format('<rect width="%d" height="%d" fill="#ffffff"/><text x="14" y="24" font-size="18" font-weight="700">%s</text><text x="14" y="44" font-size="12" fill="#444">%s</text>', c.W, c.top, esc(title), esc(sub))
		-- north arrow and a 100-stud scale bar
		local bar = 100 * s
		local tail = string.format('<g transform="translate(%d,%d)"><polygon points="0,-18 8,5 0,0 -8,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g><g transform="translate(14,%d)"><rect width="%.0f" height="7" fill="#fff" stroke="#222"/><rect width="%.0f" height="7" fill="#222"/><text x="%.0f" y="-5" font-size="11" text-anchor="end">100 studs</text></g>', c.W - 26, c.top + 28, c.H - 18, bar, bar / 2, bar)
		fs.writeFile(path, head .. t .. table.concat(c.out, "\n") .. tail .. "</svg>")
		print(path, c.W .. "x" .. c.H)
	end
	return c
end

local function tree(c, x, z) c.circle(x, z, 7, P.tree, 'fill-opacity="0.9"') end
local function lamp(c, x, z) c.circle(x, z, 1.6, "#f5c242", 'stroke="#222" stroke-width="1"') end

----------------------------------------------------------------------------------------------------
-- 7. Westbridge Commons site plan
----------------------------------------------------------------------------------------------------
do
	local c = canvas(-215, -700, 215, -290, 1.55, "Westbridge Commons — site plan (Milestone 12.3, proposed)",
		"Bridge, monument sign, lake, cycling loop, event lawn, bandstand, club plaza, Town Hall, paths, lighting")
	-- creek and banks
	c.rect(-215, -372, 215, -342, P.water)
	c.rect(-215, -376, 215, -372, P.bed) c.rect(-215, -342, 215, -338, P.bed)
	c.text(-150, -357, "Maple Creek", 12, 'font-style="italic" fill="#fff"')
	-- trail
	c.rect(-215, -329, -32, -321, P.loop) c.rect(32, -329, 215, -321, P.loop)
	c.text(-150, -314, "Maple Creek Trail", 10, 'font-style="italic"')
	-- boulevard, median, sidewalks; Gateway Drive
	c.rect(-30, -290, 30, -700, P.walk)
	c.rect(-24, -290, 24, -700, P.asphalt)
	c.rect(-3, -300, 3, -425, P.lawn) c.rect(-3, -457, 3, -690, P.lawn)
	c.rect(-215, -456, 215, -424, P.walk)
	c.rect(-215, -451, 215, -429, P.asphalt)
	c.text(150, -440, "Gateway Drive", 11, 'font-style="italic" fill="#fff" stroke="none"')
	c.text(14, -600, "Westbridge Boulevard", 11, 'font-style="italic" fill="#fff" stroke="none" transform="rotate(-90 ' .. c.px(14) .. " " .. c.pz(-600) .. ')"')
	-- bridge
	c.rect(-30, -380, 30, -334, P.stone, 'stroke="#7a6f5a" stroke-width="2"')
	c.rect(-24, -380, 24, -334, P.asphalt)
	for _, z in { -380, -357, -334 } do lamp(c, -29, z) lamp(c, 29, z) end
	c.tag(-44, -357, 1)
	c.text(-80, -390, "Westbridge Bridge (stone arch)", 10)
	-- the six relocated trees
	for _, t in { { -48, -300 }, { 48, -300 }, { -48, -322 }, { 48, -322 }, { -66, -311 }, { 66, -311 } } do tree(c, t[1], t[2]) end
	c.text(120, -300, "the six relocated trees", 10)
	-- monument sign
	c.rect(36, -392, 86, -408, P.bed)
	c.rect(43, -398, 79, -402, P.brick)
	c.text(61, -416, '"Welcome to Westbridge"', 10, 'font-weight="700"')
	c.tag(96, -400, "M")
	-- the loop
	c.line({ { -190, -515 }, { -190, -670 }, { 190, -670 }, { 190, -515 }, { -190, -515 } }, P.loop, 6)
	for _, z in { -515, -670 } do -- crossings
		for x = -24, 20, 6 do c.rect(x, z - 3, x + 3, z + 3, "#ffffff") end
	end
	for i = 0, 6 do lamp(c, -190 + i * 63, -509) lamp(c, -190 + i * 63, -676) end
	for i = 0, 2 do lamp(c, -196, -540 - i * 50) lamp(c, 196, -540 - i * 50) end
	c.text(-100, -680, "Commons Loop: 6 wide, about 1,070 round, lit", 10)
	-- Town Hall
	c.rect(-185, -466, -100, -505, P.brick, 'stroke="#5a2a20" stroke-width="2"')
	c.rect(-153, -468, -132, -489, "#7d3a2e") -- tower
	c.rect(-160, -457, -125, -466, P.stone) -- steps, facing Gateway Drive
	c.rect(-122, -458, -104, -466, P.gravel) -- ramp
	c.text(-142, -482, "Town Hall", 11, 'font-weight="700"')
	c.tag(-195, -470, 2)
	c.text(-113, -471, "ramp", 9)
	-- lake
	c.rect(-181, -534, -39, -661, P.walk) -- path round
	c.rect(-175, -540, -45, -655, P.water)
	c.rect(-115, -655, -105, -635, "#a0785a") -- deck
	for _, b in { { -178, -600 }, { -42, -600 }, { -110, -537 }, { -150, -658 } } do c.rect(b[1] - 3, b[2] - 1.5, b[1] + 3, b[2] + 1.5, "#6b4a2e") end
	c.text(-110, -590, "Commons Lake", 12, 'fill="#fff" stroke="none" font-weight="700"')
	c.text(-110, -575, "130 × 115 · path, benches, deck", 9, 'fill="#fff" stroke="none"')
	-- path: boulevard to Town Hall
	c.line({ { -142, -505 }, { -142, -528 } }, P.walk, 5) -- Town Hall to the lake path
	-- event lawn and bandstand
	c.rect(45, -520, 190, -665, P.lawn, 'stroke="' .. P.gravel .. '" stroke-width="4"')
	c.circle(112, -627, 12.5, P.timber, 'stroke="#555" stroke-width="2"')
	for _, q in { { 47, -522 }, { 188, -522 }, { 47, -663 }, { 188, -663 } } do c.rect(q[1] - 1.5, q[2] - 1.5, q[1] + 1.5, q[2] + 1.5, "#333") end
	c.text(117, -560, "Event lawn 145 × 145", 11, 'font-weight="700"')
	c.text(112, -645, "Bandstand", 10)
	c.tag(135, -627, 3)
	-- club plaza
	c.rect(40, -456, 190, -505, P.plaza)
	c.rect(100, -472, 130, -488, "#a0785a")
	for i = 0, 5 do c.rect(150 + i * 5, -462, 152 + i * 5, -470, "#444") c.rect(150 + i * 5, -490, 152 + i * 5, -498, "#444") end
	c.rect(54, -504, 70, -506, "#c0392b") -- start/finish arch
	c.text(115, -497, "Club plaza: pavilion, bike racks, fountain, start arch", 9)
	c.tag(30, -480, 4)
	-- street trees along the boulevard
	for z = -460, -690, -40 do tree(c, -36, z) tree(c, 36, z) end
	c.finish("docs/world/westbridge/7-commons-site-plan.svg")
end

----------------------------------------------------------------------------------------------------
-- 8. Commerce Park site plan
----------------------------------------------------------------------------------------------------
local BUSINESSES = {
	{ n = 5, name = "Produce distribution", col = "W", z0 = -456, z1 = -550, w = 100, d = 70, docks = 4, accent = "#3c8d40" },
	{ n = 31, name = "Wholesale food distribution", col = "W", z0 = -556, z1 = -650, w = 100, d = 70, docks = 4, accent = "#d4a017" },
	{ n = 7, name = "Catering company", col = "W", z0 = -656, z1 = -754, w = 70, d = 50, docks = 2, accent = "#7b2d42" },
	{ n = 6, name = "Commercial laundry", col = "E", z0 = -456, z1 = -550, w = 110, d = 60, docks = 3, accent = "#2e86c1" },
	{ n = 32, name = "Linen supply", col = "E", z0 = -556, z1 = -650, w = 100, d = 60, docks = 3, accent = "#1aa39a" },
	{ n = 8, name = "Event equipment rental", col = "E", z0 = -656, z1 = -754, w = 110, d = 60, docks = 3, accent = "#8e44ad" },
}
do
	local c = canvas(-605, -915, -185, -425, 1.4, "Commerce Park — site plan (Milestone 12.3, proposed)",
		"Eight businesses. Docks face the Service Road (and Commerce Way); parking on the outer side")
	c.rect(-605, -425, -185, -915, "#9fb88a")
	-- roads
	c.rect(-588, -425, -572, -915, P.asphalt) c.text(-580, -700, "Westbridge Loop", 10, 'fill="#fff" stroke="none" transform="rotate(-90 ' .. c.px(-580) .. " " .. c.pz(-700) .. ')"')
	c.rect(-408, -425, -392, -880, P.asphalt) c.text(-400, -605, "Service Road", 10, 'fill="#fff" stroke="none" transform="rotate(-90 ' .. c.px(-400) .. " " .. c.pz(-605) .. ')"')
	c.rect(-605, -456, -185, -424, P.walk) c.rect(-605, -451, -185, -429, P.asphalt) c.text(-300, -440, "Gateway Drive", 10, 'fill="#fff" stroke="none"')
	c.rect(-605, -786, -185, -754, P.walk) c.rect(-605, -781, -185, -759, P.asphalt) c.text(-300, -770, "Commerce Way", 10, 'fill="#fff" stroke="none"')
	c.rect(-605, -880, -185, -910, "#6f9a52") c.text(-480, -895, "Linear Park (buffer to the homes)", 10)
	-- truck route
	c.line({ { -580, -900 }, { -580, -440 }, { -400, -440 }, { -400, -870 } }, "#ffd54f", 2, 'stroke-dasharray="8 6"')
	local function building(b, x0, x1)
		local zc = (b.z0 + b.z1) / 2
		local zA, zB = zc - b.d / 2, zc + b.d / 2
		c.rect(x0, zA, x1, zB, P.panel, 'stroke="#555" stroke-width="1.5"')
		c.rect(x0, zA, x1, zA + 3, b.accent)
		return zA, zB, zc
	end
	for _, b in BUSINESSES do
		if b.col == "W" then
			c.rect(-572, b.z0, -552, b.z1, "#8a8a8e") -- parking
			for z = b.z0 + 4, b.z1 - 6, -9 do c.rect(-570, z, -554, z - 0.5, "#fff") end
			c.rect(-452, b.z0, -408, b.z1, "#b8b8b8") -- apron
			local x1 = -452
			local x0 = x1 - b.w
			local zA, zB, zc = building(b, x0, x1)
			for i = 1, b.docks do
				local z = zA + (b.d / (b.docks + 1)) * i
				c.rect(x1 - 1.5, z - 6, x1 + 1, z + 6, P.dock)
			end
			c.rect(x1 - 1, zB - 6, x1 + 1, zB - 2, "#f5c242") -- ground-level door
			c.text((x0 + x1) / 2, zc, b.name, 9, 'font-weight="700"')
			c.tag(x0 + 10, zA + 10, b.n)
		else
			c.rect(-392, b.z0, -348, b.z1, "#b8b8b8")
			c.rect(-238, b.z0, -205, b.z1, "#8a8a8e")
			for z = b.z0 + 4, b.z1 - 6, -9 do c.rect(-236, z, -207, z - 0.5, "#fff") end
			local x0 = -348
			local x1 = x0 + b.w
			if x1 > -238 then x1 = -238 end
			local zA, zB, zc = building(b, x0, x1)
			for i = 1, b.docks do
				local z = zA + (b.d / (b.docks + 1)) * i
				c.rect(x0 - 1, z - 6, x0 + 1.5, z + 6, P.dock)
			end
			c.rect(x0 - 1, zB - 6, x0 + 1, zB - 2, "#f5c242")
			c.text((x0 + x1) / 2, zc, b.name, 9, 'font-weight="700"')
			c.tag(x1 - 10, zA + 10, b.n)
		end
	end
	-- 9 Building supplies (south-west): store, covered lumber yard, apron from Commerce Way
	c.rect(-572, -786, -408, -824, "#b8b8b8")
	c.rect(-560, -830, -480, -875, P.panel, 'stroke="#555" stroke-width="1.5"') c.rect(-560, -830, -480, -827, "#e67e22")
	c.rect(-472, -830, -412, -870, "#d9c7a0", 'stroke="#8a6d3b" stroke-width="1.5" stroke-dasharray="4 3"')
	c.rect(-528, -831, -516, -829, P.dock) c.rect(-506, -831, -494, -829, P.dock)
	c.text(-520, -852, "Building supplies", 9, 'font-weight="700"') c.text(-442, -850, "lumber yard", 8)
	c.tag(-570, -840, 9)
	-- 10 Logistics (south-east): cross-dock, 6 docks on the north apron, 2 on the Service Road
	c.rect(-392, -786, -205, -826, "#b8b8b8")
	c.rect(-380, -826, -230, -878, P.panel, 'stroke="#555" stroke-width="1.5"') c.rect(-380, -826, -230, -829, "#c0392b")
	for i = 1, 6 do local x = -380 + 150 / 7 * i c.rect(x - 6, -827, x + 6, -825, P.dock) end
	c.rect(-381, -845, -379, -833, P.dock) c.rect(-381, -865, -379, -853, P.dock)
	c.rect(-255, -826, -230, -850, P.glass) -- glass office corner
	c.text(-305, -855, "Commercial logistics and warehousing", 9, 'font-weight="700"')
	c.tag(-220, -840, 10)
	-- legend
	c.add(string.format('<g transform="translate(%d,%d)" font-size="10"><rect width="200" height="70" fill="#fff" stroke="#999"/><rect x="8" y="8" width="12" height="6" fill="%s"/><text x="26" y="14">dock door</text><rect x="8" y="22" width="12" height="6" fill="#f5c242"/><text x="26" y="28">ground-level door (bikes, on foot)</text><rect x="8" y="36" width="12" height="6" fill="#b8b8b8"/><text x="26" y="42">loading apron (40+ deep)</text><line x1="8" y1="57" x2="20" y2="57" stroke="#ffd54f" stroke-width="3" stroke-dasharray="4 3"/><text x="26" y="60">truck route</text></g>', c.W - 210, c.H - 84, P.dock))
	c.finish("docs/world/westbridge/8-commerce-park-site-plan.svg")
end

----------------------------------------------------------------------------------------------------
-- 9. Visual direction: front views (elevations) on one sheet
----------------------------------------------------------------------------------------------------
do
	local S = 3 -- px per stud
	local out = {}
	local function add(s) table.insert(out, s) end
	local function r(x, y, w, h, fill, extra) add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', x, y, w, h, fill, extra or "")) end
	local function t(x, y, s, size, extra) add(string.format('<text x="%.1f" y="%.1f" font-size="%d" %s>%s</text>', x, y, size or 12, extra or "", esc(s))) end

	-- An industrial front: w x h studs, from ground line gy at left x; docks with roll-up doors, a
	-- glazed office corner, a brick base, ribs and the business's accent band and sign.
	local function warehouse(x, gy, b, h, opts)
		local W, H = b.w * S, h * S
		local y = gy - H
		r(x, y, W, H, opts.body or P.panel, 'stroke="#555" stroke-width="1"')
		if opts.ribs then for i = 0, b.w, 3 do add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="0.8"/>', x + i * S, y + 6, x + i * S, gy - 4 * S, P.rib)) end end
		r(x, gy - 4 * S, W, 4 * S, opts.base or P.brick) -- base
		r(x, y, W, 3 * S, b.accent) -- fascia band
		local office = 24
		r(x + W - office * S, y + 3 * S, office * S, H - 3 * S, P.glass, 'stroke="#456" stroke-width="1"')
		for i = 1, 3 do add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#456" stroke-width="1"/>', x + W - office * S + i * office * S / 4, y + 3 * S, x + W - office * S + i * office * S / 4, gy, "")) end
		add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#456" stroke-width="1"/>', x + W - office * S, gy - H / 2, x + W, gy - H / 2))
		-- docks: 12 x 14 roll-up doors raised 4 (dock height), with a dock light and a number
		local span = (b.w - office - 8)
		for i = 1, b.docks do
			local dx = x + 4 * S + (span / b.docks) * (i - 0.5) * S - 6 * S
			r(dx, gy - 18 * S, 12 * S, 14 * S, P.door)
			for k = 1, 6 do add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#777" stroke-width="0.8"/>', dx, gy - 18 * S + k * 2 * S, dx + 12 * S, gy - 18 * S + k * 2 * S)) end
			r(dx - 1, gy - 4 * S, 12 * S + 2, 4 * S, "#2b2b2b") -- dock face and bumpers
			r(dx + 5 * S, gy - 21 * S, 2 * S, 1.5 * S, "#f5c242") -- dock light
			t(dx + 6 * S, gy - 19 * S, tostring(i), 9, 'text-anchor="middle" fill="#fff"')
		end
		-- ground-level door (bikes and on foot) and the service entrance
		r(x + (b.w - office - 6) * S, gy - 8 * S, 4 * S, 8 * S, "#f5c242", 'stroke="#555"')
		-- sign over the office
		r(x + W - office * S + 2, y + 4 * S, office * S - 4, 4 * S, "#ffffff", 'stroke="' .. b.accent .. '" stroke-width="2"')
		local first, rest = b.sign:match("^(%S+)%s+(.+)$")
		t(x + W - office * S / 2, y + 5.8 * S, first or b.sign, 8, 'text-anchor="middle" font-weight="700" fill="' .. b.accent .. '"')
		if rest then t(x + W - office * S / 2, y + 7.6 * S, rest, 8, 'text-anchor="middle" font-weight="700" fill="' .. b.accent .. '"') end
		if opts.extra then opts.extra(x, gy, W, H) end
		t(x, gy + 18, b.n .. "  " .. b.name, 13, 'font-weight="700"')
		t(x, gy + 34, string.format("%d × %d × %d studs · %s", b.w, b.d, h, opts.note), 10, 'fill="#444"')
		r(x, gy + 40, 14, 8, b.accent) t(x + 20, gy + 47, "accent " .. b.accent, 9, 'fill="#444"')
	end

	local list = {
		{ b = { n = 5, name = "Produce distribution", sign = "WESTBRIDGE PRODUCE", w = 100, d = 70, docks = 4, accent = "#3c8d40" }, h = 28, o = { note = "cold store: white insulated panels, strip curtains, roof chiller", extra = function(x, gy, W, H) r(x + 20 * S, gy - H - 5 * S, 18 * S, 5 * S, "#9aa3a8") end } },
		{ b = { n = 31, name = "Wholesale food distribution", sign = "WESTBRIDGE FOODS", w = 100, d = 70, docks = 4, accent = "#d4a017" }, h = 28, o = { ribs = true, body = "#d7dbde", note = "brick base, grey ribbed cladding, painted name" } },
		{ b = { n = 7, name = "Catering company", sign = "WESTBRIDGE CATERING", w = 70, d = 50, docks = 2, accent = "#7b2d42" }, h = 22, o = { body = P.brick, base = "#7d3a2e", note = "brick, striped awning, kitchen windows, van bay", extra = function(x, gy, W, H)
			for i = 0, 7 do r(x + W - 24 * S + i * 3 * S, gy - 12 * S, 3 * S, 2.5 * S, i % 2 == 0 and "#7b2d42" or "#ffffff") end
		end } },
		{ b = { n = 9, name = "Building supplies", sign = "WESTBRIDGE BUILDING SUPPLY", w = 80, d = 45, docks = 2, accent = "#e67e22" }, h = 24, o = { body = "#c9a57a", note = "timber-clad store, canopy, covered lumber yard beside", extra = function(x, gy, W, H)
			r(x + W + 4, gy - 20 * S, 40 * S, 2 * S, "#6b5a3e") -- yard roof
			for i = 0, 3 do r(x + W + 6 + i * 13 * S, gy - 20 * S, 1.5 * S, 20 * S, "#6b5a3e") end
			for i = 0, 2 do r(x + W + 10 + i * 12 * S, gy - (3 + i) * S * 1.6, 10 * S, (3 + i) * S * 1.6, "#d9b77f", 'stroke="#8a6d3b"') end
		end } },
		{ b = { n = 6, name = "Commercial laundry", sign = "WESTBRIDGE LAUNDRY", w = 110, d = 60, docks = 3, accent = "#2e86c1" }, h = 26, o = { body = "#e8dccb", base = "#b9a58a", note = "pale brick, clerestory windows, steam vents", extra = function(x, gy, W, H)
			for i = 0, 7 do r(x + 6 * S + i * 9 * S, gy - H + 6 * S, 6 * S, 3 * S, P.glass) end
			for i = 0, 2 do r(x + 15 * S + i * 25 * S, gy - H - 6 * S, 2 * S, 6 * S, "#9aa3a8") end
		end } },
		{ b = { n = 32, name = "Linen supply", sign = "WESTBRIDGE LINEN", w = 100, d = 60, docks = 3, accent = "#1aa39a" }, h = 26, o = { body = "#e8dccb", base = "#b9a58a", note = "matching pale brick, canopy over the bays", extra = function(x, gy, W, H)
			r(x + 2 * S, gy - 22 * S, 66 * S, 2 * S, "#1aa39a")
		end } },
		{ b = { n = 8, name = "Event equipment rental", sign = "WESTBRIDGE EVENT RENTALS", w = 110, d = 60, docks = 3, accent = "#8e44ad" }, h = 28, o = { ribs = true, body = "#e3e6e8", note = "showroom windows with set tables and a marquee, bright awning", extra = function(x, gy, W, H)
			for i = 0, 5 do r(x + W - 24 * S + i * 4 * S, gy - 13 * S, 4 * S, 2.5 * S, i % 2 == 0 and "#8e44ad" or "#ffffff") end
		end } },
		{ b = { n = 10, name = "Commercial logistics and warehousing", sign = "WESTBRIDGE LOGISTICS", w = 150, d = 54, docks = 6, accent = "#c0392b" }, h = 32, o = { ribs = true, body = "#cfd4d8", note = "cross-dock, grey ribbed cladding, two-storey glass office" } },
	}

	local SHEET_W = 1560
	local CELL_W, CELL_H = 770, 32 * S + 100
	local function cell(i) -- top-left grid cells, two columns; returns x and the ground line
		local col, row = (i - 1) % 2, (i - 1) // 2
		return 30 + col * CELL_W, 110 + row * CELL_H + 36 * S
	end
	local y0 = 110
	t(20, 36, "Westbridge — visual direction (Milestone 12.3, proposed)", 22, 'font-weight="700"')
	t(20, 62, "Front views to scale (" .. S .. " px per stud). Commerce Park shares one kit: brick base, panel or ribbed cladding, glazed office corner, 12 × 14 roll-up docks at dock height, a ground-level door for bikes; one accent colour per business.", 12, 'fill="#444"')
	t(20, 82, "The Commons shares a civic palette: red brick, limestone, white timber, dark shingle. Same warm afternoon light as Maplewood; the approved tree set only.", 12, 'fill="#444"')
	local _ = y0
	for i, e in list do
		local x, gy = cell(i)
		warehouse(x, gy, e.b, e.h, e.o)
	end
	-- civic: Town Hall, bandstand, monument, bridge (taller cells: the tower reaches 60)
	local civicTop = 110 + 4 * CELL_H
	local function civic(i) return 30 + ((i - 1) % 2) * CELL_W, civicTop + ((i - 1) // 2) * (62 * S + 100) + 62 * S end
	local cx, gy = civic(1)
	do -- Town Hall 85 wide x 34, tower to 60
		local W, H = 85 * S, 34 * S
		r(cx, gy - H, W, H, P.brick, 'stroke="#5a2a20"')
		r(cx, gy - H, W, 2.5 * S, P.stone) r(cx, gy - 16 * S, W, 1.2 * S, P.stone) r(cx, gy - 3 * S, W, 3 * S, P.stone)
		for row = 0, 1 do for i = 0, 7 do if i < 3 or i > 4 then r(cx + 5 * S + i * 10 * S, gy - (12 + row * 16) * S, 5 * S, 8 * S, P.glass, 'stroke="' .. P.stone .. '" stroke-width="2"') end end end
		-- portico: 4 columns and a pediment
		local px0 = cx + 29 * S
		for i = 0, 3 do r(px0 + i * 8 * S, gy - 20 * S, 2.4 * S, 17 * S, P.stone) end
		add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s" stroke="#999"/>', px0 - 2 * S, gy - 20 * S, px0 + 28 * S, gy - 20 * S, px0 + 13 * S, gy - 27 * S, P.stone))
		r(px0 + 9 * S, gy - 12 * S, 7 * S, 9 * S, "#5a3a2a")
		-- tower
		local tx = cx + 34 * S
		r(tx, gy - 52 * S, 17 * S, 18 * S, P.brick, 'stroke="#5a2a20"')
		add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#fff" stroke="#333"/>', tx + 8.5 * S, gy - 44 * S, 5 * S))
		add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>', tx - 1 * S, gy - 52 * S, tx + 18 * S, gy - 52 * S, tx + 8.5 * S, gy - 60 * S, P.shingle))
		-- ramp beside the steps
		add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>', cx + 62 * S, gy, cx + 80 * S, gy, cx + 62 * S, gy - 3 * S, P.gravel))
		t(cx, gy + 18, "2  Town Hall", 13, 'font-weight="700"')
		t(cx, gy + 34, "85 × 40 × 34, tower to 60 · faces Gateway Drive · red brick, limestone trim, columned porch, clock tower, steps and a ramp", 10, 'fill="#444"')
		cx, gy = civic(2)
	end
	do -- bandstand 25 wide, 22 high
		local W = 25 * S
		r(cx, gy - 3 * S, W, 3 * S, P.stone)
		for i = 0, 4 do r(cx + i * 6 * S, gy - 14 * S, 1.2 * S, 11 * S, P.timber, 'stroke="#999"') end
		r(cx, gy - 7 * S, W, 0.8 * S, P.timber, 'stroke="#999"')
		add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>', cx - 2 * S, gy - 14 * S, cx + W + 2 * S, gy - 14 * S, cx + W / 2, gy - 20 * S, P.shingle))
		r(cx + W / 2 - 1.5 * S, gy - 22 * S, 3 * S, 2.5 * S, P.timber, 'stroke="#999"')
		t(cx, gy + 18, "3  Bandstand", 13, 'font-weight="700"')
		t(cx, gy + 34, "25 across, 22 high · white timber, shingle roof, cupola", 10, 'fill="#444"')
		cx, gy = civic(3)
	end
	do -- monument 36 x 9
		local W = 36 * S
		add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#6a8f4a"/>', cx + W / 2, gy, W / 2 + 8 * S, 3 * S))
		r(cx, gy - 9 * S, W, 9 * S, P.brick, 'stroke="#5a2a20"')
		r(cx - 1 * S, gy - 10 * S, W + 2 * S, 1.5 * S, P.stone)
		r(cx + 3 * S, gy - 7.5 * S, W - 6 * S, 5 * S, P.stone)
		t(cx + W / 2, gy - 4.3 * S, "WELCOME TO WESTBRIDGE", 12, 'text-anchor="middle" font-weight="700" fill="#2d2d2d"')
		t(cx, gy + 18, "Monument sign", 13, 'font-weight="700"')
		t(cx, gy + 34, "36 × 9 × 4 · brick, limestone panel, raised metal letters, lit at night", 10, 'fill="#444"')
		cx, gy = civic(4)
	end
	do -- bridge elevation 60 long (deck x ±30), arch over the creek
		local W = 60 * S
		r(cx, gy - 6 * S, W, 3 * S, P.stone, 'stroke="#7a6f5a"')
		r(cx, gy - 9 * S, W, 3 * S, P.stone, 'stroke="#7a6f5a"')
		add(string.format('<path d="M %.1f %.1f Q %.1f %.1f %.1f %.1f" fill="%s"/>', cx + 15 * S, gy, cx + 30 * S, gy - 9 * S, cx + 45 * S, gy, P.water))
		for _, q in { 0, 30, 60 } do r(cx + q * S - 0.6 * S, gy - 17 * S, 1.2 * S, 8 * S, "#333") add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#f5c242"/>', cx + q * S, gy - 17 * S, 1.2 * S)) end
		t(cx, gy + 18, "1  Westbridge Bridge", 13, 'font-weight="700"')
		t(cx, gy + 34, "stone-faced arch, low parapets, lamps at the ends and middle", 10, 'fill="#444"')
	end
	-- palette
	local py = gy + 70
	t(20, py, "Palette", 14, 'font-weight="700"')
	local sw = { { "brick", P.brick }, { "limestone", P.stone }, { "white timber", P.timber }, { "shingle", P.shingle }, { "panel", P.panel }, { "ribbed cladding", P.rib }, { "glass", P.glass }, { "dock doors", P.door } }
	for i, s in sw do
		r(20 + (i - 1) * 140, py + 12, 30, 20, s[2], 'stroke="#999"')
		t(56 + (i - 1) * 140, py + 27, s[1], 11)
	end
	local H = math.floor(py + 50)
	fs.writeFile("docs/world/westbridge/9-visual-direction.svg", string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#fbfaf7"/><rect x="0" y="0" width="%d" height="%d" fill="#e6eef5" opacity="0"/>', SHEET_W, H, SHEET_W, H, SHEET_W, H, SHEET_W, H) .. table.concat(out, "\n") .. "</svg>")
	print("docs/world/westbridge/9-visual-direction.svg", SHEET_W .. "x" .. H)
end
