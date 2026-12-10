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
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

local Skills = {}

export type SkillDef = { id: string, name: string }
export type Award = { [string]: number }

-- In the order the Skills app will show them.
Skills.LIST = {
	{ id = "Landscaping", name = "Landscaping" },
	{ id = "PropertyMaintenance", name = "Property Maintenance" },
	{ id = "Cleaning", name = "Cleaning" },
	{ id = "AutomotiveCare", name = "Automotive Care" },
	{ id = "AnimalCare", name = "Animal Care" },
	{ id = "Logistics", name = "Logistics" },
	{ id = "CustomerService", name = "Customer Service" },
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
}

-- What finishing this job earns: the walk size's award when `dogs` matches one (a group dog walk),
-- else the job's own. Anything that isn't a known skill with a whole amount above 0 is left out,
-- so a mistake in the config can never reach a save. A new table every time.
function Skills.awardFor(job: HasSkills, dogs: number?): Award
	local award = job.skills
	if dogs then
		for _, size in job.pack or {} do
			if size.dogs == dogs and size.skills then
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
			out[id] = amount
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

return Skills
