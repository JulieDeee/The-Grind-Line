--!nocheck
-- (FOR APPROVAL, Milestone 12.4) Motor Row: architectural concepts for the seven businesses. One street
-- elevation each, all at the same scale (5.2 pixels per stud; 1 stud is about 1 ft), with the
-- building sizes from MOTOR_ROW_PLAN.md and the site plan (picture 22). Each has its own architecture,
-- colours, signs and planting; the three dealerships are deliberately unlike each other.
-- No prices are shown: none are approved (the price boards read --.--).
-- Planning only: nothing in the game reads this, nothing is built.
--   lune run tools/westbridge-plan/motor-row-concepts
-- Writes docs/world/westbridge/23-motor-row-concepts.svg.
local fs = require("@lune/fs")

local W, H = 1760, 1640
local SC = 5.2 -- pixels per stud
local FS = SC / 2.7 -- lettering sizes below are given at 2.7 pixels per stud and scale with the drawing
local PW, PH = 850, 380 -- a panel
local EH = 205 -- the elevation's height in a panel
local out = {}
local function add(s) table.insert(out, s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function text(x, y, s, size, extra)
	add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %s>%s</text>', x, y, tostring(size), extra or 'fill="#1d1d1d"', esc(s)))
end

-- An elevation: u along the front (studs, from the left), h up from the ground (studs)
local function elevation(ox, gy)
	local E = {}
	local function X(u) return ox + u * SC end
	local function Y(h) return gy - h * SC end
	E.X, E.Y = X, Y
	function E.rect(u0, h0, u1, h1, fill, extra)
		add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', X(math.min(u0, u1)), Y(math.max(h0, h1)), math.abs(u1 - u0) * SC, math.abs(h1 - h0) * SC, fill, extra or ""))
	end
	function E.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function E.line(pts, stroke, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" %s/>', table.concat(t, " "), stroke, w, extra or ""))
	end
	function E.text(u, h, s, size, extra)
		add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" %s>%s</text>', X(u), Y(h), size * FS, extra or 'fill="#1d1d1d"', esc(s)))
	end
	function E.circle(u, h, r, fill, extra)
		add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(u), Y(h), r * SC, fill, extra or ""))
	end
	function E.ellipse(u, h, ru, rh, fill, extra)
		add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s" %s/>', X(u), Y(h), ru * SC, rh * SC, fill, extra or ""))
	end
	-- glazing with mullions
	function E.glass(u0, h0, u1, h1, step, frame)
		E.rect(u0, h0, u1, h1, "#A9C3D1", string.format('stroke="%s" stroke-width="1.6"', frame or "#2f3236"))
		local n = math.max(1, math.floor((u1 - u0) / (step or 5) + 0.5))
		for k = 1, n - 1 do
			local u = u0 + (u1 - u0) * k / n
			E.line({ { u, h0 }, { u, h1 } }, frame or "#2f3236", 1.4)
		end
		E.poly({ { u0 + 0.6, h1 - 0.6 }, { u0 + 3.5, h1 - 0.6 }, { u0 + 0.6, h1 - 3.5 } }, "#ffffff", 'fill-opacity="0.35"')
	end
	-- a roll-up or sectional door
	function E.door(u0, u1, hgt, fill, lines)
		local n = lines or math.floor(hgt / 1.5)
		E.rect(u0, 0, u1, hgt, fill or "#8C9196", 'stroke="#3a3d41" stroke-width="1.2"')
		for k = 1, n do
			local h = hgt * k / (n + 1)
			E.line({ { u0, h }, { u1, h } }, "#5d6166", 0.8)
		end
	end
	-- planting
	function E.tree(u, hgt, r, col, trunk)
		E.rect(u - 0.4, 0, u + 0.4, hgt - r, trunk or "#6B4F35")
		E.circle(u, hgt - r * 0.8, r, col or "#4F7A3B", 'fill-opacity="0.92"')
		E.circle(u - r * 0.35, hgt - r * 0.45, r * 0.6, col or "#4F7A3B", 'fill-opacity="0.75"')
		E.circle(u + r * 0.4, hgt - r * 0.5, r * 0.55, "#ffffff", 'fill-opacity="0.08"')
	end
	function E.conifer(u, hgt, wdt, col)
		E.poly({ { u - wdt / 2, 0.3 }, { u, hgt }, { u + wdt / 2, 0.3 } }, col or "#2F5A33")
	end
	function E.grass(u, hgt, col)
		for k = -3, 3 do E.line({ { u, 0 }, { u + k * 0.45, hgt - math.abs(k) * 0.25 } }, col or "#A69A62", 1.3) end
	end
	function E.shrub(u0, u1, hgt, col)
		local n = math.max(1, math.floor((u1 - u0) / (hgt * 1.4)))
		for k = 0, n - 1 do
			E.ellipse(u0 + (u1 - u0) * (k + 0.5) / n, hgt / 2, (u1 - u0) / n / 2, hgt / 2, col or "#4F7A3B")
		end
	end
	function E.flowers(u0, u1, cols)
		for k = 0, math.floor((u1 - u0) / 1.2) do
			E.circle(u0 + k * 1.2, 0.6 + (k % 2) * 0.4, 0.45, cols[k % #cols + 1])
		end
	end
	-- people and vehicles (side views) for scale
	function E.person(u, col)
		E.circle(u, 5.6, 0.45, "#3b3b3b")
		E.rect(u - 0.55, 2.6, u + 0.55, 5.1, col or "#3b5b7a", 'rx="2"')
		E.rect(u - 0.45, 0, u - 0.05, 2.7, "#2f3236")
		E.rect(u + 0.05, 0, u + 0.45, 2.7, "#2f3236")
	end
	function E.car(u, len, col, hgt)
		hgt = hgt or 4.7
		E.poly({ { u, 1 }, { u, hgt * 0.55 }, { u + len * 0.2, hgt * 0.62 }, { u + len * 0.32, hgt }, { u + len * 0.72, hgt }, { u + len * 0.86, hgt * 0.62 }, { u + len, hgt * 0.55 }, { u + len, 1 } }, col or "#C9CDD2", 'stroke="#2f3236" stroke-width="1"')
		E.poly({ { u + len * 0.35, hgt * 0.95 }, { u + len * 0.7, hgt * 0.95 }, { u + len * 0.8, hgt * 0.65 }, { u + len * 0.27, hgt * 0.65 } }, "#7F99AA")
		for _, f in { 0.2, 0.78 } do E.circle(u + len * f, 1.1, 1.1, "#222") end
	end
	function E.pickup(u, len, col, hgt)
		hgt = hgt or 6.4
		E.poly({ { u, 1.3 }, { u, hgt * 0.6 }, { u + len * 0.15, hgt * 0.62 }, { u + len * 0.22, hgt }, { u + len * 0.46, hgt }, { u + len * 0.5, hgt * 0.62 }, { u + len, hgt * 0.62 }, { u + len, 1.3 } }, col or "#ffffff", 'stroke="#2f3236" stroke-width="1"')
		E.poly({ { u + len * 0.24, hgt * 0.95 }, { u + len * 0.44, hgt * 0.95 }, { u + len * 0.44, hgt * 0.66 }, { u + len * 0.19, hgt * 0.66 } }, "#7F99AA")
		for _, f in { 0.18, 0.78 } do E.circle(u + len * f, 1.4, 1.4, "#222") end
	end
	function E.cab(u, col)
		E.poly({ { u, 2.2 }, { u, 6.5 }, { u + 1.5, 9.5 }, { u + 6.6, 9.5 }, { u + 6.6, 2.2 } }, col, 'stroke="#2f3236" stroke-width="1"')
		E.poly({ { u + 1.2, 8.8 }, { u + 5.8, 8.8 }, { u + 5.8, 6.4 }, { u + 0.5, 6.4 } }, "#7F99AA")
	end
	function E.boxTruck(u, len, col, band)
		E.rect(u + 7, 2.2, u + len, 12, col or "#ffffff", 'stroke="#2f3236" stroke-width="1"')
		E.cab(u, col or "#ffffff")
		if band then E.rect(u + 7, 6, u + len, 8, band) end
		for _, f in { 3.4, len - 6, len - 3 } do E.circle(u + f, 1.6, 1.6, "#222") end
	end
	function E.towTruck(u, col)
		E.cab(u, col)
		E.poly({ { u + 7, 3.4 }, { u + 30, 3.4 }, { u + 30, 4.6 }, { u + 7.5, 5.4 } }, "#3a3d41")
		E.car(u + 11, 15, "#8A8F96", 4.4)
		for _, f in { 3.4, 21, 25 } do E.circle(u + f, 1.6, 1.6, "#222") end
	end
	function E.ground(u0, u1, col)
		E.rect(u0, -3, u1, 0, col or "#B9BCC0")
		E.line({ { u0, 0 }, { u1, 0 } }, "#555", 1.2)
	end
	return E
end

-- A panel: the frame, its number and name, a one-line idea and its colours; returns the elevation
local function panel(col, row, n, name, idea, colours)
	local x, y = 20 + col * (PW + 20), 86 + row * (PH + 12)
	add(string.format('<rect x="%d" y="%d" width="%d" height="%d" rx="6" fill="#ffffff" stroke="#c9ccd0" stroke-width="1.2"/>', x, y, PW, PH))
	add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="#EAF0F4"/>', x + 1, y + 52, PW - 2, EH))
	add(string.format('<circle cx="%d" cy="%d" r="12" fill="#B8282E"/><text x="%d" y="%d" font-size="12" text-anchor="middle" dominant-baseline="central" fill="#fff" font-weight="800">%s</text>', x + 22, y + 24, x + 22, y + 24, n))
	text(x + 42, y + 29, name, 17, 'fill="#1d1d1d" font-weight="800"')
	text(x + 14, y + 45, idea, 11.5, 'fill="#555" font-style="italic"')
	for k, c in colours do
		add(string.format('<rect x="%d" y="%d" width="24" height="15" rx="2" fill="%s" stroke="#888" stroke-width="0.6"/>', x + PW - 14 - (#colours - k + 1) * 28, y + 16, c))
	end
	return x, y, elevation(x + 22, y + 52 + EH - 16)
end
-- Notes: two columns under the elevation
local function notes(x, y, list)
	for k, item in list do
		local cx = x + 14 + ((k - 1) % 2) * (PW / 2)
		local yy = y + 52 + EH + 20 + math.floor((k - 1) / 2) * 52
		text(cx, yy, item[1], 12, 'fill="#1d1d1d" font-weight="700"')
		for j, l in item[2] do text(cx, yy + j * 14.5, l, 11.5, 'fill="#333"') end
	end
end

------------------------------------------------------------------------------------------------
-- 1. Economy Motors: bright, friendly, good value
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(0, 0, "1", "Economy Motors", "Bright, friendly and good value: a cheerful pavilion and a busy lot", { "#F5F1E8", "#E8762B", "#1F3A5F", "#A7ADB3" })
	E.ground(-4, 155)
	-- pylon sign
	E.rect(3.4, 0, 4.8, 22, "#1F3A5F")
	E.rect(-2, 14, 10.2, 27, "#1F3A5F", 'rx="2"')
	E.rect(-1.3, 19.8, 9.5, 26.3, "#E8762B")
	E.text(4.1, 24.4, "ECONOMY", 5.6, 'fill="#ffffff" font-weight="900"')
	E.text(4.1, 21.6, "MOTORS", 5.6, 'fill="#ffffff" font-weight="900"')
	E.text(4.1, 17, "new & used", 4.6, 'fill="#ffffff"')
	-- sales pavilion (32 wide): stucco, an orange fascia, a big storefront
	E.rect(14, 0, 46, 14, "#F5F1E8", 'stroke="#c8c0ae" stroke-width="1"')
	E.rect(13, 11, 47, 15.5, "#E8762B")
	E.text(30, 13.2, "ECONOMY MOTORS", 7.6, 'fill="#1F3A5F" font-weight="900"')
	E.glass(16, 0.5, 44, 9.5, 5, "#1F3A5F")
	E.poly({ { 26, 10 }, { 34, 10 }, { 35.5, 8.6 }, { 24.5, 8.6 } }, "#E8762B")
	-- prep garage (32 wide): light ribbed metal, 2 doors
	E.rect(50, 0, 82, 16, "#C9CED3", 'stroke="#8e959c" stroke-width="1"')
	for u = 51, 81, 1.5 do E.line({ { u, 0 }, { u, 16 } }, "#b3b9bf", 0.7) end
	E.door(53, 64, 11, "#E7E9EB")
	E.door(68, 79, 11, "#E7E9EB")
	E.text(66, 13.6, "PREP & DETAIL", 6.2, 'fill="#1F3A5F" font-weight="800"')
	-- pennant line and light poles, cars on show
	for _, u in { 88, 120, 152 } do
		E.rect(u - 0.3, 0, u + 0.3, 20, "#5c6166")
		E.rect(u - 1.5, 19.6, u + 1.5, 20.4, "#5c6166")
	end
	for k = 0, 21 do
		local u = 88 + k * 2.9
		local sag = 18.5 - math.abs(k - 10.5) * 0.07
		E.poly({ { u, sag }, { u + 2, sag }, { u + 1, sag - 1.7 } }, if k % 2 == 0 then "#E8762B" else "#1F3A5F")
	end
	E.car(85, 15, "#B8282E")
	E.car(102, 15, "#F4F4F2")
	E.car(119, 15, "#2F5D8C")
	E.pickup(136, 17, "#8A8F96", 6)
	E.flowers(14, 46, { "#F2A33A", "#F2C230", "#E8762B" })
	E.shrub(50, 82, 2.2, "#5E8C46")
	E.person(48, "#E8762B")
	notes(x, y, {
		{ "Architecture", { "A single-storey stucco pavilion (32 × 24) with a wide storefront and", "an orange fascia; a ribbed-metal prep garage with 2 bays beside it" } },
		{ "Signs", { "A navy pylon with an orange panel; orange and navy pennants over", "the lot; bold, friendly lettering" } },
		{ "Planting", { "Colourful seasonal beds (marigolds, rudbeckia) and low clipped", "shrubs, kept low so every car on show can be seen" } },
		{ "Lot", { "About 13 cars on show in two rows; 8 customer spaces;", "the driveway on Gateway Drive" } },
	})
end

------------------------------------------------------------------------------------------------
-- 2. Premier Automotive: a glass pavilion
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(1, 0, "2", "Premier Automotive", "Quiet luxury: a glass pavilion under a floating white roof", { "#2B2D31", "#D9CBB0", "#C9CDD2", "#FFFFFF" })
	E.ground(-4, 155)
	-- monument sign: a low black granite slab
	E.rect(-2, 0, 18, 5.2, "#2B2D31")
	E.text(8, 3.4, "PREMIER", 6.2, 'fill="#ffffff" font-weight="300" letter-spacing="2"')
	E.text(8, 1.5, "AUTOMOTIVE", 4.2, 'fill="#C9CDD2" letter-spacing="1.5"')
	E.grass(-3, 3.2, "#B9AE7A")
	E.grass(19.5, 3.2, "#B9AE7A")
	-- showroom 67 wide, 22 high: a travertine end wall and full-height glass in a dark frame
	E.rect(22, 0, 38, 21, "#D9CBB0")
	for h = 3, 20, 3 do E.line({ { 22, h }, { 38, h } }, "#c9b99b", 0.8) end
	E.text(30, 15.5, "PREMIER", 6.8, 'fill="#7d8086" font-weight="300" letter-spacing="1"')
	E.glass(38, 0, 89, 21, 6, "#2B2D31")
	-- the turntable podium and two cars inside
	E.ellipse(62, 0.8, 10, 0.9, "#E9E6E1", 'opacity="0.75"')
	E.car(54, 16, "#5b5f66", 4.6)
	E.car(74, 14, "#d9d9d6", 4.3)
	-- the floating roof blade
	E.rect(18, 21, 93, 23, "#FFFFFF", 'stroke="#b5b8bc" stroke-width="1"')
	E.rect(39, 21, 88, 21.6, "#2B2D31")
	-- planting: ornamental grasses, clipped yew, red Japanese maples
	E.shrub(38, 89, 1.6, "#2F4F2F")
	E.tree(98, 16, 5, "#9E2A2B", "#4a3a2e")
	E.tree(140, 18, 6, "#9E2A2B", "#4a3a2e")
	for _, u in { 92, 106, 112, 118, 124, 132, 148, 153 } do E.grass(u, 3.4, "#B9AE7A") end
	E.car(108, 16, "#2B2D31", 4.6)
	E.person(50, "#2B2D31")
	notes(x, y, {
		{ "Architecture", { "A 67-wide glass showroom under a thin white roof blade that floats", "past the glass; a travertine wall at one end" } },
		{ "Signs", { "A low black granite monument with fine white lettering; quiet", "lettering on the stone. No pylon, no flags" } },
		{ "Planting", { "Ornamental grasses, a clipped yew hedge and red Japanese maples;", "soft uplighting on the stone at night" } },
		{ "Lot", { "A paved display plaza with a turntable podium; a display row on", "Gateway Drive; 6 customer spaces (one accessible)" } },
	})
end

------------------------------------------------------------------------------------------------
-- 3. Westbridge Commercial Motors: industrial and robust
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(0, 1, "3", "Westbridge Commercial Motors", "Built for work: navy steel, a brick sales office and a big truck shop", { "#1F3A5F", "#F2C230", "#8E4B32", "#B7BCC1" })
	E.ground(-4, 155)
	-- sales showroom (44 wide): brick with a glazed corner, navy fascia
	E.rect(0, 0, 44, 17, "#8E4B32")
	for h = 1.5, 16, 1.5 do E.line({ { 0, h }, { 44, h } }, "#7a3f2a", 0.5) end
	E.glass(24, 0.5, 44, 13, 5, "#1F3A5F")
	E.glass(3, 4, 20, 12, 6, "#1F3A5F")
	E.rect(-0.5, 14, 44.5, 18, "#1F3A5F")
	E.text(22, 16, "WESTBRIDGE COMMERCIAL MOTORS", 5.8, 'fill="#ffffff" font-weight="800"')
	-- truck service building (49 wide, 24 high): navy ribbed steel on a block base, 3 doors 14 wide
	E.rect(47, 0, 96, 24, "#1F3A5F")
	for u = 47.75, 96, 1.5 do E.line({ { u, 4 }, { u, 24 } }, "#2b4b73", 0.8) end
	E.rect(47, 0, 96, 4, "#A7ADB3")
	for k, u in { 48.5, 64.5, 80.5 } do
		E.door(u, u + 14, 16, "#C9CED3")
		E.text(u + 7, 17.9, "BAY " .. k, 5.5, 'fill="#ffffff" font-weight="800"')
		if k == 3 then E.text(u + 7, 19.9, "LIGHT DUTY", 4, 'fill="#F2C230" font-weight="800"') end
		for _, b in { u - 0.75, u + 14.75 } do E.rect(b - 0.4, 0, b + 0.4, 3.5, "#F2C230") end
	end
	E.rect(47, 21.3, 96, 22.5, "#F2C230")
	-- pylon with a truck silhouette
	E.rect(103, 0, 104.6, 26, "#1F3A5F")
	E.rect(97, 18, 110.6, 32, "#1F3A5F", 'rx="1.5"')
	E.text(103.8, 30, "COMMERCIAL", 5, 'fill="#ffffff" font-weight="900"')
	E.text(103.8, 27.6, "MOTORS", 5, 'fill="#F2C230" font-weight="900"')
	E.poly({ { 99.5, 20 }, { 99.5, 24.6 }, { 105, 24.6 }, { 105, 23.2 }, { 107, 23.2 }, { 108, 21.6 }, { 108, 20 } }, "#ffffff")
	E.circle(101, 20, 0.8, "#1F3A5F")
	E.circle(106.5, 20, 0.8, "#1F3A5F")
	-- on show in front: a box truck and a pickup; river-rock bed, grasses, honey locusts
	E.boxTruck(114, 30.8, "#ffffff", "#1F3A5F")
	E.rect(-3, 0, 47, 0.8, "#9a9a92")
	for _, u in { 2, 8, 14, 20 } do E.grass(u, 3.2) end
	E.tree(150, 24, 5.5, "#7FA35A")
	E.person(30, "#F2C230")
	notes(x, y, {
		{ "Architecture", { "A navy ribbed-steel truck shop (49 × 46) on a block base: 3 doors", "14 wide, two truck bays and a light-duty bay; a brick sales office" } },
		{ "Signs", { "A tall navy pylon with a truck silhouette; bay numbers over the", "doors; safety-yellow bollards and trim" } },
		{ "Planting", { "Hard-wearing: river-rock beds, ornamental grasses and airy honey", "locusts that don't hide the vehicles" } },
		{ "On show (one of each)", { "Pickup, HD pickup, utility truck, courier van, cargo van, box and", "refrigerated box trucks, day cab, sleeper, a 28-ft pup trailer" } },
	})
end

------------------------------------------------------------------------------------------------
-- 4. Westbridge Auto Service: a traditional garage
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(1, 1, "4", "Westbridge Auto Service", "The trusted local garage: red brick, cream trim, arched bays", { "#9C4A35", "#F1E6CF", "#2F4F3A", "#3a3d41" })
	E.ground(-4, 155)
	-- 54 wide, 18 high, a stepped parapet over the middle
	E.rect(0, 0, 54, 18, "#9C4A35")
	for h = 1, 18, 1 do E.line({ { 0, h }, { 54, h } }, "#8a3f2c", 0.45) end
	E.poly({ { 15, 18 }, { 15, 20.5 }, { 20, 20.5 }, { 20, 22.8 }, { 34, 22.8 }, { 34, 20.5 }, { 39, 20.5 }, { 39, 18 } }, "#9C4A35")
	E.rect(-0.4, 17.6, 54.4, 18.4, "#F1E6CF")
	E.rect(8, 14.2, 46, 17, "#2F4F3A", 'stroke="#F1E6CF" stroke-width="1.2"')
	E.text(27, 15.6, "WESTBRIDGE AUTO SERVICE", 6.2, 'fill="#F1E6CF" font-family="Georgia, serif" font-weight="700"')
	E.circle(27, 20.6, 1.4, "#F1E6CF", 'stroke="#2F4F3A" stroke-width="1.2"')
	E.line({ { 27, 20.6 }, { 27, 21.6 } }, "#2F4F3A", 1.2)
	E.line({ { 27, 20.6 }, { 27.7, 20.6 } }, "#2F4F3A", 1.2)
	-- the office (left) and 5 arched bays
	E.glass(0.8, 2, 7.2, 10, 3, "#2F4F3A")
	for k = 0, 4 do
		local u = 9 + k * 9
		E.door(u, u + 7.2, 10, "#2F4F3A", 5)
		E.glass(u + 0.6, 7.2, u + 6.6, 9.3, 3, "#2F4F3A")
		add(string.format('<path d="M %.1f %.1f Q %.1f %.1f %.1f %.1f" fill="none" stroke="#F1E6CF" stroke-width="5"/>', E.X(u - 0.4), E.Y(10.4), E.X(u + 3.6), E.Y(12.6), E.X(u + 7.6), E.Y(10.4)))
	end
	-- the blade sign
	E.rect(54.2, 8, 61, 15, "#2F4F3A", 'stroke="#F1E6CF" stroke-width="1.2"')
	E.text(57.6, 11.5, "SERVICE", 3.6, 'fill="#F1E6CF" font-weight="700"')
	-- a street maple, cars waiting in the yard, a hedge
	E.tree(68, 26, 7, "#3F6B32")
	E.car(78, 15, "#2F5D8C")
	E.car(96, 15, "#C9CDD2")
	E.pickup(114, 19, "#5B7F5E", 6.2)
	E.shrub(136, 155, 3.4, "#3F6B32")
	E.person(8.2, "#2F4F3A")
	notes(x, y, {
		{ "Architecture", { "Red brick with cream trim (54 × 53), a stepped parapet and arched", "cream heads over 5 green bay doors with glazed panels" } },
		{ "Signs", { "A classic serif name on a green band, a round clock and a projecting", "SERVICE blade sign" } },
		{ "Planting", { "Brick-edged planters with clipped boxwood; a red maple on", "Commerce Way; a tidy hedge to the next lot" } },
		{ "Lot", { "6 customer spaces; a yard for cars waiting and finished;", "the driveway on Commerce Way" } },
	})
end

------------------------------------------------------------------------------------------------
-- 5. Precision Auto Spa: clean, modern, water
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(0, 2, "5", "Precision Auto Spa", "Clean and fresh: white curves, teal glass and a glowing wash tunnel", { "#FFFFFF", "#1AA3A3", "#DDE3E6", "#2F3236" })
	E.ground(-4, 155)
	-- the detailing building (56 long) with a curved roof
	E.rect(0, 0, 56, 15, "#FFFFFF", 'stroke="#c8d0d4" stroke-width="1"')
	add(string.format('<path d="M %.1f %.1f Q %.1f %.1f %.1f %.1f Z" fill="#FFFFFF" stroke="#c8d0d4" stroke-width="1"/>', E.X(-2), E.Y(15), E.X(28), E.Y(23), E.X(58), E.Y(15)))
	E.rect(0, 11.5, 56, 13.3, "#1AA3A3")
	for k = 0, 2 do
		local u = 4 + k * 17
		E.glass(u, 0, u + 11, 10.5, 2.75, "#2F3236")
	end
	E.text(29, 17.2, "PRECISION AUTO SPA", 8, 'fill="#1AA3A3" font-weight="800" letter-spacing="1"')
	E.poly({ { 7.4, 17.2 }, { 8.6, 19.6 }, { 9.8, 17.2 } }, "#1AA3A3")
	E.circle(8.6, 17.2, 1.2, "#1AA3A3")
	-- the wash tunnel's entrance arch (16 wide), lit blue
	E.rect(62, 0, 80, 14, "#EEF3F5", 'stroke="#c8d0d4" stroke-width="1"')
	local arch = string.format("M %.1f %.1f L %.1f %.1f Q %.1f %.1f %.1f %.1f L %.1f %.1f", E.X(64), E.Y(0), E.X(64), E.Y(9), E.X(71), E.Y(14), E.X(78), E.Y(9), E.X(78), E.Y(0))
	add(string.format('<path d="%s Z" fill="#164a5c"/>', arch))
	add(string.format('<path d="%s" fill="none" stroke="#4FD3E8" stroke-width="4"/>', arch))
	E.text(71, 15.6, "EXPRESS WASH", 5.2, 'fill="#1AA3A3" font-weight="800"')
	-- the pay lane canopy
	E.rect(86, 0, 86.6, 10, "#2F3236")
	E.poly({ { 83, 10 }, { 99, 11.5 }, { 99, 12.3 }, { 83, 10.8 } }, "#1AA3A3")
	E.rect(88, 0, 91, 5, "#2F3236")
	E.car(100, 15, "#F4F4F2")
	-- white gravel, blue fescue and white birches
	E.rect(-3, 0, 60, 0.7, "#EDEDE8")
	for u = -2, 58, 3 do E.circle(u, 0.9, 0.7, "#7FA5B5") end
	E.tree(126, 22, 4.5, "#8DB36A", "#EDEDE8")
	E.tree(138, 20, 4, "#8DB36A", "#EDEDE8")
	E.tree(149, 23, 4.5, "#8DB36A", "#EDEDE8")
	E.person(59, "#1AA3A3")
	notes(x, y, {
		{ "Architecture", { "A white detailing studio (36 × 56, 3 bays) under a curved roof with a", "teal glass band; the wash tunnel's entrance arch lit blue" } },
		{ "Signs", { "Rounded teal lettering with a water-drop mark; EXPRESS WASH over", "the tunnel; a teal pay-lane canopy" } },
		{ "Planting", { "White gravel, blue fescue and a grove of white-barked birches on", "the corner" } },
		{ "Lot", { "2 pay lanes, the express tunnel (16 × 66), vacuum bays;", "in and out side by side on the Loop" } },
	})
end

------------------------------------------------------------------------------------------------
-- 6. Motor Row Collision & Recovery: a working body shop
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(1, 2, "6", "Motor Row Collision & Recovery", "Tough and capable: concrete panels, a signal-red stripe, a tow yard", { "#B7B2A8", "#C8102E", "#1d1d1d", "#E0A020" })
	E.ground(-4, 155)
	-- tilt-up concrete, 54 wide, 22 high
	E.rect(0, 0, 54, 22, "#B7B2A8")
	for u = 9, 54, 9 do E.line({ { u, 0 }, { u, 22 } }, "#9c978e", 1) end
	E.rect(0, 15, 54, 16.6, "#C8102E")
	E.rect(0, 17.6, 54, 21, "#1d1d1d")
	E.text(33, 19.3, "MOTOR ROW COLLISION & RECOVERY", 5.8, 'fill="#ffffff" font-weight="800"')
	-- the paint booth's stack
	E.rect(46, 22, 48, 30, "#8C9196")
	E.rect(45.3, 30, 48.7, 31, "#5d6166")
	-- 3 repair bays and the paint booth's door
	for k = 0, 2 do E.door(14 + k * 10.8, 23.8 + k * 10.8, 12, "#8C9196") end
	E.rect(46.4, 0, 53.4, 12, "#5d6166", 'stroke="#3a3d41" stroke-width="1.2"')
	E.text(49.9, 6, "PAINT", 4, 'fill="#ffffff" font-weight="800"')
	-- the reception and office (refined 2026-12-17): a two-storey glass box standing 6 in front of
	-- the panels, its shadow on the wall beside it; a black cap with the red line, a cantilevered
	-- canopy over the glass doors
	E.poly({ { 12.5, 0 }, { 12.5, 21.6 }, { 13.7, 20.4 }, { 13.7, 0 } }, "#000000", 'fill-opacity="0.22"')
	E.rect(0, 0, 12.5, 21.6, "#1d1d1d")
	E.glass(0.7, 0.4, 11.8, 17, 2.8, "#1d1d1d")
	E.rect(0.7, 8.4, 11.8, 9.6, "#2f3236") -- the upper floor's edge
	E.rect(0, 17, 12.5, 17.5, "#C8102E")
	E.text(6.25, 19.5, "RECEPTION", 3.6, 'fill="#ffffff" font-weight="800"')
	E.rect(2.3, 0.4, 6.7, 7.4, "#7FA0B2", 'stroke="#1d1d1d" stroke-width="1.2"')
	E.line({ { 4.5, 0.4 }, { 4.5, 7.4 } }, "#1d1d1d", 1.2)
	E.rect(-2.5, 7.6, 8.5, 8.3, "#1d1d1d")
	E.rect(-2.5, 7.1, 8.5, 7.6, "#000000", 'fill-opacity="0.15"')
	E.shrub(8, 12.3, 2.2)
	-- the fenced yard: black chain-link with slats, a tow truck in livery
	E.towTruck(62, "#C8102E")
	E.rect(58, 0, 100, 6, "#1d1d1d", 'fill-opacity="0.6"')
	for u = 58, 100, 4 do E.rect(u - 0.2, 0, u + 0.2, 6.6, "#1d1d1d") end
	E.text(79, 2.8, "RECOVERY YARD", 5, 'fill="#ffffff" font-weight="800"')
	-- evergreen screen
	for u = 104, 152, 5 do E.conifer(u, 13, 4.2) end
	E.person(56, "#C8102E")
	notes(x, y, {
		{ "Architecture", { "Warm-grey concrete panels (54 × 48), a signal-red stripe; in front, a", "two-storey glass reception and office; 3 repair bays, a paint booth" } },
		{ "Signs", { "White lettering on a black band; a tow-hook mark; the 2 flatbed", "tow trucks in red livery" } },
		{ "Planting", { "A tall evergreen screen (arborvitae) along the screened recovery", "yard's fence; a hedge to the next lot" } },
		{ "Lot", { "5 customer spaces; the driveway on Commerce Way, 22 wide for", "the tow trucks" } },
	})
end

------------------------------------------------------------------------------------------------
-- 7. Westbridge Travel Center: a roadside lodge
------------------------------------------------------------------------------------------------
do
	local x, y, E = panel(0, 3, "7", "Westbridge Travel Center", "A roadside lodge: stone, timber and green roofs, trucks and cars kept apart", { "#2F5A3C", "#8A6A48", "#9A968C", "#F2C230" })
	E.ground(-4, 155)
	-- the diesel canopy (17 clear), a rig under it seen from behind
	E.rect(0, 17, 37, 20.5, "#2F5A3C")
	E.rect(0, 17.3, 37, 17.8, "#F2C230")
	E.text(18.5, 19.2, "COMMERCIAL DIESEL", 5.6, 'fill="#ffffff" font-weight="800"')
	for _, u in { 2, 18.5, 35 } do E.rect(u - 0.7, 0, u + 0.7, 17, "#9A968C") end
	E.rect(6, 1, 14.5, 13.5, "#F4F4F2", 'stroke="#2f3236" stroke-width="1"')
	E.rect(22.5, 1, 31, 13.5, "#F4F4F2", 'stroke="#2f3236" stroke-width="1"')
	for _, u in { 3.6, 16.8, 20.2, 33.4 } do E.rect(u - 0.6, 0, u + 0.6, 4.5, "#3E3C40") end
	-- the store: stone base, timber walls, a green gabled roof
	E.rect(44, 0, 95, 4, "#9A968C")
	for u = 45, 95, 2.4 do E.line({ { u, 0 }, { u, 4 } }, "#85817a", 0.8) end
	E.rect(44, 4, 95, 16, "#8A6A48")
	for h = 5, 16, 1.2 do E.line({ { 44, h }, { 95, h } }, "#7a5d3e", 0.6) end
	E.poly({ { 42, 16 }, { 69.5, 25 }, { 97, 16 } }, "#2F5A3C")
	E.poly({ { 62, 16 }, { 69.5, 21 }, { 77, 16 } }, "#8A6A48", 'stroke="#2F5A3C" stroke-width="2"')
	E.glass(47, 4.5, 60, 12, 4, "#2F3236")
	E.glass(79, 4.5, 92, 12, 4, "#2F3236")
	E.glass(64.5, 0.5, 74.5, 11, 3.3, "#2F3236")
	-- the car canopy in front of the store, lower, with the name on its fascia
	E.rect(46, 13.6, 93, 16.8, "#2F5A3C")
	E.rect(46, 13.6, 93, 14.1, "#F2C230")
	E.text(69.5, 15.5, "WESTBRIDGE TRAVEL CENTER", 5.4, 'fill="#ffffff" font-weight="800"')
	for _, u in { 56, 83 } do
		E.rect(u - 0.6, 0, u + 0.6, 13.6, "#9A968C")
		E.rect(u - 1.4, 0, u + 1.4, 5, "#3E3C40")
	end
	E.car(59, 15, "#2F5D8C")
	-- the price sign on a stone base (no prices: none are approved)
	E.rect(99, 0, 112, 5, "#9A968C")
	E.rect(99.5, 5, 111.5, 25, "#2F5A3C", 'rx="1"')
	E.text(105.5, 23.2, "TRAVEL", 5.2, 'fill="#ffffff" font-weight="800"')
	E.text(105.5, 20.9, "CENTER", 5.2, 'fill="#F2C230" font-weight="800"')
	for k, fuel in { "UNLEADED", "PREMIUM", "DIESEL" } do
		local h = 18.2 - k * 3.4
		E.rect(100.3, h - 1.3, 110.7, h + 1.3, "#1d1d1d")
		E.text(103.6, h, fuel, 2.7, 'fill="#ffffff"')
		E.text(108.4, h, "--.--", 3.4, 'fill="#F2C230" font-weight="800"')
	end
	-- native meadow planting, boulders and pines
	for u = 115, 151, 4 do E.grass(u, 3.6, "#B3A55E") end
	for _, u in { 118, 130 } do E.ellipse(u, 0.9, 2.2, 1.1, "#8f8b82") end
	E.conifer(140, 30, 9)
	E.conifer(151, 26, 8)
	E.person(40, "#2F5A3C")
	notes(x, y, {
		{ "Architecture", { "A lodge-style store (51 × 54): a stone base, timber walls and a green", "gabled roof; a tall diesel canopy and a lower car canopy" } },
		{ "Signs", { "A stone-based price sign at the Gateway Drive corner; green canopies", "with a yellow band; lane numbers P1–P7 and D1–D2 on the lanes" } },
		{ "Planting", { "Native meadow grasses, boulders and pines; planted strips keep the", "truck side and the car side apart" } },
		{ "Inside", { "The store, restrooms, drivers' showers and the drivers' lounge;", "7 truck parking lanes, 2 diesel lanes, 4 car pumps" } },
	})
end

------------------------------------------------------------------------------------------------
-- 8. How they differ, and the scale
------------------------------------------------------------------------------------------------
do
	local x, y = 20 + (PW + 20), 86 + 3 * (PH + 12)
	add(string.format('<rect x="%d" y="%d" width="%d" height="%d" rx="6" fill="#F7F7F5" stroke="#c9ccd0" stroke-width="1.2"/>', x, y, PW, PH))
	text(x + 16, y + 30, "Seven identities, none alike", 17, 'fill="#1d1d1d" font-weight="800"')
	local rows = {
		{ "", "walls", "roof", "colours", "signs" },
		{ "1 Economy Motors", "stucco and glass", "flat, orange fascia", "orange, navy", "pylon, pennants" },
		{ "2 Premier Automotive", "glass, travertine", "floating white blade", "charcoal, stone", "granite monument" },
		{ "3 Commercial Motors", "navy steel, brick", "flat steel", "navy, safety yellow", "tall truck pylon" },
		{ "4 Auto Service", "red brick", "stepped parapet", "brick, cream, green", "serif name, clock" },
		{ "5 Precision Auto Spa", "white panels", "curved", "white, teal", "water-drop mark" },
		{ "6 Collision & Recovery", "concrete, glass front", "flat, paint stack", "grey, red, black", "black band, tow hook" },
		{ "7 Travel Center", "stone and timber", "green gables", "forest green", "stone price sign" },
	}
	local cols = { 0, 170, 320, 480, 640 }
	for r, row in rows do
		local yy = y + 62 + (r - 1) * 22
		if r > 1 and r % 2 == 0 then add(string.format('<rect x="%d" y="%d" width="%d" height="22" fill="#ECEDEA"/>', x + 10, yy - 15, PW - 20)) end
		for c, cell in row do text(x + 16 + cols[c], yy, cell, 11.5, if r == 1 or c == 1 then 'fill="#1d1d1d" font-weight="700"' else 'fill="#333"') end
	end
	local yy = y + 62 + 8 * 22 + 6
	for _, l in {
		"The three dealerships differ in everything seen from the street: Economy is bright and busy, Premier is",
		"quiet glass and stone, and Commercial Motors is an industrial truck shop with a working yard.",
		"Sizes are the site plan's (picture 22); every elevation is at the same scale, with a person (6 ft) for scale.",
		"Final colours, lettering and planting are confirmed building by building, with screenshots, before each is built.",
	} do
		text(x + 16, yy, l, 11.5, 'fill="#333"')
		yy += 16
	end
	local bx, by = x + 16, y + PH - 28
	for k = 0, 3 do add(string.format('<rect x="%.1f" y="%d" width="%.1f" height="7" fill="%s" stroke="#222" stroke-width="0.8"/>', bx + k * 10 * SC, by, 10 * SC, if k % 2 == 0 then "#222" else "#fff")) end
	text(bx, by - 6, "0", 10)
	text(bx + 40 * SC + 8, by + 7, "40 studs (about 40 ft)", 11, 'fill="#1d1d1d"')
end

text(20, 34, "Motor Row: architectural concepts for the seven businesses (for your approval)", 22, 'fill="#1d1d1d" font-weight="800"')
text(20, 56, "Street elevations at one scale, with the sizes from the revised site plan. Concepts only: nothing is built until you approve them.", 12.5, 'fill="#444"')
text(20, 73, "No prices are shown (none are approved). No change to gameplay, pay, XP or progression.", 12.5, 'fill="#444"')

local svg = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#ffffff"/>', W, H, W, H, W, H)
local path = "docs/world/westbridge/23-motor-row-concepts.svg"
fs.writeFile(path, svg .. table.concat(out, "\n") .. "</svg>")
print(path, W .. "x" .. H)
