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
--
-- (Gameplay 12ad) An event with routes (the Running Clubs) takes them in turn, one a run, by run
-- number: the runs since the schedule's offset, so every server agrees. A run's Active phase is
-- its own route's time limit.

local EventClock = {}

export type Timing = {
	schedule: { period: number, offset: number },
	gatherSeconds: number,
	durationSeconds: number,
	completedSeconds: number,
	-- (12ad) the routes taken in turn, each with its own durationSeconds (Config/Events Route)
	routes: { any }?,
}

export type Run = {
	start: number, -- the gathering starts
	activeAt: number,
	endsAt: number, -- the activity's time is up
	doneAt: number, -- "Completed" stops showing
	route: number?, -- (12ad) which of the event's routes this run takes (nil: no routes)
}

export type Now = {
	phase: "Upcoming" | "Gathering" | "Active" | "Completed",
	run: Run, -- the run this phase belongs to (Upcoming: the next one)
}

-- (12ad) Which of the routes the run starting at `start` takes: its run number (whole periods
-- since the offset) round the list. nil for an event without routes.
function EventClock.routeAt(timing: Timing, start: number): number?
	local routes = timing.routes
	if not routes or #routes == 0 then
		return nil
	end
	local n = math.floor((start - timing.schedule.offset) / timing.schedule.period)
	return n % #routes + 1
end

-- One run from its start. `route` (Studio testing) picks the route instead of the turn.
function EventClock.runAt(timing: Timing, start: number, route: number?): Run
	local index = route or EventClock.routeAt(timing, start)
	local option = if index and timing.routes then timing.routes[index] else nil
	local duration = if option and option.durationSeconds
		then option.durationSeconds
		else timing.durationSeconds
	local activeAt = start + timing.gatherSeconds
	local endsAt = activeAt + duration
	return {
		start = start,
		activeAt = activeAt,
		endsAt = endsAt,
		doneAt = endsAt + timing.completedSeconds,
		route = if option then index else nil,
	}
end

-- The latest scheduled start at or before `t`.
function EventClock.lastStart(timing: Timing, t: number): number
	local p, o = timing.schedule.period, timing.schedule.offset
	return math.floor((t - o) / p) * p + o
end

-- Where the event is at time `t`. `override` (Studio testing) is a start time that replaces the
-- schedule until that run is over; before it comes, it's the upcoming run if it's sooner than the
-- scheduled one. `overrideRoute` (12ad): the route that test run takes (its turn's otherwise).
function EventClock.at(timing: Timing, t: number, override: number?, overrideRoute: number?): Now
	local run = EventClock.runAt(timing, EventClock.lastStart(timing, t))
	if override and t >= override and t < EventClock.runAt(timing, override, overrideRoute).doneAt then
		run = EventClock.runAt(timing, override, overrideRoute)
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
		return { phase = "Upcoming", run = EventClock.runAt(timing, override, overrideRoute) }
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
