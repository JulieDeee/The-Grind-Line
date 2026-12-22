--!nocheck
-- (Milestone 12.3f) Sawyer Lumber & Building Supply: the builders' merchant on plot 9 (Commerce Way,
-- between Westbridge Loop and the Service Road). Approved concept 2026-12-16: docs/world/westbridge/13
-- and 14 (tools/westbridge-plan/building-supplies.luau), "a timber builders' merchant":
--   the store (x -516..-452, z -854..-810): a cedar-clad showroom (west) and warehouse (east) on a
--   split-face block base under a long slate standing-seam roof with roof lights; an entrance porch
--   on glulam posts with the logo in its gable; the big SAWYER board on Commerce Way; two docks in a
--   truck well off the Service Road (WB Produce's standard), under an ochre-and-slate canopy.
--   the timber shed (x -564..-520, z -880..-844): glulam posts and timber trusses under a galvanised
--   roof over the drive-through lane, cantilever racks either side, a slatted cedar screen facing the
--   customer parking.
--   the drive-through lane (z -870..-854): one way, Westbridge Loop to the turning circle. Since the
--   build's clearance checks it is marked in two: vehicles z -864..-854, forklifts z -870..-864 (the
--   outdoor yard and the north racks open off the forklift lane); forklifts cross the vehicle lane
--   only at the yard door's marked crossing.
--   customer parking off Westbridge Loop, the walkway and forecourt to the porch, the staff area and
--   bins beside the docks, the hedge and fence on the Linear Park.
-- Palette: honey cedar, ochre (the brand), slate, split-face block, galvanised steel, cream; the stock
-- itself: pine and brick red. Font: Roboto Condensed Bold (no other business uses it).
--   Site       the old apron and greybox set aside, the truck well, the lot, the walkway, forecourt,
--              lawn and pylon, the lane and yard surfaces, the staff area, bins, the bike rack, the
--              fence and hedge, trees and planting.
--   Yard       the timber shed, its racks and stock, the saw, the gatehouse and gate, the outdoor yard
--              (fencing, pavers, landscaping bays, bricks and blocks), lane markings, the exit gantry,
--              the forklift crossing, the yard forklift, a customer's pickup and trailer.
--   Shell      walls, roof and roof lights, gables, the porch, windows, doors, signs, the logo.
--   Docks      two docks: shelters, bumpers, levelers, doors, numbers, signals, the canopy, a truck.
--   Showroom   plumbing, electrical, building materials and contractor supplies; the contractor
--              service counter; the equipment rental counter; checkouts; office, staff room, WCs.
--   Warehouse  pallet racking, the order pickup cage, the drywall rack, shipment staging lanes, the
--              forklift bay, the parcel shelf, the service points.
-- Game safety: no JobType anywhere; the ServicePoints use the new, inert PlaceId "SawyerLumber";
-- workstations carry Station, StationNumber and Area for the jobs to come (attributes only: no
-- mechanics, pay or XP). Generated props: ServerStorage.GrindLineAssets Sawyer* (the utility trailer
-- is built from parts). Vehicles come from the master vehicle library (docs/world/VEHICLE_LIBRARY.md,
-- 2026-12-17): the 26-ft box truck (AcademyBoxTruck) and the game's pickup in Sawyer's colours
-- replaced the undersized PickupTruck and BoxTruck props, now retired. The refinement pass (2026-12-16) added the
-- recognizable displays from TradeProducts (faucets, the sink, fittings, the pipe bin, cable spools,
-- conduit, breaker panels, the switch board, power tools, toolboxes, hand tools), the drywall and
-- insulation stacks and the natural heaps; it is shared with the trade businesses to come. Grind Line Test ONLY; see README.md: Sawyer.build("Site"), then Yard,
-- Shell, Docks, Showroom, Warehouse. Site must run after CommercePark Aprons (it sets the plot's
-- apron aside and cuts the ground for the truck well).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit) -- the shared Commerce Park kit
local TP = require(script.Parent.TradeProducts) -- recognizable trade goods (shared)

local SW = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball

-- plan (world studs; north is -Z)
local STORE = { x0 = -516, x1 = -452, z0 = -854, z1 = -810 }
local SPLIT = -482 -- the showroom (west) | the warehouse (east)
local SHED = { x0 = -564, x1 = -520, z0 = -880, z1 = -844 }
local LANE = { x0 = -572, x1 = -417, z0 = -870, z1 = -854, fork = -864 } -- forklifts north of `fork`
local YARD = { x0 = -520, x1 = -432, z0 = -880, z1 = -870 } -- the outdoor yard
local WELL = { x0 = -452, x1 = -412, z0 = -844, z1 = -816, pad = -3.0, base = -3.4, rampAt = -432 }
local DOCKS = { -823, -837 } -- dock 1 (south), dock 2 (north): door centres (z), 9 wide
local LOT = { x0 = -572, x1 = -528, z0 = -844, z1 = -802 }
local AISLE = { z0 = -829, z1 = -816 }
local FLOOR, Y = 0.8, 0.2 -- the floor (level with the sidewalk); paving
local EAVE, RIDGE, RZ = 20, 26, -832 -- the store's roof
local SEAVE, SRIDGE, SRZ = 15, 21, -862 -- the shed's roof
local BASE = 3.5 -- the block base
local CHORD = 14.2 -- the shed trusses' bottom chord: 14 clear over the lane
local GLDOOR = { -853.5, -844.5, 11.6 } -- the ground-level door (z), its head
local STAFFDOOR = { -815, -811.5, 8.8 }
local YARDDOOR = { -472, -463, 12.8 } -- (x) on the north wall
local ENTRY = { -507, -501, 9.6, 12.4 } -- (x) the sliding doors, the transom's head
local PORCH = { x0 = -511, x1 = -497, z0 = -810, z1 = -802.6, beam = 13, gable = 14.6, top = 22.4 }
local INNER = { x0 = -515, x1 = -453, z0 = -853, z1 = -811 } -- inside the outer walls
local BACKROOMS = -848 -- the office, staff room and WCs: z -853..-848
local LIGHTS = 0 -- lights added (the budget is 16)
-- (Decision 3, 2026-12-20) the showroom's and warehouse's 8 ceiling lights, set like Junction's
-- high-bays (2.2, range 60, 120°) so the store isn't dark inside; the fixture by the counter a little lower
local INSIDE_LIGHT = { brightness = 2.2, counter = 2.0, range = 60, angle = 120 }

local BRAND = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
local CREAM_T = rgb(242, 232, 208)
local SLATE_T = rgb(59, 70, 78)
local OCHRE_T = rgb(214, 152, 50)
local WHITE_T = rgb(250, 250, 246)

-- looks
local CEDAR = { color = rgb(196, 146, 100), finish = { material = Enum.Material.WoodPlanks } } -- (no custom cedar material: generation was unavailable)
local CEDARD = { color = rgb(143, 102, 64), finish = Build.Finish.Wood } -- posts
local GLULAM = { color = rgb(204, 160, 108), finish = Build.Finish.Wood }
local BOARD = { color = rgb(185, 135, 90), finish = Build.Finish.Hardwood } -- slats, fence boards, soffits
local BLOCK = { color = rgb(176, 169, 157), finish = { material = Enum.Material.Brick } }
local OCHRE = { color = rgb(201, 139, 38) }
local OCHREM = { color = rgb(201, 139, 38), finish = Build.Finish.Metal }
local SLATE = { color = rgb(59, 70, 78) }
local SLATEM = { color = rgb(59, 70, 78), finish = Build.Finish.Metal }
local ROOF = { color = rgb(78, 88, 96), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local GALV = { color = rgb(176, 182, 186), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local DECK = { color = rgb(232, 214, 176), finish = Build.Finish.Hardwood } -- the roof's timber lining
local GLASS = { color = rgb(157, 183, 198), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(157, 183, 198), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local SKY = { color = rgb(214, 228, 236), finish = Build.Finish.Glass, transparency = 0.45, reflectance = 0.08, shadow = false }
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } }
local YARDC = { color = rgb(150, 152, 156), finish = { material = Enum.Material.Concrete } }
local FLOORS = { color = rgb(170, 170, 168), finish = { material = Enum.Material.Concrete }, reflectance = 0.05 } -- polished
local FLOORW = { color = rgb(128, 134, 142), finish = { material = Enum.Material.Concrete }, reflectance = 0.03 }
local PAVERS = { color = rgb(201, 191, 168), finish = { material = Enum.Material.Pavement } }
local PAVERD = { color = rgb(160, 148, 128), finish = { material = Enum.Material.Pavement } }
local LINING = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster }
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SHELTER = { color = RUBBER.color, finish = RUBBER.finish, collide = false }
local SAFETY = { color = rgb(234, 188, 34) }
local JOINT = { color = rgb(198, 202, 200), finish = Build.Finish.Metal, shadow = false }
local TINT = { color = rgb(70, 92, 104), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.25 }
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local MESH = { color = rgb(70, 74, 78), finish = Build.Finish.Metal, transparency = 0.65 } -- the cage's wire mesh
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, shadow = false }
local AMBER = { color = rgb(255, 170, 40), finish = { material = Enum.Material.Neon }, shadow = false }
local PALLET = { color = rgb(176, 138, 92), finish = Build.Finish.Wood }
local PAINT = L.paint
local YPAINT = L.yellow
local GREEN_WALK = { color = rgb(64, 140, 90), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
-- the stock: lumber (generated wood images: boards from the side, board ends), sheet goods, bricks
local function wood(variant, c) return { color = c, finish = { material = Enum.Material.Wood, variant = variant } } end
local LUMBER = { side = wood("GL_SWLumberSide", rgb(255, 246, 226)), ends = wood("GL_SWLumberEnds", rgb(255, 246, 226)) }
local TREATED = { side = wood("GL_SWLumberSide", rgb(196, 206, 150)), ends = wood("GL_SWLumberEnds", rgb(196, 206, 150)) }
local BEAMS = { side = wood("GL_SWLumberSide", rgb(236, 214, 176)), ends = wood("GL_SWLumberEnds", rgb(236, 214, 176)) }
local DECKING = { side = wood("GL_SWLumberSide", rgb(206, 150, 112)), ends = wood("GL_SWLumberEnds", rgb(206, 150, 112)) }
local PLYWOOD = { color = rgb(222, 190, 136), finish = Build.Finish.Wood }
local OSB = { color = rgb(196, 152, 92), finish = { material = Enum.Material.Wood } }
local PRIMED = { color = rgb(238, 234, 224) }
local BRICKS = { color = rgb(160, 74, 54), finish = { material = Enum.Material.Brick } }
local CBLOCKS = { color = rgb(156, 156, 152), finish = { material = Enum.Material.Concrete } }
local WRAP = { color = rgb(236, 240, 242), finish = { material = Enum.Material.Plastic }, transparency = 0.35 }
-- the departments' products (generated images, one per department)
local function prod(variant, base, c) return { color = c or rgb(255, 255, 255), finish = { material = base, variant = variant }, collide = false } end
local PLUMB = prod("GL_SWPlumbing", Enum.Material.Plastic)
local ELECTRIC = prod("GL_SWElectrical", Enum.Material.Plastic)
local FASTENERS = prod("GL_SWFasteners", Enum.Material.Cardboard)
local TOOLS = prod("GL_SWTools", Enum.Material.Plastic)
local PEG = { color = rgb(200, 196, 188), finish = { material = Enum.Material.SmoothPlastic } }
local SHELF = { color = rgb(214, 216, 218), finish = Build.Finish.Metal }
-- small decor: no collision, no shadow
local function deco(c, mat) return { color = c, finish = { material = mat or Enum.Material.SmoothPlastic }, collide = false, shadow = false } end

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("SawyerLumber") or Build.model(cp, "SawyerLumber", {
		Business = "Sawyer Lumber & Building Supply",
		Site = 9,
		SiteName = "Building supplies",
		Suppliers = "Brightwater Linen (uniforms); sells to Hartwell", -- (attribute text: 50 at most)
		PlannedJobType = "BuildingSupplies", -- inert until a later milestone (never JobType)
		PlannedAddress = "Commerce Way and the Service Road",
		Ownable = true, -- business ownership comes later
	})
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(r, name)
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end

-- A world box between two corners (in either order).
local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

-- A generated prop from ServerStorage.GrindLineAssets, its base centred at `at`, its front facing
-- `facing`. mode: "solid", "soft" (walk-through) or "tiny" (walk-through, no shadow). `fit`: scale it
-- so its widest side is that many studs.
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
local function prop(parent, kind, at, facing, scale, mode, fit)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	if not src then
		warn("[Sawyer] missing asset " .. kind)
		return nil
	end
	local m = src:Clone()
	if fit then
		local _, s0 = m:GetBoundingBox()
		scale = fit / math.max(s0.X, s0.Z)
	end
	if scale and scale ~= 1 then m:ScaleTo(m:GetScale() * scale) end
	local boxCF, size = m:GetBoundingBox()
	local off = m:GetPivot():ToObjectSpace(boxCF)
	m:PivotTo(CFrame.lookAt(at, at + facing) * CFrame.new(0, size.Y / 2, 0) * off:Inverse())
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = mode == "solid"
			d.CanTouch = false
			if mode == "tiny" then d.CastShadow = false end
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m
end

local words

-- The game's pickup (the master vehicle library's standard pickup: ReplicatedStorage.Vehicles.Pickup,
-- 20.15 long), anchored, no seats or scripts, in Sawyer's slate with the name on its front doors in
-- ochre; its rear bumper at `rearAt` (on the ground), its front facing `facing`. One invisible box
-- collides.
local function pickup(parent, rearAt, facing)
	local vs = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	local src = vs and vs:FindFirstChild("Pickup")
	if not src then
		warn("[Sawyer] missing the game's pickup")
		return nil
	end
	local v = src:Clone()
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			if d:GetAttribute("Paint") then d.Color = SLATE.color end
		elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") or d:IsA("Seat") then
			d:Destroy()
		end
	end
	v:PivotTo(CFrame.lookAt(rearAt, rearAt + facing)) -- its pivot is its tyres' bottom
	local cf, size = v:GetBoundingBox()
	local back = (cf.Position - rearAt):Dot(facing) - size.Z / 2
	v:PivotTo(v:GetPivot() - facing * back)
	v.Name = "Pickup"
	v:SetAttribute("Vehicle", "Standard pickup")
	v:SetAttribute("Livery", "Sawyer Lumber & Building Supply")
	v:SetAttribute("Operational", false)
	v.Parent = parent
	cf, size = v:GetBoundingBox()
	local side = facing:Cross(V(0, 1, 0))
	local col = Build.part(v, "PickupCollider", V(size.X - 1.3, size.Y - 1.0, size.Z - 0.6), cf * CFrame.new(0, 0.2, 0), { transparency = 1, collide = true, shadow = false })
	col.CanQuery = false
	for _, n in { "LF_door", "RF_door" } do
		local door = v:FindFirstChild(n, true)
		if door then
			local out = (door.Position - cf.Position):Dot(side) > 0 and side or -side
			local at = door.Position + out * (math.abs(door.CFrame:VectorToObjectSpace(out).X) * door.Size.X / 2 + 0.06) + V(0, 0.15, 0)
			local card = Build.part(v, "DoorName", V(3.0, 1.3, 0.02), CFrame.lookAt(at, at + out), { transparency = 1, collide = false, shadow = false })
			card.CanQuery = false
			words(card, Enum.NormalId.Front, {
				{ "SAWYER", OCHRE_T, 0.02, 0.62 },
				{ "LUMBER & BUILDING SUPPLY", WHITE_T, 0.66, 0.98 },
			}, 60)
		end
	end
	return v
end

-- Lettering on a part's face: rows { text, colour, top, bottom (fractions), x0 =, x1 =, align = }.
function words(part, face, rows, pps)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps or 40
	gui.LightInfluence = 0.6
	gui.Parent = part
	for _, r in rows do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		local x0, x1 = r.x0 or 0.04, r.x1 or 0.96
		l.Position = UDim2.fromScale(x0, r[3])
		l.Size = UDim2.fromScale(x1 - x0, r[4] - r[3])
		l.FontFace = BRAND
		l.TextScaled = true
		l.TextWrapped = true
		l.Text = r[1]
		l.TextColor3 = r[2]
		l.TextXAlignment = r.align or Enum.TextXAlignment.Center
		l.Parent = gui
	end
	return gui
end
local FACE = { S = Enum.NormalId.Back, N = Enum.NormalId.Front, E = Enum.NormalId.Right, W = Enum.NormalId.Left }
local OUT = { S = V(0, 0, 1), N = V(0, 0, -1), E = V(1, 0, 0), W = V(-1, 0, 0) }

-- A board with one line of lettering on the given faces ("S", "N", "E", "W").
local function board(parent, name, x0, z0, x1, z1, y0, y1, look, faces, text, colour, pps)
	local b = R(parent, name, x0, z0, x1, z1, y0, y1, look)
	for _, f in faces do words(b, FACE[f], { { text, colour, 0.1, 0.9 } }, pps) end
	return b
end

-- The logo: a rounded-square badge with a carpenter's square round three stacked boards, mounted on
-- a face looking along `n` (horizontal), centred at `at`, `s` studs across.
local function logo(parent, at, n, s, bg, square, boards)
	local m = WB.model(parent, "Logo")
	local up = V(0, 1, 0)
	local right = up:Cross(n)
	local cf = CFrame.fromMatrix(at, right, up, n)
	local function piece(name, a0, a1, h0, h1, d0, d1, look)
		box(m, name, cf, V(a0 * s, h0 * s, d0), V(a1 * s, h1 * s, d1), look)
	end
	piece("Badge", -0.5, 0.5, -0.5, 0.5, 0, 0.2, bg)
	piece("BadgeEdge", -0.46, 0.46, -0.46, 0.46, 0.2, 0.24, bg)
	for _, b in { { 0.04, 0.14 }, { -0.09, 0.01 }, { -0.22, -0.12 } } do
		piece("Board", -0.12, 0.3, b[1], b[2], 0.2, 0.3, boards)
	end
	piece("SquareBlade", -0.34, -0.2, -0.34, 0.36, 0.2, 0.34, square)
	piece("SquareTongue", -0.2, 0.36, -0.34, -0.2, 0.2, 0.34, square)
	return m
end

-- A sloped slab under the line from (za, ya) to (zb, yb) (a roof's top surface), x0..x1 wide,
-- `thick` thick, `drop` below the line.
local function slab(parent, name, x0, x1, za, ya, zb, yb, thick, look, drop)
	local a, b = V((x0 + x1) / 2, ya, za), V((x0 + x1) / 2, yb, zb)
	local len = (b - a).Magnitude
	local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -(drop or 0) - thick / 2, 0)
	return Build.part(parent, name, V(x1 - x0, thick, len), cf, look)
end

-- A rod from a to b (not vertical), square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- Glazing in a wall opening: the pane set back, a slate frame, mullions; door = frame only.
local function glazing(parent, f, a0, a1, y0, y1, bars, door)
	if not door then onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, GLASS) end
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, SLATEM)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, SLATEM)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, SLATEM)
	if not door then
		onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, SLATEM)
		onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.3, y0, -0.7, 0.3, SLATEM)
		for k = 1, bars or 0 do
			local a = a0 + k * (a1 - a0) / (bars + 1)
			onFace(parent, f, "Mullion", a - 0.12, a + 0.12, y0, y1, -0.7, -0.3, SLATEM)
		end
	end
end

-- A light (the budget is 16, none casting shadows).
local function lamp(part, face, brightness, range)
	LIGHTS += 1
	return light(part, face, brightness, range, rgb(255, 242, 222))
end

-- (gameplay-ready) a workstation names itself for the jobs to come
local function station(inst, kind, n, area, extra)
	if not inst then return nil end
	inst:SetAttribute("Station", kind)
	if n then inst:SetAttribute("StationNumber", n) end
	inst:SetAttribute("Area", area)
	for k, v in extra or {} do inst:SetAttribute(k, v) end
	return inst
end

local function servicePoint(parent, x0, z0, x1, z1, service, y)
	local p = R(parent, "ServicePoint", x0, z0, x1, z1, y or FLOOR, (y or FLOOR) + 6, GHOST)
	p.CanQuery = false
	p:SetAttribute("PlaceId", "SawyerLumber")
	p:SetAttribute("Service", service)
	return p
end

-- A painted strip on the paving from a to b (y ignored).
local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- A painted arrow pointing along +X or -X (dir), its tail at x, on the line z.
local function arrow(parent, x, z, dir, look)
	local m = WB.model(parent, "Arrow")
	paint(m, V(x, 0, z), V(x + dir * 5, 0, z), 0.8, look)
	local tip = V(x + dir * 7.5, Y + 0.02, z)
	WB.triangle(m, "Head", tip, V(x + dir * 5, Y + 0.02, z - 1.6), V(x + dir * 5, Y + 0.02, z + 1.6), 0.03, look or PAINT)
	return m
end

-- The white wheelchair symbol in an accessible stall (CommercePark's), its top towards `up`.
local function wheelchairSymbol(parent, x, z, up)
	local m = WB.model(parent, "WheelchairSymbol")
	local s = 1.2
	local right = V(-up.Z, 0, up.X)
	local function at(u, v) return V(x, 0, z) + up * (u * s) + right * (v * s) end
	WB.disc(m, "Wheel", at(-0.9, -0.1), 1.75 * s, Y + 0.02, Y + 0.06, PAINT)
	WB.disc(m, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y + 0.02, Y + 0.08, BLUE)
	WB.disc(m, "Head", at(2.6, -0.5), 0.5 * s, Y + 0.02, Y + 0.1, PAINT)
	WB.strip(m, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, Y + 0.02, Y + 0.1, PAINT)
	WB.strip(m, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, Y + 0.02, Y + 0.1, PAINT)
	WB.strip(m, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, Y + 0.02, Y + 0.1, PAINT)
	WB.strip(m, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, Y + 0.02, Y + 0.1, PAINT)
	return m
end

-- A wedge ramp from height y0 up to y1 over (x0..x1, z0..z1), rising towards `dir` ("E","W","N","S").
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, dir, look)
	local w, d = x1 - x0, z1 - z0
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	-- a WedgePart is tallest at its back (+Z) end and slopes down to its front (-Z); turn it so the
	-- tall end faces `dir` (checked by raycast: low end at y0, high end at y1)
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function SW.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/09 Building supplies"), "CommercePark")
	WB.setAside(greybox("Sites/09 Lumber yard"), "CommercePark")
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	-- the plain apron poured for the greybox: the lot, forecourt, store and staff area replace it
	local aprons = cp and cp:FindFirstChild("Aprons")
	if aprons then
		for _, a in aprons:GetChildren() do
			local s = a:FindFirstChild("Slab")
			if s and math.abs(s.Position.X + 492) < 1 and math.abs(s.Position.Z + 813) < 1 then
				a.Name = "Apron09"
				WB.setAside(a, "CommercePark")
			end
		end
	end
	m:SetAttribute("PartsCut", K.cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Sawyer truck well"))
	SW.cutCircle()

	-- the truck well (WB Produce's standard): a level pad at the docks, a ramp up to the Service Road,
	-- retaining walls with rails
	local w = WB.model(m, "TruckWell")
	WB.rect(w, "Pad", WELL.x0, WELL.z0 + 1, WELL.rampAt, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.rampAt, WELL.z0 + 1, WELL.x1, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	ramp(w, "Ramp", WELL.rampAt, WELL.z0 + 1, WELL.x1, WELL.z1 - 1, WELL.pad, Y, "E", CONCRETE)
	WB.rect(w, "DockFace", STORE.x1 - 1, WELL.z0 + 1, STORE.x1 + 0.04, WELL.z1 - 1, WELL.base, 0.02, CONCRETE)
	WB.rect(w, "Drain", WELL.x0 + 2, WELL.z0 + 3, WELL.x0 + 2.8, WELL.z1 - 3, WELL.pad, WELL.pad + 0.03, DARK)
	local mid = (DOCKS[1] + DOCKS[2]) / 2
	WB.rect(w, "LaneLine", WELL.x0 + 1, mid - 0.15, WELL.rampAt, mid + 0.15, WELL.pad, WELL.pad + 0.02, YPAINT)
	for _, z in { WELL.z0, WELL.z1 - 1 } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, Y + 0.6, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, WELL.x1, z + 1, Y + 0.6, Y + 0.64, YPAINT)
		for x = WELL.x0 + 4, WELL.x1 - 2, 9 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, Y + 0.6, Y + 4.0, SAFETY)
		end
		for _, y in { 2.4, 4.0 } do
			WB.rect(w, "Rail", WELL.x0 + 4, z + 0.35, WELL.x1 - 2, z + 0.65, Y + y - 0.15, Y + y + 0.15, SAFETY)
		end
	end
	WB.noGrass(w, WELL.x0, WELL.z0, WELL.x1, WELL.z1)

	-- paving: the lane and the yard strip (asphalt, running under the turning circle's slightly
	-- higher disc), the corner splay at the lane's mouth, concrete under the racks and the outdoor yard
	local pv = WB.model(m, "Paving")
	WB.rect(pv, "Lane", LANE.x0, LANE.z0, LANE.x1, LANE.z1, 0, Y, L.asphalt)
	WB.rect(pv, "YardStrip", STORE.x1, LANE.z1, LANE.x1, WELL.z0, 0, Y, L.asphalt)
	WB.rect(pv, "MouthSplay", LANE.x0, LANE.z1, SHED.x0, LOT.z0, 0, Y, L.asphalt)
	WB.rect(pv, "RackPadNorth", SHED.x0, SHED.z0, YARD.x1, LANE.z0, 0, Y, YARDC)
	WB.rect(pv, "RackPadSouth", SHED.x0, LANE.z1, SHED.x1, SHED.z1, 0, Y, YARDC)
	WB.rect(pv, "GatehousePad", LANE.x0, SHED.z0, SHED.x0, LANE.z0, 0, Y, YARDC)
	WB.rect(pv, "PlazaStrip", SHED.x1, LANE.z1, STORE.x0, SHED.z1, 0, Y, YARDC)
	WB.rect(pv, "Lot", LOT.x0, LOT.z0, LOT.x1, LOT.z1, 0, Y, L.asphalt)
	WB.rect(pv, "StaffArea", STORE.x1, WELL.z1, WELL.x1, -791, 0, Y, L.asphalt)
	WB.rect(pv, "Verge", YARD.x1, YARD.z0, LANE.x1, YARD.z1, 0, 0.25, L.lawn)
	WB.noGrass(pv, LANE.x0, SHED.z0, LANE.x1, -791)

	-- the walkway (the parking to the porch), the forecourt (Commerce Way to the porch), all at the
	-- floor's level; curb ramps where the parking aisle's crossing and the accessible stalls meet it
	local wk = WB.model(m, "Walks")
	for _, r in {
		{ -519.5, -847, -516, -843.5 }, -- to the staff gate between the shed and the store
		{ -528, -843.5, -516, -825 }, { -525.5, -825, -516, -820 }, { -528, -820, -516, -815 }, { -525.5, -815, -516, -810 },
		{ -528, -810, STORE.x1, -791 },
	} do
		WB.rect(wk, "Pavers", r[1], r[2], r[3], r[4], 0, FLOOR, PAVERS)
	end
	ramp(wk, "CurbRamp", -528, -825, -525.5, -820, Y, FLOOR, "E", PAVERS)
	ramp(wk, "CurbRamp", -528, -815, -525.5, -810, Y, FLOOR, "E", PAVERS)
	WB.rect(wk, "PorchBand", PORCH.x0, PORCH.z0, PORCH.x1, PORCH.z1, FLOOR, FLOOR + 0.02, PAVERD)
	WB.rect(wk, "LotCurb", LOT.x0, LOT.z0 + 1, LOT.x0 + 0.6, AISLE.z0, 0, 0.6, CONCRETE)
	WB.rect(wk, "LotCurb", LOT.x0, AISLE.z1, LOT.x0 + 0.6, LOT.z1, 0, 0.6, CONCRETE)
	WB.rect(wk, "LotCurb", LOT.x0, LOT.z1, LOT.x1, LOT.z1 + 0.6, 0, 0.6, CONCRETE)
	-- the planting strip along Commerce Way, boxwoods screening the parking, the pylon sign
	local lawn = WB.model(m, "PlantingStrip")
	WB.rect(lawn, "Lawn", LOT.x0, LOT.z1 + 0.6, LOT.x1, -791, 0, 0.3, L.lawn)
	local hr = Random.new(909)
	for k = 0, 8 do
		local x = -560 + k * 3.6
		if x < -534 and math.abs(x + 549.1) > 1.6 and math.abs(x + 536.5) > 1.6 then Scene.place(lawn, "Boxwood", CFrame.new(x, 0.3, -800.6) * CFrame.Angles(0, hr:NextNumber(0, 6.28), 0), hr:NextNumber(0.9, 1.1)) end
	end
	local py = WB.model(m, "Pylon")
	WB.rect(py, "Plinth", -571.2, -799, -564.8, -796.6, 0, 1.4, BLOCK)
	-- (2026-12-20, Julie's playtest section 5) the posts inside the panel and the top, thinner than
	-- both (0.5 against 0.6 and 0.7), and ending under the top's upper edge: they show only between
	-- the plinth and the panel, never on its faces or above it
	for _, x in { -570.3, -565.7 } do WB.rect(py, "Post", x - 0.35, -798.05, x + 0.35, -797.55, 1.4, 13.5, SLATEM) end
	local panel = WB.rect(py, "Panel", -571, -798.1, -565, -797.5, 6.2, 11.4, SLATE)
	local top = WB.rect(py, "Top", -571, -798.15, -565, -797.45, 11.4, 13.6, OCHRE)
	for _, f in { "S", "N" } do
		words(top, FACE[f], { { "SAWYER", SLATE_T, 0.08, 0.92 } }, 60)
		words(panel, FACE[f], {
			{ "LUMBER &", CREAM_T, 0.04, 0.2 }, { "BUILDING SUPPLY", CREAM_T, 0.2, 0.36 },
			{ "Showroom · Timber yard", rgb(211, 166, 122), 0.5, 0.66 }, { "Contractor desk · Rentals", rgb(211, 166, 122), 0.7, 0.86 },
		}, 60)
	end

	-- parking: 6 spaces and 2 accessible (their hatched aisles by the walkway), wheel stops, the
	-- crossing at the aisle's end, bollards between the parking and the lane's mouth
	local pk = WB.model(m, "Parking")
	for i = 0, 4 do paint(pk, V(-570 + i * 9, 0, LOT.z0 + 1), V(-570 + i * 9, 0, AISLE.z0), 0.3) end
	for _, x in { -571.4, -562.6, -553.6, -541, -528.4 } do paint(pk, V(x, 0, AISLE.z1), V(x, 0, LOT.z1), 0.3) end
	for _, x0 in { -553.6, -541 } do
		WB.rect(pk, "AccessibleStall", x0 + 0.15, AISLE.z1 + 0.15, x0 + 8.85, LOT.z1 - 0.15, Y, Y + 0.02, BLUE)
		wheelchairSymbol(pk, x0 + 4.5, -808.5, V(0, 0, 1))
		for k = 0, 3 do
			local z = AISLE.z1 + 2 + k * 3.6
			paint(pk, V(x0 + 9.2, 0, z), V(x0 + 12.3, 0, z + 2.4), 0.35)
		end
		paint(pk, V(x0 + 12.45, 0, AISLE.z1), V(x0 + 12.45, 0, LOT.z1), 0.3)
		local post = WB.rect(pk, "SignPost", x0 + 4.38, -801.4, x0 + 4.62, -801.16, 0.3, 6.2, L.metal)
		local sign = WB.rect(pk, "AccessibleSign", x0 + 3.6, -801.42, x0 + 5.4, -801.36, 4.2, 6.2, { color = rgb(40, 92, 168) })
		words(sign, FACE.N, { { "ACCESSIBLE\nPARKING", WHITE_T, 0.1, 0.9 } }, 50)
		post.Name = "SignPost"
	end
	for i = 0, 3 do WB.rect(pk, "WheelStop", -568.5 + i * 9, LOT.z0 + 1.4, -562.5 + i * 9, LOT.z0 + 2.0, Y, Y + 0.45, CONCRETE) end
	for _, x in { -569.6, -560.6 } do WB.rect(pk, "WheelStop", x, LOT.z1 - 2.0, x + 6, LOT.z1 - 1.4, Y, Y + 0.45, CONCRETE) end
	for k = 0, 6 do
		local z = AISLE.z0 + 1.0 + k * 1.8
		WB.rect(pk, "Crossing", -532, z, -528, z + 0.9, Y, Y + 0.03, PAINT)
	end
	for k = 0, 2 do
		local z = -848 + k * 2.8 -- the no-parking hatch beside the walkway's north end
		paint(pk, V(-534, 0, z + 5), V(-528.6, 0, z + 7.4), 0.35)
	end
	for _, x in { -570.5, -567.5, -564.5 } do K.bollard(pk, x, LOT.z0 - 0.6, Y) end
	for _, z in { -842, -836.5, -812.5 } do K.bollard(pk, -528.8, z, Y) end
	WB.lamp(pk, V(-526.6, FLOOR, -841.6))

	-- the staff area: three spaces, the bins in a cedar screen, a landing and ramp at the staff door
	local st = WB.model(m, "StaffArea")
	for _, x in { -447, -438, -429, -420 } do paint(st, V(x, 0, WELL.z1), V(x, 0, -803), 0.3) end
	WB.rect(st, "Landing", STORE.x1, -816, -449, -810.5, 0, FLOOR, CONCRETE)
	ramp(st, "Ramp", STORE.x1, -810.5, -449, -806.5, Y, FLOOR, "N", CONCRETE)
	WB.rect(st, "BinPad", -451.8, -805.5, -447.4, -799.5, 0, 0.3, CONCRETE)
	for _, r in { { -452, -806, -447.2, -805.6 }, { -452, -799.6, -447.2, -799.2 } } do
		WB.rect(st, "BinScreen", r[1], r[2], r[3], r[4], 0, 5.0, BOARD)
	end
	WB.rect(st, "BinScreen", -452, -805.6, -451.6, -799.6, 0, 5.0, BOARD)
	for _, z in { -804, -801.4 } do
		WB.rect(st, "Bin", -451.4, z - 1.1, -448, z + 1.1, 0.3, 3.9, SLATEM)
		WB.rect(st, "BinLid", -451.5, z - 1.2, -447.9, z + 1.2, 3.9, 4.15, DARK)
	end
	-- the bike rack by the ground-level door (Hartwell restock by bicycle)
	for _, x in { -444, -441, -438 } do K.bikeHoop(st, V(x, Y, -850.5), SLATEM) end
	K.bike(st, "Bicycle", V(-441.6, Y, -850.5), true)
	-- the staff gate from the walkway into the yard (between the shed and the store), a ramp beyond it
	local sg = WB.model(m, "StaffGate")
	for _, x in { -519.9, -516.3 } do WB.rect(sg, "Post", x, -847.4, x + 0.4, -847.0, Y, 6.6, SLATEM) end
	WB.rect(sg, "Gate", -519.5, -847.3, -516.3, -847.1, Y + 0.3, 6.0, MESH)
	WB.rect(sg, "GateRail", -519.5, -847.35, -516.3, -847.05, 6.0, 6.25, SLATEM)
	board(sg, "Sign", -519.2, -847.0, -516.6, -846.95, 4.2, 5.2, OCHRE, { "S" }, "STAFF ONLY", SLATE_T, 50)
	ramp(sg, "Ramp", -519.5, -850, -516, -847, Y, FLOOR, "S", PAVERS)

	-- the boundary on the Linear Park: a cedar board fence and a boxwood hedge beyond it
	local fence = WB.model(m, "Fence")
	for k = 0, 15 do
		local x = LANE.x0 + k * 10
		WB.rect(fence, "Post", x - 0.3, -880.7, x + 0.3, -880.1, 0, 7.0, CEDARD)
		if k < 15 then WB.rect(fence, "Boards", x + 0.3, -880.6, x + 9.7, -880.25, 0.2, 6.6, BOARD) end
	end
	WB.hedge(m, V(LANE.x0 + 1, 0, -882.6), V(-422, 0, -882.6), 919)

	-- two maples (approved): one on the forecourt's west corner, one in the lawn strip west of the
	-- walkway. A crown is about 19 across, wider than the 17 between the porch and the SAWYER board,
	-- so no spot in front of the store keeps both the sign and the entrance clear; planters at the porch
	local tr = WB.model(m, "Trees")
	for i, t in { { -522, -797, FLOOR }, { -540, -796, 0.3 } } do
		WB.disc(tr, "TreeRing", V(t[1], 0, t[2]), 2.4, t[3], t[3] + 0.08, L.mulch)
		WB.tree(tr, "StoreMaple", t[1], t[2], 0.75, 900 + i, t[3])
	end
	for _, x in { -513.4, -494.6 } do
		WB.rect(tr, "Planter", x - 1.2, -806.2, x + 1.2, -803.8, FLOOR, FLOOR + 1.8, BLOCK)
		WB.rect(tr, "Soil", x - 1.0, -806.0, x + 1.0, -804.0, FLOOR + 1.8, FLOOR + 1.86, L.mulch)
		Scene.place(tr, "ParkGrass", CFrame.new(x, FLOOR + 1.86, -805), 1.1)
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Yard: the timber shed, the gatehouse, the outdoor yard, the lane
----------------------------------------------------------------------------------------------------
-- A bundle of lumber lying along X: the stack's side (boards side-on) and its two ends.
local function bundle(parent, x0, x1, z0, z1, y0, y1, kind)
	R(parent, "Bundle", x0 + 0.1, z0, x1 - 0.1, z1, y0, y1, kind.side)
	R(parent, "BundleEnd", x0, z0, x0 + 0.1, z1, y0, y1, kind.ends)
	R(parent, "BundleEnd", x1 - 0.1, z0, x1, z1, y0, y1, kind.ends)
end

-- A bank of cantilever racks along X from x0 to x1: uprights at the back (zb), arms reaching to the
-- front (zf) at `levels` (arm tops). Returns the arm tops.
local ARMS = { 1.8, 5.0, 8.2, 11.4 }
local function cantilever(parent, x0, x1, zb, zf)
	local s = zf > zb and 1 or -1
	local n = math.floor((x1 - x0) / 5.5 + 0.5)
	for k = 0, n do
		local x = x0 + 0.5 + k * (x1 - x0 - 1) / n
		R(parent, "Upright", x - 0.4, zb - s * 0.4, x + 0.4, zb + s * 0.4, Y, 13.2, SLATEM)
		R(parent, "Foot", x - 0.45, zb - s * 0.4, x + 0.45, zb + s * 2.4, Y, Y + 0.5, SLATEM)
		for _, y in ARMS do
			R(parent, "Arm", x - 0.25, zb + s * 0.4, x + 0.25, zf, y - 0.35, y, SLATEM)
			R(parent, "ArmTip", x - 0.25, zf - s * 0.25, x + 0.25, zf, y, y + 0.35, SLATEM)
		end
	end
end

function SW.yard()
	local m = section("Yard")
	local sh = WB.model(m, "TimberShed")
	-- glulam posts on the shed's two long sides (none at the lane's mouth: a trailer's inner wheels
	-- sweep that corner), trusses with 14 clear over the lane, purlins, a galvanised roof
	local XS = { SHED.x0, -553, -542, -531, SHED.x1 }
	for _, x in XS do
		for _, z in { SHED.z0, SHED.z1 } do
			WB.rect(sh, "Post", x - 0.5, z - 0.5, x + 0.5, z + 0.5, Y, SEAVE - 0.6, GLULAM)
			WB.rect(sh, "PostShoe", x - 0.6, z - 0.6, x + 0.6, z + 0.6, Y, Y + 0.9, SLATEM)
		end
		local t = WB.model(sh, "Truss")
		WB.rect(t, "BottomChord", x - 0.35, SHED.z0 - 0.5, x + 0.35, SHED.z1 + 0.5, CHORD, CHORD + 1.0, GLULAM)
		for _, z in { SHED.z0 - 0.8, SHED.z1 + 0.8 } do
			rod(t, "TopChord", V(x, SEAVE - 0.2, z), V(x, SRIDGE - 0.3, SRZ), 0.7, GLULAM)
		end
		WB.rect(t, "KingPost", x - 0.3, SRZ - 0.3, x + 0.3, SRZ + 0.3, CHORD + 1.0, SRIDGE - 0.4, GLULAM)
		for _, z in { SHED.z0 + 9, SHED.z1 - 9 } do
			rod(t, "Strut", V(x, CHORD + 1.0, SRZ), V(x, 17.6, z), 0.45, GLULAM)
		end
	end
	for _, z in { SHED.z0, SHED.z1 } do
		WB.rect(sh, "EavesBeam", SHED.x0 - 0.6, z - 0.6, SHED.x1 + 0.6, z + 0.6, SEAVE - 1.4, SEAVE - 0.4, GLULAM)
	end
	for _, side in { { SHED.z0 - 1.4, SRZ }, { SHED.z1 + 1.4, SRZ } } do
		local za, zb = side[1], side[2]
		local ya = SEAVE + 0.35 - 1.4 * (SRIDGE - SEAVE) / (SRZ - SHED.z0)
		slab(sh, "Roof", SHED.x0 - 1.2, SHED.x1 + 1.2, za, ya, zb, SRIDGE + 0.35, 0.3, GALV)
		for _, f in { 0.25, 0.55, 0.85 } do -- purlins under the roof
			local z = za + (zb - za) * f
			local y = ya + (SRIDGE + 0.35 - ya) * f
			WB.rect(sh, "Purlin", SHED.x0 - 0.6, z - 0.3, SHED.x1 + 0.6, z + 0.3, y - 1.15, y - 0.3, GLULAM)
		end
		WB.rect(sh, "Fascia", SHED.x0 - 1.2, math.min(za, za + (za < SRZ and 0.3 or -0.3)), SHED.x1 + 1.2, math.max(za, za + (za < SRZ and 0.3 or -0.3)), ya - 1.2, ya, CEDARD)
	end
	WB.rect(sh, "RidgeCap", SHED.x0 - 1.2, SRZ - 0.7, SHED.x1 + 1.2, SRZ + 0.7, SRIDGE + 0.3, SRIDGE + 0.55, METAL)
	-- slatted cedar gables above the trusses at both ends, the screen facing the parking on a block base
	for _, x in { SHED.x0, SHED.x1 } do
		WB.triangle(sh, "Gable", V(x, SEAVE + 0.2, SHED.z0 - 0.4), V(x, SEAVE + 0.2, SHED.z1 + 0.4), V(x, SRIDGE, SRZ), 0.3, BOARD)
	end
	WB.rect(sh, "ScreenBase", SHED.x0, SHED.z1 - 0.6, SHED.x1, SHED.z1 + 0.5, Y, 3.0, BLOCK)
	for k = 0, 6 do
		local y = 3.4 + k * 1.6
		WB.rect(sh, "Slat", SHED.x0 + 0.5, SHED.z1 - 0.9, SHED.x1 - 0.5, SHED.z1 - 0.55, y, y + 1.0, BOARD)
	end
	-- the shed's sign over the screen (to the parking), the entry board on the west gable (to the Loop)
	-- (2026-12-20, Julie's playtest section 5) on the posts' faces (the posts reach SHED.z1 + 0.5),
	-- in front of the posts and the racks' uprights, which crossed the lettering
	local ss = R(sh, "ShedSign", -561, SHED.z1 + 0.52, -535, SHED.z1 + 0.72, 9.4, 12.8, OCHRE)
	words(ss, FACE.S, { { "SAWYER TIMBER YARD", SLATE_T, 0.12, 0.88 } }, 40)
	local sb = R(sh, "ShedSubSign", -561, SHED.z1 + 0.52, -535, SHED.z1 + 0.72, 7.6, 9.1, SLATE)
	words(sb, FACE.S, { { "Drive-through entrance on Westbridge Loop", CREAM_T, 0.12, 0.88 } }, 40)
	local eb = R(sh, "EntryBoard", SHED.x0 - 0.9, LANE.z0 + 1, SHED.x0 - 0.7, LANE.z1 - 1, CHORD + 1.2, CHORD + 4.2, OCHRE)
	words(eb, FACE.W, { { "SAWYER TIMBER YARD", SLATE_T, 0.06, 0.6 }, { "DRIVE THROUGH · ONE WAY · MAX HEIGHT 14 FT", SLATE_T, 0.64, 0.94 } }, 40)
	-- lights under the trusses (3)
	for _, x in { -558.5, -542, -525.5 } do
		local zf = (LANE.z0 + LANE.fork) / 2 -- over the forklift lane: nothing hangs over the vehicle lane below 14
		local f = WB.rect(sh, "Floodlight", x - 1.2, zf - 0.5, x + 1.2, zf + 0.5, CHORD - 0.4, CHORD, NEON)
		lamp(f, Enum.NormalId.Bottom, 1.2, 26)
		f:AddTag("WestbridgeNightLight")
	end

	-- the racks: lumber by size on the north bank (N1–N4, off the forklift lane), sheet goods, decking
	-- and trim on the south bank (S1–S3, beside the loading bays), the cut-to-size saw at S4
	local rk = WB.model(m, "Racks")
	local north = WB.model(rk, "NorthRacks")
	-- the north arms stop 1.9 short of the forklift lane's edge (7.5 deep): a forklift turning in the
	-- lane to load a parked pickup or trailer swings its counterweight through that space
	-- (tools/westbridge-plan/sawyer-checks.luau, refinement pass 2026-12-16)
	local NFACE = LANE.z0 - 1.9
	cantilever(north, SHED.x0, SHED.x1, SHED.z0 + 0.6, NFACE)
	local NK = { { "Studs and joists", LUMBER, 4 }, { "Boards and planks", LUMBER, 4 }, { "Treated lumber", TREATED, 4 }, { "Posts and beams", BEAMS, 3 } }
	local r = Random.new(9)
	for i, b in NK do
		local x0 = SHED.x0 + (i - 1) * 11
		local bay = WB.model(north, "BayN" .. i)
		station(bay, "LumberRack", i, "TimberShed", { Bay = "N" .. i, Stock = b[1] })
		for lv = 1, b[3] do
			if r:NextNumber() < 0.92 then
				local h = (b[2] == BEAMS) and 2.6 or r:NextNumber(1.6, 2.4)
				local y = ARMS[lv] + (b[2] == BEAMS and (lv - 1) * 0.4 or 0)
				bundle(bay, x0 + 0.6, x0 + 10.4 + (i < 4 and r:NextNumber(0, 1.6) or 0), SHED.z0 + 1.4, NFACE - 0.2, y, y + h, b[2])
			end
		end
		local tag = R(bay, "BayTag", x0 + 4.4, NFACE - 0.05, x0 + 6.6, NFACE, 12.0, 13.2, OCHRE)
		words(tag, FACE.S, { { "N" .. i .. " · " .. b[1], SLATE_T, 0.1, 0.9 } }, 50)
	end
	local south = WB.model(rk, "SouthRacks")
	cantilever(south, SHED.x0, SHED.x1 - 11, SHED.z1 - 0.6, LANE.z1 + 0.4)
	local SK = { "Plywood and OSB", "Decking", "Mouldings and trim" }
	for i, name in SK do
		local x0 = SHED.x0 + (i - 1) * 11
		local bay = WB.model(south, "BayS" .. i)
		station(bay, "LumberRack", 4 + i, "TimberShed", { Bay = "S" .. i, Stock = name })
		for lv = 1, 4 do
			local y = ARMS[lv]
			if i == 1 then -- sheets stacked flat, plywood and OSB in turn
				R(bay, "Sheets", x0 + 0.8, SHED.z1 - 1.4, x0 + 10.2, LANE.z1 + 0.6, y, y + r:NextNumber(1.2, 2.2), lv % 2 == 0 and OSB or PLYWOOD)
			elseif i == 2 then
				bundle(bay, x0 + 0.6, x0 + 10.8, SHED.z1 - 1.4, LANE.z1 + 0.6, y, y + r:NextNumber(1.4, 2.2), DECKING)
			else
				for k = 0, 2 do -- primed mouldings in light bundles
					R(bay, "Trim", x0 + 0.6, SHED.z1 - 1.4 - k * 2.4, x0 + 10.4, SHED.z1 - 3.2 - k * 2.4, y, y + 0.9, PRIMED)
				end
			end
		end
		local tag = R(bay, "BayTag", x0 + 4.4, LANE.z1 + 0.4, x0 + 6.6, LANE.z1 + 0.45, 12.0, 13.2, OCHRE)
		words(tag, FACE.N, { { "S" .. i .. " · " .. name, SLATE_T, 0.1, 0.9 } }, 50)
	end
	-- S4: the cut-to-size panel saw, a sheet in it, the offcut cart
	local saw = WB.model(rk, "PanelSaw")
	station(saw, "PanelSaw", 1, "TimberShed", { Bay = "S4" })
	local sx0, sx1 = SHED.x1 - 10.4, SHED.x1 - 1.2
	R(saw, "SawFrame", sx0, SHED.z1 - 1.6, sx1, SHED.z1 - 0.9, Y, 10.4, SLATEM)
	R(saw, "SawBed", sx0, SHED.z1 - 2.6, sx1, SHED.z1 - 0.9, Y, 1.4, SLATEM)
	R(saw, "SawRail", sx0 + 4.4, SHED.z1 - 2.3, sx0 + 5.0, SHED.z1 - 1.6, 1.4, 10.4, METAL)
	R(saw, "SawCarriage", sx0 + 3.9, SHED.z1 - 2.9, sx0 + 5.5, SHED.z1 - 2.2, 5.2, 7.0, OCHREM)
	R(saw, "Sheet", sx0 + 0.6, SHED.z1 - 2.2, sx1 - 0.6, SHED.z1 - 1.9, 1.4, 9.2, PLYWOOD)
	R(saw, "OffcutCart", sx0 + 1, LANE.z1 + 1.6, sx0 + 4.6, LANE.z1 + 4.4, Y, 2.4, OCHREM)
	R(saw, "Offcuts", sx0 + 1.2, LANE.z1 + 1.8, sx0 + 4.4, LANE.z1 + 4.2, 2.4, 3.6, PLYWOOD)
	local cut = R(saw, "SawSign", sx0 + 1.5, LANE.z1 + 0.4, sx1 - 1.5, LANE.z1 + 0.45, 11.6, 13.2, OCHRE)
	words(cut, FACE.N, { { "S4 · CUT TO SIZE", SLATE_T, 0.1, 0.9 } }, 50)

	-- the gatehouse (north of the lane's mouth, out of the turning sweep) and the sliding gate, open
	local gh = WB.model(m, "Gatehouse")
	local G = { x0 = -571.5, x1 = -565.5, z0 = -878.5, z1 = -871.6 }
	WB.rect(gh, "Floor", G.x0, G.z0, G.x1, G.z1, Y, FLOOR, CONCRETE)
	WB.rect(gh, "WallN", G.x0, G.z0, G.x1, G.z0 + 0.4, FLOOR, 9, CEDAR)
	WB.rect(gh, "WallW", G.x0, G.z0, G.x0 + 0.4, G.z1, FLOOR, 9, CEDAR)
	wall(gh, "WallS", true, G.x0, G.x1, G.z1 - 0.4, G.z1, FLOOR, 9, { { G.x0 + 0.9, G.x1 - 0.9, 3.8, 7.6 } }, CEDAR)
	wall(gh, "WallE", false, G.z0 + 0.4, G.z1 - 0.4, G.x1 - 0.4, G.x1, FLOOR, 9, { { G.z0 + 1.2, G.z0 + 3.6, FLOOR, 7.6 }, { G.z0 + 4.4, G.z1 - 0.9, 3.8, 7.6 } }, CEDAR)
	WB.rect(gh, "Glass", G.x0 + 0.9, G.z1 - 0.25, G.x1 - 0.9, G.z1 - 0.15, 3.8, 7.6, GLASS)
	WB.rect(gh, "Glass", G.x1 - 0.25, G.z0 + 4.4, G.x1 - 0.15, G.z1 - 0.9, 3.8, 7.6, GLASS)
	WB.rect(gh, "Door", G.x1 - 0.3, G.z0 + 1.2, G.x1 - 0.1, G.z0 + 3.6, FLOOR, 7.6, SLATEM)
	slab(gh, "Roof", G.x0 - 0.6, G.x1 + 0.6, G.z0 - 0.8, 9.5, G.z1 + 1.2, 9.0, 0.4, SLATEM)
	WB.rect(gh, "Counter", G.x0 + 0.4, G.z1 - 1.6, G.x1 - 0.4, G.z1 - 0.4, FLOOR, 3.6, BOARD)
	WB.rect(gh, "Terminal", G.x0 + 2.0, G.z1 - 1.3, G.x0 + 3.4, G.z1 - 1.1, 3.6, 4.8, DARK)
	local gs = R(gh, "GateSign", G.x0 + 0.4, G.z1, G.x1 - 0.4, G.z1 + 0.2, 7.9, 8.8, OCHRE)
	words(gs, FACE.S, { { "YARD CHECK-IN", SLATE_T, 0.1, 0.9 } }, 50)
	station(gh, "YardCheckIn", 1, "TimberShed")
	local gl = WB.rect(gh, "Light", G.x1 + 0.1, G.z1 - 1.2, G.x1 + 0.6, G.z1 - 0.4, 8.2, 8.6, NEON)
	gl:AddTag("WestbridgeNightLight")
	local gate = WB.model(m, "Gate")
	for _, y in { 1.0, 3.6, 6.2 } do WB.rect(gate, "Rail", -572.0, -886, -571.6, -870.2, y, y + 0.3, SLATEM) end
	for k = 0, 4 do
		local z = -886 + k * 3.9
		WB.rect(gate, "Bar", -572.0, z, -571.6, z + 0.3, 0.6, 6.5, SLATEM)
	end
	WB.rect(gate, "GatePost", -572.0, -870.6, -571.2, -869.8, 0, 7.2, SLATEM)

	-- the outdoor yard along the lane's north side: the forklift bay, fencing, pavers and edging,
	-- landscaping bays, bricks and blocks; every pallet reached straight from the forklift lane
	local oy = WB.model(m, "OutdoorYard")
	local fb = WB.model(oy, "ForkliftBay")
	for _, s in { { -520, -880, -508, -879.7 }, { -520, -875.3, -508, -875 }, { -520, -880, -519.7, -875 }, { -508.3, -880, -508, -875 } } do
		WB.rect(fb, "BayLine", s[1], s[2], s[3], s[4], Y, Y + 0.03, YPAINT)
	end
	K.forklift(fb, CFrame.lookAt(V(-513.4, Y, -877.5), V(-500, Y, -877.5)), { colour = rgb(201, 139, 38) })
	local fe = WB.model(oy, "Fencing")
	station(fe, "YardStock", 1, "OutdoorYard", { Stock = "Fencing" })
	for k, x in { -506.5, -498.5 } do -- two sample panels standing on posts: privacy boards, then pickets
		WB.rect(fe, "Post", x - 0.3, -879.4, x + 0.3, -878.8, Y, 7.2, CEDARD)
		WB.rect(fe, "Post", x + 7.1, -879.4, x + 7.7, -878.8, Y, 7.2, CEDARD)
		if k == 1 then
			WB.rect(fe, "PanelBoards", x + 0.3, -879.3, x + 7.1, -878.9, 0.6, 6.8, BOARD)
		else
			for p = 0, 7 do WB.rect(fe, "Picket", x + 0.5 + p * 0.85, -879.3, x + 1.0 + p * 0.85, -878.9, 0.6, 5.4, PRIMED) end
			WB.rect(fe, "PicketRail", x + 0.3, -879.0, x + 7.1, -878.8, 3.6, 4.0, PRIMED)
		end
	end
	for k = 0, 1 do -- panels stacked flat on bearers, posts in a bundle
		local x = -507 + k * 8.6
		WB.rect(fe, "Bearers", x, -877.6, x + 7.4, -871.4, Y, Y + 0.5, PALLET)
		WB.rect(fe, "PanelStack", x + 0.1, -877.4, x + 7.3, -871.6, Y + 0.5, Y + 2.6 - k * 0.6, BOARD)
	end
	local ftag = R(fe, "Tag", -504, -878.8, -495, -878.6, 7.4, 8.6, OCHRE)
	words(ftag, FACE.S, { { "FENCING · PANELS · POSTS", SLATE_T, 0.1, 0.9 } }, 50)
	local pv = WB.model(oy, "Pavers")
	station(pv, "YardStock", 2, "OutdoorYard", { Stock = "Pavers and edging" })
	local PV = { { rgb(196, 182, 160), 3.0 }, { rgb(150, 146, 140), 2.6 }, { rgb(178, 112, 90), 3.2 }, { rgb(206, 196, 176), 2.4 } }
	for row = 0, 1 do
		for k = 0, 3 do
			local x = -489 + k * 4.4
			local z = -879.4 + row * 4.0
			local c = PV[(k + row) % 4 + 1]
			WB.rect(pv, "Pallet", x, z, x + 4.0, z + 3.4, Y, Y + 0.5, PALLET)
			WB.rect(pv, "Pavers", x + 0.1, z + 0.1, x + 3.9, z + 3.3, Y + 0.5, Y + 0.5 + c[2], { color = c[1], finish = { material = Enum.Material.Pavement } })
		end
	end
	local ptag = R(pv, "Tag", -487, -880.2, -476, -880.0, 5.2, 6.4, OCHRE)
	words(ptag, FACE.S, { { "PAVERS · EDGING", SLATE_T, 0.1, 0.9 } }, 50)
	-- landscaping bays: concrete-block walls, a heap in each
	local ls = WB.model(oy, "LandscapingBays")
	station(ls, "YardStock", 3, "OutdoorYard", { Stock = "Landscaping materials" })
	WB.rect(ls, "BackWall", -472, -880.2, -448, -879.2, Y, 3.2, CBLOCKS)
	for k = 0, 4 do
		local x = -472 + k * 6
		WB.rect(ls, "Wall", x - 0.5, -879.2, x + 0.5, -872.2, Y, 3.2, CBLOCKS)
	end
	-- the four loose materials (their looks, shapes and heights are TradeProducts' TP.Piles)
	local HEAPS = { { "SAND", TP.Piles.sand }, { "GRAVEL", TP.Piles.gravel }, { "MULCH", TP.Piles.mulch }, { "TOPSOIL", TP.Piles.topsoil } }
	for k, hp in HEAPS do
		local x = -469 + (k - 1) * 6
		local c = V(x, Y, -875.7) -- the bay's floor, its open front south
		local p = hp[2]
		TP.pile(ls, CFrame.lookAt(c, c + V(0, 0, 1)) * CFrame.new(0, 0, 0.15), 4.9, 6.6, p.h, p.look, p.shape, k)
		local t = R(ls, "Tag", x - 1.6, -879.2, x + 1.6, -879.0, 2.0, 3.0, OCHRE)
		words(t, FACE.S, { { hp[1], SLATE_T, 0.1, 0.9 } }, 50)
	end
	-- bricks and concrete blocks on pallets
	local bb = WB.model(oy, "BricksBlocks")
	station(bb, "YardStock", 4, "OutdoorYard", { Stock = "Bricks and blocks" })
	for row = 0, 1 do
		for k = 0, 1 do
			local x = -447.4 + k * 3.7
			local z = -879.6 + row * 4.2
			WB.rect(bb, "Pallet", x, z, x + 3.4, z + 3.6, Y, Y + 0.5, PALLET)
			WB.rect(bb, "Bricks", x + 0.1, z + 0.1, x + 3.3, z + 3.5, Y + 0.5, Y + 3.4, BRICKS)
			local bx = x + 7.6
			WB.rect(bb, "Pallet", bx, z, bx + 3.4, z + 3.6, Y, Y + 0.5, PALLET)
			WB.rect(bb, "Blocks", bx + 0.1, z + 0.1, bx + 3.3, z + 3.5, Y + 0.5, Y + 3.0, CBLOCKS)
		end
	end
	local btag = R(bb, "Tag", -446, -880.2, -434, -880.0, 5.2, 6.4, OCHRE)
	words(btag, FACE.S, { { "BRICKS · BLOCKS", SLATE_T, 0.1, 0.9 } }, 50)

	-- the lane: the forklift lane's edge line and stencils, direction arrows, the loading bays beside
	-- the south racks, the forklift crossing at the yard door with its stop line, the exit gantry
	local ln = WB.model(m, "LaneMarkings")
	paint(ln, V(SHED.x0, 0, LANE.fork), V(YARD.x1, 0, LANE.fork), 0.4, YPAINT)
	paint(ln, V(SHED.x0, 0, LANE.fork - 0.7), V(YARD.x1, 0, LANE.fork - 0.7), 0.4, YPAINT)
	for _, x in { -555, -500, -446 } do
		local st = R(ln, "Stencil", x - 4, LANE.fork - 4.6, x + 4, LANE.fork - 1.4, Y, Y + 0.03, GHOST)
		words(st, Enum.NormalId.Top, { { "FORKLIFTS", rgb(214, 176, 62), 0.05, 0.95 } }, 30)
	end
	for _, x in { -568, -540, -506, -446 } do arrow(ln, x, -859, 1) end
	for k = 0, 2 do -- loading bays: white boxes beside S1–S3
		local x0 = SHED.x0 + k * 11 + 0.5
		paint(ln, V(x0, 0, LANE.fork + 0.6), V(x0 + 10, 0, LANE.fork + 0.6), 0.3)
		paint(ln, V(x0, 0, LANE.fork + 0.6), V(x0, 0, LANE.z1 - 0.2), 0.3)
	end
	paint(ln, V(SHED.x1 - 10.5, 0, LANE.fork + 0.6), V(SHED.x1 - 10.5, 0, LANE.z1 - 0.2), 0.3)
	local lst = R(ln, "LoadStencil", -562, LANE.fork + 1.4, -555, LANE.fork + 4.4, Y, Y + 0.03, GHOST)
	words(lst, Enum.NormalId.Top, { { "LOADING", WHITE_T, 0.05, 0.95 } }, 30)
	local xc = WB.model(ln, "ForkliftCrossing")
	for k = 0, 5 do
		local x = YARDDOOR[1] + 0.3 + k * 1.5
		WB.rect(xc, "Stripe", x, LANE.fork, x + 0.8, LANE.z1, Y, Y + 0.03, YPAINT)
	end
	paint(xc, V(-477, 0, LANE.fork), V(-477, 0, LANE.z1), 0.8)
	local stop = R(xc, "StopStencil", -484, LANE.fork + 2, -478, LANE.z1 - 2, Y, Y + 0.03, GHOST)
	words(stop, Enum.NormalId.Top, { { "STOP", WHITE_T, 0.05, 0.95 } }, 30)
	local gan = WB.model(ln, "ExitGantry")
	local gx = -430
	for _, z in { LANE.z0 - 0.7, LANE.z1 + 0.7 } do
		WB.rect(gan, "Post", gx - 0.5, z - 0.5, gx + 0.5, z + 0.5, Y, 17.6, SLATEM)
		K.bollard(gan, gx + 1.6, z, Y)
	end
	local gb = R(gan, "Beam", gx - 0.6, LANE.z0 - 1.2, gx + 0.6, LANE.z1 + 1.2, 15.6, 17.6, OCHRE)
	words(gb, FACE.W, { { "EXIT TO THE SERVICE ROAD · CLEARANCE 15 FT", SLATE_T, 0.12, 0.88 } }, 40)
	words(gb, FACE.E, { { "NO ENTRY · ONE WAY", SLATE_T, 0.12, 0.88 } }, 40)
	-- Sawyer's pickup and trailer loading decking at S2, the forklift beside it (the pickup's rear
	-- bumper at x -536.5, at the trailer's coupler)
	local veh = WB.model(m, "Vehicles")
	local pz = (LANE.fork + LANE.z1) / 2
	pickup(veh, V(-536.5, Y, pz), V(1, 0, 0))
	-- the utility trailer, built from parts (its generation failed twice): a plank deck on a steel
	-- frame, wheels under fenders, low side rails, the mesh ramp gate up, the A-frame tongue on the
	-- pickup's hitch; decking already loaded
	local tr = WB.model(veh, "UtilityTrailer", { Asset = "UtilityTrailer" })
	local xr = -552.5 -- the trailer's rear; the coupler reaches x -537 (the pickup's hitch)
	local D0, D1 = xr, xr + 11.5
	R(tr, "FrameRail", D0, pz - 2.8, D1, pz - 2.4, Y + 1.0, Y + 1.7, DARK)
	R(tr, "FrameRail", D0, pz + 2.4, D1, pz + 2.8, Y + 1.0, Y + 1.7, DARK)
	R(tr, "Axle", xr + 5.3, pz - 3.2, xr + 5.7, pz + 3.2, Y + 0.9, Y + 1.2, DARK)
	R(tr, "Deck", D0, pz - 2.8, D1, pz + 2.8, Y + 1.7, Y + 1.9, { color = rgb(150, 112, 74), finish = Build.Finish.Hardwood })
	for _, s in { -1, 1 } do
		local zw = pz + s * 3.25
		Build.part(tr, "Tyre", V(0.75, 2.3, 2.3), CFrame.new(xr + 5.5, Y + 1.15, zw) * CFrame.Angles(0, math.pi / 2, 0), { color = RUBBER.color, finish = RUBBER.finish, shape = CYL })
		Build.part(tr, "Hub", V(0.8, 1.1, 1.1), CFrame.new(xr + 5.5, Y + 1.15, zw) * CFrame.Angles(0, math.pi / 2, 0), { color = rgb(190, 194, 198), finish = Build.Finish.Metal, shape = CYL })
		R(tr, "Fender", xr + 3.7, zw - 0.45, xr + 7.3, zw + 0.45, Y + 2.45, Y + 2.6, DARK)
		R(tr, "FenderSide", xr + 3.7, pz + s * 2.8, xr + 7.3, pz + s * 2.85, Y + 1.9, Y + 2.6, DARK)
		for k = 0, 4 do
			local x = D0 + 0.1 + k * (D1 - D0 - 0.3) / 4
			R(tr, "RailPost", x, pz + s * 2.8 - 0.1, x + 0.2, pz + s * 2.8 + 0.1, Y + 1.9, Y + 3.6, DARK)
		end
		R(tr, "TopRail", D0, pz + s * 2.8 - 0.12, D1, pz + s * 2.8 + 0.12, Y + 3.5, Y + 3.75, DARK)
		R(tr, "TailLight", D0 - 0.1, pz + s * 2.4 - 0.3, D0, pz + s * 2.4 + 0.3, Y + 1.25, Y + 1.55, { color = rgb(200, 30, 24), finish = { material = Enum.Material.SmoothPlastic }, shadow = false })
		rod(tr, "Tongue", V(D1, Y + 1.35, pz + s * 2.6), V(xr + 15.3, Y + 1.4, pz), 0.4, DARK)
	end
	R(tr, "RampGate", D0, pz - 2.7, D0 + 0.15, pz + 2.7, Y + 1.9, Y + 5.6, MESH)
	R(tr, "GateFrame", D0, pz - 2.8, D0 + 0.2, pz + 2.8, Y + 5.5, Y + 5.75, DARK)
	R(tr, "Coupler", xr + 14.9, pz - 0.35, xr + 15.6, pz + 0.35, Y + 1.25, Y + 1.75, DARK)
	Build.part(tr, "Jack", V(1.6, 0.3, 0.3), CFrame.new(xr + 13.4, Y + 1.0, pz + 0.6) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(190, 194, 198), finish = Build.Finish.Metal, shape = CYL })
	bundle(tr, D0 + 0.6, D1 - 1.6, pz + 0.2, pz + 2.6, Y + 1.9, Y + 3.1, DECKING)
	-- the yard forklift setting a second pack of decking on it from the forklift lane
	K.forklift(veh, CFrame.lookAt(V(-546, Y, LANE.fork - 1.6), V(-546, Y, LANE.fork + 3)), { colour = rgb(201, 139, 38), load = DECKING.side, lift = 3.6 })
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell: the store's walls, roof, porch, windows, doors and signs
----------------------------------------------------------------------------------------------------
local FS = { runsX = true, t = STORE.z1, out = 1 } -- south: Commerce Way
local FN = { runsX = true, t = STORE.z0, out = -1 } -- north: the lane
local FW = { runsX = false, t = STORE.x0, out = -1 } -- west: the walkway
local FE = { runsX = false, t = STORE.x1, out = 1 } -- east: the docks
local WIN = {
	S = { { -515, -511.5, 4.4, 15, 1 }, { -496.5, -484, 4.4, 15, 2 }, { -479, -473.5, 15.6, 18.4, 1 }, { -470.5, -465, 15.6, 18.4, 1 }, { -462, -456.5, 15.6, 18.4, 1 } },
	W = { { -846, -840, 14.6, 18.4, 1 }, { -836, -830, 14.6, 18.4, 1 }, { -826, -820, 14.6, 18.4, 1 } },
	E = { { -839, -834, 16.2, 18.8, 1 }, { -831.5, -826.5, 16.2, 18.8, 1 }, { -824, -819, 16.2, 18.8, 1 } },
	N = {},
}
local HOLES = { S = {}, N = {}, W = {}, E = {} }
for k, ws in WIN do
	for _, w in ws do table.insert(HOLES[k], { w[1], w[2], w[3], w[4] }) end
end
table.insert(HOLES.S, { ENTRY[1], ENTRY[2], FLOOR, ENTRY[4] })
table.insert(HOLES.N, { YARDDOOR[1], YARDDOOR[2], Y, YARDDOOR[3] }) -- level with the lane (a ramp inside)
table.insert(HOLES.E, { GLDOOR[1], GLDOOR[2], FLOOR, GLDOOR[3] })
for _, c in DOCKS do table.insert(HOLES.E, { c - 4.5, c + 4.5, FLOOR, 10.8 }) end
table.insert(HOLES.E, { STAFFDOOR[1], STAFFDOOR[2], FLOOR, STAFFDOOR[3] })

-- the roof's top surface: y at z on the south (+1) or north (-1) slope
local function roofY(z)
	local d = z > RZ and (STORE.z1 - z) or (z - STORE.z0)
	return EAVE + 0.4 + d * (RIDGE - EAVE) / (STORE.z1 - RZ)
end
local LIGHT_X = { { -510.4, -505.6 }, { -496.4, -491.6 }, { -476.4, -471.6 }, { -464.4, -459.6 } }

function SW.shell()
	local m = section("Shell")
	-- the floor slab: polished in the showroom, plain in the warehouse
	local fl = WB.model(m, "Floor")
	WB.rect(fl, "Showroom", STORE.x0, STORE.z0, SPLIT, STORE.z1, 0, FLOOR, FLOORS)
	WB.rect(fl, "Warehouse", SPLIT, STORE.z0, YARDDOOR[1], STORE.z1, 0, FLOOR, FLOORW)
	WB.rect(fl, "Warehouse", YARDDOOR[2], STORE.z0, STORE.x1, STORE.z1, 0, FLOOR, FLOORW)
	WB.rect(fl, "Warehouse", YARDDOOR[1], STORE.z0 + 5, YARDDOOR[2], STORE.z1, 0, FLOOR, FLOORW)
	-- the yard door's sill at the lane's level, a ramp up to the floor inside (nothing sticks out
	-- into the drive-through lane)
	WB.rect(fl, "YardDoorSill", YARDDOOR[1], STORE.z0, YARDDOOR[2], STORE.z0 + 1, 0, Y, FLOORW)
	ramp(fl, "YardDoorRamp", YARDDOOR[1], STORE.z0 + 1, YARDDOOR[2], STORE.z0 + 5, Y, FLOOR, "S", FLOORW)
	-- walls: split-face block to 3.5, cedar boards above, a slate band between
	local wl = WB.model(m, "Walls")
	local SPEC = {
		{ FS, true, STORE.x0, STORE.x1, STORE.z1 - 1, STORE.z1, HOLES.S },
		{ FN, true, STORE.x0, STORE.x1, STORE.z0, STORE.z0 + 1, HOLES.N },
		{ FW, false, STORE.z0 + 1, STORE.z1 - 1, STORE.x0, STORE.x0 + 1, HOLES.W },
		{ FE, false, STORE.z0 + 1, STORE.z1 - 1, STORE.x1 - 1, STORE.x1, HOLES.E },
	}
	for _, s in SPEC do
		wall(wl, "Block", s[2], s[3], s[4], s[5], s[6], FLOOR - 0.6, BASE, s[7], BLOCK)
		wall(wl, "Cedar", s[2], s[3], s[4], s[5], s[6], BASE, EAVE, s[7], CEDAR)
		local f = s[1]
		local a0, a1 = s[3], s[4]
		if not f.runsX then a0, a1 = STORE.z0, STORE.z1 end
		for _, piece in runs(a0, a1, s[7], BASE + 0.15) do onFace(wl, f, "Band", piece[1], piece[2], BASE, BASE + 0.3, 0, 0.15, SLATEM) end
		onFace(wl, f, "EavesTrim", a0 - 0.2, a1 + 0.2, EAVE - 0.6, EAVE + 0.3, 0, 0.25, SLATEM)
	end
	-- the showroom's light lining inside, up to the high windows
	local inr = WB.model(m, "Lining")
	WB.rect(inr, "Lining", INNER.x0, BACKROOMS, INNER.x0 + 0.1, INNER.z1, FLOOR, 14.2, LINING)
	WB.rect(inr, "Lining", INNER.x0, INNER.z1 - 0.1, -507, INNER.z1, FLOOR, 4.4, LINING)
	-- the gables (cedar, east and west), the interior partition between showroom and warehouse
	for _, x in { STORE.x0 + 0.5, STORE.x1 - 0.5 } do
		WB.triangle(wl, "Gable", V(x, EAVE, STORE.z0), V(x, EAVE, STORE.z1), V(x, RIDGE + 0.2, RZ), 1.0, CEDAR)
	end
	wall(wl, "Partition", false, INNER.z0, INNER.z1, SPLIT - 0.5, SPLIT + 0.5, FLOOR, EAVE, { { -833.5, -829.5, FLOOR, 9.0 }, { -844, -838, 3.4, 6.6 } }, LINING)

	-- the roof: slate standing seam over a pale timber lining, roof lights in both slopes, a ridge
	-- cap; glulam rafters and tie beams inside
	local rf = WB.model(m, "Roof")
	local RX0, RX1 = STORE.x0 - 1.5, STORE.x1 + 1.5
	local L0, L1 = 4.8, 18.3 -- the roof lights, from the eaves (horizontal)
	for _, s in { 1, -1 } do
		local ze = s > 0 and STORE.z1 or STORE.z0 -- the eaves' wall line
		local zo = ze + s * 1.5 -- the overhang's edge
		local function seg(x0, x1, d0, d1, look, name, thick, drop)
			local za, zb = ze - s * d0, ze - s * d1
			return slab(rf, name, x0, x1, za, roofY(za), zb, roofY(zb), thick, look, drop)
		end
		local cuts = { RX0 }
		for _, lx in LIGHT_X do table.insert(cuts, lx[1]) table.insert(cuts, lx[2]) end
		table.insert(cuts, RX1)
		for k = 1, #cuts - 1, 2 do -- solid pieces between the lights, lined beneath
			seg(cuts[k], cuts[k + 1], -1.5, 22, ROOF, "Roof", 0.4)
			seg(math.max(cuts[k], INNER.x0), math.min(cuts[k + 1], INNER.x1), 0.6, 22, DECK, "Lining", 0.12, 0.4)
		end
		for _, lx in LIGHT_X do
			seg(lx[1], lx[2], -1.5, L0, ROOF, "Roof", 0.4)
			seg(lx[1], lx[2], L1, 22, ROOF, "Roof", 0.4)
			seg(lx[1], lx[2], L0, L1, SKY, "RoofLight", 0.2, 0.1)
			for _, d in { L0, L1 } do seg(lx[1] - 0.2, lx[2] + 0.2, d - 0.2, d + 0.2, SLATEM, "LightCurb", 0.3, -0.2) end
		end
		WB.rect(rf, "Gutter", RX0, math.min(zo, zo + s * 0.5), RX1, math.max(zo, zo + s * 0.5), EAVE - 0.4, EAVE + 0.2, SLATEM)
		local _ = zo
	end
	WB.rect(rf, "RidgeCap", RX0, RZ - 0.8, RX1, RZ + 0.8, RIDGE + 0.3, RIDGE + 0.6, SLATEM)
	for _, x in { -509, -499.5, -490.5, -474, -463 } do
		for _, z in { STORE.z0 + 1, STORE.z1 - 1 } do
			rod(rf, "Rafter", V(x, EAVE - 0.6, z), V(x, RIDGE - 0.9, RZ), 0.9, GLULAM)
		end
		WB.rect(rf, "TieBeam", x - 0.45, INNER.z0, x + 0.45, INNER.z1, 17.4, 18.6, GLULAM)
	end
	WB.rect(rf, "RidgeBeam", INNER.x0, RZ - 0.5, INNER.x1, RZ + 0.5, RIDGE - 1.9, RIDGE - 0.5, GLULAM)

	-- windows
	local wn = WB.model(m, "Windows")
	for k, f in { S = FS, W = FW, E = FE } do
		for _, w in WIN[k] do glazing(wn, f, w[1], w[2], w[3], w[4], w[5]) end
	end
	local vinyl = onFace(wn, FS, "WindowVinyl", -496, -484.5, 5.0, 6.2, -0.45, -0.4, GHOST)
	words(vinyl, Enum.NormalId.Back, { { "LUMBER · PLUMBING · ELECTRICAL · BUILDING MATERIALS", SLATE_T, 0.05, 0.95 } }, 60)

	-- the entrance porch: glulam posts, the ochre SHOWROOM beam, a cedar gable with the logo, a slate
	-- roof; glass sliding doors under a transom
	local po = WB.model(m, "Porch")
	for _, x in { PORCH.x0 + 0.6, PORCH.x1 - 0.6 } do
		WB.rect(po, "Post", x - 0.6, PORCH.z1 - 1.2, x + 0.6, PORCH.z1, FLOOR, PORCH.beam, GLULAM)
		WB.rect(po, "PostShoe", x - 0.7, PORCH.z1 - 1.3, x + 0.7, PORCH.z1 + 0.1, FLOOR, FLOOR + 0.8, SLATEM)
	end
	local beam = WB.rect(po, "Beam", PORCH.x0 + 0.2, PORCH.z1 - 1.2, PORCH.x1 - 0.2, PORCH.z1, PORCH.beam, PORCH.gable, OCHRE)
	words(beam, FACE.S, { { "SHOWROOM", SLATE_T, 0.14, 0.86 } }, 40)
	for _, z in { PORCH.z1 - 1.2, PORCH.z0 + 0.5 } do
		WB.rect(po, "SideBeam", PORCH.x0 + 0.2, z, PORCH.x0 + 1.2, PORCH.z1, PORCH.beam, PORCH.gable, GLULAM)
		WB.rect(po, "SideBeam", PORCH.x1 - 1.2, z, PORCH.x1 - 0.2, PORCH.z1, PORCH.beam, PORCH.gable, GLULAM)
	end
	WB.rect(po, "Soffit", PORCH.x0 + 1.2, PORCH.z0, PORCH.x1 - 1.2, PORCH.z1 - 1.2, PORCH.gable - 0.3, PORCH.gable, BOARD)
	local cx = (PORCH.x0 + PORCH.x1) / 2
	WB.triangle(po, "Gable", V(PORCH.x0 + 0.2, PORCH.gable, PORCH.z1 - 0.3), V(PORCH.x1 - 0.2, PORCH.gable, PORCH.z1 - 0.3), V(cx, PORCH.top, PORCH.z1 - 0.3), 0.5, CEDAR)
	for _, s in { -1, 1 } do
		local a, b = V(cx + s * 7.6, PORCH.gable - 0.5, 0), V(cx, PORCH.top + 0.6, 0)
		local len = (b - a).Magnitude
		local c = (a + b) / 2
		local cf = CFrame.lookAt(V(c.X, c.Y, (PORCH.z0 + PORCH.z1) / 2 + 0.3), V(c.X, c.Y, (PORCH.z0 + PORCH.z1) / 2 + 0.3) + (b - a).Unit) * CFrame.new(0, -0.25, 0)
		Build.part(po, "Roof", V(PORCH.z1 - PORCH.z0 + 1.6, 0.5, len), cf * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0, 0, -math.pi / 2), SLATEM)
	end
	logo(po, V(cx, 17.6, PORCH.z1 - 0.05), V(0, 0, 1), 3.4, SLATE, OCHRE, { color = rgb(227, 198, 144) })
	-- the sliding doors (walk-through glass leaves), frame, transom
	glazing(po, FS, ENTRY[1], ENTRY[2], FLOOR, ENTRY[3], 0, true)
	onFace(po, FS, "Transom", ENTRY[1], ENTRY[2], ENTRY[3], ENTRY[4], -0.6, -0.5, GLASS)
	onFace(po, FS, "TransomBar", ENTRY[1], ENTRY[2], ENTRY[3] - 0.15, ENTRY[3] + 0.15, -0.7, -0.3, SLATEM)
	onFace(po, FS, "DoorHeader", ENTRY[1], ENTRY[2], ENTRY[4] - 0.3, ENTRY[4], -0.7, -0.3, SLATEM)
	local mid = (ENTRY[1] + ENTRY[2]) / 2
	onFace(po, FS, "Leaf", ENTRY[1] + 0.3, mid - 1.4, FLOOR, ENTRY[3] - 0.15, -0.5, -0.45, LEAF)
	onFace(po, FS, "Leaf", mid + 1.4, ENTRY[2] - 0.3, FLOOR, ENTRY[3] - 0.15, -0.55, -0.5, LEAF)
	-- (Wave A, 2026-12-20) the store and warehouse sweep's way in for the route guide
	WB.workEntrance(po, V(mid, FLOOR, STORE.z1 - 0.5), V(0, 0, 1), "Sawyer Lumber", "store entrance")
	onFace(po, FS, "Mat", ENTRY[1] - 0.5, ENTRY[2] + 0.5, FLOOR, FLOOR + 0.04, 0, 3.0, { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false })
	local pl = WB.rect(po, "PorchLight", cx - 1.2, PORCH.z0 + 2.5, cx + 1.2, PORCH.z0 + 3.5, PORCH.gable - 0.5, PORCH.gable - 0.3, NEON)
	pl:AddTag("WestbridgeNightLight")
	lamp(pl, Enum.NormalId.Bottom, 1.0, 16)

	-- signs: the big SAWYER board on Commerce Way, the logo on the east gable, the west wall's sign
	-- to the entrance, the north wall's name for the lane
	local sg = WB.model(m, "Signs")
	local main = onFace(sg, FS, "MainSign", -480, -455, 6.6, 14.4, 0, 0.4, OCHRE)
	onFace(sg, FS, "MainSignEdge", -480.3, -454.7, 6.3, 14.7, 0, 0.3, { color = rgb(158, 106, 23) })
	words(main, FACE.S, { { "SAWYER", SLATE_T, 0.04, 0.66 }, { "LUMBER & BUILDING SUPPLY", SLATE_T, 0.68, 0.94 } }, 30)
	logo(sg, V(STORE.x1 + 0.05, 22.3, RZ), V(1, 0, 0), 2.6, SLATE, OCHRE, { color = rgb(227, 198, 144) })
	logo(sg, V(STORE.x0 - 0.05, 22.3, RZ), V(-1, 0, 0), 2.6, SLATE, OCHRE, { color = rgb(227, 198, 144) })
	local ws = onFace(sg, FW, "WestSign", -842, -822, 6.6, 11.0, 0, 0.3, SLATE)
	words(ws, FACE.W, { { "SAWYER", OCHRE_T, 0.06, 0.56 }, { "SHOWROOM ENTRANCE ON COMMERCE WAY  →", CREAM_T, 0.62, 0.92 } }, 30)
	local ns = onFace(sg, FN, "NorthSign", -514, -486, 13.4, 17.6, 0, 0.3, OCHRE)
	words(ns, FACE.N, { { "SAWYER", SLATE_T, 0.06, 0.62 }, { "TIMBER YARD · CONTRACTOR LOADING", SLATE_T, 0.66, 0.94 } }, 30)
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks: the east side
----------------------------------------------------------------------------------------------------
function SW.docks()
	local m = section("Docks")
	local x1 = STORE.x1
	for i, c in DOCKS do
		local d = WB.model(m, "Dock" .. i, { Dock = i, Use = i == 1 and "Outbound and job-site loads" or "Receiving" })
		local open = i == 2
		onFace(d, FE, "ShelterSide", c - 5.7, c - 4.5, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, FE, "ShelterSide", c + 4.5, c + 5.7, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, FE, "ShelterHead", c - 5.7, c + 5.7, 10.8, 12.8, 0, 1.6, SHELTER)
		onFace(d, FE, "Nosing", c - 4.5, c + 4.5, FLOOR - 0.35, FLOOR, -0.02, 0.05, SAFETY)
		for _, s in { -1, 1 } do
			local bc = c + s * 3.6
			onFace(d, FE, "BumperPlate", bc - 0.8, bc + 0.8, -1.9, 0.4, 0, 0.12, METAL)
			onFace(d, FE, "Bumper", bc - 0.6, bc + 0.6, -1.7, 0.3, 0.12, 1.0, RUBBER)
		end
		WB.rect(d, "Leveler", x1 - 7, c - 3.6, x1 - 1, c + 3.6, FLOOR, FLOOR + 0.06, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
		WB.rect(d, "DoorHood", x1 - 2.4, c - 4.9, x1 - 1.0, c + 4.9, 10.9, 12.5, METAL)
		if open then
			for k = 0, 5 do
				WB.rect(d, "Strip", x1 - 1.7, c - 4.5 + k * 1.5 + 0.04, x1 - 1.6, c - 3.0 + k * 1.5 - 0.04, FLOOR + 0.3, 10.8, STRIP)
			end
		else
			WB.rect(d, "Door", x1 - 0.8, c - 4.5, x1 - 0.55, c + 4.5, FLOOR, 10.8, { color = rgb(206, 212, 220), finish = Build.Finish.Metal })
			for y = FLOOR + 2.0, 10.0, 2.0 do
				WB.rect(d, "DoorRib", x1 - 0.55, c - 4.5, x1 - 0.5, c + 4.5, y - 0.06, y + 0.06, JOINT)
			end
			WB.rect(d, "VisionStrip", x1 - 0.56, c - 3.6, x1 - 0.5, c + 3.6, 6.4, 7.0, TINT)
		end
		local num = onFace(d, FE, "Number", c - 1.0, c + 1.0, 11.0, 12.6, 1.6, 1.8, OCHRE)
		words(num, FACE.E, { { tostring(i), SLATE_T, 0.05, 0.95 } }, 40)
		onFace(d, FE, "Signal", c + 6.2, c + 7.0, 6.8, 9.2, 0, 0.5, DARK)
		onFace(d, FE, "RedLamp", c + 6.3, c + 6.9, 8.2, 8.9, 0.5, 0.56, { color = rgb(220, 40, 30), finish = { material = open and Enum.Material.SmoothPlastic or Enum.Material.Neon }, shadow = false })
		onFace(d, FE, "GreenLamp", c + 6.3, c + 6.9, 7.1, 7.8, 0.5, 0.56, { color = rgb(40, 200, 80), finish = { material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic }, shadow = false })
	end
	-- the canopy: slate soffit, ochre fascia with the docks' name, tie rods to the wall, two lights
	local cn = WB.model(m, "Canopy")
	WB.rect(cn, "Canopy", x1, WELL.z0 + 0.5, x1 + 11.5, WELL.z1 - 0.5, 13.3, 13.6, SLATEM)
	local fas = WB.rect(cn, "Fascia", x1 + 11.2, WELL.z0 + 0.5, x1 + 11.5, WELL.z1 - 0.5, 13.6, 15.0, OCHRE)
	words(fas, FACE.E, { { "DELIVERIES · DOCKS 1–2", SLATE_T, 0.1, 0.9 } }, 40)
	WB.rect(cn, "Fascia", x1, WELL.z0 + 0.5, x1 + 11.5, WELL.z0 + 0.8, 13.6, 15.0, OCHRE)
	WB.rect(cn, "Fascia", x1, WELL.z1 - 0.8, x1 + 11.5, WELL.z1 - 0.5, 13.6, 15.0, OCHRE)
	for _, z in { WELL.z0 + 1.2, (DOCKS[1] + DOCKS[2]) / 2, WELL.z1 - 1.2 } do
		rod(cn, "TieRod", V(x1, 19.2, z), V(x1 + 10.8, 15.0, z), 0.25, DARK)
		WB.rect(cn, "RodPlate", x1, z - 0.4, x1 + 0.15, z + 0.4, 18.8, 19.6, DARK)
	end
	for _, c in DOCKS do
		local f = WB.rect(cn, "CanopyLight", x1 + 5, c - 0.8, x1 + 6.6, c + 0.8, 13.0, 13.3, NEON)
		lamp(f, Enum.NormalId.Bottom, 1.4, 18)
		f:AddTag("WestbridgeNightLight")
	end
	-- the ground-level door (forklift, on foot, bicycles): rolled up, a ramp from the yard strip
	local gl = WB.model(m, "GroundLevelDoor")
	local gz0, gz1 = GLDOOR[1], GLDOOR[2]
	WB.rect(gl, "DoorHood", x1 - 2.4, gz0 - 0.4, x1 - 1.0, gz1 + 0.4, GLDOOR[3] + 0.1, GLDOOR[3] + 1.7, METAL)
	onFace(gl, FE, "Jamb", gz0 - 0.4, gz0, FLOOR, GLDOOR[3], 0, 0.3, SLATEM)
	onFace(gl, FE, "Jamb", gz1, gz1 + 0.4, FLOOR, GLDOOR[3], 0, 0.3, SLATEM)
	onFace(gl, FE, "Head", gz0 - 0.4, gz1 + 0.4, GLDOOR[3], GLDOOR[3] + 0.4, 0, 0.3, SLATEM)
	ramp(gl, "Ramp", x1, gz0, x1 + 6, gz1, Y, FLOOR, "W", CONCRETE)
	local gs = onFace(gl, FE, "Sign", gz0 + 0.3, gz1 - 0.3, GLDOOR[3] + 0.6, GLDOOR[3] + 2.0, 0, 0.2, OCHRE)
	words(gs, FACE.E, { { "GOODS-IN · BIKES", SLATE_T, 0.1, 0.9 } }, 40)
	-- the staff door
	local sd = WB.model(m, "StaffDoor")
	onFace(sd, FE, "Door", STAFFDOOR[1], STAFFDOOR[2], FLOOR, STAFFDOOR[3], -0.6, -0.3, SLATEM)
	onFace(sd, FE, "Canopy", STAFFDOOR[1] - 0.6, STAFFDOOR[2] + 0.6, STAFFDOOR[3] + 0.4, STAFFDOOR[3] + 0.7, 0, 2.2, SLATEM)
	local sds = onFace(sd, FE, "Sign", STAFFDOOR[1] + 0.3, STAFFDOOR[2] - 0.3, STAFFDOOR[3] + 1.0, STAFFDOOR[3] + 1.8, 0, 0.15, SLATE)
	words(sds, FACE.E, { { "STAFF", CREAM_T, 0.1, 0.9 } }, 50)
	-- a supplier's box truck (the library's 26-ft box truck, plain white) backed onto dock 2
	-- (receiving): its rear on the bumpers, its front wheels up the well's ramp
	local bt = ASSETS and ASSETS:FindFirstChild("AcademyBoxTruck")
	if bt then
		local _, bs = bt:GetBoundingBox()
		local truck = prop(m, "AcademyBoxTruck", V(WELL.x0 + 1.0 + bs.Z / 2, WELL.pad, DOCKS[2]), V(1, 0, 0), nil, "solid")
		if truck then
			truck.Name = "BoxTruck"
			truck:SetAttribute("Asset", "AcademyBoxTruck")
			truck:SetAttribute("Vehicle", "26-ft box truck")
			truck:SetAttribute("Operational", false)
			K.settleVehicle(truck, V(1, 0, 0))
		end
	else
		warn("[Sawyer] missing the box truck")
	end
	-- the yard door on the north wall: rolled up, bollards, the convex mirror, an amber beacon, the
	-- forklift-crossing blade sign for drivers heading east
	local yd = WB.model(m, "YardDoor")
	WB.rect(yd, "DoorHood", YARDDOOR[1] - 0.4, STORE.z0 + 1.0, YARDDOOR[2] + 0.4, STORE.z0 + 2.4, YARDDOOR[3] + 0.1, YARDDOOR[3] + 1.7, METAL)
	onFace(yd, FN, "Jamb", YARDDOOR[1] - 0.4, YARDDOOR[1], FLOOR, YARDDOOR[3], 0, 0.3, SLATEM)
	onFace(yd, FN, "Jamb", YARDDOOR[2], YARDDOOR[2] + 0.4, FLOOR, YARDDOOR[3], 0, 0.3, SLATEM)
	onFace(yd, FN, "Head", YARDDOOR[1] - 0.4, YARDDOOR[2] + 0.4, YARDDOOR[3], YARDDOOR[3] + 0.4, 0, 0.3, SLATEM)
	for _, x in { YARDDOOR[1] - 1.0, YARDDOOR[2] + 1.0 } do K.bollard(yd, x, STORE.z0 - 0.5, Y) end
	local bea = onFace(yd, FN, "Beacon", -467.9, -467.1, YARDDOOR[3] + 1.0, YARDDOOR[3] + 1.8, 0, 0.6, AMBER)
	bea.Name = "Beacon"
	Build.part(yd, "Mirror", V(0.3, 1.8, 1.8), CFrame.new(-473.4, 9.0, STORE.z0 - 0.45) * CFrame.Angles(0, math.rad(-60), 0), { color = rgb(210, 220, 228), finish = Build.Finish.Metal, reflectance = 0.6, shape = CYL })
	Build.part(yd, "MirrorRim", V(0.25, 2.0, 2.0), CFrame.new(-473.3, 9.0, STORE.z0 - 0.4) * CFrame.Angles(0, math.rad(-60), 0), { color = rgb(234, 188, 34), shape = CYL })
	-- the blade sign above the 14 clear line, seen by drivers heading east
	local blade = R(yd, "BladeSign", -478.2, STORE.z0 - 2.6, -478.0, STORE.z0, 14.2, 17.2, SAFETY)
	words(blade, FACE.W, { { "STOP", rgb(200, 30, 30), 0.04, 0.4 }, { "FORKLIFTS CROSSING", SLATE_T, 0.44, 0.94 } }, 50)
	local ysign = onFace(yd, FN, "Sign", YARDDOOR[1] + 0.5, YARDDOOR[2] - 0.5, YARDDOOR[3] + 0.6, YARDDOOR[3] + 2.0, 0, 0.2, OCHRE)
	words(ysign, FACE.N, { { "YARD DOOR · FORKLIFTS", SLATE_T, 0.1, 0.9 } }, 40)
	return m
end

----------------------------------------------------------------------------------------------------
-- Showroom
----------------------------------------------------------------------------------------------------
-- A double-sided gondola along Z at x (centre), z0..z1: base, pegboard spine, three shelves a side,
-- products in two runs a shelf; `west` and `east` are the looks of each face's products.
-- displays[side][shelf][run] = { fn, len, keep, at }: a recognizable display (TradeProducts) `len`
-- long at the run's outer end in place of packaged goods; `keep`: packaged goods stay behind it, that
-- fraction of their height; `at`: the display's distance from the spine's centre line.
local function gondola(parent, r, x, z0, z1, west, east, name, eastTop, displays)
	local g = WB.model(parent, name or "Gondola")
	WB.rect(g, "Base", x - 1.2, z0, x + 1.2, z1, FLOOR, FLOOR + 0.6, SLATEM)
	WB.rect(g, "Spine", x - 0.1, z0, x + 0.1, z1, FLOOR + 0.6, FLOOR + 7.0, PEG)
	WB.rect(g, "Cap", x - 0.2, z0, x + 0.2, z1, FLOOR + 7.0, FLOOR + 7.2, SLATEM)
	for _, side in { { -1, west }, { 1, east } } do
		local s, look = side[1], side[2]
		local sd = displays and displays[s]
		for k, y in { 0.6, 2.6, 4.6 } do
			R(g, "Shelf", x + s * 0.1, z0, x + s * 1.2, z1, FLOOR + y, FLOOR + y + 0.12, SHELF)
			local mid = z0 + (z1 - z0) * r:NextNumber(0.4, 0.6)
			for j, run in { { z0 + 0.2, mid - 0.15 }, { mid + 0.15, z1 - 0.2 } } do
				local h = r:NextNumber(1.2, 1.75)
				local d = r:NextNumber(0.95, 1.15)
				local y0 = FLOOR + y + 0.12
				local dsp = sd and sd[k] and sd[k][j]
				if dsp then
					local len = math.min(dsp.len, run[2] - run[1])
					local a, b, ra, rb = run[1], run[1] + len, run[1] + len + 0.15, run[2]
					if j == 2 then a, b, ra, rb = run[2] - len, run[2], run[1], run[2] - len - 0.15 end
					if rb - ra > 0.6 then R(g, "Products", x + s * 0.15, ra, x + s * d, rb, y0, y0 + h, look) end
					if dsp.keep then R(g, "Products", x + s * 0.15, a, x + s * 0.5, b, y0, y0 + h * dsp.keep, look) end
					local c = V(x + s * (dsp.at or (dsp.keep and 0.86 or 0.66)), y0, (a + b) / 2)
					dsp.fn(g, CFrame.lookAt(c, c + V(s, 0, 0)), b - a, dsp.keep and 0.6 or 0.95, 1.88)
				else
					R(g, "Products", x + s * 0.15, run[1], x + s * d, run[2], y0, y0 + h, look)
				end
			end
		end
		R(g, "Display", x + s * 0.12, z0 + 0.2, x + s * 0.16, z1 - 0.2, FLOOR + 6.4, FLOOR + 6.9, (s > 0 and eastTop) or look) -- the top row on the pegboard
	end
	return g
end

-- A hanging department sign over an aisle (both faces), on two rods from the tie beams.
local function deptSign(parent, x, z, text, w)
	local m = WB.model(parent, "DeptSign")
	w = w or 7
	local b = R(m, "Board", x - w / 2, z - 0.15, x + w / 2, z + 0.15, 12.6, 14.4, OCHRE)
	words(b, FACE.S, { { text, SLATE_T, 0.12, 0.88 } }, 40)
	words(b, FACE.N, { { text, SLATE_T, 0.12, 0.88 } }, 40)
	for _, dx in { -w / 2 + 0.6, w / 2 - 0.6 } do R(m, "Rod", x + dx - 0.05, z - 0.05, x + dx + 0.05, z + 0.05, 14.4, 17.4, DARK) end
	return m
end

-- A counter along Z at the x face (customers on the west), z0..z1: a cedar front, slate top.
local function counter(parent, name, x0, x1, z0, z1)
	local c = WB.model(parent, name)
	WB.rect(c, "Body", x0, z0, x1, z1, FLOOR, FLOOR + 3.4, BOARD)
	WB.rect(c, "Kick", x0 - 0.05, z0, x0 + 0.2, z1, FLOOR, FLOOR + 0.4, SLATEM)
	WB.rect(c, "Top", x0 - 0.3, z0 - 0.1, x1 + 0.1, z1 + 0.1, FLOOR + 3.4, FLOOR + 3.7, { color = rgb(52, 58, 64), finish = { material = Enum.Material.Slate } })
	return c
end

local function terminal(parent, x, z, faceX)
	WB.rect(parent, "Monitor", x - 0.06, z - 0.9, x + 0.06, z + 0.9, FLOOR + 4.2, FLOOR + 5.4, DARK)
	WB.rect(parent, "MonitorStand", x - 0.15 + faceX * 0.2, z - 0.15, x + 0.15 + faceX * 0.2, z + 0.15, FLOOR + 3.7, FLOOR + 4.2, DARK)
end

function SW.showroom()
	local m = section("Showroom")
	local r = Random.new(91)
	-- the back rooms: office, staff room, WCs (z -853..-848), with signs
	local br = WB.model(m, "BackRooms")
	wall(br, "Partition", true, INNER.x0, SPLIT - 0.5, BACKROOMS - 0.4, BACKROOMS, FLOOR, 10.4, { { -509.2, -506.6, FLOOR, 8.2 }, { -499, -496.4, FLOOR, 8.2 }, { -494, -490.6, FLOOR, 8.2 } }, LINING)
	for _, x in { -505, -494.4 } do WB.rect(br, "Partition", x - 0.2, INNER.z0, x + 0.2, BACKROOMS - 0.4, FLOOR, 10.4, LINING) end
	WB.rect(br, "Ceiling", INNER.x0, INNER.z0, SPLIT - 0.5, BACKROOMS, 10.4, 10.7, LINING)
	for _, d in { { -507.9, "OFFICE" }, { -497.7, "STAFF ONLY" }, { -492.3, "RESTROOMS" } } do
		board(br, "DoorSign", d[1] - 1.6, BACKROOMS + 0.02, d[1] + 1.6, BACKROOMS + 0.12, 8.6, 9.4, SLATE, { "S" }, d[2], CREAM_T, 50)
	end
	-- office: a desk; staff room: a table, chairs, the small fridge and microwave; WCs: toilet, basin
	WB.rect(br, "Desk", -514.4, -852.6, -509, -850.4, FLOOR + 2.5, FLOOR + 2.7, BOARD)
	WB.rect(br, "DeskSide", -514.4, -852.6, -514.0, -850.4, FLOOR, FLOOR + 2.5, BOARD)
	WB.rect(br, "Monitor", -512.6, -852.3, -510.8, -852.1, FLOOR + 3.1, FLOOR + 4.4, DARK)
	K.chair(br, V(-511.7, FLOOR, -849.4), V(0, 0, -1), nil, nil)
	WB.rect(br, "Table", -502.5, -852, -497.5, -849.6, FLOOR + 2.4, FLOOR + 2.6, BOARD)
	WB.rect(br, "TableLeg", -500.2, -851, -499.8, -850.6, FLOOR, FLOOR + 2.4, SLATEM)
	for _, x in { -501.4, -498.6 } do K.chair(br, V(x, FLOOR, -849.0), V(0, 0, -1)) end
	prop(br, "CateringMiniFridge", V(-503.8, FLOOR, -851.8), V(1, 0, 0), nil, "solid")
	prop(br, "SawyerToilet", V(-486, FLOOR, -851.6), V(0, 0, 1), nil, "solid")
	WB.rect(br, "Basin", -492.4, -852.9, -490.4, -851.6, FLOOR + 2.6, FLOOR + 3.0, { color = rgb(246, 246, 244) })

	-- the departments: wall bays (plumbing) on the west wall, three gondolas, each aisle signed
	local dp = WB.model(m, "Departments")
	local wb = WB.model(dp, "PlumbingWall")
	WB.rect(wb, "Back", INNER.x0 + 0.1, -846, INNER.x0 + 0.3, -824, FLOOR, FLOOR + 8.4, PEG)
	local SINK = { -838.2, -834.6 } -- the kitchen sink bay (no low shelves); faucets on show beside it
	for k, y in { 0.6, 2.8, 5.0 } do
		for _, sp in (k < 3 and { { -846, SINK[1] }, { SINK[2], -824 } } or { { -846, -824 } }) do
			WB.rect(wb, "Shelf", INNER.x0 + 0.3, sp[1], INNER.x0 + 1.6, sp[2], FLOOR + y, FLOOR + y + 0.12, SHELF)
			local p0 = sp[1] + 0.2
			if k == 2 and sp[1] == SINK[2] then
				local c = V(INNER.x0 + 0.95, FLOOR + y + 0.12, SINK[2] + 2.2)
				TP.faucets(wb, CFrame.lookAt(c, c + V(1, 0, 0)), 4.2)
				p0 = SINK[2] + 4.5
			end
			WB.rect(wb, "Products", INNER.x0 + 0.35, p0, INNER.x0 + 1.4, sp[2] - 0.2, FLOOR + y + 0.12, FLOOR + y + 1.9, PLUMB)
		end
	end
	local sc = V(INNER.x0 + 1.05, FLOOR, (SINK[1] + SINK[2]) / 2)
	TP.sink(wb, CFrame.lookAt(sc, sc + V(1, 0, 0)), 3.05)
	local bc = V(INNER.x0 + 1.0, FLOOR, -823.0) -- PVC, CPVC and copper lengths in a bin at the wall's end
	TP.pipeBin(wb, CFrame.lookAt(bc, bc + V(1, 0, 0)), 1.8, 1.7, Random.new(17))
	for k = 0, 5 do -- white and copper pipe lengths on the top arms
		local z = -845 + k * 0.42
		Build.part(wb, "Pipe", V(21.6, 0.32, 0.32), CFrame.new(INNER.x0 + 0.9, FLOOR + 7.4 + (k % 2) * 0.36, -835 + (k - 2.5) * 0.36) * CFrame.Angles(0, math.pi / 2, 0), { color = k < 4 and rgb(240, 240, 236) or rgb(196, 120, 72), finish = { material = k < 4 and Enum.Material.SmoothPlastic or Enum.Material.Metal }, shape = CYL, collide = false })
		local _ = z
	end
	for _, z in { -844, -836, -828 } do WB.rect(wb, "PipeArm", INNER.x0 + 0.3, z - 0.15, INNER.x0 + 1.6, z + 0.15, FLOOR + 7.0, FLOOR + 7.25, SLATEM) end
	-- the gondolas: plumbing | electrical, electrical | building materials, building materials | contractor
	local BUILDING = prod("GL_SWBuilding", Enum.Material.Cardboard)
	-- recognizable displays among the packaged goods (TradeProducts): fittings (plumbing); cable
	-- spools, conduit, breaker panels and the switch board (electrical); toolboxes, power tools and
	-- hand tools (contractor supplies)
	local function D(fn, len, keep, at) return { fn = fn, len = len, keep = keep, at = at } end
	local fittings = D(function(g, f, len, depth) TP.fittings(g, f, len, depth) end, 3.9, 0.6)
	local spoolsA = D(function(g, f, len) TP.cableSpools(g, f, len, 1.1) end, 4.0)
	local spoolsB = D(function(g, f, len) TP.cableSpools(g, f, len, 1.1, { TP.Cable[2], TP.Cable[3], TP.Cable[1], TP.Cable[4] }) end, 4.0)
	local conduit = D(function(g, f, len, depth) TP.conduit(g, f, len, depth) end, 5.0)
	local panels = D(function(g, f, len) TP.panels(g, f, len, 2) end, 3.6, nil, 0.31)
	local switches = D(function(g, f, len)
		TP.switchBoard(g, f, math.min(len, 2.0), 1.75)
		Build.part(g, "Products", V(len - 0.1, 0.55, 0.5), f * CFrame.new(0, 0.275, -0.68), ELECTRIC) -- boxed stock below it
	end, 2.2, nil, 0.16)
	local toolboxes = D(function(g, f, len, _, high) TP.toolboxes(g, f, len, high) end, 4.4)
	local power = D(function(g, f, len) TP.powerTools(g, f, len) end, 4.6)
	local hand = D(function(g, f, len) TP.handTools(g, f, len, 1.68) end, 4.0, nil, 0.11)
	local G = {
		{ -507.4, PLUMB, ELECTRIC, "Gondola1", nil, { [-1] = { [2] = { fittings } }, [1] = { [1] = { spoolsA }, [2] = { nil, conduit }, [3] = { panels } } } },
		{ -500.0, ELECTRIC, BUILDING, "Gondola2", nil, { [-1] = { [1] = { nil, spoolsB }, [2] = { switches } } } },
		{ -492.6, BUILDING, FASTENERS, "Gondola3", TOOLS, { [1] = { [1] = { toolboxes }, [2] = { nil, power }, [3] = { hand } } } },
	}
	for _, g in G do gondola(dp, r, g[1], -844, -825, g[2], g[3], g[4], g[5], g[6]) end
	local ZS = -847.2 -- the back cross aisle's signs sit over the gondola ends
	deptSign(dp, -511, -834.5, "PLUMBING", 5.6)
	deptSign(dp, -503.7, -834.5, "ELECTRICAL", 5.6)
	deptSign(dp, -496.3, -834.5, "BUILDING MATERIALS", 5.6)
	deptSign(dp, -489, -834.5, "CONTRACTOR SUPPLIES", 5.6)
	local _ = ZS
	-- the department extras: wire reels and hanging light fixtures (electrical), buckets, insulation
	-- rolls and bagged cement (building materials), ladders and the tool wall (contractor supplies).
	-- The floor displays stand only at the gondolas' front ends (no wider than a gondola and a reel),
	-- so the aisles and the 5-deep front cross aisle stay clear (refinement pass, 2026-12-16).
	local ex = WB.model(dp, "Extras")
	for _, x in { -508.15, -506.45 } do prop(ex, "SawyerWireReel", V(x, FLOOR, -824.05), V(0, 0, 1), nil, "solid") end
	for k = 0, 3 do
		local z = -842 + k * 5
		WB.rect(ex, "FixtureRod", -503.75, z - 0.04, -503.65, z + 0.04, 11.0, 17.4, DARK)
		Build.part(ex, "Pendant", V(1.4, 1.0, 1.4), CFrame.new(-503.7, 10.5, z), { color = k % 2 == 0 and rgb(40, 42, 46) or rgb(214, 168, 90), finish = Build.Finish.Metal, shape = BALL, collide = false, shadow = false })
		WB.rect(ex, "Bulb", -504.0, z - 0.3, -503.4, z + 0.3, 9.9, 10.1, NEON)
	end
	-- the gondola ends: bagged cement with joint compound pails on top (building materials). The
	-- stepladder and the wheelbarrow stand against gondola 3's contractor side, in the 5.9-wide
	-- contractor aisle (3.5 stays clear beside them), so the front cross aisle stays open to the
	-- contractor aisle and the rental counter
	prop(ex, "SawyerCementPallet", V(-500, FLOOR, -823.4), V(0, 0, 1), nil, "solid", 3.8)
	for k = 0, 3 do -- the pails, one layer on the bags (top 2.72 up)
		Build.part(ex, "Bucket", V(1.6, 1.3, 1.3), CFrame.new(-500.7 + (k % 2) * 1.4, FLOOR + 3.52, -824.1 + math.floor(k / 2) * 1.35) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(244, 244, 240), shape = CYL })
	end
	prop(ex, "SawyerLadder", V(-490.3, FLOOR, -831.45), V(0, 0, 1), nil, "solid")
	for k = 0, 2 do -- insulation rolls, wrapped, as overstock along the top of the building materials gondola
		Build.part(ex, "Insulation", V(3.2, 1.8, 1.8), CFrame.new(-500, 8.9, -842.4 + k * 3.3) * CFrame.Angles(0, math.pi / 2, 0), { color = rgb(236, 170, 176), finish = { material = Enum.Material.Plastic }, shape = CYL })
	end
	prop(ex, "SawyerWheelbarrow", V(-490.25, FLOOR, -836.7), V(0, 0, 1), nil, "solid")
	-- the plumbing showcase west of the entrance: two toilets, a vanity, a water heater on a plinth
	local pc = WB.model(dp, "PlumbingShowcase")
	WB.rect(pc, "Plinth", INNER.x0, -821.6, -511.2, -811.6, FLOOR, FLOOR + 0.4, BOARD)
	WB.rect(pc, "PlinthEdge", -511.4, -821.6, -511.2, -811.6, FLOOR + 0.4, FLOOR + 0.5, OCHREM)
	WB.rect(pc, "Backdrop", INNER.x0 + 0.1, -821.6, INNER.x0 + 0.3, -811.6, FLOOR + 0.4, FLOOR + 7.6, { color = rgb(236, 240, 242), finish = { material = Enum.Material.CeramicTiles } })
	prop(pc, "SawyerToilet", V(-513.4, FLOOR + 0.4, -819.8), V(1, 0, 0), nil, "solid")
	prop(pc, "SawyerToilet", V(-513.4, FLOOR + 0.4, -817.2), V(1, 0, 0), nil, "solid")
	prop(pc, "SawyerVanity", V(-513.6, FLOOR + 0.4, -814.4), V(1, 0, 0), nil, "solid")
	prop(pc, "SawyerWaterHeater", V(-513.6, FLOOR + 0.4, -812.4), V(1, 0, 0), nil, "solid")
	board(pc, "Header", INNER.x0 + 0.3, -821.4, INNER.x0 + 0.4, -811.8, 8.6, 10.0, OCHRE, { "E" }, "BATH & PLUMBING", SLATE_T, 40)

	-- the contractor service counter: two terminals, the order board, the hatch to the pickup cage,
	-- coffee for the trade; the sign above. (Decision 3, Julie 2026-12-20) It ends at z -835, 5 shorter
	-- than it was built (-830), so a player walks between the showroom and the warehouse doorway
	-- (z -833.5..-829.5): 4.0 clear at the doorway, where 1.6 was left at the counter's end. The second
	-- terminal moved 1.8 north with it.
	local cs = counter(m, "ContractorCounter", -485.6, -484.2, -846, -835)
	station(cs, "ContractorDesk", 1, "Showroom")
	for _, z in { -842.5, -836.3 } do terminal(cs, -484.9, z, 1) end
	WB.rect(cs, "Printer", -485.4, -838.8, -484.4, -837.4, FLOOR + 3.7, FLOOR + 4.4, { color = rgb(214, 214, 210) })
	WB.rect(cs, "HatchShelf", SPLIT - 0.6, -844, SPLIT + 0.6, -838, 3.2, 3.4, BOARD)
	-- the order board: a framed whiteboard above the terminals (clear of them from the counter) and
	-- under the sign; TP.writeBoard can rewrite it later for live supplier orders and deliveries
	local obAt = V(SPLIT - 0.5, 8.5, -835.4)
	TP.whiteboard(cs, "OrderBoard", CFrame.lookAt(obAt, obAt + V(-1, 0, 0)), 4.8, 3.0, "TODAY'S ORDERS", {
		"Hartwell Hardware \u{2014} Restock", "Birch Court \u{2014} 2 Pallets", "Customer Pickup \u{2014} Bay 3",
	})
	board(cs, "Sign", SPLIT - 0.62, -846, SPLIT - 0.52, -830, 10.4, 12.6, SLATE, { "W" }, "CONTRACTOR SERVICES", OCHRE_T, 40)
	WB.rect(cs, "CoffeeTable", -490.8, -847.4, -487.8, -846.2, FLOOR, FLOOR + 3.0, BOARD)
	WB.rect(cs, "CoffeeMachine", -490.2, -847.3, -488.8, -846.5, FLOOR + 3.0, FLOOR + 4.6, DARK)
	servicePoint(m, -491, -846, -485.7, -835, "ContractorDesk")
	-- the equipment rental counter, the rental tool wall behind it, the equipment on show in front
	local rc = counter(m, "RentalCounter", -485.6, -484.2, -821.6, -813)
	station(rc, "RentalCounter", 1, "Showroom")
	terminal(rc, -484.9, -817.3, 1)
	WB.rect(rc, "ToolWall", SPLIT - 0.62, -821.6, SPLIT - 0.52, -813, 3.6, 8.4, TOOLS)
	board(rc, "Sign", SPLIT - 0.62, -822, SPLIT - 0.52, -812.6, 9.0, 11.0, SLATE, { "W" }, "TOOL & EQUIPMENT RENTAL", OCHRE_T, 40)
	WB.rect(rc, "Plinth", -490.8, -821.4, -486.6, -812.2, FLOOR, FLOOR + 0.3, SLATEM)
	WB.rect(rc, "PlinthEdge", -490.8, -821.4, -486.6, -821.2, FLOOR + 0.3, FLOOR + 0.36, OCHREM)
	-- the machines stand along the plinth's far edge (the compactor turned end-on), so 2.3-3.5
	-- stays clear in front of the counter for the customer (refinement pass, 2026-12-16)
	prop(rc, "SawyerMixer", V(-489.5, FLOOR + 0.3, -819.7), V(-1, 0, 0), nil, "solid")
	prop(rc, "SawyerCompactor", V(-489.9, FLOOR + 0.3, -816.2), V(0, 0, -1), nil, "solid")
	prop(rc, "SawyerGenerator", V(-489.3, FLOOR + 0.3, -813.3), V(-1, 0, 0), nil, "solid")
	servicePoint(m, -491, -821.6, -485.7, -812.2, "Rentals")
	-- the checkouts beside the entrance
	local co = WB.model(m, "Checkouts")
	for i, x in { -499.4, -495.2 } do
		local c = counter(co, "Checkout" .. i, x, x + 1.2, -820, -814)
		station(c, "Checkout", i, "Showroom")
		terminal(c, x + 0.9, -816, 1)
		local lane = WB.rect(co, "LaneLight", x - 0.3, -820, x + 1.5, -819.7, 8.6, 9.6, SLATE)
		words(lane, FACE.S, { { tostring(i), CREAM_T, 0.1, 0.9 } }, 50)
		WB.rect(co, "LanePost", x + 0.55, -819.95, x + 0.65, -819.75, FLOOR + 3.7, 8.6, DARK)
	end
	servicePoint(m, -500.5, -821, -493.5, -813, "Checkout")
	-- the lights: linear fixtures on the tie beams (the showroom's five lights). (Decision 3, Julie
	-- 2026-12-20: "increase the lighting inside of sawyers as it is very dark in there") Brighter and
	-- wider, set like Junction's high-bays, with no light added (were 1.3, or 1.1 by the counter, range 30, 80°)
	local lt = WB.model(m, "Lights")
	for i, p in { { -509, -841 }, { -509, -821 }, { -499.5, -841 }, { -499.5, -821 }, { -490.5, -831 } } do
		local f = WB.rect(lt, "Fixture", p[1] - 0.3, p[2] - 3, p[1] + 0.3, p[2] + 3, 17.0, 17.4, NEON)
		local l = lamp(f, Enum.NormalId.Bottom, i == 5 and INSIDE_LIGHT.counter or INSIDE_LIGHT.brightness, INSIDE_LIGHT.range)
		l.Angle = INSIDE_LIGHT.angle
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Warehouse
----------------------------------------------------------------------------------------------------
function SW.warehouse()
	local m = section("Warehouse")
	local r = Random.new(92)
	local CEMENT = { color = rgb(170, 170, 166), finish = { material = Enum.Material.Plastic } } -- wrapped bags (Fabric renders near-black)
	local PLASTER = { color = rgb(236, 232, 222), finish = { material = Enum.Material.Plastic } }
	local MORTAR = { color = rgb(204, 192, 170), finish = { material = Enum.Material.Plastic } }
	-- pallet racking (the shared standard): cement, plaster, mortar and insulation by the showroom
	-- wall; drywall block-stacked on the floor by the yard door.
	-- (2026-12-17, corrections W4 and A1, approved 2026-12-18) rack 2 (one bay by the yard door) is
	-- gone: the pickup cage stood 3.0 in front of it, so no forklift could reach it. All its stock is
	-- kept, and all of rack 1's: rack 1 now holds two standard pallets to a bay, every place filled
	-- (its eleven bag pallets and rack 2's insulation, loads up to 4.2 so they keep 0.6 under the beam
	-- above and the uprights 0.3 over the top ones); rack 2's two drywall lifts, too long for a
	-- standard place, are block-stacked two high on the floor beside the yard door, long side to the
	-- east, where a forklift takes them out through the yard door
	local rk = WB.model(m, "Racking")
	local R1 = K.rackRun(rk, { a0 = -829, a1 = -811, b0 = SPLIT + 0.5, b1 = SPLIT + 4.5, alongZ = true, levels = { FLOOR, 7.2, 13.4 }, top = 18.4,
		upright = SLATEM, beam = OCHRE, pallet = PALLET, loads = { CEMENT, PLASTER, MORTAR }, fill = 1, minH = 3.0, maxH = 4.2, slot = K.PALLET_STANDARD, seed = 7 })
	station(R1, "PalletRack", 1, "Warehouse", { Stock = "Cement, plaster, mortar, insulation" })
	-- the insulation in the floor place at the north end, nearest the yard door: bagged bales (TradeProducts)
	local ins
	for _, l in R1:GetChildren() do
		if l.Name == "Load" and l.Position.Y < FLOOR + 4 and (not ins or l.Position.Z < ins.Position.Z) then ins = l end
	end
	TP.insulation(R1, CFrame.new(ins.Position.X, ins.Position.Y - ins.Size.Y / 2, ins.Position.Z), V(ins.Size.X, 4.15, ins.Size.Z), Random.new(74))
	ins:Destroy()
	-- the drywall floor stack: each lift on its pallet, layered bundles (TradeProducts), 0.1 of dunnage
	-- between the lifts
	local ds = WB.model(rk, "DrywallStack")
	station(ds, "FloorStack", 1, "Warehouse", { Stock = "Drywall" })
	local DX0, DX1, DZ0, DZ1 = -476.9, -473.6, -850.6, -842.4
	local dy = FLOOR
	for i, h in { 3.72, 3.86 } do
		R(ds, "Pallet", DX0, DZ0, DX1, DZ1, dy, dy + 0.5, PALLET)
		TP.drywall(ds, CFrame.new((DX0 + DX1) / 2, dy + 0.5, (DZ0 + DZ1) / 2) * CFrame.Angles(0, math.pi / 2, 0), V(DZ1 - DZ0 - 0.3, h, DX1 - DX0 - 0.2), Random.new(61 + i))
		dy += 0.5 + h + 0.1
	end
	local rt = board(rk, "RackSign", SPLIT + 4.6, -828.6, SPLIT + 4.7, -820.6, 19.0, 20.6, OCHRE, { "E" }, "CEMENT · PLASTER · MORTAR · INSULATION", SLATE_T, 40)
	rt.Name = "RackSign"
	board(rk, "RackSign", SPLIT + 1, INNER.z0 + 4.1, SPLIT + 9, INNER.z0 + 4.2, 19.0, 20.6, OCHRE, { "S" }, "DRYWALL", SLATE_T, 40)
	-- the order pickup cage behind the contractor counter: mesh walls, a gate, shelving with orders
	local cg = WB.model(m, "PickupCage")
	station(cg, "PickupCage", 1, "Warehouse")
	local CX = SPLIT + 4.5
	for _, s in { { SPLIT + 0.5, -846, CX, -845.8 }, { SPLIT + 0.5, -834.2, CX, -834 } } do WB.rect(cg, "Mesh", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 8, MESH) end
	WB.rect(cg, "Mesh", CX - 0.2, -846, CX, -841, FLOOR, FLOOR + 8, MESH)
	WB.rect(cg, "Mesh", CX - 0.2, -837.4, CX, -834, FLOOR, FLOOR + 8, MESH)
	-- (2026-12-22) the gate is solid: it let anyone walk through into the 2.2-wide aisle between it
	-- and the shelving, a dead-end pocket (as Westbridge Produce's open gate was for QA's walker). The
	-- cage is a keep-out of the warehouse sweep (LEVEL_11_WORK_AREAS ①); Executive Development's routine fix
	WB.rect(cg, "Gate", CX - 0.15, -841, CX - 0.05, -837.4, FLOOR, FLOOR + 7.6, { color = rgb(70, 74, 78), finish = Build.Finish.Metal, transparency = 0.6 })
	for _, x in { SPLIT + 0.5, CX - 0.1 } do
		for _, z in { -846, -834 } do WB.rect(cg, "Post", x - 0.1, z - 0.1, x + 0.1, z + 0.1, FLOOR, FLOOR + 8.2, SLATEM) end
	end
	for _, y in { 1.6, 3.8, 6.0 } do
		WB.rect(cg, "Shelf", SPLIT + 0.6, -845.6, SPLIT + 2.2, -834.4, FLOOR + y, FLOOR + y + 0.12, SHELF)
		for k = 0, 4 do
			if r:NextNumber() < 0.8 then
				local z = -845.2 + k * 2.2
				R(cg, "Order", SPLIT + 0.7, z, SPLIT + 2.0, z + r:NextNumber(1.2, 1.9), FLOOR + y + 0.12, FLOOR + y + 0.12 + r:NextNumber(0.7, 1.5), { color = rgb(196, 160, 112), finish = { material = Enum.Material.Cardboard } })
			end
		end
	end
	board(cg, "Sign", CX + 0.02, -841, CX + 0.08, -837.4, FLOOR + 8.0, FLOOR + 9.2, OCHRE, { "E" }, "ORDER PICKUP", SLATE_T, 50)
	servicePoint(m, SPLIT + 0.5, -846, CX, -834, "PickupCage")
	-- shipment staging: a 13-deep lane at each dock, painted and signed; the parcel shelf for
	-- bicycle collections at the ground-level door
	local sg = WB.model(m, "Staging")
	local SX0 = STORE.x1 - 13.4
	for i, c in DOCKS do
		local name = i == 1 and "OUTBOUND · JOB SITES" or "INBOUND · RECEIVING"
		for _, s in { { SX0, c - 4.5, STORE.x1 - 1, c - 4.2 }, { SX0, c + 4.2, STORE.x1 - 1, c + 4.5 }, { SX0, c - 4.5, SX0 + 0.3, c + 4.5 } } do
			WB.rect(sg, "Line", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, YPAINT)
		end
		local st = R(sg, "Stencil", SX0 + 1, c - 3.6, SX0 + 9, c + 3.6, FLOOR, FLOOR + 0.02, GHOST)
		words(st, Enum.NormalId.Top, { { name, rgb(214, 176, 62), 0.3, 0.7 } }, 30)
		station(st, "Staging", i, "Warehouse", { Dock = i })
		board(sg, "Sign", STORE.x1 - 1.1, c - 3, STORE.x1 - 1.05, c + 3, 13.0, 14.4, OCHRE, { "W" }, name, SLATE_T, 40)
	end
	-- (2026-12-17, warehouse corrections W2 and W3) Two marked places in each lane, off the dock
	-- leveler: 1.4 apart, their centres 2.4 either side of the lane's centre, 0.4 in from the leveler
	-- (white: a back line and the line between them). The job-site loads wait in dock 1's places, the
	-- cement just taken off the box truck in one of dock 2's; the pallet jack in its own spot.
	local PX1 = INNER.x1 - 6.4 -- the places' leveler side (the levelers run x INNER.x1 - 6 .. INNER.x1)
	for _, c in DOCKS do
		WB.rect(sg, "PlaceLine", PX1 - 4.35, c - 4.2, PX1 - 4.2, c + 4.2, FLOOR, FLOOR + 0.02, PAINT)
		WB.rect(sg, "PlaceLine", PX1 - 4.2, c - 0.075, PX1, c + 0.075, FLOOR, FLOOR + 0.02, PAINT)
	end
	for k = 0, 1 do -- loads waiting at the outbound lane (job-site deliveries)
		local cz, x = DOCKS[1] + (k == 0 and -2.4 or 2.4), PX1 - 4.0
		K.pallet(sg, CFrame.new(x + 2, FLOOR, cz))
		WB.rect(sg, "Load", x + 0.2, cz - 1.6, x + 3.8, cz + 1.6, FLOOR + 0.5, FLOOR + 0.5 + r:NextNumber(2.2, 3.6), k == 0 and LUMBER.side or WRAP)
	end
	prop(sg, "SawyerCementPallet", V(PX1 - 2.0, FLOOR, DOCKS[2] - 2.4), V(0, 0, 1), nil, "solid", 4.0)
	-- the pallet jack's spot: south of dock 1's lane, clear of it and of the walkway from the staff door
	local JZ = DOCKS[1] + 6.4
	K.palletJack(sg, CFrame.lookAt(V(INNER.x1 - 3.1, FLOOR, JZ), V(SX0, FLOOR, JZ)), { colour = rgb(59, 70, 78) })
	for _, s in { { INNER.x1 - 7.6, JZ - 1.45, INNER.x1 - 0.9, JZ - 1.3 }, { INNER.x1 - 7.6, JZ + 1.3, INNER.x1 - 0.9, JZ + 1.45 }, { INNER.x1 - 7.6, JZ - 1.3, INNER.x1 - 7.45, JZ + 1.3 }, { INNER.x1 - 1.05, JZ - 1.3, INNER.x1 - 0.9, JZ + 1.3 } } do
		WB.rect(sg, "JackSpotLine", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, YPAINT)
	end
	local ps = WB.model(m, "ParcelShelf")
	station(ps, "ParcelShelf", 1, "Warehouse", { For = "Bicycle collections" })
	for _, x in { STORE.x1 - 10, STORE.x1 - 2.4 } do WB.rect(ps, "Post", x, INNER.z0, x + 0.2, INNER.z0 + 1.6, FLOOR, FLOOR + 6.8, SLATEM) end
	for _, y in { 1.4, 3.6, 5.8 } do
		WB.rect(ps, "Shelf", STORE.x1 - 10, INNER.z0, STORE.x1 - 2.2, INNER.z0 + 1.6, FLOOR + y, FLOOR + y + 0.12, SHELF)
		for k = 0, 3 do
			if r:NextNumber() < 0.85 then
				local x = STORE.x1 - 9.6 + k * 1.9
				R(ps, "Parcel", x, INNER.z0 + 0.2, x + 1.5, INNER.z0 + 1.4, FLOOR + y + 0.12, FLOOR + y + 0.12 + r:NextNumber(0.7, 1.4), { color = rgb(196, 160, 112), finish = { material = Enum.Material.Cardboard } })
			end
		end
	end
	board(ps, "Sign", STORE.x1 - 10, INNER.z0 + 0.02, STORE.x1 - 2.2, INNER.z0 + 0.1, FLOOR + 7.2, FLOOR + 8.4, OCHRE, { "S" }, "PARCELS · BIKE COLLECTIONS", SLATE_T, 40)
	servicePoint(m, STORE.x1 - 10, INNER.z0, STORE.x1 - 1, -844.5, "BikeCollections")
	-- the forklift bay between the dock doors (2026-12-17, correction W1: it stood in rack 1's working
	-- aisle): 5 wide between the two lanes, its mouth line in line with theirs; the forklift backed
	-- in, forks lowered towards the aisle, 0.5 inside the lanes' lines; its sign between the lanes'
	local fb = WB.model(m, "ForkliftBay")
	local BZ = (DOCKS[1] + DOCKS[2]) / 2
	WB.rect(fb, "BayLine", SX0, BZ - 2.5, SX0 + 0.3, BZ + 2.5, FLOOR, FLOOR + 0.02, YPAINT)
	K.forklift(fb, CFrame.lookAt(V(INNER.x1 - 5.35, FLOOR, BZ), V(SX0, FLOOR, BZ)), { colour = rgb(201, 139, 38) })
	board(fb, "Sign", STORE.x1 - 1.1, BZ - 1.9, STORE.x1 - 1.05, BZ + 1.9, 13.0, 14.2, OCHRE, { "W" }, "FORKLIFT BAY", SLATE_T, 50)
	-- the walkway from the staff door across the aisle to the showroom door (0.6 off the lanes'
	-- lines since 2026-12-17), with white zebra bars where forklifts cross it: in front of dock 1's
	-- lane and the forklift bay, and across rack 1's aisle. Two more (W3): along the order pickup
	-- cage to its gate, and from the ground-level door along the parcel shelf.
	local wk = WB.model(m, "Walkway")
	for _, s in { { -467.6, -814.4, STORE.x1 - 1, -812.2 }, { -467.6, -831.8, SX0 - 0.6, -814.4 }, { SPLIT + 0.5, -831.8, -467.6, -829.6 },
		{ -477.2, -841.0, -475.6, -831.8 }, { -462.0, -851.0, INNER.x1, -849.4 } } do
		WB.rect(wk, "Walk", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, GREEN_WALK)
	end
	for z = -831.3, -819.0, 1.0 do WB.rect(wk, "Zebra", -467.4, z - 0.25, SX0 - 0.8, z + 0.25, FLOOR + 0.02, FLOOR + 0.03, PAINT) end
	for x = -477.0, -468.0, 1.0 do WB.rect(wk, "Zebra", x - 0.25, -831.6, x + 0.25, -829.8, FLOOR + 0.02, FLOOR + 0.03, PAINT) end
	-- the warehouse's high-bay lights (3), brighter and wider since Decision 3 (were 1.3, range 30, 80°)
	for _, p in { { -470, -846 }, { -470, -830 }, { -460, -821 } } do
		local f = WB.rect(m, "HighBay", p[1] - 1, p[2] - 1, p[1] + 1, p[2] + 1, 18.0, 18.4, NEON)
		local l = lamp(f, Enum.NormalId.Bottom, INSIDE_LIGHT.brightness, INSIDE_LIGHT.range)
		l.Angle = INSIDE_LIGHT.angle
	end
	servicePoint(m, STORE.x1 - 14, WELL.z0 + 1, STORE.x1 - 1, WELL.z1 - 1, "Receiving")
	return m
end

local SECTIONS = { Site = SW.site, Yard = SW.yard, Shell = SW.shell, Docks = SW.docks, Showroom = SW.showroom, Warehouse = SW.warehouse }

-- The Service Road's turning-circle disc (r 22) reaches 10 over the well's east end, so a lip of
-- asphalt covered the ramp's north-east corner (found by tools/westbridge-plan/sawyer-checks.luau,
-- 2026-12-16): cut the well out of it, leaving a union called TurningCircle in its place, with
-- precise collisions (the default hull left an invisible lip over the ramp). The union keeps the
-- disc's size and place (DiscSize, DiscCFrame), so running this again re-cuts a fresh disc.
-- Returns 1 if it cut.
function SW.cutCircle()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local roads = workspace:FindFirstChild("Westbridge")
	roads = roads and roads:FindFirstChild("CommercePark")
	roads = roads and roads:FindFirstChild("Roads")
	local sr = roads and roads:FindFirstChild("ServiceRoad")
	local disc = sr and sr:FindFirstChild("TurningCircle")
	if not disc then return 0 end
	if disc:IsA("UnionOperation") then
		local size, at = disc:GetAttribute("DiscSize"), disc:GetAttribute("DiscCFrame")
		if not (size and at) then return 0 end
		local fresh = Instance.new("Part")
		fresh.Shape = Enum.PartType.Cylinder
		fresh.Size, fresh.CFrame = size, at
		fresh.Color, fresh.Material, fresh.MaterialVariant = disc.Color, disc.Material, disc.MaterialVariant
		fresh.Anchored, fresh.CanCollide, fresh.CanTouch, fresh.CastShadow = true, disc.CanCollide, disc.CanTouch, disc.CastShadow
		for k, v in disc:GetAttributes() do fresh:SetAttribute(k, v) end
		fresh.Name = disc.Name
		fresh.Parent = disc.Parent
		disc:Destroy()
		disc = fresh
	elseif not disc:IsA("Part") then
		return 0
	end
	local cutter = Instance.new("Part")
	cutter.Anchored = true
	cutter.Size = V(WELL.x1 - WELL.x0, 4, WELL.z1 - WELL.z0)
	cutter.CFrame = CFrame.new((WELL.x0 + WELL.x1) / 2, 0, (WELL.z0 + WELL.z1) / 2)
	local u = disc:SubtractAsync({ cutter }, Enum.CollisionFidelity.PreciseConvexDecomposition, Enum.RenderFidelity.Precise)
	cutter:Destroy()
	u.Name = disc.Name
	u.UsePartColor = true
	u.Color, u.Material, u.MaterialVariant = disc.Color, disc.Material, disc.MaterialVariant
	u.Anchored, u.CanCollide, u.CanTouch, u.CastShadow = true, disc.CanCollide, disc.CanTouch, disc.CastShadow
	for k, v in disc:GetAttributes() do u:SetAttribute(k, v) end
	u:SetAttribute("CutFor", "Sawyer truck well")
	u:SetAttribute("DiscSize", disc.Size)
	u:SetAttribute("DiscCFrame", disc.CFrame)
	u.Parent = disc.Parent
	disc:Destroy()
	return 1
end

function SW.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	m:SetAttribute("Lights", LIGHTS)
	return m, WB.finish(m)
end

SW.STORE, SW.SHED, SW.LANE, SW.WELL, SW.DOCKS, SW.LOT = STORE, SHED, LANE, WELL, DOCKS, LOT
return SW
