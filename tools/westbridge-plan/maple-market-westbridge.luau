--!nocheck
-- (PROPOSED, 2026-12-28) Maple Market Westbridge, the corner shop (site 30) at Market Street and Willow
-- Crescent's east mouth: the plan, its checks and its picture. Planning only; nothing in the game reads this.
--   lune run tools/westbridge-plan/maple-market-westbridge
-- Writes docs/world/westbridge/44-maple-market-westbridge.svg (the site, the floor plan, the front).
--
-- Julie (2026-12-27, evening, "perfect"): the first Maple Market's cream and green sign, striped awning and
-- produce out front, on a smaller building shaped like Willow Crescent's homes, with a porch, a bench or two
-- facing the park, and a small inside (counter, drinks cooler, a few shelves, a bakery rack). Ms. Pham runs it
-- for Mr. Russo (docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md). What its jobs need is Gameplay's list,
-- docs/gameplay/PARK_SHOP_SQUARE_JOBS.md section 5; every line of it is checked below.
local fs = require("@lune/fs")
local WC = require("../westbridge-build/WillowCrescent")

local sub, len = WC.sub, WC.len

----------------------------------------------------------------------------------------------------
-- The design
----------------------------------------------------------------------------------------------------
local MM = {}
-- Its names (Gameplay, 2026-12-28): the first shop is found by its address "Maple Market", letter for
-- letter (windows, floor, sidewalk, Mr. Russo's jobs), and by its place MainStreet > Grocery (orders,
-- routes, directions, townspeople). So this one has an address and a model name of its own, and its room
-- is "Interior" (the shop's sounds find it that way). It carries none of the homes' tags (Interior Design).
MM.ADDRESS = "Maple Market Westbridge" -- on the phone, on the map, in the code; the sign still says MAPLE MARKET
MM.MODEL = "MapleMarketWestbridge" -- Workspace.Westbridge.MapleMarketWestbridge
MM.ROOM = "Interior"
MM.NO_TAGS = { "HomeFloor", "HomeBlind", "HomeBlindRail", "HomeLight", "InteriorLight" }
-- Finishes inside (Interior Design, 2026-12-28): smooth painted walls in a plain warm white, the first
-- shop's pale marble floor, the homes' warm white light
MM.FINISH = { walls = "SmoothPlastic, warm white", floor = "Marble 232,226,212 (the first shop's)" }
MM.LIGHT = { color = { 255, 233, 204 }, brightness = 1.2, range = 16, shadows = false }
-- The shop's frame: lx across the front from west to east (world x = X + lx), lz into the shop from the
-- front wall's outer face (world z = Z - lz). The front faces south, onto Market Street's north sidewalk.
MM.X, MM.Z = -231, -1066
MM.W, MM.D = 30, 24 -- outside the walls: the greybox site's 30 x 25, a little smaller than a home (32 x 26)
MM.WALL = 0.7 -- siding and lining, as the homes'
MM.FLOOR = 0.8 -- the sidewalks' top: floor, porch and forecourt are level, so there is no step anywhere
MM.WALLTOP = 14.5 -- above the floor: one storey (the homes have two)
MM.CEIL = 12
MM.PITCH = 30 -- a front gable as the homes have (the ridge front to back), shingled
MM.EAVE, MM.RAKE = 1.4, 1.2
-- The front: a double glass door, two windows of two panes each, the striped awning, the sign
MM.DOOR = { -3, 3, 8.4 } -- lx from, lx to, height
MM.PANES = { { -13, -8.6 }, { -8.4, -4 }, { 4, 8.4 }, { 8.6, 13 } }
MM.SILL, MM.HEAD = 2.0, 10.0 -- above the floor (Gameplay: the top edge 12 or lower)
MM.AWNING = { x0 = -14.6, x1 = 14.6, y = 10.6, depth = 4.6, drop = 2.3 } -- green and cream, as the first shop's
MM.SIGN = { w = 20, y0 = 11.3, y1 = 13.9, text = "MAPLE MARKET", sub = "WESTBRIDGE" }
MM.WESTWIN = { 4, 10 } -- a window in the west wall onto the porch (lz)
-- Outside (world x, z)
MM.FORECOURT = { x0 = -254, x1 = -206, z0 = -1066, z1 = WC.MARKET_BACK } -- warm pavers from the sidewalk to the front
MM.PORCH = { x0 = -254, x1 = -246, z0 = -1086, z1 = -1066 } -- the homes' porch: columns, a shed roof, a railing
MM.PORCH_GAP = { -1078, -1073 } -- the railing's opening onto the path from the crescent
MM.PATH = { x1 = -254, z0 = -1078, z1 = -1073 } -- from the crescent's sidewalk (its west end is found below)
MM.SIDE = { x0 = -216, x1 = -206, z0 = -1090, z1 = -1066 } -- the side yard's pavers, up to the side door
MM.SIDEDOOR = { 15.6, 20.6 } -- lz, in the east wall (5 wide, as every way here)
MM.DROP = { x0 = -215, x1 = -210, z0 = -1087.5, z1 = -1081.5 } -- where the delivery's boxes wait
-- (Residential, 2026-12-28: bins on the Market Street side, away from home 9's windows)
MM.BINS = { { -207.3, -1068.4 }, { -207.3, -1070.9 }, { -207.3, -1073.4 } } -- two wheelie bins and a recycling bin
MM.SCREEN = { x = -206, z0 = -1075, z1 = -1066.5 } -- a cedar screen behind the bins
MM.BIKE = { x = -211, z = -1061 } -- a two-hoop rack; the clear stop beside it
MM.STANDS = { { -13, -4.5 }, { 4.5, 13 } } -- the produce stands (lx), on the forecourt's front
MM.STAND_LZ = { -5.0, -7.6 } -- the stands' back and front (lz, outside the front wall)
MM.CHALK = { x = -251.5, z = -1059.5 } -- the A-frame chalkboard, as the first shop's
MM.BENCHES = { { -247.2, -1070 }, { -247.2, -1082 } } -- on the porch against the west wall, facing the park
MM.BED = { x0 = -264, x1 = -254, z0 = -1062.5, z1 = -1058 } -- one Maplewood bed, on the forecourt's west end
MM.TREES = { { "Maple", -273, -1063 }, { "Maple", -256.5, -1094 }, { "Maple", -243, -1104 }, { "Maple", -221, -1103 } }
MM.HEDGE = { x0 = -252, x1 = -208, z = -1115 } -- softens the shop's back from home 9's lot; kept low for the cars leaving its drive
-- (Residential, 2026-12-28: home 9's kitchen, hall and landing windows look over the low hedge at the
-- delivery spot, 92 to 100% of the boxes seen; a cedar screen across the side yard's north end, as high as
-- the bin screen, hides them all) The yard becomes a dead end, 10 wide and open to Market Street.
MM.NORTH_SCREEN = { x0 = -216, x1 = -206, z = -1089.5, h = 5.6 }
-- the shop's lawn runs north to home 9's lot line, so no old ground shows between the two lawns (Residential)
MM.LAWN_NORTH = -1121
-- Inside (lx, lz). The floor inside the walls: lx -14.3 to 14.3, lz 0.7 to 23.3
-- (Interior Design, 2026-12-28: moved 2.2 in from lz 3.5, so no body wedges between its front end and the front wall)
MM.COUNTER = { x0 = -9.3, x1 = -6.8, z0 = 5.7, z1 = 12.7 } -- the till on it, Ms. Pham behind it (west)
MM.COOLERS = { x0 = 1, x1 = 13, z0 = 20.6, z1 = 23.3 } -- two drinks coolers (TCCooler, 6 wide each)
MM.BAKERY = { x0 = -13, x1 = -5, z0 = 21.3, z1 = 23.3 } -- the first shop's wooden bakery racks
MM.WALLSHELF = { x0 = 12.3, x1 = 14.3, z0 = 2, z1 = 15 } -- shelves along the east wall
MM.GONDOLA = { x0 = 2, x1 = 6.2, z0 = 6, z1 = 14 } -- two of the first shop's GroceryShelf, back to back
-- The nine places for a box (Gameplay's Stock the Shelves), and where the player stands for each
MM.BOXES = {
	{ 13.3, 4, 10.8, 4 }, { 13.3, 7, 10.8, 7 }, { 13.3, 10, 10.8, 10 }, { 13.3, 13, 10.8, 13 },
	{ 2.5, 8.5, 0.0, 8.5 }, { 2.5, 11.5, 0.0, 11.5 }, { 5.7, 8.5, 8.2, 8.5 }, { 5.7, 11.5, 8.2, 11.5 },
	{ -6.2, 22.3, -6.2, 19.5 },
}
MM.LIGHTS_IN = { { -6, 6 }, { 8, 6 }, { -6, 17 }, { 8, 17 } } -- ceiling lights, no shadows
MM.LIGHTS_OUT = { { "porch", -250, -1076 }, { "side door", -215.6, -1080.8 } } -- the side door's on its Market Street side

----------------------------------------------------------------------------------------------------
-- Checks: Gameplay's list (PARK_SHOP_SQUARE_JOBS.md section 5), the big bodies, the neighbours
----------------------------------------------------------------------------------------------------
local fails = 0
local function check(ok, what) if not ok then fails += 1 print("  FAIL: " .. what) end end
local function f1(x) return string.format("%.1f", x) end
local function wx(lx) return MM.X + lx end
local function wz(lz) return MM.Z - lz end
local IN = { x0 = -MM.W / 2 + MM.WALL, x1 = MM.W / 2 - MM.WALL, z0 = MM.WALL, z1 = MM.D - MM.WALL }
local function area(r) return (r.x1 - r.x0) * (r.z1 - r.z0) end

print("Maple Market Westbridge (proposed)")
print(string.format("1. The building: %d x %d outside (x %s..%s, z %s..%s), one storey, %s to the eaves, %s to the ridge",
	MM.W, MM.D, f1(wx(-MM.W / 2)), f1(wx(MM.W / 2)), f1(wz(MM.D)), f1(wz(0)), f1(MM.WALLTOP),
	f1(MM.WALLTOP + MM.W / 2 * math.tan(math.rad(MM.PITCH)))))
local floor = area(IN)
local fixtures = area(MM.COUNTER) + area(MM.COOLERS) + area(MM.BAKERY) + area(MM.WALLSHELF) + area(MM.GONDOLA)
print(string.format("2. Inside: %s x %s (%.0f square studs); fixtures %.0f; open floor %.0f (Gameplay: at least 450)", f1(IN.x1 - IN.x0), f1(IN.z1 - IN.z0), floor, fixtures, floor - fixtures))
check(floor - fixtures >= 450, "under 450 square studs of open floor")
-- aisles and ways, each at least 5 (the widest body is 3.9 across)
local ways = {
	{ "counter to the shelves in the middle", MM.GONDOLA.x0 - MM.COUNTER.x1 },
	{ "the middle shelves to the east wall's", MM.WALLSHELF.x0 - MM.GONDOLA.x1 },
	{ "the middle shelves to the coolers", MM.COOLERS.z0 - MM.GONDOLA.z1 },
	{ "the front windows to the middle shelves", MM.GONDOLA.z0 - IN.z0 },
	{ "the east wall's shelves to the coolers (to the side door)", MM.COOLERS.z0 - MM.WALLSHELF.z1 },
	{ "the way behind the counter", MM.BAKERY.z0 - MM.COUNTER.z1 },
	{ "the counter's front end to the front wall", MM.COUNTER.z0 - IN.z0 },
	{ "behind the counter (Ms. Pham's side)", MM.COUNTER.x0 - IN.x0 },
	{ "the front door", MM.DOOR[2] - MM.DOOR[1] },
	{ "the side door", MM.SIDEDOOR[2] - MM.SIDEDOOR[1] },
}
for _, w in ways do
	print(string.format("   %s: %s", w[1], f1(w[2])))
	check(w[2] >= 5, w[1] .. " is under 5 wide")
end
-- the nine places for a box: on a fixture, the player's spot within 3 of it and on the open floor
local function onFixture(p)
	for _, r in { MM.WALLSHELF, MM.GONDOLA, MM.BAKERY, MM.COOLERS } do
		if p[1] >= r.x0 - 0.01 and p[1] <= r.x1 + 0.01 and p[2] >= r.z0 - 0.01 and p[2] <= r.z1 + 0.01 then return true end
	end
	return false
end
for i, b in MM.BOXES do
	local stand = { b[3], b[4] }
	check(onFixture({ b[1], b[2] }), "box place " .. i .. " isn't on a shelf")
	check(not onFixture(stand), "box place " .. i .. ": the player's spot is on a fixture")
	check(len(sub({ b[1], b[2] }, stand)) <= 3.0, "box place " .. i .. " is out of reach")
end
print(string.format("3. Places for a box: %d (Gameplay: nine), each reached from the open floor within 3", #MM.BOXES))
check(#MM.BOXES == 9, "not nine places for a box")
-- the front panes, reached from the forecourt, nothing in front of them
print(string.format("4. Front panes: %d, %s to %s above the floor (Gameplay: top 12 or lower); the forecourt %s deep, the produce stands %s clear of the glass",
	#MM.PANES, f1(MM.SILL), f1(MM.HEAD), f1(MM.FORECOURT.z1 - MM.FORECOURT.z0), f1(-MM.STAND_LZ[1])))
check(#MM.PANES >= 3 and #MM.PANES <= 4 and MM.HEAD <= 12, "the panes")
check(MM.FORECOURT.z1 - MM.FORECOURT.z0 >= 8, "the forecourt is under 8 deep")
check(-MM.STAND_LZ[1] >= 5, "the produce stands are under 5 from the glass")
check(math.abs(MM.CHALK.x - wx(0)) > 15, "the chalkboard stands in front of the shop's front")
-- the delivery: the side door, the flat spot outside it, the bins beside it
check(MM.DROP.x0 >= MM.SIDE.x0 and MM.DROP.x1 <= MM.SIDE.x1 and wz(MM.SIDEDOOR[1]) >= MM.DROP.z0 and wz(MM.SIDEDOOR[2]) <= MM.DROP.z1, "the delivery spot isn't outside the side door")
print(string.format("5. Deliveries: the side door in the east wall (z %s..%s), the boxes' spot %s x %s outside it, %d bins at the side yard's Market Street end",
	f1(wz(MM.SIDEDOOR[2])), f1(wz(MM.SIDEDOOR[1])), f1(MM.DROP.x1 - MM.DROP.x0), f1(MM.DROP.z1 - MM.DROP.z0), #MM.BINS))
-- the bike stop: clear, by the door
print(string.format("6. The bike rack at %s,%s, %s from the front door's middle", f1(MM.BIKE.x), f1(MM.BIKE.z), f1(len(sub({ MM.BIKE.x, MM.BIKE.z }, { wx(0), wz(0) })))))
-- the neighbours: the crescent's sidewalk (its outer back edge), Market Street, home 9's lot
local OUTER = {}
for s = 400, WC.LENGTH, 0.5 do table.insert(OUTER, (WC.offset(s, WC.EDGE))) end
local function toOuter(p)
	local best = math.huge
	for i = 1, #OUTER - 1 do
		local a, b = OUTER[i], OUTER[i + 1]
		local d = sub(b, a)
		local t = math.clamp(((p[1] - a[1]) * d[1] + (p[2] - a[2]) * d[2]) / (d[1] * d[1] + d[2] * d[2]), 0, 1)
		best = math.min(best, len(sub(p, { a[1] + d[1] * t, a[2] + d[2] * t })))
	end
	return best
end
-- the path's west end: where it meets the crescent's sidewalk
local zp = (MM.PATH.z0 + MM.PATH.z1) / 2
for x = -300, MM.PATH.x1, 0.1 do
	if toOuter({ x, zp }) < 0.3 then MM.PATH.x0 = x end
end
print(string.format("7. The path from the crescent's sidewalk: x %s..%s at z %s..%s (%s long), into the porch's opening",
	f1(MM.PATH.x0), f1(MM.PATH.x1), f1(MM.PATH.z0), f1(MM.PATH.z1), f1(MM.PATH.x1 - MM.PATH.x0)))
local corners = {
	{ "the porch", MM.PORCH.x0, MM.PORCH.z0 }, { "the porch", MM.PORCH.x0, MM.PORCH.z1 },
	{ "the forecourt", MM.FORECOURT.x0, MM.FORECOURT.z0 }, { "the bed", MM.BED.x0, MM.BED.z0 }, { "the bed", MM.BED.x0, MM.BED.z1 },
}
for _, c in corners do check(toOuter({ c[2], c[3] }) >= 4, c[1] .. " is within 4 of the crescent's sidewalk") end
for _, t in MM.TREES do
	local p = { t[2], t[3] }
	check(toOuter(p) >= 4 and p[2] - WC.MARKET_BACK <= -4, t[1] .. " at " .. f1(p[1]) .. "," .. f1(p[2]) .. " is within 4 of a sidewalk")
	check(p[2] > -1121 + 4, "a tree is within 4 of home 9's lot")
	local dp = math.min(math.abs(p[2] - zp) - 2.5, 99)
	check(dp >= 2.5 or p[1] < MM.PATH.x0 or p[1] > MM.PATH.x1, "a tree is on the path")
end
-- home 9 (Residential's SH.HOMES 9: c -218,-1150, facing west): its lot is 58 wide, z -1179 to -1121
check(MM.HEDGE.z > -1121 + 2 and wz(MM.D) > -1121 + 25, "the shop or its hedge is within reach of home 9's lot")
print(string.format("8. To home 9's lot (z -1121): the back wall %s, the hedge %s", f1(wz(MM.D) - -1121), f1(MM.HEDGE.z - -1121)))
local lights = #MM.LIGHTS_IN + #MM.LIGHTS_OUT
print(string.format("9. Lights: %d (at most 16), none casting shadows; the sign glows, as the first shop's, without a light", lights))
check(lights <= 16, "more than 16 lights")
-- the bins on the Market Street side of the delivery spot, and clear of the way to it (5 or more)
for _, b in MM.BINS do check(b[2] > MM.DROP.z1 + 5, "a bin isn't on the Market Street side of the delivery") end
check(MM.SIDE.x1 - MM.SIDE.x0 - 2.6 >= 5, "the way past the bins is under 5")
-- the north screen: right across the yard, 2 or more behind the delivery spot, as high as the bin screen
local NS = MM.NORTH_SCREEN
check(NS.x0 <= MM.SIDE.x0 and NS.x1 >= MM.SIDE.x1 and MM.DROP.z0 - NS.z >= 2 and NS.z >= MM.SIDE.z0 and NS.h >= 5.6, "the side yard's north screen")
check(MM.HEDGE.z > MM.LAWN_NORTH, "the hedge stands off the shop's lawn")
print(string.format("10. Home 9's view: a cedar screen %s high across the side yard's north end (z %s), %s behind the delivery spot; the hedge low; the shop's lawn to z %d",
	f1(NS.h), f1(NS.z), f1(MM.DROP.z0 - NS.z), MM.LAWN_NORTH))
-- every point of the floor within the lights' range (at the ceiling)
local far = 0
for x = IN.x0, IN.x1, 0.5 do
	for z = IN.z0, IN.z1, 0.5 do
		local best = math.huge
		for _, l in MM.LIGHTS_IN do best = math.min(best, math.sqrt((x - l[1]) ^ 2 + (z - l[2]) ^ 2 + MM.CEIL ^ 2)) end
		far = math.max(far, best)
	end
end
print(string.format("11. The lights inside: warm white, brightness %s, range %d; the farthest floor point is %s from a light", f1(MM.LIGHT.brightness), MM.LIGHT.range, f1(far)))
check(far <= MM.LIGHT.range, "part of the floor is out of the lights' range")
-- its names stay apart from the first shop's
print(string.format("12. Names: the address %q, the model %s, its room %s", MM.ADDRESS, MM.MODEL, MM.ROOM))
check(MM.ADDRESS ~= "Maple Market" and MM.MODEL ~= "Grocery" and MM.ROOM == "Interior", "a name the first shop is found by")
print(fails == 0 and "All checks pass." or (fails .. " checks FAIL"))

----------------------------------------------------------------------------------------------------
-- The picture: the site (left), the floor plan (right), the front (below)
----------------------------------------------------------------------------------------------------
local C = {
	grass = "#8fb26a", lawn = "#9cc46f", asphalt = "#5f6064", walk = "#cfd2d6", pavers = "#d9cbb0", deck = "#969ca2",
	sage = "#96ae80", cream = "#f4ecd6", green = "#385c3e", roof = "#56544e", glass = "#a8bfcb", glassDark = "#7f98a6",
	wood = "#966842", sandstone = "#c6a47c", bed = "#8a6a4a", flowers = "#e9c7d8", tree = "#3f6b32", hedge = "#4d7a3a",
	floor = "#e8e2d4", fixture = "#f6f6f2", cooler = "#d9e6ee", counter = "#385c3e", box = "#e08a2c", lamp = "#f2c14e",
	bin = "#2f3a33", text = "#1d1d1d", home = "#e4dcc6", cedar = "#a0714c", sky = "#eef3f6",
}
local out = {}
local function emit(s) table.insert(out, s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
-- a panel: maps (u, v) to the page; u right, v down (or up when flipped)
local function panel(ox, oy, u0, v0, scale, flipV, v1)
	local P = {}
	function P.x(u) return ox + (u - u0) * scale end
	function P.y(v) if flipV then return oy + (v1 - v) * scale end return oy + (v - v0) * scale end
	function P.rect(a0, b0, a1, b1, fill, extra)
		local x0, x1 = P.x(math.min(a0, a1)), P.x(math.max(a0, a1))
		local y0, y1 = P.y(b0), P.y(b1)
		emit(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', x0, math.min(y0, y1), x1 - x0, math.abs(y1 - y0), fill, extra or ""))
	end
	function P.poly(pts, fill, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", P.x(q[1]), P.y(q[2]))) end
		emit(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function P.line(pts, color, w, extra)
		local t = {}
		for _, q in pts do table.insert(t, string.format("%.1f,%.1f", P.x(q[1]), P.y(q[2]))) end
		emit(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" %s/>', table.concat(t, " "), color, w, extra or ""))
	end
	function P.circle(u, v, r, fill, extra)
		emit(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" %s/>', P.x(u), P.y(v), r * scale, fill, extra or ""))
	end
	function P.text(u, v, s, size, extra)
		extra = extra or ""
		local fill = if extra:find("fill=") then "" else string.format('fill="%s" ', C.text)
		local stroke = if extra:find("stroke=") then "" else 'stroke="#ffffff" stroke-width="3" paint-order="stroke" '
		emit(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" %s%s%s>%s</text>', P.x(u), P.y(v), size or 12, fill, stroke, extra, esc(s)))
	end
	return P
end
local function frameBox(x, y, w, h, title)
	emit(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="#9a9a9a" stroke-width="1"/>', x, y, w, h))
	emit(string.format('<text x="%d" y="%d" font-size="14" font-weight="700" fill="%s">%s</text>', x, y - 8, C.text, esc(title)))
end

local TOP = 70
local W = 1130
-- 1. The site: world x -300..-198, z -1126..-1040 at 5 px a stud
local SX0, SZ0, SX1, SZ1, SS = -300, -1126, -198, -1040, 5
local site = panel(20, TOP + 26, SX0, SZ0, SS)
local sw, sh = (SX1 - SX0) * SS, (SZ1 - SZ0) * SS
emit(string.format('<clipPath id="siteClip"><rect x="20" y="%d" width="%d" height="%d"/></clipPath><g clip-path="url(#siteClip)">', TOP + 26, sw, sh))
site.rect(SX0, SZ0, SX1, SZ1, C.grass)
site.rect(SX0, -1051, SX1, -1029, C.asphalt)
site.rect(SX0, WC.MARKET_BACK, SX1, -1051, C.walk)
local function band(o0, o1, color, s0, s1)
	local a, b = {}, {}
	for s = s0, s1, 1 do
		table.insert(a, (WC.offset(s, o0)))
		table.insert(b, 1, (WC.offset(s, o1)))
	end
	local pts = {}
	for _, p in a do table.insert(pts, p) end
	for _, p in b do table.insert(pts, p) end
	site.poly(pts, color)
end
band(-WC.EDGE, WC.EDGE, C.walk, 380, WC.LENGTH)
band(-WC.HALF, WC.HALF, C.asphalt, 380, WC.LENGTH)
-- the park's edge (inside the crescent) for context
do
	local pts = {}
	for s = 380, WC.LENGTH, 1 do
		local p = (WC.offset(s, -WC.EDGE))
		if p[2] <= WC.MARKET_BACK then table.insert(pts, p) end
	end
	table.insert(pts, { SX0, WC.MARKET_BACK })
	table.insert(pts, { SX0, SZ0 })
	site.poly(pts, C.lawn)
	site.text(-292, -1100, "the park", 12, 'font-style="italic"')
end
site.text(-250, -1045.5, "MARKET STREET", 12, 'font-weight="700" fill="#ffffff" stroke="none" letter-spacing="2"')
do
	local p = (WC.offset(470, 0))
	site.text(p[1] + 1, p[2] + 10, "WILLOW CRESCENT", 10, string.format('font-weight="700" fill="#ffffff" stroke="none" letter-spacing="1.5" transform="rotate(-72 %.1f %.1f)"', site.x(p[1] + 1), site.y(p[2] + 10)))
end
-- home 9 and its lot (Residential's)
site.rect(-230, -1166, -204, -1134, C.home, 'stroke="#8a8478" stroke-width="1"')
site.text(-217, -1140, "home 9", 12, 'font-weight="700"')
site.rect(-236, -1179, -194, -1121, "none", 'stroke="#8a8478" stroke-width="1.2" stroke-dasharray="5 4"')
site.text(-214, -1124, "home 9's lot", 10)
-- the shop's ground: forecourt, side yard, path, porch, bed, hedge, trees
site.rect(MM.FORECOURT.x0, MM.FORECOURT.z0, MM.FORECOURT.x1, MM.FORECOURT.z1, C.pavers)
site.rect(MM.SIDE.x0, MM.SIDE.z0, MM.SIDE.x1, MM.SIDE.z1, C.pavers)
site.rect(MM.PATH.x0, MM.PATH.z0, MM.PATH.x1, MM.PATH.z1, C.pavers)
site.rect(MM.PORCH.x0, MM.PORCH.z0, MM.PORCH.x1, MM.PORCH.z1, C.deck, 'stroke="#ffffff" stroke-width="1"')
site.rect(MM.BED.x0 - 0.6, MM.BED.z0 - 0.6, MM.BED.x1, MM.BED.z1 + 0.6, C.sandstone)
site.rect(MM.BED.x0, MM.BED.z0, MM.BED.x1 - 0.6, MM.BED.z1, C.bed)
for x = MM.BED.x0 + 0.8, MM.BED.x1 - 1, 1.4 do
	for z = MM.BED.z0 + 0.8, MM.BED.z1 - 0.5, 1.4 do site.circle(x, z, 0.55, if (x + z) % 3 < 1.5 then C.flowers else "#b9a6d6") end
end
site.rect(MM.HEDGE.x0, MM.HEDGE.z - 1.2, MM.HEDGE.x1, MM.HEDGE.z + 1.2, C.hedge)
-- the building and its roof (from above: the ridge front to back)
site.rect(wx(-MM.W / 2) - MM.EAVE, wz(MM.D) - MM.RAKE, wx(MM.W / 2) + MM.EAVE, wz(0) + MM.RAKE, C.roof)
site.line({ { wx(0), wz(MM.D) - MM.RAKE }, { wx(0), wz(0) + MM.RAKE } }, "#3a3935", 1.5)
site.text(wx(0), wz(MM.D / 2) - 3, "MAPLE MARKET", 12, 'font-weight="700" fill="#ffffff" stroke="none"')
site.text(wx(0), wz(MM.D / 2) + 2, "WESTBRIDGE", 9, 'font-weight="700" fill="#ffffff" stroke="none" letter-spacing="1.5"')
site.text(wx(0), wz(MM.D / 2) + 7, "30 x 24, one storey", 9, 'fill="#eeeeee" stroke="none"')
-- the awning over the front, the porch roof
site.rect(wx(MM.AWNING.x0), wz(0), wx(MM.AWNING.x1), wz(0) + MM.AWNING.depth, C.green, 'fill-opacity="0.85"')
for x = MM.AWNING.x0, MM.AWNING.x1 - 1.2, 2.4 do site.rect(wx(x), wz(0), wx(x + 1.2), wz(0) + MM.AWNING.depth, C.cream) end
site.rect(MM.PORCH.x0 - 0.6, MM.PORCH.z0, MM.PORCH.x1, MM.PORCH.z1, "#7a776f", 'fill-opacity="0.55"')
site.text(-250, -1076, "porch", 10, 'font-weight="700"')
-- produce stands, chalkboard, benches, bike rack, bins, drop spot
for _, st in MM.STANDS do site.rect(wx(st[1]), wz(MM.STAND_LZ[1]), wx(st[2]), wz(MM.STAND_LZ[2]), C.wood) end
site.rect(MM.CHALK.x - 1, MM.CHALK.z - 0.5, MM.CHALK.x + 1, MM.CHALK.z + 0.5, "#2a2e2c")
for _, b in MM.BENCHES do site.rect(b[1] - 0.6, b[2] - 2.4, b[1] + 0.6, b[2] + 2.4, "#6b4a2e") end
site.rect(MM.BIKE.x - 0.2, MM.BIKE.z - 1.3, MM.BIKE.x + 0.2, MM.BIKE.z + 1.3, "#555")
site.rect(MM.BIKE.x + 1.8, MM.BIKE.z - 1.3, MM.BIKE.x + 2.2, MM.BIKE.z + 1.3, "#555")
site.rect(MM.DROP.x0, MM.DROP.z0, MM.DROP.x1, MM.DROP.z1, "none", 'stroke="#e08a2c" stroke-width="2" stroke-dasharray="4 3"')
for _, b in MM.BINS do site.rect(b[1] - 0.9, b[2] - 1.0, b[1] + 0.9, b[2] + 1.0, C.bin) end
site.line({ { MM.SCREEN.x, MM.SCREEN.z0 }, { MM.SCREEN.x, MM.SCREEN.z1 } }, C.cedar, 3)
site.line({ { MM.NORTH_SCREEN.x0, MM.NORTH_SCREEN.z }, { MM.NORTH_SCREEN.x1, MM.NORTH_SCREEN.z } }, C.cedar, 3)
for _, t in MM.TREES do
	site.circle(t[2], t[3], 5.5, C.tree, 'fill-opacity="0.78" stroke="#24401d" stroke-width="1"')
	site.circle(t[2], t[3], 0.6, "#4a3424")
end
for _, l in MM.LIGHTS_OUT do site.circle(l[2], l[3], 0.9, C.lamp, 'stroke="#222" stroke-width="1"') end
emit("</g>")
frameBox(20, TOP + 26, sw, sh, "The site (from above)")

-- 2. The floor plan: lx -24..26, lz -10..26 at 11 px a stud, the front at the bottom
local PU0, PU1, PV0, PV1, PS = -24, 26, -14, 26, 10
local fx = 20 + sw + 40
local plan = panel(fx, TOP + 26, PU0, PV0, PS, true, PV1)
local pw, ph = (PU1 - PU0) * PS, (PV1 - PV0) * PS
emit(string.format('<clipPath id="planClip"><rect x="%d" y="%d" width="%d" height="%d"/></clipPath><g clip-path="url(#planClip)">', fx, TOP + 26, pw, ph))
plan.rect(PU0, PV0, PU1, PV1, C.grass)
local FD = MM.FORECOURT.z1 - MM.FORECOURT.z0 -- the forecourt's depth (lz 0 to -FD)
plan.rect(PU0, PV0, PU1, -FD, C.walk) -- (the sidewalk, cut short)
plan.rect(MM.FORECOURT.x0 - MM.X, -FD, MM.FORECOURT.x1 - MM.X, 0, C.pavers)
plan.rect(-23, 0, -15, 20, C.deck)
plan.rect(15, 0, 25, 24, C.pavers)
plan.text(-19, 14, "porch", 12, 'font-weight="700"')
plan.text(-19, 7.5, "2 benches", 10)
plan.text(-19, 5.5, "facing the park", 10)
plan.text(19.5, 11.5, "side yard", 11, 'font-weight="700"')
plan.line({ { MM.NORTH_SCREEN.x0 - MM.X, MM.Z - MM.NORTH_SCREEN.z }, { MM.NORTH_SCREEN.x1 - MM.X, MM.Z - MM.NORTH_SCREEN.z } }, C.cedar, 4)
plan.text(20, 22.7, "cedar screen", 9, 'fill="#6b4a2e"')
plan.text(0, -FD - 2, "Market Street's sidewalk", 11)
plan.text(0, -2.3, "forecourt, 10 deep: the stands 5 clear of the glass", 10)
-- inside
plan.rect(IN.x0, IN.z0, IN.x1, IN.z1, C.floor)
-- walls with their openings
local function wall(a0, b0, a1, b1) plan.rect(a0, b0, a1, b1, "#4a4a4a") end
local hw, d, t = MM.W / 2, MM.D, MM.WALL
wall(-hw, 0, MM.DOOR[1], t) wall(MM.DOOR[2], 0, hw, t) -- front, the door's gap
wall(-hw, d - t, hw, d) -- back
wall(-hw, t, -hw + t, d - t) -- west
wall(hw - t, t, hw, MM.SIDEDOOR[1]) wall(hw - t, MM.SIDEDOOR[2], hw, d - t) -- east, the side door's gap
for _, p in MM.PANES do plan.rect(p[1], 0.15, p[2], t - 0.15, C.glass) end
plan.rect(-hw + 0.15, MM.WESTWIN[1], -hw + t - 0.15, MM.WESTWIN[2], C.glass)
-- fixtures
local function fixture(r, fill, label, size)
	plan.rect(r.x0, r.z0, r.x1, r.z1, fill, 'stroke="#555" stroke-width="1"')
	if label then plan.text((r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2, label, size or 10, 'stroke="none"') end
end
fixture(MM.COUNTER, C.counter)
plan.text(-8.05, 9.2, "counter", 10, string.format('fill="#ffffff" stroke="none" transform="rotate(-90 %.1f %.1f)"', plan.x(-8.05), plan.y(9.2)))
-- where orders are picked up (Gameplay's Neighborhood Orders): in front of the counter, clear of the aisle
plan.rect(-6.3, 7.7, -3.3, 10.7, "none", 'stroke="#e08a2c" stroke-width="1.6" stroke-dasharray="3 2"')
plan.text(-4.8, 9.2, "orders", 8.5, string.format('fill="#b0621a" stroke="none" transform="rotate(-90 %.1f %.1f)"', plan.x(-4.8), plan.y(9.2)))
fixture(MM.COOLERS, C.cooler, "two drinks coolers")
fixture(MM.BAKERY, "#c9a27a")
plan.text(-10.3, 22.3, "bakery racks", 10, 'stroke="none"')
fixture(MM.WALLSHELF, C.fixture)
plan.text(13.3, 8.5, "shelves", 10, string.format('stroke="none" transform="rotate(-90 %.1f %.1f)"', plan.x(13.3), plan.y(8.5)))
fixture(MM.GONDOLA, C.fixture)
plan.text(4.1, 10, "shelves", 10, string.format('stroke="none" transform="rotate(-90 %.1f %.1f)"', plan.x(4.1), plan.y(10)))
plan.text(-11.8, 9.2, "Ms. Pham", 9, string.format('transform="rotate(-90 %.1f %.1f)"', plan.x(-12.4), plan.y(9.2)))
-- the nine box places and the player's spots
for i, b in MM.BOXES do
	plan.rect(b[1] - 0.5, b[2] - 0.5, b[1] + 0.5, b[2] + 0.5, C.box, 'stroke="#7a4a12" stroke-width="0.8"')
	plan.text(b[1], b[2], tostring(i), 8, 'font-weight="700" fill="#ffffff" stroke="none"')
end
for _, l in MM.LIGHTS_IN do plan.circle(l[1], l[2], 0.55, C.lamp, 'stroke="#222" stroke-width="1"') end
-- the produce stands and the clear widths
for _, st in MM.STANDS do plan.rect(st[1], MM.STAND_LZ[1], st[2], MM.STAND_LZ[2], C.wood, 'stroke="#5b4026" stroke-width="1"') end
plan.text(-8.75, -6.3, "produce", 9, 'fill="#ffffff" stroke="none"')
plan.text(8.75, -6.3, "produce", 9, 'fill="#ffffff" stroke="none"')
plan.rect(MM.CHALK.x - MM.X - 1, MM.Z - MM.CHALK.z - 0.5, MM.CHALK.x - MM.X + 1, MM.Z - MM.CHALK.z + 0.5, "#2a2e2c")
plan.rect(MM.BED.x0 - MM.X, MM.Z - MM.BED.z1, MM.BED.x1 - MM.X, MM.Z - MM.BED.z0, C.sandstone)
plan.rect(MM.BED.x0 - MM.X + 0.6, MM.Z - MM.BED.z1 + 0.6, MM.BED.x1 - MM.X, MM.Z - MM.BED.z0 - 0.6, C.bed)
local function dim(a, b, label, vertical)
	local col = "#b0306a"
	if vertical then
		plan.line({ { a[1], a[2] }, { b[1], b[2] } }, col, 1.2, 'stroke-dasharray="3 2"')
	else
		plan.line({ { a[1], a[2] }, { b[1], b[2] } }, col, 1.2, 'stroke-dasharray="3 2"')
	end
	plan.text((a[1] + b[1]) / 2, (a[2] + b[2]) / 2, label, 9.5, string.format('fill="%s" font-weight="700"', col))
end
dim({ MM.COUNTER.x1, 16.5 }, { MM.GONDOLA.x0, 16.5 }, f1(MM.GONDOLA.x0 - MM.COUNTER.x1))
dim({ MM.GONDOLA.x1, 3.5 }, { MM.WALLSHELF.x0, 3.5 }, f1(MM.WALLSHELF.x0 - MM.GONDOLA.x1))
dim({ 4.1, MM.GONDOLA.z1 }, { 4.1, MM.COOLERS.z0 }, f1(MM.COOLERS.z0 - MM.GONDOLA.z1), true)
dim({ -12, MM.COUNTER.z1 }, { -12, MM.BAKERY.z0 }, f1(MM.BAKERY.z0 - MM.COUNTER.z1), true)
plan.text(0, 2.0, "door 6 wide", 9.5, 'font-weight="700"')
plan.text(18.2, 18.2, "side door", 9.5)
plan.rect(MM.DROP.x0 - MM.X, MM.Z - MM.DROP.z1, MM.DROP.x1 - MM.X, MM.Z - MM.DROP.z0, "none", 'stroke="#e08a2c" stroke-width="2" stroke-dasharray="4 3"')
plan.text(20.5, 15, "boxes", 9.5)
for _, b in MM.BINS do plan.rect(b[1] - MM.X - 0.9, MM.Z - b[2] - 1.0, b[1] - MM.X + 0.9, MM.Z - b[2] + 1.0, C.bin) end
local bl = MM.Z - MM.BIKE.z
plan.rect(MM.BIKE.x - MM.X - 0.2, bl - 1.3, MM.BIKE.x - MM.X + 2.2, bl + 1.3, "none", 'stroke="#555" stroke-width="2"')
plan.text(MM.BIKE.x - MM.X + 1, bl + 2.2, "bikes", 9)
for _, b in MM.BENCHES do plan.rect(b[1] - MM.X - 0.6, MM.Z - b[2] - 2.4, b[1] - MM.X + 0.6, MM.Z - b[2] + 2.4, "#6b4a2e") end
plan.circle(-19, MM.Z + 1076, 0.55, C.lamp, 'stroke="#222" stroke-width="1"')
plan.text(0, 24.9, string.format("open floor %.0f square studs; every way 5 or wider; the nine box places numbered", floor - fixtures), 10, 'font-style="italic"')
emit("</g>")
frameBox(fx, TOP + 26, pw, ph, "Inside: the floor plan (front at the bottom)")

-- 3. The front, from Market Street: world x -268..-202, height -1..25 at 12 px a stud
local EX0, EX1, EY0, EY1, ES = -274, -202, -1, 25.5, 12
local ey = TOP + 26 + math.max(sh, ph) + 50
local ex = math.floor((W - (EX1 - EX0) * ES) / 2)
local el = panel(ex, ey, EX0, EY0, ES, true, EY1)
local ew, eh = (EX1 - EX0) * ES, (EY1 - EY0) * ES
el.rect(EX0, EY0, EX1, EY1, C.sky)
el.rect(EX0, EY0, EX1, 0, C.grass)
el.rect(EX0, 0, EX1, MM.FLOOR, C.pavers)
local F = MM.FLOOR
local x0, x1 = wx(-MM.W / 2), wx(MM.W / 2)
local top = F + MM.WALLTOP
local ridge = top + MM.W / 2 * math.tan(math.rad(MM.PITCH))
-- the west porch, end on: the shed roof and the front column
el.poly({ { x0, top - 3.6 }, { MM.PORCH.x0 - 0.6, top - 5.0 }, { MM.PORCH.x0 - 0.6, top - 5.6 }, { x0, top - 4.2 } }, C.roof)
el.rect(MM.PORCH.x0 + 0.1, F, MM.PORCH.x0 + 0.9, top - 5.3, C.cream, 'stroke="#c9c0a6" stroke-width="0.8"')
el.rect(MM.PORCH.x0, F, MM.PORCH.x0 + 1.0, F + 1.0, C.cream, 'stroke="#c9c0a6" stroke-width="0.8"')
el.rect(MM.PORCH.x0 - 0.2, top - 5.6, x0, top - 5.0, C.cream)
-- the walls: sage lap siding
el.rect(x0, F, x1, top, C.sage)
for y = F + 0.6, top - 0.2, 0.6 do el.line({ { x0, y }, { x1, y } }, "#7f9a6c", 0.8) end
-- the gable, its trim and the roof's rakes
el.poly({ { x0, top }, { wx(0), ridge }, { x1, top } }, C.sage)
for y = top + 0.6, ridge - 0.4, 0.6 do
	local half = (ridge - y) / math.tan(math.rad(MM.PITCH))
	el.line({ { wx(0) - half, y }, { wx(0) + half, y } }, "#7f9a6c", 0.8)
end
local rx = MM.RAKE / math.cos(math.rad(MM.PITCH))
el.poly({ { x0 - MM.EAVE, top - MM.EAVE * math.tan(math.rad(MM.PITCH)) }, { wx(0), ridge + 0.1 }, { wx(0), ridge + 0.95 }, { x0 - MM.EAVE - 0.4, top - MM.EAVE * math.tan(math.rad(MM.PITCH)) + 0.85 } }, C.roof)
el.poly({ { x1 + MM.EAVE, top - MM.EAVE * math.tan(math.rad(MM.PITCH)) }, { wx(0), ridge + 0.1 }, { wx(0), ridge + 0.95 }, { x1 + MM.EAVE + 0.4, top - MM.EAVE * math.tan(math.rad(MM.PITCH)) + 0.85 } }, C.roof)
el.line({ { x0 - MM.EAVE + 0.3, top - MM.EAVE * math.tan(math.rad(MM.PITCH)) + 0.1 }, { wx(0), ridge } , { x1 + MM.EAVE - 0.3, top - MM.EAVE * math.tan(math.rad(MM.PITCH)) + 0.1 } }, C.cream, 3)
el.rect(x0 - 0.3, top - 0.4, x1 + 0.3, top + 0.4, C.cream) -- the gable band
el.rect(wx(-2.2), top + 2.2, wx(2.2), top + 5.6, C.cream) -- the gable window
el.rect(wx(-1.8), top + 2.6, wx(1.8), top + 5.2, C.glassDark)
el.line({ { wx(0), top + 2.6 }, { wx(0), top + 5.2 } }, C.cream, 2)
_ = rx
-- corner boards
el.rect(x0, F, x0 + 0.8, top, C.cream)
el.rect(x1 - 0.8, F, x1, top, C.cream)
-- the windows and the door
for _, p in MM.PANES do
	el.rect(wx(p[1]) - 0.3, F + MM.SILL - 0.4, wx(p[2]) + 0.3, F + MM.HEAD + 0.3, C.cream)
	el.rect(wx(p[1]), F + MM.SILL, wx(p[2]), F + MM.HEAD, C.glass)
	el.poly({ { wx(p[1]) + 0.6, F + MM.HEAD - 0.4 }, { wx(p[1]) + 2.0, F + MM.HEAD - 0.4 }, { wx(p[1]) + 0.6, F + MM.SILL + 3.5 } }, "#c8d7df", 'fill-opacity="0.7"')
end
el.rect(wx(MM.DOOR[1]) - 0.35, F, wx(MM.DOOR[2]) + 0.35, F + MM.DOOR[3] + 0.35, C.cream)
el.rect(wx(MM.DOOR[1]), F, wx(MM.DOOR[2]), F + MM.DOOR[3], C.glassDark)
el.rect(wx(-0.12), F, wx(0.12), F + MM.DOOR[3], C.cream)
for _, s in { -1, 1 } do el.rect(wx(s * 1.0) - 0.6, F + 3.6, wx(s * 1.0) + 0.6, F + 3.85, "#c9cdd0") end
-- the striped awning, seen from the front: the valance and the stripes above it
local ay1, ay0 = F + MM.AWNING.y, F + MM.AWNING.y - MM.AWNING.drop
local i = 0
for x = MM.AWNING.x0, MM.AWNING.x1 - 0.01, 1.2 do
	el.rect(wx(x), ay0, wx(math.min(x + 1.2, MM.AWNING.x1)), ay1, if i % 2 == 0 then C.green else C.cream)
	el.circle(wx(x + 0.6), ay0, 0.6, if i % 2 == 0 then C.green else C.cream)
	i += 1
end
el.rect(wx(MM.AWNING.x0), ay1 - 0.15, wx(MM.AWNING.x1), ay1 + 0.15, "#2c4a31")
-- the sign: a cream board in a green frame, green letters
el.rect(wx(-MM.SIGN.w / 2) - 0.3, F + MM.SIGN.y0 - 0.3, wx(MM.SIGN.w / 2) + 0.3, F + MM.SIGN.y1 + 0.3, C.green)
el.rect(wx(-MM.SIGN.w / 2), F + MM.SIGN.y0, wx(MM.SIGN.w / 2), F + MM.SIGN.y1, C.cream)
el.text(wx(0), F + MM.SIGN.y0 + 1.72, MM.SIGN.text, 21, string.format('font-family="Georgia, Times New Roman, serif" font-weight="700" fill="%s" stroke="none" letter-spacing="2"', C.green))
el.text(wx(0), F + MM.SIGN.y0 + 0.42, MM.SIGN.sub, 8.5, string.format('font-family="Georgia, serif" font-weight="700" fill="%s" stroke="none" letter-spacing="4"', C.green))
-- the produce stands, crates on two tiers
local crate = { "#c0392b", "#e67e22", "#5d8c3a", "#e8c547" }
for k, st in MM.STANDS do
	el.rect(wx(st[1]), F, wx(st[2]), F + 1.6, C.wood, 'stroke="#5b4026" stroke-width="1"')
	local n = math.floor((st[2] - st[1]) / 2.2)
	for j = 0, n - 1 do
		local cx = st[1] + (st[2] - st[1]) * (j + 0.5) / n
		el.rect(wx(cx) - 0.9, F + 1.6, wx(cx) + 0.9, F + 2.3, "#a57a50")
		el.rect(wx(cx) - 0.8, F + 2.2, wx(cx) + 0.8, F + 2.6, crate[(j + k) % 4 + 1])
	end
end
-- the chalkboard, the bed, the bike rack, the bins and their screen (beyond, on the east)
el.poly({ { MM.CHALK.x - 1.0, F }, { MM.CHALK.x, F + 3.5 }, { MM.CHALK.x + 1.0, F } }, "#7a5436")
el.rect(MM.CHALK.x - 0.7, F + 0.6, MM.CHALK.x + 0.7, F + 2.9, "#2a2e2c")
el.rect(MM.BED.x0, 0, MM.BED.x1, F + 0.8, C.sandstone)
for x = MM.BED.x0 + 0.6, MM.BED.x1 - 0.6, 0.9 do el.circle(x, F + 1.2 + (x % 1.7) * 0.25, 0.55, if math.floor(x * 1.3) % 2 == 0 then C.flowers else "#b9a6d6") end
for _, dx in { 0, 2 } do el.line({ { MM.BIKE.x + dx, F }, { MM.BIKE.x + dx, F + 2.5 }, { MM.BIKE.x + dx + 0.2, F + 2.7 } }, "#555", 3) end
el.rect(-206.3, F, -205.7, F + 5.6, C.cedar)
for k, b in MM.BINS do
	el.rect(b[1] - 0.95 + (k - 2) * 1.1, F, b[1] + 0.95 + (k - 2) * 1.1, F + 3.4, if k == 3 then "#2f5d8a" else C.bin, 'stroke="#111" stroke-width="0.6"')
end
-- the porch light and a tree beside the bed
el.circle(MM.PORCH.x0 + 3, top - 4.4, 0.4, C.lamp, 'stroke="#222" stroke-width="0.6"')
el.rect(-267.3, 0, -266.7, 7, "#5a4030")
el.circle(-267, 11, 5.5, C.tree, 'fill-opacity="0.85" stroke="#24401d" stroke-width="1"')
-- heights
el.line({ { -204, F }, { -204, top } }, "#b0306a", 1.2)
el.text(-203.2, (F + top) / 2, f1(MM.WALLTOP), 10, 'font-weight="700" fill="#b0306a"')
el.line({ { -258, F + 15 }, { -258, ridge } }, "#b0306a", 1.0, 'stroke-dasharray="3 2"')
el.line({ { -259, ridge }, { wx(0), ridge } }, "#b0306a", 0.8, 'stroke-dasharray="2 3"')
el.text(-258, ridge + 0.8, f1(ridge - F) .. " to the ridge", 10, 'font-weight="700" fill="#b0306a"')
frameBox(ex, ey, ew, eh, "The front, from Market Street")

-- title and notes
local H = ey + eh + 86
local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#ffffff"/>', W, H, W, H, W, H)
local title = string.format('<text x="20" y="28" font-size="20" font-weight="700">%s</text><text x="20" y="48" font-size="12.5" fill="#444">%s</text>',
	"44. Maple Market Westbridge, the corner shop: proposed (World Development, 2026-12-28)",
	esc("The first Maple Market's sign, striped awning and produce out front, on a one-storey building shaped like Willow Crescent's homes, with a porch facing the park."))
local notes = {
	"Everything is level with the sidewalk: forecourt, porch and floor, no step. The produce stands stand 5 clear of the glass, so the four front panes can be washed.",
	"Reused: the first shop's sign style, awning, produce stands, crates, chalkboard, shelves and bakery racks; the Travel Center's drinks coolers and till; Westbridge's bench.",
	string.format("%d lights (%d inside, the porch, the side door), none casting shadows. Not measured yet: the triangles, at World's next Studio turn.", lights, #MM.LIGHTS_IN),
}
local nt = {}
for k, n in notes do table.insert(nt, string.format('<text x="20" y="%d" font-size="12.5" fill="#333">%s</text>', ey + eh + 22 + (k - 1) * 19, esc(n))) end
local path = "docs/world/westbridge/44-maple-market-westbridge.svg"
fs.writeFile(path, head .. title .. table.concat(out, "\n") .. table.concat(nt, "") .. "</svg>")
print(path, W .. "x" .. H)
