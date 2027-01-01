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
	-- (Level 11) The part of their district their business is in ("CommercePark", "Commons",
	-- "MotorRow", "RestaurantRow"). Nil for Maplewood's customers.
	area: string?,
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
			"FourDogWalk",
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
				"Hey, it's Mr. Alvarez again! {last} looked great last time. {need}",
				"Hey! You helped me with {last} before, right? {need} Can you swing by?",
			},
			regular = {
				"Hey, my go-to helper! {need} You know the drill.",
				"Mr. Alvarez here. Between soccer practice and work, I'd be lost without you. {need}",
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
			FourDogWalk = {
				"All four neighborhood dogs could use a real outing. Rocco's ready by the front walk. Can you take the whole gang?",
			},
			FencePainting = { "My fence is gray and peeling. It needs a fresh coat of paint." },
		},
	},
	Priya = {
		id = "Priya",
		displayName = "Ms. Shah",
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
				"Hello, this is Ms. Shah on Oak Lane. Do you do {work}? {need}",
			},
			returning = {
				"Hi, it's Ms. Shah! {last} still looks spotless from last time. {need}",
				"Hello again! I was really happy with {last}. {need}",
			},
			regular = {
				"Hi! You're the only one I call now. {need}",
				"Ms. Shah here. I know you'll do it right. {need}",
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
				"Mr. Brooks again. You did a fine job on {last}. {need}",
				"It's Mr. Brooks. {last} still looks good. {need} Same deal as before?",
			},
			regular = {
				"Mr. Brooks here. You're the most dependable kid on the block. {need}",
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
			"FourDogWalk",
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
				"Hello again! {last} came out lovely. {need}",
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
			FourDogWalk = {
				"Sunny and her three friends are all home today. Could you take the four of them round their favorite places?",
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
				"Hey, it's Ms. Kim! {last} looked amazing in my photos. {need}",
				"Hey again! You did great with {last}. {need}",
			},
			regular = {
				"Hey! My favorite helper. {need}",
				"It's Ms. Kim, back from another trip! {need}",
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
		jobs = { "DogWalking", "GroceryDelivery", "GroupDogWalk", "FourDogWalk" },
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
			FourDogWalk = {
				"Biscuit would love a good long outing with her three friends, and a stop at all their favorite spots.",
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
		jobs = { "DogWalking", "GroceryDelivery", "HouseCleaning", "GroupDogWalk", "FourDogWalk" },
		dog = { name = "Pepper", breed = "BlackLabrador", coat = "Black", nature = "Sniffer" },
		levelRequired = 4,
		starsRequired = 1,
		lines = {
			first = {
				"Hi, Mr. Davis next door in 2A. I'm between shifts and I heard you do {work}. {need}",
				"Hey! Quick call from the hospital. Do you do {work}? {need}",
			},
			returning = {
				"It's Mr. Davis. {last} saved me last time. {need}",
				"Hey again! You did {last} so fast. {need}",
			},
			regular = {
				"Mr. Davis here, on another double. You're the best. {need}",
				"It's me. I don't know what I'd do without you. {need}",
			},
		},
		needs = {
			DogWalking = { "My dog Pepper has been inside all day. She needs a good walk." },
			GroupDogWalk = {
				"Pepper needs a walk, and the neighbors' dogs do too. Can you take them all at once?",
			},
			FourDogWalk = {
				"Double shift again. Four dogs need a proper outing, Pepper too. Can you handle all of them?",
			},
			GroceryDelivery = {
				"My fridge is empty and I'm stuck at work. Could you bring some groceries by?",
			},
			HouseCleaning = { "My apartment is a disaster after this week. It needs a real clean." },
		},
	},
	Reed = {
		id = "Reed",
		displayName = "Ms. Reed",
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
				"Hi! This is Ms. Reed in 2B. A neighbor said you do {work}. {need}",
				"Hello! I got your name for {work}. {need} I'll have cookies ready.",
			},
			returning = {
				"Ms. Reed again! {last} came out so nice. {need}",
				"Hi again! I was really happy with {last}. {need}",
			},
			regular = {
				"Hi! I baked banana bread and saved you some. {need}",
				"It's Ms. Reed. You're always so thorough. {need}",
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
				"Hello! Mr. Russo here, from Maple Market. Everybody says you do good {work}. {need}",
				"Hi, this is Mr. Russo at the market. I need help with some {work}. {need}",
			},
			returning = {
				"Mr. Russo again! My customers noticed {last}. {need}",
				"Hey, it's Mr. Russo! Great work on {last}. {need}",
			},
			regular = {
				"My favorite helper! Mr. Russo here. {need} There's a peach in it for you.",
				"It's Mr. Russo. You're practically staff now! {need}",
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
				"Hey! Mr. Cooper from Spoke & Pedal. I heard you're the one to call for {work}. {need}",
				"Hey, it's Mr. Cooper at the bike shop. You do {work}, right? {need}",
			},
			returning = {
				"Mr. Cooper again! {last} looked sharp. {need}",
				"Hey! You did great with {last}. {need}",
			},
			regular = {
				"Hey, it's Mr. Cooper. You're the best on the block. {need}",
				"Mr. Cooper here. You know the shop by now. {need}",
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
		displayName = "Ms. Harper",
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
				"Hello! This is Ms. Harper at Threads. I'm told you're excellent at {work}. {need}",
				"Hi, Ms. Harper from Threads. I need someone careful for {work}. {need}",
			},
			returning = {
				"Ms. Harper again. Customers complimented {last}. {need}",
				"Hello again! You got {last} just right. {need}",
			},
			regular = {
				"It's Ms. Harper. I won't trust anyone else with the shop now. {need}",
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
				"Hello there. Mr. Wilson, from Hartwell Hardware. I hear you do good {work}. {need}",
				"Hi, this is Mr. Wilson at the hardware store. I could use a hand with some {work}. {need}",
			},
			returning = {
				"Mr. Wilson again. {last} held up nicely. {need}",
				"Hello again. Folks noticed {last}. {need}",
			},
			regular = {
				"It's Mr. Wilson. You work like a pro, so I call you first. {need}",
				"Mr. Wilson here. You know how I like it by now. {need}",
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
			"CommunityCenterGrounds", -- (Level 15)
			"CenterLobbyWindows",
			"CenterClassroom", -- (Levels 16, 17 and 18)
			"CenterTestRoom",
			"CenterOpenHouse",
			-- (Level 15) Maplewood's eight front yards, a whole property (Config/Properties)
			"OakLaneYards",
			"BirchCourtYards",
			-- (Level 16) and the field, another
			"CenterFieldNorth",
			"CenterFieldMiddle",
			"CenterFieldSouth",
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
			-- (Level 15)
			CenterLobbyWindows = {
				"Classes are over, and it shows! Desks and chairs to wipe, a lobby to sweep, and eight windows to wash.",
			},
			-- (Levels 16 to 18)
			CenterClassroom = {
				"There's a class tonight! The classroom needs a wipe and a sweep, and the bricks out front a good wash.",
			},
			CenterTestRoom = {
				"Tomorrow is test day! The test room needs a wipe and a sweep, and there are leaves and litter out front.",
			},
			CenterOpenHouse = {
				"Our open house is this weekend! I'd like the classroom, lobby, front windows and the bricks outside all spotless.",
			},
			CommunityCenterGrounds = {
				"The craft fair is this weekend! Both lawns to mow, four beds to weed and plant, and leaves and litter to clear.",
			},
			OakLaneYards = {
				"The neighbors want both streets looking their best. Could you take all eight front yards?",
			},
			BirchCourtYards = {
				"The neighbors want both streets looking their best. Could you take all eight front yards?",
			},
			-- (Level 16; for Julie to read, docs/gameplay/LEVEL_16_PLAN.md section 4)
			CenterFieldNorth = {
				"The field beside the center has grown up to my knees! It's a big one, so mow it in three parts, whenever suits you.",
			},
			CenterFieldMiddle = {
				"The field beside the center has grown up to my knees! It's a big one, so mow it in three parts, whenever suits you.",
			},
			CenterFieldSouth = {
				"The field beside the center has grown up to my knees! It's a big one, so mow it in three parts, whenever suits you.",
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
		jobs = {
			"GroundsGardening",
			"LeafBlowing",
			"PressureWashing",
			"GroundsMowing",
			"GroundsCleanup",
			"TheGreen", -- (Level 16)
		},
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
			TheGreen = {
				"The green at the end of Main Street is getting long! Clear the leaves, mow it all, and pick up the footpath's litter.",
			},
		},
	},
	----------------------------------------------------------------------------------------------
	-- (Level 11) Westbridge: one contact for each business (docs/gameplay/LEVEL_11_JOB_INVENTORY.md
	-- section 4; names and roles approved 2026-12-19, two renamed to Julie's existing characters).
	-- (Julie, 2026-12-19) A customer is only ever "Mr.", "Mrs." or "Ms." and their surname: never a
	-- first name, never the surname alone, in their name or in anyone's lines.
	-- They call from Level 11, once introduced (MessageTexts.WESTBRIDGE_INTROS), with no stars
	-- needed beyond the player's Maplewood record. The portraits are Julie's new set, uploaded
	-- 2026-12-19 (docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md). No bodies in the town yet
	-- (Config/Residents).
	----------------------------------------------------------------------------------------------
	Ortiz = {
		id = "Ortiz",
		displayName = "Mr. Ortiz",
		portrait = "rbxassetid://136379213647585",
		kind = "Business",
		address = "Westbridge Produce",
		district = "Westbridge",
		area = "CommercePark",
		place = "Westbridge Produce, Commerce Park",
		personality = "Warehouse manager at Westbridge Produce; an early riser, brisk and fair, proud of fresh produce.",
		jobs = {
			"FrontageLeaves",
			"MarketRestock",
			"ProduceRackSweep",
			"ProduceForecourtWash",
			-- (Wave A, checkpoint 2)
			"ProduceStagingSweep",
			"ProduceWindows",
			"ProduceLotCleanup",
			"ProduceRound", -- (Level 12, Julie's decision 6)
			"ProduceApronWashNorth", -- (the last 14 of Level 11)
			"ProduceApronWashSouth",
			"CarTrunkOrders", -- (Level 12, Julie 2026-12-24)
			"ProduceInside", -- (Level 13)
			"ProduceGrounds",
			"ProducePutAway", -- (Level 14, by forklift)
			"ProduceBringOut",
			"RestaurantRowRound", -- (Level 18)
		},
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Morning! Mr. Ortiz, Westbridge Produce. Mr. Russo says you're the one for {work}. {need}",
				"Hi, this is Mr. Ortiz at Westbridge Produce. I need help with {work}. {need}",
			},
			returning = {
				"Mr. Ortiz again. You were right on time with {last}. {need}",
				"Good to hear you're free! After {last}, you're my first call. {need}",
			},
			regular = {
				"It's Mr. Ortiz. The trucks are in and I need you. {need}",
				"Morning, partner! Fresh stock waits for no one. {need}",
			},
		},
		needs = {
			MarketRestock = {
				"Maple Market's morning boxes are packed and waiting at our pickup counter.",
				"Mr. Russo is low on tomatoes and greens. The boxes are at our counter.",
			},
			FrontageLeaves = {
				"The front walk and the forecourt are covered in leaves before the buyers come.",
			},
			-- (Wave A, checkpoint 1) approved by Julie, 2026-12-20
			ProduceRackSweep = { "The racked aisles in the warehouse are dusty, and the pickers start soon." },
			ProduceForecourtWash = {
				"The forecourt pavers are stained from the delivery carts. They need a proper wash.",
			},
			-- (Wave A, checkpoint 2)
			ProduceStagingSweep = {
				"Staging and the pickup hall are a mess of wrap and dust after the morning loads.",
			},
			ProduceWindows = { "The front windows are filmed with dust from the trucks. Buyers notice." },
			ProduceLotCleanup = { "The west lot is full of litter, and the buyers park there." },
			-- (Level 12, Julie's decision 6)
			ProduceRound = {
				"Three orders are packed at our counter: The Copper Spoon, Maple Market and the Community Center.",
			},
			-- (the last 14 of Level 11)
			ProduceApronWashNorth = {
				"The north half of the dock apron is slick with crate water and diesel.",
			},
			ProduceApronWashSouth = { "The dock apron's south half is stained from the reefer trucks." },
			CarTrunkOrders = {
				"Five customers are parked in our west lot, and their orders are packed at the counter.",
				"The west lot is full of customers waiting for their boxes. Each order goes in its own car.",
			},
			-- (Level 13)
			ProduceInside = {
				"The racked aisles are dusty, the front windows are filmed over and there's litter all round the west lot.",
				"Buyers walk the aisles today. Sweep up, do the front windows, then the west lot's litter.",
			},
			ProduceGrounds = {
				"The forecourt's under leaves, and the pavers are stained underneath.",
			},
			-- (Level 14, by forklift)
			ProducePutAway = {
				"This morning's delivery is still at docks 1 and 2. Four pallets need to go in the racks.",
				"The apples and greens came in early. All four pallets need putting away by forklift.",
			},
			ProduceBringOut = {
				"Four orders have to come down from the racks to docks 2 and 3 before the trucks get here.",
				"The trucks are due, and the orders are still in the racks. Can you bring them to the docks?",
			},
			-- (Level 18; PROPOSED, 2027-01-01: not among the lines Julie has read yet)
			RestaurantRowRound = {
				"Restaurant Row's order is ready: produce for the coffee shop and the bakery, and clean linens for the Piazza Kitchen and the grill.",
			},
		},
	},
	Becker = {
		id = "Becker",
		displayName = "Mrs. Becker",
		portrait = "rbxassetid://111928550106367",
		kind = "Business",
		address = "Harvest Foods", -- (Keystone Foods until 2026-12-19)
		district = "Westbridge",
		area = "CommercePark",
		place = "Harvest Foods, Commerce Park",
		personality = "Operations manager at Harvest Foods; organised and exacting, with a dry sense of humour.",
		jobs = {
			"StorefrontWindows",
			"DryGoodsRun",
			"KitchenSupply",
			"HarvestAisleSweep",
			"HarvestStripLeaves",
			-- (Wave A, checkpoint 2)
			"HarvestCrossAisleSweep",
			"HarvestServiceWash",
			"HarvestLotCleanup",
			"HarvestApronWashNorth", -- (the last 14 of Level 11)
			"HarvestApronWashSouth",
			"HarvestInside", -- (Level 13)
			"HarvestGrounds",
			"PartyFood", -- (Level 18)
		},
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Mrs. Becker, Harvest Foods. Mr. Ortiz vouches for you, so let's see about {work}. {need}",
				"Hello, this is Mrs. Becker at Harvest Foods. I have {work} for you. {need}",
			},
			returning = {
				"Mrs. Becker. {last} went exactly to schedule, which almost never happens. {need}",
				"You again, and I'm glad. You did a fine job on {last}. {need}",
			},
			regular = {
				"Mrs. Becker here. You're on my list of people who get things right. {need}",
				"It's Mrs. Becker. I'll keep this short, because you'll be quick. {need}",
			},
		},
		needs = {
			DryGoodsRun = {
				"Maple Market's order of flour, rice and canned goods is at our will-call counter.",
			},
			KitchenSupply = { "The Copper Spoon next door needs their kitchen order before the lunch rush." },
			-- (Wave A, checkpoint 1) approved by Julie, 2026-12-20
			HarvestAisleSweep = {
				"The pick aisles in our warehouse need sweeping before the evening orders.",
			},
			HarvestStripLeaves = { "The side strip by the bike pad is covered in maple leaves again." },
			StorefrontWindows = {
				"The office windows out front are streaked, and we have buyers visiting today.",
			},
			-- (Wave A, checkpoint 2)
			HarvestCrossAisleSweep = {
				"The cross aisle and the front office are covered in wrap and grit. Inspectors come today.",
			},
			HarvestServiceWash = { "The service strip out back is grimy round the bins and the condensers." },
			HarvestLotCleanup = { "Our west lot has litter in every stall again." },
			-- (the last 14 of Level 11)
			HarvestApronWashNorth = { "Our dock apron's north half is filthy from the delivery trucks." },
			HarvestApronWashSouth = {
				"The south half of the dock apron needs a wash before the next delivery.",
			},
			-- (Level 13)
			HarvestInside = {
				"The cross aisle, the front office, its windows and the west lot all need doing before the buyers come.",
				"Head office visits tomorrow. The floors, the office windows and the west lot have to be right.",
			},
			PartyFood = {
				"There's a party today, and its food is boxed at our will-call counter. Two loads, and every tray set out on the tables.",
			},
			HarvestGrounds = {
				"Leaves all down the side strip, and the dock apron is black from the trucks.",
			},
		},
	},
	Moretti = { -- (was Ms. Laurent until 2026-12-19: one of Julie's existing characters)
		id = "Moretti",
		displayName = "Ms. Moretti",
		portrait = "rbxassetid://71059082753638",
		kind = "Business",
		address = "The Copper Spoon",
		district = "Westbridge",
		area = "CommercePark",
		place = "The Copper Spoon, Commerce Park",
		personality = "Head chef at The Copper Spoon; warm, particular about presentation, always busy.",
		jobs = {
			"CateringDrop",
			"EventServing", -- (Level 12, Julie 2026-12-21)
			"CopperSpoonSweep", -- (Level 12's inside jobs, 2026-12-24)
			"CopperSpoonInside", -- (Level 13)
			"CopperSpoonGrounds",
			"HerbGardenCare",
			"TheCake", -- (Level 17)
		},
		levelRequired = 12, -- (Julie, 2026-12-19 evening: Level 12's commercial work)
		starsRequired = 0,
		lines = {
			first = {
				"Hello! Ms. Moretti, head chef at The Copper Spoon. Ms. Parker says you're careful with {work}. {need}",
				"Hi, this is Ms. Moretti at The Copper Spoon. I need help with {work}. {need}",
			},
			returning = {
				"Ms. Moretti again! I was delighted with {last}. {need}",
				"It's me again. After {last}, you're the only one I trust around my kitchen. {need}",
			},
			regular = {
				"Ms. Moretti here, a little out of breath as usual. {need}",
				"My favourite pair of hands! {need}",
			},
		},
		needs = {
			CateringDrop = {
				"The trays for today's event are covered and ready at our kitchen door.",
				"An afternoon reception needs its trays. Carry them level, please!",
			},
			EventServing = {
				"There's a reception on the Commons. The trays are at our kitchen door, and every table needs plates.",
			},
			CopperSpoonSweep = {
				"The kitchen floor is covered in flour and peelings, and the windows are steamed and streaky.",
			},
			-- (Level 13)
			CopperSpoonInside = {
				"We have a full book tonight. The kitchen floor, the windows and the west lot all have to shine.",
			},
			TheCake = {
				"There's a cake going out today, and cupcakes with it! Take the cake first, then come back to our kitchen for the cupcakes.",
			},
			HerbGardenCare = {
				"I cook with what grows outside my door! The herb beds need weeding, there are gaps to plant, and everything is thirsty.",
			},
			CopperSpoonGrounds = {
				"Guests dine outside today, and the terrace is under leaves. The van court needs a good wash too.",
			},
		},
	},
	Sawyer = {
		id = "Sawyer",
		displayName = "Mr. Sawyer",
		portrait = "rbxassetid://109451657438329",
		kind = "Business",
		address = "Sawyer Lumber",
		district = "Westbridge",
		area = "CommercePark",
		place = "Sawyer Lumber & Building Supply, Commerce Park",
		personality = "Owner of Sawyer Lumber & Building Supply; a straight-talking tradesman, generous with advice.",
		jobs = {
			"YardCleanup",
			"HartwellRestock",
			"SawyerForecourtLeaves",
			-- (Wave A, checkpoint 2)
			"SawyerCarParkWashNorth",
			"SawyerCarParkWashSouth",
			"SawyerCarParkCleanup",
			"SawyerStaffLotCleanup",
			"SawyerStoreSweep", -- (checkpoint 3, Wave A #10)
			"SawyerApronWash", -- (the last 14 of Level 11)
			"SawyerInside", -- (Level 13)
			"SawyerGrounds",
			"SawyerParkingPainting",
		},
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Mr. Sawyer, of Sawyer Lumber. Mr. Wilson at Hartwell says you're good for {work}. {need}",
				"Hi, Mr. Sawyer here, Sawyer Lumber. I could use a hand with {work}. {need}",
			},
			returning = {
				"Mr. Sawyer again. {last} was good, honest work. {need}",
				"Back for more? Good. {last} was done right. {need}",
			},
			regular = {
				"It's Mr. Sawyer. Measure twice, cut once, and call you first. {need}",
				"Mr. Sawyer here. Got a job with your name on it. {need}",
			},
		},
		needs = {
			HartwellRestock = { "Hartwell Hardware's restock is boxed up at our checkout." },
			YardCleanup = { "The yard is full of offcuts and scrap after a big week. It needs picking up." },
			-- (Wave A, checkpoint 1) approved by Julie, 2026-12-20
			SawyerForecourtLeaves = {
				"The forecourt out front is buried in leaves, and contractors are pulling in.",
			},
			-- (Wave A, checkpoint 2)
			SawyerCarParkWashNorth = {
				"Oil and mud all over the north half of the car park. It needs washing.",
			},
			SawyerCarParkWashSouth = { "The south half of the car park is stained from the trucks." },
			SawyerCarParkCleanup = { "Customers drop wrappers and cups all over the car park." },
			SawyerStoreSweep = {
				"Sawdust and grit are all through the store and the warehouse. It needs a sweep.",
			},
			SawyerStaffLotCleanup = {
				"The outdoor yard and the staff lot are littered with strapping and cups.",
			},
			SawyerApronWash = { "The dock apron is caked in mud and sawdust from the trucks." }, -- (the last 14 of Level 11)
			-- (Level 13)
			SawyerInside = {
				"Sawdust all through the store, offcuts the length of the yard lane, and mud on the dock apron.",
			},
			SawyerGrounds = {
				"The forecourt's buried in leaves, and the car park is caked in mud.",
			},
			SawyerParkingPainting = {
				"Our two accessible spaces have worn down to bare grey. They need fresh blue, white symbols and the stripes beside them.",
			},
		},
	},
	Chen = {
		id = "Chen",
		displayName = "Mrs. Chen",
		portrait = "rbxassetid://73481481813686",
		kind = "Business",
		address = "Star Laundry",
		district = "Westbridge",
		area = "CommercePark",
		place = "Star Laundry, Commerce Park",
		personality = "Manager at Star Laundry; calm and precise, nothing leaves the plant creased.",
		jobs = {
			"CollectionRoute", -- (Level 12, Julie 2026-12-21)
			"GarmentCollection", -- (moves to Level 13 with Level 12's new jobs, Config/Calls MOVED_UP)
			"StarLaundrySweep", -- (Level 12's inside jobs, 2026-12-24)
			"WillowYardOne", -- (Julie, 2026-12-24: "Yes, use them") Mrs. Chen's own home
			"StarLaundryInside", -- (Level 13)
			"StarLaundryGrounds",
			"WillowYardDriveOne",
			"StarLaundryYards", -- (Level 14)
			"CollectionRouteFour",
			"WillowYardFenceOne",
			"NeighborhoodDogWalk", -- (dog walks, Level 13)
			"BigNeighborhoodWalk", -- (Level 15)
		},
		dog = { name = "Pearl", breed = "GoldenRetriever", coat = "Cream", nature = "Calm" },
		levelRequired = 12, -- (Julie, 2026-12-19 evening: Level 12's commercial work)
		starsRequired = 0,
		lines = {
			first = {
				"Hello, this is Mrs. Chen at Star Laundry. Ms. Harper recommends you for {work}. {need}",
				"Mrs. Chen, Star Laundry. I have {work} for you. {need}",
			},
			returning = {
				"Mrs. Chen again. I was very pleased with {last}. {need}",
				"Hello again. You handled {last} with care. {need}",
			},
			regular = {
				"Mrs. Chen here. I know the plant is in good hands with you. {need}",
				"It's Mrs. Chen. Another job for you, if you have time. {need}",
			},
		},
		needs = {
			GarmentCollection = {
				"Threads has garments bagged for pressing. Please bring them to our counter.",
			},
			CollectionRoute = {
				"Threads, the Community Center and Brightwater Linen each have a bag for us. Please collect them all.",
			},
			StarLaundrySweep = {
				"The plant floor is covered in lint, and the windows are cloudy from the steam.",
			},
			WillowYardOne = {
				"This one is at my own home. The front lawn has grown out, and the flower beds are full of weeds.",
			},
			-- (Level 13)
			StarLaundryInside = {
				"Lint all over the plant floor, cloudy windows, and litter in the east lot. Please see to all three.",
			},
			StarLaundryGrounds = {
				"The front lawn needs mowing, and the dock apron is streaked with grease from the trucks.",
			},
			WillowYardDriveOne = {
				"My own home needs you again. The lawn, the flower beds, and the driveway, which is quite stained.",
			},
			-- (Level 14)
			StarLaundryYards = {
				"The front lawn, the dock apron and the transfer yard, please. The vans have left grease from one end to the other.",
			},
			CollectionRouteFour = {
				"Four bags today. Threads, the Community Center, Brightwater Linen, and the Auto Spa's used towels. Please collect them all.",
			},
			NeighborhoodDogWalk = {
				"Pearl is waiting at my front walk. Ms. Vasquez and Mr. Ellis would like their dogs walked with her, if you please.",
			},
			BigNeighborhoodWalk = {
				"Four dogs today, if you please. Pearl, Rusty and Duke, and Ms. Young's Skip at Linden Court Apartments.",
			},
			WillowYardFenceOne = {
				"My own home, if you would. The lawn, the flower beds, the driveway, and the back fence, which has gone grey.",
			},
		},
	},
	Vasquez = { -- (was Ms. Sullivan until 2026-12-19: one of Julie's existing characters)
		id = "Vasquez",
		displayName = "Ms. Vasquez",
		portrait = "rbxassetid://114465086556244",
		kind = "Business",
		address = "Brightwater Linen",
		district = "Westbridge",
		area = "CommercePark",
		place = "Brightwater Linen, Commerce Park",
		personality = "Dispatch lead at Brightwater Linen; friendly and quick, always on the move.",
		jobs = {
			"LinenRound", -- (Level 12, Julie's decision 6)
			"LinenDelivery", -- (moves to Level 13 with Level 12's new jobs, Config/Calls MOVED_UP)
			"BrightwaterSweep", -- (Level 12's inside jobs, 2026-12-24)
			"WillowYardTwo", -- (Julie, 2026-12-24: "Yes, use them") Ms. Vasquez's own home
			"BrightwaterInside", -- (Level 13)
			"BrightwaterGrounds",
			"WillowYardDriveTwo",
			"BrightwaterYards", -- (Level 14)
			"LinenRoundFour",
			"WillowYardFenceTwo",
			"NeighborhoodDogWalk", -- (dog walks, Level 13)
			"BigNeighborhoodWalk", -- (Level 15)
			"PartyLinens", -- (Level 16)
		},
		dog = { name = "Rusty", breed = "GoldenRetriever", coat = "Red", nature = "Playful" },
		levelRequired = 12, -- (Julie, 2026-12-19 evening: Level 12's commercial work)
		starsRequired = 0,
		lines = {
			first = {
				"Hi! Ms. Vasquez, dispatch at Brightwater Linen. Mrs. Chen says you're great at {work}. {need}",
				"Hey there, Ms. Vasquez from Brightwater Linen! We need help with {work}. {need}",
			},
			returning = {
				"Ms. Vasquez again! You were so quick with {last}. {need}",
				"Hi again! After {last}, you're officially on my dispatch board. {need}",
			},
			regular = {
				"It's Ms. Vasquez, on the run as always! {need}",
				"Hey, it's Ms. Vasquez. Got a minute? {need}",
			},
		},
		needs = {
			LinenDelivery = {
				"Fresh tablecloths and towels are folded at our counter for an event today.",
				"A linen order is waiting at our counter, clean and pressed.",
			},
			PartyLinens = {
				"There's a party on the Commons, and the tables are still bare! The cloths and napkins are folded at our counter.",
			},
			LinenRound = {
				"Three linen orders are bagged at our counter: The Copper Spoon, Town Hall and the Community Center.",
			},
			BrightwaterSweep = {
				"There's lint all down the rack aisles, and you can hardly see through the front windows.",
			},
			WillowYardTwo = {
				"I'm never home long enough to look after my yard! The lawn needs mowing, and the front beds need new flowers.",
			},
			-- (Level 13)
			BrightwaterInside = {
				"The rack aisles are full of lint, the windows are filmy, and there's litter from the east lot round to the back!",
			},
			BrightwaterGrounds = {
				"The front plaza is covered in leaves, and the dock apron is black from the vans!",
			},
			WillowYardDriveTwo = {
				"My yard has got away from me again! The lawn, the front beds and the driveway all need you.",
			},
			-- (Level 14)
			BrightwaterYards = {
				"Leaves all over the plaza, and the dock and the van lane are black! Can you do all three before the vans are back?",
			},
			LinenRoundFour = {
				"Four linen orders are bagged at our counter: The Copper Spoon, Town Hall, the Community Center, and clean towels for the Auto Spa.",
			},
			NeighborhoodDogWalk = {
				"Rusty has been home alone all day and needs to run about! Mrs. Chen's and Mr. Ellis's dogs are going too. Can you take all three?",
			},
			BigNeighborhoodWalk = {
				"Rusty has a new friend! Skip, Ms. Young's border collie, is coming with Pearl and Duke. Can you take all four?",
			},
			WillowYardFenceTwo = {
				"I'm hardly ever home, and it shows! The lawn, front beds and driveway, and paint for the back fence.",
			},
		},
	},
	Parker = {
		id = "Parker",
		displayName = "Ms. Parker",
		portrait = "rbxassetid://102089332060133",
		kind = "Business",
		address = "Lakeside Event Rentals",
		district = "Westbridge",
		area = "CommercePark",
		place = "Lakeside Event Rentals, Commerce Park",
		personality = "Event planner at Lakeside Event Rentals; cheerful and energetic, full of ideas.",
		jobs = {
			"LakesideSweep", -- (Level 12's inside jobs, 2026-12-24)
			"EventTearDown", -- (Level 12, Julie's decision 6)
			"LakesideInside", -- (Level 13)
			"LakesideGrounds",
			"LakesideYards", -- (Level 14)
			"EventSetup", -- (12 until Julie's job moves, 2026-12-29)
			"WeddingSetup", -- (Level 16)
			"TentParty", -- (Level 18)
		},
		levelRequired = 12, -- (Julie, 2026-12-19 evening: Level 12's commercial work)
		starsRequired = 0,
		lines = {
			first = {
				"Hi! I'm Ms. Parker from Lakeside Event Rentals. Mr. Collins says you're a star at {work}. {need}",
				"Hello! Ms. Parker, event planner at Lakeside. I need help with {work}. {need}",
			},
			returning = {
				"Ms. Parker again! Everyone loved {last}. {need}",
				"It's me! After {last}, I have so many ideas for you. {need}",
			},
			regular = {
				"Ms. Parker here, with another idea! {need}",
				"Hi, it's Ms. Parker. You make my events look easy. {need}",
			},
		},
		needs = {
			EventSetup = {
				"There's an event on the Commons. The chairs and tables need setting out on the lawn.",
			},
			WeddingSetup = {
				"A wedding, on the field beside the Community Center! The arch and the couple's table first, then six tables, chairs and flowers.",
			},
			TentParty = {
				"The big white tent is up by the bandstand! Now it needs its dance floor, ten high tables and thirty chairs.",
			},
			EventTearDown = {
				"The event on the Commons is over. Every chair and table needs folding and stacking.",
			},
			LakesideSweep = {
				"We're loading for a big party, and the warehouse floor and the showroom windows are a mess!",
			},
			-- (Level 13)
			LakesideInside = {
				"Three parties went out today! The warehouse, the showroom windows and the yard all need tidying up.",
			},
			LakesideGrounds = {
				"Brides are coming to see the tents! The lawns need mowing, and the dock apron needs a wash.",
			},
			-- (Level 14)
			LakesideYards = {
				"It's wedding season! The lawns need mowing, and the dock apron and the vans' apron both need a good wash.",
			},
		},
	},
	Hayes = {
		id = "Hayes",
		displayName = "Mr. Hayes",
		portrait = "rbxassetid://73813278289023",
		kind = "Business",
		address = "Junction Freight & Parcel",
		district = "Westbridge",
		area = "CommercePark",
		place = "Junction Freight & Parcel, Commerce Park",
		personality = "Hub supervisor at Junction Freight & Parcel; steady and practical, runs to the minute.",
		jobs = {
			"WarehouseSweep",
			"ShopParcels",
			"JunctionForecourtLeaves",
			"MotorRowParcelRound", -- (Level 11, combined jobs: the bicycle deliveries' rounds)
			"WestParcelRound",
			"JunctionOfficeWindows", -- (Wave A, checkpoint 2)
			"ParcelRound", -- (Level 12, Julie's decision 6)
			"JunctionApronWash", -- (the last 14 of Level 11)
			"JunctionRearLaneCleanup",
			"JunctionTruckCourtCleanup",
			"JunctionInside", -- (Level 13)
			"JunctionGrounds",
			"JunctionCrossDock", -- (Level 14, by forklift)
		},
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Mr. Hayes, Junction Freight & Parcel. Mr. Cooper says you're reliable with {work}. {need}",
				"Mr. Hayes here, at the Junction hub. I need someone for {work}. {need}",
			},
			returning = {
				"Mr. Hayes again. You were on the minute with {last}. {need}",
				"Mr. Hayes. {last} kept the whole hub on schedule. {need}",
			},
			regular = {
				"Mr. Hayes. Right on time, as always, I hope. {need}",
				"It's Mr. Hayes. The hub runs better with you. {need}",
			},
		},
		needs = {
			ShopParcels = { "Spoke & Pedal's parts parcels are at our pickup window." },
			WarehouseSweep = { "The sort floor's walkways are dusty and covered in packing scraps." },
			-- (Wave A, checkpoint 1) approved by Julie, 2026-12-20
			JunctionForecourtLeaves = { "The forecourt by the parcel lockers is full of leaves again." },
			-- (Level 11, combined jobs: the bicycle deliveries' rounds)
			MotorRowParcelRound = {
				"Parcels for Economy Motors and Premier are at our parcel counter, and Sawyer Lumber has a box for Westbridge Auto Service.",
			},
			WestParcelRound = {
				"Town Hall's parcel and Lakeside's supplies are at our parcel counter, and Sawyer Lumber has the Academy's box.",
			},
			-- (Wave A, checkpoint 2)
			JunctionOfficeWindows = {
				"The office's glass is grimy all the way round the corner, and the drivers' window too.",
			},
			-- (Level 12, Julie's decision 6)
			ParcelRound = {
				"Three Main Street shops have parcels at our pickup window. They go out together.",
			},
			-- (the last 14 of Level 11)
			JunctionApronWash = { "The truck well at the docks is black with oil and tyre marks." },
			JunctionRearLaneCleanup = { "The rear lane is strewn with strapping and cups from the drivers." },
			JunctionTruckCourtCleanup = {
				"The truck court is littered with wrap and cups. It needs clearing.",
			},
			-- (Level 13)
			JunctionInside = {
				"The sort floor needs a sweep, the office glass a wash, and the truck court is littered with wrap.",
				"One round before the evening trucks: the sort floor, the office windows, then the truck court.",
			},
			JunctionGrounds = {
				"Leaves by the parcel lockers, and the truck well is black with oil and tyre marks.",
			},
			-- (Level 14, by forklift)
			JunctionCrossDock = {
				"New freight in Receiving goes up in the racks, and two pallets come down for docks 3 and 4.",
				"I'm short a forklift operator. One pallet goes up, and two come down for the outbound docks.",
			},
		},
	},
	Bennett = {
		id = "Bennett",
		displayName = "Mrs. Bennett",
		portrait = "rbxassetid://115632929263425",
		kind = "Community",
		address = "Westbridge Town Hall",
		district = "Westbridge",
		area = "Commons",
		place = "Westbridge Town Hall, the Commons",
		personality = "The town clerk at Westbridge Town Hall; courteous and careful, knows everyone in town.",
		jobs = {
			"TownHallDocuments",
			"TownHallLawn",
			"TownHallSweep",
			"TownHallForecourtLeaves",
			"TownHallPorticoWash", -- (Wave A, checkpoint 2; its front windows, decision 8)
			"TownHallInside", -- (Level 13)
			"TownHallGrounds",
			"CommerceBikeLanePainting", -- (Level 14)
			"GatewayBikeLanePainting",
			"MarketBikeLanePainting", -- (Level 16)
			"NorthAvenueBikeLanePainting", -- (Level 18)
			"LakeDogWalk", -- (dog walks, Level 11)
			"TownHallCare", -- (Level 15)
			"WelcomeSignGarden", -- (Level 14)
			"GardenParty", -- (Level 13)
		},
		-- (the oldest of the dogs; comes to work at Town Hall)
		dog = { name = "Maggie", breed = "GoldenRetriever", coat = "Golden", nature = "Calm" },
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Good afternoon, this is Mrs. Bennett, the town clerk. Mr. Collins speaks highly of your work. {need}",
				"Hello, Mrs. Bennett at Westbridge Town Hall. I'd be grateful for help with {work}. {need}",
			},
			returning = {
				"Mrs. Bennett again. You handled {last} beautifully. {need}",
				"Hello again. The mayor noticed {last}. {need}",
			},
			regular = {
				"Mrs. Bennett here. Everyone at Town Hall knows your name now. {need}",
				"Good day, it's Mrs. Bennett. {need}",
			},
		},
		needs = {
			-- (combined jobs) her notices and the Academy's documents on the same round
			TownHallDocuments = {
				"The new notices go to the Community Center, its papers for the council come back to our reception, and the Academy's documents go out too.",
			},
			TownHallLawn = { "The Town Hall lawn needs mowing before the weekend ceremony." },
			-- (Wave A, checkpoint 1) approved by Julie, 2026-12-20
			WelcomeSignGarden = {
				"Visitors see our welcome sign first. It needs new flowers and water, and the four beds at the bridge need weeding.",
			},
			TownHallSweep = { "The lobby and the municipal hall need a sweep before the doors open." },
			TownHallForecourtLeaves = {
				"Leaves have blown all over the brick forecourt, and visitors are due.",
			},
			-- (Wave A, checkpoint 2)
			TownHallPorticoWash = {
				"The portico, the ramp and the forecourt bricks are grimy, and the front windows are streaked. There's a ceremony soon.",
			},
			-- (Level 13)
			TownHallInside = {
				"The council meets today. The floor needs a sweep, the front windows a wash, and the forecourt has litter.",
			},
			TownHallGrounds = {
				"There's a ceremony on the steps. The forecourt needs its leaves cleared, then the portico a good wash.",
			},
			-- (Level 15)
			TownHallCare = {
				"The mayor wants us at our best. The lawn, the forecourt's leaves, and every ground-floor window, please.",
			},
			GardenParty = {
				"We're giving a garden party under the trees on our lawn. Ten high tables, flowers on each, and sixteen chairs in the shade, please.",
			},
			LakeDogWalk = {
				"Maggie comes to work with me, and she's waited patiently all morning. Would you walk her round the lake, with Ms. Tran's Scout?",
			},
			-- (Level 14)
			CommerceBikeLanePainting = {
				"The council has approved fresh paint for the bike lane on Commerce Way. The green first, then the white line at its edge.",
			},
			GatewayBikeLanePainting = {
				"The bike lane on Gateway Drive, right in front of Town Hall, has worn quite grey. It needs fresh green and a new white line.",
			},
			-- (Levels 16 and 18; for Julie to read, docs/gameplay/CALLERS_LINES_FOR_JULIE_2026-12-31.md)
			MarketBikeLanePainting = {
				"Market Street's bike lane has gone dark with grime. Would you wash it first, and then give it a fresh coat of green?",
			},
			NorthAvenueBikeLanePainting = {
				"North Avenue's bike lane has worn grey, and it's our longest yet. The council would like it green from end to end.",
			},
		},
	},
	Dawson = {
		id = "Dawson",
		displayName = "Mr. Dawson",
		portrait = "rbxassetid://108141066703651",
		kind = "Business",
		address = "Westbridge Travel Center",
		district = "Westbridge",
		area = "MotorRow",
		place = "Westbridge Travel Center, Motor Row",
		personality = "Manager of the Westbridge Travel Center; easygoing, a former long-haul driver.",
		jobs = {
			"ForecourtWash",
			-- (checkpoint 3)
			"TravelCenterShopSweep",
			"TravelCenterWindows",
			"TravelCenterLawn",
			"DieselLaneWashD1", -- (the last 14 of Level 11)
			"DieselLaneWashD2",
			"TruckParkingCleanupA",
			"TruckParkingCleanupB",
			"TruckStopCleaning", -- (Level 12, Julie 2026-12-24)
			"TravelCenterInside", -- (Level 14)
			"TravelCenterGrounds",
			"TruckStopWash", -- (Level 17)
			"TruckStopWashWhole", -- (Level 18)
		},
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Hey there, Mr. Dawson at the Travel Center. Mr. Hayes says you're good at {work}. {need}",
				"Howdy, Mr. Dawson here, Westbridge Travel Center. Could use a hand with {work}. {need}",
			},
			returning = {
				"Mr. Dawson again. {last} looked better than new. {need}",
				"Hey, it's Mr. Dawson. The drivers noticed {last}. {need}",
			},
			regular = {
				"Mr. Dawson here. Twenty years on the road, and nobody cleans like you. {need}",
				"It's Mr. Dawson. Pull in when you can. {need}",
			},
		},
		needs = {
			ForecourtWash = { "The forecourt by the pumps is stained with oil and tyre marks." },
			-- (checkpoint 3)
			TravelCenterShopSweep = {
				"The shop floor is tracked with grit from every driver who stops in, and leaves are piling up on the drivers' walk.",
			},
			TravelCenterWindows = { "The store windows are filmed with road haze, and drivers can't see in." },
			TravelCenterLawn = {
				"The corner lawn by Gateway Drive is overgrown and covered in pine needles, and it's the first thing drivers see.",
			},
			-- (the last 14 of Level 11)
			DieselLaneWashD1 = {
				"Fuel spills have stained diesel lane D1. The other lane stays open for the trucks.",
			},
			DieselLaneWashD2 = { "Diesel lane D2 is slick with spilled fuel. The other lane stays open." },
			TruckParkingCleanupA = { "The truck parking's west bays are littered with cups and wrappers." },
			TruckParkingCleanupB = { "Drivers have left litter all over the truck parking's east bays." },
			TruckStopCleaning = {
				"There's toilet paper all over both restrooms and the sinks are filthy. The store and the lounge need a sweep too.",
				"A bus came through this morning, and you should see the restrooms. The store floor's no better.",
			},
			-- (Level 13)
			TravelCenterInside = {
				"Two buses came through. The restrooms, the store, the lounge and the front windows all need you.",
				"Paper all over the restrooms, grit all over the store, and nobody can see in through the windows.",
			},
			TravelCenterGrounds = {
				"The forecourt's stained with oil again, and the west side of the truck parking is full of cups and wrappers.",
			},
			-- (Levels 17 and 18)
			TruckStopWash = {
				"Three drivers are sleeping off a long haul, and their cabs are caked in road dust. Let's have them shining when they wake up.",
			},
			TruckStopWashWhole = {
				"Three big rigs, and this time I want the whole length done. The cabs and the trailers, all the way back.",
			},
		},
	},
	Delgado = {
		id = "Delgado",
		displayName = "Mr. Delgado",
		portrait = "rbxassetid://120743905155581",
		kind = "Business",
		address = "Precision Auto Spa",
		district = "Westbridge",
		area = "MotorRow",
		place = "Precision Auto Spa, Motor Row",
		personality = "Owner of Precision Auto Spa; a perfectionist about cars, quick to praise good work.",
		-- (Julie's playtest, 2026-12-20, 8d27bf1) and the companies' cars the Spa was hired for
		jobs = {
			"ExteriorDetail",
			"ContractDetail",
			"SpaWindows", -- (decision 8; checkpoint 3's bays sweep its last step)
			"SpaPayLaneWash", -- (the last 14 of Level 11, released 2026-12-23)
			"SpaVacuumBayWash",
			"SpaInside", -- (Level 13)
			"FleetWashRoute", -- (Level 14)
			"FleetWashRouteSix", -- (Level 15)
			"AutoSpaContractFive", -- (Level 17)
			"AutoSpaContractSix", -- (Level 18)
			"AutoSpaContractSeven", -- (Level 19)
		},
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Mr. Delgado, Precision Auto Spa. Ms. Shah says you're careful with {work}. {need}",
				"Hello, this is Mr. Delgado at Precision Auto Spa. I need a hand with {work}. {need}",
			},
			returning = {
				"Mr. Delgado again. {last} was flawless. {need}",
				"Mr. Delgado. {last}? Beautiful work. {need}",
			},
			regular = {
				"It's Mr. Delgado. Only you get my best customers' cars. {need}",
				"Mr. Delgado here. The cars are waiting, and they deserve you. {need}",
			},
		},
		needs = {
			-- (section 3) the Spa's cars in turn, not always the one in bay 1
			ExteriorDetail = {
				"Customers' cars are waiting at the Spa for a wash, rinse and polish.",
				"The Spa's busy today, and these cars need a wash, rinse and polish.",
			},
			ContractDetail = {
				"The companies on Motor Row hired the Spa, and their cars need detailing on their lots.",
				"A contract job: cars on the other lots need a wash, rinse and polish.",
			},
			-- (checkpoint 3, combined jobs)
			SpaWindows = {
				"The Spa's windows have to shine the way the cars do, and the detailing bays need a sweep.",
			},
			-- (the last 14 of Level 11)
			SpaPayLaneWash = {
				"The pay lanes are streaked with grime, and every customer drives through them.",
			},
			SpaVacuumBayWash = {
				"The vacuum bays are covered in tyre marks and grit, and the birch bed by them is full of leaves.",
			},
			-- (Level 13)
			SpaInside = {
				"The detailing bays need a sweep, the windows have to shine, and people drop litter in the pay lanes.",
			},
			-- (Level 14)
			FleetWashRoute = {
				"Commerce Park hired the Spa for its work vehicles. Five vans and trucks, each where it's parked. Soap, rinse, polish, then on to the next.",
			},
			-- (Level 15)
			FleetWashRouteSix = {
				"Commerce Park wants us back, and there are six now. The five vans and trucks, and Junction's 18-wheeler at its dock. Soap, rinse, polish.",
			},
			-- (Levels 17 to 19)
			AutoSpaContractFive = {
				"Five of my customers want their cars washed where they're parked, all over the city. Soap, rinse, polish, then on to the next.",
				"I have five cars for you today, none of them at the Spa. Wash, rinse and polish each one where it stands.",
			},
			AutoSpaContractSix = {
				"Six customers this time, and six cars parked around the city. Soap, rinse, polish, then on to the next.",
				"There are six cars waiting, and not one of them is at the Spa. Each gets a wash, rinse and polish where it stands.",
			},
			AutoSpaContractSeven = {
				"Seven cars today. Everybody wants the Spa to come to them. Soap, rinse, polish, then on to the next.",
				"My biggest round yet: seven cars, parked all over the city. Take the same care with the last as with the first.",
			},
		},
	},
	-- (Julie's playtest, 2026-12-20, 494d71c) The Motor Row managers: each has the cars on their own
	-- lot detailed (Jobs.LotDetail, Config/Detailing). Their portraits are approved and uploaded
	-- (docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md, Part 1).
	Young = {
		id = "Young",
		displayName = "Ms. Young",
		portrait = "rbxassetid://82442032755975",
		kind = "Business",
		address = "Economy Motors",
		district = "Westbridge",
		area = "MotorRow",
		place = "Economy Motors, Motor Row",
		personality = "Sales manager at Economy Motors; upbeat and energetic, always closing a deal, keen to keep the lot looking its best.",
		jobs = { "LotDetail", "EconomyInside", "EconomyCare", "DealershipGardens", "DogVisits" },
		-- (Level 15; lives at Linden Court Apartments. Walked with Mrs. Chen's and Ms. Vasquez's, who call about it)
		dog = { name = "Skip", breed = "BorderCollie", coat = "BlackAndWhite", nature = "Eager" },
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Hi! Ms. Young at Economy Motors. Mr. Delgado says you're the one for {work}. {need}",
				"Ms. Young here, Economy Motors! Could you help with {work}? {need}",
			},
			returning = {
				"Ms. Young again! Buyers keep asking who did {last}. {need}",
				"It's Ms. Young. {last} helped us close two deals. {need}",
			},
			regular = {
				"Ms. Young here, my favourite detailer! {need}",
				"It's Ms. Young. Another busy day on the lot. {need}",
			},
		},
		needs = {
			LotDetail = {
				"We've got buyers coming at noon, and the cars on the lot need detailing.",
				"Some cars on the lot are dusty from the road. They need a wash, rinse and polish.",
			},
			-- (Level 13)
			DealershipGardens = {
				"First impressions sell cars! Our front beds need weeding, new flowers and water, and Premier next door wants theirs done too.",
			},
			EconomyInside = {
				"We've got buyers at noon! The floor needs a sweep, the windows are all fingerprints, and the west row has litter.",
			},
			-- (Level 14)
			EconomyCare = {
				"Big sale this weekend! The floor, the windows, the west row, and tyre marks all down the aisle.",
			},
			-- (Level 16)
			DogVisits = {
				"Skip's at home all day, and so are four friends of his! Let each one out, fill the bowls, and throw the ball a bit.",
			},
		},
	},
	Quinn = {
		id = "Quinn",
		displayName = "Mr. Quinn",
		portrait = "rbxassetid://109447044813972",
		kind = "Business",
		address = "Premier Automotive",
		district = "Westbridge",
		area = "MotorRow",
		place = "Premier Automotive, Motor Row",
		personality = "General manager of Premier Automotive; polished, courteous and quietly exacting about presentation.",
		jobs = { "ShowroomDetail", "PremierInside", "PremierCare", "NewCarNight" },
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Good afternoon. Mr. Quinn, Premier Automotive. Mr. Delgado recommends you for {work}. {need}",
				"Mr. Quinn at Premier Automotive. I'd appreciate your help with {work}. {need}",
			},
			returning = {
				"Mr. Quinn again. {last} was immaculate. Thank you. {need}",
				"Mr. Quinn. Our clients noticed {last}. {need}",
			},
			regular = {
				"Mr. Quinn here. Only your work will do for our showroom. {need}",
				"Mr. Quinn. There's a handover this afternoon, and everything must be perfect. {need}",
			},
		},
		needs = {
			ShowroomDetail = {
				"Our cars on show must be spotless before this afternoon's handover.",
				"The display cars need a careful wash, rinse and polish.",
			},
			-- (Level 13)
			PremierInside = {
				"The showroom must be spotless for a handover. Maple leaves lie by our sign, and litter between the cars.",
			},
			-- (Level 14)
			-- (Level 17)
			NewCarNight = {
				"We show our new car to our best clients tonight. High tables round it, champagne glasses, and eight chairs. The car itself is ready.",
			},
			PremierCare = {
				"We unveil a new model today. The showroom, leaves, litter and plaza, if you please.",
			},
		},
	},
	Ellis = {
		id = "Ellis",
		displayName = "Mr. Ellis",
		portrait = "rbxassetid://134633640979494",
		kind = "Business",
		address = "Westbridge Auto Service",
		district = "Westbridge",
		area = "MotorRow",
		place = "Westbridge Auto Service, Motor Row",
		personality = "Service manager at Westbridge Auto Service; old-school and friendly, knows every regular by their car, chatty and never hurried.",
		jobs = { "ServiceDetail", "AutoServiceInside", "AutoServiceCare", "DogVisits" },
		-- (walked with Mrs. Chen's and Ms. Vasquez's, who call about it)
		dog = { name = "Duke", breed = "BlackLabrador", coat = "Black", nature = "Sniffer" },
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Morning! Mr. Ellis, Westbridge Auto Service. Mr. Delgado says you're handy with {work}. {need}",
				"Mr. Ellis here, Westbridge Auto Service. Got time for {work}? {need}",
			},
			returning = {
				"Mr. Ellis again! My regulars are still talking about {last}. {need}",
				"It's Mr. Ellis. {last} was a fine job. {need}",
			},
			regular = {
				"Mr. Ellis here. The coffee's on when you get here. {need}",
				"It's Mr. Ellis. You know the drill by now. {need}",
			},
		},
		needs = {
			ServiceDetail = {
				"Some customers' cars are ready to go home, and they should go home clean.",
				"The cars waiting in the yard could use a proper wash before their owners collect them.",
			},
			-- (Level 13)
			AutoServiceInside = {
				"The hall could do with a proper sweep, the windows are due a wash, and the rear lot's full of litter.",
			},
			-- (Level 14)
			AutoServiceCare = {
				"No rush, but it's a long list: hall, windows, rear lot, and the oil on the apron.",
			},
			-- (Level 16)
			DogVisits = {
				"Five of us are at work till late, and our dogs are at home. Let each one out, fill the two bowls, and throw the ball.",
			},
		},
	},
	Jensen = {
		id = "Jensen",
		displayName = "Ms. Jensen",
		portrait = "rbxassetid://71035559657058",
		kind = "Business",
		address = "Motor Row Collision & Recovery",
		district = "Westbridge",
		area = "MotorRow",
		place = "Motor Row Collision & Recovery",
		personality = "Shop manager at Motor Row Collision & Recovery; calm under pressure, runs the tow dispatch and the paint booth, precise and quick.",
		jobs = { "CollectionDetail", "CollisionInside", "CollisionCare", "CommerceWayBeds", "TowTruckWash" },
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Ms. Jensen, Motor Row Collision & Recovery. Mr. Delgado gave me your name for {work}. {need}",
				"Ms. Jensen at Collision & Recovery. Can you take on {work}? {need}",
			},
			returning = {
				"Ms. Jensen again. {last} was exactly right. {need}",
				"It's Ms. Jensen. Good work on {last}. {need}",
			},
			regular = {
				"Ms. Jensen here. A tow's due in soon, so let's be quick. {need}",
				"It's Ms. Jensen. I know I can count on you. {need}",
			},
		},
		needs = {
			CollectionDetail = {
				"Some repaired cars go home today and need a wash, rinse and polish first.",
				"The yard's full, and the cars that are done need cleaning before they're collected.",
			},
			-- (Level 13)
			CommerceWayBeds = {
				"Weed and water the front beds, ours and Auto Service's next door. Then blow the leaves from under the birches out back.",
			},
			CollisionInside = {
				"Sanding dust in the body shop, dirty reception windows, litter in both lots. Stay out of the paint booth.",
			},
			-- (Level 14)
			CollisionCare = {
				"The body shop, the reception's windows, both lots, then the apron. Not the paint booth.",
			},
			-- (Level 17)
			TowTruckWash = {
				"Both tow trucks were out all night, and they look it. Wash those two first, then two of the cars in the yard.",
			},
		},
	},
	Turner = {
		id = "Turner",
		displayName = "Mr. Turner",
		portrait = "rbxassetid://90733150110668",
		kind = "Business",
		address = "Westbridge Commercial Motors",
		district = "Westbridge",
		area = "MotorRow",
		place = "Westbridge Commercial Motors, Motor Row",
		personality = "General manager of Westbridge Commercial Motors; a former fleet mechanic who knows trucks inside out, practical and plain-spoken.",
		jobs = { "FleetDetail", "CommercialMotorsInside", "CommercialMotorsCare", "WorkTruckDetail" },
		levelRequired = 11,
		starsRequired = 0,
		lines = {
			first = {
				"Mr. Turner, Westbridge Commercial Motors. Mr. Delgado says you're good with {work}. {need}",
				"Mr. Turner here, Commercial Motors. I could use a hand with {work}. {need}",
			},
			returning = {
				"Mr. Turner again. {last} came up nicely. {need}",
				"It's Mr. Turner. My buyers liked {last}. {need}",
			},
			regular = {
				"Mr. Turner here. Same as last time, if you don't mind. {need}",
				"It's Mr. Turner. Nobody else touches my lot. {need}",
			},
		},
		needs = {
			FleetDetail = {
				"The vehicles on show are dusty, and a fleet buyer is coming by.",
				"The vehicles on the lot need a wash, rinse and polish before the weekend.",
			},
			-- (Level 13)
			CommercialMotorsInside = {
				"The showroom floor is a mess, the corner windows need washing, and there's litter along the display row.",
			},
			-- (Level 14)
			CommercialMotorsCare = {
				"The showroom, the windows and the display row. Then get the diesel off that apron.",
			},
			-- (Level 17)
			WorkTruckDetail = {
				"The big ones this time. Two box trucks, the day cab and the utility truck. Wash, rinse and polish, all the way round.",
			},
		},
	},

	-- (Level 13) Westbridge's parks and the T&L Academy: Julie approved both and their portraits
	-- (docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md, 2026-12-19). They call once Level 13 is on.
	Tran = {
		id = "Tran",
		displayName = "Ms. Tran",
		portrait = "rbxassetid://123314749734912",
		kind = "Community",
		address = "Westbridge Commons",
		district = "Westbridge",
		area = "Commons",
		place = "Westbridge Commons",
		personality = "Westbridge's parks supervisor; cheerful and outdoorsy, proud of the Commons.",
		jobs = {
			"EventLawnSouthwest",
			"EventLawnSoutheast",
			"SouthGreen",
			"EventLawnWest", -- (Level 14)
			"EventLawnEast",
			"SouthGreenLake",
			"LakeDogWalk", -- (dog walks: from Level 13, when players meet her)
			"ClubPlazaCare", -- (Level 13)
			"BandstandLawns", -- (Level 15)
			"TrailGrounds", -- (Level 16)
			"CommonsFlowerBeds", -- (Levels 13 and 14, the gardens)
			"CreekTrailLeaves",
			"BoulevardBikeLanePainting", -- (Level 19)
		},
		-- (comes to work on the Commons)
		dog = { name = "Scout", breed = "BlackLabrador", coat = "Black", nature = "Eager" },
		levelRequired = 13,
		starsRequired = 0,
		lines = {
			first = {
				"Hi! Ms. Tran, I look after Westbridge's parks. Mrs. Bennett says you're good with {work}. {need}",
				"Ms. Tran here, from the parks department! Could you help the Commons with {work}? {need}",
			},
			returning = {
				"Ms. Tran again! Everyone's enjoying {last}. {need}",
				"It's Ms. Tran. {last} looked lovely all week. {need}",
			},
			regular = {
				"Ms. Tran here, out on the Commons! {need}",
				"It's Ms. Tran. The Commons wouldn't look like this without you. {need}",
			},
		},
		needs = {
			EventLawnSouthwest = {
				"The event lawn took a beating at the weekend. The southwest corner needs a mow, and there's litter on its path.",
			},
			CommonsFlowerBeds = {
				"The flower beds by the lake, the bandstand and Town Hall's walk are full of weeds, and it hasn't rained all week.",
			},
			CreekTrailLeaves = {
				"The creek trail's buried in leaves east of the bridge! Clear it, pick up the litter, and water the flowers there.",
			},
			EventLawnSoutheast = {
				"The event lawn's southeast corner is getting long, and the picnickers left litter on the path.",
			},
			SouthGreen = {
				"The green between the lake and the bike path needs a mow, and the lake path could use a litter pickup.",
			},
			-- (Level 14)
			EventLawnWest = {
				"There's a concert at the weekend! The whole west side of the event lawn needs a mow, and its path needs a litter pickup.",
			},
			EventLawnEast = {
				"The east side of the event lawn has shot up after the rain! It needs a mow, and there's litter all along its path.",
			},
			LakeDogWalk = {
				"It's a perfect day for a walk! Scout is by the club plaza, and Maggie's at Town Hall. Could you take them both round the lake?",
			},
			SouthGreenLake = {
				"It's a lovely day for the lake! The south green needs a mow, and there's litter all the way round the lake path.",
			},
			-- (Level 15)
			BandstandLawns = {
				"There's music at the bandstand this weekend! Mow both lawns, sweep its floor, and clear the path's litter.",
			},
			TrailGrounds = {
				"The creek trail has had a windy week! West of the bridge: clear the leaves, mow the south side, pick up the litter.",
			},
			-- (Level 19; for Julie to read, as Mrs. Bennett's two)
			BoulevardBikeLanePainting = {
				"The boulevard's bike lane has seen a lot of wheels! Wash it, paint it green, then finish it with a white line at its edge.",
			},
			ClubPlazaCare = {
				"The running club meets on the plaza tonight! It's deep in leaves, with litter round the pavilion and bike racks.",
			},
		},
	},
	-- (Level 15, off) Fernway Property Care's property manager: whole properties, in stops (Config/Properties),
	-- never an ordinary call at this level. (Julie, 2026-12-27: "langford is fine")
	Langford = {
		id = "Langford",
		displayName = "Mr. Langford",
		portrait = "rbxassetid://134571631716796",
		kind = "Business",
		address = "Fernway Property Care",
		district = "Westbridge",
		area = "CommercePark",
		place = "Fernway Property Care",
		personality = "Fernway's property manager; confident and welcoming, knows good work when he sees it.",
		jobs = {
			"WillowYardsOneToThree",
			"WillowYardsFourToSix",
			"WillowYardsSevenToNine",
			-- Linden Court's: the apartments' grounds, and the townhomes'
			"LindenCourtyard",
			"LindenBeds",
			"LindenParking",
			"TownhomeLawn",
			"TownhomeGardens",
			"DogVisits", -- (Level 16)
			"EmployeesCars", -- (Level 17)
		},
		levelRequired = 15,
		starsRequired = 0,
		lines = {
			first = {
				"Hello! Mr. Langford here, at Fernway Property Care. {need}",
				"It's Mr. Langford from Fernway Property Care. I hear you're the one for {work}. {need}",
			},
			returning = {
				"Mr. Langford again, from Fernway. The residents noticed {last}. {need}",
				"It's Mr. Langford. {last} looked sharp all week. {need}",
			},
			regular = {
				"Mr. Langford here, from Fernway! {need}",
				"It's Mr. Langford. You were the first person I thought of. {need}",
			},
		},
		needs = {
			WillowYardsOneToThree = {
				"All nine front yards need mowing. Do three at a time if you like, there's no rush.",
			},
			WillowYardsFourToSix = {
				"All nine front yards need mowing. Do three at a time if you like, there's no rush.",
			},
			WillowYardsSevenToNine = {
				"All nine front yards need mowing. Do three at a time if you like, there's no rush.",
			},
			LindenCourtyard = {
				"The whole grounds need looking after. We usually send for a crew.",
			},
			LindenBeds = {
				"The whole grounds need looking after. We usually send for a crew.",
			},
			LindenParking = {
				"The whole grounds need looking after. We usually send for a crew.",
			},
			DogVisits = {
				"Five of our residents are at work all day, and their dogs are at home. Let them out, fill their bowls, and play a little.",
			},
			TownhomeLawn = {
				"Fourteen little gardens and one long lawn. Could you take all of it?",
			},
			TownhomeGardens = {
				"Fourteen little gardens and one long lawn. Could you take all of it?",
			},
			-- (Level 17)
			EmployeesCars = {
				"Five of our staff's cars are parked behind the offices. Please wash, rinse and polish them all before everyone heads home.",
			},
		},
	},
	Ingram = {
		id = "Ingram",
		displayName = "Mrs. Ingram",
		portrait = "rbxassetid://79794743722778",
		kind = "Business",
		address = "T&L Academy",
		district = "Westbridge",
		area = "CommercePark",
		place = "T&L Academy, Commerce Park",
		personality = "Facilities manager at the Transportation & Logistics Academy; a former long-haul driver and driving instructor, safety first, encouraging and organized.",
		jobs = { "AcademyInside", "AcademyParkingPainting", "AcademyCare", "EmployeesCars" },
		levelRequired = 13,
		starsRequired = 0,
		lines = {
			first = {
				"Hello, Mrs. Ingram at the T&L Academy. Mr. Sawyer says you're reliable with {work}. {need}",
				"Mrs. Ingram here, the driving academy in Commerce Park. Could you help with {work}? {need}",
			},
			returning = {
				"Mrs. Ingram again. {last} passed my inspection. {need}",
				"It's Mrs. Ingram. The new drivers noticed {last}. {need}",
			},
			regular = {
				"Mrs. Ingram here. Safety first, and a clean floor is a safe floor. {need}",
				"It's Mrs. Ingram. You know our routine better than my students do. {need}",
			},
		},
		needs = {
			AcademyInside = {
				"New drivers start today. The ground floor needs a sweep, the windows a wash, and the car park has litter.",
			},
			AcademyParkingPainting = {
				"The two accessible spaces by our entrance have worn grey. They need fresh blue, white symbols and the stripes between them.",
			},
			-- (Level 14)
			AcademyCare = {
				"Inspection day. Both floors, the front windows and the car park, then the covered walk.",
			},
			-- (Level 17)
			EmployeesCars = {
				"My instructors teach drivers to look after a truck, and you should see their own cars. All five need a wash, rinse and polish.",
			},
		},
	},
	-- (Levels 18 and 19, off) Restaurant Row's four owners (Julie, 2026-12-31: "approve the bike lanes and the jobs";
	-- their lines, 2027-01-01: "callers lines and dog bowls approved"; docs/gameplay/CALLERS_LINES_FOR_JULIE_2026-12-31.md
	-- sections 3 and 4, word for word). Each address is its place's Business in World's RestaurantRow builder.
	Sterling = {
		id = "Sterling",
		displayName = "Ms. Sterling",
		portrait = "rbxassetid://130487845825718",
		kind = "Business",
		address = "Fountain Coffee",
		district = "Westbridge",
		area = "RestaurantRow",
		place = "Fountain Coffee, Restaurant Row",
		personality = "Owner of Fountain Coffee; warm and quick, on first-name terms with the regulars.",
		jobs = { "CoffeeTerrace", "RowFrontWalk", "CoffeeInside" },
		levelRequired = 18,
		starsRequired = 0,
		lines = {
			first = {
				"Hi there! It's Ms. Sterling, from Fountain Coffee on Restaurant Row. {need}",
				"Hello! Ms. Sterling, at Fountain Coffee. I'm told you're very good with {work}. {need}",
			},
			returning = {
				"It's Ms. Sterling again. My regulars all noticed {last}. {need}",
				"Ms. Sterling, at Fountain Coffee! Everyone's been talking about {last}. {need}",
			},
			regular = {
				"Ms. Sterling here, at Fountain Coffee! {need}",
				"It's Ms. Sterling. I knew I could count on you. {need}",
			},
		},
		needs = {
			CoffeeTerrace = {
				"The morning rush has left crumbs all over our terrace! Six tables and their chairs need a wipe, and there's litter to pick up.",
			},
			RowFrontWalk = {
				"The walk along our four shops is dusty from one end to the other! Would you sweep all of it, and pick up the litter?",
			},
			CoffeeInside = {
				"We've had customers in here all day, and it could use some care. Sweep the floor, then wipe the counter, the tables and the chairs.",
			},
		},
	},
	Nakamura = {
		id = "Nakamura",
		displayName = "Ms. Nakamura",
		portrait = "rbxassetid://113267745946902",
		kind = "Business",
		address = "Buttercup Bakery",
		district = "Westbridge",
		area = "RestaurantRow",
		place = "Buttercup Bakery, Restaurant Row",
		personality = "Owner of Buttercup Bakery; gentle and exact.",
		jobs = { "RowWindows", "BakeryTerrace", "BakeryInside" },
		levelRequired = 18,
		starsRequired = 0,
		lines = {
			first = {
				"Hello, this is Ms. Nakamura, from Buttercup Bakery. {need}",
				"Ms. Nakamura here, at Buttercup Bakery. I'm looking for careful help with {work}. {need}",
			},
			returning = {
				"This is Ms. Nakamura again. You took such care with {last}. {need}",
				"Hello again, it's Ms. Nakamura. My customers keep mentioning {last}. {need}",
			},
			regular = {
				"It's Ms. Nakamura, at the bakery! {need}",
				"This is Ms. Nakamura. I was hoping you'd answer. {need}",
			},
		},
		needs = {
			RowWindows = {
				"People choose their lunch through our windows, and they can hardly see in! Would you wash all four shopfronts, please?",
			},
			BakeryTerrace = {
				"There's powdered sugar on every table outside. Would you wipe all eight and their chairs, and then pick up the litter?",
			},
			BakeryInside = {
				"Flour gets into everything here! Please sweep the floor first, then wipe the counters and the window displays.",
			},
		},
	},
	Romano = {
		id = "Romano",
		displayName = "Mr. Romano",
		portrait = "rbxassetid://92908787407937",
		kind = "Business",
		address = "Piazza Kitchen",
		district = "Westbridge",
		area = "RestaurantRow",
		place = "Piazza Kitchen, Restaurant Row",
		personality = "Owner of the Piazza Kitchen; big-hearted, proud of the kitchen.",
		jobs = { "PiazzaTerrace", "MealsOut", "PiazzaInside" },
		levelRequired = 18,
		starsRequired = 0,
		lines = {
			first = {
				"Hello, hello! It's Mr. Romano, from the Piazza Kitchen. {need}",
				"This is Mr. Romano, at the Piazza Kitchen! I need somebody good with {work}. {need}",
			},
			returning = {
				"It's Mr. Romano! Everybody admired {last}. {need}",
				"Mr. Romano again, from the Piazza Kitchen. You did beautiful work on {last}! {need}",
			},
			regular = {
				"My friend! It's Mr. Romano. {need}",
				"Mr. Romano here, at the Piazza Kitchen! {need}",
			},
		},
		needs = {
			PiazzaTerrace = {
				"Tonight, everybody wants to eat outside! Eight tables and their chairs need a wipe, and there's litter to pick up.",
			},
			PiazzaInside = {
				"My tables are already set, so leave those to me! Sweep the floor, then wipe the pizza bar, its stools and the chairs.",
			},
			-- (PROPOSED, 2027-01-01: not among the lines Julie has read yet)
			MealsOut = {
				"Four dinners are ready, and everybody's hungry! Town Hall, Lakeside and two homes on Willow Crescent are waiting for them.",
			},
		},
	},
	Marshall = {
		id = "Marshall",
		displayName = "Mr. Marshall",
		portrait = "rbxassetid://135083003886629",
		kind = "Business",
		address = "WB Grill",
		district = "Westbridge",
		area = "RestaurantRow",
		place = "WB Grill, Restaurant Row",
		personality = "Owner of WB Grill; calm and straightforward.",
		jobs = { "GrillTerrace", "RowBackYards", "GrillInside" },
		levelRequired = 18,
		starsRequired = 0,
		lines = {
			first = {
				"Good to meet you. I'm Mr. Marshall, and I own WB Grill. {need}",
				"Mr. Marshall, at WB Grill on Restaurant Row. I could use a hand with {work}. {need}",
			},
			returning = {
				"Mr. Marshall again. You did a fine job on {last}. {need}",
				"It's Mr. Marshall, at the grill. Folks were pleased with {last}. {need}",
			},
			regular = {
				"Mr. Marshall here. You're the first one I call. {need}",
				"It's Mr. Marshall, at the grill. {need}",
			},
		},
		needs = {
			GrillTerrace = {
				"We had a full terrace last night. All eight tables and their chairs need a good wipe, and there's litter to pick up.",
			},
			RowBackYards = {
				"The delivery vans have left our back yards a mess. Pick up the litter first, then give the ground a good pressure wash.",
			},
			GrillInside = {
				"It was a busy night at the grill. Sweep the floor, then wipe the bar, the counter, the tables and the stools.",
			},
		},
	},
}

return NPCs
