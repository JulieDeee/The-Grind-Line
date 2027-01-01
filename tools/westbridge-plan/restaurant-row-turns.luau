--!nocheck
-- (Restaurant Row, site 17: DOWNTOWN_SITES_17_18_22.md 1.1 "Behind", picture 48; Julie's yes 2026-12-31) Does the
-- game's cargo van get in off the boulevard, into and out of the three bays, and out by the new drive?
-- (Transportation & Logistics, before World Development builds the lane.)
--   lune run tools/westbridge-plan/restaurant-row-turns
-- Every move is searched: where the van sets off, how hard it steers and how far; the roomiest run is kept.
--   TYRES stay on the paving, the kerbs drawn as picture 48 has them (the yards' concrete is level with the lane).
--   THE BODY keeps clear of walls, bins and bikes. It may pass over a kerb, as a van's nose does.
-- Studs; x east, z south (north is -z); heading 0 east, 90 south.
local sim = require("./truck-sim")
local grid = require("./road-grid")

local function vehicle(name, w, fo, wb, ro, ctr)
	return { name = name, w = w, fo = fo, wb = wb, ro = ro, ctr = ctr, length = fo + wb + ro, steer = math.asin(wb / ctr) }
end
-- VEHICLE_LIBRARY.md: the cargo van as measured, and the compact courier van (7.0 with its mirrors)
local VAN = vehicle("cargo van", 8.73, 3.48, 12.12, 4.27, 20.3)
local COURIER = vehicle("courier van", 7.0, 3.0, 11.0, 3.0, 20)

-- What picture 48 draws, and the options tried
local DRAWN = {
	lane = { -862, -851 }, -- the service lane
	flare = { 0, 0 }, -- the boulevard mouth's south corner cut back: this far along the lane, this far along the boulevard
	drive = { 196, 212 },
	corner = 0, -- the lane's inside corner at the drive, cut back
	strip = 0, -- the planted strip beside the drive (x 190 to 196) starts this much further north of the lane
	mouth = 0, -- the drive's two corners at Commerce Way, cut back
	bay = { -871, -862 },
	bays = { { "coffee shop and bakery", 58, 80 }, { "trattoria", 110.5, 132.5 }, { "grill", 150.5, 172.5 } },
}
local BINS = { { 41.5, 48.5 }, { 101.5, 108.5 }, { 141.5, 148.5 }, { 181.5, 188.5 } } -- z -871.5 to -867.5
local BIKES = { { 55.5, 57.5 }, { 85.5, 87.5 }, { 137.5, 139.5 }, { 177.5, 179.5 } } -- z -871.5 to -866.5

local function with(o)
	local t = table.clone(DRAWN)
	for k, v in o or {} do t[k] = v end
	return t
end
local function inside(x, z, x0, x1, z0, z1) return x >= x0 and x <= x1 and z >= z0 and z <= z1 end

-- Where tyres may go: nil, or what stands in the way
local function ground(D)
	local L0, L1 = D.lane[1], D.lane[2]
	return function(x, z)
		if inside(x, z, 3, 24, -900, -791) then return nil end -- the boulevard's northbound half
		if x < 3 and z < -791 then return "the median" end
		if inside(x, z, -300, 400, -786, -754) then return nil end -- Commerce Way
		if inside(x, z, 24, D.drive[2], L0, L1) then return nil end -- the lane
		if inside(x, z, D.drive[1], D.drive[2], -874, -786) then return nil end -- the drive
		if inside(x, z, 40, 190, -872, L0) then return nil end -- the back yards
		if D.flare[1] > 0 and inside(x, z, 24, 24 + D.flare[1], L1, L1 + D.flare[2]) and (x - 24) / D.flare[1] + (z - L1) / D.flare[2] <= 1 then return nil end
		if D.strip > 0 and inside(x, z, 190, 196, L0 - D.strip, L0) then return nil end
		if D.corner > 0 and inside(x, z, D.drive[1] - D.corner, D.drive[1], L1, L1 + D.corner) and (D.drive[1] - x) + (z - L1) <= D.corner then return nil end
		if D.mouth > 0 and z >= -786 - D.mouth and z <= -786 then
			local up = -786 - z
			if x < D.drive[1] and (D.drive[1] - x) + up <= D.mouth then return nil end
			if x > D.drive[2] and (x - D.drive[2]) + up <= D.mouth then return nil end
		end
		if z > L1 and z < -791 and x < D.drive[1] then return "the lane's south kerb" end
		if z < L0 and x < 40 then return "the corner strip's kerb" end
		if x > D.drive[2] and z < -791 then return "the drive's east walk" end
		if z >= -791 and z <= -786 then return "Commerce Way's walk" end
		return "a kerb"
	end
end
-- What the body may not touch
local function solid(D)
	local shut = D.shut -- the back yards closed for a job (Config/WorkBarriers), up to this z
	return function(x, z)
		if inside(x, z, 40, 190, -905, -872) then return "the back wall" end
		if inside(x, z, 45, 190, -850, -797) then return "site 34" end
		if shut and inside(x, z, 40, 190, -872, shut) then return "the closed yards" end
		if z >= -871.5 and z <= -866.5 then
			for _, b in BIKES do if x >= b[1] and x <= b[2] then return "a bike stop" end end
			if z <= -867.5 then for _, b in BINS do if x >= b[1] and x <= b[2] then return "the bins" end end end
		end
		return nil
	end
end

local function points(v)
	local ty, bd = {}, {}
	local half = v.w / 2 - 0.4
	for _, ax in { 0, v.wb } do
		for _, a in { ax - 1.2, ax + 1.2 } do for _, s in { -half, half } do table.insert(ty, { a, s }) end end
	end
	for i = 0, math.ceil(v.length) do
		local a = math.min(i, v.length) - v.ro
		for _, s in { -v.w / 2, v.w / 2 } do table.insert(bd, { a, s }) end
	end
	for s = -v.w / 2 + 1, v.w / 2 - 1, 1 do table.insert(bd, { -v.ro, s }) table.insert(bd, { v.length - v.ro, s }) end
	return ty, bd
end
local function site(D)
	return grid.new(0, -890, 260, -745, 0.25, ground(D) :: any), grid.new(0, -890, 260, -745, 0.25, solid(D) :: any)
end
-- The nearest a run comes: tyres to a kerb, the body to something solid, and which
local function measure(v, poses, G, S, give)
	local ty, bd = points(v)
	local t, tw, b, bw = math.huge, "", math.huge, ""
	for i = 1, #poses do
		local p = poses[i]
		local c, s = math.cos(p.th), math.sin(p.th)
		for _, q in ty do
			local d, w = G:dist(p.x + c * q[1] - s * q[2], p.z + s * q[1] + c * q[2])
			if d < t then t, tw = d, w end
		end
		if t < give then return t, tw, b, bw end
		for _, q in bd do
			local d, w = S:dist(p.x + c * q[1] - s * q[2], p.z + s * q[1] + c * q[2])
			if d < b then b, bw = d, w end
		end
		if b < give then return t, tw, b, bw end
	end
	return t, tw, b, bw
end

-- A turn of 90 from heading h, right (side 1) or left (-1): steer to `over` past the new heading, then ease back. With
-- `over` below 0: steer hard to that much short of it, then finish gently (what a driver does into a narrow lane).
local function turn(v, h, side, d1, over, d2)
	local start = sim.pose(0, 0, h)
	if over < 0 then
		return sim.run(v, start, { { d = 14 }, { d = v.wb / math.tan(d1) * math.rad(90 + over), steer = side * math.deg(d1) },
			{ d = v.wb / math.tan(d2) * math.rad(-over), steer = side * math.deg(d2) }, { d = 14 } }, 0.5)
	end
	return sim.run(v, start, { { d = 14 }, { d = v.wb / math.tan(d1) * math.rad(90 + over), steer = side * math.deg(d1) },
		{ d = v.wb / math.tan(d2) * math.rad(over), steer = -side * math.deg(d2) }, { d = 14 } }, 0.5)
end
local function shifted(poses, dx, dz)
	local out = table.create(#poses)
	for i, p in poses do out[i] = { x = p.x + dx, z = p.z + dz, th = p.th, ph = p.ph } end
	return out
end
local OVERS = { -50, -40, -30, -20, -10, 0, 5, 10, 15, 20, 25, 30, 35 }
-- from: the lines it may set off on; to: the lines it may end on. `line(first, last)` gives the shift.
local function bestTurn(v, h, side, from, to, place, G, S)
	local best
	for _, k in { 0.7, 0.85, 1 } do
		for _, over in OVERS do
			for _, k2 in if over == 0 then { 1 } elseif over < 0 then { 0.15, 0.25, 0.4 } else { 0.6, 1 } do
				local base = turn(v, h, side, v.steer * k, over, v.steer * k2)
				for _, f in from do
					for _, e in to do
						local dx, dz = place(base, f, e)
						local poses = shifted(base, dx, dz)
						local t, tw, b, bw = measure(v, poses, G, S, best and best.score or 0.01)
						local score = math.min(t, b)
						if score > (best and best.score or 0) then best = { score = score, t = t, tw = tw, b = b, bw = bw, from = f, to = e, lock = k, over = over, poses = poses } end
					end
				end
			end
		end
	end
	return best
end
local function range(a, b, s) local t = {} for x = a, b + 1e-6, s do table.insert(t, x) end return t end
local function say(what, r)
	if not r then print(string.format("  NO    %s", what)) return end
	print(string.format("  %s  %s: tyres %.1f from %s; body %s", if r.score >= 0.5 then "yes " else "TIGHT", what, r.t, r.tw,
		if r.b < 90 then string.format("%.1f from %s", r.b, r.bw) else "clear"))
end

-- 1. In from the boulevard. It sets off in its own lane (x 3.5 to 19.8), its body inside it.
local function enter(v, D, G, S)
	return bestTurn(v, -90, 1, range(3.5 + v.w / 2 + 0.3, 19.8 - v.w / 2, 0.75), range(D.lane[1] + v.w / 2 - 1, D.lane[2] - v.w / 2 + 0.5, 0.5), function(p, f, e)
		return f - p[1].x, e - p[#p].z
	end, G, S)
end
-- 2. The bays. Parked straight, its side 0.2 inside the lane's edge. Out: forward, right then left. In: the same
-- backwards (drive past, then reverse in), or forwards (left then right).
local function sMove(v, x, z, shift, d1, s1, d2)
	-- two arcs of opposite lock whose turns cancel, with s1 straight between
	local sg = if shift > 0 then 1 else -1
	local r1, r2 = v.wb / math.tan(d1), v.wb / math.tan(d2)
	local lo, hi = 0, math.rad(80)
	for _ = 1, 40 do
		local a = (lo + hi) / 2
		if (r1 + r2) * (1 - math.cos(a)) + s1 * math.sin(a) < math.abs(shift) then lo = a else hi = a end
	end
	return sim.run(v, sim.pose(x, z, 0), { { d = r1 * lo, steer = sg * math.deg(d1) }, { d = s1 }, { d = r2 * lo, steer = -sg * math.deg(d2) }, { d = 6 } }, 0.5), math.deg(lo)
end
local function bayOut(v, D, bay, G, S)
	local best
	for _, x in range(bay[2] + v.ro + 0.3, bay[3] - v.wb - v.fo - 0.3, 0.5) do
		for _, z in range(D.bay[1] + v.w / 2 + 0.05, D.bay[2] - v.w / 2 + 0.05, 0.1) do
			for _, k1 in { 0.4, 0.6, 0.8, 1 } do for _, k2 in { 0.4, 0.6, 0.8, 1 } do for _, s1 in { 0, 2, 4, 8 } do
				for _, to in range(D.lane[1] + v.w / 2, D.lane[2] - v.w / 2 + 0.5, 0.5) do
					local poses, a = sMove(v, x, z, to - z, v.steer * k1, s1, v.steer * k2)
					local t, tw, b, bw = measure(v, poses, G, S, best and best.score or 0.01)
					local score = math.min(t, b)
					if score > (best and best.score or 0) then best = { score = score, t = t, tw = tw, b = b, bw = bw, x = x, z = z, to = to, a = a, poses = poses } end
				end
			end end end
		end
	end
	return best
end
local function bayInForward(v, D, bay, G, S)
	local best
	for _, z in range(D.bay[1] + v.w / 2 + 0.05, D.bay[2] - v.w / 2 + 0.05, 0.1) do
		for _, k1 in { 0.2, 0.4, 0.6, 0.8, 1 } do for _, k2 in { 0.2, 0.4, 0.6, 0.8, 1 } do for _, s1 in { 0, 4, 8, 16 } do
			for _, from in range(D.lane[1] + v.w / 2, D.lane[2] - v.w / 2 + 0.5, 0.5) do
				local base = sMove(v, 0, from, z - from, v.steer * k1, s1, v.steer * k2)
				local poses = shifted(base, bay[3] - v.wb - v.fo - 0.3 - base[#base].x, 0)
				local t, tw, b, bw = measure(v, poses, G, S, best and best.score or 0.01)
				local score = math.min(t, b)
				if score > (best and best.score or 0) then best = { score = score, t = t, tw = tw, b = b, bw = bw, poses = poses } end
			end
		end end end
	end
	return best
end
-- 3. Out of the lane into the drive, heading for Commerce Way (`x1`: how far east it may use)
local function toDrive(v, D, x1, G, S)
	return bestTurn(v, 0, 1, range(D.lane[1] + v.w / 2 - 0.5, D.lane[2] - v.w / 2 + 0.5, 0.5), range(D.drive[1] + v.w / 2 - 0.5, x1 - v.w / 2 + 0.5, 0.5), function(p, f, e)
		return e - p[#p].x, f - p[1].z
	end, G, S)
end
-- 4. The drive and Commerce Way: its near lane runs west (z -781.6 to -770.5), its far lane east (-769.5 to -758.4).
-- `x0`, `x1`: the part of the drive used. Out heads south, in heads north.
local NEAR, FAR = { -781.6, -770.5 }, { -769.5, -758.4 }
local function lanes(v, band) return range(band[1] + v.w / 2, band[2] - v.w / 2, 0.5) end
local function drive(v, x0, x1)
	if x1 - x0 < v.w + 0.4 then return { (x0 + x1) / 2 } end
	return range(x0 + v.w / 2 + 0.2, x1 - v.w / 2 - 0.2, 0.5)
end
local function out(v, side, x0, x1, G, S)
	return bestTurn(v, 90, side, drive(v, x0, x1), lanes(v, if side == 1 then NEAR else FAR), function(p, f, e)
		return f - p[1].x, e - p[#p].z
	end, G, S)
end
local function into(v, side, x0, x1, G, S)
	return bestTurn(v, if side == 1 then 180 else 0, side, lanes(v, if side == 1 then NEAR else FAR), drive(v, x0, x1), function(p, f, e)
		return e - p[#p].x, f - p[1].z
	end, G, S)
end

local VANS = { VAN, COURIER }
local function theLane(D, title)
	print("\n== " .. title)
	local G, S = site(D)
	for _, v in VANS do
		print(string.format(" the %s, %.1f x %.1f", v.name, v.length, v.w))
		say("in from the boulevard", enter(v, D, G, S))
		say("lane to the drive, using all of it", toDrive(v, D, D.drive[2], G, S))
	end
end
local function theBays(D, title)
	print("\n== " .. title)
	local G, S = site(D)
	for _, v in VANS do
		print(string.format(" the %s", v.name))
		for _, b in D.bays do
			say(b[1] .. ": reversed in, driven out", bayOut(v, D, b, G, S))
			say(b[1] .. ": driven in nose first", bayInForward(v, D, b, G, S))
		end
	end
end
local function theDrive(D, title)
	print("\n== " .. title)
	local G, S = site(D)
	local a, b = D.drive[1], D.drive[2]
	local m = (a + b) / 2
	for _, v in VANS do
		print(string.format(" the %s", v.name))
		say("out, right (west), all of the drive", out(v, 1, a, b, G, S))
		say("out, left (east), all of the drive", out(v, -1, a, b, G, S))
		say("in, right, all of the drive", into(v, 1, a, b, G, S))
		say("in, left, all of the drive", into(v, -1, a, b, G, S))
		say("out, right, on its own half", out(v, 1, a, m, G, S))
		say("in, right, on its own half", into(v, 1, m, b, G, S))
	end
	print(string.format(" side by side: two cargo vans need %.1f with 0.5 between and at each side, two courier vans %.1f; the drive is %d",
		2 * VAN.w + 1.5, 2 * COURIER.w + 1.5, b - a))
end
theLane(DRAWN, "the lane as drawn (picture 48)")
theBays(DRAWN, "the bays as drawn")
theDrive(DRAWN, "the drive as drawn")
-- The smallest change that makes all of it work: three kerbs. The lane, the bays and the drive stay as drawn.
local FIX = with({ flare = { 16, 4 }, corner = 3, strip = 3 })
theLane(FIX, "the lane with the three kerbs moved")
theBays(FIX, "the bays with the three kerbs moved")
-- The back yards closed while they're washed (Gameplay's Row Back Yards, 2027-01-01): the lane beside the barrier
for _, shut in { -862, -863 } do
	theLane(with({ flare = { 16, 4 }, corner = 3, strip = 3, shut = shut }), "the same, the back yards closed up to z " .. shut)
end
