--!strict
-- (Level 15, off; Department 12) What the phone and the job card say about a whole property, done in stops
-- (docs/gameplay/WHOLE_PROPERTIES_SERVER.md; the plan Julie approved is LEVEL_15_IDEAS.md, section 1).
-- Every amount is the server's: nothing here knows what a stop pays.
--
-- Pure Luau, no Roblox APIs, so Lune can test it.

local PropertyPages = {}

export type Stop = { jobId: string, name: string, pay: number, xp: number, done: boolean }
-- PropertyRules.view
export type Property = {
	id: string,
	name: string,
	npcId: string,
	stops: { Stop },
	done: number,
	of: number,
	pay: number, -- all of them, before tips
	xp: number,
	left: number, -- the ones not done yet
}
-- JobService's `info.stop` and the reward's: this stop, which one it is of how many
export type At = {
	id: string,
	name: string,
	stop: string,
	at: number,
	of: number,
	total: number,
	free: boolean?, -- on the way there: it can still be put aside for nothing
}
export type Money = (amount: number) -> string
export type Row = { name: string, pay: string?, done: boolean?, now: boolean? }

PropertyPages.LATER = "Carry on later"

local function stops(n: number): string
	return if n == 1 then "1 stop" else `{n} stops`
end
PropertyPages.stops = stops
-- All of them: "All 3", or "Both" of two.
local function every(n: number): string
	return if n == 2 then "Both" else `All {n}`
end
function PropertyPages.every(n: number): string
	return `{every(n)} stops`
end

-- Which stop: "Stop 2 of 3".
function PropertyPages.at(stop: At): string
	return `Stop {stop.at} of {stop.of}`
end

-- On the reward: "2 of 3 stops done", and at the end "All 3 stops done" ("Both stops done").
function PropertyPages.done(stop: At): string
	return if stop.at >= stop.of then `{every(stop.of)} stops done` else `{stop.at} of {stop.of} stops done`
end

-- And with the last one, what they all paid (each stop's tip came on top): its words and the amount.
function PropertyPages.all(stop: At, cash: Money): (string?, string?)
	if stop.at < stop.of then
		return nil, nil
	end
	return `{every(stop.of)}, before tips`, cash(stop.total)
end

-- The call. The first stop's pay is the big number, as it's the next thing they'd earn; every stop and all of
-- them together go with it. The stop it starts with comes first, then the others in their order.
function PropertyPages.call(
	property: Property,
	jobId: string,
	cash: Money
): {
	name: string,
	tag: string,
	first: string,
	all: string,
	allName: string,
	allPay: string,
	rows: { Row },
}
	local rows: { Row } = {}
	local first = property.stops[1]
	for _, stop in property.stops do
		if stop.jobId == jobId then
			first = stop
		end
	end
	for _, stop in property.stops do
		local row: Row = { name = stop.name, pay = cash(stop.pay), now = stop == first }
		if stop == first then
			table.insert(rows, 1, row)
		else
			table.insert(rows, row)
		end
	end
	return {
		name = property.name,
		tag = string.upper(stops(property.of)),
		first = `{cash(first.pay)} first`,
		all = `{cash(property.pay)} in all`,
		allName = PropertyPages.every(property.of),
		allPay = cash(property.pay),
		rows = rows,
	}
end

-- The strip over the road while the player drives: the same words, the money first, so a name that's too long
-- for its two lines is all that could ever be cut.
-- `short`: how many stops, where the property's name has no room.
function PropertyPages.strip(property: Property, jobId: string, cash: Money, short: boolean?): string
	local call = PropertyPages.call(property, jobId, cash)
	return `{call.first}, {call.all} · {if short then PropertyPages.stops(property.of) else property.name}`
end

-- Every stop, a tick for the ones that are done and what the others pay.
function PropertyPages.rows(property: Property, cash: Money): { Row }
	local rows: { Row } = {}
	for _, stop in property.stops do
		table.insert(
			rows,
			{ name = stop.name, pay = if stop.done then nil else cash(stop.pay), done = stop.done }
		)
	end
	return rows
end

-- What's left of the one that waits: "1 stop left  ·  $280 to earn".
function PropertyPages.left(property: Property, cash: Money): string
	return `{stops(property.of - property.done)} left  ·  {cash(property.left)} to earn`
end

-- "Give it up?": it's free, and what's finished stays paid.
function PropertyPages.giveUp(property: Property): { title: string, body: string }
	return {
		title = `Give up {property.name}?`,
		body = if property.done == 0
			then "It costs nothing."
			elseif property.done == 1 then "It costs nothing, and the stop you finished stays paid."
			else `It costs nothing, and the {property.done} stops you finished stay paid.`,
	}
end

-- How often these jobs call, from how many ordinary calls come between two (Config/Properties): "about 2 calls
-- in 10".
function PropertyPages.often(gap: { number }): string
	local inTen = math.max(1, math.floor(10 / ((gap[1] + gap[2]) / 2 + 1) + 0.5))
	return if inTen == 1 then "about 1 call in 10" else `about {inTen} calls in 10`
end

return PropertyPages
