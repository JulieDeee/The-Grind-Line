--!strict
-- Shared helpers for Motor Row's truck checks (planning only): shapes, a swept-path check against
-- obstacles and paving that can be turned (rotated rectangles) or rounded (corner fillets), and a
-- search over the ways a driver can steer through a turn.
local sim = require("./truck-sim")

local S = {}
local cos, sin, rad, sqrt, abs = math.cos, math.sin, math.rad, math.sqrt, math.abs

-- Shapes: an axis-aligned rectangle { x0, x1, z0, z1 }, a turned rectangle { cx, cz, h, hl, hw },
-- or a corner fillet { fx, fz, sx, sz, r } (the square of side r beside a kerb corner, inside the
-- curve: the part of a rounded corner that becomes road)
function S.rr(cx: number, cz: number, hdeg: number, len: number, w: number, name: string?)
	return { cx = cx, cz = cz, h = rad(hdeg), hl = len / 2, hw = w / 2, name = name }
end
function S.fillet(fx: number, fz: number, sx: number, sz: number, r: number, name: string?)
	return { fx = fx, fz = fz, sx = sx, sz = sz, r = r, name = name }
end

-- signed distance to a shape (negative inside)
function S.dist(px: number, pz: number, o: any): number
	if o.h then
		local dx, dz = px - o.cx, pz - o.cz
		local l = dx * cos(o.h) + dz * sin(o.h)
		local m = -dx * sin(o.h) + dz * cos(o.h)
		local ex, ez = math.max(abs(l) - o.hl, 0), math.max(abs(m) - o.hw, 0)
		if ex == 0 and ez == 0 then return -math.min(o.hl - abs(l), o.hw - abs(m)) end
		return sqrt(ex * ex + ez * ez)
	end
	local dx = math.max(o.x0 - px, 0, px - o.x1)
	local dz = math.max(o.z0 - pz, 0, pz - o.z1)
	if dx == 0 and dz == 0 then return -math.min(px - o.x0, o.x1 - px, pz - o.z0, o.z1 - pz) end
	return sqrt(dx * dx + dz * dz)
end

function S.inside(px: number, pz: number, o: any): boolean
	if o.fx then
		local u, v = o.sx * (px - o.fx), o.sz * (pz - o.fz)
		if u < 0 or v < 0 or u > o.r or v > o.r then return false end
		return (u - o.r) ^ 2 + (v - o.r) ^ 2 >= o.r * o.r
	end
	return S.dist(px, pz, o) <= 0
end

local function perim(poly: { { number } }, gap: number): { { number } }
	local pts = {}
	for i = 1, #poly do
		local p, q = poly[i], poly[i % #poly + 1]
		local dx, dz = q[1] - p[1], q[2] - p[2]
		local n = math.max(1, math.ceil(sqrt(dx * dx + dz * dz) / gap))
		for j = 0, n - 1 do table.insert(pts, { p[1] + dx * j / n, p[2] + dz * j / n }) end
	end
	return pts
end

-- Every body point must be on the paving (`allowed`, any shape) and keep `gap` from the obstacles.
-- Returns the smallest clearance (gap or more is clear), what it was, and the points off the paving.
-- Stops early once the clearance is below `stop`.
function S.check(v: sim.Vehicle, poses: { sim.State }, obstacles: { any }, allowed: { any }?, stop: number?)
	local mc, what, outside, firstOut = math.huge, "", 0, ""
	for i = 1, #poses do
		for _, poly in sim.bodies(v, poses[i]) do
			for _, p in perim(poly, 1.25) do
				for _, o in obstacles do
					local d = S.dist(p[1], p[2], o)
					if d < mc then mc, what = d, o.name or "?" end
				end
				if allowed then
					local ok = false
					for _, a in allowed do
						if S.inside(p[1], p[2], a) then ok = true break end
					end
					if not ok then
						outside += 1
						if firstOut == "" then firstOut = string.format("(%.1f, %.1f)", p[1], p[2]) end
					end
				end
				if stop and (mc < stop or outside > 0) then return mc, what, outside, firstOut end
			end
		end
	end
	return mc, what, outside, firstOut
end

-- A steady turn through `deg` degrees at `frac` of full lock ("L" or "R").
function S.arc(v: sim.Vehicle, dir: string, deg: number, frac: number)
	local k = frac * math.tan(v.steer) / v.wb
	return { d = rad(deg) / k, steer = (if dir == "L" then -1 else 1) * math.deg(math.atan(k * v.wb)) }
end

-- How a driver may steer through a turn of `deg`: one steady arc, or a tighter and a gentler arc in
-- either order, at 55-100% of full lock.
function S.plans(deg: number): { { { number } } }
	local out = {}
	for _, f1 in { 1, 0.85, 0.7, 0.55 } do
		table.insert(out, { { deg, f1 } })
		for _, f2 in { 1, 0.85, 0.7, 0.55 } do
			if f2 ~= f1 then
				for _, part in { 1 / 3, 2 / 3 } do
					table.insert(out, { { deg * part, f1 }, { deg * (1 - part), f2 } })
				end
			end
		end
	end
	return out
end

-- The program for a plan
function S.turn(v: sim.Vehicle, dir: string, plan: { { number } }): { any }
	local prog = {}
	for _, a in plan do table.insert(prog, S.arc(v, dir, a[1], a[2])) end
	return prog
end

-- Joins runs: the poses of `b` (which starts where `a` ends) after those of `a`.
function S.join(a: { sim.State }, b: { sim.State }): { sim.State }
	local out = table.clone(a)
	for i = 2, #b do table.insert(out, b[i]) end
	return out
end

-- The trailer's angle to the tractor, in degrees.
function S.kink(s: sim.State): number
	return math.deg(abs((s.th - s.ph + math.pi) % (2 * math.pi) - math.pi))
end

return S
