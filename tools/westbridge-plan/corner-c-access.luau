--!strict
-- (Corner C approved 2026-12-16, on condition that accessible walking is kept.) How close a turning
-- truck comes, at corner C, to WB Produce's accessible stall (a car parked in it), an ordinary stall
-- along the Loop, the curb ramp to the walkway, and the grass island that fills what's left of the
-- old stall (its kerb 1 back from the new road edge). Every way through the turn that fits
-- (junctions-check) is tried and the closest any of them comes is reported. Planning only; nothing is
-- changed.
--   lune run tools/westbridge-plan/corner-c-access [vehicles] [radius] [layout]
--     vehicles: comma-separated truck-sim keys (default pup,box; the academy's Class A vehicle is the
--       day cab with a 28-ft pup since 2026-12-16; "city" is the 33-ft trailer it replaced)
--     radius: corner C's radius (default 20, as approved)
--     layout: "moved" (default, as approved: the stall one space north, the rest a grass island) or
--       "kept" (the stall stays at the corner, no island; for a smaller corner)
local process = require("@lune/process")
local J = require("./junctions-check")
local sim = require("./truck-sim")
local V = sim.vehicles

local vehicles = string.split(process.args[1] or "pup,box", ",")
local radius = tonumber(process.args[2] or "20") :: number
local layout = process.args[3] or "moved"
assert(layout == "moved" or layout == "kept", "layout must be moved or kept")

local C = { x = -572 + radius, z = -451 - radius, r = radius } -- the new kerb's curve (its centre and radius)
local function R(name: string, x0: number, x1: number, z0: number, z1: number)
	return { name = name, x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end

-- The streets as approved, with corner C at `radius`, and the island only in the "moved" layout
local design = { flares = {}, fillets = {}, walks = {} }
for _, f in J.PROPOSED.fillets do
	local g = table.clone(f)
	if string.find(g.name, "corner C", 1, true) then g.r = radius end
	table.insert(design.fillets, g)
end
if layout == "moved" then
	table.insert(design.walks, { x0 = -572, x1 = -557, z0 = -465, z1 = -456, within = { x = C.x, z = C.z, r = C.r - 1 }, name = "the grass island at C" })
end

-- A car 6.5 wide in the middle of its 9-wide stall; stalls are 14 long (x -571 to -557), nosing in
-- off the Loop
local PLACES
if layout == "moved" then
	-- the stall from z -474 to -465
	PLACES = {
		R("a car parked to the stall's full length", -571, -557, -473.25, -466.75),
		R("the same car, the stall's back line 1.5 in", -569.5, -557, -473.25, -466.75),
		R("a car in the next stall north (as every stall along the Loop)", -571, -557, -482.25, -475.75),
		R("the curb ramp to the walkway", -556, -554, -471, -468),
	}
else
	-- today's stall, z -464.85 to -456.15, at the corner
	PLACES = {
		R("a car in today's accessible stall, full length", -571, -557, -463.75, -457.25),
		R("the same car, the stall's back line 1.5 in", -569.5, -557, -463.75, -457.25),
		R("the same car, the stall's back line 3 in", -568, -557, -463.75, -457.25),
		R("the same car, the stall's back line 4 in", -567, -557, -463.75, -457.25),
		R("a car in the next stall north (as every stall along the Loop)", -571, -557, -472.75, -466.25),
		R("a curb ramp at the stall's head", -556, -554, -462, -459),
	}
end
-- the grass island (what's left of the old stall): its kerb 1 inside the curve, between
-- the new stall (z -465) and the sidewalk (z -456), up to the walkway (x -557)
local CORNER = {}
if layout == "moved" then
	for x = -572, -557, 0.25 do
		for z = -465, -456, 0.25 do
			if z >= -465 and z <= -456 and x <= -557 and math.sqrt((x - C.x) ^ 2 + (z - C.z) ^ 2) <= C.r - 1 then
				table.insert(CORNER, { x, z })
			end
		end
	end
end

local function rectGap(r: any, x: number, z: number): number
	local dx = math.max(r.x0 - x, 0, x - r.x1)
	local dz = math.max(r.z0 - z, 0, z - r.z1)
	return math.sqrt(dx * dx + dz * dz)
end

local mv
for _, m in J.MOVES do if m.key == "C_right" then mv = m end end
print(string.format("Corner C at radius %d, the accessible stall %s", radius, if layout == "moved" then "moved one space north" else "kept at the corner"))
for _, vk in vehicles do
	local v = V[vk]
	local near = {}
	for i = 1, #PLACES do near[i] = math.huge end
	local kerbSide = math.huge
	local fits = 0
	local best = J.move(v, mv, design, {
		visit = function(poses)
			fits += 1
			for _, s in poses do
				if s.x < -540 and s.z < -440 and s.z > -500 then
					for _, poly in sim.bodies(v, s) do
						local n = #poly
						for i = 1, n do
							local p, q = poly[i], poly[i % n + 1]
							local len = math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
							local k = math.max(1, math.ceil(len / 0.25))
							for j = 0, k do
								local x = p[1] + (q[1] - p[1]) * j / k
								local z = p[2] + (q[2] - p[2]) * j / k
								for pi, pl in PLACES do
									local g = rectGap(pl, x, z)
									if g < near[pi] then near[pi] = g end
								end
								if x < -555 and z > -470 then
									for _, c in CORNER do
										local g = math.sqrt((x - c[1]) ^ 2 + (z - c[2]) ^ 2)
										if g < kerbSide then kerbSide = g end
									end
								end
							end
						end
					end
				end
			end
		end,
	})
	print(string.format("%s: %d ways through the turn fit (best clearance %.2f, %s); the closest any of them comes:", v.name, fits, best.c, tostring(best.what)))
	if fits > 0 then
		for i, pl in PLACES do print(string.format("  %-64s %5.2f", pl.name, near[i])) end
		if #CORNER > 0 then print(string.format("  %-64s %5.2f", "the grass island (its kerb)", kerbSide)) end
	end
end
