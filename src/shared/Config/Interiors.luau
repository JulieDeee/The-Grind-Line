--!strict
-- Config/Interiors (Interior Design; docs/world/SWAPPABLE_INTERIOR_STANDARD.md section 3, "Stored"):
-- the finishes a home's rooms can have, the three looks and the plain one, and their prices.
--
-- Approved by Julie (2026-12-27, the home-buying plan: "yes too all"): the 12 paints, the 9 floors,
-- $50 a room for paint and $100 a room for a floor. docs/world/OFFICE_PARK_FURNISHING.md section 10
-- has the same tables; Lakewalk Realty's sample boards and the Home app read their colours from here,
-- so what a player sees in the office is what they can buy.
--
--   * A finish is one of Roblox's own materials in a colour of ours (decision 3): paint is SmoothPlastic
--     (smooth; Julie's yes, 2026-12-27), floors are WoodPlanks, Carpet, CeramicTiles or Marble. Nothing here needs an upload.
--   * Any paint goes in any room. A room's floors depend on what it's used for (FLOORS_FOR).
--   * A look gives every room its walls and floor by what the room is used for (lookFinish). One
--     look fits every plan, so there's no copy for each plan.
--   * An open room keeps one floor all the way through: a living room with its kitchen takes the
--     living room's floor in every look, and wood or tile if the owner changes it.
--   * Only walls and floors are sold, one room at a time. Ceilings, wall tiles and splashbacks are
--     the standard package's and stay as they are.
--   * Colours are { r, g, b } (0-255), materials Enum.Material names, so this module needs no
--     Roblox APIs and can be tested with Lune (tests/interiors.luau).
--   * Ids never change once shipped: they're keys in saves (the home's `Changes`).

local Interiors = {}

export type Group = "Walls" | "Floor" | "Ceiling" | "Tiles" | "Splashback"
export type Kind = "Paint" | "Wood" | "Carpet" | "Tile" | "Stone"

export type Finish = {
	id: string,
	name: string, -- as players read it, in the Home app and on the office's boards
	group: "Walls" | "Floor",
	kind: Kind,
	material: string, -- an Enum.Material name
	color: { number }, -- { r, g, b }
}

-- Every paint's material: smooth (SmoothPlastic), Julie's yes on 2026-12-27; Plaster read as blotchy grey
-- concrete in the first room pictures. Office A's paint board (World's OfficePark) shows the same finish:
-- tests/run checks they agree.
local PAINT_MATERIAL = "SmoothPlastic"
Interiors.PAINT_MATERIAL = PAINT_MATERIAL

local function paint(id: string, name: string, r: number, g: number, b: number): Finish
	return { id = id, name = name, group = "Walls", kind = "Paint", material = PAINT_MATERIAL, color = { r, g, b } }
end
local function floor(id: string, name: string, kind: Kind, material: string, r: number, g: number, b: number): Finish
	return { id = id, name = name, group = "Floor", kind = kind, material = material, color = { r, g, b } }
end

-- The 12 paints, in the order of the office's board (3 rows of 4). The throw pillows come in the same
-- 12 colours (the standard, "Pillow colours").
Interiors.PAINTS = {
	paint("PaintWarmWhite", "Warm White", 242, 238, 230),
	paint("PaintCream", "Cream", 236, 226, 204),
	paint("PaintGreige", "Greige", 205, 196, 182),
	paint("PaintStoneGray", "Stone Gray", 176, 176, 172),
	paint("PaintCharcoal", "Charcoal", 72, 74, 78),
	paint("PaintSage", "Sage", 163, 177, 148),
	paint("PaintEucalyptus", "Eucalyptus", 122, 142, 124),
	paint("PaintDustyBlue", "Dusty Blue", 138, 162, 182),
	paint("PaintNavy", "Navy", 46, 62, 92),
	paint("PaintTerracotta", "Terracotta", 190, 114, 84),
	paint("PaintCaramel", "Caramel", 192, 146, 100),
	paint("PaintBlush", "Blush", 222, 188, 178),
}

-- The 9 floors, in the order of the office's board (3 rows of 3).
Interiors.FLOORS = {
	floor("FloorLightOak", "Light Oak", "Wood", "WoodPlanks", 196, 160, 116),
	floor("FloorHoneyOak", "Honey Oak", "Wood", "WoodPlanks", 176, 132, 86),
	floor("FloorWalnut", "Walnut", "Wood", "WoodPlanks", 108, 76, 54),
	floor("FloorOatmealCarpet", "Oatmeal Carpet", "Carpet", "Carpet", 204, 192, 172),
	floor("FloorCharcoalCarpet", "Charcoal Carpet", "Carpet", "Carpet", 86, 86, 90),
	floor("FloorCreamMarble", "Cream Marble", "Stone", "Marble", 230, 225, 216),
	floor("FloorWhiteTile", "White Tile", "Tile", "CeramicTiles", 230, 228, 222),
	floor("FloorWarmGrayTile", "Warm Gray Tile", "Tile", "CeramicTiles", 196, 194, 188),
	floor("FloorTerracottaTile", "Terracotta Tile", "Tile", "CeramicTiles", 184, 126, 94),
}

-- What the standard package keeps everywhere, in every look (not sold).
Interiors.FIXED = {
	Ceiling = { material = "Plaster", color = { 246, 244, 238 } },
	-- a bathroom's wall tiles and the bath's ledge: a shade warmer and darker than the white they were (230, 228,
	-- 222), so the pale silver on them shows (Julie's yes, 2026-12-28, from version 156's picture 16). The
	-- kitchen's splashback stays the white.
	Tiles = { material = "CeramicTiles", color = { 214, 210, 202 } },
	Splashback = { material = "CeramicTiles", color = { 230, 228, 222 } },
}

-- Prices in cash, one room at a time (Julie, 2026-12-27). Trying is free; the price is paid on Keep.
-- Gameplay takes the payment.
Interiors.PRICES = { Walls = 50, Floor = 100 }

-- The metal finishes' prices, in cash, for a kitchen's and a bathroom's (Julie, 2026-12-28: "yes the finishes
-- should cost money and yes they should be able to add it to the bathroom for an upgrade"). Silver is included
-- in both. A finish once bought stays that home's, so going back to it is free (InteriorRecord.checkMetal).
-- The amounts approved by Julie (2026-12-28, "Yes, use them"), game cash only; every amount is here, so a
-- change is one number. The finishes themselves are METAL_FINISHES, below.
Interiors.METAL_PRICES = {
	Kitchen = { Silver = 0, Chrome = 100, Gold = 250 },
	Bathroom = { Silver = 0, Chrome = 50, Gold = 100 },
}

local BY_ID: { [string]: Finish } = {}
for _, f in Interiors.PAINTS do BY_ID[f.id] = f end
for _, f in Interiors.FLOORS do BY_ID[f.id] = f end

function Interiors.get(id: string): Finish?
	return BY_ID[id]
end

-- A room's uses (the standard: an open-plan room "takes its main use and lists the others") decide
-- its floors. The wettest use decides: a bathroom, WC or laundry takes tile or marble; anything with
-- a kitchen or a dining end takes wood or tile; bedrooms, studies and living rooms take wood or
-- carpet; halls and landings take any floor.
local WET = { Bathroom = true, EnSuite = true, WC = true, Laundry = true }
local KITCHEN = { Kitchen = true, Dining = true }
local SOFT = { Living = true, Den = true, Study = true, Dressing = true, Studio = true }
local function isBedroom(use: string): boolean
	return string.sub(use, 1, 7) == "Bedroom"
end

local FLOORS_FOR: { [string]: { [Kind]: boolean } } = {
	Wet = { Tile = true, Stone = true },
	Kitchen = { Wood = true, Tile = true },
	Soft = { Wood = true, Carpet = true },
	Any = { Wood = true, Carpet = true, Tile = true, Stone = true },
}

-- Which of FLOORS_FOR a room with these uses takes.
function Interiors.floorClass(uses: { string }): string
	local class = "Any"
	for _, use in uses do
		if WET[use] then return "Wet" end
		if KITCHEN[use] then class = "Kitchen" end
	end
	if class == "Kitchen" then return class end
	for _, use in uses do
		if SOFT[use] or isBedroom(use) then return "Soft" end
	end
	return class
end

-- Whether a finish may go on this group in a room with these uses.
function Interiors.allows(uses: { string }, group: string, id: string): boolean
	local f = BY_ID[id]
	if not f or f.group ~= group then return false end
	if group == "Walls" then return true end
	return FLOORS_FOR[Interiors.floorClass(uses)][f.kind] == true
end

-- The floors a room with these uses can have, in the board's order.
function Interiors.floorsFor(uses: { string }): { Finish }
	local out = {}
	local kinds = FLOORS_FOR[Interiors.floorClass(uses)]
	for _, f in Interiors.FLOORS do
		if kinds[f.kind] then table.insert(out, f) end
	end
	return out
end

function Interiors.price(group: string): number?
	return (Interiors.PRICES :: any)[group]
end

-- Which metal finish a room with these uses has, as METAL_PRICES' row: its kitchen's, or else its
-- bathroom's; nil for a room with neither (a hall, a bedroom, the laundry closet).
function Interiors.metalRow(uses: { string }): string?
	for _, use in uses do
		if use == "Kitchen" then return "Kitchen" end
	end
	for _, use in uses do
		if use == "Bathroom" or use == "EnSuite" then return "Bathroom" end
	end
	return nil
end

-- What a metal finish costs in a room of that row; nil for a finish that isn't sold there.
function Interiors.metalPrice(row: string, id: string): number?
	local prices = (Interiors.METAL_PRICES :: any)[row]
	return prices and prices[id]
end

----------------------------------------------------------------------------------------------------
-- The looks: Keep it plain (the standard package, free with every home) and the three collections'.
-- Each gives the walls and floor by what a room is used for. `board` is what Lakewalk Realty's desk
-- board for the look shows: the living room's and the bedroom's walls, the living room's floor and
-- the collection's sofa fabric (the fabric isn't a finish: it's the board's own sample).
----------------------------------------------------------------------------------------------------
export type Look = {
	id: string,
	name: string,
	LivingWalls: string,
	LivingFloor: string,
	KitchenFloor: string, -- a kitchen or dining room of its own
	BedroomWalls: string,
	BedroomFloor: string,
	BathroomWalls: string,
	BathroomFloor: string,
	fabric: { name: string, material: string, color: { number } }?,
}

Interiors.LOOKS = {
	{
		id = "Plain", name = "Keep it plain",
		LivingWalls = "PaintWarmWhite", LivingFloor = "FloorLightOak", KitchenFloor = "FloorWhiteTile",
		BedroomWalls = "PaintWarmWhite", BedroomFloor = "FloorLightOak",
		BathroomWalls = "PaintWarmWhite", BathroomFloor = "FloorWhiteTile",
	},
	{
		id = "ModernComfort", name = "Modern Comfort",
		LivingWalls = "PaintCream", LivingFloor = "FloorLightOak", KitchenFloor = "FloorWhiteTile",
		BedroomWalls = "PaintBlush", BedroomFloor = "FloorOatmealCarpet",
		BathroomWalls = "PaintWarmWhite", BathroomFloor = "FloorWhiteTile",
		fabric = { name = "Cream boucle", material = "Fabric", color = { 236, 228, 212 } },
	},
	{
		id = "UrbanLiving", name = "Urban Living",
		LivingWalls = "PaintGreige", LivingFloor = "FloorWalnut", KitchenFloor = "FloorWarmGrayTile",
		BedroomWalls = "PaintNavy", BedroomFloor = "FloorCharcoalCarpet",
		BathroomWalls = "PaintStoneGray", BathroomFloor = "FloorWarmGrayTile",
		fabric = { name = "Caramel leather", material = "Leather", color = { 166, 104, 58 } },
	},
	{
		id = "NaturalRetreat", name = "Natural Retreat",
		LivingWalls = "PaintSage", LivingFloor = "FloorHoneyOak", KitchenFloor = "FloorTerracottaTile",
		BedroomWalls = "PaintEucalyptus", BedroomFloor = "FloorHoneyOak",
		BathroomWalls = "PaintCream", BathroomFloor = "FloorTerracottaTile",
		fabric = { name = "Sage linen", material = "Fabric", color = { 160, 172, 146 } },
	},
} :: { Look }

Interiors.PLAIN = "Plain"

local LOOK_BY_ID: { [string]: Look } = {}
for _, l in Interiors.LOOKS do LOOK_BY_ID[l.id] = l end

function Interiors.look(id: string): Look?
	return LOOK_BY_ID[id]
end

-- Which row of a look a room follows, by its uses: "Living" (living rooms, halls, landings, and an
-- open room with its kitchen), "Kitchen" (a kitchen or dining room of its own), "Bedroom" (bedrooms,
-- studies, dressing rooms), "Bathroom" (bathrooms, WCs, laundries), or nil (outdoors).
function Interiors.lookRow(uses: { string }): string?
	local main = uses[1]
	if main == nil or main == "Balcony" or main == "Terrace" or main == "Outdoor" then return nil end
	if WET[main] then return "Bathroom" end
	if isBedroom(main) or main == "Study" or main == "Dressing" or main == "Den" then return "Bedroom" end
	if KITCHEN[main] then return "Kitchen" end
	return "Living"
end

-- The finish a look gives a room's walls or floor.
function Interiors.lookFinish(lookId: string, uses: { string }, group: string): string?
	local l = LOOK_BY_ID[lookId] or LOOK_BY_ID[Interiors.PLAIN]
	local row = Interiors.lookRow(uses)
	if row == nil then return nil end
	local key = if group == "Walls"
		then (if row == "Kitchen" then "Living" else row) .. "Walls"
		elseif group == "Floor" then row .. "Floor"
		else nil
	if key == nil then return nil end
	return (l :: any)[key]
end

-- The look's own finish first, then the rest in the board's order: what the Home app's room page lists
-- (the 12 paints, or the 4 to 6 floors that suit the room).
function Interiors.options(lookId: string, uses: { string }, group: string): { string }
	local own = Interiors.lookFinish(lookId, uses, group)
	local list: { Finish } = if group == "Walls" then Interiors.PAINTS else Interiors.floorsFor(uses)
	local out = {}
	if own then table.insert(out, own) end
	for _, f in list do
		if f.id ~= own then table.insert(out, f.id) end
	end
	return out
end

----------------------------------------------------------------------------------------------------
-- The standard package (decision 6): the kitchen, bathroom, laundry, light fittings and blinds that
-- come with every home of a plan, free. Furniture isn't part of it. Sizes are studs: w across a
-- piece's front, h up, d from its front to its back. A prop is a model in ServerStorage's
-- InteriorProps (the server hands it to the screens that draw it), made in a claimed Studio turn;
-- while one isn't there, nothing is drawn in its place (a pendant falls back to the flush light). Its
-- front is its -Z, as the furniture's.
----------------------------------------------------------------------------------------------------
Interiors.TRIM = { material = "SmoothPlastic", color = { 244, 242, 236 } } -- skirting, filler, blinds' cassettes
Interiors.METAL = { material = "Metal", color = { 196, 196, 192 } } -- brushed nickel: the ceiling lights' rims and canopies
-- The metal finishes: one look on all of a room's metal. A kitchen's: the handles, the tap, the fridge, the
-- hood, the oven's panel and knobs, and the sink (Julie, 2026-12-27, on the steel's pictures: "i like the gold
-- and chrome kitchen look", then "and silver"; gold is all gold, "no i likethe gold fridge"). A bathroom's: the
-- bath's mixer, the shower's riser and its head (Julie, 2026-12-28: "yes they should be able to add it to the
-- bathroom for an upgrade"), and since her yes that evening the towel rail and the mirror's edge (BATH_EXTRAS).
-- The home's door handles follow one or the other (DOORS). The kitchen's and the bathroom's are chosen apart;
-- both come with silver. What
-- they cost is METAL_PRICES; which one a room shows is its record's (InteriorRecord.metalFor).
-- (Julie, 2026-12-28, on the three finishes' pictures: "the silver kitchen looks chrome and the chrome
-- kitchen looks silver can you swap the colors so they are correct": silver and chrome swapped values.)
-- None is Roblox's Metal: phones draw it with weak reflections, so its tint shows (a cool grey read slate
-- blue on a desktop and charcoal on a phone; a warm tint read brushed steel on a desktop and brass on a
-- phone). A smooth near-neutral colour looks the same on both (six tries, FLAT_A_INTERIOR.md section 14).
Interiors.METAL_FINISHES = {
	-- the pale one with a little more shine, leaning warm against the sky's blue in it (first tried as chrome)
	Silver = { material = "SmoothPlastic", color = { 238, 236, 231 }, reflectance = 0.2 },
	-- a deeper plain steel grey, a touch of shine (Julie's choice, 2026-12-28: option E, so chrome stands apart
	-- from silver; it was 202, 201, 199, which read nearly the same as silver; FLAT_A_INTERIOR.md section 16)
	Chrome = { material = "SmoothPlastic", color = { 154, 155, 156 }, reflectance = 0.05 },
	-- a warm brushed brass, as picture 33 read on the phone; smooth, so it reads gold on a computer too,
	-- where a warm Metal turned grey
	Gold = { material = "SmoothPlastic", color = { 196, 156, 86 }, reflectance = 0.05 },
}
Interiors.METAL_INCLUDED = "Silver" -- what every kitchen and bathroom comes with
-- The home's own door handles take the drawing's metal while it's up (Julie's yes, 2026-12-28; Executive
-- Development's ruling on which follows which). A door whose doorway touches a bathroom's floor (within
-- `touch`) follows that bathroom's finish; every other door inside the home follows the kitchen's
-- (InteriorLayout.doorMetal). They're the building's parts (Residential's), painted on the screen that draws
-- the inside and put back as they were when the drawing goes (InteriorDraw):
--   * a room door's handle (RoomDoor's `Handle`; a sliding door's `Pull`) is one bar through the leaf, so both
--     its sides show the one finish;
--   * the front door (tagged HomeDoor) has a knob, a rose and a deadbolt on each side: only the inside's
--     change (of each pair, the one on the hinge's inner side, which holds while the testers' entry swings
--     the door open). Its outside, seen from the landing, stays as the building has it, and if a pair isn't
--     two, the whole door stays;
--   * the balcony door's handles are on its balcony side and stay, as do every threshold and outside door.
Interiors.DOORS = {
	touch = 0.5,
	room = { "Handle", "Pull" },
	front = { "Knob", "Rose", "Deadbolt" },
}
-- Two more pieces in the bathroom's metal finish (Executive Development's proposal, 2026-12-28), on since
-- Julie's yes to version 156's pictures (2026-12-28). Each can be switched off alone.
Interiors.BATH_EXTRAS = {
	rail = true, -- a towel rail on the wall over the bath's ledge: out of every walk
	mirrorEdge = true, -- a thin edge round the basin's mirror
	-- the rail: its bar `length` along the wall, `up` over the bath's top, on two posts `out` from the wall
	RAIL = { length = 2.2, up = 1.6, out = 0.3, across = 0.08 },
	EDGE = 0.1, -- how far the edge shows round the glass, a plate behind it
}
Interiors.GLASS = { material = "Glass", color = { 226, 236, 238 }, transparency = 0.7 } -- the bath screen
-- the mirror: pale silver glass with no shine (a shine shows the sky, blue; Foil looked crumpled, 2026-12-27)
Interiors.MIRROR = { material = "Glass", color = { 196, 202, 206 } }

-- The kitchen (the standard, "Kitchens are modular"): 3-wide units along the run's place, a filler
-- for what's left, one worktop over every unit but the tall one, a tiled splashback from the worktop
-- to the wall cabinets, the wall cabinets over the sink and the plain unit, and the hood over the hob.
-- Two ways to draw it while Julie compares them (2026-12-27, "it looks like water color"):
--   * "Built" (option A): every unit made of parts here (InteriorLayout's builtKitchen), BUILT below;
--   * "Models" (option B): the generated models named in `units`, asked for one flat even colour.
Interiors.KITCHEN = {
	style = "Built",
	UNIT = 3, -- each unit's width
	WORKTOP = 3.3, -- the worktop's top over the floor
	WORKTOP_T = 0.15,
	OVERHANG = 0.05, -- the worktop past the units' fronts
	WALL_BOTTOM = 5.5, WALL_TOP = 7.9, WALL_D = 1.2, -- the wall cabinets, and the tall unit's top
	worktop = { material = "Marble", color = { 226, 222, 214 } }, -- a pale stone look (Granite renders dark brown)
	units = {
		Fridge = { prop = "KitchenFridge", tall = true }, -- a fridge-freezer behind a cabinet door
		Sink = { prop = "KitchenSinkUnit", above = "KitchenWallCabinet", tap = "TradeFaucet" },
		Hob = { prop = "KitchenOvenUnit", above = "KitchenHood" }, -- the oven under, the hob in the worktop
		Plain = { prop = "KitchenDrawerUnit", above = "KitchenWallCabinet" },
		Corner = { prop = "KitchenCornerUnit" }, -- for an L (not in the flats)
	},
	-- the ceramic hob set into the worktop over the oven's middle, both ways: black glass (Glass shows
	-- the sky) and four cooking rings a shade lighter, each { across, out from the middle, across }
	-- (2026-12-27, Executive Development: "the oven front and the hob read navy") no shine on either: any
	-- reflectance shows the blue sky, so both are a plain neutral black
	HOB = {
		w = 2.0, d = 1.7,
		glass = { material = "SmoothPlastic", color = { 20, 20, 20 } },
		ring = { material = "SmoothPlastic", color = { 56, 56, 56 } },
		zones = { { -0.5, 0.4, 0.72 }, { 0.5, 0.4, 0.56 }, { -0.5, -0.42, 0.56 }, { 0.5, -0.42, 0.72 } },
	},
	-- Option A, built: sizes in studs.
	BUILT = {
		front = { material = "SmoothPlastic", color = { 246, 246, 243 } }, -- fronts, housing, filler: one even white
		gap = { material = "SmoothPlastic", color = { 140, 140, 138 } }, -- seen only in the gaps between fronts
		-- the plinth, set back, and the fridge's feet. Very dark greys pick up the shade's cool light and read
		-- navy, so the darks lean a touch warm to read neutral (the oven's window too)
		plinth = { material = "SmoothPlastic", color = { 74, 69, 64 } },
		-- the metal (handles, tap, fridge, hood, oven panel, sink) is the room's metal finish (METAL_FINISHES)
		glass = { material = "SmoothPlastic", color = { 20, 20, 20 } }, -- the oven's door: neutral black, no shine
		window = { material = "SmoothPlastic", color = { 46, 43, 40 } }, -- its window, a shade lighter
		filter = { material = "SmoothPlastic", color = { 96, 96, 96 } }, -- under the hood
		-- the worktop's front edge: plain, in the marble's own grey (Roblox's marble showed dark blotches
		-- on that narrow face), one strip along each stretch
		edge = { material = "SmoothPlastic", color = { 214, 211, 205 } },
		EDGE = 0.01, -- how far the edge strip stands in front of the stone
		PLINTH = 0.4, PLINTH_IN = 0.25, -- the plinth's height, and how far it's set back
		GAP = 0.03, -- between fronts
		END = 0.02, -- a white end panel where the run ends beside a base unit
		SLAB = 0.05, RAIL = 0.05, STILE = 0.24, -- a shaker front: the slab, its frame's depth and width
		BEVEL = false, -- the frame bevelled inside: 4 more parts a front (40 in the flat, over its 320)
		-- the bars on two posts: 2 more parts a handle (26 in the flat); else flat bars on the front. ON since
		-- 2026-12-27 (Executive Development's pick for Julie; the flats' limit raised from 300 to 320 for it)
		POSTS = true,
		HANDLE = { d = 0.07, flat = 0.12, post = 0.05, out = 0.14, door = 0.7, drawer = 1.1, wall = 0.6 },
		SINK = { w = 2.2, d = 1.45, depth = 0.8, back = 0.975, rim = 0.1 }, -- the bowl; `back` from the wall
		OVEN = { strip = 0.46, knob = { 0.2, 0.1 }, knobs = { -1.05, -0.65, 0.65, 1.05 } }, -- knob: across, long
		FRIDGE = { h = 6.4, foot = 0.12, split = 2.42, door = 0.09, panel = 0.08, side = 0.04, top = 0.12,
			inset = 0.22, handle = 2.6, freezerHandle = 1.0 },
		HOOD = { bottom = 5.9, h = 0.4, d = 1.75, chimney = 1.0, chimneyD = 0.8 }, -- a box canopy, its chimney to the ceiling
	},
}

-- The table for four (Julie, 2026-12-27: "the table for four is missing 2 chairs"): one table model
-- and one chair model, the chair placed four times, two along each long side, put together in Studio
-- as one model so it's bought and moved as one piece. The table's length runs across its place's
-- front; each chair's offset from the table's middle { along its length, out to its front (+) or
-- back }, and each chair faces the table, its seat tucked under the top. It fits its 6.8 x 5.2 place
-- (HomePlans' DiningTable) with room to walk round.
Interiors.TABLE_FOR_FOUR = {
	model = "SampleTableForFour", -- Modern Comfort's sample, not for sale yet
	table = { w = 4.6, h = 2.75, d = 2.9 },
	chair = { w = 1.65, h = 3.05, d = 1.8 },
	chairs = { { -1.1, 1.65 }, { 1.1, 1.65 }, { -1.1, -1.65 }, { 1.1, -1.65 } },
	place = { w = 6.8, d = 5.2 },
}

-- Julie's walk-through of condo A2 (Executive Development, 2026-12-27; temporary, with Residential's
-- HomeTestInside and HomeTestService, removed before launch): what stands in each place, by look.
-- Keys are "<room>.<place>" from HomePlans (spots and decor), values a model's name: looked for in
-- ServerStorage.InteriorProps first, then among the shop's pieces. Keep it plain shows no furniture.
-- The six decorating places are the starting set: Julie may add more after the visit, so nothing here
-- counts them. The four samples are Modern Comfort's in every look until their other looks are made.
local function testLook(look: string, livingPrint: string): { [string]: string }
	return {
		["Living.Sofa"] = look .. "Sofa",
		["Living.TV"] = look .. "TV",
		["Living.DiningTable"] = "SampleTableForFour",
		["Living.Picture1"] = livingPrint,
		["Living.Picture2"] = "WildflowersPrint",
		["Living.Picture3"] = "OliveBranchPrint",
		["Hall.Picture1"] = "MorningCoffeePrint",
		["Bedroom1.Bed"] = look .. "Bed",
		["Bedroom1.SideTable"] = look .. "SideTable",
		["Bedroom1.Wardrobe1"] = "SampleWardrobe",
		["Bedroom1.Wardrobe2"] = "SampleWardrobe",
		["Bedroom1.DressingTable"] = "SampleDressingTable",
		["Bedroom1.Chest"] = "SampleChest",
		["Bedroom1.Picture1"] = "MapleStreetPrint",
		["Bedroom1.Tabletop1"] = "ModernComfortVaseSet",
	}
end
Interiors.TEST_FURNISHING = {
	ModernComfort = testLook("ModernComfort", "ModernComfortAbstractPrint"),
	UrbanLiving = testLook("UrbanLiving", "UrbanLivingSkylinePrint"),
	NaturalRetreat = testLook("NaturalRetreat", "NaturalRetreatBotanicalPrint"),
}

-- The other sets, by kind: a prop and its box, and the parts that go with it.
Interiors.SETS = {
	-- the flats' laundry closet: a stacked washer and dryer (the standard: "4 x 3.2"), the stack at the
	-- closet's left, three shelves beside it
	LaundryStack = { kind = "Laundry", prop = "LaundryStack", w = 2.4, h = 6.2, d = 2.6, align = "left", shelves = 3 },
	-- the bath: built in along the back wall, its tap end on the right; a tiled ledge fills the rest of
	-- the place, a glass screen on the rim at the shower end, the mixer and shower on the end wall
	BathBuiltIn = { kind = "Bath", prop = "BathTub", w = 6.6, h = 2.0, d = 3.0, align = "right", ledge = true, screen = 2.4 },
	-- reused: Sawyer Lumber's display pieces, approved 2026-12-16 (docs/world/ASSET_LIBRARY.md)
	BasinVanity = { kind = "Basin", prop = "SawyerVanity", w = 3.0, h = 3.2, d = 2.0, mirror = { w = 2.6, h = 3.0, bottom = 4.4 } },
	ToiletStandard = { kind = "Toilet", prop = "SawyerToilet", w = 1.6, h = 2.9, d = 2.6 },
}

-- Light fittings: each takes a light point; its light matches the shell's (Residential's homeLight:
-- warm white, brightness 1.2, the point's range, no shadow). No lighting changes.
Interiors.LIGHT = { color = { 255, 233, 204 }, brightness = 1.2, glow = { 255, 238, 214 } }
Interiors.FITTINGS = {
	FlushLight = { kind = "Flush", d = 1.7 }, -- a nickel rim and an opal diffuser, 1.7 across
	Pendant = { kind = "Pendant", prop = "PendantShade", d = 1.6, h = 1.0, bottom = 6.0 }, -- over a table
}

-- Window treatments: the standard package's roller blind, drawn raised so the owner sees out (the
-- standard, section 2). Its cassette over the window and its bottom bar under it. The bar is smooth:
-- Roblox's fabric on a strip that thin read dark and speckled in the retake (2026-12-27).
Interiors.WINDOW_TREATMENTS = {
	RollerBlind = { cassette = 0.42, bar = 0.12, fabric = { material = "SmoothPlastic", color = { 232, 226, 214 } } },
}

-- Tiles in the bathrooms: how high each tiled surface goes (Residential gives where; the height is
-- ours). Behind the basin and toilet to the mirror's foot; round the bath to the door heads.
Interiors.TILE_TOP = { TilesLeft = 4.4, TilesBack = 7.6, TilesRight = 7.6 }

-- Each plan's standard package.
--   kitchen: the units from the run's front end (the end nearest the front wall; for a run along x,
--     its low-x end), the filler after the last;
--   sets: each set place's choice; lights: each light point's (default for the rest);
--   windows: every window's.
Interiors.PACKAGES = {
	AP1 = {
		kitchen = { "Fridge", "Sink", "Plain", "Hob" }, -- the fridge in the corner by the front wall
		sets = { ["Hall.Laundry"] = "LaundryStack", ["Bathroom.Bath"] = "BathBuiltIn",
			["Bathroom.Basin"] = "BasinVanity", ["Bathroom.Toilet"] = "ToiletStandard" },
		lights = { default = "FlushLight", ["Living.CeilingLight4"] = "Pendant" },
		windows = "RollerBlind",
	},
}

return Interiors
