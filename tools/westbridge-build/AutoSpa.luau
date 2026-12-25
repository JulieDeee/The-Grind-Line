--!nocheck
-- (Milestone 12.5) Precision Auto Spa: Motor Row's fifth business (lot 5, x 599..698, z -560..-456,
-- on Loop East). Construction approved 2026-12-18 (docs/world/MOTOR_ROW_PLAN.md, step 5, picture 25):
-- the white studio under its curved roof, teal accents, glazed detailing doors, the wash tunnel with
-- its illuminated entrance. One way, forwards: in off the Loop, two pay lanes under the canopy, the
-- turn into the tunnel, the exit lane west, up the aisle (the vacuums, the detailing bays) and out.
-- Cars and SUVs only (Fits "Car, SUV" everywhere): the work pickup can't make the turn into the
-- tunnel or out of it (motor-row-spa.luau), so gameplay never sends a pickup, van or truck here.
-- The layout is tools/westbridge-plan/motor-row-plan.luau's SPA, checked by motor-row-spa.luau.
--
-- Sections, in Workspace.Westbridge.MotorRow.AutoSpa, run in this order (after MotorRow Streets and
-- CommercialMotors Site, which cuts the same sidewalk part):
--   Site      the two driveways (the Loop's walk carried across them level), the paving, the pay
--             islands, the walk in from the Loop to the reception's landing and its ramp, the flush
--             front walk along the bays, the vacuum spaces (the accessible one and its hatched aisle),
--             the crossing to the front walk, the markings, the service walk, the beds and the birch
--             grove. It cuts the Loop's east sidewalk at both driveways, its size before kept in
--             attributes: run it again after Streets or CommercialMotors Site.
--   Building  the studio (walls, the curved roof, the teal band, the three glazed doors, the
--             reception's glazing and door), the pay canopy, the tunnel's shell and its entrance arch.
--   Tunnel    the wash equipment, each piece its own model with a Pivot (for animation later; nothing
--             moves yet): the correlator, the conveyor and its rollers, the entry signal, the spray
--             arches, the wheel, wrap and top brushes, the dryers; the tunnel's lights.
--   Interior  the reception, the accessible restroom, the staff room, the three detailing bays (each
--             with its work zone kept clear), the supplies room, the wash plant room.
--   Stations  the two pay stations, the three vacuum stations and their light.
--   Signs     the name on the studio, EXPRESS WASH, the drive sign, the accessible sign, lane signs.
--   Vehicles  cars from the master vehicle library (the builders make no vehicles).
-- SPA.saveLibrary saves its new pieces (the pay and vacuum stations, the tunnel's equipment, the
-- detailing cart) to the master asset library.
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay or gameplay. Lights: at most 16, none casting shadows.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)

local SPA = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the paving's top; the walks' top (and the office's floor)
local SHOPY = 0.25 -- the bays' and the front walk's top: flush with the aisle
local FLOOR = WALKY
local CEIL = 10.5 -- the office's ceiling
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The layout (motor-row-plan.luau's SPA; world studs, north is -z)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LOT = box(599, 698, -560, -456)
local IN_Z, OUT_Z = { -556, -540 }, { -532, -519 } -- the driveways across the Loop's walk (x 594..599)
local PAY = box(599, 677, -560, -536)
local KIOSK1 = box(630, 640, -560, -558.5) -- lane 1's pay island (on the lot's north edge)
local ISLAND2 = box(624, 648, -548.5, -546.5) -- between the lanes: lane 2's pay station
local KIOSK_X, LANE_Z = { 635, 644 }, { -553.5, -541.25 }
local CANOPY = box(620, 652, -560, -536.5)
local TUN = box(677, 696, -536.5, -476.5) -- the tunnel, outside
local TIN = box(678, 695, -536.5, -476.5) -- its floor between the walls
local TUNNEL_X = 685.5 -- the cars' line through it (the conveyor takes the left wheels)
local CONV = { -514.5, -484.5 }
local LEFT_WHEELS = 688.2
local EXIT = box(619.5, 698, -476.5, -456.3)
local AISLE = box(619.5, 634, -532.5, -476.5)
local WALK_IN = box(599, 634, -536, -532.5)
local OUTLANE = box(599, 634, -532.5, -519)
local BED = box(638, 674, -536, -534.5)
local ST = box(638, 674, -534.5, -478.5) -- the studio
local OFF_Z = -523.5 -- the office's south wall (its centre)
local DOORS = { -516, -501, -486 } -- the detailing doors' centres (bays 15 wide)
local DOOR_W = 12
local BAY_BACK, BAY_REAR = 666, 3.5 -- the bays' back wall; a car backed in stops 3.5 off it
local LANDING = box(634, 638, -536, -529.5)
local RAMP_Z = { -529.5, -522.9 } -- down to the front walk: 0.55 in 6.6, 1 in 12
local ENTRY = { -533.9, -529.9 } -- the reception's door (on the west face)
local FRONT_WALK = box(634, 638, -522.9, -478.5)
local SIDE = box(674, 677, -536, -478.5) -- the service walk (staff), the attendant's pad at its north
local SOUTH_BED = box(634, 677, -478.5, -476.5)
local VAC_AREA = box(599, 619.5, -519, -471)
local VAC, VAC_X = { -511.0, -494.8, -484.4 }, 609.8 -- parked cars' centres, heading 210
local VAC_F = V(math.cos(math.rad(210)), 0, math.sin(math.rad(210))) -- a parked car's forward
local VAC_LEFT = V(VAC_F.Z, 0, -VAC_F.X) -- its left (the driver's side)
local VAC_PED = { V(601.5, 0, -508.2), V(601.3, 0, -501.8), V(601.3, 0, -491.4) }
local CORNER = box(599, 619.5, -471, -456)
local CROSS = box(619.5, 634, -500, -496) -- the crossing from the vacuums to the front walk
local FITS = "Car, SUV"
local NOPICKUP = "No pickups, vans or trucks (tight tunnel turns)"

----------------------------------------------------------------------------------------------------
-- Looks: white, teal, mist, charcoal (the approved design)
----------------------------------------------------------------------------------------------------
local WHITE_C = rgb(246, 248, 248)
local TEAL_C = rgb(26, 163, 163) -- #1AA3A3
local MIST_C = rgb(221, 227, 230) -- #DDE3E6
local CHAR_C = rgb(47, 50, 54) -- #2F3236
local WHITE_T = rgb(250, 250, 246)
local GREY_T = rgb(96, 102, 110)

local PAINTED = { material = Enum.Material.SmoothPlastic }
local WHITE = { color = WHITE_C, finish = Build.Finish.Plaster }
local WHITEP = { color = WHITE_C, finish = PAINTED }
local WHITED = { color = WHITE_C, finish = PAINTED, collide = false }
local TEAL = { color = TEAL_C, finish = PAINTED }
local TEALD = { color = TEAL_C, finish = PAINTED, collide = false }
local ROOF = { color = MIST_C, finish = PAINTED }
local CHAR = { color = CHAR_C, finish = PAINTED }
local CHARD = { color = CHAR_C, finish = PAINTED, collide = false }
local STAIN = { color = rgb(200, 204, 208), finish = Build.Finish.Metal }
local STAIND = { color = rgb(200, 204, 208), finish = Build.Finish.Metal, collide = false }
local ALU = { color = rgb(206, 210, 214), finish = Build.Finish.Metal }
local GLASS = { color = rgb(168, 198, 210), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.15 }
local DOORGLASS = { color = rgb(168, 198, 210), finish = Build.Finish.Glass, transparency = 0.45, reflectance = 0.15 }
local TEALGLASS = { color = rgb(36, 150, 156), finish = Build.Finish.Glass, transparency = 0.2, reflectance = 0.2, collide = false }
local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local CONC = { color = rgb(170, 172, 170), finish = { material = Enum.Material.Concrete } }
local GRAVEL = { color = rgb(232, 230, 224), finish = { material = Enum.Material.Pebble } }
local EPOXY = { color = rgb(186, 192, 196), finish = PAINTED }
local PAINT = L.paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local YPAINT = { color = rgb(242, 194, 48), finish = PAINTED, collide = false, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 248, 236), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local NEONB = { color = rgb(79, 211, 232), finish = { material = Enum.Material.Neon }, collide = false, shadow = false } -- #4FD3E8
local DEEP = { color = rgb(22, 74, 92), finish = PAINTED } -- #164A5C
local CLOTH = { color = rgb(36, 112, 196), finish = { material = Enum.Material.Fabric } } -- the brushes' cloth
local CLOTHT = { color = TEAL_C, finish = { material = Enum.Material.Fabric } }
local BRISTLE = { color = rgb(40, 44, 50), finish = { material = Enum.Material.Fabric } }
local HOSE = { color = rgb(36, 38, 42), finish = { material = Enum.Material.Rubber }, collide = false }
local YSTEEL = { color = rgb(236, 186, 30), finish = Build.Finish.Metal }
local DRAIN = { color = rgb(70, 74, 78), finish = { material = Enum.Material.DiamondPlate }, collide = false }
local LINING = { color = rgb(244, 244, 240), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(238, 238, 234), finish = Build.Finish.Plaster }
local TILEF = { color = rgb(210, 212, 208), finish = { material = Enum.Material.Marble } }
local WTILE = { color = rgb(226, 228, 226), finish = { material = Enum.Material.Marble } }
local VINYL = { color = rgb(178, 172, 162), finish = PAINTED }
local QUARTZ = { color = rgb(232, 232, 228), finish = { material = Enum.Material.Marble } }
local OAK = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local DOORS_L = { color = rgb(214, 218, 220), finish = Build.Finish.Metal } -- steel doors
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local SCREEN = { color = rgb(24, 28, 34), finish = Build.Finish.Glass }
local SIGNBLUE = { color = rgb(40, 92, 168), finish = Build.Finish.Metal }
local POLE = { color = rgb(58, 62, 66), finish = Build.Finish.Metal }
local KRAFT = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local PRODUCT = { rgb(26, 163, 163), rgb(250, 250, 246), rgb(40, 104, 176), rgb(242, 194, 48), rgb(70, 76, 82), rgb(120, 190, 220) }

local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left, U = Enum.NormalId.Top }

----------------------------------------------------------------------------------------------------
-- Helpers (as Auto Service's)
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("AutoSpa") or Build.model(mr, "AutoSpa", {
		Business = "Precision Auto Spa",
		Lot = 5,
		PlannedJobType = "CarWash", -- inert until a later milestone (never JobType)
		PlannedAddress = "Loop East, Motor Row",
		Ownable = false,
		VehicleClasses = FITS,
		ServesPickups = false,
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

-- A right-angled triangle as one wedge: the right angle at C, one leg to U, the other to W; `thick`
-- across the triangle's plane.
local function wedge(parent, name, C, U, W, thick, look)
	local vy, vz = (U - C).Unit, (C - W).Unit
	local p = table.clone(look)
	p.class = "WedgePart"
	return Build.part(parent, name, V(thick, (U - C).Magnitude, (C - W).Magnitude), CFrame.fromMatrix(C + (U - C) / 2 + (W - C) / 2, vy:Cross(vz), vy), p)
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

-- Ornamental grass (the lighter look-alike), seeded (the landscaping standard).
local function grass(parent, r, x, z, y, s0, s1)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(s0 or 1.0, s1 or 1.3))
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

-- A sign board lettered on face `face`.
local function board(parent, name, x0, z0, x1, z1, y0, y1, face, rows, look, pps, font)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, look or TEAL)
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
	for _, s in { -1, 1 } do table.insert(parts, bx("Lever", a1 - 0.9, a1 - 0.3, s * 0.08, s * 0.2, y0 + 3.3, y0 + 3.45, STAIN)) end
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

-- A counter: a dark kick, a body, a stone top (h high), standing on `y` (default the office floor).
local function counter(parent, name, x0, z0, x1, z1, h, body, top, y)
	y = y or FLOOR
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, y, y + 0.4, CHAR)
	R(m, "Body", x0, z0, x1, z1, y + 0.4, y + h - 0.2, body or TEAL)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, y + h - 0.2, y + h, top or QUARTZ)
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

-- A sign panel on a post (as Auto Service's).
local function postSign(parent, name, x, z, y, w, h, bottom, facing, look, rows)
	local m = WB.model(parent, name)
	WB.disc(m, "Post", V(x, 0, z), 0.1, y - 0.1, bottom + h - 0.1, POLE)
	local c = V(x, bottom + h / 2, z) + facing * 0.16
	local p = Build.part(m, "Panel", V(w, h, 0.08), CFrame.lookAt(c, c + facing), look)
	words(p, Enum.NormalId.Front, rows, 80, BRAND)
	return m, p
end

-- A model with an invisible Pivot as its PrimaryPart: the axis a later animation turns it about.
local function pivotModel(parent, name, at, attrs)
	local m = WB.model(parent, name, attrs)
	local p = Build.part(m, "Pivot", V(0.4, 0.4, 0.4), at, GHOST)
	p.CanQuery = false
	p.CanTouch = false
	m.PrimaryPart = p
	m:SetAttribute("Animated", false)
	return m
end

-- Points named `name` (Attachments, no parts) along a part's local X, for spray effects later.
local function points(part, name, n, axis)
	local half = part.Size[axis] / 2
	for i = 1, n do
		local a = Instance.new("Attachment")
		a.Name = name
		local t = -half + (2 * half) * (i - 0.5) / n
		a.Position = if axis == "X" then V(t, 0, 0) elseif axis == "Y" then V(0, t, 0) else V(0, 0, t)
		a.Parent = part
	end
end

----------------------------------------------------------------------------------------------------
-- Curved roofs: a barrel of n flat segments over a span, its axis along X (the studio) or Z (the
-- tunnel); the end walls filled up to the arc (blocks and wedges).
----------------------------------------------------------------------------------------------------
local function arcPoints(s0, s1, yEave, rise, n)
	local half = (s1 - s0) / 2
	local rr = (half * half + rise * rise) / (2 * rise)
	local sc, yc = (s0 + s1) / 2, yEave + rise - rr
	local pts = {}
	for i = 0, n do
		local s = s0 + (s1 - s0) * i / n
		pts[i + 1] = { s, yc + math.sqrt(rr * rr - (s - sc) ^ 2) }
	end
	return pts, rr, sc, yc
end

local function barrel(parent, axisX, a0, a1, pts, thick, over, look, name)
	local A = if axisX then V(1, 0, 0) else V(0, 0, 1)
	local am = (a0 + a1) / 2
	local function at(s, y) return if axisX then V(am, y, s) else V(s, y, am) end
	local out = {}
	for i = 1, #pts - 1 do
		local a, b = at(pts[i][1], pts[i][2]), at(pts[i + 1][1], pts[i + 1][2])
		local d = (b - a).Unit
		if i == 1 then a -= d * over end
		if i == #pts - 1 then b += d * over end
		local nn = if axisX then V(0, d.Z, -d.Y) else V(-d.Y, d.X, 0)
		table.insert(out, Build.part(parent, name or "Roof", V(a1 - a0, thick, (b - a).Magnitude), CFrame.fromMatrix((a + b) / 2 + nn * (thick / 2), A, nn), look))
	end
	return out
end

-- The end wall under the arc (on t0..t1 across the axis), from yEave up.
local function gable(parent, axisX, t0, t1, pts, yEave, look)
	local tm, th = (t0 + t1) / 2, t1 - t0
	local function at(s, y) return if axisX then V(tm, y, s) else V(s, y, tm) end
	for i = 1, #pts - 1 do
		local sA, yA, sB, yB = pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]
		if yA > yB then sA, yA, sB, yB = sB, yB, sA, yA end
		if yA - yEave > 0.02 then
			if axisX then R(parent, "Gable", t0, sA, t1, sB, yEave, yA, look) else R(parent, "Gable", sA, t0, sB, t1, yEave, yA, look) end
		end
		if yB - yA > 0.02 then wedge(parent, "Gable", at(sB, yA), at(sB, yB), at(sA, yA), th, look) end
	end
end

-- A strip lying in a wall's face plane along the arc's edge (the teal edge of a curved roof):
-- for axisX the face is at x = t (from t0 to t1), else at z.
local function edgeStrip(parent, axisX, t0, t1, pts, lift, width, look, name)
	for i = 1, #pts - 1 do
		local function at(k) return if axisX then V((t0 + t1) / 2, pts[k][2], pts[k][1]) else V(pts[k][1], pts[k][2], (t0 + t1) / 2) end
		local a, b = at(i), at(i + 1)
		local d = (b - a).Unit
		local nn = if axisX then V(0, d.Z, -d.Y) else V(-d.Y, d.X, 0)
		local A = if axisX then V(1, 0, 0) else V(0, 0, 1)
		Build.part(parent, name or "Edge", V(t1 - t0, width, (b - a).Magnitude + 0.05), CFrame.fromMatrix((a + b) / 2 + nn * lift, A, nn), look)
	end
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
-- The Loop's east sidewalk (MotorRow Streets; south of Commercial Motors' driveway the piece is
-- Commercial Motors' clone) cut at both driveways: the north piece kept, the two pieces south of each
-- driveway clones tagged AutoSpaCut (removed again on a rerun).
local function cutLoopWalk()
	local wb = workspace:FindFirstChild("Westbridge")
	local streets = wb and wb:FindFirstChild("MotorRow") and wb.MotorRow:FindFirstChild("Streets")
	assert(streets and streets:FindFirstChild("Sidewalks"), "Site: build MotorRow Streets first")
	for _, d in streets:GetDescendants() do
		if d:GetAttribute("AutoSpaCut") then d:Destroy() end
	end
	local walk
	for _, p in streets.Sidewalks:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Sidewalk" then
			local s, c = p:GetAttribute("AutoSpaSize") or p.Size, p:GetAttribute("AutoSpaPosition") or p.Position
			if math.abs(c.X - 596.5) < 0.1 and c.Z - s.Z / 2 < IN_Z[1] and c.Z + s.Z / 2 > OUT_Z[2] then walk = p end
		end
	end
	assert(walk, "Site: the Loop's east sidewalk at the spa not found (run CommercialMotors Site first)")
	local ws, wc = original(walk, "AutoSpa")
	local w0, w1 = wc.Z - ws.Z / 2, wc.Z + ws.Z / 2
	reshape(walk, 594, 599, w0, IN_Z[1], wc)
	for _, span in { { IN_Z[2], OUT_Z[1] }, { OUT_Z[2], w1 } } do
		local q = walk:Clone()
		for _, a in { "AutoSpaSize", "AutoSpaPosition" } do q:SetAttribute(a, nil) end
		q:SetAttribute("AutoSpaCut", true)
		q.Parent = walk.Parent
		reshape(q, 594, 599, span[1], span[2], wc)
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

-- A raised bed: a kerb, white gravel inside it.
local BED_Y = 0.65
local function gravelBed(parent, name, x0, z0, x1, z1)
	local m = WB.model(parent, name)
	R(m, "Kerb", x0, z0, x1, z1, 0, 0.6, KERB)
	R(m, "Gravel", x0 + 0.3, z0 + 0.3, x1 - 0.3, z1 - 0.3, 0.6, BED_Y, GRAVEL)
	return m
end

-- A vacuum stall's line: parallel to the cars, through the point `lateral` from stall k's centre,
-- from the walk (x 599.4) back to the aisle (x 619.2), kept inside the vacuum area.
local function stallLine(parent, k, lateral)
	local p0 = V(VAC_X, 0, VAC[k]) + VAC_LEFT * lateral
	local function at(x) local t = (p0.X - x) / -VAC_F.X return p0 + VAC_F * t end
	local a, b = at(599.4), at(619.2)
	if a.Z < VAC_AREA.z0 + 0.2 then
		local t = (VAC_AREA.z0 + 0.2 - p0.Z) / VAC_F.Z
		a = p0 + VAC_F * t
	end
	return paint(parent, a, b, 0.4)
end

function SPA.site()
	local m = section("Site")
	local r = Random.new(5501)

	-- 1. the Loop's walk cut at the two driveways and carried across each at sidewalk level (a level
	-- walk 3.5 wide, ramps for the vehicles either side), the crossings marked: people on foot have
	-- the right of way. (Loop East has no bike lane here.)
	cutLoopWalk()
	for _, d in { { "EntranceDriveway", IN_Z }, { "ExitDriveway", OUT_Z } } do
		local dw = WB.model(m, d[1], { Crossing = "Loop east sidewalk at Precision Auto Spa", OneWay = if d[1] == "EntranceDriveway" then "In" else "Out" })
		local z0, z1 = d[2][1], d[2][2]
		driveRamp(dw, 594, z0, 595.5, z1, "E")
		R(dw, "Sidewalk", 595.5, z0, 599, z1, 0, WALKY, L.walk)
		driveRamp(dw, 599, z0, 601, z1, "W")
		for z = z0 + 1, z1 - 2.5, 4 do R(dw, "Stripe", 595.8, z, 598.7, z + 2, WALKY, WALKY + 0.03, PAINT) end
	end

	-- 2. the paving: the pay lanes and the turn into the tunnel, the way out, the aisle, the exit lane,
	-- the vacuum area; the tunnel's sealed concrete; the lawn between the lots
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", 601, PAY.z0, LOT.x1, -536.5, 0, Y, L.asphalt) -- the pay lanes, the turn area
	R(pv, "Asphalt", 599, PAY.z0, 601, IN_Z[1], 0, Y, L.asphalt)
	R(pv, "Asphalt", 599, IN_Z[2], 601, -536.5, 0, Y, L.asphalt)
	R(pv, "Asphalt", 599, -536.5, TUN.x0, -536, 0, Y, L.asphalt)
	R(pv, "Asphalt", 601, OUTLANE.z0, AISLE.x0, OUTLANE.z1, 0, Y, L.asphalt) -- the way out
	R(pv, "Asphalt", 599, OUTLANE.z0, 601, OUT_Z[1], 0, Y, L.asphalt)
	R(pv, "Asphalt", AISLE.x0, AISLE.z0, AISLE.x1, AISLE.z1, 0, Y, L.asphalt) -- the aisle
	R(pv, "Asphalt", EXIT.x0, EXIT.z0, EXIT.x1, EXIT.z1, 0, Y, L.asphalt) -- the exit lane
	R(pv, "Asphalt", VAC_AREA.x0, VAC_AREA.z0, VAC_AREA.x1, VAC_AREA.z1, 0, Y, L.asphalt) -- the vacuums
	R(pv, "TunnelFloor", TIN.x0, TIN.z0, TIN.x1, TIN.z1, 0, Y, CONC)
	R(pv, "Lawn", LOT.x0, -566, LOT.x1, PAY.z0, 0, 0.1, L.lawn) -- between the lots
	R(pv, "Kerb", LOT.x0, PAY.z0 - 0.35, LOT.x1, PAY.z0, 0, 0.5, KERB)
	R(pv, "Kerb", LOT.x1, PAY.z0, LOT.x1 + 0.35, -536.5, 0, 0.5, KERB)
	R(pv, "Kerb", LOT.x1, EXIT.z0, LOT.x1 + 0.35, EXIT.z1 + 0.3, 0, 0.5, KERB)
	R(pv, "Kerb", EXIT.x0, EXIT.z1, LOT.x1 + 0.35, EXIT.z1 + 0.3, 0, 0.5, KERB)

	-- 3. the pay islands (lane 1's on the lot's north edge, lane 2's between the lanes), their noses
	-- painted; the queue's end in each lane (gameplay: never more cars than fit, so none waits on the
	-- Loop or across its walk)
	local il = WB.model(m, "PayIslands")
	R(il, "Island1", KIOSK1.x0, KIOSK1.z0, KIOSK1.x1, KIOSK1.z1, 0, WALKY, KERB)
	R(il, "Island2", ISLAND2.x0, ISLAND2.z0, ISLAND2.x1, ISLAND2.z1, 0, WALKY, KERB)
	R(il, "Nose", ISLAND2.x0, ISLAND2.z0, ISLAND2.x0 + 0.6, ISLAND2.z1, WALKY, WALKY + 0.02, YPAINT)
	R(il, "Nose", ISLAND2.x1 - 0.6, ISLAND2.z0, ISLAND2.x1, ISLAND2.z1, WALKY, WALKY + 0.02, YPAINT)
	R(il, "Nose", KIOSK1.x0, KIOSK1.z0, KIOSK1.x0 + 0.6, KIOSK1.z1, WALKY, WALKY + 0.02, YPAINT)
	R(il, "Nose", KIOSK1.x1 - 0.6, KIOSK1.z0, KIOSK1.x1, KIOSK1.z1, WALKY, WALKY + 0.02, YPAINT)
	for lane = 1, 2 do
		local q = R(m, "PayLane" .. lane, 601, LANE_Z[lane] - 5, KIOSK_X[lane] + 8, LANE_Z[lane] + 5, Y, Y + 6, GHOST)
		q.CanQuery = false
		q.CanTouch = false
		station(q, "PayLane", lane, "PayLanes", { Fits = FITS, FitNote = NOPICKUP, QueueCapacity = 2, QueueEndX = 602, Note = "Cars wait east of x 602, off the Loop's walk" })
	end

	-- 4. walks: the walk in from the Loop's sidewalk (0.8, level) to the landing at the reception's
	-- door, its ramp (1 in 12, handrails) down to the flush front walk along the bays (0.25, its edge
	-- painted); the service walk between the studio and the tunnel (staff: the side door, the
	-- attendant's pad at the tunnel's entrance)
	local wk = WB.model(m, "Walks")
	R(wk, "WalkIn", WALK_IN.x0, WALK_IN.z0, WALK_IN.x1, WALK_IN.z1, 0, WALKY, L.walk)
	R(wk, "Landing", LANDING.x0, LANDING.z0, LANDING.x1, LANDING.z1, 0, WALKY, L.walk)
	local rp = WB.model(wk, "Ramp", { Gradient = "1 in 12", Rise = 0.55, Run = 6.6 })
	R(rp, "RampBase", LANDING.x0, RAMP_Z[1], LANDING.x1, RAMP_Z[2], 0, SHOPY, L.walk)
	ramp(rp, "Ramp", LANDING.x0, RAMP_Z[1], LANDING.x1, RAMP_Z[2], SHOPY, WALKY, "N", L.walk)
	for _, z in { -529.3, -526.2, -523.1 } do
		local top = WALKY - (WALKY - SHOPY) * (z - RAMP_Z[1]) / (RAMP_Z[2] - RAMP_Z[1])
		WB.disc(rp, "RailPost", V(634.15, 0, z), 0.08, top - 0.1, top + 3.0, STAIN)
	end
	rod(rp, "Handrail", V(634.15, WALKY + 2.9, -529.8), V(634.15, SHOPY + 2.9, -522.6), 0.14, STAIN)
	rod(rp, "Handrail", V(637.85, WALKY + 2.9, -529.8), V(637.85, SHOPY + 2.9, -522.6), 0.14, STAIN) -- on the wall (3.55 clear between the rails)
	station(rp, "Ramp", 1, "Customers", { Gradient = "1 in 12" })
	R(wk, "FrontWalk", FRONT_WALK.x0, FRONT_WALK.z0, FRONT_WALK.x1, FRONT_WALK.z1, 0, SHOPY, CONC)
	R(wk, "EdgeLine", FRONT_WALK.x0 + 0.05, FRONT_WALK.z0, FRONT_WALK.x0 + 0.3, FRONT_WALK.z1, SHOPY, SHOPY + 0.02, PAINT)
	R(wk, "ServiceWalk", SIDE.x0, SIDE.z0, SIDE.x1, SIDE.z1, 0, SHOPY, CONC)
	station(R(wk, "AttendantPad", SIDE.x0, SIDE.z0, SIDE.x1, BED.z1, SHOPY, SHOPY + 0.01, YPAINT), "AttendantPad", 1, "Tunnel")

	-- 5. markings: the lane divider and the lanes' arrows, the turn into the tunnel, the one-way
	-- arrows; the crossing from the vacuums to the front walk
	local mk = WB.model(m, "Markings")
	R(mk, "LaneDivider", 601, -547.6, ISLAND2.x0, -547.4, Y, Y + 0.03, PAINT)
	arrow(mk, V(612, 0, LANE_Z[1]), V(1, 0, 0), 9)
	arrow(mk, V(612, 0, LANE_Z[2]), V(1, 0, 0), 9)
	arrow(mk, V(TUNNEL_X + 1, 0, -547), V(0, 0, 1), 9)
	floorWords(mk, V(0, 0, 1), { { at = V(TUNNEL_X + 1, 0, -540), w = 8, h = 2.4, text = "WASH" } })
	arrow(mk, V(612, 0, -525.75), V(-1, 0, 0), 9)
	arrow(mk, V(626.75, 0, -486), V(0, 0, -1), 9)
	arrow(mk, V(655, 0, -466.4), V(-1, 0, 0), 9)
	local cw = WB.crosswalk(mk, V(CROSS.x0, 0, (CROSS.z0 + CROSS.z1) / 2), V(CROSS.x1, 0, (CROSS.z0 + CROSS.z1) / 2), CROSS.z1 - CROSS.z0, Y)
	cw.Name = "VacuumCrossing"
	station(cw, "Crossing", 1, "Customers", { Leads = "The vacuums to the front walk and the reception" })

	-- 6. the vacuum spaces: three, angled (cars turn left off the aisle, nose to the walk), 9 wide;
	-- the first the accessible one, its hatched aisle beside it on the driver's side, level with its
	-- vacuum station; the way out's edge
	local vs = WB.model(m, "VacuumSpaces")
	stallLine(vs, 1, -4.5)
	stallLine(vs, 1, 4.5)
	stallLine(vs, 2, -4.5)
	stallLine(vs, 2, 4.5)
	stallLine(vs, 3, 4.5)
	paint(vs, V(601, 0, VAC_AREA.z0 + 0.15), V(VAC_AREA.x1, 0, VAC_AREA.z0 + 0.15), 0.4)
	for t = -7.2, 3.6, 2.4 do -- the hatching, square to the cars (clear of the vacuum station)
		local a = V(VAC_X, 0, VAC[1]) + VAC_LEFT * 4.7 + VAC_F * t
		WB.strip(vs, "Hatch", a, a + VAC_LEFT * 4.6, 0.35, Y, Y + 0.03, BLUE)
	end
	wheelchair(vs, V(VAC_X, 0, VAC[1]) - VAC_F * 3.5, VAC_F, 0.55, Y + 0.01)
	for k = 1, 3 do
		local q = WB.strip(vs, "VacuumSpace" .. k, V(VAC_X, 0, VAC[k]) - VAC_F * 8.4, V(VAC_X, 0, VAC[k]) + VAC_F * 8.4, 7.6, Y, Y + 6, GHOST)
		q.CanQuery = false
		q.CanTouch = false
		station(q, "VacuumSpace", k, "Vacuums", { Fits = FITS, Accessible = k == 1, AccessAisle = if k == 1 then "5 wide, on the driver's side" else nil })
	end

	-- 7. planting (the landscaping standard): raised beds of white gravel and the lighter grasses
	-- along the studio; the birch grove on the corner; gravel along the tunnel's east side
	local pl = WB.model(m, "Planting")
	local fb = gravelBed(pl, "FrontBed", BED.x0, BED.z0, BED.x1, BED.z1)
	for x = 640.0, 672.5, 2.9 do grass(fb, r, x + r:NextNumber(-0.2, 0.2), -535.75, BED_Y, 0.75, 0.85) end -- (small: clear of the wall)
	local sb = gravelBed(pl, "SouthBed", SOUTH_BED.x0, SOUTH_BED.z0, SOUTH_BED.x1, SOUTH_BED.z1)
	for x = 636.0, 675.5, 2.9 do grass(sb, r, x + r:NextNumber(-0.2, 0.2), -477.3, BED_Y, 0.75, 0.85) end
	gravelBed(pl, "TunnelStrip", TUN.x1, TUN.z0, LOT.x1, TUN.z1)
	local gr = gravelBed(pl, "BirchGrove", CORNER.x0, CORNER.z0, CORNER.x1, CORNER.z1)
	gr:SetAttribute("Kind", "Birch grove on white gravel")
	for _, q in { { 603.6, -466.4 }, { 609.6, -460.6 }, { 615.4, -466.0 }, { 603.2, -459.4 }, { 616.0, -459.6 } } do
		WB.tree(gr, "StoreBirch", q[1], q[2], 0.75, 5500 + math.floor(q[1] * 3), BED_Y - 0.05)
	end
	for _, q in { { 606.4, -463.4 }, { 612.6, -463.2 }, { 601.4, -463.0 }, { 618.0, -462.8 }, { 609.4, -457.4 }, { 612.4, -468.8 } } do grass(gr, r, q[1], q[2], BED_Y) end

	print("[AutoSpa] Site: the driveways, the paving, the walks and ramp, the markings, the vacuum spaces, the planting")
	return m
end

----------------------------------------------------------------------------------------------------
-- Building: the studio (white walls to 14, its curved roof rising to 21, the teal glass band at 10.8
-- to 12.6), the three glazed doors, the reception's glazed corner; the canopy; the tunnel.
----------------------------------------------------------------------------------------------------
local FW = { runsX = false, t = ST.x0, out = -1 } -- the studio's west front (the aisle)
local FN = { runsX = true, t = ST.z0, out = -1 } -- its north (the pay lanes)
local FS = { runsX = true, t = ST.z1, out = 1 } -- its south (the exit lane)
local FE = { runsX = false, t = ST.x1, out = 1 } -- its east (the service walk)
local EAVE, ST_RISE = 14, 7
local ST_PTS = arcPoints(ST.z0, ST.z1, EAVE, ST_RISE, 12)
local TUN_EAVE, TUN_RISE = 17, 6
local TUN_PTS = arcPoints(TUN.x0, TUN.x1, TUN_EAVE, TUN_RISE, 8)
local ARCH = { x0 = 679.5, x1 = 693.5, side = 10, crown = 13.5 } -- the tunnel's entrance arch

-- A glazed sectional door (12 x 10) in the west front at bay k: aluminium frame, four glazed
-- sections (each its own model: a later animation can lift them), two stiles.
local function glazedDoor(parent, k, zc)
	local d = WB.model(parent, "DetailDoor" .. k, { Kind = "Glazed sectional", Opens = "Up", Bay = k, Fits = FITS, ClearWidth = DOOR_W, ClearHeight = 10, Animated = false })
	local z0, z1, y0, y1 = zc - DOOR_W / 2, zc + DOOR_W / 2, SHOPY, SHOPY + 10
	local xa, xb = 638.2, 638.4
	R(d, "Jamb", xa - 0.1, z0, xb + 0.1, z0 + 0.25, y0, y1 + 0.25, ALU)
	R(d, "Jamb", xa - 0.1, z1 - 0.25, xb + 0.1, z1, y0, y1 + 0.25, ALU)
	for s = 0, 3 do
		local sy0 = y0 + s * 2.5
		local sec = WB.model(d, "Section" .. (s + 1))
		R(sec, "Rail", xa, z0 + 0.25, xb, z1 - 0.25, sy0, sy0 + 0.3, ALU)
		R(sec, "Glass", xa + 0.05, z0 + 0.25, xb - 0.05, z1 - 0.25, sy0 + 0.3, sy0 + 2.5, GLASS)
	end
	R(d, "Rail", xa, z0 + 0.25, xb, z1 - 0.25, y1 - 0.25, y1, ALU)
	for _, f in { 1 / 3, 2 / 3 } do
		local z = z0 + (z1 - z0) * f
		R(d, "Stile", xa - 0.03, z - 0.1, xb + 0.03, z + 0.1, y0 + 0.3, y1 - 0.25, ALU)
	end
	return d
end

-- A window in an opening on face f: the glass set in, an aluminium frame, `bars` mullions.
local function window(parent, f, a0, a1, y0, y1, bars)
	K.onFace(parent, f, "Glass", a0, a1, y0, y1, -0.35, -0.25, GLASS)
	K.onFace(parent, f, "Frame", a0, a0 + 0.2, y0, y1, -0.45, -0.15, ALU)
	K.onFace(parent, f, "Frame", a1 - 0.2, a1, y0, y1, -0.45, -0.15, ALU)
	K.onFace(parent, f, "Frame", a0, a1, y1 - 0.2, y1, -0.45, -0.15, ALU)
	K.onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.2, -0.45, -0.15, ALU)
	for k = 1, bars or 0 do
		local a = a0 + (a1 - a0) * k / (bars + 1)
		K.onFace(parent, f, "Mullion", a - 0.08, a + 0.08, y0, y1, -0.4, -0.2, ALU)
	end
end

local function canopy(m)
	local c = WB.model(m, "Canopy", { Covers = "The pay lanes" })
	local pts = arcPoints(CANOPY.z0, CANOPY.z1, 11.8, 1.5, 6)
	barrel(c, true, CANOPY.x0, CANOPY.x1, pts, 1.0, 0, WHITEP, "Canopy")
	edgeStrip(c, true, CANOPY.x0 - 0.06, CANOPY.x0 - 0.01, pts, 0.5, 1.04, TEAL, "Fascia")
	edgeStrip(c, true, CANOPY.x1 + 0.01, CANOPY.x1 + 0.06, pts, 0.5, 1.04, TEAL, "Fascia")
	local function under(z)
		for i = 1, #pts - 1 do
			if z >= pts[i][1] and z <= pts[i + 1][1] then
				local t = (z - pts[i][1]) / (pts[i + 1][1] - pts[i][1])
				return pts[i][2] + t * (pts[i + 1][2] - pts[i][2])
			end
		end
		return pts[1][2]
	end
	for _, q in { { 631, -559.25 }, { 639, -559.25 }, { 626, -547.5 }, { 646, -547.5 } } do
		WB.disc(c, "Column", V(q[1], 0, q[2]), 0.42, WALKY, under(q[2]) + 0.1, WHITEP)
		WB.disc(c, "ColumnBase", V(q[1], 0, q[2]), 0.52, WALKY, WALKY + 0.5, CHAR)
	end
	-- the downlights, two over each lane (the lane's pay station between them)
	for lane = 1, 2 do
		for _, dx in { -7, 7 } do
			local x, z = KIOSK_X[lane] + dx, LANE_Z[lane]
			local y = under(z) - 0.05
			local lens = R(c, "Downlight", x - 0.6, z - 0.6, x + 0.6, z + 0.6, y - 0.1, y, NEON)
			lens:AddTag("WestbridgeNightLight")
			lamp(lens, Enum.NormalId.Bottom, 1.1, 18)
		end
	end
	return c
end

local function tunnelShell(m)
	local t = WB.model(m, "TunnelShell")
	-- the side walls (high windows above the equipment), the entrance wall with its arch, the exit wall
	local WIN = { { -532, -520 }, { -512, -500 }, { -492, -480 } }
	local holes = {}
	for _, w in WIN do table.insert(holes, { w[1], w[2], 12, 15.5 }) end
	K.wall(t, "Wall", false, TUN.z0 + 1, TUN.z1 - 1, TUN.x0, TIN.x0, 0, TUN_EAVE, holes, WHITE)
	K.wall(t, "Wall", false, TUN.z0 + 1, TUN.z1 - 1, TIN.x1, TUN.x1, 0, TUN_EAVE, holes, WHITE)
	for _, w in WIN do
		R(t, "Window", TUN.x0 + 0.4, w[1], TUN.x0 + 0.6, w[2], 12, 15.5, TEALGLASS)
		R(t, "Window", TIN.x1 + 0.4, w[1], TIN.x1 + 0.6, w[2], 12, 15.5, TEALGLASS)
	end
	K.wall(t, "EntranceWall", true, TUN.x0, TUN.x1, TUN.z0, TUN.z0 + 1, 0, TUN_EAVE, { { ARCH.x0, ARCH.x1, 0, ARCH.crown } }, WHITE)
	K.wall(t, "ExitWall", true, TUN.x0, TUN.x1, TUN.z1 - 1, TUN.z1, 0, TUN_EAVE, { { ARCH.x0, ARCH.x1, 0, 13 } }, WHITE)
	-- the arch's spandrels (circular, 10 at the sides to 13.5 at the crown)
	local pts, rr, xc, yc = arcPoints(ARCH.x0, ARCH.x1, ARCH.side, ARCH.crown - ARCH.side, 8)
	local zm = TUN.z0 + 0.5
	for i = 1, #pts - 1 do
		local xA, yA, xB, yB = pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]
		if yA > yB then xA, yA, xB, yB = xB, yB, xA, yA end
		if ARCH.crown - yB > 0.02 then R(t, "Spandrel", xA, TUN.z0, xB, TUN.z0 + 1, yB, ARCH.crown, WHITE) end
		if yB - yA > 0.02 then wedge(t, "Spandrel", V(xA, yB, zm), V(xA, yA, zm), V(xB, yB, zm), 1, WHITE) end
	end
	-- the illuminated entrance: a deep teal surround, the blue neon outline on it (it glows; no light)
	local ar = WB.model(t, "EntranceArch", { Illuminated = true })
	local zf0, zf1 = TUN.z0 - 0.22, TUN.z0
	for _, side in { { ARCH.x0 - 1.0, ARCH.x0 }, { ARCH.x1, ARCH.x1 + 1.0 } } do
		R(ar, "Surround", side[1], zf0, side[2], zf1, 0.2, ARCH.side + 0.3, DEEP)
		local xm = (side[1] + side[2]) / 2
		R(ar, "Neon", xm - 0.13, zf0 - 0.06, xm + 0.13, zf0, 0.4, ARCH.side + 0.3, NEONB)
	end
	local function off(k, d)
		local p = V(pts[k][1], pts[k][2], 0)
		local u = (p - V(xc, yc, 0)).Unit
		return p + u * d
	end
	for i = 1, #pts - 1 do
		for _, layer in { { 0.5, 1.0, zf0, zf1, DEEP, "Surround" }, { 0.5, 0.26, zf0 - 0.06, zf0, NEONB, "Neon" } } do
			local a, b = off(i, layer[1]), off(i + 1, layer[1])
			local d = (b - a).Unit
			local mid = (a + b) / 2
			Build.part(ar, layer[6], V(layer[4] - layer[3], layer[2], (b - a).Magnitude + 0.08), CFrame.fromMatrix(V(mid.X, mid.Y, (layer[3] + layer[4]) / 2), V(0, 0, 1), V(-d.Y, d.X, 0)), layer[5])
		end
	end
	-- the joints (2026-12-19, after Julie's phone playtest: "misaligned illuminated trim joints"):
	-- a round cap wherever two straight pieces meet, so the outline reads as one line. The arc's
	-- pieces kinked about 13 degrees at each joint, and the jambs met its tilted ends (about 37
	-- degrees, the arch being shallow) 0.1 apart. The neon cap stands 0.005 proud of the strip.
	local joints = {}
	for k = 1, #pts do
		table.insert(joints, off(k, 0.5))
	end
	for _, side in { { ARCH.x0 - 1.0, ARCH.x0 }, { ARCH.x1, ARCH.x1 + 1.0 } } do
		table.insert(joints, V((side[1] + side[2]) / 2, ARCH.side + 0.3, 0))
	end
	for _, cap in { { 0.26, zf0 - 0.065, zf0, NEONB, "NeonJoint" }, { 1.0, zf0, zf1, DEEP, "SurroundJoint" } } do
		local look = table.clone(cap[4])
		look.shape = Enum.PartType.Cylinder
		for _, p in joints do
			Build.part(ar, cap[5], V(cap[3] - cap[2], cap[1], cap[1]), CFrame.fromMatrix(V(p.X, p.Y, (cap[2] + cap[3]) / 2), V(0, 0, 1), V(0, 1, 0)), look)
		end
	end
	-- the roof and its end walls
	barrel(t, false, TUN.z0 - 0.4, TUN.z1 + 0.4, TUN_PTS, 0.6, 0.4, ROOF)
	gable(t, false, TUN.z0, TUN.z0 + 1, TUN_PTS, TUN_EAVE, WHITE)
	gable(t, false, TUN.z1 - 1, TUN.z1, TUN_PTS, TUN_EAVE, WHITE)
	edgeStrip(t, false, TUN.z0 - 0.46, TUN.z0 - 0.4, TUN_PTS, 0.3, 0.64, TEAL, "Edge")
	return t
end

function SPA.building()
	local m = section("Building")
	local b = WB.model(m, "Studio", { Height = 21, Roof = "Curved (barrel)" })
	-- the walls: openings for the reception's door and window, the three detailing doors (west); the
	-- reception's, the restroom's and the staff room's windows (north); the side doors (east)
	local W_HOLES = { { ENTRY[1], ENTRY[2], 0, 8.8 }, { -529.4, -524.0, 1.6, 9.6 } }
	for _, zc in DOORS do table.insert(W_HOLES, { zc - DOOR_W / 2, zc + DOOR_W / 2, 0, SHOPY + 10 }) end
	K.wall(b, "Wall", false, ST.z0, ST.z1, ST.x0, ST.x0 + 0.6, 0, EAVE, W_HOLES, WHITE)
	K.wall(b, "Wall", true, ST.x0 + 0.6, ST.x1, ST.z0, ST.z0 + 0.6, 0, EAVE, { { 639.2, 655.2, 1.6, 9.6 }, { 657.6, 660.4, 7.0, 9.4 }, { 664.0, 671.0, 3.2, 8.8 } }, WHITE)
	K.wall(b, "Wall", true, ST.x0 + 0.6, ST.x1, ST.z1 - 0.6, ST.z1, 0, EAVE, {}, WHITE)
	K.wall(b, "Wall", false, ST.z0 + 0.6, ST.z1 - 0.6, ST.x1 - 0.6, ST.x1, 0, EAVE, { { -532.4, -529.0, 0, 8.6 }, { -499.8, -496.4, 0, 8.6 } }, WHITE)
	-- the curved roof (its axis east-west: from the aisle it shows its arc), the gables, a teal edge
	barrel(b, true, ST.x0 - 0.4, ST.x1 + 0.4, ST_PTS, 0.6, 0.6, ROOF)
	gable(b, true, ST.x0, ST.x0 + 0.6, ST_PTS, EAVE, WHITE)
	gable(b, true, ST.x1 - 0.6, ST.x1, ST_PTS, EAVE, WHITE)
	edgeStrip(b, true, ST.x0 - 0.46, ST.x0 - 0.4, ST_PTS, 0.3, 0.64, TEAL, "Edge")
	-- the teal glass band (lettered in Signs), a charcoal plinth
	local band = K.onFace(b, FW, "Band", ST.z0 - 0.12, ST.z1 + 0.12, 10.8, 12.6, 0, 0.12, TEALGLASS)
	band:SetAttribute("Lettered", true)
	K.onFace(b, FN, "Band", ST.x0 - 0.12, ST.x1, 10.8, 12.6, 0, 0.12, TEALGLASS)
	K.onFace(b, FS, "Band", ST.x0 - 0.12, ST.x1 + 0.12, 10.8, 12.6, 0, 0.12, TEALGLASS)
	K.onFace(b, FE, "Band", ST.z0, ST.z1 + 0.12, 10.8, 12.6, 0, 0.12, TEALGLASS)
	-- the detailing doors; their thresholds
	for k, zc in DOORS do
		glazedDoor(b, k, zc)
		R(b, "Threshold", ST.x0, zc - DOOR_W / 2, ST.x0 + 0.6, zc + DOOR_W / 2, 0, SHOPY, CONC)
	end
	-- the reception's glazed corner: its door (glass, onto the landing), the windows
	R(b, "Threshold", ST.x0, ENTRY[1], ST.x0 + 0.6, ENTRY[2], 0, FLOOR, KERB)
	door(b, false, ENTRY[1], ENTRY[2], ST.x0 + 0.3, FLOOR, 8.8, DOORGLASS, "EntranceDoor")
	-- Wave A (Level 11); moved for Level 13 (Gameplay, 2026-12-25): the detailing building's way in is
	-- the staff door on the east face, onto the service walk, since the SUV in bay 1 fills the door from
	-- reception into the bays (the WorkEntrance tag Gameplay's route guide leads to; nothing visible)
	WB.workEntrance(b, V(ST.x1 - 0.3, FLOOR, (-532.4 + -529.0) / 2), V(1, 0, 0), "Precision Auto Spa", "staff door")
	R(b, "DoorFrame", ST.x0 - 0.05, ENTRY[1], ST.x0 + 0.65, ENTRY[1] + 0.15, FLOOR, 8.8, ALU)
	R(b, "DoorFrame", ST.x0 - 0.05, ENTRY[2] - 0.15, ST.x0 + 0.65, ENTRY[2], FLOOR, 8.8, ALU)
	R(b, "DoorFrame", ST.x0 - 0.05, ENTRY[1], ST.x0 + 0.65, ENTRY[2], 8.65, 8.8, ALU)
	window(b, FW, -529.4, -524.0, 1.6, 9.6, 1)
	window(b, FN, 639.2, 655.2, 1.6, 9.6, 3)
	window(b, FN, 657.6, 660.4, 7.0, 9.4, 0)
	window(b, FN, 664.0, 671.0, 3.2, 8.8, 1)
	canopy(m)
	tunnelShell(m)
	print("[AutoSpa] Building: the studio, the canopy, the tunnel's shell")
	return m
end

----------------------------------------------------------------------------------------------------
-- Tunnel: the wash equipment, south from the entrance. Each piece is its own model, a Pivot as its
-- PrimaryPart on the axis it would turn about, and says what it is and how it would move
-- (Equipment, Motion, Axis, Side: L the driver's side, east; R the passenger's, west). At rest
-- everything keeps to the sides (0.5 clear of the premium SUV on the cars' line) or overhead (above
-- 7.9). Nothing moves yet.
----------------------------------------------------------------------------------------------------
local function sprayArch(parent, name, z, applies, look)
	local m = pivotModel(parent, name, CFrame.new(TUNNEL_X, 6, z), { Equipment = "SprayArch", Applies = applies, Motion = "Spray" })
	R(m, "PostR", 678.2, z - 0.3, 678.8, z + 0.3, Y, 10.5, STAIN)
	R(m, "PostL", 693.2, z - 0.3, 693.8, z + 0.3, Y, 10.5, STAIN)
	R(m, "Beam", 678.2, z - 0.3, 693.8, z + 0.3, 10.5, 11.1, STAIN)
	local mr = R(m, "ManifoldR", 678.8, z - 0.1, 679.0, z + 0.1, 1.0, 10.3, look)
	local ml = R(m, "ManifoldL", 693.0, z - 0.1, 693.2, z + 0.1, 1.0, 10.3, look)
	local mt = R(m, "ManifoldTop", 679.0, z - 0.1, 693.0, z + 0.1, 10.3, 10.5, look)
	points(mr, "Nozzle", 5, "Y")
	points(ml, "Nozzle", 5, "Y")
	points(mt, "Nozzle", 6, "X")
	return m
end

local function wheelBrush(parent, side, xb, xh, wall, z)
	local y = Y + 1.3
	local s = if xh > xb then 1 else -1
	local m = pivotModel(parent, "WheelBrush_" .. side, CFrame.new(xb, y, z), { Equipment = "WheelBrush", Motion = "Spin", Axis = "X", Side = side })
	Build.part(m, "Brush", V(0.8, 2.6, 2.6), CFrame.new(xb, y, z), { color = BRISTLE.color, finish = BRISTLE.finish, shape = Enum.PartType.Cylinder })
	Build.part(m, "Hub", V(0.5, 0.9, 0.9), CFrame.new(xh, y, z), { color = CHAR_C, finish = PAINTED, shape = Enum.PartType.Cylinder })
	R(m, "Arm", xh + s * 0.25, z - 0.2, wall, z + 0.2, y - 0.2, y + 0.2, STAIN)
	R(m, "Mount", wall - s * 0.15, z - 0.8, wall, z + 0.8, y - 0.8, y + 0.8, CHAR)
	return m
end

local function wrapBrush(parent, side, x, wall, z)
	local s = if wall > x then 1 else -1
	local m = pivotModel(parent, "WrapBrush_" .. side, CFrame.new(x, 4.6, z), { Equipment = "WrapBrush", Motion = "Spin", Axis = "Y", Side = side, Swings = "About its wall mount" })
	WB.disc(m, "Brush", V(x, 0, z), 1.5, 0.8, 8.4, CLOTH)
	WB.disc(m, "Flange", V(x, 0, z), 1.52, 0.65, 0.85, CHAR)
	WB.disc(m, "Flange", V(x, 0, z), 1.52, 8.35, 8.55, CHAR)
	WB.disc(m, "Shaft", V(x, 0, z), 0.15, 8.55, 9.6, STAIN)
	WB.disc(m, "Motor", V(x, 0, z), 0.45, 9.6, 10.6, CHAR)
	R(m, "Arm", x, z - 0.2, wall, z + 0.2, 10.0, 10.4, STAIN)
	R(m, "Mount", wall - s * 0.2, z - 1.0, wall, z + 1.0, 9.4, 11.0, CHAR)
	return m
end

function SPA.tunnel()
	local m = section("Tunnel")
	m:SetAttribute("Station", "WashTunnel")
	m:SetAttribute("Area", "Tunnel")
	m:SetAttribute("Fits", FITS)
	m:SetAttribute("FitNote", NOPICKUP)
	m:SetAttribute("ConveyorLength", CONV[2] - CONV[1])
	m:SetAttribute("QueueCapacity", 3) -- one in the loading area, two on the conveyor

	-- the loading area: the attendant's place outside, the correlator that sets the left wheels on
	-- the conveyor, the entry signal facing the driver
	local ld = R(m, "LoadingArea", TIN.x0, TIN.z0, TIN.x1, CONV[1], Y, Y + 8, GHOST)
	ld.CanQuery = false
	ld.CanTouch = false
	station(ld, "TunnelLoading", 1, "Tunnel", { Fits = FITS })
	local cr = WB.model(m, "Correlator", { Equipment = "Correlator", Guides = "The left wheels onto the conveyor" })
	WB.strip(cr, "RailInner", V(686.6, 0, -531), V(LEFT_WHEELS - 0.9, 0, CONV[1]), 0.25, Y, Y + 0.35, STAIN)
	WB.strip(cr, "RailOuter", V(690.4, 0, -531), V(LEFT_WHEELS + 0.9, 0, CONV[1]), 0.25, Y, Y + 0.35, STAIN)
	local sg = pivotModel(m, "EntrySignal", CFrame.new(694.7, 8, -516.2), { Equipment = "EntrySignal", Motion = "Signal", Shows = "STOP / GO" })
	R(sg, "Housing", 694.2, -516.2, 695.0, -515.0, 6.4, 9.6, CHAR)
	R(sg, "Stop", 694.35, -516.26, 694.85, -516.2, 8.3, 9.3, { color = rgb(120, 20, 20), finish = PAINTED, collide = false })
	R(sg, "Go", 694.35, -516.26, 694.85, -516.2, 6.7, 7.7, { color = rgb(20, 90, 40), finish = PAINTED, collide = false })
	board(sg, "Instructions", 694.88, -521.0, 695.0, -516.6, 6.6, 9.2, "W", {
		{ "DRIVE ON SLOWLY", WHITE_T, 0.08, 0.34 },
		{ "Neutral  ·  Hands off  ·  Feet off", rgb(200, 236, 236), 0.44, 0.66 },
		{ "Stay in your car", rgb(200, 236, 236), 0.74, 0.92 },
	}, DEEP, 40)

	-- the conveyor (the left wheels ride it): the channel, its side angles, six rollers (separate)
	local cv = pivotModel(m, "Conveyor", CFrame.new(LEFT_WHEELS, Y, (CONV[1] + CONV[2]) / 2), { Equipment = "Conveyor", Motion = "Travel", Axis = "Z", Length = CONV[2] - CONV[1] })
	R(cv, "Channel", LEFT_WHEELS - 0.8, CONV[1], LEFT_WHEELS + 0.8, CONV[2], Y - 0.01, Y + 0.02, CHAR)
	R(cv, "Angle", LEFT_WHEELS - 0.95, CONV[1], LEFT_WHEELS - 0.8, CONV[2], Y, Y + 0.18, STAIN)
	R(cv, "Angle", LEFT_WHEELS + 0.8, CONV[1], LEFT_WHEELS + 0.95, CONV[2], Y, Y + 0.18, STAIN)
	R(cv, "EntryPlate", LEFT_WHEELS - 1.2, CONV[1] - 1, LEFT_WHEELS + 1.2, CONV[1], Y, Y + 0.06, STAIN)
	R(cv, "ExitPlate", LEFT_WHEELS - 1.2, CONV[2], LEFT_WHEELS + 1.2, CONV[2] + 1, Y, Y + 0.06, STAIN)
	for i = 1, 6 do
		local z = CONV[1] + 2.5 + (i - 1) * 5
		local rl = tube(cv, "Roller" .. i, V(LEFT_WHEELS - 0.7, Y + 0.2, z), V(LEFT_WHEELS + 0.7, Y + 0.2, z), 0.42, YSTEEL)
		rl:SetAttribute("Motion", "Travel")
	end

	-- the wash, south along the conveyor: pre-soak, the wheel brushes, the wrap brushes, the top
	-- brush, foam, rinse, spot-free rinse, the dryers
	sprayArch(m, "SprayArch_PreSoak", -512, "Pre-soak", { color = rgb(120, 190, 220), finish = Build.Finish.Metal })
	wheelBrush(m, "R", 680.6, 679.7, TIN.x0, -508)
	wheelBrush(m, "L", 690.4, 691.3, TIN.x1, -508)
	wrapBrush(m, "R", 679.7, TIN.x0, -503)
	wrapBrush(m, "L", 691.3, TIN.x1, -503)
	local tb = pivotModel(m, "TopBrush", CFrame.new(TUNNEL_X, 9.2, -497), { Equipment = "TopBrush", Motion = "Spin", Axis = "X", Lifts = true })
	tube(tb, "Brush", V(680.4, 9.2, -497), V(690.6, 9.2, -497), 2.6, CLOTHT)
	tube(tb, "Shaft", V(679.0, 9.2, -497), V(692.0, 9.2, -497), 0.3, STAIN)
	tube(tb, "Motor", V(690.6, 9.2, -497), V(691.8, 9.2, -497), 1.0, CHAR)
	R(tb, "ArmR", 678.6, -497.2, 679.0, -496.8, 9.0, 12.2, STAIN)
	R(tb, "ArmL", 692.0, -497.2, 692.4, -496.8, 9.0, 12.2, STAIN)
	R(tb, "MountR", TIN.x0, -497.6, 679.0, -496.4, 11.6, 12.6, CHAR)
	R(tb, "MountL", 692.0, -497.6, TIN.x1, -496.4, 11.6, 12.6, CHAR)
	sprayArch(m, "SprayArch_Foam", -493, "Triple foam", { color = TEAL_C, finish = Build.Finish.Metal })
	sprayArch(m, "SprayArch_Rinse", -490, "Rinse", { color = rgb(40, 104, 176), finish = Build.Finish.Metal })
	sprayArch(m, "SprayArch_SpotFree", -487, "Spot-free rinse", { color = rgb(236, 240, 242), finish = Build.Finish.Metal })
	for _, d in { { "R", TIN.x0, 679.6, 1 }, { "L", 693.4, TIN.x1, -1 } } do
		local x0, x1 = d[2], d[3]
		local face = if d[4] > 0 then x1 else x0
		local dr = pivotModel(m, "Dryer_" .. d[1], CFrame.new((x0 + x1) / 2, 4, -482.75), { Equipment = "Dryer", Motion = "Blow", Side = d[1] })
		R(dr, "Housing", x0, -484, x1, -481.5, Y, 7.4, WHITEP)
		R(dr, "Stripe", x0, -484.02, x1, -481.48, 6.2, 6.6, TEAL)
		R(dr, "Outlet", face - 0.1, -483.6, face + 0.1, -481.9, 1.0, 6.0, CHAR)
		WB.disc(dr, "Motor", V((x0 + x1) / 2, 0, -482.75), 0.7, 7.4, 8.6, STAIN)
	end
	local dt = pivotModel(m, "Dryer_Top", CFrame.new(TUNNEL_X, 10, -482.75), { Equipment = "Dryer", Motion = "Blow", Side = "Top" })
	R(dt, "Beam", TIN.x0, -483.2, TIN.x1, -482.4, 12.0, 12.6, STAIN)
	R(dt, "Housing", 681.5, -484, 689.5, -481.5, 9.0, 11.0, WHITEP)
	R(dt, "Stripe", 681.48, -484.02, 689.52, -481.48, 10.4, 10.7, TEAL)
	R(dt, "Outlet", 682.0, -483.6, 689.0, -481.9, 8.85, 9.0, CHAR)
	for _, x in { 683.5, 687.5 } do WB.disc(dt, "Motor", V(x, 0, -482.75), 0.6, 11.0, 12.0, STAIN) end

	-- the tunnel's light: five bars on the centre line, hung from the roof; the blue neon lines
	-- along the walls (they glow; no lights)
	local lt = WB.model(m, "TunnelLights")
	for _, z in { -530, -518, -506, -494, -482 } do
		local bar = R(lt, "LightBar", 683.5, z - 0.5, 689.5, z + 0.5, 17.8, 18.0, NEON)
		WB.disc(lt, "Hanger", V(686.5, 0, z), 0.06, 18.0, 22.95, STAIN)
		lamp(bar, Enum.NormalId.Bottom, 1.2, 22)
	end
	R(lt, "NeonLine", TIN.x0, TUN.z0 + 1, TIN.x0 + 0.12, TUN.z1 - 1, 16.1, 16.3, NEONB)
	R(lt, "NeonLine", TIN.x1 - 0.12, TUN.z0 + 1, TIN.x1, TUN.z1 - 1, 16.1, 16.3, NEONB)
	print("[AutoSpa] Tunnel: the correlator, the conveyor, the signal, four spray arches, six brushes, three dryers, the lights")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
local OI = box(ST.x0 + 0.6, ST.x1 - 0.6, ST.z0 + 0.6, OFF_Z - 0.125) -- the office inside (floor 0.8)
local WC_X = { 656, 662 } -- the partitions: reception | restroom | staff room

-- The office: the reception and lounge (the counter with its low section, the cashier's terminal,
-- the lounge's chairs at the window into bay 1, coffee, the wash menu), the accessible restroom
-- (from the reception), the staff room (its side door to the service walk; its door to the supplies).
local function office(m)
	local of = WB.model(m, "Office")
	R(of, "Slab", OI.x0, OI.z0, OI.x1, OI.z1, 0, FLOOR - 0.05, KERB)
	R(of, "Ceiling", OI.x0, OI.z0, OI.x1, OI.z1, CEIL, CEIL + 0.2, CEILING)
	-- the wall to the bays (to the eaves): the lounge's window, the staff's doors (steps down)
	K.wall(of, "BayWall", true, ST.x0 + 0.6, ST.x1 - 0.6, OFF_Z - 0.125, OFF_Z + 0.125, 0, EAVE, { { 640.0, 650.0, 3.6, 8.4 }, { 652.4, 655.6, 0, 8.6 }, { 667.0, 670.4, 0, 8.6 } }, LINING)
	R(of, "ViewGlass", 640.0, OFF_Z - 0.04, 650.0, OFF_Z + 0.04, 3.6, 8.4, GLASS)
	partition(of, false, OI.z0, OI.z1, WC_X[1], { { -533.6, -530.0, FLOOR, 8.6 } })
	partition(of, false, OI.z0, OI.z1, WC_X[2], {})

	-- the reception and lounge
	local rp = WB.model(of, "Reception")
	R(rp, "Floor", OI.x0, OI.z0, WC_X[1] - 0.125, OI.z1, FLOOR - 0.05, FLOOR, TILEF)
	local c = counter(rp, "ServiceCounter", 650.5, -527.8, 652.3, OI.z1 - 0.1, 3.6)
	R(c, "LowTop", 650.4, -529.5, 652.4, -527.8, FLOOR + 2.6, FLOOR + 2.8, QUARTZ) -- (2.8 high, for wheelchair users)
	R(c, "LowBody", 650.5, -529.4, 652.3, -527.8, FLOOR + 0.4, FLOOR + 2.6, TEAL)
	libComputer(c, "DeskComputer", V(651.4, FLOOR + 3.6, -525.6), V(1, 0, 0)) -- (the staff's side)
	station(lib(c, "TCPosTerminal", V(651.2, FLOOR + 2.8, -528.6), V(-1, 0, 0), "tiny"), "Cashier", 1, "Reception")
	chair(rp, 653.6, -525.6, V(-1, 0, 0))
	station(c, "ServiceAdvisor", 1, "Reception", { Does = "Detailing check-in, wash memberships" })
	station(R(rp, "CheckInPoint", 646.4, -530.0, 650.3, -527.0, FLOOR, FLOOR + 6, GHOST), "DetailingCheckIn", 1, "Reception")
	board(rp, "WashMenu", WC_X[1] - 0.2, -529.2, WC_X[1] - 0.125, -524.6, FLOOR + 4.6, FLOOR + 7.8, "W", {
		{ "OUR WASHES", WHITE_T, 0.08, 0.26 },
		{ "Express  ·  Deluxe  ·  Ultimate", rgb(200, 236, 236), 0.36, 0.56 },
		{ "Hand detailing by appointment", rgb(200, 236, 236), 0.66, 0.84 },
	}, DEEP, 40)
	board(rp, "RestroomSign", WC_X[1] - 0.2, -533.4, WC_X[1] - 0.125, -530.2, FLOOR + 8.2, FLOOR + 9.2, "W", { { "RESTROOM", WHITE_T, 0.15, 0.85 } }, SIGNBLUE, 60)
	local la = WB.model(rp, "Lounge")
	for _, x in { 642.2, 644.2, 646.2, 648.2 } do chair(la, x, -525.5, V(0, 0, 1)) end
	local cf = counter(la, "CoffeeStation", OI.x0 + 0.1, -525.6, 640.6, OI.z1 - 0.1, 3.1, WHITEP)
	lib(cf, "TCCoffeeBrewer", V(639.7, FLOOR + 3.1, -524.7), V(0, 0, -1), "tiny", 0.75)
	station(la, "WaitingArea", 1, "Reception", { Views = "Detailing bay 1" })
	lamp(panel(rp, 645, -529.5, 2.4, 1.2, CEIL), nil, 0.9, 22)
	panel(rp, 652.6, -531.5, 2.0, 1.2, CEIL)
	R(rp, "Step", 652.4, OFF_Z + 0.125, 655.6, OFF_Z + 0.7, SHOPY, 0.55, KERB) -- (clear of bay 1's work zone)
	R(rp, "Threshold", 652.4, OFF_Z - 0.125, 655.6, OFF_Z + 0.125, 0, FLOOR, KERB)
	door(rp, true, 652.4, 655.6, OFF_Z, FLOOR, 8.6, DOORS_L, "BayDoor")

	-- the restroom (one, accessible): the toilet in the far corner, the grab bars on the side and back
	-- walls, the vanity and mirror on the side wall by the door
	local rr = WB.model(of, "Restroom")
	R(rr, "Floor", WC_X[1] + 0.125, OI.z0, WC_X[2] - 0.125, OI.z1, FLOOR - 0.05, FLOOR, WTILE)
	door(rr, false, -533.6, -530.0, WC_X[1], FLOOR, 8.6, DOORS_L, "Door")
	local wx = WC_X[2] - 0.125
	lib(rr, "SawyerToilet", V(wx - 1.25, FLOOR, OI.z1 - 1.475), V(0, 0, -1), "solid")
	libGrabBar(rr, V(wx - 0.05, FLOOR + 2.9, OI.z1 - 1.0), V(wx - 0.05, FLOOR + 2.9, OI.z1 - 4.6), V(-1, 0, 0))
	libGrabBar(rr, V(wx - 4.0, FLOOR + 3.5, OI.z1), V(wx - 0.4, FLOOR + 3.5, OI.z1), V(0, 0, -1))
	lib(rr, "SawyerVanity", V(wx - 1.125, FLOOR, -531.6), V(-1, 0, 0), "solid")
	R(rr, "Mirror", wx - 0.06, -532.8, wx, -530.4, FLOOR + 4.2, FLOOR + 7.2, MIRROR)
	lamp(panel(rr, 659, -528.8, 2, 1.2, CEIL), nil, 0.7, 14)
	station(rr, "Restroom", 1, "Restroom", { Accessible = true })

	-- the staff room: lockers, a counter with a sink, a fridge, the break-room table and four chairs;
	-- its side door (a step down to the service walk), its door to the supplies (a step down)
	local sr = WB.model(of, "StaffRoom")
	R(sr, "Floor", WC_X[2] + 0.125, OI.z0, OI.x1, OI.z1, FLOOR - 0.05, FLOOR, VINYL)
	for i = 0, 2 do
		local z0 = OI.z0 + 0.2 + i * 1.45
		R(sr, "Locker", WC_X[2] + 0.2, z0, WC_X[2] + 1.9, z0 + 1.4, FLOOR, FLOOR + 7, { color = TEAL_C, finish = Build.Finish.Metal })
		R(sr, "LockerVent", WC_X[2] + 1.9, z0 + 0.4, WC_X[2] + 1.93, z0 + 1.0, FLOOR + 5.6, FLOOR + 6.4, CHAR)
	end
	counter(sr, "Counter", 666.0, OI.z0 + 0.05, 671.0, -532.0, 3.1, WHITEP)
	R(sr, "Sink", 667.4, -533.5, 668.6, -532.4, FLOOR + 3.0, FLOOR + 3.12, STAIN)
	lib(sr, "CateringMiniFridge", V(665.0, FLOOR, -533.0), V(0, 0, 1), "solid")
	lib(sr, "BreakroomTable", V(665.2, FLOOR, -527.6), V(0, 0, -1), "solid")
	for _, cx in { 664.4, 666.0 } do
		lib(sr, "EventBanquetChair", V(cx, FLOOR, -529.45), V(0, 0, 1), "soft")
		lib(sr, "EventBanquetChair", V(cx, FLOOR, -525.75), V(0, 0, -1), "soft")
	end
	R(sr, "Threshold", ST.x1 - 0.6, -532.4, ST.x1, -529.0, 0, FLOOR, KERB)
	R(sr, "Step", ST.x1, -532.4, ST.x1 + 0.9, -529.0, SHOPY, 0.55, KERB)
	door(sr, false, -532.4, -529.0, ST.x1 - 0.3, FLOOR, 8.6, DOORS_L, "SideDoor")
	R(sr, "Threshold", 667.0, OFF_Z - 0.125, 670.4, OFF_Z + 0.125, 0, FLOOR, KERB)
	R(sr, "Step", 667.0, OFF_Z + 0.125, 670.4, OFF_Z + 0.9, SHOPY, 0.55, KERB)
	door(sr, true, 667.0, 670.4, OFF_Z, FLOOR, 8.6, DOORS_L, "SuppliesDoor")
	lamp(panel(sr, 668.5, -528.0, 2, 1.2, CEIL), nil, 0.7, 14)
	station(sr, "StaffRoom", 1, "StaffRoom")
end

-- A detailing cart (two trays of products, a towel stack, a handle), its length along X.
local function detailingCart(parent, x0, z0, x1, z1)
	local m = WB.model(parent, "DetailingCart")
	local y = SHOPY
	R(m, "Base", x0, z0, x1, z1, y + 0.3, y + 0.5, CHAR)
	R(m, "Tray", x0, z0, x1, z1, y + 2.4, y + 2.6, CHAR)
	R(m, "End", x0, z0, x0 + 0.12, z1, y + 0.3, y + 2.6, STAIN)
	R(m, "End", x1 - 0.12, z0, x1, z1, y + 0.3, y + 2.6, STAIN)
	R(m, "Castors", x0 + 0.1, z0 + 0.1, x1 - 0.1, z1 - 0.1, y, y + 0.3, { color = rgb(30, 30, 32), finish = { material = Enum.Material.Rubber } })
	local zc = (z0 + z1) / 2
	for i, col in { TEAL_C, rgb(250, 250, 246), rgb(40, 104, 176), rgb(242, 194, 48) } do
		WB.disc(m, "Bottle", V(x0 + 0.35 + (i - 1) * 0.45, 0, zc), 0.16, y + 2.6, y + 3.4, { color = col, finish = PAINTED, collide = false })
	end
	R(m, "Towels", x1 - 1.0, z0 + 0.15, x1 - 0.2, z1 - 0.15, y + 0.5, y + 1.3, { color = rgb(70, 150, 200), finish = { material = Enum.Material.Fabric } })
	R(m, "Bucket", x0 + 0.2, z0 + 0.2, x0 + 1.0, z1 - 0.2, y + 0.5, y + 1.4, { color = TEAL_C, finish = PAINTED })
	rod(m, "Handle", V(x0 - 0.2, y + 3.0, z0 + 0.1), V(x0 - 0.2, y + 3.0, z1 - 0.1), 0.1, STAIN)
	station(m, "DetailingCart", nil, "Detailing")
	return m
end

-- The three detailing bays: open plan, painted lines, a car backed in to the stop line (3.5 off
-- the back wall); round it a work zone 3 wide kept clear (an invisible box for the gameplay to come);
-- a cart by the door, a hose and vacuum boom overhead, a drain, a light.
local function bays(m)
	local by = WB.model(m, "Bays")
	R(by, "Floor", ST.x0 + 0.6, OFF_Z + 0.125, BAY_BACK - 0.125, ST.z1 - 0.6, 0, SHOPY, EPOXY)
	for _, z in { -508.5, -493.5 } do R(by, "BayLine", 639.0, z - 0.12, BAY_BACK - 0.5, z + 0.12, SHOPY, SHOPY + 0.02, PAINT) end
	local CART = { { 6.1, 7.4 }, { 6.1, 7.4 }, { -7.4, -6.1 } } -- by the door's pier (bay 3's north: its south pier is narrow)
	for k, zc in DOORS do
		local b = WB.model(by, "Bay" .. k)
		station(b, "DetailingBay", k, "Detailing", { Fits = FITS, FitNote = "Staff back the cars in off the aisle", WorkClearance = 3, CarFacing = "West (backed in)" })
		local car0 = BAY_BACK - BAY_REAR - 16.8 -- the premium SUV, the longest that fits
		local wz = R(b, "WorkZone", car0 - 3, zc - 6.8, BAY_BACK - 0.5, zc + 6.8, SHOPY, SHOPY + 7, GHOST)
		wz.CanQuery = false
		wz.CanTouch = false
		wz:SetAttribute("WorkZone", true)
		wz:SetAttribute("Note", "The car and 3 all round; nothing stands here")
		local cs = R(b, "CarSpot", car0, zc - 3.8, BAY_BACK - BAY_REAR, zc + 3.8, SHOPY, SHOPY + 7, GHOST)
		cs.CanQuery = false
		cs.CanTouch = false
		R(b, "StopLine", BAY_BACK - BAY_REAR - 0.1, zc - 4.5, BAY_BACK - BAY_REAR + 0.1, zc + 4.5, SHOPY, SHOPY + 0.02, YPAINT)
		R(b, "Drain", 651.4, zc - 0.6, 652.6, zc + 0.6, SHOPY, SHOPY + 0.012, DRAIN)
		floorWords(b, V(1, 0, 0), { { at = V(640.6, 0, zc), w = 2.2, h = 2.2, text = tostring(k), colour = TEAL_C } }, SHOPY)
		local cz = CART[k]
		detailingCart(b, 638.75, zc + cz[1], 641.25, zc + cz[2])
		local bm = WB.model(b, "HoseBoom", { Supplies = "Water, air, vacuum" })
		R(bm, "Mount", BAY_BACK - 0.4, zc - 0.4, BAY_BACK - 0.125, zc + 0.4, 11.0, 12.0, CHAR)
		R(bm, "Arm", 652.0, zc - 0.15, BAY_BACK - 0.4, zc + 0.15, 11.4, 11.7, STAIN)
		tube(bm, "Reel", V(652.0, 11.0, zc - 0.5), V(652.0, 11.0, zc + 0.5), 1.2, TEAL)
		WB.disc(bm, "HoseDrop", V(652.0, 0, zc), 0.1, 8.2, 10.4, HOSE)
		WB.disc(bm, "Nozzle", V(652.0, 0, zc), 0.16, 7.7, 8.2, CHARD)
		station(bm, "HoseBoom", k, "Detailing")
		local zr = ST_PTS[1][2] -- (the roof over the bay's centre)
		for i = 1, #ST_PTS - 1 do if zc >= ST_PTS[i][1] and zc <= ST_PTS[i + 1][1] then zr = math.min(ST_PTS[i][2], ST_PTS[i + 1][2]) end end
		local lp = panel(b, 652, zc, 8, 2, 13.0)
		WB.disc(b, "Hanger", V(652, 0, zc), 0.06, 13.0, zr - 0.05, STAIN)
		lamp(lp, Enum.NormalId.Bottom, 1.0, 20)
	end
	return by
end

-- Behind the bays: the supplies room (shelving, the utility sink) and the wash plant room (the water
-- reclaim tanks, the pumps, the chemical drums, the control panel; pipes over the service walk to
-- the tunnel). Their doors from bays 1 and 3, the staff room and the service walk.
local function backRooms(m)
	local br = WB.model(m, "BackRooms")
	local X0, X1 = BAY_BACK + 0.125, ST.x1 - 0.6
	R(br, "Floor", X0, OFF_Z + 0.125, X1, ST.z1 - 0.6, 0, SHOPY, CONC)
	K.wall(br, "BackWall", false, OFF_Z + 0.125, ST.z1 - 0.6, BAY_BACK - 0.125, BAY_BACK + 0.125, 0, 12.2, { { -521.0, -517.6, 0, 8.6 }, { -490.0, -486.6, 0, 8.6 } }, LINING)
	partition(br, true, X0, X1, -501, {}, LINING, 0, 12)
	R(br, "Ceiling", X0, OFF_Z + 0.125, X1, ST.z1 - 0.6, 12.0, 12.2, CEILING)
	door(br, false, -521.0, -517.6, BAY_BACK, SHOPY, 8.6, DOORS_L, "SuppliesDoor")
	door(br, false, -490.0, -486.6, BAY_BACK, SHOPY, 8.6, DOORS_L, "PlantDoor")
	R(br, "Threshold", ST.x1 - 0.6, -499.8, ST.x1, -496.4, 0, SHOPY, CONC)
	door(br, false, -499.8, -496.4, ST.x1 - 0.3, SHOPY, 8.6, DOORS_L, "ServiceDoor")

	local su = WB.model(br, "Supplies")
	shelving(su, "Shelving", 671.4, -522.9, X1 - 0.05, -515.5, SHOPY, 7.0, 3, 2)
	shelving(su, "Shelving", 671.4, -514.5, X1 - 0.05, -507.1, SHOPY, 7.0, 3, 5)
	counter(su, "UtilitySink", X0 + 0.1, -503.0, 668.4, -501.2, 3.0, WHITEP, STAIN, SHOPY)
	R(su, "Basin", X0 + 0.5, -502.7, 668.0, -501.5, SHOPY + 2.95, SHOPY + 3.02, CHAR)
	panel(su, 670, -512, 2, 1.2, 12.0)
	station(su, "DetailingSupplies", 1, "Supplies", { Holds = "Polishes, towels, pads, chemicals" })

	local pl = WB.model(br, "WashPlant")
	for _, z in { -485.0, -481.4 } do
		WB.disc(pl, "ReclaimTank", V(670.0, 0, z), 1.5, SHOPY, SHOPY + 7.2, { color = rgb(40, 104, 176), finish = PAINTED })
		WB.disc(pl, "TankLid", V(670.0, 0, z), 1.2, SHOPY + 7.2, SHOPY + 7.4, CHAR)
	end
	R(pl, "PumpSkid", 670.5, -495.5, X1 - 0.1, -491.5, SHOPY, SHOPY + 0.4, CHAR)
	for _, z in { -494.4, -492.6 } do tube(pl, "Pump", V(671.0, SHOPY + 1.2, z), V(673.0, SHOPY + 1.2, z), 1.3, { color = TEAL_C, finish = Build.Finish.Metal }) end
	for i = 0, 2 do WB.disc(pl, "ChemicalDrum", V(667.4 + i * 1.0, 0, -500.0), 0.45, SHOPY, SHOPY + 3.0, { color = if i == 1 then rgb(250, 250, 246) else rgb(40, 104, 176), finish = PAINTED }) end
	R(pl, "ControlPanel", 670.5, -500.875, 672.5, -500.55, SHOPY + 3.0, SHOPY + 6.5, { color = rgb(214, 218, 220), finish = Build.Finish.Metal })
	for _, z in { -493.9, -493.1 } do
		WB.disc(pl, "Riser", V(671.8, 0, z), 0.18, SHOPY + 2.0, 11.0, STAIN)
		tube(pl, "Pipe", V(671.8, 11.0, z), V(TUN.x0 + 0.5, 11.0, z), 0.36, STAIN)
	end
	panel(pl, 669, -490, 2, 1.2, 12.0)
	station(pl, "WashPlant", 1, "WashPlant", { Does = "Water reclaim, pumps, chemical dosing" })
	return br
end

function SPA.interior()
	local m = section("Interior")
	office(m)
	bays(m)
	backRooms(m)
	print("[AutoSpa] Interior: built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Stations: the pay stations (facing their lanes, the driver's window side), the vacuum stations
-- (each its boom over its space), the vacuums' light.
----------------------------------------------------------------------------------------------------
local function payStation(parent, lane, x, z)
	local m = WB.model(parent, "PayStation" .. lane)
	local y = WALKY
	R(m, "Plinth", x - 0.8, z - 0.5, x + 0.8, z + 0.5, y, y + 0.3, CONC)
	R(m, "Body", x - 0.65, z - 0.45, x + 0.65, z + 0.4, y + 0.3, y + 5.0, WHITEP)
	R(m, "Cap", x - 0.75, z - 0.55, x + 0.75, z + 0.65, y + 5.0, y + 5.6, TEAL)
	R(m, "Hood", x - 0.7, z + 0.4, x + 0.7, z + 0.95, y + 3.95, y + 4.1, CHAR)
	local scr = R(m, "Screen", x - 0.45, z + 0.4, x + 0.45, z + 0.44, y + 2.7, y + 3.8, SCREEN)
	words(scr, FACE.S, {
		{ "WELCOME", WHITE_T, 0.1, 0.3 },
		{ "Choose your wash", rgb(180, 230, 230), 0.38, 0.56 },
		{ "Tap or insert card", rgb(200, 204, 210), 0.68, 0.86 },
	}, 80, BRAND)
	R(m, "CardReader", x - 0.35, z + 0.4, x + 0.05, z + 0.56, y + 2.0, y + 2.6, CHAR)
	R(m, "ReceiptSlot", x + 0.15, z + 0.4, x + 0.45, z + 0.46, y + 2.25, y + 2.35, CHAR)
	R(m, "Intercom", x + 0.2, z + 0.4, x + 0.45, z + 0.45, y + 2.45, y + 2.7, STAIN)
	local plate = R(m, "LanePlate", x - 0.5, z + 0.65, x + 0.5, z + 0.67, y + 5.1, y + 5.5, TEAL)
	words(plate, FACE.S, { { "LANE " .. lane, WHITE_T, 0.1, 0.9 } }, 80, BRAND)
	station(m, "PayStation", lane, "PayLanes", { Lane = lane, Fits = FITS, Faces = "The driver's window" })
	return m
end

local function vacuumStation(parent, n, at, toward)
	local m = WB.model(parent, "VacuumStation" .. n)
	local x, z = at.X, at.Z
	WB.disc(m, "Pad", V(x, 0, z), 1.0, Y, Y + 0.15, CONC)
	WB.disc(m, "Canister", V(x, 0, z), 0.7, Y + 0.15, Y + 3.4, STAIN)
	WB.disc(m, "Band", V(x, 0, z), 0.72, Y + 2.6, Y + 3.0, TEAL)
	WB.disc(m, "Lid", V(x, 0, z), 0.76, Y + 3.4, Y + 3.6, WHITEP)
	WB.disc(m, "Column", V(x, 0, z), 0.16, Y + 3.6, Y + 10.6, STAIN)
	local t = V(toward.X, 0, toward.Z).Unit
	local tip = V(x, Y + 10.4, z) + t * 5.2
	rod(m, "Boom", V(x, Y + 10.4, z), tip, 0.25, STAIN)
	WB.disc(m, "Swivel", V(x, 0, z), 0.24, Y + 10.2, Y + 10.7, TEAL)
	WB.disc(m, "Hose", V(tip.X, 0, tip.Z), 0.14, tip.Y - 2.4, tip.Y, HOSE)
	WB.disc(m, "Nozzle", V(tip.X, 0, tip.Z), 0.2, tip.Y - 2.9, tip.Y - 2.4, CHARD)
	local pc = V(x, 0, z) + t * 0.72
	local cp = Build.part(m, "Controls", V(0.9, 0.8, 0.1), CFrame.lookAt(V(pc.X, Y + 1.9, pc.Z), V(pc.X, Y + 1.9, pc.Z) + t), CHAR)
	words(cp, Enum.NormalId.Front, { { "VACUUM " .. n, WHITE_T, 0.1, 0.45 }, { "Press to start", rgb(160, 230, 200), 0.55, 0.85 } }, 80, BRAND)
	station(m, "VacuumStation", n, "Vacuums", { Fits = FITS, Accessible = n == 1, Serves = "Vacuum space " .. n })
	return m
end

function SPA.stations()
	local m = section("Stations")
	local pay = WB.model(m, "PayLanes", { QueueCapacity = 4, Note = "Two cars a lane, clear of the Loop and its walk" })
	payStation(pay, 1, KIOSK_X[1], (KIOSK1.z0 + KIOSK1.z1) / 2)
	payStation(pay, 2, KIOSK_X[2], (ISLAND2.z0 + ISLAND2.z1) / 2)
	for _, x in { ISLAND2.x0 + 0.6, ISLAND2.x1 - 0.6, KIOSK_X[2] - 1.6 } do K.bollard(pay, x, -547.5, WALKY) end
	local vc = WB.model(m, "Vacuums")
	for n = 1, 3 do
		local toward = if n == 1 then V(1, 0, -0.1) else (V(VAC_X, 0, VAC[n]) - VAC_PED[n])
		vacuumStation(vc, n, VAC_PED[n], toward)
	end
	-- the light: a pole in the birch grove, its head over the spaces
	local f = WB.model(vc, "LightPole", { Lit = true })
	local px, pz = 609.0, -469.4
	WB.disc(f, "Footing", V(px, 0, pz), 0.5, BED_Y - 0.05, BED_Y + 0.8, KERB)
	WB.disc(f, "Pole", V(px, 0, pz), 0.22, BED_Y + 0.8, 18.4, POLE)
	local tip = V(px, 18.0, pz - 4.0)
	rod(f, "Arm", V(px, 18.0, pz), tip, 0.2, POLE)
	R(f, "Head", tip.X - 0.7, tip.Z - 0.7, tip.X + 0.7, tip.Z + 0.7, 17.7, 18.1, POLE)
	local lens = R(f, "Lens", tip.X - 0.6, tip.Z - 0.6, tip.X + 0.6, tip.Z + 0.6, 17.64, 17.7, NEON)
	lens:AddTag("WestbridgeNightLight")
	lamp(lens, Enum.NormalId.Bottom, 1.3, 44)
	board(f, "VacuumsSign", px + 0.22, pz - 0.9, px + 0.3, pz + 0.9, 9.0, 10.4, "E", { { "VACUUMS", WHITE_T, 0.15, 0.85 } }, TEAL, 60)
	print("[AutoSpa] Stations: two pay stations, three vacuum stations, the vacuums' light")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the name on the studio's west gable (and its water drop), the words on the teal band,
-- EXPRESS WASH over the tunnel's entrance, THANK YOU over its exit, the drive sign at the walk in,
-- the accessible vacuum's sign, the lane signs under the canopy.
----------------------------------------------------------------------------------------------------
function SPA.signs()
	local m = section("Signs")
	local nm = WB.model(m, "Name")
	local zc = (ST.z0 + ST.z1) / 2
	board(nm, "Name", ST.x0 - 0.14, -522, ST.x0 - 0.02, -491, 15.0, 17.4, "W", { { "PRECISION AUTO SPA", TEAL_C, 0.02, 0.98 } }, WHITED, 40)
	Build.part(nm, "Drop", V(0.12, 1.8, 1.8), CFrame.new(ST.x0 - 0.08, 18.7, zc), { color = TEAL_C, finish = PAINTED, shape = Enum.PartType.Cylinder, collide = false })
	for _, s in { -1, 1 } do
		wedge(nm, "DropTip", V(ST.x0 - 0.08, 19.13, zc), V(ST.x0 - 0.08, 20.5, zc), V(ST.x0 - 0.08, 19.13, zc + s * 0.79), 0.12, TEALD)
	end
	local band
	for _, c in root().Building.Studio:GetChildren() do if c:GetAttribute("Lettered") then band = c end end
	if band then
		words(band, FACE.W, {
			{ "RECEPTION", WHITE_T, 0.18, 0.82, x0 = 0.01, x1 = 0.18 },
			{ "DETAILING STUDIO", WHITE_T, 0.18, 0.82, x0 = 0.4, x1 = 0.82 },
		}, 30, BRAND)
	end
	board(m, "ExpressWash", 680.5, TUN.z0 - 0.18, 692.5, TUN.z0, 14.6, 16.4, "N", { { "EXPRESS WASH", WHITE_T, 0.1, 0.9 } }, TEAL, 40)
	board(m, "ThankYou", 681, TUN.z1, 692, TUN.z1 + 0.18, 13.6, 15.2, "S", { { "THANK YOU  ·  DRIVE SAFELY", WHITE_T, 0.12, 0.88 } }, TEAL, 40)
	postSign(m, "DriveSign", 599.15, -535.85, WALKY, 3.0, 2.2, WALKY + 4.0, V(-1, 0, 0), WHITEP, {
		{ "PRECISION AUTO SPA", TEAL_C, 0.06, 0.32 },
		{ "ENTER", CHAR_C, 0.42, 0.68, x0 = 0.04, x1 = 0.46 },
		{ "EXIT", CHAR_C, 0.42, 0.68, x0 = 0.54, x1 = 0.96 },
		{ "Cars and SUVs only", GREY_T, 0.76, 0.94 },
	})
	postSign(m, "AccessibleSign", 599.45, -511.3, Y, 1.4, 1.9, Y + 4.4, -VAC_F, SIGNBLUE, {
		{ "ACCESSIBLE", WHITE_T, 0.1, 0.42 },
		{ "VACUUM", WHITE_T, 0.48, 0.78 },
	})
	for lane = 1, 2 do
		local z = LANE_Z[lane]
		board(m, "LaneSign", CANOPY.x0 + 0.9, z - 2.2, CANOPY.x0 + 1.0, z + 2.2, 9.4, 10.9, "W", { { "LANE " .. lane, WHITE_T, 0.08, 0.5 }, { "PAY HERE", rgb(200, 236, 236), 0.56, 0.9 } }, TEAL, 40)
		R(m, "Hanger", CANOPY.x0 + 0.92, z - 0.05, CANOPY.x0 + 0.98, z + 0.05, 10.9, 12.0, STAIND)
	end
	print("[AutoSpa] Signs: the name, the band, the tunnel's, the drive sign, the accessible sign, the lane signs")
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles: from the library only (the builders make no vehicles): a sedan paying at lane 1, an SUV
-- on the conveyor, a sedan at vacuum 2 and (Level 13 details four cars) at vacuum 3, an SUV and a
-- sedan backed into detailing bays 1 and 3.
----------------------------------------------------------------------------------------------------
local SEDAN, SUV = 15.65, 15.87
local PLACED = {
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(KIOSK_X[1] + 7.5 - SEDAN / 2, Y, LANE_Z[1]), facing = V(1, 0, 0), role = "Paying at lane 1" },
	{ kind = "SUV", model = "SUV", traffic = true, at = V(TUNNEL_X, Y, -499), facing = V(0, 0, 1), role = "In the wash" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(VAC_X, Y, VAC[2]), facing = VAC_F, role = "At vacuum 2" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(VAC_X, Y, VAC[3]), facing = VAC_F, role = "At vacuum 3" },
	{ kind = "SUV", model = "SUV", traffic = true, at = V(BAY_BACK - BAY_REAR - SUV / 2, SHOPY, DOORS[1]), facing = V(-1, 0, 0), role = "Being detailed" },
	{ kind = "Sedan", model = "Sedan", traffic = true, at = V(BAY_BACK - BAY_REAR - SEDAN / 2, SHOPY, DOORS[3]), facing = V(-1, 0, 0), role = "Being detailed" },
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
		warn("[AutoSpa] missing the library's " .. s.model)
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

function SPA.vehicles()
	local m = section("Vehicles")
	local placed, missing = 0, {}
	for _, s in PLACED do
		if placeVehicle(m, s) then placed += 1 else table.insert(missing, s.model) end
	end
	print(string.format("[AutoSpa] Vehicles: %d placed; missing: %s", placed, if #missing > 0 then table.concat(missing, ", ") else "none"))
	return m
end

----------------------------------------------------------------------------------------------------
-- The master asset library: the new car-wash pieces built from parts, for the automotive
-- businesses, training facilities and Cedarbrook to come.
--   require(kit.AutoSpa).saveLibrary(game.ServerStorage.GrindLineAssets)
-- Each copy: its pivot at the base centre (the tunnel's pieces keep their Pivot part, the axis they
-- turn about), moved to the origin, the facing it has on site kept; `Source`, `LibraryKind`,
-- `About`, `Uses` and `FirstUsed` set.
----------------------------------------------------------------------------------------------------
local LIBRARY = {
	{ "PayStation", { "Stations", "PayLanes", "PayStation1" }, "Pay station: screen, card reader, hood (faces +Z)" },
	{ "VacuumStation", { "Stations", "Vacuums", "VacuumStation2" }, "Vacuum station: canister, column, boom and hose" },
	{ "WashConveyor", { "Tunnel", "Conveyor" }, "Tunnel conveyor, 30 long, six separate rollers" },
	{ "WashSprayArch", { "Tunnel", "SprayArch_Rinse" }, "Spray arch: posts, beam, manifolds, Nozzle points" },
	{ "WashWheelBrush", { "Tunnel", "WheelBrush_R" }, "Wheel brush, arm, wall mount (spins about X)" },
	{ "WashWrapBrush", { "Tunnel", "WrapBrush_R" }, "Wrap brush, motor, arm, mount (spins about Y)" },
	{ "WashTopBrush", { "Tunnel", "TopBrush" }, "Top brush, arms, mounts (spins about X, lifts)" },
	{ "WashDryer", { "Tunnel", "Dryer_R" }, "Side dryer: housing, outlet, motor" },
	{ "WashDryerTop", { "Tunnel", "Dryer_Top" }, "Overhead dryer on its beam" },
	{ "DetailingCart", { "Interior", "Bays", "Bay1", "DetailingCart" }, "Detailing cart: trays, bottles, towels, bucket" },
}

function SPA.saveLibrary(libFolder)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
	local spa = mr and mr:FindFirstChild("AutoSpa")
	assert(spa and libFolder, "saveLibrary: build Precision Auto Spa first, and pass the library folder")
	local saved = {}
	for _, e in LIBRARY do
		local src = spa
		for _, n in e[2] do src = src and src:FindFirstChild(n) end
		if src then
			local old = libFolder:FindFirstChild(e[1])
			if old then old:Destroy() end
			local c = src:Clone()
			c.Name = e[1]
			for _, d in { c, table.unpack(c:GetDescendants()) } do
				for _, a in { "Station", "StationNumber", "Area", "PlannedJobType", "Bay", "Lane", "Serves" } do
					if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
				end
			end
			c:SetAttribute("Source", "MotorRowAutoSpa")
			c:SetAttribute("LibraryKind", "Automotive")
			c:SetAttribute("About", e[3])
			c:SetAttribute("Uses", "Car washes, detailing, service stations, depots")
			c:SetAttribute("FirstUsed", "Precision Auto Spa")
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
			local base = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
			local pp = c.PrimaryPart
			c.PrimaryPart = nil
			c.WorldPivot = base
			c:PivotTo(CFrame.new())
			if pp then -- (the Pivot part stays the axis; the model's pivot is the base centre)
				c.PrimaryPart = pp
				pp.PivotOffset = pp.CFrame:Inverse()
			end
			c.Parent = libFolder
			table.insert(saved, e[1])
		else
			warn("[AutoSpa] library: missing " .. table.concat(e[2], "."))
		end
	end
	return saved
end

local SECTIONS = {
	Site = SPA.site,
	Building = SPA.building,
	Tunnel = SPA.tunnel,
	Interior = SPA.interior,
	Stations = SPA.stations,
	Signs = SPA.signs,
	Vehicles = SPA.vehicles,
}

function SPA.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[AutoSpa] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return SPA
