-- Real times (Gameplay, 2026-12-20): a steady player at full speed, game time from arrival to the
-- reward. work: the work itself (a delivery's ride or walk); min: the job's minimum there. How each
-- was found is in the group note gameplay-real-times-2026-12-20.md. Used by monitor.luau --real.
-- now: seven flower-bed jobs got quicker on 2026-12-31 (weeds go at once), and Julie: "keep the pay for the flower
-- jobs". So work stays the time their pay stands for, and now is what they take today (docs/gameplay/LIVE_FIXES_2026-12-31.md).
return {
	FloorSweeping = { work = 17.2, min = 20 },
	Gardening = { work = 24.8, min = 30 },
	GroceryDelivery = { work = 15.2, min = 5 },
	GroundsCleanup = { work = 14.4, min = 10 },
	HardwareDelivery = { work = 22.4, min = 5 },
	ThreadsDelivery = { work = 18.0, min = 5 },
	CarWash = { work = 20.0, min = 10 },
	LawnMowing = { work = 56.1, min = 30 },
	DogWalking = { work = 64.5, min = 45 },
	GroupDogWalk = { work = 179.5, min = 40 },
	WindowCleaning = { work = 36.3, min = 45 },
	GroceryRoute = { work = 48.0, min = 5 },
	LeafBlowing = { work = 33.8, min = 30 },
	ThreadsRoute = { work = 49.6, min = 5 },
	GroundsGardening = { work = 35.2, min = 60 },
	HardwareRoute = { work = 51.2, min = 5 },
	HouseCleaning = { work = 21.0, min = 30 },
	FencePainting = { work = 26.8, min = 40 },
	GroundsMowing = { work = 167.8, min = 70 },
	PressureWashing = { work = 42.8, min = 45 },
	CenterGardening = { work = 79.1, min = 100 },
	HomeCleaning = { work = 25.6, min = 45 },
	MixedRoute = { work = 82.4, min = 5 },
	ExteriorDetail = { work = 28.6, min = 30 },
	ForecourtWash = { work = 44.6, min = 90 },
	FrontageLeaves = { work = 20.6, min = 40 },
	HarvestAisleSweep = { work = 33.2, min = 30 },
	HarvestStripLeaves = { work = 20.0, min = 32 },
	JunctionForecourtLeaves = { work = 8.7, min = 20 },
	ProduceForecourtWash = { work = 66.7, min = 150 },
	ProduceRackSweep = { work = 55.7, min = 40 },
	SawyerForecourtLeaves = { work = 49.6, min = 48 },
	StorefrontWindows = { work = 30.6, min = 60 },
	TownHallForecourtLeaves = { work = 11.5, min = 44 },
	TownHallLawn = { work = 73.0, min = 30 }, -- (2026-12-28) the whole lawn, 740 marks
	TownHallSweep = { work = 33.0, min = 40 },
	WarehouseSweep = { work = 46.9, min = 45 },
	YardCleanup = { work = 27.4, min = 30 },
	CateringDrop = { work = 25.7, min = 5 },
	DryGoodsRun = { work = 164, min = 5 }, -- (2026-12-30, along the gold trail, with its second trip and the putting away)
	EventSetup = { work = 240.1, min = 90 }, -- (played 2026-12-29; 95.2 was worked out, for an older version)
	GarmentCollection = { work = 32.1, min = 5 },
	HartwellRestock = { work = 51.3, min = 5 },
	KitchenSupply = { work = 13.9, min = 5 },
	LinenDelivery = { work = 22.5, min = 5 },
	MarketRestock = { work = 147, min = 5 }, -- (the same)
	ShopParcels = { work = 42.4, min = 5 },
	-- (Wave A, checkpoint 2) measured in Studio 2026-12-22 at full speed, arrival to the reward
	ProduceStagingSweep = { work = 103.9, min = 45 },
	HarvestCrossAisleSweep = { work = 139.7, min = 50 },
	ProduceLotCleanup = { work = 75.7, min = 30 }, -- (2026-12-24) round the customers' five cars, by hand
	HarvestLotCleanup = { work = 78.6, min = 30 },
	SawyerCarParkCleanup = { work = 84.0, min = 30 },
	SawyerStaffLotCleanup = { work = 89.1, min = 30 },
	HarvestServiceWash = { work = 72.2, min = 45 },
	SawyerCarParkWashNorth = { work = 79.6, min = 45 },
	SawyerCarParkWashSouth = { work = 78.2, min = 45 },
	-- (Level 12) measured in Studio 2026-12-22 at full speed, arrival to the reward (a round: its ride
	-- along the guide's paths at the bike's speed, with each counter's hand-over)
	ProduceRound = { work = 77.0, min = 5 },
	ParcelRound = { work = 68.3, min = 5 },
	LinenRound = { work = 69.4, min = 5 },
	CollectionRoute = { work = 69.3, min = 5 },
	EventTearDown = { work = 100.0, min = 45 },
	EventServing = { work = 85.1, min = 50 },
	-- (Level 11, the rest) measured in Studio 2026-12-23 at 60 fps, arrival to the reward (a round:
	-- its ride along the paths at the bike's speed, with each pickup and hand-over)
	TravelCenterWindows = { work = 119.7, min = 50 },
	SawyerStoreSweep = { work = 76.7, min = 50 },
	TravelCenterShopSweep = { work = 77.1, min = 60 },
	TravelCenterLawn = { work = 113.6, min = 70 },
	SpaWindows = { work = 111.7, min = 60 },
	TownHallPorticoWash = { work = 81.1, min = 60 }, -- (2026-12-24, 2 panes)
	SpaVacuumBayWash = { work = 90.0, min = 40 }, -- (2026-12-25, a second parked car)
	ProduceApronWashNorth = { work = 102.4, min = 45 },
	ProduceApronWashSouth = { work = 100.3, min = 45 },
	HarvestApronWashNorth = { work = 101.1, min = 45 },
	HarvestApronWashSouth = { work = 101.1, min = 45 },
	SawyerApronWash = { work = 78.6, min = 45 },
	JunctionApronWash = { work = 135.9, min = 90 },
	JunctionRearLaneCleanup = { work = 98.8, min = 30 },
	JunctionTruckCourtCleanup = { work = 115.5, min = 30 },
	JunctionOfficeWindows = { work = 88.5, min = 35 }, -- all 14 panes: 80, 87, 90 and 95 s (2026-12-25 to 29)
	DieselLaneWashD1 = { work = 107.8, min = 45 },
	DieselLaneWashD2 = { work = 107.9, min = 45 },
	TruckParkingCleanupA = { work = 118.6, min = 30 },
	TruckParkingCleanupB = { work = 93.3, min = 30 },
	SpaPayLaneWash = { work = 97.1, min = 45 },
	TownHallDocuments = { work = 91.6, min = 5 },
	MotorRowParcelRound = { work = 87.4, min = 5 },
	WestParcelRound = { work = 84.8, min = 5 },
	-- (Level 12's eight new jobs) measured in Studio 2026-12-24 at 50 to 58 fps, from the building's door or
	-- the work's place to the reward, a player who never stands still
	StarLaundrySweep = { work = 91.7, min = 50 },
	BrightwaterSweep = { work = 71.6, min = 45 },
	-- (2026-12-28, the window repair) the four with windows added, measured in Studio with them at 50 to 59 fps
	-- (without: 78.4, 80.2, and further down 121.9 and 130.2). Lakeside's with its fence off the laid path.
	LakesideSweep = { work = 94, min = 45 },
	CopperSpoonSweep = { work = 103.4, min = 45 }, -- (2026-12-31, the dry store without its middle shelf)
	WillowYardOne = { work = 82.8, min = 50 },
	WillowYardTwo = { work = 72.9, min = 45 },
	TruckStopCleaning = { work = 94.5, min = 50 }, -- one stall a restroom, the mirrors and the counters (2026-12-25)
	CarTrunkOrders = { work = 73.0, min = 45 },
	-- (Level 13's 32 jobs) measured in Studio 2026-12-25 at 50 to 59 fps, the same way, less any time the
	-- test's walker lost
	AcademyInside = { work = 78.4, min = 30 }, -- (2026-12-31, the same)
	AcademyParkingPainting = { work = 75.0, min = 30 },
	AutoServiceInside = { work = 71.1, min = 30 },
	BrightwaterGrounds = { work = 161.2, min = 65 },
	BrightwaterInside = { work = 121.6, min = 50 },
	CollisionInside = { work = 68.5, min = 30 },
	CommercialMotorsInside = { work = 89.6, min = 35 },
	CopperSpoonGrounds = { work = 103.7, min = 40 },
	CopperSpoonInside = { work = 137.9, min = 50 }, -- (2026-12-31, the same)
	EconomyInside = { work = 79.9, min = 30 },
	EventLawnSoutheast = { work = 73.9, min = 30 },
	EventLawnSouthwest = { work = 79.0, min = 30 },
	HarvestGrounds = { work = 217.4, min = 85 },
	HarvestInside = { work = 173.4, min = 75 },
	JunctionGrounds = { work = 170.7, min = 65 },
	JunctionInside = { work = 188, min = 75 }, -- (with the window pins: 184, 186, 190 and 202 s, to 2026-12-29)
	-- (2026-12-29, the lawn after its fence moved, 276 patches, not 330) four times: 164, 173, 182 and 192 s
	LakesideGrounds = { work = 178, min = 80 },
	LakesideInside = { work = 148, min = 55 }, -- (2026-12-28, above; 138 to 158 by the litter)
	PremierInside = { work = 73.5, min = 30 },
	ProduceGrounds = { work = 86.9, min = 35 },
	ProduceInside = { work = 193.4, min = 80 },
	SawyerGrounds = { work = 187.3, min = 75 },
	SawyerInside = { work = 145.9, min = 60 },
	SawyerParkingPainting = { work = 76.3, min = 30 },
	SouthGreen = { work = 85.7, min = 35 },
	SpaInside = { work = 112.6, min = 50 },
	StarLaundryGrounds = { work = 182.6, min = 75 },
	StarLaundryInside = { work = 124.6, min = 50 },
	TownHallGrounds = { work = 101.6, min = 40 },
	TownHallInside = { work = 94.3, min = 35 },
	TravelCenterGrounds = { work = 145.8, min = 60 },
	TravelCenterInside = { work = 223.0, min = 90 },
	WillowYardDriveOne = { work = 105.4, min = 40 },
	WillowYardDriveTwo = { work = 95.4, min = 35 },
	-- (Level 14's joined jobs) measured in Studio 2026-12-27 at 54 to 60 fps, the same way; the two rounds
	-- ridden on the Cruiser along the guide's own trail, every stop, and the vehicles' round played three
	-- times (its waiting left out)
	CommercialMotorsCare = { work = 139.6, min = 55 },
	CollisionCare = { work = 120.3, min = 50 },
	AutoServiceCare = { work = 141.8, min = 55 },
	EconomyCare = { work = 127.7, min = 55 },
	PremierCare = { work = 121.6, min = 50 },
	-- (2026-12-31: 140.4 in its new open rooms, four times, against the 142.5 its pay starts at: inside the
	-- measuring error, so its pay and XP stay, settled the same day. The figure its pay was set by stays here)
	AcademyCare = { work = 146.0, min = 60 },
	StarLaundryYards = { work = 219.9, min = 90 },
	BrightwaterYards = { work = 222.7, min = 90 },
	-- (2026-12-29, the smaller lawn) three times: 216, 218 and 220 s (234.1 before the tent yard's fence moved)
	LakesideYards = { work = 218.3, min = 90 },
	EventLawnWest = { work = 123.8, min = 45 },
	EventLawnEast = { work = 118.6, min = 45 },
	SouthGreenLake = { work = 120.9, min = 50 },
	LinenRoundFour = { work = 103.6, min = 5 },
	CollectionRouteFour = { work = 109.3, min = 5 },
	CommerceBikeLanePainting = { work = 92.9, min = 40 },
	GatewayBikeLanePainting = { work = 101.0, min = 45 },
	WillowYardFenceOne = { work = 152.1, min = 60 },
	WillowYardFenceTwo = { work = 147.4, min = 60 },
	FleetWashRoute = { work = 162.0, min = 70 }, -- 80 spots a pass on each of the five
	-- (Level 15's single jobs) measured in Studio 2026-12-28, the same way (docs/gameplay/LEVEL_15_BUILD.md)
	ClubPlazaCare = { work = 78.8, min = 30 },
	TownHallCare = { work = 230.7, min = 95 },
	BigNeighborhoodWalk = { work = 219.7, min = 90 },
	FleetWashRouteSix = { work = 181.8, min = 75 },
	-- (Level 15's others and the six gardens) measured in Studio 2026-12-29 (docs/gameplay/LEVEL_15_BUILD.md)
	BandstandLawns = { work = 178.0, min = 75 },
	CommunityCenterGrounds = { work = 222.0, min = 95 },
	CenterLobbyWindows = { work = 179.0, min = 75 },
	GardenParty = { work = 89.6, min = 40 },
	LindenCourtyard = { work = 144.4, min = 65 },
	LindenBeds = { work = 122.5, min = 25, now = 55.3 },
	LindenParking = { work = 99.3, min = 45 },
	TownhomeLawn = { work = 76.3, min = 30 },
	TownhomeGardens = { work = 118.0, min = 30, now = 68.3 },
	WillowYardsOneToThree = { work = 151.0, min = 65 },
	WillowYardsFourToSix = { work = 122.0, min = 50 },
	WillowYardsSevenToNine = { work = 139.0, min = 60 },
	OakLaneYards = { work = 209.0, min = 90 },
	BirchCourtYards = { work = 212.0, min = 90 },
	HerbGardenCare = { work = 88.0, min = 25, now = 56.9 },
	CommonsFlowerBeds = { work = 139.5, min = 35, now = 77.2 },
	DealershipGardens = { work = 103.0, min = 25, now = 55.9 },
	WelcomeSignGarden = { work = 120.7, min = 35, now = 79.9 },
	CommerceWayBeds = { work = 110.6, min = 30, now = 75 }, -- (now: reckoned)
	CreekTrailLeaves = { work = 120.2, min = 50 }, -- 110.2 played, with 12 flowers fewer to water
	-- Level 16 (2027-01-01; docs/gameplay/LEVEL_16_PLAN.md, section 8)
	PartyLinens = { work = 106.0, min = 45 },
	MarketBikeLanePainting = { work = 101.4, min = 45 },
	CenterClassroom = { work = 122.0, min = 50 },
	WeddingSetup = { work = 119.0, min = 50 },
	TrailGrounds = { work = 179.1, min = 80 },
	TheGreen = { work = 196.6, min = 85 },
	DogVisits = { work = 105.1, min = 45 },
	CenterFieldNorth = { work = 176.9, min = 80 },
	CenterFieldMiddle = { work = 180.4, min = 80 },
	CenterFieldSouth = { work = 177.7, min = 80 },
}
