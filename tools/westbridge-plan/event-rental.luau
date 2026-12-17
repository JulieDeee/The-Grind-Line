-- (Milestone 12.3, CONCEPT for approval) Lakeside Event Rentals, site 8: draws the concept sheet
-- (the north and east fronts, the identity, colours, materials, signs and livery) and the layout
-- sheet (the site plan with every vehicle and cart route, the operational ground plan with the
-- event cycle, the upper floor, and how it works with the Copper Spoon, Brightwater Linen and the
-- rest of Westbridge). Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/event-rental
-- Writes docs/world/westbridge/18-event-rental-concept.svg and 19-event-rental-layout.svg.
-- World studs as in the greybox: north is -Z (drawn up), east is +X. Ground top is 0.

local fs = require("@lune/fs")

-- The plan (world studs) ------------------------------------------------------------------------
local PLOT = { x0 = -348, x1 = -238, zN = -749, zS = -656 } -- site 8, between the apron and the east walkway
local WH = { x0 = -348, x1 = -284, zN = -728, zS = -664 } -- the warehouse (high bay)
local FB = { x0 = -284, x1 = -246, zN = -728, zS = -676 } -- the front block: showroom below, planning above
local CANOPY = { x0 = -282, x1 = -250, zN = -744, zS = -730 } -- the three-peak marquee canopy
local YARD = { x0 = -346, x1 = -290, zN = -747, zS = -730 } -- the tent yard (drying and inspection)
local STAFF = { x0 = -284, x1 = -240, zN = -676, zS = -657 } -- staff yard: staff door, bikes, bins
local WELL = { x0 = -388, x1 = -348, zN = -708, zS = -664 } -- pad -368..-348, ramp -388..-368
local DOCKS = { { z = -671, name = "1", use = "RETURNS IN" }, { z = -685, name = "2", use = "LOAD-OUT" }, { z = -699, name = "3", use = "LOAD-OUT" } }
local VANBAY = { z0 = -724, z1 = -712 } -- the ground-level van and will-call door (12 wide)
local WH_TOP, WH_EAVE, FB_TOP = 28, 26, 22

local C = {
	plum = "#5E2B5C", plumD = "#43203F", plumL = "#8A5487", plumXL = "#EADCE8",
	white = "#F5F1EA", fabric = "#FBFAF6", fabricS = "#DCD7CE", dove = "#B8B4AE", doveD = "#9C9892",
	graphite = "#3E3C40", graphiteL = "#5A585D", champ = "#D9C08C", champD = "#B89A5E",
	glass = "#9DB7C6", glassD = "#7F9CAD", sky = "#EEF3F7", asphalt = "#6F6F73", walk = "#C9CCD1",
	grass = "#7BA05B", lawn = "#8FB86A", hedge = "#4F7A3B", tree = "#3F6B32", treeL = "#5E8C46",
	paver = "#D8CDB4", concrete = "#9EA2A6", apron = "#B9BCC0", text = "#1D1D1D", truck = "#F4F4F2",
	copper = "#B87333", teal = "#2F8F8A", ground = "#8B8F86", wood = "#A97E52", gold = "#C9A646",
	-- plan zones
	showroom = "#F3E7F1", wareZ = "#E4E7EA", returns = "#FBE3D6", care = "#E0F0EC", repair = "#ECE6D8",
	store = "#E6E9F2", stage = "#FFF4C7", office = "#EFEAF5", staffZ = "#E9E6E1",
}
local FLOW = {
	truck = "#2F6FB0", van = "#6A4C93", copper = "#B87333", linen = "#0E9DBF", walk = "#2E8B57",
	fork = "#3E3C40", event = "#C0392B", cycle = "#5E2B5C",
}
local BRAND = 'font-family="Josefin Sans, Century Gothic, Futura, Avenir, Segoe UI, sans-serif"'

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local function sheet(W, H)
	local s = { out = {}, W = W, H = H }
	function s.add(str) table.insert(s.out, str) end
	function s.text(x, y, str, size, extra)
		s.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %s>%s</text>', x, y, tostring(size or 12), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function s.lines(x, y, list, size, gap, extra)
		for i, str in list do s.text(x, y + (i - 1) * gap, str, size, extra) end
		return y + #list * gap
	end
	function s.box(x, y, w, h, fill, extra)
		s.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', x, y, w, h, fill, extra or ""))
	end
	function s.write(path)
		local defs = {}
		for name, col in FLOW do
			table.insert(defs, string.format('<marker id="ah-%s" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="%s"/></marker>', name, col))
		end
		local P = {
			'<pattern id="rib" width="4" height="10" patternUnits="userSpaceOnUse"><rect width="4" height="10" fill="#B8B4AE"/><path d="M3.4,0 V10" stroke="#9C9892" stroke-width="1"/><path d="M1.2,0 V10" stroke="#C8C4BE" stroke-width="0.5"/></pattern>',
			'<pattern id="ribP" width="4" height="10" patternUnits="userSpaceOnUse"><rect width="4" height="10" fill="#5E2B5C"/><path d="M3.4,0 V10" stroke="#43203F" stroke-width="1"/></pattern>',
			'<pattern id="pavers" width="8" height="8" patternUnits="userSpaceOnUse"><rect width="8" height="8" fill="#D8CDB4"/><path d="M0,7.6 H8 M7.6,0 V8" stroke="#B8AD94" stroke-width="0.7"/></pattern>',
			'<pattern id="rollup" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#6A6E74"/><path d="M0,2.6 H10" stroke="#4E5257" stroke-width="0.7"/></pattern>',
			'<pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V6" stroke="#5E2B5C" stroke-width="1.1" opacity="0.5"/></pattern>',
			'<pattern id="zebra" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="3" height="6" fill="#ffffff" opacity="0.9"/></pattern>',
			'<pattern id="lawnP" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#8FB86A"/><path d="M1,5 l1,-2 M4,4 l1,-2" stroke="#7BA05B" stroke-width="0.6"/></pattern>',
			'<pattern id="fabric" width="12" height="6" patternUnits="userSpaceOnUse"><rect width="12" height="6" fill="#FBFAF6"/><path d="M0,5.6 H12" stroke="#E4E0D8" stroke-width="0.6"/></pattern>',
		}
		for _, d in P do table.insert(defs, d) end
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s</defs><rect width="%d" height="%d" fill="#fbfaf7"/>', s.W, s.H, s.W, s.H, table.concat(defs), s.W, s.H)
		fs.writeFile(path, head .. table.concat(s.out, "\n") .. "</svg>")
		print(path, s.W .. "x" .. s.H)
	end
	return s
end

-- A drawing panel: X(a) = ox + a * sc. Front views: b = height, up from the ground.
local function panel(sh, ox, oy, sc, top)
	local p = { sc = sc }
	local function X(a) return ox + a * sc end
	local function Y(b) return oy + (top - b) * sc end
	p.X, p.Y = X, Y
	function p.rect(a0, b0, a1, b1, fill, extra)
		local x0, x1 = X(math.min(a0, a1)), X(math.max(a0, a1))
		local y0, y1 = math.min(Y(b0), Y(b1)), math.max(Y(b0), Y(b1))
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', x0, y0, x1 - x0, y1 - y0, fill, extra or ""))
	end
	function p.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function p.line(pts, stroke, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, w, extra or ""))
	end
	function p.circle(a, b, r, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(a), Y(b), r * sc, fill, extra or ""))
	end
	function p.text(a, b, str, size, extra)
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(a), Y(b), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	return p
end

-- A plan panel in world studs: X(x) = ox + (x - x0) * s, Y(z) = oy + (z - zN) * s (north up).
local function plan(sh, ox, oy, s, x0, zN)
	local p = { s = s }
	local function X(x) return ox + (x - x0) * s end
	local function Y(z) return oy + (z - zN) * s end
	p.X, p.Y = X, Y
	function p.rect(xa, za, xb, zb, fill, extra)
		local x, z = math.min(xa, xb), math.min(za, zb)
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', X(x), Y(z), math.abs(xb - xa) * s, math.abs(zb - za) * s, fill, extra or ""))
	end
	function p.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function p.line(pts, stroke, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, w, extra or ""))
	end
	function p.circle(x, z, r, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(x), Y(z), r * s, fill, extra or ""))
	end
	function p.text(x, z, str, size, extra)
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(x), Y(z), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.flow(pts, kind, dashed, w)
		p.line(pts, FLOW[kind], w or 2.6, string.format('marker-end="url(#ah-%s)" %s opacity="0.92"', kind, dashed and ('stroke-dasharray="' .. dashed .. '"') or ""))
	end
	function p.tag(x, z, n, col) -- a numbered disc
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="9" fill="%s" stroke="#ffffff" stroke-width="1.5"/>', X(x), Y(z), col or C.plum))
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="10.5" text-anchor="middle" dominant-baseline="central" fill="#ffffff" font-weight="800">%s</text>', X(x), Y(z), esc(n)))
	end
	return p
end

-- The logo: three marquee peaks over a scalloped valance, with a pennant on the middle peak.
local function logo(sh, cx, cy, s, bg, peak, valance)
	if bg then
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s"/>', cx - s / 2, cy - s / 2, s, s, s * 0.16, bg))
	end
	local b = cy + 0.16 * s
	local function P(dx, dy) return string.format("%.1f,%.1f", cx + dx * s, b - dy * s) end
	sh.add(string.format('<polygon points="%s %s %s %s %s %s %s" fill="%s"/>', P(-0.38, 0), P(-0.23, 0.27), P(-0.11, 0.15), P(0, 0.38), P(0.11, 0.15), P(0.23, 0.27), P(0.38, 0), peak))
	-- the valance: five small scallops
	for i = 0, 4 do
		local x0 = cx + (-0.38 + i * 0.152) * s
		sh.add(string.format('<path d="M%.1f,%.1f a%.1f,%.1f 0 0 0 %.1f,0 Z" fill="%s"/>', x0, b - 0.005 * s, 0.076 * s, 0.07 * s, 0.152 * s, valance))
	end
	-- the pennant
	sh.add(string.format('<path d="M%.1f,%.1f V%.1f L%.1f,%.1f L%.1f,%.1f" fill="%s" stroke="%s" stroke-width="%.1f"/>',
		cx, b - 0.38 * s, b - 0.5 * s, cx + 0.1 * s, b - 0.465 * s, cx, b - 0.43 * s, valance, peak, s * 0.012))
end

------------------------------------------------------------------------------------------------
-- Front-view helpers
local function ground(p, a0, a1) p.rect(a0, -0.8, a1, 0, C.ground) end
local function window(p, a0, a1, h0, h1, bars, frame)
	p.rect(a0 - 0.3, h0 - 0.3, a1 + 0.3, h1 + 0.3, frame or C.graphite)
	p.rect(a0, h0, a1, h1, C.glass)
	p.rect(a0, h0 + (h1 - h0) * 0.55, a1, h1, C.glassD, 'opacity="0.35"')
	for i = 1, (bars or 0) do
		local a = a0 + (a1 - a0) * i / ((bars or 0) + 1)
		p.line({ { a, h0 }, { a, h1 } }, frame or C.graphite, 1.1)
	end
end
local function streetLamp(p, a)
	p.rect(a - 0.25, 0, a + 0.25, 13, C.graphite)
	p.rect(a - 1.3, 12.6, a + 0.25, 13.2, C.graphite)
	p.circle(a - 1.0, 12.4, 0.3, "#FFE3A0")
end
local function treeFront(p, a, h, r)
	p.rect(a - 0.35, 0, a + 0.35, h - r * 0.6, "#6B4F36")
	p.circle(a, h, r, C.tree, 'fill-opacity="0.78"')
	p.circle(a - r * 0.35, h + r * 0.25, r * 0.6, C.treeL, 'fill-opacity="0.55"')
end
local function car(p, a, w, colour)
	p.rect(a - w / 2, 0.5, a + w / 2, 3.2, colour or "#D7DCE0", 'opacity="0.7" stroke="#8a9096" stroke-width="0.8" rx="5"')
	p.rect(a - w / 2 + 1.0, 3.2, a + w / 2 - 1.4, 4.6, colour or "#D7DCE0", 'opacity="0.7" stroke="#8a9096" stroke-width="0.8" rx="4"')
end
-- The marquee canopy seen from the side: n peaks between a0 and a1.
local function canopyFront(p, a0, a1, n, eave, peaks, label)
	local w = (a1 - a0) / n
	for i = 0, n - 1 do
		local m0, m1 = a0 + i * w, a0 + (i + 1) * w
		p.poly({ { m0, eave }, { (m0 + m1) / 2, peaks[i + 1] }, { m1, eave } }, "url(#fabric)", 'stroke="#CFC9BE" stroke-width="0.8"')
		p.line({ { (m0 + m1) / 2, peaks[i + 1] }, { (m0 + m1) / 2, peaks[i + 1] + 1.6 } }, C.plum, 1.6)
		p.poly({ { (m0 + m1) / 2, peaks[i + 1] + 1.6 }, { (m0 + m1) / 2 + 1.4, peaks[i + 1] + 1.15 }, { (m0 + m1) / 2, peaks[i + 1] + 0.7 } }, C.champ)
	end
	-- masts
	for i = 0, n do
		local a = a0 + i * w
		p.rect(a - 0.3, 0, a + 0.3, eave, C.plum)
	end
	-- valance with scallops
	p.rect(a0, eave - 1.3, a1, eave, C.plum)
	local k = math.floor((a1 - a0) / 2.2)
	for i = 0, k - 1 do
		local x0 = a0 + i * (a1 - a0) / k
		p.poly({ { x0, eave - 1.3 }, { x0 + (a1 - a0) / k / 2, eave - 2.0 }, { x0 + (a1 - a0) / k, eave - 1.3 } }, C.plum)
	end
	if label then p.text((a0 + a1) / 2, eave - 0.62, label, 7, 'fill="#F5F1EA" font-weight="700" letter-spacing="1.2" ' .. BRAND) end
end
-- A box truck side-on, cab to the right (cabRight) or left.
local function boxTruck(p, a0, len, livery, cabRight, lift)
	lift = lift or 0
	local base, q = p, {}
	function q.rect(a, b, c, d, f, e) base.rect(a, b + lift, c, d + lift, f, e) end
	function q.text(a, b, ...) base.text(a, b + lift, ...) end
	function q.circle(a, b, ...) base.circle(a, b + lift, ...) end
	p = q
	local body0, body1, cab0, cab1
	if cabRight then body0, body1, cab0, cab1 = a0, a0 + len - 6, a0 + len - 6, a0 + len
	else cab0, cab1, body0, body1 = a0, a0 + 6, a0 + 6, a0 + len end
	p.rect(body0, 1.6, body1, 11.4, C.truck, 'stroke="#8a8a8a" stroke-width="0.8"')
	if livery then
		p.rect(body0, 1.6, body1, 4.2, C.plum)
		p.rect(body0, 4.2, body1, 4.6, C.champ)
		p.text((body0 + body1) / 2 + 2, 8.6, "LAKESIDE", 11, 'fill="#5E2B5C" font-weight="700" letter-spacing="2.5" ' .. BRAND)
		p.text((body0 + body1) / 2 + 2, 6.6, "EVENT RENTALS", 6.5, 'fill="#5E2B5C" font-weight="700" letter-spacing="1.6" ' .. BRAND)
		p.text((body0 + body1) / 2, 2.9, "Tents · Tables · Chairs · Staging", 5.6, 'fill="#F5F1EA" letter-spacing="0.6"')
	end
	p.rect(cab0, 1.6, cab1, 8.2, livery and C.plum or "#9BA3AA", 'stroke="#555" stroke-width="0.6" rx="3"')
	local wnd0 = cabRight and cab0 + 2.4 or cab0 + 0.8
	p.rect(wnd0, 5.0, wnd0 + 2.6, 7.4, C.glassD)
	for _, a in { body0 + 3, body1 - 3.2, cabRight and cab1 - 2.4 or cab0 + 2.4 } do p.circle(a, 1.4, 1.4, "#2A2A2A") end
end

------------------------------------------------------------------------------------------------
-- Sheet 18: the concept
local function conceptSheet()
	local sh = sheet(1600, 1100)
	sh.text(20, 36, "Lakeside Event Rentals (site 8): architectural concept, for approval", 22, 'font-weight="700"')
	sh.text(20, 60, "An event equipment rental house: a dove-grey high-bay warehouse on the Service Road, a white two-storey showroom and planning studio on the Commerce Way corner, and a white marquee canopy at the door that shows what it rents.", 12.5, 'fill="#444"')
	sh.text(20, 79, "Front views to scale (6.5 px per stud). Warehouse 64 × 64, parapet 28 (24 clear inside); front block 38 × 52, two storeys, parapet 22; canopy 32 × 14 with three peaks (15–16). Nothing is built until you approve.", 12.5, 'fill="#444"')

	-- North front: from Commerce Way (looking south; east on the left) --------------------------
	local S = 6.5
	local function A(x) return -212 - x end -- 0 at the east lot's aisle, 176 at the Service Road's west edge... (west is right)
	local TOP = 32
	local oy = 118
	sh.text(20, 108, "North front: from Commerce Way (looking south; the parking is on the left, the Service Road on the right)", 15, 'font-weight="700"')
	local f = panel(sh, 30, oy + 14, S, TOP)
	f.rect(-2, 0, 202, TOP, C.sky)
	-- the warehouse's north face
	local w0, w1 = A(WH.x1), A(WH.x0)
	f.rect(w0, 0, w1, WH_EAVE, "url(#rib)")
	f.rect(w0, 0, w1, 1.2, C.graphite)
	f.rect(w0 - 0.4, WH_EAVE, w1 + 0.4, WH_TOP, "url(#ribP)")
	f.rect(w0 - 0.6, WH_TOP - 0.3, w1 + 0.6, WH_TOP + 0.2, C.champ)
	for i = 0, 6 do
		local a = w0 + 3 + i * 8.6
		window(f, a, a + 6.2, 20.6, 23.4, 1)
	end
	-- the name panel: warm white with the logo and the wordmark
	f.rect(w0 + 6, 12.4, w1 - 6, 19.4, C.white, 'stroke="#D9D3C8" stroke-width="0.8"')
	logo(sh, f.X(w0 + 11.5), f.Y(15.9), 5.4 * S, C.plum, C.white, C.champ)
	f.text((w0 + w1) / 2 + 4, 16.9, "LAKESIDE", 34, 'fill="#5E2B5C" font-weight="700" letter-spacing="6" ' .. BRAND)
	f.text((w0 + w1) / 2 + 4, 13.8, "EVENT RENTALS", 12, 'fill="#3E3C40" font-weight="700" letter-spacing="4" ' .. BRAND)
	-- the tent yard in front: a frame tent with its sides rolled up, behind a low plum fence
	local y0, y1 = A(YARD.x1), A(YARD.x0)
	f.poly({ { y0 + 4, 8 }, { y0 + 8, 12 }, { y1 - 8, 12 }, { y1 - 4, 8 } }, "url(#fabric)", 'stroke="#CFC9BE" stroke-width="0.9" opacity="0.93"')
	f.rect(y0 + 4, 7.2, y1 - 4, 8, C.fabricS)
	for i = 0, 5 do
		local a = y0 + 4 + i * (y1 - y0 - 8) / 5
		f.rect(a - 0.25, 0, a + 0.25, 7.2, "#9A9A9A")
	end
	f.rect(y0 + 4.3, 0, y1 - 4.3, 7.2, "#5A585D", 'opacity="0.12"')
	f.text((y0 + y1) / 2, 9.9, "TENT YARD", 7, 'fill="#5E2B5C" font-weight="700" letter-spacing="1.5" ' .. BRAND)
	f.rect(y0, 0, y1, 3.4, "none", 'stroke="#5E2B5C" stroke-width="1.2"')
	for i = 0, 22 do
		local a = y0 + i * (y1 - y0) / 22
		f.line({ { a, 0 }, { a, 3.4 } }, C.plum, 0.9)
	end
	-- the front block's north face
	local b0, b1 = A(FB.x1), A(FB.x0)
	f.rect(b0, 0, b1, FB_TOP - 2, C.white, 'stroke="#D9D3C8" stroke-width="0.6"')
	f.rect(b0 - 0.5, FB_TOP - 2, b1 + 0.5, FB_TOP, "url(#ribP)")
	f.rect(b0 - 0.7, FB_TOP - 0.25, b1 + 0.7, FB_TOP + 0.2, C.champ)
	f.rect(b0, 0, b1, 0.8, C.graphite)
	window(f, b0 + 1.2, b1 - 1.2, 0.8, 10, 5)
	-- the display behind the glass: a set round table with gold chairs and a white cloth
	for _, a in { b0 + 8, b0 + 30 } do
		f.poly({ { a - 3.2, 2.9 }, { a + 3.2, 2.9 }, { a + 3.6, 0.9 }, { a - 3.6, 0.9 } }, C.fabric, 'opacity="0.95"')
		for _, d in { -4.4, 4.4 } do f.rect(a + d - 0.5, 0.9, a + d + 0.5, 4.0, C.gold) end
		f.circle(a, 4.0, 0.7, C.champ)
	end
	f.rect(b0, 10, b1, 11.5, C.plum)
	for i = 0, 3 do
		local a = b0 + 2 + i * 9
		window(f, a, a + 6.5, 12.6, 18.4, 1)
	end
	-- the entrance doors (glazed) at the block's east end, under the canopy
	f.rect(A(-263), 0.8, A(-269), 8.6, C.glassD, 'stroke="#3E3C40" stroke-width="1.4"')
	f.line({ { A(-266), 0.8 }, { A(-266), 8.6 } }, C.graphite, 1.4)
	-- the trees east of the block and by the tent yard (behind the canopy and the monument)
	treeFront(f, A(-287), 16, 4.6)
	-- the marquee canopy over the forecourt (in front of the block)
	canopyFront(f, A(CANOPY.x1), A(CANOPY.x0), 3, 9, { 15, 16, 15 }, "SHOWROOM · EVENT PLANNING")
	-- the monument at the corner
	local m = A(-243)
	f.rect(m - 5.5, 0, m + 5.5, 1.2, C.graphite)
	f.rect(m - 5.0, 1.2, m + 5.0, 6.8, C.plum)
	logo(sh, f.X(m - 3.0), f.Y(4.4), 2.8 * S, nil, C.white, C.champ)
	f.text(m + 1.4, 5.0, "LAKESIDE", 6.5, 'fill="#F5F1EA" font-weight="700" letter-spacing="0.8" ' .. BRAND)
	f.text(m + 1.4, 3.7, "EVENT RENTALS", 4.2, 'fill="#D9C08C" font-weight="700" letter-spacing="0.6" ' .. BRAND)
	f.text(m, 2.0, "Tents · Tables · Chairs · Staging", 3.6, 'fill="#F5F1EA"')
	-- the docks on the west face, end-on: the canopy and a truck in livery backed onto dock 3
	f.rect(w1, 13.3, w1 + 11.5, 13.6, C.graphite)
	f.rect(w1, 13.6, w1 + 11.5, 15.0, C.plum)
	f.line({ { w1, 11.2 }, { w1 + 6, 13.3 } }, C.graphite, 1.4)
	f.poly({ { w1, 0 }, { w1, -3.8 }, { w1 + 20, -3.8 }, { w1 + 40, 0 } }, C.concrete, 'stroke="#7d8186" stroke-width="0.8"')
	boxTruck(f, w1 + 0.5, 24, true, true, -3.8)
	-- foreground: the parking (faint cars), street lamps, trees
	for _, a in { 6, 14 } do car(f, a, 6.6) end
	streetLamp(f, A(-292))
	streetLamp(f, A(-372))
	ground(f, -2, w1)
	ground(f, w1 + 40, 202)
	local ly = f.Y(0) + 22
	sh.text(f.X(10), ly, "East lot", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(A(-243)), ly + 14, "Monument", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(A(-265)), ly, "Showroom, planning above; the canopy at the door", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(A(-318)), ly, "Warehouse; the tent yard in front", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(A(-368)), ly + 14, "Docks (west face): Lakeside's truck at dock 3, in the well", 11, 'text-anchor="middle" fill="#444"')

	-- East front: from the parking (looking west; south on the left) -----------------------------
	local ey = ly + 62
	sh.text(20, ey - 10, "East front: from the parking and the Commons (looking west; Brightwater on the left, Commerce Way on the right)", 15, 'font-weight="700"')
	local function E(z) return -656 - z end -- 0 at the plot's south edge, 93 at Commerce Way's sidewalk
	local e = panel(sh, 30 + 12 * S, ey + 10, S, TOP)
	e.rect(-12, 0, 102, TOP, C.sky)
	-- Brightwater's north end, far left
	e.text(-11, 3, "← Brightwater", 7, 'fill="#8a9096" text-anchor="start"')
	-- the warehouse behind the front block
	e.rect(E(WH.zS), 0, E(WH.zN), WH_EAVE, "url(#rib)")
	e.rect(E(WH.zS) - 0.4, WH_EAVE, E(WH.zN) + 0.4, WH_TOP, "url(#ribP)")
	e.rect(E(WH.zS) - 0.6, WH_TOP - 0.3, E(WH.zN) + 0.6, WH_TOP + 0.2, C.champ)
	for i = 0, 5 do
		local a = E(WH.zS) + 2 + i * 10.4
		window(e, a, a + 7, 20.6, 23.4, 1)
	end
	-- the staff yard (south end): a plum screen with the bins behind, the bike rack, the staff door
	e.rect(E(-658), 0, E(-674), 6.2, "url(#ribP)")
	e.text(E(-666), 3.4, "STAFF · BINS", 6.5, 'fill="#F5F1EA" font-weight="700" ' .. BRAND)
	-- the front block's east face
	local b0, b1 = E(FB.zS), E(FB.zN)
	e.rect(b0, 0, b1, FB_TOP - 2, C.white, 'stroke="#D9D3C8" stroke-width="0.6"')
	e.rect(b0 - 0.5, FB_TOP - 2, b1 + 0.5, FB_TOP, "url(#ribP)")
	e.rect(b0 - 0.7, FB_TOP - 0.25, b1 + 0.7, FB_TOP + 0.2, C.champ)
	e.rect(b0, 0, b1, 0.8, C.graphite)
	-- offices and WCs (south part): punched windows; the showroom (north part): full-height glass
	for _, a in { b0 + 3, b0 + 11 } do window(e, a, a + 5, 3, 8.6, 1) end
	window(e, b0 + 20, b1 - 1.2, 0.8, 10, 4)
	e.rect(b0, 10, b1, 11.5, C.plum)
	for i = 0, 4 do
		local a = b0 + 2 + i * 10
		window(e, a, a + 7, 12.6, 18.4, 1)
	end
	-- the name on the upper east face, seen from the lot and across the lake
	e.rect(b0 + 4, 12.4, b0 + 30, 19.2, C.white)
	logo(sh, e.X(b0 + 8.5), e.Y(15.8), 5.2 * S, C.plum, C.white, C.champ)
	e.text(b0 + 21, 16.6, "LAKESIDE", 21, 'fill="#5E2B5C" font-weight="700" letter-spacing="3.5" ' .. BRAND)
	e.text(b0 + 21, 13.9, "EVENT RENTALS", 8, 'fill="#3E3C40" font-weight="700" letter-spacing="2.5" ' .. BRAND)
	-- the side door from the walkway into the showroom
	e.rect(b1 - 9, 0.8, b1 - 4.6, 8.6, C.glassD, 'stroke="#3E3C40" stroke-width="1.4"')
	-- the canopy, end-on (one peak), over the forecourt
	canopyFront(e, E(CANOPY.zS), E(CANOPY.zN), 1, 9, { 15.5 }, nil)
	-- the accessible stall opposite the door: its sign
	e.rect(E(-720) - 0.15, 0, E(-720) + 0.15, 6, C.graphite)
	e.rect(E(-720) - 1, 4.2, E(-720) + 1, 6, "#1F5FA8")
	e.text(E(-720), 5.1, "♿", 7, 'fill="#ffffff"')
	-- foreground cars and the walkway
	treeFront(e, E(-670), 15, 4.6)
	ground(e, -12, 102)
	local ly2 = e.Y(0) + 22
	sh.text(e.X(E(-666)), ly2, "Staff yard", 11, 'text-anchor="middle" fill="#444"')
	sh.text(e.X(E(-700)), ly2, "Front block: offices and showroom below, planning studio above", 11, 'text-anchor="middle" fill="#444"')
	sh.text(e.X(E(-737)), ly2 + 14, "Canopy, forecourt", 11, 'text-anchor="middle" fill="#444"')

	-- Identity (right of the east front) -------------------------------------------------------
	local ix, iy = 860, ey + 4
	sh.text(ix, iy, "The name and the brand", 15, 'font-weight="700"')
	sh.box(ix, iy + 14, 700, 150, C.white, 'stroke="#D9D3C8" stroke-width="1" rx="8"')
	logo(sh, ix + 78, iy + 89, 110, C.plum, C.white, C.champ)
	sh.text(ix + 150, iy + 86, "LAKESIDE", 56, 'fill="#5E2B5C" font-weight="700" letter-spacing="9" ' .. BRAND)
	sh.text(ix + 154, iy + 120, "EVENT RENTALS", 22, 'fill="#3E3C40" font-weight="700" letter-spacing="7" ' .. BRAND)
	sh.text(ix + 154, iy + 146, "Tents · Tables · Chairs · Staging · Lighting · Tableware", 13, 'fill="#8A5487" letter-spacing="1" ' .. BRAND)
	sh.lines(ix, iy + 188, {
		"Name: Lakeside Event Rentals. It's the Commerce Park business that faces the Commons' lake, where",
		"Westbridge's events happen. Plainer choices if you prefer: Westbridge Event Rentals, or Marquee Event Rentals.",
		"Logo: three white marquee peaks with a pennant over a champagne scalloped valance, on a plum square.",
		"Font: Josefin Sans (Bold for the name, Semi Bold for signs), a clean geometric face no other Westbridge",
		"business uses. It's built into Roblox. Here it's shown in a similar face.",
	}, 12.5, 18, 'fill="#333"')

	-- Bottom band: colours, materials, signs, livery, numbers ----------------------------------------
	local by = math.max(ly2 + 50, iy + 300)
	sh.text(20, by, "Colours", 15, 'font-weight="700"')
	local sw = {
		{ C.plum, "Plum", "the brand: parapets, the canopy's valance and masts, doors, fences" },
		{ C.white, "Warm white", "the front block's render, the name panels, the canopy fabric" },
		{ C.dove, "Dove grey", "the warehouse's ribbed cladding" },
		{ C.graphite, "Graphite", "frames, plinths, dock doors and fittings" },
		{ C.champ, "Champagne", "copings, the valance trim, lettering on plum" },
	}
	for i, v in sw do
		local y = by + 14 + (i - 1) * 34
		sh.box(20, y, 46, 26, v[1], 'stroke="#999" stroke-width="0.8" rx="4"')
		sh.text(76, y + 12, v[2], 13, 'font-weight="700"')
		sh.text(76, y + 25, v[3], 11, 'fill="#555"')
	end
	local mx = 520
	sh.text(mx, by, "Materials", 15, 'font-weight="700"')
	local mats = {
		{ "url(#rib)", "Ribbed metal panels, dove grey", "warehouse walls (Keystone's ribbed cladding material, lighter)" },
		{ C.white, "Smooth render, warm white", "the front block; a graphite plinth" },
		{ "url(#ribP)", "Plum standing-seam metal", "parapets and the staff-yard screen" },
		{ "url(#fabric)", "White marquee fabric on plum masts", "the canopy and the tent yard's frame tent" },
		{ "url(#pavers)", "Buff pavers", "the forecourt; lawn, a maple and a sandstone-edged bed" },
	}
	for i, v in mats do
		local y = by + 14 + (i - 1) * 34
		sh.box(mx, y, 46, 26, v[1], 'stroke="#999" stroke-width="0.8" rx="4"')
		sh.text(mx + 56, y + 12, v[2], 13, 'font-weight="700"')
		sh.text(mx + 56, y + 25, v[3], 11, 'fill="#555"')
	end
	local gx = 1060
	sh.text(gx, by, "Signs (Josefin Sans; each sign's lettering draws to its own distance)", 15, 'font-weight="700"')
	sh.lines(gx, by + 24, {
		"• The name panel on the warehouse's north face (Commerce Way).",
		"• The name on the front block's east face (the lot, the lake).",
		"• The canopy valance: SHOWROOM · EVENT PLANNING.",
		"• A plum monument at the corner of Commerce Way and the lot.",
		"• Docks: RETURNS IN · DOCK 1, LOAD-OUT · DOCKS 2–3,",
		"   VANS · WILL-CALL at the ground-level door.",
		"• Inside: zone signs (RETURNS, WASH BAY, TENT CARE, REPAIRS,",
		"   STORAGE A–D, STAGING by event, WILL-CALL) and the",
		"   TODAY'S EVENTS board (the approved whiteboard).",
	}, 12, 17.5, 'fill="#333"')

	-- livery
	local vy = by + 210
	sh.text(20, vy, "Livery: the box truck (24 long, with a tail lift) and the van", 15, 'font-weight="700"')
	local t = panel(sh, 30, vy + 10, 7, 13)
	boxTruck(t, 0, 24, true, true)
	t.rect(-1, -0.6, 25, 0, C.ground)
	local v = panel(sh, 250, vy + 10, 7, 13)
	v.rect(0, 1.6, 17, 8.6, C.truck, 'stroke="#8a8a8a" stroke-width="0.8" rx="6"')
	v.rect(0, 1.6, 17, 3.6, C.plum, 'rx="2"')
	v.rect(13.4, 5.4, 16.2, 7.8, C.glassD, 'rx="1.5"')
	logo(sh, v.X(2.1), v.Y(6.1), 3.0 * 7, C.plum, C.white, C.champ)
	v.text(8.0, 6.6, "LAKESIDE", 9, 'fill="#5E2B5C" font-weight="700" letter-spacing="1.2" ' .. BRAND)
	v.text(8.0, 5.2, "EVENT RENTALS", 5, 'fill="#5E2B5C" font-weight="700" ' .. BRAND)
	for _, a in { 3.4, 13.6 } do v.circle(a, 1.4, 1.4, "#2A2A2A") end
	v.rect(-1, -0.6, 18, 0, C.ground)

	-- key numbers
	local kx = 540
	sh.text(kx, vy, "Size and budget", 15, 'font-weight="700"')
	sh.lines(kx, vy + 24, {
		"• Plot 110 × 93 (x −348..−238, z −749..−656), with its own 40-deep apron on the Service Road.",
		"• Warehouse 64 × 64, parapet 28, 24 clear inside (the forklift standard needs 23.9).",
		"• Front block 38 × 52, two storeys (floor at 11), parapet 22. Canopy 32 × 14.",
		"• Three docks in a truck well (doors 9 × 10.8, 14 apart) and a 12-wide ground-level van door.",
		"• About 2,000 parts and at most 16 lights, none casting a shadow (Sawyer: 1,865 and 15).",
		"• Chairs, tables and crates are repeated models, so the stock costs little to draw.",
	}, 12, 17.5, 'fill="#333"')
	sh.write("docs/world/westbridge/18-event-rental-concept.svg")
end

------------------------------------------------------------------------------------------------
-- Sheet 19: the layout
local function layoutSheet()
	local sh = sheet(1600, 1800)
	sh.text(20, 36, "Lakeside Event Rentals (site 8): operational layout, for approval", 22, 'font-weight="700"')
	sh.text(20, 60, "How the equipment moves: out to events, back for cleaning and repair, and between Lakeside, the Copper Spoon across the Service Road and Brightwater Linen next door.", 12.5, 'fill="#444"')

	-- Site plan ---------------------------------------------------------------------------------
	local s = 3.4
	local x0, zN = -474, -800
	local p = plan(sh, 20, 96, s, x0, zN)
	sh.text(20, 88, "Site plan (north up; 3.4 px per stud)", 15, 'font-weight="700"')
	p.rect(-474, -800, -196, -612, "#EEF0E8")
	-- Commerce Way and the north side
	p.rect(-474, -800, -196, -786, "#E7E3DA")
	p.text(-330, -796, "Site 10, commercial logistics (future), across Commerce Way: event kits for other towns", 9.5, 'fill="#555"')
	p.rect(-474, -786, -196, -754, C.asphalt)
	p.line({ { -474, -770 }, { -196, -770 } }, "#E3C04A", 1.4)
	p.text(-440, -778, "Commerce Way", 10, 'fill="#ffffff" font-weight="700"')
	p.rect(-474, -754, -412, -749, C.walk)
	p.rect(-388, -754, -220, -749, C.walk)
	p.rect(-220, -754, -203, -749, C.asphalt)
	p.rect(-203, -754, -196, -749, C.walk)
	for i = 0, 3 do p.rect(-407 + i * 4, -754, -405 + i * 4, -749, "#ffffff") end
	-- the Service Road and its aprons
	p.rect(-412, -754, -388, -612, C.asphalt)
	p.line({ { -400, -746 }, { -400, -612 } }, "#ffffff", 1, 'stroke-dasharray="6 6"')
	p.text(-400, -640, "Service Road", 9, 'fill="#ffffff" font-weight="700" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(-400), p.Y(-640)) .. ')"')
	p.rect(-452, -749, -412, -656, C.apron)
	p.rect(-388, -749, -348, -656, C.apron)
	p.rect(-452, -656, -412, -650, C.lawn)
	p.rect(-388, -656, -348, -650, C.lawn)
	p.rect(-452, -650, -412, -612, C.apron)
	p.rect(-388, -650, -348, -612, C.apron)
	-- the Copper Spoon (west)
	p.rect(-474, -749, -453, -656, "#EDE3D6", 'stroke="#B87333" stroke-width="1"')
	p.rect(-453, -740, -430, -696, "#D9CBB8", 'stroke="#B87333" stroke-width="1"')
	p.text(-441.5, -724, "VAN", 8, 'fill="#7a4b22" font-weight="700"')
	p.text(-441.5, -716, "COURT", 8, 'fill="#7a4b22" font-weight="700"')
	p.rect(-449, -692, -425, -680, "#D9CBB8", 'stroke="#B87333" stroke-width="1"')
	p.text(-437, -686, "receiving", 7.5, 'fill="#7a4b22"')
	sh.add(string.format('<text x="%.1f" y="%.1f" font-size="10" fill="#7a4b22" font-weight="700" transform="rotate(-90 %.1f %.1f)" text-anchor="middle">The Copper Spoon</text>', p.X(-464), p.Y(-702), p.X(-464), p.Y(-702)))
	-- Brightwater (south)
	p.rect(-386, -650, -237, -612, "#E9EEF0")
	p.rect(-349, -632, -248, -612, "#DDE5EA", 'stroke="#2F8F8A" stroke-width="1"')
	p.rect(-347, -626, -337, -612, C.concrete)
	p.rect(-341, -623, -330, -612, "#CFE7E4", 'stroke="#2F8F8A" stroke-width="1"')
	p.text(-335.5, -617.5, "dock 1", 7, 'fill="#1f5f5c"')
	p.text(-300, -622, "Brightwater Linen (dock 1: SOILED IN)", 10, 'fill="#1f5f5c" font-weight="700"')
	p.rect(-386, -648, -237, -638, "#BFD39F")
	-- the east lot and the Commons edge
	p.rect(-238, -749, -234, -612, C.walk)
	p.rect(-234, -749, -218, -612, "#8E9196")
	for z = -745, -612, -9 do p.line({ { -234, z }, { -224, z } }, "#ffffff", 0.8) end
	p.rect(-218, -749, -205, -612, C.asphalt)
	p.rect(-205, -749, -196, -612, C.grass)
	for _, z in { -652, -688, -724 } do p.circle(-199, z, 7, C.tree, 'fill-opacity="0.8"') end
	p.text(-213, -640, "east lot", 8, 'fill="#ffffff" transform="rotate(-90 ' .. string.format("%.1f %.1f", p.X(-213), p.Y(-640)) .. ')"')
	-- the proposed accessible stall opposite the entrance
	p.rect(-234, -725, -218, -716, "#1F5FA8", 'opacity="0.85"')
	p.text(-226, -720.5, "♿", 9, 'fill="#ffffff"')
	p.text(-226, -729, "proposed", 7, 'fill="#1F5FA8"')

	-- Lakeside --------------------------------------------------------------------------------
	p.rect(PLOT.x0, PLOT.zN, PLOT.x1, PLOT.zS, C.lawn)
	-- the truck well (pad and ramp), the docks, the van bay apron
	p.rect(WELL.x0, WELL.zN, -368, WELL.zS, "#A9ADB1")
	p.rect(-368, WELL.zN, WELL.x1, WELL.zS, "#8E9297")
	p.text(-378, -686, "ramp", 7.5, 'fill="#333"')
	p.text(-358, -706, "well", 7.5, 'fill="#ffffff"')
	-- buildings
	p.rect(WH.x0, WH.zN, WH.x1, WH.zS, "#CFCCC7", 'stroke="#3E3C40" stroke-width="1.4"')
	p.rect(FB.x0, FB.zN, FB.x1, FB.zS, "#F5F1EA", 'stroke="#5E2B5C" stroke-width="1.6"')
	p.text(-316, -696, "WAREHOUSE", 12, 'fill="#3E3C40" font-weight="700" letter-spacing="1.5"')
	p.text(-316, -688, "64 × 64, 28 high", 9, 'fill="#555"')
	p.text(-265, -706, "SHOWROOM", 10, 'fill="#5E2B5C" font-weight="700"')
	p.text(-265, -699, "planning above", 8.5, 'fill="#5E2B5C"')
	-- forecourt, canopy, monument, beds
	p.rect(-284, -749, -238, -728, "url(#pavers)")
	p.rect(CANOPY.x0, CANOPY.zN, CANOPY.x1, CANOPY.zS, C.fabric, 'opacity="0.85" stroke="#5E2B5C" stroke-width="1.2" stroke-dasharray="4 2"')
	for i = 0, 2 do
		local cx = CANOPY.x0 + 16 / 3 + i * 32 / 3
		p.circle(cx, -737, 1.3, C.plum)
	end
	p.text(-266, -746.5, "marquee canopy", 7.5, 'fill="#5E2B5C"')
	p.rect(-248, -747, -238, -743, C.plum)
	p.rect(-283, -735, -276, -730, "#C9A27A", 'stroke="#A07850" stroke-width="0.8"')
	p.circle(-289, -742, 5, C.tree, 'fill-opacity="0.85"')
	p.circle(-241, -670, 4.5, C.tree, 'fill-opacity="0.85"')
	-- the tent yard
	p.rect(YARD.x0, YARD.zN, YARD.x1, YARD.zS, C.lawn, 'stroke="#5E2B5C" stroke-width="1.2"')
	p.rect(YARD.x0 + 6, YARD.zN + 2, YARD.x1 - 6, YARD.zS - 2, C.fabric, 'stroke="#CFC9BE" stroke-width="1"')
	p.text(-318, -738.5, "TENT YARD: drying and inspection", 8.5, 'fill="#5E2B5C" font-weight="700"')
	-- the staff yard and the south path along Brightwater, with its hedge
	p.rect(STAFF.x0, STAFF.zN, STAFF.x1, STAFF.zS, C.staffZ)
	p.text(-262, -666, "staff yard: bikes, bins", 8, 'fill="#555"')
	p.rect(-348, -664, -284, -657, "#D3D6D9")
	p.rect(-348, -658, -238, -656, C.hedge)
	-- doors
	for _, d in DOCKS do
		p.rect(-349.5, d.z - 4.5, -347.5, d.z + 4.5, C.plum)
		p.text(-356, d.z, d.name, 8.5, 'fill="#ffffff" font-weight="800"')
	end
	p.rect(-349.5, VANBAY.z0, -347.5, VANBAY.z1, "#2E6FB0")
	p.rect(-328, -729, -320, -727, C.plum)
	p.rect(-285, -671, -283, -667, "#7A7A7A")
	p.rect(-247, -723, -245, -719, C.glassD)
	p.rect(-269, -729, -263, -727, C.glassD)

	-- routes
	p.flow({ { -394, -612 }, { -394, -706 } }, "truck")
	p.flow({ { -406, -800 }, { -406, -770 }, { -406, -712 } }, "truck")
	p.flow({ { -394, -699 }, { -362, -699 } }, "truck", "5 3")
	p.text(-410, -790, "box trucks", 8, 'fill="#2F6FB0" font-weight="700" text-anchor="end"')
	p.flow({ { -404, -752 }, { -404, -730 }, { -356, -718 } }, "van")
	p.flow({ { -430, -718 }, { -396, -718 }, { -366, -720 } }, "copper", nil, 2.4)
	p.text(-420, -723, "catering vans", 7.5, 'fill="#B87333" font-weight="700"')
	p.flow({ { -352, -672 }, { -380, -668 }, { -404, -660 }, { -404, -640 }, { -380, -624 }, { -350, -618 } }, "linen")
	p.flow({ { -350, -614 }, { -384, -616 }, { -396, -630 }, { -396, -700 }, { -384, -714 }, { -356, -716 } }, "linen", "4 3", 1.8)
	p.text(-414, -650, "linen van", 8, 'fill="#16867A" font-weight="700" text-anchor="end"')
	p.flow({ { -236, -700 }, { -236, -736 }, { -262, -736 } }, "walk")
	p.flow({ { -226, -751.5 }, { -252, -751.5 }, { -263, -740 } }, "walk")
	p.flow({ { -324, -722 }, { -324, -736 } }, "fork", "3 2", 2)
	p.flow({ { -272, -744 }, { -262, -747 }, { -198, -747 } }, "event", "6 3", 2.2)
	p.text(-200, -789.5, "to the Commons: the lake path, the event lawn and the bandstand, about 300 east →", 8.5, 'fill="#C0392B" font-weight="700" text-anchor="end"')

	-- legend
	local lx, lyy = p.X(-196) + 24, 110
	sh.text(lx, lyy - 6, "Routes", 13, 'font-weight="700"')
	local leg = {
		{ "truck", "Box trucks (Lakeside's are 24 long): by the Service Road from Gateway Drive or Commerce Way, reversing onto docks 1–3 in the well. The turns are tried in the truck simulator before building, as for Sawyer" },
		{ "van", "Lakeside's vans and customers' larger orders: the ground-level van door at the north end, at grade" },
		{ "copper", "The Copper Spoon's catering vans: straight across the Service Road from its van court to the van door" },
		{ "linen", "Linen: Brightwater's van takes soiled cloths and napkins from Lakeside's dock 1 to its own dock 1 (SOILED IN), round the island by the road, and brings clean packs to the van door" },
		{ "walk", "Customers on foot: from the east lot or Commerce Way to the door under the canopy" },
		{ "fork", "Forklift: wet tents out to the tent yard, through a door in the warehouse's north wall" },
		{ "event", "Out to events on foot or by bicycle (Level 11): chairs and small items to the Commons and Town Hall" },
	}
	local yy = lyy + 12
	for _, v in leg do
		sh.add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-width="3" marker-end="url(#ah-%s)"/>', lx, yy + 4, lx + 30, yy + 4, FLOW[v[1]], v[1]))
		local words, line, ly = {}, "", yy + 8
		for w in string.gmatch(v[2], "%S+") do table.insert(words, w) end
		for _, w in words do
			if #line + #w > 50 then sh.text(lx + 40, ly, line, 11, 'fill="#333"'); ly += 14; line = w
			else line = line == "" and w or (line .. " " .. w) end
		end
		sh.text(lx + 40, ly, line, 11, 'fill="#333"')
		yy = ly + 12
	end

	-- Ground plan (operations) -----------------------------------------------------------------
	local gs = 7.4
	local gy = p.Y(-612) + 44
	sh.text(20, gy - 10, "Ground floor: the event cycle (north up; 7.4 px per stud)", 15, 'font-weight="700"')
	local g = plan(sh, 20, gy, gs, -360, -752)
	g.rect(-360, -752, -232, -652, "#F4F5F1")
	-- walls
	g.rect(WH.x0, WH.zN, WH.x1, WH.zS, C.wareZ, 'stroke="#3E3C40" stroke-width="2.2"')
	g.rect(FB.x0, FB.zN, FB.x1, FB.zS, C.showroom, 'stroke="#5E2B5C" stroke-width="2.2"')
	-- zones (warehouse)
	g.rect(-348, -706, -335, -664, C.stage, 'stroke="#E0B400" stroke-width="1.2"') -- staging lanes behind docks 1-3
	g.rect(-348, -728, -335, -708, "#E3ECF8", 'stroke="#2E6FB0" stroke-width="1.2"') -- van bay lane
	g.rect(-334, -686, -314, -665, C.returns, 'stroke="#C9733F" stroke-width="1"')
	g.rect(-313, -686, -297, -665, C.care, 'stroke="#2F8F8A" stroke-width="1"')
	g.rect(-296, -686, -285, -665, C.repair, 'stroke="#8C7A4E" stroke-width="1"')
	g.rect(-334, -727, -285, -699, C.store, 'stroke="#5A6BA0" stroke-width="1"')
	-- staging lanes, each marked in yellow, with the dock doors
	for _, d in DOCKS do
		g.rect(-348, d.z - 4.5, -335, d.z + 4.5, "none", 'stroke="#E0B400" stroke-width="1.4" stroke-dasharray="4 2"')
		g.rect(-350, d.z - 4.5, -348, d.z + 4.5, C.plum)
		g.text(-341.5, d.z - 1.5, "DOCK " .. d.name, 8.5, 'fill="#5E2B5C" font-weight="800"')
		g.text(-341.5, d.z + 1.8, d.use, 7, 'fill="#5E2B5C"')
	end
	g.rect(-350, VANBAY.z0, -348, VANBAY.z1, "#2E6FB0")
	g.text(-341.5, -719.5, "VAN DOOR", 8.5, 'fill="#2E6FB0" font-weight="800"')
	g.text(-341.5, -716, "will-call loads", 7, 'fill="#2E6FB0"')
	-- returns, wash bay and linen exchange
	g.text(-324, -683, "RETURNS AND WASH BAY", 8.5, 'fill="#8a4a22" font-weight="800"')
	for i = 0, 2 do g.rect(-332 + i * 6, -679, -328 + i * 6, -676, "#E8C6AE", 'stroke="#C9733F" stroke-width="0.6"') end
	g.text(-324, -673.5, "sorting tables", 7, 'fill="#8a4a22"')
	g.rect(-333, -671, -327, -667, "#C9D3DA", 'stroke="#5A6770" stroke-width="0.6"')
	g.rect(-326, -671, -320, -667, "#C9D3DA", 'stroke="#5A6770" stroke-width="0.6"')
	g.text(-326.5, -669, "rack washers", 6.5, 'fill="#333"')
	g.rect(-319, -671, -315, -666, "#CFE7E4", 'stroke="#2F8F8A" stroke-width="0.8"')
	g.text(-317, -668.5, "linen", 6.5, 'fill="#1f5f5c"')
	-- tent care and the drying loft over it
	g.text(-305, -683, "TENT CARE", 8.5, 'fill="#1f5f5c" font-weight="800"')
	g.rect(-311, -680, -299, -676, "#FFFFFF", 'stroke="#2F8F8A" stroke-width="0.8"')
	g.text(-305, -678, "inspection table", 6.5, 'fill="#1f5f5c"')
	for i = 0, 4 do g.line({ { -312, -674 + i * 1.8 }, { -298, -674 + i * 1.8 } }, "#2F8F8A", 0.8, 'stroke-dasharray="3 2"') end
	g.text(-305, -666.6, "drying loft (overhead)", 6.5, 'fill="#1f5f5c"')
	-- repairs and the forklift bay
	g.text(-290.5, -683, "REPAIRS", 8.5, 'fill="#6b5a30" font-weight="800"')
	g.rect(-295, -680, -286, -677.5, "#D9C9A0", 'stroke="#8C7A4E" stroke-width="0.6"')
	g.text(-290.5, -675, "bench, tools", 6.5, 'fill="#6b5a30"')
	g.rect(-296, -697, -286, -689, "none", 'stroke="#E0B400" stroke-width="1.2" stroke-dasharray="3 2"')
	g.text(-291, -693, "forklift", 7, 'fill="#806800"')
	-- the cross aisle
	g.text(-318, -692.5, "cross aisle 13 (kept clear)", 8, 'fill="#555"')
	g.rect(-285.2, -698, -282.8, -694, "#F4F5F1")
	g.text(-283, -696, "door", 6, 'fill="#555" transform="rotate(-90 ' .. string.format("%.1f %.1f", g.X(-283), g.Y(-696)) .. ')"')
	-- storage: racking runs and the floor stock, aisles 12–13
	g.text(-309.5, -724.5, "STORAGE", 9, 'fill="#34406b" font-weight="800"')
	for _, r in { { -334, -330 }, { -317, -313 } } do
		g.rect(r[1], -722, r[2], -701, "#BCC5DD", 'stroke="#5A6BA0" stroke-width="0.8"')
		for z = -722, -703, 3 do g.line({ { r[1], z }, { r[2], z } }, "#5A6BA0", 0.6) end
	end
	g.text(-332, -711.5, "crates", 6.5, 'fill="#34406b" transform="rotate(-90 ' .. string.format("%.1f %.1f", g.X(-332), g.Y(-711.5)) .. ')"')
	g.text(-315, -711.5, "tent kits", 6.5, 'fill="#34406b" transform="rotate(-90 ' .. string.format("%.1f %.1f", g.X(-315), g.Y(-711.5)) .. ')"')
	g.text(-323.5, -711.5, "aisle 13", 7, 'fill="#555"')
	-- chair stacks and table carts on the floor
	for i = 0, 4 do for j = 0, 2 do g.rect(-310 + i * 2.6, -720 + j * 3.2, -308.4 + i * 2.6, -718.4 + j * 3.2, C.gold, 'opacity="0.85"') end end
	g.text(-304, -710.5, "chair stacks", 6.5, 'fill="#34406b"')
	for i = 0, 2 do g.rect(-295 + i * 3.2, -721, -293 + i * 3.2, -712, "#9BA3B5", 'stroke="#5A6BA0" stroke-width="0.6"') end
	g.text(-291, -709, "table carts", 6.5, 'fill="#34406b"')
	g.rect(-296, -706, -286, -702, "#C7B7D6", 'stroke="#5E2B5C" stroke-width="0.6"')
	g.text(-291, -704, "staging, dance floor", 6, 'fill="#5E2B5C"')
	-- the showroom block
	g.text(-265, -724.5, "SHOWROOM", 9.5, 'fill="#5E2B5C" font-weight="800"')
	for _, c in { { -275, -717 }, { -258, -717 } } do
		g.circle(c[1], c[2], 2.6, "#FFFFFF", 'stroke="#5E2B5C" stroke-width="0.8"')
		for k = 0, 7 do
			local a = k * math.pi / 4
			g.circle(c[1] + math.cos(a) * 3.6, c[2] + math.sin(a) * 3.6, 0.55, C.gold)
		end
	end
	g.rect(-253, -710, -249, -704, "#FFFFFF", 'stroke="#5E2B5C" stroke-width="0.6"')
	g.text(-251, -701.5, "banquet", 6, 'fill="#5E2B5C"')
	g.rect(-271, -708, -262, -706, "#EAD9B0", 'stroke="#8C7A4E" stroke-width="0.6"')
	g.text(-266.5, -704, "chair styles · fabric · lighting", 6.5, 'fill="#5E2B5C"')
	g.rect(-283, -712, -281, -700, C.champ)
	g.text(-279.5, -706, "WILL-CALL", 7, 'fill="#5E2B5C" font-weight="800" transform="rotate(-90 ' .. string.format("%.1f %.1f", g.X(-279.5), g.Y(-706)) .. ')"')
	g.rect(-260, -697, -250, -694, "#E7D7E6", 'stroke="#5E2B5C" stroke-width="0.6"')
	g.text(-255, -691.5, "consultation desks", 6.5, 'fill="#5E2B5C"')
	g.rect(-275, -697, -267, -694, "#E7D7E6", 'stroke="#5E2B5C" stroke-width="0.6"')
	g.text(-271, -691.5, "reception", 6.5, 'fill="#5E2B5C"')
	g.rect(-284, -686, -246, -676, C.office, 'stroke="#5E2B5C" stroke-width="0.8"')
	g.text(-265, -681, "stair and lift · WCs · office", 7.5, 'fill="#5E2B5C"')
	-- the forecourt and canopy (outside)
	g.rect(-284, -752, -238, -728, "url(#pavers)", 'opacity="0.6"')
	g.rect(CANOPY.x0, CANOPY.zN, CANOPY.x1, CANOPY.zS, "none", 'stroke="#5E2B5C" stroke-width="1.2" stroke-dasharray="4 2"')
	g.text(-266, -741, "canopy over the entrance", 7.5, 'fill="#5E2B5C"')
	g.rect(-269, -729, -263, -727, C.glassD)
	g.text(-266, -731, "entrance", 7, 'fill="#333"')
	g.rect(-247, -723, -245, -719, C.glassD)
	g.rect(-328, -729, -320, -727, C.plum)
	g.text(-324, -731, "yard door", 7, 'fill="#5E2B5C"')
	g.rect(YARD.x0, YARD.zN, YARD.x1, YARD.zS, C.lawn, 'opacity="0.55" stroke="#5E2B5C" stroke-width="1"')
	g.text(-318, -738.5, "TENT YARD (drying, inspection)", 8, 'fill="#5E2B5C" font-weight="700"')

	-- the cycle: 1 plan, 2 pick, 3 stage, 4 load out, 5 the event, 6 return, 7 care, 8 restock
	g.flow({ { -262, -700 }, { -284, -704 }, { -300, -708 } }, "cycle", nil, 2.2)
	g.tag(-268, -700, "1")
	g.tag(-305, -705, "2")
	g.flow({ { -305, -699 }, { -320, -696 }, { -336, -687 } }, "cycle", nil, 2.2)
	g.tag(-338, -692, "3")
	g.flow({ { -344, -685 }, { -357, -685 } }, "cycle", nil, 2.2)
	g.tag(-353.5, -692, "4")
	g.tag(-353.5, -678, "5", FLOW.event)
	g.flow({ { -357, -671 }, { -336, -671 } }, "cycle", nil, 2.2)
	g.tag(-338, -664.5, "6")
	g.flow({ { -330, -675 }, { -316, -676 } }, "cycle", nil, 2.2)
	g.tag(-311, -684.5, "7")
	g.flow({ { -300, -680 }, { -300, -695 }, { -300, -699 } }, "cycle", nil, 2.2)
	g.tag(-296, -699, "8")

	-- The cycle, explained (right of the ground plan)
	local cx, cy = g.X(-232) + 26, gy
	sh.text(cx, cy, "The event cycle (numbers on the plan)", 14, 'font-weight="700"')
	sh.lines(cx, cy + 22, {
		"1  Plan: the order is taken in the showroom or the planning studio, and goes",
		"    onto TODAY'S EVENTS (the approved whiteboard, in the dispatch office).",
		"2  Pick: tables, chairs, tent kits, tableware crates and lighting from storage.",
		"3  Stage: each event's kit in its own marked lane behind a dock.",
		"4  Load out: box trucks at docks 2–3; vans, catering vans and will-call",
		"    orders at the van door.",
		"5  The event: delivered, set out, collected again (the jobs, later).",
		"6  Return: everything comes back through dock 1, RETURNS IN.",
		"7  Care: dishes and glasses washed, tents hung to dry in the loft or the",
		"    tent yard, soiled linen bagged for Brightwater, breakages to repairs.",
		"8  Restock: clean and checked, back into storage for the next event.",
	}, 11.5, 16.5, 'fill="#333"')

	-- upper floor
	local uy = cy + 222
	sh.text(cx, uy, "Upper floor (front block, floor at 11)", 14, 'font-weight="700"')
	local u = plan(sh, cx, uy + 10, 5.2, -286, -730)
	u.rect(FB.x0, FB.zN, FB.x1, FB.zS, C.showroom, 'stroke="#5E2B5C" stroke-width="1.8"')
	u.rect(-284, -728, -246, -712, "#F7EEDD", 'stroke="#5E2B5C" stroke-width="0.6"')
	u.text(-265, -722, "EVENT PLANNING STUDIO", 7.5, 'fill="#5E2B5C" font-weight="800"')
	u.text(-265, -716, "meeting table, mood boards", 6.5, 'fill="#5E2B5C"')
	u.rect(-284, -711, -268, -694, "#E3ECF8", 'stroke="#2E6FB0" stroke-width="0.6"')
	u.text(-276, -704.5, "DISPATCH", 7, 'fill="#2E6FB0" font-weight="800"')
	u.text(-276, -699, "window over", 6, 'fill="#2E6FB0"')
	u.text(-276, -696, "the warehouse", 6, 'fill="#2E6FB0"')
	u.rect(-267, -711, -246, -700, "#EFEAF5", 'stroke="#5E2B5C" stroke-width="0.6"')
	u.text(-256.5, -705.5, "manager", 6.5, 'fill="#5E2B5C"')
	u.rect(-267, -699, -246, -686, "#E9E6E1", 'stroke="#5E2B5C" stroke-width="0.6"')
	u.text(-256.5, -692.5, "staff room, lockers", 6.5, 'fill="#555"')
	u.rect(-284, -693, -268, -676, "#E9E6E1", 'stroke="#5E2B5C" stroke-width="0.6"')
	u.text(-276, -684.5, "stair · lift · WCs", 6.5, 'fill="#555"')
	u.rect(-267, -685, -246, -676, "#E9E6E1", 'stroke="#5E2B5C" stroke-width="0.6"')
	u.text(-256.5, -680.5, "archive, store", 6.5, 'fill="#555"')

	-- How it works with the neighbours -----------------------------------------------------------
	local ry = math.max(g.Y(-652), uy + 300) + 40
	sh.text(20, ry, "How it works with its neighbours (each part of the future gameplay comes to you for approval first)", 15, 'font-weight="700"')
	local rel = {
		{ C.copper, "The Copper Spoon (across the Service Road)", {
			"Rents tables, chairs, china, glassware and chafing dishes for each catered event;",
			"its vans cross from the van court to Lakeside's van door. Dirty dishes and glasses",
			"come back with the returns and are washed in the wash bay. Joint wedding and gala packages." } },
		{ C.teal, "Brightwater Linen (next door, south)", {
			"Supplies the tablecloths, napkins and chair covers for every order; Lakeside never",
			"washes linen. Its van collects the soiled linen bagged at returns (dock 1) for its own",
			"dock 1, SOILED IN, about 50 south; Star Laundry washes it, as for all Brightwater linen." } },
		{ "#C98B26", "Sawyer Lumber & Building Supply", {
			"A contractor account: timber and fixings for staging repairs, tools for the bench." } },
		{ "#2F6FB0", "Logistics (site 10, across Commerce Way) and the academy", {
			"New stock in; event kits palletised for venues in other towns, cross-docked to box",
			"trucks. Lakeside's drivers train at the Transportation & Logistics Academy." } },
		{ FLOW.event, "Events across Westbridge and Maplewood", {
			"The Commons (the event lawn, the bandstand, the club plaza: concerts, fairs, the",
			"Bicycle and Running Club days), Town Hall galas, the Maplewood Community Center",
			"(Mr. Collins); later the hotel, wedding venues and the next towns." } },
	}
	local colW = 510
	for i, r in rel do
		local col = (i - 1) % 3
		local row = math.floor((i - 1) / 3)
		local bx, byy = 20 + col * (colW + 10), ry + 16 + row * 104
		sh.box(bx, byy, colW, 94, "#ffffff", string.format('stroke="%s" stroke-width="1.6" rx="6"', r[1]))
		sh.box(bx, byy, 8, 94, r[1], 'rx="3"')
		sh.text(bx + 18, byy + 20, r[2], 13, 'font-weight="700"')
		sh.lines(bx + 18, byy + 40, r[3], 11, 15, 'fill="#333"')
	end
	-- the future jobs box (third column, second row)
	local bx, byy = 20 + 2 * (colW + 10), ry + 16 + 104
	sh.box(bx, byy, colW, 94, C.plumXL, 'stroke="#5E2B5C" stroke-width="1.6" rx="6"')
	sh.text(bx + 14, byy + 20, "Ready for the jobs (not built now; pay and XP unchanged)", 13, 'font-weight="700" fill="#5E2B5C"')
	sh.lines(bx + 14, byy + 40, {
		"Level 11 event setup (the plan's job); later tear-down, van loads, picking an",
		"event's kit, washing returns, pitching marquees, multi-venue runs. Every zone",
		"and station is labelled in the build so the jobs can attach to it.",
	}, 11, 15, 'fill="#333"')

	sh.write("docs/world/westbridge/19-event-rental-layout.svg")
end

conceptSheet()
layoutSheet()
