--!strict
-- (Milestone 10.1) The economy model behind docs/gameplay/MILESTONE_10_PLAN.md sections 3-6: the
-- expected earnings per hour, time to each level and skill XP of three kinds of player, from the
-- real job configs. Tests print its tables and check its rules, so any later change to pay, XP or
-- prices is seen against them.
--
-- It's a model, not a measurement (MetricsService measures real play):
--   * each call is for a job type picked evenly from those open at the player's level (the real game
--     offers the last two a little less often);
--   * a job takes its `estimatedSeconds` times the profile's work speed, plus the profile's time
--     between jobs (the next call, answering, getting there, the reward card);
--   * routes at their smallest size, group walks with two dogs; no Running Club, no purchases.
--
-- Pure Luau with no requires: the configs come in as arguments, so Lune can test it.

local EconomyModel = {}

export type Profile = {
	name: string,
	overhead: number, -- seconds between jobs
	work: number, -- work time as a share of the estimate (0.8 = 20% faster)
	quality: number, -- 0-1
}

-- The audit's three players (MILESTONE_10_PLAN.md section 1).
EconomyModel.PROFILES = {
	{ name = "Beginner", overhead = 90, work = 1.25, quality = 0.88 },
	{ name = "Intermediate", overhead = 60, work = 1.0, quality = 0.95 },
	{ name = "Experienced", overhead = 45, work = 0.8, quality = 1.0 },
} :: { Profile }

export type Config = {
	jobs: { [string]: any }, -- Config/Jobs
	xpToNext: { number }, -- Config/Levels.XP_TO_NEXT
	tip: (pay: number, quality: number) -> number, -- Config/Quality.tip
	skillMultiplier: (quality: number) -> number, -- Config/Skills.multiplierFor
}

export type JobTerms = { id: string, pay: number, xp: number, seconds: number, skills: { [string]: number } }

export type Rates = {
	cashPerJob: number, -- pay and tip
	xpPerJob: number,
	secondsPerJob: number,
	skillsPerJob: { [string]: number }, -- skill XP, with the quality bonus
	cashPerHour: number,
	xpPerHour: number,
}

-- The job types open at a level, with their terms.
function EconomyModel.openAt(config: Config, level: number): { JobTerms }
	local list = {}
	for id, job in config.jobs do
		if
			type(job) == "table"
			and type(job.unlockLevel) == "number"
			and job.unlockLevel <= level
			and not job.pending -- (nothing that doesn't ring yet)
		then
			table.insert(list, {
				id = id,
				pay = job.pay,
				xp = job.xp,
				seconds = job.estimatedSeconds,
				skills = job.skills or {},
			})
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

-- The average job from a list, for a profile, and what that comes to an hour.
function EconomyModel.rates(
	config: Config,
	list: { JobTerms },
	profile: Profile,
	extraSeconds: number?
): Rates
	local cash, xp, seconds = 0, 0, 0
	local skills: { [string]: number } = {}
	local multiplier = config.skillMultiplier(profile.quality)
	for _, job in list do
		cash += job.pay + config.tip(job.pay, profile.quality)
		xp += job.xp
		seconds += job.seconds * profile.work + profile.overhead
		for skill, amount in job.skills do
			skills[skill] = (skills[skill] or 0) + amount * multiplier
		end
	end
	local n = math.max(1, #list)
	for skill, amount in skills do
		skills[skill] = amount / n
	end
	local perJob = seconds / n + (extraSeconds or 0)
	return {
		cashPerJob = cash / n,
		xpPerJob = xp / n,
		secondsPerJob = perJob,
		skillsPerJob = skills,
		cashPerHour = cash / n / perJob * 3600,
		xpPerHour = xp / n / perJob * 3600,
	}
end

export type Mark = { seconds: number, cash: number, jobs: number, skills: { [string]: number } }

-- Playing from Level 1: when each level is reached (seconds of play), the cash earned and jobs done
-- by then, and the skill XP. marks[n] is reaching level n (marks[1] is the start).
function EconomyModel.toLevels(config: Config, profile: Profile): { Mark }
	local marks: { Mark } = { { seconds = 0, cash = 0, jobs = 0, skills = {} } }
	local seconds, cash, jobs = 0, 0, 0
	local skills: { [string]: number } = {}
	for level, need in config.xpToNext do
		local r = EconomyModel.rates(config, EconomyModel.openAt(config, level), profile)
		local n = need / r.xpPerJob
		seconds += n * r.secondsPerJob
		cash += n * r.cashPerJob
		jobs += n
		for skill, amount in r.skillsPerJob do
			skills[skill] = (skills[skill] or 0) + amount * n
		end
		marks[level + 1] = { seconds = seconds, cash = cash, jobs = jobs, skills = table.clone(skills) }
	end
	return marks
end

-- Cherry-picking: accepting only the `keep` best-paid jobs per minute and declining the rest, each
-- decline costing `declineSeconds`. Returns cash an hour accepting every call, and cherry-picking.
function EconomyModel.cherryPick(
	config: Config,
	level: number,
	profile: Profile,
	keep: number,
	declineSeconds: number
): (number, number)
	local all = EconomyModel.openAt(config, level)
	local sorted = table.clone(all)
	table.sort(sorted, function(a, b)
		return a.pay / a.seconds > b.pay / b.seconds
	end)
	local top = {}
	for i = 1, math.min(keep, #sorted) do
		table.insert(top, sorted[i])
	end
	local declines = #all / math.max(1, #top) - 1
	local everything = EconomyModel.rates(config, all, profile).cashPerHour
	local picked = EconomyModel.rates(config, top, profile, declines * declineSeconds).cashPerHour
	return everything, picked
end

-- "m:ss" for a number of seconds.
function EconomyModel.clock(seconds: number): string
	local s = math.floor(seconds + 0.5)
	return string.format("%d:%02d", s // 60, s % 60)
end

return EconomyModel
