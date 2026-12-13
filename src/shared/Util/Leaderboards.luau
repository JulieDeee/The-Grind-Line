--!strict
-- Leaderboards (Milestone 8.3; docs/gameplay/MILESTONE_8_PLAN.md, section 6): the rules, as pure
-- Luau for Lune. LeaderboardService does the DataStore work.
--
-- Two boards, both recognition only (no cash, XP or anything else for a place on them):
--   * Lifetime Professional XP (the sum of every skill's experience): never resets. Written to one
--     OrderedDataStore, PROFESSIONAL_STORE, key "User_<UserId>". Roblox's player list shows it in
--     its Friends and Global tabs once the store is registered in Creator Hub.
--   * This week's finished assignments: the Community Board in the Community Center and the
--     Community app, the same in every server (experience-wide, offline players included). One
--     OrderedDataStore, WEEKLY_STORE, key "User_<UserId>": the value carries the week as well as
--     the count (encode: weeks since the board began x 1,000,000 + jobs, under 2^31 for 40 years), so this week's entries are read with a
--     value range (range) and last week's simply fall below it. A week starts Monday 00:00 UTC.
--     One fixed store and key pattern, so one RTBF template covers it and old weeks never pile up. Only jobs JobService confirms as finished count (one per job: a delivery
--     route is one, however many packages); abandoned jobs, partial routes and community activities
--     never do. The count is kept in the save too (Weekly), so it follows the player between servers
--     and the store is only ever written from it.
-- Lifetime statistics (Stats.JobsCompleted and the rest) are never touched here.

local Leaderboards = {}

Leaderboards.PROFESSIONAL_STORE = "ProfessionalXP"
Leaderboards.WEEKLY_STORE = "WeeklyJobs"
Leaderboards.SCALE = 1000000 -- a week's count is below this (MAX_JOBS)
Leaderboards.MAX_JOBS = 999999
-- The week the board began (Monday 2026-12-07): its week number in the weekly store is 1.
Leaderboards.FIRST_WEEK = 2970

local function slot(t: number): number
	return math.floor((t - 4 * 86400) / (7 * 86400)) - Leaderboards.FIRST_WEEK + 1
end
Leaderboards.TOP = 10 -- on the Community Board
Leaderboards.READ = 100 -- read for ranks (one page); a player further down sees "outside the top 100"
Leaderboards.WRITE_EVERY = 60 -- seconds between a player's writes, at most
Leaderboards.READ_EVERY = 300 -- seconds between this server's board reads

local DAY = 86400
local WEEK = 7 * DAY
-- 1970-01-05 00:00 UTC, the first Monday after the Unix epoch (a Thursday)
local MONDAY = 4 * DAY

function Leaderboards.keyFor(userId: number): string
	return `User_{userId}`
end

-- The user id in a store key ("User_123" -> 123), or nil.
function Leaderboards.userIdOf(key: unknown): number?
	if type(key) ~= "string" then
		return nil
	end
	local digits = string.match(key, "^User_(%d+)$")
	return if digits then tonumber(digits) else nil
end

-- Weeks since the first Monday, and when this one started and ends (server time, UTC).
function Leaderboards.weekIndex(t: number): number
	return math.floor((t - MONDAY) / WEEK)
end

function Leaderboards.weekStart(t: number): number
	return MONDAY + Leaderboards.weekIndex(t) * WEEK
end

function Leaderboards.weekEnd(t: number): number
	return Leaderboards.weekStart(t) + WEEK
end

-- The civil date (UTC) of a day count since 1970-01-01 (Howard Hinnant's algorithm).
local function civil(days: number): (number, number, number)
	local z = days + 719468
	local era = math.floor(z / 146097)
	local doe = z - era * 146097
	local yoe =
		math.floor((doe - math.floor(doe / 1460) + math.floor(doe / 36524) - math.floor(doe / 146096)) / 365)
	local y = yoe + era * 400
	local doy = doe - (365 * yoe + math.floor(yoe / 4) - math.floor(yoe / 100))
	local mp = math.floor((5 * doy + 2) / 153)
	local d = doy - math.floor((153 * mp + 2) / 5) + 1
	local m = if mp < 10 then mp + 3 else mp - 9
	if m <= 2 then
		y += 1
	end
	return y, m, d
end

local function isLeap(y: number): boolean
	return (y % 4 == 0 and y % 100 ~= 0) or y % 400 == 0
end

local function dayOfYear(y: number, m: number, d: number): number
	local before = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334 }
	return before[m] + d + (if m > 2 and isLeap(y) then 1 else 0)
end

-- The ISO week (year and number) of the week holding `t`: the week's Thursday decides the year.
function Leaderboards.isoWeek(t: number): (number, number)
	local thursday = math.floor(Leaderboards.weekStart(t) / DAY) + 3
	local y, m, d = civil(thursday)
	return y, math.floor((dayOfYear(y, m, d) - 1) / 7) + 1
end

-- "2026_50": the week's saved key (the save's Weekly.Week and the store's name).
function Leaderboards.weekKey(t: number): string
	local y, w = Leaderboards.isoWeek(t)
	return string.format("%04d_%02d", y, w)
end

-- The weekly store's value for `jobs` finished in the week holding `t`.
function Leaderboards.encode(t: number, jobs: number): number
	return slot(t) * Leaderboards.SCALE + math.clamp(math.floor(jobs), 0, Leaderboards.MAX_JOBS)
end

-- The jobs in a stored value if it's from the week holding `t`, else 0.
function Leaderboards.decode(value: unknown, t: number): number
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	if math.floor(value / Leaderboards.SCALE) ~= slot(t) then
		return 0
	end
	return value % Leaderboards.SCALE
end

-- GetSortedAsync's minValue and maxValue for the week holding `t` (at least one job).
function Leaderboards.range(t: number): (number, number)
	local base = slot(t) * Leaderboards.SCALE
	return base + 1, base + Leaderboards.MAX_JOBS
end

local function count(n: unknown): number
	if type(n) ~= "number" or n ~= n or n < 0 or n == math.huge then
		return 0
	end
	return math.floor(n)
end

-- Lifetime Professional XP: every skill's experience added up (the skills in `skills`, so a
-- removed skill's leftover experience doesn't count).
function Leaderboards.professionalXp(data: any, skills: { { id: string } }): number
	local xp = if type(data) == "table" and type(data.SkillXP) == "table" then data.SkillXP else {}
	local total = 0
	for _, skill in skills do
		total += count(xp[skill.id])
	end
	return total
end

-- This week's finished assignments from the save (0 if the record is from another week).
function Leaderboards.weekCount(data: any, t: number): number
	local weekly = if type(data) == "table" then data.Weekly else nil
	if type(weekly) ~= "table" or weekly.Week ~= Leaderboards.weekKey(t) then
		return 0
	end
	return count(weekly.Jobs)
end

-- One more finished assignment this week (a new week starts the count again). Returns the count.
function Leaderboards.addJob(data: any, t: number): number
	local key = Leaderboards.weekKey(t)
	local weekly = data.Weekly
	if type(weekly) ~= "table" or weekly.Week ~= key then
		weekly = { Week = key, Jobs = 0 }
		data.Weekly = weekly
	end
	weekly.Jobs = count(weekly.Jobs) + 1
	return weekly.Jobs
end

-- What to store over `old` (UpdateAsync): `new` only if it's higher, else nil (keep `old`). Both
-- boards only go up (lifetime XP; this week's count, and a later week's value is always higher),
-- so a late retry from another server can never put an older, lower score over a newer one.
function Leaderboards.keepHigher(old: unknown, new: number): number?
	if type(old) == "number" and old >= new then
		return nil
	end
	return new
end

export type Entry = { userId: number, value: number }

-- The store's page with this server's players put in from their saves (fresher than the last read):
-- highest first, ties by user id so the order never jumps about. Zeros are left out.
function Leaderboards.merge(read: { Entry }, live: { [number]: number }): { Entry }
	local byId: { [number]: number } = {}
	for _, e in read do
		byId[e.userId] = math.max(byId[e.userId] or 0, count(e.value))
	end
	for userId, value in live do
		byId[userId] = count(value) -- the save is the truth for a player who's here
	end
	local list: { Entry } = {}
	for userId, value in byId do
		if value > 0 then
			table.insert(list, { userId = userId, value = value })
		end
	end
	table.sort(list, function(a, b)
		if a.value ~= b.value then
			return a.value > b.value
		end
		return a.userId < b.userId
	end)
	return list
end

-- A player's place in a merged list (1 is first), with ties sharing a place: nil if not on it.
function Leaderboards.rank(list: { Entry }, userId: number): number?
	local place = 0
	local last = nil
	for i, e in list do
		if e.value ~= last then
			place = i
			last = e.value
		end
		if e.userId == userId then
			return place
		end
	end
	return nil
end

-- "Resets in 3 days" / "Resets in 5 hours" / "Resets in 12 min".
function Leaderboards.resetsIn(t: number): string
	local left = math.max(0, Leaderboards.weekEnd(t) - t)
	if left >= 2 * DAY then
		return `Resets in {math.floor(left / DAY)} days`
	elseif left >= 2 * 3600 then
		return `Resets in {math.floor(left / 3600)} hours`
	end
	return `Resets in {math.max(1, math.ceil(left / 60))} min`
end

return Leaderboards
