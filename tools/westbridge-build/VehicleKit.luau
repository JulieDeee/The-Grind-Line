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
--   VK.paint(model, paint)     repaints a vehicle: every part tagged `Paint` (a name or a Vector3)
--   VK.livery(trailer, name)   a company's lettering card and band on each side of a trailer
--   VK.boxTruck(opts)          the 26-ft box truck; opts.reefer = true for the refrigerated one,
--                              opts.paint for the cab
--   VK.courierVan(opts)        the compact courier van; opts.paint, opts.livery
--   VK.heavyDutyPickup(opts)   the crew-cab pickup with dual rear wheels; opts.paint, opts.livery
--   VK.utilityTruck(opts)      the same cab with a service body; opts.paint, opts.livery
--   VK.makeFlares(VP)          makes the pickup's fenders (FlareL/R) in VP by solid modelling
--   VK.saveLibrary(A)          saves SleeperTractor, DryVan53, SleeperRig53, BoxTruck,
--                              RefrigeratedBoxTruck, CourierVan, HeavyDutyPickup and UtilityTruck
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
--   CourierBody     the courier van: a Part with a SpecialMesh from a Studio-generated compact van,
--                   scaled 1.14 / 1.04 / 1.50 to 17 long and 7 high; `Mount` is its place
--   VanWheelL/R     the traffic van's wheels (tyre and rim), 2.18 across, their pivots at the hub
--   WorkCab, WorkBed  the heavy-duty pickup's cab and bed: Parts with SpecialMeshes from a
--                   Studio-generated crew-cab pickup, scaled 1.0 / 1.15 / 1.6 to 21 long
--   FlareL/R        the pickup's dual-wheel fenders (VK.makeFlares)
-- The 53-ft van is the approved 28-ft pup (GrindLineAssets.AcademyPup) lengthened: its box, floor,
-- frame, gear, suspension and rear, with the tandem slid to 45.5 behind the kingpin (WB-67).
local VK = {}
local V = Vector3.new

-- Paint (multiplies the white textures: glass, tyres and the dark trim stay dark; plain parts
-- tagged `PaintBase` take that colour times the paint).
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

-- One axle's wheels from the library's halves (stored 3.44 across; `d` resizes them, as the box
-- truck's own 2.94 and 3.12).
local function axle(m, P, kind, name, y, z, d)
	local k = (d or 3.44) / 3.44
	for _, side in { "L", "R" } do
		local src = P[kind .. side]
		local w = prop(src:Clone())
		w.Name = name .. side
		local o = src:GetAttribute("AxleOffset")
		w.Size = V(src.Size.X, src.Size.Y * k, src.Size.Z * k)
		w.CFrame = CFrame.new(0, y, z) * CFrame.new(o.X, o.Y * k, o.Z * k) * (o - o.Position)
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
			local base = d:GetAttribute("PaintBase")
			if sm then
				sm.VertexColor = c
			elseif base then
				d.Color = Color3.new(base.R * c.X, base.G * c.Y, base.B * c.Z)
			end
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

-- The 26-ft box truck (approved, VEHICLE_LIBRARY.md section 4), playable-ready: the meshes and parts
-- of GrindLineAssets.AcademyBoxTruck (the parked-prop version the business builders place), its
-- wheels cut per side, its cab tinted like the tractor's. opts.reefer adds the refrigeration unit
-- on the box's front, above the cab (VK.reeferUnit, built from parts): the refrigerated box truck.
VK.BOX = {
	length = 30.81, width = 8.8, mirrors = 9.5, height = 12.48, floor = 4.07,
	ground = 5.3261, -- AcademyBoxTruck's pivot above the ground (its parts are placed from it)
	frontZ = -12.54, rearZ = 7.40, frontY = 1.496, rearY = 1.566, frontD = 2.94, rearD = 3.12,
	cabTop = 10.01, boxFront = -10.6,
	turn = 36.0,
}

-- A nose-mount refrigeration unit (5.4 wide, 2.1 high, 1.55 deep), its back against the box at
-- `at` (the back face's centre), facing -Z: a white housing with chamfered front edges, a slatted
-- condenser grille, a service panel, a badge and the mounting bracket.
function VK.reeferUnit(m, at)
	local u = Instance.new("Model")
	u.Name = "ReeferUnit"
	local WHITE, DARK, SLAT = Color3.fromRGB(236, 237, 235), Color3.fromRGB(28, 30, 32), Color3.fromRGB(70, 74, 78)
	local function part(name, size, cf, colour, material, class)
		local p = prop(Instance.new(class or "Part"))
		p.Name = name
		p.Size = size
		p.CFrame = at * cf
		p.Color = colour
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = u
		return p
	end
	local W, H = 5.4, 2.1
	part("Housing", V(W, H, 1.2), CFrame.new(0, 0, -0.6), WHITE)
	part("Fascia", V(W, H - 0.6, 0.35), CFrame.new(0, 0, -1.375), WHITE)
	part("TopChamfer", V(W, 0.3, 0.35), CFrame.new(0, H / 2 - 0.15, -1.375), WHITE, nil, "WedgePart")
	part("BottomChamfer", V(W, 0.3, 0.35), CFrame.new(0, -H / 2 + 0.15, -1.375) * CFrame.Angles(0, 0, math.pi), WHITE, nil, "WedgePart")
	part("Grille", V(3.7, 1.05, 0.06), CFrame.new(-0.45, -0.05, -1.575), DARK)
	for i = 1, 5 do
		part("GrilleSlat", V(3.6, 0.07, 0.05), CFrame.new(-0.45, -0.47 + (i - 1) * 0.21, -1.61), SLAT, Enum.Material.Metal)
	end
	part("ServicePanel", V(1.0, 1.05, 0.05), CFrame.new(1.95, -0.05, -1.575), Color3.fromRGB(214, 216, 214))
	part("Badge", V(1.2, 0.2, 0.05), CFrame.new(-0.45, 0.62, -1.575), Color3.fromRGB(46, 84, 150))
	part("Bracket", V(W - 0.4, 0.1, 1.5), CFrame.new(0, -H / 2 - 0.05, -0.75), DARK, Enum.Material.Metal)
	u.Parent = m
	return u
end

function VK.boxTruck(opts)
	opts = opts or {}
	local P = pieces()
	local src = P.Parent:WaitForChild("AcademyBoxTruck")
	local B = VK.BOX
	local G = CFrame.new(0, B.ground, 0)
	local piv = src:GetPivot()
	local m = Instance.new("Model")
	m.Name = opts.name or (if opts.reefer then "RefrigeratedBoxTruck" else "BoxTruck")
	for _, p in src:GetChildren() do
		if p:IsA("BasePart") and not p.Name:find("Wheels") then
			local c
			if p.Name == "Cab" then
				c = Instance.new("Part")
				c.Name = "Cab"
				c.Size = p.Size
				local sm = Instance.new("SpecialMesh")
				sm.MeshType = Enum.MeshType.FileMesh
				sm.MeshId = p.MeshId
				sm.TextureId = p.TextureID
				sm.Scale = p.Size / p.MeshSize
				sm.Parent = c
				c:SetAttribute("Paint", true)
			else
				c = p:Clone()
			end
			prop(c)
			c.CFrame = G * piv:ToObjectSpace(p.CFrame)
			c.Parent = m
		end
	end
	axle(m, P, "Steer", "SteerWheel", B.frontY, B.frontZ, B.frontD)
	axle(m, P, "Dual", "DriveWheel", B.rearY, B.rearZ, B.rearD)
	if opts.reefer then VK.reeferUnit(m, CFrame.new(0, B.cabTop + 1.19, B.boxFront)) end
	local half = B.length / 2
	local cab = collider(m, "CabCollider", -4.4, 4.4, 0.75, B.cabTop - 0.05, -half + 0.05, B.boxFront)
	collider(m, "BoxCollider", -4.4, 4.4, 3.4, B.height - 0.05, B.boxFront, half - 0.05)
	attach(cab, "DriverSeat", CFrame.new(-1.9, 4.6, -12.3)) -- the driver's hip point, left side
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = B.length,
		Width = B.width,
		WidthMirrors = B.mirrors,
		Height = B.height,
		Wheelbase = B.rearZ - B.frontZ,
		FrontOverhang = half + B.frontZ,
		RearOverhang = half - B.rearZ,
		WheelRadius = B.rearD / 2,
		TurnRadius = B.turn,
		CargoFloor = B.floor,
		Class = "B",
		LibraryKind = if opts.reefer then "RefrigeratedBoxTruck" else "BoxTruck",
		Livery = opts.livery or "None",
		Operational = false,
	})
	VK.paint(m, opts.paint or "White")
	return m
end

-- The compact courier van (new, 2026-12-17), playable-ready: a generated body
-- (VehicleParts.CourierBody) on the traffic van's wheels (VanWheelL/R), with a plain badge over the
-- generator's made-up grille emblem. Its cargo bay is the van's, behind the seats.
VK.COURIER = {
	length = 16.98, width = 6.6, mirrors = 7.0, height = 7.0, floor = 1.9,
	axleZ = 5.377, wheelX = 2.51, wheelY = 1.09, wheelD = 2.18,
	turn = 20.4, -- the outer front wheel at full lock (36 degrees), as the other vans
}

function VK.courierVan(opts)
	opts = opts or {}
	local P = pieces()
	local C = VK.COURIER
	local m = Instance.new("Model")
	m.Name = opts.name or "CourierVan"
	local body = prop(P.CourierBody:Clone())
	body.Name = "Body"
	body.CFrame = body:GetAttribute("Mount")
	body:SetAttribute("Mount", nil)
	body:SetAttribute("Source", nil)
	body.Parent = m
	local badge = prop(Instance.new("Part"))
	badge.Name = "BadgeCover"
	badge.Shape = Enum.PartType.Cylinder
	badge.Size = V(0.1, 0.52, 0.64)
	badge.CFrame = CFrame.new(0, 2.636, -8.455) * CFrame.Angles(0, math.pi / 2, 0)
	badge.Color = Color3.fromRGB(22, 23, 25)
	badge.Material = Enum.Material.SmoothPlastic
	badge.Parent = m
	for _, a in { { "SteerWheel", -C.axleZ }, { "DriveWheel", C.axleZ } } do
		for _, side in { "L", "R" } do
			local w = P["VanWheel" .. side]:Clone()
			w.Name = a[1] .. side
			for _, d in w:GetDescendants() do
				if d:IsA("BasePart") then prop(d) end
			end
			w:PivotTo(CFrame.new((side == "L" and -1 or 1) * C.wheelX, C.wheelY, a[2]) * w:GetPivot().Rotation)
			w.Parent = m
		end
	end
	local half = C.length / 2
	local col = collider(m, "BodyCollider", -C.width / 2, C.width / 2, 0.85, C.height - 0.05, -half + 0.05, half - 0.05)
	attach(col, "DriverSeat", CFrame.new(-1.4, 2.9, -1.6)) -- the driver's hip point, left side
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = C.length,
		Width = C.width,
		WidthMirrors = C.mirrors,
		Height = C.height,
		Wheelbase = 2 * C.axleZ,
		FrontOverhang = half - C.axleZ,
		RearOverhang = half - C.axleZ,
		WheelRadius = C.wheelD / 2,
		TurnRadius = C.turn,
		CargoFloor = C.floor,
		Class = "None",
		LibraryKind = "CourierVan",
		Livery = opts.livery or "None",
		Operational = false,
	})
	VK.paint(m, opts.paint or "White")
	return m
end

-- The heavy-duty pickup and the utility truck (new, 2026-12-17) share one cab: a generated crew-cab
-- pickup (VehicleParts.WorkCab, and WorkBed for the pickup's bed), stretched to 21 long, on the
-- traffic van's wheels at 2.9 across, with dual rear wheels. The generator's badges and lettering
-- are covered: a plain grille badge, black door mouldings and a black strip across the tailgate.
VK.WORK = {
	frontZ = -6.816, rearZ = 6.624, wheelD = 2.9, frontX = 2.92,
	dualInner = 2.55, dualOuter = 3.62, dualWidth = 0.8, -- the dual tyres are 0.8 of the van's width
	nose = -10.5, cabBack = 3.3, roof = 6.76, side = 3.3,
	turn = 25.3, -- the outer front wheel at full lock (36 degrees), as the other vans
}
local DARK, TRIM, WELL = Color3.fromRGB(22, 23, 25), Color3.fromRGB(40, 41, 44), Color3.fromRGB(18, 18, 19)
local Z90 = CFrame.Angles(0, math.pi / 2, 0)

-- A plain part: trim, covers and the service body's panels.
local function piece(m, name, size, cf, colour, material, shape)
	local p = prop(Instance.new("Part"))
	p.Name = name
	if shape then p.Shape = shape end
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = m
	return p
end

-- A part that takes the paint: `PaintBase` times the paint colour.
local function painted(p, base)
	p:SetAttribute("Paint", true)
	p:SetAttribute("PaintBase", base)
	return p
end

-- The traffic van's wheel at diameter d; k narrows the tyre and rim (the dual wheels).
local function vanWheel(P, side, d, k)
	local w = P["VanWheel" .. side]:Clone()
	local tire = w:FindFirstChild("tire", true)
	w:ScaleTo(w:GetScale() * d / tire.Size.Y)
	local wp = w:GetPivot()
	for _, q in w:GetDescendants() do
		if q:IsA("BasePart") then
			prop(q)
			if k then
				local r = wp:ToObjectSpace(q.CFrame)
				q.Size = V(q.Size.X * k, q.Size.Y, q.Size.Z)
				q.CFrame = wp * CFrame.new(r.X * k, r.Y, r.Z) * r.Rotation
			end
		end
	end
	return w
end

local function placeWheel(m, w, name, x, y, z)
	w.Name = name
	w:PivotTo(CFrame.new(x, y, z) * w:GetPivot().Rotation)
	w.Parent = m
end

-- The shared cab: its mesh, covers, front wheels, the rear duals, the cab's collider and the seat.
local function workCab(m, P)
	local W = VK.WORK
	local cab = prop(P.WorkCab:Clone())
	cab.Name = "Cab"
	cab.CFrame = cab:GetAttribute("Mount")
	cab:SetAttribute("Mount", nil)
	cab:SetAttribute("Source", nil)
	cab.Parent = m
	piece(m, "GrilleBadgeCover", V(0.12, 0.88, 1.1), CFrame.new(0.02, 3.95, -10.52) * Z90, DARK, nil, Enum.PartType.Cylinder)
	for _, s in { -1, 1 } do
		piece(m, "DoorMoulding", V(0.06, 0.17, 6.4), CFrame.new(s * 3.21, 3.0, -1.45), TRIM)
	end
	piece(m, "WheelWellFront", V(4.4, 1.7, 3.4), CFrame.new(0, 3.35, W.frontZ), WELL).CastShadow = false
	local r = W.wheelD / 2
	for _, s in { { "L", -1 }, { "R", 1 } } do
		placeWheel(m, vanWheel(P, s[1], W.wheelD), "SteerWheel" .. s[1], s[2] * W.frontX, r, W.frontZ)
		placeWheel(m, vanWheel(P, s[1], W.wheelD, W.dualWidth), "DriveWheel" .. s[1], s[2] * W.dualOuter, r, W.rearZ)
		placeWheel(m, vanWheel(P, s[1], W.wheelD, W.dualWidth), "DriveWheel" .. s[1] .. "Inner", s[2] * W.dualInner, r, W.rearZ)
	end
	piece(m, "RearAxle", V(5.0, 0.5, 0.5), CFrame.new(0, r, W.rearZ), DARK, Enum.Material.Metal, Enum.PartType.Cylinder)
	local col = collider(m, "CabCollider", -W.side, W.side, 1.0, W.roof - 0.05, W.nose + 0.05, W.cabBack)
	attach(col, "DriverSeat", CFrame.new(-1.5, 3.4, -2.6)) -- the driver's hip point, left side
	return col
end

-- Makes the heavy-duty pickup's dual-wheel fenders (VehicleParts.FlareL and FlareR) by solid
-- modelling: an arch in side view, bulging out over the outer tyres and curving back into the bed's
-- side at the top, with the wheel opening cut out. Run once when the library is made (it yields).
function VK.makeFlares(VP)
	local GS = game:GetService("GeometryService")
	local W = VK.WORK
	local function solid(shape, size, cf)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Size = size
		p.CFrame = cf
		p.Anchored = true
		return p
	end
	local top, foot, half, x = 3.95, 1.9, 2.75, 3.6
	local c = (top * top - half * half - foot * foot) / (2 * (top - foot))
	local R = top - c
	local block = solid(Enum.PartType.Block, V(1.3, top - foot, 2 * half), CFrame.new(x, (top + foot) / 2, W.rearZ))
	local arch = solid(Enum.PartType.Cylinder, V(2, 2 * R, 2 * R), CFrame.new(x, c, W.rearZ))
	local bulge = solid(Enum.PartType.Cylinder, V(8, 9.2, 9.2), CFrame.new(-0.42, 1.55, W.rearZ) * Z90)
	local hole = solid(Enum.PartType.Cylinder, V(3, 3.4, 3.4), CFrame.new(x, W.wheelD / 2, W.rearZ))
	-- one operation at a time: IntersectAsync joins all the other parts before intersecting
	local o = { CollisionFidelity = Enum.CollisionFidelity.Box, SplitApart = false }
	local f = GS:IntersectAsync(block, { arch }, o)[1]
	f = GS:IntersectAsync(f, { bulge }, o)[1]
	f = GS:SubtractAsync(f, { hole }, o)[1]
	f.Name = "FlareR"
	f.UsePartColor = true
	f.Material = Enum.Material.SmoothPlastic
	prop(f)
	local l = f:Clone()
	l.Name = "FlareL"
	l.CFrame = CFrame.new(0, 0, W.rearZ) * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, -W.rearZ) * f.CFrame
	for _, p in { f, l } do
		local old = VP:FindFirstChild(p.Name)
		if old then old:Destroy() end
		painted(p, Color3.new(0.85, 0.84, 0.81)) -- matched to the cab's white texture
		p.Parent = VP
	end
end

function VK.heavyDutyPickup(opts)
	opts = opts or {}
	local P = pieces()
	local W = VK.WORK
	local m = Instance.new("Model")
	m.Name = opts.name or "HeavyDutyPickup"
	workCab(m, P)
	local bed = prop(P.WorkBed:Clone())
	bed.Name = "Bed"
	bed.CFrame = bed:GetAttribute("Mount")
	bed:SetAttribute("Mount", nil)
	bed:SetAttribute("Source", nil)
	bed.Parent = m
	for _, n in { "FlareL", "FlareR" } do
		prop(P[n]:Clone()).Parent = m
	end
	piece(m, "TailgateBadgeCover", V(0.08, 0.36, 0.5), CFrame.new(0, 4.95, 10.47) * Z90, DARK, nil, Enum.PartType.Cylinder)
	piece(m, "TailgateStrip", V(4.9, 0.32, 0.06), CFrame.new(0, 3.45, 10.47), TRIM)
	piece(m, "WheelWellRear", V(4.1, 1.5, 3.4), CFrame.new(0, 3.45, W.rearZ), WELL).CastShadow = false
	collider(m, "BedCollider", -W.side, W.side, 1.9, 5.1, W.cabBack, 10.45)
	for _, s in { -1, 1 } do
		local a, b = s * W.side, s * 4.2
		collider(m, "FenderCollider", math.min(a, b), math.max(a, b), 1.9, 3.95, W.rearZ - 2.7, W.rearZ + 2.7)
	end
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = 21.0,
		Width = 8.4, -- over the rear fenders
		WidthMirrors = 8.4,
		Height = W.roof,
		Wheelbase = W.rearZ - W.frontZ,
		FrontOverhang = -W.nose + W.frontZ,
		RearOverhang = 10.5 - W.rearZ,
		WheelRadius = W.wheelD / 2,
		TurnRadius = W.turn,
		CargoFloor = 3.25,
		Class = "None",
		LibraryKind = "HeavyDutyPickup",
		Livery = opts.livery or "None",
		Operational = false,
	})
	VK.paint(m, opts.paint or "White")
	return m
end

-- The utility truck: the shared cab with a steel service body built from parts: tool compartments
-- down both sides with doors, seams and handles, the wheel wells over the duals, a diamond-plate
-- floor between them, a low tailgate, a headache rack behind the cab, lights and a step bumper.
VK.SERVICE = { front = 3.35, back = 11.3, outer = 4.1, inner = 2.5, base = 1.55, top = 5.8, floor = 3.15, wellFront = 5.0, wellBack = 8.25, wellTop = 3.4 }

function VK.utilityTruck(opts)
	opts = opts or {}
	local P = pieces()
	local W, S = VK.WORK, VK.SERVICE
	local m = Instance.new("Model")
	m.Name = opts.name or "UtilityTruck"
	workCab(m, P)
	local body = Instance.new("Model")
	body.Name = "ServiceBody"
	body.Parent = m
	local WHITE = Color3.new(0.93, 0.93, 0.92)
	local SEAM, CHROME = Color3.fromRGB(30, 31, 33), Color3.fromRGB(200, 202, 205)
	local depth = S.outer - S.inner
	for _, s in { -1, 1 } do
		local cx = s * (S.outer + S.inner) / 2
		-- compartment: its box, then on the outer face a dark seam, the door and its handle
		local function compartment(z0, z1, y0, y1, handleAtTop)
			painted(piece(body, "Compartment", V(depth, y1 - y0, z1 - z0), CFrame.new(cx, (y0 + y1) / 2, (z0 + z1) / 2), WHITE), WHITE)
			local face = s * S.outer
			piece(body, "DoorSeam", V(0.02, y1 - y0 - 0.16, z1 - z0 - 0.16), CFrame.new(face + s * 0.01, (y0 + y1) / 2, (z0 + z1) / 2), SEAM)
			painted(piece(body, "Door", V(0.04, y1 - y0 - 0.24, z1 - z0 - 0.24), CFrame.new(face + s * 0.03, (y0 + y1) / 2, (z0 + z1) / 2), WHITE), WHITE)
			local hy = if handleAtTop then y1 - 0.55 else y0 + 0.35
			piece(body, "LatchPlate", V(0.03, 0.26, 0.42), CFrame.new(face + s * 0.065, hy, (z0 + z1) / 2), SEAM, Enum.Material.Metal)
			piece(body, "Handle", V(0.08, 0.07, 0.34), CFrame.new(face + s * 0.11, hy, (z0 + z1) / 2), CHROME, Enum.Material.Metal)
		end
		compartment(S.front, S.wellFront, S.base, S.top, true)
		compartment(S.wellFront, S.wellBack, S.wellTop, S.top, false)
		compartment(S.wellBack, S.back, S.base, S.top, true)
		-- the wheel well's inner wall, so the far side isn't seen through it
		piece(body, "WheelWell", V(0.1, S.wellTop - S.base, S.wellBack - S.wellFront), CFrame.new(s * (S.inner - 0.4), (S.base + S.wellTop) / 2, (S.wellFront + S.wellBack) / 2), WELL).CastShadow = false
		-- the top's dark rubber edge, and the lights on the back
		piece(body, "TopEdge", V(depth + 0.04, 0.06, S.back - S.front + 0.04), CFrame.new(cx, S.top + 0.03, (S.front + S.back) / 2), SEAM)
		piece(body, "TailLight", V(0.5, 0.95, 0.06), CFrame.new(cx, S.base + 1.0, S.back + 0.03), Color3.fromRGB(170, 20, 18), Enum.Material.Glass)
		piece(body, "ReverseLight", V(0.5, 0.3, 0.06), CFrame.new(cx, S.base + 0.35, S.back + 0.03), Color3.fromRGB(235, 235, 230), Enum.Material.Glass)
		piece(body, "MarkerLight", V(0.3, 0.14, 0.06), CFrame.new(cx, S.top - 0.2, S.back + 0.03), Color3.fromRGB(190, 30, 25), Enum.Material.Glass)
		piece(body, "FrameRail", V(0.35, 0.6, S.back - W.cabBack), CFrame.new(s * 1.35, 2.0, (W.cabBack + S.back) / 2), DARK, Enum.Material.Metal)
		piece(body, "RackPost", V(0.18, 1.2, 0.18), CFrame.new(s * (S.inner - 0.1), S.top + 0.6, S.front + 0.12), DARK, Enum.Material.Metal)
	end
	painted(piece(body, "Floor", V(2 * S.inner, S.floor - S.base, S.back - S.front), CFrame.new(0, (S.base + S.floor) / 2, (S.front + S.back) / 2), WHITE), WHITE)
	piece(body, "FloorPlate", V(2 * S.inner, 0.03, S.back - S.front - 0.2), CFrame.new(0, S.floor + 0.015, (S.front + S.back) / 2), Color3.fromRGB(128, 130, 133), Enum.Material.DiamondPlate)
	painted(piece(body, "FrontWall", V(2 * S.inner, S.top - S.floor, 0.15), CFrame.new(0, (S.floor + S.top) / 2, S.front + 0.075), WHITE), WHITE)
	painted(piece(body, "Tailgate", V(2 * S.inner - 0.04, 1.2, 0.12), CFrame.new(0, S.floor + 0.6, S.back - 0.06), WHITE), WHITE)
	piece(body, "TailgateHandle", V(0.6, 0.08, 0.05), CFrame.new(0, S.floor + 1.0, S.back + 0.02), SEAM, Enum.Material.Metal)
	piece(body, "RackBar", V(2 * S.inner + 0.1, 0.18, 0.18), CFrame.new(0, S.top + 1.2, S.front + 0.12), DARK, Enum.Material.Metal)
	piece(body, "RackPanel", V(2 * S.inner - 0.2, 1.0, 0.05), CFrame.new(0, S.top + 0.6, S.front + 0.12), Color3.fromRGB(45, 46, 48), Enum.Material.Metal)
	piece(body, "Bumper", V(2 * S.outer - 0.2, 0.55, 0.4), CFrame.new(0, 1.65, S.back + 0.2), DARK, Enum.Material.Metal)
	piece(body, "BumperStep", V(2.4, 0.06, 0.36), CFrame.new(0, 1.95, S.back + 0.2), Color3.fromRGB(150, 152, 155), Enum.Material.DiamondPlate)
	for _, s in { -1, 1 } do
		local a, b = s * S.inner, s * S.outer
		collider(m, "CompartmentCollider", math.min(a, b), math.max(a, b), S.base, S.top, S.front, S.back)
	end
	collider(m, "FloorCollider", -S.inner, S.inner, S.base, S.floor, S.front, S.back)
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = S.back + 0.4 - W.nose,
		Width = 2 * S.outer + 0.2, -- over the door handles
		WidthMirrors = 2 * S.outer + 0.2,
		Height = S.top + 1.29, -- the rack's top
		Wheelbase = W.rearZ - W.frontZ,
		FrontOverhang = -W.nose + W.frontZ,
		RearOverhang = S.back + 0.4 - W.rearZ,
		WheelRadius = W.wheelD / 2,
		TurnRadius = W.turn,
		CargoFloor = S.floor,
		Class = "None",
		LibraryKind = "UtilityTruck",
		Livery = opts.livery or "None",
		Operational = false,
	})
	VK.paint(m, opts.paint or "White")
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

-- Saves the base models into the asset store (A = ServerStorage.GrindLineAssets).
function VK.saveLibrary(A)
	for _, n in { "SleeperTractor", "DryVan53", "SleeperRig53", "BoxTruck", "RefrigeratedBoxTruck", "CourierVan", "HeavyDutyPickup", "UtilityTruck" } do
		local old = A:FindFirstChild(n)
		if old then old:Destroy() end
	end
	VK.sleeperTractor().Parent = A
	VK.dryVan53().Parent = A
	VK.rig(VK.sleeperTractor(), VK.dryVan53()).Parent = A
	VK.boxTruck().Parent = A
	VK.boxTruck({ reefer = true }).Parent = A
	VK.courierVan().Parent = A
	VK.heavyDutyPickup().Parent = A
	VK.utilityTruck().Parent = A
end

return VK
