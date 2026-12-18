--!strict
-- (Milestone 12.4) A route finder for one vehicle without a trailer (planning only): can it get from
-- one pose to another on the paving, keeping a gap from what stands there, going forwards and
-- backwards (hybrid A*)? Used for Collision & Recovery's tow trucks, where the lot is narrower
-- than the truck's turning circle, so every way in or out needs a reverse somewhere.
-- Coordinates as truck-sim.luau: x east, z south, heading 0 = east, 90 = south (degrees outside,
-- radians inside). A pose is the rear axle's centre and the heading.
local S = require("./motor-row-sim")

local T = {}
local cos, sin, tan, abs, floor, sqrt, pi = math.cos, math.sin, math.tan, math.abs, math.floor, math.sqrt, math.pi
local CELL = 0.25

local function wrap(a: number): number
	return (a + pi) % (2 * pi) - pi
end
T.wrap = wrap

-- The map: every 0.25-stud cell is "ok" (on the paving and `gap` clear of every obstacle), and may be
-- marked "forwards only" (the street: never reversing on it).
function T.map(layout: any, gap: number): any
	local b = layout.bounds
	local nx, nz = math.ceil((b.x1 - b.x0) / CELL), math.ceil((b.z1 - b.z0) / CELL)
	local ok, fwd = {}, {}
	for j = 0, nz - 1 do
		local z = b.z0 + (j + 0.5) * CELL
		for i = 0, nx - 1 do
			local x = b.x0 + (i + 0.5) * CELL
			-- on the paving: every corner of the cell is on some piece of it (so the exact check
			-- agrees at the paving's edges)
			local good = true
			for _, c in { { -0.4, -0.4 }, { 0.4, -0.4 }, { -0.4, 0.4 }, { 0.4, 0.4 } } do -- (0.275 beyond the cell: the body's points are half a stud apart)
				local on = false
				for _, a in layout.paving do
					if S.inside(x + c[1], z + c[2], a) then
						on = true
						break
					end
				end
				if not on then
					good = false
					break
				end
			end
			if good then
				for _, o in layout.obstacles do
					if S.dist(x, z, o) < gap + 0.1 then -- (so anywhere in the cell keeps the gap, near enough)
						good = false
						break
					end
				end
			end
			local k = j * nx + i
			ok[k] = good
			if good and layout.forwardOnly then
				for _, f in layout.forwardOnly do
					if S.inside(x, z, f) then
						fwd[k] = true
						break
					end
				end
			end
		end
	end
	return { b = b, nx = nx, nz = nz, ok = ok, fwd = fwd }
end

-- The points checked on the vehicle: its outline every stud and its centre line, from the rear axle
local function bodyPoints(v: any): { { number } }
	local pts = {}
	local l0, l1, hw = -v.ro, v.wb + v.fo, v.w / 2
	local nl = math.ceil((l1 - l0) * 2)
	for i = 0, nl do
		local l = l0 + (l1 - l0) * i / nl
		table.insert(pts, { l, -hw })
		table.insert(pts, { l, hw })
		if i % 4 == 0 then table.insert(pts, { l, 0 }) end
	end
	local nw = math.ceil(v.w * 2)
	for i = 1, nw - 1 do
		local m = -hw + v.w * i / nw
		table.insert(pts, { l0, m })
		table.insert(pts, { l1, m })
	end
	return pts
end

-- 0 = clear, 1 = blocked, 2 = only forwards
local function poseState(m: any, pts: { { number } }, x: number, z: number, th: number): number
	local c, s = cos(th), sin(th)
	local b = m.b
	local fwdOnly = false
	for _, p in pts do
		local px = x + c * p[1] - s * p[2]
		local pz = z + s * p[1] + c * p[2]
		local i, j = floor((px - b.x0) / CELL), floor((pz - b.z0) / CELL)
		if i < 0 or j < 0 or i >= m.nx or j >= m.nz then return 1 end
		local k = j * m.nx + i
		if not m.ok[k] then return 1 end
		if m.fwd[k] then fwdOnly = true end
	end
	return if fwdOnly then 2 else 0
end
T.poseState = poseState

-- Where a motion of `len` studs at curvature k (dir +1 forwards, -1 backwards) ends
local function move(x: number, z: number, th: number, k: number, ds: number): (number, number, number)
	if abs(k) < 1e-9 then return x + cos(th) * ds, z + sin(th) * ds, th end
	local th2 = th + k * ds
	return x + (sin(th2) - sin(th)) / k, z - (cos(th2) - cos(th)) / k, th2
end
T.move = move

-- How far each cell's centre is from the nearest cell that isn't ok (studs; a chamfer distance).
local function clearance(m: any): { [number]: number }
	if m.clear then return m.clear end
	local nx, nz, ok = m.nx, m.nz, m.ok
	local d: { [number]: number } = {}
	local D1, D2 = CELL, CELL * sqrt(2)
	for k = 0, nx * nz - 1 do
		d[k] = if ok[k] then 1e9 else 0
	end
	local function at(i: number, j: number): number
		if i < 0 or j < 0 or i >= nx or j >= nz then return 0 end
		return d[j * nx + i]
	end
	for j = 0, nz - 1 do
		for i = 0, nx - 1 do
			local k = j * nx + i
			if d[k] > 0 then
				d[k] = math.min(d[k], at(i - 1, j) + D1, at(i, j - 1) + D1, at(i - 1, j - 1) + D2, at(i + 1, j - 1) + D2)
			end
		end
	end
	for j = nz - 1, 0, -1 do
		for i = nx - 1, 0, -1 do
			local k = j * nx + i
			if d[k] > 0 then
				d[k] = math.min(d[k], at(i + 1, j) + D1, at(i, j + 1) + D1, at(i + 1, j + 1) + D2, at(i - 1, j + 1) + D2)
			end
		end
	end
	m.clear = d
	return d
end

-- The distance (studs, round what stands there) from every cell to the goal's, through the cells
-- with room for the vehicle's axle (`room` from anything): the search's guide, so it heads down the
-- lane rather than up the street.
local function guide(m: any, gx: number, gz: number, room: number): { [number]: number }
	local nx, nz, b = m.nx, m.nz, m.b
	local clear = clearance(m)
	local dist: { [number]: number } = {}
	local gi = math.clamp(floor((gx - b.x0) / CELL), 0, nx - 1)
	local gj = math.clamp(floor((gz - b.z0) / CELL), 0, nz - 1)
	local heap: { { number } } = {}
	local function push(dd: number, k: number)
		table.insert(heap, { dd, k })
		local i = #heap
		while i > 1 do
			local p = i // 2
			if heap[p][1] <= heap[i][1] then break end
			heap[p], heap[i] = heap[i], heap[p]
			i = p
		end
	end
	local function pop(): { number }
		local top = heap[1]
		local last = table.remove(heap) :: { number }
		if #heap > 0 then
			heap[1] = last
			local i = 1
			while true do
				local l, r, s = 2 * i, 2 * i + 1, i
				if l <= #heap and heap[l][1] < heap[s][1] then s = l end
				if r <= #heap and heap[r][1] < heap[s][1] then s = r end
				if s == i then break end
				heap[s], heap[i] = heap[i], heap[s]
				i = s
			end
		end
		return top
	end
	local g0 = gj * nx + gi
	dist[g0] = 0
	push(0, g0)
	local STEPS = { { 1, 0, CELL }, { -1, 0, CELL }, { 0, 1, CELL }, { 0, -1, CELL }, { 1, 1, CELL * sqrt(2) }, { 1, -1, CELL * sqrt(2) }, { -1, 1, CELL * sqrt(2) }, { -1, -1, CELL * sqrt(2) } }
	while #heap > 0 do
		local top = pop()
		local dd, k = top[1], top[2]
		if dd <= (dist[k] or math.huge) then
			local i, j = k % nx, k // nx
			for _, s in STEPS do
				local ii, jj = i + s[1], j + s[2]
				if ii >= 0 and jj >= 0 and ii < nx and jj < nz then
					local kk = jj * nx + ii
					if clear[kk] >= room then
						local nd = dd + s[3]
						if nd < (dist[kk] or math.huge) then
							dist[kk] = nd
							push(nd, kk)
						end
					end
				end
			end
		end
	end
	return dist
end

-- The search. `start` { x, z, h (deg) }; `goal` { x, z, h (deg), len (how far the final straight
-- along the goal's heading may be) }, or a goal area: { x, z (where the search heads for), test =
-- function(x, z, th) }. Returns the moves { { dir, k, len } } or nil, and the number of states
-- looked at.
function T.find(v: any, m: any, start: any, goal: any, opts: any?): ({ any }?, number)
	local o = opts or {}
	local STEP = o.step or 2
	local MAXN = o.max or 600000
	local SWITCH = o.switch or 60 -- the cost of changing direction
	local REV = o.rev or 1.6 -- reversing costs more per stud
	local kmax = tan(v.steer) / v.wb
	local ks = { -kmax, -kmax * 0.5, 0, kmax * 0.5, kmax }
	local pts = bodyPoints(v)
	local gth = math.rad(goal.h or 0)
	local gx, gz = goal.x, goal.z
	local ux, uz = cos(gth), sin(gth) -- the goal heading's direction

	local function key(x: number, z: number, th: number, dir: number): number
		local a = floor(((th % (2 * pi)) / (2 * pi)) * 72 + 0.5) % 72
		return ((floor(x + 0.5) + 1000) * 4000 + (floor(z + 0.5) + 2000)) * 144 + a * 2 + (if dir > 0 then 1 else 0)
	end

	-- the last move: straight along the goal's axis into the goal pose (either way)
	local function shot(x: number, z: number, th: number): any?
		if abs(wrap(th - gth)) > math.rad(3) then return nil end
		local dx, dz = gx - x, gz - z
		local along = dx * ux + dz * uz
		local across = -dx * uz + dz * ux
		if abs(across) > 0.6 or abs(along) > (goal.len or 60) then return nil end
		local dir = if along >= 0 then 1 else -1
		local n = math.max(1, math.ceil(abs(along)))
		for i = 1, n do
			local t = i / n
			local st = poseState(m, pts, x + dx * t, z + dz * t, th)
			if st == 1 or (st == 2 and dir < 0) then return nil end
		end
		return { dir = dir, k = 0, len = abs(along), straight = { gx, gz } }
	end

	local heap: { any } = {}
	local function push(n: any)
		table.insert(heap, n)
		local i = #heap
		while i > 1 do
			local p = i // 2
			if heap[p].f <= heap[i].f then break end
			heap[p], heap[i] = heap[i], heap[p]
			i = p
		end
	end
	local function pop(): any
		local top = heap[1]
		local last = table.remove(heap)
		if #heap > 0 then
			heap[1] = last
			local i = 1
			while true do
				local l, r, s = 2 * i, 2 * i + 1, i
				if l <= #heap and heap[l].f < heap[s].f then s = l end
				if r <= #heap and heap[r].f < heap[s].f then s = r end
				if s == i then break end
				heap[s], heap[i] = heap[i], heap[s]
				i = s
			end
		end
		return top
	end
	-- the guide: the way round what stands there to the goal, for the rear axle (half the vehicle's
	-- width clear, a little less so the goal's own cell is in it); straight-line where it can't reach
	local field = guide(m, gx, gz, v.w / 2 - 0.75)
	local b = m.b
	local function h(x: number, z: number): number
		local i, j = floor((x - b.x0) / CELL), floor((z - b.z0) / CELL)
		local d = if i >= 0 and j >= 0 and i < m.nx and j < m.nz then field[j * m.nx + i] else nil
		return d or (1000 + sqrt((x - gx) ^ 2 + (z - gz) ^ 2))
	end
	local sth = math.rad(start.h)
	push({ x = start.x, z = start.z, th = sth, g = 0, f = h(start.x, start.z), dir = 0, parent = nil, mv = nil })
	local closed = {}
	local n = 0
	while #heap > 0 and n < MAXN do
		local cur = pop()
		local kk = key(cur.x, cur.z, cur.th, cur.dir)
		if not closed[kk] then
			closed[kk] = true
			n += 1
			local last = if goal.test then nil else shot(cur.x, cur.z, cur.th)
			if goal.test and cur.parent and goal.test(cur.x, cur.z, cur.th) then
				local moves = {}
				local c = cur
				while c.parent do
					table.insert(moves, 1, c.mv)
					c = c.parent
				end
				return moves, n
			end
			if last then
				local moves = { last }
				local c = cur
				while c.parent do
					table.insert(moves, 1, c.mv)
					c = c.parent
				end
				return moves, n
			end
			for _, dir in { 1, -1 } do
				for _, k in ks do
					local x, z, th = cur.x, cur.z, cur.th
					local okm = true
					for _ = 1, STEP * 2 do -- (every half stud, so a corner isn't cut between checks)
						x, z, th = move(x, z, th, k, dir * 0.5)
						local st = poseState(m, pts, x, z, th)
						if st == 1 or (st == 2 and dir < 0) then
							okm = false
							break
						end
					end
					if okm then
						local g = cur.g + STEP * (if dir < 0 then REV else 1)
						if cur.dir ~= 0 and cur.dir ~= dir then g += SWITCH end
						if cur.mv and cur.mv.k ~= k then g += 0.3 end
						push({ x = x, z = z, th = th, g = g, f = g + h(x, z), dir = dir, parent = cur, mv = { dir = dir, k = k, len = STEP } })
					end
				end
			end
		end
	end
	return nil, n
end

-- The poses along the moves, every `every` studs (for an exact check with motor-row-sim's S.check)
function T.poses(start: any, moves: { any }, every: number?): { any }
	local e = every or 0.5
	local x, z, th = start.x, start.z, math.rad(start.h)
	local out = { { x = x, z = z, th = th, ph = th } }
	for _, mv in moves do
		local n = math.max(1, math.ceil(mv.len / e))
		local ds = mv.len / n * mv.dir
		for _ = 1, n do
			x, z, th = move(x, z, th, mv.k, ds)
			table.insert(out, { x = x, z = z, th = th, ph = th })
		end
		if mv.straight then x, z = mv.straight[1], mv.straight[2] end
	end
	return out
end

-- A summary: how many times it changes direction, and the studs forwards and backwards
function T.summary(moves: { any }): (number, number, number)
	local switches, fwd, rev, last = 0, 0, 0, 0
	for _, mv in moves do
		if last ~= 0 and mv.dir ~= last then switches += 1 end
		last = mv.dir
		if mv.dir > 0 then fwd += mv.len else rev += mv.len end
	end
	return switches, fwd, rev
end

return T
