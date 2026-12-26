--!strict
-- Lifestyle (Milestone 7, docs/gameplay/MILESTONE_7_PLAN.md): homes and their furniture spots, the
-- three decorating collections, and the clothing designs proposed for Threads.
--
-- A piece is on sale once its model is made (Phase 7.2: `MADE` below, with its prop in
-- Config/Props): then it's `listed` and `available`, and Config/Items adds it to the catalog, so
-- Shopping, the purchase, the Bank and the level-up card treat it like any item. The rest show in
-- the Home app as "Coming soon". Clothing follows the same way (Phase 7.3: `MADE_CLOTHING`). Until an
-- entry is listed its id may still change (nothing is saved under it); once listed it never does.
--
-- The rules (approved 2026-12-12):
--   * optional and cosmetic: no job, level, app, event or tool needs any of this, and none of it
--     changes pay, XP, skill XP, speed or stars (no `benefits` beyond a line of text, no `jobs`);
--   * owned for good once bought, like the bicycle;
--   * draft prices and levels, configurable here until the economy plan sets them;
--   * clothing is worn over the player's own avatar and "My own avatar" restores it;
--   * no Robux products in Milestone 7 (`currency` stays "Cash").
--
-- Homes: each spot is a place in a home where one piece of furniture stands. Positions are studs
-- in the home's floor part's own space (x across, z front to back; +z is the front wall), so the
-- map isn't edited and the same spot ids work in a private copy of the home later (HomeLayout.carry).
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type Area = { name: string, x: number, z: number, w: number, d: number } -- w along x, d along z

export type Spot = {
	id: string,
	name: string,
	x: number,
	z: number,
	w: number,
	d: number,
	faceX: number, -- the way the piece's front faces, on the floor
	faceZ: number,
	marker: string?, -- the floor marker already in the map (FurnitureSlots), if there is one
	replaces: string?, -- an existing piece this spot's furniture stands in for, on your screen only
}

export type DecorPlace = {
	id: string,
	name: string,
	kind: "Wall" | "Tabletop",
	x: number,
	z: number,
	height: number, -- studs above the floor's top
	faceX: number,
	faceZ: number,
}

export type Home = {
	id: string,
	name: string,
	address: string,
	homeType: ("Studio" | "Apartment" | "Townhouse" | "House")?, -- shown on the home's card
	district: string?, -- a Config/Districts name (default: Maplewood)
	path: { string }, -- from Workspace to the home's model
	floor: string, -- the floor part, which positions are measured from
	bounds: { minX: number, maxX: number, minZ: number, maxZ: number },
	keep: { Area }, -- pieces already there, kept as they are
	clear: { Area }, -- kept free: the spawn pad and the way in from the door
	spots: { Spot },
	decor: { DecorPlace },
}

export type Collection = { id: string, name: string, look: string }

export type WearSlot = "Head" | "Face" | "Shirt" | "Vest" | "Pants" | "Feet" | "Back" | "Wrist"
export type WardrobeGroup =
	"Headwear"
	| "Eyewear"
	| "Tops"
	| "Outerwear"
	| "Bottoms"
	| "Footwear"
	| "Back"
	| "Wrist"
	| "Workwear"
export type WearLook = "Accessory3D" | "Shoes3D" | "Shirt2D" | "Pants2D"

-- One catalog entry, in Config/Items' ItemDef shape plus the lifestyle fields.
export type LifestyleItem = {
	id: string,
	name: string,
	description: string,
	brand: string,
	category: "Furniture" | "Clothing" | "Accessory",
	tier: number,
	slot: string,
	price: number,
	currency: ("Cash" | "Robux")?,
	requires: { level: number? },
	jobs: { string },
	benefits: { summary: string },
	available: boolean,
	listed: boolean, -- in Config/Items' catalog (on sale): furniture once its model is made
	model: string?, -- its prop (Config/Props, ReplicatedStorage.PropMeshes), once made
	-- furniture
	collection: string?,
	spot: string?, -- a Spot id
	decor: ("Wall" | "Tabletop")?, -- or a decoration for any place of this kind
	-- clothing
	wear: WearSlot?, -- the slot it's worn in: one piece per slot
	group: WardrobeGroup?, -- where the Wardrobe lists it
	look: WearLook?, -- how it's worn (3D on top, a shoe on each foot, or flat art for the top or pants)
	art: string?, -- a 2D piece's template image, once made
	design: ("Proposed" | "Approved")?,
	cardGroup: string?, -- one line on the level-up card for all of a group's new pieces (the paintings)
	grant: { level: number }?, -- given, not sold, on reaching this level
	availableNote: string?, -- why it can't be bought (a given piece)
}

local Lifestyle = {}

Lifestyle.COLLECTIONS = {
	{
		id = "ModernComfort",
		name = "Modern Comfort",
		look = "Cream, beige, light wood and soft fabrics.",
	},
	{
		id = "UrbanLiving",
		name = "Urban Living",
		look = "Warm tan or caramel leather, dark wood, charcoal and black metal.",
	},
	{
		id = "NaturalRetreat",
		name = "Natural Retreat",
		look = "Dusty sage, natural wood, woven textures and earthy tones.",
	},
} :: { Collection }

-- Your studio, unit 1A: the west half of the downstairs floor (the party wall is at x = 0). Measured
-- in Studio on 2026-12-12 from Workspace.Map.Apartment.StudioUnit.
Lifestyle.HOMES = {
	Studio1A = {
		id = "Studio1A",
		name = "Your studio",
		address = "Maplewood Apts 1A",
		homeType = "Studio",
		district = "Maplewood",
		path = { "Map", "Apartment", "StudioUnit" },
		floor = "Floor",
		-- the floor inside the baseboard caps (0.35 studs off each wall; the walls' faces are at
		-- x -27 and -0.25, z -17 and 17)
		bounds = { minX = -26.65, maxX = -0.6, minZ = -16.65, maxZ = 16.65 },
		keep = {
			{ name = "Bed", x = -22, z = -10.5, w = 8.7, d = 13.2 },
			{ name = "Desk", x = -13, z = -13.4, w = 7, d = 6.4 },
			{ name = "Dresser", x = -25.5, z = 6, w = 3, d = 8.3 },
			{ name = "Plant", x = -25.3, z = 13.6, w = 3.4, d = 6.9 },
			{ name = "Kitchenette", x = -2, z = -9.7, w = 3.5, d = 14.7 },
		},
		clear = {
			{ name = "Spawn", x = -13, z = -7, w = 6, d = 6 },
			{ name = "Front door", x = -4, z = 15, w = 4.5, d = 6 },
		},
		spots = {
			{
				id = "TV",
				name = "TV",
				x = -1.7,
				z = 6,
				w = 2.1,
				d = 8,
				faceX = -1,
				faceZ = 0,
				marker = "TVSlot",
			},
			{
				id = "Sofa",
				name = "Sofa",
				x = -17,
				z = 6,
				w = 5.2, -- (enlarged 2026-12-12 for sofas at the studio's scale, about 10.4 long)
				d = 10.6,
				faceX = 1,
				faceZ = 0,
				marker = "SofaSlot",
			},
			{ id = "CoffeeTable", name = "Coffee table", x = -10, z = 6, w = 3, d = 5, faceX = 1, faceZ = 0 },
			{
				id = "Armchair",
				name = "Armchair",
				x = -11,
				z = 14, -- (7.2: room for a full-size armchair turned to the room, clear of the wall)
				w = 5.2,
				d = 5.2,
				faceX = 1,
				faceZ = -1,
			},
			-- (7.2: 2.6 square, room for a real table and lamp; measured clear of the sofa and the armchair)
			{
				id = "SideTable",
				name = "Side table",
				x = -17,
				z = 12.6,
				w = 2.6,
				d = 2.6,
				faceX = 1,
				faceZ = 0,
			},
			{
				id = "FloorLamp",
				name = "Floor lamp",
				x = -17,
				z = -0.5,
				w = 2.4, -- (7.2: room for the shade; measured clear)
				d = 2.4,
				faceX = 1,
				faceZ = 0,
			},
			{
				id = "Bookshelf",
				name = "Bookshelf",
				x = -25.8,
				z = -1,
				w = 1.6,
				d = 4.4,
				faceX = 1,
				faceZ = 0,
			},
			{
				id = "DiningTable",
				name = "Dining table",
				x = -6.5,
				z = -5,
				w = 5, -- (7.2: a table for two with its chairs; measured clear of the walls and kitchen)
				d = 5,
				faceX = 1,
				faceZ = 0,
			},
			{
				id = "Bed",
				name = "Bed",
				x = -22,
				z = -10.3,
				w = 8.7,
				d = 12.7,
				faceX = 0,
				faceZ = 1,
				replaces = "Bed",
			},
			{
				id = "Rug",
				name = "Rug",
				x = -9.4,
				z = 6,
				w = 11,
				d = 12,
				faceX = 1,
				faceZ = 0,
				replaces = "Rug",
			},
		},
		decor = {
			{
				id = "FrontWall",
				name = "Front wall",
				kind = "Wall",
				x = -9,
				z = 17,
				height = 6.5,
				faceX = 0,
				faceZ = -1,
			},
			{
				id = "BedWall",
				name = "Over the bed",
				kind = "Wall",
				x = -22,
				z = -17,
				height = 7.5,
				faceX = 0,
				faceZ = 1,
			},
			{
				id = "Desk",
				name = "Desk",
				kind = "Tabletop",
				x = -15.5,
				z = -14.9,
				height = 3.6,
				faceX = 0,
				faceZ = 1,
			},
		},
	},
} :: { [string]: Home }

Lifestyle.FIRST_HOME = "Studio1A"

-- Pieces whose model is made (a Config/Props entry of the same name): on sale now. The sofas came
-- first, one per collection, for visual approval (2026-12-12); the other 33 pieces followed, so the
-- whole catalog of 36 is on sale.
Lifestyle.MADE = {
	ModernComfortTV = true,
	ModernComfortSofa = true,
	ModernComfortCoffeeTable = true,
	ModernComfortArmchair = true,
	ModernComfortSideTable = true,
	ModernComfortFloorLamp = true,
	ModernComfortBookshelf = true,
	ModernComfortDiningTable = true,
	ModernComfortBed = true,
	ModernComfortRug = true,
	UrbanLivingTV = true,
	UrbanLivingSofa = true,
	UrbanLivingCoffeeTable = true,
	UrbanLivingArmchair = true,
	UrbanLivingSideTable = true,
	UrbanLivingFloorLamp = true,
	UrbanLivingBookshelf = true,
	UrbanLivingDiningTable = true,
	UrbanLivingBed = true,
	UrbanLivingRug = true,
	NaturalRetreatTV = true,
	NaturalRetreatSofa = true,
	NaturalRetreatCoffeeTable = true,
	NaturalRetreatArmchair = true,
	NaturalRetreatSideTable = true,
	NaturalRetreatFloorLamp = true,
	NaturalRetreatBookshelf = true,
	NaturalRetreatDiningTable = true,
	NaturalRetreatBed = true,
	NaturalRetreatRug = true,
	ModernComfortAbstractPrint = true,
	ModernComfortVaseSet = true,
	UrbanLivingSkylinePrint = true,
	UrbanLivingTableClock = true,
	NaturalRetreatBotanicalPrint = true,
	NaturalRetreatPottedFern = true,
} :: { [string]: boolean }

-- (Julie, 2026-12-25: "yes put all 11 in and retire the old skyline. make them available for level 11")
-- Julie's framed paintings, in no collection. City Skyline at Dusk is the eleventh: it keeps the old
-- print's id (UrbanLivingSkylinePrint, in DECOR below), so whoever owns that one has the new painting.
Lifestyle.WALL_ART_LEVEL = 11
local WALL_ART_PRICE = 40
Lifestyle.WALL_ART = {
	{ id = "LakeSunrisePrint", name = "Lake at Sunrise" },
	{ id = "MapleStreetPrint", name = "Maple Street in Autumn" },
	{ id = "CreamBicyclePrint", name = "Cream Bicycle" },
	{ id = "WildflowersPrint", name = "Wildflowers in a Jar" },
	{ id = "RowboatPrint", name = "Rowboat at the Dock" },
	{ id = "OliveBranchPrint", name = "Olive Branch" },
	{ id = "NavyGoldPrint", name = "Navy and Gold Shapes" },
	{ id = "MistyMountainsPrint", name = "Misty Mountains" },
	{ id = "MorningCoffeePrint", name = "Morning Coffee" },
	{ id = "LemonsPrint", name = "Lemons in a Bowl" },
}
-- The three frames and the pictures are uploaded, with their ids in Config/Props (2026-12-26). Off, none
-- of the ten is in the shop (a test checks the two agree).
Lifestyle.WALL_ART_UPLOADED = true
if Lifestyle.WALL_ART_UPLOADED then
	for _, painting in Lifestyle.WALL_ART do
		Lifestyle.MADE[painting.id] = true
	end
end

-- What a spot shows with nothing of yours in it: the studio's own piece, or nothing.
function Lifestyle.starterName(spot: Spot): string
	return if spot.replaces then `Original {string.lower(spot.replaces)}` else "Empty"
end

-- Draft prices by spot and decoration kind (the same in every collection, so mixing is free).
local SPOT_PRICE = {
	TV = { level = 7, price = 300, piece = "TV and Stand" },
	Sofa = { level = 5, price = 200, piece = "Sofa" },
	CoffeeTable = { level = 3, price = 80, piece = "Coffee Table" },
	Armchair = { level = 4, price = 120, piece = "Armchair" },
	SideTable = { level = 4, price = 70, piece = "Side Table and Lamp" },
	FloorLamp = { level = 3, price = 60, piece = "Floor Lamp" },
	Bookshelf = { level = 6, price = 150, piece = "Bookshelf" },
	DiningTable = { level = 8, price = 180, piece = "Dining Table for Two" },
	Bed = { level = 9, price = 250, piece = "Bed" },
	Rug = { level = 10, price = 120, piece = "Area Rug" },
}
local SPOT_ORDER = {
	"FloorLamp",
	"CoffeeTable",
	"SideTable",
	"Armchair",
	"Sofa",
	"Bookshelf",
	"TV",
	"DiningTable",
	"Bed",
	"Rug",
}

-- Each collection's own decorations: one for a wall, one for a tabletop.
type Decoration = {
	id: string,
	name: string,
	description: string?,
	kind: "Wall" | "Tabletop",
	level: number,
	price: number,
	cardGroup: string?,
}
local DECOR: { [string]: { Decoration } } = {
	ModernComfort = {
		{ id = "AbstractPrint", name = "Soft Abstract Print", kind = "Wall", level = 2, price = 40 },
		{ id = "VaseSet", name = "Ceramic Vase Set", kind = "Tabletop", level = 2, price = 25 },
	},
	UrbanLiving = {
		{
			id = "SkylinePrint", -- (one of Julie's 11 paintings, with WALL_ART above)
			name = "City Skyline at Dusk",
			description = "City Skyline at Dusk, a framed painting for any wall.",
			kind = "Wall",
			level = Lifestyle.WALL_ART_LEVEL,
			price = WALL_ART_PRICE,
			cardGroup = "WallArt",
		},
		{ id = "TableClock", name = "Industrial Table Clock", kind = "Tabletop", level = 2, price = 25 },
	},
	NaturalRetreat = {
		{ id = "BotanicalPrint", name = "Botanical Print", kind = "Wall", level = 2, price = 40 },
		{ id = "PottedFern", name = "Potted Fern", kind = "Tabletop", level = 2, price = 25 },
	},
}

local ITEMS: { LifestyleItem } = {}

for _, c in Lifestyle.COLLECTIONS do
	for _, spotId in SPOT_ORDER do
		local p = SPOT_PRICE[spotId]
		local id = `{c.id}{spotId}`
		table.insert(ITEMS, {
			id = id,
			name = p.piece, -- shown after the collection: "Urban Living Sofa"
			description = `{p.piece} from the {c.name} collection. {c.look}`,
			brand = c.name,
			category = "Furniture",
			tier = 1,
			slot = `Home.{spotId}`,
			price = p.price,
			currency = "Cash",
			requires = { level = p.level },
			jobs = {},
			benefits = { summary = "For your home. Mix it with any collection." },
			available = Lifestyle.MADE[id] == true,
			listed = Lifestyle.MADE[id] == true,
			model = if Lifestyle.MADE[id] then id else nil,
			collection = c.id,
			spot = spotId,
		})
	end
	for _, dec in DECOR[c.id] do
		local id = `{c.id}{dec.id}`
		-- one of the 11 paintings goes by its own name, like the other ten: not "Urban Living City Skyline"
		local painting = dec.cardGroup == "WallArt"
		table.insert(ITEMS, {
			id = id,
			name = dec.name,
			description = dec.description
				or `A {if dec.kind == "Wall" then "print for a wall" else "piece for a tabletop"} from the {c.name} collection.`,
			brand = if painting then "Wall Art" else c.name,
			category = "Furniture",
			tier = 1,
			slot = `Decor.{dec.id}`,
			price = dec.price,
			currency = "Cash",
			requires = { level = dec.level },
			jobs = {},
			benefits = { summary = "A decoration: put it on any free wall or tabletop place." },
			available = Lifestyle.MADE[id] == true,
			listed = Lifestyle.MADE[id] == true,
			model = if Lifestyle.MADE[id] then id else nil,
			collection = if painting then nil else c.id,
			decor = dec.kind,
			cardGroup = dec.cardGroup,
		})
	end
end

for _, painting in Lifestyle.WALL_ART do
	local made = Lifestyle.MADE[painting.id] == true
	table.insert(ITEMS, {
		id = painting.id,
		name = painting.name,
		description = `{painting.name}, a framed painting for any wall.`,
		brand = "Wall Art",
		category = "Furniture",
		tier = 1,
		slot = `Decor.{painting.id}`,
		price = WALL_ART_PRICE,
		currency = "Cash",
		requires = { level = Lifestyle.WALL_ART_LEVEL },
		jobs = {},
		benefits = { summary = "A decoration: put it on any free wall." },
		available = made,
		listed = made,
		model = if made then painting.id else nil,
		decor = "Wall",
		cardGroup = "WallArt",
	})
end

-- Threads (Milestone 7.3, docs/gameplay/CLOTHING_DESIGNS.md): the approved catalog (2026-12-12),
-- 15 pieces to buy and the level 10 cap. Prices and levels stay configurable here.
--
-- How a piece is worn (`look`):
--   Accessory3D  a 3D piece on top of the avatar (cap, glasses, vest, backpack, watch);
--   Shoes3D      one 3D shoe, worn on each foot;
--   Shirt2D      flat art (a classic shirt) that stands in for the avatar's own top while worn;
--   Pants2D      the same for the avatar's own pants.
-- `wear` is the slot, one piece in each: a new piece replaces the one there (a cap and a beanie are
-- both Head; a T-shirt and a jacket are both Shirt). `group` is where the Wardrobe lists it.
-- Running shoes are cosmetic only (no speed, Fitness or reward), so later athletic collections can
-- add more Feet pieces without changing any rule.
Lifestyle.WEAR_SLOTS = { "Head", "Face", "Shirt", "Vest", "Pants", "Feet", "Back", "Wrist" }

Lifestyle.WARDROBE_GROUPS = {
	{ id = "Headwear", name = "Headwear", icon = "🧢" },
	{ id = "Eyewear", name = "Eyewear", icon = "🕶️" },
	{ id = "Tops", name = "Tops", icon = "👕" },
	{ id = "Outerwear", name = "Outerwear", icon = "🧥" },
	{ id = "Bottoms", name = "Bottoms", icon = "👖" },
	{ id = "Footwear", name = "Footwear", icon = "👟" },
	{ id = "Back", name = "Back", icon = "🎒" },
	{ id = "Wrist", name = "Wrist", icon = "⌚" },
	{ id = "Workwear", name = "Workwear", icon = "🦺" },
} :: { { id: WardrobeGroup, name: string, icon: string } }

-- What each slot is called on screen ("Replaces your Knit Beanie (Head)").
Lifestyle.SLOT_NAMES = {
	Head = "Head",
	Face = "Eyes",
	Shirt = "Top",
	Vest = "Over the top",
	Pants = "Legs",
	Feet = "Feet",
	Back = "Back",
	Wrist = "Wrist",
} :: { [string]: string }

-- Pieces whose model or art is made: on sale now. Three samples came first (a cap, a top and
-- footwear, approved 2026-12-12); the other 12 and the level 10 cap followed, so all are made.
Lifestyle.MADE_CLOTHING = {
	ThreadsBaseballCap = true,
	ThreadsSunglasses = true,
	ThreadsClassicTShirt = true,
	ThreadsEverydayRunners = true,
	ThreadsHiVisVest = true,
	ThreadsCanvasBackpack = true,
	ThreadsWorkShirt = true,
	ThreadsBeanie = true,
	ThreadsHoodie = true,
	ThreadsPerformanceRunners = true,
	ThreadsDenimJacket = true,
	ThreadsDenimJeans = true,
	ThreadsWristwatch = true,
	ThreadsLeatherJacket = true,
	ThreadsEliteRunners = true,
	MaplewoodProfessionalCap = true,
} :: { [string]: boolean }

-- Whether given pieces (the level 10 cap) are handed out. On since Phase 7.5, which added the level
-- 10 milestone and its presentation (Config/Milestones).
Lifestyle.GRANTS_ON = true -- (Phase 7.5: the level 10 milestone is in)

-- Flat art (a classic shirt or pants template, 585 x 559) for the 2D pieces that are made.
Lifestyle.ART = {
	ThreadsClassicTShirt = "rbxassetid://113536955200846",
	ThreadsWorkShirt = "rbxassetid://138686468849311",
	ThreadsHoodie = "rbxassetid://85967996497867",
	ThreadsDenimJacket = "rbxassetid://99946595352237",
	ThreadsDenimJeans = "rbxassetid://127607692767776",
	ThreadsLeatherJacket = "rbxassetid://120805145758853",
} :: { [string]: string }

local CLOTHING: { { [string]: any } } = {
	-- stylua: ignore start
	{ id = "BaseballCap", name = "Baseball Cap", group = "Headwear", wear = "Head", look = "Accessory3D", level = 2, price = 25,
		design = "Navy six-panel cotton cap with a curved brim and a small embroidered maple leaf." },
	{ id = "Sunglasses", name = "Sunglasses", group = "Eyewear", wear = "Face", look = "Accessory3D", level = 2, price = 30,
		design = "Classic tortoiseshell frames with smoked lenses." },
	{ id = "ClassicTShirt", name = "Classic T-Shirt", group = "Tops", wear = "Shirt", look = "Shirt2D", level = 2, price = 35,
		design = "A cream crew-neck cotton tee." },
	{ id = "EverydayRunners", name = "Everyday Runners", group = "Footwear", wear = "Feet", look = "Shoes3D", level = 2, price = 45,
		design = "White runners with navy accents." },
	{ id = "HiVisVest", name = "Hi-Vis Work Vest", group = "Workwear", wear = "Vest", look = "Accessory3D", level = 3, price = 40,
		design = "Fluorescent yellow vest with silver reflective bands, worn over your top." },
	{ id = "CanvasBackpack", name = "Canvas Backpack", group = "Back", wear = "Back", look = "Accessory3D", level = 4, price = 50,
		design = "Waxed olive canvas with leather straps and brass buckles." },
	{ id = "WorkShirt", name = "Hartwell Work Shirt", group = "Workwear", wear = "Shirt", look = "Shirt2D", level = 4, price = 60,
		design = "A burgundy work shirt with two chest pockets and a stitched Hartwell patch." },
	{ id = "Beanie", name = "Knit Beanie", group = "Headwear", wear = "Head", look = "Accessory3D", level = 5, price = 35,
		design = "A rib-knit charcoal beanie with a turned-up cuff." },
	{ id = "Hoodie", name = "Casual Hoodie", group = "Tops", wear = "Shirt", look = "Shirt2D", level = 5, price = 75,
		design = "A dusty sage fleece hoodie." },
	{ id = "PerformanceRunners", name = "Performance Runners", group = "Footwear", wear = "Feet", look = "Shoes3D", level = 5, price = 85,
		design = "Charcoal running shoes with orange accents." },
	{ id = "DenimJacket", name = "Denim Jacket", group = "Outerwear", wear = "Shirt", look = "Shirt2D", level = 6, price = 90,
		design = "A mid-blue trucker jacket with copper buttons and two flap pockets, over a white tee." },
	{ id = "DenimJeans", name = "Classic Denim Jeans", group = "Bottoms", wear = "Pants", look = "Pants2D", level = 6, price = 85,
		design = "Medium-blue straight-leg jeans." },
	{ id = "Wristwatch", name = "Wristwatch", group = "Wrist", wear = "Wrist", look = "Accessory3D", level = 8, price = 120,
		design = "A steel field watch with a cream dial and a brown leather strap." },
	{ id = "LeatherJacket", name = "Leather Jacket", group = "Outerwear", wear = "Shirt", look = "Shirt2D", level = 10, price = 200,
		design = "A dark brown leather jacket with a zip front and a snap collar." },
	{ id = "EliteRunners", name = "Maplewood Elite Runners", group = "Footwear", wear = "Feet", look = "Shoes3D", level = 10, price = 150,
		design = "Forest green and white runners with subtle gold details." },
	-- stylua: ignore end
}

-- Which Shopping tab a group is sold under.
local ACCESSORY_GROUPS = { Headwear = true, Eyewear = true, Back = true, Wrist = true }

local function clothing(
	c: { [string]: any },
	id: string,
	brand: string,
	grant: { level: number }?
): LifestyleItem
	local made = Lifestyle.MADE_CLOTHING[id] == true
	local flat = c.look == "Shirt2D" or c.look == "Pants2D"
	return {
		id = id,
		name = c.name,
		description = `{c.design} Worn over your own look; "My own avatar" takes it off.`,
		brand = brand,
		category = if ACCESSORY_GROUPS[c.group] then "Accessory" else "Clothing",
		tier = 1,
		slot = `Wear.{c.wear}`,
		price = c.price,
		currency = "Cash",
		requires = { level = c.level },
		jobs = {},
		benefits = { summary = "Clothing: for your look only." },
		available = made and grant == nil, -- a given piece is never sold
		listed = made,
		model = if made and not flat then id else nil,
		art = if made and flat then Lifestyle.ART[id] else nil,
		wear = c.wear,
		group = c.group,
		look = c.look,
		design = "Approved",
		grant = grant,
		availableNote = if grant then `Given free at level {grant.level}, never sold` else nil,
	}
end

for _, c in CLOTHING do
	table.insert(ITEMS, clothing(c, `Threads{c.id}`, "Threads", nil))
end

-- Level 10's keepsake: given once on reaching level 10 (and to players already there), never sold
-- or listed in Shopping, kept for good. The rest of the level 10 milestone is Phase 7.5.
table.insert(
	ITEMS,
	clothing({
		name = "Maplewood Professional Cap",
		group = "Headwear",
		wear = "Head",
		look = "Accessory3D",
		level = 10,
		price = 0,
		design = "A forest-green cap with a gold maple leaf and Maplewood Professional stitched on the side.",
	}, "MaplewoodProfessionalCap", "Maplewood", { level = 10 })
)

Lifestyle.ITEMS = ITEMS

local byId: { [string]: LifestyleItem } = {}
for _, item in ITEMS do
	byId[item.id] = item
end

function Lifestyle.get(id: unknown): LifestyleItem?
	if type(id) ~= "string" then
		return nil
	end
	return byId[id]
end

function Lifestyle.home(id: unknown): Home?
	if type(id) ~= "string" then
		return nil
	end
	return Lifestyle.HOMES[id]
end

-- Everything sold (not given), cheapest first within a level.
function Lifestyle.forSale(): { LifestyleItem }
	local list = {}
	for _, item in ITEMS do
		if not item.grant then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		local la, lb = a.requires.level or 1, b.requires.level or 1
		if la ~= lb then
			return la < lb
		elseif a.price ~= b.price then
			return a.price < b.price
		end
		return a.id < b.id
	end)
	return list
end

return Lifestyle
