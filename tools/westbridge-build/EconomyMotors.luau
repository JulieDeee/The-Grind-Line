--!nocheck
-- (Milestone 12.6) Economy Motors: Motor Row's sixth business (lot 1, x 285..361, z -597..-456,
-- on Gateway Drive). Construction approved 2026-12-18 (docs/world/MOTOR_ROW_PLAN.md, step 6, picture
-- 26): the cream sales pavilion with its orange fascia and canopy, the light ribbed-metal prep garage
-- with its navy band, the navy pylon by the driveway, orange and navy pennants over the lot. 13 cars
-- on show in two rows either side of one aisle (backed in, facing it); four customer spaces in front
-- of the pavilion (one accessible); the turning area at the east row's far end, kept clear.
-- Cars and SUVs only (Fits "Car, SUV" everywhere): pickups are sold at Commercial Motors.
-- The layout is tools/westbridge-plan/motor-row-plan.luau's EM, checked by motor-row-economy.luau.
--
-- Sections, in Workspace.Westbridge.MotorRow.EconomyMotors, run in this order (after CommercePark,
-- MotorRow Streets and TravelCenter Site, which trims the same sidewalk and bike lane):
--   Site      the driveway (Gateway Drive's north sidewalk carried across it level, the bike lane
--             dashed through it), the paving, the walk up the east edge, the porch and the accessible
--             kerb ramp, the markings (the display spaces, the customer spaces, the accessible
--             space's hatched aisle, the turning area), the frontage beds, the planted strip, the
--             hedge on Premier Automotive's side. It cuts Gateway's sidewalk and bike lane, their
--             sizes before kept in attributes: run it again after CommercePark or TravelCenter Site.
--   Building  the sales pavilion (stucco, the storefront, the orange fascia and canopy) and the prep
--             garage (ribbed metal, the navy band, two sectional doors, the side door).
--   Interior  the sales floor (the welcome desk, three sales desks, the waiting area), the finance
--             office, the manager's office (the keys), the accessible restroom, the staff room; the
--             garage's two bays (the two-post lift, the detailing bay) and what stands along the back.
--   Lot       the four flood poles (the master library's) and the two pennant lines between them.
--   Signs     the fascia's lettering, PREP & DETAIL, the pylon, the accessible space's sign.
--   Vehicles  cars from the master vehicle library (the builders make no vehicles): 13 on show, a
--             customer's, one on the lift.
-- EM.saveLibrary saves its new pieces (the two-post lift, the pennant line) to the master library.
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay or gameplay. Lights: at most 16, none casting shadows.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)
local VK = require(script.Parent.VehicleKit)

local EM = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the paving's top; the walks' top (and the pavilion's floor)
local SHOPY = 0.25 -- the garage's floor
local FLOOR = WALKY
local CEIL = 10.5 -- the pavilion's ceiling
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The layout (motor-row-plan.luau's EM; world studs, north is -z, Gateway Drive to the south)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LOT = box(285, 361, -597, -456)
local DRIVE = box(311, 331, -456, -451) -- 20 wide, two-way, in line with the aisle
local HEDGE = box(285, 287, -597, -456) -- the low hedge on Premier Automotive's side
local BED_W = box(287, 309, -459, -456) -- the frontage beds
local BED_E = box(333, 357, -459, -456) -- (to the walk: the check's bed and the strip's end)
local PYLON = V(307.6, 0, -457.5)
local AISLE = box(309, 333, -529, -456)
local COL_W, COL_E = box(287, 309, -529, -459), box(333, 355, -529, -459)
local SHOW_W = { -464, -474, -484, -494, -504, -514, -524 } -- the spaces' centres (10 x 22)
local SHOW_E = { -464, -474, -484, -494, -504, -514 }
local SHOW_FRONT = 1.5 -- a car's nose this far off the aisle's edge
local TURN = box(333, 355, -529, -519) -- the turning area, kept clear
local STRIP = box(355, 357, -529, -459) -- the planted strip along the walk
local WALK = box(357, 361, -597, -456) -- the walk from Gateway Drive (level with its sidewalk)
local APRON = box(287, 357, -551, -529)
local PREP_APRON = box(287, 316, -573, -551)
local CUST_X, ACCESS_X = { 316, 325, 334 }, 343 -- the customer spaces' west edges (9 wide)
local CUST_Z = { -569, -551 } -- (18 deep, nose to the porch)
local HATCH = box(352, 357, -569, -551) -- the accessible space's aisle
local HRAMP = box(353, 357, -569, -561.8) -- its kerb ramp up to the porch (0.6 in 7.2, 1 in 12)
local PORCH = box(325, 357, -573, -569)
local SIDEWALK = box(316, 325, -573, -569) -- the kerb walk from the porch to the gap
local SALES = box(325, 357, -597, -573) -- the sales pavilion (32 x 24)
local SALES_DOOR = { 346, 350 }
local GAP = box(319, 325, -597, -573) -- between the buildings
local GAP_WALK_Z = -581 -- the gap's walk south of here, its planting north
local PREP = box(287, 319, -597, -573) -- the prep garage (32 x 24)
local PREP_DOORS = { 295, 311 } -- the doors' centres
local DOOR_W = 10
local DOOR_TOP = SHOPY + 10
local PREP_BACK = -596.5 -- the bays' back wall (its inside face)
local BAYS = { { 287.5, 302.5 }, { 303.5, 318.5 } } -- each 15 wide, the block wall between them
local LIFT_POSTS = 5.2 -- the lift's posts 1.2 wide, 10.4 clear between them (dc +/- 5.2..6.4)
local LIFT_Z = { -588, -586.5 }
local RAISE = 5.2 -- the car on the lift, raised to working height (staff walk under it, below its arms)
local FITS = "Car, SUV"
local NOPICKUP = "No pickups, vans or trucks (the prep bays)"

----------------------------------------------------------------------------------------------------
-- Looks: cream, orange, navy, light metal (the approved concept)
----------------------------------------------------------------------------------------------------
local CREAM_C = rgb(245, 241, 232) -- #F5F1E8
local ORANGE_C = rgb(232, 118, 43) -- #E8762B
local NAVY_C = rgb(31, 58, 95) -- #1F3A5F
local METAL_C = rgb(201, 206, 211) -- #C9CED3
local WHITE_T = rgb(250, 250, 246)

local PAINTED = { material = Enum.Material.SmoothPlastic }
local STUCCO = { color = CREAM_C, finish = Build.Finish.Plaster }
local ORANGE = { color = ORANGE_C, finish = PAINTED }
local ORANGED = { color = ORANGE_C, finish = PAINTED, collide = false }
local NAVYP = { color = NAVY_C, finish = PAINTED }
local NAVYM = { color = NAVY_C, finish = Build.Finish.Metal }
local RIBBED = { color = METAL_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local BLOCK = { color = rgb(196, 196, 190), finish = { material = Enum.Material.Concrete } }
local ROOF = { color = rgb(150, 154, 158), finish = { material = Enum.Material.Concrete } }
local DOORW = { color = rgb(236, 238, 240), finish = Build.Finish.Metal }
local GROOVE = { color = rgb(190, 194, 198), finish = Build.Finish.Metal, collide = false }
local STEEL = { color = rgb(200, 204, 208), finish = Build.Finish.Metal }
local DARK = { color = rgb(48, 52, 58), finish = Build.Finish.Metal }
local CHAR = { color = rgb(47, 50, 54), finish = PAINTED }
local GLASS = { color = rgb(168, 198, 210), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.15 }
local DOORGLASS = { color = rgb(168, 198, 210), finish = Build.Finish.Glass, transparency = 0.45, reflectance = 0.15 }
local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local CONC = { color = rgb(170, 172, 170), finish = { material = Enum.Material.Concrete } }
local GRAVEL = { color = rgb(232, 230, 224), finish = { material = Enum.Material.Pebble } }
local EPOXY = { color = rgb(186, 192, 196), finish = PAINTED }
local PAINT = L.paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local YPAINT = { color = rgb(242, 194, 48), finish = PAINTED, collide = false, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 248, 236), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local GLOW = { color = rgb(226, 108, 36), finish = { material = Enum.Material.Neon }, collide = false } -- the pylon's panel
local DRAIN = { color = rgb(70, 74, 78), finish = { material = Enum.Material.DiamondPlate }, collide = false }
local LINING = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(238, 238, 234), finish = Build.Finish.Plaster }
local TILEF = { color = rgb(214, 210, 202), finish = { material = Enum.Material.Marble } }
local WTILE = { color = rgb(226, 228, 226), finish = { material = Enum.Material.Marble } }
local VINYL = { color = rgb(178, 172, 162), finish = PAINTED }
local CARPET = { color = rgb(92, 98, 110), finish = { material = Enum.Material.Fabric } }
local QUARTZ = { color = rgb(232, 232, 228), finish = { material = Enum.Material.Marble } }
local OAK = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local DOORS_L = { color = rgb(214, 218, 220), finish = Build.Finish.Metal }
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local RUBBER = { color = rgb(30, 30, 32), finish = { material = Enum.Material.Rubber } }
local HOSE = { color = rgb(36, 38, 42), finish = { material = Enum.Material.Rubber }, collide = false }
local YSTEEL = { color = rgb(236, 186, 30), finish = Build.Finish.Metal }
local CABLE = { color = rgb(60, 62, 66), finish = Build.Finish.Metal, collide = false, shadow = false }
local PENN = {
	{ color = ORANGE_C, finish = { material = Enum.Material.Fabric }, collide = false, shadow = false },
	{ color = NAVY_C, finish = { material = Enum.Material.Fabric }, collide = false, shadow = false },
}
local KRAFT = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local PRODUCT = { ORANGE_C, rgb(250, 250, 246), NAVY_C, rgb(242, 194, 48), rgb(70, 76, 82), rgb(120, 190, 220) }

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left, U = Enum.NormalId.Top }

----------------------------------------------------------------------------------------------------
-- Helpers (as the Auto Spa's)
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("EconomyMotors") or Build.model(mr, "EconomyMotors", {
		Business = "Economy Motors",
		Lot = 1,
		PlannedJobType = "CarSales", -- inert until a later milestone (never JobType)
		PlannedAddress = "Gateway Drive, Motor Row",
		Ownable = false,
		VehicleClasses = FITS,
		ServesPickups = false,
		PickupsSoldAt = "Commercial Motors",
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

-- A painted arrow on the paving at `at`, pointing along `dir`, `len` long.
local function arrow(parent, at, dir, len)
	local m = WB.model(parent, "Arrow")
	local d = V(dir.X, 0, dir.Z).Unit
	local s = V(-d.Z, 0, d.X)
	local tip = at + d * (len / 2)
	paint(m, at - d * (len / 2), tip - d * 1.6, 0.6)
	local y = V(0, Y + 0.015, 0)
	local base = V(tip.X, 0, tip.Z) - d * 1.8
	WB.triangle(m, "Head", V(tip.X, 0, tip.Z) + y, base + s * 1.1 + y, base - s * 1.1 + y, 0.03, PAINT)
	return m
end

-- Ornamental grass (the lighter look-alike) and the library's bedding, seeded.
local function grass(parent, r, x, z, y, s0, s1)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(s0 or 1.0, s1 or 1.3))
end
-- (`k` scales it down in a narrow bed, so it stays inside the kerb)
local function flower(parent, r, kind, x, z, y, k)
	return Scene.place(parent, kind, CFrame.new(x, y, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), (k or 1) * (if kind == "ParkAlyssum" then 1.6 else r:NextNumber(0.95, 1.1)))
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

-- A rod from a to b (not vertical), square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- A round tube from a to b (not vertical), diameter d.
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
local function libComputer(parent, kind, at, toward)
	return lib(parent, kind, at, V(toward.Z, 0, -toward.X), "tiny")
end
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

-- An invisible box (a space or a zone for the gameplay to come).
local function zone(parent, name, x0, z0, x1, z1, y0, h)
	local q = R(parent, name, x0, z0, x1, z1, y0, y0 + (h or 6), GHOST)
	q.CanQuery = false
	q.CanTouch = false
	return q
end

-- A sign board lettered on face `face`.
local function board(parent, name, x0, z0, x1, z1, y0, y1, face, rows, look, pps, font)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, look or NAVYP)
	words(s, FACE[face], rows, pps or 40, font or BRAND)
	return s
end

-- A working door (DoorService swings it: a Hinge and a Slab) in a wall along X at z = `at`
-- (alongX) or along Z at x = `at`, across a0..a1 (a0 < a1), hinged at a0 (or at a1: `hingeHigh`).
local function door(parent, alongX, a0, a1, at, y0, y1, look, name, hingeHigh)
	local d = Build.model(parent, name or "Door", { OpenAngle = 95 })
	d:AddTag("Door")
	local function bx(n, b0, b1, t0, t1, c0, c1, lk)
		if alongX then return R(d, n, b0, at + t0, b1, at + t1, c0, c1, lk) end
		return R(d, n, at + t0, b0, at + t1, b1, c0, c1, lk)
	end
	local h0, h1, s0, s1, l0, l1 = a0 + 0.03, a0 + 0.13, a0 + 0.08, a1 - 0.06, a1 - 0.9, a1 - 0.3
	if hingeHigh then h0, h1, s0, s1, l0, l1 = a1 - 0.13, a1 - 0.03, a0 + 0.06, a1 - 0.08, a0 + 0.3, a0 + 0.9 end
	local hinge = bx("Hinge", h0, h1, -0.05, 0.05, y0 + 0.05, y1 - 0.1, GHOST)
	local slab = bx("Slab", s0, s1, -0.08, 0.08, y0 + 0.05, y1 - 0.08, look)
	local parts = { slab }
	for _, s in { -1, 1 } do table.insert(parts, bx("Lever", l0, l1, s * 0.08, s * 0.2, y0 + 3.3, y0 + 3.45, STEEL)) end
	d.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	return d
end

-- A glowing panel (no light of its own) centred at (x, z), its underside at y.
local function panel(parent, x, z, w, d, y, look)
	return R(parent, "CeilingLight", x - w / 2, z - d / 2, x + w / 2, z + d / 2, y - 0.08, y, look or NEON)
end

-- A partition (0.25 thick) along X at z = c (alongX) or along Z at x = c, from a0 to a1.
local function partition(parent, alongX, a0, a1, c, holes, look, y0, top)
	K.wall(parent, "Partition", alongX, a0, a1, c - 0.125, c + 0.125, y0 or FLOOR, top or CEIL, holes or {}, look or LINING)
end

-- A counter: a dark kick, a body, a stone top (h high), standing on `y` (default the floor).
local function counter(parent, name, x0, z0, x1, z1, h, body, top, y)
	y = y or FLOOR
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, y, y + 0.4, CHAR)
	R(m, "Body", x0, z0, x1, z1, y + 0.4, y + h - 0.2, body or NAVYP)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, y + h - 0.2, y + h, top or QUARTZ)
	return m
end

-- A desk (the Travel Center's): a top on two panel ends, the ends across the shorter side.
local function desk(parent, x0, z0, x1, z1, h)
	local m = WB.model(parent, "Desk")
	R(m, "Top", x0, z0, x1, z1, FLOOR + h - 0.2, FLOOR + h, OAK)
	if (z1 - z0) > (x1 - x0) then
		for _, z in { z0 + 0.2, z1 - 0.4 } do R(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, FLOOR, FLOOR + h - 0.2, CHAR) end
	else
		for _, x in { x0 + 0.2, x1 - 0.4 } do R(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, FLOOR, FLOOR + h - 0.2, CHAR) end
	end
	return m
end

-- Open shelving (its length along X or Z) standing on y, n shelves of products.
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
			local lk = if (seed + i + j) % 3 == 0 then KRAFT else { color = PRODUCT[(seed + i * 2 + j) % #PRODUCT + 1], finish = PAINTED }
			if alongX then R(m, "Stock", s0, z0 + 0.15, s1, z1 - 0.15, sy + 0.1, sy + 0.1 + hh, lk) else R(m, "Stock", x0 + 0.15, s0, x1 - 0.15, s1, sy + 0.1, sy + 0.1 + hh, lk) end
		end
	end
	return m
end

local function chair(parent, x, z, dir, y)
	return lib(parent, "CateringConferenceChair", V(x, y or FLOOR, z), dir, "soft")
end

-- A window in an opening on face f: the glass set in, a navy frame, `bars` mullions.
local function window(parent, f, a0, a1, y0, y1, bars)
	K.onFace(parent, f, "Glass", a0, a1, y0, y1, -0.35, -0.25, GLASS)
	K.onFace(parent, f, "Frame", a0, a0 + 0.2, y0, y1, -0.45, -0.15, NAVYM)
	K.onFace(parent, f, "Frame", a1 - 0.2, a1, y0, y1, -0.45, -0.15, NAVYM)
	K.onFace(parent, f, "Frame", a0, a1, y1 - 0.2, y1, -0.45, -0.15, NAVYM)
	K.onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.2, -0.45, -0.15, NAVYM)
	for k = 1, bars or 0 do
		local a = a0 + (a1 - a0) * k / (bars + 1)
		K.onFace(parent, f, "Mullion", a - 0.08, a + 0.08, y0, y1, -0.4, -0.2, NAVYM)
	end
end

-- The white wheelchair symbol (Commerce Park's) at `c` on a blue ground, its top towards `up`.
local function wheelchair(parent, c, up, s, y)
	local right = V(-up.Z, 0, up.X)
	local function at(u, v) return c + up * (u * s) + right * (v * s) end
	WB.strip(parent, "Ground", c - up * (3.4 * s), c + up * (3.4 * s), 6.4 * s, y, y + 0.02, BLUE)
	WB.disc(parent, "Wheel", at(-0.9, -0.1), 1.75 * s, y, y + 0.04, PAINT)
	WB.disc(parent, "WheelHole", at(-0.9, -0.1), 1.3 * s, y, y + 0.06, BLUE)
	WB.disc(parent, "Head", at(2.6, -0.5), 0.5 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, y, y + 0.08, PAINT)
	WB.strip(parent, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, y, y + 0.08, PAINT)
end

-- A raised bed: a concrete kerb, mulch inside it (its top at BED_Y).
local BED_Y = 0.55
local function plantBed(parent, name, x0, z0, x1, z1)
	local m = WB.model(parent, name)
	R(m, "Kerb", x0, z0, x1, z1, 0, 0.5, KERB)
	R(m, "Mulch", x0 + 0.25, z0 + 0.25, x1 - 0.25, z1 - 0.25, 0.5, BED_Y, L.mulch)
	return m
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
-- Gateway Drive's north sidewalk (Commerce Park's, as the Travel Center left it, x 30..366) and its
-- westbound bike lane, cut at the driveway: the west pieces kept, the east pieces clones tagged
-- EconomyMotorsCut (removed again on a rerun); the bike lane dashed across the driveway (clones too).
local function cutGateway()
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	assert(cp and cp:FindFirstChild("Walks") and cp:FindFirstChild("Roads"), "Site: build CommercePark Roads and Walks first")
	for _, d in cp:GetDescendants() do
		if d:GetAttribute("EconomyMotorsCut") then d:Destroy() end
	end
	local function spans(p)
		local s, c = p:GetAttribute("EconomyMotorsSize") or p.Size, p:GetAttribute("EconomyMotorsPosition") or p.Position
		return s, c, c.X - s.X / 2 < DRIVE.x0 and c.X + s.X / 2 > DRIVE.x1
	end
	local function clone(p, x0, x1, z0, z1, c)
		local q = p:Clone()
		for _, a in { "EconomyMotorsSize", "EconomyMotorsPosition", "TravelCenterSize", "TravelCenterPosition" } do q:SetAttribute(a, nil) end
		q:SetAttribute("EconomyMotorsCut", true)
		q.Parent = p.Parent
		reshape(q, x0, x1, z0, z1, c)
		return q
	end
	local walk, lane
	for _, p in cp.Walks:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Sidewalk" then
			local _, c, across = spans(p)
			if math.abs(c.Z + 453.5) < 0.1 and across then walk = p end
		end
	end
	for _, p in cp.Roads:GetDescendants() do
		if p:IsA("BasePart") and p.Name == "BikeLane" then
			local _, c, across = spans(p)
			if math.abs(c.Z + 449) < 0.1 and across then lane = p end
		end
	end
	assert(walk, "Site: Gateway Drive's north sidewalk at lot 1 not found (run TravelCenter Site first)")
	assert(lane, "Site: Gateway Drive's westbound bike lane at lot 1 not found")
	local ws, wc = original(walk, "EconomyMotors")
	reshape(walk, wc.X - ws.X / 2, DRIVE.x0, -456, -451, wc)
	clone(walk, DRIVE.x1, wc.X + ws.X / 2, -456, -451, wc)
	local ls, lc = original(lane, "EconomyMotors")
	reshape(lane, lc.X - ls.X / 2, DRIVE.x0, -451, -447, lc)
	clone(lane, DRIVE.x1, lc.X + ls.X / 2, -451, -447, lc)
	for x = DRIVE.x0, DRIVE.x1 - 4, 8 do
		local q = clone(lane, x, x + 4, -451, -447, lc)
		q.Name = "BikeLaneDash"
	end
end

function EM.site()
	local m = section("Site")
	local r = Random.new(6101)

	-- 1. the driveway: Gateway's walk carried across it at sidewalk level (a level walk 3.5 wide, the
	-- ramps for the vehicles either side), the crossing marked; the bike lane dashed through it
	cutGateway()
	local dw = WB.model(m, "Driveway", { Crossing = "Gateway Drive sidewalk at Economy Motors", TwoWay = true })
	R(dw, "Sidewalk", DRIVE.x0, -456, DRIVE.x1, -452.5, 0, WALKY, L.walk)
	driveRamp(dw, DRIVE.x0, -452.5, DRIVE.x1, -451, "N")
	driveRamp(dw, DRIVE.x0, -459, DRIVE.x1, -456, "S")
	for x = DRIVE.x0 + 1, DRIVE.x1 - 2.5, 4 do R(dw, "Stripe", x, -455.7, x + 2, -452.8, WALKY, WALKY + 0.03, PAINT) end
	station(dw, "Crossing", 1, "Customers", { Leads = "Gateway Drive's sidewalk across the driveway" })

	-- 2. the paving: the aisle, the two rows, the apron, the customer spaces, the way into the
	-- garage (the accessible aisle's kerb ramp is a ramp, not paving)
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", AISLE.x0, AISLE.z0, AISLE.x1, -459, 0, Y, L.asphalt)
	R(pv, "Asphalt", AISLE.x0, -459, DRIVE.x0, -456, 0, Y, L.asphalt)
	R(pv, "Asphalt", DRIVE.x1, -459, AISLE.x1, -456, 0, Y, L.asphalt)
	R(pv, "Asphalt", COL_W.x0, COL_W.z0, COL_W.x1, COL_W.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", COL_E.x0, COL_E.z0, COL_E.x1, COL_E.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", APRON.x0, CUST_Z[1], HRAMP.x0, APRON.z1, 0, Y, L.asphalt) -- the apron and the customer spaces
	R(pv, "Asphalt", HRAMP.x0, HRAMP.z1, HATCH.x1, APRON.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", PREP_APRON.x0, PREP_APRON.z0, PREP_APRON.x1, CUST_Z[1], 0, Y, L.asphalt) -- to the garage's doors

	-- 3. walks: up the lot's east edge from Gateway's sidewalk (level with it) to the porch and on to
	-- the lot's far edge (for the walk from the Commons later); the porch; the kerb walk to the gap
	-- between the buildings and its walk to the garage's side door; the accessible space's kerb ramp
	local wk = WB.model(m, "Walks")
	station(R(wk, "Walk", WALK.x0, WALK.z0, WALK.x1, WALK.z1, 0, WALKY, L.walk), "Walk", 1, "Customers", { Leads = "Gateway Drive to the pavilion" })
	R(wk, "Porch", PORCH.x0, PORCH.z0, PORCH.x1, PORCH.z1, 0, WALKY, L.walk)
	R(wk, "KerbWalk", SIDEWALK.x0, SIDEWALK.z0, SIDEWALK.x1, SIDEWALK.z1, 0, WALKY, L.walk)
	R(wk, "GapWalk", GAP.x0, GAP_WALK_Z, GAP.x1, GAP.z1, 0, WALKY, L.walk)
	local rp = WB.model(wk, "KerbRamp", { Gradient = "1 in 12", Rise = 0.6, Run = 7.2 })
	R(rp, "RampBase", HRAMP.x0, HRAMP.z0, HRAMP.x1, HRAMP.z1, 0, Y, L.walk)
	ramp(rp, "Ramp", HRAMP.x0, HRAMP.z0, HRAMP.x1, HRAMP.z1, Y, WALKY, "N", L.walk)
	station(rp, "Ramp", 1, "Customers", { Gradient = "1 in 12", Leads = "The accessible space to the porch" })

	-- 4. markings: the display spaces (10 x 22), the turning area (hatched, KEEP CLEAR), the
	-- customer spaces and the accessible one (its blue hatched aisle, the symbol), the arrows
	local mk = WB.model(m, "Markings")
	for _, z in { -469, -479, -489, -499, -509, -519, -529 } do paint(mk, V(COL_W.x0 + 0.6, 0, z), V(COL_W.x1 - 0.2, 0, z), 0.4) end
	for _, z in { -469, -479, -489, -499, -509, -519 } do paint(mk, V(COL_E.x0 + 0.2, 0, z), V(COL_E.x1 - 0.6, 0, z), 0.4) end
	local ta = WB.model(mk, "TurningArea")
	local t0, t1 = box(TURN.x0 + 0.5, TURN.x1 - 0.5, TURN.z0 + 0.5, TURN.z1 - 0.5), nil
	paint(ta, V(t0.x0, 0, t0.z0), V(t0.x1, 0, t0.z0), 0.4, YPAINT)
	paint(ta, V(t0.x0, 0, t0.z1), V(t0.x1, 0, t0.z1), 0.4, YPAINT)
	paint(ta, V(t0.x0, 0, t0.z0), V(t0.x0, 0, t0.z1), 0.4, YPAINT)
	paint(ta, V(t0.x1, 0, t0.z0), V(t0.x1, 0, t0.z1), 0.4, YPAINT)
	t1 = box(t0.x0 + 0.6, t0.x1 - 0.6, t0.z0 + 0.6, t0.z1 - 0.6)
	for c = t1.x0 - t1.z1, t1.x1 - t1.z0, 2.8 do -- the hatching (x - z = c), clipped to the box
		local za, zb = math.max(t1.z0, t1.x0 - c), math.min(t1.z1, t1.x1 - c)
		if zb - za > 0.6 then paint(ta, V(za + c, 0, za), V(zb + c, 0, zb), 0.35, YPAINT) end
	end
	floorWords(ta, V(1, 0, 0), { { at = V((TURN.x0 + TURN.x1) / 2, 0, (TURN.z0 + TURN.z1) / 2), w = 8.5, h = 2.2, text = "KEEP CLEAR", colour = rgb(242, 194, 48) } })
	station(zone(ta, "Zone", TURN.x0, TURN.z0, TURN.x1, TURN.z1, Y), "TurningArea", 1, "Lot", { KeepClear = true, Note = "Never for parking or display" })
	local cs = WB.model(mk, "CustomerSpaces")
	for _, x in { CUST_X[1] + 0.2, CUST_X[2], CUST_X[3], ACCESS_X } do paint(cs, V(x, 0, CUST_Z[1] + 0.2), V(x, 0, CUST_Z[2] - 0.4), 0.4) end
	paint(cs, V(HATCH.x0 + 0.2, 0, CUST_Z[1] + 0.2), V(HATCH.x0 + 0.2, 0, CUST_Z[2] - 0.2), 0.4, BLUE)
	paint(cs, V(HATCH.x0 + 0.2, 0, CUST_Z[2] - 0.2), V(HATCH.x1 - 0.1, 0, CUST_Z[2] - 0.2), 0.4, BLUE)
	for z = CUST_Z[2] - 1.6, HRAMP.z1 + 0.6, -2.4 do paint(cs, V(HATCH.x0 + 0.5, 0, z), V(HATCH.x1 - 0.2, 0, z), 0.35, BLUE) end
	wheelchair(cs, V(ACCESS_X + 4.5, 0, -556.5), V(0, 0, -1), 0.55, Y + 0.01)
	arrow(mk, V(327, 0, -470), V(0, 0, -1), 9)
	arrow(mk, V(315, 0, -470), V(0, 0, 1), 9)
	arrow(mk, V(327, 0, -505), V(0, 0, -1), 9)
	arrow(mk, V(315, 0, -505), V(0, 0, 1), 9)

	-- 5. the spaces and zones the gameplay will use (invisible)
	local sp = WB.model(m, "Spaces")
	local n = 0
	for k, zc in SHOW_W do
		n += 1
		station(zone(sp, "DisplaySpace" .. n, COL_W.x0, zc - 5, COL_W.x1, zc + 5, Y), "DisplaySpace", n, "Lot", {
			Fits = FITS, FitNote = NOPICKUP, Row = "West", Faces = "The aisle (backed in)",
			DrivingTestCheck = if k == 1 then "Sedan backs in 0.7 from the bed" else nil,
		})
	end
	for _, zc in SHOW_E do
		n += 1
		station(zone(sp, "DisplaySpace" .. n, COL_E.x0, zc - 5, COL_E.x1, zc + 5, Y), "DisplaySpace", n, "Lot", { Fits = FITS, FitNote = NOPICKUP, Row = "East", Faces = "The aisle (backed in)" })
	end
	station(zone(sp, "TestDriveStart", AISLE.x0 + 0.5, -500, 320.5, -476, Y), "TestDriveStart", 1, "Lot", { Leaves = "Down the aisle onto Gateway Drive" })
	for k = 1, 4 do
		local x0 = if k <= #CUST_X then CUST_X[k] else ACCESS_X
		station(zone(sp, "CustomerSpace" .. k, x0, CUST_Z[1], x0 + 9, CUST_Z[2], Y), "CustomerSpace", k, "Customers", {
			Fits = FITS, FitNote = NOPICKUP, Accessible = k == 4, AccessAisle = if k == 4 then "5 wide, the kerb ramp at its end" else nil,
		})
	end

	-- 6. planting (the landscaping standard; low, so every car on show can be seen): the frontage
	-- beds of salvia, phlox and alyssum with the lighter grass; the planted strip along the walk; the
	-- low clipped hedge on Premier Automotive's side (lawn beside the garage); the gap's gravel bed
	local pl = WB.model(m, "Planting")
	for _, b in { { "FrontageBedWest", BED_W }, { "FrontageBedEast", BED_E } } do
		local bd = b[2]
		local bed = plantBed(pl, b[1], bd.x0, bd.z0, bd.x1, bd.z1)
		local i = 0
		-- (the landscaping standard: the clumps spaced, mulch between them, so the site's planting
		-- keeps to its budget; each flower clump is 4,000 triangles. Clear of the pylon's footing)
		for x = bd.x0 + 1.2, bd.x1 - 1.2, 4.4 do
			if math.abs(x - PYLON.X) > 2.4 or b[2] ~= BED_W then
				i += 1
				flower(bed, r, if i % 2 == 0 then "ParkSalvia" else "ParkPhlox", x + r:NextNumber(-0.2, 0.2), -457.75, BED_Y, if i % 2 == 0 then 0.82 else 1)
			end
		end
		for x = bd.x0 + 3.4, bd.x1 - 1.0, 4.4 do
			if math.abs(x - PYLON.X) > 1.6 or b[2] ~= BED_W then flower(bed, r, "ParkAlyssum", x, -456.95, BED_Y) end
		end
		for _, x in { bd.x0 + 0.8, bd.x1 - 0.8 } do
			if math.abs(x - PYLON.X) > 2.0 or b[2] ~= BED_W then grass(bed, r, x, -457.6, BED_Y, 0.75, 0.9) end
		end
	end
	local st = plantBed(pl, "PlantedStrip", STRIP.x0, STRIP.z0, STRIP.x1, -459)
	for z = STRIP.z0 + 1.4, -460.4, 3.5 do -- (the lighter grass, mulch between: within the budget)
		if math.abs(z + 482) > 1.6 and math.abs(z + 512) > 1.6 then -- (clear of the flood poles)
			grass(st, r, 356, z, BED_Y, 0.7, 0.85)
		end
	end
	local hd = WB.model(pl, "Hedge", { Kind = "Low clipped hedge" })
	R(hd, "Mulch", HEDGE.x0, -571, HEDGE.x1, HEDGE.z1, 0, 0.3, L.mulch)
	R(hd, "Lawn", HEDGE.x0, HEDGE.z0, HEDGE.x1, -571, 0, 0.1, L.lawn)
	for z = -569.8, HEDGE.z1 - 1.2, 2.2 do
		if math.abs(z + 482) > 1.4 and math.abs(z + 512) > 1.4 then
			Scene.place(hd, "Boxwood", CFrame.new(286, 0.3, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.95, 1.05))
		end
	end
	local gb = WB.model(pl, "GapBed")
	R(gb, "Kerb", GAP.x0, GAP.z0, GAP.x1, GAP_WALK_Z, 0, 0.6, KERB)
	R(gb, "Gravel", GAP.x0 + 0.3, GAP.z0 + 0.3, GAP.x1 - 0.3, GAP_WALK_Z - 0.3, 0.6, 0.65, GRAVEL)
	for _, z in { -594.6, -589.4, -584.4 } do grass(gb, r, 322, z, 0.65, 0.8, 0.95) end

	print("[EconomyMotors] Site: the driveway, the paving, the walks and ramp, the markings, the spaces, the planting")
	return m
end

----------------------------------------------------------------------------------------------------
-- Building: the sales pavilion (cream stucco to 11, the orange fascia 11 to 15.5 projecting 0.8, the
-- storefront, the orange canopy over the doors) and the prep garage (light ribbed metal to 16.6, the
-- navy band at its top, two 10 x 10 sectional doors, the side door into the gap).
----------------------------------------------------------------------------------------------------
local PS = { runsX = true, t = SALES.z1, out = 1 } -- the pavilion's south front (the lot)
local PN = { runsX = true, t = SALES.z0, out = -1 }
local PE = { runsX = false, t = SALES.x1, out = 1 } -- its east (the walk)
local PW = { runsX = false, t = SALES.x0, out = -1 }
local GS = { runsX = true, t = PREP.z1, out = 1 } -- the garage's front
local GN = { runsX = true, t = PREP.z0, out = -1 }
local GE = { runsX = false, t = PREP.x1, out = 1 }
local GW = { runsX = false, t = PREP.x0, out = -1 }
local P_TOP, FASCIA = 15.5, { 11, 15.5 }
local G_TOP, BAND = 16.6, { 15.2, 16.6 }
local STORE = { { 326.5, 345.6 }, { 350.4, 355.5 } } -- the storefront's glazing either side of the doors
local SIDE_DOOR = { -578.4, -575 } -- the garage's side door (z, on its east wall)

-- A sectional door (white, four sections, the top one glazed) in bay k of the garage: shut, in the
-- opening; open, its sections up on the tracks under the roof. The tracks are high-lift (they run up
-- the wall to OPEN_Y before turning back), so the open door clears a car raised on bay 1's lift.
local function sectionalDoor(parent, k, open)
	local dc = PREP_DOORS[k]
	local a0, a1 = dc - DOOR_W / 2, dc + DOOR_W / 2
	local d = WB.model(parent, "BayDoor", { Bay = k, Open = open, Width = DOOR_W, Height = DOOR_TOP - SHOPY, Kind = "Sectional, glazed" })
	local zi = PREP.z1 - 0.5 -- the wall's inside face
	local OPEN_Y = DOOR_TOP + 2.2
	for _, x in { a0 - 0.22, a1 + 0.02 } do
		R(d, "Track", x, zi, x + 0.2, zi - 0.25, SHOPY, OPEN_Y, DARK)
		R(d, "Track", x, zi, x + 0.2, zi - 11.2, OPEN_Y, OPEN_Y + 0.2, DARK)
	end
	R(d, "Operator", dc - 0.6, zi - 11.2, dc + 0.6, zi - 12.6, OPEN_Y - 0.1, OPEN_Y + 0.5, DARK)
	local SEC = { SHOPY, 2.75, 5.25, 7.75, DOOR_TOP } -- the sections' joints
	if open then
		local y = OPEN_Y
		local function at(h) return zi - 0.4 - (h - SHOPY) end -- (the bottom section ends nearest the opening)
		R(d, "Sections", a0 + 0.25, at(SHOPY), a1 - 0.25, at(DOOR_TOP), y - 0.15, y, DOORW)
		for jj = 2, 4 do R(d, "Joint", a0 + 0.25, at(SEC[jj]) - 0.04, a1 - 0.25, at(SEC[jj]) + 0.04, y - 0.17, y - 0.15, GROOVE) end
		for jj = 0, 3 do
			local w0 = a0 + 0.45 + jj * 2.35
			R(d, "Glazing", w0, at(8.1), w0 + 2.0, at(9.7), y - 0.17, y - 0.15, GLASS)
		end
		R(d, "BottomBar", a0 + 0.25, at(SHOPY), a1 - 0.25, at(SHOPY) - 0.15, y - 0.3, y, DARK)
	else
		K.onFace(d, GS, "Sections", a0, a1, SHOPY, DOOR_TOP, -0.35, -0.2, DOORW)
		for jj = 2, 4 do K.onFace(d, GS, "Joint", a0, a1, SEC[jj] - 0.04, SEC[jj] + 0.04, -0.2, -0.18, GROOVE) end
		for jj = 0, 3 do
			local w0 = a0 + 0.45 + jj * 2.35
			K.onFace(d, GS, "Glazing", w0, w0 + 2.0, 8.1, 9.7, -0.2, -0.17, GLASS)
		end
		K.onFace(d, GS, "Handle", dc - 0.6, dc + 0.6, 1.0, 1.2, -0.17, -0.05, STEEL)
	end
	for _, g in { { a0 - 0.3, a0 }, { a1, a1 + 0.3 } } do K.onFace(d, GS, "JambStripe", g[1], g[2], 0, 3.0, 0, 0.04, YSTEEL) end
	return d
end

function EM.building()
	local m = section("Building")

	-- the sales pavilion
	local pv = WB.model(m, "Pavilion", { Height = P_TOP })
	local HOLES = {
		S = { { STORE[1][1], STORE[1][2], FLOOR, 10 }, { SALES_DOOR[1], SALES_DOOR[2], 0, 9.2 }, { STORE[2][1], STORE[2][2], FLOOR, 10 } },
		N = { { 330.4, 333.4, 5.0, 8.8 } }, -- the staff room's window (over the fridge, clear of the lockers)
		E = { { -595.4, -590.6, 3.4, 9.0 }, { -586.0, -577.0, 2.2, 9.6 } }, -- the manager's; the waiting area's
	}
	K.wall(pv, "Wall", true, SALES.x0, SALES.x1, SALES.z1 - 0.6, SALES.z1, 0, P_TOP, HOLES.S, STUCCO)
	K.wall(pv, "Wall", true, SALES.x0, SALES.x1, SALES.z0, SALES.z0 + 0.6, 0, P_TOP, HOLES.N, STUCCO)
	K.wall(pv, "Wall", false, SALES.z0 + 0.6, SALES.z1 - 0.6, SALES.x0, SALES.x0 + 0.6, 0, P_TOP, {}, STUCCO)
	K.wall(pv, "Wall", false, SALES.z0 + 0.6, SALES.z1 - 0.6, SALES.x1 - 0.6, SALES.x1, 0, P_TOP, HOLES.E, STUCCO)
	R(pv, "Slab", SALES.x0 + 0.6, SALES.z0 + 0.6, SALES.x1 - 0.6, SALES.z1 - 0.6, 0, FLOOR - 0.05, KERB)
	R(pv, "Roof", SALES.x0, SALES.z0, SALES.x1, SALES.z1, P_TOP - 0.9, P_TOP - 0.5, ROOF)
	-- the orange fascia all round (0.8 proud), its cream coping
	local fa = WB.model(pv, "Fascia")
	local south = K.onFace(fa, PS, "Fascia", SALES.x0 - 0.8, SALES.x1 + 0.8, FASCIA[1], FASCIA[2], 0, 0.8, ORANGE)
	south:SetAttribute("Lettered", true)
	K.onFace(fa, PN, "Fascia", SALES.x0 - 0.8, SALES.x1 + 0.8, FASCIA[1], FASCIA[2], 0, 0.8, ORANGE)
	local east = K.onFace(fa, PE, "Fascia", SALES.z0, SALES.z1, FASCIA[1], FASCIA[2], 0, 0.8, ORANGE)
	east:SetAttribute("Lettered", true)
	K.onFace(fa, PW, "Fascia", SALES.z0, SALES.z1, FASCIA[1], FASCIA[2], 0, 0.8, ORANGE)
	R(fa, "Coping", SALES.x0 - 0.9, SALES.z0 - 0.9, SALES.x1 + 0.9, SALES.z0 + 0.6, FASCIA[2], FASCIA[2] + 0.2, KERB)
	R(fa, "Coping", SALES.x0 - 0.9, SALES.z1 - 0.6, SALES.x1 + 0.9, SALES.z1 + 0.9, FASCIA[2], FASCIA[2] + 0.2, KERB)
	R(fa, "Coping", SALES.x0 - 0.9, SALES.z0 + 0.6, SALES.x0 + 0.6, SALES.z1 - 0.6, FASCIA[2], FASCIA[2] + 0.2, KERB)
	R(fa, "Coping", SALES.x1 - 0.6, SALES.z0 + 0.6, SALES.x1 + 0.9, SALES.z1 - 0.6, FASCIA[2], FASCIA[2] + 0.2, KERB)
	-- the storefront (navy frames), the glazed doors (a pair, onto the porch), the side windows
	local sf = WB.model(pv, "Storefront")
	window(sf, PS, STORE[1][1], STORE[1][2], FLOOR, 10, 4)
	window(sf, PS, STORE[2][1], STORE[2][2], FLOOR, 10, 1)
	R(sf, "Threshold", SALES_DOOR[1], SALES.z1 - 0.6, SALES_DOOR[2], SALES.z1, 0, FLOOR, KERB)
	local mid = (SALES_DOOR[1] + SALES_DOOR[2]) / 2
	-- (both leaves swing out to the street: QA, 2026-12-28)
	door(sf, true, SALES_DOOR[1], mid, SALES.z1 - 0.3, FLOOR, 9.0, DOORGLASS, "EntranceDoor"):SetAttribute("OpenAngle", -95)
	door(sf, true, mid, SALES_DOOR[2], SALES.z1 - 0.3, FLOOR, 9.0, DOORGLASS, "EntranceDoor", true)
	-- (Level 13) the jobs' way in: the guide leads to this door before the floor inside
	WB.workEntrance(sf, V(mid, FLOOR, SALES.z1 - 0.5), V(0, 0, 1), "Economy Motors", "front doors")
	K.onFace(sf, PS, "DoorFrame", SALES_DOOR[1], SALES_DOOR[1] + 0.15, FLOOR, 9.2, -0.6, 0.05, NAVYM)
	K.onFace(sf, PS, "DoorFrame", SALES_DOOR[2] - 0.15, SALES_DOOR[2], FLOOR, 9.2, -0.6, 0.05, NAVYM)
	K.onFace(sf, PS, "DoorFrame", SALES_DOOR[1], SALES_DOOR[2], 9.0, 9.2, -0.6, 0.05, NAVYM)
	window(sf, PE, HOLES.E[1][1], HOLES.E[1][2], HOLES.E[1][3], HOLES.E[1][4], 1)
	window(sf, PE, HOLES.E[2][1], HOLES.E[2][2], HOLES.E[2][3], HOLES.E[2][4], 2)
	window(sf, PN, HOLES.N[1][1], HOLES.N[1][2], HOLES.N[1][3], HOLES.N[1][4], 0)
	-- the orange canopy over the doors (tie rods to the wall), its downlight
	local cn = WB.model(pv, "Canopy", { Covers = "The pavilion's doors" })
	R(cn, "Canopy", 342.5, SALES.z1, 353.5, PORCH.z1 - 0.6, 9.7, 10.5, ORANGE)
	R(cn, "Soffit", 342.6, SALES.z1, 353.4, PORCH.z1 - 0.7, 9.65, 9.7, { color = WHITE_T, finish = PAINTED })
	for _, x in { 343.4, 352.6 } do rod(cn, "TieRod", V(x, 10.4, PORCH.z1 - 0.9), V(x, 13.6, SALES.z1 + 0.05), 0.12, STEEL) end
	local lens = R(cn, "Downlight", mid - 0.6, -571.9, mid + 0.6, -570.7, 9.6, 9.65, NEON)
	lens:AddTag("WestbridgeNightLight")
	lamp(lens, Enum.NormalId.Bottom, 1.0, 18)

	-- the prep garage
	local gr = WB.model(m, "PrepGarage", { Height = G_TOP })
	local GHOLES = {}
	for _, dc in PREP_DOORS do table.insert(GHOLES, { dc - DOOR_W / 2, dc + DOOR_W / 2, 0, DOOR_TOP }) end
	K.wall(gr, "Cladding", true, PREP.x0, PREP.x1, PREP.z1 - 0.5, PREP.z1, 0, G_TOP, GHOLES, RIBBED)
	K.wall(gr, "Cladding", true, PREP.x0, PREP.x1, PREP.z0, PREP.z0 + 0.5, 0, G_TOP, {}, RIBBED)
	K.wall(gr, "Cladding", false, PREP.z0 + 0.5, PREP.z1 - 0.5, PREP.x0, PREP.x0 + 0.5, 0, G_TOP, {}, RIBBED)
	K.wall(gr, "Cladding", false, PREP.z0 + 0.5, PREP.z1 - 0.5, PREP.x1 - 0.5, PREP.x1, 0, G_TOP, { { SIDE_DOOR[1], SIDE_DOOR[2], 0, 8.8 } }, RIBBED)
	R(gr, "Roof", PREP.x0 + 0.5, PREP.z0 + 0.5, PREP.x1 - 0.5, PREP.z1 - 0.5, G_TOP - 0.8, G_TOP - 0.4, ROOF)
	local bd = WB.model(gr, "NavyBand")
	K.onFace(bd, GS, "Band", PREP.x0 - 0.15, PREP.x1 + 0.15, BAND[1], BAND[2], 0, 0.15, NAVYM)
	K.onFace(bd, GN, "Band", PREP.x0 - 0.15, PREP.x1 + 0.15, BAND[1], BAND[2], 0, 0.15, NAVYM)
	K.onFace(bd, GE, "Band", PREP.z0, PREP.z1, BAND[1], BAND[2], 0, 0.15, NAVYM)
	K.onFace(bd, GW, "Band", PREP.z0, PREP.z1, BAND[1], BAND[2], 0, 0.15, NAVYM)
	R(bd, "Coping", PREP.x0 - 0.2, PREP.z0 - 0.2, PREP.x1 + 0.2, PREP.z1 + 0.2, G_TOP, G_TOP + 0.15, STEEL)
	-- the doors (bay 1 open, its lift in use; bay 2 shut), their sills; the side door into the gap
	local dr = WB.model(gr, "BayDoors")
	for k, dc in PREP_DOORS do
		station(sectionalDoor(dr, k, k == 1), "BayDoor", k, "PrepGarage", { Fits = FITS, FitNote = NOPICKUP })
		R(dr, "DoorSill", dc - DOOR_W / 2, PREP.z1 - 0.5, dc + DOOR_W / 2, PREP.z1, 0, SHOPY, CONC)
	end
	R(gr, "Threshold", PREP.x1 - 0.5, SIDE_DOOR[1], PREP.x1, SIDE_DOOR[2], 0, WALKY, KERB)
	R(gr, "Step", PREP.x1 - 1.4, SIDE_DOOR[1], PREP.x1 - 0.5, SIDE_DOOR[2], SHOPY, 0.55, KERB)
	door(gr, false, SIDE_DOOR[1], SIDE_DOOR[2], PREP.x1 - 0.25, WALKY, 8.8, DOORS_L, "SideDoor")
	-- the light over the doors (a wall pack between them)
	local wp = WB.model(gr, "WallPack")
	local wx = (PREP_DOORS[1] + PREP_DOORS[2]) / 2
	R(wp, "Housing", wx - 0.7, PREP.z1, wx + 0.7, PREP.z1 + 0.5, 11.6, 12.4, CHAR)
	local wl = R(wp, "Lens", wx - 0.55, PREP.z1 + 0.05, wx + 0.55, PREP.z1 + 0.45, 11.55, 11.6, NEON)
	wl:AddTag("WestbridgeNightLight")
	lamp(wl, Enum.NormalId.Bottom, 1.0, 26)

	print("[EconomyMotors] Building: the sales pavilion, the canopy, the prep garage")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
local PI = box(SALES.x0 + 0.6, SALES.x1 - 0.6, SALES.z0 + 0.6, SALES.z1 - 0.6) -- inside the pavilion
local BACK_Z = -588 -- the back rooms' wall
local ROOMS_X = { 334, 341, 349 } -- staff | restroom | finance | manager
local DESKS = { 329, 335, 341 } -- the sales desks' centres (x), at z -583..-581

local function pavilion(m)
	local pv = WB.model(m, "Pavilion")
	R(pv, "Ceiling", PI.x0, PI.z0, PI.x1, PI.z1, CEIL, CEIL + 0.2, CEILING)
	partition(pv, true, PI.x0, PI.x1, BACK_Z, {
		{ 326.2, 329.6, FLOOR, 8.6 }, -- the staff room's door
		{ 334.6, 338.0, FLOOR, 8.6 }, -- the restroom's
		{ 341.6, 344.6, 3.2, 8.4 }, -- the finance office's window
		{ 345.2, 348.6, FLOOR, 8.6 }, -- its door
		{ 349.6, 353.0, FLOOR, 8.6 }, -- the manager's
	})
	for _, x in ROOMS_X do partition(pv, false, PI.z0, BACK_Z - 0.125, x, {}) end
	R(pv, "OfficeGlass", 341.6, BACK_Z - 0.04, 344.6, BACK_Z + 0.04, 3.2, 8.4, GLASS)

	-- the sales floor: the welcome desk by the doors, three sales desks (a computer and two chairs
	-- each), the waiting area with coffee by the east window
	local sf = WB.model(pv, "SalesFloor")
	R(sf, "Floor", PI.x0, BACK_Z + 0.125, PI.x1, PI.z1, FLOOR - 0.05, FLOOR, TILEF)
	-- (short enough to leave a wheelchair's way, 3.7 wide, past its east end to the waiting area)
	local wd = counter(sf, "WelcomeDesk", 347.0, -579.4, 349.4, -577.4, 3.6, NAVYP)
	counter(wd, "LowCounter", 345.4, -579.4, 347.0, -577.4, 2.8, ORANGE) -- (for wheelchair users)
	libComputer(wd, "DeskComputer", V(348.5, FLOOR + 3.6, -578.9), V(0, 0, -1))
	chair(sf, 348.2, -580.9, V(0, 0, 1))
	station(wd, "WelcomeDesk", 1, "SalesFloor", { Does = "Greets customers, books test drives" })
	for i, x in DESKS do
		local d = desk(sf, x - 2, -583, x + 2, -581, 3.0)
		libComputer(d, "DeskComputer", V(x + 0.9, FLOOR + 3.0, -582.4), V(0, 0, -1))
		chair(sf, x, -584.3, V(0, 0, 1))
		chair(sf, x - 0.95, -579.6, V(0, 0, -1))
		chair(sf, x + 0.95, -579.6, V(0, 0, -1))
		station(d, "SalesDesk", i, "SalesFloor")
	end
	local wa = WB.model(sf, "WaitingArea")
	for _, z in { -578.6, -581.6, -584.6 } do lib(wa, "Armchair", V(354.7, FLOOR, z), V(-1, 0, 0), "solid") end
	local cf = counter(wa, "CoffeeStation", 353.6, BACK_Z + 0.2, PI.x1 - 0.1, BACK_Z + 1.7, 3.1, { color = WHITE_T, finish = PAINTED })
	lib(cf, "TCCoffeeBrewer", V(355.0, FLOOR + 3.1, BACK_Z + 0.95), V(0, 0, 1), "tiny", 0.75)
	station(wa, "WaitingArea", 1, "SalesFloor", { Views = "The cars on show" })
	for _, q in { { 326.6, -574.6 }, { 355.6, -574.6 } } do lib(sf, "HousePlant", V(q[1], FLOOR, q[2]), V(0, 0, -1), "soft") end
	board(sf, "RestroomSign", 334.6, BACK_Z + 0.125, 338.0, BACK_Z + 0.2, FLOOR + 8.1, FLOOR + 9.1, "S", { { "RESTROOM", WHITE_T, 0.15, 0.85 } }, NAVYP, 60)
	for _, x in { 330.5, 341, 351.5 } do
		lamp(panel(sf, x, -581, 2.4, 1.2, CEIL), nil, 0.9, 22)
		panel(sf, x, -576.2, 2.4, 1.2, CEIL)
		panel(sf, x, -585.8, 2.4, 1.2, CEIL)
	end

	-- the finance office (a sale is signed and paid here): the desk, its computer and card terminal,
	-- the customers' two chairs, a filing cabinet
	local fo = WB.model(pv, "FinanceOffice")
	R(fo, "Floor", ROOMS_X[2] + 0.125, PI.z0, ROOMS_X[3] - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, CARPET)
	-- (the desk 3.6 long, so its member of staff walks round its west end to the chair)
	local fd = desk(fo, 343.4, -594.0, 347.0, -592.0, 3.0)
	libComputer(fd, "DeskComputer", V(346.0, FLOOR + 3.0, -593.4), V(0, 0, -1))
	lib(fd, "TCPosTerminal", V(344.2, FLOOR + 3.0, -592.5), V(0, 0, 1), "tiny")
	chair(fo, 345.2, -595.2, V(0, 0, 1))
	chair(fo, 344.25, -590.6, V(0, 0, -1))
	chair(fo, 346.15, -590.6, V(0, 0, -1))
	R(fo, "FilingCabinet", ROOMS_X[3] - 1.7, PI.z0 + 0.1, ROOMS_X[3] - 0.2, PI.z0 + 1.6, FLOOR, FLOOR + 4.2, DARK)
	door(fo, true, 345.2, 348.6, BACK_Z, FLOOR, 8.6, OAK, "Door", true)
	lamp(panel(fo, 345, -592.3, 2.0, 1.2, CEIL), nil, 0.7, 14)
	station(fo, "FinanceOffice", 1, "Offices", { Does = "Sales signed and paid" })

	-- the sales manager's office: the desk, a visitor's chair, the key cabinet by the door
	local mo = WB.model(pv, "ManagerOffice")
	R(mo, "Floor", ROOMS_X[3] + 0.125, PI.z0, PI.x1, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, CARPET)
	-- (the desk 3.6 long, its west end clear for the way round to the chair)
	local md = desk(mo, 351.4, -594.0, 355.0, -592.0, 3.0)
	libComputer(md, "DeskComputerDual", V(353.2, FLOOR + 3.0, -593.5), V(0, 0, -1))
	chair(mo, 353.2, -595.2, V(0, 0, 1))
	chair(mo, 353.2, -590.6, V(0, 0, -1))
	local kc = WB.model(mo, "KeyCabinet")
	R(kc, "Cabinet", 353.6, BACK_Z - 0.45, 355.8, BACK_Z - 0.125, FLOOR + 3.6, FLOOR + 6.4, OAK)
	R(kc, "Glass", 353.75, BACK_Z - 0.5, 355.65, BACK_Z - 0.45, FLOOR + 3.75, FLOOR + 6.25, GLASS)
	for row = 0, 1 do
		for col = 0, 3 do
			local x = 354.0 + col * 0.45
			R(kc, "KeyTag", x, BACK_Z - 0.44, x + 0.18, BACK_Z - 0.4, FLOOR + 4.3 + row * 1.0, FLOOR + 4.75 + row * 1.0, { color = PRODUCT[(row * 4 + col) % #PRODUCT + 1], finish = PAINTED, collide = false, shadow = false })
		end
	end
	station(kc, "Keys", 1, "Offices", { Holds = "The cars' keys" })
	door(mo, true, 349.6, 353.0, BACK_Z, FLOOR, 8.6, OAK, "Door")
	lamp(panel(mo, 352.7, -592.3, 2.0, 1.2, CEIL), nil, 0.7, 14)
	station(mo, "SalesManager", 1, "Offices")

	-- the restroom (one, accessible): the toilet in the far corner, the grab bars on the side and back
	-- walls, the vanity and mirror on the other side wall
	local rr = WB.model(pv, "Restroom")
	R(rr, "Floor", ROOMS_X[1] + 0.125, PI.z0, ROOMS_X[2] - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, WTILE)
	door(rr, true, 334.6, 338.0, BACK_Z, FLOOR, 8.6, OAK, "Door")
	local wx = ROOMS_X[2] - 0.125
	lib(rr, "SawyerToilet", V(wx - 1.25, FLOOR, PI.z0 + 1.475), V(0, 0, 1), "solid")
	libGrabBar(rr, V(wx - 0.05, FLOOR + 2.9, PI.z0 + 1.0), V(wx - 0.05, FLOOR + 2.9, PI.z0 + 4.6), V(-1, 0, 0))
	libGrabBar(rr, V(wx - 4.0, FLOOR + 3.5, PI.z0), V(wx - 0.4, FLOOR + 3.5, PI.z0), V(0, 0, 1))
	lib(rr, "SawyerVanity", V(ROOMS_X[1] + 0.125 + 1.125, FLOOR, -593.2), V(1, 0, 0), "solid")
	R(rr, "Mirror", ROOMS_X[1] + 0.125, -594.4, ROOMS_X[1] + 0.185, -592.0, FLOOR + 4.2, FLOOR + 7.2, MIRROR)
	lamp(panel(rr, 337.5, -592.3, 2.0, 1.2, CEIL), nil, 0.7, 14)
	station(rr, "Restroom", 1, "Restroom", { Accessible = true })

	-- the staff room: lockers, a fridge, a counter with a sink, the break-room table and its chairs
	local sr = WB.model(pv, "StaffRoom")
	R(sr, "Floor", PI.x0, PI.z0, ROOMS_X[1] - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, VINYL)
	for i = 0, 2 do
		local x0 = PI.x0 + 0.2 + i * 1.45
		R(sr, "Locker", x0, PI.z0 + 0.05, x0 + 1.4, PI.z0 + 1.75, FLOOR, FLOOR + 7, NAVYM)
		R(sr, "LockerVent", x0 + 0.4, PI.z0 + 1.75, x0 + 1.0, PI.z0 + 1.78, FLOOR + 5.6, FLOOR + 6.4, CHAR)
	end
	lib(sr, "CateringMiniFridge", V(332.9, FLOOR, -595.4), V(0, 0, 1), "solid")
	-- (the counter between the lockers and the fridge, under the window; the table off the west
	-- wall: a way round it from the door to the lockers, the counter and the fridge)
	counter(sr, "Counter", 330.3, PI.z0 + 0.1, 331.9, PI.z0 + 1.6, 3.1, { color = WHITE_T, finish = PAINTED })
	R(sr, "Sink", 330.6, PI.z0 + 0.4, 331.6, PI.z0 + 1.3, FLOOR + 3.0, FLOOR + 3.12, STEEL)
	lib(sr, "BreakroomTable", V(330.8, FLOOR, -591.0), V(0, 0, 1), "solid")
	for _, q in { { 329.8, -593.4, 1 }, { 331.8, -593.4, 1 }, { 330.8, -589.1, -1 } } do lib(sr, "EventBanquetChair", V(q[1], FLOOR, q[2]), V(0, 0, q[3]), "soft") end
	door(sr, true, 326.2, 329.6, BACK_Z, FLOOR, 8.6, OAK, "Door")
	lamp(panel(sr, 329.8, -592.3, 2.0, 1.2, CEIL), nil, 0.7, 14)
	station(sr, "StaffRoom", 1, "StaffRoom")
end

-- The two-post lift in bay 1 (built from parts; saved to the library): the posts 10.4 clear apart,
-- their base plates, the overhead beam, the carriages on the posts' fronts, four arms swung under
-- the car with their pads, the control box; raised RAISE.
local function twoPostLift(parent, dc, carZ, carLen)
	local m = WB.model(parent, "TwoPostLift", { Kind = "Two-post lift", ClearBetweenPosts = 2 * LIFT_POSTS, Fits = FITS, Raised = RAISE })
	local z0, z1 = LIFT_Z[1], LIFT_Z[2]
	local top = SHOPY + 12.15
	local yPad = SHOPY + RAISE + 0.75 -- (under the car's sills)
	for _, s in { -1, 1 } do
		local xa, xb = dc + s * LIFT_POSTS, dc + s * (LIFT_POSTS + 1.2)
		local x0, x1 = math.min(xa, xb), math.max(xa, xb)
		R(m, "BasePlate", x0 - 0.3, z0 - 0.4, x1 + 0.3, z1 + 0.4, SHOPY, SHOPY + 0.12, STEEL)
		R(m, "Post", x0, z0, x1, z1, SHOPY + 0.12, top, NAVYM)
		R(m, "SafetyBand", x0 - 0.02, z0 - 0.02, x1 + 0.02, z1 + 0.02, SHOPY + 0.12, SHOPY + 0.9, YSTEEL)
		R(m, "Carriage", x0 + 0.1, z1, x1 - 0.1, z1 + 0.45, yPad - 0.9, yPad + 1.4, STEEL)
		local pivot = V((x0 + x1) / 2, yPad - 0.35, z1 + 0.25)
		for _, f in { -1, 1 } do
			local pad = V(dc + s * 2.7, yPad - 0.35, carZ + f * (carLen / 2 - 3.6))
			rod(m, "Arm", pivot, pad, 0.32, STEEL)
			WB.disc(m, "Pad", pad, 0.35, yPad - 0.25, yPad, RUBBER)
		end
	end
	R(m, "Beam", dc - LIFT_POSTS - 1.2, z0 + 0.1, dc + LIFT_POSTS + 1.2, z1 - 0.1, top, top + 0.6, NAVYM)
	-- the control box on the bay's side wall beside the post, towards the door (reached with a car up)
	local wx, cz0, cz1 = PREP.x0 + 0.5, z1 + 0.9, z1 + 1.9
	local cb = R(m, "ControlBox", wx, cz0, wx + 0.3, cz1, SHOPY + 4.2, SHOPY + 5.6, CHAR)
	R(m, "Button", wx + 0.3, (cz0 + cz1) / 2 - 0.15, wx + 0.38, (cz0 + cz1) / 2 + 0.15, SHOPY + 5.0, SHOPY + 5.3, YSTEEL)
	cb:SetAttribute("Controls", "Lift")
	return station(m, "VehicleLift", 1, "PrepGarage", { Fits = FITS })
end

-- A workbench on the garage's back wall (as Commercial Motors': its top, the vice, a pegboard
-- with tools above, a bench light that glows), from x0 to x1.
local function workbench(parent, x0, x1)
	local m = WB.model(parent, "Workbench")
	local y, z0, z1 = SHOPY, PREP_BACK + 0.1, PREP_BACK + 1.9
	R(m, "Top", x0, z0, x1, z1, y + 3.0, y + 3.25, OAK)
	R(m, "Rail", x0, z1 - 0.15, x1, z1, y + 2.6, y + 3.0, DARK)
	for _, x in { x0 + 0.1, x1 - 0.35 } do R(m, "Leg", x, z0 + 0.1, x + 0.25, z1 - 0.1, y, y + 3.0, DARK) end
	R(m, "Shelf", x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y + 0.6, y + 0.75, DARK)
	R(m, "ViseBody", x1 - 1.3, z1 - 0.8, x1 - 0.5, z1 + 0.05, y + 3.25, y + 3.85, NAVYM)
	R(m, "Pegboard", x0, PREP_BACK, x1, PREP_BACK + 0.08, y + 4.2, y + 8.2, { color = rgb(196, 170, 130), finish = { material = Enum.Material.Wood } })
	for k = 1, 4 do
		local x = x0 + 0.5 + (k - 1) * (x1 - x0 - 1.0) / 3
		R(m, "Tool", x - 0.08, PREP_BACK + 0.08, x + 0.08, PREP_BACK + 0.16, y + 5.2 + (k % 2) * 0.4, y + 7.0, DARK)
	end
	EK.prop(m, "TradeToolbox", V(x0 + 1.2, y + 3.25, z0 + 0.9), V(0, 0, 1), nil, "tiny")
	local sl = R(m, "BenchLight", x0 + 0.3, PREP_BACK + 0.1, x1 - 0.3, PREP_BACK + 0.5, y + 8.4, y + 8.6, NEON)
	sl.CanQuery = false
	return station(m, "Workbench", 1, "PrepGarage")
end

-- A short tyre shelf (built from parts): two shelves of upright tyres, from x0 to x1 on the back wall.
local function tyreShelf(parent, x0, x1)
	local m = WB.model(parent, "TyreShelf")
	local z0, z1, y = PREP_BACK + 0.1, PREP_BACK + 2.4, SHOPY -- (the tyres 2.2 across; beside the car, not in front)
	for _, x in { x0, x1 - 0.12 } do
		for _, z in { z0, z1 - 0.12 } do R(m, "Upright", x, z, x + 0.12, z + 0.12, y, y + 5.4, DARK) end
	end
	for _, sy in { y + 0.3, y + 2.75 } do
		R(m, "Shelf", x0, z0, x1, z1, sy, sy + 0.1, DARK)
		local n = math.floor((x1 - x0 - 0.3) / 0.85)
		for i = 0, n - 1 do
			local x = x0 + 0.15 + 0.425 + i * 0.85
			Build.part(m, "Tyre", V(0.75, 2.2, 2.2), CFrame.new(x, sy + 0.1 + 1.1, (z0 + z1) / 2), { color = RUBBER.color, finish = RUBBER.finish, shape = Enum.PartType.Cylinder })
		end
	end
	return m
end

local function garage(m)
	local g = WB.model(m, "Garage")
	R(g, "Floor", PREP.x0 + 0.5, PREP.z0 + 0.5, PREP.x1 - 0.5, PREP.z1 - 0.5, 0, SHOPY, EPOXY)
	K.wall(g, "BayWall", false, PREP.z0 + 0.5, PREP.z1 - 0.5, BAYS[1][2], BAYS[2][1], SHOPY, 10, {}, BLOCK)
	for k, dc in PREP_DOORS do
		local b = WB.model(g, "Bay" .. k)
		station(b, "PrepBay", k, "PrepGarage", {
			Fits = FITS, FitNote = NOPICKUP, CarFacing = "North (driven in)",
			Does = if k == 1 then "Inspection and service" else "Washing and detailing",
		})
		R(b, "StopLine", dc - 3.8, PREP_BACK + 2.9, dc + 3.8, PREP_BACK + 3.1, SHOPY, SHOPY + 0.02, YPAINT)
		floorWords(b, V(0, 0, -1), { { at = V(dc, 0, PREP.z1 - 2.4), w = 2.2, h = 2.2, text = tostring(k), colour = ORANGE_C } }, SHOPY)
	end
	-- bay 1: the lift (a car on it), the tool chest, the oil drain cart; the tyre shelf and the
	-- workbench in the back corners
	local b1 = g.Bay1
	twoPostLift(b1, PREP_DOORS[1], PREP_BACK + 3 + 15.65 / 2, 15.65)
	lib(b1, "CMToolChest", V(288.7, SHOPY, -581.0), V(1, 0, 0), "solid")
	lib(b1, "OilDrainCart", V(301.4, SHOPY, -580.8), V(-1, 0, 0), "solid")
	tyreShelf(b1, BAYS[1][1] + 0.1, 291.0)
	workbench(b1, 299.0, BAYS[1][2] - 0.1)
	-- bay 2: the detailing cart, the hose reel, the floor drain; the compressor and the supplies in
	-- the back corners
	local b2 = g.Bay2
	lib(b2, "DetailingCart", V(317.0, SHOPY, -580.5), V(-1, 0, 0), "solid")
	local hr = WB.model(b2, "HoseReel", { Supplies = "Water" })
	R(hr, "Mount", BAYS[2][2] - 0.3, -586.6, BAYS[2][2], -585.4, 5.0, 6.6, CHAR)
	tube(hr, "Reel", V(BAYS[2][2] - 1.3, 5.8, -586), V(BAYS[2][2] - 0.3, 5.8, -586), 1.4, NAVYM)
	rod(hr, "Hose", V(BAYS[2][2] - 0.8, 5.1, -586), V(BAYS[2][2] - 0.9, SHOPY + 1.0, -585.6), 0.12, HOSE)
	station(hr, "HoseReel", 1, "PrepGarage")
	R(b2, "Drain", PREP_DOORS[2] - 0.6, -585.6, PREP_DOORS[2] + 0.6, -584.4, SHOPY, SHOPY + 0.012, DRAIN)
	lib(b2, "CMAirCompressor", V(305.0, SHOPY, -595.1), V(0, 0, 1), "solid")
	shelving(b2, "Supplies", 315.2, PREP_BACK + 0.1, BAYS[2][2] - 0.1, PREP_BACK + 1.6, SHOPY, 6, 3, 6)
	-- the lights: two over bay 1, one over bay 2 (high-bay pendants)
	for _, q in { { PREP_DOORS[1], -580.5 }, { PREP_DOORS[1], -593.5 }, { PREP_DOORS[2], -585 } } do
		local p = WB.model(g, "HighBay")
		local yb = G_TOP - 1.6
		WB.disc(p, "Hanger", V(q[1], 0, q[2]), 0.05, yb + 0.4, G_TOP - 0.8, STEEL)
		WB.disc(p, "Shade", V(q[1], 0, q[2]), 0.9, yb, yb + 0.4, CHAR)
		local lens = WB.disc(p, "Lens", V(q[1], 0, q[2]), 0.7, yb - 0.05, yb, NEON)
		lamp(lens, Enum.NormalId.Bottom, 1.1, 26)
	end
	return g
end

function EM.interior()
	local m = section("Interior")
	pavilion(m)
	garage(m)
	print("[EconomyMotors] Interior: the sales floor, the offices, the restroom, the staff room, the prep bays")
	return m
end

----------------------------------------------------------------------------------------------------
-- Lot: the four flood poles (the master library's), the pennant lines strung between them
----------------------------------------------------------------------------------------------------
local POLES = { { 286, -482, V(0, 0, -1) }, { 286, -512, V(0, 0, -1) }, { 356, -482, V(0, 0, 1) }, { 356, -512, V(0, 0, 1) } } -- (the heads over the lot)

-- A pennant line from x xa to xb at z (the cable sagging `sag` from y0), n pennants alternating
-- orange and navy.
local function pennantLine(parent, name, z, xa, xb, y0, sag, n)
	local m = WB.model(parent, name, { Kind = "Pennant line", Length = xb - xa, Pennants = n })
	local function yAt(x) local t = (x - xa) / (xb - xa) return y0 - sag * 4 * t * (1 - t) end
	local N = 7
	for i = 0, N - 1 do
		local x0, x1 = xa + (xb - xa) * i / N, xa + (xb - xa) * (i + 1) / N
		rod(m, "Cable", V(x0, yAt(x0), z), V(x1, yAt(x1), z), 0.08, CABLE)
	end
	local step = (xb - xa - 2 - 2) / (n - 1)
	for k = 0, n - 1 do
		local u = xa + 1 + k * step
		local ya, yb = yAt(u), yAt(u + 2)
		WB.triangle(m, "Pennant", V(u, ya - 0.04, z), V(u + 2, yb - 0.04, z), V(u + 1, (ya + yb) / 2 - 1.7, z), 0.04, PENN[k % 2 + 1])
	end
	return m
end

function EM.lot()
	local m = section("Lot")
	local fp = WB.model(m, "FloodPoles")
	for i, q in POLES do
		local p = lib(fp, "TCFloodPole", V(q[1], 0, q[2]), q[3], "solid")
		if p then
			p.Name = "FloodPole" .. i
			local pole = p:FindFirstChild("Pole", true)
			if pole then p:PivotTo(p:GetPivot() + V(q[1] - pole.Position.X, 0, q[2] - pole.Position.Z)) end
			local lens = p:FindFirstChild("Lens", true) or p:FindFirstChild("Head", true)
			if lens then
				lens:AddTag("WestbridgeNightLight")
				lamp(lens, Enum.NormalId.Bottom, 1.4, 44)
			end
			p:SetAttribute("Carries", "Pennant lines")
		end
	end
	local pn = WB.model(m, "Pennants")
	for k, z in { -482, -512 } do pennantLine(pn, "PennantLine" .. k, z, 286.4, 355.6, 19.0, 0.6, 24) end
	print("[EconomyMotors] Lot: the flood poles, the pennant lines")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the fascia's ECONOMY MOTORS (the lot's side and the walk's), PREP & DETAIL over bay 1, the
-- pylon (navy, its orange panel glowing by its material), the accessible space's sign.
----------------------------------------------------------------------------------------------------
function EM.signs()
	local m = section("Signs")
	local bld = root():FindFirstChild("Building")
	local fa = bld and bld:FindFirstChild("Pavilion") and bld.Pavilion:FindFirstChild("Fascia")
	if fa then
		for _, p in fa:GetChildren() do
			if p:GetAttribute("Lettered") then
				for _, g in p:GetChildren() do if g:IsA("SurfaceGui") then g:Destroy() end end
				local south = p.Size.X > p.Size.Z
				words(p, if south then FACE.S else FACE.E, { { "ECONOMY MOTORS", NAVY_C, 0.16, 0.84, x0 = if south then 0.1 else 0.06, x1 = if south then 0.9 else 0.94 } }, 20, BRAND)
			end
		end
	else
		warn("[EconomyMotors] Signs: build the Building first (the fascia's lettering)")
	end
	local gs = K.onFace(m, GS, "PrepSign", 288.5, 301.5, 11.0, 13.4, 0, 0.15, NAVYP)
	words(gs, FACE.S, { { "PREP & DETAIL", WHITE_T, 0.18, 0.82 } }, 40, BRAND)

	local py = WB.model(m, "Pylon", { Kind = "Pylon: navy, an orange panel" })
	R(py, "Footing", PYLON.X - 0.9, PYLON.Z - 0.9, PYLON.X + 0.9, PYLON.Z + 0.9, 0, 0.6, CONC)
	R(py, "Post", PYLON.X - 0.7, PYLON.Z - 0.7, PYLON.X + 0.7, PYLON.Z + 0.7, 0.6, 14, NAVYP)
	local cab = R(py, "Cabinet", PYLON.X - 6, PYLON.Z - 0.7, PYLON.X + 6, PYLON.Z + 0.7, 14, 27, NAVYP)
	for _, f in { "S", "N" } do
		words(cab, FACE[f], { { "new & used", WHITE_T, 0.68, 0.86, x0 = 0.2, x1 = 0.8 } }, 30, SIGNF)
		local zf = if f == "S" then PYLON.Z + 0.7 else PYLON.Z - 0.7
		local pnl = R(py, "Panel", PYLON.X - 5.3, zf, PYLON.X + 5.3, zf + (if f == "S" then 0.06 else -0.06), 19.8, 26.3, GLOW)
		pnl:AddTag("WestbridgeNightLight")
		words(pnl, FACE[f], { { "ECONOMY", WHITE_T, 0.1, 0.48 }, { "MOTORS", WHITE_T, 0.52, 0.9 } }, 30, BRAND)
	end

	lib(m, "TCSignAccessibleParking", V(ACCESS_X + 0.6, WALKY, PORCH.z1 - 0.5), V(0, 0, 1), "solid")
	print("[EconomyMotors] Signs: the fascia, PREP & DETAIL, the pylon, the accessible sign")
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles: from the library only (the builders make no vehicles): 13 on show (backed in, facing the
-- aisle, 1.5 off it), a customer's car in space 2, a sedan on the lift in bay 1.
----------------------------------------------------------------------------------------------------
local SEDAN, SUV = 15.65, 15.87
local WEST = { { "Sedan", "White" }, { "SUV", "Blue" }, { "Sedan", "Red" }, { "SUV", "Silver" }, { "Sedan", "Charcoal" }, { "SUV", "Green" }, { "Sedan", "Burgundy" } }
local EAST = { { "SUV", "White" }, { "Sedan", "Blue" }, { "SUV", "Red" }, { "Sedan", "Silver" }, { "SUV", "Charcoal" }, { "Sedan", "Green" } }
local function placed()
	local out = {}
	for k, zc in SHOW_W do
		local s = WEST[k]
		local len = if s[1] == "SUV" then SUV else SEDAN
		table.insert(out, { kind = s[1], model = s[1], traffic = true, paint = s[2], at = V(COL_W.x1 - SHOW_FRONT - len / 2, Y, zc), facing = V(1, 0, 0), role = "On show", show = k })
	end
	for k, zc in SHOW_E do
		local s = EAST[k]
		local len = if s[1] == "SUV" then SUV else SEDAN
		table.insert(out, { kind = s[1], model = s[1], traffic = true, paint = s[2], at = V(COL_E.x0 + SHOW_FRONT + len / 2, Y, zc), facing = V(-1, 0, 0), role = "On show", show = #SHOW_W + k })
	end
	table.insert(out, { kind = "SUV", model = "SUV", traffic = true, paint = "Burgundy", at = V(CUST_X[2] + 4.5, Y, CUST_Z[1] + 1 + SUV / 2), facing = V(0, 0, -1), role = "A customer's car" })
	table.insert(out, { kind = "Sedan", model = "Sedan", traffic = true, paint = "White", at = V(PREP_DOORS[1], SHOPY + RAISE + 0.5, PREP_BACK + 3 + SEDAN / 2), facing = V(0, 0, -1), role = "On the lift" }) -- (0.5: its sills stay on the lift's pads, where they were)
	return out
end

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
		warn("[EconomyMotors] missing the library's " .. s.model)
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
	local at = s.at
	v:PivotTo(CFrame.lookAt(V(at.X, 0, at.Z), V(at.X, 0, at.Z) + s.facing))
	local cf, size = v:GetBoundingBox()
	v:PivotTo(v:GetPivot() + V(at.X - cf.Position.X, at.Y - (cf.Position.Y - size.Y / 2), at.Z - cf.Position.Z))
	-- (Julie, 2026-12-25: "yes lower the floating cars") the game's own cars have an invisible part 0.5
	-- below their wheels; their pivot is where the wheels meet the ground, so that goes at the height given
	if s.traffic then v:PivotTo(v:GetPivot() + V(0, at.Y - v:GetPivot().Position.Y, 0)) end
	-- (VK.paint colours the Sedan's and the SUV's plain untextured panels itself since version 84,
	-- as Maplewood's traffic paints them; glass, lights, tyres and trim aren't Paint parts, so keep
	-- their colours. Until then this builder painted those panels here.)
	if s.paint then VK.paint(v, s.paint) end
	v.Name = s.model
	v:SetAttribute("Vehicle", s.kind)
	v:SetAttribute("Role", s.role)
	v:SetAttribute("Operational", false)
	v:SetAttribute("Livery", "None")
	if s.paint then v:SetAttribute("Paint", s.paint) end
	if s.show then
		v:SetAttribute("OnShow", true)
		v:SetAttribute("DisplaySpace", s.show)
	end
	v.Parent = parent
	if s.traffic then -- one invisible box collides (as Commercial Motors')
		cf, size = v:GetBoundingBox()
		local col = Build.part(v, "Collider", V(size.X - 1.3, size.Y - 1.0, size.Z - 0.6), cf * CFrame.new(0, 0.2, 0), { transparency = 1, collide = true, shadow = false })
		col.CanQuery = false
	end
	return v
end

function EM.vehicles()
	local m = section("Vehicles")
	local n, missing = 0, {}
	for _, s in placed() do
		if placeVehicle(m, s) then n += 1 else table.insert(missing, s.model) end
	end
	print(string.format("[EconomyMotors] Vehicles: %d placed; missing: %s", n, if #missing > 0 then table.concat(missing, ", ") else "none"))
	return m
end

----------------------------------------------------------------------------------------------------
-- The master asset library: the new pieces built from parts.
--   require(kit.EconomyMotors).saveLibrary(game.ServerStorage.GrindLineAssets)
-- Each copy: its pivot at the base centre, moved to the origin, the facing it has on site kept;
-- `Source`, `LibraryKind`, `About`, `Uses` and `FirstUsed` set.
----------------------------------------------------------------------------------------------------
local LIBRARY = {
	{ "TwoPostLift", { "Interior", "Garage", "Bay1", "TwoPostLift" }, "Two-post lift: posts 10.4 apart, arms, beam", "Automotive", "Dealers, garages, service and fleet shops" },
	{ "PennantLine", { "Lot", "Pennants", "PennantLine1" }, "Pennant line, 69 long: cable, 24 pennants", "Event", "Car dealers, fairs, events, openings" },
}

function EM.saveLibrary(libFolder)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
	local em = mr and mr:FindFirstChild("EconomyMotors")
	assert(em and libFolder, "saveLibrary: build Economy Motors first, and pass the library folder")
	local saved = {}
	for _, e in LIBRARY do
		local src = em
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
			c:SetAttribute("Source", "MotorRowEconomyMotors")
			c:SetAttribute("LibraryKind", e[4])
			c:SetAttribute("About", e[3])
			c:SetAttribute("Uses", e[5])
			c:SetAttribute("FirstUsed", "Economy Motors")
			local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 1 then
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
			c.PrimaryPart = nil
			c.WorldPivot = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
			c:PivotTo(CFrame.new())
			c.Parent = libFolder
			table.insert(saved, e[1])
		else
			warn("[EconomyMotors] library: missing " .. table.concat(e[2], "."))
		end
	end
	return saved
end

local SECTIONS = {
	Site = EM.site,
	Building = EM.building,
	Interior = EM.interior,
	Lot = EM.lot,
	Signs = EM.signs,
	Vehicles = EM.vehicles,
}

function EM.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[EconomyMotors] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return EM
