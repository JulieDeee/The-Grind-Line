--!strict
-- (FOR APPROVAL, Milestone 12.4) Westbridge Commercial Motors: does the revised lot work with real
-- vehicles? By truck-sim (world studs, x east, z south; heading 0 east, 90 south, 270 north), with the
-- customer spaces taken by parked cars and a truck parked in each other bay:
--   1. into each of the 3 service bays, forwards: up the Loop's northbound lane and right into the
--      driveway, or down the southbound lane and left into it; then left into the bay;
--   2. out of each bay: backing out onto the apron, then forwards out of the driveway onto the Loop,
--      right (northbound) or left (southbound);
--   for the box truck (35 long, the planning size; the game's is 30.8), the sleeper tractor and the day
--   cab tractor (both without a trailer) and the cargo van.
-- Every move that works is kept: at least 1.5 clear of everything, the vehicles on show included (set
-- out in 3 rows south of the moves), and never off the paving (rules as in motor-row-moves.luau). Then
-- the narrowest driveway across the Loop's east sidewalk that still lets every vehicle into and out of
-- its bays is found, and every vehicle is checked again with the sidewalk paved only there. Prints the
-- counts, the driveway, each vehicle's way in and out, and how far south the moves reach.
-- Run: lune run tools/westbridge-plan/motor-row-commercial (about 2 minutes)
-- Planning only: nothing in the game reads this.
local sim = require("./truck-sim")
local S = require("./motor-row-sim")
local P = require("./motor-row-plan")
local R = P.R
local CM = P.CM
local asin = math.asin

local function unit(key: string, name: string, w: number, fo: number, wb: number, ro: number, ctr: number): any
	return { key = key, name = name, w = w, fo = fo, wb = wb, ro = ro, ctr = ctr, steer = asin(wb / ctr), length = fo + wb + ro }
end
local V = {
	box = sim.vehicles.box,
	sleeper = unit("sleeper", "Sleeper tractor (no trailer)", 9.5, 4, 19.5, 2.5, 41),
	daycab = unit("daycab", "Day cab tractor (no trailer)", 9.5, 3, 12.5, 2.5, 36),
	van = sim.vehicles.van,
}
local ORDER = { "box", "sleeper", "daycab", "van" }

-- What stands on the lot: parked cars in the 4 spaces, the showroom, the service building's front wall
-- between the doors, and a truck in each other bay
local function obstacles(bay: number?, withShow: boolean?): { any }
	local obs = {}
	for i, x in CM.STALL_X do
		local cx = x + CM.STALL_W / 2 -- a parked car (16 x 6.5), nose in, centred in its space
		table.insert(obs, R(cx - 3.25, cx + 3.25, CM.STALL_Z[1] + 1, CM.STALL_Z[1] + 17, "the car in space " .. i))
	end
	table.insert(obs, CM.SHOWROOM)
	local z0 = CM.SERVICE.z1 - 1
	local edges = { CM.SERVICE.x0 }
	for _, bx in CM.BAYS do
		table.insert(edges, bx - CM.DOOR / 2)
		table.insert(edges, bx + CM.DOOR / 2)
	end
	table.insert(edges, CM.SERVICE.x1)
	for k = 1, #edges, 2 do
		table.insert(obs, R(edges[k], edges[k + 1], z0, CM.SERVICE.z1, "the service building's front wall"))
	end
	for _, bx in CM.BAYS do
		if bx ~= bay then table.insert(obs, R(bx - 4.75, bx + 4.75, CM.BACK + 2, CM.BACK + 37, "the truck in the next bay")) end
	end
	if withShow then
		for _, s in CM.SHOW do table.insert(obs, S.rr(s[2], s[3], s[4], s[5], s[6], s[1] .. " on show")) end
	end
	return obs
end

-- The paving: the Loop (both lanes), the sidewalk anywhere along the lot (the driveway is measured),
-- the lot south of the buildings, and the bays (16 wide inside, from the door to the back wall)
local PAVING = {
	R(572, 594, -780, -451, "Loop East"),
	R(594, 599, -749, -566, "the sidewalk"),
	R(599, 698, CM.SERVICE.z1, -566, "the lot"),
}
for _, bx in CM.BAYS do
	table.insert(PAVING, R(bx - CM.DOOR / 2, bx + CM.DOOR / 2, CM.SERVICE.z1 - 1, CM.SERVICE.z1))
	table.insert(PAVING, R(bx - 8, bx + 8, CM.BACK, CM.SERVICE.z1 - 1))
end
local WALK = R(594, 599, -749, -566)

-- The southmost point of a move on the lot (x past the sidewalk), its outline sampled every 2 studs
local function southmost(v: any, poses: { any }): number
	local m = -math.huge
	for _, pose in poses do
		for _, poly in sim.bodies(v, pose) do
			for i = 1, #poly do
				local p, q = poly[i], poly[i % #poly + 1]
				local n = math.max(1, math.ceil(math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2) / 2))
				for k = 0, n do
					local x, z = p[1] + (q[1] - p[1]) * k / n, p[2] + (q[2] - p[2]) * k / n
					if x > WALK.x1 and z > m then m = z end
				end
			end
		end
	end
	return m
end

-- Where a move crosses the sidewalk (z range)
local function crossing(v: any, poses: { any }): (number, number)
	local lo, hi = math.huge, -math.huge
	for _, pose in poses do
		for _, poly in sim.bodies(v, pose) do
			for i = 1, #poly do
				local p, q = poly[i], poly[i % #poly + 1]
				local n = math.max(1, math.ceil(math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)))
				for k = 0, n do
					local x, z = p[1] + (q[1] - p[1]) * k / n, p[2] + (q[2] - p[2]) * k / n
					if x >= WALK.x0 and x <= WALK.x1 then lo, hi = math.min(lo, z), math.max(hi, z) end
				end
			end
		end
	end
	return lo, hi
end

local FRACS = { 1, 0.85, 0.7 }
local function radius(v: any, f: number): number
	return v.wb / (f * math.tan(v.steer)) -- as S.arc steers: a share of full lock's curvature
end

-- keeps the better of two passing moves: less apron (further north), then more clearance
local function better(a: any, b: any): boolean
	if not b then return true end
	if math.abs(a.south - b.south) > 0.5 then return a.south < b.south end
	return a.c > b.c
end

-- 1: into a bay, forwards: every way that works (the truck may keep to the centre line of its lane
-- before turning). from = "north" (up the northbound lane, a right turn) or "south" (down the
-- southbound lane, a left turn).
local function intoBay(vkey: string, bx: number, from: string, paving: { any }): { any }
	local v = V[vkey]
	local obs = obstacles(bx, true)
	local found = {}
	local x00, h, dir1, zStart, lats = 588.5, 270, "R", -540, { 0, -3 }
	if from == "south" then x00, h, dir1, zStart, lats = 577.5, 90, "L", -770, { 0, 3 } end
	for _, lat in lats do
		local x0 = x00 + lat
		for _, f1 in FRACS do
			local t1 = S.arc(v, dir1, 90, f1)
			local r1 = radius(v, f1)
			for _, f2 in FRACS do
				local t2 = S.arc(v, "L", 90, f2)
				local r2 = radius(v, f2)
				local b = bx - x0 - r1 - r2 -- the straight between the turns
				if b >= 0 then
					for zl = CM.SERVICE.z1 + 8, -604, 3 do -- the line it drives east along (rear axle)
						local a = if from == "north" then (zStart - zl) - r1 else (zl - zStart) - r1
						if a >= 0 then
							local poses = sim.run(v, sim.pose(x0, zStart, h), { { d = a + 1e-4 }, t1, { d = b + 1e-4 }, t2 }, 1)
							local e = poses[#poses]
							local into = (e.z - v.fo - v.wb) - (CM.BACK + 2) -- on until 2 short of the back wall
							if into >= 0 then
								poses = S.join(poses, sim.run(v, e, { { d = into } }, 1))
								local c, what, out = S.check(v, poses, obs, paving, 1.5)
								if out == 0 and c >= 1.5 then
									local lo, hi = crossing(v, poses)
									table.insert(found, { c = c, what = what, poses = poses, south = southmost(v, poses), lo = lo, hi = hi, how = from })
								end
							end
						end
					end
				end
			end
		end
	end
	return found
end

-- 2: out of a bay: back straight out (s), back round to the right (the front swings west) through
-- `back` degrees, forwards round to the left until heading west, straight on, and onto the Loop. Like a
-- truck at a junction, it may finish its turn anywhere across the Loop's two lanes before moving over.
local function outOfBay(vkey: string, bx: number, to: string, paving: { any }): { any }
	local v = V[vkey]
	local obs = obstacles(bx, true)
	local parkedZ = CM.BACK + 2 + v.fo + v.wb -- the rear axle when parked
	local targets = if to == "south" then { 577.5, 580.5, 583.5, 586.5 } else { 588.5 }
	local found = {}
	for _, back in { 0, 30, 45, 60, 90 } do
		for _, f3 in { 1, 0.85 } do
			for s = 20, 70, 3 do
				local prog = { { d = -s } }
				if back > 0 then
					local a = S.arc(v, "R", back, f3)
					table.insert(prog, { d = -a.d, steer = a.steer })
				end
				if back < 90 then table.insert(prog, S.arc(v, "L", 90 - back, f3)) end
				local mid = sim.run(v, sim.pose(bx, parkedZ, 270), prog, 1)
				local m = mid[#mid]
				local c0, _, out0 = S.check(v, mid, obs, paving, 1.5)
				if out0 == 0 and c0 >= 1.5 then
					for _, tx in targets do
						for _, f4 in FRACS do
							local e = m.x - tx - radius(v, f4)
							if e >= 0 then
								local t4 = S.arc(v, if to == "south" then "L" else "R", 90, f4)
								local poses = S.join(mid, sim.run(v, m, { { d = e + 1e-4 }, t4, { d = 20 } }, 1))
								local c, what, out = S.check(v, poses, obs, paving, 1.5)
								if out == 0 and c >= 1.5 then
									local lo, hi = crossing(v, poses)
									table.insert(found, { c = c, what = what, poses = poses, south = southmost(v, poses), lo = lo, hi = hi, how = to })
								end
							end
						end
					end
				end
			end
		end
	end
	return found
end

-- Which vehicle uses which bay: trucks bays 1 and 2, the light-duty bay 3 vans and pickups (the van
-- stands for them: the longest)
local NEEDS = { { "box", { 1, 2 } }, { "sleeper", { 1, 2 } }, { "daycab", { 1, 2 } }, { "van", { 1, 2, 3 } } }

-- Every way in and out for each vehicle and bay it uses, on `paving`
local function allMoves(paving: { any }): { any }
	local list = {}
	for _, need in NEEDS do
		for _, n in need[2] do
			local bx = CM.BAYS[n]
			local ins, outs = {}, {}
			for _, m in intoBay(need[1], bx, "north", paving) do table.insert(ins, m) end
			for _, m in intoBay(need[1], bx, "south", paving) do table.insert(ins, m) end
			for _, m in outOfBay(need[1], bx, "north", paving) do table.insert(outs, m) end
			for _, m in outOfBay(need[1], bx, "south", paving) do table.insert(outs, m) end
			table.insert(list, { vkey = need[1], bay = n, ins = ins, outs = outs })
		end
	end
	return list
end

-- The narrowest driveway (a z window on the sidewalk) that leaves every vehicle a way into and out of
-- each of its bays
local function narrowest(list: { any }): (number?, number?)
	local starts = {}
	for _, p in list do
		for _, m in p.ins do table.insert(starts, m.lo) end
	end
	local bestA, bestB
	for _, zA in starts do
		local zB = -math.huge
		for _, p in list do
			local need = math.huge
			for _, kind in { p.ins, p.outs } do
				local h = math.huge
				for _, m in kind do
					if m.lo >= zA - 1e-6 and m.hi < h then h = m.hi end
				end
				need = if need == math.huge then h else math.max(need, h)
			end
			zB = math.max(zB, need)
		end
		if zB < math.huge and (not bestA or zB - zA < bestB - bestA) then bestA, bestB = zA, zB end
	end
	return bestA, bestB
end

local function paving(drive: any?): { any }
	if not drive then return PAVING end
	local list = table.clone(PAVING)
	list[2] = drive -- the sidewalk only at the driveway
	return list
end

local Out = { intoBay = intoBay, outOfBay = outOfBay, V = V, crossing = crossing, paving = paving, NEEDS = NEEDS }

if (require("@lune/process").args[1] or "") ~= "module" then
	print("Westbridge Commercial Motors: the service bays (doors 14 wide), with the vehicles on show in place")
	-- 1. every way, the sidewalk crossable anywhere: the narrowest driveway that serves every need
	local list = allMoves(PAVING)
	for _, p in list do
		print(string.format("  %-30s bay %d: %d ways in, %d ways out", V[p.vkey].name, p.bay, #p.ins, #p.outs))
	end
	local zA, zB = narrowest(list)
	if not zA or not zB then
		print("No single driveway serves every need")
		return Out
	end
	print(string.format("The narrowest driveway: z %.1f..%.1f (%.1f wide)", zA, zB, zB - zA))
	-- 2. checked again with the sidewalk only at that driveway (rounded out to whole studs)
	local drive = R(594, 599, math.floor(zA), math.ceil(zB), "the driveway")
	local final = allMoves(paving(drive))
	local south = -math.huge
	for _, p in final do
		local function pick(kind: { any }): any
			local b
			for _, m in kind do
				if not b or m.c > b.c then b = m end
			end
			return b
		end
		local i, o = pick(p.ins), pick(p.outs)
		for _, m in { i, o } do
			if m then south = math.max(south, m.south) end
		end
		print(string.format("  %-30s bay %d: in %s | out %s", V[p.vkey].name, p.bay,
			if i then string.format("from the %s, %.1f clear", if i.how == "north" then "south (right turn)" else "north (left turn)", i.c) else "NO",
			if o then string.format("%s, %.1f clear", if o.how == "north" then "northbound (right)" else "southbound (left)", o.c) else "NO"))
	end
	print(string.format("Checked with the driveway at z %d..%d; the moves reach south to z %.1f (the first row on show starts at z %.1f)",
		drive.z0, drive.z1, south, CM.SHOW[1][3] - CM.SHOW[1][6] / 2))
end

return Out
