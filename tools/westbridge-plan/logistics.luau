-- (Milestone 12.3, CONCEPT for review) Site 10, the logistics hub: draws the concept sheet (the
-- street front, the dock front, the brand, colours, materials, signs and livery) and the layout
-- sheet (the site plan with every vehicle route and each dock's back-in from logistics-checks, the
-- ground floor with the parcel flow, the office's upper floor, and the neighbours).
-- Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/logistics
-- Writes docs/world/westbridge/20-logistics-concept.svg and 21-logistics-layout.svg.
-- World studs as in the greybox: north is -Z (drawn up), east is +X. Ground top is 0.

local fs = require("@lune/fs")
local sim = require("./truck-sim")
local P = require("./logistics-plan")
local V = sim.vehicles

local C = {
	red = "#B8282E", redD = "#8E1E23", redL = "#E9C6C7",
	graphite = "#2F3236", graphiteL = "#4A4E53", steel = "#B9BEC3", steelD = "#9AA0A6", steelL = "#D5D9DD",
	white = "#F6F6F4", plinth = "#8F9398", glass = "#9DB7C6", glassD = "#7F9CAD", yellow = "#F2C230",
	asphalt = "#6F6F73", court = "#CBCDCF", well = "#A3A7AC", walk = "#CDD0D4", paver = "#D8CDB4",
	grass = "#8FB86A", lawn = "#9BC277", hedge = "#4F7A3B", tree = "#3F6B32", treeL = "#5E8C46",
	ground = "#8B8F86", text = "#1D1D1D", truck = "#F4F4F2", roof = "#9EA4AB", office = "#DCE0E5",
	sky = "#EEF3F7", grey = "#D9D9D9", sawyer = "#E9E3D6",
	-- plan zones
	dockZ = "#E4E7EA", sortZ = "#FBE3D6", zoneZ = "#FFF4C7", rackZ = "#E6E9F2", xdockZ = "#E0F0EC",
	officeZ = "#EFEAF5", staffZ = "#E9E6E1", courierZ = "#F3E1E1",
}
local FLOW = {
	truck = "#2F6FB0", courier = "#6A4C93", walk = "#2E8B57", bike = "#0E9DBF", parcel = "#B8282E",
	pallet = "#3E3C40", sawyer = "#B07A2A",
}
local BRAND = 'font-family="Titillium Web, Segoe UI, Arial, sans-serif" font-weight="700"'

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
		local pats = {
			'<pattern id="rib" width="4" height="10" patternUnits="userSpaceOnUse"><rect width="4" height="10" fill="#B9BEC3"/><path d="M3.4,0 V10" stroke="#9AA0A6" stroke-width="1"/><path d="M1.2,0 V10" stroke="#CDD1D5" stroke-width="0.5"/></pattern>',
			'<pattern id="ribR" width="4" height="10" patternUnits="userSpaceOnUse"><rect width="4" height="10" fill="#B8282E"/><path d="M3.4,0 V10" stroke="#8E1E23" stroke-width="1"/></pattern>',
			'<pattern id="pavers" width="8" height="8" patternUnits="userSpaceOnUse"><rect width="8" height="8" fill="#D8CDB4"/><path d="M0,7.6 H8 M7.6,0 V8" stroke="#B8AD94" stroke-width="0.7"/></pattern>',
			'<pattern id="rollup" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#6A6E74"/><path d="M0,2.6 H10" stroke="#4E5257" stroke-width="0.7"/></pattern>',
			'<pattern id="hatchS" width="7" height="7" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V7" stroke="#B07A2A" stroke-width="1.4" opacity="0.55"/></pattern>',
			'<pattern id="hatchK" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(-45)"><path d="M0,0 V6" stroke="#F2C230" stroke-width="2" opacity="0.9"/></pattern>',
			'<pattern id="zebra" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="3" height="6" fill="#ffffff" opacity="0.9"/></pattern>',
			'<pattern id="lawnP" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#8FB86A"/><path d="M1,5 l1,-2 M4,4 l1,-2" stroke="#7BA05B" stroke-width="0.6"/></pattern>',
			'<pattern id="rack" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#E6E9F2"/><path d="M0,0 H6 M0,3 H6" stroke="#7E8BB0" stroke-width="0.6"/></pattern>',
		}
		for _, d in pats do table.insert(defs, d) end
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s</defs><rect width="%d" height="%d" fill="#fbfaf7"/>', s.W, s.H, s.W, s.H, table.concat(defs), s.W, s.H)
		fs.writeFile(path, head .. table.concat(s.out, "\n") .. "</svg>")
		print(path, s.W .. "x" .. s.H)
	end
	return s
end

-- A front-view panel: X(a) = ox + (a - a0) * sc, heights up from the ground.
local function panel(sh, ox, oy, sc, a0, top)
	local p = { sc = sc }
	local function X(a) return ox + (a - a0) * sc end
	local function Y(b) return oy + (top - b) * sc end
	p.X, p.Y = X, Y
	function p.rect(xa, b0, xb, b1, fill, extra)
		local x0, x1 = X(math.min(xa, xb)), X(math.max(xa, xb))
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
	function p.arc(cx, cz, r, a0, a1, stroke, w, extra) -- degrees, 0 = east, 90 = south
		local pts = {}
		for i = 0, 24 do
			local a = math.rad(a0 + (a1 - a0) * i / 24)
			table.insert(pts, { cx + math.cos(a) * r, cz + math.sin(a) * r })
		end
		p.line(pts, stroke, w, extra)
	end
	function p.text(x, z, str, size, extra)
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(x), Y(z), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.flow(pts, kind, dashed, w)
		p.line(pts, FLOW[kind], w or 2.6, string.format('marker-end="url(#ah-%s)" %s opacity="0.92"', kind, dashed and ('stroke-dasharray="' .. dashed .. '"') or ""))
	end
	function p.tag(x, z, n, col, r)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" stroke="#ffffff" stroke-width="1.5"/>', X(x), Y(z), r or 9, col or C.red))
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="10.5" text-anchor="middle" dominant-baseline="central" fill="#ffffff" font-weight="800">%s</text>', X(x), Y(z), esc(n)))
	end
	function p.tree(x, z, r)
		p.circle(x, z, r, C.tree, 'fill-opacity="0.75"')
		p.circle(x - r * 0.3, z - r * 0.3, r * 0.55, C.treeL, 'fill-opacity="0.6"')
	end
	return p
end

-- The logo, "the junction": three routes converging into one arrow, white on a red square.
local function logo(sh, cx, cy, s, bg, fg)
	if bg then
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s"/>', cx - s / 2, cy - s / 2, s, s, s * 0.14, bg))
	end
	local w = s * 0.085
	local jx, jy = cx + 0.02 * s, cy
	for _, dy in { -0.24, 0, 0.24 } do
		sh.add(string.format('<path d="M%.1f,%.1f C%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="none" stroke="%s" stroke-width="%.1f" stroke-linecap="round"/>',
			cx - 0.34 * s, cy + dy * s, cx - 0.14 * s, cy + dy * s, cx - 0.1 * s, jy, jx, jy, fg, w))
	end
	sh.add(string.format('<path d="M%.1f,%.1f H%.1f" stroke="%s" stroke-width="%.1f" stroke-linecap="round"/>', jx, jy, cx + 0.22 * s, fg, w))
	sh.add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="%s"/>', cx + 0.2 * s, cy - 0.13 * s, cx + 0.37 * s, cy, cx + 0.2 * s, cy + 0.13 * s, fg))
end
local function wordmark(sh, x, y, size, col, anchor)
	local a = anchor or "start"
	sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="%s" fill="%s" letter-spacing="%.1f" %s>JUNCTION</text>', x, y, size, a, col, size * 0.06, BRAND))
	sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="%s" fill="%s" letter-spacing="%.1f" %s>FREIGHT &amp; PARCEL</text>', x, y + size * 0.62, size * 0.36, a, col, size * 0.09, BRAND))
end

------------------------------------------------------------------------------------------------
-- Front-view helpers
local function window(p, a0, a1, h0, h1, bars)
	p.rect(a0 - 0.3, h0 - 0.3, a1 + 0.3, h1 + 0.3, C.graphite)
	p.rect(a0, h0, a1, h1, C.glass)
	p.rect(a0, h0 + (h1 - h0) * 0.55, a1, h1, C.glassD, 'opacity="0.35"')
	for i = 1, (bars or 0) do
		local a = a0 + (a1 - a0) * i / ((bars or 0) + 1)
		p.line({ { a, h0 }, { a, h1 } }, C.graphite, 1.1)
	end
end
local function treeFront(p, a, h, r)
	p.rect(a - 0.35, 0, a + 0.35, h - r * 0.6, "#6B4F36")
	p.circle(a, h, r, C.tree, 'fill-opacity="0.78"')
	p.circle(a - r * 0.35, h + r * 0.25, r * 0.6, C.treeL, 'fill-opacity="0.55"')
end
local function streetLamp(p, a)
	p.rect(a - 0.25, 0, a + 0.25, 13, C.graphite)
	p.rect(a - 1.3, 12.6, a + 0.25, 13.2, C.graphite)
	p.circle(a - 1.0, 12.4, 0.3, "#FFE3A0")
end
local function wheel(p, a, b, r) p.circle(a, b, r, "#26282B") p.circle(a, b, r * 0.45, "#8C9096") end
-- Side views, the front to the right when right = true. Base heights are the vehicle's own.
local function vanSide(p, a0, right, lift)
	lift = lift or 0
	local L = 19.7
	local function A(t) return right and a0 + t or a0 + L - t end
	p.poly({ { A(0), 1.2 + lift }, { A(0), 9.2 + lift }, { A(14.6), 9.2 + lift }, { A(17.2), 6.2 + lift }, { A(L), 5.2 + lift }, { A(L), 1.2 + lift } }, C.truck, 'stroke="#8a8a8a" stroke-width="0.8"')
	p.rect(A(0), 1.2 + lift, A(L), 2.6 + lift, C.red)
	p.poly({ { A(15.0), 8.6 + lift }, { A(16.9), 6.3 + lift }, { A(15.0), 6.3 + lift } }, C.glassD)
	p.text((A(1) + A(13)) / 2, 5.4 + lift, "JUNCTION", 5.6, 'fill="#B8282E" ' .. BRAND)
	wheel(p, A(3.6), 1.2 + lift, 1.25)
	wheel(p, A(16.0), 1.2 + lift, 1.25)
end
local function boxSide(p, a0, right, lift)
	lift = lift or 0
	local L = 30.8
	local function A(t) return right and a0 + t or a0 + L - t end
	p.rect(A(0), 2.2 + lift, A(23), 12.4 + lift, C.truck, 'stroke="#8a8a8a" stroke-width="0.8"')
	p.rect(A(0), 2.2 + lift, A(23), 4.4 + lift, C.red)
	p.text((A(2) + A(21)) / 2, 8.6 + lift, "JUNCTION", 8.5, 'fill="#B8282E" ' .. BRAND)
	p.text((A(2) + A(21)) / 2, 6.2 + lift, "FREIGHT & PARCEL", 3.6, 'fill="#2F3236" ' .. BRAND)
	p.poly({ { A(23.4), 1.6 + lift }, { A(23.4), 10.4 + lift }, { A(27.6), 10.4 + lift }, { A(30.8), 6.6 + lift }, { A(30.8), 1.6 + lift } }, C.white, 'stroke="#8a8a8a" stroke-width="0.8"')
	p.poly({ { A(27.4), 9.8 + lift }, { A(30.2), 6.8 + lift }, { A(27.4), 6.8 + lift } }, C.glassD)
	wheel(p, A(4.5), 1.4 + lift, 1.5)
	wheel(p, A(26.8), 1.4 + lift, 1.5)
end
local function pupSide(p, a0, right, lift)
	lift = lift or 0
	-- a day cab (13.9 long) towing a 28-ft pup; a0 is the trailer's rear
	local function A(t) return right and a0 + t or a0 - t end
	local t0, t1 = 0, 28
	p.rect(A(t0), 4.4 + lift, A(t1), 13.4 + lift, C.truck, 'stroke="#8a8a8a" stroke-width="0.8"')
	p.rect(A(t0), 4.4 + lift, A(t1), 6.0 + lift, C.red)
	p.text((A(t0 + 2) + A(t1 - 2)) / 2, 9.6 + lift, "JUNCTION", 9.5, 'fill="#B8282E" ' .. BRAND)
	wheel(p, A(3), 1.5 + lift, 1.5)
	p.rect(A(25), 2.4 + lift, A(27), 4.4 + lift, C.graphite)
	-- the cab
	p.poly({ { A(28.6), 1.6 + lift }, { A(28.6), 11.0 + lift }, { A(37.4), 11.0 + lift }, { A(39.6), 8.4 + lift }, { A(40.4), 1.6 + lift } }, C.red, 'stroke="#6d1a1d" stroke-width="0.8"')
	p.poly({ { A(35.2), 10.4 + lift }, { A(39.0), 8.4 + lift }, { A(35.2), 7.6 + lift } }, C.glassD)
	wheel(p, A(30.4), 1.5 + lift, 1.6)
	wheel(p, A(37.6), 1.5 + lift, 1.6)
end
local function cargoBike(p, a0, right)
	local function A(t) return right and a0 + t or a0 - t end
	wheel(p, A(1.2), 1.1, 1.1)
	wheel(p, A(7.4), 1.1, 1.1)
	p.rect(A(0.2), 2.4, A(4.4), 6.2, C.red, 'stroke="#6d1a1d" stroke-width="0.6"')
	p.line({ { A(1.2), 1.1 }, { A(4.6), 2.3 }, { A(7.4), 1.1 } }, C.graphite, 1.4)
	p.line({ { A(4.6), 2.3 }, { A(5.6), 5.4 } }, C.graphite, 1.4)
	p.line({ { A(5.6), 5.4 }, { A(6.8), 5.8 } }, C.graphite, 1.4)
	p.line({ { A(7.4), 1.1 }, { A(6.6), 5.8 }, { A(7.2), 6.4 } }, C.graphite, 1.4)
end

------------------------------------------------------------------------------------------------
-- SHEET 20: the concept
------------------------------------------------------------------------------------------------
local function conceptSheet()
	local sh = sheet(1600, 1200)
	sh.text(40, 46, "Site 10 · Junction Freight & Parcel · concept for review", 26, 'fill="#1d1d1d" font-weight="700"')
	sh.text(40, 72, "The logistics hub on Commerce Way's north side: freight in by truck at the side court, parcels out by van, car and cargo bike. Not built; nothing changes until you approve.", 13, 'fill="#555"')
	logo(sh, 1530, 52, 52, C.red, "#ffffff")

	-- A. The street front (south, from Commerce Way) ---------------------------------------------
	local A0, A1 = -396, -200
	local pa = panel(sh, 40, 130, 4.0, A0, 36)
	sh.text(40, 118, "A · The street front, from Commerce Way (looking north)", 15, 'fill="#1d1d1d" font-weight="700"')
	pa.rect(A0, 0, A1, 36, C.sky)
	pa.rect(A0, -1.2, A1, 0, C.ground)
	-- the north arm and the corner
	pa.rect(A0, -0.2, -388, 0, C.asphalt)
	pa.text(-392, 2.2, "Service Road", 7, 'fill="#555" ')
	-- the court behind its planted strip: a pup at dock 4, side-on
	pupSide(pa, P.FACE - 1.6, false, 0)
	pa.rect(-368, 0, -292, 1.2, C.plinth)
	pa.rect(-368, 1.2, -292, 1.5, C.graphite)
	for _, a in { -360, -337, -314 } do treeFront(pa, a, 12.5, 4.2) end
	pa.text(-330, 21.5, "TRUCK COURT (beyond the planted strip)", 7.5, 'fill="#2F3236" font-weight="700"')
	-- the hub: plinth, ribbed cladding, red band, clerestory, sign
	local H0, H1 = P.HUB.x0, P.HUB.x1
	pa.rect(H0, 0, H1, 32, "url(#rib)")
	pa.rect(H0, 0, H1, 3.6, C.plinth)
	pa.rect(H0, 29, H1, 32, "url(#ribR)")
	pa.rect(H0, 32, H1, 32.4, C.graphite)
	for i = 0, 3 do window(pa, H0 + 2 + i * 8.6, H0 + 8.6 + i * 8.6, 23.0, 26.0, 1) end
	-- the drivers' door and window at the south-west corner
	pa.rect(-290.6, 0.8, -287.4, 8.2, C.graphite)
	pa.rect(-290.2, 0.8, -287.8, 7.8, C.glassD)
	window(pa, -286.4, -282.0, 3.6, 7.2, 0)
	pa.rect(-291.4, 8.4, -281.2, 9.0, C.red)
	pa.text(-286.3, 10.2, "DRIVERS", 4.2, 'fill="#2F3236" ' .. BRAND)
	-- the name on the high bay
	logo(sh, pa.X(-287.4), pa.Y(16.4), 6.6 * 4.0, C.red, "#ffffff")
	wordmark(sh, pa.X(-283.4), pa.Y(16.2), 16.5, C.red, "start")
	-- the glazed office corner, two storeys
	local O0, O1 = P.OFFICE.x0, H1
	pa.rect(O0, 0, O1, 22, C.graphite)
	window(pa, O0 + 0.8, O1 - 0.8, 1.0, 10.2, 5)
	window(pa, O0 + 0.8, O1 - 0.8, 12.4, 21.0, 5)
	pa.rect(O0, 10.6, O1, 12.0, C.red)
	-- the entrance canopy and door
	pa.rect(-252, 9.4, -238, 10.2, C.red)
	pa.rect(-248.4, 1.0, -241.6, 8.6, C.graphiteL)
	pa.rect(-248.0, 1.0, -245.1, 8.2, C.glass)
	pa.rect(-244.9, 1.0, -242.0, 8.2, C.glass)
	pa.text(-245, 11.4, "PARCEL COUNTER", 3.6, 'fill="#F6F6F4" ' .. BRAND)
	-- the courier canopy beyond, end-on, and the courier entrance
	pa.rect(P.CANOPY.x0, 0, P.CANOPY.x0 + 0.6, 12.0, C.graphite)
	pa.rect(P.CANOPY.x1 - 0.6, 0, P.CANOPY.x1, 12.0, C.graphite)
	pa.rect(P.CANOPY.x0, 11.4, P.CANOPY.x1 + 0.6, 13.6, C.red)
	pa.text((P.CANOPY.x0 + P.CANOPY.x1) / 2, 12.5, "COURIERS", 3.8, 'fill="#ffffff" ' .. BRAND)
	vanSide(pa, -224.0, true, 0)
	pa.rect(-208.4, 0, -207.8, 7.6, C.graphite)
	pa.rect(-212.6, 5.4, -203.6, 8.6, C.red)
	pa.text(-208.1, 7.0, "COURIERS & VANS IN", 2.9, 'fill="#ffffff" ' .. BRAND)
	treeFront(pa, -202, 11.5, 3.6)
	-- the monument and the forecourt trees
	pa.rect(-282, 0, -270, 5.2, C.red)
	pa.rect(-282, 5.2, -270, 5.6, C.graphite)
	sh.text(pa.X(-276), pa.Y(3.0), "JUNCTION", 9, 'text-anchor="middle" fill="#ffffff" ' .. BRAND)
	for _, a in { -298.5, -264 } do treeFront(pa, a, 11.0, 3.4) end
	streetLamp(pa, -316)
	streetLamp(pa, -232)
	pa.line({ { A0, 0 }, { A1, 0 } }, "#555", 1.2)
	-- dimensions
	pa.line({ { H0, -3.0 }, { H1, -3.0 } }, "#555", 0.8)
	pa.text((H0 + H1) / 2, -4.6, "the hub 66 (and 60 deep), parapet 32", 8, 'fill="#333" ')
	pa.line({ { -388, -3.0 }, { H0, -3.0 } }, "#2F6FB0", 0.8, 'stroke-dasharray="3 2"')
	pa.text(-340, -4.6, "the truck court, 96 from the dock face to the arm", 8, 'fill="#2F6FB0" ')

	-- B. The dock front (west, from the Service Road) --------------------------------------------
	local zN, zS = -884, -790
	local pb = panel(sh, 880, 130, 6.4, 0, 36)
	local function B(z) return z - zN end -- north on the left
	sh.text(880, 118, "B · The dock front, from the Service Road (looking east)", 15, 'fill="#1d1d1d" font-weight="700"')
	pb.rect(0, -4.2, zS - zN, 36, C.sky)
	pb.rect(0, -4.6, zS - zN, 0, C.ground)
	-- the truck well along the dock face: 3.8 below the court
	pb.rect(B(P.HUB.z0 - 1), -3.8, B(P.HUB.z1 + 2), 0, C.well)
	pb.rect(B(P.HUB.z0 - 1), -4.2, B(P.HUB.z1 + 2), -3.8, C.graphite)
	local hz0, hz1 = B(P.HUB.z0), B(P.HUB.z1)
	pb.rect(hz0, 0, hz1, 32, "url(#rib)")
	pb.rect(hz0, 0, hz1, 3.6, C.plinth)
	pb.rect(hz0, 29, hz1, 32, "url(#ribR)")
	pb.rect(hz0, 32, hz1, 32.4, C.graphite)
	-- the dock canopy
	pb.rect(hz0 + 2, 14.6, hz1 - 6, 15.6, C.graphite)
	for _, d in P.DOCKS do
		local a = B(d.z)
		pb.rect(a - 5.6, -3.8, a + 5.6, 13.4, C.red) -- the shelter's frame
		pb.rect(a - 4.5, 0, a + 4.5, 10.8, "url(#rollup)")
		pb.rect(a - 4.9, -3.8, a - 4.1, -1.2, "#26282B")
		pb.rect(a + 4.1, -3.8, a + 4.9, -1.2, "#26282B")
		pb.rect(a - 2.2, 16.6, a + 2.2, 20.6, C.red)
		pb.text(a, 18.6, d.n, 15, 'fill="#ffffff" ' .. BRAND)
		pb.circle(a + 6.4, 12.2, 0.45, "#FFE3A0")
		pb.text(a, -2.1, d.use, 5.5, 'fill="#ffffff" font-weight="700"')
	end
	-- a pup at dock 2, seen from its end: just the trailer's back in the shelter
	pb.rect(B(-838) - 4.75, -2.4, B(-838) + 4.75, 9.4, C.truck, 'stroke="#8a8a8a" stroke-width="0.8" opacity="0.92"')
	pb.rect(B(-838) - 4.75, -2.4, B(-838) + 4.75, -1.0, C.red, 'opacity="0.92"')
	pb.text(B(-838), 4.0, "PUP AT DOCK 2", 5.5, 'fill="#2F3236" font-weight="700"')
	-- the name, facing the Service Road
	logo(sh, pb.X(B(-846)), pb.Y(25.2), 5.6 * 6.4, C.red, "#ffffff")
	wordmark(sh, pb.X(B(-842)), pb.Y(25.2), 25, C.red, "start")
	pb.text(B(-812), 24.4, "DOCKS 1–4", 9, 'fill="#2F3236" ' .. BRAND)
	pb.text(B(-812), 21.4, "drivers check in at the south-west corner", 6.2, 'fill="#2F3236" ')
	-- the courier lane's crossing north of the court, and the rear hedge
	pb.rect(B(-880), 0, B(-878), 4.6, C.hedge)
	pb.text(B(-869), 2.2, "courier lane", 6, 'fill="#6A4C93" font-weight="700"')
	treeFront(pb, B(-879), 13, 4)
	pb.line({ { 0, 0 }, { zS - zN, 0 } }, "#555", 1.2)
	pb.line({ { hz0, -6.4 }, { hz1, -6.4 } }, "#555", 0.8)
	pb.text((hz0 + hz1) / 2, -7.6, "60, four docks 14 apart (doors 9 × 10.8, floor 3.8 above the well)", 7.5, 'fill="#333" ')

	-- C. The brand ---------------------------------------------------------------------------------
	local y0 = 430
	sh.text(40, y0, "C · Name, logo and lettering", 15, 'fill="#1d1d1d" font-weight="700"')
	logo(sh, 110, y0 + 78, 104, C.red, "#ffffff")
	wordmark(sh, 182, y0 + 82, 54, C.red)
	logo(sh, 110, y0 + 196, 64, nil, C.red)
	wordmark(sh, 160, y0 + 196, 30, C.graphite)
	logo(sh, 430, y0 + 196, 64, C.graphite, "#ffffff")
	wordmark(sh, 476, y0 + 196, 30, C.graphite)
	sh.lines(40, y0 + 262, {
		"The junction: three routes meeting and leaving as one arrow (freight from the roads between towns,",
		"sorted here, going out as one delivery). White on red, red on white, or white on graphite.",
		"Lettering: Titillium Web Bold (built into Roblox; no other Westbridge business uses it), capitals,",
		"slightly spaced. Signs: plain names, big enough to read on a phone from the street.",
	}, 12, 17, 'fill="#333"')

	-- D. Colours and materials ---------------------------------------------------------------------
	local cx0 = 700
	sh.text(cx0, y0, "D · Colours and materials", 15, 'fill="#1d1d1d" font-weight="700"')
	local sw = {
		{ C.red, "Junction red", "the brand: fascia band, dock frames, signs" },
		{ C.graphite, "Graphite", "office frames, plinth trim, canopies" },
		{ C.steel, "Steel grey", "ribbed cladding (Keystone's material, lighter)" },
		{ C.white, "White", "lettering, van and truck bodies" },
		{ C.plinth, "Concrete", "the 3.6-high precast plinth" },
		{ C.yellow, "Safety yellow", "dock and yard markings only, never the brand" },
	}
	for i, s in sw do
		local yy = y0 + 22 + (i - 1) * 34
		sh.box(cx0, yy, 46, 26, s[1], 'stroke="#999" stroke-width="0.6"')
		sh.text(cx0 + 56, yy + 11, s[2], 12.5, 'fill="#1d1d1d" font-weight="700"')
		sh.text(cx0 + 56, yy + 24, s[3], 11, 'fill="#555"')
	end
	sh.lines(cx0, y0 + 236, {
		"No neighbour uses red as its brand: Lakeside is plum, Brightwater teal,",
		"Sawyer ochre and slate, the academy green, Keystone gold, the Copper",
		"Spoon copper. Star Laundry's red star sits on cobalt and buff brick.",
		"Glass: the office's two street faces, floor to ceiling, in graphite frames.",
	}, 12, 17, 'fill="#333"')

	-- E. Signs ---------------------------------------------------------------------------------------
	local ex0 = 1160
	sh.text(ex0, y0, "E · Signs", 15, 'fill="#1d1d1d" font-weight="700"')
	local signs = {
		{ "On the hub", "the logo and name, south face (to Commerce Way) and west face (to the Service Road)" },
		{ "Monument", "red, by the forecourt: JUNCTION" },
		{ "Docks", "a big white number on red over each door; INBOUND / OUTBOUND" },
		{ "Truck route", "on the north arm: TRUCKS · DOCKS 1–4, and NO TRUCKS on Commerce Way's entrance" },
		{ "Courier entrance", "COURIERS & VANS IN (cars and vans; one way)" },
		{ "Courier lane", "stands A, B (vans) and C (car and bicycle pickup)" },
		{ "Yard", "COURIER LANE · KEEP CLEAR across the court's north end; DRIVERS CHECK IN" },
		{ "Front", "PARCEL COUNTER over the entrance; the parcel lockers' wall" },
	}
	local yy = y0 + 26
	for _, s in signs do
		sh.text(ex0, yy, s[1], 12.5, 'fill="#B8282E" font-weight="700"')
		local words, line, lines = {}, "", {}
		for w in s[2]:gmatch("%S+") do table.insert(words, w) end
		for _, w in words do
			if #line + #w > 66 then table.insert(lines, line) line = w else line = (line == "" and w) or (line .. " " .. w) end
		end
		table.insert(lines, line)
		yy = sh.lines(ex0, yy + 15, lines, 11.5, 14, 'fill="#333"') + 5
	end

	-- F. Livery ------------------------------------------------------------------------------------
	local fy = 790
	sh.text(40, fy, "F · Livery (white bodies, a red band, the junction and the name)", 15, 'fill="#1d1d1d" font-weight="700"')
	local pf = panel(sh, 40, fy + 20, 7.0, 0, 15)
	cargoBike(pf, 2, true)
	pf.text(6, -2.4, "cargo bike (11)", 11, 'fill="#333" ')
	vanSide(pf, 16, true, 0)
	pf.text(26, -2.4, "van (13)", 11, 'fill="#333" ')
	boxSide(pf, 44, true, 0)
	pf.text(60, -2.4, "box truck (18)", 11, 'fill="#333" ')
	pupSide(pf, 84, true, 0)
	pf.text(104, -2.4, "day cab and 28-ft pup (inbound freight)", 11, 'fill="#333" ')
	pf.line({ { 0, 0 }, { 128, 0 } }, "#555", 1)
	sh.lines(980, fy + 30, {
		"The courier ladder (section 3, site 10; levels as planned):",
		"11 cargo bike · 12 car · 13 van · 18 box truck.",
		"The day cab and pup bring freight in from the freight terminal",
		"at the district's edge: highway rigs never come here.",
		"A player's courier business (15) rents a bay and can put its",
		"own name on its van; the hub's livery stays the hub's.",
	}, 12, 17, 'fill="#333"')

	-- G. The building in short -------------------------------------------------------------------
	local gy = 985
	sh.text(40, gy, "G · The architecture in short", 15, 'fill="#1d1d1d" font-weight="700"')
	sh.lines(40, gy + 24, {
		"• The hub: 66 × 60, parapet 32, 28 clear inside: the tallest building in Commerce Park. Steel-grey ribbed cladding on a concrete plinth, a red parapet band, a band of high windows.",
		"• The office: two storeys glazed on both street faces at the south-east corner (upper floor at 11), a red band between the floors, the entrance and PARCEL COUNTER under a red canopy.",
		"• The docks: four on the west face, in a truck well 3.8 deep along the face (a 20 level pad and a 20 ramp, as at WB Produce), red shelters, numbers, bumpers, lights and a steel canopy.",
		"• The courier canopy: a steel canopy 13 high along the hub's east face over van stands A and B; stand C at the counter window. Load-out doors open onto the stands at ground level.",
		"• Landscaping: a planted strip, low wall and street trees along Commerce Way in front of the court; trees in the forecourt; a hedge and trees along the back, toward the park and the apartments.",
		"• Budget: about 2,000 parts and at most 16 lights, none casting a shadow; repeated models for racks, cages, parcels and vehicles; lettering draw distances set by WB.finish.",
	}, 12.5, 21, 'fill="#333"')
	sh.write("docs/world/westbridge/20-logistics-concept.svg")
end

------------------------------------------------------------------------------------------------
-- SHEET 21: the layout
------------------------------------------------------------------------------------------------
local function backIn(vkey, z, side)
	local v = V[vkey]
	local best
	local allowed = { { x0 = P.COURT.x0, x1 = P.FACE, z0 = P.COURT.z0, z1 = P.COURT.z1, name = "the court" } }
	local obs = { { x0 = P.FACE, x1 = P.FACE + 80, z0 = -900, z1 = -780, name = "the hub" } }
	for _, d in P.DOCKS do
		if d.z ~= z then
			table.insert(obs, { x0 = P.FACE - 1.6 - v.length, x1 = P.FACE, z0 = d.z - v.w / 2, z1 = d.z + v.w / 2, name = "dock " .. d.n })
		end
	end
	for _, ang in { 90, 75, 60, 45 } do
		for _, frac in { 1, 0.85, 0.7, 0.55 } do
			for a = 0, 60, 2 do
				local k = frac * math.tan(v.steer) / v.wb
				local arcMove = { d = math.rad(ang) / k, steer = (if side == "L" then -1 else 1) * math.deg(math.atan(k * v.wb)) }
				local start = sim.poseFromRear(v, P.FACE - 1.6, z, 180)
				local poses = sim.run(v, start, { { d = a + 1e-4 }, arcMove, { d = 2 } }, 1)
				local c, _, out = sim.check(v, poses, obs, allowed, 1.5)
				if out == 0 and c >= 1.5 then
					local x0 = sim.extent(v, poses)
					if not best or x0 > best.x0 then best = { x0 = x0, poses = poses, ang = ang } end
				end
			end
		end
	end
	return best
end

local function layoutSheet()
	local sh = sheet(1600, 1330)
	sh.text(40, 46, "Site 10 · Junction Freight & Parcel · site plan, routes and floor plans (concept for review)", 24, 'fill="#1d1d1d" font-weight="700"')
	sh.text(40, 70, "Trucks come and go by the Service Road like every Commerce Park delivery; couriers come in from Commerce Way and leave by the Service Road. Each truck path is the simulator's (logistics-checks.luau).", 12.5, 'fill="#555"')

	-- 1. The site plan ---------------------------------------------------------------------------
	local X0, ZN = -462, -892
	local s = 3.55
	local pp = plan(sh, 40, 110, s, X0, ZN)
	local X1, ZS = -196, -748
	sh.text(40, 100, "1 · Site plan and routes (north up)", 15, 'fill="#1d1d1d" font-weight="700"')
	pp.rect(X0, ZN, X1, ZS, "url(#lawnP)")
	-- the park buffer and the apartments' greybox beyond
	pp.rect(X0, ZN, X1, P.SITE.z0, "#A9CC86")
	pp.text(-300, -886, "Linear Park buffer · the apartments (site 28) beyond", 10.5, 'fill="#3d5a2a" font-style="italic"')
	-- Sawyer, the arm, the turning circle, Commerce Way
	pp.rect(X0, -884, -412, -786, C.sawyer)
	pp.text(-440, -866, "Sawyer Lumber", 10.5, 'fill="#7a6a4a" font-weight="700"')
	pp.rect(P.SAWYER_WELL.x0, P.SAWYER_WELL.z0, P.SAWYER_WELL.x1, P.SAWYER_WELL.z1, C.well, 'stroke="#7a6a4a" stroke-width="0.8"')
	pp.text(-432, -830, "Sawyer's truck well", 9, 'fill="#333"')
	pp.rect(P.ARM.x0, P.ARM.z0, P.ARM.x1, P.ARM.z1, C.asphalt)
	pp.circle(P.CIRCLE.x, P.CIRCLE.z, P.CIRCLE.r, C.asphalt)
	pp.circle(P.CIRCLE.x, P.CIRCLE.z, P.CIRCLE.island, C.grass, 'stroke="#ddd" stroke-width="1"')
	pp.tree(P.CIRCLE.x, P.CIRCLE.z, 4.5)
	pp.text(-400, -812, "SERVICE ROAD (north arm)", 9, 'fill="#ffffff" font-weight="700" transform="rotate(-90 ' .. string.format("%.1f %.1f", pp.X(-400), pp.Y(-812)) .. ')"')
	pp.rect(X0, P.COMMERCE.z0, X1, P.COMMERCE.z1, C.asphalt)
	pp.line({ { X0, -770 }, { X1, -770 } }, "#E8E8E8", 1.2, 'stroke-dasharray="10 8"')
	pp.text(-250, -762, "COMMERCE WAY", 11, 'fill="#ffffff" font-weight="700" letter-spacing="2"')
	pp.rect(-368, -791, X1, -786, C.walk)
	pp.arc(-368, -806, 17.5, 90, 180, C.walk, 5 * s)
	pp.text(-356, -795.4, "corner 3, r 20 (approved)", 8, 'fill="#333" text-anchor="start"')
	-- the site: court, well, planted strip, rear lane, courier lane
	pp.rect(P.COURT.x0, P.COURT.z0, P.FACE, P.COURT.z1, C.court)
	pp.rect(P.FACE - 40, P.HUB.z0 - 1, P.FACE - 20, P.HUB.z1 + 2, "#B0B4B9")
	pp.rect(P.FACE - 20, P.HUB.z0 - 1, P.FACE, P.HUB.z1 + 2, C.well)
	pp.text(P.FACE - 30, -864.6, "ramp", 8, 'fill="#333"')
	pp.text(P.FACE - 10, -864.6, "well", 8, 'fill="#333"')
	-- Sawyer's swing strip (kept open)
	pp.rect(P.COURT.x0, -850, P.COURT.x0 + 28, -810, "url(#hatchS)")
	pp.text(P.COURT.x0 + 14, -806.5, "kept open: Sawyer's", 7.5, 'fill="#7a4f12" font-weight="700"')
	pp.text(P.COURT.x0 + 14, -803.2, "trucks swing over it", 7.5, 'fill="#7a4f12" font-weight="700"')
	pp.rect(P.COURT.x0 + 20, P.COURT.z1, P.FACE, P.SITE.z1, C.hedge)
	for _, x in { -360, -337, -314 } do pp.tree(x, -793, 3.2) end
	pp.rect(P.COURT.x0, P.REAR.z0, P.LANE.x1, P.REAR.z1, C.asphalt)
	pp.rect(P.COURT.x0, P.REAR.z1 - 1.2, P.FACE, P.REAR.z1, "url(#hatchK)")
	pp.text(-340, -869, "COURIER LANE · KEEP CLEAR (one way, west)", 8, 'fill="#ffffff" font-weight="700"')
	pp.rect(P.COURT.x0, P.SITE.z0, P.SITE.x1, P.REAR.z0, C.hedge)
	for _, x in { -372, -340, -308, -276, -244, -214 } do pp.tree(x, -880, 2.8) end
	pp.rect(P.LANE.x0, P.REAR.z1, P.LANE.x1, P.SITE.z1, C.asphalt)
	pp.rect(P.LANE.x0, P.SITE.z1, P.LANE.x1, -786, C.asphalt) -- the entrance across the sidewalk
	pp.rect(P.LANE.x1, P.REAR.z0, P.SITE.x1, P.SITE.z1, C.grass)
	-- the hub, office, forecourt and canopy
	pp.rect(P.HUB.x0, P.HUB.z0, P.HUB.x1, P.HUB.z1, C.roof, 'stroke="#555" stroke-width="1.2"')
	pp.rect(P.OFFICE.x0, P.OFFICE.z0, P.OFFICE.x1, P.OFFICE.z1, C.office, 'stroke="#555" stroke-width="1"')
	pp.rect(P.HUB.x0, P.HUB.z1, P.HUB.x1, P.SITE.z1, "url(#pavers)")
	pp.rect(P.CANOPY.x0, P.CANOPY.z0, P.CANOPY.x1, P.CANOPY.z1, C.red, 'fill-opacity="0.18" stroke="#B8282E" stroke-width="1" stroke-dasharray="4 3"')
	for _, st in P.STANDS do
		pp.rect(P.LANE.x0 + 0.5, st.z0 + 0.5, P.LANE.x0 + 9, st.z1 - 0.5, "none", 'stroke="#ffffff" stroke-width="1"')
		pp.text(P.LANE.x0 + 4.8, (st.z0 + st.z1) / 2, st.n, 10, 'fill="#ffffff" font-weight="800"')
	end
	logo(sh, pp.X(-259), pp.Y(-842), 42, C.red, "#ffffff")
	pp.text(-259, -834, "JUNCTION", 10, 'fill="#B8282E" ' .. BRAND)
	pp.text(-259, -830.6, "the hub · 66 × 60, 32 high", 8, 'fill="#333"')
	pp.text(P.OFFICE.x0 + 16, -814, "office", 8.5, 'fill="#333" font-weight="700"')
	pp.text(P.OFFICE.x0 + 16, -810.6, "2 storeys", 8, 'fill="#333"')
	pp.rect(-282, -795.6, -270, -793.4, C.red)
	pp.text(-252, -792.6, "forecourt: entrance · lockers · bikes", 7, 'fill="#333"')
	for _, x in { -298.5, -264 } do pp.tree(x, -794, 2.4) end
	-- the docks, the docked pups and each back-in
	local colours = { "#2F6FB0", "#4E8CC8", "#2F6FB0", "#8E44AD" }
	for i, d in P.DOCKS do
		local b = backIn("pup", d.z, d.side)
		if b then
			for j = 1, #b.poses, 5 do
				for _, poly in sim.bodies(V.pup, b.poses[j]) do
					pp.poly(poly, "none", string.format('stroke="%s" stroke-width="0.7" stroke-opacity="0.35"', colours[i]))
				end
			end
		end
		pp.rect(P.FACE - 1.6 - V.pup.length, d.z - 4.75, P.FACE - 1.6, d.z + 4.75, C.truck, 'stroke="#2F6FB0" stroke-width="1" fill-opacity="0.9"')
		pp.rect(P.FACE - 1.6 - V.pup.length, d.z - 4.75, P.FACE - 1.6 - V.pup.length + 13, d.z + 4.75, C.red, 'fill-opacity="0.8"')
		pp.tag(P.FACE + 4, d.z, d.n, C.red, 7.5)
	end
	-- dimension: 96 from the dock face to the arm
	pp.line({ { P.COURT.x0, -798 }, { P.FACE, -798 } }, "#2F3236", 0.9)
	pp.text(-340, -800.3, "96 from the dock face (at least 95, approved)", 8, 'fill="#2F3236" font-weight="700"')
	-- routes
	-- westbound traffic keeps to Commerce Way's north half, northbound to the arm's east half
	pp.flow({ { -330, -778 }, { -380, -778 }, { -394, -792 }, { -394, -840 }, { -374, -846 } }, "truck")
	pp.flow({ { -360, -826 }, { -406, -822 }, { -406, -796 }, { -420, -779 }, { -456, -779 } }, "truck", "6 3")
	pp.flow({ { -458, -762 }, { -420, -762 }, { -396, -776 }, { -394, -790 } }, "truck", "2 3", 1.6)
	pp.text(-372, -774.2, "trucks in (from the east)", 8.5, 'fill="#ffffff" font-weight="700" text-anchor="start"')
	pp.text(-456, -782.6, "trucks out", 8.5, 'fill="#2F6FB0" font-weight="700" text-anchor="start"')
	pp.text(-458, -758.6, "or in from the west (left turn)", 8, 'fill="#2F6FB0" text-anchor="start"')
	pp.flow({ { -200, -778 }, { -216, -778 }, { -216, -796 }, { -216, -856 }, { -224, -868 }, { -300, -869.6 }, { -372, -869.6 } }, "courier", nil, 2.4)
	pp.flow({ { -386, -866 }, { -408, -846 }, { -406, -800 }, { -404, -790 } }, "courier", "5 3", 2.2)
	pp.text(-208, -782.4, "couriers in", 8.5, 'fill="#6A4C93" font-weight="700"')
	pp.flow({ { -236, -788.6 }, { -246, -792 }, { -246, -798.6 } }, "walk", nil, 2)
	pp.flow({ { -300, -788.6 }, { -270, -788.6 }, { -250, -797.6 } }, "bike", "4 3", 2)
	pp.text(-305, -784.2, "on foot and by bicycle from the sidewalk", 8, 'fill="#0E7F9B"')
	-- north arrow and scale
	local nx, ny = pp.X(-204), pp.Y(-748) - 40
	sh.add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#333"/>', nx, ny - 14, nx - 6, ny + 4, nx + 6, ny + 4))
	sh.text(nx, ny + 18, "N", 11, 'text-anchor="middle" fill="#333" font-weight="700"')
	local bx, by = pp.X(-460), pp.Y(-748) + 18
	sh.box(bx, by, 50 * s, 4, "#333")
	sh.text(bx, by + 16, "0", 10, 'fill="#333"')
	sh.text(bx + 50 * s, by + 16, "50 studs", 10, 'text-anchor="middle" fill="#333"')

	-- the legend and checks, right of the plan
	local lx, ly = 1010, 110
	sh.text(lx, ly, "How it works", 15, 'fill="#1d1d1d" font-weight="700"')
	local legend = {
		{ FLOW.truck, "Trucks (day cab and pup, box trucks): Commerce Way → the north arm → the court; back in, leave the same way. No truck uses the courier entrance." },
		{ FLOW.courier, "Couriers (cars and vans): in from Commerce Way at the east, north under the canopy to stands A–C, west along the rear lane, round the turning circle, out by the Service Road." },
		{ FLOW.walk, "On foot: the sidewalk → the forecourt → the entrance and PARCEL COUNTER. No walking route crosses the court." },
		{ FLOW.bike, "Bicycles and cargo bikes: from the sidewalk to the rack and the counter window; never in the court or the courier lane." },
		{ FLOW.sawyer, "Sawyer's strip: trucks backing into Sawyer's well swing 12–28 over the court; it stays open paving (no kerb, fence, post or parked trailer)." },
	}
	local yy = ly + 22
	for _, l in legend do
		sh.box(lx, yy - 9, 22, 6, l[1])
		local line, lines = "", {}
		for w in l[2]:gmatch("%S+") do
			if #line + #w > 62 then table.insert(lines, line) line = w else line = (line == "" and w) or (line .. " " .. w) end
		end
		table.insert(lines, line)
		yy = sh.lines(lx + 30, yy, lines, 11.5, 15, 'fill="#333"') + 8
	end
	yy += 6
	sh.text(lx, yy, "Truck checks (simulator, the planning sizes)", 13.5, 'fill="#1d1d1d" font-weight="700"')
	yy = sh.lines(lx, yy + 20, {
		"Day cab and 28-ft pup, trucks docked either side: docks 1–3 back in on",
		"the driver's side (the driver sees the trailer), dock 4 from the mirror",
		"side. Each reaches 80 from the dock face: 16 short of the arm, so no",
		"truck backs on the road. A parked pup reaches 42 (to the hatching).",
		"Box truck (35 long): docks 1–2 on the driver's side, 3–4 the mirror side.",
		"Van: turns out of the courier lane into the 18-wide rear lane, 2 clear.",
		"Before building, as for Lakeside: each truck's whole approach from",
		"the arm, with the well's walls, in Studio (the `built` checks).",
	}, 11.5, 15, 'fill="#333"')
	yy += 10
	sh.text(lx, yy, "Faint outlines: each dock's back-in, from the simulator", 11, 'fill="#2F6FB0" font-style="italic"')

	-- 2. The ground floor -------------------------------------------------------------------------
	local gx0, gz0, gs = -296, -864, 7.2
	local pg = plan(sh, 40, 690, gs, gx0, gz0)
	sh.text(40, 680, "2 · The hub's ground floor and the parcel flow", 15, 'fill="#1d1d1d" font-weight="700"')
	pg.rect(gx0, gz0, -204, -796, "#F4F2EE")
	pg.rect(P.HUB.x0, P.HUB.z0, P.HUB.x1, P.HUB.z1, "#FAFAF8", 'stroke="#2F3236" stroke-width="2.2"')
	-- zones
	pg.rect(-291.6, -859.6, -280, -802, C.dockZ)
	pg.text(-285.8, -862, "DOCKS", 8.5, 'fill="#333" font-weight="700"')
	for _, d in P.DOCKS do
		pg.rect(-292.6, d.z - 4.5, -291.4, d.z + 4.5, C.red)
		pg.rect(-291.4, d.z - 3.2, -287.6, d.z + 3.2, "#C8CBD0", 'stroke="#999" stroke-width="0.6"')
		pg.tag(-295, d.z, d.n, C.red, 7)
		pg.text(-284, d.z, d.use == "INBOUND" and "in" or "out", 8, 'fill="#555"')
	end
	-- the racking (north-west): two rows either side of a 13-wide aisle open to the dock zone
	pg.rect(-279, -859, -253, -855.5, "url(#rack)", 'stroke="#7E8BB0" stroke-width="0.8"')
	pg.rect(-279, -842.5, -253, -839, "url(#rack)", 'stroke="#7E8BB0" stroke-width="0.8"')
	pg.text(-266, -851.4, "HIGH RACKING · warehousing", 8.5, 'fill="#2d3a66" font-weight="700"')
	pg.text(-266, -847.4, "the 13-wide aisle between", 7.5, 'fill="#2d3a66"')
	-- the parcel sort: induction from the inbound docks to the sorter
	pg.rect(-279, -837, -253, -823.6, C.sortZ, 'stroke="#d9a58a" stroke-width="0.8"')
	pg.text(-266, -827.2, "PARCEL SORT", 8.5, 'fill="#7a3a1e" font-weight="700"')
	pg.text(-266, -824.8, "induction", 7, 'fill="#7a3a1e"')
	pg.line({ { -286, -852 }, { -286, -836 }, { -279, -831 }, { -249, -831 } }, "#7a3a1e", 3.4, 'stroke-opacity="0.55"')
	pg.line({ { -249, -858 }, { -249, -826 } }, "#7a3a1e", 3.4, 'stroke-opacity="0.55"')
	pg.text(-251.4, -846, "sorter", 7.5, 'fill="#7a3a1e" transform="rotate(-90 ' .. string.format("%.1f %.1f", pg.X(-251.4), pg.Y(-846)) .. ')"')
	local zones = { "MAPLEWOOD", "COMMONS", "COMMERCE PARK", "DOWNTOWN", "HOMES", "OTHER TOWNS" }
	for i, zname in zones do
		local z0 = -858 + (i - 1) * 5.6
		pg.rect(-247.6, z0, -233, z0 + 4.8, C.zoneZ, 'stroke="#c9a53a" stroke-width="0.6"')
		pg.text(-240.3, z0 + 2.4, zname, 6.2, 'fill="#6b5310" font-weight="700"')
	end
	pg.text(-240.3, -861.6, "zone lanes", 7.5, 'fill="#6b5310" font-weight="700"')
	-- load-out doors to the stands
	for _, z in { -853, -845, -835, -827 } do pg.rect(-226.6, z - 2.6, -225.4, z + 2.6, C.red) end
	pg.rect(-231, -859, -227, -823, C.courierZ)
	pg.text(-229, -841, "courier bays (rent later)", 6.4, 'fill="#8E1E23" transform="rotate(-90 ' .. string.format("%.1f %.1f", pg.X(-229), pg.Y(-841)) .. ')"')
	-- pallet cross-dock lanes behind the outbound docks
	pg.rect(-279, -821, -262, -803, C.xdockZ, 'stroke="#7fb3a6" stroke-width="0.8"')
	pg.text(-270.5, -815, "PALLET", 8, 'fill="#2b5e52" font-weight="700"')
	pg.text(-270.5, -811.6, "CROSS-DOCK", 8, 'fill="#2b5e52" font-weight="700"')
	pg.text(-270.5, -807.6, "lanes", 7.5, 'fill="#2b5e52"')
	-- the forklift bay (charging), the drivers' room
	pg.rect(-261, -821, -258.6, -803, "#D9DCE0", 'stroke="#999" stroke-width="0.6"')
	pg.text(-259.8, -812, "forklifts · charging", 6.4, 'fill="#333" transform="rotate(-90 ' .. string.format("%.1f %.1f", pg.X(-259.8), pg.Y(-812)) .. ')"')
	pg.rect(-291.4, -806.6, -281, -800.4, C.staffZ, 'stroke="#999" stroke-width="0.6"')
	pg.text(-286.2, -803.5, "drivers", 7.5, 'fill="#333" font-weight="700"')
	-- the office's ground floor
	pg.rect(P.OFFICE.x0, P.OFFICE.z0, P.OFFICE.x1, P.OFFICE.z1, C.officeZ, 'stroke="#2F3236" stroke-width="1.4"')
	pg.text(-242, -809, "PARCEL COUNTER", 8.5, 'fill="#4a2d6b" font-weight="700"')
	pg.text(-242, -805.6, "public · the courier desk", 7.5, 'fill="#4a2d6b"')
	pg.rect(-257.4, -821.4, -250, -813, "#E3DDEB", 'stroke="#999" stroke-width="0.6"')
	pg.text(-253.7, -817.2, "stair", 7.5, 'fill="#333"')
	pg.rect(-249.4, -821.4, -246, -817, "#D6CFE2")
	pg.text(-247.7, -819.2, "lift", 6.2, 'fill="#333"')
	pg.rect(-235, -821.4, -226.6, -815, "#E3DDEB")
	pg.text(-230.8, -818.2, "WC", 7.5, 'fill="#333"')
	pg.rect(-226.8, -818, -225.4, -808, C.glass)
	-- the lanes and stands outside
	pg.rect(P.LANE.x0, gz0, P.LANE.x1, -796, C.asphalt, 'fill-opacity="0.85"')
	for _, st in P.STANDS do
		pg.rect(P.LANE.x0 + 0.5, st.z0 + 0.5, P.LANE.x0 + 9, st.z1 - 0.5, "none", 'stroke="#ffffff" stroke-width="1.2"')
		pg.text(P.LANE.x0 + 4.8, (st.z0 + st.z1) / 2, st.n, 12, 'fill="#ffffff" font-weight="800"')
	end
	pg.flow({ { -214, -800 }, { -214, -861 } }, "courier", nil, 2.2)
	pg.rect(P.HUB.x0, P.HUB.z1, P.HUB.x1, -796, "url(#pavers)")
	pg.rect(-247, -800.8, -239, -799.2, C.glass)
	pg.text(-243, -797.8, "entrance", 7.5, 'fill="#333"')
	pg.rect(-262, -800.6, -256, -799.6, C.graphite)
	pg.text(-259, -797.8, "lockers", 7.5, 'fill="#333"')
	-- the parcel flow, numbered
	pg.flow({ { -279, -834 }, { -253.5, -834 } }, "parcel", nil, 2)
	pg.flow({ { -248, -845 }, { -234, -845 } }, "parcel", nil, 2)
	pg.flow({ { -233, -837 }, { -221, -837 } }, "parcel", nil, 2)
	pg.flow({ { -284, -840 }, { -276, -820 } }, "pallet", "3 2", 1.8)
	pg.flow({ { -276, -805 }, { -288.5, -812 } }, "pallet", "3 2", 1.8)
	pg.tag(-283.6, -845, "1", FLOW.truck, 7)
	pg.tag(-281.6, -829.6, "2", FLOW.parcel, 7)
	pg.tag(-255.6, -836.2, "3", FLOW.parcel, 7)
	pg.tag(-244.6, -823, "4", FLOW.parcel, 7)
	pg.tag(-220, -833.6, "5", FLOW.parcel, 7)
	pg.tag(-283.6, -818, "6", FLOW.pallet, 7)
	sh.lines(40, 1206, {
		"1 Freight in: pups and box trucks at docks 1–2. 2 Parcels onto the induction belt. 3 The sorter (the Level 11 parcel sort: the right parcel into the right zone lane).",
		"4 Each zone lane fills its cages for a round. 5 Load-out: cages roll out to the van stands A–B, the counter window C (cars, cargo bikes) and the parcel counter (customers).",
		"6 Pallets for Commerce Park and other towns cross the floor to the outbound docks 3–4 (Lakeside's event kits, Keystone's overflow, Sawyer's special orders). Racking for stored goods.",
		"Forklifts stay inside: the dock area, the racking aisle and the pallet lanes, out of the sort and the courier bays. The overhead walkway runs above the sorter (seen, not used).",
	}, 12, 18, 'fill="#333"')

	-- 3. The upper floor (office) ------------------------------------------------------------------
	local ux0, uz0, us = -262, -826, 7.2
	local pu = plan(sh, 1010, 690, us, ux0, uz0)
	sh.text(1010, 680, "3 · The office's upper floor (at 11)", 15, 'fill="#1d1d1d" font-weight="700"')
	pu.rect(P.OFFICE.x0, P.OFFICE.z0, P.OFFICE.x1, P.OFFICE.z1, "#FAFAF8", 'stroke="#2F3236" stroke-width="2"')
	pu.rect(-257.4, -821.4, -250, -813, "#E3DDEB", 'stroke="#999" stroke-width="0.6"')
	pu.text(-253.7, -817.2, "stair", 7.5, 'fill="#333"')
	pu.rect(-249.4, -821.4, -246, -817, "#D6CFE2")
	pu.text(-247.7, -819.2, "lift", 6.2, 'fill="#333"')
	pu.rect(-245.6, -821.4, -226.6, -813, C.officeZ, 'stroke="#999" stroke-width="0.6"')
	pu.text(-236, -818.6, "CONTROL ROOM", 8, 'fill="#4a2d6b" font-weight="700"')
	pu.text(-236, -815.4, "window over the sort floor", 7, 'fill="#4a2d6b"')
	pu.rect(-245.6, -822.2, -226.6, -821.4, C.glass)
	pu.rect(-257.4, -812.4, -246, -800.6, C.staffZ, 'stroke="#999" stroke-width="0.6"')
	pu.text(-251.7, -808, "staff room", 7.5, 'fill="#333" font-weight="700"')
	pu.text(-251.7, -805, "lockers", 7, 'fill="#333"')
	pu.rect(-245.4, -812.4, -236.6, -800.6, "#F0ECE4", 'stroke="#999" stroke-width="0.6"')
	pu.text(-241, -807, "training", 7.5, 'fill="#333" font-weight="700"')
	pu.rect(-236, -812.4, -226.6, -805, "#F0ECE4", 'stroke="#999" stroke-width="0.6"')
	pu.text(-231.3, -808.6, "manager", 7.5, 'fill="#333" font-weight="700"')
	pu.rect(-236, -804.4, -226.6, -800.6, "#E3DDEB", 'stroke="#999" stroke-width="0.6"')
	pu.text(-231.3, -802.5, "WC", 7, 'fill="#333"')
	pu.line({ { -258, -826 }, { -258, -822.6 } }, C.red, 3, 'stroke-dasharray="4 3"')
	pu.text(-257.2, -824.4, "to the overhead walkway (seen, not used)", 6.6, 'fill="#8E1E23" text-anchor="start"')
	sh.lines(1010, 906, {
		"The stair is built with the shared stair builder (Stairs.luau): a dog-leg,",
		"treads, risers, glass guards, as approved for Lakeside.",
		"Glass on the south and east faces; the control room looks over the sort.",
	}, 11.5, 16, 'fill="#333"')

	-- 4. Neighbours ---------------------------------------------------------------------------------
	sh.text(1010, 976, "4 · Working with the rest of Westbridge (future gameplay)", 14, 'fill="#1d1d1d" font-weight="700"')
	sh.lines(1010, 998, {
		"• Goods in for everyone: Commerce Park and the Maplewood shops.",
		"• Spoke & Pedal (Mr. Cooper): parts parcels by cargo bike (Level 11).",
		"• Lakeside: new stock in; event kits for other towns cross-docked.",
		"• Keystone, WB Produce: dry goods and overflow storage (not chilled).",
		"• Sawyer: special orders; the open strip shared across the arm.",
		"• The academy: its Class A graduates drive the pup shuttle from",
		"  the freight terminal at the district's edge.",
		"• A player's courier business (15): rents a courier bay and a stand.",
		"No jobs, pay, XP or progression change now; each piece comes to",
		"you for approval with its level.",
	}, 11.5, 16, 'fill="#333"')
	sh.write("docs/world/westbridge/21-logistics-layout.svg")
end

conceptSheet()
layoutSheet()
