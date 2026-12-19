--!nocheck
-- Willow Crescent (asks B and C), checked before building: the line World Development builds
-- (tools/westbridge-build/WillowCrescent.luau) against the plan's, the homes, the greybox and the
-- streets round it; the kerb cuts at Residential's driveways; the corners at Market Street.
-- Prints the as-built list for Residential (where each driveway now meets the kerb and the sidewalk's
-- back edge). Read-only.
--   lune run tools/westbridge-plan/crescent-checks
local WC = require("../westbridge-build/WillowCrescent")

local sub, add, mul, dot, len = WC.sub, WC.add, WC.mul, WC.dot, WC.len
local fails = 0
local function check(ok, what)
	if not ok then
		fails += 1
		print("  FAIL: " .. what)
	end
end
local function f1(x) return string.format("%.1f", x) end
local function pt(p) return "(" .. f1(p[1]) .. ", " .. f1(p[2]) .. ")" end

print(string.format("Willow Crescent: %.1f long, bends of radius %d", WC.LENGTH, WC.RADIUS))

-- 1. The line: each bend, how far inside its point it passes; the straight runs left between bends
print("\n1. The bends (each between the plan's straight runs)")
local P = WC.POINTS
for _, b in WC.BENDS do
	print(string.format("  point %d %s: turns %.1f deg, the curve %.1f long from %.1f to %.1f, %.2f inside the point", b.point, pt(P[b.point]), b.turn, b.s1 - b.s0, b.s0, b.s1, b.inside))
end
local runs = {}
for _, e in WC.ELEMENTS do
	if e.kind == "line" then table.insert(runs, e.len) end
end
print("  straight runs: " .. table.concat((function() local t = {} for _, r in runs do table.insert(t, f1(r)) end return t end)(), ", "))
check(#runs == #P - 1, "a bend's tangents overlap the next (a straight run is missing)")
for i, r in runs do check(r >= 0, "run " .. i .. " is negative") end
check(runs[1] > 20 and runs[#runs] > 20, "an end run is too short for the corners at Market Street")
-- the plan's line is kept on the straight runs: the largest gap between the two
local function distToPoly(p, line)
	local best = math.huge
	for i = 1, #line - 1 do
		local a, b = line[i], line[i + 1]
		local d = sub(b, a)
		local t = math.clamp(dot(sub(p, a), d) / dot(d, d), 0, 1)
		best = math.min(best, len(sub(p, add(a, mul(d, t)))))
	end
	return best
end
local worst, worstAt = 0, nil
for s = 0, WC.LENGTH, 0.5 do
	local p = WC.at(s)
	local d = distToPoly(p, P)
	if d > worst then worst, worstAt = d, p end
end
print(string.format("  the farthest the built line is from the plan's: %.2f, at %s (a bend, inside its point)", worst, pt(worstAt)))
check(worst < 4, "the line strays 4 or more from the plan's")
-- the LINE polyline against the true curve
local lineErr = 0
for s = 0, WC.LENGTH, 0.25 do
	lineErr = math.max(lineErr, distToPoly(WC.at(s), WC.LINE))
end
print(string.format("  WC.LINE (%d points) is within %.3f of the curve", #WC.LINE, lineErr))
check(lineErr < 0.01, "WC.LINE is too coarse")

-- 2. Clearances: what must stay off the street and its sidewalks (13 from the centre line)
print("\n2. Clearances from the centre line (the sidewalks' back edges are 13 out)")
local function minDistToBox(x0, z0, x1, z1)
	local best = math.huge
	for x = x0, x1, 0.5 do
		for _, z in { z0, z1 } do
			local _, _, d = WC.closest(x, z)
			best = math.min(best, d)
		end
	end
	for z = math.min(z0, z1), math.max(z0, z1), 0.5 do
		for _, x in { x0, x1 } do
			local _, _, d = WC.closest(x, z)
			best = math.min(best, d)
		end
	end
	return best
end
local boxes = {
	{ "the greybox park, cut back to WC.PARK", WC.PARK.x0, WC.PARK.z0, WC.PARK.x1, WC.PARK.z1 },
	{ "the corner shop (site 30, greybox)", -245, -1085, -215, -1060 },
	{ "North Avenue's south sidewalk", -588, -1319, -200, -1314 },
}
local homeSpots = { { -550, -1095 }, { -552, -1160 }, { -545, -1225 }, { -500, -1285 }, { -420, -1298 }, { -340, -1296 }, { -262, -1280 }, { -222, -1215 }, { -222, -1140 } }
for i, s in homeSpots do
	table.insert(boxes, { "greybox small home " .. i, s[1] - 13, s[2] - 11, s[1] + 13, s[2] + 11 })
end
for _, b in boxes do
	local d = minDistToBox(b[2], b[3], b[4], b[5])
	print(string.format("  %-36s %.1f (%.1f clear of the back edge)", b[1], d, d - WC.EDGE))
	check(d > WC.EDGE, b[1] .. " reaches the sidewalk")
end

-- 3. Residential's homes (Residential.luau's SH.HOMES): each body and porch clear of the sidewalk;
-- the front yard (porch edge to the back edge) now, against the plan's
print("\n3. Residential's small homes against the built sidewalk")
local HOMES = {
	{ c = { -548, -1092 }, f = { 1, 0 }, s = -1 }, { c = { -548, -1150 }, f = { 1, 0 }, s = -1 },
	{ c = { -548, -1208 }, f = { 1, 0 }, s = 1 }, { c = { -505, -1272 }, a = 29.5, s = 1 },
	{ c = { -420, -1296 }, f = { 0, 1 }, s = -1 }, { c = { -340, -1294 }, f = { 0, 1 }, s = 1 },
	{ c = { -262, -1284 }, a = 127.8, s = -1 }, { c = { -218, -1215 }, f = { -1, 0 }, s = -1 },
	{ c = { -218, -1150 }, f = { -1, 0 }, s = -1 },
}
local PLAN_YARD = { 27, 23, 30, 31, 16, 13, 35, 24, 11 }
for i, h in HOMES do
	local f = h.f or { math.cos(math.rad(h.a)), math.sin(math.rad(h.a)) }
	local r = { -f[2], f[1] }
	local front = add(h.c, mul(f, 12)) -- the front wall's middle (24 deep)
	local porch = add(front, mul(f, 5))
	local _, _, d = WC.closest(porch[1], porch[2])
	local yard = d - WC.EDGE
	-- the body and porch's corners
	local nearest = math.huge
	for _, lx in { -16, 16 } do
		for _, lz in { -12, 17 } do
			local q = add(add(h.c, mul(r, lx)), mul(f, lz))
			local _, _, dd = WC.closest(q[1], q[2])
			nearest = math.min(nearest, dd)
		end
	end
	print(string.format("  home %d: front yard %.1f (plan %d), the nearest corner of body or porch %.1f from the back edge", i, yard, PLAN_YARD[i], nearest - WC.EDGE))
	check(nearest > WC.EDGE + 3, "home " .. i .. " is within 3 of the sidewalk")
end

-- 4. The kerb cuts. Residential's table against its own builder (each driveway's middle line, lx -7
-- in the plan, turned with the home), then each cut on the built kerb
print("\n4. The kerb cuts")
for i, dw in WC.DRIVEWAYS do
	local h = HOMES[dw.home]
	local f = h.f or { math.cos(math.rad(h.a)), math.sin(math.rad(h.a)) }
	-- Residential.luau: built square facing -Z (sx = 1 if mirrored), lx -7 is the driveway's middle,
	-- then turned about the body's middle so -Z faces f
	local sx = h.s == -1 and 1 or -1
	local x = h.c[1] - sx * 16 + sx * -7
	local off = { x - h.c[1], 0 } -- across; the line runs along lz
	local th = math.atan2(-f[1], -f[2])
	local function turn(v) return { v[1] * math.cos(th) + v[2] * math.sin(th), -v[1] * math.sin(th) + v[2] * math.cos(th) } end
	local a = add(h.c, turn(off))
	local along = turn({ 0, -1 }) -- toward the street (the front, -Z before turning)
	local gap = math.abs(dot(sub(dw.q, a), { -along[2], along[1] }))
	check(gap < 0.3 and dot(along, dw.dir) > 0.999, "home " .. dw.home .. ": the table's driveway isn't the builder's (" .. f1(gap) .. " apart)")
end
local function kerbLen(c)
	local l, n = 0, 40
	for k = 0, n - 1 do
		l += len(sub(WC.offset(c.s0 + (c.s1 - c.s0) * (k + 1) / n, WC.HALF), WC.offset(c.s0 + (c.s1 - c.s0) * k / n, WC.HALF)))
	end
	return l
end
for _, c in WC.CUTS do
	local a, b = WC.offset(c.s0, WC.HALF), WC.offset(c.s1, WC.HALF)
	print(string.format("  home %s: s %.1f to %.1f, %.1f along the kerb, from %s to %s", table.concat(c.homes, " and "), c.s0, c.s1, kerbLen(c), pt(a), pt(b)))
	check(kerbLen(c) >= 11.9, "a cut is shorter than 12")
end
check(#WC.CUTS == 8, "expected 8 cuts (homes 2 and 3 together)")
for i = 2, #WC.CUTS do check(WC.CUTS[i].s0 > WC.CUTS[i - 1].s1 + 2, "two cuts nearly touch") end

print("\n   For Residential: each driveway's middle line, where it meets the kerb and the sidewalk's back edge")
print("   (t: studs from the table's point toward the street; + means the driveway runs that much farther)")
for _, dw in WC.DRIVEWAYS do
	print(string.format("   home %d: kerb %s (t %+.2f), back edge %s (t %+.2f), %.1f along the line", dw.home, pt(dw.kerb), dw.tKerb, pt(dw.back), dw.tBack, dw.s))
end

-- 5. The mouths at Market Street
print("\n5. The corners at Market Street (kerb z -1051, sidewalk back edge -1056)")
for _, name in { "West", "East" } do
	local m = WC.MOUTHS[name]
	print(string.format("  %s end: the asphalt band starts at s %.2f; into the crescent %s", name, m.sBand, pt(m.d)))
	local xs = {}
	for _, side in { 1, -1 } do
		local c = m.corners[side]
		table.insert(xs, c.TA[1])
		print(string.format("    %s corner: %.1f deg, radius %d; kerbs meet %s; curve %s to %s; sidewalk %.1f deep at the tip; ramp foot %s; that side's sidewalk from s %.2f",
			side == 1 and "homes'" or "park's", c.alpha, c.r, pt(c.K), pt(c.TA), pt(c.TB), c.tip, pt(c.F), c.sTB))
		check(c.tip >= 3, name .. " corner's sidewalk tip under 3")
		-- the ramp stays inside the corner's sidewalk: its back corners within r of O and behind both back edges
		for _, T in { c.ramp.T1, c.ramp.T2 } do
			check(len(sub(T, c.O)) < c.r, name .. " corner: the ramp's back is past the curve")
			check(T[2] > WC.MARKET_BACK, name .. " corner: the ramp's back is past Market's back edge")
		end
	end
	table.sort(xs)
	local cw = WC.MOUTHS[name].corners
	print(string.format("    Market's north sidewalk cut from x %.1f to %.1f; the crossing %.1f long, %s to %s", xs[1], xs[2], len(sub(cw[1].F, cw[-1].F)), pt(cw[1].F), pt(cw[-1].F)))
end

-- 6. The pieces, rasterised (a half-stud grid): every point of the street covered; nothing past the
-- sidewalks' back edges; no two pieces of the same kind and height overlapping (their tops would
-- fight). The pieces are the builder's (WC.piece, WC.cornerPolys, WC.mouthQuad), Market's sidewalk
-- as it is cut.
print("\n6. The pieces, on a half-stud grid")
local pieces = {} -- { kind = "road"/"walk", low, test = function(p) }
local function rect(g, kind)
	local n = WC.left(g.u)
	table.insert(pieces, { kind = kind, low = g.low, s = nil, test = function(p)
		local d = sub(p, g.c)
		return math.abs(dot(d, g.u)) <= g.length / 2 and math.abs(dot(d, n)) <= g.width / 2
	end })
end
local function poly(pts, kind)
	-- a fan from the first point: inside any of its triangles
	local tris = {}
	for i = 2, #pts - 1 do
		local a, b, c = pts[1], pts[i], pts[i + 1]
		if math.abs(WC.sub(b, a)[1] * WC.sub(c, a)[2] - WC.sub(b, a)[2] * WC.sub(c, a)[1]) > 0.02 then table.insert(tris, { a, b, c }) end
	end
	table.insert(pieces, { kind = kind, low = 0, test = function(p)
		for _, t in tris do
			local function side(a, b) return (b[1] - a[1]) * (p[2] - a[2]) - (b[2] - a[2]) * (p[1] - a[1]) end
			local d1, d2, d3 = side(t[1], t[2]), side(t[2], t[3]), side(t[3], t[1])
			if (d1 >= -1e-6 and d2 >= -1e-6 and d3 >= -1e-6) or (d1 <= 1e-6 and d2 <= 1e-6 and d3 <= 1e-6) then return true end
		end
		return false
	end })
end
local ranges = {} -- each band piece's s range, to test only the nearby ones
for _, b in WC.BANDS do
	local i0, i1 = WC.INDEX[b[2]], WC.INDEX[b[3]]
	if i0 > i1 then i0, i1 = i1, i0 end
	for i = i0, i1 - 1 do
		if not (b.skipCuts and WC.cutAt(i)) then
			rect(WC.piece(i, b[4], b[5]), b[6])
			ranges[#pieces] = { WC.ST[i], WC.ST[i + 1] }
		end
	end
end
for _, c in WC.CUTS do
	for i = WC.INDEX[c.s0], WC.INDEX[c.s1] - 1 do
		rect(WC.piece(i, WC.HALF, WC.HALF + WC.RAMP), "ramp")
		ranges[#pieces] = { WC.ST[i], WC.ST[i + 1] }
		rect(WC.piece(i, WC.HALF + WC.RAMP, WC.EDGE), "walk")
		ranges[#pieces] = { WC.ST[i], WC.ST[i + 1] }
	end
end
local mouthPieces = {}
local cutX = {}
for _, name in { "West", "East" } do
	local m = WC.MOUTHS[name]
	poly(WC.mouthQuad(m), "road")
	table.insert(mouthPieces, #pieces)
	for _, side in { 1, -1 } do
		local g = WC.cornerPolys(m.corners[side])
		for _, pp in g.road do poly(pp, "road"); table.insert(mouthPieces, #pieces) end
		for _, pp in g.walk do poly(pp, "walk"); table.insert(mouthPieces, #pieces) end
		poly(g.ramp, "ramp"); table.insert(mouthPieces, #pieces)
		table.insert(cutX, m.corners[side].TA[1])
	end
end
table.sort(cutX)
-- Market's north sidewalk after the cut (x -572 to -30 in the greybox), and Market's asphalt
local marketWalk = { { -572, cutX[1] }, { cutX[2], cutX[3] }, { cutX[4], -30 } }
for _, span in marketWalk do
	table.insert(pieces, { kind = "walk", low = 0, test = function(p) return p[1] >= span[1] and p[1] <= span[2] and p[2] >= WC.MARKET_BACK and p[2] <= WC.MARKET_KERB end })
	table.insert(mouthPieces, #pieces)
end
table.insert(pieces, { kind = "road", low = 0, test = function(p) return p[2] >= WC.MARKET_KERB and p[2] <= -1029 end })
table.insert(mouthPieces, #pieces)

local holes, pokes, fights, sampled = 0, 0, 0, 0
local firstHole, firstPoke, firstFight
local STEP = 0.5
for x = -520, -230, STEP do
	for z = -1280, -1046, STEP do
		local p = { x + 0.13, z + 0.07 } -- off the grid's round numbers
		local s, off, dist = WC.closest(p[1], p[2])
		local nearMouth = p[2] > -1072
		if dist < WC.EDGE + 2 or nearMouth then
			sampled += 1
			local hits = {}
			for k, pc in pieces do
				local r = ranges[k]
				if (not r or (s >= r[1] - 4 and s <= r[2] + 4) or nearMouth) and pc.test(p) then table.insert(hits, pc) end
			end
			-- must be covered: within the street (13 from the line), or Market's sidewalk zone
			local inStreet = dist < WC.EDGE - 0.1 and s > 0.5 and s < WC.LENGTH - 0.5 and p[2] < WC.MARKET_KERB - 0.1
			local inMarketWalk = p[2] > WC.MARKET_BACK + 0.1 and p[2] < WC.MARKET_KERB - 0.1
			-- must stay clear: past the back edges, behind Market's sidewalk too
			local behind = dist > WC.EDGE + 0.2 and p[2] < WC.MARKET_BACK - 0.2
			if (inStreet or inMarketWalk) and #hits == 0 then
				holes += 1
				firstHole = firstHole or p
			end
			if behind and #hits > 0 then
				pokes += 1
				firstPoke = firstPoke or p
			end
			for i = 1, #hits do
				for j = i + 1, #hits do
					if hits[i].kind == hits[j].kind and hits[i].low == hits[j].low then
						fights += 1
						firstFight = firstFight or p
					end
				end
			end
		end
	end
end
print(string.format("  %d points looked at; holes %d%s; past the back edges %d%s; same-height overlaps %d%s", sampled,
	holes, firstHole and (" (first " .. pt(firstHole) .. ")") or "", pokes, firstPoke and (" (first " .. pt(firstPoke) .. ")") or "",
	fights, firstFight and (" (first " .. pt(firstFight) .. ")") or ""))
check(holes == 0, "the street has holes")
check(pokes == 0, "pieces reach past the sidewalks' back edges")
check(fights == 0, "pieces of the same height overlap")
local parts = 0
for _, b in WC.BANDS do parts += math.abs(WC.INDEX[b[3]] - WC.INDEX[b[2]]) end
print(string.format("  about %d band pieces before the cuts", parts))

print(string.format("\n%s", fails == 0 and "All checks passed." or (fails .. " checks FAILED.")))
