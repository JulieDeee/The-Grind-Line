--!strict
-- (Julie, 2026-12-27: "they are sometimes confusing because you miss windows ... you could have started at
-- the closest window and worked your way around properly") The way the guide leads round a job's work: its
-- windows one after another round the building, and on the ground a lone piece nearby before a pile farther
-- on. (Julie, 2026-12-31) Only its last two are pointed out one by one; before that it leads on only when the
-- nearest work left is far off. Every window, sweep and litter step has it (WorkRoute.leads), and all the steps of a job that's `led`
-- (Config/Jobs, Level 15's). docs/gameplay/WINDOW_AND_SWEEP_ROUTES.md; Julie's yes, 2026-12-28.
--
-- Pure Luau (no Roblox APIs, no requires): JobService asks, and Lune tests it. A place is anything with X and
-- Z (a Vector3 in the game).

local WorkRoute = {}

export type Place = { X: number, Z: number }

-- A step's work, by its kind and where it is (Config/Jobs), that the guide leads through from the start:
-- windows, litter out of doors, and dust and litter on a floor of its own (`indoor`: a shop's, a hall's; not
-- the rooms of a home).
function WorkRoute.leads(kind: string, surface: string?, indoor: boolean?): boolean
	if surface == "Window" then
		return true
	elseif kind ~= "Trash" and kind ~= "Dust" then
		return false
	end
	return surface == "Yard" or (surface == "Room" and indoor == true)
end

-- The walk between two places beside a building, along its walls and never through them: round the outline
-- the places stand on.
local function walkRound(places: { Place }): (a: Place, b: Place) -> number
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, place in places do
		x0, x1 = math.min(x0, place.X), math.max(x1, place.X)
		z0, z1 = math.min(z0, place.Z), math.max(z1, place.Z)
	end
	local w, d = x1 - x0, z1 - z0
	-- how far round the outline a place is, and how far in from it
	local function along(p: Place): (number, number)
		local north, east, south, west = p.Z - z0, x1 - p.X, z1 - p.Z, p.X - x0
		local least = math.min(north, east, south, west)
		if least == north then
			return west, least
		elseif least == east then
			return w + north, least
		elseif least == south then
			return w + d + east, least
		end
		return 2 * w + d + south, least
	end
	return function(a: Place, b: Place): number
		local at, inA = along(a)
		local to, inB = along(b)
		local gone = math.abs(at - to)
		return math.min(gone, 2 * (w + d) - gone) + inA + inB
	end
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
-- shortest walk. `far`: how far each is on foot, through the doors, for a player who's inside the building;
-- without it, in a straight line.
function WorkRoute.round(places: { Place }, from: Place, far: { number }?): { number }
	local n = #places
	local function off(i: number): number
		return if far then far[i] else math.sqrt((places[i].X - from.X) ^ 2 + (places[i].Z - from.Z) ^ 2)
	end
	if n <= 2 then
		local order = {}
		for i = 1, n do
			order[i] = i
		end
		if n == 2 and off(2) < off(1) then
			order = { 2, 1 }
		end
		return order
	end
	local walk = walkRound(places)
	local order = ring(places)
	local start, near = 1, math.huge
	for k, i in order do
		local d = off(i)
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

-- (Level 15) Homes along a street, `n` windows in their order along it: from the end nearer the player to the
-- other. `far`: how far each is on foot.
function WorkRoute.street(n: number, far: { number }): { number }
	local order = {}
	for i = 1, n do
		order[i] = if n > 1 and far[n] < far[1] then n + 1 - i else i
	end
	return order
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

-- (Julie's playtest, 2026-12-31: "the yellow spot was too much i think it should only help when your almost
-- complete and there are maybe 2 spots left") A single piece, or a window, is pointed out only once LAST of them
-- are left: then the nearest, however near, turning to the other only when that's TURN studs nearer, so it never
-- flickers between two. Before that the guide only leads on, as a trail with no pin, when the nearest work left is
-- far off: on when nothing's within FAR, off again within NEAR.
WorkRoute.LAST, WorkRoute.TURN = 2, 5
WorkRoute.FAR, WorkRoute.NEAR = 24, 16
WorkRoute.COUNTED = 10 -- so many or fewer: the job card counts them ("6 pieces left")
-- What a step has pieces of to point out at the end, wherever it's worked; the steps the guide leads through
-- (WorkRoute.leads, `led`) and those worked on a floor or at another place of the job have it for any kind.
WorkRoute.PIECES =
	{ Weed = true, Plant = true, Water = true, Leaves = true, Blow = true, Trash = true, Dust = true }
-- A piece this much farther than the nearest may still be picked, if it lies more alone: each other piece
-- within CLOSE of it counts against it (up to MOST), as LONELY studs of walking.
WorkRoute.EXTRA, WorkRoute.CLOSE, WorkRoute.MOST, WorkRoute.LONELY = 9, 8, 12, 0.7

-- The piece to lead to, of `spots[first..last]` not cleared yet, and whether it's one of the last to be pointed
-- out itself (true) or only where the work is (false): then a lone one nearby before a pile farther on.
-- `lead`: the one the guide is on now, if any: it stays there until that's cleared. nil while there's work left
-- near the player. `distance(i)`: how far the player is from it, the walls counted in.
function WorkRoute.nextPiece(
	spots: { Place },
	first: number,
	last: number,
	cleared: { [number]: any },
	lead: number?,
	distance: (i: number) -> number
): (number?, boolean)
	local closest, nearest, left = nil :: number?, math.huge, 0
	local away: { [number]: number } = {}
	for i = first, last do
		if not cleared[i] then
			local d = distance(i)
			away[i] = d
			left += 1
			if d < nearest then
				closest, nearest = i, d
			end
		end
	end
	local held = if lead then away[lead] else nil
	if left <= WorkRoute.LAST then
		return if held and held <= nearest + WorkRoute.TURN then lead else closest, true
	elseif nearest <= (if held then WorkRoute.NEAR else WorkRoute.FAR) then
		return nil, false
	elseif held then
		return lead, false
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
	return best, false
end

-- How many pieces are left, once it's the last few: for the job card. nil before that, and when there's none.
function WorkRoute.piecesLeft(first: number, last: number, cleared: { [number]: any }): number?
	local left = 0
	for i = first, last do
		left += if cleared[i] then 0 else 1
	end
	return if left > 0 and left <= WorkRoute.COUNTED then left else nil
end

return WorkRoute
