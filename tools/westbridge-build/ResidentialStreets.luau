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
-- (2026-12-21, slot 12ag; Julie approved the re-planned homes with sheet 35's courtyard in them,
-- "floor plans are approved") Linden Court and the townhomes' courtyard, to plan sheet 35
-- (docs/world/westbridge/35-linden-court-courtyard.svg; tools/westbridge-plan/linden-courtyard.luau):
--   Linden     Linden Court, in Workspace.Westbridge.Streets.LindenCourt: the lane (x -407 to -393,
--              14 of asphalt, two lanes, a dashed yellow centre line) from Market Street's kerb to
--              z -914; a 5-wide sidewalk each side, 0.8 high (west x -412 to -407 by the townhomes,
--              east -393 to -388 along block A, where its walk comes in at about z -965.5); an end walk
--              across the lane's end (z -914 to -910) joining the two, so no walk ends in grass. Its
--              mouth on Market Street as the crescent's: Market's south sidewalk cut at the lane, a
--              kerb ramp each side, a zebra across on the sidewalk's line, a stop line on the way out.
--              The greybox lane and its label are set aside (GreyboxReplaced.ResidentialStreets).
--   AskA       The Loop's sidewalk strip (ask A), in Streets.LoopStrip: x -572 to -566, z -1,024 to
--              -910, 0.8 high, its kerb on the Loop's asphalt edge; level with Market's south
--              sidewalk at the north end; at the south end (until the Linear Park's path joins it) a
--              kerb ramp down to the Loop.
--   Courtyard  The townhomes' courtyard, in Streets.LindenCourtyard: 152 x 20 (z -977 to -957, the
--              rows' front gardens either side): a 4-wide paver walk along each row's garden walls,
--              joining ask A's strip and Linden Court's sidewalk with a 6-long ramp up to 0.8; a
--              12-deep lawn with a 4-wide cross path; 6 birches on its centre line in mulch rings;
--              4 benches on paver pads and 4 low lamps (no shadows); a bed at each end. The greybox
--              courtyard lot is set aside.
--   SouthBlock The south row's planning block (greybox site 27), sized to the deeper townhomes' row
--              of 7: x -566 to -414, z -952 to -914, 38.4 high (the parapet), its label to match; its
--              first size kept in attributes. Residential builds the row itself later.
-- (2026-12-26, block B's turn; the edge agreed with Residential: their parking's north edge z -1022,
-- its top 0.2, its kerb open at x -262..-248, Residential.luau's PARK)
--   AskD       The residents' parking's way in from Market Street (ask D), in Streets.WayIn: x -262 to
--              -248, 14 wide (two-way for cars, the van one way at a time). Market's south sidewalk
--              stays level across it (0.8) behind a 1.5-deep ramp in its kerb side for vehicles (0.2 up
--              to 0.8), as at the crescent's driveways, so people on foot keep the right of way; behind
--              the walk the asphalt ramps down to the parking's 0.2 over the last 2 (z -1024 to -1022).
--              Market's south bike lane is dashed across the mouth in its own green. The greybox south
--              sidewalk and bike lane are cut there: each keeps its west piece (its size before the cut
--              kept in ResidentialStreetsWayInSize and ResidentialStreetsWayInPosition, so a rerun starts
--              again from it), a clone tagged ResidentialStreetsWayInCut the east piece. Linden Court
--              cuts the same sidewalk first: after a rerun of Linden, run AskD again. No tree or lamp
--              stands within 10 of it; nothing else on Market Street moves.
-- (2026-12-27; Julie: "2. yes", for Level 13's dog walk, docs/gameplay/DOG_WALKING_PLAN.md section 7)
--   MarketCrossing  A painted crossing over Market Street, in Streets.MarketCrossing: on Linden Court's
--              west side (its middle x -413.5), between the crescent's homes and Linden Court, from
--              the north kerb (z -1051) to the south (z -1029). As at the mouths: a kerb ramp let into
--              each sidewalk (3 wide, 2 deep, 0.2 up to 0.8), a zebra between them (stripes 2 wide, 4
--              apart, 4.4 long, over the bike lanes, which stay as they are) and a stop line 2 back
--              each way, across the lane and its bike lane, as on Gateway Drive (MotorRow). The
--              stripes are Stripe1 to Stripe5, north to south, each its own flat piece, so a
--              painting job can show them worn and roll them fresh. Market's two
--              sidewalks (the greybox's) are cut round each ramp: each part keeps its west piece (its
--              size before the cut kept in ResidentialStreetsCrossingSize and ...CrossingPosition), and
--              clones tagged ResidentialStreetsCrossingCut are the flank behind the ramp and the east
--              piece. Crescent and Linden cut the same sidewalks first: after a rerun of either, run
--              MarketCrossing again. No tree, lamp, bed or plant stands within 20 of it; nothing else
--              on Market Street moves.
-- tools/westbridge-plan/crescent-checks.luau checks the line, the clearances, the cuts and the
-- corners before building (lune run tools/westbridge-plan/crescent-checks).
--   ResidentialStreets.build("Crescent")
--   ResidentialStreets.build("Linden") -- then AskA, Courtyard, SouthBlock, AskD, MarketCrossing
--   ResidentialStreets.report()   -- counts and the as-built points for Residential (read-only)

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local WC = require(script.Parent.WillowCrescent)

local RS = {}
local V, L = WB.V, WB.Look
local Y, WALK_Y = 0.2, 0.8 -- the road's top, the sidewalks'
-- Where a band of the street bends, neighbouring pieces overlap a little on the inside of the bend;
-- they stand 0, 0.01 or 0.02 lower in turn (WillowCrescent.piece), so their tops never fight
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
-- Linden Court, the Loop's sidewalk strip (ask A), the townhomes' courtyard and the south planning
-- block, to plan sheet 35 (the deeper townhomes: fronts at z -982 and -952, 7 a row from x -566 to
-- -414, front gardens 5 deep)
----------------------------------------------------------------------------------------------------
local LC = {
	ROAD = { -407, -393 }, -- the lane's asphalt (x), 14 wide: two lanes of 7
	WALK_W = { -412, -407 }, WALK_E = { -393, -388 }, -- its sidewalks (x); block A's west wall at -388
	MARKET = { kerb = -1029, back = -1024 }, -- Market Street's south sidewalk (z)
	END = { -914, -910 }, -- the end walk across the lane (z), against the Linear Park buffer
	ASK_A = { -572, -566 }, -- the Loop's sidewalk strip (x): the Loop's asphalt ends at -572, home 1 at -566
	PARK = -910, -- the Linear Park buffer's north edge
}
LC.CENTER = (LC.ROAD[1] + LC.ROAD[2]) / 2

local CY = { -- the courtyard (sheet 35), between the rows' front gardens
	x0 = LC.ASK_A[2], x1 = LC.WALK_W[1], -- ask A's strip to Linden Court's west sidewalk
	z0 = -977, z1 = -957, -- the gardens' edges (fronts -982 and -952, gardens 5 deep)
	WALK = 4, RAMP = 6, -- the walks along the garden walls; their last 6 rise to the sidewalks' 0.8
	PAVERS = 0.32, LAWN = 0.3, -- the pavers' and the lawn's tops
	CROSS = { -492, -488 }, -- the path across the lawn
	TREES = { -549, -526.5, -504, -476, -453, -430 }, -- birches on the lawn's centre line
	-- benches { x, edge }: edge 1 the lawn's north edge (facing south), -1 its south edge (facing north)
	BENCHES = { { -537.8, 1 }, { -464.5, 1 }, { -515.3, -1 }, { -441.5, -1 } },
	LAMPS = { { -515.3, 1 }, { -441.5, 1 }, { -537.8, -1 }, { -464.5, -1 } }, -- each across from a bench
	BEDS = { { -566, -561 }, { -417, -412 } }, -- x: the lawn's ends, where the walks come in
}
CY.l0, CY.l1 = CY.z0 + CY.WALK, CY.z1 - CY.WALK -- the lawn, 12 deep
CY.mid = (CY.z0 + CY.z1) / 2

local SOUTH_BLOCK = { x0 = -566, x1 = -414, z0 = -952, z1 = -914, top = 38.4 } -- the deeper row of 7

-- A ramp `wide` across, rising from y0 at its foot (the middle of its low edge) to y1 over `deep`,
-- toward `into` (a unit vector in xz)
local function wedge(parent, name, foot, into, wide, deep, y0, y1, look)
	local p = table.clone(look)
	p.class = "WedgePart"
	local pos = V(foot.X + into.X * deep / 2, (y0 + y1) / 2, foot.Z + into.Z * deep / 2)
	return Build.part(parent, name, V(wide, y1 - y0, deep), CFrame.fromMatrix(pos, Vector3.yAxis:Cross(into), Vector3.yAxis, into), p)
end

-- A part of greybox site 27 (its two folders share the name)
local function site27(name)
	local sites = greybox("Sites")
	if not sites then return nil end
	for _, f in sites:GetChildren() do
		if f.Name == "27 Townhomes" then
			local p = f:FindFirstChild(name)
			if p then return p end
		end
	end
	return nil
end

-- Market Street's south sidewalk (the greybox's), cut at Linden Court's mouth with room for a kerb
-- ramp each side: the walk's full depth either side, and a flank beside each ramp. The west piece
-- keeps the greybox part; the others are clones tagged ResidentialStreetsLindenCut (a rerun starts
-- again from the first size). Willow Crescent's cut (the north sidewalk) is apart from this.
local function cutMarketSouth()
	local market = greybox("Roads/Market Street")
	assert(market, "Linden: the greybox's Market Street not found")
	for _, d in market:GetChildren() do
		if d:GetAttribute(KEY .. "LindenCut") then d:Destroy() end
	end
	local zc = (LC.MARKET.kerb + LC.MARKET.back) / 2
	local walk
	for _, p in market:GetChildren() do
		if p.Name == "Sidewalk" and p:IsA("BasePart") and not p:GetAttribute(KEY .. "Cut") then
			local s, c = p:GetAttribute(KEY .. "Size") or p.Size, p:GetAttribute(KEY .. "Position") or p.Position
			if math.abs(c.Z - zc) < 0.1 and c.X - s.X / 2 < LC.ROAD[1] - 10 and c.X + s.X / 2 > LC.ROAD[2] + 10 then walk = p end
		end
	end
	assert(walk, "Linden: Market Street's south sidewalk across Linden Court not found")
	local s, c = original(walk)
	local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
	local zk, zb = c.Z - s.Z / 2, c.Z + s.Z / 2
	local R = WC.KERB_RAMP
	local zr0, zr1 = zc - R.wide / 2, zc + R.wide / 2
	local w0, e1 = LC.ROAD[1] - R.deep, LC.ROAD[2] + R.deep
	local pieces = {
		{ a0, w0, zk, zb },
		{ w0, LC.ROAD[1], zk, zr0 }, { w0, LC.ROAD[1], zr1, zb },
		{ LC.ROAD[2], e1, zk, zr0 }, { LC.ROAD[2], e1, zr1, zb },
		{ e1, a1, zk, zb },
	}
	for k, q in pieces do
		local p = walk
		if k > 1 then
			p = walk:Clone()
			for name in p:GetAttributes() do p:SetAttribute(name, nil) end
			p:SetAttribute(KEY .. "LindenCut", true)
			p.Parent = market
		end
		p.Size = V(q[2] - q[1], s.Y, q[4] - q[3])
		p.Position = V((q[1] + q[2]) / 2, c.Y, (q[3] + q[4]) / 2)
	end
	return a0, a1
end

function RS.linden()
	local m = section("LindenCourt", { Street = "Linden Court" })
	-- 1. the greybox lane and its label set aside; Market's south sidewalk cut at the mouth
	local res = greybox("Roads/Residential streets")
	local aside = 0
	if res then
		for _, d in res:GetChildren() do
			if d.Name == "Linden Court" or d.Name == "Name2" then
				d:SetAttribute("From", "Roads/Residential streets/" .. d.Name)
				WB.setAside(d, KEY)
				aside += 1
			end
		end
	end
	local a0, a1 = cutMarketSouth()

	-- 2. the asphalt from Market's kerb to the end walk; the sidewalks; the end walk joining them
	local road, walks, paint = WB.model(m, "Road"), WB.model(m, "Sidewalks"), WB.model(m, "Paint")
	local M = LC.MARKET
	WB.rect(road, "Asphalt", LC.ROAD[1], M.kerb, LC.ROAD[2], LC.END[1], 0, Y, L.asphalt)
	WB.rect(walks, "Sidewalk", LC.WALK_W[1], M.back, LC.WALK_W[2], LC.END[1], 0, WALK_Y, L.walk)
	WB.rect(walks, "Sidewalk", LC.WALK_E[1], M.back, LC.WALK_E[2], LC.END[1], 0, WALK_Y, L.walk)
	WB.rect(walks, "EndWalk", LC.WALK_W[1], LC.END[1], LC.WALK_E[2], LC.END[2], 0, WALK_Y, L.walk)

	-- 3. the mouth: a kerb ramp each side of the lane on Market's sidewalk line (its foot on the lane's
	-- edge), the zebra across between them, and the stop line on the way out (northbound, the east lane)
	local zc = (M.kerb + M.back) / 2
	local R = WC.KERB_RAMP
	for _, side in { { LC.ROAD[1], -1 }, { LC.ROAD[2], 1 } } do
		local xa, xb = side[1], side[1] + side[2] * R.deep
		WB.rect(walks, "RampBase", math.min(xa, xb), zc - R.wide / 2, math.max(xa, xb), zc + R.wide / 2, 0, Y, L.walk)
		wedge(walks, "KerbRamp", V(side[1], 0, zc), V(side[2], 0, 0), R.wide, R.deep, Y, WALK_Y, L.walk)
	end
	local zebra = WC.WALK - 0.6
	WB.crosswalk(paint, V(LC.ROAD[1], 0, zc), V(LC.ROAD[2], 0, zc), zebra, Y)
	local zs = zc + zebra / 2 + 1.5 + 0.5
	WB.strip(paint, "StopLine", V(LC.CENTER + 0.3, 0, zs), V(LC.ROAD[2] - 0.3, 0, zs), 1.0, Y, Y + 0.03, L.paint)

	-- 4. the centre line: yellow dashes 6 long every 14, from beyond the stop line to near the end
	local z, dashes = zs + 6, 0
	while z + 6 < LC.END[1] - 4 do
		WB.strip(paint, "CenterDash", V(LC.CENTER, 0, z), V(LC.CENTER, 0, z + 6), 0.3, Y, Y + 0.03, L.yellow)
		z += 14
		dashes += 1
	end
	print(string.format("[ResidentialStreets] Linden: the lane x %d..%d z %d..%d, sidewalks and the end walk; greybox: %d set aside; Market's south sidewalk (x %.0f..%.0f) cut at the mouth; %d centre dashes",
		LC.ROAD[1], LC.ROAD[2], M.kerb, LC.END[1], aside, a0, a1, dashes))
	return m
end

function RS.askA()
	local m = section("LoopStrip", { Street = "Westbridge Loop", Ask = "A" })
	local A = LC.ASK_A
	-- level with Market's south sidewalk at the north end; its kerb on the Loop's asphalt edge (x -572)
	WB.rect(m, "Sidewalk", A[1], LC.MARKET.back, A[2], LC.PARK - 4, 0, WALK_Y, L.walk)
	-- the south end: until the Linear Park's path joins here, a kerb ramp down to the Loop (1 in 10)
	WB.rect(m, "RampBase", A[1], LC.PARK - 4, A[2], LC.PARK, 0, Y, L.walk)
	wedge(m, "KerbRamp", V(A[1], 0, LC.PARK - 2), V(1, 0, 0), 4, A[2] - A[1], Y, WALK_Y, L.walk)
	print(string.format("[ResidentialStreets] AskA: the strip x %d..%d z %d..%d, 0.8 high, a kerb ramp to the Loop at the south end", A[1], A[2], LC.MARKET.back, LC.PARK))
	return m
end

----------------------------------------------------------------------------------------------------
-- Ask D: the residents' parking's way in from Market Street
----------------------------------------------------------------------------------------------------
local D = {
	X = { -262, -248 }, -- the way in (x), 14 wide
	KERB = LC.MARKET.kerb, BACK = LC.MARKET.back, -- Market Street's south sidewalk (z)
	PARK = -1022, PARK_Y = 0.2, -- the residents' parking's north edge and top (Residential's PARK)
	RAMP = 1.5, -- the vehicles' ramp in the walk's kerb side, as at the crescent's driveways
	LANE = -1031, -- the middle of Market Street's south bike lane (z), 4 wide
}

-- A greybox Market Street part across the way in, cut there (see AskD at the top)
local function cutForWayIn(market, name, zc)
	for _, d in market:GetChildren() do
		if d.Name == name and d:GetAttribute(KEY .. "WayInCut") then d:Destroy() end
	end
	local part
	for _, p in market:GetChildren() do
		if p.Name == name and p:IsA("BasePart") then
			local s0 = p:GetAttribute(KEY .. "WayInSize")
			if s0 then
				p.Size, p.Position = s0, p:GetAttribute(KEY .. "WayInPosition")
			end
			if math.abs(p.Position.Z - zc) < 0.1 and p.Position.X - p.Size.X / 2 < D.X[1] and p.Position.X + p.Size.X / 2 > D.X[2] then
				part = p
			end
		end
	end
	assert(part, "AskD: Market Street's " .. name .. " across the way in not found")
	local s, c = part.Size, part.Position
	part:SetAttribute(KEY .. "WayInSize", s)
	part:SetAttribute(KEY .. "WayInPosition", c)
	local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
	local east = part:Clone()
	for k in east:GetAttributes() do east:SetAttribute(k, nil) end
	east:SetAttribute(KEY .. "WayInCut", true)
	east.Parent = market
	part.Size, part.Position = V(D.X[1] - a0, s.Y, s.Z), V((a0 + D.X[1]) / 2, c.Y, c.Z)
	east.Size, east.Position = V(a1 - D.X[2], s.Y, s.Z), V((D.X[2] + a1) / 2, c.Y, c.Z)
	return part, a0, a1
end

function RS.askD()
	local market = greybox("Roads/Market Street")
	assert(market, "AskD: the greybox's Market Street not found")
	local m = section("WayIn", { Street = "Market Street", Ask = "D", Serves = "Residents' parking" })
	local _, w0, w1 = cutForWayIn(market, "Sidewalk", (D.KERB + D.BACK) / 2)
	local lane = cutForWayIn(market, "BikeLane", D.LANE)
	local x0, x1 = D.X[1], D.X[2]
	local xc, wide = (x0 + x1) / 2, x1 - x0
	-- the walk across it: level at 0.8 behind the ramp in its kerb side (0.2 up to 0.8 over 1.5)
	local walk = WB.model(m, "Sidewalk")
	WB.rect(walk, "RampBase", x0, D.KERB, x1, D.KERB + D.RAMP, 0, Y, L.walk)
	wedge(walk, "DriveRamp", V(xc, 0, D.KERB), V(0, 0, 1), wide, D.RAMP, Y, WALK_Y, L.walk)
	WB.rect(walk, "Sidewalk", x0, D.KERB + D.RAMP, x1, D.BACK, 0, WALK_Y, L.walk)
	-- behind the walk, the asphalt down to the parking's top over the last 2
	local road = WB.model(m, "Road")
	WB.rect(road, "AsphaltBase", x0, D.BACK, x1, D.PARK, 0, D.PARK_Y, L.asphalt)
	wedge(road, "Asphalt", V(xc, 0, D.PARK), V(0, 0, -1), wide, D.PARK - D.BACK, D.PARK_Y, WALK_Y, L.asphalt)
	-- the bike lane dashed across the mouth in its own green: two dashes of 4, 4 apart, 1 in from each side
	local bike = { color = lane.Color, finish = { material = lane.Material }, transparency = lane.Transparency, collide = false, shadow = false }
	local ly0, ly1 = lane.Position.Y - lane.Size.Y / 2, lane.Position.Y + lane.Size.Y / 2
	local paint = WB.model(m, "Paint")
	for _, x in { x0 + 1, x0 + 9 } do
		WB.rect(paint, "BikeLaneDash", x, D.LANE - 2, x + 4, D.LANE + 2, ly0, ly1, bike)
	end
	print(string.format("[ResidentialStreets] AskD: the way in x %d..%d from Market's kerb (z %d) to the parking (z %d), the walk level across it; Market's south sidewalk (x %.0f..%.0f) and bike lane cut at it, the lane dashed across",
		x0, x1, D.KERB, D.PARK, w0, w1))
	return m
end

function RS.courtyard()
	local m = section("LindenCourtyard", { Area = "Linden Court courtyard", Plan = "Sheet 35" })
	-- 1. the greybox courtyard lot set aside
	local lot = site27("Townhome courtyard")
	if lot then
		lot:SetAttribute("From", "Sites/27 Townhomes/Townhome courtyard")
		WB.setAside(lot, KEY)
	end

	-- 2. the walks along the garden walls, each end rising to the sidewalks' 0.8 (no step), the lawn
	-- and the path across it
	local walks, lawn = WB.model(m, "Walks"), WB.model(m, "Lawn")
	local planting, furniture = WB.model(m, "Planting"), WB.model(m, "Furniture")
	local PY = CY.PAVERS
	for _, wz in { { CY.z0, CY.l0 }, { CY.l1, CY.z1 } } do
		WB.rect(walks, "Walk", CY.x0, wz[1], CY.x1, wz[2], 0, PY, L.pavers)
		local zm = (wz[1] + wz[2]) / 2
		wedge(walks, "WalkRamp", V(CY.x0 + CY.RAMP, 0, zm), V(-1, 0, 0), CY.WALK, CY.RAMP, PY, WALK_Y, L.pavers)
		wedge(walks, "WalkRamp", V(CY.x1 - CY.RAMP, 0, zm), V(1, 0, 0), CY.WALK, CY.RAMP, PY, WALK_Y, L.pavers)
	end
	WB.rect(lawn, "Lawn", CY.x0, CY.l0, CY.x1, CY.l1, 0, CY.LAWN, L.lawn)
	WB.rect(walks, "CrossPath", CY.CROSS[1], CY.l0, CY.CROSS[2], CY.l1, 0, PY, L.pavers)

	-- 3. the beds at the lawn's ends: boxwood, grasses and salvia on mulch
	local plants = 0
	for k, b in CY.BEDS do
		WB.rect(planting, "Mulch", b[1], CY.l0 + 0.6, b[2], CY.l1 - 0.6, CY.LAWN, CY.LAWN + 0.06, L.mulch)
		local cx = (b[1] + b[2]) / 2
		for j, p in { { "Boxwood", -1.2, 2.2 }, { "ParkGrassLow", 1.0, 4.1 }, { "ParkSalvia", -0.8, 6.0 }, { "ParkGrassLow", 1.1, 7.9 }, { "Boxwood", -1.1, 9.8 } } do
			if Scene.place(planting, p[1], CFrame.new(cx + p[2], CY.LAWN + 0.06, CY.l0 + p[3]) * CFrame.Angles(0, (k * 5 + j) * 1.7, 0), 1.0) then plants += 1 end
		end
	end

	-- 4. the birches on the lawn's centre line, each in a mulch ring
	local trees = 0
	for k, x in CY.TREES do
		WB.disc(planting, "TreePit", V(x, 0, CY.mid), 1.6, CY.LAWN - 0.05, CY.LAWN + 0.04, L.mulch)
		if WB.tree(planting, "StoreBirch", x, CY.mid, if k % 2 == 0 then 1.04 else 0.96, 7300 + k, CY.LAWN) then trees += 1 end
	end

	-- 5. benches on paver pads at the lawn's edges, facing in; the low lamps (no shadows) across from them
	for _, b in CY.BENCHES do
		local z = if b[2] > 0 then CY.l0 + 1.3 else CY.l1 - 1.3
		WB.rect(furniture, "BenchPad", b[1] - 3, z - 1.2, b[1] + 3, z + 1.2, 0, PY, L.pavers)
		WB.bench(furniture, V(b[1], PY, z), V(b[1], 0, z + b[2] * 5))
	end
	for _, l in CY.LAMPS do
		WB.lamp(furniture, V(l[1], CY.LAWN, if l[2] > 0 then CY.l0 + 0.7 else CY.l1 - 0.7), 0.75)
	end
	print(string.format("[ResidentialStreets] Courtyard: x %d..%d z %d..%d (lawn %d deep), %d birches, %d bed plants, %d benches, %d lamps; the greybox lot %s",
		CY.x0, CY.x1, CY.z0, CY.z1, CY.l1 - CY.l0, trees, plants, #CY.BENCHES, #CY.LAMPS, lot and "set aside" or "already set aside"))
	return m
end

-- The south row's planning block (greybox site 27's Volume and Roof), sized to the row of 7; its
-- label to match. Returns nothing (WB.finish isn't run on the greybox).
function RS.southBlock()
	local vol, roof = site27("Volume"), site27("Roof")
	assert(vol and roof, "SouthBlock: the greybox south block (site 27's Volume and Roof) not found")
	local B = SOUTH_BLOCK
	original(vol)
	local rs = original(roof)
	vol.Size = V(B.x1 - B.x0, B.top, B.z1 - B.z0)
	vol.Position = V((B.x0 + B.x1) / 2, B.top / 2, (B.z0 + B.z1) / 2)
	roof.Size = V(B.x1 - B.x0, rs.Y, B.z1 - B.z0)
	roof.Position = V((B.x0 + B.x1) / 2, B.top + rs.Y / 2, (B.z0 + B.z1) / 2)
	local relabelled = 0
	for _, t in vol:GetDescendants() do
		if t:IsA("TextLabel") and string.find(t.Text, "%d+ homes") then -- the plan line, not the "27  Townhomes" title
			if t:GetAttribute(KEY .. "Text") == nil then t:SetAttribute(KEY .. "Text", t.Text) end
			t.Text = "deeper townhome, 38 deep · 7 homes"
			relabelled += 1
		end
	end
	print(string.format("[ResidentialStreets] SouthBlock: x %d..%d z %d..%d, %.1f high; %d label(s)", B.x0, B.x1, B.z0, B.z1, B.top, relabelled))
	return nil
end

----------------------------------------------------------------------------------------------------
-- MarketCrossing (2026-12-27): the painted crossing over Market Street at Linden Court (see the top)
----------------------------------------------------------------------------------------------------
local MX = {
	X = -413.5, -- its middle (x): just west of Linden Court's corner, clear of the lane's own kerb ramp (x -409 to -407)
	NORTH = { kerb = WC.MARKET_KERB, back = WC.MARKET_BACK }, -- Market's north sidewalk (z -1051 to -1056)
	SOUTH = { kerb = LC.MARKET.kerb, back = LC.MARKET.back }, -- its south sidewalk (z -1029 to -1024)
	ZEBRA = WC.WALK - 0.6, -- the stripes' length across, as at the mouths
	CENTRE = -1040, -- Market's middle (z): a bike lane of 4 and a lane of 7 each side
	NAME = "Market Street at Linden Court",
}
RS.MARKET_CROSSING = MX

-- A greybox Market Street sidewalk cut round the crossing's kerb ramp: the part keeps the piece west of
-- the ramp; clones tagged ResidentialStreetsCrossingCut are the flank behind the ramp and the piece east
-- of it. Its size before the cut is kept (ResidentialStreetsCrossingSize and ...CrossingPosition), so a
-- rerun starts again from it. Each side resets only its own sidewalk (the clones and the kept size whose
-- middle lies between this side's kerb and back), so cutting the south side leaves the north's cut as it
-- is (2026-12-27: in Studio, one shared reset put the north sidewalk back whole over its ramp).
local function cutForCrossing(market, kerb, back)
	local z0, z1 = math.min(kerb, back), math.max(kerb, back)
	local function onThisSide(z) return z > z0 - 0.01 and z < z1 + 0.01 end
	for _, d in market:GetChildren() do
		if d:GetAttribute(KEY .. "CrossingCut") and d:IsA("BasePart") and onThisSide(d.Position.Z) then d:Destroy() end
	end
	local zc = (kerb + back) / 2
	local R = WC.KERB_RAMP
	local x0, x1 = MX.X - R.wide / 2, MX.X + R.wide / 2
	local part
	for _, p in market:GetChildren() do
		if p.Name == "Sidewalk" and p:IsA("BasePart") then
			local s0, c0 = p:GetAttribute(KEY .. "CrossingSize"), p:GetAttribute(KEY .. "CrossingPosition")
			if s0 and c0 and onThisSide(c0.Z) then
				p.Size, p.Position = s0, c0
			end
			if math.abs(p.Position.Z - zc) < 0.1 and p.Position.X - p.Size.X / 2 < x0 - 1 and p.Position.X + p.Size.X / 2 > x1 + 1 then
				part = p
			end
		end
	end
	assert(part, string.format("MarketCrossing: Market Street's sidewalk at z %.1f across x %.1f not found", zc, MX.X))
	local s, c = part.Size, part.Position
	part:SetAttribute(KEY .. "CrossingSize", s)
	part:SetAttribute(KEY .. "CrossingPosition", c)
	local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
	local zr = kerb + math.sign(back - kerb) * R.deep -- the ramp's top edge, in the walk
	local function shape(p, u0, u1, z0, z1)
		p.Size = V(u1 - u0, s.Y, math.abs(z1 - z0))
		p.Position = V((u0 + u1) / 2, c.Y, (z0 + z1) / 2)
	end
	for _, q in { { x0, x1, zr, back }, { x1, a1, kerb, back } } do -- the flank behind the ramp; east of it
		local p = part:Clone()
		for k in p:GetAttributes() do p:SetAttribute(k, nil) end
		p:SetAttribute(KEY .. "CrossingCut", true)
		p.Parent = market
		shape(p, q[1], q[2], q[3], q[4])
	end
	shape(part, a0, x0, kerb, back) -- west of it
	return a0, a1
end

function RS.marketCrossing()
	local market = greybox("Roads/Market Street")
	assert(market, "MarketCrossing: the greybox's Market Street not found")
	local m = section("MarketCrossing", { Street = "Market Street", Crossing = MX.NAME, Serves = "Level 13's dog walk" })
	local walks, paint = WB.model(m, "Sidewalks"), WB.model(m, "Paint")
	local R = WC.KERB_RAMP
	local cuts = {}
	-- 1. a kerb ramp let into each sidewalk, its foot on the kerb line, rising into the walk
	for _, side in { MX.NORTH, MX.SOUTH } do
		local a0, a1 = cutForCrossing(market, side.kerb, side.back)
		table.insert(cuts, string.format("x %.0f..%.0f", a0, a1))
		local into = math.sign(side.back - side.kerb)
		local zr = side.kerb + into * R.deep
		WB.rect(walks, "RampBase", MX.X - R.wide / 2, math.min(side.kerb, zr), MX.X + R.wide / 2, math.max(side.kerb, zr), 0, Y, L.walk)
		wedge(walks, "KerbRamp", V(MX.X, 0, side.kerb), V(0, 0, into), R.wide, R.deep, Y, WALK_Y, L.walk)
	end
	-- 2. the zebra between the kerbs, over the bike lanes (their green stays whole; the stripes stand 0.01
	-- above it), its stripes numbered north to south, each its own flat piece for a painting job
	local zebra = WB.crosswalk(paint, V(MX.X, 0, MX.NORTH.kerb), V(MX.X, 0, MX.SOUTH.kerb), MX.ZEBRA, Y)
	zebra:SetAttribute("Crossing", MX.NAME)
	local stripes = zebra:GetChildren()
	table.sort(stripes, function(a, b) return a.Position.Z < b.Position.Z end)
	for i, s in stripes do s.Name = "Stripe" .. i end
	-- 3. a stop line each way, 2 back from the zebra (its middle), as at the mouths, across the lane and
	-- its bike lane (bikes wait behind it too), as on Gateway Drive: traffic drives on the right, so
	-- eastbound (+x) keeps to the south half and meets the crossing from the west
	for _, way in { { -1, MX.CENTRE, MX.SOUTH.kerb }, { 1, MX.NORTH.kerb, MX.CENTRE } } do
		local xs = MX.X + way[1] * (MX.ZEBRA / 2 + 2.0)
		WB.strip(paint, "StopLine", V(xs, 0, way[2] + 0.3), V(xs, 0, way[3] - 0.3), 1.0, Y, Y + 0.03, L.paint)
	end
	print(string.format("[ResidentialStreets] MarketCrossing: %s at x %.1f, kerb ramps both sides, %d stripes, a stop line each way; Market's sidewalks cut at it (north %s, south %s)",
		MX.NAME, MX.X, #stripes, cuts[1], cuts[2]))
	return m
end

----------------------------------------------------------------------------------------------------
-- The report (read-only): the parts, and where each driveway now meets the kerb and the back edge
----------------------------------------------------------------------------------------------------
function RS.report()
	local out = {}
	for _, name in { "LindenCourt", "LoopStrip", "LindenCourtyard", "WayIn", "MarketCrossing" } do
		local s = streets():FindFirstChild(name)
		if s then
			local lights, shadows = 0, 0
			for _, d in s:GetDescendants() do
				if d:IsA("Light") then lights += 1; if d.Shadows then shadows += 1 end end
			end
			table.insert(out, string.format("%s: %d parts, %d lights (%d with shadows)", name, WB.countParts(s), lights, shadows))
		else
			table.insert(out, name .. " isn't built")
		end
	end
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
	Linden = RS.linden,
	AskA = RS.askA,
	Courtyard = RS.courtyard,
	SouthBlock = RS.southBlock,
	AskD = RS.askD,
	MarketCrossing = RS.marketCrossing,
}

function RS.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, m and WB.finish(m) or 0
end

return RS
