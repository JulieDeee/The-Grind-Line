--!strict
-- When each community event happens (Milestone 5A.1). Pure math on real-world UTC seconds, so every
-- server works out the same times with nothing sent between them, and screens count down with
-- Workspace:GetServerTimeNow().
--
-- One run of an event, from its start S (a multiple of the schedule's period after its offset):
--   Upcoming   ... until S (the reminder goes out notifyBefore seconds earlier, and
--              (2026-12-23) again notifyAgain seconds earlier)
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

-- (2026-12-23, Julie: "a small notice for 10 sec or so and then maybe another notice 1 min before
-- the run starts") Which of a run's two notices is due at `t`: 2 from notifyAgain seconds before
-- the start, 1 from notifyBefore seconds before it, 0 before that, once it has started, and for an
-- event without reminders. Only the latest is ever shown: a first notice still waiting when the
-- second is due is never shown.
function EventClock.noticeDue(notifyBefore: number?, notifyAgain: number?, run: Run, t: number): number
	if not EventClock.reminderOpen(notifyBefore, run, t) then
		return 0
	end
	return if notifyAgain and t >= run.start - notifyAgain then 2 else 1
end

-- `free`: the player can take part (a loaded save and the event's level). A job or a call no
-- longer holds a notice back: the screen shows it beside the job, once a ringing call or the job's
-- reward card has gone.
export type ReminderCandidate = { id: number, on: boolean, free: boolean }
export type Offer = { stage: number, at: number }

-- Who gets the `due` notice now: each player whose reminder is on and who can take part, whose
-- screen hasn't shown it yet (`shown`: user id -> the latest notice their screen said it showed;
-- the screen says so, so a notice that never reached the screen is offered again). `offered`
-- (user id -> the last offer) keeps it to one offer every `resend` seconds. Both are the run's own
-- record, updated here; every player is separate.
function EventClock.toRemind(
	players: { ReminderCandidate },
	shown: { [number]: number },
	offered: { [number]: Offer },
	due: number,
	t: number,
	resend: number
): { number }
	local out = {}
	if due <= 0 then
		return out
	end
	for _, p in players do
		local last = offered[p.id]
		if
			p.on
			and p.free
			and (shown[p.id] or 0) < due
			and (last == nil or last.stage < due or t - last.at >= resend)
		then
			offered[p.id] = { stage = due, at = t }
			table.insert(out, p.id)
		end
	end
	return out
end

-- What a player's screen says it showed counts only if that notice is due now: never a later one,
-- and never after the start.
function EventClock.noticeShown(shown: { [number]: number }, id: number, stage: number, due: number)
	if (stage == 1 or stage == 2) and stage <= due and (shown[id] or 0) < stage then
		shown[id] = stage
	end
end

return EventClock
