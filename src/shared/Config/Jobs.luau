--!strict
-- Job definitions (data only).
--
-- Every job is "clear the spots" for now: the server lays a grid of spots over the job site
-- (all of the lawn, or some of the garden beds / driveway) and the player clears them by moving
-- over them. Lawn mowing is the real thing (Day 6); gardening and car washing are simple stand-ins
-- (pull weeds, hose off mud) until their own mini-games arrive on Days 8 and 9.

export type Work = {
	label: string, -- what to do, shown on the job card: "Mow the lawn"
	cellSize: number, -- studs between spots
	coverage: number, -- fraction of the grid that gets a spot (1 = every cell)
	reach: number, -- a spot is cleared when the tool is this close (studs, across the ground)
	ahead: number, -- the tool is this far in front of the player (the mower deck); 0 = the player
	maxPerSecond: number, -- the server refuses spots cleared faster than this
}

export type JobDef = {
	id: string,
	displayName: string,
	pay: number,
	xp: number,
	estimatedSeconds: number, -- shown on the call card
	minSeconds: number, -- the job can't finish sooner than this after the work starts
	completionThreshold: number, -- fraction of spots that must be cleared (0–1)
	requiredItem: string?,
	work: Work,
}

local Jobs: { [string]: JobDef } = {
	Gardening = {
		id = "Gardening",
		displayName = "Garden Cleanup",
		pay = 50,
		xp = 25,
		estimatedSeconds = 90,
		minSeconds = 12,
		completionThreshold = 0.85,
		work = {
			label = "Pull the weeds",
			cellSize = 2,
			coverage = 0.7,
			reach = 3,
			ahead = 0,
			maxPerSecond = 8,
		},
	},
	LawnMowing = {
		id = "LawnMowing",
		displayName = "Lawn Mowing",
		pay = 75,
		xp = 35,
		estimatedSeconds = 90,
		minSeconds = 30,
		completionThreshold = 0.85,
		work = {
			label = "Mow the lawn",
			cellSize = 2,
			coverage = 1,
			reach = 1.9,
			ahead = 2.8,
			maxPerSecond = 25,
		},
	},
	CarWash = {
		id = "CarWash",
		displayName = "Car Wash",
		pay = 100,
		xp = 45,
		estimatedSeconds = 120,
		minSeconds = 15,
		completionThreshold = 0.85,
		work = {
			label = "Hose off the mud",
			cellSize = 2.5,
			coverage = 0.3,
			reach = 3.2,
			ahead = 0,
			maxPerSecond = 10,
		},
	},
}

return Jobs
