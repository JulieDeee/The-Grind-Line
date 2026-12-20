-- Sample Level 11–60 entries for the phone's tests (docs/gameplay/PHONE_LEVEL_11_30_DATA.md).
-- None of this is game content: each department adds its own entries, in its own config file,
-- once they're approved. The phone's tests read these to check that each app shows any entry its
-- department adds, with levels up to 60, three or more districts and unlock levels up to 60.
--
-- One key per phone area. L4 Garage, L5 Skills, L6 Home and L8 Messages are the second UI/UX &
-- Phone session's; L1 Maps, L2 the call card, L3 Contacts and L7 Inventory may add their own keys.
-- Every invented id starts with "Fixture", so a test can check none of them reached src.

local Fixtures = {}

-- Districts (Config/Districts shape). Maplewood and Westbridge as they are; the rest are samples,
-- one without `order` and one opening at Level 60.
Fixtures.districts = {
	Maplewood = { name = "Maplewood", kind = "Residential", unlockLevel = 1, order = 1 },
	Westbridge = { name = "Westbridge", kind = "Commercial", unlockLevel = 11, order = 2 },
	FixtureHills = { name = "FixtureHills", kind = "Residential", unlockLevel = 21, order = 3 },
	FixtureHarbor = { name = "FixtureHarbor", kind = "Downtown", unlockLevel = 31 },
	FixtureSummit = { name = "FixtureSummit", kind = "Commercial", unlockLevel = 60, order = 4 },
}

-- The districts in the phone's order, and which one each level belongs to.
Fixtures.districtOrder = { "Maplewood", "Westbridge", "FixtureHills", "FixtureSummit", "FixtureHarbor" }

----------------------------------------------------------------------------------------------------
-- L4 Garage (Config/Vehicles LIST and Config/Items)
----------------------------------------------------------------------------------------------------

Fixtures.garage = {
	vehicles = {
		{ id = "CruiserBicycle", kind = "Bicycle", mount = "Carried", class = "Personal", speed = 26 },
		{ id = "FixtureCompactCar", kind = "Car", mount = "Seated", class = "Personal", speed = 40 },
		{ id = "FixtureCargoBike", kind = "Bicycle", mount = "Carried", class = "Personal", speed = 22 },
		{ id = "FixtureBoxTruck", kind = "Commercial", mount = "Seated", class = "Commercial", speed = 34 },
		-- no `mount`: counts as Seated
		{ id = "FixturePickup", kind = "Pickup", class = "Commercial", speed = 38 },
		-- not on sale, with an approved level: locked cards
		{ id = "FixtureCargoVan", kind = "Commercial", mount = "Seated", class = "Commercial", speed = 36 },
		{ id = "FixtureLuxurySedan", kind = "Luxury", mount = "Seated", class = "Personal", speed = 48 },
		-- not on sale, no level: never shown
		{ id = "FixtureNoLevelCoupe", kind = "Car", mount = "Seated", class = "Personal", speed = 42 },
	},
	items = {
		CruiserBicycle = {
			id = "CruiserBicycle",
			name = "Cruiser Bicycle",
			price = 300,
			available = true,
			requires = { level = 5 },
		},
		FixtureCompactCar = {
			id = "FixtureCompactCar",
			name = "Fixture Compact",
			price = 9000,
			available = true,
			requires = { level = 13 },
		},
		FixtureCargoBike = {
			id = "FixtureCargoBike",
			name = "Fixture Cargo Bike",
			price = 900,
			available = true,
			requires = { level = 11 },
		},
		FixtureBoxTruck = {
			id = "FixtureBoxTruck",
			name = "Fixture Box Truck",
			price = 40000,
			available = true,
			requires = { level = 18 },
		},
		FixturePickup = {
			id = "FixturePickup",
			name = "Fixture Pickup",
			price = 20000,
			available = true,
			requires = { level = 15 },
		},
		FixtureCargoVan = {
			id = "FixtureCargoVan",
			name = "Fixture Cargo Van",
			price = 0,
			available = false,
			announced = true,
			requires = { level = 14 },
		},
		FixtureLuxurySedan = {
			id = "FixtureLuxurySedan",
			name = "Fixture Luxury Sedan",
			price = 0,
			available = false,
			announced = true,
			requires = { level = 60 },
		},
		FixtureNoLevelCoupe = {
			id = "FixtureNoLevelCoupe",
			name = "Fixture Coupe",
			price = 0,
			available = false,
			requires = {},
		},
	},
	-- a test drive's id (Vehicles.DRIVEN): never owned, never listed
	driven = "FixtureTestDriveTruck",
}

----------------------------------------------------------------------------------------------------
-- L5 Skills (Config/Milestones, Config/Qualifications CREDENTIALS, Config/CareerCenters)
----------------------------------------------------------------------------------------------------

Fixtures.skills = {
	milestones = {
		{ id = "MaplewoodProfessional", level = 10, name = "Maplewood Professional" },
		{ id = "FixtureWestbridgeMilestone", level = 20, name = "Fixture Westbridge Milestone" },
		{ id = "FixtureMilestone60", level = 60, name = "Fixture Summit Milestone" },
	},
	-- the academy's three (approved ids and names; no entries in the game yet, by design), and one
	-- sample in the Foundation tier, one of another kind (ignored) and one in an unknown tier
	credentials = {
		{
			id = "ForkliftOperator",
			kind = "Credential",
			name = "Certified Forklift Operator",
			tier = "Advanced",
			center = "WestbridgeTransportAcademy",
			vehicle = "Forklift",
		},
		{
			id = "ClassB",
			kind = "Credential",
			name = "Class B",
			tier = "Advanced",
			center = "WestbridgeTransportAcademy",
			vehicle = "Box truck",
		},
		{
			id = "ClassA",
			kind = "Credential",
			name = "Class A",
			tier = "Advanced",
			center = "FixtureEnterpriseCenter",
			vehicle = "Day cab with a 28-ft pup",
		},
		{
			id = "FixtureFoundationCredential",
			kind = "Credential",
			name = "Fixture Basic Credential",
			tier = "Foundation",
		},
		{ id = "FixtureNotACredential", kind = "Course", name = "Fixture Course", tier = "Advanced" },
		{ id = "FixtureNoTier", kind = "Credential", name = "Fixture Elite", tier = "FixtureElite" },
	},
	centers = {
		FixtureEnterpriseCenter = "Fixture Enterprise Center",
	},
	thresholds = { 0, 200, 500, 1000, 1750, 2750, 4000, 5500, 7500, 10000, 13000, 16500, 20500, 25000, 30000 },
}

----------------------------------------------------------------------------------------------------
-- L6 Home (Config/Lifestyle HOMES)
----------------------------------------------------------------------------------------------------

Fixtures.home = {
	homes = {
		FixtureTownhouse = {
			id = "FixtureTownhouse",
			name = "Fixture Townhome 3",
			address = "3 Fixture Row",
			homeType = "Townhome",
			district = "Westbridge",
			level = 14,
			spots = {
				{ id = "Bed", replaces = "Bed" },
				{ id = "Desk", replaces = "Desk" },
				{ id = "Rug", replaces = "Rug" },
			},
		},
		FixtureHouse = {
			id = "FixtureHouse",
			name = "Fixture House",
			address = "9 Fixture Lane",
			homeType = "House",
			district = "FixtureHills",
			level = 22,
			spots = {},
		},
		FixtureSummitHouse = {
			id = "FixtureSummitHouse",
			name = "Fixture Summit House",
			address = "1 Fixture Peak",
			homeType = "House",
			district = "FixtureSummit",
			level = 60,
			spots = {},
		},
		-- no level: never shown to a player who doesn't live there
		FixtureApartment = {
			id = "FixtureApartment",
			name = "Fixture Apartment 2B",
			address = "Fixture Block A",
			homeType = "Apartment",
			district = "Westbridge",
			spots = {},
		},
		-- no type and no district: a studio in the first district, as before
		FixtureBare = { id = "FixtureBare", name = "Fixture Flat", address = "Fixture Court", spots = {} },
	},
}

----------------------------------------------------------------------------------------------------
-- L8 Messages (Config/Messages SHOPS)
----------------------------------------------------------------------------------------------------

Fixtures.messages = {
	shops = {
		FixtureWarehouseShop = {
			id = "FixtureWarehouseShop",
			name = "Fixture Supply",
			npc = "FixtureOwner",
			path = { "Westbridge", "CommercePark", "FixtureSupply" },
		},
		FixtureMainStreetShop = {
			id = "FixtureMainStreetShop",
			name = "Fixture Books",
			npc = "FixtureOwner",
			place = "FixtureBooks",
		},
		FixtureNowhere = { id = "FixtureNowhere", name = "Fixture Kiosk", npc = "FixtureOwner" },
	},
}

return Fixtures
