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
--   VK.workPickup(opts)        the standard work pickup: the same cab and bed on single rear wheels
--   VK.utilityTruck(opts)      the same cab with a service body; opts.paint, opts.livery
--   VK.towTruck(opts)          the flatbed (rollback) tow truck on the box truck's cab and chassis
--   VK.towCabMesh()            the box truck's cab without its roof fairing, as an EditableMesh
--   VK.makeFlares(VP)          makes the pickup's fenders (FlareL/R) in VP by solid modelling
--   VK.paintMask(...)          a body's texture with its alpha marking the paintwork (VK.MASK)
--   VK.maskPieces(VP, only, ids)  the bodies' paint masks in two steps: sends them to the helper;
--                              then, given the uploads' ids, remakes the bodies with them (and the
--                              tow truck's cab, VP.TowCab)
--   VK.saveImage(img, name)    sends a picture to the helper (assets/vehicles/<name>.png)
--   VK.saveMeshes(name, groups)  sends meshes to the helper (assets/vehicles/<name>.glb)
--   VK.parkedCar(name, ids)   ParkedSedan / ParkedSUV: the traffic cars merged, in two steps
--   VK.carStats, VK.lineUp, VK.clearLineUp   our own sedan and SUV: the candidates' measurements
--                              and pictures (the section "Our own sedan and SUV")
--   VK.carPieces, VK.carFronts, VK.carSource, VK.car, VK.saveCars   the chosen ones: pieces,
--                              clean fronts, original files,
--                              Sedan / SUV and ParkedSedan / ParkedSUV
--   VK.roadBike(ids)           the Road Bike players will ride (GrindLineAssets.RoadBike)
--   VK.rowBoat(kind, ids)     a row boat, "Lake" or "Club" (GrindLineAssets.RowBoatLake, RowBoatClub)
--   VK.saveLibrary(A)          saves SleeperTractor, DryVan53, SleeperRig53, BoxTruck,
--                              RefrigeratedBoxTruck, CourierVan, HeavyDutyPickup, WorkPickup,
--                              UtilityTruck and FlatbedTowTruck
-- Every model is built at the origin: its pivot on the ground under its middle, its front to -Z.
-- Place it with PivotTo.
--
-- The pieces (GrindLineAssets.VehicleParts, made 2026-12-17):
--   SleeperBody     the cab and sleeper, from a Studio-generated tractor with its proportions
--                   corrected (x 1.28, to 13.5 high and 26 long). `Mount` is its place.
--   SleeperChassis  the frame, fuel tanks, steps and fifth wheel, generated with the body; scaled so
--                   the fifth wheel's top is 4.25 (a 53-ft van's floor then sits at 4.5)
--   SteerL/R, DualL/R  the 26-ft box truck's approved wheels, cut per side, 3.44 across (11R22.5);
--                   `AxleOffset` is each half's place from its axle's centre
--   CourierBody     the courier van, from a Studio-generated compact van, scaled 1.14 / 1.04 / 1.50
--                   to 17 long and 7 high; `Mount` is its place
--   VanWheelL/R     the traffic van's wheels (tyre and rim), 2.18 across, their pivots at the hub
--   WorkCab, WorkBed  the pickups' cab and bed, from a Studio-generated crew-cab pickup, scaled
--                   1.0 / 1.15 / 1.6 to 21 long
--   BoxCab          the box truck's cab (AcademyBoxTruck's), at its place in the box truck
--   TowCab          the same cab without the roof fairing (VK.towCabMesh), for the tow truck; made by
--                   VK.maskPieces once Studio lets scripts upload (until then the tow truck keeps
--                   the box truck's cab)
--   FlareL/R        the pickup's dual-wheel fenders (VK.makeFlares)
-- The five painted bodies are MeshParts with a SurfaceAppearance (AlphaMode TintMask): its colour map
-- is the body's texture with a paint mask in the alpha (VK.paintMask), so paint tints the bodywork
-- only, and the lights, glass, plates, grilles, tyres and trim keep their own colours. `Mesh`,
-- `Texture` and `PaintMask` keep the asset ids (made 2026-12-18).
-- The 53-ft van is the approved 28-ft pup (GrindLineAssets.AcademyPup) lengthened: its box, floor,
-- frame, gear, suspension and rear, with the tandem slid to 45.5 behind the kingpin (WB-67).
local VK = {}
local V = Vector3.new

-- Paint: a body's SurfaceAppearance tints its masked paintwork (a Part with a SpecialMesh, the old
-- way, tints its whole texture); plain parts tagged `PaintBase` take that colour times the paint.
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
	Keystone = { -- (the key stays: builders ask for it by this name; the business is Harvest Foods since 2026-12-19)
		name = "HARVEST FOODS",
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

-- Paint never tints glass, lights, grilles, tyres or trim (the user's rule, 2026-12-18, for every
-- vehicle). A body that has no paint mask yet (a textured Part or MeshPart without a TintMask
-- SurfaceAppearance) would tint its whole picture, glass and lamps included, so a vehicle with such a
-- body stays factory white, all its paintwork with it so the parts match. The paint asked for is kept
-- in `PaintWanted` until the masks exist (VK.maskPieces), when rebuilding it paints it.
local function unmasked(d)
	if d:FindFirstChildWhichIsA("SurfaceAppearance") then return false end
	local sm = d:FindFirstChildWhichIsA("SpecialMesh")
	if sm then return sm.TextureId ~= "" end
	return d:IsA("MeshPart") and d.TextureID ~= ""
end

function VK.paint(m, paint)
	local c = if typeof(paint) == "Vector3" then paint else (VK.PAINT[paint] or VK.PAINT.White)
	local wanted = nil
	if c ~= VK.PAINT.White then
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("Paint") and unmasked(d) then
				wanted = if typeof(paint) == "string" then paint else "Custom"
				c = VK.PAINT.White
				break
			end
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Paint") then
			local sa = d:FindFirstChildWhichIsA("SurfaceAppearance")
			local sm = d:FindFirstChildWhichIsA("SpecialMesh")
			local base = d:GetAttribute("PaintBase")
			if sa then
				sa.Color = Color3.new(c.X, c.Y, c.Z)
			elseif sm then
				sm.VertexColor = c
			elseif base then
				d.Color = Color3.new(base.R * c.X, base.G * c.Y, base.B * c.Z)
			elseif d:IsA("MeshPart") and d.TextureID == "" then
				-- a plain untextured panel (the traffic sedan's and SUV's, and so the parked ones):
				-- coloured directly, as Maplewood's traffic does (fixed 2026-12-18; until then it
				-- stayed white while the model's Paint attribute named the colour)
				d.Color = Color3.new(c.X, c.Y, c.Z)
			end
		end
	end
	m:SetAttribute("Paint", if wanted then "White" elseif typeof(paint) == "string" then paint else "Custom")
	m:SetAttribute("PaintWanted", wanted)
end

-- Paint masks (2026-12-18). Which of a body's texture takes the paint: its light grey pixels (the
-- white bodywork) do, by colour (VK.MASK_RULE: coloured, dark and mid-grey pixels don't, so lights'
-- lenses, glass, tyres and the dark trim keep their colours). The boxes (in the vehicle's frame) take
-- out what the generator drew in the body's own white: headlights, number plates. A glass box also
-- darkens the white reflections drawn on a windscreen to the glass's tone; `maxUp` leaves out the
-- flatter faces in it (the bonnet's back edge, the roof's front).
local function mirrored(list)
	local out = {}
	for _, b in list do
		out[#out + 1] = b
		if b.mirror then
			out[#out + 1] = { lo = V(-b.hi.X, b.lo.Y, b.lo.Z), hi = V(-b.lo.X, b.hi.Y, b.hi.Z), glass = b.glass, maxUp = b.maxUp }
		end
	end
	return out
end
VK.MASK_RULE = { lum0 = 0.5, lum1 = 0.6, sat0 = 0.1, sat1 = 0.16 }
VK.MASK = {
	CourierBody = mirrored({
		{ lo = V(1.25, 2.6, -8.7), hi = V(2.3, 3.07, -7.0), mirror = true }, -- headlight, by the grille
		{ lo = V(2.3, 2.7, -8.7), hi = V(3.3, 3.2, -6.8), mirror = true }, -- headlight, round the corner
		{ lo = V(-1.0, 1.1, -8.8), hi = V(1.0, 2.3, -8.0) }, -- the front plate
		{ lo = V(-2.75, 4.35, -7.3), hi = V(2.75, 5.95, -4.6), glass = true, maxUp = 0.9 }, -- the windscreen
	}),
	WorkCab = {
		{ lo = V(-0.9, 1.3, -10.9), hi = V(0.9, 2.4, -10.0) }, -- the front plate
		{ lo = V(-2.5, 4.5, -5.6), hi = V(2.5, 6.5, -2.2), glass = true, maxUp = 0.9 }, -- the windscreen
	},
	WorkBed = {},
	SleeperBody = {},
	BoxCab = {
		{ lo = V(-3.15, 5.3, -15.5), hi = V(3.15, 8.85, -13.8), glass = true, maxUp = 0.9 }, -- the windscreen
	},
}
VK.MASK.TowCab = VK.MASK.BoxCab -- the same cab, in the same place

-- The texture of a mesh (both asset ids) with the paint mask in its alpha, as an EditableImage.
-- `scale` takes the mesh's own size to the body's, `frame` is the body's place in the vehicle.
function VK.paintMask(meshId, texId, scale, frame, boxes, rule)
	local AS = game:GetService("AssetService")
	rule = rule or VK.MASK_RULE
	local em = AS:CreateEditableMeshAsync(Content.fromUri(meshId))
	local img = AS:CreateEditableImageAsync(Content.fromUri(texId))
	local W, H = img.Size.X, img.Size.Y
	local buf = img:ReadPixelsBuffer(Vector2.zero, img.Size)
	local function ramp(x, a, b) return math.clamp((x - a) / (b - a), 0, 1) end
	for i = 0, W * H - 1 do
		local o = i * 4
		local r, g, b = buffer.readu8(buf, o), buffer.readu8(buf, o + 1), buffer.readu8(buf, o + 2)
		local hi, lo = math.max(r, g, b), math.min(r, g, b)
		local sat = if hi > 0 then (hi - lo) / hi else 0
		local a = ramp((r + g + b) / 765, rule.lum0, rule.lum1) * (1 - ramp(sat, rule.sat0, rule.sat1))
		buffer.writeu8(buf, o + 3, math.floor(a * 255 + 0.5))
		if i % 262144 == 262143 then task.wait() end
	end
	if boxes and #boxes > 0 then
		local mn, mx = Vector3.one * 1e9, -Vector3.one * 1e9
		for _, v in em:GetVertices() do
			local p = em:GetPosition(v)
			mn = mn:Min(p)
			mx = mx:Max(p)
		end
		local c = (mn + mx) / 2
		local function inside(p, b)
			return p.X >= b.lo.X and p.X <= b.hi.X and p.Y >= b.lo.Y and p.Y <= b.hi.Y and p.Z >= b.lo.Z and p.Z <= b.hi.Z
		end
		for _, f in em:GetFaces() do
			local vs, uvs = em:GetFaceVertices(f), em:GetFaceUVs(f)
			if #vs == 3 and #uvs == 3 then
				local P, lo3, hi3 = {}, Vector3.one * 1e9, -Vector3.one * 1e9
				for k = 1, 3 do
					P[k] = frame * ((em:GetPosition(vs[k]) - c) * scale)
					lo3 = lo3:Min(P[k])
					hi3 = hi3:Max(P[k])
				end
				local near = {}
				local n = (P[2] - P[1]):Cross(P[3] - P[1])
				local up = if n.Magnitude > 1e-9 then math.abs(n.Unit.Y) else 0
				for _, b in boxes do
					if hi3.X >= b.lo.X and lo3.X <= b.hi.X and hi3.Y >= b.lo.Y and lo3.Y <= b.hi.Y and hi3.Z >= b.lo.Z and lo3.Z <= b.hi.Z
						and not (b.maxUp and up > b.maxUp) then
						near[#near + 1] = b
					end
				end
				if #near > 0 then
					local U = {}
					for k = 1, 3 do
						local uv = em:GetUV(uvs[k])
						U[k] = Vector2.new(uv.X * W, uv.Y * H)
					end
					local d = (U[2].Y - U[3].Y) * (U[1].X - U[3].X) + (U[3].X - U[2].X) * (U[1].Y - U[3].Y)
					if math.abs(d) > 1e-9 then
						local x0 = math.max(0, math.floor(math.min(U[1].X, U[2].X, U[3].X)) - 1)
						local x1 = math.min(W - 1, math.ceil(math.max(U[1].X, U[2].X, U[3].X)) + 1)
						local y0 = math.max(0, math.floor(math.min(U[1].Y, U[2].Y, U[3].Y)) - 1)
						local y1 = math.min(H - 1, math.ceil(math.max(U[1].Y, U[2].Y, U[3].Y)) + 1)
						for py = y0, y1 do
							for px = x0, x1 do
								local qx, qy = px + 0.5, py + 0.5
								local l1 = ((U[2].Y - U[3].Y) * (qx - U[3].X) + (U[3].X - U[2].X) * (qy - U[3].Y)) / d
								local l2 = ((U[3].Y - U[1].Y) * (qx - U[3].X) + (U[1].X - U[3].X) * (qy - U[3].Y)) / d
								local l3 = 1 - l1 - l2
								if l1 >= -0.04 and l2 >= -0.04 and l3 >= -0.04 then
									local p = P[1] * l1 + P[2] * l2 + P[3] * l3
									for _, b in near do
										if inside(p, b) then
											local o = (py * W + px) * 4
											buffer.writeu8(buf, o + 3, 0)
											if b.glass then
												local r, g, bb = buffer.readu8(buf, o), buffer.readu8(buf, o + 1), buffer.readu8(buf, o + 2)
												local lum = (r + g + bb) / 765
												if lum > 0.42 then
													local k = 0.42 / lum
													buffer.writeu8(buf, o, math.floor(r * k * 0.85))
													buffer.writeu8(buf, o + 1, math.floor(g * k))
													buffer.writeu8(buf, o + 2, math.floor(bb * k))
												end
											end
											break
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end
	img:WritePixelsBuffer(Vector2.zero, img.Size, buf)
	em:Destroy()
	return img
end

-- The bodies' paint masks, in two steps, since Studio won't upload them itself (reworked 2026-12-18):
--   VK.maskPieces(VP, only)       makes each body's texture with its paint mask in the alpha and
--                                 sends it to the helper as Mask<Name>.png. The tow truck's cab needs
--                                 its own mesh first: until ids.TowCabMesh is given it sends
--                                 TowCabMesh.glb instead. Returns what it sent.
--   VK.maskPieces(VP, only, ids)  with the uploads' ids ({ CourierBody = "rbxassetid://...", ...,
--                                 TowCabMesh = the cab's mesh id }) remakes each of those bodies in VP
--                                 (GrindLineAssets.VehicleParts) as a MeshPart with its mask.
-- The bodies: CourierBody, WorkCab, WorkBed, SleeperBody, the box truck's cab (from AcademyBoxTruck;
-- it becomes VP.BoxCab) and TowCab. A body already masked is made again from its `Mesh` and `Texture`.
local function meshSize(em)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		lo, hi = lo:Min(p), hi:Max(p)
	end
	return hi - lo
end
function VK.maskPieces(VP, only, ids)
	local AS = game:GetService("AssetService")
	ids = ids or {}
	local made = {}
	local list = {}
	for _, n in { "CourierBody", "WorkCab", "WorkBed", "SleeperBody" } do
		local p = VP[n]
		local sm = p:FindFirstChildWhichIsA("SpecialMesh")
		list[#list + 1] = {
			name = n,
			mesh = p:GetAttribute("Mesh") or sm.MeshId,
			tex = p:GetAttribute("Texture") or sm.TextureId,
			size = p.Size,
			mount = p:GetAttribute("Mount"),
		}
	end
	local src = VP.Parent:WaitForChild("AcademyBoxTruck")
	local cab = src:WaitForChild("Cab")
	local boxMount = CFrame.new(0, VK.BOX.ground, 0) * src:GetPivot():ToObjectSpace(cab.CFrame)
	list[#list + 1] = {
		name = "BoxCab",
		mesh = cab.MeshId,
		tex = cab.TextureID,
		size = cab.Size,
		mount = boxMount,
	}
	-- the tow truck's cab: the box truck's without the fairing; its bottom stays where that cab's is
	if not only or table.find(only, "TowCab") then
		local em = VK.towCabMesh()
		if ids.TowCabMesh then
			list[#list + 1] = {
				name = "TowCab",
				mesh = ids.TowCabMesh,
				tex = cab.TextureID,
				size = meshSize(em), -- its true size, whatever units the upload used
				base = boxMount,
				baseSize = cab.Size,
			}
		else
			local _, answer = VK.saveMeshes("TowCabMesh", { { name = "TowCab", pieces = { { em = em, scale = Vector3.one, cf = CFrame.identity } } } })
			made[#made + 1] = "TowCabMesh.glb: " .. answer
		end
		em:Destroy()
	end
	for _, t in list do
		if not only or table.find(only, t.name) then
			local mp = AS:CreateMeshPartAsync(Content.fromUri(t.mesh), { CollisionFidelity = Enum.CollisionFidelity.Box })
			local size = t.size or mp.MeshSize
			local mount = t.mount or (t.base * CFrame.new(0, (size.Y - t.baseSize.Y) / 2, 0))
			local mask = ids[t.name]
			if not mask then
				local img = VK.paintMask(t.mesh, t.tex, size / mp.MeshSize, mount, VK.MASK[t.name])
				made[#made + 1] = `Mask{t.name}.png: ` .. VK.saveImage(img, "Mask" .. t.name)
				img:Destroy()
				mp:Destroy()
			else
				prop(mp)
				mp.Name = t.name
				mp.Size = size
				mp.CFrame = mount
				mp.CastShadow = true
				mp:SetAttribute("Mount", mount)
				mp:SetAttribute("Paint", true)
				mp:SetAttribute("Mesh", t.mesh)
				mp:SetAttribute("Texture", t.tex)
				mp:SetAttribute("PaintMask", mask)
				local sa = Instance.new("SurfaceAppearance")
				sa.AlphaMode = Enum.AlphaMode.TintMask
				sa.ColorMapContent = Content.fromUri(mask)
				sa.Parent = mp
				local old = VP:FindFirstChild(t.name)
				if old then
					old:Destroy()
				end
				mp.Parent = VP
				made[#made + 1] = t.name .. " " .. mask
			end
		end
	end
	return made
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

-- The box truck's cab, as a part that takes the paint (the masked BoxCab when the library has it).
local function boxCab(P, p)
	if P:FindFirstChild("BoxCab") then
		local c = P.BoxCab:Clone()
		c.Name = "Cab"
		c:SetAttribute("Mount", nil)
		return c
	end
	local c = Instance.new("Part")
	c.Name = "Cab"
	c.Size = p.Size
	local sm = Instance.new("SpecialMesh")
	sm.MeshType = Enum.MeshType.FileMesh
	sm.MeshId = p.MeshId
	sm.TextureId = p.TextureID
	sm.Scale = p.Size / p.MeshSize
	sm.Parent = c
	c:SetAttribute("Paint", true)
	return c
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
			local c = if p.Name == "Cab" then boxCab(P, p) else p:Clone()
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
local function workCab(m, P, single)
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
		if single then
			placeWheel(m, vanWheel(P, s[1], W.wheelD), "DriveWheel" .. s[1], s[2] * W.frontX, r, W.rearZ)
		else
			placeWheel(m, vanWheel(P, s[1], W.wheelD, W.dualWidth), "DriveWheel" .. s[1], s[2] * W.dualOuter, r, W.rearZ)
			placeWheel(m, vanWheel(P, s[1], W.wheelD, W.dualWidth), "DriveWheel" .. s[1] .. "Inner", s[2] * W.dualInner, r, W.rearZ)
		end
	end
	piece(m, "RearAxle", V(5.0, 0.5, 0.5), CFrame.new(0, r, W.rearZ), DARK, Enum.Material.Metal, Enum.PartType.Cylinder)
	local col = collider(m, "CabCollider", -W.side, W.side, 1.0, W.roof - 0.05, W.nose + 0.05, W.cabBack)
	attach(col, "DriverSeat", CFrame.new(-1.5, 3.4, -2.6)) -- the driver's hip point, left side
	return col
end

-- Makes the heavy-duty pickup's dual-wheel fenders (VehicleParts.FlareL and FlareR) by solid
-- modelling: an arch in side view, bulging out over the outer tyres, with the wheel opening cut out.
-- Its outer face curves back into the bed's side (3.39 out) at the top and tapers into it at the
-- front and back, so it grows out of the bed rather than sitting on it (2026-12-18). Run once when
-- the library is made (it yields).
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
	local top, foot, half, x = 4.26, 1.9, 2.75, 3.6
	local c = (top * top - half * half - foot * foot) / (2 * (top - foot))
	local R = top - c
	local block = solid(Enum.PartType.Block, V(1.3, top - foot, 2 * half), CFrame.new(x, (top + foot) / 2, W.rearZ))
	local arch = solid(Enum.PartType.Cylinder, V(2, 2 * R, 2 * R), CFrame.new(x, c, W.rearZ))
	local bulge = solid(Enum.PartType.Cylinder, V(8, 9.2, 9.2), CFrame.new(-0.42, 1.55, W.rearZ) * Z90)
	-- upright: 4.25 out over the axle, 3.3 at the ends (2.75 either side)
	local taper = solid(Enum.PartType.Cylinder, V(8, 8.912, 8.912), CFrame.new(-0.206, 2.9, W.rearZ) * CFrame.Angles(0, 0, math.pi / 2))
	local hole = solid(Enum.PartType.Cylinder, V(3, 3.4, 3.4), CFrame.new(x, W.wheelD / 2, W.rearZ))
	-- one operation at a time: IntersectAsync joins all the other parts before intersecting
	local o = { CollisionFidelity = Enum.CollisionFidelity.Box, SplitApart = false }
	local f = GS:IntersectAsync(block, { arch }, o)[1]
	f = GS:IntersectAsync(f, { bulge }, o)[1]
	f = GS:IntersectAsync(f, { taper }, o)[1]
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
		painted(p, Color3.new(0.75, 0.73, 0.69)) -- the bed's painted white, as its texture draws it
		p.Parent = VP
	end
end

function VK.heavyDutyPickup(opts)
	opts = opts or {}
	local P = pieces()
	local W = VK.WORK
	local single = opts.single
	local m = Instance.new("Model")
	m.Name = opts.name or (if single then "WorkPickup" else "HeavyDutyPickup")
	workCab(m, P, single)
	local bed = prop(P.WorkBed:Clone())
	bed.Name = "Bed"
	bed.CFrame = bed:GetAttribute("Mount")
	bed:SetAttribute("Mount", nil)
	bed:SetAttribute("Source", nil)
	bed.Parent = m
	if not single then
		for _, n in { "FlareL", "FlareR" } do
			prop(P[n]:Clone()).Parent = m
		end
	end
	piece(m, "TailgateBadgeCover", V(0.08, 0.36, 0.5), CFrame.new(0, 4.95, 10.47) * Z90, DARK, nil, Enum.PartType.Cylinder)
	piece(m, "TailgateStrip", V(4.9, 0.32, 0.06), CFrame.new(0, 3.45, 10.47), TRIM)
	piece(m, "WheelWellRear", V(4.1, 1.5, 3.4), CFrame.new(0, 3.45, W.rearZ), WELL).CastShadow = false
	collider(m, "BedCollider", -W.side, W.side, 1.9, 5.1, W.cabBack, 10.45)
	if not single then
		for _, s in { -1, 1 } do
			local a, b = s * W.side, s * 4.2
			collider(m, "FenderCollider", math.min(a, b), math.max(a, b), 1.9, 4.1, W.rearZ - 2.7, W.rearZ + 2.7)
		end
	end
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = 21.0,
		Width = if single then 6.8 else 8.4, -- over the rear fenders
		WidthMirrors = if single then 8.0 else 8.4,
		Height = W.roof,
		Wheelbase = W.rearZ - W.frontZ,
		FrontOverhang = -W.nose + W.frontZ,
		RearOverhang = 10.5 - W.rearZ,
		WheelRadius = W.wheelD / 2,
		TurnRadius = W.turn,
		CargoFloor = 3.25,
		Class = "None",
		LibraryKind = if single then "WorkPickup" else "HeavyDutyPickup",
		Livery = opts.livery or "None",
		Operational = false,
	})
	VK.paint(m, opts.paint or "White")
	return m
end

-- The standard work pickup (approved 2026-12-18): the heavy-duty pickup's cab and bed on single rear
-- wheels. The traffic pickup, a lifted off-road model, is kept for a premium lifestyle pickup later.
function VK.workPickup(opts)
	opts = table.clone(opts or {})
	opts.single = true
	return VK.heavyDutyPickup(opts)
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

-- The flatbed (rollback) tow truck (new, 2026-12-18): the approved box truck's chassis, frame and
-- wheels with a 21-long deck built from parts: a headboard a little behind the cab, side rails with
-- stake pockets, a sloped tail with its roller, the winch and its cable, the tilt cylinders, a
-- toolbox each side, a wheel lift folded under the tail, and an amber light bar on the cab. The frame
-- is cut back to end under the tail.
-- The user's corrections (2026-12-18):
--   * the cab has no roof fairing: VP.TowCab (VK.towCabMesh), once Studio lets scripts upload it;
--     until then the box truck's own cab, fairing and all (`opts.cab` lends one for a preview);
--   * the amber light bar sits on the cab's roof (on the fairing's top edge until TowCab exists);
--   * the loading surface (deck and tail) is dark textured steel; the side rails and the headboard
--     are the painted edges;
--   * the moving parts are separate models, each pivoted where it moves, for towing later:
--       TiltFrame  the subframe; tilts at its `TiltPivot`, over the rear axle
--       Deck       the bed, headboard, winch, tail and lights; slides back along the tilt frame
--                  and tilts with it
--       WheelLift  the boom, cross bar and arms; swings down at `WheelLiftPivot`, holds a vehicle
--                  at `LiftPoint`
--     Each model's pivot is its pivot point. Static for now: anchored, nothing moves.
-- The chassis, wheelbase, length and turning circle are the approved ones, unchanged.
VK.TOW = {
	deckFront = -8.25, deckBack = 11.05, tailBack = 12.75, deckY = 4.05, width = 8.5, headboard = 4.0,
	frameEnd = 12.4, liftBar = 14.2, rear = 14.45,
	roofCut = 1.8, -- the cab's roof line, in its mesh's own space from its middle (the fairing is above)
	lightZ = -13.0, -- the light bar's middle, over the cab
	liftPivotZ = 10.4, -- where the wheel lift's boom starts
}
local PAINT_WHITE = Color3.new(0.772, 0.767, 0.758)
local DECK_STEEL = Color3.fromRGB(72, 74, 78) -- dark charcoal steel

-- The box truck's cab with its roof fairing taken off (2026-12-18): every point above the roof line
-- (VK.TOW.roofCut) is brought down onto it, so the fairing's top becomes a flat roof; its sides and
-- back, flattened to nothing, are left out, and the faces that moved are lit flat. Returns an
-- EditableMesh in the cab mesh's own space (which is the cab's size: scale 1). Made in Studio, it's
-- kept only once uploaded (VK.maskPieces).
function VK.towCabMesh()
	local AS = game:GetService("AssetService")
	local P = pieces()
	local cab = P.Parent:WaitForChild("AcademyBoxTruck"):WaitForChild("Cab")
	local em = AS:CreateEditableMeshAsync(Content.fromUri(cab.MeshId))
	local cut = VK.TOW.roofCut
	for _, f in em:GetFaces() do
		local vs = em:GetFaceVertices(f)
		local p1, p2, p3 = em:GetPosition(vs[1]), em:GetPosition(vs[2]), em:GetPosition(vs[3])
		if p1.Y > cut and p2.Y > cut and p3.Y > cut then
			local n = (p2 - p1):Cross(p3 - p1)
			if n.Magnitude < 1e-9 or n.Unit.Y < 0.3 then
				em:RemoveFace(f)
			end
		end
	end
	local moved = {}
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		if p.Y > cut then
			em:SetPosition(v, V(p.X, cut, p.Z))
			moved[v] = true
		end
	end
	for _, f in em:GetFaces() do
		local vs = em:GetFaceVertices(f)
		if moved[vs[1]] or moved[vs[2]] or moved[vs[3]] then
			local n = em:AddNormal()
			em:SetFaceNormals(f, { n, n, n })
		end
	end
	em:RemoveUnused()
	return em
end

function VK.towTruck(opts)
	opts = opts or {}
	local P = pieces()
	local src = P.Parent:WaitForChild("AcademyBoxTruck")
	local B, T = VK.BOX, VK.TOW
	local G = CFrame.new(0, B.ground, 0)
	local piv = src:GetPivot()
	local m = Instance.new("Model")
	m.Name = opts.name or "FlatbedTowTruck"
	local towCab = opts.cab or P:FindFirstChild("TowCab")
	local keep = { Cab = towCab == nil, Chassis = true, FrameRail = true, MudFlap = true }
	local srcCab = src:WaitForChild("Cab")
	local cabMount = G * piv:ToObjectSpace(srcCab.CFrame)
	for _, p in src:GetChildren() do
		if p:IsA("BasePart") and keep[p.Name] then
			local c = if p.Name == "Cab" then boxCab(P, p) else p:Clone()
			prop(c)
			c.CFrame = G * piv:ToObjectSpace(p.CFrame)
			if p.Name == "FrameRail" then
				local z0 = c.Position.Z - c.Size.Z / 2
				c.Size = V(c.Size.X, c.Size.Y, T.frameEnd - z0)
				c.CFrame = CFrame.new(c.Position.X, c.Position.Y, (z0 + T.frameEnd) / 2)
			end
			c.Parent = m
		end
	end
	-- the cab without its fairing: its bottom where the box truck cab's is; its roof at roofY
	local roofY = nil
	if towCab then
		local c = prop(towCab:Clone())
		c.Name = "Cab"
		c.CFrame = cabMount * CFrame.new(0, (c.Size.Y - srcCab.Size.Y) / 2, 0)
		c.CastShadow = true
		c:SetAttribute("Mount", nil)
		c:SetAttribute("Paint", true)
		c.Parent = m
		roofY = cabMount.Y + T.roofCut * srcCab.Size.Y / srcCab.MeshSize.Y
	end
	axle(m, P, "Steer", "SteerWheel", B.frontY, B.frontZ, B.frontD)
	axle(m, P, "Dual", "DriveWheel", B.rearY, B.rearZ, B.rearD)
	local PAINT = PAINT_WHITE
	local STEEL, CHROME = Color3.fromRGB(150, 152, 155), Color3.fromRGB(200, 202, 205)
	local AMBER = Color3.fromRGB(240, 150, 20)
	local w2, y, f, b = T.width / 2, T.deckY, T.deckFront, T.deckBack
	local L, zc = b - f, (f + b) / 2
	local tiltAt = CFrame.new(0, y - 1.05, b - 3.0) -- where the deck tilts, over the rear axle
	-- the tilt frame: the subframe on the truck's frame
	local tilt = Instance.new("Model")
	tilt.Name = "TiltFrame"
	tilt.Parent = m
	-- the deck: its plate, side rails with stake pockets, lights, headboard, tail and winch
	local deck = Instance.new("Model")
	deck.Name = "Deck"
	deck.Parent = m
	local plate = piece(deck, "DeckPlate", V(T.width - 0.5, 0.2, L), CFrame.new(0, y - 0.1, zc), DECK_STEEL, Enum.Material.DiamondPlate)
	local sub
	for _, s in { -1, 1 } do
		painted(piece(deck, "SideRail", V(0.25, 0.5, L), CFrame.new(s * (w2 - 0.125), y - 0.1, zc), PAINT, Enum.Material.SmoothPlastic), PAINT)
		for z = f + 1.5, b - 1, 4.2 do
			piece(deck, "StakePocket", V(0.06, 0.3, 0.35), CFrame.new(s * (w2 + 0.03), y - 0.12, z), DARK, Enum.Material.Metal)
		end
		sub = piece(tilt, "Subframe", V(0.45, 0.85, L), CFrame.new(s * 1.55, y - 0.625, zc), DARK, Enum.Material.Metal)
		piece(deck, "TailLight", V(0.6, 0.28, 0.06), CFrame.new(s * (w2 - 0.7), y - 0.8, T.tailBack - 0.19), Color3.fromRGB(170, 20, 18), Enum.Material.Glass)
		piece(deck, "MarkerLight", V(0.08, 0.14, 0.3), CFrame.new(s * (w2 + 0.04), y - 0.1, b - 0.6), Color3.fromRGB(190, 30, 25), Enum.Material.Glass)
		-- the headboard's posts
		painted(piece(deck, "HeadboardPost", V(0.3, T.headboard, 0.3), CFrame.new(s * (w2 - 0.15), y + T.headboard / 2, f + 0.15), PAINT, Enum.Material.SmoothPlastic), PAINT)
		-- the tilt cylinder, from the truck's frame up to the tilt frame
		local a0, a1 = V(s * 0.75, 2.95, -4.6), V(s * 0.75, 3.45, 0.6)
		piece(m, "TiltCylinder", V((a1 - a0).Magnitude, 0.3, 0.3), CFrame.lookAt((a0 + a1) / 2, a1) * Z90, DARK, Enum.Material.Metal, Enum.PartType.Cylinder)
		-- a toolbox under the deck, between the wheels
		piece(m, "Toolbox", V(1.2, 1.35, 5.6), CFrame.new(s * 3.6, 2.85, -6.2), STEEL, Enum.Material.DiamondPlate)
		piece(m, "ToolboxSeam", V(0.04, 1.1, 5.3), CFrame.new(s * 4.21, 2.85, -6.2), DARK)
	end
	-- the headboard: top bar, a solid lower plate and the window guard
	painted(piece(deck, "HeadboardTop", V(T.width, 0.3, 0.3), CFrame.new(0, y + T.headboard - 0.15, f + 0.15), PAINT, Enum.Material.SmoothPlastic), PAINT)
	painted(piece(deck, "HeadboardPlate", V(T.width - 0.6, 1.1, 0.12), CFrame.new(0, y + 0.55, f + 0.15), PAINT, Enum.Material.SmoothPlastic), PAINT)
	-- the window guard: a see-through grille of upright bars
	local gh = T.headboard - 1.4
	local guard = piece(deck, "WindowGuard", V(T.width - 0.6, gh, 0.04), CFrame.new(0, y + 1.1 + gh / 2, f + 0.15), Color3.fromRGB(35, 36, 38), Enum.Material.Metal)
	guard.Transparency = 0.55
	for x = -3.3, 3.31, 1.32 do
		piece(deck, "GuardBar", V(0.1, gh, 0.1), CFrame.new(x, y + 1.1 + gh / 2, f + 0.15), DARK, Enum.Material.Metal)
	end
	for _, s in { -1, 1 } do
		piece(deck, "HeadboardLight", V(0.5, 0.2, 0.08), CFrame.new(s * 1.6, y + T.headboard - 0.15, f + 0.34), AMBER, Enum.Material.Glass)
	end
	-- the tail: a slope down to the roller, the same dark steel as the deck
	local tl = T.tailBack - b
	local tail = piece(deck, "Tail", V(T.width - 0.5, 0.55, tl), CFrame.new(0, y - 0.275, b + tl / 2) * CFrame.Angles(0, math.pi, 0), DECK_STEEL, Enum.Material.DiamondPlate)
	local wedge = Instance.new("WedgePart")
	for _, k in { "Name", "Size", "CFrame", "Color", "Material", "Anchored", "CanCollide", "CanTouch", "CanQuery" } do wedge[k] = tail[k] end
	wedge.Parent = deck
	tail:Destroy()
	piece(deck, "TailRoller", V(T.width - 0.6, 0.36, 0.36), CFrame.new(0, y - 0.5, T.tailBack - 0.1), STEEL, Enum.Material.Metal, Enum.PartType.Cylinder)
	piece(deck, "LightBeam", V(T.width - 0.5, 0.45, 0.25), CFrame.new(0, y - 0.8, T.tailBack - 0.35), DARK, Enum.Material.Metal) -- the tail lights' crossmember
	-- the winch at the deck's front, its cable and hook along the deck
	piece(deck, "WinchFrame", V(2.0, 0.7, 0.9), CFrame.new(0, y + 0.35, f + 0.85), DARK, Enum.Material.Metal)
	piece(deck, "WinchDrum", V(1.5, 0.75, 0.75), CFrame.new(0, y + 0.55, f + 0.85), STEEL, Enum.Material.Metal, Enum.PartType.Cylinder)
	piece(deck, "WinchCable", V(5.5, 0.07, 0.07), CFrame.new(0, y + 0.06, f + 1.3 + 2.75) * Z90, DARK, Enum.Material.Metal, Enum.PartType.Cylinder)
	piece(deck, "WinchHook", V(0.3, 0.12, 0.45), CFrame.new(0, y + 0.08, f + 7.05), CHROME, Enum.Material.Metal)
	-- the wheel lift, folded under the tail
	local lz, lp = T.liftBar, T.liftPivotZ
	local lift = Instance.new("Model")
	lift.Name = "WheelLift"
	lift.Parent = m
	local boom = piece(lift, "WheelLiftBoom", V(0.6, 0.5, lz - 0.2 - lp), CFrame.new(0, 1.85, (lz - 0.2 + lp) / 2), DARK, Enum.Material.Metal)
	local bar = piece(lift, "WheelLiftBar", V(6.2, 0.35, 0.45), CFrame.new(0, 1.45, lz), DARK, Enum.Material.Metal)
	for _, s in { -1, 1 } do
		piece(lift, "WheelLiftArm", V(0.32, 0.32, 1.3), CFrame.new(s * 2.6, 1.45, lz - 0.85), STEEL, Enum.Material.Metal)
	end
	-- the amber light bar, on the cab's roof (one part: the truck stays at 60 visible parts)
	local AMBER_BAR = V(4.4, 0.3, 0.5)
	if roofY then
		piece(m, "LightBar", AMBER_BAR, CFrame.new(0, roofY + 0.15, T.lightZ), AMBER, Enum.Material.Glass)
	else
		-- (the box truck's cab) on the top edge of its roof fairing
		piece(m, "LightBar", AMBER_BAR, CFrame.new(0, B.cabTop + 0.14, -10.98), AMBER, Enum.Material.Glass)
	end
	local top = if roofY then math.max(roofY + 0.3, y + T.headboard) else B.cabTop + 0.29
	-- collision: the cab, the deck (players can stand on it), the headboard, the wheel lift; each
	-- moving part's box is in its model, so it moves with it
	local half = B.length / 2
	local cab = collider(m, "CabCollider", -4.4, 4.4, 0.75, (roofY or B.cabTop) - 0.05, -half + 0.05, f)
	collider(deck, "DeckCollider", -w2, w2, 0.75, y, f, T.tailBack)
	collider(deck, "HeadboardCollider", -w2, w2, y, y + T.headboard, f, f + 0.3)
	collider(lift, "WheelLiftCollider", -3.1, 3.1, 1.2, 2.1, T.tailBack, T.rear)
	attach(cab, "DriverSeat", CFrame.new(-1.9, 4.6, -12.3)) -- the driver's hip point, left side
	attach(sub, "TiltPivot", tiltAt)
	attach(plate, "DeckLoad", CFrame.new(0, y, zc + 1.5)) -- a towed car's centre on the deck
	attach(plate, "HookPoint", CFrame.new(0, y + 0.08, f + 7.05)) -- the winch hook, at rest
	attach(boom, "WheelLiftPivot", CFrame.new(0, 1.85, lp))
	attach(bar, "LiftPoint", CFrame.new(0, 1.45, lz)) -- where a towed vehicle's wheels are held
	tilt.WorldPivot = tiltAt
	deck.WorldPivot = tiltAt
	lift.WorldPivot = CFrame.new(0, 1.85, lp)
	tilt:SetAttribute("Moves", "Tilts at TiltPivot")
	deck:SetAttribute("Moves", "Slides back on the tilt frame and tilts with it") -- (50 characters at most)
	lift:SetAttribute("Moves", "Swings down at WheelLiftPivot and reaches back")
	m.WorldPivot = CFrame.new()
	setAll(m, {
		Length = half + T.rear, -- the pivot stays at the box truck's (same axles), 0.5 ahead of the middle
		Width = T.width,
		WidthMirrors = B.mirrors,
		Height = top,
		Wheelbase = B.rearZ - B.frontZ,
		FrontOverhang = half + B.frontZ,
		RearOverhang = T.rear - B.rearZ,
		WheelRadius = B.rearD / 2,
		TurnRadius = B.turn,
		DeckLength = T.tailBack - f,
		DeckHeight = y,
		Class = "B",
		LibraryKind = "FlatbedTowTruck",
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

-- Saving what Studio makes (2026-12-18). A picture or a mesh made in Studio lives only until
-- Studio closes, and Studio won't upload one from an agent's code. So these send it to the helper
-- (tools/vehicle-assets/helper.luau, on http://localhost:34999), which writes it as a file in
-- assets/vehicles; the MCP's open_cloud_invoke then uploads the file with the Assets API.
VK.HELPER = "http://localhost:34999"
local CHUNK = 900000 -- characters per request

local ENC = {}
for i, c in string.split("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", "") do
	ENC[i - 1] = string.byte(c)
end
local function base64(b)
	local n = buffer.len(b)
	local out = buffer.create(((n + 2) // 3) * 4)
	local i, o = 0, 0
	while i + 2 < n do
		local v = buffer.readu8(b, i) * 65536 + buffer.readu8(b, i + 1) * 256 + buffer.readu8(b, i + 2)
		buffer.writeu8(out, o, ENC[v // 262144])
		buffer.writeu8(out, o + 1, ENC[v // 4096 % 64])
		buffer.writeu8(out, o + 2, ENC[v // 64 % 64])
		buffer.writeu8(out, o + 3, ENC[v % 64])
		i += 3
		o += 4
		if i % 300000 == 0 then
			task.wait() -- keep Studio responsive
		end
	end
	if n - i == 1 then
		local v = buffer.readu8(b, i) * 65536
		buffer.writeu8(out, o, ENC[v // 262144])
		buffer.writeu8(out, o + 1, ENC[v // 4096 % 64])
		buffer.writestring(out, o + 2, "==")
	elseif n - i == 2 then
		local v = buffer.readu8(b, i) * 65536 + buffer.readu8(b, i + 1) * 256
		buffer.writeu8(out, o, ENC[v // 262144])
		buffer.writeu8(out, o + 1, ENC[v // 4096 % 64])
		buffer.writeu8(out, o + 2, ENC[v // 64 % 64])
		buffer.writestring(out, o + 3, "=")
	end
	return buffer.tostring(out)
end

local function post(path, text)
	local H = game:GetService("HttpService")
	local parts = math.max(1, math.ceil(#text / CHUNK))
	local answer
	for i = 1, parts do
		local r = H:RequestAsync({
			Url = `{VK.HELPER}{path}&part={i}&of={parts}`,
			Method = "POST",
			Headers = { ["Content-Type"] = "text/plain" },
			Body = string.sub(text, (i - 1) * CHUNK + 1, i * CHUNK),
		})
		assert(r.Success, `the helper answered {r.StatusCode}: {r.Body}`)
		answer = r.Body
	end
	return answer
end

-- Sends an EditableImage to the helper, which writes assets/vehicles/<name>.png.
function VK.saveImage(img, name)
	return post(`/png?name={name}&w={img.Size.X}&h={img.Size.Y}`, base64(img:ReadPixelsBuffer(Vector2.zero, img.Size)))
end

-- Sends meshes to the helper, which writes them as one assets/vehicles/<name>.glb: one mesh, and
-- so one MeshPart once uploaded, per group. Each group is { name = string, pieces = { ... } }; a
-- piece is { em = EditableMesh, scale = Vector3 (Size / MeshSize), cf = CFrame } or a block
-- { box = Vector3 (its size), cf = CFrame }, its cf in `frame`'s space. Returns each group's box
-- in that space, { [name] = { centre = Vector3, size = Vector3 } }: the upload centres each mesh
-- on its own box, so a MeshPart of that Size at frame * CFrame.new(centre) fits exactly.
local BOX_FACES = {
	{ Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }, { -Vector3.xAxis, Vector3.yAxis, -Vector3.zAxis },
	{ Vector3.yAxis, Vector3.zAxis, Vector3.xAxis }, { -Vector3.yAxis, Vector3.zAxis, -Vector3.xAxis },
	{ Vector3.zAxis, Vector3.xAxis, Vector3.yAxis }, { -Vector3.zAxis, Vector3.xAxis, -Vector3.yAxis },
}
function VK.saveMeshes(name, groups, dry)
	local meshes, boxes = {}, {}
	for _, g in groups do
		local P, N, U, I = {}, {}, {}, {}
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		local function corner(p, n, uv)
			table.insert(P, p.X)
			table.insert(P, p.Y)
			table.insert(P, p.Z)
			table.insert(N, n.X)
			table.insert(N, n.Y)
			table.insert(N, n.Z)
			table.insert(U, uv.X)
			table.insert(U, uv.Y)
			table.insert(I, #I)
			lo, hi = lo:Min(p), hi:Max(p)
		end
		for _, pc in g.pieces do
			local cf = pc.cf
			if pc.box then
				local h = pc.box / 2
				for _, f in BOX_FACES do
					local nrm, a, b = f[1], f[2], f[3] -- a × b = nrm: counter-clockwise from outside
					local c = nrm * h
					local da, db = a * h, b * h
					local q = { c - da - db, c + da - db, c + da + db, c - da + db }
					local n = cf:VectorToWorldSpace(nrm)
					for _, k in { 1, 2, 3, 1, 3, 4 } do
						corner(cf * q[k], n, Vector2.zero)
					end
				end
			else
				local em, s, o = pc.em, pc.scale, pc.origin or Vector3.zero
				for _, f in em:GetFaces() do
					local vs, ns, us = em:GetFaceVertices(f), em:GetFaceNormals(f), em:GetFaceUVs(f)
					for c = 1, 3 do
						local p = cf * ((em:GetPosition(vs[c]) - o) * s)
						local n = ns and ns[c] and em:GetNormal(ns[c])
						n = if n then cf:VectorToWorldSpace(n / s).Unit else Vector3.yAxis
						corner(p, n, if us and us[c] then em:GetUV(us[c]) else Vector2.zero)
					end
				end
			end
			task.wait()
		end
		local centre = (lo + hi) / 2
		-- Centred on its box, as the upload will be, and turned half round: a GLB's front is +Z and
		-- Roblox's is -Z, so the import turns every mesh half round (found 2026-12-18 with the tow
		-- cab, which came back facing backwards). Turned here, it comes back as it was in Studio.
		for k = 1, #P, 3 do
			P[k], P[k + 1], P[k + 2] = centre.X - P[k], P[k + 1] - centre.Y, centre.Z - P[k + 2]
			N[k], N[k + 2] = -N[k], -N[k + 2]
		end
		boxes[g.name] = { centre = centre, size = hi - lo, triangles = #I // 3 }
		table.insert(meshes, { name = g.name, positions = P, normals = N, uvs = U, indices = I })
	end
	if dry then
		return boxes, "not sent"
	end
	local H = game:GetService("HttpService")
	return boxes, post(`/glb?name={name}`, H:JSONEncode({ meshes = meshes }))
end

-- The parked cars (approved 2026-12-18): ParkedSedan and ParkedSUV in GrindLineAssets, merged copies
-- of the traffic Sedan and SUV (ReplicatedStorage.Vehicles) for parked spots only; moving traffic
-- keeps its own. The body's plain pieces that look alike (the same material, colour, transparency,
-- reflectance and shadow, and the same Paint attribute) become one MeshPart each: all the paint
-- panels one `Paint` part, all the glass one `Glass` part, and so on. Kept as they are: the wheels,
-- every lamp (Neon, Brake or "light" in the name), the signals, the root, textured pieces and any
-- piece with no look-alike. The same size, pivot, attributes and colours; no welds (parked cars are
-- anchored). Two steps, as the masks:
--   VK.parkedCar(name)        sends the merged meshes to the helper as <name>.glb; returns them
--   VK.parkedCar(name, ids)   with the uploaded meshes' ids ({ Paint = "rbxassetid://...", ... })
--                             returns the parked model, unparented
VK.PARKED = { ParkedSedan = "Sedan", ParkedSUV = "SUV" }

local function isLamp(p)
	return p.Material == Enum.Material.Neon or p:GetAttribute("Brake") ~= nil or string.find(string.lower(p.Name), "light") ~= nil
end

local function groupName(list, used)
	local function all(word)
		for _, p in list do
			if not string.find(string.lower(p.Name), word, 1, true) then
				return false
			end
		end
		return true
	end
	local n = if list[1]:GetAttribute("Paint") then "Paint"
		elseif all("glass") then "Glass"
		elseif all("mirror_trim") then "MirrorTrims"
		elseif all("mirror") then "Mirrors"
		elseif all("door_int") then "DoorInteriors"
		else "Interior"
	local k, out = 1, n
	while used[out] do
		k += 1
		out = n .. k
	end
	used[out] = true
	return out
end

local function parkedGroups(src)
	local byLook, order = {}, {}
	for _, d in src:WaitForChild("Body"):GetDescendants() do
		if d:IsA("MeshPart") and d.TextureID == "" and not d:FindFirstChildWhichIsA("SurfaceAppearance") and not isLamp(d) then
			local k = string.format("%s|%s|%.3f|%.3f|%s|%s", d.Material.Name, d.Color:ToHex(), d.Transparency, d.Reflectance, tostring(d.CastShadow), tostring(d:GetAttribute("Paint")))
			if not byLook[k] then
				byLook[k] = {}
				table.insert(order, k)
			end
			table.insert(byLook[k], d)
		end
	end
	local groups, used = {}, {}
	for _, k in order do
		local list = byLook[k]
		if #list >= 2 then
			table.sort(list, function(a, b)
				return a:GetFullName() < b:GetFullName()
			end)
			table.insert(groups, { name = groupName(list, used), parts = list })
		end
	end
	return groups
end

local function parkedPieces(src, groups)
	local AS = game:GetService("AssetService")
	local frame = src:GetPivot()
	local out = {}
	for _, g in groups do
		local pcs = {}
		for _, p in g.parts do
			local em = AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
			local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, v in em:GetVertices() do
				local q = em:GetPosition(v)
				lo, hi = lo:Min(q), hi:Max(q)
			end
			table.insert(pcs, { em = em, scale = p.Size / (hi - lo), cf = frame:ToObjectSpace(p.CFrame), origin = (lo + hi) / 2 })
		end
		table.insert(out, { name = g.name, pieces = pcs })
	end
	return out
end

function VK.parkedCar(name, ids)
	local src = game:GetService("ReplicatedStorage"):WaitForChild("Vehicles"):WaitForChild(VK.PARKED[name])
	local groups = parkedGroups(src)
	local pcs = parkedPieces(src, groups)
	local boxes, answer = VK.saveMeshes(name, pcs, ids ~= nil)
	for _, g in pcs do
		for _, pc in g.pieces do
			pc.em:Destroy()
		end
	end
	if not ids then
		local made = {}
		for _, g in groups do
			table.insert(made, `{g.name}: {#g.parts} pieces, {boxes[g.name].triangles} triangles`)
		end
		return `{name}.glb: {answer}\n` .. table.concat(made, "\n")
	end
	local AS = game:GetService("AssetService")
	local frame = src:GetPivot()
	local m = src:Clone()
	local merged = {}
	for _, g in groups do
		for _, p in g.parts do
			merged[string.sub(p:GetFullName(), #src:GetFullName() + 2)] = true
		end
	end
	for _, d in m:GetDescendants() do
		if d.Parent and merged[string.sub(d:GetFullName(), #m:GetFullName() + 2)] and d:IsA("BasePart") then
			d:Destroy()
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer") or d:IsA("Seat") or d:IsA("VehicleSeat") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanTouch = false
		end
	end
	for _, d in m:WaitForChild("Body"):GetChildren() do
		if d:IsA("Model") and #d:GetChildren() == 0 then
			d:Destroy() -- a door whose pieces were all merged
		end
	end
	for _, g in groups do
		local id = assert(ids[g.name], `no uploaded mesh for {g.name}`)
		local rep = g.parts[1]
		local box = boxes[g.name]
		local mp = prop(AS:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = Enum.CollisionFidelity.Box }))
		mp.Name = g.name
		mp.Material = rep.Material
		mp.MaterialVariant = rep.MaterialVariant
		mp.Color = rep.Color
		mp.Transparency = rep.Transparency
		mp.Reflectance = rep.Reflectance
		mp.CastShadow = rep.CastShadow
		mp.Size = box.size
		mp.CFrame = frame * CFrame.new(box.centre)
		for k, v in rep:GetAttributes() do
			mp:SetAttribute(k, v)
		end
		mp:SetAttribute("Merged", #g.parts)
		mp.Parent = m.Body
	end
	m.Name = name
	m:SetAttribute("ParkedOf", VK.PARKED[name])
	return m
end

-- Our own sedan and SUV (decided 2026-12-18, VEHICLE_LIBRARY.md section 16): the foundation of the
-- game's passenger cars, in place of the traffic cars' stand-ins (another creator's meshes, which
-- can't be read or merged). Each is one car from Studio's generator, made in its parts (the
-- generator's own segmentation, VK.CAR_PARTS), rescaled to real proportions at the size the sites
-- were built for (see carFrame).
-- Candidates first (the user's rule: at least three looks each, labelled Sedan A, B and C and SUV
-- A, B and C, chosen by the user):
--   VK.carStats(kind, gen)     a candidate's measurements at the library's size: its size, scale,
--                              wheels and triangles (from the meshes)
--   VK.lineUp(kind, list, at)  the candidates beside today's car and the work pickup, labelled, in
--                              Workspace.TL_CarCandidates; returns the camera views for pictures
--   VK.clearLineUp()           removes the line-up (the generated candidates stay where they are)
-- Then, for the chosen ones (two steps for the paint mask, as VK.maskPieces):
--   VK.carPieces(VP, kind, gen)        sends the body's paint mask to the helper (Mask<Kind>Body.png)
--   VK.carPieces(VP, kind, gen, mask)  with the uploaded mask's id, makes the pieces in VP:
--     <Kind>Body          the paintable body (SurfaceAppearance TintMask; `Finish` "Standard": a
--                         premium finish later changes its surface maps, never the mesh or the mask)
--     <Kind>Glass, <Kind>HeadLamps, <Kind>TailLamps
--     <Kind>Wheel         the front left wheel, placed four times (the right side turned half round),
--                         so the four draw as one; `WheelStyle` "Standard" (another wheel of the same
--                         size can take its place later: not built)
--   VK.carFronts(VP, kind, ids)  the body again with its front as a clean piece of its own,
--                              <Kind>Front (bumper, grille and lamps), in place of <Kind>HeadLamps
--   VK.carSource(kind, gen)    the original files: assets/vehicles/<Kind>Source.glb and
--                              <Kind>Texture.png through the helper, and the generated model in
--                              GrindLineAssets.VehicleSources as <Kind>Generated
--   VK.car(kind, opts)         Sedan / SUV (a `DriverSeat` point), or with opts.parked the
--                              ParkedSedan / ParkedSUV (the same parts, no seat point); opts.paint
--   VK.saveCars(A)             saves Sedan, SUV, ParkedSedan and ParkedSUV into GrindLineAssets
VK.CAR = {
	-- the most each may measure (with mirrors), so it fits every place the stand-in does
	Sedan = { size = V(6.4, 5.1, 15.6), paint = "White" },
	SUV = { size = V(7.3, 6.5, 15.8), paint = "White" },
}
VK.CAR_PARTS = {
	"body",
	"windows",
	"headlights",
	"taillights",
	"front left wheel",
	"front right wheel",
	"rear left wheel",
	"rear right wheel",
}

local function findPart(gen, word)
	for _, d in gen:GetDescendants() do
		if d:IsA("MeshPart") and string.find(string.lower(d.Name), word, 1, true) then
			return d
		end
	end
	return nil
end

-- A generated part's colour texture: its TextureID, or its SurfaceAppearance's colour map.
local function texOf(p)
	local sa = p:FindFirstChildWhichIsA("SurfaceAppearance")
	if p.TextureID ~= "" then
		return p.TextureID, sa
	end
	return sa and (sa.ColorMapContent.Uri or sa.ColorMap), sa
end

-- The generated car's frame: from its own space to the car's (its front to -Z, the ground at 0, the
-- middle over the origin). The generator makes cars short for their width (about 1.65 times as
-- long as wide; real ones are about 2.4), so, as the sleeper tractor and the work pickup were, each
-- is rescaled to real proportions: as long as `size` allows, as wide as it allows (never wider than
-- the lengthening), and taller by VK.CAR_LIFT of the lengthening (within `size`). The wheels stay
-- round: they take the height's scale. The headlights say where its front is (the generator
-- sometimes names the lamps the wrong way round: such a candidate gets the attribute
-- `LightsSwapped`, once its pictures show it backwards).
-- Returns { scale (the three scales), size (the car's), place(point), mount(part), partSize(part) }.
VK.CAR_LIFT = 0.4
local function carFrame(gen, size)
	local cf, box = gen:GetBoundingBox()
	local head, tail = findPart(gen, "head"), findPart(gen, "tail")
	assert(head and tail, "the candidate has no headlights or taillights part (VK.CAR_PARTS)")
	if gen:GetAttribute("LightsSwapped") then
		head, tail = tail, head
	end
	local f = cf:VectorToObjectSpace(head.Position - tail.Position)
	local turn
	if math.abs(f.X) > math.abs(f.Z) then
		turn = CFrame.Angles(0, if f.X > 0 then math.pi / 2 else -math.pi / 2, 0)
	else
		turn = if f.Z > 0 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
	end
	local b = turn:VectorToWorldSpace(box)
	b = V(math.abs(b.X), math.abs(b.Y), math.abs(b.Z))
	local kz = size.Z / b.Z
	local K = V(math.min(size.X / b.X, kz), math.min(size.Y / b.Y, 1 + (kz - 1) * VK.CAR_LIFT), kz)
	local fr = { scale = K, size = b * K }
	local function rel(p)
		return turn * (cf.Rotation:Inverse() * p.CFrame.Rotation)
	end
	function fr.place(p)
		return turn:VectorToWorldSpace(cf:PointToObjectSpace(p)) * K + V(0, b.Y * K.Y / 2, 0)
	end
	function fr.mount(p)
		return CFrame.new(fr.place(p.Position)) * rel(p)
	end
	-- (the generator's parts are square to the car, so each axis of a part takes one of the scales)
	function fr.partSize(p)
		local k = if string.find(string.lower(p.Name), "wheel", 1, true) then V(K.X, K.Y, K.Y) else K
		local s = rel(p):VectorToObjectSpace(k)
		return p.Size * V(math.abs(s.X), math.abs(s.Y), math.abs(s.Z))
	end
	return fr
end

-- The four wheels by where they are (the generator's own left and right can be either way round):
-- front is -Z, left is -X.
local function carWheels(gen, place)
	local list = {}
	for _, d in gen:GetDescendants() do
		if d:IsA("MeshPart") and string.find(string.lower(d.Name), "wheel", 1, true) then
			table.insert(list, { part = d, at = place(d.Position) })
		end
	end
	assert(#list == 4, `the candidate has {#list} wheel parts, not 4`)
	table.sort(list, function(a, b)
		return a.at.Z < b.at.Z
	end)
	local function lr(a, b)
		if a.at.X < b.at.X then
			return a, b
		end
		return b, a
	end
	local fl, fr = lr(list[1], list[2])
	local rl, rr = lr(list[3], list[4])
	return { FL = fl, FR = fr, RL = rl, RR = rr }
end

local function triangles(p)
	local ok, em = pcall(function()
		return game:GetService("AssetService"):CreateEditableMeshAsync(Content.fromUri(p.MeshId))
	end)
	if not ok then
		return nil
	end
	local n = #em:GetFaces()
	em:Destroy()
	return n
end

function VK.carStats(kind, gen)
	local fr = carFrame(gen, VK.CAR[kind].size)
	local size, k = fr.size, fr.scale
	local w = carWheels(gen, fr.place)
	local parts, tris, texes = 0, 0, {}
	local per = {}
	for _, d in gen:GetDescendants() do
		if d:IsA("MeshPart") then
			parts += 1
			local n = triangles(d)
			tris += n or 0
			table.insert(per, `{d.Name} {n or "?"}`)
			local t = texOf(d)
			if t then
				texes[t] = true
			end
		end
	end
	local nTex = 0
	for _ in texes do
		nTex += 1
	end
	local wheel = fr.partSize(w.FL.part)
	return {
		kind = kind,
		stretch = string.format("%.2f long, %.2f wide, %.2f tall", k.Z, k.X, k.Y),
		generated = string.format("%.2f x %.2f x %.2f", size.Z / k.Z, size.X / k.X, size.Y / k.Y),
		length = size.Z,
		width = size.X,
		height = size.Y,
		wheelbase = ((w.RL.at.Z + w.RR.at.Z) - (w.FL.at.Z + w.FR.at.Z)) / 2,
		track = ((w.FR.at.X - w.FL.at.X) + (w.RR.at.X - w.RL.at.X)) / 2,
		wheelDiameter = math.max(wheel.Y, wheel.Z),
		parts = parts,
		triangles = tris,
		textures = nTex,
		perPart = table.concat(per, ", "),
	}
end

-- A copy of a car at `cf` (its pivot on the ground under its middle), at the library's size.
local function carCopy(kind, gen, cf)
	local fr = carFrame(gen, VK.CAR[kind].size)
	local m = Instance.new("Model")
	for _, d in gen:GetDescendants() do
		if d:IsA("MeshPart") then
			local q = prop(d:Clone())
			for _, c in q:GetChildren() do
				if not c:IsA("SurfaceAppearance") then
					c:Destroy()
				end
			end
			q.Size = fr.partSize(d)
			q.CFrame = cf * fr.mount(d)
			q.Parent = m
		end
	end
	return m
end

local function label(m, text, y)
	local cf = m:GetBoundingBox()
	local a = Instance.new("Part")
	a.Name = "Label"
	a.Anchored = true
	a.CanCollide = false
	a.CanQuery = false
	a.CanTouch = false
	a.Transparency = 1
	a.Size = V(0.2, 0.2, 0.2)
	a.CFrame = CFrame.new(cf.X, y, cf.Z)
	a.Parent = m
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(6.5, 1.6)
	g.AlwaysOnTop = false -- (Studio's pictures leave out labels drawn on top)
	g.LightInfluence = 0
	g.Parent = a
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = Color3.fromRGB(24, 26, 30)
	t.BackgroundTransparency = 0.15
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextScaled = true
	t.FontFace = SANS
	t.Text = text
	t.Parent = g
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.2, 0)
	c.Parent = t
end

-- Today's car (the traffic stand-in) and the work pickup, for the pictures: anchored, no scripts.
local function reference(src, cf)
	local m = src:Clone()
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Seat") or d:IsA("VehicleSeat") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		end
	end
	-- the traffic cars and the library's face their pivot's look: turned as `cf`, then moved so the
	-- middle of the box's bottom is on `cf`
	m:PivotTo(cf)
	local bcf, size = m:GetBoundingBox()
	local bottom = bcf.Position - V(0, size.Y / 2, 0)
	m:PivotTo(m:GetPivot() + (cf.Position - bottom))
	return m
end

-- The line-up: `list` = { { name = "Sedan A", gen = <generated model> }, ... }; `at` is the ground
-- point (a CFrame: its look is the cars' front) at the row's middle. Two layouts, both returned as
-- camera views ({ name, camera = { x, y, z }, look = { x, y, z } }):
--   layout "row" (the default): side by side, 11 apart, for the front, rear and three-quarter views
--   layout "column": nose to tail, 21 apart, turned to face along the line, for the side views and
--   each car's own three-quarter close-up
function VK.lineUp(kind, list, at, layout)
	VK.clearLineUp()
	local folder = Instance.new("Folder")
	folder.Name = "TL_CarCandidates"
	local RS = game:GetService("ReplicatedStorage")
	local A = game:GetService("ServerStorage"):WaitForChild("GrindLineAssets")
	local cars = {}
	for _, c in list do
		table.insert(cars, { name = c.name, make = function(cf)
			return carCopy(kind, c.gen, cf)
		end })
	end
	local today = RS:FindFirstChild("Vehicles") and RS.Vehicles:FindFirstChild(kind)
	if today then
		table.insert(cars, { name = `Today's {string.lower(kind) == "suv" and "SUV" or "sedan"}`, make = function(cf)
			return reference(today, cf)
		end })
	end
	if A:FindFirstChild("WorkPickup") then
		table.insert(cars, { name = "Work pickup", make = function(cf)
			return reference(A.WorkPickup, cf)
		end, gap = 3 })
	end
	local column = layout == "column"
	local n = #cars
	local views = {}
	local function v(name, cam, look)
		table.insert(views, { name = name, camera = { cam.X, cam.Y, cam.Z }, look = { look.X, look.Y, look.Z } })
	end
	if not column then
		local gap = 11
		for i, c in cars do
			local x = (i - (n + 1) / 2) * gap + (c.gap or 0)
			local m = c.make(at * CFrame.new(x, 0, 0))
			m.Name = c.name
			label(m, c.name, at.Y + 9.5)
			m.Parent = folder
		end
		local mid = at.Position + V(0, 2.6, 0)
		local half = n * gap / 2 + 3
		local d = half / 0.93 * 1.1 -- (Studio's pictures show about 43 degrees either side)
		v("front", at:PointToWorldSpace(V(0, 5, -d)), mid)
		v("rear", at:PointToWorldSpace(V(0, 5, d)), mid)
		v("three-quarter front", at:PointToWorldSpace(V(-d * 0.55, 7, -d * 0.85)), mid)
		v("three-quarter rear", at:PointToWorldSpace(V(d * 0.55, 7, d * 0.85)), mid)
	else
		-- each car faces along the line (-X in `at`'s frame), the driver's side toward +Z
		local face = at * CFrame.Angles(0, math.pi / 2, 0)
		local step = 21
		local x0 = -(n - 1) * step / 2
		for i, c in cars do
			local x = x0 + (i - 1) * step
			local cf = face + at:VectorToWorldSpace(V(x, 0, 0))
			local m = c.make(cf)
			m.Name = c.name
			label(m, c.name, at.Y + 9.5)
			m.Parent = folder
			local centre = cf.Position + V(0, 2.6, 0)
			v(`{c.name}: three-quarter`, centre + at:VectorToWorldSpace(V(-10, 3.5, 11)), centre)
			v(`{c.name}: side`, centre + at:VectorToWorldSpace(V(0, 1.5, 15)), centre)
		end
		local half = (n - 1) * step / 2 + 11
		v("side, all", at:PointToWorldSpace(V(0, 5, half / 0.93 * 1.05)), at.Position + V(0, 2.6, 0))
	end
	folder.Parent = workspace
	return views
end

function VK.clearLineUp()
	local old = workspace:FindFirstChild("TL_CarCandidates")
	if old then
		old:Destroy()
	end
end

-- Makes the pieces in VP from the chosen generated car (see above). `mask` false makes them without
-- a mask (when the helper can't be reached): the body shows its own picture and stays white
-- (VK.paint's rule) until this is run again with the mask.
function VK.carPieces(VP, kind, gen, mask, boxes)
	local fr = carFrame(gen, VK.CAR[kind].size)
	local body = findPart(gen, "body")
	local bodyTex, bodySA = texOf(body)
	if mask == nil then
		local img = VK.paintMask(body.MeshId, bodyTex, fr.partSize(body) / body.MeshSize, fr.mount(body), boxes or {})
		local answer = VK.saveImage(img, `Mask{kind}Body`)
		img:Destroy()
		return answer
	end
	local made = {}
	local function keep(p, name)
		local q = prop(p:Clone())
		q.Name = kind .. name
		q.Size = fr.partSize(p)
		q.CFrame = fr.mount(p)
		q.CastShadow = true
		q:SetAttribute("Mount", q.CFrame)
		local old = VP:FindFirstChild(q.Name)
		if old then
			old:Destroy()
		end
		q.Parent = VP
		made[#made + 1] = q
		return q
	end
	local b = keep(body, "Body")
	b:SetAttribute("Paint", true)
	b:SetAttribute("Mesh", body.MeshId)
	b:SetAttribute("Texture", bodyTex)
	b:SetAttribute("PaintMask", mask or nil)
	b:SetAttribute("Finish", "Standard")
	for _, d in b:GetChildren() do
		if d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end
	if mask then
		b.TextureID = ""
		local sa = if bodySA then bodySA:Clone() else Instance.new("SurfaceAppearance")
		sa.AlphaMode = Enum.AlphaMode.TintMask
		sa.ColorMapContent = Content.fromUri(mask)
		sa.Parent = b
	else
		b.TextureID = bodyTex
	end
	keep(findPart(gen, "window"), "Glass")
	local swapped = gen:GetAttribute("LightsSwapped")
	keep(findPart(gen, if swapped then "taillight" else "headlight"), "HeadLamps")
	keep(findPart(gen, if swapped then "headlight" else "taillight"), "TailLamps")
	local w4 = carWheels(gen, fr.place)
	local w = keep(w4.FL.part, "Wheel")
	w:SetAttribute("Hub", w4.FL.at)
	w:SetAttribute("WheelStyle", "Standard")
	w:SetAttribute("WheelWidth", w.Size.X)
	b:SetAttribute("FrontAxle", (w4.FL.at.Z + w4.FR.at.Z) / 2)
	b:SetAttribute("RearAxle", (w4.RL.at.Z + w4.RR.at.Z) / 2)
	b:SetAttribute("TrackFront", (w4.FR.at.X - w4.FL.at.X) / 2)
	b:SetAttribute("TrackRear", (w4.RR.at.X - w4.RL.at.X) / 2)
	b:SetAttribute("WheelRadius", math.max(w.Size.Y, w.Size.Z) / 2)
	-- the body's width without its mirrors: its widest point below them (under 45% of its height)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(Content.fromUri(body.MeshId))
	local lo3, hi3 = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		lo3, hi3 = lo3:Min(p), hi3:Max(p)
	end
	local c, sc, mcf = (lo3 + hi3) / 2, b.Size / (hi3 - lo3), b.CFrame
	local top, half, pts = 0, 0, {}
	for _, v in em:GetVertices() do
		local p = mcf * ((em:GetPosition(v) - c) * sc)
		pts[#pts + 1] = p
		top = math.max(top, p.Y)
	end
	for _, p in pts do
		if p.Y < top * 0.45 then
			half = math.max(half, math.abs(p.X))
		end
	end
	em:Destroy()
	b:SetAttribute("Width", 2 * half)
	return made
end

-- The clean fronts (2026-12-25; Julie: "we do need to fix the bumpers especially the red one"). The
-- generated body carried its bumper, grille and lamps in a few blurred pixels, and the paint mask took
-- the grille's bars and the badge for bodywork. tools/vehicle-assets/car-fronts/make.ps1 cuts the front
-- out of the body as a mesh of its own (<Kind>Front, in the old lamps' place, so the car has as many
-- parts as before) with a picture drawn for it, and mends the body's own paint edges.
-- `mid` and `size`: each mesh's place in the car, as make.ps1 prints them. `ids`: the uploads' (2026-12-25; others can be given),
--   { Body = mesh, Front = mesh, BodyMask = image, FrontMask = image, Glass = image (the SUV's only) }
-- The old body and lamps come back with VK.carPieces from the generated original, and removing <Kind>Front.
VK.CAR_FRONTS = {
	SUV = {
		Body = { mid = V(0, 3.6365, 0.2772), size = V(7.3004, 5.6215, 15.1993) },
		Front = { mid = V(0.0110, 2.5045, -6.5967), size = V(6.2658, 3.3509, 2.6093) },
		ids = {
			Body = "rbxassetid://128535862464548",
			Front = "rbxassetid://82114697375626",
			BodyMask = "rbxassetid://80486429942197",
			FrontMask = "rbxassetid://95278704645167",
			Glass = "rbxassetid://107129512288950",
		},
	},
	Sedan = {
		Body = { mid = V(0, 2.5206, 0.1546), size = V(6.4003, 4.2948, 15.2907) },
		Front = { mid = V(0.0083, 1.7461, -6.3495), size = V(5.6532, 2.7441, 2.9010) },
		ids = {
			Body = "rbxassetid://138688577565725",
			Front = "rbxassetid://92032973309660",
			BodyMask = "rbxassetid://110276923584530",
			FrontMask = "rbxassetid://91859911049783",
		},
	},
}
function VK.carFronts(VP, kind, ids)
	ids = ids or VK.CAR_FRONTS[kind].ids
	local AS = game:GetService("AssetService")
	local old = VP[kind .. "Body"]
	local new = {}
	for _, n in { "Body", "Front" } do
		local at = VK.CAR_FRONTS[kind][n]
		local p = prop(AS:CreateMeshPartAsync(Content.fromUri(ids[n]), { CollisionFidelity = Enum.CollisionFidelity.Box }))
		p.Name = kind .. n
		p.Size = at.size
		p.CFrame = CFrame.new(at.mid)
		p.Color = old.Color
		p.Material = old.Material
		p.Reflectance = old.Reflectance
		p.CastShadow = true
		if n == "Body" then
			for name, value in old:GetAttributes() do
				p:SetAttribute(name, value)
			end
		end
		p:SetAttribute("Mount", p.CFrame)
		p:SetAttribute("Paint", true)
		p:SetAttribute("Mesh", ids[n])
		p:SetAttribute("PaintMask", ids[n .. "Mask"])
		local sa = Instance.new("SurfaceAppearance")
		sa.AlphaMode = Enum.AlphaMode.TintMask
		sa.ColorMapContent = Content.fromUri(ids[n .. "Mask"])
		sa.Parent = p
		new[n] = p
	end
	if ids.Glass then
		VP[kind .. "Glass"].TextureID = ids.Glass
	end
	for n, p in new do
		local was = VP:FindFirstChild(kind .. n)
		if was then
			was:Destroy()
		end
		p.Parent = VP
	end
	return new
end

-- The Road Bike (Julie, 2026-12-25: "B, the club bike"). Its meshes and pictures are made by
-- tools/vehicle-assets/road-bike/make.ps1, which prints each mesh's place in the bike (`mid`, `size`).
-- Five parts of four meshes, all with one look (a paint mask, and how shiny each part is):
--   Frame       the biggest part, so VehicleService hangs the bike from it; the rider's places in
--               Config/Vehicles are measured from its middle
--   FrontWheel, RearWheel, Cranks    `Turns`: each player's screen turns them (VehicleController)
--   FrontRack   `WithAccessory`: unseen until the basket is on (VehicleService)
-- `ids`: { Frame, Wheel, Cranks, FrontRack = meshes, Look, Rough, Metal = images }
VK.ROAD_BIKE = {
	Frame = { mesh = "Frame", mid = V(0, 1.9124, -0.0933), size = V(1.4984, 2.6749, 3.8066) },
	FrontWheel = { mesh = "Wheel", mid = V(0, 1.15, -1.61), size = V(0.18, 2.3, 2.3), turns = "Wheel" },
	RearWheel = { mesh = "Wheel", mid = V(0, 1.15, 1.61), size = V(0.18, 2.3, 2.3), turns = "Wheel" },
	Cranks = { mesh = "Cranks", mid = V(0, 0.95, 0.25), size = V(1.14, 0.55, 1.24), turns = "Cranks" },
	FrontRack = { mesh = "FrontRack", mid = V(0, 1.8164, -1.8801), size = V(0.6381, 1.3012, 1.1798), with = "FrontCargoBasket" },
}
-- The uploads (2026-12-25, Julie: "yes upload the road bike")
VK.ROAD_BIKE_IDS = {
	Frame = "rbxassetid://130629254777159",
	Wheel = "rbxassetid://109899511911815",
	Cranks = "rbxassetid://126247668133280",
	FrontRack = "rbxassetid://108114549187241",
	Look = "rbxassetid://79533748239987",
	Rough = "rbxassetid://92035952282961",
	Metal = "rbxassetid://138395045459421",
}
function VK.roadBike(ids, paint)
	ids = ids or VK.ROAD_BIKE_IDS
	assert(ids, "VK.roadBike: upload the meshes and pictures first, and give their ids")
	local AS = game:GetService("AssetService")
	local m = Instance.new("Model")
	m.Name = "RoadBike"
	for _, name in { "Frame", "FrontWheel", "RearWheel", "Cranks", "FrontRack" } do
		local at = VK.ROAD_BIKE[name]
		local p = prop(AS:CreateMeshPartAsync(Content.fromUri(ids[at.mesh]), { CollisionFidelity = Enum.CollisionFidelity.Box }))
		p.Name = name
		p.Size = at.size
		p.CFrame = CFrame.new(at.mid)
		p.Material = Enum.Material.SmoothPlastic
		p.CastShadow = true
		p.CanCollide = false
		p.Transparency = if at.with then 1 else 0
		p:SetAttribute("Paint", true)
		p:SetAttribute("Turns", at.turns)
		p:SetAttribute("WithAccessory", at.with)
		local sa = Instance.new("SurfaceAppearance")
		sa.AlphaMode = Enum.AlphaMode.TintMask
		sa.ColorMapContent = Content.fromUri(ids.Look)
		sa.RoughnessMapContent = Content.fromUri(ids.Rough)
		sa.MetalnessMapContent = Content.fromUri(ids.Metal)
		sa.Parent = p
		p.Parent = m
	end
	m.WorldPivot = CFrame.new() -- on the ground, under its middle, its front to -Z
	VK.paint(m, paint or "Blue")
	return m
end

-- The two row boats (Julie, 2026-12-24: "A until you hit 10 rows then B"; both looks approved 2026-12-28). Their meshes
-- and pictures are made by tools/vehicle-assets/row-boat/make.ps1, which prints each mesh's place (`mid`, `size`). Both
-- boats share one hull and one oar; only the picture differs. BoatService copies them from GrindLineAssets and finds the
-- oars by name: OarLeft and OarRight lie straight out to the sides (as the bow looks) from their oarlocks, which are
-- Config/Boats' FIT.lock.
-- `ids`: { Hull, Oar = meshes, Lake, Club, Rough, Metal = images }
VK.ROW_BOAT = {
	Hull = { mid = V(0, 0.7219, -0.0424), size = V(4.4117, 2.2899, 12.5448) },
	Oar = { mid = V(0.853, 0, 0), size = V(5.206, 0.49, 0.23) }, -- from its oarlock
	lock = V(2.12, 1.2, 0.95),
	models = { Lake = "RowBoatLake", Club = "RowBoatClub" },
}
-- uploaded 2026-12-28 on Julie's yes. The two meshes are in the model `Meshes`: their own ids are read from it at the
-- start of the boats' Studio turn (Hull = "rbxassetid://...", Oar = "rbxassetid://...")
VK.ROW_BOAT_IDS = {
	Meshes = "rbxassetid://131203601836219",
	Lake = "rbxassetid://77039437160253",
	Club = "rbxassetid://93648701910395",
	Rough = "rbxassetid://92952361363089",
	Metal = "rbxassetid://83620824227112",
}
function VK.rowBoat(kind, ids)
	ids = ids or VK.ROW_BOAT_IDS
	assert(ids.Hull and ids.Oar, "VK.rowBoat: read the hull's and the oar's mesh ids from the uploaded model first")
	local AS = game:GetService("AssetService")
	local B = VK.ROW_BOAT
	local m = Instance.new("Model")
	m.Name = assert(B.models[kind], "VK.rowBoat: Lake or Club")
	local L = B.lock
	for _, one in {
		{ "Hull", "Hull", CFrame.new(B.Hull.mid) },
		{ "OarRight", "Oar", CFrame.new(L) * CFrame.new(B.Oar.mid) },
		{ "OarLeft", "Oar", CFrame.new(-L.X, L.Y, L.Z) * CFrame.Angles(0, math.pi, 0) * CFrame.new(B.Oar.mid) },
	} do
		local p = prop(AS:CreateMeshPartAsync(Content.fromUri(ids[one[2]]), { CollisionFidelity = Enum.CollisionFidelity.Box }))
		p.Name = one[1]
		p.Size = B[one[2]].size
		p.CFrame = one[3]
		p.Material = Enum.Material.SmoothPlastic
		p.CastShadow = true
		local sa = Instance.new("SurfaceAppearance")
		sa.ColorMapContent = Content.fromUri(ids[kind])
		sa.RoughnessMapContent = Content.fromUri(ids.Rough)
		sa.MetalnessMapContent = Content.fromUri(ids.Metal)
		sa.Parent = p
		p.Parent = m
	end
	m.WorldPivot = CFrame.new() -- its middle on the water, its bow to -Z
	return m
end

-- The chosen car's original files (see above).
function VK.carSource(kind, gen)
	local AS = game:GetService("AssetService")
	local fr = carFrame(gen, VK.CAR[kind].size)
	local groups, ems, texes, sent = {}, {}, {}, {}
	for _, d in gen:GetDescendants() do
		if d:IsA("MeshPart") then
			local em = AS:CreateEditableMeshAsync(Content.fromUri(d.MeshId))
			ems[#ems + 1] = em
			local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, v in em:GetVertices() do
				local p = em:GetPosition(v)
				lo, hi = lo:Min(p), hi:Max(p)
			end
			table.insert(groups, { name = d.Name, pieces = { { em = em, scale = fr.partSize(d) / (hi - lo), cf = fr.mount(d), origin = (lo + hi) / 2 } } })
			local t = texOf(d)
			if t and not texes[t] then
				texes[t] = true
				local img = AS:CreateEditableImageAsync(Content.fromUri(t))
				local n = `{kind}Texture` .. (if #sent > 0 then tostring(#sent + 1) else "")
				sent[#sent + 1] = `{n}.png: ` .. VK.saveImage(img, n)
				img:Destroy()
			end
		end
	end
	local _, answer = VK.saveMeshes(kind .. "Source", groups)
	for _, em in ems do
		em:Destroy()
	end
	table.insert(sent, 1, `{kind}Source.glb: {answer}`)
	local A = game:GetService("ServerStorage"):WaitForChild("GrindLineAssets")
	local folder = A:FindFirstChild("VehicleSources") or Instance.new("Folder")
	folder.Name = "VehicleSources"
	folder.Parent = A
	local keepGen = gen:Clone()
	keepGen.Name = kind .. "Generated"
	local old = folder:FindFirstChild(keepGen.Name)
	if old then
		old:Destroy()
	end
	keepGen.Parent = folder
	return table.concat(sent, "\n")
end

-- A sedan or an SUV from its pieces, at the origin, its front to -Z, as every library vehicle.
function VK.car(kind, opts)
	opts = opts or {}
	local P = pieces()
	local m = Instance.new("Model")
	m.Name = (if opts.parked then "Parked" else "") .. kind
	local body
	-- (2026-12-25) the clean front has its lamps in it (VK.carFronts)
	local front = if P:FindFirstChild(kind .. "Front") then "Front" else "HeadLamps"
	for _, n in { "Body", "Glass", front, "TailLamps" } do
		local q = prop(P[kind .. n]:Clone())
		q.Name = n
		q.CFrame = q:GetAttribute("Mount")
		q:SetAttribute("Mount", nil)
		q.Parent = m
		if n == "Body" then
			body = q
		end
	end
	local src = P[kind .. "Wheel"]
	local hub = src:GetAttribute("Hub")
	local rel = CFrame.new(hub):ToObjectSpace(src:GetAttribute("Mount"))
	local r = body:GetAttribute("WheelRadius")
	local axles = {
		{ "Steer", body:GetAttribute("FrontAxle"), body:GetAttribute("TrackFront") },
		{ "Drive", body:GetAttribute("RearAxle"), body:GetAttribute("TrackRear") },
	}
	for _, a in axles do
		for _, s in { { "L", -1 }, { "R", 1 } } do
			local q = prop(src:Clone())
			q.Name = a[1] .. "Wheel" .. s[1]
			local h = CFrame.new(s[2] * a[3], hub.Y, a[2])
			q.CFrame = if s[2] < 0 then h * rel else h * CFrame.Angles(0, math.pi, 0) * rel
			q:SetAttribute("Mount", nil)
			q:SetAttribute("Hub", nil)
			q:SetAttribute("Axle", a[1])
			q:SetAttribute("Side", s[1])
			q:SetAttribute("WheelRadius", r)
			q:SetAttribute("HubPoint", h.Position) -- (for a wheel swap later)
			q.Parent = m
		end
	end
	-- the collision boxes: the body to the waist, the cabin above it
	local cf, size = m:GetBoundingBox()
	local lo, hi = cf.Position - size / 2, cf.Position + size / 2
	local glass = m.Glass
	local gl, gh = glass.Position - glass.Size / 2, glass.Position + glass.Size / 2
	local bodyW = body:GetAttribute("Width") or (size.X - 0.6)
	local col = collider(m, "BodyCollider", -bodyW / 2 + 0.05, bodyW / 2 - 0.05, 0.45, gl.Y, lo.Z + 0.05, hi.Z - 0.05)
	collider(m, "CabinCollider", gl.X + 0.1, gh.X - 0.1, gl.Y, hi.Y - 0.05, gl.Z + 0.2, gh.Z - 0.2)
	if not opts.parked then
		-- the driver's hip point: left side, behind the windscreen's foot (set properly when driving
		-- this car is approved)
		attach(col, "DriverSeat", CFrame.new(-bodyW * 0.2, gl.Y - 0.9, gl.Z + (gh.Z - gl.Z) * 0.42))
	end
	m.WorldPivot = CFrame.new()
	local wb = axles[2][2] - axles[1][2]
	setAll(m, {
		Length = size.Z,
		Width = bodyW,
		WidthMirrors = size.X,
		Height = size.Y,
		Wheelbase = wb,
		FrontOverhang = axles[1][2] - lo.Z,
		RearOverhang = hi.Z - axles[2][2],
		WheelRadius = r,
		TurnRadius = math.sqrt(wb * wb + (wb / math.tan(math.rad(36)) + axles[1][3]) ^ 2),
		Class = "None",
		LibraryKind = kind,
		Livery = "None",
		Operational = false,
		Parked = opts.parked or nil,
		ParkedOf = if opts.parked then kind else nil,
	})
	VK.paint(m, opts.paint or VK.CAR[kind].paint)
	return m
end

function VK.saveCars(A)
	for _, kind in { "Sedan", "SUV" } do
		for _, parked in { false, true } do
			local m = VK.car(kind, { parked = parked })
			local old = A:FindFirstChild(m.Name)
			if old then
				old:Destroy()
			end
			m.Parent = A
		end
	end
end

-- Saves the base models into the asset store (A = ServerStorage.GrindLineAssets).
function VK.saveLibrary(A)
	for _, n in { "SleeperTractor", "DryVan53", "SleeperRig53", "BoxTruck", "RefrigeratedBoxTruck", "CourierVan", "HeavyDutyPickup", "WorkPickup", "UtilityTruck", "FlatbedTowTruck" } do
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
	VK.workPickup().Parent = A
	VK.utilityTruck().Parent = A
	VK.towTruck().Parent = A
end

return VK
