-- (2026-12-17) Commerce Park's junctions for the academy's Class A vehicle, a day cab with a 28-ft pup
-- (truck-sim "pup"): corners A, B, C and G. A and B smaller than approved (12 and 13 instead of 15;
-- for approval), C and G as approved. Runs every turn in junctions-check.luau for the pup, a box
-- truck and a van, on the streets as built and with the corners, and draws the corners to scale
-- with the checked paths; the approved A and B are drawn dashed.
-- Planning only; nothing in the game reads this, and no road is changed.
--   lune run tools/westbridge-plan/junctions-picture [results.json]   (about 10 minutes; with a file,
--   the results are saved there and reused on the next run)
-- Writes docs/world/westbridge/17-tractor-trailer-junctions.svg.
-- World studs: north is -Z (drawn up), east is +X. Roads were read from Grind Line Test on 2026-12-16.

local fs = require("@lune/fs")
local sim = require("./truck-sim")
local J = require("./junctions-check")
local V = sim.vehicles

local C = {
	grass = "#7BA05B", asphalt = "#6F6F73", walk = "#C9CCD1", apron = "#B9BCC0", lot = "#5F6064",
	plot = "#DCD6CA", acad = "#E9E2D2", line = "#F5D76E", text = "#1D1D1D", white = "#FFFFFF",
	new = "#3F3F44", removed = "#E8743B", rig = "#2F6FB0", today = "#1F8A70", accessible = "#2E5FA8",
	lamp = "#F2C94C", sign = "#7B3FA0", grey = "#8A8F96",
}

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local function sheet(W, H)
	local s = { out = {}, W = W, H = H }
	function s.add(str) table.insert(s.out, str) end
	function s.text(x, y, str, size, extra)
		s.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" xml:space="preserve" %s>%s</text>', x, y, tostring(size or 12), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function s.lines(x, y, list, size, gap, extra)
		for i, str in list do s.text(x, y + (i - 1) * gap, str, size, extra) end
		return y + #list * gap
	end
	function s.write(path)
		local defs = {
			'<marker id="ah-rig" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="4" markerHeight="4" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#2F6FB0"/></marker>',
			'<marker id="ah-today" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="4" markerHeight="4" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#1F8A70"/></marker>',
			'<pattern id="removed" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="6" fill="#F6C9A8"/><path d="M0,0 V6" stroke="#E8743B" stroke-width="2"/></pattern>',
			'<pattern id="acc" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="6" fill="#DCE6F5"/><path d="M0,0 V6" stroke="#2E5FA8" stroke-width="1.4"/></pattern>',
		}
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs>%s</defs><rect width="%d" height="%d" fill="#fbfaf7"/>', s.W, s.H, s.W, s.H, table.concat(defs), s.W, s.H)
		fs.writeFile(path, head .. table.concat(s.out, "\n") .. "</svg>")
		print(path, s.W .. "x" .. s.H)
	end
	return s
end

-- A plan panel: X(a) = ox + a * sc, Y(b) = oy + b * sc (world z, north up).
local function panel(sh, left, top, x0, z0, sc)
	local p = { sc = sc }
	local ox, oy = left - x0 * sc, top - z0 * sc
	local function X(a) return ox + a * sc end
	local function Y(b) return oy + b * sc end
	p.X, p.Y = X, Y
	function p.rect(a0, b0, a1, b1, fill, extra)
		local xa, xb = X(math.min(a0, a1)), X(math.max(a0, a1))
		local ya, yb = Y(math.min(b0, b1)), Y(math.max(b0, b1))
		sh.add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', xa, ya, xb - xa, yb - ya, fill, extra or ""))
	end
	function p.box(r, fill, extra) p.rect(r.x0, r.z0, r.x1, r.z1, fill, extra) end
	function p.line(pts, stroke, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, w, extra or ""))
	end
	function p.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", X(q[1]), Y(q[2]))) end
		sh.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function p.dot(a, b, rpx, fill, extra)
		sh.add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', X(a), Y(b), rpx, fill, extra or ""))
	end
	function p.text(a, b, str, size, extra)
		local anchor = (extra and string.find(extra, "text-anchor", 1, true)) and "" or 'text-anchor="middle" '
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %sdominant-baseline="central" %s>%s</text>', X(a), Y(b), tostring(size or 10), anchor, extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.vtext(a, b, str, size, extra)
		sh.add(string.format('<text x="%.1f" y="%.1f" font-size="%s" text-anchor="middle" dominant-baseline="central" transform="rotate(-90 %.1f %.1f)" %s>%s</text>', X(a), Y(b), tostring(size or 10), X(a), Y(b), extra or 'fill="#1d1d1d"', esc(str)))
	end
	function p.tag(a, b, n, col, rpx)
		p.dot(a, b, rpx or 9, col, 'stroke="#ffffff" stroke-width="1.8"')
		p.text(a, b, n, (rpx or 9) * 1.15, 'fill="#ffffff" font-weight="800"')
	end
	function p.vehicle(v, pose, fill, stroke, sw)
		for _, poly in sim.bodies(v, pose) do
			p.poly(poly, fill, string.format('stroke="%s" stroke-width="%.1f"', stroke, sw or 1))
		end
	end
	function p.swept(v, poses, col, stride)
		for _, poly in sim.footprints(v, poses, stride) do
			p.poly(poly, "none", string.format('stroke="%s" stroke-width="0.8" opacity="0.5"', col))
		end
	end
	return p
end

local function north(sh, x, y)
	sh.add(string.format('<g transform="translate(%.0f,%.0f)"><circle r="17" cy="-2" fill="#ffffff" opacity="0.85"/><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="16" font-size="11" font-weight="700" text-anchor="middle">N</text></g>', x, y))
end
local function scaleBar(sh, x, y, px, label)
	sh.add(string.format('<g transform="translate(%.0f,%.0f)"><rect width="%.1f" height="6" fill="#fff" stroke="#222"/><rect width="%.1f" height="6" fill="#222"/><text x="%.1f" y="-4" font-size="11" text-anchor="end">%s</text></g>', x, y, px, px / 2, px, label))
end

-- The ground a fillet turns into road: the corner square outside the circle (as a polygon)
local function filletPoly(f)
	local cx, cz = f.cx + f.sx * f.r, f.cz + f.sz * f.r
	local pts = { { f.cx, f.cz } }
	for i = 0, 18 do
		local t = math.rad(i * 5)
		table.insert(pts, { cx - f.sx * f.r * math.sin(t), cz - f.sz * f.r * math.cos(t) })
	end
	return pts
end
local function curve(f)
	local cx, cz = f.cx + f.sx * f.r, f.cz + f.sz * f.r
	local pts = {}
	for i = 0, 18 do
		local t = math.rad(i * 5)
		table.insert(pts, { cx - f.sx * f.r * math.sin(t), cz - f.sz * f.r * math.cos(t) })
	end
	return pts
end
-- where a fillet's curve crosses a line z = zl (the sidewalk's edge), as x
local function curveX(f, zl)
	local cx, cz = f.cx + f.sx * f.r, f.cz + f.sz * f.r
	local dz = zl - cz
	if math.abs(dz) > f.r then return nil end
	return cx - f.sx * math.sqrt(f.r * f.r - dz * dz)
end

-- Run the checks (or, with a file path as the argument, reuse the results saved there) ----------
local serde = require("@lune/serde")
local cacheFile = require("@lune/process").args[1]
local t0 = os.clock()
local APPROVED = J.PROPOSED -- as approved 2026-12-16 (A 15, B 15, C 20, G 12)
local PROP = J.withRadii({ A = 12, B = 13 }) -- for the pup: A and B smaller, C and G as approved
local results = {}
local paths = {}
local CLOSE = { A_right = true, B_right = true, C_right = true, D_left = true, D_right_out = true }
if cacheFile and fs.isFile(cacheFile) then
	local saved = serde.decode("json", fs.readFile(cacheFile))
	for _, row in saved.results do
		for _, mv in J.MOVES do if mv.key == row.key then row.mv = mv end end
		table.insert(results, row)
	end
	paths = saved.paths
else
	for _, mv in J.MOVES do
		local row = { mv = mv, key = mv.key }
		for _, k in { "pup", "box", "van" } do
			for _, d in { { "t_", J.TODAY }, { "p_", PROP } } do
				local r = J.move(V[k], mv, d[2])
				row[d[1] .. k] = { c = r.c, ok = r.ok, what = r.what }
				if d[1] == "p_" and k == "pup" and CLOSE[mv.key] then paths[mv.key] = { ok = r.ok, poses = r.poses } end
			end
		end
		table.insert(results, row)
		print(string.format("%-14s %.0fs", mv.key, os.clock() - t0))
	end
	if cacheFile then
		local plain = {}
		for _, row in results do
			local copy = table.clone(row)
			copy.mv = nil
			table.insert(plain, copy)
		end
		fs.writeFile(cacheFile, serde.encode("json", { results = plain, paths = paths }))
	end
end

------------------------------------------------------------------------------------------------
local sh = sheet(1620, 1450)
sh.text(20, 36, "Commerce Park's junctions for the 28-ft pup: corners A, B, C and G (rechecked 2026-12-17)", 22, 'font-weight="700"')
sh.text(20, 60, "Class A is now a day cab with a 28-ft pup trailer (40.5 long). Approved 2026-12-16 for the 33-ft trailer: A 15, B 15, C 20, G 12. For the pup, A 12 and B 13 are proposed (the approved", 12.5, 'fill="#444"')
sh.text(20, 79, "curves dashed); C and G stay. Checked with the truck turning simulator on the streets as built in Grind Line Test (read 2026-12-16). Not built: nothing is changed yet. North is up.", 12.5, 'fill="#444"')

local FIL = {}
for _, f in PROP.fillets do FIL[f.name] = f end
local fA, fB, fC, fG = PROP.fillets[1], PROP.fillets[2], PROP.fillets[3], PROP.fillets[4]

-- The stop lines near the corners: x range, the line's z, which way the queue runs (+1 south), and
-- how far it moves back with the changes
local STOPS = {
	{ x0 = -400, x1 = -388, z = -747.6, dir = 1, back = 4 }, -- the Service Road northbound, at Commerce Way
	{ x0 = -412, x1 = -400, z = -457.4, dir = -1, back = 0 }, -- the Service Road southbound, at Gateway Drive
	{ x0 = -412, x1 = -400, z = -792.4, dir = -1, back = 0 }, -- the north arm southbound, at Commerce Way
	{ x0 = -594, x1 = -583, z = -452.4, dir = -1, back = 0 }, -- the Loop southbound, at its bend
	{ x0 = -583, x1 = -572, z = -752.6, dir = 1, back = 0 }, -- the Loop northbound, at Commerce Way
	{ x0 = -594, x1 = -583, z = -787.4, dir = -1, back = 0 }, -- the Loop southbound, north of Commerce Way
}

-- The streets and plots, drawn into any panel
local function base(p, X0, Z0, X1, Z1, proposed)
	p.rect(X0, Z0, X1, Z1, C.grass)
	-- the academy (site 36), approved, not built
	p.rect(-698, -876, -594, -460, C.acad)
	p.rect(-598, -876, -594, -460, C.walk)
	p.rect(-647, -790, -598, -668, "#CFCAC0")
	p.rect(-695, -780, -598, -734, "#CFCAC0")
	-- plots
	for _, r in { { -572, -412, -884, -791 }, { -572, -412, -749, -656 }, { -572, -412, -650, -556 }, { -572, -412, -550, -456 },
		{ -388, -220, -749, -656 }, { -388, -220, -650, -556 }, { -388, -220, -550, -456 }, { -388, -205, -880, -791 } } do
		p.rect(r[1], r[3], r[2], r[4], C.plot)
	end
	for _, a in J.APRONS do p.box(a, C.apron) end
	p.rect(-572, -749, -556, -656, C.lot)
	p.rect(-572, -550, -556, -456, C.lot)
	-- roads
	p.rect(-594, -1029, -572, -786, C.asphalt)
	p.rect(-594, -754, -572, -451, C.asphalt)
	p.rect(-594, -786, 594, -754, C.asphalt)
	p.rect(-594, -451, 594, -419, C.asphalt)
	p.rect(-412, -856, -388, -786, C.asphalt)
	p.rect(-412, -754, -388, -451, C.asphalt)
	p.dot(-400, -856, 22 * p.sc, C.asphalt)
	p.dot(-400, -856, 6 * p.sc, C.grass)
	-- gate 2
	p.rect(-598, -784, -594, -756, C.asphalt)
	-- sidewalks
	p.rect(-572, -754, -412, -749, C.walk)
	p.rect(-388, -754, -220, -749, C.walk)
	p.rect(-572, -791, -412, -786, C.walk)
	p.rect(-388, -791, -30, -786, C.walk)
	p.rect(-572, -456, -412, -451, C.walk)
	p.rect(-388, -456, -220, -451, C.walk)
	p.rect(-572, -419, -412, -414, C.walk)
	p.rect(-388, -419, -30, -414, C.walk)
	-- centre lines
	p.line({ { -594, -770.5 }, { 594, -770.5 } }, C.line, 1)
	p.line({ { -594, -435.5 }, { 594, -435.5 } }, C.line, 1)
	p.line({ { -583, -1029 }, { -583, -786 } }, C.line, 1, 'stroke-dasharray="6 5"')
	p.line({ { -583, -754 }, { -583, -451 } }, C.line, 1, 'stroke-dasharray="6 5"')
	p.line({ { -400, -754 }, { -400, -451 } }, C.line, 1, 'stroke-dasharray="6 5"')
	p.line({ { -400, -834 }, { -400, -786 } }, C.line, 1, 'stroke-dasharray="6 5"')
	-- stop lines (as CommercePark.luau paints them). With the changes, the Service Road's northbound one
	-- at Commerce Way moves back 4 (stopline-check.luau); the others stay.
	for _, s in STOPS do
		local back = if proposed then s.back else 0
		p.rect(s.x0, s.z + s.dir * back - 0.4, s.x1, s.z + s.dir * back + 0.4, if back > 0 then C.removed else C.white)
		if back > 0 then p.rect(s.x0, s.z - 0.4, s.x1, s.z + 0.4, "none", 'stroke="#ffffff" stroke-width="0.8" stroke-dasharray="2 2"') end
	end
	-- zebra crossings over the Service Road
	for _, zc in { { -754, -749 }, { -456, -451 } } do
		for x = -407, -393, 2.5 do p.rect(x, zc[1], x + 1.2, zc[2], C.white, 'opacity="0.9"') end
	end
	if proposed then
		for _, f in PROP.fillets do
			p.poly(filletPoly(f), "url(#removed)")
			p.poly(filletPoly(f), C.new, 'opacity="0.55"')
			p.line(curve(f), C.removed, 2.2)
		end
		-- the approved curve where the pup needs less (A and B), dashed
		for i, f in APPROVED.fillets do
			local g = PROP.fillets[i]
			if g and g.r ~= f.r then p.line(curve(f), "#333", 1.3, 'stroke-dasharray="3 2"') end
		end
		-- the crossings at A and B reach the new kerb
		for _, pair in { { fA, -754, -749 }, { fB, -456, -451 } } do
			local f = pair[1]
			local xa = curveX(f, (pair[2] + pair[3]) / 2) or -412
			for x = xa + 0.5, -409.5, 2.5 do p.rect(x, pair[2], x + 1.2, pair[3], C.white, 'opacity="0.9"') end
		end
	end
	-- lamps and signs
	for _, it in J.ITEMS do
		if string.find(it.name, "lamp") then
			p.dot(it.x, it.z, math.max(2.5, 1.2 * p.sc), C.lamp, 'stroke="#333" stroke-width="0.8"')
		elseif string.find(it.name, "column") then
			p.dot(it.x, it.z, math.max(1.5, 1 * p.sc), "#555")
		else
			p.dot(it.x, it.z, math.max(2.5, 1.2 * p.sc), C.sign, 'stroke="#fff" stroke-width="0.8"')
		end
	end
	-- WB Produce's accessible stall: today at the corner (dashed); approved: one space north, with a
	-- curb ramp to the walkway and its back line 1.5 in. What's left of the old stall becomes a grass
	-- island, its kerb 1 back from the new road edge.
	if proposed then
		local function arc(rr, z0, z1)
			local pts = {}
			for i = 0, 24 do
				local z = z0 + (z1 - z0) * i / 24
				table.insert(pts, { -552 - math.sqrt(math.max(0, rr * rr - (z + 471) ^ 2)), z })
			end
			return pts
		end
		local island = arc(19, -465, -456)
		table.insert(island, { -557, -456 })
		table.insert(island, { -557, -465 })
		p.poly(island, C.grass, 'stroke="#C9CCD1" stroke-width="1.2"')
		p.rect(-571, -465, -557, -456, "none", 'stroke="#2E5FA8" stroke-width="1" stroke-dasharray="3 2"')
		p.rect(-571, -474, -569.5, -465, "#FFFFFF", 'opacity="0.6"')
		p.rect(-569.5, -474, -557, -465, "url(#acc)", 'stroke="#2E5FA8" stroke-width="1.2"')
		p.rect(-556, -471, -554, -468, "#EEF1F4", 'stroke="#2E5FA8" stroke-width="1"')
		p.dot(-555.7, -469.5, math.max(1.5, 0.6 * p.sc), C.accessible)
	else
		p.rect(-571, -465, -557, -456, "url(#acc)", 'stroke="#2E5FA8" stroke-width="1.2"')
	end
end

-- Panel 1: the overview ---------------------------------------------------------------------------
local OX0, OZ0, OX1, OZ1 = -720, -905, -190, -395
local OS = 1.5
local T1 = 110
sh.text(20, 102, "Where the changes are, and the round a Class A trainee drives", 15, 'font-weight="700"')
sh.add(string.format('<clipPath id="clipO"><rect x="20" y="%d" width="%.0f" height="%.0f"/></clipPath><g clip-path="url(#clipO)">', T1, (OX1 - OX0) * OS, (OZ1 - OZ0) * OS))
local po = panel(sh, 20, T1, OX0, OZ0, OS)
base(po, OX0, OZ0, OX1, OZ1, true)
po.text(-646, -700, "the academy", 11, 'font-weight="700" fill="#333"')
po.text(-646, -686, "(site 36)", 10, 'fill="#333"')
po.text(-492, -838, "Sawyer (9)", 10, 'fill="#333"')
po.text(-492, -702, "The Copper Spoon", 10, 'fill="#333"')
po.text(-492, -603, "Keystone Foods", 10, 'fill="#333"')
po.text(-500, -505, "WB Produce", 10, 'fill="#333"')
po.text(-304, -702, "site 8 (not built)", 10, 'fill="#333"')
po.text(-304, -603, "Brightwater Linen", 10, 'fill="#333"')
po.text(-304, -505, "Star Laundry", 10, 'fill="#333"')
po.text(-296, -850, "site 10 (not built)", 10, 'fill="#333"')
po.text(-260, -770.5, "Commerce Way", 10, 'fill="#fff" font-weight="700"')
po.text(-260, -435.5, "Gateway Drive", 10, 'fill="#fff" font-weight="700"')
po.vtext(-583, -620, "Westbridge Loop", 10, 'fill="#fff" font-weight="700"')
po.vtext(-400, -610, "Service Road", 10, 'fill="#fff" font-weight="700"')
-- the round with the changes (right turns) and the round that works today (left turns)
po.line({ { -640, -764 }, { -560, -764 }, { -430, -764 }, { -406, -740 }, { -406, -470 }, { -425, -441 }, { -555, -441 }, { -577.5, -460 }, { -577.5, -745 }, { -590, -762 }, { -630, -762 } },
	C.rig, 2.6, 'marker-end="url(#ah-rig)" opacity="0.9"')
po.line({ { -630, -776 }, { -605, -776 }, { -588.5, -757 }, { -588.5, -460 }, { -570, -429 }, { -420, -429 }, { -394, -455 }, { -394, -748 }, { -415, -776 }, { -560, -776 } },
	C.today, 2.6, 'marker-end="url(#ah-today)" opacity="0.9" stroke-dasharray="7 4"')
po.tag(-412 - 9, -754 + 9, "A", C.removed, 10)
po.tag(-412 - 9, -451 - 9, "B", C.removed, 10)
po.tag(-572 + 11, -451 - 11, "C", C.removed, 10)
po.tag(-594 - 8, -756 + 8, "G", C.removed, 9)
for _, t in { { -388 + 9, -451 - 9, "1" }, { -388 + 9, -754 + 9, "2" }, { -388 + 9, -786 - 9, "3" }, { -412 - 9, -786 - 9, "4" } } do
	po.tag(t[1], t[2], t[3], C.grey, 8)
end
sh.add("</g>")
north(sh, 20 + (OX1 - OX0) * OS - 26, T1 + 30)
scaleBar(sh, 40, T1 + (OZ1 - OZ0) * OS - 18, 100 * OS, "100 studs")
local ly = T1 + (OZ1 - OZ0) * OS + 22
sh.add(string.format('<line x1="24" y1="%d" x2="60" y2="%d" stroke="%s" stroke-width="3"/>', ly - 4, ly - 4, C.rig))
sh.text(68, ly, "The road round for Class A with the changes: right turns at A, B and C, left into gate 2 (G).", 12)
sh.add(string.format('<line x1="24" y1="%d" x2="60" y2="%d" stroke="%s" stroke-width="3" stroke-dasharray="7 4"/>', ly + 16, ly + 16, C.today))
sh.text(68, ly + 20, "The same round the other way works on today's streets: every left turn already fits. Only gate 2's corner (inside", 12)
sh.text(68, ly + 36, "the academy, not built) is needed for it.", 12)
sh.add(string.format('<rect x="24" y="%d" width="14" height="12" fill="url(#removed)" stroke="#E8743B"/>', ly + 46))
sh.text(44, ly + 56, "Kerb and sidewalk corner that becomes road; dashed: the approved curve at A and B.   Grey 1–4: corners not needed now.", 12)

-- Panels 2-5: the corners close up -----------------------------------------------------------------
local CS = 3.4
local CW = 90
local closeups = {
	{ "A", "A. Copper Spoon's corner (12; approved 15, dashed)", -455, -800, "A_right", "Commerce Way east, right onto the Service Road" },
	{ "B", "B. WB Produce's corner (13; approved 15, dashed)", -455, -500, "B_right", "The Service Road south, right onto Gateway Drive" },
	{ "C", "C. The Loop's bend (20, as approved)", -625, -505, "C_right", "Gateway Drive west, right onto the Loop" },
	{ "G", "G. Gate 2's corner (12, as approved; in the academy)", -655, -810, "D_left", "Left in from the northbound Loop; right out, southbound" },
}
local LX, LY = 20 + (OX1 - OX0) * OS + 30, 110
for i, cu in closeups do
	local col, rowi = (i - 1) % 2, math.floor((i - 1) / 2)
	local left = LX + col * (CW * CS + 26)
	local top = LY + 14 + rowi * (CW * CS + 72)
	sh.text(left, top - 22, cu[2], 12, 'font-weight="700"')
	sh.text(left, top - 7, cu[6], 10.5, 'fill="#444"')
	sh.add(string.format('<clipPath id="clip%s"><rect x="%.0f" y="%.0f" width="%.0f" height="%.0f"/></clipPath><g clip-path="url(#clip%s)">', cu[1], left, top, CW * CS, CW * CS, cu[1]))
	local p = panel(sh, left, top, cu[3], cu[4], CS)
	base(p, cu[3], cu[4], cu[3] + CW, cu[4] + CW, true)
	local keys = { cu[5] }
	if cu[1] == "G" then keys = { "D_left", "D_right_out" } end
	for ki, key in keys do
		local r = paths[key]
		if r and r.poses then
			local colr = if ki == 1 then C.rig else "#B03A48"
			p.swept(V.pup, r.poses, colr, 3)
			p.vehicle(V.pup, r.poses[#r.poses], "#F4F4F2", colr, 1.4)
		end
	end
	sh.add("</g>")
	sh.add(string.format('<rect x="%.0f" y="%.0f" width="%.0f" height="%.0f" fill="none" stroke="#999"/>', left, top, CW * CS, CW * CS))
	local res = paths[cu[5]]
	local note = if res and res.ok then "it fits" else "check failed"
	sh.text(left, top + CW * CS + 16, string.format("Blue: the checked path with the change (%s).", note), 10.5, 'fill="#333"')
	if cu[1] == "G" then sh.text(left, top + CW * CS + 31, "Red: out of gate 2, right onto the Loop south.", 10.5, 'fill="#333"') end
	if cu[1] == "C" then sh.text(left, top + CW * CS + 31, "Blue: the accessible stall, one space north; green: the island.", 10.5, 'fill="#333"') end
	if cu[1] == "A" or cu[1] == "B" then sh.text(left, top + CW * CS + 31, "The crossing stays in line, out to the new kerb.", 10.5, 'fill="#333"') end
end

-- The table ------------------------------------------------------------------------------------------
local TY = math.max(ly + 84, LY + 14 + 2 * (CW * CS + 72) + 10)
sh.text(20, TY, "Every turn checked for the pup: today, and with A 12, B 13, C 20, G 12", 15, 'font-weight="700"')
sh.text(20, TY + 18, "Fits: the truck starts its turn in its own lane, may use the whole street it turns into, never runs over a kerb, and keeps 1.5 from lamps and signs.", 11.5, 'fill="#444"')
local cols = { 20, 560, 640, 720, 800, 890, 970, 1050 }
local hy = TY + 42
sh.text(cols[1], hy, "Turn", 12, 'font-weight="700"')
sh.text(cols[2], hy - 14, "Today", 12, 'font-weight="700"')
sh.text(cols[6], hy - 14, "With the changes", 12, 'font-weight="700"')
for i, h in { "pup", "box truck", "van", "", "pup", "box truck", "van" } do
	if h ~= "" then sh.text(cols[i + 1], hy, h, 11.5, 'font-weight="600"') end
end
local function cell(r)
	if r.ok then return "fits", "#1F7A3A" end
	if r.c > 0.9 then return "kerb", "#C0392B" end
	return "no", "#C0392B"
end
local order = { "A_right", "B_right", "C_right", "D_left", "D_right_out", "C_left", "B_left", "A_left_out", "A_left_cross", "B_left_out", "A_left_in", "A_left_out2", "B_right_in", "A_right_east", "A_right_in", "A_right_out" }
local byKey = {}
for _, row in results do byKey[row.mv.key] = row end
local cornerTag = { A_right = "A", B_right = "B", C_right = "C", D_left = "G", D_right_out = "G", B_right_in = "1", A_right_east = "2", A_right_in = "3", A_right_out = "4" }
local y = hy + 20
for ri, key in order do
	local row = byKey[key]
	if row then
		if ri % 2 == 0 then sh.add(string.format('<rect x="16" y="%.0f" width="1110" height="18" fill="#f0eee8"/>', y - 13)) end
		local tag = cornerTag[key]
		sh.text(cols[1], y, (if tag then "[" .. tag .. "] " else "") .. string.upper(string.sub(row.mv.name, 1, 1)) .. string.sub(row.mv.name, 2), 11.5)
		for i, k in { "pup", "box", "van" } do
			local s1, c1 = cell(row["t_" .. k])
			local s2, c2 = cell(row["p_" .. k])
			sh.text(cols[i + 1], y, s1, 11.5, string.format('fill="%s"', c1))
			sh.text(cols[i + 5], y, s2, 11.5, string.format('fill="%s"', c2))
		end
		y += 18
	end
end
sh.text(20, y + 8, "kerb: the trailer's wheels run onto the kerb by up to half a stud. Rows 1–4 (grey) stay as they are; they are listed so you can see every turn.", 11, 'fill="#444"')

-- Notes ----------------------------------------------------------------------------------------------
local nx, ny = 1150, TY + 4
local notes = {
	{ "For the 28-ft pup (2026-12-17; not built)", true },
	{ "A  Copper Spoon's corner: 12 proposed (approved 15; the pup", false },
	{ "   needs 10). The sidewalk follows the curve; the crossing stays", false },
	{ "   in line, about 5 longer (7 at 15).", false },
	{ "B  WB Produce's corner: 13 proposed (approved 15; the pup needs", false },
	{ "   11). The same crossing change; sign, lamp and stop line stay.", false },
	{ "C  The Loop's bend: 20, as approved (the pup needs 17). The", false },
	{ "   accessible stall still moves one space north, with a curb ramp", false },
	{ "   to the walkway and its back line 1.5 in; the rest of the old", false },
	{ "   stall becomes a grass island. One regular space fewer.", false },
	{ "G  Gate 2's south corner: 12, as approved (the pup needs 6).", false },
	{ "No corner can be dropped: today the pup runs onto all four kerbs.", false },
	{ "", false },
	{ "Stop lines (checked with complete turns)", true },
	{ "Orange: the Service Road's northbound line at Commerce Way moves", false },
	{ "back 4 (the pup needs 3.8), clear of trucks turning left in from", false },
	{ "the boulevard. The others stay: a pup (9.5 wide) needs the other", false },
	{ "lane for about 40-50 past them, too far to paint. Trucks turn in", false },
	{ "only when the street's mouth is clear, as box trucks do today.", false },
	{ "", false },
	{ "Not needed now (grey): the least for the pup", true },
	{ "1  Star Laundry's corner, 13: only if rigs should also turn right", false },
	{ "   from Gateway Drive into the Service Road.", false },
	{ "2, 3  Sites 8 and 10 (not built): 10 and 13; keep 20 at site 10.", false },
	{ "4  Sawyer's corner, 12: a rig leaving the north arm turns left", false },
	{ "   (east) instead, which fits today.", false },
}
for i, n in notes do
	sh.text(nx, ny + (i - 1) * 17, n[1], if n[2] then 12.5 else 11.5, if n[2] then 'font-weight="700"' else 'fill="#333"')
end

sh.write("docs/world/westbridge/17-tractor-trailer-junctions.svg")
