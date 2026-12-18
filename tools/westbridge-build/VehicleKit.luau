--!nocheck
-- The vehicle library's builders (2026-12-17; docs/world/VEHICLE_LIBRARY.md, the library's keeper is
-- the vehicle specialist session). Each builds one approved base model from the library's pieces in
-- ServerStorage.GrindLineAssets, ready for a playable version later:
--   - separate wheels, one part per side of each axle (`Axle` and `Side` attributes), so they can
--     go on joints and spin, the front ones steer;
--   - simple invisible collision boxes; the detailed meshes don't collide, touch or take queries;
--   - a `DriverSeat` attachment (the seat point), coupling attachments (`FifthWheel`, `KingpinPoint`);
--   - the measurements as attributes (VEHICLE_LIBRARY.md section 3).
-- Static for now: anchored, no scripts, no seats, `Operational` false. No driving, prices or fuel.
--   VK.sleeperTractor(opts)    the sleeper tractor; opts.paint is a VK.PAINT name (default White)
--   VK.dryVan53(opts)          the 53-ft dry van trailer; opts.livery is a VK.LIVERY name (default none)
--   VK.rig(tractor, trailer)   couples them (the trailer's kingpin on the fifth wheel) in one model
--   VK.paint(model, paint)     repaints a tractor: every part tagged `Paint` (a name or a Vector3)
--   VK.livery(trailer, name)   a company's lettering card and band on each side of a trailer
--   VK.saveLibrary(A)          saves SleeperTractor, DryVan53 and SleeperRig53 into A
-- Every model is built at the origin: its pivot on the ground under its middle, its front to -Z.
-- Place it with PivotTo.
--
-- The pieces (GrindLineAssets.VehicleParts, made 2026-12-17):
--   SleeperBody     the cab and sleeper: a Part with a SpecialMesh, from a Studio-generated tractor
--                   with its proportions corrected (x 1.28, to 13.5 high and 26 long). Its texture is
--                   white; paint tints it through the mesh's VertexColor. `Mount` is its place.
--   SleeperChassis  the frame, fuel tanks, steps and fifth wheel, generated with the body; scaled so
--                   the fifth wheel's top is 4.25 (a 53-ft van's floor then sits at 4.5)
--   SteerL/R, DualL/R  the 26-ft box truck's approved wheels, cut per side, 3.44 across (11R22.5);
--                   `AxleOffset` is each half's place from its axle's centre
-- The 53-ft van is the approved 28-ft pup (GrindLineAssets.AcademyPup) lengthened: its box, floor,
-- frame, gear, suspension and rear, with the tandem slid to 45.5 behind the kingpin (WB-67).
local VK = {}
local V = Vector3.new

-- Paint for the tractor (multiplies the white texture: glass, tyres and the dark trim stay dark).
VK.PAINT = {
	White = V(1, 1, 1),
	Silver = V(0.8, 0.82, 0.85),
	Charcoal = V(0.3, 0.31, 0.33),
	Red = V(0.72, 0.1, 0.09),
	Burgundy = V(0.48, 0.08, 0.13),
	Blue = V(0.16, 0.3, 0.62),
	Green = V(0.12, 0.38, 0.22),
}

-- Trailer liveries: the name and a line on a card on each side, a painted band under them.
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local SANS = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
VK.LIVERY = {
	Keystone = {
		name = "KEYSTONE FOODS",
		line = "WHOLESALE FOOD DISTRIBUTION",
		text = Color3.fromRGB(30, 48, 90),
		band = Color3.fromRGB(42, 66, 120),
		nameFont = SERIF,
		lineFont = SANS,
	},
}

-- The sleeper tractor as built (measured in Grind Line Test, 2026-12-17).
VK.SLEEPER = {
	length = 26, width = 8.1, mirrors = 8.84, height = 13.5,
	steerZ = -8.606, tandemZ = 8.686, axleGap = 4.3, wheelD = 3.44,
	fifthZ = 10.5, fifthY = 4.25, cabBackZ = 2.31,
	turn = 36.4, -- the front axle's centre-line radius at full lock: the WB-67's steering angle (28.4°)
}
-- The 53-ft dry van.
VK.VAN53 = {
	length = 53, width = 8.5, height = 13.5, floor = 4.5,
	kingpin = 3, tandem = 45.5, axleGap = 4.1, wheelD = 3.44,
	sideX = 4.03, -- the box's side wall, measured by ray
}

local function pieces()
	local A = game:GetService("ServerStorage"):WaitForChild("GrindLineAssets")
	return A:WaitForChild("VehicleParts"), A:WaitForChild("AcademyPup")
end

-- Detailed parts: anchored, and they don't collide, touch or take queries.
local function prop(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

-- An invisible collision box between the corners (the model's frame).
local function collider(m, name, x0, x1, y0, y1, z0, z1)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = V(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Parent = m
	return p
end

local function attach(part, name, cf)
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = part.CFrame:ToObjectSpace(cf)
	a.Parent = part
	return a
end

local function setAll(m, t)
	for k, v in t do m:SetAttribute(k, v) end
end

-- One axle's wheels from the library's halves.
local function axle(m, P, kind, name, y, z)
	for _, side in { "L", "R" } do
		local src = P[kind .. side]
		local w = prop(src:Clone())
		w.Name = name .. side
		w.CFrame = CFrame.new(0, y, z) * src:GetAttribute("AxleOffset")
		w:SetAttribute("AxleOffset", nil)
		w:SetAttribute("Axle", name)
		w:SetAttribute("Side", side)
		w.Parent = m
	end
end

function VK.paint(m, paint)
	local c = if typeof(paint) == "Vector3" then paint else (VK.PAINT[paint] or VK.PAINT.White)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Paint") then
			local sm = d:FindFirstChildWhichIsA("SpecialMesh")
			if sm then sm.VertexColor = c end
		end
	end
	m:SetAttribute("Paint", if typeof(paint) == "string" then paint else "Custom")
end

function VK.sleeperTractor(opts)
	opts = opts or {}
	local P = pieces()
	local S = VK.SLEEPER
	local m = Instance.new("Model")
	m.Name = opts.name or "SleeperTractor"
	for _, n in { "SleeperBody", "SleeperChassis" } do
		local p = prop(P[n]:Clone())
		p.Name = if n == "SleeperBody" then "Body" else "Chassis"
		p.CFrame = p:GetAttribute("Mount")
		p:SetAttribute("Mount", nil)
		p.Parent = m
	end
	local R = S.wheelD / 2
	axle(m, P, "Steer", "SteerWheel", R, S.steerZ)
	axle(m, P, "Dual", "DriveWheel1", R, S.tandemZ - S.axleGap / 2)
	axle(m, P, "Dual", "DriveWheel2", R, S.tandemZ + S.axleGap / 2)
	-- two boxes: the cab, and the frame under the trailer's nose (one box would fill the trailer's)
	local half = S.length / 2
	local cab = collider(m, "CabCollider", -4.05, 4.05, 0.6, S.height - 0.05, -half + 0.05, S.cabBackZ)
	local frame = collider(m, "FrameCollider", -4.1, 4.1, 0.6, 3.4, S.cabBackZ, half - 0.05)
	attach(cab, "DriverSeat", CFrame.new(-1.9, 6.4, -4.6)) -- the driver's hip point, left side
	attach(frame, "FifthWheel", CFrame.new(0, S.fifthY, S.fifthZ))
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = S.length,
		Width = S.width,
		WidthMirrors = S.mirrors,
		Height = S.height,
		Wheelbase = S.tandemZ - S.steerZ, -- to the tandem's centre
		FrontOverhang = half + S.steerZ,
		RearOverhang = half - (S.tandemZ + S.axleGap / 2), -- behind the rear axle
		WheelRadius = R,
		TurnRadius = S.turn,
		FifthWheelHeight = S.fifthY,
		Class = "A",
		LibraryKind = "SleeperTractor",
		Livery = opts.livery or "None",
		Operational = false,
	})
	VK.paint(m, opts.paint or "White")
	return m
end

function VK.livery(t, name)
	local L = VK.LIVERY[name]
	if not L then return end
	local D = VK.VAN53
	for _, s in { -1, 1 } do
		local n = V(s, 0, 0)
		local band = prop(Instance.new("Part"))
		band.Name = "LiveryBand"
		band.Size = V(44, 0.9, 0.04)
		band.CFrame = CFrame.lookAt(V(s * (D.sideX + 0.03), 6.2, 0), V(s * (D.sideX + 0.03), 6.2, 0) + n)
		band.Material = Enum.Material.SmoothPlastic
		band.Color = L.band
		band.CastShadow = false
		band.Parent = t
		local card = prop(Instance.new("Part"))
		card.Name = "Livery"
		card.Size = V(42, 5.6, 0.04)
		card.Transparency = 1
		card.CastShadow = false
		card.CFrame = CFrame.lookAt(V(s * (D.sideX + 0.05), 9.7, 0), V(s * (D.sideX + 0.05), 9.7, 0) + n)
		card.Parent = t
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 20
		gui.LightInfluence = 0.8
		gui.MaxDistance = 1000
		gui.Parent = card
		for _, r in { { L.name, L.nameFont, 0, 0.74 }, { L.line, L.lineFont, 0.78, 1 } } do
			local f = Instance.new("TextLabel")
			f.BackgroundTransparency = 1
			f.BorderSizePixel = 0
			f.Position = UDim2.fromScale(0, r[3])
			f.Size = UDim2.fromScale(1, r[4] - r[3])
			f.Text = r[1]
			f.FontFace = r[2]
			f.TextColor3 = L.text
			f.TextScaled = true
			f.Parent = gui
		end
	end
	t:SetAttribute("Livery", name)
end

function VK.dryVan53(opts)
	opts = opts or {}
	local P, pup = pieces()
	local D = VK.VAN53
	local L, W = D.length, D.width
	local HALF = L / 2
	-- the pup's parts are placed relative to its pivot, 6.755 above the ground
	local G = CFrame.new(0, 6.755, 0)
	local m = Instance.new("Model")
	m.Name = opts.name or "DryVan53"
	local src = {}
	for _, p in pup:GetDescendants() do
		if p:IsA("BasePart") then
			src[p.Name] = src[p.Name] or {}
			table.insert(src[p.Name], p)
		end
	end
	local piv = pup:GetPivot()
	local function relOf(n, i) return piv:ToObjectSpace(src[n][i or 1].CFrame) end
	local function copy(n, i, rel, size)
		local p = prop(src[n][i or 1]:Clone())
		if size then p.Size = size end
		p.CFrame = G * rel
		p.Parent = m
		return p
	end
	-- the box, its floor (top 4.5 above the ground) and the front wall the box's mesh lacks
	copy("CargoBox", 1, CFrame.new(0, 1.74, 0), V(W, 10, L))
	copy("FloorPlate", 1, CFrame.new(0, -2.36, 0), V(W - 0.2, 0.2, L - 0.4))
	copy("FrontWall", 1, CFrame.new(0, 2.12, -HALF + 0.87), V(W * 0.955, 8.75, 0.15))
	-- the upper coupler plate over the fifth wheel (its underside 4.25 up), the frame behind it
	local KZ = -HALF + D.kingpin
	local coupler = copy("FloorPlate", 1, CFrame.new(0, -2.38, -HALF + 3.25), V(W - 0.3, 0.25, 6.5))
	coupler.Name = "UpperCoupler"
	local r0, r1 = KZ + 3.5, HALF - 0.5
	for i, x in { -2.6, 2.6 } do copy("MainRail", i, CFrame.new(x, -2.76, (r0 + r1) / 2), V(0.45, 0.6, r1 - r0)) end
	for _, z in { -15, -6, 3, 12 } do copy("CrossMember", 1, CFrame.new(0, -2.86, z)) end
	-- the landing gear, 11 from the front
	local LZ = -HALF + 11
	for i = 1, 2 do
		for _, n in { "LandingLeg", "LegSleeve", "SandShoe", "Brace" } do
			copy(n, i, relOf(n, i) + V(0, 0, LZ - (-5.03)))
		end
	end
	for _, n in { "GearShaft", "CrankShaft", "CrankHandle" } do copy(n, 1, relOf(n) + V(0, 0, LZ - (-5.03))) end
	-- the sliding tandem: 45.5 behind the kingpin, axles 4.1 apart, the pup's suspension on each
	local TC = KZ + D.tandem
	for k, az in { TC - D.axleGap / 2, TC + D.axleGap / 2 } do
		axle(m, P, "Dual", "Wheel" .. k, D.wheelD / 2, az)
		for i, x in { -2.6, 2.6 } do
			copy("TrailingArm", i, CFrame.new(x, -4.86, az))
			local ar = relOf("AirSpring", i)
			copy("AirSpring", i, CFrame.new(x, -3.51, az + 1.9) * (ar - ar.Position))
			copy("SuspensionHanger", i, CFrame.new(x, -4.01, az - 2.2))
		end
	end
	for i, x in { -3.09, 3.09 } do copy("MudFlap", i, CFrame.new(x, -5.21, TC + D.axleGap / 2 + 2.16)) end
	-- the rear: posts, underride bar, tape, sill and lights, as the pup's
	for _, n in { "RearPost", "UnderrideBar", "ConspicuityTape", "RearSill", "TailLight" } do
		for i = 1, #src[n] do
			local r = relOf(n, i)
			local x = r.X * (if n == "TailLight" then W / 8.79 else 1)
			copy(n, i, CFrame.new(x, r.Y, r.Z + (HALF - 14)) * (r - r.Position), if n == "RearSill" then V(W, 0.6, 0.3) else nil)
		end
	end
	-- the kingpin, under the coupler plate
	local kp = prop(Instance.new("Part"))
	kp.Name = "Kingpin"
	kp.Shape = Enum.PartType.Cylinder
	kp.Size = V(0.6, 0.35, 0.35)
	kp.Material = Enum.Material.Metal
	kp.Color = Color3.fromRGB(60, 62, 66)
	kp.CFrame = G * CFrame.new(0, -2.68, KZ) * CFrame.Angles(0, 0, math.pi / 2)
	kp.Parent = m
	local box = collider(m, "BoxCollider", -4.2, 4.2, 3.6, D.height - 0.05, -HALF + 0.05, HALF - 0.05)
	attach(box, "KingpinPoint", CFrame.new(0, 4.25, KZ))
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = L,
		Width = W,
		Height = D.height,
		Wheelbase = D.tandem, -- the kingpin to the tandem's centre
		FrontOverhang = D.kingpin, -- ahead of the kingpin
		RearOverhang = HALF - (TC + D.axleGap / 2), -- behind the rear axle
		WheelRadius = D.wheelD / 2,
		CargoFloor = D.floor,
		KingpinHeight = 4.25,
		Class = "A",
		LibraryKind = "DryVan53",
		Livery = "None",
		Operational = false,
	})
	if opts.livery then VK.livery(m, opts.livery) end
	return m
end

-- Couples a tractor and a trailer (both as built, at the origin) into one model; its pivot on the
-- ground under the rig's middle.
function VK.rig(tractor, trailer, name)
	local m = Instance.new("Model")
	m.Name = name or "SleeperRig53"
	tractor.Name = "Tractor"
	trailer.Name = "Trailer"
	local fw = tractor:FindFirstChild("FifthWheel", true)
	local kp = trailer:FindFirstChild("KingpinPoint", true)
	trailer:PivotTo(fw.WorldCFrame * kp.WorldCFrame:ToObjectSpace(trailer:GetPivot()))
	tractor.Parent = m
	trailer.Parent = m
	local front = -tractor:GetAttribute("Length") / 2
	local rear = trailer:GetPivot().Z + trailer:GetAttribute("Length") / 2
	m.WorldPivot = CFrame.new(0, 0, (front + rear) / 2)
	setAll(m, {
		Length = rear - front,
		Width = trailer:GetAttribute("Width"),
		Height = math.max(tractor:GetAttribute("Height"), trailer:GetAttribute("Height")),
		Wheelbase = tractor:GetAttribute("Wheelbase"),
		TrailerWheelbase = trailer:GetAttribute("Wheelbase"),
		TurnRadius = tractor:GetAttribute("TurnRadius"),
		CargoFloor = trailer:GetAttribute("CargoFloor"),
		Class = "A",
		LibraryKind = "SleeperRig53",
		Livery = trailer:GetAttribute("Livery"),
		Operational = false,
	})
	return m
end

-- Saves the three base models into the asset store (A = ServerStorage.GrindLineAssets).
function VK.saveLibrary(A)
	for _, n in { "SleeperTractor", "DryVan53", "SleeperRig53" } do
		local old = A:FindFirstChild(n)
		if old then old:Destroy() end
	end
	VK.sleeperTractor().Parent = A
	VK.dryVan53().Parent = A
	VK.rig(VK.sleeperTractor(), VK.dryVan53()).Parent = A
end

return VK
