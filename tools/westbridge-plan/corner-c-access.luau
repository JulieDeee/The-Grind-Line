--!strict
-- (Corner C approved 2026-12-16, on condition that accessible walking is kept.) How close a turning
-- truck comes, at corner C, to WB Produce's accessible stall one space north (a car parked in it),
-- an ordinary stall along the Loop, the new curb ramp to the walkway, and the grass island that fills
-- what's left of the old stall (its kerb 1 back from the new road edge). Every way through the turn
-- that fits (junctions-check, the approved design) is tried and the closest any of them comes is
-- reported. Planning only; nothing is changed.
--   lune run tools/westbridge-plan/corner-c-access
local J = require("./junctions-check")
local sim = require("./truck-sim")
local V = sim.vehicles

local C = { x = -552, z = -471, r = 20 } -- the new kerb's curve (its centre and radius)
local function R(name: string, x0: number, x1: number, z0: number, z1: number)
	return { name = name, x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end
-- the stall from z -474 to -465 (14 long, x -571 to -557); a car 6.5 wide in the middle of it
local PLACES = {
	R("a car parked to the stall's full length", -571, -557, -473.25, -466.75),
	R("the same car, the stall's back line 1.5 in", -569.5, -557, -473.25, -466.75),
	R("a car in the next stall north (as every stall along the Loop)", -571, -557, -482.25, -475.75),
	R("the curb ramp to the walkway", -556, -554, -471, -468),
}
-- the grass island (what's left of the old stall): its kerb 1 inside the curve, between
-- the new stall (z -465) and the sidewalk (z -456), up to the walkway (x -557); `inset` keeps it that
-- far inside the curve
local function onCorner(x: number, z: number, inset: number): boolean
	if z < -465 or z > -456 or x > -557 then return false end
	return math.sqrt((x - C.x) ^ 2 + (z - C.z) ^ 2) <= C.r - inset
end
local CORNER = {}
for x = -572, -557, 0.25 do
	for z = -465, -456, 0.25 do
		if onCorner(x, z, 1) then table.insert(CORNER, { x, z, math.sqrt((x - C.x) ^ 2 + (z - C.z) ^ 2) }) end
	end
end

local function rectGap(r: any, x: number, z: number): number
	local dx = math.max(r.x0 - x, 0, x - r.x1)
	local dz = math.max(r.z0 - z, 0, z - r.z1)
	return math.sqrt(dx * dx + dz * dz)
end

local mv
for _, m in J.MOVES do if m.key == "C_right" then mv = m end end
for _, vk in { "city", "box" } do
	local v = V[vk]
	local near = {}
	for i = 1, #PLACES do near[i] = math.huge end
	local kerbSide = math.huge
	local fits = 0
	J.move(v, mv, J.PROPOSED, {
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
	print(string.format("%s: %d ways through the turn fit; the closest any of them comes:", v.name, fits))
	for i, pl in PLACES do print(string.format("  %-52s %5.2f", pl.name, near[i])) end
	print(string.format("  %-52s %5.2f", "the grass island (its kerb)", kerbSide))
end
