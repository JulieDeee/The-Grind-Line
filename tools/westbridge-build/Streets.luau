--!nocheck
-- (Milestone 12.3 corrections, 2026-12-17, after the phone playtest) Westbridge's street finish:
--   Labels    the floating planning labels over finished places set aside (kept in
--             ServerStorage.GreyboxReplaced.StreetLabels, each with its old place in "From"):
--             Maple Creek, Maple Creek Trail, Commerce Park and Commerce Park Service Road. The
--             labels over districts still to be built stay.
--   Signs     street-name signs at the finished intersections, in Maplewood's colours and
--             lettering (deep green blades, white BuilderSans Bold, a charcoal metal post): two
--             blades on one post, each naming the street it runs along, lettered on both sides.
--             Each post stands at the back corner of a sidewalk, so the walk stays clear and no
--             blade hangs over a lane.
--   RoadEnd   Gateway Drive's west end beside the CDL school finished: a curb and sidewalk round
--             the end (joining the academy's frontage walk to Gateway Drive's south sidewalk), the
--             corner's street sign, and a planted bed and a small group of trees beyond. All of it
--             is this one model: extending the road later means taking the model away (the asphalt
--             and paint under it are untouched).
--   TownLine  the joint with Maplewood at z -242: the one-stud gap in the road closed; Maplewood's
--             sidewalks carried on into the boulevard's, the curb tapering out from Maple Ave's 28
--             to the boulevard's 48 (so Maplewood's sidewalk ends no longer stand in the lanes);
--             yellow lines from Maple Ave's centre line to the first median; bladeless ground
--             under it all (a NoGrass marker); and the Maplewood tree-line pine that stood over the
--             east sidewalk, its lamp and the bike lane moved into the greenbelt. The boulevard's
--             own sidewalks now start after the taper (z -279) and its bike lanes and edge lines
--             at z -283 (Entrance Boulevard).
-- Grind Line Test ONLY; see README.md to run: Streets.build("Labels"), then Signs, RoadEnd,
-- TownLine (any order; Signs and RoadEnd after CommercePark Walks).

local WB = require(script.Parent.WB)

local Streets = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local Y = 0.2 -- the road surface
local WALK_Y = 0.8 -- the sidewalks' top

-- Maplewood's street-sign colours and lettering (tools/build-map.luau, StreetSigns)
local BLADE = { color = rgb(30, 86, 62), finish = { material = Enum.Material.SmoothPlastic } }
local POST = L.metal -- Maplewood's charcoal (38, 42, 48), metal
local LETTER = rgb(236, 234, 228)
local FONT = Font.fromEnum(Enum.Font.BuilderSansBold)

local function root()
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	return wb:FindFirstChild("Streets") or WB.model(wb, "Streets", { Area = "Westbridge Streets" })
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(r, name)
end

----------------------------------------------------------------------------------------------------
-- Labels
----------------------------------------------------------------------------------------------------
local LABELS = {
	"Ground/CreekLabel", -- Maple Creek
	"Districts/Commerce Park label",
	"Roads/Commerce Park Service Road/Name",
	"Roads/Maple Creek Trail/Name",
}

function Streets.labels()
	local gb = workspace:FindFirstChild("WestbridgeGreybox")
	local n = 0
	for _, path in LABELS do
		local node = gb
		for part in string.gmatch(path, "[^/]+") do
			node = node and node:FindFirstChild(part)
		end
		if node then
			node:SetAttribute("From", path)
			WB.setAside(node, "StreetLabels")
			n += 1
		end
	end
	print(string.format("[Streets] Labels: %d set aside (ServerStorage.GreyboxReplaced.StreetLabels)", n))
	return nil
end

----------------------------------------------------------------------------------------------------
-- Signs
----------------------------------------------------------------------------------------------------
-- One blade: `len` long, 1.8 tall, 0.2 thick, centred on (x, z) along X (alongX) or Z, its foot at
-- y; lettered on both sides like Maplewood's (40 pixels a stud, unlit, so it reads at night).
local function blade(parent, x, z, alongX, len, y, text)
	local h, t = len / 2, 0.1
	local b = alongX and WB.rect(parent, "Blade", x - h, z - t, x + h, z + t, y, y + 1.8, BLADE)
		or WB.rect(parent, "Blade", x - t, z - h, x + t, z + h, y, y + 1.8, BLADE)
	for _, face in alongX and { Enum.NormalId.Front, Enum.NormalId.Back } or { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Sign"
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0
		gui.Parent = b
		local label = Instance.new("TextLabel")
		label.Name = "Text"
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.04, 0.15) -- clear of the fittings at the top and bottom
		label.Size = UDim2.fromScale(0.92, 0.7)
		label.FontFace = FONT
		label.TextScaled = true
		label.TextColor3 = LETTER
		label.Text = text
		label.Parent = gui
	end
	b.CanCollide = false
	return b
end

-- A street-name sign: a post (0.5 round) on the walk at (x, z), a cast fitting on top, the lower
-- blade, a cross fitting, the upper blade and a cap. lower / upper = { text, alongX, len }.
local function streetSign(parent, x, z, lower, upper, y0)
	y0 = y0 or WALK_Y
	local s = WB.model(parent, "StreetSign", { Streets = lower[1] .. " / " .. upper[1] })
	WB.disc(s, "Post", V(x, 0, z), 0.25, y0, y0 + 8.6, POST)
	WB.rect(s, "Fitting", x - 0.35, z - 0.35, x + 0.35, z + 0.35, y0 + 8.6, y0 + 8.8, POST)
	blade(s, x, z, lower[2], lower[3], y0 + 8.8, lower[1])
	WB.rect(s, "Fitting", x - 0.28, z - 0.28, x + 0.28, z + 0.28, y0 + 10.6, y0 + 10.8, POST)
	blade(s, x, z, upper[2], upper[3], y0 + 10.8, upper[1])
	WB.rect(s, "Cap", x - 0.22, z - 0.22, x + 0.22, z + 0.22, y0 + 12.6, y0 + 12.75, POST)
	return s
end

local BLVD = { "Westbridge Blvd", false, 10 }
local GATEWAY = { "Gateway Dr", true, 8 }
local COMMERCE = { "Commerce Way", true, 9 }
local SERVICE = { "Service Rd", false, 8 }
local LOOP = { "Westbridge Loop", false, 10 }

-- (x, z) at the back corner of each corner sidewalk (0.5 in from both outer edges), measured in the
-- place on 2026-12-17; nothing stands within 6 of any of them above the walk.
local SIGNS = {
	{ 29.5, -414.5, GATEWAY, BLVD }, -- the boulevard x Gateway Drive, south-east corner
	{ -29.5, -455.5, GATEWAY, BLVD }, -- and north-west
	{ 29.5, -749.5, COMMERCE, BLVD }, -- the boulevard x Commerce Way, south-east corner
	{ -29.5, -790.5, COMMERCE, BLVD }, -- and north-west
	{ -383, -455.5, GATEWAY, SERVICE }, -- Gateway Drive x the Service Road (east of its curb ramp)
	{ -383, -749.5, COMMERCE, SERVICE }, -- Commerce Way x the Service Road, south-east corner
	{ -567, -749.5, COMMERCE, LOOP }, -- Commerce Way's west end at the Westbridge Loop
}

function Streets.signs()
	local m = section("Signs")
	for _, s in SIGNS do
		streetSign(m, s[1], s[2], s[3], s[4])
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- RoadEnd
----------------------------------------------------------------------------------------------------
-- Gateway Drive (z -451..-419) ends at x -594, where it bends north into the Westbridge Loop
-- (x -594..-572). West of it: lawn to the academy's hedge line (x -648..-645), the fleet shed's back
-- wall at z -460 and Maple Creek's bank from z -409.
function Streets.roadEnd()
	local m = section("RoadEnd")
	-- the curb and sidewalk round the end: up the west side (on from the academy's frontage walk,
	-- x -598..-594, which stops at z -460) and along the south side to Gateway Drive's sidewalk
	-- (x -572..-412, z -419..-414), both at Commerce Park's walk height
	local walk = WB.model(m, "Sidewalk")
	WB.rect(walk, "Sidewalk", -598, -460, -594, -419, 0, WALK_Y, L.walk)
	WB.rect(walk, "Sidewalk", -598, -419, -572, -414, 0, WALK_Y, L.walk)
	-- the corner's sign, at its back corner
	streetSign(m, -597.5, -414.5, GATEWAY, LOOP)
	-- a planted bed facing the end of the road, five in from the walk, and three trees behind it
	-- (an oak and two maples, the light 2- and 3-part kinds; every crown clear of the walk, the shed
	-- wall and the academy's hedge)
	local pl = WB.model(m, "Planting")
	WB.bed(pl, V(-606, 0, -435), { { 0, 0, 3.4 }, { 0.3, -5.2, 2.8 }, { 0.3, 5.2, 2.8 } }, 1201)
	WB.tree(pl, "StoreOak", -622, -444, 0.85, 1203, 0)
	WB.tree(pl, "StoreMaple", -618, -425, 0.6, 1202, 0)
	WB.tree(pl, "StoreMaple", -634, -426, 0.45, 1204, 0)
	return m
end

----------------------------------------------------------------------------------------------------
-- TownLine
----------------------------------------------------------------------------------------------------
-- Maplewood (z > -242): Maple Ave x -14..14 (top 0.2), sidewalks x +-14..22 (top 0.8), lawn beyond.
-- Westbridge Boulevard (z < -243): road x -24..24, bike lanes x +-20..24, sidewalks x +-24..30, the
-- first median from z -249. Maplewood itself is not changed.
local TAPER_END = -279 -- where the curb reaches the boulevard's line (x +-24); the boulevard's
-- sidewalks start here and its bike lanes and edge lines 4 beyond (Entrance: WALKZONES, PAINT_FROM)
local PINE_FROM = V(31.61, 0, -250.40) -- the tree-line pine's trunk (Map.TreeLine, Kind Pine)
local PINE_TO = V(120, 0, -285) -- the greenbelt, 35 clear of every other tree (checked 2026-12-17)

function Streets.townLine()
	local m = section("TownLine")
	-- the one-stud gap in the road
	WB.rect(m, "Asphalt", -14, -243, 14, -242, 0, Y, L.asphalt)
	for _, s in { -1, 1 } do
		-- the sidewalk carried on from Maplewood's (x 14..22) to the boulevard's (x 24..30): the curb
		-- tapers out over 37 studs, the back edge steps out round the first lamp (x 25.3, z -251), all
		-- one walk at Maplewood's height. The back edge starts at x 24, the end of Maplewood's bare strip
		-- beside its walk (x 22..24, level with the walk's foot): started at 22, it left the strip's
		-- corner standing above the lowered lawn as a small dark block (seen in play 2026-12-17)
		local a, b, c = V(s * 14, WALK_Y / 2, -242), V(s * 24, WALK_Y / 2, -242), V(s * 30, WALK_Y / 2, -250)
		local d, e = V(s * 30, WALK_Y / 2, TAPER_END), V(s * 24, WALK_Y / 2, TAPER_END)
		WB.triangle(m, "Sidewalk", a, b, c, WALK_Y, L.walk)
		WB.triangle(m, "Sidewalk", a, c, d, WALK_Y, L.walk)
		WB.triangle(m, "Sidewalk", a, d, e, WALK_Y, L.walk)
		-- Maple Ave's centre line opening out to the median's edge lines
		WB.line(m, V(0, 0, -243), V(s * 3.5, 0, -249), 0.3, L.yellow, Y)
	end
	-- bladeless ground under the road and the walks, in one-stud steps that stay inside the walk's
	-- back edge (GrassService adds 0.5 round each; one wide box left a raised bare patch outside it)
	for k = 0, 5 do
		WB.noGrass(m, -(21.5 + k), -243 - k, 21.5 + k, -242.5 - k)
	end
	-- the pine (moved once; MovedFrom marks it)
	local line = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("TreeLine")
	for _, t in line and line:GetChildren() or {} do
		local b = t:GetAttribute("TreeBase")
		if t:IsA("Model") and typeof(b) == "Vector3" and math.abs(b.X - PINE_FROM.X) < 0.5 and math.abs(b.Z - PINE_FROM.Z) < 0.5 then
			local d = V(PINE_TO.X - b.X, 0, PINE_TO.Z - b.Z)
			t:PivotTo(t:GetPivot() + d)
			t:SetAttribute("TreeBase", b + d)
			t:SetAttribute("MovedFrom", b)
			print(string.format("[Streets] TownLine: the pine moved from (%.1f, %.1f) to (%.1f, %.1f)", b.X, b.Z, b.X + d.X, b.Z + d.Z))
		end
	end
	return m
end

local SECTIONS = {
	Labels = Streets.labels,
	Signs = Streets.signs,
	RoadEnd = Streets.roadEnd,
	TownLine = Streets.townLine,
}

function Streets.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, m and WB.finish(m) or 0
end

return Streets
