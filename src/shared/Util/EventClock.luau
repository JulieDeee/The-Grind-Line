--!strict
-- When each community event happens (Milestone 5A.1). Pure math on real-world UTC seconds, so every
-- server works out the same times with nothing sent between them, and screens count down with
-- Workspace:GetServerTimeNow().
--
-- One run of an event, from its start S (a multiple of the schedule's period after its offset):
--   Upcoming   ... until S (the reminder goes out notifyBefore seconds earlier)
--   Gathering  S .. S + gatherSeconds
--   Active     .. + durationSeconds
--   Completed  .. + completedSeconds, then Upcoming until the next start.

local EventClock = {}

export type Timing = {
	schedule: { period: number, offset: number },
	gatherSeconds: number,
	durationSeconds: number,
	completedSeconds: number,
}

export type Run = {
	start: number, -- the gathering starts
	activeAt: number,
	endsAt: number, -- the activity's time is up
	doneAt: number, -- "Completed" stops showing
}

export type Now = {
	phase: "Upcoming" | "Gathering" | "Active" | "Completed",
	run: Run, -- the run this phase belongs to (Upcoming: the next one)
}

function EventClock.runAt(timing: Timing, start: number): Run
	local activeAt = start + timing.gatherSeconds
	local endsAt = activeAt + timing.durationSeconds
	return { start = start, activeAt = activeAt, endsAt = endsAt, doneAt = endsAt + timing.completedSeconds }
end

-- The latest scheduled start at or before `t`.
function EventClock.lastStart(timing: Timing, t: number): number
	local p, o = timing.schedule.period, timing.schedule.offset
	return math.floor((t - o) / p) * p + o
end

-- Where the event is at time `t`. `override` (Studio testing) is a start time that replaces the
-- schedule until that run is over; before it comes, it's the upcoming run if it's sooner than the
-- scheduled one.
function EventClock.at(timing: Timing, t: number, override: number?): Now
	local run = EventClock.runAt(timing, EventClock.lastStart(timing, t))
	if override and t >= override and t < EventClock.runAt(timing, override).doneAt then
		run = EventClock.runAt(timing, override)
	end
	if t < run.activeAt then
		return { phase = "Gathering", run = run }
	elseif t < run.endsAt then
		return { phase = "Active", run = run }
	elseif t < run.doneAt then
		return { phase = "Completed", run = run }
	end
	local nextStart = run.start + timing.schedule.period
	if override and override > t and override < nextStart then
		nextStart = override
	end
	return { phase = "Upcoming", run = EventClock.runAt(timing, nextStart) }
end

-- The same key for a run on every server.
function EventClock.key(eventId: string, run: Run): string
	return `{eventId}:{math.floor(run.start)}`
end

-- (2026-12-17) Is a run's reminder window open: from notifyBefore seconds before its start until
-- the start? Players are reminded at any point in it, not only as it opens, so someone busy then
-- (on a job, a call ringing), joining late or just loaded still gets theirs.
function EventClock.reminderOpen(notifyBefore: number?, run: Run, t: number): boolean
	return notifyBefore ~= nil and t >= run.start - notifyBefore and t < run.start
end

export type ReminderCandidate = { id: number, on: boolean, free: boolean }

-- Who is reminded now: each player whose reminder is on and who is free, once a run. `sent` (user
-- id -> true) is the run's own record of who has had it, updated here; every player is separate.
function EventClock.toRemind(players: { ReminderCandidate }, sent: { [number]: boolean }): { number }
	local out = {}
	for _, p in players do
		if p.on and p.free and not sent[p.id] then
			sent[p.id] = true
			table.insert(out, p.id)
		end
	end
	return out
end

return EventClock
