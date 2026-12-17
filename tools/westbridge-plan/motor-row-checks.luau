--!strict
-- (FOR APPROVAL, Milestone 12.4) Motor Row: can the trucks use the Westbridge Travel Center as drawn?
-- Runs every truck movement in motor-row-moves.luau for the 53-ft highway rig (WB-67), the 48-ft rig
-- (WB-62), the academy's day cab and pup, and the box truck, and prints the results (about 11 minutes).
-- Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/motor-row-checks
local sim = require("./truck-sim")
local P = require("./motor-row-plan")
local M = require("./motor-row-moves")
local V = sim.vehicles
local R = P.R

local gate = R(300, 600, -456, -451) -- Gateway's north sidewalk
local exitWalk = R(567, 572, -754, -456) -- Loop East's new west sidewalk
local g0, g1, e0, e1
print("Westbridge Travel Center: the truck lanes (14 wide, 84 long), x " .. P.LANES[1].x0 .. ".." .. P.LANES[#P.LANES].x1)
for _, vkey in { "wb67", "wb62", "pup", "box" } do
	print(V[vkey].name .. ":")
	for _, lane in P.LANES do
		local tag = string.format("%s lane %d (x %.0f)", if lane.kind == "park" then "parking" else "diesel", lane.n, lane.x)
		local a = M.gateIn(vkey, lane, "connector")
		local b = M.gateIn(vkey, lane, "town")
		local o = M.laneOut(vkey, lane)
		M.results[vkey .. tag] = { inC = a, inT = b, out = o, lane = lane }
		if a then g0, g1 = M.crossing(vkey, a.poses, gate, true, g0, g1) end
		if b then g0, g1 = M.crossing(vkey, b.poses, gate, true, g0, g1) end
		if o then e0, e1 = M.crossing(vkey, o.poses, exitWalk, false, e0, e1) end
		print(string.format("  %-26s in from the connector: %s | in from town: %s | out to Loop East: %s", tag,
			if a then string.format("fits, %.1f clear, swept x %.0f..%.0f", a.c, a.x0, a.x1) else "NO",
			if b then string.format("fits, %.1f clear, swept x %.0f..%.0f", b.c, b.x0, b.x1) else "NO",
			if o then string.format("fits, %.1f clear (%s), swept to z %.0f, x %.0f", o.c, o.what, o.z0, o.x1) else "NO"))
	end
end
print(string.format("The trucks cross Gateway Drive's sidewalk at x %.1f..%.1f (the truck entrance, as drawn x %d..%d)", g0, g1, P.TRUCK_GATE.x0, P.TRUCK_GATE.x1))
print(string.format("and Loop East's west sidewalk at z %.1f..%.1f (the truck exit, as drawn z %d..%d)", e0, e1, P.EXIT_GATE.z0, P.EXIT_GATE.z1))
print("The junction (Gateway Drive, Loop East, the connector): the corner radius each turn needs")
local function say(r) return if r then (if r == 0 then "square corner" else "radius " .. r) else "doesn't fit" end
for _, vkey in { "wb67", "wb62", "pup", "box" } do
	local rc = M.radius(vkey, "connector")
	local swing = ""
	if not rc then
		rc = M.radius(vkey, "connector", M.RIG_SWING)
		swing = string.format(" (swinging across Loop East's other lane for %d before the junction)", M.RIG_SWING)
	end
	local rg = M.radius(vkey, "gateway")
	M.results["corner_connector_" .. vkey] = rc
	M.results["corner_gateway_" .. vkey] = rg
	print(string.format("  %-40s left onto the connector: %s%s; right onto Gateway Drive: %s", V[vkey].name, say(rc), swing, say(rg)))
end
