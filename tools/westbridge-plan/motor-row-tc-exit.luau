--!strict
-- (Milestone 12.4) The Travel Center's truck exit onto the Loop, shortened at its north end for the
-- Commerce Way corner (approved 2026-12-18): the corner rounded to radius 20 with the sidewalk round
-- behind it, the crossing just past the curve. Every lane's way out (motor-row-moves.luau's laneOut:
-- straight out to the north, right round the exit court, right onto the Loop southbound) for the
-- 53-ft rig (WB-67), the 48-ft rig (WB-62), the day cab and pup and the box truck, with the exit's
-- north end at EXIT_Z0 (default -732, as built) and the court's north-east corner given to the corner (the
-- court ends at x 552 north of z -734: the sidewalk's curve and the planted corner behind it).
-- Prints each truck's way out and where the trucks cross the Loop's west sidewalk.
-- Run (from tools/westbridge-plan): EXIT_Z0=-732 lune run motor-row-tc-exit. Planning only.
local process = require("@lune/process")
local P = require("./motor-row-plan")
local R = P.R
local Z0 = tonumber(process.env.EXIT_Z0) or -732
P.EXIT_GATE = R(567, 572, Z0, -655, "the truck exit onto Loop East")
local CLIP = process.env.CLIP ~= "0"
if CLIP then P.EXIT_COURT = R(366, 552, -747, P.LANE_Z0, "the exit court (west of the corner)") end
local M = require("./motor-row-moves")
if CLIP then table.insert(M.YARD, R(552, 567, -734, P.LANE_Z0, "the exit court (south of the corner)")) end
local V = require("./truck-sim").vehicles

local walk = R(567, 572, -754, -456)
local e0, e1
local fails = 0
print(string.format("The Travel Center's truck exit from z %d (was -739)", Z0))
for _, vkey in { "wb67", "wb62", "pup", "box" } do
	local line = {}
	for _, lane in P.LANES do
		local o = M.laneOut(vkey, lane)
		if o then
			e0, e1 = M.crossing(vkey, o.poses, walk, false, e0, e1)
			table.insert(line, string.format("%d %.1f", lane.n + (if lane.kind == "diesel" then 7 else 0), o.c))
		else
			fails += 1
			table.insert(line, string.format("%d NO", lane.n + (if lane.kind == "diesel" then 7 else 0)))
		end
	end
	print(string.format("  %-40s lanes (clearance): %s", V[vkey].name, table.concat(line, ", ")))
end
print(string.format("%s; they cross the Loop's west sidewalk at z %.1f..%.1f", if fails == 0 then "Every truck leaves every lane" else fails .. " ways out do NOT fit", e0 or 0, e1 or 0))
