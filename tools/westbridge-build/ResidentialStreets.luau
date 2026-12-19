--!nocheck
-- (2026-12-19) Westbridge Residential's streets: World Development's side of the homes plan Julie
-- approved on 2026-12-19, street asks included (docs/world/WESTBRIDGE_RESIDENTIAL_PLAN.md section 3;
-- World's answers to asks A-D in the notes folder). Grind Line Test ONLY. Lives in
-- ServerStorage.WestbridgeKit beside WB and WillowCrescent and runs inside the kit clone (README.md).
--   Crescent   Willow Crescent finished (asks B and C), in Workspace.Westbridge.Streets.WillowCrescent:
--              its line (WillowCrescent.luau: the plan's straight runs, joined by bends of radius
--              60); 16 of asphalt, two lanes, a dashed yellow centre line; a 5-wide sidewalk each
--              side, 0.8 high; a kerb cut at each driveway (Residential's list), where the walk stays
--              level and only its kerb side ramps (people on foot have the right of way); at each end,
--              where it meets Market Street, the corners rounded (radius 10, 6 where the angle is
--              acute), the sidewalks joining round them, a kerb ramp each side of a zebra across the
--              mouth on Market's sidewalk line, and a stop line on the way out. Market Street's north
--              sidewalk (the greybox's) is cut at the two mouths; the greybox crescent and its label are
--              set aside (ServerStorage.GreyboxReplaced.ResidentialStreets); the greybox park is cut
--              back clear of the inner sidewalk (WillowCrescent.PARK; its first size kept).
-- Still to come (the order agreed with Residential): Linden Court's sidewalks, the Loop's sidewalk
-- strip (ask A) and the parking's way in (ask D), alongside the townhomes and apartments.
-- tools/westbridge-plan/crescent-checks.luau checks the line, the clearances, the cuts and the
-- corners before building (lune run tools/westbridge-plan/crescent-checks).
--   ResidentialStreets.build("Crescent")
--   ResidentialStreets.report()   -- counts and the as-built points for Residential (read-only)

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local WC = require(script.Parent.WillowCrescent)

local RS = {}
local V, L = WB.V, WB.Look
local Y, WALK_Y = 0.2, 0.8 -- the road's top, the sidewalks'
-- Where a band of the street bends, neighbouring pieces overlap a little on the inside of the bend;
-- every other piece stands this much lower, so their tops never fight
-- (WillowCrescent.LOW)
local KEY = "ResidentialStreets" -- the attributes and set-aside group this builder uses

local function V3(p, y) return V(p[1], y or 0, p[2]) end

local function streets()
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	return wb:FindFirstChild("Streets") or WB.model(wb, "Streets", { Area = "Westbridge Streets" })
end

local function section(name, attrs)
	local r = streets()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(r, name, attrs)
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do node = node and node:FindFirstChild(part) end
	return node
end

-- A part's first size and place (kept in attributes the first time this builder changes it)
local function original(p)
	if p:GetAttribute(KEY .. "Size") == nil then
		p:SetAttribute(KEY .. "Size", p.Size)
		p:SetAttribute(KEY .. "Position", p.Position)
	end
	return p:GetAttribute(KEY .. "Size"), p:GetAttribute(KEY .. "Position")
end

-- A flat polygon (world { x, z } points) from y0 to y1, as a fan of triangles from its first point
-- (convex, or star-shaped from that point). Returns the triangles' signed areas' sum.
local function fan(parent, name, pts, y0, y1, look)
	local ym = (y0 + y1) / 2
	local hub = V(pts[1][1], ym, pts[1][2])
	local area = 0
	for i = 2, #pts - 1 do
		local a, b = V(pts[i][1], ym, pts[i][2]), V(pts[i + 1][1], ym, pts[i + 1][2])
		local c = (a - hub):Cross(b - hub).Y
		if math.abs(c) > 0.01 then
			WB.triangle(parent, name, hub, a, b, y1 - y0, look)
			area += c / 2
		end
	end
	return area
end

----------------------------------------------------------------------------------------------------
-- The street's bands: pieces between the line's stations (WillowCrescent.stations)
----------------------------------------------------------------------------------------------------
local INDEX = WC.INDEX

-- One piece of the band a..b across the line (+ the homes' side), between stations i and i + 1
-- (WillowCrescent.piece): a box from y0 to y1, or (wedge) a ramp from y0 at a up to y1 at b
local function piece(parent, name, i, a, b, y0, y1, look, wedge)
	local g = WC.piece(i, a, b)
	local ya, yb = y0 - g.low, y1 - g.low
	local pos = V(g.c[1], (ya + yb) / 2, g.c[2])
	if wedge then
		-- high toward b: the wedge's back (+Z) toward increasing offset if b > a
		local n = WC.left(g.u)
		local toward = b > a and V(n[1], 0, n[2]) or V(-n[1], 0, -n[2])
		local p = table.clone(look)
		p.class = "WedgePart"
		return Build.part(parent, name, V(g.length, yb - ya, g.width), CFrame.fromMatrix(pos, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward), p)
	end
	return Build.part(parent, name, V(g.width, yb - ya, g.length), CFrame.lookAt(pos, pos + V(g.u[1], 0, g.u[2])), look)
end

-- A band (WillowCrescent.BANDS), piece by piece; the homes' side leaves its kerb cuts to the caller
local function band(parent, b, y1, look)
	local i0, i1 = INDEX[b[2]], INDEX[b[3]]
	assert(i0 and i1, "ResidentialStreets: a band's end isn't a station")
	if i0 > i1 then i0, i1 = i1, i0 end
	local n = 0
	for i = i0, i1 - 1 do
		if not (b.skipCuts and WC.cutAt(i)) then
			piece(parent, b[6] == "road" and "Asphalt" or "Sidewalk", i, b[4], b[5], 0, y1, look)
			n += 1
		end
	end
	return n
end

----------------------------------------------------------------------------------------------------
-- Market Street's north sidewalk (the greybox's): cut at the two mouths. The west piece keeps the
-- greybox part; the others are clones tagged ResidentialStreetsCut (a rerun starts again from the
-- first size)
----------------------------------------------------------------------------------------------------
local function cutMarket()
	local market = greybox("Roads/Market Street")
	assert(market, "Crescent: the greybox's Market Street not found")
	for _, d in market:GetChildren() do
		if d:GetAttribute(KEY .. "Cut") then d:Destroy() end
	end
	local zc = (WC.MARKET_KERB + WC.MARKET_BACK) / 2
	local walk
	for _, p in market:GetChildren() do
		if p.Name == "Sidewalk" and p:IsA("BasePart") then
			local s, c = p:GetAttribute(KEY .. "Size") or p.Size, p:GetAttribute(KEY .. "Position") or p.Position
			if math.abs(c.Z - zc) < 0.1 and c.X - s.X / 2 < -490 and c.X + s.X / 2 > -285 then walk = p end
		end
	end
	assert(walk, "Crescent: Market Street's north sidewalk (x -490 to -285) not found")
	local s, c = original(walk)
	local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
	local function xs(m)
		local x1, x2 = m.corners[1].TA[1], m.corners[-1].TA[1]
		return math.min(x1, x2), math.max(x1, x2)
	end
	local w0, w1 = xs(WC.MOUTHS.West)
	local e0, e1 = xs(WC.MOUTHS.East)
	local spans = { { a0, w0 }, { w1, e0 }, { e1, a1 } }
	for k, span in spans do
		local p = walk
		if k > 1 then
			p = walk:Clone()
			for name in p:GetAttributes() do p:SetAttribute(name, nil) end
			p:SetAttribute(KEY .. "Cut", true)
			p.Parent = market
		end
		p.Size = V(span[2] - span[1], s.Y, s.Z)
		p.Position = V((span[1] + span[2]) / 2, c.Y, c.Z)
	end
	return { w0, w1, e0, e1 }
end

----------------------------------------------------------------------------------------------------
-- A mouth: the asphalt between Market's kerb and the band, each corner (its rounded kerb, the
-- sidewalk round it with the kerb ramp let in), the zebra and the stop line
----------------------------------------------------------------------------------------------------
local function corner(road, walk, c)
	local g = WC.cornerPolys(c)
	for _, poly in g.road do fan(road, "Asphalt", poly, 0, Y, L.asphalt) end -- round the curve
	for _, poly in g.walk do fan(walk, "Sidewalk", poly, 0, WALK_Y, L.walk) end -- round the ramp
	-- the kerb ramp: square to the curve, its foot on the kerb, up into the sidewalk
	local r = g.ramp
	local mid = WC.mul(WC.add(WC.add(r[1], r[2]), WC.add(r[3], r[4])), 0.25)
	local pos = V(mid[1], (Y + WALK_Y) / 2, mid[2])
	local into = V(c.ramp.into[1], 0, c.ramp.into[2])
	local p = table.clone(L.walk)
	p.class = "WedgePart"
	local ramp = Build.part(walk, "KerbRamp", V(WC.KERB_RAMP.wide, WALK_Y - Y, WC.KERB_RAMP.deep), CFrame.fromMatrix(pos, Vector3.yAxis:Cross(into), Vector3.yAxis, into), p)
	ramp:SetAttribute("Corner", c.side == 1 and "Homes" or "Park")
end

local function mouth(m, parent, paint)
	local mm = WB.model(parent, m.name .. "Mouth")
	local road, walk = WB.model(mm, "Road"), WB.model(mm, "Sidewalk")
	fan(road, "Asphalt", WC.mouthQuad(m), 0, Y, L.asphalt) -- Market's kerb to the band
	for _, side in { 1, -1 } do corner(road, walk, m.corners[side]) end
	-- the zebra across the mouth, between the ramps' feet, on Market's sidewalk line
	local Fp, Fm = m.corners[1].F, m.corners[-1].F
	WB.crosswalk(paint, V3(Fp), V3(Fm), WC.WALK - 0.6, Y)
	-- the stop line across the way out, 1.5 behind the zebra
	local s = m.sBand
	local step = m.sSign * 0.25
	local function clear(sv)
		for _, o in { 0, m.exitSide * WC.HALF } do
			if WC.offset(sv, o)[2] > WC.MARKET_BACK - 1.5 then return false end
		end
		return true
	end
	while not clear(s) do s += step end
	s += m.sSign * 0.5
	WB.strip(paint, "StopLine", V3(WC.offset(s, m.exitSide * 0.3)), V3(WC.offset(s, m.exitSide * (WC.HALF - 0.3))), 1.0, Y, Y + 0.03, L.paint)
	return mm, s
end

----------------------------------------------------------------------------------------------------
-- Crescent
----------------------------------------------------------------------------------------------------
function RS.crescent()
	local m = section("WillowCrescent", { Street = "Willow Crescent", Ask = "B and C" })
	local W, E = WC.MOUTHS.West, WC.MOUTHS.East

	-- 1. the greybox: the crescent's strips and its label set aside; the park cut back
	local res = greybox("Roads/Residential streets")
	local aside = 0
	if res then
		for _, d in res:GetChildren() do
			if d.Name == "Willow Crescent" or d.Name == "Name" then
				d:SetAttribute("From", "Roads/Residential streets/" .. d.Name)
				WB.setAside(d, KEY)
				aside += 1
			end
		end
	end
	local park = greybox("Sites/30 Corner shop/Neighbourhood park")
	if park then
		local s, c = original(park)
		local P = WC.PARK
		park.Size = V(P.x1 - P.x0, s.Y, P.z1 - P.z0)
		park.Position = V((P.x0 + P.x1) / 2, c.Y, (P.z0 + P.z1) / 2)
	end
	local marketCuts = cutMarket()

	-- 2. the asphalt, and the two sidewalks (the homes' side with its kerb cuts)
	local road, walks, paint = WB.model(m, "Road"), WB.model(m, "Sidewalks"), WB.model(m, "Paint")
	local n, outer = 0, nil
	for _, b in WC.BANDS do
		if b[6] == "road" then
			n += band(road, b, Y, L.asphalt)
		else
			local side = WB.model(walks, b[1])
			if b.skipCuts then outer = side end
			n += band(side, b, WALK_Y, L.walk)
		end
	end
	-- the cuts: the kerb side a ramp for vehicles (0.2 up to 0.8 over 1.5), the walk behind it level
	for _, c in WC.CUTS do
		local cm = WB.model(outer, "KerbCut", { Homes = table.concat(c.homes, ","), Length = math.floor((c.s1 - c.s0) * 10 + 0.5) / 10 })
		for i = INDEX[c.s0], INDEX[c.s1] - 1 do
			piece(cm, "DriveRamp", i, WC.HALF, WC.HALF + WC.RAMP, Y, WALK_Y, L.walk, true)
			piece(cm, "Sidewalk", i, WC.HALF + WC.RAMP, WC.EDGE, 0, WALK_Y, L.walk)
		end
	end

	-- 3. the mouths at Market Street
	local _, stopW = mouth(W, m, paint)
	local _, stopE = mouth(E, m, paint)

	-- 4. the centre line: yellow dashes 6 long every 14, from beyond each stop line
	local s = stopW + 8
	while s + 6 < stopE - 8 do
		WB.strip(paint, "CenterDash", V3(WC.at(s)), V3(WC.at(s + 6)), 0.3, Y, Y + 0.03, L.yellow)
		s += 14
	end

	print(string.format("[ResidentialStreets] Crescent: %.1f long, %d band pieces, %d kerb cuts; greybox: %d set aside, the park %s; Market's north sidewalk cut at x %.1f..%.1f and %.1f..%.1f",
		WC.LENGTH, n, #WC.CUTS, aside, park and "cut back" or "not found", marketCuts[1], marketCuts[2], marketCuts[3], marketCuts[4]))
	return m
end

----------------------------------------------------------------------------------------------------
-- The report (read-only): the parts, and where each driveway now meets the kerb and the back edge
----------------------------------------------------------------------------------------------------
function RS.report()
	local out = {}
	local m = streets():FindFirstChild("WillowCrescent")
	if not m then
		table.insert(out, "WillowCrescent isn't built")
		return out
	end
	local lights, shadows = 0, 0
	for _, d in m:GetDescendants() do
		if d:IsA("Light") then lights += 1 end
		if d:IsA("BasePart") and d.CastShadow then shadows += 1 end
	end
	local cuts = 0
	for _, d in m:GetDescendants() do
		if d.Name == "KerbCut" then cuts += 1 end
	end
	table.insert(out, string.format("WillowCrescent: %d parts (%d casting shadows), %d lights, %d kerb cuts", WB.countParts(m), shadows, lights, cuts))
	for _, dw in WC.DRIVEWAYS do
		table.insert(out, string.format("  home %d: kerb (%.1f, %.1f), back edge (%.1f, %.1f)", dw.home, dw.kerb[1], dw.kerb[2], dw.back[1], dw.back[2]))
	end
	return out
end

local SECTIONS = {
	Crescent = RS.crescent,
}

function RS.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, m and WB.finish(m) or 0
end

return RS
