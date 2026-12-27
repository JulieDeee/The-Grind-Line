--!strict
-- The player's work history (Milestone 7.5): the Maplewood Professional summary on the level 10
-- card and the Skills app. Read only from what the save already records; nothing is estimated,
-- and nothing here changes the save.
--
-- Where each number comes from:
--   jobs       Stats.JobsCompleted: every finished job.
--   earnings   Stats.LifetimeEarnings: all cash ever earned. Only jobs pay cash (base pay and tips),
--              so this is career earnings, not the Bank balance (`bank`, data.Cash, shown apart).
--   tips       Stats.TipsEarned.
--   perfect    Stats.PerfectJobs: finished at 100%.
--   packages   Stats.PackagesDelivered: delivery route packages handed over (Milestone 7A).
--   customers  Contacts with at least one finished job.
--   stars      Stars (reputation).
--   skillXp    the sum of SkillXP over the skills in Config/Skills.
--   topSkill   the skill with the most experience (none before the first).
--   topJob     the most finished job type (Stats.ByJob; none before the first).
--   quality    the average quality of rated jobs: Customer Service's work record (SkillStats), as
--              every job gives Customer Service (a Lune test checks this). Quality was first
--              recorded on 2026-12-10, so older jobs aren't in it: `rated` says how many are.
--              Nil before the first rated job.
--
-- Pure Luau with no requires (the configs come in as arguments), for Lune.

local WorkHistory = {}

-- The skill every job gives: its work record is the record of every rated job.
WorkHistory.QUALITY_SKILL = "CustomerService"

export type Summary = {
	jobs: number,
	earnings: number,
	tips: number,
	bank: number,
	perfect: number,
	packages: number,
	customers: number,
	stars: number,
	skillXp: number,
	quality: number?, -- whole percent, rounded
	rated: number,
	topSkill: { id: string, name: string, icon: string, xp: number }?,
	topJob: { id: string, name: string, count: number }?,
}

export type SkillView = {
	id: string,
	name: string,
	icon: string,
	description: string,
	xp: number,
	jobs: number, -- finished jobs that gave it (including jobs from before the record)
	rated: number,
	average: number?, -- whole percent, rounded; nil before the first rated job
	perfect: number,
	jobTypes: { string }, -- the job names that give it, A to Z
}

local function count(n: unknown): number
	if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then
		return 0
	end
	return math.max(0, math.floor(n))
end

local function tableOf(t: unknown): { [any]: any }
	return if type(t) == "table" then t :: any else {}
end

-- Does this job (or one of its group walk sizes) give this skill?
local function gives(job: any, skillId: string): boolean
	if type(job.skills) == "table" and type(job.skills[skillId]) == "number" then
		return true
	end
	for _, size in tableOf(job.pack) do
		if
			type(size) == "table"
			and type(size.skills) == "table"
			and type(size.skills[skillId]) == "number"
		then
			return true
		end
	end
	return false
end

-- The names of the jobs that give this skill, A to Z.
function WorkHistory.jobsFor(skillId: string, jobs: { [string]: any }): { string }
	local seen: { [string]: boolean } = {}
	local out = {}
	for _, job in jobs do
		if type(job) == "table" and type(job.displayName) == "string" and gives(job, skillId) then
			if not seen[job.displayName] then
				seen[job.displayName] = true
				table.insert(out, job.displayName)
			end
		end
	end
	table.sort(out)
	return out
end

-- (QA, 2026-12-20) The names of the jobs that give this skill and are open at this level: unlocked
-- (`unlockLevel` at most the level) and not awaiting Julie's approval (`pending`). The ones a
-- customer would call the player about now (`callable`, job id -> true) come first, then the
-- rest, each A to Z. A job above the player's level is never named, so Skills → Career's "Your
-- next steps" never suggests Westbridge's work to a Level 10 player. A name shared by several
-- jobs comes once, first if any of them can be called.
function WorkHistory.openJobsFor(
	skillId: string,
	jobs: { [string]: any },
	level: number,
	callable: { [string]: boolean }?
): { string }
	local named: { [string]: boolean } = {} -- name -> callable now
	for id, job in jobs do
		if
			type(job) == "table"
			and type(job.displayName) == "string"
			and not job.pending
			and (job.credential == nil or callable ~= nil and callable[id] == true) -- (Level 14)
			and (type(job.unlockLevel) ~= "number" or job.unlockLevel <= level)
			and gives(job, skillId)
		then
			local now = callable ~= nil and callable[id] == true
			named[job.displayName] = named[job.displayName] == true or now
		end
	end
	local now, later = {}, {}
	for name, isNow in named do
		table.insert(if isNow then now else later, name)
	end
	table.sort(now)
	table.sort(later)
	table.move(later, 1, #later, #now + 1, now)
	return now
end

local function average(rec: any): (number?, number)
	local rated = count(rec.rated)
	if rated <= 0 then
		return nil, 0
	end
	return math.floor(count(rec.qualityTotal) / rated + 0.5), rated
end

-- The Maplewood Professional summary.
function WorkHistory.summary(data: any, skills: { any }, jobs: { [string]: any }): Summary
	local d = tableOf(data)
	local stats = tableOf(d.Stats)
	local skillXp = tableOf(d.SkillXP)

	local customers = 0
	for _, contact in tableOf(d.Contacts) do
		if type(contact) == "table" and count(contact.jobsDone) > 0 then
			customers += 1
		end
	end

	local total = 0
	local top = nil
	for _, skill in skills do
		local xp = count(skillXp[skill.id])
		total += xp
		if xp > 0 and (top == nil or xp > top.xp) then
			top = { id = skill.id, name = skill.name, icon = skill.icon or "", xp = xp }
		end
	end

	local topJob = nil
	for id, n in tableOf(stats.ByJob) do
		local job = jobs[id]
		local c = count(n)
		if type(job) == "table" and type(job.displayName) == "string" and c > 0 then
			if topJob == nil or c > topJob.count or (c == topJob.count and job.displayName < topJob.name) then
				topJob = { id = id, name = job.displayName, count = c }
			end
		end
	end

	local quality, rated = average(tableOf(tableOf(d.SkillStats)[WorkHistory.QUALITY_SKILL]))
	return {
		jobs = count(stats.JobsCompleted),
		earnings = count(stats.LifetimeEarnings),
		tips = count(stats.TipsEarned),
		bank = count(d.Cash),
		perfect = count(stats.PerfectJobs),
		packages = count(stats.PackagesDelivered),
		customers = customers,
		stars = count(d.Stars),
		skillXp = total,
		quality = quality,
		rated = rated,
		topSkill = top,
		topJob = topJob,
	}
end

-- Every skill in Config/Skills order, with its experience and work record (zero for none yet).
function WorkHistory.skills(data: any, skills: { any }, jobs: { [string]: any }): { SkillView }
	local d = tableOf(data)
	local skillXp = tableOf(d.SkillXP)
	local records = tableOf(d.SkillStats)
	local out = {}
	for _, skill in skills do
		local rec = tableOf(records[skill.id])
		local avg, rated = average(rec)
		table.insert(out, {
			id = skill.id,
			name = skill.name,
			icon = skill.icon or "",
			description = skill.description or "",
			xp = count(skillXp[skill.id]),
			jobs = count(rec.jobs),
			rated = rated,
			average = avg,
			perfect = count(rec.perfect),
			jobTypes = WorkHistory.jobsFor(skill.id, jobs),
		})
	end
	return out
end

-- What the Skills app gets: the summary and every skill.
function WorkHistory.view(data: any, skills: { any }, jobs: { [string]: any }, level: number)
	return {
		level = level,
		summary = WorkHistory.summary(data, skills, jobs),
		skills = WorkHistory.skills(data, skills, jobs),
	}
end

return WorkHistory
