--!nocheck
-- (Milestone 12.4) Westbridge Auto Service: Motor Row's fourth business (lot 4, x 204..285,
-- z -749..-603, on Commerce Way). Construction approved 2026-12-18 (docs/world/MOTOR_ROW_PLAN.md,
-- step 4, picture 24): red brick, cream trim, forest green doors, the stepped parapet with its
-- clock; five 10 x 10 bays (quick service and oil, two lifts, wheel alignment, tyres); the office at
-- the east end (reception and waiting, an accessible restroom, the service manager, the staff room);
-- the parts store, tyre store, fluids room and tools room behind the bays; five customer spaces (the
-- accessible one by the walk) and a fenced yard of seven spaces behind, reached by a one-lane drive.
-- Every bay and space says which vehicles fit it (Fits; FitNote where one doesn't): Car, SUV, Pickup.
-- The layout is tools/westbridge-plan/motor-row-plan.luau's AS, checked by motor-row-auto-service.luau
-- (a sedan and the premium SUV into every bay, the work pickup into bays 1 to 4; cars backed into
-- all seven yard spaces and out onto Commerce Way both ways; the eighth, at the dead end, needed 6 to 8
-- changes of direction, so since 2026-12-18 its corner is a hatched turning area).
--
-- Sections, in Workspace.Westbridge.MotorRow.AutoService, run in this order (after MotorRow Streets
-- and CommerceCrossing, and after CollisionRecovery Site, which cuts the same sidewalk part):
--   Site      the driveway (Commerce Way's south walk carried across it level, the bike lane dashed),
--             the front lot, the customer spaces (the accessible one, its hatched aisle and a kerb
--             ramp of 1 in 12 beside the walk), the walk to the office, the yard drive and its gate,
--             the yard (seven spaces, WAITING and READY), the fences, the planting. It cuts Commerce
--             Way's south sidewalk and bike lane at the driveway, their sizes before kept in
--             attributes: run it again after Streets, CommerceCrossing or CollisionRecovery Site.
--   Building  the brick building: the five sectional doors under cream arches, the green name band,
--             the stepped parapet and its clock, the office front, the SERVICE blade sign; the roof.
--   Interior  the office's rooms; the five bays' equipment; the back rooms. Every workstation names
--             itself (Station attributes) for the gameplay to come; nothing works yet.
--   Lights    the yard's flood pole.
--   Signs     the accessible-parking sign, the yard's sign on the gate, the office's key drop.
--   Vehicles  cars from the master vehicle library (the builders make no vehicles).
-- Reuses the asset library's corrected pieces (DeskComputer, DeskComputerDual, BreakroomTable,
-- GrabBar, PaintPail, CMToolChest, CMAirCompressor, CMOilDrum, the chairs, the coffee brewer) and
-- Commercial Motors' and Collision & Recovery's lift and workbench; AS.saveLibrary saves its new
-- pieces (the alignment rack, tyre changer, wheel balancer, tyre rack, oil drain cart).
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay or gameplay. Lights: at most 16, none casting shadows.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)

local AS = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the paving's top; the walks' top (and the office's floor)
local SHOPY = 0.25 -- the shop's floor: sealed concrete, just above the paving
local FLOOR = WALKY
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The layout (motor-row-plan.luau's AS; world studs, north is -z)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LOT = box(204, 285, -749, -603)
local DRIVE = box(205, 225, -754, -749) -- the one driveway, 20 wide, two-way
local BLD = box(216, 283, -692, -647) -- the building, 67 x 45
local OFF_X = 273.2 -- the office's west line on the front (the east pier ends there)
local BAYS = { 222.2, 233.4, 244.6, 255.8, 267.0 } -- bay centres, 11.2 apart: doors 10 wide, piers 1.2
local DOOR_W, DOOR_TOP = 10, 10.25 -- the doors' clear width and their head (10 clear over the floor)
local BAY_Z = -668 -- the bays' back wall (its centre): 24 deep
local SI = box(BLD.x0 + 0.6, 273.0, BLD.z0 + 0.6, BAY_Z - 0.2) -- the shop's floor inside
local BI = box(BLD.x0 + 0.6, 273.0, BAY_Z + 0.2, BLD.z1 - 0.6) -- the back rooms
local OI = box(273.6, BLD.x1 - 0.6, BLD.z0 + 0.6, BLD.z1 - 0.6) -- the office inside
local PARTW = 273.3 -- the party wall between the shop and the office (273.0..273.6)
local CORR = box(OI.x0, 276.8, -676.875, -661.125) -- the office's corridor, 3.2 wide
local ROOM_X = 277.05 -- the corridor's east partition
local FRONT_STRIP = box(225, 278, -749, -745)
local WALK = box(278, 283, -749, -692) -- Commerce Way's sidewalk to the office door, flat
local STALL_X = { 227, 236, 245, 254, 263, 272 } -- 4 spaces and the accessible one, nose to the street
local HATCH = box(272, 278, -745, -727) -- the accessible space's aisle
local STALL_Z = { -745, -727 }
local RAMP = box(275, 278, -741, -734) -- the kerb ramp in the aisle, rising south (0.6 in 7)
local LANDING = box(275, 278, -734, -731)
local GATE_Z = -692
local YARD_DRIVE = box(205, 216, -692, -647)
local YARD = box(205, 283, -647, -605)
local YARD_STALLS = { 207, 216, 225, 234, 243, 252, 261 } -- 9 x 18, backed in (the eighth, x 270, taken out 2026-12-18)
local YARD_Z = { -623, -605 }
-- what each bay and parking space takes (the library's classes: Car = compact, sedan, premium sedan;
-- SUV = SUV, premium SUV; Pickup = the work pickup, checked, and the shorter off-road pickup). Not
-- served: the heavy-duty pickup, vans and trucks (Commercial Motors' truck shop).
local FITS_ALL, FITS_CARS = "Car, SUV, Pickup", "Car, SUV"
local SHORT = "18 deep: a pickup is 21"
local BAY_FITS = { FITS_ALL, FITS_ALL, FITS_ALL, FITS_CARS, FITS_CARS }
local BAY_NOTE = { nil, nil, nil, "The rack is too short for a pickup", "A pickup can't make the turn in" }

----------------------------------------------------------------------------------------------------
-- Looks: red brick, cream trim, forest green (the approved concept)
----------------------------------------------------------------------------------------------------
local BRICK_C = rgb(156, 74, 53) -- #9C4A35
local CREAM_C = rgb(241, 230, 207) -- #F1E6CF
local GREEN_C = rgb(47, 79, 58) -- #2F4F3A
local WHITE_T = rgb(250, 250, 246)
local GREY_T = rgb(96, 102, 110)
local BLACK_C = rgb(26, 27, 29)

local BRICK = { color = BRICK_C, finish = { material = Enum.Material.Brick } }
-- (painted: the metal and concrete finishes read grey and near-black on the shaded north front)
local PAINTED = { material = Enum.Material.SmoothPlastic }
local CREAM = { color = CREAM_C, finish = PAINTED }
local CREAMD = { color = CREAM_C, finish = PAINTED, collide = false }
local GREEN = { color = GREEN_C, finish = PAINTED }
local GREEND = { color = GREEN_C, finish = PAINTED, collide = false }
local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local CONC = { color = rgb(160, 162, 160), finish = { material = Enum.Material.Concrete } }
local PAINT = L.paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local YPAINT = { color = rgb(242, 194, 48), finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local DARK = { color = rgb(46, 50, 54), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal, collide = false }
local GLASS = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local MAT = { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false }
local LINING = { color = rgb(240, 238, 232), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(236, 236, 232), finish = Build.Finish.Plaster }
local ROOFM = { color = rgb(120, 122, 124), finish = { material = Enum.Material.Concrete } }
local IBLOCK = { color = rgb(226, 222, 212), finish = { material = Enum.Material.Concrete } } -- painted block inside
local TILEF = { color = rgb(196, 190, 178), finish = { material = Enum.Material.Marble } } -- the reception
local VINYL = { color = rgb(178, 170, 158), finish = { material = Enum.Material.SmoothPlastic } }
local WTILE = { color = rgb(226, 228, 226), finish = { material = Enum.Material.Marble } }
local SEALED = { color = rgb(150, 154, 156), finish = { material = Enum.Material.Concrete } }
local DECK = { color = rgb(214, 216, 216), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local JOIST = { color = rgb(84, 90, 96), finish = Build.Finish.Metal }
local DOORW = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local DOORS = { color = rgb(120, 126, 132), finish = Build.Finish.Metal } -- steel doors
local QUARTZ = { color = rgb(226, 224, 218), finish = { material = Enum.Material.Marble } }
local OAK = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local KRAFT = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local SCREEN = { color = rgb(24, 28, 34), finish = Build.Finish.Glass }
local BUTCHER = { color = rgb(184, 140, 92), finish = Build.Finish.Wood }
local SIGNBLUE = { color = rgb(40, 92, 168), finish = Build.Finish.Metal }
local POLE = { color = rgb(58, 62, 66), finish = Build.Finish.Metal }
local FENCEP = { color = rgb(150, 154, 158), finish = Build.Finish.Metal } -- galvanised posts and rails
local SLATS = { color = rgb(38, 44, 42), finish = { material = Enum.Material.Fabric } } -- privacy slats in the mesh
local YLIFT = { color = rgb(236, 186, 30), finish = Build.Finish.Metal }
local BENCHSTEEL = { color = rgb(64, 72, 82), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(30, 30, 32), finish = { material = Enum.Material.Fabric } }
local REDSTEEL = { color = rgb(170, 30, 34), finish = Build.Finish.Metal }
local PARTSC = { rgb(196, 48, 40), rgb(40, 104, 176), rgb(242, 194, 48), rgb(70, 76, 82), rgb(184, 148, 104), rgb(232, 120, 40) }

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold) -- the name, as Commerce Park's signs
local ROADF = Font.fromEnum(Enum.Font.BuilderSansBold)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left }

----------------------------------------------------------------------------------------------------
-- Helpers (as Collision & Recovery's)
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("AutoService") or Build.model(mr, "AutoService", {
		Business = "Westbridge Auto Service",
		Lot = 4,
		PlannedJobType = "AutoService", -- inert until a later milestone (never JobType)
		PlannedAddress = "Commerce Way (south), Motor Row",
		Ownable = false,
	})
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(r, name)
end

-- A world box between two corners (in either order).
local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

-- A wedge ramp from height y0 up to y1 over (x0..x1, z0..z1), rising towards `dir` ("E","W","N","S").
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, dir, look)
	local w, d = x1 - x0, z1 - z0
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

-- A sidewalk ramp for vehicles: its base from the ground to the paving's top, the wedge on it.
local function driveRamp(parent, x0, z0, x1, z1, dir)
	R(parent, "RampBase", x0, z0, x1, z1, 0, Y, L.walk)
	return ramp(parent, "DriveRamp", x0, z0, x1, z1, Y, WALKY, dir, L.walk)
end

local function words(part, face, rows, pps, font) return EK.words(part, face, rows, pps, font or SIGNF) end

-- A painted strip on the paving from a to b.
local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- Painted words on the paving that read the same way (`up`, horizontal) on one clear plate.
-- items: { at =, w =, h =, text =, colour = }.
local function floorWords(parent, up, items, y)
	local right = V(-up.Z, 0, up.X)
	local r0, r1, u0, u1 = math.huge, -math.huge, math.huge, -math.huge
	for _, it in items do
		local r, u = it.at:Dot(right), it.at:Dot(up)
		r0, r1 = math.min(r0, r - it.w / 2), math.max(r1, r + it.w / 2)
		u0, u1 = math.min(u0, u - it.h / 2), math.max(u1, u + it.h / 2)
	end
	local W, H, rc, uc = r1 - r0, u1 - u0, (r0 + r1) / 2, (u0 + u1) / 2
	local c = right * rc + up * uc
	local p0 = V(c.X, (y or Y) + 0.04, c.Z)
	local p = Build.part(parent, "FloorWords", V(H, 0.02, W), CFrame.lookAt(p0, p0 + right), GHOST)
	p.CanQuery = false
	p.CanTouch = false
	local rows = {}
	for _, it in items do
		local r, u = it.at:Dot(right) - rc, it.at:Dot(up) - uc
		table.insert(rows, { it.text, it.colour or rgb(240, 240, 234), 0.5 - (u + it.h / 2) / H, 0.5 - (u - it.h / 2) / H, x0 = 0.5 + (r - it.w / 2) / W, x1 = 0.5 + (r + it.w / 2) / W, font = BRAND })
	end
	words(p, Enum.NormalId.Top, rows, 24)
	return p
end

-- Ornamental grass (the lighter look-alike) and boxwood, seeded (the landscaping standard).
local function grass(parent, r, x, z, y)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.35))
end
local function shrub(parent, r, x, z, y, s)
	return Scene.place(parent, "Boxwood", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), s or r:NextNumber(1.0, 1.2))
end

-- Resizes `p` to the box, keeping its height; its first size and place are kept in attributes
-- (`key`Size, `key`Position), so a rerun starts from the original.
local function original(p, key)
	local s, c = p:GetAttribute(key .. "Size") or p.Size, p:GetAttribute(key .. "Position") or p.Position
	p:SetAttribute(key .. "Size", s)
	p:SetAttribute(key .. "Position", c)
	return s, c
end
local function reshape(p, x0, x1, z0, z1, c)
	p.Size = V(x1 - x0, p.Size.Y, z1 - z0)
	p.Position = V((x0 + x1) / 2, c.Y, (z0 + z1) / 2)
end

local function lamp(part, face, brightness, range, color)
	LIGHTS += 1
	return K.light(part, face, brightness, range, color)
end

-- A rod from a to b, square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- A round tube from a to b, diameter d.
local function tube(parent, name, a, b, d, look)
	local p = table.clone(look)
	p.shape = Enum.PartType.Cylinder
	return Build.part(parent, name, V((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), p)
end

-- A piece from the master asset library (GrindLineAssets), its base centred at `at`, its front
-- (-Z) to `facing`. mode: "solid", "soft" (walk-through), "tiny" (walk-through, no shadow).
local function lib(parent, kind, at, facing, mode, scale)
	return EK.prop(parent, kind, at, facing, scale, mode or "solid")
end
-- The library's desk computers face +X (their user's side): `toward` is the user's side here.
local function libComputer(parent, kind, at, toward)
	return lib(parent, kind, at, V(toward.Z, 0, -toward.X), "tiny")
end
-- The library's grab bar runs along X off a wall at -Z: a and b its ends on the wall face at the
-- bar's height (3.6 apart), n the wall's normal into the room.
local function libGrabBar(parent, a, b, n)
	local mid = (a + b) / 2
	return lib(parent, "GrabBar", V(mid.X, mid.Y - 0.15, mid.Z) + n * 0.135, -n, "tiny")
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

-- A sign board lettered on face `face`.
local function board(parent, name, x0, z0, x1, z1, y0, y1, face, rows, look, pps, font)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, look or GREEN)
	words(s, FACE[face], rows, pps or 40, font or BRAND)
	return s
end

-- A working door (DoorService swings it: a Hinge and a Slab) in a wall along X at z = `at`
-- (alongX) or along Z at x = `at`, across a0..a1, hinged at a0.
local function door(parent, alongX, a0, a1, at, y0, y1, look, name)
	local d = Build.model(parent, name or "Door", { OpenAngle = 95 })
	d:AddTag("Door")
	local function bx(n, b0, b1, t0, t1, c0, c1, lk)
		if alongX then return R(d, n, b0, at + t0, b1, at + t1, c0, c1, lk) end
		return R(d, n, at + t0, b0, at + t1, b1, c0, c1, lk)
	end
	local hinge = bx("Hinge", a0 + 0.03, a0 + 0.13, -0.05, 0.05, y0 + 0.05, y1 - 0.1, GHOST)
	local slab = bx("Slab", a0 + 0.08, a1 - 0.06, -0.08, 0.08, y0 + 0.05, y1 - 0.08, look)
	local parts = { slab }
	for _, s in { -1, 1 } do table.insert(parts, bx("Lever", a1 - 0.9, a1 - 0.3, s * 0.08, s * 0.2, y0 + 3.3, y0 + 3.45, STEEL)) end
	d.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	return d
end

-- A glowing panel (no light of its own) centred at (x, z), its underside at y.
local function panel(parent, x, z, w, d, y, look)
	return R(parent, "CeilingLight", x - w / 2, z - d / 2, x + w / 2, z + d / 2, y - 0.08, y, look or NEON)
end

-- A window in a wall opening on face f: the pane set back, a green frame, `bars` mullions, a cream
-- sill outside.
local function window(parent, f, a0, a1, y0, y1, bars)
	K.onFace(parent, f, "Glass", a0, a1, y0, y1, -0.4, -0.3, GLASS)
	K.onFace(parent, f, "Frame", a0, a0 + 0.25, y0, y1, -0.55, -0.15, GREEN)
	K.onFace(parent, f, "Frame", a1 - 0.25, a1, y0, y1, -0.55, -0.15, GREEN)
	K.onFace(parent, f, "Frame", a0, a1, y1 - 0.25, y1, -0.55, -0.15, GREEN)
	K.onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.25, -0.55, -0.15, GREEN)
	for k = 1, bars or 0 do
		local a = a0 + (a1 - a0) * k / (bars + 1)
		K.onFace(parent, f, "Mullion", a - 0.1, a + 0.1, y0, y1, -0.5, -0.2, GREEN)
	end
	K.onFace(parent, f, "Sill", a0 - 0.25, a1 + 0.25, y0 - 0.3, y0 + 0.05, -0.6, 0.25, CREAM)
end

-- A fence 8 high on the line t (along Z when alongZ, else along X) from a0 to a1: galvanised posts
-- about every 8, the mesh with dark privacy slats, a top and a bottom rail. `side` (+1 or -1) is
-- where the posts stand off the line (as Collision & Recovery's yard).
local FH = 8
local function fence(parent, alongZ, t, a0, a1, side)
	local m = WB.model(parent, "Fence", { Height = FH, Kind = "Chain-link with privacy slats" })
	local function r(name, b0, b1, c0, c1, y0, y1, look)
		if alongZ then return WB.rect(m, name, c0, b0, c1, b1, y0, y1, look) end
		return WB.rect(m, name, b0, c0, b1, c1, y0, y1, look)
	end
	local tc = t + side * 0.15
	local n = math.max(1, math.ceil((a1 - a0) / 8))
	for i = 0, n do
		local a = a0 + i * (a1 - a0) / n
		r("Post", a - 0.15, a + 0.15, tc - 0.15, tc + 0.15, 0, FH + 0.15, FENCEP)
	end
	r("Slats", a0, a1, tc - 0.05, tc + 0.05, 0.3, FH - 0.1, SLATS)
	r("Rail", a0, a1, tc - 0.09, tc + 0.09, FH - 0.2, FH, FENCEP)
	r("Rail", a0, a1, tc - 0.09, tc + 0.09, 0.25, 0.45, FENCEP)
	return m
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
-- Commerce Way's south sidewalk and eastbound bike lane (CommercePark) cut at the driveway: each
-- part keeps its west piece, its east piece is a clone tagged AutoServiceCut (removed again on a
-- rerun); returns the bike lane's look and heights.
local function cutCommerceWay()
	local cp = workspace.Westbridge:FindFirstChild("CommercePark")
	local cw = cp and cp:FindFirstChild("Roads") and cp.Roads:FindFirstChild("CommerceWay")
	assert(cw and cp:FindFirstChild("Walks"), "Site: build CommercePark Roads and Walks first")
	for _, d in cp:GetDescendants() do
		if d:GetAttribute("AutoServiceCut") then d:Destroy() end
	end
	local function find(container, name, zc)
		for _, p in container:GetChildren() do
			if p.Name == name and p:IsA("BasePart") then
				local s, c = p:GetAttribute("AutoServiceSize") or p.Size, p:GetAttribute("AutoServicePosition") or p.Position
				if math.abs(c.Z - zc) < 0.1 and c.X - s.X / 2 < DRIVE.x0 and c.X + s.X / 2 > DRIVE.x1 then return p end
			end
		end
		return nil
	end
	local function cut(p)
		local s, c = original(p, "AutoService")
		local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
		reshape(p, a0, DRIVE.x0, c.Z - s.Z / 2, c.Z + s.Z / 2, c)
		local east = p:Clone()
		for k in east:GetAttributes() do east:SetAttribute(k, nil) end
		east:SetAttribute("AutoServiceCut", true)
		east.Parent = p.Parent
		reshape(east, DRIVE.x1, a1, c.Z - s.Z / 2, c.Z + s.Z / 2, c)
		return s, c
	end
	local walk = find(cp.Walks, "Sidewalk", -751.5)
	assert(walk, "Site: Commerce Way's south sidewalk not found")
	cut(walk)
	local lane = find(cw, "BikeLane", -756)
	assert(lane, "Site: Commerce Way's eastbound bike lane not found")
	local ls, lc = cut(lane)
	return { color = lane.Color, finish = { material = lane.Material }, collide = false, shadow = false }, lc.Y - ls.Y / 2, lc.Y + ls.Y / 2
end

-- The white wheelchair symbol (Commerce Park's) at `c` on a blue ground, its top towards `up`.
local function wheelchair(parent, c, up, s, y)
	local right = V(-up.Z, 0, up.X)
	local function at(u, v) return c + up * (u * s) + right * (v * s) end
	WB.disc(parent, "Wheel", at(-0.9, -0.1), 1.75 * s, y, y + 0.04, PAINT)
	WB.disc(parent, "WheelHole", at(-0.9, -0.1), 1.3 * s, y, y + 0.06, BLUE)
	WB.disc(parent, "Head", at(2.6, -0.5), 0.5 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, y, y + 0.08, PAINT)
end

function AS.site()
	local m = section("Site")
	local r = Random.new(4401)

	-- 1. Commerce Way's walk and bike lane cut at the driveway; the walk carried across it level (a
	-- ramp for vehicles in its outer 1.5, a ramp down into the lot behind it), the crossing marked
	-- (people on foot have the right of way: from the Commons along Commerce Way, level all the way);
	-- the bike lane dashed across it
	local bike, by0, by1 = cutCommerceWay()
	local dw = WB.model(m, "Driveway", { Crossing = "Commerce Way's south walk" })
	driveRamp(dw, DRIVE.x0, -754, DRIVE.x1, -752.5, "S")
	R(dw, "Sidewalk", DRIVE.x0, -752.5, DRIVE.x1, -749, 0, WALKY, L.walk)
	driveRamp(dw, DRIVE.x0, -749, DRIVE.x1, -747, "N")
	for x = DRIVE.x0 + 1, DRIVE.x1 - 2.5, 4 do R(dw, "Stripe", x, -752.2, x + 2, -749.3, WALKY, WALKY + 0.03, PAINT) end
	for x = DRIVE.x0, DRIVE.x1 - 3.9, 8 do R(dw, "BikeLaneDash", x, -758, x + 4, -754, by0, by1, bike) end

	-- 2. the paving: the front lot and apron, the yard drive, the yard; concrete in front of the bays;
	-- the lawn strips along the lot lines
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", DRIVE.x0, -747, DRIVE.x1, STALL_Z[1], 0, Y, L.asphalt) -- the driveway, inside the lot
	R(pv, "Asphalt", DRIVE.x0, STALL_Z[1], WALK.x0, GATE_Z, 0, Y, L.asphalt) -- the front lot and apron
	R(pv, "Asphalt", YARD_DRIVE.x0, YARD_DRIVE.z0, YARD_DRIVE.x1, YARD_DRIVE.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", YARD.x0, YARD.z0, YARD.x1, YARD.z1, 0, Y, L.asphalt)
	R(pv, "BayApron", BLD.x0, GATE_Z - 6, OFF_X, GATE_Z, Y, Y + 0.012, CONC)
	R(pv, "Lawn", LOT.x0, LOT.z0, DRIVE.x0, LOT.z1, 0, 0.1, L.lawn) -- the Commons' side
	R(pv, "Lawn", WALK.x1, LOT.z0, LOT.x1, LOT.z1, 0, 0.1, L.lawn) -- to Collision & Recovery
	R(pv, "Lawn", DRIVE.x0, YARD.z1, WALK.x1, LOT.z1, 0, 0.1, L.lawn) -- behind the yard

	-- 3. walks (0.8): the walk from Commerce Way's sidewalk to the office door, flat and unbroken; the
	-- kerb ramp in the accessible space's aisle (0.6 in 7, beside the walk, not in it) and its
	-- landing onto the walk; the step at the staff door to the yard
	local wk = WB.model(m, "Walks")
	R(wk, "OfficeWalk", WALK.x0, WALK.z0, WALK.x1, WALK.z1, 0, WALKY, L.walk)
	ramp(wk, "CurbRamp", RAMP.x0, RAMP.z0, RAMP.x1, RAMP.z1, Y, WALKY, "S", L.walk)
	R(wk, "RampBase", RAMP.x0, RAMP.z0, RAMP.x1, RAMP.z1, 0, Y, L.walk)
	R(wk, "Landing", LANDING.x0, LANDING.z0, LANDING.x1, LANDING.z1, 0, WALKY, L.walk)
	R(wk, "YardStep", 274.0, BLD.z1, 277.4, BLD.z1 + 1.2, Y, 0.5, KERB)
	local wrk = WB.model(wk, "Ramp", { Gradient = "1 in 11.7", Rise = 0.6, Run = 7 })
	R(wrk, "EdgeStripe", RAMP.x0 - 0.25, RAMP.z0, RAMP.x0 - 0.05, LANDING.z1, Y, Y + 0.03, YPAINT)
	station(wk:FindFirstChild("CurbRamp"), "CurbRamp", 1, "Customers", { Gradient = "1 in 11.7" })

	-- 4. planting (the landscaping standard, the lighter grass; within the 200,000-triangle budget
	-- once the lighter boxwood is in): a raised bed along the frontage (clipped boxwood, grasses at the
	-- street); a clipped boxwood hedge on each side lot line along the front lot. No tree in front:
	-- the town's maple, even at its smallest, would hang over the sidewalk, the first space and the
	-- driver's view out of the driveway, and hide the blade sign (as at Collision & Recovery)
	local pl = WB.model(m, "Planting")
	local fb = WB.model(pl, "FrontageBed")
	local BED_Y = 0.72
	R(fb, "Kerb", FRONT_STRIP.x0, FRONT_STRIP.z0, FRONT_STRIP.x1, FRONT_STRIP.z1, 0, 0.65, KERB)
	R(fb, "Mulch", FRONT_STRIP.x0 + 0.3, FRONT_STRIP.z0 + 0.3, FRONT_STRIP.x1 - 0.3, FRONT_STRIP.z1 - 0.3, 0.65, BED_Y, L.mulch)
	local SIGN_X = (STALL_X[5] + STALL_X[6]) / 2
	for x = 226.6, 276.6, 3 do
		if math.abs(x - SIGN_X) > 1.3 then shrub(fb, r, x + r:NextNumber(-0.15, 0.15), -745.9, BED_Y) end
	end
	for x = 228.1, 275.6, 3 do
		if math.abs(x - SIGN_X) > 1.6 then grass(fb, r, x + r:NextNumber(-0.25, 0.25), -747.9 + r:NextNumber(-0.1, 0.1), BED_Y) end
	end
	local hw = WB.model(pl, "WestHedge", { Kind = "Clipped boxwood", Side = "The Commons" })
	local he = WB.model(pl, "EastHedge", { Kind = "Clipped boxwood", Side = "Collision & Recovery" })
	for z = -743.8, -694.5, 2.5 do
		shrub(hw, r, LOT.x0 + 0.45, z + r:NextNumber(-0.1, 0.1), 0.1, 0.9)
		shrub(he, r, (WALK.x1 + LOT.x1) / 2, z + r:NextNumber(-0.1, 0.1), 0.1, 0.95)
	end

	-- 5. the yard: fences (8 high, chain-link with privacy slats, as Collision & Recovery's) on the
	-- west, south and east lot lines; the gate across the yard drive at the building's front line, its
	-- two leaves open against the drive's sides (gameplay-ready: a YardGate)
	local fn = WB.model(m, "Fences")
	fence(fn, true, YARD.x0, GATE_Z + 0.3, YARD.z1 + 0.3, 1) -- the west, from the gate
	fence(fn, false, YARD.z1, YARD.x0, YARD.x1, -1) -- the south
	fence(fn, true, YARD.x1, BLD.z1, YARD.z1 + 0.3, -1) -- the east, from the building's corner
	local gate = WB.model(fn, "Gate", { Open = true, Width = YARD_DRIVE.x1 - YARD_DRIVE.x0, Leaves = 2 })
	R(gate, "Post", YARD.x0, GATE_Z - 0.3, YARD.x0 + 0.3, GATE_Z + 0.3, 0, FH + 0.4, FENCEP)
	local LEAF_L = (YARD_DRIVE.x1 - YARD_DRIVE.x0 - 0.6) / 2
	for i, x in { YARD.x0 + 0.42, YARD_DRIVE.x1 - 0.12 } do
		local lf = WB.model(gate, "Leaf", { Leaf = i, Length = LEAF_L, HingeX = x, HingeZ = GATE_Z })
		local z0, z1 = GATE_Z + 0.2, GATE_Z + LEAF_L - 0.1
		R(lf, "Stile", x - 0.1, z0, x + 0.1, z0 + 0.3, 0.3, FH, FENCEP)
		R(lf, "Stile", x - 0.1, z1 - 0.3, x + 0.1, z1, 0.3, FH, FENCEP)
		R(lf, "Rail", x - 0.1, z0, x + 0.1, z1, FH - 0.3, FH, FENCEP)
		R(lf, "Rail", x - 0.1, z0, x + 0.1, z1, 0.3, 0.6, FENCEP)
		R(lf, "Slats", x - 0.04, z0 + 0.3, x + 0.04, z1 - 0.3, 0.6, FH - 0.3, SLATS)
		rod(lf, "Brace", V(x, 0.7, z0 + 0.3), V(x, FH - 0.4, z1 - 0.3), 0.14, FENCEP)
	end
	station(gate, "YardGate", 1, "Yard")

	-- 6. markings: the customer spaces (the accessible one by the walk, its aisle hatched round the
	-- kerb ramp, wheel stops), the bays' numbers on the apron, the gate kept clear, the yard's spaces
	local mk = WB.model(m, "Markings")
	local st = WB.model(mk, "CustomerSpaces")
	for i = 1, 5 do paint(st, V(STALL_X[i], 0, STALL_Z[1]), V(STALL_X[i], 0, STALL_Z[2] - 0.3), 0.35, if i == 5 then BLUE else nil) end
	paint(st, V(STALL_X[6], 0, STALL_Z[1]), V(STALL_X[6], 0, STALL_Z[2] - 0.3), 0.35, BLUE)
	paint(st, V(HATCH.x0, 0, STALL_Z[2] - 0.3), V(HATCH.x1 - 0.3, 0, STALL_Z[2] - 0.3), 0.35, BLUE)
	for z = STALL_Z[1] + 0.6, STALL_Z[2] - 2.4, 2.6 do
		paint(st, V(HATCH.x0 + 0.4, 0, z + 2.2), V(RAMP.x0 - 0.4, 0, z), 0.3, BLUE) -- (west of the ramp)
	end
	for i = 1, 5 do
		local cx = (STALL_X[i] + STALL_X[i + 1]) / 2
		R(st, "WheelStop", cx - 2.6, STALL_Z[1] + 2.8, cx + 2.6, STALL_Z[1] + 3.4, Y, Y + 0.45, KERB) -- (the cars' noses clear of the bed)
		station(R(st, "CustomerSpace", STALL_X[i] + 0.2, STALL_Z[1], STALL_X[i + 1] - 0.2, STALL_Z[2], Y, Y + 5, GHOST), "CustomerParking", i, "Customers", { Accessible = i == 5, Fits = FITS_CARS, FitNote = SHORT })
	end
	local acc = WB.model(st, "AccessibleSpace")
	R(acc, "Blue", STALL_X[5] + 0.3, STALL_Z[1] + 3.6, STALL_X[6] - 0.3, STALL_Z[2] - 1, Y, Y + 0.02, BLUE)
	wheelchair(acc, V(SIGN_X, 0, -735.5), V(0, 0, -1), 1.2, Y)
	station(acc, "AccessibleParking", 1, "Customers", { Fits = FITS_CARS, FitNote = SHORT })
	for k, bx in BAYS do
		floorWords(mk, V(0, 0, 1), { { at = V(bx, 0, GATE_Z - 3.4), w = 7, h = 2.8, text = "BAY " .. k } }, Y + 0.012)
	end
	for z = GATE_Z - 4, GATE_Z - 1.4, 1.3 do paint(mk, V(YARD_DRIVE.x0 + 1, 0, z), V(YARD_DRIVE.x1 - 1, 0, z), 0.25, YPAINT) end -- keep the gate clear
	local ys = WB.model(mk, "YardSpaces")
	for _, x in YARD_STALLS do paint(ys, V(x, 0, YARD_Z[1]), V(x, 0, YARD_Z[2] - 0.3), 0.3) end
	local XL = YARD_STALLS[#YARD_STALLS] + 9
	paint(ys, V(XL, 0, YARD_Z[1]), V(XL, 0, YARD_Z[2] - 0.3), 0.3)
	paint(ys, V(YARD_STALLS[1], 0, YARD_Z[1]), V(XL, 0, YARD_Z[1]), 0.3)
	-- (2026-12-18) where the eighth space was: a turning area, hatched yellow, kept clear
	local ta = WB.model(ys, "TurningArea", { Kind = "Keep clear: turning" })
	for k = 0, 4 do
		local z0 = YARD_Z[1] + 1 + k * 3.6
		paint(ta, V(XL + 1, 0, z0), V(XL + 9, 0, math.min(z0 + 8, YARD_Z[2] - 1)), 0.3, YPAINT)
	end
	paint(ta, V(XL + 0.5, 0, YARD_Z[2] - 0.8), V(XL + 11.5, 0, YARD_Z[2] - 0.8), 0.3, YPAINT)
	for i, x in YARD_STALLS do
		local ready = i > 4
		station(R(ys, "YardSpace", x + 0.2, YARD_Z[1], x + 8.8, YARD_Z[2], Y, Y + 5, GHOST), "YardSpace", i, "Yard", { Holds = if ready then "Ready for collection" else "Waiting for service", Fits = FITS_CARS, FitNote = SHORT })
	end
	-- the words 1.9 clear of the stall line (2026-12-21, was 0.9): the yard cars' noses now stand 1.2 to
	-- 1.4 past it (see yardAt), and the words keep clear of them
	floorWords(ys, V(0, 0, 1), { { at = V(YARD_STALLS[1] + 18, 0, YARD_Z[1] - 3.4), w = 15, h = 3, text = "WAITING" } })
	floorWords(ys, V(0, 0, 1), { { at = V(YARD_STALLS[5] + 13.5, 0, YARD_Z[1] - 3.4), w = 12, h = 3, text = "READY" } })

	print("[AutoService] Site: built; Commerce Way's walk and bike lane cut at the driveway")
	return m
end

----------------------------------------------------------------------------------------------------
-- Building: red brick, cream trim, forest green doors. The front: five sectional doors under cream
-- arches, the green name band, the cream cornice, the stepped parapet and its clock, the office's
-- window and glazed door, the SERVICE blade sign over the yard drive at the west corner.
----------------------------------------------------------------------------------------------------
local TOP, CORN, PARA, COPE = 16, 16.7, 17.8, 18.2 -- the brick's top, the cornice, the parapet, its coping
local DECKY = 15.2 -- the roof deck's underside
local CEIL = 10.5 -- the office's ceiling
local FN = { runsX = true, t = BLD.z0, out = -1 } -- the front (Commerce Way)
local FS = { runsX = true, t = BLD.z1, out = 1 } -- the back (the yard)
local FW = { runsX = false, t = BLD.x0, out = -1 } -- the west (the yard drive)
local FE = { runsX = false, t = BLD.x1, out = 1 } -- the east (the hedge, Collision & Recovery)
local OFFICE_DOOR = { 278.2, 282.2 } -- the glazed door at the walk (4.0 wide: 3.4 clear between the frames)
local OFFICE_WIN = { 274.2, 277.8 }
local HOLES = { N = {}, S = {}, W = {}, E = {} }
for _, bx in BAYS do table.insert(HOLES.N, { bx - DOOR_W / 2, bx + DOOR_W / 2, 0, DOOR_TOP }) end
table.insert(HOLES.N, { OFFICE_WIN[1], OFFICE_WIN[2], 2.5, 9.0 })
table.insert(HOLES.N, { OFFICE_DOOR[1], OFFICE_DOOR[2], 0, 8.6 })
HOLES.S = {
	{ 220.0, 223.4, 0, 8.2 }, -- the parts store's door to the yard
	{ 266.0, 269.4, 0, 8.2 }, -- the tools room's
	{ 274.0, 277.4, 0, 8.6 }, -- the staff room's
}
HOLES.W = { { -663, -659, 4.6, 8.8 }, { -655, -651, 4.6, 8.8 } } -- the parts store's windows
HOLES.E = { { -667.4, -662.6, 4.2, 8.4 }, { -658.5, -651.5, 4.2, 8.4 } } -- the manager's and the staff room's

-- A segmental arch of seven cream voussoirs (the keystone a little larger) over the door at bx.
local ARCH_IN, ARCH_T = 11.25, 0.65 -- the arch's inner crown; its depth
local function arch(parent, bx)
	local m = WB.model(parent, "Arch")
	local half, rise = DOOR_W / 2 + 0.35, ARCH_IN - DOOR_TOP
	local R0 = (half * half + rise * rise) / (2 * rise)
	local th = math.asin(half / R0)
	local yc = ARCH_IN - R0
	local rm = R0 + ARCH_T / 2
	for i = 1, 7 do
		local phi = -th + (i - 0.5) * (2 * th / 7)
		local key = i == 4
		local w = 2 * rm * math.sin(th / 7) + 0.04 + (if key then 0.25 else 0)
		local h = ARCH_T + (if key then 0.2 else 0)
		local c = V(bx + rm * math.sin(phi), yc + rm * math.cos(phi) + (if key then 0.1 else 0), BLD.z0 - 0.08)
		Build.part(m, if key then "Keystone" else "Voussoir", V(w, h, 0.16), CFrame.new(c) * CFrame.Angles(0, 0, -phi), CREAM)
	end
	return m
end

-- A sectional door (forest green, four sections, the top one glazed) in bay k: shut, in the
-- opening; open, its sections up on the tracks under the roof.
local GROOVE = { color = rgb(30, 52, 38), finish = Build.Finish.Metal, collide = false }
local function sectionalDoor(parent, k, open)
	local bx = BAYS[k]
	local a0, a1 = bx - DOOR_W / 2, bx + DOOR_W / 2
	local d = WB.model(parent, "BayDoor", { Bay = k, Open = open, Width = DOOR_W, Height = DOOR_TOP - SHOPY, Kind = "Sectional, glazed" })
	local z0 = SI.z0 -- the wall's inside face
	for _, x in { a0 - 0.22, a1 + 0.02 } do
		R(d, "Track", x, z0, x + 0.2, z0 + 0.25, SHOPY, DOOR_TOP + 0.6, DARK)
		R(d, "Track", x, z0, x + 0.2, z0 + 11.2, DOOR_TOP + 0.6, DOOR_TOP + 0.8, DARK)
	end
	R(d, "Operator", bx - 0.6, z0 + 11.2, bx + 0.6, z0 + 12.6, DOOR_TOP + 0.5, DOOR_TOP + 1.1, DARK)
	local SEC = { SHOPY, 2.75, 5.25, 7.75, DOOR_TOP } -- the sections' joints
	if open then
		local y = DOOR_TOP + 0.6
		local function at(h) return z0 + 0.4 + (h - SHOPY) end -- (the bottom section ends nearest the opening)
		R(d, "Sections", a0 + 0.25, at(SHOPY), a1 - 0.25, at(DOOR_TOP), y - 0.15, y, GREEN)
		for j = 2, 4 do R(d, "Joint", a0 + 0.25, at(SEC[j]) - 0.04, a1 - 0.25, at(SEC[j]) + 0.04, y - 0.17, y - 0.15, GROOVE) end
		for j = 0, 3 do
			local w0 = a0 + 0.45 + j * 2.35
			R(d, "Glazing", w0, at(8.1), w0 + 2.0, at(9.7), y - 0.17, y - 0.15, GLASS)
		end
		R(d, "BottomBar", a0 + 0.25, at(SHOPY), a1 - 0.25, at(SHOPY) + 0.15, y - 0.3, y, DARK)
	else
		K.onFace(d, FN, "Sections", a0, a1, SHOPY, DOOR_TOP, -0.45, -0.3, GREEN)
		for j = 2, 4 do K.onFace(d, FN, "Joint", a0, a1, SEC[j] - 0.04, SEC[j] + 0.04, -0.3, -0.28, GROOVE) end
		for j = 0, 3 do
			local w0 = a0 + 0.45 + j * 2.35
			K.onFace(d, FN, "Glazing", w0, w0 + 2.0, 8.1, 9.7, -0.3, -0.27, GLASS)
		end
		K.onFace(d, FN, "Handle", bx - 0.6, bx + 0.6, 1.0, 1.2, -0.27, -0.15, STEEL)
	end
	-- the jambs' guards (yellow steel, at the foot of each pier)
	for _, g in { { a0 - 0.55, a0 }, { a1, a1 + 0.55 } } do
		R(d, "JambGuard", g[1], BLD.z0 - 0.35, g[2], BLD.z0, 0, 3.4, YLIFT)
	end
	return d
end

function AS.building()
	local m = section("Building")

	-- the walls: red brick 0.6 thick to 16 (inside too: a traditional brick shop), the cream cornice,
	-- the brick parapet with its cream coping; the office's walls lined inside
	local wl = WB.model(m, "Walls")
	local SPEC = { -- face, runs along X, a0, a1, t0..t1, holes
		{ FN, true, BLD.x0, BLD.x1, BLD.z0, BLD.z0 + 0.6, HOLES.N },
		{ FS, true, BLD.x0, BLD.x1, BLD.z1 - 0.6, BLD.z1, HOLES.S },
		{ FW, false, BLD.z0 + 0.6, BLD.z1 - 0.6, BLD.x0, BLD.x0 + 0.6, HOLES.W },
		{ FE, false, BLD.z0 + 0.6, BLD.z1 - 0.6, BLD.x1 - 0.6, BLD.x1, HOLES.E },
	}
	for _, s in SPEC do K.wall(wl, "Brick", s[2], s[3], s[4], s[5], s[6], 0, TOP, s[7], BRICK) end
	for _, c in { { BLD.x0, BLD.z0, BLD.x1, BLD.z0 + 0.6 }, { BLD.x0, BLD.z1 - 0.6, BLD.x1, BLD.z1 }, { BLD.x0, BLD.z0 + 0.6, BLD.x0 + 0.6, BLD.z1 - 0.6 }, { BLD.x1 - 0.6, BLD.z0 + 0.6, BLD.x1, BLD.z1 - 0.6 } } do
		R(wl, "Cornice", c[1] - 0.2, c[2] - (if c[2] == BLD.z0 then 0.2 else 0), c[3] + 0.2, c[4] + (if c[4] == BLD.z1 then 0.2 else 0), TOP, CORN, CREAM)
		R(wl, "Parapet", c[1], c[2], c[3], c[4], CORN, PARA, BRICK)
		R(wl, "Coping", c[1] - 0.2, c[2] - (if c[2] == BLD.z0 then 0.2 else 0), c[3] + 0.2, c[4] + (if c[4] == BLD.z1 then 0.2 else 0), PARA, COPE, CREAM)
	end
	-- the stepped parapet over the middle bays, its clock (cream face, green rim and hands)
	local sp = WB.model(wl, "SteppedParapet")
	R(sp, "Brick", 229, BLD.z0, 260, BLD.z0 + 0.6, COPE, 20, BRICK)
	R(sp, "Cap", 228.8, BLD.z0 - 0.2, 260.2, BLD.z0 + 0.7, 20, 20.3, CREAM)
	R(sp, "Brick", 236, BLD.z0, 253, BLD.z0 + 0.6, 20.3, 22, BRICK)
	R(sp, "Cap", 235.8, BLD.z0 - 0.2, 253.2, BLD.z0 + 0.7, 22, 22.3, CREAM)
	local ck = WB.model(sp, "Clock", { Kind = "Street-front clock" })
	local cc = V(244.6, 19.9, BLD.z0)
	tube(ck, "Rim", cc + V(0, 0, -0.02), cc + V(0, 0, -0.3), 3.3, GREEND)
	tube(ck, "Face", cc + V(0, 0, -0.3), cc + V(0, 0, -0.38), 3.0, { color = CREAM_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false })
	for i = 0, 11 do
		local a = i * math.pi / 6
		local p = cc + V(math.sin(a) * 1.25, math.cos(a) * 1.25, -0.4)
		Build.part(ck, "Mark", V(0.1, if i % 3 == 0 then 0.32 else 0.18, 0.04), CFrame.new(p) * CFrame.Angles(0, 0, -a), { color = GREEN_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false })
	end
	for _, hnd in { { 0.85, math.rad(300), 0.12 }, { 1.15, math.rad(60), 0.08 } } do -- ten past ten
		local dir = V(-math.sin(hnd[2]), math.cos(hnd[2]), 0) -- (seen from the street, looking south)
		Build.part(ck, "Hand", V(hnd[3], hnd[1], 0.04), CFrame.new(cc + dir * hnd[1] / 2 + V(0, 0, -0.43)) * CFrame.Angles(0, 0, hnd[2]), { color = GREEN_C, finish = Build.Finish.Metal, collide = false, shadow = false })
	end
	tube(ck, "Boss", cc + V(0, 0, -0.38), cc + V(0, 0, -0.47), 0.3, GREEND)

	-- the name band: green, a cream border, WESTBRIDGE AUTO SERVICE in cream serif letters
	local nb = WB.model(wl, "NameBand")
	local band = K.onFace(nb, FN, "Band", 222, 268, 12.15, 14.55, 0, 0.15, GREEND)
	words(band, FACE.N, { { "WESTBRIDGE AUTO SERVICE", CREAM_C, 0.16, 0.84, x0 = 0.04, x1 = 0.96 } }, 20, SERIF)
	K.onFace(nb, FN, "Border", 222, 268, 14.43, 14.55, 0.15, 0.2, CREAMD)
	K.onFace(nb, FN, "Border", 222, 268, 12.15, 12.27, 0.15, 0.2, CREAMD)
	K.onFace(nb, FN, "Border", 222, 222.12, 12.27, 14.43, 0.15, 0.2, CREAMD)
	K.onFace(nb, FN, "Border", 267.88, 268, 12.27, 14.43, 0.15, 0.2, CREAMD)
	-- three gooseneck lamps over the band (two lit)
	for i, x in { 230, 245, 260 } do
		local gn = WB.model(nb, "GooseneckLamp")
		rod(gn, "Arm", V(x, 15.6, BLD.z0), V(x, 15.6, BLD.z0 - 1.3), 0.12, GREEND)
		rod(gn, "Drop", V(x, 15.6, BLD.z0 - 1.3), V(x, 15.15, BLD.z0 - 1.45), 0.12, GREEND)
		WB.disc(gn, "Shade", V(x, 0, BLD.z0 - 1.5), 0.55, 14.85, 15.15, GREEND)
		local lens = WB.disc(gn, "Lens", V(x, 0, BLD.z0 - 1.5), 0.42, 14.8, 14.85, NEON)
		lens:AddTag("WestbridgeNightLight")
		if i ~= 2 then lamp(lens, Enum.NormalId.Bottom, 1.0, 22) end
	end

	-- the arches over the doors; the doors (bays 1, 3 and 4 open, 2 and 5 shut)
	local dr = WB.model(m, "BayDoors")
	-- (Level 13) the jobs' way in: the guide leads to this door before the floor inside
	WB.workEntrance(dr, V(BAYS[3], SHOPY, BLD.z0 + 0.5), V(0, 0, -1), "Westbridge Auto Service", "service bay door")
	for k, bx in BAYS do
		arch(dr, bx)
		station(sectionalDoor(dr, k, k == 1 or k == 3 or k == 4), "BayDoor", k, "Shop", { BayKind = ({ "Quick service and oil", "Lift", "Lift", "Wheel alignment", "Tyres" })[k], Fits = BAY_FITS[k], FitNote = BAY_NOTE[k] })
		R(dr, "DoorSill", bx - DOOR_W / 2, BLD.z0, bx + DOOR_W / 2, SI.z0, 0, SHOPY, SEALED)
	end

	-- the office front: the window and the glazed door (green frames), a cream lintel over both, the
	-- OFFICE board, a lantern by the door; the landing level with the walk
	local of = WB.model(m, "OfficeFront")
	window(of, FN, OFFICE_WIN[1], OFFICE_WIN[2], 2.5, 9.0, 1)
	local gd = WB.model(of, "GlassDoors")
	local a0, a1 = OFFICE_DOOR[1], OFFICE_DOOR[2]
	K.onFace(gd, FN, "Frame", a0, a0 + 0.3, FLOOR, 8.6, -0.55, -0.15, GREEN)
	K.onFace(gd, FN, "Frame", a1 - 0.3, a1, FLOOR, 8.6, -0.55, -0.15, GREEN)
	K.onFace(gd, FN, "Header", a0, a1, 7.6, 8.6, -0.55, -0.15, GREEN)
	K.onFace(gd, FN, "Transom", a0 + 0.3, a1 - 0.3, 7.85, 8.4, -0.4, -0.3, GLASS)
	local mid = (a0 + a1) / 2
	K.onFace(gd, FN, "Leaf", a0 + 0.3, mid - 0.04, FLOOR, 7.6, -0.38, -0.32, LEAF)
	K.onFace(gd, FN, "Leaf", mid + 0.04, a1 - 0.3, FLOOR, 7.6, -0.38, -0.32, LEAF)
	for _, s in { -1, 1 } do K.onFace(gd, FN, "Handle", mid + s * 0.35 - 0.06, mid + s * 0.35 + 0.06, FLOOR + 3, FLOOR + 5.4, -0.3, -0.15, STEEL) end
	K.onFace(gd, FN, "Mat", a0 - 0.2, a1 + 0.2, FLOOR, FLOOR + 0.04, -3.4, -0.6, MAT)
	R(gd, "Threshold", a0, BLD.z0, a1, BLD.z0 + 0.6, 0, FLOOR, KERB) -- (level: the walk, the doorway, the floor)
	station(gd, "Entrance", 1, "Reception", { Accessible = true, Level = true })
	K.onFace(of, FN, "Lintel", 273.8, 282.8, 9.3, 10.0, 0, 0.15, CREAM)
	board(of, "OfficeBoard", 276.0, BLD.z0 - 0.2, 281.0, BLD.z0 - 0.05, 10.3, 11.5, "N", { { "OFFICE", CREAM_C, 0.14, 0.86 } }, GREEND, 40)
	local ln = WB.model(of, "Lantern")
	K.onFace(ln, FN, "Bracket", 282.45, 282.75, 7.6, 7.8, 0, 0.5, GREEN) -- (east of the door, over the key drop)
	K.onFace(ln, FN, "Body", 282.35, 282.85, 6.8, 7.6, 0.35, 0.85, GREEN)
	local lens = K.onFace(ln, FN, "Glass", 282.4, 282.8, 6.9, 7.5, 0.3, 0.9, NEON)
	lens:AddTag("WestbridgeNightLight")
	lamp(lens, nil, 0.8, 14)
	-- the windows on the sides
	local sw = WB.model(m, "SideWindows")
	for _, h in HOLES.W do window(sw, FW, h[1], h[2], h[3], h[4], 1) end
	for _, h in HOLES.E do window(sw, FE, h[1], h[2], h[3], h[4], 1) end

	-- the SERVICE blade sign on the west wall at the front corner, over the yard drive (9.5 clear)
	local bs = WB.model(m, "BladeSign")
	local sb = R(bs, "Panel", 212.8, BLD.z0 + 0.25, 215.8, BLD.z0 + 0.55, 9.5, 17.5, GREEND)
	local rows = {}
	for i, ch in { "S", "E", "R", "V", "I", "C", "E" } do table.insert(rows, { ch, CREAM_C, 0.04 + (i - 1) * 0.131, 0.04 + i * 0.131 - 0.01, x0 = 0.15, x1 = 0.85 }) end
	words(sb, FACE.N, rows, 30, SERIF)
	words(sb, FACE.S, rows, 30, SERIF)
	for _, q in { { 9.5, 9.62 }, { 17.38, 17.5 } } do R(bs, "Border", 212.8, BLD.z0 + 0.22, 215.8, BLD.z0 + 0.58, q[1], q[2], CREAMD) end
	for _, y in { 10.4, 16.6 } do R(bs, "Bracket", 215.8, BLD.z0 + 0.32, BLD.x0, BLD.z0 + 0.48, y - 0.1, y + 0.1, GREEND) end

	-- the roof: the deck behind the parapet, steel joists under it in the shop; the office's ceiling
	local rf = WB.model(m, "Roof")
	R(rf, "Deck", BLD.x0 + 0.6, BLD.z0 + 0.6, BLD.x1 - 0.6, BLD.z1 - 0.6, DECKY, DECKY + 0.4, DECK)
	R(rf, "Membrane", BLD.x0 + 0.6, BLD.z0 + 0.6, BLD.x1 - 0.6, BLD.z1 - 0.6, DECKY + 0.4, DECKY + 0.45, ROOFM)
	for _, x in { 227.8, 239.0, 250.2, 261.4 } do R(rf, "Joist", x - 0.25, SI.z0, x + 0.25, BLD.z1 - 0.6, DECKY - 1.3, DECKY, JOIST) end
	R(rf, "Ceiling", OI.x0, OI.z0, OI.x1, OI.z1, CEIL, CEIL + 0.15, CEILING)
	print("[AutoService] Building: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
-- A partition from y0 (default the office's floor) to `top`, 0.25 thick, centred on `c`.
local function partition(parent, alongX, a0, a1, c, holes, look, y0, top)
	K.wall(parent, "Partition", alongX, a0, a1, c - 0.125, c + 0.125, y0 or FLOOR, top or CEIL, holes or {}, look or LINING)
end

-- A counter: a dark kick, a body, a stone top (h high), standing on `y` (default the office floor).
local function counter(parent, name, x0, z0, x1, z1, h, body, top, y)
	y = y or FLOOR
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, y, y + 0.4, DARK)
	R(m, "Body", x0, z0, x1, z1, y + 0.4, y + h - 0.2, body or GREEN)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, y + h - 0.2, y + h, top or QUARTZ)
	return m
end

-- A desk: a top on two panel ends.
local function desk(parent, x0, z0, x1, z1, h, y)
	y = y or FLOOR
	local m = WB.model(parent, "Desk")
	R(m, "Top", x0, z0, x1, z1, y + h - 0.2, y + h, OAK)
	if (z1 - z0) > (x1 - x0) then
		for _, z in { z0 + 0.2, z1 - 0.4 } do R(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, y, y + h - 0.2, DARK) end
	else
		for _, x in { x0 + 0.2, x1 - 0.4 } do R(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, y, y + h - 0.2, DARK) end
	end
	return m
end

-- Open shelving (its length along X or Z) standing on y, n shelves of boxed parts.
local function shelving(parent, name, x0, z0, x1, z1, y, h, n, seed)
	local m = WB.model(parent, name)
	local frame = { color = rgb(70, 76, 82), finish = Build.Finish.Metal }
	local alongX = (x1 - x0) >= (z1 - z0)
	if alongX then
		R(m, "End", x0, z0, x0 + 0.15, z1, y, y + h, frame)
		R(m, "End", x1 - 0.15, z0, x1, z1, y, y + h, frame)
	else
		R(m, "End", x0, z0, x1, z0 + 0.15, y, y + h, frame)
		R(m, "End", x0, z1 - 0.15, x1, z1, y, y + h, frame)
	end
	local step = (h - 0.3) / n
	for i = 0, n - 1 do
		local sy = y + 0.25 + i * step
		R(m, "Shelf", x0, z0, x1, z1, sy, sy + 0.1, frame)
		local a0, a1 = if alongX then x0 + 0.2 else z0 + 0.2, if alongX then x1 - 0.2 else z1 - 0.2
		local k = 4
		local seg = (a1 - a0) / k
		for j = 1, k do
			local s0, s1 = a0 + (j - 1) * seg + 0.08, a0 + j * seg - 0.08
			local hh = math.min(1.3, step - 0.35) * (0.6 + 0.4 * ((seed * 7 + i * 3 + j) % 4) / 3)
			local lk = if (seed + i + j) % 3 == 0 then KRAFT else { color = PARTSC[(seed + i * 2 + j) % #PARTSC + 1], finish = { material = Enum.Material.SmoothPlastic } }
			if alongX then R(m, "Parts", s0, z0 + 0.15, s1, z1 - 0.15, sy + 0.1, sy + 0.1 + hh, lk) else R(m, "Parts", x0 + 0.15, s0, x1 - 0.15, s1, sy + 0.1, sy + 0.1 + hh, lk) end
		end
	end
	return m
end

local function chair(parent, x, z, dir, y)
	return lib(parent, "CateringConferenceChair", V(x, y or FLOOR, z), dir, "soft")
end

-- A screen (dark glass, lettering) on face `face`.
local function tv(parent, name, x0, z0, x1, z1, y0, y1, face, rows)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, SCREEN)
	words(s, FACE[face], rows, 40, BRAND)
	return s
end

-- The office: the reception and waiting room at the front (the service counter with its low
-- section, the cashier's terminal, chairs, coffee, a screen); the corridor down the west side to the
-- accessible restroom, the service manager's office and the staff room, with doors into the shop.
local function office(m)
	local of = WB.model(m, "Office")
	-- partitions: the reception's back (the door into the corridor), the corridor's east side (the
	-- restroom's and the manager's doors), between the rooms, the staff room's front
	partition(of, true, ROOM_X + 0.125, OI.x1, -677, {})
	partition(of, true, OI.x0, ROOM_X - 0.125, -677, { { OI.x0 + 0.1, CORR.x1, FLOOR, 8.6 } })
	partition(of, false, -676.875, -661.125, ROOM_X, { { -673.6, -669.9, FLOOR, 8.6 }, { -667.4, -664.4, FLOOR, 8.6 } })
	partition(of, true, ROOM_X + 0.125, OI.x1, -669, {})
	partition(of, true, OI.x0, OI.x1, -661, { { OI.x0 + 0.1, CORR.x1, FLOOR, 8.6 } })
	door(of, true, OI.x0 + 0.1, CORR.x1, -677, FLOOR, 8.6, DOORW, "Door")
	door(of, true, OI.x0 + 0.1, CORR.x1, -661, FLOOR, 8.6, DOORW, "Door")
	-- the lining on the office's brick (the party wall, the front, the east wall, the back)
	local LH = {}
	for _, h in HOLES.E do table.insert(LH, h) end
	K.wall(of, "Lining", false, OI.z0, OI.z1, OI.x1 - 0.05, OI.x1, FLOOR, CEIL, LH, LINING)
	K.wall(of, "Lining", true, OI.x0, OI.x1, OI.z0, OI.z0 + 0.05, FLOOR, CEIL, { { OFFICE_WIN[1], OFFICE_WIN[2], 2.5, 9.0 }, { OFFICE_DOOR[1], OFFICE_DOOR[2], 0, 8.6 } }, LINING)
	K.wall(of, "Lining", true, OI.x0, OI.x1, OI.z1 - 0.05, OI.z1, FLOOR, CEIL, { { 274.0, 277.4, 0, 8.6 } }, LINING)

	R(of, "Slab", OI.x0, OI.z0, OI.x1, OI.z1, 0, FLOOR - 0.05, KERB)
	-- the reception and waiting room
	local rp = WB.model(of, "Reception")
	R(rp, "Floor", OI.x0, OI.z0, OI.x1, -677.125, FLOOR - 0.05, FLOOR, TILEF)
	local c = counter(rp, "ServiceCounter", 275.6, -689.0, 277.4, -681.0, 3.6)
	R(c, "LowTop", 275.5, -690.6, 277.5, -689.0, FLOOR + 2.6, FLOOR + 2.8, QUARTZ) -- (2.8 high, for wheelchair users)
	R(c, "LowBody", 275.6, -690.5, 277.4, -689.0, FLOOR + 0.4, FLOOR + 2.6, GREEN)
	R(c, "Fascia", 277.4, -689.0, 277.45, -681.0, FLOOR + 1.6, FLOOR + 3.0, CREAM)
	libComputer(c, "DeskComputer", V(276.45, FLOOR + 3.6, -684.2), V(-1, 0, 0)) -- (the advisor's side)
	local pos = lib(c, "TCPosTerminal", V(276.9, FLOOR + 2.8, -689.8), V(1, 0, 0), "tiny")
	station(pos, "Cashier", 1, "Reception")
	chair(rp, 274.6, -684.6, V(1, 0, 0))
	station(c, "ServiceAdvisor", 1, "Reception", { Does = "Check-in, estimates, the customer's car" })
	station(R(rp, "CheckInPoint", 277.6, -689.6, 280.4, -682.0, FLOOR, FLOOR + 6, GHOST), "VehicleCheckIn", 1, "Reception")
	-- the waiting area along the east wall: three chairs, the coffee, a screen
	local wa = WB.model(rp, "Waiting")
	for _, z in { -686.4, -684.4, -682.4 } do chair(wa, 281.45, z, V(-1, 0, 0)) end
	local cf = counter(wa, "CoffeeStation", 280.9, -680.6, OI.x1 - 0.15, -678.8, 3.1, { color = CREAM_C, finish = { material = Enum.Material.SmoothPlastic } })
	lib(cf, "TCCoffeeBrewer", V(281.7, FLOOR + 3.1, -679.7), V(-1, 0, 0), "tiny", 0.75)
	tv(wa, "Screen", OI.x1 - 0.12, -688.4, OI.x1 - 0.05, -684.6, FLOOR + 5.0, FLOOR + 7.2, "W", {
		{ "WESTBRIDGE AUTO SERVICE", WHITE_T, 0.12, 0.42 },
		{ "Servicing  ·  Tyres  ·  Alignment  ·  Repairs", rgb(200, 204, 210), 0.56, 0.82 },
	})
	station(wa, "WaitingArea", 1, "Reception")
	lamp(panel(rp, 278.2, -685.5, 2.4, 1.2, CEIL), nil, 0.9, 20)
	panel(rp, 278.2, -680, 2.4, 1.2, CEIL)
	-- the staff's door into the shop behind the counter (a step down to the shop's floor)
	door(rp, false, -688.4, -685.4, PARTW, FLOOR, 8.6, DOORS, "ShopDoor")
	R(rp, "Threshold", 273.0, -688.4, OI.x0, -685.4, 0, FLOOR, KERB)
	R(rp, "Step", 272.2, -688.4, 273.0, -685.4, SHOPY, 0.55, KERB)

	-- the corridor (its door into the shop by bay 5's back corner)
	local co = WB.model(of, "Corridor")
	R(co, "Floor", CORR.x0, -676.875, CORR.x1 + 0.125, CORR.z1, FLOOR - 0.05, FLOOR, VINYL)
	door(co, false, -675.4, -672.4, PARTW, FLOOR, 8.6, DOORS, "ShopDoor")
	R(co, "Threshold", 273.0, -675.4, OI.x0, -672.4, 0, FLOOR, KERB)
	R(co, "Step", 272.2, -675.4, 273.0, -672.4, SHOPY, 0.55, KERB)
	panel(co, 275.2, -669, 1.4, 1.0, CEIL)
	board(co, "ShopSign", OI.x0 + 0.05, -671.8, OI.x0 + 0.12, -667.6, FLOOR + 8.8, FLOOR + 9.6, "E", { { "SHOP  ·  STAFF ONLY", BLACK_C, 0.15, 0.85 } }, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic }, collide = false }, 40)

	-- the restroom (one, accessible): the toilet against its back wall, the grab bars (the library's)
	-- on the east wall beside it and the back wall above the cistern, the vanity on the front wall; the
	-- door at the toilet's end, so a wheelchair comes in clear of the vanity
	local rr = WB.model(of, "Restroom")
	R(rr, "Floor", ROOM_X + 0.125, -676.875, OI.x1, -669.125, FLOOR - 0.05, FLOOR, WTILE)
	door(rr, false, -673.6, -669.9, ROOM_X, FLOOR, 8.6, DOORW, "Door") -- (3.7 wide, as Collision & Recovery's)
	lib(rr, "SawyerToilet", V(OI.x1 - 1.25, FLOOR, -670.6), V(0, 0, -1), "solid")
	libGrabBar(rr, V(OI.x1 - 0.05, FLOOR + 2.9, -669.6), V(OI.x1 - 0.05, FLOOR + 2.9, -673.2), V(-1, 0, 0))
	libGrabBar(rr, V(OI.x1 - 4.0, FLOOR + 3.5, -669.125), V(OI.x1 - 0.4, FLOOR + 3.5, -669.125), V(0, 0, -1))
	lib(rr, "SawyerVanity", V(280.4, FLOOR, -675.75), V(0, 0, 1), "solid")
	R(rr, "Mirror", 279.2, -676.75, 281.6, -676.69, FLOOR + 4.2, FLOOR + 7.2, MIRROR)
	board(rr, "Sign", ROOM_X - 0.2, -675.4, ROOM_X - 0.125, -674.4, FLOOR + 5, FLOOR + 6.2, "W", { { "RESTROOM", WHITE_T, 0.2, 0.8 } }, SIGNBLUE, 60)
	lamp(panel(rr, 279.7, -673, 2, 1.2, CEIL), nil, 0.7, 14)
	station(rr, "Restroom", 1, "Restroom", { Accessible = true })

	-- the service manager's office: a desk with two screens (the library's), a chair, a cabinet
	local mo = WB.model(of, "ManagerOffice")
	R(mo, "Floor", ROOM_X + 0.125, -668.875, OI.x1, -661.125, FLOOR - 0.05, FLOOR, VINYL)
	door(mo, false, -667.4, -664.4, ROOM_X, FLOOR, 8.6, DOORW, "Door")
	local dk = desk(mo, OI.x1 - 2.3, -667.8, OI.x1 - 0.1, -662.2, 2.6)
	libComputer(dk, "DeskComputerDual", V(OI.x1 - 1.0, FLOOR + 2.6, -665.0), V(-1, 0, 0))
	chair(mo, OI.x1 - 3.0, -665.0, V(1, 0, 0))
	R(mo, "Cabinet", ROOM_X + 0.3, -662.8, ROOM_X + 2.2, -661.3, FLOOR, FLOOR + 4.2, BENCHSTEEL)
	board(mo, "Planner", ROOM_X + 0.125, -668.6, ROOM_X + 0.2, -667.6, FLOOR + 4.0, FLOOR + 7.0, "E", { { "WEEK", BLACK_C, 0.05, 0.2 } }, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic }, collide = false }, 40)
	station(dk, "ServiceManager", 1, "Office", { Does = "Bookings, quotes, the day's work" })
	lamp(panel(mo, 279.7, -665, 2, 1.2, CEIL), nil, 0.7, 14)

	-- the staff room: the library's break-room table and four stacking chairs, a counter with a
	-- sink, a fridge, lockers; the door to the yard, and one to the tools room
	local sr = WB.model(of, "StaffRoom")
	R(sr, "Floor", OI.x0, -660.875, OI.x1, OI.z1, FLOOR - 0.05, FLOOR, VINYL)
	lib(sr, "BreakroomTable", V(279.4, FLOOR, -654.2), V(0, 0, -1), "solid")
	for _, cx in { 278.6, 280.2 } do
		lib(sr, "EventBanquetChair", V(cx, FLOOR, -656.05), V(0, 0, 1), "soft") -- (north of it, facing it)
		lib(sr, "EventBanquetChair", V(cx, FLOOR, -652.35), V(0, 0, -1), "soft")
	end
	counter(sr, "Counter", 279.0, -660.75, OI.x1 - 0.15, -658.9, 3.1, { color = CREAM_C, finish = { material = Enum.Material.SmoothPlastic } })
	R(sr, "Sink", 280.4, -660.4, 281.6, -659.3, FLOOR + 3.0, FLOOR + 3.12, STEEL)
	lib(sr, "CateringMiniFridge", V(278.1, FLOOR, -659.8), V(0, 0, 1), "solid")
	for i = 0, 2 do
		local x0 = 278.0 + i * 1.45
		R(sr, "Locker", x0, OI.z1 - 1.8, x0 + 1.4, OI.z1 - 0.05, FLOOR, FLOOR + 7, { color = GREEN_C, finish = Build.Finish.Metal })
		R(sr, "LockerVent", x0 + 0.4, OI.z1 - 1.83, x0 + 1.0, OI.z1 - 1.8, FLOOR + 5.6, FLOOR + 6.4, DARK)
	end
	door(sr, true, 274.0, 277.4, BLD.z1 - 0.3, FLOOR, 8.6, DOORS, "YardDoor")
	R(sr, "Threshold", 274.0, BLD.z1 - 0.6, 277.4, BLD.z1, 0, FLOOR, KERB)
	door(sr, false, -658.2, -655.2, PARTW, FLOOR, 8.6, DOORS, "ToolsDoor")
	R(sr, "Threshold", 273.0, -658.2, OI.x0, -655.2, 0, FLOOR, KERB)
	R(sr, "Step", 272.2, -658.2, 273.0, -655.2, SHOPY, 0.55, KERB)
	board(sr, "Notices", OI.x0 + 0.05, -654.0, OI.x0 + 0.12, -651.4, FLOOR + 4.2, FLOOR + 6.4, "E", { { "NOTICES", BLACK_C, 0.08, 0.3 } }, { color = rgb(196, 168, 120), finish = { material = Enum.Material.Cardboard } }, 40)
	lamp(panel(sr, 278.5, -654.5, 2, 1.2, CEIL), nil, 0.7, 14)
	station(sr, "StaffRoom", 1, "StaffRoom")
end

-- The shop's pieces, standing on its floor
-- A workbench along a wall (its front at z, its back to the wall at z +/- 2.5): butcher-block top,
-- a steel frame and shelf, a vise, a pegboard of tools, a bench light (Collision & Recovery's).
local function workbench(parent, x0, x1, z, n)
	local m = WB.model(parent, "Workbench")
	local y, z0, z1 = SHOPY, z, z + 2.5
	R(m, "Top", x0, z0, x1, z1, y + 3.0, y + 3.25, BUTCHER)
	R(m, "Rail", x0, z1 - 0.15, x1, z1, y + 2.6, y + 3.0, BENCHSTEEL)
	for _, x in { x0 + 0.1, x1 - 0.35 } do R(m, "Leg", x, z0 + 0.1, x + 0.25, z1 - 0.1, y, y + 3.0, BENCHSTEEL) end
	R(m, "Shelf", x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y + 0.6, y + 0.75, BENCHSTEEL)
	R(m, "ViseBody", x1 - 1.4, z0 - 0.1, x1 - 0.6, z0 + 0.9, y + 3.25, y + 3.85, REDSTEEL)
	R(m, "Pegboard", x0, z1 - 0.08, x1, z1, y + 4.2, y + 8.2, { color = rgb(196, 170, 130), finish = { material = Enum.Material.Wood } })
	for k = 1, 5 do
		local x = x0 + 0.6 + (k - 1) * (x1 - x0 - 1.2) / 4
		R(m, "Tool", x - 0.08, z1 - 0.16, x + 0.08, z1 - 0.08, y + 5.2 + (k % 2) * 0.4, y + 7.0, DARK)
	end
	lib(m, "TradeWrench", V(x0 + 1.2, y + 3.25, z0 + 1.1), V(1, 0, 0), "tiny", 1.2)
	lib(m, "TradeToolbox", V(x0 + 2.8, y + 3.25, z0 + 1.4), V(0, 0, -1), "tiny")
	local sl = R(m, "BenchLight", x0 + 0.5, z1 - 0.5, x1 - 0.5, z1 - 0.1, y + 8.4, y + 8.6, NEON)
	sl.CanQuery = false
	return station(m, "Workbench", n, "Shop")
end

-- Bay 1, quick service: the oil drain cart (a funnel and tank on castors), the fluid reels high on
-- the west wall (oil, transmission fluid, coolant, air), the oil drums on their spill pallet.
local function oilDrainCart(parent, x, z)
	local m = WB.model(parent, "OilDrainCart", { Kind = "Oil drain cart" })
	local y = SHOPY
	R(m, "Tank", x - 0.6, z - 0.6, x + 0.6, z + 0.6, y + 0.4, y + 2.2, { color = rgb(30, 30, 32), finish = Build.Finish.Metal })
	WB.disc(m, "Column", V(x, 0, z), 0.12, y + 2.2, y + 4.4, STEEL)
	WB.disc(m, "Funnel", V(x, 0, z), 0.75, y + 4.4, y + 4.9, YLIFT)
	for _, q in { { -0.45, -0.45 }, { 0.45, -0.45 }, { -0.45, 0.45 }, { 0.45, 0.45 } } do
		Build.part(m, "Castor", V(0.25, 0.4, 0.4), CFrame.new(x + q[1], y + 0.2, z + q[2]), { color = rgb(30, 30, 32), shape = Enum.PartType.Cylinder })
	end
	return m
end
local function quickServiceBay(parent, bx)
	local m = WB.model(parent, "QuickService", { Bay = 1 })
	local y = SHOPY
	station(oilDrainCart(m, SI.x0 + 1.15, BAY_Z - 1.35), "OilChange", 1, "Shop", { Does = "Oil and filter, fluids, checks", Fits = FITS_ALL }) -- (in the back corner, clear of the car)
	local rl = WB.model(m, "FluidReels", { Holds = "Oil, transmission fluid, coolant, air" })
	R(rl, "Rail", SI.x0, -686.2, SI.x0 + 0.25, -677.8, y + 7.6, y + 7.9, BENCHSTEEL)
	for i, c in { rgb(196, 140, 40), rgb(170, 30, 34), rgb(40, 140, 80), rgb(40, 92, 168) } do
		local z = -685.2 + (i - 1) * 2.2
		Build.part(rl, "Reel", V(0.8, 1.4, 1.4), CFrame.new(SI.x0 + 0.55, y + 8.6, z), { color = c, shape = Enum.PartType.Cylinder, finish = Build.Finish.Metal })
		WB.disc(rl, "Hose", V(SI.x0 + 0.85, 0, z), 0.08, y + 4.6, y + 8.0, RUBBER)
		R(rl, "Nozzle", SI.x0 + 0.75, z - 0.12, SI.x0 + 0.95, z + 0.12, y + 4.0, y + 4.6, DARK)
	end
	station(rl, "FluidDispensing", 1, "Shop")
	return m
end

-- Bays 2 and 3: a two-post lift (Commercial Motors' and Collision & Recovery's; 8.7 between the
-- posts' faces), its arms folded; bay 2 has the diagnostics cart. `dz` staggers the posts so two
-- lifts side by side stand clear of each other.
local function twoPostLift(parent, k, bx, zc, n)
	local m = WB.model(parent, "TwoPostLift", { Kind = "Two-post lift", Capacity = "Cars, SUVs and pickups", Bay = k })
	local y = SHOPY
	local GREYP = { color = rgb(70, 78, 88), finish = Build.Finish.Metal }
	for s, x in { bx - 4.95, bx + 4.95 } do
		R(m, "BasePlate", x - 0.6, zc - 1.0, x + 0.6, zc + 1.0, y, y + 0.1, GREYP)
		R(m, "Post", x - 0.6, zc - 0.6, x + 0.6, zc + 0.6, y + 0.1, y + 12.4, GREYP)
		local inward = if s == 1 then 1 else -1
		R(m, "Carriage", x + inward * 0.6 - 0.25, zc - 0.7, x + inward * 0.6 + 0.25, zc + 0.7, y + 0.5, y + 2.6, YLIFT)
		for _, dz in { -1, 1 } do
			local x0 = x + inward * 0.85
			R(m, "Arm", x0 - 0.22, zc + dz * 0.6, x0 + 0.22, zc + dz * 3.8, y + 0.55, y + 0.85, YLIFT)
			R(m, "Pad", x0 - 0.32, zc + dz * 3.3 - 0.32, x0 + 0.32, zc + dz * 3.3 + 0.32, y + 0.85, y + 1.0, DARK)
		end
	end
	R(m, "Beam", bx - 5.55, zc - 0.5, bx + 5.55, zc + 0.5, y + 12.4, y + 13.0, GREYP)
	R(m, "ControlBox", bx + 4.95 - 0.5, zc + 0.6, bx + 4.95 + 0.5, zc + 0.95, y + 4.2, y + 5.6, DARK)
	return station(m, "VehicleLift", n, "Shop", { Fits = FITS_ALL })
end
local function diagnosticsCart(parent, x, z)
	local dc = WB.model(parent, "DiagnosticsCart")
	local y = SHOPY
	R(dc, "Cabinet", x - 0.6, z - 0.5, x + 0.6, z + 0.5, y + 0.3, y + 3.2, REDSTEEL)
	R(dc, "Housing", x - 0.6, z - 0.65, x + 0.6, z - 0.5, y + 3.3, y + 4.7, DARK)
	R(dc, "Screen", x - 0.5, z - 0.7, x + 0.5, z - 0.65, y + 3.4, y + 4.6, { color = rgb(60, 160, 110), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	for _, dx in { -0.5, 0.5 } do Build.part(dc, "Castor", V(0.25, 0.3, 0.3), CFrame.new(x + dx, y + 0.15, z + 0.4), { color = rgb(30, 30, 32), shape = Enum.PartType.Cylinder }) end
	return station(dc, "Diagnostics", 1, "Shop", { Does = "Scan tool, fault codes, servicing records" })
end

-- Bay 4: the wheel alignment rack (two runways 1.6 up on four posts, approach ramps at the door end,
-- turn plates under the front wheels), the camera beam ahead of the car, the console.
local function alignmentRack(parent, bx, zc)
	local m = WB.model(parent, "AlignmentRack", { Kind = "Wheel alignment rack", Bay = 4 })
	local y, H, HALF = SHOPY, 1.6, 8.0
	local GREYP = { color = rgb(70, 78, 88), finish = Build.Finish.Metal }
	for _, s in { -1, 1 } do
		local x0, x1 = bx + s * 1.7, bx + s * 3.5
		R(m, "Runway", x0, zc - HALF, x1, zc + HALF, y + H - 0.3, y + H, GREYP)
		R(m, "Tread", math.min(x0, x1) + 0.1, zc - HALF + 0.1, math.max(x0, x1) - 0.1, zc + HALF - 0.1, y + H, y + H + 0.02, { color = rgb(58, 60, 62), finish = { material = Enum.Material.DiamondPlate }, collide = false })
		ramp(m, "ApproachRamp", math.min(x0, x1), zc - HALF - 3.2, math.max(x0, x1), zc - HALF, y, y + H, "S", GREYP)
		WB.disc(m, "TurnPlate", V(bx + s * 2.6, 0, zc + HALF - 3.6), 0.75, y + H, y + H + 0.05, STEEL)
		for _, z in { zc - HALF + 0.4, zc + HALF - 0.4 } do
			R(m, "Post", bx + s * 3.5 - (if s > 0 then 0 else 0.5) , z - 0.25, bx + s * 3.5 + (if s > 0 then 0.5 else 0), z + 0.25, y, y + H, GREYP)
		end
	end
	R(m, "CrossBeam", bx - 3.5, zc + HALF - 0.6, bx + 3.5, zc + HALF - 0.2, y + H - 0.5, y + H - 0.3, GREYP)
	local cb = WB.model(m, "CameraBeam")
	for _, s in { -1, 1 } do R(cb, "Upright", bx + s * 4.6 - 0.2, -670.85, bx + s * 4.6 + 0.2, -670.45, y, y + 8.2, DARK) end
	R(cb, "Beam", bx - 4.8, -670.9, bx + 4.8, -670.4, y + 7.6, y + 8.2, DARK)
	for _, s in { -1, 1 } do R(cb, "Camera", bx + s * 3.0 - 0.35, -671.2, bx + s * 3.0 + 0.35, -670.9, y + 7.65, y + 8.15, { color = BLACK_C, finish = Build.Finish.Metal }) end
	local cs = WB.model(m, "Console")
	R(cs, "Cabinet", bx - 5.4, -684.2, bx - 4.4, -682.6, y, y + 3.4, BENCHSTEEL)
	R(cs, "Screen", bx - 4.42, -684.0, bx - 4.38, -682.8, y + 3.6, y + 4.8, { color = rgb(60, 140, 200), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	R(cs, "Monitor", bx - 4.6, -684.1, bx - 4.42, -682.7, y + 3.5, y + 4.9, DARK)
	station(cs, "AlignmentConsole", 1, "Shop")
	return station(m, "WheelAlignment", 1, "Shop", { Does = "Four-wheel alignment", Fits = FITS_CARS, FitNote = BAY_NOTE[4] })
end

-- Bay 5, tyres: the tyre changer and the wheel balancer along the back wall (the car stops 4 short
-- of it here), a rack of tyres beside them, the wheel weights on the wall.
local function tyre(parent, c, axis, look)
	local a = if axis == "X" then V(0.42, 0, 0) else V(0, 0, 0.42)
	return tube(parent, "Tyre", c - a, c + a, 2.3, look or RUBBER)
end
local function tyreChanger(parent, x, z)
	local m = WB.model(parent, "TyreChanger", { Kind = "Tyre changer" })
	local y = SHOPY
	R(m, "Cabinet", x - 1.0, z - 1.1, x + 1.0, z + 1.1, y, y + 2.8, REDSTEEL)
	WB.disc(m, "Turntable", V(x, 0, z), 0.95, y + 2.8, y + 3.0, DARK)
	R(m, "Column", x - 0.25, z + 1.1, x + 0.25, z + 1.6, y + 0.5, y + 5.6, REDSTEEL)
	R(m, "Arm", x - 0.18, z, x + 0.18, z + 1.6, y + 5.2, y + 5.5, DARK)
	R(m, "MountHead", x - 0.2, z - 0.2, x + 0.2, z + 0.2, y + 4.0, y + 5.2, DARK)
	R(m, "BeadBreaker", x + 1.0, z - 0.3, x + 1.5, z + 0.3, y + 0.6, y + 2.6, DARK)
	return m
end
local function wheelBalancer(parent, x, z)
	local m = WB.model(parent, "WheelBalancer", { Kind = "Wheel balancer" })
	local y = SHOPY
	R(m, "Cabinet", x - 1.0, z - 0.8, x + 1.0, z + 0.8, y, y + 3.0, REDSTEEL)
	R(m, "Display", x - 0.6, z + 0.55, x + 0.6, z + 0.8, y + 3.0, y + 4.0, DARK)
	tube(m, "Shaft", V(x - 1.0, y + 2.4, z - 0.1), V(x - 1.9, y + 2.4, z - 0.1), 0.25, STEEL)
	R(m, "Hood", x - 2.0, z - 1.0, x - 1.0, z + 0.8, y + 3.4, y + 3.9, DARK)
	tyre(m, V(x - 1.5, y + 2.4, z - 0.1), "X")
	return m
end
local function tyreRack(parent, x0, z0, z1, levels)
	local m = WB.model(parent, "TyreRack", { Holds = "Car tyres" })
	local y = SHOPY
	for _, z in { z0, z1 - 0.15 } do R(m, "End", x0, z, x0 + 2.4, z + 0.15, y, y + 2.7 * levels + 0.3, BENCHSTEEL) end
	for l = 0, levels - 1 do
		local yy = y + 0.3 + l * 2.7
		for _, dx in { 0.3, 2.1 } do R(m, "Bar", x0 + dx - 0.05, z0, x0 + dx + 0.05, z1, yy - 0.1, yy, BENCHSTEEL) end
		local n = math.floor((z1 - z0 - 0.3) / 0.9)
		for i = 0, n - 1 do tyre(m, V(x0 + 1.2, yy + 1.15, z0 + 0.6 + i * 0.9), "Z") end
	end
	return m
end
local function tyreBay(parent, bx)
	local m = WB.model(parent, "TyreBay", { Bay = 5 })
	station(tyreChanger(m, bx + 3.4, -670.0), "TyreFitting", 1, "Shop", { Does = "Tyres off and on", Fits = FITS_CARS, FitNote = BAY_NOTE[5] })
	station(wheelBalancer(m, bx - 2.0, -669.4), "WheelBalancing", 1, "Shop")
	R(m, "WeightsCabinet", bx - 0.2, BAY_Z - 0.6, bx + 1.4, BAY_Z - 0.2, SHOPY + 4.0, SHOPY + 6.0, BENCHSTEEL)
	return m
end

local function shopFloor(m)
	local sh = WB.model(m, "ShopFloor")
	local y = SHOPY
	R(sh, "Floor", SI.x0, SI.z0, SI.x1, SI.z1, 0, SHOPY, SEALED)
	local zc = BAY_Z - 0.2 - 2 - 15.65 / 2 -- a car's centre, its front 2 from the back wall
	for _, x in { 227.8, 239.0, 250.2, 261.4 } do R(sh, "BayLine", x - 0.15, SI.z0 + 1, x + 0.15, BAY_Z - 4.4, y, y + 0.02, YPAINT) end
	quickServiceBay(sh, BAYS[1])
	twoPostLift(sh, 2, BAYS[2], zc - 0.6, 1)
	twoPostLift(sh, 3, BAYS[3], zc + 0.6, 2)
	diagnosticsCart(sh, BAYS[2] + 4.6, -686.0) -- (1.0 toward bay 2 since 2026-12-28: a player walks out between it and bay 3's pickup, 2.7 clear)
	alignmentRack(sh, BAYS[4], -680)
	tyreBay(sh, BAYS[5])
	-- along the back wall, between bays 3 and 4 (clear of the cars' mirrors): a tool chest turned
	-- side-on (the workbenches are in the tools room)
	local bk = WB.model(sh, "BackWall")
	station(lib(bk, "CMToolChest", V(249.9, y, BAY_Z - 0.2 - 1.45), V(-1, 0, 0), "solid", 0.8), "ToolChest", 1, "Shop") -- (a roll cabinet: 0.8 of the library's chest, clear of the pickup and the cameras)
	-- safety and work orders on the party wall by the office doors
	Build.part(sh, "FireExtinguisher", V(1.6, 0.6, 0.6), CFrame.new(SI.x1 - 0.35, y + 4.6, -679.6) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(196, 30, 30), shape = Enum.PartType.Cylinder })
	R(sh, "FirstAid", SI.x1 - 0.35, -682.2, SI.x1, -681.0, y + 4.6, y + 6.0, { color = rgb(40, 140, 80), finish = Build.Finish.Metal })
	board(sh, "WorkOrders", SI.x1 - 0.08, -684.6, SI.x1, -689.2, y + 5.4, y + 8.4, "W", {
		{ "WORK ORDERS", BLACK_C, 0.06, 0.24 },
		{ "Check in  ·  Inspect  ·  Service  ·  Road test  ·  Return", GREY_T, 0.34, 0.5 },
	}, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic } }, 40)
	station(sh:FindFirstChild("WorkOrders"), "WorkOrders", 1, "Shop")
	-- air reels over the bays; a high-bay light over each bay (lit)
	for k, bx in BAYS do
		local ar = WB.model(sh, "AirReel")
		Build.part(ar, "Reel", V(0.9, 1.1, 1.1), CFrame.new(bx - 4.6, DECKY - 2.0, -686), { color = rgb(242, 194, 48), shape = Enum.PartType.Cylinder })
		WB.disc(ar, "Hose", V(bx - 4.6, 0, -686), 0.12, 11.2, DECKY - 2.5, RUBBER) -- (clear of the open doors)
		local hb = WB.model(sh, "HighBay")
		R(hb, "Rod", bx - 0.05, -684.05, bx + 0.05, -683.95, DECKY - 1.6, DECKY - 1.3, STEEL) -- (ahead of the lifts' beams)
		WB.disc(hb, "Housing", V(bx, 0, -684), 0.9, DECKY - 2.2, DECKY - 1.6, DARK)
		local lens = WB.disc(hb, "Lens", V(bx, 0, -684), 0.8, DECKY - 2.26, DECKY - 2.2, NEON)
		lamp(lens, Enum.NormalId.Bottom, 1.4, 26)
		station(R(sh, "BayPoint", bx - 5.5, SI.z0, bx + 5.5, BAY_Z - 4.4, y, y + 6, GHOST), "RepairBay", k, "Shop", { BayKind = ({ "Quick service and oil", "Lift", "Lift", "Wheel alignment", "Tyres" })[k], Fits = BAY_FITS[k], FitNote = BAY_NOTE[k] })
	end
	station(R(sh, "InspectionPoint", BAYS[2] - 4.2, zc - 8, BAYS[2] + 4.2, zc + 8, y, y + 6, GHOST), "VehicleInspection", 1, "Shop")
end

-- The rooms behind the bays: the parts store (its counter by the door), the tyre store, the fluids
-- room and the tools room. Painted block partitions to the roof deck.
local function backRooms(m)
	local bs = WB.model(m, "BackRooms")
	local y = SHOPY
	R(bs, "Floor", BI.x0, BI.z0, BI.x1, BI.z1, 0, SHOPY, SEALED)
	local function blockWall(alongX, a0, a1, c, holes)
		K.wall(bs, "Partition", alongX, a0, a1, c - 0.2, c + 0.2, 0, DECKY, holes or {}, IBLOCK)
	end
	blockWall(true, SI.x0, SI.x1, BAY_Z, {
		{ 226.2, 229.4, 0, 8.2 }, -- the parts store (behind bays 1 and 2)
		{ 237.4, 240.6, 0, 8.2 }, -- the tyre store (behind bays 2 and 3)
		{ 258.4, 261.6, 0, 8.2 }, -- the fluids room (behind bays 4 and 5)
	})
	blockWall(false, BAY_Z + 0.2, BI.z1, 236, { { -666.4, -663.4, 0, 8.2 } })
	blockWall(false, BAY_Z + 0.2, BI.z1, 252)
	blockWall(false, BAY_Z + 0.2, BI.z1, 262, { { -660, -657, 0, 8.2 } })
	K.wall(bs, "PartyWall", false, SI.z0, BI.z1, SI.x1, OI.x0, 0, DECKY, {
		{ -688.4, -685.4, 0, 8.6 }, { -675.4, -672.4, 0, 8.6 }, { -658.2, -655.2, 0, 8.6 },
	}, IBLOCK)
	door(bs, true, 226.2, 229.4, BAY_Z, y, 8.2, DOORS, "PartsDoor")
	door(bs, true, 237.4, 240.6, BAY_Z, y, 8.2, DOORS, "TyreDoor")
	door(bs, true, 258.4, 261.6, BAY_Z, y, 8.2, DOORS, "FluidsDoor")
	door(bs, false, -666.4, -663.4, 236, y, 8.2, DOORS, "Door")
	door(bs, false, -660, -657, 262, y, 8.2, DOORS, "Door")
	door(bs, true, 220.0, 223.4, BLD.z1 - 0.3, y, 8.2, DOORS, "YardDoor")
	door(bs, true, 266.0, 269.4, BLD.z1 - 0.3, y, 8.2, DOORS, "YardDoor")
	R(bs, "Threshold", 220.0, BLD.z1 - 0.6, 223.4, BLD.z1, 0, SHOPY, SEALED)
	R(bs, "Threshold", 266.0, BLD.z1 - 0.6, 269.4, BLD.z1, 0, SHOPY, SEALED)
	R(bs, "Floor", SI.x0, BAY_Z - 0.2, SI.x1, BAY_Z + 0.2, 0, SHOPY, SEALED) -- (under the partition's doorways)
	for _, q in { { 227.8, "PARTS" }, { 239.0, "TYRES" }, { 260.0, "FLUIDS" } } do
		board(bs, "DoorSign", q[1] - 1.8, BAY_Z - 0.28, q[1] + 1.8, BAY_Z - 0.2, 8.8, 9.8, "N", { { q[2], CREAM_C, 0.15, 0.85 } }, GREEND, 40)
	end

	-- the parts store: shelving, the parts counter with its computer (the library's) by the door
	local ps = WB.model(bs, "PartsStore")
	station(shelving(ps, "PartsShelving", 233.6, -662.6, 235.6, -652.0, y, 8, 5, 2), "Parts", 1, "Parts")
	station(shelving(ps, "PartsShelving", 224.5, -653.6, 232.0, -651.6, y, 8, 5, 3), "Parts", 2, "Parts")
	station(shelving(ps, "PartsShelving", 222.0, -660.2, 231.0, -658.2, y, 8, 5, 5), "Parts", 3, "Parts")
	local pd = desk(ps, 230.4, -667.4, 234.0, -665.2, 3.0, y)
	libComputer(pd, "DeskComputer", V(232.2, y + 3.0, -666.2), V(0, 0, 1))
	station(pd, "PartsCounter", 1, "Parts", { Does = "Parts for the bays, orders" })
	lamp(panel(ps, 226, -659, 2.4, 1.2, DECKY - 0.4), nil, 0.9, 20)

	-- the tyre store: three racks of tyres, two levels
	local tsr = WB.model(bs, "TyreStore")
	for _, x in { 236.6, 242.8, 249.0 } do tyreRack(tsr, x, -663.0, -649.0, 2) end
	station(tsr, "TyreStore", 1, "Tyres", { Holds = "Car and SUV tyres" })
	lamp(panel(tsr, 244, -658, 2.4, 1.2, DECKY - 0.4), nil, 0.9, 20)

	-- the fluids room: oil drums on a spill pallet, pails of coolant and washer fluid (the library's),
	-- a shelf of oil bottles
	local fl = WB.model(bs, "FluidsRoom")
	R(fl, "SpillPallet", 252.4, -666.8, 257.0, -662.0, y, y + 0.5, YLIFT)
	for _, q in { { 253.6, -665.6 }, { 255.8, -665.6 }, { 253.6, -663.2 }, { 255.8, -663.2 } } do lib(fl, "CMOilDrum", V(q[1], y + 0.5, q[2]), V(0, 0, 1), "solid") end
	for i, c in { rgb(40, 140, 80), rgb(40, 92, 168), rgb(240, 192, 40) } do lib(fl, "PaintPail", V(258.0 + (i - 1) * 1.2, y, -649.0), V(0, 0, -1), "solid").Name = "FluidPail" end
	local bot = shelving(fl, "OilShelf", 252.6, -654.4, 254.6, -648.6, y, 6.5, 4, 7)
	station(fl, "Fluids", 1, "Fluids", { Holds = "Engine oil, coolant, washer fluid, brake fluid" })
	panel(fl, 257, -657, 2.0, 1.0, DECKY - 0.4) -- (a glow only: the lights' budget is spent)

	-- the tools room: the air compressor (it feeds the reels), a tool chest, a workbench
	local tr = WB.model(bs, "ToolsRoom")
	station(lib(tr, "CMAirCompressor", V(271.4, y, -665.6), V(-1, 0, 0), "solid"), "AirCompressor", 1, "Tools")
	station(lib(tr, "CMToolChest", V(264.0, y, -666.4), V(0, 0, 1), "solid"), "ToolChest", 3, "Tools")
	station(workbench(tr, 262.4, 265.8, BI.z1 - 2.5, 1), "Workbench", 1, "Tools")
	lamp(panel(tr, 267.5, -658, 2.0, 1.2, DECKY - 0.4), nil, 0.8, 16)
end

function AS.interior()
	local m = section("Interior")
	office(m)
	shopFloor(m)
	backRooms(m)
	print("[AutoService] Interior: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Lights: a flood pole in the yard's south-east corner, its head over the yard.
----------------------------------------------------------------------------------------------------
function AS.lights()
	local m = section("Lights")
	local f = WB.model(m, "FloodPole", { Lit = true })
	local x, z = YARD.x1 - 1.6, YARD.z1 - 1.6
	WB.disc(f, "Footing", V(x, 0, z), 0.6, Y - 0.05, Y + 1.2, KERB)
	WB.disc(f, "Pole", V(x, 0, z), 0.26, Y + 1.2, 22, POLE)
	WB.disc(f, "PoleCap", V(x, 0, z), 0.3, 22, 22.15, POLE)
	local arm = V(-1, 0, -1).Unit
	local tip = V(x, 21.5, z) + arm * 3.4
	rod(f, "Arm", V(x, 21.5, z), tip, 0.22, POLE)
	R(f, "Head", tip.X - 0.85, tip.Z - 0.85, tip.X + 0.85, tip.Z + 0.85, 21.2, 21.6, POLE)
	local lens = R(f, "Lens", tip.X - 0.72, tip.Z - 0.72, tip.X + 0.72, tip.Z + 0.72, 21.14, 21.2, NEON)
	lens:AddTag("WestbridgeNightLight")
	lamp(lens, Enum.NormalId.Bottom, 1.4, 48)
	print("[AutoService] Lights: the yard's flood pole")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the accessible-parking sign, the yard's sign on the gate, the key drop by the office door.
----------------------------------------------------------------------------------------------------
local function postSign(parent, name, x, z, y, w, h, bottom, facing, look, rows)
	local m = WB.model(parent, name)
	WB.disc(m, "Post", V(x, 0, z), 0.1, y - 0.1, bottom + h - 0.1, POLE)
	local c = V(x, bottom + h / 2, z) + facing * 0.16
	local p = Build.part(m, "Panel", V(w, h, 0.08), CFrame.lookAt(c, c + facing), look)
	words(p, Enum.NormalId.Front, rows, 80, ROADF)
	return m, p
end

function AS.signs()
	local m = section("Signs")
	local BED_Y = 0.72
	postSign(m, "AccessibleSign", (STALL_X[5] + STALL_X[6]) / 2, -746.4, BED_Y, 1.6, 2.2, BED_Y + 4.6, V(0, 0, 1), SIGNBLUE, {
		{ "ACCESSIBLE", WHITE_T, 0.1, 0.4 },
		{ "PARKING", WHITE_T, 0.42, 0.68 },
		{ "Van accessible", WHITE_T, 0.74, 0.92 },
	})
	-- on the gate's post, facing the street (clear of the drive)
	local gs = R(m, "YardSign", YARD.x0 + 0.05, GATE_Z - 0.36, YARD.x0 + 1.85, GATE_Z - 0.3, 4.0, 6.6, { color = WHITE_T, finish = Build.Finish.Metal, collide = false })
	words(gs, FACE.N, {
		{ "SERVICE YARD", GREEN_C, 0.06, 0.32 },
		{ "Staff only", BLACK_C, 0.42, 0.62 },
		{ "Keep the gate clear", GREY_T, 0.7, 0.88 },
	}, 60, BRAND)
	-- the key drop on the wall by the office door (gameplay-ready: check-in out of hours)
	local kd = WB.model(m, "KeyDrop")
	K.onFace(kd, FN, "Box", 282.2, 282.8, 3.6, 5.0, 0, 0.4, GREEN)
	local fl = K.onFace(kd, FN, "Flap", 282.3, 282.7, 4.4, 4.6, 0.4, 0.43, STEEL)
	local lb = K.onFace(kd, FN, "Label", 282.25, 282.75, 3.75, 4.3, 0.4, 0.42, CREAMD)
	words(lb, FACE.N, { { "KEYS", GREEN_C, 0.15, 0.85 } }, 60, BRAND)
	station(kd, "KeyDrop", 1, "Reception", { Does = "Out-of-hours check-in" })
	print("[AutoService] Signs: the accessible-parking sign, the yard's sign, the key drop")
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles: from the library only (the builders make no vehicles): a sedan in bay 1, the work pickup
-- in bay 3 on the lift (showing the bays take pickups), a sedan on the alignment rack; in the yard,
-- two waiting and one ready, backed in. Their backs stand 3.5 in from the yard's south end (2026-12-21,
-- was 1.5): 1.2 from the fence left no room to work behind them, so Mr. Ellis's Service Detail never
-- rang (JobService's hasRoom wants a player's 1.6 box clear 2 out from each end). The noses stand a
-- little past the stall lines, as backed-in cars do.
----------------------------------------------------------------------------------------------------
local function yardAt(i, len) return V(YARD_STALLS[i] + 4.5, Y, YARD_Z[2] - 3.5 - len / 2) end
local PLACED = {
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(BAYS[1], SHOPY, BAY_Z - 0.2 - 2 - 15.65 / 2), facing = V(0, 0, 1), role = "Oil change" },
	{ kind = "Work pickup", model = "WorkPickup", at = V(BAYS[3], SHOPY, BAY_Z - 0.2 - 0.8 - 21.09 / 2), facing = V(0, 0, 1), role = "On the lift" }, -- (0.6 further in since 2026-12-29: a player walks out past its tail)
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(BAYS[4], SHOPY + 1.6, -680), facing = V(0, 0, 1), role = "Wheel alignment" },
	{ kind = "SUV", model = "SUV", traffic = true, at = yardAt(2, 15.87), facing = V(0, 0, -1), role = "Waiting for service" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = yardAt(3, 15.65), facing = V(0, 0, -1), role = "Waiting for service" },
	{ kind = "SUV", model = "SUV", traffic = true, at = yardAt(7, 15.87), facing = V(0, 0, -1), role = "Ready for collection" },
}

local function placeVehicle(parent, s)
	local src
	if s.traffic then
		local vs = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
		src = vs and vs:FindFirstChild(s.model)
	else
		local A = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
		src = A and A:FindFirstChild(s.model)
	end
	if not src then
		warn("[AutoService] missing the library's " .. s.model)
		return nil
	end
	local v = src:Clone()
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanTouch = false
			if s.traffic then d.CanCollide = false end
		elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") or d:IsA("Seat") then
			d:Destroy()
		end
	end
	-- its front (the pivot's -Z) along `facing`, its lowest point at the height given, centred
	local at = s.at
	v:PivotTo(CFrame.lookAt(V(at.X, 0, at.Z), V(at.X, 0, at.Z) + s.facing))
	local cf, size = v:GetBoundingBox()
	v:PivotTo(v:GetPivot() + V(at.X - cf.Position.X, at.Y - (cf.Position.Y - size.Y / 2), at.Z - cf.Position.Z))
	-- (Julie, 2026-12-25: "yes lower the floating cars") the game's own cars have an invisible part 0.5
	-- below their wheels; their pivot is where the wheels meet the ground, so that goes at the height given
	if s.traffic then v:PivotTo(v:GetPivot() + V(0, at.Y - v:GetPivot().Position.Y, 0)) end
	v.Name = s.model
	v:SetAttribute("Vehicle", s.kind)
	v:SetAttribute("Role", s.role)
	v:SetAttribute("Operational", false)
	v:SetAttribute("Livery", "None")
	v.Parent = parent
	if s.traffic then -- one invisible box collides (as Commercial Motors')
		cf, size = v:GetBoundingBox()
		local col = Build.part(v, "Collider", V(size.X - 1.3, size.Y - 1.0, size.Z - 0.6), cf * CFrame.new(0, 0.2, 0), { transparency = 1, collide = true, shadow = false })
		col.CanQuery = false
	end
	return v
end

function AS.vehicles()
	local m = section("Vehicles")
	local placed, missing = 0, {}
	for _, s in PLACED do
		if placeVehicle(m, s) then placed += 1 else table.insert(missing, s.model) end
	end
	print(string.format("[AutoService] Vehicles: %d placed; missing: %s", placed, if #missing > 0 then table.concat(missing, ", ") else "none"))
	return m
end

----------------------------------------------------------------------------------------------------
-- The master asset library: the new workshop pieces built from parts, for the garages to come.
--   require(kit.AutoService).saveLibrary(game.ServerStorage.GrindLineAssets)
-- Each copy: its pivot at the base centre, moved to the origin, the facing it has on site kept;
-- `Source`, `LibraryKind`, `About`, `Uses` and `FirstUsed` set.
----------------------------------------------------------------------------------------------------
local LIBRARY = {
	{ "AlignmentRack", { "Interior", "ShopFloor", "AlignmentRack" }, "Shop", "Wheel alignment rack, camera beam, console" },
	{ "TyreChanger", { "Interior", "ShopFloor", "TyreBay", "TyreChanger" }, "Shop", "Tyre changer (its column at +Z)" },
	{ "WheelBalancer", { "Interior", "ShopFloor", "TyreBay", "WheelBalancer" }, "Shop", "Wheel balancer with a wheel on its shaft" },
	{ "TyreRack", { "Interior", "BackRooms", "TyreStore", "TyreRack" }, "Shop", "Two-level rack of car tyres, along Z" },
	{ "OilDrainCart", { "Interior", "ShopFloor", "QuickService", "OilDrainCart" }, "Shop", "Oil drain cart: funnel and tank on castors" },
}

function AS.saveLibrary(libFolder)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
	local as = mr and mr:FindFirstChild("AutoService")
	assert(as and libFolder, "saveLibrary: build the Auto Service first, and pass the library folder")
	local saved = {}
	for _, e in LIBRARY do
		local src = as
		for _, n in e[2] do src = src and src:FindFirstChild(n) end
		if src then
			local old = libFolder:FindFirstChild(e[1])
			if old then old:Destroy() end
			local c = src:Clone()
			c.Name = e[1]
			for _, d in { c, table.unpack(c:GetDescendants()) } do
				for _, a in { "Station", "StationNumber", "Area", "PlannedJobType", "Bay" } do
					if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
				end
			end
			c:SetAttribute("Source", "MotorRowAutoService")
			c:SetAttribute("LibraryKind", e[3])
			c:SetAttribute("About", e[4])
			c:SetAttribute("Uses", "Garages, tyre shops, service centres")
			c:SetAttribute("FirstUsed", "Westbridge Auto Service")
			local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") then
					local cf, s = d.CFrame, d.Size / 2
					local r, u, k = cf.RightVector, cf.UpVector, cf.LookVector
					local ext = V(
						math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(k.X) * s.Z,
						math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(k.Y) * s.Z,
						math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(k.Z) * s.Z
					)
					lo, hi = lo:Min(cf.Position - ext), hi:Max(cf.Position + ext)
				end
			end
			c.WorldPivot = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
			c:PivotTo(CFrame.new())
			c.Parent = libFolder
			table.insert(saved, e[1])
		else
			warn("[AutoService] library: missing " .. table.concat(e[2], "."))
		end
	end
	return saved
end

local SECTIONS = {
	Site = AS.site,
	Building = AS.building,
	Interior = AS.interior,
	Lights = AS.lights,
	Signs = AS.signs,
	Vehicles = AS.vehicles,
}

function AS.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[AutoService] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return AS
