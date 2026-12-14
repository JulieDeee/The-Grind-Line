--!strict
-- Maplewood's customers (all fictional). 17 of them, met gradually from level 1 to 9:
--   * 8 homeowners on Oak Ln and Birch Ct (the original customers),
--   * 3 apartment residents in Maplewood Apartments (2A downstairs beside the player's studio 1A,
--     which is never a job site; 1B and 2B upstairs),
--   * 4 business owners on Main St (Maple Market, Spoke & Pedal, Threads, Hartwell Hardware),
--   * 2 community representatives (the Community Center and Maplewood Park).
--
-- `jobs` lists every job type a customer wants. A job only gets offered once it exists in
-- Config/Jobs, the player's level unlocks it, and the customer's property has a site for it
-- (Workspace.Map parts with JobType and Address), so a customer can list jobs that come later.
-- `levelRequired` and `starsRequired` decide when they start calling: level is the main gate,
-- stars stand for reliability. At least one 0-star, level-1 customer must always offer a
-- level-1 job, so a player with no stars always has starter work (tested).
--
-- What they say on a call is built from their `lines` and `needs` (Util/Dialogue): a first-call
-- line, a returning line (they've had work done before) or a regular's line, with:
--   {work} the kind of work ("garden work"; Config/Jobs `work`)
--   {need} what they need done this time (their `needs` for that job)
--   {last} what was done for them last time ("the garden"; Config/Jobs `done`)
--
-- Prepared but not built yet: referrals (`referredBy`), recurring contracts (`recurring`),
-- premium customers (`premium`).

export type Kind = "Homeowner" | "Apartment" | "Business" | "Community"

export type Lines = {
	first: { string },
	returning: { string },
	regular: { string },
}

-- A customer's dog: its name, breed and coat (Config/DogWalks), and size (1 = as modeled).
-- A customer's dog. `nature`: how it walks and idles (Config/DogWalks NATURES).
export type Dog = { name: string, breed: string, coat: string?, size: number?, nature: string? }

export type NPCDef = {
	id: string,
	displayName: string,
	kind: Kind,
	address: string, -- where the job sites are (matches the site parts' Address attribute)
	district: string?, -- (11.7) Config/Districts; nil: the first district, Maplewood
	place: string, -- how the phone describes where they are
	personality: string, -- for writing their lines; not shown in the game
	jobs: { string }, -- job ids they want, in the order they'd ask for them
	levelRequired: number, -- player level before they call
	starsRequired: number, -- reputation stars before they call
	lines: Lines,
	needs: { [string]: { string } }, -- job id -> what they need done (one is picked)
	portrait: string?, -- image asset id (from customers/customer_<name>.png); initials without one
	referredBy: string?, -- future: met through another customer's referral
	recurring: boolean?, -- future: offers a standing weekly job
	premium: boolean?, -- future: pays more, expects more
	dog: Dog?, -- their dog, for dog walking
}

local NPCs: { [string]: NPCDef } = {
	----------------------------------------------------------------------------------------------
	-- Homeowners
	----------------------------------------------------------------------------------------------
	Henderson = {
		id = "Henderson",
		displayName = "Mrs. Henderson",
		portrait = "rbxassetid://104086452240474",
		kind = "Homeowner",
		address = "16 Oak Ln",
		place = "16 Oak Ln",
		personality = "Warm retired schoolteacher, proud of her roses, chatty, the first to give a newcomer a chance.",
		jobs = {
			"Gardening",
			"WindowCleaning",
			"LeafBlowing",
			"GroceryDelivery",
			"LawnMowing",
			"PressureWashing",
		},
		levelRequired = 1,
		starsRequired = 0,
		lines = {
			first = {
				"Hi! I heard you're available for some {work}. {need} Would you be interested in helping me out?",
				"Hello, dear! This is Mrs. Henderson on Oak Lane. Someone told me you do {work}. {need} Could you lend a hand?",
			},
			returning = {
				"Hello again! You did such a wonderful job on {last}. {need} I could use your help again.",
				"Oh good, you picked up! The neighbors keep asking who did {last}. {need}",
			},
			regular = {
				"I'm glad I still have your number. You're always so reliable. {need}",
				"It's Mrs. Henderson, dear. I wouldn't trust anyone else with this. {need}",
			},
		},
		needs = {
			LawnMowing = { "The grass has grown right up over the edge of my rose beds." },
			PressureWashing = { "The front walk has gone green with moss, and I'm afraid I'll slip on it." },
			Gardening = {
				"My garden is getting out of control: weeds everywhere and leaves all over the beds.",
				"The flower beds need weeding and some fresh flowers before my book club comes over.",
			},
			WindowCleaning = { "My front windows are so streaky I can hardly see the street." },
			LeafBlowing = { "The maple out front dropped its leaves all over the lawn and the walk." },
			GroceryDelivery = {
				"My book club is coming over and I'm out of tea and biscuits. Could you pick up my order at Maple Market?",
			},
		},
	},
	Alvarez = {
		id = "Alvarez",
		displayName = "Mr. Alvarez",
		portrait = "rbxassetid://96922297377120",
		kind = "Homeowner",
		address = "12 Oak Ln",
		place = "12 Oak Ln",
		personality = "Busy dad who coaches youth soccer on weekends; friendly, talks fast, always in a hurry.",
		jobs = {
			"LawnMowing",
			"LeafBlowing",
			"DogWalking",
			"FencePainting",
			"GroupDogWalk",
			"Gardening",
			"GroceryDelivery",
			"PressureWashing",
			"HomeCleaning",
		},
		dog = {
			name = "Rocco",
			breed = "BorderCollie",
			coat = "BlackAndWhite",
			size = 1.05,
			nature = "Eager",
		},
		levelRequired = 2,
		starsRequired = 1,
		lines = {
			first = {
				"Hey there! Mrs. Henderson says you do good {work}. {need} Any chance you could help me out today?",
				"Hi, it's Mr. Alvarez from Oak Lane. I hear you do {work}. {need} Interested?",
			},
			returning = {
				"Hey, it's Alvarez again! {last} looked great last time. {need}",
				"Hey! You helped me with {last} before, right? {need} Can you swing by?",
			},
			regular = {
				"Hey, my go-to helper! {need} You know the drill.",
				"Alvarez here. Between soccer practice and work, I'd be lost without you. {need}",
			},
		},
		needs = {
			HomeCleaning = {
				"With the kids and the dog, the living room is a disaster. It needs a real clean.",
			},
			Gardening = { "The flower beds are all weeds. I haven't had a free weekend all season." },
			GroceryDelivery = {
				"Practice runs late tonight and the fridge is empty. Can you grab a few things from Maple Market?",
			},
			PressureWashing = { "The driveway's caked in mud from everybody's soccer cleats." },
			LawnMowing = {
				"My lawn has gotten way too long.",
				"The grass is so tall the kids lost a soccer ball in it.",
			},
			LeafBlowing = { "The leaves are piling up on the lawn and the walk." },
			DogWalking = {
				"Rocco has been cooped up all week and he's bouncing off the walls.",
				"I'm stuck at practice and Rocco needs his walk.",
			},
			GroupDogWalk = {
				"Rocco needs a long walk, and a couple of neighbors asked about their dogs too. Can you take them together?",
			},
			FencePainting = { "My fence is gray and peeling. It needs a fresh coat of paint." },
		},
	},
	Priya = {
		id = "Priya",
		displayName = "Priya Shah",
		portrait = "rbxassetid://123682519627101",
		kind = "Homeowner",
		address = "14 Oak Ln",
		place = "14 Oak Ln",
		personality = "Young architect, precise and polite, notices every detail, loves her car.",
		jobs = { "CarWash", "PressureWashing", "LawnMowing", "Gardening", "GroceryDelivery" },
		levelRequired = 2,
		starsRequired = 1,
		referredBy = "Henderson",
		lines = {
			first = {
				"Hi! Mrs. Henderson gave me your number. She says you do careful {work}. {need}",
				"Hello, this is Priya on Oak Lane. Do you do {work}? {need}",
			},
			returning = {
				"Hi, it's Priya! {last} still looks spotless from last time. {need}",
				"Hello again! I was really happy with {last}. {need}",
			},
			regular = {
				"Hi! You're the only one I call now. {need}",
				"Priya here. I know you'll do it right. {need}",
			},
		},
		needs = {
			LawnMowing = { "The lawn is uneven, and it spoils the look of the whole house." },
			Gardening = { "The beds out front are overgrown. I'd like them neat and freshly planted." },
			GroceryDelivery = {
				"I'm stuck at the office finishing drawings. Could you bring my groceries from Maple Market?",
			},
			CarWash = {
				"My car is covered in dust and pollen. Could you give it a good wash?",
				"I have a client meeting tomorrow and my car is filthy.",
			},
			PressureWashing = { "My driveway has oil stains and moss in the cracks." },
		},
	},
	Brooks = {
		id = "Brooks",
		displayName = "Mr. Brooks",
		portrait = "rbxassetid://94945538947811",
		kind = "Homeowner",
		address = "18 Oak Ln",
		place = "18 Oak Ln",
		personality = "Retired mail carrier with a bad knee; gruff on the phone but kind, likes things tidy.",
		jobs = { "Gardening", "FencePainting", "GroceryDelivery", "LawnMowing", "PressureWashing" },
		levelRequired = 1,
		starsRequired = 0,
		lines = {
			first = {
				"Hi there. This is Mr. Brooks on Oak Lane. I hear you do {work}. {need} My knee won't let me do it anymore.",
				"Hello. I was told you're looking for {work}. {need} Could you come by?",
			},
			returning = {
				"Brooks again. You did a fine job on {last}. {need}",
				"It's Mr. Brooks. {last} still looks good. {need} Same deal as before?",
			},
			regular = {
				"Brooks here. You're the most dependable kid on the block. {need}",
				"It's me again. Wouldn't call anybody else. {need}",
			},
		},
		needs = {
			LawnMowing = { "My knee won't let me push the mower this week, and the grass is getting long." },
			PressureWashing = {
				"The driveway's got oil spots and the walk's gone green. I like things tidy.",
			},
			Gardening = {
				"Weeds have taken over my flower beds.",
				"The beds by the porch are a mess of weeds and dead leaves.",
			},
			FencePainting = { "The fence needs paint before winter, or the wood will rot." },
			GroceryDelivery = {
				"I've got groceries waiting at Maple Market and this knee won't carry them home.",
			},
		},
	},
	Rivera = {
		id = "Rivera",
		displayName = "Ms. Rivera",
		portrait = "rbxassetid://117137531882629",
		kind = "Homeowner",
		address = "3 Birch Ct",
		place = "3 Birch Ct",
		personality = "Cheerful nurse on night shifts, loves bright flowers, apologizes for calling.",
		jobs = {
			"Gardening",
			"WindowCleaning",
			"DogWalking",
			"GroupDogWalk",
			"GroceryDelivery",
			"LawnMowing",
			"PressureWashing",
		},
		dog = { name = "Sunny", breed = "GoldenRetriever", coat = "Golden", size = 0.95, nature = "Playful" },
		levelRequired = 1,
		starsRequired = 0,
		lines = {
			first = {
				"Hello! Sorry to call out of the blue. I heard you do {work}. {need}",
				"Hi! This is Ms. Rivera on Birch Court. A neighbor said you're available for {work}. {need}",
			},
			returning = {
				"Hi, it's Ms. Rivera again! I still smile every time I see {last}. {need}",
				"Hello again! {last} still looks lovely. {need}",
			},
			regular = {
				"It's Ms. Rivera! You always make my week easier. {need}",
				"Hi, it's me again. I knew I could count on you. {need}",
			},
		},
		needs = {
			LawnMowing = { "I've been on nights all week and the lawn got away from me. Sorry!" },
			PressureWashing = { "The front walk and driveway are grimy and slippery. Sorry to ask!" },
			Gardening = {
				"My flower beds could use some love. Are you free to tidy them up?",
				"I work nights and haven't touched the garden in weeks.",
			},
			WindowCleaning = { "The windows facing the street are covered in dust." },
			DogWalking = {
				"I'm heading into a night shift and Sunny hasn't had her walk.",
				"Sunny keeps bringing me her leash and I'm running late.",
			},
			GroupDogWalk = {
				"I'm on nights all week. Could you take Sunny out with some of the other dogs in the neighborhood?",
			},
			GroceryDelivery = {
				"I just got off a night shift and my fridge is empty. My order's at Maple Market. Could you bring it by?",
			},
		},
	},
	Nguyen = {
		id = "Nguyen",
		displayName = "Mr. Nguyen",
		portrait = "rbxassetid://122566470750205",
		kind = "Homeowner",
		address = "5 Birch Ct",
		place = "5 Birch Ct",
		personality = "Engineer, calm and methodical, likes straight mowing lines and a plan.",
		jobs = { "LawnMowing", "PressureWashing", "FencePainting", "Gardening", "GroceryDelivery" },
		levelRequired = 3,
		starsRequired = 1,
		lines = {
			first = {
				"Hello. This is Mr. Nguyen on Birch Court. I'm told you do {work}. {need}",
				"Hi. I'm looking for someone dependable for {work}. {need}",
			},
			returning = {
				"Mr. Nguyen again. {last} was done properly last time. {need}",
				"Hello again. I was pleased with {last}. {need}",
			},
			regular = {
				"Mr. Nguyen here. Same standard as always, please. {need}",
				"Hello. You've never let me down. {need}",
			},
		},
		needs = {
			Gardening = { "The beds need weeding and replanting. I've planned which flowers go where." },
			GroceryDelivery = { "I have a short list from Maple Market, written in the order of the aisles." },
			LawnMowing = {
				"The grass out front is getting tall. Could you give it a mow?",
				"The lawn needs mowing before the weekend.",
			},
			PressureWashing = { "The driveway and the front walk need a proper wash." },
			FencePainting = { "The fence boards have faded. They need a new coat." },
		},
	},
	Grant = {
		id = "Grant",
		displayName = "Mrs. Grant",
		portrait = "rbxassetid://93861707191411",
		kind = "Homeowner",
		address = "7 Birch Ct",
		place = "7 Birch Ct",
		personality = "Grandmother with high standards and a soft heart; calls everyone 'dear'.",
		jobs = {
			"LawnMowing",
			"Gardening",
			"WindowCleaning",
			"FencePainting",
			"GroceryDelivery",
			"PressureWashing",
			"HomeCleaning",
		},
		levelRequired = 4,
		starsRequired = 2,
		lines = {
			first = {
				"Hello, dear! I'm Mrs. Grant on Birch Court. Everyone says you do lovely {work}. {need}",
				"Hello, dear. I'm told you're very reliable with {work}. {need}",
			},
			returning = {
				"Hello again, dear! My grandkids loved {last}. {need}",
				"It's Mrs. Grant, dear. You did {last} beautifully. {need}",
			},
			regular = {
				"Hello, dear! I'm so glad I still have your number. {need}",
				"It's Mrs. Grant. I tell all my friends about you, dear. {need}",
			},
		},
		needs = {
			HomeCleaning = {
				"The family's coming for the holidays, dear, and the living room needs a proper clean.",
			},
			GroceryDelivery = { "The grandkids are coming, dear, and I need a few things from Maple Market." },
			PressureWashing = { "The driveway needs a good wash before the family arrives, dear." },
			LawnMowing = { "The yard needs some work before my grandkids visit." },
			Gardening = { "My flower beds need weeding and new flowers before the family comes." },
			WindowCleaning = { "The windows need a good shine before the holidays." },
			FencePainting = { "The picket fence needs repainting. It's been years." },
		},
	},
	Kim = {
		id = "Kim",
		displayName = "Ms. Kim",
		portrait = "rbxassetid://139600417202565",
		kind = "Homeowner",
		address = "9 Birch Ct",
		place = "9 Birch Ct",
		personality = "Travel blogger, upbeat and casual, always just back from somewhere.",
		jobs = { "CarWash", "LeafBlowing", "PressureWashing", "GroceryDelivery", "LawnMowing", "Gardening" },
		levelRequired = 3,
		starsRequired = 1,
		lines = {
			first = {
				"Hey! I'm Ms. Kim on Birch Court. A friend said you do {work}. {need}",
				"Hi! Do you do {work}? {need}",
			},
			returning = {
				"Hey, it's Kim! {last} looked amazing in my photos. {need}",
				"Hey again! {last} still looks great. {need}",
			},
			regular = {
				"Hey! My favorite helper. {need}",
				"It's Kim, back from another trip! {need}",
			},
		},
		needs = {
			LawnMowing = { "I just got back from a trip and the grass is up to my ankles!" },
			Gardening = { "My flower beds went completely wild while I was away." },
			CarWash = {
				"I just got back from a road trip and my car is a mess. Could you wash it?",
				"My car is covered in bugs and road dust from the trip.",
			},
			LeafBlowing = { "I was away for two weeks and the yard is buried in leaves." },
			PressureWashing = { "The driveway is grimy from all the road trips." },
			GroceryDelivery = {
				"I just flew home and there's nothing in the fridge. I ordered from Maple Market. Could you bring it over?",
			},
		},
	},

	----------------------------------------------------------------------------------------------
	-- Apartment residents (Maplewood Apartments; the player's studio is 1A, 2A is beside it
	-- downstairs, 1B and 2B are upstairs)
	----------------------------------------------------------------------------------------------
	Morgan = {
		id = "Morgan",
		displayName = "Mrs. Morgan",
		portrait = "rbxassetid://76098326920120",
		kind = "Apartment",
		address = "Maplewood Apts 1B",
		place = "Maplewood Apartments, unit 1B",
		personality = "Retired science teacher, gentle and funny, devoted to her old golden retriever Biscuit.",
		jobs = { "DogWalking", "GroceryDelivery", "GroupDogWalk" },
		dog = { name = "Biscuit", breed = "GoldenRetriever", coat = "Cream", size = 0.95, nature = "Calm" },
		levelRequired = 3,
		starsRequired = 1,
		lines = {
			first = {
				"Hello, neighbor! This is Mrs. Morgan upstairs in 1B. I hear you do {work}. {need}",
				"Hi there! I'm Mrs. Morgan from the apartments. Are you available for {work}? {need}",
			},
			returning = {
				"Mrs. Morgan again! Biscuit still talks about {last}. Well, she wags about it. {need}",
				"Hello again, neighbor! You did such a nice job with {last}. {need}",
			},
			regular = {
				"It's Mrs. Morgan. Biscuit hears your name and runs to the door. {need}",
				"Hello, my friend. You're a lifesaver. {need}",
			},
		},
		needs = {
			DogWalking = {
				"Biscuit needs her walk and my back is acting up.",
				"Biscuit is pacing by the door. Could you take her out?",
			},
			GroupDogWalk = {
				"Biscuit loves walking with her friends. Could you take her out with the other dogs around here?",
			},
			GroceryDelivery = { "I need a few groceries from Maple Market and it's a long walk for me." },
		},
	},
	Davis = {
		id = "Davis",
		displayName = "Mr. Davis",
		portrait = "rbxassetid://87318286239391",
		kind = "Apartment",
		address = "Maplewood Apts 2A",
		place = "Maplewood Apartments, unit 2A",
		personality = "Young ER nurse working double shifts; tired, grateful, very direct.",
		jobs = { "DogWalking", "GroceryDelivery", "HouseCleaning", "GroupDogWalk" },
		dog = { name = "Pepper", breed = "BlackLabrador", coat = "Black", nature = "Sniffer" },
		levelRequired = 4,
		starsRequired = 1,
		lines = {
			first = {
				"Hi, Mr. Davis next door in 2A. I'm between shifts and I heard you do {work}. {need}",
				"Hey! Quick call from the hospital. Do you do {work}? {need}",
			},
			returning = {
				"It's Davis. {last} saved me last time. {need}",
				"Hey again! You did {last} so fast. {need}",
			},
			regular = {
				"Davis here, on another double. You're the best. {need}",
				"It's me. I don't know what I'd do without you. {need}",
			},
		},
		needs = {
			DogWalking = { "My dog Pepper has been inside all day. She needs a good walk." },
			GroupDogWalk = {
				"Pepper needs a walk, and the neighbors' dogs do too. Can you take them all at once?",
			},
			GroceryDelivery = {
				"My fridge is empty and I'm stuck at work. Could you bring some groceries by?",
			},
			HouseCleaning = { "My apartment is a disaster after this week. It needs a real clean." },
		},
	},
	Reed = {
		id = "Reed",
		displayName = "Miss Reed",
		portrait = "rbxassetid://125129656749237",
		kind = "Apartment",
		address = "Maplewood Apts 2B",
		place = "Maplewood Apartments, unit 2B",
		personality = "Graphic designer who works from home; warm, chatty, fills her place with plants, bakes for helpers.",
		-- No window cleaning: 2B's windows are all on the second floor, out of reach from the ground.
		jobs = { "HouseCleaning", "GroceryDelivery" },
		levelRequired = 6,
		starsRequired = 2,
		lines = {
			first = {
				"Hi! This is Miss Reed in 2B. A neighbor said you do {work}. {need}",
				"Hello! I got your name for {work}. {need} I'll have cookies ready.",
			},
			returning = {
				"Miss Reed again! {last} came out so nice. {need}",
				"Hi again! I was really happy with {last}. {need}",
			},
			regular = {
				"Hi! I baked banana bread and saved you some. {need}",
				"It's Miss Reed. You're always so thorough. {need}",
			},
		},
		needs = {
			HouseCleaning = { "My apartment needs vacuuming and dusting before my sister visits." },
			GroceryDelivery = {
				"I'm on a deadline and need a few things from Maple Market. My list is short.",
			},
		},
	},

	----------------------------------------------------------------------------------------------
	-- Business owners (Main St)
	----------------------------------------------------------------------------------------------
	Russo = {
		id = "Russo",
		displayName = "Mr. Russo",
		portrait = "rbxassetid://77814317030085",
		kind = "Business",
		address = "Maple Market",
		place = "Maple Market, Main St",
		personality = "Third-generation grocer, loud and cheerful, knows every customer by name.",
		jobs = {
			"WindowCleaning",
			"GroceryDelivery",
			"PressureWashing",
			"LeafBlowing",
			"FloorSweeping",
			"GroceryRoute", -- (Milestone 7A)
			"MixedRoute",
		},
		levelRequired = 4,
		starsRequired = 2,
		lines = {
			first = {
				"Hello! Russo here, from Maple Market. Everybody says you do good {work}. {need}",
				"Hi, this is Mr. Russo at the market. I need help with some {work}. {need}",
			},
			returning = {
				"Russo again! My customers noticed {last}. {need}",
				"Hey, it's Russo! Great work on {last}. {need}",
			},
			regular = {
				"My favorite helper! Russo here. {need} There's a peach in it for you.",
				"It's Russo. You're practically staff now! {need}",
			},
		},
		needs = {
			FloorSweeping = {
				"Customers track mud and sand down the aisles all day. The floor needs a good sweep.",
			},
			WindowCleaning = { "The shop windows are covered in fingerprints and street dust." },
			GroceryDelivery = { "I've got an order to deliver and my driver called in sick." },
			-- (Milestone 7A) delivery routes, on the bike
			GroceryRoute = {
				"I've got a few grocery orders packed and ready. Could your bike take them around the neighborhood?",
			},
			MixedRoute = {
				"All three shops on Main Street have orders going out today. Could you collect them and take them around on your bike?",
			},
			PressureWashing = { "The sidewalk out front is sticky and stained." },
			LeafBlowing = { "Leaves keep blowing up against the produce stands." },
		},
	},
	Cooper = {
		id = "Cooper",
		displayName = "Mr. Cooper",
		portrait = "rbxassetid://100520412300883",
		kind = "Business",
		address = "Spoke & Pedal",
		place = "Spoke & Pedal, Main St",
		personality = "Laid-back bike shop owner and trail rider; relaxed, encouraging.",
		jobs = { "WindowCleaning", "PressureWashing", "LeafBlowing", "FloorSweeping" },
		levelRequired = 5,
		starsRequired = 2,
		lines = {
			first = {
				"Hey! Cooper from Spoke & Pedal. I heard you're the one to call for {work}. {need}",
				"Hey, it's Mr. Cooper at the bike shop. You do {work}, right? {need}",
			},
			returning = {
				"Cooper again! {last} looked sharp. {need}",
				"Hey! {last} still looks great. {need}",
			},
			regular = {
				"Hey, it's Cooper. You're the best on the block. {need}",
				"Cooper here. You know the shop by now. {need}",
			},
		},
		needs = {
			FloorSweeping = { "Bike tires track dirt and grit all over the shop floor." },
			WindowCleaning = { "The display windows are dusty and the bikes don't shine." },
			PressureWashing = { "The bike rack area is caked with mud from the trails." },
			LeafBlowing = { "Leaves are piling up around the bike racks." },
		},
	},
	Harper = {
		id = "Harper",
		displayName = "Miss Harper",
		portrait = "rbxassetid://98753071207666",
		kind = "Business",
		address = "Threads",
		place = "Threads, Main St",
		personality = "Stylish boutique owner, particular about first impressions, generous when pleased.",
		jobs = {
			"WindowCleaning",
			"PressureWashing",
			"LeafBlowing",
			"FloorSweeping",
			"ThreadsDelivery",
			"ThreadsRoute", -- (Milestone 7A)
		},
		levelRequired = 4,
		starsRequired = 2,
		lines = {
			first = {
				"Hello! This is Miss Harper at Threads. I'm told your {work} is excellent. {need}",
				"Hi, Miss Harper from Threads. I need someone careful for {work}. {need}",
			},
			returning = {
				"Miss Harper again. Customers complimented {last}. {need}",
				"Hello again! {last} was just right. {need}",
			},
			regular = {
				"It's Miss Harper. I won't trust anyone else with the shop now. {need}",
				"Hi, it's me! You always make the shop look its best. {need}",
			},
		},
		needs = {
			ThreadsDelivery = {
				"A customer's new outfit is ready, and I can't leave the shop to drop it off.",
			},
			-- (Milestone 7A) a delivery route: several orders at once, on the bike
			ThreadsRoute = {
				"I have several orders ready for customers around Maplewood. Could you take them all on your bike?",
			},
			FloorSweeping = { "Dust and loose threads have built up all over the shop floor." },
			WindowCleaning = { "My display windows must be perfect for the new collection." },
			PressureWashing = { "The entrance and sidewalk need to look spotless." },
			LeafBlowing = { "Leaves keep blowing into my doorway." },
		},
	},
	-- Hartwell Hardware (added 2026-12-11): the store east of Threads that sells Hartwell gear.
	Wilson = {
		id = "Wilson",
		displayName = "Mr. Wilson",
		portrait = "rbxassetid://124819602655831",
		kind = "Business",
		address = "Hartwell Hardware",
		place = "Hartwell Hardware, Main St",
		personality = "Retired contractor who runs the hardware store; patient and practical, likes a job done right.",
		jobs = {
			"WindowCleaning",
			"PressureWashing",
			"LeafBlowing",
			"FloorSweeping",
			"HardwareDelivery",
			"HardwareRoute", -- (Milestone 7A)
		},
		levelRequired = 4,
		starsRequired = 2,
		lines = {
			first = {
				"Hello there. Wilson, from Hartwell Hardware. I hear you do good {work}. {need}",
				"Hi, this is Mr. Wilson at the hardware store. I could use a hand with some {work}. {need}",
			},
			returning = {
				"Wilson again. {last} held up nicely. {need}",
				"Hello again. Folks noticed {last}. {need}",
			},
			regular = {
				"It's Wilson. You work like a pro, so I call you first. {need}",
				"Wilson here. You know how I like it by now. {need}",
			},
		},
		needs = {
			HardwareDelivery = {
				"A customer ordered a toolbox and some paint, and I can't leave the counter.",
			},
			-- (Milestone 7A) a delivery route, on the bike
			HardwareRoute = {
				"I've got several orders boxed up for customers. Could you load them on your bike and get them out?",
			},
			FloorSweeping = { "Sawdust from the key cutter and the lumber is all over my floor." },
			WindowCleaning = { "Sawdust and street grime are all over my display windows." },
			PressureWashing = { "Oil and paint drips have stained the sidewalk out front." },
			LeafBlowing = { "Leaves are blowing in around the mowers out front." },
		},
	},

	----------------------------------------------------------------------------------------------
	-- Community representatives
	----------------------------------------------------------------------------------------------
	Collins = {
		id = "Collins",
		displayName = "Mr. Collins",
		portrait = "rbxassetid://85073530899269",
		kind = "Community",
		address = "Community Center",
		place = "Maplewood Community Center",
		personality = "Community Center director; organized, upbeat, thinks of everyone.",
		jobs = {
			"GroundsGardening",
			"LeafBlowing",
			"WindowCleaning",
			"PressureWashing",
			"GroundsMowing",
			"CenterGardening",
			"FloorSweeping",
			"GroundsCleanup",
		},
		levelRequired = 6,
		starsRequired = 3,
		lines = {
			first = {
				"Hello! This is Mr. Collins at the Community Center. Your name keeps coming up for {work}. {need}",
				"Hi! Mr. Collins, Community Center director. We could use help with {work}. {need}",
			},
			returning = {
				"Mr. Collins again! Everyone loved {last}. {need}",
				"Hello again! The volunteers noticed {last}. {need}",
			},
			regular = {
				"Hi, it's Mr. Collins. The center is lucky to have you. {need}",
				"Hello, friend of the center! {need}",
			},
		},
		needs = {
			FloorSweeping = { "Muddy footprints are all through the lobby after the morning programs." },
			GroundsCleanup = {
				"After last night's event there's litter all over the front lawn and the forecourt.",
			},
			GroundsGardening = { "The two long beds out front need weeding and new flowers." },
			LeafBlowing = { "The front lawn and walks are covered in leaves before our event." },
			WindowCleaning = { "The big front windows need cleaning before the open house." },
			PressureWashing = { "The front steps and forecourt need a good wash." },
			GroundsMowing = { "The front lawn and the side lawn need mowing before the weekend fair." },
			CenterGardening = {
				"All the beds need work: the two out front and the ones along both wings. Weeding, raking and new flowers.",
			},
		},
	},
	Foster = {
		id = "Foster",
		displayName = "Mrs. Foster",
		portrait = "rbxassetid://134675664719486",
		kind = "Community",
		address = "Maplewood Park",
		place = "Maplewood Park",
		personality = "Volunteer who leads the park's friends group; outdoorsy, patient, proud of the park.",
		jobs = { "GroundsGardening", "LeafBlowing", "PressureWashing", "GroundsMowing", "GroundsCleanup" },
		levelRequired = 6,
		starsRequired = 3,
		lines = {
			first = {
				"Hi! Mrs. Foster from the Friends of Maplewood Park. I hear you're great at {work}. {need}",
				"Hello! I look after the park with our volunteers. We need help with {work}. {need}",
			},
			returning = {
				"Mrs. Foster again! Families noticed {last}. {need}",
				"Hello again! The park looked wonderful after {last}. {need}",
			},
			regular = {
				"Hi, it's Mrs. Foster. You're an honorary park volunteer now. {need}",
				"Hello, friend of the park! {need}",
			},
		},
		needs = {
			GroundsGardening = { "The long beds along the main path need weeding and replanting." },
			LeafBlowing = { "The paths are covered in leaves and people are slipping." },
			PressureWashing = { "The plaza and the benches need a good wash." },
			GroundsMowing = { "The lawn inside the loop and out by the sidewalk needs mowing." },
			GroundsCleanup = { "After the weekend there's litter along the paths and round the playground." },
		},
	},
}

return NPCs
