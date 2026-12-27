--!strict
-- The words on the job card (HudController) for a delivery. (Julie, 2026-12-24, on the Dry Goods Run:
-- "the first stop was 4 min timer and then there was a 2nd timer for 2 min im not sure what the issue
-- is") The first line always says what to do now; the second line is the tip and its time, and says so
-- when the full tip is gone.
-- Pure Luau, so Lune tests it.

export type Delivery = {
	step: number,
	steps: number,
	label: string, -- the step's own ("Deliver to {place}", "Shelve the dry goods")
	place: string?, -- where this step's trip goes
	cleared: number,
	needed: number,
	putAway: boolean?, -- boxes put in their places, counted
	packages: number?, -- a route's packages in all (Milestone 7A)
	delivered: number?, -- and handed over so far
	pickup: boolean?, -- a route's next stop is a counter where more is picked up
}

local JobCard = {}

local DOT = "  ·  "

-- "3:12", rounded up, so a tip never runs out at 0:01.
function JobCard.clock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- The tip's line: seconds left for the full tip, and for the smaller one after it.
function JobCard.tip(full: number, smaller: number): string
	if full > 0 then
		return `Full tip: {JobCard.clock(full)} left`
	elseif smaller > 0 then
		return `Full tip missed{DOT}smaller tip: {JobCard.clock(smaller)} left`
	end
	return "No tip now, but they still need it"
end

-- What to do now:
--   "Deliver to 16 Oak Ln"
--   "Step 2 of 5 · Shelve the dry goods (3/5)"
--   "Stop 2 of 4 · Pick up at Sawyer Lumber's checkout"
--   "Stop 3 of 4 · Deliver to Town Hall's reception · 2 packages left"
function JobCard.delivery(d: Delivery): string
	local place = d.place or "the customer"
	if d.packages then
		local stop = `Stop {math.min(d.cleared + 1, d.needed)} of {d.needed}{DOT}`
		if d.pickup then
			return `{stop}Pick up at {place}`
		end
		local left = math.max(0, d.packages - (d.delivered or d.cleared))
		return `{stop}Deliver to {place}{DOT}{left} {if left == 1 then "package" else "packages"} left`
	end
	-- (found and cut, not gsub: a "%" in a name would break a pattern's replacement)
	local at, last = string.find(d.label, "{place}", 1, true)
	local what = if at
		then string.sub(d.label, 1, at - 1) .. place .. string.sub(d.label, last :: number + 1)
		else d.label
	if d.putAway then
		what ..= ` ({d.cleared}/{d.needed})`
	end
	return if d.steps > 1 then `Step {d.step} of {d.steps}{DOT}{what}` else what
end

-- (Level 12) Orders taken from a counter to parked cars, a box at a time (some orders are two boxes).
-- The step's stops take turns, counter then car, so two stops are one box; `stop` is the next one's name:
--   "Box 2 of 8 · Pick it up at the order counter"
--   "Box 2 of 8 · Load it into the blue sedan"
function JobCard.order(cleared: number, needed: number, stop: string?): string
	local boxes = math.max(1, needed // 2)
	local loading = cleared % 2 == 1
	return `Box {math.min(cleared // 2 + 1, boxes)} of {boxes}{DOT}{if loading
		then `Load it into {stop or "the car"}`
		else `Pick it up at {stop or "the counter"}`}`
end

-- (Level 14) A course under way (Util/TrainingRules.view):
--   "Stage 2 of 3 · Put the drums up on the first shelf · 1 of 3"
function JobCard.course(view: { [string]: any }): string
	return `Stage {view.stage} of {#view.stages}{DOT}{view.say}{DOT}{view.done} of {view.of}`
end

return JobCard
