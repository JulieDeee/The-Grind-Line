--!nocheck
-- (Milestone 12.3d) WB Produce (Westbridge Produce until the 12.3 review), the Commerce Park benchmark
-- building on plot 5 (Gateway Drive at the Service Road). A fresh-produce wholesaler supplying
-- restaurants, caterers, Maple Market and larger distribution contracts, with its own look (the
-- standard for Commerce Park; each later business gets its own name, colours and architecture): a
-- cold-store warehouse in white
-- insulated panels with the brand's green band and translucent daylight panels, a two-storey buff-brick
-- front block (glazed corner entrance, reception and offices, an order-pickup hall under a green
-- awning), four truck docks in a recessed truck well off the Service Road apron, and a ground-level
-- van and courier bay.
--   Site      the truck well (the ground and the apron cut round it), the forecourt with planting, bike
--             racks and bollards, the van-door ramp, a curb ramp and direction signs.
--   Shell     floor, walls with their openings, roofs, parapets, panel joints, plinths, the green bands
--             and signs, glazing, doors, the entrance canopy, the awning, downpipes, the rooftop plant.
--   Docks     shelters, bumpers, levelers, doors and strip curtains, numbers, signals, dock lights, the
--             dock canopy, and the van door.
--   Interior  pallet racking with produce loads, the dock staging and sorting area, a forklift and a
--             pallet jack, high-bay lights, the van and courier bay, the reception, offices and the
--             order-pickup hall, and the service points.
--   CustomerCars  (Level 12, 2026-12-24) five customers' cars in the west lot, for Mr. Ortiz's
--             Car-Trunk Orders. On its own: it needs none of the others run again.
-- Step-free throughout: the floor is level with the sidewalks and the walkway (0.8); trucks drop into
-- the well instead (dock height 3.8). Game safety: no JobType attribute anywhere; the ServicePoints use
-- the new, inert PlaceId "WBProduce". Grind Line Test ONLY; see README.md:
-- Produce.build("Site"), then Shell, Docks, Interior. Site must run after CommercePark Aprons (it cuts
-- the apron and the ground round the truck well; rebuilding either of those means running Site again).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local CPKit = require(script.Parent.CPKit) -- the shared forklift, pallet jack and pallets
local VK = require(script.Parent.VehicleKit) -- the vehicles' paints

local Produce = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box

-- plan (north is -Z): the building, its front block in the south-west corner, the truck well east of it
local B = { x0 = -552, x1 = -452, z0 = -544, z1 = -468 }
local FRONT = { x0 = -552, x1 = -490, z0 = -490, z1 = -468 }
local WELL = { x0 = -452, x1 = -412, z0 = -544, z1 = -489, pad = -3.0, base = -3.4, rampAt = -432 }
local DOCKS = { -536, -523, -510, -497 } -- dock door centres (z) on the east face, 9 wide
local VAN = { z0 = -486, z1 = -474 } -- the ground-level van and courier door, 12 wide
local FLOOR = 0.8 -- level with the sidewalks and the walkway
local TOP = 30.6 -- the warehouse parapet
local FTOP = 20.0 -- the front block parapet
local APRON_Y = 0.2

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local WHITE_TEXT = rgb(250, 250, 246)

local PANEL = { color = rgb(234, 236, 232) } -- insulated metal panels
local JOINT = { color = rgb(198, 202, 200), finish = Build.Finish.Metal, shadow = false }
local GREEN = { color = rgb(60, 141, 64) } -- the brand's green
local DARKGREEN = { color = rgb(34, 70, 46), finish = Build.Finish.Metal } -- frames, fascias
local AWNING = { color = rgb(46, 118, 56), finish = Build.Finish.Fabric }
local BUFF = { color = rgb(204, 182, 146), finish = { material = Enum.Material.Brick } }
local COPING = { color = rgb(214, 210, 200), finish = { material = Enum.Material.Limestone } }
local PLINTH = { color = rgb(170, 168, 162), finish = Build.Finish.Concrete }
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } } -- a neutral grey (12.3 review)
local FLOORC = { color = rgb(120, 128, 140), finish = { material = Enum.Material.Concrete }, reflectance = 0.04 } -- grey industrial concrete (12.3 review: the lighter grey read beige under the warm lights)
local ROOF = { color = rgb(196, 198, 196), finish = { material = Enum.Material.Concrete } }
local GLASS = { color = rgb(150, 178, 186), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.12 }
local TINT = { color = rgb(70, 92, 104), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.25 }
local LIGHTBAND = { color = rgb(236, 240, 238), transparency = 0.5 } -- milky translucent daylight panels
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SAFETY = { color = rgb(234, 188, 34) } -- bollards, rails, dock edges
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local BLUE = { color = rgb(36, 82, 150), finish = Build.Finish.Metal } -- rack uprights
local ORANGE = { color = rgb(226, 112, 32) } -- rack beams
local PALLET = { color = rgb(176, 138, 92), finish = Build.Finish.Wood }
local WOOD = { color = rgb(150, 108, 70), finish = Build.Finish.Wood }
local INWALL = { color = rgb(236, 234, 228), finish = Build.Finish.Plaster }
local FABRIC = { color = rgb(52, 96, 66), finish = Build.Finish.Fabric }
local GHOST = { transparency = 1, collide = false, shadow = false }
-- (12.3 review) printed produce cartons: five shared carton materials (kraft board, seams, a hand-hold
-- and the produce's label; MaterialService GL_Carton*), so every load reuses the same five images
local function carton(variant)
	return { color = rgb(255, 255, 255), finish = { material = Enum.Material.Cardboard, variant = variant } }
end
local LOADS = {
	carton("GL_CartonApples"),
	carton("GL_CartonOranges"),
	carton("GL_CartonLemons"),
	carton("GL_CartonLettuce"),
	carton("GL_CartonTomatoes"),
	{ color = rgb(58, 128, 72) }, -- green produce crates
}
local PRODUCE = { rgb(186, 40, 36), rgb(232, 140, 30), rgb(96, 150, 52), rgb(236, 204, 64), rgb(120, 44, 70) } -- apples, oranges, greens, lemons, plums

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("Produce") or Build.model(cp, "Produce", {
		Business = "WB Produce",
		Site = 5,
		SiteName = "Produce distributor",
		PlannedJobType = "ProduceWarehouse", -- inert until a later milestone (never JobType)
		PlannedAddress = "Gateway Drive at the Service Road",
		Ownable = true, -- business ownership comes later
	})
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(r, name)
end

-- A wall from a0 to a1 along X (runsX) or Z, between t0 and t1 across, y0 to y1 high, with openings
-- { a0, a1, y0, y1 }: cut into columns at every opening's sides, each column stacked round its openings.
local function wall(parent, name, runsX, a0, a1, t0, t1, y0, y1, holes, look)
	local function piece(b0, b1, c0, c1)
		if b1 - b0 > 0.01 and c1 - c0 > 0.01 then
			if runsX then
				WB.rect(parent, name, b0, t0, b1, t1, c0, c1, look)
			else
				WB.rect(parent, name, t0, b0, t1, b1, c0, c1, look)
			end
		end
	end
	holes = holes or {}
	local cuts = { a0, a1 }
	for _, h in holes do
		table.insert(cuts, h[1])
		table.insert(cuts, h[2])
	end
	table.sort(cuts)
	for i = 1, #cuts - 1 do
		local b0, b1 = cuts[i], cuts[i + 1]
		if b1 - b0 > 0.01 then
			local mid = (b0 + b1) / 2
			local col = {}
			for _, h in holes do
				if mid > h[1] and mid < h[2] then table.insert(col, { h[3], h[4] }) end
			end
			table.sort(col, function(p, q) return p[1] < q[1] end)
			local y = y0
			for _, c in col do
				piece(b0, b1, y, c[1])
				y = math.max(y, c[2])
			end
			piece(b0, b1, y, y1)
		end
	end
end

-- The pieces of [a0, a1] at height y clear of the openings (and 0.3 round them).
local function runs(a0, a1, holes, y)
	local cuts = {}
	for _, h in holes or {} do
		if y > h[3] - 0.3 and y < h[4] + 0.3 then table.insert(cuts, { h[1] - 0.3, h[2] + 0.3 }) end
	end
	table.sort(cuts, function(p, q) return p[1] < q[1] end)
	local out, a = {}, a0
	for _, c in cuts do
		if c[1] > a then table.insert(out, { a, c[1] }) end
		a = math.max(a, c[2])
	end
	if a1 > a then table.insert(out, { a, a1 }) end
	return out
end

-- A strip on one face: f = { runsX, t = the outside plane, out = +1 or -1 }; depth outward from t.
local function onFace(parent, f, name, b0, b1, y0, y1, d0, d1, look)
	local p0, p1 = f.t + f.out * d0, f.t + f.out * d1
	if f.runsX then
		return WB.rect(parent, name, b0, math.min(p0, p1), b1, math.max(p0, p1), y0, y1, look)
	end
	return WB.rect(parent, name, math.min(p0, p1), b0, math.max(p0, p1), b1, y0, y1, look)
end

-- One warehouse face's skin: the concrete plinth, horizontal panel joints, the green band and the
-- metal coping. f = { runsX, a0, a1, t, out, holes, from = the lowest joint, noPlinth }
local function skin(parent, f)
	if not f.noPlinth then
		for _, s in runs(f.a0, f.a1, f.holes, 1.2) do onFace(parent, f, "Plinth", s[1], s[2], 0, 2.4, 0, 0.3, PLINTH) end
	end
	for y = f.from or 5.8, 24.0, 3.4 do
		for _, s in runs(f.a0, f.a1, f.holes, y) do onFace(parent, f, "PanelJoint", s[1], s[2], y - 0.06, y + 0.06, 0, 0.06, JOINT) end
	end
	onFace(parent, f, "Band", f.a0 - 0.2, f.a1 + 0.2, 25.6, TOP, 0, 0.2, GREEN)
	onFace(parent, f, "Coping", f.a0 - 0.2, f.a1 + 0.2, TOP, TOP + 0.3, -1, 0.35, METAL)
end

-- Glazing in a wall opening: the pane 0.5 in from the face, a dark green frame, a stone sill (windows),
-- a mullion in wide ones. door = frame only.
local function glazing(parent, f, a0, a1, y0, y1, look, door)
	if not door then onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, look) end
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, DARKGREEN)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, DARKGREEN)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, DARKGREEN)
	if not door then
		onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, DARKGREEN)
		onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.35, y0, -0.7, 0.25, COPING)
		if a1 - a0 > 6 then
			local mid = (a0 + a1) / 2
			onFace(parent, f, "Mullion", mid - 0.12, mid + 0.12, y0, y1, -0.7, -0.3, DARKGREEN)
		end
	end
end

-- Splits each axis-aligned block in `container` that reaches into the rectangle (in plan) into the
-- pieces round it (kept as they were, tagged CutFor). Run again, it finds nothing left to cut.
local function cutOut(container, x0, z0, x1, z1, tag)
	if not container then return 0 end
	local n = 0
	for _, p in container:GetDescendants() do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Orientation == Vector3.zero then
			local b0, b1 = p.Position - p.Size / 2, p.Position + p.Size / 2
			if b0.X < x1 - 0.01 and b1.X > x0 + 0.01 and b0.Z < z1 - 0.01 and b1.Z > z0 + 0.01 then
				local function piece(a0, a1, c0, c1)
					if a1 - a0 > 0.01 and c1 - c0 > 0.01 then
						local q = p:Clone()
						q.Size = V(a1 - a0, p.Size.Y, c1 - c0)
						q.CFrame = CFrame.new((a0 + a1) / 2, p.Position.Y, (c0 + c1) / 2)
						q:SetAttribute("CutFor", tag)
						q.Parent = p.Parent
					end
				end
				local m0, m1 = math.max(b0.X, x0), math.min(b1.X, x1)
				piece(b0.X, m0, b0.Z, b1.Z)
				piece(m1, b1.X, b0.Z, b1.Z)
				piece(m0, m1, b0.Z, math.max(b0.Z, z0))
				piece(m0, m1, math.min(b1.Z, z1), b1.Z)
				p:Destroy()
				n += 1
			end
		end
	end
	return n
end

local function bollard(parent, x, z, y)
	local b = Build.part(parent, "Bollard", V(3.4, 0.9, 0.9), CFrame.new(x, y + 1.7, z) * CFrame.Angles(0, 0, math.pi / 2), { color = SAFETY.color, shape = Enum.PartType.Cylinder })
	Build.part(parent, "BollardBand", V(0.3, 0.95, 0.95), CFrame.new(x, y + 2.9, z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(30, 30, 32), shape = Enum.PartType.Cylinder, shadow = false })
	return b
end

-- A bike hoop, its plane along Z.
local function bikeHoop(parent, at)
	local h = WB.model(parent, "BikeHoop")
	for _, dz in { -1.1, 1.1 } do
		WB.rect(h, "Post", at.X - 0.1, at.Z + dz - 0.1, at.X + 0.1, at.Z + dz + 0.1, at.Y, at.Y + 2.8, DARK)
	end
	WB.rect(h, "Bar", at.X - 0.1, at.Z - 1.2, at.X + 0.1, at.Z + 1.2, at.Y + 2.8, at.Y + 3.0, DARK)
	return h
end

-- A bicycle lengthwise along Z (alongZ) or X.
local function bike(parent, kind, at, alongZ)
	local src = game:GetService("ServerStorage").GrindLineAssets:FindFirstChild(kind)
	local turn = 0
	if src then
		local _, s = src:GetBoundingBox()
		if (s.X > s.Z) == alongZ then turn = math.pi / 2 end
	end
	return Scene.place(parent, kind, CFrame.new(at) * CFrame.Angles(0, turn, 0))
end

local function light(part, face, brightness, range, color)
	local l = Instance.new(face and "SpotLight" or "PointLight")
	if face then
		l.Face = face
		l.Angle = 80
	end
	l.Brightness = brightness
	l.Range = range
	l.Color = color or rgb(255, 240, 220)
	l.Shadows = false
	l.Parent = part
	return l
end

-- A chair facing `dir`: a pedestal, a seat and a back.
local function chair(parent, at, dir, look)
	local m = WB.model(parent, "Chair")
	local f = CFrame.lookAt(at, at + dir)
	box(m, "Foot", f, V(-0.8, 0, -0.8), V(0.8, 0.15, 0.8), DARK)
	box(m, "Stem", f, V(-0.15, 0.15, -0.15), V(0.15, 1.6, 0.15), DARK)
	box(m, "Seat", f, V(-0.9, 1.6, -0.9), V(0.9, 1.95, 0.9), look or FABRIC)
	box(m, "Back", f, V(-0.9, 1.95, 0.65), V(0.9, 4.0, 0.9), look or FABRIC)
	return m
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function Produce.site()
	local m = section("Site")
	local wb = workspace:FindFirstChild("Westbridge")
	local cut = cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "WB Produce truck well")
	local cp = wb and wb:FindFirstChild("CommercePark")
	cut += cutOut(cp and cp:FindFirstChild("Aprons"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "WB Produce truck well")
	m:SetAttribute("PartsCut", cut)
	-- the truck well: a level pad at the docks, a ramp up to the apron, retaining walls with rails
	local w = WB.model(m, "TruckWell")
	WB.rect(w, "Pad", WELL.x0, WELL.z0 + 1, WELL.rampAt, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.rampAt, WELL.z0 + 1, WELL.x1, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	Build.part(w, "Ramp", V(WELL.z1 - WELL.z0 - 2, APRON_Y - WELL.pad, WELL.x1 - WELL.rampAt), CFrame.new((WELL.rampAt + WELL.x1) / 2, (WELL.pad + APRON_Y) / 2, (WELL.z0 + WELL.z1) / 2) * CFrame.Angles(0, math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	WB.rect(w, "DockFace", B.x1 - 1, WELL.z0 + 1, B.x1 + 0.04, WELL.z1 - 1, WELL.base, 0, CONCRETE) -- proud of the ground's cut face, which would show through
	WB.rect(w, "Drain", WELL.x0 + 2, WELL.z0 + 3, WELL.x0 + 2.8, WELL.z1 - 3, WELL.pad, WELL.pad + 0.03, DARK)
	for k = 1, #DOCKS - 1 do -- lane lines between the docks
		local z = (DOCKS[k] + DOCKS[k + 1]) / 2
		WB.rect(w, "LaneLine", WELL.x0 + 1, z - 0.15, WELL.rampAt, z + 0.15, WELL.pad, WELL.pad + 0.02, L.yellow)
	end
	for _, z in { WELL.z0, WELL.z1 - 1 } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, APRON_Y, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, WELL.x1, z + 1, APRON_Y, APRON_Y + 0.04, L.yellow)
		for x = WELL.x0 + 2, WELL.x1 - 2, 8 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, APRON_Y, APRON_Y + 3.6, SAFETY)
		end
		for _, y in { 2.0, 3.6 } do
			WB.rect(w, "Rail", WELL.x0 + 2, z + 0.35, WELL.x1 - 2, z + 0.65, APRON_Y + y - 0.15, APRON_Y + y + 0.15, SAFETY)
		end
	end
	WB.noGrass(w, WELL.x0, WELL.z0, WELL.x1, WELL.z1)
	-- behind the building: a raised service walk from the car-park walkway to the apron, a bin pad with a
	-- dumpster and stacked empty pallets, a ramp down to the apron, wall lights over the rear doors
	local rear = WB.model(m, "Rear")
	WB.rect(rear, "ServiceWalk", B.x0, -547, B.x1, B.z0, 0, FLOOR, L.walk)
	WB.rect(rear, "BinPad", -466, -550, B.x1, -547, 0, FLOOR, L.walk)
	Build.part(rear, "Ramp", V(6, FLOOR - APRON_Y, 4), CFrame.new(B.x1 + 2, APRON_Y + (FLOOR - APRON_Y) / 2, -547) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	WB.rect(rear, "Dumpster", -464, -549.7, -458, -547.3, FLOOR + 0.4, FLOOR + 4.2, { color = rgb(38, 84, 56), finish = Build.Finish.Metal })
	WB.rect(rear, "DumpsterLid", -464.1, -549.8, -457.9, -547.2, FLOOR + 4.2, FLOOR + 4.4, { color = rgb(30, 30, 32) })
	for _, x in { -463.4, -458.6 } do WB.rect(rear, "Caster", x - 0.3, -548.8, x + 0.3, -548.2, FLOOR, FLOOR + 0.4, DARK) end
	WB.rect(rear, "EmptyPallets", -456.6, -549.8, -452.6, -547.4, FLOOR, FLOOR + 3.0, PALLET)
	WB.rect(rear, "EmptyPallets", -456.4, -549.6, -452.8, -547.6, FLOOR + 3.0, FLOOR + 3.5, PALLET)
	for _, p in { { true, -468.5, B.z0 }, { true, -461, B.z0 }, { false, -498.5, B.x0 } } do
		local f = { runsX = p[1], t = p[3], out = -1 }
		onFace(rear, f, "WallLight", p[2] - 0.5, p[2] + 0.5, 11.2, 11.9, 0, 0.6, DARK)
		local lens = onFace(rear, f, "WallLightLens", p[2] - 0.4, p[2] + 0.4, 11.15, 11.2, 0.05, 0.55, { color = rgb(255, 236, 200), finish = { material = Enum.Material.Neon }, shadow = false })
		light(lens, Enum.NormalId.Bottom, 1, 14)
		lens:AddTag("WestbridgeNightLight")
	end
	-- the forecourt, level with the sidewalk: planting under the front windows, bike hoops, bollards
	local fc = WB.model(m, "Forecourt")
	WB.rect(fc, "Pavers", B.x0, B.z1, B.x1, -456, 0, FLOOR, L.pavers)
	WB.noGrass(fc, B.x0, B.z1, B.x1, -456)
	for i, s in { { -539, -529 }, { -526, -516 } } do
		WB.rect(fc, "PlanterCurb", s[1], B.z1, s[2], B.z1 + 2.4, FLOOR, FLOOR + 0.5, COPING)
		WB.rect(fc, "PlanterSoil", s[1] + 0.3, B.z1 + 0.2, s[2] - 0.3, B.z1 + 2.1, FLOOR + 0.5, FLOOR + 0.55, L.mulch)
		local r = Random.new(80 + i)
		for x = s[1] + 1.4, s[2] - 1.2, 2.4 do
			Scene.place(fc, i == 1 and "Boxwood" or "ParkGrass", CFrame.new(x, FLOOR + 0.55, B.z1 + 1.15) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), i == 1 and 0.8 or 0.75)
		end
	end
	-- (12.3 review) modest planting: a bed along the van bay's front, and behind the building a planted
	-- strip with three small maples (2 parts each; the dogwood is 211) between the service walk and the next plot row
	WB.rect(fc, "PlanterCurb", -482, B.z1, -456, B.z1 + 2.2, FLOOR, FLOOR + 0.5, COPING)
	WB.rect(fc, "PlanterSoil", -481.7, B.z1 + 0.2, -456.3, B.z1 + 2.0, FLOOR + 0.5, FLOOR + 0.55, L.mulch)
	local pr = Random.new(88)
	local BED = { { "Boxwood", 0.75 }, { "ParkSalvia", 1.0 }, { "ParkGrass", 0.75 } }
	local k = 0
	for x = -480.7, -457.5, 2.3 do
		k += 1
		local p = BED[(k - 1) % 3 + 1]
		Scene.place(fc, p[1], CFrame.new(x, FLOOR + 0.55, B.z1 + 1.1) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), p[2] * pr:NextNumber(0.9, 1.1))
	end
	local nb = WB.model(m, "NorthBed")
	WB.rect(nb, "Mulch", -549, -554, -469, -548, 0, 0.1, L.mulch)
	WB.noGrass(nb, -549, -554, -469, -548)
	for x = -547.5, -470.5, 3.2 do
		Scene.place(nb, "Boxwood", CFrame.new(x, 0.1, -548.9) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(0.75, 0.9))
	end
	for i, x in { -536, -509, -482 } do
		WB.tree(nb, "StoreMaple", x, -551.6, 0.6, 500 + i, 0.1)
		for _, d in { { -2.6, "ParkCatmint" }, { 2.6, "ParkPhlox" } } do
			Scene.place(nb, d[2], CFrame.new(x + d[1], 0.1, -552.2) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), 1)
		end
	end
	for i = 0, 4 do
		bikeHoop(fc, V(-486 + i * 3, FLOOR, -460.5))
	end
	bike(fc, "Bicycle", V(-485.2, FLOOR, -460.5), true)
	bike(fc, "BikeSport", V(-476.2, FLOOR, -460.5), true)
	WB.bench(fc, V(-499, FLOOR, -459), V(-499, FLOOR, -440)) -- looking out over Gateway Drive
	for _, z in { -466, -462, -458 } do
		bollard(fc, B.x1 - 0.8, z, FLOOR)
	end
	-- a curb ramp from the forecourt down to the apron, beside the bollards
	Build.part(fc, "CurbRamp", V(3, FLOOR - APRON_Y, 4), CFrame.new(B.x1 + 2, APRON_Y + (FLOOR - APRON_Y) / 2, -460) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	-- direction signs on the apron, for drivers coming up the Service Road
	local function postSign(at, text)
		-- (Julie's playtest 2026-12-20, section 5) the board is a little thicker than the posts (0.3 to
		-- their 0.24), so they sit inside it, and they stop 0.1 under its top: nothing of a post shows
		-- across either face or above, only below the board
		local s = WB.model(fc, "DirectionSign")
		for _, dz in { -1.6, 1.6 } do
			WB.rect(s, "Post", at.X - 0.12, at.Z + dz - 0.12, at.X + 0.12, at.Z + dz + 0.12, APRON_Y, APRON_Y + 5.9, DARK)
		end
		local b = WB.rect(s, "Board", at.X - 0.15, at.Z - 2.2, at.X + 0.15, at.Z + 2.2, APRON_Y + 3.6, APRON_Y + 6.0, GREEN)
		WB.signText(b, Enum.NormalId.Right, text, BRAND, WHITE_TEXT, 40)
		WB.signText(b, Enum.NormalId.Left, text, BRAND, WHITE_TEXT, 40)
	end
	postSign(V(WELL.x1 - 2.5, 0, WELL.z0 - 3), "RECEIVING\nDocks 1-4")
	postSign(V(WELL.x1 - 2.5, 0, VAN.z1 + 8), "VANS · COURIERS\nGround-level door")
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------
function Produce.shell()
	local m = section("Shell")
	WB.rect(m, "Floor", B.x0, B.z0, B.x1, B.z1, 0, FLOOR, FLOORC)
	WB.noGrass(m, B.x0 - 1, B.z0 - 1, B.x1 + 1, B.z1)
	-- the warehouse: white panel walls, daylight bands, roof and parapet
	local wh = WB.model(m, "Warehouse")
	local northHoles = { { -470, -467, FLOOR, 8.8 }, { -546, -458, 17.6, 21.0 } }
	local westHoles = { { -500, -497, FLOOR, 8.8 }, { -540, -494, 17.6, 21.0 } }
	local dockHoles, shelterHoles = {}, {}
	for _, c in DOCKS do
		table.insert(dockHoles, { c - 4.5, c + 4.5, FLOOR, 10.8 })
		table.insert(shelterHoles, { c - 5.7, c + 5.7, FLOOR, 12.8 })
	end
	local eastHoles = table.clone(dockHoles)
	table.insert(eastHoles, { VAN.z0, VAN.z1, FLOOR, 12.8 })
	local vanSouthHoles = { { -487, -484, FLOOR, 8.8 }, { -482, -456, 17.6, 21.0 } }
	local backHoles = { { -546, -537, 3.8, 8.2 }, { -534, -531, FLOOR, 8.8 }, { -514, -507, FLOOR, 9.6 } }
	wall(wh, "Wall", true, B.x0, B.x1, B.z0, B.z0 + 1, 0, TOP, northHoles, PANEL)
	wall(wh, "Wall", false, B.z0 + 1, FRONT.z0, B.x0, B.x0 + 1, 0, TOP, westHoles, PANEL)
	wall(wh, "Wall", false, B.z0 + 1, B.z1, B.x1 - 1, B.x1, 0, TOP, eastHoles, PANEL)
	wall(wh, "Wall", true, FRONT.x1, B.x1 - 1, B.z1 - 1, B.z1, 0, TOP, vanSouthHoles, PANEL)
	wall(wh, "Wall", true, B.x0 + 1, FRONT.x1, FRONT.z0 - 1, FRONT.z0, 0, TOP, backHoles, PANEL) -- behind the front block
	wall(wh, "Wall", false, FRONT.z0, B.z1, FRONT.x1 - 1, FRONT.x1, 0, TOP, { { -487, -481, FLOOR, 9.6 } }, PANEL) -- the van bay's west wall
	WB.rect(wh, "Roof", B.x0, B.z0, B.x1, FRONT.z0, TOP - 1.8, TOP - 1.0, ROOF)
	WB.rect(wh, "Roof", FRONT.x1, FRONT.z0, B.x1, B.z1, TOP - 1.8, TOP - 1.0, ROOF)
	-- daylight bands (translucent panels) and the office's window into the warehouse
	WB.rect(wh, "LightBand", -546, B.z0 + 0.4, -458, B.z0 + 0.6, 17.6, 21.0, LIGHTBAND)
	WB.rect(wh, "LightBand", B.x0 + 0.4, -540, B.x0 + 0.6, -494, 17.6, 21.0, LIGHTBAND)
	WB.rect(wh, "LightBand", -482, B.z1 - 0.6, -456, B.z1 - 0.4, 17.6, 21.0, LIGHTBAND)
	WB.rect(wh, "OfficeWindow", -546, FRONT.z0 - 0.6, -537, FRONT.z0 - 0.4, 3.8, 8.2, GLASS)
	-- staff doors (closed), each with a small canopy
	local doors = { { true, -470, -467, B.z0, -1 }, { false, -500, -497, B.x0, -1 }, { true, -487, -484, B.z1, 1 } }
	for _, d in doors do
		local f = { runsX = d[1], t = d[4], out = d[5] }
		onFace(wh, f, "StaffDoor", d[2], d[3], FLOOR, 8.8, -0.6, -0.4, { color = rgb(120, 128, 126), finish = Build.Finish.Metal })
		onFace(wh, f, "DoorFrame", d[2] - 0.25, d[3] + 0.25, 8.8, 9.1, -0.1, 0.1, DARKGREEN)
		onFace(wh, f, "DoorCanopy", d[2] - 1, d[3] + 1, 10.2, 10.5, 0, 2.2, DARKGREEN)
	end
	-- the skin: plinths, panel joints, the green band and coping
	local sk = WB.model(m, "Skin")
	skin(sk, { runsX = true, a0 = B.x0, a1 = B.x1, t = B.z0, out = -1, holes = northHoles })
	skin(sk, { runsX = false, a0 = B.z0, a1 = FRONT.z0, t = B.x0, out = -1, holes = westHoles })
	skin(sk, { runsX = false, a0 = B.z0, a1 = WELL.z1, t = B.x1, out = 1, holes = shelterHoles, from = 16.0, noPlinth = true })
	skin(sk, { runsX = false, a0 = WELL.z1, a1 = B.z1, t = B.x1, out = 1, holes = { { VAN.z0, VAN.z1, FLOOR, 12.8 } } })
	skin(sk, { runsX = true, a0 = FRONT.x1, a1 = B.x1, t = B.z1, out = 1, holes = vanSouthHoles })
	skin(sk, { runsX = true, a0 = B.x0, a1 = FRONT.x1, t = FRONT.z0, out = 1, from = 22.8, noPlinth = true })
	skin(sk, { runsX = false, a0 = FRONT.z0, a1 = B.z1, t = FRONT.x1 - 1, out = -1, from = 22.8, noPlinth = true })
	-- downpipes, clear of the lettering (12.3 review): the west face's at the north corner and before
	-- the letters start; the north face has no lettering
	for _, p in { { -552.6, -542.6 }, { -552.6, -529.5 } } do WB.rect(sk, "Downpipe", p[1], p[2] - 0.3, p[1] + 0.6, p[2] + 0.3, 0, TOP - 1, METAL) end
	for _, x in { -530, -480 } do WB.rect(sk, "Downpipe", x - 0.3, B.z0 - 0.6, x + 0.3, B.z0, 0, TOP - 1, METAL) end
	-- the brand on the bands: east over the docks, west to the car park; the van bay's face to Gateway
	local signs = WB.model(m, "Signs")
	local function letters(x0, z0, x1, z1, y0, y1, face, text, pps)
		WB.signText(WB.rect(signs, "Letters", x0, z0, x1, z1, y0, y1, GHOST), face, text, BRAND, WHITE_TEXT, pps or 24)
	end
	local function apple(at, face) -- the brand mark: a red apple with a green leaf
		Build.part(signs, "Apple", V(3.0, 3.0, 3.0), CFrame.new(at), { color = rgb(196, 40, 36), shape = Enum.PartType.Ball })
		Build.part(signs, "Stem", V(0.25, 0.9, 0.25), CFrame.new(at + V(0, 1.7, 0)), { color = rgb(92, 60, 34) })
		Build.part(signs, "Leaf", V(0.2, 0.7, 1.4), CFrame.new(at + V(0, 2.0, 0.6)) * CFrame.Angles(math.rad(-40), face, 0), { color = rgb(70, 160, 70) })
	end
	letters(B.x1 + 0.22, -535, B.x1 + 0.24, -509, 26.4, 29.8, Enum.NormalId.Right, "WB PRODUCE") -- reads south to north, then the apple
	apple(V(B.x1 + 0.8, 28.0, -539.5), math.pi / 2)
	letters(B.x0 - 0.24, -522, B.x0 - 0.22, -496, 26.4, 29.8, Enum.NormalId.Left, "WB PRODUCE") -- reads north to south, then the apple
	apple(V(B.x0 - 0.8, 28.0, -492.5), -math.pi / 2)
	letters(FRONT.x1 + 2, B.z1 + 0.22, B.x1 - 2, B.z1 + 0.24, 26.6, 29.6, Enum.NormalId.Back, "FRESH PRODUCE · WHOLESALE")
	-- rooftop: three refrigeration condensers on rails, their pipe run, a hatch and vents
	local rt = WB.model(m, "Rooftop")
	local roofY = TOP - 1.0
	for _, x in { -538, -518, -498 } do
		WB.rect(rt, "Rail", x - 6.5, -541, x + 6.5, -540.4, roofY, roofY + 0.5, DARK)
		WB.rect(rt, "Rail", x - 6.5, -535.6, x + 6.5, -535, roofY, roofY + 0.5, DARK)
		WB.rect(rt, "Condenser", x - 6, -541.2, x + 6, -534.8, roofY + 0.5, roofY + 5.0, METAL)
		WB.rect(rt, "Louvres", x - 5.6, -534.85, x + 5.6, -534.7, roofY + 1.0, roofY + 4.4, DARK)
		for _, dx in { -3, 3 } do
			Build.part(rt, "Fan", V(0.3, 4.4, 4.4), CFrame.new(x + dx, roofY + 5.1, -538) * CFrame.Angles(0, 0, math.pi / 2), { color = DARK.color, finish = DARK.finish, shape = Enum.PartType.Cylinder })
		end
	end
	WB.rect(rt, "Pipes", -544, -534.4, -470, -533.6, roofY + 0.4, roofY + 1.2, RUBBER)
	WB.rect(rt, "Pipes", -470.8, -534.4, -470, -500, roofY + 0.4, roofY + 1.2, RUBBER)
	WB.rect(rt, "Hatch", -470, -520, -466, -516, roofY, roofY + 1.2, METAL)
	for _, p in { { -526, -505 }, { -506, -515 }, { -478, -480 } } do
		Build.part(rt, "Vent", V(1.6, 1.6, 1.6), CFrame.new(p[1], roofY + 0.8, p[2]) * CFrame.Angles(0, 0, math.pi / 2), { color = METAL.color, finish = METAL.finish, shape = Enum.PartType.Cylinder })
	end
	-- the front block: buff brick, a glazed corner entrance, shopfront windows, an upper storey
	local fb = WB.model(m, "FrontBlock")
	local south = { runsX = true, t = B.z1, out = 1 }
	local west = { runsX = false, t = B.x0, out = -1 }
	local ground = { { -538, -530, 2.8, 9.4 }, { -526, -516, 2.8, 9.4 }, { -503, -493, 2.8, 9.4 } }
	local upper = { { -538, -531, 12.4, 16.4 }, { -529, -522, 12.4, 16.4 }, { -520, -513, 12.4, 16.4 }, { -511, -504, 12.4, 16.4 }, { -502, -495, 12.4, 16.4 } }
	local pickupDoor = { -514, -506, FLOOR, 9.4 }
	local southHoles = { pickupDoor }
	for _, h in ground do table.insert(southHoles, h) end
	for _, h in upper do table.insert(southHoles, h) end
	local westHolesF = { { -489, -485, 3.8, 8.2 }, { -489, -485, 12.4, 16.4 } } -- the office's side windows
	wall(fb, "Brick", true, -540, FRONT.x1 - 1, B.z1 - 1, B.z1, 0, FTOP, southHoles, BUFF)
	wall(fb, "Brick", false, FRONT.z0, -480, B.x0, B.x0 + 1, 0, FTOP, westHolesF, BUFF)
	for _, h in ground do glazing(fb, south, h[1], h[2], h[3], h[4], GLASS) end
	for _, h in upper do glazing(fb, south, h[1], h[2], h[3], h[4], TINT) end
	glazing(fb, south, pickupDoor[1], pickupDoor[2], pickupDoor[3], pickupDoor[4], GLASS, true)
	glazing(fb, west, westHolesF[1][1], westHolesF[1][2], westHolesF[1][3], westHolesF[1][4], GLASS)
	glazing(fb, west, westHolesF[2][1], westHolesF[2][2], westHolesF[2][3], westHolesF[2][4], TINT)
	for _, s in runs(-540, FRONT.x1 - 1, { pickupDoor }, 0.9) do onFace(fb, south, "BaseCourse", s[1], s[2], 0, 1.0, 0, 0.15, COPING) end
	onFace(fb, west, "BaseCourse", FRONT.z0, -480, 0, 1.0, 0, 0.15, COPING)
	onFace(fb, south, "StringCourse", -540, FRONT.x1 - 1, 10.4, 11.0, 0, 0.15, COPING)
	onFace(fb, west, "StringCourse", FRONT.z0, -480, 10.4, 11.0, 0, 0.15, COPING)
	onFace(fb, south, "Coping", -540, FRONT.x1 - 1, FTOP, FTOP + 0.4, -1.15, 0.15, COPING)
	onFace(fb, west, "Coping", FRONT.z0, -480, FTOP, FTOP + 0.4, -1.15, 0.15, COPING)
	WB.rect(fb, "UpperFloor", B.x0 + 0.3, FRONT.z0, FRONT.x1 - 1, B.z1 - 0.8, 10.4, 11.0, CONCRETE)
	WB.rect(fb, "Roof", B.x0, FRONT.z0, FRONT.x1 - 1, B.z1, 18.4, 19.2, ROOF)
	-- the glazed corner: two storeys of glass on both faces, the entrance doors in the south face
	local cw = WB.model(fb, "CurtainWall")
	local door = { -549, -543, FLOOR, 8.8 }
	wall(cw, "Glass", true, B.x0, -540, B.z1 - 0.6, B.z1 - 0.4, FLOOR, 10.4, { door }, GLASS)
	wall(cw, "Glass", true, B.x0, -540, B.z1 - 0.6, B.z1 - 0.4, 11.0, 18.4, {}, TINT)
	WB.rect(cw, "Glass", B.x0 + 0.4, -480, B.x0 + 0.6, B.z1 - 0.6, FLOOR, 10.4, GLASS)
	WB.rect(cw, "Glass", B.x0 + 0.4, -480, B.x0 + 0.6, B.z1 - 0.6, 11.0, 18.4, TINT)
	for x = B.x0 + 3, -540, 3 do
		WB.rect(cw, "Mullion", x - 0.15, B.z1 - 0.8, x + 0.15, B.z1 - 0.2, x == -546 and 11.0 or FLOOR, 18.4, DARKGREEN) -- upstairs only over the doors
	end
	-- upstairs, seen through the corner glass: a meeting table, chairs, a plant and a light
	local up = WB.model(fb, "Upstairs")
	WB.rect(up, "Table", -549.5, -476, -543.5, -472, 13.8, 14.1, WOOD)
	WB.rect(up, "TableBase", -547, -474.6, -546, -473.4, 11.0, 13.8, DARK)
	for _, p in { { -548, -477.4, 1 }, { -545, -477.4, 1 }, { -548, -470.6, -1 }, { -545, -470.6, -1 } } do
		chair(up, V(p[1], 11.0, p[2]), V(0, 0, p[3]))
	end
	Scene.place(up, "HousePlant", CFrame.new(-550.2, 11.0, -469.8), 0.8)
	local ul = WB.rect(up, "LightPanel", -548, -475, -545, -473, 18.3, 18.4, { color = rgb(252, 250, 244), finish = { material = Enum.Material.Neon }, shadow = false })
	light(ul, nil, 0.7, 16)
	for z = -480, B.z1 - 3, 3 do WB.rect(cw, "Mullion", B.x0 + 0.2, z - 0.15, B.x0 + 0.8, z + 0.15, FLOOR, 18.4, DARKGREEN) end
	WB.rect(cw, "CornerPost", B.x0 - 0.2, B.z1 - 1, B.x0 + 0.8, B.z1 + 0.2, 0, FTOP + 0.4, DARKGREEN)
	WB.rect(cw, "Spandrel", B.x0, B.z1 - 0.8, -540, B.z1 - 0.2, 10.4, 11.0, DARKGREEN)
	WB.rect(cw, "Spandrel", B.x0 + 0.2, -480, B.x0 + 0.8, B.z1, 10.4, 11.0, DARKGREEN)
	WB.rect(cw, "Fascia", B.x0 - 0.2, B.z1 - 1.2, -540, B.z1 + 0.2, 18.4, FTOP + 0.4, DARKGREEN)
	WB.rect(cw, "Fascia", B.x0 - 0.2, -480, B.x0 + 1.2, B.z1, 18.4, FTOP + 0.4, DARKGREEN)
	WB.rect(cw, "BottomRail", B.x0, B.z1 - 0.8, door[1], B.z1 - 0.2, FLOOR, FLOOR + 0.3, DARKGREEN)
	WB.rect(cw, "BottomRail", door[2], B.z1 - 0.8, -540, B.z1 - 0.2, FLOOR, FLOOR + 0.3, DARKGREEN)
	WB.rect(cw, "BottomRail", B.x0 + 0.2, -480, B.x0 + 0.8, B.z1, FLOOR, FLOOR + 0.3, DARKGREEN)
	WB.rect(cw, "DoorHead", door[1], B.z1 - 0.8, door[2], B.z1 - 0.2, door[4], door[4] + 0.3, DARKGREEN)
	for _, x in { door[1] - 2.9, door[2] - 0.1 } do -- the sliding doors, open behind the fixed glass
		WB.rect(cw, "DoorLeaf", x, B.z1 - 1.0, x + 3.0, B.z1 - 0.85, FLOOR, door[4], { color = GLASS.color, finish = GLASS.finish, transparency = 0.55, collide = false })
	end
	-- (Wave A, 2026-12-20) the warehouse sweeps' way in for the route guide: these doors, through
	-- reception and the order-pickup hall (the staff doors are built closed)
	WB.workEntrance(cw, V((door[1] + door[2]) / 2, FLOOR, B.z1 - 0.5), V(0, 0, 1), "Westbridge Produce", "main entrance")
	-- the entrance canopy, lettered, with a downlight for evenings
	WB.rect(cw, "Canopy", B.x0 + 0.5, B.z1, -540.5, B.z1 + 4, 10.6, 11.0, DARKGREEN)
	local cf = WB.rect(cw, "CanopyFascia", B.x0 + 0.5, B.z1 + 3.8, -540.5, B.z1 + 4.1, 10.2, 11.2, GREEN)
	WB.signText(cf, Enum.NormalId.Back, "RECEPTION · OFFICES", BRAND, WHITE_TEXT, 40)
	local dl = WB.rect(cw, "Downlight", -547, B.z1 + 1.6, -545, B.z1 + 2.4, 10.5, 10.6, { color = rgb(255, 236, 200), finish = { material = Enum.Material.Neon }, shadow = false })
	light(dl, Enum.NormalId.Bottom, 1.2, 14)
	dl:AddTag("WestbridgeNightLight")
	-- the green awning over the pickup hall, its valance lettered
	Build.part(fb, "Awning", V(37, 1.6, 3.2), CFrame.new(-509, 10.4, B.z1 + 1.6) * CFrame.Angles(0, math.pi, 0), { class = "WedgePart", color = AWNING.color, finish = AWNING.finish })
	local val = WB.rect(fb, "Valance", -527.5, B.z1 + 3.1, -490.5, B.z1 + 3.3, 9.0, 9.7, AWNING)
	WB.signText(val, Enum.NormalId.Back, "ORDER PICKUP  ·  FRESH FRUIT & VEGETABLES  ·  WHOLESALE", BRAND, WHITE_TEXT, 40)
	-- the brand sign on the front block, with the apple
	local board = WB.rect(fb, "SignBoard", -530, B.z1, -501, B.z1 + 0.5, 16.8, 19.6, GREEN)
	board.Name = "SignBoard"
	WB.rect(fb, "SignFrame", -530.2, B.z1, -500.8, B.z1 + 0.45, 16.6, 19.8, { color = rgb(232, 228, 214) })
	WB.signText(WB.rect(fb, "Letters", -525, B.z1 + 0.52, -502, B.z1 + 0.54, 17.1, 19.3, GHOST), Enum.NormalId.Back, "WB PRODUCE", BRAND, WHITE_TEXT, 24)
	apple(V(-527.2, 18.0, B.z1 + 0.9), 0)
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks
----------------------------------------------------------------------------------------------------
function Produce.docks()
	local m = section("Docks")
	local east = { runsX = false, t = B.x1, out = 1 }
	for i, c in DOCKS do
		local d = WB.model(m, "Dock" .. i, { Dock = i })
		local open = i <= 2
		-- the shelter: black padded sides and head round the door
		onFace(d, east, "ShelterSide", c - 5.7, c - 4.5, FLOOR, 12.8, 0, 1.6, RUBBER)
		onFace(d, east, "ShelterSide", c + 4.5, c + 5.7, FLOOR, 12.8, 0, 1.6, RUBBER)
		onFace(d, east, "ShelterHead", c - 5.7, c + 5.7, 10.8, 12.8, 0, 1.6, RUBBER)
		-- the dock face: a yellow nosing at the floor edge, two laminated rubber bumpers on steel
		-- mounting plates (12.3 review), their faces 1 out from the wall so a truck stops short of it
		onFace(d, east, "Nosing", c - 4.5, c + 4.5, FLOOR - 0.35, FLOOR, -0.02, 0.05, SAFETY)
		for _, s in { -1, 1 } do
			local bc = c + s * 3.6
			onFace(d, east, "BumperPlate", bc - 0.8, bc + 0.8, -1.9, 0.4, 0, 0.12, METAL)
			onFace(d, east, "Bumper", bc - 0.6, bc + 0.6, -1.7, 0.3, 0.12, 1.0, RUBBER)
			for _, y in { -1.0, -0.3 } do
				onFace(d, east, "BumperGroove", bc - 0.62, bc + 0.62, y - 0.04, y + 0.04, 0.12, 1.01, { color = rgb(14, 14, 16), shadow = false })
			end
			for _, dy in { -1.75, 0.25 } do
				for _, dz in { -0.68, 0.68 } do
					onFace(d, east, "Bolt", bc + dz - 0.06, bc + dz + 0.06, dy - 0.06, dy + 0.06, 0.12, 0.2, DARK)
				end
			end
		end
		-- the leveler plate inside, the door's coil hood above the opening
		WB.rect(d, "Leveler", B.x1 - 7, c - 3.6, B.x1 - 1, c + 3.6, FLOOR, FLOOR + 0.06, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
		WB.rect(d, "DoorHood", B.x1 - 2.4, c - 4.9, B.x1 - 1.0, c + 4.9, 10.9, 12.5, METAL)
		if open then -- door up: strip curtains hang in the opening
			for k = 0, 5 do
				WB.rect(d, "Strip", B.x1 - 1.7, c - 4.5 + k * 1.5 + 0.04, B.x1 - 1.6, c - 3.0 + k * 1.5 - 0.04, FLOOR + 0.3, 10.8, STRIP)
			end
		else -- door down: ribbed sectional door with a vision strip
			WB.rect(d, "Door", B.x1 - 0.8, c - 4.5, B.x1 - 0.55, c + 4.5, FLOOR, 10.8, { color = rgb(214, 218, 220), finish = Build.Finish.Metal })
			for y = FLOOR + 2.0, 10.0, 2.0 do
				WB.rect(d, "DoorRib", B.x1 - 0.55, c - 4.5, B.x1 - 0.5, c + 4.5, y - 0.06, y + 0.06, JOINT)
			end
			WB.rect(d, "VisionStrip", B.x1 - 0.56, c - 3.6, B.x1 - 0.5, c + 3.6, 6.4, 7.0, TINT)
		end
		-- the number above, signal lights beside (green: come in; red: wait), a dock light on its arm
		local num = onFace(d, east, "Number", c - 1.1, c + 1.1, 13.2, 14.6, 0, 0.2, GREEN)
		WB.signText(num, Enum.NormalId.Right, tostring(i), BRAND, WHITE_TEXT, 40)
		onFace(d, east, "Signal", c + 6.2, c + 7.0, 6.8, 9.2, 0, 0.5, DARK)
		onFace(d, east, "RedLamp", c + 6.3, c + 6.9, 8.2, 8.9, 0.5, 0.56, { color = rgb(220, 40, 30), finish = { material = open and Enum.Material.SmoothPlastic or Enum.Material.Neon }, shadow = false })
		onFace(d, east, "GreenLamp", c + 6.3, c + 6.9, 7.1, 7.8, 0.5, 0.56, { color = rgb(40, 200, 80), finish = { material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic }, shadow = false })
		onFace(d, east, "LampArm", c - 7.0, c - 6.7, 10.6, 10.9, 0, 3.5, DARK) -- above the next dock's signal
		onFace(d, east, "LampHead", c - 7.4, c - 6.3, 9.8, 10.8, 2.9, 4.0, DARK)
	end
	-- the dock canopy: cantilevered on tie rods, a green fascia, lights over each dock
	local cn = WB.model(m, "Canopy")
	WB.rect(cn, "Canopy", B.x1, WELL.z0 + 1, B.x1 + 9, WELL.z1 - 1, 15.0, 15.5, METAL)
	WB.rect(cn, "Fascia", B.x1 + 8.8, WELL.z0 + 1, B.x1 + 9.2, WELL.z1 - 1, 14.4, 16.0, GREEN)
	for _, z in { WELL.z0 + 2, -529.5, -516.5, -503.5, WELL.z1 - 2 } do
		local a, b = V(B.x1, 21.5, z), V(B.x1 + 8.6, 15.5, z)
		local len = (b - a).Magnitude
		Build.part(cn, "TieRod", V(0.25, 0.25, len), CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2), DARK)
		WB.rect(cn, "RodPlate", B.x1, z - 0.4, B.x1 + 0.15, z + 0.4, 21.1, 21.9, DARK)
	end
	for _, c in DOCKS do
		local f = WB.rect(cn, "CanopyLight", B.x1 + 5, c - 0.8, B.x1 + 6.6, c + 0.8, 14.7, 15.0, { color = rgb(255, 244, 224), finish = { material = Enum.Material.Neon }, shadow = false })
		light(f, Enum.NormalId.Bottom, 1.4, 18)
		f:AddTag("WestbridgeNightLight")
	end
	-- the ground-level van and courier door: up, a hood inside, a ramp from the apron, bollards, a sign
	local van = WB.model(m, "VanDoor")
	WB.rect(van, "DoorHood", B.x1 - 2.4, VAN.z0 - 0.4, B.x1 - 1.0, VAN.z1 + 0.4, 12.9, 14.5, METAL)
	onFace(van, east, "Jamb", VAN.z0 - 0.4, VAN.z0, FLOOR, 12.8, 0, 0.3, DARKGREEN)
	onFace(van, east, "Jamb", VAN.z1, VAN.z1 + 0.4, FLOOR, 12.8, 0, 0.3, DARKGREEN)
	onFace(van, east, "Head", VAN.z0 - 0.4, VAN.z1 + 0.4, 12.8, 13.2, 0, 0.3, DARKGREEN)
	Build.part(van, "Ramp", V(VAN.z1 - VAN.z0 + 2, FLOOR - APRON_Y, 6), CFrame.new(B.x1 + 3, APRON_Y + (FLOOR - APRON_Y) / 2, (VAN.z0 + VAN.z1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	for _, z in { VAN.z0 - 1.2, VAN.z1 + 1.2 } do bollard(van, B.x1 + 1.0, z, APRON_Y) end
	local vs = onFace(van, east, "Sign", VAN.z0 + 0.5, VAN.z1 - 0.5, 13.6, 15.2, 0, 0.2, GREEN)
	WB.signText(vs, Enum.NormalId.Right, "VANS · COURIERS · BIKES", BRAND, WHITE_TEXT, 40)
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
-- (2026-12-17, corrections P5, P6 and A1, approved 2026-12-18) three load levels at the warehouse
-- standard's 6.1 (WAREHOUSE_STANDARD.md): the floor, then beams at 6.9 and 13.0; loads up to 4.4, 0.6
-- under the beam above; the top beam 10.7 under the high-bay lenses. (It was four levels, the top beam
-- at 20.0: the lights 3.7 over it, and the roof joists too low for any light to clear it by 8.5.)
local LEVELS = { FLOOR, 6.9, 13.0 } -- the bottoms of the loads: the floor, then two beam levels

-- A pallet-rack run along X from x0 to x1 (bays of 9), z0 to z1 deep (4 single, 8 double, back to back):
-- the shared rack (CPKit.rackRun), two standard pallets to a bay the usual way round, each with its load
local function rackRun(parent, x0, x1, z0, z1, seed)
	return CPKit.rackRun(parent, { a0 = x0, a1 = x1, b0 = z0, b1 = z1, levels = LEVELS, top = 18.2, upright = BLUE, beam = ORANGE, pallet = PALLET, loads = LOADS, minH = 2.6, maxH = 4.4, slot = CPKit.PALLET_STANDARD, seed = seed })
end

-- A floor load: cartons on a slatted pallet (the standard pallet, CPKit).
local function floorLoad(parent, r, x0, z0, x1, z1)
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	CPKit.pallet(parent, CFrame.new(cx, FLOOR, cz))
	WB.rect(parent, "Load", cx - 1.85, cz - 1.55, cx + 1.85, cz + 1.55, FLOOR + 0.5, FLOOR + 0.5 + r:NextNumber(3.0, 4.6), LOADS[r:NextInteger(1, #LOADS)])
end

-- A plastic produce crate of fruit (two parts), bottom centre at `at`.
local function crate(parent, r, at, colour)
	WB.rect(parent, "Crate", at.X - 1.0, at.Z - 0.7, at.X + 1.0, at.Z + 0.7, at.Y, at.Y + 1.0, { color = r:NextNumber() < 0.5 and rgb(52, 120, 68) or rgb(44, 92, 150) })
	WB.rect(parent, "Fruit", at.X - 0.9, at.Z - 0.6, at.X + 0.9, at.Z + 0.6, at.Y + 1.0, at.Y + 1.15, { color = colour or PRODUCE[r:NextInteger(1, #PRODUCE)], finish = { material = Enum.Material.Pebble } })
end

-- An office desk along X centred at (x, z), its user to the north (-Z) facing south... or `flip`.
local function desk(parent, x, z, flip)
	local m = WB.model(parent, "Desk")
	local s = flip and -1 or 1
	WB.rect(m, "Top", x - 2.6, z - 1.3, x + 2.6, z + 1.3, 3.3, 3.5, WOOD)
	for _, dx in { -2.4, 2.4 } do WB.rect(m, "Side", x + dx - 0.12, z - 1.2, x + dx + 0.12, z + 1.2, FLOOR, 3.3, WOOD) end
	WB.rect(m, "Monitor", x - 1.0, z + s * 0.6 - 0.06, x + 1.0, z + s * 0.6 + 0.06, 3.9, 5.2, DARK)
	WB.rect(m, "MonitorStand", x - 0.15, z + s * 0.6 - 0.15, x + 0.15, z + s * 0.6 + 0.15, 3.5, 3.9, DARK)
	WB.rect(m, "Keyboard", x - 0.8, z - s * 0.3 - 0.25, x + 0.8, z - s * 0.3 + 0.25, 3.5, 3.6, DARK)
	chair(m, V(x, FLOOR, z - s * 2.4), V(0, 0, s), DARK)
	return m
end

-- Steel shelving along X with crates of picked orders.
local function shelving(parent, r, x0, x1, z0, z1)
	local m = WB.model(parent, "Shelving")
	for _, x in { x0, x1 - 0.2 } do
		for _, z in { z0, z1 - 0.2 } do WB.rect(m, "Post", x, z, x + 0.2, z + 0.2, FLOOR, 8.0, DARK) end
	end
	for _, y in { 1.4, 3.8, 6.2 } do
		WB.rect(m, "Shelf", x0, z0, x1, z1, y - 0.15, y, METAL)
		for x = x0 + 1.3, x1 - 1.2, 2.3 do
			if r:NextNumber() < 0.8 then crate(m, r, V(x, y, (z0 + z1) / 2)) end
		end
	end
	return m
end

function Produce.interior()
	local m = section("Interior")
	local r = Random.new(5)
	-- the warehouse: roof steel, high-bay lights, racking, aisle lines
	local wh = WB.model(m, "Warehouse")
	for x = -539.5, -464.5, 12.5 do
		local zEnd = x > FRONT.x1 and B.z1 - 1 or FRONT.z0 - 1
		WB.rect(wh, "Joist", x - 0.3, B.z0 + 1, x + 0.3, zEnd, 27.2, 28.8, DARK)
	end
	WB.rect(wh, "Girder", B.x0 + 1, -518, B.x1 - 1, -517, 26.4, 27.2, DARK)
	local function highBay(at)
		local h = Build.part(wh, "HighBay", V(1.2, 2.6, 2.6), CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), { color = METAL.color, finish = METAL.finish, shape = Enum.PartType.Cylinder })
		local lens = Build.part(wh, "HighBayLens", V(0.1, 2.2, 2.2), CFrame.new(at - V(0, 0.65, 0)) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(250, 250, 246), finish = { material = Enum.Material.Neon }, shape = Enum.PartType.Cylinder, shadow = false })
		WB.rect(wh, "Hanger", at.X - 0.05, at.Z - 0.05, at.X + 0.05, at.Z + 0.05, at.Y + 0.6, 27.2, DARK)
		light(lens, nil, 1.3, 32, rgb(248, 248, 255))
		return h
	end
	for _, x in { -535, -510, -485, -463 } do
		for _, z in { -533.5, -514.5 } do highBay(V(x, 24.4, z)) end -- over aisle 1, and over aisle 2's north edge (P4)
	end
	highBay(V(-471, 24.4, -479))
	-- (2026-12-17, correction P4, approved 2026-12-18) two rack aisles of 15.5, the standard for new
	-- buildings (they were 10.9, too narrow for a forklift to turn into a place): run 2 moved 4.6 south;
	-- run 3 made single, its north face only, its back 3.1 from the front walkway
	rackRun(wh, -544, -481, -543, -539, 11) -- against the north wall
	rackRun(wh, -544, -481, -523.4, -515.4, 12)
	rackRun(wh, -544, -481, -499.8, -495.8, 13)
	for _, z in { -538.6, -523.8, -515.0, -500.2 } do
		WB.rect(wh, "AisleLine", -544, z - 0.15, -481, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow)
	end
	WB.rect(wh, "StagingLine", -480.15, B.z0 + 1, -479.85, FRONT.z0 - 1, FLOOR, FLOOR + 0.02, L.yellow)
	-- dock staging: a lane marked in front of each door, loads waiting at the open docks
	local st = WB.model(wh, "Staging")
	-- (2026-12-17, correction P3) two marked places in each lane (white: a back line and the line
	-- between them): 1.4 apart, their centres 2.4 either side of the lane's centre, 1.0 in from the
	-- leveler (the levelers run x -459 .. -453). The loads wait in the places of docks 1 and 2
	for i, c in DOCKS do
		for _, z in { c - 4.5, c + 4.5 } do WB.rect(st, "LaneLine", -466, z - 0.15, B.x1 - 1, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow) end
		WB.rect(st, "LaneLine", -466.3, c - 4.5, -466, c + 4.5, FLOOR, FLOOR + 0.02, L.yellow)
		WB.rect(st, "PlaceLine", -464.35, c - 4.2, -464.2, c + 4.2, FLOOR, FLOOR + 0.02, L.paint)
		WB.rect(st, "PlaceLine", -464.2, c - 0.075, -460, c + 0.075, FLOOR, FLOOR + 0.02, L.paint)
		if i <= 2 then
			floorLoad(st, r, -464, c - 4.1, -460, c - 0.7)
			floorLoad(st, r, -464, c + 0.7, -460, c + 4.1)
		end
	end
	-- (12.3 review) the shared forklift and pallet jack (CPKit; decorative until forklift work arrives)
	-- parked in a marked bay between docks 2 and 3, forks to the wall: clear of the aisles, the cross
	-- aisle, the staff door and the dock lanes (the bay is where forklift work will start and end)
	WB.rect(st, "ParkingLine", -466.3, -518.5, -466, -514.5, FLOOR, FLOOR + 0.02, L.yellow)
	local ps = WB.rect(st, "ParkingSign", -453.2, -518.1, -453.0, -514.9, 8.8, 10.6, { color = rgb(234, 178, 28) })
	WB.signText(ps, Enum.NormalId.Left, "FORKLIFT\nPARKING", BRAND, rgb(26, 26, 28), 40)
	CPKit.forklift(st, CFrame.lookAt(V(-459.95, FLOOR, -516.5), V(-440, FLOOR, -516.5)))
	-- (2026-12-17, correction P3) the pallet jack in its own marked spot by the wall between docks 1
	-- and 2 (it stood in the cross aisle), its forks to the aisle, 0.4 clear of both lanes' lines
	local JZ = (DOCKS[1] + DOCKS[2]) / 2
	CPKit.palletJack(st, CFrame.lookAt(V(-456.1, FLOOR, JZ), V(-466, FLOOR, JZ)))
	for _, s in { { -460.6, JZ - 1.45, -453.9, JZ - 1.3 }, { -460.6, JZ + 1.3, -453.9, JZ + 1.45 }, { -460.6, JZ - 1.3, -460.45, JZ + 1.3 }, { -454.05, JZ - 1.3, -453.9, JZ + 1.3 } } do
		WB.rect(st, "JackSpotLine", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, L.yellow)
	end
	CPKit.palletStack(st, CFrame.new(-476, FLOOR, -540.8), 6) -- empty pallets against the north wall
	-- the sorting line: two tables of crates and a roller conveyor
	local so = WB.model(wh, "Sorting")
	WB.rect(so, "Table", -479, -495.5, -467, -492.5, 3.4, 3.6, METAL)
	for _, x in { -478.6, -467.6 } do WB.rect(so, "TableLegs", x - 0.2, -495.3, x + 0.2, -492.7, FLOOR, 3.4, METAL) end
	WB.rect(so, "Conveyor", -479, -498.2, -467, -496.6, 3.0, 3.3, DARK)
	WB.rect(so, "ConveyorRollers", -479, -498.0, -467, -496.8, 3.3, 3.35, METAL)
	for _, x in { -478.6, -467.6 } do WB.rect(so, "ConveyorLegs", x - 0.2, -498, x + 0.2, -496.8, FLOOR, 3.0, DARK) end
	for k, kind in { "CrateApples", "CrateGreens", "CrateOranges", "CrateLemons" } do
		Scene.place(so, kind, CFrame.new(-479 + k * 2.6, 3.6, -494) * CFrame.Angles(0, r:NextNumber(-0.2, 0.2), 0))
	end
	for x = -477.5, -469, 3 do crate(so, r, V(x, 3.35, -497.4)) end
	-- (2026-12-17, correction P2) the floor scale by the table's south side: it stood in door 4's lane,
	-- leaving the lane 5.0 deep before it; the lane is now clear for its full 13
	WB.rect(so, "Scale", -469, -491.9, -467, -489.9, FLOOR, FLOOR + 0.3, METAL)
	WB.rect(so, "ScaleDisplay", -468.2, -492.1, -467.8, -491.7, FLOOR + 0.3, 4.6, DARK)
	-- (2026-12-17, correction P1) marked walkways, green, with white zebra bars where forklifts cross:
	-- from the west staff door along the front block's wall, past the order-pickup hall's doorway, to
	-- the sorting line (bars where forklifts turn at the racks' west end); and from the north staff
	-- door along the north wall to the dock wall, 0.65 from lane 1 (bars across the cross aisle)
	local GREEN_WALK = { color = rgb(40, 158, 88), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	local wk = WB.model(wh, "Walkway")
	for _, s in { { -550.9, -492.7, -481.0, -491.1 }, { -550.9, -500.0, -549.3, -492.7 }, { -470.0, -542.9, -453.1, -541.3 } } do
		WB.rect(wk, "Walk", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, GREEN_WALK)
	end
	for k = 0, 6 do
		local x, z = -550.4 + k, -499.5 + k
		WB.rect(wk, "Zebra", x - 0.25, -492.5, x + 0.25, -491.3, FLOOR + 0.02, FLOOR + 0.03, L.paint)
		WB.rect(wk, "Zebra", -550.7, z - 0.25, -549.5, z + 0.25, FLOOR + 0.02, FLOOR + 0.03, L.paint)
	end
	for k = 0, 3 do WB.rect(wk, "Zebra", -469.75 + k, -542.7, -469.25 + k, -541.5, FLOOR + 0.02, FLOOR + 0.03, L.paint) end
	-- the van and courier bay: a marked bay, courier bikes, the packing bench
	local vb = WB.model(m, "VanBay")
	WB.rect(vb, "BayLine", -474, VAN.z0 - 0.15, B.x1 - 1, VAN.z0 + 0.15, FLOOR, FLOOR + 0.02, L.yellow)
	WB.rect(vb, "BayLine", -474, VAN.z1 - 0.15, B.x1 - 1, VAN.z1 + 0.15, FLOOR, FLOOR + 0.02, L.yellow)
	WB.rect(vb, "BayLine", -474.3, VAN.z0, -474, VAN.z1, FLOOR, FLOOR + 0.02, L.yellow)
	for _, z in { -478, -474.5 } do bikeHoop(vb, V(-489.2, FLOOR, z)) end -- clear of the staff passage
	bike(vb, "Bicycle", V(-488.4, FLOOR, -478), true)
	WB.rect(vb, "PackingBench", -482, -471.6, -466, -469.2, 3.4, 3.6, WOOD)
	for _, x in { -481.6, -466.4 } do WB.rect(vb, "BenchLegs", x - 0.2, -471.4, x + 0.2, -469.4, FLOOR, 3.4, DARK) end
	for x = -480.5, -468, 3.1 do crate(vb, r, V(x, 3.6, -470.4)) end
	-- the pickup cage: a mesh-sided cage of picked courier orders, its gate to the bay shut and latched
	-- (2026-12-22: left open, the gate made a dead-end pocket on the line from the van door to the
	-- sorting hall, where QA's walker stalled; Executive Development's routine fix)
	local cage = WB.model(vb, "PickupCage")
	local MESH = { color = rgb(70, 74, 78), finish = Build.Finish.Metal, transparency = 0.7 }
	for _, p in { { -487, -489.6 }, { -478, -489.6 }, { -487, -486.4 }, { -478, -486.4 } } do
		WB.rect(cage, "Post", p[1] - 0.15, p[2] - 0.15, p[1] + 0.15, p[2] + 0.15, FLOOR, 8.0, DARK)
	end
	WB.rect(cage, "Mesh", -487, -489.65, -478, -489.55, FLOOR + 0.3, 8.0, MESH)
	WB.rect(cage, "Mesh", -487.05, -489.6, -486.95, -486.4, FLOOR + 0.3, 8.0, MESH)
	WB.rect(cage, "Mesh", -478.05, -489.6, -477.95, -486.4, FLOOR + 0.3, 8.0, MESH)
	WB.rect(cage, "Mesh", -487, -486.45, -481, -486.35, FLOOR + 0.3, 8.0, MESH)
	-- the gate: a mesh panel hung from the corner post, a stile at its closing edge, a latch on the bay side
	WB.rect(cage, "Gate", -481, -486.45, -478, -486.35, FLOOR + 0.3, 8.0, MESH)
	WB.rect(cage, "GateStile", -481.1, -486.5, -480.9, -486.3, FLOOR + 0.3, 7.9, DARK)
	WB.rect(cage, "GateLatch", -480.85, -486.3, -480.45, -486.15, 4.0, 4.3, DARK)
	WB.rect(cage, "TopRail", -487, -489.65, -478, -486.35, 7.9, 8.1, DARK)
	for x = -485.8, -482, 2.4 do crate(cage, r, V(x, FLOOR, -488)) end
	local tag = WB.rect(cage, "Sign", -486.5, -486.3, -481.5, -486.25, 6.2, 7.4, GREEN)
	WB.signText(tag, Enum.NormalId.Back, "ORDERS FOR PICKUP", BRAND, WHITE_TEXT, 40)
	local cs = WB.rect(vb, "CourierSign", FRONT.x1, -480.5, FRONT.x1 + 0.2, -473.5, 10.4, 12.0, GREEN)
	WB.signText(cs, Enum.NormalId.Right, "COURIER PICKUP", BRAND, WHITE_TEXT, 40)
	-- the front block: reception, offices and the order-pickup hall
	local fb = WB.model(m, "FrontBlock")
	wall(fb, "Partition", false, FRONT.z0, B.z1 - 1, -528, -527.6, FLOOR, 10.4, { { -477, -473, FLOOR, 8.4 } }, INWALL)
	wall(fb, "GlassPartition", true, B.x0 + 1, -528, -484.2, -484, FLOOR, 10.4, { { -533, -530, FLOOR, 8.4 } }, GLASS)
	for _, x in { -547, -542, -537, -533, -530 } do WB.rect(fb, "PartitionPost", x - 0.1, -484.3, x + 0.1, -483.9, FLOOR, 10.4, DARK) end
	WB.rect(fb, "PartitionHead", B.x0 + 1, -484.3, -528, -483.9, 8.4, 8.6, DARK)
	WB.rect(fb, "Ceiling", B.x0 + 1, FRONT.z0, FRONT.x1 - 1, B.z1 - 1, 10.32, 10.4, INWALL)
	WB.rect(fb, "TileFloor", B.x0 + 1, FRONT.z0, FRONT.x1 - 1, B.z1 - 1, FLOOR, FLOOR + 0.04, { color = rgb(200, 198, 192), finish = { material = Enum.Material.CeramicTiles } })
	for _, p in { { -540, -476 }, { -540, -487 }, { -511, -475 }, { -511, -486 } } do
		local lp = WB.rect(fb, "LightPanel", p[1] - 2, p[2] - 1, p[1] + 2, p[2] + 1, 10.24, 10.32, { color = rgb(252, 250, 244), finish = { material = Enum.Material.Neon }, shadow = false })
		light(lp, nil, 0.8, 18)
	end
	-- reception: the desk, waiting chairs by the glass, a produce display, plants
	local rc = WB.model(fb, "Reception")
	WB.rect(rc, "Desk", -542, -480.4, -533, -479.0, FLOOR, 4.2, WOOD)
	WB.rect(rc, "DeskReturn", -542, -481.8, -540.6, -480.4, FLOOR, 4.2, WOOD)
	WB.rect(rc, "DeskTop", -542.2, -481.9, -532.8, -478.8, 4.2, 4.4, COPING)
	local dp = WB.rect(rc, "DeskPanel", -540.5, -479.02, -534.5, -478.95, 1.4, 3.8, GREEN)
	WB.signText(dp, Enum.NormalId.Back, "WB PRODUCE", BRAND, WHITE_TEXT, 40)
	WB.rect(rc, "Monitor", -538.5, -481.4, -536.5, -481.25, 4.4, 5.8, DARK)
	chair(rc, V(-537.5, FLOOR, -482.6), V(0, 0, 1), DARK)
	for _, z in { -478.5, -476, -473.5, -471 } do chair(rc, V(-549.6, FLOOR, z), V(1, 0, 0)) end
	WB.rect(rc, "DisplayTable", -537, -473.2, -531, -470.6, 2.8, 3.1, WOOD)
	for _, x in { -536.6, -531.4 } do WB.rect(rc, "DisplayLegs", x - 0.2, -473, x + 0.2, -470.8, FLOOR, 2.8, WOOD) end
	for k, kind in { "CrateApples", "CrateOranges", "CrateLemons" } do
		Scene.place(rc, kind, CFrame.new(-538 + k * 1.9, 3.1, -471.9))
	end
	Scene.place(rc, "HousePlant", CFrame.new(-550, FLOOR, -482.6), 0.75)
	Scene.place(rc, "HousePlant", CFrame.new(-529.4, FLOOR, -482.6), 0.75)
	-- (12.3 review) a hanging sign in front of the glass, so the lettering is clear of the partition's frames
	local rs = WB.rect(rc, "Sign", -541, -483.3, -534, -483.0, 6.6, 8.0, { color = rgb(236, 232, 220) })
	WB.rect(rc, "SignEdge", -541.1, -483.34, -533.9, -482.96, 6.5, 6.6, DARKGREEN)
	WB.signText(rs, Enum.NormalId.Back, "RECEPTION", SERIF, rgb(34, 70, 46), 40)
	for _, x in { -539.5, -535.5 } do WB.rect(rc, "SignRod", x - 0.05, -483.2, x + 0.05, -483.1, 8.0, 10.32, DARK) end
	-- offices behind the glass
	local of = WB.model(fb, "Offices")
	desk(of, -546, -486.6, false)
	desk(of, -538.5, -486.6, false)
	WB.rect(of, "Cabinet", -534.6, -489.8, -532.6, -487.6, FLOOR, 5.2, METAL)
	-- the order-pickup hall: the counter, picked orders on shelves behind, a hanging sign
	local pk = WB.model(fb, "OrderPickup")
	WB.rect(pk, "Counter", -525, -481.2, -497, -479.6, FLOOR, 4.0, WOOD)
	WB.rect(pk, "CounterBand", -525, -479.62, -497, -479.5, 3.2, 3.9, GREEN)
	WB.rect(pk, "CounterTop", -525.2, -481.4, -496.8, -479.3, 4.0, 4.25, METAL)
	WB.rect(pk, "Kick", -525, -479.65, -497, -479.55, FLOOR, 1.2, DARK)
	WB.rect(pk, "Scale", -503, -481, -501, -479.8, 4.25, 4.55, METAL)
	WB.rect(pk, "CardReader", -506.5, -480.6, -505.9, -480.0, 4.25, 4.9, DARK)
	for k, kind in { "CrateGreens", "CrateApples" } do
		Scene.place(pk, kind, CFrame.new(-521 + k * 2.4, 4.25, -480.4))
	end
	shelving(pk, r, -526, -518, -489.8, -487.8)
	shelving(pk, r, -505, -497, -489.8, -487.8)
	local hs = WB.rect(pk, "HangingSign", -518, -480.7, -504, -480.3, 7.4, 9.0, GREEN)
	WB.signText(hs, Enum.NormalId.Back, "ORDER PICKUP", BRAND, WHITE_TEXT, 40)
	WB.signText(hs, Enum.NormalId.Front, "ORDERS READY", BRAND, WHITE_TEXT, 40)
	for _, x in { -516, -506 } do WB.rect(pk, "SignRod", x - 0.05, -480.55, x + 0.05, -480.45, 9.0, 10.4, DARK) end
	WB.bench(pk, V(-498, FLOOR, -471.2), V(-498, FLOOR, -480))
	-- strip curtains in the doorways to the warehouse
	for k = 0, 4 do
		WB.rect(pk, "Strip", -514 + k * 1.4 + 0.04, FRONT.z0 - 0.55, -512.6 + k * 1.4 - 0.04, FRONT.z0 - 0.45, FLOOR + 0.3, 9.6, STRIP)
	end
	-- service points (inert until a later milestone)
	local function servicePoint(x0, z0, x1, z1, service)
		local p = WB.rect(m, "ServicePoint", x0, z0, x1, z1, FLOOR, FLOOR + 6, GHOST)
		p.CanQuery = false
		p:SetAttribute("PlaceId", "WBProduce")
		p:SetAttribute("Service", service)
	end
	servicePoint(-542, -481, -532, -475, "Reception")
	servicePoint(-525, -479, -497, -472, "OrderPickup")
	servicePoint(-488, -486, -470, -474, "CourierPickup")
	servicePoint(-466, -541, -454, -492, "Deliveries")
	return m
end

----------------------------------------------------------------------------------------------------
-- The customers' cars (Level 12: Mr. Ortiz's Car-Trunk Orders, docs/gameplay/LEVEL_12_COMBINED_JOBS_PLAN.md
-- section 3): three of today's sedans and two of today's SUVs (ReplicatedStorage.Vehicles, as Premier's
-- lot; Julie, 2026-12-24: "why not use the same cars we already ahve?"), in the five stalls north of the
-- accessible one, which stays empty: it is the stall at z -474..-465 (the academy's corner moved it one
-- stall north: TransportAcademy.Streets). Backed in, trunk to the walkway, so nobody loads a car standing in the Loop. The lot is
-- 16 from the Loop to the walkway; the sedan is 15.65 long and the SUV 15.87, so each is centred between
-- the two: the walkway is 4 wide and stays clear (the route guide needs 3.5 of it).
-- Their pivot is on the ground between the wheels. They are placed by it, not by the model's box: the
-- invisible Root reaches 0.5 below the tyres, so a car put down by its box floats by that much.
-- The five colours are the ones that can't be mixed up: no silver (too near white), no burgundy (too near
-- red); green and red, the pair a colour-blind player may mix up, are never the same kind of car, and
-- the job card names both ("the green SUV").
-- Each car: OrderCar 1 to 5 from the south, ColorName, KindName, CardName, and two spots for the job:
-- LoadAt (where the player stands, on the walkway) and TrunkAt (where the box goes in).
----------------------------------------------------------------------------------------------------
local LOT = { x0 = -572, x1 = -556, y = 0.2 } -- the Loop's edge to the walkway's kerb
local LOAD_X = -554.2 -- the walkway's middle (x -556..-552), a little off the building
local CARS = {
	{ kind = "SUV", paint = "Green", color = "green", z = -478.5 },
	{ kind = "Sedan", paint = "White", color = "white", z = -487.5 },
	{ kind = "SUV", paint = "Charcoal", color = "black", z = -496.5 },
	{ kind = "Sedan", paint = "Red", color = "red", z = -505.5 },
	{ kind = "Sedan", paint = "Blue", color = "blue", z = -514.5 },
}
local TRUNK = { Sedan = 3.0, SUV = 3.2 } -- the box's height above the lot as it goes in
-- The Collider stops this much short of the trunk's end: with it closer than about 0.5, the wall's plinth
-- and the car leave the route planner too little walkway by the blue car, and it leads over the trunk.
local SHORT = 0.9

function Produce.customerCars()
	local library = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	local found = {}
	for _, kind in { "Sedan", "SUV" } do
		local src = library and library:FindFirstChild(kind)
		assert(src, "Produce CustomerCars: ReplicatedStorage.Vehicles has no " .. kind) -- (before the old ones go)
		found[kind] = src
	end
	local m = section("CustomerCars")
	for i, c in CARS do
		local car = found[c.kind]:Clone()
		car.Name = "OrderCar" .. i
		for _, d in car:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanTouch = false
				d.CanCollide = false -- (one Collider stands for the body, as on Premier's lot)
			elseif d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer") then
				d:Destroy() -- (a parked car is anchored: about 50 welds each it doesn't need)
			end
		end
		-- nose to the Loop (west); its middle on the stall's, its wheels on the asphalt
		local at = V((LOT.x0 + LOT.x1) / 2, LOT.y, c.z)
		car:PivotTo(CFrame.lookAt(at, at + V(-1, 0, 0)))
		local cf, size = car:GetBoundingBox() -- (turned with the car: Z is its length)
		assert(math.abs(cf.Position.X - at.X) + size.Z / 2 <= (LOT.x1 - LOT.x0) / 2, car.Name .. " is longer than the lot")
		local top = cf.Position.Y + size.Y / 2
		local body = Build.part(
			car,
			"Collider",
			V(size.X - 1.3, top - at.Y - 0.8, size.Z - 0.6 - SHORT),
			CFrame.lookAt(
				V(cf.Position.X - SHORT / 2, (top + at.Y) / 2, cf.Position.Z),
				V(cf.Position.X - 9, (top + at.Y) / 2, cf.Position.Z)
			),
			{ transparency = 1, collide = true, shadow = false }
		)
		body.CanQuery = false
		VK.paint(car, c.paint)
		local kindName = if c.kind == "SUV" then "SUV" else "sedan"
		for k, v in {
			Vehicle = c.kind,
			LibraryModel = c.kind,
			Parked = true,
			Operational = false,
			Role = "A customer's car (Car-Trunk Orders)",
			OrderCar = i,
			ColorName = c.color,
			KindName = kindName,
			CardName = "the " .. c.color .. " " .. kindName,
			LoadAt = V(LOAD_X, FLOOR, c.z),
			TrunkAt = V(LOT.x1 - 1, LOT.y + TRUNK[c.kind], c.z),
		} do
			car:SetAttribute(k, v)
		end
		car.Parent = m
	end
	print("[Produce] CustomerCars: 5 in the west lot")
	return m
end

local SECTIONS = {
	Site = Produce.site,
	Shell = Produce.shell,
	Docks = Produce.docks,
	Interior = Produce.interior,
	CustomerCars = Produce.customerCars,
}

function Produce.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	local m = f()
	return m, WB.finish(m)
end

Produce.B, Produce.WELL, Produce.DOCKS = B, WELL, DOCKS
return Produce
