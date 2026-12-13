--!strict
-- Skill levels (Milestone 9.1; docs/gameplay/MILESTONE_9_PLAN.md, section 2): each professional
-- skill's level, worked out from its saved skill XP (SkillXP). Nothing new is saved, so no player's
-- progress is reset or lost, and a change to the thresholds applies to everyone at once.
--
--   * Recognition only: a level gives no pay, XP or speed and opens or closes no job. Training and
--     certifications (Config/Qualifications) ask for levels.
--   * Every skill grows on its own. There's no career to choose.
--   * Built to go past 10: THRESHOLDS is a list, and a later district adds levels by adding entries
--     (EXTENSIONS), with no change to saves or to the code that reads levels. Maplewood's levels are
--     1 to 10 (MAPLEWOOD_CAP). Provisional until the Milestone 10 economy and progression review.
--
-- Pure Luau with no requires, for Lune.

local SkillLevels = {}

-- The skill XP each level starts at (level 1 at 0). Provisional (approved 2026-12-13).
SkillLevels.THRESHOLDS = { 0, 200, 500, 1000, 1750, 2750, 4000, 5500, 7500, 10000 }

-- The highest level Maplewood's training and certifications use.
SkillLevels.MAPLEWOOD_CAP = 10

-- Levels a later district adds above the last threshold, in order (none yet). For example
-- Westbridge might add { 13000, 16500, ... } for levels 11 and up.
SkillLevels.EXTENSIONS = {} :: { number }

export type Progress = {
	level: number,
	xp: number,
	floor: number, -- the XP this level started at
	nextAt: number?, -- the XP the next level starts at (nil at the top)
	toNext: number?, -- XP still to go
	fraction: number, -- 0 to 1 through this level (1 at the top)
	max: number, -- the highest level there is
}

local function count(n: unknown): number
	if type(n) ~= "number" or n ~= n or n == math.huge then
		return 0
	end
	return math.max(0, math.floor(n))
end

-- Every threshold: the base list, then the extensions (each must be higher than the last).
function SkillLevels.thresholds(): { number }
	local list = table.clone(SkillLevels.THRESHOLDS)
	for _, at in SkillLevels.EXTENSIONS do
		if at > list[#list] then
			table.insert(list, at)
		end
	end
	return list
end

-- The level for this much skill XP.
function SkillLevels.levelFor(xp: unknown, thresholds: { number }?): number
	local list = thresholds or SkillLevels.thresholds()
	local n = count(xp)
	local level = 1
	for i, at in list do
		if n >= at then
			level = i
		else
			break
		end
	end
	return level
end

-- The level and the way to the next.
function SkillLevels.progress(xp: unknown, thresholds: { number }?): Progress
	local list = thresholds or SkillLevels.thresholds()
	local n = count(xp)
	local level = SkillLevels.levelFor(n, list)
	local floor = list[level]
	local nextAt = list[level + 1]
	return {
		level = level,
		xp = n,
		floor = floor,
		nextAt = nextAt,
		toNext = if nextAt then nextAt - n else nil,
		fraction = if nextAt then math.clamp((n - floor) / (nextAt - floor), 0, 1) else 1,
		max = #list,
	}
end

-- The skill XP a level starts at (nil past the top).
function SkillLevels.xpFor(level: number, thresholds: { number }?): number?
	local list = thresholds or SkillLevels.thresholds()
	return list[math.max(1, math.floor(level))]
end

-- A skill's level from a save (SkillXP[skillId]).
function SkillLevels.ofSkill(data: any, skillId: string): number
	local xp = if type(data) == "table" and type(data.SkillXP) == "table" then data.SkillXP[skillId] else 0
	return SkillLevels.levelFor(xp)
end

-- The highest level among these skills.
function SkillLevels.highest(data: any, skills: { { id: string } }): number
	local best = 1
	for _, skill in skills do
		best = math.max(best, SkillLevels.ofSkill(data, skill.id))
	end
	return best
end

-- The skills whose level went up between two totals (an award just added): { id, from, to }.
function SkillLevels.raised(
	before: { [string]: number },
	after: { [string]: number }
): { { id: string, from: number, to: number } }
	local out = {}
	for id, xp in after do
		local from, to = SkillLevels.levelFor(before[id] or 0), SkillLevels.levelFor(xp)
		if to > from then
			table.insert(out, { id = id, from = from, to = to })
		end
	end
	table.sort(out, function(a, b)
		return a.id < b.id
	end)
	return out
end

return SkillLevels
