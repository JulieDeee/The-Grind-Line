--!nocheck
-- Maple Market Westbridge's design: the one source the plan (tools/westbridge-plan/maple-market-westbridge.luau,
-- its checks and picture) and the builder (MapleMarketWestbridge.luau) both read, so what's built is what was
-- agreed (docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md section 2). Plain Luau, no Roblox types: it runs in Lune
-- and in ServerStorage.WestbridgeKit. World x, z in studs, north is -Z; the shop's own frame is lx (across the
-- front, west to east: x = MM.X + lx) and lz (into the shop from the front wall's outer face: z = MM.Z - lz).
local WC = if typeof(script) == "Instance" then require(script.Parent.WillowCrescent) else require("./WillowCrescent")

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
-- (Julie, 2026-12-28, "yes to all": the walls in the ceiling's warmer white, one value; they were 246, 240, 226)
MM.FINISH = { walls = "SmoothPlastic, warm white 250,238,218", floor = "Marble 232,226,212 (the first shop's)" }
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
-- (Interior Design's props list, 2026-12-28) plain white shelving with true-size stock in place of GroceryShelf,
-- whose jars are built in and read twice real size: the east wall's 6.4 high with 5 levels, the gondola double
-- sided round its spine at lx 4.1, 5.0 high with 4 levels a side, low enough to see across the shop
MM.WALLSHELF = { x0 = 12.3, x1 = 14.3, z0 = 2, z1 = 15, h = 6.4, levels = 5 } -- shelves along the east wall
MM.GONDOLA = { x0 = 2, x1 = 6.2, z0 = 6, z1 = 14, spine = 4.1, h = 5.0, levels = 4 } -- the middle shelves
-- The stock on each level, from the floor up: the generated rows (MapleMarketWestbridge.NEW_ASSETS)
-- (the bottles' generation was refused by moderation, 2026-12-28: packs and tins on the bottom shelf instead)
MM.STOCK = {
	wall = { { "GroceryPackRow", "GroceryTinRow" }, { "GroceryTinRow" }, { "GroceryJarRow", "GroceryPackRow" }, { "GroceryPackRow" }, { "GroceryCerealRow" } },
	gondola = { { "GroceryTinRow", "GroceryPackRow" }, { "GroceryTinRow" }, { "GroceryJarRow" }, { "GroceryCerealRow" } },
}
MM.BOX_GAP = 1.2 -- the gap each box place keeps clear on its level
-- The nine places for a box (Gameplay's Stock the Shelves), where the player stands for each, and the level of
-- the shelf it goes on (World, 2026-12-28: so each gap costs one row; the east wall's tops 1.6 and 2.7 above
-- the floor, the gondola's 1.5 and 2.6, the bakery rack's 3.2)
MM.BOXES = {
	{ 13.3, 4, 10.8, 4, 3 }, { 13.3, 7, 10.8, 7, 2 }, { 13.3, 10, 10.8, 10, 3 }, { 13.3, 13, 10.8, 13, 2 },
	{ 2.5, 8.5, 0.0, 8.5, 3 }, { 2.5, 11.5, 0.0, 11.5, 2 }, { 5.7, 8.5, 8.2, 8.5, 3 }, { 5.7, 11.5, 8.2, 11.5, 2 },
	{ -6.2, 22.3, -6.2, 19.5, 3 },
}
-- The walls (Interior Design's props list): flat pieces only behind the counter (Ms. Pham's walk is 5.0)
MM.SPECIALS = { z0 = 11.0, z1 = 14.0, y0 = 4.4, h = 2.2, title = "TODAY'S SPECIALS",
	lines = { "Fresh bread every morning", "Local apples and greens", "Cold drinks at the back" } } -- no prices (Gameplay's)
MM.PRINT = { kind = "NaturalRetreatBotanicalPrint", z0 = 16.5, z1 = 19.5, y0 = 4.6 } -- the offices' print
MM.BACK_SIGNS = { { "BAKERY", -9.0, 6.0, 7.2 }, { "DRINKS", 7.0, 7.0, 7.8 } } -- text, middle lx, wide, bottom (1.3 high)
-- the gondola's end toward the door, dressed as the counter, with the shop's name at eye height (Interior Design)
MM.END_SIGN = { text = "MAPLE MARKET", w = 3.0, h = 1.0, y = 4.0 } -- y: its middle above the floor
MM.BACK_STAND = { x0 = -4.5, x1 = -0.5, z0 = 21.5, z1 = 23.3, h = 2.8, crates = 4 } -- two steps, the first shop's crates
MM.LIGHTS_IN = { { -6, 6 }, { 8, 6 }, { -6, 17 }, { 8, 17 } } -- ceiling lights, no shadows
-- Two new pieces (Interior Design's ideas, Julie's yes 2026-12-28), made with Studio's generator (NEW_ASSETS):
-- the community notice board flat on the west wall's front stretch, left of the door as you come in, facing it
-- (the front wall is glass and the door, so it's the nearest wall at reading height); the run club's card pinned
-- on it, with the club's own banner art (the event's picture, already in the game: nothing uploaded).
MM.NOTICE = { z0 = 1.0, z1 = 3.8, y0 = 3.6, h = 2.1, card = { image = "rbxassetid://98036991062078", w = 0.75, h = 0.95, dz = 0.7, dy = 0.2 } }
-- The flower bucket stand just past the counter's back end, in its line, facing the aisle (+x): the till, the
-- orders spot in front of the counter (Gameplay's) and the aisle to the middle shelves stay as they are; the way
-- behind the counter keeps 5.3 (it was 8.6)
MM.FLOWERS = { x0 = -8.85, x1 = -7.25, z0 = 13.1, z1 = 16.0, h = 3.2 }
MM.LIGHTS_OUT = { { "porch", -250, -1076 }, { "side door", -215.6, -1080.8 } } -- the side door's on its Market Street side
-- The path's west end: where it meets the crescent's sidewalk (its outer back edge), found as the plan does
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
do
	local zp = (MM.PATH.z0 + MM.PATH.z1) / 2
	for x = -300, MM.PATH.x1, 0.1 do
		if toOuter({ x, zp }) < 0.3 then MM.PATH.x0 = x end
	end
end
MM.toOuter = toOuter

return MM
