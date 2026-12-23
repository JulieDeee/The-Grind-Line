--!strict
-- What the phone's Community app shows (Milestone 5A.4, docs/gameplay/MILESTONE_5A_PLAN.md): an
-- event's live status and countdown, what's coming up, the week's board and the numbers on Fitness. Pure Luau with no requires
-- (Lune tests): the caller passes in the Fitness level info (Config/Fitness.fromXp) and the times.

local Community = {}

-- A run's times (server time), as EventService sends them and Util/EventClock works them out.
export type Times = { start: number, activeAt: number, endsAt: number, doneAt: number }

export type Status = {
	label: "Upcoming" | "Gathering" | "In Progress",
	detail: string, -- "Starts in 12:05", "Run starts in 0:45", "1:23 left"
	seconds: number, -- what the countdown counts down
}

-- 45 -> "0:45", 725 -> "12:05", 3723 -> "1:02:03". Never below 0.
function Community.clock(seconds: number): string
	local s = if seconds == seconds then math.max(0, math.ceil(seconds)) else 0
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Where a run is at `now`. Once its time is up (and while "Completed" shows) the next run is
-- Upcoming: `nextStart` is when that one gathers (Util/EventClock).
-- `noun`: what starts ("Run", the default; "Social" for the Evening Social, Milestone 8.2).
function Community.status(run: Times, now: number, nextStart: number, noun: string?): Status
	if now < run.start then
		local s = run.start - now
		return { label = "Upcoming", detail = `Starts in {Community.clock(s)}`, seconds = s }
	elseif now < run.activeAt then
		local s = run.activeAt - now
		return { label = "Gathering", detail = `{noun or "Run"} starts in {Community.clock(s)}`, seconds = s }
	elseif now < run.endsAt then
		local s = run.endsAt - now
		return { label = "In Progress", detail = `{Community.clock(s)} left`, seconds = s }
	end
	local s = math.max(0, nextStart - now)
	return { label = "Upcoming", detail = `Starts in {Community.clock(s)}`, seconds = s }
end

-- 1350 -> "1,350"
function Community.number(n: number): string
	local whole = math.floor(math.abs(n) + 0.5)
	local s = tostring(whole):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if s:sub(1, 1) == "," then
		s = s:sub(2)
	end
	return (if n < 0 and whole > 0 then "-" else "") .. s
end

-- 17.5 -> "17.5", 18 -> "18"
function Community.speed(speed: number): string
	if math.abs(speed - math.floor(speed + 0.5)) < 0.001 then
		return tostring(math.floor(speed + 0.5))
	end
	return string.format("%.1f", speed)
end

-- How much faster than `base`: 17.5 over 16 -> "+9.4%", 21 -> "+31.3%", 16 -> "0%".
function Community.percentFaster(speed: number, base: number): string
	local p = (speed - base) / base * 100
	if p < 0.05 then
		return "0%"
	end
	-- halves round up (6.25 -> 6.3), the way people expect
	local s = string.format("%.1f", math.floor(p * 10 + 0.5) / 10)
	s = s:gsub("%.0$", "")
	return `+{s}%`
end

-- The level info Config/Fitness.fromXp gives.
export type LevelInfo = {
	level: number,
	xpIntoLevel: number,
	xpForNext: number,
	isMax: boolean,
	speed: number,
}

export type FitnessCard = {
	level: number,
	totalXp: string, -- "1,350"
	fraction: number, -- the progress bar, 0 to 1, between this level's and the next one's threshold
	progress: string, -- "350 / 1,000 XP to Level 5", or the top level's note
	speed: string, -- "17.5"
	faster: string, -- "+9.4%"
	nextUnlock: string, -- "18 at Level 5", or "All speeds unlocked"
	isMax: boolean,
}

-- My Fitness, from the player's total Fitness XP and its level info. `levels` is
-- Config/Fitness.LEVELS ({ xp, speed } per level).
function Community.fitness(
	totalXp: number,
	info: LevelInfo,
	levels: { { xp: number, speed: number } },
	base: number
): FitnessCard
	local nextLevel = levels[info.level + 1]
	local fraction = 1
	local progress = "Top level: your walking speed is at its maximum"
	local nextUnlock = "All speeds unlocked"
	if not info.isMax and nextLevel and info.xpForNext > 0 then
		fraction = math.clamp(info.xpIntoLevel / info.xpForNext, 0, 1)
		progress =
			`{Community.number(info.xpIntoLevel)} / {Community.number(info.xpForNext)} XP to Level {info.level + 1}`
		nextUnlock = `{Community.speed(nextLevel.speed)} at Level {info.level + 1}`
	end
	return {
		level = info.level,
		totalXp = Community.number(totalXp),
		fraction = fraction,
		progress = progress,
		speed = Community.speed(info.speed),
		faster = Community.percentFaster(info.speed, base),
		nextUnlock = nextUnlock,
		isMax = info.isMax,
	}
end

-- Distance covered, from studs (Roblox's usual 1 stud = 0.28 m): 0 -> "0 m", 1050 -> "294 m",
-- 10000 -> "2.8 km".
function Community.distance(studs: number): string
	local metres = math.max(0, (tonumber(studs) or 0) * 0.28)
	if metres >= 1000 then
		return string.format("%.1f km", metres / 1000)
	end
	return `{math.floor(metres + 0.5)} m`
end

-- "5 min", "2 min", "90 s"
function Community.minutes(seconds: number): string
	if seconds >= 60 and seconds % 60 == 0 then
		return `{seconds // 60} min`
	end
	return `{math.floor(seconds)} s`
end

-- When an event's reminders come, before it starts: "5 min", or "5 min and 1 min" for an event with
-- a second one (Config/Events notifyBefore and notifyAgain).
function Community.reminderTimes(first: number?, again: number?): string
	local text = Community.minutes(first or 0)
	return if again then `{text} and {Community.minutes(again)}` else text
end

-- How long until something, in words: 900 -> "in 15 min", 40 -> "in 1 min", 4500 -> "in 1 h 15 min".
-- Minutes round up, so it never says 0.
function Community.inWords(seconds: number): string
	local minutes = math.max(1, math.ceil((if seconds == seconds then seconds else 0) / 60))
	local hours, rest = minutes // 60, minutes % 60
	if hours == 0 then
		return `in {rest} min`
	end
	return if rest == 0 then `in {hours} h` else `in {hours} h {rest} min`
end

-- One coming start of an event, for any screen that lists what's on (the Community app's Coming up;
-- the Calendar later). Worked out from Config/Events, never saved.
export type Coming = {
	id: string,
	name: string,
	startsAt: number, -- server time (UTC seconds)
	meeting: string, -- the meeting point's name
	level: number, -- the level it opens at
	image: string?,
}

-- What Community.upcoming reads of an event (Config/Events.Event).
export type EventLike = {
	id: string,
	displayName: string,
	image: string?,
	requires: { level: number },
	schedule: { period: number, offset: number },
	meetingPoint: { name: string },
}

-- The events' coming starts, soonest first (events that start together keep the list's order).
-- `nextStart` gives an event's next start after `now` (Util/EventClock). Each event comes once, or
-- with `horizon` every start in that many seconds from `now`.
function Community.upcoming(
	events: { EventLike },
	now: number,
	nextStart: (event: any, now: number) -> number,
	horizon: number?
): { Coming }
	local out: { Coming } = {}
	local place: { [Coming]: number } = {}
	for i, event in events do
		local at = nextStart(event, now)
		repeat
			local entry: Coming = {
				id = event.id,
				name = event.displayName,
				startsAt = at,
				meeting = event.meetingPoint.name,
				level = event.requires.level,
				image = event.image,
			}
			if horizon == nil or at <= now + horizon then
				table.insert(out, entry)
				place[entry] = i
			end
			at += math.max(1, event.schedule.period)
		until horizon == nil or at > now + horizon
	end
	table.sort(out, function(a, b)
		if a.startsAt ~= b.startsAt then
			return a.startsAt < b.startsAt
		end
		return place[a] < place[b]
	end)
	return out
end

-- The Fitness XP an event gives: "+65 to 110 XP" when its routes differ, "+65 XP" when they don't,
-- nil for one that gives none.
function Community.fitnessXpText(event: any): string?
	local low, high = math.huge, 0
	local routes: { any } = event.routes or {}
	for _, r in routes do
		local xp = r.rewards.fitnessXp or 0
		low, high = math.min(low, xp), math.max(high, xp)
	end
	if low == math.huge then
		low, high = event.rewards.fitnessXp or 0, event.rewards.fitnessXp or 0
	end
	if high <= 0 then
		return nil
	end
	return if low == high then `+{high} XP` else `+{low} to {high} XP`
end

-- "3 days left", "1 day left": whole days, never below 1.
function Community.daysLeft(seconds: number): string
	local days = math.max(1, math.ceil((tonumber(seconds) or 0) / 86400))
	return `{days} {if days == 1 then "day" else "days"} left`
end

-- Who else is there, in the event's words: "Maya, Theo and you", "Maya and 2 more". `others`: up to
-- three names the server sends; `count`: everyone, `me` among them if they're there.
function Community.whoText(others: { string }, count: number, me: boolean): string
	local names = table.clone(others)
	local more = math.max(0, count - #names - (if me then 1 else 0))
	if more > 0 then
		table.insert(names, `{more} more`)
	end
	if me then
		table.insert(names, if #names == 0 then "just you so far" else "you")
	end
	if #names <= 1 then
		return names[1] or ""
	end
	local last = table.remove(names) :: string
	return `{table.concat(names, ", ")} and {last}`
end

-- The Community Board's lines: the top three and the player (under them if they're lower), or
-- everyone the server sent with `all`. `weekly` is LeaderboardService's view.
export type BoardRow = { rank: number, name: string, jobs: number, me: boolean }
function Community.boardRows(weekly: { [string]: any }, all: boolean): { BoardRow }
	local out: { BoardRow } = {}
	local mine = false
	for i, row in weekly.top or {} do
		local me = row.me == true
		if all or i <= 3 or me then
			mine = mine or me
			table.insert(out, {
				rank = tonumber(row.rank) or i,
				name = if me then "You" else tostring(row.name),
				jobs = tonumber(row.jobs) or 0,
				me = me,
			})
		end
	end
	local me = weekly.me or {}
	local rank, jobs = tonumber(me.rank), tonumber(me.jobs) or 0
	if not mine and rank and jobs > 0 then
		table.insert(out, { rank = rank, name = "You", jobs = jobs, me = true })
	end
	return out
end

-- Where the player is on the board: "You're #4".
function Community.boardPlace(me: { [string]: any }?): string
	local jobs = tonumber(me and me.jobs) or 0
	if me and jobs > 0 and me.rank then
		return `You're #{me.rank}`
	elseif me and jobs > 0 and me.beyond then
		return "Outside the top 100"
	end
	return "Not on the board yet"
end

-- Community runs finished and the distance they covered (studs), over every "Route" event's
-- saved statistics in the event views (EventService). Other kinds of event don't count as runs.
function Community.runTotals(views: { any }): (number, number)
	local completed, distance = 0, 0
	for _, v in views do
		if type(v) == "table" and v.kind == "Route" and type(v.stats) == "table" then
			completed += tonumber(v.stats.completed) or 0
			distance += tonumber(v.stats.distance) or 0
		end
	end
	return completed, distance
end

return Community
