--!strict
-- The arithmetic of a vehicle on its route (Milestone 4C), shared by the server that drives the
-- traffic (TrafficService) and the screens that draw it (TrafficController), so both put every
-- vehicle in exactly the same place at the same moment.
--
--   * A route is a line of points on the road (x, z): straight along a lane, rounded through the
--     turns. `route` picks one through Maplewood's streets (Config/Traffic) and works out where on
--     it the junctions, crosswalks, turns and slow stretches are, as distances along it.
--   * A vehicle's motion is a speed plan from a moment: from speed v0 it speeds up or slows (at a)
--     to vT, then holds vT. `motion` gives how far along and how fast at any moment, so nothing
--     has to be sent while it holds a speed.
--   * `pose` places the body: its rear wheels follow the route and it points from them to its
--     front wheels (so it swings through a turn like a car does), with the front wheels steered
--     along the route.

-- Maplewood's streets (Config/Traffic, passed in, so this runs anywhere).
export type Lane = { id: string, dx: number, dz: number, at: number }
export type Junction = {
	id: string,
	x: number,
	z: number,
	hx: number,
	hz: number,
	allStop: boolean,
	stopBack: number,
}
export type Streets = {
	EDGE: number,
	LANES: { Lane },
	JUNCTIONS: { Junction },
	CROSSWALKS: { { id: string, x0: number, x1: number, z0: number, z1: number, stopGap: number } },
	TURN_CHANCE: { straight: number, right: number, left: number },
	JUNCTION_SPEED: number,
	RIGHT_TURN_SPEED: number,
	LEFT_TURN_SPEED: number,
}

local Drive = {}

export type Point = { number } -- { x, z }

export type Path = {
	pts: { Point },
	cum: { number }, -- the distance along to each point
	length: number,
}

export type Motion = {
	t0: number, -- server time it starts from
	s0: number, -- distance along the route then
	v0: number, -- speed then
	a: number, -- speeding up (+) or slowing (-), until it reaches vT
	vT: number,
}

export type Turn = { s0: number, s1: number, dir: string } -- "L" or "R"; the turn's start and end

export type Box = {
	id: string, -- Config/Traffic JUNCTIONS id
	sEnter: number,
	sExit: number,
	move: string, -- "<lane in>><lane out>", what it does there
	allStop: boolean,
	stopBack: number,
	points: { Point }, -- its way through, a point a stud
}

export type Cross = { id: string, sEnter: number, sExit: number, stopGap: number }
export type Zone = { s0: number, s1: number, speed: number }

export type Route = {
	pts: { Point },
	path: Path,
	turns: { Turn },
	boxes: { Box },
	crossings: { Cross },
	zones: { Zone }, -- slower stretches: through junctions and turns
}

----------------------------------------------------------------------------------------------------
-- Paths
----------------------------------------------------------------------------------------------------
-- Points are kept to a thousandth of a stud, as they're sent, so a path built from what the
-- screens are sent is the server's to the last digit.
function Drive.path(points: { Point }): Path
	local pts: { Point } = {}
	for _, p in points do
		local x, z = math.round(p[1] * 1000) / 1000, math.round(p[2] * 1000) / 1000
		local last = pts[#pts]
		if not last or math.abs(x - last[1]) + math.abs(z - last[2]) > 1e-4 then
			table.insert(pts, { x, z })
		end
	end
	local cum = { 0 }
	for i = 2, #pts do
		local dx, dz = pts[i][1] - pts[i - 1][1], pts[i][2] - pts[i - 1][2]
		cum[i] = cum[i - 1] + math.sqrt(dx * dx + dz * dz)
	end
	return { pts = pts, cum = cum, length = cum[#cum] }
end

-- The stretch (from point i to i + 1) that distance s is on; before the start and past the end,
-- the first and last.
local function stretch(path: Path, s: number): number
	local cum = path.cum
	local n = #cum
	if n < 2 or s <= 0 then
		return 1
	end
	if s >= cum[n] then
		return n - 1
	end
	local lo, hi = 1, n - 1
	while lo < hi do
		local mid = (lo + hi + 1) // 2
		if cum[mid] <= s then
			lo = mid
		else
			hi = mid - 1
		end
	end
	return lo
end

-- The point at distance s along; before the start and past the end it carries straight on.
function Drive.at(path: Path, s: number): (number, number)
	local pts = path.pts
	if #pts < 2 then
		local p = pts[1] or { 0, 0 }
		return p[1], p[2]
	end
	local i = stretch(path, s)
	local a, b = pts[i], pts[i + 1]
	local len = path.cum[i + 1] - path.cum[i]
	local f = if len > 0 then (s - path.cum[i]) / len else 0
	return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
end

-- The direction the path runs at distance s (a unit x, z).
function Drive.direction(path: Path, s: number): (number, number)
	local pts = path.pts
	if #pts < 2 then
		return 0, -1
	end
	local i = stretch(path, s)
	local dx, dz = pts[i + 1][1] - pts[i][1], pts[i + 1][2] - pts[i][2]
	local len = math.sqrt(dx * dx + dz * dz)
	if len <= 0 then
		return 0, -1
	end
	return dx / len, dz / len
end

-- The turn about the vertical (radians) that faces a body (whose front is -z) along dx, dz.
function Drive.yaw(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

local function wrap(angle: number): number
	return (angle + math.pi) % (2 * math.pi) - math.pi
end

-- Where the middle of a body is and which way it faces, at distance s along (s is where the middle
-- would be on a straight road), and how far its front wheels are steered (radians, + is left).
function Drive.pose(
	path: Path,
	s: number,
	frontAxle: number,
	rearAxle: number
): (number, number, number, number)
	local fx, fz = Drive.at(path, s + frontAxle)
	local rx, rz = Drive.at(path, s - rearAxle)
	local hx, hz = fx - rx, fz - rz
	local len = math.sqrt(hx * hx + hz * hz)
	if len < 1e-4 then
		hx, hz = Drive.direction(path, s)
	else
		hx, hz = hx / len, hz / len
	end
	local yaw = Drive.yaw(hx, hz)
	local tx, tz = Drive.direction(path, s + frontAxle)
	local steer = math.clamp(wrap(Drive.yaw(tx, tz) - yaw), -0.6, 0.6)
	return rx + hx * rearAxle, rz + hz * rearAxle, yaw, steer
end

----------------------------------------------------------------------------------------------------
-- Motion
----------------------------------------------------------------------------------------------------
-- How far along and how fast at server time t.
function Drive.motion(m: Motion, t: number): (number, number)
	local dt = math.max(0, t - m.t0)
	local a = m.a
	if a == 0 or m.vT == m.v0 or (m.vT - m.v0) * a < 0 then
		return m.s0 + m.v0 * dt, m.v0
	end
	local reach = (m.vT - m.v0) / a
	if dt < reach then
		return m.s0 + m.v0 * dt + 0.5 * a * dt * dt, m.v0 + a * dt
	end
	return m.s0 + m.v0 * reach + 0.5 * a * reach * reach + m.vT * (dt - reach), m.vT
end

-- As sent to the screens: which route it's for, then the motion.
function Drive.encode(serial: number, m: Motion): string
	return string.format("%d,%.3f,%.3f,%.3f,%.3f,%.3f", serial, m.t0, m.s0, m.v0, m.a, m.vT)
end

function Drive.decode(text: string): (number?, Motion?)
	local parts = string.split(text, ",")
	if #parts ~= 6 then
		return nil, nil
	end
	local n = {}
	for i, p in parts do
		local v = tonumber(p)
		if not v then
			return nil, nil
		end
		n[i] = v
	end
	return n[1], { t0 = n[2], s0 = n[3], v0 = n[4], a = n[5], vT = n[6] }
end

----------------------------------------------------------------------------------------------------
-- Routes through Maplewood
----------------------------------------------------------------------------------------------------
local function lane(streets: Streets, id: string): Lane
	for _, l in streets.LANES do
		if l.id == id then
			return l
		end
	end
	error(`no lane {id}`)
end

-- A lane's point u studs along it (u runs from -EDGE where it starts to EDGE where it ends).
local function onLane(l: Lane, u: number): Point
	if l.dx ~= 0 then
		return { l.dx * u, l.at }
	end
	return { l.at, l.dz * u }
end

-- Where a junction's middle is along a lane, and half the box's length along it; nil if the lane
-- doesn't cross it.
local function across(l: Lane, j: Junction): (number?, number)
	if l.dx ~= 0 then
		if math.abs(l.at - j.z) < j.hz then
			return j.x * l.dx, j.hx
		end
	elseif math.abs(l.at - j.x) < j.hx then
		return j.z * l.dz, j.hz
	end
	return nil, 0
end

-- The lane through junction j going `side` ("R" or "L") of lane l.
local function turnLane(streets: Streets, l: Lane, j: Junction, side: string): Lane?
	-- right of a heading (dx, dz) is (-dz, dx) with y up; left is the opposite
	local rx, rz = -l.dz, l.dx
	if side == "L" then
		rx, rz = -rx, -rz
	end
	for _, other in streets.LANES do
		if other.dx == rx and other.dz == rz and across(other, j) then
			return other
		end
	end
	return nil
end

local function inside(x: number, z: number, x0: number, x1: number, z0: number, z1: number): boolean
	return x >= x0 and x <= x1 and z >= z0 and z <= z1
end

-- The stretches of a path inside a box, in order, as { from, to } distances.
local function runs(path: Path, x0: number, x1: number, z0: number, z1: number): { { number } }
	local out = {}
	local step = 0.25
	local open: number? = nil
	local s = 0
	while s <= path.length + step do
		local x, z = Drive.at(path, math.min(s, path.length))
		local is = inside(x, z, x0, x1, z0, z1)
		if is and not open then
			open = s
		elseif not is and open then
			table.insert(out, { open, s - step })
			open = nil
		end
		s += step
	end
	if open then
		table.insert(out, { open, path.length })
	end
	return out
end

-- A random route: in at the start of a lane (startLane, or any), through the junctions it meets
-- (straight on, right or left, Config/Traffic TURN_CHANCE), out at the end of whatever lane it's
-- on. Pass `choices` ("S", "R", "L", one a junction) to choose the turns instead.
function Drive.route(streets: Streets, r: Random, startLane: string?, choices: { string }?): Route
	local l = if startLane then lane(streets, startLane) else streets.LANES[r:NextInteger(1, #streets.LANES)]
	local u = -streets.EDGE
	local pts: { Point } = { onLane(l, u) }
	local turns: { Turn } = {}
	local passes: { { id: string, move: string, kind: string, j: Junction } } = {}
	local turnPoints: { { a: number, b: number, dir: string } } = {}
	local chance = streets.TURN_CHANCE
	local made = 0
	while true do
		-- the next junction ahead on this lane
		local nextJ: Junction? = nil
		local nextU, nextHalf = math.huge, 0
		for _, j in streets.JUNCTIONS do
			local c, half = across(l, j)
			if c and c - half > u + 0.5 and c < nextU then
				nextJ, nextU, nextHalf = j, c, half
			end
		end
		if not nextJ then
			table.insert(pts, onLane(l, streets.EDGE))
			break
		end
		local j = nextJ :: Junction
		made += 1
		local choice = "S"
		if choices then
			choice = choices[made] or "S"
		else
			local roll = r:NextNumber()
			choice = if roll < chance.right then "R" elseif roll < chance.right + chance.left then "L" else "S"
		end
		local out = if choice ~= "S" then turnLane(streets, l, j, choice) else nil
		if not out then
			table.insert(passes, { id = j.id, move = `{l.id}>{l.id}`, kind = "S", j = j })
			u = nextU + nextHalf
			continue
		end
		local o = out :: Lane
		-- round the corner: from where the lane enters the box to where the new lane leaves it,
		-- curving about the point the two lanes' lines cross
		local a = onLane(l, nextU - nextHalf)
		local oc, oHalf = across(o, j)
		local ou = (oc :: number) + oHalf
		local b = onLane(o, ou)
		local cx, cz
		if l.dx ~= 0 then
			cx, cz = o.at, l.at
		else
			cx, cz = l.at, o.at
		end
		table.insert(pts, a)
		local first = #pts
		local SAMPLES = 10
		for k = 1, SAMPLES do
			local t = k / SAMPLES
			local w0, w1, w2 = (1 - t) * (1 - t), 2 * (1 - t) * t, t * t
			table.insert(pts, { w0 * a[1] + w1 * cx + w2 * b[1], w0 * a[2] + w1 * cz + w2 * b[2] })
		end
		table.insert(turnPoints, { a = first, b = #pts, dir = choice })
		table.insert(passes, { id = j.id, move = `{l.id}>{o.id}`, kind = choice, j = j })
		l, u = o, ou
	end

	-- now the distances along it
	local path = Drive.path(pts)
	local function distanceTo(p: Point): number
		-- the first point of the path at p
		for i, q in path.pts do
			if math.abs(q[1] - p[1]) + math.abs(q[2] - p[2]) < 2e-3 then
				return path.cum[i]
			end
		end
		return 0
	end
	for _, tp in turnPoints do
		table.insert(turns, { s0 = distanceTo(pts[tp.a]), s1 = distanceTo(pts[tp.b]), dir = tp.dir })
	end
	local boxes: { Box } = {}
	local zones: { Zone } = {}
	local found: { { number } } = {}
	local foundJ: { Junction } = {}
	for _, j in streets.JUNCTIONS do
		for _, run in runs(path, j.x - j.hx, j.x + j.hx, j.z - j.hz, j.z + j.hz) do
			table.insert(found, run)
			table.insert(foundJ, j)
		end
	end
	-- in the order they're met
	local order = {}
	for i in found do
		table.insert(order, i)
	end
	table.sort(order, function(x, y)
		return found[x][1] < found[y][1]
	end)
	for k, i in order do
		local pass = passes[k]
		local j = foundJ[i]
		local run = found[i]
		local points: { Point } = {}
		local s = run[1]
		while s <= run[2] do
			local x, z = Drive.at(path, s)
			table.insert(points, { x, z })
			s += 1
		end
		table.insert(boxes, {
			id = j.id,
			sEnter = run[1],
			sExit = run[2],
			move = if pass and pass.id == j.id then pass.move else j.id,
			allStop = j.allStop,
			stopBack = j.stopBack,
			points = points,
		})
		local kind = if pass then pass.kind else "S"
		local speed = if kind == "R"
			then streets.RIGHT_TURN_SPEED
			elseif kind == "L" then streets.LEFT_TURN_SPEED
			else streets.JUNCTION_SPEED
		table.insert(zones, { s0 = run[1], s1 = run[2], speed = speed })
	end
	local crossings: { Cross } = {}
	for _, c in streets.CROSSWALKS do
		for _, run in runs(path, c.x0, c.x1, c.z0, c.z1) do
			table.insert(crossings, { id = c.id, sEnter = run[1], sExit = run[2], stopGap = c.stopGap })
		end
	end
	table.sort(crossings, function(x, y)
		return x.sEnter < y.sEnter
	end)
	return { pts = path.pts, path = path, turns = turns, boxes = boxes, crossings = crossings, zones = zones }
end

-- The nearest two ways through a junction come to each other (studs).
function Drive.apart(a: { Point }, b: { Point }): number
	local best = math.huge
	for _, p in a do
		for _, q in b do
			local dx, dz = p[1] - q[1], p[2] - q[2]
			local d = dx * dx + dz * dz
			if d < best then
				best = d
			end
		end
	end
	return math.sqrt(best)
end

return Drive
