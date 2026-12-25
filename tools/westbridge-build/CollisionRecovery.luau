--!nocheck
-- (Milestone 12.4) Motor Row Collision & Recovery: Motor Row's third business (lot 6, x 285..361,
-- z -749..-603, on Commerce Way). Construction approved 2026-12-18 (docs/world/MOTOR_ROW_PLAN.md):
-- a glass-fronted reception with a flat accessible entrance, three repair bays, a paint booth, a
-- fenced recovery yard and two 13 x 33 flatbed tow-truck spaces. The layout is
-- tools/westbridge-plan/motor-row-plan.luau's CR, checked by motor-row-collision.luau with the tow
-- truck as built (in off Commerce Way from both directions with one reverse, out forwards) and a car
-- into and out of every bay and the booth.
--
-- Sections, in Workspace.Westbridge.MotorRow.CollisionRecovery, run in this order (after MotorRow
-- Streets and CommerceCrossing):
--   Site      the driveway (Commerce Way's south walk carried across it level, the bike lane dashed),
--             the front lot paved to the east lot line (the tow trucks swing over it), the 4 customer
--             spaces (the accessible one at the west end, its aisle and kerb ramp beside the walk),
--             the painted island, the walk to the reception, the lane, the yard (the tow-truck spaces,
--             5 yard spaces, the equipment container), the fences and the open gate, the planting.
--             It cuts Commerce Way's south sidewalk and bike lane (CommercePark) at the driveway, their
--             first sizes kept in attributes: run it again after Streets or CommerceCrossing is rebuilt.
--   Building  the reception wing (glazed north and west, the recessed entrance, a black fascia) and
--             the shop (grey ribbed cladding on a charcoal block base, red and black branding, three
--             10 x 10 roll-up doors), the paint booth's doors and roof plant.
--   Interior  the reception (the estimating desk, the waiting area), the dispatch office, restroom
--             and staff room; the frame bench, the lift and diagnostics, the prep bay, the booth, the
--             mixing room, the parts store and the recovery equipment room. Every workstation names
--             itself (Station attributes) for the gameplay to come; nothing works yet.
--   Lights    the yard's flood pole.
--   Signs     the monument sign, the accessible-parking sign, the yard's signs.
--   Vehicles  two flatbed tow trucks (white until the paint masks are uploaded) and cars from the
--             master vehicle library (the builders make no vehicles).
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay or gameplay. Lights: at most 16, none casting shadows.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)

local CR = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the paving's top; the walks' top (and the reception wing's floor)
local SHOPY = 0.25 -- the shop's floor: sealed concrete, just above the paving
local FLOOR = WALKY
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The layout (motor-row-plan.luau's CR; world studs, north is -z)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LOT = box(285, 361, -749, -603)
local DRIVE = box(334, 356, -754, -749) -- the one driveway, 22 wide
local WING = box(289, 301.5, -700, -650) -- the reception wing: the reception, the office, restroom, staff room
local RECEPTION = box(289, 301.5, -700, -686) -- glazed north and west, 2 forward of the shop
local SHOP = box(301.5, 336, -698, -650)
local BAYS = { 307.25, 318.75, 330.25 } -- bay centres, 11.5 wide; doors 10 wide on the north face
local DOOR_W, DOOR_TOP = 10, 10.9 -- the doors' clear width; the opening's head (10.25 clear under the
-- rolled-up door's bottom bar)
local BAY_Z = -674 -- the bays' back wall (24 deep)
local BOOTH = box(323, 336, -674, -650) -- the paint booth: doors north (from bay 3) and south (the yard)
local BOOTH_DOOR = 330.25
local MIX = box(313, 323, -674, -662) -- the paint mixing room
local EQUIP = box(313, 323, -662, -650) -- the recovery equipment room
local PARTS = box(301.5, 313, -674, -650) -- the parts store
local WEST_WALK = box(285, 289, -749, -686)
local FRONT_STRIP = box(289, 334, -749, -745) -- the frontage planting
local ISLAND = box(330, 334, -745, -727) -- painted, flush: the tow trucks swing over it
local STALL_X = { 289, 294, 303, 312, 321, 330 } -- the hatched aisle, the accessible space, 3 more
local STALL_Z = { -745, -727 } -- nose to the street
local RAMP = box(289, 293, -738, -734) -- the kerb ramp in the aisle, rising west onto the walk
local FENCE_E = 360.3 -- the fence's inside face on the east lot line
local GATE_Z = -698
local LANE = box(336, FENCE_E, -698, -650)
local YARD = box(285.7, FENCE_E, -650, -605.3)
local TOW = { box(334.3, 347.3, -640, -607), box(347.3, 360.3, -640, -607) } -- 13 x 33, nose north
local YARD_STALLS = { 289, 298, 307, 316, 325 } -- damaged cars, nose north, 9 wide
local YARD_Z = { -625, -607 }
local CONTAINER = box(286, 294, -649, -629) -- the recovery equipment container, its doors south

----------------------------------------------------------------------------------------------------
-- Looks: industrial grey cladding, charcoal block, black and a signal red (the approved concept)
----------------------------------------------------------------------------------------------------
local RED_C = rgb(200, 34, 40) -- #C82228
local BLACK_C = rgb(26, 27, 29)
local GREY_C = rgb(150, 155, 160) -- the cladding
local WHITE_T = rgb(250, 250, 246)
local GREY_T = rgb(96, 102, 110)
local LIGHT_T = rgb(200, 204, 210) -- (corrections) the smaller lettering on black, light grey to read well

local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local CONC = { color = rgb(160, 162, 160), finish = { material = Enum.Material.Concrete } }
local PAINT = L.paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local YPAINT = { color = rgb(242, 194, 48), finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
local RPAINT = { color = RED_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local COOL = { color = rgb(236, 244, 255), finish = { material = Enum.Material.Neon }, collide = false, shadow = false } -- the booth's daylight panels

local RIBBED = { color = GREY_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local BLOCK = { color = rgb(76, 80, 84), finish = { material = Enum.Material.Concrete } } -- charcoal block base
local IBLOCK = { color = rgb(214, 216, 214), finish = { material = Enum.Material.Concrete } } -- inside: painted block
local COPING = { color = rgb(120, 124, 128), finish = Build.Finish.Metal }
local BLACK = { color = BLACK_C, finish = Build.Finish.Metal }
local REDM = { color = RED_C, finish = Build.Finish.Metal }
local DARK = { color = rgb(46, 50, 54), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal, collide = false }
local FRAME = { color = rgb(32, 34, 38), finish = Build.Finish.Metal } -- window and door frames
local GLASS = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local POLY = { color = rgb(226, 232, 236), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.05 }
local MAT = { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false }
local LINING = { color = rgb(240, 238, 232), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(236, 236, 232), finish = Build.Finish.Plaster }
local ROOFM = { color = rgb(176, 178, 176), finish = { material = Enum.Material.Concrete } }
local TILEF = { color = rgb(196, 198, 196), finish = { material = Enum.Material.Marble } } -- the reception
local VINYL = { color = rgb(178, 170, 158), finish = { material = Enum.Material.SmoothPlastic } }
local WTILE = { color = rgb(226, 228, 226), finish = { material = Enum.Material.Marble } }
local SEALED = { color = rgb(150, 154, 156), finish = { material = Enum.Material.Concrete } }
local EPOXY = { color = rgb(118, 124, 128), finish = { material = Enum.Material.SmoothPlastic } } -- the booth and mixing room
local DECK = { color = rgb(214, 216, 216), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local JOIST = { color = rgb(84, 90, 96), finish = Build.Finish.Metal }
local DOORW = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local DOORS = { color = rgb(120, 126, 132), finish = Build.Finish.Metal } -- steel doors
local ROLLER = { color = rgb(201, 206, 211), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local LINER = { color = rgb(226, 229, 232), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local BOOTHW = { color = rgb(244, 246, 246), finish = { material = Enum.Material.SmoothPlastic } } -- the booth's white panels
local QUARTZ = { color = rgb(226, 224, 218), finish = { material = Enum.Material.Marble } }
local OAK = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local KRAFT = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local SCREEN = { color = rgb(24, 28, 34), finish = Build.Finish.Glass }
local BUTCHER = { color = rgb(184, 140, 92), finish = Build.Finish.Wood }
local GRATE = { color = rgb(58, 60, 62), finish = { material = Enum.Material.DiamondPlate }, collide = false }
local SIGNBLUE = { color = rgb(40, 92, 168), finish = Build.Finish.Metal }
local POLE = { color = rgb(58, 62, 66), finish = Build.Finish.Metal }
local FENCEP = { color = rgb(150, 154, 158), finish = Build.Finish.Metal } -- galvanised posts and rails
local SLATS = { color = rgb(38, 44, 42), finish = { material = Enum.Material.Fabric } } -- privacy slats in the mesh
local CONTAINERC = { color = rgb(150, 36, 34), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local YLIFT = { color = rgb(236, 186, 30), finish = Build.Finish.Metal }
local BENCHSTEEL = { color = rgb(64, 72, 82), finish = Build.Finish.Metal }
local REDSTEEL = { color = rgb(170, 30, 34), finish = Build.Finish.Metal } -- the frame machine
local PARTSC = { rgb(196, 48, 40), rgb(40, 104, 176), rgb(242, 194, 48), rgb(70, 76, 82), rgb(184, 148, 104), rgb(232, 120, 40) }

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local ROADF = Font.fromEnum(Enum.Font.BuilderSansBold)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left }

----------------------------------------------------------------------------------------------------
-- Helpers (as Commercial Motors')
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("CollisionRecovery") or Build.model(mr, "CollisionRecovery", {
		Business = "Motor Row Collision & Recovery",
		Lot = 6,
		PlannedJobType = "CollisionRecovery", -- inert until a later milestone (never JobType)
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

-- Ornamental grass (the lighter look-alike, the landscaping standard) and boxwood, seeded.
local function grass(parent, r, x, z, y)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.35))
end
local function shrub(parent, r, x, z, y)
	return Scene.place(parent, "Boxwood", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.2))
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

-- (corrections, 2026-12-18) lightweight pieces built from parts, saved to the library by
-- CR.saveLibrary for the other Motor Row businesses
-- A round tube from a to b, diameter d.
local function tube(parent, name, a, b, d, look)
	local p = table.clone(look)
	p.shape = Enum.PartType.Cylinder
	return Build.part(parent, name, V((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), p)
end

-- A wall grab bar: a 1.5-inch steel tube 1.5 inches off the wall, on a post and a round flange at
-- each end screwed to the wall. a and b: the ends' points on the wall face; out: the wall's normal.
local GRAB = { color = rgb(200, 204, 208), finish = Build.Finish.Metal, collide = false }
local function grabBar(parent, a, b, out)
	local m = WB.model(parent, "GrabBar")
	tube(m, "Tube", a + out * 0.2, b + out * 0.2, 0.14, GRAB)
	for _, e in { a, b } do
		tube(m, "Post", e, e + out * 0.2, 0.1, GRAB)
		tube(m, "Flange", e, e + out * 0.04, 0.3, GRAB)
	end
	return m
end

-- A desk computer: the screen on a stand (a neck behind it and a foot), a keyboard in front, a
-- mouse on a pad at the user's right. at: the screen's place on the desk top; face: the way the
-- screen looks (towards its user); reach: the keyboard's distance in front of the screen; screens:
-- 1 or 2 side by side.
local KIT = { color = rgb(40, 42, 46), finish = { material = Enum.Material.SmoothPlastic }, collide = false }
local KEYS = { color = rgb(58, 60, 64), finish = { material = Enum.Material.SmoothPlastic }, collide = false }
local PAD = { color = rgb(30, 32, 36), finish = { material = Enum.Material.Fabric }, collide = false }
local function computer(parent, at, face, reach, screens)
	local m = WB.model(parent, "Computer")
	local cf = CFrame.lookAt(at, at - face) -- x: the user's right, z: towards the user
	local function piece(name, size, x, y, z, look) return Build.part(m, name, size, cf * CFrame.new(x, y, z), look) end
	for i = 1, screens or 1 do
		local ox = if (screens or 1) == 2 then (i == 1 and -0.95 or 0.95) else 0
		piece("Screen", V(1.85, 1.1, 0.1), ox, 1.0, 0, { color = SCREEN.color, finish = SCREEN.finish, collide = false })
		piece("Neck", V(0.22, 0.85, 0.1), ox, 0.485, -0.1, KIT)
		piece("Foot", V(0.7, 0.06, 0.55), ox, 0.03, -0.05, KIT)
	end
	piece("Keyboard", V(1.5, 0.07, 0.5), 0, 0.035, reach, KEYS)
	piece("MousePad", V(0.6, 0.02, 0.5), 1.1, 0.01, reach, PAD)
	piece("Mouse", V(0.22, 0.09, 0.36), 1.1, 0.065, reach, KIT)
	return m
end

-- A gallon toner can under its mixing lid: the can in its colour's label, the steel rim, the lid.
local RIM = { color = rgb(186, 190, 194), finish = Build.Finish.Metal, collide = false }
local MIXLID = { color = rgb(44, 46, 50), finish = { material = Enum.Material.SmoothPlastic }, collide = false }
local function paintCan(parent, x, z, y, colour)
	local m = WB.model(parent, "PaintCan")
	WB.disc(m, "Can", V(x, 0, z), 0.3, y, y + 0.6, { color = colour, finish = { material = Enum.Material.SmoothPlastic }, collide = false })
	WB.disc(m, "Rim", V(x, 0, z), 0.31, y + 0.6, y + 0.66, RIM)
	WB.disc(m, "MixingLid", V(x, 0, z), 0.25, y + 0.66, y + 0.76, MIXLID)
	return m
end

-- A five-gallon pail with its lid.
local function paintPail(parent, x, z, y, colour)
	local m = WB.model(parent, "PaintPail")
	WB.disc(m, "Pail", V(x, 0, z), 0.5, y, y + 1.2, { color = colour, finish = { material = Enum.Material.SmoothPlastic } })
	WB.disc(m, "Lid", V(x, 0, z), 0.53, y + 1.2, y + 1.28, { color = colour:Lerp(rgb(0, 0, 0), 0.15), finish = { material = Enum.Material.SmoothPlastic } })
	return m
end

-- A commercial break-room table: a laminate top with a black edge band on two black steel
-- T-bases at its ends, so the chairs on its long sides never meet a leg. Centred on (x, z), its
-- length along X.
local LAMINATE = { color = rgb(214, 212, 206), finish = { material = Enum.Material.SmoothPlastic } }
local TBASE = { color = rgb(32, 33, 36), finish = Build.Finish.Metal }
local function breakTable(parent, x, z, y)
	local m = WB.model(parent, "BreakTable")
	R(m, "Top", x - 2.2, z - 1.25, x + 2.2, z + 1.25, y + 2.42, y + 2.5, LAMINATE)
	R(m, "EdgeBand", x - 2.22, z - 1.27, x + 2.22, z + 1.27, y + 2.38, y + 2.48, TBASE)
	for _, ex in { x - 1.7, x + 1.7 } do
		R(m, "Bracket", ex - 0.12, z - 0.9, ex + 0.12, z + 0.9, y + 2.28, y + 2.38, TBASE)
		R(m, "Column", ex - 0.12, z - 0.12, ex + 0.12, z + 0.12, y + 0.1, y + 2.28, TBASE)
		R(m, "Foot", ex - 0.15, z - 0.95, ex + 0.15, z + 0.95, y, y + 0.1, TBASE)
	end
	return m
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
local function board(parent, name, x0, z0, x1, z1, y0, y1, face, rows, look, pps)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, look or BLACK)
	words(s, FACE[face], rows, pps or 40, BRAND)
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

-- Glazing in a wall opening on face f: the pane set back, a dark frame, `bars` mullions; tall
-- storefront glazing gets a transom bar, a window a concrete sill outside.
local function glazing(parent, f, a0, a1, y0, y1, bars, store)
	K.onFace(parent, f, "Glass", a0, a1, y0, y1, -0.4, -0.3, GLASS)
	K.onFace(parent, f, "Frame", a0, a0 + 0.25, y0, y1, -0.55, -0.15, FRAME)
	K.onFace(parent, f, "Frame", a1 - 0.25, a1, y0, y1, -0.55, -0.15, FRAME)
	K.onFace(parent, f, "Frame", a0, a1, y1 - 0.25, y1, -0.55, -0.15, FRAME)
	K.onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.25, -0.55, -0.15, FRAME)
	for k = 1, bars or 0 do
		local a = a0 + (a1 - a0) * k / (bars + 1)
		K.onFace(parent, f, "Mullion", a - 0.1, a + 0.1, y0, y1, -0.5, -0.2, FRAME)
	end
	if store then
		K.onFace(parent, f, "TransomBar", a0, a1, y0 + 7.6, y0 + 7.8, -0.5, -0.2, FRAME)
	else
		K.onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.2, y0 + 0.05, -0.7, 0.2, KERB)
	end
end

-- Glass doors (walk-through leaves) in an opening on face f: frame, header, transom glass above.
local function glassDoors(parent, f, a0, a1, top, transom)
	local m = WB.model(parent, "GlassDoors")
	K.onFace(m, f, "Frame", a0, a0 + 0.3, FLOOR, transom, -0.55, -0.15, FRAME)
	K.onFace(m, f, "Frame", a1 - 0.3, a1, FLOOR, transom, -0.55, -0.15, FRAME)
	K.onFace(m, f, "Header", a0, a1, top - 0.25, top + 0.15, -0.55, -0.15, FRAME)
	K.onFace(m, f, "Frame", a0, a1, transom - 0.25, transom, -0.55, -0.15, FRAME)
	K.onFace(m, f, "Transom", a0, a1, top + 0.15, transom - 0.25, -0.4, -0.3, GLASS)
	local mid = (a0 + a1) / 2
	K.onFace(m, f, "Leaf", a0 + 0.3, mid - 0.04, FLOOR, top - 0.25, -0.38, -0.32, LEAF)
	K.onFace(m, f, "Leaf", mid + 0.04, a1 - 0.3, FLOOR, top - 0.25, -0.38, -0.32, LEAF)
	for _, s in { -1, 1 } do K.onFace(m, f, "Handle", mid + s * 0.35 - 0.06, mid + s * 0.35 + 0.06, FLOOR + 3, FLOOR + 5.4, -0.3, -0.15, STEEL) end
	K.onFace(m, f, "Mat", a0 - 0.4, a1 + 0.4, FLOOR, FLOOR + 0.04, 0, 3, MAT)
	return m
end

-- A roll-up door in an opening on face f (centre `c`, `w` wide, head `top`, standing on `y`): its
-- drum inside over the opening, its guides; `open` rolls the curtain up (its bottom bar showing).
local function rollUp(parent, f, c, w, top, y, open, attrs)
	local d = WB.model(parent, "RollUpDoor", attrs)
	d:SetAttribute("Open", open)
	d:SetAttribute("Width", w)
	d:SetAttribute("Height", math.floor((top - 0.45 - y) * 100 + 0.5) / 100)
	local a0, a1 = c - w / 2, c + w / 2
	K.onFace(d, f, "Drum", a0 - 0.4, a1 + 0.4, top + 0.1, top + 1.7, -2.3, -0.6, DOORS)
	if open then
		K.onFace(d, f, "Curtain", a0, a1, top - 0.2, top + 0.1, -0.95, -0.65, ROLLER)
		K.onFace(d, f, "BottomBar", a0, a1, top - 0.45, top - 0.2, -1.0, -0.6, DARK)
	else
		K.onFace(d, f, "Curtain", a0, a1, y + 0.25, top + 0.1, -0.95, -0.65, ROLLER)
		K.onFace(d, f, "BottomBar", a0, a1, y, y + 0.25, -1.0, -0.6, DARK)
	end
	for _, a in { a0 - 0.35, a1 } do K.onFace(d, f, "Guide", a, a + 0.35, y, top + 0.1, -1.0, -0.6, DOORS) end
	return d
end

-- A fence 8 high on the line t (along Z when alongZ, else along X) from a0 to a1: galvanised posts
-- about every 8, the mesh with dark privacy slats, a top and a bottom rail. `side` (+1 or -1) is
-- where the posts stand off the line (inside the yard).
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
-- part keeps its west piece, its east piece is a clone tagged CollisionRecoveryCut (removed again on
-- a rerun); returns the bike lane's look and heights.
local function cutCommerceWay()
	local cp = workspace.Westbridge:FindFirstChild("CommercePark")
	local cw = cp and cp:FindFirstChild("Roads") and cp.Roads:FindFirstChild("CommerceWay")
	assert(cw and cp:FindFirstChild("Walks"), "Site: build CommercePark Roads and Walks first")
	for _, d in cp:GetDescendants() do
		if d:GetAttribute("CollisionRecoveryCut") then d:Destroy() end
	end
	local function find(container, name, zc)
		for _, p in container:GetChildren() do
			if p.Name == name and p:IsA("BasePart") then
				local s, c = p:GetAttribute("CollisionRecoverySize") or p.Size, p:GetAttribute("CollisionRecoveryPosition") or p.Position
				if math.abs(c.Z - zc) < 0.1 and c.X - s.X / 2 < DRIVE.x0 and c.X + s.X / 2 > DRIVE.x1 then return p end
			end
		end
		return nil
	end
	local function cut(p)
		local s, c = original(p, "CollisionRecovery")
		local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
		reshape(p, a0, DRIVE.x0, c.Z - s.Z / 2, c.Z + s.Z / 2, c)
		local east = p:Clone()
		for k in east:GetAttributes() do east:SetAttribute(k, nil) end
		east:SetAttribute("CollisionRecoveryCut", true)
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

function CR.site()
	local m = section("Site")
	local r = Random.new(6601)

	-- 1. Commerce Way's walk and bike lane cut at the driveway; the walk carried across it level (a
	-- ramp for vehicles in its outer 1.5, a ramp down into the lot behind it), the crossing marked
	-- (people on foot have the right of way); the bike lane dashed across it
	local bike, by0, by1 = cutCommerceWay()
	local dw = WB.model(m, "Driveway", { Crossing = "Commerce Way south walk at Collision & Recovery" })
	driveRamp(dw, DRIVE.x0, -754, DRIVE.x1, -752.5, "S")
	R(dw, "Sidewalk", DRIVE.x0, -752.5, DRIVE.x1, -749, 0, WALKY, L.walk)
	driveRamp(dw, DRIVE.x0, -749, DRIVE.x1, -747, "N")
	for x = DRIVE.x0 + 1, DRIVE.x1 - 2.5, 4 do R(dw, "Stripe", x, -752.2, x + 2, -749.3, WALKY, WALKY + 0.03, PAINT) end
	for x = DRIVE.x0, DRIVE.x1 - 3.9, 8 do R(dw, "BikeLaneDash", x, -758, x + 4, -754, by0, by1, bike) end

	-- 2. the paving: the front lot to the east lot line (a kerb on it), concrete in front of the bays,
	-- the lane and the yard
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", STALL_X[1], STALL_Z[1], WING.x1, WING.z0, 0, Y, L.asphalt) -- the front lot
	R(pv, "Asphalt", WING.x1, STALL_Z[1], FENCE_E, GATE_Z, 0, Y, L.asphalt)
	R(pv, "Asphalt", DRIVE.x0, -747, FENCE_E, STALL_Z[1], 0, Y, L.asphalt)
	R(pv, "Asphalt", DRIVE.x1, LOT.z0, FENCE_E, -747, 0, Y, L.asphalt)
	R(pv, "BayApron", SHOP.x0, GATE_Z - 6, SHOP.x1, GATE_Z, Y, Y + 0.012, CONC)
	R(pv, "Asphalt", LANE.x0, LANE.z0, LANE.x1, LANE.z1, 0, Y, L.asphalt) -- the lane
	R(pv, "Asphalt", YARD.x0, YARD.z0, YARD.x1, YARD.z1, 0, Y, L.asphalt) -- the yard
	R(pv, "Kerb", FENCE_E, LOT.z0, LOT.x1, GATE_Z, 0, 0.5, KERB) -- the east lot line

	-- 3. walks (0.8): the walk from Commerce Way's sidewalk to the reception's door, flat and unbroken
	-- (the kerb ramp is in the accessible space's aisle, outside the walk); the step at the staff door
	-- to the yard
	local wk = WB.model(m, "Walks")
	R(wk, "WestWalk", WEST_WALK.x0, WEST_WALK.z0, WEST_WALK.x1, WEST_WALK.z1, 0, WALKY, L.walk)
	ramp(wk, "CurbRamp", RAMP.x0, RAMP.z0, RAMP.x1, RAMP.z1, Y, WALKY, "W", L.walk)
	R(wk, "YardStep", 297, -650, 301, -648.8, Y, 0.5, KERB)

	-- 4. planting (the landscaping standard: fullest at the frontage and the reception, the lighter
	-- grass, within the 200,000-triangle budget): a raised bed along the frontage (a low boxwood
	-- hedge screening the cars' fronts, grasses at the street; no trees, so the building stays in view
	-- from Commerce Way, as at Commercial Motors); a planted strip by
	-- the reception; birches (narrow crowns, clear of the yard) and shrub groups along the yard's south
	-- fence on the walk from the Commons
	local pl = WB.model(m, "Planting")
	local fb = WB.model(pl, "FrontageBed")
	local BED_Y = 0.72
	R(fb, "Kerb", FRONT_STRIP.x0, FRONT_STRIP.z0, FRONT_STRIP.x1, FRONT_STRIP.z1, 0, 0.65, KERB)
	R(fb, "Mulch", FRONT_STRIP.x0 + 0.3, FRONT_STRIP.z0 + 0.3, FRONT_STRIP.x1 - 0.3, FRONT_STRIP.z1 - 0.3, 0.65, BED_Y, L.mulch)
	local TREES = {} -- (none: two street maples hid the whole building from the street)
	local function clearOf(x, list, d)
		for _, t in list do
			if math.abs(x - t) < d then return false end
		end
		return true
	end
	for x = 290.4, 324.6, 2 do
		if clearOf(x, TREES, 1.6) and clearOf(x, { 298.5 }, 1.2) then shrub(fb, r, x + r:NextNumber(-0.15, 0.15), -746.1, BED_Y) end
	end
	for x = 291, 332.5, 2.75 do
		if clearOf(x, TREES, 1.8) and clearOf(x, { 298.5 }, 1.2) and x < 326 then grass(fb, r, x + r:NextNumber(-0.3, 0.3), -748.0 + r:NextNumber(-0.15, 0.15), BED_Y) end
	end
	local ws = WB.model(pl, "ReceptionStrip")
	R(ws, "Lawn", LOT.x0, WEST_WALK.z1, WING.x0, -650, 0, 0.1, L.lawn)
	R(ws, "Mulch", LOT.x0 + 0.3, -685.7, WING.x0 - 0.2, -676, 0.1, 0.18, L.mulch)
	for _, q in { { 286.4, -684.6 }, { 287.6, -682.8 }, { 286.3, -680.6 } } do shrub(ws, r, q[1], q[2], 0.18) end
	for _, q in { { 287.3, -685.2 }, { 287.3, -678.4 }, { 286.3, -677.2 } } do grass(ws, r, q[1], q[2], 0.18) end
	-- (no trees here: the strip is 4 wide and a crown grows through the wing's wall) a second bed under
	-- the staff room's window
	R(ws, "Mulch", LOT.x0 + 0.3, -668, WING.x0 - 0.2, -652, 0.1, 0.18, L.mulch)
	for _, q in { { 286.3, -666.6 }, { 287.5, -662.8 }, { 286.3, -659.0 }, { 287.5, -655.2 } } do shrub(ws, r, q[1], q[2], 0.18) end
	for _, q in { { 287.3, -664.8 }, { 286.2, -661.0 }, { 287.3, -657.2 }, { 286.3, -653.6 } } do grass(ws, r, q[1], q[2], 0.18) end
	local ss = WB.model(pl, "SouthStrip")
	R(ss, "Lawn", LOT.x0, -605, LOT.x1, LOT.z1, 0, 0.1, L.lawn)
	for i, x in { 293, 323, 353 } do WB.tree(ss, "StoreBirch", x, -604, if i == 2 then 0.68 else 0.75, 6620 + x, 0.1) end -- (as Commercial Motors' south strip)
	for _, x in { 300.5, 315.5, 330.5, 345.5 } do
		for _, dx in { -2, 0, 2 } do shrub(ss, r, x + dx, -604 + r:NextNumber(-0.2, 0.2), 0.1) end
	end
	R(pl, "Lawn", FENCE_E + 0.3, GATE_Z, LOT.x1, -605, 0, 0.1, L.lawn) -- the strip outside the east fence

	-- 5. fences (8 high, chain-link with privacy slats) round the yard and the lane: the east lot line
	-- from the gate, the south line, the west line, the short piece by the wing; the gate across the
	-- lane, its two leaves open against the shop and the fence (gameplay-ready: a YardGate)
	local fn = WB.model(m, "Fences")
	fence(fn, true, FENCE_E + 0.3, GATE_Z, YARD.z1 + 0.3, -1)
	fence(fn, false, YARD.z1 + 0.3, YARD.x0 - 0.3, FENCE_E + 0.3, -1)
	fence(fn, true, YARD.x0 - 0.3, YARD.z0, YARD.z1 + 0.3, 1)
	fence(fn, false, YARD.z0 - 0.3, YARD.x0 - 0.3, WING.x0, 1)
	local gate = WB.model(fn, "Gate", { Open = true, Width = FENCE_E - SHOP.x1, Leaves = 2 })
	R(gate, "Post", FENCE_E, GATE_Z - 0.3, FENCE_E + 0.6, GATE_Z + 0.3, 0, FH + 0.4, FENCEP)
	R(gate, "Post", SHOP.x1, GATE_Z - 0.3, SHOP.x1 + 0.35, GATE_Z + 0.3, 0, FH + 0.4, FENCEP) -- on the shop's corner
	local LEAF_L = (FENCE_E - SHOP.x1) / 2
	for i, x in { SHOP.x1 + 0.12, FENCE_E - 0.12 } do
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
	-- kerb ramp, wheel stops), the painted island, the bays' numbers, the lane, the tow-truck spaces
	-- and the yard spaces
	local mk = WB.model(m, "Markings")
	local st = WB.model(mk, "CustomerSpaces")
	for _, x in { 303, 312, 321, 330 } do paint(st, V(x, 0, STALL_Z[1]), V(x, 0, STALL_Z[2] - 0.3), 0.35) end
	paint(st, V(294, 0, STALL_Z[1]), V(294, 0, STALL_Z[2] - 0.3), 0.35, BLUE)
	paint(st, V(289.4, 0, STALL_Z[2] - 0.3), V(294, 0, STALL_Z[2] - 0.3), 0.35, BLUE)
	for z = STALL_Z[1] + 0.6, STALL_Z[2] - 2.4, 2.6 do
		if z + 2.4 < RAMP.z0 - 0.3 or z > RAMP.z1 + 0.3 then paint(st, V(289.5, 0, z), V(293.6, 0, z + 2.2), 0.3, BLUE) end
	end
	for x = 298.5, 325.5, 9 do R(st, "WheelStop", x - 2.6, STALL_Z[1] + 2.8, x + 2.6, STALL_Z[1] + 3.4, Y, Y + 0.45, KERB) end -- (the cars' noses clear of the bed)
	local acc = WB.model(st, "AccessibleSpace")
	R(acc, "Blue", 294.3, STALL_Z[1] + 2.6, 302.7, STALL_Z[2] - 1, Y, Y + 0.02, BLUE)
	wheelchair(acc, V(298.5, 0, -735.5), V(0, 0, -1), 1.2, Y)
	station(acc, "AccessibleParking", 1, "Customers")
	local isl = WB.model(mk, "PaintedIsland", { Note = "Flush: the tow trucks swing over it" })
	for _, x in { ISLAND.x0 + 0.2, ISLAND.x1 - 0.2 } do paint(isl, V(x, 0, ISLAND.z0 + 0.2), V(x, 0, ISLAND.z1 - 0.2), 0.3) end
	paint(isl, V(ISLAND.x0, 0, ISLAND.z1 - 0.2), V(ISLAND.x1, 0, ISLAND.z1 - 0.2), 0.3)
	for z = ISLAND.z0 + 1, ISLAND.z1 - 3.4, 3 do paint(isl, V(ISLAND.x0 + 0.5, 0, z + 2.8), V(ISLAND.x1 - 0.5, 0, z), 0.3) end
	for k, bx in BAYS do
		floorWords(mk, V(0, 0, 1), { { at = V(bx, 0, GATE_Z - 3.4), w = 7, h = 2.8, text = "BAY " .. k } }, Y + 0.012)
	end
	for _, x in { SHOP.x0 + 11.5, SHOP.x0 + 23 } do paint(mk, V(x, 0, GATE_Z - 5.6), V(x, 0, GATE_Z - 0.3), 0.3, YPAINT, Y + 0.012) end
	floorWords(mk, V(0, 0, 1), {
		{ at = V(348, 0, -714), w = 13, h = 3.4, text = "TOW TRUCKS" },
		{ at = V(348, 0, -709.6), w = 7, h = 2.4, text = "ONLY", colour = rgb(242, 194, 48) },
	})
	for z = GATE_Z - 4, GATE_Z - 1.4, 1.3 do paint(mk, V(SHOP.x1 + 1, 0, z), V(FENCE_E - 1, 0, z), 0.25, YPAINT) end -- keep the gate clear
	local ts = WB.model(mk, "TowSpaces")
	for _, x in { TOW[1].x0, TOW[2].x0 } do paint(ts, V(x, 0, TOW[1].z0), V(x, 0, TOW[1].z1 - 0.3), 0.3, YPAINT) end
	paint(ts, V(TOW[1].x0, 0, TOW[1].z0), V(FENCE_E - 0.3, 0, TOW[1].z0), 0.3, YPAINT)
	for k, t in TOW do
		local cx = (t.x0 + t.x1) / 2
		floorWords(ts, V(0, 0, 1), { { at = V(cx, 0, t.z0 + 2.6), w = 8, h = 2.6, text = "TOW " .. k, colour = rgb(242, 194, 48) } })
		station(R(ts, "TowTruckSpace", t.x0 + 0.2, t.z0, t.x1 - 0.2, t.z1, Y, Y + 6, GHOST), "TowTruckSpace", k, "Yard", { Size = "13 x 33", Facing = "North" })
	end
	local ys = WB.model(mk, "YardSpaces")
	for _, x in YARD_STALLS do paint(ys, V(x, 0, YARD_Z[1]), V(x, 0, YARD_Z[2] - 0.3), 0.3) end
	paint(ys, V(YARD_STALLS[#YARD_STALLS] + 9, 0, YARD_Z[1]), V(YARD_STALLS[#YARD_STALLS] + 9, 0, YARD_Z[2] - 0.3), 0.3)
	paint(ys, V(YARD_STALLS[1], 0, YARD_Z[1]), V(YARD_STALLS[#YARD_STALLS] + 9, 0, YARD_Z[1]), 0.3)
	for i, x in YARD_STALLS do
		station(R(ys, "YardSpace", x + 0.2, YARD_Z[1], x + 8.8, YARD_Z[2], Y, Y + 5, GHOST), "YardSpace", i, "Yard", { Holds = "A damaged or recovered vehicle" })
	end

	-- 7. the recovery equipment container (a 20-ft steel box, its doors to the yard)
	local ct = WB.model(m, "EquipmentContainer", { Kind = "20-ft container" })
	R(ct, "Box", CONTAINER.x0, CONTAINER.z0, CONTAINER.x1, CONTAINER.z1, Y + 0.3, Y + 8.6, CONTAINERC)
	for _, x in { CONTAINER.x0 + 0.6, CONTAINER.x1 - 1.6 } do R(ct, "Skid", x, CONTAINER.z0 + 0.4, x + 1, CONTAINER.z1 - 0.4, Y, Y + 0.3, DARK) end
	for _, x in { CONTAINER.x0 + 0.15, (CONTAINER.x0 + CONTAINER.x1) / 2 + 0.05 } do
		R(ct, "Door", x, CONTAINER.z1, x + 3.8, CONTAINER.z1 + 0.1, Y + 0.6, Y + 8.3, { color = rgb(160, 40, 36), finish = Build.Finish.Metal })
		for _, dx in { 1.1, 2.7 } do R(ct, "LockRod", x + dx - 0.06, CONTAINER.z1 + 0.1, x + dx + 0.06, CONTAINER.z1 + 0.22, Y + 0.7, Y + 8.2, STEEL) end
	end
	local plate = R(ct, "Stencil", CONTAINER.x1, CONTAINER.z0 + 3, CONTAINER.x1 + 0.06, CONTAINER.z1 - 3, Y + 4.6, Y + 6.4, GHOST)
	words(plate, FACE.E, { { "RECOVERY EQUIPMENT", WHITE_T, 0.1, 0.9 } }, 30, BRAND)
	station(ct, "RecoveryEquipment", 1, "Yard", { Holds = "Straps, chains, wheel dollies, cones, jump packs" })

	print("[CollisionRecovery] Site: built; Commerce Way's walk and bike lane cut at the driveway")
	return m
end

----------------------------------------------------------------------------------------------------
-- Building: the reception wing (glazed north and west, the recessed entrance, a black fascia
-- lettered) and the shop (a charcoal block base, grey ribbed cladding, the red band, three roll-up
-- doors, the name over them); the paint booth's doors, its roof plant
----------------------------------------------------------------------------------------------------
local W_CEIL, W_ROOF, W_TOP = 10.5, 13.2, 14.5 -- the wing: ceiling, roof, fascia top
local S_BASE, S_TOP, S_DECK = 4, 19, 17.8 -- the shop: block base, parapet, roof deck
local WI = box(WING.x0 + 0.6, SHOP.x0 - 0.15, WING.z0 + 0.6, WING.z1 - 0.6) -- inside the wing (east: the lining on the shop wall)
local SI = box(SHOP.x0 + 0.6, SHOP.x1 - 0.6, SHOP.z0 + 0.6, SHOP.z1 - 0.6) -- inside the shop's walls
local ENTRY = { -697, -690 } -- the entrance recess on the wing's west face (z0, z1), 1.8 deep
local RECESS_X = WING.x0 + 1.8
local DOOR_Z = { -696.2, -690.8 } -- the glass doors in the recess (5.4 wide)
local FN = { runsX = true, t = WING.z0, out = -1 } -- the reception's glazed front
local FW = { runsX = false, t = WING.x0, out = -1 } -- the west side (the walk)
local FWS = { runsX = true, t = WING.z1, out = 1 } -- the wing's south side (the yard)
local SFN = { runsX = true, t = SHOP.z0, out = -1 } -- the bay doors
local SFE = { runsX = false, t = SHOP.x1, out = 1 } -- the lane
local SFS = { runsX = true, t = SHOP.z1, out = 1 } -- the yard
local WING_HOLES = {
	N = { { WING.x0 + 0.8, WING.x1 - 0.8, FLOOR, W_CEIL - 0.2 } },
	W = {
		{ -699.2, -697.6, FLOOR, W_CEIL - 0.2 }, -- glazing
		{ ENTRY[1], ENTRY[2], 0, W_CEIL - 0.2 }, -- the entrance recess
		{ -689.4, -686.6, FLOOR, W_CEIL - 0.2 }, -- glazing
		{ -684.4, -679.6, 4.2, 8.4 }, -- the office's window
		{ -664.4, -656.6, 4.2, 8.4 }, -- the staff room's window
	},
	S = { { 297.6, 300.6, 0, 8.4 } }, -- the staff door to the yard
}
local SHOP_HOLES = { N = {}, E = {}, S = {}, W = {} }
for _, bx in BAYS do table.insert(SHOP_HOLES.N, { bx - DOOR_W / 2, bx + DOOR_W / 2, 0, DOOR_TOP }) end
for _, z in { -695, -685 } do table.insert(SHOP_HOLES.E, { z, z + 8, 8.6, 12.6 }) end -- windows over bay 3 (under the red band)
SHOP_HOLES.S = {
	{ BOOTH_DOOR - DOOR_W / 2, BOOTH_DOOR + DOOR_W / 2, 0, DOOR_TOP }, -- the booth's door to the yard
	{ 305, 308.5, 0, 8.2 }, -- the parts store's door
	{ 316.5, 320, 0, 8.2 }, -- the equipment room's door
}
SHOP_HOLES.W = { -- the doors from the wing (its floor 0.8, the shop's 0.25)
	{ -695.4, -692.4, 0, 8.4 }, -- the reception to bay 1
	{ -683, -680, 0, 8.4 }, -- the corridor to bay 1
	{ -664, -661, 0, 8.4 }, -- the corridor to the parts store
}

function CR.building()
	local m = section("Building")

	-- the wing: its slab, the walls (charcoal block to 3, grey cladding, the glazing), the black
	-- fascia lettered, the coping; a white lining inside
	local wg = WB.model(m, "ReceptionWing")
	R(wg, "Slab", WING.x0, WING.z0, WING.x1, WING.z1, 0, FLOOR - 0.05, KERB)
	R(wg, "Landing", WING.x0, ENTRY[1] + 0.6, RECESS_X + 0.6, ENTRY[2] - 0.6, FLOOR - 0.05, FLOOR, L.walk) -- level with the walk, through the doors
	local wl = WB.model(wg, "Walls")
	local SPEC = { -- face, runs along X, a0, a1, outside t0..t1, lining t0..t1, holes
		{ FN, true, WING.x0, WING.x1, WING.z0, WING.z0 + 0.6, WING.z0 + 0.6, WING.z0 + 0.75, WING_HOLES.N },
		{ FW, false, WING.z0 + 0.6, WING.z1 - 0.6, WING.x0, WING.x0 + 0.6, WING.x0 + 0.6, WING.x0 + 0.75, WING_HOLES.W },
		{ FWS, true, WING.x0, SHOP.x0, WING.z1 - 0.6, WING.z1, WING.z1 - 0.75, WING.z1 - 0.6, WING_HOLES.S },
	}
	for _, s in SPEC do
		local f, alongX, a0, a1, holes = s[1], s[2], s[3], s[4], s[9]
		K.wall(wl, "Block", alongX, a0, a1, s[5], s[6], 0, 3, holes, BLOCK)
		K.wall(wl, "Cladding", alongX, a0, a1, s[5], s[6], 3, W_TOP, holes, RIBBED)
		local l0, l1 = a0, a1
		if alongX then l0, l1 = WI.x0, WI.x1 end
		K.wall(wl, "Lining", alongX, l0, l1, s[7], s[8], FLOOR, W_CEIL, holes, LINING)
		local c0, c1 = a0, a1
		if not alongX then c0, c1 = WING.z0, WING.z1 end
		if f == FWS then c1 = SHOP.x0 - 0.3 end -- (the south side stops at the shop)
		K.onFace(wl, f, "Fascia", c0 - 0.3, c1 + 0.3, W_CEIL + 0.2, W_TOP, 0, 0.3, BLACK)
		K.onFace(wl, f, "RedLine", c0 - 0.12, c1 + 0.12, W_CEIL - 0.25, W_CEIL + 0.2, 0, 0.18, REDM)
	end
	-- the projection's east return (2 forward of the shop) and the wing's coping
	R(wl, "Cladding", WING.x1 - 0.6, WING.z0 + 0.6, WING.x1, SHOP.z0, 0, W_TOP, RIBBED)
	K.onFace(wl, { runsX = false, t = WING.x1, out = 1 }, "Fascia", WING.z0 - 0.3, SHOP.z0, W_CEIL + 0.2, W_TOP, 0, 0.3, BLACK)
	for _, c in { { WING.x0 - 0.3, WING.z0 - 0.3, WING.x1 + 0.3, WING.z0 + 0.6 }, { WING.x0 - 0.3, WING.z0 + 0.6, WING.x0 + 0.6, WING.z1 + 0.3 }, { WING.x0 + 0.6, WING.z1 - 0.6, SHOP.x0, WING.z1 + 0.3 }, { WING.x1 - 0.6, WING.z0 + 0.6, WING.x1 + 0.3, SHOP.z0 } } do
		R(wl, "Coping", c[1], c[2], c[3], c[4], W_TOP, W_TOP + 0.25, COPING)
	end
	-- the glazed front and west side, the windows, the entrance recess (its returns, its back wall
	-- with the glass doors, its soffit), the staff door to the yard
	local gl = WB.model(wg, "Glazing")
	glazing(gl, FN, WING.x0 + 0.8, WING.x1 - 0.8, FLOOR, W_CEIL - 0.2, 3, true)
	glazing(gl, FW, -699.2, -697.6, FLOOR, W_CEIL - 0.2, 0, true)
	glazing(gl, FW, -689.4, -686.6, FLOOR, W_CEIL - 0.2, 0, true)
	glazing(gl, FW, -684.4, -679.6, 4.2, 8.4, 1)
	glazing(gl, FW, -664.4, -656.6, 4.2, 8.4, 2)
	local rc = WB.model(wg, "EntranceRecess")
	R(rc, "Return", WING.x0, ENTRY[1], RECESS_X + 0.6, ENTRY[1] + 0.6, 0, W_CEIL - 0.2, RIBBED)
	R(rc, "Return", WING.x0, ENTRY[2] - 0.6, RECESS_X + 0.6, ENTRY[2], 0, W_CEIL - 0.2, RIBBED)
	K.wall(rc, "Back", false, ENTRY[1] + 0.6, ENTRY[2] - 0.6, RECESS_X, RECESS_X + 0.6, 0, W_CEIL - 0.2, { { DOOR_Z[1], DOOR_Z[2], 0, 9.4 } }, BLACK)
	R(rc, "Soffit", WING.x0, ENTRY[1] + 0.6, RECESS_X, ENTRY[2] - 0.6, W_CEIL - 0.4, W_CEIL - 0.2, BLACK)
	glassDoors(rc, { runsX = false, t = RECESS_X, out = -1 }, DOOR_Z[1], DOOR_Z[2], 7.8, 9.4)
	station(rc, "Entrance", 1, "Reception", { Accessible = true, Level = true })
	door(wg, true, 297.6, 300.6, WING.z1 - 0.3, FLOOR, 8.4, DOORS, "StaffDoor")
	-- the roof behind the fascia, the ceiling inside
	R(wg, "Roof", WI.x0, WI.z0, WI.x1, WI.z1, W_ROOF, W_ROOF + 0.3, ROOFM)
	R(wg, "Ceiling", WI.x0, WI.z0, WI.x1, WI.z1, W_CEIL, W_CEIL + 0.15, CEILING)
	-- the canopy over the entrance and the walk (black steel, a red edge, cantilevered), lit
	local cn = WB.model(wg, "Canopy")
	R(cn, "Canopy", WEST_WALK.x0 + 0.2, ENTRY[1] - 1.5, WING.x0, ENTRY[2] + 1.5, W_CEIL - 0.9, W_CEIL - 0.5, BLACK)
	R(cn, "Edge", WEST_WALK.x0 + 0.2, ENTRY[1] - 1.5, WEST_WALK.x0 + 0.35, ENTRY[2] + 1.5, W_CEIL - 1.05, W_CEIL - 0.9, REDM)
	local dl = R(cn, "Downlight", 286.3, -694.2, 287.5, -692.8, W_CEIL - 0.98, W_CEIL - 0.9, NEON)
	dl:AddTag("WestbridgeNightLight")
	lamp(dl, Enum.NormalId.Bottom, 1.0, 16)
	-- the name on the fascia: the front, the west side by the entrance
	local nb = R(wg, "NameBoard", WING.x0 + 0.6, WING.z0 - 0.34, WING.x1 - 0.6, WING.z0 - 0.3, W_CEIL + 0.5, W_TOP - 0.3, { color = BLACK_C, finish = Build.Finish.Metal, collide = false })
	words(nb, FACE.N, { { "RECEPTION", WHITE_T, 0.18, 0.82 } }, 24, BRAND)
	local nw = R(wg, "NameBoard", WING.x0 - 0.34, -700, WING.x0 - 0.3, -672, W_CEIL + 0.4, W_TOP - 0.25, { color = BLACK_C, finish = Build.Finish.Metal, collide = false })
	words(nw, FACE.W, {
		{ "COLLISION & RECOVERY", WHITE_T, 0.1, 0.62 },
		{ "REPAIRS  ·  PAINT  ·  24-HOUR TOWING", LIGHT_T, 0.68, 0.92 },
	}, 20, BRAND)

	-- the shop: a charcoal block base, grey ribbed cladding to the parapet, a pale liner inside
	local sh = WB.model(m, "Shop")
	R(sh, "Floor", SI.x0, SI.z0, SI.x1, SI.z1, 0, SHOPY, SEALED)
	for _, bx in BAYS do R(sh, "DoorSill", bx - DOOR_W / 2, SHOP.z0, bx + DOOR_W / 2, SI.z0, 0, SHOPY, SEALED) end
	-- (Level 13) the jobs' way in: the guide leads to this door before the floor inside
	WB.workEntrance(sh, V(BAYS[2], SHOPY, SHOP.z0 + 0.5), V(0, 0, -1), "Motor Row Collision & Recovery", "body shop door")
	R(sh, "DoorSill", BOOTH_DOOR - DOOR_W / 2, SI.z1, BOOTH_DOOR + DOOR_W / 2, SHOP.z1, 0, SHOPY, SEALED)
	for _, d in { { 305, 308.5 }, { 316.5, 320 } } do R(sh, "DoorSill", d[1], SI.z1, d[2], SHOP.z1, 0, SHOPY, SEALED) end
	local sw = WB.model(sh, "Walls")
	local SSPEC = {
		{ SFN, true, SHOP.x0, SHOP.x1, SHOP.z0, SHOP.z0 + 0.6, SHOP_HOLES.N, true },
		{ SFS, true, SHOP.x0, SHOP.x1, SHOP.z1 - 0.6, SHOP.z1, SHOP_HOLES.S, true },
		{ SFE, false, SHOP.z0 + 0.6, SHOP.z1 - 0.6, SHOP.x1 - 0.6, SHOP.x1, SHOP_HOLES.E, true },
		{ { runsX = false, t = SHOP.x0, out = -1 }, false, SHOP.z0 + 0.6, SHOP.z1 - 0.6, SHOP.x0, SHOP.x0 + 0.6, SHOP_HOLES.W, false }, -- shared with the wing
	}
	for _, s in SSPEC do
		if s[8] then
			K.wall(sw, "Block", s[2], s[3], s[4], s[5], s[6], 0, S_BASE, s[7], BLOCK)
			K.wall(sw, "Cladding", s[2], s[3], s[4], s[5], s[6], S_BASE, S_TOP, s[7], RIBBED)
			local c0, c1 = s[3], s[4]
			if not s[2] then c0, c1 = SHOP.z0, SHOP.z1 end
			for _, p in K.runs(c0, c1, s[7], S_BASE) do K.onFace(sw, s[1], "BaseCap", p[1], p[2], S_BASE - 0.1, S_BASE + 0.1, 0, 0.12, COPING) end
		else
			K.wall(sw, "Wall", s[2], s[3], s[4], s[5], s[6], 0, S_TOP, s[7], RIBBED)
			K.wall(sw, "Lining", false, SHOP.z0, WING.z1 - 0.6, SHOP.x0 - 0.15, SHOP.x0, FLOOR, W_CEIL, s[7], LINING) -- the wing's side
		end
	end
	for _, s in SSPEC do
		local t0, t1 = s[6], s[6] + 0.04
		if s[1].out > 0 then t0, t1 = s[5] - 0.04, s[5] end
		local a0, a1 = s[3], s[4]
		if s[2] then a0, a1 = SI.x0, SI.x1 end
		if s[8] then K.wall(sw, "Liner", s[2], a0, a1, t0, t1, S_BASE, S_DECK, s[7], LINER) end
	end
	for _, c in { { SHOP.x0, SHOP.z0, SHOP.x1, SHOP.z0 + 0.6 }, { SHOP.x0, SHOP.z1 - 0.6, SHOP.x1, SHOP.z1 }, { SHOP.x0, SHOP.z0 + 0.6, SHOP.x0 + 0.6, SHOP.z1 - 0.6 }, { SHOP.x1 - 0.6, SHOP.z0 + 0.6, SHOP.x1, SHOP.z1 - 0.6 } } do
		R(sw, "Coping", c[1] - 0.15, c[2] - 0.15, c[3] + 0.15, c[4] + 0.15, S_TOP, S_TOP + 0.25, COPING)
	end
	-- the red band (the front and the lane), the black name band over the doors, the high windows
	K.onFace(sw, SFN, "RedBand", SHOP.x0, SHOP.x1 + 0.12, 13.2, 13.9, 0, 0.12, REDM)
	K.onFace(sw, SFE, "RedBand", SHOP.z0 - 0.12, SHOP.z1, 13.2, 13.9, 0, 0.12, REDM)
	local band = K.onFace(sw, SFN, "NameBand", SHOP.x0 + 1, SHOP.x1 - 1, 14.3, 18.3, 0, 0.14, { color = BLACK_C, finish = Build.Finish.Metal, collide = false })
	words(band, FACE.N, {
		{ "COLLISION", WHITE_T, 0.12, 0.88, x0 = 0.03, x1 = 0.47 },
		{ "&", RED_C, 0.12, 0.88, x0 = 0.47, x1 = 0.53 },
		{ "RECOVERY", WHITE_T, 0.12, 0.88, x0 = 0.53, x1 = 0.97 },
	}, 20, BRAND)
	local lane = K.onFace(sw, SFE, "LaneSign", -697, -679, 14.3, 17.6, 0, 0.14, { color = BLACK_C, finish = Build.Finish.Metal, collide = false })
	words(lane, FACE.E, {
		{ "MOTOR ROW COLLISION & RECOVERY", WHITE_T, 0.08, 0.6 },
		{ "24-HOUR TOWING AND ROADSIDE RECOVERY", LIGHT_T, 0.66, 0.92 },
	}, 20, BRAND)
	for _, h in SHOP_HOLES.E do
		K.onFace(sw, SFE, "Panel", h[1], h[2], h[3], h[4], -0.35, -0.25, POLY)
		K.onFace(sw, SFE, "Frame", h[1], h[2], h[3], h[3] + 0.2, -0.6, 0, FRAME)
		K.onFace(sw, SFE, "Frame", h[1], h[2], h[4] - 0.2, h[4], -0.6, 0, FRAME)
		for k = 0, 3 do
			local a = h[1] + k * (h[2] - h[1]) / 3
			K.onFace(sw, SFE, "Mullion", math.max(h[1], a - 0.1), math.min(h[2], a + 0.1), h[3], h[4], -0.5, -0.1, FRAME)
		end
	end

	-- the doors: the three bays' (open), the booth's two (the bay side open, the yard side shut), the
	-- staff doors to the yard; yellow jamb guards at the bays; the bay signs
	local dr = WB.model(sh, "Doors")
	for k, bx in BAYS do
		local d = rollUp(dr, SFN, bx, DOOR_W, DOOR_TOP, SHOPY, true, { Bay = k })
		for _, g in { { bx - DOOR_W / 2 - 0.7, bx - DOOR_W / 2 }, { bx + DOOR_W / 2, bx + DOOR_W / 2 + 0.7 } } do
			R(d, "JambGuard", g[1], SHOP.z0 - 0.4, g[2], SHOP.z0, 0, 3.6, YLIFT)
			R(d, "JambBand", g[1] - 0.02, SHOP.z0 - 0.42, g[2] + 0.02, SHOP.z0 - 0.38, 2.8, 3.2, { color = rgb(30, 30, 32), finish = Build.Finish.Metal, collide = false })
		end
		local sign = K.onFace(d, SFN, "BaySign", bx - 3.2, bx + 3.2, 11.25, 12.85, 0, 0.12, { color = BLACK_C, finish = Build.Finish.Metal, collide = false })
		words(sign, FACE.N, { { "BAY " .. k, WHITE_T, 0.1, 0.9 } }, 30, BRAND)
		station(d, "BayDoor", k, "Shop", { BayKind = ({ "Frame and body", "Lift and diagnostics", "Paint prep" })[k] })
	end
	rollUp(dr, SFS, BOOTH_DOOR, DOOR_W, DOOR_TOP, SHOPY, false, { Booth = "Yard door" })
	door(dr, true, 305, 308.5, SHOP.z1 - 0.3, SHOPY, 8.2, DOORS, "PartsDoor")
	door(dr, true, 316.5, 320, SHOP.z1 - 0.3, SHOPY, 8.2, DOORS, "EquipmentDoor")
	for _, z in { -695.4, -683, -664 } do
		door(dr, false, z, z + 3, SHOP.x0 + 0.3, FLOOR, 8.4, DOORS, "Door")
		R(dr, "Threshold", SHOP.x0 - 0.15, z, SHOP.x0 + 0.6, z + 3, 0, FLOOR, KERB) -- (the wing's floor, then a step down to the shop's)
		R(dr, "Step", SHOP.x0 + 0.6, z, SHOP.x0 + 1.4, z + 3, SHOPY, 0.55, KERB)
	end
	-- wall packs: on the piers between the bay doors (lit), over the lane and the yard doors
	for i, q in { { SFN, SHOP.x0 + 11.5 }, { SFN, SHOP.x0 + 23 }, { SFE, -674 }, { SFS, 311.5 } } do
		local f, a = q[1], q[2]
		local wp = WB.model(sh, "WallPack")
		K.onFace(wp, f, "Body", a - 0.55, a + 0.55, 11.6, 12.4, 0, 0.5, DARK)
		local lens = K.onFace(wp, f, "Lens", a - 0.45, a + 0.45, 11.52, 11.6, 0.05, 0.45, NEON)
		lens:AddTag("WestbridgeNightLight")
		lamp(lens, Enum.NormalId.Bottom, 1.2, if i <= 2 then 28 else 34)
	end

	-- the roof: steel joists under the deck; the booth's exhaust stack and air unit on top
	local rf = WB.model(sh, "Roof")
	R(rf, "Deck", SI.x0, SI.z0, SI.x1, SI.z1, S_DECK, S_DECK + 0.4, DECK)
	for _, z in { -690, -682, -666, -658 } do R(rf, "Joist", SI.x0, z - 0.25, SI.x1, z + 0.25, S_DECK - 1.4, S_DECK, JOIST) end
	R(rf, "Joist", SI.x0, BAY_Z - 0.25, SI.x1, BAY_Z + 0.25, S_DECK - 1.4, S_DECK, JOIST)
	local pk = WB.model(rf, "BoothPlant", { Serves = "The paint booth" })
	WB.disc(pk, "ExhaustStack", V(332.5, 0, -655.5), 0.9, S_DECK + 0.4, 24.5, STEEL)
	WB.disc(pk, "StackCap", V(332.5, 0, -655.5), 1.25, 24.5, 24.8, DARK)
	R(pk, "AirUnit", 325, -669, 333, -663, S_DECK + 0.4, 21.6, { color = rgb(186, 190, 194), finish = Build.Finish.Metal })
	R(pk, "Duct", 327.5, -663, 330.5, -657.5, S_DECK + 0.4, 19.8, STEEL)
	print("[CollisionRecovery] Building: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
-- A partition from the floor to `top`, 0.25 thick, centred on `c`.
local function partition(parent, alongX, a0, a1, c, holes, look, y0, top)
	K.wall(parent, "Partition", alongX, a0, a1, c - 0.125, c + 0.125, y0 or FLOOR, top or W_CEIL, holes or {}, look or LINING)
end

-- A counter: a dark kick, a body, a stone top (h high), standing on `y` (default the wing's floor).
local function counter(parent, name, x0, z0, x1, z1, h, body, top, y)
	y = y or FLOOR
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, y, y + 0.4, DARK)
	R(m, "Body", x0, z0, x1, z1, y + 0.4, y + h - 0.2, body or BLACK)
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
	return EK.prop(parent, "CateringConferenceChair", V(x, y or FLOOR, z), dir, nil, "soft")
end

-- A screen (dark glass, lettering) on face `face`.
local function tv(parent, name, x0, z0, x1, z1, y0, y1, face, rows)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, SCREEN)
	words(s, FACE[face], rows, 40, BRAND)
	return s
end

local function reception(m)
	local rp = WB.model(m, "Reception")
	R(rp, "Floor", WI.x0, WI.z0, WI.x1, -686.125, FLOOR - 0.05, FLOOR, TILEF)
	-- the estimating desk facing the door: a lowered end for wheelchair users, a terminal, a screen;
	-- the staff side behind it
	local c = counter(rp, "EstimatingDesk", 296.6, -697.6, 298.6, -693.0, 3.6) -- (short: the accessible way to the restroom passes its end)
	R(c, "LowTop", 296.5, -699.0, 298.7, -697.6, FLOOR + 2.6, FLOOR + 2.8, QUARTZ) -- (2.8 high)
	R(c, "LowBody", 296.6, -698.9, 298.6, -697.6, FLOOR + 0.4, FLOOR + 2.6, BLACK)
	R(c, "Fascia", 296.45, -697.6, 296.6, -693.0, FLOOR + 1.6, FLOOR + 3.0, REDM)
	EK.prop(c, "TCPosTerminal", V(297.9, FLOOR + 3.6, -694.0), V(-1, 0, 0), nil, "tiny")
	computer(c, V(297.15, FLOOR + 3.6, -695.8), V(1, 0, 0), 0.95) -- (corrections: on a stand, a keyboard and mouse)
	chair(rp, 299.7, -694.8, V(-1, 0, 0))
	station(c, "EstimatingDesk", 1, "Reception", { Does = "Estimates, insurance claims, vehicle check-in" })
	station(R(rp, "CheckInPoint", 293.6, -697.5, 296.4, -690.5, FLOOR, FLOOR + 6, GHOST), "VehicleCheckIn", 1, "Reception")
	-- the waiting area: a chair by the glass, a sofa by the partition (no table: the accessible way to
	-- the restroom passes in front of it), coffee, a screen
	local wa = WB.model(rp, "Waiting")
	chair(wa, 290.65, -698.4, V(0, 0, 1)) -- (one: the low counter's customer side stays clear, 4.9 wide)
	EK.prop(wa, "Sofa", V(292.7, FLOOR, -687.6), V(0, 0, -1), nil, "solid")
	EK.prop(wa, "HousePlant", V(300.2, FLOOR, -698.3), V(0, 0, 1), nil, "soft") -- (the staff side's corner, by the glass)
	local cf = counter(wa, "CoffeeStation", 295.8, -687.5, 297.3, -686.125, 3.1)
	EK.prop(cf, "TCCoffeeBrewer", V(296.55, FLOOR + 3.1, -686.8), V(0, 0, -1), 0.75, "tiny")
	tv(wa, "Screen", 290.4, -686.25, 294.2, -686.125, FLOOR + 5.0, FLOOR + 7.2, "N", {
		{ "COLLISION & RECOVERY", WHITE_T, 0.12, 0.42 },
		{ "Estimates  ·  Insurance claims  ·  24-hour towing", rgb(200, 204, 210), 0.56, 0.82 },
	})
	station(wa, "WaitingArea", 1, "Reception")
	lamp(panel(rp, 294.5, -693, 2.4, 1.2, W_CEIL), nil, 0.9, 20)
	panel(rp, 294.5, -688.5, 2.4, 1.2, W_CEIL)
end

local function backRooms(m)
	local br = WB.model(m, "BackRooms")
	-- partitions: the reception's back (its door to the corridor), the rooms' east wall on the
	-- corridor (their doors), between the rooms
	partition(br, true, WI.x0, WI.x1, -686, { { 297.4, 301.1, FLOOR, 8.6 } }) -- (3.7 wide: the accessible route to the restroom)
	partition(br, false, -686, WI.z1, 297, { { -681.4, -678.4, FLOOR, 8.6 }, { -676.6, -672.9, FLOOR, 8.6 }, { -667, -664, FLOOR, 8.6 } })
	partition(br, true, WI.x0, 296.875, -677)
	partition(br, true, WI.x0, 296.875, -670)
	door(br, true, 297.4, 301.1, -686, FLOOR, 8.6, DOORW, "Door")
	-- the corridor
	R(br, "CorridorFloor", 297.125, -685.875, WI.x1, WI.z1, FLOOR - 0.05, FLOOR, VINYL)
	panel(br, 299, -676, 1.6, 1.0, W_CEIL)
	panel(br, 299, -660, 1.6, 1.0, W_CEIL)
	board(br, "ShopSign", 300.8, -684.6, 300.9, -678.6, FLOOR + 8.8, FLOOR + 9.6, "W", { { "SHOP  ·  PARTS  ·  YARD", BLACK_C, 0.15, 0.85 } }, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic }, collide = false }, 40)
	-- the dispatch office: the tow dispatch console (two screens, the radio), the area map, a desk
	local of = WB.model(br, "Office")
	R(of, "Floor", WI.x0, -685.875, 296.875, -677.125, FLOOR - 0.05, FLOOR, VINYL)
	door(of, false, -681.4, -678.4, 297, FLOOR, 8.6, DOORW, "Door")
	local dk = desk(of, WI.x0 + 0.1, -685.6, WI.x0 + 2.6, -679.4, 2.6)
	computer(dk, V(WI.x0 + 0.55, FLOOR + 2.6, -683.5), V(1, 0, 0), 0.95, 2) -- (corrections: two screens on stands, a keyboard and mouse)
	R(dk, "Radio", WI.x0 + 0.5, -680.6, WI.x0 + 1.3, -679.7, FLOOR + 2.6, FLOOR + 3.0, DARK)
	R(dk, "Handset", WI.x0 + 0.7, -680.4, WI.x0 + 1.1, -680.2, FLOOR + 3.0, FLOOR + 3.6, DARK)
	chair(of, WI.x0 + 3.4, -682.6, V(-1, 0, 0))
	station(dk, "TowDispatch", 1, "Office", { Does = "Towing and roadside recovery calls" })
	board(of, "AreaMap", 291.0, -685.875, 296.4, -685.8, FLOOR + 4.0, FLOOR + 8.0, "S", {
		{ "RECOVERY AREA", BLACK_C, 0.06, 0.2 },
		{ "Westbridge  ·  Motor Row  ·  Commerce Park", GREY_T, 0.26, 0.38 },
	}, { color = rgb(232, 236, 230), finish = { material = Enum.Material.SmoothPlastic }, collide = false }, 40)
	R(of, "Cabinet", 294.6, -678.9, 296.7, -677.25, FLOOR, FLOOR + 4.2, BENCHSTEEL)
	station(of, "Office", 1, "Office")
	lamp(panel(of, 293, -681.5, 2, 1.2, W_CEIL), nil, 0.8, 16)
	-- the restroom (one, accessible)
	local rr = WB.model(br, "Restroom")
	R(rr, "Floor", WI.x0, -676.875, 296.875, -670.125, FLOOR - 0.05, FLOOR, WTILE)
	door(rr, false, -676.6, -672.9, 297, FLOOR, 8.6, DOORW, "Door") -- (3.7 wide, by the toilet: a wheelchair turns in clear of the vanity)
	EK.prop(rr, "SawyerToilet", V(WI.x0 + 1.45, FLOOR, -675.4), V(1, 0, 0), nil, "solid")
	-- (corrections) the grab bars on posts and flanges into the walls: the side bar on the partition
	-- beside the toilet, from near the back wall to past its front; the rear bar on the back wall,
	-- above the cistern (clear of it), its flanges on the lining (0.15 inside the outer wall)
	grabBar(rr, V(WI.x0 + 0.4, FLOOR + 2.9, -676.875), V(WI.x0 + 4.0, FLOOR + 2.9, -676.875), V(0, 0, 1))
	grabBar(rr, V(WI.x0 + 0.15, FLOOR + 3.5, -676.45), V(WI.x0 + 0.15, FLOOR + 3.5, -673.85), V(1, 0, 0)) -- (on the wall lining's face)
	EK.prop(rr, "SawyerVanity", V(294.2, FLOOR, -671.2), V(0, 0, -1), nil, "solid")
	R(rr, "Mirror", 293.0, -670.31, 295.4, -670.25, FLOOR + 4.2, FLOOR + 7.2, MIRROR)
	board(rr, "Sign", 297.13, -672.4, 297.2, -671.4, FLOOR + 5, FLOOR + 6.2, "E", { { "RESTROOM", WHITE_T, 0.2, 0.8 } }, SIGNBLUE, 60)
	lamp(panel(rr, 293, -673.5, 2, 1.2, W_CEIL), nil, 0.7, 14)
	station(rr, "Restroom", 1, "Restroom", { Accessible = true })
	-- the staff room: a table and chairs, a counter with a sink, a fridge, lockers
	local sr = WB.model(br, "StaffRoom")
	R(sr, "Floor", WI.x0, -669.875, 296.875, WI.z1, FLOOR - 0.05, FLOOR, VINYL)
	door(sr, false, -667, -664, 297, FLOOR, 8.6, DOORW, "Door")
	-- (corrections) a commercial break-room table on T-bases and four stacking chairs (the library's
	-- banquet chair) on its long sides, tucked 0.25 under the top, clear of the bases
	breakTable(sr, 292.6, -660.8, FLOOR)
	for _, cx in { 291.8, 293.4 } do
		EK.prop(sr, "EventBanquetChair", V(cx, FLOOR, -662.65), V(0, 0, 1), nil, "soft") -- (north of it, facing it)
		EK.prop(sr, "EventBanquetChair", V(cx, FLOOR, -658.95), V(0, 0, -1), nil, "soft")
	end
	counter(sr, "Counter", WI.x0, -669.75, WI.x0 + 1.9, -666.0, 3.1, { color = rgb(236, 236, 232), finish = { material = Enum.Material.SmoothPlastic } })
	R(sr, "Sink", WI.x0 + 0.4, -668.6, WI.x0 + 1.5, -667.6, FLOOR + 3.0, FLOOR + 3.12, STEEL)
	EK.prop(sr, "CateringMiniFridge", V(WI.x0 + 1.0, FLOOR, -665.0), V(1, 0, 0), nil, "solid")
	for i = 0, 3 do
		local z0 = WI.z1 - 1.6 - i * 1.5
		R(sr, "Locker", 295.0, z0 - 1.4, 296.8, z0, FLOOR, FLOOR + 7, { color = rgb(120, 128, 136), finish = Build.Finish.Metal })
		R(sr, "LockerVent", 294.97, z0 - 1.0, 295.0, z0 - 0.4, FLOOR + 5.6, FLOOR + 6.4, DARK)
	end
	board(sr, "Notices", 296.8, -662.4, 296.875, -659.8, FLOOR + 4.2, FLOOR + 6.4, "W", { { "NOTICES", BLACK_C, 0.08, 0.3 } }, { color = rgb(196, 168, 120), finish = { material = Enum.Material.Cardboard } }, 40)
	lamp(panel(sr, 293, -660, 2, 1.2, W_CEIL), nil, 0.7, 14)
	station(sr, "StaffRoom", 1, "StaffRoom")
end

-- The shop's pieces, standing on its floor
local function workbench(parent, x0, x1, z, n)
	local m = WB.model(parent, "Workbench")
	local y, z0, z1 = SHOPY, z - 2.5, z -- along the bays' back wall (its bay side at z)
	R(m, "Top", x0, z0, x1, z1, y + 3.0, y + 3.25, BUTCHER)
	R(m, "Rail", x0, z0, x1, z0 + 0.15, y + 2.6, y + 3.0, BENCHSTEEL)
	for _, x in { x0 + 0.1, x1 - 0.35 } do R(m, "Leg", x, z0 + 0.1, x + 0.25, z1 - 0.1, y, y + 3.0, BENCHSTEEL) end
	R(m, "Shelf", x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y + 0.6, y + 0.75, BENCHSTEEL)
	R(m, "ViseBody", x1 - 1.4, z0 - 0.1, x1 - 0.6, z0 + 0.9, y + 3.25, y + 3.85, { color = rgb(170, 30, 34), finish = Build.Finish.Metal })
	R(m, "Pegboard", x0, z1 - 0.08, x1, z1, y + 4.2, y + 8.2, { color = rgb(196, 170, 130), finish = { material = Enum.Material.Wood } })
	for k = 1, 5 do
		local x = x0 + 0.6 + (k - 1) * (x1 - x0 - 1.2) / 4
		R(m, "Tool", x - 0.08, z1 - 0.16, x + 0.08, z1 - 0.08, y + 5.2 + (k % 2) * 0.4, y + 7.0, DARK)
	end
	EK.prop(m, "TradeWrench", V(x0 + 1.2, y + 3.25, z0 + 1.1), V(1, 0, 0), nil, "tiny", 1.2)
	EK.prop(m, "TradeToolbox", V(x0 + 2.8, y + 3.25, z0 + 1.4), V(0, 0, -1), nil, "tiny")
	local sl = R(m, "BenchLight", x0 + 0.5, z1 - 0.5, x1 - 0.5, z1 - 0.1, y + 8.4, y + 8.6, NEON)
	sl.CanQuery = false
	return station(m, "Workbench", n, "Shop")
end

-- Bay 1: the frame straightening bench (a low platform with four pinch-weld clamps where the car
-- stands), its pulling tower, the electronic measuring cart.
local function frameBench(parent, bx, zc)
	local m = WB.model(parent, "FrameBench", { Kind = "Frame straightening bench", Bay = 1 })
	local y = SHOPY
	R(m, "Platform", bx - 3.0, zc - 7.2, bx + 3.0, zc + 7.2, y, y + 0.9, REDSTEEL)
	R(m, "Deck", bx - 2.9, zc - 7.1, bx + 2.9, zc + 7.1, y + 0.9, y + 0.95, GRATE)
	for _, q in { { -2.2, -3.2 }, { 2.2, -3.2 }, { -2.2, 3.2 }, { 2.2, 3.2 } } do
		R(m, "Clamp", bx + q[1] - 0.4, zc + q[2] - 0.5, bx + q[1] + 0.4, zc + q[2] + 0.5, y + 0.95, y + 1.6, YLIFT)
	end
	-- the pulling tower at the bench's front corner
	R(m, "TowerBase", bx + 3.0, zc - 8.4, bx + 4.2, zc - 6.4, y, y + 0.9, REDSTEEL)
	R(m, "Tower", bx + 3.25, zc - 8.0, bx + 3.95, zc - 7.3, y + 0.9, y + 9.0, REDSTEEL)
	R(m, "TowerHead", bx + 3.1, zc - 8.15, bx + 4.1, zc - 7.15, y + 9.0, y + 9.4, DARK)
	-- (it hooks on the bench's side rail, outside the car's rear tyre)
	rod(m, "Chain", V(bx + 3.6, y + 2.2, zc - 7.3), V(bx + 3.12, y + 0.6, zc - 1.2), 0.12, DARK)
	-- the measuring cart (a screen on a rolling cabinet)
	local mc = WB.model(m, "MeasuringCart")
	R(mc, "Cabinet", bx - 4.6, zc - 2.0, bx - 3.6, zc - 0.6, y + 0.3, y + 3.6, BENCHSTEEL)
	R(mc, "Screen", bx - 4.55, zc - 1.85, bx - 4.45, zc - 0.75, y + 3.8, y + 5.0, { color = rgb(60, 140, 200), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	station(mc, "BodyMeasuring", 1, "Shop")
	return station(m, "FrameBench", 1, "Shop")
end

-- Bay 2: a two-post lift (8.8 between the posts' faces: a car's mirrors clear), its arms folded, and
-- the diagnostics cart (the scan tool's screen, its lead).
local function twoPostLift(parent, bx, zc)
	local m = WB.model(parent, "TwoPostLift", { Kind = "Two-post lift", Capacity = "Cars and light trucks", Bay = 2 })
	local y = SHOPY
	local GREYP = { color = rgb(70, 78, 88), finish = Build.Finish.Metal }
	for s, x in { bx - 5.0, bx + 5.0 } do
		R(m, "BasePlate", x - 0.8, zc - 1.0, x + 0.8, zc + 1.0, y, y + 0.1, GREYP)
		R(m, "Post", x - 0.6, zc - 0.6, x + 0.6, zc + 0.6, y + 0.1, y + 12.4, GREYP)
		local inward = if s == 1 then 1 else -1
		R(m, "Carriage", x + inward * 0.6 - 0.25, zc - 0.7, x + inward * 0.6 + 0.25, zc + 0.7, y + 0.5, y + 2.6, YLIFT)
		for _, dz in { -1, 1 } do
			local x0 = x + inward * 0.85
			R(m, "Arm", x0 - 0.22, zc + dz * 0.6, x0 + 0.22, zc + dz * 3.8, y + 0.55, y + 0.85, YLIFT)
			R(m, "Pad", x0 - 0.32, zc + dz * 3.3 - 0.32, x0 + 0.32, zc + dz * 3.3 + 0.32, y + 0.85, y + 1.0, DARK)
		end
	end
	R(m, "Beam", bx - 5.6, zc - 0.5, bx + 5.6, zc + 0.5, y + 12.4, y + 13.0, GREYP)
	R(m, "ControlBox", bx + 5.0 - 0.5, zc + 0.6, bx + 5.0 + 0.5, zc + 0.95, y + 4.2, y + 5.6, DARK)
	station(m, "VehicleLift", 1, "Shop")
	local dc = WB.model(parent, "DiagnosticsCart")
	local c0, c1, d0 = bx - 5.35, bx - 4.15, zc + 8.4 -- by the car's front, clear of the mixing room's door
	R(dc, "Cabinet", c0, d0, c1, d0 + 1.0, y + 0.3, y + 3.2, REDSTEEL)
	R(dc, "Housing", c0, d0 - 0.15, c1, d0, y + 3.3, y + 4.7, DARK)
	R(dc, "Screen", c0 + 0.1, d0 - 0.2, c1 - 0.1, d0 - 0.15, y + 3.4, y + 4.6, { color = rgb(60, 160, 110), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	rod(dc, "Lead", V(c1 - 0.3, y + 3.0, d0 - 0.1), V(bx - 1.5, y + 0.4, zc + 7.2), 0.08, DARK)
	for _, x in { c0 + 0.1, c1 - 0.1 } do Build.part(dc, "Castor", V(0.25, 0.3, 0.3), CFrame.new(x, y + 0.15, d0 + 0.5), { color = rgb(30, 30, 32), shape = Enum.PartType.Cylinder }) end
	station(dc, "Diagnostics", 1, "Shop", { Does = "Scan tool, fault codes, calibration" })
	return m
end

-- Bay 3: the paint prep station (the masking paper stand, the sanding extractor, an infrared
-- curing lamp on its stand), along the bay's west side: the way ahead into the booth stays clear.
local function prepBay(parent, bx, zc)
	local m = WB.model(parent, "PrepStation", { Bay = 3 })
	local y = SHOPY
	local x0 = bx - 5.65 -- the strip between bay 2's lift and the car
	local mp = WB.model(m, "MaskingStand")
	R(mp, "Frame", x0, zc - 7.0, x0 + 0.6, zc - 3.0, y, y + 4.2, BENCHSTEEL)
	for i, h in { 1.4, 2.6, 3.8 } do
		Build.part(mp, "Roll", V(3.6, 0.5, 0.5), CFrame.new(x0 + 0.3, y + h, zc - 5.0) * CFrame.Angles(0, math.pi / 2, 0), { color = if i == 2 then rgb(80, 150, 200) else KRAFT.color, shape = Enum.PartType.Cylinder, finish = { material = Enum.Material.Cardboard } })
	end
	R(m, "Extractor", x0, zc - 1.6, x0 + 1.2, zc, y, y + 2.8, { color = rgb(40, 104, 176), finish = Build.Finish.Metal })
	rod(m, "Hose", V(x0 + 0.9, y + 2.6, zc - 0.8), V(x0 + 2.2, y + 1.0, zc + 1.6), 0.22, DARK)
	R(m, "LampStand", x0, zc + 3.0, x0 + 0.8, zc + 3.8, y, y + 0.3, DARK)
	R(m, "LampPost", x0 + 0.25, zc + 3.25, x0 + 0.55, zc + 3.55, y + 0.3, y + 6.0, STEEL)
	R(m, "CuringLamp", x0 + 0.4, zc + 2.8, x0 + 1.8, zc + 4.0, y + 5.0, y + 7.4, { color = rgb(170, 30, 34), finish = Build.Finish.Metal })
	R(m, "LampFace", x0 + 1.8, zc + 2.9, x0 + 1.85, zc + 3.9, y + 5.1, y + 7.3, { color = rgb(255, 150, 90), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	return station(m, "PaintPrep", 1, "Shop", { Does = "Sanding, masking, primer" })
end

local function shopFloor(m)
	local sh = WB.model(m, "ShopFloor")
	local y = SHOPY
	local zc = BAY_Z - 4 - 15.65 / 2 -- a car's centre with its front 4 from the back wall
	for _, x in { SHOP.x0 + 11.5, SHOP.x0 + 23 } do R(sh, "BayLine", x - 0.15, SI.z0 + 1, x + 0.15, BAY_Z - 3.4, y, y + 0.02, YPAINT) end
	R(sh, "WorkZoneLine", SI.x0, BAY_Z - 3.4, SI.x1, BAY_Z - 3.2, y, y + 0.02, YPAINT)
	for _, bx in BAYS do R(sh, "TrenchDrain", bx - 4.5, SI.z0 + 2.2, bx + 4.5, SI.z0 + 2.8, y, y + 0.01, GRATE) end
	frameBench(sh, BAYS[1], zc)
	twoPostLift(sh, BAYS[2], zc)
	prepBay(sh, BAYS[3], zc)
	-- along the bays' back wall: a bench and a tool chest (clear of the doors behind)
	local bk = WB.model(sh, "BackWall")
	workbench(bk, 308.5, 312.8, BAY_Z - 0.2, 1)
	station(EK.prop(bk, "CMToolChest", V(321.9, y, BAY_Z - 1.35), V(0, 0, -1), nil, "solid"), "ToolChest", 1, "Shop")
	EK.prop(bk, "CMAirCompressor", V(SI.x0 + 1.2, y, BAY_Z - 1.55), V(0, 0, -1), nil, "solid")
	-- safety on the west wall; the work orders by the doors from the wing
	Build.part(sh, "FireExtinguisher", V(1.6, 0.6, 0.6), CFrame.new(SI.x0 + 0.35, y + 4.6, -686.2) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(196, 30, 30), shape = Enum.PartType.Cylinder })
	R(sh, "FirstAid", SI.x0, -677.8, SI.x0 + 0.35, -676.6, y + 4.6, y + 6.0, { color = rgb(40, 140, 80), finish = Build.Finish.Metal })
	board(sh, "WorkOrders", SI.x0, -691.6, SI.x0 + 0.08, -687.0, y + 5.4, y + 8.4, "E", {
		{ "WORK ORDERS", BLACK_C, 0.06, 0.24 },
		{ "Inspect  ·  Repair  ·  Paint  ·  Return", GREY_T, 0.34, 0.5 },
	}, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic } }, 40)
	station(sh:FindFirstChild("WorkOrders"), "WorkOrders", 1, "Shop")
	board(sh, "SafetyBoard", SI.x1 - 0.08, -696, SI.x1, -690, y + 4.4, y + 7.4, "W", {
		{ "SAFETY FIRST", rgb(170, 30, 30), 0.08, 0.36 },
		{ "Eye protection  ·  Respirators in the booth  ·  Lift points only", GREY_T, 0.46, 0.8 },
	}, { color = rgb(250, 230, 120), finish = { material = Enum.Material.SmoothPlastic } }, 40)
	-- air reels over the bays, high-bay lights (one lit a bay)
	for k, bx in BAYS do
		local ar = WB.model(sh, "AirReel")
		Build.part(ar, "Reel", V(0.9, 1.1, 1.1), CFrame.new(bx - 4.6, S_DECK - 2.2, -690), { color = rgb(242, 194, 48), shape = Enum.PartType.Cylinder })
		WB.disc(ar, "Hose", V(bx - 4.6, 0, -690), 0.12, 9.5, S_DECK - 2.7, { color = rgb(30, 30, 32), finish = { material = Enum.Material.Fabric }, collide = false })
		for _, z in { -688, -679 } do
			local hb = WB.model(sh, "HighBay")
			R(hb, "Rod", bx - 0.05, z - 0.05, bx + 0.05, z + 0.05, S_DECK - 1.6, S_DECK - 1.4, STEEL)
			WB.disc(hb, "Housing", V(bx, 0, z), 0.9, S_DECK - 2.2, S_DECK - 1.6, DARK)
			local lens = WB.disc(hb, "Lens", V(bx, 0, z), 0.8, S_DECK - 2.26, S_DECK - 2.2, NEON)
			if z == -688 then lamp(lens, Enum.NormalId.Bottom, 1.5, 28) end
		end
		station(R(sh, "BayPoint", bx - 5.5, SI.z0, bx + 5.5, BAY_Z - 3.4, y, y + 6, GHOST), "RepairBay", k, "Shop", { Inspection = k == 2 })
	end
	station(R(sh, "InspectionPoint", BAYS[2] - 4.4, zc - 7.6, BAYS[2] + 4.4, zc + 7.6, y, y + 6, GHOST), "VehicleInspection", 1, "Shop")
end

-- The rooms behind the bays: the parts store, the paint mixing room, the recovery equipment room
-- and the paint booth. Painted block partitions to the roof deck.
local function backOfShop(m)
	local bs = WB.model(m, "BackOfShop")
	local y = SHOPY
	local function blockWall(alongX, a0, a1, c, holes)
		K.wall(bs, "Partition", alongX, a0, a1, c - 0.2, c + 0.2, 0, S_DECK, holes or {}, IBLOCK)
	end
	blockWall(true, SI.x0, SI.x1, BAY_Z, {
		{ 304.4, 307.6, 0, 8.2 }, -- the parts store
		{ 315.4, 318.6, 0, 8.2 }, -- the mixing room
		{ BOOTH_DOOR - DOOR_W / 2, BOOTH_DOOR + DOOR_W / 2, 0, DOOR_TOP }, -- the booth
	})
	blockWall(false, BAY_Z + 0.2, SI.z1, PARTS.x1, { { -660, -657, 0, 8.2 } })
	blockWall(false, BAY_Z + 0.2, SI.z1, BOOTH.x0)
	blockWall(true, MIX.x0 + 0.2, MIX.x1 - 0.2, MIX.z1)
	door(bs, true, 304.4, 307.6, BAY_Z, y, 8.2, DOORS, "PartsDoor")
	door(bs, true, 315.4, 318.6, BAY_Z, y, 8.2, DOORS, "MixingDoor")
	door(bs, false, -660, -657, PARTS.x1, y, 8.2, DOORS, "Door")
	rollUp(bs, { runsX = true, t = BAY_Z - 0.2, out = 1 }, BOOTH_DOOR, DOOR_W, DOOR_TOP, y, true, { Booth = "Shop door" })
	for _, q in { { 306, "PARTS" }, { 317, "PAINT MIXING" } } do
		board(bs, "DoorSign", q[1] - 1.8, BAY_Z - 0.28, q[1] + 1.8, BAY_Z - 0.2, 8.8, 9.8, "N", { { q[2], WHITE_T, 0.15, 0.85 } }, BLACK, 40)
	end

	-- the parts store: shelving, a bumper rack, the parts desk by the door
	local ps = WB.model(bs, "PartsStore")
	station(shelving(ps, "PartsShelving", 303.3, -672.6, 305.3, -665.2, y, 8, 5, 2), "Parts", 1, "Parts") -- (the corridor's door between)
	station(shelving(ps, "PartsShelving", 303.3, -659.8, 305.3, -652.2, y, 8, 5, 3), "Parts", 2, "Parts")
	station(shelving(ps, "PartsShelving", 309.2, -669.6, 311.2, -661.6, y, 8, 5, 5), "Parts", 3, "Parts") -- (clear of the equipment room's door)
	local rack = WB.model(ps, "PanelRack", { Holds = "Bumpers, doors, bonnets" })
	for _, z in { -671.4, -669.2 } do R(rack, "Upright", 311.6, z, 312.4, z + 0.3, y, y + 6.5, BENCHSTEEL) end
	for i, c in { rgb(240, 240, 236), rgb(40, 40, 44), rgb(150, 156, 162) } do
		R(rack, "Panel", 311.75, -672.3, 312.25, -668.2, y + 0.6 + (i - 1) * 1.9, y + 2.2 + (i - 1) * 1.9, { color = c, finish = { material = Enum.Material.SmoothPlastic } })
	end
	local pd = desk(ps, 308.0, -673.6, 310.8, -672.2, 3.0, y)
	computer(pd, V(309.4, y + 3.0, -672.55), V(0, 0, -1), 0.7) -- (corrections: on a stand, a keyboard and mouse)
	station(pd, "PartsDesk", 1, "Parts")
	lamp(panel(ps, 307.2, -662, 2.4, 1.2, S_DECK - 0.4), nil, 0.9, 20)

	-- the paint mixing room: the mixing bench with the toner rack, the scale and its computer, the
	-- flammables cabinet. (corrections) The rack is three shelves of gallon toner cans under mixing
	-- lids between two steel side panels, over the bench's north end; the scale and the computer at
	-- its south end, clear of the rack; two five-gallon pails by the cabinet.
	local mx = WB.model(bs, "MixingRoom")
	R(mx, "Floor", MIX.x0 + 0.2, MIX.z0 + 0.2, MIX.x1 - 0.2, MIX.z1 - 0.2, y, y + 0.02, EPOXY)
	local mb = counter(mx, "MixingBench", MIX.x0 + 0.2, MIX.z0 + 1.0, MIX.x0 + 2.4, MIX.z1 - 1.2, 3.2, { color = rgb(236, 236, 232), finish = { material = Enum.Material.SmoothPlastic } }, { color = rgb(60, 64, 68), finish = Build.Finish.Metal }, y)
	local rk = WB.model(mb, "TonerRack")
	local RZ0, RZ1 = MIX.z0 + 1.35, -667.55 -- between the side panels
	R(rk, "Side", MIX.x0 + 0.2, RZ0 - 0.15, MIX.x0 + 1.4, RZ0, y + 3.2, y + 7.6, BENCHSTEEL)
	R(rk, "Side", MIX.x0 + 0.2, RZ1, MIX.x0 + 1.4, RZ1 + 0.15, y + 3.2, y + 7.6, BENCHSTEEL)
	local TONER = { rgb(240, 240, 236), rgb(30, 30, 32), rgb(196, 40, 36), rgb(240, 192, 40), rgb(36, 84, 170), rgb(40, 128, 72), rgb(232, 116, 36), rgb(120, 28, 40), rgb(96, 64, 150), rgb(170, 174, 178) }
	for row = 0, 2 do
		local yy = y + 4.2 + row * 1.2
		R(rk, "Shelf", MIX.x0 + 0.2, RZ0, MIX.x0 + 1.4, RZ1, yy, yy + 0.1, BENCHSTEEL)
		for i = 0, 6 do
			paintCan(rk, MIX.x0 + 0.8, RZ0 + 0.35 + i * 0.72, yy + 0.1, TONER[(row * 7 + i) % #TONER + 1])
		end
	end
	R(mb, "Scale", MIX.x0 + 0.8, -667.2, MIX.x0 + 1.8, -666.2, y + 3.2, y + 3.45, STEEL)
	computer(mb, V(MIX.x0 + 0.6, y + 3.2, -664.6), V(1, 0, 0), 0.9)
	for i, c in { rgb(236, 236, 232), rgb(40, 92, 168) } do paintPail(mx, 317.4 + i * 1.1, -663.0, y + 0.02, c) end
	R(mx, "FlammablesCabinet", MIX.x1 - 2.6, MIX.z1 - 1.6, MIX.x1 - 0.3, MIX.z1 - 0.3, y, y + 5.6, YLIFT)
	local fl = R(mx, "CabinetLabel", MIX.x1 - 2.4, MIX.z1 - 1.64, MIX.x1 - 0.5, MIX.z1 - 1.6, y + 3.8, y + 4.6, { color = rgb(170, 30, 30), finish = { material = Enum.Material.SmoothPlastic }, collide = false })
	words(fl, FACE.N, { { "FLAMMABLE", WHITE_T, 0.15, 0.85 } }, 40, BRAND)
	station(mb, "PaintMixing", 1, "Paint", { Does = "Colour matching and mixing" })
	lamp(panel(mx, 318, -668, 2.4, 1.2, S_DECK - 0.4), nil, 0.9, 18)

	-- the recovery equipment room: the compressor, the tool chest, the recovery gear (straps and
	-- chains on hooks, wheel dollies, cones, jump packs), the trucks' chargers
	local eq = WB.model(bs, "EquipmentRoom")
	EK.prop(eq, "CMToolChest", V(318.2, y, EQUIP.z0 + 1.35), V(0, 0, 1), nil, "solid")
	EK.prop(eq, "CMAirCompressor", V(321.5, y, EQUIP.z0 + 1.5), V(0, 0, 1), nil, "solid")
	local gear = WB.model(eq, "RecoveryGear", { Holds = "Straps, chains, wheel dollies, cones, jump packs" })
	R(gear, "HookRail", EQUIP.x1 - 0.32, -658.8, EQUIP.x1 - 0.2, -651.4, y + 6.2, y + 6.5, BENCHSTEEL)
	for i = 0, 4 do
		local z = -658.2 + i * 1.6
		R(gear, if i % 2 == 0 then "Strap" else "Chain", EQUIP.x1 - 0.42, z - 0.3, EQUIP.x1 - 0.3, z + 0.3, y + 3.0, y + 6.2, { color = if i % 2 == 0 then rgb(242, 194, 48) else rgb(90, 94, 98), finish = { material = Enum.Material.Fabric } })
	end
	for i = 0, 1 do -- wheel dollies stacked under the shelf on the west wall (south of the door)
		local z0 = -656.2 + i * 2.0
		R(gear, "WheelDolly", EQUIP.x0 + 0.4, z0, EQUIP.x0 + 2.2, z0 + 1.6, y, y + 0.9, { color = rgb(170, 30, 34), finish = Build.Finish.Metal })
		R(gear, "WheelDolly", EQUIP.x0 + 0.4, z0, EQUIP.x0 + 2.2, z0 + 1.6, y + 0.9, y + 1.8, { color = rgb(170, 30, 34), finish = Build.Finish.Metal })
	end
	for i = 0, 2 do EK.prop(gear, "AcademyCone", V(EQUIP.x1 - 1.4, y + i * 0.35, -651.9), V(0, 0, -1), nil, "tiny") end
	R(gear, "Shelf", EQUIP.x0 + 0.2, -656.4, EQUIP.x0 + 2.4, -651.6, y + 2.6, y + 2.8, BENCHSTEEL)
	for i = 0, 1 do R(gear, "JumpPack", EQUIP.x0 + 0.5, -655.6 + i * 1.6, EQUIP.x0 + 1.9, -654.6 + i * 1.6, y + 2.8, y + 3.9, YLIFT) end
	station(gear, "RecoveryKit", 1, "Recovery", { Does = "Loads a tow truck for a call-out" })
	panel(eq, 318, -656, 2.0, 1.0, S_DECK - 0.4) -- (a glow only: the lights' budget is spent)

	-- the paint booth: white panels inside, daylight panels along the ceiling, the grated floor, the
	-- control panel by the door, the spray gun and its pressure pot; its own light
	local bt = WB.model(bs, "PaintBooth", { Kind = "Down-draft paint booth", Closed = true })
	local BI = box(BOOTH.x0 + 0.2, BOOTH.x1 - 0.6, BOOTH.z0 + 0.2, BOOTH.z1 - 0.6)
	R(bt, "Floor", BI.x0, BI.z0, BI.x1, BI.z1, y, y + 0.02, EPOXY)
	R(bt, "Grate", BOOTH_DOOR - 1.2, BI.z0 + 2, BOOTH_DOOR + 1.2, BI.z1 - 2, y + 0.02, y + 0.04, GRATE)
	local holesN = { { BOOTH_DOOR - DOOR_W / 2, BOOTH_DOOR + DOOR_W / 2, 0, DOOR_TOP } }
	K.wall(bt, "Panel", true, BI.x0, BI.x1, BI.z0, BI.z0 + 0.08, y, 13, holesN, BOOTHW)
	K.wall(bt, "Panel", true, BI.x0, BI.x1, BI.z1 - 0.08, BI.z1, y, 13, holesN, BOOTHW)
	K.wall(bt, "Panel", false, BI.z0, BI.z1, BI.x0, BI.x0 + 0.08, y, 13, {}, BOOTHW)
	K.wall(bt, "Panel", false, BI.z0, BI.z1, BI.x1 - 0.08, BI.x1, y, 13, {}, BOOTHW)
	R(bt, "Ceiling", BI.x0, BI.z0, BI.x1, BI.z1, 13, 13.2, BOOTHW)
	for _, x in { BI.x0 + 1.2, BI.x1 - 1.2 } do panel(bt, x, (BI.z0 + BI.z1) / 2, 1.2, 20, 13, COOL) end
	for _, x in { BI.x0 + 0.08, BI.x1 - 0.08 } do -- the side lights in their frames (a glow only: the lights' budget is spent)
		local s = if x < BOOTH_DOOR then 1 else -1
		for _, z in { -670, -662, -654 } do
			R(bt, "SideLightFrame", x, z - 0.75, x + s * 0.1, z + 0.75, y + 2.35, y + 10.65, { color = rgb(200, 204, 208), finish = Build.Finish.Metal })
			R(bt, "SideLight", x + s * 0.1, z - 0.6, x + s * 0.16, z + 0.6, y + 2.5, y + 10.5, COOL)
		end
	end
	lamp(R(bt, "LightBox", BOOTH_DOOR - 0.6, -662.6, BOOTH_DOOR + 0.6, -661.4, 12.92, 13, COOL), Enum.NormalId.Bottom, 1.6, 22, rgb(236, 244, 255))
	local cp = R(bt, "ControlPanel", BI.x0 + 0.08, BI.z0 + 0.6, BI.x0 + 0.3, BI.z0 + 1.6, y + 4.0, y + 6.0, DARK)
	R(bt, "ControlScreen", BI.x0 + 0.3, BI.z0 + 0.8, BI.x0 + 0.32, BI.z0 + 1.4, y + 5.0, y + 5.6, { color = rgb(60, 160, 110), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	station(cp, "BoothControls", 1, "Paint")
	local gun = WB.model(bt, "SprayGun")
	R(gun, "Hook", BI.x1 - 0.3, -664.2, BI.x1 - 0.08, -664.0, y + 5.0, y + 5.3, STEEL)
	R(gun, "Gun", BI.x1 - 0.5, -664.4, BI.x1 - 0.3, -663.8, y + 4.2, y + 5.1, { color = rgb(196, 200, 204), finish = Build.Finish.Metal })
	WB.disc(gun, "PressurePot", V(BI.x1 - 0.8, 0, BI.z1 - 1.6), 0.55, y, y + 2.0, STEEL) -- (past the car's end)
	station(bt, "PaintBooth", 1, "Paint", { Does = "Painting and curing" })
end

function CR.interior()
	local m = section("Interior")
	reception(m)
	backRooms(m)
	shopFloor(m)
	backOfShop(m)
	print("[CollisionRecovery] Interior: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Lights: a flood pole in the yard's south-west corner, its head over the yard.
----------------------------------------------------------------------------------------------------
function CR.lights()
	local m = section("Lights")
	local f = WB.model(m, "FloodPole", { Lit = true })
	local x, z = YARD.x0 + 1.2, YARD.z1 - 1.2
	WB.disc(f, "Footing", V(x, 0, z), 0.6, Y - 0.05, Y + 1.2, KERB)
	WB.disc(f, "Pole", V(x, 0, z), 0.26, Y + 1.2, 22, POLE)
	WB.disc(f, "PoleCap", V(x, 0, z), 0.3, 22, 22.15, POLE)
	local arm = V(1, 0, -1).Unit
	local tip = V(x, 21.5, z) + arm * 3.4
	rod(f, "Arm", V(x, 21.5, z), tip, 0.22, POLE)
	R(f, "Head", tip.X - 0.85, tip.Z - 0.85, tip.X + 0.85, tip.Z + 0.85, 21.2, 21.6, POLE)
	local lens = R(f, "Lens", tip.X - 0.72, tip.Z - 0.72, tip.X + 0.72, tip.Z + 0.72, 21.14, 21.2, NEON)
	lens:AddTag("WestbridgeNightLight")
	lamp(lens, Enum.NormalId.Bottom, 1.4, 48)
	print("[CollisionRecovery] Lights: the yard's flood pole")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the monument sign at the frontage by the driveway, the accessible-parking sign, the yard's
-- signs on the gate.
----------------------------------------------------------------------------------------------------
local function postSign(parent, name, x, z, y, w, h, bottom, facing, look, rows)
	local m = WB.model(parent, name)
	WB.disc(m, "Post", V(x, 0, z), 0.1, y - 0.1, bottom + h - 0.1, POLE)
	local c = V(x, bottom + h / 2, z) + facing * 0.16
	local p = Build.part(m, "Panel", V(w, h, 0.08), CFrame.lookAt(c, c + facing), look)
	words(p, Enum.NormalId.Front, rows, 80, ROADF)
	return m, p
end

function CR.signs()
	local m = section("Signs")
	local BED_Y = 0.72
	-- the monument sign: a charcoal block base, a black cabinet lettered both ways along the street,
	-- a red band
	local ms = WB.model(m, "MonumentSign")
	local cx, cz = 329.6, -747.2
	R(ms, "Base", cx - 3.4, cz - 0.9, cx + 3.4, cz + 0.9, BED_Y - 0.1, 2.2, BLOCK)
	R(ms, "BaseCap", cx - 3.55, cz - 1.0, cx + 3.55, cz + 1.0, 2.2, 2.4, COPING)
	local cab = R(ms, "Cabinet", cx - 3.2, cz - 0.6, cx + 3.2, cz + 0.6, 2.4, 7.6, BLACK)
	R(ms, "RedBand", cx - 3.25, cz - 0.65, cx + 3.25, cz + 0.65, 2.4, 2.65, REDM) -- (corrections) at the foot, clear of the lettering
	for _, f in { "N", "S" } do
		local g = words(cab, FACE[f], {
			{ "MOTOR ROW", rgb(200, 204, 210), 0.08, 0.24 },
			{ "COLLISION", WHITE_T, 0.3, 0.52 },
			{ "& RECOVERY", WHITE_T, 0.54, 0.76 },
			{ "24-hour towing", LIGHT_T, 0.8, 0.94 },
		}, 30, BRAND)
		g.LightInfluence = 0 -- lit from within
	end
	station(ms, "MonumentSign", nil, "Signs")
	postSign(m, "AccessibleSign", 298.5, -746.4, BED_Y, 1.6, 2.2, BED_Y + 4.6, V(0, 0, 1), SIGNBLUE, {
		{ "ACCESSIBLE", WHITE_T, 0.1, 0.4 },
		{ "PARKING", WHITE_T, 0.42, 0.68 },
		{ "Van accessible", WHITE_T, 0.74, 0.92 },
	})
	-- on the gate's east post, facing the street: the yard's rules (clear of the tow trucks' path)
	local gs = R(m, "YardSign", FENCE_E - 1.1, GATE_Z - 0.36, FENCE_E + 0.7, GATE_Z - 0.3, 4.0, 6.6, { color = WHITE_T, finish = Build.Finish.Metal, collide = false })
	words(gs, FACE.N, {
		{ "RECOVERY YARD", rgb(170, 30, 30), 0.06, 0.32 },
		{ "Authorised vehicles only", BLACK_C, 0.42, 0.62 },
		{ "Keep the gate clear", GREY_T, 0.7, 0.88 },
	}, 60, BRAND)

	print("[CollisionRecovery] Signs: the monument sign, the accessible-parking sign, the yard's signs")
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles: the two flatbed tow trucks (the library's, white until the paint masks are uploaded) in
-- their spaces, nose to the lane; cars from the library in the yard and two bays (the builders make
-- no vehicles: a damaged look waits for the vehicle library).
----------------------------------------------------------------------------------------------------
local PLACED = {
	{ kind = "Flatbed tow truck", model = "FlatbedTowTruck", at = V((TOW[1].x0 + TOW[1].x1) / 2, Y, (TOW[1].z0 + TOW[1].z1) / 2), facing = V(0, 0, -1), role = "Tow truck 1" },
	{ kind = "Flatbed tow truck", model = "FlatbedTowTruck", at = V((TOW[2].x0 + TOW[2].x1) / 2, Y, (TOW[2].z0 + TOW[2].z1) / 2), facing = V(0, 0, -1), role = "Tow truck 2" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(YARD_STALLS[1] + 4.5, Y, (YARD_Z[1] + YARD_Z[2]) / 2), facing = V(0, 0, -1), role = "Awaiting repair" },
	{ kind = "SUV", model = "SUV", traffic = true, at = V(YARD_STALLS[3] + 4.5, Y, (YARD_Z[1] + YARD_Z[2]) / 2), facing = V(0, 0, -1), role = "Recovered" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(YARD_STALLS[4] + 4.5, Y, (YARD_Z[1] + YARD_Z[2]) / 2), facing = V(0, 0, -1), role = "Awaiting repair" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(YARD_STALLS[5] + 4.5, Y, (YARD_Z[1] + YARD_Z[2]) / 2), facing = V(0, 0, -1), role = "Awaiting repair" }, -- Level 13 details four cars
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(BAYS[1], SHOPY + 0.95, BAY_Z - 4 - 15.65 / 2), facing = V(0, 0, 1), role = "On the frame bench" }, -- its wheels on the deck, its sills just over the clamps
	{ kind = "SUV", model = "SUV", traffic = true, at = V(BAYS[3], SHOPY, BAY_Z - 4 - 15.87 / 2), facing = V(0, 0, 1), role = "In paint prep" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(BOOTH_DOOR, SHOPY, (BOOTH.z0 + BOOTH.z1) / 2 - 0.3), facing = V(0, 0, 1), role = "In the paint booth" },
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
		warn("[CollisionRecovery] missing the library's " .. s.model)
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

function CR.vehicles()
	local m = section("Vehicles")
	local placed, missing = 0, {}
	for _, s in PLACED do
		if placeVehicle(m, s) then placed += 1 else table.insert(missing, s.model) end
	end
	print(string.format("[CollisionRecovery] Vehicles: %d placed; missing: %s", placed, if #missing > 0 then table.concat(missing, ", ") else "none"))
	return m
end

----------------------------------------------------------------------------------------------------
-- The master asset library: copies of the pieces built from parts for the corrections (2026-12-18),
-- for every garage, shop, office and break room to come.
--   require(kit.CollisionRecovery).saveLibrary(game.ServerStorage.GrindLineAssets)
-- Each copy: its pivot at the base centre, moved to the origin, the facing it has on site kept (the
-- computers' users and the grab bar's room side toward +X or +Z as noted); `Source`, `LibraryKind`,
-- `About`, `Uses` and `FirstUsed` set.
----------------------------------------------------------------------------------------------------
local LIBRARY = {
	{ "BreakroomTable", { "Interior", "BackRooms", "StaffRoom", "BreakTable" }, "Furniture", "Break-room table for four on steel T-bases" },
	{ "DeskComputer", { "Interior", "Reception", "EstimatingDesk", "Computer" }, "Office", "Desk computer: screen on a stand, keyboard, mouse" },
	{ "DeskComputerDual", { "Interior", "BackRooms", "Office", "Desk", "Computer" }, "Office", "Desk computer, two screens on stands" },
	{ "GrabBar", { "Interior", "BackRooms", "Restroom", "GrabBar" }, "Washroom", "Accessible grab bar, 3.6 long (the wall at -Z)" },
	{ "PaintCan", { "Interior", "BackOfShop", "MixingRoom", "MixingBench", "TonerRack", "PaintCan" }, "Shop", "Gallon toner can under a mixing lid" },
	{ "PaintPail", { "Interior", "BackOfShop", "MixingRoom", "PaintPail" }, "Shop", "Five-gallon pail with its lid" },
	{ "TonerRack", { "Interior", "BackOfShop", "MixingRoom", "MixingBench", "TonerRack" }, "Shop", "Toner rack: three shelves of 21 cans" },
}

function CR.saveLibrary(lib)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
	local cr = mr and mr:FindFirstChild("CollisionRecovery")
	assert(cr and lib, "saveLibrary: build Collision & Recovery first, and pass the library folder")
	local saved = {}
	for _, e in LIBRARY do
		local src = cr
		for _, n in e[2] do src = src and src:FindFirstChild(n) end
		if src then
			local old = lib:FindFirstChild(e[1])
			if old then old:Destroy() end
			local c = src:Clone()
			c.Name = e[1]
			for _, d in { c, table.unpack(c:GetDescendants()) } do
				for _, a in { "Station", "StationNumber", "Area", "PlannedJobType" } do
					if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
				end
			end
			c:SetAttribute("Source", "MotorRowCollisionRecovery")
			c:SetAttribute("LibraryKind", e[3])
			c:SetAttribute("About", e[4])
			c:SetAttribute("Uses", "Garages, body shops, offices, break rooms")
			c:SetAttribute("FirstUsed", "Motor Row Collision & Recovery")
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
			c.Parent = lib
			table.insert(saved, e[1])
		else
			warn("[CollisionRecovery] library: missing " .. table.concat(e[2], "."))
		end
	end
	return saved
end

local SECTIONS = {
	Site = CR.site,
	Building = CR.building,
	Interior = CR.interior,
	Lights = CR.lights,
	Signs = CR.signs,
	Vehicles = CR.vehicles,
}

function CR.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[CollisionRecovery] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return CR
