--!strict
-- Fitness (Milestone 5A.3): its own progression, apart from player levels, reputation and
-- professional skills. Fitness XP comes from confirmed fitness activities (the Running Club today;
-- any later activity adds to the same Fitness XP). The level is always worked out from the saved
-- Fitness XP, never from a count of runs, and Fitness never goes down.
--
-- Each level walks a little faster, for good. Fitness XP keeps adding up past level 10 (for later
-- levels), but walking speed stops at 21.
-- This module has no requires and no Roblox APIs, so it can be unit-tested with Lune.

local Fitness = {}

-- The walking speed with no Fitness (Roblox's own default).
Fitness.DEFAULT_SPEED = 16

-- The approved table: Fitness XP needed for each level, and that level's walking speed.
Fitness.LEVELS = {
	{ xp = 0, speed = 16 },
	{ xp = 100, speed = 16.5 },
	{ xp = 500, speed = 17 },
	{ xp = 1000, speed = 17.5 },
	{ xp = 2000, speed = 18 },
	{ xp = 3500, speed = 18.5 },
	{ xp = 5000, speed = 19 },
	{ xp = 7500, speed = 19.5 },
	{ xp = 10000, speed = 20 },
	{ xp = 15000, speed = 21 },
}

Fitness.MAX_LEVEL = #Fitness.LEVELS
Fitness.MAX_SPEED = 21

export type LevelInfo = {
	level: number,
	xpIntoLevel: number, -- Fitness XP since reaching this level
	xpForNext: number, -- Fitness XP from this level to the next (0 at the top)
	isMax: boolean,
	speed: number, -- walking speed at this level
}

-- Where `xp` Fitness XP puts a player. Anything that isn't a sensible number counts as 0.
function Fitness.fromXp(xp: number?): LevelInfo
	local total = if type(xp) == "number" and xp == xp then math.max(0, math.floor(xp)) else 0
	local level = 1
	for i = Fitness.MAX_LEVEL, 1, -1 do
		if total >= Fitness.LEVELS[i].xp then
			level = i
			break
		end
	end
	local here = Fitness.LEVELS[level]
	local nextLevel = Fitness.LEVELS[level + 1]
	return {
		level = level,
		xpIntoLevel = total - here.xp,
		xpForNext = if nextLevel then nextLevel.xp - here.xp else 0,
		isMax = nextLevel == nil,
		speed = math.min(here.speed, Fitness.MAX_SPEED),
	}
end

-- Walking speed for `xp` Fitness XP.
function Fitness.speedFor(xp: number?): number
	return Fitness.fromXp(xp).speed
end

-- Adds Fitness XP to a save (inside a PlayerDataService.update, so it's saved with whatever else the
-- activity records). Any fitness activity uses this. Negative or broken amounts add nothing: Fitness
-- never goes down. Returns the level before and after.
function Fitness.addTo(data: any, amount: number): (LevelInfo, LevelInfo)
	data.Fitness = data.Fitness or { XP = 0 }
	local before = Fitness.fromXp(data.Fitness.XP)
	if type(amount) == "number" and amount == amount and amount > 0 then
		data.Fitness.XP = math.max(0, math.floor(data.Fitness.XP or 0)) + math.floor(amount)
	end
	return before, Fitness.fromXp(data.Fitness.XP)
end

-- The Fitness XP that starts `level` (clamped to 1..MAX_LEVEL).
function Fitness.xpForLevel(level: number): number
	local i = math.clamp(math.floor(level), 1, Fitness.MAX_LEVEL)
	return Fitness.LEVELS[i].xp
end

return Fitness
