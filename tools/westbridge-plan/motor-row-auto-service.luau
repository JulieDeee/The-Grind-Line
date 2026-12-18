--!strict
-- (Milestone 12.4) Westbridge Auto Service (lot 4, x 204..285, z -749..-603, on Commerce Way): does
-- the proposed layout (motor-row-plan.luau's AS) work for the cars it serves? With the customer
-- spaces full and the yard's cars where they stand, it checks:
--   1. a car from Commerce Way (from the west, eastbound; from the east, westbound) into each of
--      the five bays, and back out and away both ways;
--   2. a car from the front of the bays round to the yard, into a yard space, and from the yard
--      back out onto Commerce Way both ways (the customer collects at the front);
--   3. a car into a customer space and out again.
-- Two cars: the library's sedan and the premium SUV (the largest car the bays take; pickups go
-- through the 10 x 10 doors with 1.0 a side, as approved). Every move keeps 0.8 from what stands
-- there and stays on the paving; the exact swept-path check (motor-row-sim.luau) confirms each.
-- Run (from tools/westbridge-plan): lune run motor-row-auto-service [bays | yard | yardrev | front |
-- yardall [space] [car|pickup] | pickup [bay] | pickupstaged [bay] | pickupvia [bay] | pickupback [bay]].
-- The pickup modes (2026-12-18, construction) use the library's work pickup, the largest passenger
-- vehicle: from the street, into the driveway, from the driveway into a bay, and backed in.
-- "yardrev" backs the car into its yard space (the proposal: fewer shunts in and out than "yard",
-- nose in). Planning only.
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R
local AS = P.AS
-- (2026-12-18, the user's review) the yard has seven spaces since then: the eighth, at the dead end,
-- took 6 to 8 changes of direction. Checked without it: spaces 6 and 7 take the same as before (the
-- sedan 4 in and 2 to 4 out, the SUV 4 to 6), so it bought no easier turns, only no 8-change space.

local sedan: any = { name = "a sedan", w = 7.2, fo = 3.2, wb = 9.28, ro = 3.2, ctr = 17.5 }
local suv: any = { name = "the premium SUV", w = 7.6, fo = 3.5, wb = 9.8, ro = 3.5, ctr = 19 }
-- the library's work pickup as built (GrindLineAssets.WorkPickup: 21.1 long, 8.0 wide at the mirrors,
-- wheelbase 13.44, turning 25.3), the longest vehicle the bays take
local pickup: any = { name = "the work pickup", w = 8.0, fo = 3.684, wb = 13.44, ro = 3.876, ctr = 25.3 }
for _, v in { sedan, suv, pickup } do
	v.steer = math.asin(v.wb / v.ctr)
	v.length = v.fo + v.wb + v.ro
end

local function poseAt(v: any, cx: number, cz: number, h: number): any
	local mid = (v.wb + v.fo - v.ro) / 2
	local r = math.rad(h)
	return { x = cx - math.cos(r) * mid, z = cz - math.sin(r) * mid, h = h }
end

local COMMERCE = R(150, 594, -786, -754, "Commerce Way")
local BOUNDS = R(150, 330, -790, -600)
local EB = { x = 160, z = -764, h = 0, name = "from the west (eastbound)" }
local WB = { x = 320, z = -776, h = 180, name = "from the east (westbound)" }
local AWAY = {
	{ x = 320, z = -764, name = "away east (a left turn)", test = function(x, z, th) return x > 290 and math.abs(z + 764) <= 3 and math.abs(T.wrap(th)) <= math.rad(10) end },
	{ x = 160, z = -776, name = "away west (a right turn)", test = function(x, z, th) return x < 190 and math.abs(z + 776) <= 3 and math.abs(T.wrap(th - math.pi)) <= math.rad(10) end },
}

local PAVING = {
	COMMERCE,
	R(AS.DRIVE.x0, AS.DRIVE.x1, AS.DRIVE.z0, AS.STALL_Z[1], "the driveway (through the frontage strip)"),
	R(AS.DRIVE.x0, AS.WALK.x0, AS.STALL_Z[1], AS.GATE_Z, "the front lot"),
	R(AS.YARD_DRIVE.x0, AS.YARD_DRIVE.x1, AS.YARD_DRIVE.z0, AS.YARD_DRIVE.z1, "the drive to the yard"),
	R(AS.YARD.x0, AS.YARD.x1, AS.YARD.z0, AS.YARD.z1, "the yard"),
}
local B = AS.BUILDING
local FIXED = {
	R(AS.FRONT_STRIP.x0, AS.FRONT_STRIP.x1, AS.FRONT_STRIP.z0, AS.FRONT_STRIP.z1, "the frontage planting"),
	R(AS.WALK.x0, AS.WALK.x1, AS.WALK.z0, AS.WALK.z1, "the walk to the office"),
	R(AS.WEST_HEDGE.x0, AS.WEST_HEDGE.x1, AS.WEST_HEDGE.z0, AS.WEST_HEDGE.z1, "the hedge on the Commons' side"),
	R(AS.EAST_HEDGE.x0, AS.EAST_HEDGE.x1, AS.EAST_HEDGE.z0, AS.EAST_HEDGE.z1, "the hedge to the next lot"),
	R(AS.YARD.x0, AS.YARD.x1, AS.SOUTH_FENCE_Z - 0.3, AS.SOUTH_FENCE_Z + 0.3, "the yard's south fence"),
	R(AS.YARD_DRIVE.x0, AS.YARD_DRIVE.x0 + 0.25, AS.GATE_Z, AS.GATE_Z + 5.5, "the gate, open"),
	R(AS.YARD_DRIVE.x1 - 0.25, AS.YARD_DRIVE.x1, AS.GATE_Z, AS.GATE_Z + 5.5, "the gate, open"),
	R(275, 278, -741, -731, "the kerb ramp and its landing"), -- (as built: AutoService.luau's RAMP, LANDING)
}
local function building(open: number?): { any }
	if not open then return { R(B.x0, B.x1, B.z0, B.z1, "the building") } end
	local d0, d1 = AS.BAYS[open] - AS.DOOR_W / 2, AS.BAYS[open] + AS.DOOR_W / 2
	return {
		R(B.x0, d0, B.z0, B.z1, "the building"),
		R(d1, B.x1, B.z0, B.z1, "the building"),
		R(d0, d1, AS.BAY_Z, B.z1, "the bay's back wall"),
	}
end
local function customerCars(skip: number?): { any }
	local out = {}
	for i = 1, 5 do -- the four spaces and the accessible one
		if i ~= skip then
			local cx = (AS.STALL_X[i] + AS.STALL_X[i + 1]) / 2
			table.insert(out, R(cx - 3.6, cx + 3.6, AS.STALL_Z[1] + 1.5, AS.STALL_Z[1] + 17.3, "a customer's car"))
		end
	end
	return out
end
local function yardCars(skip: number?): { any }
	local out = {}
	for i, x0 in AS.YARD_STALLS do
		if i ~= skip then table.insert(out, R(x0 + 0.9, x0 + 8.1, AS.SOUTH_FENCE_Z - 17.5, AS.SOUTH_FENCE_Z - 1.5, "a car in the yard")) end
	end
	return out
end
local function cat(...: { any }): { any }
	local out = {}
	for _, t in { ... } do for _, a in t do table.insert(out, a) end end
	return out
end
local function layout(obs: { any }, extraPaving: { any }?): any
	return { bounds = BOUNDS, paving = cat(PAVING, extraPaving or {}), obstacles = cat(FIXED, obs), forwardOnly = { COMMERCE } }
end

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
				best = { ok = ok, sw = sw, f = f, r = r, c = c, what = what, out = out, firstOut = firstOut }
			end
		end
	end
	if not best then return "NO way found", false end
	local how = if best.sw == 0 then "forwards all the way" else string.format("%d change%s of direction (%.0f forwards, %.0f backwards)", best.sw, if best.sw == 1 then "" else "s", best.f, best.r)
	return string.format("%s; %.1f clear (%s)%s", how, best.c, best.what, if best.out > 0 then string.format(", %d points OFF the paving, first at %s", best.out, best.firstOut) else ""), best.ok
end

print("Westbridge Auto Service: cars on motor-row-plan.luau's AS")
local allOk = true
local ARGS = require("@lune/process").args
local ONLY = ARGS[1]
-- (2026-12-18, construction) "pickup [bays]": the work pickup into the bays given (e.g. 1,3);
-- "yardall [spaces] [car|pickup]": backed into each yard space given (e.g. 1,2), from the front of
-- bay 3, and out both ways
local function list(arg: string?, n: number): { number }
	local out = {}
	if arg then for w in string.gmatch(arg, "%d+") do table.insert(out, tonumber(w) :: number) end end
	if #out == 0 then for i = 1, n do table.insert(out, i) end end
	return out
end
local function say(line: string, ok: boolean, label: string)
	allOk = allOk and ok
	print(string.format("    %s: %s", label, line))
end

-- 1. into each bay and out (the bay's door open, the others shut)
if not ONLY or ONLY == "bays" or ONLY == "pickup" or ONLY == "pickupback" then
	local back = ONLY == "pickupback"
	for _, k in list(if ONLY == "pickup" or back then ARGS[2] else nil, #AS.BAYS) do
		local bx = AS.BAYS[k]
		local d0, d1 = bx - AS.DOOR_W / 2, bx + AS.DOOR_W / 2
		local bay = R(d0, d1, B.z0, AS.BAY_Z, "the bay")
		for _, v in (if ONLY == "pickup" or back then { pickup } else { sedan, suv }) do
			local L = layout(cat(building(k), customerCars(), yardCars()), { bay })
			-- (the pickup 1.4 off the back wall, so a shut door clears its tailgate)
			local inBay = poseAt(v, bx, AS.BAY_Z - (if v == pickup then 1.4 else 2.0) - v.length / 2, if back then 270 else 90)
			inBay.len = 30
			print(string.format("  %s into bay %d (door x %.1f..%.1f)%s:", v.name, k, d0, d1, if back then ", backed in" else ""))
			for _, st in { EB, WB } do
				local line, ok = run(v, L, 0.8, st, inBay)
				say(line, ok, "in " .. st.name)
			end
			for _, aw in AWAY do
				local line, ok = run(v, L, 0.8, inBay, aw)
				say(line, ok, "out, " .. aw.name)
			end
		end
	end
end

-- 1b. (2026-12-18, construction) "pickupstaged [bays]": the work pickup in two stages, as a driver
-- would take it: off Commerce Way into the driveway (nose south, in the drive's mouth), then from
-- there into the bay; the whole path checked as one
if ONLY == "pickupstaged" then
	local v = pickup
	for _, k in list(ARGS[2], #AS.BAYS) do
		local bx = AS.BAYS[k]
		local d0, d1 = bx - AS.DOOR_W / 2, bx + AS.DOOR_W / 2
		local L = layout(cat(building(k), customerCars(), yardCars()), { R(d0, d1, B.z0, AS.BAY_Z, "the bay") })
		local m = T.map(L, 0.8)
		local inBay = poseAt(v, bx, AS.BAY_Z - 1.4 - v.length / 2, 90)
		inBay.len = 30
		local mouth = { x = 215, z = -742, test = function(x, z, th)
			return x >= 211.5 and x <= 218.5 and z >= -747 and z <= -735 and math.abs(T.wrap(th - math.pi / 2)) <= math.rad(8)
		end }
		print(string.format("  %s into bay %d, in two stages:", v.name, k))
		for _, st in { EB, WB } do
			local m1 = T.find(v, m, st, mouth, { switch = 60, max = 800000 })
			if not m1 then
				say("NO way into the driveway", false, "in " .. st.name)
			else
				local p = T.poses(st, m1, 0.5)
				local e = p[#p]
				local s2 = { x = e.x, z = e.z, h = math.deg(e.th) }
				local best: any = nil
				for _, o in { { switch = 40, max = 1500000 }, { switch = 120, step = 3, max = 1500000 } } do
					local m2 = T.find(v, m, s2, inBay, o)
					if m2 then
						local all = table.clone(m1)
						for _, mv in m2 do table.insert(all, mv) end
						local poses = T.poses(st, all, 0.5)
						local c, what, out = S.check(v, poses, L.obstacles, L.paving, nil)
						local sw, f, r = T.summary(all)
						local ok = out == 0 and c >= 0.65
						if not best or (ok and not best.ok) or (ok == best.ok and sw < best.sw) then best = { ok = ok, sw = sw, f = f, r = r, c = c, what = what, out = out } end
					end
				end
				if not best then
					say("into the driveway, then NO way into the bay", false, "in " .. st.name)
				else
					say(string.format("%d change%s of direction (%.0f forwards, %.0f backwards); %.1f clear (%s)%s", best.sw, if best.sw == 1 then "" else "s", best.f, best.r, best.c, best.what, if best.out > 0 then string.format(", %d points OFF the paving", best.out) else ""), best.ok, "in " .. st.name)
				end
			end
		end
	end
end

-- 1c. (2026-12-18, construction) "pickupvia [bays]": the pickup from the driveway's mouth (nose south,
-- where the street turn leaves it: see "pickupstaged") forwards into the bay. Found the other way
-- round (from the bay back to the mouth, an open goal the search handles well), then replayed in
-- reverse, which is the same path driven the right way, and checked from the mouth.
if ONLY == "pickupvia" then
	local v = pickup
	for _, k in list(ARGS[2], #AS.BAYS) do
		local bx = AS.BAYS[k]
		local d0, d1 = bx - AS.DOOR_W / 2, bx + AS.DOOR_W / 2
		local L = layout(cat(building(k), customerCars(), yardCars()), { R(d0, d1, B.z0, AS.BAY_Z, "the bay") })
		local m = T.map(L, 0.8)
		local inBay = poseAt(v, bx, AS.BAY_Z - 1.4 - v.length / 2, 90)
		local mouth = { x = 215, z = -742, test = function(x, z, th)
			return x >= 209.5 and x <= 220.5 and z >= -750 and z <= -730 and math.abs(T.wrap(th - math.pi / 2)) <= math.rad(8)
		end }
		print(string.format("  %s from the driveway into bay %d, forwards in:", v.name, k))
		local best: any = nil
		for _, o in { { switch = 60 }, { switch = 25 }, { switch = 120, step = 3 }, { switch = 40, rev = 1.0 } } do
			local mv = T.find(v, m, inBay, mouth, o)
			if mv then
				local fwd = T.poses(inBay, mv, 0.5)
				local e = fwd[#fwd]
				local from = { x = e.x, z = e.z, h = math.deg(e.th) }
				local rev = {}
				for j = #mv, 1, -1 do table.insert(rev, { dir = -mv[j].dir, k = mv[j].k, len = mv[j].len }) end
				local poses = T.poses(from, rev, 0.5)
				local last = poses[#poses]
				local miss = math.sqrt((last.x - inBay.x) ^ 2 + (last.z - inBay.z) ^ 2)
				local c, what, out = S.check(v, poses, L.obstacles, L.paving, nil)
				local sw, f, r = T.summary(rev)
				local ok = out == 0 and c >= 0.65 and miss < 0.5
				if not best or (ok and not best.ok) or (ok == best.ok and sw < best.sw) then
					best = { ok = ok, sw = sw, f = f, r = r, c = c, what = what, out = out, miss = miss, from = from }
				end
			end
		end
		if not best then
			say("NO way found", false, "in from the driveway")
		else
			say(string.format("%s (%.0f forwards, %.0f backwards); %.1f clear (%s)%s; from x %.1f, z %.1f", if best.sw == 0 then "forwards all the way" else string.format("%d change%s of direction", best.sw, if best.sw == 1 then "" else "s"), best.f, best.r, best.c, best.what, if best.out > 0 then string.format(", %d points OFF the paving", best.out) else "", best.from.x, best.from.z), best.ok, "in from the driveway")
		end
	end
end

-- 2. from the front of bay 3 to the yard (its middle space) and from there out onto Commerce Way
-- ("yardrev": the same, the car backed into its space, nose to the aisle)
if not ONLY or ONLY == "yard" or ONLY == "yardrev" or ONLY == "yardall" then
	local spaces = if ONLY == "yardall" then list(ARGS[2], #AS.YARD_STALLS) else { 4 }
	local rev = ONLY == "yardrev" or ONLY == "yardall"
	for _, k in spaces do
	local x0 = AS.YARD_STALLS[k]
	for _, v in (if ONLY == "yardall" and ARGS[3] == "pickup" then { pickup } else { sedan, suv }) do
		local L = layout(cat(building(), customerCars(), yardCars(k)))
		local start = poseAt(v, AS.BAYS[3], AS.APRON.z0 + 10, 270) -- backed out of bay 3, nose north
		start.name = "from the front of bay 3"
		local space = poseAt(v, x0 + 4.5, AS.SOUTH_FENCE_Z - 1.5 - v.length / 2, if rev then 270 else 90) -- 1.5 off the fence
		space.len = 25
		print(string.format("  %s to the yard (space %d, x %.0f..%.0f, %s) and back out:", v.name, k, x0, x0 + 9, if rev then "backed in" else "nose in"))
		local line, ok = run(v, L, 0.8, start, space)
		say(line, ok, "in from the front of the bays")
		for _, aw in AWAY do
			local line2, ok2 = run(v, L, 0.8, space, aw)
			say(line2, ok2, "out of the yard, " .. aw.name)
		end
	end
	end
end

-- 3. a customer's car into a customer space (the second) and out
if not ONLY or ONLY == "front" then
	for _, v in { sedan, suv } do
		local i = 2
		local cx = (AS.STALL_X[i] + AS.STALL_X[i + 1]) / 2
		local L = layout(cat(building(), customerCars(i), yardCars()))
		local space = poseAt(v, cx, AS.STALL_Z[1] + 1.5 + v.length / 2, 270) -- nose north, to the street, 1.5 off the kerb
		space.len = 25
		print(string.format("  %s into customer space %d (x %.0f..%.0f) and out:", v.name, i, AS.STALL_X[i], AS.STALL_X[i + 1]))
		for _, st in { EB, WB } do
			local line, ok = run(v, L, 0.8, st, space)
			say(line, ok, "in " .. st.name)
		end
		for _, aw in AWAY do
			local line, ok = run(v, L, 0.8, space, aw)
			say(line, ok, "out, " .. aw.name)
		end
	end
end
print(if allOk then "Every move fits." else "NOT every move fits: see above.")
