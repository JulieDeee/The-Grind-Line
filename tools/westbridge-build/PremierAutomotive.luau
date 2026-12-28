--!nocheck
-- (Milestone 12.7) Premier Automotive: Motor Row's seventh business (lot 2, x 204..285, z -597..-456,
-- on Gateway Drive). Construction approved 2026-12-18 (docs/world/MOTOR_ROW_PLAN.md, step 7, picture
-- 27): the glass showroom (67 x 44) with its travertine end wall under the floating white roof blade,
-- the black granite monument sign, the red maple, ornamental grasses and clipped hedging. 4 cars on
-- show along Gateway Drive (nose to the street), the turntable podium on the display plaza (ready to
-- turn, not turning), two cars on lit plinths inside (side-on to the glass), the handover bay inside
-- the vehicle door, 6 customer spaces (one accessible, straight across the plaza from the doors).
-- Cars and SUVs only; the displays are reserved for the premium sedan and premium SUV (until the
-- vehicle library has them, its sedan and SUV stand in, marked StandIn).
-- The layout is tools/westbridge-plan/motor-row-plan.luau's PA, checked by motor-row-premier.luau.
--
-- Sections, in Workspace.Westbridge.MotorRow.PremierAutomotive, run in this order (after
-- CommercePark, MotorRow Streets, TravelCenter Site and EconomyMotors Site, which cut the same
-- sidewalk and bike lane):
--   Site      the driveway (Gateway Drive's north sidewalk carried across it level, the bike lane
--             dashed through it), the paving, the walk up the west edge, the display plaza and its
--             ramps, the markings, the spaces and zones, the planting (the sign bed and its red
--             maple, the frontage's boxwood and grasses, the beds by the lane and the showroom). It
--             cuts Gateway's sidewalk and bike lane, their sizes before kept in attributes: run it
--             again after EconomyMotors Site.
--   Building  the showroom: the travertine end, the full-height glass in its charcoal frame, the
--             vehicle door, the main doors, the side door, the floating white roof blade.
--   Interior  the hall (the handover bay, the two lit plinths, the reception and sales desks), the
--             lounge in the travertine end, the back rooms (the staff room, two accessible
--             restrooms, two finance offices, the sales manager, keys and parts).
--   Lot       the two flood poles (the master library's), the turntable podium, the bollards that
--             keep the people's way to the doors clear of cars.
--   Signs     the monument sign, PREMIER on the travertine, the accessible space's sign.
--   Vehicles  cars from the master vehicle library (the builders make no vehicles): 4 on show, the
--             turntable's, the two plinths', a customer's.
-- PA.saveLibrary saves its new pieces (the turntable podium, the display plinth) to the master library.
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay or gameplay. Lights: at most 16, none casting shadows; warm inside.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)
local VK = require(script.Parent.VehicleKit)

local PA = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the paving's top; the walks', the plaza's and the showroom's floor
local FLOOR = WALKY
local CEIL = 20 -- the hall's ceiling
local ROOMS_CEIL = 10.5 -- the back rooms'
local LOUNGE_CEIL = 12 -- the lounge's (lower, warmer)
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The layout (motor-row-plan.luau's PA; world studs, north is -z, Gateway Drive to the south)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LOT = box(204, 285, -597, -456)
local WALK = box(204, 208, -597, -456) -- the walk from Gateway Drive, level with its sidewalk
local SIGN_BED = box(208, 222, -482, -456)
local SIGN = box(209.5, 220.5, -460.2, -459) -- the granite monument
local MAPLE = V(215, 0, -472)
local MAPLE_SCALE = 0.43 -- (about 9 high, the crown about 13 across: inside the bed, clear of the walk)
local FRONT_BED = box(222, 262, -460, -456)
local DRIVE = box(263, 283, -456, -451) -- 20 wide, two-way
local LANE = box(262, 285, -482, -456)
local SHOW = box(222, 262, -482, -460)
local SHOW_X = { 227, 237, 247, 257 }
local SHOW_FRONT = 1.5
local AISLE = box(208, 285, -506, -482)
local PLAZA_LANE = box(208, 222, -524, -506) -- staff only, up to the plaza
local PLAZA_RAMP = box(208, 222, -524, -516.8)
local CUST_X, ACCESS_X = { 222, 231, 240, 249, 258 }, 267
local CUST_Z = { -524, -506 }
local HATCH = box(276, 281, -524, -506)
local HATCH_RAMP = box(276.5, 280.5, -524, -516.8) -- (4 wide, 0.6 in 7.2, 1 in 12)
local LANE_BED = box(281, 285, -524, -506)
local PLAZA = box(208, 285, -553, -524)
local PEOPLE = box(266, 285, -553, -524) -- the way from the customer spaces to the doors: no cars
local TT = { x = 253, z = -538.5, r = 10 } -- the turntable podium
local SR = box(212, 279, -597, -553) -- the showroom
local TRAV_X = 228 -- the travertine end (west of here); glass from here to the east end
local CAR_DOOR = { 229, 239 }
local DOORS = { 272, 277 }
local SIDE_DOOR = { -566, -562 } -- (z, on the west face)
local SIDE_W = box(208, 212, -597, -553)
local SIDE_E = box(279, 285, -597, -553)
local HALL = box(228, 278.4, -585, -553.6)
local LOUNGE = box(212.6, 228, -585, -553.6)
local BACK_Z = -585
local HANDOVER = box(229, 239, -576, -553.6)
local PLINTHS = { box(243, 263, -567, -557), box(243, 263, -581, -571) }
local DESKS_Z, DESK_X = { -567, -573.5, -580 }, { 272.8, 274.8 }
local RECEPTION = box(266, 271, -562, -558)
local ROOMS = { -- the back rooms, x (west to east)
	{ "StaffRoom", 212.6, 224 }, { "Restroom1", 224, 231 }, { "Restroom2", 231, 238 },
	{ "FinanceOffice1", 238, 248 }, { "FinanceOffice2", 248, 258 }, { "ManagerOffice", 258, 268 }, { "KeysAndParts", 268, 278.4 },
}
local FITS = "Car, SUV"
local RESERVED = "Premium sedan, Premium SUV"
local NOPICKUP = "No pickups, vans or trucks"

----------------------------------------------------------------------------------------------------
-- Looks: travertine, black granite, charcoal frames, white roof, warm stone and walnut inside
----------------------------------------------------------------------------------------------------
local WARM = rgb(255, 214, 170) -- the lights inside (warm white)
local PAINTED = { material = Enum.Material.SmoothPlastic }
local TRAV = { color = rgb(217, 203, 176), finish = { material = Enum.Material.Limestone } }
local GRANITE = { color = rgb(34, 35, 38), finish = { material = Enum.Material.Granite } }
local CHARM = { color = rgb(43, 45, 49), finish = Build.Finish.Metal } -- the charcoal frames
local CHAR = { color = rgb(47, 50, 54), finish = PAINTED }
local SHADOWGAP = { color = rgb(28, 29, 31), finish = PAINTED }
local BLADE = { color = rgb(246, 246, 244), finish = PAINTED } -- the white roof blade
local GLASS = { color = rgb(170, 200, 212), finish = Build.Finish.Glass, transparency = 0.62, reflectance = 0.2 }
local DOORGLASS = { color = rgb(170, 200, 212), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.18 }
local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local CONC = { color = rgb(170, 172, 170), finish = { material = Enum.Material.Concrete } }
local SETTS = { color = rgb(214, 206, 192), finish = { material = Enum.Material.Pavement } } -- the plaza
local STONEF = { color = rgb(230, 225, 216), finish = { material = Enum.Material.Marble } } -- the hall's polished floor
local SLATE = { color = rgb(118, 116, 112), finish = { material = Enum.Material.Slate } } -- the handover bay
local BRASS = { color = rgb(176, 141, 87), finish = Build.Finish.Metal }
local BRASSD = { color = rgb(176, 141, 87), finish = Build.Finish.Metal, collide = false, shadow = false }
local WALNUT = { color = rgb(96, 64, 42), finish = Build.Finish.Wood }
local WALNUTF = { color = rgb(104, 70, 46), finish = { material = Enum.Material.WoodPlanks } } -- the lounge's floor
local RUG = { color = rgb(184, 170, 148), finish = { material = Enum.Material.Fabric }, collide = false }
local MARBLE = { color = rgb(238, 236, 230), finish = { material = Enum.Material.Marble } }
local QUARTZ = { color = rgb(232, 232, 228), finish = { material = Enum.Material.Marble } }
local LINING = { color = rgb(246, 244, 238), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(244, 242, 238), finish = Build.Finish.Plaster }
local CARPET = { color = rgb(88, 84, 80), finish = { material = Enum.Material.Fabric } }
local WTILE = { color = rgb(226, 222, 214), finish = { material = Enum.Material.Marble } }
local VINYL = { color = rgb(178, 172, 162), finish = PAINTED }
local STEEL = { color = rgb(200, 204, 208), finish = Build.Finish.Metal }
local STAINLESS = { color = rgb(214, 216, 218), finish = Build.Finish.Metal }
local DARK = { color = rgb(48, 52, 58), finish = Build.Finish.Metal }
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local DOORS_L = { color = rgb(96, 64, 42), finish = Build.Finish.Wood }
local WHITE_T = rgb(250, 250, 246)
local PAINT = L.paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local GLOWW = { color = rgb(255, 232, 200), finish = { material = Enum.Material.Neon }, collide = false, shadow = false } -- warm glow (no light of its own)
local NEON = { color = rgb(255, 246, 232), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local PRODUCT = { rgb(43, 45, 49), rgb(250, 250, 246), rgb(176, 141, 87), rgb(120, 124, 130), rgb(96, 64, 42) }

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Light)
local BRANDB = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left, U = Enum.NormalId.Top }

----------------------------------------------------------------------------------------------------
-- Helpers (as Economy Motors')
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("PremierAutomotive") or Build.model(mr, "PremierAutomotive", {
		Business = "Premier Automotive",
		Lot = 2,
		PlannedJobType = "CarSales", -- inert until a later milestone (never JobType)
		PlannedAddress = "Gateway Drive, Motor Row",
		Ownable = false,
		VehicleClasses = FITS,
		DisplaysReservedFor = RESERVED,
		ServesPickups = false,
		PickupsSoldAt = "Commercial Motors",
		ArchitecturalReference = "Cedarbrook luxury commercial",
	})
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(r, name)
end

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

local function driveRamp(parent, x0, z0, x1, z1, dir, look)
	R(parent, "RampBase", x0, z0, x1, z1, 0, Y, look or L.walk)
	return ramp(parent, "DriveRamp", x0, z0, x1, z1, Y, WALKY, dir, look or L.walk)
end

local function words(part, face, rows, pps, font) return EK.words(part, face, rows, pps, font or SIGNF) end

local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- Painted words on the paving that read the same way (`up`, horizontal) on one clear plate.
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
		table.insert(rows, { it.text, it.colour or rgb(240, 240, 234), 0.5 - (u + it.h / 2) / H, 0.5 - (u - it.h / 2) / H, x0 = 0.5 + (r - it.w / 2) / W, x1 = 0.5 + (r + it.w / 2) / W, font = it.font or BRANDB })
	end
	words(p, Enum.NormalId.Top, rows, 24)
	return p
end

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

local function grass(parent, r, x, z, y, s0, s1)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(s0 or 1.0, s1 or 1.3))
end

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

local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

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

local function station(inst, kind, n, area, extra)
	if not inst then return nil end
	inst:SetAttribute("Station", kind)
	if n then inst:SetAttribute("StationNumber", n) end
	inst:SetAttribute("Area", area)
	for k, v in extra or {} do inst:SetAttribute(k, v) end
	return inst
end

local function zone(parent, name, x0, z0, x1, z1, y0, h)
	local q = R(parent, name, x0, z0, x1, z1, y0, y0 + (h or 6), GHOST)
	q.CanQuery = false
	q.CanTouch = false
	return q
end

-- A working door (DoorService swings it) in a wall along X at z = `at` (alongX) or along Z at x = `at`.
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
	for _, s in { -1, 1 } do table.insert(parts, bx("Lever", l0, l1, s * 0.08, s * 0.2, y0 + 3.3, y0 + 3.45, STAINLESS)) end
	d.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	return d
end

-- A glowing panel (no light of its own) centred at (x, z), its underside at y.
local function panel(parent, x, z, w, d, y, look)
	return R(parent, "CeilingLight", x - w / 2, z - d / 2, x + w / 2, z + d / 2, y - 0.08, y, look or NEON)
end

local function partition(parent, alongX, a0, a1, c, holes, look, y0, top)
	K.wall(parent, "Partition", alongX, a0, a1, c - 0.125, c + 0.125, y0 or FLOOR, top or ROOMS_CEIL, holes or {}, look or LINING)
end

local function counter(parent, name, x0, z0, x1, z1, h, body, top, y)
	y = y or FLOOR
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, y, y + 0.4, CHAR)
	R(m, "Body", x0, z0, x1, z1, y + 0.4, y + h - 0.2, body or WALNUT)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, y + h - 0.2, y + h, top or QUARTZ)
	return m
end

-- A desk: a walnut top on two charcoal panel ends, the ends across the shorter side.
local function desk(parent, x0, z0, x1, z1, h)
	local m = WB.model(parent, "Desk")
	R(m, "Top", x0, z0, x1, z1, FLOOR + h - 0.2, FLOOR + h, WALNUT)
	if (z1 - z0) > (x1 - x0) then
		for _, z in { z0 + 0.2, z1 - 0.4 } do R(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, FLOOR, FLOOR + h - 0.2, CHAR) end
	else
		for _, x in { x0 + 0.2, x1 - 0.4 } do R(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, FLOOR, FLOOR + h - 0.2, CHAR) end
	end
	return m
end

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
			local lk = { color = PRODUCT[(seed + i * 2 + j) % #PRODUCT + 1], finish = PAINTED }
			if alongX then R(m, "Stock", s0, z0 + 0.15, s1, z1 - 0.15, sy + 0.1, sy + 0.1 + hh, lk) else R(m, "Stock", x0 + 0.15, s0, x1 - 0.15, s1, sy + 0.1, sy + 0.1 + hh, lk) end
		end
	end
	return m
end

local function chair(parent, x, z, dir, y)
	return lib(parent, "CateringConferenceChair", V(x, y or FLOOR, z), dir, "soft")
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

local BED_Y = 0.55
local function plantBed(parent, name, x0, z0, x1, z1, edge)
	local m = WB.model(parent, name)
	R(m, "Kerb", x0, z0, x1, z1, 0, 0.5, edge or KERB)
	R(m, "Mulch", x0 + 0.25, z0 + 0.25, x1 - 0.25, z1 - 0.25, 0.5, BED_Y, L.mulch)
	return m
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
-- Gateway Drive's north sidewalk and westbound bike lane (as Economy Motors left them: the west
-- pieces run to x 311), cut at the driveway: the west pieces kept, the east pieces clones tagged
-- PremierCut (removed again on a rerun); the bike lane dashed across the driveway (clones too).
local function cutGateway()
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	assert(cp and cp:FindFirstChild("Walks") and cp:FindFirstChild("Roads"), "Site: build CommercePark Roads and Walks first")
	for _, d in cp:GetDescendants() do
		if d:GetAttribute("PremierCut") then d:Destroy() end
	end
	local function spans(p)
		local s, c = p:GetAttribute("PremierSize") or p.Size, p:GetAttribute("PremierPosition") or p.Position
		return s, c, c.X - s.X / 2 < DRIVE.x0 and c.X + s.X / 2 > DRIVE.x1
	end
	local function clone(p, x0, x1, z0, z1, c)
		local q = p:Clone()
		for _, a in { "PremierSize", "PremierPosition", "EconomyMotorsSize", "EconomyMotorsPosition", "TravelCenterSize", "TravelCenterPosition" } do q:SetAttribute(a, nil) end
		q:SetAttribute("PremierCut", true)
		q.Parent = p.Parent
		reshape(q, x0, x1, z0, z1, c)
		return q
	end
	local walk, lane
	for _, p in cp.Walks:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Sidewalk" and not p:GetAttribute("EconomyMotorsCut") then
			local _, c, across = spans(p)
			if math.abs(c.Z + 453.5) < 0.1 and across then walk = p end
		end
	end
	for _, p in cp.Roads:GetDescendants() do
		if p:IsA("BasePart") and p.Name == "BikeLane" and not p:GetAttribute("EconomyMotorsCut") then
			local _, c, across = spans(p)
			if math.abs(c.Z + 449) < 0.1 and across then lane = p end
		end
	end
	assert(walk, "Site: Gateway Drive's north sidewalk at lot 2 not found (run EconomyMotors Site first)")
	assert(lane, "Site: Gateway Drive's westbound bike lane at lot 2 not found")
	local ws, wc = original(walk, "Premier")
	reshape(walk, wc.X - ws.X / 2, DRIVE.x0, -456, -451, wc)
	clone(walk, DRIVE.x1, wc.X + ws.X / 2, -456, -451, wc)
	local ls, lc = original(lane, "Premier")
	reshape(lane, lc.X - ls.X / 2, DRIVE.x0, -451, -447, lc)
	clone(lane, DRIVE.x1, lc.X + ls.X / 2, -451, -447, lc)
	for x = DRIVE.x0, DRIVE.x1 - 4, 8 do
		local q = clone(lane, x, x + 4, -451, -447, lc)
		q.Name = "BikeLaneDash"
	end
end

function PA.site()
	local m = section("Site")
	local r = Random.new(7201)

	-- 1. the driveway: Gateway's walk carried across it at sidewalk level, the ramps for the
	-- vehicles either side, the crossing marked; the bike lane dashed through it
	cutGateway()
	local dw = WB.model(m, "Driveway", { Crossing = "Gateway Drive walk at Premier", TwoWay = true })
	R(dw, "Sidewalk", DRIVE.x0, -456, DRIVE.x1, -452.5, 0, WALKY, L.walk)
	driveRamp(dw, DRIVE.x0, -452.5, DRIVE.x1, -451, "N")
	driveRamp(dw, DRIVE.x0, -459, DRIVE.x1, -456, "S")
	for x = DRIVE.x0 + 1, DRIVE.x1 - 2.5, 4 do R(dw, "Stripe", x, -455.7, x + 2, -452.8, WALKY, WALKY + 0.03, PAINT) end
	station(dw, "Crossing", 1, "Customers", { Leads = "Gateway Drive's walk across the driveway" })

	-- 2. the paving: the lane, the display row, the aisle, the customer spaces and the ramp lane
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", LANE.x0, LANE.z0, LANE.x1, -459, 0, Y, L.asphalt)
	R(pv, "Asphalt", LANE.x0, -459, DRIVE.x0, -456, 0, Y, L.asphalt)
	R(pv, "Asphalt", DRIVE.x1, -459, LANE.x1, -456, 0, Y, L.asphalt)
	R(pv, "Asphalt", SHOW.x0, SHOW.z0, SHOW.x1, SHOW.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", AISLE.x0, AISLE.z0, AISLE.x1, AISLE.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", CUST_X[1], CUST_Z[1], HATCH_RAMP.x0, CUST_Z[2], 0, Y, L.asphalt)
	R(pv, "Asphalt", HATCH_RAMP.x0, HATCH_RAMP.z1, HATCH_RAMP.x1, CUST_Z[2], 0, Y, L.asphalt)
	R(pv, "Asphalt", HATCH_RAMP.x1, CUST_Z[1], HATCH.x1, CUST_Z[2], 0, Y, L.asphalt)
	R(pv, "Asphalt", PLAZA_LANE.x0, PLAZA_RAMP.z1, PLAZA_LANE.x1, PLAZA_LANE.z1, 0, Y, L.asphalt)

	-- 3. walks and the plaza: the walk up the lot's west edge (level with Gateway's sidewalk) to the
	-- lot's far edge (for the walk from the Commons later); the display plaza in stone setts, level
	-- with it, its granite kerb on the customers' side; the paved strip west of the showroom (to the
	-- lounge's side door); the plaza's drive-on ramp (staff) and the accessible space's kerb ramp
	local wk = WB.model(m, "Walks")
	station(R(wk, "Walk", WALK.x0, WALK.z0, WALK.x1, WALK.z1, 0, WALKY, L.walk), "Walk", 1, "Customers", { Leads = "Gateway Drive to the showroom" })
	local pz = WB.model(wk, "Plaza", { Paving = "Stone setts" })
	R(pz, "Setts", PLAZA.x0, PLAZA.z0, PLAZA.x1, PLAZA.z1 - 0.6, 0, WALKY, SETTS)
	R(pz, "Kerb", PLAZA.x0, PLAZA.z1 - 0.6, PLAZA.x1, PLAZA.z1, 0, WALKY, GRANITE)
	R(pz, "Band", PLAZA.x0, PLAZA.z0, PLAZA.x1, PLAZA.z0 + 0.6, WALKY, WALKY + 0.01, GRANITE)
	R(wk, "SideWalk", SIDE_W.x0, SIDE_W.z0, SIDE_W.x1, SIDE_W.z1, 0, WALKY, SETTS)
	local pr = WB.model(wk, "PlazaRamp", { Gradient = "1 in 12", Rise = 0.6, StaffOnly = true })
	driveRamp(pr, PLAZA_RAMP.x0, PLAZA_RAMP.z0, PLAZA_RAMP.x1, PLAZA_RAMP.z1, "N", SETTS)
	station(pr, "PlazaRamp", 1, "Lot", { StaffOnly = true, Leads = "The aisle to the plaza" })
	local rp = WB.model(wk, "KerbRamp", { Gradient = "1 in 12", Rise = 0.6, Run = 7.2 })
	R(rp, "RampBase", HATCH_RAMP.x0, HATCH_RAMP.z0, HATCH_RAMP.x1, HATCH_RAMP.z1, 0, Y, L.walk)
	ramp(rp, "Ramp", HATCH_RAMP.x0, HATCH_RAMP.z0, HATCH_RAMP.x1, HATCH_RAMP.z1, Y, WALKY, "N", L.walk)
	station(rp, "Ramp", 1, "Customers", { Gradient = "1 in 12", Leads = "The accessible space to the plaza" })

	-- 4. markings: the display spaces, the customer spaces and the accessible one (its blue hatched
	-- aisle, the symbol), the arrows, STAFF ONLY at the ramp's foot
	local mk = WB.model(m, "Markings")
	for _, x in { SHOW.x0 + 0.2, 232, 242, 252, SHOW.x1 - 0.2 } do paint(mk, V(x, 0, SHOW.z0 + 0.3), V(x, 0, SHOW.z1 - 0.2), 0.4) end
	local cs = WB.model(mk, "CustomerSpaces")
	for _, x in { CUST_X[1] + 0.2, CUST_X[2], CUST_X[3], CUST_X[4], CUST_X[5], ACCESS_X } do paint(cs, V(x, 0, CUST_Z[1] + 0.2), V(x, 0, CUST_Z[2] - 0.4), 0.4) end
	paint(cs, V(HATCH.x0 + 0.2, 0, CUST_Z[1] + 0.2), V(HATCH.x0 + 0.2, 0, CUST_Z[2] - 0.2), 0.4, BLUE)
	paint(cs, V(HATCH.x0 + 0.2, 0, CUST_Z[2] - 0.2), V(HATCH.x1 - 0.1, 0, CUST_Z[2] - 0.2), 0.4, BLUE)
	paint(cs, V(HATCH.x1 - 0.2, 0, HATCH_RAMP.z1 + 0.2), V(HATCH.x1 - 0.2, 0, CUST_Z[2] - 0.2), 0.4, BLUE)
	for z = CUST_Z[2] - 1.6, HATCH_RAMP.z1 + 0.6, -2.4 do paint(cs, V(HATCH.x0 + 0.5, 0, z), V(HATCH.x1 - 0.5, 0, z), 0.35, BLUE) end
	wheelchair(cs, V(ACCESS_X + 4.5, 0, CUST_Z[2] - 3.6), V(0, 0, -1), 0.55, Y + 0.01)
	arrow(mk, V(279, 0, -469), V(0, 0, -1), 9)
	arrow(mk, V(268, 0, -469), V(0, 0, 1), 9)
	arrow(mk, V(240, 0, -488.5), V(-1, 0, 0), 9)
	arrow(mk, V(240, 0, -499.5), V(1, 0, 0), 9)
	floorWords(mk, V(0, 0, -1), { { at = V((PLAZA_LANE.x0 + PLAZA_LANE.x1) / 2, 0, -509.5), w = 10, h = 2.2, text = "STAFF ONLY" } })

	-- 5. the spaces and zones the gameplay will use (invisible)
	local sp = WB.model(m, "Spaces")
	for k, x in SHOW_X do
		station(zone(sp, "DisplaySpace" .. k, x - 5, SHOW.z0, x + 5, SHOW.z1, Y), "DisplaySpace", k, "Lot", {
			Fits = FITS, FitNote = NOPICKUP, ReservedFor = RESERVED, Faces = "Gateway Drive (nose first)",
		})
	end
	station(zone(sp, "TestDriveStart", AISLE.x0 + 16, AISLE.z0 + 1, AISLE.x0 + 40, AISLE.z1 - 1, Y), "TestDriveStart", 1, "Lot", { Leaves = "Along the aisle and down the lane" })
	for k = 1, 6 do
		local x0 = if k <= #CUST_X then CUST_X[k] else ACCESS_X
		station(zone(sp, "CustomerSpace" .. k, x0, CUST_Z[1], x0 + 9, CUST_Z[2], Y), "CustomerSpace", k, "Customers", {
			Fits = FITS, FitNote = NOPICKUP, Accessible = k == 6, AccessAisle = if k == 6 then "5 wide, the kerb ramp at its end" else nil,
			DrivingTestCheck = if k == 6 then "SUV pulls in 0.7 from the kerb ramp" else nil,
		})
	end
	station(zone(sp, "PeoplesWay", PEOPLE.x0, PEOPLE.z0, PEOPLE.x1, PEOPLE.z1, WALKY), "PeoplesWay", 1, "Customers", {
		KeepClear = true, Note = "No cars: the customers' way to the doors",
	})

	-- 6. planting (the landscaping standard): the sign bed (the red maple behind the granite sign,
	-- low grasses), the frontage (clipped boxwood low enough to see every car, grasses in front), the
	-- bed by the lane, the strip east of the showroom
	local pl = WB.model(m, "Planting")
	local sb = plantBed(pl, "SignBed", SIGN_BED.x0, SIGN_BED.z0, SIGN_BED.x1, SIGN_BED.z1, GRANITE)
	local mp = WB.tree(sb, "StoreMaple", MAPLE.X, MAPLE.Z, MAPLE_SCALE, 7203, BED_Y)
	if mp then
		mp:SetAttribute("Kind", "Red maple")
		-- (the approved concept's red maple: the library maple's leaves tinted deep red on this copy)
		for _, d in mp:GetDescendants() do
			if d:IsA("SurfaceAppearance") and d.Parent and d.Parent.Name == "OuterLeaves" then d.Color = rgb(196, 70, 58) end
		end
	end
	for _, q in { { 210.2, -463.0 }, { 213.0, -463.4 }, { 217.0, -463.4 }, { 219.8, -463.0 }, { 210.0, -479.8 }, { 220.0, -479.8 }, { 215.0, -480.2 } } do
		grass(sb, r, q[1], q[2], BED_Y, 0.7, 0.85)
	end
	local fb = plantBed(pl, "FrontageBed", FRONT_BED.x0, FRONT_BED.z0, FRONT_BED.x1, FRONT_BED.z1, GRANITE)
	for x = FRONT_BED.x0 + 1.2, FRONT_BED.x1 - 1.0, 2.0 do
		Scene.place(fb, "Boxwood", CFrame.new(x, BED_Y, -458.7) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.78, 0.84))
	end
	for x = FRONT_BED.x0 + 2.0, FRONT_BED.x1 - 1.5, 3.0 do grass(fb, r, x, -457.0, BED_Y, 0.62, 0.72) end
	local lb = plantBed(pl, "LaneBed", LANE_BED.x0, LANE_BED.z0, LANE_BED.x1, LANE_BED.z1, GRANITE)
	for z = LANE_BED.z0 + 1.5, LANE_BED.z1 - 1.0, 3.4 do
		if math.abs(z + 509) > 1.8 then grass(lb, r, 283, z, BED_Y, 0.7, 0.85) end
	end
	local se = WB.model(pl, "ShowroomStrip")
	R(se, "Lawn", SIDE_E.x0, SIDE_E.z0, SIDE_E.x1, SIDE_E.z1, 0, 0.12, L.lawn)
	for _, z in { -590, -580, -570, -560 } do grass(se, r, 282, z, 0.12, 0.75, 0.9) end

	print("[PremierAutomotive] Site: the driveway, the paving, the walk and the plaza, the ramps, the markings, the spaces, the planting")
	return m
end

----------------------------------------------------------------------------------------------------
-- Building: the showroom. The travertine end (x 212..228) and the back wall solid, travertine to
-- 21; the south face and the hall's east face full-height glass in a slim charcoal frame; the glazed
-- vehicle door (10 x 10), the main glass doors, the lounge's side door; the dark shadow gap and the
-- white roof blade floating over it, overhanging the plaza; the downlight over the doors.
----------------------------------------------------------------------------------------------------
local FS = { runsX = true, t = SR.z1, out = 1 } -- the south face (the plaza)
local FN = { runsX = true, t = SR.z0, out = -1 }
local FE = { runsX = false, t = SR.x1, out = 1 }
local FW = { runsX = false, t = SR.x0, out = -1 }
local GLASS_TOP = 20.6
local GAP = { 20.9, 21.4 } -- the shadow gap under the blade
local BLADE_Y = { 21.4, 23.2 }
local BLADE_BOX = box(209, 282, -598, -549)
local MULLIONS = { 245, 253.5, 262, 270.5 } -- (and the frame at each end; the doors have their own)
local SLOT = { -577, -574 } -- the lounge's tall slot window (z, on the west face)

function PA.building()
	local m = section("Building")
	local sh = WB.model(m, "Showroom", { Height = BLADE_Y[2], Kind = "Glass showroom, travertine end" })
	R(sh, "Slab", SR.x0, SR.z0, SR.x1, SR.z1, 0, FLOOR - 0.05, KERB)

	-- the travertine: the west wall (the side door, the slot window), the south face of the end,
	-- the back wall, the east wall behind the back rooms
	local tv = WB.model(sh, "Travertine")
	K.wall(tv, "Wall", false, SR.z0, SR.z1, SR.x0, SR.x0 + 0.6, 0, GAP[1], { { SIDE_DOOR[1], SIDE_DOOR[2], 0, 8.8 }, { SLOT[1], SLOT[2], 2.0, 17.5 } }, TRAV)
	K.wall(tv, "Wall", true, SR.x0 + 0.6, TRAV_X, SR.z1 - 0.6, SR.z1, 0, GAP[1], {}, TRAV)
	K.wall(tv, "Wall", true, SR.x0 + 0.6, SR.x1, SR.z0, SR.z0 + 0.6, 0, GAP[1], {}, TRAV)
	K.wall(tv, "Wall", false, SR.z0 + 0.6, BACK_Z, SR.x1 - 0.6, SR.x1, 0, GAP[1], {}, TRAV)
	-- (the stone's coursing: fine joints every 2.6 up the faces seen from the street)
	for y = 2.6, 19.5, 2.6 do
		K.onFace(tv, FS, "Joint", SR.x0, TRAV_X - 0.05, y - 0.03, y + 0.03, 0, 0.02, { color = rgb(196, 182, 156), finish = PAINTED, collide = false, shadow = false })
		K.onFace(tv, FW, "Joint", SR.z0, SR.z1, y - 0.03, y + 0.03, 0, 0.02, { color = rgb(196, 182, 156), finish = PAINTED, collide = false, shadow = false })
	end
	-- the slot window and the side door (glass, charcoal frames)
	local sw = WB.model(tv, "SlotWindow")
	R(sw, "Glass", SR.x0 + 0.25, SLOT[1], SR.x0 + 0.35, SLOT[2], 2.0, 17.5, GLASS)
	for _, z in { SLOT[1], SLOT[2] - 0.15 } do R(sw, "Frame", SR.x0 + 0.15, z, SR.x0 + 0.45, z + 0.15, 2.0, 17.5, CHARM) end
	R(tv, "Threshold", SR.x0, SIDE_DOOR[1], SR.x0 + 0.6, SIDE_DOOR[2], 0, FLOOR, KERB)
	door(tv, false, SIDE_DOOR[1], SIDE_DOOR[2], SR.x0 + 0.3, FLOOR, 8.6, DOORGLASS, "SideDoor")
	for _, z in { SIDE_DOOR[1] - 0.15, SIDE_DOOR[2] } do R(tv, "DoorFrame", SR.x0 - 0.05, z, SR.x0 + 0.65, z + 0.15, FLOOR, 8.8, CHARM) end
	R(tv, "DoorFrame", SR.x0 - 0.05, SIDE_DOOR[1] - 0.15, SR.x0 + 0.65, SIDE_DOOR[2] + 0.15, 8.6, 8.8, CHARM)

	-- the glass: the south face from the travertine to the east end, the hall's east face
	local gl = WB.model(sh, "Glazing", { Kind = "Full-height glass, charcoal frame" })
	local zg = SR.z1 - 0.3
	local function pane(x0, x1, y0, y1) R(gl, "Glass", x0, zg - 0.05, x1, zg + 0.05, y0, y1, GLASS) end
	pane(TRAV_X, CAR_DOOR[1], FLOOR, GLASS_TOP)
	pane(CAR_DOOR[1], CAR_DOOR[2], 11.2, GLASS_TOP) -- (over the vehicle door)
	pane(CAR_DOOR[2], DOORS[1], FLOOR, GLASS_TOP)
	pane(DOORS[1], DOORS[2], 9.2, GLASS_TOP) -- (over the main doors)
	pane(DOORS[2], SR.x1, FLOOR, GLASS_TOP)
	for _, a in { { TRAV_X, CAR_DOOR[1] }, { CAR_DOOR[2], DOORS[1] }, { DOORS[2], SR.x1 } } do R(gl, "Sill", a[1], SR.z1 - 0.6, a[2], SR.z1, 0, FLOOR + 0.15, CHARM) end
	R(gl, "Head", TRAV_X, SR.z1 - 0.6, SR.x1, SR.z1, GLASS_TOP, GAP[1], CHARM)
	for _, x in { TRAV_X + 0.15, SR.x1 - 0.15, table.unpack(MULLIONS) } do R(gl, "Mullion", x - 0.15, SR.z1 - 0.55, x + 0.15, SR.z1 - 0.05, FLOOR, GLASS_TOP, CHARM) end
	local xg = SR.x1 - 0.3
	R(gl, "Glass", xg - 0.05, BACK_Z, xg + 0.05, SR.z1 - 0.6, FLOOR, GLASS_TOP, GLASS)
	R(gl, "Sill", SR.x1 - 0.6, BACK_Z, SR.x1, SR.z1 - 0.6, 0, FLOOR + 0.15, CHARM)
	R(gl, "Head", SR.x1 - 0.6, BACK_Z, SR.x1, SR.z1 - 0.6, GLASS_TOP, GAP[1], CHARM)
	for _, z in { -574.5, -564 } do R(gl, "Mullion", SR.x1 - 0.55, z - 0.15, SR.x1 - 0.05, z + 0.15, FLOOR, GLASS_TOP, CHARM) end

	-- the vehicle door: glazed sections in charcoal frames (shut), its jambs and header
	-- NotWindow: its glass is a door's, so the window job leaves it out (Gameplay's Windows.NOT_WINDOW)
	local vd = WB.model(gl, "VehicleDoor", { Width = CAR_DOOR[2] - CAR_DOOR[1], Height = 10, Kind = "Glazed sectional", NotWindow = true })
	local SEC = { FLOOR, 3.3, 5.8, 8.3, 10.8 }
	for k = 1, 4 do
		R(vd, "Glass", CAR_DOOR[1] + 0.2, zg - 0.05, CAR_DOOR[2] - 0.2, zg + 0.05, SEC[k] + 0.08, SEC[k + 1] - 0.08, DOORGLASS)
		R(vd, "Rail", CAR_DOOR[1] + 0.15, zg - 0.12, CAR_DOOR[2] - 0.15, zg + 0.12, SEC[k + 1] - 0.08, SEC[k + 1] + 0.08, CHARM)
	end
	R(vd, "Rail", CAR_DOOR[1] + 0.15, zg - 0.12, CAR_DOOR[2] - 0.15, zg + 0.12, FLOOR, FLOOR + 0.15, CHARM)
	for _, x in { CAR_DOOR[1], CAR_DOOR[2] - 0.3 } do R(vd, "Jamb", x, SR.z1 - 0.6, x + 0.3, SR.z1, FLOOR, 11.2, CHARM) end
	R(vd, "Header", CAR_DOOR[1], SR.z1 - 0.6, CAR_DOOR[2], SR.z1, 10.8, 11.2, CHARM)
	R(vd, "Sill", CAR_DOOR[1], SR.z1 - 0.6, CAR_DOOR[2], SR.z1, 0, FLOOR, KERB)
	station(vd, "VehicleDoor", 1, "Showroom", { Fits = FITS, Leads = "The plaza to the handover bay" })

	-- the main doors (a pair of glass doors), their frame
	local md = WB.model(gl, "MainDoors")
	local mid = (DOORS[1] + DOORS[2]) / 2
	R(md, "Threshold", DOORS[1], SR.z1 - 0.6, DOORS[2], SR.z1, 0, FLOOR, KERB)
	-- (both leaves swing out to the street: QA, 2026-12-28)
	door(md, true, DOORS[1] + 0.15, mid, zg, FLOOR, 8.8, DOORGLASS, "EntranceDoor"):SetAttribute("OpenAngle", -95)
	door(md, true, mid, DOORS[2] - 0.15, zg, FLOOR, 8.8, DOORGLASS, "EntranceDoor", true)
	-- (Level 13) the jobs' way in: the guide leads to this door before the floor inside
	WB.workEntrance(md, V(mid, FLOOR, SR.z1 - 0.5), V(0, 0, 1), "Premier Automotive", "front doors")
	for _, x in { DOORS[1], DOORS[2] - 0.15 } do R(md, "DoorFrame", x, SR.z1 - 0.6, x + 0.15, SR.z1, FLOOR, 9.2, CHARM) end
	R(md, "DoorFrame", DOORS[1], SR.z1 - 0.6, DOORS[2], SR.z1, 8.8, 9.2, CHARM)

	-- the shadow gap, the roof blade (overhanging the plaza 4, the ends 3), the roof behind it
	local rf = WB.model(sh, "RoofBlade", { Kind = "Floating white roof blade" })
	R(rf, "ShadowGap", SR.x0 + 0.4, SR.z0 + 0.4, SR.x1 - 0.4, SR.z1 - 0.4, GAP[1], GAP[2], SHADOWGAP)
	R(rf, "Blade", BLADE_BOX.x0, BLADE_BOX.z0, BLADE_BOX.x1, BLADE_BOX.z1, BLADE_Y[1], BLADE_Y[2], BLADE)
	local lens = R(rf, "Downlight", mid - 0.6, -551.6, mid + 0.6, -550.4, BLADE_Y[1] - 0.05, BLADE_Y[1], NEON)
	lens:AddTag("WestbridgeNightLight")
	lamp(lens, Enum.NormalId.Bottom, 1.2, 28, WARM)

	print("[PremierAutomotive] Building: the travertine end, the glass, the doors, the roof blade")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
local PI = box(SR.x0 + 0.6, SR.x1 - 0.6, SR.z0 + 0.6, SR.z1 - 0.6) -- inside the showroom

-- A lit display plinth (saved to the library): a dark base, a warm glowing edge under the white
-- stone top (0.3 high), a brass plate at its front.
local function plinth(parent, k, b)
	local m = WB.model(parent, "Plinth" .. k, { Kind = "Lit display plinth", Length = b.x1 - b.x0, Width = b.z1 - b.z0, Height = 0.3 })
	R(m, "Base", b.x0 + 0.3, b.z0 + 0.3, b.x1 - 0.3, b.z1 - 0.3, FLOOR, FLOOR + 0.08, GRANITE)
	R(m, "Glow", b.x0 + 0.1, b.z0 + 0.1, b.x1 - 0.1, b.z1 - 0.1, FLOOR + 0.02, FLOOR + 0.1, GLOWW)
	R(m, "Top", b.x0, b.z0, b.x1, b.z1, FLOOR + 0.1, FLOOR + 0.3, MARBLE)
	R(m, "Plate", (b.x0 + b.x1) / 2 - 1.2, b.z1, (b.x0 + b.x1) / 2 + 1.2, b.z1 + 0.04, FLOOR + 0.12, FLOOR + 0.28, BRASSD)
	return station(m, "DisplayPlinth", k, "Showroom", { Fits = FITS, ReservedFor = RESERVED, Faces = "East, side-on to the glass" })
end

local function hall(m)
	local h = WB.model(m, "Hall")
	R(h, "Floor", HALL.x0, HALL.z0, HALL.x1, HALL.z1, FLOOR - 0.05, FLOOR, STONEF)
	R(h, "Ceiling", HALL.x0, HALL.z0, HALL.x1, HALL.z1, CEIL, CEIL + 0.3, CEILING)
	-- the warm linear lights in the ceiling (they glow; the lights are counted below)
	for _, z in { -559, -569, -579 } do R(h, "LinearLight", HALL.x0 + 3, z - 0.12, HALL.x1 - 3, z + 0.12, CEIL - 0.06, CEIL, GLOWW) end
	-- the back wall's feature: walnut slats in a band along its top, the whole width of the hall,
	-- over the doors, the office windows and the restroom signs (the wall below stays clear for them)
	local fw = WB.model(h, "FeatureWall")
	for i = 0, 49 do
		local x = HALL.x0 + 0.42 + i * 1.0
		R(fw, "Slat", x, BACK_Z + 0.125, x + 0.55, BACK_Z + 0.4, FLOOR + 10.0, CEIL - 1.0, WALNUT)
	end

	-- the handover bay: a slate inset with a brass border, HANDOVER in brass at its far end; its light
	local hb = WB.model(h, "HandoverBay")
	R(hb, "Inset", HANDOVER.x0, HANDOVER.z0, HANDOVER.x1, HANDOVER.z1, FLOOR - 0.04, FLOOR + 0.005, SLATE)
	for _, e in { { HANDOVER.x0, HANDOVER.z0, HANDOVER.x0 + 0.15, HANDOVER.z1 }, { HANDOVER.x1 - 0.15, HANDOVER.z0, HANDOVER.x1, HANDOVER.z1 }, { HANDOVER.x0, HANDOVER.z0, HANDOVER.x1, HANDOVER.z0 + 0.15 } } do
		R(hb, "Border", e[1], e[2], e[3], e[4], FLOOR, FLOOR + 0.01, BRASSD)
	end
	floorWords(hb, V(0, 0, 1), { { at = V((HANDOVER.x0 + HANDOVER.x1) / 2, 0, HANDOVER.z0 + 2.2), w = 7, h = 1.2, text = "HANDOVER", colour = BRASS.color, font = BRAND } }, FLOOR - 0.02)
	local hl = R(hb, "Spot", 233.4, -566.6, 234.6, -565.4, CEIL - 0.1, CEIL, NEON)
	lamp(hl, Enum.NormalId.Bottom, 1.1, 26, WARM)
	station(zone(hb, "Zone", HANDOVER.x0, HANDOVER.z0, HANDOVER.x1, HANDOVER.z1, FLOOR), "HandoverBay", 1, "Showroom", { Fits = FITS, Does = "A sold car collected" })

	-- the two lit plinths, a spot over each
	for k, b in PLINTHS do
		plinth(h, k, b)
		local s = R(h, "PlinthSpot", (b.x0 + b.x1) / 2 - 0.6, (b.z0 + b.z1) / 2 - 0.6, (b.x0 + b.x1) / 2 + 0.6, (b.z0 + b.z1) / 2 + 0.6, CEIL - 0.1, CEIL, NEON)
		lamp(s, Enum.NormalId.Bottom, 1.6, 26, WARM)
	end

	-- the hall's two warm lights (over the middle of the floor)
	for _, x in { 244, 262 } do lamp(panel(h, x, -569, 1.6, 1.6, CEIL - 0.02, GLOWW), nil, 1.3, 40, WARM) end

	-- the reception desk, just inside the main doors (a low end for wheelchair users)
	local rc = counter(h, "ReceptionDesk", RECEPTION.x0 + 1.6, -560.0, RECEPTION.x1, -558.0, 3.6, WALNUT, QUARTZ)
	counter(rc, "LowCounter", RECEPTION.x0, -560.0, RECEPTION.x0 + 1.6, -558.0, 2.8, WALNUT, QUARTZ)
	libComputer(rc, "DeskComputer", V(269.6, FLOOR + 3.6, -559.5), V(0, 0, -1))
	chair(h, 269.0, -561.3, V(0, 0, 1))
	station(rc, "ReceptionDesk", 1, "Showroom", { Does = "Greets customers, books test drives" })

	-- the three sales desks down the east glass: customers on the west side, staff on the east
	for i, zc in DESKS_Z do
		local d = desk(h, DESK_X[1], zc - 2, DESK_X[2], zc + 2, 3.0)
		libComputer(d, "DeskComputer", V(DESK_X[2] - 0.5, FLOOR + 3.0, zc - 0.9), V(1, 0, 0))
		chair(h, DESK_X[2] + 1.3, zc, V(-1, 0, 0))
		chair(h, DESK_X[1] - 1.2, zc - 0.95, V(1, 0, 0))
		chair(h, DESK_X[1] - 1.2, zc + 0.95, V(1, 0, 0))
		station(d, "SalesDesk", i, "Showroom")
	end
	for _, q in { { 229.4, -584.0 }, { 277.4, -584.0 } } do lib(h, "HousePlant", V(q[1], FLOOR, q[2]), V(0, 0, 1), "soft") end
	return h
end

-- The lounge in the travertine end: walnut floor, a lower ceiling with a warm cove, the seating
-- group on a rug round a marble table, the walnut coffee bar with its backlit shelf, pendants,
-- plants; the side door to the walk and the tall slot window.
local function lounge(m)
	local lo = WB.model(m, "Lounge")
	R(lo, "Floor", LOUNGE.x0, LOUNGE.z0, LOUNGE.x1, LOUNGE.z1, FLOOR - 0.05, FLOOR, WALNUTF)
	R(lo, "Ceiling", LOUNGE.x0, LOUNGE.z0, LOUNGE.x1, LOUNGE.z1, LOUNGE_CEIL, LOUNGE_CEIL + 0.3, CEILING)
	R(lo, "Bulkhead", LOUNGE.x1 - 0.3, LOUNGE.z0, LOUNGE.x1, LOUNGE.z1, LOUNGE_CEIL, CEIL, TRAV)
	R(lo, "Cove", LOUNGE.x1 - 0.45, LOUNGE.z0, LOUNGE.x1 - 0.3, LOUNGE.z1, LOUNGE_CEIL - 0.12, LOUNGE_CEIL, GLOWW)
	R(lo, "Rug", 214.4, -578.0, 225.6, -562.0, FLOOR, FLOOR + 0.03, RUG)
	-- the seating group: the sofa facing the hall, two armchairs facing each other, the table
	lib(lo, "Sofa", V(215.6, FLOOR, -570.0), V(1, 0, 0), "solid")
	lib(lo, "Armchair", V(220.6, FLOOR, -576.2), V(0, 0, 1), "solid")
	lib(lo, "Armchair", V(220.6, FLOOR, -563.8), V(0, 0, -1), "solid")
	local tb = WB.model(lo, "LowTable")
	R(tb, "Base", 219.0, -571.4, 222.0, -568.6, FLOOR, FLOOR + 1.0, WALNUT)
	R(tb, "Top", 218.4, -572.0, 222.6, -568.0, FLOOR + 1.0, FLOOR + 1.25, MARBLE)
	-- the pendants over the table (they glow; the middle one carries the lounge's light)
	local pd = WB.model(lo, "Pendants")
	for i, z in { -571.6, -570.0, -568.4 } do
		rod(pd, "Cord", V(220.5, LOUNGE_CEIL, z), V(220.5, 8.9, z), 0.06, DARK)
		local g = Build.part(pd, "Globe", V(0.9, 0.9, 0.9), CFrame.new(220.5, 8.5, z), { color = GLOWW.color, finish = GLOWW.finish, shape = Enum.PartType.Ball, collide = false, shadow = false })
		if i == 2 then lamp(g, nil, 0.9, 24, WARM) end
	end
	-- the coffee bar on the north wall: walnut, a marble top, the brewer, the backlit shelf above
	local cb = counter(lo, "CoffeeBar", 213.0, BACK_Z + 0.175, 219.0, BACK_Z + 2.2, 3.4, WALNUT, MARBLE)
	lib(cb, "TCCoffeeBrewer", V(214.6, FLOOR + 3.4, BACK_Z + 1.2), V(0, 0, 1), "tiny")
	R(cb, "Shelf", 213.2, BACK_Z + 0.125, 218.8, BACK_Z + 0.9, FLOOR + 6.2, FLOOR + 6.35, WALNUT)
	R(cb, "ShelfGlow", 213.4, BACK_Z + 0.13, 218.6, BACK_Z + 0.18, FLOOR + 5.2, FLOOR + 6.2, GLOWW)
	for i = 0, 3 do R(cb, "Cup", 215.6 + i * 0.7, BACK_Z + 1.0, 215.95 + i * 0.7, BACK_Z + 1.35, FLOOR + 3.4, FLOOR + 3.8, { color = WHITE_T, finish = PAINTED, collide = false }) end
	station(cb, "CoffeeBar", 1, "Lounge")
	for _, q in { { 213.8, -555.0 }, { 213.8, -580.5 } } do lib(lo, "HousePlant", V(q[1], FLOOR, q[2]), V(1, 0, 0), "soft") end
	station(lo, "Lounge", 1, "Lounge", { Views = "The cars on the plinths" })
	return lo
end

-- The back rooms (x as ROOMS), BACK_Z to the back wall; doors into the lounge and the hall.
local DOOR_AT = { StaffRoom = { 219.5, 222.9 }, Restroom1 = { 224.6, 228.0 }, Restroom2 = { 231.6, 235.0 }, KeysAndParts = { 268.5, 271.9 } }
local function backRooms(m)
	local br = WB.model(m, "BackRooms")
	local holes = {}
	for _, rm in ROOMS do
		local x0 = rm[2]
		local d = DOOR_AT[rm[1]] or { x0 + 1.5, x0 + 4.9 }
		DOOR_AT[rm[1]] = d
		table.insert(holes, { d[1], d[2], FLOOR, 8.6 })
		if string.find(rm[1], "Office") then table.insert(holes, { x0 + 5.6, x0 + 9.2, 3.2, 8.4 }) end
	end
	partition(br, true, PI.x0, PI.x1, BACK_Z, holes, LINING, FLOOR, CEIL)
	for i = 1, #ROOMS - 1 do partition(br, false, PI.z0, BACK_Z - 0.125, ROOMS[i][3], {}) end
	R(br, "Ceiling", PI.x0, PI.z0, PI.x1, BACK_Z - 0.125, ROOMS_CEIL, ROOMS_CEIL + 0.2, CEILING)
	local function room(name) return WB.model(br, name) end
	local function roomLight(rm, x, z) lamp(panel(rm, x, z, 2.0, 1.2, ROOMS_CEIL), nil, 0.7, 14, WARM) end
	local function office(rm, x0, dual)
		local d = desk(rm, x0 + 3.4, -594.0, x0 + 7.0, -592.0, 3.0)
		libComputer(d, if dual then "DeskComputerDual" else "DeskComputer", V(x0 + 6.0, FLOOR + 3.0, -593.4), V(0, 0, -1))
		chair(rm, x0 + 5.2, -595.2, V(0, 0, 1))
		chair(rm, x0 + 4.25, -590.6, V(0, 0, -1))
		chair(rm, x0 + 6.15, -590.6, V(0, 0, -1))
		R(rm, "OfficeGlass", x0 + 5.6, BACK_Z - 0.04, x0 + 9.2, BACK_Z + 0.04, 3.2, 8.4, GLASS)
		return d
	end
	for _, rm in ROOMS do
		local name, x0, x1 = rm[1], rm[2], rm[3]
		local r = room(name)
		local d = DOOR_AT[name]
		if string.find(name, "Restroom") then
			R(r, "Floor", x0 + 0.125, PI.z0, x1 - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, WTILE)
			door(r, true, d[1], d[2], BACK_Z, FLOOR, 8.6, DOORS_L, "Door")
			local wx = x1 - 0.125
			lib(r, "SawyerToilet", V(wx - 1.25, FLOOR, PI.z0 + 1.475), V(0, 0, 1), "solid")
			libGrabBar(r, V(wx - 0.05, FLOOR + 2.9, PI.z0 + 1.0), V(wx - 0.05, FLOOR + 2.9, PI.z0 + 4.6), V(-1, 0, 0))
			libGrabBar(r, V(wx - 4.0, FLOOR + 3.5, PI.z0), V(wx - 0.4, FLOOR + 3.5, PI.z0), V(0, 0, 1))
			lib(r, "SawyerVanity", V(x0 + 0.125 + 1.125, FLOOR, -593.2), V(1, 0, 0), "solid")
			R(r, "Mirror", x0 + 0.125, -594.4, x0 + 0.185, -592.0, FLOOR + 4.2, FLOOR + 7.2, MIRROR)
			roomLight(r, (x0 + x1) / 2, -591.3)
			station(r, "Restroom", tonumber(string.sub(name, -1)), "Restrooms", { Accessible = true })
		elseif name == "StaffRoom" then
			R(r, "Floor", x0, PI.z0, x1 - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, VINYL)
			for i = 0, 2 do
				local lx = x0 + 0.2 + i * 1.45
				R(r, "Locker", lx, PI.z0 + 0.05, lx + 1.4, PI.z0 + 1.75, FLOOR, FLOOR + 7, CHARM)
			end
			counter(r, "Counter", 217.4, PI.z0 + 0.1, 219.2, PI.z0 + 1.6, 3.1, { color = WHITE_T, finish = PAINTED }, QUARTZ)
			R(r, "Sink", 217.8, PI.z0 + 0.4, 218.8, PI.z0 + 1.3, FLOOR + 3.0, FLOOR + 3.12, STEEL)
			lib(r, "CateringMiniFridge", V(222.6, FLOOR, -595.4), V(0, 0, 1), "solid")
			lib(r, "BreakroomTable", V(217.4, FLOOR, -590.6), V(0, 0, 1), "solid")
			for _, q in { { 216.4, -593.0, 1 }, { 218.4, -593.0, 1 }, { 217.4, -588.6, -1 } } do lib(r, "EventBanquetChair", V(q[1], FLOOR, q[2]), V(0, 0, q[3]), "soft") end
			door(r, true, d[1], d[2], BACK_Z, FLOOR, 8.6, DOORS_L, "Door")
			roomLight(r, 218.3, -591.3)
			station(r, "StaffRoom", 1, "StaffRoom")
		elseif string.find(name, "FinanceOffice") then
			R(r, "Floor", x0 + 0.125, PI.z0, x1 - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, CARPET)
			local fd = office(r, x0, false)
			lib(fd, "TCPosTerminal", V(x0 + 4.2, FLOOR + 3.0, -592.5), V(0, 0, 1), "tiny")
			R(r, "FilingCabinet", x1 - 1.7, PI.z0 + 0.1, x1 - 0.2, PI.z0 + 1.6, FLOOR, FLOOR + 4.2, CHARM)
			door(r, true, d[1], d[2], BACK_Z, FLOOR, 8.6, DOORS_L, "Door")
			roomLight(r, x0 + 5.2, -591.3)
			station(r, "FinanceOffice", tonumber(string.sub(name, -1)), "Offices", { Does = "Sales signed and paid" })
		elseif name == "ManagerOffice" then
			R(r, "Floor", x0 + 0.125, PI.z0, x1 - 0.125, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, CARPET)
			office(r, x0, true)
			door(r, true, d[1], d[2], BACK_Z, FLOOR, 8.6, DOORS_L, "Door")
			roomLight(r, x0 + 5.2, -591.3)
			station(r, "SalesManager", 1, "Offices")
		else -- the keys and parts room: the key cabinet, shelving of parts and accessories
			R(r, "Floor", x0 + 0.125, PI.z0, x1, BACK_Z - 0.125, FLOOR - 0.05, FLOOR, VINYL)
			local kc = WB.model(r, "KeyCabinet", { NotWindow = true }) -- cabinet glass, not window work
			R(kc, "Cabinet", x0 + 0.4, PI.z0 + 0.05, x0 + 2.8, PI.z0 + 0.4, FLOOR + 3.6, FLOOR + 6.4, WALNUT)
			R(kc, "Glass", x0 + 0.55, PI.z0 + 0.4, x0 + 2.65, PI.z0 + 0.45, FLOOR + 3.75, FLOOR + 6.25, GLASS)
			for row = 0, 1 do
				for col = 0, 3 do
					local x = x0 + 0.8 + col * 0.45
					R(kc, "KeyTag", x, PI.z0 + 0.36, x + 0.18, PI.z0 + 0.4, FLOOR + 4.3 + row * 1.0, FLOOR + 4.75 + row * 1.0, { color = PRODUCT[(row * 4 + col) % #PRODUCT + 1], finish = PAINTED, collide = false, shadow = false })
				end
			end
			station(kc, "Keys", 1, "Offices", { Holds = "The cars' keys" })
			station(shelving(r, "Parts", x0 + 3.4, PI.z0 + 0.1, x1 - 0.3, PI.z0 + 1.7, FLOOR, 6.5, 3, 4), "PartsStore", 1, "Offices", { Holds = "Parts and accessories" })
			door(r, true, d[1], d[2], BACK_Z, FLOOR, 8.6, DOORS_L, "Door")
			roomLight(r, (x0 + x1) / 2, -591.3)
		end
	end
	-- the restroom signs over their doors (on the lounge and hall side)
	for _, n in { "Restroom1", "Restroom2" } do
		local d = DOOR_AT[n]
		local s = R(br, "RestroomSign", d[1], BACK_Z + 0.125, d[2], BACK_Z + 0.2, FLOOR + 8.9, FLOOR + 9.7, CHAR)
		words(s, FACE.S, { { "RESTROOM", WHITE_T, 0.15, 0.85 } }, 60, SIGNF)
	end
	return br
end

function PA.interior()
	local m = section("Interior")
	hall(m)
	lounge(m)
	backRooms(m)
	print("[PremierAutomotive] Interior: the hall, the lounge, the back rooms")
	return m
end

----------------------------------------------------------------------------------------------------
-- Lot: the two flood poles (the master library's), the turntable podium (ready to turn, not
-- turning: the platter is the part that turns, its car rides on it), the bollards along the
-- people's way to the doors.
----------------------------------------------------------------------------------------------------
local POLES = { { 220.6, -480.8, V(0, 0, -1) }, { 283, -509, V(0, 0, 1) } } -- (the heads over the lot)

local function turntable(parent)
	local m = WB.model(parent, "TurntablePodium", {
		Kind = "Turntable podium", Radius = TT.r, Height = 0.35,
		RotationReady = true, Rotating = false, DegreesPerSecond = 0, -- (to animate later: turn the parts marked Turns and the car tagged OnTurntable about the model's pivot, its axis)
	})
	m:AddTag("TurntablePodium")
	local c = V(TT.x, 0, TT.z)
	WB.disc(m, "Base", c, TT.r + 0.45, WALKY, WALKY + 0.12, GRANITE)
	WB.disc(m, "Glow", c, TT.r + 0.2, WALKY + 0.1, WALKY + 0.2, GLOWW)
	local pl = WB.disc(m, "Platter", c, TT.r, WALKY + 0.18, WALKY + 0.35, MARBLE)
	pl:SetAttribute("Turns", true)
	for i = 0, 2 do -- (fine brass rings on the platter, so it reads as a turntable)
		local rr = TT.r - 0.6 - i * 3.0
		for k = 0, 23 do
			local a0, a1 = k / 24 * math.pi * 2, (k + 1) / 24 * math.pi * 2
			if k % 2 == 0 then WB.strip(m, "Ring", c + V(math.cos(a0) * rr, 0, math.sin(a0) * rr), c + V(math.cos(a1) * rr, 0, math.sin(a1) * rr), 0.08, WALKY + 0.35, WALKY + 0.36, BRASSD):SetAttribute("Turns", true) end
		end
	end
	m.WorldPivot = CFrame.new(TT.x, WALKY + 0.35, TT.z) -- (the axis, at the platter's top)
	return station(m, "TurntablePodium", 1, "Plaza", { Fits = FITS, ReservedFor = RESERVED })
end

function PA.lot()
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
		end
	end
	turntable(m)
	-- (4.3 clear between them: a wheelchair passes, a car doesn't)
	local bl = WB.model(m, "Bollards", { Keeps = "The people's way to the doors", ClearGap = 4.26 })
	for i = 0, 5 do
		WB.disc(bl, "Bollard", V(PEOPLE.x0 + 0.5, 0, PLAZA.z0 + 2.5 + i * 4.9), 0.32, WALKY, WALKY + 2.8, STAINLESS)
	end
	print("[PremierAutomotive] Lot: the flood poles, the turntable podium, the bollards")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the black granite monument (PREMIER in white, AUTOMOTIVE in stone grey), PREMIER on the
-- travertine end, the accessible space's sign. The outside lettering is SemiBold (2026-12-18, after
-- Julie's review): in the Light weight PREMIER's strokes went thinner than a pixel from the street
-- at a distance or an angle, and the word broke up ("PREMIEI") and faded. The travertine's is the
-- showroom frames' charcoal, for contrast (it was a mid bronze, 92/78/60, faint on the stone).
----------------------------------------------------------------------------------------------------
function PA.signs()
	local m = section("Signs")
	local mo = WB.model(m, "MonumentSign", { Kind = "Black granite monument" })
	R(mo, "Footing", SIGN.x0 - 0.3, SIGN.z0 - 0.3, SIGN.x1 + 0.3, SIGN.z1 + 0.3, 0, 0.7, CONC)
	local s = R(mo, "Granite", SIGN.x0, SIGN.z0, SIGN.x1, SIGN.z1, 0.7, 5.1, GRANITE)
	R(mo, "Cap", SIGN.x0 - 0.1, SIGN.z0 - 0.1, SIGN.x1 + 0.1, SIGN.z1 + 0.1, 5.1, 5.2, { color = rgb(201, 205, 210), finish = { material = Enum.Material.Marble } })
	words(s, FACE.S, { { "PREMIER", WHITE_T, 0.2, 0.62, x0 = 0.08, x1 = 0.92, font = SIGNF }, { "AUTOMOTIVE", rgb(201, 205, 210), 0.68, 0.86, x0 = 0.22, x1 = 0.78, font = SIGNF } }, 40, SIGNF)
	words(s, FACE.N, { { "PREMIER", WHITE_T, 0.3, 0.7, x0 = 0.12, x1 = 0.88, font = SIGNF } }, 30, SIGNF)
	local lt = K.onFace(m, FS, "Lettering", SR.x0 + 1.5, TRAV_X - 1.5, 13.6, 16.4, 0, 0.04, { color = TRAV.color, finish = TRAV.finish, collide = false })
	words(lt, FACE.S, { { "PREMIER", CHARM.color, 0.1, 0.9, font = SIGNF } }, 30, SIGNF)
	lib(m, "TCSignAccessibleParking", V(ACCESS_X + 0.6, WALKY, CUST_Z[1] - 0.6), V(0, 0, 1), "solid")
	print("[PremierAutomotive] Signs: the monument, PREMIER on the travertine, the accessible sign")
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles: from the library only (the builders make no vehicles). The premium sedan and premium
-- SUV aren't built yet: the library's sedan and SUV stand in, in its darker paints (StandIn, and
-- StandsInFor names the premium model that replaces each). 4 on show (nose to the street), the
-- turntable's (turned to the street), the two plinths' (side-on, facing east), a customer's.
----------------------------------------------------------------------------------------------------
local SEDAN, SUV = 15.65, 15.87
-- The library models placed, by kind: T&L's parked versions (ParkedSedan, ParkedSUV: the same size,
-- pivot, paint parts and attachments) replace these with a one-word change when they exist.
local MODELS = { Sedan = "Sedan", SUV = "SUV" }
local ROW = { { "SUV", "Charcoal" }, { "Sedan", "White" }, { "SUV", "Silver" }, { "Sedan", "Blue" } }
local TURN_FACING = V(-0.34, 0, 0.94).Unit -- (towards Gateway Drive and the corner)
local function placed()
	local out = {}
	for k, x in SHOW_X do
		local s = ROW[k]
		local len = if s[1] == "SUV" then SUV else SEDAN
		table.insert(out, { kind = s[1], model = MODELS[s[1]], paint = s[2], at = V(x, Y, SHOW.z1 - SHOW_FRONT - len / 2), facing = V(0, 0, 1), role = "On show", show = k })
	end
	table.insert(out, { kind = "Sedan", model = MODELS.Sedan, paint = "Charcoal", at = V(TT.x, WALKY + 0.35, TT.z), facing = TURN_FACING, role = "On the turntable", turntable = true })
	table.insert(out, { kind = "SUV", model = MODELS.SUV, paint = "White", at = V((PLINTHS[1].x0 + PLINTHS[1].x1) / 2, FLOOR + 0.3, (PLINTHS[1].z0 + PLINTHS[1].z1) / 2), facing = V(1, 0, 0), role = "On plinth 1", plinth = 1 })
	table.insert(out, { kind = "Sedan", model = MODELS.Sedan, paint = "Burgundy", at = V((PLINTHS[2].x0 + PLINTHS[2].x1) / 2, FLOOR + 0.3, (PLINTHS[2].z0 + PLINTHS[2].z1) / 2), facing = V(1, 0, 0), role = "On plinth 2", plinth = 2 })
	table.insert(out, { kind = "SUV", model = MODELS.SUV, paint = "Silver", at = V(CUST_X[3] + 4.5, Y, CUST_Z[1] + 1 + SUV / 2), facing = V(0, 0, -1), role = "A customer's car", customer = true })
	return out
end

local function placeVehicle(parent, s)
	local vs = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	local src = vs and vs:FindFirstChild(s.model)
	if not src then
		warn("[PremierAutomotive] missing the library's " .. s.model)
		return nil
	end
	local v = src:Clone()
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanTouch = false
			d.CanCollide = false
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
	v:PivotTo(v:GetPivot() + V(0, at.Y - v:GetPivot().Position.Y, 0))
	-- (VK.paint colours the Sedan's and the SUV's plain untextured panels itself since version 84;
	-- until then this builder painted them here, as Economy Motors did)
	VK.paint(v, s.paint)
	v.Name = s.kind
	v:SetAttribute("Vehicle", s.kind)
	v:SetAttribute("LibraryModel", s.model)
	v:SetAttribute("Parked", true) -- (T&L's optimization: every placement here stands still; the turntable's turns as one anchored model)
	v:SetAttribute("Role", s.role)
	v:SetAttribute("Operational", false)
	v:SetAttribute("Livery", "None")
	v:SetAttribute("Paint", s.paint)
	if not s.customer then
		v:SetAttribute("OnShow", true)
		v:SetAttribute("StandIn", true)
		v:SetAttribute("StandsInFor", if s.kind == "SUV" then "Premium SUV" else "Premium sedan")
	end
	if s.show then v:SetAttribute("DisplaySpace", s.show) end
	if s.plinth then v:SetAttribute("Plinth", s.plinth) end
	if s.turntable then
		v:SetAttribute("OnTurntable", true)
		v:AddTag("OnTurntable")
	end
	v.Parent = parent
	cf, size = v:GetBoundingBox()
	local col = Build.part(v, "Collider", V(size.X - 1.3, size.Y - 1.0, size.Z - 0.6), cf * CFrame.new(0, 0.2, 0), { transparency = 1, collide = true, shadow = false })
	col.CanQuery = false
	return v
end

function PA.vehicles()
	local m = section("Vehicles")
	local n, missing = 0, {}
	for _, s in placed() do
		if placeVehicle(m, s) then n += 1 else table.insert(missing, s.model) end
	end
	print(string.format("[PremierAutomotive] Vehicles: %d placed; missing: %s", n, if #missing > 0 then table.concat(missing, ", ") else "none"))
	return m
end

----------------------------------------------------------------------------------------------------
-- The master asset library: the new pieces built from parts.
--   require(kit.PremierAutomotive).saveLibrary(game.ServerStorage.GrindLineAssets)
----------------------------------------------------------------------------------------------------
local LIBRARY = {
	{ "TurntablePodium", { "Lot", "TurntablePodium" }, "Turntable podium, 20.9 across, ready to turn", "Automotive", "Car dealers, showrooms, events" },
	{ "DisplayPlinth", { "Interior", "Hall", "Plinth1" }, "Lit display plinth, 20 x 10 x 0.3", "Automotive", "Showrooms, dealers, exhibitions" },
}

function PA.saveLibrary(libFolder)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
	local pa = mr and mr:FindFirstChild("PremierAutomotive")
	assert(pa and libFolder, "saveLibrary: build Premier Automotive first, and pass the library folder")
	local saved = {}
	for _, e in LIBRARY do
		local src = pa
		for _, n in e[2] do src = src and src:FindFirstChild(n) end
		if src then
			local old = libFolder:FindFirstChild(e[1])
			if old then old:Destroy() end
			local c = src:Clone()
			c.Name = e[1]
			for _, d in { c, table.unpack(c:GetDescendants()) } do
				for _, a in { "Station", "StationNumber", "Area", "PlannedJobType", "ReservedFor" } do
					if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
				end
				if d:IsA("Light") then d:Destroy() end
			end
			c:SetAttribute("Source", "MotorRowPremierAutomotive")
			c:SetAttribute("LibraryKind", e[4])
			c:SetAttribute("About", e[3])
			c:SetAttribute("Uses", e[5])
			c:SetAttribute("FirstUsed", "Premier Automotive")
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
			c.WorldPivot = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2) -- (the base's centre; the turntable's axis)
			c:PivotTo(CFrame.new())
			c.Parent = libFolder
			table.insert(saved, e[1])
		else
			warn("[PremierAutomotive] library: missing " .. table.concat(e[2], "."))
		end
	end
	return saved
end

local SECTIONS = {
	Site = PA.site,
	Building = PA.building,
	Interior = PA.interior,
	Lot = PA.lot,
	Signs = PA.signs,
	Vehicles = PA.vehicles,
}

function PA.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[PremierAutomotive] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return PA
