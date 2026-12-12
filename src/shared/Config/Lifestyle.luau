--!strict
-- Lifestyle (Milestone 7, docs/gameplay/MILESTONE_7_PLAN.md): homes and their furniture spots, the
-- three decorating collections, and the clothing designs proposed for Threads.
--
-- A piece is on sale once its model is made (Phase 7.2: `MADE` below, with its prop in
-- Config/Props): then it's `listed` and `available`, and Config/Items adds it to the catalog, so
-- Shopping, the purchase, the Bank and the level-up card treat it like any item. The rest show in
-- the Home app as "Coming soon". Clothing waits for Phase 7.3 (and the designs' approval). Until an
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
	path: { string }, -- from Workspace to the home's model
	floor: string, -- the floor part, which positions are measured from
	bounds: { minX: number, maxX: number, minZ: number, maxZ: number },
	keep: { Area }, -- pieces already there, kept as they are
	clear: { Area }, -- kept free: the spawn pad and the way in from the door
	spots: { Spot },
	decor: { DecorPlace },
}

export type Collection = { id: string, name: string, look: string }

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
	wear: ("Head" | "Face" | "Torso" | "Back" | "Wrist" | "Shirt")?, -- Torso: a 3D layer over the shirt
	look: ("Accessory3D" | "Classic2D")?, -- a 3D piece worn on top, or 2D art replacing only that piece
	design: ("Proposed" | "Approved")?, -- clothing designs wait for the user's approval (7.3)
	grant: { level: number }?, -- given, not sold, on reaching this level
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
local DECOR = {
	ModernComfort = {
		{ id = "AbstractPrint", name = "Soft Abstract Print", kind = "Wall", level = 2, price = 40 },
		{ id = "VaseSet", name = "Ceramic Vase Set", kind = "Tabletop", level = 2, price = 25 },
	},
	UrbanLiving = {
		{ id = "SkylinePrint", name = "City Skyline Print", kind = "Wall", level = 2, price = 40 },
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
		table.insert(ITEMS, {
			id = id,
			name = dec.name,
			description = `A {if dec.kind == "Wall" then "print for a wall" else "piece for a tabletop"} from the {c.name} collection.`,
			brand = c.name,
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
			collection = c.id,
			decor = dec.kind,
		})
	end
end

-- Threads' first collection: proposed designs, for the user's approval before any is made
-- (docs/gameplay/CLOTHING_DESIGNS.md). Accessory3D pieces are worn on top of the avatar and replace
-- nothing; Classic2D pieces replace only the shirt while worn.
local CLOTHING = {
	{ id = "BaseballCap", name = "Baseball Cap", wear = "Head", look = "Accessory3D", level = 2, price = 25 },
	{ id = "Sunglasses", name = "Sunglasses", wear = "Face", look = "Accessory3D", level = 2, price = 30 },
	{
		id = "HiVisVest",
		name = "Hi-Vis Work Vest",
		wear = "Torso",
		look = "Accessory3D",
		level = 3,
		price = 40,
	},
	{
		id = "CanvasBackpack",
		name = "Canvas Backpack",
		wear = "Back",
		look = "Accessory3D",
		level = 4,
		price = 50,
	},
	{
		id = "WorkShirt",
		name = "Hartwell Work Shirt",
		wear = "Shirt",
		look = "Classic2D",
		level = 4,
		price = 60,
	},
	{ id = "Beanie", name = "Knit Beanie", wear = "Head", look = "Accessory3D", level = 5, price = 35 },
	{ id = "DenimJacket", name = "Denim Jacket", wear = "Shirt", look = "Classic2D", level = 6, price = 90 },
	{ id = "Wristwatch", name = "Wristwatch", wear = "Wrist", look = "Accessory3D", level = 8, price = 120 },
	{
		id = "LeatherJacket",
		name = "Leather Jacket",
		wear = "Shirt",
		look = "Classic2D",
		level = 10,
		price = 200,
	},
}

for _, c in CLOTHING do
	table.insert(ITEMS, {
		id = `Threads{c.id}`,
		name = c.name,
		description = `From Threads on Main St. Worn over your own look; "My own avatar" takes it off.`,
		brand = "Threads",
		category = if c.look == "Accessory3D" then "Accessory" else "Clothing",
		tier = 1,
		slot = `Wear.{c.wear}`,
		price = c.price,
		currency = "Cash",
		requires = { level = c.level },
		jobs = {},
		benefits = { summary = "Clothing: for your look only." },
		available = false,
		listed = false,
		wear = c.wear :: any,
		look = c.look :: any,
		design = "Proposed",
	})
end

-- Level 10's commemorative piece (Phase 7.5): given, never sold.
table.insert(ITEMS, {
	id = "MaplewoodProfessionalCap",
	name = "Maplewood Professional Cap",
	description = "Given on reaching level 10: the end of Maplewood's first career chapter.",
	brand = "Maplewood",
	category = "Accessory",
	tier = 1,
	slot = "Wear.Head",
	price = 0,
	currency = "Cash",
	requires = { level = 10 },
	jobs = {},
	benefits = { summary = "A keepsake for reaching level 10." },
	available = false,
	listed = false,
	wear = "Head",
	look = "Accessory3D",
	design = "Proposed",
	grant = { level = 10 },
})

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
