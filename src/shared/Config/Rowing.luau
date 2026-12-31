--!strict
-- (Level 15, off; docs/gameplay/ROWING_PLAN.md) What a row on Commons Lake is worth, and who may take one. The boats,
-- the buoys and the four courses are Transportation & Logistics' (Config/Boats, BoatService); the rules for the
-- save are in Util/RowingRules; RowingService runs it.
--
-- Pure data, no Roblox APIs, so it can be unit-tested with Lune.

local Boats = require("./Boats")
local Levels = require("./Levels")

export type Reward = {
	seconds: number, -- how long the course takes someone rowing it for the first time
	fitnessXp: number,
	playerXp: number,
}

local Rowing = {}

-- For players when both are on: the boats themselves, and Level 15.
function Rowing.open(): boolean
	return Boats.OPEN and Levels.LEVEL_14 and Levels.LEVEL_15
end

Rowing.LEVEL = 15 -- (Julie, 2026-12-24)
Rowing.POINTS = 10 -- rowing points for every finished row, whatever its length
Rowing.CEDARBROOK_POINTS = 200 -- what Cedarbrook's rowing asks for: 20 rows (Julie, 2026-12-24)
Rowing.CEDARBROOK_LEVEL = 21
Rowing.CLUB_BOAT_AFTER = 10 -- rows in the lake boat before the club boat (Julie, 2026-12-24)
Rowing.REWARDED_AN_HOUR = 2 -- these give Fitness XP and XP; every one gives points (Julie, 2026-12-24)

-- The runs' own rate: this much for this long on the move.
Rowing.RATE = { seconds = 58.6, fitnessXp = 100, playerXp = 25 }

-- By course (Config/Boats COURSES). The plan's figures. The times are Transportation & Logistics', rowed in Studio by a
-- robot thumb with ordinary steering (2026-12-29); no person has rowed them yet. At the runs' rate they'd be 104, 140,
-- 181 and 201 Fitness XP, so the plan's figures stay.
Rowing.REWARDS = {
	TwoLaps = { seconds = 61, fitnessXp = 100, playerXp = 25 },
	BuoyWeave = { seconds = 82, fitnessXp = 140, playerXp = 35 },
	FigureEight = { seconds = 106, fitnessXp = 175, playerXp = 45 },
	FourLaps = { seconds = 118, fitnessXp = 200, playerXp = 50 },
} :: { [string]: Reward }

-- The Row button: the deck's far end, in its middle, at a player's chest (World's RowPoint: docs/world/LAKE_ROWING.md).
-- A boat's middle never comes nearer than 9.2 to it and the rower about 8.4, so nobody rowing by is offered another
-- boat: no longer reach than this, and no nearer the water.
Rowing.BUTTON = { x = -110, y = 3.2, z = -636.6, reach = 8, name = "Commons Lake", tag = "RowButton" }

-- What calls say they're waiting for: "Calls paused while you're at the lake".
Rowing.PAUSE = "lake"

-- On the card for reaching Level 15 (UnlockService lists it as it does the runs).
Rowing.NEWS = {
	id = "Rowing",
	displayName = "Rowing on Commons Lake",
	icon = "🚣",
	requires = { level = Rowing.LEVEL },
	blurb = "Take a boat from the deck at any time and row a course round the buoys.",
}

return Rowing
