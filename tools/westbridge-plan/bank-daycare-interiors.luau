-- (Interior Design, 2026-12-31) The insides of First Westbridge Bank and Doggie Daycare (site 18, on
-- Commerce Way), furnished on paper. Julie approved both as drawn on 2026-12-31 (APPROVALS_2026-12-31.md
-- item 8; picture 49). This lays out each place's furniture where World can build it, checks the walking
-- rules, prints each place's piece list (and the yard's, at picture 49's places), and draws picture 52.
-- Planning only: nothing in the game reads this, and nothing is built, generated or uploaded.
--   lune run tools/westbridge-plan/bank-daycare-interiors
-- Writes docs/world/westbridge/52-bank-and-daycare-interiors.svg. The plan is
-- docs/world/BANK_AND_DAYCARE_INTERIORS.md.
--
-- Studs, world x and z as World's downtown-sites.luau (north is -Z, drawn up; both fronts face Commerce
-- Way at z -742). Rects are { x0, z0, x1, z1 }. The shells are World's: the bank x -94 to -45, z -742 to
-- -702; the daycare x -186 to -140, z -742 to -718; the outer walls taken as 1 thick (the bank's inside
-- faces x -93 and -46, z -741 and -703; the daycare's x -185 and -141, z -741 and -719), inside walls 0.3.
-- If World's builder makes them otherwise, change the faces here and run it again.
--
-- The rules (DOWNTOWN_SITES_17_18_22.md 1.3 and 1.6, Executive Development 2026-12-31), as Restaurant Row:
--   guests' aisles 6, measured from where the chairs, stools and queue posts go; 4 behind counters and in
--   the back rooms; doors 4 wide or more with a clear area 5 deep and the door's width plus 1 each side,
--   inside (and both sides of inside doors); a clear 6 x 3 just inside each back door, in one room; the way
--   from the front door to everything a customer goes to never goes behind a counter; swept floors no
--   darker than about RGB 145 (lightness 60) and ways of 5 or more; chairs walk-through; under 16 lights.
-- And for these two:
--   the queue posts and their belts walk-through, since the banking hall is swept: the sweeper's 5-wide
--   way covers the floor under them; 3 clear before each dog bowl, inside and in the yard; the courier's
--   door stays 3 wide (the wall ends there) with a clear spot just outside for the hand-over, on the car
--   park's end, and its 6 x 3 inside.

local fs = require("@lune/fs")

local OUT = "docs/world/westbridge/52-bank-and-daycare-interiors.svg"
local STEP = 0.1

----------------------------------------------------------------------------------------------------
-- The two places
----------------------------------------------------------------------------------------------------
-- Room kinds: "guest" (customers walk here), "office" (a customer goes in with an adviser: a 4-wide way
-- from its door to the seats), "staff", "wc", "closed" (never entered: the strongroom).
-- Piece kinds:
--   "table"  a table or desk top: solid
--   "chairs" where chairs or stools stand (walk-through, but the 6 aisles are measured from it)
--   "posts"  the queue posts and belts (walk-through, measured from as chairs)
--   "solid"  stands on the floor (counters, cases, shelving, benches, kennels, beds, baths)
--   "gate"   a counter flap or a locked staff door in a wall's gap: shut for guests, open for staff
--   "bowl"   a dog bowl on the floor: solid, with 3 clear before it (its face)
--   "flat"   on a counter, wall or ceiling, or outside: no footprint (drawn as a mark)
-- status: "have" (in the shared library, the home catalog or a builder), "parts" (built from parts, in
-- a builder), "new" (generated: Julie said yes to these on 2026-12-31, item 10, and sees each first),
-- "candidate" (exists only as a hidden Candidate, waiting for Julie's pictures).
-- face: the way the piece's front looks (N is toward Commerce Way). access: a customer goes to it (a
-- 6-wide aisle passes within 2). reach: staff go to it (the 4-wide walk passes within 1).

local PLACES = {}

----------------------------------------------------------------------------------------------------
-- First Westbridge Bank (x -94 to -45): the civic banking hall
----------------------------------------------------------------------------------------------------
table.insert(PLACES, {
	key = "bank", name = "First Westbridge Bank", feel = "the civic banking hall",
	box = { -93, -741, -46, -703 },
	shell = { -94, -742, -45, -702 },
	sweptHall = true,
	walls = {
		-- the lobby inside the bronze doors (glass sides and inner doors, held open)
		{ -75.0, -741, -74.7, -735.55 },
		{ -64.3, -741, -64.0, -735.55 },
		{ -75.0, -735.85, -73.7, -735.55 },
		{ -65.3, -735.85, -64.0, -735.55 },
		-- the advisers' glass fronts and the staff room's west wall (office doors at z -732.5 and -723.5, the staff room's at -716.15)
		{ -57.45, -735.25, -57.15, -732.5 },
		{ -57.45, -728.5, -57.15, -723.5 },
		{ -57.45, -719.5, -57.15, -716.15 },
		{ -57.45, -712.15, -57.15, -703 },
		{ -57.15, -735.25, -46, -734.95 }, -- office 1's north wall
		{ -57.15, -726.15, -46, -725.85 }, -- between the offices
		{ -57.15, -717.05, -46, -716.75 }, -- office 2 | the staff room
		-- the teller line: the counter x -86 to -68, the staff door x -66 to -62 (glass screens over the counter)
		{ -93, -718.15, -86, -717.85 },
		{ -68, -718.15, -66, -717.85 },
		{ -62, -718.15, -57.45, -717.85 },
		-- the back rooms (the cash room's door x -91 to -87, the back office's x -61.45 to -57.45)
		{ -93, -711.15, -91, -710.85 },
		{ -87, -711.15, -61.45, -710.85 },
		{ -85.15, -710.85, -84.85, -703 }, -- cash room | strongroom
		{ -75.15, -710.85, -74.85, -703 }, -- strongroom | back office
		-- the washroom (its door x -57.15 to -53.15 in its north wall)
		{ -53.15, -709.0, -46, -708.7 },
	},
	rooms = {
		{ "guest", "the banking hall and the lobby", { -93, -741, -57.45, -718.15 } },
		{ "guest", "the banking hall's north-east corner", { -57.45, -741, -46, -735.25 } },
		{ "office", "adviser's office 1", { -57.15, -734.95, -46, -726.15 } },
		{ "office", "adviser's office 2", { -57.15, -725.85, -46, -717.05 } },
		{ "staff", "the teller line", { -93, -717.85, -57.45, -711.15 } },
		{ "staff", "the cash room", { -93, -710.85, -85.15, -703 } },
		{ "closed", "the strongroom", { -84.85, -710.85, -75.15, -703 } },
		{ "staff", "the back office", { -74.85, -710.85, -57.45, -703 } },
		{ "staff", "the staff room", { -57.15, -716.75, -46, -709.0 } },
		{ "wc", "the washroom", { -57.15, -708.7, -46, -703 } },
	},
	floors = {
		{ name = "the banking hall, the lobby and the teller line", desc = "pale limestone tiles, a honey band round the walls", rgb = { 222, 214, 196 }, lighter = { 236, 230, 216 }, swept = true },
		{ name = "the advisers' offices", desc = "soft blue-grey carpet", rgb = { 170, 178, 188 } },
		{ name = "the back office", desc = "grey carpet tiles", rgb = { 182, 180, 172 } },
		{ name = "the cash room and the staff room", desc = "warm grey vinyl", rgb = { 204, 198, 186 } },
		{ name = "the washroom", desc = "white tiles", rgb = { 234, 232, 226 } },
	},
	-- the bronze doors (8.4 wide, in the porch); the courier's door (3 wide, the wall ends there)
	front = { door = { -73.7, -742, -65.3, -741 }, clear = { -74.7, -741, -64.3, -736 } },
	back = { door = { -94, -706, -93, -703 }, clear = { -93, -707, -88, -703 }, drop = { -93, -709, -90, -703 }, name = "the courier's door" },
	doors = {
		{ "the bronze doors", { -73.7, -742, -65.3, -741 } },
		{ "the courier's door", { -94, -706, -93, -703 } },
	},
	clears = {
		{ "the lobby's inner doors, hall side", { -74.7, -735.55, -64.3, -730.55 } },
		{ "office 1's door, hall side", { -62.45, -733.5, -57.45, -727.5 } },
		{ "office 1's door, inside", { -57.15, -733.5, -52.15, -727.5 } },
		{ "office 2's door, hall side", { -62.45, -724.5, -57.45, -718.5 } },
		{ "office 2's door, inside", { -57.15, -724.5, -52.15, -718.5 } },
		{ "the staff door, hall side", { -67, -723.15, -61, -718.15 } },
		{ "the staff door, behind the counter", { -67, -717.85, -61, -712.85 } },
		{ "the cash room's door, teller side", { -92, -716.15, -86, -711.15 } },
		{ "the cash room's door, inside", { -92, -710.85, -85.15, -705.85 } },
		{ "the back office's door, teller side", { -62.45, -716.15, -57.45, -711.15 } },
		{ "the back office's door, inside", { -62.45, -710.85, -57.45, -705.85 } },
		{ "the staff room's door, teller side", { -62.45, -717.15, -57.45, -711.15 } },
		{ "the staff room's door, inside", { -57.15, -716.75, -52.15, -711.15 } },
		{ "the washroom's door, staff room side", { -57.15, -714.0, -52.15, -709.0 } },
		{ "the washroom's door, inside", { -57.15, -708.7, -52.15, -703.7 } },
	},
	targetClears = { "office 1's door, hall side", "office 2's door, hall side" },
	targets = {
		{ "teller window 1", { -86, -718.6, -80, -718 } },
		{ "teller window 2", { -80, -718.6, -74, -718 } },
		{ "teller window 3", { -74, -718.6, -68, -718 } },
		{ "the queue's open end", { -80, -733.6, -76, -733 } },
	},
	offices = {
		{ "adviser's office 1", "office 1's door, inside", "B22" },
		{ "adviser's office 2", "office 2's door, inside", "B29" },
	},
	lights = { { "Town Hall's pendants over the banking hall", 3 }, { "pendants over the teller line", 2 }, { "the lobby's lantern", 1 }, { "the advisers' offices, one each", 2 }, { "the back office", 2 }, { "the cash room", 1 }, { "the staff room", 1 }, { "the washroom", 1 } },
	pieces = {
		-- the banking hall
		{ id = "B1", name = "the teller counter (Town Hall's, copied: limestone-look front, dark wood top)", r = { -86, -718, -68, -715.6 }, kind = "solid", status = "parts", lib = "Town Hall's counter (TownHall.luau, copied)", face = "N", high = 3.6 },
		{ id = "B2", name = "glass screens over the counter, a speaking grille and a pass tray at each window", r = { -86, -717.0, -68, -716.6 }, kind = "flat", status = "parts", lib = "Town Hall's screens (named Screen, not Glass: nobody washes them)", face = "N" },
		{ id = "B3", name = "window numbers 1, 2, 3 over the screens", r = { -86, -717.1, -68, -717.0 }, kind = "flat", status = "parts", lib = "parts (Merriweather, as the frieze)", face = "N" },
		{ id = "B4", name = "a screen at each window, on the tellers' side", r = { -86, -716.4, -68, -715.8 }, kind = "flat", status = "have", lib = "DeskComputer ×3", face = "S" },
		{ id = "B5", name = "queue posts and belts (one lane, walk-through), the WAIT HERE stand at its end", r = { -80, -733, -76, -725 }, kind = "posts", status = "parts", lib = "parts: bronze-coloured posts, a navy belt", face = "S" },
		{ id = "B6", name = "the waiting bench, under the west windows", r = { -93, -735.2, -91.4, -730.8 }, kind = "solid", seats = 2, status = "have", lib = "Bench", face = "E", high = 2.8, access = true },
		{ id = "B7", name = "the writing desk for forms and pens, under the window", r = { -80.7, -741, -75.0, -739.5 }, kind = "solid", status = "parts", lib = "parts (dark wood, a leaflet rack on it)", face = "S", high = 3.6, access = true },
		{ id = "B8", name = "the round strongroom door, shut, seen over the counter", r = { -83.5, -711.6, -76.5, -711.15 }, kind = "solid", status = "new", lib = "the round steel vault door (Julie's yes, item 10)", face = "N", high = 7.5 },
		{ id = "B9", name = "pendants over the hall (3) and the lobby's lantern", r = { -81, -730, -80.6, -729.6 }, kind = "flat", status = "have", lib = "Town Hall's pendant (TownHall.luau) ×3; Lantern", face = "-" },
		{ id = "B10", name = "the cash machine, in the boulevard wall (outside)", r = { -46, -740, -45, -737 }, kind = "flat", status = "new", lib = "the cash machine without a bank's name (Julie's yes, item 10)", face = "E" },
		{ id = "B11", name = "the cash machine's back, in a panelled cupboard", r = { -48.5, -741, -46, -735.25 }, kind = "solid", status = "parts", lib = "parts (limestone-look panels, a locked door)", face = "W", high = 9 },
		{ id = "B12", name = "the bank's name and a clock over the lobby's inner doors", r = { -73, -735.85, -66, -735.55 }, kind = "flat", status = "have", lib = "UrbanLivingTableClock (the wall face); the name in parts", face = "S" },
		{ id = "B13", name = "a leaflet rack on the corner's wall", r = { -56.5, -741, -52.5, -740.7 }, kind = "flat", status = "parts", lib = "parts", face = "S" },
		{ id = "B14", name = "the tellers' chairs (3)", r = { -85, -715.6, -69, -712.6 }, kind = "chairs", status = "have", lib = "CateringConferenceChair ×3", face = "N" },
		{ id = "B15", name = "a plant in the hall's corner, by the teller line", r = { -93, -719.55, -91.6, -718.15 }, kind = "solid", status = "have", lib = "HousePlant", face = "-", high = 4.5 },
		-- the cash room
		{ id = "B16", name = "the deposit safe and the cash trolley", r = { -87.9, -704.5, -85.15, -703 }, kind = "solid", status = "parts", lib = "parts (steel-grey, not Metal)", face = "N", high = 4.0 },
		{ id = "B17", name = "a wall shelf of sealed bags and the courier's log book", r = { -93, -711.0, -91.2, -710.85 }, kind = "flat", status = "parts", lib = "parts; OfficeBinderRow", face = "S" },
		-- the back office
		{ id = "B18", name = "desk with two screens", r = { -74.85, -705.8, -69.85, -703 }, kind = "table", set = "bo1", status = "parts", lib = "Enterprise Center's desk; DeskComputerDual", face = "N", high = 2.6 },
		{ id = "", name = "its chair", r = { -74.85, -708.8, -69.85, -705.8 }, kind = "chairs", set = "bo1" },
		{ id = "B19", name = "desk with one screen", r = { -69.85, -705.8, -64.85, -703 }, kind = "table", set = "bo2", status = "parts", lib = "Enterprise Center's desk; DeskComputer", face = "N", high = 2.6 },
		{ id = "", name = "its chair", r = { -69.85, -708.8, -64.85, -705.8 }, kind = "chairs", set = "bo2" },
		{ id = "B20", name = "the copier", r = { -64.85, -705.6, -61.85, -703 }, kind = "solid", status = "have", lib = "OfficeCopier", face = "N", high = 4.0 },
		{ id = "B21", name = "binder shelf: binders, paper and document boxes", r = { -74.85, -710.85, -68.85, -709.85 }, kind = "solid", status = "parts", lib = "parts; OfficeBinderRow, OfficeReamStack, DocumentBox", face = "S", high = 7.0 },
		-- adviser's office 1
		{ id = "B22", name = "office 1: two chairs for customers", r = { -51, -734.95, -46, -731.95 }, kind = "chairs", set = "o1", seats = 2, status = "have", lib = "CateringConferenceChair ×2", face = "S" },
		{ id = "B23", name = "office 1: the adviser's desk, a screen and the desk clock", r = { -51, -731.95, -46, -729.15 }, kind = "table", set = "o1", status = "parts", lib = "Enterprise Center's desk; DeskComputer, UrbanLivingTableClock", face = "N", high = 2.6 },
		{ id = "B24", name = "office 1: the adviser's chair", r = { -51, -729.15, -46, -726.15 }, kind = "chairs", set = "o1", status = "have", lib = "CateringConferenceChair", face = "N" },
		{ id = "B25", name = "office 1: a plant by the glass", r = { -57.15, -734.95, -55.75, -733.55 }, kind = "solid", status = "have", lib = "HousePlant", face = "-", high = 4.5 },
		{ id = "B26", name = "office 1: a framed print", r = { -51, -735.0, -47, -734.95 }, kind = "flat", status = "have", lib = "UrbanLivingSkylinePrint", face = "S" },
		-- adviser's office 2
		{ id = "B27", name = "office 2: two chairs for customers", r = { -51, -725.85, -46, -722.85 }, kind = "chairs", set = "o2", seats = 2, status = "have", lib = "CateringConferenceChair ×2", face = "S" },
		{ id = "B28", name = "office 2: the adviser's desk, a screen and the desk clock", r = { -51, -722.85, -46, -720.05 }, kind = "table", set = "o2", status = "parts", lib = "Enterprise Center's desk; DeskComputer, UrbanLivingTableClock", face = "N", high = 2.6 },
		{ id = "B29", name = "office 2: the adviser's chair", r = { -51, -720.05, -46, -717.05 }, kind = "chairs", set = "o2", status = "have", lib = "CateringConferenceChair", face = "N" },
		{ id = "B30", name = "office 2: a plant by the glass", r = { -57.15, -718.45, -55.75, -717.05 }, kind = "solid", status = "have", lib = "HousePlant", face = "-", high = 4.5 },
		{ id = "B31", name = "office 2: a framed print", r = { -51, -725.85, -47, -725.8 }, kind = "flat", status = "have", lib = "UrbanLivingSkylinePrint", face = "S" },
		-- the staff room and the washroom
		{ id = "B32", name = "staff table for two, against the wall", r = { -48.5, -716.75, -46, -712.35 }, kind = "table", set = "st", status = "have", lib = "BreakroomTable", face = "W", high = 2.5 },
		{ id = "", name = "its chairs", r = { -51.5, -716.75, -48.5, -712.35 }, kind = "chairs", set = "st" },
		{ id = "B33", name = "kitchenette: the fridge under, the microwave, brewer and a sink on it", r = { -48.5, -712.35, -46, -709.0 }, kind = "solid", status = "have", lib = "CateringMiniFridge, CateringMicrowave, TCCoffeeBrewer; the counter and sink from parts", face = "W", high = 3.6 },
		{ id = "B34", name = "coat hooks and a notice board", r = { -57.15, -712.0, -57.0, -709.5 }, kind = "flat", status = "parts", lib = "parts", face = "E" },
		{ id = "B35", name = "toilet, grab bars", r = { -48.4, -705.6, -46, -703 }, kind = "solid", status = "have", lib = "SawyerToilet, GrabBar", face = "N", high = 2.8 },
		{ id = "B36", name = "vanity and mirror", r = { -51.6, -705.05, -48.6, -703 }, kind = "solid", status = "have", lib = "SawyerVanity", face = "N", high = 3.0 },
	},
})

----------------------------------------------------------------------------------------------------
-- Doggie Daycare (x -186 to -140): the bright dog house
----------------------------------------------------------------------------------------------------
table.insert(PLACES, {
	key = "daycare", name = "Doggie Daycare", feel = "the bright dog house",
	box = { -185, -741, -141, -719 },
	shell = { -186, -742, -140, -718 },
	walls = {
		-- the play room | reception and grooming (the play room's gate from reception at z -740 to -736)
		{ -160.15, -741, -159.85, -740 },
		{ -160.15, -736, -159.85, -719 },
		-- the play room's south wall (the nap room's door x -171.1 to -167.1, the small dogs' x -164.15 to -160.15)
		{ -175.15, -731.15, -171.1, -730.85 },
		{ -167.1, -731.15, -164.15, -730.85 },
		{ -175.15, -730.85, -174.85, -719 }, -- the play room's way to the yard | the nap room
		{ -167.1, -730.85, -166.8, -719 }, -- the nap room | small dogs
		-- reception's south wall (grooming's door x -159.85 to -155.85)
		{ -155.85, -733.15, -141, -732.85 },
		-- grooming | the staff room (its door z -723.85 to -719.85)
		{ -152.15, -732.85, -151.85, -723.85 },
		{ -152.15, -719.85, -151.85, -719 },
		-- the washroom, in the staff room's corner (its door x -151.85 to -147.85 in its south wall)
		{ -146.3, -732.85, -146.0, -724.85 },
		{ -147.85, -725.15, -146.0, -724.85 },
	},
	rooms = {
		{ "guest", "reception", { -152, -741, -141, -733.15 } },
		{ "staff", "behind the reception counter", { -159.85, -741, -152, -733.15 } },
		{ "staff", "the big play room", { -185, -741, -160.15, -731.15 } },
		{ "staff", "the big play room's way to the yard", { -185, -731.15, -175.15, -719 } },
		{ "staff", "the nap room", { -174.85, -730.85, -167.1, -719 } },
		{ "staff", "the small dogs' room", { -166.8, -730.85, -160.15, -719 } },
		{ "staff", "grooming and the bath", { -159.85, -732.85, -152.15, -719 } },
		{ "staff", "the staff room", { -151.85, -724.85, -141, -719 } },
		{ "staff", "the staff room", { -146.0, -732.85, -141, -724.85 } },
		{ "wc", "the washroom", { -151.85, -732.85, -146.3, -725.15 } },
	},
	floors = {
		{ name = "reception", desc = "pale oak-look vinyl", rgb = { 212, 192, 160 }, light = true },
		{ name = "the play rooms and the nap room", desc = "rubber floor in pale sage (soft for paws, mopped)", rgb = { 180, 192, 168 }, light = true },
		{ name = "grooming and the bath", desc = "pale grey non-slip tiles", rgb = { 204, 204, 198 }, light = true },
		{ name = "the staff room", desc = "warm grey vinyl", rgb = { 204, 198, 186 }, light = true },
		{ name = "the washroom", desc = "white tiles", rgb = { 234, 232, 226 }, light = true },
	},
	-- the front door in the gabled porch (5 wide); the staff door on the east wall (4 wide, about 10 from the bay: 9.4 to its corner)
	front = { door = { -149.5, -742, -144.5, -741 }, clear = { -150.5, -741, -143.5, -736 } },
	back = { door = { -141, -727, -140, -723 }, clear = { -146, -728, -141, -722 }, drop = { -144, -728, -141, -722 }, name = "the staff door" },
	doors = {
		{ "the front door", { -149.5, -742, -144.5, -741 } },
		{ "the staff door", { -141, -727, -140, -723 } },
		{ "the yard door", { -183, -719, -177, -718 } },
	},
	clears = {
		{ "the play room's gate, reception side", { -159.85, -741, -154.85, -735 } },
		{ "the play room's gate, play room side", { -165.15, -741, -160.15, -735 } },
		{ "grooming's door, reception side", { -159.85, -738.15, -154.85, -733.15 } },
		{ "grooming's door, inside", { -159.85, -732.85, -154.85, -727.85 } },
		{ "the nap room's door, play room side", { -172.1, -736.15, -166.1, -731.15 } },
		{ "the nap room's door, inside", { -172.1, -730.85, -167.1, -725.85 } },
		{ "the small dogs' door, play room side", { -165.15, -736.15, -160.15, -731.15 } },
		{ "the small dogs' door, inside", { -165.15, -730.85, -160.15, -725.85 } },
		{ "the yard door, inside", { -184, -724, -176, -719 } },
		{ "the staff room's door, grooming side", { -157.15, -724.85, -152.15, -719 } },
		{ "the staff room's door, staff room side", { -151.85, -724.85, -146.85, -719 } },
		{ "the washroom's door, inside", { -151.85, -730.15, -146.85, -725.15 } },
	},
	targetClears = {},
	targets = { { "the reception counter, from reception", { -152, -741, -151.4, -737.15 } } },
	offices = {},
	lights = { { "the big play room (wide pendants, out of the dogs' reach)", 3 }, { "the small dogs' room", 1 }, { "the nap room (dimmed)", 1 }, { "reception", 2 }, { "grooming", 2 }, { "the staff room", 1 }, { "the washroom", 1 } },
	pieces = {
		-- reception
		{ id = "D1", name = "the reception counter (timber front, sage top), facing the door", r = { -154.4, -741, -152, -737.15 }, kind = "solid", status = "have", lib = "the shop counter (MainStreet's), in sage and timber", face = "E", high = 3.6 },
		{ id = "D2", name = "the counter flap (a half door, 4 wide)", r = { -152.3, -737.15, -152.0, -733.15 }, kind = "gate", status = "parts", lib = "parts", high = 3.6 },
		{ id = "D3", name = "till", r = { -153.6, -739.0, -152.5, -737.4 }, kind = "flat", status = "have", lib = "TCPosTerminal", face = "W" },
		{ id = "D4", name = "the shelf of treats and leads (for sale)", r = { -152, -734.4, -145.4, -733.15 }, kind = "solid", status = "parts", lib = "Copper Spoon's shelving (code); the treat bags and coiled leads from parts", face = "N", high = 6.0, access = true },
		{ id = "D5", name = "owners' bench", r = { -145.4, -734.75, -141, -733.15 }, kind = "solid", seats = 2, status = "have", lib = "Bench", face = "N", high = 2.8, access = true },
		{ id = "D6", name = "the daycare's paw sign and the day's board, over the counter", r = { -159.8, -741, -155.6, -740.85 }, kind = "flat", status = "parts", lib = "parts (TP.whiteboard for the day's board)", face = "S" },
		-- the big play room
		{ id = "D7", name = "round dog bed, large", r = { -185, -741, -181.8, -737.8 }, kind = "solid", status = "new", lib = "the round dog bed, large (Julie's yes, item 10)", face = "-", high = 1.0, reach = true },
		{ id = "D8", name = "round dog bed, large", r = { -185, -730.7, -181.8, -727.5 }, kind = "solid", status = "new", lib = "the round dog bed, large (item 10)", face = "-", high = 1.0, reach = true },
		{ id = "D9", name = "round dog bed, large", r = { -185, -727.5, -181.8, -724.3 }, kind = "solid", status = "new", lib = "the round dog bed, large (item 10)", face = "-", high = 1.0, reach = true },
		{ id = "D10", name = "the toy box (balls, rope toys, a squeaky bone)", r = { -172, -741, -169.6, -739.8 }, kind = "solid", status = "parts", lib = "parts (a timber box; the toys from parts)", face = "S", high = 1.6, reach = true },
		{ id = "D11", name = "water bowl", r = { -173.2, -741, -172.0, -739.8 }, kind = "bowl", status = "candidate", lib = "DogWaterBowl (a Candidate: pictures first)", face = "S" },
		{ id = "D12", name = "water bowl", r = { -176.35, -729.8, -175.15, -728.6 }, kind = "bowl", status = "candidate", lib = "DogWaterBowl (pictures first)", face = "W" },
		{ id = "D13", name = "leads on hooks and a towel shelf by the yard door", r = { -185, -724.0, -184.85, -720.0 }, kind = "flat", status = "parts", lib = "parts", face = "E" },
		-- the nap room: four low kennels along the west wall
		{ id = "D14", name = "low open kennel", r = { -174.85, -730.85, -172.25, -727.8875 }, kind = "solid", status = "new", lib = "the low open kennel (Julie's yes, item 10)", face = "E", high = 2.6, reach = true },
		{ id = "D15", name = "low open kennel", r = { -174.85, -727.8875, -172.25, -724.925 }, kind = "solid", status = "new", lib = "the low open kennel (item 10)", face = "E", high = 2.6, reach = true },
		{ id = "D16", name = "low open kennel", r = { -174.85, -724.925, -172.25, -721.9625 }, kind = "solid", status = "new", lib = "the low open kennel (item 10)", face = "E", high = 2.6, reach = true },
		{ id = "D17", name = "low open kennel", r = { -174.85, -721.9625, -172.25, -719 }, kind = "solid", status = "new", lib = "the low open kennel (item 10)", face = "E", high = 2.6, reach = true },
		{ id = "D18", name = "water bowl", r = { -168.3, -720.2, -167.1, -719 }, kind = "bowl", status = "candidate", lib = "DogWaterBowl (pictures first)", face = "W" },
		-- the small dogs' room
		{ id = "D19", name = "round dog bed, small", r = { -166.8, -725.7, -164.6, -723.5 }, kind = "solid", status = "new", lib = "the round dog bed, small (item 10)", face = "-", high = 0.8, reach = true },
		{ id = "D20", name = "round dog bed, small", r = { -166.8, -723.4, -164.6, -721.2 }, kind = "solid", status = "new", lib = "the round dog bed, small (item 10)", face = "-", high = 0.8, reach = true },
		{ id = "D21", name = "round dog bed, small", r = { -166.8, -721.1, -164.6, -719.0 }, kind = "solid", status = "new", lib = "the round dog bed, small (item 10)", face = "-", high = 0.8, reach = true },
		{ id = "D22", name = "water bowl", r = { -166.8, -730.85, -165.6, -729.65 }, kind = "bowl", status = "candidate", lib = "DogWaterBowl (pictures first)", face = "S" },
		-- grooming and the bath
		{ id = "D23", name = "the dog bath: a raised tub with steps, its hose", r = { -159.85, -724.6, -157.35, -719.0 }, kind = "solid", status = "parts", lib = "parts (white tub, steps); TradeFaucet", face = "E", high = 3.4, reach = true },
		{ id = "D24", name = "the grooming table, its arm and the dryer over it", r = { -154.65, -732.85, -152.15, -728.85 }, kind = "solid", status = "parts", lib = "parts", face = "W", high = 3.0, reach = true },
		{ id = "D25", name = "a wall shelf of shampoos and towels", r = { -159.85, -728.0, -159.7, -725.0 }, kind = "flat", status = "parts", lib = "parts", face = "E" },
		-- the staff room and the washroom
		{ id = "D26", name = "kitchenette: the fridge under, the microwave, brewer and a sink on it", r = { -146.0, -732.85, -141, -730.45 }, kind = "solid", status = "have", lib = "CateringMiniFridge, CateringMicrowave, TCCoffeeBrewer; the counter and sink from parts", face = "S", high = 3.6 },
		{ id = "D27", name = "staff lockers", r = { -146.85, -720.25, -141, -719 }, kind = "solid", status = "parts", lib = "parts", face = "N", high = 6.5 },
		{ id = "D28", name = "coat hooks and the dogs' day sheets", r = { -151.85, -724.0, -151.7, -720.5 }, kind = "flat", status = "parts", lib = "parts", face = "E" },
		{ id = "D29", name = "toilet, grab bars", r = { -151.85, -732.85, -149.45, -730.25 }, kind = "solid", status = "have", lib = "SawyerToilet, GrabBar", face = "S", high = 2.8 },
		{ id = "D30", name = "vanity and mirror", r = { -149.3, -732.85, -146.3, -730.8 }, kind = "solid", status = "have", lib = "SawyerVanity", face = "S", high = 3.0 },
	},
})

-- The yard (World's, as picture 49 places it): listed so each piece says where it comes from; only the
-- bowls' 3 clear is checked here (picture 49's own checks cover the rest).
local YARD = {
	box = { -189, -718, -139, -696 },
	pieces = {
		{ id = "Y1", name = "the fence, 5 high", r = { -189, -718, -139, -696 }, kind = "flat", status = "have", lib = "the dog run's black railing (WillowCrescentPark.luau)" },
		{ id = "Y2", name = "two gates in a row from the yard door", r = { -183, -718, -177, -715 }, kind = "solid", status = "have", lib = "the dog run's double gate (WillowCrescentPark.luau)" },
		{ id = "Y3", name = "the walk-out gate, 6 wide, to the path", r = { -146, -696.6, -140, -695.4 }, kind = "flat", status = "have", lib = "the dog run's gate, made 6 wide" },
		{ id = "Y4", name = "artificial grass", r = { -189, -718, -139, -696 }, kind = "flat", status = "parts", lib = "a turf texture on the yard's ground (parts)" },
		{ id = "Y5", name = "the agility tunnel", r = { -184, -711.8, -171.2, -705.2 }, kind = "solid", status = "new", lib = "the agility tunnel (Julie's yes, item 10)" },
		{ id = "Y6", name = "the ramp (an A-frame)", r = { -166, -712, -157, -709.5 }, kind = "solid", status = "parts", lib = "parts (timber, non-slip slats)" },
		{ id = "Y7", name = "three jumps", r = { -153.6, -712.5, -142.4, -712 }, kind = "solid", status = "parts", lib = "parts (two posts and a bar each)" },
		{ id = "Y8", name = "the splash pool", r = { -178.6, -703.6, -173.4, -698.4 }, kind = "solid", status = "parts", lib = "parts (a low round pool, its water a surface)" },
		{ id = "Y9", name = "the paved pad round it, 11 × 8 (the yard washer's place)", r = { -181.5, -705, -170.5, -697 }, kind = "flat", status = "parts", lib = "parts (pavers)" },
		{ id = "Y10", name = "the shade sail on three posts", r = { -165, -708, -150, -699 }, kind = "flat", status = "parts", lib = "parts (smooth, not Fabric)" },
		{ id = "Y11", name = "the bench", r = { -186.5, -716, -185.5, -712 }, kind = "solid", status = "have", lib = "Bench" },
		{ id = "Y12", name = "the tap, on the back wall by the bowls", r = { -167.2, -718, -166.2, -717.8 }, kind = "flat", status = "have", lib = "TradeFaucet on a post" },
		{ id = "Y13", name = "water bowl", r = { -168.6, -717.9, -167.4, -716.7 }, kind = "bowl", status = "candidate", lib = "DogWaterBowl (pictures first)", face = "S" },
		{ id = "Y14", name = "water bowl", r = { -166.0, -717.9, -164.8, -716.7 }, kind = "bowl", status = "candidate", lib = "DogWaterBowl (pictures first)", face = "S" },
		{ id = "Y15", name = "the dog-waste bin and bag station, by the walk-out gate", r = { -148.4, -697.6, -147.0, -696.2 }, kind = "solid", status = "have", lib = "ParkDogBagStation, ParkLitterBin" },
		{ id = "Y16", name = "where two dogs wait, 6 × 6 (kept clear)", r = { -146, -702, -140, -696 }, kind = "flat", status = "parts", lib = "nothing stands there" },
	},
}

-- The courier's hand-over spot, just outside the bank's 3-wide side door. The car park as Julie approved it
-- ("Yes, five spaces", APPROVALS_2026-12-31.md item 15; Transportation & Logistics' plan A, World's picture 49
-- and DOWNTOWN 2.5): the drive 16 wide, one drop-off space along the daycare's walk, the east row's four
-- stalls, the bay at the car park's end. Vans back in from Commerce Way: there's no turning space.
local PARK18 = { x0 = -137, x1 = -94, z0 = -742, z1 = -696, aisle = { -125, -109 }, stallEnd = -706, mouth = 4 }
local DROP18 = { -137, -742, -129, -725 } -- the drop-off space, a car parked along the drive
local EAST18 = { -109, -742, -95, -706 } -- the east row's four stalls (9 each, from the drive to a stud short of the edge)
local BAY18 = { -132, -718, -121, -696 }
local CARE_WALK = { -140, -742, -137, -718 } -- the daycare's walk, along its east wall
local COURIER_SPOT = { -99, -706, -94, -701 }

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

-- the 3 clear in front of a bowl: its width plus 0.6 each side, 3 deep, on its face
local function before(a)
	local r = a.r
	if a.face == "N" then return { r[1] - 0.6, r[2] - 3, r[3] + 0.6, r[2] } end
	if a.face == "S" then return { r[1] - 0.6, r[4], r[3] + 0.6, r[4] + 3 } end
	if a.face == "E" then return { r[3], r[2] - 0.6, r[3] + 3, r[4] + 0.6 } end
	return { r[1] - 3, r[2] - 0.6, r[1], r[4] + 0.6 }
end

local function clip(r, q) return { math.max(r[1], q[1]), math.max(r[2], q[2]), math.min(r[3], q[3]), math.min(r[4], q[4]) } end
local function label(a) return (a.id ~= "" and a.id .. " " or "") .. a.name end
local WALK = { chairs = true, posts = true }

local RESULTS = {}

for _, P in PLACES do
	print(string.format("== %s (%s), inside %s", P.name, P.feel, rectText(P.box)))
	local G = Grid(P.box)
	local byKind = { guest = {}, office = {}, staff = {}, wc = {}, closed = {} }
	for _, rm in P.rooms do table.insert(byKind[rm[1]], rm[3]) end
	local function inStaff(x, z)
		for _, r in byKind.staff do if x > r[1] and x < r[3] and z > r[2] and z < r[4] then return true end end
		return false
	end
	local clearAll = { { "the front door", P.front.clear }, { P.back.name, P.back.clear } }
	for _, c in P.clears do table.insert(clearAll, c) end
	local clearByName = {}
	for _, c in clearAll do clearByName[c[1]] = c[2] end

	-- 1. overlaps: pieces with pieces, walls and the kept-clear areas; everything inside the shell
	local n0 = fails
	for i, a in P.pieces do
		if a.kind ~= "flat" then
			check(inside(a.r, P.box), label(a) .. " is inside the shell")
			for j = i + 1, #P.pieces do
				local b = P.pieces[j]
				if b.kind ~= "flat" and hit(a.r, b.r) then
					check(a.set ~= nil and a.set == b.set, string.format("%s overlaps %s", label(a), label(b)))
				end
			end
			for _, w in P.walls do check(not hit(a.r, w), label(a) .. " is in a wall") end
			for _, c in clearAll do check(not hit(a.r, c[2]), label(a) .. " is in the clear area of " .. c[1]) end
		end
	end
	if fails == n0 then print("  no piece overlaps another, a wall or a door's clear area") end

	-- the floor: walls; pieces by kind; rooms by kind
	local walls = G.new(false)
	for _, w in P.walls do G.paint(walls, w, true) end
	local function paintRooms(kinds)
		local g = G.new(false)
		for _, k in kinds do for _, r in byKind[k] do G.paint(g, r, true) end end
		return g
	end
	local guest = paintRooms({ "guest" })
	local notGuest = paintRooms({ "office", "staff", "wc", "closed" })
	local staff = paintRooms({ "staff" })
	local closed = paintRooms({ "closed" })
	local solid, walkers, gates, posts = G.new(false), G.new(false), G.new(false), G.new(false)
	for _, a in P.pieces do
		if a.kind == "solid" or a.kind == "table" or a.kind == "bowl" then G.paint(solid, a.r, true) end
		if WALK[a.kind] then G.paint(walkers, a.r, true) end
		if a.kind == "posts" then G.paint(posts, a.r, true) end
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

	-- 2. customers' aisles of 6, from the front door: measured from the chairs, stools and queue posts
	local b6 = union(walls, solid, walkers, gates, notGuest)
	local ok6 = G.erode(b6, math.floor((3 - 0.05) / STEP))
	local s6 = G.seed(ok6, P.front.clear)
	check(s6 ~= nil, "a 6 x 6 square fits inside the front door")
	local reach6 = G.flood(ok6, s6)
	local swept6 = G.dilate(reach6, math.floor((3 - 0.05) / STEP))
	local targets = {}
	for _, a in P.pieces do
		if a.access then table.insert(targets, { label(a), a.r }) end
	end
	for _, t in P.targets do table.insert(targets, t) end
	for _, name in P.targetClears do table.insert(targets, { name, clearByName[name] }) end
	local miss = 0
	for _, t in targets do
		if not check(G.any(swept6, grow(t[2], 2.0)), "a 6-wide aisle passes within 2 of " .. t[1]) then miss += 1 end
	end
	print(string.format("  a 6-wide aisle from the front door reaches %d of %d counters, windows, seats and doors", #targets - miss, #targets))

	-- 3. the customers' floor reached by a 5-wide way (chairs and queue posts walk-through)
	local b5 = union(walls, solid, gates, notGuest)
	local ok5 = G.erode(b5, math.floor((2.5 - 0.05) / STEP))
	local reach5 = G.flood(ok5, G.seed(ok5, P.front.clear))
	local swept5 = G.dilate(reach5, math.floor((2.5 - 0.05) / STEP))
	local freeGuest, sweptArea, leftOut = G.new(false), 0, 0
	for k = 1, N do
		if guest[k] and not b5[k] and not walkers[k] then
			if swept5[k] then sweptArea += STEP * STEP else freeGuest[k] = true leftOut += STEP * STEP end
		end
	end
	local pockets = {}
	for _, p in G.patches(freeGuest) do if p[1] >= 0.5 then table.insert(pockets, p) end end
	print(string.format("  the customers' floor reached by a 5-wide way: %.0f; narrower floor left out: %.1f in %d places of 0.5 or more", sweptArea, leftOut, #pockets))
	for _, p in pockets do print(string.format("    left out: %.1f at %s", p[1], rectText(p[2]))) end
	if P.sweptHall then
		check(#pockets == 0, "the swept hall has no corner the 5-wide way misses")
		-- the queue posts are walk-through: the sweeper's way covers the floor under them
		local under, covered = 0, 0
		for k = 1, N do
			if posts[k] then
				under += 1
				if swept5[k] then covered += 1 end
			end
		end
		check(under > 0 and covered == under, "the 5-wide sweeping way covers all the floor under the queue posts")
		print(string.format("  the queue posts and belts are walk-through: the 5-wide way sweeps %.0f of the %.0f under them", covered * STEP * STEP, under * STEP * STEP))
	end

	-- 4. behind the counters and in the back rooms: a 4-wide walk from the back door, the flaps open
	local b4 = union(walls, solid, closed)
	local ok4 = G.erode(b4, math.floor((2 - 0.05) / STEP))
	local s4 = G.seed(ok4, P.back.clear)
	check(s4 ~= nil, "a 4 x 4 square fits inside " .. P.back.name)
	local reach4 = G.flood(ok4, s4)
	local swept4 = G.dilate(reach4, math.floor((2 - 0.05) / STEP))
	local freeStaff = G.new(false)
	for k = 1, N do
		if staff[k] and not b4[k] and not swept4[k] then freeStaff[k] = true end
	end
	local sp = {}
	for _, p in G.patches(freeStaff) do if p[1] >= 0.5 then table.insert(sp, p) end end
	check(#sp == 0, "a 4-wide walk reaches all the floor behind the counters and in the back rooms")
	for _, p in sp do print(string.format("    not reached at 4 wide: %.1f at %s", p[1], rectText(p[2]))) end
	if #sp == 0 then print("  a 4-wide walk from " .. P.back.name .. " reaches all the floor behind the counters and in the back rooms") end
	local nReach, reachMiss = 0, 0
	for _, a in P.pieces do
		if a.reach then
			nReach += 1
			if not check(G.any(swept4, grow(a.r, 1.0)), "the 4-wide walk passes within 1 of " .. label(a)) then reachMiss += 1 end
		end
	end
	if nReach > 0 then print(string.format("  the 4-wide walk reaches %d of %d kennels, beds, baths and tables staff work at", nReach - reachMiss, nReach)) end

	-- 5. the washrooms: a 5 x 5 clear square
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

	-- 6. the back door: its clear and the 6 x 3 inside it, in one room
	-- a room may be drawn as more than one rect under one name
	local function covered(r, name)
		local area = 0
		for _, rm in P.rooms do
			if rm[2] == name then
				local q = rm[3]
				local w = math.min(r[3], q[3]) - math.max(r[1], q[1])
				local d = math.min(r[4], q[4]) - math.max(r[2], q[2])
				if w > 0 and d > 0 then area += w * d end
			end
		end
		return area >= (r[3] - r[1]) * (r[4] - r[2]) - 1e-6
	end
	local inOne = nil
	for _, rm in P.rooms do if covered(P.back.clear, rm[2]) and covered(P.back.drop, rm[2]) then inOne = rm[2] end end
	check(inOne ~= nil, P.back.name .. "'s clear area and its 6 x 3 lie in one room")
	if inOne then print(string.format("  %s: its 6 x 3 (%s) and its clear area lie in %s", P.back.name, rectText(P.back.drop), inOne)) end

	-- 7. the way to everything a customer goes to never goes behind a counter: the shortest way for a
	-- 2.4-wide walker (narrower than the flaps), chairs and posts walk-through, the flaps open
	local hP = math.floor((1.2 - 0.05) / STEP)
	local okP = G.erode(union(walls, solid, closed), hP)
	local sP = G.seed(okP, P.front.clear)
	local seenP, parent = G.flood(okP, sP)
	local behind = 0
	for _, t in targets do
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
	if behind == 0 then print("  the shortest way from the front door to each of them stays on the customers' side") end

	-- 8. the advisers' offices: a 4-wide way from the door to the customers' chairs (chairs not walked through)
	for _, o in P.offices do
		local room
		for _, rm in P.rooms do if rm[2] == o[1] then room = rm[3] end end
		local outside = G.new(true)
		G.paint(outside, room, false)
		local bo = union(walls, solid, walkers, outside)
		local oko = G.erode(bo, math.floor((2 - 0.05) / STEP))
		local reacho = G.dilate(G.flood(oko, G.seed(oko, clearByName[o[2]])), math.floor((2 - 0.05) / STEP))
		local seat
		for _, a in P.pieces do if a.id == o[3] then seat = a end end
		local chairs
		for _, a in P.pieces do if a.set == seat.set and a.seats then chairs = a end end
		check(G.any(reacho, grow(chairs.r, 1.0)), "a 4-wide way from " .. o[2] .. " reaches the customers' chairs")
		print(string.format("  %s: a 4-wide way from its door to the customers' chairs (%s)", o[1], chairs.id))
	end

	-- 9. the dog bowls: 3 clear before each, inside the room, the 4-wide walk reaching it (a bowl in a
	-- corner keeps the 3 in front whole; its side margin may end at the wall)
	for _, a in P.pieces do
		if a.kind == "bowl" then
			local cx, cz = (a.r[1] + a.r[3]) / 2, (a.r[2] + a.r[4]) / 2
			local room
			for _, rm in P.rooms do
				local q = rm[3]
				if cx > q[1] and cx < q[3] and cz > q[2] and cz < q[4] then room = q end
			end
			local f, core = before(a), before(a)
			if a.face == "N" or a.face == "S" then core[1], core[3] = a.r[1], a.r[3] else core[2], core[4] = a.r[2], a.r[4] end
			local ok = room ~= nil and inside(core, room)
			if room then f = clip(f, room) end
			a.clear = f
			for _, w in P.walls do if hit(f, w) then ok = false end end
			for _, b in P.pieces do if b ~= a and b.kind ~= "flat" and hit(f, b.r) then ok = false end end
			check(ok, label(a) .. " has 3 clear before it")
			check(G.any(swept4, f), "the 4-wide walk reaches the clear before " .. label(a))
			if ok then print(string.format("  %s: 3 clear before it, %s", label(a), rectText(f))) end
		end
	end

	-- 10. floors
	for _, f in P.floors do
		local l = lightness(f.rgb)
		local text = string.format("  floor, %s: %s, RGB %d,%d,%d, lightness %.0f", f.name, f.desc, f.rgb[1], f.rgb[2], f.rgb[3], l)
		if f.lighter then text ..= string.format(" (its lighter tile %d,%d,%d, %.0f)", f.lighter[1], f.lighter[2], f.lighter[3], lightness(f.lighter)) end
		if f.swept then text ..= ": swept" end
		print(text)
		if f.swept or f.light then check(l >= L145 - 1, f.name .. " is no darker than RGB 145 (lightness " .. string.format("%.0f", L145) .. ")") end
	end

	-- 11. lights and seats
	local nl, seats = 0, 0
	for _, l in P.lights do nl += l[2] end
	for _, a in P.pieces do seats += a.seats or 0 end
	check(nl <= 16, P.name .. " has 16 lights or fewer")
	print(string.format("  lights: %d (none casting shadows); seats for customers: %d", nl, seats))
	table.insert(RESULTS, { P = P, G = G, swept6 = swept6, swept5 = swept5, lights = nl, seats = seats, pockets = pockets, sweptArea = sweptArea })
end

-- the courier's hand-over spot, just outside the 3-wide side door
print("== The courier's door")
do
	local s = COURIER_SPOT
	check(s[1] >= PARK18.x0 and s[3] <= PARK18.x1 and s[2] >= PARK18.stallEnd and s[4] <= PARK18.z1, "the hand-over spot is on the car park's end, south of the stalls")
	check(not hit(s, EAST18) and not hit(s, DROP18), "the hand-over spot keeps clear of the east row's four stalls and the drop-off space")
	check(not hit(s, BAY18), "the hand-over spot keeps clear of the delivery bay")
	local staff = math.sqrt((BAY18[1] - -140) ^ 2 + (BAY18[2] - -723) ^ 2)
	check(staff <= 10, "the daycare's staff door is about 10 from the bay's corner")
	print(string.format("  the daycare's staff door (z -727 to -723) is %.1f from the delivery bay's corner, up the daycare's walk", staff))
	check(s[1] >= PARK18.aisle[2], "the hand-over spot keeps clear of the drive")
	check(s[3] == -94 and s[2] <= -706 and s[4] >= -703, "the hand-over spot meets the door across its whole width")
	check(s[3] - s[1] >= 5 and s[4] - s[2] >= 5, "the hand-over spot is 5 x 5")
	print(string.format("  the door stays 3 wide (z -706 to -703, the wall ends at -702); the hand-over spot outside: %s, 5 x 5, on the car park's end", rectText(s)))
	print("  inside: the 6 x 3 and the door's clear area in the cash room (above)")
end

-- the yard's bowls (picture 49's places)
print("== The yard's bowls (picture 49)")
for _, a in YARD.pieces do
	if a.kind == "bowl" then
		local f = before(a)
		local ok = inside(f, YARD.box)
		for _, b in YARD.pieces do if b ~= a and b.kind ~= "flat" and hit(f, b.r) then ok = false end end
		check(ok, label(a) .. " (yard) has 3 clear before it")
		if ok then print(string.format("  %s: 3 clear before it, %s", label(a), rectText(f))) end
	end
end

-- the piece lists, for the plan (paste into BANK_AND_DAYCARE_INTERIORS.md)
local STATUS = { have = "have", parts = "parts", new = "**new**", candidate = "*pictures first*" }
local FACES = { N = "the street (north)", S = "the back (south)", E = "east", W = "west", ["-"] = "-" }
local function listTable(name, pieces)
	print("")
	print("#### " .. name)
	print("")
	print("| # | Piece | Centre (x, z) | Size | Faces | From | Status |")
	print("|---|---|---|---|---|---|---|")
	for _, a in pieces do
		if a.id ~= "" then
			local cx, cz = (a.r[1] + a.r[3]) / 2, (a.r[2] + a.r[4]) / 2
			local size = if a.kind == "flat" then "-" else string.format("%s × %s", fmt(a.r[3] - a.r[1]), fmt(a.r[4] - a.r[2]))
			local at = if a.kind == "flat" and (a.r[3] - a.r[1]) < 0.5 and (a.r[4] - a.r[2]) < 0.5 then "-" else string.format("%s, %s", fmt(cx), fmt(cz))
			print(string.format("| %s | %s | %s | %s | %s | %s | %s |", a.id, a.name, at, size, FACES[a.face or "-"] or "-", a.lib or "", STATUS[a.status] or ""))
		end
	end
end
print("")
print("== The piece lists (centre x, z; size along x by along z; facing)")
for _, P in PLACES do listTable(P.name, P.pieces) end
listTable("The yard (World's, at picture 49's places)", YARD.pieces)

----------------------------------------------------------------------------------------------------
-- Picture 52
----------------------------------------------------------------------------------------------------
local S = 10 -- px a stud
local WX0, WZ0, WX1, WZ1 = -190, -748, -44, -694
local MX, MZ = 40, 150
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
local function dashed(r, colour, w) rect(r, "none", string.format('stroke="%s" stroke-width="%s" stroke-dasharray="5 3"', colour, w or 1.2)) end

local COL = {
	have = "#cfe8c4", haveLine = "#3f7a33", parts = "#cfe0f5", partsLine = "#2f62a8", new = "#fbd2a0", newLine = "#c46a10",
	candidate = "#e6d7f2", candidateLine = "#7a4aa8",
	wall = "#3a3a3a", chairsLine = "#b89a3a", clear = "#2f6db5", way = "#ffe9a8",
	staff = "#e3e1dc", office = "#e4ecf6", wc = "#eef3f3", closed = "url(#closed)", door = "#c46a10",
}

-- room names on the plan: shorter words, and a few moved off the furniture
local ROOM_LABELS = {
	["the banking hall and the lobby"] = "the banking hall", ["the banking hall's north-east corner"] = false,
	["adviser's office 1"] = "office 1", ["adviser's office 2"] = "office 2", ["the strongroom"] = "strongroom (shut)",
	["behind the reception counter"] = "staff", ["the big play room's way to the yard"] = "to the yard",
	["the small dogs' room"] = "small dogs", ["grooming and the bath"] = "grooming", ["the nap room"] = "nap room",
	["the big play room"] = "the big play room",
}
local ROOM_AT = {
	["the banking hall and the lobby"] = { -67, -727 }, ["the teller line"] = { -89.5, -713.5 },
	["adviser's office 1"] = { -54.6, -735.9 + 7.5 }, ["adviser's office 2"] = { -54.6, -717.9 },
	["behind the reception counter"] = { -157.4, -734.2 }, ["the staff room"] = { -148.6, -722.2 },
	["the big play room's way to the yard"] = { -179.6, -725.6 }, ["the nap room"] = { -169.7, -724.2 },
	["the small dogs' room"] = { -162.4, -723 }, ["grooming and the bath"] = { -155.6, -727 },
}

-- the lists' heights, to size the sheet
local function listRows(pieces)
	local n = 0
	for _, a in pieces do if a.id ~= "" then n += 1 end end
	return n
end
local maxRows = math.max(listRows(PLACES[1].pieces), listRows(PLACES[2].pieces), listRows(YARD.pieces))
local LY = Z(WZ1) + 58
local H = math.floor(LY + 70 + maxRows * 12.4 + 40)

add(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Helvetica, Arial, sans-serif">', W, H, W, H))
add([[<defs><pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><line x1="0" y1="0" x2="0" y2="6" stroke="#b89a3a" stroke-width="1"/></pattern><pattern id="closed" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="#8d8d8d"/><line x1="0" y1="0" x2="0" y2="8" stroke="#6a6a6a" stroke-width="3"/></pattern><pattern id="turn" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><line x1="0" y1="0" x2="0" y2="10" stroke="#ffffff" stroke-width="1.5" opacity="0.7"/></pattern></defs>]])
add(string.format('<rect width="%d" height="%d" fill="#fbfaf7"/>', W, H))
text(40, 40, "52  First Westbridge Bank and Doggie Daycare (site 18): the two insides, furnished (Interior Design, 2026-12-31)", 24, 'font-weight="700" fill="#1d1d1d"')
text(40, 66, "From above, north (Commerce Way) up, drawn to size. The bank on the boulevard corner (right), the shared car park, the daycare and its yard (left). Planning only: nothing is built, generated or uploaded.", 13, 'fill="#444"')
text(40, 86, "Green: in the library already. Blue: built from parts. Orange: generated new (Julie said yes to these on 2026-12-31, item 10; she sees each first). Purple: the dog bowls, still waiting for Julie's pictures. Yellow: where the 6-wide aisles from the front door reach.", 13, 'fill="#444"')
text(40, 106, "Hatched: chairs and the queue posts (walk-through). Dashed blue: kept clear at doors and 3 before each bowl; inside each back door the 6 × 3. Grey: staff rooms; pale blue: the advisers' offices; dark: the strongroom, never entered.", 13, 'fill="#444"')
text(40, 126, "The yard, the car park and the strips outside are World's, as picture 49 has them (drawn paler); the yard's pieces are listed to say where each comes from.", 13, 'fill="#444"')

-- the site round the two
rect({ WX0, WZ0, WX1, WZ1 }, "#dfe9d2")
rect({ -190, -748, -45, -742 }, "#d9d3c4") -- the front strip (paving and beds)
rect({ PARK18.x0, PARK18.z0, PARK18.x1, PARK18.z1 }, "#c9c9cc")
rect({ PARK18.aisle[1], -748, PARK18.aisle[2], PARK18.z0 }, "#c9c9cc")
do -- the drive's two corners at Commerce Way, cut back 4
	local m, zf = PARK18.mouth, -742
	add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#c9c9cc"/>', X(PARK18.aisle[1] - m), Z(zf), X(PARK18.aisle[1]), Z(zf), X(PARK18.aisle[1]), Z(zf + m)))
	add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#c9c9cc"/>', X(PARK18.aisle[2] + m), Z(zf), X(PARK18.aisle[2]), Z(zf), X(PARK18.aisle[2]), Z(zf + m)))
end
rect(CARE_WALK, "#e4ddd0") -- the daycare's walk
rect({ BAY18[3], PARK18.stallEnd, PARK18.x1, PARK18.z1 }, "url(#turn)")
for k = 0, 3 do -- the east row's four stalls
	local za = EAST18[2] + k * 9
	rect({ EAST18[1], za, EAST18[3], za + 9 }, "none", 'stroke="#ffffff" stroke-width="1.2"')
end
rect(DROP18, "none", 'stroke="#ffffff" stroke-width="1.2"')
do
	local dx, dz = X((DROP18[1] + DROP18[3]) / 2), Z((DROP18[2] + DROP18[4]) / 2)
	text(dx, dz + 3, "drop-off", 9, string.format('text-anchor="middle" fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke" transform="rotate(-90 %.1f %.1f)"', dx, dz))
end
rect(BAY18, "url(#hatch)", 'opacity="0.6"')
rect(BAY18, "none", 'stroke="#ffffff" stroke-width="1.5"')
text(X((BAY18[1] + BAY18[3]) / 2), Z((BAY18[2] + BAY18[4]) / 2) + 4, "delivery bay", 10, 'text-anchor="middle" fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke"')
text(X(-107.5), Z(-701) + 4, "the car park's end", 10, 'text-anchor="middle" fill="#ffffff" stroke="#6f6f73" stroke-width="2" paint-order="stroke"')
-- from the bay to the daycare's staff door, about 10
add(string.format('<polyline points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="none" stroke="#2f6db5" stroke-width="1.5" stroke-dasharray="4 3"/>',
	X(BAY18[1]), Z(BAY18[2] + 1), X(-138.5), Z(BAY18[2] + 1), X(-138.5), Z(-725)))
text(X(-135.5), Z(-719.6), "9.4", 9, 'text-anchor="middle" fill="#2f6db5" font-weight="600"')
text(X(-115), Z(-745) + 4, "car park (picture 49)", 10, 'text-anchor="middle" fill="#555"')
rect({ -94, -702, -45, -695 }, "#c4dcae") -- the bank's garden strip
text(X(-69.5), Z(-698) + 4, "the bank's garden strip", 10, 'text-anchor="middle" fill="#557a3a"')
text(X(-117), Z(-746) + 3, "", 9)
text(X(-150), Z(-745) + 4, "Commerce Way's south walk and the front strip", 10, 'text-anchor="middle" fill="#6b6455"')

-- the yard (World's)
rect(YARD.box, "#cfe3b8")
for _, a in YARD.pieces do
	if a.id ~= "Y1" and a.id ~= "Y4" then
		local st = a.status or "parts"
		if a.kind == "bowl" then
			dashed(before(a), COL.clear, 1)
		end
		local tx, tz = (a.r[1] + a.r[3]) / 2, (a.r[2] + a.r[4]) / 2
		if a.id == "Y5" then
			-- the tunnel's curve, as picture 49 draws it
			add(string.format('<polyline points="%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="none" stroke="%s" stroke-width="%d" stroke-linecap="round" opacity="0.9"/>',
				X(-183), Z(-706), X(-180), Z(-710), X(-176), Z(-711), X(-172), Z(-709), COL.new, 1.5 * S))
			add(string.format('<polyline points="%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="none" stroke="%s" stroke-width="1" opacity="0.9"/>',
				X(-183), Z(-706), X(-180), Z(-710), X(-176), Z(-711), X(-172), Z(-709), COL.newLine))
			tx, tz = -178, -712.6
		elseif a.id == "Y10" then
			add(string.format('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#ffffff" fill-opacity="0.55" stroke="%s" stroke-width="1"/>', X(-165), Z(-704), X(-150), Z(-699), X(-156), Z(-708), COL.partsLine))
			tx, tz = -157, -704
		elseif a.id == "Y8" then
			add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#a8d8ef" stroke="%s" stroke-width="1"/>', X(-176), Z(-701), 2.6 * S, COL.partsLine))
		else
			local op = (a.id == "Y9" or a.id == "Y16") and "0.45" or "0.8"
			rect(a.r, COL[st], string.format('stroke="%s" stroke-width="1" opacity="%s"', COL[st .. "Line"], op))
			if a.id == "Y16" then dashed(a.r, "#c0392b", 1.4) end
			if a.id == "Y9" then tx, tz = -172.3, -704 end
		end
		text(X(tx), Z(tz) + 3.5, a.id, 8.5, 'text-anchor="middle" fill="#333" font-weight="600"')
	end
end
rect(YARD.box, "none", 'stroke="#1f1f1f" stroke-width="2.5"')
text(X(-164), Z(-697.6) + 4, "the yard (World's, picture 49)", 11, 'text-anchor="middle" fill="#3f6a2a" font-weight="600"')

-- the two buildings
for _, R in RESULTS do
	local P, G = R.P, R.G
	rect(P.shell, COL.wall)
	rect(P.box, "#ffffff")
	for _, rm in P.rooms do if rm[1] ~= "guest" then rect(rm[3], COL[rm[1]]) end end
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
	dashed(P.front.clear, COL.clear)
	dashed(P.back.clear, COL.clear)
	rect(P.back.drop, "#dbe8f6", 'opacity="0.7"')
	dashed(P.back.drop, COL.clear, 2)
	for _, c in P.clears do dashed(c[2], COL.clear, 1) end
	for _, a in P.pieces do
		if WALK[a.kind] then rect(a.r, "url(#hatch)", string.format('stroke="%s" stroke-width="0.8"', COL.chairsLine)) end
	end
	for _, a in P.pieces do
		if not WALK[a.kind] and a.kind ~= "flat" then
			local st = a.status or "parts"
			local fill, line = COL[st], COL[st .. "Line"]
			if a.kind == "gate" then fill = "#ffe066" end
			if a.kind == "bowl" then dashed(a.clear or before(a), COL.clear, 1) end
			rect(a.r, fill, string.format('stroke="%s" stroke-width="1"', line))
		end
	end
	for _, a in P.pieces do
		if a.kind == "flat" and ((a.r[3] - a.r[1]) >= 0.5 or (a.r[4] - a.r[2]) >= 0.5) and inside(a.r, P.box) then
			local st = a.status or "parts"
			rect(a.r, COL[st], string.format('stroke="%s" stroke-width="1.6" opacity="0.95"', COL[st .. "Line"]))
		end
	end
	for _, a in P.pieces do
		if a.id ~= "" and a.kind ~= "flat" then
			local cx, cz = (a.r[1] + a.r[3]) / 2, (a.r[2] + a.r[4]) / 2
			text(X(cx), Z(cz) + 3.5, a.id:sub(2), 9, 'text-anchor="middle" fill="#222" font-weight="600"')
		end
	end
	for _, d in P.doors do rect(d[2], "#ffffff", string.format('stroke="%s" stroke-width="2"', COL.door)) end
	-- room names, short, with a halo so they read over the pieces
	local named = {}
	for _, rm in P.rooms do
		local r = rm[3]
		local short = ROOM_LABELS[rm[2]]
		if short ~= false and not named[rm[2]] and (r[3] - r[1]) * (r[4] - r[2]) > 35 then
			named[rm[2]] = true
			local at = ROOM_AT[rm[2]] or { (r[1] + r[3]) / 2, (r[2] + r[4]) / 2 }
			text(X(at[1]), Z(at[2]) + 3, short or rm[2], 9.5, 'text-anchor="middle" fill="#555" font-style="italic" stroke="#ffffff" stroke-width="3" paint-order="stroke"')
		end
	end
	text(X((P.shell[1] + P.shell[3]) / 2), Z(-748) - 6, P.name .. ": " .. P.feel, 15, 'text-anchor="middle" font-weight="700" fill="#1d1d1d"')
end

-- the bank's outside pieces: the cash machine, the courier's spot
local bank = PLACES[1]
for _, a in bank.pieces do
	if a.id == "B10" then
		rect({ -45.6, a.r[2], -44.4, a.r[4] }, COL.new, string.format('stroke="%s" stroke-width="1.6"', COL.newLine))
		text(X(-44.0) + 3, Z(-738.5) + 4, "cash machine (B10)", 9.5, 'fill="#c46a10"')
	end
end
rect(COURIER_SPOT, "#fde7c8", 'opacity="0.85"')
dashed(COURIER_SPOT, COL.door, 1.8)
text(X(-96.5), Z(-707) - 3, "hand-over", 9, 'text-anchor="middle" fill="#c46a10"')
text(X(-96.5), Z(-700.2) + 9, "spot 5 × 5", 9, 'text-anchor="middle" fill="#c46a10"')
text(X(-94) - 4, Z(-704.5) + 4, "", 9)
-- door labels
text(X(-69.5), Z(-742) + 12 - 18, "", 9)
text(X(-93.4), Z(-708.4) + 2, "courier's door, 3 wide", 9, 'text-anchor="end" fill="#c46a10"')
text(X(-139.6) + 2, Z(-725) + 4, "staff door", 9, 'fill="#c46a10"')
text(X(-180), Z(-718) + 34, "", 9)

-- scale and north
local sy = Z(WZ1) + 22
rect({ -190, -694 + 1.4, -180, -694 + 1.8 }, "#222")
text(X(-190), sy + 4, "0", 9)
text(X(-180) - 8, sy + 4, "10 studs", 9)
text(X(WX1) - 10, Z(WZ0) + 18, "N ↑", 12, 'text-anchor="end" font-weight="700" fill="#333"')

-- the lists
local colW = 492
local function list(n, title, sub, floors, pieces)
	local x = 40 + (n - 1) * colW
	local y = LY
	text(x, y, title, 15, 'font-weight="700" fill="#1d1d1d"')
	y += 17
	text(x, y, sub, 11, 'fill="#444"')
	y += 15
	for _, f in floors do
		if f.swept or f.light then
			add(string.format('<rect x="%d" y="%d" width="12" height="12" fill="%s" stroke="#888"/>', x, y - 10, hex(f.rgb)))
			local ft = string.format("%s: %s, lightness %.0f%s", f.name, f.desc, lightness(f.rgb), f.swept and " (swept)" or "")
			if #ft > 80 then ft = string.format("%s, lightness %.0f%s", f.desc, lightness(f.rgb), f.swept and " (swept)" or "") end
			text(x + 17, y, ft, 10.5, 'fill="#444"')
			y += 14
		end
	end
	y += 4
	for _, a in pieces do
		if a.id ~= "" then
			local st = a.status or "parts"
			add(string.format('<rect x="%d" y="%d" width="9" height="9" fill="%s" stroke="%s"/>', x, y - 8, COL[st], COL[st .. "Line"]))
			local s = (n == 3 and a.id or a.id:sub(2)) .. "  " .. a.name
			if #s > 78 then s = s:sub(1, 76) .. "…" end
			text(x + 13, y, s, 10, 'fill="#222"')
			y += 12.4
		end
	end
end
for n, R in ipairs(RESULTS) do
	local sub = if n == 1 then string.format("%d seats for customers · %d lights · swept hall %d", R.seats, R.lights, math.floor(R.sweptArea + 0.5))
		else string.format("%d seats for owners · %d lights · no inside floor on a sweeping job", R.seats, R.lights)
	list(n, R.P.name, sub, R.P.floors, R.P.pieces)
end
list(3, "The yard (World's, picture 49's places)", "fenced 5 high; artificial grass; bowls with 3 clear before each", {}, YARD.pieces)

add("</svg>")
fs.writeFile(OUT, table.concat(out, "\n"))
print("")
print(string.format("wrote %s; %s", OUT, fails == 0 and "all checks pass" or (fails .. " checks fail")))
