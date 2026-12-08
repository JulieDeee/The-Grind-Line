--!strict
-- Level curve for Phase 1 (Maplewood, levels 1–10).
-- XP_TO_NEXT[n] = XP needed to go from level n to level n + 1.
-- Tuned so the first job (25 XP) levels the player up, and level 10 takes roughly 90 minutes.
-- This module has no requires and no Roblox APIs, so it can be unit-tested with Lune.

local Levels = {}

Levels.MAX_LEVEL = 10

Levels.XP_TO_NEXT = {
	25, -- 1 -> 2
	60, -- 2 -> 3
	90, -- 3 -> 4
	120, -- 4 -> 5
	150, -- 5 -> 6
	180, -- 6 -> 7
	210, -- 7 -> 8
	240, -- 8 -> 9
	270, -- 9 -> 10
}

export type LevelInfo = {
	level: number,
	xpIntoLevel: number, -- XP earned since reaching this level
	xpForNext: number, -- XP needed for the next level (0 at max level)
	isMax: boolean,
}

-- Players store total XP; the level is always derived from it.
function Levels.fromTotalXp(totalXp: number): LevelInfo
	local remaining = math.max(0, math.floor(totalXp))
	local level = 1
	while level < Levels.MAX_LEVEL do
		local need = Levels.XP_TO_NEXT[level]
		if remaining < need then
			return { level = level, xpIntoLevel = remaining, xpForNext = need, isMax = false }
		end
		remaining -= need
		level += 1
	end
	return { level = Levels.MAX_LEVEL, xpIntoLevel = remaining, xpForNext = 0, isMax = true }
end

return Levels
