--!nocheck
-- (Milestone 12.4) Westbridge Commercial Motors: Motor Row's second business (lot 3, x 599..698,
-- z -749..-566, east of the Westbridge Loop). Approved 2026-12-17: docs/world/MOTOR_ROW_PLAN.md
-- sections 3, 5 and 9 (pictures 22 and 23). The layout is tools/westbridge-plan/motor-row-plan.luau's
-- CM, checked by motor-row-commercial.luau (every truck into each of its bays and out again).
--
-- Sections, in Workspace.Westbridge.MotorRow.CommercialMotors, run in this order (after MotorRow
-- Streets):
--   Site      the one driveway (the Loop's east sidewalk carried across it at sidewalk level), the
--             apron and the concrete in front of the bays, the 4 customer spaces (the accessible one
--             by the door), the showroom walk, the walk between the buildings, the raised display
--             pad (3 rows), river-rock beds, grasses, birches and a hedge on the lot line, and the
--             markings. It cuts the Loop's east sidewalk (MotorRow Streets) at the driveway, its
--             first size kept in attributes: run it again after Streets is rebuilt.
--   Showroom  the sales building: light gray architectural masonry (it replaced the first red brick,
--             2026-12-18), a glazed corner, the navy fascia lettered with a slim yellow band under
--             it, the canopy over the doors, the covered walk to the shop.
--   Shop      the truck service building: a block base and navy ribbed steel, three bays with open
--             roll-up doors 14 wide and 16 high, the bay signs, the yellow band, high windows.
--   Interior  the sales floor (two sales desks, the lounge, coffee), the office, restroom and staff
--             room, the service and parts counter; the shop's benches, tool chests, column lifts,
--             the two-post lift in the light-duty bay, tyres, oil, the compressor, exhaust reels
--             and lights.
--   Lights    the flood poles over the display pad.
--   Signs     the pylon, the accessible-parking sign and a stand at every vehicle on show.
--   Vehicles  one of each commercial vehicle on show, from the master vehicle library, approved
--             models only (APPROVED; the collection approved 2026-12-18, the cargo van left out).
--             Factory white: no paint until the paint masks are uploaded (paint must not tint the
--             headlights, grilles or glass; VEHICLE_LIBRARY.md section 14).
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay, sales or gameplay: the workstations only name themselves. Lights: at most 16, none casting
-- shadows.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)
local VK = require(script.Parent.VehicleKit)

local CM = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the road's and apron's top; the sidewalks' top (and the showroom's floor)
local SHOPY = 0.25 -- the shop's floor: sealed concrete, just above the apron
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The layout (motor-row-plan.luau's CM; world studs, north is -z)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LOT = box(599, 698, -749, -566)
local SHOWROOM = box(601, 645, -746, -725) -- the sales showroom, on the Loop's corner
local SHOW_WALK = box(599, 648, -725, -721) -- the walk in front of it, from the Loop's sidewalk
local LINK = box(645, 648, -746, -725) -- the covered walk between the showroom and the shop
local SHOP = box(648, 697, -746, -700) -- the truck service building, its 3 bays facing south
local BAYS = { 656.5, 672.5, 688.5 } -- bay centres: doors 14 wide, bays 16 wide, 45 deep
local DOOR_W, DOOR_TOP = 14, 16.9 -- the doors' clear width; the opening's head (the rolled-up door's
-- bottom bar hangs 0.45 under it: 16.25 clear above the apron)
local STALL_Z = { -721, -703 } -- the 4 customer spaces, nose in to the walk (9 wide, 18 deep)
local STALL_X = { 601, 610, 615, 624, 633, 642 } -- the accessible space 601..610, its aisle, 3 more
local DRIVE = box(594, 599, -664, -635) -- the one driveway, across the Loop's east sidewalk
local ISLAND = box(599, 609, -624, -613.5) -- the pylon's island (every truck move stays north of z -626)
local PAD = box(599, 697, -612, -573) -- the display pad, at sidewalk height
local ROWS = { -612, -599, -586, -573 } -- the pad's 3 rows (13 deep)
local NOSE_X = 603.5 -- the display spaces start here (the pad's west 4.5 is a walk off the sidewalk)

-- One of each commercial vehicle on show (motor-row-plan.luau's CM.SHOW, rows rebalanced to fit
-- the lot): each space is the vehicle's length and 1.5 at each end, the vehicles facing the Loop.
-- `model` is the library's; `standIn` an approved body shown until `model` is approved. `paint` is
-- the approved colour mix (2026-12-18, for when the paint masks exist; the masks arrived in version
-- 84): only painted body panels take it, never lights, grilles, glass, mirrors, tyres or trim. A
-- body without a mask yet stays white (VK.paint keeps the colour in `PaintWanted`).
local SHOW = {
	{ row = 1, kind = "Box truck", model = "BoxTruck", len = 30.8, paint = "White" },
	{ row = 1, kind = "Refrigerated box truck", model = "RefrigeratedBoxTruck", len = 30.8, paint = "White" },
	{ row = 1, kind = "Day cab tractor", model = "AcademyDayCab", len = 16.3, paint = "Red" },
	{ row = 2, kind = "Sleeper tractor", model = "SleeperTractor", len = 26, paint = "Blue" },
	{ row = 2, kind = "28-ft pup trailer", model = "AcademyPup", len = 28.1, paint = "White" },
	{ row = 2, kind = "Utility truck", model = "UtilityTruck", len = 22.3, paint = "White" },
	{ row = 3, kind = "Courier van", model = "CourierVan", len = 17, paint = "Silver" },
	{ row = 3, kind = "Work pickup", model = "WorkPickup", len = 21.1, paint = "Charcoal" },
	{ row = 3, kind = "Heavy-duty pickup", model = "HeavyDutyPickup", len = 21.1, paint = "Blue" },
}
-- The library models approved for show (VEHICLE_LIBRARY.md section 14: all nine, 2026-12-18; the
-- traffic cargo van was rejected from the collection). A space whose model is not listed stays
-- empty; add a new model here once the user approves it, then run Vehicles (and Signs) again.
local APPROVED = {
	BoxTruck = true, RefrigeratedBoxTruck = true, AcademyDayCab = true, SleeperTractor = true, AcademyPup = true,
	UtilityTruck = true, CourierVan = true, WorkPickup = true, HeavyDutyPickup = true,
}
do -- each space's place: x0..x1 along its row, the vehicle's centre
	local x = {}
	for _, s in SHOW do
		x[s.row] = x[s.row] or NOSE_X
		s.x0, s.x1 = x[s.row], x[s.row] + s.len + 3
		s.z0, s.z1 = ROWS[s.row], ROWS[s.row + 1]
		s.cx, s.cz = s.x0 + 1.5 + s.len / 2, (s.z0 + s.z1) / 2
		x[s.row] = s.x1
	end
end
local function shown(s)
	if APPROVED[s.model] then return s.model end
	if s.standIn and APPROVED[s.standIn] then return s.standIn end
	return nil
end

----------------------------------------------------------------------------------------------------
-- Looks: navy steel, safety yellow, light gray masonry, steel grey (the approved concept; the
-- showroom's red-brown brick became light gray masonry at the user's request, 2026-12-18)
----------------------------------------------------------------------------------------------------
local NAVY_C = rgb(31, 58, 95) -- #1F3A5F
local YELLOW_C = rgb(242, 194, 48) -- #F2C230
local MASONRY_C = rgb(240, 241, 240) -- near white: the generated GL_GrayMasonry's own grey shows through as light gray
local WHITE_T = rgb(250, 250, 246)
local GREY_T = rgb(96, 102, 110)

local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local CONC = { color = rgb(160, 162, 160), finish = { material = Enum.Material.Concrete } } -- in front of the bays
local PADC = { color = rgb(188, 186, 180), finish = { material = Enum.Material.Concrete } } -- the display pad
local JOINT = { color = rgb(124, 122, 118), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local RIVER = { color = rgb(150, 140, 124), finish = { material = Enum.Material.Pebble } } -- river rock
local ROCK = { color = rgb(128, 124, 116), finish = { material = Enum.Material.Rock } }
local PAINT = L.paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local YPAINT = { color = YELLOW_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }

local MASONRY = { color = MASONRY_C, finish = { material = Enum.Material.Concrete, variant = "GL_GrayMasonry" } } -- large-format ground-face units
local NAVY = { color = NAVY_C, finish = Build.Finish.Metal }
local RIBBED = { color = NAVY_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local BLOCK = { color = rgb(167, 173, 179), finish = { material = Enum.Material.Concrete } } -- #A7ADB3
local COPING = { color = rgb(190, 194, 198), finish = Build.Finish.Metal }
local YMETAL = { color = YELLOW_C, finish = Build.Finish.Metal }
local DARK = { color = rgb(46, 50, 54), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal, collide = false }
local FRAME = { color = rgb(40, 46, 54), finish = Build.Finish.Metal } -- window and door frames
local GLASS = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local POLY = { color = rgb(226, 232, 236), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.05 } -- the shop's high windows
local MAT = { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false }
local LINING = { color = rgb(240, 238, 232), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(236, 236, 232), finish = Build.Finish.Plaster }
local ROOFM = { color = rgb(176, 178, 176), finish = { material = Enum.Material.Concrete } }
local TILEF = { color = rgb(212, 212, 206), finish = { material = Enum.Material.Marble } } -- the sales floor
local CARPET = { color = rgb(72, 80, 86), finish = { material = Enum.Material.Fabric } }
local WTILE = { color = rgb(226, 228, 226), finish = { material = Enum.Material.Marble } }
local VINYL = { color = rgb(178, 170, 158), finish = { material = Enum.Material.SmoothPlastic } }
local SEALED = { color = rgb(164, 164, 160), finish = { material = Enum.Material.Concrete } }
local DECK = { color = rgb(214, 216, 216), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local JOIST = { color = rgb(84, 90, 96), finish = Build.Finish.Metal }
local DOORW = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local DOORS = { color = rgb(120, 126, 132), finish = Build.Finish.Metal } -- steel doors
local ROLLER = { color = rgb(201, 206, 211), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } } -- #C9CED3
local NAVYL = { color = NAVY_C, finish = { material = Enum.Material.SmoothPlastic } } -- navy laminate
local QUARTZ = { color = rgb(226, 224, 218), finish = { material = Enum.Material.Marble } }
local OAK = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local KRAFT = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local SCREEN = { color = rgb(24, 28, 34), finish = Build.Finish.Glass }
local BUTCHER = { color = rgb(184, 140, 92), finish = Build.Finish.Wood }
local GRATE = { color = rgb(58, 60, 62), finish = { material = Enum.Material.DiamondPlate }, collide = false }
local SIGNBLUE = { color = rgb(40, 92, 168), finish = Build.Finish.Metal }
local POLE = { color = rgb(58, 62, 66), finish = Build.Finish.Metal }
local CARD = { color = rgb(246, 246, 242), finish = { material = Enum.Material.SmoothPlastic }, collide = false }
local PARTS = { rgb(196, 48, 40), rgb(40, 104, 176), rgb(242, 194, 48), rgb(70, 76, 82), rgb(184, 148, 104), rgb(232, 120, 40) }

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local ROADF = Font.fromEnum(Enum.Font.BuilderSansBold)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left }

----------------------------------------------------------------------------------------------------
-- Helpers (most as the Travel Center's)
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("CommercialMotors") or Build.model(mr, "CommercialMotors", {
		Business = "Westbridge Commercial Motors",
		Lot = 3,
		PlannedJobType = "CommercialMotors", -- inert until a later milestone (never JobType)
		PlannedAddress = "Westbridge Loop (east), Motor Row",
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

-- A sidewalk ramp for vehicles: its base from the ground to the road's top, the wedge on it.
local function driveRamp(parent, x0, z0, x1, z1, dir)
	R(parent, "RampBase", x0, z0, x1, z1, 0, Y, L.walk)
	return ramp(parent, "DriveRamp", x0, z0, x1, z1, Y, WALKY, dir, L.walk)
end

local function words(part, face, rows, pps, font) return EK.words(part, face, rows, pps, font or SIGNF) end

-- A painted strip on the paving from a to b.
local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- A painted arrow at `at` pointing along `dir` (horizontal), `len` long.
local function arrow(parent, at, dir, look, y, len)
	y = y or Y
	len = len or 9
	local m = WB.model(parent, "Arrow")
	dir = V(dir.X, 0, dir.Z).Unit
	local p = V(at.X, 0, at.Z)
	paint(m, p, p + dir * (len - 3), 1.0, look, y)
	local side = V(-dir.Z, 0, dir.X)
	local up = V(0, y + 0.02, 0)
	WB.triangle(m, "Head", p + dir * len + up, p + dir * (len - 3) + side * 2 + up, p + dir * (len - 3) - side * 2 + up, 0.03, look or PAINT)
	return m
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

-- Ornamental grass (the lighter look-alike since 2026-12-18) and the odd boulder, seeded.
local function grass(parent, r, x, z, y)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.35))
end
local function boulder(parent, r, x, z, s, y)
	return Build.part(parent, "Boulder", V(s * 1.35, s * 0.75, s), CFrame.new(x, (y or 0) + s * 0.25, z) * CFrame.Angles(r:NextNumber(-0.25, 0.25), r:NextNumber(0, 6.28), r:NextNumber(-0.2, 0.2)), ROCK)
end

-- A raised river-rock bed: a concrete kerb 0.65 high, river rock on top, grasses every `step`.
local BED_Y = 0.72
local function rockBed(parent, name, x0, z0, x1, z1, r, step)
	local m = WB.model(parent, name)
	R(m, "Kerb", x0, z0, x1, z1, 0, 0.65, KERB)
	R(m, "RiverRock", x0 + 0.3, z0 + 0.3, x1 - 0.3, z1 - 0.3, 0.65, BED_Y, RIVER)
	if step then
		local alongX = (x1 - x0) >= (z1 - z0)
		local a0, a1 = if alongX then x0 else z0, if alongX then x1 else z1
		for a = a0 + step / 2, a1 - step / 2 + 0.01, step do
			local x = if alongX then a else (x0 + x1) / 2 + r:NextNumber(-0.3, 0.3)
			local z = if alongX then (z0 + z1) / 2 + r:NextNumber(-0.3, 0.3) else a
			grass(m, r, x, z, BED_Y)
		end
	end
	return m
end

-- Resizes `p` to the box (x0..x1 along X, z0..z1 along Z), keeping its height; its first size and
-- place are kept in attributes (`key`Size, `key`Position), so a rerun starts from the original.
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

local function lamp(part, face, brightness, range)
	LIGHTS += 1
	return K.light(part, face, brightness, range)
end

-- A rod from a to b, square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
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
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, look or NAVY)
	words(s, FACE[face], rows, pps or 40, BRAND)
	return s
end

-- A working door (DoorService swings it: a Hinge and a Slab) in a wall along X at z = `at`
-- (alongX) or along Z at x = `at`, across a0..a1, hinged at a0; it opens towards -z (along X) or +x
-- (along Z).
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
local function panel(parent, x, z, w, d, y)
	return R(parent, "CeilingLight", x - w / 2, z - d / 2, x + w / 2, z + d / 2, y - 0.08, y, NEON)
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function CM.site()
	local wb = workspace:FindFirstChild("Westbridge")
	local streets = wb and wb:FindFirstChild("MotorRow") and wb.MotorRow:FindFirstChild("Streets")
	assert(streets and streets:FindFirstChild("Sidewalks"), "Site: build MotorRow Streets first")
	local m = section("Site")
	local r = Random.new(3301)

	-- 1. the Loop's east sidewalk (MotorRow Streets) cut at the driveway; the piece south of it is a
	-- clone tagged CommercialMotorsCut, removed again on a rerun
	for _, d in streets:GetDescendants() do
		if d:GetAttribute("CommercialMotorsCut") then d:Destroy() end
	end
	local walk
	for _, p in streets.Sidewalks:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Sidewalk" then
			local s, c = p:GetAttribute("CommercialMotorsSize") or p.Size, p:GetAttribute("CommercialMotorsPosition") or p.Position
			if math.abs(c.X - 596.5) < 0.1 and c.Z - s.Z / 2 < DRIVE.z0 and c.Z + s.Z / 2 > DRIVE.z1 then walk = p end
		end
	end
	assert(walk, "Site: the Loop's east sidewalk not found")
	local ws, wc = original(walk, "CommercialMotors")
	local w0, w1 = wc.Z - ws.Z / 2, wc.Z + ws.Z / 2
	reshape(walk, 594, 599, w0, DRIVE.z0, wc)
	local south = walk:Clone()
	for _, a in { "CommercialMotorsSize", "CommercialMotorsPosition" } do south:SetAttribute(a, nil) end
	south:SetAttribute("CommercialMotorsCut", true)
	south.Parent = walk.Parent
	reshape(south, 594, 599, DRIVE.z1, w1, wc)

	-- 2. the sidewalk carried across the driveway at sidewalk level (a level walk 3.5 wide, ramps for
	-- the vehicles either side), the truck crossing marked: people on foot have the right of way
	local dw = WB.model(m, "Driveway", { Crossing = "Loop east sidewalk at Commercial Motors" })
	driveRamp(dw, 594, DRIVE.z0, 595.5, DRIVE.z1, "E")
	R(dw, "Sidewalk", 595.5, DRIVE.z0, 599, DRIVE.z1, 0, WALKY, L.walk)
	driveRamp(dw, 599, DRIVE.z0, 601, DRIVE.z1, "W")
	for z = DRIVE.z0 + 1, DRIVE.z1 - 2.5, 4 do R(dw, "Stripe", 595.8, z, 598.7, z + 2, WALKY, WALKY + 0.03, PAINT) end

	-- 3. the paving: asphalt for the apron and the customer spaces, concrete in front of the bays
	-- (a joint on each bay line), the display pad raised to the sidewalk's height
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", 601, STALL_Z[1], STALL_X[#STALL_X], SHOP.z1, 0, Y, L.asphalt) -- the customer spaces
	R(pv, "Asphalt", 601, SHOP.z1, SHOP.x1, PAD.z0, 0, Y, L.asphalt) -- the apron
	R(pv, "Asphalt", 599, -703, 601, DRIVE.z0, 0, Y, L.asphalt)
	R(pv, "Asphalt", STALL_X[#STALL_X], -703, SHOP.x0, SHOP.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", 599, DRIVE.z1, 601, PAD.z0, 0, Y, L.asphalt)
	R(pv, "BayApron", SHOP.x0, SHOP.z1, SHOP.x1, SHOP.z1 + 14, Y, Y + 0.012, CONC)
	R(pv, "DisplayPad", PAD.x0, PAD.z0, PAD.x1, PAD.z1, 0, WALKY, PADC)
	R(pv, "PadEdge", PAD.x0 + 2, PAD.z0, PAD.x1, PAD.z0 + 0.35, WALKY, WALKY + 0.01, JOINT) -- the kerb's edge line

	-- 4. walks (0.8): the showroom walk from the Loop's sidewalk, flat and unbroken to the doors; a
	-- kerb ramp in the head of the accessible space's hatched aisle up to it (moved out of the walk
	-- 2026-12-18, approved, so the walk past it stays level); the walk between the buildings
	local wk = WB.model(m, "Walks")
	R(wk, "ShowroomWalk", SHOW_WALK.x0, SHOW_WALK.z0, SHOW_WALK.x1, SHOW_WALK.z1, 0, WALKY, L.walk)
	ramp(wk, "CurbRamp", 610.5, STALL_Z[1], 614.5, STALL_Z[1] + 4, Y, WALKY, "N", L.walk)
	R(wk, "LinkWalk", LINK.x0, LINK.z0, LINK.x1, LINK.z1, 0, WALKY, L.walk)

	-- 5. planting: river-rock beds with ornamental grasses and boulders (hard-wearing, low, nothing
	-- to hide the vehicles); airy birches and a clipped hedge along the south lot line; lawn behind
	local pl = WB.model(m, "Planting")
	R(pl, "Lawn", LOT.x0, LOT.z0, LOT.x1, SHOP.z0, 0, 0.1, L.lawn) -- behind the buildings
	R(pl, "Lawn", PAD.x1, SHOP.z0, LOT.x1, PAD.z1, 0, 0.1, L.lawn) -- along the east edge
	R(pl, "Lawn", LOT.x0, PAD.z1, LOT.x1, LOT.z1, 0, 0.1, L.lawn) -- the south strip
	for _, q in { { 606, -747.6 }, { 619, -747.4 }, { 633, -747.6 }, { 655, -747.5 }, { 671, -747.4 }, { 688, -747.6 } } do grass(pl, r, q[1], q[2]) end
	rockBed(pl, "ShowroomBed", LOT.x0, SHOWROOM.z0, SHOWROOM.x0, SHOWROOM.z1, r, 3)
	-- (the beds stop at z -703: nothing raised on the apron's frontage where the trucks swing)
	rockBed(pl, "SpacesBed", LOT.x0, STALL_Z[1], 601, STALL_Z[2], r, 3.5)
	local sb = rockBed(pl, "ShopBed", STALL_X[#STALL_X], STALL_Z[1], SHOP.x0, STALL_Z[2], r, nil)
	for _, q in { { 643.6, -718.5 }, { 646.4, -716 }, { 644, -712 }, { 646.6, -708.5 }, { 643.8, -705.4 } } do grass(sb, r, q[1], q[2], BED_Y) end
	boulder(sb, r, 645, -714.2, 1.6, BED_Y)
	boulder(sb, r, 646.3, -704.6, 1.1, BED_Y)
	local isl = rockBed(pl, "PylonIsland", ISLAND.x0, ISLAND.z0, ISLAND.x1, ISLAND.z1, r, nil)
	for _, q in { { 600.8, -622.6 }, { 601.2, -615 }, { 608, -622.8 }, { 607.6, -615.2 }, { 600.7, -618.8 } } do grass(isl, r, q[1], q[2], BED_Y) end
	boulder(isl, r, 608, -618.8, 1.4, BED_Y)
	-- the south strip: a river-rock band at the pad's foot, birches, the hedge on the lot line
	local ss = WB.model(pl, "SouthStrip")
	R(ss, "RiverRock", PAD.x0, PAD.z1, PAD.x1, PAD.z1 + 4, 0.1, 0.18, RIVER)
	for x = 603, 695, 4.6 do
		local clear = true
		for _, t in { 612, 630, 650, 670, 688 } do -- the birches and the flood poles
			if math.abs(x - t) < 2.4 then clear = false end
		end
		if clear then grass(ss, r, x + r:NextNumber(-0.5, 0.5), PAD.z1 + 2 + r:NextNumber(-0.4, 0.4), 0.18) end
	end
	for _, x in { 612, 650, 688 } do WB.tree(ss, "StoreBirch", x, PAD.z1 + 2.2, 0.75, 3300 + x, 0.18) end
	WB.hedge(pl, V(601, 0, LOT.z1 - 1.6), V(696, 0, LOT.z1 - 1.6), 3302, 0.1)

	-- 6. markings: the customer spaces (the accessible one by the door, its aisle hatched, wheel
	-- stops); the way in to the bays and the bay numbers; the display spaces
	local mk = WB.model(m, "Markings")
	local st = WB.model(mk, "CustomerSpaces")
	for _, x in { 624, 633 } do paint(st, V(x, 0, STALL_Z[1]), V(x, 0, STALL_Z[2] - 0.3), 0.35) end
	for _, x in { 610, 615 } do paint(st, V(x, 0, STALL_Z[1]), V(x, 0, STALL_Z[2] - 0.3), 0.35, BLUE) end
	for z = STALL_Z[1] + 5, STALL_Z[2] - 2, 3 do paint(st, V(610.1, 0, z), V(614.9, 0, z + 2.6), 0.3, BLUE) end -- the aisle hatched behind the ramp
	for _, x in { 605.5, 619.5, 628.5, 637.5 } do R(st, "WheelStop", x - 2.6, STALL_Z[1] + 1.8, x + 2.6, STALL_Z[1] + 2.4, Y, Y + 0.45, KERB) end
	local acc = WB.model(st, "AccessibleSpace")
	R(acc, "Blue", 601.3, STALL_Z[1] + 2.6, 609.7, STALL_Z[2] - 1, Y, Y + 0.02, BLUE)
	do -- the white wheelchair symbol (Commerce Park's), its top away from a driver pulling in
		local s, up, right = 1.2, V(0, 0, -1), V(1, 0, 0)
		local function at(u, v) return V(605.5, 0, -710.5) + up * (u * s) + right * (v * s) end
		WB.disc(acc, "Wheel", at(-0.9, -0.1), 1.75 * s, Y, Y + 0.04, PAINT)
		WB.disc(acc, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y, Y + 0.06, BLUE)
		WB.disc(acc, "Head", at(2.6, -0.5), 0.5 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, Y, Y + 0.08, PAINT)
	end
	-- (traffic keeps right: in on the driveway's south half, out on its north half)
	arrow(mk, V(604, 0, -642.5), V(1, 0, 0), PAINT, Y, 10) -- in
	arrow(mk, V(616, 0, -656.5), V(-1, 0, 0), PAINT, Y, 10) -- out
	floorWords(mk, V(1, 0, 0), { { at = V(628, 0, -642.5), w = 13, h = 4, text = "SERVICE" } })
	for k, bx in BAYS do
		floorWords(mk, V(0, 0, -1), { { at = V(bx, 0, SHOP.z1 + 8.5), w = 8, h = 3.4, text = "BAY " .. k } }, Y + 0.012)
	end
	floorWords(mk, V(0, 0, -1), { { at = V(BAYS[3], 0, SHOP.z1 + 11.4), w = 9, h = 1.8, text = "LIGHT DUTY", colour = YELLOW_C } }, Y + 0.012)
	for _, x in { 664.5, 680.5 } do paint(mk, V(x, 0, SHOP.z1 + 0.4), V(x, 0, SHOP.z1 + 13.6), 0.3, YPAINT, Y + 0.012) end
	local sp = WB.model(mk, "DisplaySpaces")
	for k = 1, 3 do
		local x1 = NOSE_X
		for _, s in SHOW do
			if s.row == k then
				paint(sp, V(s.x0, 0, s.z0 + 0.4), V(s.x0, 0, s.z1 - 0.4), 0.25, PAINT, WALKY)
				x1 = math.max(x1, s.x1)
			end
		end
		paint(sp, V(x1, 0, ROWS[k] + 0.4), V(x1, 0, ROWS[k + 1] - 0.4), 0.25, PAINT, WALKY)
		if k < 3 then paint(sp, V(NOSE_X, 0, ROWS[k + 1]), V(PAD.x1 - 1, 0, ROWS[k + 1]), 0.25, PAINT, WALKY) end
	end

	print("[CommercialMotors] Site: built; the Loop's east sidewalk cut at the driveway")
	return m
end

----------------------------------------------------------------------------------------------------
-- The showroom: light gray masonry to the fascia, a glazed corner on the Loop and the customer spaces, the navy
-- fascia lettered, a steel canopy over the doors; a flat roof behind the fascia, a ceiling at 12.
----------------------------------------------------------------------------------------------------
local FLOOR, SR_TOP, SR_FASCIA, SR_CEIL = WALKY, 17.5, 13.8, 12
local SR = SHOWROOM
local SI = box(SR.x0 + 0.7, SR.x1 - 0.7, SR.z0 + 0.7, SR.z1 - 0.7) -- inside the walls
local FS = { runsX = true, t = SR.z1, out = 1 } -- the front (the walk)
local FN = { runsX = true, t = SR.z0, out = -1 }
local FW = { runsX = false, t = SR.x0, out = -1 } -- the Loop side
local FE = { runsX = false, t = SR.x1, out = 1 } -- the walk between the buildings
local ENTRY = { 610.5, 616.5, 8.8, 12 } -- the front doors: x0, x1, the doors' top, the transom's top
local STAFFDOOR = { -730.5, -727.5, 8.4 } -- the east door to the shop's walk: z0, z1, top
local BACKZ = -737 -- the back rooms' front wall (office, restroom, staff room)
local SR_HOLES = {
	S = { { 601.6, 623.5, FLOOR, 12 }, { 632, 642, 4.5, 10.5 } }, -- the glazed corner (the doors in it); the parts counter's window
	W = { { -738, -725.6, FLOOR, 12 }, { -744.5, -740.5, 4.5, 10.5 } }, -- the glazed corner; the office window
	N = { { 623.5, 629, 5.5, 10 } }, -- the staff room
	E = { { STAFFDOOR[1], STAFFDOOR[2], FLOOR, STAFFDOOR[3] } },
}

-- Glazing in a wall opening on face f: the pane set back, a dark frame, `bars` mullions; tall
-- storefront glazing gets a transom bar, a window gets a concrete sill outside.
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
		K.onFace(parent, f, "TransomBar", a0, a1, y0 + 8.0, y0 + 8.2, -0.5, -0.2, FRAME)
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

function CM.showroom()
	local m = section("Showroom")
	-- the floor: a slab, the sales floor's tiles (Interior lays the back rooms' floors)
	local fl = WB.model(m, "Floor")
	R(fl, "Slab", SR.x0, SR.z0, SR.x1, SR.z1, 0, FLOOR - 0.05, KERB)
	R(fl, "SalesFloor", SI.x0, BACKZ, SI.x1, SI.z1, FLOOR - 0.05, FLOOR, TILEF)
	R(fl, "PartsFloor", 631, SI.z0, SI.x1, BACKZ, FLOOR - 0.05, FLOOR, TILEF)

	-- walls: light gray masonry to the coping, a white lining inside; the navy fascia with a slim
	-- safety-yellow band under it (ties the showroom to the shop's yellow band), a metal coping
	local wl = WB.model(m, "Walls")
	local SPEC = { -- face, runs along X, a0, a1, outside t0..t1, lining t0..t1, holes
		{ FS, true, SR.x0, SR.x1, SR.z1 - 0.7, SR.z1, SR.z1 - 0.85, SR.z1 - 0.7, SR_HOLES.S },
		{ FN, true, SR.x0, SR.x1, SR.z0, SR.z0 + 0.7, SR.z0 + 0.7, SR.z0 + 0.85, SR_HOLES.N },
		{ FW, false, SR.z0 + 0.7, SR.z1 - 0.7, SR.x0, SR.x0 + 0.7, SR.x0 + 0.7, SR.x0 + 0.85, SR_HOLES.W },
		{ FE, false, SR.z0 + 0.7, SR.z1 - 0.7, SR.x1 - 0.7, SR.x1, SR.x1 - 0.85, SR.x1 - 0.7, SR_HOLES.E },
	}
	for _, s in SPEC do
		local f, alongX, a0, a1, holes = s[1], s[2], s[3], s[4], s[9]
		K.wall(wl, "Masonry", alongX, a0, a1, s[5], s[6], 0, SR_TOP, holes, MASONRY)
		local l0, l1 = a0, a1
		if alongX then l0, l1 = SI.x0, SI.x1 end
		K.wall(wl, "Lining", alongX, l0, l1, s[7], s[8], FLOOR, SR_CEIL, holes, LINING)
		local c0, c1 = a0, a1
		if not alongX then c0, c1 = SR.z0, SR.z1 end
		K.onFace(wl, f, "Fascia", c0 - 0.3, c1 + 0.3, SR_FASCIA, SR_TOP, 0, 0.3, NAVY)
		K.onFace(wl, f, "AccentBand", c0 - 0.12, c1 + 0.12, SR_FASCIA - 0.35, SR_FASCIA, 0, 0.12, YMETAL)
		if f == FN or f == FW then K.onFace(wl, f, "Plinth", c0, c1, 0, 0.8, 0, 0.12, KERB) end -- (the walks meet the others)
	end
	for _, c in { { SR.x0 - 0.3, SR.z0 - 0.3, SR.x1 + 0.3, SR.z0 + 0.7 }, { SR.x0 - 0.3, SR.z1 - 0.7, SR.x1 + 0.3, SR.z1 + 0.3 }, { SR.x0 - 0.3, SR.z0 + 0.7, SR.x0 + 0.7, SR.z1 - 0.7 }, { SR.x1 - 0.7, SR.z0 + 0.7, SR.x1 + 0.3, SR.z1 - 0.7 } } do
		R(wl, "Coping", c[1], c[2], c[3], c[4], SR_TOP, SR_TOP + 0.25, COPING)
	end

	-- the glazed corner, the windows, the doors
	local gl = WB.model(m, "Glazing")
	glazing(gl, FS, 601.6, ENTRY[1], FLOOR, 12, 2, true)
	glazing(gl, FS, ENTRY[2], 623.5, FLOOR, 12, 1, true)
	glazing(gl, FW, -738, -725.6, FLOOR, 12, 3, true)
	glazing(gl, FS, 632, 642, 4.5, 10.5, 2)
	glazing(gl, FW, -744.5, -740.5, 4.5, 10.5, 1)
	glazing(gl, FN, 623.5, 629, 5.5, 10, 1)
	glassDoors(gl, FS, ENTRY[1], ENTRY[2], ENTRY[3], ENTRY[4])
	-- (Level 13) the jobs' way in: the guide leads to this door before the floor inside
	WB.workEntrance(gl, V((ENTRY[1] + ENTRY[2]) / 2, FLOOR, SR.z1 - 0.5), V(0, 0, 1), "Westbridge Commercial Motors", "front doors")
	door(gl, false, STAFFDOOR[1], STAFFDOOR[2], SR.x1 - 0.35, FLOOR, STAFFDOOR[3], DOORS, "StaffDoor")

	-- the roof behind the fascia, the ceiling inside
	local rf = WB.model(m, "Roof")
	R(rf, "Roof", SI.x0, SI.z0, SI.x1, SI.z1, 15.3, 15.6, ROOFM)
	R(rf, "Ceiling", SI.x0, SI.z0, SI.x1, SI.z1, SR_CEIL, SR_CEIL + 0.15, CEILING)

	-- the canopy over the doors (navy steel, hung on two rods), a light under it; the covered walk
	-- to the shop
	local cn = WB.model(m, "Canopy")
	R(cn, "Canopy", ENTRY[1] - 2, SR.z1, ENTRY[2] + 2, SR.z1 + 3.6, 10.6, 11.1, NAVY)
	R(cn, "Edge", ENTRY[1] - 2, SR.z1 + 3.45, ENTRY[2] + 2, SR.z1 + 3.6, 10.45, 10.6, YMETAL)
	for _, x in { ENTRY[1] - 1.2, ENTRY[2] + 1.2 } do rod(cn, "TieRod", V(x, 14, SR.z1 + 0.1), V(x, 11.1, SR.z1 + 3.4), 0.12, STEEL) end
	local dl = R(cn, "Downlight", (ENTRY[1] + ENTRY[2]) / 2 - 0.6, SR.z1 + 1.4, (ENTRY[1] + ENTRY[2]) / 2 + 0.6, SR.z1 + 2.2, 10.52, 10.6, NEON)
	dl:AddTag("WestbridgeNightLight")
	lamp(dl, Enum.NormalId.Bottom, 1.0, 16)
	local lk = WB.model(m, "LinkCanopy")
	R(lk, "Canopy", LINK.x0, LINK.z0, LINK.x1, LINK.z1, 10.4, 10.8, NAVY)
	for _, z in { -740, -731 } do
		local g = R(lk, "Downlight", 646, z - 0.4, 647, z + 0.4, 10.32, 10.4, NEON)
		g:AddTag("WestbridgeNightLight")
	end
	-- wall lights on the Loop side (glow only)
	for _, z in { -739.4, -745.2 } do
		local sc = WB.model(m, "WallLight")
		R(sc, "Body", SR.x0 - 0.35, z - 0.25, SR.x0, z + 0.25, 8.6, 9.6, DARK)
		local g = R(sc, "Lens", SR.x0 - 0.4, z - 0.2, SR.x0 - 0.35, z + 0.2, 8.7, 9.5, NEON)
		g:AddTag("WestbridgeNightLight")
	end

	-- the name on the fascia: the front (the customer spaces) and the Loop side
	local fs = R(m, "NameBoard", SR.x0 + 2, SR.z1 + 0.3, SR.x1 - 2, SR.z1 + 0.34, SR_FASCIA + 0.3, SR_TOP - 0.3, { color = NAVY_C, finish = Build.Finish.Metal, collide = false })
	words(fs, FACE.S, { { "WESTBRIDGE COMMERCIAL MOTORS", WHITE_T, 0.14, 0.86 } }, 20, BRAND)
	local fw = R(m, "NameBoard", SR.x0 - 0.34, SR.z0 + 1, SR.x0 - 0.3, SR.z1 - 1, SR_FASCIA + 0.25, SR_TOP - 0.25, { color = NAVY_C, finish = Build.Finish.Metal, collide = false })
	words(fw, FACE.W, {
		{ "COMMERCIAL MOTORS", WHITE_T, 0.08, 0.6 },
		{ "SALES  ·  SERVICE  ·  PARTS", YELLOW_C, 0.66, 0.92 },
	}, 20, BRAND)
	print("[CommercialMotors] Showroom: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- The shop: a concrete block base, navy ribbed steel to the parapet, three open roll-up doors on the
-- south face, high windows on the east; steel joists under a flat roof.
----------------------------------------------------------------------------------------------------
local SH = SHOP
local SH_BASE, SH_TOP = 4, 24.5
local SHI = box(SH.x0 + 0.6, SH.x1 - 0.6, SH.z0 + 0.6, SH.z1 - 0.6) -- inside the walls
local SFS = { runsX = true, t = SH.z1, out = 1 } -- the bay doors
local SFN = { runsX = true, t = SH.z0, out = -1 }
local SFW = { runsX = false, t = SH.x0, out = -1 } -- the walk between the buildings, the Loop
local SFE = { runsX = false, t = SH.x1, out = 1 }
local SHOPDOOR = { -735, -731.5, 7.8 } -- the staff door from the covered walk: z0, z1, top
local JOISTS = { -737, -728, -719, -710 }
local SH_HOLES = { S = {}, N = {}, W = { { SHOPDOOR[1], SHOPDOOR[2], 0, SHOPDOOR[3] } }, E = {} }
for _, bx in BAYS do table.insert(SH_HOLES.S, { bx - DOOR_W / 2, bx + DOOR_W / 2, 0, DOOR_TOP }) end
for _, z in { -743, -731, -719 } do table.insert(SH_HOLES.E, { z, z + 10, 15, 20 }) end

-- A high window on the east side: translucent panels between steel mullions.
local function glazingPoly(parent, h)
	K.onFace(parent, SFE, "Panel", h[1], h[2], h[3], h[4], -0.35, -0.25, POLY)
	K.onFace(parent, SFE, "Frame", h[1], h[2], h[3], h[3] + 0.2, -0.6, 0, FRAME)
	K.onFace(parent, SFE, "Frame", h[1], h[2], h[4] - 0.2, h[4], -0.6, 0, FRAME)
	for k = 0, 4 do
		local a = h[1] + k * (h[2] - h[1]) / 4
		K.onFace(parent, SFE, "Mullion", math.max(h[1], a - 0.1), math.min(h[2], a + 0.1), h[3], h[4], -0.5, -0.1, FRAME)
	end
end

function CM.shop()
	local m = section("Shop")
	local fl = WB.model(m, "Floor")
	R(fl, "Floor", SHI.x0, SHI.z0, SHI.x1, SH.z1, 0, SHOPY, SEALED)

	local wl = WB.model(m, "Walls")
	local SPEC = {
		{ SFS, true, SH.x0, SH.x1, SH.z1 - 0.6, SH.z1, SH_HOLES.S },
		{ SFN, true, SH.x0, SH.x1, SH.z0, SH.z0 + 0.6, SH_HOLES.N },
		{ SFW, false, SH.z0 + 0.6, SH.z1 - 0.6, SH.x0, SH.x0 + 0.6, SH_HOLES.W },
		{ SFE, false, SH.z0 + 0.6, SH.z1 - 0.6, SH.x1 - 0.6, SH.x1, SH_HOLES.E },
	}
	for _, s in SPEC do
		K.wall(wl, "Block", s[2], s[3], s[4], s[5], s[6], 0, SH_BASE, s[7], BLOCK)
		K.wall(wl, "Cladding", s[2], s[3], s[4], s[5], s[6], SH_BASE, SH_TOP, s[7], RIBBED)
		local c0, c1 = s[3], s[4]
		if not s[2] then c0, c1 = SH.z0, SH.z1 end
		for _, p in K.runs(c0, c1, s[7], SH_BASE) do K.onFace(wl, s[1], "BaseCap", p[1], p[2], SH_BASE - 0.1, SH_BASE + 0.1, 0, 0.12, COPING) end
	end
	for _, c in { { SH.x0, SH.z0, SH.x1, SH.z0 + 0.6 }, { SH.x0, SH.z1 - 0.6, SH.x1, SH.z1 }, { SH.x0, SH.z0 + 0.6, SH.x0 + 0.6, SH.z1 - 0.6 }, { SH.x1 - 0.6, SH.z0 + 0.6, SH.x1, SH.z1 - 0.6 } } do
		R(wl, "Coping", c[1] - 0.15, c[2] - 0.15, c[3] + 0.15, c[4] + 0.15, SH_TOP, SH_TOP + 0.25, COPING)
	end
	-- a pale steel liner inside, above the block base (thin: what hangs on the walls stays in front)
	local LINER = { color = rgb(226, 229, 232), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
	for _, s in SPEC do
		local t0, t1 = s[6], s[6] + 0.04
		if s[1].out > 0 then t0, t1 = s[5] - 0.04, s[5] end
		local a0, a1 = s[3], s[4]
		if s[2] then a0, a1 = SHI.x0, SHI.x1 end
		K.wall(wl, "Liner", s[2], a0, a1, t0, t1, SH_BASE, 23.4, s[7], LINER)
	end
	-- the yellow band on the doors' face and the Loop side
	K.onFace(wl, SFS, "Band", SH.x0, SH.x1, 21.3, 22.5, 0, 0.12, YMETAL)
	K.onFace(wl, SFW, "Band", SH.z0, SH.z1, 21.3, 22.5, 0, 0.12, YMETAL)
	-- the east side's high windows
	for _, h in SH_HOLES.E do glazingPoly(wl, h) end

	-- the bay doors: each rolled up into its drum over the opening, its bottom bar showing, guides
	-- either side; yellow jamb guards on the piers
	local dr = WB.model(m, "BayDoors")
	for k, bx in BAYS do
		local d = WB.model(dr, "RollUpDoor", { Bay = k, Open = true, Width = DOOR_W, Height = 16 })
		local a0, a1 = bx - DOOR_W / 2, bx + DOOR_W / 2
		R(d, "Drum", a0 - 0.4, SH.z1 - 2.4, a1 + 0.4, SH.z1 - 0.6, DOOR_TOP + 0.1, DOOR_TOP + 1.9, DOORS)
		R(d, "Curtain", a0, SH.z1 - 0.95, a1, SH.z1 - 0.65, DOOR_TOP - 0.2, DOOR_TOP + 0.1, ROLLER)
		R(d, "BottomBar", a0, SH.z1 - 1.0, a1, SH.z1 - 0.6, DOOR_TOP - 0.45, DOOR_TOP - 0.2, DARK)
		for _, x in { a0 - 0.35, a1 } do R(d, "Guide", x, SH.z1 - 1.0, x + 0.35, SH.z1 - 0.6, SHOPY, DOOR_TOP + 0.1, DOORS) end
		for _, g in { { a0 - 0.8, a0 }, { a1, a1 + 0.8 } } do
			R(d, "JambGuard", g[1], SH.z1, g[2], SH.z1 + 0.4, 0, 3.6, YMETAL)
			R(d, "JambBand", g[1] - 0.02, SH.z1 + 0.38, g[2] + 0.02, SH.z1 + 0.42, 2.8, 3.2, { color = rgb(30, 30, 32), finish = Build.Finish.Metal, collide = false })
		end
		local sign = K.onFace(d, SFS, "BaySign", bx - 4.5, bx + 4.5, 17.4, 20.4, 0, 0.12, { color = rgb(26, 44, 72), finish = Build.Finish.Metal, collide = false })
		local rows = { { "BAY " .. k, WHITE_T, 0.06, if k == 3 then 0.6 else 0.94 } }
		if k == 3 then table.insert(rows, { "LIGHT DUTY", YELLOW_C, 0.64, 0.94 }) end
		words(sign, FACE.S, rows, 30, BRAND)
		station(d, "ServiceBay", k, "Shop", { BayKind = if k == 3 then "Light duty (vans and pickups)" else "Heavy (box trucks and tractors)" })
	end
	-- wall packs on the piers between the doors (two lit), one at the corner (glow only)
	for i, x in { 664.5, 680.5, 648.75 } do
		local wp = WB.model(m, "WallPack")
		R(wp, "Body", x - 0.55, SH.z1, x + 0.55, SH.z1 + 0.5, 14.2, 15.0, DARK)
		local lens = R(wp, "Lens", x - 0.45, SH.z1 + 0.05, x + 0.45, SH.z1 + 0.45, 14.12, 14.2, NEON)
		lens:AddTag("WestbridgeNightLight")
		if i <= 2 then lamp(lens, Enum.NormalId.Bottom, 1.2, 30) end
	end

	-- the staff door from the covered walk, its sign; TRUCK SERVICE on the Loop side
	door(m, false, SHOPDOOR[1], SHOPDOOR[2], SH.x0 + 0.3, SHOPY, SHOPDOOR[3], DOORS, "StaffDoor")
	R(m, "Threshold", SH.x0, SHOPDOOR[1], SHI.x0, SHOPDOOR[2], 0, 0.5, KERB) -- the walk (0.8) to the shop floor
	K.onFace(m, SFW, "DoorFrame", SHOPDOOR[1] - 0.2, SHOPDOOR[2] + 0.2, SHOPDOOR[3], SHOPDOOR[3] + 0.2, 0, 0.1, FRAME)
	board(m, "StaffSign", SH.x0 - 0.1, SHOPDOOR[2] + 0.4, SH.x0, SHOPDOOR[2] + 2.6, 5.2, 6.6, "W", {
		{ "SHOP", NAVY_C, 0.08, 0.52 },
		{ "STAFF ONLY", rgb(150, 30, 30), 0.56, 0.92 },
	}, { color = WHITE_T, finish = Build.Finish.Metal, collide = false }, 60)
	local ts = K.onFace(m, SFW, "ServiceSign", -724, -702, 16.0, 20.6, 0, 0.14, { color = rgb(26, 44, 72), finish = Build.Finish.Metal, collide = false })
	words(ts, FACE.W, {
		{ "TRUCK SERVICE", WHITE_T, 0.06, 0.66 },
		{ "3 BAYS  ·  HEAVY AND LIGHT DUTY  ·  PARTS", YELLOW_C, 0.7, 0.94 },
	}, 20, BRAND)

	-- the roof: steel joists, the deck's underside
	local rf = WB.model(m, "Roof")
	R(rf, "Deck", SHI.x0, SHI.z0, SHI.x1, SHI.z1, 23.4, 23.8, DECK)
	for _, z in JOISTS do R(rf, "Joist", SHI.x0, z - 0.25, SHI.x1, z + 0.25, 21.8, 23.4, JOIST) end
	print("[CommercialMotors] Shop: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior: the showroom's sales floor, back rooms and the service and parts counter; the shop's
-- work along the back wall, the column lifts, the two-post lift, the lights.
----------------------------------------------------------------------------------------------------
-- A partition from the floor to the ceiling, 0.25 thick, centred on `c`.
local function partition(parent, alongX, a0, a1, c, holes, look)
	K.wall(parent, "Partition", alongX, a0, a1, c - 0.125, c + 0.125, FLOOR, SR_CEIL, holes or {}, look or LINING)
end

-- A screen (dark glass, lettering) on face `face`.
local function tv(parent, name, x0, z0, x1, z1, y0, y1, face, rows)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, SCREEN)
	words(s, FACE[face], rows, 40, BRAND)
	return s
end

-- A counter: a dark kick, a body, a stone top (h high), standing on `y` (default the showroom floor).
local function counter(parent, name, x0, z0, x1, z1, h, body, top, y)
	y = y or FLOOR
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, y, y + 0.4, DARK)
	R(m, "Body", x0, z0, x1, z1, y + 0.4, y + h - 0.2, body or NAVYL)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, y + h - 0.2, y + h, top or QUARTZ)
	return m
end

-- A desk: a top on two panel ends (the ends across the shorter side).
local function desk(parent, x0, z0, x1, z1, h)
	local m = WB.model(parent, "Desk")
	R(m, "Top", x0, z0, x1, z1, FLOOR + h - 0.2, FLOOR + h, OAK)
	if (z1 - z0) > (x1 - x0) then
		for _, z in { z0 + 0.2, z1 - 0.4 } do R(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, FLOOR, FLOOR + h - 0.2, DARK) end
	else
		for _, x in { x0 + 0.2, x1 - 0.4 } do R(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, FLOOR, FLOOR + h - 0.2, DARK) end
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
			local lk = if (seed + i + j) % 3 == 0 then KRAFT else { color = PARTS[(seed + i * 2 + j) % #PARTS + 1], finish = { material = Enum.Material.SmoothPlastic } }
			if alongX then R(m, "Parts", s0, z0 + 0.15, s1, z1 - 0.15, sy + 0.1, sy + 0.1 + hh, lk) else R(m, "Parts", x0 + 0.15, s0, x1 - 0.15, s1, sy + 0.1, sy + 0.1 + hh, lk) end
		end
	end
	return m
end

-- A chair (the conference chair) at `at` facing `dir`.
local function chair(parent, x, z, dir)
	return EK.prop(parent, "CateringConferenceChair", V(x, FLOOR, z), dir, nil, "soft")
end

local function salesFloor(m)
	local sf = WB.model(m, "SalesFloor")
	-- two sales desks (the salesperson north of the desk, two customers south), an aisle 3.6 wide
	-- between them and the back rooms' doors
	local DZ = -732
	for i, x in { 617.5, 625 } do
		local d = desk(sf, x - 2.5, DZ - 1.25, x + 2.5, DZ + 1.25, 2.6)
		R(d, "Monitor", x - 0.9, DZ - 0.9, x + 0.9, DZ - 0.75, FLOOR + 2.9, FLOOR + 4.1, DARK)
		R(d, "Stand", x - 0.15, DZ - 1.05, x + 0.15, DZ - 0.8, FLOOR + 2.6, FLOOR + 2.9, DARK)
		R(d, "Keyboard", x - 0.7, DZ - 0.1, x + 0.7, DZ + 0.4, FLOOR + 2.6, FLOOR + 2.66, DARK)
		R(d, "Brochures", x + 1.4, DZ + 0.3, x + 2.2, DZ + 0.9, FLOOR + 2.6, FLOOR + 2.75, { color = NAVY_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false })
		chair(sf, x, DZ - 2.4, V(0, 0, 1))
		for _, cx in { x - 1.2, x + 1.2 } do chair(sf, cx, DZ + 2.6, V(0, 0, -1)) end
		station(d, "SalesDesk", i, "Sales")
	end
	-- the lounge by the windows: a sofa, a low table, two armchairs (a way past them to the coffee),
	-- plants
	local lg = WB.model(sf, "Lounge")
	EK.prop(lg, "Sofa", V(603.3, FLOOR, -729.6), V(1, 0, 0), nil, "solid")
	R(lg, "LowTable", 605.2, -731.1, 607, -728.1, FLOOR + 1.3, FLOOR + 1.45, OAK)
	R(lg, "TableBase", 605.6, -730.7, 606.6, -728.5, FLOOR, FLOOR + 1.3, DARK)
	for _, z in { -731.6, -727.6 } do EK.prop(lg, "Armchair", V(608.8, FLOOR, z), V(-1, 0, 0), nil, "solid") end
	for _, q in { { 622.3, -726.9 }, { 629.8, -726.9 } } do EK.prop(lg, "HousePlant", V(q[1], FLOOR, q[2]), V(0, 0, 1), nil, "soft") end
	-- the coffee station and the screen on the back rooms' wall
	local cs = counter(sf, "CoffeeStation", 602, BACKZ + 0.125, 606, BACKZ + 1.8, 3.1)
	EK.prop(cs, "TCCoffeeBrewer", V(603.2, FLOOR + 3.1, BACKZ + 0.95), V(0, 0, 1), nil, "tiny")
	R(cs, "Cups", 604.6, BACKZ + 0.6, 605.4, BACKZ + 1.2, FLOOR + 3.1, FLOOR + 3.7, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic }, collide = false })
	station(cs, "CoffeeStation", 1, "Sales")
	tv(sf, "Screen", 606.6, BACKZ + 0.125, 610.6, BACKZ + 0.2, FLOOR + 4.6, FLOOR + 6.9, "S", {
		{ "WESTBRIDGE COMMERCIAL MOTORS", YELLOW_C, 0.12, 0.36 },
		{ "Fleet sales  ·  Truck service  ·  Parts", WHITE_T, 0.48, 0.66 },
	})
	-- the range board on the front wall (no prices)
	board(sf, "RangeBoard", 624.2, SI.z1 - 0.25, 631.2, SI.z1 - 0.15, FLOOR + 3.6, FLOOR + 9.4, "N", {
		{ "OUR RANGE", YELLOW_C, 0.06, 0.22 },
		{ "Work pickups  ·  Vans", WHITE_T, 0.3, 0.44 },
		{ "Box trucks  ·  Refrigerated", WHITE_T, 0.48, 0.62 },
		{ "Day cabs  ·  Sleepers  ·  Trailers", WHITE_T, 0.66, 0.8 },
		{ "Ask about fleet accounts", rgb(200, 206, 214), 0.86, 0.96 },
	}, nil, 40)
	-- a brochure stand by the doors
	R(sf, "BrochureStand", 617.4, SI.z1 - 0.7, 618.9, SI.z1 - 0.1, FLOOR, FLOOR + 4.6, DARK)
	for k, c in { NAVY_C, YELLOW_C, rgb(200, 60, 50) } do R(sf, "Brochure", 617.55 + (k - 1) * 0.45, SI.z1 - 0.78, 617.9 + (k - 1) * 0.45, SI.z1 - 0.7, FLOOR + 3.2, FLOOR + 4.2, { color = c, finish = { material = Enum.Material.SmoothPlastic }, collide = false }) end
	-- ceiling lights (two lit)
	for i, q in { { 610, -731.5 }, { 621, -731.5 }, { 627, -728 }, { 604.5, -728 } } do
		local p = panel(sf, q[1], q[2], 2.4, 1.2, SR_CEIL)
		if i <= 2 then lamp(p, nil, 0.9, 24) end
	end
end

local function backRooms(m)
	local br = WB.model(m, "BackRooms")
	-- the front wall of the back rooms and the walls between them
	partition(br, true, SI.x0, 631, BACKZ, { { 610.6, 613.4, FLOOR, 8.6 }, { 617, 620, FLOOR, 8.6 }, { 627.7, 630.7, FLOOR, 8.6 } })
	for _, x in { 614, 621.5, 631 } do partition(br, false, SI.z0, BACKZ - 0.125, x) end
	-- the office: the fleet sales manager's desk, two chairs, a filing cabinet, the accounts board
	local of = WB.model(br, "Office")
	R(of, "Floor", SI.x0, SI.z0, 613.875, BACKZ - 0.125, FLOOR - 0.05, FLOOR, CARPET)
	door(of, true, 610.6, 613.4, BACKZ, FLOOR, 8.6, DOORW, "OfficeDoor")
	local dk = desk(of, 604, -743, 609, -740.6, 2.6)
	R(dk, "Monitor", 605.6, -742.8, 607.4, -742.65, FLOOR + 2.9, FLOOR + 4.1, DARK)
	station(dk, "Office", 1, "Office", { Role = "Fleet sales manager" })
	chair(of, 606.5, -744.2, V(0, 0, 1))
	for _, x in { 605.3, 607.7 } do chair(of, x, -739.2, V(0, 0, -1)) end
	R(of, "FilingCabinet", 611.9, SI.z0 + 0.1, 613.7, SI.z0 + 2, FLOOR, FLOOR + 4.4, { color = rgb(120, 126, 130), finish = Build.Finish.Metal })
	board(of, "AccountsBoard", 613.75, -744.2, 613.875, -738.6, FLOOR + 3.8, FLOOR + 7.2, "W", {
		{ "FLEET ACCOUNTS", NAVY_C, 0.08, 0.3 },
		{ "Orders  ·  Deliveries  ·  Service plans", GREY_T, 0.4, 0.58 },
	}, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic } }, 40)
	lamp(panel(of, 607.8, -741.2, 2.4, 1.2, SR_CEIL), nil, 0.8, 18)
	-- the restroom (one, accessible)
	local rr = WB.model(br, "Restroom")
	R(rr, "Floor", 614.125, SI.z0, 621.375, BACKZ - 0.125, FLOOR - 0.05, FLOOR, WTILE)
	door(rr, true, 617, 620, BACKZ, FLOOR, 8.6, DOORW, "Door")
	EK.prop(rr, "SawyerToilet", V(615.6, FLOOR, SI.z0 + 1.45), V(0, 0, 1), nil, "solid")
	R(rr, "GrabBar", 614.125, -744.2, 614.275, -740.8, FLOOR + 2.8, FLOOR + 3.0, STEEL)
	R(rr, "GrabBar", 616.6, SI.z0, 619.4, SI.z0 + 0.15, FLOOR + 2.8, FLOOR + 3.0, STEEL)
	EK.prop(rr, "SawyerVanity", V(620.3, FLOOR, -741.2), V(-1, 0, 0), nil, "solid")
	R(rr, "Mirror", 621.315, -742.4, 621.375, -740, FLOOR + 4.2, FLOOR + 7.2, MIRROR)
	R(rr, "HandDryer", 621.175, -738.8, 621.375, -738.1, FLOOR + 3.6, FLOOR + 4.6, STEEL)
	board(rr, "Sign", 620.3, BACKZ + 0.125, 621.3, BACKZ + 0.2, FLOOR + 5, FLOOR + 6.2, "S", { { "RESTROOM", WHITE_T, 0.2, 0.8 } }, SIGNBLUE, 60)
	lamp(panel(rr, 617.8, -741, 2, 1.2, SR_CEIL), nil, 0.7, 14)
	station(rr, "Restroom", 1, "Restroom")
	-- the staff room: a table and chairs, a counter with a sink, a fridge
	local sr = WB.model(br, "StaffRoom")
	R(sr, "Floor", 621.625, SI.z0, 630.875, BACKZ - 0.125, FLOOR - 0.05, FLOOR, VINYL)
	door(sr, true, 627.7, 630.7, BACKZ, FLOOR, 8.6, DOORW, "Door")
	EK.prop(sr, "DiningSet", V(624.4, FLOOR, -741.4), V(0, 0, 1), nil, "solid")
	counter(sr, "Counter", 629, SI.z0, 630.875, -741.2, 3.1, { color = rgb(236, 236, 232), finish = { material = Enum.Material.SmoothPlastic } })
	R(sr, "Sink", 629.4, -743.4, 630.5, -742.4, FLOOR + 3.0, FLOOR + 3.12, STEEL)
	EK.prop(sr, "CateringMiniFridge", V(628.0, FLOOR, -744.4), V(0, 0, 1), nil, "solid")
	board(sr, "Notices", 621.625, -740.4, 621.75, -737.8, FLOOR + 4.2, FLOOR + 6.4, "E", { { "NOTICES", NAVY_C, 0.08, 0.3 } }, { color = rgb(196, 168, 120), finish = { material = Enum.Material.Cardboard } }, 40)
	lamp(panel(sr, 626.2, -741.2, 2, 1.2, SR_CEIL), nil, 0.7, 14)
	station(sr, "StaffRoom", 1, "StaffRoom")
end

local function partsCounter(m)
	local pc = WB.model(m, "ServiceAndParts")
	local c = counter(pc, "ServiceCounter", 633, -741, 635.2, -729.5, 3.6)
	for k, z in { -738, -733 } do
		EK.prop(c, "TCPosTerminal", V(634.4, FLOOR + 3.6, z), V(-1, 0, 0), nil, "tiny")
		station(R(c, "ServicePoint", 631, z - 1.5, 633, z + 1.5, FLOOR, FLOOR + 6, GHOST), "ServiceCounter", k, "Service", { Service = if k == 1 then "Parts" else "Service" })
	end
	local hs = R(pc, "HangingSign", 633.95, -739.5, 634.25, -731, 9.4, 11.2, NAVY)
	words(hs, FACE.W, { { "SERVICE & PARTS", WHITE_T, 0.14, 0.86 } }, 40, BRAND)
	for _, z in { -738.5, -732 } do R(pc, "Hanger", 634.05, z - 0.03, 634.15, z + 0.03, 11.2, SR_CEIL, STEEL) end
	station(shelving(pc, "PartsShelving", SI.x1 - 2, -744.6, SI.x1, -731.6, FLOOR, 8, 5, 1), "Parts", 1, "Parts")
	station(shelving(pc, "PartsShelving", 636, SI.z0, 642, SI.z0 + 2, FLOOR, 8, 5, 4), "Parts", 2, "Parts")
	R(pc, "Stool", 637.4, -737.4, 638.6, -736.2, FLOOR, FLOOR + 2.6, DARK)
	lamp(panel(pc, 637.5, -735, 2.4, 1.2, SR_CEIL), nil, 0.9, 22)
	panel(pc, 637.5, -728.5, 2.4, 1.2, SR_CEIL)
end

-- The shop's pieces (standing on the shop's floor).
local YLIFT = { color = rgb(236, 186, 30), finish = Build.Finish.Metal }
local BENCHSTEEL = { color = rgb(64, 72, 82), finish = Build.Finish.Metal }

local function workbench(parent, x0, x1, n)
	local m = WB.model(parent, "Workbench")
	local y, z0, z1 = SHOPY, SHI.z0 + 0.1, SHI.z0 + 2.6
	R(m, "Top", x0, z0, x1, z1, y + 3.0, y + 3.25, BUTCHER)
	R(m, "Rail", x0, z1 - 0.15, x1, z1, y + 2.6, y + 3.0, BENCHSTEEL)
	for _, x in { x0 + 0.1, x1 - 0.35 } do R(m, "Leg", x, z0 + 0.1, x + 0.25, z1 - 0.1, y, y + 3.0, BENCHSTEEL) end
	R(m, "Shelf", x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y + 0.6, y + 0.75, BENCHSTEEL)
	R(m, "ViseBody", x1 - 1.4, z1 - 0.9, x1 - 0.6, z1 + 0.1, y + 3.25, y + 3.85, { color = rgb(40, 70, 120), finish = Build.Finish.Metal })
	R(m, "ViseJaw", x1 - 1.4, z1 + 0.1, x1 - 0.6, z1 + 0.35, y + 3.35, y + 3.85, { color = rgb(40, 70, 120), finish = Build.Finish.Metal })
	R(m, "ViseHandle", x1 - 1.05, z1 + 0.35, x1 - 0.95, z1 + 1.0, y + 3.55, y + 3.65, STEEL)
	R(m, "Pegboard", x0, SHI.z0, x1, SHI.z0 + 0.08, y + 4.2, y + 8.2, { color = rgb(196, 170, 130), finish = { material = Enum.Material.Wood } })
	for k = 1, 5 do
		local x = x0 + 0.6 + (k - 1) * (x1 - x0 - 1.2) / 4
		R(m, "Tool", x - 0.08, SHI.z0 + 0.08, x + 0.08, SHI.z0 + 0.16, y + 5.2 + (k % 2) * 0.4, y + 7.0, DARK)
	end
	EK.prop(m, "TradeWrench", V(x0 + 1.2, y + 3.25, z0 + 1.4), V(1, 0, 0), nil, "tiny", 1.2)
	EK.prop(m, "TradeToolbox", V(x0 + 2.8, y + 3.25, z0 + 1.0), V(0, 0, 1), nil, "tiny")
	local sl = R(m, "BenchLight", x0 + 0.5, SHI.z0 + 0.1, x1 - 0.5, SHI.z0 + 0.5, y + 8.4, y + 8.6, NEON)
	sl.CanQuery = false
	return station(m, "Workbench", n, "Shop")
end

-- A mobile column lift parked: its base and forks to the front (+z), the yellow column at the back.
local function columnLift(parent, cx, z0, n)
	local m = WB.model(parent, "ColumnLift", { Kind = "Mobile column lift (one of a set of four)" })
	local y = SHOPY
	R(m, "Base", cx - 1.5, z0, cx + 1.5, z0 + 2.2, y + 0.25, y + 0.75, YLIFT)
	for _, x in { cx - 1.5, cx + 0.95 } do R(m, "Fork", x, z0 + 2.2, x + 0.55, z0 + 3.5, y + 0.2, y + 0.5, YLIFT) end
	for _, x in { cx - 1.35, cx + 1.35 } do Build.part(m, "Wheel", V(0.3, 0.55, 0.55), CFrame.new(x, y + 0.275, z0 + 0.5), { color = rgb(30, 30, 32), shape = Enum.PartType.Cylinder }) end
	R(m, "Column", cx - 0.7, z0 + 0.2, cx + 0.7, z0 + 1.6, y + 0.75, y + 10.5, YLIFT)
	R(m, "Cap", cx - 0.8, z0 + 0.1, cx + 0.8, z0 + 1.7, y + 10.5, y + 10.75, DARK)
	R(m, "Carriage", cx - 1.0, z0 + 1.6, cx + 1.0, z0 + 2.2, y + 0.8, y + 2.6, DARK)
	R(m, "ControlBox", cx + 0.7, z0 + 0.4, cx + 1.25, z0 + 1.4, y + 4.0, y + 5.6, DARK)
	R(m, "Screen", cx + 1.25, z0 + 0.6, cx + 1.28, z0 + 1.2, y + 4.8, y + 5.3, { color = rgb(60, 140, 90), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	return station(m, "ColumnLift", n, "Shop")
end

-- The light-duty bay's two-post lift: posts either side of the bay, an overhead beam, arms folded.
local function twoPostLift(parent, bx, zc)
	local m = WB.model(parent, "TwoPostLift", { Kind = "Two-post lift (vans and pickups)", Capacity = "Light duty" })
	local y = SHOPY
	local GREYP = { color = rgb(70, 78, 88), finish = Build.Finish.Metal }
	for s, x in { bx - 6.4, bx + 6.4 } do
		R(m, "BasePlate", x - 1.0, zc - 1.2, x + 1.0, zc + 1.2, y, y + 0.1, GREYP)
		R(m, "Post", x - 0.7, zc - 0.7, x + 0.7, zc + 0.7, y + 0.1, y + 12.4, GREYP)
		local inward = if s == 1 then 1 else -1
		R(m, "Carriage", x + inward * 0.7 - 0.35, zc - 0.8, x + inward * 0.7 + 0.35, zc + 0.8, y + 0.5, y + 2.6, YLIFT)
		for _, dz in { -1, 1 } do
			local x0 = x + inward * 1.05
			R(m, "Arm", x0 - 0.25, zc + dz * 0.6, x0 + 0.25, zc + dz * 3.8, y + 0.55, y + 0.85, YLIFT)
			R(m, "Pad", x0 - 0.35, zc + dz * 3.3 - 0.35, x0 + 0.35, zc + dz * 3.3 + 0.35, y + 0.85, y + 1.0, DARK)
		end
	end
	R(m, "Beam", bx - 7.1, zc - 0.5, bx + 7.1, zc + 0.5, y + 12.4, y + 13.0, GREYP)
	R(m, "ControlBox", bx + 6.4 - 0.5, zc + 0.7, bx + 6.4 + 0.5, zc + 1.05, y + 4.2, y + 5.6, DARK)
	return station(m, "VehicleLift", 3, "Shop")
end

local function shopFloor(m)
	local sh = WB.model(m, "ShopFloor")
	local y = SHOPY
	-- the floor's lines: the bays' dividers, the line of the work zone along the back, drains
	for _, x in { 664.5, 680.5 } do R(sh, "BayLine", x - 0.15, -737.5, x + 0.15, SH.z1 - 0.6, y, y + 0.02, YPAINT) end
	R(sh, "WorkZoneLine", SHI.x0, -737.65, SHI.x1, -737.35, y, y + 0.02, YPAINT)
	for _, bx in BAYS do R(sh, "TrenchDrain", bx - 6.5, SH.z1 - 3.2, bx + 6.5, SH.z1 - 2.6, y, y + 0.01, GRATE) end
	-- along the back wall: bench, tool chest, compressor, four column lifts, the tyre rack, bench,
	-- tool chest, drums on a spill pallet
	local bk = WB.model(sh, "BackWall")
	workbench(bk, 648.8, 654.8, 1)
	station(EK.prop(bk, "CMToolChest", V(656.9, y, -743.9), V(0, 0, 1), nil, "solid"), "ToolChest", 1, "Shop")
	EK.prop(bk, "CMAirCompressor", V(660.1, y, -743.9), V(0, 0, 1), nil, "solid")
	for i, x in { 663.4, 666.8, 670.2, 673.6 } do columnLift(bk, x, SHI.z0 + 0.2, i) end
	local tr = WB.model(bk, "TyreRack")
	for _, z in { SHI.z0 + 0.4, SHI.z0 + 2.4 } do R(tr, "Rail", 675.6, z, 680.4, z + 0.3, y + 0.35, y + 0.6, BENCHSTEEL) end
	for _, x in { 675.6, 680.1 } do R(tr, "Upright", x, SHI.z0 + 0.4, x + 0.3, SHI.z0 + 2.7, y, y + 3.6, BENCHSTEEL) end
	for _, x in { 676.6, 678.0, 679.4 } do EK.prop(tr, "CMTruckTyre", V(x, y + 0.3, SHI.z0 + 1.7), V(1, 0, 0), nil, "solid") end
	workbench(bk, 680.8, 686.8, 2)
	station(EK.prop(bk, "CMToolChest", V(688.9, y, -743.9), V(0, 0, 1), nil, "solid"), "ToolChest", 2, "Shop")
	R(bk, "SpillPallet", 690.9, SHI.z0 + 0.2, 695.6, SHI.z0 + 2.8, y, y + 0.6, YLIFT)
	R(bk, "PalletGrate", 691.0, SHI.z0 + 0.3, 695.5, SHI.z0 + 2.7, y + 0.6, y + 0.62, GRATE)
	for _, x in { 692.1, 694.4 } do EK.prop(bk, "CMOilDrum", V(x, y + 0.62, SHI.z0 + 1.5), V(0, 0, 1), nil, "solid") end
	-- the light-duty bay's lift
	twoPostLift(sh, BAYS[3], -721.8)
	-- the foreman's desk and the work orders by the staff door; safety on the west wall
	local fd = WB.model(sh, "ForemanDesk")
	R(fd, "Cabinet", SHI.x0, -741.5, SHI.x0 + 1.7, -738.6, y, y + 3.4, BENCHSTEEL)
	R(fd, "Top", SHI.x0, -741.6, SHI.x0 + 1.9, -738.5, y + 3.4, y + 3.6, BUTCHER)
	R(fd, "Monitor", SHI.x0 + 0.2, -740.8, SHI.x0 + 0.35, -739.3, y + 3.8, y + 5.0, DARK)
	board(fd, "WorkOrders", SHI.x0, -741.6, SHI.x0 + 0.08, -738.5, y + 5.6, y + 8.4, "E", {
		{ "WORK ORDERS", NAVY_C, 0.06, 0.24 },
		{ "Bay 1  ·  Bay 2  ·  Bay 3", GREY_T, 0.34, 0.5 },
	}, { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic } }, 40)
	station(fd, "ForemanDesk", 1, "Shop")
	Build.part(sh, "FireExtinguisher", V(1.6, 0.6, 0.6), CFrame.new(SHI.x0 + 0.35, y + 4.6, -736.2) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(196, 30, 30), shape = Enum.PartType.Cylinder })
	R(sh, "FirstAid", SHI.x0, -730.4, SHI.x0 + 0.35, -729.2, y + 4.6, y + 6.0, { color = rgb(40, 140, 80), finish = Build.Finish.Metal })
	board(sh, "SafetyBoard", SHI.x0, -728.4, SHI.x0 + 0.08, -722.4, y + 6.0, y + 9.0, "E", {
		{ "SAFETY FIRST", rgb(170, 30, 30), 0.08, 0.36 },
		{ "Eye protection  ·  Chock every wheel  ·  Lift points only", GREY_T, 0.46, 0.8 },
	}, { color = rgb(250, 230, 120), finish = { material = Enum.Material.SmoothPlastic } }, 40)
	-- exhaust reels over each bay (hoses beside a truck's stack), high-bay lights (one lit a bay)
	for k, bx in BAYS do
		local ex = WB.model(sh, "ExhaustReel")
		local x = bx - 6.3 -- clear of a truck's mirrors
		Build.part(ex, "Reel", V(1.4, 1.3, 1.3), CFrame.new(x, 21.1, -728), { color = rgb(220, 40, 40), shape = Enum.PartType.Cylinder })
		WB.disc(ex, "Hose", V(x, 0, -728), 0.22, 11.2, 20.5, { color = rgb(30, 30, 32), finish = { material = Enum.Material.Fabric }, collide = false })
		WB.disc(ex, "Nozzle", V(x, 0, -728), 0.4, 10.4, 11.2, { color = DARK.color, finish = DARK.finish, collide = false })
		for _, z in { -728, -710 } do
			local hb = WB.model(sh, "HighBay")
			R(hb, "Rod", bx - 0.05, z - 0.05, bx + 0.05, z + 0.05, 20.9, 21.8, STEEL)
			WB.disc(hb, "Housing", V(bx, 0, z), 0.9, 20.3, 20.9, DARK)
			local lens = WB.disc(hb, "Lens", V(bx, 0, z), 0.8, 20.24, 20.3, NEON)
			if z == -728 then lamp(lens, Enum.NormalId.Bottom, 1.6, 34) end
		end
		station(R(sh, "BayPoint", bx - 7, -736, bx + 7, SH.z1 - 1, y, y + 6, GHOST), "ServiceBay", k, "Shop")
	end
end

function CM.interior()
	local m = section("Interior")
	salesFloor(m)
	backRooms(m)
	partsCounter(m)
	shopFloor(m)
	print("[CommercialMotors] Interior: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Lights: two flood poles in the south strip, their heads over the display pad.
----------------------------------------------------------------------------------------------------
local function floodPole(parent, x, z, y, arm, lit)
	local m = WB.model(parent, "FloodPole", { Lit = lit == true })
	WB.disc(m, "Footing", V(x, 0, z), 0.6, y - 0.05, y + 1.2, KERB)
	WB.disc(m, "Pole", V(x, 0, z), 0.26, y + 1.2, 24, POLE)
	WB.disc(m, "PoleCap", V(x, 0, z), 0.3, 24, 24.15, POLE)
	local tip = V(x, 23.5, z) + arm * 3.4
	rod(m, "Arm", V(x, 23.5, z), tip, 0.22, POLE)
	R(m, "Head", tip.X - 0.85, tip.Z - 0.85, tip.X + 0.85, tip.Z + 0.85, 23.2, 23.6, POLE)
	local lens = R(m, "Lens", tip.X - 0.72, tip.Z - 0.72, tip.X + 0.72, tip.Z + 0.72, 23.14, 23.2, NEON)
	lens:AddTag("WestbridgeNightLight")
	if lit then lamp(lens, Enum.NormalId.Bottom, 1.4, 44) end
	return m
end

function CM.lights()
	local m = section("Lights")
	for _, x in { 630, 670 } do floodPole(m, x, PAD.z1 + 2.2, 0.18, V(0, 0, -1), true) end
	print("[CommercialMotors] Lights: 2 flood poles over the display pad")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the pylon on its island by the driveway (read from the Loop both ways), the accessible
-- space's sign, a stand by every vehicle on show (its kind; no prices).
----------------------------------------------------------------------------------------------------
-- A sign on a round post at (x, z) standing on `y`: a panel w x h, its bottom at `bottom`, facing
-- `facing`, `rows` on its face.
local function postSign(parent, name, x, z, y, w, h, bottom, facing, look, rows)
	local m = WB.model(parent, name)
	WB.disc(m, "Post", V(x, 0, z), 0.1, y - 0.1, bottom + h - 0.1, POLE)
	local c = V(x, bottom + h / 2, z) + facing * 0.16
	local p = Build.part(m, "Panel", V(w, h, 0.08), CFrame.lookAt(c, c + facing), look)
	words(p, Enum.NormalId.Front, rows, 80, ROADF)
	return m, p
end

local function pylon(parent)
	local m = WB.model(parent, "Pylon")
	local cx, cz = 605, (ISLAND.z0 + ISLAND.z1) / 2
	local z0, z1 = cz - 0.8, cz + 0.8
	R(m, "Base", cx - 1.6, cz - 1.6, cx + 1.6, cz + 1.6, 0.65, 3.6, BLOCK)
	R(m, "BaseCap", cx - 1.75, cz - 1.75, cx + 1.75, cz + 1.75, 3.6, 3.8, COPING)
	R(m, "Column", cx - 0.8, z0, cx + 0.8, z1, 3.8, 16.2, NAVY)
	local cab = R(m, "Cabinet", cx - 5.8, z0, cx + 5.8, z1, 16.2, 30.2, NAVY)
	R(m, "TopTrim", cx - 5.9, z0 - 0.05, cx + 5.9, z1 + 0.05, 29.85, 30.25, YMETAL)
	R(m, "BottomTrim", cx - 5.9, z0 - 0.05, cx + 5.9, z1 + 0.05, 16.15, 16.5, YMETAL)
	for _, f in { "N", "S" } do
		local g = words(cab, FACE[f], {
			{ "WESTBRIDGE", WHITE_T, 0.06, 0.15 },
			{ "COMMERCIAL", WHITE_T, 0.56, 0.72 },
			{ "MOTORS", YELLOW_C, 0.74, 0.92 },
		}, 30, BRAND)
		g.LightInfluence = 0 -- lit from within
		-- the truck mark (white): the box, the cab with its window, the wheels
		local zf, t = if f == "N" then z0 - 0.06 else z1, 0.06
		local function mark(name, x0, x1, y0, y1, look) return R(m, name, x0, zf, x1, zf + t, y0, y1, look) end
		local WHITEM = { color = WHITE_T, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
		mark("TruckBox", cx - 3.9, cx + 1.3, 23.6, 27.2, WHITEM)
		mark("TruckCab", cx + 1.5, cx + 3.9, 23.6, 26.0, WHITEM)
		mark("TruckWindow", cx + 2.3, cx + 3.6, 24.9, 25.7, { color = NAVY_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false })
		for _, x in { cx - 2.6, cx + 2.6 } do
			Build.part(m, "TruckWheel", V(0.08, 1.5, 1.5), CFrame.new(x, 23.5, zf + t / 2) * CFrame.Angles(0, math.pi / 2, 0), { color = WHITE_T, shape = Enum.PartType.Cylinder, collide = false, shadow = false })
		end
	end
	return station(m, "Pylon", nil, "Signs")
end

-- A spec stand at the side of a vehicle on show: a post and a tilted card (the vehicle's kind).
-- Its label is `Shows`, never `Vehicle`: JobService's detailing takes any model with `Vehicle` as a car.
local function specStand(parent, x, z, facing, title, line)
	local m = WB.model(parent, "SpecStand", { Shows = title })
	WB.disc(m, "Foot", V(x, 0, z), 0.45, WALKY, WALKY + 0.08, DARK)
	WB.disc(m, "Post", V(x, 0, z), 0.07, WALKY + 0.08, WALKY + 3.0, STEEL)
	local c = V(x, WALKY + 3.35, z) + facing * 0.05
	local p = Build.part(m, "Card", V(2.2, 1.3, 0.06), CFrame.lookAt(c, c + facing) * CFrame.Angles(math.rad(25), 0, 0), CARD)
	words(p, Enum.NormalId.Front, {
		{ title, NAVY_C, 0.1, 0.52, font = BRAND },
		{ line, GREY_T, 0.6, 0.86 },
	}, 60)
	return station(m, "VehicleOnShow", nil, "Sales")
end

function CM.signs()
	local m = section("Signs")
	pylon(m)
	postSign(m, "AccessibleSign", 600, -718, BED_Y, 1.6, 2.2, BED_Y + 4.6, V(0, 0, 1), SIGNBLUE, {
		{ "ACCESSIBLE", WHITE_T, 0.1, 0.4 },
		{ "PARKING", WHITE_T, 0.42, 0.68 },
		{ "Van accessible", WHITE_T, 0.74, 0.92 },
	})
	-- the stands: row 1 on its south side, rows 2 and 3 on their north sides, each facing the gap
	-- between rows where people walk
	for _, s in SHOW do
		local on = shown(s) ~= nil
		local x, z, facing
		if s.row == 1 then
			x, z, facing = s.x0 + 4, s.z1 - 0.6, V(0, 0, 1)
		elseif s.row == 2 then
			x, z, facing = s.x1 - 4, s.z0 + 0.6, V(0, 0, -1)
		else
			x, z, facing = s.x0 + 4, s.z0 + 0.6, V(0, 0, -1)
		end
		specStand(m, x, z, facing, string.upper(s.kind), if on then "Ask in the showroom" else "Arriving soon")
	end
	print(string.format("[CommercialMotors] Signs: the pylon, the accessible-parking sign, %d stands", #SHOW))
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles: one of each on the display pad, facing the Loop. Library models only (the builders
-- make no vehicles); a space whose model is not approved yet stays empty.
----------------------------------------------------------------------------------------------------
local function showVehicle(parent, s, name)
	local src
	if s.traffic then
		local vs = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
		src = vs and vs:FindFirstChild(name)
	else
		local A = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
		src = A and A:FindFirstChild(name)
	end
	if not src then
		warn("[CommercialMotors] missing the library's " .. name)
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
	if s.paint then
		local paintable = false
		for _, d in v:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("Paint") then
				paintable = true
				break
			end
		end
		if paintable then
			VK.paint(v, s.paint)
		elseif s.paint ~= "White" then
			-- (the academy's day cab is one textured mesh with no paint panels: it stays as the
			-- academy made it, white, and the approved colour waits in PaintWanted, as VK.paint keeps
			-- it for a body without a mask)
			v:SetAttribute("PaintWanted", s.paint)
		end
	end
	-- its front (the pivot's -Z) to the Loop, its lowest point on the pad, centred in its space
	local at = V(s.cx, 0, s.cz)
	v:PivotTo(CFrame.lookAt(at, at + V(-1, 0, 0)))
	local cf, size = v:GetBoundingBox()
	v:PivotTo(v:GetPivot() + V(s.cx - cf.Position.X, WALKY - (cf.Position.Y - size.Y / 2), s.cz - cf.Position.Z))
	v.Name = name
	v:SetAttribute("Vehicle", s.kind)
	v:SetAttribute("OnShow", true)
	v:SetAttribute("Operational", false)
	v:SetAttribute("Livery", "None")
	v.Parent = parent
	if s.traffic then -- one invisible box collides (as the Travel Center's pickup)
		cf, size = v:GetBoundingBox()
		local col = Build.part(v, "Collider", V(size.X - 1.3, size.Y - 1.0, size.Z - 0.6), cf * CFrame.new(0, 0.2, 0), { transparency = 1, collide = true, shadow = false })
		col.CanQuery = false
	end
	return v
end

function CM.vehicles()
	local m = section("Vehicles")
	local placed, waiting = 0, {}
	for _, s in SHOW do
		local name = shown(s)
		if name and showVehicle(m, s, name) then
			placed += 1
		else
			table.insert(waiting, s.kind)
		end
	end
	print(string.format("[CommercialMotors] Vehicles: %d on show; empty: %s", placed, if #waiting > 0 then table.concat(waiting, ", ") else "none"))
	return m
end

----------------------------------------------------------------------------------------------------
local SECTIONS = {
	Site = CM.site,
	Showroom = CM.showroom,
	Shop = CM.shop,
	Interior = CM.interior,
	Lights = CM.lights,
	Signs = CM.signs,
	Vehicles = CM.vehicles,
}

function CM.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[CommercialMotors] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return CM
