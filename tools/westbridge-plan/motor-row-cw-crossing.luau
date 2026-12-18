--!strict
-- (Milestone 12.4) The crossing over the Loop's east side at Commerce Way (approved 2026-12-17):
-- in line with Commerce Way's south sidewalk (z -754 to -749), as the academy's crossing over the
-- Loop's north leg is in line with Commerce Way's north sidewalk. Town trucks (box truck, day cab and
-- pup, the flatbed tow truck; highway rigs never come this far) turning at the junction, checked
-- against:
--   - the corner at (572, -754): square, with the crossing's curb ramp at its foot (the corner's
--     sidewalk, x 567 to 572)
--   - the crossing's east landing (x 594 to 599)
--   - cars waiting at the Loop's northbound stop line, moved back behind the crossing
--   - cars on Commerce Way's eastbound lane (it has no stop line at the Loop)
-- (a) Right from Commerce Way (eastbound) into the Loop southbound: a truck may swing out across
--     the northbound lane and pull back into its own lane (an S of steady steering) before driving
--     on. Reported: how far south it still uses the northbound lane (more than 1.5 into it, as a
--     waiting car keeps that much off the line), so where the northbound stop line can go.
--     If a truck can't make it round the square corner, (c) the corner rounding it would need: the
--     smallest kerb radius, in steps of 5, it fits round (a proposal only: the corner is square).
-- (b) Left from the Loop (northbound) onto Commerce Way westbound. Reported: how far west it uses
--     Commerce Way's eastbound lane (more than 1.5 into it), and how far its rear swings over the
--     centre line into the southbound lane's mouth (where cars leave the junction; none wait there).
-- Every way of steering is tried (motor-row-sim.luau's plans, the start across the lane, the end of
-- the turn across both lanes, three S-curves); of the ways that keep to the road, the one using the
-- least of the other lane is reported, with how near it comes to the curb ramp and the landing.
-- Run: lune run tools/westbridge-plan/motor-row-cw-crossing (SIM_MODELS=1 for the game's own
-- trucks). Planning only: nothing in the game reads this.
local sim = require("./truck-sim")
local S = require("./motor-row-sim")
local V = sim.vehicles
local max, min, sqrt, abs = math.max, math.min, math.sqrt, math.abs

-- the flatbed tow truck: the vehicle library's target (30 × 8.5, wheelbase 19, turning 36)
local tow: any = { key = "tow", name = "Flatbed tow truck", w = 8.5, fo = 4, wb = 19, ro = 7, ctr = 36 }
tow.steer = math.asin(tow.wb / tow.ctr)
tow.length = tow.fo + tow.wb + tow.ro
V.tow = tow

local function R(x0: number, x1: number, z0: number, z1: number)
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end
local MID = -770.0 -- the middle of Commerce Way's double centre line
local RAMP_W = R(567, 572, -754, -749) -- the corner's sidewalk with the west curb ramp
local RAMP_E = R(594, 599, -754, -749) -- the east landing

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

-- (a) right turn into the Loop southbound
local function rightIn(vkey: string, r: number?)
	local v = V[vkey]
	local allowed = {
		R(300, 572, MID, -754), -- Commerce Way's eastbound half, its bike lane included
		R(572, 594, -786, -754), -- the junction
		R(572, 594, -754, -560), -- the Loop, both lanes (the northbound lane's use is measured)
		if r and r > 0 then S.fillet(572, -754, -1, 1, r) else nil, -- the corner rounded (radius r), if asked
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
						local _, _, out = S.check(v, poses, {}, allowed, nil)
						if out == 0 then
							n += 1
							local nb, ramp, land = -math.huge, math.huge, math.huge
							walk(v, poses, function(x, z)
								if x > 584.5 and z > -754 then nb = max(nb, z) end
								ramp = min(ramp, S.dist(x, z, RAMP_W))
								land = min(land, S.dist(x, z, RAMP_E))
							end)
							if not best or nb < best.nb or (nb == best.nb and ramp > best.ramp) then
								best = { nb = nb, ramp = ramp, land = land }
							end
						end
					end
				end
			end
			if best and best.nb == -math.huge then break end
		end
	end
	return best, n
end

-- (b) left turn onto Commerce Way westbound
local function leftOut(vkey: string)
	local v = V[vkey]
	local allowed = {
		R(583, 594, -754, -560), -- the Loop's northbound lane
		R(572, 594, -786, -754), -- the junction
		R(300, 572, -786, -754), -- Commerce Way, both halves (the eastbound half's use is measured)
		R(572, 583, -754, -700), -- the southbound lane's mouth: cars leave the junction there, none wait (its use is measured)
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
						local _, _, out = S.check(v, poses, {}, allowed, nil)
						if out == 0 then
							n += 1
							local eb, sb, ramp, land = math.huge, 0, math.huge, math.huge
							walk(v, poses, function(x, z)
								if x < 572 and z > MID + 1.5 then eb = min(eb, x) end
								if x < 583 and z > -754 then sb = max(sb, 583 - x) end
								ramp = min(ramp, S.dist(x, z, RAMP_W))
								land = min(land, S.dist(x, z, RAMP_E))
							end)
							if not best or sb < best.sb or (sb == best.sb and (eb > best.eb or (eb == best.eb and ramp > best.ramp))) then
								best = { eb = eb, sb = sb, ramp = ramp, land = land }
							end
						end
					end
				end
			end
		end
	end
	return best, n
end

print(if require("@lune/process").env.SIM_MODELS == "1" then "Vehicles as built in Grind Line Test" else "Vehicles at their planning sizes")
for _, vkey in { "box", "pup", "tow", "van" } do
	local a, na = rightIn(vkey)
	local r = 0
	if not a then
		-- (c) the corner rounding it would need (the kerb's radius round the corner, in steps of 5)
		print(string.format("  %-4s right into the Loop: does NOT fit round the square corner", vkey))
		for _, rr in { 10, 15, 20, 25, 30, 35 } do
			a, na = rightIn(vkey, rr)
			if a then r = rr break end
		end
	end
	if not a then
		print(string.format("  %-4s right into the Loop: does NOT fit even with the corner rounded to 35", vkey))
	else
		print(string.format("  %-4s right into the Loop%s: %d ways fit; the best %s; %.1f from the west curb ramp, %.1f from the east landing",
			vkey, if r > 0 then string.format(" with the corner rounded to %d", r) else "", na,
			if a.nb == -math.huge then "stays out of the northbound lane" else string.format("uses the northbound lane to z %.1f, so its stop line no nearer than z %.1f", a.nb, a.nb + 1.5),
			a.ramp, a.land))
	end
	local b, nb = leftOut(vkey)
	if not b then
		print(string.format("  %-4s left onto Commerce Way: does NOT fit", vkey))
	else
		print(string.format("  %-4s left onto Commerce Way: %d ways fit; the best %s, %s; %.1f from the west curb ramp, %.1f from the east landing",
			vkey, nb, if b.eb == math.huge then "stays out of the eastbound lane" else string.format("uses the eastbound lane from x %.1f", b.eb),
			if b.sb < 0.05 then "keeps to its side of the centre line" else string.format("its rear crosses the centre line by %.1f at the junction's mouth", b.sb),
			b.ramp, b.land))
	end
end
