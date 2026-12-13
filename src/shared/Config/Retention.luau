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

----------------------------------------------------------------------------------------------------
-- Weekly Goals (10.4): three optional goals each week (Monday 00:00 UTC, the Community Board's
-- weeks), the same for everyone. Progress comes only from what the server already confirms: a
-- finished, paid assignment (once per job), a community event finished and rewarded (once per run),
-- an assignment counted toward a course (once per job). An unfinished week just ends: nothing is
-- lost, there's no streak, and the goals never change career progress, pay or XP.
-- Finishing all three in a week: the week counts toward the profile emblem, and the next piece on
-- the reward track (existing shop items; cosmetic only) is given, once per week.
----------------------------------------------------------------------------------------------------

export type Goal = {
	id: string,
	kinds: { string }, -- what counts: "Job", "Excellent", "Perfect", "Featured", "Course", "Event"
	target: number,
	text: string,
}

-- One goal from each slot each week, in turn.
Retention.WEEKLY_SLOTS = {
	-- work
	{
		{ id = "Jobs8", kinds = { "Job" }, target = 8, text = "Finish 8 assignments" },
		{ id = "Jobs10", kinds = { "Job" }, target = 10, text = "Finish 10 assignments" },
		{ id = "Jobs6", kinds = { "Job" }, target = 6, text = "Finish 6 assignments" },
	},
	-- quality
	{
		{
			id = "Excellent3",
			kinds = { "Excellent" },
			target = 3,
			text = "Earn Excellent or better on 3 assignments",
		},
		{ id = "Perfect2", kinds = { "Perfect" }, target = 2, text = "Earn Perfect on 2 assignments" },
		{
			id = "Excellent4",
			kinds = { "Excellent" },
			target = 4,
			text = "Earn Excellent or better on 4 assignments",
		},
	},
	-- community and growth
	{
		{ id = "Event1", kinds = { "Event" }, target = 1, text = "Take part in a community event" },
		{
			id = "Growth2",
			kinds = { "Course", "Featured" },
			target = 2,
			text = "Finish 2 assignments for a training course or in the day's featured skill",
		},
		{
			id = "Featured2",
			kinds = { "Featured" },
			target = 2,
			text = "Finish 2 assignments in the day's featured skill",
		},
	},
} :: { { Goal } }

-- The reward track: one existing shop piece per completed week, in order, skipping any already
-- owned. Cosmetic only (clothing, accessories, furniture). After the track, weeks still count
-- toward the emblem.
Retention.WEEKLY_REWARDS = {
	"ThreadsSunglasses",
	"NaturalRetreatPottedFern",
	"ThreadsBeanie",
	"UrbanLivingSkylinePrint",
	"ThreadsCanvasBackpack",
	"ModernComfortFloorLamp",
}

-- The week's three goals (`weekIndex`: Util/Leaderboards.weekIndex).
function Retention.goalsFor(weekIndex: number): { Goal }
	local out = {}
	for _, slot in Retention.WEEKLY_SLOTS do
		table.insert(out, slot[weekIndex % #slot + 1])
	end
	return out
end

local function tableOf(v: any): { [any]: any }
	return if type(v) == "table" then v else {}
end

-- The saved weekly state for this week, starting a new week if the saved one is older (in place).
-- Saved shape: { Week, Progress = { goalId -> n }, Done = { goalId -> true }, Completed, Weeks,
-- Rewards = { itemId } }.
function Retention.weekState(data: any, weekKey: string): { [string]: any }
	local g = tableOf(data.Goals)
	data.Goals = g
	if g.Week ~= weekKey then
		g.Week = weekKey
		g.Progress = {}
		g.Done = {}
		g.Seen = {}
		g.Completed = false
	end
	g.Progress = tableOf(g.Progress)
	g.Done = tableOf(g.Done)
	g.Weeks = if type(g.Weeks) == "number" then g.Weeks else 0
	g.Rewards = tableOf(g.Rewards)
	return g
end

-- Records one thing that happened (in place): `kinds` is everything it was (a perfect job: "Job",
-- "Excellent", "Perfect"). Each goal counts it at most once; `key` (the job's call id) also stops
-- a second report of the same job counting again (a course counted after the job was recorded).
-- Returns the goals newly done, and true if this finished all three for the first time this week
-- (Completed and Weeks change in the same save change, so a week can never count twice).
function Retention.record(
	data: any,
	weekKey: string,
	weekIndex: number,
	kinds: { string },
	key: string?
): ({ Goal }, boolean)
	local g = Retention.weekState(data, weekKey)
	g.Seen = tableOf(g.Seen)
	local newly = {}
	local goals = Retention.goalsFor(weekIndex)
	for _, goal in goals do
		local matches = false
		for _, kind in kinds do
			if table.find(goal.kinds, kind) then
				matches = true
			end
		end
		if matches and not g.Done[goal.id] and not (key and g.Seen[goal.id] == key) then
			if key then
				g.Seen[goal.id] = key
			end
			g.Progress[goal.id] = math.min(goal.target, (tonumber(g.Progress[goal.id]) or 0) + 1)
			if g.Progress[goal.id] >= goal.target then
				g.Done[goal.id] = true
				table.insert(newly, goal)
			end
		end
	end
	local all = true
	for _, goal in goals do
		if not g.Done[goal.id] then
			all = false
		end
	end
	local finished = all and not g.Completed
	if finished then
		g.Completed = true
		g.Weeks += 1
	end
	return newly, finished
end

-- The next reward on the track the player doesn't own (`owns(itemId)`), or nil.
function Retention.nextReward(owns: (string) -> boolean): string?
	for _, id in Retention.WEEKLY_REWARDS do
		if not owns(id) then
			return id
		end
	end
	return nil
end

-- What the Community app shows: the week's goals with progress, and the totals.
function Retention.view(data: any, weekKey: string, weekIndex: number, endsIn: number): { [string]: any }
	local g = tableOf(data.Goals)
	local current = g.Week == weekKey
	local rows = {}
	for _, goal in Retention.goalsFor(weekIndex) do
		local n = if current then tonumber(tableOf(g.Progress)[goal.id]) or 0 else 0
		table.insert(rows, {
			id = goal.id,
			text = goal.text,
			progress = math.min(n, goal.target),
			target = goal.target,
			done = current and tableOf(g.Done)[goal.id] == true,
		})
	end
	return {
		goals = rows,
		completed = current and g.Completed == true,
		weeks = if type(g.Weeks) == "number" then g.Weeks else 0,
		endsIn = endsIn,
	}
end

return Retention
