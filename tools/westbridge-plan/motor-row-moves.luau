--!strict
-- (FOR APPROVAL, Milestone 12.4) Motor Row: the truck movements at the Westbridge Travel Center, used by
-- motor-row-checks.luau (which runs them all) and motor-row.luau (which draws some of them). Each finds
-- the best way, by truck-sim (world studs, x east, z south; heading 0 east, 90 south), for the 53-ft
-- highway rig (WB-67), the 48-ft rig (WB-62), the academy's day cab and pup, or the box truck:
--   1. in from the Eastgate Connector (later): westbound past Loop East, a right turn across the truck
--      apron and straight on into each lane, parked on the lane's centre line;
--   2. in from town: eastbound on Gateway Drive, a left turn onto the apron, the same way;
--   3. out of each lane: straight out to the north, round the exit court and out onto Loop East
--      southbound (a right turn);
--   4. the junction: Loop East southbound, left onto the connector (the rigs going home), and right
--      onto Gateway Drive westbound (town trucks), with the corner rounding each needs.
-- Rules, as in junctions-check.luau: a truck starts each turn in its own lane, may use the whole width
-- of the street or yard it turns into, never runs over a kerb, and keeps 1.5 from parked trucks, pump
-- islands and the building. Neighbouring lanes are taken by parked highway rigs.
-- M.crossing measures where a truck crosses a sidewalk (how wide the truck entrance and exit must be).
-- Planning only: nothing in the game reads this.
local sim = require("./truck-sim")
local S = require("./motor-row-sim")
local P = require("./motor-row-plan")
local V = sim.vehicles
local R = P.R
local abs = math.abs

local M = { results = {} }

-- A truck parked in a lane: its rear 2 in from the lane's south end
local function parkedRect(vkey: string, lane: any, name: string)
	local v = V[vkey]
	return R(lane.x - v.w / 2, lane.x + v.w / 2, P.LANE_Z1 - 2 - v.length, P.LANE_Z1 - 2, name)
end

-- What is around: the other lanes taken by highway rigs, the pump islands and the building
local function obstaclesFor(lane: any): { any }
	local obs = {}
	for _, o in P.LANES do
		if o ~= lane and abs(o.x - lane.x) < 20 and o.kind == "park" then
			table.insert(obs, parkedRect("wb67", o, "the rig parked in lane " .. o.n))
		end
	end
	for _, i in P.ISLANDS do table.insert(obs, i) end
	table.insert(obs, P.BUILDING)
	return obs
end

-- The yard's paving: the apron, the lanes, the exit court and its gate
local YARD = { P.APRON, P.APRON_FLARE, P.TRUCK_GATE, R(366, P.LANES_X1, P.LANE_Z0, P.LANE_Z1), P.EXIT_COURT, P.EXIT_GATE }
local function with(list: { any }, more: { any }): { any }
	local out = table.clone(list)
	for _, m in more do table.insert(out, m) end
	return out
end

-- 1 and 2: in from the road. `from` is "connector" (westbound, a right turn) or "town" (eastbound on
-- Gateway Drive, a left turn). The truck must end parked with its rear axle within 1.5 of the lane's
-- centre line, clear of the rigs parked either side.
function M.gateIn(vkey: string, lane: any, from: string)
	local v = V[vkey]
	local x0, z, h, dir, allowed
	if from == "connector" then
		x0, z, h, dir = 700, -441, 180, "R"
		-- its own half of the connector and of Gateway (bike lane included), then the apron
		allowed = with(YARD, { R(366, 594, -451, -435), R(594, 760, -451, -435) })
	else
		x0, z, h, dir = 250, -429, 0, "L"
		allowed = with(YARD, { R(150, 594, -451, -419) }) -- (the trailer starts behind x 250)
	end
	local obs = obstaclesFor(lane)
	local front = v.fo + v.wb
	local best
	for _, plan in S.plans(90) do
		-- where this way of turning leaves the truck, started at d0 = 0
		local prog = S.turn(v, dir, plan)
		local probe = sim.run(v, sim.pose(0, 0, h), prog, 1)
		local e = probe[#probe]
		for lat = -1.5, 1.5, 0.75 do
			-- the run-up that puts the rear axle on the lane's centre line
			local d0 = if from == "connector" then x0 - lane.x + e.x else lane.x - x0 - e.x
			if d0 >= 0 then
				local start = sim.pose(x0, z + lat, h)
				local run = { { d = d0 + 1e-4 } }
				for _, a in prog do table.insert(run, a) end
				local turned = sim.run(v, start, run, 1)
				local t = turned[#turned]
				-- straight on into the lane: to where the rig is parked
				local into = (t.z - front) - (P.LANE_Z1 - 2 - v.length + 0) -- front to the parked front
				local poses = S.join(turned, sim.run(v, t, { { d = math.max(into, 0) } }, 1))
				-- parked on the lane's centre line (the clearance to the rigs either side does the rest)
				local last = poses[#poses]
				if abs(last.x - lane.x) <= 1.5 then
					local c, what, out = S.check(v, poses, obs, allowed, if best then best.c else 1.5)
					if out == 0 and c >= 1.5 and (not best or c > best.c) then
						local ex0, ex1, ez0, ez1 = sim.extent(v, poses)
						best = { c = c, what = what, plan = plan, poses = poses, d0 = d0, x0 = ex0, x1 = ex1, z0 = ez0, z1 = ez1 }
					end
				end
			end
		end
	end
	return best
end

-- 3: out of a lane onto Loop East southbound. The truck drives straight out, turns right into the
-- exit court (eastbound), and right again onto Loop East; it ends in the southbound lane (rear axle
-- within 2 of its centre, x 577.5).
function M.laneOut(vkey: string, lane: any)
	local v = V[vkey]
	local back = if v.wb2 then v.wb2 + v.tro else v.ro
	local start = sim.pose(lane.x, P.LANE_Z1 - 2 - back, 270) -- parked: rear 2 in from the lane's end
	local obs = obstaclesFor(lane)
	local allowed = with(YARD, { R(572, 594, -754, -451, "Loop East") })
	local best
	for _, f1 in { 1, 0.85, 0.7, 0.55 } do
		local t1 = S.arc(v, "R", 90, f1)
		for _, f2 in { 1, 0.85, 0.7, 0.55 } do
			local t2 = S.arc(v, "R", 90, f2)
			-- how far each turn carries the truck east (t1 then t2, from a start at 0, 0)
			local probe = sim.run(v, sim.pose(0, 0, 270), { t1, t2 }, 1)
			local adv = probe[#probe].x
			for s = 0, 120, 3 do
				-- the straight between the turns that ends the truck on the lane's centre
				local e = 577.5 - lane.x - adv
				if e >= -0.01 then
					local poses = sim.run(v, start, { { d = s + 1e-4 }, t1, { d = math.max(e, 0) + 1e-4 }, t2, { d = 30 } }, 1)
					local last = poses[#poses]
					if abs(last.x - 577.5) <= 2 then
						local c, what, out = S.check(v, poses, obs, allowed, if best then best.c else 1.5)
						if out == 0 and c >= 1.5 and (not best or c > best.c) then
							local ex0, ex1, ez0, ez1 = sim.extent(v, poses)
							best = { c = c, what = what, poses = poses, s = s, e = e, f1 = f1, f2 = f2, x0 = ex0, x1 = ex1, z0 = ez0, z1 = ez1 }
						end
					end
				end
			end
		end
	end
	return best
end

-- 4: the junction of Gateway Drive, Loop East and the connector, for a corner radius r (0 = square).
-- "connector": Loop East southbound, left onto the connector eastbound (lane z -435..-423);
-- "gateway": Loop East southbound, right onto Gateway Drive westbound (lane z -447..-435).
-- `setback`: how far north of Gateway Drive the northbound stop line on Loop East is set back (a
-- turning rig's trailer may sweep across the northbound lane south of it); 19 is a usual stop line.
-- `limit` (for placing the stop lines): the turn may use the other direction's lane only up to here.
-- "connector": the westbound lane only west of x = limit; "gateway": the eastbound lane only east
-- of x = limit, and the turn must end in its own lane. Without it, the whole street.
function M.junction(vkey: string, turn: string, r: number, setback: number?, limit: number?)
	local v = V[vkey]
	local allowed = {
		R(572, 583, -760, -451, "Loop East's southbound lane"), -- its own lane until the junction
		R(572, 594, -451 - (setback or 19), -451, "the junction's mouth"),
	}
	local dir, target
	if turn == "connector" then
		dir, target = "L", -429
		if limit then
			table.insert(allowed, R(560, 760, -435, -419)) -- its own (eastbound) half
			table.insert(allowed, R(560, limit, -451, -435)) -- the westbound half, up to the limit
		else
			table.insert(allowed, R(560, 760, -451, -419))
		end
		if r > 0 then table.insert(allowed, S.fillet(594, -451, 1, -1, r, "the corner")) end
	else
		dir, target = "R", -441
		if limit then
			table.insert(allowed, R(360, 594, -451, -435)) -- its own (westbound) half
			table.insert(allowed, R(limit, 594, -435, -419)) -- the eastbound half, from the limit
		else
			table.insert(allowed, R(360, 594, -451, -419))
		end
		if r > 0 then table.insert(allowed, S.fillet(572, -451, -1, -1, r, "the corner")) end
	end
	-- as in junctions-check.luau, it may finish its turn anywhere across the street's two lanes (the
	-- right turn onto Gateway Drive), then moves back into its own lane
	local targets = if turn == "connector" then { target }
		elseif limit then { -443, -441, -439 }
		else { -444, -441, -438, -435, -432, -429, -426 }
	local best
	for _, plan in S.plans(90) do
		local prog = S.turn(v, dir, plan)
		local probe = sim.run(v, sim.pose(0, 0, 90), prog, 1)
		local dz = probe[#probe].z
		for _, tz in targets do
		for lat = -1.5, 1.5, 0.75 do
			local x = 577.5 + lat
			local d0 = tz - dz - (-560)
			if d0 >= 0 then
				local poses = sim.run(v, sim.pose(x, -560, 90), (function()
					local run = { { d = d0 + 1e-4 } }
					for _, a in prog do table.insert(run, a) end
					table.insert(run, { d = 40 })
					return run
				end)(), 1)
				local c, _, out = S.check(v, poses, {}, allowed, if best then best.c else 1.5)
				if out == 0 and (not best or c > best.c) then
					best = { c = c, poses = poses, plan = plan }
				end
			end
		end
		end
	end
	return best
end

-- The smallest corner radius (in steps of 2) that the truck clears
function M.radius(vkey: string, turn: string, setback: number?): (number?, any)
	for r = 0, 60, 2 do
		local b = M.junction(vkey, turn, r, setback)
		if b then return r, b end
	end
	return nil, nil
end

-- Where a run crosses a strip of sidewalk: the range along the strip (x for a strip running east-west,
-- z for one running north-south) covered by any part of the truck, its outline sampled every 1 stud.
function M.crossing(vkey: string, poses: { any }, strip: any, eastWest: boolean, lo: number?, hi: number?)
	local v = V[vkey]
	lo, hi = lo or math.huge, hi or -math.huge
	for _, pose in poses do
		for _, poly in sim.bodies(v, pose) do
			for i = 1, #poly do
				local a, b = poly[i], poly[i % #poly + 1]
				local n = math.max(1, math.ceil(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)))
				for k = 0, n do
					local x, z = a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n
					if x >= strip.x0 and x <= strip.x1 and z >= strip.z0 and z <= strip.z1 then
						local t = if eastWest then x else z
						lo, hi = math.min(lo :: number, t), math.max(hi :: number, t)
					end
				end
			end
		end
	end
	return lo, hi
end

-- How far north of Gateway Drive a rig turning left onto the connector swings across Loop East's
-- other lane (cars turning into Loop East wait for it there)
M.RIG_SWING = 60

-- for the entrance study (motor-row-entrance.luau)
M.obstaclesFor, M.YARD, M.with = obstaclesFor, YARD, with

return M
