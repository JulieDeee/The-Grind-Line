--!nocheck
-- (PROPOSED, 2026-12-28) Bridge Square (site 15): the plan, its checks and its picture. Planning only;
-- nothing in the game reads this.
--   lune run tools/westbridge-plan/bridge-square
-- Writes docs/world/westbridge/45-bridge-square.svg. Coordinates are studs, north is -Z (drawn up).
--
-- The square is the greybox's site: x 32 to 190 (from the boulevard's east sidewalk), z -1022 (Market
-- Street's south sidewalk) to -910 (Restaurant row, site 17, beyond). Nothing round it is built yet, so it
-- has to look finished beside plain lawn, and Restaurant row's terraces, the shops and the towers must be
-- able to come later without lifting it. Gameplay's needs: docs/gameplay/PARK_SHOP_SQUARE_JOBS.md section 5.
local fs = require("@lune/fs")

local function len(a, b) return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) end

----------------------------------------------------------------------------------------------------
-- The design
----------------------------------------------------------------------------------------------------
-- (its pavers run on to the backs of the boulevard's and Market Street's sidewalks, x 30 and z -1024, so no strip
-- of grass is left between)
local SQ = { x0 = 30, x1 = 190, z0 = -1024, z1 = -910 } -- warm pavers (the Enterprise Center's: 216,205,180)
SQ.KERB = 1.5 -- a sandstone band round the edge
-- the streets beside it (the greybox's): Market Street's asphalt and sidewalks, the boulevard's
local MARKET = { asphalt = { -1051, -1029 }, south = { -1029, -1024 }, north = { -1056, -1051 } }
local BLVD = { asphalt = 24, walk = 30 } -- the east half: asphalt to x 24, sidewalk to 30
local REST = { x0 = 40, x1 = 190, z0 = -905, z1 = -862 } -- Restaurant row (site 17), not built

-- The fountain in the middle: a round sandstone basin, Maplewood Park's generated two-tier fountain at
-- its centre (1.6 times), water; a clear ring of 6 round it (Gameplay), its outer edge a darker band
SQ.FOUNTAIN = { x = 111, z = -966, r = 11, ring = 6 }
-- The open piece for markets and events, washed in parts (Gameplay: about 60 x 40, level, free of tables,
-- planters and the townspeople's paths)
SQ.EVENT = { x0 = 138, x1 = 178, z0 = -998, z1 = -938 }
-- Where people walk (kept clear of the event piece): along Market Street, along the south, in from the
-- boulevard to the fountain, round the fountain, and between the fountain and the event piece
SQ.PATHS = {
	{ "Market Street promenade", 32, -1022, 190, -1006 },
	{ "the south walk (Restaurant row's terraces later)", 32, -930, 190, -910 },
	{ "in from the boulevard", 32, -978, 94, -954 },
	{ "between the fountain and the event piece", 128, -1006, 138, -930 },
}
-- The sitting area, in one place (Gameplay): eight tables with four chairs each and four benches, square to
-- the square's edges, every one 4 or more clear on at least two sides
SQ.TABLES = {}
for _, z in { -998, -986 } do
	for _, x in { 57, 67, 77, 87 } do table.insert(SQ.TABLES, { x, z }) end
end
SQ.TABLE_SET = 4.4 -- a table and its four chairs, across
SQ.SIT_BENCHES = { { 57, -1004.6 }, { 67, -1004.6 }, { 77, -1004.6 }, { 87, -1004.6 } } -- facing south
-- Raised planters: flat painted sides (cream), a sandstone coping, Maplewood's dense planting; each
-- reached from two sides or more (Gameplay: their sides could be painted later)
SQ.PLANTERS = {
	{ "the boulevard's entrance, north", 36, -984, 48, -979 }, { "the boulevard's entrance, south", 36, -953, 48, -948 },
	{ "the south garden, west", 54, -949, 70, -944 }, { "the south garden, east", 76, -949, 92, -944 },
	{ "the north-east corner", 180, -1004, 188, -1000 }, { "the south-east corner", 180, -944, 188, -940 },
}
-- Benches beyond the sitting area: round the fountain (outside its ring, facing in), by the south garden,
-- and four movable ones on the south walk until the terraces come
local function round(r, deg) return { 111 + r * math.cos(math.rad(deg)), -966 + r * math.sin(math.rad(deg)) } end
SQ.BENCHES = {
	-- (round the fountain: two north of it and two south, at 19 from its middle, facing it)
	{ 62, -951, 62, -966 }, { 84, -951, 84, -966 },
	{ 53, -926, 53, -940 }, { 89, -926, 89, -940 }, { 133, -926, 133, -940 }, { 169, -926, 169, -940 },
}
for _, a in { 70, 110, 250, 290 } do
	local q = round(19, a)
	table.insert(SQ.BENCHES, 1, { q[1], q[2], 111, -966 })
end
-- Trees in tree grates (4 x 4, flush): maples, a quarter smaller near the walks (Julie, 2026-12-26)
SQ.TREES = {}
for _, x in { 44, 62, 80, 98, 124, 142, 160, 178 } do
	table.insert(SQ.TREES, { "Maple", x, -1013 }) -- along Market Street
	table.insert(SQ.TREES, { "Maple", x, -934 }) -- along the south walk
end
for _, t in { { 62, -992 }, { 82, -992 }, { 184, -985 }, { 184, -951 } } do table.insert(SQ.TREES, { "Maple", t[1], t[2] }) end
SQ.TRI = { Maple = 8558 }
-- Lamps: Westbridge's cast-iron street lamp, full size (13); one light each, range 18, no shadows (at most 16)
SQ.LAMPS = {
	{ 53, -1013 }, { 89, -1013 }, { 133, -1013 }, { 169, -1013 }, -- between the Market Street trees
	{ 53, -934 }, { 89, -934 }, { 133, -934 }, { 169, -934 }, -- between the south trees
	round(18.5, 45), round(18.5, 135), round(18.5, 225), round(18.5, 315), -- round the fountain, outside its ring
}
SQ.BINS = { { 52, -1004.6 }, { 92, -1004.6 }, { 111 + 15.2, -966 - 11 }, { 111 - 15.2, -966 + 11 }, { 72, -926 }, { 151, -926 } }
-- Bollards where the square meets Market Street's sidewalk at the crossings: no cars (Gameplay)
SQ.BOLLARDS_AT = { 36, 111 }
-- Crossings over Market Street, for T&L to agree: 6 wide, a kerb ramp each side
SQ.CROSSINGS = {
	{ "at the boulevard (Market Street's east arm)", 33, 39 },
	{ "on the square's axis", 108, 114 },
}

----------------------------------------------------------------------------------------------------
-- Checks
----------------------------------------------------------------------------------------------------
local fails = 0
local function check(ok, what) if not ok then fails += 1 print("  FAIL: " .. what) end end
local function f1(x) return string.format("%.1f", x) end
local function inRect(p, r, pad)
	pad = pad or 0
	return p[1] > r.x0 - pad and p[1] < r.x1 + pad and p[2] > r.z0 - pad and p[2] < r.z1 + pad
end
local function R(t) return { x0 = t[2], z0 = t[3], x1 = t[4], z1 = t[5] } end

print("Bridge Square (proposed)")
print(string.format("1. The square: %d x %d (x %d..%d, z %d..%d), warm pavers with a sandstone band", SQ.x1 - SQ.x0, SQ.z1 - SQ.z0, SQ.x0, SQ.x1, SQ.z0, SQ.z1))
local F = SQ.FOUNTAIN
local E = SQ.EVENT
print(string.format("2. The fountain at %d,%d: basin %d across, a clear ring %d wide (Gameplay: 6 or more)", F.x, F.z, F.r * 2, F.ring))
print(string.format("3. The event piece: %d x %d (x %d..%d, z %d..%d), open and level (Gameplay: about 60 x 40)", E.x1 - E.x0, E.z1 - E.z0, E.x0, E.x1, E.z0, E.z1))
check((E.x1 - E.x0) * (E.z1 - E.z0) >= 2400, "the event piece is under 60 x 40")
-- nothing stands on the event piece, in the fountain's ring or on a path
local things = {}
for _, t in SQ.TREES do table.insert(things, { "a tree", t[2], t[3], 2 }) end
for _, l in SQ.LAMPS do table.insert(things, { "a lamp", l[1], l[2], 0.8 }) end
for _, b in SQ.BINS do table.insert(things, { "a bin", b[1], b[2], 0.8 }) end
for _, b in SQ.BENCHES do table.insert(things, { "a bench", b[1], b[2], 1.3 }) end
for _, b in SQ.SIT_BENCHES do table.insert(things, { "a bench", b[1], b[2], 1.3 }) end
for _, t in SQ.TABLES do table.insert(things, { "a table", t[1], t[2], SQ.TABLE_SET / 2 }) end
for _, p in SQ.PLANTERS do table.insert(things, { "the planter at " .. p[1], (p[2] + p[4]) / 2, (p[3] + p[5]) / 2, 0, R(p) }) end
for _, t in things do
	local p = { t[2], t[3] }
	if t[5] then
		local r = t[5]
		check(not (r.x1 > E.x0 and r.x0 < E.x1 and r.z1 > E.z0 and r.z0 < E.z1), t[1] .. " is on the event piece")
	else
		check(not inRect(p, E, t[4]), t[1] .. " at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is on the event piece")
	end
	check(len(p, { F.x, F.z }) - t[4] >= F.r + F.ring - 0.01, t[1] .. " at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is in the fountain's ring")
	check(inRect(p, { x0 = SQ.x0 + SQ.KERB, x1 = SQ.x1 - SQ.KERB, z0 = SQ.z0 + SQ.KERB, z1 = SQ.z1 - SQ.KERB }), t[1] .. " is off the square")
end
for _, path in SQ.PATHS do
	local r = R(path)
	check(not (r.x1 > E.x0 and r.x0 < E.x1 and r.z1 > E.z0 and r.z0 < E.z1), "the event piece lies on " .. path[1])
end
-- the paths themselves: nothing but trees in their grates, lamps and bins at their edges, and the south
-- walk's movable benches (the walk in from the boulevard is kept entirely clear)
local entry = R(SQ.PATHS[3])
for _, t in things do
	if not t[5] then check(not inRect({ t[2], t[3] }, entry, t[4]), t[1] .. " stands in the way in from the boulevard") end
end
-- the sitting area: 8 tables and 4 benches, each set 4 or more clear on at least two sides
print(string.format("4. The sitting area: %d tables (a table and four chairs, %s across) and %d benches, x 52..92, z -1006..-982", #SQ.TABLES, f1(SQ.TABLE_SET), #SQ.SIT_BENCHES))
check(#SQ.TABLES == 8 and #SQ.SIT_BENCHES == 4, "not eight tables and four benches")
local solids = {}
for _, t in things do if not t[5] then table.insert(solids, t) end end
for _, p in SQ.PLANTERS do table.insert(solids, { "a planter", 0, 0, 0, R(p) }) end
local function clearSide(cx, cz, half, dx, dz)
	-- the strip 4 deep beside the side facing (dx, dz)
	local strip
	if dx ~= 0 then
		local x0 = if dx > 0 then cx + half else cx - half - 4
		strip = { x0 = x0, x1 = x0 + 4, z0 = cz - half, z1 = cz + half }
	else
		local z0 = if dz > 0 then cz + half else cz - half - 4
		strip = { x0 = cx - half, x1 = cx + half, z0 = z0, z1 = z0 + 4 }
	end
	for _, s in solids do
		if not (s[2] == cx and s[3] == cz) then
			local r = s[5] or { x0 = s[2] - s[4], x1 = s[2] + s[4], z0 = s[3] - s[4], z1 = s[3] + s[4] }
			if r.x1 > strip.x0 and r.x0 < strip.x1 and r.z1 > strip.z0 and r.z0 < strip.z1 then return false end
		end
	end
	return true
end
for _, t in SQ.TABLES do
	local n = 0
	for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do if clearSide(t[1], t[2], SQ.TABLE_SET / 2, d[1], d[2]) then n += 1 end end
	check(n >= 2, "the table at " .. t[1] .. "," .. t[2] .. " has " .. n .. " clear sides")
end
-- planters reached from two sides or more
print(string.format("5. Planters: %d, raised with flat painted sides and a sandstone coping, each reached from 2 sides or more", #SQ.PLANTERS))
for _, p in SQ.PLANTERS do
	local r = R(p)
	local n = 0
	for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		local strip = if d[1] == 1 then { x0 = r.x1, x1 = r.x1 + 4, z0 = r.z0, z1 = r.z1 }
			elseif d[1] == -1 then { x0 = r.x0 - 4, x1 = r.x0, z0 = r.z0, z1 = r.z1 }
			elseif d[2] == 1 then { x0 = r.x0, x1 = r.x1, z0 = r.z1, z1 = r.z1 + 4 }
			else { x0 = r.x0, x1 = r.x1, z0 = r.z0 - 4, z1 = r.z0 }
		local ok = strip.x0 >= SQ.x0 and strip.x1 <= SQ.x1 and strip.z0 >= SQ.z0 and strip.z1 <= SQ.z1
		for _, s in solids do
			if s[5] ~= r then
				local q = s[5] or { x0 = s[2] - s[4], x1 = s[2] + s[4], z0 = s[3] - s[4], z1 = s[3] + s[4] }
				if q.x1 > strip.x0 and q.x0 < strip.x1 and q.z1 > strip.z0 and q.z0 < strip.z1 then ok = false end
			end
		end
		if ok then n += 1 end
	end
	check(n >= 2, "the planter at " .. p[1] .. " is reached from " .. n .. " sides")
end
local tris = #SQ.TREES * SQ.TRI.Maple
print(string.format("6. Trees: %d maples in grates, about %d triangles within 250 studs", #SQ.TREES, tris))
print(string.format("7. Lamps: %d (at most 16), none casting shadows; benches %d (and the sitting area's %d), bins %d", #SQ.LAMPS, #SQ.BENCHES, #SQ.SIT_BENCHES, #SQ.BINS))
check(#SQ.LAMPS <= 16, "more than 16 lights")
print("8. Crossings over Market Street (for T&L), 6 wide with a kerb ramp each side, bollards behind:")
for _, c in SQ.CROSSINGS do print(string.format("   %s: x %d..%d, from the square's sidewalk (z -1024) to the north sidewalk (z -1056)", c[1], c[2], c[3])) end
print(fails == 0 and "All checks pass." or (fails .. " checks FAIL"))

----------------------------------------------------------------------------------------------------
-- The picture
----------------------------------------------------------------------------------------------------
local C = {
	grass = "#8fb26a", asphalt = "#5f6064", walk = "#cfd2d6", pavers = "#d8cdb4", paversDark = "#b9a888", kerb = "#c6a47c",
	water = "#7fb3cc", stone = "#d9ccb0", tree = "#3f6b32", grate = "#4a4a48", lamp = "#f2c14e", bench = "#6b4a2e",
	bin = "#2f3a33", planter = "#efe6cf", soil = "#8a6a4a", flowers = "#e9c7d8", table = "#3c4a44", event = "#e6dcc4",
	text = "#1d1d1d", greybox = "#ffffff", paint = "#f4f4f2",
}
local X0, Z0, X1, Z1, S = -8, -1066, 212, -856, 4.4
local TOP = 66
local W, H = math.floor((X1 - X0) * S), math.floor((Z1 - Z0) * S)
local out = {}
local function emit(s) table.insert(out, s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function px(x) return (x - X0) * S end
local function pz(z) return (z - Z0) * S + TOP end
local function rect(x0, z0, x1, z1, fill, extra)
	emit(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', px(math.min(x0, x1)), pz(math.min(z0, z1)), math.abs(x1 - x0) * S, math.abs(z1 - z0) * S, fill, extra or ""))
end
local function circle(x, z, r, fill, extra)
	emit(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', px(x), pz(z), r * S, fill, extra or ""))
end
local function poly(pts, fill, extra)
	local t = {}
	for _, q in pts do table.insert(t, string.format("%.1f,%.1f", px(q[1]), pz(q[2]))) end
	emit(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
end
local function text(x, z, s, size, extra)
	extra = extra or ""
	local fill = if extra:find("fill=") then "" else string.format('fill="%s" ', C.text)
	local stroke = if extra:find("stroke=") then "" else 'stroke="#ffffff" stroke-width="3" paint-order="stroke" '
	emit(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" %s%s%s>%s</text>', px(x), pz(z), size or 12, fill, stroke, extra, esc(s)))
end

-- the ground and the streets
rect(X0, Z0, X1, Z1, C.grass)
rect(X0, MARKET.asphalt[1], X1, MARKET.asphalt[2], C.asphalt)
rect(X0, MARKET.south[1], X1, MARKET.south[2], C.walk)
rect(X0, MARKET.north[1], X1, MARKET.north[2], C.walk)
rect(X0, Z0, BLVD.asphalt, Z1, C.asphalt)
rect(BLVD.asphalt, MARKET.south[2], BLVD.walk, Z1, C.walk)
rect(BLVD.asphalt, Z0, BLVD.walk, MARKET.north[1], C.walk)
rect(X0, MARKET.asphalt[1], BLVD.asphalt, MARKET.asphalt[2], C.asphalt)
-- lane paint
for x = X0, X1, 12 do if x > BLVD.walk then rect(x, -1040.25, x + 6, -1039.75, "#e9c84a") end end
text(150, -1040, "MARKET STREET", 13, 'font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2"')
text(10, -930, "WESTBRIDGE BOULEVARD", 12, string.format('font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2" transform="rotate(-90 %.1f %.1f)"', px(10), pz(-930)))
-- the crossings (T&L to agree)
for _, c in SQ.CROSSINGS do
	for z = MARKET.asphalt[1] + 1, MARKET.asphalt[2] - 1, 2 do rect(c[2], z - 0.55, c[3], z + 0.55, C.paint) end
	rect(c[2], MARKET.south[1], c[3], MARKET.south[2], "#e9ebed")
	rect(c[2], MARKET.north[1], c[3], MARKET.north[2], "#e9ebed")
end
-- Restaurant row's site (not built) and the lawn round the square
rect(REST.x0, REST.z0, REST.x1, REST.z1, C.greybox, 'stroke="#7a1fa2" stroke-width="2" stroke-dasharray="6 4" fill-opacity="0.55"')
text((REST.x0 + REST.x1) / 2, (REST.z0 + REST.z1) / 2 - 3, "Restaurant row (site 17, not built): its front faces the square", 12)
text((REST.x0 + REST.x1) / 2, (REST.z0 + REST.z1) / 2 + 4, "its terraces go on the south walk later, between the trees", 11, 'font-style="italic"')
-- the square
rect(SQ.x0, SQ.z0, SQ.x1, SQ.z1, C.kerb)
rect(SQ.x0 + SQ.KERB, SQ.z0 + SQ.KERB, SQ.x1 - SQ.KERB, SQ.z1 - SQ.KERB, C.pavers)
-- the paving's pattern: a darker band each 16 across, so it reads as laid stone
for x = SQ.x0 + 16, SQ.x1 - 8, 16 do rect(x - 0.3, SQ.z0 + SQ.KERB, x + 0.3, SQ.z1 - SQ.KERB, C.paversDark, 'fill-opacity="0.5"') end
for z = SQ.z0 + 16, SQ.z1 - 8, 16 do rect(SQ.x0 + SQ.KERB, z - 0.3, SQ.x1 - SQ.KERB, z + 0.3, C.paversDark, 'fill-opacity="0.5"') end
-- the event piece
rect(E.x0, E.z0, E.x1, E.z1, C.event, 'stroke="#9a7a4a" stroke-width="1.5" stroke-dasharray="6 4"')
text((E.x0 + E.x1) / 2, (E.z0 + E.z1) / 2 - 4, "EVENT SPACE", 14, 'font-weight="700" letter-spacing="1"')
text((E.x0 + E.x1) / 2, (E.z0 + E.z1) / 2 + 3, string.format("%d x %d, open and level", E.x1 - E.x0, E.z1 - E.z0), 11)
text((E.x0 + E.x1) / 2, (E.z0 + E.z1) / 2 + 8, "markets, events, washed in parts", 11)
-- the fountain: the ring's band, the basin, the water, the fountain
circle(F.x, F.z, F.r + F.ring + 0.6, C.paversDark)
circle(F.x, F.z, F.r + F.ring, C.pavers)
for a = 0, 345, 15 do
	local x, z = F.x + (F.r + F.ring - 2.5) * math.cos(math.rad(a)), F.z + (F.r + F.ring - 2.5) * math.sin(math.rad(a))
	circle(x, z, 0.35, C.paversDark)
end
circle(F.x, F.z, F.r, C.stone, 'stroke="#a89a7a" stroke-width="2"')
circle(F.x, F.z, F.r - 1.2, C.water)
circle(F.x, F.z, 3.2, C.stone, 'stroke="#a89a7a" stroke-width="1.5"')
circle(F.x, F.z, 1.6, "#bcd9e6")
text(F.x, F.z + F.r + F.ring + 4.5, "the fountain, a clear ring of 6", 10)
-- the planters
for _, p in SQ.PLANTERS do
	rect(p[2], p[3], p[4], p[5], C.planter, 'stroke="#c6a47c" stroke-width="2.2"')
	rect(p[2] + 0.8, p[3] + 0.8, p[4] - 0.8, p[5] - 0.8, C.soil)
	for x = p[2] + 1.5, p[4] - 1.2, 1.5 do
		for z = p[3] + 1.5, p[5] - 1.2, 1.5 do circle(x, z, 0.55, if (x + z) % 3 < 1 then "#f4f0f4" elseif (x + z) % 3 < 2 then C.flowers else "#b9a6d6") end
	end
end
-- the sitting area: tables with four chairs
for _, t in SQ.TABLES do
	local h = 1.3
	rect(t[1] - h, t[2] - h, t[1] + h, t[2] + h, C.table, 'stroke="#222" stroke-width="0.8"')
	for _, d in { { 0, -2 }, { 0, 2 }, { -2, 0 }, { 2, 0 } } do
		rect(t[1] + d[1] - 0.7, t[2] + d[2] - 0.7, t[1] + d[1] + 0.7, t[2] + d[2] + 0.7, "#6f7c76")
	end
end
text(72, -980, "SITTING AREA", 12, 'font-weight="700"')
text(73, -940.5, "south garden", 10)
-- benches
local function bench(b, fx, fz)
	local dx, dz = fx - b[1], fz - b[2]
	local l = math.sqrt(dx * dx + dz * dz)
	local f = { dx / l, dz / l }
	local p = { -f[2], f[1] }
	local pts = {}
	for _, k in { { 0.6, 2.4 }, { 0.6, -2.4 }, { -0.6, -2.4 }, { -0.6, 2.4 } } do
		table.insert(pts, { b[1] + f[1] * k[1] + p[1] * k[2], b[2] + f[2] * k[1] + p[2] * k[2] })
	end
	poly(pts, C.bench)
end
for _, b in SQ.BENCHES do bench(b, b[3], b[4]) end
for _, b in SQ.SIT_BENCHES do bench(b, b[1], b[2] + 10) end
for _, b in SQ.BINS do circle(b[1], b[2], 0.8, C.bin) end
-- bollards at the crossings' landings
for _, c in SQ.CROSSINGS do
	for x = c[2] - 0.5, c[3] + 0.5, 2.3 do circle(x, SQ.z0 + 0.6, 0.45, "#333") end
end
-- trees in grates
for _, t in SQ.TREES do
	rect(t[2] - 2, t[3] - 2, t[2] + 2, t[3] + 2, C.grate)
	circle(t[2], t[3], 5.5, C.tree, 'fill-opacity="0.78" stroke="#24401d" stroke-width="1"')
	circle(t[2], t[3], 0.6, "#4a3424")
end
for _, l in SQ.LAMPS do circle(l[1], l[2], 1.1, C.lamp, 'stroke="#222" stroke-width="1.2"') end
-- the walks' labels
text(150, -1018.5, "Market Street promenade", 10, 'font-style="italic"')
text(150, -918, "the south walk", 10, 'font-style="italic"')
text(70, -966, "in from the boulevard", 11, 'font-style="italic"')
text(-1, -1045, "", 10)

-- title, legend, north arrow, scale
local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="%s"/>', W, H + TOP + 120, W, H + TOP + 120, W, H + TOP + 120, C.grass)
local title = string.format('<rect width="%d" height="%d" fill="#ffffff"/><text x="14" y="24" font-size="20" font-weight="700">%s</text><text x="14" y="42" font-size="12.5" fill="#444">%s</text><text x="14" y="57" font-size="12.5" fill="#444">%s</text>',
	W, TOP, "45. Bridge Square: proposed plan (World Development, 2026-12-28)",
	esc(string.format("%d x %d of warm pavers on Market Street: a fountain in a clear ring, an open event space, a sitting area under trees, raised planters,", SQ.x1 - SQ.x0, SQ.z1 - SQ.z0)),
	esc(string.format("%d maples in grates, %d lamps (lights without shadows). It stands finished on its own; Restaurant row's terraces come later on its south walk.", #SQ.TREES, #SQ.LAMPS)))
local ly = H + TOP + 18
local legend = { string.format('<rect x="0" y="%d" width="%d" height="120" fill="#ffffff"/>', H + TOP, W) }
local items = {
	{ "rect", C.pavers, "warm pavers (the Enterprise Center's)" }, { "rect", C.kerb, "sandstone band round the edge" }, { "rect", C.event, "event space, kept open" },
	{ "rect", C.planter, "raised planter, painted sides" }, { "rect", C.table, "table with four chairs" }, { "circle", C.tree, "maple in a tree grate" },
	{ "circle", C.lamp, "lamp, light without shadow" }, { "rect", C.bench, "bench" }, { "circle", C.bin, "litter bin; bollards at the crossings" },
	{ "rect", C.paint, "crossing over Market Street (T&L to agree)" }, { "rect", C.greybox, "a site not built yet" }, { "circle", C.water, "the fountain's basin" },
}
for i, it in items do
	local col, row = (i - 1) % 3, (i - 1) // 3
	local x, y = 20 + col * (W / 3), ly + row * 24
	if it[1] == "rect" then
		table.insert(legend, string.format('<rect x="%.0f" y="%.0f" width="22" height="14" fill="%s" stroke="#555" stroke-width="0.6"/>', x, y - 7, it[2]))
	else
		table.insert(legend, string.format('<circle cx="%.0f" cy="%.0f" r="8" fill="%s" stroke="#333" stroke-width="0.8"/>', x + 11, y, it[2]))
	end
	table.insert(legend, string.format('<text x="%.0f" y="%.0f" font-size="12.5" dominant-baseline="central">%s</text>', x + 32, y, esc(it[3])))
end
local bar = 50 * S
local tail = string.format('<g transform="translate(%d,%d)"><polygon points="0,-18 8,5 0,0 -8,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g><g transform="translate(%d,%d)"><rect width="%.0f" height="7" fill="#fff" stroke="#222"/><rect width="%.0f" height="7" fill="#222"/><text x="%.0f" y="-5" font-size="11" text-anchor="end">50 studs</text></g>',
	W - 30, TOP + 34, W - 30 - bar, H + TOP - 20, bar, bar / 2, bar)
local path = "docs/world/westbridge/45-bridge-square.svg"
fs.writeFile(path, head .. table.concat(out, "\n") .. title .. table.concat(legend, "") .. tail .. "</svg>")
print(path, W .. "x" .. (H + TOP + 120))
