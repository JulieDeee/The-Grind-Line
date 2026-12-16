-- (Milestone 12.3, CONCEPT for approval) The Copper Spoon Catering Co., site 7: draws the concept
-- sheet (front views, materials, colours, signage) and the layout sheet (site plan, both floors,
-- the flows, the suppliers). Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/copper-spoon
-- Writes docs/world/westbridge/10-copper-spoon-concept.svg and 11-copper-spoon-layout.svg.
-- Plans: u east from the building's west face (x = -532 + u), v south from its north face
-- (z = -732 + v); north is drawn up. Front views: a along the face, h up from the ground.

local fs = require("@lune/fs")

-- the building, in world studs
local BX0, BZ0, BW, BD = -532, -732, 80, 54
local FH = 24 -- the front house's depth (u 0..24); the kitchen hall is u 24..80

local C = {
	ivory = "#E8E0CE", ivoryD = "#D3C8AF", char = "#3E3D40", charL = "#55545A", copper = "#B87333",
	copperD = "#8E5528", copperL = "#D08A4E", wine = "#6E2034", walnut = "#6B4A33", steel = "#222326",
	glass = "#9DB7C6", glassD = "#7F9CAD", stain = "#C9CDD1", herb = "#5F7A4A", paver = "#CFC6B4",
	asphalt = "#6F6F73", apron = "#A3A7AD", grass = "#7BA05B", walk = "#C9CCD1", membrane = "#8D9196",
	sky = "#EEF3F7", text = "#1D1D1D", white = "#FFFFFF", marble = "#F2F0EB", van = "#F7F7F5",
	-- plan zones
	guests = "#F3E9D6", food = "#E1E8EC", store = "#E9E2D0", cold = "#D9E7F2", service = "#F1DCCB",
	staff = "#E7E2EF",
}
local FLOW = { raw = "#2F6FB0", out = "#B8622A", ret = "#6E6E6E", guest = "#6E2034", staff = "#6A4C93" }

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
	function s.write(path)
		local defs = {}
		for name, col in FLOW do
			table.insert(defs, string.format('<marker id="ah-%s" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="%s"/></marker>', name, col))
		end
		table.insert(defs, '<pattern id="brick" width="12" height="6" patternUnits="userSpaceOnUse"><rect width="12" height="6" fill="#3E3D40"/><path d="M0,5.5 H12 M6,0 V2.75 M0,2.75 H12 M0,2.75 V5.5" stroke="#2C2B2E" stroke-width="0.8"/></pattern>')
		table.insert(defs, '<pattern id="ashlar" width="24" height="8" patternUnits="userSpaceOnUse"><rect width="24" height="8" fill="#E8E0CE"/><path d="M0,7.6 H24 M12,0 V7.6" stroke="#D6CCB5" stroke-width="0.8"/></pattern>')
		table.insert(defs, '<pattern id="seam" width="5" height="10" patternUnits="userSpaceOnUse"><rect width="5" height="10" fill="#B87333"/><path d="M2.5,0 V10" stroke="#8E5528" stroke-width="0.9"/></pattern>')
		table.insert(defs, '<pattern id="slats" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#6B4A33"/><path d="M3,0 V6" stroke="#4E3524" stroke-width="1"/></pattern>')
		table.insert(defs, '<pattern id="rollup" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#6A6E74"/><path d="M0,2.6 H10" stroke="#4E5257" stroke-width="0.7"/></pattern>')
		table.insert(defs, '<pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V6" stroke="#B8622A" stroke-width="0.8" opacity="0.45"/></pattern>')
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s</defs><rect width="%d" height="%d" fill="#fbfaf7"/>', s.W, s.H, s.W, s.H, table.concat(defs), s.W, s.H)
		fs.writeFile(path, head .. table.concat(s.out, "\n") .. "</svg>")
		print(path, s.W .. "x" .. s.H)
	end
	return s
end

-- A drawing panel: map(a, b) -> px. Plans: a = u (or world x), b = v (or world z), b down.
-- Front views: a along the face, b = height (up).
local function panel(sh, ox, oy, sc, up, top)
	local p = { sc = sc }
	local function X(a) return ox + a * sc end
	local function Y(b) if up then return oy + (top - b) * sc else return oy + b * sc end end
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
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" text-anchor="middle" dominant-baseline="central" %s>%s</text>', X(a), Y(b), tostring(size or 10), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.flow(pts, kind, dashed)
		p.line(pts, FLOW[kind], 2.6, string.format('marker-end="url(#ah-%s)" %s opacity="0.9"', kind, dashed and 'stroke-dasharray="6 4"' or ""))
	end
	return p
end

------------------------------------------------------------------------------------------------
-- Front-view helpers
local function window(p, a0, a1, h0, h1, bars)
	p.rect(a0 - 0.35, h0 - 0.35, a1 + 0.35, h1 + 0.35, C.steel)
	p.rect(a0, h0, a1, h1, C.glass)
	p.rect(a0, h0 + (h1 - h0) * 0.55, a1, h1, C.glassD, 'opacity="0.35"')
	for i = 1, (bars or 1) do
		local a = a0 + (a1 - a0) * i / ((bars or 1) + 1)
		p.line({ { a, h0 }, { a, h1 } }, C.steel, 1.2)
	end
	p.line({ { a0, h0 + (h1 - h0) * 0.72 }, { a1, h0 + (h1 - h0) * 0.72 } }, C.steel, 1.2)
end

local function stoneWindow(p, a0, a1, h0, h1, bars) -- a limestone surround and sill
	p.rect(a0 - 0.8, h0 - 0.9, a1 + 0.8, h1 + 1.0, C.ivoryD)
	window(p, a0, a1, h0, h1, bars)
	p.rect(a0 - 1.0, h0 - 1.0, a1 + 1.0, h0 - 0.5, C.ivory, 'stroke="#BFB397" stroke-width="0.6"')
end

local function lantern(p, a, h)
	p.rect(a - 0.45, h, a + 0.45, h + 1.5, "#F6D58E", 'stroke="#8E5528" stroke-width="1.2"')
	p.poly({ { a - 0.65, h + 1.5 }, { a + 0.65, h + 1.5 }, { a, h + 2.1 } }, C.copper)
end

local function van(p, a0, h0, flip) -- the side of a catering van, 19.7 long, 7.8 tall
	local a1 = a0 + 19.7
	local cab = flip and a0 or a1 - 5.2
	p.rect(a0, h0 + 0.9, a1, h0 + 7.8, C.van, 'stroke="#9a9a9a" stroke-width="0.8" rx="4"')
	if flip then
		p.poly({ { a0, h0 + 0.9 }, { a0, h0 + 5.2 }, { a0 + 2.2, h0 + 7.0 }, { a0 + 5.2, h0 + 7.0 }, { a0 + 5.2, h0 + 0.9 } }, C.van, 'stroke="#9a9a9a" stroke-width="0.6"')
		p.rect(a0 + 1.4, h0 + 4.4, a0 + 4.6, h0 + 6.4, C.glassD)
	else
		p.rect(a1 - 4.6, h0 + 4.4, a1 - 1.4, h0 + 6.4, C.glassD)
	end
	p.rect(a0 + 0.2, h0 + 2.4, a1 - 0.2, h0 + 3.1, C.wine)
	p.circle(a0 + 3.6, h0 + 0.9, 1.25, C.steel)
	p.circle(a1 - 3.6, h0 + 0.9, 1.25, C.steel)
	local mid = flip and (a0 + 12.5) or (a0 + 7.2)
	p.circle(mid - 4.2, h0 + 5.2, 1.3, "none", 'stroke="#B87333" stroke-width="1.4"')
	p.text(mid + 1.6, h0 + 5.5, "THE COPPER SPOON", 6.5, 'fill="#8E5528" font-family="Didot, Bodoni MT, Georgia, serif" font-weight="700"')
	p.text(mid + 1.6, h0 + 4.3, "CATERING CO.", 4.5, 'fill="#6E2034" letter-spacing="1.2"')
	local _ = cab
end

local function mansard(p, a0, a1, h0, h1, inset, dormers)
	p.rect(a0 - 0.6, h0 - 1.1, a1 + 0.6, h0 + 0.1, C.copper) -- the copper cornice
	p.rect(a0 - 0.6, h0 - 1.4, a1 + 0.6, h0 - 1.1, C.copperD)
	p.poly({ { a0 - 0.2, h0 }, { a1 + 0.2, h0 }, { a1 - inset, h1 }, { a0 + inset, h1 } }, "url(#seam)", 'stroke="#8E5528" stroke-width="0.8"')
	p.rect(a0 + inset - 0.3, h1, a1 - inset + 0.3, h1 + 0.35, C.copperD)
	for _, a in dormers or {} do
		p.rect(a - 1.8, h0 + 1.2, a + 1.8, h1 - 1.4, C.ivory, 'stroke="#BFB397" stroke-width="0.6"')
		window(p, a - 1.1, a + 1.1, h0 + 1.6, h1 - 2.6, 0)
		p.poly({ { a - 2.3, h1 - 1.4 }, { a + 2.3, h1 - 1.4 }, { a, h1 + 0.4 } }, C.copper, 'stroke="#8E5528" stroke-width="0.6"')
	end
end

local function ground(p, a0, a1)
	p.rect(a0, -0.8, a1, 0, "#8B8F86")
end

------------------------------------------------------------------------------------------------
-- Sheet 10: the concept
local function conceptSheet()
	local sh = sheet(1560, 1400)
	sh.text(20, 36, "The Copper Spoon Catering Co. (site 7): architectural concept, for approval", 22, 'font-weight="700"')
	sh.text(20, 60, "The chef's house and the kitchen hall: an ivory limestone front house with a copper mansard roof for guests, a charcoal-brick kitchen hall with big steel windows behind it, and a covered van court.", 12.5, 'fill="#444"')
	sh.text(20, 79, "Front views to scale (7 px per stud). Proposed footprint 80 × 54 (the plan's greybox was 70 × 50); front house 30 tall at the roof, kitchen hall 21 (25 at the roof light). Nothing is built until you approve.", 12.5, 'fill="#444"')

	-- North front: Commerce Way ---------------------------------------------------------------
	local S = 7
	sh.text(20, 118, "North front: from Commerce Way", 15, 'font-weight="700"')
	local n = panel(sh, 30, 130, S, true, 32)
	n.rect(-4, 0, 106, 32, C.sky)
	ground(n, -4, 106)
	-- kitchen hall roof light and fans (behind the north wall)
	n.rect(36, 20.5, 66, 24.6, C.char)
	for a = 37, 64, 3 do window(n, a, a + 2.2, 21.6, 24.0, 0) end
	n.rect(35.6, 24.6, 66.4, 25.3, C.copper)
	for _, a in { 70, 74 } do n.rect(a - 1.2, 21, a + 1.2, 23.6, C.stain, 'stroke="#8f9499" stroke-width="0.6"'); n.rect(a - 1.5, 23.6, a + 1.5, 24.1, "#9ca1a6") end
	-- kitchen hall
	n.rect(24, 0, 80, 20, "url(#brick)")
	n.rect(24, 0, 80, 1.8, C.ivory, 'stroke="#BFB397" stroke-width="0.6"')
	n.rect(23.8, 20, 80.2, 21, C.copper)
	for _, w in { { 26.5, 31 }, { 33, 37.5 }, { 44, 48.5 }, { 50.5, 55 }, { 57, 61.5 }, { 63.5, 66 } } do
		window(n, w[1], w[2], 3, 13.2, 1)
		n.rect(w[1] - 0.5, 2.3, w[2] + 0.5, 2.8, C.ivory)
	end
	n.text(46, 16.9, "THE COPPER SPOON", 31, 'fill="#B87333" font-family="Didot, Bodoni MT, Georgia, serif" font-weight="700" letter-spacing="3"')
	n.text(46, 14.6, "CATERING CO.", 10, 'fill="#D08A4E" letter-spacing="5"')
	n.circle(74, 10.5, 3.4, C.char, 'stroke="#B87333" stroke-width="2.2"')
	n.line({ { 72.4, 8.4 }, { 75.0, 11.6 } }, C.copper, 3.2)
	n.circle(75.6, 12.4, 1.15, C.copper)
	-- the front house
	n.rect(0, 0, FH, 22.5, "url(#ashlar)", 'stroke="#BFB397" stroke-width="0.6"')
	n.rect(0, 0, FH, 1.8, C.ivoryD)
	n.rect(0, 12.6, FH, 13.3, C.ivoryD) -- the string course between the floors
	stoneWindow(n, 2, 5, 2, 11, 1)
	stoneWindow(n, 19, 22, 2, 11, 1)
	n.rect(7.2, 1.0, 16.8, 11.6, C.ivoryD) -- the French doors to the terrace
	window(n, 8, 16, 1.6, 10.8, 3)
	n.rect(7.0, 11.0, 17.0, 11.9, C.wine) -- a fabric awning edge
	for _, a in { 4, 12, 20 } do stoneWindow(n, a - 1.5, a + 1.5, 14.6, 20.6, 1) end
	mansard(n, 0, FH, 22.5, 30, 2.6, { 8, 16 })
	-- the terrace: pergola with festoon lights, herb beds
	n.rect(-3, 0, 7, 0.6, C.paver)
	for _, a in { -2.6, 6.6 } do n.rect(a - 0.25, 0, a + 0.25, 9, C.steel) end
	n.rect(-3, 9, 7.2, 9.6, C.walnut)
	for a = -2.2, 6.4, 1.2 do n.circle(a, 8.4 - math.abs(a - 2.1) * 0.12, 0.22, "#FFE3A0", 'stroke="#c9a85b" stroke-width="0.5"') end
	for a = 25, 79, 4.5 do n.circle(a + 1.5, 0.9, 1.0, C.herb) end
	-- the van court canopy and a van
	n.rect(80, 0, 80.6, 12, C.steel)
	n.rect(100.9, 0, 101.6, 12, C.steel)
	n.rect(79.8, 11.6, 102.2, 12.4, "url(#slats)")
	n.rect(79.8, 12.4, 102.2, 14.6, C.copper)
	n.text(91, 13.5, "CATERING VANS", 9, 'fill="#ffffff" letter-spacing="2" font-weight="700"')
	van(n, 81, 0, false)
	-- labels
	local lx = 30
	sh.text(lx + 12 * S, 130 + 33 * S + 18, "Front house: tasting room and offices", 11, 'text-anchor="middle" fill="#444"')
	sh.text(lx + 52 * S, 130 + 33 * S + 18, "Kitchen hall: pastry and plating rooms behind the windows", 11, 'text-anchor="middle" fill="#444"')
	sh.text(lx + 91 * S, 130 + 33 * S + 18, "Van court", 11, 'text-anchor="middle" fill="#444"')

	-- West front: the entrance, from the parking ----------------------------------------------
	local wy = 130 + 33 * S + 56
	sh.text(20, wy - 12, "West front: the entrance, from the parking lot", 15, 'font-weight="700"')
	local w = panel(sh, 30, wy, S, true, 32)
	w.rect(-3, 0, 57, 32, C.sky)
	ground(w, -3, 57)
	w.rect(0, 0, BD, 22.5, "url(#ashlar)", 'stroke="#BFB397" stroke-width="0.6"')
	w.rect(0, 0, BD, 1.8, C.ivoryD)
	w.rect(0, 12.6, BD, 13.3, C.ivoryD)
	for _, a in { 4, 12, 43, 50 } do stoneWindow(w, a - 1.7, a + 1.7, 2, 11, 1) end
	for _, a in { 4, 12, 20, 28, 36, 43, 50 } do stoneWindow(w, a - 1.5, a + 1.5, 14.6, 20.6, 1) end
	-- the entrance: limestone pilasters, walnut and glass doors, a copper canopy, lanterns, a hanging sign
	for _, a in { 22.8, 31.8 } do w.rect(a, 0, a + 1.4, 12.4, C.ivoryD, 'stroke="#BFB397" stroke-width="0.6"') end
	w.rect(24.6, 1.0, 31.4, 11.0, C.ivoryD)
	w.rect(25.4, 1.0, 30.6, 9.0, C.walnut)
	window(w, 25.9, 27.8, 1.6, 8.4, 0)
	window(w, 28.2, 30.1, 1.6, 8.4, 0)
	window(w, 25.4, 30.6, 9.2, 10.6, 2)
	w.rect(22.2, 11.0, 33.8, 12.9, C.copper)
	w.rect(22.2, 10.8, 33.8, 11.0, C.copperD)
	w.text(28, 11.95, "THE COPPER SPOON", 7, 'fill="#ffffff" font-family="Didot, Bodoni MT, Georgia, serif" font-weight="700" letter-spacing="1"')
	lantern(w, 23.5, 6.0)
	lantern(w, 32.5, 6.0)
	w.line({ { 22.7, 12.2 }, { 19.0, 12.2 } }, C.steel, 1.6)
	w.line({ { 22.7, 11.0 }, { 21.2, 12.2 } }, C.steel, 1.2)
	w.line({ { 19.6, 12.2 }, { 19.6, 11.6 } }, C.steel, 1.0)
	w.circle(19.6, 9.6, 2.0, C.char, 'stroke="#B87333" stroke-width="1.8"')
	w.line({ { 18.7, 8.7 }, { 20.1, 10.3 } }, C.copper, 2.0)
	w.circle(20.45, 10.65, 0.55, C.copper)
	mansard(w, 0, BD, 22.5, 30, 2.6, { 12, 28, 43 })
	-- planting: bay trees in copper planters either side of the entrance, herb beds
	for _, a in { 21.0, 35.0 } do
		w.rect(a - 0.9, 0, a + 0.9, 1.8, C.copper)
		w.rect(a - 0.12, 1.8, a + 0.12, 4.0, C.walnut)
		w.circle(a, 5.2, 1.6, "#4C6B3A")
	end
	for a = 1, 52, 3.2 do if a < 18.5 or a > 36.5 then w.circle(a + 1, 0.8, 1.0, C.herb) end end
	sh.text(30 + 27 * S, wy + 33 * S + 18, "Guests come in here: tasting room on the left (north), lobby and reception at the door, the event design studio on the right", 11, 'text-anchor="middle" fill="#444"')

	-- East front: the Service Road side ---------------------------------------------------------
	local ex = 30 + 60 * S
	sh.text(ex - 10, wy - 12, "East front: the service side, from the Service Road", 15, 'font-weight="700"')
	local e = panel(sh, ex + 2 * S, wy, S, true, 32)
	e.rect(-2, 0, 64, 32, C.sky)
	ground(e, -2, 64)
	-- the front house roof beyond
	e.rect(0, 20, BD, 22.5, C.ivory)
	mansard(e, 0, BD, 22.5, 30, 2.6, {})
	-- the kitchen hall
	e.rect(0, 0, BD, 20, "url(#brick)")
	e.rect(0, 0, BD, 1.8, C.ivory)
	e.rect(-0.2, 20, BD + 0.2, 21, C.copper)
	e.rect(24, 21, 32, 25, C.char)
	window(e, 25, 31, 21.6, 24.2, 2)
	e.rect(23.6, 25, 32.4, 25.6, C.copper)
	for _, wv in { { 20.5, 33.5 }, { 41.5, 50.5 } } do window(e, wv[1], wv[2], 14.4, 17.6, 3) end
	-- doors, south to north = left to right
	e.rect(2, 1.0, 14, 13, "url(#rollup)", 'stroke="#2c2c2c" stroke-width="0.8"')
	e.rect(1.2, 14, 14.8, 15.3, C.char)
	e.rect(1.2, 15.3, 14.8, 15.6, C.copper)
	e.text(8, 14.65, "RECEIVING · DELIVERIES", 7, 'fill="#ffffff" letter-spacing="1"')
	for _, d in { { 20, 26, "EQUIPMENT" }, { 29, 34, "RETURNS" }, { 41, 51, "DISPATCH" } } do
		e.rect(d[1], 1.0, d[2], 10, "#5C6066", 'stroke="#2c2c2c" stroke-width="0.8"')
		e.rect(d[1] + 0.3, 1.3, d[2] - 0.3, 9.7, "url(#rollup)")
		e.text((d[1] + d[2]) / 2, 10.9, d[3], 6.5, 'fill="#ffffff" letter-spacing="1"')
	end
	-- the canopy in front (v 36..-8 = a 18..62)
	for _, a in { 18.4, 40, 61.6 } do e.rect(a - 0.3, 0, a + 0.3, 12, C.steel, 'opacity="0.95"') end
	e.rect(18, 12.0, 62, 12.4, "url(#slats)")
	e.rect(18, 12.4, 62, 14.6, C.copper)
	e.text(40, 13.5, "THE COPPER SPOON · CATERING VANS", 9, 'fill="#ffffff" letter-spacing="2" font-weight="700"')
	for _, a in { 27, 41, 55 } do e.rect(a - 4.35, 0.4, a + 4.35, 7.8, C.van, 'opacity="0.55" stroke="#9a9a9a" stroke-width="0.8" stroke-dasharray="3 2" rx="3"') end
	e.text(8, -2.6, "supplier trucks", 9, 'fill="#444"')
	e.text(40, -2.6, "three covered van stalls (vans shown faint)", 9, 'fill="#444"')

	-- Materials, colours, signage -----------------------------------------------------------------
	local my = wy + 33 * S + 56
	sh.text(20, my, "Colours", 15, 'font-weight="700"')
	local swatches = {
		{ "Ivory limestone", C.ivory, "#E8E0CE", "front house walls, window surrounds, base course" },
		{ "Charcoal brick", C.char, "#3E3D40", "kitchen hall walls, service-yard wall" },
		{ "Copper", C.copper, "#B87333", "mansard roof, cornice, canopies, lettering, lanterns" },
		{ "Wine", C.wine, "#6E2034", "the brand's accent: awning edge, van stripe, door pulls, menus" },
		{ "Walnut", C.walnut, "#6B4A33", "entrance doors, canopy ceilings, tasting table, pergola" },
		{ "Black steel", C.steel, "#222326", "window frames, railings, canopy posts" },
		{ "Stainless", C.stain, "#C9CDD1", "the kitchen: equipment, hoods, tables, walk-in doors" },
		{ "Herb green", C.herb, "#5F7A4A", "the kitchen herb garden and clipped bays" },
	}
	for i, sw in swatches do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local x, y = 20 + col * 360, my + 16 + row * 54
		sh.add(string.format('<rect x="%d" y="%d" width="64" height="42" rx="4" fill="%s" stroke="#999" stroke-width="0.8"/>', x, y, sw[2]))
		sh.text(x + 74, y + 15, sw[1] .. "  " .. sw[3], 12.5, 'font-weight="700" fill="#1d1d1d"')
		sh.text(x + 74, y + 33, sw[4], 11, 'fill="#555"')
	end
	sh.text(20, my + 16 + 4 * 54 + 16, "Distinct from the neighbours: Keystone navy, gold and red brick; WB Produce green and red; Brightwater white and teal; Star Laundry buff, cobalt and a red star.", 11, 'fill="#555"')

	local mx = 760
	sh.text(mx, my, "Materials", 15, 'font-weight="700"')
	sh.lines(mx, my + 24, {
		"Front house: dressed ivory limestone with a tooled base, carved window surrounds and a string course;",
		"   a copper standing-seam mansard roof with dormers and a copper cornice.",
		"Kitchen hall: charcoal-glazed brick on a limestone base; tall black-steel windows; a copper-capped",
		"   roof light along the kitchen; stainless exhaust fans and fridge condensers on the roof.",
		"Entrance: walnut-and-glass double doors, a copper canopy, two copper lanterns, a hanging oval sign,",
		"   clipped bay trees in copper planters.",
		"Van court: black-steel posts, a walnut-slat ceiling, a copper fascia with the name.",
		"Inside, guests: warm plaster, an oak herringbone floor, leather chairs, a walnut tasting table.",
		"Inside, kitchen: red quarry-tile floor, white tiled walls, stainless equipment under steel hoods.",
		"Outside: stone-paved terrace with a steel-and-walnut pergola and festoon lamps; limestone-edged herb",
		"   beds (rosemary, lavender, thyme); the service yard behind a charcoal-brick wall with copper gates.",
	}, 11.5, 19, 'fill="#333"')

	-- signage
	local gy = my + 16 + 4 * 54 + 50
	sh.text(20, gy, "Name and signage", 15, 'font-weight="700"')
	local function logo(cx, cy, r, ring, spoon, bg)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="%s" stroke-width="%.1f"/>', cx, cy, r, bg, ring, r * 0.09))
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="%s" stroke-width="%.1f" opacity="0.7"/>', cx, cy, r * 0.82, ring, r * 0.025))
		sh.add(string.format('<g transform="translate(%.1f,%.1f) rotate(-40)"><ellipse cx="0" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s"/><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s"/></g>', cx, cy, -r * 0.3, r * 0.2, r * 0.27, spoon, -r * 0.055, -r * 0.08, r * 0.11, r * 0.62, r * 0.05, spoon))
	end
	-- on charcoal
	sh.add(string.format('<rect x="20" y="%d" width="520" height="150" rx="6" fill="%s"/>', gy + 14, C.char))
	logo(96, gy + 89, 52, C.copper, C.copper, C.char)
	sh.text(170, gy + 86, "THE COPPER SPOON", 33, 'fill="#B87333" font-family="Didot, Bodoni MT, Georgia, serif" font-weight="700" letter-spacing="2"')
	sh.text(172, gy + 114, "CATERING CO.", 15, 'fill="#E8E0CE" letter-spacing="6" font-family="Didot, Bodoni MT, Georgia, serif"')
	sh.text(172, gy + 138, "Weddings · Private parties · Corporate events", 12, 'fill="#D08A4E" font-style="italic" font-family="Georgia, serif"')
	-- on ivory
	sh.add(string.format('<rect x="560" y="%d" width="520" height="150" rx="6" fill="%s" stroke="#c9bfa8"/>', gy + 14, C.ivory))
	logo(636, gy + 89, 52, C.copper, C.wine, C.ivory)
	sh.text(710, gy + 86, "THE COPPER SPOON", 33, 'fill="#8E5528" font-family="Didot, Bodoni MT, Georgia, serif" font-weight="700" letter-spacing="2"')
	sh.text(712, gy + 114, "CATERING CO.", 15, 'fill="#6E2034" letter-spacing="6" font-family="Didot, Bodoni MT, Georgia, serif"')
	sh.text(712, gy + 138, "Weddings · Private parties · Corporate events", 12, 'fill="#6B4A33" font-style="italic" font-family="Georgia, serif"')
	sh.lines(1100, gy + 34, {
		"The logo: a copper spoon in a fine double ring.",
		"The name in a classic high-contrast serif, in copper;",
		"\"CATERING CO.\" in spaced capitals beneath.",
		"In the game: AccanthisADFStd (Roblox's \"Bodoni\"),",
		"not used by any other business. A photo of the",
		"three candidate game fonts comes with this sheet.",
		"Signs: copper letters on the kitchen hall (Commerce",
		"Way), a hanging oval sign and the canopy at the",
		"entrance, the van court fascia, the vans.",
	}, 11.5, 18, 'fill="#333"')

	-- the van livery
	local vy = gy + 190
	sh.text(20, vy, "Catering van", 15, 'font-weight="700"')
	local vp = panel(sh, 30, vy + 10, 9, true, 9)
	van(vp, 0, 0, true)
	sh.text(30 + 21 * 9, vy + 40, "White, with a wine stripe and the copper logo and name. The game's van is 8.7 × 19.7, so the stalls are 14 wide.", 11.5, 'fill="#333"')
	sh.text(30 + 21 * 9, vy + 60, "Concept only: whether the catering jobs get their own van comes with the gameplay, for your approval.", 11.5, 'fill="#333"')

	-- why it isn't a warehouse; budget
	local ty = vy + 120
	sh.text(20, ty, "Why it reads as hospitality, not a warehouse", 15, 'font-weight="700"')
	sh.lines(20, ty + 22, {
		"· Guests only ever see the front house: real windows and doors at human scale, a canopy, lanterns, a hanging sign, a terrace and a herb garden.",
		"· No roll-up doors on the public sides: receiving and the van doors are on the Service Road side, the bins behind a brick wall on the south.",
		"· Warm materials (limestone, copper, walnut) and a pitched copper roof, against the flat roofs and cladding of the rest of Commerce Park.",
		"· From Commerce Way you see bakers and the plating line through the kitchen hall's windows: the food is the show.",
	}, 12, 19, 'fill="#333"')
	sh.text(860, ty, "Performance budget", 15, 'font-weight="700"')
	sh.lines(860, ty + 22, {
		"· About 1,300 parts in all (Star Laundry is 1,609); one model per kind of kitchen equipment, reused.",
		"· At most 20 lights, no shadow casters (as in the rest of Westbridge); festoon lamps glow without lights.",
		"· About 8 new images (one per generated equipment model), measured in a fresh session.",
		"· No particle effects (any later steam or heat shimmer would be near-only, like the laundry's).",
	}, 12, 19, 'fill="#333"')
	sh.write("docs/world/westbridge/10-copper-spoon-concept.svg")
end

------------------------------------------------------------------------------------------------
-- Sheet 11: the layout
local ROOMS = { -- u0, v0, u1, v1, zone, name, notes
	{ 0, 0, 24, 20, "guests", "Tasting and consultation room", "tasting table for 10 · consultation lounge" },
	{ 0, 20, 24, 36, "guests", "Reception and lobby", "reception desk · cake display · stair up" },
	{ 0, 36, 12, 54, "guests", "Event design studio", "sample tables, Brightwater linens" },
	{ 12, 36, 24, 46, "guests", "Guest WCs", "" },
	{ 12, 46, 24, 54, "staff", "Cleaning", "" },
	{ 24, 0, 42, 16, "food", "Pastry and bakery", "" },
	{ 42, 0, 68, 16, "food", "Plating and packaging", "" },
	{ 68, 0, 80, 16, "service", "Dispatch", "" },
	{ 24, 16, 68, 36, "food", "", "" }, -- the main kitchen, labelled inside
	{ 68, 16, 80, 26, "service", "Dish room", "" },
	{ 68, 26, 80, 36, "service", "Equipment store", "" },
	{ 24, 36, 34, 54, "staff", "Staff", "" },
	{ 34, 36, 46, 54, "store", "Dry store", "" },
	{ 46, 36, 56, 54, "cold", "Walk-in cooler", "" },
	{ 56, 36, 64, 54, "cold", "Freezer", "" },
	{ 64, 36, 80, 54, "service", "Receiving", "" },
}
local DOORS = { -- along a wall: { "u"|"v", fixed, from, to, label? }
	{ "u", 0, 25, 31, "Guest entrance" }, { "v", 0, 8, 16, "to the terrace" }, { "v", 54, 26.5, 29.5, "Staff door" },
	{ "u", 80, 3, 13, "Dispatch" }, { "u", 80, 20, 25, "Returns" }, { "u", 80, 28, 34, "Equipment" },
	{ "u", 80, 40, 52, "Receiving dock" },
	{ "v", 20, 9, 15 }, { "u", 24, 16.5, 19.5 }, { "v", 36, 4, 9 }, { "v", 36, 12.6, 15.6 },
	{ "v", 16, 36, 40 }, { "v", 16, 50, 56 }, { "u", 68, 4, 10 }, { "u", 68, 20, 24 }, { "u", 68, 29, 33 },
	{ "v", 26, 73, 77 }, { "v", 36, 28, 32 }, { "v", 36, 38, 42 }, { "v", 36, 49, 53 }, { "v", 36, 58, 62 },
	{ "v", 36, 64, 68 }, { "u", 64, 44, 48 }, { "u", 24, 48, 51 },
}
local FIX = { -- u0, v0, u1, v1, colour, label (size)
	-- tasting room
	{ 5, 7, 19, 11, "#6B4A33", "tasting table" }, { 1.5, 16.6, 8.5, 18.6, "#7a5a44", "sofa" }, { 3.6, 13.8, 6.4, 15.6, "#b59a7e", "" },
	{ 10.5, 15.8, 13, 18.3, "#7a5a44", "" }, { 1, 0.8, 6.5, 2.4, "#6B4A33", "" },
	-- lobby
	{ 10, 24, 12.5, 32, "#6B4A33", "desk" }, { 16, 20.6, 23.4, 22.2, "#cfe0e8", "cakes" }, { 0.9, 21, 2.7, 24, "#7a5a44", "" },
	-- event studio
	{ 1.5, 48, 10.5, 51.2, "#f0ebe0", "sample table" },
	-- guest WCs
	{ 12.4, 39.5, 23.6, 40.0, "#999999", "" }, { 17.8, 40.0, 18.2, 45.6, "#999999", "" },
	-- pastry
	{ 28, 5, 36, 9, C.marble, "marble bench" }, { 38.6, 1, 41.4, 6.4, "#7d8287", "deck oven" }, { 38.6, 7.2, 41.4, 11.6, "#7d8287", "rack oven" },
	{ 24.8, 9.5, 27, 11.7, "#9aa0a5", "" }, { 24.8, 12.6, 27, 14.8, "#9aa0a5", "mixers" }, { 28.5, 13.6, 31.5, 15.4, "#b8bec3", "proofer" },
	{ 32.2, 13.6, 35.4, 15.4, "#b8bec3", "chiller" }, { 26, 0.8, 36.5, 2.4, C.stain, "" },
	-- plating
	{ 44, 0.8, 66.4, 3, C.stain, "packing bench · carriers · labels" }, { 45, 6.5, 63, 9.5, C.stain, "plating line under heat lamps" },
	{ 43.4, 13, 49.5, 15.4, "#9aa0a5", "hot holding" }, { 57, 13, 61.5, 15.4, "#b8d0dc", "cold" }, { 62.2, 13, 67.4, 15.4, "#d9cbb7", "tray shelf" },
	-- dispatch
	{ 68.8, 0.8, 71.4, 6, "#c9b9a5", "" }, { 71.5, 13, 79.2, 15.3, "#6B4A33", "dispatch desk" },
	-- main kitchen
	{ 24.6, 18.6, 26.4, 34.4, C.stain, "" }, { 29.5, 23, 32.5, 33, "#cfe3cf", "veg" }, { 36, 23, 39, 33, "#efd3d3", "meat, fish" },
	{ 43, 22, 61, 25.5, "#8a8f94", "ranges · griddle · grill · fryers" }, { 43, 25.5, 61, 29, "#a2a7ac", "combi and convection ovens · braising pan · kettle" },
	-- dish room and equipment
	{ 69.5, 16.8, 73, 19.4, C.stain, "clean" }, { 73, 16.8, 76.5, 19.4, "#8a8f94", "machine" }, { 76.5, 16.8, 79.3, 19.4, C.stain, "soiled" },
	{ 69, 22.6, 72.4, 25.3, C.stain, "pot sink" },
	{ 68.8, 26.7, 79.4, 28.1, "#c9b9a5", "chafers · platters · cambros" }, { 68.8, 34.1, 79.4, 35.5, "#c9b9a5", "linens · glass racks · tables" },
	-- staff
	{ 24.6, 38, 26, 52.5, "#9a92b0", "" }, { 30.8, 38.6, 33.6, 45, "#6B4A33", "break table" }, { 30.8, 47, 34, 54, "#d8d3e3", "WC" },
	{ 26.4, 36.6, 27.8, 37.8, C.stain, "" },
	-- stores
	{ 34.6, 38.5, 35.9, 53.4, "#c9b9a5", "" }, { 39.4, 39, 40.8, 51.5, "#c9b9a5", "" }, { 44.4, 38.5, 45.5, 53.4, "#c9b9a5", "" },
	{ 46.6, 39, 47.8, 53.4, "#b8cfdc", "" }, { 54.2, 39, 55.4, 53.4, "#b8cfdc", "" }, { 56.6, 39, 57.8, 53.4, "#b8cfdc", "" },
	-- receiving
	{ 65, 38.6, 68, 43.4, "#cfe0e8", "linen cage" }, { 65, 49.5, 69, 52, "#6B4A33", "desk" }, { 69.6, 50.8, 72.2, 53.2, "#9aa0a5", "scale" },
}

local function layoutSheet()
	local sh = sheet(1560, 1620)
	sh.text(20, 36, "The Copper Spoon Catering Co. (site 7): site plan and interior layout, for approval", 22, 'font-weight="700"')
	sh.text(20, 60, "Ingredients come in on the south-east, are stored and prepared, cooked in the middle, plated and packed on the north, and leave by van on the east. Guests stay in the front house on the west.", 12.5, 'fill="#444"')

	-- Site plan (world coordinates), 3 px per stud ----------------------------------------------------
	local S = 3
	local X0, Z0, X1, Z1 = -598, -768, -380, -640
	sh.text(20, 96, "Site plan", 15, 'font-weight="700"')
	local sp = panel(sh, 20 - X0 * S, 108 - Z0 * S, S, false, 0)
	local function R(x0, z0, x1, z1, fill, extra) sp.rect(x0, z0, x1, z1, fill, extra) end
	R(X0, Z0, X1, Z1, C.grass)
	R(X0, -786, X1, -754, C.asphalt) -- Commerce Way
	R(-572, -754, -412, -749, C.walk)
	R(-594, Z0, -572, Z1, C.asphalt) -- the Westbridge Loop
	R(-412, Z0, -388, Z1, C.asphalt) -- the Service Road
	sp.line({ { -400, Z1 }, { -400, -754 } }, "#f5d76e", 1.2, 'stroke-dasharray="8 6"')
	sp.line({ { -583, Z1 }, { -583, -754 } }, "#f5d76e", 1.2, 'stroke-dasharray="8 6"')
	sp.line({ { X0, -770 }, { X1, -770 } }, "#f5d76e", 1.2)
	R(-572, -749, -556, -656, C.asphalt) -- the west lot
	for z = -737, -665, 9 do sp.line({ { -571, z }, { -557, z } }, "#ffffff", 0.8) end
	R(-571, -665, -557, -656, "#2e5fa8", 'opacity="0.6"')
	sp.text(-564, -660.5, "♿", 13, 'fill="#ffffff"')
	R(-556, -749, -552, -656, C.walk) -- the walkway
	R(-572, -656, -556, -650, "#8fb86a")
	R(-452, -749, -412, -656, C.apron)
	for _, z in { -729, -709, -689, -669 } do sp.line({ { -452, z }, { -412, z } }, "#8a8e94", 0.6) end
	R(-452, -656, -412, -650, "#8fb86a")
	R(-552, -650, -412, Z1, "#c7c2b6") -- Keystone beyond
	R(-522, -660.7, -474, -650, "#6b5a3e", 'opacity="0.55"')
	sp.text(-482, -644.5, "Keystone Foods (site 31) beyond: maples on its north bed", 11, 'fill="#333"')
	-- the terrace and forecourt
	R(-534, -747.5, -500, -733.5, C.paver, 'stroke="#b5ab96" stroke-width="0.8"')
	R(-532, -746, -514, -736, "none", 'stroke="#222326" stroke-width="1.2" stroke-dasharray="3 2"')
	for _, q in { { -527, -742 }, { -520, -742 }, { -506, -740 } } do sp.circle(q[1], q[2], 1.8, "#6B4A33") end
	for _, q in { { -536.5, -741 }, { -500.5, -741.5 } } do sp.circle(q[1], q[2], 4.2, "#4f7a3b", 'opacity="0.9"') end
	R(-552, -707, -533.5, -701, C.paver) -- the entry walk
	R(-550, -730, -536, -710, C.herb, 'opacity="0.85"')
	R(-550, -698, -536, -682, C.herb, 'opacity="0.85"')
	R(-506, -735.6, -460, -733.2, C.herb, 'opacity="0.85"')
	for _, q in { { -534.6, -709 }, { -534.6, -699 } } do sp.circle(q[1], q[2], 1.6, "#4C6B3A") end
	-- the building
	R(BX0, BZ0, BX0 + FH, BZ0 + BD, C.copper, 'stroke="#8E5528" stroke-width="1.2"')
	R(BX0 + 2.6, BZ0 + 2.6, BX0 + FH - 2.6, BZ0 + BD - 2.6, C.copperD)
	R(BX0 + FH, BZ0, BX0 + BW, BZ0 + BD, C.membrane, 'stroke="#3E3D40" stroke-width="1.6"')
	R(BX0 + 26, BZ0 + 22, BX0 + 66, BZ0 + 30, C.glass, 'stroke="#B87333" stroke-width="1"')
	for _, q in { { -484, -720 }, { -476, -720 }, { -470, -688 }, { -466, -688 } } do R(q[1] - 1.2, q[2] - 1.2, q[1] + 1.2, q[2] + 1.2, C.stain) end
	sp.text(BX0 + FH / 2, BZ0 + 27, "front house", 10, 'fill="#ffffff" font-weight="700"')
	sp.text(BX0 + 52, BZ0 + 14, "kitchen hall", 10, 'fill="#ffffff" font-weight="700"')
	sp.text(BX0 + 46, BZ0 + 26, "roof light", 8, 'fill="#1d1d1d"')
	-- the van court and vans, the receiving truck
	R(-452, -740, -430, -696, "url(#slats)", 'opacity="0.55" stroke="#B87333" stroke-width="2"')
	for _, zc in { -733, -719, -705 } do R(-451, zc - 4.35, -431.3, zc + 4.35, C.van, 'stroke="#6E2034" stroke-width="1" rx="2"') end
	R(-451, -690.8, -425, -681.2, "#f1f1f1", 'stroke="#555" stroke-width="1" stroke-dasharray="4 3"')
	sp.text(-438, -686, "supplier truck", 8, 'fill="#333"')
	-- the service yard
	R(-470, -674, -455, -662, C.char)
	sp.text(-462.5, -668, "bins", 8, 'fill="#ffffff"')
	R(-520, -673, -512, -671.5, C.steel)
	sp.text(-516, -669, "bikes", 8, 'fill="#333"')
	R(-505, -678, -501, -664, C.paver)
	sp.line({ { -552, -666 }, { -503, -666 }, { -503, -678 } }, "#6A4C93", 1.4, 'stroke-dasharray="4 3"')
	-- labels
	sp.text(-490, -778, "Commerce Way", 12, 'fill="#ffffff" font-weight="700"')
	sp.text(-583, -700, "Westbridge Loop", 11, 'fill="#ffffff" font-weight="700" transform="rotate(-90 ' .. string.format("%.1f %.1f", sp.X(-583), sp.Y(-700)) .. ')"')
	sp.text(-400, -700, "Service Road", 11, 'fill="#ffffff" font-weight="700" transform="rotate(-90 ' .. string.format("%.1f %.1f", sp.X(-400), sp.Y(-700)) .. ')"')
	sp.text(-564, -700, "customer parking", 10, 'fill="#ffffff" transform="rotate(-90 ' .. string.format("%.1f %.1f", sp.X(-564), sp.Y(-700)) .. ')"')
	sp.text(-517, -744, "terrace", 10, 'fill="#333"')
	sp.text(-543, -720, "herb garden", 9, 'fill="#ffffff"')
	sp.text(-543, -704, "entry", 9, 'fill="#333"')
	sp.text(-441, -744, "van court", 10, 'fill="#333"')
	sp.text(-432, -661, "apron", 9, 'fill="#333"')
	sp.text(-512, -662, "service yard", 10, 'fill="#333"')
	sp.circle(-452, -753.2, 1.4, "#f5d76e", 'stroke="#333" stroke-width="0.8"')
	sp.circle(-532, -753.2, 1.4, "#f5d76e", 'stroke="#333" stroke-width="0.8"')
	-- north arrow and scale
	local nx, ny = 20 + (X1 - X0) * S - 24, 108 + 30
	sh.add(string.format('<g transform="translate(%d,%d)"><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g>', nx, ny))
	local by = 108 + (Z1 - Z0) * S + 18
	sh.add(string.format('<g transform="translate(20,%d)"><rect width="150" height="6" fill="#fff" stroke="#222"/><rect width="75" height="6" fill="#222"/><text x="150" y="-4" font-size="11" text-anchor="end">50 studs</text></g>', by))
	sh.lines(20, by + 26, {
		"· Building 80 × 54 (x −532..−452, z −732..−678): 17 to Commerce Way's sidewalk,",
		"   20 to the parking walkway, 22 to Keystone's planting.",
		"· The van court canopy stands on the apron (22 deep, leaving 18 to the Service Road);",
		"   supplier trucks back up to the receiving door beside it.",
		"· Optional, your call: move the accessible parking space from the lot's south end",
		"   to opposite the entrance (a change to the approved lot).",
		"· Planting for approval: two small dogwoods on the terrace, clipped bays at the door,",
		"   herb beds. Nothing removed; Keystone's maples stay as they are.",
	}, 11.5, 18, 'fill="#333"')

	-- Suppliers map (world), 1.15 px per stud ------------------------------------------------------
	local mx0 = 20 + (X1 - X0) * S + 40
	sh.text(mx0, 96, "Suppliers and routes", 15, 'font-weight="700"')
	local MS = 1.15
	local MX0, MZ0, MX1, MZ1 = -610, -800, -215, -440
	local mp = panel(sh, mx0 - MX0 * MS, 108 - MZ0 * MS, MS, false, 0)
	mp.rect(MX0, MZ0, MX1, MZ1, C.grass)
	mp.rect(MX0, -786, MX1, -754, C.asphalt)
	mp.rect(MX0, -451, MX1, MZ1, C.asphalt)
	mp.rect(-594, MZ0, -572, MZ1, C.asphalt)
	mp.rect(-412, MZ0, -388, -451, C.asphalt)
	mp.rect(-452, -749, -412, -456, C.apron)
	mp.rect(-388, -650, -348, -456, C.apron)
	local function biz(x0, z0, x1, z1, fill, name, tc)
		mp.rect(x0, z0, x1, z1, fill, 'stroke="#333" stroke-width="0.8"')
		mp.text((x0 + x1) / 2, (z0 + z1) / 2, name, 10.5, string.format('fill="%s" font-weight="700"', tc or "#ffffff"))
	end
	biz(-552, -563, -452, -470, "#3f7d3a", "WB Produce")
	biz(-552, -650, -452, -556, "#26364f", "Keystone Foods")
	biz(-348, -642, -250, -552, "#e9f2f2", "Brightwater Linen", "#1f6f72")
	biz(-348, -540, -250, -462, "#d8c39a", "Star Laundry", "#203a8f")
	biz(BX0, BZ0, BX0 + BW, BZ0 + BD, C.copper, "The Copper Spoon")
	mp.rect(-452, -740, -430, -696, C.copperD, 'opacity="0.7"')
	mp.text(-500, -770, "Commerce Way", 9, 'fill="#ffffff"')
	mp.text(-480, -444, "Gateway Drive", 9, 'fill="#ffffff"')
	-- routes to the receiving door (x -452, z -686)
	mp.line({ { -452, -520 }, { -420, -520 }, { -420, -686 }, { -453, -686 } }, "#3f9d44", 2.4, 'marker-end="url(#ah-raw)"')
	mp.line({ { -452, -604 }, { -428, -604 }, { -428, -680 }, { -453, -680 } }, "#26364f", 2.4, 'marker-end="url(#ah-raw)"')
	mp.line({ { -388, -600 }, { -398, -600 }, { -398, -692 }, { -453, -692 } }, "#2a9d9f", 2.4, 'marker-end="url(#ah-raw)"')
	mp.line({ { -430, -730 }, { -404, -730 }, { -404, -762 }, { -330, -762 } }, FLOW.out, 2.8, 'marker-end="url(#ah-out)"')
	mp.text(-300, -770, "to events", 10, 'fill="#ffffff" font-weight="700"')
	local ly = 108 + (MZ1 - MZ0) * MS + 22
	sh.lines(mx0, ly, {
		"Green: fresh produce from WB Produce (about 170 studs by the Service Road).",
		"Navy: wholesale food from Keystone Foods, next door (about 90).",
		"Teal: table linens from Brightwater Linen, across the Service Road (about 110);",
		"   soiled table linen goes back the same way in bags (washed at Star Laundry).",
		"Copper: catering vans out to events (Town Hall, the Commons, the Community",
		"   Center, weddings, corporate clients) by Commerce Way.",
		"All deliveries arrive at the one receiving door, away from guests.",
	}, 11.5, 17, 'fill="#333"')

	-- Ground floor plan, 8 px per stud -----------------------------------------------------------
	local P = 8
	local gy = 108 + (Z1 - Z0) * S + 212
	sh.text(20, gy, "Ground floor", 15, 'font-weight="700"')
	local g = panel(sh, 20 + 6 * P, gy + 18 + 10 * P, P, false, 0)
	-- outside: terrace edge, van court, ramps
	g.rect(-6, -10, 0, 54, "#dfe7d6")
	g.rect(0, -10, 80, 0, "#dfe7d6")
	g.rect(80, -10, 104, 56, C.apron)
	g.rect(80, -8, 102, 36, "url(#slats)", 'opacity="0.35" stroke="#B87333" stroke-width="2"')
	for _, vv in { -8, 14, 36 } do g.rect(101.2, vv - 0.5, 102, vv + 0.5, C.steel) end
	for _, cv in { -1, 13, 27 } do
		g.rect(81.5, cv - 4.35, 101.2, cv + 4.35, C.van, 'stroke="#6E2034" stroke-width="1.2" rx="6"')
		g.text(91.3, cv, "van", 10, 'fill="#6E2034"')
	end
	g.rect(81, 41.25, 104, 50.75, "#f4f4f4", 'stroke="#555" stroke-width="1" stroke-dasharray="5 3"')
	g.text(93, 46, "supplier truck", 10, 'fill="#333"')
	g.rect(0, 54, 80, 56, "#dfe7d6")
	-- rooms
	for _, r in ROOMS do g.rect(r[1], r[2], r[3], r[4], C[r[5]], 'stroke="#333" stroke-width="1.6"') end
	g.rect(0, 0, BW, BD, "none", 'stroke="#222" stroke-width="5"')
	g.rect(24, 0, 24.01, 54, "none", 'stroke="#222" stroke-width="3"')
	-- the glazed window between the tasting room and the pastry kitchen
	g.rect(23.7, 3, 24.3, 13, C.glass, 'stroke="#2c4a5a" stroke-width="1"')
	-- exterior windows (north and west)
	for _, w in { { 2, 5 }, { 19, 22 }, { 26.5, 31 }, { 33, 37.5 }, { 44, 48.5 }, { 50.5, 55 }, { 57, 61.5 }, { 63.5, 66 } } do g.rect(w[1], -0.5, w[2], 0.5, C.glass, 'stroke="#2c4a5a" stroke-width="0.8"') end
	for _, a in { 4, 12, 43, 50 } do g.rect(-0.5, a - 1.7, 0.5, a + 1.7, C.glass, 'stroke="#2c4a5a" stroke-width="0.8"') end
	-- fixtures
	for _, f in FIX do
		g.rect(f[1], f[2], f[3], f[4], f[5], 'stroke="#555" stroke-width="0.7"')
		if f[6] ~= "" then
			local wide = f[3] - f[1] >= f[4] - f[2]
			local size = math.min(9, math.max(6.5, (wide and (f[3] - f[1]) or (f[4] - f[2])) * P / (#f[6] * 0.62)))
			local rot = wide and "" or string.format(' transform="rotate(-90 %.1f %.1f)"', g.X((f[1] + f[3]) / 2), g.Y((f[2] + f[4]) / 2))
			g.text((f[1] + f[3]) / 2, (f[2] + f[4]) / 2, f[6], string.format("%.1f", size), 'fill="#222"' .. rot)
		end
	end
	-- chairs at the tasting table, the hood outline, the stair, the island in the event studio
	for i = 0, 4 do
		g.rect(5.8 + i * 2.7, 5.6, 7.2 + i * 2.7, 6.6, "#9a7b5f")
		g.rect(5.8 + i * 2.7, 11.4, 7.2 + i * 2.7, 12.4, "#9a7b5f")
	end
	g.rect(42.4, 21.4, 61.6, 29.6, "none", 'stroke="#555" stroke-width="1.2" stroke-dasharray="6 3"')
	g.text(52, 21.0, "canopy hood over the island", 8, 'fill="#555"')
	-- the main stair: two flights and a half landing, in the lobby's south-east corner
	g.rect(16.4, 26.0, 23.6, 35.6, "#e7dcc6", 'stroke="#555" stroke-width="0.8"')
	for v = 29, 35, 1 do g.line({ { 16.4, v }, { 23.6, v } }, "#999", 0.8) end
	g.line({ { 20, 28.6 }, { 20, 35.6 } }, "#555", 1)
	g.text(20, 27.3, "stair", 8.5, 'fill="#222"')
	g.circle(6, 42, 3.2, "#f0ebe0", 'stroke="#555" stroke-width="0.8"')
	-- doors: a gap in the wall
	for _, d in DOORS do
		if d[1] == "u" then g.rect(d[2] - 0.7, d[3], d[2] + 0.7, d[4], "#fbfaf7", 'stroke="#B87333" stroke-width="1"')
		else g.rect(d[3], d[2] - 0.7, d[4], d[2] + 0.7, "#fbfaf7", 'stroke="#B87333" stroke-width="1"') end
	end
	-- room names
	local function name(u, v, str, sub, size)
		g.text(u, v, str, size or 11, 'fill="#111" font-weight="700"')
		if sub and sub ~= "" then g.text(u, v + 1.9, sub, 8.5, 'fill="#444"') end
	end
	name(12, 3.4, "Tasting and consultation", "French doors to the terrace")
	name(15, 14.6, "", "lounge")
	name(6.5, 33.6, "Reception and lobby", "")
	name(6, 38.4, "Event design studio", "")
	name(6, 45.8, "", "round sample table")
	name(18, 37.8, "Guest WCs", "", 9)
	name(18, 50, "Cleaning", "", 8.5)
	name(31, 3.9, "Pastry and bakery", "")
	name(55, 4.6, "Plating and packaging", "", 11)
	name(75, 9.6, "Dispatch", "carts · carriers")
	name(32.5, 20.4, "Prep", "")
	name(52, 31.6, "Hot line", "")
	name(27, 35.0, "", "hand-wash")
	name(75.6, 22.2, "Dish room", "")
	name(74, 31, "Equipment store", "")
	name(29, 39.4, "Staff", "lockers")
	name(40.5, 37.6, "Dry store", "", 10)
	name(51, 44, "Walk-in", "cooler")
	name(60, 44, "Freezer", "", 9.5)
	name(73, 45, "Receiving", "pallet staging")
	g.text(-3.2, 28, "Guest entrance", 9, string.format('fill="#6E2034" font-weight="700" transform="rotate(-90 %.1f %.1f)"', g.X(-3.2), g.Y(28)))
	g.text(28, 55.3, "Staff door", 9, 'fill="#6A4C93" font-weight="700"')
	g.text(12, -4, "Terrace and herb garden", 10, 'fill="#3d5a2a" font-weight="700"')
	g.text(91, -9, "Van court (covered)", 10, 'fill="#8E5528" font-weight="700"')
	-- flows
	g.flow({ { 96, 46 }, { 74, 46 }, { 66, 40 }, { 66, 32.6 }, { 44, 32.6 }, { 40.5, 37 } }, "raw")
	g.flow({ { 66, 32.6 }, { 51, 32.6 }, { 51, 37 } }, "raw")
	g.flow({ { 41, 32.6 }, { 35, 31 }, { 34, 26 } }, "raw")
	g.flow({ { 34, 18.6 }, { 53, 18.6 }, { 53, 12 }, { 64, 11.2 }, { 75, 6 }, { 81.6, 6 } }, "out")
	g.flow({ { 52, 21.5 }, { 52, 18.8 } }, "out")
	g.flow({ { 38, 12.6 }, { 38, 17.5 } }, "out")
	g.flow({ { 84, 22.5 }, { 78, 22.5 }, { 78, 18 }, { 71, 18 }, { 75, 30.5 }, { 83.5, 31 } }, "ret", true)
	g.flow({ { -6, 28 }, { 6, 28 }, { 9, 21.5 }, { 11, 15 } }, "guest")
	g.flow({ { 28, 57 }, { 28, 40 }, { 29.5, 37.2 }, { 29.5, 33.5 } }, "staff", true)

	-- Upper floor (front house), 8 px per stud ------------------------------------------------------
	local ux = 20 + 6 * P + 106 * P + 30
	sh.text(ux, gy, "Upper floor (front house)", 15, 'font-weight="700"')
	local up = panel(sh, ux, gy + 18 + 10 * P, P, false, 0)
	local UPR = {
		{ 0, 0, 12, 14, "staff", "Owner's office", "" },
		{ 12, 0, 24, 14, "staff", "Meeting room", "contracts" },
		{ 0, 14, 12, 38, "staff", "Events and sales", "4 desks · bookings wall" },
		{ 12, 14, 24, 26, "staff", "Head chef", "menus" },
		{ 12, 26, 24, 38, "staff", "", "" },
		{ 0, 38, 12, 54, "staff", "Admin", "bookings, accounts" },
		{ 12, 38, 24, 46, "staff", "Archive", "menus, samples" },
		{ 12, 46, 24, 54, "staff", "Kitchenette", "and WC" },
	}
	for _, r in UPR do
		up.rect(r[1], r[2], r[3], r[4], C[r[5]], 'stroke="#333" stroke-width="1.6"')
		if r[6] ~= "" then
			up.text((r[1] + r[3]) / 2, (r[2] + r[4]) / 2 - 0.9, r[6], 9.5, 'fill="#111" font-weight="700"')
			up.text((r[1] + r[3]) / 2, (r[2] + r[4]) / 2 + 1.1, r[7], 8, 'fill="#444"')
		end
	end
	up.rect(0, 0, FH, BD, "none", 'stroke="#222" stroke-width="5"')
	up.rect(16.4, 26.0, 23.6, 35.6, "#e7dcc6", 'stroke="#555" stroke-width="0.8"')
	for v = 29, 35, 1 do up.line({ { 16.4, v }, { 23.6, v } }, "#999", 0.8) end
	up.line({ { 20, 28.6 }, { 20, 35.6 } }, "#555", 1)
	up.text(14.2, 32, "landing", 8, string.format('fill="#444" transform="rotate(-90 %.1f %.1f)"', up.X(14.2), up.Y(32)))
	up.rect(23.7, 16, 24.3, 25, C.glass, 'stroke="#2c4a5a" stroke-width="1"')
	up.text(26.2, 20.5, "window over the kitchen", 8, string.format('fill="#2c4a5a" transform="rotate(-90 %.1f %.1f)"', up.X(26.2), up.Y(20.5)))
	for _, a in { 4, 12, 20 } do up.rect(a - 1.5, -0.5, a + 1.5, 0.5, C.glass, 'stroke="#2c4a5a" stroke-width="0.8"') end
	for _, a in { 4, 12, 20, 28, 36, 43, 50 } do up.rect(-0.5, a - 1.5, 0.5, a + 1.5, C.glass, 'stroke="#2c4a5a" stroke-width="0.8"') end

	-- legend
	local lx, ly2 = ux + 24 * P + 30, gy + 30
	sh.text(lx, ly2, "Key", 13, 'font-weight="700"')
	local keys = {
		{ C.guests, "Guests" }, { C.food, "Food production" }, { C.store, "Dry storage" }, { C.cold, "Cold storage" },
		{ C.service, "Dispatch, returns, receiving" }, { C.staff, "Staff and offices" },
	}
	for i, k in keys do
		sh.add(string.format('<rect x="%d" y="%d" width="18" height="12" fill="%s" stroke="#333" stroke-width="0.8"/>', lx, ly2 + 6 + i * 18, k[1]))
		sh.text(lx + 26, ly2 + 16 + i * 18, k[2], 11, 'fill="#222"')
	end
	local fy = ly2 + 6 + 7 * 18 + 10
	local fl = {
		{ "raw", false, "Ingredients in" }, { "out", false, "Food out" }, { "ret", true, "Returns (used equipment)" },
		{ "guest", false, "Guests" }, { "staff", true, "Staff" },
	}
	for i, k in fl do
		local y = fy + (i - 1) * 18
		sh.add(string.format('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="2.6" %s marker-end="url(#ah-%s)"/>', lx, y, lx + 30, y, FLOW[k[1]], k[2] and 'stroke-dasharray="6 4"' or "", k[1]))
		sh.text(lx + 38, y + 4, k[3], 11, 'fill="#222"')
	end
	sh.add(string.format('<rect x="%d" y="%d" width="18" height="6" fill="#fbfaf7" stroke="#B87333" stroke-width="1"/>', lx, fy + 5 * 18 + 2))
	sh.text(lx + 26, fy + 5 * 18 + 9, "Door", 11, 'fill="#222"')
	sh.add(string.format('<rect x="%d" y="%d" width="18" height="5" fill="%s" stroke="#2c4a5a" stroke-width="0.8"/>', lx, fy + 6 * 18 + 2, C.glass))
	sh.text(lx + 26, fy + 6 * 18 + 9, "Window", 11, 'fill="#222"')

	-- The ten areas, flows and gameplay -------------------------------------------------------------
	local ty = gy + 18 + 75 * P
	sh.text(20, ty, "The ten areas you asked for", 15, 'font-weight="700"')
	sh.lines(20, ty + 22, {
		"1. Commercial kitchen: the hot line, a back-to-back island under one canopy hood, open to the roof light.",
		"2. Food preparation: separate vegetable and meat-and-fish tables, prep sinks along the wall.",
		"3. Ovens and cooking: ranges, griddle, grill, fryers; combi and convection ovens, braising pan, kettle.",
		"4. Walk-in cooler and dry storage: side by side, plus a freezer, all opening off the back aisle.",
		"5. Baking and desserts: the pastry kitchen, with its own ovens, mixers, proofer and chiller.",
		"6. Plating and packaging: a plating line under heat lamps, a packing bench, hot and cold holding.",
		"7. Catering equipment storage: chafers, platters, cambros, glass racks, linens, folding tables.",
		"8. Client consultation and tasting: the corner room on Commerce Way, glass into the pastry kitchen.",
		"9. Reception and offices: the lobby downstairs; owner, events and sales, head chef, admin upstairs.",
		"10. Catering van loading: a covered van court with three stalls and its own doors.",
	}, 12, 19, 'fill="#333"')
	local cx = 800
	sh.text(cx, ty, "How it works (for the future jobs)", 15, 'font-weight="700"')
	sh.lines(cx, ty + 22, {
		"· One way through: receiving → storage → prep → cooking → plating and packing → dispatch → vans.",
		"· Used equipment comes back through its own Returns door to the dish room, never through dispatch;",
		"   once clean it goes to the equipment store, which has its own door to the vans.",
		"· Raw meat and fish are prepared apart from vegetables, and kept apart from finished food.",
		"· Staff come in by the south door, past the lockers and a hand-wash sink, straight into the kitchen.",
		"· Guests never enter the kitchen: they see it through glass (the pastry kitchen, the windows outside).",
		"· Cooking runs on its own timers, like the laundry machines: ovens, proofer and chiller let players",
		"   prepare the next dish meanwhile. Every station gets Station, StationNumber and Area labels.",
		"· Aisles at least 3.5 wide (5 to 7 round the hot line), with a working spot at every station,",
		"   checked with the same walkability map as Star Laundry before you see it built.",
		"· Future jobs: food preparation, cooking, deliveries, private parties, corporate events, weddings",
		"   and full-service contracts (each with its pay and XP for your approval).",
	}, 12, 19, 'fill="#333"')
	sh.write("docs/world/westbridge/11-copper-spoon-layout.svg")
end

conceptSheet()
layoutSheet()
