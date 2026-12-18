--!strict
-- (2026-12-17) The sleeper tractor and 53-ft dry van as built (VehicleKit.luau) at the Westbridge Travel
-- Center: in from the connector and from town, and out to Loop East, at every truck lane, with WB-67
-- rigs parked in the lanes beside; then the junction's corners. Compare with motor-row-checks' WB-67
-- lines (the rig the Travel Center was drawn for). Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/sleeper-check
local sim = require("./truck-sim")
sim.vehicles.sleeper53 = sim.models.sleeper53
local P = require("./motor-row-plan")
local M = require("./motor-row-moves")
local v = sim.vehicles.sleeper53

print(string.format("%s: %.2f long, wheelbase %.2f, front axle radius %.1f at full lock (%.1f°)", v.name, v.length, v.wb, v.ctr, math.deg(v.steer)))
local fits = 0
for _, lane in P.LANES do
	local tag = string.format("%s lane %d (x %.0f)", if lane.kind == "park" then "parking" else "diesel", lane.n, lane.x)
	local a = M.gateIn("sleeper53", lane, "connector")
	local b = M.gateIn("sleeper53", lane, "town")
	local o = M.laneOut("sleeper53", lane)
	if a and b and o then fits += 1 end
	print(string.format("  %-26s in from the connector: %s | in from town: %s | out to Loop East: %s", tag,
		if a then string.format("fits, %.1f clear", a.c) else "NO",
		if b then string.format("fits, %.1f clear", b.c) else "NO",
		if o then string.format("fits, %.1f clear (%s)", o.c, o.what) else "NO"))
end
print(string.format("Lanes where every move fits: %d of %d", fits, #P.LANES))
local function say(r: number?): string
	return if r then (if r == 0 then "square corner" else "radius " .. r) else "doesn't fit"
end
local rc = M.radius("sleeper53", "connector")
local swing = ""
if not rc then
	rc = M.radius("sleeper53", "connector", M.RIG_SWING)
	swing = string.format(" (swinging across Loop East's other lane for %d before the junction)", M.RIG_SWING)
end
print(string.format("The junction: left onto the connector: %s%s; right onto Gateway Drive: %s", say(rc), swing, say(M.radius("sleeper53", "gateway"))))
