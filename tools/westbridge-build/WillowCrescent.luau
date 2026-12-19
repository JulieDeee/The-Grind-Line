--!nocheck
-- Willow Crescent's line: the one geometry World Development's street and Residential Development's
-- homes are both built to (2026-12-19). Plain Luau, no Roblox types, so it runs in Lune as well as in
-- ServerStorage.WestbridgeKit (tools/westbridge-build/README.md); points are { x, z } tables.
--
-- The line (ask B, agreed 2026-12-19, approved with the homes plan the same day) runs through the
-- ten points of the plan, tools/westbridge-plan/residential.luau. It is built as a road is set out:
-- the straight runs between the points stay exactly on the plan's line, and each bend is a circular
-- curve of RADIUS joining the two runs either side of a point (so the curve passes a little inside
-- each point: 1.2 to 3.8 studs, away from the homes). The two ends meet Market Street's north kerb
-- (z -1051) at the plan's slant (23 degrees off square at the west end, 38.5 at the east).
--
-- Across the line: asphalt HALF each side (two lanes of 8), then a sidewalk WALK wide each side (ask
-- C), 0.8 high like Westbridge's other sidewalks. + is the curve's left, which is the outside of
-- every bend: the homes' side. - is the inside: the neighbourhood park's.
--
-- What it gives:
--   WC.LENGTH, WC.at(s)        the point and unit direction s studs along the centre line (straight
--                              on past either end)
--   WC.closest(x, z)           s and the signed offset of the nearest point of the centre line
--   WC.LINE                    the centre line as a polyline, a point at least every stud on the
--                              bends: what Residential's distToLine measures to (SH.CRES)
--   WC.CUTS                    the kerb cuts on the homes' side (ask C), from DRIVEWAYS
--   WC.MOUTHS                  where the crescent meets Market Street: the corners, kerb ramps and
--                              the crossings
--   WC.stations(...)           where the street's pieces join

local WC = {}

WC.POINTS = { { -470, -1051 }, { -495, -1110 }, { -495, -1185 }, { -462, -1230 }, { -400, -1256 }, { -325, -1250 }, { -272, -1211 }, { -258, -1155 }, { -275, -1095 }, { -310, -1051 } }
WC.RADIUS = 60 -- each bend's centre-line radius
WC.HALF = 8 -- asphalt each side of the centre line
WC.WALK = 5 -- the sidewalk each side
WC.EDGE = WC.HALF + WC.WALK -- the sidewalk's back edge: 13 from the centre line
WC.RAMP = 1.5 -- at a kerb cut, the vehicles' ramp in the kerb side of the sidewalk (the rest stays level)
WC.STEP = math.rad(5) -- the most a bend turns between two of the street's pieces
-- Market Street (the greybox's, x -588 to 588): the north kerb and the north sidewalk's back edge
WC.MARKET_KERB, WC.MARKET_BACK = -1051, -1056

-- Residential's driveways (residential-to-world-kerb-cuts.md, 2026-12-19, from
-- tools/westbridge-plan/residential.luau at 1985c47): where each driveway's middle line meets the
-- plan's asphalt edge, and the way it runs toward the street. Each is 10 wide; its cut is 12, square
-- to the driveway (1 of slope each side). Homes 2 and 3 sit side by side: one cut 24 long.
WC.DRIVEWAYS = {
	{ home = 1, q = { -503.0, -1115.0 }, f = { 1, 0 } },
	{ home = 2, q = { -503.0, -1173.0 }, f = { 1, 0 } },
	{ home = 3, q = { -503.0, -1185.0 }, f = { 1, 0 } },
	{ home = 4, q = { -473.2, -1227.6 }, a = 29.5 },
	{ home = 5, q = { -397.0, -1263.5 }, f = { 0, 1 } },
	{ home = 6, q = { -363.0, -1261.0 }, f = { 0, 1 } },
	{ home = 7, q = { -278.5, -1225.3 }, a = 127.8 },
	{ home = 8, q = { -259.5, -1192.0 }, f = { -1, 0 } },
	{ home = 9, q = { -258.0, -1127.0 }, f = { -1, 0 } },
}
WC.DRIVE_HALF = 6 -- half a cut, square to its driveway

-- The corners at Market Street: the kerb's radius where the crescent meets the street at an obtuse
-- angle and where it meets it at an acute one (smaller, so the sidewalk's tip keeps its width)
WC.CORNER_R = { obtuse = 10, acute = 6 }
WC.KERB_RAMP = { wide = 3, deep = 2 } -- a pedestrians' kerb ramp at each end of a crossing
-- The greybox's neighbourhood park (x -455..-285, z -1225..-1095, a planning slab 0.4 high) reaches
-- into the crescent once its north side is 12 south; until the park is designed it is cut back to
-- this, 1 clear of the inner sidewalk everywhere (crescent-checks.luau finds it)
WC.PARK = { x0 = -454, z0 = -1215, x1 = -302, z1 = -1095 }

----------------------------------------------------------------------------------------------------
-- 2D helpers
----------------------------------------------------------------------------------------------------
local function sub(a, b) return { a[1] - b[1], a[2] - b[2] } end
local function add(a, b) return { a[1] + b[1], a[2] + b[2] } end
local function mul(a, k) return { a[1] * k, a[2] * k } end
local function dot(a, b) return a[1] * b[1] + a[2] * b[2] end
local function len(a) return math.sqrt(a[1] * a[1] + a[2] * a[2]) end
local function unit(a) local l = len(a); return { a[1] / l, a[2] / l } end
local function left(d) return { d[2], -d[1] } end -- north is -z, east +x: left of north is west
local function cross(a, b) return a[1] * b[2] - a[2] * b[1] end -- > 0: b turns right of a
WC.sub, WC.add, WC.mul, WC.dot, WC.len, WC.unit, WC.left = sub, add, mul, dot, len, unit, left

----------------------------------------------------------------------------------------------------
-- The alignment: straight runs and circular bends
----------------------------------------------------------------------------------------------------
local P = WC.POINTS
local elems = {}
do
	local s = 0
	local from = P[1]
	local function line(a, b)
		local l = len(sub(b, a))
		if l > 1e-6 then
			table.insert(elems, { kind = "line", a = a, d = unit(sub(b, a)), s0 = s, len = l })
			s += l
		end
	end
	WC.BENDS = {}
	for i = 2, #P - 1 do
		local u0, u1 = unit(sub(P[i], P[i - 1])), unit(sub(P[i + 1], P[i]))
		local theta = math.acos(math.clamp(dot(u0, u1), -1, 1))
		local R = WC.RADIUS
		local T = R * math.tan(theta / 2)
		local A, B = sub(P[i], mul(u0, T)), add(P[i], mul(u1, T))
		local right = cross(u0, u1) > 0
		local c = right and add(A, mul({ -u0[2], u0[1] }, R)) or add(A, mul(left(u0), R))
		line(from, A)
		local a0 = math.atan2(A[2] - c[2], A[1] - c[1])
		table.insert(elems, { kind = "arc", c = c, r = R, a0 = a0, sweep = right and theta or -theta, s0 = s, len = R * theta })
		table.insert(WC.BENDS, {
			point = i, turn = math.deg(theta), tangent = T, right = right,
			inside = R / math.cos(theta / 2) - R, -- how far inside the point the curve passes
			s0 = s, s1 = s + R * theta,
		})
		s += R * theta
		from = B
	end
	line(from, P[#P])
	WC.LENGTH = s
end
WC.ELEMENTS = elems

-- The point and unit direction s along the centre line (straight on past either end).
function WC.at(s)
	if s <= 0 then
		local e = elems[1]
		return add(e.a, mul(e.d, s)), e.d
	end
	for _, e in elems do
		if s <= e.s0 + e.len + 1e-9 then
			local t = s - e.s0
			if e.kind == "line" then return add(e.a, mul(e.d, t)), e.d end
			local a = e.a0 + e.sweep * t / e.len
			local k = e.sweep > 0 and 1 or -1
			return { e.c[1] + e.r * math.cos(a), e.c[2] + e.r * math.sin(a) }, { -math.sin(a) * k, math.cos(a) * k }
		end
	end
	local e = elems[#elems]
	return add(e.a, mul(e.d, s - e.s0)), e.d
end

-- A point `off` across the line at s (+ the homes' side).
function WC.offset(s, off)
	local p, d = WC.at(s)
	return add(p, mul(left(d), off)), d
end

-- The nearest point of the centre line, straight on past either end: s, the signed offset (+ left)
-- and the distance.
function WC.closest(x, z)
	local p = { x, z }
	local bestD, bestS, bestOff = math.huge, 0, 0
	for k, e in elems do
		local s
		if e.kind == "line" then
			local lo = k == 1 and -math.huge or 0
			local hi = k == #elems and math.huge or e.len
			s = e.s0 + math.clamp(dot(sub(p, e.a), e.d), lo, hi)
		else
			local a = math.atan2(z - e.c[2], x - e.c[1])
			local t = (a - e.a0) / e.sweep -- 0..1 along the bend, with the angle unwrapped
			local best = math.huge
			for _, w in { -2, -1, 0, 1, 2 } do
				local tt = (a + w * 2 * math.pi - e.a0) / e.sweep
				if math.abs(tt - 0.5) < best then best, t = math.abs(tt - 0.5), tt end
			end
			s = e.s0 + math.clamp(t, 0, 1) * e.len
		end
		local q, d = WC.at(s)
		local dist = len(sub(p, q))
		if dist < bestD then bestD, bestS, bestOff = dist, s, dot(sub(p, q), left(d)) end
	end
	return bestS, bestOff, bestD
end

-- The centre line as a polyline (each straight run's ends, a point at least every stud on a bend).
do
	local line = { (WC.at(0)) }
	for _, e in elems do
		local n = e.kind == "line" and 1 or math.max(2, math.ceil(e.len))
		for k = 1, n do
			table.insert(line, (WC.at(e.s0 + e.len * k / n)))
		end
	end
	WC.LINE = line
end

----------------------------------------------------------------------------------------------------
-- The kerb cuts (ask C): each driveway's two edges, 6 either side of its middle line, met with the
-- kerb; the cut runs between them along the line (merged where two cuts touch)
----------------------------------------------------------------------------------------------------
-- Where the line q + t f meets the offset `off` (bisection on t; f points toward the street).
local function meet(q, f, off)
	local lo, hi = -40, 40
	local function g(t)
		local p = add(q, mul(f, t))
		local _, o = WC.closest(p[1], p[2])
		return o - off
	end
	for _ = 1, 60 do
		local mid = (lo + hi) / 2
		if g(mid) > 0 then lo = mid else hi = mid end
	end
	local t = (lo + hi) / 2
	return add(q, mul(f, t)), t
end
WC.meet = meet

do
	local cuts = {}
	for _, dw in WC.DRIVEWAYS do
		local f = dw.f or { math.cos(math.rad(dw.a)), math.sin(math.rad(dw.a)) }
		dw.dir = f
		local side = { -f[2], f[1] }
		local ss = {}
		for _, e in { -WC.DRIVE_HALF, WC.DRIVE_HALF } do
			local p = meet(add(dw.q, mul(side, e)), f, WC.HALF)
			table.insert(ss, (WC.closest(p[1], p[2])))
		end
		local kerb, tk = meet(dw.q, f, WC.HALF)
		local back, tb = meet(dw.q, f, WC.EDGE)
		dw.kerb, dw.back, dw.tKerb, dw.tBack = kerb, back, tk, tb
		dw.s = (WC.closest(kerb[1], kerb[2]))
		table.insert(cuts, { s0 = math.min(ss[1], ss[2]), s1 = math.max(ss[1], ss[2]), homes = { dw.home } })
	end
	table.sort(cuts, function(a, b) return a.s0 < b.s0 end)
	local merged = {}
	for _, c in cuts do
		local last = merged[#merged]
		if last and c.s0 <= last.s1 + 0.5 then
			last.s1 = math.max(last.s1, c.s1)
			table.insert(last.homes, c.homes[1])
		else
			table.insert(merged, c)
		end
	end
	WC.CUTS = merged
end

----------------------------------------------------------------------------------------------------
-- The mouths at Market Street. Each end has two corners (the homes' side +1, the park's side -1):
-- Market's north kerb (z -1051) and the crescent's kerb, joined by a curve of radius r; the sidewalk
-- round it (Market's and the crescent's, meeting); a kerb ramp where the crossing along Market's
-- sidewalk meets the curve. The crossing (a zebra) runs across the mouth on Market's sidewalk line.
----------------------------------------------------------------------------------------------------
local function cornerOf(base, d, n, side, sBase, sSign)
	local o = WC.HALF * side
	local b0 = add(base, mul(n, o)) -- the crescent's kerb, on this side, at the end
	local nb = mul(n, side) -- into this side's sidewalk
	local na = { 0, -1 } -- into Market's north sidewalk
	local K = add(b0, mul(d, (WC.MARKET_KERB - b0[2]) / d[2])) -- the kerbs' meeting point
	local dirA = { nb[1] > 0 and 1 or -1, 0 } -- along Market's kerb, away from the mouth
	local alpha = math.deg(math.acos(math.clamp(dot(dirA, d), -1, 1)))
	local r = alpha >= 90 and WC.CORNER_R.obtuse or WC.CORNER_R.acute
	local O = { 0, WC.MARKET_KERB + na[2] * r }
	O[1] = b0[1] + (r - (O[2] - b0[2]) * nb[2]) / nb[1]
	local TA = { O[1], WC.MARKET_KERB } -- where the curve leaves Market's kerb
	local TB = sub(O, mul(nb, r)) -- where it joins the crescent's
	local PA = { O[1], WC.MARKET_BACK }
	local PB = add(TB, mul(nb, WC.WALK))
	local b5 = add(b0, mul(nb, WC.WALK))
	local Kb = add(b5, mul(d, (WC.MARKET_BACK - b5[2]) / d[2])) -- the sidewalks' back corner
	local aA = math.atan2(TA[2] - O[2], TA[1] - O[1])
	local aB = math.atan2(TB[2] - O[2], TB[1] - O[1])
	local sweep = aB - aA -- the short way round
	while sweep > math.pi do sweep -= 2 * math.pi end
	while sweep < -math.pi do sweep += 2 * math.pi end
	-- the crossing's middle line (Market's sidewalk's) meets the curve at F
	local zc = (WC.MARKET_KERB + WC.MARKET_BACK) / 2
	local aF
	for _, a in { math.asin((zc - O[2]) / r), math.pi - math.asin((zc - O[2]) / r) } do
		local t = a - aA
		while t > math.pi do t -= 2 * math.pi end
		while t < -math.pi do t += 2 * math.pi end
		if t / sweep >= 0 and t / sweep <= 1 then aF = aA + t end
	end
	assert(aF, "WillowCrescent: the crossing misses a corner's curve")
	local F = { O[1] + r * math.cos(aF), O[2] + r * math.sin(aF) }
	local into = unit(sub(O, F)) -- square to the curve, into the sidewalk
	local along = { -into[2], into[1] }
	local h = WC.KERB_RAMP.wide / 2
	local L1, L2 = add(F, mul(along, -h)), add(F, mul(along, h))
	local ramp = { L1 = L1, L2 = L2, T1 = add(L1, mul(into, WC.KERB_RAMP.deep)), T2 = add(L2, mul(into, WC.KERB_RAMP.deep)), into = into }
	-- (the sidewalk's depth at the tip: the curve's middle to the back corner)
	local mid = aA + sweep / 2
	local M = { O[1] + r * math.cos(mid), O[2] + r * math.sin(mid) }
	return {
		side = side, alpha = alpha, r = r, K = K, O = O, TA = TA, TB = TB, PA = PA, PB = PB, Kb = Kb,
		aA = aA, sweep = sweep, aF = aF, F = F, ramp = ramp, tip = len(sub(Kb, M)),
		sK = sBase + sSign * dot(sub(K, b0), d), -- the cross-section through K
		sTB = sBase + sSign * dot(sub(TB, b0), d), -- where this side's sidewalk starts
		onArc = function(a) return { O[1] + r * math.cos(a), O[2] + r * math.sin(a) } end,
	}
end

do
	local mouths = {}
	for _, e in { { "West", 0, 1 }, { "East", WC.LENGTH, -1 } } do
		local sBase, sSign = e[2], e[3]
		local base, dir = WC.at(sBase)
		local d = mul(dir, sSign) -- into the crescent
		local n = left(dir) -- the line's left (+ the homes' side)
		local m = { name = e[1], base = base, d = d, n = n, sSign = sSign, corners = {} }
		for _, side in { 1, -1 } do
			m.corners[side] = cornerOf(base, d, n, side, sBase, sSign)
		end
		-- the asphalt band starts where both kerbs are past Market's kerb; between there and Market's
		-- kerb, the mouth's asphalt
		local sK = { m.corners[1].sK, m.corners[-1].sK }
		m.sBand = sSign > 0 and math.max(sK[1], sK[2]) or math.min(sK[1], sK[2])
		-- the exit lane (traffic drives on the right): the homes' side at the west end, the park's
		-- at the east
		m.exitSide = sSign > 0 and 1 or -1
		mouths[e[1]] = m
	end
	WC.MOUTHS = mouths
end

----------------------------------------------------------------------------------------------------
-- Where the street's pieces join: every element's ends, each bend in steps of at most STEP, the cuts'
-- ends, the bands' ends at the mouths, and any `extra`; sorted, with near-duplicates dropped
----------------------------------------------------------------------------------------------------
function WC.stations(extra)
	-- fixed: where something starts or stops (kept exactly); soft: the steps round a bend (dropped
	-- where a fixed one is within half a stud)
	local fixed, soft = {}, {}
	for _, e in elems do
		table.insert(fixed, e.s0)
		table.insert(fixed, e.s0 + e.len)
		if e.kind == "arc" then
			local n = math.ceil(math.abs(e.sweep) / WC.STEP)
			for k = 1, n - 1 do table.insert(soft, e.s0 + e.len * k / n) end
		end
	end
	for _, c in WC.CUTS do
		table.insert(fixed, c.s0)
		table.insert(fixed, c.s1)
	end
	for _, m in WC.MOUTHS do
		table.insert(fixed, m.sBand)
		for _, c in m.corners do table.insert(fixed, c.sTB) end
	end
	for _, x in extra or {} do table.insert(fixed, x) end
	local all = {}
	for _, x in fixed do table.insert(all, { x, true }) end
	for _, x in soft do
		local near = false
		for _, f in fixed do
			if math.abs(f - x) < 0.5 then near = true end
		end
		if not near then table.insert(all, { x, false }) end
	end
	table.sort(all, function(a, b) return a[1] < b[1] end)
	local out = {}
	for _, x in all do
		if #out == 0 or x[1] - out[#out] > 0.02 then table.insert(out, x[1]) end
	end
	return out
end

----------------------------------------------------------------------------------------------------
-- The pieces, as plain geometry (the builder makes the parts; crescent-checks.luau rasterises them)
----------------------------------------------------------------------------------------------------
WC.ST = WC.stations()
WC.INDEX = {}
for i, s in WC.ST do WC.INDEX[s] = i end
WC.LOW = 0.01 -- pieces stand 0, 0.01 or 0.02 lower in turn (neighbours overlap on a bend's inside)

-- At station i, how far a band `w` wide at offset `off` must reach past the station so the outside
-- of a bend has no gap (half its width times the tangent of half the turn; nothing on a straight)
local function reach(i, off, w)
	local ST = WC.ST
	if i <= 1 or i >= #ST then return 0 end
	local a, b, c = WC.offset(ST[i - 1], off), WC.offset(ST[i], off), WC.offset(ST[i + 1], off)
	local u0, u1 = unit(sub(b, a)), unit(sub(c, b))
	local turn = math.acos(math.clamp(dot(u0, u1), -1, 1))
	if turn < 1e-4 then return 0 end
	return w / 2 * math.tan(turn / 2) + 0.02
end

-- The piece of band a..b (+ the homes' side) between stations i and i + 1: its middle, the way it
-- runs (unit), its length along that and width across; low: the 0.01 it stands lower
function WC.piece(i, a, b)
	local ST = WC.ST
	local w, mid = math.abs(b - a), (a + b) / 2
	local p0, p1 = WC.offset(ST[i], mid), WC.offset(ST[i + 1], mid)
	local u = unit(sub(p1, p0))
	local e0, e1 = reach(i, mid, w), reach(i + 1, mid, w)
	return {
		c = add(mul(add(p0, p1), 0.5), mul(u, (e1 - e0) / 2)),
		u = u, length = len(sub(p1, p0)) + e0 + e1, width = w,
		-- three heights in turn, so a piece never shares its height with the next two (beside a short
		-- piece, a piece's inside corner can reach the one after it)
		low = (i % 3) * WC.LOW,
	}
end

-- The piece between stations i and i + 1 is inside this kerb cut (or nil)
function WC.cutAt(i)
	local m = (WC.ST[i] + WC.ST[i + 1]) / 2
	for _, c in WC.CUTS do
		if m > c.s0 and m < c.s1 then return c end
	end
	return nil
end

-- The bands: { name, from station, to station, a, b, kind } (kind "walk", "road", "ramp")
do
	local W, E = WC.MOUTHS.West, WC.MOUTHS.East
	WC.BANDS = {
		{ "Road", W.sBand, E.sBand, -WC.HALF, WC.HALF, "road" },
		{ "ParkSide", W.corners[-1].sTB, E.corners[-1].sTB, -WC.EDGE, -WC.HALF, "walk" },
		{ "HomesSide", W.corners[1].sTB, E.corners[1].sTB, WC.HALF, WC.EDGE, "walk", skipCuts = true },
	}
end

-- A corner's flat pieces as polygons (fans from their first point): the road round the curve; the
-- sidewalk round it in three pieces either side of and behind the kerb ramp; and the ramp
function WC.cornerPolys(c)
	local function arcPts(f0, f1, steps)
		local out = {}
		for k = 0, steps do table.insert(out, c.onArc(c.aA + c.sweep * (f0 + (f1 - f0) * k / steps))) end
		return out
	end
	local function fracOf(p)
		local a = math.atan2(p[2] - c.O[2], p[1] - c.O[1])
		local t = a - c.aA
		while t > math.pi do t -= 2 * math.pi end
		while t < -math.pi do t += 2 * math.pi end
		return t / c.sweep
	end
	local fill = { c.K }
	for _, p in arcPts(0, 1, 8) do table.insert(fill, p) end
	local r = c.ramp
	local LA, LB, TA, TB = r.L1, r.L2, r.T1, r.T2
	if fracOf(LA) > fracOf(LB) then LA, LB, TA, TB = LB, LA, TB, TA end
	local fA, fB = math.clamp(fracOf(LA), 0, 1), math.clamp(fracOf(LB), 0, 1)
	local sideA = { TA, LA }
	for _, p in arcPts(fA, 0, 4) do table.insert(sideA, p) end
	table.insert(sideA, c.PA)
	table.insert(sideA, c.Kb)
	local sideB = { TB, c.Kb, c.PB }
	for _, p in arcPts(1, fB, 4) do table.insert(sideB, p) end
	table.insert(sideB, LB)
	return {
		road = { fill },
		walk = { sideA, sideB, { TA, TB, c.Kb } },
		ramp = { LA, LB, TB, TA },
	}
end

-- The mouth's own asphalt: Market's kerb to the band's first piece
function WC.mouthQuad(m)
	return { m.corners[1].K, m.corners[-1].K, WC.offset(m.sBand, -WC.HALF), WC.offset(m.sBand, WC.HALF) }
end

return WC
