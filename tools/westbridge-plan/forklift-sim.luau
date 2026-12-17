--!strict
-- (FOR PLANNING, Milestone 12.3f, 2026-12-17) A forklift movement simulator for warehouse layouts
-- (Junction Freight & Parcel first; reusable for any warehouse). Planning only: nothing in the game
-- reads this. The as-built check in Studio (logistics-checks-studio.luau) uses the same forklift.
--
-- The forklift is Commerce Park's shared one (CPKit, the academy's AcademyForklift): 3.9 wide, its
-- body 7.3 long (6.3 behind the drive axle, 1.0 from the axle to the fork face), forks 3.6 long and
-- 3.0 across; its mast 7.9 high lowered. It turns about a point on its drive axle 0.9 out from the
-- centre on the inner side (rear-wheel steering at full lock), so the counterweight's outer corner
-- swings round on a radius of 6.9 (the academy's measured 5.6-6.0 from the turning point plus the
-- body's half width; the outside turning radius Sawyer's checks use).
-- Pallets are carried the usual way (the academy's approved proposal): the forks along the pallet's
-- 4.0 side, its 3.4 side in front, so a load is 3.4 across and 4.0 along the forks.
--
-- Coordinates: world studs, x east, z south (north is -z). A heading of 0 points east, +90 south.
-- A pose is the drive axle's centre and the heading the forks point.

local M = {}
local sin, cos, rad, sqrt, abs = math.sin, math.cos, math.rad, math.sqrt, math.abs

M.FL = { w = 3.9, rear = 6.3, mast = 1.0, forks = 3.6, forkW = 3.0, pivot = 0.9, mastH = 7.9 }
M.LOAD = { across = 3.4, along = 4.0 } -- a pallet with its load, carried the usual way

export type Pose = { x: number, z: number, th: number }
export type Rect = { x0: number, x1: number, z0: number, z1: number, name: string? }

function M.pose(x: number, z: number, headingDeg: number): Pose
	return { x = x, z = z, th = rad(headingDeg) }
end

-- Moves: { d = studs } straight (negative reverses), { turn = degrees } a turn about the pivot
-- (+ right, the pivot on the right; - left); { turn = degrees, back = true } the same change of heading
-- while reversing (the pivot on the other side). Returns every pose about 0.5 studs or 3 degrees apart.
function M.run(start: Pose, moves: { any }): { Pose }
	local s = { x = start.x, z = start.z, th = start.th }
	local poses = { { x = s.x, z = s.z, th = s.th } }
	for _, mv in moves do
		if mv.d then
			local n = math.max(1, math.ceil(abs(mv.d) / 0.5))
			for _ = 1, n do
				s.x += cos(s.th) * mv.d / n
				s.z += sin(s.th) * mv.d / n
				table.insert(poses, { x = s.x, z = s.z, th = s.th })
			end
		elseif mv.turn then
			local sg = (if mv.turn > 0 then 1 else -1) * (if mv.back then -1 else 1)
			-- the pivot: on the drive axle, `pivot` out on the inner side (right of heading = +90)
			local cx = s.x + cos(s.th + sg * math.pi / 2) * M.FL.pivot
			local cz = s.z + sin(s.th + sg * math.pi / 2) * M.FL.pivot
			local n = math.max(1, math.ceil(abs(mv.turn) / 3))
			for _ = 1, n do
				local a = rad(mv.turn / n)
				local dx, dz = s.x - cx, s.z - cz
				s.x, s.z = cx + dx * cos(a) - dz * sin(a), cz + dx * sin(a) + dz * cos(a)
				s.th += a
				table.insert(poses, { x = s.x, z = s.z, th = s.th })
			end
		end
	end
	return poses
end

-- The outlines at a pose: the body (with its counterweight), the forks, and the load if carried.
local function box(s: Pose, back: number, front: number, w: number): { { number } }
	local ux, uz = cos(s.th), sin(s.th)
	local nx, nz = -uz, ux
	local hw = w / 2
	return {
		{ s.x + ux * front + nx * hw, s.z + uz * front + nz * hw },
		{ s.x + ux * front - nx * hw, s.z + uz * front - nz * hw },
		{ s.x - ux * back - nx * hw, s.z - uz * back - nz * hw },
		{ s.x - ux * back + nx * hw, s.z - uz * back + nz * hw },
	}
end
function M.bodies(s: Pose, loaded: boolean?): { [string]: { { number } } }
	local F = M.FL
	local out = {
		body = box(s, F.rear, F.mast, F.w),
		forks = box(s, -F.mast, F.mast + F.forks, F.forkW),
	}
	if loaded then
		out.load = box(s, -F.mast, F.mast + M.LOAD.along, M.LOAD.across)
	end
	return out
end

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
local function distToRect(px: number, pz: number, r: Rect): number
	local dx = math.max(r.x0 - px, 0, px - r.x1)
	local dz = math.max(r.z0 - pz, 0, pz - r.z1)
	if dx == 0 and dz == 0 then
		return -math.min(px - r.x0, r.x1 - px, pz - r.z0, r.z1 - pz)
	end
	return sqrt(dx * dx + dz * dz)
end
local function inside(px: number, pz: number, r: Rect): boolean
	return px >= r.x0 - 1e-6 and px <= r.x1 + 1e-6 and pz >= r.z0 - 1e-6 and pz <= r.z1 + 1e-6
end

-- Checks every pose: the smallest clearance from any outline to the obstacles (negative = a hit) and
-- what it was; and, when `zone` is given, how far any point strays outside the operating zone (the
-- union of its rectangles). `reach` lists rectangles the forks and load may enter but the body may
-- not (a rack slot, a trailer); obstacles named in `ignoreFor[part]` don't count for that part.
function M.check(poses: { Pose }, loaded: boolean, obstacles: { Rect }, zone: { Rect }?, reach: { Rect }?, gap: number?)
	local minClear, minWhat, at = math.huge, "", nil :: Pose?
	local stray, strayAt = 0, ""
	for _, s in poses do
		for part, poly in M.bodies(s, loaded) do
			for _, p in perimeter(poly, gap or 0.5) do
				for _, r in obstacles do
					if r.parts and not r.parts[part] then continue end
					local d = distToRect(p[1], p[2], r)
					if d < minClear then minClear, minWhat, at = d, part .. " to " .. (r.name or "?"), s end
				end
				if zone then
					local ok = false
					for _, r in zone do
						if inside(p[1], p[2], r) then ok = true break end
					end
					if not ok and part ~= "body" and reach then
						for _, r in reach do
							if inside(p[1], p[2], r) then ok = true break end
						end
					end
					if not ok then
						-- how far out of the zone
						local best = math.huge
						for _, r in zone do best = math.min(best, distToRect(p[1], p[2], r)) end
						if best > stray then stray, strayAt = best, string.format("%s at (%.1f, %.1f)", part, p[1], p[2]) end
					end
				end
			end
		end
	end
	return minClear, minWhat, stray, strayAt, at
end

-- Everything a run covers, as rectangles' bounds: x0, x1, z0, z1 (for drawing and for checking that
-- the walkways stay clear).
function M.extent(poses: { Pose }, loaded: boolean)
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, s in poses do
		for _, poly in M.bodies(s, loaded) do
			for _, p in poly do
				x0, x1, z0, z1 = math.min(x0, p[1]), math.max(x1, p[1]), math.min(z0, p[2]), math.max(z1, p[2])
			end
		end
	end
	return x0, x1, z0, z1
end

-- Does any pose's outline cross the rectangle r (a walkway)? Returns the deepest overlap.
function M.crosses(poses: { Pose }, loaded: boolean, r: Rect): number
	local deepest = 0
	for _, s in poses do
		for _, poly in M.bodies(s, loaded) do
			for _, p in perimeter(poly, 0.5) do
				local d = distToRect(p[1], p[2], r)
				if d < 0 and -d > deepest then deepest = -d end
			end
		end
	end
	return deepest
end

return M
