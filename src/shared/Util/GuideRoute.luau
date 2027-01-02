--!strict
-- The guide's dots always lead the way (Julie, 2026-12-24: "still any job to hartwell hardware has the
-- solid yellow line"). When there's no walking route right to a job, this picks the closest place that
-- can be walked to; the dots go there, then straight on to the job. Pure Luau: no Roblox APIs, no
-- requires (NavigationController does the searches).
--
-- A search that fails is the slow kind (up to 2 seconds from across the district: it looks everywhere
-- first), so few are made from far away (FAR_SEARCHES). Which side of a wall or a closed door a place
-- is on is asked from the job's side, where a search that fails is short.
--
-- Some doors and gaps are too tight for the usual search, which keeps clear of walls and posts, but not
-- for a person (found in Studio, 2026-12-24: the Auto Spa's staff door, 3.2 wide, the only way on foot
-- to its bays; Westbridge Auto Service's office door; the way out of Junction's hall). A second search
-- fits those; only the last stretch is walked that way.
--
-- And a roomy way that goes far round is no use when a person fits through right here (found in Studio,
-- 2026-12-28: Star Laundry's doorway between its two halves is 2.9 wide; the trail left by the dock, 200 studs
-- for 45). Close to the job, the tight way is taken when it saves that much (ROUND).
--
-- Tight against a wall no search gets away from the player: it goes from a place a step off (beside). In a jump
-- there (washing a window, 2026-12-28) that place wasn't found, so a search starts from the ground below the
-- player (footing), and a straight line close to the job is soon looked at again (again).
--
-- Beside a row of parked cars the usual search leaves whole stretches out of its route (WB Produce's west
-- lot, 2026-12-24), and joining the ends would lead over the cars. The same second search fills those in.
--
-- And it jumps where a person's own width walks: up the T&L Academy's stair it led over the railing, and down it
-- over the landing's (found in Studio, 2026-12-31). A stretch it jumps is walked by the second search (steady).

local GuideRoute = {}

-- `tight`: on a `via`, the rest of the way from it is walked by the tight search
-- `hop`: the search jumps to get here
export type Point = { x: number, y: number, z: number, tight: boolean?, hop: boolean? }
export type World = {
	-- a walking route, or nil. `tight`: through any gap a person fits, not only the roomy ones
	path: (from: Point, to: Point, tight: boolean?) -> { Point }?,
	-- the ground at a place if a person can stand there, else nil. `tight`: with no room to spare
	stand: (at: Point, tight: boolean?) -> Point?,
	-- nothing solid between two places, at the height of a person's chest
	clear: (from: Point, to: Point) -> boolean,
	-- false once the guide has moved on (the job ended, a new target): stop looking
	wanted: () -> boolean,
	-- true: only the roomy way, however long (a dog walk's, which stays out of buildings)
	roomy: boolean?,
	-- (2026-12-29) the way over a porch the search can't be trusted on (Config/Porches), if either end is on one
	porch: ((from: Point, to: Point) -> { before: { Point }, after: { Point }, whole: boolean }?)?,
	-- and a route the search made over one, led round it
	round: ((from: Point, points: { Point }) -> { Point })?,
	-- (2027-01-01) the two ends of an open doorway the search takes for a wall, this side's first, if it's in the way
	doorway: ((from: Point, to: Point) -> (Point?, Point?))?,
}
export type Plan = {
	points: { Point },
	via: Point?, -- where the usual route ends, if it isn't the job itself
	whole: boolean, -- a walking route all the way
	straight: boolean, -- no walking route at all: dots straight toward the job
}

GuideRoute.RINGS = { 3.5, 7, 11, 16 } -- studs round the job
-- studs back from the job toward the player: a place whose ground isn't loaded costs no search
GuideRoute.BACK = { 24, 36, 56, 90, 150, 250, 350, 450, 550, 650, 750, 850, 950, 1050, 1150 }
GuideRoute.BACK_KEEP = 40 -- and at least this far from the player
GuideRoute.FAR_SEARCHES = 3 -- at most, after the first, round the job; and as many again further back
GuideRoute.NEAR_CHECKS = 30 -- at most: the short ones, from the job's side
GuideRoute.TIGHT = { 45, 100 } -- studs before the job where the usual route hands over to the tight one
-- within `near` studs of the job, a usual route longer than `times` the straight line and `more` studs is far
-- round; a tight one is taken if it's no longer than `saves` of that
GuideRoute.ROUND = { near = 120, times = 1.6, more = 30, saves = 0.6 }
-- with no walking route at all, the guide looks again once the player has moved `far` studs; within `near` of the
-- job, where a search that fails is short, `close`, for the first `tries`
GuideRoute.AGAIN = { near = 120, close = 4, far = 25, tries = 4 }
GuideRoute.STANDS, GuideRoute.AIR = 3, 4.5 -- a player's middle above the ground; more than AIR: in a jump
GuideRoute.STEP = { 2.5, 4 } -- studs round a boxed-in player: places to search from instead
GuideRoute.BESIDE = 8 -- at most: those places
GuideRoute.SPACING = 3 -- studs between the points of a straight stretch
GuideRoute.HOLE = 6 -- studs between two points of a route: more, and a stretch was left out
GuideRoute.MENDS = 8 -- at most, in one route, the player's end first (short searches)
-- a jump in a route: walked instead from `round` studs before it to `round` after it, two of them less than `apart`
-- studs from each other in one go, if that's at most `times` as long and `more` studs
GuideRoute.HOPS = { round = 6, apart = 30, times = 1.6, more = 24, most = 4 }
GuideRoute.STRAIGHT_POINTS = 80 -- at most, in a straight stretch

local function apart(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- How far it is along a route's points, from `from`.
function GuideRoute.length(from: Point, points: { Point }): number
	local d, last = 0, from
	for _, p in points do
		d += apart(last, p)
		last = p
	end
	return d
end

-- How high a search starts for a player whose middle is at `y`, with the ground below them at `ground` (nil: none
-- found): where they stand, or where they'll land.
function GuideRoute.footing(y: number, ground: number?): number
	return if ground and y - ground > GuideRoute.AIR then ground + GuideRoute.STANDS else y
end

-- The trail is a straight line, for want of a route: look again? `moved`: how far the player has gone since,
-- `left`: how far the job is, `tries`: how many times it has come out straight.
function GuideRoute.again(moved: number, left: number, tries: number): boolean
	local again = GuideRoute.AGAIN
	return moved > (if left <= again.near and tries < again.tries then again.close else again.far)
end

-- Points in a straight line, a few studs apart, ending at `to` (or part of the way, if it's far).
function GuideRoute.line(from: Point, to: Point): { Point }
	local d = math.sqrt((to.x - from.x) ^ 2 + (to.y - from.y) ^ 2 + (to.z - from.z) ^ 2)
	local steps = math.ceil(d / GuideRoute.SPACING)
	local out = {}
	for i = 1, math.min(steps, GuideRoute.STRAIGHT_POINTS) do
		local t = i / steps
		table.insert(out, {
			x = from.x + (to.x - from.x) * t,
			y = from.y + (to.y - from.y) * t,
			z = from.z + (to.z - from.z) * t,
		})
	end
	return out
end

-- A route with no holes: the search leaves out points on some long straight stretches (up to 157 studs
-- on Commerce Park's sidewalk, found in Studio 2026-12-24), where the trail stopped short.
function GuideRoute.fill(points: { Point }): { Point }
	local out: { Point } = {}
	for i, p in points do
		local last = points[i - 1]
		if last then
			local d = math.sqrt((p.x - last.x) ^ 2 + (p.y - last.y) ^ 2 + (p.z - last.z) ^ 2)
			local steps = math.floor(d / GuideRoute.SPACING + 0.5)
			for s = 1, steps - 1 do
				local t = s / steps
				table.insert(out, {
					x = last.x + (p.x - last.x) * t,
					y = last.y + (p.y - last.y) * t,
					z = last.z + (p.z - last.z) * t,
				})
			end
		end
		table.insert(out, p)
	end
	return out
end

-- A route's left-out stretches, walked by the tight search from one end to the other. One it can't walk, or
-- only by a long way round, is left for `fill`.
function GuideRoute.mend(world: World, points: { Point }): { Point }
	local out: { Point } = {}
	local mends = 0
	for i, p in points do
		local last = points[i - 1]
		if last and mends < GuideRoute.MENDS and apart(last, p) > GuideRoute.HOLE then
			mends += 1
			local between = world.path(last, p, true)
			if between and GuideRoute.length(last, between) <= 2 * apart(last, p) + 12 then
				table.move(between, 1, #between, #out + 1, out)
			end
		end
		table.insert(out, p)
	end
	return out
end

-- A route's jumps, walked by the tight search from a little before each to a little after it. One it can't walk
-- without a jump either, or only by a long way round, stays as it is (a dock's edge, a low wall).
function GuideRoute.steady(world: World, origin: Point, points: { Point }): { Point }
	local H = GuideRoute.HOPS
	local out: { Point } = {}
	local i, tries = 1, 0
	while i <= #points do
		if not points[i].hop or tries >= H.most then
			table.insert(out, points[i])
			i += 1
			continue
		end
		tries += 1
		-- the last jump of this stretch
		local last, d = i, 0
		for j = i + 1, #points do
			d += apart(points[j - 1], points[j])
			if d > H.apart then
				break
			elseif points[j].hop then
				last, d = j, 0
			end
		end
		-- from a little before the first (the points already laid that are nearer go), to a little after the last
		local back, from = 0, #out
		while from > 1 and back < H.round do
			back += apart(out[from - 1], out[from])
			from -= 1
		end
		local to, ahead = last, 0
		while to < #points and ahead < H.round do
			ahead += apart(points[to], points[to + 1])
			to += 1
		end
		local start = out[from] or origin
		local between = world.path(start, points[to], true)
		local walks = between ~= nil
		for _, p in between or {} do
			walks = walks and not p.hop
		end
		local before = table.move(points, i, to, 1, {} :: { Point })
		if between and walks then
			local long = back + GuideRoute.length(out[#out] or origin, before)
			if GuideRoute.length(start, between) <= H.times * long + H.more then
				for k = #out, from + 1, -1 do
					out[k] = nil
				end
				before = between
			end
		end
		table.move(before, 1, #before, #out + 1, out)
		i = to + 1
	end
	return out
end

-- The places to try instead of `target`, closest first: eight ways round it in rings, the player's
-- side first, then back along the line to the player.
function GuideRoute.places(from: Point, target: Point, rings: { number }?): { Point }
	local d = apart(from, target)
	local ux, uz = 1, 0
	if d > 0.1 then
		ux, uz = (from.x - target.x) / d, (from.z - target.z) / d
	end
	local out = {}
	for _, r in rings or GuideRoute.RINGS do
		for _, turn in { 0, 45, -45, 90, -90, 135, -135, 180 } do
			local a = math.rad(turn)
			local x, z = ux * math.cos(a) - uz * math.sin(a), ux * math.sin(a) + uz * math.cos(a)
			table.insert(out, { x = target.x + x * r, y = target.y, z = target.z + z * r })
		end
	end
	for _, r in if rings then {} else GuideRoute.BACK do
		if r <= d - GuideRoute.BACK_KEEP then
			local t = r / d
			table.insert(out, {
				x = target.x + ux * r,
				y = target.y + (from.y - target.y) * t,
				z = target.z + uz * r,
			})
		end
	end
	return out
end

-- Places a step away from the player to search from instead, when they're boxed in (between Junction's
-- counter and its rope), which no search gets out of: the ones in plain view first, not the ones
-- through a window or behind the counter.
local function beside(world: World, from: Point, target: Point): { Point }
	local out, hidden = {}, {}
	for _, p in GuideRoute.places(target, from, GuideRoute.STEP) do
		local ground = world.stand(p, true)
		if ground then
			table.insert(if world.clear(from, ground) then out else hidden, ground)
		end
	end
	table.move(hidden, 1, #hidden, #out + 1, out)
	for i = #out, GuideRoute.BESIDE + 1, -1 do
		out[i] = nil
	end
	return out
end

-- The place `back` studs before the end of a route, and which point it is (nil if it's not that long).
function GuideRoute.before(points: { Point }, back: number): (Point?, number)
	local d = 0
	for i = #points - 1, 1, -1 do
		d += apart(points[i], points[i + 1])
		if d >= back then
			return points[i], i
		end
	end
	return nil, 0
end

local function search(world: World, from: Point, target: Point, via: Point?): Plan?
	local function walk(a: Point, b: Point, tight: boolean?): { Point }?
		local points = world.path(a, b, tight)
		if points and not tight then
			-- (a dog walk's way stays the roomy one: out of doors, with nothing to jump)
			points =
				GuideRoute.mend(world, if world.roomy then points else GuideRoute.steady(world, a, points))
		end
		return if points then GuideRoute.fill(points) else nil
	end
	local function through(points: { Point }, place: Point): Plan
		local out = table.clone(points)
		for _, p in GuideRoute.line(place, target) do
			table.insert(out, p)
		end
		return { points = out, via = place, whole = false, straight = false }
	end
	if via and apart(from, target) <= apart(via, target) then
		via = nil -- already closer than that place: don't lead back to it
	end
	if via then
		local points = walk(from, via)
		if points and via.tight then
			local rest = walk(via, target, true)
			if rest then
				local out = table.clone(points)
				table.move(rest, 1, #rest, #out + 1, out)
				return { points = out, via = via, whole = true, straight = false }
			end
			points = nil -- shut since: look afresh
			via = nil
		elseif points then
			return through(points, via)
		end
	else
		local points = walk(from, target)
		if points then
			local round, d, long = GuideRoute.ROUND, apart(from, target), GuideRoute.length(from, points)
			if not world.roomy and d <= round.near and long > round.times * d + round.more then
				local narrow = if world.wanted() then walk(from, target, true) else nil
				if narrow and GuideRoute.length(from, narrow) <= round.saves * long then
					points = narrow
				end
			end
			return { points = points, whole = true, straight = false }
		end
	end
	if not world.wanted() then
		return nil
	end
	local narrow = walk(from, target, true)
	if not world.wanted() then
		return nil
	end
	if narrow then
		-- the usual route as far as it goes (it keeps off walls and corners), then the tight stretch
		for _, back in GuideRoute.TIGHT do
			local place, i = GuideRoute.before(narrow, back)
			local points = if place then walk(from, place) else nil
			if place and points then
				table.move(narrow, i + 1, #narrow, #points + 1, points)
				local at: Point = { x = place.x, y = place.y, z = place.z, tight = true }
				return { points = points, via = at, whole = true, straight = false }
			end
		end
		return { points = narrow, whole = true, straight = false }
	end
	local at = from
	-- boxed in? Search from a place a step away that can't be walked to, unless it's shut in with one
	-- already tried
	local tried: Point? = nil
	local free = false
	for _, place in beside(world, from, target) do
		if world.path(from, place, true) then
			free = true
			continue
		elseif tried and world.path(tried, place, true) then
			continue
		end
		local points = walk(place, target) or walk(place, target, true)
		if points then
			table.insert(points, 1, place)
			return { points = points, whole = true, straight = false }
		end
		if not world.wanted() then
			return nil
		end
		if not tried then
			at = place
		end
		tried = place
	end
	if free then
		at = from -- not boxed in: it's the job's side that's shut off
	end
	local far, near = 0, 0
	-- the last place that couldn't be walked to (the job's own, if a person can stand there)
	local shut: Point? = world.stand(target)
	for i, place in GuideRoute.places(from, target) do
		local back = i > 8 * #GuideRoute.RINGS
		if far >= GuideRoute.FAR_SEARCHES * (if back then 2 else 1) then
			continue
		end
		local ground = if apart(place, target) < apart(from, target) then world.stand(place) else nil
		if not ground then
			continue
		end
		-- in the same shut-off place as the last one? (short: it's asked from in there)
		if not back then
			if near >= GuideRoute.NEAR_CHECKS then
				continue
			end
			if shut then
				near += 1
				if world.path(shut, ground) then
					continue
				end
			end
		end
		far += 1
		local points = walk(at, ground)
		if not world.wanted() then
			return nil
		end
		if points then
			return through(points, ground)
		end
		shut = ground
	end
	return { points = GuideRoute.line(from, target), whole = false, straight = true }
end

-- To the doorway on this side, straight through it, and on from the other (each its own route). A player already in
-- the doorway isn't led back to this side of it.
local function throughDoorway(world: World, from: Point, target: Point, near: Point, far: Point): Plan?
	local points: { Point } = { from }
	local straight = false
	if apart(from, far) > apart(near, far) then
		local first = GuideRoute.plan(world, from, near)
		if not first then
			return nil
		end
		straight = first.straight
		table.move(first.points, 1, #first.points, 2, points)
		if apart(points[#points], near) > 0.5 then
			table.insert(points, near)
		end
	end
	table.insert(points, far)
	local rest = GuideRoute.plan(world, far, target)
	if not rest then
		return nil
	end
	points = GuideRoute.fill(points)
	table.remove(points, 1) -- (where the player is)
	table.move(rest.points, 1, #rest.points, #points + 1, points)
	return { points = points, whole = rest.whole and not straight, straight = straight or rest.straight }
end

-- The dots' points from the player to the job. `via`: the place found last time for this job, tried
-- first (one search, not all of them again). Nil if the guide has moved on meanwhile.
-- Onto a porch and off it by its steps, as the world tells it; the search does the rest, from the steps or to them.
function GuideRoute.plan(world: World, from: Point, target: Point, via: Point?): Plan?
	local function around(start: Point, goal: Point): Plan?
		local plan = search(world, start, goal, via)
		if plan and world.round and not plan.straight then
			local points = world.round(start, plan.points)
			if points ~= plan.points then
				points = table.clone(points)
				table.insert(points, 1, start)
				plan.points = GuideRoute.fill(points)
				table.remove(plan.points, 1)
			end
		end
		return plan
	end
	if world.doorway then
		local near, far = world.doorway(from, target)
		if near and far then
			return throughDoorway(world, from, target, near, far)
		end
	end
	local way = if world.porch then world.porch(from, target) else nil
	if not way then
		return around(from, target)
	end
	local first = table.clone(way.before)
	table.insert(first, 1, from)
	local points = GuideRoute.fill(first)
	table.remove(points, 1) -- (where the player is)
	if way.whole then
		return { points = points, whole = true, straight = false }
	end
	local plan = around(first[#first], way.after[1] or target)
	if not plan then
		return nil
	end
	table.move(plan.points, 1, #plan.points, #points + 1, points)
	if #way.after > 0 then
		local last = GuideRoute.fill(way.after)
		table.move(last, 2, #last, #points + 1, points)
	end
	return { points = points, via = plan.via, whole = plan.whole, straight = plan.straight }
end

return GuideRoute
