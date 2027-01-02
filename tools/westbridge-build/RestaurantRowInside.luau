--!nocheck
-- Restaurant Row's insides (site 17): Interior Design's plan of the four places, built as drawn (picture 51,
-- docs/world/westbridge/51-restaurant-row-interiors.svg; docs/world/RESTAURANT_ROW_INTERIORS.md; its script
-- tools/westbridge-plan/restaurant-row-interiors.luau, whose rects are copied here as AT and WALLS and checked against it
-- by tests/restaurantrow-inside.luau). RestaurantRow.luau's Inside section (Executive Development, 2027-01-01: "write the
-- Inside builder from picture 51 and RESTAURANT_ROW_INTERIORS.md"), after the Shell:
--   require(kit.RestaurantRow).build("Inside")
-- Each place gets one model Inside: Walls, Floors, Guests, Front, Kitchen and Washroom.
--   Guests: what the wiping jobs clean, by the names Gameplay's docs/gameplay/RESTAURANT_ROW_NAMES.md asks for (Table,
--     Chair, Stool, Counter, Bar, Display), each directly in it and holding nothing but itself: a counter's top is the
--     top of its box, so the tills, the espresso machine, the cases, the taps and the grill's glass guard stand outside
--     it, in Front. Chairs and stools walk-through. Nothing solid over a seat or a table under 5 studs up: the pendants
--     are walk-through too, and hang 5 or more over the tables.
--   Lights: within the plan's counts (8, 10, 12 with the oven's, 12), none casting shadows.
--   No Metal (it reads brass on phones), no Fabric, no inside glass named Glass or TransomGlass.
--   Washroom doors work (DoorService) and swing out into the room they open from; one wide open stall, no stall door,
--     with the Travel Center's unseen guards and camera zone (Julie, 2026-12-25). Staff doorways are open under a header
--     at the back doors' 8.4; the cold rooms have strip curtains. Counter flaps are shut half doors: nobody's work is
--     behind the counters.
--   Shelving, racks and the tall kitchen pieces stand in unseen guards (The Copper Spoon's ClimbGuard, QA 2026-12-31),
--     so nothing is a ladder and nobody gets up under the ceiling.
--   The home catalogue's pieces (the nook's soft chairs and side table, the prints) are PropService placeholders, fitted
--     when the server starts. The library's pieces are centred in their places and scaled down, never up, to fit them.
--   The pizza oven's place stays empty (a PiecePlace), as its pictures wait for Julie's yes.
-- Grind Line Test ONLY; runs inside the kit clone (README.md).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local K = require(script.Parent.CPKit)
local Hospitality = require(script.Parent.Hospitality)

local Inside = {}
local V, rgb = WB.V, WB.rgb
local M = Enum.Material
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local FLOOR, CEIL = 0.8, 12.0 -- the floor's top and the ground floor's ceiling (the Shell's)
local DOOR_TOP = FLOOR + 7.6 -- 8.4, as the back doors
local N, S, E, W = V(0, 0, -1), V(0, 0, 1), V(1, 0, 0), V(-1, 0, 0)
local FACE = { N = N, S = S, E = E, W = W }

----------------------------------------------------------------------------------------------------
-- The plan (Interior Design's rects, { x0, z0, x1, z1 }; a piece with no id in the plan is keyed by the id before it
-- and "+")
----------------------------------------------------------------------------------------------------
local AT = {
	-- Fountain Coffee
	F1 = { 50.495, -902.505, 53.505, -899.495 }, ["F1+"] = { 48.5, -904, 55.5, -897.65 },
	F2 = { 57.495, -902.505, 60.505, -899.495 }, ["F2+"] = { 55.5, -904, 62.5, -897.65 },
	F3 = { 64.495, -902.505, 67.505, -899.495 }, ["F3+"] = { 62.5, -904, 69.5, -897.65 },
	F4 = { 50.9, -891.5, 62.0, -889.0 }, F5 = { 51.2, -891.5, 55.7, -889.0 }, F6 = { 56.3, -890.4, 57.4, -889.4 },
	F7 = { 57.8, -891.4, 60.6, -889.1 }, F8 = { 50.6, -891.5, 50.9, -881.15 }, F9 = { 62.0, -891.5, 62.3, -886.7 },
	F10 = { 62.0, -886.7, 62.3, -883.7 }, ["F10+"] = { 62.0, -883.7, 62.3, -881.15 }, F11 = { 56.0, -883.2, 62.0, -881.15 },
	F12 = { 53.0, -881.3, 61.0, -881.15 }, F13 = { 41.0, -885.05, 44.4, -881.15 }, F14 = { 44.4, -885.05, 47.2, -881.15 },
	F15 = { 47.2, -885.05, 50.6, -881.15 }, F16 = { 44.3, -881.3, 47.3, -881.15 }, F17 = { 41.0, -880.85, 49.8, -878.55 },
	F18 = { 41.0, -874.3, 49.8, -873.0 }, F19 = { 56.0, -880.85, 57.85, -873.0 }, F20 = { 66.6, -875.8, 69.5, -873.0 },
	F21 = { 58.15, -879.6, 60.3, -876.6 },
	-- Buttercup Bakery
	B1 = { 70.5, -904, 86.0, -902.5 }, B2 = { 94.0, -904, 109.5, -902.5 }, B3 = { 70.5, -896.5, 75.5, -894.0 },
	B4 = { 75.5, -896.5, 80.0, -894.0 }, B5 = { 80.0, -896.5, 85.0, -894.0 }, B6 = { 85.0, -896.5, 89.5, -894.0 },
	B7 = { 89.5, -896.5, 94.5, -894.0 }, B8 = { 94.5, -896.5, 101.0, -894.0 }, B9 = { 101.0, -896.5, 104.0, -894.0 },
	B10 = { 104.0, -896.5, 109.5, -894.0 }, B11 = { 70.5, -883.65, 75.0, -879.15 }, B12 = { 75.0, -882.15, 81.0, -879.15 },
	B13 = { 81.0, -882.15, 84.6, -879.15 }, B14 = { 91.6, -880.6, 92.9, -879.15 }, B15 = { 106.6, -882.15, 109.5, -879.15 },
	B16 = { 99.0, -888.7, 101.6, -886.2 }, B17 = { 79.5, -888.7, 91.0, -886.2 }, B18 = { 91.0, -888.7, 99.0, -886.2 },
	B19 = { 101.6, -888.7, 103.2, -886.45 }, B20 = { 70.5, -878.85, 72.0, -873 }, B21 = { 72.0, -878.85, 79.7, -877.05 },
	B22 = { 99.35, -878.85, 100.85, -873 }, B23 = { 106.6, -875.6, 109.5, -873 }, B24 = { 107.4, -878.8, 109.5, -875.9 },
	-- Piazza Kitchen
	P1 = { 110.5, -904, 126.3, -902 }, P2 = { 133.7, -904, 149.5, -902 },
	P3 = { 110.5, -902, 115.0, -899.5 }, ["P3+"] = { 110.5, -899.5, 115.0, -897.0 },
	P4 = { 115.0, -902, 119.5, -899.5 }, ["P4+"] = { 115.0, -899.5, 119.5, -897.0 },
	P5 = { 119.5, -902, 124.0, -899.5 }, ["P5+"] = { 119.5, -899.5, 124.0, -897.0 },
	P6 = { 136.0, -902, 140.5, -899.5 }, ["P6+"] = { 136.0, -899.5, 140.5, -897.0 },
	P7 = { 140.5, -902, 145.0, -899.5 }, ["P7+"] = { 140.5, -899.5, 145.0, -897.0 },
	P8 = { 145.0, -902, 149.5, -899.5 }, ["P8+"] = { 145.0, -899.5, 149.5, -897.0 },
	P9 = { 111.0, -899.0, 111.1, -898.9 }, P10 = { 111.2, -901.0, 111.3, -900.9 }, P11 = { 110.5, -897.0, 111.5, -886.0 },
	P12 = { 110.5, -886.0, 117.0, -883.5 }, P13 = { 117.0, -886.0, 120.0, -883.5 }, ["P13+"] = { 120.0, -886.0, 139.85, -883.5 },
	P14 = { 121.0, -888.0, 139.0, -886.0 }, P15 = { 124.0, -885.0, 136.0, -884.5 }, P16 = { 123.5, -879.15, 129.5, -873.0 },
	P17 = { 110.5, -878.5, 116.5, -873.0 }, P18 = { 116.5, -876.0, 120.5, -873.0 }, P19 = { 120.5, -876.0, 123.5, -873.0 },
	P20 = { 135.6, -883.5, 139.85, -881.2 }, P21 = { 138.3, -881.2, 139.85, -873.0 }, P22 = { 145.5, -878.9, 149.5, -873.0 },
	P23 = { 140.15, -875.1, 145.4, -873.0 },
	P24 = { 149.35, -895.0, 149.5, -892.0 }, P25 = { 149.35, -890.3, 149.5, -887.3 },
	-- WB Grill
	G1 = { 150.5, -904, 155.0, -902.0 }, G2 = { 150.5, -902.0, 155.0, -899.5 }, ["G2+"] = { 150.5, -899.5, 155.0, -897.5 },
	G3 = { 150.5, -897.5, 155.0, -895.5 }, G4 = { 150.5, -895.5, 155.0, -893.0 }, ["G4+"] = { 150.5, -893.0, 155.0, -891.0 },
	G5 = { 162.0, -902.0, 172.5, -899.5 }, ["G5+"] = { 162.0, -904, 172.5, -897.5 }, G6 = { 181.3, -897.6, 183.8, -886.0 },
	G7 = { 181.3, -897.9, 184.0, -897.6 }, G8 = { 184.0, -897.9, 187.0, -897.6 }, ["G8+"] = { 187.0, -897.9, 189.0, -897.6 },
	G9 = { 179.3, -897.1, 181.3, -886.5 }, G10 = { 187.8, -897.6, 189.0, -883.5 }, G11 = { 182.0, -893.0, 183.0, -891.0 },
	G12 = { 161.0, -886.0, 183.8, -883.5 }, G13 = { 161.5, -888.0, 172.5, -886.0 }, G14 = { 161.3, -876.0, 171.5, -873.0 },
	G15 = { 161.3, -883.5, 164.3, -876.0 }, G16 = { 182.8, -878.5, 189.0, -873.0 }, G17 = { 178.3, -875.3, 182.8, -873.0 },
	G18 = { 150.5, -878.9, 155.0, -873.0 }, G19 = { 155.25, -875.1, 161.0, -873.0 },
}
-- the inside walls (0.3 thick, the floor to the ceiling) and each one's look; "glazed": the bakehouse's glass wall
local WALLS = {
	coffee = {
		{ 41, -881.15, 51, -880.85, "brick" }, -- the counter's back wall: the staff door 51 to 55, the washroom's 64.5 to 68.5
		{ 55, -881.15, 64.5, -880.85, "brick" },
		{ 68.5, -881.15, 69.5, -880.85, "brick" },
		{ 57.85, -880.85, 58.15, -873, "washWhite" }, -- kitchen | washroom
	},
	bakery = {
		{ 70.5, -889.0, 104.5, -888.7, "glazed" }, -- the glass wall into the bakehouse; its open door 104.5 to 108.5
		{ 108.5, -889.0, 109.5, -888.7, "whitewash" },
		{ 70.5, -879.15, 86.5, -878.85, "whitewash" }, -- the back rooms' wall: doors 86.5 to 90.5, 94 to 98, 101.5 to 105.5
		{ 90.5, -879.15, 94, -878.85, "whitewash" },
		{ 98, -879.15, 101.5, -878.85, "whitewash" },
		{ 105.5, -879.15, 109.5, -878.85, "whitewash" },
		{ 91.85, -878.85, 92.15, -873, "whitewash" }, -- dispatch | cold room
		{ 100.85, -878.85, 101.15, -873, "whitewash" }, -- cold room | washroom
	},
	trattoria = {
		{ 139.85, -883.5, 140.15, -873, "warmPlaster" }, -- the washroom's west wall (the kitchen's east side)
		{ 144.5, -882.15, 149.5, -881.85, "warmPlaster" }, -- the washroom's north wall: the door 140.15 to 144.5
	},
	grill = {
		{ 161.0, -883.5, 161.3, -873, "charBrick" }, -- the washroom's east wall (the kitchen's west side)
		{ 150.5, -882.15, 156.0, -881.85, "charBrick" }, -- the washroom's north wall: the door 156 to 160
		{ 160.0, -882.15, 161.0, -881.85, "charBrick" },
	},
}
-- the doorways in those walls (each under a header from 8.4 to the ceiling): "open", "door" (a washroom's, that works),
-- "strips" (a cold room's curtain)
local DOORWAYS = {
	coffee = { { 51, -881.15, 55, -880.85, "brick", "open" }, { 64.5, -881.15, 68.5, -880.85, "brick", "door" } },
	bakery = {
		{ 104.5, -889.0, 108.5, -888.7, "whitewash", "open" },
		{ 86.5, -879.15, 90.5, -878.85, "whitewash", "open" },
		{ 94, -879.15, 98, -878.85, "whitewash", "strips" },
		{ 101.5, -879.15, 105.5, -878.85, "whitewash", "door" },
	},
	trattoria = { { 140.15, -882.15, 144.5, -881.85, "warmPlaster", "door" } },
	grill = { { 156.0, -882.15, 160.0, -881.85, "charBrick", "door" } },
}
-- the trattoria's two prints on the east wall, over the way to the washroom (the plan's P24 and P25): the home wall
-- prints, in their places from 5.9 to 9 up (PropService fits each inside its place)
local PRINTS = {
	{ "LemonsPrint", "P24", 3.1 },
	{ "OliveBranchPrint", "P25", 3.1 },
}
-- the menu board's words: what's sold, no prices (prices are Julie's)
local MENU = "FOUNTAIN COFFEE\nEspresso · Americano · Cappuccino\nLatte · Flat White · Mocha\nTea · Hot Chocolate · Pastries"
Inside.AT, Inside.WALLS, Inside.DOORWAYS, Inside.PRINTS = AT, WALLS, DOORWAYS, PRINTS

----------------------------------------------------------------------------------------------------
-- Looks (RESTAURANT_ROW_INTERIORS.md's)
----------------------------------------------------------------------------------------------------
local function look(r, g, b, mat, extra)
	local t = { color = rgb(r, g, b), finish = { material = mat or M.SmoothPlastic } }
	for k, v in extra or {} do t[k] = v end
	return t
end
local FINE = { collide = false, shadow = false } -- small things: walk-through, no shadow
local function with(a, b)
	local t = table.clone(a)
	for k, v in b do t[k] = v end
	return t
end
local function goods(r, g, b, mat, extra) return look(r, g, b, mat, with(FINE, extra or {})) end
local GHOST = { transparency = 1, collide = false, shadow = false }
local GUARD = { transparency = 1, collide = true, shadow = false }
local L = {
	-- the inside walls
	brick = look(156, 74, 58, M.Brick), whitewash = look(244, 241, 233, M.Plaster), warmPlaster = look(228, 190, 146, M.Plaster),
	charBrick = look(77, 63, 58, M.Brick), washWhite = look(234, 232, 226, M.Plaster),
	-- the back rooms' floors (the guests' are the Shell's)
	quarryCoffee = look(198, 195, 188, M.CeramicTiles, { shadow = false }), quarryPiazza = look(196, 194, 188, M.CeramicTiles, { shadow = false }),
	quarryGrill = look(194, 192, 186, M.CeramicTiles, { shadow = false }), bakeTile = look(200, 198, 192, M.CeramicTiles, { shadow = false }),
	whiteTile = look(234, 232, 226, M.CeramicTiles, { shadow = false }), creamFloor = look(236, 230, 218, M.CeramicTiles, { shadow = false }),
	greyTile = look(230, 228, 224, M.CeramicTiles, { shadow = false }), check = look(178, 201, 218, M.CeramicTiles, { shadow = false }),
	-- Fountain Coffee: the green tiled counter and its marble top, oak, the green glass pendants, the menu board
	tileGreen = look(46, 84, 62, M.CeramicTiles), marble = look(236, 233, 226, M.Marble), oakDark = look(120, 84, 52, M.Wood),
	oak = look(196, 160, 112, M.Wood), menuGreen = look(34, 58, 44), caramel = look(176, 116, 70, M.Leather, FINE),
	greenGlass = look(58, 122, 84, M.Glass, { transparency = 0.15, collide = false, shadow = false }),
	cup = look(248, 247, 243, M.SmoothPlastic, FINE), smoked = look(62, 52, 46, M.SmoothPlastic, { transparency = 0.3, collide = false, shadow = false }),
	sideTable = look(150, 108, 70, M.Wood, FINE), print = look(240, 238, 232, M.SmoothPlastic, FINE),
	-- Buttercup Bakery: whitewash, powder-blue panelling, white beadboard, butcher block, the butter-yellow flap. The
	-- beadboard and panelling are painted boards, their beads thin strips (beadRow): Roblox's WoodPlanks drew them as
	-- rough grey weathered planks with nails (Executive Development, 2027-01-01)
	white = look(246, 244, 238), beadboard = look(246, 244, 238), powder = look(178, 201, 218),
	beadLine = look(216, 213, 204, M.SmoothPlastic, FINE), powderLine = look(150, 174, 194, M.SmoothPlastic, FINE),
	butcher = look(190, 146, 96, M.Wood), butter = look(244, 210, 104), enamel = look(246, 246, 242, M.SmoothPlastic, FINE),
	rackWood = look(176, 134, 88, M.Wood), oakTop = look(200, 164, 112, M.Wood),
	bakeGlass = look(200, 214, 220, M.Glass, { transparency = 0.6, reflectance = 0.08 }),
	caseGlass = look(210, 222, 228, M.Glass, { transparency = 0.65, reflectance = 0.1 }),
	cakeBox = look(246, 212, 92, M.Cardboard, FINE), kraft = look(196, 160, 118, M.Cardboard, FINE),
	cakeLid = look(250, 224, 124, M.Cardboard, FINE), ribbon = look(250, 250, 246, M.SmoothPlastic, FINE),
	kraft2 = look(176, 140, 100, M.Cardboard, FINE), butterFine = look(244, 210, 104, M.SmoothPlastic, FINE),
	crust = look(196, 140, 76, M.SmoothPlastic, FINE), tub = look(240, 240, 236, M.Plastic, FINE),
	-- Piazza Kitchen: olive-green leather, walnut, cream cloths (no Fabric), cream tiles with a terracotta band
	olive = look(92, 102, 60, M.Leather), walnut = look(92, 62, 40, M.Wood), cloth = look(242, 234, 214),
	creamTile = look(238, 230, 210, M.CeramicTiles), terracotta = look(176, 92, 62), clayShade = look(178, 96, 64, M.SmoothPlastic, FINE),
	wineBottle = look(40, 66, 44, M.Glass, { transparency = 0.15, collide = false, shadow = false }),
	oilGlass = look(176, 150, 52, M.Glass, { transparency = 0.2, collide = false, shadow = false }),
	-- WB Grill: oxblood leather, dark oak, black paint (a warm charcoal, matte, no Metal), the glass guard, the back bar's coolers and bottles
	oxblood = look(100, 36, 34, M.Leather), darkOak = look(74, 50, 34, M.Wood), blackPaint = look(56, 50, 46, M.Plastic), -- warm charcoal: near-black (32, 32, 34) read navy in play
	guardGlass = look(210, 222, 228, M.Glass, { transparency = 0.6, reflectance = 0.1 }),
	coolerDoor = look(36, 44, 48, M.SmoothPlastic, { reflectance = 0.25 }),
	amberBottle = look(150, 86, 36, M.Glass, { transparency = 0.15, collide = false, shadow = false }),
	clearBottle = look(200, 214, 206, M.Glass, { transparency = 0.3, collide = false, shadow = false }),
	cage = look(28, 28, 30, M.SmoothPlastic, { transparency = 0.55, collide = false, shadow = false }),
	blackFine = look(30, 30, 32, M.SmoothPlastic, FINE), rail = look(44, 42, 40, M.SmoothPlastic, FINE),
	-- kitchens and washrooms: a smooth grey steel (Metal reads brass on phones), white panels
	steel = look(202, 201, 199, M.SmoothPlastic, { reflectance = 0.05 }), steel2 = look(184, 184, 182, M.SmoothPlastic, { reflectance = 0.05 }),
	panel = look(236, 238, 238, M.Plastic), kick = look(48, 46, 44), stall = look(214, 208, 198),
	chrome = look(210, 212, 214, M.SmoothPlastic, { reflectance = 0.2, collide = false, shadow = false }),
	sink = look(86, 88, 90, M.SmoothPlastic, FINE), display = look(120, 220, 160, M.Neon, FINE),
	glow = look(255, 240, 214, M.Neon, FINE), ember = look(255, 120, 40, M.Neon, FINE), oil = look(170, 120, 40, M.SmoothPlastic, FINE),
	grate = look(40, 40, 42, M.SmoothPlastic, FINE), tray = look(196, 196, 194, M.SmoothPlastic, FINE),
	strip = look(214, 226, 232, M.Glass, { transparency = 0.6, collide = false, shadow = false }),
	porcelain = look(250, 250, 248, M.SmoothPlastic, FINE),
	mirror = look(206, 216, 220, M.Glass, { reflectance = 0.45, collide = false, shadow = false }),
	paper = look(246, 245, 240, M.SmoothPlastic, FINE), whiteFine = look(240, 240, 238, M.SmoothPlastic, FINE),
	plate = look(34, 34, 36, M.SmoothPlastic, FINE), cord = look(30, 30, 32, M.SmoothPlastic, FINE),
	rack = look(92, 100, 108, M.Plastic, FINE), -- the dish racks' grey plastic
	tumbler = look(214, 226, 230, M.Glass, { transparency = 0.35, collide = false, shadow = false }),
	bulb = look(255, 226, 170, M.Neon, FINE), panelGlow = look(250, 248, 240, M.Neon, FINE),
	doorGreen = look(47, 74, 58), doorWhite = look(246, 244, 238), doorOlive = look(65, 96, 63), doorBlack = look(56, 50, 46, M.Plastic), -- the washroom door, as the grill's black paint
}
-- what stands on the store shelves, bottom to top. Each board holds lots `len` long and `h` high, in turn of `kinds`
-- and `looks`: "sack" (a gathered top and a printed band round it), "carton" (taped, a label on both faces), "tubs"
-- (round, with lids), "cups" (sleeves of cups), "bottles", or "lib:<name>" (the library's grocery row). So a shelf reads
-- as stock, not as coloured blocks (Executive Development, 2027-01-01: Julie's rule that props look real)
local STOCK = {
	coffee = {
		{ kinds = { "sack" }, len = 1.2, h = 0.9, looks = { goods(150, 112, 72, M.Cardboard), goods(120, 84, 52, M.Cardboard) }, band = goods(46, 84, 62) }, -- coffee beans, a green print
		{ kinds = { "cups", "carton" }, len = 0.9, h = 1.1, looks = { goods(246, 246, 242, M.SmoothPlastic), goods(236, 232, 224, M.Cardboard) } }, -- cups, boxes of lids
		{ kinds = { "bottles", "bottles", "tubs" }, len = 0.8, h = 0.9, looks = { goods(150, 86, 36, M.Glass, { transparency = 0.2 }), goods(196, 60, 52, M.Glass, { transparency = 0.2 }), goods(240, 240, 236, M.Plastic) }, lid = goods(74, 110, 168) }, -- syrups, milk powder
	},
	bakery = {
		{ kinds = { "sack" }, len = 1.4, h = 0.8, looks = { goods(236, 228, 208, M.Cardboard), goods(244, 241, 234, M.Cardboard) }, band = goods(74, 110, 168) }, -- flour and sugar, a blue print
		{ kinds = { "carton" }, len = 1.2, h = 1.0, looks = { goods(184, 148, 104, M.Cardboard) } }, -- boxes
		{ kinds = { "tubs" }, len = 1.0, h = 0.9, looks = { goods(240, 240, 236, M.Plastic) }, lid = goods(244, 210, 104) }, -- tubs of fillings
	},
	cold = {
		{ kinds = { "tubs" }, len = 1.2, h = 0.8, looks = { goods(240, 240, 236, M.Plastic), goods(214, 226, 236, M.Plastic) }, lid = goods(74, 110, 168) }, -- butter, cream
		{ kinds = { "tubs" }, len = 1.1, h = 0.7, looks = { goods(240, 240, 236, M.Plastic) }, lid = goods(244, 210, 104) },
		{ kinds = { "carton" }, len = 1.0, h = 0.8, looks = { goods(240, 240, 236, M.Cardboard) } },
	},
	trattoria = {
		{ kinds = { "sack" }, len = 1.4, h = 0.8, looks = { goods(236, 228, 208, M.Cardboard), goods(206, 178, 138, M.Cardboard) }, band = goods(176, 52, 40) }, -- flour, a red print
		{ kinds = { "lib:GroceryTinRow", "lib:GroceryJarRow" }, len = 0.9, h = 0.55 }, -- tins of tomatoes, jars
		{ kinds = { "bottles", "carton" }, len = 1.0, h = 0.9, looks = { goods(40, 66, 44, M.Glass, { transparency = 0.15 }), goods(184, 148, 104, M.Cardboard) } }, -- wine, boxes
	},
}
-- Piazza Kitchen's place settings (Hospitality.placeSetting): a cream ceramic charger, green napkins folded on the
-- plates, no champagne flute
local SETTING = {
	charger = look(236, 226, 204, M.SmoothPlastic, FINE),
	napkin = rgb(92, 118, 70),
	noFlute = true,
	napkinOnPlate = true,
}
-- The round bar stool's seat, darkened from its red to a deep oxblood (Julie, APPROVALS_2026-12-31 item 14: "kept, the
-- seat darkened", about RGB 100, 36, 34): its own colours times this, so the black post, ring and base stay black.
-- (Tried in Studio on a copy, 2027-01-01, it reads a deep oxblood; but see stool() below: not used yet.)
local STOOL_TINT = rgb(130, 120, 116)
local FONT = {
	menu = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular), -- the Row's signs' serif
	plate = Font.fromEnum(Enum.Font.BuilderSansBold),
}

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
local function R(parent, name, x0, z0, x1, z1, y0, y1, lk) return WB.rect(parent, name, x0, z0, x1, z1, y0, y1, lk) end
local function mid(r) return (r[1] + r[3]) / 2, (r[2] + r[4]) / 2 end
local function piece(m, id)
	if m then m:SetAttribute("PlanId", id) end
	return m
end
-- an unseen guard: solid, nothing to see, query or touch
local function guard(parent, name, x0, z0, x1, z1, y0, y1)
	local p = R(parent, name, x0, z0, x1, z1, y0, y1, GUARD)
	p.CanQuery, p.CanTouch = false, false
	return p
end
-- a box in r's frame: d0..d1 in from r's `front` edge, s0..s1 along it (nil: all of it, world x along N or S, z along
-- E or W), y0..y1
local function inR(m, name, r, front, d0, d1, s0, s1, y0, y1, lk)
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	if front == "N" then return R(m, name, s0 or x0, z0 + d0, s1 or x1, z0 + d1, y0, y1, lk) end
	if front == "S" then return R(m, name, s0 or x0, z1 - d1, s1 or x1, z1 - d0, y0, y1, lk) end
	if front == "W" then return R(m, name, x0 + d0, s0 or z0, x0 + d1, s1 or z1, y0, y1, lk) end
	return R(m, name, x1 - d1, s0 or z0, x1 - d0, s1 or z1, y0, y1, lk)
end
-- beadboard's beads: thin strips 0.03 proud of a face d in from r's `front`, about every 0.5 along a0..a1, y0..y1
local function beadRow(m, r, front, d, a0, a1, y0, y1, lk)
	local n = math.max(2, math.floor((a1 - a0) / 0.5 + 0.5))
	for k = 1, n - 1 do
		local s = a0 + k * (a1 - a0) / n
		inR(m, "Bead", r, front, d - 0.03, d, s - 0.025, s + 0.025, y0, y1, lk)
	end
end
local function depthOf(r, front) return if front == "N" or front == "S" then r[4] - r[2] else r[3] - r[1] end
local function spanOf(r, front)
	if front == "N" or front == "S" then return r[1], r[3] end
	return r[2], r[4]
end
local function words(part, face, s, font, color, pps)
	local gui = WB.signText(part, face, s, font, color, pps or 40)
	local lab = gui:FindFirstChildOfClass("TextLabel")
	lab.Size = UDim2.fromScale(0.9, 0.84)
	lab.Position = UDim2.fromScale(0.05, 0.08)
	return gui
end

-- The library (ServerStorage.GrindLineAssets, its Tableware first, as Hospitality.prop) ----------------------------
local missing, scaled, tinted = {}, {}, 0
local function source(kind)
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local tw = lib and lib:FindFirstChild("Tableware")
	return (tw and tw:FindFirstChild(kind)) or (lib and lib:FindFirstChild(kind))
end
-- how much to scale a piece whose box is s0: how.height (to that height), how.most (a box in its own frame, x across,
-- z deep: scaled down to fit it, never up) and how.scale (its scale, or the most it's scaled to)
local function scaleFor(s0, how)
	local k = how.scale or 1
	if how.height and s0.Y > 0 then return how.height / s0.Y end
	if how.most and s0.X > 0 and s0.Y > 0 and s0.Z > 0 then
		k = math.min(k, how.most.X / s0.X, how.most.Y / s0.Y, how.most.Z / s0.Z)
	end
	return k
end
-- the size a piece will stand at, or nil if the library hasn't got it
local function measure(kind, how)
	local src = source(kind)
	if not src then return nil end
	local m = src:Clone()
	local _, s0 = m:GetBoundingBox()
	m:Destroy()
	return s0 * scaleFor(s0, how or {})
end
-- A library piece, its base centred at `at`, its front (-Z) facing `facing`; mode "solid", "soft" (walk-through) or
-- "tiny" (walk-through, no shadow). A piece the library hasn't got is counted (NOT IN THE LIBRARY), never guessed.
local function lib(parent, kind, at, facing, how, mode, label)
	local src = source(kind)
	if not src then
		missing[kind] = (missing[kind] or 0) + 1
		return nil
	end
	local m = src:Clone()
	local _, s0 = m:GetBoundingBox()
	local k = scaleFor(s0, how or {})
	if how and how.most and k < (how.scale or 1) * 0.95 then table.insert(scaled, string.format("%s (%s) x%.2f", kind, label or "", k)) end
	if math.abs(k - 1) > 1e-3 then m:ScaleTo(m:GetScale() * k) end
	local boxCF, size = m:GetBoundingBox()
	local off = m:GetPivot():ToObjectSpace(boxCF)
	m:PivotTo(CFrame.lookAt(at, at + V(facing.X, 0, facing.Z)) * CFrame.new(0, size.Y / 2, 0) * off:Inverse())
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = mode == "solid"
			d.CanTouch = false
			if mode == "tiny" then d.CastShadow = false end
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m
end
-- A library piece in its place r, facing `facing`: centred in it (or its back to r's far side, `o.against`), at most
-- `high` tall and never bigger than r. Returns the piece, its top and its footprint { x0, z0, x1, z1 }.
local function libIn(parent, kind, r, facing, high, mode, id, o)
	o = o or {}
	local sideways = facing.X ~= 0
	local rx, rz = r[3] - r[1], r[4] - r[2]
	local how = { most = if sideways then V(rz, high, rx) else V(rx, high, rz), scale = o.scale }
	local size = measure(kind, how)
	local cx, cz = mid(r)
	local y = o.y or FLOOR
	local fx, fz = (if sideways then (size and size.Z or rx) else (size and size.X or rx)) / 2, (if sideways then (size and size.X or rz) else (size and size.Z or rz)) / 2
	if size and o.against then -- its back to r's far side
		if facing.Z < 0 then cz = r[4] - fz elseif facing.Z > 0 then cz = r[2] + fz
		elseif facing.X > 0 then cx = r[1] + fx else cx = r[3] - fx end
	elseif size and o.flush then -- its front on r's near side
		if facing.Z < 0 then cz = r[2] + fz elseif facing.Z > 0 then cz = r[4] - fz
		elseif facing.X > 0 then cx = r[3] - fx else cx = r[1] + fx end
	end
	local m = piece(lib(parent, kind, V(cx, y, cz), facing, how, mode, id), id)
	return m, y + (size and size.Y or high), { cx - fx, cz - fz, cx + fx, cz + fz }
end
-- The stool (BarStoolCandidate), walk-through, its seat tinted where it has a SurfaceAppearance. The library's stool
-- has none: one MeshPart coloured by its TextureID, which a part's Color can't tint. A SurfaceAppearance of that same
-- picture carries the tint (tried in Studio, 2027-01-01: the seat reads oxblood), but it isn't used: Julie likes the
-- brighter red, so the stools stand in their own red (Executive Development, 2027-01-01; APPROVALS_2027-01-01.md item 10).
-- (The Output's "TexturePack … failed to upload" lines weren't from the tint: Department 12 saw them before it was tried.)
local function stool(g, at, facing, id)
	local s = lib(g, "BarStoolCandidate", at, facing, { height = 2.5 }, "soft", id)
	if not s then return nil end
	s.Name = "Stool"
	s:SetAttribute("PlanId", id)
	local any = false
	for _, d in s:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			any = pcall(function() d.Color = STOOL_TINT end) or any
		end
	end
	if any then tinted += 1 end
	return s
end
-- A home catalogue piece (Config/Props) that PropService fits when the server starts: its placeholder, the box r from
-- y0, `high` tall, its front facing `facing`
local function propPlace(parent, prop, r, y0, high, facing, lk)
	local cx, cz = mid(r)
	local c = V(cx, y0 + high / 2, cz)
	local rx, rz = r[3] - r[1], r[4] - r[2]
	local size = if facing.X ~= 0 then V(rz, high, rx) else V(rx, high, rz)
	local p = Build.part(parent, prop .. "Place", size, CFrame.lookAt(c, c + facing), lk)
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p:SetAttribute("Prop", prop)
	return p
end

-- Walls, floors, doors ------------------------------------------------------------------------------------------------
local function patch(parent, x0, z0, x1, z1, lk) return R(parent, "FloorTiles", x0, z0, x1, z1, FLOOR - 0.02, FLOOR + 0.02, lk) end
local function checks(parent, x0, z0, x1, z1, nx, nz, lk)
	local w, d = (x1 - x0) / nx, (z1 - z0) / nz
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			if (i + j) % 2 == 0 then R(parent, "Check", x0 + i * w, z0 + j * d, x0 + (i + 1) * w, z0 + (j + 1) * d, FLOOR - 0.02, FLOOR + 0.02, lk) end
		end
	end
end
-- the bakehouse's glass wall: a powder-blue base, glass (BakehouseGlass: inside glass, never washed from the street),
-- white mullions, a whitewashed header at the doors' height
local function glazedWall(parent, r)
	local m = WB.model(parent, "GlassWall")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local zc = (z0 + z1) / 2
	R(m, "Base", x0, z0, x1, z1, FLOOR, FLOOR + 1.2, L.powder)
	R(m, "BakehouseGlass", x0, zc - 0.05, x1, zc + 0.05, FLOOR + 1.2, DOOR_TOP, L.bakeGlass)
	R(m, "Header", x0, z0, x1, z1, DOOR_TOP, CEIL, L.whitewash)
	local n = math.max(1, math.floor((x1 - x0) / 4.2 + 0.5))
	for k = 0, n do
		local x = x0 + k * (x1 - x0) / n
		R(m, "Mullion", math.max(x0, x - 0.1), z0, math.min(x1, x + 0.1), z1, FLOOR + 1.2, DOOR_TOP, L.white)
	end
	return m
end
local function walls(parent, key)
	for _, w in WALLS[key] do
		if w[5] == "glazed" then glazedWall(parent, w) else R(parent, "Wall", w[1], w[2], w[3], w[4], FLOOR, CEIL, L[w[5]]) end
	end
	for _, d in DOORWAYS[key] do R(parent, "Header", d[1], d[2], d[3], d[4], DOOR_TOP, CEIL, L[d[5]]) end
end
-- A strip curtain across a doorway along x at z (The Copper Spoon's): walk-through strips
local function curtain(parent, z, a0, a1)
	local n = math.max(3, math.floor((a1 - a0) / 1.4 + 0.5))
	for k = 0, n - 1 do
		R(parent, "Strip", a0 + k * (a1 - a0) / n + 0.03, z - 0.05, a0 + (k + 1) * (a1 - a0) / n - 0.03, z + 0.05, FLOOR + 0.3, DOOR_TOP, L.strip)
	end
end
-- A washroom door that works (DoorService: a Hinge and a Slab) in a wall along x at z, across a0..a1, hinged at a0.
-- OpenAngle 95 swings it toward -z: out into the room it opens from (the washroom is always the room to the south).
-- A plate on its outer face.
local function washroomDoor(parent, a0, a1, z, lk, sign)
	local d = Build.model(parent, "Door", { OpenAngle = 95 })
	d:AddTag("Door")
	local hinge = R(d, "Hinge", a0 + 0.03, z - 0.05, a0 + 0.13, z + 0.05, FLOOR + 0.05, DOOR_TOP - 0.1, GHOST)
	local slab = R(d, "Slab", a0 + 0.08, z - 0.08, a1 - 0.06, z + 0.08, FLOOR + 0.05, DOOR_TOP - 0.08, lk)
	local parts = { slab }
	for _, s in { -1, 1 } do table.insert(parts, R(d, "Lever", a1 - 0.9, z + s * 0.08, a1 - 0.3, z + s * 0.2, FLOOR + 3.3, FLOOR + 3.45, L.chrome)) end
	local c = (a0 + a1) / 2
	local plate = R(d, "Plate", c - 0.7, z - 0.11, c + 0.7, z - 0.08, FLOOR + 5.2, FLOOR + 5.7, L.plate)
	words(plate, Enum.NormalId.Front, sign, FONT.plate, rgb(244, 241, 233), 60)
	table.insert(parts, plate)
	d.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	return d
end
-- the Travel Center's camera zone over a washroom: the camera stays near and nobody climbs (Gameplay's
-- CameraZoneController), and its unseen lower ceiling (a head isn't solid: a jump put it, and the camera, through the
-- real one)
local function washroomGuards(parent, x0, z0, x1, z1)
	guard(parent, "OverRoom", x0, z0, x1, z1, FLOOR + 9.2, CEIL)
	local p = R(parent, "CameraZone", x0, z0, x1, z1, FLOOR, CEIL, GHOST)
	p.CanQuery, p.CanTouch = false, false
	p:SetAttribute("MaxZoom", 5)
	p:SetAttribute("NoClimbing", true)
	p:AddTag("CameraZone")
	return p
end

-- Lights ---------------------------------------------------------------------------------------------------------------
-- A pendant over (x, z), its shade's bottom at y: a cord from the ceiling, the shade and a bulb lit by its material, with
-- one light that casts no shadow; all walk-through. kind: "glass" (Fountain Coffee's green glass), "dome" (the bakery's
-- white enamel), "clay" (Piazza Kitchen's terracotta), "cage" (WB Grill's black cage).
local function pendant(parent, x, z, y, kind)
	local m = WB.model(parent, "Pendant")
	local c = V(x, 0, z)
	local bulb, top
	if kind == "glass" then
		WB.disc(m, "Shade", c, 0.55, y + 0.12, y + 0.8, L.greenGlass)
		bulb, top = WB.disc(m, "Bulb", c, 0.3, y, y + 0.12, L.bulb), y + 0.8
	elseif kind == "dome" then
		WB.disc(m, "Shade", c, 0.75, y + 0.1, y + 0.5, L.enamel)
		WB.disc(m, "Crown", c, 0.3, y + 0.5, y + 0.75, L.enamel)
		bulb, top = WB.disc(m, "Bulb", c, 0.45, y, y + 0.1, L.bulb), y + 0.75
	elseif kind == "clay" then
		WB.disc(m, "Shade", c, 0.6, y + 0.1, y + 0.75, L.clayShade)
		bulb, top = WB.disc(m, "Bulb", c, 0.38, y, y + 0.1, L.bulb), y + 0.75
	else
		WB.disc(m, "Cage", c, 0.4, y, y + 1.0, L.cage)
		WB.disc(m, "Cap", c, 0.28, y + 1.0, y + 1.15, L.blackFine)
		bulb, top = Build.part(m, "Bulb", V(0.5, 0.5, 0.5), CFrame.new(x, y + 0.5, z), with(L.bulb, { shape = BALL })), y + 1.15
	end
	R(m, "Cord", x - 0.03, z - 0.03, x + 0.03, z + 0.03, top, CEIL, L.cord)
	K.light(bulb, nil, 0.9, 14, rgb(255, 222, 176))
	return m
end
-- a light panel in the ceiling (a kitchen's, a washroom's), lit by its material, with one light that casts no shadow
local function ceilingLight(parent, x, z, w, d)
	local p = R(parent, "CeilingLight", x - w / 2, z - d / 2, x + w / 2, z + d / 2, CEIL - 0.1, CEIL, L.panelGlow)
	K.light(p, nil, 1.0, 18, rgb(255, 246, 232))
	return p
end

-- Counters, cases, seats, tables -----------------------------------------------------------------------------------
-- A counter in r, its front (the side guests see) `front`: the body from the kick to under the top, a dark kick set in,
-- the top (o.top thick, default 0.15) at FLOOR + high, its nose o.nose (0.12) over the body. o.band: a band across the
-- front o.band[2]..o.band[3] below the top; o.panels: that many panels on the front (the grill bar's); o.gap: { s0, s1 },
-- a gap along it under the top (an under-counter fridge's), closed at the back; o.beads: beadboard's beads on its front,
-- in that look (a counter with no gap). Everything inside r and under its top, so
-- a wiping job reads the top right.
local function counter(parent, name, r, high, body, top, front, o)
	o = o or {}
	local m = WB.model(parent, name)
	local dep, nose, t = depthOf(r, front), o.nose or 0.12, o.top or 0.15
	local a0, a1 = spanOf(r, front)
	local ytop = FLOOR + high
	local spans = if o.gap then { { a0, o.gap[1] }, { o.gap[2], a1 } } else { { a0, a1 } }
	for _, s in spans do
		if s[2] - s[1] > 0.01 then
			inR(m, "Body", r, front, nose, dep, s[1], s[2], FLOOR + 0.35, ytop - t, body)
			inR(m, "Kick", r, front, nose + 0.12, dep, s[1], s[2], FLOOR, FLOOR + 0.35, o.kick or L.kick)
		end
	end
	if o.gap then inR(m, "GapBack", r, front, dep - 0.1, dep, o.gap[1], o.gap[2], FLOOR, ytop - t, body) end
	R(m, "Top", r[1], r[2], r[3], r[4], ytop - t, ytop, top)
	if o.band then inR(m, "Band", r, front, nose - 0.04, nose, nil, nil, ytop - o.band[2], ytop - o.band[3], o.band[1]) end
	if o.panels then
		local lk = o.panelLook or body
		for k = 0, o.panels do
			local s = a0 + 0.08 + k * (a1 - a0 - 0.16) / o.panels
			inR(m, "Stile", r, front, nose - 0.05, nose, s - 0.08, s + 0.08, FLOOR + 0.35, ytop - t, lk)
		end
		inR(m, "Rail", r, front, nose - 0.05, nose, nil, nil, ytop - t - 0.2, ytop - t, lk)
		inR(m, "Rail", r, front, nose - 0.05, nose, nil, nil, FLOOR + 0.35, FLOOR + 0.55, lk)
	end
	if o.beads and not o.gap then beadRow(m, r, front, nose, a0, a1, FLOOR + 0.35, ytop - t, o.beads) end
	return m
end
-- a counter's end (or a short length of it): the body and a cap of the counter's top
local function endPanel(parent, r, high, body, top)
	local m = WB.model(parent, "CounterEnd")
	R(m, "Body", r[1], r[2], r[3], r[4], FLOOR, FLOOR + high - 0.15, body)
	R(m, "Top", r[1], r[2], r[3], r[4], FLOOR + high - 0.15, FLOOR + high, top)
	return m
end
-- A counter flap (a "gate" in the plan): a shut half door across its gap under a lift-up top like the counter's
local function flap(parent, r, high, doorLook, topLook)
	local m = WB.model(parent, "CounterFlap")
	local cx, cz = mid(r)
	if r[3] - r[1] >= r[4] - r[2] then
		R(m, "HalfDoor", r[1] + 0.05, cz - 0.08, r[3] - 0.05, cz + 0.08, FLOOR + 0.25, FLOOR + high - 0.3, doorLook)
	else
		R(m, "HalfDoor", cx - 0.08, r[2] + 0.05, cx + 0.08, r[4] - 0.05, FLOOR + 0.25, FLOOR + high - 0.3, doorLook)
	end
	R(m, "FlapTop", r[1], r[2], r[3], r[4], FLOOR + high - 0.15, FLOOR + high, topLook)
	return m
end
-- The pastry case (Interior Design's: a glass case on a base, two lit shelves), its glass to the north: the base, the
-- deck, glass all round (CaseGlass), a top, a glass shelf set back, lit strips under the top and the shelf (Neon, no
-- light); its goods on the deck in front and on the shelf behind; `beads`: beadboard's beads on the base, in that look
local function pastryCase(parent, r, high, base, top, kinds, id, beads)
	local m = WB.model(parent, "PastryCase")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local deck, lid = FLOOR + 2.5, FLOOR + high
	R(m, "Base", x0, z0 + 0.1, x1, z1, FLOOR + 0.35, deck, base)
	if beads then beadRow(m, r, "N", 0.1, x0, x1, FLOOR + 0.35, deck, beads) end
	R(m, "Kick", x0 + 0.1, z0 + 0.25, x1 - 0.1, z1, FLOOR, FLOOR + 0.35, L.kick)
	R(m, "Deck", x0, z0, x1, z1, deck, deck + 0.1, top)
	R(m, "CaseGlass", x0 + 0.1, z0 + 0.02, x1 - 0.1, z0 + 0.1, deck + 0.1, lid - 0.12, L.caseGlass)
	for _, x in { x0, x1 - 0.1 } do R(m, "CaseGlass", x, z0, x + 0.1, z1, deck + 0.1, lid - 0.12, L.caseGlass) end
	R(m, "CaseGlass", x0 + 0.1, z1 - 0.08, x1 - 0.1, z1, deck + 0.1, lid - 0.12, L.caseGlass)
	R(m, "CaseTop", x0, z0, x1, z1, lid - 0.12, lid, top)
	local shelf = deck + 0.1 + (lid - 0.22 - deck) * 0.48
	R(m, "CaseShelf", x0 + 0.15, z0 + 1.0, x1 - 0.15, z1 - 0.15, shelf, shelf + 0.05, L.caseGlass)
	R(m, "CaseLight", x0 + 0.2, z0 + 0.2, x1 - 0.2, z0 + 0.32, lid - 0.16, lid - 0.12, L.glow)
	R(m, "CaseLight", x0 + 0.2, z0 + 1.05, x1 - 0.2, z0 + 1.17, shelf - 0.04, shelf, L.glow)
	local w = (x1 - x0 - 0.4) / 2
	for k = 0, 1 do
		local x = x0 + 0.2 + w * (k + 0.5)
		lib(m, kinds[k % #kinds + 1], V(x, deck + 0.1, z0 + 0.6), N, { most = V(w - 0.2, shelf - deck - 0.25, 0.8) }, "tiny", id)
		lib(m, kinds[(k + 1) % #kinds + 1], V(x, shelf + 0.05, z1 - 0.65), N, { most = V(w - 0.2, lid - 0.12 - shelf - 0.25, 0.8) }, "tiny", id)
	end
	return m
end
-- A booth bench or a banquette in r, its seat facing `front`: a wood base, the seat (n cushions across), the high back
-- behind it to FLOOR + high, the back's frame on the far side, a wood cap
local function bench(parent, name, r, high, front, leather, wood, n)
	local m = WB.model(parent, name)
	local dep = depthOf(r, front)
	local a0, a1 = spanOf(r, front)
	local back = 0.7
	inR(m, "Base", r, front, 0.1, dep, nil, nil, FLOOR, FLOOR + 0.55, wood)
	for k = 0, (n or 1) - 1 do
		local s0, s1 = a0 + k * (a1 - a0) / (n or 1) + 0.03, a0 + (k + 1) * (a1 - a0) / (n or 1) - 0.03
		inR(m, "Seat", r, front, 0, dep - back, s0, s1, FLOOR + 0.55, FLOOR + 1.6, leather)
		inR(m, "Back", r, front, dep - back, dep - 0.1, s0, s1, FLOOR + 1.6, FLOOR + high - 0.15, leather)
	end
	inR(m, "BackFrame", r, front, dep - 0.1, dep, nil, nil, FLOOR, FLOOR + high - 0.15, wood)
	inR(m, "Cap", r, front, dep - back, dep, nil, nil, FLOOR + high - 0.15, FLOOR + high, wood)
	return m
end
-- A table top on `posts` black pedestals (the grill's booth and high tables)
local function pedestalTable(parent, name, r, high, topLook, baseLook, posts)
	local m = WB.model(parent, name)
	local top = FLOOR + high
	local _, cz = mid(r)
	R(m, "Top", r[1], r[2], r[3], r[4], top - 0.2, top, topLook)
	for k = 1, posts do
		local x = r[1] + (r[3] - r[1]) * k / (posts + 1)
		R(m, "Post", x - 0.15, cz - 0.15, x + 0.15, cz + 0.15, FLOOR + 0.1, top - 0.2, baseLook)
		R(m, "Foot", x - 0.6, cz - 0.9, x + 0.6, cz + 0.9, FLOOR, FLOOR + 0.1, baseLook)
	end
	return m
end
-- Piazza Kitchen's laid table: the cream cloth to the top's edge over a walnut apron and legs
local function laidTable(parent, r)
	local m = WB.model(parent, "LaidTable")
	local top = FLOOR + 2.6
	R(m, "Cloth", r[1], r[2], r[3], r[4], top - 0.08, top, L.cloth)
	R(m, "Apron", r[1] + 0.15, r[2] + 0.15, r[3] - 0.15, r[4] - 0.15, top - 0.35, top - 0.08, L.walnut)
	for _, x in { r[1] + 0.3, r[3] - 0.45 } do
		for _, z in { r[2] + 0.3, r[4] - 0.45 } do R(m, "Leg", x, z, x + 0.15, z + 0.15, FLOOR, top - 0.35, L.walnut) end
	end
	return m
end
-- A café set (Bridge Square's, as on the terraces): the table, four chairs round it facing it, each inside the table's
-- chair place (the north one clear of the front wall); the table and its chairs straight into Guests
local function cafeSet(g, id)
	local r, zone = AT[id], AT[id .. "+"]
	local cx, cz = mid(r)
	local at = V(cx, FLOOR, cz)
	local t = lib(g, "CafeTable", at, S, { height = 2.6 }, "solid", id)
	local tr = 1.5
	if t then
		t.Name = "Table"
		t:SetAttribute("PlanId", id)
		local _, s = t:GetBoundingBox()
		tr = math.max(s.X, s.Z) / 2
	end
	local s = measure("CafeChair", { height = 3.1 })
	local cd = s and math.max(s.X, s.Z) or 1.64
	local d = tr + cd / 2 - 0.3
	for _, dir in { N, E, S, W } do
		local room = if dir == N then cz - zone[2] elseif dir == S then zone[4] - cz elseif dir == E then zone[3] - cx else cx - zone[1]
		local c = lib(g, "CafeChair", at + dir * math.min(d, room - cd / 2 - 0.05), -dir, { height = 3.1 }, "soft", id .. "+")
		if c then
			c.Name = "Chair"
			c:SetAttribute("PlanId", id .. "+")
		end
	end
end

-- Small things ---------------------------------------------------------------------------------------------------------
-- a tap at (x, z) on a top at y: a riser, a spout reaching `dir`
local function tap(parent, x, z, y, dir)
	R(parent, "Tap", x - 0.06, z - 0.06, x + 0.06, z + 0.06, y, y + 0.9, L.chrome)
	local e = V(x, 0, z) + dir * 0.35
	R(parent, "Spout", math.min(x, e.X) - 0.05, math.min(z, e.Z) - 0.05, math.max(x, e.X) + 0.05, math.max(z, e.Z) + 0.05, y + 0.8, y + 0.9, L.chrome)
end
-- a sink let into a top at y: its rim and the dark bowl
local function sink(parent, x0, z0, x1, z1, y)
	R(parent, "SinkRim", x0, z0, x1, z1, y, y + 0.03, L.chrome)
	R(parent, "Sink", x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y + 0.03, y + 0.04, L.sink)
end
-- a dish rack from parts, `side` square and 0.4 deep, centred at `at` on a top at at.Y (Interior Design's 4d174fa0: the
-- library's stacks would sit on a dish station at a third of their size, like toys). A grey plastic basket, open-sided:
-- a foot and a rim, four corner posts and three slats, walk-through. `fill`: "plates" (seven on edge in a row, along
-- x when alongX) or "glasses" (nine tumblers upside down in a 3 by 3 grid, not named Glass)
local function dishRack(parent, at, side, alongX, fill)
	local m = WB.model(parent, "DishRack")
	local x, z, y, h, t = at.X, at.Z, at.Y, side / 2, 0.05
	for _, b in { { y, y + t }, { y + 0.35, y + 0.4 } } do
		R(m, "Rail", x - h, z - h, x + h, z - h + t, b[1], b[2], L.rack)
		R(m, "Rail", x - h, z + h - t, x + h, z + h, b[1], b[2], L.rack)
		R(m, "Rail", x - h, z - h + t, x - h + t, z + h - t, b[1], b[2], L.rack)
		R(m, "Rail", x + h - t, z - h + t, x + h, z + h - t, b[1], b[2], L.rack)
	end
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local px, pz = x + c[1] * (h - t / 2), z + c[2] * (h - t / 2)
		R(m, "Post", px - t / 2, pz - t / 2, px + t / 2, pz + t / 2, y + t, y + 0.35, L.rack)
	end
	for i = -1, 1 do
		local o = i * side * 0.3
		if alongX then
			R(m, "Slat", x - h + t, z + o - 0.03, x + h - t, z + o + 0.03, y, y + 0.04, L.rack)
		else
			R(m, "Slat", x + o - 0.03, z - h + t, x + o + 0.03, z + h - t, y, y + 0.04, L.rack)
		end
	end
	if fill == "plates" then
		local turn = if alongX then CFrame.new() else CFrame.Angles(0, math.pi / 2, 0)
		for i = -3, 3 do
			local o = i * 0.17
			local c = if alongX then V(x + o, y + 0.04 + 0.36, z) else V(x, y + 0.04 + 0.36, z + o)
			Build.part(m, "Plate", V(0.04, 0.72, 0.72), CFrame.new(c) * turn, with(L.porcelain, { shape = CYL }))
		end
	else
		local cell = (side - 2 * t) / 3
		for k = 1, 2 do
			local o = -h + t + k * cell
			R(m, "Divider", x - h + t, z + o - 0.015, x + h - t, z + o + 0.015, y + t, y + 0.35, L.rack)
			R(m, "Divider", x + o - 0.015, z - h + t, x + o + 0.015, z + h - t, y + t, y + 0.35, L.rack)
		end
		for i = -1, 1 do
			for j = -1, 1 do
				WB.disc(m, "Tumbler", V(x + i * cell, 0, z + j * cell), math.min(0.17, cell / 2 - 0.05), y + 0.04, y + 0.38, L.tumbler)
			end
		end
	end
	return m
end
-- a buttercup-yellow cake box in x0..x1, z0..z1 on y, h high: its body, a paler lid a little wider, a white ribbon round
-- it both ways and a bow; walk-through (it was one yellow block: Executive Development, 2027-01-01)
local function cakeBox(parent, x0, z0, x1, z1, y, h)
	R(parent, "CakeBox", x0 + 0.02, z0 + 0.02, x1 - 0.02, z1 - 0.02, y, y + h - 0.1, L.cakeBox)
	R(parent, "CakeBoxLid", x0, z0, x1, z1, y + h - 0.14, y + h, L.cakeLid)
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	R(parent, "Ribbon", x0 - 0.005, cz - 0.035, x1 + 0.005, cz + 0.035, y, y + h + 0.005, L.ribbon)
	R(parent, "Ribbon", cx - 0.035, z0 - 0.005, cx + 0.035, z1 + 0.005, y, y + h + 0.005, L.ribbon)
	for _, d in { -0.08, 0.08 } do Build.part(parent, "Bow", V(0.13, 0.13, 0.13), CFrame.new(cx + d, y + h + 0.05, cz), with(L.ribbon, { shape = BALL })) end
end
-- the wrapping counter's paper bags at (x0, z0) on y: a pile of six flat ones, a little askew, and one standing open with
-- its top folded down, printed round in butter yellow; walk-through
local function paperBags(parent, x0, z0, y)
	for k = 0, 5 do
		local d = if k % 2 == 0 then 0 else 0.03
		R(parent, "FlatBag", x0 + d, z0 + d, x0 + 0.6 + d, z0 + 0.42 + d, y + k * 0.035, y + (k + 1) * 0.035, if k % 2 == 0 then L.kraft else L.kraft2)
	end
	local bx0, bz0 = x0 + 0.72, z0 + 0.1
	R(parent, "PaperBag", bx0 + 0.02, bz0, bx0 + 0.52, bz0 + 0.3, y, y + 0.62, L.kraft)
	R(parent, "BagFold", bx0, bz0 - 0.01, bx0 + 0.54, bz0 + 0.31, y + 0.62, y + 0.72, L.kraft2)
	R(parent, "BagPrint", bx0 + 0.01, bz0 - 0.01, bx0 + 0.53, bz0 + 0.31, y + 0.22, y + 0.36, L.butterFine)
end
-- a hand-wash basin with its back on a wall (The Copper Spoon's), its front `front`
local function handWash(parent, r, front)
	local m = WB.model(parent, "HandWash")
	local cx, cz = mid(r)
	R(m, "Basin", r[1], r[2], r[3], r[4], FLOOR + 2.2, FLOOR + 3.0, L.steel)
	R(m, "Pedestal", cx - 0.25, cz - 0.25, cx + 0.25, cz + 0.25, FLOOR, FLOOR + 2.2, L.steel2)
	local dir = FACE[front]
	local back = V(cx, 0, cz) - dir * (depthOf(r, front) / 2 - 0.2)
	tap(m, back.X, back.Z, FLOOR + 3.0, dir)
	return m
end
-- a steel worktable (The Copper Spoon's): its top at FLOOR + (h or 3), an undershelf (unless o.open), four legs
local function worktable(parent, name, r, topLook, h, open)
	local m = WB.model(parent, name)
	local top = FLOOR + (h or 3.0)
	R(m, "Top", r[1], r[2], r[3], r[4], top - 0.15, top, topLook or L.steel)
	if not open then R(m, "Shelf", r[1] + 0.15, r[2] + 0.15, r[3] - 0.15, r[4] - 0.15, FLOOR + 0.55, FLOOR + 0.7, L.steel2) end
	for _, x in { r[1] + 0.1, r[3] - 0.25 } do
		for _, z in { r[2] + 0.1, r[4] - 0.25 } do R(m, "Leg", x, z, x + 0.15, z + 0.15, FLOOR, top - 0.15, L.steel2) end
	end
	return m
end
-- one lot of goods (a STOCK kind) in the box a0..a1 along a board, b0..b1 across it, from y, h high; lk its look, row
-- its STOCK row (its band and lid looks), front the way a library row faces. Walk-through (the shelving's guard stands
-- round them)
local TAPE, LABEL = goods(206, 170, 120, M.SmoothPlastic), goods(246, 244, 238, M.SmoothPlastic)
local function lot(parent, kind, alongX, a0, a1, b0, b1, y, h, lk, row, front)
	local function box(name, s0, s1, c0, c1, y0, y1, l)
		if alongX then return R(parent, name, s0, c0, s1, c1, y0, y1, l) end
		return R(parent, name, c0, s0, c1, s1, y0, y1, l)
	end
	local function at(s, c) return if alongX then V(s, 0, c) else V(c, 0, s) end
	local am, bm, len, dep = (a0 + a1) / 2, (b0 + b1) / 2, a1 - a0, b1 - b0
	if kind == "sack" then
		box("Sack", a0 + 0.05, a1 - 0.05, b0 + 0.05, b1 - 0.05, y, y + h * 0.82, lk)
		box("SackTop", a0 + len * 0.15, a1 - len * 0.15, b0 + dep * 0.25, b1 - dep * 0.25, y + h * 0.82, y + h, lk)
		box("SackPrint", a0 + 0.03, a1 - 0.03, b0 + 0.03, b1 - 0.03, y + h * 0.34, y + h * 0.52, row.band or LABEL)
	elseif kind == "carton" then
		box("Carton", a0, a1, b0, b1, y, y + h, lk)
		box("Tape", a0 - 0.01, a1 + 0.01, bm - 0.08, bm + 0.08, y, y + h + 0.01, TAPE)
		box("Label", am - len * 0.2, am + len * 0.2, b0 - 0.01, b1 + 0.01, y + h * 0.45, y + h * 0.75, LABEL)
	elseif kind == "tubs" or kind == "cups" then
		local rad = math.min(dep / 2 - 0.05, if kind == "cups" then 0.2 else 0.3)
		local n = math.max(1, math.floor(len / (2 * rad + 0.06)))
		for i = 1, n do
			local c = at(a0 + (i - 0.5) * len / n, bm)
			if kind == "tubs" then
				WB.disc(parent, "Tub", c, rad, y, y + h * 0.85, lk)
				WB.disc(parent, "Lid", c, rad + 0.02, y + h * 0.85, y + h * 0.92, row.lid or LABEL)
			else
				WB.disc(parent, "Cups", c, rad * 0.8, y, y + h * 0.9, lk)
				WB.disc(parent, "CupRim", c, rad, y + h * 0.9, y + h, lk)
			end
		end
	elseif kind == "bottles" then
		local n = math.max(1, math.floor(len / 0.3))
		for i = 1, n do
			local c = at(a0 + (i - 0.5) * len / n, bm)
			WB.disc(parent, "Bottle", c, 0.12, y, y + h * 0.7, lk)
			WB.disc(parent, "Neck", c, 0.045, y + h * 0.7, y + h, lk)
		end
	elseif kind:sub(1, 4) == "lib:" then
		lib(parent, kind:sub(5), at(am, bm) + V(0, y, 0), front or (if alongX then N else W), { height = h }, "tiny")
	else
		box("Stock", a0, a1, b0, b1, y, y + h, lk)
	end
end
-- goods along a board at y, 0.15 in from its edges: lots of the STOCK row `row`, row.len long and 0.15 apart, row.h high
-- (every third a little lower)
local function goodsRow(parent, r, y, row, front)
	local alongX = r[3] - r[1] > r[4] - r[2]
	local a0, a1 = if alongX then r[1] else r[2], if alongX then r[3] else r[4]
	local b0, b1 = if alongX then r[2] else r[1], if alongX then r[4] else r[3]
	local len = row.len
	local n = math.max(1, math.floor((a1 - a0 - 0.15) / (len + 0.15)))
	local s = a0 + (a1 - a0 - (n * len + (n - 1) * 0.15)) / 2
	for k = 1, n do
		local h = row.h * (if k % 3 == 0 then 0.8 else 1)
		local kind = row.kinds[(k - 1) % #row.kinds + 1]
		local lk = row.looks and row.looks[(k - 1) % #row.looks + 1]
		lot(parent, kind, alongX, s, s + len, b0 + 0.15, b1 - 0.15, y, h, lk, row, front)
		s += len + 0.15
	end
end
-- Shelving (The Copper Spoon's): end panels, four boards, goods on the lower three (the library's rows facing `front`),
-- in its ClimbGuard to the ceiling
local function shelving(parent, r, high, lk, stock, front)
	local m = WB.model(parent, "Shelving")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local top = FLOOR + high
	if x1 - x0 > z1 - z0 then
		for _, x in { x0, x1 - 0.15 } do R(m, "End", x, z0, x + 0.15, z1, FLOOR, top, lk) end
	else
		for _, z in { z0, z1 - 0.15 } do R(m, "End", x0, z, x1, z + 0.15, FLOOR, top, lk) end
	end
	for k, y in { FLOOR + 0.5, FLOOR + 2.5, FLOOR + 4.5, top } do
		R(m, "Shelf", x0, z0, x1, z1, y - 0.1, y, lk)
		local row = stock and stock[k]
		if row then goodsRow(m, r, y, row, front) end
	end
	guard(m, "ClimbGuard", x0, z0, x1, z1, FLOOR, CEIL)
	return m
end
-- An open-backed wooden bread rack (Maple Market's), facing north: end panels, a base, four boards, a crown; two lots of
-- bread on each board; in its ClimbGuard
local function breadRack(parent, r, high, kinds, id)
	local m = WB.model(parent, "BreadRack")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local top = FLOOR + high
	for _, x in { x0, x1 - 0.2 } do R(m, "End", x, z0, x + 0.2, z1, FLOOR, top, L.rackWood) end
	R(m, "Base", x0 + 0.2, z0 + 0.1, x1 - 0.2, z1, FLOOR, FLOOR + 0.4, L.rackWood)
	R(m, "Crown", x0, z0, x1, z1, top - 0.3, top, L.rackWood)
	local w = (x1 - x0 - 0.4) / 2
	for i, y in { FLOOR + 0.4, FLOOR + 1.75, FLOOR + 3.1, FLOOR + 4.45 } do
		R(m, "Shelf", x0 + 0.2, z0 + 0.1, x1 - 0.2, z1 - 0.1, y, y + 0.1, L.rackWood)
		for k = 0, 1 do
			lib(m, kinds[(i + k - 1) % #kinds + 1], V(x0 + 0.2 + w * (k + 0.5), y + 0.1, (z0 + z1) / 2), N, { most = V(w - 0.2, 1.15, z1 - z0 - 0.4) }, "tiny", id)
		end
	end
	guard(m, "ClimbGuard", x0, z0, x1, z1, FLOOR, CEIL)
	return m
end
-- a cooling rack on wheels (The Copper Spoon's speed rack): two sides, six trays, loaves on every other; in its guard
local function speedRack(parent, r, high)
	local m = WB.model(parent, "SpeedRack")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	for _, x in { x0, x1 - 0.12 } do R(m, "Side", x, z0, x + 0.12, z1, FLOOR + 0.3, FLOOR + high, L.steel) end
	for k = 0, 5 do
		local y = FLOOR + 1.0 + k * 0.85
		R(m, "Tray", x0 + 0.12, z0 + 0.05, x1 - 0.12, z1 - 0.05, y, y + 0.06, L.tray)
		if k % 2 == 0 then R(m, "Loaves", x0 + 0.3, z0 + 0.3, x1 - 0.3, z1 - 0.3, y + 0.06, y + 0.36, L.crust) end
	end
	for _, x in { x0 + 0.06, x1 - 0.06 } do
		for _, z in { z0 + 0.2, z1 - 0.2 } do WB.disc(m, "Wheel", V(x, 0, z), 0.15, FLOOR, FLOOR + 0.3, L.blackFine) end
	end
	guard(m, "ClimbGuard", x0, z0, x1, z1, FLOOR, CEIL)
	return m
end
-- A steel cabinet (a proofer, a blast chiller, the rack oven): its body, a door on its front with a handle, o.window
-- (an OvenWindow), a lit display (Neon, no light), o.hood (that much of a hood on top); an unseen guard from its top to
-- the ceiling, so nobody gets up under it
local function cabinet(parent, name, r, high, front, o)
	o = o or {}
	local m = WB.model(parent, name)
	local dep = depthOf(r, front)
	local a0, a1 = spanOf(r, front)
	inR(m, "Body", r, front, 0.1, dep, nil, nil, FLOOR, FLOOR + high, L.steel)
	local d0, d1 = a0 + 0.15, a1 - 0.15
	inR(m, "Door", r, front, 0.02, 0.1, d0, d1, FLOOR + 0.3, FLOOR + high - 1.1, L.steel2)
	if o.window then inR(m, "OvenWindow", r, front, 0, 0.02, d0 + 0.5, d1 - 0.5, FLOOR + high * 0.35, FLOOR + high * 0.72, L.smoked) end
	inR(m, "Handle", r, front, -0.1, 0.02, d1 - 0.4, d1 - 0.25, FLOOR + high * 0.32, FLOOR + high * 0.62, L.chrome)
	inR(m, "Panel", r, front, 0.02, 0.1, d0, d1, FLOOR + high - 1.0, FLOOR + high - 0.2, L.blackPaint)
	inR(m, "Display", r, front, 0, 0.02, d0 + 0.3, d0 + 1.0, FLOOR + high - 0.75, FLOOR + high - 0.45, L.display)
	local top = FLOOR + high
	if o.hood then
		R(m, "Hood", r[1], r[2], r[3], r[4], top, top + o.hood, L.steel)
		top += o.hood
	end
	guard(m, "OverTop", r[1], r[2], r[3], r[4], top, CEIL)
	return m
end
-- Piazza Kitchen's wood-fired oven (P16; Julie's A, APPROVALS_2027-01-01 item 12): the library's
-- PizzaOvenSmoothPartsCandidate, made from parts (a matte clay dome and arch, a pale stone hearth, a brick base with its
-- logs, a black flue), centred in its place with its mouth to the room, at its own size (6 x 7.5 x 6.15), as in her
-- pictures. Solid. Its hearth is 3.35 up; from there to the ceiling an unseen guard over it all, so nobody climbs the
-- dome or stands on the arch. Its flue painted black, rgb(36, 33, 31) matte (no Metal: it reads brass on phones; the
-- grill's charcoal read brown on it in play). A warm light in its mouth,
-- as the plan has it, casting no shadow.
local OVEN, HEARTH = "PizzaOvenSmoothPartsCandidate", 3.35
local function pizzaOven(parent, r)
	local cx, cz = mid(r)
	local oven = lib(parent, OVEN, V(cx, FLOOR, cz), N, nil, "solid", "P16")
	if not oven then return nil end
	oven.Name = "PizzaOven"
	for _, d in oven:GetDescendants() do
		if d:IsA("BasePart") and d.Material == M.Metal then
			d.Color, d.Material, d.Reflectance = rgb(36, 33, 31), M.Plastic, 0
		end
	end
	local box, size = oven:GetBoundingBox()
	local c = box.Position
	local x0, z0, x1, z1 = c.X - size.X / 2, c.Z - size.Z / 2, c.X + size.X / 2, c.Z + size.Z / 2
	guard(oven, "ClimbGuard", x0, z0, x1, z1, FLOOR + HEARTH, CEIL)
	-- the light: in the mouth (its floor at the hearth, 1.1 in from the front), under the arch's top
	local glow = R(oven, "MouthGlow", cx - 0.1, z0 + 1.2, cx + 0.1, z0 + 1.4, FLOOR + HEARTH + 0.4, FLOOR + HEARTH + 0.6, GHOST)
	glow.CanQuery = false
	K.light(glow, nil, 1.4, 8, rgb(255, 150, 80))
	return piece(oven, "P16")
end
-- A cold room (The Copper Spoon's walk-ins) in r against the back wall and the side wall: white panels on its north
-- face (the door d0..d1 under a header) and on its open side `side` ("E" or "W"), its own lid at FLOOR + 9, strip
-- curtains in the door, shelving along its back, a lit panel (Neon, no light); an unseen guard over the lid
local function walkIn(parent, r, side, d0, d1, stock)
	local m = WB.model(parent, "ColdRoom")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local top = FLOOR + 9
	K.wall(m, "Panel", true, x0, x1, z0, z0 + 0.2, FLOOR, top, { { d0, d1, FLOOR, DOOR_TOP } }, L.panel)
	if side == "E" then R(m, "Panel", x1 - 0.2, z0 + 0.2, x1, z1, FLOOR, top, L.panel) else R(m, "Panel", x0, z0 + 0.2, x0 + 0.2, z1, FLOOR, top, L.panel) end
	R(m, "Lid", x0, z0, x1, z1, top - 0.2, top, L.panel)
	R(m, "ColdLight", x0 + 1.5, (z0 + z1) / 2 - 0.4, x1 - 1.5, (z0 + z1) / 2 + 0.4, top - 0.28, top - 0.2, L.panelGlow)
	curtain(m, z0 + 0.1, d0, d1)
	local i0, i1 = if side == "E" then x0 + 0.3 else x0 + 0.5, if side == "E" then x1 - 0.5 else x1 - 0.3
	shelving(m, { i0, z1 - 1.3, i1, z1 - 0.05 }, 6.5, L.steel, stock)
	guard(m, "OverTop", x0, z0, x1, z1, top, CEIL)
	return m
end
-- a hood over a range or a grill line in r, its front north and its back on the wall, y0..y1: an open canopy (a skirt on
-- its front and ends, a roof sloping to the room, a steel edge along its foot), under it a lit strip (Neon) and the grease
-- filters slanting up to the wall, in panels; a duct with a collar to the ceiling; an unseen guard over it. (It was one
-- box, which read as a block: Executive Development, 2027-01-01)
local function hood(parent, r, y0, y1, lk)
	local m = WB.model(parent, "Hood")
	lk = lk or L.steel
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local cx, top = (x0 + x1) / 2, y1 - 0.5
	R(m, "Canopy", x0, z0, x1, z0 + 0.08, y0, top, lk)
	R(m, "Canopy", x0, z0 + 0.08, x0 + 0.08, z1, y0, top, lk)
	R(m, "Canopy", x1 - 0.08, z0 + 0.08, x1, z1, y0, top, lk)
	R(m, "Canopy", x0, z0 + 0.08, x1, z1, top - 0.1, top, lk)
	R(m, "Canopy", x0, z0 + 0.8, x1, z1, top, y1, lk)
	Build.part(m, "CanopySlope", V(x1 - x0, y1 - top, 0.8), CFrame.new(cx, (top + y1) / 2, z0 + 0.4), with(lk, { class = "WedgePart" }))
	R(m, "Edge", x0 - 0.02, z0 - 0.02, x1 + 0.02, z0 + 0.06, y0, y0 + 0.12, with(L.steel2, FINE))
	R(m, "HoodLight", x0 + 0.4, z0 + 0.25, x1 - 0.4, z0 + 0.4, top - 0.14, top - 0.1, L.glow)
	-- the filters: from 1 off the wall, just above the foot, up to the wall under the roof
	local lo, hi = V(0, y0 + 0.2, z1 - 1.0), V(0, top - 0.15, z1 - 0.05)
	local run = hi - lo
	local tilt = CFrame.new(cx, (lo.Y + hi.Y) / 2, (lo.Z + hi.Z) / 2) * CFrame.Angles(-math.atan2(run.Y, run.Z), 0, 0)
	local w = x1 - x0 - 0.16
	Build.part(m, "Filters", V(w, 0.05, run.Magnitude), tilt, with(L.grate, FINE))
	local panels = math.max(1, math.floor(w / 1.6 + 0.5))
	for k = 1, panels - 1 do
		Build.part(m, "FilterSeam", V(0.06, 0.07, run.Magnitude), tilt * CFrame.new(-w / 2 + k * w / panels, 0, 0), with(L.chrome, FINE))
	end
	R(m, "Duct", cx - 1.0, z1 - 1.6, cx + 1.0, z1, y1, CEIL, lk)
	R(m, "DuctCollar", cx - 1.1, z1 - 1.7, cx + 1.1, z1, y1, y1 + 0.2, with(L.steel2, FINE))
	guard(m, "OverTop", x0, z0, x1, z1, y1, CEIL)
	return m
end
-- A dish station in r, its front `front`: a steel counter (the top at FLOOR + 3), two sinks let into it at one end and
-- a tap, a dishwasher's door under the other, a splashback on the wall; a rack from parts (dishRack, `fill` in it) on
-- the dishwasher's end, clear of the sinks
local function dishStation(parent, r, front, fill)
	local m = WB.model(parent, "DishStation")
	local dep = depthOf(r, front)
	local a0, a1 = spanOf(r, front)
	local top = FLOOR + 3.0
	inR(m, "Body", r, front, 0.05, dep, nil, nil, FLOOR, top - 0.15, L.steel)
	inR(m, "Top", r, front, 0, dep, nil, nil, top - 0.15, top, L.steel)
	local bw = math.min(1.2, (a1 - a0 - 0.9) / 3)
	for k = 0, 1 do
		local s0 = a0 + 0.3 + k * (bw + 0.15)
		local p = inR(m, "SinkRim", r, front, 0.35, dep - 0.35, s0, s0 + bw, top, top + 0.03, L.chrome)
		local c, h = p.CFrame.Position, p.Size / 2
		R(m, "Sink", c.X - h.X + 0.1, c.Z - h.Z + 0.1, c.X + h.X - 0.1, c.Z + h.Z - 0.1, top + 0.03, top + 0.04, L.sink)
	end
	local dw = math.min(2.0, (a1 - a0) / 2 - 0.2)
	inR(m, "DishwasherDoor", r, front, 0, 0.05, a1 - 0.2 - dw, a1 - 0.2, FLOOR + 0.3, top - 0.35, L.steel2)
	inR(m, "Handle", r, front, -0.1, 0, a1 - 0.2 - dw + 0.3, a1 - 0.5, top - 0.6, top - 0.5, L.chrome)
	inR(m, "Splashback", r, front, dep - 0.1, dep, nil, nil, top, FLOOR + 3.6, L.steel)
	-- the tap behind the bowls, reaching over them
	local tapS = a0 + 0.3 + bw + 0.075
	local dir = FACE[front]
	local tp = if front == "N" or front == "S" then V(tapS, 0, (r[2] + r[4]) / 2) else V((r[1] + r[3]) / 2, 0, tapS)
	tp -= dir * (dep / 2 - 0.25)
	tap(m, tp.X, tp.Z, top, dir)
	if fill then
		local sinksEnd = a0 + 0.3 + 2 * bw + 0.15
		local side = math.min(1.5, a1 - 0.1 - (sinksEnd + 0.05), dep - 0.6)
		local s = a1 - 0.1 - side / 2
		local alongX = front == "N" or front == "S"
		local at = if alongX then V(s, top, (r[2] + r[4]) / 2) else V((r[1] + r[3]) / 2, top, s)
		dishRack(m, at, side, alongX, fill)
	end
	return m
end
-- WB Grill's grill line (G14), its front north: a charbroiler, a griddle and two fryers on steel bases, under one black
-- hood
local function grillLine(parent, r)
	local m = WB.model(parent, "GrillLine")
	local z0, z1 = r[2], r[4]
	local base = FLOOR + 2.9
	local x = r[1]
	for _, u in { { "Charbroiler", 2.9 }, { "Griddle", 2.9 }, { "Fryer", 2.0 }, { "Fryer", 2.0 } } do
		local x0, x1 = x + 0.05, x + 0.05 + u[2]
		R(m, u[1], x0, z0, x1, z1, FLOOR, base, L.steel)
		R(m, "Controls", x0 + 0.1, z0 - 0.04, x1 - 0.1, z0, base - 0.55, base - 0.2, L.blackPaint)
		if u[1] == "Charbroiler" then
			R(m, "Embers", x0 + 0.2, z0 + 0.3, x1 - 0.2, z1 - 0.3, base, base + 0.03, L.ember)
			for k = 0, 6 do
				local gx = x0 + 0.3 + k * (x1 - x0 - 0.6) / 6
				R(m, "Grate", gx - 0.04, z0 + 0.25, gx + 0.04, z1 - 0.25, base + 0.03, base + 0.12, L.grate)
			end
		elseif u[1] == "Griddle" then
			R(m, "Plate", x0 + 0.1, z0 + 0.2, x1 - 0.1, z1 - 0.2, base, base + 0.08, L.grate)
		else
			R(m, "Oil", x0 + 0.3, z0 + 0.4, x1 - 0.3, z1 - 0.5, base, base + 0.02, L.oil)
			R(m, "Basket", x0 + 0.45, z0 + 0.55, x1 - 0.45, z1 - 0.65, base + 0.02, base + 0.3, L.cage)
			R(m, "BasketHandle", (x0 + x1) / 2 - 0.05, z0 + 0.1, (x0 + x1) / 2 + 0.05, z0 + 0.55, base + 0.25, base + 0.35, L.blackFine)
		end
		x = x1
	end
	hood(m, r, FLOOR + 7.6, FLOOR + 9.0, L.blackPaint)
	return m
end
-- a bottle standing at (x, z) on y
local function bottle(parent, x, z, y, lk, h)
	h = h or 0.9
	WB.disc(parent, "Bottle", V(x, 0, z), 0.13, y, y + h * 0.7, lk)
	WB.disc(parent, "Neck", V(x, 0, z), 0.05, y + h * 0.7, y + h, lk)
end
-- WB Grill's back bar (G10), against the east wall, facing west: black coolers with dark glass doors and cupboards under
-- an oak top; a mirror, two oak shelves of bottles and a cornice above; the shelves in an unseen guard over the top
local function backBar(parent, r)
	local m = WB.model(parent, "BackBar")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	R(m, "Cabinet", x0 + 0.05, z0, x1, z1, FLOOR, FLOOR + 3.0, L.blackPaint)
	for k = 0, 3 do R(m, "CoolerDoor", x0, z0 + 0.3 + k * 2.6, x0 + 0.05, z0 + 2.7 + k * 2.6, FLOOR + 0.3, FLOOR + 2.7, L.coolerDoor) end
	R(m, "Top", x0, z0, x1, z1, FLOOR + 3.0, FLOOR + 3.15, L.darkOak) -- (flush: the way behind the bar is the plan's)
	R(m, "Mirror", x1 - 0.05, z0 + 0.6, x1, z1 - 0.6, FLOOR + 3.6, FLOOR + 7.0, L.mirror)
	for _, z in { z0, z1 - 0.2 } do R(m, "Upright", x0 + 0.2, z, x1, z + 0.2, FLOOR + 3.15, FLOOR + 7.6, L.darkOak) end
	R(m, "Cornice", x0, z0, x1, z1, FLOOR + 7.6, FLOOR + 8.0, L.darkOak)
	local looks = { L.amberBottle, L.wineBottle, L.clearBottle }
	for i, y in { FLOOR + 4.3, FLOOR + 5.8 } do
		R(m, "Shelf", x0 + 0.3, z0 + 0.2, x1 - 0.05, z1 - 0.2, y - 0.1, y, L.darkOak)
		for k = 0, 11 do bottle(m, x0 + 0.65, z0 + 0.9 + k * 1.1, y, looks[(k + i) % 3 + 1], if k % 2 == 0 then 0.95 else 0.8) end
	end
	guard(m, "ClimbGuard", x0, z0, x1, z1, FLOOR + 3.15, CEIL)
	return m
end
-- the grill bar's beer taps (G11), black and oak, on the bar's top at y: a drip tray, the tower, its crossbar, three
-- spouts and three oak handles; walk-through
local function taps(parent, r, y)
	local m = WB.model(parent, "BeerTaps")
	local cx, cz = mid(r)
	R(m, "DripTray", r[1] + 0.1, r[2] + 0.1, r[3] - 0.1, r[4] - 0.1, y, y + 0.05, L.blackFine)
	R(m, "Tower", cx - 0.15, cz - 0.3, cx + 0.15, cz + 0.3, y + 0.05, y + 1.0, L.blackFine)
	R(m, "Crossbar", cx - 0.18, r[2] + 0.2, cx + 0.18, r[4] - 0.2, y + 1.0, y + 1.2, L.blackFine)
	for k = -1, 1 do
		local z = cz + k * 0.5
		R(m, "Spout", cx - 0.35, z - 0.04, cx - 0.18, z + 0.04, y + 0.9, y + 1.05, L.blackFine)
		R(m, "Handle", cx - 0.07, z - 0.07, cx + 0.07, z + 0.07, y + 1.2, y + 1.75, with(L.darkOak, FINE))
	end
	return m
end
-- Piazza Kitchen's wine rack (P11), on the west wall, facing east: walnut back, sides, a plinth and a crown; six boards
-- of bottles lying with their bases to the room; in its ClimbGuard
local function wineRack(parent, r)
	local m = WB.model(parent, "WineRack")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local top = FLOOR + 7.0
	R(m, "Back", x0, z0, x0 + 0.1, z1, FLOOR, top, L.walnut)
	for _, z in { z0, z1 - 0.15 } do R(m, "Side", x0, z, x1, z + 0.15, FLOOR, top, L.walnut) end
	R(m, "Plinth", x0 + 0.1, z0 + 0.15, x1, z1 - 0.15, FLOOR, FLOOR + 0.3, L.walnut)
	R(m, "Crown", x0, z0, x1 + 0.05, z1, top - 0.2, top, L.walnut)
	for k = 0, 5 do
		local y = FLOOR + 0.3 + k * 1.1
		if k > 0 then R(m, "Board", x0 + 0.1, z0 + 0.15, x1, z1 - 0.15, y - 0.08, y, L.walnut) end
		for j = 0, 8 do
			local z = z0 + 0.75 + j * (z1 - z0 - 1.5) / 8
			Build.part(m, "Bottle", V(0.8, 0.28, 0.28), CFrame.new(x0 + 0.55, y + 0.16, z), with(L.wineBottle, { shape = CYL }))
		end
	end
	guard(m, "ClimbGuard", x0, z0, x1, z1, FLOOR, CEIL)
	return m
end
-- a tiered cake stand on a display's top at y: a foot, a stem, the plate, and the cake (a library piece) on it
local function cakeStand(parent, x, z, y, kind, id)
	local m = WB.model(parent, "CakeStand")
	WB.disc(m, "Foot", V(x, 0, z), 0.4, y, y + 0.05, L.porcelain)
	WB.disc(m, "Stem", V(x, 0, z), 0.07, y + 0.05, y + 0.4, L.porcelain)
	WB.disc(m, "StandPlate", V(x, 0, z), 0.6, y + 0.4, y + 0.45, L.porcelain)
	lib(m, kind, V(x, y + 0.45, z), S, { most = V(1.1, 1.0, 1.1) }, "tiny", id)
	return m
end
-- a stack of cups on a top at y
local function cups(parent, x, z, y) return WB.disc(parent, "Cups", V(x, 0, z), 0.16, y, y + 0.7, L.cup) end
-- a toilet paper holder on a wall face at x (The Travel Center's), standing out along dir (1 east, -1 west)
local function paperHolder(parent, x, z, dir, alongX)
	local y = FLOOR + 2.2
	if alongX then -- on a wall along x (at z), out toward dir in z
		R(parent, "Plate", x - 0.32, z, x + 0.32, z + dir * 0.05, y - 0.12, y + 0.12, L.chrome)
		Build.part(parent, "Roll", V(0.4, 0.42, 0.42), CFrame.new(x, y, z + dir * 0.32), with(L.paper, { shape = CYL }))
		return
	end
	R(parent, "Plate", x, z - 0.32, x + dir * 0.05, z + 0.32, y - 0.12, y + 0.12, L.chrome)
	Build.part(parent, "Roll", V(0.4, 0.42, 0.42), CFrame.new(x + dir * 0.32, y, z) * CFrame.Angles(0, math.pi / 2, 0), with(L.paper, { shape = CYL }))
end
-- A toilet in a washroom's south-east corner (the plan's F20 and B23, Interior Design 2027-01-01): its back to the east
-- wall (x r[3]), facing west, at its library size; a grab bar on the south wall beside it (z r[4]) and one on the east
-- wall behind it, the paper holder on the south wall just in front of it; an unseen guard round it (its slanted bowl was
-- walked up onto)
local function sideToilet(parent, r, id)
	local _, _, foot = libIn(parent, "SawyerToilet", r, W, 3.2, "solid", id, { against = true })
	local x1, z1 = r[3], r[4]
	guard(parent, "OverToilet", foot[1], foot[2], foot[3], foot[4], FLOOR, CEIL)
	R(parent, "GrabBar", foot[1] + 0.3, z1 - 0.15, x1 - 0.2, z1, FLOOR + 2.8, FLOOR + 3.0, L.chrome)
	R(parent, "GrabBar", x1 - 0.15, foot[2] + 0.1, x1, foot[4] - 0.1, FLOOR + 3.3, FLOOR + 3.5, L.chrome)
	paperHolder(parent, foot[1] - 0.35, z1, -1, true)
end
-- One wide open stall, no stall door (Julie at the Travel Center, 2026-12-25), in r against the back wall (z r[4]),
-- its front north: the partition on its `side` ("E" or "W") from the floor's 0.6 to 6.4, the stall front's two short
-- pieces and the wide way in between, a header rail; the toilet on the back wall, grab bars, a paper holder; the unseen
-- guards over the stall's walls (to the ceiling) and round the toilet (the floor to the ceiling: its slanted bowl was
-- walked up onto).
local function openStall(parent, r, side, id)
	local m = WB.model(parent, "Stall")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local p0, p1 = if side == "E" then x1 - 0.15 else x0, if side == "E" then x1 else x0 + 0.15
	R(m, "Partition", p0, z0 + 0.15, p1, z1, FLOOR + 0.6, FLOOR + 6.4, L.stall)
	local wallX = if side == "E" then x0 else x1
	if side == "E" then
		R(m, "StallFront", x0, z0, x0 + 0.4, z0 + 0.15, FLOOR + 0.6, FLOOR + 6.4, L.stall)
		R(m, "StallFront", x1 - 0.5, z0, x1, z0 + 0.15, FLOOR + 0.6, FLOOR + 6.4, L.stall)
	else
		R(m, "StallFront", x1 - 0.4, z0, x1, z0 + 0.15, FLOOR + 0.6, FLOOR + 6.4, L.stall)
		R(m, "StallFront", x0, z0, x0 + 0.5, z0 + 0.15, FLOOR + 0.6, FLOOR + 6.4, L.stall)
	end
	R(m, "HeaderRail", x0, z0, x1, z0 + 0.15, FLOOR + 6.4, FLOOR + 6.55, L.chrome)
	local inner = if side == "E" then { x0, z0 + 0.15, p0, z1 } else { p1, z0 + 0.15, x1, z1 }
	local _, _, foot = libIn(m, "SawyerToilet", { inner[1] + 0.3, inner[4] - 3.0, inner[3] - 0.3, inner[4] }, N, 3.2, "solid", id, { against = true })
	local out = if side == "E" then 1 else -1 -- from the wall into the stall
	R(m, "GrabBar", wallX, -876.6, wallX + out * 0.15, -874.2, FLOOR + 2.8, FLOOR + 3.0, L.chrome)
	R(m, "GrabBar", foot[1], z1 - 0.15, foot[3], z1, FLOOR + 3.3, FLOOR + 3.5, L.chrome)
	paperHolder(m, wallX, -876.0, out)
	guard(m, "OverStall", x0, z0, x1, z0 + 0.15, FLOOR + 6.55, CEIL)
	guard(m, "OverStall", p0, z0 + 0.15, p1, z1, FLOOR + 6.4, CEIL)
	guard(m, "OverToilet", foot[1], foot[2], foot[3], foot[4], FLOOR, CEIL)
	return m
end
-- the washroom's vanity, mirror and hand dryer along the back wall (the plan's P23 and G19, Interior Design
-- 2027-01-01): SawyerVanity at its own 2.9 x 2.1, as in the Travel Center's restrooms, at r's `side` end ("W" or
-- "E"), its back on the wall; the mirror over it, the dryer on the wall past it, toward the stall
local VANITY = 2.9
local function vanityRow(parent, r, side, id)
	local m = WB.model(parent, "Vanity")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local v0 = if side == "W" then x0 + 0.2 else x1 - 0.2 - VANITY
	local _, top = libIn(m, "SawyerVanity", { v0, z0, v0 + VANITY, z1 }, N, 3.6, "solid", id, { against = true })
	local y0 = math.max(top + 0.2, FLOOR + 4.2)
	R(m, "Mirror", v0 + 0.25, z1 - 0.06, v0 + VANITY - 0.25, z1, y0, y0 + 2.8, L.mirror)
	local d0 = if side == "W" then v0 + VANITY + 0.9 else v0 - 0.9 - 0.7
	R(m, "HandDryer", d0, z1 - 0.25, d0 + 0.7, z1, FLOOR + 3.6, FLOOR + 4.6, L.whiteFine)
	return m
end
-- the menu board on a wall, its face north: a wood frame round a deep green board with cream letters (no prices)
local function menuBoard(parent, r, y0, y1, s)
	local m = WB.model(parent, "MenuBoard")
	local x0, z0, x1, z1 = r[1], r[2], r[3], r[4]
	local board = R(m, "Board", x0 + 0.2, z0 + 0.02, x1 - 0.2, z1, y0 + 0.2, y1 - 0.2, L.menuGreen)
	words(board, Enum.NormalId.Front, s, FONT.menu, rgb(244, 236, 214), 40)
	R(m, "Frame", x0, z0, x1, z1, y0, y0 + 0.2, L.oak)
	R(m, "Frame", x0, z0, x1, z1, y1 - 0.2, y1, L.oak)
	for _, x in { x0, x1 - 0.2 } do R(m, "Frame", x, z0, x + 0.2, z1, y0 + 0.2, y1 - 0.2, L.oak) end
	return m
end

----------------------------------------------------------------------------------------------------
-- The four places
----------------------------------------------------------------------------------------------------
local PLACE = {}
local piecePlace -- RestaurantRow's (a marked place for a piece still to come)

-- Fountain Coffee: the neighbourhood coffee house. Red brick inside, a green tiled counter with a marble top (the pastry
-- case in its west end, the till and the espresso machine on it, the pick-up end at the east), green glass pendants,
-- the nook's two soft chairs by the side window, the menu board over the back counter
function PLACE.coffee(m)
	walls(WB.model(m, "Walls"), "coffee")
	local fl = WB.model(m, "Floors")
	patch(fl, 41, -880.85, 57.85, -873, L.quarryCoffee)
	patch(fl, 58.15, -880.85, 69.5, -873, L.whiteTile)

	local g = WB.model(m, "Guests")
	for _, id in { "F1", "F2", "F3" } do cafeSet(g, id) end
	-- the counter's wiped length: from the pastry case to the pick-up end (the case has the west end)
	piece(counter(g, "Counter", { AT.F5[3], AT.F4[2], AT.F4[3], AT.F4[4] }, 3.6, L.tileGreen, L.marble, "N"), "F4")
	for _, id in { "F13", "F15" } do propPlace(piece(WB.model(g, "Chair"), id), "UrbanLivingArmchair", AT[id], FLOOR, 3.5, N, L.caramel) end

	local f = WB.model(m, "Front")
	piece(endPanel(f, AT.F8, 3.6, L.tileGreen, L.marble), "F8")
	endPanel(f, { AT.F8[3], AT.F4[2], AT.F5[1], AT.F4[4] }, 3.6, L.tileGreen, L.marble)
	piece(pastryCase(f, AT.F5, 4.4, L.tileGreen, L.marble, { "BakeryRollTray", "CateringCupcakes" }, "F5"), "F5")
	piece(lib(f, "TCPosTerminal", V(56.85, FLOOR + 3.6, -889.9), S, { most = V(1.1, 1.2, 1.0) }, "tiny", "F6"), "F6")
	-- the espresso machine: its group head to the barista (south), its depth across the counter, centred on it. No
	-- grinder: from parts it read as a black block beside it (Interior Design's 4d174fa0)
	piece(lib(f, "EspressoMachineCandidate", V(58.675, FLOOR + 3.6, -890.25), S, { most = V(1.6, 2.0, 2.3) }, "soft", "F7"), "F7")
	piece(endPanel(f, AT.F9, 3.6, L.tileGreen, L.marble), "F9")
	piece(flap(f, AT.F10, 3.6, L.oakDark, L.marble), "F10")
	piece(endPanel(f, AT["F10+"], 3.6, L.tileGreen, L.marble), "F10+")
	-- the back counter: the batch brewer, a sink, cups; the milk fridge under it, its front in the counter's
	local bc = piece(counter(f, "BackCounter", AT.F11, 3.6, L.oakDark, L.marble, "N", { gap = { 59.85, 61.85 } }), "F11")
	local fridge = libIn(bc, "CateringMiniFridge", { 59.9, -883.08, 61.8, -881.25 }, N, 3.35, "solid", "F11", { flush = true })
	if not fridge then
		R(bc, "FridgeDoor", 59.9, -883.18, 61.8, -883.08, FLOOR + 0.1, FLOOR + 3.35, L.steel)
		R(bc, "FridgeHandle", 60.05, -883.28, 60.2, -883.18, FLOOR + 1.6, FLOOR + 2.8, L.chrome)
	end
	lib(bc, "TCCoffeeBrewer", V(57.0, FLOOR + 3.6, -882.2), N, { scale = 0.75, most = V(1.6, 2.6, 1.8) }, "tiny", "F11")
	sink(bc, 58.3, -882.9, 59.7, -881.6, FLOOR + 3.6)
	tap(bc, 59.0, -881.4, FLOOR + 3.6, N)
	for k = 0, 2 do cups(bc, 60.5 + k * 0.45, -882.2, FLOOR + 3.6) end
	piece(menuBoard(f, AT.F12, FLOOR + 8, FLOOR + 11, MENU), "F12")
	-- the nook: the side table and its lamp (the light is ours: the catalogue's lamp is unlit), the Morning Coffee print
	piece(propPlace(f, "UrbanLivingSideTable", AT.F14, FLOOR, 3.72, N, L.sideTable), "F14")
	local glow = R(f, "NookLampLight", 45.7, -883.2, 45.9, -883.0, FLOOR + 2.9, FLOOR + 3.1, GHOST)
	glow.CanQuery = false
	K.light(glow, nil, 0.6, 10, rgb(255, 214, 160))
	piece(propPlace(f, "MorningCoffeePrint", AT.F16, FLOOR + 5.0, 3.0, N, L.print), "F16")
	-- green glass pendants: over the three tables (5.35 over their tops) and the counter
	for _, id in { "F1", "F2", "F3" } do
		local x, z = mid(AT[id])
		pendant(f, x, z, FLOOR + 7.95, "glass")
	end
	for _, x in { 57.0, 60.6 } do pendant(f, x, -890.25, FLOOR + 7.95, "glass") end

	local k = WB.model(m, "Kitchen")
	local f17 = piece(WB.model(k, "OvenAndWorktable"), "F17")
	worktable(f17, "OvenStand", { 41.1, -880.85, 44.1, -878.55 }, L.steel, 2.0)
	local combi = { most = V(2.9, 3.4, 2.2) }
	lib(f17, "CateringCombi", V(42.6, FLOOR + 2.0, -879.7), S, combi, "solid", "F17")
	local cs = measure("CateringCombi", combi)
	guard(f17, "OverTop", 41.1, -880.85, 44.1, -878.55, FLOOR + 2.0 + (if cs then cs.Y else 3.4), CEIL)
	worktable(f17, "Worktable", { 44.3, -880.85, 47.6, -878.55 })
	handWash(f17, { 48.0, -880.85, 49.6, -879.55 }, "S")
	piece(shelving(k, AT.F18, 6.5, L.steel, STOCK.coffee), "F18")
	piece(dishStation(k, AT.F19, "W"), "F19")
	ceilingLight(k, 49.0, -876.8, 3, 1.2)

	local wr = WB.model(m, "Washroom")
	washroomDoor(wr, 64.5, 68.5, -881.0, L.doorGreen, "RESTROOM")
	-- (Interior Design, 2027-01-01: the toilet in the corner, its back to the east wall, at its library size)
	sideToilet(wr, AT.F20, "F20")
	local _, top = libIn(wr, "SawyerVanity", AT.F21, E, 3.6, "solid", "F21", { against = true })
	local my = math.max(top + 0.2, FLOOR + 4.2)
	R(wr, "Mirror", 58.15, -879.35, 58.21, -876.85, my, my + 2.8, L.mirror)
	R(wr, "HandDryer", 60.7, -873.25, 61.4, -873.0, FLOOR + 3.6, FLOOR + 4.6, L.whiteFine)
	ceilingLight(wr, 63.8, -877.0, 2.4, 1.2)
	washroomGuards(wr, 58.15, -880.85, 69.5, -873)
end

-- Buttercup Bakery: the country bakery. Whitewash, powder-blue panelling, a check floor; cakes and loaves in both front
-- windows; the long counter across the shop (bread rack, cake case, pastry case, the till counter, pastry case, the
-- wrapping counter, the butter-yellow flap, bread rack); the bakehouse behind glass; white enamel dome pendants
function PLACE.bakery(m)
	local wm = WB.model(m, "Walls")
	walls(wm, "bakery")
	-- the side walls' powder-blue panelling and its white rail: a lining, walk-through (the wall behind it stops you),
	-- so the doors' clear areas stay the plan's
	for _, s in { { 70.5, 70.56, 70.6 }, { 109.44, 109.5, 109.4 } } do
		R(wm, "Panelling", s[1], -904, s[2], -889, FLOOR, FLOOR + 3.4, with(L.powder, FINE))
		R(wm, "PanelRail", math.min(s[1], s[3]), -904, math.max(s[2], s[3]), -889, FLOOR + 3.4, FLOOR + 3.55, with(L.white, FINE))
		local f0 = if s[3] > s[2] then s[2] else s[1] - 0.03 -- (its face to the room)
		beadRow(wm, { f0, -904, f0 + 0.03, -889 }, "W", 0.03, -904, -889, FLOOR, FLOOR + 3.4, L.powderLine)
	end
	local fl = WB.model(m, "Floors")
	checks(fl, 70.5, -904, 109.5, -889, 15, 6, L.check)
	patch(fl, 70.5, -888.7, 109.5, -879.15, L.bakeTile)
	patch(fl, 70.5, -878.85, 100.85, -873, L.bakeTile)
	patch(fl, 101.15, -878.85, 109.5, -873, L.whiteTile)

	local g = WB.model(m, "Guests")
	for _, id in { "B1", "B2" } do piece(counter(g, "Display", AT[id], 2.6, L.beadboard, L.butcher, "S", { beads = L.beadLine }), id) end
	for _, id in { "B6", "B8" } do piece(counter(g, "Counter", AT[id], 3.4, L.beadboard, L.butcher, "N", { beads = L.beadLine }), id) end

	local f = WB.model(m, "Front")
	-- the window displays' goods on their other 13: their ends by the front door stay bare, full depth (Gameplay's yes)
	local top = FLOOR + 2.6
	cakeStand(f, 72.2, -903.25, top, "CateringCake", "B1")
	lib(f, "BakeryLoafRow", V(75.6, top, -903.25), S, { most = V(2.6, 1.2, 1.3) }, "tiny", "B1")
	cakeStand(f, 79.0, -903.25, top, "CateringCupcakes", "B1")
	lib(f, "BakeryLoafRow", V(81.9, top, -903.25), S, { most = V(2.6, 1.2, 1.3) }, "tiny", "B1")
	cakeStand(f, 98.1, -903.25, top, "CateringCakeSmall", "B2")
	lib(f, "BakeryRollTray", V(101.2, top, -903.25), S, { most = V(2.6, 1.0, 1.3) }, "tiny", "B2")
	cakeStand(f, 104.2, -903.25, top, "CateringMacarons", "B2")
	lib(f, "BakeryRollTray", V(107.3, top, -903.25), S, { most = V(2.6, 1.0, 1.3) }, "tiny", "B2")
	local BREAD = { "BakeryLoafRow", "BakeryRollTray", "BakeryBaguettes" }
	piece(breadRack(f, AT.B3, 6.2, BREAD, "B3"), "B3")
	local b4 = piece(WB.model(f, "CakeDisplay"), "B4")
	local _, t4, fp4 = libIn(b4, "CateringDisplay", AT.B4, N, 4.5, "solid", "B4")
	guard(b4, "OverTop", fp4[1], fp4[2], fp4[3], fp4[4], t4, CEIL)
	piece(pastryCase(f, AT.B5, 4.4, L.powder, L.white, { "CateringMacarons", "CateringCupcakes" }, "B5", L.powderLine), "B5")
	-- the till at the back of its counter, so the front stays bare for wiping
	piece(lib(f, "TCPosTerminal", V(88.7, FLOOR + 3.4, -894.55), S, { most = V(1.0, 1.2, 0.9) }, "tiny", "B6"), "B6")
	piece(pastryCase(f, AT.B7, 4.4, L.powder, L.white, { "BakeryRollTray", "CateringCakeSmall" }, "B7", L.powderLine), "B7")
	-- the wrapping counter's paper bags, scale and buttercup-yellow cake boxes, all at its back
	local wrap = piece(WB.model(f, "Wrapping"), "B8")
	-- (a pile of flat paper bags and one standing open, printed in butter yellow, in place of one kraft block:
	-- Executive Development, 2027-01-01)
	paperBags(wrap, 94.85, -894.8, FLOOR + 3.4)
	R(wrap, "Scale", 96.6, -894.9, 97.5, -894.2, FLOOR + 3.4, FLOOR + 3.6, L.whiteFine)
	R(wrap, "ScalePlate", 96.7, -894.85, 97.4, -894.25, FLOOR + 3.6, FLOOR + 3.65, L.chrome)
	R(wrap, "ScaleDisplay", 96.85, -894.93, 97.25, -894.9, FLOOR + 3.44, FLOOR + 3.56, L.blackFine)
	for n = 0, 2 do cakeBox(wrap, 99.4 + n * 0.04, -895.0, 100.6 + n * 0.04, -894.15, FLOOR + 3.4 + n * 0.55, 0.55) end
	piece(flap(f, AT.B9, 3.4, L.butter, L.butcher), "B9")
	piece(breadRack(f, AT.B10, 6.2, BREAD, "B10"), "B10")
	for _, x in { 77.5, 90.0, 102.5 } do pendant(f, x, -899.5, FLOOR + 8.1, "dome") end
	for _, x in { 87.25, 97.75 } do pendant(f, x, -895.25, FLOOR + 8.1, "dome") end

	local k = WB.model(m, "Kitchen")
	piece(cabinet(k, "RackOven", AT.B11, 8.2, "E", { window = true, hood = 0.8 }), "B11")
	local b12 = piece(WB.model(k, "DeckOven"), "B12")
	local _, t12 = libIn(b12, "CateringDeckOven", AT.B12, N, 6.0, "solid", "B12", { against = true })
	guard(b12, "OverTop", AT.B12[1], AT.B12[2], AT.B12[3], AT.B12[4], t12, CEIL)
	piece(cabinet(k, "Proofer", AT.B13, 6.5, "N", { window = true }), "B13")
	piece(handWash(k, AT.B14, "N"), "B14")
	piece(cabinet(k, "BlastChiller", AT.B15, 6.5, "N"), "B15")
	local b16 = piece(WB.model(k, "Mixer"), "B16")
	local _, t16, fp16 = libIn(b16, "CateringMixer", AT.B16, S, 4.5, "solid", "B16")
	guard(b16, "OverTop", fp16[1], fp16[2], fp16[3], fp16[4], t16, CEIL)
	local b17 = piece(worktable(k, "ShapingBench", AT.B17, L.oakTop, 3.0, true), "B17")
	for _, x in { 81.5, 84.5, 87.5 } do WB.disc(b17, "FlourBin", V(x, 0, -887.45), 0.55, FLOOR, FLOOR + 1.7, L.tub) end
	local b18 = piece(worktable(k, "DecoratingBench", AT.B18, L.white), "B18")
	lib(b18, "CateringDecorating", V(95.0, FLOOR + 3.0, -887.45), S, { most = V(3.0, 2.0, 2.2) }, "tiny", "B18")
	piece(speedRack(k, AT.B19, 6.2), "B19")
	piece(shelving(k, AT.B20, 6.5, L.steel, STOCK.bakery), "B20")
	local b21 = piece(worktable(k, "DispatchTable", AT.B21, L.white), "B21")
	for n = 0, 3 do
		local x = 72.5 + n * 1.35
		cakeBox(b21, x, -878.6, x + 1.2, -877.5, FLOOR + 3.0, 0.55)
		if n % 2 == 1 then cakeBox(b21, x + 0.03, -878.6, x + 1.23, -877.5, FLOOR + 3.55, 0.55) end
	end
	lib(b21, "CateringCake", V(78.0, FLOOR + 3.0, -877.95), S, { most = V(1.2, 1.2, 1.4) }, "tiny", "B21")
	lib(b21, "CateringCupcakes", V(79.0, FLOOR + 3.0, -877.95), S, { most = V(0.9, 0.8, 1.4) }, "tiny", "B21")
	piece(shelving(k, AT.B22, 6.5, L.steel, STOCK.cold), "B22")
	curtain(k, -879.0, 94, 98)
	ceilingLight(k, 82.0, -884.2, 3, 1.2)
	ceilingLight(k, 98.5, -884.2, 3, 1.2)
	ceilingLight(k, 81.0, -875.9, 2.4, 1.2)
	ceilingLight(k, 96.5, -875.9, 2.4, 1.2)

	local wr = WB.model(m, "Washroom")
	washroomDoor(wr, 101.5, 105.5, -879.0, L.doorWhite, "STAFF")
	-- (Interior Design, 2027-01-01: both on the east wall, facing the open floor inside the door, at their library sizes)
	sideToilet(wr, AT.B23, "B23")
	local _, top = libIn(wr, "SawyerVanity", AT.B24, W, 3.6, "solid", "B24", { against = true })
	local my = math.max(top + 0.2, FLOOR + 4.2)
	R(wr, "Mirror", 109.44, -878.55, 109.5, -876.15, my, my + 2.8, L.mirror)
	R(wr, "HandDryer", 106.5, -878.85, 107.2, -878.6, FLOOR + 3.6, FLOOR + 4.6, L.whiteFine)
	ceilingLight(wr, 105.3, -876.0, 2.4, 1.2)
	washroomGuards(wr, 101.15, -878.85, 109.5, -873)
end

-- Piazza Kitchen: the family trattoria round its oven. Olive-green leather banquettes under the arched doors' glass, six
-- laid tables (cream cloths, cream chargers, green napkins), the wine rack, the marble pass with the pizza bar's stools
-- before the open kitchen; terracotta pendants; the Lemons and Olive Branch prints. The oven's place stays empty.
function PLACE.trattoria(m)
	walls(WB.model(m, "Walls"), "trattoria")
	local fl = WB.model(m, "Floors")
	patch(fl, 110.5, -883.5, 139.85, -873, L.quarryPiazza)
	patch(fl, 140.15, -881.85, 149.5, -873, L.creamFloor)

	local g = WB.model(m, "Guests")
	-- the 12 loose chairs: two at each laid table, on the room's side, facing it
	for _, id in { "P3", "P4", "P5", "P6", "P7", "P8" } do
		local r = AT[id]
		local cx = (r[1] + r[3]) / 2
		for _, dx in { -1.125, 1.125 } do
			local c = lib(g, "CafeChair", V(cx + dx, FLOOR, r[4] + 1.05), N, { height = 3.1 }, "soft", id .. "+")
			if c then
				c.Name = "Chair"
				c:SetAttribute("PlanId", id .. "+")
			end
		end
	end
	local band = { L.terracotta, 1.0, 0.7 }
	piece(counter(g, "Counter", AT.P12, 3.6, L.creamTile, L.marble, "N", { band = band }), "P12")
	piece(counter(g, "Counter", AT["P13+"], 3.6, L.creamTile, L.marble, "N", { band = band }), "P13+")
	for n = 0, 7 do stool(g, V(122.125 + n * 2.25, FLOOR, -887.1), S, "P14") end

	local f = WB.model(m, "Front")
	piece(bench(f, "Banquette", AT.P1, 3.8, "S", L.olive, L.walnut, 3), "P1")
	piece(bench(f, "Banquette", AT.P2, 3.8, "S", L.olive, L.walnut, 3), "P2")
	local settings = piece(WB.model(f, "PlaceSettings"), "P10")
	for _, id in { "P3", "P4", "P5", "P6", "P7", "P8" } do
		local r = AT[id]
		piece(laidTable(f, r), id)
		local cx, y = (r[1] + r[3]) / 2, FLOOR + 2.6
		for _, dx in { -1.125, 1.125 } do
			Hospitality.placeSetting(settings, V(cx + dx, y, r[2] + 0.62), y, S, SETTING) -- the banquette's two, facing south
			Hospitality.placeSetting(settings, V(cx + dx, y, r[4] - 0.62), y, N, SETTING) -- the chairs' two
		end
	end
	piece(wineRack(f, AT.P11), "P11")
	piece(flap(f, AT.P13, 3.6, L.creamTile, L.marble), "P13")
	-- on the pass, behind its front: potted herbs, olive oil, a stack of plates (P12's end stays clear for Meals Out).
	-- The herbs are the library's HousePlant, 0.65 tall, each turned its own way (seen in Studio, 2027-01-01: it reads as
	-- a pot of basil; the balls that stood for them didn't look real)
	local pass = piece(WB.model(f, "OnThePass"), "P15")
	local y = FLOOR + 3.6
	for i, x in { 124.6, 128.0, 132.0, 135.4 } do
		local a = i * 1.9
		lib(pass, "HousePlant", V(x, y, -884.75), V(math.sin(a), 0, math.cos(a)), { height = 0.65 }, "tiny", "P15")
	end
	for _, x in { 126.3, 133.7 } do
		WB.disc(pass, "OliveOil", V(x, 0, -884.75), 0.1, y, y + 0.5, L.oilGlass)
		WB.disc(pass, "Neck", V(x, 0, -884.75), 0.04, y + 0.5, y + 0.7, L.oilGlass)
	end
	WB.disc(pass, "Plates", V(130.0, 0, -884.75), 0.24, y, y + 0.4, L.porcelain)
	for _, p in PRINTS do piece(propPlace(f, p[1], AT[p[2]], FLOOR + 5.1, p[3], W, L.print), p[2]) end
	for _, id in { "P3", "P4", "P5", "P6", "P7", "P8" } do
		local x, z = mid(AT[id])
		pendant(f, x, z, FLOOR + 7.95, "clay")
	end
	for _, x in { 125.5, 134.5 } do pendant(f, x, -884.75, FLOOR + 7.95, "clay") end

	local k = WB.model(m, "Kitchen")
	pizzaOven(k, AT.P16) -- Julie's A (APPROVALS_2027-01-01 item 12), with the light in its mouth
	piece(walkIn(k, AT.P17, "E", 111.5, 115.5, STOCK.cold), "P17")
	local p18 = piece(WB.model(k, "RangeAndHood"), "P18")
	libIn(p18, "CateringRange", AT.P18, N, 3.6, "solid", "P18", { against = true })
	hood(p18, AT.P18, FLOOR + 7.6, FLOOR + 9.0)
	local p19 = piece(WB.model(k, "Combi"), "P19")
	local _, t19 = libIn(p19, "CateringCombi", AT.P19, N, 6.0, "solid", "P19", { against = true })
	guard(p19, "OverTop", AT.P19[1], AT.P19[2], AT.P19[3], AT.P19[4], t19, CEIL)
	piece(dishStation(k, AT.P20, "S", "plates"), "P20")
	piece(shelving(k, AT.P21, 6.5, L.steel, STOCK.trattoria, W), "P21")
	ceilingLight(k, 119.0, -879.5, 3, 1.2)
	ceilingLight(k, 133.0, -879.5, 3, 1.2)

	local wr = WB.model(m, "Washroom")
	washroomDoor(wr, 140.15, 144.5, -882.0, L.doorOlive, "RESTROOM")
	piece(openStall(wr, AT.P22, "W", "P22"), "P22")
	piece(vanityRow(wr, AT.P23, "W", "P23"), "P23")
	ceilingLight(wr, 144.8, -877.4, 2.4, 1.2)
	washroomGuards(wr, 140.15, -881.85, 149.5, -873)
end

-- WB Grill: the grill bar. Dark brick, oxblood booths back to back on the west wall, two high tables in the big window,
-- the dark oak bar inside the door with its back bar, the open grill behind its counter and glass guard; black cage
-- pendants
function PLACE.grill(m)
	walls(WB.model(m, "Walls"), "grill")
	local fl = WB.model(m, "Floors")
	patch(fl, 161.3, -883.5, 189, -873, L.quarryGrill)
	patch(fl, 150.5, -881.85, 161.0, -873, L.greyTile)

	local g = WB.model(m, "Guests")
	for _, id in { "G2", "G4" } do piece(pedestalTable(g, "Table", AT[id], 2.6, L.butcher, L.blackPaint, 2), id) end
	local g5 = AT.G5
	piece(pedestalTable(g, "Table", { g5[1], g5[2], 167.25, g5[4] }, 3.6, L.butcher, L.blackPaint, 2), "G5")
	piece(pedestalTable(g, "Table", { 167.25, g5[2], g5[3], g5[4] }, 3.6, L.butcher, L.blackPaint, 2), "G5")
	for n = 0, 3 do
		local x = 163.3125 + n * 2.625
		stool(g, V(x, FLOOR, -903.1), S, "G5+")
		stool(g, V(x, FLOOR, -898.4), N, "G5+")
	end
	for n = 0, 4 do stool(g, V(180.2, FLOOR, -896.04 + n * 2.12), E, "G9") end
	for n = 0, 4 do stool(g, V(162.6 + n * 2.2, FLOOR, -887.1), S, "G13") end
	piece(counter(g, "Bar", AT.G6, 3.8, L.blackPaint, L.darkOak, "W", { nose = 0.3, panels = 5 }), "G6")
	piece(counter(g, "Counter", AT.G12, 3.8, L.charBrick, L.darkOak, "N", { top = 0.3 }), "G12")

	local f = WB.model(m, "Front")
	piece(bench(f, "BoothBench", AT.G1, 4.4, "S", L.oxblood, L.darkOak), "G1")
	piece(bench(f, "BoothBench", AT["G2+"], 4.4, "N", L.oxblood, L.darkOak), "G2+")
	piece(bench(f, "BoothBench", AT.G3, 4.4, "S", L.oxblood, L.darkOak), "G3")
	piece(bench(f, "BoothBench", AT["G4+"], 4.4, "N", L.oxblood, L.darkOak), "G4+")
	-- the bar's foot rail, under its top's overhang; its ends and its flap
	R(f, "FootRail", 181.32, -897.4, 181.46, -886.2, FLOOR + 0.5, FLOOR + 0.64, L.rail)
	piece(endPanel(f, AT.G7, 3.8, L.blackPaint, L.darkOak), "G7")
	piece(flap(f, AT.G8, 3.8, L.blackPaint, L.darkOak), "G8")
	piece(endPanel(f, AT["G8+"], 3.8, L.blackPaint, L.darkOak), "G8+")
	piece(backBar(f, AT.G10), "G10")
	piece(taps(f, AT.G11, FLOOR + 3.8), "G11")
	-- the grill counter's glass guard, along its back edge (outside the counter, so its top reads right)
	local gg = piece(WB.model(f, "GlassGuard"), "G12")
	R(gg, "GuardGlass", 161.2, -883.72, 183.6, -883.62, FLOOR + 3.8, FLOOR + 5.2, L.guardGlass)
	for _, x in { 161.25, 172.4, 183.55 } do R(gg, "GuardPost", x - 0.05, -883.75, x + 0.05, -883.59, FLOOR + 3.8, FLOOR + 5.25, L.blackFine) end
	for _, z in { -896.15, -893.25, -890.35, -887.45 } do pendant(f, 182.55, z, FLOOR + 8.7, "cage") end
	for _, id in { "G2", "G4" } do
		local x, z = mid(AT[id])
		pendant(f, x, z, FLOOR + 8.2, "cage")
	end
	for _, x in { 163.9, 167.25, 170.6 } do pendant(f, x, -900.75, FLOOR + 8.7, "cage") end

	local k = WB.model(m, "Kitchen")
	piece(grillLine(k, AT.G14), "G14")
	local g15 = piece(WB.model(k, "RangeAndCombi"), "G15")
	libIn(g15, "CateringRange", { 161.3, -883.5, 164.3, -879.8 }, E, 3.6, "solid", "G15", { against = true })
	local _, tc = libIn(g15, "CateringCombi", { 161.3, -879.7, 164.3, -876.0 }, E, 6.0, "solid", "G15", { against = true })
	guard(g15, "OverTop", 161.3, -879.7, 164.3, -876.0, tc, CEIL)
	piece(walkIn(k, AT.G16, "W", 184.4, 188.4, STOCK.cold), "G16")
	piece(dishStation(k, AT.G17, "N", "glasses"), "G17")
	ceilingLight(k, 166.4, -879.2, 3, 1.2)
	ceilingLight(k, 180.0, -880.2, 3, 1.2)

	local wr = WB.model(m, "Washroom")
	washroomDoor(wr, 156.0, 160.0, -882.0, L.doorBlack, "RESTROOM")
	piece(openStall(wr, AT.G18, "E", "G18"), "G18")
	piece(vanityRow(wr, AT.G19, "E", "G19"), "G19")
	ceilingLight(wr, 155.75, -877.4, 2.4, 1.2)
	washroomGuards(wr, 150.5, -881.85, 161.0, -873)
end

----------------------------------------------------------------------------------------------------
-- The section
----------------------------------------------------------------------------------------------------
-- ctx (RestaurantRow's): places, placeModel(p), section(parent, name), piecePlace(parent, piece, at, facing, attrs).
-- Returns the parts and the note RestaurantRow.build prints.
function Inside.build(ctx)
	table.clear(missing)
	table.clear(scaled)
	tinted = 0
	piecePlace = ctx.piecePlace
	local n, per = 0, {}
	for _, p in ctx.places do
		local m = ctx.section(ctx.placeModel(p), "Inside")
		PLACE[p.key](m)
		local c = WB.finish(m)
		n += c
		local lights = 0
		for _, d in m:GetDescendants() do
			if d:IsA("Light") then lights += 1 end
		end
		table.insert(per, string.format("%s %d parts, %d lights", p.name, c, lights))
	end
	local miss = {}
	for kind, c in missing do table.insert(miss, kind .. " x" .. c) end
	table.sort(miss)
	local note = table.concat(per, "; ") .. string.format("; %d stools tinted", tinted)
	if #miss > 0 then note ..= "; NOT IN THE LIBRARY: " .. table.concat(miss, ", ") end
	if #scaled > 0 then note ..= "; scaled down to fit: " .. table.concat(scaled, ", ") end
	return n, note
end

return Inside
