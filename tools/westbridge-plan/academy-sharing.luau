--!strict
-- (FOR PLANNING) Can several players train in the academy's yard at once without their trucks'
-- paths crossing? Takes the swept paths that academy-check.luau found for the approved yard
-- (tractor-trailer, the largest truck), marks the ground each one covers (with 0.75 either side,
-- so 1.5 between two trucks), and lists which movements and stations overlap.
-- Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/academy-sharing
local sim = require("./truck-sim")
local L = require("./academy-layout")
local best = require("./academy-check")
local V = sim.vehicles

local function inside(poly: { { number } }, x: number, z: number): boolean
	local n, sign = #poly, 0
	for i = 1, n do
		local a, b = poly[i], poly[i % n + 1]
		local cr = (b[1] - a[1]) * (z - a[2]) - (b[2] - a[2]) * (x - a[1])
		if cr ~= 0 then
			local s = if cr > 0 then 1 else -1
			if sign == 0 then sign = s elseif s ~= sign then return false end
		end
	end
	return true
end
local function segDist(px: number, pz: number, a: { number }, b: { number }): number
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((px - a[1]) * dx + (pz - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((px - a[1] - t * dx) ^ 2 + (pz - a[2] - t * dz) ^ 2)
end
local GROW = 0.75
local function cellsOf(v: any, poses: { any }): { [number]: boolean }
	local set = {}
	for _, s in poses do
		for _, poly in sim.bodies(v, s) do
			local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
			for _, p in poly do x0 = math.min(x0, p[1]) x1 = math.max(x1, p[1]) z0 = math.min(z0, p[2]) z1 = math.max(z1, p[2]) end
			for cx = math.floor(x0 - GROW), math.ceil(x1 + GROW) do
				for cz = math.floor(z0 - GROW), math.ceil(z1 + GROW) do
					local key = cx * 100000 + cz
					if not set[key] then
						local px, pz = cx + 0.5, cz + 0.5
						local hit = inside(poly, px, pz)
						if not hit then
							for i = 1, #poly do
								if segDist(px, pz, poly[i], poly[i % #poly + 1]) <= GROW then hit = true break end
							end
						end
						if hit then set[key] = true end
					end
				end
			end
		end
	end
	return set
end
local function rectCells(r: any): { [number]: boolean }
	local set = {}
	for cx = math.floor(r.x0 - GROW), math.ceil(r.x1 + GROW) - 1 do
		for cz = math.floor(r.z0 - GROW), math.ceil(r.z1 + GROW) - 1 do set[cx * 100000 + cz] = true end
	end
	return set
end
local function overlap(a: { [number]: boolean }, b: { [number]: boolean }): number
	local n = 0
	for k in a do if b[k] then n += 1 end end
	return n
end
local function zRange(set: { [number]: boolean }): (number, number)
	local z0, z1 = math.huge, -math.huge
	for k in set do
		local cz = k - math.floor((k + 50000) / 100000) * 100000
		z0 = math.min(z0, cz) z1 = math.max(z1, cz + 1)
	end
	return z0, z1
end

-- Movements (each one truck driving), tractor-trailer unless the bay is a van's or box truck's
local moves = {}
local function add(label: string, key: string, vkey: string)
	local f = best[key]
	if type(f) == "table" and f.poses then
		table.insert(moves, { label = label, cells = cellsOf(V[vkey], f.poses) })
	else
		print("missing path", key)
	end
end
add("in: gate 2 to the inspection lane", "in_pup", "pup")
add("out: return lane to gate 2", "out_pup", "pup")
add("docking at dock 1", "dock1_pup", "pup")
add("docking at dock 2", "dock2_pup", "pup")
add("pad: offset backing", "offset_pup", "pup")
for bi, b in L.BAYS do add("backing into " .. b.label .. "'s bay", "bay" .. bi, b.key) end

-- Stations (a truck standing still while its driver works)
local stations = {
	{ label = "inspection lane (truck stopped)", cells = rectCells(L.INSPECT) },
	{ label = "securement station", cells = rectCells(L.SECURE) },
	{ label = "pad: straight-line alley", cells = rectCells(L.ALLEY) },
	{ label = "pad: offset lane", cells = rectCells(L.OFFSET) },
}
for di, dx in L.DOCKS do
	local v = V.pup
	table.insert(stations, { label = "truck at dock " .. di, cells = rectCells({ x0 = dx - v.w / 2, x1 = dx + v.w / 2, z0 = L.DOCK_FACE, z1 = L.DOCK_FACE + v.length }) })
end

print("\nWhere each movement runs (z range, north to south):")
for _, m in moves do
	local z0, z1 = zRange(m.cells)
	print(string.format("  %-38s z %5.0f .. %5.0f", m.label, z0, z1))
end
print("\nMovements that share ground (square studs, 1.5 between trucks):")
for i = 1, #moves do
	for j = i + 1, #moves do
		local n = overlap(moves[i].cells, moves[j].cells)
		if n > 0 then print(string.format("  %-38s x %-38s %5d", moves[i].label, moves[j].label, n)) end
	end
end
print("\nMovements that cross a station while it is in use:")
for _, m in moves do
	for _, s in stations do
		local n = overlap(m.cells, s.cells)
		if n > 0 then print(string.format("  %-38s x %-32s %5d", m.label, s.label, n)) end
	end
end

-- Where the shared ground is (x and z extents of each overlap), for placing holding points
local function extent(a: { [number]: boolean }, b: { [number]: boolean }): string
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for k in a do
		if b[k] then
			local cx = math.floor((k + 50000) / 100000)
			local cz = k - cx * 100000
			x0 = math.min(x0, cx) x1 = math.max(x1, cx + 1) z0 = math.min(z0, cz) z1 = math.max(z1, cz + 1)
		end
	end
	return string.format("x %d..%d, z %d..%d", x0, x1, z0, z1)
end
print("\nWhere the court's movements meet:")
for i = 1, 5 do
	for j = i + 1, 5 do
		if overlap(moves[i].cells, moves[j].cells) > 0 then print(string.format("  %-34s x %-34s %s", moves[i].label, moves[j].label, extent(moves[i].cells, moves[j].cells))) end
	end
end
for i = 1, 4 do
	local x0, x1 = math.huge, -math.huge
	for k in moves[i].cells do local cx = math.floor((k + 50000) / 100000) x0 = math.min(x0, cx) x1 = math.max(x1, cx + 1) end
	print(string.format("  %-34s covers x %d..%d", moves[i].label, x0, x1))
end

-- Holding points: where a truck waits, off every path it would block. A rig waiting just inside
-- gate 2 (fully off the Loop and the frontage walk), and one waiting in the return lane.
local holds = {
	{ label = string.format("inside gate 2 (front at x %.0f)", -598.5 - V.pup.length), cells = rectCells({ x0 = -598.5 - V.pup.length, x1 = -598.5, z0 = -775, z1 = -765.5 }), skip = { [1] = true } },
	{ label = "return lane (front at z -688)", cells = rectCells({ x0 = -658.5, x1 = -649, z0 = -688, z1 = -688 + V.pup.length }), skip = { [2] = true } },
}
print("\nHolding points against the court's movements (0 = clear):")
for _, h in holds do
	local parts = {}
	for i = 1, 5 do
		if not h.skip[i] then table.insert(parts, string.format("%s %d", moves[i].label, overlap(h.cells, moves[i].cells))) end
	end
	print("  " .. h.label .. ": " .. table.concat(parts, "; "))
end
