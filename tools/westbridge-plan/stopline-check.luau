--!strict
-- (Corners A, B, C and G approved 2026-12-16; this sizes the paint before it is final.) How far back
-- each stop line near the approved corners must move so that a car waiting at it is clear of a
-- turning truck.
--
-- Each turn is the complete movement on the streets with the approved corners (junctions-check
-- PROPOSED): the turn, then the truck getting back into its own lane (an S, steered gently, firmly
-- or at full lock, then straight until the trailer is in line), kept to the right of its lane (its
-- left side 0.75 right of the centre line), never over a kerb. Every way through that fits is tried,
-- and the setback is the smallest any of them needs. Results (2026-12-16) are in
-- docs/world/TRANSPORT_ACADEMY_PLAN.md section 3.
--
-- The waiting car: 6.5 wide, in the middle of its lane (bike lanes not counted), its front at the
-- stop line. The truck's body must stay 1.5 short of the car's front, in the car's own width.
-- (Passing beside a waiting car is the streets' lane widths, which don't change here.)
--
-- The stop lines are where tools/westbridge-build/CommercePark.luau paints them (CP.roads).
-- Planning only; nothing is changed.
--   lune run tools/westbridge-plan/stopline-check <move> <vehicle> [out.json] [radii]
--   (vehicle: pup, box or city; radii like A=12,C=16 for smaller corners, the approved ones when left out)
--   moves: A_right A_left_cross B_left C_right D_right_out D_left A_left_in A_left_out
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
local J = require("./junctions-check")
local sim = require("./truck-sim")
local V = sim.vehicles

local function car(x0: number, x1: number): (number, number)
	local c = (x0 + x1) / 2
	return c - 3.25, c + 3.25
end

-- key, name, the waiting car's x range (its lane), the line (z, centre of the 0.8 paint) and the way
-- the queue runs (+1 south, -1 north)
local LINES = {}
local function line(key: string, name: string, lane0: number, lane1: number, z: number, dir: number)
	local a, b = car(lane0, lane1)
	LINES[key] = { key = key, name = name, x0 = a, x1 = b, z = z, dir = dir }
end
line("SRN", "the Service Road, northbound at Commerce Way", -400, -392.75, -747.6, 1)
line("SRS", "the Service Road, southbound at Gateway Drive", -407.25, -400, -457.4, -1)
line("LS", "the Loop, southbound at the bend into Gateway Drive", -589.25, -583, -452.4, -1)
line("LN", "the Loop, northbound at Commerce Way", -583, -576.75, -752.6, 1)
-- (moved back 5 on 2026-12-17 for the crosswalk over the Loop's north leg: it was at -787.4)
line("LNN", "the Loop north of Commerce Way, southbound", -589.25, -583, -792.4, -1)
line("SRNA", "the Service Road's north arm, southbound at Commerce Way", -407.25, -400, -792.4, -1)

-- each move: the lines its truck sweeps past, and where it gets back into its lane (axis, centre)
local MOVES = {
	A_right = { lines = { "SRN" }, recover = { axis = "x", centre = -405.5 } },
	A_left_cross = { lines = { "SRN" }, recover = { axis = "x", centre = -405.5 } },
	B_left = { lines = { "SRS" }, recover = { axis = "x", centre = -394.5 } },
	C_right = { lines = { "LS" }, recover = { axis = "x", centre = -577.5 } },
	D_right_out = { lines = { "LN" }, recover = { axis = "x", centre = -588.5 } },
	D_left = { lines = { "LNN" } }, -- into gate 2's court: it finishes in the court, not a lane
	A_left_in = { lines = { "SRNA" }, recover = { axis = "x", centre = -394.5 } },
	A_left_out = { lines = { "SRNA" }, recover = { axis = "z", centre = -775.5 } },
}

-- How far past the line (into the queue) the truck's body reaches within the car's width.
local function reach(v: sim.Vehicle, poses: { sim.State }, L: any): number
	local best = -math.huge
	for _, s in poses do
		for _, poly in sim.bodies(v, s) do
			local n = #poly
			for i = 1, n do
				local p, q = poly[i], poly[i % n + 1]
				local len = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
				local k = math.max(1, math.ceil(len / 0.25))
				for j = 0, k do
					local t = j / k
					local x = p[1] + (q[1] - p[1]) * t
					if x >= L.x0 and x <= L.x1 then
						local z = p[2] + (q[2] - p[2]) * t
						local d = L.dir * (z - L.z) - 0.4
						if d <= 80 and d > best then best = d end
					end
				end
			end
		end
	end
	return best
end

local key = process.args[1]
local vehicleKey = process.args[2]
local outPath = if process.args[3] and process.args[3] ~= "-" then process.args[3] else nil
local radii = {}
for k, r in string.gmatch(process.args[4] or "", "(%a)=(%d+%.?%d*)") do radii[k] = tonumber(r) end
local design = J.withRadii(radii)
local def = MOVES[key]
assert(def, "unknown move " .. tostring(key))
local mv
for _, m in J.MOVES do if m.key == key then mv = m end end
local t0 = os.clock()
local out = { move = key, name = mv.name, vehicles = {} }
for _, vk in { vehicleKey } do
	local v = V[vk]
	local bestFor = {}
	local fits = 0
	local r = J.move(v, mv, design, {
		recover = def.recover,
		visit = function(poses, c)
			fits += 1
			for _, lk in def.lines do
				local need = math.max(0, reach(v, poses, LINES[lk]) + 1.5)
				local b = bestFor[lk]
				if not b or need < b.need - 1e-6 or (math.abs(need - b.need) < 1e-6 and c > b.c) then
					bestFor[lk] = { need = need, c = c, poses = poses }
				end
			end
		end,
	})
	local rec = { c = r.c, what = r.what, fits = fits, lines = {} }
	for _, lk in def.lines do
		local L, b = LINES[lk], bestFor[lk]
		if b then
			print(string.format("%-12s %-4s %-58s back %5.1f  (%d ways fit; %.0fs)", key, vk, L.name, b.need, fits, os.clock() - t0))
			local ps = {}
			for _, s in b.poses do table.insert(ps, { x = s.x, z = s.z, th = s.th, ph = s.ph }) end
			rec.lines[lk] = { name = L.name, need = b.need, c = b.c, line = L, poses = ps }
		else
			print(string.format("%-12s %-4s %-58s no complete movement fits (best %.2f %s; %.0fs)", key, vk, L.name, r.c, r.what, os.clock() - t0))
		end
	end
	out.vehicles[vk] = rec
end
if outPath then fs.writeFile(outPath, serde.encode("json", out)) end
