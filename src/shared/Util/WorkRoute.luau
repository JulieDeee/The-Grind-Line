--!strict
-- (Level 15; Julie, 2026-12-27: "they are sometimes confusing because you miss windows ... you could have
-- started at the closest window and worked your way around properly") The way the guide leads round a job's
-- work, for a job that's led from the start (Config/Jobs `led`): its windows one after another round the
-- building, and on the ground a lone piece nearby before a pile farther on.
-- docs/gameplay/WINDOW_AND_SWEEP_ROUTES.md.
--
-- Pure Luau (no Roblox APIs, no requires): JobService asks, and Lune tests it. A place is anything with X and
-- Z (a Vector3 in the game).

local WorkRoute = {}

export type Place = { X: number, Z: number }

-- The walk between two places beside a building: along its walls, never through them.
local function walk(a: Place, b: Place): number
	return math.abs(a.X - b.X) + math.abs(a.Z - b.Z)
end

-- A patch of glass stood at this close to its window's middle is done from there: the pin stays put.
WorkRoute.SIDESTEP = 1.7

-- A row or a ring thinner than this is one line of windows, not a way round.
WorkRoute.LINE = 3

-- The places in order along the building: round its middle, or from one end to the other when they're all on
-- one side of it.
local function ring(places: { Place }): { number }
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, place in places do
		x0, x1 = math.min(x0, place.X), math.max(x1, place.X)
		z0, z1 = math.min(z0, place.Z), math.max(z1, place.Z)
	end
	local key: { [number]: number } = {}
	for i, place in places do
		key[i] = if z1 - z0 < WorkRoute.LINE
			then place.X
			elseif x1 - x0 < WorkRoute.LINE then place.Z
			else math.atan2(place.Z - (z0 + z1) / 2, place.X - (x0 + x1) / 2)
	end
	local order = {}
	for i = 1, #places do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return if key[a] ~= key[b] then key[a] < key[b] else a < b
	end)
	return order
end

-- The order to do them in from where the player stands: the closest first, then all the way round one way, or
-- (where the building has none on a side) the short end of the row first and then the rest. Whichever is the
-- shortest walk.
function WorkRoute.round(places: { Place }, from: Place): { number }
	local n = #places
	if n <= 2 then
		local order = {}
		for i = 1, n do
			order[i] = i
		end
		if n == 2 and walk(from, places[2]) < walk(from, places[1]) then
			order = { 2, 1 }
		end
		return order
	end
	local order = ring(places)
	local start, near = 1, math.huge
	for k, i in order do
		local d = math.sqrt((places[i].X - from.X) ^ 2 + (places[i].Z - from.Z) ^ 2)
		if d < near then
			start, near = k, d
		end
	end
	-- the ring opened at its longest gap: a row with two ends
	local gap, cut = -1, n
	for k = 1, n do
		local d = walk(places[order[k]], places[order[k % n + 1]])
		if d > gap then
			gap, cut = d, k
		end
	end
	local row, at = {}, 1
	for k = 1, n do
		row[k] = order[(cut + k - 1) % n + 1]
		if row[k] == order[start] then
			at = k
		end
	end
	local best: { number }, shortest = order, math.huge
	local function try(tour: { number })
		local total = 0
		for k = 2, n do
			total += walk(places[tour[k - 1]], places[tour[k]])
		end
		if total < shortest - 1e-6 then
			best, shortest = tour, total
		end
	end
	for _, way in { 1, -1 } do
		-- all the way round
		local loop = {}
		for k = 0, n - 1 do
			loop[k + 1] = order[(start - 1 + way * k) % n + 1]
		end
		try(loop)
		-- one end of the row, then back past the start to the other
		local ends = {}
		for k = at, if way == 1 then n else 1, way do
			table.insert(ends, row[k])
		end
		for k = at - way, if way == 1 then 1 else n, -way do
			table.insert(ends, row[k])
		end
		try(ends)
	end
	return best
end

-- The same way back.
function WorkRoute.back(order: { number }): { number }
	local out = {}
	for k = #order, 1, -1 do
		table.insert(out, order[k])
	end
	return out
end

-- The next one that still needs work, from the one at `at` (itself first) on, and round to the ones skipped.
-- nil: they're all done.
function WorkRoute.next(order: { number }, at: number, left: { [number]: any }): number?
	for k = 0, #order - 1 do
		local i = order[(at - 1 + k) % #order + 1]
		if left[i] then
			return i
		end
	end
	return nil
end

-- Leaves, litter and dust --------------------------------------------------------------------------------

WorkRoute.FAR, WorkRoute.NEAR = 10, 6 -- the guide comes on when nothing's within FAR, and goes off within NEAR
-- A piece this much farther than the nearest may still be picked, if it lies more alone: each other piece
-- within CLOSE of it counts against it (up to MOST), as LONELY studs of walking.
WorkRoute.EXTRA, WorkRoute.CLOSE, WorkRoute.MOST, WorkRoute.LONELY = 9, 8, 12, 0.7

-- The piece to lead to, of `spots[first..last]` not cleared yet: a lone one nearby before a pile farther on.
-- `distance(i)`: how far the player is from it, the walls counted in; nil when the nearest is within `quiet`,
-- plain to see. The second result is how far the nearest is.
function WorkRoute.nextPiece(
	spots: { Place },
	first: number,
	last: number,
	cleared: { [number]: any },
	quiet: number,
	distance: (i: number) -> number
): (number?, number)
	local nearest = math.huge
	local away: { [number]: number } = {}
	for i = first, last do
		if not cleared[i] then
			local d = distance(i)
			away[i] = d
			nearest = math.min(nearest, d)
		end
	end
	if nearest <= quiet then
		return nil, nearest
	end
	local best, score = nil :: number?, math.huge
	for i = first, last do
		local d = away[i]
		if d and d <= nearest + WorkRoute.EXTRA then
			local others = -1 -- (itself)
			for k in away do
				if (spots[k].X - spots[i].X) ^ 2 + (spots[k].Z - spots[i].Z) ^ 2 < WorkRoute.CLOSE ^ 2 then
					others += 1
				end
			end
			local s = d + math.min(others, WorkRoute.MOST) * WorkRoute.LONELY
			if s < score then
				best, score = i, s
			end
		end
	end
	return best, nearest
end

return WorkRoute
