--!strict
-- (Milestone 12.4) Premier Automotive (lot 2, x 204..285, z -597..-456, on Gateway Drive): does the
-- proposed layout (motor-row-plan.luau's PA) work for the cars it shows and serves? Every other
-- space full each time (the 4 cars on show along Gateway Drive, the turntable's car, the customers'
-- cars). Each journey is checked in the legs a driver takes:
--   enter     from Gateway Drive (westbound, a right turn in; eastbound, a left turn in) into the
--             driveway's lane, northbound on its east half, forwards;
--   leave     from the lane (southbound on its west half) out onto Gateway Drive, both ways;
--   in        from the lane into each customer space, nose in to the plaza's kerb;
--   out       out of each customer space (a reverse, as from any space) and back to the lane;
--   show      staff drive a car from the lane into each space on show, nose first, so it faces the
--             street;
--   showout   out of each space on show (a reverse), and back to the lane (a test drive);
--   plaza     from the lane along the aisle, up the plaza's ramp and onto the turntable;
--   plazaout  off the turntable (turned to face west) and back down the ramp to the lane;
--   door      from the lane up the plaza's ramp and in through the showroom's vehicle door;
--   doorout   out of the showroom (a reverse onto the plaza) and back down to the lane.
-- Cars: the library's sedan and the premium SUV (the largest car Premier would sell); 0.8 kept from
-- everything; the exact swept-path check confirms each move.
-- Run (from tools/westbridge-plan): lune run motor-row-premier <mode> [which: 1,2..].
-- Planning only.
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R
local PA = P.PA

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

local GATEWAY = R(180, 370, -451, -419, "Gateway Drive")
local BOUNDS = R(180, 370, -600, -405)
local FROM = {
	{ x = 347, z = -441, h = 180, name = "westbound (a right turn in)" },
	{ x = 202, z = -429, h = 0, name = "eastbound (a left turn in)" },
}
local AWAY = {
	{ x = 225, z = -441, name = "away west (a right turn)", test = function(x, z, th) return x < 242 and z > -447 and z < -435 and math.abs(T.wrap(th - math.rad(180))) <= math.rad(10) end },
	{ x = 320, z = -429, name = "away east (a left turn)", test = function(x, z, th) return x > 302 and z > -435 and z < -423 and math.abs(T.wrap(th)) <= math.rad(10) end },
}
-- the driveway's lane (20 wide, two-way): coming in, northbound on its east half; going out,
-- southbound on its west half
-- in: anywhere in the lane's inbound (east) half, straight up it (the mouth's inbound half is 273..283)
local LANE_IN = { x = 278, z = -470, name = "up the lane", test = function(x, z, th) return x > 276 and x < 281 and z > -482 and z < -462 and math.abs(T.wrap(th - math.rad(270))) <= math.rad(8) end }
local LANE_START = { x = 279, z = -468, h = 270 } -- (a rear axle, just in)
local LANE_OUT = { x = 268, z = -468, name = "down the lane", test = function(x, z, th) return x > 262.5 and x < 274 and z > -482 and z < -460 and math.abs(T.wrap(th - math.rad(90))) <= math.rad(8) end }
local OUT_START = { x = 268, z = -476, h = 90 }

local CUST_ROW = R(PA.CUST_X[1], PA.HATCH.x1, PA.CUST_Z[1], PA.CUST_Z[2], "the customer spaces")
local PAVING = { GATEWAY, PA.DRIVE, PA.LANE_IN, PA.SHOW, PA.AISLE, CUST_ROW, PA.PLAZA_LANE }
local FIXED = {
	R(180, PA.DRIVE.x0, -456, -451, "Gateway Drive's north walk"),
	R(PA.DRIVE.x1, 370, -456, -451, "Gateway Drive's north walk"),
	R(180, 370, -419, -405, "Gateway Drive's south walk"),
	R(170, 204, -600, -456, "the Commons"),
	R(285, 370, -600, -456, "Economy Motors (its hedge on the lot line)"),
	PA.WALK, PA.SIGN_BED, PA.FRONT_BED, PA.LANE_BED, PA.HATCH_RAMP,
	R(PA.CUST_X[1], PA.HATCH.x0, -524.3, -524, "the plaza's kerb"),
	R(204, 285, -605, -597, "the walk from the Commons (later)"),
}
-- the plaza (raised to the walk's level, 0.8; cars only up its drive-on ramp), and the showroom
local function plazaParts(onPlaza: boolean, door: boolean): ({ any }, { any })
	local obs, pav = {}, {}
	if not onPlaza then
		table.insert(obs, PA.PLAZA)
	else
		table.insert(pav, R(PA.PLAZA.x0, PA.PLAZA.x1, PA.PLAZA.z0, PA.PLAZA.z1, "the plaza"))
		-- the people's way from the customer spaces and the accessible space's kerb ramp to the main
		-- doors: no staff car crosses it (the user's condition 6, 2026-12-18)
		table.insert(obs, R(266, PA.PLAZA.x1, PA.PLAZA.z0, PA.PLAZA.z1, "the walk to the main doors"))
	end
	local SR = PA.SHOWROOM
	if door then
		local d0, d1 = PA.CAR_DOOR[1], PA.CAR_DOOR[2]
		table.insert(obs, R(SR.x0, d0, SR.z0, SR.z1, "the showroom"))
		table.insert(obs, R(d1, SR.x1, SR.z0, SR.z1, "the showroom"))
		table.insert(obs, R(d0, d1, SR.z0, -576, "the showroom"))
		table.insert(pav, R(d0, d1, -576, SR.z1, "inside the vehicle door"))
	else
		table.insert(obs, SR)
	end
	table.insert(obs, PA.SIDE_E)
	table.insert(obs, PA.SIDE_W)
	return obs, pav
end

-- the parked cars (premium SUV-sized, 16.8 x 7.6, as the largest)
local L_CAR, W_CAR = 16.8, 7.6
local function showPose(k: number, len: number): (number, number, number)
	return PA.SHOW_X[k], PA.SHOW.z1 - PA.SHOW_FRONT - len / 2, 90 -- (nose to the street)
end
local NCUST = #PA.CUST_X + 1
local function custPose(k: number, len: number): (number, number, number)
	-- k 1..5 the five from the ramp, 6 the accessible space
	local x0 = if k <= #PA.CUST_X then PA.CUST_X[k] else PA.ACCESS_X
	return x0 + 4.5, PA.CUST_Z[1] + 1 + len / 2, 270
end
local TT = PA.TURNTABLE
local function parked(skipShow: number?, skipCust: number?, skipTurntable: boolean?): { any }
	local out = {}
	for k in PA.SHOW_X do
		if k ~= skipShow then local x, z, h = showPose(k, L_CAR) table.insert(out, S.rr(x, z, h, L_CAR, W_CAR, "a car on show")) end
	end
	for k = 1, NCUST do
		if k ~= skipCust then local x, z, h = custPose(k, L_CAR) table.insert(out, S.rr(x, z, h, L_CAR, W_CAR, "a customer's car")) end
	end
	if not skipTurntable then
		table.insert(out, R(TT[1] - TT[3], TT[1] + TT[3], TT[2] - TT[3], TT[2] + TT[3], "the turntable and its car"))
	end
	return out
end
local function cat(...: { any }): { any }
	local out = {}
	for _, t in { ... } do for _, a in t do table.insert(out, a) end end
	return out
end
local function layout(obs: { any }, extra: { any }?, fwd: { any }?): any
	return { bounds = BOUNDS, paving = cat(PAVING, extra or {}), obstacles = cat(FIXED, obs), forwardOnly = fwd or { GATEWAY } }
end

local TRIES = { { switch = 60 }, { switch = 25 }, { switch = 120, step = 3 } }
local ARGS = require("@lune/process").args
local MODE = ARGS[1] or "in"
local LEAST = if MODE == "out" or MODE == "showout" or MODE == "doorout" or MODE == "in" or MODE == "show" then 1 elseif MODE == "plinth" or MODE == "plinthout" then 3 else 0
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
			if not best or (ok and not best.ok) or (ok == best.ok and (sw < best.sw or (sw == best.sw and c > best.c))) then
				best = { ok = ok, sw = sw, f = f, r = r, c = c, what = what, out = out, firstOut = firstOut }
			end
			if ok and sw <= LEAST then break end
		end
	end
	if not best then return "NO way found", false end
	local how = if best.sw == 0 then "forwards all the way" else string.format("%d change%s of direction (%.0f forwards, %.0f backwards)", best.sw, if best.sw == 1 then "" else "s", best.f, best.r)
	return string.format("%s; %.1f clear (%s)%s", how, best.c, best.what, if best.out > 0 then string.format(", %d points OFF the paving, first at %s", best.out, best.firstOut) else ""), best.ok
end

local function list(arg: string?, n: number): { number }
	local out = {}
	if arg then for w in string.gmatch(arg, "%d+") do table.insert(out, tonumber(w) :: number) end end
	if #out == 0 then for i = 1, n do table.insert(out, i) end end
	return out
end
local CARS = { sedan, suv }
local allOk = true
local function say(line: string, ok: boolean, label: string)
	print(string.format("    %s: %s%s", label, line, if ok then "" else "  <-- PROBLEM"))
	if not ok then allOk = false end
end
local function custName(k: number): string
	if k > #PA.CUST_X then return "the accessible space" end
	return "customer space " .. k
end

print(string.format("Premier Automotive: %s, on motor-row-plan.luau's PA", MODE))
if MODE == "enter" or MODE == "leave" then
	for _, v in CARS do
		local o, p = plazaParts(false, false)
		local L = layout(cat(parked(), o), p, { BOUNDS })
		if MODE == "enter" then
			for _, st in FROM do
				local line, ok = run(v, L, 0.8, st, LANE_IN)
				say(line, ok, string.format("%s %s, up the lane", v.name, st.name))
			end
		else
			for _, aw in AWAY do
				local line, ok = run(v, L, 0.8, OUT_START, aw)
				say(line, ok, string.format("%s down the lane and %s", v.name, aw.name))
			end
		end
	end
elseif MODE == "in" or MODE == "out" then
	for _, v in CARS do
		for _, k in list(ARGS[2], NCUST) do
			local o, p = plazaParts(false, false)
			local L = layout(cat(parked(nil, k), o), p)
			local cx, cz, h = custPose(k, v.length)
			local goal = poseAt(v, cx, cz, h)
			if MODE == "in" then
				goal.len = 20
				local line, ok = run(v, L, 0.8, LANE_START, goal)
				say(line, ok, string.format("%s from the lane into %s", v.name, custName(k)))
			else
				local line, ok = run(v, L, 0.8, goal, LANE_OUT)
				say(line, ok, string.format("%s out of %s and back to the lane", v.name, custName(k)))
			end
		end
	end
elseif MODE == "show" or MODE == "showout" then
	for _, v in CARS do
		for _, k in list(ARGS[2], #PA.SHOW_X) do
			local o, p = plazaParts(false, false)
			local L = layout(cat(parked(k), o), p)
			local cx, cz, h = showPose(k, v.length)
			local goal = poseAt(v, cx, cz, h)
			if MODE == "show" then
				goal.len = 22
				local line, ok = run(v, L, 0.8, LANE_START, goal)
				say(line, ok, string.format("%s from the lane, nose first into space %d on show", v.name, k))
			else
				local line, ok = run(v, L, 0.8, goal, LANE_OUT)
				say(line, ok, string.format("%s out of space %d on show and back to the lane", v.name, k))
			end
		end
	end
elseif MODE == "plaza" or MODE == "plazaout" then
	for _, v in CARS do
		local o, p = plazaParts(true, false)
		local L = layout(cat(parked(nil, nil, true), o), p)
		if MODE == "plaza" then
			local goal = poseAt(v, TT[1], TT[2], 0)
			goal.len = 14
			local line, ok = run(v, L, 0.8, LANE_START, goal)
			say(line, ok, string.format("%s from the lane, up the plaza's ramp and onto the turntable", v.name))
		else
			local start = poseAt(v, TT[1], TT[2], 180)
			local line, ok = run(v, L, 0.8, start, LANE_OUT)
			say(line, ok, string.format("%s off the turntable (turned to face west) and down to the lane", v.name))
		end
	end
elseif MODE == "door" or MODE == "doorout" then
	for _, v in CARS do
		local o, p = plazaParts(true, true)
		local L = layout(cat(parked(), o), p)
		local cx = (PA.CAR_DOOR[1] + PA.CAR_DOOR[2]) / 2
		local cz = PA.SHOWROOM.z1 - 1.5 - v.length / 2 -- (its tail 1.5 inside the door's line)
		local inside = poseAt(v, cx, cz, 270)
		if MODE == "door" then
			inside.len = 24
			local line, ok = run(v, L, 0.8, LANE_START, inside)
			say(line, ok, string.format("%s from the lane, across the plaza and in through the vehicle door", v.name))
		else
			local line, ok = run(v, L, 0.8, inside, LANE_OUT)
			say(line, ok, string.format("%s out through the vehicle door and down to the lane", v.name))
		end
	end
elseif MODE == "plinth" or MODE == "plinthout" then
	-- inside the hall: from just inside the vehicle door onto each lit plinth (its car facing the
	-- glass), and back out to the door; the other plinth's car, the sales desks along the back, the
	-- reception desk and the lounge in place
	local SR, HL = PA.SHOWROOM, PA.HALL
	local d0, d1 = PA.CAR_DOOR[1], PA.CAR_DOOR[2]
	for _, v in CARS do
		for _, k in list(ARGS[2], #PA.PLINTHS) do
			local obs = {
				R(SR.x0 - 2, SR.x1 + 2, SR.z0 - 2, PA.BACK_Z, "the back rooms"),
				PA.LOUNGE,
				R(HL.x1, SR.x1 + 2, HL.z0, SR.z1, "the showroom's east wall"),
				R(SR.x0 - 2, d0, HL.z1, SR.z1 + 2, "the showroom's front"),
				R(d1, SR.x1 + 2, HL.z1, SR.z1 + 2, "the showroom's front"),
				PA.RECEPTION,
				PA.DESK_ZONE,
			}
			for j, pl in PA.PLINTHS do
				if j ~= k then table.insert(obs, R(pl.x0 + 1.4, pl.x1 - 1.4, pl.z0 + 1.2, pl.z1 - 1.2, "the other plinth's car")) end
			end
			local L = { bounds = R(SR.x0, SR.x1, SR.z0, SR.z1 + 2), paving = { HL, R(d0, d1, HL.z1, SR.z1 + 2, "the vehicle door") }, obstacles = obs, forwardOnly = {} }
			local start = poseAt(v, (d0 + d1) / 2, SR.z1 - 1.5 - v.length / 2, 270)
			local pl = PA.PLINTHS[k]
			local onIt = poseAt(v, (pl.x0 + pl.x1) / 2, (pl.z0 + pl.z1) / 2, 0)
			if MODE == "plinth" then
				onIt.len = 10
				local line, ok = run(v, L, 0.8, start, onIt)
				say(line, ok, string.format("%s from inside the vehicle door onto plinth %d (side-on to the glass)", v.name, k))
			else
				local out = { x = (d0 + d1) / 2, z = SR.z1, name = "out of the door", test = function(x, z, th) return x > d0 + 3.4 and x < d1 - 3.4 and z > HL.z1 - 16 and (math.abs(T.wrap(th - math.rad(90))) <= math.rad(6) or math.abs(T.wrap(th - math.rad(270))) <= math.rad(6)) end }
				local line, ok = run(v, L, 0.8, onIt, out)
				say(line, ok, string.format("%s off plinth %d and out of the vehicle door", v.name, k))
			end
		end
	end
end
print(if allOk then "Every move fits." else "SOME MOVES DON'T FIT (above).")
