--!strict
-- The rules for achievements (Milestone 5A.5, Config/Achievements): which statistics they read,
-- when one is earned, progress toward it, and the collection's totals. Pure Luau with no requires
-- and no Roblox APIs (the list comes in as an argument), so the server, the clients and Lune all use
-- the same.
--
-- Ownership is saved as data.Achievements[id] = { At = os.time() of the unlock, Backfilled = true
-- when it was credited on joining for what the player did before }. Nothing here ever removes an
-- entry or changes its time: once earned, always earned.

local AchievementLogic = {}

export type Owned = { At: number, Backfilled: boolean? }

type AchievementLike = {
	id: string,
	requirement: { stat: string, count: number, unit: string, units: string },
}

export type Progress = {
	current: number, -- capped at the target
	target: number,
	fraction: number, -- 0 to 1
	text: string, -- "3 / 5 runs"
	left: number, -- still to do
}

local function count(n: unknown): number
	if type(n) ~= "number" or n ~= n then
		return 0
	end
	return math.max(0, math.floor(n))
end

-- The statistics achievements can ask for, each read from one exact record in the save so nothing
-- else counts towards it.
--   RunningClubRuns: Running Club runs the server confirmed as finished (EventService adds to
--   Events.<club>.Completed once per run), the Maplewood and (12ad) Westbridge clubs together.
--   Not Fitness XP or the Fitness level, and not any other event or fitness activity: a new one
--   keeps its own record and its own statistic.
-- (Milestone 8.2) Community:
--   RunsTogether: Running Club runs finished when at least one other player finished the same run
--     (Events.<club>.Together, once per run), both clubs.
--   EveningSocials: Evening Socials stayed at to the end (Events.EveningSocial.Completed).
--   CommunityActivities: how many of the two scheduled activities (a Running Club run, either
--     club; an Evening Social) the player has finished at least once (0, 1 or 2).
-- (Work medals, Julie 2026-12-23) counts the save has kept since long before these medals, so
-- past work counts:
--   JobsFinished: jobs finished and paid (Stats.JobsCompleted, ReputationService), any job.
--   PerfectJobs: jobs finished at 100% quality, "Perfect" (Stats.PerfectJobs).
--   PackagesDelivered: packages delivered on routes, finished or not (Stats.PackagesDelivered).
--   GoalWeeks: weeks with all of that week's goals done (Goals.Weeks, Milestone 10.4 on).
local function eventCount(data: any, eventId: string, field: string): number
	local events = if type(data) == "table" then data.Events else nil
	local record = if type(events) == "table" then events[eventId] else nil
	return count(if type(record) == "table" then record[field] else nil)
end

-- One saved number (data[record][field]); 0 if it isn't there (a save from before it).
local function savedCount(data: any, record: string, field: string): number
	local r = if type(data) == "table" then data[record] else nil
	return count(if type(r) == "table" then r[field] else nil)
end

-- (12ad) The Running Clubs' saved records (Config/Events ids; a Lune test keeps this the same as
-- Events.RUNNING_CLUBS).
AchievementLogic.RUNNING_CLUBS = { "RunningClub", "WestbridgeRunningClub" }

local function clubCount(data: any, field: string): number
	local total = 0
	for _, id in AchievementLogic.RUNNING_CLUBS do
		total += eventCount(data, id, field)
	end
	return total
end

AchievementLogic.STATS = {
	RunningClubRuns = function(data: any): number
		return clubCount(data, "Completed")
	end,
	RunsTogether = function(data: any): number
		return clubCount(data, "Together")
	end,
	EveningSocials = function(data: any): number
		return eventCount(data, "EveningSocial", "Completed")
	end,
	CommunityActivities = function(data: any): number
		return math.min(clubCount(data, "Completed"), 1)
			+ math.min(eventCount(data, "EveningSocial", "Completed"), 1)
	end,
	JobsFinished = function(data: any): number
		return savedCount(data, "Stats", "JobsCompleted")
	end,
	PerfectJobs = function(data: any): number
		return savedCount(data, "Stats", "PerfectJobs")
	end,
	PackagesDelivered = function(data: any): number
		return savedCount(data, "Stats", "PackagesDelivered")
	end,
	-- (Home buying, 2026-12-27) the homes they own now, never the studio
	HomesOwned = function(data: any): number
		local homes = if type(data) == "table" then data.Homes else nil
		local owned = if type(homes) == "table" then homes.Owned else nil
		local n = 0
		for _ in if type(owned) == "table" then owned else {} do
			n += 1
		end
		return n
	end,
	-- (Level 17) the companies they have (Util/CompanyRules)
	CompaniesOwned = function(data: any): number
		local saved = if type(data) == "table" then data.Companies else nil
		local list = if type(saved) == "table" then saved.List else nil
		local n = 0
		for _, company in if type(list) == "table" then list else {} do
			n += if type(company) == "table" then 1 else 0
		end
		return n
	end,
	GoalWeeks = function(data: any): number
		return savedCount(data, "Goals", "Weeks")
	end,
	-- (Level 15) rows the server saw finished (Util/RowingRules)
	RowsFinished = function(data: any): number
		return savedCount(data, "Rowing", "Rows")
	end,
} :: { [string]: (data: any) -> number }

-- (Level 11) How many of `customers` (Config/NPCs ids) the player has finished a job for: any of
-- the customer's jobs (`npcs[id].jobs`) finished at least once in the saved jobs by job
-- (Stats.ByJob). The NPCs come in as an argument, as the achievement list does. (Level 16) A job two of them call
-- about (Dog Visits) counts for neither: the saved jobs don't tell whose it was.
function AchievementLogic.customersServed(
	data: any,
	customers: { string },
	npcs: { [string]: { jobs: { string } } }
): number
	local stats = if type(data) == "table" then data.Stats else nil
	local byJob = if type(stats) == "table" then stats.ByJob else nil
	if type(byJob) ~= "table" then
		return 0
	end
	local callers: { [string]: number } = {}
	for _, id in customers do
		for _, jobId in if npcs[id] then npcs[id].jobs else {} do
			callers[jobId] = (callers[jobId] or 0) + 1
		end
	end
	local served = 0
	for _, id in customers do
		local npc = npcs[id]
		for _, jobId in if npc then npc.jobs else {} do
			if count(byJob[jobId]) > 0 and callers[jobId] == 1 then
				served += 1
				break
			end
		end
	end
	return served
end

-- Every statistic's current value. `extra`: statistics the server works out from other configs
-- (PlayerLevel, from TotalXP and Config/Levels), which this module can't require.
function AchievementLogic.stats(data: any, extra: { [string]: number }?): { [string]: number }
	local out = {}
	for id, read in AchievementLogic.STATS do
		out[id] = read(data)
	end
	for id, n in extra or {} do
		out[id] = count(n)
	end
	return out
end

-- Has `stats` reached this achievement's requirement?
function AchievementLogic.met(a: AchievementLike, stats: { [string]: number }): boolean
	return count(stats[a.requirement.stat]) >= a.requirement.count
end

-- Unlocks every achievement in `list` whose requirement is met and that isn't owned yet, at `now`
-- (os.time()). `backfilled`: credited on joining for what the player did before. Never touches one
-- already owned. Returns the ids newly unlocked, in list order.
function AchievementLogic.unlock(
	data: any,
	list: { AchievementLike },
	now: number,
	backfilled: boolean,
	extra: { [string]: number }?
): { string }
	if type(data.Achievements) ~= "table" then
		data.Achievements = {}
	end
	local owned = data.Achievements
	local stats = AchievementLogic.stats(data, extra)
	local new = {}
	for _, a in list do
		if owned[a.id] == nil and AchievementLogic.met(a, stats) then
			owned[a.id] = { At = now, Backfilled = if backfilled then true else nil }
			table.insert(new, a.id)
		end
	end
	return new
end

-- A count with commas: "1,000" (the medals' descriptions write it so).
local function commas(n: number): string
	local s = string.reverse((string.gsub(string.reverse(tostring(count(n))), "(%d%d%d)", "%1,")))
	return if string.sub(s, 1, 1) == "," then string.sub(s, 2) else s
end

-- Progress toward one achievement.
function AchievementLogic.progress(a: AchievementLike, stats: { [string]: number }): Progress
	local target = a.requirement.count
	local current = math.min(count(stats[a.requirement.stat]), target)
	local units = if target == 1 then a.requirement.unit else a.requirement.units
	return {
		current = current,
		target = target,
		fraction = if target > 0 then current / target else 1,
		text = `{commas(current)} / {commas(target)} {units}`,
		left = target - current,
	}
end

-- How much of the collection is owned: (unlocked, total, percent). The percent rounds to the
-- nearest whole number but only reads 100 when every one is earned.
function AchievementLogic.summary(
	list: { AchievementLike },
	owned: { [string]: any }?
): (number, number, number)
	local unlocked = 0
	for _, a in list do
		if owned and owned[a.id] ~= nil then
			unlocked += 1
		end
	end
	local total = #list
	if total == 0 then
		return 0, 0, 0
	end
	local percent = math.floor(unlocked / total * 100 + 0.5)
	if unlocked < total then
		percent = math.min(percent, 99)
	end
	return unlocked, total, percent
end

-- The achievements in `list` the save holds: id -> { at, backfilled } (the shape Util/MedalView
-- takes). Ids no longer in the list are left out.
function AchievementLogic.owned(
	data: any,
	list: { AchievementLike }
): { [string]: { at: number, backfilled: boolean } }
	local owned = {}
	local saved = if type(data) == "table" and type(data.Achievements) == "table"
		then data.Achievements
		else {}
	for _, a in list do
		local o = saved[a.id]
		if type(o) == "table" then
			owned[a.id] = { at = count(o.At), backfilled = o.Backfilled == true }
		end
	end
	return owned
end

-- What the client gets: owned achievements ({ at, backfilled }) and the statistics, copied so the
-- save itself never leaves the server.
function AchievementLogic.view(
	data: any,
	list: { AchievementLike },
	extra: { [string]: number }?
): { [string]: any }
	return {
		loaded = type(data) == "table",
		owned = AchievementLogic.owned(data, list),
		stats = AchievementLogic.stats(data, extra),
	}
end

-- The single notice for achievements credited on joining (never one per achievement).
function AchievementLogic.backfillText(names: { string }): string
	if #names == 1 then
		return `{names[1]} unlocked for your past progress`
	end
	return `{#names} achievements unlocked for your past progress`
end

return AchievementLogic
