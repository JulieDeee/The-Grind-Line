--!strict
-- Fictional Maplewood customers for Phase 1.

export type NPCDef = {
	id: string,
	displayName: string,
	address: string,
	jobs: { string }, -- job ids this customer offers
	starsRequired: number, -- reputation stars needed before they call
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
		starsRequired = 3,
		unlockedByReferralFrom = "Henderson",
	},
}

return NPCs
