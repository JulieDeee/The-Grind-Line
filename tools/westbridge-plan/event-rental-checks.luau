--!nocheck
-- (Milestone 12.3f, before construction) Lakeside Event Rentals, site 8: can each vehicle reach its
-- door? Checks the approved plan (pictures 18-19) with the academy's truck simulator (truck-sim,
-- used as it is): box trucks backing onto docks 1-3 in the truck well, vans backing to the
-- ground-level van door, with and without the neighbouring docks in use.
-- A back-in is checked by driving out of the dock (the model is reversible): straight out, then a
-- 90-degree turn at 55-100% of full lock, then straight on. Turning right on the way out (to face
-- north) is the same path as a northbound truck backing in, and left (south) a southbound one.
-- The paving each body may cover: the Service Road, site 8's apron (the well's side walls are
-- obstacles) and, where said, the Copper Spoon's free 18 in front of its van court. Planning only.
--   lune run tools/westbridge-plan/event-rental-checks

local sim = require("./truck-sim")
local process = require("@lune/process")
local asin, rad, deg, atan, tan = math.asin, math.rad, math.deg, math.atan, math.tan

local function R(x0, x1, z0, z1, name) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, name = name } end
local function vehicle(v)
	v.steer = asin(v.wb / v.ctr)
	v.length = v.fo + v.wb + v.ro
	return v
end
-- Lakeside's own 24-long box truck and a 30-long one (Sawyer's checks' sizes); turning centrelines
-- set wide (on the safe side) like the simulator's AASHTO trucks. The game's 35-long box truck, the
-- van and the academy's pup are the simulator's own.
local VEH = {
	box24 = vehicle({ key = "box24", name = "24-long box truck (Lakeside's)", w = 9.5, fo = 3.5, wb = 14, ro = 6.5, ctr = 30 }),
	box30 = vehicle({ key = "box30", name = "30-long box truck", w = 9.5, fo = 3.5, wb = 18, ro = 8.5, ctr = 34 }),
	box = sim.vehicles.box,
	van = sim.vehicles.van,
	pup = sim.vehicles.pup,
}

-- The plan (world studs; north is -z) ----------------------------------------------------------
local FACE = -348 -- the warehouse's west wall (dock and van door faces)
local BUMP = 1.6 -- a docked truck's rear off the face (the bumpers)
local VANGAP = 1.0 -- a van backed to the van door
local DOCKS = { { z = -671, name = "dock 1" }, { z = -685, name = "dock 2" }, { z = -699, name = "dock 3" } }
local VANDOOR = -718
-- the truck well: its side walls run x -388..-348, 7 out from docks 1 and 3's centres (as at Sawyer),
-- or with `wide` 9 out (2026-12-17: what the 35-long truck needs, below)
-- `built`: as built (2026-12-17): the north wall's inner face at -708 as drawn, the south wall's at -664
local wide = process.args[1] == "wide"
local built = process.args[1] == "built"
local WELL = if wide then { zN = -708, zS = -662, x0 = -388 } elseif built then { zN = -708, zS = -664, x0 = -388 } else { zN = -706, zS = -664, x0 = -388 }

local roadOnly = {
	R(-412, -388, -800, -560, "Service Road"),
	R(-388, -348, -749, -656, "site 8's apron"),
	R(-388, -348, -650, -600, "Brightwater's apron"),
}
local withCS = table.clone(roadOnly)
table.insert(withCS, R(-430, -412, -749, -656, "the Copper Spoon's free 18"))

local function obstacles(extra)
	local list = {
		R(-388, -348, WELL.zN - 0.2, WELL.zN, "the well's north wall"),
		R(-388, -348, WELL.zS, WELL.zS + 0.2, "the well's south wall"),
		R(-388, -348, -656, -650, "the Aprons island"),
		R(-386.5, -385.5, -653.5, -652.5, "the island's street lamp"),
		R(-430.5, -430, -740, -696, "the Copper Spoon's van court canopy"),
	}
	for _, r in extra or {} do table.insert(list, r) end
	return list
end
local function parked(v, z, name, gap) -- a vehicle standing at a door, as an obstacle
	return R(FACE - (gap or BUMP) - v.length, FACE - (gap or BUMP), z - v.w / 2, z + v.w / 2, name)
end

-- Every way out of a door: straight a studs, a 90-degree turn at frac of full lock, then 30 on.
local function tryAll(v, z, gap, obs, allowed)
	local best = { north = nil, south = nil }
	for _, dir in { "north", "south" } do
		for _, frac in { 1, 0.85, 0.7, 0.55 } do
			local k = frac * tan(v.steer) / v.wb
			local steerDeg = deg(atan(k * v.wb)) * (dir == "north" and 1 or -1)
			for a = 0, 60, 1 do
				local start = sim.poseFromRear(v, FACE - gap, z, 180)
				local poses = sim.run(v, start, { { d = a + 1e-4 }, { d = rad(90) / k, steer = steerDeg }, { d = 30 } }, 0.5)
				local c, what, out = sim.check(v, poses, obs, allowed, 0.5)
				if out == 0 then
					local b = best[dir]
					if not b or c > b.c then best[dir] = { c = c, what = what, a = a, frac = frac } end
				end
			end
		end
	end
	return best
end

local lines = {}
local function say(f, ...) table.insert(lines, string.format(f, ...)) end
local function verdict(b)
	if not b then return "does not fit" end
	local tag = b.c >= 1 and "clears" or (b.c >= 0.25 and "tight" or "only just")
	return string.format("%s, %.2f to spare (by %s; %d straight, then %d%% lock)", tag, b.c, b.what, b.a, math.floor(b.frac * 100 + 0.5))
end

local function report(title, v, z, gap, extra)
	for _, set in { { "road and own apron", roadOnly }, { "with the Copper Spoon's free 18", withCS } } do
		local b = tryAll(v, z, gap, obstacles(extra), set[2])
		say("  %-34s %-34s backing in northbound: %s", title, set[1], verdict(b.north))
		say("  %-34s %-34s backing in southbound: %s", "", "", verdict(b.south))
	end
end

say("Lakeside Event Rentals (site 8): vehicle checks on the approved plan (truck well z %d..%d)", WELL.zN, WELL.zS)
say("")
for _, key in { "box24", "box30", "box" } do
	local v = VEH[key]
	say("%s (%.1f long, %.1f wide)", v.name, v.length, v.w)
	for i, d in DOCKS do
		report(d.name .. ", neighbours empty", v, d.z, BUMP, nil)
		-- with Lakeside's own trucks on the other docks
		local extra = {}
		for j, e in DOCKS do
			if j ~= i then table.insert(extra, parked(VEH.box24, e.z, "a truck on " .. e.name)) end
		end
		report(d.name .. ", other docks in use", v, d.z, BUMP, extra)
	end
	say("")
end
local van = VEH.van
say("%s (%.1f long, %.1f wide), backed to the van door", van.name, van.length, van.w)
report("van door, docks empty", van, VANDOOR, VANGAP, nil)
report("van door, a 35-long truck on dock 3", van, VANDOOR, VANGAP, { parked(VEH.box, -699, "the truck on dock 3") })
say("")
local pup = VEH.pup
say("(For comparison) %s, %.1f long", pup.name, pup.length)
for _, d in DOCKS do
	local b = tryAll(pup, d.z, BUMP, obstacles(nil), withCS)
	say("  %-34s backing in northbound: %s", d.name, verdict(b.north))
	say("  %-34s backing in southbound: %s", "", verdict(b.south))
end
print(table.concat(lines, "\n"))
