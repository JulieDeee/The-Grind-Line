--!strict
-- (Milestone 12.4) Motor Row's street works as built (tools/westbridge-build/MotorRow.luau, section
-- Streets): the right turn from the Loop onto Gateway Drive rerun against the Travel Center's corner
-- as it now stands.
--   - the cars' kerb at radius 20 round (552, -471); the mountable truck apron out to radius 40
--     round (532, -491); the sidewalk behind it (radius 35 to 40)
--   - Gateway Drive's eastbound stop line at x 518 (vehicles waiting there keep 3 short of it)
--   - the crossing over the Loop at z -497 to -491, its west curb ramp at x 569.5 to 572
-- Every way of steering through the turn (motor-row-moves.luau's junction search) is tried; of
-- those that keep to the road (and the apron, for trucks), the one that keeps furthest from the
-- sidewalk is reported, as a careful driver would take it: how close it comes to the sidewalk and
-- to the crossing's curb ramp, and how far onto the apron it runs, with which body.
-- Run: lune run tools/westbridge-plan/motor-row-streets-check (SIM_MODELS=1 for the vehicles as
-- built in Grind Line Test). Planning only: nothing in the game reads this.
local sim = require("./truck-sim")
local S = require("./motor-row-sim")
local V = sim.vehicles
local sqrt, max, min = math.sqrt, math.max, math.min

local KERB_C, KERB_R = { 552, -471 }, 20 -- the cars' kerb
local APRON_C, APRON_R = { 532, -491 }, 40 -- the apron's outer edge (the sidewalk's road edge)
local STOP_EB = 518
local RAMP = { x0 = 567, x1 = 572, z0 = -497, z1 = -491 } -- the crossing's west curb ramp and its walk
local function R(x0: number, x1: number, z0: number, z1: number)
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end

-- u and v measure into the lot from the two kerb lines (x 572 and z -451).
-- How far a point is past the cars' kerb onto the apron (0 on the road).
local function onApron(x: number, z: number): number
	local u, v = 572 - x, -451 - z
	if u <= 0 or v <= 0 then return 0 end
	local d = math.huge
	if u <= KERB_R and v <= KERB_R then
		local dc = sqrt((x - KERB_C[1]) ^ 2 + (z - KERB_C[2]) ^ 2)
		if dc >= KERB_R then return 0 end -- the corner's asphalt
		d = KERB_R - dc
	end
	return min(u, v, d)
end
-- How far a point at the corner is from the sidewalk behind the apron (negative: on it).
local function toWalk(x: number, z: number): number
	local u, v = 572 - x, -451 - z
	if u < 0 or v < 0 or u > APRON_R or v > APRON_R then return math.huge end
	return sqrt((x - APRON_C[1]) ^ 2 + (z - APRON_C[2]) ^ 2) - APRON_R
end

-- Walks round every body of every pose: the deepest onto the apron (per body), the nearest the
-- sidewalk at the corner, the nearest the crossing's curb ramp.
local function measure(v: sim.Vehicle, poses: { sim.State })
	local deep, walk, ramp = { 0, 0 }, math.huge, math.huge
	for _, pose in poses do
		for i, poly in sim.bodies(v, pose) do
			for k = 1, #poly do
				local p, q = poly[k], poly[k % #poly + 1]
				local n = max(1, math.ceil(sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2) / 0.5))
				for s = 0, n do
					local x, z = p[1] + (q[1] - p[1]) * s / n, p[2] + (q[2] - p[2]) * s / n
					deep[i] = max(deep[i], onApron(x, z))
					walk = min(walk, toWalk(x, z))
					ramp = min(ramp, S.dist(x, z, RAMP))
				end
			end
		end
	end
	return deep, walk, ramp
end

-- The right turn from the Loop's southbound lane onto Gateway Drive (as motor-row-moves.luau's
-- junction search): paving allowed is the Loop's southbound lane, the junction's mouth (the Loop's
-- northbound lane within 19 of Gateway Drive), Gateway Drive's westbound half, its eastbound half
-- east of `limit`, and the corner out to radius `r`.
local function best(vkey: string, r: number, limit: number)
	local v = V[vkey]
	local allowed = {
		R(572, 583, -760, -451),
		R(572, 594, -451 - 19, -451),
		R(360, 594, -451, -435),
		R(limit, 594, -435, -419),
		S.fillet(572, -451, -1, -1, r),
	}
	local found, n, tried = nil, 0, 0
	for _, plan in S.plans(90) do
		local prog = S.turn(v, "R", plan)
		local probe = sim.run(v, sim.pose(0, 0, 90), prog, 1)
		local dz = probe[#probe].z
		for _, tz in { -445, -443, -441, -439, -437 } do
			for lat = -1.5, 1.5, 0.75 do
				local d0 = tz - dz - (-560)
				if d0 >= 0 then
					tried += 1
					local run = { { d = d0 + 1e-4 } }
					for _, a in prog do table.insert(run, a) end
					table.insert(run, { d = 40 })
					local poses = sim.run(v, sim.pose(577.5 + lat, -560, 90), run, 1)
					local _, _, out = S.check(v, poses, {}, allowed, nil)
					if out == 0 then
						n += 1
						local deep, walk, ramp = measure(v, poses)
						if not found or walk > found.walk then
							found = { deep = deep, walk = walk, ramp = ramp }
						end
					end
				end
			end
		end
	end
	return found, n, tried
end

print(if require("@lune/process").env.SIM_MODELS == "1" then "Vehicles as built in Grind Line Test" else "Vehicles at their planning sizes")
for _, case in { { "box", APRON_R, STOP_EB + 3 }, { "pup", APRON_R, STOP_EB + 3 }, { "van", KERB_R, 568 } } do
	local vkey = case[1] :: string
	local f, n, tried = best(vkey, case[2] :: number, case[3] :: number)
	local what = if vkey == "van" then "at the cars' kerb (no apron), in its own half of Gateway Drive" else "with the apron, the eastbound lane from x 521"
	if not f then
		print(string.format("  %-4s %s: does NOT fit (0 of %d ways)", vkey, what, tried))
	else
		local onto = if V[vkey].wb2 then string.format("cab %.1f, trailer %.1f", f.deep[1], f.deep[2]) else string.format("body %.1f", f.deep[1])
		print(string.format("  %-4s %s: %d of %d ways fit; the best keeps %.1f from the sidewalk and %.1f from the crossing's curb ramp; onto the apron: %s",
			vkey, what, n, tried, f.walk, f.ramp, onto))
	end
end
