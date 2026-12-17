--!nocheck
-- (Milestone 12.3f) Sawyer Lumber & Building Supply: vehicle and forklift clearance checks.
-- Run in Grind Line Test's Studio (execute_luau or the command bar). It only reads the scene (a dock
-- check moves the parked truck to the other dock and back) and returns a plain-text report. Set RUN
-- to run some sections only.
--
-- How: vehicles move by a kinematic model (rear-axle steering; the trailer towed from a hitch behind
-- the pickup's rear axle). The model is exact for slow driving and reversible, so backing onto a
-- dock passes through the same poses as pulling off it, and a dock is checked by driving off it.
-- At every stud of travel each body (pitched to the ground under its axles, its underside 1.0 up)
-- is tested against the built scene with GetPartsInPart, so posts, rails, walls, signs, roofs and
-- leaves all count; under each tyre the ground is read across 1.2 studs, so a step of 0.3 or more
-- (a curb, a wall, a well's edge) counts, and so does lawn.
-- Leaves only brush (reported, never a failure); the dock shelters and bumpers are what a truck
-- backs onto. A box truck's underside is 1.0 up from its rear axle forward and 3.0 up behind it (the
-- bed, 3.8 at the dock), so a long truck pitched nose-up on the ramp doesn't scrape its tail.
--   the design rig: a 21-long pickup (7 wide, steering 30 degrees) towing a 7.4-wide trailer 13 from
--   hitch to axle, the hitch 4.5 behind the pickup's axle: 39.5 long, the concept's "40-long rig";
--   box trucks 24 and 30 long (the truck well's design trucks) and 35 long (the game's largest),
--   9.5 wide, 11.5 high, steering 31-33 degrees (36 and 40 tried too), and Sawyer's 18.5-long truck;
--   the forklift: 3.9 wide, 7.3 long plus 3.6 forks, mast 7.9 high; it turns about a point 0.9 out
--   from its centre on the drive axle (outside turning radius 6.9).

assert(game.PlaceId == 120349618372230, "Grind Line Test only")
local RUN = { overhead = true, rig = true, docks = true, forklift = true, loading = true }
local SL = workspace.Westbridge.CommercePark.SawyerLumber
local V = Vector3.new
local sin, cos, tan, abs, rad, deg = math.sin, math.cos, math.tan, math.abs, math.rad, math.deg
local PI = math.pi
local out = {}
local function say(f, ...) table.insert(out, string.format(f, ...)) end

local VEH = {
	rig = { name = "40-long pickup and trailer", w = 7.0, h = 6.6, fo = 3.5, wb = 13.5, ro = 4, steer = 30, hitch = 4.5,
		t = { w = 7.4, h = 6.0, wb2 = 13, back = 5, front = 2.5 } },
	-- the rig parked in the yard: the PickupTruck prop (12 long) and the UtilityTrailer (15.7)
	prop = { name = "28-long pickup and trailer (the yard's own)", w = 7.0, h = 6.6, fo = 2.2, wb = 7.5, ro = 2.3, steer = 36, hitch = 2.5,
		t = { w = 7.4, h = 6.0, wb2 = 10.3, back = 5.6, front = 0 } },
	van = { name = "Sawyer's 18.5-long truck", w = 8.9, h = 11.5, fo = 3, wb = 11.5, ro = 4, steer = 36, rclr = 3.0 },
	box24 = { name = "24-long box truck", w = 9.5, h = 11.5, fo = 3.5, wb = 14, ro = 6.5, steer = 33, rclr = 3.0 },
	box30 = { name = "30-long box truck", w = 9.5, h = 11.5, fo = 3.5, wb = 18, ro = 8.5, steer = 31, rclr = 3.0 },
	box35 = { name = "35-long box truck", w = 9.5, h = 11.5, fo = 4, wb = 21, ro = 10, steer = 31, rclr = 3.0 },
}
local ROAD_FAR = -388 -- the Service Road's far (east) edge; beyond it is the logistics site's slab
local ROAD_NEAR = -412 -- its near (west) edge, the top of the truck well's ramp

----------------------------------------------------------------------------------------------------
-- the scene probes
----------------------------------------------------------------------------------------------------
local folder = Instance.new("Folder")
folder.Name = "_SawyerChecks"
folder.Parent = workspace
local probe = Instance.new("Part")
probe.Anchored, probe.CanCollide, probe.CanQuery, probe.CanTouch, probe.Transparency = true, false, false, false, 1
probe.Parent = folder
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.RespectCanCollide = false
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local function exclude(list)
	local t = { folder }
	for _, x in list do if x then table.insert(t, x) end end
	op.FilterDescendantsInstances = t
	rp.FilterDescendantsInstances = t
end

local function foliage(p)
	local n = p.Name
	if n:find("Lea[fv]") or n:find("Canopy") or n:find("Crown") or n:find("Hedge") or n:find("Foliage") then return true end
	-- a tree's non-colliding meshes (its leaves, and the branches in its trunk mesh) brush; its
	-- invisible TrunkCollider is the trunk itself and counts
	local m = p.Parent
	return m ~= nil and (m.Name:find("Maple") ~= nil or m.Name:find("Tree") ~= nil) and not p.CanCollide
end
local SEAL = { ShelterSide = true, ShelterHead = true, Bumper = true }
local function ignorable(p) return (p.Transparency >= 0.95 and not p.CanCollide) or p.Name == "NoGrass" end
local LAWN = { [Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true, [Enum.Material.Ground] = true, [Enum.Material.Mud] = true }

-- The ground under (x, z): the first solid, visible, non-leaf surface below y 9.
local function ground(x, z)
	for _ = 1, 4 do
		local r = workspace:Raycast(V(x, 9, z), V(0, -20, 0), rp)
		if not r then return 0, nil end
		local p = r.Instance
		if ignorable(p) or foliage(p) or (not p.CanCollide and p.Size.Y > 0.3) then
			rp:AddToFilter(p)
		else
			return r.Position.Y, p
		end
	end
	return 0, nil
end

local function where(p)
	return (p:GetFullName():gsub("^Workspace%.Westbridge%.CommercePark%.SawyerLumber%.", "Sawyer."):gsub("^Workspace%.", ""))
end

local function touches(cf, size, hits, what)
	probe.Size = size
	probe.CFrame = cf
	for _, p in workspace:GetPartsInPart(probe, op) do
		if not ignorable(p) then
			table.insert(hits, { p = p, what = what, soft = foliage(p) or SEAL[p.Name] })
		end
	end
end

----------------------------------------------------------------------------------------------------
-- vehicles
----------------------------------------------------------------------------------------------------
local function copy(s) return { x = s.x, z = s.z, th = s.th, ph = s.ph } end
local function pose(x, z, hdg) return { x = x, z = z, th = rad(hdg), ph = rad(hdg) } end

local function step(v, s, ds, d)
	local k = tan(d) / v.wb
	local thm = s.th + 0.5 * ds * k
	s.x += cos(thm) * ds
	s.z += sin(thm) * ds
	if v.t then
		local e = thm - s.ph
		s.ph += ds / v.t.wb2 * (sin(e) - v.hitch * k * cos(e))
	end
	s.th += ds * k
end

-- moves: { d = studs (negative: reverse), steer = degrees (+ right) }, or { to = heading, steer = degrees }
local function run(v, s0, prog)
	local s = copy(s0)
	local poses = { copy(s) }
	for _, mv in prog do
		local d, dist = rad(mv.steer or 0), mv.d
		if mv.to then
			local dth = (rad(mv.to) - s.th + PI) % (2 * PI) - PI
			d = rad(abs(mv.steer)) * (dth >= 0 and 1 or -1)
			dist = abs(dth) / (tan(abs(d)) / v.wb)
		end
		local n = math.max(1, math.ceil(abs(dist)))
		for _ = 1, n do
			step(v, s, dist / n, d)
			table.insert(poses, copy(s))
		end
	end
	return poses
end

-- One body between its rear axle (ax, az) and a point `axles` ahead (the front axle, or a trailer's
-- hitch at hitchY), `back` behind and `front` beyond; pitched to the ground; its wheels tested too.
local CLR = 1.0
local function body(ax, az, hdg, back, axles, front, w, h, hits, what, inflate, hitchY, rclr)
	local ux, uz = cos(hdg), sin(hdg)
	local gr = ground(ax, az)
	local bx, bz = ax + ux * axles, az + uz * axles
	local gf = hitchY or ground(bx, bz)
	local axis = CFrame.lookAt(V(ax, gr + CLR, az), V(bx, gf + CLR, bz))
	if rclr then -- a box truck: low from the rear axle forward, the bed's underside behind it
		local len = axles + front
		touches(axis * CFrame.new(0, (h - CLR) / 2, -len / 2), V(w + 2 * inflate, h - CLR, len + inflate), hits, what)
		touches(axis * CFrame.new(0, rclr - CLR + (h - rclr) / 2, (back + inflate) / 2), V(w + 2 * inflate, h - rclr, back + inflate), hits, what)
	else
		touches(axis * CFrame.new(0, (h - CLR) / 2, (back - axles - front) / 2), V(w + 2 * inflate, h - CLR, back + axles + front + 2 * inflate), hits, what)
	end
	local lawn
	local wheels = hitchY and { { ax, az } } or { { ax, az }, { bx, bz } }
	for _, a in wheels do
		for _, side in { -1, 1 } do
			local wx, wz = a[1] - uz * side * (w / 2 - 0.6), a[2] + ux * side * (w / 2 - 0.6)
			local g0, gp = ground(wx, wz)
			if gp and LAWN[gp.Material] and not lawn then lawn = where(gp) end
			local lo, hi, top = g0, g0, gp
			for _, o in { { 0.6, 0 }, { -0.6, 0 }, { 0, 0.6 }, { 0, -0.6 } } do
				local g, p = ground(wx + o[1], wz + o[2])
				if g > hi then hi, top = g, p end
				lo = math.min(lo, g)
			end
			if hi - lo >= 0.3 + inflate and top then table.insert(hits, { p = top, what = what .. " tyre (a " .. string.format("%.1f", hi - lo) .. " step)" }) end
		end
	end
	-- the most easterly corner (the Service Road's far edge)
	local far = -math.huge
	for _, c in { { -back, -1 }, { -back, 1 }, { axles + front, -1 }, { axles + front, 1 } } do
		far = math.max(far, ax + ux * c[1] - uz * c[2] * w / 2)
	end
	return gr, lawn, far
end

local function testPose(v, s, inflate)
	local hits = {}
	local gr, lawn, far = body(s.x, s.z, s.th, v.ro, v.wb, v.fo, v.w, v.h, hits, "body", inflate, nil, v.rclr)
	if v.t then
		local hx, hz = s.x - cos(s.th) * v.hitch, s.z - sin(s.th) * v.hitch
		local tx, tz = hx - cos(s.ph) * v.t.wb2, hz - sin(s.ph) * v.t.wb2
		local _, l2, f2 = body(tx, tz, s.ph, v.t.back, v.t.wb2, -v.t.front, v.t.w, v.t.h, hits, "trailer", inflate, gr + 0.6)
		lawn = lawn or l2
		far = math.max(far, f2)
		if abs((s.th - s.ph + PI) % (2 * PI) - PI) > rad(75) then table.insert(hits, { what = "trailer", jack = true }) end
	end
	return hits, lawn, far
end

-- Drive a program; stop at the first hard hit. res.hard / res.lawn / res.over say why it failed.
local function drive(v, s0, prog, inflate, farLimit)
	local poses = run(v, s0, prog)
	local res = { soft = {}, n = #poses, far = -math.huge }
	for i, s in poses do
		local hits, lawn, far = testPose(v, s, inflate or 0)
		res.far = math.max(res.far, far)
		for _, h in hits do
			if h.jack then
				res.hard = res.hard or "the trailer jackknifes"
			elseif h.soft then
				res.soft[where(h.p)] = true
			elseif not res.hard then
				res.hard = string.format("%s touches %s at (%.1f, %.1f)", h.what, where(h.p), s.x, s.z)
			end
		end
		if lawn and not res.lawn then res.lawn = string.format("a wheel on %s at (%.1f, %.1f)", lawn, s.x, s.z) end
		if farLimit and far > farLimit and not res.over then res.over = string.format("crosses the road's far edge (x %.1f)", far) end
		if res.hard or res.over then break end
		res.got = i / #poses
		if i % 40 == 0 then task.wait() end
	end
	local e = poses[#poses]
	res.last = e
	if not res.hard and not v.t and abs(cos(e.th)) < 0.05 and e.x - v.w / 2 < ROAD_NEAR then
		res.over = res.over or string.format("ends over the well's edge (x %.1f)", e.x - v.w / 2)
	end
	res.fail = res.hard or res.lawn or res.over
	return res
end

-- The margin of a clear drive: the widest of 0.25 .. 2 that still touches nothing hard.
local function margin(v, s0, prog, farLimit)
	local m, why = 0, nil
	for _, try in { 0.25, 0.5, 1.0, 1.5, 2.0 } do
		local r = drive(v, s0, prog, try, farLimit)
		if r.hard then why = r.hard break end
		m = try
	end
	return m, why
end

local function softList(r)
	local t = {}
	for k in r.soft do table.insert(t, k) end
	table.sort(t)
	return #t > 0 and ("; brushes " .. table.concat(t, ", ")) or ""
end

local function best(name, v, tries, farLimit)
	local first, got = nil, -1
	for _, t in tries do
		local r = drive(v, t.s, t.prog, 0, farLimit)
		if not r.fail then
			local m, why = margin(v, t.s, t.prog, farLimit)
			say("  %s: CLEAR, %.2f to spare%s; %s; ends at x %.1f, z %.1f, its far side at x %.1f%s", name, m,
				why and (" (" .. why .. " at " .. (m + 0.25) .. ")") or "", t.desc, r.last.x, r.last.z, r.far, softList(r))
			return true
		end
		if (r.got or 0) > got then got, first = r.got or 0, t.desc .. ": " .. r.fail end
		task.wait()
	end
	say("  %s: NO CLEAR PATH among %d tried (the furthest, %.0f%% of the way: %s)", name, #tries, got * 100, first)
	return false
end

----------------------------------------------------------------------------------------------------
-- 1. overhead clearance
----------------------------------------------------------------------------------------------------
if RUN.overhead then
	exclude({ SL.Yard:FindFirstChild("Vehicles"), SL.Docks:FindFirstChild("BoxTruck") })
	local function headroom(x0, x1, z0, z1, st)
		local low, at = math.huge, nil
		for i = 0, math.floor((x1 - x0) / st) do
			for j = 0, math.floor((z1 - z0) / st) do
				local x, z = x0 + i * st, z0 + j * st
				local g = ground(x, z)
				local r = workspace:Raycast(V(x, g + 0.5, z), V(0, 40, 0), rp)
				for _ = 1, 3 do
					if r and (ignorable(r.Instance) or foliage(r.Instance) or SEAL[r.Instance.Name]) then
						r = workspace:Raycast(r.Position + V(0, 0.05, 0), V(0, 40, 0), rp)
					end
				end
				if r and r.Position.Y - g < low then low, at = r.Position.Y - g, { x, z, where(r.Instance) } end
			end
		end
		return low, at
	end
	say("OVERHEAD CLEARANCE (the lowest thing above the paving)")
	for _, a in {
		{ "vehicle lane under the timber shed", -563, -521, -863.5, -854.5 },
		{ "forklift lane under the timber shed", -563, -521, -869.5, -864.5 },
		{ "lane from the shed to the exit gantry", -519, -426, -869.5, -854.5 },
		{ "dock 1, pad and ramp", -451, -413, -827.5, -818.5 },
		{ "dock 2, pad and ramp", -451, -413, -841.5, -832.5 },
		{ "the yard door (forklifts)", -471.5, -463.5, -856, -849 },
	} do
		local low, at = headroom(a[2], a[3], a[4], a[5], 1.5)
		say("  %s: %s", a[1], low == math.huge and "open sky" or string.format("%.1f (%s at x %.0f, z %.0f)", low, at[3], at[1], at[2]))
		task.wait()
	end
end

----------------------------------------------------------------------------------------------------
-- 2. the rig: in from Westbridge Loop, through the lane, out to the Service Road (the parked rig set aside)
----------------------------------------------------------------------------------------------------
local LANE_Z = -859
if RUN.rig then
	say("")
	say("PICKUP AND TRAILER (the lane runs one way, east; vehicle lane z -864..-854)")
	exclude({ SL.Yard:FindFirstChild("Vehicles"), SL.Docks:FindFirstChild("BoxTruck") })
	for _, key in { "rig", "prop" } do
		local v = VEH[key]
		say(" %s:", v.name)
		local triesN, triesS, triesOut = {}, {}, {}
		-- steering 30-36 degrees (a pickup's lock is about 38), finishing the turn anywhere across
		-- the vehicle lane
		for _, st in { 30, 33, 36 } do
			local R = v.wb / tan(rad(st))
			for _, ze in { -859, -860, -861, -862, -858, -857 } do
				local zt = ze + R -- northbound (x -577.5): a right turn
				table.insert(triesN, { s = pose(-577.5, -795, -90), prog = { { d = -795 - zt }, { to = 0, steer = st }, { d = 60 } }, desc = string.format("right turn at %d degrees, into z %d", st, ze) })
				local zs = ze - R -- southbound (x -588.5): a left turn across the northbound half
				table.insert(triesS, { s = pose(-588.5, -940, 90), prog = { { d = zs + 940 }, { to = 0, steer = st }, { d = 60 } }, desc = string.format("left turn at %d degrees, into z %d", st, ze) })
			end
		end
		best("  in from Westbridge Loop, northbound", v, triesN)
		best("  in from Westbridge Loop, southbound", v, triesS)
		local r = drive(v, pose(-545, LANE_Z, 0), { { d = 105 } }, 0)
		if r.hard then say("   through the lane: %s", r.hard) else
			local m, why = margin(v, pose(-545, LANE_Z, 0), { { d = 105 } })
			say("   through the lane (z %.0f), gate to exit gantry: CLEAR, %.2f to spare%s%s", LANE_Z, m, why and (" (" .. why .. ")") or "", softList(r))
		end
		-- out onto the Service Road's southbound half (x -412 .. -400). The island (r 6 round
		-- (-400, -856)) stands in line with that half and the truck well's north-east corner is at
		-- (-412, -844), so the way out is diagonal: a right turn to 30-60 degrees, straight through
		-- the 11-wide gap between them, then a second right turn to head south.
		for _, st in { 36, 33, 30 } do
			for _, z0 in { -859, -857, -861 } do
				for _, xs in { -436, -433, -430, -427, -424, -421, -418 } do
					for _, ang in { 90, 45, 30, 60 } do
						for _, d2 in (ang == 90 and { 0 } or { 0, 4, 8 }) do
							local prog = { { d = xs + 470 }, { to = ang, steer = st } }
							if ang ~= 90 then
								table.insert(prog, { d = d2 })
								table.insert(prog, { to = 90, steer = st })
							end
							table.insert(prog, { d = 40 })
							table.insert(triesOut, { s = pose(-470, z0, 0), prog = prog, desc = string.format("from z %d, a right turn at x %d to %d degrees, %d straight, then south (%d-degree lock)", z0, xs, ang, d2, st) })
						end
					end
				end
			end
		end
		best("  out to the Service Road, southbound", v, triesOut, ROAD_FAR)
		task.wait()
	end
end

----------------------------------------------------------------------------------------------------
-- 3. trucks at the docks (dock 1 z -823, dock 2 z -837; bumper faces x -451)
----------------------------------------------------------------------------------------------------
if RUN.docks then
	say("")
	say("TRUCKS AT THE DOCKS (dock 1 z -823, dock 2 z -837; Sawyer's own truck stands at the other dock)")
	local parked = SL.Docks:FindFirstChild("BoxTruck")
	local home = parked and parked:GetPivot()
	local function other(di) if parked then parked:PivotTo(di == 1 and home or home + V(0, 0, 14)) end end
	if parked then
		local cf, sz = parked:GetBoundingBox()
		say("  the parked truck: x %.2f..%.2f, its wheels on the pad at y %.2f (the ramp's toe is at x -432)", cf.X - sz.X / 2, cf.X + sz.X / 2, cf.Y - sz.Y / 2)
	end
	exclude({ SL.Yard:FindFirstChild("Vehicles") })
	local KEYS = { "van", "box24", "box30", "box35" }
	-- a. parked on the bumpers (0.3 off them): touching nothing hard, and the room each side
	for _, key in KEYS do
		local v = VEH[key]
		local line = {}
		for di, dz in { -823, -837 } do
			other(di)
			local s = pose(-450.6 + v.ro, dz, 0)
			local hits = {}
			body(s.x, s.z, 0, v.ro, v.wb, v.fo, v.w, v.h, hits, "body", 0, nil, v.rclr)
			local hard
			for _, h in hits do if not h.soft then hard = hard or where(h.p) end end
			local side = 0
			for _, g in { 0.5, 1, 1.5, 2, 2.5, 3 } do
				local h2 = {}
				body(s.x, s.z, 0, v.ro, v.wb, v.fo, v.w + 2 * g, v.h, h2, "body", 0, nil, v.rclr)
				local bad = false
				for _, h in h2 do if not h.soft and not h.what:find("tyre") and h.p.Name ~= "DockFace" then bad = true end end
				if bad then break end
				side = g
			end
			local pitch = deg(math.atan2(ground(s.x + v.wb, dz) - ground(s.x, dz), v.wb))
			table.insert(line, string.format("dock %d %s, %.1f+ each side, pitched %.1f degrees", di, hard and ("TOUCHES " .. hard) or "clear", side, pitch))
		end
		say("  %s parked: %s", v.name, table.concat(line, "; "))
	end
	-- b. pulling off south (backing on is the same path reversed: from the southbound half, after
	-- turning round), at the truck's own lock and at 36 and 40 degrees
	for _, key in KEYS do
		local v = VEH[key]
		for di, dz in { -823, -837 } do
			other(di)
			local ok, err = pcall(function()
				local s0 = pose(-450.6 + v.ro, dz, 0)
				local tries = {}
				for _, lock in { v.steer, 36, 40 } do
					for k = 0, 20 do
						for _, f in { 1, 0.85, 0.7 } do
							table.insert(tries, { s = s0, prog = { { d = k * 2 }, { to = 90, steer = lock * f }, { d = 15 } }, desc = string.format("straight %d, then %.0f degrees", k * 2, lock * f) })
						end
					end
				end
				best(string.format("%s, dock %d, backs on from the southbound half and leaves south", v.name, di), v, tries, ROAD_FAR)
			end)
			if not ok then say("  error: %s", tostring(err)) end
			task.wait()
		end
	end
	-- c. backing on in one sweep from the northbound half (the truck stops in that lane, facing north)
	for _, key in { "van", "box24" } do
		local v = VEH[key]
		for di, dz in { -823, -837 } do
			other(di)
			local s0 = pose(-450.6 + v.ro, dz, 0)
			local tries = {}
			for k = 0, 20 do
				for _, f in { 1, 0.85, 0.7 } do
					table.insert(tries, { s = s0, prog = { { d = k * 2 }, { to = -90, steer = v.steer * f } }, desc = string.format("straight %d, then %.0f degrees", k * 2, v.steer * f) })
				end
			end
			best(string.format("%s, dock %d, backs on in one sweep from the northbound half", v.name, di), v, tries, ROAD_FAR)
			task.wait()
		end
	end
	if parked then parked:PivotTo(home) end
	-- d. turning round the island (keeping it on the left): north up the east half, a full-lock
	-- U-turn, south down the west half
	for _, key in KEYS do
		local v = VEH[key]
		local done
		for _, lock in { v.steer, 40 } do
			local R = v.wb / tan(rad(lock))
			for _, zt in { -826, -830, -834, -838, -842 } do
				local s0 = pose(-394, -800, -90)
				local prog = { { d = -800 - zt }, { d = PI * R, steer = -lock }, { d = 30 } }
				local r = drive(v, s0, prog, 0)
				if not r.fail then
					done = string.format("CLEAR at %d degrees (radius %.1f), turning at z %d", lock, R, zt)
					break
				end
				done = done or false
			end
			if done then break end
		end
		say("  %s, a U-turn round the island in one go: %s", v.name, done or string.format("NO (a %.1f-radius turn at 40 degrees; the circle is 22 in radius with a 6-radius island)", v.wb / tan(rad(40))))
		task.wait()
	end
end

----------------------------------------------------------------------------------------------------
-- 4. forklifts
----------------------------------------------------------------------------------------------------
local FL = { w = 3.9, rear = 6.3, mast = 1.0, forks = 3.6, mastH = 7.9, pivot = 0.9 }
local function forkPose(s, forkY, load, hits, inflate)
	local u = V(cos(s.th), 0, sin(s.th))
	local g = ground(s.x, s.z)
	local base = CFrame.lookAt(V(s.x, g, s.z), V(s.x, g, s.z) + u)
	touches(base * CFrame.new(0, 0.4 + (FL.mastH - 0.4) / 2, (FL.rear - FL.mast) / 2), V(FL.w + 2 * inflate, FL.mastH - 0.4, FL.rear + FL.mast + 2 * inflate), hits, "forklift")
	touches(base * CFrame.new(0, forkY + 0.15, -(FL.mast + FL.forks / 2)), V(3.0, 0.3, FL.forks), hits, "forks")
	if load then
		touches(base * CFrame.new(0, forkY + 0.3 + load.Y / 2, -(FL.mast + load.Z / 2)), load + V(2 * inflate, 0, 2 * inflate), hits, "load")
	end
end
local function forkRun(start, moves)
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
		else -- turn mv.turn degrees (+ right) about the point 0.9 out on the drive axle, inner side
			local sgn = mv.turn > 0 and 1 or -1
			local cx, cz = s.x - sin(s.th) * sgn * FL.pivot, s.z + cos(s.th) * sgn * FL.pivot
			local n = math.ceil(abs(mv.turn) / 5)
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
-- First hard hit along a forklift run at this margin (nil: clear) and the last clear pose.
local function forkFirstHit(poses, forkY, load, inflate)
	local last
	for i, s in poses do
		local hits = {}
		forkPose(s, forkY, load, hits, inflate)
		for _, h in hits do
			if not h.soft then return string.format("%s touches %s at (%.1f, %.1f)", h.what, where(h.p), s.x, s.z), last end
		end
		last = s
		if i % 60 == 0 then task.wait() end
	end
	return nil, last
end
local FACING = { [0] = "east", [90] = "south", [180] = "west", [270] = "north" }
local function forkCheck(name, start, moves, forkY, load)
	local poses = forkRun(start, moves)
	local hit = forkFirstHit(poses, forkY, load, 0)
	if hit then say("  %s: HIT: %s", name, hit) return false end
	local m, why = 0, nil
	for _, inflate in { 0.25, 0.5, 1.0, 1.5 } do
		why = forkFirstHit(poses, forkY, load, inflate)
		if why then break end
		m = inflate
	end
	local e = poses[#poses]
	say("  %s: CLEAR, %.2f to spare%s; ends at x %.1f, z %.1f facing %s", name, m, why and (" (next: " .. why .. ")") or "",
		e.x, e.z, FACING[math.floor(deg(e.th) % 360 + 0.5) % 360] or string.format("%.0f deg", deg(e.th) % 360))
	return true
end

local yv = SL.Yard:FindFirstChild("Vehicles")
local yardFork = yv and yv:FindFirstChild("Forklift")
local PALLET = V(4.0, 3.0, 4.0)
local BUNDLE = V(12.0, 2.0, 4.0) -- a lumber bundle, carried across the forks
local TRAVEL = 1.0 -- forks a little raised for travel (the yard door has a short ramp)
if RUN.forklift then
	say("")
	say("FORKLIFT CIRCULATION (with a pallet; the parked pickup and trailer stay in the lane)")
	exclude({ yardFork, SL.Docks:FindFirstChild("BoxTruck") })
	forkCheck("forklift lane, westbound past the rig to the gate", { x = -470, z = -867, th = rad(180) }, { { d = 96 } }, TRAVEL, PALLET)
	forkCheck("forklift lane, eastbound back to the yard door", { x = -566, z = -867, th = 0 }, { { d = 96 } }, TRAVEL, PALLET)
	-- swinging out over the vehicle lane's edge as a forklift does when it crosses
	forkCheck("crossing the vehicle lane into the yard door", { x = -460, z = -865, th = rad(180) }, { { d = 6.6 }, { turn = -90 }, { d = 18 } }, TRAVEL, PALLET)
	-- the warehouse's own forklift (out of its bay) from 4 inside the yard door, clear of the pallet
	-- rack beside it, to a staging lane (x -465.4 .. -453): an S-bend west to x -471.1, south, a
	-- quarter turn left, the empty forks at pallet height stopping 0.2 short of the lane's line, ready
	-- to pick its first pallet
	local function laneRoute(zl)
		local best
		for k = 0, 60 do
			local p = forkRun({ x = -467.5, z = -843, th = rad(90) }, { { turn = 45 }, { d = k * 0.1 }, { turn = -45 } })
			local e = p[#p]
			if not best or abs(e.x + 471.1) < abs(best.e.x + 471.1) then best = { d = k * 0.1, e = e } end
		end
		return { { turn = 45 }, { d = best.d }, { turn = -45 }, { d = (zl - 0.9) - best.e.z }, { turn = -90 } }
	end
	exclude({ yardFork, SL.Warehouse.ForkliftBay:FindFirstChild("Forklift"), SL.Docks:FindFirstChild("BoxTruck") })
	forkCheck("aisle from the door to dock 1's staging lane (to pick its first pallet)", { x = -467.5, z = -843, th = rad(90) }, laneRoute(-823), 0.3, nil)
	forkCheck("aisle from the door to dock 2's staging lane (to pick its first pallet)", { x = -467.5, z = -843, th = rad(90) }, laneRoute(-837), 0.3, nil)
	exclude({ yardFork, yv, SL.Docks:FindFirstChild("BoxTruck") })
	forkCheck("a 12-long bundle along the empty lane (no rig parked)", { x = -470, z = -862, th = rad(180) }, { { d = 92 } }, TRAVEL, BUNDLE)
	task.wait()
end

----------------------------------------------------------------------------------------------------
-- 5. loading the parked rig from the forklift lane (item 6 of the refinement pass)
----------------------------------------------------------------------------------------------------
-- The forklift comes west along the forklift lane from the shed's east end, its load carried over
-- the rig (a 12-long bundle across the forks overhangs both lanes, so it rides above the pickup's
-- cab), turns a quarter left at the rig with the load over the trailer's rails (top 3.95) or the
-- pickup's bed sides, then creeps forward. It's clear if the load reaches 2 over the trailer's deck
-- (or into the pickup's bed) with nothing touched. The north arms stop at z -871.9 for this.
if RUN.loading then
	say("")
	say("LOADING THE PARKED RIG FROM THE FORKLIFT LANE (north rack face z -871.9)")
	exclude({ yardFork, SL.Docks:FindFirstChild("BoxTruck") })
	local function try(xt, zc, carryY, forkY, load, reachZ, inflate)
		local xs = xt + FL.pivot
		local hit = forkFirstHit(forkRun({ x = -519, z = zc, th = rad(180) }, { { d = -519 - xs } }), carryY, load, inflate)
		if hit then return false, "on the way: " .. hit end
		local poses = forkRun({ x = xs, z = zc, th = rad(180) }, { { turn = -90 } })
		hit = forkFirstHit(poses, forkY, load, inflate)
		if hit then return false, "turning: " .. hit end
		local s = poses[#poses]
		for _ = 1, 40 do
			if s.z + FL.mast + load.Z >= reachZ then return true end
			local nx = { x = s.x, z = s.z + 0.25, th = s.th }
			hit = forkFirstHit({ nx }, forkY, load, inflate)
			if hit then return false, string.format("the load reaches only z %.1f: %s", s.z + FL.mast + load.Z, hit) end
			s = nx
		end
		return false, "out of reach"
	end
	local function attempt(label, xt, carryY, forkY, load, reachZ)
		local m, okZ, why = -1, nil, nil
		for _, inflate in { 0, 0.25, 0.5, 1.0 } do
			local found, last
			for _, zc in { -867.0, -866.6, -866.2, -865.8, -865.4 } do
				local ok, info = try(xt, zc, carryY, forkY, load, reachZ, inflate)
				if ok then found = zc break end
				last = info
			end
			if not found then why = last break end
			m, okZ = inflate, found
			task.wait()
		end
		if m < 0 then
			say("    %s: NOT POSSIBLE (%s)", label, why)
		else
			say("    %s: CLEAR, %.2f to spare (driving in at z %.1f)%s", label, m, okZ, why and ("; next: " .. why) or "")
		end
	end
	local tcf = yv.UtilityTrailer:GetBoundingBox()
	local pcf = yv.PickupTruck:GetBoundingBox()
	attempt("a pallet onto the trailer (forks at 4.2, over the rails)", tcf.X, 4.2, 4.2, PALLET, -859.8)
	attempt("a 12-long bundle onto the trailer (carried at 6.6 past the pickup's cab)", tcf.X, 6.6, 4.2, BUNDLE, -859.8)
	attempt("a pallet into the pickup's bed (forks at 6.0)", pcf.X - 3, 6.0, 6.0, PALLET, -859.0)
end
folder:Destroy()
return table.concat(out, "\n")
