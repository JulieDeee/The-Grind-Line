--!strict
-- (FOR APPROVAL, Milestone 12.4) Motor Row: the Travel Center's truck entrance on Gateway Drive, and the
-- junction of Gateway Drive, the Loop and the Eastgate Connector. Answers three questions, by
-- truck-sim (world studs, x east, z south):
--   1. Where does each truck actually go on the entrance? Every planned move into every lane (highway
--      rigs and the pup from the connector; box trucks and the pup from town) is laid onto a 1-stud
--      grid: the cab (or a box truck's whole body) and the trailer apart. Paving that no truck touches
--      (with 2 to spare) can be a raised, planted island; paving only trailers sweep can be a
--      mountable apron (low, rounded, textured: cars and cabs keep off it, trailer wheels may run on it).
--   2. Could the entrance be narrower? Each lane is tried with the rig entering further in from the
--      entrance's end and weaving (an S) on the apron into its lane, between rigs parked either side.
--   3. Traffic control at the junction: where vehicles waiting at a red light must stop so that a rig
--      turning onto the connector (or a town truck turning onto Gateway Drive) never reaches them.
-- Run: lune run tools/westbridge-plan/motor-row-entrance (about 6 minutes; add "junction" for part 3 alone)
-- Planning only: nothing in the game reads this.
local process = require("@lune/process")
local sim = require("./truck-sim")
local S = require("./motor-row-sim")
local P = require("./motor-row-plan")
local M = require("./motor-row-moves")
local R = P.R
local V = sim.vehicles
local floor, ceil, max, min, abs = math.floor, math.ceil, math.max, math.min, math.abs

local WALK = R(300, 600, -456, -451) -- Gateway Drive's north sidewalk
local PLANNED = {
	{ "wb67", "connector" },
	{ "wb62", "connector" },
	{ "pup", "connector" },
	{ "box", "connector" },
	{ "box", "town" },
	{ "pup", "town" },
}

if process.args[1] ~= "junction" then
	-- 1. The grid: x 356..556, z -590..-440, 1-stud cells
	local X0, Z0, W, H = 356, -590, 200, 150
	local cab, trailer = {}, {}
	local function mark(layer: { boolean }, poly: { { number } })
		local zmin, zmax = math.huge, -math.huge
		for _, p in poly do
			zmin, zmax = min(zmin, p[2]), max(zmax, p[2])
		end
		for j = max(0, floor(zmin - Z0)), min(H - 1, ceil(zmax - Z0)) do
			local zc = Z0 + j + 0.5
			local xa, xb = math.huge, -math.huge
			for i = 1, #poly do
				local p, q = poly[i], poly[i % #poly + 1]
				if (p[2] <= zc and zc < q[2]) or (q[2] <= zc and zc < p[2]) then
					local x = p[1] + (zc - p[2]) * (q[1] - p[1]) / (q[2] - p[2])
					xa, xb = min(xa, x), max(xb, x)
				end
			end
			if xa <= xb then
				for i = max(0, ceil(xa - X0 - 0.5)), min(W - 1, floor(xb - X0 - 0.5)) do
					layer[j * W + i + 1] = true
				end
			end
		end
	end
	local function at(layer: { boolean }, x: number, z: number): boolean
		local i, j = floor(x - X0), floor(z - Z0)
		if i < 0 or i >= W or j < 0 or j >= H then return false end
		return layer[j * W + i + 1] == true
	end
	local function paved(x: number, z: number): boolean
		for _, a in { P.APRON, P.APRON_FLARE, P.TRUCK_GATE } do
			if S.inside(x, z, a) then return true end
		end
		return false
	end

	print("1. Every planned move into every lane")
	local laneLo, laneHi = {}, {}
	local allLo, allHi = math.huge, -math.huge
	for k, lane in P.LANES do
		local line = string.format("  %s %d (x %d):", if lane.kind == "park" then "parking lane" else "diesel lane", lane.n, lane.x)
		laneLo[k], laneHi[k] = math.huge, -math.huge
		for _, mv in PLANNED do
			local b = M.gateIn(mv[1], lane, mv[2])
			if b then
				local lo, hi = M.crossing(mv[1], b.poses, WALK, true)
				laneLo[k], laneHi[k] = min(laneLo[k], lo), max(laneHi[k], hi)
				allLo, allHi = min(allLo, lo), max(allHi, hi)
				for _, pose in b.poses do
					local bodies = sim.bodies(V[mv[1]], pose)
					mark(cab, bodies[1])
					if bodies[2] then mark(trailer, bodies[2]) end
				end
				line ..= string.format(" %s/%s %.0f..%.0f", mv[1], mv[2], lo, hi)
			else
				line ..= string.format(" %s/%s no", mv[1], mv[2])
			end
		end
		print(line)
	end
	print(string.format("  the entrance as the trucks use it: x %.1f..%.1f (%.0f wide; drawn x %d..%d)", allLo, allHi, allHi - allLo, P.TRUCK_GATE.x0, P.TRUCK_GATE.x1))
	for k, lane in P.LANES do
		print(string.format("  lane %s%d crosses the sidewalk at x %.0f..%.0f", if lane.kind == "park" then "P" else "D", lane.n, laneLo[k], laneHi[k]))
	end

	-- along the sidewalk: what the cabs cover, and what only trailers cover
	local function spans(test: (number) -> boolean): string
		local out, start = {}, nil
		for i = 0, W do
			local x = X0 + i + 0.5
			local on = i < W and test(x)
			if on and not start then start = x - 0.5 end
			if not on and start then
				table.insert(out, string.format("%d..%d", start, x - 0.5))
				start = nil
			end
		end
		return if #out > 0 then table.concat(out, ", ") else "none"
	end
	local function anyRow(layer: { boolean }, x: number): boolean
		for z = -455.5, -451.5, 1 do
			if at(layer, x, z) then return true end
		end
		return false
	end
	print("  on the sidewalk, cabs and box trucks: x " .. spans(function(x) return anyRow(cab, x) end))
	print("  on the sidewalk, trailers only: x " .. spans(function(x) return anyRow(trailer, x) and not anyRow(cab, x) end))

	-- free paving: no truck within 2
	local function near(layer: { boolean }, x: number, z: number, d: number): boolean
		for dx = -d, d do
			for dz = -d, d do
				if at(layer, x + dx, z + dz) then return true end
			end
		end
		return false
	end
	local free, mount = {}, {}
	for j = 0, H - 1 do
		for i = 0, W - 1 do
			local x, z = X0 + i + 0.5, Z0 + j + 0.5
			if paved(x, z) and z > P.LANE_Z1 then
				if not near(cab, x, z, 2) and not near(trailer, x, z, 2) then free[j * W + i + 1] = true end
				if at(trailer, x, z) and not near(cab, x, z, 1) then mount[j * W + i + 1] = true end
			end
		end
	end
	-- the biggest rectangles of a layer (largest first, each taken out before the next)
	local function rects(layer: { boolean }, n: number, minSide: number): { any }
		local out = {}
		local used = {}
		for _ = 1, n do
			local best, bA = nil, 0
			local hgt = table.create(W, 0)
			for j = 0, H - 1 do
				for i = 0, W - 1 do
					local idx = j * W + i + 1
					hgt[i + 1] = if layer[idx] and not used[idx] then hgt[i + 1] + 1 else 0
				end
				for i = 0, W - 1 do
					local h = hgt[i + 1]
					if h >= minSide then
						local l, r = i, i
						while l > 0 and hgt[l] >= h do l -= 1 end
						while r < W - 1 and hgt[r + 2] >= h do r += 1 end
						local wdt = r - l + 1
						if wdt >= minSide and wdt * h > bA then bA, best = wdt * h, { l, r, j - h + 1, j } end
					end
				end
			end
			if not best then break end
			for j = best[3], best[4] do
				for i = best[1], best[2] do used[j * W + i + 1] = true end
			end
			table.insert(out, { x0 = X0 + best[1], x1 = X0 + best[2] + 1, z0 = Z0 + best[3], z1 = Z0 + best[4] + 1, area = bA })
		end
		return out
	end
	print("  paving no truck comes within 2 of (room for raised, planted islands; the biggest, at least 4 a side):")
	for _, r in rects(free, 6, 4) do
		print(string.format("    x %d..%d, z %d..%d (%d x %d)", r.x0, r.x1, r.z0, r.z1, r.x1 - r.x0, r.z1 - r.z0))
	end
	print("  paving only trailers sweep (room for a mountable apron; the biggest, at least 3 a side):")
	for _, r in rects(mount, 6, 3) do
		print(string.format("    x %d..%d, z %d..%d (%d x %d)", r.x0, r.x1, r.z0, r.z1, r.x1 - r.x0, r.z1 - r.z0))
	end
	print("  the apron from above (north at the top; # cab or box truck, + trailer only, : free paving, . not paved):")
	for j = 0, H - 1, 3 do
		local row = string.format("  z %4d ", Z0 + j)
		for i = 0, W - 1, 3 do
			local x, z = X0 + i + 1.5, Z0 + j + 1.5
			local ch = "."
			if at(cab, x, z) then ch = "#" elseif at(trailer, x, z) then ch = "+" elseif paved(x, z) then ch = ":" end
			row ..= ch
		end
		print(row)
	end

	-- 2. A narrower entrance: the rig turns in further from the entrance's end and weaves into its lane
	local function weaveIn(vkey: string, lane: any, side: string)
		local v = V[vkey]
		local obs = M.obstaclesFor(lane)
		local allowed = M.with(M.YARD, { R(366, 594, -451, -435), R(594, 760, -451, -435) })
		local front = v.fo + v.wb
		local best
		for _, f in { 1, 0.85, 0.7, 0.55 } do
			for _, alpha in { 6, 10, 14, 18, 22, 26, 30, 35 } do
				for _, fs in { 1, 0.85, 0.7 } do
					local prog = { S.arc(v, "R", 90, f), S.arc(v, if side == "west" then "L" else "R", alpha, fs), S.arc(v, if side == "west" then "R" else "L", alpha, fs) }
					local probe = sim.run(v, sim.pose(0, 0, 180), prog, 1)
					local e = probe[#probe]
					for lat = -1.5, 1.5, 1.5 do
						local d0 = 700 - lane.x + e.x
						if d0 >= 0 then
							local run = { { d = d0 + 1e-4 } }
							for _, a in prog do table.insert(run, a) end
							local turned = sim.run(v, sim.pose(700, -441 + lat, 180), run, 1)
							local t = turned[#turned]
							local into = (t.z - front) - (P.LANE_Z1 - 2 - v.length)
							local poses = S.join(turned, sim.run(v, t, { { d = max(into, 0) } }, 1))
							local last = poses[#poses]
							if abs(last.x - lane.x) <= 1.5 then
								local c, _, out = S.check(v, poses, obs, allowed, 1.5)
								if out == 0 and c >= 1.5 then
									local lo, hi = M.crossing(vkey, poses, WALK, true)
									local gain = if side == "west" then lo else -hi
									if not best or gain > best.gain then best = { gain = gain, lo = lo, hi = hi, c = c, alpha = alpha } end
								end
							end
						end
					end
				end
			end
		end
		return best
	end
	print("2. A narrower entrance: the 53-ft rig weaving into each lane from further in")
	local westEdge, eastEdge = -math.huge, math.huge
	for k, lane in P.LANES do
		local w = weaveIn("wb67", lane, "west")
		local e = weaveIn("wb67", lane, "east")
		print(string.format("  lane %s%d: straight in x %.0f..%.0f | weaving west, crossing from x %s | weaving east, crossing to x %s",
			if lane.kind == "park" then "P" else "D", lane.n, laneLo[k], laneHi[k],
			if w then string.format("%.0f (an S of %d degrees)", w.lo, w.alpha) else "no", if e then string.format("%.0f (an S of %d degrees)", e.hi, e.alpha) else "no"))
		-- the narrowest entrance keeps every lane: its west end is the furthest-west start any lane still
		-- needs, its east end the furthest-east
		westEdge = max(westEdge, min(laneLo[k], if w then w.lo else laneLo[k]))
		eastEdge = min(eastEdge, max(laneHi[k], if e then e.hi else laneHi[k]))
	end
	local lo2, hi2 = math.huge, -math.huge
	for k = 1, #P.LANES do
		lo2 = min(lo2, laneLo[k])
		hi2 = max(hi2, laneHi[k])
	end
	print(string.format("  (each lane's own best: the entrance can lose at most %.0f at the west end and %.0f at the east end)", max(0, westEdge - lo2), max(0, hi2 - eastEdge)))

end
-- 3. The junction (Gateway Drive, the Loop's east side, the connector)
print("3. The junction: where waiting vehicles must stop")
local function extent(vkey: string, poses: { any }, test: (number, number) -> boolean): (number, number, number, number)
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, pose in poses do
		for _, poly in sim.bodies(V[vkey], pose) do
			for i = 1, #poly do
				local p, q = poly[i], poly[i % #poly + 1]
				local n = max(1, ceil(math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)))
				for s = 0, n do
					local x, z = p[1] + (q[1] - p[1]) * s / n, p[2] + (q[2] - p[2]) * s / n
					if test(x, z) then x0, x1, z0, z1 = min(x0, x), max(x1, x), min(z0, z), max(z1, z) end
				end
			end
		end
	end
	return x0, x1, z0, z1
end
-- A lane counts as reached when the truck is more than 1.5 into it (a waiting car keeps that much off
-- the line). The simulator keeps each truck as far from every edge as it can, so with the whole street
-- open it drifts into the other lane further than it must; so the other lane is opened only as far as
-- needed, a step at a time, and the stop line goes 3 beyond that.
local function reach(vkey: string, poses: { any })
	local _, wx1 = extent(vkey, poses, function(x, z) return x > 594 and z > -449.5 and z < -436.5 end)
	local ex0 = extent(vkey, poses, function(x, z) return x < 572 and z > -433.5 and z < -419 end)
	local _, _, nz0 = extent(vkey, poses, function(x, z) return x > 584.5 and x < 594 and z < -451 end)
	return wx1, ex0, nz0
end
local function fmt(n: number): string
	return if n == math.huge or n == -math.huge then "-" else string.format("%.0f", n)
end
-- Left onto the connector (rigs and town trucks): the connector's westbound lane opened up to x = limit
for _, case in { { "wb67", 30, 60 }, { "wb62", 30, 60 }, { "pup", 30, 19 }, { "box", 30, 19 } } do
	local vkey = case[1] :: string
	local found
	for limit = 600, 700, 5 do
		local b = M.junction(vkey, "connector", case[2] :: number, case[3] :: number, limit)
		if b then
			found = { limit = limit, b = b }
			break
		end
	end
	if not found then
		print(string.format("  %-5s left onto the connector (corner %d): needs the westbound lane past x 700", vkey, case[2]))
	else
		local _, _, nz0 = reach(vkey, found.b.poses)
		print(string.format("  %-5s left onto the connector (corner %d): uses the westbound lane to x %d, so its stop line at x %d; the Loop's northbound lane from z %s; %.1f clear",
			vkey, case[2], found.limit, found.limit + 3, fmt(nz0), found.b.c))
	end
end
-- Right onto Gateway Drive (town trucks): the eastbound lane opened from x = limit, ending in its own lane;
-- with the corner kerb at 20, and with a mountable truck apron out to 32, 40 or 48 (cars keep to the kerb)
for _, case in { { "box", 20 }, { "pup", 20 }, { "box", 32 }, { "pup", 32 }, { "box", 40 }, { "pup", 40 }, { "pup", 48 } } do
	local vkey = case[1] :: string
	local found
	for limit = 568, 480, -4 do
		local b = M.junction(vkey, "gateway", case[2] :: number, 19, limit)
		if b then
			found = { limit = limit, b = b }
			break
		end
	end
	if not found then
		print(string.format("  %-5s right onto Gateway Drive (corner %d): needs the eastbound lane west of x 480", vkey, case[2]))
	else
		print(string.format("  %-5s right onto Gateway Drive (corner %d): uses the eastbound lane from x %d, so its stop line at x %d; %.1f clear",
			vkey, case[2], found.limit, found.limit - 3, found.b.c))
	end
end
