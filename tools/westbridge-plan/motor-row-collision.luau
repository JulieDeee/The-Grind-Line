--!strict
-- (Milestone 12.4) Motor Row Collision & Recovery (lot 6, x 285..361, z -749..-603, on Commerce Way):
-- does the layout (motor-row-plan.luau's CR) work with the flatbed tow truck as built
-- (VEHICLE_LIBRARY.md section 15: 29.85 long, 9.5 across its mirrors, wheelbase 19.94, turning 36)?
-- The lot is 76 wide, narrower than the truck's turning circle, so no way in or out can be all
-- forwards: tow-planner.luau searches for the way with the fewest changes of direction, never
-- reversing on Commerce Way. With the customer spaces full, the other tow truck in its space, the
-- yard's damaged cars and the equipment container where they stand, it checks:
--   1. a tow truck in off Commerce Way (from the west, eastbound; from the east, westbound) into
--      each of its two spaces;
--   2. out of each space and away both ways;
--   3. a car (the library's sedan) from Commerce Way into each repair bay, and back out and away;
--   4. a car from the yard into the paint booth's south door.
-- Every move keeps 1.5 from what stands there (0.8 for the cars at the doors) and stays on the
-- paving. Then the exact swept-path check (motor-row-sim.luau) confirms each move.
-- Run (from tools/westbridge-plan): lune run motor-row-collision (about 15 minutes), or its three
-- parts side by side: lune run motor-row-collision tow1 | tow2 | cars. Planning only.
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R
local CR = P.CR

local tow: any = { name = "the flatbed tow truck", w = 9.5, fo = 2.87, wb = 19.94, ro = 7.05, ctr = 36 }
local car: any = { name = "a sedan", w = 7.2, fo = 3.2, wb = 9.28, ro = 3.2, ctr = 17.5 }
for _, v in { tow, car } do
	v.steer = math.asin(v.wb / v.ctr)
	v.length = v.fo + v.wb + v.ro
end

-- a vehicle's rear axle and heading from where its body's centre stands
local function poseAt(v: any, cx: number, cz: number, h: number): any
	local mid = (v.wb + v.fo - v.ro) / 2
	local r = math.rad(h)
	return { x = cx - math.cos(r) * mid, z = cz - math.sin(r) * mid, h = h }
end
local function bodyAt(v: any, cx: number, cz: number, h: number, name: string): any
	return S.rr(cx, cz, h, v.length, v.w, name)
end

local COMMERCE = R(150, 594, -786, -754, "Commerce Way")
local BOUNDS = R(240, 430, -790, -598)
local EB = { x = 250, z = -764, h = 0, name = "from the west (eastbound)" }
local WB = { x = 420, z = -776, h = 180, name = "from the east (westbound)" }
local AWAY = {
	{ x = 430, z = -764, name = "away east (a right turn)", test = function(x, z, th) return x > 400 and math.abs(z + 764) <= 3 and math.abs(T.wrap(th)) <= math.rad(10) end },
	{ x = 240, z = -776, name = "away west (a left turn)", test = function(x, z, th) return x < 270 and math.abs(z + 776) <= 3 and math.abs(T.wrap(th - math.pi)) <= math.rad(10) end },
}

-- the paving vehicles may use
local PAVING = {
	COMMERCE,
	CR.DRIVE,
	R(334, CR.FENCE_E, -749, -698, "the front lot (by the driveway, to the east kerb)"),
	R(CR.STALL_X[1], CR.ISLAND.x1, CR.STALL_Z[1], -698, "the front lot (the painted island in it)"),
	R(CR.SHOP.x1, CR.FENCE_E, CR.LANE.z0, CR.LANE.z1, "the lane"),
	R(285.7, CR.FENCE_E, CR.YARD.z0, -605.3, "the yard"),
}
-- what stands there (besides the parked vehicles)
local FIXED = {
	R(CR.SHOP.x0, CR.SHOP.x1, CR.SHOP.z0, CR.SHOP.z1, "the shop"),
	R(CR.RECEPTION.x0, CR.RECEPTION.x1, CR.RECEPTION.z0, CR.RECEPTION.z1, "the reception"),
	R(CR.FENCE_E, CR.FENCE_E + 0.3, CR.GATE_Z, -605, "the east fence"),
	R(CR.SHOP.x1, CR.SHOP.x1 + 0.25, CR.GATE_Z, CR.GATE_Z + 12.15, "the gate, open"),
	R(CR.FENCE_E - 0.25, CR.FENCE_E, CR.GATE_Z, CR.GATE_Z + 12.15, "the gate, open"),
	R(285, 361, -605.3, -605, "the south fence"),
	R(285.4, 285.7, -650, -605, "the west fence"),
	R(CR.CONTAINER.x0, CR.CONTAINER.x1, CR.CONTAINER.z0, CR.CONTAINER.z1, "the equipment container"),
}
local function customerCars(): { any }
	local out = {}
	for i = 2, #CR.STALL_X - 1 do -- (the first is the hatch)
		local cx = (CR.STALL_X[i] + CR.STALL_X[i + 1]) / 2
		table.insert(out, R(cx - 3.6, cx + 3.6, CR.STALL_Z[1] + 1, CR.STALL_Z[1] + 17, "a customer's car"))
	end
	return out
end
local function yardCars(): { any }
	local out = {}
	for _, x0 in CR.YARD_STALLS do
		table.insert(out, R(x0 + 0.9, x0 + 8.1, -624, -608, "a damaged car in the yard"))
	end
	return out
end
local function towSpace(k: number): (number, number)
	local t = CR.TOW[k]
	return (t.x0 + t.x1) / 2, (t.z0 + t.z1) / 2
end
local function towParked(k: number): any
	local cx, cz = towSpace(k)
	return bodyAt(tow, cx, cz, 270, "the other tow truck")
end

local function layout(extra: { any }, paving: { any }?): any
	local obs = table.clone(FIXED)
	for _, o in extra do table.insert(obs, o) end
	return { bounds = BOUNDS, paving = paving or PAVING, obstacles = obs, forwardOnly = { COMMERCE } }
end
local function cat(...: { any }): { any }
	local out = {}
	for _, t in { ... } do for _, a in t do table.insert(out, a) end end
	return out
end

local results = {}
-- one move: the search three ways (its weights change which way it finds first), keeping the way
-- with the fewest changes of direction that passes the exact check; returns the summary line
local TRIES = { { switch = 60 }, { switch = 25 }, { switch = 120, step = 3 } }
local function run(v: any, L: any, gap: number, start: any, goal: any): (string, boolean)
	local m = T.map(L, gap)
	local best: any = nil
	for _, o in TRIES do
		local moves = T.find(v, m, start, goal, o)
		if moves then
			local poses = T.poses(start, moves, 0.5)
			local c, what, out, firstOut = S.check(v, poses, L.obstacles, L.paving, nil)
			local sw, f, r = T.summary(moves)
			local ok = out == 0 and c >= gap - 0.15
			local better = not best
				or (ok and not best.ok)
				or (ok == best.ok and (sw < best.sw or (sw == best.sw and c > best.c)))
			if better then
				best = { ok = ok, sw = sw, f = f, r = r, c = c, what = what, out = out, firstOut = firstOut, moves = moves }
			end
		end
	end
	if not best then return "NO way found", false end
	table.insert(results, { v = v.name, start = start, moves = best.moves })
	local how = if best.sw == 0 then "forwards all the way" else string.format("%d change%s of direction (%.0f forwards, %.0f backwards)", best.sw, if best.sw == 1 then "" else "s", best.f, best.r)
	return string.format("%s; %.1f clear (%s)%s", how, best.c, best.what, if best.out > 0 then string.format(", %d points OFF the paving, first at %s", best.out, best.firstOut) else ""), best.ok
end

print("Motor Row Collision & Recovery: the tow truck (as built) and a car, on motor-row-plan.luau's CR")
local allOk = true
-- (one part only, to run them side by side: lune run motor-row-collision tow1 | tow2 | cars)
local ONLY = (require("@lune/process").args)[1]
for k = 1, 2 do
	if ONLY and ONLY ~= "tow" .. k then continue end
	local cx, cz = towSpace(k)
	local parked = poseAt(tow, cx, cz, 270)
	local L = layout(cat(customerCars(), yardCars(), { towParked(3 - k) }))
	print(string.format("  Tow truck space %d (x %.0f..%.0f), nose to the lane:", k, CR.TOW[k].x0, CR.TOW[k].x1))
	for _, st in { EB, WB } do
		local goal = table.clone(parked)
		goal.len = 45
		local line, ok = run(tow, L, 1.5, st, goal)
		allOk = allOk and ok
		print(string.format("    in %s: %s", st.name, line))
	end
	for _, aw in AWAY do
		local line, ok = run(tow, L, 1.5, parked, aw)
		allOk = allOk and ok
		print(string.format("    out, %s: %s", aw.name, line))
	end
end

-- a car into a bay, and out: the shop's walls stand but for the bay behind its door
local front = CR.SHOP.z0
for k, bx in CR.BAYS do
	if ONLY and ONLY ~= "cars" then break end
	local d0, d1 = bx - CR.DOOR_W / 2, bx + CR.DOOR_W / 2
	local shop = {
		R(CR.SHOP.x0, d0, CR.SHOP.z0, CR.SHOP.z1, "the shop wall"),
		R(d1, CR.SHOP.x1, CR.SHOP.z0, CR.SHOP.z1, "the shop wall"),
		R(d0, d1, CR.BAY_Z, CR.SHOP.z1, "the bay's back wall"),
	}
	local fixed = {}
	for _, o in FIXED do
		if o.name ~= "the shop" then table.insert(fixed, o) end
	end
	local obs = cat(fixed, shop, customerCars(), yardCars(), { towParked(1), towParked(2) })
	local paving = cat(PAVING, { R(d0, d1, front, CR.BAY_Z, "the bay") })
	local L = { bounds = BOUNDS, paving = paving, obstacles = obs, forwardOnly = { COMMERCE } }
	local inBay = poseAt(car, bx, CR.BAY_Z - 1.5 - car.length / 2, 90)
	inBay.len = 30
	print(string.format("  A car into repair bay %d (door x %.2f..%.2f):", k, d0, d1))
	for _, st in { EB, WB } do
		local line, ok = run(car, L, 0.8, st, inBay)
		allOk = allOk and ok
		print(string.format("    in %s: %s", st.name, line))
	end
	local line, ok = run(car, L, 0.8, inBay, AWAY[2])
	allOk = allOk and ok
	print(string.format("    out, %s: %s", AWAY[2].name, line))
end

-- a car from the yard (the middle space) into the paint booth's south door
if not ONLY or ONLY == "cars" then
	local d0, d1 = CR.BOOTH_DOOR - CR.DOOR_W / 2, CR.BOOTH_DOOR + CR.DOOR_W / 2
	local fixed = {}
	for _, o in FIXED do
		if o.name ~= "the shop" then table.insert(fixed, o) end
	end
	local shop = {
		R(CR.SHOP.x0, d0, CR.SHOP.z0, CR.SHOP.z1, "the shop wall"),
		R(d1, CR.SHOP.x1, CR.SHOP.z0, CR.SHOP.z1, "the shop wall"),
		R(d0, d1, CR.SHOP.z0, CR.BOOTH.z0, "the booth's north wall"),
	}
	local others = {}
	for i, x0 in CR.YARD_STALLS do
		if i ~= 3 then table.insert(others, R(x0 + 0.9, x0 + 8.1, -624, -608, "a damaged car in the yard")) end
	end
	local obs = cat(fixed, shop, others, { towParked(1), towParked(2) })
	local paving = cat(PAVING, { R(d0, d1, CR.BOOTH.z0, CR.BOOTH.z1, "the booth") })
	local L = { bounds = BOUNDS, paving = paving, obstacles = obs, forwardOnly = { COMMERCE } }
	local x0 = CR.YARD_STALLS[3]
	local start = poseAt(car, x0 + 4.5, -616, 270)
	start.name = "from the yard"
	local goal = poseAt(car, CR.BOOTH_DOOR, CR.BOOTH.z0 + 1.5 + car.length / 2, 270)
	goal.len = 25
	local line, ok = run(car, L, 0.8, start, goal)
	allOk = allOk and ok
	print(string.format("  A car from the yard into the paint booth (door x %.2f..%.2f): %s", d0, d1, line))
end
print(if allOk then "Every move fits." else "NOT every move fits: see above.")

return results
