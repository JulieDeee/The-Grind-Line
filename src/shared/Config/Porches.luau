--!strict
-- The front porches the guide knows its own way onto (2026-12-29, Julie: "why cant it get to the window? what is
-- in the way"). At Willow Crescent nothing is in a player's way: up the steps, then between the wall and the
-- columns, 2.8 studs. But the route finder works on a coarse grid. It sees no way through there at the two homes
-- that stand at an angle (4 and 7), and at the others it goes straight through the railings, which are too thin
-- for it. So the trail is told: the steps, then along the porch (Util/GuideRoute). Pure data, no Roblox APIs.
--
-- Read from the map in Studio on 2026-12-29. If a porch, its steps or its columns ever move, so do these.

export type Porch = {
	x: number, -- the middle of the front wall, between the two windows
	z: number,
	y: number, -- the deck
	ox: number, -- which way it looks out
	oz: number,
	steps: number, -- where along the wall the steps' middle is (to the right, looking at the house: +)
	lane: number, -- how far out from the wall a player walks past the columns and the window boxes
}

local Porches = {}

Porches.HALF = 13.2 -- studs from the middle to the railing at either end
Porches.DEEP = 4.2 -- from the wall to the front railing
Porches.STEPS = 2.6 -- half the steps' width
Porches.FOOT = 9.5 -- from the wall to the walk before the steps
Porches.PAST = 6.2 -- along the wall from the steps' middle: past the column beside them

-- three designs: square columns on stone feet (1, 4, 7), square columns (2, 5, 8), posts and window boxes (3, 6, 9)
local STONE, SQUARE, POSTS = 1.9, 2.1, 2.7

local function porch(x: number, z: number, ox: number, oz: number, steps: number, lane: number): Porch
	return { x = x, z = z, y = 2, ox = ox, oz = oz, steps = steps, lane = lane }
end

Porches.LIST = {
	WillowCrescent1 = porch(-534.52, -1091.88, 1, 0, 0.53, STONE),
	WillowCrescent2 = porch(-534.52, -1149.88, 1, 0, 0.53, SQUARE),
	WillowCrescent3 = porch(-534.52, -1208.12, 1, 0, -0.53, POSTS),
	WillowCrescent4 = porch(-494.95, -1266.46, 0.8704, 0.4924, -0.52, STONE),
	WillowCrescent5 = porch(-420.12, -1279.52, 0, 1, 0.52, SQUARE),
	WillowCrescent6 = porch(-339.88, -1279.52, 0, 1, -0.52, POSTS),
	WillowCrescent7 = porch(-271.89, -1271.45, -0.6129, 0.7902, 0.52, STONE),
	WillowCrescent8 = porch(-229.48, -1215.12, -1, 0, 0.53, SQUARE),
	WillowCrescent9 = porch(-229.48, -1150.12, -1, 0, 0.53, POSTS),
} :: { [string]: Porch }

-- A place on the map from one on the porch: `along` the wall, `out` from it.
function Porches.place(p: Porch, along: number, out: number): (number, number)
	-- (along: the up axis crossed with the way it looks out, as measured)
	local ax, az = p.oz, -p.ox
	return p.x + ax * along + p.ox * out, p.z + az * along + p.oz * out
end

-- And the other way round.
function Porches.on(p: Porch, x: number, z: number): (number, number)
	local dx, dz = x - p.x, z - p.z
	return dx * p.oz - dz * p.ox, dx * p.ox + dz * p.oz
end

-- The porch a place is on: inside its railing, or on its steps.
function Porches.at(x: number, y: number, z: number): Porch?
	for _, p in Porches.LIST do
		local along, out = Porches.on(p, x, z)
		if
			math.abs(y - p.y) < 6
			and out > -0.5
			and (
				(math.abs(along) <= Porches.HALF and out <= Porches.DEEP)
				or (math.abs(along - p.steps) <= Porches.STEPS and out < Porches.FOOT - 0.5)
			)
		then
			return p
		end
	end
	return nil
end

export type Spot = { x: number, y: number, z: number }

-- The way over a porch between two places, if either is on one. `before`: from the first place to the walk;
-- `after`: from the walk to the second (its first place is where the usual route goes to). Both on the same
-- porch: `before` leads all the way, and `whole` is true. nil: no porch, nothing changes.
function Porches.way(from: Spot, to: Spot): { before: { Spot }, after: { Spot }, whole: boolean }?
	local off, onto = Porches.at(from.x, from.y, from.z), Porches.at(to.x, to.y, to.z)
	if not off and not onto then
		return nil
	end
	local function spot(p: Porch, along: number, out: number): Spot
		local x, z = Porches.place(p, along, out)
		return { x = x, y = if out >= Porches.FOOT then p.y - 1.5 else p.y, z = z }
	end
	-- which side of the steps, past the column there: -1, 1, or 0 between the two columns
	local function side(p: Porch, at: Spot): number
		local along = Porches.on(p, at.x, at.z) - p.steps
		return if along > Porches.PAST then 1 elseif along < -Porches.PAST then -1 else 0
	end
	local before, after = {}, {}
	if off then
		local _, out = Porches.on(off, from.x, from.z)
		local at, goal = side(off, from), if onto == off then side(off, to) else 0
		if at ~= 0 and at ~= goal then
			table.insert(before, spot(off, off.steps + at * Porches.PAST, off.lane))
		end
		if onto ~= off then
			if out <= Porches.DEEP then
				table.insert(before, spot(off, off.steps, off.lane))
			end
			table.insert(before, spot(off, off.steps, Porches.FOOT))
		else
			if out > Porches.DEEP then
				table.insert(before, spot(off, off.steps, off.lane)) -- (still on the steps)
			end
			if goal ~= 0 and goal ~= at then
				table.insert(before, spot(off, off.steps + goal * Porches.PAST, off.lane))
			end
			table.insert(before, to)
			return { before = before, after = {}, whole = true }
		end
	end
	if onto then
		local goal = side(onto, to)
		table.insert(after, spot(onto, onto.steps, Porches.FOOT))
		table.insert(after, spot(onto, onto.steps, onto.lane))
		if goal ~= 0 then
			table.insert(after, spot(onto, onto.steps + goal * Porches.PAST, onto.lane))
		end
		table.insert(after, to)
	end
	return { before = before, after = after, whole = false }
end

-- A route the search made over a porch, though neither of its ends is on it, led round on the lawn before the
-- flower beds instead (while the leaves were blown at number 2 the trail went over the railing). `from`: where the
-- route begins. The same list back when it stays off every porch.
Porches.AROUND, Porches.SIDE, Porches.EDGE = 11.3, 15.8, 5.7 -- studs out to go round, past an end, and to its front edge
function Porches.round(from: Spot, points: { Spot }): { Spot }
	for _, p in Porches.LIST do
		local function over(at: Spot): boolean
			local along, out = Porches.on(p, at.x, at.z)
			return math.abs(along) <= Porches.HALF + 1 and out >= 0 and out <= Porches.EDGE
		end
		local first, last = nil :: number?, nil :: number?
		for i, at in points do
			if over(at) then
				first, last = first or i, i
			end
		end
		if first and last and last < #points and not over(from) then
			-- the corner to go by from a place beside the porch; from one before it, straight out from there
			local function by(at: Spot): Spot
				local along = Porches.on(p, at.x, at.z)
				if math.abs(along) > Porches.HALF + 1 then
					along = if along > 0 then Porches.SIDE else -Porches.SIDE
				end
				local x, z = Porches.place(p, along, Porches.AROUND)
				return { x = x, y = p.y - 1.5, z = z }
			end
			local out = table.move(points, 1, first - 1, 1, {})
			table.insert(out, by(points[first - 1] or from))
			table.insert(out, by(points[last + 1]))
			points = table.move(points, last + 1, #points, #out + 1, out)
		end
	end
	return points
end

return Porches
