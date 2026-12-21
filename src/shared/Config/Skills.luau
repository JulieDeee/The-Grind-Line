--!strict
-- Professional skills (docs/gameplay/PROFESSIONAL_SKILLS_REVIEW.md): experience in a kind of work,
-- earned by finishing jobs, separate from player XP. The groundwork for careers and business
-- ownership (the long-term part of docs/world/MAPLEWOOD_ROADMAP.md).
--
--   * A job's award is its `skills` field in Config/Jobs (a group dog walk's is on each walk size
--     in `pack`): skill id -> experience. JobService gives it once, when the job is finished; a job
--     that is quit or cancelled gives none.
--   * Saved as SkillXP (skill id -> total experience). A new skill is one line in LIST; saves
--     need no change.
--   * Better work grows skills faster: the award is multiplied by QUALITY_BONUS (the same quality
--     that sets the tip). Player XP, pay and tips are not affected.
--   * Each skill keeps a work record (SkillStats): jobs finished, average quality (lifetime and the
--     last RECENT_COUNT jobs) and perfect jobs. Later requirements (premium contracts, referrals)
--     should read the recent average, so players can always improve their standing.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

local Skills = {}

-- `icon` and `description` are for the Skills app (Milestone 7.5); they change nothing else.
export type SkillDef = { id: string, name: string, icon: string, description: string }
export type Award = { [string]: number }
export type Record = {
	jobs: number, -- finished jobs that awarded this skill (including the backfill)
	rated: number, -- of those, finished since quality was recorded
	qualityTotal: number, -- sum of their whole percents
	perfect: number, -- finished at 100%
	recent: { number }, -- the last RECENT_COUNT whole percents, oldest first
}
export type BonusTier = { at: number, multiplier: number }

local EPSILON = 1e-9 -- the same allowance as Config/Quality, so the bonus matches the reward card

-- Skill experience multiplier by job quality, highest first; 1.00x below the last. Change freely:
-- it applies when a job finishes, and saved totals stay as earned.
Skills.QUALITY_BONUS = {
	{ at = 1, multiplier = 1.5 }, -- 100%
	{ at = 0.95, multiplier = 1.25 }, -- 95-99%
	{ at = 0.90, multiplier = 1.10 }, -- 90-94%
} :: { BonusTier }

-- How many recent jobs the rolling average covers.
Skills.RECENT_COUNT = 20

-- In the order the Skills app will show them.
Skills.LIST = {
	{
		id = "Landscaping",
		name = "Landscaping",
		icon = "🌿",
		description = "Lawns, gardens, leaves and grounds: keeping Maplewood's outdoor spaces neat.",
	},
	{
		id = "PropertyMaintenance",
		name = "Property Maintenance",
		icon = "🔧",
		description = "Looking after buildings: fences, siding, paths and windows.",
	},
	{
		id = "Cleaning",
		name = "Cleaning",
		icon = "🧽",
		description = "Homes, floors, windows and grounds left spotless.",
	},
	{
		id = "AutomotiveCare",
		name = "Automotive Care",
		icon = "🚗",
		description = "Washing and caring for the neighborhood's cars.",
	},
	{
		id = "AnimalCare",
		name = "Animal Care",
		icon = "🐕",
		description = "Walking and looking after Maplewood's dogs, one or a whole group.",
	},
	{
		id = "Logistics",
		name = "Logistics",
		icon = "📦",
		description = "Picking up orders and delivering them on time, in good shape.",
	},
	{
		id = "CustomerService",
		name = "Customer Service",
		icon = "🤝",
		description = "Every job you finish: being reliable, friendly and easy to work with.",
	},
} :: { SkillDef }

local known: { [string]: boolean } = {}
for _, skill in Skills.LIST do
	known[skill.id] = true
end

function Skills.isSkill(id: unknown): boolean
	return type(id) == "string" and known[id] == true
end

-- A good award: known skills, whole amounts above 0.
function Skills.isValidAward(award: unknown): boolean
	if type(award) ~= "table" then
		return false
	end
	for id, amount in award :: { [unknown]: unknown } do
		if
			not Skills.isSkill(id)
			or type(amount) ~= "number"
			or amount <= 0
			or amount ~= math.floor(amount)
		then
			return false
		end
	end
	return true
end

type HasSkills = {
	skills: Award?,
	pack: { { dogs: number, skills: Award? } }?,
	routeSizes: { { packages: number, skills: Award? } }?, -- (Milestone 7A) by packages
	carSizes: { { cars: number, skills: Award? } }?, -- (2026-12-20) a detail, by its cars
}

-- What finishing this job earns: the walk size's award when `dogs` matches one (a group dog walk),
-- else the job's own. Anything that isn't a known skill with a whole amount above 0 is left out,
-- so a mistake in the config can never reach a save. A new table every time.
-- The multiplier for a job finished at `quality` (0 to 1).
function Skills.multiplierFor(quality: number, tiers: { BonusTier }?): number
	for _, tier in tiers or Skills.QUALITY_BONUS do
		if quality + EPSILON >= tier.at then
			return tier.multiplier
		end
	end
	return 1
end

-- `quality` (0 to 1, optional) applies the quality bonus; each amount is rounded to a whole number.
function Skills.awardFor(job: HasSkills, dogs: number?, quality: number?): Award
	local multiplier = if quality then Skills.multiplierFor(quality) else 1
	local award = job.skills
	if dogs then
		for _, size in job.pack or {} do
			if size.dogs == dogs and size.skills then
				award = size.skills
			end
		end
		for _, size in job.routeSizes or {} do
			if size.packages == dogs and size.skills then
				award = size.skills
			end
		end
		for _, size in job.carSizes or {} do
			if size.cars == dogs and size.skills then
				award = size.skills
			end
		end
	end
	local out: Award = {}
	for id, amount in award or {} do
		if
			Skills.isSkill(id)
			and type(amount) == "number"
			and amount > 0
			and amount == math.floor(amount)
		then
			out[id] = math.floor(amount * multiplier + 0.5)
		end
	end
	return out
end

-- Adds an award to saved skill experience (skill id -> total), in place.
function Skills.add(totals: { [string]: number }, award: Award)
	for id, amount in award do
		totals[id] = (totals[id] or 0) + amount
	end
end

-- A skill's work record, new or from a save (filled in if anything is missing).
local function recordOf(stats: { [string]: any }, id: string): Record
	local rec = stats[id]
	if type(rec) ~= "table" then
		rec = {}
		stats[id] = rec
	end
	rec.jobs = if type(rec.jobs) == "number" then rec.jobs else 0
	rec.rated = if type(rec.rated) == "number" then rec.rated else 0
	rec.qualityTotal = if type(rec.qualityTotal) == "number" then rec.qualityTotal else 0
	rec.perfect = if type(rec.perfect) == "number" then rec.perfect else 0
	rec.recent = if type(rec.recent) == "table" then rec.recent else {}
	return rec
end

-- Records a finished job at `percent` (the reward card's whole percent) for every skill it
-- awarded, in place.
function Skills.record(stats: { [string]: any }, award: Award, percent: number)
	percent = math.clamp(math.floor(percent), 0, 100)
	for id in award do
		local rec = recordOf(stats, id)
		rec.jobs += 1
		rec.rated += 1
		rec.qualityTotal += percent
		if percent >= 100 then
			rec.perfect += 1
		end
		table.insert(rec.recent, percent)
		while #rec.recent > Skills.RECENT_COUNT do
			table.remove(rec.recent, 1)
		end
	end
end

-- Average whole percent of every rated job, or nil before the first.
function Skills.lifetimeAverage(rec: Record?): number?
	if not rec or (rec.rated or 0) <= 0 then
		return nil
	end
	return rec.qualityTotal / rec.rated
end

-- Average whole percent of the last RECENT_COUNT jobs, or nil before the first.
function Skills.recentAverage(rec: Record?): number?
	if not rec or not rec.recent or #rec.recent == 0 then
		return nil
	end
	local sum = 0
	for _, p in rec.recent do
		sum += p
	end
	return sum / #rec.recent
end

return Skills
