-- (Milestone 12.3, CONCEPT for approval) Sawyer Lumber & Building Supply, site 9: draws the concept
-- sheet (front views, the timber shed's section, colours, materials, signage) and the layout sheet
-- (site plan with every vehicle route, the ground plan with the departments, the standards).
-- Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/building-supplies
-- Writes docs/world/westbridge/13-building-supplies-concept.svg and 14-building-supplies-layout.svg.
-- World studs as in the greybox: north is -Z (drawn up), east is +X. Ground top is 0.

local fs = require("@lune/fs")

-- The plan (world studs) ------------------------------------------------------------------------
local LANE = { z0 = -870, z1 = -854 } -- the drive-through lane, Westbridge Loop (x -572) to the turning circle
local SHED = { x0 = -564, x1 = -520, z0 = -880, z1 = -844 } -- the covered timber shed over the lane
local STORE = { x0 = -516, x1 = -452, z0 = -854, z1 = -810 } -- showroom (west) and warehouse (east)
local SPLIT = -482 -- the wall between the showroom and the warehouse
local WELL = { x0 = -452, x1 = -412, z0 = -844, z1 = -816 } -- the truck well: pad -452..-432, ramp -432..-412
local DOCKS = { -823, -837 } -- dock door centres (z), 9 wide, 14 apart
local LOT = { x0 = -572, x1 = -528, z0 = -843, z1 = -802 } -- customer parking, entered from Westbridge Loop
local AISLE = { z0 = -829, z1 = -816 }
local EAVE, RIDGE = 20, 26 -- the store
local SEAVE, SRIDGE = 15, 21 -- the shed

local C = {
	cedar = "#B9875A", cedarD = "#8F6640", cedarL = "#D3A67A", ochre = "#C98B26", ochreD = "#9E6A17",
	slate = "#3B464E", slateL = "#5A6770", block = "#A8A195", blockD = "#8C867A", galv = "#A9B0B4",
	galvD = "#858C91", cream = "#F2E8D0", pine = "#E3C690", pineD = "#C4A05F", brick = "#A04A36",
	cblock = "#9C9C98", paver = "#C9BFA8", sand = "#D8C49A", gravel = "#9A968E", mulch = "#6E4B32",
	soil = "#5B4636", glass = "#9DB7C6", glassD = "#7F9CAD", sky = "#EEF3F7", asphalt = "#6F6F73",
	yard = "#B9BCC0", walk = "#C9CCD1", grass = "#7BA05B", lawn = "#8FB86A", hedge = "#4F7A3B",
	forecourt = "#D9D2C3", concrete = "#9EA2A6", text = "#1D1D1D", white = "#FFFFFF", truck = "#F4F4F2",
	-- plan zones
	showroom = "#F4E9D4", warehouse = "#E1E6EA", staff = "#E7E2EF", desk = "#F6DDB0",
}
local FLOW = {
	pickup = "#B8622A", car = "#6A4C93", truck = "#2F6FB0", fork = "#3B464E", walk = "#2E8B57",
	bike = "#16867A", staffc = "#7A7A7A",
}
local SANS = 'font-family="Roboto Condensed, Bahnschrift, Arial Narrow, Arial, sans-serif"'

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
		local P = {
			'<pattern id="cedar" width="5" height="10" patternUnits="userSpaceOnUse"><rect width="5" height="10" fill="#B9875A"/><path d="M4.5,0 V10" stroke="#8F6640" stroke-width="0.9"/><path d="M2,0 V10" stroke="#C49466" stroke-width="0.5"/></pattern>',
			'<pattern id="block" width="14" height="7" patternUnits="userSpaceOnUse"><rect width="14" height="7" fill="#A8A195"/><path d="M0,6.6 H14 M7,0 V3.3 M0,3.3 H14 M0,3.3 V6.6" stroke="#8C867A" stroke-width="0.8"/></pattern>',
			'<pattern id="seam" width="6" height="10" patternUnits="userSpaceOnUse"><rect width="6" height="10" fill="#3B464E"/><path d="M5.5,0 V10" stroke="#5A6770" stroke-width="1"/></pattern>',
			'<pattern id="corr" width="3" height="10" patternUnits="userSpaceOnUse"><rect width="3" height="10" fill="#A9B0B4"/><path d="M1.5,0 V10" stroke="#858C91" stroke-width="0.8"/></pattern>',
			'<pattern id="corrH" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#A9B0B4"/><path d="M0,1.5 H10" stroke="#858C91" stroke-width="0.8"/></pattern>',
			'<pattern id="slats" width="8" height="5" patternUnits="userSpaceOnUse"><rect width="8" height="5" fill="#B9875A"/><path d="M0,4.3 H8" stroke="#5E4329" stroke-width="1.4"/></pattern>',
			'<pattern id="lumberE" width="5" height="3" patternUnits="userSpaceOnUse"><rect width="5" height="3" fill="#E3C690"/><path d="M0,2.7 H5 M4.7,0 V3" stroke="#B48E4E" stroke-width="0.6"/></pattern>',
			'<pattern id="lumberT" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#E3C690"/><path d="M0,2.6 H10" stroke="#C4A05F" stroke-width="0.7"/></pattern>',
			'<pattern id="bricks" width="8" height="4" patternUnits="userSpaceOnUse"><rect width="8" height="4" fill="#A04A36"/><path d="M0,3.7 H8 M4,0 V1.85 M0,1.85 H8 M0,1.85 V3.7" stroke="#7C3626" stroke-width="0.6"/></pattern>',
			'<pattern id="cblocks" width="12" height="6" patternUnits="userSpaceOnUse"><rect width="12" height="6" fill="#9C9C98"/><path d="M0,5.6 H12 M6,0 V2.8 M0,2.8 H12 M0,2.8 V5.6" stroke="#7C7C78" stroke-width="0.7"/></pattern>',
			'<pattern id="pavers" width="8" height="8" patternUnits="userSpaceOnUse"><rect width="8" height="8" fill="#C9BFA8"/><path d="M0,7.6 H8 M7.6,0 V8" stroke="#A89E86" stroke-width="0.7"/></pattern>',
			'<pattern id="fence" width="4" height="10" patternUnits="userSpaceOnUse"><rect width="4" height="10" fill="#A97E52"/><path d="M3.6,0 V10" stroke="#7A5634" stroke-width="0.8"/></pattern>',
			'<pattern id="rollup" width="10" height="3" patternUnits="userSpaceOnUse"><rect width="10" height="3" fill="#6A6E74"/><path d="M0,2.6 H10" stroke="#4E5257" stroke-width="0.7"/></pattern>',
			'<pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><path d="M0,0 V6" stroke="#2E5FA8" stroke-width="1.2" opacity="0.6"/></pattern>',
			'<pattern id="zebra" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="3" height="6" fill="#ffffff" opacity="0.9"/></pattern>',
		}
		for _, d in P do table.insert(defs, d) end
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s</defs><rect width="%d" height="%d" fill="#fbfaf7"/>', s.W, s.H, s.W, s.H, table.concat(defs), s.W, s.H)
		fs.writeFile(path, head .. table.concat(s.out, "\n") .. "</svg>")
		print(path, s.W .. "x" .. s.H)
	end
	return s
end

-- A drawing panel: X(a) = ox + a * sc. Plans: b down (world z). Front views: b = height, up.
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
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(a), Y(b), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.vtext(a, b, str, size, extra) -- rotated to read upwards
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" text-anchor="middle" dominant-baseline="central" transform="rotate(-90 %.1f %.1f)" %s>%s</text>', X(a), Y(b), tostring(size or 10), X(a), Y(b), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.flow(pts, kind, dashed, w)
		p.line(pts, FLOW[kind], w or 2.8, string.format('marker-end="url(#ah-%s)" %s opacity="0.92"', kind, dashed and ('stroke-dasharray="' .. dashed .. '"') or ""))
	end
	return p
end

-- The logo: a slate (or ochre) square badge with a carpenter's square and three stacked boards.
local function logo(sh, cx, cy, s, bg, square, boards, ring)
	sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s" %s/>', cx - s / 2, cy - s / 2, s, s, s * 0.12, bg, ring and string.format('stroke="%s" stroke-width="%.1f"', ring, s * 0.04) or ""))
	-- three boards, end-on, stacked in the square's corner
	for i = 0, 2 do
		local y = cy - 0.14 * s + i * 0.13 * s
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s"/>', cx - 0.12 * s, y, 0.42 * s, 0.1 * s, 0.02 * s, boards))
	end
	-- the carpenter's square (an L with marks)
	sh.add(string.format('<path d="M%.1f,%.1f H%.1f V%.1f H%.1f V%.1f H%.1f Z" fill="%s"/>',
		cx - 0.34 * s, cy - 0.36 * s, cx - 0.2 * s, cy + 0.2 * s, cx + 0.36 * s, cy + 0.34 * s, cx - 0.34 * s, square))
	for i = 1, 5 do
		local y = cy - 0.36 * s + i * 0.09 * s
		sh.add(string.format('<path d="M%.1f,%.1f H%.1f" stroke="%s" stroke-width="%.1f"/>', cx - 0.27 * s, y, cx - 0.2 * s, bg, s * 0.015))
		local x = cx - 0.2 * s + i * 0.09 * s
		sh.add(string.format('<path d="M%.1f,%.1f V%.1f" stroke="%s" stroke-width="%.1f"/>', x, cy + 0.2 * s, cy + 0.27 * s, bg, s * 0.015))
	end
end

------------------------------------------------------------------------------------------------
-- Front-view helpers (a along the face, h up)
local function window(p, a0, a1, h0, h1, bars)
	p.rect(a0 - 0.35, h0 - 0.35, a1 + 0.35, h1 + 0.35, C.slate)
	p.rect(a0, h0, a1, h1, C.glass)
	p.rect(a0, h0 + (h1 - h0) * 0.55, a1, h1, C.glassD, 'opacity="0.35"')
	for i = 1, (bars or 0) do
		local a = a0 + (a1 - a0) * i / ((bars or 0) + 1)
		p.line({ { a, h0 }, { a, h1 } }, C.slate, 1.2)
	end
end

local function lumberOnArms(p, a0, a1, levels, armFrom, armTo, upright) -- a cantilever rack, end-on
	p.rect(upright - 0.4, 0, upright + 0.4, 13, C.slate)
	p.rect(upright - 1.0, 0, upright + 1.0, 0.4, C.slate)
	for _, h in levels do
		p.rect(math.min(armFrom, armTo), h - 0.35, math.max(armFrom, armTo), h, C.slateL)
		p.rect(a0, h, a1, h + 2.1, "url(#lumberE)", 'stroke="#B48E4E" stroke-width="0.5"')
	end
end

local function pallet(p, a0, a1, h, kind) -- a pallet of bricks, blocks or paving, side-on
	p.rect(a0, 0, a1, 0.5, "#9C7A55")
	local fill = ({ bricks = "url(#bricks)", blocks = "url(#cblocks)", pavers = "url(#pavers)" })[kind]
	p.rect(a0 + 0.1, 0.5, a1 - 0.1, h, fill, 'stroke="#6b6b6b" stroke-width="0.4"')
end

local function lamp(p, a)
	p.rect(a - 0.25, 0, a + 0.25, 13, C.slate)
	p.rect(a - 1.3, 12.6, a + 0.25, 13.2, C.slate)
	p.circle(a - 1.0, 12.4, 0.3, "#FFE3A0")
end

local function ground(p, a0, a1)
	p.rect(a0, -0.8, a1, 0, "#8B8F86")
end

------------------------------------------------------------------------------------------------
-- Sheet 13: the concept
local function conceptSheet()
	local sh = sheet(1560, 1360)
	sh.text(20, 36, "Sawyer Lumber & Building Supply (site 9): architectural concept, for approval", 22, 'font-weight="700"')
	sh.text(20, 60, "A timber builders' merchant: a cedar-clad showroom and warehouse under a long slate roof, and an open timber shed you drive straight through, with the yard's stock on show.", 12.5, 'fill="#444"')
	sh.text(20, 79, "Front views to scale (7 px per stud). Store 64 × 44 (eaves 20, ridge 26); timber shed 44 × 36 (eaves 15, ridge 21) over a 16-wide drive-through lane. Nothing is built until you approve.", 12.5, 'fill="#444"')

	-- South front: from Commerce Way -----------------------------------------------------------
	local S = 7
	local XL, XR, TOP = -576, -408, 30
	local oy = 130
	sh.text(20, 118, "South front: from Commerce Way", 15, 'font-weight="700"')
	local f = panel(sh, 30 - XL * S, oy, S, true, TOP)
	f.rect(XL, 0, XR, TOP, C.sky)
	-- the shed: its long south side, a slatted screen under a galvanised roof
	f.rect(SHED.x0 - 1.2, SEAVE, SHED.x1 + 1.2, SRIDGE, "url(#corr)")
	f.rect(SHED.x0 - 1.2, SRIDGE, SHED.x1 + 1.2, SRIDGE + 0.35, C.galvD)
	f.rect(SHED.x0 - 1.2, SEAVE - 0.5, SHED.x1 + 1.2, SEAVE + 0.1, C.cedarD)
	f.rect(SHED.x0, 3, SHED.x1, SEAVE - 0.5, "url(#slats)")
	f.rect(SHED.x0, 0, SHED.x1, 3, "url(#block)")
	for _, a in { -564, -553, -542, -531, -520 } do f.rect(a - 0.5, 0, a + 0.5, SEAVE - 0.5, C.cedarD) end
	f.rect(-561, 9.4, -535, 12.8, C.ochre)
	f.text(-548, 11.1, "SAWYER TIMBER YARD", 14, 'fill="#3B464E" font-weight="800" letter-spacing="1.5" ' .. SANS)
	f.rect(-561, 7.6, -535, 9.1, C.slate)
	f.text(-548, 8.35, "Drive-through entrance on Westbridge Loop", 7, 'fill="#F2E8D0" letter-spacing="0.6"')
	-- the store: cedar walls on a block base under a slate standing-seam roof
	local s = STORE
	f.rect(s.x0 - 1.5, EAVE, s.x1 + 1.5, RIDGE, "url(#seam)")
	f.rect(s.x0 - 1.5, RIDGE, s.x1 + 1.5, RIDGE + 0.4, C.slateL)
	for _, a in { -508, -494, -474, -462 } do f.rect(a - 2.4, EAVE + 1.3, a + 2.4, RIDGE - 1.0, "#8FA3AE", 'opacity="0.9"') end
	f.rect(s.x0, 0, s.x1, EAVE - 0.6, "url(#cedar)")
	f.rect(s.x0 - 1.5, EAVE - 0.6, s.x1 + 1.5, EAVE + 0.3, C.slate)
	f.rect(s.x0, 0, s.x1, 3.5, "url(#block)")
	f.rect(s.x0, 3.5, s.x1, 3.8, C.slate)
	-- showroom windows either side of the entrance porch
	window(f, -515, -511.5, 4.4, 15, 0)
	window(f, -496.5, -484, 4.4, 15, 2)
	f.text(-490.25, 5.6, "DOORS · WINDOWS · KITCHENS", 5.5, 'fill="#3B464E" font-weight="700"')
	-- the warehouse half: the main sign board, high windows
	f.rect(-480, 6.6, -455, 14.4, C.ochre, 'stroke="#9E6A17" stroke-width="1"')
	f.text(-467.5, 11.2, "SAWYER", 36, 'fill="#3B464E" font-weight="800" letter-spacing="3" ' .. SANS)
	f.text(-467.5, 8.0, "LUMBER & BUILDING SUPPLY", 9.5, 'fill="#3B464E" font-weight="700" letter-spacing="1.6" ' .. SANS)
	for _, a in { -479, -470.5, -462 } do window(f, a, a + 5.5, 15.6, 18.4, 1) end
	-- the entrance porch: glulam posts, a timber gable with the logo
	f.rect(-510.4, 0, -509.2, 13, C.cedarD)
	f.rect(-498.8, 0, -497.6, 13, C.cedarD)
	f.rect(-507, 0, -501, 9.6, C.glass, 'stroke="#3B464E" stroke-width="1.6"')
	f.line({ { -504, 0 }, { -504, 9.6 } }, C.slate, 1.6)
	f.rect(-507.6, 9.6, -500.4, 12.4, C.glassD, 'stroke="#3B464E" stroke-width="1.2"')
	f.rect(-510.8, 13, -497.2, 14.6, C.ochre)
	f.text(-504, 13.8, "SHOWROOM", 7.5, 'fill="#3B464E" font-weight="800" letter-spacing="1.5" ' .. SANS)
	f.poly({ { -510.8, 14.6 }, { -497.2, 14.6 }, { -504, 22.4 } }, "url(#cedar)", 'stroke="#8F6640" stroke-width="0.8"')
	f.line({ { -511.6, 14.1 }, { -504, 23.0 }, { -496.4, 14.1 } }, C.slate, 4.2)
	logo(sh, f.X(-504), f.Y(17.6), 3.4 * S, C.slate, C.ochre, C.pine)
	-- planters at the porch
	for _, a in { -513, -495 } do
		f.rect(a - 1.2, 0, a + 1.2, 1.8, "url(#block)")
		f.circle(a, 2.6, 1.3, "#5F7F45")
	end
	-- east of the store: the dock canopy (end-on), a truck in the well, the staff area
	f.rect(s.x1, 13.3, s.x1 + 11.5, 13.6, C.slate)
	f.rect(s.x1, 13.6, s.x1 + 11.5, 15.0, C.ochre)
	f.line({ { s.x1, 11.2 }, { s.x1 + 6, 13.3 } }, C.slate, 1.4)
	f.rect(-451.6, 0, -429.2, 7.7, C.truck, 'opacity="0.6" stroke="#9a9a9a" stroke-width="0.8" stroke-dasharray="3 2"')
	f.rect(-429.2, 0, -423.2, 6.2, C.truck, 'opacity="0.6" stroke="#9a9a9a" stroke-width="0.8" stroke-dasharray="3 2"')
	f.text(-437.5, 4.6, "supplier truck at dock 1", 7, 'fill="#555"')
	f.text(-437.5, 3.4, "(down in the well)", 7, 'fill="#555"')
	f.rect(-421, 0, -416, 4.2, C.slate)
	f.text(-418.5, 2.2, "bins", 6.5, 'fill="#ffffff"')
	-- foreground: parked cars (faint), the pylon sign, the street lamps
	for _, a in { -566, -557, -547.5, -534.5 } do
		f.rect(a - 3.3, 0.5, a + 3.3, 4.6, "#D7DCE0", 'opacity="0.65" stroke="#8a9096" stroke-width="0.8" rx="7"')
	end
	f.rect(-571.2, 0, -564.8, 1.4, "url(#block)")
	f.rect(-570.6, 0, -569.9, 13.8, C.slate)
	f.rect(-566.1, 0, -565.4, 13.8, C.slate)
	f.rect(-571.0, 6.2, -565.0, 13.6, C.slate)
	f.rect(-571.0, 11.4, -565.0, 13.6, C.ochre)
	f.text(-568, 12.5, "SAWYER", 9.5, 'fill="#3B464E" font-weight="800" ' .. SANS)
	f.text(-568, 10.5, "LUMBER &", 5.5, 'fill="#F2E8D0" font-weight="700" ' .. SANS)
	f.text(-568, 9.5, "BUILDING SUPPLY", 5.2, 'fill="#F2E8D0" font-weight="700" ' .. SANS)
	f.text(-568, 7.9, "Showroom · Yard", 4.8, 'fill="#D3A67A"')
	f.text(-568, 7.0, "Contractor desk", 4.8, 'fill="#D3A67A"')
	lamp(f, -532)
	lamp(f, -452)
	ground(f, XL, XR)
	local ly = oy + (TOP + 1) * S + 16
	sh.text(f.X(-562), ly, "Pylon sign and customer parking", 11, 'fill="#444"')
	sh.text(f.X(-542), ly + 15, "Timber shed: the drive-through lane runs behind the slatted screen", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(-500), ly, "Showroom", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(-467), ly, "Warehouse", 11, 'text-anchor="middle" fill="#444"')
	sh.text(f.X(-432), ly, "Docks and staff area", 11, 'text-anchor="middle" fill="#444"')

	-- East front: the service side, from the Service Road --------------------------------------
	local ey = ly + 64
	sh.text(20, ey - 12, "East front: the docks and the drive-through exit, from the Service Road", 15, 'font-weight="700"')
	-- a = -791 - z: 0 at Commerce Way's sidewalk (left, south), 89 at the north fence (right)
	local e = panel(sh, 30 + 2 * S, ey, S, true, TOP)
	local function A(z) return -791 - z end
	e.rect(-2, 0, 92, TOP, C.sky)
	-- the timber shed's east gable, behind
	local g0, g1 = A(SHED.z1), A(SHED.z0)
	e.poly({ { g0 - 0.6, SEAVE }, { g1 + 0.6, SEAVE }, { (g0 + g1) / 2, SRIDGE + 0.3 } }, "url(#slats)", 'stroke="#8F6640" stroke-width="0.8"')
	e.line({ { g0 - 1.2, SEAVE - 0.3 }, { (g0 + g1) / 2, SRIDGE + 0.7 }, { g1 + 1.2, SEAVE - 0.3 } }, C.galvD, 3.2)
	e.rect(g0, SEAVE - 0.8, g1, SEAVE, C.cedarD)
	e.rect(A(LANE.z1), 0, A(LANE.z0), SEAVE - 0.8, "#5E5348", 'opacity="0.55"')
	lumberOnArms(e, A(-871) + 0.3, A(-879) - 0.2, { 1.8, 5.0, 8.2, 11.4 }, A(-871), A(-880), A(-879.4))
	for _, a in { g0, A(LANE.z1), A(LANE.z0), g1 } do e.rect(a - 0.45, 0, a + 0.45, SEAVE - 0.8, C.cedarD) end
	-- the store's east gable
	local sx0, sx1 = A(STORE.z1), A(STORE.z0)
	e.rect(sx0, 0, sx1, EAVE, "url(#cedar)")
	e.poly({ { sx0 - 0.6, EAVE }, { sx1 + 0.6, EAVE }, { (sx0 + sx1) / 2, RIDGE } }, "url(#cedar)", 'stroke="#8F6640" stroke-width="0.8"')
	e.line({ { sx0 - 1.4, EAVE - 0.4 }, { (sx0 + sx1) / 2, RIDGE + 0.6 }, { sx1 + 1.4, EAVE - 0.4 } }, C.slate, 4.2)
	e.rect(sx0, 0, sx1, 3.5, "url(#block)")
	e.rect(sx0, 3.5, sx1, 3.8, C.slate)
	logo(sh, e.X((sx0 + sx1) / 2), e.Y(22.3), 2.6 * S, C.slate, C.ochre, C.pine)
	for _, a in { 28, 35.5, 43 } do window(e, a, a + 5, 16.2, 18.8, 1) end
	-- the truck well: dock wall, bumpers, the sunken pad
	local w0, w1 = A(WELL.z1), A(WELL.z0)
	ground(e, -2, w0)
	ground(e, w1, 92)
	e.rect(w0, -3.8, w1, 0, C.concrete, 'stroke="#7d8186" stroke-width="0.8"')
	e.rect(w0, -4.6, w1, -3.8, "#8B8F86")
	for i, z in DOCKS do
		local c = A(z)
		e.rect(c - 5.4, 0, c + 5.4, 11.4, "#2C2F33")
		e.rect(c - 4.5, 0, c + 4.5, 10.8, "url(#rollup)", 'stroke="#222" stroke-width="0.8"')
		e.rect(c - 1.0, 11.7, c + 1.0, 13.0, C.ochre)
		e.text(c, 12.35, tostring(i), 8, 'fill="#3B464E" font-weight="800"')
		for _, d in { -4.0, 3.2 } do e.rect(c + d, -1.4, c + d + 0.8, -0.2, "#1d1d1d") end
	end
	e.rect(w0, 13.3, w1, 13.6, C.slate)
	e.rect(w0, 13.6, w1, 15.0, C.ochre)
	e.text((w0 + w1) / 2, 14.3, "DELIVERIES · DOCKS 1–2", 8, 'fill="#3B464E" font-weight="800" letter-spacing="1" ' .. SANS)
	e.rect(A(-823) - 4.75, -2.8, A(-823) + 4.75, 7.7, C.truck, 'opacity="0.55" stroke="#9a9a9a" stroke-width="0.8" stroke-dasharray="3 2"')
	-- the ground-level door (bicycles, on foot, the forklift) and the staff door
	local gd0, gd1 = A(-844.5), A(-853.5)
	e.rect(gd0, 0, gd1, 10.8, "url(#rollup)", 'stroke="#3B464E" stroke-width="1.4"')
	e.rect(gd0, 11.4, gd1, 12.9, C.ochre)
	e.text((gd0 + gd1) / 2, 12.15, "GOODS-IN · BIKES", 6.5, 'fill="#3B464E" font-weight="800" ' .. SANS)
	e.rect(A(-811.5), 0, A(-815), 8, C.slate)
	e.rect(A(-811.5) + 0.3, 0.3, A(-815) - 0.3, 7.7, "#56626B")
	e.rect(A(-811) , 8.5, A(-815.5), 9.1, C.slate)
	e.text(A(-813.25), 9.9, "STAFF", 6, 'fill="#3B464E" font-weight="700"')
	-- the drive-through exit gantry, a pickup with a trailer coming out
	local l0, l1 = A(LANE.z1), A(LANE.z0)
	e.rect(l0 + 0.2, 0, l0 + 0.9, 16.4, C.slate)
	e.rect(l1 - 0.9, 0, l1 - 0.2, 16.4, C.slate)
	e.rect(l0, 15.6, l1, 17.6, C.ochre)
	e.text((l0 + l1) / 2, 16.6, "EXIT · DRIVE-THROUGH", 7.5, 'fill="#3B464E" font-weight="800" letter-spacing="1" ' .. SANS)
	local pc = (l0 + l1) / 2
	e.rect(pc - 3.9, 0.9, pc + 3.9, 4.6, "#5E6F7E", 'rx="3"')
	e.rect(pc - 3.0, 4.6, pc + 3.0, 7.2, "#5E6F7E", 'rx="4"')
	e.rect(pc - 2.5, 4.9, pc + 2.5, 6.8, C.glassD)
	e.rect(pc - 3.6, 2.4, pc - 2.4, 3.3, "#FFE7A8")
	e.rect(pc + 2.4, 2.4, pc + 3.6, 3.3, "#FFE7A8")
	for _, d in { -3.4, 3.4 } do e.rect(pc + d - 0.8, 0, pc + d + 0.8, 1.6, "#1d1d1d") end
	e.text(pc, -2.4, "pickup and trailer", 7.5, 'fill="#444"')
	-- outdoor storage beyond the store (bricks, blocks)
	pallet(e, A(-871.5), A(-875.5), 3.6, "bricks")
	pallet(e, A(-876), A(-879.5), 3.2, "blocks")
	e.rect(A(-880) - 0.3, 0, A(-880) + 0.3, 7, "#4e3c2a")
	-- the staff area: a bike rack and bins
	for _, a in { 4, 6, 8 } do e.line({ { a, 0 }, { a, 2.6 }, { a + 1.2, 2.6 }, { a + 1.2, 0 } }, C.slate, 1.6) end
	e.rect(11, 0, 16.5, 4.2, C.slate)
	-- labels
	local el = ey + (TOP + 4.6) * S + 14
	sh.text(e.X(6.5), el, "Staff area", 10.5, 'text-anchor="middle" fill="#444"')
	sh.text(e.X((w0 + w1) / 2), el, "Docks in the truck well", 10.5, 'text-anchor="middle" fill="#444"')
	sh.text(e.X((w0 + w1) / 2), el + 14, "trucks back in off the Service Road", 10.5, 'text-anchor="middle" fill="#444"')
	sh.text(e.X(58), el, "Ground-level door", 10.5, 'text-anchor="middle" fill="#444"')
	sh.text(e.X((l0 + l1) / 2), el + 14, "Lane exit to the turning circle", 10.5, 'text-anchor="middle" fill="#444"')
	sh.text(e.X(85), el, "Outdoor yard", 10.5, 'text-anchor="middle" fill="#444"')

	-- The timber shed: section, looking east ------------------------------------------------------
	local cx0 = 30 + 96 * S + 40
	sh.text(cx0, ey - 12, "Timber shed: section through the lane, looking east", 15, 'font-weight="700"')
	-- a = z + 880: 0 at the north fence (left), 36 at the shed's south side (right)
	local c = panel(sh, cx0 + 5 * S, ey, S, true, TOP)
	c.rect(-5, 0, 41, TOP, C.sky)
	ground(c, -5, 41)
	c.rect(-4.6, 0, -0.8, 3.4, C.hedge, 'rx="6"')
	c.rect(-0.6, 0, -0.2, 6.5, "#4e3c2a")
	c.text(-1.6, -2.4, "fence, hedge", 7, 'fill="#444"')
	-- trusses and the roof
	c.line({ { -1.2, SEAVE - 0.2 }, { 18, SRIDGE + 0.3 }, { 37.2, SEAVE - 0.2 } }, C.galvD, 3.4)
	c.rect(-0.6, SEAVE - 1.0, 36.6, SEAVE - 0.4, C.cedarD)
	c.rect(17.7, SEAVE - 0.4, 18.3, SRIDGE - 0.1, C.cedarD)
	c.line({ { 18, SEAVE - 0.4 }, { 8.5, 17.9 } }, C.cedarD, 3)
	c.line({ { 18, SEAVE - 0.4 }, { 27.5, 17.9 } }, C.cedarD, 3)
	c.rect(-0.4, 0, 0.4, SEAVE - 0.4, C.cedarD)
	c.rect(35.6, 0, 36.4, SEAVE - 0.4, C.cedarD)
	-- the racks: lumber in the north bank, sheet goods and decking in the south bank
	lumberOnArms(c, 1.6, 8.4, { 1.8, 5.0, 8.2, 11.4 }, 1.2, 9.0, 1.0)
	lumberOnArms(c, 27.6, 34.4, { 1.8, 5.0, 8.2, 11.4 }, 26.8, 34.8, 35.0)
	c.rect(36.4, 3, 36.9, SEAVE - 0.4, C.cedar)
	-- the lane, with a pickup's trailer from behind
	c.rect(10, -0.8, 26, 0, "#6F6F73")
	c.rect(14.2, 1.5, 21.8, 2.1, "#4a4a4a")
	c.rect(14.4, 2.1, 21.6, 4.8, "url(#lumberE)", 'stroke="#B48E4E" stroke-width="0.5"')
	for _, a in { 14.6, 21.4 } do c.rect(a - 0.6, 0, a + 0.6, 2.2, "#1d1d1d") end
	c.rect(14.6, 4.8, 21.4, 7.2, "#5E6F7E", 'rx="3"')
	c.rect(15.4, 5.3, 20.6, 6.9, C.glassD)
	-- dimensions
	c.line({ { 10, -2.4 }, { 26, -2.4 } }, "#555", 1.2, 'marker-end="url(#ah-staffc)" marker-start="url(#ah-staffc)"')
	c.text(18, -3.5, "lane 16", 9, 'fill="#333"')
	c.line({ { 24.6, 0.2 }, { 24.6, SEAVE - 1.1 } }, "#555", 1.2, 'marker-end="url(#ah-staffc)" marker-start="url(#ah-staffc)"')
	c.vtext(23.6, 9.5, "14 clear", 9, 'fill="#333"')
	sh.lines(cx0 + 46 * S + 10, ey + 20, {
		"North racks (left): lumber by size,",
		"   on four levels of cantilever arms:",
		"   studs, joists, boards, treated,",
		"   posts and beams, up to 20 long.",
		"South racks (right): plywood and OSB,",
		"   decking, mouldings and trim, and",
		"   the cut-to-size saw.",
		"The lane: 16 wide and 14 clear under",
		"   the trusses; a pickup with a 16-stud",
		"   trailer (about 40 long) stops beside",
		"   the right bay under the 44-long",
		"   roof and drives on: no reversing.",
		"Behind the south racks a slatted",
		"   screen faces the customer parking.",
	}, 11, 16.5, 'fill="#333"')

	-- Colours, materials ----------------------------------------------------------------------------
	local my = el + 56
	sh.text(20, my, "Colours", 15, 'font-weight="700"')
	local swatches = {
		{ "Honey cedar", C.cedar, "#B9875A", "store walls (vertical boards), porch, shed frames and screens" },
		{ "Ochre", C.ochre, "#C98B26", "the brand: sign boards, canopy fascias, gantries, the forklift" },
		{ "Slate", C.slate, "#3B464E", "the store's standing-seam roof, frames, lettering, rack uprights" },
		{ "Split-face block", C.block, "#A8A195", "the base course, yard bays and the pylon's base" },
		{ "Galvanised steel", C.galv, "#A9B0B4", "the timber shed's roof, rack arms, gates and railings" },
		{ "Cream", C.cream, "#F2E8D0", "lettering on slate, trims, the window display boards" },
		{ "Pine (the stock)", C.pine, "#E3C690", "the lumber itself: racks full of pale boards, seen from the street" },
		{ "Brick red (the stock)", C.brick, "#A04A36", "pallets of bricks in the outdoor yard" },
	}
	for i, sw in swatches do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local x, y = 20 + col * 370, my + 16 + row * 54
		sh.add(string.format('<rect x="%d" y="%d" width="64" height="42" rx="4" fill="%s" stroke="#999" stroke-width="0.8"/>', x, y, sw[2]))
		sh.text(x + 74, y + 15, sw[1] .. "  " .. sw[3], 12.5, 'font-weight="700" fill="#1d1d1d"')
		sh.text(x + 74, y + 33, sw[4], 10.5, 'fill="#555"')
	end
	sh.text(20, my + 16 + 4 * 54 + 14, "Distinct from the neighbours: Keystone navy, gold and red brick; WB Produce green; Brightwater white and teal; Star Laundry buff, cobalt and red;", 11, 'fill="#555"')
	sh.text(20, my + 16 + 4 * 54 + 30, "the Copper Spoon ivory, copper and wine. The ochre is deeper and browner than Keystone's gold, and it avoids the real chains' orange, blue and red.", 11, 'fill="#555"')

	local mx = 790
	sh.text(mx, my, "Materials", 15, 'font-weight="700"')
	sh.lines(mx, my + 24, {
		"Store: vertical cedar boards on a split-face block base; a long, low slate standing-seam roof",
		"   (ridge east to west) with roof lights; slate window frames; big display windows in the showroom.",
		"Entrance: a timber porch on glulam posts with a gable carrying the logo; glass sliding doors; block",
		"   planters; the ochre \"SHOWROOM\" beam. Step-free from the forecourt and the parking.",
		"Warehouse front: the big ochre SAWYER board; high windows; the dock canopy in ochre and slate.",
		"Timber shed: glulam posts and timber trusses under a galvanised roof; cantilever racks with slate",
		"   uprights; a slatted cedar screen on its parking side; ochre gantries at the lane's entry and exit.",
		"Outdoor yard: concrete-block bays for sand, gravel, mulch and topsoil; pallets of pavers, bricks and",
		"   blocks; fencing panels in racks; a timber fence and hedge along the Linear Park.",
		"Inside: polished concrete floors, white walls, timber-faced counters, ochre department signs hung",
		"   high (phone-readable), slate shelving; the warehouse in grey with yellow staging lines.",
	}, 11.5, 19, 'fill="#333"')

	-- Name and signage --------------------------------------------------------------------------------
	local gy = my + 16 + 4 * 54 + 66
	sh.text(20, gy, "Name and signage", 15, 'font-weight="700"')
	sh.add(string.format('<rect x="20" y="%d" width="520" height="150" rx="6" fill="%s"/>', gy + 14, C.slate))
	logo(sh, 92, gy + 89, 100, C.ochre, C.slate, C.cream)
	sh.text(166, gy + 92, "SAWYER", 58, 'fill="#C98B26" font-weight="800" letter-spacing="4" ' .. SANS)
	sh.text(168, gy + 120, "LUMBER & BUILDING SUPPLY", 17, 'fill="#F2E8D0" font-weight="700" letter-spacing="2.5" ' .. SANS)
	sh.text(168, gy + 143, "Lumber · Building materials · Plumbing · Electrical · Contractors", 11.5, 'fill="#D3A67A"')
	sh.add(string.format('<rect x="560" y="%d" width="520" height="150" rx="6" fill="%s"/>', gy + 14, C.ochre))
	logo(sh, 632, gy + 89, 100, C.slate, C.ochre, C.pine)
	sh.text(706, gy + 92, "SAWYER", 58, 'fill="#3B464E" font-weight="800" letter-spacing="4" ' .. SANS)
	sh.text(708, gy + 120, "LUMBER & BUILDING SUPPLY", 17, 'fill="#3B464E" font-weight="700" letter-spacing="2.5" ' .. SANS)
	sh.text(708, gy + 143, "Family owned since 1962", 11.5, 'fill="#3B464E" font-style="italic"')
	sh.lines(1100, gy + 30, {
		"The logo: a carpenter's square around three stacked",
		"boards, in a rounded square badge.",
		"The name in a tall, bold condensed type, all capitals;",
		"\"LUMBER & BUILDING SUPPLY\" in spaced capitals beneath.",
		"In the game: Roboto Condensed Bold (not used by any",
		"other business); I can photograph it with two other",
		"candidates in Studio, as for the Copper Spoon.",
		"Other names if you prefer: Hollis Lumber Co., or",
		"Plumb Line Building Supply.",
	}, 11.5, 17, 'fill="#333"')

	-- Why it reads as a builders' merchant; budget -------------------------------------------------------
	local ty = gy + 200
	sh.text(20, ty, "Why it reads as a builders' merchant, not another warehouse", 15, 'font-weight="700"')
	sh.lines(20, ty + 22, {
		"· The stock is the show: racks of pale lumber under an open timber shed, pallets of pavers, bricks and fencing along the lane.",
		"· Real timber outside (cedar walls, glulam posts, a timber porch) and a pitched roof, against Commerce Park's flat roofs.",
		"· Customers see a showroom with big windows and a porch; trucks and forklifts work behind and beside it, never in front.",
		"· You can drive straight through the yard, as at a real lumber yard, and get loaded from the rack beside you.",
	}, 12, 19, 'fill="#333"')
	sh.text(900, ty, "Performance budget", 15, 'font-weight="700"')
	sh.lines(900, ty + 22, {
		"· About 2,000 parts in all (the Copper Spoon is 2,435). Lumber stacks are one",
		"   generated model per size, reused, not hundreds of boards.",
		"· At most 16 lights, no shadow casters; the shed's lamps glow without lights.",
		"· About 10 new images (lumber, pavers, fencing, bags), measured in a fresh session.",
	}, 12, 19, 'fill="#333"')
	sh.write("docs/world/westbridge/13-building-supplies-concept.svg")
end

------------------------------------------------------------------------------------------------
-- Sheet 14: the layout
local function sitePlanBase(p, X0, Z0, X1, Z1)
	local function R(x0, z0, x1, z1, fill, extra) p.rect(x0, z0, x1, z1, fill, extra) end
	R(X0, Z0, X1, Z1, C.grass)
	R(X0, Z0, X1, -880, C.lawn) -- the Linear Park buffer
	R(-594, Z0, -572, Z1, C.asphalt) -- Westbridge Loop
	p.line({ { -583, Z0 }, { -583, Z1 } }, "#f5d76e", 1.2, 'stroke-dasharray="8 6"')
	R(X0, -786, X1, Z1, C.asphalt) -- Commerce Way
	p.line({ { X0, -770 }, { X1, -770 } }, "#f5d76e", 1.2)
	R(-572, -791, -412, -786, C.walk)
	R(-388, -791, X1, -786, C.walk)
	R(-412, -856, -388, Z1, C.asphalt) -- the Service Road
	p.line({ { -400, -834 }, { -400, -786 } }, "#f5d76e", 1.2, 'stroke-dasharray="8 6"')
	p.circle(-400, -856, 22, C.asphalt)
	p.circle(-400, -856, 6, C.lawn, 'stroke="#d6d2c8" stroke-width="1.5"')
	p.circle(-400, -856, 5.2, "#4f7a3b", 'opacity="0.9"')
end

local function lotSpaces(p, R, lw)
	R(LOT.x0, LOT.z0, LOT.x1, LOT.z1, C.asphalt)
	for i = 0, 4 do p.line({ { -570 + i * 9, LOT.z0 }, { -570 + i * 9, AISLE.z0 } }, "#ffffff", lw) end
	for _, x in { -571.6, -562.6, -553.6, -541, -528.4 } do p.line({ { x, AISLE.z1 }, { x, LOT.z1 } }, "#ffffff", lw) end
	for _, x0 in { -553.6, -541 } do
		R(x0 + 0.3, AISLE.z1 + 0.4, x0 + 9, LOT.z1 - 0.4, "#2e5fa8", 'opacity="0.55"')
		R(x0 + 9, AISLE.z1 + 0.4, x0 + 12.6, LOT.z1 - 0.4, "url(#hatch)")
		p.text(x0 + 4.65, -809, "♿", 12, 'fill="#ffffff"')
	end
	R(-532, AISLE.z0, -528, AISLE.z1, "url(#zebra)")
end

local function layoutSheet()
	local sh = sheet(1560, 1520)
	sh.text(20, 36, "Sawyer Lumber & Building Supply (site 9): site plan, vehicle routes and ground plan, for approval", 22, 'font-weight="700"')
	sh.text(20, 60, "Customers park off Westbridge Loop and walk in from the side; pickups drive straight through the yard along the back; supplier trucks back into the docks off the Service Road.", 12.5, 'fill="#444"')
	sh.text(20, 79, "The store and the yard are swapped from the greybox (store east, yard west), so the docks face the Service Road and turning circle as at WB Produce.", 12.5, 'fill="#444"')

	-- Site plan with the vehicle routes, 4 px per stud --------------------------------------------------
	local S = 4
	local X0, Z0, X1, Z1 = -604, -898, -372, -772
	sh.text(20, 102, "Site plan and vehicle circulation", 15, 'font-weight="700"')
	local oy = 114
	local p = panel(sh, 20 - X0 * S, oy - Z0 * S, S, false, 0)
	local function R(x0, z0, x1, z1, fill, extra) p.rect(x0, z0, x1, z1, fill, extra) end
	sitePlanBase(p, X0, Z0, X1, Z1)
	p.text(-470, -889, "Linear Park (buffer); Westbridge Residential's future homes beyond", 10, 'fill="#2f4a22"')
	-- the boundary: hedge and fence along the park
	R(-572, -881.5, -422, -880, C.hedge)
	-- the drive-through lane and the yard surfaces
	R(-572, LANE.z0, -421, LANE.z1, C.yard)
	R(-452, -854, -421, -844, C.yard)
	for x = -566, -430, 12 do p.line({ { x, -862 }, { x + 5, -862 } }, "#ffffff", 1.2) end
	-- the shed: racks under a roof outline
	R(SHED.x0, SHED.z0, SHED.x1, LANE.z0, "url(#lumberT)", 'stroke="#8F6640" stroke-width="0.8"')
	R(SHED.x0, LANE.z1, SHED.x1, SHED.z1, "url(#lumberT)", 'stroke="#8F6640" stroke-width="0.8"')
	R(SHED.x0, SHED.z0, SHED.x1, SHED.z1, "none", 'stroke="#5E4329" stroke-width="2" stroke-dasharray="7 4"')
	p.line({ { SHED.x0, -862 }, { SHED.x1, -862 } }, "#858C91", 0.8, 'stroke-dasharray="2 4"')
	p.text(-542, -875, "timber shed: lumber racks", 8.5, 'fill="#3b2a18" font-weight="700"')
	p.text(-542, -849, "sheet goods · decking · saw", 8.5, 'fill="#3b2a18" font-weight="700"')
	-- the outdoor yard along the north side of the lane
	R(-520, -880, -508, -875, "#ffffff", 'stroke="#d4a017" stroke-width="1.2"')
	R(-508, -880, -490, -870, "url(#fence)")
	R(-490, -880, -472, -870, "url(#pavers)")
	for i, col in { C.sand, C.gravel, C.mulch, C.soil } do R(-472 + (i - 1) * 6, -880, -466.6 + (i - 1) * 6, -872, col, 'stroke="#8C867A" stroke-width="1.6"') end
	R(-448, -880, -440, -871, "url(#bricks)")
	R(-439, -880, -432, -871, "url(#cblocks)")
	p.text(-458, -867.6, "outdoor yard", 8, 'fill="#333" font-weight="700"')
	-- the gatehouse at the entry
	R(-571, -853, -565, -846, C.cedar, 'stroke="#5E4329" stroke-width="1"')
	-- the store
	R(STORE.x0, STORE.z0, STORE.x1, STORE.z1, C.slate, 'stroke="#222" stroke-width="1.5"')
	p.line({ { STORE.x0, -832 }, { STORE.x1, -832 } }, C.slateL, 1.4)
	for _, x in { -508, -494, -474, -462 } do R(x - 2.4, -848, x + 2.4, -834, "#8FA3AE") end
	p.text(-499, -821, "showroom", 10, 'fill="#ffffff" font-weight="700"')
	p.text(-467, -821, "warehouse", 10, 'fill="#ffffff" font-weight="700"')
	R(-510, -810, -498, -803, C.cedar, 'stroke="#5E4329" stroke-width="1"')
	-- forecourt, plaza, planting
	R(-528, -810, -452, -791, C.forecourt)
	R(-528, -843, -516, -810, C.forecourt)
	R(-520, -847, -516, -844, "#3B464E")
	for _, q in { { -522, -797 }, { -470, -797 } } do p.circle(q[1], q[2], 3.6, "#4f7a3b", 'opacity="0.85"') end
	R(-572, -802, -528, -791, C.lawn)
	R(-570, -798.5, -564, -797, C.slate)
	-- the customer lot
	lotSpaces(p, R, 1)
	-- the truck well and the staff area
	R(WELL.x0, WELL.z0, -432, WELL.z1, "#5E6166")
	R(-432, WELL.z0, WELL.x1, WELL.z1, "#7A7E83")
	p.line({ { -452, WELL.z0 }, { -412, WELL.z0 } }, "#d4a017", 2)
	p.line({ { -452, WELL.z1 }, { -412, WELL.z1 } }, "#d4a017", 2)
	for _, z in DOCKS do R(-451.5, z - 4.75, -421.5, z + 4.75, C.truck, 'stroke="#2F6FB0" stroke-width="1.2" rx="2"') end
	R(-452, -816, -412, -791, C.asphalt)
	for _, x in { -438, -429, -420 } do p.line({ { x, -816 }, { x, -803 } }, "#ffffff", 1) end
	R(-450, -814, -446, -810, C.slate)
	-- the routes -----------------------------------------------------------------------------
	-- pickups and trailers: in from the Loop, through the shed, out by the turning circle
	p.flow({ { -579.5, -778 }, { -579.5, -855 }, { -573, -862 }, { -430, -862 }, { -415, -858 }, { -409, -848 }, { -407, -820 }, { -407, -790 } }, "pickup", nil, 3.4)
	-- customers' cars: into the lot from the Loop and back out
	p.flow({ { -575, -778 }, { -575, -819.5 }, { -556, -819.5 } }, "car", nil, 2.6)
	p.flow({ { -556, -826 }, { -588.5, -826 }, { -588.5, -790 } }, "car", "5 3", 2.2)
	-- supplier trucks: up the Service Road, back into the docks, out again
	p.flow({ { -392, -778 }, { -393, -843 } }, "truck", nil, 3.2)
	p.flow({ { -396, -842 }, { -404, -836 }, { -420, -830 }, { -440, -830 } }, "truck", "6 4", 2.8)
	p.flow({ { -412, -823 }, { -404, -812 }, { -404, -790 } }, "truck", nil, 2.4)
	-- forklifts: the warehouse's yard door to the shed and the outdoor yard
	p.flow({ { -467.5, -852 }, { -467.5, -859 }, { -535, -859 } }, "fork", "4 3", 2.4)
	p.flow({ { -467.5, -859 }, { -482, -866 }, { -482, -871 } }, "fork", "4 3", 2.4)
	-- people on foot: from the parking and the sidewalk to the showroom entrance
	p.flow({ { -556, -822.5 }, { -523, -822.5 }, { -523, -806 }, { -506, -806 } }, "walk", "2 3", 2.4)
	p.flow({ { -490, -789 }, { -490, -800 }, { -502, -802.5 } }, "walk", "2 3", 2.4)
	-- bicycles (Hartwell restock): the Service Road to the ground-level door
	p.flow({ { -395.5, -790 }, { -398, -830 }, { -415, -848 }, { -449, -849 } }, "bike", "6 3", 2.2)
	-- staff cars
	p.flow({ { -406.5, -806 }, { -425, -806 } }, "staffc", nil, 2)
	-- entry and exit tags
	local function tag(x, z, n, col)
		p.circle(x, z, 3.0, col, 'stroke="#ffffff" stroke-width="1.5"')
		p.text(x, z, n, 9.5, 'fill="#ffffff" font-weight="800"')
	end
	tag(-567, -867.5, "1", FLOW.pickup)
	tag(-426, -873, "2", FLOW.pickup)
	tag(-567, -832.5, "3", FLOW.car)
	tag(-384, -830, "4", FLOW.truck)
	tag(-384, -812, "5", FLOW.bike)
	tag(-484, -795, "6", FLOW.walk)
	-- road names
	p.vtext(-583, -808, "Westbridge Loop", 10, 'fill="#ffffff" font-weight="700"')
	p.text(-470, -777, "Commerce Way", 11, 'fill="#ffffff" font-weight="700"')
	p.vtext(-400, -812, "Service Road", 9.5, 'fill="#ffffff" font-weight="700"')
	p.text(-400, -872.5, "turning circle", 8, 'fill="#ffffff"')
	p.text(-551, -836, "customer parking", 9, 'fill="#ffffff"')
	p.text(-480, -800, "forecourt", 9, 'fill="#5a5243"')
	p.text(-432, -799, "staff", 8.5, 'fill="#ffffff"')
	p.text(-437, -849, "bike door", 7.5, 'fill="#333"')
	p.text(-428, -830, "docks", 8, 'fill="#ffffff"')
	R(-376, -880, X1, -831, "#c7c2b6", 'opacity="0.6"')
	p.vtext(-374, -856, "site 10 (later)", 8, 'fill="#333"')
	-- north arrow, scale
	local nx, ny = 20 + (X1 - X0) * S - 18, oy + 26
	sh.add(string.format('<g transform="translate(%d,%d)"><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g>', nx, ny))
	local by = oy + (Z1 - Z0) * S + 16
	sh.add(string.format('<g transform="translate(20,%d)"><rect width="200" height="6" fill="#fff" stroke="#222"/><rect width="100" height="6" fill="#222"/><text x="200" y="-4" font-size="11" text-anchor="end">50 studs</text></g>', by))

	-- the routes key, the entries and exits, the clearances
	local kx = 20 + (X1 - X0) * S + 34
	sh.text(kx, 102, "Vehicle routes", 13, 'font-weight="700"')
	local keys = {
		{ "pickup", nil, "Pickups and trailers: one way through the yard" },
		{ "car", nil, "Customers' cars: the parking (in and out)" },
		{ "truck", nil, "Supplier trucks (dashed: reversing onto a dock)" },
		{ "fork", "4 3", "Forklifts: warehouse ⇄ shed ⇄ outdoor yard" },
		{ "walk", "2 3", "People on foot: to the showroom entrance" },
		{ "bike", "6 3", "Bicycles: Hartwell restock (Level 11)" },
		{ "staffc", nil, "Staff cars" },
	}
	for i, k in keys do
		local y = 122 + (i - 1) * 20
		sh.add(string.format('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="3" %s marker-end="url(#ah-%s)"/>', kx, y, kx + 34, y, FLOW[k[1]], k[2] and ('stroke-dasharray="' .. k[2] .. '"') or "", k[1]))
		sh.text(kx + 44, y + 4, k[3], 11.5, 'fill="#222"')
	end
	local ey = 122 + 7 * 20 + 14
	sh.text(kx, ey, "Entries and exits", 13, 'font-weight="700"')
	sh.lines(kx, ey + 20, {
		"1  Drive-through IN: a gate off Westbridge Loop, 76 north of Commerce Way",
		"     (a gatehouse checks orders). One way, eastbound.",
		"2  Drive-through OUT: into the turning circle, then the Service Road",
		"     south to Commerce Way. No reversing anywhere in the yard.",
		"3  Customer parking IN and OUT: off Westbridge Loop, 37 north of",
		"     Commerce Way; 6 spaces and 2 accessible spaces by the walkway.",
		"4  Supplier trucks: north on the Service Road, reverse onto docks 1–2,",
		"     leave south. They never enter the parking or the yard.",
		"5  Staff and bicycles: the Service Road; staff parking beside the well;",
		"     bicycles to the ground-level door beside the docks.",
		"6  People on foot: from Commerce Way's sidewalk across the forecourt;",
		"     from the parking along a marked walkway (no lanes crossed).",
	}, 11, 16, 'fill="#333"')
	local cy = ey + 20 + 12 * 16 + 14
	sh.text(kx, cy, "Clearances", 13, 'font-weight="700"')
	sh.lines(kx, cy + 20, {
		"· Lane 16 wide, 14 clear under the shed; a 40-long pickup and trailer",
		"   fits under the 44-long roof while it's loaded.",
		"· Dock face to the Service Road's far edge: 64, as at WB Produce;",
		"   trucks 3.5 apart on the two docks; doors 9 × 10.8 with shelters.",
		"· Parking: aisle 13, spaces 9 × 14, accessible 9 × 14 + 3.6 hatched.",
		"· Forklifts cross only the yard lane (yard speed), never the parking,",
		"   the forecourt or the walkway; two forklift bays, out of the lanes.",
	}, 11, 16, 'fill="#333"')

	-- Ground plan, 7 px per stud --------------------------------------------------------------------
	local P = 7
	local GX0, GZ0, GX1, GZ1 = -576, -884, -408, -800
	local gy = by + 44
	sh.text(20, gy, "Ground plan: the yard, the showroom and the warehouse", 15, 'font-weight="700"')
	local g = panel(sh, 20 - GX0 * P, gy + 14 - GZ0 * P, P, false, 0)
	local function G(x0, z0, x1, z1, fill, extra) g.rect(x0, z0, x1, z1, fill, extra) end
	G(GX0, GZ0, GX1, GZ1, "#eef0ea")
	G(GX0, GZ0, -572, GZ1, "#cfd1d4")
	G(GX0, GZ0, GX1, -880, "#dfe7d6")
	-- lane, outdoor yard, shed
	G(-572, LANE.z0, -421, LANE.z1, "#d7d9dc")
	for x = -566, -432, 10 do g.line({ { x, -862 }, { x + 5, -862 } }, "#ffffff", 2) end
	g.text(-500, -864.4, "drive-through lane · one way →", 9.5, 'fill="#B8622A" font-weight="700"')
	G(-452, -854, -421, -844, "#d7d9dc")
	for _, x in { -564, -553, -542, -531, -520 } do
		for _, z in { -880, -844 } do G(x - 0.5, z - 0.5, x + 0.5, z + 0.5, C.cedarD) end
	end
	G(SHED.x0, SHED.z0, SHED.x1, SHED.z1, "none", 'stroke="#5E4329" stroke-width="1.6" stroke-dasharray="7 4"')
	local NB = { "Studs and joists", "Boards and planks", "Treated lumber", "Posts and beams" }
	local SB = { "Plywood and OSB", "Decking", "Mouldings and trim", "Cut-to-size saw" }
	for i = 1, 4 do
		local x0 = SHED.x0 + (i - 1) * 11
		G(x0 + 0.3, -879.6, x0 + 10.7, -872.6, "url(#lumberT)", 'stroke="#8F6640" stroke-width="0.8"')
		G(x0 + 0.3, -872.6, x0 + 10.7, -871.8, C.slateL)
		g.text(x0 + 5.5, -876.2, NB[i], 8, 'fill="#3b2a18" font-weight="700"')
		g.text(x0 + 5.5, -870.9, "N" .. i, 7, 'fill="#3B464E" font-weight="800"')
		local fill = i == 4 and "#E9E2D0" or "url(#lumberT)"
		G(x0 + 0.3, -851.2, x0 + 10.7, -844.4, fill, 'stroke="#8F6640" stroke-width="0.8"')
		G(x0 + 0.3, -852.0, x0 + 10.7, -851.2, C.slateL)
		g.text(x0 + 5.5, -847.8, SB[i], 8, 'fill="#3b2a18" font-weight="700"')
		g.text(x0 + 5.5, -852.9, "S" .. i, 7, 'fill="#3B464E" font-weight="800"')
	end
	G(-570.6, -853, -565.4, -846.4, C.cedar, 'stroke="#5E4329" stroke-width="1"')
	g.vtext(-568, -849.7, "gatehouse", 7.5, 'fill="#ffffff" font-weight="700"')
	G(-571, LANE.z0, -570.4, LANE.z1, "#3B464E")
	g.text(-574, -862, "gate", 8, string.format('fill="#333" transform="rotate(-90 %.1f %.1f)"', g.X(-574), g.Y(-862)))
	-- the outdoor yard
	G(-520, -880, -508, -875, "#ffffff", 'stroke="#d4a017" stroke-width="1.4"')
	g.text(-514, -877.5, "forklift bay", 7.5, 'fill="#7a5c00" font-weight="700"')
	G(-508, -880, -490, -871, "url(#fence)")
	g.text(-499, -875.5, "Fencing: panels, posts", 7.5, 'fill="#ffffff" font-weight="700"')
	G(-490, -880, -472, -871, "url(#pavers)")
	g.text(-481, -875.5, "Pavers and edging", 7.5, 'fill="#3b2a18" font-weight="700"')
	local BAYS = { { C.sand, "sand" }, { C.gravel, "gravel" }, { C.mulch, "mulch" }, { C.soil, "topsoil" } }
	for i, b in BAYS do
		local x0 = -472 + (i - 1) * 6
		G(x0, -880, x0 + 6, -872, b[1], 'stroke="#8C867A" stroke-width="2.2"')
		g.text(x0 + 3, -876, b[2], 7, i > 2 and 'fill="#ffffff"' or 'fill="#333"')
	end
	g.text(-460, -871.1, "Landscaping bays", 7.5, 'fill="#333" font-weight="700"')
	G(-447.6, -880, -440.4, -871, "url(#bricks)")
	G(-439.6, -880, -432.4, -871, "url(#cblocks)")
	g.text(-440, -870.0, "Bricks · blocks", 7.5, 'fill="#333" font-weight="700"')
	-- the store: zones
	local s = STORE
	G(s.x0, s.z0, SPLIT, s.z1, C.showroom)
	G(SPLIT, s.z0, s.x1, s.z1, C.warehouse)
	G(s.x0, s.z0, SPLIT, -848, C.staff, 'stroke="#555" stroke-width="1"')
	for _, x in { -505, -494 } do g.line({ { x, s.z0 }, { x, -848 } }, "#555", 1) end
	g.text(-510.5, -851, "Office", 8, 'fill="#222" font-weight="700"')
	g.text(-499.5, -851, "Staff room", 8, 'fill="#222" font-weight="700"')
	g.text(-488, -851, "WCs", 8, 'fill="#222" font-weight="700"')
	-- departments: gondolas and wall shelving
	G(s.x0 + 0.3, -846, s.x0 + 1.6, -820, "#8E9AA3")
	for _, x in { -509, -501, -493 } do G(x - 1, -845, x + 1, -822, "#8E9AA3", 'stroke="#555" stroke-width="0.6"') end
	local DEPTS = { { -512, "Plumbing" }, { -504.5, "Electrical" }, { -497, "Building" }, { -489, "Contractor" } }
	for _, d in DEPTS do G(d[1] - 3.4, -843.4, d[1] + 3.4, -841.6, C.ochre) ; g.text(d[1], -842.5, d[2], 7.5, 'fill="#3B464E" font-weight="800"') end
	g.text(-497, -840.2, "materials", 7, 'fill="#3B464E" font-weight="700"')
	g.text(-489, -840.2, "supplies", 7, 'fill="#3B464E" font-weight="700"')
	G(-486.2, -846, -484.2, -828, C.desk, 'stroke="#8F6640" stroke-width="1"')
	g.vtext(-485.2, -837, "Contractor desk · pickups", 7.5, 'fill="#5E4329" font-weight="700"')
	for _, x in { -497, -490 } do G(x - 2.5, -817.5, x + 2.5, -815.5, C.desk, 'stroke="#8F6640" stroke-width="0.8"') end
	g.text(-493.5, -819, "checkouts", 7.5, 'fill="#333"')
	G(-507, s.z1 - 0.7, -501, s.z1 + 0.7, "#fbfaf7", 'stroke="#C98B26" stroke-width="1.4"')
	G(-510, -810, -498, -803, "#E9DCC6", 'stroke="#8F6640" stroke-width="1"')
	g.text(-504, -806.5, "porch", 8, 'fill="#5E4329" font-weight="700"')
	-- the warehouse
	G(SPLIT, -846, -474, -834, "#ffffff", 'stroke="#555" stroke-width="1" stroke-dasharray="2 2"')
	g.text(-478, -840, "pickup cage", 8, 'fill="#222" font-weight="700"')
	G(SPLIT, -832, -478.6, -812, "#C9B9A5", 'stroke="#555" stroke-width="0.8"')
	g.vtext(-480.3, -822, "cement · plaster · mortar", 7, 'fill="#222"')
	G(SPLIT, -853.4, -474, -848.6, "#E9E2D0", 'stroke="#555" stroke-width="0.8"')
	g.text(-478, -851, "drywall, insulation", 7, 'fill="#222"')
	for _, z in DOCKS do
		G(-465, z - 4.5, -452, z + 4.5, "none", 'stroke="#d4a017" stroke-width="2"')
		g.text(-458.5, z, "staging", 7.5, 'fill="#7a5c00"')
	end
	G(-465, -817, -456, -811, "#ffffff", 'stroke="#d4a017" stroke-width="1.4"')
	g.text(-460.5, -814, "forklift bay", 7, 'fill="#7a5c00" font-weight="700"')
	g.text(-471.5, -827, "forklift aisle 13", 8, string.format('fill="#555" transform="rotate(-90 %.1f %.1f)"', g.X(-471.5), g.Y(-827)))
	-- walls and doors
	G(s.x0, s.z0, s.x1, s.z1, "none", 'stroke="#222" stroke-width="4"')
	g.line({ { SPLIT, s.z0 }, { SPLIT, s.z1 } }, "#222", 2.5)
	local function door(x0, z0, x1, z1) G(x0, z0, x1, z1, "#fbfaf7", 'stroke="#C98B26" stroke-width="1.2"') end
	door(-472, s.z0 - 0.7, -463, s.z0 + 0.7) -- the yard door
	door(s.x1 - 0.7, -853.5, s.x1 + 0.7, -844.5) -- the ground-level door
	door(s.x1 - 0.7, -814.5, s.x1 + 0.7, -811.5) -- the staff door
	door(SPLIT - 0.7, -826, SPLIT + 0.7, -822) -- showroom to warehouse (staff)
	door(-494, -848.7, -491, -847.3)
	for _, z in DOCKS do door(s.x1 - 0.7, z - 4.5, s.x1 + 0.7, z + 4.5) end
	g.text(-467.5, -856.4, "yard door", 7.5, 'fill="#5E4329" font-weight="700"')
	-- the well, trucks, the bike area, the staff area
	G(WELL.x0, WELL.z0, -432, WELL.z1, "#B5B8BC")
	G(-432, WELL.z0, WELL.x1, WELL.z1, "#C9CCCF")
	for _, z in DOCKS do G(-451.5, z - 4.75, -421.5, z + 4.75, C.truck, 'stroke="#2F6FB0" stroke-width="1.2" stroke-dasharray="4 3" rx="3"') end
	g.text(-437, -830, "truck well: pad, then the ramp up", 8, 'fill="#333"')
	g.text(-437, DOCKS[1], "dock 1", 8, 'fill="#2F6FB0" font-weight="700"')
	g.text(-437, DOCKS[2], "dock 2", 8, 'fill="#2F6FB0" font-weight="700"')
	for _, x in { -442, -440, -438 } do G(x - 0.25, -852.4, x + 0.25, -850.6, C.slate) end
	g.text(-432, -849, "bike rack", 7.5, 'fill="#333"')
	G(-452, -816, -412, GZ1, "#d7d9dc")
	for _, x in { -438, -429, -420 } do g.line({ { x, -816 }, { x, -803 } }, "#ffffff", 2) end
	g.text(-429, -809, "staff parking", 8, 'fill="#555"')
	G(-451, -814, -446, -810, C.slate)
	g.text(-448.5, -812, "bins", 6.5, 'fill="#ffffff"')
	-- the parking edge and the plaza
	G(-572, LOT.z1, -528, GZ1, "#dfe7d6")
	lotSpaces(g, G, 1.6)
	g.text(-551, -836, "customer parking", 9, 'fill="#ffffff" font-weight="700"')
	G(-528, -843, -516, GZ1, "#F2EDE3")
	G(-516, -810, -452, GZ1, "#F2EDE3")
	G(-520, -847, -516, -844, "#3B464E")
	g.text(-518, -848.3, "staff gate", 6.5, 'fill="#333"')
	g.text(-522, -834, "walkway", 8, 'fill="#2E8B57" font-weight="700"')
	-- flows on the plan
	g.flow({ { -458.5, -837 }, { -471.5, -837 }, { -471.5, -851 }, { -467.5, -857 }, { -530, -859 } }, "fork", "4 3", 2.4)
	g.flow({ { -467.5, -857 }, { -485, -866 }, { -485, -871.5 } }, "fork", "4 3", 2.4)
	g.flow({ { -446, -825.6 }, { -463, -825.6 } }, "truck", nil, 2.4)
	g.flow({ { -462, -840 }, { -474, -840 } }, "truck", nil, 2.2)
	g.flow({ { -548, -822.5 }, { -522, -822.5 }, { -522, -806 }, { -504, -806 }, { -504, -812 } }, "walk", "2 3", 2.4)
	g.flow({ { -504, -812 }, { -504, -826 } }, "walk", "2 3", 2.4)
	g.flow({ { -444, -849 }, { -455, -849 } }, "bike", "6 3", 2.2)

	-- legend
	local lx = 20 + (GX1 - GX0) * P + 24
	local ly = gy + 26
	sh.text(lx, ly, "Key", 13, 'font-weight="700"')
	local zk = {
		{ C.showroom, "Showroom: four departments" }, { C.warehouse, "Warehouse" }, { C.staff, "Office, staff room, WCs" },
		{ C.desk, "Contractor desk, checkouts" }, { "#E3C690", "Lumber racks (timber shed)" }, { C.paver, "Outdoor yard stock" },
	}
	for i, k in zk do
		sh.add(string.format('<rect x="%d" y="%d" width="18" height="12" fill="%s" stroke="#333" stroke-width="0.8"/>', lx, ly + 6 + i * 18, k[1]))
		sh.text(lx + 26, ly + 16 + i * 18, k[2], 11, 'fill="#222"')
	end
	sh.add(string.format('<rect x="%d" y="%d" width="18" height="6" fill="#fbfaf7" stroke="#C98B26" stroke-width="1.2"/>', lx, ly + 6 + 7 * 18 + 3))
	sh.text(lx + 26, ly + 16 + 7 * 18, "Door", 11, 'fill="#222"')
	sh.add(string.format('<rect x="%d" y="%d" width="18" height="12" fill="none" stroke="#d4a017" stroke-width="2"/>', lx, ly + 6 + 8 * 18))
	sh.text(lx + 26, ly + 16 + 8 * 18, "Staging lane, forklift bay", 11, 'fill="#222"')
	sh.lines(lx, ly + 16 + 10 * 18, {
		"Store 64 × 44: showroom 34 wide,",
		"warehouse 30 wide (eaves 20).",
		"Shed 44 × 36 over the lane.",
		"Outdoor yard 88 × 10 along the",
		"lane's north side.",
	}, 11, 16, 'fill="#333"')

	-- Departments, standards, the jobs --------------------------------------------------------------------
	local ty = gy + 14 + (GZ1 - GZ0) * P + 30
	sh.text(20, ty, "The departments", 15, 'font-weight="700"')
	sh.lines(20, ty + 22, {
		"Lumber: the timber shed (racks N1–N4, S1–S3), the gatehouse and the cut-to-size saw.",
		"Building materials: an aisle in the showroom; bulk cement, plaster, mortar, drywall and",
		"   insulation in the warehouse, loaded onto pickups from the yard door; bricks and blocks outside.",
		"Plumbing: pipe, fittings, valves, fixtures and water heaters (wall bays and a gondola).",
		"Electrical: wire, boxes, breakers, switches and lighting.",
		"Contractor supplies: fixings, fasteners, hand and power tools, safety gear; the contractor",
		"   desk takes accounts and orders, and hands out pickups from the cage behind it.",
		"Outdoor yard: fencing, pavers and edging, landscaping bays (sand, gravel, mulch, topsoil).",
	}, 11.5, 18, 'fill="#333"')
	local cx = 640
	sh.text(cx, ty, "The Commerce Park standard", 15, 'font-weight="700"')
	sh.lines(cx, ty + 22, {
		"· Two docks in a truck well (WB Produce's), doors 9 × 10.8, soft shelters.",
		"· A staff door and a ground-level door beside the docks (bicycles, on foot).",
		"· Forklift aisle 13, staging lanes 9 × 13, two forklift bays, out of the lanes.",
		"· A pickup cage and a counter; ceilings 20 at the eaves, 26 at the ridge.",
		"· Step-free: forecourt, porch, showroom, plaza and walkway all at one level.",
		"· Department signs hung high in ochre, readable on a phone.",
		"· Vans and trucks turn in the turning circle; pickups never reverse.",
	}, 11.5, 18, 'fill="#333"')
	local jx = 1130
	sh.text(jx, ty, "The jobs (as already planned)", 15, 'font-weight="700"')
	sh.lines(jx, ty + 22, {
		"Level 11, Hartwell restock: boxed",
		"   hardware by bicycle, from the",
		"   contractor desk to Mr. Wilson.",
		"Level 11, Yard tidy: stack lumber",
		"   in the shed's racks.",
		"Later: pickup loads (13), supplies for",
		"   a player's maintenance business (15),",
		"   job-site deliveries (17), a contractor",
		"   account (19). Pay and XP unchanged.",
	}, 11.5, 18, 'fill="#333"')
	sh.write("docs/world/westbridge/14-building-supplies-layout.svg")
end

conceptSheet()
layoutSheet()
