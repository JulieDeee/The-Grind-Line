--!strict
-- (Milestone 12.4) Economy Motors (lot 1, x 285..361, z -597..-456, on Gateway Drive): does the
-- proposed layout (motor-row-plan.luau's EM) work for the cars it shows and serves? Every other
-- space full each time (the 13 cars on show, the customers' cars). Each journey is checked in the
-- legs a driver takes, as one search from the street into a nose-in space is too slow:
--   enter    from Gateway Drive (westbound, a right turn in; eastbound, a left turn in) through the
--            driveway and up the aisle (keeping right), forwards;
--   leave    from the aisle (heading for the street, keeping right) out onto Gateway Drive, both ways,
--            forwards;
--   in       from the aisle into each customer space, nose in (a correction allowed, as when parking);
--   out      out of each customer space (a reverse, as from any space) and down the aisle;
--   show     staff take a car from the apron (just out of the prep garage) and back it into each
--            space on show, so it faces the aisle;
--   showout  out of each space on show, forwards (a test drive), and down the aisle;
--   prep     from the aisle into each prep bay, forwards;
--   prepout  out of each prep bay (a reverse) and down the aisle.
-- Cars: the library's sedan and the premium SUV (the largest car); "pickup" as a last argument runs
-- the work pickup instead. 0.8 kept from everything; the exact swept-path check confirms each move.
-- Run (from tools/westbridge-plan): lune run motor-row-economy <mode> [which: 1,2..] [pickup].
-- Planning only.
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R
local EM = P.EM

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

local GATEWAY = R(230, 420, -451, -419, "Gateway Drive")
local BOUNDS = R(240, 410, -600, -405)
local FROM = {
	{ x = 395, z = -441, h = 180, name = "westbound (a right turn in)" },
	{ x = 250, z = -429, h = 0, name = "eastbound (a left turn in)" },
}
local AWAY = {
	{ x = 262, z = -441, name = "away west (a right turn)", test = function(x, z, th) return x < 290 and z > -447 and z < -435 and math.abs(T.wrap(th - math.rad(180))) <= math.rad(10) end },
	{ x = 372, z = -429, name = "away east (a left turn)", test = function(x, z, th) return x > 350 and z > -435 and z < -423 and math.abs(T.wrap(th)) <= math.rad(10) end },
}
-- the aisle (24 wide, two-way): coming in, northbound on its east half; going out, southbound on
-- its west half
local AISLE_IN = { x = 327, z = -492, h = 270, len = 30, name = "up the aisle" }
local AISLE_OUT = { x = 315, z = -478, name = "down the aisle", test = function(x, z, th) return x > 309.5 and x < 321 and z > -505 and z < -470 and math.abs(T.wrap(th - math.rad(90))) <= math.rad(8) end }
local AISLE_START = { x = 315, z = -488, h = 90 } -- (a rear axle on the way out)

local CUST_ROW = R(EM.CUST_X[1], EM.HATCH.x0, EM.CUST_Z[1], EM.CUST_Z[2], "the customer spaces")
local HATCH_FLAT = R(EM.HATCH.x0, EM.HATCH.x1, EM.HATCH_RAMP.z1, EM.HATCH.z1, "the accessible aisle (paint)")
local PAVING = { GATEWAY, EM.DRIVE, EM.AISLE, EM.COL_W, EM.COL_E, EM.APRON, EM.PREP_APRON, CUST_ROW, EM.TURN_AREA, HATCH_FLAT }
local FIXED = {
	R(230, EM.DRIVE.x0, -456, -451, "Gateway Drive's north walk"),
	R(EM.DRIVE.x1, 420, -456, -451, "Gateway Drive's north walk"),
	R(230, 420, -419, -405, "Gateway Drive's south walk"),
	R(230, 285, -600, -456, "Premier Automotive's lot"),
	EM.WEST_HEDGE, EM.FRONT_BED_W, EM.FRONT_BED_E, EM.EAST_STRIP, EM.EAST_WALK,
	R(361, 420, -600, -456, "the Travel Center's buffer"),
	R(EM.PYLON[1] - 0.7, EM.PYLON[1] + 0.7, EM.PYLON[2] - 0.7, EM.PYLON[2] + 0.7, "the pylon"),
	EM.SALES, EM.PORCH, EM.GAP, EM.HATCH_RAMP, -- (the hatched aisle is flush paint: only its kerb ramp stands up)
	R(EM.CUST_X[1], EM.PORCH.x0, -573, EM.CUST_Z[1], "the kerb by the garage"),
	R(285, 361, -605, -597, "the walk from the Commons (later)"),
}
-- the prep garage: its walls, and the bay that's open (when one is)
local BAYS = { { 287.5, 302.5 }, { 303.5, 318.5 } }
local function garage(open: number?): { any }
	local G = EM.PREP
	if not open then return { G } end
	local b, dc = BAYS[open], EM.PREP_DOORS[open]
	local hw = EM.PREP_DOOR_W / 2
	local out = {
		R(G.x0, b[1], G.z0, G.z1, "the garage"),
		R(b[2], G.x1, G.z0, G.z1, "the garage"),
		R(b[1], b[2], G.z0, EM.PREP_BACK, "the bay's back wall"),
		R(b[1], dc - hw, -573.5, G.z1, "the door frame"),
		R(dc + hw, b[2], -573.5, G.z1, "the door frame"),
	}
	if open == 1 then -- the two-post lift's posts: 10.4 clear between them (9.4 left the premium
		-- SUV no room to steer, 2026-12-18), 1.1 from the bay's walls
		table.insert(out, R(dc - 6.4, dc - 5.2, -588, -586.5, "a lift post"))
		table.insert(out, R(dc + 5.2, dc + 6.4, -588, -586.5, "a lift post"))
	end
	return out
end
local function bayPaving(open: number): any
	local b = BAYS[open]
	return R(b[1], b[2], EM.PREP_BACK, -573, "the bay")
end

-- the parked cars (premium SUV-sized, 16.8 x 7.6, as the largest on the lot)
local L_CAR, W_CAR = 16.8, 7.6
local function showPose(side: string, k: number, len: number): (number, number, number)
	-- cars stand 1.5 back from the aisle; a pickup (21 long) backs in until it's 0.9 short of the
	-- hedge (or the planting strip) behind, its nose at the space's front line
	local front = math.min(EM.SHOW_FRONT, (EM.COL_W.x1 - EM.COL_W.x0) - 0.9 - len)
	if side == "W" then return EM.COL_W.x1 - front - len / 2, EM.SHOW_W[k], 0 end
	return EM.COL_E.x0 + front + len / 2, EM.SHOW_E[k], 180
end
local NCUST = #EM.CUST_X + 1
local function custPose(k: number, len: number): (number, number, number)
	-- k 1..3 the row by the pavilion, 4 the accessible space
	local x0 = if k <= #EM.CUST_X then EM.CUST_X[k] else EM.ACCESS_X
	return x0 + 4.5, EM.CUST_Z[1] + 1 + len / 2, 270
end
local function bayPose(k: number, len: number): (number, number, number)
	-- 3 from the back wall, or (a pickup, 21 long) 1.5, so it stands 1 inside the door's line
	local back = math.min(3, (-573 - EM.PREP_BACK) - len - 1)
	return EM.PREP_DOORS[k], EM.PREP_BACK + back + len / 2, 270
end
local function parked(skipShow: string?, skipCust: number?): { any }
	local out = {}
	for k in EM.SHOW_W do
		if skipShow ~= "W" .. k then local x, z, h = showPose("W", k, L_CAR) table.insert(out, S.rr(x, z, h, L_CAR, W_CAR, "a car on show")) end
	end
	for k in EM.SHOW_E do
		if skipShow ~= "E" .. k then local x, z, h = showPose("E", k, L_CAR) table.insert(out, S.rr(x, z, h, L_CAR, W_CAR, "a car on show")) end
	end
	for k = 1, NCUST do
		if k ~= skipCust then local x, z, h = custPose(k, L_CAR) table.insert(out, S.rr(x, z, h, L_CAR, W_CAR, "a customer's car")) end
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
-- the fewest changes of direction a move can take (a reverse out of a space, or backing into one,
-- or a correction when parking): the search stops at the first way that fits with no more
local LEAST = if MODE == "out" or MODE == "show" or MODE == "prepout" or MODE == "in" then 1 else 0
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
local function custName(k: number): string
	if k <= #EM.CUST_X then return "customer space " .. k end
	return "the accessible space"
end
-- the spaces on show, in order: the west row 1..7 (from the street), then the east row 1..6
local SHOW = {}
for k in EM.SHOW_W do table.insert(SHOW, { "W", k }) end
for k in EM.SHOW_E do table.insert(SHOW, { "E", k }) end
local function showName(s: any): string return string.format("%s row space %d", if s[1] == "W" then "the west" else "the east", s[2]) end

print(string.format("Economy Motors: %s, on motor-row-plan.luau's EM", MODE))
if MODE == "enter" or MODE == "leave" then
	for _, v in CARS do
		local L = layout(cat(parked(), garage()), nil, { BOUNDS })
		if MODE == "enter" then
			for _, st in FROM do
				local line, ok = run(v, L, 0.8, st, AISLE_IN)
				say(line, ok, string.format("%s %s, up the aisle", v.name, st.name))
			end
		else
			for _, aw in AWAY do
				local line, ok = run(v, L, 0.8, AISLE_START, aw)
				say(line, ok, string.format("%s down the aisle and %s", v.name, aw.name))
			end
		end
	end
elseif MODE == "in" or MODE == "out" then
	for _, v in CARS do
		for _, k in list(ARGS[2], NCUST) do
			local L = layout(cat(parked(nil, k), garage()), nil, { GATEWAY })
			local cx, cz, h = custPose(k, v.length)
			local goal = poseAt(v, cx, cz, h)
			if MODE == "in" then
				goal.len = 20
				local line, ok = run(v, L, 0.8, { x = AISLE_IN.x, z = AISLE_IN.z, h = 270 }, goal)
				say(line, ok, string.format("%s from the aisle into %s", v.name, custName(k)))
			else
				local line, ok = run(v, L, 0.8, goal, AISLE_OUT)
				say(line, ok, string.format("%s out of %s and down the aisle", v.name, custName(k)))
			end
		end
	end
elseif MODE == "show" or MODE == "showout" then
	for _, v in CARS do
		for _, i in list(ARGS[2], #SHOW) do
			local s = SHOW[i]
			local L = layout(cat(parked(s[1] .. s[2]), garage()), nil, { GATEWAY })
			local cx, cz, h = showPose(s[1], s[2], v.length)
			local goal = poseAt(v, cx, cz, h)
			if MODE == "show" then
				goal.len = 24
				local start = { x = 321, z = -538, h = 90 } -- on the apron at the aisle's head, facing the street
				local line, ok = run(v, L, 0.8, start, goal)
				say(line, ok, string.format("%s from the apron, backed into %s", v.name, showName(s)))
			else
				local line, ok = run(v, L, 0.8, goal, AISLE_OUT)
				say(line, ok, string.format("%s out of %s, forwards down the aisle", v.name, showName(s)))
			end
		end
	end
elseif MODE == "prep" or MODE == "prepout" then
	for _, v in CARS do
		for _, k in list(ARGS[2], 2) do
			local L = layout(cat(parked(), garage(k)), { bayPaving(k) }, { GATEWAY })
			local cx, cz, h = bayPose(k, v.length)
			local goal = poseAt(v, cx, cz, h)
			if MODE == "prep" then
				goal.len = 30
				local line, ok = run(v, L, 0.8, { x = AISLE_IN.x, z = AISLE_IN.z, h = 270 }, goal)
				say(line, ok, string.format("%s from the aisle into prep bay %d", v.name, k))
			else
				local line, ok = run(v, L, 0.8, goal, AISLE_OUT)
				say(line, ok, string.format("%s out of prep bay %d and down the aisle", v.name, k))
			end
		end
	end
end
print(if allOk then "Every move fits." else "SOME MOVES DON'T FIT (above).")
