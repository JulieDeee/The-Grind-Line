--!strict
-- (Milestone 12.4) The Commerce Way corner, as approved 2026-12-18 (MOTOR_ROW_PLAN.md section 12):
-- the Travel Center's corner rounded to radius 20, the crossing over the Loop moved to just past the
-- curve (z -738 to -733, as built), the Loop's northbound stop line set back, a stop line on Commerce Way
-- eastbound about 25 back from the junction, and the Travel Center's truck exit shortened at its north
-- end (motor-row-tc-exit.luau checks the exit). Checked with the vehicles as built (SIM_MODELS=1 is
-- set here): the box truck (30.8, turning 36) and the flatbed tow truck (29.85, the box truck's
-- chassis: wheelbase 19.94, overhangs 2.87 and 7.05, turning 36, 9.5 across its mirrors), the day
-- cab and pup and the van.
-- (a) Right from Commerce Way (eastbound) into the Loop southbound, round the rounded corner: how far
--     south it uses the northbound lane (more than 1.5 into it), so where the northbound stop line
--     can go, and how near it comes to the new crossing's curb ramps.
-- (b) Left from the Loop (northbound) onto Commerce Way westbound: how far west it uses Commerce
--     Way's eastbound lane (more than 1.5 into it), so where Commerce Way's new stop line can go.
-- (c) The stop lines as built here (STOP_NB, STOP_CW): each turn checked again with a car waiting
--     at each (16 × 6.5, 1 behind the line, in the middle of its lane), at least 1.5 clear.
-- Run: lune run tools/westbridge-plan/motor-row-cw-corner (about 3 minutes). Planning only.
local process = require("@lune/process")
assert(process.env.SIM_MODELS == "1", "run with SIM_MODELS=1: the vehicles as built")
local sim = require("./truck-sim")
local S = require("./motor-row-sim")
local V = sim.vehicles
local max, min, sqrt, abs = math.max, math.min, math.sqrt, math.abs

-- the flatbed tow truck as built (VEHICLE_LIBRARY.md section 15): the box truck's cab and chassis
local tow: any = { key = "tow", name = "Flatbed tow truck (as built)", w = 9.5, fo = 2.87, wb = 19.94, ro = 7.05, ctr = 36 }
tow.steer = math.asin(tow.wb / tow.ctr)
tow.length = tow.fo + tow.wb + tow.ro
V.tow = tow

local function R(x0: number, x1: number, z0: number, z1: number)
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end
local MID = -770.0 -- the middle of Commerce Way's double centre line
local RADIUS = 20 -- the corner's kerb (round (552, -734), from (552, -754) to (572, -734))
local XZ0 = tonumber(process.env.XING_Z0) or -738
local XING = { z0 = XZ0, z1 = XZ0 + 5 } -- the crossing, at the end of the curve
local RAMP_W = R(569.5, 572, XING.z0, XING.z1) -- the west curb ramp (the Travel Center's side)
local RAMP_E = R(594, 596.5, XING.z0, XING.z1) -- the east curb ramp (Commercial Motors' side)
local STOP_NB = tonumber(process.env.STOP_NB) or -710 -- the Loop's northbound stop line (its south edge)
local STOP_CW = tonumber(process.env.STOP_CW) or 547 -- Commerce Way's eastbound stop line (its west edge)

local function walk(v: sim.Vehicle, poses: { sim.State }, f: (number, number) -> ())
	for _, pose in poses do
		for _, poly in sim.bodies(v, pose) do
			for k = 1, #poly do
				local p, q = poly[k], poly[k % #poly + 1]
				local n = max(1, math.ceil(sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2) / 0.5))
				for s = 0, n do
					f(p[1] + (q[1] - p[1]) * s / n, p[2] + (q[2] - p[2]) * s / n)
				end
			end
		end
	end
end

-- An S-curve that moves a vehicle sideways by `shift` (positive: to its right) at steering `deg`,
-- found by bisection on the arcs' length; nil if it can't.
local sCache: { [string]: any } = {}
local function sCurve(v: sim.Vehicle, shift: number, deg: number): { any }?
	local key = string.format("%s %.2f %d", v.key, shift, deg)
	if sCache[key] ~= nil then return sCache[key] or nil end
	if abs(shift) < 0.05 then return {} end
	local sgn = if shift > 0 then 1 else -1
	local function lateral(len: number): number
		local p = sim.run(v, sim.pose(0, 0, 0), { { d = len, steer = sgn * deg }, { d = len, steer = -sgn * deg } }, len)
		return abs(p[#p].z)
	end
	local lo, hi = 0.1, 60
	if lateral(hi) < abs(shift) then sCache[key] = false return nil end
	for _ = 1, 30 do
		local mid = (lo + hi) / 2
		if lateral(mid) < abs(shift) then lo = mid else hi = mid end
	end
	local out = { { d = hi, steer = sgn * deg }, { d = hi, steer = -sgn * deg } }
	sCache[key] = out
	return out
end


-- (a) right turn into the Loop southbound, round the rounded corner; `obs`: cars waiting
local function rightIn(vkey: string, obs: { any })
	local v = V[vkey]
	local allowed = {
		R(300, 572, MID, -754), -- Commerce Way's eastbound half, its bike lane included
		R(572, 594, -786, -754), -- the junction
		R(572, 594, -754, -560), -- the Loop, both lanes (the northbound lane's use is measured)
		S.fillet(572, -754, -1, 1, RADIUS), -- the corner rounded
	}
	local best, n = nil, 0
	for _, plan in S.plans(90) do
		local prog = S.turn(v, "R", plan)
		local probe = sim.run(v, sim.pose(0, 0, 0), prog, 1)
		local e = probe[#probe]
		for _, tx in { 577.5, 580, 582.5, 585, 587.5 } do
			for _, z0 in { -765.2, -763.7, -762, -760.5 } do
				for _, deg in { 6, 10, 16 } do
					local back = sCurve(v, tx - 577.5, deg) -- heading south, its right is west
					local d0 = tx - 450 - e.x
					if back and d0 >= 0 then
						local run = { { d = d0 + 1e-4 } }
						for _, a in prog do table.insert(run, a) end
						for _, a in back do table.insert(run, a) end
						table.insert(run, { d = 40 })
						local poses = sim.run(v, sim.pose(450, z0, 0), run, 1)
						local c, _, out = S.check(v, poses, obs, allowed, nil)
						if out == 0 and c >= 1.5 then
							n += 1
							local nb, ramp, land = -math.huge, math.huge, math.huge
							walk(v, poses, function(x, z)
								if x > 584.5 and z > -754 then nb = max(nb, z) end
								ramp = min(ramp, S.dist(x, z, RAMP_W))
								land = min(land, S.dist(x, z, RAMP_E))
							end)
							if not best or nb < best.nb or (nb == best.nb and c > best.c) then
								best = { nb = nb, ramp = ramp, land = land, c = c }
							end
						end
					end
				end
			end
		end
	end
	return best, n
end

-- (b) left turn onto Commerce Way westbound; `obs`: cars waiting
local function leftOut(vkey: string, obs: { any })
	local v = V[vkey]
	local allowed = {
		R(583, 594, -754, -560), -- the Loop's northbound lane
		R(572, 594, -786, -754), -- the junction
		R(300, 572, -786, -754), -- Commerce Way, both halves (the eastbound half's use is measured)
		R(572, 583, -754, -700), -- the southbound lane's mouth: cars leave the junction there, none wait
		S.fillet(572, -754, -1, 1, RADIUS), -- the corner rounded
	}
	local best, n = nil, 0
	for _, plan in S.plans(90) do
		local prog = S.turn(v, "L", plan)
		local probe = sim.run(v, sim.pose(0, 0, -90), prog, 1)
		local e = probe[#probe]
		for _, tz in { -778, -776, -774, -772 } do
			for lat = -1.5, 1.5, 0.75 do
				local z0 = -640
				local d0 = z0 + e.z - tz
				if d0 >= 0 then
					local run = { { d = d0 + 1e-4 } }
					for _, a in prog do table.insert(run, a) end
					local back = sCurve(v, tz - (-777), 10) -- heading west, its right is north
					if back then
						for _, a in back do table.insert(run, a) end
						table.insert(run, { d = 40 })
						local poses = sim.run(v, sim.pose(588.5 + lat, z0, -90), run, 1)
						local c, _, out = S.check(v, poses, obs, allowed, nil)
						if out == 0 and c >= 1.5 then
							n += 1
							local eb, sb, ramp, land = math.huge, 0, math.huge, math.huge
							walk(v, poses, function(x, z)
								if x < 572 and z > MID + 1.5 then eb = min(eb, x) end
								if x < 583 and z > -754 then sb = max(sb, 583 - x) end
								ramp = min(ramp, S.dist(x, z, RAMP_W))
								land = min(land, S.dist(x, z, RAMP_E))
							end)
							if not best or eb > best.eb or (eb == best.eb and sb < best.sb) then
								best = { eb = eb, sb = sb, ramp = ramp, land = land, c = c }
							end
						end
					end
				end
			end
		end
	end
	return best, n
end

-- the cars waiting at the two stop lines (16 × 6.5, their fronts 1 behind the line)
local CAR_NB = R(588.5 - 3.25, 588.5 + 3.25, STOP_NB + 1, STOP_NB + 17)
local CAR_CW = R(STOP_CW - 17, STOP_CW - 1, -764 - 3.25, -764 + 3.25)

print(string.format("The Commerce Way corner at radius %d; the crossing at z %d..%d; the Loop's northbound stop line at z %.1f, Commerce Way's eastbound one at x %.1f", RADIUS, XING.z0, XING.z1, STOP_NB, STOP_CW))
for _, vkey in { "box", "tow", "pup", "van" } do
	local v = V[vkey]
	local a, na = rightIn(vkey, {})
	if not a then
		print(string.format("  %-34s right into the Loop: does NOT fit round the corner", v.name))
	else
		local a2 = rightIn(vkey, { CAR_NB })
		print(string.format("  %-34s right into the Loop: %d ways fit; the best %s; %.1f from the west curb ramp, %.1f from the east one; with a car at the northbound stop line: %s",
			v.name, na,
			if a.nb == -math.huge then "stays out of the northbound lane" else string.format("uses the northbound lane to z %.1f (a stop line no nearer than z %.1f)", a.nb, a.nb + 1.5),
			a.ramp, a.land,
			if a2 then string.format("fits, %.1f clear", a2.c) else "does NOT fit"))
	end
	local b, nb = leftOut(vkey, {})
	if not b then
		print(string.format("  %-34s left onto Commerce Way: does NOT fit", v.name))
	else
		local b2 = leftOut(vkey, { CAR_CW })
		print(string.format("  %-34s left onto Commerce Way: %d ways fit; the best %s, %s; %.1f from the west curb ramp, %.1f from the east one; with a car at Commerce Way's stop line: %s",
			v.name, nb,
			if b.eb == math.huge then "stays out of the eastbound lane" else string.format("uses the eastbound lane from x %.1f (a stop line no further east than x %.1f)", b.eb, b.eb - 1.5),
			if b.sb < 0.05 then "keeps to its side of the centre line" else string.format("its rear crosses the centre line by %.1f at the junction's mouth", b.sb),
			b.ramp, b.land,
			if b2 then string.format("fits, %.1f clear", b2.c) else "does NOT fit"))
	end
end
