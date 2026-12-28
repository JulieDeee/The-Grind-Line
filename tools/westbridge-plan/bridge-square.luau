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
-- Bollards at the square's two openings: no cars (Gameplay). T&L (2026-12-28): Premier Automotive's,
-- 0.64 thick and 4.9 apart (4.26 clear: a player walks through, the narrowest car, 6.4, can't); the
-- mid-block crossing's landing with the gap on the axis, and four across the way in from the boulevard
-- between its two planters (z -979 to -953), 5.2 apart. None at the junction crossing: it lands on the
-- boulevard's sidewalk. (A pickup clears a 0.6 kerb, so the square isn't sealed; T&L and World: the
-- openings only.)
SQ.BOLLARD = 0.64
SQ.BOLLARDS = {
	{ 103.65, -1022.6 }, { 108.55, -1022.6 }, { 113.45, -1022.6 }, { 118.35, -1022.6 },
	{ 37, -973.8 }, { 37, -968.6 }, { 37, -963.4 }, { 37, -958.2 },
}
-- Crossings, agreed with T&L (2026-12-28): 6 wide, painted as Maplewood's, kerb ramps let into the
-- sidewalk (as at Linden Court), stop lines; World paints them with the square, and T&L adds them to
-- Traffic.CROSSWALKS under these names when Westbridge's traffic starts (nothing in Config now).
-- { name, x0, x1, z0, z1, stop lines { x0, x1, z0, z1 } }
SQ.CROSSINGS = {
	{ "MarketEast", 24, 30, -1051, -1029, { { 31.1, 31.7, -1051, -1040 } } }, -- the boulevard sidewalk's own line; westbound stop line x 31.4
	{ "MarketSquare", 108, 114, -1051, -1029, { { 105.7, 106.3, -1040, -1029 }, { 115.7, 116.3, -1051, -1040 } } },
	{ "BoulevardMarketSouth", -24, 24, -1024, -1018, { { 3, 24, -1016.9, -1016.3 } } }, -- northbound stop line z -1016.6
}
-- The greybox leaves out the sidewalk's four corner pieces at the junction (the boulevard's sidewalks stop at
-- z -1024 and -1056, Market's start at x 30): the crossings land on them, so they're filled with it
SQ.CORNERS = { { 24, 30, -1029, -1024 }, { 24, 30, -1056, -1051 }, { -30, -24, -1029, -1024 }, { -30, -24, -1056, -1051 } } -- (the fourth, north-west, has no crossing yet: filled so the junction looks finished, T&L)
-- Room for a café's outdoor tables (Julie, 2026-12-28: Ms. Sterling "could be a cafe if were going to have
-- one in downtown"). Space only: no café is planned or approved. On the south walk, on the fountain's
-- axis, in front of the middle of Restaurant row; a walk of 6 is left between it and the tree grates.
SQ.CAFE = { x0 = 95, x1 = 127, z0 = -926, z1 = -911.5 }
-- Work areas, shown on the picture for Julie (Gameplay's proposal, docs/gameplay/PARK_SHOP_SQUARE_JOBS.md):
-- Square Wash does one part a visit, with the fountain's ring each time
SQ.WASH = {
	{ "Wash 1: the promenade", 31.5, -1022.5, 188.5, -1006 },
	{ "Wash 2: the event space", 138, -998, 178, -938 },
	{ "Wash 3: the sitting area and the way in", 31.5, -1006, 128, -954 },
	{ "Wash 4: the south garden and walk", 31.5, -954, 188.5, -911.5 },
}
-- Market Day Setup's six stall tables (8 x 3) and 24 chairs, on the event space
SQ.STALLS = {}
for _, x in { 147, 169 } do
	for _, z in { -984, -968, -952 } do table.insert(SQ.STALLS, { x, z }) end
end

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
print("8. Crossings, agreed with T&L (names for Traffic.CROSSWALKS later), 6 wide, kerb ramps let into the sidewalk:")
for _, c in SQ.CROSSINGS do
	local ew = c[3] - c[2] <= 6.01
	print(string.format("   %s: x %s..%s, z %s..%s, %d stop line%s", c[1], f1(c[2]), f1(c[3]), f1(c[4]), f1(c[5]), #c[6], #c[6] == 1 and "" or "s"))
	check(math.abs((if ew then c[3] - c[2] else c[5] - c[4]) - 6) < 0.01, c[1] .. " isn't 6 wide")
end
-- bollards: a player passes between each pair (3.5 or more clear, the walking guide), the narrowest car
-- (6.4) doesn't, and that holds at the planters' ends too
local function gaps(list, ends)
	local out = {}
	for i = 2, #list do table.insert(out, len(list[i], list[i - 1]) - SQ.BOLLARD) end
	for _, e in ends or {} do table.insert(out, e) end
	return out
end
local mid, way = {}, {}
for _, b in SQ.BOLLARDS do table.insert(if b[2] < -1020 then mid else way, b) end
local wayEnds = { math.abs(way[1][2] - -979) - SQ.BOLLARD / 2, math.abs(-953 - way[#way][2]) - SQ.BOLLARD / 2 }
local lo, hi = math.huge, 0
for _, g in gaps(mid) do lo, hi = math.min(lo, g), math.max(hi, g) end
for _, g in gaps(way, wayEnds) do lo, hi = math.min(lo, g), math.max(hi, g) end
print(string.format("9. Bollards: %d (0.64 thick), clear between them %s to %s (a player 3.5, the narrowest car 6.4)", #SQ.BOLLARDS, f1(lo), f1(hi)))
check(lo >= 3.5 and hi < 6.4, "a bollard gap is too narrow to walk or wide enough for a car")
check(math.abs((mid[2][1] + mid[3][1]) / 2 - F.x) < 0.01, "the mid-block bollards' gap isn't on the axis")
-- the café's space: nothing stands in it, and the south walk keeps 5 or more between it and the tree grates
local cafe = SQ.CAFE
for _, t in things do
	if not t[5] then check(not inRect({ t[2], t[3] }, cafe, t[4]), t[1] .. " at " .. f1(t[2]) .. "," .. f1(t[3]) .. " stands in the café's space") end
end
local grateSouth = -934 + 2
print(string.format("10. Room for a café's tables (space only): %d x %d on the axis, x %d..%d, z %d..%d; %s left to walk past it", cafe.x1 - cafe.x0, cafe.z1 - cafe.z0, cafe.x0, cafe.x1, cafe.z0, cafe.z1, f1(cafe.z0 - grateSouth)))
check(cafe.z0 - grateSouth >= 5, "less than 5 left to walk past the café's space")
check(cafe.z1 <= SQ.z1 - SQ.KERB + 0.01 and cafe.x0 < F.x and cafe.x1 > F.x, "the café's space isn't on the axis inside the square")
-- the market's stalls fit on the event space with a walk round each
for _, s in SQ.STALLS do
	check(inRect({ s[1], s[2] }, { x0 = E.x0 + 5.5, x1 = E.x1 - 5.5, z0 = E.z0 + 7, z1 = E.z1 - 7 }), "a market stall at " .. s[1] .. "," .. s[2] .. " leaves no walk round it")
end
print(string.format("11. Work areas: Square Wash in %d parts (the fountain's ring each time); %d market stalls and %d chairs fit the event space", #SQ.WASH, #SQ.STALLS, #SQ.STALLS * 4))
print(fails == 0 and "All checks pass." or (fails .. " checks FAIL"))

----------------------------------------------------------------------------------------------------
-- The picture
----------------------------------------------------------------------------------------------------
local C = {
	grass = "#8fb26a", asphalt = "#5f6064", walk = "#cfd2d6", pavers = "#d8cdb4", paversDark = "#b9a888", kerb = "#c6a47c",
	water = "#7fb3cc", stone = "#d9ccb0", tree = "#3f6b32", grate = "#4a4a48", lamp = "#f2c14e", bench = "#6b4a2e",
	bin = "#2f3a33", planter = "#efe6cf", soil = "#8a6a4a", flowers = "#e9c7d8", table = "#3c4a44", event = "#e6dcc4",
	text = "#1d1d1d", greybox = "#ffffff", paint = "#f4f4f2", ramp = "#e9ebed", wash = "#2f6fb0", cafe = "#b5651d",
}
local X0, Z0, X1, Z1, S = -36, -1066, 212, -856, 4.4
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

-- the ground and the streets (the greybox's: the boulevard 48 with a 6 median that stops 6 short of the
-- junction, sidewalks 6; Market Street 22 with sidewalks 5)
rect(X0, Z0, X1, Z1, C.grass)
rect(-24, Z0, 24, Z1, C.asphalt)
rect(-3, -1018, 3, Z1, C.grass, 'stroke="#6f8f4e" stroke-width="1"')
rect(-3, Z0, 3, -1062, C.grass, 'stroke="#6f8f4e" stroke-width="1"')
for _, side in { { -30, -24 }, { 24, 30 } } do
	rect(side[1], MARKET.south[2], side[2], Z1, C.walk)
	rect(side[1], Z0, side[2], MARKET.north[1], C.walk)
end
rect(X0, MARKET.asphalt[1], X1, MARKET.asphalt[2], C.asphalt)
for _, side in { { X0, -30 }, { 30, X1 } } do
	rect(side[1], MARKET.south[1], side[2], MARKET.south[2], C.walk)
	rect(side[1], MARKET.north[1], side[2], MARKET.north[2], C.walk)
end
-- the junction's corner pieces, which the greybox leaves out: filled, as the crossings land on them
for _, c in SQ.CORNERS do rect(c[1], c[3], c[2], c[4], C.walk, 'stroke="#2f6fb0" stroke-width="1" stroke-dasharray="3 2"') end
-- lane paint
for x = 30, X1, 12 do rect(x + 2, -1040.25, x + 8, -1039.75, "#e9c84a") end
text(160, -1036.5, "MARKET STREET", 13, 'font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2"')
text(-14, -935, "WESTBRIDGE BOULEVARD", 12, string.format('font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2" transform="rotate(-90 %.1f %.1f)"', px(-14), pz(-935)))
-- the crossings, agreed with T&L: zebra bars, stop lines, kerb ramps let into the sidewalk
for _, c in SQ.CROSSINGS do
	local x0, x1, z0, z1 = c[2], c[3], c[4], c[5]
	if x1 - x0 <= 6.01 then
		for z = z0 + 1, z1 - 1, 2 do rect(x0, z - 0.55, x1, z + 0.55, C.paint) end
		rect(x0, MARKET.south[1], x1, MARKET.south[2], C.ramp, 'stroke="#9aa0a6" stroke-width="0.8"')
		rect(x0, MARKET.north[1], x1, MARKET.north[2], C.ramp, 'stroke="#9aa0a6" stroke-width="0.8"')
	else
		for x = x0 + 1, x1 - 1, 2 do rect(x - 0.55, z0, x + 0.55, z1, C.paint) end
		rect(-30, z0, -24, z1, C.ramp, 'stroke="#9aa0a6" stroke-width="0.8"')
		rect(24, z0, 30, z1, C.ramp, 'stroke="#9aa0a6" stroke-width="0.8"')
	end
	for _, l in c[6] do rect(l[1], l[3], l[2], l[4], "#ffffff") end
end
text(111, -1059.5, "MarketSquare", 11, 'fill="#2f6fb0" font-weight="600"')
text(42, -1059.5, "MarketEast", 11, 'fill="#2f6fb0" font-weight="600"')
text(-12, -1012.5, "BoulevardMarketSouth", 11, 'fill="#2f6fb0" font-weight="600"')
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
-- the event piece, with Market Day Setup's six stalls (8 x 3, four chairs each) drawn faintly
rect(E.x0, E.z0, E.x1, E.z1, C.event, 'stroke="#9a7a4a" stroke-width="1.5" stroke-dasharray="6 4"')
for _, st in SQ.STALLS do
	rect(st[1] - 1.5, st[2] - 4, st[1] + 1.5, st[2] + 4, "#ffffff", 'fill-opacity="0.55" stroke="#9a7a4a" stroke-width="1" stroke-dasharray="3 2"')
	for _, dz in { -3, -1, 1, 3 } do rect(st[1] + 2.2, st[2] + dz - 0.6, st[1] + 3.4, st[2] + dz + 0.6, "#ffffff", 'fill-opacity="0.55" stroke="#9a7a4a" stroke-width="0.7"') end
end
text((E.x0 + E.x1) / 2, (E.z0 + E.z1) / 2 - 1.5, "EVENT SPACE", 14, 'font-weight="700" letter-spacing="1"')
text((E.x0 + E.x1) / 2, (E.z0 + E.z1) / 2 + 4.5, string.format("%d x %d, open and level", E.x1 - E.x0, E.z1 - E.z0), 11)
text((E.x0 + E.x1) / 2, E.z0 + 3, "market stalls shown faintly", 10, 'font-style="italic"')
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
-- bollards at the two openings (drawn larger than their 0.64 so they show)
for _, b in SQ.BOLLARDS do circle(b[1], b[2], 0.6, "#222") end
-- trees in grates
for _, t in SQ.TREES do
	rect(t[2] - 2, t[3] - 2, t[2] + 2, t[3] + 2, C.grate)
	circle(t[2], t[3], 5.5, C.tree, 'fill-opacity="0.78" stroke="#24401d" stroke-width="1"')
	circle(t[2], t[3], 0.6, "#4a3424")
end
for _, l in SQ.LAMPS do circle(l[1], l[2], 1.1, C.lamp, 'stroke="#222" stroke-width="1.2"') end
-- the café's space (later) and the wash parts
rect(SQ.CAFE.x0, SQ.CAFE.z0, SQ.CAFE.x1, SQ.CAFE.z1, C.cafe, 'fill-opacity="0.12" stroke="#b5651d" stroke-width="1.6" stroke-dasharray="5 3"')
text((SQ.CAFE.x0 + SQ.CAFE.x1) / 2, (SQ.CAFE.z0 + SQ.CAFE.z1) / 2 - 2, "room for a café's tables", 10.5, 'fill="#8a4a12"')
text((SQ.CAFE.x0 + SQ.CAFE.x1) / 2, (SQ.CAFE.z0 + SQ.CAFE.z1) / 2 + 2.5, "(space only, not planned)", 9.5, 'fill="#8a4a12" font-style="italic"')
for _, w in SQ.WASH do rect(w[2], w[3], w[4], w[5], "none", 'stroke="#2f6fb0" stroke-width="1.4" stroke-dasharray="2 3"') end
for i, at in { { 186, -1018 }, { 174.5, -994.5 }, { 34.5, -1002 }, { 34.5, -914.5 } } do
	circle(at[1], at[2], 2.2, C.wash)
	text(at[1], at[2], tostring(i), 11, 'fill="#ffffff" stroke="none" font-weight="700"')
end
-- the walks' labels
text(150, -1018.5, "Market Street promenade", 10, 'font-style="italic"')
text(150, -918, "the south walk", 10, 'font-style="italic"')
text(70, -966, "in from the boulevard", 11, 'font-style="italic"')
-- title, legend, north arrow, scale
local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="%s"/>', W, H + TOP + 146, W, H + TOP + 146, W, H + TOP + 146, C.grass)
local title = string.format('<rect width="%d" height="%d" fill="#ffffff"/><text x="14" y="24" font-size="20" font-weight="700">%s</text><text x="14" y="42" font-size="12.5" fill="#444">%s</text><text x="14" y="57" font-size="12.5" fill="#444">%s</text>',
	W, TOP, "45. Bridge Square: proposed plan (World Development, 2026-12-28)",
	esc(string.format("%d x %d of warm pavers on Market Street: a fountain in a clear ring, an open event space, a sitting area under trees, raised planters,", SQ.x1 - SQ.x0, SQ.z1 - SQ.z0)),
	esc(string.format("%d maples in grates, %d lamps (no shadows), three crossings agreed with T&L. Finished on its own; Restaurant row's terraces, a café's among them, come later.", #SQ.TREES, #SQ.LAMPS)))
local ly = H + TOP + 18
local legend = { string.format('<rect x="0" y="%d" width="%d" height="146" fill="#ffffff"/>', H + TOP, W) }
local items = {
	{ "rect", C.pavers, "warm pavers (the Enterprise Center's)" }, { "rect", C.kerb, "sandstone band round the edge" }, { "rect", C.event, "event space, kept open" },
	{ "rect", C.planter, "raised planter, painted sides" }, { "rect", C.table, "table with four chairs" }, { "circle", C.tree, "maple in a tree grate" },
	{ "circle", C.lamp, "lamp, light without shadow" }, { "rect", C.bench, "bench" }, { "circle", C.bin, "litter bin; bollard at an opening" },
	{ "rect", C.paint, "crossing (agreed with T&L), stop lines" }, { "rect", C.ramp, "kerb ramp; dashed blue: corner piece filled" }, { "circle", C.water, "the fountain's basin" },
	{ "circle", C.wash, "Square Wash part (blue dots), ring each time" }, { "rect", "#f6ece0", "room for a café's tables, later" }, { "rect", C.greybox, "a site not built yet; faint: market stalls" },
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
print(path, W .. "x" .. (H + TOP + 146))
