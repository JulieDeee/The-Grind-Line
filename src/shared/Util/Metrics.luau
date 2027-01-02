--!strict
-- (Milestone 10.1) What the game measures with Roblox's AnalyticsService (Server/MetricsService):
-- the names and fields of every event, kept inside Roblox's limits. No Roblox APIs, so it's tested
-- with Lune. Measurements only: nothing here changes pay, prices, XP or levels, and nothing is
-- shown to other players. Findings lead to recommendations for approval, never automatic changes.
--
-- Roblox limits (create.roblox.com AnalyticsService, 2026-12): 100 custom event names, 10 funnels,
-- 5 currencies, 20 economy transaction types, 100 item SKUs, 3 custom fields per event and 8,000
-- combinations of their values.

local Levels = if script
	then require(script.Parent.Parent.Config.Levels)
	else (require :: any)("../Config/Levels")

local Metrics = {}

Metrics.CURRENCY = "Cash"

-- Economy events: where cash comes from (Source) and goes (Sink). Transaction types are Roblox's own
-- names (Enum.AnalyticsEconomyTransactionType), so its charts understand them.
Metrics.SOURCE_TYPE = "Gameplay" -- job pay, tips and route pay
Metrics.SINK_TYPE = "Shop" -- the phone's shops

-- Custom events (each name counts once toward the 100). Values in seconds, minutes, cash or 1.
Metrics.EVENTS = {
	JobSeconds = "JobSeconds", -- a finished job: seconds from accepting the call to being paid
	JobWorkSeconds = "JobWorkSeconds", -- the same job: seconds from arriving to the work being done
	JobWaitSeconds = "JobWaitSeconds", -- the same job: seconds held after the work was done (minimum time)
	JobQuit = "JobQuit", -- an accepted job the player quit
	CallAnswer = "CallAnswer", -- a call: Accepted, Declined or Missed (acceptance and popularity)
	CourseStarted = "CourseStarted",
	CourseDropped = "CourseDropped",
	CourseFinished = "CourseFinished",
	Certified = "Certified",
	EventJoined = "EventJoined", -- a community event signed in to
	EventFinished = "EventFinished", -- a community event finished and rewarded
	SessionMinutes = "SessionMinutes", -- one visit, logged when the player leaves
	SessionCash = "SessionCash", -- cash earned in that visit (with SessionMinutes: earnings per hour)
	SessionJobs = "SessionJobs", -- jobs finished in that visit
	DaysAway = "DaysAway", -- days since the last visit, logged on joining (returning players)
	LevelMinutes = "LevelMinutes", -- minutes of play (all visits) when a level was reached
	FeaturedSkillJob = "FeaturedSkillJob", -- (10.3) a job in the featured skill of the day
	WeeklyGoalDone = "WeeklyGoalDone", -- (10.4) an optional weekly goal finished
	-- (Level 15) whole properties (Config/Properties), by property: taken, a stop done, all of it, given up
	PropertyTaken = "PropertyTaken",
	PropertyStop = "PropertyStop",
	PropertyFinished = "PropertyFinished",
	PropertyGivenUp = "PropertyGivenUp",
	PropertyRegular = "PropertyRegular", -- the work regularly: Yes or No
	MetLangford = "MetLangford", -- at his desk for the first time
	-- (Level 17) the player's own company: registered (by kind, and whose name), a contract signed, a visit done, a
	-- contract finished, and a visit or a contract left early, by contract
	CompanyRegistered = "CompanyRegistered",
	CompanySigned = "CompanySigned",
	CompanyVisit = "CompanyVisit",
	CompanyFinished = "CompanyFinished",
	CompanyLeft = "CompanyLeft",
	-- (Level 15) rowing, by course: a finished row (its seconds, and the boat), and one that was stopped (why)
	RowFinished = "RowFinished",
	RowStopped = "RowStopped",
}

-- The level funnel: one step per level (1-10 in Maplewood, Westbridge from 11), up to the highest
-- level in the game. Roblox counts each step once per player, so it shows where players stop.
Metrics.LEVEL_FUNNEL = "Levels"
Metrics.MAX_FUNNEL_LEVEL = Levels.MAX_LEVEL

-- The onboarding funnel (new players only): Roblox's first-time-user chart.
Metrics.ONBOARDING = {
	{ step = 1, name = "Joined" },
	{ step = 2, name = "Answered first call" },
	{ step = 3, name = "Finished first job" },
	{ step = 4, name = "Reached level 2" },
	{ step = 5, name = "Reached level 3" },
}

-- Progression events group levels by district.
Metrics.PROGRESSION_PATH = "Maplewood"

-- How often play time is added to the save (seconds).
Metrics.PLAY_TICK = 30

-- A level as a custom field value ("L1" ... "L10"): few values, so breakdowns stay well inside the
-- 8,000 combinations.
function Metrics.levelField(level: number): string
	return `L{math.clamp(math.floor(level), 1, 99)}`
end

-- Days away as a few bands, for DaysAway's breakdown.
function Metrics.awayBand(days: number): string
	if days < 1 then
		return "Same day"
	elseif days < 2 then
		return "1 day"
	elseif days < 7 then
		return "2-6 days"
	elseif days < 30 then
		return "1-4 weeks"
	end
	return "30+ days"
end

-- Up to three custom fields, in Roblox's keys (Enum.AnalyticsCustomFieldKeys CustomField01-03).
-- Values are strings; nil values are left out.
function Metrics.fields(a: string?, b: string?, c: string?): { [string]: string }
	local out = {}
	if a then
		out.CustomField01 = a
	end
	if b then
		out.CustomField02 = b
	end
	if c then
		out.CustomField03 = c
	end
	return out
end

-- True if a name is safe for Roblox's event and funnel names: not empty, no comma, quote or newline,
-- not starting with "__".
function Metrics.validName(name: unknown): boolean
	return type(name) == "string"
		and #name > 0
		and #name <= 50
		and string.find(name, "[,\"'\n\r]") == nil
		and string.sub(name, 1, 2) ~= "__"
end

-- A finished job's three times (seconds, never negative): accepted -> paid, arrived -> work done,
-- work done -> paid. Times are os.clock(); missing ones count as the paid time.
function Metrics.jobTimes(
	acceptedAt: number,
	startedAt: number?,
	workDoneAt: number?,
	paidAt: number
): (number, number, number)
	local started = startedAt or acceptedAt
	local done = workDoneAt or paidAt
	return math.max(0, paidAt - acceptedAt), math.max(0, done - started), math.max(0, paidAt - done)
end

return Metrics
