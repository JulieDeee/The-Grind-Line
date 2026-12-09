--!strict
-- Fictional Maplewood customers for Phase 1.

export type NPCDef = {
	id: string,
	displayName: string,
	address: string,
	jobs: { string }, -- job ids this customer offers
	starsRequired: number, -- reputation stars needed before they call (reliability, not progress)
	levelRequired: number?, -- player level before they call (default 1); jobs also have their own level
	unlockedByReferralFrom: string?,
	callLine: string, -- what they say on the incoming call screen
}

local NPCs: { [string]: NPCDef } = {
	Henderson = {
		id = "Henderson",
		displayName = "Mrs. Henderson",
		address = "16 Oak Ln",
		jobs = { "Gardening" },
		callLine = "Hi! My garden is getting out of control. Could you come over and help me clean it up?",
		starsRequired = 0,
	},
	Alvarez = {
		id = "Alvarez",
		displayName = "Mr. Alvarez",
		address = "12 Oak Ln",
		jobs = { "LawnMowing" },
		callLine = "Hey there! My lawn has gotten way too long. Any chance you could mow it today?",
		starsRequired = 1,
	},
	Priya = {
		id = "Priya",
		displayName = "Priya Shah",
		address = "14 Oak Ln",
		jobs = { "CarWash" },
		callLine = "Hi! My car is covered in dust and pollen. Could you give it a good wash?",
		starsRequired = 1,
		unlockedByReferralFrom = "Henderson",
	},
	-- Neighbors (Day 7): with only Mrs. Henderson calling new players, a second new player had
	-- no work while she was taken. Mr. Brooks and Ms. Rivera also call brand-new players.
	Brooks = {
		id = "Brooks",
		displayName = "Mr. Brooks",
		address = "18 Oak Ln",
		jobs = { "Gardening" },
		callLine = "Hi there! Weeds have taken over my flower beds. Could you come pull them?",
		starsRequired = 0,
	},
	Rivera = {
		id = "Rivera",
		displayName = "Ms. Rivera",
		address = "3 Birch Ct",
		jobs = { "Gardening" },
		callLine = "Hello! My flower beds could use some love. Are you free to tidy them up?",
		starsRequired = 0,
	},
	Nguyen = {
		id = "Nguyen",
		displayName = "Mr. Nguyen",
		address = "5 Birch Ct",
		jobs = { "LawnMowing" },
		callLine = "Hi! The grass out front is getting tall. Could you give it a mow?",
		starsRequired = 1,
	},
	Grant = {
		id = "Grant",
		displayName = "Mrs. Grant",
		address = "7 Birch Ct",
		jobs = { "LawnMowing", "Gardening" },
		callLine = "Hello, dear! The yard needs some work before my grandkids visit. Can you help?",
		starsRequired = 2,
	},
	Kim = {
		id = "Kim",
		displayName = "Ms. Kim",
		address = "9 Birch Ct",
		jobs = { "CarWash" },
		callLine = "Hey! I just got back from a road trip and my car is a mess. Could you wash it?",
		starsRequired = 1,
	},
}

return NPCs
