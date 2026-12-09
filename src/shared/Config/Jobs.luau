--!strict
-- Job definitions (data only).
--
-- A job is one or more steps, done in order. In each step the server lays a grid of spots over
-- the job site (all of the lawn, or some of the garden beds / driveway) and the player clears them
-- by moving over them with that step's tool. When enough spots of a step are cleared, the rest of
-- that step is tidied up and the next step starts.
--   * Lawn mowing (Day 6): mow the lawn.
--   * Gardening (Day 8): pull the weeds, rake the leaves, plant the flowers, water them.
--   * Car wash: hose off the mud (a stand-in until its own steps arrive on Day 9).

-- What the spots look like and what clearing them does:
--   Grass = tall grass, cut into stripes      Weed = a weed, pulled out
--   Leaves = a pile of leaves, raked away      Plant = a dug hole, a flower goes in
--   Water = a planted flower, watered so it perks up (uses the Plant step's spots)
--   Mud = mud on the driveway, hosed off
export type Kind = "Grass" | "Weed" | "Leaves" | "Plant" | "Water" | "Mud"

-- What the player holds (EquipmentService builds it).
export type Tool = "Mower" | "Trowel" | "Rake" | "WateringCan" | "Hose"

export type Step = {
	label: string, -- what to do, shown on the job card: "Mow the lawn"
	kind: Kind,
	tool: Tool,
	cellSize: number, -- studs between spots
	coverage: number, -- fraction of the grid that gets a spot (1 = every cell)
	reach: number, -- a spot is cleared when the tool is this close (studs, across the ground)
	ahead: number, -- the tool is this far in front of the player (mower deck, rake); 0 = the player
	maxPerSecond: number, -- the server refuses spots cleared faster than this
	threshold: number?, -- fraction of this step's spots to clear (default: the job's)
	sameSpotsAs: number?, -- use the spots of an earlier step (water the flowers just planted)
}

export type JobDef = {
	id: string,
	displayName: string,
	pay: number,
	xp: number,
	estimatedSeconds: number, -- shown on the call card
	minSeconds: number, -- the job can't finish sooner than this after the work starts
	completionThreshold: number, -- fraction of each step's spots that must be cleared (0–1)
	requiredItem: string?,
	steps: { Step },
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
		steps = {
			{
				label = "Pull the weeds",
				kind = "Weed",
				tool = "Trowel",
				cellSize = 2,
				coverage = 0.5,
				reach = 2.6,
				ahead = 0,
				maxPerSecond = 6,
			},
			{
				label = "Rake the leaves",
				kind = "Leaves",
				tool = "Rake",
				cellSize = 2,
				coverage = 0.6,
				reach = 2.4,
				ahead = 2.2,
				maxPerSecond = 8,
			},
			{
				label = "Plant the flowers",
				kind = "Plant",
				tool = "Trowel",
				cellSize = 3,
				coverage = 1,
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 4,
				threshold = 1,
			},
			{
				label = "Water the flowers",
				kind = "Water",
				tool = "WateringCan",
				cellSize = 3,
				coverage = 1,
				reach = 2.4,
				ahead = 1.6,
				maxPerSecond = 6,
				threshold = 1,
				sameSpotsAs = 3,
			},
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
		steps = {
			{
				label = "Mow the lawn",
				kind = "Grass",
				tool = "Mower",
				cellSize = 2,
				coverage = 1,
				reach = 1.9,
				ahead = 2.8,
				maxPerSecond = 25,
			},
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
		steps = {
			{
				label = "Hose off the mud",
				kind = "Mud",
				tool = "Hose",
				cellSize = 2.5,
				coverage = 0.3,
				reach = 3.2,
				ahead = 0,
				maxPerSecond = 10,
			},
		},
	},
}

return Jobs
