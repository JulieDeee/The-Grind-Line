--!strict
-- (Milestone 12.4) Precision Auto Spa (lot 5, x 599..698, z -560..-456, east of Loop East): does the
-- proposed layout (motor-row-plan.luau's SPA) work for the cars it serves? Everything is one way and
-- forwards (no reversing anywhere in the wash's flow, as at a real express wash):
--   in      from Loop East (northbound from Gateway Drive's end; southbound) through the way in to
--           each pay station (lane 1, lane 2); 0.6 kept from the pay lanes' kerbs (guided lanes);
--   tunnel  from each pay station round the corner into the tunnel, lined up on the conveyor;
--   exit    off the conveyor, west and up the aisle, out onto Loop East both ways;
--   vac     off the conveyor into each vacuum stall (a correction allowed in the aisle, as when
--           parking), the other stalls full;
--   vacout  out of each vacuum stall (a reverse allowed, as from any parking space) onto the Loop;
--   detail  off the conveyor into each detailing bay (staff back them in, so they leave forwards;
--           shunts allowed; SPA_NOSEIN=1 tries nose first, SPA_DOOR_W=n another door width);
--   detailout  out of each bay onto the Loop.
-- Cars: the library's sedan and the premium SUV (the largest car); "pickup" as a last argument runs
-- the work pickup instead. 0.8 kept from everything; the exact swept-path check confirms each move.
-- Run (from tools/westbridge-plan): lune run motor-row-spa <mode> [which: 1,2..] [pickup]. Planning only.
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R
local SP = P.SPA
local process = require("@lune/process")
local BACKIN = process.env.SPA_NOSEIN ~= "1" -- staff back cars into the detailing bays

local sedan: any = { name = "a sedan", w = 7.2, fo = 3.2, wb = 9.28, ro = 3.2, ctr = 17.5 }
local suv: any = { name = "the premium SUV", w = 7.6, fo = 3.5, wb = 9.8, ro = 3.5, ctr = 19 }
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

local LOOP = R(572, 594, -660, -451, "Loop East")
local BOUNDS = R(565, 700, -640, -445)
local FROM = {
	{ x = 588.5, z = -466, h = 270, name = "northbound (from Gateway Drive's end)" },
	{ x = 577.5, z = -625, h = 90, name = "southbound" },
}
local AWAY = {
	{ x = 588.5, z = -590, name = "away north (a right turn)", test = function(x, z, th) return z < -575 and x > 583 and x < 594 and math.abs(T.wrap(th - math.rad(270))) <= math.rad(10) end },
	{ x = 577.5, z = -490, name = "away south (a left turn)", test = function(x, z, th) return z > -505 and x > 572 and x < 583 and math.abs(T.wrap(th - math.rad(90))) <= math.rad(10) end },
}

local PAVING = {
	LOOP,
	R(560, 594, -451, -440, "Gateway Drive's end"),
	SP.IN, SP.OUT, SP.PAY, SP.TURN, SP.TUNNEL_IN, SP.EXIT, SP.AISLE, SP.OUTLANE, SP.FRONT_WALK,
	SP.VAC_AREA,
}
local FIXED = {
	R(594, 599, -660, -557, "the Loop's east walk"),
	R(594, 599, SP.IN.z1, SP.OUT.z0, "the walk between the two ways"),
	R(594, 599, SP.OUT.z1, -451, "the Loop's east walk"),
	R(599, 698, -566, -560, "the lot's north edge"),
	SP.KIOSK1, SP.ISLAND2, SP.BED,
	R(SP.TUNNEL.x0, SP.TUNNEL_IN.x0, SP.TUNNEL.z0, SP.TUNNEL.z1, "the tunnel's wall"),
	R(SP.TUNNEL_IN.x1, SP.TUNNEL.x1, SP.TUNNEL.z0, SP.TUNNEL.z1, "the tunnel's wall"),
	R(SP.TUNNEL.x1, 698, SP.TUNNEL.z0, SP.TUNNEL.z1, "the strip east of the tunnel"),
	SP.SIDE, SP.SOUTH_BED, SP.WALK_IN, SP.CORNER, SP.LANDING, -- (the tunnel's equipment isn't here: the conveyor carries the car)
	R(SP.VAC_PED[1][1] - 0.6, SP.VAC_PED[1][1] + 0.6, SP.VAC_PED[1][2] - 0.6, SP.VAC_PED[1][2] + 0.6, "a vacuum station"),
	R(SP.VAC_PED[2][1] - 0.6, SP.VAC_PED[2][1] + 0.6, SP.VAC_PED[2][2] - 0.6, SP.VAC_PED[2][2] + 0.6, "a vacuum station"),
	R(SP.VAC_PED[3][1] - 0.6, SP.VAC_PED[3][1] + 0.6, SP.VAC_PED[3][2] - 0.6, SP.VAC_PED[3][2] + 0.6, "a vacuum station"),
	R(599, 698, -456.3, -451, "the lot's south edge (the connector's walk, later)"),
}
local ST = SP.STUDIO
local DW = (tonumber(process.env.SPA_DOOR_W) or SP.DETAIL_DOOR_W) / 2 -- half the detailing bays' door
local function studio(open: number?): { any }
	if not open then return { R(ST.x0, ST.x1, ST.z0, ST.z1, "the studio") } end
	local zc = SP.DETAIL_DOORS[open]
	return {
		R(ST.x0, ST.x1, ST.z0, zc - DW, "the studio"),
		R(ST.x0, ST.x1, zc + DW, ST.z1, "the studio"),
		R(SP.BAY_BACK, ST.x1, zc - DW, zc + DW, "the bay's back wall"),
	}
end
local function vacCars(skip: number?): { any }
	local out = {}
	for i, z in SP.VAC do
		if i ~= skip then table.insert(out, S.rr(SP.VAC_X, z, 210, 16.8, 7.6, "a car at a vacuum")) end
	end
	return out
end
local function cat(...: { any }): { any }
	local out = {}
	for _, t in { ... } do for _, a in t do table.insert(out, a) end end
	return out
end
local function layout(obs: { any }, extra: { any }?, fwdAll: boolean?): any
	return { bounds = BOUNDS, paving = cat(PAVING, extra or {}), obstacles = cat(FIXED, obs), forwardOnly = if fwdAll then { BOUNDS } else { LOOP } }
end

local TRIES = { { switch = 60 }, { switch = 25 }, { switch = 120, step = 3 } }
local function run(v: any, L: any, gap: number, start: any, goal: any): (string, boolean)
	local m = T.map(L, gap)
	local checkObs, checkGap = L.checkObstacles or L.obstacles, L.checkGap or gap
	local best: any = nil
	for _, o in TRIES do
		local moves = T.find(v, m, start, goal, o)
		if moves then
			local poses = T.poses(start, moves, 0.5)
			local c, what, out, firstOut = S.check(v, poses, checkObs, L.paving, nil)
			local sw, f, r = T.summary(moves)
			local ok = out == 0 and c >= checkGap - 0.15
			if not best or (ok and not best.ok) or (ok == best.ok and (sw < best.sw or (sw == best.sw and c > best.c))) then
				best = { ok = ok, sw = sw, f = f, r = r, c = c, what = what, out = out, firstOut = firstOut }
			end
			if ok and sw == 0 then break end
		end
	end
	if not best then return "NO way found", false end
	local how = if best.sw == 0 then "forwards all the way" else string.format("%d change%s of direction (%.0f forwards, %.0f backwards)", best.sw, if best.sw == 1 then "" else "s", best.f, best.r)
	return string.format("%s; %.1f clear (%s)%s", how, best.c, best.what, if best.out > 0 then string.format(", %d points OFF the paving, first at %s", best.out, best.firstOut) else ""), best.ok
end

local ARGS = require("@lune/process").args
local MODE = ARGS[1] or "in"
local function list(arg: string?, n: number): { number }
	local out = {}
	if arg and arg ~= "pickup" then for w in string.gmatch(arg, "%d+") do table.insert(out, tonumber(w) :: number) end end
	if #out == 0 then for i = 1, n do table.insert(out, i) end end
	return out
end
local CARS = if ARGS[2] == "pickup" or ARGS[3] == "pickup" then { pickup } else { sedan, suv }
local allOk = true
local function say(line: string, ok: boolean, label: string)
	print(string.format("    %s: %s%s", label, line, if ok then "" else "  <-- PROBLEM"))
	if not ok then allOk = false end
end

-- the poses
local function kiosk(v: any, lane: number): any
	-- the driver's window (about 0.45 of the length back from the front) beside the pay station
	local p = poseAt(v, SP.KIOSK_X[lane] - 0.05 * v.length, if lane == 1 then SP.LANE1_Z else SP.LANE2_Z, 0)
	p.name = "lane " .. lane .. "'s pay station"
	-- (forwards only, the planner can't always land exactly on a line: stopping within 1 of the
	-- lane's centre line, square to it within 4 degrees, the window within 4 of the pay station)
	local gx, gz = p.x, p.z
	p.test = function(x, z, th) return math.abs(z - gz) <= 1 and math.abs(T.wrap(th)) <= math.rad(4) and x >= gx - 4 and x <= gx + 1 end
	return p
end
local function conveyorIn(v: any): any
	-- the front wheels at the conveyor's start, lined up (heading south)
	return { x = SP.TUNNEL_X, z = SP.CONVEYOR[1] - v.wb, h = 90, len = 14, name = "on the conveyor" }
end
local function conveyorOut(v: any): any
	return { x = SP.TUNNEL_X, z = SP.CONVEYOR[2] - v.wb, h = 90, name = "off the conveyor" }
end

print(string.format("Precision Auto Spa: %s, on motor-row-plan.luau's SPA", MODE))
if MODE == "in" then
	for _, v in CARS do
		for _, lane in list(ARGS[2], 2) do
			for _, st in FROM do
				local L = layout(vacCars(), nil, false)
				L.forwardOnly = { BOUNDS }
				-- the pay lanes are guided lanes, as at a drive-through: 0.6 kept from their kerbs (the
				-- islands, the walk and bed along lane 2) instead of 0.8, checked exactly on the real kerbs
				L.checkObstacles, L.checkGap = L.obstacles, 0.6
				local near = {}
				for _, o in L.obstacles do
					if o == SP.ISLAND2 then table.insert(near, R(o.x0, o.x1, o.z0 + 0.2, o.z1 - 0.2, o.name))
					elseif o == SP.KIOSK1 then table.insert(near, R(o.x0, o.x1, o.z0, o.z1 - 0.2, o.name))
					elseif o == SP.WALK_IN or o == SP.BED or o == SP.LANDING then table.insert(near, R(o.x0, o.x1, o.z0 + 0.2, o.z1, o.name))
					else table.insert(near, o) end
				end
				L.obstacles = near
				local line, ok = run(v, L, 0.8, st, kiosk(v, lane))
				say(line, ok, string.format("%s %s to lane %d's pay station", v.name, st.name, lane))
			end
		end
	end
elseif MODE == "tunnel" then
	for _, v in CARS do
		for _, lane in list(ARGS[2], 2) do
			local L = layout(vacCars(), nil, true)
			local k = kiosk(v, lane)
			k.len = nil
			local line, ok = run(v, L, 0.8, k, conveyorIn(v))
			say(line, ok, string.format("%s from lane %d's pay station into the tunnel", v.name, lane))
		end
	end
elseif MODE == "exit" then
	for _, v in CARS do
		for _, aw in AWAY do
			local L = layout(vacCars(), nil, true)
			local line, ok = run(v, L, 0.8, conveyorOut(v), aw)
			say(line, ok, string.format("%s off the conveyor and out, %s", v.name, aw.name))
		end
	end
elseif MODE == "vac" or MODE == "vacout" then
	for _, v in CARS do
		for _, k in list(ARGS[2], #SP.VAC) do
			local L = layout(vacCars(k), nil, false)
			if MODE == "vac" then L.forwardOnly = { LOOP, SP.TUNNEL_IN, SP.EXIT } end -- (parking: a correction allowed, not in the tunnel or the exit lane)
			local stall = poseAt(v, SP.VAC_X, SP.VAC[k], 210)
			stall.len = 20
			if MODE == "vac" then
				local line, ok = run(v, L, 0.8, conveyorOut(v), stall)
				say(line, ok, string.format("%s off the conveyor into vacuum stall %d", v.name, k))
			else
				stall.len = nil
				for _, aw in AWAY do
					local line, ok = run(v, L, 0.8, stall, aw)
					say(line, ok, string.format("%s out of vacuum stall %d, %s", v.name, k, aw.name))
				end
			end
		end
	end
elseif MODE == "detail" or MODE == "detailout" then
	print(string.format("  (detailing bays' doors %.1f wide; cars %s)", DW * 2, if BACKIN then "backed in" else "driven in nose first"))
	for _, v in CARS do
		for _, k in list(ARGS[2], #SP.DETAIL_DOORS) do
			local zc = SP.DETAIL_DOORS[k]
			local L = layout(cat(studio(k), vacCars()), { R(ST.x0, SP.BAY_BACK, zc - DW, zc + DW, "the bay") }, false)
			-- staff back the cars in (BACKIN), so they leave forwards, as in Auto Service's yard
			local bay = poseAt(v, SP.BAY_BACK - SP.BAY_REAR - v.length / 2, zc, if BACKIN then 180 else 0)
			bay.len = 30
			if MODE == "detail" then
				local line, ok = run(v, L, 0.8, conveyorOut(v), bay)
				say(line, ok, string.format("%s off the conveyor into detailing bay %d", v.name, k))
			else
				bay.len = nil
				for _, aw in AWAY do
					local line, ok = run(v, L, 0.8, bay, aw)
					say(line, ok, string.format("%s out of detailing bay %d, %s", v.name, k, aw.name))
				end
			end
		end
	end
end
print(if allOk then "Every move fits." else "SOME MOVES DON'T FIT (above).")
