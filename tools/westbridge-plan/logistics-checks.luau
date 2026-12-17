--!strict
-- (FOR PLANNING, Milestone 12.3f) Site 10, the logistics hub (concept, not built): can the trucks and
-- vans use the layout? Checked with truck-sim (world studs, x east, z south; heading 0 east, 90 south).
--   lune run tools/westbridge-plan/logistics-checks            (the planning sizes, on the safe side)
--   SIM_MODELS=1 lune run tools/westbridge-plan/logistics-checks   (the vehicles as built)
-- 1. Every dock on the hub's west face, a back-in from the truck court with trucks docked either side:
--    driven out in reverse (pull straight out, then a 90-degree turn at 55-100% of full lock), and it
--    must stay on the court: off the Service Road's north arm, off the courier lane across the court's
--    north end and behind the planted strip along Commerce Way's sidewalk.
-- 2. The courier loop for vans and cars: in from Commerce Way at the south-east, north up the courier
--    lane past the load-out doors, west along the rear lane, across the court's north end and out by
--    the north arm.
-- Planning only: nothing in the game reads this.
local sim = require("./truck-sim")
local V = sim.vehicles
type Rect = sim.Rect
local function R(x0: number, x1: number, z0: number, z1: number, name: string): Rect
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, name = name }
end

-- The plan (world studs; north is -z) -------------------------------------------------------------
local P = require("./logistics-plan")
local BUMP = 1.6

local function arc(v: any, dir: string, deg: number, frac: number): any
	local k = frac * math.tan(v.steer) / v.wb
	return { d = math.rad(deg) / k, steer = (if dir == "L" then -1 else 1) * math.deg(math.atan(k * v.wb)) }
end
local function docked(vkey: string, z: number, name: string): Rect
	local v = V[vkey]
	return R(P.FACE - BUMP - v.length, P.FACE, z - v.w / 2, z + v.w / 2, name)
end

-- The least-reaching back-in into the dock at z (side "L" = sight side, the truck set up heading
-- south-west to south; "R" = blind side, set up heading north-west to north), with the truck set up
-- at 45 to 90 degrees to the dock. Returns the extent and the clearance, or nil.
local function backIn(vkey: string, z: number, side: string, obstacles: { Rect }, allowed: { Rect })
	local v = V[vkey]
	local best
	for _, ang in { 90, 75, 60, 45 } do
	for _, frac in { 1, 0.85, 0.7, 0.55 } do
		for a = 0, 60, 2 do
			local start = sim.poseFromRear(v, P.FACE - BUMP, z, 180)
			local poses = sim.run(v, start, { { d = a + 1e-4 }, arc(v, side, ang, frac), { d = 2 } }, 1)
			local c, what, out = sim.check(v, poses, obstacles, allowed, 1.5)
			if out == 0 and c >= 1.5 then
				local x0, x1, z0, z1 = sim.extent(v, poses)
				-- the least westward reach wins (the court's depth is what's reserved)
				if not best or x0 > best.x0 then
					best = { x0 = x0, x1 = x1, z0 = z0, z1 = z1, c = c, what = what, a = a, frac = frac, ang = ang, poses = poses }
				end
			end
		end
	end
	end
	return best
end

print(string.format("Site 10's truck court: x %d..%d (%.0f from the dock face to the arm), z %d..%d", P.COURT.x0, P.FACE, P.FACE - P.COURT.x0, P.COURT.z0, P.COURT.z1))
local allowed = { R(P.COURT.x0, P.FACE, P.COURT.z0, P.COURT.z1, "the court") }
local results = {}
for _, vkey in { "box", "pup" } do
	print(string.format("%s, every neighbour docked with the same truck:", V[vkey].name))
	for i, d in P.DOCKS do
		local obs = { R(P.FACE, P.FACE + 80, -900, -780, "the hub") }
		for j, e in P.DOCKS do
			if j ~= i then table.insert(obs, docked(vkey, e.z, "the truck at dock " .. e.n)) end
		end
		local line = string.format("  dock %s (z %.0f):", d.n, d.z)
		for _, side in { "L", "R" } do
			local b = backIn(vkey, d.z, side, obs, allowed)
			results[vkey .. d.n .. side] = b
			if b then
				line ..= string.format("  %s side fits set up at %d deg, reaches x %.0f (%.0f from the face), z %.0f..%.0f, %.1f clear;", if side == "L" then "sight" else "blind", b.ang, b.x0, P.FACE - b.x0, b.z0, b.z1, b.c)
			else
				line ..= string.format("  %s side doesn't fit on the court;", if side == "L" then "sight" else "blind")
			end
		end
		print(line)
	end
end
print("Docked, a truck reaches from the dock face:")
for _, vkey in { "van", "box", "pup" } do
	print(string.format("  %-28s %.1f (to x %.1f)", V[vkey].name, BUMP + V[vkey].length, P.FACE - BUMP - V[vkey].length))
end

-- 2. The courier loop -----------------------------------------------------------------------------
-- Driven forward: in at the south-east entrance heading north, up the courier lane, round the hub's
-- north-east corner into the rear lane (heading west), along it, and over the court's north end to
-- the arm's turning circle.
local loopAllowed = {
	R(P.LANE.x0, P.LANE.x1, P.REAR.z0, P.SITE.z1 + 2, "the courier lane and the entrance"),
	R(P.COURT.x0 - 24, P.LANE.x1, P.REAR.z0, P.REAR.z1, "the rear lane and the court's north end"),
	R(P.COURT.x0 - 24, P.COURT.x0, -880, -786, "the north arm"),
}
local loopObs = {
	R(P.HUB.x0, P.HUB.x1, P.HUB.z0, P.HUB.z1, "the hub"),
}
for _, vkey in { "van" } do
	local v = V[vkey]
	local best
	for _, frac in { 1, 0.85, 0.7 } do
		-- start in the entrance, heading north (270) on the lane's middle
		local mid = (P.LANE.x0 + P.LANE.x1) / 2
		for _, lx in { mid, mid + 2, mid + 4 } do
		local start = sim.pose(lx, P.HUB.z1, 270)
		for run1 = 0, 70, 2 do
			local poses = sim.run(v, start, { { d = run1 }, arc(v, "L", 90, frac), { d = 40 } }, 1)
			local c, what, out = sim.check(v, poses, loopObs, loopAllowed, 1)
			if out == 0 and c >= 1 and (not best or c > best.c) then
				best = { c = c, what = what, frac = frac }
			end
		end
		end
	end
	if best then
		print(string.format("Courier loop, %s: turns from the courier lane into the rear lane, %.1f clear of %s", v.name, best.c, best.what))
	else
		print(string.format("Courier loop, %s: can't turn from the courier lane into the rear lane", v.name))
	end
end
return results
