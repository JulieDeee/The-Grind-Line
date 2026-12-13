--!strict
-- Delivery route rules (Milestone 7A): the order of a route's stops, its target and minimum
-- times, each package's share of the pay, what a package may become next, and what a route pays
-- when it ends. Pure Luau with no requires (the numbers come in as arguments), so Lune can test it.
-- JobService runs a route with these; the server decides everything.

local DeliveryRoute = {}

export type Point = { x: number, z: number }

-- A stop on a route: a counter to pick up from, or a door to deliver to. A drop's `needs` is the
-- pickup stop its package comes from (nil: picked up before the route starts).
export type Stop = {
	kind: "Pickup" | "Drop",
	at: Point,
	needs: number?, -- index into the stops list given to bestOrder
}

local function dist(a: Point, b: Point): number
	local dx, dz = a.x - b.x, a.z - b.z
	return math.sqrt(dx * dx + dz * dz)
end

-- The shortest order to visit every stop from `start`, keeping each drop after its pickup. Tries
-- every order (routes have at most 7 stops: 5,040 orders), so the whole pickup-and-delivery
-- sequence is weighed, never just the nearest next stop. Returns the stop indexes in order and the
-- straight-line length.
function DeliveryRoute.bestOrder(start: Point, stops: { Stop }): ({ number }, number)
	local n = #stops
	assert(n <= 7, "DeliveryRoute.bestOrder: too many stops")
	local bestLen, best = math.huge, {}
	local used, order = {}, {}
	local function go(from: Point, len: number)
		if len >= bestLen then
			return
		end
		if #order == n then
			bestLen, best = len, table.clone(order)
			return
		end
		for i = 1, n do
			local s = stops[i]
			if not used[i] and (s.needs == nil or used[s.needs]) then
				used[i] = true
				table.insert(order, i)
				go(s.at, len + dist(from, s.at))
				table.remove(order)
				used[i] = nil
			end
		end
	end
	go(start, 0)
	return best, if n == 0 then 0 else bestLen
end

-- The straight-line length of each leg, from `start` through the stops in `order`.
function DeliveryRoute.legs(start: Point, stops: { Stop }, order: { number }): { number }
	local out, from = {}, start
	for _, i in order do
		table.insert(out, dist(from, stops[i].at))
		from = stops[i].at
	end
	return out
end

export type Timing = {
	speed: number, -- studs/s for the target (the bike)
	slack: number, -- the target allows this much slower
	pathFactor: number, -- roads vs straight lines
	stopSeconds: number, -- per drop
	pickupSeconds: number, -- per pickup after the start
}

-- Seconds for the on-time tip: every leg at `speed` along the roads with the slack, plus time at
-- each stop. Timed from the first pickup.
function DeliveryRoute.targetSeconds(legs: { number }, stops: { Stop }, order: { number }, t: Timing): number
	local secs = 0
	for k, len in legs do
		secs += len * t.pathFactor / t.speed * t.slack
		secs += if stops[order[k]].kind == "Drop" then t.stopSeconds else t.pickupSeconds
	end
	return math.ceil(secs)
end

-- The fewest seconds a leg `straight` studs long can take at the vehicle's top speed (anti-cheat).
function DeliveryRoute.minSeconds(straight: number, limit: number): number
	return math.floor(straight / limit)
end

-- Shares `total` out in proportion to `weights`, in whole dollars that add up to exactly `total`
-- (largest remainders get the leftover dollars, earliest first on a tie).
function DeliveryRoute.shares(total: number, weights: { number }): { number }
	local sum = 0
	for _, w in weights do
		sum += w
	end
	local out, rest = {}, {}
	if sum <= 0 or #weights == 0 then
		for i = 1, #weights do
			out[i] = 0
		end
		return out
	end
	local given = 0
	for i, w in weights do
		local exact = total * w / sum
		out[i] = math.floor(exact)
		given += out[i]
		table.insert(rest, { i = i, r = exact - out[i] })
	end
	table.sort(rest, function(a, b)
		if a.r ~= b.r then
			return a.r > b.r
		end
		return a.i < b.i
	end)
	local k = 1
	while given < total do
		out[rest[k].i] += 1
		given += 1
		k = k % #rest + 1
	end
	return out
end

-- A package's states only move forward, except between hands and the vehicle:
-- Waiting (on the counter) -> Carried (in hands) <-> Loaded (on the vehicle); Carried -> Delivered.
export type State = "Waiting" | "Carried" | "Loaded" | "Delivered"
local NEXT: { [string]: { [string]: boolean } } = {
	Waiting = { Carried = true },
	Carried = { Loaded = true, Delivered = true },
	Loaded = { Carried = true },
	Delivered = {},
}
function DeliveryRoute.canMove(from: string, to: string): boolean
	local allowed = NEXT[from]
	return allowed ~= nil and allowed[to] == true
end

export type Package = { id: string, share: number, state: State, stop: number }

-- What a route pays when it ends. Finished (every package delivered): the full base pay, with the
-- tip, XP and skills decided by the caller. Not finished: only the delivered packages' shares,
-- nothing else (approved 2026-12-12). Returns the base pay and whether the route was finished.
function DeliveryRoute.settle(packages: { Package }, fullPay: number): (number, boolean, number)
	local paid, delivered = 0, 0
	for _, p in packages do
		if p.state == "Delivered" then
			paid += p.share
			delivered += 1
		end
	end
	if delivered == #packages and #packages > 0 then
		return fullPay, true, delivered
	end
	return paid, false, delivered
end

return DeliveryRoute
