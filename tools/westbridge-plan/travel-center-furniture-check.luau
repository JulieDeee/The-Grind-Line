--!strict
-- (Milestone 12.4) The Westbridge Travel Center: do the lane board's columns and the drivers' walk
-- flood pole (TravelCenter.luau, Signs and Lights) keep clear of every truck? Runs the truck moves of
-- motor-row-moves.luau into and out of the lanes nearest them (P1, P7, D1, D2) for the 53-ft rig, the
-- 48-ft rig, the academy's day cab and pup and the box truck, and prints each path's clearance to them.
-- (The other new poles and signs stand outside the yard the trucks may use: on the lot line's lawn, in
-- the wall along Commerce Way, on the entrance island and the corner.) Planning only.
--   lune run tools/westbridge-plan/travel-center-furniture-check
local S = require("./motor-row-sim")
local P = require("./motor-row-plan")
local M = require("./motor-row-moves")
local V = require("./truck-sim").vehicles
local R = P.R

local FURNITURE = {
	R(364.4, 366.0, -583.8, -582.2, "the lane board's west column"),
	R(506.2, 507.8, -583.8, -582.2, "the lane board's east column"),
	R(510.3, 511.5, -600.6, -599.4, "the drivers' walk flood pole"),
}

local worst, worstWhat = math.huge, ""
for _, vkey in { "wb67", "wb62", "pup", "box" } do
	print(V[vkey].name .. ":")
	for _, lane in P.LANES do
		if (lane.kind == "park" and (lane.n == 1 or lane.n == 7)) or lane.kind == "diesel" then
			local row = {}
			for _, move in { { "in from the connector", M.gateIn(vkey, lane, "connector") }, { "in from town", M.gateIn(vkey, lane, "town") }, { "out", M.laneOut(vkey, lane) } } do
				local r = move[2]
				if r then
					local c, what = S.check(V[vkey], r.poses, FURNITURE)
					if c < worst then worst, worstWhat = c, string.format("%s, %s lane %d %s: %s", V[vkey].name, lane.kind, lane.n, move[1], what) end
					table.insert(row, string.format("%s %.1f clear", move[1], c))
				else
					table.insert(row, move[1] .. " (no path)")
				end
			end
			print(string.format("  %s lane %d: %s", lane.kind, lane.n, table.concat(row, " | ")))
		end
	end
end
print(string.format("Least clearance to the new columns and pole: %.1f (%s)", worst, worstWhat))
