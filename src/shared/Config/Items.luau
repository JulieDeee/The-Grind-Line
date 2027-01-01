--!strict
-- The item catalog: everything a player can own. Milestone 5 (docs/gameplay/MILESTONE_5_PLAN.md).
-- Only Maplewood's equipment is listed for now, but the same fields serve clothing, accessories,
-- furniture, vehicles and business assets later: add a category and its entries.
--
-- Every job tool has a free Standard entry (price 0, owned by everyone), so no job ever needs a
-- purchase. A slot is one kind of tool (Mower, Leash, ...): a player uses one item per slot.
-- Buying is checked on the server (InventoryService); the client only ever sends an item id.
-- No Roblox APIs (it requires only Config/Levels, Config/Lifestyle and Util/Format), so it can be
-- unit-tested with Lune.

-- (in Roblox by instance; in Lune, which has no `script`, by path)
local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")
local Lifestyle = if script then require(script.Parent.Lifestyle) else (require :: any)("./Lifestyle")
local Format = if script
	then require(script.Parent.Parent.Util.Format)
	else (require :: any)("../Util/Format")

export type Category =
	"Equipment"
	| "Vehicle"
	| "VehicleAccessory"
	| "Clothing"
	| "Accessory"
	| "Furniture"
	| "BusinessAsset"

-- What must be true to buy an item. Only `level` is checked against real data today; the others
-- are for later tiers (Commercial and up) and count as unmet until their systems exist.
export type Requirements = {
	level: number?,
	skill: { id: string, xp: number }?, -- professional skill experience (Config/Skills)
	certification: string?, -- a certification id (Community Center, later)
	businessLevel: number?, -- a business's level (later)
}

-- A job step's values with the item, by the step's `kind` (Config/Jobs): replaces the step's own
-- value. Applied from Milestone 5.3; here they're data, checked by the tests.
export type StepTune = { reach: number?, ahead: number?, pace: number? }

export type Benefits = {
	summary: string, -- one line for the Shopping card
	steps: { [string]: StepTune }?, -- by step kind
	walkSpeedByDogs: { number }?, -- dog walks: walking speed for 1, 2, 3, 4 dogs
	sniffScale: number?, -- dog walks: how often dogs stop to sniff (0.5 = half as often)
	travelSpeed: number?, -- vehicles: studs a second
}

export type ItemDef = {
	id: string, -- unique, never reused or renamed once shipped (it's the key in saves)
	name: string,
	description: string,
	brand: string,
	category: Category,
	tier: number, -- Items.TIERS
	slot: string, -- the kind of tool or vehicle; one in use per slot
	price: number, -- whole dollars; 0 = free, owned by everyone
	-- What the price is in: in-game cash (the default) or Robux. Robux items are bought through
	-- Roblox (MarketplaceService), never with cash; none are listed yet (see Items.priceText).
	currency: ("Cash" | "Robux")?,
	requires: Requirements,
	jobs: { string }, -- Config/Jobs ids it helps (empty for travel)
	benefits: Benefits,
	image: string?, -- a picture for the Shopping card (rbxassetid), when there is one
	model: string?, -- the prop it is drawn from and used as (Config/Props name; Hartwell looks: Config/Hartwell)
	preview: { string }?, -- the props its picture shows, when it is a kit of several tools
	available: boolean, -- on sale now (free Standard items: always "owned")
	-- Another item that must be owned before this one can be bought (Milestone 7A: the rear rack
	-- and panniers need the basket).
	needs: string?,
	-- (2026-12-25) Items that do instead of `needs`: the basket goes on either bicycle.
	orNeeds: { string }?,
	availableNote: string?, -- why not yet, shown instead of Buy
	-- Sold by itself before its tier's range is (the tier stays inactive): the first Commercial tool.
	soldAlone: boolean?,
	-- (2026-12-24) Not in Shopping at all yet, not even as "Coming soon" (until its picture is approved).
	unlisted: boolean?,
}

export type Tier = {
	id: number,
	name: string,
	active: boolean, -- built in Maplewood
	colors: { primary: { number }, secondary: { number } }, -- RGB 0-255
	metallic: boolean?, -- the primary color is metal (Elite gold)
}

local Items = {}

Items.BRAND = "Hartwell"

local BLACK = { 24, 24, 24 }

-- Hartwell tiers (approved 2026-12-11). Each pairs a color with black. Gold is only for Elite.
Items.TIERS = {
	{
		id = 1,
		name = "Standard",
		active = true,
		colors = { primary = { 128, 132, 138 }, secondary = BLACK },
	},
	{
		id = 2,
		name = "Professional",
		active = true,
		colors = { primary = { 240, 120, 24 }, secondary = BLACK },
	},
	{
		id = 3,
		name = "Commercial",
		active = false,
		colors = { primary = { 40, 80, 200 }, secondary = BLACK },
	},
	{
		id = 4,
		name = "Industrial",
		active = false,
		colors = { primary = { 46, 110, 58 }, secondary = BLACK },
	},
	{
		id = 5,
		name = "Elite",
		active = false,
		colors = { primary = { 212, 175, 55 }, secondary = { 20, 20, 20 } },
		metallic = true,
	},
} :: { Tier }

-- What a purchase is called in the Bank app: "Equipment Purchase: Hartwell Pro Gardening Kit".
Items.PURCHASE_LABEL = {
	Equipment = "Equipment Purchase",
	Vehicle = "Vehicle Purchase",
	VehicleAccessory = "Vehicle Accessory Purchase",
	Clothing = "Clothing Purchase",
	Accessory = "Accessory Purchase",
	Furniture = "Furniture Purchase",
	BusinessAsset = "Business Purchase",
} :: { [Category]: string }

-- The Shopping app's tabs, in order (approved 2026-12-11). Only Equipment and Vehicles have items;
-- the others show "Coming soon" until their items are approved.
Items.SHOP_CATEGORIES = {
	{ id = "Equipment", name = "Equipment" },
	{ id = "Vehicle", name = "Vehicles" },
	{ id = "Clothing", name = "Clothing" },
	{ id = "Accessory", name = "Accessories" },
	{ id = "Furniture", name = "Home & Furnishings" }, -- (P12.2) "Home" is the app
} :: { { id: Category, name: string } }

local GARDEN_JOBS = {
	"Gardening",
	"GroundsGardening",
	"CenterGardening",
	-- (Level 12) the two homes' beds
	"WillowYardOne",
	"WillowYardTwo",
	-- (Level 13)
	"WillowYardDriveOne",
	"WillowYardDriveTwo",
	-- (Level 14)
	"WillowYardFenceOne",
	"WillowYardFenceTwo",
	"CommunityCenterGrounds", -- (Level 15)
	"LindenBeds",
	"TownhomeGardens",
	-- (Levels 13 and 14) the six gardens
	"HerbGardenCare",
	"CommonsFlowerBeds",
	"DealershipGardens",
	"WelcomeSignGarden",
	"CommerceWayBeds",
	"CreekTrailLeaves",
}
local DOG_JOBS = {
	"DogWalking",
	"GroupDogWalk",
	"FourDogWalk",
	"LakeDogWalk",
	"NeighborhoodDogWalk",
	"BigNeighborhoodWalk",
}
-- (Level 11) Westbridge's jobs that work like Maplewood's (Config/Jobs `like`) use the same tools.
local MOW_JOBS = {
	"LawnMowing",
	"GroundsMowing",
	"TownHallLawn",
	"TravelCenterLawn",
	-- (Level 12) the two homes' front lawns
	"WillowYardOne",
	"WillowYardTwo",
	-- (Level 13)
	"WillowYardDriveOne",
	"WillowYardDriveTwo",
	"StarLaundryGrounds",
	"LakesideGrounds",
	"EventLawnSouthwest",
	"EventLawnSoutheast",
	"SouthGreen",
	-- (Level 14)
	"WillowYardFenceOne",
	"WillowYardFenceTwo",
	"StarLaundryYards",
	"LakesideYards",
	"EventLawnWest",
	"EventLawnEast",
	"SouthGreenLake",
	-- (Level 15)
	"BandstandLawns",
	"CommunityCenterGrounds",
	"TrailGrounds", -- (Level 16)
	"TheGreen",
	"CenterFieldNorth",
	"CenterFieldMiddle",
	"CenterFieldSouth",
	"TownHallCare",
	"WillowYardsOneToThree",
	"WillowYardsFourToSix",
	"WillowYardsSevenToNine",
	"OakLaneYards",
	"BirchCourtYards",
	"LindenCourtyard",
	"TownhomeLawn",
}
local CAR_JOBS = {
	"CarWash",
	"ExteriorDetail",
	-- (2026-12-20) the Motor Row details
	"LotDetail",
	"ShowroomDetail",
	"ServiceDetail",
	"CollectionDetail",
	"FleetDetail",
	"ContractDetail",
	"FleetWashRoute", -- (Level 14)
	"FleetWashRouteSix", -- (Level 15)
	-- (Levels 17 to 19)
	"AutoSpaContractFive",
	"AutoSpaContractSix",
	"AutoSpaContractSeven",
	"EmployeesCars",
	"WorkTruckDetail",
	"TowTruckWash",
	"TruckStopWash",
	"TruckStopWashWhole",
}
local WINDOW_JOBS = {
	"WindowCleaning",
	"StorefrontWindows",
	"ProduceWindows",
	"JunctionOfficeWindows",
	-- (checkpoint 3)
	"TravelCenterWindows",
	"SpaWindows",
	-- (combined jobs) Town Hall's front windows, the portico wash's second step
	"TownHallPorticoWash",
	-- (Level 12) the inside jobs' windows
	"StarLaundrySweep",
	"BrightwaterSweep",
	"LakesideSweep",
	"CopperSpoonSweep",
	-- (Level 13) the businesses' inside jobs (Sawyer Lumber's has no window in reach)
	"HarvestInside",
	"ProduceInside",
	"JunctionInside",
	"TravelCenterInside",
	"SpaInside",
	"StarLaundryInside",
	"BrightwaterInside",
	"LakesideInside",
	"CopperSpoonInside",
	"TownHallInside",
	"CommercialMotorsInside",
	"CollisionInside",
	"AutoServiceInside",
	"EconomyInside",
	"AcademyInside",
	-- (Level 14)
	"CommercialMotorsCare",
	"CollisionCare",
	"AutoServiceCare",
	"EconomyCare",
	"AcademyCare",
	"TownHallCare", -- (Level 15)
	"CenterLobbyWindows",
	"WillowYardsOneToThree",
	"WillowYardsFourToSix",
	"WillowYardsSevenToNine",
	"OakLaneYards",
	"BirchCourtYards",
	"CenterOpenHouse", -- (Level 18)
	"RowWindows",
}
-- (Wave A) and their own areas' jobs (Config/Jobs D)
local BLOWER_JOBS = {
	"LeafBlowing",
	"FrontageLeaves",
	"HarvestStripLeaves",
	"SawyerForecourtLeaves",
	"JunctionForecourtLeaves",
	"TownHallForecourtLeaves",
	-- (checkpoint 3, combined jobs) the leaves that are a step of a neighbouring job
	"TravelCenterLawn",
	"TravelCenterShopSweep",
	"SpaVacuumBayWash",
	-- (Level 13) the businesses' outside jobs
	"HarvestGrounds",
	"ProduceGrounds",
	"JunctionGrounds",
	"SawyerGrounds",
	"BrightwaterGrounds",
	"CopperSpoonGrounds",
	"TownHallGrounds",
	"PremierInside",
	-- (Level 14)
	"PremierCare",
	"BrightwaterYards",
	-- (Level 15)
	"ClubPlazaCare",
	"TownHallCare",
	"CommunityCenterGrounds",
	"WillowYardsOneToThree",
	"WillowYardsFourToSix",
	"WillowYardsSevenToNine",
	"OakLaneYards",
	"BirchCourtYards",
	"LindenCourtyard",
	"TownhomeLawn",
	"CenterTestRoom", -- (Level 17)
	"TrailGrounds", -- (Level 16)
	"TheGreen",
	"CommerceWayBeds", -- (Level 14)
	"CreekTrailLeaves",
}
local WASHER_JOBS = {
	"TruckStopWash", -- (Level 17) its big rigs are rinsed with it
	"TruckStopWashWhole", -- (Level 18)
	"LindenParking", -- (Level 15)
	"PressureWashing",
	"ForecourtWash",
	"ProduceForecourtWash",
	-- (Wave A, checkpoint 2)
	"HarvestServiceWash",
	"SawyerCarParkWashNorth",
	"SawyerCarParkWashSouth",
	"TownHallPorticoWash",
	-- (the last 14 of Level 11)
	"ProduceApronWashNorth",
	"ProduceApronWashSouth",
	"HarvestApronWashNorth",
	"HarvestApronWashSouth",
	"SawyerApronWash",
	"JunctionApronWash",
	"DieselLaneWashD1",
	"DieselLaneWashD2",
	"SpaPayLaneWash",
	"SpaVacuumBayWash",
	-- (Level 13)
	"HarvestGrounds",
	"ProduceGrounds",
	"JunctionGrounds",
	"SawyerInside", -- its dock apron
	"SawyerGrounds",
	"TravelCenterGrounds",
	"StarLaundryGrounds",
	"BrightwaterGrounds",
	"LakesideGrounds",
	"CopperSpoonGrounds",
	"TownHallGrounds",
	"WillowYardDriveOne",
	"WillowYardDriveTwo",
	-- (Level 14)
	"CommercialMotorsCare",
	"CollisionCare",
	"AutoServiceCare",
	"EconomyCare",
	"PremierCare",
	"AcademyCare",
	"StarLaundryYards",
	"BrightwaterYards",
	"LakesideYards",
	"WillowYardFenceOne",
	"WillowYardFenceTwo",
	"CenterClassroom", -- (Levels 16 and 18)
	"CenterOpenHouse",
	"MarketBikeLanePainting", -- (Levels 16 and 19) washed before they're painted
	"BoulevardBikeLanePainting",
	"RowBackYards", -- (Level 19)
}
local BROOM_JOBS = {
	"FloorSweeping",
	"WarehouseSweep",
	"ProduceRackSweep",
	"HarvestAisleSweep",
	"TownHallSweep",
	-- (Wave A, checkpoint 2)
	"ProduceStagingSweep",
	"HarvestCrossAisleSweep",
	-- (checkpoint 3)
	"TravelCenterShopSweep",
	"SawyerStoreSweep",
	-- (combined jobs) the detailing bays, the Spa windows' last step
	"SpaWindows",
	-- (Level 12) the inside jobs
	"StarLaundrySweep",
	"BrightwaterSweep",
	"LakesideSweep",
	"CopperSpoonSweep",
	"TruckStopCleaning",
	-- (Level 13)
	"HarvestInside",
	"ProduceInside",
	"JunctionInside",
	"SawyerInside",
	"TravelCenterInside",
	"SpaInside",
	"StarLaundryInside",
	"BrightwaterInside",
	"LakesideInside",
	"CopperSpoonInside",
	"TownHallInside",
	"CommercialMotorsInside",
	"CollisionInside",
	"AutoServiceInside",
	"EconomyInside",
	"PremierInside",
	"AcademyInside",
	-- (Level 14)
	"CommercialMotorsCare",
	"CollisionCare",
	"AutoServiceCare",
	"EconomyCare",
	"PremierCare",
	"AcademyCare",
	"BandstandLawns", -- (Level 15)
	"CenterLobbyWindows",
	"CenterClassroom", -- (Levels 16 to 18)
	"CenterTestRoom",
	"CenterOpenHouse",
	"RowFrontWalk", -- (Level 19)
	"CoffeeInside",
	"BakeryInside",
	"PiazzaInside",
	"GrillInside",
}
-- (Level 13) and the painted parking spaces: a roller comes with the brush, a wider one with the Pro
local PAINT_JOBS = {
	"FencePainting",
	"SawyerParkingPainting",
	"AcademyParkingPainting",
	-- (Level 14) the bike lanes, and the two homes' back fences
	"CommerceBikeLanePainting",
	"GatewayBikeLanePainting",
	"MarketBikeLanePainting", -- (Level 16)
	"NorthAvenueBikeLanePainting", -- (Levels 18 and 19)
	"BoulevardBikeLanePainting",
	"WillowYardFenceOne",
	"WillowYardFenceTwo",
}
-- (Wave A, checkpoint 2) and the lots' litter jobs
local TRASH_JOBS = {
	"GroundsCleanup",
	"YardCleanup",
	"ProduceLotCleanup",
	"HarvestLotCleanup",
	"SawyerCarParkCleanup",
	"SawyerStaffLotCleanup",
	-- (the last 14 of Level 11)
	"JunctionRearLaneCleanup",
	"JunctionTruckCourtCleanup",
	"TruckParkingCleanupA",
	"TruckParkingCleanupB",
	-- (Julie, 2026-12-24) the jobs whose first step is the litter
	"ProduceStagingSweep",
	"HarvestCrossAisleSweep",
	"TruckStopCleaning", -- (Level 12) the restrooms' paper
	"LindenParking", -- (Level 15)
	-- (Level 13)
	"HarvestInside",
	"ProduceInside",
	"JunctionInside",
	"SawyerInside",
	"TravelCenterInside",
	"SpaInside",
	"TravelCenterGrounds",
	"StarLaundryInside",
	"BrightwaterInside",
	"LakesideInside",
	"CopperSpoonInside",
	"TownHallInside",
	"CommercialMotorsInside",
	"CollisionInside",
	"AutoServiceInside",
	"EconomyInside",
	"PremierInside",
	"AcademyInside",
	"EventLawnSouthwest",
	"EventLawnSoutheast",
	"SouthGreen",
	-- (Level 14)
	"CommercialMotorsCare",
	"CollisionCare",
	"AutoServiceCare",
	"EconomyCare",
	"PremierCare",
	"AcademyCare",
	"EventLawnWest",
	"EventLawnEast",
	"SouthGreenLake",
	"ClubPlazaCare", -- (Level 13)
	"BandstandLawns",
	"CommunityCenterGrounds",
	"TrailGrounds", -- (Level 16)
	"TheGreen",
	"CenterTestRoom", -- (Level 17)
	"CoffeeTerrace", -- (Level 18)
	"BakeryTerrace",
	"PiazzaTerrace",
	"GrillTerrace",
	"RowFrontWalk", -- (Level 19)
	"RowBackYards",
	"HouseCleaning",
	"HomeCleaning",
	"CreekTrailLeaves", -- (Level 14)
}

-- (Level 15) Shopping lists every job a tool is used on, so these are there once they can ring.
local LEVEL_15_JOBS = {
	"BigNeighborhoodWalk",
	"FleetWashRouteSix",
	"TownHallCare",
	"BandstandLawns",
	"CommunityCenterGrounds",
	"CenterLobbyWindows",
	"WillowYardsOneToThree",
	"WillowYardsFourToSix",
	"WillowYardsSevenToNine",
	"OakLaneYards",
	"BirchCourtYards",
	"LindenCourtyard",
	"LindenBeds",
	"LindenParking",
	"TownhomeLawn",
	"TownhomeGardens",
}
-- (Level 16) And these with its switch.
local LEVEL_16_JOBS = {
	"MarketBikeLanePainting",
	"TrailGrounds",
	"TheGreen",
	"CenterClassroom",
	"CenterFieldNorth",
	"CenterFieldMiddle",
	"CenterFieldSouth",
}
-- And the ones that can't ring yet: Levels 17 to 19's, which have no switch.
local LATER_JOBS = {
	"NorthAvenueBikeLanePainting",
	"BoulevardBikeLanePainting",
	"AutoSpaContractFive",
	"AutoSpaContractSix",
	"AutoSpaContractSeven",
	"EmployeesCars",
	"WorkTruckDetail",
	"TowTruckWash",
	"TruckStopWash",
	"TruckStopWashWhole",
	"CenterTestRoom",
	"CenterOpenHouse",
	"RowWindows",
	"CoffeeTerrace",
	"BakeryTerrace",
	"PiazzaTerrace",
	"GrillTerrace",
	"RowFrontWalk",
	"RowBackYards",
	"CoffeeInside",
	"BakeryInside",
	"PiazzaInside",
	"GrillInside",
}
for _, list in
	{
		DOG_JOBS,
		GARDEN_JOBS,
		MOW_JOBS,
		CAR_JOBS,
		WINDOW_JOBS,
		BLOWER_JOBS,
		WASHER_JOBS,
		BROOM_JOBS,
		PAINT_JOBS,
		TRASH_JOBS,
	}
do
	for i = #list, 1, -1 do
		local fifteen = Levels.LEVEL_14 and Levels.LEVEL_15
		local waits = (table.find(LEVEL_15_JOBS, list[i]) and not fifteen)
			or (table.find(LEVEL_16_JOBS, list[i]) and not (fifteen and Levels.LEVEL_16))
		if waits or table.find(LATER_JOBS, list[i]) then
			table.remove(list, i)
		end
	end
end

local function standard(
	slot: string,
	name: string,
	jobs: { string },
	model: string?,
	preview: { string }?
): ItemDef
	return {
		id = `Standard{slot}`,
		name = name,
		description = "Provided free on every job.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 1,
		slot = slot,
		price = 0,
		requires = {},
		jobs = jobs,
		benefits = { summary = "The standard tool for the job." },
		model = model,
		preview = preview,
		available = true,
	}
end

-- What the basket and the panniers go on: both bicycles, once the second is on sale (Level 13).
local FITS = if Levels.LEVEL_13 then "Fits both bicycles." else "Fits the Cruiser Bicycle."

local LIST: { ItemDef } = {
	-- Standard (free, always owned) ------------------------------------------------------------
	standard(
		"GardenHands",
		"Standard Garden Tools",
		GARDEN_JOBS,
		"TrowelStd",
		{ "TrowelStd", "RakeStd", "WateringCanStd" }
	),
	standard("Mower", "Standard Mower", MOW_JOBS, "MowerStd"),
	standard(
		"CarCare",
		"Standard Car Wash Kit",
		CAR_JOBS,
		"SpongeStd",
		{ "SpongeStd", "ClothStd", "NozzleStd" }
	),
	standard("Leash", "Standard Leash", DOG_JOBS),
	standard("WindowTools", "Standard Squeegee", WINDOW_JOBS, "SqueegeeStd", { "SqueegeeStd", "WasherStd" }),
	standard("Blower", "Standard Leaf Blower", BLOWER_JOBS, "BlowerStd"),
	standard("Vacuum", "Standard Vacuum", { "HouseCleaning", "HomeCleaning" }, "VacuumStd"),
	standard("Paintbrush", "Standard Paintbrush", PAINT_JOBS, "PaintBrushStd"),
	standard(
		"PressureWasher",
		"Standard Pressure Washer",
		WASHER_JOBS,
		"WasherGunStd",
		{ "WasherGunStd", "WasherMachineStd" }
	),
	standard("Broom", "Standard Push Broom", BROOM_JOBS, "BroomStd"),
	standard("TrashBag", "Standard Trash Bags", TRASH_JOBS, "TrashBag"),

	-- Professional (approved catalog, 2026-12-11) ------------------------------------------------
	{
		id = "ProGardeningKit", -- was ProGardenGloves until 2026-12-11 (Migrations step 4)
		name = "Pro Gardening Kit",
		description = "Pro gloves, a wide trowel, a wide rake and a big watering can.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "GardenHands",
		price = 150,
		requires = { level = 2 },
		jobs = GARDEN_JOBS,
		benefits = {
			summary = "Every gardening step covers a wider patch.",
			-- Approved 2026-12-11: all four steps, aiming at 15-25% less time in the garden (the gloves
			-- alone, weeding and planting, measured 5%).
			steps = {
				Weed = { reach = 3.4 }, -- gloves
				Leaves = { reach = 3.1 }, -- a wider rake head
				Plant = { reach = 3.2 }, -- a wide trowel
				Water = { reach = 3.2 }, -- a bigger can with a wide rose
			},
		},
		model = "TrowelPro",
		preview = { "TrowelPro", "RakePro", "WateringCanPro" },
		available = true,
	},
	{
		id = "WideDeckMower",
		name = "Wide-Deck Mower",
		description = "A wider cutting deck: fewer rows across every lawn.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "Mower",
		price = 250,
		requires = { level = 3 },
		jobs = MOW_JOBS,
		benefits = {
			summary = "Cuts a stripe about a third wider.",
			steps = { Grass = { reach = 2.5 } },
		},
		model = "MowerPro",
		available = true,
	},
	{
		id = "CarDetailingKit",
		name = "Car Detailing Kit",
		description = "A big wash mitt, a wide drying towel and a long-throw nozzle.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "CarCare",
		price = 200,
		requires = { level = 3 },
		jobs = CAR_JOBS,
		benefits = {
			summary = "Wider sponge and cloth, and a rinse that reaches farther.",
			steps = { Mud = { reach = 4.0 }, Rinse = { reach = 4.6 }, Polish = { reach = 4.0 } },
		},
		model = "SpongePro",
		preview = { "SpongePro", "ClothPro", "NozzlePro" },
		available = true,
	},
	{
		id = "MultiDogLeash",
		name = "Multi-Dog Leash",
		description = "A padded coupler leash that keeps a pack walking together.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "Leash",
		price = 250,
		requires = { level = 4 },
		jobs = DOG_JOBS,
		benefits = {
			summary = "Walk faster (up to 10 with 4 dogs); dogs stop to sniff half as often.",
			walkSpeedByDogs = { 9, 9, 9.5, 10 },
			sniffScale = 0.5,
		},
		available = true,
	},
	{
		id = "CruiserBicycle",
		name = "Cruiser Bicycle",
		description = "A comfortable town bike for getting to jobs quickly.",
		brand = "Spoke & Pedal", -- sold at Spoke & Pedal on Main St (and in Shopping)
		category = "Vehicle",
		tier = 2,
		slot = "Transport",
		price = 300,
		requires = { level = 5 },
		jobs = {},
		benefits = {
			summary = "About 26 studs a second to get around. Off during dog walks, mowing and deliveries.",
			travelSpeed = 26,
		},
		model = "Bicycle", -- its picture: VehicleService shares the bike in ReplicatedStorage.PropMeshes
		available = true, -- on sale with the Garage (Milestone 6.3)
	},
	-- (Julie, 2026-12-24 and 25: "road bike level 13 for $2,000 is approved", "B, the club bike", "lets
	-- do the speed at 29"; her pictures of the real model: "yes approve the road bike") It follows Level 13's
	-- one switch, as the two $800 kits do: off, it's not in Shopping at all and can't be bought.
	{
		id = "RoadBike",
		name = "Road Bike",
		description = "A light, quick bike with drop bars, for getting across town faster.",
		brand = "Spoke & Pedal",
		category = "Vehicle",
		tier = 2,
		slot = "Transport",
		price = 2000,
		requires = { level = 13 },
		jobs = {},
		benefits = {
			summary = "About 29 studs a second to get around. Takes the cargo basket and the panniers.",
			travelSpeed = 29,
		},
		model = "RoadBike", -- its picture, as the Cruiser's
		available = Levels.LEVEL_13,
		unlisted = not Levels.LEVEL_13,
	},
	-- Cargo accessories (Milestone 7A, approved 2026-12-12): working equipment for the bike, owned for
	-- good and fitted in the Garage (Config/Cargo has their capacity). Sold at Spoke & Pedal and in
	-- Shopping's Vehicles tab. Together they're the Professional Bicycle Delivery Kit (BUNDLES).
	{
		id = "FrontCargoBasket",
		name = "Front Cargo Basket",
		description = "A sturdy wire basket for the handlebars. Carries two packages on delivery routes.",
		brand = "Spoke & Pedal",
		category = "VehicleAccessory",
		tier = 2,
		slot = "FrontCargo",
		price = 100,
		requires = { level = 5 },
		jobs = {},
		benefits = { summary = `Carries 2 packages. {FITS}` },
		model = "CargoBasket",
		available = true,
		needs = "CruiserBicycle", -- it goes on the bike
		orNeeds = { "RoadBike" }, -- or on the Road Bike (2026-12-25)
	},
	{
		id = "RearRackPanniers",
		name = "Rear Rack and Panniers",
		description = "A rack over the back wheel with two canvas bags. Two more packages, four in all with the basket.",
		brand = "Spoke & Pedal",
		category = "VehicleAccessory",
		tier = 2,
		slot = "RearCargo",
		price = 100,
		requires = { level = 7 },
		jobs = {},
		benefits = { summary = `Carries 2 more packages (4 with the basket). {FITS}` },
		model = "CargoPanniers",
		available = true,
		needs = "FrontCargoBasket",
	},
	{
		id = "ProSqueegee",
		name = "Pro Squeegee",
		description = "A wider blade and a better scrubber for shop windows.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "WindowTools",
		price = 250,
		requires = { level = 5 },
		jobs = WINDOW_JOBS,
		benefits = {
			summary = "Washes and squeegees faster on a wider blade.",
			steps = { Grime = { reach = 3.0, pace = 8 }, Squeegee = { reach = 3.0, pace = 8 } },
		},
		model = "SqueegeePro",
		preview = { "SqueegeePro", "WasherPro" },
		available = true,
	},
	{
		id = "ProLeafBlower",
		name = "Pro Leaf Blower",
		description = "More air, in a wider stream.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "Blower",
		price = 350,
		requires = { level = 6 },
		jobs = BLOWER_JOBS,
		benefits = {
			summary = "Blows a wider path of leaves, faster.",
			-- Measured in Studio: pace alone gained nothing (a player walking the yard never blows 10
			-- leaves a second), so the stream is wider: 2.6 to 3.4, a 31% wider path on each pass.
			steps = { Blow = { reach = 3.4, pace = 13 } },
		},
		model = "BlowerPro",
		available = true,
	},
	{
		id = "ProVacuum",
		name = "Pro Vacuum",
		description = "A wide floor head.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "Vacuum",
		price = 400,
		requires = { level = 7 },
		jobs = { "HouseCleaning", "HomeCleaning" },
		benefits = {
			summary = "Each pass cleans a wider strip.",
			-- Measured in Studio: a longer wand (brush 3.4 ahead) put the brush through the walls of
			-- small rooms, so the Pro head is only wider: 1.5 to 2.1, a 40% wider strip.
			steps = { Dust = { reach = 2.1 } },
		},
		model = "VacuumPro",
		available = true,
	},
	{
		id = "ProPaintbrush",
		name = "Pro Paintbrush",
		description = "A wide, soft brush that holds more paint.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "Paintbrush",
		price = 450,
		requires = { level = 8 },
		jobs = PAINT_JOBS,
		benefits = {
			summary = "A wider stroke that lays paint faster.",
			steps = { Paint = { reach = 1.8, pace = 3.4 } },
		},
		model = "PaintBrushPro",
		available = true,
	},
	-- (Level 14; Julie, 2026-12-27, on its picture: "Paint sprayer for $1000") The Paint Sprayer: about 40%
	-- less time on a home's back fence, and quicker than the Pro's wide roller on the ground. Pay and XP
	-- stay the same. On sale with Level 14's switch.
	{
		id = "PaintSprayer",
		name = "Paint Sprayer",
		description = "A fan of fine paint: wide, even coats with no brush marks.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 3,
		slot = "Paintbrush",
		price = 1000,
		requires = { level = 14 },
		jobs = PAINT_JOBS,
		benefits = {
			summary = "Covers fences and painted ground fastest.",
			steps = { Paint = { reach = 2.2, pace = 4.6 } },
		},
		model = "PaintSprayerCom",
		soldAlone = true,
		available = Levels.LEVEL_14,
		unlisted = not Levels.LEVEL_14,
	},
	{
		id = "ProPressureWasher",
		name = "Pro Pressure Washer",
		description = "A turbo nozzle on a longer lance.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "PressureWasher",
		price = 600,
		requires = { level = 9 },
		jobs = WASHER_JOBS,
		benefits = {
			summary = "A wider jet with a longer reach, cleaning faster.",
			-- (Level 17) and the big rigs' sides, as much wider as the car kit's nozzle is
			steps = { Stain = { reach = 2.2, ahead = 4.2, pace = 4.0 }, Rinse = { reach = 4.6 } },
		},
		model = "WasherGunPro",
		preview = { "WasherGunPro", "WasherMachinePro" },
		available = true,
	},
	-- (Julie 2026-12-22: "we should add the broom and picker to the to buy list") Level 11's two:
	-- sweeping and litter pickup had no upgraded tool at any level. About $700 each (put to Julie
	-- with the approval); pay and XP stay the same, as with every tool. (Executive Development
	-- 2026-12-23, on Julie's approval of the tools and the price) On sale: measured in Studio, the
	-- broom saves 24% to 45% of a sweep and the picker 26% to 41% of a litter job.
	{
		id = "ProPushBroom",
		name = "Pro Push Broom",
		description = "A wide commercial broom head on a braced handle.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "Broom",
		price = 700,
		requires = { level = 11 },
		jobs = BROOM_JOBS,
		benefits = {
			summary = "Sweeps a wider strip on every pass.",
			-- 1.7 to 2.3: a 35% wider head, as the Pro Vacuum's 40% (the head stays as far ahead)
			steps = { Dust = { reach = 2.3 } },
		},
		model = "BroomPro",
		available = true,
	},
	{
		id = "ProLitterPicker",
		name = "Pro Litter Picker",
		description = "A long-reach grabber and a sturdy hoop bag.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 2,
		slot = "TrashBag",
		price = 700,
		requires = { level = 11 },
		jobs = TRASH_JOBS,
		benefits = {
			summary = "Picks up litter from farther away, so fewer steps between pieces.",
			-- 2.4 to 3.2: a third farther, as the Pro Leaf Blower's stream (2.6 to 3.4)
			steps = { Trash = { reach = 3.2 } },
		},
		model = "LitterPickerPro",
		preview = { "LitterPickerPro", "HoopBagPro" },
		available = true,
	},

	-- Commercial ---------------------------------------------------------------------------------
	-- (Julie 2026-12-24: "approve level 11 commercial pressure washer for $1200") The first Commercial
	-- tool, sold by itself: the rest of the range isn't built, so the tier stays inactive. Pay and XP
	-- stay the same, and the Pro stays on sale. Julie approved its picture (2026-12-24, "Yes, approve
	-- it"). If QA doesn't pass it at Level 11's sign-off, it's hidden again before the save:
	-- unlisted = true, available = false.
	{
		id = "CommercialPressureWasher",
		name = "Commercial Pressure Washer",
		description = "A big machine on wheels with a round floor-cleaning head.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 3,
		slot = "PressureWasher",
		price = 1200,
		requires = { level = 11 },
		jobs = WASHER_JOBS,
		benefits = {
			-- (measured in Studio, 2026-12-24: two aprons of 315 marks each, 99 s with the Standard, 80 s
			-- with the Pro and 54 s with this; a small driveway of 116 marks: 41, 32 and 24 s)
			summary = "A wide floor head: big washes take a third less time than with the Pro.",
			-- The wash rate sets a wash's time (a player has to wait for the marks under the jet), so it
			-- goes up with the width: 3.2 marks a second to 6, 1.6 to 2.8 wide.
			steps = { Stain = { reach = 2.8, ahead = 3.6, pace = 6 }, Rinse = { reach = 5.8 } },
		},
		model = "SurfaceCleanerCom",
		preview = { "SurfaceCleanerCom", "WasherMachineCom" },
		soldAlone = true,
		available = true,
	},
	-- (Julie 2026-12-24: "Yes, $800 each"; 2026-12-25, their names, pictures and the time they save:
	-- "Yes, both") Level 13's two. They follow Level 13's one switch (Config/Levels): off, they're not in
	-- Shopping at all and can't be bought; on, they're on sale from Level 13. Their ids are kept for good.
	{
		id = "CommercialWindowKit",
		name = "Commercial Window Kit",
		description = "An extra-wide squeegee and a big scrubber for whole shopfronts.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 3,
		slot = "WindowTools",
		price = 800,
		requires = { level = 13 },
		jobs = WINDOW_JOBS,
		benefits = {
			summary = "Washes and squeegees much faster on an extra-wide blade.",
			-- the washer's step from Pro to Commercial: half as fast again, and wider by a fifth. In
			-- Studio (2026-12-25), Commercial Motors' whole job, 173 marks of glass washed and dried:
			-- 90 s with the standard tools, 76 with the Pro kit, 61 with this
			steps = { Grime = { reach = 3.6, pace = 12 }, Squeegee = { reach = 3.6, pace = 12 } },
		},
		model = "SqueegeeCom",
		preview = { "SqueegeeCom", "WasherCom" },
		soldAlone = true,
		available = Levels.LEVEL_13,
		unlisted = not Levels.LEVEL_13,
	},
	{
		id = "CommercialCarWashKit",
		name = "Commercial Car Wash Kit",
		description = "A thick wash pad, a full-size drying towel and a wide spray nozzle.",
		brand = Items.BRAND,
		category = "Equipment",
		tier = 3,
		slot = "CarCare",
		price = 800,
		requires = { level = 13 },
		jobs = CAR_JOBS,
		benefits = {
			summary = "Covers much more of the car on every pass.",
			-- a quarter wider again, as the Pro is on the Standard. A lap round each of three cars at
			-- Premier and back for what was missed (2026-12-25, five groups of cars, the marks as they
			-- are in Studio): 41 s with the standard tools, 31 with the Pro kit, 24 with this
			steps = { Mud = { reach = 5.0 }, Rinse = { reach = 5.8 }, Polish = { reach = 5.0 } },
		},
		model = "SpongeCom",
		preview = { "SpongeCom", "ClothCom", "NozzleCom" },
		soldAlone = true,
		available = Levels.LEVEL_13,
		unlisted = not Levels.LEVEL_13,
	},
}

-- Lifestyle pieces on sale (Milestone 7, Config/Lifestyle): furniture and clothing once made. A
-- given piece (the level 10 cap) is listed so it can be owned and worn, but never sold.
-- Cosmetic only: no jobs, no benefits beyond a line of text.
for _, piece in Lifestyle.ITEMS do
	if piece.listed then
		table.insert(LIST, piece :: any)
	end
end

Items.LIST = LIST

-- Shopping's tab for a category, when it isn't the category's own (bike accessories are with the
-- bike).
Items.TAB = { VehicleAccessory = "Vehicle" } :: { [string]: Category }

-- Bundles (Milestone 7A): several items bought together. A bundle is never an item of its own: it
-- buys whichever of its items the player doesn't own yet, at their prices, in one payment, so no
-- one pays twice for a part (approved 2026-12-12).
export type Bundle = { id: string, name: string, brand: string, items: { string }, description: string }
Items.BUNDLES = {
	{
		id = "ProDeliveryKit",
		name = "Professional Bicycle Delivery Kit",
		brand = "Spoke & Pedal",
		items = { "FrontCargoBasket", "RearRackPanniers" },
		description = "The front basket and the rear rack and panniers: four packages on delivery routes.",
	},
} :: { Bundle }

function Items.bundle(id: unknown): Bundle?
	for _, b in Items.BUNDLES do
		if b.id == id then
			return b
		end
	end
	return nil
end

local byId: { [string]: ItemDef } = {}
for _, item in LIST do
	byId[item.id] = item
end

function Items.get(id: unknown): ItemDef?
	if type(id) ~= "string" then
		return nil
	end
	return byId[id]
end

function Items.tier(item: ItemDef): Tier
	return Items.TIERS[item.tier]
end

-- Whether this item can be announced and sold: its tier's range is, or it's sold by itself.
function Items.tierOpen(item: ItemDef): boolean
	local tier = Items.tier(item)
	return tier ~= nil and (tier.active or item.soldAlone == true)
end

-- "Hartwell Pro Gardening Kit", "Urban Living Sofa"; a painting in no collection by its own name
-- ("Lake at Sunrise")
function Items.fullName(item: ItemDef): string
	if item.category == "Furniture" and not (item :: any).collection then
		return item.name
	end
	return `{item.brand} {item.name}`
end

-- Items sold for Robux instead of cash (none yet; the user plans some, 2026-12-11).
function Items.isRobux(item: ItemDef): boolean
	return item.currency == "Robux"
end

-- The price as shown in Shopping: "$150", "Free", or "<Robux icon> 99" for a Robux item.
function Items.priceText(item: ItemDef): string
	if item.price == 0 then
		return "Free"
	elseif Items.isRobux(item) then
		return Format.robux(item.price)
	end
	local s = tostring(math.floor(item.price))
	while true do
		local n
		s, n = string.gsub(s, "^(%d+)(%d%d%d)", "%1,%2")
		if n == 0 then
			break
		end
	end
	return `${s}`
end

-- Free items everyone owns.
function Items.isStandard(item: ItemDef): boolean
	return item.price == 0 and (item :: any).grant == nil -- (a given piece is free but not everyone's)
end

-- The free Standard item for a slot, or nil (Transport has none: you walk).
function Items.standardFor(slot: string): ItemDef?
	for _, item in LIST do
		if item.slot == slot and Items.isStandard(item) then
			return item
		end
	end
	return nil
end

-- What the player has, for checking requirements. Only `level` exists today.
export type Standing = {
	level: number,
	skillXP: { [string]: number }?,
	certifications: { [string]: boolean }?,
	businessLevel: number?,
}

-- Returns met, and the first unmet requirement as text ("Reach level 5").
function Items.requirementsMet(item: ItemDef, standing: Standing): (boolean, string?)
	local req = item.requires
	if req.level and standing.level < req.level then
		return false, `Reach level {req.level}`
	end
	if req.skill then
		local have = standing.skillXP and standing.skillXP[req.skill.id] or 0
		if have < req.skill.xp then
			return false, `Needs {req.skill.xp} {req.skill.id} experience`
		end
	end
	if req.certification and not (standing.certifications and standing.certifications[req.certification]) then
		return false, `Needs the {req.certification} certification`
	end
	if req.businessLevel and (standing.businessLevel or 0) < req.businessLevel then
		return false, `Needs a level {req.businessLevel} business`
	end
	return true, nil
end

-- Does the player have what this item goes on (`needs`, or one of `orNeeds`)? The server's own check
-- is Data/Inventory's.
function Items.needsMet(
	item: { needs: string?, orNeeds: { string }? },
	owns: (id: string) -> boolean
): boolean
	if item.needs == nil or owns(item.needs) then
		return true
	end
	for _, id in item.orNeeds or {} do
		if owns(id) then
			return true
		end
	end
	return false
end

-- What Shopping lists in a category: everything with a price (free Standard tools aren't sold),
-- by level, then price. With the player's `level` (Shopping): only what that level has reached, so
-- nothing shows before it opens (approved 2026-12-18). Without it: the whole category.
function Items.shopList(category: Category, level: number?): { ItemDef }
	local list = {}
	for _, item in LIST do
		-- a given piece (the level 10 cap) is never in Shopping
		local tab = Items.TAB[item.category] or item.category
		local reached = level == nil or (item.requires.level or 0) <= level
		local shown = not item.unlisted and not Items.isStandard(item) and (item :: any).grant == nil
		if tab == category and reached and shown then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		-- the tab's own items first (the bike before its accessories)
		local xa, xb = if Items.TAB[a.category] then 1 else 0, if Items.TAB[b.category] then 1 else 0
		if xa ~= xb then
			return xa < xb
		end
		local la, lb = a.requires.level or 0, b.requires.level or 0
		if la ~= lb then
			return la < lb
		end
		if a.price ~= b.price then
			return a.price < b.price
		end
		return a.id < b.id
	end)
	return list
end

-- Items that a job can use, one list per slot: { [slot]: { ItemDef } }, Standard first.
function Items.forJob(jobId: string): { [string]: { ItemDef } }
	local slots: { [string]: { ItemDef } } = {}
	for _, item in LIST do
		if table.find(item.jobs, jobId) then
			local list = slots[item.slot]
			if not list then
				list = {}
				slots[item.slot] = list
			end
			table.insert(list, item)
		end
	end
	for _, list in slots do
		table.sort(list, function(a, b)
			return a.tier < b.tier
		end)
	end
	return slots
end

return Items
