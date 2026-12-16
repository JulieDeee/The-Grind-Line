--!nocheck
-- (Milestone 12.2) Builds the Westbridge GREYBOX in the testing copy (Grind Line Test) ONLY.
-- Run in Studio's command bar (or execute_luau, Edit mode) in the Grind Line Test window.
-- Simple volumes and labels: no architecture, textures, furniture or decoration.
-- Everything it adds is under Workspace.WestbridgeGreybox; what it moves aside is kept in
-- ServerStorage.GreyboxReplaced. Rebuilding replaces the greybox. Coordinates in studs, north is −Z.

assert(game.PlaceId == 120349618372230, "Greybox: Grind Line Test only (never the live game)")

local CHS = game:GetService("ChangeHistoryService")
local rec = CHS:TryBeginRecording("Westbridge greybox")
local SS = game:GetService("ServerStorage")
local keep = SS:FindFirstChild("GreyboxReplaced") or Instance.new("Folder")
keep.Name = "GreyboxReplaced"
keep.Parent = SS

local old = workspace:FindFirstChild("WestbridgeGreybox")
if old then old:Destroy() end
local ROOT = Instance.new("Folder")
ROOT.Name = "WestbridgeGreybox"
ROOT.Parent = workspace

local RGB = Color3.fromRGB
local C = {
	asphalt = RGB(128, 128, 130), walk = RGB(163, 167, 174), bike = RGB(74, 140, 92), grass = RGB(96, 138, 66),
	plaza = RGB(205, 196, 176), water = RGB(64, 128, 182), bed = RGB(92, 80, 62), dock = RGB(150, 150, 150),
	building = RGB(206, 206, 210), lot = RGB(110, 110, 114), rail = RGB(90, 90, 96),
	Commons = RGB(76, 175, 80), Commerce = RGB(255, 152, 0), Motor = RGB(229, 57, 53), Downtown = RGB(63, 81, 181),
	Business = RGB(0, 131, 143), Residential = RGB(246, 195, 68), Greenbelt = RGB(102, 187, 106),
}
local M = Enum.Material

local function folder(name, parent)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent or ROOT
	return f
end

-- A box between (x0, z0) and (x1, z1), from height y0 to y1.
local function box(parent, name, x0, z0, x1, z1, y0, y1, color, mat, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = Vector3.new(math.abs(x1 - x0), y1 - y0, math.abs(z1 - z0))
	p.Position = Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Color = color
	p.Material = mat or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if o.ghost then p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false end
	if o.t then p.Transparency = o.t end
	if o.noShadow then p.CastShadow = false end
	p.Parent = parent
	return p
end

-- A strip from (ax, az) to (bx, bz), `w` wide (for curved lanes, drawn as straight pieces).
local function strip(parent, name, ax, az, bx, bz, w, y0, y1, color, mat, o)
	local a, b = Vector3.new(ax, (y0 + y1) / 2, az), Vector3.new(bx, (y0 + y1) / 2, bz)
	local len = (b - a).Magnitude + w * 0.9 -- overlap the joints
	local p = box(parent, name, 0, 0, w, len, y0, y1, color, mat, o)
	p.CFrame = CFrame.lookAt((a + b) / 2, b)
	return p
end

local function cyl(parent, name, x, z, d, y0, y1, color, mat, o)
	local p = box(parent, name, 0, 0, y1 - y0, d, y0, y1, color, mat, o)
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(y1 - y0, d, d)
	p.CFrame = CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.rad(90))
	return p
end

local function label(adornee, title, sub, up, color, big)
	local g = Instance.new("BillboardGui")
	g.Name = "Label"
	g.Size = big and UDim2.fromOffset(340, 70) or UDim2.fromOffset(230, 52)
	g.StudsOffsetWorldSpace = Vector3.new(0, up or 6, 0)
	g.LightInfluence = 0
	g.MaxDistance = big and 5000 or (up and up > 20 and 700 or 350)
	g.AlwaysOnTop = false
	g.Adornee = adornee
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = color or RGB(255, 255, 255)
	f.BackgroundTransparency = 0.1
	f.Parent = g
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
	local s = Instance.new("UIStroke", f)
	s.Thickness = 2
	s.Color = RGB(30, 30, 30)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, -10, sub and 0.58 or 1, 0)
	t.Position = UDim2.fromOffset(5, 0)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.TextColor3 = RGB(20, 20, 20)
	t.Text = title
	t.Parent = f
	if sub then
		local u = t:Clone()
		u.Font = Enum.Font.Gotham
		u.Size = UDim2.new(1, -10, 0.38, 0)
		u.Position = UDim2.new(0, 5, 0.58, 0)
		u.Text = sub
		u.Parent = f
	end
	g.Parent = adornee
	return g
end

----------------------------------------------------------------------------------------------------
-- 1. Ground, creek, the edge of Maplewood, the skyline
----------------------------------------------------------------------------------------------------
local Y_ROAD, Y_WALK = 0.2, 0.8
local ground = folder("Ground")
local map = workspace.Map
local north = map.Ground:FindFirstChild("North")
if north then north.Parent = keep end -- the old single piece (x ±700, z −640 to −248), kept
local CREEK0, CREEK1 = -372, -342
box(ground, "NorthA", -700, -248, 700, CREEK1, -2, 0, C.grass, M.Grass)
box(ground, "NorthB", -700, CREEK0, 700, -640, -2, 0, C.grass, M.Grass)
box(ground, "Westbridge", -700, -640, 700, -1440, -2, 0, C.grass, M.Grass)
box(ground, "CreekBed", -700, CREEK0, 700, CREEK1, -5, -3, C.bed, M.Mud)
local water = box(ground, "MapleCreek", -700, CREEK0, 700, CREEK1, -3, -0.7, C.water, M.Glass, { ghost = true, t = 0.35 })
label(box(ground, "CreekLabel", -300, -357, -299, -356, -1, -0.9, C.water, nil, { ghost = true, t = 1 }), "Maple Creek", nil, 4, RGB(200, 225, 245))

-- Invisible edge walls around the new land (Maplewood's own walls stay, apart from the crossing).
local walls = folder("EdgeWalls")
local function wall(x0, z0, x1, z1) box(walls, "Wall", x0, z0, x1, z1, 0, 80, C.grass, nil, { t = 1, noShadow = true }) end
wall(-701, -1441, -699, -243) wall(699, -1441, 701, -243) wall(-701, -1442, 701, -1440)
wall(-701, -244, -244, -242) wall(244, -244, 701, -242)
local nWall
for _, w in map.Ground.Boundary:GetChildren() do if w:IsA("BasePart") and math.abs(w.Position.Z + 243) < 2 then nWall = w end end
if nWall then
	nWall.Parent = keep
	box(walls, "MaplewoodNorthWest", -244, -244, -31, -242, 0, 80, C.grass, nil, { t = 1, noShadow = true })
	box(walls, "MaplewoodNorthEast", 31, -244, 244, -242, 0, 80, C.grass, nil, { t = 1, noShadow = true })
end

-- The tree-line trees standing where the boulevard crosses are moved (not removed) to line the
-- entrance in the greenbelt: same trees, same count.
local spots = { Vector3.new(-48, 0, -300), Vector3.new(48, 0, -300), Vector3.new(-48, 0, -322), Vector3.new(48, 0, -322), Vector3.new(-66, 0, -311), Vector3.new(66, 0, -311) }
local moved = {}
for _, tree in map.TreeLine:GetChildren() do
	local trunk = tree:FindFirstChild("TrunkCollider")
	if trunk and math.abs(trunk.Position.X) < 30 and trunk.Position.Z < -240 and trunk.Position.Z > -290 and #moved < #spots then
		local to = spots[#moved + 1]
		local pv = tree:GetPivot()
		table.insert(moved, tree.Name .. " from " .. math.floor(trunk.Position.X) .. "," .. math.floor(trunk.Position.Z))
		tree:PivotTo(CFrame.new(to.X + (pv.Position.X - trunk.Position.X), pv.Position.Y, to.Z + (pv.Position.Z - trunk.Position.Z)) * pv.Rotation)
		tree:SetAttribute("GreyboxMovedFrom", pv.Position)
	end
end

-- The distant skyline moves back behind Westbridge (approved): 900 studs north.
local sky = workspace:FindFirstChild("Skyline")
if sky and not sky:GetAttribute("GreyboxMoved") then
	sky:PivotTo(sky:GetPivot() + Vector3.new(0, 0, -900))
	sky:SetAttribute("GreyboxMoved", -900)
end

----------------------------------------------------------------------------------------------------
-- 2. Districts (tinted ground and big labels)
----------------------------------------------------------------------------------------------------
local districts = folder("Districts")
local D = {
	{ "Westbridge Commons", "Commons", -200, -420, 200, -680, "civic green · lake · events · cycling loop" },
	{ "Commerce Park", "Commerce", -600, -420, -200, -880, "suppliers · warehouses · loading docks" },
	{ "Motor Row", "Motor", 200, -420, 600, -770, "dealerships · auto service" },
	{ "Downtown Westbridge", "Downtown", -200, -680, 200, -1360, "Bridge Square · Enterprise Center · towers" },
	{ "Business District", "Business", 200, -770, 600, -1360, "business premises · offices · campus" },
	{ "Westbridge Residential", "Residential", -600, -910, -200, -1360, "townhomes · apartments · small homes" },
}
for _, d in D do
	local plate = box(districts, d[1], d[3], d[4], d[5], d[6], 0, 0.05, C[d[2]], M.SmoothPlastic, { ghost = true, t = 0.8 })
	plate:SetAttribute("District", d[1])
	local anchor = box(districts, d[1] .. " label", (d[3] + d[5]) / 2 - 0.5, (d[4] + d[6]) / 2 - 0.5, (d[3] + d[5]) / 2 + 0.5, (d[4] + d[6]) / 2 + 0.5, 0, 1, C[d[2]], nil, { ghost = true, t = 1 })
	label(anchor, d[1], d[7], 150, C[d[2]]:Lerp(RGB(255, 255, 255), 0.55), true)
end
box(districts, "Linear Park buffer", -600, -880, -200, -910, 0, 0.4, C.grass, M.Grass)
box(districts, "Greenbelt", -700, -285, 700, -420, 0, 0.05, C.Greenbelt, M.SmoothPlastic, { ghost = true, t = 0.7 })
-- the Westbridge boundary: a low kerb line
local B = { -600, -420, 600, -1360 }
for _, e in { { B[1], B[2], B[3], B[2] + 1 }, { B[1], B[4] - 1, B[3], B[4] }, { B[1], B[4], B[1] + 1, B[2] }, { B[3] - 1, B[4], B[3], B[2] } } do
	box(districts, "Boundary", e[1], e[2], e[3], e[4], 0, 0.3, RGB(122, 31, 162), nil, { ghost = true })
end

----------------------------------------------------------------------------------------------------
-- 3. Roads: asphalt, bike lanes, sidewalks (broken at crossings), the bridge
----------------------------------------------------------------------------------------------------
local roads = folder("Roads")
-- { name, "ns"/"ew", at, from, to, asphalt width, sidewalk width, bike lanes?, median width }
local R = {
	{ "Westbridge Boulevard", "ns", 0, -243, -1215, 48, 6, true, 6 },
	{ "Gateway Drive", "ew", -440, -588, 588, 22, 5, true },
	{ "Commerce Way", "ew", -770, -588, 588, 22, 5, true },
	{ "Market Street", "ew", -1040, -588, 588, 22, 5, true },
	{ "North Avenue", "ew", -1330, -588, 588, 22, 5, true },
	{ "Westbridge Loop (west)", "ns", -580, -440, -1330, 16, 0, false },
	{ "Westbridge Loop (east)", "ns", 580, -440, -1330, 16, 0, false },
	{ "Commerce Park Service Road", "ns", -400, -440, -880, 16, 0, false },
}
local function crossings(r)
	local out = {}
	for _, s in R do
		if s ~= r and s[2] ~= r[2] then
			local lo, hi = math.min(s[4], s[5]), math.max(s[4], s[5])
			local rlo, rhi = math.min(r[4], r[5]), math.max(r[4], r[5])
			if r[3] >= lo - 1 and r[3] <= hi + 1 and s[3] >= rlo - 1 and s[3] <= rhi + 1 then
				table.insert(out, { at = s[3], half = s[6] / 2 + s[7] })
			end
		end
	end
	return out
end
for _, r in R do
	local f = folder(r[1], roads)
	local ns = r[2] == "ns"
	local a0, a1 = math.min(r[4], r[5]), math.max(r[4], r[5])
	local w, sw = r[6], r[7]
	local function rect(name, c0, c1, l0, l1, y0, y1, color, mat, o)
		if ns then return box(f, name, r[3] + c0, l0, r[3] + c1, l1, y0, y1, color, mat, o) end
		return box(f, name, l0, r[3] + c0, l1, r[3] + c1, y0, y1, color, mat, o)
	end
	local surface = rect("Asphalt", -w / 2, w / 2, a0, a1, 0, Y_ROAD, C.asphalt, M.Asphalt)
	surface:SetAttribute("Street", r[1])
	if r[8] then
		rect("BikeLane", -w / 2, -w / 2 + 4, a0, a1, Y_ROAD, Y_ROAD + 0.02, C.bike, M.SmoothPlastic, { ghost = true })
		rect("BikeLane", w / 2 - 4, w / 2, a0, a1, Y_ROAD, Y_ROAD + 0.02, C.bike, M.SmoothPlastic, { ghost = true })
	end
	-- pieces between crossings
	local cuts = crossings(r)
	table.sort(cuts, function(x, y) return x.at < y.at end)
	local pieces, from = {}, a0
	for _, c in cuts do
		table.insert(pieces, { from, c.at - c.half })
		from = c.at + c.half
	end
	table.insert(pieces, { from, a1 })
	for _, pc in pieces do
		if pc[2] - pc[1] > 2 then
			if sw > 0 then
				rect("Sidewalk", -w / 2 - sw, -w / 2, pc[1], pc[2], 0, Y_WALK, C.walk, M.Concrete)
				rect("Sidewalk", w / 2, w / 2 + sw, pc[1], pc[2], 0, Y_WALK, C.walk, M.Concrete)
			end
			if r[9] then rect("Median", -r[9] / 2, r[9] / 2, pc[1] + 6, pc[2] - 6, 0, Y_WALK, C.grass, M.Grass) end
		end
	end
	local mid = (a0 + a1) / 2
	if r[1]:find("Boulevard") then mid = -760 end
	local tag = ns and box(f, "Name", r[3] + w / 2 + 1, mid, r[3] + w / 2 + 2, mid + 1, 0, 1, C.asphalt, nil, { ghost = true, t = 1 })
		or box(f, "Name", mid, r[3] + w / 2 + 1, mid + 1, r[3] + w / 2 + 2, 0, 1, C.asphalt, nil, { ghost = true, t = 1 })
	label(tag, r[1], nil, 3, RGB(255, 255, 235))
end

-- Westbridge Bridge over Maple Creek (site 1): a level deck, sidewalks and railings.
local bridge = folder("1 Westbridge Bridge", roads)
box(bridge, "Deck", -30, CREEK0 - 8, 30, CREEK1 + 8, -1.5, Y_ROAD - 0.01, C.walk, M.Concrete)
for _, sx in { -1, 1 } do
	box(bridge, "Railing", sx * 30 - 1, CREEK0 - 8, sx * 30 + 1, CREEK1 + 8, Y_WALK, 4, C.rail, M.Metal)
end
-- Maple Creek Trail (bikes and walkers), crossing under the boulevard's approach
local trail = folder("Maple Creek Trail", roads)
box(trail, "Trail", -580, -329, -32, -321, 0, Y_ROAD, C.bike, M.Asphalt)
box(trail, "Trail", 32, -329, 580, -321, 0, Y_ROAD, C.bike, M.Asphalt)
label(box(trail, "Name", -300, -321, -299, -320, 0, 1, C.bike, nil, { ghost = true, t = 1 }), "Maple Creek Trail", "bikes and walkers", 3, RGB(220, 240, 220))

-- Enterprise Center forecourt: the boulevard ends here, on the Center's axis
box(roads, "Forecourt", -60, -1215, 60, -1240, 0, Y_WALK, C.plaza, M.Pavement)

----------------------------------------------------------------------------------------------------
-- 4. Building sites (numbered). { n, name, district, x0, z0, x1, z1, height, function, levels }
----------------------------------------------------------------------------------------------------
local sites = folder("Sites")
local function site(n, name, d, x0, z0, x1, z1, h, sub)
	local f = folder(string.format("%02d %s", n, name), sites)
	local b = box(f, "Volume", x0, z0, x1, z1, 0, h, C.building, M.SmoothPlastic)
	box(f, "Roof", x0, z0, x1, z1, h, h + 0.6, C[d], M.SmoothPlastic)
	b:SetAttribute("Site", n)
	b:SetAttribute("SiteName", name)
	label(b, n .. "  " .. name, sub, h / 2 + 8, C[d]:Lerp(RGB(255, 255, 255), 0.7))
	return f, b
end
local function lot(f, name, x0, z0, x1, z1, color, mat) return box(f, name, x0, z0, x1, z1, 0, 0.25, color or C.lot, mat or M.Asphalt) end
local function bays(f, x, z0, z1, dir) -- loading-dock doors along a wall at x, facing dir (±1)
	for z = z0 + 8, z1 - 8, 16 do box(f, "DockDoor", x, z - 5, x + dir * 1.2, z + 5, 0, 12, RGB(60, 60, 64), M.Metal) end
end

-- Commons (west: Town Hall and the lake; east: club plaza, event lawn, bandstand; a cycling loop round it all)
local f = site(2, "Town Hall", "Commons", -185, -460, -100, -505, 34, "municipal offices · permits")
lot(f, "Steps", -185, -505, -100, -515, C.plaza, M.Pavement)
f = folder("Commons Lake", sites)
box(f, "Lake", -175, -540, -45, -655, 0, 0.3, C.water, M.Glass)
label(box(f, "Name", -110, -592, -109, -591, 0, 1, C.water, nil, { ghost = true, t = 1 }), "Commons Lake", "about 130 × 115", 3, RGB(200, 225, 245))
f = site(4, "Club plaza", "Commons", 50, -460, 120, -500, 3, "Bicycle Club · Running Club start")
lot(f, "Plaza", 40, -456, 190, -505, C.plaza, M.Pavement)
f = site(3, "Bandstand and event lawn", "Commons", 100, -615, 125, -640, 10, "events · markets · fairs")
lot(f, "Event lawn", 45, -520, 190, -665, RGB(120, 170, 90), M.Grass)
-- the Commons cycling loop: 6 wide, around the green (crossing the boulevard at two crosswalks)
local loopPts = { { -190, -515 }, { -190, -670 }, { 190, -670 }, { 190, -515 }, { -190, -515 } }
for i = 1, #loopPts - 1 do
	local a, b = loopPts[i], loopPts[i + 1]
	strip(f, "Commons Loop", a[1], a[2], b[1], b[2], 6, 0, Y_ROAD + 0.05, C.bike, M.Asphalt)
end
label(box(f, "LoopName", 150, -670, 151, -669, 0, 1, C.bike, nil, { ghost = true, t = 1 }), "Commons Loop", "cycling and running · about 1,080 studs round", 3, RGB(220, 240, 220))

-- Commerce Park: warehouses with loading docks on the service road, parking on the outside
local CP = {
	{ 5, "Produce distributor", -460, -600, "Maple Market pickups · L11" },
	{ 6, "Clothing wholesaler", -460, -600, "Threads pickups · L11", true },
	{ 7, "Bicycle parts supplier", -610, -758, "Spoke & Pedal · L11" },
	{ 8, "Hardware warehouse", -610, -758, "Hartwell Hardware · L11", true },
	{ 9, "Printer and sign shop", -782, -876, "Community Center print · L11–12" },
	{ 10, "Sporting goods and event rentals", -782, -876, "event rentals · L11–12", true },
}
for _, w in CP do
	local zA, zB = w[3], w[4]
	local inset = 8
	if not w[6] then -- west column: parking west, building, docks east (service road at x −400)
		f = site(w[1], w[2], "Commerce", -527, zA - inset, -447, zB + inset, 26, w[5])
		lot(f, "Parking", -572, zA - inset, -532, zB + inset)
		lot(f, "Loading apron", -447, zA - inset, -408, zB + inset, C.dock, M.Concrete)
		bays(f, -447, zB + inset, zA - inset, 1)
	else -- east column: docks west, building, parking east
		f = site(w[1], w[2], "Commerce", -352, zA - inset, -262, zB + inset, 26, w[5])
		lot(f, "Loading apron", -392, zA - inset, -352, zB + inset, C.dock, M.Concrete)
		lot(f, "Parking", -257, zA - inset, -208, zB + inset)
		bays(f, -352, zB + inset, zA - inset, -1)
	end
end

-- Motor Row
f = site(11, "Car dealership", "Motor", 215, -460, 300, -510, 18, "personal vehicles")
lot(f, "Display lot", 300, -460, 390, -600)
f = site(12, "Commercial vehicle dealer", "Motor", 410, -460, 500, -515, 20, "cargo vans L13 · capacity L18")
lot(f, "Van lot", 500, -460, 565, -600)
f = site(13, "Auto service and detailing", "Motor", 215, -615, 320, -680, 16, "service bays · detailing")
lot(f, "Service yard", 215, -680, 390, -752)
f = site(14, "Fuel station and car wash", "Motor", 470, -640, 520, -670, 8, "fuel · car wash")
lot(f, "Forecourt", 410, -615, 565, -752)
box(f, "Canopy", 420, -690, 500, -730, 14, 15.5, C.building, M.SmoothPlastic)

-- Downtown
f = site(18, "Shops and the bank branch", "Downtown", -190, -695, -45, -752, 22, "retail · Bank · L11+")
f = site(19, "Office towers (west)", "Downtown", -185, -1100, -60, -1180, 120, "offices · cleaning contracts")
f = site(20, "Office towers (east)", "Downtown", 60, -1100, 185, -1180, 130, "offices · the new skyline")
f = site(21, "Hotel and event venue", "Downtown", 60, -1240, 185, -1310, 70, "event setup · deliveries")
-- The Enterprise Center: on the boulevard's axis, seen straight ahead from the bridge (the landmark)
f = site(16, "Westbridge Enterprise Center", "Downtown", -55, -1240, 55, -1305, 150, "career guidance · training · L14")
cyl(f, "Spire", 0, -1272, 14, 150, 190, C.Downtown, M.SmoothPlastic)
-- Bridge Square: east of the boulevard, south of Market Street; paved, a fountain, outdoor dining
local sq = folder("15 Bridge Square", sites)
local sqPlate = box(sq, "Paving", 32, -910, 190, -1022, 0, Y_WALK, C.plaza, M.Pavement)
sqPlate:SetAttribute("Site", 15)
label(sqPlate, "15  Bridge Square", "pedestrian square · outdoor dining", 10, C.Downtown:Lerp(RGB(255, 255, 255), 0.7))
cyl(sq, "Fountain", 110, -966, 22, Y_WALK, 2.4, C.water, M.Glass)
cyl(sq, "Monument (a small bridge arch, later)", 110, -966, 6, 2.4, 12, C.walk, M.Concrete)
for i = 0, 5 do -- dining terraces: tables in front of the restaurants
	for j = 0, 1 do cyl(sq, "Table", 52 + i * 24, -920 - j * 10, 4, Y_WALK, Y_WALK + 3, RGB(240, 240, 240), M.SmoothPlastic) end
end
for j = 0, 2 do for i = 0, 1 do cyl(sq, "Table", 176 - i * 9, -950 - j * 22, 4, Y_WALK, Y_WALK + 3, RGB(240, 240, 240), M.SmoothPlastic) end end
f = site(17, "Restaurant row", "Downtown", 40, -862, 190, -905, 24, "restaurants and cafés face the square")
-- downtown infill (unnumbered): keeps the streets lined, nothing planned in it yet
local infill = folder("Infill (unassigned)", sites)
for _, b in { { -190, -786, -45, -860, 30 }, { -190, -875, -45, -1024, 40 }, { 45, -786, 190, -850, 30 }, { -185, -1056, -60, -1090, 45 }, { 60, -1056, 185, -1090, 45 }, { -185, -1240, -130, -1310, 55 } } do
	box(infill, "Infill", b[1], b[2], b[3], b[4], 0, b[5], RGB(225, 225, 228), M.SmoothPlastic)
end
-- (Milestone 12.3, 2026-12-16) reserved: the Enterprise Center's training annex, beside it on the
-- west (North Avenue leaves no room behind it). Forklift certification first, more trades later
-- (MASTER_DEVELOPMENT_ROADMAP.md, Vocational training). A 60 x 42 training hall, a covered link to
-- the Enterprise Center, and a training yard with a dock door and a gate to North Avenue.
do
	local a = folder("16a Training annex (reserved)", sites)
	local v = box(a, "Volume", -130, -1240, -70, -1282, 0, 26, C.building, M.SmoothPlastic)
	box(a, "Roof", -130, -1240, -70, -1282, 26, 26.6, C.Downtown, M.SmoothPlastic)
	lot(a, "Training yard", -130, -1282, -70, -1310)
	lot(a, "Yard gate", -112, -1310, -88, -1314)
	box(a, "DockDoor", -106, -1282, -94, -1283.2, 0, 12, RGB(60, 60, 64), M.Metal)
	box(a, "Link (covered walkway)", -70, -1262, -55, -1270, 0, 12, C.building, M.SmoothPlastic)
	v:SetAttribute("Site", 16)
	v:SetAttribute("SiteName", "Training annex (reserved)")
	label(v, "16a  Training annex (reserved)", "forklift certification · more trades later", 21, C.Downtown:Lerp(RGB(255, 255, 255), 0.7))
end

-- Business District
f = site(22, "Small business premises", "Business", 215, -790, 395, -830, 14, "start a business · L15 (six units)")
for i = 1, 5 do box(f, "Unit wall", 215 + i * 30, -790, 216 + i * 30, -830, 0, 14.5, RGB(150, 150, 150)) end
lot(f, "Parking", 215, -835, 395, -900)
f = site(23, "Office buildings", "Business", 410, -790, 565, -880, 60, "commercial cleaning contracts")
f = site(24, "Business park", "Business", 215, -1060, 395, -1120, 22, "growing businesses · first hire L16")
lot(f, "Parking court", 215, -1120, 395, -1220)
f = site(25, "Business services", "Business", 410, -1060, 565, -1130, 40, "registrar · business bank · co-working")
f = site(26, "Corporate campus", "Business", 260, -1240, 520, -1305, 50, "multi-stop L17 · recurring contracts L19")
lot(f, "Campus lawn", 215, -1225, 565, -1238, C.grass, M.Grass)

-- Westbridge Residential: courtyards, a curving crescent, distinct home types
-- (every home type uses ONE fixed floor plan per type, so premium Home Design Kits fit exactly)
local res = folder("Residential streets", roads)
-- Willow Crescent: a curving lane looping off Market Street
local cres = { { -470, -1051 }, { -495, -1110 }, { -495, -1185 }, { -462, -1240 }, { -400, -1268 }, { -325, -1262 }, { -272, -1220 }, { -258, -1155 }, { -275, -1095 }, { -310, -1051 } }
for i = 1, #cres - 1 do
	local a, b = cres[i], cres[i + 1]
	strip(res, "Willow Crescent", a[1], a[2], b[1], b[2], 16, 0, Y_ROAD, C.asphalt, M.Asphalt)
end
label(box(res, "Name", -505, -1150, -504, -1149, 0, 1, C.asphalt, nil, { ghost = true, t = 1 }), "Willow Crescent", "proposed name", 3, RGB(255, 255, 235))
-- Linden Court: a short lane into the courtyards south of Market Street
strip(res, "Linden Court", -400, -1029, -400, -925, 14, 0, Y_ROAD, C.asphalt, M.Asphalt)
label(box(res, "Name2", -400, -975, -399, -974, 0, 1, C.asphalt, nil, { ghost = true, t = 1 }), "Linden Court", "proposed name", 3, RGB(255, 255, 235))

f = site(27, "Townhomes", "Residential", -572, -1022, -412, -1000, 24, "floor plan TH-1 · 8 homes · premium-kit ready")
site(27, "Townhomes", "Residential", -572, -940, -412, -918, 24, "floor plan TH-1 · 8 homes · premium-kit ready")
for i = 1, 7 do
	box(f, "Party wall", -572 + i * 20, -1022, -571.6 + i * 20, -1000, 0, 24.5, RGB(150, 150, 150))
end
lot(f, "Townhome courtyard", -572, -998, -412, -942, RGB(120, 170, 90), M.Grass)
f = site(28, "Apartments", "Residential", -388, -1022, -300, -985, 48, "floor plans AP-1 and AP-2 · premium-kit ready")
site(28, "Apartments", "Residential", -300, -960, -215, -918, 48, "floor plans AP-1 and AP-2 · premium-kit ready")
lot(f, "Apartment courtyard", -388, -980, -305, -918, RGB(120, 170, 90), M.Grass)
lot(f, "Residents' parking", -295, -1022, -215, -965)
-- small homes: detached, along the outside of the crescent (one fixed plan, SH-1, mirrored)
local homes = folder("29 Small homes", sites)
local homeSpots = { { -550, -1095 }, { -552, -1160 }, { -545, -1225 }, { -500, -1285 }, { -420, -1298 }, { -340, -1296 }, { -262, -1280 }, { -222, -1215 }, { -222, -1140 } }
for i, s in homeSpots do
	local b = box(homes, "Home SH-1", s[1] - 13, s[2] - 11, s[1] + 13, s[2] + 11, 0, 18, C.building, M.SmoothPlastic)
	box(homes, "Roof", s[1] - 13, s[2] - 11, s[1] + 13, s[2] + 11, 18, 18.6, C.Residential, M.SmoothPlastic)
	b:SetAttribute("Site", 29)
	if i == 1 then label(b, "29  Small homes", "floor plan SH-1 · 9 homes · premium-kit ready", 18, C.Residential:Lerp(RGB(255, 255, 255), 0.7)) end
end
f = site(30, "Corner shop", "Residential", -245, -1060, -215, -1085, 14, "with the neighbourhood park")
local park = box(f, "Neighbourhood park", -455, -1095, -285, -1225, 0, 0.4, RGB(120, 170, 90), M.Grass)
label(park, "30  Neighbourhood park", "inside Willow Crescent", 6, C.Residential:Lerp(RGB(255, 255, 255), 0.7))

----------------------------------------------------------------------------------------------------
-- 5. Travel-timer gates (used by the greybox timer; invisible)
----------------------------------------------------------------------------------------------------
local gates = folder("TravelGates")
for _, g in {
	{ "Maplewood crossroads", 0, 0, 18 }, { "Westbridge Bridge", 0, -357, 30 }, { "Commons", 0, -590, 30 },
	{ "Commerce Park", -400, -660, 22 }, { "Motor Row", 400, -440, 25 }, { "Bridge Square", 110, -966, 45 },
	{ "Enterprise Center", 0, -1222, 35 }, { "Business District", 400, -1040, 25 }, { "Residential park", -370, -1160, 50 },
	{ "Maple Market", 85, -30, 14 },
} do
	local p = box(gates, g[1], g[2] - 1, g[3] - 1, g[2] + 1, g[3] + 1, 0, 1, C.grass, nil, { ghost = true, t = 1 })
	p:SetAttribute("Gate", g[1])
	p:SetAttribute("Radius", g[4])
end

if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
local parts = 0
for _, d in ROOT:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
return string.format("Greybox built: %d parts, %d labels | trees moved: %s | skyline moved: %s", parts, #ROOT:GetDescendants() - parts, table.concat(moved, "; "), tostring(sky and sky:GetAttribute("GreyboxMoved")))
