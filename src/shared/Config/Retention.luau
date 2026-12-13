--!strict
-- (Milestone 10.3-10.4) Reasons to come back that feel like opportunity, never obligation
-- (docs/gameplay/MILESTONE_10_PLAN.md, approved 2026-12-13). No mandatory daily activities, no login
-- streaks, no penalties for missed days, no loss of progress, no waiting periods, no login cash.
--
-- Featured Skill of the Day (10.3): one of the seven professional skills each day, in a fixed
-- rotation, so every skill comes round once a week. Finished assignments that build it give extra
-- skill XP in it. No cash, no regular XP, nothing to claim; missing a day costs nothing. The day
-- changes at midnight UTC on every server at once.
--
-- Pure Luau with no requires, so Lune tests it. Tunable values are here, ready for ConfigService.

local Retention = {}

-- +25% skill XP in the featured skill (provisional, approved 2026-12-13).
Retention.FEATURED_SKILL_BONUS = 0.25

-- The rotation (Config/Skills ids): every skill once a week.
Retention.FEATURED_ORDER = {
	"Landscaping",
	"Cleaning",
	"AutomotiveCare",
	"Logistics",
	"AnimalCare",
	"PropertyMaintenance",
	"CustomerService",
}

local DAY = 86400

-- The day number (UTC) of a time (os.time()).
function Retention.day(time: number): number
	return time // DAY
end

-- The featured skill at a time (os.time()), and seconds until the next one.
function Retention.featuredSkill(time: number, order: { string }?): (string, number)
	local list = order or Retention.FEATURED_ORDER
	local day = Retention.day(time)
	return list[day % #list + 1], (day + 1) * DAY - time
end

-- Adds the featured bonus to a job's skill award (skill id -> XP), in place. Only the featured
-- skill, only if the job gives it; rounded up so even a small award gains at least 1. Returns the
-- extra XP added (0: the job doesn't build the featured skill).
function Retention.applyFeatured(award: { [string]: number }, featured: string, bonus: number?): number
	local base = award[featured]
	if type(base) ~= "number" or base <= 0 then
		return 0
	end
	local extra = math.ceil(base * (bonus or Retention.FEATURED_SKILL_BONUS))
	award[featured] = base + extra
	return extra
end

return Retention
