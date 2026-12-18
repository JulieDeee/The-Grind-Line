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
-- Run (from tools/westbridge-plan): lune run motor-row-auto-service [bays | yard | yardrev | front].
-- "yardrev" backs the car into its yard space (the proposal: fewer shunts in and out than "yard",
-- nose in). Planning only.
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R
local AS = P.AS

local sedan: any = { name = "a sedan", w = 7.2, fo = 3.2, wb = 9.28, ro = 3.2, ctr = 17.5 }
local suv: any = { name = "the premium SUV", w = 7.6, fo = 3.5, wb = 9.8, ro = 3.5, ctr = 19 }
for _, v in { sedan, suv } do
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
local ONLY = (require("@lune/process").args)[1]
local function say(line: string, ok: boolean, label: string)
	allOk = allOk and ok
	print(string.format("    %s: %s", label, line))
end

-- 1. into each bay and out (the bay's door open, the others shut)
if not ONLY or ONLY == "bays" then
	for k, bx in AS.BAYS do
		local d0, d1 = bx - AS.DOOR_W / 2, bx + AS.DOOR_W / 2
		local bay = R(d0, d1, B.z0, AS.BAY_Z, "the bay")
		for _, v in { sedan, suv } do
			local L = layout(cat(building(k), customerCars(), yardCars()), { bay })
			local inBay = poseAt(v, bx, AS.BAY_Z - 2.0 - v.length / 2, 90)
			inBay.len = 30
			print(string.format("  %s into bay %d (door x %.1f..%.1f):", v.name, k, d0, d1))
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

-- 2. from the front of bay 3 to the yard (its middle space) and from there out onto Commerce Way
-- ("yardrev": the same, the car backed into its space, nose to the aisle)
if not ONLY or ONLY == "yard" or ONLY == "yardrev" then
	local k = 4
	local x0 = AS.YARD_STALLS[k]
	local rev = ONLY == "yardrev"
	for _, v in { sedan, suv } do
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
