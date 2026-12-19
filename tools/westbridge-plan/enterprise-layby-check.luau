--!strict
-- (The Enterprise Center: ENTERPRISE_CENTER_PLAN.md section 8, "before building") Can the game's van
-- pull into the North Avenue lay-by and out again? The bay is 40 x 10 (x 9 to 49, z -1319 to -1309).
-- North Avenue: asphalt z -1341 to -1319, centre line -1330; the eastbound lane is the south half
-- (driving on the right, heading +x), its bike lane z -1323 to -1319 (the van crosses it).
--
-- In: forward from the eastbound lane with an S (right, then left), stopping straight in the middle
-- of the bay with its front 0.5 short of the east end. Out: it backs straight to 1 inside the west
-- end, then drives out with the mirror S. Every lock from 8% to full is tried, the roomiest kept.
--
-- What has to clear (2026-12-19):
--   * the tyres stay on the asphalt, at least 0.5 from the kerb: North Avenue's edge (z -1319) up to
--     the west taper, the taper to the bay's back (z -1309), the back, the east taper down to the
--     road's edge again (the kerb is 0.6 high, so it is the tyres that would touch it);
--   * the body stays at least 0.5 from the building's back wall (its base course at z -1305.7). It
--     may pass over the walk behind the bay, as a van's front does over a low kerb; how far is
--     reported.
-- The tyres' outer corners are taken 0.4 in from the body's side, 1.2 either side of each axle.
-- (The first version kept the whole body behind the kerb: no tapers up to 80 studs let a van 8.7
-- wide into a bay 10 deep that way, because its front swings 1 to 2 studs toward the walk as it
-- straightens. It also drew the kerbs as 0.5-stud slices, and the search took hours.)
--
-- The square-ended 40 x 10 drawn in picture 29 does not let the van in (its rear tyres cut the west
-- end), so the script finds the shortest tapers that do. Planning only.
--   lune run tools/westbridge-plan/enterprise-layby-check
local sim = require("./truck-sim")

local BAY = { x0 = 9, x1 = 49, z0 = -1319, z1 = -1309 }
local LANE_Z = -1326.5 -- the eastbound lane's centre (between the centre line and the bike lane)
local STOP_Z = (BAY.z0 + BAY.z1) / 2
local WALL_Z, WALL_X = -1305.7, 56 -- the building's back face, x -56 to 56
local NEED = 0.5 -- the clearance asked for, tyres to kerb and body to wall
local CHOSEN = { 44, 6 } -- the tapers built (EnterpriseCenter.luau, LAYBY)

-- The kerb line for tapers of west length lw and east length le, as segments, and the kerb's z at x.
local function layout(lw: number, le: number)
	local w0, e1 = BAY.x0 - lw, BAY.x1 + le
	local segs = {
		{ -600, BAY.z0, w0, BAY.z0, "North Avenue's kerb" },
		{ w0, BAY.z0, BAY.x0, BAY.z1, "the west taper" },
		{ BAY.x0, BAY.z1, BAY.x1, BAY.z1, "the walk behind the bay" },
		{ BAY.x1, BAY.z1, e1, BAY.z0, "the east taper" },
		{ e1, BAY.z0, 600, BAY.z0, "North Avenue's kerb" },
	}
	local depth = BAY.z1 - BAY.z0
	local function edge(x: number): number
		if x >= BAY.x0 and x <= BAY.x1 then return BAY.z1 end
		if x < BAY.x0 then return BAY.z0 + (if lw > 0 then math.max(0, depth * (x - w0) / lw) else 0) end
		return BAY.z0 + (if le > 0 then math.max(0, depth * (e1 - x) / le) else 0)
	end
	return segs, edge
end

local function segDist(px: number, pz: number, s: any): number
	local ax, az, bx, bz = s[1], s[2], s[3], s[4]
	local dx, dz = bx - ax, bz - az
	local l2 = dx * dx + dz * dz
	local t = if l2 > 0 then math.clamp(((px - ax) * dx + (pz - az) * dz) / l2, 0, 1) else 0
	local qx, qz = ax + dx * t - px, az + dz * t - pz
	return math.sqrt(qx * qx + qz * qz)
end

local function tyres(v: any, s: any): { { number } }
	local c, sn = math.cos(s.th), math.sin(s.th)
	local half = v.w / 2 - 0.4
	local pts = {}
	for _, ax in { 0, v.wb } do
		for _, along in { ax - 1.2, ax + 1.2 } do
			for _, side in { -half, half } do
				table.insert(pts, { s.x + c * along - sn * side, s.z + sn * along + c * side })
			end
		end
	end
	return pts
end

-- Along the poses: the tyres' nearest approach to the kerb (negative past it) and which kerb, the
-- body's to the wall, and how far the body passes over the kerb.
local function check(v: any, poses: { any }, segs: { any }, edge: (number) -> number)
	local tyre, what, body, over = math.huge, "", math.huge, 0
	for _, pose in poses do
		for _, p in tyres(v, pose) do
			local d, w = math.huge, ""
			for _, s in segs do
				local sd = segDist(p[1], p[2], s)
				if sd < d then d, w = sd, s[5] end
			end
			if p[2] > edge(p[1]) then d = -d end
			if d < tyre then tyre, what = d, w end
		end
		for _, poly in sim.bodies(v, pose) do
			for _, p in poly do
				if p[1] > -WALL_X and p[1] < WALL_X then body = math.min(body, WALL_Z - p[2]) end
				over = math.max(over, p[2] - edge(p[1]))
			end
		end
	end
	return tyre, what, body, over
end

-- An S of lateral shift `shift` (+ = toward +z) at steering angle delta (radians): two equal arcs.
local function sCurve(v: any, start: any, shift: number, delta: number)
	local r = v.wb / math.tan(delta)
	local c = 1 - math.abs(shift) / (2 * r)
	if c < -1 then return nil, nil end
	local a = math.acos(math.clamp(c, -1, 1))
	local d = r * a
	local s = if shift > 0 then 1 else -1
	return sim.run(v, start, { { d = d, steer = s * math.deg(delta) }, { d = d, steer = -s * math.deg(delta) } }, 0.25), 2 * r * math.sin(a)
end

-- The lock that keeps the tyres furthest from the kerb (with the body clear of the wall) going in
-- or out with these tapers; nil if none clears.
local function try(v: any, dir: string, segs: any, edge: any)
	local best
	for k = 8, 100, 2 do
		local delta = v.steer * k / 100
		local poses
		if dir == "in" then
			local _, run = sCurve(v, sim.pose(0, LANE_Z, 0), STOP_Z - LANE_Z, delta)
			if run then poses = sCurve(v, sim.pose(BAY.x1 - 0.5 - v.wb - v.fo - run, LANE_Z, 0), STOP_Z - LANE_Z, delta) end
		else
			poses = sCurve(v, sim.pose(BAY.x0 + 1 + v.ro, STOP_Z, 0), LANE_Z - STOP_Z, delta)
		end
		if poses then
			local t, w, b, o = check(v, poses, segs, edge)
			if t > 0 and b > 0 and (not best or t > best.t) then best = { k = k, t = t, what = w, b = b, o = o } end
		end
	end
	return best
end

local vans = { sim.vehicles.van, sim.models.van }
local function fits(lw: number, le: number): boolean
	local segs, edge = layout(lw, le)
	for _, v in vans do
		for _, dir in { "in", "out" } do
			local r = try(v, dir, segs, edge)
			if not (r and r.t >= NEED and r.b >= NEED) then return false end
		end
	end
	return true
end
local function report(lw: number, le: number): string
	local segs, edge = layout(lw, le)
	local lines = {}
	for _, v in vans do
		table.insert(lines, string.format("  %s, %.1f x %.1f:", v.name, v.length, v.w))
		for _, dir in { "in", "out" } do
			local r = try(v, dir, segs, edge)
			table.insert(lines, if r
				then string.format("    %-4s best at %d%% lock: tyres %.2f from the kerb (%s), body %.2f from the wall, %.2f over the walk", dir .. ":", r.k, r.t, r.what, r.b, r.o)
				else string.format("    %-4s NO FIT", dir .. ":"))
		end
	end
	return table.concat(lines, "\n")
end

print("As drawn (square ends):")
print(report(0, 0))
-- The shortest tapers that let both vans in and out with the clearances above: the total length in
-- steps of 2, the west end first (the end the van's rear tyres cut).
local found = false
for total = 2, 80, 2 do
	for lw = total, 0, -2 do
		local le = total - lw
		if fits(lw, le) then
			print(string.format("\nThe shortest that fits both vans: a %d-stud taper at the west end, %d at the east", lw, le))
			print(report(lw, le))
			found = true
			break
		end
	end
	if found then break end
end
if not found then print("\nNo tapers up to 80 in all fit both vans") end
print(string.format("\nAs built (%d at the west end, %d at the east, so the east taper ends at the building's corner):", CHOSEN[1], CHOSEN[2]))
print(report(CHOSEN[1], CHOSEN[2]))
