-- (Interior Design, 2026-12-31) Restaurant Row's four insides, furnished on paper: Fountain Coffee,
-- Buttercup Bakery, Piazza Kitchen and WB Grill (site 17). Julie approved the row as drawn on 2026-12-31
-- ("approve the restaurant row drawings", APPROVALS_2026-12-31.md item 6; picture 48). This lays out each
-- place's furniture where World can build it, checks the walking rules, prints each place's piece list,
-- and draws picture 51. A plan only: nothing in the game reads it, and it builds and generates nothing.
--   lune run tools/westbridge-plan/restaurant-row-interiors
-- Writes docs/world/westbridge/51-restaurant-row-interiors.svg. The plan is
-- docs/world/RESTAURANT_ROW_INTERIORS.md.
--
-- Studs, world x and z as World's downtown-sites.luau (north is -Z, drawn up; the fronts face the square
-- at z -905, the backs at z -872). Rects are { x0, z0, x1, z1 }. The shells are World's: the outer walls
-- taken as 1 thick (inside faces at z -904 and -873; the party walls 69.5 to 70.5, 109.5 to 110.5 and
-- 149.5 to 150.5; the west wall's face at 41, the east wall's at 189), inside walls 0.3. If World's
-- builder makes them otherwise, change the faces here and run it again.
--
-- The rules (DOWNTOWN_SITES_17_18_22.md 1.3 and 1.6, Executive Development 2026-12-31):
--   guests' aisles 6, measured from where the chairs and stools go (each chair zone keeps 0.5 to pull out);
--   4 behind counters and in the kitchens; doors 4 wide or more with a clear area 5 deep and the door's
--   width plus 1 each side, inside (and both sides of inside doors); a clear 6 x 3 just inside each back
--   door, in one room (kept 6 x 5 here, the door's clear area); the way from the front door to every
--   table never goes behind a counter; swept floors no darker than about RGB 145 (lightness 60) and
--   ways of 5 or more; chairs walk-through; under 16 lights a place.

local fs = require("@lune/fs")

local OUT = "docs/world/westbridge/51-restaurant-row-interiors.svg"
local STEP = 0.1

----------------------------------------------------------------------------------------------------
-- The four places
----------------------------------------------------------------------------------------------------
-- Piece kinds:
--   "table"  a table top or booth table: solid, and must be reached (its seats are counted)
--   "chairs" where chairs or stools stand (walk-through, but the 6 aisles are measured from it)
--   "solid"  stands on the floor (counters, cases, racks, ovens, sofas, booth benches)
--   "gate"   a counter flap: a shut half door (World builds them shut, so no prompt clashes with the
--            wiping jobs); staff reach behind every counter from the back door
--   "flat"   on a counter, wall or ceiling: no footprint (drawn as a mark)
-- status: "have" (in the shared library, the home catalog or a builder), "parts" (built from parts,
-- in a builder), "new" (generated, and kept by Julie on 2026-12-31, item 14: in Studio, hidden, under the
-- name its lib gives), "waits" (the all-clay pizza oven: its place stays empty until Julie says yes to its
-- pictures, APPROVALS_2026-12-31 item 19).
-- face: the way the piece's front looks (N is toward the square).

local PLACES = {}

----------------------------------------------------------------------------------------------------
-- Fountain Coffee (x 40 to 70): the neighbourhood coffee house
----------------------------------------------------------------------------------------------------
table.insert(PLACES, {
	key = "coffee", name = "Fountain Coffee", feel = "the neighbourhood coffee house",
	box = { 41, -904, 69.5, -873 },
	walls = {
		{ 41, -881.15, 51, -880.85 }, -- the counter's back wall: the staff door 51 to 55, the washroom's 64.5 to 68.5
		{ 55, -881.15, 64.5, -880.85 },
		{ 68.5, -881.15, 69.5, -880.85 },
		{ 57.85, -880.85, 58.15, -873 }, -- kitchen | washroom
	},
	rooms = {
		{ "guest", "the café", { 41, -904, 69.5, -881.15 } },
		{ "staff", "behind the counter", { 50.9, -889, 62.0, -881.15 } },
		{ "staff", "the kitchen and store", { 41, -880.85, 57.85, -873 } },
		{ "wc", "the washroom", { 58.15, -880.85, 69.5, -873 } },
	},
	floors = {
		{ "the café and behind the counter", "honey oak boards", { 200, 170, 128 }, true },
		{ "the kitchen and store", "pale grey quarry tiles", { 198, 195, 188 } },
		{ "the washroom", "white tiles", { 234, 232, 226 } },
	},
	front = { door = { 41, 46 }, clear = { 41, -904, 47, -899 } },
	back = { door = { 51, 55 }, clear = { 50, -878, 56, -873 }, drop = { 50, -876, 56, -873 } },
	clears = {
		{ "the staff door, counter side", { 50.9, -886.15, 56, -881.15 } },
		{ "the staff door, kitchen side", { 50, -880.85, 56, -875.85 } },
		{ "the washroom door, café side", { 63.5, -886.15, 69.5, -881.15 } },
		{ "the washroom door, inside", { 63.5, -880.85, 69.5, -875.85 } },
	},
	targets = { { "the till, from the café", { 55.7, -892.0, 58.0, -891.5 } }, { "the pick-up end", { 60.8, -892.0, 62.0, -891.5 } } },
	lights = { { "pendants over the café tables (green glass shades)", 3 }, { "pendants over the counter", 2 }, { "the nook's table lamp", 1 }, { "the kitchen", 1 }, { "the washroom", 1 } },
	pieces = {
		-- three café sets by the front windows (Bridge Square's, as on the terrace: marble tops, green and rattan chairs)
		{ id = "F1", name = "café table for four", r = { 50.495, -902.505, 53.505, -899.495 }, kind = "table", set = "t1", seats = 4, status = "have", lib = "CafeTable (3.01 across), 4 CafeChair (Bridge Square), set out from the table's real size", face = "-", high = 2.6 },
		{ id = "", name = "its chairs", r = { 48.5, -904, 55.5, -897.65 }, kind = "chairs", set = "t1" },
		{ id = "F2", name = "café table for four", r = { 57.495, -902.505, 60.505, -899.495 }, kind = "table", set = "t2", seats = 4, status = "have", lib = "CafeTable (3.01 across), 4 CafeChair (Bridge Square), set out from the table's real size", face = "-", high = 2.6 },
		{ id = "", name = "its chairs", r = { 55.5, -904, 62.5, -897.65 }, kind = "chairs", set = "t2" },
		{ id = "F3", name = "café table for four", r = { 64.495, -902.505, 67.505, -899.495 }, kind = "table", set = "t3", seats = 4, status = "have", lib = "CafeTable (3.01 across), 4 CafeChair (Bridge Square), set out from the table's real size", face = "-", high = 2.6 },
		{ id = "", name = "its chairs", r = { 62.5, -904, 69.5, -897.65 }, kind = "chairs", set = "t3" },
		-- the counter: a deep green tiled front, a pale marble-look top
		{ id = "F4", name = "the counter (green tiled front, pale marble-look top)", r = { 50.9, -891.5, 62.0, -889.0 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 3.6 },
		{ id = "F5", name = "pastry case, in the counter (glass front, chilled; the bakery trays and cakes inside)", r = { 51.2, -891.5, 55.7, -889.0 }, kind = "flat", status = "parts", lib = "parts: the pastry case (see the note); BakeryRollTray, CateringCupcakes in it", face = "N", high = 4.4 },
		{ id = "F6", name = "till", r = { 56.3, -890.4, 57.4, -889.4 }, kind = "flat", status = "have", lib = "TCPosTerminal", face = "S" },
		{ id = "F7", name = "espresso machine, on the counter", r = { 57.8, -891.4, 60.6, -889.1 }, kind = "flat", status = "new", lib = "EspressoMachineCandidate (1.55 wide, 2.24 deep), centred on the counter's depth; no grinder (from parts it read as a black block)", face = "S" },
		{ id = "F8", name = "the counter's west end panel", r = { 50.6, -891.5, 50.9, -881.15 }, kind = "solid", status = "parts", lib = "parts", high = 3.6 },
		{ id = "F9", name = "the counter's east end", r = { 62.0, -891.5, 62.3, -886.7 }, kind = "solid", status = "parts", lib = "parts", high = 3.6 },
		{ id = "F10", name = "the counter flap (a half door, 3 wide)", r = { 62.0, -886.7, 62.3, -883.7 }, kind = "gate", status = "parts", lib = "parts", high = 3.6 },
		{ id = "", name = "the back counter's east end", r = { 62.0, -883.7, 62.3, -881.15 }, kind = "solid", status = "parts", lib = "parts", high = 3.6 },
		{ id = "F11", name = "back counter (batch brewer, sink, cups; the milk fridge under it)", r = { 56.0, -883.2, 62.0, -881.15 }, kind = "solid", status = "parts", lib = "parts; TCCoffeeBrewer, CateringMiniFridge", face = "N", high = 3.6 },
		{ id = "F12", name = "the menu board, on the wall over the back counter (8 to 11 up)", r = { 53.0, -881.3, 61.0, -881.15 }, kind = "flat", status = "parts", lib = "the shared menu board builder", face = "N" },
		-- the nook: two soft chairs by the side window, facing into the café
		{ id = "F13", name = "soft chair (caramel leather)", r = { 41.0, -885.05, 44.4, -881.15 }, kind = "solid", seats = 1, status = "have", lib = "UrbanLivingArmchair (home catalog)", face = "N", high = 3.5, access = true },
		{ id = "F14", name = "side table and lamp (its place runs out to the chairs' fronts)", r = { 44.4, -885.05, 47.2, -881.15 }, kind = "solid", status = "have", lib = "UrbanLivingSideTable (home catalog)", face = "N", high = 3.7 },
		{ id = "F15", name = "soft chair (caramel leather)", r = { 47.2, -885.05, 50.6, -881.15 }, kind = "solid", seats = 1, status = "have", lib = "UrbanLivingArmchair (home catalog)", face = "N", high = 3.5, access = true },
		{ id = "F16", name = "the Morning Coffee print, over the side table", r = { 44.3, -881.3, 47.3, -881.15 }, kind = "flat", status = "have", lib = "MorningCoffeePrint (the home wall prints)", face = "N" },
		-- the kitchen and store
		{ id = "F17", name = "combi oven on a stand, worktable, hand-wash basin", r = { 41.0, -880.85, 49.8, -878.55 }, kind = "solid", status = "have", lib = "CateringCombi; the worktable and basin from parts", face = "S", high = 3.6 },
		{ id = "F18", name = "store shelving (beans, cups, syrups, milk crates)", r = { 41.0, -874.3, 49.8, -873.0 }, kind = "solid", status = "parts", lib = "Copper Spoon's shelving (code)", face = "N", high = 6.5 },
		{ id = "F19", name = "dish station (two-bowl sink, glass washer, rack shelf)", r = { 56.0, -880.85, 57.85, -873.0 }, kind = "solid", status = "parts", lib = "parts", face = "W", high = 3.6 },
		-- the washroom
		{ id = "F20", name = "toilet, grab bars (in the corner, its back to the east wall)", r = { 66.6, -875.8, 69.5, -873.0 }, kind = "solid", status = "have", lib = "SawyerToilet (1.6 wide, 2.9 deep), GrabBar on the back wall beside it", face = "W", high = 3.2 },
		{ id = "F21", name = "vanity and mirror", r = { 58.15, -879.6, 60.3, -876.6 }, kind = "solid", status = "have", lib = "SawyerVanity (2.9 along the wall, 2.1 deep)", face = "E", high = 3.6 },
	},
})

----------------------------------------------------------------------------------------------------
-- Buttercup Bakery (x 70 to 110): the country bakery
----------------------------------------------------------------------------------------------------
table.insert(PLACES, {
	key = "bakery", name = "Buttercup Bakery", feel = "the country bakery",
	box = { 70.5, -904, 109.5, -873 },
	walls = {
		{ 70.5, -889.0, 104.5, -888.7 }, -- the glass wall into the bakehouse; its glazed door 104.5 to 108.5
		{ 108.5, -889.0, 109.5, -888.7 },
		{ 70.5, -879.15, 86.5, -878.85 }, -- the back rooms' wall: doors 86.5 to 90.5, 94 to 98, 101.5 to 105.5
		{ 90.5, -879.15, 94, -878.85 },
		{ 98, -879.15, 101.5, -878.85 },
		{ 105.5, -879.15, 109.5, -878.85 },
		{ 91.85, -878.85, 92.15, -873 }, -- dispatch | cold room
		{ 100.85, -878.85, 101.15, -873 }, -- cold room | washroom
	},
	rooms = {
		{ "guest", "the shop", { 70.5, -904, 109.5, -894.0 } },
		{ "staff", "behind the counter", { 70.5, -894.0, 109.5, -889.0 } },
		{ "staff", "the bakehouse", { 70.5, -888.7, 109.5, -879.15 } },
		{ "staff", "cake dispatch and store", { 70.5, -878.85, 91.85, -873 } },
		{ "staff", "the cold room", { 92.15, -878.85, 100.85, -873 } },
		{ "wc", "the staff washroom", { 101.15, -878.85, 109.5, -873 } },
	},
	floors = {
		{ "the shop and behind the counter", "cream and powder-blue checks", { 178, 201, 218 }, true, { 238, 231, 214 } },
		{ "the bakehouse, dispatch and cold room", "light grey tiles", { 200, 198, 192 } },
		{ "the washroom", "white tiles", { 234, 232, 226 } },
	},
	front = { door = { 87.5, 92.5 }, clear = { 86.5, -904, 93.5, -899 } },
	back = { door = { 81, 85 }, clear = { 80, -878, 86, -873 }, drop = { 80, -876, 86, -873 } },
	clears = {
		{ "the glazed door, counter side", { 103.5, -894.0, 109.5, -889.0 } },
		{ "the glazed door, bakehouse side", { 103.5, -888.7, 109.5, -883.7 } },
		{ "the dispatch door, bakehouse side", { 85.5, -884.15, 91.5, -879.15 } },
		{ "the dispatch door, dispatch side", { 85.5, -878.85, 91.5, -873.85 } },
		{ "the cold room door, bakehouse side", { 93, -884.15, 99, -879.15 } },
		{ "the cold room door, inside", { 93, -878.85, 99, -873.85 } },
		{ "the washroom door, bakehouse side", { 100.5, -884.15, 106.5, -879.15 } },
		{ "the washroom door, inside", { 101.15, -878.85, 106.5, -873.85 } },
	},
	targets = { { "the till, from the shop", { 85.0, -897.0, 89.5, -896.5 } }, { "the cake case", { 75.5, -897.0, 80.0, -896.5 } }, { "the west bread rack", { 70.5, -897.0, 75.5, -896.5 } }, { "the east bread rack", { 104.0, -897.0, 109.5, -896.5 } } },
	lights = { { "pendants over the shop (white enamel domes)", 3 }, { "pendants over the counter", 2 }, { "the bakehouse", 2 }, { "dispatch", 1 }, { "the cold room", 1 }, { "the washroom", 1 } },
	pieces = {
		{ id = "B1", name = "window display: tiered cake stands, loaves", r = { 70.5, -904, 86.0, -902.5 }, kind = "solid", status = "parts", lib = "a low shelf from parts; CateringCake, CateringCupcakes, BakeryLoafRow on its west 13; its east 2.5 (x 83.5 to 86) left bare for wiping", face = "N", high = 2.6 },
		{ id = "B2", name = "window display: tiered cake stands, loaves", r = { 94.0, -904, 109.5, -902.5 }, kind = "solid", status = "parts", lib = "a low shelf from parts; CateringCakeSmall, CateringMacarons, BakeryRollTray on its east 13; its west 2.5 (x 94 to 96.5) left bare for wiping", face = "N", high = 2.6 },
		{ id = "B3", name = "bread rack, open-backed (loaves, rolls, baguettes)", r = { 70.5, -896.5, 75.5, -894.0 }, kind = "solid", status = "have", lib = "Maple Market's wooden racks (code) with BakeryLoafRow, BakeryRollTray, BakeryBaguettes", face = "N", high = 6.2 },
		{ id = "B4", name = "cake case", r = { 75.5, -896.5, 80.0, -894.0 }, kind = "solid", status = "have", lib = "CateringDisplay", face = "N", high = 4.5 },
		{ id = "B5", name = "pastry case", r = { 80.0, -896.5, 85.0, -894.0 }, kind = "solid", status = "parts", lib = "parts: the pastry case (see the note); CateringMacarons, CateringCupcakes in it", face = "N", high = 4.4 },
		{ id = "B6", name = "the counter with the till (white beadboard front, butcher-block top)", r = { 85.0, -896.5, 89.5, -894.0 }, kind = "solid", status = "parts", lib = "parts; TCPosTerminal on it", face = "N", high = 3.4 },
		{ id = "B7", name = "pastry case", r = { 89.5, -896.5, 94.5, -894.0 }, kind = "solid", status = "parts", lib = "parts: the pastry case; BakeryRollTray, CateringCakeSmall in it", face = "N", high = 4.4 },
		{ id = "B8", name = "wrapping counter (cake boxes, scale, paper bags)", r = { 94.5, -896.5, 101.0, -894.0 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 3.4 },
		{ id = "B9", name = "the counter flap (butter-yellow half door, 3 wide)", r = { 101.0, -896.5, 104.0, -894.0 }, kind = "gate", status = "parts", lib = "parts", high = 3.4 },
		{ id = "B10", name = "bread rack, open-backed", r = { 104.0, -896.5, 109.5, -894.0 }, kind = "solid", status = "have", lib = "Maple Market's wooden racks (code), as B3", face = "N", high = 6.2 },
		{ id = "B11", name = "rack oven", r = { 70.5, -883.65, 75.0, -879.15 }, kind = "solid", status = "parts", lib = "Copper Spoon's RackOven (parts in its builder: save it as a piece)", face = "E", high = 9.0 },
		{ id = "B12", name = "deck oven", r = { 75.0, -882.15, 81.0, -879.15 }, kind = "solid", status = "have", lib = "CateringDeckOven", face = "N", high = 6.0 },
		{ id = "B13", name = "proofer", r = { 81.0, -882.15, 84.6, -879.15 }, kind = "solid", status = "parts", lib = "Copper Spoon's Proofer (parts: save it as a piece)", face = "N", high = 6.5 },
		{ id = "B14", name = "hand-wash basin", r = { 91.6, -880.6, 92.9, -879.15 }, kind = "solid", status = "parts", lib = "Copper Spoon's handWash (code)", face = "N", high = 3.2 },
		{ id = "B15", name = "blast chiller", r = { 106.6, -882.15, 109.5, -879.15 }, kind = "solid", status = "parts", lib = "Copper Spoon's BlastChiller (parts: save it as a piece)", face = "N", high = 6.5 },
		{ id = "B16", name = "dough mixer", r = { 99.0, -888.7, 101.6, -886.2 }, kind = "solid", status = "have", lib = "CateringMixer", face = "S", high = 4.5 },
		{ id = "B17", name = "shaping bench (oak top, flour bins under), the bakers facing the glass", r = { 79.5, -888.7, 91.0, -886.2 }, kind = "solid", status = "parts", lib = "parts (Copper Spoon's worktable, an oak top)", face = "S", high = 3.0 },
		{ id = "B18", name = "decorating bench (white top; the turntable and piping station on it)", r = { 91.0, -888.7, 99.0, -886.2 }, kind = "solid", status = "parts", lib = "a bench from parts; CateringDecorating on it", face = "S", high = 3.0 },
		{ id = "B19", name = "cooling rack on wheels", r = { 101.6, -888.7, 103.2, -886.45 }, kind = "solid", status = "parts", lib = "Copper Spoon's SpeedRack (parts)", face = "S", high = 6.2 },
		{ id = "B20", name = "store shelving (flour, sugar, boxes)", r = { 70.5, -878.85, 72.0, -873 }, kind = "solid", status = "parts", lib = "Copper Spoon's shelving and sacks (code)", face = "E", high = 6.5 },
		{ id = "B21", name = "cake dispatch table (buttercup-yellow cake boxes)", r = { 72.0, -878.85, 79.7, -877.05 }, kind = "solid", status = "parts", lib = "parts; CateringCake, CateringCupcakes", face = "S", high = 3.0 },
		{ id = "B22", name = "cold room racks", r = { 99.35, -878.85, 100.85, -873 }, kind = "solid", status = "parts", lib = "Copper Spoon's shelving (code)", face = "W", high = 6.5 },
		{ id = "B23", name = "toilet, grab bars (in the corner, its back to the east wall)", r = { 106.6, -875.6, 109.5, -873 }, kind = "solid", status = "have", lib = "SawyerToilet (1.6 wide, 2.9 deep), GrabBar on the back wall beside it", face = "W", high = 3.2 },
		{ id = "B24", name = "vanity and mirror, on the east wall", r = { 107.4, -878.8, 109.5, -875.9 }, kind = "solid", status = "have", lib = "SawyerVanity (2.9 along the wall, 2.1 deep)", face = "W", high = 3.6 },
	},
})

----------------------------------------------------------------------------------------------------
-- Piazza Kitchen (x 110 to 150): the family trattoria round its oven
----------------------------------------------------------------------------------------------------
table.insert(PLACES, {
	key = "trattoria", name = "Piazza Kitchen", feel = "the family trattoria round its oven",
	box = { 110.5, -904, 149.5, -873 },
	walls = {
		{ 139.85, -883.5, 140.15, -873 }, -- the washroom's west wall (the kitchen's east side)
		{ 144.5, -882.15, 149.5, -881.85 }, -- the washroom's north wall: the door 140.15 to 144.5
	},
	rooms = {
		{ "guest", "the dining room", { 110.5, -904, 149.5, -882.15 } },
		{ "staff", "the open kitchen", { 110.5, -883.5, 139.85, -873 } },
		{ "wc", "the washroom", { 140.15, -881.85, 149.5, -873 } },
	},
	floors = {
		{ "the dining room", "pale cotto (terracotta) tiles", { 220, 164, 126 }, true },
		{ "the open kitchen", "light grey quarry tiles", { 196, 194, 188 } },
		{ "the washroom", "cream tiles", { 236, 230, 218 } },
	},
	front = { door = { 127.5, 132.5 }, clear = { 126.5, -904, 133.5, -899 } },
	back = { door = { 133, 137 }, clear = { 132, -878, 138, -873 }, drop = { 132, -876, 138, -873 } },
	clears = {
		{ "the washroom door, dining side", { 140.15, -887.15, 145.5, -882.15 } },
		{ "the washroom door, inside", { 140.15, -881.85, 145.5, -876.85 } },
		{ "the cold room door", { 110.5, -883.5, 116.5, -878.5 } },
		{ "the pass flap, kitchen side", { 116, -883.5, 121, -878.5 } },
		{ "the pass flap, dining side", { 116, -891, 121, -886 } },
	},
	targets = {},
	lights = { { "pendants over the banquette tables (terracotta shades)", 6 }, { "pendants over the pizza bar", 2 }, { "a warm light in the oven's mouth (with the oven)", 1 }, { "the kitchen", 2 }, { "the washroom", 1 } },
	pieces = {
		-- the banquettes along the front, below the arched doors' glass; three tables for four on each
		{ id = "P1", name = "banquette (olive-green leather, high back)", r = { 110.5, -904, 126.3, -902 }, kind = "solid", status = "parts", lib = "parts", face = "S", high = 3.8 },
		{ id = "P2", name = "banquette (olive-green leather, high back)", r = { 133.7, -904, 149.5, -902 }, kind = "solid", status = "parts", lib = "parts", face = "S", high = 3.8 },
		{ id = "P3", name = "table for four (cream cloth to the top's edge; the banquette seats two)", r = { 110.5, -902, 115.0, -899.5 }, kind = "table", set = "w1", seats = 4, status = "parts", lib = "parts; 2 CafeChair (Bridge Square)", high = 2.6 },
		{ id = "", name = "its two chairs", r = { 110.5, -899.5, 115.0, -897.0 }, kind = "chairs", set = "w1" },
		{ id = "P4", name = "table for four", r = { 115.0, -902, 119.5, -899.5 }, kind = "table", set = "w2", seats = 4, status = "parts", lib = "parts; 2 CafeChair (Bridge Square)", high = 2.6 },
		{ id = "", name = "its two chairs", r = { 115.0, -899.5, 119.5, -897.0 }, kind = "chairs", set = "w2" },
		{ id = "P5", name = "table for four", r = { 119.5, -902, 124.0, -899.5 }, kind = "table", set = "w3", seats = 4, status = "parts", lib = "parts; 2 CafeChair (Bridge Square)", high = 2.6 },
		{ id = "", name = "its two chairs", r = { 119.5, -899.5, 124.0, -897.0 }, kind = "chairs", set = "w3" },
		{ id = "P6", name = "table for four", r = { 136.0, -902, 140.5, -899.5 }, kind = "table", set = "e1", seats = 4, status = "parts", lib = "parts; 2 CafeChair (Bridge Square)", high = 2.6 },
		{ id = "", name = "its two chairs", r = { 136.0, -899.5, 140.5, -897.0 }, kind = "chairs", set = "e1" },
		{ id = "P7", name = "table for four", r = { 140.5, -902, 145.0, -899.5 }, kind = "table", set = "e2", seats = 4, status = "parts", lib = "parts; 2 CafeChair (Bridge Square)", high = 2.6 },
		{ id = "", name = "its two chairs", r = { 140.5, -899.5, 145.0, -897.0 }, kind = "chairs", set = "e2" },
		{ id = "P8", name = "table for four", r = { 145.0, -902, 149.5, -899.5 }, kind = "table", set = "e3", seats = 4, status = "parts", lib = "parts; 2 CafeChair (Bridge Square)", high = 2.6 },
		{ id = "", name = "its two chairs", r = { 145.0, -899.5, 149.5, -897.0 }, kind = "chairs", set = "e3" },
		{ id = "P9", name = "chairs, 12 (green bistro chairs with rattan seats)", r = { 111.0, -899.0, 111.1, -898.9 }, kind = "flat", status = "have", lib = "CafeChair (Bridge Square)" },
		{ id = "P10", name = "place settings, 24 (a cream ceramic charger, green napkins)", r = { 111.2, -901.0, 111.3, -900.9 }, kind = "flat", status = "have", lib = "Hospitality.placeSetting, its charger not Metal" },
		{ id = "P11", name = "wine rack on the west wall", r = { 110.5, -897.0, 111.5, -886.0 }, kind = "solid", status = "parts", lib = "parts", face = "E", high = 7.0 },
		-- the pass: a marble counter across the room, the pizza bar's stools before the oven
		{ id = "P12", name = "the pass counter (white marble-look top, cream tiles with a terracotta band)", r = { 110.5, -886.0, 117.0, -883.5 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 3.6 },
		{ id = "P13", name = "the pass flap (3 wide)", r = { 117.0, -886.0, 120.0, -883.5 }, kind = "gate", status = "parts", lib = "parts", high = 3.6 },
		{ id = "", name = "the pass counter, the pizza bar", r = { 120.0, -886.0, 139.85, -883.5 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 3.6 },
		{ id = "P14", name = "pizza bar stools, 8", r = { 121.0, -888.0, 139.0, -886.0 }, kind = "chairs", set = "bar", seats = 8, status = "new", lib = "8 BarStoolCandidate, the seat deep oxblood", access = true },
		{ id = "P15", name = "basil in small terracotta pots, olive oil, a stack of plates on the pass", r = { 124.0, -885.0, 136.0, -884.5 }, kind = "flat", status = "parts", lib = "parts" },
		-- the open kitchen, seen over the pass
		{ id = "P16", name = "wood-fired pizza oven (its mouth to the room)", r = { 123.5, -879.0, 129.5, -873.0 }, kind = "solid", status = "waits", lib = "PizzaOvenTerracottaCandidate with its top repainted: an all-clay dome and arch on a brick base. The place stays empty until Julie says yes", face = "N", high = 8.0 },
		{ id = "P17", name = "cold room (white panels, a door on its north face)", r = { 110.5, -878.5, 116.5, -873.0 }, kind = "solid", status = "parts", lib = "Copper Spoon's WalkIns (parts)", face = "N", high = 9.0 },
		{ id = "P18", name = "range under a hood", r = { 116.5, -876.0, 120.5, -873.0 }, kind = "solid", status = "have", lib = "CateringRange; the hood from parts", face = "N", high = 9.0 },
		{ id = "P19", name = "combi oven", r = { 120.5, -876.0, 123.5, -873.0 }, kind = "solid", status = "have", lib = "CateringCombi", face = "N", high = 6.0 },
		{ id = "P20", name = "dish station (sink, dishwasher, racks)", r = { 135.6, -883.5, 139.85, -881.2 }, kind = "solid", status = "parts", lib = "parts (its racks too: EventDishCrates, 4.15 tall, would sit on it at 0.29)", face = "S", high = 3.6 },
		{ id = "P21", name = "dry store shelf (flour, tins, wine)", r = { 138.3, -881.2, 139.85, -873.0 }, kind = "solid", status = "parts", lib = "Copper Spoon's shelving (code)", face = "W", high = 6.5 },
		-- the washroom: one wide open stall, no stall door (Julie at the Travel Center, 2026-12-25)
		{ id = "P22", name = "one wide open stall, no stall door (its toilet on the back wall)", r = { 145.5, -878.9, 149.5, -873.0 }, kind = "solid", status = "parts", lib = "parts: the Travel Center's one open stall (restroom()), its unseen guards and CameraZone; SawyerToilet, GrabBar", face = "N", high = 7.0 },
		{ id = "P23", name = "vanity, mirror and hand dryer", r = { 140.15, -875.1, 145.4, -873.0 }, kind = "solid", status = "have", lib = "SawyerVanity (2.9 × 2.1), as in the Travel Center's restrooms; the mirror and hand dryer from parts", face = "N", high = 3.6 },
		{ id = "P24", name = "the Lemons in a Bowl print, over the way to the washroom", r = { 149.35, -895.0, 149.5, -892.0 }, kind = "flat", status = "have", lib = "LemonsPrint (the home wall prints), 5.9 to 9 up", face = "W" },
		{ id = "P25", name = "the Olive Branch print, over the way to the washroom", r = { 149.35, -890.3, 149.5, -887.3 }, kind = "flat", status = "have", lib = "OliveBranchPrint (the home wall prints), 5.9 to 9 up", face = "W" },
	},
})

----------------------------------------------------------------------------------------------------
-- WB Grill (x 150 to 190): the grill bar
----------------------------------------------------------------------------------------------------
table.insert(PLACES, {
	key = "grill", name = "WB Grill", feel = "the grill bar",
	box = { 150.5, -904, 189, -873 },
	walls = {
		{ 161.0, -883.5, 161.3, -873 }, -- the washroom's east wall (the kitchen's west side)
		{ 150.5, -882.15, 156.0, -881.85 }, -- the washroom's north wall: the door 156 to 160
		{ 160.0, -882.15, 161.0, -881.85 },
	},
	rooms = {
		{ "guest", "the dining room and bar", { 150.5, -904, 189, -882.15 } },
		{ "staff", "behind the bar", { 183.8, -897.6, 189, -883.5 } },
		{ "staff", "the open grill and kitchen", { 161.3, -883.5, 189, -873 } },
		{ "wc", "the washroom", { 150.5, -881.85, 161.0, -873 } },
	},
	floors = {
		{ "the dining room and behind the bar", "light polished concrete", { 186, 183, 177 }, true },
		{ "the open grill and kitchen", "grey quarry tiles", { 194, 192, 186 } },
		{ "the washroom", "pale grey tiles", { 230, 228, 224 } },
	},
	front = { door = { 182.5, 187.5 }, clear = { 181.5, -904, 188.5, -899 } },
	back = { door = { 173, 177 }, clear = { 172, -878, 178, -873 }, drop = { 172, -876, 178, -873 } },
	clears = {
		{ "the washroom door, dining side", { 155.0, -887.15, 161.0, -882.15 } },
		{ "the washroom door, inside", { 155.0, -881.85, 161.0, -876.85 } },
		{ "the cold room door", { 182.9, -883.5, 188.9, -878.5 } },
		{ "the bar flap, behind the bar", { 183.8, -897.6, 187.8, -892.6 } },
	},
	targets = {},
	lights = { { "pendants over the bar (black cages)", 4 }, { "pendants over the booths", 2 }, { "pendants over the long table", 3 }, { "the grill line and kitchen", 2 }, { "the washroom", 1 } },
	pieces = {
		-- two booths along the west wall, back to back
		{ id = "G1", name = "booth bench (oxblood leather, high back)", r = { 150.5, -904, 155.0, -902.0 }, kind = "solid", status = "parts", lib = "parts", face = "S", high = 4.4 },
		{ id = "G2", name = "booth table for four (butcher-block oak, black base)", r = { 150.5, -902.0, 155.0, -899.5 }, kind = "table", set = "b1", seats = 4, status = "parts", lib = "parts", high = 2.6, access = true },
		{ id = "", name = "booth bench", r = { 150.5, -899.5, 155.0, -897.5 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 4.4 },
		{ id = "G3", name = "booth bench (back to back with the first booth's)", r = { 150.5, -897.5, 155.0, -895.5 }, kind = "solid", status = "parts", lib = "parts", face = "S", high = 4.4 },
		{ id = "G4", name = "booth table for four", r = { 150.5, -895.5, 155.0, -893.0 }, kind = "table", set = "b2", seats = 4, status = "parts", lib = "parts", high = 2.6, access = true },
		{ id = "", name = "booth bench", r = { 150.5, -893.0, 155.0, -891.0 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 4.4 },
		-- the long high table in the big window
		{ id = "G5", name = "two high tables for four, end to end in the window (butcher-block tops, black bases)", r = { 162.0, -902.0, 172.5, -899.5 }, kind = "table", set = "h1", seats = 8, status = "parts", lib = "parts; 8 BarStoolCandidate round them, the seat deep oxblood", high = 3.6 },
		{ id = "", name = "its stools, four a side", r = { 162.0, -904, 172.5, -897.5 }, kind = "chairs", set = "h1" },
		-- the bar along the east wall, inside the door
		{ id = "G6", name = "the bar (dark oak top, black panelled front, a dark foot rail)", r = { 181.3, -897.6, 183.8, -886.0 }, kind = "solid", status = "parts", lib = "parts", face = "W", high = 3.8 },
		{ id = "G7", name = "the bar's north end", r = { 181.3, -897.9, 184.0, -897.6 }, kind = "solid", status = "parts", lib = "parts", high = 3.8 },
		{ id = "G8", name = "the bar flap (3 wide)", r = { 184.0, -897.9, 187.0, -897.6 }, kind = "gate", status = "parts", lib = "parts", high = 3.8 },
		{ id = "", name = "the bar's north end", r = { 187.0, -897.9, 189.0, -897.6 }, kind = "solid", status = "parts", lib = "parts", high = 3.8 },
		{ id = "G9", name = "bar stools, 5", r = { 179.3, -897.1, 181.3, -886.5 }, kind = "chairs", set = "bar", seats = 5, status = "new", lib = "5 BarStoolCandidate, the seat deep oxblood", access = true },
		{ id = "G10", name = "back bar (oak shelves, bottles, a mirror, beer coolers under)", r = { 187.8, -897.6, 189.0, -883.5 }, kind = "solid", status = "parts", lib = "parts", face = "W", high = 8.0 },
		{ id = "G11", name = "beer taps on the bar (black and oak)", r = { 182.0, -893.0, 183.0, -891.0 }, kind = "flat", status = "parts", lib = "parts" },
		-- the open grill at the back, seen over its counter; the chef's counter stools along it
		{ id = "G12", name = "the grill counter (dark brick front, thick oak ledge, a glass guard)", r = { 161.0, -886.0, 183.8, -883.5 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 3.8 },
		{ id = "G13", name = "chef's counter stools, 5, facing the fire", r = { 161.5, -888.0, 172.5, -886.0 }, kind = "chairs", set = "chef", seats = 5, status = "new", lib = "5 BarStoolCandidate, the seat deep oxblood", access = true },
		{ id = "G14", name = "the grill line: charcoal grill, griddle, two fryers, under one black hood", r = { 161.3, -876.0, 171.5, -873.0 }, kind = "solid", status = "parts", lib = "Copper Spoon's Charbroiler, Griddle, Fryers, Hood (parts: save them as a piece)", face = "N", high = 9.0 },
		{ id = "G15", name = "range and combi oven, side by side on the west wall", r = { 161.3, -883.5, 164.3, -876.0 }, kind = "solid", status = "have", lib = "CateringRange, CateringCombi", face = "E", high = 6.0 },
		{ id = "G16", name = "cold room (white panels, a door on its north face)", r = { 182.8, -878.5, 189.0, -873.0 }, kind = "solid", status = "parts", lib = "Copper Spoon's WalkIns (parts)", face = "N", high = 9.0 },
		{ id = "G17", name = "dish station (sink, dishwasher, glass racks)", r = { 178.3, -875.3, 182.8, -873.0 }, kind = "solid", status = "parts", lib = "parts (its racks too: EventGlassRacks, 3.55 tall, would sit on it at 0.34)", face = "N", high = 3.6 },
		-- the washroom: one wide open stall, no stall door (Julie at the Travel Center, 2026-12-25)
		{ id = "G18", name = "one wide open stall, no stall door (its toilet on the back wall)", r = { 150.5, -878.9, 155.0, -873.0 }, kind = "solid", status = "parts", lib = "parts: the Travel Center's one open stall (restroom()), its unseen guards and CameraZone; SawyerToilet, GrabBar", face = "N", high = 7.0 },
		{ id = "G19", name = "vanity, mirror and hand dryer", r = { 155.25, -875.1, 161.0, -873.0 }, kind = "solid", status = "have", lib = "SawyerVanity (2.9 × 2.1), as in the Travel Center's restrooms; the mirror and hand dryer from parts", face = "N", high = 3.6 },
	},
})

----------------------------------------------------------------------------------------------------
-- Geometry helpers
----------------------------------------------------------------------------------------------------
local function hit(a, b) return a[1] < b[3] - 1e-6 and b[1] < a[3] - 1e-6 and a[2] < b[4] - 1e-6 and b[2] < a[4] - 1e-6 end
local function inside(a, b) return a[1] >= b[1] - 1e-6 and a[3] <= b[3] + 1e-6 and a[2] >= b[2] - 1e-6 and a[4] <= b[4] + 1e-6 end
local function grow(r, d) return { r[1] - d, r[2] - d, r[3] + d, r[4] + d } end

-- CIE lightness (0 black to 100 white) of an sRGB colour
local function lightness(c)
	local function lin(v)
		v = v / 255
		return if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
	end
	local y = 0.2126 * lin(c[1]) + 0.7152 * lin(c[2]) + 0.0722 * lin(c[3])
	return if y > 0.008856 then 116 * y ^ (1 / 3) - 16 else 903.3 * y
end
local L145 = lightness({ 145, 145, 145 })

-- A grid over one place's inside
local function Grid(box)
	local G = { x0 = box[1], z0 = box[2] }
	G.nu = math.floor((box[3] - box[1]) / STEP + 0.5)
	G.nv = math.floor((box[4] - box[2]) / STEP + 0.5)
	function G.new(v) return table.create(G.nu * G.nv, v) end
	function G.at(i, j) return j * G.nu + i + 1 end
	function G.cell(x, z) return math.floor((x - G.x0) / STEP), math.floor((z - G.z0) / STEP) end
	function G.centre(i, j) return G.x0 + (i + 0.5) * STEP, G.z0 + (j + 0.5) * STEP end
	function G.range(r)
		local i0 = math.max(math.ceil((r[1] - G.x0) / STEP - 0.5), 0)
		local i1 = math.min(math.floor((r[3] - G.x0) / STEP - 0.5), G.nu - 1)
		local j0 = math.max(math.ceil((r[2] - G.z0) / STEP - 0.5), 0)
		local j1 = math.min(math.floor((r[4] - G.z0) / STEP - 0.5), G.nv - 1)
		return i0, i1, j0, j1
	end
	function G.paint(g, r, v)
		local i0, i1, j0, j1 = G.range(r)
		for j = j0, j1 do
			for i = i0, i1 do g[G.at(i, j)] = v end
		end
	end
	function G.any(g, r)
		local i0, i1, j0, j1 = G.range(r)
		for j = j0, j1 do
			for i = i0, i1 do if g[G.at(i, j)] then return true end end
		end
		return false
	end
	-- ok where no blocked cell is within h cells (a square of side 2h+1 cells)
	function G.erode(blocked, h)
		local nu, nv, at = G.nu, G.nv, G.at
		local row = G.new(false)
		for j = 0, nv - 1 do
			local last = -1e9
			local near = table.create(nu, 0)
			for i = 0, nu - 1 do
				if blocked[at(i, j)] then last = i end
				near[i + 1] = i - last
			end
			last = 1e9
			for i = nu - 1, 0, -1 do
				if blocked[at(i, j)] then last = i end
				row[at(i, j)] = near[i + 1] > h and last - i > h and i >= h and i <= nu - 1 - h
			end
		end
		local out = G.new(false)
		for i = 0, nu - 1 do
			local last = -1e9
			local near = table.create(nv, 0)
			for j = 0, nv - 1 do
				if not row[at(i, j)] then last = j end
				near[j + 1] = j - last
			end
			last = 1e9
			for j = nv - 1, 0, -1 do
				if not row[at(i, j)] then last = j end
				out[at(i, j)] = near[j + 1] > h and last - j > h and j >= h and j <= nv - 1 - h
			end
		end
		return out
	end
	function G.dilate(mark, h)
		local nu, nv, at = G.nu, G.nv, G.at
		local row = G.new(false)
		for j = 0, nv - 1 do
			local last = -1e9
			local near = table.create(nu, 0)
			for i = 0, nu - 1 do
				if mark[at(i, j)] then last = i end
				near[i + 1] = i - last
			end
			last = 1e9
			for i = nu - 1, 0, -1 do
				if mark[at(i, j)] then last = i end
				row[at(i, j)] = near[i + 1] <= h or last - i <= h
			end
		end
		local out = G.new(false)
		for i = 0, nu - 1 do
			local last = -1e9
			local near = table.create(nv, 0)
			for j = 0, nv - 1 do
				if row[at(i, j)] then last = j end
				near[j + 1] = j - last
			end
			last = 1e9
			for j = nv - 1, 0, -1 do
				if row[at(i, j)] then last = j end
				out[at(i, j)] = near[j + 1] <= h or last - j <= h
			end
		end
		return out
	end
	-- the ok cell in r nearest r's middle
	function G.seed(ok, r)
		local cx, cz = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
		local best, bd = nil, 1e9
		local i0, i1, j0, j1 = G.range(r)
		for j = j0, j1 do
			for i = i0, i1 do
				if ok[G.at(i, j)] then
					local x, z = G.centre(i, j)
					local d = (x - cx) ^ 2 + (z - cz) ^ 2
					if d < bd then best, bd = G.at(i, j), d end
				end
			end
		end
		return best
	end
	-- breadth-first from a cell over ok cells: the reached cells and each one's parent
	function G.flood(ok, s)
		local seen, parent = G.new(false), G.new(0)
		if not s then return seen, parent end
		local nu, nv = G.nu, G.nv
		local q, h = { s }, 1
		seen[s] = true
		while h <= #q do
			local k = q[h]
			h += 1
			local i, j = (k - 1) % nu, (k - 1) // nu
			for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local a, b = i + d[1], j + d[2]
				if a >= 0 and a < nu and b >= 0 and b < nv then
					local kk = G.at(a, b)
					if ok[kk] and not seen[kk] then
						seen[kk] = true
						parent[kk] = k
						table.insert(q, kk)
					end
				end
			end
		end
		return seen, parent
	end
	-- the connected patches of cells where want[k] is true: { area, box }
	function G.patches(want)
		local nu, nv = G.nu, G.nv
		local seen = G.new(false)
		local out = {}
		for k = 1, nu * nv do
			if want[k] and not seen[k] then
				local q, h = { k }, 1
				seen[k] = true
				local i0, i1, j0, j1 = nu, 0, nv, 0
				while h <= #q do
					local c = q[h]
					h += 1
					local i, j = (c - 1) % nu, (c - 1) // nu
					i0, i1, j0, j1 = math.min(i0, i), math.max(i1, i), math.min(j0, j), math.max(j1, j)
					for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
						local a, b = i + d[1], j + d[2]
						if a >= 0 and a < nu and b >= 0 and b < nv then
							local kk = G.at(a, b)
							if want[kk] and not seen[kk] then
								seen[kk] = true
								table.insert(q, kk)
							end
						end
					end
				end
				table.insert(out, { #q * STEP * STEP, { G.x0 + i0 * STEP, G.z0 + j0 * STEP, G.x0 + (i1 + 1) * STEP, G.z0 + (j1 + 1) * STEP } })
			end
		end
		return out
	end
	return G
end

local function fmt(v) return (string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")) end
local function rectText(r) return string.format("x %s to %s, z %s to %s", fmt(r[1]), fmt(r[3]), fmt(r[2]), fmt(r[4])) end

----------------------------------------------------------------------------------------------------
-- The checks
----------------------------------------------------------------------------------------------------
local fails = 0
local function check(ok, what)
	if not ok then
		fails += 1
		print("  FAIL: " .. what)
	end
	return ok
end

local RESULTS = {}

for _, P in PLACES do
	print(string.format("== %s (%s), inside %s", P.name, P.feel, rectText(P.box)))
	local G = Grid(P.box)
	local staffRooms, guestRooms = {}, {}
	for _, rm in P.rooms do
		if rm[1] == "staff" then table.insert(staffRooms, rm[3]) end
		if rm[1] == "guest" then table.insert(guestRooms, rm[3]) end
	end
	local function inStaff(x, z)
		for _, r in staffRooms do if x > r[1] and x < r[3] and z > r[2] and z < r[4] then return true end end
		return false
	end
	local clearAll = { { "the front door", P.front.clear }, { "the back door", P.back.clear } }
	for _, c in P.clears do table.insert(clearAll, c) end

	-- 1. overlaps: pieces with pieces, walls and the kept-clear areas; everything inside the shell
	local n0 = fails
	for i, a in P.pieces do
		if a.kind ~= "flat" then
			check(inside(a.r, P.box), (a.id ~= "" and a.id or a.name) .. " is inside the shell")
			for j = i + 1, #P.pieces do
				local b = P.pieces[j]
				if b.kind ~= "flat" and hit(a.r, b.r) then
					local sameSet = a.set and a.set == b.set
					local chairsOnly = a.kind == "chairs" and b.kind == "chairs"
					check(sameSet, string.format("%s %s overlaps %s %s%s", a.id, a.name, b.id, b.name, chairsOnly and " (chairs)" or ""))
				end
			end
			for _, w in P.walls do check(not hit(a.r, w), a.id .. " " .. a.name .. " is in a wall") end
			for _, c in clearAll do check(not hit(a.r, c[2]), a.id .. " " .. a.name .. " is in the clear area of " .. c[1]) end
		end
	end
	if fails == n0 then print("  no piece overlaps another, a wall or a door's clear area") end

	-- the floors: blocked by walls; pieces by kind
	local walls = G.new(false)
	for _, w in P.walls do G.paint(walls, w, true) end
	local staff = G.new(false)
	for _, r in staffRooms do G.paint(staff, r, true) end
	local solid, chairs, gates = G.new(false), G.new(false), G.new(false)
	for _, a in P.pieces do
		if a.kind == "solid" or a.kind == "table" then G.paint(solid, a.r, true) end
		if a.kind == "chairs" then G.paint(chairs, a.r, true) end
		if a.kind == "gate" then G.paint(gates, a.r, true) end
	end
	local N = G.nu * G.nv
	local function union(...)
		local gs = { ... }
		local out = G.new(false)
		for k = 1, N do
			for _, g in gs do if g[k] then out[k] = true break end end
		end
		return out
	end

	-- 2. guests' aisles of 6, from the front door: measured from the chairs and stools
	local b6 = union(walls, solid, chairs, gates, staff)
	local ok6 = G.erode(b6, math.floor((3 - 0.05) / STEP))
	local s6 = G.seed(ok6, P.front.clear)
	check(s6 ~= nil, "a 6 x 6 square fits inside the front door")
	local reach6 = G.flood(ok6, s6)
	local swept6 = G.dilate(reach6, math.floor((3 - 0.05) / STEP))
	-- a table is reached where its chairs are: the target is the table with its set's chairs
	local targets = {}
	for _, a in P.pieces do
		if a.kind == "table" or a.access or (a.kind == "chairs" and a.seats) then
			local r = { a.r[1], a.r[2], a.r[3], a.r[4] }
			if a.kind == "table" and a.set then
				for _, b in P.pieces do
					if b.kind == "chairs" and b.set == a.set then
						r = { math.min(r[1], b.r[1]), math.min(r[2], b.r[2]), math.max(r[3], b.r[3]), math.max(r[4], b.r[4]) }
					end
				end
			end
			table.insert(targets, { (a.id ~= "" and a.id .. " " or "") .. a.name, r })
		end
	end
	for _, t in P.targets do table.insert(targets, t) end
	for _, c in P.clears do
		if c[1]:find("washroom door, dining side") or c[1]:find("washroom door, café side") then table.insert(targets, { c[1], c[2] }) end
	end
	local miss = 0
	for _, t in targets do
		local reached = G.any(swept6, grow(t[2], 2.0))
		if not check(reached, "a 6-wide aisle passes within 2 of " .. t[1]) then miss += 1 end
	end
	print(string.format("  a 6-wide aisle from the front door reaches %d of %d tables, seats and counters", #targets - miss, #targets))

	-- 3. the swept floor: a 5-wide way reaches it (chairs walk-through)
	local b5 = union(walls, solid, gates, staff)
	local ok5 = G.erode(b5, math.floor((2.5 - 0.05) / STEP))
	local reach5 = G.flood(ok5, G.seed(ok5, P.front.clear))
	local swept5 = G.dilate(reach5, math.floor((2.5 - 0.05) / STEP))
	local guest = G.new(false)
	for _, r in guestRooms do G.paint(guest, r, true) end
	local freeGuest, sweptArea, leftOut = G.new(false), 0, 0
	for k = 1, N do
		if guest[k] and not b5[k] and not chairs[k] then
			if swept5[k] then sweptArea += STEP * STEP else freeGuest[k] = true leftOut += STEP * STEP end
		end
	end
	local pockets = {}
	for _, p in G.patches(freeGuest) do if p[1] >= 0.5 then table.insert(pockets, p) end end
	print(string.format("  the guests' floor reached by a 5-wide way (the swept floor): %.0f; narrower floor left out: %.1f in %d places of 0.5 or more", sweptArea, leftOut, #pockets))
	for _, p in pockets do print(string.format("    left out: %.1f at %s", p[1], rectText(p[2]))) end

	-- 4. behind the counters and in the kitchens: a 4-wide walk, from the back door, the flaps shut
	local b4 = union(walls, solid, gates)
	local ok4 = G.erode(b4, math.floor((2 - 0.05) / STEP))
	local reach4 = G.flood(ok4, G.seed(ok4, P.back.clear))
	local swept4 = G.dilate(reach4, math.floor((2 - 0.05) / STEP))
	local freeStaff = G.new(false)
	for k = 1, N do
		if staff[k] and not b4[k] and not swept4[k] then freeStaff[k] = true end
	end
	local sp = {}
	for _, p in G.patches(freeStaff) do if p[1] >= 0.5 then table.insert(sp, p) end end
	check(#sp == 0, "a 4-wide walk reaches all the floor behind the counters and in the kitchen")
	for _, p in sp do print(string.format("    not reached at 4 wide: %.1f at %s", p[1], rectText(p[2]))) end
	if #sp == 0 then print("  a 4-wide walk from the back door reaches all the floor behind the counters and in the kitchen") end
	-- and the washrooms: a 4-wide walk from their door, and a 5 x 5 clear square
	for _, rm in P.rooms do
		if rm[1] == "wc" then
			local r = rm[3]
			local found = nil
			local x = r[1]
			while x + 5 <= r[3] + 1e-6 and not found do
				local z = r[2]
				while z + 5 <= r[4] + 1e-6 and not found do
					local sq = { x, z, x + 5, z + 5 }
					local free = true
					for _, a in P.pieces do if a.kind ~= "flat" and hit(sq, a.r) then free = false break end end
					if free then found = sq end
					z += 0.1
				end
				x += 0.1
			end
			check(found ~= nil, "a 5 x 5 clear square in " .. rm[2])
			if found then print("  a 5 x 5 clear square in " .. rm[2] .. ": " .. rectText(found)) end
		end
	end

	-- 5. the back door: the 6 x 3 and its 6 x 5 clear, inside one room
	local inOne = nil
	for _, rm in P.rooms do if inside(P.back.clear, rm[3]) then inOne = rm[2] end end
	check(inOne ~= nil, "the back door's clear 6 x 5 (with the 6 x 3) lies in one room")
	if inOne then print(string.format("  the back door's 6 x 3 (%s) and its 6 x 5 lie in %s", rectText(P.back.drop), inOne)) end

	-- 6. the way to every table never goes behind a counter: the shortest way for a 2.4-wide walker
	-- (narrower than the flaps), chairs walk-through, the flaps open
	local hP = math.floor((1.2 - 0.05) / STEP)
	local okP = G.erode(union(walls, solid), hP)
	local sP = G.seed(okP, P.front.clear)
	local seenP, parent = G.flood(okP, sP)
	local behind = 0
	for _, t in targets do
		-- the reached cell nearest the target
		local best, bd = nil, 1e9
		local i0, i1, j0, j1 = G.range(grow(t[2], 2.0 + 1.2))
		for j = j0, j1 do
			for i = i0, i1 do
				local k = G.at(i, j)
				if seenP[k] then
					local x, z = G.centre(i, j)
					local dx = math.max(t[2][1] - x, 0, x - t[2][3])
					local dz = math.max(t[2][2] - z, 0, z - t[2][4])
					local d = dx * dx + dz * dz
					if d < bd then best, bd = k, d end
				end
			end
		end
		if best then
			local k, through = best, false
			while k ~= 0 and k ~= sP do
				local i, j = (k - 1) % G.nu, (k - 1) // G.nu
				local x, z = G.centre(i, j)
				if inStaff(x, z) then through = true break end
				k = parent[k]
			end
			if not check(not through, "the way to " .. t[1] .. " goes behind a counter") then behind += 1 end
		else
			check(false, "no way at all to " .. t[1])
		end
	end
	if behind == 0 then print("  the shortest way from the front door to every table, seat and counter stays in front of the counters") end

	-- 7. floors
	for _, f in P.floors do
		local l = lightness(f[3])
		local l2 = f[5] and lightness(f[5])
		local text = string.format("  floor, %s: %s, RGB %d,%d,%d, lightness %.0f", f[1], f[2], f[3][1], f[3][2], f[3][3], l)
		if l2 then text ..= string.format(" (its lighter tile %d,%d,%d, %.0f)", f[5][1], f[5][2], f[5][3], l2) end
		print(text)
		if f[4] then check(l >= L145 - 1, f[1] .. " is no darker than RGB 145 (lightness " .. string.format("%.0f", L145) .. ")") end
	end

	-- 8. lights and seats
	local nl, seats = 0, 0
	for _, l in P.lights do nl += l[2] end
	for _, a in P.pieces do seats += a.seats or 0 end
	check(nl <= 16, P.name .. " has 16 lights or fewer")
	print(string.format("  lights: %d (none casting shadows); seats inside: %d", nl, seats))
	table.insert(RESULTS, { P = P, G = G, swept6 = swept6, swept5 = swept5, lights = nl, seats = seats, pockets = pockets, sweptArea = sweptArea })
end

-- the piece lists, for the plan (paste into RESTAURANT_ROW_INTERIORS.md)
local STATUS = { have = "have", parts = "parts", new = "**kept**", waits = "**waits**" }
local FACES = { N = "the square (north)", S = "the back (south)", E = "east", W = "west", ["-"] = "-" }
print("")
print("== The piece lists (centre x, z; size along x by along z; facing)")
for _, P in PLACES do
	print("")
	print("#### " .. P.name)
	print("")
	print("| # | Piece | Centre (x, z) | Size | Faces | From | Status |")
	print("|---|---|---|---|---|---|---|")
	for _, a in P.pieces do
		if a.id ~= "" then
			local cx, cz = (a.r[1] + a.r[3]) / 2, (a.r[2] + a.r[4]) / 2
			local size = if a.kind == "flat" then "-" else string.format("%s × %s", fmt(a.r[3] - a.r[1]), fmt(a.r[4] - a.r[2]))
			local at = if a.kind == "flat" and (a.r[3] - a.r[1]) < 0.5 then "-" else string.format("%s, %s", fmt(cx), fmt(cz))
			print(string.format("| %s | %s | %s | %s | %s | %s | %s |", a.id, a.name, at, size, FACES[a.face or "-"] or "-", a.lib or "", STATUS[a.status] or ""))
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Picture 51
----------------------------------------------------------------------------------------------------
local S = 10 -- px a stud
local MX, MZ = 32, 146 -- the plan's top-left on the sheet
local WX0, WZ0 = 40, -905
local W = 1560
local out = {}
local function add(s) table.insert(out, s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function X(x) return MX + (x - WX0) * S end
local function Z(z) return MZ + (z - WZ0) * S end
local function rect(r, fill, extra)
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', X(r[1]), Z(r[2]), (r[3] - r[1]) * S, (r[4] - r[2]) * S, fill, extra or ""))
end
local function text(x, y, s, size, extra)
	add(string.format('<text x="%.1f" y="%.1f" font-size="%s" %s>%s</text>', x, y, size, extra or "", esc(s)))
end
local function hex(c) return string.format("#%02x%02x%02x", c[1], c[2], c[3]) end

local COL = {
	have = "#cfe8c4", haveLine = "#3f7a33", parts = "#cfe0f5", partsLine = "#2f62a8", new = "#fbd2a0", newLine = "#c46a10",
	waits = "#ffffff", waitsLine = "#c46a10",
	wall = "#3a3a3a", chairs = "#fff6d6", chairsLine = "#b89a3a", clear = "#2f6db5", way = "#ffe9a8", staff = "#e3e1dc",
}

local H = 146 + 34 * S + 40 + 400
add(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Helvetica, Arial, sans-serif">', W, H, W, H))
add([[<defs><pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><line x1="0" y1="0" x2="0" y2="6" stroke="#b89a3a" stroke-width="1"/></pattern></defs>]])
add(string.format('<rect width="%d" height="%d" fill="#fbfaf7"/>', W, H))
text(32, 40, "51  Restaurant Row (site 17): the four insides, furnished (Interior Design, 2026-12-31)", 24, 'font-weight="700" fill="#1d1d1d"')
text(32, 66, "From above, north (the square) up, drawn to size. Each place's own look; none copies The Copper Spoon. A plan: it builds, generates and uploads nothing. Checked against the pieces in Studio, 2027-01-01.", 13, 'fill="#444"')
text(32, 86, "Green: in the library already. Blue: built from parts. Orange: generated, kept by Julie (2026-12-31, item 14). White with an orange dash: the all-clay oven, left empty until Julie says yes. Yellow: the 6-wide aisles' reach.", 13, 'fill="#444"')
text(32, 104, "Hatched: chairs and stools (walk-through). Dashed blue: kept clear at doors; inside each back door the 6 × 3 for deliveries. Grey: behind the counters and the kitchens.", 13, 'fill="#444"')

-- the row's shell
rect({ 40, -905, 190, -872 }, "#ffffff", 'stroke="#222" stroke-width="2"')
for _, R in RESULTS do
	local P, G = R.P, R.G
	rect(P.box, "#ffffff")
	for _, rm in P.rooms do if rm[1] ~= "guest" then rect(rm[3], COL.staff) end end
	-- the floor's colour, a strip along each room's top edge
	-- the 6-wide aisles: runs of reached cells, sampled every 0.5
	for j = 0, G.nv - 1, 5 do
		local i = 0
		while i < G.nu do
			if R.swept6[G.at(i, j)] then
				local i0 = i
				while i < G.nu and R.swept6[G.at(i, j)] do i += 1 end
				local x0, z0 = G.x0 + i0 * STEP, G.z0 + j * STEP
				rect({ x0, z0, G.x0 + i * STEP, z0 + 0.5 }, COL.way)
			else
				i += 1
			end
		end
	end
	for _, w in P.walls do rect(w, COL.wall) end
	-- kept clear at doors
	local function dashed(r, w) rect(r, "none", string.format('stroke="%s" stroke-width="%s" stroke-dasharray="5 3"', COL.clear, w or 1.2)) end
	dashed(P.front.clear)
	dashed(P.back.clear)
	rect(P.back.drop, "#dbe8f6", 'opacity="0.7"')
	dashed(P.back.drop, 2)
	for _, c in P.clears do dashed(c[2], 1) end
	-- pieces
	for _, a in P.pieces do
		if a.kind == "chairs" then
			rect(a.r, "url(#hatch)", string.format('stroke="%s" stroke-width="0.8"', COL.chairsLine))
		end
	end
	for _, a in P.pieces do
		if a.kind ~= "chairs" and a.kind ~= "flat" then
			local st = a.status or "parts"
			local fill, line = COL[st], COL[st .. "Line"]
			if a.kind == "gate" then fill = "#ffe066" end
			if st == "waits" then
				rect(a.r, fill, string.format('stroke="%s" stroke-width="1.6" stroke-dasharray="5 3"', line))
			else
				rect(a.r, fill, string.format('stroke="%s" stroke-width="1"', line))
			end
		end
	end
	for _, a in P.pieces do
		if a.kind == "flat" and (a.r[3] - a.r[1]) >= 0.5 then
			local st = a.status or "parts"
			rect(a.r, COL[st], string.format('stroke="%s" stroke-width="1.6" opacity="0.95"', COL[st .. "Line"]))
		end
	end
	-- the piece numbers
	for _, a in P.pieces do
		if a.id ~= "" and not (a.kind == "flat" and (a.r[3] - a.r[1]) < 0.5) then
			local cx, cz = (a.r[1] + a.r[3]) / 2, (a.r[2] + a.r[4]) / 2
			text(X(cx), Z(cz) + 3.5, a.id:sub(2), 9, 'text-anchor="middle" fill="#222" font-weight="600"')
		end
	end
	-- the doors in the shell
	rect({ P.front.door[1], -905, P.front.door[2], -904 }, "#ffffff", 'stroke="#c46a10" stroke-width="2"')
	rect({ P.back.door[1], -873, P.back.door[2], -872 }, "#ffffff", 'stroke="#c46a10" stroke-width="2"')
	-- the name
	text(X((P.box[1] + P.box[3]) / 2), Z(-905) - 8, P.name .. ": " .. P.feel, 14, 'text-anchor="middle" font-weight="700" fill="#1d1d1d"')
end
-- party walls and the shell
for _, x in { 40, 69.5, 109.5, 149.5, 189 } do rect({ x, -905, x + (x == 40 and 1 or 1), -872 }, COL.wall) end
rect({ 40, -905, 190, -904 }, COL.wall)
rect({ 40, -873, 190, -872 }, COL.wall)
for _, R in RESULTS do
	local P = R.P
	rect({ P.front.door[1], -905, P.front.door[2], -904 }, "#ffffff", 'stroke="#c46a10" stroke-width="2"')
	rect({ P.back.door[1], -873, P.back.door[2], -872 }, "#ffffff", 'stroke="#c46a10" stroke-width="2"')
end
-- the coffee shop's side window, the trattoria's fixed arched doors, the grill's big window
rect({ 40, -900, 41, -892 }, "#8fb3c9")
for _, xc in { 117, 143 } do rect({ xc - 2.9, -905, xc + 2.9, -904 }, "#8fb3c9") end
text(X(130), Z(-905) + 26, "", 9)
text(X(40) - 4, Z(-896), "side window", 9, 'text-anchor="end" fill="#2f62a8"')
text(X(190), Z(-872) + 30, "Behind the back walls: the yards, bins and service lane as in picture 48. Upper floors closed (blinds, a lamp in the windows).", 10, 'fill="#666" text-anchor="end"')
for _, R in RESULTS do
	local P = R.P
	text(X((P.front.door[1] + P.front.door[2]) / 2), Z(-905) + 0, "", 9)
	text(X((P.back.door[1] + P.back.door[2]) / 2), Z(-872) + 14, "back door", 9, 'text-anchor="middle" fill="#c46a10"')
end
-- scale
local sy = Z(-872) + 30
rect({ 40, -872 + 2.4, 50, -872 + 2.8 }, "#222")
text(X(40), sy + 4, "0", 9)
text(X(50) - 8, sy + 4, "10 studs", 9)

-- the lists
local ly = Z(-872) + 64
local colW = 382
for n, R in ipairs(RESULTS) do
	local P = R.P
	local x = 32 + (n - 1) * colW
	local y = ly
	text(x, y, P.name, 15, 'font-weight="700" fill="#1d1d1d"')
	y += 17
	text(x, y, string.format("%d seats inside · %d lights · swept floor %d", R.seats, R.lights, math.floor(R.sweptArea + 0.5)), 11, 'fill="#444"')
	y += 15
	for _, f in P.floors do
		if f[4] then
			add(string.format('<rect x="%d" y="%d" width="12" height="12" fill="%s" stroke="#888"/>', x, y - 10, hex(f[3])))
			if f[5] then add(string.format('<rect x="%d" y="%d" width="12" height="12" fill="%s" stroke="#888"/>', x + 13, y - 10, hex(f[5]))) end
			text(x + (f[5] and 30 or 17), y, string.format("%s, lightness %.0f", f[2], lightness(f[3])), 11, 'fill="#444"')
			y += 15
		end
	end
	y += 4
	for _, a in P.pieces do
		if a.id ~= "" then
			local st = a.status or "parts"
			add(string.format('<rect x="%d" y="%d" width="9" height="9" fill="%s" stroke="%s"/>', x, y - 8, COL[st], COL[st .. "Line"]))
			local s = a.id:sub(2) .. "  " .. a.name
			if #s > 62 then s = s:sub(1, 60) .. "…" end
			text(x + 13, y, s, 10, 'fill="#222"')
			y += 12.4
		end
	end
end

add("</svg>")
fs.writeFile(OUT, table.concat(out, "\n"))
print("")
print(string.format("wrote %s; %s", OUT, fails == 0 and "all checks pass" or (fails .. " checks fail")))
