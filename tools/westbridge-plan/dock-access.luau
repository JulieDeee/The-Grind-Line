--!strict
-- (FOR PLANNING) Can a tractor-trailer (and a box truck) back into Commerce Park's docks? The academy's
-- Class A vehicle is a day cab with a 28-ft pup ("pup", since 2026-12-16); the 33-ft city trailer
-- ("city") and the 53-ft highway rig ("wb67") are shown for comparison.
-- Each dock is checked in its own frame: the dock face on z = 0, a docked truck pointing +z with its
-- rear 1.6 off the face (the bumpers), neighbours docked beside it. A back-in is checked by driving
-- it in reverse: pulling straight out, then a 90-degree turn at 55-100% of full lock. The result is
-- how far the truck's path reaches from the dock face, which is the paving it needs in front.
-- Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/dock-access
local sim = require("./truck-sim")
local V = sim.vehicles
type Rect = { x0: number, x1: number, z0: number, z1: number, name: string }
local function R(x0, x1, z0, z1, name): Rect return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, name = name } end
local BUMP = 1.6

local function arc(v: any, dir: string, deg: number, frac: number): any
	local k = frac * math.tan(v.steer) / v.wb
	return { d = math.rad(deg) / k, steer = (if dir == "L" then -1 else 1) * math.deg(math.atan(k * v.wb)) }
end
local function dockedRect(key: string, x: number, name: string): Rect
	local v = V[key]
	return R(x - v.w / 2, x + v.w / 2, 0, BUMP + v.length, name)
end

-- Returns the least depth in front of the face that a back-in needs, and the clearance on that path.
local function need(vkey: string, x: number, obstacles: { Rect }, wallsTo: number?): (number?, number?)
	local v = V[vkey]
	local allowed = { R(-1000, 1000, 0, 1000, "paving") }
	local bestDepth, bestC
	for _, frac in { 1, 0.85, 0.7, 0.55 } do
		for a = 0, 90, 2 do
			local start = sim.poseFromRear(v, x, BUMP, 90)
			local poses = sim.run(v, start, { { d = a + 1e-4 }, arc(v, "L", 90, frac), { d = 6 } }, 1)
			local c, _, out = sim.check(v, poses, obstacles, allowed, 1.5)
			if out == 0 and c >= 1.5 then
				local _, _, _, z1 = sim.extent(v, poses)
				if not bestDepth or z1 < bestDepth then bestDepth, bestC = z1, c end
			end
		end
	end
	return bestDepth, bestC
end

local out = {}
print("Paving needed in front of a dock face to back in (sight side, both neighbours docked)")
-- Commerce Park's Service Road docks: doors 13 apart (WB Produce, Keystone, Star Laundry, Brightwater)
for _, vkey in { "box", "pup", "city", "wb67" } do
	for _, nkey in { "box", "pup" } do
		local obs = { dockedRect(nkey, -13, "the truck at the next dock"), dockedRect(nkey, 13, "the truck at the next dock") }
		local d = need(vkey, 0, obs)
		out[vkey .. "_13_" .. nkey] = d
		print(string.format("  docks 13 apart, %-32s with %-10s beside it: %s", V[vkey].name, if nkey == "box" then "box trucks" else "pups", if d then string.format("%.0f", d) else "can't"))
	end
end
-- Doors 14 apart with no neighbours (the most a dock can be eased), for site 10 and a freight terminal
for _, vkey in { "box", "pup", "city", "wb67" } do
	local d = need(vkey, 0, {})
	out[vkey .. "_free"] = d
	print(string.format("  a dock with no neighbours, %-32s: %s", V[vkey].name, if d then string.format("%.0f", d) else "can't"))
end
-- Sawyer's truck well: 28 wide between walls, 40 deep, doors 7 either side of its middle
print("Sawyer's truck well (28 wide, walled for 40 from the dock face)")
for _, vkey in { "box", "pup", "city" } do
	for di, x in { 7, -7 } do
		local walls = { R(-14 - 1, -14, 0, 40, "the well's wall"), R(14, 14 + 1, 0, 40, "the well's wall") }
		local obs = { walls[1], walls[2], dockedRect("box", -x, "a box truck at the other dock") }
		local d = need(vkey, x, obs)
		out[string.format("sawyer%d_%s", di, vkey)] = d
		print(string.format("  dock %d, %-32s (the other dock taken by a box truck): %s", di, V[vkey].name, if d then string.format("%.0f", d) else "can't"))
	end
end
print("Docked, how far a truck reaches from the dock face (bumpers included):")
for _, vkey in { "van", "box", "pup", "city", "wb67" } do
	print(string.format("  %-32s %.1f", V[vkey].name, BUMP + V[vkey].length))
end
return out
