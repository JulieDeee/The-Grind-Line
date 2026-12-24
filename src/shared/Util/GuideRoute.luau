--!strict
-- The guide's dots always lead the way (Julie, 2026-12-24: "still any job to hartwell hardware has the
-- solid yellow line"). When there's no walking route right to a job, this picks the closest place that
-- can be walked to; the dots go there, then straight on to the job. Pure Luau: no Roblox APIs, no
-- requires (NavigationController does the searches).
--
-- A search that fails is the slow kind (up to 2 seconds from across the district: it looks everywhere
-- first), so few are made from far away (FAR_SEARCHES). Which side of a wall or a closed door a place
-- is on is asked from the job's side, where a search that fails is short.

local GuideRoute = {}

export type Point = { x: number, y: number, z: number }
export type World = {
	-- a walking route, or nil
	path: (from: Point, to: Point) -> { Point }?,
	-- the ground at a place if a person can stand there, else nil
	stand: (at: Point) -> Point?,
	-- false once the guide has moved on (the job ended, a new target): stop looking
	wanted: () -> boolean,
	clock: () -> number, -- seconds
}
export type Plan = {
	points: { Point },
	via: Point?, -- where the walking route ends, if it isn't the job itself
	whole: boolean, -- a walking route all the way
	straight: boolean, -- no walking route at all: dots straight toward the job
}

GuideRoute.RINGS = { 3.5, 7, 11, 16 } -- studs round the job
GuideRoute.BACK = { 24, 36, 56, 90, 150, 250, 400 } -- studs back from the job toward the player
GuideRoute.FAR_SEARCHES = 3 -- at most, after the first
GuideRoute.NEAR_CHECKS = 30 -- at most: the short ones, from the job's side
GuideRoute.AT_ONCE = 0.1 -- seconds: a search that fails sooner never got away from where it began
GuideRoute.SPACING = 3 -- studs between the points of a straight stretch
GuideRoute.STRAIGHT_POINTS = 80 -- at most, in a straight stretch

local function apart(a: Point, b: Point): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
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

-- The places to try instead of `target`, closest first: eight ways round it in rings, the player's
-- side first, then back along the line to the player (never past halfway).
function GuideRoute.places(from: Point, target: Point): { Point }
	local d = apart(from, target)
	local ux, uz = 1, 0
	if d > 0.1 then
		ux, uz = (from.x - target.x) / d, (from.z - target.z) / d
	end
	local out = {}
	for _, r in GuideRoute.RINGS do
		for _, turn in { 0, 45, -45, 90, -90, 135, -135, 180 } do
			local a = math.rad(turn)
			local x, z = ux * math.cos(a) - uz * math.sin(a), ux * math.sin(a) + uz * math.cos(a)
			table.insert(out, { x = target.x + x * r, y = target.y, z = target.z + z * r })
		end
	end
	for _, r in GuideRoute.BACK do
		if r <= d / 2 then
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

-- Places a step away from the player to search from instead, when they're squeezed against something
-- (a rack, a counter), which no search gets out of.
local function beside(world: World, from: Point, target: Point): { Point }
	local out = {}
	for i, p in GuideRoute.places(target, from) do
		if i > 8 or #out >= 3 then
			break
		end
		local ground = world.stand(p)
		if ground then
			table.insert(out, ground)
		end
	end
	return out
end

-- The dots' points from the player to the job. `via`: the place found last time for this job, tried
-- first (one search, not all of them again). Nil if the guide has moved on meanwhile.
function GuideRoute.plan(world: World, from: Point, target: Point, via: Point?): Plan?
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
	local began = world.clock()
	if via then
		local points = world.path(from, via)
		if points then
			return through(points, via)
		end
	else
		local points = world.path(from, target)
		if points then
			return { points = points, whole = true, straight = false }
		end
	end
	if not world.wanted() then
		return nil
	end
	local at = from
	if world.clock() - began <= GuideRoute.AT_ONCE then
		for _, place in beside(world, from, target) do
			began = world.clock()
			local points = world.path(place, via or target)
			if points then
				return if via
					then through(points, via)
					else { points = points, whole = true, straight = false }
			elseif world.clock() - began > GuideRoute.AT_ONCE then
				at = place -- out from here, so it's the job's side that's shut off
				break
			end
		end
		if not world.wanted() then
			return nil
		end
	end
	local far, near = 0, 0
	-- the last place that couldn't be walked to (the job's own, if a person can stand there)
	local shut: Point? = world.stand(target)
	for i, place in GuideRoute.places(from, target) do
		if far >= GuideRoute.FAR_SEARCHES then
			break
		end
		local ground = if apart(place, target) < apart(from, target) then world.stand(place) else nil
		if not ground then
			continue
		end
		-- in the same shut-off place as the last one? (short: it's asked from in there)
		local back = i > 8 * #GuideRoute.RINGS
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
		local points = world.path(at, ground)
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

return GuideRoute
