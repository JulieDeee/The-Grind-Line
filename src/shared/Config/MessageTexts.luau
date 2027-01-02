--!strict
-- What Maplewood's residents and shops write in the Messages app (Milestone 7.4). Fixed text only:
-- Util/MessageRules picks a line and fills its blanks; Config/Messages says how often.
--
-- Blanks: {done} what was done (Config/Jobs `done`: "the garden"), {dog} the customer's dog,
-- {item} a product's name, {summary} its one-line benefit (equipment and vehicles only), {tier} an
-- equipment range ("Professional").
--
-- Rules for writing them (approved 2026-12-12): no cash, XP or reputation promised; no job offers;
-- no discounts, sales or deadlines; only real products, places and activities.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type Button = { Label: string, Kind: string, Target: string }

local MessageTexts = {}

----------------------------------------------------------------------------------------------------
-- A. Thank-yous: after a finished job, by the kind of work and how well it went ("great": 95% or
-- better, the tip tiers; "good": the rest).
----------------------------------------------------------------------------------------------------

-- The kind of work each job is, for its thank-you.
MessageTexts.FAMILY = {
	Gardening = "Garden",
	GroundsGardening = "Garden",
	CenterGardening = "Garden",
	LawnMowing = "Lawn",
	GroundsMowing = "Lawn",
	CarWash = "Car",
	DogWalking = "Dog",
	GroupDogWalk = "Pack",
	FourDogWalk = "Pack", -- (dog walks from Level 10)
	LakeDogWalk = "Pack",
	NeighborhoodDogWalk = "Pack",
	BigNeighborhoodWalk = "Pack", -- (Level 15)
	DogVisits = "Visits", -- (Level 16)
	WindowCleaning = "Windows",
	GroceryDelivery = "Delivery",
	HardwareDelivery = "Delivery",
	GroceryRoute = "Delivery", -- (Milestone 7A)
	HardwareRoute = "Delivery",
	MixedRoute = "Delivery",
	ThreadsDelivery = "Delivery",
	ThreadsRoute = "Delivery", -- (Milestone 7A)
	LeafBlowing = "Leaves",
	HouseCleaning = "Cleaning",
	HomeCleaning = "Cleaning",
	FencePainting = "Fence",
	PressureWashing = "Washing",
	FloorSweeping = "Sweeping",
	GroundsCleanup = "Cleanup",
	-- (Level 11) Westbridge's jobs thank like the Maplewood work they're like
	MarketRestock = "Delivery",
	DryGoodsRun = "Delivery",
	KitchenSupply = "Delivery",
	CateringDrop = "Delivery",
	HartwellRestock = "Delivery",
	GarmentCollection = "Delivery",
	LinenDelivery = "Delivery",
	ShopParcels = "Delivery",
	TownHallDocuments = "Delivery",
	StorefrontWindows = "Windows",
	FrontageLeaves = "Leaves",
	WarehouseSweep = "Sweeping",
	ForecourtWash = "Washing",
	-- (Wave A) their own areas' jobs
	ProduceRackSweep = "Sweeping",
	ProduceForecourtWash = "Washing",
	HarvestAisleSweep = "Sweeping",
	HarvestStripLeaves = "Leaves",
	SawyerForecourtLeaves = "Leaves",
	JunctionForecourtLeaves = "Leaves",
	TownHallSweep = "Sweeping",
	TownHallForecourtLeaves = "Leaves",
	ExteriorDetail = "Car",
	LotDetail = "Car",
	ShowroomDetail = "Car",
	ServiceDetail = "Car",
	CollectionDetail = "Car",
	FleetDetail = "Car",
	ContractDetail = "Car",
	YardCleanup = "Cleanup",
	TownHallLawn = "Lawn",
	-- (Wave A, checkpoint 2)
	ProduceStagingSweep = "Sweeping",
	ProduceWindows = "Windows",
	ProduceLotCleanup = "Cleanup",
	HarvestCrossAisleSweep = "Sweeping",
	HarvestServiceWash = "Washing",
	HarvestLotCleanup = "Cleanup",
	SawyerCarParkWashNorth = "Washing",
	SawyerCarParkWashSouth = "Washing",
	SawyerCarParkCleanup = "Cleanup",
	SawyerStaffLotCleanup = "Cleanup",
	JunctionOfficeWindows = "Windows",
	TownHallPorticoWash = "Washing",
	-- (checkpoint 3)
	TravelCenterShopSweep = "Sweeping",
	TravelCenterWindows = "Windows",
	TravelCenterLawn = "Lawn",
	SawyerStoreSweep = "Sweeping",
	SpaWindows = "Windows",
	-- (the last 14 of Level 11)
	ProduceApronWashNorth = "Washing",
	ProduceApronWashSouth = "Washing",
	HarvestApronWashNorth = "Washing",
	HarvestApronWashSouth = "Washing",
	SawyerApronWash = "Washing",
	JunctionApronWash = "Washing",
	JunctionRearLaneCleanup = "Cleanup",
	JunctionTruckCourtCleanup = "Cleanup",
	DieselLaneWashD1 = "Washing",
	DieselLaneWashD2 = "Washing",
	TruckParkingCleanupA = "Cleanup",
	TruckParkingCleanupB = "Cleanup",
	SpaPayLaneWash = "Washing",
	SpaVacuumBayWash = "Washing",
	EventSetup = "Event",
	-- (Level 11, combined jobs) the bicycle deliveries' rounds: Mr. Hayes's two (Town Hall
	-- Documents, Mrs. Bennett's, above)
	MotorRowParcelRound = "Delivery",
	WestParcelRound = "Delivery",
	-- (Level 12, Julie's decision 6 and 2026-12-21)
	ProduceRound = "Delivery",
	ParcelRound = "Delivery",
	LinenRound = "Delivery",
	CollectionRoute = "Delivery",
	EventTearDown = "TearDown",
	EventServing = "Serving",
	-- (Level 12's inside jobs, 2026-12-24)
	StarLaundrySweep = "Sweeping",
	BrightwaterSweep = "Sweeping",
	LakesideSweep = "Sweeping",
	CopperSpoonSweep = "Sweeping",
	TruckStopCleaning = "Restrooms",
	CarTrunkOrders = "Orders",
	-- (Level 12) the two homes' yards
	-- (Levels 13 and 14) the six gardens
	HerbGardenCare = "Garden",
	CommonsFlowerBeds = "Garden",
	DealershipGardens = "Garden",
	WelcomeSignGarden = "Garden",
	CommerceWayBeds = "Garden",
	CreekTrailLeaves = "Garden",
	-- (Levels 15 to 18) the events and what's delivered to them
	GardenParty = "Party",
	WeddingSetup = "Party",
	NewCarNight = "Party",
	TentParty = "Party",
	PartyLinens = "Party",
	TheCake = "Delivery",
	PartyFood = "Delivery",
	WillowYardOne = "Garden",
	WillowYardTwo = "Garden",
	-- (Level 13) one inside and one outside job a business
	HarvestInside = "Inside",
	ProduceInside = "Inside",
	JunctionInside = "Inside",
	SawyerInside = "Inside",
	TravelCenterInside = "Restrooms",
	SpaInside = "Inside",
	StarLaundryInside = "Inside",
	BrightwaterInside = "Inside",
	LakesideInside = "Inside",
	CopperSpoonInside = "Inside",
	TownHallInside = "Inside",
	CommercialMotorsInside = "Inside",
	CollisionInside = "Inside",
	AutoServiceInside = "Inside",
	EconomyInside = "Inside",
	PremierInside = "Inside",
	AcademyInside = "Inside",
	EventLawnSouthwest = "Lawn",
	EventLawnSoutheast = "Lawn",
	SouthGreen = "Lawn",
	WillowYardDriveOne = "Garden",
	WillowYardDriveTwo = "Garden",
	StarLaundryGrounds = "Outside",
	BrightwaterGrounds = "Outside",
	LakesideGrounds = "Outside",
	CopperSpoonGrounds = "Outside",
	TownHallGrounds = "Outside",
	HarvestGrounds = "Outside",
	ProduceGrounds = "Outside",
	JunctionGrounds = "Outside",
	SawyerGrounds = "Outside",
	TravelCenterGrounds = "Outside",
	SawyerParkingPainting = "Paint",
	AcademyParkingPainting = "Paint",
	-- (Level 14)
	CommercialMotorsCare = "Inside",
	CollisionCare = "Inside",
	AutoServiceCare = "Inside",
	EconomyCare = "Inside",
	PremierCare = "Inside",
	AcademyCare = "Inside",
	StarLaundryYards = "Outside",
	BrightwaterYards = "Outside",
	LakesideYards = "Outside",
	EventLawnWest = "Lawn",
	EventLawnEast = "Lawn",
	SouthGreenLake = "Lawn",
	LinenRoundFour = "Delivery",
	CollectionRouteFour = "Delivery",
	CommerceBikeLanePainting = "BikeLane",
	GatewayBikeLanePainting = "BikeLane",
	MarketBikeLanePainting = "BikeLane", -- (Level 16)
	NorthAvenueBikeLanePainting = "BikeLane", -- (Levels 18 and 19)
	BoulevardBikeLanePainting = "BikeLane",
	WillowYardFenceOne = "Garden",
	WillowYardFenceTwo = "Garden",
	FleetWashRoute = "Fleet",
	-- (Level 15)
	FleetWashRouteSix = "Fleet",
	-- (Levels 17 to 19)
	AutoSpaContractFive = "Cars",
	AutoSpaContractSix = "Cars",
	AutoSpaContractSeven = "Cars",
	EmployeesCars = "Cars",
	WorkTruckDetail = "Trucks",
	TowTruckWash = "Trucks",
	TruckStopWash = "Trucks",
	TruckStopWashWhole = "Trucks",
	ClubPlazaCare = "Outside",
	TownHallCare = "Outside",
	BandstandLawns = "Outside",
	CommunityCenterGrounds = "Outside",
	TrailGrounds = "Outside", -- (Level 16)
	TheGreen = "Outside",
	CenterLobbyWindows = "Inside",
	CenterClassroom = "Inside",
	CenterTestRoom = "Inside",
	CenterOpenHouse = "Inside",
	-- (Levels 18 and 19) Restaurant Row
	RowWindows = "Windows",
	CoffeeTerrace = "Terrace",
	BakeryTerrace = "Terrace",
	PiazzaTerrace = "Terrace",
	GrillTerrace = "Terrace",
	RestaurantRowRound = "Delivery",
	MealsOut = "Delivery",
	RowFrontWalk = "Sweeping",
	RowBackYards = "Outside",
	CoffeeInside = "Dining",
	BakeryInside = "Dining",
	PiazzaInside = "Dining",
	GrillInside = "Dining",
	WillowYardsOneToThree = "Lawn",
	WillowYardsFourToSix = "Lawn",
	WillowYardsSevenToNine = "Lawn",
	OakLaneYards = "Lawn",
	BirchCourtYards = "Lawn",
	CenterFieldNorth = "Lawn", -- (Level 16)
	CenterFieldMiddle = "Lawn",
	CenterFieldSouth = "Lawn",
	LindenCourtyard = "Lawn",
	LindenBeds = "Garden",
	LindenParking = "Outside",
	TownhomeLawn = "Lawn",
	TownhomeGardens = "Garden",
	ProducePutAway = "Forklift",
	ProduceBringOut = "Forklift",
	JunctionCrossDock = "Forklift",
} :: { [string]: string }

MessageTexts.THANKS = {
	Garden = {
		great = {
			"The garden looks wonderful. Thank you for taking such care with it!",
			"Everything in the garden is so neat now. Thank you!",
			"I couldn't stop admiring the flower beds this afternoon. Thank you!",
		},
		good = {
			"Thanks for the work in the garden today.",
			"The garden looks much tidier. Thank you!",
		},
	},
	Lawn = {
		great = {
			"The lawn looks perfect. Thank you!",
			"That's the best the lawn has looked all year. Thanks!",
		},
		good = {
			"Thanks for mowing today. The lawn looks much better.",
			"Thanks for taking care of the lawn.",
		},
	},
	Car = {
		great = {
			"The car is gleaming. Thank you!",
			"My car hasn't looked this clean in ages. Thanks!",
		},
		good = {
			"Thanks for washing the car today.",
			"The car looks much better. Thanks!",
		},
	},
	Dog = {
		great = {
			"Thanks for taking {dog} out. {dog} came home tired and happy!",
			"{dog} had a wonderful walk. Thank you!",
		},
		good = {
			"Thanks for walking {dog} today.",
			"{dog} enjoyed the walk. Thanks!",
		},
	},
	Pack = {
		great = {
			"The dogs came home happy and worn out. Thank you!",
			"Thank you for walking the whole pack. They loved it!",
		},
		good = {
			"Thanks for taking the dogs out today.",
			"The dogs enjoyed their walk. Thanks!",
		},
	},
	-- (Level 16: Julie sees these with the callers' lines)
	Visits = {
		great = {
			"Full bowls and five happy dogs. Thank you!",
			"The dogs were so happy when we got home. Thank you!",
		},
		good = {
			"Thanks for looking in on the dogs today.",
			"The dogs were glad of the company. Thanks!",
		},
	},
	Windows = {
		great = {
			"The windows are sparkling. Thank you!",
			"I can see the street clearly through the windows again. Thanks!",
		},
		good = {
			"Thanks for cleaning the windows.",
			"The windows look much clearer. Thank you!",
		},
	},
	Delivery = {
		great = {
			"Thanks for the quick delivery. Everything arrived just right!",
			"Right on time, and nothing out of place. Thank you!",
		},
		good = {
			"Thanks for getting that delivery taken care of.",
			"Thanks for bringing everything over.",
		},
	},
	Leaves = {
		great = {
			"Not a leaf in sight. Thank you!",
			"The yard looks so clean now. Thanks for clearing the leaves!",
		},
		good = {
			"Thanks for clearing the leaves today.",
			"Thanks for taking care of the leaves.",
		},
	},
	Cleaning = {
		great = {
			"The place is spotless. Thank you so much!",
			"It's lovely to come home to such a clean place. Thank you!",
		},
		good = {
			"Thanks for the cleaning today.",
			"Everything looks much tidier. Thanks!",
		},
	},
	Fence = {
		great = {
			"The fence looks brand new. Thank you!",
			"Such an even coat of paint on the fence. Thank you!",
		},
		good = {
			"Thanks for painting the fence.",
			"The fence looks much better. Thanks!",
		},
	},
	-- (Level 13) the painted parking spaces
	Paint = {
		great = {
			"The parking spaces look brand new. Thank you!",
			"The blue and the white are so crisp now. Thank you!",
		},
		good = {
			"Thanks for painting the parking spaces.",
			"The parking spaces look much better. Thanks!",
		},
	},
	-- (Level 14) the bike lanes, and the round of work vehicles
	BikeLane = {
		great = {
			"The bike lane looks brand new. Thank you!",
			"Such an even green, and the line is perfectly straight. Thank you!",
		},
		good = {
			"Thanks for painting the bike lane.",
			"The bike lane looks much better. Thanks!",
		},
	},
	-- (Levels 18 and 19) Restaurant Row's terraces, and its four insides (Julie, 2027-01-01)
	Terrace = {
		great = {
			"Every table outside is spotless. Thank you!",
			"Our terrace filled up as soon as you'd finished. Thank you!",
		},
		good = {
			"Thanks for wiping the tables down.",
			"The terrace looks much better. Thanks!",
		},
	},
	Dining = {
		great = {
			"The whole place is spotless. Thank you!",
			"Everything shines in here now. Thank you!",
		},
		good = {
			"Thanks for all the cleaning today.",
			"It looks much better in here. Thanks!",
		},
	},
	Forklift = {
		great = {
			"Every pallet is square in its place. That's careful driving. Thank you!",
			"You handle that forklift like you've done it for years. Thank you!",
		},
		good = {
			"Thanks for moving the pallets.",
			"The pallets are where they should be. Thanks!",
		},
	},
	Cars = {
		great = {
			"Every one of those cars is gleaming. Thank you!",
			"People keep telling me how good their cars look. Thank you!",
		},
		good = {
			"Thanks for washing all those cars.",
			"The cars look much better. Thanks!",
		},
	},
	Trucks = {
		great = {
			"I've never seen those trucks shine like that. Thank you!",
			"Those trucks look like they just left the factory. Thanks!",
		},
		good = {
			"Thanks for washing the trucks.",
			"The trucks look a lot better. Thanks!",
		},
	},
	Fleet = {
		great = {
			"Every van and truck is spotless. Thank you!",
			"Every company on the route called to say how good they look. Thank you!",
		},
		good = {
			"Thanks for washing the vans and trucks.",
			"The work vehicles look much better. Thanks!",
		},
	},
	Washing = {
		great = {
			"The paving looks brand new. Thank you!",
			"I'd forgotten what color the paving was! Thanks for the pressure washing.",
		},
		good = {
			"Thanks for the pressure washing today.",
			"Everything looks much cleaner. Thanks!",
		},
	},
	Sweeping = {
		great = {
			"The floor is spotless. Thanks!",
			"Customers have already noticed how clean the floor is. Thank you!",
		},
		good = {
			"Thanks for sweeping up today.",
			"Thanks for taking care of the floor.",
		},
	},
	Cleanup = {
		great = {
			"The grounds look spotless. Thank you for picking up every bit of litter!",
			"It all looks so much better thanks to you!",
		},
		good = {
			"Thanks for tidying up the grounds.",
			"Thanks for helping keep things clean.",
		},
	},
	-- (Level 11) event setup
	Event = {
		great = {
			"Every chair is in its row and the tables look lovely. The guests will be so impressed!",
			"The lawn looks ready for a celebration. Thank you!",
		},
		good = {
			"Thanks for setting everything out for the event.",
			"Thanks for helping us get ready on time.",
		},
	},
	-- (Levels 15 to 18) the parties: no rows of chairs, and not all on a lawn
	Party = {
		great = {
			"Everything looks beautiful, and the guests noticed as soon as they arrived. Thank you!",
			"What a lovely setup, right down to the smallest things. Thank you!",
		},
		good = {
			"Thanks for getting everything ready for the party.",
			"Thanks for your help. The guests had a good time.",
		},
	},
	-- (Level 12) event tear-down and serving
	TearDown = {
		great = {
			"Every chair and table is folded and stacked. The lawn looks like nothing happened!",
			"All packed away and ready for the next event. Thank you!",
		},
		good = {
			"Thanks for packing up after the event.",
			"Thanks for clearing the lawn for us.",
		},
	},
	Serving = {
		great = {
			"The guests loved it, and every table was cleared in no time. Thank you!",
			"Beautifully served. That's exactly how I like it done.",
		},
		good = {
			"Thanks for serving at the reception.",
			"Thanks for your help with the plates.",
		},
	},
	Restrooms = {
		great = {
			"The restrooms sparkle and the floor is spotless. Thank you!",
			"I've never seen those restrooms so clean. Thanks!",
		},
		good = {
			"Thanks for cleaning the restrooms and the floors today.",
			"Thanks for taking care of the place.",
		},
	},
	-- (Level 13) a business's whole inside round, or its outside one
	Inside = {
		great = {
			"The floor, the lot outside, all of it is spotless. Thank you!",
			"One round and the whole place looks new. Thanks!",
		},
		good = {
			"Thanks for all the work here today.",
			"The place looks much better. Thanks!",
		},
	},
	Outside = {
		great = {
			"Everything outside looks brand new. Thank you!",
			"I went out to look, and there isn't a mark on the paving. Thanks!",
		},
		good = {
			"Thanks for all the work outside today.",
			"It looks much cleaner out there. Thanks!",
		},
	},
	Orders = {
		great = {
			"Every order in the right car, and nobody kept waiting. Thank you!",
			"All loaded and on the road in no time. Thanks!",
		},
		good = {
			"Thanks for loading my customers' cars today.",
			"Thanks for getting those orders out to the cars.",
		},
	},
} :: { [string]: { great: { string }, good: { string } } }

-- Added after the line, sometimes, by how well they know the player: New (their first job),
-- Returning (2 to 4), Regular (5 or more).
MessageTexts.RELATION = {
	New = {
		"I'm glad I gave you a call.",
		"I'll definitely be calling you again.",
		"It was lovely to meet you.",
	},
	Returning = {
		"Good to have you back.",
	},
	Regular = {
		"I don't know what I'd do without you.",
		"You're always my first call.",
		"It's always a pleasure working with you.",
	},
} :: { [string]: { string } }

-- A customer's own words for a job they often ask for (used about half the time instead).
MessageTexts.SPECIAL = {
	Henderson = {
		Gardening = { "My garden looks absolutely wonderful! Thank you for taking such good care of it." },
	},
	Alvarez = {
		LawnMowing = { "Great job on the lawn today. Everything looks much better." },
	},
	Davis = {
		-- (the brief's "He ... his" made "She ... her": Mr. Davis's call already calls Pepper she)
		DogWalking = { "Thanks for taking care of Pepper. She certainly enjoyed her walk!" },
	},
	Russo = {
		GroceryDelivery = { "Thanks for getting that delivery taken care of. I appreciate your help." },
		GroceryRoute = { "Every order made it out on time. My customers noticed. Thank you!" },
		MixedRoute = { "You got the whole street's orders delivered. Main Street is lucky to have you!" },
	},
	Harper = {
		ThreadsDelivery = { "Thank you for getting that order out so quickly. My customer was delighted!" },
		ThreadsRoute = { "Every order delivered! My customers were thrilled. Thank you for the whole route." },
	},
	Wilson = {
		HardwareDelivery = { "Delivery's done and the customer's happy. I appreciate reliable help." },
		HardwareRoute = { "All those orders delivered in one trip. That's the kind of help I can count on." },
	},
	Foster = {
		GroundsCleanup = { "The park looks wonderful. Thank you for helping keep it clean!" },
	},
	Collins = {
		CenterGardening = { "The Community Center's flower beds look lovely. Thank you!" },
	},
} :: { [string]: { [string]: { string } } }

----------------------------------------------------------------------------------------------------
-- B. Introductions: once per customer, when the player can first work for them. Not job offers.
----------------------------------------------------------------------------------------------------

MessageTexts.INTROS = {
	Henderson = "Hello! I'm Mrs. Henderson from 16 Oak Ln. Everyone says you're the hard-working new face in Maplewood. It's lovely to meet you.",
	Alvarez = "Hi, I'm Mr. Alvarez at 12 Oak Ln. I take my lawn pretty seriously, and I've heard good things about your work.",
	Priya = "Hi! I'm Ms. Shah, 14 Oak Ln. My neighbors keep recommending you, so I thought I'd say hello.",
	Brooks = "Hello, this is Mr. Brooks at 18 Oak Ln. Good to know there's someone dependable in the neighborhood.",
	Rivera = "Hi! Ms. Rivera at 3 Birch Ct. Sunny and I have seen you around. Welcome to the neighborhood!",
	Nguyen = "Hello, I'm Mr. Nguyen at 5 Birch Ct. I've heard you do careful work. Nice to meet you.",
	Grant = "Good afternoon. I'm Mrs. Grant, 7 Birch Ct. I'm particular about my home, and your name keeps coming up.",
	Kim = "Hi there! Ms. Kim from 9 Birch Ct. A friend told me about you, so I wanted to introduce myself.",
	Morgan = "Hello from Maplewood Apartments 1B! I'm Mrs. Morgan, and Biscuit says hello too.",
	Davis = "Hi, I'm Mr. Davis in 2A at Maplewood Apartments. Pepper and I are glad to have a good neighbor.",
	Reed = "Hi! I'm Ms. Reed in 2B at Maplewood Apartments. It's nice to finally put a name to the friendly neighbor.",
	Russo = "Hello from Maple Market! I'm Mr. Russo. Everybody on Main Street is talking about your work. Come by and say hello!",
	Cooper = "Hey, I'm Mr. Cooper from Spoke & Pedal. Heard you've been all over Maplewood. Stop by the shop sometime.",
	Harper = "Hello! I'm Ms. Harper, the owner of Threads on Main Street. I hear you've been doing some excellent work around Maplewood.",
	Wilson = "Welcome to Hartwell Hardware. It's always good to know someone reliable in the neighborhood.",
	Collins = "Hello! I'm Mr. Collins, director of the Maplewood Community Center. We're always glad to meet people who care about this town.",
	Foster = "Hi there! I'm Mrs. Foster. I look after Maplewood Park, and I've heard you're a great help around town.",
} :: { [string]: string }

-- The button on an introduction, where one helps.
MessageTexts.INTRO_BUTTONS = {
	Russo = { Label = "Directions to Maple Market", Kind = "Directions", Target = "MapleMarket" },
	Cooper = { Label = "Directions to Spoke & Pedal", Kind = "Directions", Target = "SpokeAndPedal" },
	Harper = { Label = "Directions to Threads", Kind = "Directions", Target = "Threads" },
	Wilson = { Label = "Directions to Hartwell Hardware", Kind = "Directions", Target = "Hartwell" },
	Collins = { Label = "Open Community", Kind = "OpenApp", Target = "Community" },
	Foster = { Label = "Directions to the park", Kind = "Directions", Target = "Fountain" },
} :: { [string]: Button }

-- (Level 11, approved 2026-12-19) Westbridge. Mr. Collins's welcome when a player reaches Level 11
-- (Julie's wording), then the introductions in this order, each with Directions to the business
-- (MessageRules.westbridgeDue). `from` introduces `about`; one with `after` waits for the player's
-- first finished job for that customer, or 20 minutes (Messages.FREQUENCY.westbridge), so a missed
-- or declined call never stops a player meeting anyone. Wording from
-- docs/gameplay/LEVEL_11_JOB_INVENTORY.md section 5.
-- (Julie, 2026-12-19 evening) An introduction comes once the player reaches its customers' level
-- (Config/NPCs `levelRequired`): Level 11's customers first, then Level 12's. Mr. Collins's Commons
-- message is two, one for each level, and Mr. Ortiz's no longer asks for a courier.
export type WestbridgeIntro =
	{ from: string, about: { string }, after: string?, text: string, button: Button }

MessageTexts.WESTBRIDGE_WELCOME = {
	id = "WestbridgeWelcome",
	from = "Collins",
	text = "Congratulations! You've built a great reputation here in Maplewood. Businesses across Westbridge are looking for reliable people like you, and I've been putting in a good word. Keep an eye on your phone — new opportunities are coming your way.",
	button = nil :: Button?,
}

local function directions(name: string, target: string): Button
	return { Label = `Directions to {name}`, Kind = "Directions", Target = target }
end

MessageTexts.WESTBRIDGE_INTROS = {
	-- Level 11
	-- (Julie, 2026-12-19 late, L2) Mrs. Bennett first: her documents run is the first Level 11 call
	-- (Config/Calls FIRST_CALL), "almost like a friendly introduction to WestBridge".
	{
		from = "Collins",
		about = { "Bennett" },
		text = "Mrs. Bennett at Town Hall has papers to carry and a lawn to keep. I've told Town Hall you're the one to call.",
		button = directions("Town Hall", "TownHall"),
	},
	{
		from = "Russo",
		about = { "Ortiz" },
		text = "My produce comes from Westbridge Produce, over the bridge. Mr. Ortiz needs someone reliable, and I told them about you.",
		button = directions("Westbridge Produce", "WestbridgeProduce"),
	},
	{
		from = "Wilson",
		about = { "Sawyer" },
		text = "My trade supplier, Sawyer Lumber in Commerce Park, is short-handed. Mr. Sawyer could use you. Want the work?",
		button = directions("Sawyer Lumber", "SawyerLumber"),
	},
	{
		from = "Cooper",
		about = { "Hayes" },
		text = "My parts come through Junction Freight & Parcel. Mr. Hayes is looking for help.",
		button = directions("Junction Freight & Parcel", "JunctionFreight"),
	},
	{
		from = "Ortiz",
		about = { "Becker" },
		after = "Ortiz",
		text = "Harvest Foods next door supplies the same shops we do. I've put your name forward with Mrs. Becker.",
		button = directions("Harvest Foods", "KeystoneFoods"),
	},
	{
		from = "Hayes",
		about = { "Dawson" },
		after = "Hayes",
		text = "Our drivers fuel up at the Westbridge Travel Center. Mr. Dawson wants the forecourt kept clean.",
		button = directions("the Travel Center", "TravelCenter"),
	},
	{
		from = "Priya",
		about = { "Delgado" },
		text = "Precision Auto Spa on Motor Row gives my car its proper clean. Mr. Delgado is hiring help.",
		button = directions("Precision Auto Spa", "AutoSpa"),
	},
	-- (Julie's playtest, 2026-12-20, 494d71c) the Motor Row managers, once the player knows Mr. Delgado
	{
		from = "Delgado",
		about = { "Young", "Quinn", "Ellis", "Jensen", "Turner" },
		after = "Delgado",
		text = "The other companies on Motor Row want their cars kept spotless. I've given your name to Ms. Young, Mr. Quinn, Mr. Ellis, Ms. Jensen and Mr. Turner.",
		button = directions("Economy Motors", "EconomyMotors"),
	},
	-- Level 12
	{
		from = "Harper",
		about = { "Chen" },
		text = "Star Laundry presses my stock. Mrs. Chen could use a reliable hand at the plant.",
		button = directions("Star Laundry", "StarLaundry"),
	},
	{
		from = "Collins",
		about = { "Parker" },
		text = "We're holding an event on the Commons. Ms. Parker at Lakeside Event Rentals could use a hand getting ready.",
		button = directions("Lakeside Event Rentals", "LakesideEventRentals"),
	},
	{
		from = "Chen",
		about = { "Vasquez" },
		after = "Chen",
		text = "We wash Brightwater Linen's tablecloths. Ms. Vasquez could use a hand there.",
		button = directions("Brightwater Linen", "BrightwaterLinen"),
	},
	{
		from = "Parker",
		about = { "Moretti" },
		after = "Parker",
		text = "The Copper Spoon caters our events. Ms. Moretti could use a hand in the kitchen.",
		button = directions("The Copper Spoon", "CopperSpoon"),
	},
	-- Level 13
	{
		from = "Bennett",
		about = { "Tran" },
		text = "Ms. Tran looks after the Commons for the town. The lawns are growing fast, so I passed on your name.",
		button = directions("the Commons", "WestbridgeCommons"),
	},
	{
		from = "Sawyer",
		about = { "Ingram" },
		text = "We supply the driving academy in Commerce Park. Mrs. Ingram runs a tidy ship there and could use your help.",
		button = directions("the T&L Academy", "TransportAcademy"),
	},
	-- Level 18: Restaurant Row's four owners, in one message, as the Motor Row managers (PROPOSED, 2027-01-01: not
	-- among the lines Julie has read yet; nobody gets it before Level 18 opens)
	{
		from = "Moretti",
		about = { "Sterling", "Nakamura", "Romano", "Marshall" },
		text = "Restaurant Row is open on Bridge Square! Ms. Sterling, Ms. Nakamura, Mr. Romano and Mr. Marshall all need good help, so I gave them your name.",
		button = directions("Restaurant Row", "RestaurantRow"),
	},
} :: { WestbridgeIntro }

----------------------------------------------------------------------------------------------------
-- C. Shop news: a real product the player can buy now and doesn't own, from the shop that sells it.
-- No discounts, sales or deadlines.
----------------------------------------------------------------------------------------------------

-- Which shop sells what (Config/Items category), and its owner's lines.
MessageTexts.SHOP_LINES = {
	Hartwell = {
		categories = { "Equipment" },
		lines = {
			"The {item} is in stock at Hartwell Hardware. {summary} Take a look when you're ready to upgrade.",
			"If you're ready for better tools, the {item} is on the shelf at Hartwell. {summary}",
		},
		-- the first item of a range the player can now buy
		range = "Our {tier} equipment range is available at Hartwell Hardware. Take a look when you're ready to upgrade.",
	},
	SpokeAndPedal = {
		categories = { "Vehicle", "VehicleAccessory" },
		lines = {
			"The {item} is in at Spoke & Pedal. {summary} Come take a look!",
		},
	},
	Threads = {
		categories = { "Clothing", "Accessory" },
		lines = {
			"The {item} is on the rack at Threads. I think it would look great on you!",
			"Stop by Threads and take a look at the {item}. I think you'd like it.",
		},
	},
} :: { [string]: { categories: { string }, lines: { string }, range: string? } }

-- A product's own line (instead of the shop's), by item id or by its wear slot ("Feet").
MessageTexts.PRODUCT_LINES = {
	CruiserBicycle = "Thinking about getting around Maplewood a little faster? Come check out our Cruiser Bicycle at Spoke & Pedal.",
	-- (Milestone 7A) Mr. Cooper's cargo news: at level 5 for bike owners, and at level 7 for basket owners
	FrontCargoBasket = "We've got Front Cargo Baskets in at Spoke & Pedal! With one on your bike, the shops can send you out with two orders at a time.",
	RearRackPanniers = "Ready to carry more? Our Rear Rack and Panniers fit behind your saddle and hold two more orders. Stop by Spoke & Pedal!",
	Feet = "Have you seen our running shoes? Stop by Threads when you get a chance!",
} :: { [string]: string }

-- Store news with no product (Maple Market sells nothing in the game yet). Each is sent once.
MessageTexts.STORE_INFO = {
	{
		id = "MarketFruit",
		shop = "MapleMarket",
		text = "Our fruit stand is full of apples, oranges and lemons. Stop by Maple Market on Main Street any time!",
	},
	{
		id = "MarketFamily",
		shop = "MapleMarket",
		text = "Maple Market has been on Main Street for three generations. We're glad you're part of the neighborhood!",
	},
} :: { { id: string, shop: string, text: string } }

----------------------------------------------------------------------------------------------------
-- D. Community: Mr. Collins and Mrs. Foster, about what's really on. A message tied to an event
-- (`event`: Config/Events id) is sent only while the player can join it; `when` narrows it:
-- "NotJoined" (never joined it), "Completed" (has finished it at least once). `repeatSeconds`: may
-- come again after this long (otherwise once). Future events: add an entry here.
----------------------------------------------------------------------------------------------------

export type CommunityMessage = {
	id: string,
	from: string,
	event: string?,
	when: ("NotJoined" | "Completed")?,
	level: number?, -- (Level 15) not before this level
	repeatSeconds: number?,
	texts: { string },
	button: Button?,
}

MessageTexts.COMMUNITY = {
	{
		id = "RunningClubInvite",
		from = "Collins",
		event = "RunningClub",
		when = "NotJoined",
		texts = {
			"The Maplewood Running Club meets at the fountain every hour, on the hour. We'd love to see you there!",
		},
		button = { Label = "Open Community", Kind = "OpenApp", Target = "Community" },
	},
	{
		id = "RunningClubRegular",
		from = "Collins",
		event = "RunningClub",
		when = "Completed",
		texts = {
			"Great to see you at the Running Club! We run every hour from the park fountain, so come back any time.",
		},
		button = { Label = "Open Community", Kind = "OpenApp", Target = "Community" },
	},
	{
		id = "ParkDay",
		from = "Foster",
		repeatSeconds = 4 * 3600,
		texts = {
			"It's a beautiful day to get outside and enjoy Maplewood Park.",
			"The flowers around the park fountain are looking lovely today. Come and see!",
			"If you need a break, Maplewood Park is a lovely place for a stroll.",
		},
		button = { Label = "Directions to the park", Kind = "Directions", Target = "Fountain" },
	},
} :: { CommunityMessage }

-- (Level 15; docs/gameplay/ROWING_PLAN.md section 6) Ms. Tran, once, when rowing opens to the player. MessageService puts it
-- first among the above once rowing is open (Config/Rowing).
MessageTexts.ROWING = {
	id = "RowingOpen",
	from = "Tran",
	level = 15,
	texts = {
		"The row boats are out on Commons Lake! Walk to the end of the deck and take one round the buoys whenever you like. Your first two rows each hour count toward your Fitness, and every row earns rowing points.",
	},
	button = { Label = "Directions to the lake", Kind = "Directions", Target = "LakeDeck" },
} :: CommunityMessage

-- (Milestone 7.5) A career milestone's message (Config/Milestones `message`), sent once. Westbridge is
-- named as something for later, never as a place to go or work now.
export type MilestoneMessage = {
	from: string,
	text: string,
	button: { Label: string, Kind: string, Target: string }?,
}

MessageTexts.MILESTONES = {
	MaplewoodProfessional = {
		from = "Collins",
		text = "Congratulations! You've made quite a name for yourself here in Maplewood. Several local "
			.. "businesses have mentioned your excellent work.\n\nThere are bigger opportunities beyond our "
			.. "neighborhood, and I believe you're ready for the next step.\n\nKeep building your "
			.. "experience. When the time comes, I'd like to introduce you to some opportunities in "
			.. "Westbridge.\n\nYou've earned it.",
		button = { Label = "Open Skills", Kind = "OpenApp", Target = "Skills" },
	},
	-- (Level 14) Mrs. Ingram, once, when the forklift course opens to the player (Config/Training `message`)
	ForkliftCourse = {
		from = "Ingram",
		text = "We're training forklift operators here at the T&L Academy, and I thought of you.\n\nThe course "
			.. "is free and there's no rush: three short parts, on our own warehouse floor. Pass it and you're a "
			.. "Certified Forklift Operator, and Westbridge's warehouses can call you for forklift work.\n\nCome "
			.. "to the enrollment counter any time.",
		button = directions("the T&L Academy", "TransportAcademy"),
	},
} :: { [string]: MilestoneMessage }

return MessageTexts
