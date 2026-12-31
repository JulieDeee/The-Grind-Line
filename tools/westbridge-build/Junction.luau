--!nocheck
-- (Milestone 12.3f) Junction Freight & Parcel: the regional freight and parcel hub on site 10 (the
-- Service Road's north arm and Commerce Way). Concept approved for construction 2026-12-17
-- (docs/world/westbridge/20 and 21, tools/westbridge-plan/logistics.luau) with operational
-- requirements, checked before building (tools/westbridge-plan/junction-checks.luau: every dock with
-- the others occupied, the real vehicles; every forklift movement, at least 0.5 clear).
--   the hub (x -292..-226, z -860..-800): steel grey ribbed cladding on a concrete plinth, the red
--   parapet band, a graphite cap, clerestories; the logo and name on the south and west faces.
--   the office (x -258..-226, z -822..-800): two storeys glazed on both street faces, a red band
--   between the floors, the entrance and PARCEL COUNTER under a red canopy.
--   the truck court (96 from the dock face to the arm) and the well: four docks with levelers,
--   bumpers, seals, wheel chocks and red/green signals (docks 1-2 inbound, 3-4 outbound).
--   the courier lane (one way north from Commerce Way, out west along the rear lane): the canopy over
--   stands A and B (vans), stand C (cars and cargo bikes) at the counter's pickup window.
--   the forecourt: the monument, the parcel lockers, bicycle parking, trees; the planted strip.
--   the staff entrance (Julie's L5, 2026-12-19): the south wall's second bay, 4.5 clear, onto the
--   walkway behind the rail; the hall's way in on foot, tagged WorkEntrance for the route guide.
-- Inside (P.BUILD in tools/westbridge-plan/logistics-plan.luau is the layout):
--   Docks     the dock aisle, the pallet jacks between the docks, the drivers' check-in room.
--   Warehouse receiving and inspection, outbound lanes (the cross-dock), the high racks (16 aisle,
--             four levels), the forklift bay, the walkways behind rails, the marked crossing.
--   Sort      the induction line and scan arch, the sorter, ten destination lanes (DESTINATIONS
--             below: one table), roll cages, the courier bays and load-out doors, exceptions.
--   Office    the parcel counter (weigh, scan, label, collect), the staff side, the WC, the stair
--             (the shared Stairs builder) and lift; upstairs the control room over the sort floor,
--             the manager's office, the breakroom with lockers, the training room, a WC.
--   Fleet     the day cab and pup at dock 1, the box truck at dock 3, a van at stand A, cargo bikes.
-- Gameplay-ready, not gameplay: no JobType anywhere; the ServicePoints use the new, inert PlaceId
-- "JunctionFreight"; workstations carry Station, StationNumber and Area; the conveyors, lanes and
-- bays carry attributes for later (nothing moves; no jobs, pay, XP, certifications or controls).
-- Grind Line Test ONLY; see README.md: Junction.build("Site"), then Shell, Docks, Warehouse, Sort,
-- Office, Fleet. Site runs after CommercePark Aprons (it sets the site's apron aside, cuts the
-- ground for the truck well and the sidewalk for the courier entrance).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)
local Stairs = require(script.Parent.Stairs)

local JN = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light
local CYL = Enum.PartType.Cylinder

----------------------------------------------------------------------------------------------------
-- The plan (world studs; north is -Z), as checked
----------------------------------------------------------------------------------------------------
local FLOOR, Y = 0.8, 0.2
local HUB = { x0 = -292, x1 = -226, z0 = -860, z1 = -800, eave = 29, top = 32 }
local ROOF = 28.8 -- the roof's underside (28 clear above the floor)
local IN = { x0 = -291, x1 = -227, z0 = -859, z1 = -801 }
local OFFICE = { x0 = -258, x1 = -226, z0 = -822, z1 = -800, top = 22 }
local UP = 11.4 -- the office's upper floor
local GCEIL = UP - 1.0 -- the ground floor's ceiling
local UCEIL = 20.0 -- the upper floor's ceiling
local DOCKTOP = FLOOR + 10.8
local DOORTOP = FLOOR + 8.0
local WELL = { x0 = -332, rampTo = -312, x1 = -292, zN = -860, zS = -795, pad = -3.0, base = -3.4 }
local DOCKS = {
	{ n = 1, z = -853, use = "INBOUND", what = "Freight" },
	{ n = 2, z = -840, use = "INBOUND", what = "Parcels and freight" },
	{ n = 3, z = -824, use = "OUTBOUND", what = "Freight" },
	{ n = 4, z = -811, use = "OUTBOUND", what = "Freight" },
}
local DOOR = 4.5 -- half a dock door
local BUMP = 1.6 -- a docked trailer's tail off the dock face
local LEVELERS = { x0 = -291, x1 = -285 }
local DOCKAISLE = { x0 = -285, x1 = -271 }
local RACKS = { x0 = -271, x1 = -253, bay = 9, depth = 4.2,
	rows = { { n = "N", z0 = -858.4, z1 = -854.2, face = -854.2 }, { n = "S", z0 = -838.2, z1 = -834.0, face = -838.2 } },
	levels = { 0, 6.1, 12.2, 18.3 }, slots = { -268.5, -264.5, -259.5, -255.5 }, top = 24.2 }
local RACKAISLE = { x0 = -271, x1 = -249.4, z0 = -854.2, z1 = -838.2 }
local INDUCTION = { x0 = -271, x1 = -249.4, z0 = -834.0, z1 = -828.5, belt = -832.6 }
local CROSSING = { x0 = -285, x1 = -271, z0 = -832.5, z1 = -828.5 }
local SORTER = { x0 = -249, x1 = -246.6, z0 = -857.2, z1 = -831.2 }
local SORTWALK = { x0 = -246.6, x1 = -243.6 }
local LANES = { x0 = -243.6, x1 = -233.4, z0 = -858.6, pitch = 2.88, n = 10 }
local MARSHAL = { x0 = -233.4, x1 = -227 }
local LOADOUT = { { n = "A1", z = -853, stand = "A" }, { n = "A2", z = -845, stand = "A" }, { n = "B1", z = -835, stand = "B" }, { n = "B2", z = -827, stand = "B" } }
local EXCEPTIONS = { x0 = -249.4, x1 = -240.5, z0 = -826.6, z1 = -822.4 } -- (south of the walkway's end: the strip to the bays stays open)
local STAGING = { { dock = 3, x0 = -271, x1 = -261, z0 = -827.5, z1 = -822.5 }, { dock = 4, x0 = -271, x1 = -261, z0 = -816.5, z1 = -811.5 } }
local RECEIVING = { x0 = -271, x1 = -261, z0 = -822, z1 = -817 }
local BUFFER = { x0 = -271, x1 = -258, z0 = -828.5, z1 = -827.5 }
local FORKBAY = { x0 = -273, x1 = -260.5, z0 = -811, z1 = -804.1 }
local SOUTHWALK = { x0 = -283, x1 = -258, z0 = -803.8, z1 = -801 }
local CHECKWALK = { x0 = -260.5, x1 = -258, z0 = -827.5, z1 = -801 }
local JACKS = { { x0 = -291, x1 = -285, z0 = -847.7, z1 = -845.3 }, { x0 = -291, x1 = -285, z0 = -818.7, z1 = -816.3 } }
local DOCKOFFICE = { x0 = -291, x1 = -283, z0 = -805.5, z1 = -801 }
local DRIVERSTEPS = { x0 = -303, x1 = -292, z0 = -798.6, z1 = -795.2 } -- 3.0 between the guard and the wall
local STAFFDOOR = { x0 = -271.3, x1 = -266.2 } -- the staff entrance in the south wall's second bay (4.5 clear)
local PARCEL = { x0 = -249.4, x1 = -227, z0 = -859, z1 = -822 }
-- outside
local COURT = { x0 = -388, z0 = -860, z1 = -795 }
local REAR = { z0 = -878, z1 = -860 } -- the rear lane (one way west), the hedge behind it to z -880
local LANE = { x0 = -226, x1 = -207 } -- the courier lane (one way north)
local STANDX = { x0 = -226, x1 = -216.5 } -- the stands along the east wall (traffic: x -216.5..-207)
local CANOPY = { x0 = -226, x1 = -215.5, z0 = -859, z1 = -822.5, h = 13 } -- (clear of the office's glazing)
local STANDS = {
	{ n = "A", z0 = -860, z1 = -840, use = "JUNCTION VANS", operator = "Junction fleet" },
	{ n = "B", z0 = -840, z1 = -820, use = "COURIER PARTNERS", operator = "Independent couriers (rentable later)" },
	{ n = "C", z0 = -818, z1 = -802, use = "PICKUP · CARS & BIKES", operator = "Collections: cars and cargo bikes" },
}
local FRONT = { z0 = -800, z1 = -791 }
local ENTRY = { x0 = -248, x1 = -242 }
-- the office's rooms (ground and upper)
local OF = {
	corridor = { x0 = -257, x1 = -253, z0 = -821, z1 = -805 }, -- along the west wall, both floors
	lift = { x0 = -257, x1 = -253, z0 = -805, z1 = -801 },
	stair = { x0 = -253, x1 = -240, z0 = -821, z1 = -813 }, -- the dog-leg's well
	counter = { x0 = -251, x1 = -229.6, z0 = -807.5, z1 = -806 }, -- staff pass its east end (3.2)
	wc = { x0 = -233, x1 = -227, z0 = -821, z1 = -815 }, -- ground
	hall = { z0 = -813, z1 = -809.5 }, -- the upper corridor, east from the west one
	control = { x0 = -240, x1 = -227, z0 = -821, z1 = -813 },
	rooms = { z0 = -809.5, z1 = -801, wc = { -253, -249 }, staff = { -249, -240 }, training = { -240, -233 }, manager = { -233, -227 } },
}

-- The sort lanes' destinations, from the north (lane 1) to the counter's end (lane 10): one table, so
-- a destination can be renamed, added or moved by changing it here and rebuilding Sort (each lane's
-- sign and its Destination attribute come from it). Kept the same as P.DESTINATIONS in the plan.
-- Cedarbrook, Wellington, Crownridge and later towns take the spare lanes (or OTHER TOWNS' place).
local DESTINATIONS = {
	{ lane = 1, name = "MAPLEWOOD", kind = "Destination" },
	{ lane = 2, name = "WESTBRIDGE COMMONS", kind = "Destination" },
	{ lane = 3, name = "COMMERCE PARK", kind = "Destination" },
	{ lane = 4, name = "MOTOR ROW", kind = "Destination" },
	{ lane = 5, name = "DOWNTOWN", kind = "Destination" },
	{ lane = 6, name = "RESIDENTIAL HOMES", kind = "Destination" },
	{ lane = 7, name = "OTHER TOWNS", kind = "Destination" },
	{ lane = 8, name = "SPARE", kind = "Spare" },
	{ lane = 9, name = "SPARE", kind = "Spare" },
	{ lane = 10, name = "COLLECTIONS", kind = "Collection" },
}

local LIGHTS = 0 -- lights added (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- Looks: red #B8282E, graphite #2F3236, steel grey #B9BEC3, white; safety yellow for markings only
----------------------------------------------------------------------------------------------------
local BRAND = Font.new("rbxasset://fonts/families/TitilliumWeb.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/TitilliumWeb.json", Enum.FontWeight.SemiBold)
local RED_C = rgb(184, 40, 46)
local GRAPH_C = rgb(47, 50, 54)
local STEEL_C = rgb(185, 190, 195)
local WHITE_T = rgb(250, 250, 248)
local GREY_T = rgb(210, 212, 214)

local RED = { color = RED_C }
local REDM = { color = RED_C, finish = Build.Finish.Metal }
local REDRIB = { color = RED_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local CLAD = { color = STEEL_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local GALV = { color = rgb(176, 182, 186), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local GRAPHITE = { color = GRAPH_C }
local GRAPHM = { color = GRAPH_C, finish = Build.Finish.Metal }
local PLINTH = { color = rgb(166, 166, 162), finish = { material = Enum.Material.Concrete } }
local WHITEP = { color = rgb(250, 250, 248) }
local GLASS = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local SKY = { color = rgb(214, 228, 236), finish = Build.Finish.Glass, transparency = 0.45, reflectance = 0.08, shadow = false }
local FROST = { color = rgb(226, 232, 236), finish = Build.Finish.Glass, transparency = 0.2, reflectance = 0.05 } -- the WCs' glass
local SPANDREL = { color = rgb(58, 62, 66), finish = Build.Finish.Glass, reflectance = 0.18 } -- opaque glass (the lift)
local BALGLASS = { color = rgb(200, 220, 228), finish = Build.Finish.Glass, transparency = 0.55 }
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } }
local FLOORW = { color = rgb(128, 134, 142), finish = { material = Enum.Material.Concrete }, reflectance = 0.03 }
local OFFLOOR = { color = rgb(186, 186, 182), finish = { material = Enum.Material.SmoothPlastic }, reflectance = 0.05 } -- polished
local CARPET = { color = rgb(72, 82, 96), finish = { material = Enum.Material.Carpet } } -- upstairs: (2026-12-17 review) a medium charcoal commercial carpet; the Fabric at 84, 88, 94 read nearly black
local LINING = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster }
local ROOFM = { color = rgb(120, 124, 128), finish = { material = Enum.Material.Slate } }
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local CHAIRL = { color = rgb(40, 42, 46), finish = { material = Enum.Material.Fabric } }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SAFETY = { color = rgb(234, 188, 34) }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local PAVERS = { color = rgb(186, 182, 174), finish = { material = Enum.Material.Pavement } }
local OAK = { color = rgb(200, 164, 116), finish = Build.Finish.Wood }
local MESH = { color = rgb(120, 126, 132), finish = Build.Finish.Metal, transparency = 0.62 } -- welded mesh
local BELT = { color = rgb(36, 38, 40), finish = { material = Enum.Material.Rubber } }
local CARDBOARD = { color = rgb(196, 160, 112), finish = { material = Enum.Material.Cardboard } }
local PAINT = L.paint
local YPAINT = L.yellow
local function deco(c, mat) return { color = c, finish = { material = mat or Enum.Material.SmoothPlastic }, collide = false, shadow = false } end
local DARKS = deco(rgb(34, 34, 38))
local WHITEL = deco(rgb(252, 252, 250))
local REDL = deco(RED_C)
local GREENP = deco(rgb(46, 140, 84)) -- walkway paint

----------------------------------------------------------------------------------------------------
-- Helpers (Lakeside's and the academy's, in Junction's colours)
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("JunctionFreight") or Build.model(cp, "JunctionFreight", {
		Business = "Junction Freight & Parcel",
		Site = 10,
		SiteName = "Commercial logistics and warehousing",
		Suppliers = "Freight terminal; Harvest and WB Produce overflow",
		PlannedJobType = "FreightParcel", -- inert until a later milestone (never JobType)
		PlannedAddress = "Commerce Way and the Service Road",
		Ownable = false, -- a branded business; player courier businesses rent bays (later)
		RentableLater = "Stand B, courier bays B1-B2",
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

local prop = EK.prop
local function words(part, face, rows, pps) return EK.words(part, face, rows, pps, SIGNF) end
local FACE = { S = Enum.NormalId.Back, N = Enum.NormalId.Front, E = Enum.NormalId.Right, W = Enum.NormalId.Left }
local OUT = { S = V(0, 0, 1), N = V(0, 0, -1), E = V(1, 0, 0), W = V(-1, 0, 0) }

-- A board with one line of lettering on the given faces ("S", "N", "E", "W").
local function board(parent, name, x0, z0, x1, z1, y0, y1, look, faces, text, colour, pps, font)
	local b = R(parent, name, x0, z0, x1, z1, y0, y1, look)
	for _, f in faces do words(b, FACE[f], { { text, colour, 0.12, 0.88, font = font } }, pps) end
	return b
end

-- A clear card on a face (lettering without a board), d out from the face.
local function card(parent, f, b0, b1, y0, y1, d)
	local c = onFace(parent, f, "Lettering", b0, b1, y0, y1, d or 0.03, (d or 0.03) + 0.02, GHOST)
	c.CanQuery = false
	c.CanTouch = false
	return c
end

-- The logo, "the junction": three routes meeting and leaving as one arrow, white on a red square,
-- mounted on a face looking along `n` (horizontal), centred at `at`, `s` studs across. 8 parts.
local function logo(parent, at, n, s, up, fg, bg)
	local m = WB.model(parent, "Logo")
	up = up or V(0, 1, 0)
	local cf = CFrame.fromMatrix(at, up:Cross(n), up, n) -- (its X is the reader's right)
	local function P(u, v, d) return (cf * CFrame.new(u * s, v * s, d)).Position end
	box(m, "Badge", cf, V(-0.5 * s, -0.5 * s, 0), V(0.5 * s, 0.5 * s, 0.1), deco(bg or RED_C))
	local w = 0.085 * s
	local look = deco(fg or rgb(255, 255, 255))
	local function bar(a, b)
		local A, B = P(a[1], a[2], 0.13), P(b[1], b[2], 0.13)
		local p = Build.part(m, "Route", V(w, 0.04, (B - A).Magnitude + w * 0.9), CFrame.lookAt((A + B) / 2, B, n), look)
		p.CanQuery = false
	end
	bar({ -0.34, 0.24 }, { -0.15, 0.24 })
	bar({ -0.15, 0.24 }, { 0.03, 0 })
	bar({ -0.34, -0.24 }, { -0.15, -0.24 })
	bar({ -0.15, -0.24 }, { 0.03, 0 })
	bar({ -0.34, 0 }, { 0.21, 0 })
	WB.triangle(m, "Arrow", P(0.2, 0.13, 0.13), P(0.37, 0, 0.13), P(0.2, -0.13, 0.13), 0.04, look)
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then d.CanQuery = false d.CanTouch = false end end
	return m
end

-- The wordmark: JUNCTION over FREIGHT & PARCEL, on a clear card (one lettering panel).
local function wordmark(c, face, colour, sub, pps)
	return words(c, face, {
		{ "JUNCTION", colour, 0.0, 0.66, x0 = 0, x1 = 1, font = BRAND, align = Enum.TextXAlignment.Left },
		{ "FREIGHT & PARCEL", sub or colour, 0.72, 1.0, x0 = 0.01, x1 = 0.86, font = BRAND, align = Enum.TextXAlignment.Left },
	}, pps or 30)
end

-- A rod from a to b (not vertical), square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- A vertical cylinder (a post) at (x, z) from y0 to y1.
local function post(parent, name, x, z, y0, y1, d, look)
	local p = table.clone(look)
	p.shape = CYL
	return Build.part(parent, name, V(y1 - y0, d, d), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.pi / 2), p)
end

-- Glazing in a wall opening: the pane set back, a graphite frame, mullions; door = frame only.
local function glazing(parent, f, a0, a1, y0, y1, bars, door, glass)
	if not door then onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, glass or GLASS) end
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, GRAPHM)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, GRAPHM)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, GRAPHM)
	if not door then
		onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, GRAPHM)
		onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.3, y0, -0.7, 0.3, GRAPHM)
		for k = 1, bars or 0 do
			local a = a0 + k * (a1 - a0) / (bars + 1)
			onFace(parent, f, "Mullion", a - 0.12, a + 0.12, y0, y1, -0.7, -0.3, GRAPHM)
		end
	end
end

-- A light (the budget is 16, none casting shadows).
local function lamp(part, face, brightness, range, colour)
	LIGHTS += 1
	return light(part, face, brightness, range, colour or rgb(255, 240, 222))
end

-- A glowing ceiling panel (no light object) at its underside y.
local function panel(parent, x, z, y, w, d)
	return R(parent, "LightPanel", x - w / 2, z - d / 2, x + w / 2, z + d / 2, y - 0.08, y, NEON)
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
	p.CanTouch = false
	p:SetAttribute("PlaceId", "JunctionFreight")
	p:SetAttribute("Service", service)
	return p
end

-- A painted strip on the floor or paving from a to b (y ignored).
local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- A painted outline round a rectangle.
local function outline(parent, x0, z0, x1, z1, width, look, y)
	local m = WB.model(parent, "Outline")
	local h = width / 2
	paint(m, V(x0 - h, 0, z0), V(x1 + h, 0, z0), width, look, y)
	paint(m, V(x0 - h, 0, z1), V(x1 + h, 0, z1), width, look, y)
	paint(m, V(x0, 0, z0 + h), V(x0, 0, z1 - h), width, look, y)
	paint(m, V(x1, 0, z0 + h), V(x1, 0, z1 - h), width, look, y)
	return m
end

-- A painted arrow at `at` pointing along `dir` (horizontal), 7.5 long.
local function arrow(parent, at, dir, look, y, len)
	y = y or Y
	len = len or 7.5
	local m = WB.model(parent, "Arrow")
	dir = V(dir.X, 0, dir.Z).Unit
	local p = V(at.X, 0, at.Z)
	paint(m, p, p + dir * (len - 2.5), 0.8, look, y)
	local side = V(-dir.Z, 0, dir.X)
	local up = V(0, y + 0.02, 0)
	WB.triangle(m, "Head", p + dir * len + up, p + dir * (len - 2.5) + side * 1.6 + up, p + dir * (len - 2.5) - side * 1.6 + up, 0.03, look or PAINT)
	return m
end

-- Several floor words that read the same way (`up`, horizontal) on one plate with one lettering
-- panel (the academy's method: fewer draw calls, the same look). items: { at =, w =, h =, text =,
-- colour = }.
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
		table.insert(rows, { it.text, it.colour or rgb(236, 236, 230), 0.5 - (u + it.h / 2) / H, 0.5 - (u - it.h / 2) / H, x0 = 0.5 + (r - it.w / 2) / W, x1 = 0.5 + (r + it.w / 2) / W, font = BRAND })
	end
	words(p, Enum.NormalId.Top, rows, 30)
	return p
end

-- A wedge ramp from height y0 up to y1 over (x0..x1, z0..z1), rising towards `dir` ("E","W","N","S").
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, dir, look)
	local w, d = x1 - x0, z1 - z0
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

-- A yellow safety rail (posts every 4 or so, two rails) along X or Z at t, from a0 to a1.
local function rail(parent, alongZ, t, a0, a1, y)
	local m = WB.model(parent, "SafetyRail")
	local n = math.max(1, math.ceil((a1 - a0) / 4.5))
	local function rr(name, b0, b1, c0, c1, y0, y1)
		if alongZ then return R(m, name, c0, b0, c1, b1, y0, y1, SAFETY) end
		return R(m, name, b0, c0, b1, c1, y0, y1, SAFETY)
	end
	for i = 0, n do
		local a = a0 + i * (a1 - a0) / n
		rr("Post", a - 0.15, a + 0.15, t - 0.15, t + 0.15, y, y + 3.6)
	end
	rr("Rail", a0, a1, t - 0.1, t + 0.1, y + 3.4, y + 3.6)
	rr("Rail", a0, a1, t - 0.1, t + 0.1, y + 1.7, y + 1.9)
	rr("Kick", a0, a1, t - 0.06, t + 0.06, y, y + 0.4)
	return m
end

-- A welded-mesh fence or partition (the exceptions cage) along X or Z at t, from a0 to a1, h high.
local function meshFence(parent, alongZ, t, a0, a1, y, h, gap)
	local m = WB.model(parent, "MeshFence")
	local function rr(name, b0, b1, c0, c1, y0, y1, look)
		if alongZ then return R(m, name, c0, b0, c1, b1, y0, y1, look) end
		return R(m, name, b0, c0, b1, c1, y0, y1, look)
	end
	local pieces = gap and { { a0, gap[1] }, { gap[2], a1 } } or { { a0, a1 } }
	for _, pc in pieces do
		if pc[2] - pc[1] > 0.3 then
			rr("Post", pc[1], pc[1] + 0.25, t - 0.12, t + 0.12, y, y + h, GRAPHM)
			rr("Post", pc[2] - 0.25, pc[2], t - 0.12, t + 0.12, y, y + h, GRAPHM)
			rr("Mesh", pc[1] + 0.25, pc[2] - 0.25, t - 0.04, t + 0.04, y + 0.3, y + h - 0.1, MESH)
			rr("Rail", pc[1], pc[2], t - 0.08, t + 0.08, y + h - 0.15, y + h, GRAPHM)
		end
	end
	return m
end

-- A parcel (a taped cardboard box) w x d x h, its base centred at `at`, turned by `a` radians.
local function parcel(parent, at, w, d, h, a)
	local p = Build.part(parent, "Parcel", V(w, h, d), CFrame.new(at + V(0, h / 2, 0)) * CFrame.Angles(0, a or 0, 0), CARDBOARD)
	return p
end

-- A roll cage (a wire cage on castors, 2.4 x 2.4, 5.4 high), its base centred at `at`, its open
-- side (no mesh) towards `open` (horizontal). 12 parts; `fill` parcels inside (0-3).
local function rollCage(parent, at, open, fill, seed)
	local m = WB.model(parent, "RollCage", { Asset = "JunctionRollCage", Operational = false })
	local f = CFrame.lookAt(at, at + V(open.X, 0, open.Z)) -- its -Z is the open side
	box(m, "Base", f, V(-1.2, 0.5, -1.2), V(1.2, 0.7, 1.2), GALV)
	for _, c in { { -1.1, -1.1 }, { 1.1, -1.1 }, { -1.1, 1.1 }, { 1.1, 1.1 } } do
		box(m, "Castor", f, V(c[1] - 0.15, 0, c[2] - 0.15), V(c[1] + 0.15, 0.5, c[2] + 0.15), RUBBER)
	end
	box(m, "Post", f, V(-1.2, 0.7, -1.2), V(-1.08, 5.4, -1.08), STEEL)
	box(m, "Post", f, V(1.08, 0.7, -1.2), V(1.2, 5.4, -1.08), STEEL)
	box(m, "Mesh", f, V(-1.2, 0.7, 1.12), V(1.2, 5.4, 1.2), MESH) -- the back
	box(m, "Mesh", f, V(-1.2, 0.7, -1.2), V(-1.12, 5.4, 1.12), MESH) -- the sides
	box(m, "Mesh", f, V(1.12, 0.7, -1.2), V(1.2, 5.4, 1.12), MESH)
	box(m, "TopRail", f, V(-1.2, 5.3, -1.2), V(1.2, 5.4, -1.1), STEEL)
	local r = Random.new(seed or 1)
	local y = 0.7
	for k = 1, fill or 0 do
		local w, d, h = r:NextNumber(1.2, 2.0), r:NextNumber(1.0, 1.8), r:NextNumber(0.8, 1.5)
		local p = Build.part(m, "Parcel", V(w, h, d), f * CFrame.new(r:NextNumber(-0.2, 0.2), y + h / 2, r:NextNumber(-0.2, 0.2)) * CFrame.Angles(0, r:NextNumber(-0.3, 0.3), 0), CARDBOARD)
		p.CanCollide = false
		y += h
	end
	return m
end

-- The vehicles' livery (the academy's method): each spot is a plate on the body found by a ray;
-- a band or backing is a thin painted plate of its own (it stays in view like the paint), and only
-- the lettering is drawn (it goes when too small to read).
--   spot = { from (world), dir (world, unit), width, height, rows, pps }; a row is a fill
--   { y0, y1, x0, x1, colour } or text { text =, colour =, y0, y1, x0, x1, font = }.
local function livery(veh, spots)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { veh }
	local blind = {}
	for _, d in veh:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
			d.CanQuery = true
			table.insert(blind, d)
		end
	end
	local hits = {}
	for _, s in spots do
		local hit = workspace:Raycast(s[1], s[2] * 40, params)
		if hit then
			local n = -s[2]
			local at = hit.Position + n * 0.06
			table.insert(hits, { at = at, n = n })
			local p = Build.part(veh, "Livery", V(s[3], s[4], 0.04), CFrame.lookAt(at, at + n), GHOST)
			p.CanQuery = false
			p.CanTouch = false
			local gui
			for _, r in s[5] do
				if not r.text then
					local fx0, fx1 = r.x0 or 0, r.x1 or 1
					local lx, ly = s[3] * (0.5 - (fx0 + fx1) / 2), s[4] * (0.5 - (r.y0 + r.y1) / 2)
					local b = Build.part(veh, "LiveryPanel", V(s[3] * (fx1 - fx0), s[4] * (r.y1 - r.y0), 0.02), p.CFrame * CFrame.new(lx, ly, 0.01), { color = r.colour, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false })
					b.CanQuery = false
					b.CanTouch = false
					continue
				end
				if not gui then
					gui = Instance.new("SurfaceGui")
					gui.Face = Enum.NormalId.Front
					gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
					gui.PixelsPerStud = s[6] or 30
					gui.LightInfluence = 0.8
					gui.Parent = p
				end
				local f = Instance.new("TextLabel")
				f.BorderSizePixel = 0
				f.BackgroundTransparency = 1
				f.Position = UDim2.fromScale(r.x0 or 0, r.y0)
				f.Size = UDim2.fromScale((r.x1 or 1) - (r.x0 or 0), r.y1 - r.y0)
				f.Text = r.text
				f.TextColor3 = r.colour
				f.FontFace = r.font or BRAND
				f.TextScaled = true
				f.Parent = gui
			end
		else
			table.insert(hits, false)
		end
	end
	for _, d in blind do d.CanQuery = false end
	return hits
end

-- A piece from GrindLineAssets, placed by its base centre `at`, its front (-Z) facing `facing`.
local function asset(parent, kind, at, facing, mode)
	return prop(parent, kind, at, facing, nil, mode or "solid")
end

local function assetSize(kind)
	local a = game:GetService("ServerStorage").GrindLineAssets:FindFirstChild(kind)
	if not a then return nil end
	local _, s = a:GetBoundingBox()
	return s
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
-- A stop sign (an octagon: two crossed boards and four corner wedges) on a post at (x, z), facing
-- `n` (the traffic it stops comes towards it along -n).
local function stopSign(parent, x, z, n)
	local m = WB.model(parent, "StopSign")
	R(m, "Post", x - 0.12, z - 0.12, x + 0.12, z + 0.12, Y, 7.6, METAL)
	local at = V(x, 6.6, z) + n * 0.2
	local cf = CFrame.fromMatrix(at, V(0, 1, 0):Cross(n), V(0, 1, 0), n)
	local w, s = 2.4, 2.4 * 0.4142
	local look = deco(rgb(196, 30, 36))
	box(m, "Board", cf, V(-w / 2, -s / 2, 0), V(w / 2, s / 2, 0.08), look)
	box(m, "Board", cf, V(-s / 2, -w / 2, 0), V(s / 2, w / 2, 0.08), look)
	for _, c in { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } do
		local function P(u, v) return (cf * CFrame.new(u, v, 0.04)).Position end
		WB.triangle(m, "Corner", P(c[1] * s / 2, c[2] * w / 2), P(c[1] * w / 2, c[2] * s / 2), P(c[1] * s / 2, c[2] * s / 2), 0.08, look)
	end
	local face = Build.part(m, "Face", V(w * 0.9, s, 0.02), cf * CFrame.new(0, 0, 0.1), GHOST)
	face.CanQuery = false
	words(face, Enum.NormalId.Back, { { "STOP", WHITE_T, 0.05, 0.95, x0 = 0, x1 = 1, font = BRAND } }, 40)
	return m
end

-- A sign board on two posts (its plane along X, read from the south or north side `f`), rows of
-- lettering; band = a coloured strip across its top (a thin plate of its own).
local function postSign(parent, name, x0, x1, z, y0, y1, look, f, rows, band)
	local m = WB.model(parent, name)
	local s = f == "S" and 1 or -1
	-- (2026-12-17 review) the posts stand behind the board, so its face is clean (they went through
	-- it and showed as black bars on the lettered side)
	for _, x in { x0 + 0.5, x1 - 0.5 } do R(m, "Post", x - 0.12, math.min(z - s * 0.08, z - s * 0.32), x + 0.12, math.max(z - s * 0.08, z - s * 0.32), Y, y1, GRAPHM) end
	local b = R(m, "Board", x0, z - 0.08, x1, z + 0.08, y0, y1, look)
	if band then R(m, "Band", x0, z + s * 0.08, x1, z + s * 0.1, band[1], band[2], band[3]) end
	local c = R(m, "Lettering", x0, z + s * 0.12, x1, z + s * 0.14, y0, y1, GHOST)
	c.CanQuery = false
	words(c, FACE[f], rows, 40)
	return m, b
end

-- (QA's Level 15 play-through, 2026-12-31: on the Fleet Wash Route a walker heading west along the hub got wedged in
-- the corner where the LPG cage's east fence meets the plinth, about (-270, -861).) An invisible slanted face across
-- that corner, from the plinth 2.25 east of the fence to the fence's south end, so whoever walks into it slides round
-- the cage. Higher than a jump reaches; the camera, clicks and the guide's checks go through it (CanQuery off).
local function cornerGuard(lpg)
	local a = V(-271 + 2.25, 0, REAR.z1 - 0.15)
	local b = V(-271 + 0.12, 0, REAR.z1 - 2.25)
	local mid = (a + b) / 2
	local g = Build.part(lpg, "CornerGuard", V((b - a).Magnitude, 7.8, 0.2), CFrame.fromMatrix(V(mid.X, Y + 3.9, mid.Z), (b - a).Unit, V(0, 1, 0)), { transparency = 1, shadow = false })
	g.CanQuery, g.CanTouch = false, false
	return g
end

-- The place as it stands: the cage's corner guard, which JN.site() now builds. Nothing moves and nothing comes out;
-- a cage that has it already is left. Returns a report.
function JN.cornerGuard()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local lpg = workspace.Westbridge.CommercePark.JunctionFreight.Site.Signs.LPGCage
	if lpg:FindFirstChild("CornerGuard") then
		return "Junction's LPG cage: the corner guard is there already, nothing added"
	end
	cornerGuard(lpg)
	return "Junction's LPG cage: the corner guard added"
end

function JN.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/10 Commercial logistics and warehousing"), "CommercePark")
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	-- the plain apron poured for the greybox (x -388..-205, z -831..-791): the court, the forecourt
	-- and the courier lane replace it
	local aprons = cp and cp:FindFirstChild("Aprons")
	if aprons then
		for _, a in aprons:GetChildren() do
			local s = a:FindFirstChild("Slab")
			if s and math.abs(s.Position.X + 296.5) < 1 and math.abs(s.Position.Z + 811) < 1 then
				a.Name = "Apron10"
				WB.setAside(a, "CommercePark")
			end
		end
	end
	m:SetAttribute("PartsCut", K.cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.zN - 1, WELL.x1, WELL.zS + 1, "Junction truck well"))
	-- the courier entrance: Commerce Way's north sidewalk dropped to a driveway
	m:SetAttribute("WalkCut", K.cutOut(cp and cp:FindFirstChild("Walks"), LANE.x0, -791, LANE.x1, -786, "Junction courier entrance"))

	-- the truck well (WB Produce's standard, 3.8 deep): the pad at the docks, the ramp down from the
	-- court, retaining walls with rails, a lane line between each dock
	local w = WB.model(m, "TruckWell")
	local zN, zS = WELL.zN, WELL.zS
	WB.rect(w, "Pad", WELL.rampTo, zN, WELL.x1, zS, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.x0, zN, WELL.rampTo, zS, WELL.base, WELL.pad, CONCRETE)
	ramp(w, "Ramp", WELL.x0, zN, WELL.rampTo, zS, WELL.pad, Y, "W", CONCRETE)
	WB.rect(w, "DockFace", WELL.x1 - 0.04, zN, WELL.x1 + 1, HUB.z1, WELL.base, FLOOR, CONCRETE)
	WB.rect(w, "DockFace", WELL.x1 - 0.04, HUB.z1, WELL.x1 + 1, zS, WELL.base, 0, CONCRETE) -- (under the forecourt)
	WB.rect(w, "Drain", WELL.x1 - 3.4, zN + 2, WELL.x1 - 2.6, zS - 2, WELL.pad, WELL.pad + 0.03, DARK)
	for i = 1, #DOCKS - 1 do
		local mid = (DOCKS[i].z + DOCKS[i + 1].z) / 2
		WB.rect(w, "LaneLine", WELL.rampTo - 6, mid - 0.15, WELL.x1 - 2, mid + 0.15, WELL.pad, WELL.pad + 0.02, YPAINT)
	end
	for _, z in { zN - 1, zS } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, Y + 0.6, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, WELL.x1, z + 1, Y + 0.6, Y + 0.64, YPAINT)
		for x = WELL.x0 + 2, WELL.x1 - 1, 9 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, Y + 0.6, Y + 4.0, SAFETY)
		end
		for _, y in { 2.4, 4.0 } do
			WB.rect(w, "Rail", WELL.x0 + 2, z + 0.35, WELL.x1 - 0.5, z + 0.65, Y + y - 0.15, Y + y + 0.15, SAFETY)
		end
	end
	-- (no NoGrass marker over the well: GrassService lays bladeless terrain 4 deep under every
	-- marker, which would fill the well to the court's level)

	-- the drivers' steps: steel steps out of the well's south-east corner up to the forecourt (a
	-- mesh guard on the well's side), and a rail along the forecourt's edge over the well
	local st = WB.model(m, "DriversSteps")
	local SL = { tread = { color = rgb(160, 164, 168), finish = { material = Enum.Material.DiamondPlate } }, riser = GRAPHM, stringer = SAFETY, soffit = CONCRETE, rail = SAFETY, post = SAFETY, glass = MESH }
	local D = DRIVERSTEPS
	Stairs.flight(st, "Flight", { axis = "X", dir = 1, at = D.x0 + 3.4, from = D.z0, to = D.z1, y = WELL.pad, risers = 7, rise = (FLOOR - WELL.pad) / 7, going = 1.1, sides = { "guard", "wall" }, under = "closed", look = SL })
	local top = D.x0 + 3.4 + 6 * 1.1
	Stairs.landing(st, "Top", top, D.z0, D.x1 - 0.04, D.z1, FLOOR, SL)
	R(st, "Pier", top, D.z0, D.x1 - 0.04, D.z1, WELL.pad, FLOOR - 0.6, CONCRETE)
	station(st, "DriverSteps", 1, "TruckCourt")
	rail(m, true, D.x1 + 0.2, HUB.z1, D.z0, FLOOR)

	-- paving: the truck court (open to the arm along its west side: Sawyer's trucks swing over it),
	-- the rear lane, the courier lane, the driveway over the sidewalk, the loading kerb
	local pv = WB.model(m, "Paving")
	R(pv, "Court", COURT.x0, COURT.z0, WELL.x0, -806, 0, Y, L.asphalt)
	R(pv, "Court", -368, -806, WELL.x0, COURT.z1, 0, Y, L.asphalt)
	R(pv, "RearLane", COURT.x0, REAR.z0, WELL.x0, REAR.z1, 0, Y, L.asphalt)
	R(pv, "RearLane", WELL.x0, REAR.z0, WELL.x1, REAR.z1 - 1, 0, Y, L.asphalt)
	R(pv, "RearLane", WELL.x1, REAR.z0, LANE.x1, REAR.z1, 0, Y, L.asphalt)
	-- (the courier lane: the stands 9.5 wide along the hub's east wall and 9.5 for traffic, since the
	-- game's van is 8.7 wide; no kerb, and the canopy hangs from the wall, so nothing stands in it)
	R(pv, "CourierLane", LANE.x0, REAR.z1, LANE.x1, FRONT.z1, 0, Y, L.asphalt)
	R(pv, "Driveway", LANE.x0 + 2, -791, LANE.x1 - 2, -786, 0, Y, L.walk)
	ramp(pv, "Flare", LANE.x0, -791, LANE.x0 + 2, -786, Y, FLOOR, "W", L.walk)
	ramp(pv, "Flare", LANE.x1 - 2, -791, LANE.x1, -786, Y, FLOOR, "E", L.walk)
	-- a steel threshold ramp at each load-out door (the floor is 0.6 above the lane), for roll cages
	for _, d in LOADOUT do
		ramp(pv, "DoorRamp", LANE.x0, d.z - 2.4, LANE.x0 + 1.2, d.z + 2.4, Y, FLOOR, "W", { color = rgb(160, 164, 168), finish = { material = Enum.Material.DiamondPlate } })
	end
	-- the markers go round the well, 0.6 clear of it (GrassService fills 0.5 past each marker)
	WB.noGrass(pv, COURT.x0, REAR.z0, WELL.x0 - 0.6, COURT.z1)
	WB.noGrass(pv, WELL.x0 - 0.6, REAR.z0, LANE.x1, WELL.zN - 0.6)
	WB.noGrass(pv, WELL.x1 + 0.6, WELL.zN - 0.6, LANE.x1, COURT.z1)

	-- the forecourt (at the floor's level, like the sidewalk): pavers, the entrance mat
	local fc = WB.model(m, "Forecourt")
	R(fc, "Pavers", HUB.x0 - 0.04, FRONT.z0, HUB.x1, FRONT.z1, 0, FLOOR, PAVERS)
	R(fc, "EntryMat", ENTRY.x0, FRONT.z0 + 0.1, ENTRY.x1, FRONT.z0 + 2.4, FLOOR, FLOOR + 0.03, { color = rgb(48, 50, 54), finish = { material = Enum.Material.Fabric }, collide = false })
	WB.noGrass(fc, WELL.x1 + 0.6, FRONT.z0, HUB.x1, FRONT.z1)

	-- markings: the court's stop line where it meets the arm, the rear lane's stop line and sign,
	-- COURIER LANE · KEEP CLEAR across the court's north end, the courier lane's arrows, the stands
	local mk = WB.model(m, "Markings")
	R(mk, "StopLine", COURT.x0 + 0.4, -858, COURT.x0 + 1.0, -808, Y, Y + 0.03, PAINT)
	R(mk, "StopLine", COURT.x0 + 0.4, REAR.z0 + 0.5, COURT.x0 + 1.0, REAR.z1 - 0.5, Y, Y + 0.03, PAINT)
	local west = V(-1, 0, 0)
	floorWords(mk, west, {
		{ at = V(COURT.x0 + 3.2, 0, -846), w = 7, h = 3.2, text = "STOP" },
		{ at = V(COURT.x0 + 3.2, 0, -822), w = 7, h = 3.2, text = "STOP" },
		{ at = V(COURT.x0 + 3.2, 0, -869), w = 7, h = 3.2, text = "STOP" },
	})
	stopSign(mk, COURT.x0 + 1.6, REAR.z0 - 1.0, V(1, 0, 0))
	stopSign(mk, COURT.x0 + 1.2, -804.5, V(1, 0, 0))
	outline(mk, COURT.x0 + 2, REAR.z1 - 3.0, WELL.x0 - 1, REAR.z1 - 0.4, 0.3, YPAINT)
	floorWords(mk, V(0, 0, -1), { { at = V(-359, 0, REAR.z1 - 1.7), w = 30, h = 1.9, text = "COURIER LANE  ·  KEEP CLEAR", colour = rgb(240, 200, 60) } })
	arrow(mk, V(-211, 0, -803), V(0, 0, -1))
	arrow(mk, V(-211, 0, -846), V(0, 0, -1))
	arrow(mk, V(-224, 0, -869), V(-1, 0, 0))
	arrow(mk, V(-300, 0, -869), V(-1, 0, 0))
	arrow(mk, V(-366, 0, -869), V(-1, 0, 0))
	for _, s in STANDS do outline(mk, STANDX.x0 + 0.4, s.z0 + 0.4, STANDX.x1, s.z1 - 0.4, 0.3) end
	local sx = (STANDX.x0 + STANDX.x1) / 2
	floorWords(mk, V(0, 0, -1), {
		{ at = V(sx, 0, -850), w = 3, h = 3.4, text = "A" },
		{ at = V(sx, 0, -830), w = 3, h = 3.4, text = "B" },
		{ at = V(sx, 0, -812), w = 3, h = 3.4, text = "C" },
		{ at = V(sx, 0, -807.5), w = 6.4, h = 1.3, text = "PICKUP" },
		{ at = V(-216.5, 0, -795.5), w = 13, h = 1.6, text = "COURIERS & VANS ONLY" },
	})

	-- the courier canopy over stands A and B, hung from the wall on tie rods (nothing stands in the
	-- lane): the roof, a red fascia (COURIERS on its south end, to Commerce Way), a light under it
	local cn = WB.model(m, "CourierCanopy")
	local CH = CANOPY.h
	R(cn, "Roof", CANOPY.x0, CANOPY.z0, CANOPY.x1, CANOPY.z1, CH - 0.6, CH, GRAPHM)
	for _, z in { CANOPY.z0 + 1, -849.5, -840, -830.5, CANOPY.z1 - 1 } do
		rod(cn, "TieRod", V(CANOPY.x1 - 0.5, CH, z), V(LANE.x0 + 0.1, CH + 7, z), 0.15, GRAPHM)
	end
	R(cn, "Fascia", CANOPY.x1, CANOPY.z0, CANOPY.x1 + 0.25, CANOPY.z1, CH - 1.4, CH + 0.4, RED)
	R(cn, "Fascia", CANOPY.x0, CANOPY.z0 - 0.25, CANOPY.x1 + 0.25, CANOPY.z0, CH - 1.4, CH + 0.4, RED)
	local fs = R(cn, "Fascia", CANOPY.x0, CANOPY.z1, CANOPY.x1 + 0.25, CANOPY.z1 + 0.25, CH - 1.6, CH + 0.6, RED)
	words(fs, FACE.S, { { "COURIERS", WHITE_T, 0.14, 0.86, font = BRAND } }, 40)
	local cl = R(cn, "Fixture", sx - 1, -841, sx + 1, -839, CH - 0.7, CH - 0.6, NEON)
	local sp = lamp(cl, Enum.NormalId.Bottom, 1.5, 26)
	sp.Angle = 120
	for _, s in { STANDS[1], STANDS[2] } do
		-- (World's sign audit, 2026-12-20) stand B's sign hung 1.7 in front of the COURIERS fascia and
		-- hid its lower half from Commerce Way. It hangs under the canopy now, just behind the fascia,
		-- its top at the fascia's lower edge (both read from the south), on two rods from the roof
		local under = s == STANDS[2]
		local z1 = if under then CANOPY.z1 - 0.05 else s.z1 - 0.5
		local y1 = if under then CH - 1.6 else CH - 0.6
		local b = R(cn, "StandSign", sx - 3, z1 - 0.2, sx + 3, z1, y1 - 2, y1, RED)
		if under then
			for _, dx in { -2.2, 2.2 } do
				R(cn, "SignRod", sx + dx - 0.05, z1 - 0.15, sx + dx + 0.05, z1 - 0.05, y1, CH - 0.6, GRAPHM)
			end
		end
		words(b, FACE.S, { { s.n, WHITE_T, 0.08, 0.6, font = BRAND }, { s.use, WHITE_T, 0.62, 0.92 } }, 40)
		station(WB.model(cn, "Stand" .. s.n), "VanStand", s.n, "CourierLane", { Operator = s.operator })
		servicePoint(cn, STANDX.x0, s.z0, STANDX.x1, s.z1, "Stand" .. s.n, Y)
	end
	station(WB.model(cn, "StandC"), "PickupStand", "C", "CourierLane", { Operator = STANDS[3].operator })
	servicePoint(cn, STANDX.x0, STANDS[3].z0, STANDX.x1, STANDS[3].z1, "StandC", Y)

	-- the monument (red, by the forecourt), the logo and the name on both faces
	local mo = WB.model(m, "Monument")
	R(mo, "Plinth", -282.4, -795.8, -269.6, -793.2, FLOOR, FLOOR + 0.6, GRAPHITE)
	local mp = R(mo, "Panel", -282, -795.0, -270, -794.0, FLOOR + 0.6, FLOOR + 5.2, RED)
	R(mo, "Cap", -282.2, -795.15, -269.8, -793.85, FLOOR + 5.2, FLOOR + 5.6, GRAPHITE)
	logo(mo, V(-279.7, FLOOR + 2.9, -794.0), OUT.S, 3.0, nil, RED_C, rgb(255, 255, 255))
	logo(mo, V(-272.3, FLOOR + 2.9, -795.0), OUT.N, 3.0, nil, RED_C, rgb(255, 255, 255))
	local c1 = R(mo, "Lettering", -277.9, -794.0, -270.6, -793.96, FLOOR + 1.6, FLOOR + 4.2, GHOST)
	wordmark(c1, FACE.S, WHITE_T, GREY_T, 40)
	local c2 = R(mo, "Lettering", -281.4, -795.04, -274.1, -795.0, FLOOR + 1.6, FLOOR + 4.2, GHOST)
	wordmark(c2, FACE.N, WHITE_T, GREY_T, 40)
	mp:SetAttribute("Sign", "Monument")

	-- the parcel lockers against the hub's south wall (open to the public), bicycle parking
	local lk = station(WB.model(m, "ParcelLockers"), "ParcelLockers", 1, "Forecourt")
	R(lk, "Cabinet", -264.6, HUB.z1, -258.4, HUB.z1 + 1.5, FLOOR, FLOOR + 7.2, { color = rgb(226, 228, 230), finish = Build.Finish.Metal })
	R(lk, "Plinth", -264.6, HUB.z1, -258.4, HUB.z1 + 1.4, FLOOR, FLOOR + 0.5, GRAPHM)
	local lh = R(lk, "Header", -264.6, HUB.z1 + 1.5, -258.4, HUB.z1 + 1.56, FLOOR + 6.0, FLOOR + 7.2, RED)
	words(lh, FACE.S, { { "PARCEL LOCKERS", WHITE_T, 0.16, 0.84, font = BRAND } }, 40)
	-- the doors: three columns of five, a graphite screen in the middle
	for c = 0, 2 do
		for r = 0, 4 do
			local x0, y0 = -264.4 + c * 2.07, FLOOR + 0.6 + r * 1.06
			if not (c == 1 and (r == 2 or r == 3)) then
				R(lk, "Door", x0 + 0.04, HUB.z1 + 1.5, x0 + 1.99, HUB.z1 + 1.54, y0 + 0.04, y0 + 1.0, deco(rgb(238, 240, 242), Enum.Material.Metal))
			end
		end
	end
	R(lk, "Screen", -262.2, HUB.z1 + 1.5, -260.8, HUB.z1 + 1.56, FLOOR + 2.8, FLOOR + 4.7, deco(rgb(30, 34, 40), Enum.Material.Glass))
	servicePoint(lk, -264.6, HUB.z1 + 1.5, -258.4, HUB.z1 + 4, "Lockers")
	local bk = WB.model(m, "BikeParking")
	for i, x in { -236.5, -233.5, -230.5 } do
		K.bikeHoop(bk, V(x, FLOOR, -794.6))
		if i ~= 2 then K.bike(bk, "Bicycle", V(x + 0.7, FLOOR, -794.6), true) end
	end

	-- the planted strip along the sidewalk (a low wall, the hedge, trees), the rear hedge and trees,
	-- the forecourt tree
	local pl = WB.model(m, "Planting")
	R(pl, "LowWall", -368, -791.6, HUB.x0, -791, 0, 1.6, PLINTH)
	R(pl, "LowWallCap", -368, -791.7, HUB.x0, -790.9, 1.6, 1.8, GRAPHITE)
	WB.hedge(pl, V(-366.5, 0, -793.1), V(-293.5, 0, -793.1), 1001, 0)
	WB.hedge(pl, V(-383.5, 0, -879), V(-208, 0, -879), 1002, 0)
	local tr = WB.model(m, "Trees")
	-- (Executive Development, 2026-12-26) the oaks at -337 and -372 keep their size: a smaller crown
	-- would bring their leaves lower over the sidewalk and the rear lane
	for i, x in { -360, -337, -314 } do WB.tree(tr, i == 2 and "StoreOak" or "StoreMaple", x, -793.1, 0.6, 1010 + i, 0.3, x == -337) end
	for i, x in { -372, -340, -308, -276, -244, -214 } do WB.tree(tr, i % 2 == 0 and "StoreBirch" or "StoreOak", x, -879, 0.62, 1020 + i, 0.3, x == -372) end
	WB.tree(tr, "StoreMaple", -298.5, -793.1, 0.5, 1031, 0.3)
	-- (2026-12-17 review) the forecourt maple moved 4.5 east and a little smaller, so its crown clears
	-- the monument's east end by about 1.3 and hides none of its lettering from either side
	WB.disc(tr, "TreePit", V(-259.5, 0, -794.6), 1.6, FLOOR, FLOOR + 0.04, L.mulch)
	WB.tree(tr, "StoreMaple", -259.5, -794.6, 0.42, 1032, FLOOR)
	WB.tree(tr, "StoreOak", -202, -798, 0.55, 1033, 0)

	-- signs: TRUCKS · DOCKS 1-4 on the north arm (for trucks heading north), the courier entrance
	-- (COURIERS & VANS IN · NO TRUCKS), the LPG cage on the rear wall
	local sg = WB.model(m, "Signs")
	postSign(sg, "TruckSign", -381.6, -374.8, -801.5, 3.6, 8.4, RED, "S", { -- (inside the corner's kerb)
		{ "JUNCTION FREIGHT & PARCEL", WHITE_T, 0.08, 0.28, font = BRAND },
		{ "TRUCKS  ·  DOCKS 1–4", WHITE_T, 0.34, 0.72, font = BRAND },
		{ "NEXT RIGHT", GREY_T, 0.76, 0.94 },
	})
	postSign(sg, "CourierSign", -206.6, -200.2, -792.2, 3.6, 8.6, WHITEP, "S", {
		{ "COURIERS & VANS IN", WHITE_T, 0.06, 0.36, font = BRAND },
		{ "NO TRUCKS", RED_C, 0.44, 0.74, font = BRAND },
		{ "Trucks: Service Road", GRAPH_C, 0.78, 0.94 },
	}, { 7.0, 8.6, RED })
	local lpg = station(WB.model(sg, "LPGCage"), "LPGStore", 1, "RearLane")
	meshFence(lpg, false, REAR.z1 - 2.2, -276, -271, Y, 4.4)
	meshFence(lpg, true, -276, REAR.z1 - 2.2, REAR.z1, Y, 4.4)
	meshFence(lpg, true, -271, REAR.z1 - 2.2, REAR.z1, Y, 4.4)
	for k = 0, 3 do post(lpg, "Cylinder", -275.2 + k * 1.1, REAR.z1 - 1.1, Y, Y + 3.0, 0.9, { color = rgb(214, 216, 218), finish = Build.Finish.Metal }) end
	local ls = R(lpg, "Sign", -275, REAR.z1 - 2.32, -272, REAR.z1 - 2.28, 2.8, 4.0, RED)
	words(ls, FACE.N, { { "LPG  ·  NO SMOKING", WHITE_T, 0.14, 0.86, font = BRAND } }, 40)
	cornerGuard(lpg)
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------
-- A curtain wall on face f from a0 to a1, 0 to 22: the graphite base (0 to 1.0; `doors` are gaps in
-- it, a sill at the floor), the floor band (10.2 to 12.4, the red band on it), the head (21.0 to
-- 22.0); each storey { y0, y1, edges, looks } has a pane between each pair of edges (a look of
-- false leaves the bay open) and a mullion at each edge.
local function curtain(parent, f, a0, a1, storeys, doors)
	local a = a0
	for _, d in doors or {} do
		onFace(parent, f, "Base", a, d[1], 0, 1.0, -0.4, 0, GRAPHM)
		onFace(parent, f, "Sill", d[1], d[2], 0, FLOOR, -0.4, 0, GRAPHM)
		a = d[2]
	end
	onFace(parent, f, "Base", a, a1, 0, 1.0, -0.4, 0, GRAPHM)
	onFace(parent, f, "FloorBand", a0, a1, 10.2, 12.4, -0.4, 0, GRAPHM)
	onFace(parent, f, "RedBand", a0, a1 + 0.15, 10.6, 12.0, 0, 0.15, REDM)
	onFace(parent, f, "Head", a0, a1, 21.0, 22.0, -0.4, 0, GRAPHM)
	for _, s in storeys do
		local e = s[3]
		for i = 1, #e - 1 do
			if s[4][i] then onFace(parent, f, "Glass", e[i], e[i + 1], s[1], s[2], -0.25, -0.15, s[4][i]) end
		end
		for _, b in e do onFace(parent, f, "Mullion", b - 0.2, b + 0.2, s[1], s[2], -0.45, 0.08, GRAPHM) end
	end
end

function JN.shell()
	local m = section("Shell")
	local H = HUB
	local hb = WB.model(m, "Hub")
	-- the openings: dock doors (west), load-out doors (east), the drivers' door and window, fire exits,
	-- clerestories (north, south, east); the office's two glazed faces (0 to 22)
	local CL0, CL1 = 23, 26
	local hN = { { H.x0 + 2, H.x1 - 2, CL0, CL1 }, { -283, -280, FLOOR, DOORTOP }, { -231, -228, FLOOR, DOORTOP } }
	local hS = { { -291.0, -287.4, FLOOR, DOORTOP }, { -286.2, -283.4, 3.6, 7.2 }, { OFFICE.x0, H.x1, 0, OFFICE.top } }
	table.insert(hS, { STAFFDOOR.x0, STAFFDOOR.x1, FLOOR, DOORTOP })
	for i = 0, 3 do table.insert(hS, { H.x0 + 2 + i * 8.6, H.x0 + 8.6 + i * 8.6, CL0, CL1 }) end
	local hW = {}
	for _, d in DOCKS do table.insert(hW, { d.z - DOOR, d.z + DOOR, 0, DOCKTOP }) end
	local hE = { { H.z0 + 2, -824, CL0, CL1 }, { OFFICE.z0, H.z1, 0, OFFICE.top } }
	for _, d in LOADOUT do table.insert(hE, { d.z - 2.6, d.z + 2.6, FLOOR, DOORTOP }) end
	wall(hb, "Wall", true, H.x0, H.x1, H.z0, H.z0 + 1, 0, H.eave, hN, CLAD)
	wall(hb, "Wall", true, H.x0, H.x1, H.z1 - 1, H.z1, 0, H.eave, hS, CLAD)
	wall(hb, "Wall", false, H.z0 + 1, H.z1 - 1, H.x0, H.x0 + 1, 0, H.eave, hW, CLAD)
	wall(hb, "Wall", false, H.z0 + 1, H.z1 - 1, H.x1 - 1, H.x1, 0, H.eave, hE, CLAD)
	-- the red ribbed parapet band and the graphite cap
	wall(hb, "Parapet", true, H.x0, H.x1, H.z0, H.z0 + 1, H.eave, H.top, nil, REDRIB)
	wall(hb, "Parapet", true, H.x0, H.x1, H.z1 - 1, H.z1, H.eave, H.top, nil, REDRIB)
	wall(hb, "Parapet", false, H.z0 + 1, H.z1 - 1, H.x0, H.x0 + 1, H.eave, H.top, nil, REDRIB)
	wall(hb, "Parapet", false, H.z0 + 1, H.z1 - 1, H.x1 - 1, H.x1, H.eave, H.top, nil, REDRIB)
	R(hb, "Cap", H.x0 - 0.15, H.z0 - 0.15, H.x1 + 0.15, H.z0 + 1.15, H.top, H.top + 0.4, GRAPHM)
	R(hb, "Cap", H.x0 - 0.15, H.z1 - 1.15, H.x1 + 0.15, H.z1 + 0.15, H.top, H.top + 0.4, GRAPHM)
	R(hb, "Cap", H.x0 - 0.15, H.z0 + 1.15, H.x0 + 1.15, H.z1 - 1.15, H.top, H.top + 0.4, GRAPHM)
	R(hb, "Cap", H.x1 - 1.15, H.z0 + 1.15, H.x1 + 0.15, H.z1 - 1.15, H.top, H.top + 0.4, GRAPHM)
	local fN = { runsX = true, t = H.z0, out = -1 }
	local fS = { runsX = true, t = H.z1, out = 1 }
	local fW = { runsX = false, t = H.x0, out = -1 }
	local fE = { runsX = false, t = H.x1, out = 1 }
	-- the concrete plinth (to 3.6) round the cladding
	for _, r in runs(H.x0, H.x1, hN, 1.8) do onFace(hb, fN, "Plinth", r[1], r[2], 0, 3.6, 0, 0.15, PLINTH) end
	for _, r in runs(H.x0, OFFICE.x0, hS, 1.8) do onFace(hb, fS, "Plinth", r[1], r[2], 0, 3.6, 0, 0.15, PLINTH) end
	for _, r in runs(H.z0, H.z1, hW, 1.8) do onFace(hb, fW, "Plinth", r[1], r[2], 0, 3.6, 0, 0.15, PLINTH) end
	for _, r in runs(H.z0, OFFICE.z0, hE, 1.8) do onFace(hb, fE, "Plinth", r[1], r[2], 0, 3.6, 0, 0.15, PLINTH) end
	-- clerestories
	glazing(hb, fN, H.x0 + 2, H.x1 - 2, CL0, CL1, 9)
	for i = 0, 3 do glazing(hb, fS, H.x0 + 2 + i * 8.6, H.x0 + 8.6 + i * 8.6, CL0, CL1, 1) end
	glazing(hb, fE, H.z0 + 2, -824, CL0, CL1, 5)
	-- the fire exits (north, onto the rear lane: a keep-clear box outside each)
	for _, x in { -283, -231 } do
		glazing(hb, fN, x, x + 3, FLOOR, DOORTOP, 0, true)
		onFace(hb, fN, "Door", x + 0.3, x + 2.7, FLOOR, DOORTOP - 0.3, -0.55, -0.45, GRAPHM)
		onFace(hb, fN, "PushBar", x + 0.6, x + 2.4, 3.6, 3.9, -0.75, -0.55, STEEL)
		local ex = onFace(hb, fN, "ExitSign", x + 0.6, x + 2.4, DOORTOP + 0.3, DOORTOP + 1.1, -1.15, -1.0, deco(rgb(30, 150, 80)))
		words(ex, FACE.S, { { "EXIT", WHITE_T, 0.12, 0.88, font = BRAND } }, 40)
		outline(hb, x - 0.5, H.z0 - 3.2, x + 3.5, H.z0 - 0.3, 0.25, YPAINT)
	end
	-- the drivers' door and window (the check-in room) under a red band
	-- (3.0 clear inside its frame; the door stands open on the forecourt so drivers can walk in)
	glazing(hb, fS, -291.0, -287.4, FLOOR, DOORTOP, 0, true)
	-- (hinged on the east side, so it stands clear of drivers coming from the steps)
	R(hb, "DoorLeaf", -287.82, H.z1, -287.7, H.z1 + 2.9, FLOOR, DOORTOP - 0.3, { color = GRAPH_C, finish = Build.Finish.Metal, collide = false })
	local dv = R(hb, "DoorVision", -287.84, H.z1 + 0.9, -287.68, H.z1 + 2.0, 4.4, 7.4, GLASS)
	dv.CanCollide = false
	glazing(hb, fS, -286.2, -283.4, 3.6, 7.2, 0)
	local db = onFace(hb, fS, "DriversBand", -291.4, -281.4, DOORTOP + 0.3, DOORTOP + 1.5, 0, 0.15, RED)
	words(db, FACE.S, { { "DRIVERS  ·  CHECK IN", WHITE_T, 0.14, 0.86, font = BRAND } }, 40)
	-- the staff entrance (Julie's L5, 2026-12-19): the hall's way in on foot. 4.5 clear in its frame,
	-- onto the walkway behind the rail (the forklift bay stays behind the rail); the leaf stands open
	-- outward, hinged on the east side: inward it would meet the rail, hinged west the monument's
	-- plinth; east it stands 1.9 clear of the parcel lockers. Tagged WorkEntrance: the pivot is the
	-- doorway's middle at floor level, facing out; Site is the Floors place it leads to.
	local SD = STAFFDOOR
	local se = WB.model(hb, "StaffEntrance")
	glazing(se, fS, SD.x0, SD.x1, FLOOR, DOORTOP, 0, true)
	R(se, "DoorLeaf", SD.x1 - 0.42, H.z1, SD.x1 - 0.3, H.z1 + 4.4, FLOOR, DOORTOP - 0.3, { color = GRAPH_C, finish = Build.Finish.Metal, collide = false })
	local sv = R(se, "DoorVision", SD.x1 - 0.44, H.z1 + 1.6, SD.x1 - 0.28, H.z1 + 2.8, 4.4, 7.4, GLASS)
	sv.CanCollide = false
	local sb = onFace(se, fS, "StaffBand", SD.x0 - 0.8, SD.x1 + 0.8, DOORTOP + 0.3, DOORTOP + 1.5, 0, 0.15, RED)
	words(sb, FACE.S, { { "STAFF ENTRANCE", WHITE_T, 0.14, 0.86, font = BRAND } }, 40)
	local mid = V((SD.x0 + SD.x1) / 2, FLOOR, H.z1 - 0.5)
	se.WorldPivot = CFrame.lookAt(mid, mid + OUT.S)
	se:SetAttribute("Site", "Junction Freight & Parcel")
	se:SetAttribute("Label", "staff entrance")
	se:AddTag("WorkEntrance")
	-- the load-out doors to the courier stands (A1, A2 rolled up; B1, B2 closed), their numbers
	for _, d in LOADOUT do
		local z0, z1 = d.z - 2.6, d.z + 2.6
		glazing(hb, fE, z0, z1, FLOOR, DOORTOP, 0, true)
		local up = d.stand == "A"
		onFace(hb, fE, "RollerDoor", z0 + 0.3, z1 - 0.3, up and DOORTOP - 1.4 or FLOOR, DOORTOP - 0.3, -0.55, -0.4, GALV)
		onFace(hb, fE, "RollBox", z0, z1, DOORTOP, DOORTOP + 1.1, -1.0, -1.8, GRAPHM)
		local nb = onFace(hb, fE, "BayNumber", d.z - 1.4, d.z + 1.4, DOORTOP + 0.5, DOORTOP + 2.3, 0, 0.2, RED)
		words(nb, FACE.E, { { d.n, WHITE_T, 0.1, 0.9, font = BRAND } }, 40)
	end
	-- the name on Commerce Way (south): the logo and the wordmark on the cladding
	logo(hb, V(-287.4, 16.4, H.z1 + 0.05), OUT.S, 6.6)
	wordmark(card(hb, fS, -283.4, -265.4, 14.15, 18.25), FACE.S, RED_C, GRAPH_C, 30)
	-- the name over the docks (west): the logo, the wordmark, DOCKS 1-4 (the reader's right is south)
	logo(hb, V(H.x0 - 0.05, 25.2, -846), OUT.W, 5.6)
	wordmark(card(hb, fW, -842.4, -825.4, 23.25, 27.15), FACE.W, RED_C, GRAPH_C, 30)
	local dl = card(hb, fW, -818, -806, 22.6, 26.2)
	words(dl, FACE.W, { { "DOCKS 1–4", GRAPH_C, 0.05, 0.95, font = BRAND } }, 30)

	-- the roof: the membrane on the deck, two roof lights over the floor, plant over the office
	local rf = WB.model(m, "Roof")
	local RX0, RX1 = H.x0 + 1, H.x1 - 1
	for _, b in { { H.z0 + 1, -850 }, { -847, -833 }, { -830, H.z1 - 1 } } do R(rf, "Roof", RX0, b[1], RX1, b[2], ROOF, ROOF + 0.6, ROOFM) end
	for _, b in { { -850, -847 }, { -833, -830 } } do
		R(rf, "Roof", RX0, b[1], -286, b[2], ROOF, ROOF + 0.6, ROOFM)
		R(rf, "Roof", -232, b[1], RX1, b[2], ROOF, ROOF + 0.6, ROOFM)
		R(rf, "RoofLight", -286, b[1], -232, b[2], ROOF + 0.3, ROOF + 1.0, SKY)
	end
	for _, x in { -250, -238 } do
		R(rf, "RooftopUnit", x - 2.5, -815, x + 2.5, -809, ROOF + 0.6, ROOF + 3.0, { color = rgb(196, 198, 200), finish = Build.Finish.Metal })
		WB.disc(rf, "Fan", V(x, 0, -812), 1.6, ROOF + 3.0, ROOF + 3.15, DARK)
	end

	-- the warehouse floor (the office has its own)
	local fl = WB.model(m, "Floors")
	R(fl, "Floor", IN.x0, IN.z0, IN.x1, OFFICE.z0, 0, FLOOR, FLOORW)
	R(fl, "Floor", IN.x0, OFFICE.z0, OFFICE.x0, IN.z1, 0, FLOOR, FLOORW)

	-- the office's walls to the warehouse (west: the door to the checker's aisle; north: the door to
	-- the parcel floor, the control room's window over the sort floor)
	local ow = WB.model(m, "OfficeWalls")
	-- (both doors 3.0 clear inside their frames)
	local wW = { { -810.3, -806.7, FLOOR, DOORTOP } }
	local wN = { { -239.6, -236.0, FLOOR, DOORTOP }, { -239.5, -227.5, UP + 3, UP + 7.8 } }
	wall(ow, "Wall", false, OFFICE.z0 + 1, H.z1 - 1, OFFICE.x0, OFFICE.x0 + 1, 0, OFFICE.top, wW, LINING)
	wall(ow, "Wall", true, OFFICE.x0, H.x1 - 1, OFFICE.z0, OFFICE.z0 + 1, 0, OFFICE.top, wN, LINING)
	local oW = { runsX = false, t = OFFICE.x0, out = -1 }
	local oN = { runsX = true, t = OFFICE.z0, out = -1 }
	-- (the west door's leaf folded back flat on the warehouse side, clear of the corridor)
	glazing(ow, oW, -810.3, -806.7, FLOOR, DOORTOP, 0, true)
	R(ow, "DoorLeaf", OFFICE.x0 - 0.27, -806.7, OFFICE.x0 - 0.15, -803.7, FLOOR, DOORTOP - 0.3, { color = GRAPH_C, finish = Build.Finish.Metal, collide = false })
	glazing(ow, oN, -239.6, -236.0, FLOOR, DOORTOP, 0, true)
	R(ow, "DoorLeaf", -236.42, OFFICE.z0 + 0.4, -236.3, OFFICE.z0 + 3.4, FLOOR, DOORTOP - 0.3, { color = GRAPH_C, finish = Build.Finish.Metal, collide = false })
	glazing(ow, oN, -239.5, -227.5, UP + 3, UP + 7.8, 2)
	for _, f in { oW, oN } do
		local a0, a1 = if f.runsX then OFFICE.x0 - 0.12 else OFFICE.z0, if f.runsX then H.x1 - 1 else H.z1 - 1
		local holes = if f.runsX then wN else wW
		-- (cut at y 1.0, inside the kick's height: at 0.5 the doors, which start at FLOOR, weren't cut,
		-- and the kick ran across both doorways; fixed 2026-12-17)
		for _, r in runs(a0, a1, holes, 1.0) do onFace(ow, f, "Kick", r[1], r[2], 0, FLOOR + 0.6, 0, 0.12, GRAPHITE) end
	end
	local sg = onFace(ow, oN, "Sign", -239.2, -236.6, DOORTOP + 0.3, DOORTOP + 1.3, 0, 0.12, WHITEP)
	words(sg, FACE.N, { { "OFFICE  ·  STAFF", GRAPH_C, 0.14, 0.86, font = BRAND } }, 40)

	-- the office's glazed faces: the base, the red band between the floors, the head; the lift's
	-- shaft behind opaque glass, frosted glass at the WCs; the entrance and the pickup window
	local of = WB.model(m, "OfficeFront")
	curtain(of, fS, OFFICE.x0, H.x1, {
		{ 1.0, 10.2, { -258, -253, -248, -242, -237.5, -233, -229.5, -226 }, { SPANDREL, GLASS, false, GLASS, GLASS, GLASS, GLASS } },
		{ 12.4, 21.0, { -258, -253, -249, -244.5, -240, -236.5, -233, -229.5, -226 }, { SPANDREL, FROST, GLASS, GLASS, GLASS, GLASS, GLASS, GLASS } },
	}, { { ENTRY.x0, ENTRY.x1 } })
	curtain(of, fE, OFFICE.z0, H.z1, {
		{ 1.0, 10.2, { -822, -815, -813, -809.4, -806, -803, -800 }, { FROST, GLASS, false, GLASS, GLASS, GLASS } },
		{ 12.4, 21.0, { -822, -817, -813, -809.5, -805, -800 }, { GLASS, GLASS, GLASS, GLASS, GLASS } },
	})
	R(of, "CornerPost", H.x1 - 0.45, H.z1 - 0.45, H.x1 + 0.08, H.z1 + 0.08, 0, OFFICE.top, GRAPHM)
	-- the entrance: the transom, sliding doors open behind the fixed glass
	onFace(of, fS, "Transom", ENTRY.x0, ENTRY.x1, DOORTOP, DOORTOP + 0.3, -0.45, 0.08, GRAPHM)
	onFace(of, fS, "Glass", ENTRY.x0, ENTRY.x1, DOORTOP + 0.3, 10.2, -0.25, -0.15, GLASS)
	R(of, "DoorLeaf", ENTRY.x0 - 3.0, H.z1 - 0.62, ENTRY.x0 + 0.1, H.z1 - 0.52, FLOOR, DOORTOP - 0.05, LEAF)
	R(of, "DoorLeaf", ENTRY.x1 - 0.1, H.z1 - 0.62, ENTRY.x1 + 3.0, H.z1 - 0.52, FLOOR, DOORTOP - 0.05, LEAF)
	-- the pickup window to stand C: a graphite panel, a steel shelf, the hatch, glass over it
	local pz0, pz1 = -813, -809.4
	onFace(of, fE, "Panel", pz0, pz1, 1.0, 3.4, -0.3, -0.1, GRAPHM)
	onFace(of, fE, "Shelf", pz0 + 0.2, pz1 - 0.2, 3.4, 3.6, -0.6, 0.9, STEEL)
	onFace(of, fE, "Transom", pz0, pz1, 5.5, 5.7, -0.45, 0.08, GRAPHM)
	onFace(of, fE, "Glass", pz0, pz1, 5.7, 10.2, -0.25, -0.15, GLASS)
	onFace(of, fE, "Hatch", pz0 + 0.2, (pz0 + pz1) / 2, 3.6, 5.5, -0.55, -0.48, LEAF)
	local pk = onFace(of, fE, "PickupSign", pz0 - 1.2, pz1 + 1.2, 7.4, 8.8, 0.1, 0.25, RED)
	words(pk, FACE.E, { { "PICKUP  ·  STAND C", WHITE_T, 0.12, 0.88, font = BRAND } }, 40)
	station(servicePoint(of, H.x1, pz0, H.x1 + 3, pz1, "PickupWindow"), "PickupWindow", 1, "Counter")

	-- the entrance canopy (graphite, the red fascia reading PARCEL COUNTER), hung on tie rods
	local cn = WB.model(m, "EntranceCanopy")
	R(cn, "Canopy", -252, H.z1, -238, H.z1 + 4.4, 9.5, 10.1, GRAPHM)
	local fa = R(cn, "Fascia", -252.15, H.z1 + 4.4, -237.85, H.z1 + 4.6, 9.2, 10.4, RED)
	words(fa, FACE.S, { { "PARCEL COUNTER", WHITE_T, 0.12, 0.88, font = BRAND } }, 40)
	R(cn, "Fascia", -252.15, H.z1, -252, H.z1 + 4.4, 9.2, 10.4, RED)
	R(cn, "Fascia", -238, H.z1, -237.85, H.z1 + 4.4, 9.2, 10.4, RED)
	for _, x in { -251, -239 } do rod(cn, "TieRod", V(x, 10.1, H.z1 + 4.1), V(x, 12.2, H.z1 + 0.1), 0.12, GRAPHM) end
	local cl = R(cn, "Fixture", -246, H.z1 + 1.6, -244, H.z1 + 2.6, 9.4, 9.5, NEON)
	local sp = lamp(cl, Enum.NormalId.Bottom, 1.4, 18)
	sp.Angle = 120
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks: four docks (1-2 inbound, 3-4 outbound), the dock aisle, the pallet jacks, the drivers' room
----------------------------------------------------------------------------------------------------
-- Which docks have a truck backed on (Fleet puts them there): their signals show red outside (stay)
-- and green inside (secured), the empty docks the opposite; doors are down at every dock.
local DOCKED = { [1] = true, [3] = true }

-- A wheel chock (a yellow rubber wedge with a handle), its base centred at `at`, its slope facing
-- `face` (towards the wheel).
local function chock(parent, at, face)
	local m = WB.model(parent, "WheelChock", { Asset = "WheelChock" })
	local f = CFrame.lookAt(at, at + V(face.X, 0, face.Z))
	Build.part(m, "Wedge", V(0.9, 0.8, 1.4), f * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, math.pi, 0), { class = "WedgePart", color = rgb(234, 188, 34), finish = { material = Enum.Material.Rubber } })
	box(m, "Base", f, V(-0.45, 0, -0.7), V(0.45, 0.1, 0.7), RUBBER)
	box(m, "Handle", f, V(-0.06, 0.6, 0.6), V(0.06, 1.3, 0.72), STEEL)
	return m
end

function JN.docks()
	local m = section("Docks")
	local fW = { runsX = false, t = HUB.x0, out = -1 }
	local fWi = { runsX = false, t = HUB.x0 + 1, out = 1 } -- the wall's inside face
	local DIAMOND = { color = rgb(160, 164, 168), finish = { material = Enum.Material.DiamondPlate } }
	for _, d in DOCKS do
		local dk = WB.model(m, "Dock" .. d.n, { DockNumber = d.n, Use = d.use, Handles = d.what, Operational = false })
		local z0, z1 = d.z - DOOR, d.z + DOOR
		local docked = DOCKED[d.n] == true
		-- the shelter: a red frame, black foam seals at the sides and the head, the use on the head
		onFace(dk, fW, "ShelterFrame", z0 - 1.2, z0, -1.6, DOCKTOP + 1.8, 0, 0.4, REDM)
		onFace(dk, fW, "ShelterFrame", z1, z1 + 1.2, -1.6, DOCKTOP + 1.8, 0, 0.4, REDM)
		local head = onFace(dk, fW, "ShelterHead", z0, z1, DOCKTOP + 0.6, DOCKTOP + 1.8, 0, 0.4, REDM)
		words(head, FACE.W, { { d.use, WHITE_T, 0.14, 0.86, font = BRAND } }, 40)
		onFace(dk, fW, "Seal", z0 - 1.0, z0 + 0.2, FLOOR + 0.4, DOCKTOP + 0.6, 0.4, 1.6, RUBBER)
		onFace(dk, fW, "Seal", z1 - 0.2, z1 + 1.0, FLOOR + 0.4, DOCKTOP + 0.6, 0.4, 1.6, RUBBER)
		onFace(dk, fW, "Seal", z0 + 0.2, z1 - 0.2, DOCKTOP - 0.4, DOCKTOP + 0.6, 0.4, 1.6, RUBBER)
		-- bumpers either side of the door (a trailer's tail stops 1.6 off the face)
		for _, s in { -1, 1 } do
			local zc = d.z + s * 3.5
			R(dk, "BumperPlate", HUB.x0 - 0.2, zc - 0.55, HUB.x0 - 0.04, zc + 0.55, FLOOR - 1.8, FLOOR, STEEL)
			R(dk, "Bumper", HUB.x0 - BUMP, zc - 0.45, HUB.x0 - 0.2, zc + 0.45, FLOOR - 1.6, FLOOR - 0.2, RUBBER)
		end
		-- the leveler (stowed, flush with the floor), its lip, yellow edges
		R(dk, "Leveler", LEVELERS.x0, d.z - 3.3, LEVELERS.x1, d.z + 3.3, FLOOR - 0.1, FLOOR + 0.04, DIAMOND)
		R(dk, "LevelerLip", HUB.x0 - 0.04, d.z - 3.3, LEVELERS.x0, d.z + 3.3, FLOOR - 0.1, FLOOR + 0.04, SAFETY)
		for _, s in { -1, 1 } do
			R(dk, "Edge", LEVELERS.x0, d.z + s * 3.3 - 0.15, LEVELERS.x1, d.z + s * 3.3 + 0.15, FLOOR, FLOOR + 0.06, YPAINT)
		end
		local cs = d.n == 4 and -1 or 1 -- the controls' side (dock 4's: north, clear of the drivers' room)
		local cz = cs > 0 and z1 + 1.1 or z0 - 1.1
		R(dk, "Control", HUB.x0 + 1, cz - 0.5, HUB.x0 + 1.4, cz + 0.5, 3.4, 5.4, { color = rgb(214, 216, 218), finish = Build.Finish.Metal })
		R(dk, "ControlButton", HUB.x0 + 1.4, cz - 0.25, HUB.x0 + 1.46, cz + 0.25, 4.6, 5.0, deco(rgb(40, 150, 70)))
		-- the roller door (down) and its roll box
		onFace(dk, fW, "RollerDoor", z0 + 0.3, z1 - 0.3, FLOOR, DOCKTOP - 0.2, -0.6, -0.45, GALV)
		onFace(dk, fWi, "RollBox", z0 - 0.2, z1 + 0.2, DOCKTOP - 0.2, DOCKTOP + 1.2, 0, 0.9, GRAPHM)
		-- the signals: outside (to the driver: red = stay) on the shelter's north side, inside (to the
		-- dock crew: green = the trailer is secured) by the controls
		local function signal(f, za, zb, d0, d1, redOn)
			onFace(dk, f, "SignalBox", za, zb, 5.2, 7.0, d0, d1, GRAPHM)
			onFace(dk, f, "SignalRed", za + 0.1, zb - 0.1, 6.2, 6.8, d1, d1 + 0.06, redOn and deco(rgb(255, 40, 30), Enum.Material.Neon) or deco(rgb(70, 24, 24)))
			onFace(dk, f, "SignalGreen", za + 0.1, zb - 0.1, 5.4, 6.0, d1, d1 + 0.06, redOn and deco(rgb(20, 60, 30)) or deco(rgb(40, 255, 110), Enum.Material.Neon))
		end
		signal(fW, z0 - 2.0, z0 - 1.4, 0, 0.3, docked)
		if cs > 0 then signal(fWi, z1 + 1.8, z1 + 2.4, 0, 0.3, not docked) else signal(fWi, z0 - 2.4, z0 - 1.8, 0, 0.3, not docked) end
		-- the dock number above the canopy, a lamp head at each dock (the canopy's light does the work)
		local nb = onFace(dk, fW, "NumberBoard", d.z - 2.2, d.z + 2.2, 16.6, 20.6, 0, 0.3, RED)
		words(nb, FACE.W, { { tostring(d.n), WHITE_T, 0.06, 0.94, font = BRAND } }, 30)
		onFace(dk, fW, "LampHead", z1 + 0.4, z1 + 1.4, 13.6, 14.2, 0, 0.8, GRAPHM)
		onFace(dk, fW, "LampLens", z1 + 0.5, z1 + 1.3, 13.5, 13.6, 0.05, 0.75, NEON)
		-- the wheel chock's holder on the dock face (the chock sits at a docked truck's wheels)
		R(dk, "ChockHolder", HUB.x0 - 0.3, z1 + 1.6, HUB.x0 - 0.04, z1 + 2.8, WELL.pad + 1.2, WELL.pad + 2.4, STEEL)
		if not docked then chock(dk, V(HUB.x0 - 0.75, WELL.pad + 1.25, z1 + 2.2), V(-1, 0, 0)) end
		-- the floor's markings inside: a yellow box in front of the leveler, the dock's number
		outline(dk, LEVELERS.x1 + 0.3, d.z - 4.2, LEVELERS.x1 + 6.5, d.z + 4.2, 0.25, YPAINT, FLOOR)
		station(servicePoint(dk, LEVELERS.x0, z0, LEVELERS.x1, z1, d.use == "INBOUND" and "Receiving" or "Shipping"), "Dock", d.n, "Docks", { Use = d.use })
	end
	floorWords(m, V(-1, 0, 0), {
		{ at = V(-281.6, 0, -853), w = 3.6, h = 3.0, text = "1" },
		{ at = V(-281.6, 0, -840), w = 3.6, h = 3.0, text = "2" },
		{ at = V(-281.6, 0, -824), w = 3.6, h = 3.0, text = "3" },
		{ at = V(-281.6, 0, -811), w = 3.6, h = 3.0, text = "4" },
	}, FLOOR)

	-- the dock canopy (steel, on tie rods) with its light over the four docks
	local cn = WB.model(m, "DockCanopy")
	local cz0, cz1 = HUB.z0 + 2, HUB.z1 - 6
	R(cn, "Canopy", HUB.x0 - 6, cz0, HUB.x0, cz1, 14.6, 15.4, GRAPHM)
	R(cn, "Fascia", HUB.x0 - 6.2, cz0, HUB.x0 - 6, cz1, 14.4, 15.8, REDM)
	for z = cz0 + 1, cz1, 13 do rod(cn, "TieRod", V(HUB.x0 - 5.6, 15.4, z), V(HUB.x0 - 0.1, 21, z), 0.15, GRAPHM) end
	local fx = R(cn, "Fixture", HUB.x0 - 4, -833, HUB.x0 - 2, -831, 14.5, 14.6, NEON)
	local sp = lamp(fx, Enum.NormalId.Bottom, 1.2, 28)
	sp.Angle = 140

	-- the pallet jacks' bays between the docks (yellow boxes) and the jacks parked in them
	for i, j in JACKS do
		outline(m, j.x0 + 0.2, j.z0 + 0.15, j.x1 - 0.2, j.z1 - 0.15, 0.2, YPAINT, FLOOR)
		K.palletJack(m, CFrame.lookAt(V((j.x0 + j.x1) / 2 + 2.0, FLOOR, (j.z0 + j.z1) / 2), V((j.x0 + j.x1) / 2 - 10, FLOOR, (j.z0 + j.z1) / 2)), { colour = RED_C })
	end

	-- the drivers' check-in room (the south-west corner): its walls, the counter between the drivers'
	-- side and receiving's desk, the window to the forecourt, its light
	local D = DOCKOFFICE
	local dr = WB.model(m, "DriversRoom")
	local CEIL = FLOOR + 9.6
	wall(dr, "Wall", true, D.x0, D.x1 + 0.3, D.z0 - 0.3, D.z0, FLOOR, CEIL, nil, LINING)
	-- the door 3.0 wide (its leaf open inside, against the south wall), a vision panel beside it
	wall(dr, "Wall", false, D.z0, D.z1, D.x1, D.x1 + 0.3, FLOOR, CEIL, { { -804.0, -801.0, FLOOR, DOORTOP }, { -805.3, -804.3, 4.0, 7.4 } }, LINING)
	R(dr, "Ceiling", D.x0, D.z0 - 0.3, D.x1 + 0.3, D.z1, CEIL, CEIL + 0.4, LINING)
	R(dr, "Floor", D.x0, D.z0, D.x1, D.z1, FLOOR, FLOOR + 0.04, OFFLOOR)
	R(dr, "Window", D.x1 + 0.1, -805.3, D.x1 + 0.2, -804.3, 4.0, 7.4, GLASS)
	R(dr, "DoorLeaf", D.x1 - 2.9, -801.12, D.x1 - 0.02, -801.0, FLOOR, DOORTOP - 0.3, { color = GRAPH_C, finish = Build.Finish.Metal, collide = false })
	local ds = R(dr, "DoorSign", D.x1 + 0.3, -803.4, D.x1 + 0.36, -801.4, DOORTOP + 0.2, DOORTOP + 0.9, WHITEP)
	words(ds, FACE.E, { { "RECEIVING OFFICE", GRAPH_C, 0.12, 0.88, font = BRAND } }, 40)
	-- the counter (north to south), its top, the check-in screen; receiving's desk and chair
	local cx = -287.2
	R(dr, "Counter", cx - 0.4, D.z0, cx + 0.4, D.z1 - 1.0, FLOOR, FLOOR + 3.4, WHITEP)
	R(dr, "CounterTop", cx - 0.7, D.z0, cx + 0.6, D.z1 - 0.9, FLOOR + 3.4, FLOOR + 3.6, OAK)
	R(dr, "Kick", cx - 0.42, D.z0, cx - 0.38, D.z1 - 1.0, FLOOR, FLOOR + 0.5, GRAPHITE)
	local kiosk = R(dr, "CheckInScreen", cx - 0.5, -804.4, cx - 0.4, -802.8, FLOOR + 3.9, FLOOR + 5.0, deco(rgb(26, 30, 36), Enum.Material.Glass))
	words(kiosk, FACE.W, { { "DRIVER CHECK-IN", WHITE_T, 0.1, 0.45, font = BRAND }, { "Scan your load number", GREY_T, 0.55, 0.85 } }, 50)
	station(kiosk, "DriverCheckIn", 1, "Docks")
	R(dr, "Monitor", -286.9, -805.3, -286.8, -804.1, FLOOR + 3.7, FLOOR + 4.7, deco(rgb(26, 30, 36)))
	K.chair(dr, V(-285.4, FLOOR, -803.6), V(-1, 0, 0), CHAIRL)
	local bs = R(dr, "Sign", D.x0 + 0.2, D.z0, D.x0 + 3.6, D.z0 + 0.06, 6.6, 7.8, RED)
	words(bs, FACE.S, { { "DRIVERS  ·  CHECK IN HERE", WHITE_T, 0.14, 0.86, font = BRAND } }, 40)
	R(dr, "Bench", D.x0 + 0.1, -805.3, D.x0 + 1.0, -802.9, FLOOR + 1.4, FLOOR + 1.7, OAK)
	R(dr, "BenchFrame", D.x0 + 0.2, -805.1, D.x0 + 0.9, -803.1, FLOOR, FLOOR + 1.4, GRAPHM)
	local pl = panel(dr, -287, -803.2, CEIL, 2, 2)
	lamp(pl, nil, 0.8, 12)
	return m
end

----------------------------------------------------------------------------------------------------
-- Warehouse: receiving and inspection, the cross-dock lanes, the racks, rails, walkways, the forklift
----------------------------------------------------------------------------------------------------
local WOODP = { color = rgb(178, 140, 94), finish = Build.Finish.Wood }
local LOADS = {
	CARDBOARD,
	{ color = rgb(232, 234, 236), finish = { material = Enum.Material.SmoothPlastic }, reflectance = 0.12 }, -- shrink-wrapped
	{ color = rgb(188, 150, 104), finish = Build.Finish.Wood }, -- crates
	{ color = rgb(66, 104, 150), finish = { material = Enum.Material.SmoothPlastic } }, -- totes
	CARDBOARD,
}

-- A pallet (a deck on three runners: 4.0 along the forks, 3.4 across) with a load h high, its base
-- centred at `at`; `along` is the forks' direction.
local function palletLoad(parent, at, along, h, look)
	local m = WB.model(parent, "PalletLoad")
	local f = CFrame.lookAt(at, at + along)
	for _, x in { -1.45, 0, 1.45 } do box(m, "Runner", f, V(x - 0.25, 0, -2.0), V(x + 0.25, 0.38, 2.0), WOODP) end
	box(m, "Deck", f, V(-1.7, 0.38, -2.0), V(1.7, 0.5, 2.0), WOODP)
	if h and h > 0 then box(m, "Load", f, V(-1.6, 0.5, -1.9), V(1.6, 0.5 + h, 1.9), look or CARDBOARD) end
	return m
end

-- One rack row (two bays of 9, four levels; the checked layout): graphite frames, red beams, pallets
-- at the four slots on every level (about 4 in 5 full), loads to 5.0 at most with the pallet.
local function rackRow(parent, row, seed)
	local m = WB.model(parent, "PalletRack", { Row = row.n, Bays = 2, Levels = #RACKS.levels, Slots = #RACKS.slots * #RACKS.levels })
	local r = Random.new(seed)
	local lines = { row.z0 + 0.2, row.z1 - 0.2 }
	local faceLine = row.face == row.z1 and 2 or 1
	for i = 0, 2 do
		local x = RACKS.x0 + i * RACKS.bay
		for _, z in lines do R(m, "Upright", x - 0.2, z - 0.2, x + 0.2, z + 0.2, FLOOR, FLOOR + RACKS.top, GRAPHM) end
		for _, y in { 5, 12, 19 } do R(m, "Brace", x - 0.08, lines[1], x + 0.08, lines[2], FLOOR + y, FLOOR + y + 0.15, GRAPHM) end
		-- the yellow sleeve on the aisle's upright (not past the rack's face)
		local zf = lines[faceLine]
		local a, b = if faceLine == 2 then zf - 0.25 else zf - 0.2, if faceLine == 2 then zf + 0.2 else zf + 0.25
		R(m, "Protector", x - 0.25, a, x + 0.25, b, FLOOR, FLOOR + 1.4, SAFETY)
	end
	for k = 2, #RACKS.levels do
		local y = FLOOR + RACKS.levels[k]
		for _, z in lines do R(m, "Beam", RACKS.x0, z - 0.2, RACKS.x1, z + 0.2, y - 0.6, y, REDM) end
	end
	local into = if faceLine == 2 then V(0, 0, -1) else V(0, 0, 1) -- the forks point into the rack
	local zc = if faceLine == 2 then row.z0 + 0.2 + 2.0 else row.z1 - 0.2 - 2.0
	for _, lv in RACKS.levels do
		for _, x in RACKS.slots do
			if r:NextNumber() < 0.82 then
				palletLoad(m, V(x, FLOOR + lv, zc), into, r:NextNumber(2.4, 4.4), LOADS[r:NextInteger(1, #LOADS)])
			end
		end
	end
	return m
end

-- A high-bay light under the roof (a fixture and its lens); `lit` adds the light (six in all).
local function highBay(parent, x, z, lit)
	local fx = R(parent, "HighBay", x - 1.3, z - 0.7, x + 1.3, z + 0.7, ROOF - 0.7, ROOF - 0.1, METAL)
	R(parent, "HighBayLens", x - 1.1, z - 0.5, x + 1.1, z + 0.5, ROOF - 0.78, ROOF - 0.7, NEON)
	rod(parent, "Hanger", V(x, ROOF - 0.1, z - 0.01), V(x, ROOF + 0.01, z), 0.08, METAL)
	if lit then
		local hb = lamp(fx, Enum.NormalId.Bottom, 2.2, 60)
		hb.Angle = 120
	end
	return fx
end

function JN.warehouse()
	local m = section("Warehouse")
	local fy = FLOOR

	-- the racks and the barrier across the rack aisle's east end (to the parcel floor)
	local rk = WB.model(m, "Racks", { Aisle = RACKAISLE.z1 - RACKAISLE.z0 })
	rackRow(rk, RACKS.rows[1], 101)
	rackRow(rk, RACKS.rows[2], 202)
	rail(rk, true, (RACKAISLE.x1 + SORTER.x0) / 2, RACKAISLE.z0, RACKAISLE.z1, fy)
	local ns = R(rk, "Sign", -249.3, -847.6, -249.1, -844.8, fy + 4.0, fy + 5.4, RED)
	words(ns, FACE.E, { { "FORKLIFT AISLE", WHITE_T, 0.08, 0.5, font = BRAND }, { "NO PEDESTRIANS", WHITE_T, 0.56, 0.92 } }, 50)
	R(rk, "Sign", -249.3, -847.6, -249.1, -844.8, fy + 3.6, fy + 4.0, GRAPHM)

	-- receiving and inspection, the outbound lanes (the cross-dock): outlines, one pallet in each
	local fr = WB.model(m, "FreightLanes")
	local lanes = {
		{ n = "Receiving", box = RECEIVING, text = { "RECEIVING", "INSPECTION" }, h = 3.6, look = LOADS[3] },
		{ n = "OutboundDock3", box = STAGING[1], text = { "OUTBOUND", "DOCK 3" }, h = 4.2, look = LOADS[2] },
		{ n = "OutboundDock4", box = STAGING[2], text = { "OUTBOUND", "DOCK 4" }, h = 3.0, look = LOADS[1] },
	}
	local fw = {}
	for _, l in lanes do
		local b = l.box
		local lm = WB.model(fr, l.n, { FreightLane = l.n, Operational = false })
		outline(lm, b.x0 + 0.15, b.z0 + 0.15, b.x1 - 0.15, b.z1 - 0.15, 0.25, PAINT, fy)
		local zc = (b.z0 + b.z1) / 2
		palletLoad(lm, V(-263.2, fy, zc), V(1, 0, 0), l.h, l.look)
		station(servicePoint(lm, b.x0, b.z0, b.x1, b.z1, l.n == "Receiving" and "Receiving" or "Staging"), "FreightLane", l.n, "Warehouse")
		table.insert(fw, { at = V(-268.3, 0, zc), w = 4.4, h = 1.0, text = l.text[1] })
		table.insert(fw, { at = V(-269.6, 0, zc), w = 4.4, h = 1.0, text = l.text[2] })
	end
	floorWords(fr, V(1, 0, 0), fw, fy)
	-- the inspection terminal on the office's wall at receiving (the inspector stands in the aisle)
	local it = station(WB.model(fr, "InspectionTerminal"), "Inspection", 1, "Warehouse")
	R(it, "Bracket", OFFICE.x0 - 0.3, -820.2, OFFICE.x0, -818.4, fy + 3.4, fy + 3.6, STEEL)
	R(it, "Screen", OFFICE.x0 - 0.24, -820.0, OFFICE.x0 - 0.04, -818.6, fy + 4.0, fy + 5.2, deco(rgb(26, 30, 36), Enum.Material.Glass))
	R(it, "Scanner", OFFICE.x0 - 0.28, -819.0, OFFICE.x0 - 0.06, -818.7, fy + 3.6, fy + 3.9, DARKS)
	-- the buffer between the lanes and the induction line: a yellow hatch
	local bf = WB.model(m, "Buffer")
	outline(bf, BUFFER.x0 + 0.1, BUFFER.z0 + 0.1, BUFFER.x1 - 0.1, BUFFER.z1 - 0.1, 0.15, YPAINT, fy)
	for x = BUFFER.x0 + 0.8, BUFFER.x1 - 0.6, 1.2 do
		WB.strip(bf, "Hatch", V(x - 0.35, 0, BUFFER.z1 - 0.2), V(x + 0.35, 0, BUFFER.z0 + 0.2), 0.22, fy, fy + 0.03, YPAINT)
	end

	-- the rails that keep people out of the forklifts' area, and the painted walkways
	local wk = WB.model(m, "Walkways")
	rail(wk, false, INDUCTION.z1, INDUCTION.x0, CHECKWALK.x0, fy) -- the induction line's south side
	rail(wk, true, CHECKWALK.x0 - 0.3, CHECKWALK.z0, SOUTHWALK.z0 - 0.3, fy) -- the checker's aisle
	rail(wk, false, SOUTHWALK.z0 - 0.3, SOUTHWALK.x0 + 0.3, CHECKWALK.x0 - 0.3, fy) -- the south walkway
	for _, w in {
		{ SOUTHWALK.x0 + 0.3, SOUTHWALK.z0, CHECKWALK.x0, SOUTHWALK.z1 },
		{ CHECKWALK.x0, CHECKWALK.z0, CHECKWALK.x1, CHECKWALK.z1 },
		{ CHECKWALK.x0, BUFFER.z0, CHECKWALK.x1, BUFFER.z1 },
		{ INDUCTION.x0 + 0.2, -831.1, PARCEL.x0, INDUCTION.z1 },
		{ OFFICE.x0, INDUCTION.z1, PARCEL.x0, OFFICE.z0 - 0.2 },
		{ PARCEL.x0, -829.7, MARSHAL.x0, EXCEPTIONS.z0 },
		{ PARCEL.x0, -831.2, SORTWALK.x1, -829.7 },
		{ SORTWALK.x0, LANES.z0, SORTWALK.x1, -831.2 },
		{ EXCEPTIONS.x1, EXCEPTIONS.z0, MARSHAL.x0, OFFICE.z0 - 0.2 },
	} do
		R(wk, "Walkway", w[1], w[2], w[3], w[4], fy, fy + 0.03, GREENP)
	end
	-- (west of the staff entrance's doorway, x -271.3..-266.2)
	floorWords(wk, V(0, 0, -1), { { at = V(-277, 0, -802.4), w = 7, h = 1.4, text = "WALKWAY" } }, fy)
	floorWords(wk, V(1, 0, 0), {
		{ at = V(-259.25, 0, -815), w = 6, h = 1.3, text = "WALKWAY" },
		{ at = V(-266, 0, -846.2), w = 9, h = 2.2, text = "FORKLIFTS ONLY" },
	}, fy)
	-- the crossing over the dock aisle (the one place a walkway meets the forklifts' path)
	local cr = WB.model(m, "Crossing")
	local cz = (CROSSING.z0 + CROSSING.z1) / 2
	WB.crosswalk(cr, V(CROSSING.x0, 0, cz), V(CROSSING.x1, 0, cz), CROSSING.z1 - CROSSING.z0 - 0.4, fy)
	for _, z in { CROSSING.z0 - 0.5, CROSSING.z1 + 0.5 } do R(cr, "StopLine", CROSSING.x0, z - 0.15, CROSSING.x1, z + 0.15, fy, fy + 0.03, PAINT) end

	-- the forklift parked in its bay (forks east, lowered), the bay's box
	local fb = WB.model(m, "ForkliftBay", { Equipment = "Forklift parking", Operational = false })
	outline(fb, FORKBAY.x0 + 0.15, FORKBAY.z0 + 0.15, FORKBAY.x1 - 0.15, FORKBAY.z1 - 0.15, 0.25, YPAINT, fy)
	local fz = -808.9
	K.forklift(fb, CFrame.lookAt(V(-267.1, fy, fz), V(-200, fy, fz)), { colour = RED_C })
	floorWords(fb, V(0, 0, -1), { { at = V(-266.5, 0, -805.2), w = 6.4, h = 1.0, text = "FORKLIFT PARKING" } }, fy)

	-- the high-bay lights (ten fixtures, six lit; the office is lit on its own)
	local lt = WB.model(m, "HighBays")
	for _, p in { { -280, -850, true }, { -264, -850 }, { -248, -850, true }, { -235, -850 }, { -280, -834 }, { -264, -834, true }, { -248, -834 }, { -235, -834, true }, { -280, -815, true }, { -264, -815, true } } do
		highBay(lt, p[1], p[2], p[3])
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Sort: the induction line, the sorter, the destination lanes, the courier bays, exceptions. Built
-- for gameplay later without rebuilding: every belt is tagged and its model says which way it runs;
-- every lane and bay has its attributes and a ServicePoint; DESTINATIONS (top) names the lanes.
----------------------------------------------------------------------------------------------------
local CS = game:GetService("CollectionService")
local BELTH = FLOOR + 2.6 -- the belts' top

-- A straight belt section from (x0, z0) to (x1, z1) (its length along X or Z), on legs.
local function belt(parent, name, x0, z0, x1, z1, dir)
	local m = WB.model(parent, name, { Conveyor = name, Direction = dir, Operational = false })
	local alongX = (x1 - x0) > (z1 - z0)
	local b = R(m, "Belt", x0 + (alongX and 0 or 0.15), z0 + (alongX and 0.15 or 0), x1 - (alongX and 0 or 0.15), z1 - (alongX and 0.15 or 0), BELTH - 0.15, BELTH, BELT)
	CS:AddTag(b, "JunctionConveyor")
	if alongX then
		R(m, "SideRail", x0, z0, x1, z0 + 0.15, BELTH - 0.5, BELTH + 0.25, STEEL)
		R(m, "SideRail", x0, z1 - 0.15, x1, z1, BELTH - 0.5, BELTH + 0.25, STEEL)
	else
		R(m, "SideRail", x0, z0, x0 + 0.15, z1, BELTH - 0.5, BELTH + 0.25, STEEL)
		R(m, "SideRail", x1 - 0.15, z0, x1, z1, BELTH - 0.5, BELTH + 0.25, STEEL)
	end
	local len = alongX and (x1 - x0) or (z1 - z0)
	local n = math.max(1, math.floor(len / 4.5))
	for i = 0, n do
		local a = (alongX and x0 or z0) + 0.4 + i * (len - 0.8) / n
		if alongX then
			R(m, "Leg", a - 0.1, z0 + 0.05, a + 0.1, z0 + 0.25, FLOOR, BELTH - 0.5, GRAPHM)
			R(m, "Leg", a - 0.1, z1 - 0.25, a + 0.1, z1 - 0.05, FLOOR, BELTH - 0.5, GRAPHM)
		else
			R(m, "Leg", x0 + 0.05, a - 0.1, x0 + 0.25, a + 0.1, FLOOR, BELTH - 0.5, GRAPHM)
			R(m, "Leg", x1 - 0.25, a - 0.1, x1 - 0.05, a + 0.1, FLOOR, BELTH - 0.5, GRAPHM)
		end
	end
	return m
end

function JN.sort()
	local m = section("Sort")
	local fy = FLOOR
	local r = Random.new(310)

	-- the induction line: the infeed rollers from dock 2, the belt east past the scan arch, the turn
	-- north onto the sorter; three induction stations on its south side
	local IB0, IB1 = INDUCTION.belt - 1.0, INDUCTION.belt + 1.0
	local ind = belt(m, "InductionConveyor", -268, IB0, SORTER.x0, IB1, "East")
	local inf = WB.model(ind, "Infeed", { Conveyor = "Infeed", Operational = false })
	R(inf, "Rollers", -271, IB0 + 0.15, -268, IB1 - 0.15, BELTH - 0.2, BELTH - 0.05, { color = rgb(170, 174, 178), finish = { material = Enum.Material.DiamondPlate } })
	R(inf, "SideRail", -271, IB0, -268, IB0 + 0.15, BELTH - 0.5, BELTH + 0.25, STEEL)
	R(inf, "SideRail", -271, IB1 - 0.15, -268, IB1, BELTH - 0.5, BELTH + 0.25, STEEL)
	R(inf, "Leg", -270.4, IB0 + 0.4, -270.2, IB1 - 0.4, fy, BELTH - 0.5, GRAPHM)
	parcel(inf, V(-270.2, BELTH - 0.05, INDUCTION.belt + 0.2), 1.4, 1.2, 1.0, 0.2)
	parcel(inf, V(-268.9, BELTH - 0.05, INDUCTION.belt - 0.3), 1.0, 0.9, 0.7, -0.3)
	local tr = WB.model(ind, "Transfer", { Conveyor = "Transfer", Direction = "East to North", Operational = false })
	local t = R(tr, "Belt", SORTER.x0, IB0, SORTER.x1, SORTER.z1, BELTH - 0.15, BELTH, BELT)
	CS:AddTag(t, "JunctionConveyor")
	R(tr, "SideRail", SORTER.x0, IB0, SORTER.x1, IB0 + 0.15, BELTH - 0.5, BELTH + 0.25, STEEL)
	R(tr, "SideRail", SORTER.x1 - 0.15, IB0 + 0.15, SORTER.x1, SORTER.z1, BELTH - 0.5, BELTH + 0.25, STEEL)
	R(tr, "Leg", SORTER.x1 - 0.3, IB0 + 0.1, SORTER.x1 - 0.1, IB0 + 0.3, fy, BELTH - 0.5, GRAPHM)
	for _, p in { { -264.5, 0.1 }, { -258.2, -0.25 }, { -250.6, 0.3 } } do
		parcel(ind, V(p[1], BELTH, INDUCTION.belt + p[2] * 0.6), 1.2 + r:NextNumber(0, 0.6), 1.0 + r:NextNumber(0, 0.4), 0.6 + r:NextNumber(0, 0.6), p[2])
	end
	-- the scan arch (a tunnel over the belt, its status light green)
	local sa = station(WB.model(ind, "ScanArch"), "ScanArch", 1, "Induction")
	R(sa, "Side", -253, IB0 - 0.3, -251, IB0, fy, BELTH + 2.0, GRAPHM)
	R(sa, "Side", -253, IB1, -251, IB1 + 0.3, fy, BELTH + 2.0, GRAPHM)
	R(sa, "Top", -253, IB0 - 0.3, -251, IB1 + 0.3, BELTH + 2.0, BELTH + 2.6, REDM)
	R(sa, "Status", -252.3, IB1 + 0.3, -251.7, IB1 + 0.36, BELTH + 1.2, BELTH + 1.8, deco(rgb(40, 255, 110), Enum.Material.Neon))
	for i, x in { -266, -261.5, -256 } do
		local st = station(WB.model(ind, "InductionStation" .. i), "Induction", i, "Induction")
		R(st, "Mat", x - 0.9, INDUCTION.z1 + 0.3 - 2.7 + 0.1, x + 0.9, INDUCTION.z1 - 0.5, fy, fy + 0.08, { color = rgb(30, 30, 32), finish = { material = Enum.Material.Rubber }, collide = false })
		R(st, "Post", x - 0.08, IB1, x + 0.08, IB1 + 0.16, BELTH + 0.25, BELTH + 3.0, GRAPHM)
		R(st, "Screen", x - 0.6, IB1 + 0.16, x + 0.6, IB1 + 0.26, BELTH + 2.0, BELTH + 2.9, deco(rgb(26, 30, 36), Enum.Material.Glass))
		R(st, "Scanner", x + 0.3, IB1 + 0.16, x + 0.55, IB1 + 0.4, BELTH + 1.2, BELTH + 1.6, DARKS)
		servicePoint(st, x - 1, IB1, x + 1, INDUCTION.z1, "Induction")
	end

	-- the sorter: north along the walkway, a pick tray at each lane (the lane's number on its rail),
	-- the reject bin at its end for the exception area
	local so = belt(m, "Sorter", SORTER.x0, SORTER.z0, SORTER.x1, IB0, "North") -- (the transfer is its first 2.4)
	so:SetAttribute("Lanes", LANES.n)
	so:SetAttribute("Expandable", "Spare lanes 8-9; the gantries read DESTINATIONS")
	local sz0, sz1 = LANES.z0, LANES.z0 + LANES.n * LANES.pitch
	local nums = {} -- the lanes' numbers on the walkway's floor, by the pick trays
	for i = 1, LANES.n do
		local zc = LANES.z0 + (i - 0.5) * LANES.pitch
		R(so, "PickTray", SORTER.x1 - 0.05, zc - 0.9, SORTER.x1 + 0.55, zc + 0.9, BELTH - 0.45, BELTH - 0.3, STEEL)
		R(so, "TrayLip", SORTER.x1 + 0.45, zc - 0.9, SORTER.x1 + 0.55, zc + 0.9, BELTH - 0.3, BELTH - 0.05, STEEL)
		table.insert(nums, { at = V((SORTWALK.x0 + SORTWALK.x1) / 2, 0, zc), w = 1.8, h = 1.6, text = tostring(i) })
		R(so, "Indicator", SORTER.x1 - 0.12, zc + 0.95, SORTER.x1 + 0.02, zc + 1.25, BELTH + 0.25, BELTH + 0.5, deco(i % 3 == 0 and rgb(40, 255, 110) or rgb(60, 66, 72), i % 3 == 0 and Enum.Material.Neon or Enum.Material.SmoothPlastic))
	end
	for _, p in { { -838.5, 0.2 }, { -846.4, -0.4 }, { -852.0, 0.1 } } do
		parcel(so, V((SORTER.x0 + SORTER.x1) / 2 + p[2] * 0.6, BELTH, p[1]), 1.1 + r:NextNumber(0, 0.5), 1.0 + r:NextNumber(0, 0.5), 0.6 + r:NextNumber(0, 0.6), p[2])
	end
	floorWords(so, V(1, 0, 0), nums, fy)
	local rj = station(WB.model(so, "RejectBin"), "RejectBin", 1, "Sort")
	local bx0, bx1, bz0, bz1 = SORTER.x0 - 0.2, SORTER.x1 + 0.2, -858.8, SORTER.z0
	R(rj, "Base", bx0, bz0, bx1, bz1, fy, fy + 0.3, GRAPHM)
	R(rj, "Side", bx0, bz0, bx0 + 0.12, bz1, fy + 0.3, BELTH - 0.4, REDM)
	R(rj, "Side", bx1 - 0.12, bz0, bx1, bz1, fy + 0.3, BELTH - 0.4, REDM)
	R(rj, "Side", bx0 + 0.12, bz0, bx1 - 0.12, bz0 + 0.12, fy + 0.3, BELTH - 0.4, REDM)
	local rf = R(rj, "Side", bx0 + 0.12, bz1 - 0.12, bx1 - 0.12, bz1, fy + 0.3, BELTH - 0.4, REDM)
	words(rf, FACE.S, { { "REJECTS", WHITE_T, 0.25, 0.75, font = BRAND } }, 50)
	parcel(rj, V(-247.8, fy + 0.3, -858.0), 1.2, 1.0, 0.8, 0.4)

	-- the lanes: yellow dividers, a roll cage in each (its open side to the walkway), the gantries
	-- over both ends (west: for the sorters; east: for the couriers) naming the destinations
	local ln = WB.model(m, "Lanes", { LaneCount = LANES.n, Pitch = LANES.pitch })
	for i = 0, LANES.n do
		local z = LANES.z0 + i * LANES.pitch
		R(ln, "Divider", LANES.x0 + 0.3, z - 0.1, LANES.x1 - 0.3, z + 0.1, fy, fy + 0.03, YPAINT)
	end
	local west, east = {}, {}
	for _, d in DESTINATIONS do
		local i = d.lane
		local z0 = LANES.z0 + (i - 1) * LANES.pitch
		local zc = z0 + LANES.pitch / 2
		local lm = WB.model(ln, "Lane" .. i, { LaneNumber = i, Destination = d.name, Kind = d.kind, Operational = false })
		rollCage(lm, V(-240.6, fy, zc), V(-1, 0, 0), d.kind == "Spare" and 0 or r:NextInteger(1, 3), 400 + i)
		local sp = servicePoint(lm, SORTWALK.x0, z0, SORTWALK.x1, z0 + LANES.pitch, "SortPoint")
		sp:SetAttribute("LaneNumber", i)
		servicePoint(lm, LANES.x0, z0, LANES.x1, z0 + LANES.pitch, "SortLane"):SetAttribute("LaneNumber", i)
		local u0, u1 = (z0 + 0.12 - sz0) / (sz1 - sz0), (z0 + LANES.pitch - 0.12 - sz0) / (sz1 - sz0)
		local col = d.kind == "Spare" and rgb(150, 154, 158) or GRAPH_C
		-- (the west gantry is read facing east: south is on the reader's right)
		table.insert(west, { tostring(i), RED_C, 0.04, 0.46, x0 = u0, x1 = u1, font = BRAND })
		table.insert(west, { d.name, col, 0.52, 0.94, x0 = u0, x1 = u1, font = BRAND })
		table.insert(east, { tostring(i), RED_C, 0.04, 0.46, x0 = 1 - u1, x1 = 1 - u0, font = BRAND })
		table.insert(east, { d.name, col, 0.52, 0.94, x0 = 1 - u1, x1 = 1 - u0, font = BRAND })
	end
	for _, g in { { LANES.x0 - 0.15, FACE.W, west, "WestGantry" }, { LANES.x1 + 0.15, FACE.E, east, "EastGantry" } } do
		local gm = WB.model(ln, g[4])
		local b = R(gm, "Board", g[1] - 0.1, sz0 + 0.1, g[1] + 0.1, sz1 - 0.1, 9.2, 11.0, WHITEP)
		R(gm, "Band", g[1] - 0.12, sz0 + 0.1, g[1] + 0.12, sz1 - 0.1, 11.0, 11.3, REDM)
		words(b, g[2], g[3], 30)
		for _, z in { sz0 + 1, (sz0 + sz1) / 2, sz1 - 1 } do R(gm, "Hanger", g[1] - 0.04, z - 0.04, g[1] + 0.04, z + 0.04, 11.3, ROOF, METAL) end
	end

	-- the courier bays at the load-out doors: A1, A2 (Junction's vans), B1, B2 (courier partners:
	-- rentable bays for player courier businesses later); a cage staged at each
	local mb = WB.model(m, "CourierBays")
	local bw = {}
	for _, d in LOADOUT do
		local bm = WB.model(mb, "Bay" .. d.n, { Bay = d.n, Stand = d.stand, Operator = d.stand == "A" and "Junction fleet" or "Courier partners", RentableLater = d.stand == "B", Operational = false })
		outline(bm, MARSHAL.x0 + 0.2, d.z - 2.4, MARSHAL.x1 - 0.2, d.z + 2.4, 0.2, PAINT, fy)
		rollCage(bm, V(-231.6, fy, d.z), V(1, 0, 0), r:NextInteger(1, 3), 500 + d.z)
		station(servicePoint(bm, MARSHAL.x0, d.z - 2.4, MARSHAL.x1, d.z + 2.4, "CourierBay"), "CourierBay", d.n, "Marshalling", { Stand = d.stand })
		table.insert(bw, { at = V(-228.4, 0, d.z), w = 2.4, h = 1.6, text = d.n })
		table.insert(bw, { at = V(-229.9, 0, d.z), w = 4.2, h = 0.7, text = d.stand == "A" and "JUNCTION" or "PARTNERS" })
	end
	floorWords(mb, V(1, 0, 0), bw, fy)

	-- exceptions: a mesh cage by the office wall (damaged, misrouted, undeliverable), its gate to the
	-- walkway, a bench, shelves, the rejects' parcels
	local E = EXCEPTIONS
	local ex = station(WB.model(m, "Exceptions", { Handles = "Damaged, misrouted and undeliverable parcels", Operational = false }), "Exceptions", 1, "Sort")
	meshFence(ex, false, E.z0, E.x0, E.x1, fy, 6.4, { -246.4, -243.6 })
	meshFence(ex, true, E.x0 + 0.15, E.z0, OFFICE.z0, fy, 6.4)
	meshFence(ex, true, E.x1 - 0.15, E.z0, OFFICE.z0, fy, 6.4)
	R(ex, "Gate", -246.3, E.z0 + 0.1, -246.2, E.z0 + 2.4, fy + 0.3, fy + 6.2, MESH) -- (open, inwards)
	local es = R(ex, "Sign", E.x0 + 0.2, E.z0 - 0.16, E.x1 - 0.2, E.z0 - 0.1, fy + 6.6, fy + 8.0, RED)
	words(es, FACE.N, { { "EXCEPTIONS", WHITE_T, 0.06, 0.58, font = BRAND }, { "DAMAGED · MISROUTED · UNDELIVERABLE", WHITE_T, 0.64, 0.92 } }, 50)
	R(ex, "BenchTop", E.x0 + 0.5, OFFICE.z0 - 1.6, -245.2, OFFICE.z0 - 0.1, fy + 3.0, fy + 3.2, STEEL)
	R(ex, "BenchFrame", E.x0 + 0.6, OFFICE.z0 - 1.5, -245.3, OFFICE.z0 - 0.2, fy, fy + 3.0, GRAPHM)
	for k = 0, 2 do R(ex, "Shelf", -244.6, OFFICE.z0 - 1.2, E.x1 - 0.4, OFFICE.z0 - 0.1, fy + 0.4 + k * 2.0, fy + 0.55 + k * 2.0, STEEL) end
	for _, x in { -244.6, E.x1 - 0.5 } do R(ex, "ShelfPost", x, OFFICE.z0 - 1.2, x + 0.1, OFFICE.z0 - 0.1, fy, fy + 4.8, GRAPHM) end
	parcel(ex, V(-247.4, fy + 3.2, OFFICE.z0 - 0.9), 1.4, 1.0, 0.9, 0.2)
	parcel(ex, V(-243.2, fy + 0.55, OFFICE.z0 - 0.65), 1.4, 0.9, 1.1, 0)
	parcel(ex, V(-241.6, fy + 2.55, OFFICE.z0 - 0.65), 1.0, 0.8, 0.8, 0.1)
	servicePoint(ex, E.x0, E.z0, E.x1, OFFICE.z0, "Exceptions")
	return m
end

----------------------------------------------------------------------------------------------------
-- Office: the public parcel counter, the staff side, the WC, the stair and the lift; upstairs the
-- control room over the sort floor, the manager's office, the staff room (lockers), training, a WC
----------------------------------------------------------------------------------------------------
local LEAFL = { color = rgb(214, 196, 168), finish = Build.Finish.Wood, collide = false }
local SCREEN = deco(rgb(24, 28, 34), Enum.Material.Glass)

-- An internal doorway: the casing round a0..a1 in a 0.3 wall centred on t (along X or Z), from y to
-- y + h, and its leaf standing open on the `side` (+1 or -1 across the wall) hinged at a0.
local function doorway(parent, alongX, t, a0, a1, y, h, side, hinge, flat)
	local function rr(name, b0, b1, c0, c1, y0, y1, look)
		if alongX then return R(parent, name, b0, c0, b1, c1, y0, y1, look) end
		return R(parent, name, c0, b0, c1, b1, y0, y1, look)
	end
	rr("Casing", a0 - 0.12, a0, t - 0.2, t + 0.2, y, y + h + 0.12, GRAPHM)
	rr("Casing", a1, a1 + 0.12, t - 0.2, t + 0.2, y, y + h + 0.12, GRAPHM)
	rr("Casing", a0 - 0.12, a1 + 0.12, t - 0.2, t + 0.2, y + h, y + h + 0.12, GRAPHM)
	if flat then
		-- (2026-12-17 review) folded right back against the wall's `side` face, beyond the hinge's
		-- casing: nothing in the room stands in its swing
		local w = (a1 - a0) - 0.1
		local b0, b1 = hinge == 1 and a1 + 0.12 or a0 - 0.12 - w, hinge == 1 and a1 + 0.12 + w or a0 - 0.12
		rr("DoorLeaf", b0, b1, math.min(t + side * 0.2, t + side * 0.32), math.max(t + side * 0.2, t + side * 0.32), y, y + h - 0.05, LEAFL)
		return
	end
	local c0, c1 = t + side * 0.2, t + side * (0.2 + (a1 - a0) - 0.1)
	-- the leaf stands open on its hinge (the a0 side, or a1 when hinge is 1), clear of the furniture
	local hx = hinge == 1 and a1 - 0.14 or a0 + 0.02
	rr("DoorLeaf", hx, hx + 0.12, math.min(c0, c1), math.max(c0, c1), y, y + h - 0.05, LEAFL)
end

-- (2026-12-17 review) A small room sign centred over a doorway a0..a1 in a wall centred on t (along X
-- or Z), on the wall's `face` side (+1 or -1 across it), its foot `y` (just above the casing).
local function roomSign(parent, alongX, t, a0, a1, y, face, text, width)
	local mid, w = (a0 + a1) / 2, width or 2.4
	local c0, c1 = t + face * 0.15, t + face * 0.2
	local b0, b1 = math.min(c0, c1), math.max(c0, c1)
	local p
	if alongX then
		p = R(parent, "RoomSign", mid - w / 2, b0, mid + w / 2, b1, y, y + 0.55, GRAPHITE)
		words(p, face == 1 and FACE.S or FACE.N, { { text, WHITE_T, 0.2, 0.8, font = BRAND } }, 60)
	else
		p = R(parent, "RoomSign", b0, mid - w / 2, b1, mid + w / 2, y, y + 0.55, GRAPHITE)
		words(p, face == 1 and FACE.E or FACE.W, { { text, WHITE_T, 0.2, 0.8, font = BRAND } }, 60)
	end
	p.CanCollide = false
	return p
end

-- A desk monitor: the screen (its face to `f`) on a stand, its base centred at `at`.
local function monitor(parent, at, f, w)
	local m = WB.model(parent, "Monitor")
	w = w or 1.6
	local cf = CFrame.lookAt(at, at + f)
	box(m, "Stand", cf, V(-0.3, 0, -0.1), V(0.3, 0.06, 0.35), GRAPHM)
	box(m, "Neck", cf, V(-0.06, 0.06, 0.15), V(0.06, 0.6, 0.25), GRAPHM)
	box(m, "Screen", cf, V(-w / 2, 0.45, 0), V(w / 2, 0.45 + w * 0.58, 0.1), SCREEN)
	return m
end

-- A shelf unit (posts at the ends, `n` shelves) between (x0, z0) and (x1, z1), parcels on it.
local function shelves(parent, x0, z0, x1, z1, y, n, seed)
	local m = WB.model(parent, "Shelves")
	local r = Random.new(seed)
	local alongX = (x1 - x0) > (z1 - z0)
	for e = 0, 1 do
		if alongX then
			local x = e == 0 and x0 or x1 - 0.12
			R(m, "Post", x, z0, x + 0.12, z1, y, y + 1.0 + n * 1.6, GRAPHM)
		else
			local z = e == 0 and z0 or z1 - 0.12
			R(m, "Post", x0, z, x1, z + 0.12, y, y + 1.0 + n * 1.6, GRAPHM)
		end
	end
	for k = 0, n - 1 do
		local sy = y + 0.4 + k * 1.6
		R(m, "Shelf", x0, z0, x1, z1, sy, sy + 0.1, STEEL)
		local len = alongX and (x1 - x0) or (z1 - z0)
		local a = 0.4
		for _ = 1, 12 do
			if a >= len - 1.0 then break end
			local w = r:NextNumber(0.7, 1.3)
			if r:NextNumber() < 0.75 then
				local p = alongX and V(x0 + a + w / 2, sy + 0.1, (z0 + z1) / 2) or V((x0 + x1) / 2, sy + 0.1, z0 + a + w / 2)
				parcel(m, p, alongX and w or 0.9, alongX and 0.9 or w, r:NextNumber(0.5, 1.2), r:NextNumber(-0.1, 0.1))
			end
			a += w + 0.25
		end
	end
	return m
end

function JN.office()
	local m = section("Office")
	local O = OFFICE
	local X0, X1, Z0, Z1 = O.x0 + 1, HUB.x1 - 0.4, O.z0 + 1, HUB.z1 - 0.4 -- inside the walls and the glass
	local ST, LF = OF.stair, OF.lift
	local r = (UP - FLOOR) / 18

	-- the floors: polished on the ground, carpet upstairs over a plastered slab, the roof
	local fl = WB.model(m, "Floors")
	R(fl, "Floor", X0, Z0, X1, Z1, 0, FLOOR, OFFLOOR)
	local function slab(x0, z0, x1, z1)
		R(fl, "Ceiling", x0, z0, x1, z1, GCEIL, UP - 0.06, LINING)
		R(fl, "Carpet", x0, z0, x1, z1, UP - 0.06, UP, CARPET)
	end
	slab(X0, Z0, ST.x0, LF.z0) -- the west corridor
	slab(ST.x0, ST.z1, X1, Z1) -- the hall and the south rooms
	slab(ST.x1, Z0, X1, ST.z1) -- the control room
	R(fl, "Roof", X0, Z0, X1, Z1, UCEIL, O.top - 0.6, LINING)
	R(fl, "RoofMembrane", X0, Z0, X1, Z1, O.top - 0.6, O.top - 0.5, ROOFM)

	-- the stair (the shared builder: 18 risers of 0.589 on 1.1 goings, a half landing), its walls
	local st = WB.model(m, "Stair", { Floors = 2 })
	local SL = { tread = { color = rgb(96, 100, 106), finish = { material = Enum.Material.SmoothPlastic } }, riser = LINING, stringer = GRAPHM, soffit = LINING, rail = STEEL, post = GRAPHM, glass = BALGLASS }
	local SPINE = { -817.15, -816.85 }
	Stairs.flight(st, "FlightA", { axis = "X", dir = 1, at = ST.x0, from = SPINE[2], to = ST.z1 - 0.1, y = FLOOR, risers = 9, rise = r, going = 1.1, sides = { "wall", "wall" }, under = "closed", look = SL })
	Stairs.landing(st, "Landing", -244.3, ST.z0 + 0.1, ST.x1 - 0.1, ST.z1 - 0.1, FLOOR + 9 * r, SL)
	local _, fb = Stairs.flight(st, "FlightB", { axis = "X", dir = -1, at = -244.2, from = ST.z0 + 0.1, to = SPINE[1], y = FLOOR + 9 * r, risers = 9, rise = r, going = 1.1, sides = { "wall", "guard" }, under = "open", look = SL })
	Stairs.spandrel(st, "Spine", "X", ST.x0, fb.underside(ST.x0), -244.3, fb.underside(-244.3), SPINE[1], SPINE[2], FLOOR, LINING)
	-- under the upper flight and the landing: closed off (the wall at the top flight's high end)
	R(st, "Wall", ST.x0, ST.z0, ST.x0 + 0.3, SPINE[1], FLOOR, GCEIL, LINING)
	-- the well's walls (south: the hall's north wall upstairs; east: the control room's), both floors
	for _, y in { { FLOOR, GCEIL }, { UP, UCEIL } } do
		R(st, "WellWall", ST.x0, ST.z1, ST.x1, ST.z1 + 0.3, y[1], y[2], LINING)
		R(st, "WellWall", ST.x1, ST.z0, ST.x1 + 0.3, ST.z1, y[1], y[2], LINING)
	end
	-- the guard upstairs along the well's open edge (over the lower flight's foot)
	R(st, "Guard", ST.x0 - 0.1, SPINE[1] - 0.15, ST.x0, ST.z1, UP + 0.15, UP + 2.8, BALGLASS)
	R(st, "GuardShoe", ST.x0 - 0.15, SPINE[1] - 0.15, ST.x0 + 0.05, ST.z1, UP, UP + 0.15, GRAPHM)
	R(st, "Handrail", ST.x0 - 0.13, SPINE[1] - 0.15, ST.x0 + 0.03, ST.z1, UP + 2.8, UP + 2.96, STEEL)
	R(st, "Newel", ST.x0 - 0.2, ST.z1 - 0.3, ST.x0 + 0.1, ST.z1, UP, UP + 3.1, GRAPHM)
	local sg = R(st, "Sign", ST.x0 - 0.06, -820.6, ST.x0 - 0.02, -817.6, UP + 7.0, UP + 8.2, WHITEP)
	words(sg, FACE.W, { { "CONTROL ROOM · TRAINING", GRAPH_C, 0.08, 0.48, font = BRAND }, { "STAFF ROOM · MANAGER", GRAPH_C, 0.54, 0.92, font = BRAND } }, 60)
	-- the stair's light (the well, both floors)
	local sl = R(st, "Pendant", -247.5, -818.0, -245.5, -816.0, UCEIL - 0.12, UCEIL, NEON)
	lamp(sl, nil, 1.2, 20)

	-- the lift: the shaft, its doors and call buttons on both floors (a prop for now)
	local lf = station(WB.model(m, "Lift", { Floors = 2, Operational = false }), "Lift", 1, "Office")
	R(lf, "Shaft", LF.x0, LF.z0, LF.x1, Z1, 0, O.top - 0.6, LINING)
	for i, y in { FLOOR, UP } do
		R(lf, "Frame", LF.x0 + 0.4, LF.z0 - 0.08, LF.x1 - 0.4, LF.z0, y, y + 7.6, GRAPHM)
		R(lf, "Doors", LF.x0 + 0.7, LF.z0 - 0.1, LF.x1 - 0.7, LF.z0 - 0.08, y, y + 7.3, STEEL)
		R(lf, "DoorSeam", (LF.x0 + LF.x1) / 2 - 0.02, LF.z0 - 0.11, (LF.x0 + LF.x1) / 2 + 0.02, LF.z0 - 0.1, y, y + 7.3, DARKS)
		R(lf, "CallPanel", LF.x0 + 0.05, LF.z0 - 0.08, LF.x0 + 0.35, LF.z0, y + 3.4, y + 4.6, STEEL)
		R(lf, "CallButton", LF.x0 + 0.12, LF.z0 - 0.12, LF.x0 + 0.28, LF.z0 - 0.08, y + 3.9, y + 4.1, deco(rgb(255, 214, 120), Enum.Material.Neon))
		servicePoint(lf, LF.x0, LF.z0 - 3, LF.x1, LF.z0, i == 1 and "LiftGround" or "LiftUpper", y)
	end

	------------------------------------------------------------------------------------------------
	-- the ground floor
	------------------------------------------------------------------------------------------------
	local g = WB.model(m, "Ground")
	-- the wall between the corridor and the staff side / lobby (the corridor opens into the staff
	-- area between the well and the counter)
	R(g, "Wall", ST.x0, -809.4, ST.x0 + 0.3, LF.z0, FLOOR, GCEIL, LINING)
	-- the WC (frosted glass on the east face)
	wall(g, "Wall", false, OF.wc.z0, OF.wc.z1, OF.wc.x0 - 0.3, OF.wc.x0, FLOOR, GCEIL, nil, LINING)
	-- (every doorway is 3.0 wide, 2.86 clear past its open leaf: a player is 2 across)
	wall(g, "Wall", true, OF.wc.x0 - 0.3, X1, OF.wc.z1, OF.wc.z1 + 0.3, FLOOR, GCEIL, { { -232.7, -229.7, FLOOR, DOORTOP - 0.4 } }, LINING)
	doorway(g, true, OF.wc.z1 + 0.15, -232.7, -229.7, FLOOR, DOORTOP - 0.4 - FLOOR, -1, 1)
	roomSign(g, true, OF.wc.z1 + 0.15, -232.7, -229.7, DOORTOP - 0.1, 1, "RESTROOM")
	asset(g, "SawyerToilet", V(-229.6, FLOOR, OF.wc.z0 + 1.0), V(0, 0, 1))
	asset(g, "SawyerVanity", V(OF.wc.x0 + 0.8, FLOOR, -817.8), V(1, 0, 0))

	-- the parcel counter: the public side (red front), the stations from west to east, a drop box
	local C = OF.counter
	local ct = WB.model(g, "ParcelCounter", { Operational = false })
	local CX0 = ST.x0 + 0.3
	R(ct, "Counter", CX0, C.z0, C.x1, C.z1, FLOOR, FLOOR + 3.4, WHITEP)
	R(ct, "CounterTop", CX0, C.z0 - 0.2, C.x1, C.z1 + 0.2, FLOOR + 3.4, FLOOR + 3.6, OAK)
	R(ct, "Front", CX0, C.z1, C.x1, C.z1 + 0.05, FLOOR + 0.5, FLOOR + 3.1, REDL)
	R(ct, "Kick", CX0, C.z1, C.x1, C.z1 + 0.04, FLOOR, FLOOR + 0.5, GRAPHITE)
	local SY = FLOOR + 3.6
	local STATIONS = {
		{ kind = "Weigh", name = "WEIGH", x0 = -251, x1 = -246.5 },
		{ kind = "Scan", name = "SCAN", x0 = -246.5, x1 = -242 },
		{ kind = "Label", name = "LABEL", x0 = -242, x1 = -237.5 },
		{ kind = "Collect", name = "COLLECT", x0 = -237.5, x1 = -233 },
		{ kind = "DropOff", name = "DROP-OFF", x0 = -233, x1 = C.x1 },
	}
	local signRows = {}
	for i, s in STATIONS do
		local sm = station(WB.model(ct, s.kind .. "Station"), s.kind, i, "Counter")
		local xc = (s.x0 + s.x1) / 2
		if s.kind ~= "DropOff" then monitor(sm, V(xc - 0.8, SY, C.z0 + 0.35), V(0, 0, -1), 1.5) end
		if s.kind == "Weigh" then
			R(sm, "ScalePlate", xc + 0.2, C.z0 + 0.2, xc + 2.0, C.z1 - 0.1, SY, SY + 0.12, STEEL)
			R(sm, "ScaleDisplay", xc + 0.5, C.z1 - 0.06, xc + 1.6, C.z1, SY - 0.9, SY - 0.2, deco(rgb(40, 255, 110), Enum.Material.Neon))
		elseif s.kind == "Scan" then
			R(sm, "Scanner", xc + 0.6, C.z0 + 0.6, xc + 1.2, C.z0 + 1.0, SY, SY + 0.5, DARKS)
		elseif s.kind == "Label" then
			R(sm, "LabelPrinter", xc + 0.3, C.z0 + 0.2, xc + 1.4, C.z0 + 1.1, SY, SY + 0.9, { color = rgb(236, 236, 232), finish = { material = Enum.Material.SmoothPlastic } })
			R(sm, "Labels", xc + 0.5, C.z0 + 1.1, xc + 1.2, C.z0 + 1.14, SY + 0.2, SY + 0.6, WHITEL)
		elseif s.kind == "Collect" then
			R(sm, "SignaturePad", xc + 0.4, C.z1 - 0.7, xc + 1.3, C.z1 - 0.2, SY, SY + 0.08, SCREEN)
		else
			-- the drop box: parcels posted from the lobby
			R(sm, "DropBox", s.x0 + 0.6, C.z1, s.x1 - 0.6, C.z1 + 1.2, FLOOR, FLOOR + 3.2, REDM)
			R(sm, "Slot", s.x0 + 0.9, C.z1 + 1.2, s.x1 - 0.9, C.z1 + 1.24, FLOOR + 2.2, FLOOR + 2.7, DARKS)
		end
		servicePoint(sm, s.x0, C.z1, s.x1, C.z1 + 3, "Counter"):SetAttribute("Station", s.kind)
		local W = C.x1 - CX0
		table.insert(signRows, { s.name, WHITE_T, 0.1, 0.9, x0 = (s.x0 - CX0) / W + 0.01, x1 = (s.x1 - CX0) / W - 0.01, font = BRAND })
	end
	-- the stations' names on a red board hung over the counter (read from the lobby: west is left)
	local cs = R(ct, "StationSign", CX0, C.z1 - 0.1, C.x1, C.z1 + 0.06, GCEIL - 1.9, GCEIL - 0.9, REDM)
	words(cs, FACE.S, signRows, 30)
	for _, x in { -250, -232 } do R(ct, "Hanger", x - 0.04, C.z1 - 0.04, x + 0.04, C.z1 + 0.04, GCEIL - 0.9, GCEIL, METAL) end
	-- behind the counter: collections waiting on shelves; the logo on the back wall
	shelves(g, -252.4, ST.z1 + 0.3, -246.4, ST.z1 + 1.5, FLOOR, 3, 71)
	shelves(g, -245.8, ST.z1 + 0.3, -240.3, ST.z1 + 1.5, FLOOR, 3, 72)
	shelves(g, OF.wc.x0 - 1.6, ST.z0 + 0.2, OF.wc.x0 - 0.4, OF.wc.z1 - 0.2, FLOOR, 3, 73)
	logo(g, V(-250.6, 7.9, ST.z1 + 0.32), OUT.S, 2.4)
	wordmark(card(g, { runsX = true, t = ST.z1 + 0.3, out = 1 }, -248.9, -242.2, 6.9, 8.9), FACE.S, RED_C, GRAPH_C, 40)
	-- the lobby: a self-service kiosk, the queue's stanchions, a bench, a plant, the mat
	local lb = WB.model(g, "Lobby")
	local ks = station(WB.model(lb, "Kiosk"), "Kiosk", 1, "Counter")
	R(ks, "Pedestal", -252.4, -805.0, -251.4, -804.2, FLOOR, FLOOR + 3.6, GRAPHM)
	R(ks, "Screen", -252.5, -804.25, -251.3, -804.15, FLOOR + 3.8, FLOOR + 5.4, SCREEN)
	R(ks, "Header", -252.5, -805.0, -251.3, -804.2, FLOOR + 5.6, FLOOR + 6.2, REDM)
	for _, x in { -241, -237, -233 } do post(lb, "Stanchion", x, -803.6, FLOOR, FLOOR + 3.2, 0.25, STEEL) end
	for _, a in { { -241, -237 }, { -237, -233 } } do R(lb, "Belt", a[1], -803.64, a[2], -803.56, FLOOR + 2.7, FLOOR + 3.0, REDL) end
	R(lb, "Bench", X1 - 1.4, -805.4, X1 - 0.2, -801.8, FLOOR + 1.4, FLOOR + 1.7, OAK)
	R(lb, "BenchFrame", X1 - 1.3, -805.2, X1 - 0.3, -802.0, FLOOR, FLOOR + 1.4, GRAPHM)
	asset(lb, "HousePlant", V(-252.2, FLOOR, -801.6), V(0, 0, 1), "soft")
	R(lb, "Mat", ENTRY.x0, Z1 - 2.4, ENTRY.x1, Z1 - 0.05, FLOOR, FLOOR + 0.03, { color = rgb(48, 50, 54), finish = { material = Enum.Material.Fabric }, collide = false })
	-- the ceiling's panels; the lobby's and the staff side's lights
	for _, p in { { -247, -803.5 }, { -231, -803.5 }, { -236, -810.2 }, { -236.5, -817 }, { -230, -818 }, { -255, -817 }, { -255, -809 } } do panel(g, p[1], p[2], GCEIL, 2.4, 1.2) end
	lamp(panel(g, -239, -803.5, GCEIL, 2.4, 1.2), nil, 1.0, 18) -- the lobby and the counter
	panel(g, -247, -810.2, GCEIL, 2.4, 1.2)
	lamp(panel(g, -242, -811.2, GCEIL, 2.4, 1.2), nil, 1.0, 18) -- the staff side, the corridor, the WC

	------------------------------------------------------------------------------------------------
	-- upstairs
	------------------------------------------------------------------------------------------------
	local u = WB.model(m, "Upper")
	local DH = 7.4 -- the doors' height upstairs
	local RM = OF.rooms
	-- the control room's south wall (its door to the hall)
	wall(u, "Wall", true, ST.x1 + 0.3, X1, ST.z1, ST.z1 + 0.3, UP, UCEIL, { { -239.4, -236.4, UP, UP + DH } }, LINING)
	-- (2026-12-17 review) its leaf folds back flat inside, east of the door: open square it stood in
	-- front of the routes board and touched the first dispatch chair
	doorway(u, true, ST.z1 + 0.15, -239.4, -236.4, UP, DH, -1, 1, true)
	roomSign(u, true, ST.z1 + 0.15, -239.4, -236.4, UP + DH + 0.3, 1, "CONTROL ROOM", 2.7)
	-- the south rooms: the hall's south wall with a door to each (3.0 wide, each leaf open against
	-- a divider or the glass), the dividers, the WC's west wall
	local doors = { { -252.3, -249.3, 1 }, { -248.6, -245.6, 0 }, { -236.3, -233.3, 1 }, { -230.0, -227.0, 1 } }
	local holes = {}
	for _, d in doors do table.insert(holes, { d[1], d[2], UP, UP + DH }) end
	wall(u, "Wall", true, ST.x0 + 0.3, X1, RM.z0 - 0.3, RM.z0, UP, UCEIL, holes, LINING)
	for _, d in doors do doorway(u, true, RM.z0 - 0.15, d[1], d[2], UP, DH, 1, d[3]) end
	for i, name in { "RESTROOM", "BREAKROOM", "TRAINING ROOM", "MANAGER" } do
		roomSign(u, true, RM.z0 - 0.15, doors[i][1], doors[i][2], UP + DH + 0.3, -1, name, i == 3 and 2.7 or 2.4)
	end
	R(u, "Wall", ST.x0, RM.z0 - 0.3, ST.x0 + 0.3, Z1, UP, UCEIL, LINING)
	for _, x in { RM.wc[2], RM.staff[2], RM.training[2] } do R(u, "Divider", x - 0.15, RM.z0, x + 0.15, Z1, UP, UCEIL, LINING) end

	-- the control room: two dispatch desks facing the window over the sort floor, the routes board
	local cr = station(WB.model(u, "ControlRoom"), "ControlRoom", 1, "Office")
	for i, d in { { -238.8, -234.0 }, { -233.4, -228.0 } } do
		local dk = station(WB.model(cr, "DispatchDesk" .. i), "Dispatch", i, "ControlRoom")
		R(dk, "Top", d[1], -820.4, d[2], -818.6, UP + 2.6, UP + 2.8, OAK)
		R(dk, "Panel", d[1] + 0.1, -820.3, d[1] + 0.25, -818.7, UP, UP + 2.6, GRAPHM)
		R(dk, "Panel", d[2] - 0.25, -820.3, d[2] - 0.1, -818.7, UP, UP + 2.6, GRAPHM)
		R(dk, "Modesty", d[1] + 0.25, -820.3, d[2] - 0.25, -820.1, UP + 0.6, UP + 2.6, GRAPHM)
		for k = 0, 1 do monitor(dk, V(d[1] + 1.4 + k * 2.0, UP + 2.8, -820.0), V(0, 0, 1), 1.7) end
		K.chair(dk, V((d[1] + d[2]) / 2, UP, -817.2), V(0, 0, -1), CHAIRL)
	end
	local vw = R(cr, "RoutesBoard", ST.x1 + 0.3, -820.6, ST.x1 + 0.4, -814.4, UP + 3.0, UP + 7.0, SCREEN)
	local rows = { { "OUTBOUND ROUTES", WHITE_T, 0.03, 0.15, x0 = 0.04, x1 = 0.96, font = BRAND, align = Enum.TextXAlignment.Left } }
	for i, d in DESTINATIONS do
		local y0 = 0.2 + (i - 1) * 0.078
		local spare = d.kind == "Spare"
		table.insert(rows, { d.lane .. "  " .. d.name, spare and rgb(130, 136, 142) or GREY_T, y0, y0 + 0.064, x0 = 0.04, x1 = 0.7, align = Enum.TextXAlignment.Left })
		table.insert(rows, { spare and "—" or "OPEN", spare and rgb(130, 136, 142) or rgb(90, 220, 130), y0, y0 + 0.064, x0 = 0.74, x1 = 0.96, align = Enum.TextXAlignment.Right })
	end
	words(vw, FACE.E, rows, 40)
	servicePoint(cr, ST.x1 + 0.3, ST.z0, X1, ST.z1, "Dispatch", UP)

	-- the manager's office (the corner, glazed on two sides)
	local mg = station(WB.model(u, "ManagersOffice"), "ManagersOffice", 1, "Office")
	-- (the desk against the west divider: the way round it is on the glass side, 2.9 wide)
	R(mg, "Desk", -232.2, -806.8, -229.2, -805.0, UP + 2.6, UP + 2.8, OAK)
	R(mg, "DeskPanel", -232.2, -806.7, -232.0, -805.1, UP, UP + 2.6, GRAPHM)
	R(mg, "DeskPanel", -229.4, -806.7, -229.2, -805.1, UP, UP + 2.6, GRAPHM)
	monitor(mg, V(-230.7, UP + 2.8, -806.3), V(0, 0, 1), 1.6)
	K.chair(mg, V(-230.7, UP, -803.4), V(0, 0, -1), CHAIRL)
	asset(mg, "CateringConferenceChair", V(-231.3, UP, -808.3), V(0, 0, 1), "soft")
	R(mg, "Cabinet", -232.7, -803.0, -231.5, -801.0, UP, UP + 3.6, GRAPHM)
	asset(mg, "HousePlant", V(-227.4, UP, -801.4), V(0, 0, 1), "soft")
	-- the training room: a table, chairs, a screen
	local tr = station(WB.model(u, "TrainingRoom"), "Training", 1, "Office")
	R(tr, "Table", -238.8, -806.4, -234.4, -803.8, UP + 2.6, UP + 2.8, OAK)
	R(tr, "TableFrame", -238.4, -805.6, -234.8, -804.6, UP, UP + 2.6, GRAPHM)
	for _, c in { { -237.6, -807.2, 1 }, { -235.6, -807.2, 1 }, { -237.6, -803.0, -1 }, { -235.6, -803.0, -1 } } do
		asset(tr, "CateringConferenceChair", V(c[1], UP, c[2]), V(0, 0, c[3]), "soft")
	end
	local ts = R(tr, "Screen", -239.6, RM.z0, -236.6, RM.z0 + 0.1, UP + 3.4, UP + 5.4, SCREEN)
	words(ts, FACE.S, { { "SAFE LIFTING  ·  PALLET HANDLING", WHITE_T, 0.36, 0.64, font = BRAND } }, 40)
	-- the staff room: lockers, a table and chairs, the kitchenette
	local sr = station(WB.model(u, "StaffRoom"), "Breakroom", 1, "Office")
	-- (the lockers start south of the door's open leaf)
	local lk = WB.model(sr, "Lockers", { Lockers = 5 })
	local LX = RM.staff[1] + 0.15
	R(lk, "Body", LX, -806.2, LX + 1.3, -801.2, UP, UP + 6.4, { color = rgb(196, 200, 204), finish = Build.Finish.Metal })
	R(lk, "Plinth", LX, -806.2, LX + 1.3, -801.2, UP, UP + 0.4, REDM)
	for k = 1, 4 do R(lk, "Seam", LX + 1.3, -806.2 + k, LX + 1.34, -806.2 + k + 0.04, UP + 0.4, UP + 6.4, DARKS) end
	R(lk, "Seam", LX + 1.3, -806.2, LX + 1.34, -801.2, UP + 3.4, UP + 3.44, DARKS)
	R(sr, "Table", -245.6, -805.6, -242.4, -803.2, UP + 2.6, UP + 2.8, OAK)
	post(sr, "TableLeg", -244.0, -804.4, UP, UP + 2.6, 0.3, GRAPHM)
	for _, c in { { -245.0, -806.4, 1 }, { -243.0, -806.4, 1 }, { -245.0, -802.4, -1 }, { -243.0, -802.4, -1 } } do
		asset(sr, "CateringConferenceChair", V(c[1], UP, c[2]), V(0, 0, c[3]), "soft")
	end
	R(sr, "Kitchenette", RM.staff[2] - 1.5, -808.8, RM.staff[2] - 0.15, -803.4, UP, UP + 3.4, WHITEP)
	R(sr, "Worktop", RM.staff[2] - 1.6, -808.8, RM.staff[2] - 0.15, -803.4, UP + 3.4, UP + 3.6, OAK)
	asset(sr, "CateringMicrowave", V(RM.staff[2] - 0.85, UP + 3.6, -807.6), V(-1, 0, 0), "soft")
	asset(sr, "CateringMiniFridge", V(RM.staff[2] - 0.85, UP, -802.3), V(-1, 0, 0), "solid")
	-- the WC upstairs
	asset(u, "SawyerToilet", V(-251.0, UP, Z1 - 1.0), V(0, 0, -1))
	asset(u, "SawyerVanity", V(RM.wc[1] + 0.9, UP, -806.6), V(1, 0, 0))
	-- the ceiling's panels; the hall's, the control room's and the rooms' lights
	for _, p in { { -248, -811.2 }, { -236, -811.2 }, { -255, -817 }, { -255, -809 }, { -251, -805 }, { -244.5, -805 }, { -236.5, -805 }, { -230.5, -817 } } do panel(u, p[1], p[2], UCEIL, 2.4, 1.2) end
	lamp(panel(u, -230, -805, UCEIL, 2.4, 1.2), nil, 1.0, 18) -- the manager, training, the staff room
	lamp(panel(u, -242, -811.2, UCEIL, 2.4, 1.2), nil, 0.9, 16) -- the hall, the corridor, the WC
	lamp(panel(u, -236.5, -817, UCEIL, 2.4, 1.2), nil, 1.0, 16) -- the control room
	return m
end

----------------------------------------------------------------------------------------------------
-- Fleet: Junction's branded vehicles (the library's day cab, pup and box truck; the game's van; a
-- new cargo bike). Docked trucks sit pitched on the well's ramp, chocked; nothing is driveable.
----------------------------------------------------------------------------------------------------
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
local SIDE_ROWS = {
	{ text = "JUNCTION", colour = RED_C, y0 = 0.0, y1 = 0.56, x0 = 0.2, x1 = 0.98, font = BRAND, align = Enum.TextXAlignment.Left },
	{ text = "FREIGHT & PARCEL", colour = GRAPH_C, y0 = 0.62, y1 = 0.84, x0 = 0.205, x1 = 0.78, font = BRAND, align = Enum.TextXAlignment.Left },
}
local REAR_ROWS = {
	{ text = "JUNCTION", colour = RED_C, y0 = 0.05, y1 = 0.6, x0 = 0.04, x1 = 0.96, font = BRAND },
	{ text = "FREIGHT & PARCEL", colour = GRAPH_C, y0 = 0.64, y1 = 0.95, x0 = 0.1, x1 = 0.9, font = BRAND },
}
local BAND = { { y0 = 0, y1 = 1, colour = RED_C } }

-- The livery on a vehicle's sides (the academy's method): the wordmark on a plate w x h at `mid` on
-- each side, the logo at its left, a red band (bw long) bandDrop below, the rear plate.
local function brand(v, mid, along, w, h, bw, bandDrop, rearAt, rearW)
	local side = V(-along.Z, 0, along.X)
	local spots = {
		{ mid + side * 20, -side, w, h, SIDE_ROWS, 30 },
		{ mid - side * 20, side, w, h, SIDE_ROWS, 30 },
		{ mid - V(0, bandDrop, 0) + side * 20, -side, bw, 1.4, BAND, 30 },
		{ mid - V(0, bandDrop, 0) - side * 20, side, bw, 1.4, BAND, 30 },
	}
	if rearAt then table.insert(spots, { rearAt - along * 30, along, rearW, rearW * 0.3, REAR_ROWS, 40 }) end
	local hits = livery(v, spots)
	for i = 1, 2 do
		local h0 = hits[i]
		if h0 then
			local right = V(0, 1, 0):Cross(h0.n)
			local s = h * 0.62
			logo(v, h0.at + h0.n * 0.04 + right * (-w / 2 + s / 2 + 0.1) + V(0, h / 2 - s / 2 - 0.1, 0), h0.n, s)
		end
	end
	return hits
end

-- The well's floor under x (the pad, then the ramp up to the court).
local function wellY(x)
	if x >= WELL.rampTo then return WELL.pad end
	if x >= WELL.x0 then return WELL.pad + (WELL.rampTo - x) / (WELL.rampTo - WELL.x0) * (Y - WELL.pad) end
	return Y
end

-- Pitches a vehicle (placed level on the pad, its front to -X): lifted by `lift`, then turned by `a`
-- (front up) about the point (px, py) on its centreline z.
local function tilt(v, px, py, z, a, lift)
	if lift and lift ~= 0 then v:PivotTo(v:GetPivot() + V(0, lift, 0)) end
	local p = V(px, py, z)
	v:PivotTo(CFrame.new(p) * CFrame.Angles(0, 0, -a) * CFrame.new(-p) * v:GetPivot())
	v:SetAttribute("PitchDegrees", math.floor(math.deg(a) * 10 + 0.5) / 10)
end

-- The slope between two axles standing on the well's floor (front to -X).
local function slope(rearX, frontX)
	return math.atan((wellY(frontX) - wellY(rearX)) / (rearX - frontX))
end

-- The rear-most and front-most wheels' X (parts named ...Wheel...; the front is -X), or nil.
local function axles(v)
	local lo, hi = math.huge, -math.huge
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") and (d.Name:find("Wheel") or d.Name:find("Tyre") or d.Name:find("Tire")) then
			lo, hi = math.min(lo, d.Position.X), math.max(hi, d.Position.X)
		end
	end
	if lo == math.huge then return nil end
	return hi, lo
end

-- The smallest gap between a vehicle's tyres and the ground over x0..x1, on both tracks (z +- 3.6):
-- a ray up from under the ground hits only the vehicle, a ray down from that point only the ground.
local function tyreGap(v, x0, x1, z)
	local up = RaycastParams.new()
	up.FilterType = Enum.RaycastFilterType.Include
	up.FilterDescendantsInstances = { v }
	local dn = RaycastParams.new()
	dn.FilterType = Enum.RaycastFilterType.Exclude
	dn.FilterDescendantsInstances = { v }
	dn.RespectCanCollide = true
	local best = math.huge
	for i = 0, 24 do
		local x = x0 + (x1 - x0) * i / 24
		for _, dz in { -3.6, 3.6 } do
			local a = workspace:Raycast(V(x, WELL.base - 6, z + dz), V(0, 30, 0), up)
			local b = a and workspace:Raycast(a.Position + V(0, 0.05, 0), V(0, -10, 0), dn)
			if b then best = math.min(best, a.Position.Y - b.Position.Y) end
		end
	end
	-- the tyres' collision shells sit a little inside the visible tyres
	return best < math.huge and math.max(best - 0.05, 0) or 0
end

-- Lowers a vehicle (its front to -X) by dR at rearX and dF at frontX, turning it about the ground
-- under its rear axle.
local function lower(v, rearX, dR, frontX, dF, z)
	local p = V(rearX, wellY(rearX), z)
	local a = math.atan((dF - dR) / (rearX - frontX))
	v:PivotTo(CFrame.new(0, -dR, 0) * CFrame.new(p) * CFrame.Angles(0, 0, a) * CFrame.new(-p) * v:GetPivot())
	local was = v:GetAttribute("PitchDegrees") or 0
	v:SetAttribute("PitchDegrees", math.floor((was - math.deg(a)) * 10 + 0.5) / 10)
end

-- The day cab and the 28-ft pup backed onto a dock (the academy's coupling: 39.5 long). The tractor
-- stands on the ramp (its steer and drive axles on it); the trailer rests on its rear axle on the
-- pad and on the fifth wheel over the drive axle.
local function dockedRig(parent, d)
	local m = WB.model(parent, "TractorTrailer", { Operational = false, Vehicle = "Day cab and 28-ft pup", Fleet = "Junction", Dock = d.n })
	local ps, cs = assetSize("AcademyPup"), assetSize("AcademyDayCab")
	if not (ps and cs) then warn("[Junction] missing the day cab or the pup") return m end
	local couple = ASSETS.AcademyDayCab:GetAttribute("TrailerFrontFromFront") or 11.5
	local along = V(-1, 0, 0)
	local tail = V(HUB.x0 - BUMP, WELL.pad, d.z)
	local cabFront = tail + along * (ps.Z + couple)
	local cab = asset(m, "AcademyDayCab", cabFront - along * (cs.Z / 2), along)
	local pup = asset(m, "AcademyPup", tail + along * (ps.Z / 2), along)
	local bx = pup and pup:FindFirstChild("CargoBox", true)
	if bx then brand(pup, bx.Position + V(0, 0.5, 0), along, 22, 5.0, ps.Z - 1.0, 3.5) end
	-- the axles (measured on the library's models): the pup's 4.5 from its tail, the cab's steer
	-- axle 2.05 from its front, its drive axle 3.75 from its back
	local rearX = tail.X - 4.5
	local driveX, steerX = cabFront.X + cs.Z - 3.75, cabFront.X + 2.05
	local gD = 0
	if cab then
		cab:SetAttribute("Livery", "Junction")
		tilt(cab, driveX, wellY(driveX), d.z, slope(driveX, steerX), wellY(driveX) - WELL.pad)
		gD = tyreGap(cab, driveX - 1.6, driveX + 1.6, d.z)
		lower(cab, driveX, gD, steerX, tyreGap(cab, steerX - 1.6, steerX + 1.6, d.z), d.z)
	end
	local r = 1.65
	if pup then
		tilt(pup, rearX, WELL.pad, d.z, slope(rearX, driveX))
		-- the trailer's front comes down with the fifth wheel
		lower(pup, rearX, tyreGap(pup, rearX - 1.6, rearX + 1.6, d.z), driveX, gD, d.z)
		local w = pup:FindFirstChild("Wheels", true)
		if w then rearX, r = w.Position.X, w.Size.Z / 2 end
	end
	return m, rearX, r
end

-- The 26-ft box truck backed onto a dock.
local function dockedBoxTruck(parent, d)
	local m = WB.model(parent, "BoxTruck", { Operational = false, Vehicle = "26-ft box truck", Fleet = "Junction", Dock = d.n })
	local s = assetSize("AcademyBoxTruck")
	if not s then warn("[Junction] missing the box truck") return m end
	local along = V(-1, 0, 0)
	local tail = V(HUB.x0 - BUMP, WELL.pad, d.z)
	local t = asset(m, "AcademyBoxTruck", tail + along * (s.Z / 2), along)
	if not t then return m end
	local bx = t:FindFirstChild("CargoBox", true)
	if bx then brand(t, bx.Position + V(0, 1.2, 0), along, 18, 4.4, bx.Size.Z - 1.0, 3.6) end
	local rearX, frontX = axles(t)
	rearX, frontX = rearX or tail.X - 4.5, frontX or tail.X - s.Z + 3.2
	tilt(t, rearX, WELL.pad, d.z, slope(rearX, frontX))
	lower(t, rearX, tyreGap(t, rearX - 1.6, rearX + 1.6, d.z), frontX, tyreGap(t, frontX - 1.6, frontX + 1.6, d.z), d.z)
	local w = t:FindFirstChild("RearWheels", true)
	return m, w and w.Position.X or rearX, w and w.Size.Z / 2 or 1.5
end

-- The game's van (anchored, no seats or scripts), its tail at tailZ, its front facing `facing`.
local function van(parent, x, tailZ, facing, n)
	local src = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	src = src and src:FindFirstChild("Van")
	if not src then warn("[Junction] missing the game's van") return nil end
	local v = src:Clone()
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanTouch = false
		elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") or d:IsA("Seat") then
			d:Destroy()
		end
	end
	local at = V(x, Y, tailZ) -- the van's pivot is its tyres' bottom
	v:PivotTo(CFrame.lookAt(at, at + facing))
	local cf, size = v:GetBoundingBox()
	local rear = cf.Position.Z - facing.Z * size.Z / 2
	v:PivotTo(v:GetPivot() + V(0, 0, tailZ - rear))
	v.Name = "Van" .. n
	v:SetAttribute("Livery", "Junction")
	v:SetAttribute("Fleet", "Junction")
	v:SetAttribute("Operational", false)
	v.Parent = parent
	cf, size = v:GetBoundingBox()
	local c = cf.Position
	local col = WB.rect(v, "VanCollider", c.X - size.X / 2 + 0.65, c.Z - size.Z / 2 + 0.3, c.X + size.X / 2 - 0.65, c.Z + size.Z / 2 - 0.3, Y + 0.7, Y + size.Y - 0.3, { transparency = 1, collide = true, shadow = false })
	col.CanQuery = false
	local mid = c + V(0, size.Y * 0.05, -facing.Z * size.Z * 0.12)
	local side = V(1, 0, 0)
	local plate = { { y0 = 0, y1 = 1, colour = rgb(255, 255, 255) }, SIDE_ROWS[1], SIDE_ROWS[2] }
	livery(v, {
		{ mid + side * 12, -side, 7.4, 2.6, plate, 40 },
		{ mid - side * 12, side, 7.4, 2.6, plate, 40 },
		{ mid - V(0, size.Y * 0.32, 0) + side * 12, -side, size.Z * 0.62, 0.9, BAND, 30 },
		{ mid - V(0, size.Y * 0.32, 0) - side * 12, side, size.Z * 0.62, 0.9, BAND, 30 },
	})
	return v
end

-- The cargo bike (new: a red parcel box over the front wheel, the graphite frame), its base centred
-- at `at`, its front towards `facing`. About 7.5 long.
local function cargoBike(parent, at, facing, n)
	local m = WB.model(parent, "CargoBike" .. n, { Asset = "JunctionCargoBike", Fleet = "Junction", Operational = false })
	local f = CFrame.lookAt(at, at + facing)
	local TYRE = { color = rgb(26, 26, 28), shape = CYL, finish = { material = Enum.Material.Rubber } }
	local function wheel(z, d)
		Build.part(m, "Wheel", V(0.25, d, d), f * CFrame.new(0, d / 2, z), TYRE)
		Build.part(m, "Hub", V(0.27, d * 0.35, d * 0.35), f * CFrame.new(0, d / 2, z), { color = rgb(170, 174, 178), shape = CYL, finish = Build.Finish.Metal })
	end
	wheel(-2.6, 1.8) -- the front (under the box)
	wheel(2.7, 2.2) -- the rear
	box(m, "Chassis", f, V(-0.25, 1.5, -3.6), V(0.25, 1.75, 0.6), GRAPHM)
	box(m, "Box", f, V(-1.25, 1.75, -3.7), V(1.25, 5.2, 0.4), REDM)
	box(m, "Lid", f, V(-1.3, 5.2, -3.75), V(1.3, 5.4, 0.45), GRAPHM)
	for _, s in { { V(0, 1.6, 0.6), V(0, 1.1, 2.7) }, { V(0, 1.7, 0.4), V(0, 4.6, 1.5) }, { V(0, 4.4, 1.4), V(0, 1.2, 2.7) }, { V(0, 1.7, 0.4), V(0, 5.6, 0.9) }, { V(0, 1.4, -2.6), V(0, 1.7, -3.4) } } do
		rod(m, "Frame", (f * CFrame.new(s[1])).Position, (f * CFrame.new(s[2])).Position, 0.22, GRAPHM)
	end
	box(m, "Saddle", f, V(-0.3, 4.6, 1.1), V(0.3, 4.85, 2.0), DARK)
	box(m, "Bars", f, V(-0.9, 5.55, 0.8), V(0.9, 5.75, 1.0), GRAPHM)
	box(m, "Kickstand", f, V(-0.6, 0, 2.2), V(0.6, 0.12, 2.6), GRAPHM)
	local c = Build.part(m, "Lettering", V(2.56, 2.4, 3.4), f * CFrame.new(0, 3.5, -1.65), GHOST)
	c.CanQuery = false
	c.CanTouch = false
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		words(c, face, { { "JUNCTION", WHITE_T, 0.06, 0.5, font = BRAND }, { "PARCEL", GREY_T, 0.58, 0.86, font = BRAND } }, 40)
	end
	return m
end

function JN.fleet()
	local m = section("Fleet")
	-- dock 1: the tractor-trailer (inbound freight); dock 3: the box truck (outbound); both chocked
	for _, e in { { DOCKS[1], dockedRig }, { DOCKS[3], dockedBoxTruck } } do
		local d = e[1]
		local v, rearX, r = e[2](m, d)
		-- the chock's 0.8-high face against the tyre, ahead of the rear axle
		if rearX then chock(v, V(rearX - math.sqrt(r * r - (r - 0.8) ^ 2) - 0.75, WELL.pad, d.z + 3.6), V(1, 0, 0)) end
	end
	-- stand A: a van under the canopy, its front north (the lane runs north)
	van(m, (STANDX.x0 + STANDX.x1) / 2, STANDS[1].z1 - 0.1, V(0, 0, -1), 1)
	-- stand C: two cargo bikes nosed out from the wall, either side of the pickup window
	cargoBike(m, V(-221.9, Y, -816.4), V(1, 0, 0), 1)
	cargoBike(m, V(-221.9, Y, -805.6), V(1, 0, 0), 2)
	return m
end

----------------------------------------------------------------------------------------------------
-- The library (new freight and parcel equipment, for later sites): JN.saveLibrary(folder)
----------------------------------------------------------------------------------------------------
-- `About` is short: Roblox refuses attribute text over 50 characters (2026-12-19). The full
-- descriptions are in docs/world/ASSET_LIBRARY.md (the "Freight and parcel equipment" row).
local ABOUT_MAX = 50
local CONVEYOR_ABOUT = "Belt conveyor section, 9 x 2, top 2.6 high"
local LIBRARY = {
	{ "JunctionRollCage", { "Sort", "Lanes", "Lane1", "RollCage" }, "Freight", "Parcel roll cage, 2.4 x 2.4 x 5.4, on castors" },
	{ "JunctionCargoBike", { "Fleet", "CargoBike1" }, "Vehicle", "Junction's cargo bike, 7.5 long. Not rideable" },
	{ "ParcelLockerBank", { "Site", "ParcelLockers" }, "Parcel", "Parcel locker bank, 13 doors, 6.2 x 7.2" },
	{ "WheelChock", { "Docks", "Dock2", "WheelChock" }, "Freight", "Wheel chock with a steel handle, for any dock" },
}

function JN.saveLibrary(lib)
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	local jn = cp and cp:FindFirstChild("JunctionFreight")
	assert(jn and lib, "saveLibrary: build Junction first, and pass the library folder")
	for _, e in LIBRARY do -- checked before anything is saved, so a long text can't stop it halfway
		assert(#e[4] <= ABOUT_MAX, `saveLibrary: {e[1]}'s About is over {ABOUT_MAX} characters`)
	end
	assert(#CONVEYOR_ABOUT <= ABOUT_MAX, "saveLibrary: the conveyor's About is too long")
	local saved = {}
	local function put(src, name, kind, about)
		local old = lib:FindFirstChild(name)
		if old then old:Destroy() end
		local c = src:Clone()
		c.Name = name
		for _, d in { c, table.unpack(c:GetDescendants()) } do
			for _, a in { "Station", "StationNumber", "Area", "Fleet" } do
				if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
			end
		end
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "ServicePoint" then d:Destroy() end
		end
		c:SetAttribute("Source", "JunctionFreight")
		c:SetAttribute("LibraryKind", kind)
		c:SetAttribute("About", about)
		local cf, size = c:GetBoundingBox()
		c.WorldPivot = CFrame.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
		c:PivotTo(CFrame.new())
		c.Parent = lib
		table.insert(saved, name)
	end
	for _, e in LIBRARY do
		local x = jn
		for _, n in e[2] do x = x and x:FindFirstChild(n) end
		if x then put(x, e[1], e[3], e[4]) else warn("[Junction] library: missing " .. table.concat(e[2], ".")) end
	end
	-- a straight 9-stud conveyor section (the belt, rails and legs the sort floor is built from)
	local tmp = Instance.new("Model")
	local sec = belt(tmp, "ParcelConveyorSection", -4.5, -1.0, 4.5, 1.0, "East")
	put(sec, "ParcelConveyorSection", "Parcel", CONVEYOR_ABOUT)
	tmp:Destroy()
	return saved
end

----------------------------------------------------------------------------------------------------
local SECTIONS = {
	Site = JN.site,
	Shell = JN.shell,
	Docks = JN.docks,
	Warehouse = JN.warehouse,
	Sort = JN.sort,
	Office = JN.office,
	Fleet = JN.fleet,
}

function JN.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	m:SetAttribute("Lights", LIGHTS)
	return m, WB.finish(m)
end

JN.HUB, JN.OFFICE, JN.WELL, JN.DOCKS, JN.DESTINATIONS, JN.LANES, JN.RACKS = HUB, OFFICE, WELL, DOCKS, DESTINATIONS, LANES, RACKS
return JN
