--!strict
-- Truck turning and backing simulator for the Transportation & Logistics Academy (planning only).
-- A kinematic model: the tractor (or a truck or van) steers about its rear axle and a trailer is
-- towed from a kingpin over the tractor's rear axle. The model is exact for slow yard driving and
-- reversible: a vehicle backing into a dock passes through exactly the poses of the same vehicle
-- pulling out of it, so a dock is checked by driving out of it.
--
-- Coordinates: world studs, x east, z south (north is -z). A heading of 0 points east, +90 south.
-- Steering is set from each vehicle's design turning radius (the AASHTO design vehicles for the
-- trucks), which turns wider than the game's own truck checks, so the results are on the safe side.

local M = {}

local sin, cos, tan, asin, sqrt, abs, rad, deg = math.sin, math.cos, math.tan, math.asin, math.sqrt, math.abs, math.rad, math.deg

export type Vehicle = {
	key: string, name: string,
	w: number, -- body width
	fo: number, -- front overhang ahead of the front axle
	wb: number, -- wheelbase (tractor or unit)
	ro: number, -- body behind the rear axle (tractor or unit)
	ctr: number, -- design centreline turning radius of the front axle
	-- trailer (tractor-trailers only); the kingpin sits over the tractor's rear axle
	kpf: number?, -- trailer front ahead of the kingpin
	wb2: number?, -- kingpin to the trailer axle (tandem centre)
	tro: number?, -- trailer body behind its axle
	length: number,
	steer: number, -- max steering angle (radians), from ctr
	track: number?, -- wheel track for inner-wheel radius checks (outer faces)
}

local function vehicle(v: any): Vehicle
	v.steer = asin(v.wb / v.ctr)
	if v.wb2 then
		v.length = v.fo + v.wb + v.wb2 + v.tro
	else
		v.length = v.fo + v.wb + v.ro
	end
	return v :: Vehicle
end

-- The game's vehicles (1 stud is about 1 ft). Widths are the game's (box truck 9.5, van 8.7).
M.vehicles = {
	-- cargo van, 19.7 long (the game's van)
	van = vehicle({ key = "van", name = "Van", w = 8.7, fo = 3.0, wb = 12.5, ro = 4.2, ctr = 21 }),
	-- box truck, 35 long (the game's box truck); turning from AASHTO SU-30 (centreline 38)
	box = vehicle({ key = "box", name = "Box truck", w = 9.5, fo = 4, wb = 21, ro = 10, ctr = 38 }),
	-- city tractor-trailer: day cab + 33-ft trailer, the AASHTO WB-40 (45.5 long, centreline 36)
	city = vehicle({ key = "city", name = "City tractor-trailer (33 trailer)", w = 9.5, fo = 3, wb = 12.5, ro = 2.5, ctr = 36, kpf = 3, wb2 = 25.5, tro = 4.5 }),
	-- (2026-12-16, the Class A vehicle) the same day cab with a 28-ft pup trailer, 40.5 long: a single-axle
	-- dry van pup, 102 in wide, its kingpin 36 in from the front (Wabash's standard setting) and its
	-- axle 3 ft from the rear, so 22 ft from kingpin to axle
	pup = vehicle({ key = "pup", name = "Day cab with a 28-ft pup", w = 9.5, fo = 3, wb = 12.5, ro = 2.5, ctr = 36, kpf = 3, wb2 = 22, tro = 3 }),
	-- highway tractor-trailers, for comparison: AASHTO WB-62 (48 trailer) and WB-67 (53 trailer)
	wb62 = vehicle({ key = "wb62", name = "Tractor-trailer, 48 trailer (WB-62)", w = 9.5, fo = 4, wb = 19.5, ro = 2.5, ctr = 41, kpf = 4, wb2 = 41, tro = 3 }),
	wb67 = vehicle({ key = "wb67", name = "Tractor-trailer, 53 trailer (WB-67)", w = 9.5, fo = 4, wb = 19.5, ro = 2.5, ctr = 41, kpf = 3, wb2 = 45.5, tro = 4.5 }),
}

-- (2026-12-17) The vehicles as built in Grind Line Test, measured there. They are a little shorter
-- than the planning sizes above: the box truck 30.8 (planned 35), the day cab and pup 39.5 (40.5),
-- the van 19.9 (19.7). Same widths and the same steering angles as the planning sizes. Run any check
-- with SIM_MODELS=1 to use these in place of van, box and pup. The day cab's kingpin sits 0.95
-- behind its rear axle; here it is taken at the axle with the trailer 0.95 longer behind it, which
-- swings the trailer a little wider than the real one (on the safe side).
M.models = {
	van = vehicle({ key = "van", name = "Van (as built)", w = 8.7, fo = 3.5, wb = 12.1, ro = 4.3, ctr = 12.1 * 21 / 12.5 }),
	box = vehicle({ key = "box", name = "Box truck (as built)", w = 9.5, fo = 2.9, wb = 19.9, ro = 8.0, ctr = 19.9 * 38 / 21 }),
	pup = vehicle({ key = "pup", name = "Day cab and pup (as built)", w = 9.5, fo = 2.95, wb = 10.6, ro = 2.75, ctr = 10.6 * 36 / 12.5, kpf = 2.05, wb2 = 21.45, tro = 4.5 }),
	-- (2026-12-17) the sleeper tractor and 53-ft dry van (VehicleKit.luau), 73.5 long as the WB-67: the
	-- tractor's wheelbase 17.3 to the tandem's centre, with the WB-67's steering angle; its kingpin sits
	-- 1.81 behind the tandem's centre, taken at the axle with the trailer 1.81 longer, as the day cab's
	sleeper53 = vehicle({ key = "sleeper53", name = "Sleeper tractor and 53-ft van (as built)", w = 8.84, fo = 4.39, wb = 17.29, ro = 4.31, ctr = 17.29 * 41 / 19.5, kpf = 3 - 1.81, wb2 = 45.5 + 1.81, tro = 4.5 }),
}
if require("@lune/process").env.SIM_MODELS == "1" then
	for k, v in M.models do M.vehicles[k] = v end
end

export type State = { x: number, z: number, th: number, ph: number }

-- A pose from the tractor's rear axle position and heading (degrees); the trailer starts in line.
function M.pose(x: number, z: number, headingDeg: number, trailerDeg: number?): State
	return { x = x, z = z, th = rad(headingDeg), ph = rad(trailerDeg or headingDeg) }
end

-- Where the rear axle must be so that the vehicle's rear end is at (x, z) facing headingDeg
-- (the vehicle and trailer in line). Used to place a truck backed onto a dock.
function M.poseFromRear(v: Vehicle, x: number, z: number, headingDeg: number): State
	local back = if v.wb2 then (v.wb2 :: number) + (v.tro :: number) else v.ro
	local h = rad(headingDeg)
	return { x = x + cos(h) * back, z = z + sin(h) * back, th = h, ph = h }
end

local function copy(s: State): State
	return { x = s.x, z = s.z, th = s.th, ph = s.ph }
end

-- One step of ds studs (negative = reversing) at steering angle delta (+ turns right).
local function step(v: Vehicle, s: State, ds: number, delta: number)
	local k = tan(delta) / v.wb
	local thm = s.th + 0.5 * ds * k
	s.x += cos(thm) * ds
	s.z += sin(thm) * ds
	if v.wb2 then
		local wb2 = v.wb2 :: number
		local phm = s.ph + 0.5 * ds * sin(thm - s.ph) / wb2
		s.ph += ds * sin(thm - phm) / wb2
	end
	s.th += ds * k
end

-- The body outlines at a pose: a list of polygons (4 corners each), tractor or unit first.
function M.bodies(v: Vehicle, s: State): { { { number } } }
	local out = {}
	local function box(cx: number, cz: number, h: number, back: number, front: number, w: number)
		local ux, uz = cos(h), sin(h)
		local nx, nz = -uz, ux
		local hw = w / 2
		return {
			{ cx + ux * front + nx * hw, cz + uz * front + nz * hw },
			{ cx + ux * front - nx * hw, cz + uz * front - nz * hw },
			{ cx - ux * back - nx * hw, cz - uz * back - nz * hw },
			{ cx - ux * back + nx * hw, cz - uz * back + nz * hw },
		}
	end
	table.insert(out, box(s.x, s.z, s.th, v.ro, v.wb + v.fo, v.w))
	if v.wb2 then
		table.insert(out, box(s.x, s.z, s.ph, (v.wb2 :: number) + (v.tro :: number), v.kpf :: number, v.w))
	end
	return out
end

-- Points around a polygon, about every `gap` studs.
local function perimeter(poly: { { number } }, gap: number): { { number } }
	local pts = {}
	for i = 1, #poly do
		local a, b = poly[i], poly[i % #poly + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local n = math.max(1, math.ceil(sqrt(dx * dx + dz * dz) / gap))
		for j = 0, n - 1 do
			table.insert(pts, { a[1] + dx * j / n, a[2] + dz * j / n })
		end
	end
	return pts
end

-- A program is a list of moves:
--   { d = studs }                       straight (negative reverses)
--   { d = studs, steer = "L"|"R"|deg }  at a steering angle (deg: + right)
--   { turn = "L"|"R", to = headingDeg }  full lock forward until the tractor faces `to`
--   { align = studs }                   straight ahead until the trailer is in line (or `align` studs)
-- run() returns every pose, `every` studs apart.
function M.run(v: Vehicle, start: State, program: { any }, every: number?): { State }
	local gap = every or 0.5
	local s = copy(start)
	local poses = { copy(s) }
	local function steerOf(x: any): number
		if x == "L" then return -v.steer end
		if x == "R" then return v.steer end
		if typeof(x) == "number" then return rad(x) end
		return 0
	end
	local function go(dist: number, delta: number)
		local n = math.max(1, math.ceil(abs(dist) / gap))
		local ds = dist / n
		for _ = 1, n do
			step(v, s, ds, delta)
			table.insert(poses, copy(s))
		end
	end
	for _, mv in program do
		if mv.turn then
			local delta = steerOf(mv.turn)
			local target = rad(mv.to)
			local guard = 0
			local function diff(): number
				local d = (target - s.th + math.pi) % (2 * math.pi) - math.pi
				return d
			end
			while abs(diff()) > 1e-3 and guard < 4000 do
				local k = tan(abs(delta)) / v.wb
				local remain = abs(diff()) / k
				go(math.min(gap, remain), delta)
				guard += 1
			end
			s.th = target
		elseif mv.align then
			local limit = mv.align
			local done = 0
			while v.wb2 and abs((s.th - s.ph + math.pi) % (2 * math.pi) - math.pi) > rad(0.5) and done < limit do
				go(gap, 0)
				done += gap
			end
		else
			go(mv.d, steerOf(mv.steer))
		end
	end
	return poses
end

export type Rect = { x0: number, x1: number, z0: number, z1: number, name: string? }

local function distToRect(px: number, pz: number, r: Rect): number
	local dx = math.max(r.x0 - px, 0, px - r.x1)
	local dz = math.max(r.z0 - pz, 0, pz - r.z1)
	if dx == 0 and dz == 0 then
		-- inside: negative depth
		return -math.min(px - r.x0, r.x1 - px, pz - r.z0, r.z1 - pz)
	end
	return sqrt(dx * dx + dz * dz)
end

local function inside(px: number, pz: number, r: Rect): boolean
	return px >= r.x0 and px <= r.x1 and pz >= r.z0 and pz <= r.z1
end

-- Checks every pose. `obstacles` must not be touched; when `allowed` is given, every body point
-- must lie inside one of its rectangles (the paving). Returns the smallest clearance to an
-- obstacle (negative = a hit), what it was, and the number of points that left the paving.
function M.check(v: Vehicle, poses: { State }, obstacles: { Rect }, allowed: { Rect }?, gap: number?)
	local minClear, minWhat = math.huge, ""
	local outside, worstOut = 0, ""
	for i = 1, #poses, 1 do
		for _, poly in M.bodies(v, poses[i]) do
			for _, p in perimeter(poly, gap or 1) do
				for _, r in obstacles do
					local d = distToRect(p[1], p[2], r)
					if d < minClear then
						minClear, minWhat = d, r.name or "?"
					end
				end
				if allowed then
					local ok = false
					for _, r in allowed do
						if inside(p[1], p[2], r) then ok = true break end
					end
					if not ok then
						outside += 1
						if worstOut == "" then worstOut = string.format("(%.1f, %.1f)", p[1], p[2]) end
					end
				end
			end
		end
	end
	return minClear, minWhat, outside, worstOut
end

-- The extent of everything the vehicle covers: x0, x1, z0, z1.
function M.extent(v: Vehicle, poses: { State })
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, s in poses do
		for _, poly in M.bodies(v, s) do
			for _, p in poly do
				x0, x1 = math.min(x0, p[1]), math.max(x1, p[1])
				z0, z1 = math.min(z0, p[2]), math.max(z1, p[2])
			end
		end
	end
	return x0, x1, z0, z1
end

-- Radii about a centre: the farthest body point (outer) and the nearest point on the trailer's
-- inner wheel track (or the unit's rear inner wheel) - the AASHTO "minimum inside radius".
function M.radii(v: Vehicle, poses: { State }, cx: number, cz: number, track: number?)
	local outer, inner = 0, math.huge
	local tr = (track or v.w) / 2
	for _, s in poses do
		for _, poly in M.bodies(v, s) do
			for _, p in poly do
				outer = math.max(outer, sqrt((p[1] - cx) ^ 2 + (p[2] - cz) ^ 2))
			end
		end
		-- inner rear wheel: trailer axle (or unit rear axle), offset to both sides
		local ax, az, h
		if v.wb2 then
			h = s.ph
			ax, az = s.x - cos(h) * (v.wb2 :: number), s.z - sin(h) * (v.wb2 :: number)
		else
			h = s.th
			ax, az = s.x, s.z
		end
		for _, side in { -1, 1 } do
			local wx, wz = ax - sin(h) * tr * side, az + cos(h) * tr * side
			inner = math.min(inner, sqrt((wx - cx) ^ 2 + (wz - cz) ^ 2))
		end
	end
	return outer, inner
end

-- The swept outline of a run as a list of body polygons every `stride` poses (for drawing).
function M.footprints(v: Vehicle, poses: { State }, stride: number): { { { number } } }
	local out = {}
	for i = 1, #poses, stride do
		for _, poly in M.bodies(v, poses[i]) do
			table.insert(out, poly)
		end
	end
	local last = poses[#poses]
	for _, poly in M.bodies(v, last) do
		table.insert(out, poly)
	end
	return out
end

M.deg = deg
M.rad = rad

return M
