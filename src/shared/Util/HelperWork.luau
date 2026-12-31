--!strict
-- (Config/Helper) Which part of a step the helper does, in what order, and when they may do the next bit of it.
-- Pure Luau (no Roblox APIs) so it can be tested with Lune. HelperService runs it.
--
--   * One mark for every two of the player's, never more than a third of the step. So a helper never gets ahead of a
--     player who stands still, and a step takes the player two thirds of the marks however they go about it.
--   * Whose are whose: of a few homes in a row, whole ones from the end away from the player (one yard of three), and
--     a part of the next to make up the third; of one lawn, the far end; of nine or more small gardens, every third.
--     So the player has no need to go to the helper's. The guide leads through the others first, but nothing is
--     closed: when the player does one of the helper's, the helper takes another.

local Helper = require("../Config/Helper")
local Porches = require("../Config/Porches")

local HelperWork = {}

export type Mark = {
	i: number, -- the job's own number for it
	x: number,
	z: number,
	y: number?, -- its height, for a window (top first)
	place: number, -- the home, bed or lawn it belongs to, numbered from 1 in the order they stand
	unit: number?, -- a window: done as a whole by one person
	stand: { number }?, -- where to stand for it (x, z), when it isn't walked over
}
-- One stop of the helper's round: where they stand, which way they face, and what they do from there.
export type Stand = { x: number, z: number, fx: number, fz: number, marks: { number } }
export type Open = (x: number, z: number, mark: Mark) -> boolean

local EVERY_THIRD_FROM = 9 -- this many places or more: every third, whatever is left over
local GREEDY_MAX = 400

-- How many marks the helper may do now: `needed` in the step, `mine` done by the player, `helped` by the helper.
function HelperWork.owed(needed: number, mine: number, helped: number): number
	local share = Helper.SHARE
	return math.max(0, math.min(mine // (share - 1), needed // share) - helped)
end

-- How fast they go, in studs a second, `owed` spots behind: over a lawn no faster than there's grass to cut, from
-- plant to plant at a walk or better.
function HelperWork.pace(owed: number, lawn: boolean): number
	return if lawn
		then math.clamp(owed * 1.5, 1.2, Helper.WORK_SPEED)
		else math.clamp(Helper.WALK_SPEED + (owed - 1) * 1.5, Helper.WALK_SPEED, Helper.WORK_SPEED)
end

local function longWay(marks: { Mark }): boolean -- true: longer along x than along z
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, m in marks do
		x0, x1, z0, z1 = math.min(x0, m.x), math.max(x1, m.x), math.min(z0, m.z), math.max(z1, m.z)
	end
	return x1 - x0 >= z1 - z0
end

local function far(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

local function centre(marks: { Mark }): (number, number)
	local x, z = 0, 0
	for _, m in marks do
		x += m.x
		z += m.z
	end
	return x / #marks, z / #marks
end

-- About `want` of a home's marks, from the end nearest (x, z): whole windows, or one end of the lawn, the long way.
local function part(here: { Mark }, want: number, most: number, x: number, z: number): { Mark }
	local out: { Mark } = {}
	if here[1].unit then
		local byUnit: { [number]: { Mark } } = {}
		local units: { { Mark } } = {}
		for _, m in here do
			local unit = m.unit or 0
			if not byUnit[unit] then
				byUnit[unit] = {}
				table.insert(units, byUnit[unit])
			end
			table.insert(byUnit[unit], m)
		end
		table.sort(units, function(p, q)
			local px, pz = centre(p)
			local qx, qz = centre(q)
			return far(px, pz, x, z) < far(qx, qz, x, z)
		end)
		for _, unit in units do
			if #out + #unit > most then
				break
			end
			table.move(unit, 1, #unit, #out + 1, out)
		end
		return out
	end
	local along = longWay(here)
	local mx, mz = centre(here)
	local up = if along then x > mx else z > mz
	local sorted = table.clone(here)
	table.sort(sorted, function(p, q)
		local kp, kq = if along then p.x else p.z, if along then q.x else q.z
		if kp ~= kq then
			return (kp > kq) == up
		end
		return p.i < q.i
	end)
	return table.move(sorted, 1, math.min(want, #sorted), 1, out)
end

-- The helper's own marks of a step, as a set of the job's numbers. `needed`: how many of them the step takes;
-- `player`, `helper`: where the two are (x, z).
function HelperWork.mine(
	marks: { Mark },
	needed: number,
	player: { number },
	helper: { number }
): { [number]: boolean }
	local set: { [number]: boolean } = {}
	if #marks == 0 then
		return set
	end
	local places: { [number]: { Mark } } = {}
	local order: { number } = {}
	for _, m in marks do
		if not places[m.place] then
			places[m.place] = {}
			table.insert(order, m.place)
		end
		table.insert(places[m.place], m)
	end
	table.sort(order)
	if #order >= EVERY_THIRD_FROM then
		for k, place in order do
			if k % Helper.SHARE == 0 then
				for _, m in places[place] do
					set[m.i] = true
				end
			end
		end
		return set
	end
	-- a third, and no more than leaves the player enough to finish the step without them
	local want = needed // Helper.SHARE
	local most = want + math.max(0, #marks - needed)
	-- from one end of the row or the other: the one nearer the helper than the player, or the far one
	local function lead(place: number): (number, number)
		local x, z = centre(places[place])
		local off = far(x, z, player[1], player[2])
		return off - far(x, z, helper[1], helper[2]), off
	end
	local first, last, by = #order, 1, -1
	local lead0, off0 = lead(order[1])
	local lead1, off1 = lead(order[#order])
	if lead0 > lead1 + 10 or (math.abs(lead0 - lead1) <= 10 and off0 > off1) then
		first, last, by = 1, #order, 1
	end
	local got = 0
	-- (part of a place is taken from the side they come from, or away from the player if it's the only one)
	local fromX, fromZ = 0, 0
	if #order == 1 then
		local x, z = centre(places[order[1]])
		fromX, fromZ = 2 * x - player[1], 2 * z - player[2]
	else
		fromX, fromZ = centre(places[order[first]])
	end
	for k = first, last, by do
		local here = places[order[k]]
		local take = if got + #here <= most then here else part(here, want - got, most - got, fromX, fromZ)
		for _, m in take do
			set[m.i] = true
		end
		got += #take
		if got >= want or #take < #here then
			break
		end
	end
	return set
end

-- Up and down a lawn in lanes `width` apart, the way a mower goes, from the corner nearest `from`. The tool works
-- `ahead` of the helper, so each lane ends that much before its last mark. They keep to the lawn: where the spot to
-- stand would be off it, such as on the porch the grass goes round, they stand at the mark itself. `open`: whether
-- there's room to stand somewhere for a mark, with nothing in between (no tree, no wall).
local ON_LAWN = 1.5 -- studs to the nearest mark (they're 2 apart)
function HelperWork.lanes(
	marks: { Mark },
	width: number,
	ahead: number,
	from: { number },
	open: Open?
): { Stand }
	if #marks == 0 then
		return {}
	end
	local along = longWay(marks)
	local function u(m: Mark): number
		return if along then m.x else m.z
	end
	local function v(m: Mark): number
		return if along then m.z else m.x
	end
	local v0, v1, u0, u1 = math.huge, -math.huge, math.huge, -math.huge
	for _, m in marks do
		v0, v1 = math.min(v0, v(m)), math.max(v1, v(m))
		u0, u1 = math.min(u0, u(m)), math.max(u1, u(m))
	end
	local lanes = math.max(1, math.ceil((v1 - v0 + 0.01) / width))
	local step = (v1 - v0) / lanes
	local byLane: { { Mark } } = {}
	for _, m in marks do
		local k = if step > 0 then math.min(lanes, 1 + math.floor((v(m) - v0) / step)) else 1
		byLane[k] = byLane[k] or {}
		table.insert(byLane[k], m)
	end
	local fu, fv = if along then from[1] else from[2], if along then from[2] else from[1]
	local first, last, by = 1, lanes, 1
	if math.abs(fv - v1) < math.abs(fv - v0) then
		first, last, by = lanes, 1, -1
	end
	local up = math.abs(fu - u0) <= math.abs(fu - u1)
	local function onLawn(x: number, z: number): boolean
		for _, m in marks do
			if far(m.x, m.z, x, z) <= ON_LAWN then
				return true
			end
		end
		return false
	end
	local stands: { Stand } = {}
	for k = first, last, by do
		local lane = byLane[k]
		if not lane then
			continue
		end
		local way = if up then 1 else -1
		table.sort(lane, function(a, b)
			if u(a) ~= u(b) then
				return (u(a) - u(b)) * way < 0
			end
			return v(a) < v(b)
		end)
		local middle = v0 + (k - 0.5) * step
		local start, finish = u(lane[1]), u(lane[#lane])
		local stop = finish - way * math.min(ahead, math.abs(finish - start)) -- (never back past the start)
		for _, m in lane do
			-- where the helper is when the tool gets to it
			local at = u(m) - way * ahead
			at = if way > 0 then math.clamp(at, start, stop) else math.clamp(at, stop, start)
			local prev = stands[#stands]
			local x, z = if along then at else middle, if along then middle else at
			if not onLawn(x, z) or (open and not open(x, z, m)) then
				x, z = m.x, m.z
			end
			if prev and far(prev.x, prev.z, x, z) < 0.05 then
				table.insert(prev.marks, m.i)
			else
				table.insert(stands, {
					x = x,
					z = z,
					fx = if along then x + way * 4 else x,
					fz = if along then z else z + way * 4,
					marks = { m.i },
				})
			end
		end
		up = not up
	end
	return stands
end

-- One after another, the nearest next (weeds, plants, litter, windows): a window's marks stay together, one column
-- after another from the top. `ahead`: how far from a mark with no place of its own they stop, on a side that's
-- `open`.
local ROUND = { 0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1, math.pi } -- (radians) this side of it first
function HelperWork.rounds(marks: { Mark }, ahead: number, from: { number }, open: Open?): { Stand }
	local groups: { { Mark } } = {}
	local byUnit: { [number]: { Mark } } = {}
	for _, m in marks do
		if m.unit then
			local g = byUnit[m.unit]
			if not g then
				g = {}
				byUnit[m.unit] = g
				table.insert(groups, g)
			end
			table.insert(g, m)
		else
			table.insert(groups, { m })
		end
	end
	local stands: { Stand } = {}
	local x, z = from[1], from[2]
	local function standOf(m: Mark): (number, number)
		if m.stand then
			return m.stand[1], m.stand[2]
		end
		local d = far(x, z, m.x, m.z)
		if d <= ahead and (not open or open(x, z, m)) then
			return x, z
		end
		local dx, dz = ahead, 0
		if d > 0.01 then
			dx, dz = (x - m.x) * ahead / d, (z - m.z) * ahead / d
		end
		if open then
			for _, a in ROUND do
				local ax = m.x + dx * math.cos(a) - dz * math.sin(a)
				local az = m.z + dx * math.sin(a) + dz * math.cos(a)
				if open(ax, az, m) then
					return ax, az
				end
			end
			return m.x, m.z
		end
		return m.x + dx, m.z + dz
	end
	local tries = 0
	while #groups > 0 and tries < GREEDY_MAX do
		tries += 1
		local best, bestFar = 1, math.huge
		for k, g in groups do
			local at = g[1].stand or { g[1].x, g[1].z }
			local d = far(x, z, at[1], at[2])
			if d < bestFar - 1e-6 then
				best, bestFar = k, d
			end
		end
		local g = table.remove(groups, best) :: { Mark }
		if g[1].unit then
			table.sort(g, function(a, b)
				local sa, sb = a.stand or { a.x, a.z }, b.stand or { b.x, b.z }
				local da, db = far(x, z, sa[1], sa[2]), far(x, z, sb[1], sb[2])
				if math.abs(da - db) > 0.1 then
					return da < db
				end
				return (a.y or 0) > (b.y or 0)
			end)
		end
		for _, m in g do
			local sx, sz = standOf(m)
			local prev = stands[#stands]
			if prev and m.unit and far(prev.x, prev.z, sx, sz) < 0.3 then
				table.insert(prev.marks, m.i)
			else
				table.insert(stands, { x = sx, z = sz, fx = m.x, fz = m.z, marks = { m.i } })
				x, z = sx, sz
			end
		end
	end
	return stands
end

-- The way to a place farther off, as the guide leads a player: onto a porch and off it by its steps, never through
-- the railing, and past a porch on the lawn before it (Config/Porches). `search` finds the way in between; without
-- one it's straight there. The last point is always the place itself.
function HelperWork.way(
	search: (Porches.Spot, Porches.Spot) -> { Porches.Spot }?,
	from: Porches.Spot,
	to: Porches.Spot
): { Porches.Spot }
	local porch = Porches.way(from, to)
	if porch and porch.whole then
		return porch.before
	end
	local points = if porch then table.clone(porch.before) else {}
	local after = if porch and #porch.after > 0 then porch.after else { to }
	local start = points[#points] or from
	local between = Porches.round(start, search(start, after[1]) or {})
	table.move(between, 1, #between, #points + 1, points)
	table.move(after, 1, #after, #points + 1, points)
	return points
end

-- A step aside for someone in the way: how far off their line to walk to pass them with ROOM between, on the side
-- they aren't. `yaw`: the way the helper goes. Returns the shift in x and z.
HelperWork.ROOM = 2.6 -- studs from middle to middle
function HelperWork.aside(yaw: number, x: number, z: number, people: { { number } }): (number, number)
	local rx, rz, fx, fz = math.cos(yaw), -math.sin(yaw), -math.sin(yaw), -math.cos(yaw)
	local room, shift = HelperWork.ROOM, 0
	for _, who in people do
		local dx, dz = who[1] - x, who[2] - z
		local along, across = dx * fx + dz * fz, dx * rx + dz * rz
		if math.abs(along) < room then
			local need = math.sqrt(room * room - along * along) - math.abs(across)
			if need > 0 and need > math.abs(shift) then
				shift = if across >= 0 then -need else need
			end
		end
	end
	return rx * shift, rz * shift
end

return HelperWork
