--!strict
-- Job definitions (data only). Gameplay modules for each job arrive on Days 6, 8 and 9.

export type JobDef = {
	id: string,
	displayName: string,
	pay: number,
	xp: number,
	estimatedSeconds: number, -- shown on the call card
	minSeconds: number, -- server rejects completion faster than this
	completionThreshold: number, -- fraction of targets required (0–1)
	requiredItem: string?,
}

local Jobs: { [string]: JobDef } = {
	Gardening = {
		id = "Gardening",
		displayName = "Garden Cleanup",
		pay = 50,
		xp = 25,
		estimatedSeconds = 90,
		minSeconds = 30,
		completionThreshold = 0.85,
	},
	LawnMowing = {
		id = "LawnMowing",
		displayName = "Lawn Mowing",
		pay = 75,
		xp = 35,
		estimatedSeconds = 90,
		minSeconds = 35,
		completionThreshold = 0.85,
	},
	CarWash = {
		id = "CarWash",
		displayName = "Car Wash",
		pay = 100,
		xp = 45,
		estimatedSeconds = 120,
		minSeconds = 45,
		completionThreshold = 0.85,
	},
}

return Jobs
