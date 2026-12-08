--!strict
-- Fictional Maplewood customers for Phase 1.

export type NPCDef = {
	id: string,
	displayName: string,
	address: string,
	jobs: { string }, -- job ids this customer offers
	starsRequired: number, -- reputation stars needed before they call
	unlockedByReferralFrom: string?,
}

local NPCs: { [string]: NPCDef } = {
	Henderson = {
		id = "Henderson",
		displayName = "Mrs. Henderson",
		address = "16 Oak Ln",
		jobs = { "Gardening" },
		starsRequired = 0,
	},
	Alvarez = {
		id = "Alvarez",
		displayName = "Mr. Alvarez",
		address = "12 Oak Ln",
		jobs = { "LawnMowing" },
		starsRequired = 1,
	},
	Priya = {
		id = "Priya",
		displayName = "Priya Shah",
		address = "14 Oak Ln",
		jobs = { "CarWash" },
		starsRequired = 3,
		unlockedByReferralFrom = "Henderson",
	},
}

return NPCs
