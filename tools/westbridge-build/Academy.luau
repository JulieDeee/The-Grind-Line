--!nocheck
-- (Milestone 12.3) The Westbridge Transportation & Logistics Academy: site 36, the strip between
-- Westbridge Loop and the world's west edge (x -698..-594, z -876..-460). Approved 2026-12-16 and
-- 2026-12-17 (docs/world/TRANSPORT_ACADEMY_PLAN.md, pictures 15 to 17;
-- tools/westbridge-plan/academy-layout.luau holds the approved geometry); construction go-ahead
-- 2026-12-17. The design as built is shown with the build for review (as Harvest's, Linen's and the
-- laundry's were):
--   one building on the quiet north end: the academy (two storeys, x -695..-647, z -876..-832) and
--   the training warehouse (x -695..-647, z -832..-780) with two docks on its south face;
--   a modern technical college: graphite metal panels, a glazed two-storey corner over the
--   feature stair, an interstate-green band with white lettering, the entrance canopy and the
--   covered walk from the car park; the warehouse in silver ribbed cladding over a concrete dock
--   wall. Font: Highway Gothic (no other business uses it).
--   Levels: the academy and the van bay behind the ground-level door are at ground level (0.8,
--   step-free from the car park); the warehouse's dock side is dock-high (4.0: 3.8 above the yard's
--   paving, so the yard stays flat for the trucks), with a ramp between the two inside.
--   the car park and gate 1 (cars, on foot, bicycles); gate 2 (trucks and vans) straight across from
--   Commerce Way, its south corner (G) clear to a 12 radius; the court, the inspection and
--   securement bay, the return lane, the skills pad and the fleet shed; the solid fence, hedge and
--   pines on the west edge; the frontage walk inside the east fence.
-- Game safety: no JobType anywhere; the ServicePoints use the new, inert PlaceId "TransportAcademy";
-- stations carry Station, StationNumber and Area for the courses to come (attributes only: no
-- mechanics, pay or XP). The fleet is static props: Operational = false, anchored, no seats or
-- scripts. Generated props: ServerStorage.GrindLineAssets AcademyDayCab, AcademyPup,
-- AcademyBoxTruck, AcademyCone (Studio's mesh generation, 2026-12-17); the vans are the game's van.
-- Grind Line Test ONLY; see README.md:
--   Site       the greybox district line set aside beside the site, paving, walks, gates, fences,
--              the car park and its markings, bike racks, lamps, planting.
--   Shell      floors, walls, glazing, the roof and parapet, the band and lettering, the entrance,
--              the covered walk, the stair and lift.
--   Docks      two docks (shelters, bumpers, levelers, doors, numbers, signals, the canopy), the
--              ground-level door, the staff door.
--   Warehouse  the dock floor and the van bay, the ramp, guardrails, racks, staging lanes, the
--              forklift bay, the practice lane, forklifts, lights, service points.
--   Academy    the rooms: the lobby and enrollment counter; one open room on each floor (Julie,
--              2026-12-30): the classroom downstairs, which doubles as the briefing room, and the
--              break room upstairs; restrooms, instructors' offices; furniture, service points.
--              AC.ROOM_FLOOR is Julie's choice.
--   Yard       markings, the inspection and securement canopy, the flatbed deck and gear rack, the
--              skills pad's lanes and cones, the fleet shed, yard lights, signs, gate 2's gate.
--   Fleet      two vans, two box trucks, two day cabs with 28-ft pups, with the academy's livery.
--   Streets    Commerce Park's approved corners (A 15, B 15, C 20 with the accessible stall moved,
--              site 10's corner 20) and the Service Road's northbound stop line 4 back. Run it after
--              CommercePark Roads, Walks and Parking and after Produce Site and CopperSpoon Site, and
--              again whenever any of those is rebuilt.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit) -- the shared Commerce Park kit

local AC = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light
local CYL = Enum.PartType.Cylinder

-- plan (world studs; north is -Z): academy-layout.luau
local SITE = { x0 = -698, x1 = -594, z0 = -876, z1 = -460 }
local FENCE_X = -598 -- the east fence; the frontage walk is x -598..-594
local WALK = { x0 = -598, x1 = -594 }
local B = { x0 = -695, x1 = -647, z0 = -876, z1 = -780 } -- the building
local IN = { x0 = -694, x1 = -648, z0 = -875, z1 = -781 } -- inside its outer walls
local SPLIT = -832 -- the academy (north) | the training warehouse (south)
local DOCKS = { -686, -672 } -- door centres (x), 9 wide
local GDOOR = { -660.5, -651.5 } -- the ground-level door (x), 9 wide
local LOT = { x0 = -641, x1 = -598, z0 = -876, z1 = -790 }
local CWALK = { x0 = -647, x1 = -641 } -- the covered walk along the building
local GATE1 = { z0 = -832, z1 = -818 }
local GATE2 = { z0 = -784, z1 = -756 }
local GRAD = 12 -- corner G: gate 2's south corner, clear to a 12 radius
local LOT_FENCE = -790
local RETURN = { x0 = -661, x1 = -646, z0 = -734, z1 = -512 }
local INSPECT = { x0 = -645, x1 = -625, z0 = -668, z1 = -608 }
local SECURE = { x0 = -623, x1 = -599, z0 = -668, z1 = -608 }
local DECK = { x0 = -616, x1 = -606.5, z0 = -661, z1 = -628 }
local PAD = { x0 = -695, x1 = -661, z0 = -734, z1 = -562 }
local LANES = { { -691, -677, "ALLEY" }, { -677, -663, "OFFSET" } }
local LANE_Z = { -700, -566 }
local SHED = { x0 = -695, x1 = -599, z0 = -512, z1 = -460 }
local BAYS = { -- 16 wide each (academy-layout.luau)
	{ key = "van", x0 = -695, x1 = -679, label = "VAN 1" },
	{ key = "pup", x0 = -679, x1 = -663, label = "TRACTOR-TRAILER 1" },
	{ key = "pup", x0 = -663, x1 = -647, label = "TRACTOR-TRAILER 2" },
	{ key = "box", x0 = -647, x1 = -631, label = "BOX TRUCK 1" },
	{ key = "box", x0 = -631, x1 = -615, label = "BOX TRUCK 2" },
	{ key = "van", x0 = -615, x1 = -599, label = "VAN 2" },
}
-- inside the warehouse
local RAMP = { x0 = -667, x1 = -661, z0 = IN.z0 + 43.5, z1 = -805 } -- z -831.5..-805, down to the north
local VANBAY = { x0 = -661, x1 = IN.x1 } -- at ground level, z -831.5..-781
local RACKZ = { -830, -812 } -- the racks (along Z), two bays of 9
-- the two rack runs (x), 4 deep, facing a 15.5-wide aisle (beam face to beam face), and their load
-- levels above the dock floor: every stored load 0.5 or more under the beam above (the provisional
-- warehouse standard, 2026-12-17; the aisle was 12.9 and the levels 0, 5.6, 11.2)
local RACKX = { { IN.x0, IN.x0 + 4 }, { -674.4, -670.4 } }
local LEVELS = { 0, 6.1, 12.2 }
-- the forklift bay between the dock doors, between the staging lanes, the charger on the wall
local BAY = { x0 = -681.5, x1 = -676.5, z0 = -794, z1 = IN.z1 }
local STAGE = { -794, -781 } -- the staging lanes, 9 x 13 in front of each dock door

-- levels
local Y, WALKY = 0.2, 0.8 -- paving; walks
local FLOOR, DOCKF = 0.8, 4.0 -- ground floor; the dock-high floor (3.8 above the paving)
local FF = 15.8 -- the first floor's top (its slab 15.0..15.8)
local ROOF = 30.8 -- the roof's top (its slab 30.0..30.8)
local PARAPET = 32.6
local BAND = { 26.6, PARAPET } -- the green band
local WIN0 = { 4.2, 12.2 } -- ground-floor windows
local WIN1 = { 18.6, 25.6 } -- first-floor windows
local LIGHTS = 0 -- lights added (the budget: see the plan's section 12)

local BRAND = Font.fromEnum(Enum.Font.Highway) -- Highway Gothic
local WHITE_T = rgb(255, 255, 255)
local GREEN_T = rgb(0, 104, 74)
local INK_T = rgb(40, 44, 48)
local AMBER_T = rgb(255, 196, 40)

-- looks
local GRAPHITE = { color = rgb(62, 66, 72), finish = Build.Finish.Metal } -- the academy's panels
local GRAPHITED = { color = rgb(42, 45, 50), finish = Build.Finish.Metal } -- frames, reveals, coping
local SILVER = { color = rgb(204, 208, 212), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } } -- the warehouse
local PLINTH = { color = rgb(176, 174, 168), finish = Build.Finish.Concrete } -- the concrete dock wall
local GREEN = { color = rgb(0, 104, 74), finish = Build.Finish.Metal }
local GLASS = { color = rgb(150, 178, 192), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.15 }
local LEAF = { color = rgb(150, 178, 192), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local MEMBRANE = { color = rgb(150, 152, 156), finish = { material = Enum.Material.SmoothPlastic } } -- the roof
local YARDC = { color = rgb(150, 154, 160), finish = { material = Enum.Material.Concrete } } -- the yard (Commerce Park's apron grey)
local LINING = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster }
local CEILING = { color = rgb(238, 238, 234), finish = Build.Finish.Plaster }
local TERRAZZO = { color = rgb(190, 188, 182), finish = { material = Enum.Material.Slate }, reflectance = 0.04 }
local CARPET = { color = rgb(74, 84, 94), finish = { material = Enum.Material.Fabric } }
local VINYL = { color = rgb(204, 206, 206), finish = { material = Enum.Material.SmoothPlastic } }
-- (2026-12-30) the two open rooms' floors: mid-light, so the broom's dark dust (70, 66, 62) and the gold
-- marks both show (the dark carpet read almost black). The offices keep the carpet.
local ROOM_FLOORS = {
	wood = { name = "Oak", look = { color = rgb(212, 176, 132), finish = Build.Finish.Hardwood } }, -- (the planks darken it: in the game it reads as the approved picture's oak)
	vinyl = { name = "Vinyl", look = { color = rgb(152, 159, 163), finish = { material = Enum.Material.SmoothPlastic } } },
}
AC.ROOM_FLOOR = "wood" -- or "vinyl"
local TILE = { color = rgb(226, 228, 228), finish = { material = Enum.Material.SmoothPlastic } }
local FLOORW = { color = rgb(128, 134, 142), finish = { material = Enum.Material.Concrete }, reflectance = 0.03 }
local OAK = { color = rgb(196, 160, 116), finish = Build.Finish.Wood }
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal }
local DARK = { color = rgb(40, 42, 46), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SHELTER = { color = RUBBER.color, finish = RUBBER.finish, collide = false }
local SAFETY = { color = rgb(234, 188, 34), finish = Build.Finish.Metal }
local JOINT = { color = rgb(198, 202, 200), finish = Build.Finish.Metal, shadow = false }
local TINT = { color = rgb(70, 92, 104), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.25 }
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local MESH = { color = rgb(34, 38, 42), finish = Build.Finish.Metal, transparency = 0.7 } -- the welded-mesh fence
local POST = { color = rgb(34, 38, 42), finish = Build.Finish.Metal }
local BOARDS = { color = rgb(104, 88, 70), finish = { material = Enum.Material.WoodPlanks } } -- the solid fence
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 248, 232), finish = { material = Enum.Material.Neon }, shadow = false }
local AMBER = { color = rgb(255, 170, 40), finish = { material = Enum.Material.Neon }, shadow = false }
local PAINT = L.paint
local YPAINT = L.yellow
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local GREEN_WALK = { color = rgb(40, 158, 88), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false } -- (brighter, 2026-12-17)
local CARTON = { color = rgb(196, 160, 112), finish = { material = Enum.Material.Cardboard } }
local CARTON2 = { color = rgb(176, 138, 92), finish = { material = Enum.Material.Cardboard } }
local WRAPPED = { color = rgb(236, 240, 242), finish = { material = Enum.Material.Plastic }, transparency = 0.25 }
local PALLET = { color = rgb(176, 138, 92), finish = Build.Finish.Wood }
local function deco(c, mat) return { color = c, finish = { material = mat or Enum.Material.SmoothPlastic }, collide = false, shadow = false } end

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("TransportAcademy") or Build.model(cp, "TransportAcademy", {
		Business = "Westbridge Transportation & Logistics Academy",
		Site = 36,
		SiteName = "Transportation & Logistics Academy",
		Courses = "Forklift, Class B, Class A, cargo van", -- (attribute text: 50 characters at most)
		PlannedJobType = "TransportAcademy", -- inert until a later milestone (never JobType)
		PlannedAddress = "Westbridge Loop, opposite Commerce Way",
		Ownable = false, -- a college, not a business to own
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

-- A generated prop from ServerStorage.GrindLineAssets, its base centred at `at`, its front facing
-- `facing`. mode: "solid", "soft" (walk-through) or "tiny" (walk-through, no shadow). `fit`: scale it
-- so its widest side is that many studs.
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
local function prop(parent, kind, at, facing, scale, mode, fit)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	if not src then
		warn("[Academy] missing asset " .. kind)
		return nil
	end
	local m = src:Clone()
	if m:IsA("BasePart") then -- a lone MeshPart: wrap it
		local w = Instance.new("Model")
		w.Name = kind
		m.Parent = w
		w.PrimaryPart = m
		m = w
	end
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

-- Lettering on a part's face: rows { text, colour, top, bottom (fractions), x0 =, x1 =, align = }.
local function words(part, face, rows, pps)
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
		l.FontFace = r.font or BRAND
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

-- A board with one line of lettering on the given faces ("S", "N", "E", "W").
local function board(parent, name, x0, z0, x1, z1, y0, y1, look, faces, text, colour, pps)
	local b = R(parent, name, x0, z0, x1, z1, y0, y1, look)
	for _, f in faces do words(b, FACE[f], { { text, colour, 0.1, 0.9 } }, pps) end
	return b
end

-- The academy's mark: a green rounded badge with a white road running into the distance (two kerb
-- lines and a dashed centre line), mounted on a face looking along `n`, centred at `at`, `s` across.
local function logo(parent, at, n, s)
	local m = WB.model(parent, "Logo")
	local up = V(0, 1, 0)
	local right = up:Cross(n)
	local cf = CFrame.fromMatrix(at, right, up, n)
	local function piece(name, a0, a1, h0, h1, d0, d1, look)
		box(m, name, cf, V(a0 * s, h0 * s, d0), V(a1 * s, h1 * s, d1), look)
	end
	piece("Badge", -0.5, 0.5, -0.5, 0.5, 0, 0.2, GREEN)
	piece("BadgeEdge", -0.46, 0.46, -0.46, 0.46, 0.2, 0.24, { color = rgb(255, 255, 255) })
	piece("BadgeFace", -0.42, 0.42, -0.42, 0.42, 0.24, 0.28, GREEN)
	-- the road: two white edges leaning in towards the horizon, the dashes shrinking with distance
	local function edge(x0, x1)
		local a, b = cf * V(x0 * s, -0.36 * s, 0.3), cf * V(x1 * s, 0.22 * s, 0.3)
		local vy = (b - a).Unit
		Build.part(m, "RoadEdge", V(0.07 * s, (b - a).Magnitude, 0.05), CFrame.fromMatrix((a + b) / 2, vy:Cross(n), vy, n), { color = rgb(255, 255, 255), shadow = false })
	end
	edge(-0.3, -0.05)
	edge(0.3, 0.05)
	for _, d in { { -0.34, -0.22, 0.05 }, { -0.16, -0.07, 0.04 }, { -0.02, 0.05, 0.03 }, { 0.1, 0.15, 0.02 } } do
		piece("Dash", -d[3] / 2, d[3] / 2, d[1], d[2], 0.28, 0.32, { color = AMBER_T })
	end
	piece("Horizon", -0.42, 0.42, 0.22, 0.25, 0.28, 0.31, { color = rgb(255, 255, 255) })
	return m
end

-- A sloped slab under the line from (za, ya) to (zb, yb), x0..x1 wide, `thick` thick.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- Glazing in a wall opening: the pane set back, a graphite frame, mullions; door = frame only.
local function glazing(parent, f, a0, a1, y0, y1, bars, door)
	if not door then onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, GLASS) end
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, GRAPHITED)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, GRAPHITED)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, GRAPHITED)
	if not door then
		onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, GRAPHITED)
		onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.3, y0, -0.7, 0.3, GRAPHITED)
		for k = 1, bars or 0 do
			local a = a0 + k * (a1 - a0) / (bars + 1)
			onFace(parent, f, "Mullion", a - 0.12, a + 0.12, y0, y1, -0.7, -0.3, GRAPHITED)
		end
	end
end

-- A light (no shadows); counted against the budget.
local function lamp(part, face, brightness, range)
	LIGHTS += 1
	return light(part, face, brightness, range, rgb(255, 244, 226))
end

-- (gameplay-ready) a workstation names itself for the courses to come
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
	p:SetAttribute("PlaceId", "TransportAcademy")
	p:SetAttribute("Service", service)
	return p
end

-- A painted strip on the paving from a to b (y ignored).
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
local function arrow(parent, at, dir, look, y)
	y = y or Y
	local m = WB.model(parent, "Arrow")
	dir = V(dir.X, 0, dir.Z).Unit
	local p = V(at.X, 0, at.Z)
	paint(m, p, p + dir * 5, 0.8, look, y)
	local side = V(-dir.Z, 0, dir.X)
	local up = V(0, y + 0.02, 0)
	WB.triangle(m, "Head", p + dir * 7.5 + up, p + dir * 5 + side * 1.6 + up, p + dir * 5 - side * 1.6 + up, 0.03, look or PAINT)
	return m
end

-- Painted words on the paving (a flat transparent plate with lettering on its top), reading towards
-- `up` (horizontal). w x h studs. (On a Top face the lettering's top is the part's -X and its lines
-- run along the part's -Z, as seen in Studio: so the plate's X is turned against `up` and its length,
-- w, lies along its Z, pointing to the right of a driver heading `up`.)
local function floorWords(parent, at, up, w, h, text, colour, y)
	local p0 = V(at.X, (y or Y) + 0.04, at.Z)
	local cf = CFrame.lookAt(p0, p0 + V(-up.Z, 0, up.X))
	local p = Build.part(parent, "FloorWords", V(h, 0.02, w), cf, { transparency = 1, collide = false, shadow = false })
	p.CanQuery = false
	words(p, Enum.NormalId.Top, { { text, colour or rgb(236, 236, 230), 0, 1, x0 = 0, x1 = 1 } }, 30)
	return p
end

-- Several floor words that read the same way (`up`) on one plate with one lettering panel: each word
-- keeps its place and size, and one panel draws them all (fewer draw calls, the same look; 2026-12-17).
-- items: { at =, w =, h =, text =, colour = }.
local function floorWordsSet(parent, up, items, y)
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
	local p = Build.part(parent, "FloorWords", V(H, 0.02, W), CFrame.lookAt(p0, p0 + right), { transparency = 1, collide = false, shadow = false })
	p.CanQuery = false
	local rows = {}
	for _, it in items do
		local r, u = it.at:Dot(right) - rc, it.at:Dot(up) - uc
		table.insert(rows, { it.text, it.colour or rgb(236, 236, 230), 0.5 - (u + it.h / 2) / H, 0.5 - (u - it.h / 2) / H, x0 = 0.5 + (r - it.w / 2) / W, x1 = 0.5 + (r + it.w / 2) / W })
	end
	words(p, Enum.NormalId.Top, rows, 30)
	return p
end

-- The white wheelchair symbol in an accessible stall (Commerce Park's), its top towards `up`.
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
	-- tall end faces `dir`
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

-- A welded-mesh security fence along Z (alongZ) or X on the line t, from a0 to a1: black posts about
-- every 8, the see-through mesh, a top and a bottom rail.
local function meshFence(parent, alongZ, t, a0, a1, h)
	local m = WB.model(parent, "MeshFence")
	h = h or 7
	local function r(name, b0, b1, c0, c1, y0, y1, look)
		if alongZ then return WB.rect(m, name, c0, b0, c1, b1, y0, y1, look) end
		return WB.rect(m, name, b0, c0, b1, c1, y0, y1, look)
	end
	local n = math.max(1, math.ceil((a1 - a0) / 8))
	for i = 0, n do
		local a = a0 + i * (a1 - a0) / n
		r("Post", a - 0.2, a + 0.2, t - 0.2, t + 0.2, 0, h + 0.2, POST)
	end
	r("Mesh", a0, a1, t - 0.05, t + 0.05, 0.3, h, MESH)
	r("Rail", a0, a1, t - 0.1, t + 0.1, h - 0.2, h, POST)
	r("Rail", a0, a1, t - 0.1, t + 0.1, 0.3, 0.5, POST)
	return m
end

-- A gate pillar (precast concrete, a graphite cap) with a green name plate facing east.
local function pillar(parent, z, text)
	local m = WB.model(parent, "GatePillar")
	R(m, "Pillar", FENCE_X - 0.7, z - 0.7, FENCE_X + 0.7, z + 0.7, 0, 8.4, PLINTH)
	R(m, "Cap", FENCE_X - 0.85, z - 0.85, FENCE_X + 0.85, z + 0.85, 8.4, 8.8, GRAPHITED)
	if text then
		local p = R(m, "NamePlate", FENCE_X + 0.7, z - 0.6, FENCE_X + 0.8, z + 0.6, 3.4, 7.4, GREEN)
		words(p, FACE.E, { { text, WHITE_T, 0.06, 0.94 } }, 50)
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function AC.site()
	local m = section("Site")
	-- the greybox's district line at x -600 moves out to the world's edge (approved): its stretch
	-- beside and south of the academy is set aside; the piece north of the Linear Park stays
	local gb = workspace:FindFirstChild("WestbridgeGreybox")
	local districts = gb and gb:FindFirstChild("Districts")
	if districts then
		for _, p in districts:GetChildren() do
			if p.Name == "Boundary" and p:IsA("BasePart") and math.abs(p.Position.X + 600) < 1 and p.Size.Z > 500 then
				local z0 = p.Position.Z - p.Size.Z / 2
				local keep = p:Clone()
				keep.Size = V(p.Size.X, p.Size.Y, -880 - z0)
				keep.CFrame = CFrame.new(p.Position.X, p.Position.Y, (z0 - 880) / 2)
				keep:SetAttribute("CutFor", "TransportAcademy")
				keep.Parent = p.Parent
				WB.setAside(p, "TransportAcademy")
			end
		end
	end

	-- paving: concrete for the yard, asphalt for the car park and the skills pad
	local pv = WB.model(m, "Paving")
	R(pv, "Court", B.x0, B.z1, FENCE_X, PAD.z0, 0, Y, YARDC)
	R(pv, "Court", CWALK.x0, LOT_FENCE, FENCE_X, B.z1, 0, Y, YARDC)
	R(pv, "Yard", PAD.x1, PAD.z0, FENCE_X, SHED.z0, 0, Y, YARDC)
	R(pv, "Yard", B.x0, PAD.z1, PAD.x1, SHED.z0, 0, Y, YARDC)
	R(pv, "ShedFloor", B.x0, SHED.z0, FENCE_X, SITE.z1, 0, Y, YARDC)
	R(pv, "SkillsPad", PAD.x0, PAD.z0, PAD.x1, PAD.z1, 0, Y, L.asphalt)
	R(pv, "CarPark", LOT.x0, LOT.z0, LOT.x1, LOT.z1, 0, Y, L.asphalt)
	R(pv, "Gate1", FENCE_X, GATE1.z0, WALK.x1, GATE1.z1, 0, Y, L.asphalt)
	-- gate 2's apron runs on to the end of corner G's 12 radius: flush, so the whole curve is clear
	R(pv, "Gate2", FENCE_X, GATE2.z0, WALK.x1, GATE2.z1 + GRAD, 0, Y, YARDC)
	-- saw-cut joints in the concrete, about every 24
	local jt = WB.model(pv, "Joints")
	local J = { color = rgb(118, 122, 128), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	for z = -758, SHED.z0 - 1, 24 do
		if z < PAD.z0 or z > PAD.z1 then
			WB.rect(jt, "Joint", B.x0, z - 0.08, FENCE_X, z + 0.08, Y, Y + 0.012, J)
		else
			WB.rect(jt, "Joint", PAD.x1, z - 0.08, FENCE_X, z + 0.08, Y, Y + 0.012, J)
		end
	end
	for _, x in { -671, -623 } do
		WB.rect(jt, "Joint", x - 0.08, B.z1, x + 0.08, PAD.z0, Y, Y + 0.012, J)
	end
	WB.rect(jt, "Joint", -623.08, PAD.z0, -622.92, INSPECT.z0, Y, Y + 0.012, J)
	WB.noGrass(pv, SITE.x0, SITE.z0, SITE.x1, SITE.z1)

	-- the frontage walk inside the east fence (the Loop has no sidewalk on this side), with curb ramps
	-- either side of each gate; the covered walk along the building
	local wk = WB.model(m, "Walks")
	local g2s = GATE2.z1 + GRAD -- the walk resumes past corner G
	R(wk, "FrontageWalk", WALK.x0, SITE.z0, WALK.x1, GATE1.z0 - 2.5, 0, WALKY, L.walk)
	local LX = { z0 = -791, z1 = -786 } -- the crossing over the Loop's north leg (Streets; 2026-12-17)
	R(wk, "FrontageWalk", WALK.x0, GATE1.z1 + 2.5, WALK.x1, LX.z0 - 2.5, 0, WALKY, L.walk)
	R(wk, "FrontageWalk", WALK.x0, g2s + 2.5, WALK.x1, SITE.z1, 0, WALKY, L.walk)
	local TACTILE = { color = rgb(214, 176, 62), finish = { material = Enum.Material.DiamondPlate }, collide = false }
	-- (north of gate 2 the walk ramps down before the Loop's crossing and stays level with the road to
	-- the gate, so the crossing lands on it)
	for _, r in { { GATE1.z0 - 2.5, GATE1.z0, "N" }, { GATE1.z1, GATE1.z1 + 2.5, "S" }, { LX.z0 - 2.5, LX.z0, "N", true }, { g2s, g2s + 2.5, "S" } } do
		R(wk, "RampBase", WALK.x0, r[1], WALK.x1, r[2], 0, Y, L.walk)
		ramp(wk, "CurbRamp", WALK.x0, r[1], WALK.x1, r[2], Y, WALKY, r[3], L.walk)
		-- the tactile warning strip at the ramp's foot (the gate side)
		local zf = r[3] == "N" and r[2] or r[1]
		if not r[4] then R(wk, "Tactile", WALK.x0 + 0.3, zf, WALK.x1 - 0.3, zf + (r[3] == "N" and -0.8 or 0.8), Y, Y + 0.26, TACTILE) end
	end
	R(wk, "Landing", WALK.x0, LX.z0, WALK.x1, GATE2.z0, 0, Y, L.walk)
	R(wk, "Tactile", WALK.x1 - 0.8, LX.z0 + 0.3, WALK.x1, LX.z1 - 0.3, Y, Y + 0.26, TACTILE) -- at the Loop's crossing
	R(wk, "Tactile", WALK.x0 + 0.3, GATE2.z0 - 0.8, WALK.x1 - 0.3, GATE2.z0, Y, Y + 0.26, TACTILE) -- at the gate
	-- the walk across each gate mouth is marked
	WB.crosswalk(wk, V((WALK.x0 + WALK.x1) / 2, 0, GATE1.z0), V((WALK.x0 + WALK.x1) / 2, 0, GATE1.z1), 3.4, Y)
	WB.crosswalk(wk, V((WALK.x0 + WALK.x1) / 2, 0, GATE2.z0), V((WALK.x0 + WALK.x1) / 2, 0, g2s), 3.4, Y)
	-- the covered walk along the building, with the accessible stalls' curb ramp let into it (into
	-- their shared access aisle)
	local cwk = WB.model(wk, "CoveredWalk")
	R(cwk, "Walk", CWALK.x0, LOT.z0, CWALK.x1, LOT_FENCE, 0, WALKY, L.walk)
	K.cutOut(cwk, CWALK.x1 - 3, -866, CWALK.x1, -861, "AccessibleRamp")
	R(cwk, "RampBase", CWALK.x1 - 3, -866, CWALK.x1, -861, 0, Y, L.walk)
	local cr = ramp(cwk, "CurbRamp", CWALK.x1 - 3, -866, CWALK.x1, -861, Y, WALKY, "W", L.walk)
	cr:SetAttribute("Accessible", true)
	WB.noGrass(wk, WALK.x0, SITE.z0, WALK.x1, SITE.z1)

	-- the car park: two rows nosing in either side of a 13-wide two-way aisle; the two accessible
	-- stalls nearest the entrance, sharing a hatched access aisle with the ramp onto the covered walk
	local cp = WB.model(m, "CarPark")
	local WROW, EROW = { -641, -626 }, { -613, -598 }
	local west = { -875, -866, -861, -852, -843, -834, -825, -816, -807, -798 } -- stall lines (z)
	local east = { -867, -858, -849, -840, -818, -809, -800, -791 } -- four north of gate 1, three south
	for _, z in west do paint(cp, V(WROW[1], 0, z), V(WROW[2], 0, z), 0.4) end
	for _, z in east do paint(cp, V(EROW[1], 0, z), V(EROW[2], 0, z), 0.4) end
	-- accessible stalls (blue, the symbol, a sign at the head) and the hatched aisle between them
	for _, s in { { -875, -866 }, { -861, -852 } } do
		WB.rect(cp, "AccessibleStall", WROW[1] + 0.3, s[1] + 0.25, WROW[2] - 0.3, s[2] - 0.25, Y, Y + 0.025, BLUE)
		wheelchairSymbol(cp, (WROW[1] + WROW[2]) / 2 + 2, (s[1] + s[2]) / 2, V(-1, 0, 0))
		local sp = WB.model(cp, "AccessibleSign")
		local zc = (s[1] + s[2]) / 2
		-- (Julie's playtest 2026-12-20, section 5) the post stops 0.1 under the sign's top, behind it
		R(sp, "Post", CWALK.x1 - 1.2, zc - 0.12, CWALK.x1 - 0.96, zc + 0.12, WALKY, WALKY + 6.7, METAL)
		local sb = R(sp, "Sign", CWALK.x1 - 0.96, zc - 0.9, CWALK.x1 - 0.86, zc + 0.9, WALKY + 4.4, WALKY + 6.8, { color = rgb(40, 92, 168) })
		words(sb, FACE.E, { { "♿", WHITE_T, 0.04, 0.5, font = Font.new("rbxasset://fonts/families/GothamSSm.json") }, { "RESERVED PARKING", WHITE_T, 0.56, 0.94 } }, 50)
	end
	for k = 0, 4 do
		local z = -865.2 + k * 1.1
		paint(cp, V(WROW[1] + 0.5, 0, z - 0.6), V(WROW[2] - 0.5, 0, z + 0.6), 0.25)
	end
	outline(cp, WROW[1] + 0.2, -866, WROW[2], -861, 0.3)
	-- the walk from the accessible aisle across the car park (zebra over the aisle)
	WB.crosswalk(cp, V(WROW[2], 0, -863.5), V(EROW[1], 0, -863.5), 5, Y)
	-- arrows in and out at gate 1
	arrow(cp, V(-603, 0, -828.5), V(-1, 0, 0))
	arrow(cp, V(-617, 0, -821.5), V(1, 0, 0))
	floorWords(cp, V(-619.5, 0, -870), V(0, 0, -1), 9, 2.6, "ACADEMY PARKING", nil)
	-- the bike pad beside gate 1: hoops and two bicycles
	WB.rect(cp, "BikePad", EROW[1], -838.5, EROW[2], -833.5, Y, Y + 0.03, { color = rgb(160, 164, 170), finish = { material = Enum.Material.Concrete }, collide = false })
	for i = 0, 3 do K.bikeHoop(cp, V(-611 + i * 3.2, Y, -836)) end
	K.bike(cp, "Bicycle", V(-610.2, Y, -836), true)
	K.bike(cp, "BikeSport", V(-604, Y, -836), true)

	-- fences: the welded-mesh fence on the east line (with gates 1 and 2 open) and between the car
	-- park and the court; the solid timber fence on the world's edge; the mesh fence on the north
	-- edge of the car park
	local fn = WB.model(m, "Fences")
	-- where corner G's curve (centre x -606, z GATE2.z1 + GRAD) meets the fence line (about z -752.9)
	local gdx = FENCE_X - (WALK.x1 - GRAD) -- 8
	local corner = GATE2.z1 + GRAD - math.sqrt(GRAD * GRAD - gdx * gdx) + 0.1
	meshFence(fn, true, FENCE_X, SITE.z0, GATE1.z0 - 0.7)
	meshFence(fn, true, FENCE_X, GATE1.z1 + 0.7, GATE2.z0 - 0.7)
	meshFence(fn, true, FENCE_X, corner, SHED.z0)
	meshFence(fn, false, LOT_FENCE, CWALK.x0, FENCE_X - 0.2)
	meshFence(fn, false, SITE.z0, CWALK.x0, FENCE_X - 0.2)
	pillar(fn, GATE1.z0 - 0.7, "ACADEMY · VISITORS · STUDENTS")
	pillar(fn, GATE1.z1 + 0.7, nil)
	pillar(fn, GATE2.z0 - 0.7, "TRAINING VEHICLES · DELIVERIES")
	pillar(fn, corner - 0.7, nil)
	-- the solid fence on the world's edge (hides the edge), and its short return along the north
	local sf = WB.model(fn, "SolidFence")
	R(sf, "Boards", SITE.x0 - 0.15, SITE.z0, SITE.x0 + 0.15, SITE.z1, 0, 10, BOARDS)
	R(sf, "Boards", SITE.x0, SITE.z0 - 0.15, B.x0, SITE.z0 + 0.15, 0, 10, BOARDS)
	R(sf, "Cap", SITE.x0 - 0.3, SITE.z0, SITE.x0 + 0.3, SITE.z1, 10, 10.3, DARK)
	for z = SITE.z0, SITE.z1 + 0.01, 8 do
		R(sf, "Post", SITE.x0 + 0.15, z - 0.3, SITE.x0 + 0.6, z + 0.3, 0, 10, DARK)
	end
	-- the shed's back wall closes the south end; a post closes the gap to the fence line
	R(fn, "Post", SHED.x1, SITE.z1 - 0.4, FENCE_X + 0.2, SITE.z1, 0, 7.2, POST)

	-- lamps along the frontage walk (the Loop's west side had none)
	local lp = WB.model(m, "Lamps")
	for _, z in { -856, -800, -724, -648, -572, -496 } do
		WB.lamp(lp, V(WALK.x0 + 0.9, WALKY, z))
	end

	-- planting: a hedge along the building and pines along the yard on the west edge, a hedge north of
	-- the car park and along Gateway Drive
	local pl = WB.model(m, "Planting")
	R(pl, "Mulch", SITE.x0 + 0.3, SITE.z0, B.x0, SITE.z1, 0, 0.3, L.mulch)
	WB.hedge(pl, V(-696.5, 0, SITE.z0 + 1.5), V(-696.5, 0, B.z1 - 1), 3601)
	-- the 24 pines end north of the fleet shed: the strip beside its end wall is 3 wide, too narrow
	-- for a pine's crown (it went through the wall), so a boxwood hedge carries the planting on
	local r = Random.new(3602)
	local zA, zB = B.z1 + 5, SHED.z0 - 8
	for k = 1, 24 do
		local z = zA + (zB - zA) * (k - 1) / 23
		WB.tree(pl, k % 3 == 0 and "StorePine2" or "StorePine", -696.5, z + r:NextNumber(-1, 1), r:NextNumber(0.74, 0.86), 3610 + k, 0.3)
	end
	for z = SHED.z0 - 1, SHED.z1 - 1.5, 2.1 do
		Scene.place(pl, "Boxwood", CFrame.new(-696.4, 0.3, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.85, 0.95))
	end
	WB.hedge(pl, V(CWALK.x0, 0, SITE.z0 - 2), V(FENCE_X, 0, SITE.z0 - 2), 3603)
	WB.hedge(pl, V(B.x0, 0, SITE.z1 + 2), V(FENCE_X, 0, SITE.z1 + 2), 3604)
	WB.noGrass(pl, CWALK.x0 - 1, SITE.z0 - 4, FENCE_X, SITE.z0)
	WB.noGrass(pl, B.x0, SITE.z1, FENCE_X, SITE.z1 + 4)
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell: floors, walls, glazing, the roof, the band, the entrance, the covered walk, the stair, lift
----------------------------------------------------------------------------------------------------
local FN = { runsX = true, t = B.z0, out = -1 } -- north: the Linear Park
local FS = { runsX = true, t = B.z1, out = 1 } -- south: the docks
local FW = { runsX = false, t = B.x0, out = -1 } -- west: the world's edge
local FE = { runsX = false, t = B.x1, out = 1 } -- east: the car park
local ENTRY = { -858, -852 } -- the entrance doors (z), east face
local CORNER = 10 -- the glazed corner (north-east), each way
-- openings { a0, a1, y0, y1, bars }
local WIN = {
	N = { { -692, -683, WIN0[1], WIN0[2], 2 }, { -680, -671, WIN0[1], WIN0[2], 2 }, { -668, -659, WIN0[1], WIN0[2], 2 },
		{ -692, -683, WIN1[1], WIN1[2], 2 }, { -680, -671, WIN1[1], WIN1[2], 2 }, { -668, -659, WIN1[1], WIN1[2], 2 } },
	EA = { { -862, -848, FLOOR, 12.2, 0 }, { -845, -835, WIN0[1], WIN0[2], 2 }, { -864, -850, WIN1[1], WIN1[2], 3 }, { -846, -835, WIN1[1], WIN1[2], 2 } },
	W = { { -872, -863, WIN0[1], WIN0[2], 2 }, { -858, -849, WIN0[1], WIN0[2], 2 }, { -846, -837, WIN0[1], WIN0[2], 2 },
		{ -872, -863, WIN1[1], WIN1[2], 2 }, { -858, -849, WIN1[1], WIN1[2], 2 }, { -846, -837, WIN1[1], WIN1[2], 2 } },
	EW = { { -828, -812, 22.6, 25.6, 3 }, { -806, -790, 22.6, 25.6, 3 } }, -- the warehouse's high windows (east)
}
local STAFFDOOR = { -801, -797.5, 8.8 } -- (z) on the warehouse's east face, into the van bay
local function holesOf(list)
	local h = {}
	for _, w in list do table.insert(h, { w[1], w[2], w[3], w[4] }) end
	return h
end

-- A curtain wall in an opening: glass, mullions every `bay`, transoms at the given heights.
local function curtain(parent, f, a0, a1, y0, y1, bay, transoms)
	onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, GLASS)
	local n = math.max(1, math.floor((a1 - a0) / bay + 0.5))
	for k = 0, n do
		local a = a0 + k * (a1 - a0) / n
		onFace(parent, f, "Mullion", math.max(a0, a - 0.15), math.min(a1, a + 0.15), y0, y1, -0.7, 0.15, GRAPHITED)
	end
	for _, y in transoms do onFace(parent, f, "Transom", a0, a1, y - 0.15, y + 0.15, -0.7, 0.15, GRAPHITED) end
end

-- The feature stair (rebuilt 2026-12-17): a half-turn stair in the glazed corner. The lower flight
-- (z -874.9..-871) climbs east along the north glass from x0 to the half landing (x1..xl) beside the
-- lift; the upper flight (z -870..-866, its stringers just outside its treads) climbs back west to
-- the first floor's landing at the well's west end, which opens south onto the first floor.
local STAIR = { x0 = -662.12, x1 = -652, xl = -647.7, going = 0.92, lower = { -874.9, -871 }, upper = { -870, -866 } }
local GUARD = { color = rgb(170, 196, 206), finish = Build.Finish.Glass, transparency = 0.6, reflectance = 0.1 } -- balustrade glass (solid)

-- A sloping piece in the X-Y plane with plumb ends: its top edge runs from (xA, yA) to (xB, yB), it
-- spans z0..z1 and reaches `depth` straight down from that edge (two triangles, so nothing passes
-- its ends).
local function slope(parent, name, xA, yA, xB, yB, z0, z1, depth, look)
	local zc = (z0 + z1) / 2
	local TA, TB = V(xA, yA, zc), V(xB, yB, zc)
	local BA, BB = V(xA, yA - depth, zc), V(xB, yB - depth, zc)
	local m = WB.model(parent, name)
	WB.triangle(m, name, TA, TB, BB, z1 - z0, look)
	WB.triangle(m, name, TA, BB, BA, z1 - z0, look)
	return m
end

function AC.shell()
	local m = section("Shell")
	-- floors: the academy's ground floor and first floor (a hole for the stair), the warehouse's floors
	-- are built with its fit-out (Warehouse)
	local fl = WB.model(m, "Floors")
	WB.rect(fl, "GroundFloor", IN.x0, IN.z0, IN.x1, SPLIT - 0.5, 0, FLOOR, TERRAZZO)
	WB.rect(fl, "Footing", B.x0, B.z0, B.x1, B.z1, -0.4, 0, PLINTH)
	-- the first floor: the stair well (x -666..-648, z -875..-866) left open but for the stair's
	-- landing at its west end (x -666..-662.12), which opens south onto the first floor
	local FS0 = FF - 0.8
	WB.rect(fl, "FirstFloor", IN.x0, IN.z0, -666, SPLIT - 0.5, FS0, FF, VINYL)
	WB.rect(fl, "FirstFloor", -666, -866, IN.x1, SPLIT - 0.5, FS0, FF, VINYL)
	WB.rect(fl, "FirstFloor", -666, IN.z0, STAIR.x0, -866, FS0, FF, VINYL)
	WB.rect(fl, "Ceiling", IN.x0, IN.z0, -666, SPLIT - 0.5, FS0 - 0.1, FS0, CEILING)
	WB.rect(fl, "Ceiling", -666, -866, IN.x1, SPLIT - 0.5, FS0 - 0.1, FS0, CEILING)
	WB.rect(fl, "Ceiling", -666, IN.z0, STAIR.x0, -866, FS0 - 0.1, FS0, CEILING)

	-- walls: graphite panels on the academy, silver ribbed cladding over a concrete dock wall on the
	-- warehouse; the green band round the top
	local wl = WB.model(m, "Walls")
	local acadE = holesOf(WIN.EA)
	table.insert(acadE, { -876, -876 + CORNER, FLOOR, BAND[1] })
	local acadN = holesOf(WIN.N)
	table.insert(acadN, { B.x1 - CORNER, B.x1, FLOOR, BAND[1] })
	local whE = holesOf(WIN.EW)
	table.insert(whE, { STAFFDOOR[1], STAFFDOOR[2], FLOOR, STAFFDOOR[3] })
	local whS = { { GDOOR[1], GDOOR[2], Y, 12.8 } }
	for _, c in DOCKS do table.insert(whS, { c - 4.5, c + 4.5, DOCKF, DOCKF + 10.8 }) end
	-- the academy
	wall(wl, "Panels", true, B.x0, B.x1, B.z0, B.z0 + 1, 0, BAND[1], acadN, GRAPHITE)
	wall(wl, "Panels", false, B.z0 + 1, SPLIT, B.x0, B.x0 + 1, 0, BAND[1], holesOf(WIN.W), GRAPHITE)
	wall(wl, "Panels", false, B.z0, SPLIT, B.x1 - 1, B.x1, 0, BAND[1], acadE, GRAPHITE)
	-- the warehouse: the dock wall to 4.0, the cladding above
	wall(wl, "DockWall", true, B.x0, B.x1, B.z1 - 1, B.z1, 0, DOCKF, whS, PLINTH)
	wall(wl, "Cladding", true, B.x0, B.x1, B.z1 - 1, B.z1, DOCKF, BAND[1], whS, SILVER)
	wall(wl, "DockWall", false, SPLIT, B.z1 - 1, B.x0, B.x0 + 1, 0, DOCKF, {}, PLINTH)
	wall(wl, "Cladding", false, SPLIT, B.z1 - 1, B.x0, B.x0 + 1, DOCKF, BAND[1], {}, SILVER)
	wall(wl, "DockWall", false, SPLIT, B.z1 - 1, B.x1 - 1, B.x1, 0, DOCKF, whE, PLINTH)
	wall(wl, "Cladding", false, SPLIT, B.z1 - 1, B.x1 - 1, B.x1, DOCKF, BAND[1], whE, SILVER)
	-- the band (green) and the coping, all round
	local bd = WB.model(m, "Band")
	WB.rect(bd, "Band", B.x0, B.z0, B.x1, B.z0 + 1, BAND[1], BAND[2], GREEN)
	WB.rect(bd, "Band", B.x0, B.z1 - 1, B.x1, B.z1, BAND[1], BAND[2], GREEN)
	WB.rect(bd, "Band", B.x0, B.z0 + 1, B.x0 + 1, B.z1 - 1, BAND[1], BAND[2], GREEN)
	WB.rect(bd, "Band", B.x1 - 1, B.z0 + 1, B.x1, B.z1 - 1, BAND[1], BAND[2], GREEN)
	for _, f in { FN, FS } do onFace(bd, f, "Coping", B.x0 - 0.2, B.x1 + 0.2, PARAPET, PARAPET + 0.3, -1.1, 0.2, GRAPHITED) end
	for _, f in { FW, FE } do onFace(bd, f, "Coping", B.z0 + 0.8, B.z1 - 0.8, PARAPET, PARAPET + 0.3, -1.1, 0.2, GRAPHITED) end
	for _, f in { FN, FS } do onFace(bd, f, "Reveal", B.x0, B.x1, BAND[1] - 0.25, BAND[1], 0, 0.12, GRAPHITED) end
	for _, f in { FW, FE } do onFace(bd, f, "Reveal", B.z0, B.z1, BAND[1] - 0.25, BAND[1], 0, 0.12, GRAPHITED) end
	-- panel joints on the academy (a reveal at the first floor; vertical joints every 6)
	for _, f in { FN, FW } do onFace(wl, f, "FloorReveal", f.runsX and B.x0 or B.z0, f.runsX and (B.x1 - CORNER) or SPLIT, FS0 + 0.2, FS0 + 0.45, 0, 0.1, GRAPHITED) end
	onFace(wl, FE, "FloorReveal", B.z0 + CORNER, SPLIT, FS0 + 0.2, FS0 + 0.45, 0, 0.1, GRAPHITED)
	for x = B.x0 + 6, B.x1 - CORNER - 1, 6 do
		local open = false
		for _, w in WIN.N do if x > w[1] - 0.4 and x < w[2] + 0.4 then open = true end end
		if not open then onFace(wl, FN, "Joint", x - 0.06, x + 0.06, FLOOR, BAND[1], 0, 0.06, GRAPHITED) end
	end
	-- the inside lining of the academy's outer walls (white, with the same openings)
	local ln = WB.model(m, "Lining")
	wall(ln, "Lining", true, IN.x0, B.x1 - CORNER, B.z0 + 1, B.z0 + 1.1, FLOOR, ROOF - 0.8, acadN, LINING)
	-- (2026-12-30: 0.1 into the room, as on the other two walls; it stood level with the dark panels behind it, and
	-- they showed round the west windows)
	wall(ln, "Lining", false, IN.z0, SPLIT - 0.5, IN.x0, IN.x0 + 0.1, FLOOR, ROOF - 0.8, holesOf(WIN.W), LINING)
	wall(ln, "Lining", false, B.z0 + CORNER, SPLIT - 0.5, IN.x1 - 0.1, IN.x1, FLOOR, ROOF - 0.8, acadE, LINING)
	-- the partition between the academy and the warehouse (a door to the van bay)
	wall(wl, "Partition", true, IN.x0, IN.x1, SPLIT - 0.5, SPLIT + 0.5, 0, ROOF - 0.8, { { -658, -652, FLOOR, 9.6 } }, LINING)

	-- glazing: windows, the entrance screen, the glazed corner (two storeys, round the stair), the
	-- warehouse's high windows
	local wn = WB.model(m, "Windows")
	for _, w in WIN.N do glazing(wn, FN, w[1], w[2], w[3], w[4], w[5]) end
	for _, w in WIN.W do glazing(wn, FW, w[1], w[2], w[3], w[4], w[5]) end
	for _, w in WIN.EW do glazing(wn, FE, w[1], w[2], w[3], w[4], w[5]) end
	for i, w in WIN.EA do
		if i > 1 then glazing(wn, FE, w[1], w[2], w[3], w[4], w[5]) end
	end
	curtain(wn, FE, -876, -876 + CORNER, FLOOR, BAND[1], 3.4, { FS0 + 0.4 })
	curtain(wn, FN, B.x1 - CORNER, B.x1, FLOOR, BAND[1], 3.4, { FS0 + 0.4 })
	WB.rect(wn, "CornerPost", B.x1 - 0.4, B.z0, B.x1, B.z0 + 0.4, FLOOR, BAND[1], GRAPHITED)
	-- floor edges seen through the corner glass
	WB.rect(wn, "SlabEdge", B.x1 - CORNER, B.z0 + 1, IN.x1, B.z0 + 1.3, FS0, FF, GRAPHITED)
	-- the entrance: a glazed screen with sliding doors under a transom, the canopy with the name
	local en = WB.model(m, "Entrance")
	local e0, e1 = WIN.EA[1][1], WIN.EA[1][2]
	onFace(en, FE, "Glass", e0, ENTRY[1], FLOOR, 12.2, -0.6, -0.5, GLASS)
	onFace(en, FE, "Glass", ENTRY[2], e1, FLOOR, 12.2, -0.6, -0.5, GLASS)
	onFace(en, FE, "Transom", ENTRY[1], ENTRY[2], 9.6, 12.2, -0.6, -0.5, GLASS)
	glazing(en, FE, e0, e1, FLOOR, 12.2, 0, true)
	for _, a in { -859.5, ENTRY[1], ENTRY[2], -850.5 } do onFace(en, FE, "Mullion", a - 0.15, a + 0.15, FLOOR, 12.2, -0.7, -0.3, GRAPHITED) end
	onFace(en, FE, "TransomBar", ENTRY[1], ENTRY[2], 9.45, 9.75, -0.7, -0.3, GRAPHITED)
	local mid = (ENTRY[1] + ENTRY[2]) / 2
	onFace(en, FE, "Leaf", ENTRY[1] + 0.3, mid - 1.0, FLOOR, 9.45, -0.5, -0.45, LEAF)
	onFace(en, FE, "Leaf", mid + 1.0, ENTRY[2] - 0.3, FLOOR, 9.45, -0.55, -0.5, LEAF)
	onFace(en, FE, "Mat", ENTRY[1] - 0.5, ENTRY[2] + 0.5, FLOOR, FLOOR + 0.04, -4, 0, { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false })
	-- (Level 13) the jobs' way in: the guide leads to the main entrance before the floor inside
	WB.workEntrance(en, V(B.x1 - 0.5, FLOOR, mid), V(1, 0, 0), "T&L Academy", "main entrance")
	-- the canopy: a deep graphite slab over the covered walk, green fascia, the name, a light
	local cy = 13.4
	onFace(en, FE, "Canopy", -866, -844, cy, cy + 0.8, 0, CWALK.x1 - B.x1 + 1, GRAPHITED)
	local fas = onFace(en, FE, "Fascia", -866, -844, cy - 0.2, cy + 1.8, CWALK.x1 - B.x1 + 0.7, CWALK.x1 - B.x1 + 1.0, GREEN)
	words(fas, FACE.E, { { "MAIN ENTRANCE · ENROLLMENT", WHITE_T, 0.12, 0.88 } }, 40)
	for _, z in { -866, -844 } do
		onFace(en, FE, "CanopyEnd", z - (z < -850 and 0 or 0.3), z + (z < -850 and 0.3 or 0), cy - 0.2, cy + 1.8, 0, CWALK.x1 - B.x1 + 1.0, GREEN)
	end
	for _, z in { -862, -848 } do
		rod(en, "TieRod", V(B.x1, cy + 7.2, z), V(CWALK.x1 + 0.4, cy + 0.9, z), 0.22, DARK)
	end
	local cl = onFace(en, FE, "CanopyLight", -856, -854, cy - 0.15, cy, 2.0, 3.0, NEON)
	cl:AddTag("WestbridgeNightLight")
	lamp(cl, Enum.NormalId.Bottom, 1.0, 16)

	-- the covered walk from the car park: a lighter canopy on slim posts along the walk, from the
	-- entrance canopy to the staff door
	local cw = WB.model(m, "CoveredWalk")
	local wz = { -844, LOT_FENCE + 3 }
	local wy = 10.6
	WB.rect(cw, "Roof", CWALK.x0 + 0.4, wz[1], CWALK.x1 + 0.3, wz[2], wy, wy + 0.4, GRAPHITED)
	WB.rect(cw, "Edge", CWALK.x1 + 0.1, wz[1], CWALK.x1 + 0.4, wz[2], wy - 0.5, wy + 0.5, GREEN)
	for z = wz[1] + 0.5, wz[2], (wz[2] - wz[1] - 1) / 4 do
		WB.rect(cw, "Post", CWALK.x1 - 0.5, z - 0.18, CWALK.x1 - 0.14, z + 0.18, WALKY, wy, DARK)
	end
	for z = wz[1] + 6, wz[2] - 3, 12 do
		local s = WB.rect(cw, "Downlight", CWALK.x0 + 2.4, z - 0.4, CWALK.x0 + 3.2, z + 0.4, wy - 0.05, wy, NEON)
		s:AddTag("WestbridgeNightLight")
	end
	-- the north end: the covered walk ends in the glazed corner's shadow; a bench by the entrance
	WB.bench(cw, V(CWALK.x0 + 1.2, WALKY, -847.5), V(CWALK.x1 + 4, WALKY, -847.5))

	-- the roof: a pale membrane, a hatch, rooftop units behind the parapet
	local rf = WB.model(m, "Roof")
	WB.rect(rf, "Roof", IN.x0, IN.z0, IN.x1, IN.z1, ROOF - 0.8, ROOF, MEMBRANE)
	WB.rect(rf, "Soffit", IN.x0, IN.z0, IN.x1, SPLIT - 0.5, ROOF - 0.9, ROOF - 0.8, CEILING)
	for i, u in { { -688, -864, 6, 5 }, { -674, -864, 6, 5 }, { -682, -806, 8, 6 } } do
		local unit = R(rf, "RooftopUnit", u[1] - u[3] / 2, u[2] - u[4] / 2, u[1] + u[3] / 2, u[2] + u[4] / 2, ROOF, ROOF + 3.2, { color = rgb(196, 198, 196), finish = Build.Finish.Metal })
		R(rf, "Fan", u[1] - 1.2, u[2] - 1.2, u[1] + 1.2, u[2] + 1.2, ROOF + 3.2, ROOF + 3.5, DARK)
		local _ = unit
		local _ = i
	end
	R(rf, "Hatch", -660, -840, -656, -836, ROOF, ROOF + 1.2, DARK)

	-- the stair in the glazed corner (STAIR): 24 risers of 0.625 on 0.92 goings, oak treads. You reach
	-- its foot past the enrollment counter, under the upper flight. The lower flight stands on a solid
	-- plastered base with a steel string on its open side; the upper flight is carried by two steel
	-- stringers from the half landing's beam to the first floor, with a plastered soffit. Glass
	-- balustrades (solid) with steel handrails on every open side, a wall rail along the glass.
	local st = WB.model(m, "Stair")
	local S, LZ, UZ = STAIR, STAIR.lower, STAIR.upper
	local rise, g = (FF - FLOOR) / 24, STAIR.going
	local land = FLOOR + 12 * rise
	local function lowY(x) return FLOOR + rise + (x - S.x0) * rise / g end -- the lower pitch line (nosings)
	local function upY(x) return land + rise + (S.x1 - x) * rise / g end -- the upper pitch line
	-- the lower flight: 11 steps climbing east, the 12th riser onto the half landing
	for k = 0, 10 do
		local x0 = S.x0 + k * g
		local top = FLOOR + (k + 1) * rise
		R(st, "StepBase", x0, LZ[1], x0 + g, LZ[2], FLOOR, top - 0.2, LINING)
		R(st, "Tread", x0 - 0.06, LZ[1], x0 + g, LZ[2], top - 0.2, top, OAK)
	end
	slope(st, "String", S.x0 - 0.3, lowY(S.x0 - 0.3) + 0.3, S.x1, lowY(S.x1) + 0.3, LZ[2], LZ[2] + 0.2, 1.3, DARK)
	-- the half landing: on a steel trimmer beam (bearing on the lower flight's base and the lift core),
	-- an edge beam along the glass and a post in the corner
	R(st, "Landing", S.x1, LZ[1], S.xl, UZ[2], land - 0.5, land, OAK)
	R(st, "LandingSoffit", S.x1, LZ[1], S.xl, UZ[2], land - 0.9, land - 0.5, CEILING)
	R(st, "Trimmer", S.x1, LZ[1], S.x1 + 0.4, UZ[2], land - 1.5, land - 0.5, DARK)
	R(st, "EdgeBeam", S.x1 + 0.4, LZ[1], S.xl, LZ[1] + 0.4, land - 1.5, land - 0.5, DARK)
	R(st, "Post", S.xl - 0.4, LZ[1], S.xl, LZ[1] + 0.4, FLOOR, land - 1.5, DARK)
	-- the upper flight: 11 steps climbing west, the 12th riser onto the first floor's landing
	for k = 0, 10 do
		local x1 = S.x1 - k * g
		local top = land + (k + 1) * rise
		R(st, "Step", x1 - g, UZ[1], x1, UZ[2] - 0.3, top - rise - 0.2, top - 0.2, LINING)
		R(st, "Tread", x1 - g, UZ[1], x1 + 0.06, UZ[2] - 0.3, top - 0.2, top, OAK)
	end
	local function soffitY(x) return upY(x) - 2 * rise - 0.2 end
	slope(st, "Soffit", S.x0 - 0.8, soffitY(S.x0 - 0.8), S.x1, soffitY(S.x1), UZ[1], UZ[2] - 0.3, 0.25, CEILING)
	for _, z in { { UZ[1] - 0.3, UZ[1] }, { UZ[2] - 0.3, UZ[2] } } do
		slope(st, "Stringer", S.x0 + 0.25, upY(S.x0 + 0.25) + 0.35, S.x1, upY(S.x1) + 0.35, z[1], z[2], 2.2, DARK)
	end

	-- guarding: glass 2.7 high on the flights (its top 3.0 over the nosings) and 3.4 on the landings
	local function rail(a, b) return rod(st, "Handrail", a, b, 0.22, STEEL) end
	local function post(x, z, y0, y1) return R(st, "Newel", x - 0.12, z - 0.12, x + 0.12, z + 0.12, y0, y1, STEEL) end
	-- the lower flight's open side, and the return across the gap between the flights at the landing
	local zl = LZ[2] + 0.1
	slope(st, "Balustrade", S.x0, lowY(S.x0) + 3.0, S.x1, lowY(S.x1) + 3.0, zl - 0.05, zl + 0.05, 2.7, GUARD)
	rail(V(S.x0 - 0.1, lowY(S.x0 - 0.1) + 3.1, zl), V(S.x1, lowY(S.x1) + 3.1, zl))
	post(S.x0 - 0.12, zl, FLOOR, lowY(S.x0) + 3.2)
	R(st, "Balustrade", S.x1 - 0.05, zl, S.x1 + 0.05, UZ[1] - 0.15, land, land + 3.4, GUARD)
	rail(V(S.x1, land + 3.5, zl), V(S.x1, land + 3.5, UZ[1] - 0.15))
	post(S.x1, zl, land, land + 3.6)
	-- the upper flight: its inner side over the gap (the rail runs on round the landing at the top)
	local zu = UZ[1] - 0.15
	slope(st, "Balustrade", S.x1, upY(S.x1) + 3.0, S.x0, upY(S.x0) + 3.0, zu - 0.05, zu + 0.05, 2.65, GUARD)
	rail(V(S.x1, upY(S.x1) + 3.1, zu), V(S.x0, upY(S.x0) + 3.1, zu))
	post(S.x1, zu, land, upY(S.x1) + 3.2)
	-- its outer side: glass from the stringer up to the first floor's slab (the lift's wall closes the
	-- first metre), the rail as far as the slab
	local zo = UZ[2] - 0.15
	local xCap = S.x1 - (FS0 - 0.15 - 3.0 - land - rise) * g / rise -- where the rail meets the slab
	slope(st, "Balustrade", -653, upY(-653) + 3.0, xCap, upY(xCap) + 3.0, zo - 0.05, zo + 0.05, 2.65, GUARD)
	rail(V(-653, upY(-653) + 3.1, zo), V(xCap + 0.1, upY(xCap + 0.1) + 3.1, zo))
	for k = 0, 10 do
		local xa, xb = math.min(S.x1 - k * g, xCap), S.x1 - (k + 1) * g
		local y0 = upY(xa) + 0.35
		if xa > xb and y0 < FS0 - 0.4 then R(st, "Balustrade", xb, zo - 0.05, xa, zo + 0.05, y0, FS0 - 0.1, GUARD) end
	end
	-- the first floor: round the well (z -866, from the stair's landing to the lift) and along the
	-- landing's open east side
	R(st, "Balustrade", S.x0, -865.95, -653, -865.85, FF, FF + 3.4, GUARD)
	WB.rect(st, "Handrail", S.x0, -866.05, -653, -865.75, FF + 3.4, FF + 3.6, STEEL)
	R(st, "Balustrade", S.x0 - 0.15, LZ[1], S.x0 - 0.05, zu, FF, FF + 3.4, GUARD)
	WB.rect(st, "Handrail", S.x0 - 0.25, LZ[1], S.x0 + 0.05, zu + 0.1, FF + 3.4, FF + 3.6, STEEL)
	post(S.x0 - 0.1, zu, FF, FF + 3.6)
	post(S.x0, -865.9, FF, FF + 3.6)
	-- the wall rail along the glass, on brackets
	local zw = LZ[1] + 0.45
	rail(V(S.x0 - 0.3, lowY(S.x0 - 0.3) + 2.9, zw), V(S.x1 + 0.3, lowY(S.x1 + 0.3) + 2.9, zw))
	for x = S.x0 + 0.5, S.x1, 3.2 do
		R(st, "Bracket", x - 0.06, LZ[1], x + 0.06, zw, lowY(x) + 2.75, lowY(x) + 2.85, STEEL)
	end
	-- the lift (between the stair and the entrance): its core, steel doors on both floors (west)
	local lf = WB.model(m, "Lift")
	local LX, LZ = { -653, -648 }, { -866, -861 }
	R(lf, "Core", LX[1], LZ[1], LX[1] + 0.4, LZ[2], FLOOR, ROOF - 0.8, LINING)
	R(lf, "Core", LX[1], LZ[1], LX[2], LZ[1] + 0.4, FLOOR, ROOF - 0.8, LINING)
	R(lf, "Core", LX[1], LZ[2] - 0.4, LX[2], LZ[2], FLOOR, ROOF - 0.8, LINING)
	for _, y in { FLOOR, FF } do
		R(lf, "LiftDoor", LX[1] - 0.12, LZ[1] + 1.2, LX[1], LZ[2] - 1.2, y, y + 7.6, STEEL)
		R(lf, "LiftFrame", LX[1] - 0.2, LZ[1] + 0.9, LX[1] - 0.05, LZ[2] - 0.9, y + 7.6, y + 8.0, DARK)
		local btn = R(lf, "CallButton", LX[1] - 0.15, LZ[1] + 0.55, LX[1] - 0.05, LZ[1] + 0.85, y + 3.6, y + 4.4, DARK)
		btn.CanCollide = false
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks: the warehouse's south face
----------------------------------------------------------------------------------------------------
function AC.docks()
	local m = section("Docks")
	local z1 = B.z1
	for i, c in DOCKS do
		local d = WB.model(m, "Dock" .. i, { Dock = i, Use = i == 1 and "Box trucks and vans: loading practice" or "Tractor-trailers: loading practice" })
		station(d, "Dock", i, "TrainingWarehouse")
		local open = i == 2
		onFace(d, FS, "ShelterSide", c - 5.7, c - 4.5, DOCKF, DOCKF + 12, 0, 1.6, SHELTER)
		onFace(d, FS, "ShelterSide", c + 4.5, c + 5.7, DOCKF, DOCKF + 12, 0, 1.6, SHELTER)
		onFace(d, FS, "ShelterHead", c - 5.7, c + 5.7, DOCKF + 10.8, DOCKF + 12.8, 0, 1.6, SHELTER)
		onFace(d, FS, "Nosing", c - 4.5, c + 4.5, DOCKF - 0.35, DOCKF, -0.02, 0.05, SAFETY)
		for _, s in { -1, 1 } do
			local bc = c + s * 3.6
			onFace(d, FS, "BumperPlate", bc - 0.8, bc + 0.8, DOCKF - 2.7, DOCKF - 0.4, 0, 0.12, METAL)
			onFace(d, FS, "Bumper", bc - 0.6, bc + 0.6, DOCKF - 2.5, DOCKF - 0.5, 0.12, 1.0, RUBBER)
		end
		-- the wheel guides either side of the bay
		for _, s in { -1, 1 } do
			R(d, "WheelGuide", c + s * 5.2 - 0.3, z1, c + s * 5.2 + 0.3, z1 + 12, Y, Y + 0.7, SAFETY)
		end
		WB.rect(d, "Leveler", c - 3.6, z1 - 7, c + 3.6, z1 - 1, DOCKF, DOCKF + 0.06, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
		WB.rect(d, "DoorHood", c - 4.9, z1 - 2.4, c + 4.9, z1 - 1.0, DOCKF + 10.9, DOCKF + 12.5, METAL)
		if open then
			for k = 0, 5 do
				WB.rect(d, "Strip", c - 4.5 + k * 1.5 + 0.04, z1 - 1.7, c - 3.0 + k * 1.5 - 0.04, z1 - 1.6, DOCKF + 0.3, DOCKF + 10.8, STRIP)
			end
		else
			WB.rect(d, "Door", c - 4.5, z1 - 0.8, c + 4.5, z1 - 0.55, DOCKF, DOCKF + 10.8, { color = rgb(206, 212, 220), finish = Build.Finish.Metal })
			for y = DOCKF + 2.0, DOCKF + 10.0, 2.0 do
				WB.rect(d, "DoorRib", c - 4.5, z1 - 0.55, c + 4.5, z1 - 0.5, y - 0.06, y + 0.06, JOINT)
			end
			WB.rect(d, "VisionStrip", c - 3.6, z1 - 0.56, c + 3.6, z1 - 0.5, DOCKF + 5.6, DOCKF + 6.2, TINT)
		end
		local num = onFace(d, FS, "Number", c - 1.1, c + 1.1, DOCKF + 13.2, DOCKF + 15.0, 0, 0.2, GREEN)
		words(num, FACE.S, { { tostring(i), WHITE_T, 0.05, 0.95 } }, 40)
		onFace(d, FS, "Signal", c + 6.2, c + 7.0, DOCKF + 3.0, DOCKF + 5.4, 0, 0.5, DARK)
		onFace(d, FS, "RedLamp", c + 6.3, c + 6.9, DOCKF + 4.4, DOCKF + 5.1, 0.5, 0.56, { color = rgb(220, 40, 30), finish = { material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic }, shadow = false })
		onFace(d, FS, "GreenLamp", c + 6.3, c + 6.9, DOCKF + 3.3, DOCKF + 4.0, 0.5, 0.56, { color = rgb(40, 200, 80), finish = { material = open and Enum.Material.SmoothPlastic or Enum.Material.Neon }, shadow = false })
		-- the dock light on its swing arm, for lighting the trailer's inside
		R(d, "DockLightArm", c - 6.4, z1, c - 6.1, z1 + 2.2, DOCKF + 7.8, DOCKF + 8.1, DARK)
		R(d, "DockLight", c - 6.6, z1 + 2.0, c - 5.9, z1 + 2.8, DOCKF + 7.4, DOCKF + 8.3, DARK)
	end
	-- the canopy over both docks: graphite soffit, green fascia, tie rods, two lights
	local cn = WB.model(m, "Canopy")
	local cx0, cx1, cyh = -694, -664, DOCKF + 15.6
	WB.rect(cn, "Canopy", cx0, z1, cx1, z1 + 10, cyh, cyh + 0.4, GRAPHITED)
	local fas = WB.rect(cn, "Fascia", cx0, z1 + 9.7, cx1, z1 + 10, cyh - 0.3, cyh + 1.6, GREEN)
	words(fas, FACE.S, { { "TRAINING DOCKS 1–2", WHITE_T, 0.1, 0.9 } }, 40)
	for _, x in { cx0, cx1 - 0.3 } do WB.rect(cn, "Fascia", x, z1, x + 0.3, z1 + 9.7, cyh - 0.3, cyh + 1.6, GREEN) end
	for _, x in { cx0 + 1.2, (DOCKS[1] + DOCKS[2]) / 2, cx1 - 1.2 } do
		rod(cn, "TieRod", V(x, cyh + 6.0, z1), V(x, cyh + 1.0, z1 + 9.4), 0.25, DARK)
		WB.rect(cn, "RodPlate", x - 0.4, z1, x + 0.4, z1 + 0.15, cyh + 5.6, cyh + 6.4, DARK)
	end
	for _, c in DOCKS do
		local f = WB.rect(cn, "CanopyLight", c - 0.8, z1 + 5, c + 0.8, z1 + 6.6, cyh - 0.3, cyh, NEON)
		lamp(f, Enum.NormalId.Bottom, 1.4, 20)
		f:AddTag("WestbridgeNightLight")
	end
	-- the ground-level door (vans, forklift trainees on foot, bicycles): rolled up, bollards
	local gl = WB.model(m, "GroundLevelDoor")
	local g0, g1 = GDOOR[1], GDOOR[2]
	WB.rect(gl, "DoorHood", g0 - 0.4, z1 - 2.4, g1 + 0.4, z1 - 1.0, 12.9, 14.5, METAL)
	onFace(gl, FS, "Jamb", g0 - 0.4, g0, Y, 12.8, 0, 0.3, GRAPHITED)
	onFace(gl, FS, "Jamb", g1, g1 + 0.4, Y, 12.8, 0, 0.3, GRAPHITED)
	onFace(gl, FS, "Head", g0 - 0.4, g1 + 0.4, 12.8, 13.2, 0, 0.3, GRAPHITED)
	for _, x in { g0 - 1.1, g1 + 1.1 } do K.bollard(gl, x, z1 + 0.6, Y) end
	local gs = onFace(gl, FS, "Sign", g0 + 0.3, g1 - 0.3, 13.6, 15.2, 0, 0.2, GREEN)
	words(gs, FACE.S, { { "GROUND-LEVEL DOOR · VANS", WHITE_T, 0.12, 0.88 } }, 40)
	-- the staff door on the east face, off the covered walk
	local sd = WB.model(m, "StaffDoor")
	onFace(sd, FE, "Door", STAFFDOOR[1], STAFFDOOR[2], FLOOR, STAFFDOOR[3], -0.6, -0.3, GRAPHITED)
	onFace(sd, FE, "Glass", STAFFDOOR[1] + 0.8, STAFFDOOR[2] - 0.8, 5.0, 7.8, -0.31, -0.25, TINT)
	local sds = onFace(sd, FE, "Sign", STAFFDOOR[1] + 0.2, STAFFDOOR[2] - 0.2, STAFFDOOR[3] + 1.0, STAFFDOOR[3] + 1.8, 0, 0.15, GREEN)
	words(sds, FACE.E, { { "STAFF · WAREHOUSE", WHITE_T, 0.1, 0.9 } }, 50)
	return m
end

----------------------------------------------------------------------------------------------------
-- Warehouse: the dock floor, the van bay, the ramp, racks, lanes, the forklift bay, lights
----------------------------------------------------------------------------------------------------
-- the ramp's surface height at z (ground level at its north foot, dock height at its south top)
local function rampY(z)
	return FLOOR + (z - RAMP.z0) / (RAMP.z1 - RAMP.z0) * (DOCKF - FLOOR)
end

-- A steel guardrail along X or Z on the line t from a0 to a1: posts every 4 or so, a knee rail and
-- a top rail, standing on y (or on yAt(a) for a sloping rail).
local function guardrail(parent, alongZ, t, a0, a1, y, yAt, look)
	local m = WB.model(parent, "Guardrail")
	look = look or SAFETY
	local n = math.max(1, math.ceil((a1 - a0) / 4))
	local function at(a, h)
		local base = yAt and yAt(a) or y
		return alongZ and V(t, base + h, a) or V(a, base + h, t)
	end
	for i = 0, n do
		local a = a0 + i * (a1 - a0) / n
		local p = at(a, 0)
		WB.rect(m, "Post", p.X - 0.15, p.Z - 0.15, p.X + 0.15, p.Z + 0.15, p.Y, p.Y + 3.6, look)
	end
	for _, h in { 1.8, 3.6 } do
		rod(m, "Rail", at(a0, h), at(a1, h), 0.2, look)
	end
	return m
end

function AC.warehouse()
	local m = section("Warehouse")
	local zN = SPLIT + 0.5 -- the partition's south face
	-- floors: the dock floor (4.0) west of the van bay, the van bay at ground level, the ramp between
	local fl = WB.model(m, "Floors")
	WB.rect(fl, "DockFloor", IN.x0, zN, RAMP.x0, IN.z1, 0, DOCKF, FLOORW)
	WB.rect(fl, "DockFloor", RAMP.x0, RAMP.z1, RAMP.x1, IN.z1, 0, DOCKF, FLOORW)
	WB.rect(fl, "EdgeNosing", RAMP.x1 - 0.3, RAMP.z1, RAMP.x1, IN.z1, DOCKF - 0.4, DOCKF + 0.02, SAFETY)
	WB.rect(fl, "VanBay", VANBAY.x0, zN, VANBAY.x1, -786, 0, FLOOR, FLOORW)
	WB.rect(fl, "DoorSill", GDOOR[1], IN.z1, GDOOR[2], B.z1, 0, Y, FLOORW)
	WB.rect(fl, "RampBase", VANBAY.x0, -786, VANBAY.x1, IN.z1, 0, Y, FLOORW)
	ramp(fl, "DoorRamp", VANBAY.x0, -786, VANBAY.x1, IN.z1, Y, FLOOR, "N", FLOORW)
	WB.rect(fl, "RampBase", RAMP.x0, RAMP.z0, RAMP.x1, RAMP.z1, 0, FLOOR, FLOORW)
	ramp(fl, "Ramp", RAMP.x0, RAMP.z0, RAMP.x1, RAMP.z1, FLOOR, DOCKF, "S", FLOORW) -- the forklift ramp (1 in 8)
	-- the ramp's anti-slip stripes and its yellow edges
	for z = RAMP.z0 + 3, RAMP.z1 - 2, 4 do
		local a, b = V(RAMP.x0 + 0.6, rampY(z) + 0.02, z), V(RAMP.x1 - 0.6, rampY(z) + 0.02, z)
		Build.part(fl, "Grip", V(RAMP.x1 - RAMP.x0 - 1.2, 0.04, 0.5), CFrame.lookAt((a + b) / 2, (a + b) / 2 + V(0, 0, 1)) * CFrame.Angles(math.atan((DOCKF - FLOOR) / (RAMP.z1 - RAMP.z0)), 0, 0), { color = rgb(214, 176, 62), collide = false, shadow = false })
	end
	-- guardrails: the dock floor's drop to the van bay, both sides of the ramp
	local gr = WB.model(m, "Guardrails")
	guardrail(gr, true, RAMP.x1 - 0.2, RAMP.z1, IN.z1 - 0.4, DOCKF)
	guardrail(gr, true, RAMP.x1 + 0.2, RAMP.z0 + 6, RAMP.z1, nil, rampY)
	guardrail(gr, true, RAMP.x0 - 0.2, RAMP.z0 + 1, RAMP.z1 - 4, DOCKF)
	-- the structure: steel joists under the roof, the cladding's girts inside
	local sx = WB.model(m, "Structure")
	for z = zN + 5, IN.z1 - 2, 10 do
		WB.rect(sx, "Joist", IN.x0, z - 0.3, IN.x1, z + 0.3, ROOF - 2.2, ROOF - 0.8, DARK)
	end
	WB.rect(sx, "Girder", -672 - 0.5, zN, -672 + 0.5, IN.z1, ROOF - 3.0, ROOF - 0.8, DARK)

	-- racks: two single runs along Z facing a 15.5-wide aisle (blue uprights, orange beams), the
	-- cross aisle in front of them, a staging lane at each dock door. Two pallets to a bay the usual
	-- way round (3.4 along the beam, 4.0 deep, 0.6 apart and from the uprights); rack 1's second
	-- place on level 2 of its first bay is left for the load the working forklift is setting there.
	local rk = WB.model(m, "Racks")
	local UPRIGHT = { color = rgb(40, 84, 150), finish = Build.Finish.Metal }
	local BEAM = { color = rgb(226, 118, 34), finish = Build.Finish.Metal }
	for i, b in RACKX do
		local run = K.rackRun(rk, { alongZ = true, a0 = RACKZ[1], a1 = RACKZ[2], b0 = b[1], b1 = b[2], levels = { DOCKF + LEVELS[1], DOCKF + LEVELS[2], DOCKF + LEVELS[3] },
			top = DOCKF + LEVELS[3] + 5.2, upright = UPRIGHT, beam = BEAM, pallet = PALLET, loads = { CARTON, CARTON2, WRAPPED }, seed = 360 + i, fill = 0.8, maxH = 4.4,
			slot = K.PALLET_STANDARD, keep = function(bay, _, level, s) return not (i == 1 and bay == 1 and level == 2 and s == 2) end })
		station(run, "Rack", i, "TrainingWarehouse")
	end
	local ac = (RACKX[1][2] + RACKX[2][1]) / 2 -- the aisle's centre line
	board(rk, "AisleSign", ac - 3, -811.2, ac + 3, -810.8, DOCKF + 17.6, DOCKF + 19.4, GREEN, { "S", "N" }, "AISLE A · RACKS 1–2", WHITE_T, 40)
	for _, x in { ac - 2.5, ac + 2.5 } do R(rk, "Hanger", x - 0.05, -811.05, x + 0.05, -810.95, DOCKF + 19.4, ROOF - 2.2, DARK) end
	local mk = WB.model(m, "Markings")
	local staging = {}
	for i, c in DOCKS do
		outline(mk, c - 4.5, STAGE[1], c + 4.5, STAGE[2] - 0.4, 0.4, YPAINT, DOCKF)
		table.insert(staging, { at = V(c, 0, STAGE[1] + 1.0), w = 6, h = 1.2, text = "STAGING " .. i, colour = rgb(214, 176, 62) })
		station(R(mk, "StagingLane", c - 4.5, STAGE[1], c + 4.5, STAGE[2], DOCKF, DOCKF + 6, GHOST), "StagingLane", i, "TrainingWarehouse")
	end
	floorWordsSet(mk, V(0, 0, -1), staging, DOCKF)
	for _, p in mk:GetChildren() do if p.Name == "StagingLane" then p.CanQuery = false end end
	-- the cross aisle's edges (the line at -795 ends at the dock floor's edge)
	paint(mk, V(IN.x0 + 4.5, 0, -806), V(RAMP.x0 - 0.5, 0, -806), 0.3, YPAINT, DOCKF)
	paint(mk, V(-690.5, 0, -795), V(RAMP.x1 - 0.6, 0, -795), 0.3, YPAINT, DOCKF)
	-- the pedestrian walkways (green, 1.6 wide, a little above the other paint), one route from the
	-- lobby door: east along the partition to the east wall and down it past the staff door to the
	-- van door; west across the ramp's foot and up the ramp's west side to the dock floor, then down
	-- its east strip to dock 2, and west along the cross aisle to the west wall and down it to dock 1.
	-- White zebra stripes where forklifts cross.
	local wk = WB.model(m, "Walkways")
	local WALKY0 = 0.02
	local function walk(a, b, y, zebra)
		WB.strip(wk, "Walkway", a, b, 1.6, y + WALKY0, y + WALKY0 + 0.03, GREEN_WALK)
		if zebra then
			local d = V(b.X - a.X, 0, b.Z - a.Z)
			local u, side = d.Unit, V(-d.Unit.Z, 0, d.Unit.X)
			for t = 0.45, d.Magnitude - 0.3, 1.0 do
				local p = a + u * t
				WB.strip(wk, "Zebra", p - side * 0.7, p + side * 0.7, 0.5, y + WALKY0 + 0.03, y + WALKY0 + 0.04, PAINT)
			end
		end
	end
	-- a plate lying on the ramp (x0..x1, z0..z1), `lift` above its surface
	local pitch = math.atan((DOCKF - FLOOR) / (RAMP.z1 - RAMP.z0))
	local function onRamp(name, x0, x1, z0, z1, lift, look)
		local zm = (z0 + z1) / 2
		local c = V((x0 + x1) / 2, rampY(zm) + lift / math.cos(pitch), zm)
		return Build.part(wk, name, V(x1 - x0, 0.03, (z1 - z0) / math.cos(pitch)), CFrame.lookAt(c, c + V(0, 0, 1)) * CFrame.Angles(pitch, 0, 0), look)
	end
	local zW = zN + 0.9 -- the walk along the partition
	local xR = RAMP.x0 + 0.9 -- the ramp's walk, inside its west guardrail
	walk(V(RAMP.x1, 0, zW), V(IN.x1 - 0.8, 0, zW), FLOOR, true)
	walk(V(IN.x1 - 0.8, 0, zW - 0.8), V(IN.x1 - 0.8, 0, -786.2), FLOOR)
	onRamp("Walkway", RAMP.x0 + 0.1, RAMP.x1, zN, zN + 1.8, WALKY0 + 0.015, GREEN_WALK)
	for x = RAMP.x0 + 2.0, RAMP.x1 - 0.3, 1.0 do
		onRamp("Zebra", x - 0.25, x + 0.25, zN + 0.1, zN + 1.7, WALKY0 + 0.05, PAINT)
	end
	onRamp("Walkway", xR - 0.8, xR + 0.8, zN + 1.8, RAMP.z1, WALKY0 + 0.015, GREEN_WALK)
	-- (zebra bars where forklifts leave the ramp's top for the cross aisle, and back: 2026-12-17)
	walk(V(xR, 0, RAMP.z1), V(xR, 0, STAGE[1] - 1), DOCKF, true)
	walk(V(xR, 0, STAGE[1] - 1), V(xR, 0, IN.z1 - 0.6), DOCKF)
	local zX = RACKZ[2] + 4.9 -- the walk along the cross aisle (-807.1)
	walk(V(RAMP.x0, 0, zX), V(-690, 0, zX), DOCKF, true)
	walk(V(-690, 0, zX), V(IN.x0 + 0.2, 0, zX), DOCKF)
	walk(V(IN.x0 + 1, 0, zX + 0.8), V(IN.x0 + 1, 0, IN.z1 - 0.6), DOCKF)
	-- loads ready on both staging lanes (2026-12-17): two pallets side by side the usual way round
	-- (forks in from the north), off the dock leveler (z -787..-781) so the way into the truck stays
	-- clear, 2.4 either side of the lane's centre (1.4 apart: a forklift carrying one passes the
	-- other with 0.5 to spare while it eases in to 1.75 off the trailer's centre line, which keeps
	-- it 0.5 off the trailer's walls). Picked from the cross aisle and taken straight in. Dock 1's
	-- are for the box truck, with the pallet jack's forks under one (the forklift's mast doesn't fit
	-- the box truck); dock 2's are for the pup, by forklift.
	for i, c in DOCKS do
		for s, dx in { -2.4, 2.4 } do
			local x, z = c + dx, -789.4
			K.pallet(rk, CFrame.new(x, DOCKF, z), K.PALLET_STANDARD)
			local k = (2 * i + s) % 3
			WB.rect(rk, "Load", x - 1.6, z - 1.9, x + 1.6, z + 1.9, DOCKF + 0.5, DOCKF + 0.5 + 2.8 + k * 0.5, k == 1 and WRAPPED or (k == 2 and CARTON2 or CARTON))
		end
	end
	local jack = K.palletJack(rk, CFrame.lookAt(V(DOCKS[1] - 2.4, DOCKF, -791.6), V(DOCKS[1] - 2.4, DOCKF, -781)))
	station(jack, "PalletJack", 2, "TrainingWarehouse", { Dock = 1 })

	-- the forklift bay between the dock doors (5 wide, out of the lanes and the aisles): the forklift
	-- backed in on charge, forks lowered towards the cross aisle; the charger and its sign on the wall.
	-- A forklift at work in the aisle, setting a load on rack 1. (Until 2026-12-17 the bay was behind
	-- the second rack run, where the aisle's widening put the rack.)
	local fk = WB.model(m, "Forklifts")
	paint(mk, V(BAY.x0 + 0.2, 0, BAY.z0), V(BAY.x1 - 0.2, 0, BAY.z0), 0.4, YPAINT, DOCKF)
	local bx = (BAY.x0 + BAY.x1) / 2
	local f1 = K.forklift(fk, CFrame.lookAt(V(bx, DOCKF, BAY.z1 - 1.4 - 4.75), V(bx, DOCKF, BAY.z0)), {})
	station(f1, "Forklift", 1, "TrainingWarehouse", { ForkliftBay = true })
	local f2 = K.forklift(fk, CFrame.lookAt(V(RACKX[1][2] + 0.55 + 2.65 + K.PALLET_STANDARD.d, DOCKF, RACKZ[1] + 6.5), V(IN.x0, DOCKF, RACKZ[1] + 6.5)),
		{ load = CARTON, lift = LEVELS[2] - 0.1, pallet = K.PALLET_STANDARD })
	station(f2, "Forklift", 2, "TrainingWarehouse")
	R(fk, "Charger", bx - 1.2, BAY.z1 - 0.8, bx + 1.2, BAY.z1, DOCKF + 1.6, DOCKF + 5.2, { color = rgb(214, 218, 222), finish = Build.Finish.Metal })
	R(fk, "ChargerLED", bx - 0.3, BAY.z1 - 0.84, bx + 0.3, BAY.z1 - 0.8, DOCKF + 4.4, DOCKF + 4.7, { color = rgb(40, 200, 80), finish = { material = Enum.Material.Neon }, shadow = false })
	rod(fk, "Cable", V(bx - 0.6, DOCKF + 1.8, BAY.z1 - 0.85), V(bx - 0.6, DOCKF + 0.3, BAY.z1 - 1.1), 0.12, DARK)
	rod(fk, "Cable", V(bx - 0.6, DOCKF + 0.3, BAY.z1 - 1.1), V(bx - 0.6, DOCKF + 1.2, BAY.z1 - 1.5), 0.12, DARK)
	board(fk, "BaySign", BAY.x0 + 0.6, BAY.z1 - 0.12, BAY.x1 - 0.6, BAY.z1, DOCKF + 8.6, DOCKF + 10.0, GREEN, { "N" }, "FORKLIFT BAY · CHARGING", WHITE_T, 50)

	-- the van bay: the van's loading box by the door; the coned practice lane at its north end
	-- (the van's box and the pallet jack keep clear of the walkway down the east wall)
	outline(mk, VANBAY.x0 + 1.2, -806, VANBAY.x1 - 2.4, -787, 0.3, YPAINT, FLOOR)
	paint(mk, V(VANBAY.x0 + 1, 0, -808), V(VANBAY.x1 - 2.2, 0, -808), 0.5, PAINT, FLOOR)
	floorWordsSet(mk, V(0, 0, -1), { { at = V(-655.1, 0, -804), w = 6, h = 1.4, text = "VAN LOADING", colour = rgb(214, 176, 62) }, { at = V(-655.1, 0, -809.1), w = 6, h = 1.2, text = "PRACTICE LANE", colour = PAINT.color } }, FLOOR)
	local pr = WB.model(m, "PracticeLane")
	for i, p in { { -657.5, -813 }, { -651.5, -817.5 }, { -657.5, -822 }, { -651.5, -826.5 } } do
		prop(pr, "AcademyCone", V(p[1], FLOOR, p[2]), V(0, 0, 1), nil, "soft")
		local _ = i
	end
	-- the pallet to pick at the lane's far end (it stood in the lobby door's way), the usual way round
	K.pallet(pr, CFrame.new(-654.2, FLOOR, -811.9), K.PALLET_STANDARD)
	WB.rect(pr, "Load", -655.8, -813.8, -652.6, -810.0, FLOOR + 0.5, FLOOR + 3.4, CARTON2)
	station(pr, "PracticeLane", 1, "TrainingWarehouse")
	K.palletJack(pr, CFrame.lookAt(V(-653, FLOOR, -800), V(-653, FLOOR, -810)))

	-- signs: safety on the partition, the ramp's speed sign
	local sg = WB.model(m, "Signs")
	local board1 = R(sg, "SafetyBoard", -651.4, zN, -648.4, zN + 0.12, FLOOR + 3.6, FLOOR + 8.4, GREEN)
	words(board1, FACE.S, { { "SAFETY FIRST", WHITE_T, 0.06, 0.3 }, { "HI-VIS IN THE WAREHOUSE · WALK ON THE GREEN · FORKLIFTS 5 MPH", WHITE_T, 0.36, 0.94 } }, 50)
	local rs = R(sg, "RampSign", RAMP.x0 + 0.5, RAMP.z1 - 0.2, RAMP.x1 - 0.5, RAMP.z1, DOCKF + 7.6, DOCKF + 9.4, GREEN)
	words(rs, FACE.N, { { "DOCK FLOOR · SOUND HORN", WHITE_T, 0.1, 0.9 } }, 50)
	R(sg, "RampSignPost", RAMP.x0 + 0.4, RAMP.z1 - 0.2, RAMP.x0 + 0.6, RAMP.z1, DOCKF, DOCKF + 7.6, DARK)
	R(sg, "RampSignPost", RAMP.x1 - 0.6, RAMP.z1 - 0.2, RAMP.x1 - 0.4, RAMP.z1, DOCKF, DOCKF + 7.6, DARK)

	-- lights: high bays over the aisle, the docks and the van bay (24 above the dock floor)
	local lt = WB.model(m, "Lights")
	for _, p in { { (RACKX[1][2] + RACKX[2][1]) / 2, -820 }, { -679, -798 }, { -654.5, -806 } } do
		R(lt, "Hanger", p[1] - 0.05, p[2] - 0.05, p[1] + 0.05, p[2] + 0.05, DOCKF + 24.4, ROOF - 2.2, DARK)
		local f = WB.disc(lt, "HighBay", V(p[1], 0, p[2]), 1.1, DOCKF + 24.0, DOCKF + 24.4, { color = rgb(214, 218, 222), finish = Build.Finish.Metal })
		local lens = WB.disc(lt, "Lens", V(p[1], 0, p[2]), 0.9, DOCKF + 23.95, DOCKF + 24.0, NEON)
		local _ = f
		lamp(lens, nil, 1.1, 34)
	end
	servicePoint(m, IN.x0 + 4, -806, RAMP.x0, -795, "ForkliftTraining", DOCKF)
	servicePoint(m, VANBAY.x0, -830, VANBAY.x1, -809, "ForkliftPractice", FLOOR)
	return m
end

----------------------------------------------------------------------------------------------------
-- Academy: the rooms on both floors
----------------------------------------------------------------------------------------------------
-- A table: a top on two panel ends, along Z (alongZ) or X.
local function desk(parent, x0, z0, x1, z1, y, h)
	local m = WB.model(parent, "Desk")
	h = h or 3.2
	WB.rect(m, "Top", x0, z0, x1, z1, y + h - 0.2, y + h, OAK)
	local alongZ = (z1 - z0) > (x1 - x0)
	for _, e in { 0, 1 } do
		if alongZ then
			local z = e == 0 and z0 + 0.3 or z1 - 0.5
			WB.rect(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, y, y + h - 0.2, DARK)
		else
			local x = e == 0 and x0 + 0.3 or x1 - 0.5
			WB.rect(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, y, y + h - 0.2, DARK)
		end
	end
	return m
end

-- A monitor on a desk facing `dir` ("W", "E", "N", "S").
local function monitor(parent, x, z, y, dir)
	local alongZ = dir == "W" or dir == "E"
	local w = 1.0
	if alongZ then
		R(parent, "Monitor", x - 0.08, z - w, x + 0.08, z + w, y + 0.6, y + 1.9, DARK)
	else
		R(parent, "Monitor", x - w, z - 0.08, x + w, z + 0.08, y + 0.6, y + 1.9, DARK)
	end
	R(parent, "Stand", x - 0.15, z - 0.15, x + 0.15, z + 0.15, y, y + 0.6, DARK)
end

-- A screen on a wall (dark glass with lettering), on face `face` of a thin board.
local function screen(parent, x0, z0, x1, z1, y0, y1, face, rows)
	local s = R(parent, "Screen", x0, z0, x1, z1, y0, y1, { color = rgb(24, 28, 34), finish = Build.Finish.Glass, reflectance = 0.1 })
	words(s, FACE[face], rows, 40)
	return s
end

-- A classroom poster on a wall whose west face is at xWall (added 2026-12-17): a white sheet in a
-- graphite frame, 3 wide and 4.2 high, centred at (zc, yc); a title band in `band`, a line under
-- the title, five numbered points and the academy's name at the foot. Fixed text sizes, so every
-- line reads the same size. (2026-12-30) With `north`, on a wall facing north: xWall is that wall's z
-- and zc the poster's middle in x.
local BODY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local BODY_B = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local function poster(parent, xWall, zc, yc, band, title, sub, points, north)
	local m = WB.model(parent, "Poster", { Poster = title })
	local w, h = 3.0, 4.2
	local function flat(name, d0, d1, half, y0, y1, look)
		if north then return R(m, name, zc - half, xWall - d1, zc + half, xWall - d0, y0, y1, look) end
		return R(m, name, xWall - d1, zc - half, xWall - d0, zc + half, y0, y1, look)
	end
	flat("Frame", 0, 0.06, w / 2 + 0.08, yc - h / 2 - 0.08, yc + h / 2 + 0.08, GRAPHITED)
	local sheet = flat("Sheet", 0.06, 0.09, w / 2, yc - h / 2, yc + h / 2, { color = rgb(250, 250, 246), finish = { material = Enum.Material.SmoothPlastic } })
	sheet.CanCollide = false
	local gui = Instance.new("SurfaceGui")
	gui.Face = north and FACE.N or FACE.W
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60 -- 180 x 252
	gui.LightInfluence = 0.4
	-- (drawn in layers, the same kinds together: the bands, the discs, then the lettering font by font;
	-- nothing overlaps another layer, so it looks the same with fewer draw calls; 2026-12-17)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	gui.Parent = sheet
	local function block(x, y, bw, bh, colour)
		local f = Instance.new("Frame")
		f.ZIndex = 1
		f.BorderSizePixel = 0
		f.BackgroundColor3 = colour
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(bw, bh)
		f.Parent = gui
		return f
	end
	local function text(parent2, s, x, y, tw, th, size, colour, font, align)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromOffset(x, y)
		l.Size = UDim2.fromOffset(tw, th)
		l.FontFace = font
		l.ZIndex = font == BRAND and 3 or font == BODY and 4 or 5
		l.TextSize = size
		l.TextWrapped = true
		l.Text = s
		l.TextColor3 = colour
		l.TextXAlignment = align or Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Center
		l.Parent = parent2
		return l
	end
	-- (the title and the footer shrink to fit their one line)
	local function fit(l, max)
		l.TextScaled = true
		local k = Instance.new("UITextSizeConstraint")
		k.MaxTextSize = max
		k.Parent = l
	end
	block(0, 0, 180, 54, band)
	fit(text(gui, title, 12, 6, 156, 26, 22, WHITE_T, BRAND), 20)
	text(gui, sub, 12, 32, 156, 16, 11, WHITE_T, BODY)
	for i, s in points do
		local y = 62 + (i - 1) * 34
		local disc = block(12, y + 6, 18, 18, band)
		disc.ZIndex = 2
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = disc
		text(disc, tostring(i), 0, 0, 18, 18, 11, WHITE_T, BODY_B, Enum.TextXAlignment.Center)
		text(gui, s, 36, y, 134, 30, 12, INK_T, BODY)
	end
	block(12, 233, 156, 1, band)
	fit(text(gui, "WESTBRIDGE TRANSPORTATION & LOGISTICS ACADEMY", 12, 237, 156, 9, 8, GREEN_T, BRAND, Enum.TextXAlignment.Center), 8)
	return m
end

-- A ceiling light panel: a glow, and with `range` a light (no shadows; 2026-12-17, as the rooms read
-- too dark with only the lobby's and the lounge's).
local function panel(parent, x, z, y, range, bright)
	local p = WB.rect(parent, "LightPanel", x - 1.0, z - 2.0, x + 1.0, z + 2.0, y - 0.06, y, NEON)
	p.CanCollide = false
	if range then lamp(p, nil, bright or 0.6, range) end
	return p
end

-- The name over an open room's way in, on the lobby's side
local function roomSign(parent, text, y)
	local s = R(parent, "RoomSign", -666.75, -856.6, -666.6, -851.2, y + 9.35, y + 10.55, GREEN)
	words(s, FACE.E, { { text, WHITE_T, 0.12, 0.88 } }, 50)
end

function AC.academy()
	local m = section("Academy")
	local zS = SPLIT - 0.5 -- the partition's north face
	local CH = { FF - 0.9, ROOF - 0.9 } -- ceilings
	local WAYIN = { -858.55, -850.25, 9 } -- the open rooms' way in from the lobby and the hall (z), its height
	for lvl, y0 in { FLOOR, FF } do
		local p = WB.model(m, lvl == 1 and "GroundFloor" or "FirstFloor")
		local y1 = CH[lvl]
		-- (2026-12-30) one open room on each floor, an L round the two small rooms off the lobby: 26.75 x 24.75
		-- north of z -850.25, and 15.75 x 17.75 beside them. The way in from the lobby is 8 wide between its jambs
		-- (it was a corridor 2.5 wide between two rooms).
		local wl = WB.model(p, "Walls")
		wall(wl, "Wall", false, IN.z0, zS, -667.25, -666.75, y0, y1, {
			{ WAYIN[1], WAYIN[2], y0, y0 + WAYIN[3] },
			{ -848.5, -845, y0, y0 + 7.6 },
			{ -839.5, -836, y0, y0 + 7.6 },
		}, LINING)
		wall(wl, "Wall", true, -678.25, -667.25, -850.25, -849.75, y0, y1, {}, LINING)
		wall(wl, "Wall", false, -849.75, zS, -678.25, -677.75, y0, y1, {}, LINING)
		wall(wl, "Wall", true, -677.75, -667.25, -841.75, -841.25, y0, y1, {}, LINING)
		-- door frames (graphite) on every opening
		for _, d in { { -848.5, -845 }, { -839.5, -836 } } do
			R(wl, "DoorHead", -667.3, d[1], -666.7, d[2], y0 + 7.6, y0 + 7.9, GRAPHITED)
		end
		R(wl, "WayInHead", -667.35, WAYIN[1], -666.65, WAYIN[2] + 0.3, y0 + WAYIN[3] - 0.3, y0 + WAYIN[3], GRAPHITED)
		for _, z in { WAYIN[1], WAYIN[2] } do
			R(wl, "WayInJamb", -667.35, z, -666.65, z + 0.3, y0, y0 + WAYIN[3] - 0.3, GRAPHITED)
		end
		-- what carries the floor (or the roof) over the open room: two steel beams under the ceiling, no
		-- columns. One spans from the west wall's pier between two windows to the lobby's wall; one runs on
		-- from the small rooms' wall to the west wall.
		local bm = WB.model(p, "Beams")
		R(bm, "Beam", IN.x0, -861, -667.25, -860, y1 - 1.2, y1, GRAPHITE)
		R(bm, "Beam", IN.x0, -850.5, -678.25, -849.5, y1 - 1.2, y1, GRAPHITE)
		-- floors: one floor all over the open room; tile in the restrooms, carpet in the offices
		local fl = WB.model(p, "Floors")
		local room = ROOM_FLOORS[AC.ROOM_FLOOR]
		WB.rect(fl, room.name, IN.x0, IN.z0, -667.25, -850.25, y0, y0 + 0.04, room.look)
		WB.rect(fl, room.name, IN.x0, -850.25, -678.25, zS, y0, y0 + 0.04, room.look)
		WB.rect(fl, room.name, -667.25, WAYIN[1] + 0.3, -666.75, WAYIN[2], y0, y0 + 0.04, room.look)
		WB.rect(fl, lvl == 1 and "Tile" or "Carpet", -677.75, -849.75, -667.25, zS, y0, y0 + 0.04, lvl == 1 and TILE or CARPET)
		-- light panels
		local lp = WB.model(p, "LightPanels")
		-- lit: four in the open room; upstairs the two offices; two
		-- more in the reception; and over the stair (which lights the landing with the lounge's light; a
		-- third there washed it out). 15 lights in the rooms on both floors, none casting a shadow. The open
		-- rooms' reach 24, so the floor and its dust read into the corners; upstairs is dimmer, as the
		-- downstairs lights reach it too (2026-12-31, set by eye in Play).
		local lit = lvl == 1 and 0.9 or 0.6
		for _, x in { -688, -680, -672 } do
			panel(lp, x, -868, y1, x == -680 and 24 or nil, lit)
			panel(lp, x, -855.2, y1, x ~= -680 and 24 or nil, lit)
		end
		for _, x in { -689, -683 } do panel(lp, x, -841, y1, x == -683 and 24 or nil, lit) end
		panel(lp, -672.5, -846, y1, lvl == 2 and 11 or nil)
		panel(lp, -672.5, -837, y1, lvl == 2 and 11 or nil)
		for _, z in { -859, -848, -838 } do panel(lp, -657, z, y1, lvl == 1 and z ~= -848 and 18 or nil) end
		if lvl == 2 then panel(lp, -655, -870.5, y1, 30) end
	end
	local gf, ff = m.GroundFloor, m.FirstFloor
	local Y0, Y1 = FLOOR, FF

	-- ground floor: the lobby and the enrollment counter
	local lb = WB.model(gf, "Lobby")
	-- (2026-12-30: 2.1 further north with its sign, so the way past its end into the open room is 8 wide too;
	-- its ServicePoint stays, as the course, the deliveries and the messages have it)
	local CZ = -2.1
	local ct = WB.model(lb, "EnrollmentCounter")
	-- (its low end's front and body stop under the low top; they stood 0.5 up through it)
	for _, z in { { -864.5, -859, 3.3 }, { -859, -856, 2.6 } } do
		WB.rect(ct, "Front", -662, z[1] + CZ, -661.4, z[2] + CZ, Y0, Y0 + z[3], GRAPHITE)
		WB.rect(ct, "Body", -664, z[1] + CZ, -662, z[2] + CZ, Y0, Y0 + z[3], LINING)
	end
	WB.rect(ct, "Top", -664.2, -864.7 + CZ, -660.8, -859 + CZ, Y0 + 3.3, Y0 + 3.5, OAK)
	WB.rect(ct, "LowTop", -664.2, -859 + CZ, -660.8, -855.8 + CZ, Y0 + 2.6, Y0 + 2.8, OAK) -- the lower, accessible end
	WB.rect(ct, "GreenEdge", -661.45, -864.5 + CZ, -661.3, -856 + CZ, Y0 + 2.2, Y0 + 2.6, GREEN)
	for _, z in { -863, -860.5 } do monitor(ct, -663, z + CZ, Y0 + 3.5, "E") end
	station(ct, "EnrollmentCounter", 1, "Academy")
	K.chair(ct, V(-665.5, Y0, -861.5 + CZ), V(1, 0, 0))
	local en = R(lb, "EnrollmentSign", -666.75, -865 + CZ, -666.6, -855 + CZ, Y0 + 9.2, Y0 + 12.4, GREEN)
	words(en, FACE.E, { { "ENROLLMENT", WHITE_T, 0.08, 0.6 }, { "FORKLIFT · CLASS B · CLASS A", WHITE_T, 0.64, 0.92 } }, 40)
	logo(lb, V(-666.7, Y0 + 6.6, -860 + CZ), V(1, 0, 0), 2.6)
	servicePoint(gf, -660.5, -864.5, -656, -856, "Enrollment", Y0)
	-- the waiting area by the east windows (clear of the van-bay door), plants; the course board on
	-- the partition
	prop(lb, "Sofa", V(-649.8, Y0, -843), V(-1, 0, 0), nil, "solid")
	prop(lb, "Armchair", V(-656.5, Y0, -845.5), V(1, 0, 0), nil, "solid")
	prop(lb, "Armchair", V(-656.5, Y0, -840.5), V(1, 0, 0), nil, "solid")
	WB.rect(lb, "LowTable", -654, -845, -652, -841, Y0, Y0 + 1.4, OAK)
	prop(lb, "HousePlant", V(-649.6, Y0, -859.6), V(0, 0, 1), nil, "soft")
	prop(lb, "HousePlant", V(-649.6, Y0, -834.4), V(0, 0, 1), nil, "soft")
	local cb = R(lb, "CourseBoard", -666.2, zS - 0.15 + 0.0, -659.4, zS, Y0 + 3.4, Y0 + 9.8, GREEN)
	words(cb, FACE.N, {
		{ "COURSES", WHITE_T, 0.05, 0.22 },
		{ "Certified Forklift Operator", WHITE_T, 0.28, 0.42, align = Enum.TextXAlignment.Left },
		{ "Class B · box truck", WHITE_T, 0.46, 0.6, align = Enum.TextXAlignment.Left },
		{ "Class A · day cab and 28-ft pup", WHITE_T, 0.64, 0.78, align = Enum.TextXAlignment.Left },
		{ "Cargo van · first steps", WHITE_T, 0.82, 0.95, align = Enum.TextXAlignment.Left },
	}, 50)
	local ws = R(lb, "DoorSign", -658, zS - 0.12, -652, zS, Y0 + 10, Y0 + 11.4, GREEN)
	words(ws, FACE.N, { { "TRAINING WAREHOUSE", WHITE_T, 0.1, 0.9 } }, 50)
	local ll = R(lb, "LobbyLight", -658, -852, -656, -848, CH[1] - 0.08, CH[1], NEON)
	lamp(ll, Enum.NormalId.Bottom, 0.9, 22)

	-- the classroom, which doubles as the briefing room (Julie, 2026-12-30: "downstairs i would make the classroom
	-- only (could double as a breifing room), upstairs should be the break room"): two rows of four at the forklift
	-- class's two desks, facing the one screen on the lobby's wall; 6 clear between everything, all the way round.
	local cr = WB.model(gf, "Classroom")
	roomSign(cr, "CLASSROOM", Y0)
	screen(cr, -667.45, -868.7, -667.25, -858.8, Y0 + 3.8, Y0 + 9.6, "W", { { "TODAY'S BRIEFING", WHITE_T, 0.08, 0.26 }, { "Pre-trip inspection · the walk-round", WHITE_T, 0.34, 0.5 }, { "Pad: straight-line and offset backing", WHITE_T, 0.56, 0.72 }, { "Docks: coupling, backing, load securement", WHITE_T, 0.78, 0.94 } })
	WB.rect(cr, "Lectern", -668.7, -871.3, -667.5, -869.9, Y0, Y0 + 3.8, OAK)
	for _, x in { -675.9, -685.95 } do
		desk(cr, x, -868.9, x + 2.2, -856.5, Y0)
		for k = 0, 3 do prop(cr, "CateringConferenceChair", V(x - 0.95, Y0, -867.2 + k * 3), V(1, 0, 0), nil, "soft") end
	end
	station(cr, "Classroom", 1, "Academy", { Room = "Classroom" })
	servicePoint(gf, IN.x0 + 1, IN.z0 + 1, -668, -863, "Briefing", Y0)
	servicePoint(gf, IN.x0 + 1, -862.4, -668, -851, "ForkliftClass", Y0)
	-- posters on the restrooms' wall, facing the room: the walk-round, securing a load, the big trucks' blind spots
	local TEAL = rgb(0, 104, 74)
	poster(cr, -850.25, -676.2, Y0 + 6.4, TEAL, "PRE-TRIP INSPECTION", "Walk round before every trip", {
		"Lights, reflectors and turn signals", "Tires: tread, pressure and damage", "Brakes, air lines and gauges", "Fifth wheel locked, no gap", "Mirrors, glass and wipers" }, true)
	poster(cr, -850.25, -672.75, Y0 + 6.4, rgb(30, 76, 140), "CARGO SECUREMENT", "Before you roll, and on the road", {
		"Block, brace or tie down every load", "Tiedown limits: at least half the load's weight", "Enough tiedowns for the load's length", "Recheck within the first 50 miles", "Then every 3 hours or 150 miles" }, true)
	poster(cr, -850.25, -669.3, Y0 + 6.4, rgb(196, 120, 20), "TRUCK BLIND SPOTS", "Big vehicles can't see everyone", {
		"In front: up to 20 feet", "Behind: up to 30 feet", "Both sides, the right one widest", "Can't see the mirrors? The driver can't see you", "Wide right turns: never squeeze in" }, true)
	-- the south-west end, the driving practice: a desk of four computers under the west window, and the driving
	-- simulator in the corner, under the city route's screen
	local dc = WB.model(cr, "DrivingPractice")
	desk(dc, -693.9, -849.2, -691.5, -834.6, Y0)
	for k = 0, 3 do
		local z = -847.15 + k * 3.5
		monitor(dc, -693.2, z, Y0 + 3.2, "E")
		prop(dc, "CateringConferenceChair", V(-690.5, Y0, z), V(-1, 0, 0), nil, "soft")
	end
	-- (its back to the warehouse's wall; the angled left-hand screen stays inside the restrooms' wall)
	local sim = WB.model(dc, "DrivingSimulator")
	local SX = -682.1
	local sf = CFrame.new(SX, Y0, zS) * CFrame.Angles(0, math.pi, 0) -- (z: out from the wall)
	K.chair(sim, V(SX, Y0, zS - 3), V(0, 0, 1))
	Build.part(sim, "Wheel", V(0.2, 1.6, 1.6), sf * CFrame.new(0, 3.6, 1.6) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.rad(20)), { color = rgb(26, 26, 28), shape = CYL })
	for _, a in { -1, 0, 1 } do
		Build.part(sim, "SimScreen", V(2.6, 1.6, 0.12), sf * CFrame.new(a * 2.6, 5.2, 0.4 + math.abs(a) * 0.4) * CFrame.Angles(0, -a * 0.5, 0), { color = rgb(40, 70, 110), finish = { material = Enum.Material.Neon }, shadow = false })
	end
	WB.rect(sim, "Desk", SX - 2.5, zS - 1.4, SX + 2.5, zS, Y0, Y0 + 3.2, DARK)
	screen(dc, -688, zS - 0.2, -678.8, zS, Y0 + 6.8, Y0 + 11.8, "N", { { "CLASS A · CITY ROUTE", WHITE_T, 0.08, 0.26 }, { "Gate 2 · Commerce Way · the Service Road", WHITE_T, 0.34, 0.5 }, { "Gateway Drive · the Loop · back to gate 2", WHITE_T, 0.56, 0.72 }, { "Right turns: wait for the whole street", WHITE_T, 0.78, 0.94 } })
	station(sim, "DrivingSimulator", 1, "Academy")
	station(dc, "Classroom", 2, "Academy", { Room = "Classroom" })
	servicePoint(gf, IN.x0 + 1, -849, -679, -834, "DrivingClass", Y0)
	-- the forklift wall, on the restrooms' west wall: the safety screen between its two posters
	local fc = WB.model(cr, "ForkliftWall")
	screen(fc, -678.45, -846.4, -678.25, -838.5, Y0 + 4.2, Y0 + 8.8, "W", { { "FORKLIFT SAFETY", WHITE_T, 0.08, 0.28 }, { "The load center and the stability triangle", WHITE_T, 0.36, 0.56 }, { "Forks low, tilt back, look where you travel", WHITE_T, 0.64, 0.84 } })
	poster(fc, -678.25, -848.3, Y0 + 6.4, rgb(196, 30, 40), "FORKLIFT SAFETY", "Certified operators only", {
		"Inspect the truck before each shift", "Seat belt on, every time", "Forks low, mast tilted back", "Horn at doors and blind corners", "No passengers, no riders" })
	poster(fc, -678.25, -836.6, Y0 + 6.4, rgb(196, 120, 20), "LOAD CAPACITY", "Know the limit before you lift", {
		"Read the data plate first", "Ratings assume a 24-inch load center", "Keep the load low, against the backrest", "On ramps, the load faces uphill", "Never travel with the load raised" })
	station(fc, "Classroom", 3, "Academy", { Room = "Classroom" })
	-- the restrooms (two, both accessible)
	local wc = WB.model(gf, "Restrooms")
	for i, z in { { -849.5, -841.6 }, { -841.4, -833 } } do
		prop(wc, "SawyerToilet", V(-676, Y0, z[1] + 2), V(1, 0, 0), nil, "solid")
		prop(wc, "SawyerVanity", V(-671, Y0, z[1] + 1.2), V(0, 0, 1), nil, "solid")
		WB.rect(wc, "GrabBar", -677.7, z[1] + 1, -677.55, z[1] + 4, Y0 + 2.8, Y0 + 3.0, STEEL)
		local s = R(wc, "Sign", -666.7, (i == 1 and -848.5 or -839.5) - 1.2, -666.6, (i == 1 and -848.5 or -839.5) - 0.2, Y0 + 5, Y0 + 6.2, { color = rgb(40, 92, 168) })
		words(s, FACE.E, { { "RESTROOM", WHITE_T, 0.1, 0.9 } }, 60)
	end

	-- first floor: the staff break room. On the warehouse's wall the kitchenette (the Office Park's design) and the
	-- vending machine; the two tables by the west windows; a counter with four chairs at the north windows (one of
	-- the driving class's desks); a sofa and two armchairs round a low table in the window corner
	local bk = WB.model(ff, "BreakRoom")
	roomSign(bk, "BREAK ROOM", Y1)
	local kt = WB.model(bk, "Kitchenette")
	local KX0, KX1 = -693.9, -682
	WB.rect(kt, "Kick", KX0 + 2, zS - 2.45, KX1, zS, Y1, Y1 + 0.4, DARK)
	WB.rect(kt, "Body", KX0 + 2, zS - 2.6, KX1, zS, Y1 + 0.4, Y1 + 3.1, LINING)
	WB.rect(kt, "FridgeBay", KX0, zS - 0.2, KX0 + 2, zS, Y1, Y1 + 3.1, LINING)
	WB.rect(kt, "Top", KX0, zS - 2.7, KX1, zS, Y1 + 3.1, Y1 + 3.3, OAK)
	for x = KX0 + 4.45, KX1 - 2, 2.45 do -- the doors' joints
		R(kt, "Joint", x, zS - 2.62, x + 0.05, zS - 2.6, Y1 + 0.5, Y1 + 3.0, deco(rgb(150, 150, 146)))
	end
	prop(kt, "CateringMiniFridge", V(KX0 + 1, Y1, zS - 1.8), V(0, 0, -1), nil, "solid")
	R(kt, "Basin", -689.6, zS - 2.1, -687.8, zS - 0.6, Y1 + 3.26, Y1 + 3.31, { color = STEEL.color, finish = STEEL.finish, collide = false, shadow = false })
	prop(kt, "TradeFaucet", V(-688.7, Y1 + 3.3, zS - 0.45), V(0, 0, -1), nil, "tiny")
	prop(kt, "TCCoffeeBrewer", V(-685.8, Y1 + 3.3, zS - 1.1), V(0, 0, -1), 0.75, "tiny")
	prop(kt, "CateringMicrowave", V(-683.4, Y1 + 3.3, zS - 1.2), V(0, 0, -1), nil, "tiny")
	WB.rect(kt, "WallCabinets", KX0, zS - 1.3, KX1, zS, Y1 + 6.2, Y1 + 8.6, LINING)
	for x = KX0 + 2.38, KX1 - 1, 2.38 do
		R(kt, "Joint", x, zS - 1.32, x + 0.05, zS - 1.3, Y1 + 6.3, Y1 + 8.5, deco(rgb(150, 150, 146)))
	end
	WB.rect(kt, "Splashback", KX0, zS - 0.04, KX1, zS, Y1 + 3.3, Y1 + 6.2, TILE)
	-- (the library's machine; pushed back to the wall by its own depth)
	local vm = prop(bk, "TCVendingMachine", V(-680.1, Y1, zS - 1.8), V(0, 0, -1), nil, "solid")
	if vm then
		local c, sz = vm:GetBoundingBox()
		vm:PivotTo(CFrame.new(0, 0, zS - 0.05 - (c.Position.Z + sz.Z / 2)) * vm:GetPivot())
	end
	for _, z in { -854.9, -843.6 } do prop(bk, "DiningSet", V(-691.2, Y1, z), V(0, 0, 1), nil, "solid") end
	desk(bk, -693.9, -874.9, -679.3, -872.5, Y1)
	for k = 0, 3 do prop(bk, "CateringConferenceChair", V(-691.85 + k * 3.5, Y1, -871.5), V(0, 0, -1), nil, "soft") end
	local st = WB.model(bk, "Seating")
	WB.rect(st, "Rug", -674.2, -872, -667.4, -864.2, Y1 + 0.04, Y1 + 0.1, { color = rgb(122, 140, 128), finish = { material = Enum.Material.Fabric } })
	prop(st, "Sofa", V(-670.6, Y1 + 0.04, -873.4), V(0, 0, 1), nil, "solid")
	WB.rect(st, "LowTable", -672.5, -870.3, -668.7, -868.6, Y1 + 0.1, Y1 + 1.4, OAK)
	for _, x in { -672.3, -669.1 } do prop(st, "Armchair", V(x, Y1 + 0.1, -865.4), V(0, 0, -1), nil, "solid") end
	prop(st, "HousePlant", V(-676.4, Y1, -873.7), V(0, 0, 1), nil, "soft")
	prop(st, "HousePlant", V(-668.6, Y1, -861.9), V(-1, 0, 0), nil, "soft")
	-- the notice board on the offices' wall
	local nb = WB.model(bk, "NoticeBoard")
	R(nb, "Frame", -676.1, -850.35, -669.9, -850.25, Y1 + 4.5, Y1 + 8.3, OAK)
	local cork = R(nb, "Cork", -675.9, -850.38, -670.1, -850.35, Y1 + 4.7, Y1 + 8.1, deco(rgb(190, 150, 104)))
	words(cork, FACE.N, { { "STAFF NOTICES", INK_T, 0.05, 0.2 } }, 50)
	for _, n in {
		{ -675.6, -673.9, 4.95, 7.1, "PLEASE", "WASH", "YOUR CUP" },
		{ -673.6, -672.0, 5.3, 7.2, "FRIDGE", "EMPTIED", "FRIDAYS" },
		{ -671.7, -670.3, 5.0, 7.0, "PUSH IN", "YOUR", "CHAIR" },
	} do
		local note = R(nb, "Note", n[1], -850.4, n[2], -850.38, Y1 + n[3], Y1 + n[4], deco(rgb(250, 250, 244)))
		words(note, FACE.N, { { n[5], INK_T, 0.12, 0.36, font = BODY_B }, { n[6], INK_T, 0.38, 0.62, font = BODY_B }, { n[7], INK_T, 0.64, 0.88, font = BODY_B } }, 60)
	end
	servicePoint(ff, IN.x0 + 3, -849, -679, -835.5, "BreakRoom", Y1)
	-- the instructors' offices
	local of = WB.model(ff, "Offices")
	for i, z in { { -849.5, -841.6 }, { -841.4, -833 } } do
		local o = WB.model(of, "Office" .. i)
		desk(o, -676.5, z[1] + 1, -673.5, z[1] + 6.5, Y1)
		monitor(o, -676, z[1] + 3.8, Y1 + 3.2, "E")
		K.chair(o, V(-672, Y1, z[1] + 3.8), V(-1, 0, 0))
		WB.rect(o, "Cabinet", -669.5, z[2] - 2.6, -667.3, z[2] - 0.4, Y1, Y1 + 4.2, { color = rgb(190, 194, 198), finish = Build.Finish.Metal })
		prop(o, "HousePlant", V(-676.5, Y1, z[2] - 1.2), V(0, 0, 1), nil, "soft")
		station(o, "InstructorOffice", i, "Academy")
		local s = R(of, "Sign", -666.7, (i == 1 and -848.5 or -839.5) - 1.4, -666.6, (i == 1 and -848.5 or -839.5) - 0.2, Y1 + 5, Y1 + 6.2, GREEN)
		words(s, FACE.E, { { "INSTRUCTORS", WHITE_T, 0.1, 0.9 } }, 60)
	end
	-- the first-floor lounge at the stair: armchairs, a plant, the day's board
	local lo = WB.model(ff, "Lounge")
	prop(lo, "Armchair", V(-660, Y1, -837), V(0, 0, -1), nil, "solid")
	prop(lo, "Armchair", V(-655.5, Y1, -837), V(0, 0, -1), nil, "solid")
	prop(lo, "HousePlant", V(-650, Y1, -834.5), V(0, 0, 1), nil, "soft")
	local db = R(lo, "DayBoard", -664, zS - 0.12, -658, zS, Y1 + 3.6, Y1 + 8.4, GREEN)
	words(db, FACE.N, { { "TODAY", WHITE_T, 0.06, 0.3 }, { "Pad · Docks · Inspection · City route", WHITE_T, 0.4, 0.86 } }, 50)
	local fl2 = R(lo, "LoungeLight", -658, -852, -656, -848, CH[2] - 0.08, CH[2], NEON)
	lamp(fl2, Enum.NormalId.Bottom, 0.9, 22)
	return m
end

----------------------------------------------------------------------------------------------------
-- Yard: markings, the inspection and securement bay, the skills pad, the fleet shed, lights, signs
----------------------------------------------------------------------------------------------------
-- A lamp post on the yard: a tall pole, an arm and a flood head shining down.
local function floodPole(parent, x, z, armDir)
	local m = WB.model(parent, "FloodPole")
	R(m, "Base", x - 0.7, z - 0.7, x + 0.7, z + 0.7, 0, 1.2, PLINTH)
	R(m, "Pole", x - 0.25, z - 0.25, x + 0.25, z + 0.25, 1.2, 24, DARK)
	local tip = V(x, 23.6, z) + armDir * 3
	rod(m, "Arm", V(x, 23.6, z), tip, 0.25, DARK)
	local head = R(m, "Head", tip.X - 0.8, tip.Z - 0.8, tip.X + 0.8, tip.Z + 0.8, 23.1, 23.5, DARK)
	local lens = R(m, "Lens", tip.X - 0.7, tip.Z - 0.7, tip.X + 0.7, tip.Z + 0.7, 23.04, 23.1, NEON)
	lens:AddTag("WestbridgeNightLight")
	local _ = head
	lamp(lens, Enum.NormalId.Bottom, 1.4, 44)
	return m
end

function AC.yard()
	local m = section("Yard")
	local mk = WB.model(m, "Markings")
	-- the docks' guide lines (yellow), 32 long, beyond the wheel guides
	for _, c in DOCKS do
		for _, s in { -1, 1 } do paint(mk, V(c + s * 5.2, 0, B.z1 + 12), V(c + s * 5.2, 0, B.z1 + 44), 0.4, YPAINT) end
	end
	-- one way: in at gate 2 (north half), south through the inspection lane, the shed, north up the
	-- return lane, out at gate 2 (south half)
	arrow(mk, V(-606, 0, -777), V(-1, 0, 0))
	arrow(mk, V(-614, 0, -763), V(1, 0, 0))
	local gIn = (GATE2.z0 + GATE2.z1) / 2 -- the inbound half is north of this
	for _, z in { -700, -650, -600 } do arrow(mk, V(-635, 0, z), V(0, 0, 1)) end
	for _, z in { -540, -620, -715 } do arrow(mk, V(-653.5, 0, z), V(0, 0, -1)) end
	arrow(mk, V(-626, 0, -540), V(-1, 0, 0))
	-- the inspection lane's edges and the return lane's edges
	for _, x in { INSPECT.x0, INSPECT.x1 } do paint(mk, V(x, 0, INSPECT.z0 - 6), V(x, 0, INSPECT.z1 + 6), 0.4) end
	floorWords(mk, V(-635, 0, INSPECT.z0 - 4), V(0, 0, 1), 12, 2.6, "INSPECTION LANE")
	paint(mk, V(RETURN.x1, 0, PAD.z0 + 2), V(RETURN.x1, 0, INSPECT.z0 - 8), 0.4)
	paint(mk, V(RETURN.x1, 0, INSPECT.z1 + 8), V(RETURN.x1, 0, RETURN.z1 - 6), 0.4)
	paint(mk, V(RETURN.x0, 0, PAD.z1), V(RETURN.x0, 0, RETURN.z1 - 6), 0.4)
	floorWords(mk, V(-653.5, 0, -530), V(0, 0, -1), 11, 2.4, "RETURN LANE")
	-- the holding points (section 5 of the plan): inside gate 2 (the pup's front at x -639), in the
	-- return lane (its front at z -688); gate 2's line and box cover only the inbound half
	paint(mk, V(-639.5, 0, GATE2.z0 + 1), V(-639.5, 0, gIn - 0.5), 0.8)
	floorWordsSet(mk, V(-1, 0, 0), { { at = V(-620, 0, (GATE2.z0 + gIn) / 2), w = 9, h = 2.4, text = "ONE WAY · 5 MPH" }, { at = V(-636.5, 0, (GATE2.z0 + gIn) / 2), w = 9, h = 2, text = "WAIT HERE" } })
	station(R(mk, "HoldingPoint", -639.5, GATE2.z0 + 1, -598, gIn - 0.5, Y, Y + 6, GHOST), "HoldingPoint", 1, "Yard", { Waits = "while a truck docks" })
	paint(mk, V(RETURN.x0 + 1, 0, -688.5), V(RETURN.x1 - 1, 0, -688.5), 0.8)
	floorWords(mk, V(-653.5, 0, -685.5), V(0, 0, -1), 6, 2, "WAIT HERE")
	station(R(mk, "HoldingPoint", RETURN.x0, -688.5, RETURN.x1, -660, Y, Y + 6, GHOST), "HoldingPoint", 2, "Yard", { Waits = "while a truck comes in or docks" })
	for _, p in mk:GetChildren() do if p.Name == "HoldingPoint" then p.CanQuery = false end end

	-- the skills pad: the two lanes' lines, cones along them, the start line 4 inside the north end,
	-- the stop bars at the south end
	local pd = WB.model(m, "SkillsPad")
	for _, x in { LANES[1][1], LANES[1][2], LANES[2][2] } do paint(pd, V(x, 0, LANE_Z[1]), V(x, 0, LANE_Z[2]), 0.4) end
	paint(pd, V(LANES[1][1], 0, PAD.z0 + 4), V(LANES[2][2], 0, PAD.z0 + 4), 0.8)
	floorWordsSet(pd, V(0, 0, 1), { { at = V(-677, 0, PAD.z0 + 6.5), w = 10, h = 2, text = "START" }, { at = V(-677, 0, PAD.z0 + 2), w = 14, h = 2.2, text = "SKILLS PAD" } })
	local laneWords = {}
	for i, ln in LANES do
		paint(pd, V(ln[1] + 0.5, 0, LANE_Z[2] - 1), V(ln[2] - 0.5, 0, LANE_Z[2] - 1), 0.8)
		table.insert(laneWords, { at = V((ln[1] + ln[2]) / 2, 0, LANE_Z[1] + 4), w = 9, h = 2.2, text = ln[3] }) -- read from the start, like START
		station(R(pd, "Lane", ln[1], LANE_Z[1], ln[2], LANE_Z[2], Y, Y + 6, GHOST), "PadLane", i, "Yard", { Exercise = i == 1 and "Straight-line backing" or "Offset backing (both lanes)" })
	end
	floorWordsSet(pd, V(0, 0, 1), laneWords)
	for _, p in pd:GetChildren() do if p.Name == "Lane" then p.CanQuery = false end end
	local cones = WB.model(pd, "Cones")
	for _, x in { LANES[1][1] - 0.9, LANES[1][2], LANES[2][2] + 0.9 } do
		for z = LANE_Z[1], LANE_Z[2] + 0.1, 13.4 do
			prop(cones, "AcademyCone", V(x, Y, z), V(0, 0, 1), nil, "soft")
		end
	end

	-- the inspection and securement bay: a steel canopy on nine columns over the inspection lane and
	-- the securement station, green fascias, two lights
	local ib = WB.model(m, "InspectionBay")
	local ch = 18.4
	for _, x in { -645.5, -624.5, -599 } do
		for _, z in { INSPECT.z0 + 0.5, (INSPECT.z0 + INSPECT.z1) / 2, INSPECT.z1 - 0.5 } do
			R(ib, "Column", x - 0.5, z - 0.5, x + 0.5, z + 0.5, Y, ch - 1.4, DARK)
			R(ib, "BasePlate", x - 0.8, z - 0.8, x + 0.8, z + 0.8, Y, Y + 0.3, DARK)
			R(ib, "Guard", x - 0.75, z - 0.75, x + 0.75, z + 0.75, Y + 0.3, Y + 3.6, SAFETY)
		end
	end
	for _, z in { INSPECT.z0 + 0.5, (INSPECT.z0 + INSPECT.z1) / 2, INSPECT.z1 - 0.5 } do
		R(ib, "Beam", -646.2, z - 0.4, -598.4, z + 0.4, ch - 1.4, ch, DARK)
	end
	R(ib, "Roof", -646.6, INSPECT.z0 - 0.6, -598.2, INSPECT.z1 + 0.6, ch, ch + 0.5, { color = rgb(176, 180, 184), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } })
	for _, z in { INSPECT.z0 - 0.6, INSPECT.z1 + 0.3 } do
		local f = R(ib, "Fascia", -646.6, z, -598.2, z + 0.3, ch - 0.6, ch + 1.4, GREEN)
		local face = z < -640 and "N" or "S"
		-- (seen from the north the lettering's left is east; from the south, west)
		words(f, FACE[face], { { "INSPECTION LANE", WHITE_T, 0.12, 0.88, x0 = face == "N" and 0.56 or 0.02, x1 = face == "N" and 0.98 or 0.44 }, { "CARGO SECUREMENT", WHITE_T, 0.12, 0.88, x0 = face == "N" and 0.02 or 0.56, x1 = face == "N" and 0.44 or 0.98 } }, 30)
	end
	for _, x in { -635, -611 } do
		local f = R(ib, "LightPanel", x - 1, -640, x + 1, -636, ch - 1.5, ch - 1.4, NEON)
		lamp(f, Enum.NormalId.Bottom, 1.2, 26)
		f:AddTag("WestbridgeNightLight")
	end
	station(R(ib, "InspectionLane", INSPECT.x0, INSPECT.z0, INSPECT.x1, INSPECT.z1, Y, Y + 6, GHOST), "InspectionLane", 1, "Yard")
	ib.InspectionLane.CanQuery = false
	servicePoint(ib, INSPECT.x0, INSPECT.z0, INSPECT.x1, INSPECT.z1, "Inspection", Y)
	-- the walk-round's points, painted round the lane
	for _, z in { INSPECT.z0 + 8, INSPECT.z1 - 8 } do
		for _, x in { INSPECT.x0 + 1.4, INSPECT.x1 - 1.4 } do WB.disc(ib, "WalkRoundSpot", V(x, 0, z), 0.8, Y, Y + 0.03, YPAINT) end
	end

	-- the static flatbed deck (a 33-ft trailer on its landing gear) with a practice load, the gear rack
	local fb = WB.model(ib, "FlatbedDeck", { Operational = false })
	local dx0, dx1, dz0, dz1, dy = DECK.x0, DECK.x1, DECK.z0, DECK.z1, 4.6
	R(fb, "Deck", dx0, dz0, dx1, dz1, dy - 0.4, dy, { color = rgb(150, 112, 78), finish = Build.Finish.Hardwood })
	for _, x in { dx0, dx1 - 0.3 } do R(fb, "SideRail", x, dz0, x + 0.3, dz1, dy - 1.0, dy - 0.05, DARK) end
	for _, x in { dx0 + 2.2, dx1 - 2.8 } do R(fb, "MainBeam", x, dz0 + 0.5, x + 0.6, dz1, dy - 2.1, dy - 0.4, DARK) end
	for z = dz0 + 2, dz1 - 1, 3 do -- stake pockets and rub rail
		for _, x in { dx0 - 0.05, dx1 - 0.1 } do R(fb, "StakePocket", x, z - 0.2, x + 0.15, z + 0.2, dy - 0.9, dy - 0.3, STEEL) end
	end
	R(fb, "Bulkhead", dx0, dz0, dx1, dz0 + 0.4, dy, dy + 5.2, DARK)
	for x = dx0 + 1.2, dx1 - 1, 1.4 do R(fb, "BulkheadBar", x - 0.08, dz0 + 0.4, x + 0.08, dz0 + 0.5, dy, dy + 5.0, STEEL) end
	R(fb, "KingpinPlate", dx0 + 1, dz0, dx1 - 1, dz0 + 5, dy - 1.2, dy - 0.4, DARK)
	for _, x in { dx0 + 2.5, dx1 - 2.5 } do -- the landing gear
		R(fb, "Leg", x - 0.25, dz0 + 8.8, x + 0.25, dz0 + 9.3, Y + 0.3, dy - 2.1, DARK)
		R(fb, "SandShoe", x - 0.6, dz0 + 8.4, x + 0.6, dz0 + 9.7, Y, Y + 0.3, DARK)
	end
	R(fb, "GearCrank", dx1 - 2.6, dz0 + 8.9, dx1 - 0.6, dz0 + 9.1, dy - 3.0, dy - 2.8, DARK)
	for _, z in { dz1 - 8.2, dz1 - 4.6 } do -- the tandem axles, dual wheels
		R(fb, "Axle", dx0 + 0.8, z - 0.2, dx1 - 0.8, z + 0.2, Y + 1.5, Y + 1.9, DARK)
		for _, x in { dx0 + 0.5, dx0 + 1.45, dx1 - 1.45, dx1 - 0.5 } do
			Build.part(fb, "Tyre", V(0.85, 3.4, 3.4), CFrame.new(x, Y + 1.7, z), { color = rgb(26, 26, 28), finish = { material = Enum.Material.Rubber }, shape = CYL })
		end
		for _, x in { dx0 + 0.04, dx1 - 0.04 } do
			Build.part(fb, "Hub", V(0.1, 1.8, 1.8), CFrame.new(x, Y + 1.7, z), { color = rgb(196, 200, 204), finish = Build.Finish.Metal, shape = CYL, shadow = false })
		end
	end
	for _, x in { dx0 + 0.3, dx1 - 2.3 } do R(fb, "MudFlap", x, dz1 - 2.2, x + 2, dz1 - 2.1, Y + 0.5, Y + 3.2, RUBBER) end
	for _, x in { dx0 + 0.5, dx1 - 1.3 } do R(fb, "TailLight", x, dz1, x + 0.8, dz1 + 0.06, dy - 1.0, dy - 0.5, { color = rgb(210, 30, 30), finish = { material = Enum.Material.Neon }, shadow = false }) end
	-- the load: two crates, a lumber bundle and a steel coil in its cradle, each strapped
	local STRAP = { color = rgb(234, 188, 34), finish = { material = Enum.Material.Fabric }, collide = false, shadow = false }
	local loads = {
		{ dz0 + 2.0, dz0 + 6.5, 4.2, { color = rgb(170, 136, 92), finish = Build.Finish.Wood } },
		{ dz0 + 8.0, dz0 + 12.5, 3.6, { color = rgb(176, 142, 98), finish = Build.Finish.Wood } },
		{ dz0 + 14.5, dz0 + 26.5, 2.6, { color = rgb(222, 196, 150), finish = { material = Enum.Material.WoodPlanks } } },
	}
	for _, ld in loads do
		R(fb, "Load", dx0 + 0.9, ld[1], dx1 - 0.9, ld[2], dy, dy + ld[3], ld[4])
		local zc = (ld[1] + ld[2]) / 2
		for _, dz in (ld[2] - ld[1] > 6) and { -4, 0, 4 } or { -1, 1 } do
			R(fb, "Strap", dx0 + 0.75, zc + dz - 0.2, dx1 - 0.75, zc + dz + 0.2, dy + ld[3], dy + ld[3] + 0.04, STRAP)
			for _, x in { dx0 + 0.75, dx1 - 0.79 } do R(fb, "Strap", x, zc + dz - 0.2, x + 0.04, zc + dz + 0.2, dy - 0.8, dy + ld[3], STRAP) end
		end
	end
	local coilZ = dz1 - 3
	R(fb, "CoilCradle", dx0 + 2, coilZ - 1.6, dx1 - 2, coilZ + 1.6, dy, dy + 0.6, PALLET)
	Build.part(fb, "SteelCoil", V(3.0, 3.8, 3.8), CFrame.new((dx0 + dx1) / 2, dy + 2.4, coilZ), { color = rgb(160, 166, 172), finish = Build.Finish.Metal, shape = CYL, reflectance = 0.1 })
	for _, dx in { -0.6, 0.6 } do
		R(fb, "Chain", (dx0 + dx1) / 2 + dx - 0.08, coilZ - 2.4, (dx0 + dx1) / 2 + dx + 0.08, coilZ + 2.4, dy + 0.1, dy + 0.2, STEEL)
	end
	station(fb, "Securement", 1, "Yard")
	servicePoint(ib, SECURE.x0, SECURE.z0, SECURE.x1, SECURE.z1, "Securement", Y)
	-- the gear rack: straps, chains, binders and edge protectors
	local gr = WB.model(ib, "GearRack")
	local gx0, gx1, gz0, gz1 = -621.6, -619.4, -656, -640
	for _, z in { gz0, gz1 - 0.3 } do R(gr, "Frame", gx0, z, gx1, z + 0.3, Y, Y + 7, DARK) end
	R(gr, "Bar", gx0 + 0.9, gz0, gx0 + 1.3, gz1, Y + 6.6, Y + 6.9, STEEL)
	R(gr, "Shelf", gx0, gz0, gx1, gz1, Y + 1.2, Y + 1.4, STEEL)
	for z = gz0 + 1, gz1 - 1, 1.1 do
		local strap = (math.floor(z) % 3) ~= 0
		R(gr, strap and "Strap" or "Chain", gx0 + 0.95, z - 0.2, gx0 + 1.25, z + 0.2, Y + 2.4, Y + 6.6, strap and STRAP or STEEL)
	end
	for z = gz0 + 1, gz1 - 2, 2.4 do
		R(gr, "Binder", gx0 + 0.4, z, gx0 + 1.8, z + 1.2, Y + 1.4, Y + 2.0, { color = rgb(196, 40, 34), finish = Build.Finish.Metal })
		R(gr, "EdgeProtector", gx0 + 0.2, z + 1.4, gx0 + 2.0, z + 2.0, Y + 0.2, Y + 1.2, { color = rgb(232, 110, 30) })
	end
	station(gr, "GearRack", 1, "Yard")

	-- the fleet shed: six covered back-in bays (16 wide), columns at the bays' edges, a ribbed back
	-- wall and ends, the green fascia with the bays' names, bay lines and wheel stops, high-bay lights
	local sh = WB.model(m, "FleetShed")
	local sy = 18.6
	for _, x in { -695, -679, -663, -647, -631, -615, -599 } do
		local x0 = math.max(SHED.x0, x - 0.5)
		local x1 = math.min(SHED.x1, x + 0.5)
		if x == -695 then x1 = x0 + 1 end
		if x == -599 then x0 = x1 - 1 end
		R(sh, "Column", x0, SHED.z0 + 0.2, x1, SHED.z0 + 1.2, Y, sy - 1.6, DARK)
		R(sh, "Guard", x0 - 0.15, SHED.z0 + 0.05, x1 + 0.15, SHED.z0 + 1.35, Y, Y + 3.4, SAFETY)
	end
	R(sh, "BackWall", SHED.x0, SHED.z1 - 0.6, SHED.x1, SHED.z1, Y, sy, SILVER)
	R(sh, "EndWall", SHED.x0, SHED.z0 + 8, SHED.x0 + 0.6, SHED.z1 - 0.6, Y, sy, SILVER)
	R(sh, "EndWall", SHED.x1 - 0.6, SHED.z0 + 8, SHED.x1, SHED.z1 - 0.6, Y, sy, SILVER)
	R(sh, "FrontBeam", SHED.x0, SHED.z0 + 0.2, SHED.x1, SHED.z0 + 1.2, sy - 1.6, sy, DARK)
	for x = SHED.x0 + 8, SHED.x1 - 4, 16 do
		R(sh, "Rafter", x - 0.3, SHED.z0 + 1.2, x + 0.3, SHED.z1 - 0.6, sy - 1.4, sy, DARK)
	end
	R(sh, "Roof", SHED.x0 - 0.4, SHED.z0 - 1.2, SHED.x1 + 0.4, SHED.z1, sy, sy + 0.5, { color = rgb(176, 180, 184), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } })
	local fasc = R(sh, "Fascia", SHED.x0 - 0.4, SHED.z0 - 1.5, SHED.x1 + 0.4, SHED.z0 - 1.2, sy - 0.8, sy + 1.6, GREEN)
	local rows = {}
	for i, b in BAYS do
		local f0 = (b.x0 - (SHED.x0 - 0.4)) / (SHED.x1 - SHED.x0 + 0.8)
		local f1 = (b.x1 - (SHED.x0 - 0.4)) / (SHED.x1 - SHED.x0 + 0.8)
		-- seen from the yard (north), the lettering's left is east: bay 1 (west) is on the right
		table.insert(rows, { i .. "  " .. b.label, WHITE_T, 0.18, 0.82, x0 = 1 - f1 + 0.008, x1 = 1 - f0 - 0.008 })
	end
	words(fasc, FACE.N, rows, 30)
	local bayWords = {}
	for i, b in BAYS do
		if i > 1 then paint(sh, V(b.x0, 0, SHED.z0 + 2), V(b.x0, 0, SHED.z1 - 2), 0.4) end
		local cx = (b.x0 + b.x1) / 2
		for _, dx in { -3, 3 } do R(sh, "WheelStop", cx + dx - 1.2, SHED.z1 - 3.6, cx + dx + 1.2, SHED.z1 - 2.8, Y, Y + 0.5, { color = rgb(214, 176, 62), finish = { material = Enum.Material.Concrete } }) end
		table.insert(bayWords, { at = V(cx, 0, SHED.z0 + 4), w = 3, h = 2.6, text = tostring(i) })
		local bay = R(sh, "Bay", b.x0 + 0.6, SHED.z0 + 1.2, b.x1 - 0.6, SHED.z1 - 0.6, Y, Y + 6, GHOST)
		bay.CanQuery = false
		station(bay, "FleetBay", i, "FleetShed", { Vehicle = b.label })
	end
	floorWordsSet(sh, V(0, 0, -1), bayWords)
	-- the lights (2026-12-17, after your phone playtest: the trucks, bays and walkways read dark with
	-- one small downlight per bay): the warehouse's LED high bays, two over each bay hung from its
	-- rafter, one over the truck's front and one over its back, so the bay is lit end to end, the
	-- aisle in front and the walkways between the trucks too. All-round lights like the warehouse's,
	-- so the roof and walls are lit as well; no shadows. 12 lights, spaced 16 by 26, each reaching
	-- just past its own bay
	for _, b in BAYS do
		local x = (b.x0 + b.x1) / 2
		for _, z in { SHED.z0 + 13, SHED.z1 - 13 } do
			R(sh, "Hanger", x - 0.05, z - 0.05, x + 0.05, z + 0.05, sy - 1.9, sy - 1.4, DARK)
			WB.disc(sh, "HighBay", V(x, 0, z), 1.1, sy - 2.3, sy - 1.9, { color = rgb(214, 218, 222), finish = Build.Finish.Metal })
			local lens = WB.disc(sh, "Lens", V(x, 0, z), 0.9, sy - 2.35, sy - 2.3, NEON)
			lamp(lens, nil, 1.0, 24)
			lens:AddTag("WestbridgeNightLight")
		end
	end

	-- yard lights: flood poles by the pad and the yard
	local lt = WB.model(m, "YardLights")
	floodPole(lt, -696.5, -690.5, V(1, 0, 0))
	floodPole(lt, -696.5, -599.5, V(1, 0, 0))
	floodPole(lt, -600.6, -700, V(-1, 0, 0))

	-- signs: gate 2's rules for drivers coming in; gate 2's sliding gate, open, parked south of the
	-- gate inside the fence
	local sg = WB.model(m, "Signs")
	local rule = R(sg, "GateSign", -603.2, -788.3, -603.0, -786.3, 4.6, 8.2, GREEN)
	words(rule, FACE.E, { { "ACADEMY VEHICLES", WHITE_T, 0.06, 0.3 }, { "AND DELIVERIES ONLY", WHITE_T, 0.32, 0.54 }, { "5 MPH · ONE WAY", AMBER_T, 0.62, 0.92 } }, 50)
	R(sg, "SignPost", -603.25, -787.45, -602.95, -787.15, Y, 4.6, DARK)
	local gt = WB.model(sg, "Gate2Leaf")
	local gz0, gz1 = GATE2.z1 + 5, GATE2.z1 + 5 + (GATE2.z1 - GATE2.z0)
	R(gt, "Frame", -600.0, gz0, -599.6, gz1, 0.8, 1.2, POST)
	R(gt, "Frame", -600.0, gz0, -599.6, gz1, 7.0, 7.4, POST)
	R(gt, "Frame", -600.0, gz0, -599.6, gz0 + 0.4, 0.8, 7.4, POST)
	R(gt, "Frame", -600.0, gz1 - 0.4, -599.6, gz1, 0.8, 7.4, POST)
	R(gt, "Mesh", -599.85, gz0 + 0.4, -599.75, gz1 - 0.4, 1.2, 7.0, MESH)
	for _, z in { gz0 + 2, gz1 - 2 } do Build.part(gt, "Roller", V(0.4, 1.0, 1.0), CFrame.new(-599.8, 0.5 + Y, z), { color = rgb(30, 30, 32), shape = CYL }) end
	return m
end

----------------------------------------------------------------------------------------------------
-- Fleet: two vans, two box trucks, two day cabs with 28-ft pups (static props, the academy's livery)
----------------------------------------------------------------------------------------------------
-- The livery on a vehicle: on each side (and the back, if `rear`), a thin see-through plate just off
-- the body, found by raycasting, carrying the green band and the white lettering.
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
	for _, s in spots do
		-- s = { from (world), dir (world, unit), width, height, rows, pps }
		local hit = workspace:Raycast(s[1], s[2] * 40, params)
		if hit then
			-- (a generated mesh's hit normals can't be trusted, and the vehicles stand square to the
			-- axes: the plate faces back along the ray)
			local n = -s[2]
			local at = hit.Position + n * 0.06
			local p = Build.part(veh, "Livery", V(s[3], s[4], 0.04), CFrame.lookAt(at, at + n), { transparency = 1, collide = false, shadow = false })
			p.CanQuery = false
			p.CanTouch = false
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Front
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = s[6] or 30
			gui.LightInfluence = 0.8
			gui.Parent = p
			for _, r in s[5] do
				if not r.text then
					-- a band or a backing is a thin painted plate of its own, just behind the lettering
					-- (2026-12-17; it was drawn by the lettering, which kept the whole sign in view to
					-- 1,700 studs: now the plate stays in view like the truck's paint, and the lettering
					-- goes when its text is too small to read). Seen from the front, the sign's left is
					-- the plate's +X.
					local fx0, fx1 = r.x0 or 0, r.x1 or 1
					local lx, ly = s[3] * (0.5 - (fx0 + fx1) / 2), s[4] * (0.5 - (r.y0 + r.y1) / 2)
					local b = Build.part(veh, "LiveryPanel", V(s[3] * (fx1 - fx0), s[4] * (r.y1 - r.y0), 0.02), p.CFrame * CFrame.new(lx, ly, 0.01), { color = r.colour, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false })
					b.CanQuery = false
					b.CanTouch = false
					continue
				end
				local f = Instance.new(r.text and "TextLabel" or "Frame")
				f.BorderSizePixel = 0
				f.Position = UDim2.fromScale(r.x0 or 0, r.y0)
				f.Size = UDim2.fromScale((r.x1 or 1) - (r.x0 or 0), r.y1 - r.y0)
				if r.text then
					f.BackgroundTransparency = 1
					f.Text = r.text
					f.TextColor3 = r.colour
					f.FontFace = BRAND
					f.TextScaled = true
				else
					f.BackgroundColor3 = r.colour
				end
				f.Parent = gui
			end
		end
	end
	for _, d in blind do d.CanQuery = false end
end

-- The game's van, anchored, its seats and scripts taken out, its front facing `facing` (north or
-- south), its tail on the line z = tailZ; an invisible box round its body so players walk round it.
local function van(parent, x, tailZ, facing, n)
	local src = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	src = src and src:FindFirstChild("Van")
	if not src then warn("[Academy] missing the game's van") return nil end
	local v = src:Clone()
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanTouch = false
		elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") or d:IsA("Seat") then
			d:Destroy()
		end
	end
	-- (Julie, 2026-12-25: "yes lower the floating cars") the van's pivot is where its wheels meet the ground
	local at = V(x, Y, tailZ)
	v:PivotTo(CFrame.lookAt(at, at + facing))
	local cf, size = v:GetBoundingBox()
	local rear = cf.Position.Z - facing.Z * size.Z / 2 -- (the van is square to the axes)
	v:PivotTo(v:GetPivot() + V(0, 0, tailZ - rear))
	v.Name = "Van" .. n
	v:SetAttribute("Livery", "Transportation & Logistics Academy")
	v:SetAttribute("Operational", false)
	v.Parent = parent
	cf, size = v:GetBoundingBox()
	local c = cf.Position
	local col = WB.rect(v, "VanCollider", c.X - size.X / 2 + 0.65, c.Z - size.Z / 2 + 0.3, c.X + size.X / 2 - 0.65, c.Z + size.Z / 2 - 0.3, Y + 0.2, Y + size.Y - 0.8, { transparency = 1, collide = true, shadow = false })
	col.CanQuery = false
	return v
end

local SIDE_ROWS = {
	{ y0 = 0.0, y1 = 0.3, colour = rgb(0, 104, 74) },
	{ text = "TRANSPORTATION & LOGISTICS ACADEMY", colour = rgb(0, 104, 74), y0 = 0.38, y1 = 0.7, x0 = 0.03, x1 = 0.97 },
	{ text = "TRAINING VEHICLE · WESTBRIDGE", colour = rgb(60, 64, 70), y0 = 0.76, y1 = 0.98, x0 = 0.2, x1 = 0.8 },
}
local REAR_ROWS = {
	{ y0 = 0, y1 = 1, colour = rgb(0, 104, 74) },
	{ text = "STUDENT DRIVER", colour = rgb(255, 255, 255), y0 = 0.12, y1 = 0.88, x0 = 0.05, x1 = 0.95 },
}

-- An asset's size (its bounding box), or nil.
local function assetSize(kind)
	local a = ASSETS and ASSETS:FindFirstChild(kind)
	if not a then return nil end
	local _, s = a:GetBoundingBox()
	return s
end

-- The pup's box is the generated box truck's cargo box taken off its cab, and the cab carried the
-- box's front, so the box was open at the front: from beside the cab you could see into it and out
-- through its far side (your phone playtest, 2026-12-17). This closes it with a flat front wall in
-- the box's off-white, from the floor to the roof, set 0.9 back so the box's front frame stands
-- proud of it (nearer, the frame's edges came through it). The landing legs mark the front.
-- Run on the asset in GrindLineAssets (so every builder's pups get it) and on each placed pup.
function AC.closePupFront(pup)
	local box = pup and pup:FindFirstChild("CargoBox")
	if not box or pup:FindFirstChild("FrontWall") then return nil end
	local leg = pup:FindFirstChild("LandingLeg")
	local sgn = (leg and box.CFrame:PointToObjectSpace(leg.Position).Z > 0) and 1 or -1
	local fp = pup:FindFirstChild("FloorPlate")
	local y0 = fp and (box.CFrame:PointToObjectSpace(fp.Position).Y + fp.Size.Y / 2) or (1 - box.Size.Y / 2)
	local y1 = box.Size.Y / 2 - 0.25
	local w = Build.part(pup, "FrontWall", V(box.Size.X - 0.4, y1 - y0, 0.15),
		box.CFrame * CFrame.new(0, (y0 + y1) / 2, sgn * (box.Size.Z / 2 - 0.9)),
		{ color = rgb(228, 230, 229), finish = { material = Enum.Material.SmoothPlastic }, collide = false })
	w.CanQuery = false
	w.CanTouch = false
	return w
end

-- A tractor-trailer: the day cab coupled to the 28-ft pup, its tail at `tail`, its front facing
-- `facing`. The pup's front sits the cab's TrailerFrontFromFront (11.5) behind the cab's front, its
-- kingpin over the fifth wheel, 2 clear of the back of the cab: 39.5 long in all.
local function rig(parent, tail, facing, n)
	local m = WB.model(parent, "TractorTrailer" .. n, { Operational = false, Vehicle = "Day cab and 28-ft pup", Class = "A" })
	local ps, cs = assetSize("AcademyPup"), assetSize("AcademyDayCab")
	if not (ps and cs) then
		warn("[Academy] missing the day cab or the pup")
		return m
	end
	local couple = ASSETS.AcademyDayCab:GetAttribute("TrailerFrontFromFront") or 11.5
	local t = V(tail.X, Y, tail.Z)
	local cabFront = t + facing * (ps.Z + couple)
	m:SetAttribute("Length", math.floor((ps.Z + couple) * 10 + 0.5) / 10)
	prop(m, "AcademyDayCab", cabFront - facing * (cs.Z / 2), facing, nil, "solid")
	local pup = prop(m, "AcademyPup", t + facing * (ps.Z / 2), facing, nil, "solid")
	AC.closePupFront(pup) -- (the asset has its front wall already; this covers an older copy)
	local box = pup and pup:FindFirstChild("CargoBox")
	if box then
		local side = V(-facing.Z, 0, facing.X)
		local mid = box.Position + V(0, 0.5, 0) -- (the white sides run 4.5 to 13.5 above the ground)
		livery(pup, {
			{ mid + side * 20, -side, 20, 4.2, SIDE_ROWS, 30 },
			{ mid - side * 20, side, 20, 4.2, SIDE_ROWS, 30 },
			{ mid - facing * (ps.Z / 2 + 6) + V(0, 1.5, 0), facing, 6, 1.4, REAR_ROWS, 40 },
		})
	end
	return m
end

-- The 26-ft box truck, its tail at `tail`, its front facing `facing` (30.8 long).
local function boxTruck(parent, tail, facing, n)
	local m = WB.model(parent, "BoxTruck" .. n, { Operational = false, Vehicle = "26-ft box truck", Class = "B" })
	local s = assetSize("AcademyBoxTruck")
	if not s then
		warn("[Academy] missing the box truck")
		return m
	end
	local t = prop(m, "AcademyBoxTruck", V(tail.X, Y, tail.Z) + facing * (s.Z / 2), facing, nil, "solid")
	local box = t and t:FindFirstChild("CargoBox")
	if box then
		local side = V(-facing.Z, 0, facing.X)
		local mid = box.Position + V(0, 1.2, 0) -- (the white sides sit above the box's underframe)
		livery(t, {
			{ mid + side * 20, -side, 17, 3.6, SIDE_ROWS, 30 },
			{ mid - side * 20, side, 17, 3.6, SIDE_ROWS, 30 },
			{ mid - facing * (box.Size.Z / 2 + 6) + V(0, 1.2, 0), facing, 6, 1.4, REAR_ROWS, 40 },
		})
	end
	return m
end

function AC.fleet()
	local m = section("Fleet")
	local north, south = V(0, 0, -1), V(0, 0, 1)
	local function bayX(i) return (BAYS[i].x0 + BAYS[i].x1) / 2 end
	local back = SHED.z1 - 3 -- where the vehicles' tails stop (the wheel stops)
	-- in the shed, backed in (fronts north): van 1, tractor-trailer 1, box truck 2, van 2
	local v1 = van(m, bayX(1), back, north, 1)
	rig(m, V(bayX(2), Y, back), north, 1)
	boxTruck(m, V(bayX(5), Y, back), north, 2)
	local v2 = van(m, bayX(6), back, north, 2)
	-- at the docks (fronts south, tails on the bumpers): box truck 1 at dock 1, tractor-trailer 2 at
	-- dock 2; bays 3 and 4 stand empty while they're out
	boxTruck(m, V(DOCKS[1], Y, B.z1 + 1.0), south, 1)
	rig(m, V(DOCKS[2], Y, B.z1 + 1.0), south, 2)
	for _, v in { v1, v2 } do
		if v then
			local cf, size = v:GetBoundingBox()
			local side = V(1, 0, 0)
			local mid = cf.Position + V(0, size.Y * 0.05, size.Z * 0.12)
			livery(v, {
				{ mid + side * 12, -side, 7, 2.2, { { y0 = 0, y1 = 1, colour = rgb(255, 255, 255) }, { text = "STUDENT DRIVER", colour = rgb(0, 104, 74), y0 = 0.08, y1 = 0.56, x0 = 0.04, x1 = 0.96 }, { text = "TRANSPORTATION & LOGISTICS ACADEMY", colour = rgb(60, 64, 70), y0 = 0.62, y1 = 0.92, x0 = 0.04, x1 = 0.96 } }, 40 },
				{ mid - side * 12, side, 7, 2.2, { { y0 = 0, y1 = 1, colour = rgb(255, 255, 255) }, { text = "STUDENT DRIVER", colour = rgb(0, 104, 74), y0 = 0.08, y1 = 0.56, x0 = 0.04, x1 = 0.96 }, { text = "TRANSPORTATION & LOGISTICS ACADEMY", colour = rgb(60, 64, 70), y0 = 0.62, y1 = 0.92, x0 = 0.04, x1 = 0.96 } }, 40 },
			})
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Streets: Commerce Park's approved corners and the Service Road's stop line (2026-12-17)
----------------------------------------------------------------------------------------------------
function AC.streets()
	local m = section("Streets")
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	assert(cp and cp:FindFirstChild("Walks") and cp:FindFirstChild("Roads") and cp:FindFirstChild("Parking"), "Streets: build CommercePark Roads, Walks and Parking first")
	local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold) -- Commerce Park's signs
	local SIDE = 5 -- the cross streets' sidewalks are 5 wide
	local FILL_Y = Y + 0.015 -- the new road's top: just over the flush aprons it covers
	local n = 0 -- Commerce Park parts set aside (ServerStorage.GreyboxReplaced.AcademyStreets)

	-- A corner: (cx, cz) where the two kerbs met, sx/sz the side its plot is on, r the radius. u and v
	-- measure into the plot from the corner (u along X, v along Z). In the r x r square there,
	-- everything farther than r from O = (u r, v r) becomes road.
	-- (A and B were 15: on 2026-12-17 pulled back to 18, as the sidewalk's rounded end stood out into
	-- the junction; the apex 1.2 farther back, the sidewalk's end 1.8)
	local CORNERS = {
		A = { cx = -412, cz = -754, sx = -1, sz = 1, r = 18 }, -- Commerce Way x the Service Road: The Copper Spoon's corner
		B = { cx = -412, cz = -451, sx = -1, sz = -1, r = 18 }, -- the Service Road x Gateway Drive: WB Produce's corner
		C = { cx = -572, cz = -451, sx = 1, sz = -1, r = 20 }, -- the Loop's bend into Gateway Drive, beside WB Produce's car park
		T = { cx = -388, cz = -786, sx = 1, sz = -1, r = 20 }, -- Commerce Way x the north arm: site 10's corner
	}
	local function uv(c, u, v) return V(c.cx + c.sx * u, 0, c.cz + c.sz * v) end
	-- the point on a corner's arc at angle t (pi: u 0, v r; 3 pi / 2: u r, v 0), and the angle where
	-- the arc crosses v
	local function onArc(c, t) return uv(c, c.r + c.r * math.cos(t), c.r + c.r * math.sin(t)) end
	local function arcAt(c, v) return math.pi + math.asin((c.r - v) / c.r) end
	local function arcPoints(list, c, t0, t1, steps)
		for i = 0, steps do table.insert(list, onArc(c, t0 + (t1 - t0) * i / steps)) end
		return list
	end
	-- a flat polygon (world points, y ignored) from y0 to y1, as a fan of triangles from its first
	-- point (convex, or star-shaped from that point)
	local function fan(parent, name, pts, y0, y1, look)
		local f = WB.model(parent, name)
		local ym = (y0 + y1) / 2
		local hub = V(pts[1].X, ym, pts[1].Z)
		for i = 2, #pts - 1 do
			local a, b = V(pts[i].X, ym, pts[i].Z), V(pts[i + 1].X, ym, pts[i + 1].Z)
			if math.abs((a - hub):Cross(b - hub).Y) > 0.01 then WB.triangle(f, name, hub, a, b, y1 - y0, look) end
		end
		return f
	end
	-- a Commerce Park instance set aside, in place of any earlier copy with the same key
	local function setAside(inst, key)
		if not inst then return 0 end
		local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
		local g = keep and keep:FindFirstChild("AcademyStreets")
		if g then
			for _, o in g:GetChildren() do
				if o:GetAttribute("StreetsKey") == key then o:Destroy() end
			end
		end
		inst:SetAttribute("StreetsKey", key)
		WB.setAside(inst, "AcademyStreets")
		return 1
	end
	local function find(container, name, x, z)
		if not container then return nil end
		for _, o in container:GetChildren() do
			if o.Name == name then
				local p = o:IsA("Model") and o:GetBoundingBox().Position or o.Position
				if math.abs(p.X - x) < 1 and math.abs(p.Z - z) < 1 then return o end
			end
		end
		return nil
	end
	-- Commerce Park's sidewalk on z (the one across x), cut back to x0..x1; its first size and place are
	-- kept in attributes, so a rerun starts again from the sidewalk as Walks built it
	local function clipSidewalk(z, x, x0, x1)
		for _, p in cp.Walks:GetChildren() do
			if p.Name == "Sidewalk" and p:IsA("BasePart") then
				local s, c = p:GetAttribute("StreetsSize") or p.Size, p:GetAttribute("StreetsPosition") or p.Position
				if math.abs(c.Z - z) < 0.1 and c.X - s.X / 2 < x and c.X + s.X / 2 > x then
					p:SetAttribute("StreetsSize", s)
					p:SetAttribute("StreetsPosition", c)
					local a0, a1 = math.max(c.X - s.X / 2, x0), math.min(c.X + s.X / 2, x1)
					p.Size = V(a1 - a0, s.Y, s.Z)
					p.Position = V((a0 + a1) / 2, c.Y, c.Z)
					return 1
				end
			end
		end
		warn("[Academy] Streets: no sidewalk on z " .. z)
		return 0
	end

	-- 1. the corners: the sidewalks cut back to the squares, their ends following the curves, and the
	-- new road (at A, B and site 10's corner over the flush aprons too; at C only where the sidewalk
	-- was, as the car park beside it is level asphalt already)
	local clipped = clipSidewalk(-751.5, -500, -math.huge, CORNERS.A.cx - CORNERS.A.r) -- Commerce Way's south side, A
		+ clipSidewalk(-453.5, -500, -552, CORNERS.B.cx - CORNERS.B.r) -- Gateway Drive's north side, C and B
		+ clipSidewalk(-788.5, -300, -368, math.huge) -- Commerce Way's north side, site 10's corner
		-- (2026-12-17) the crossings' other ends: these sidewalks stop 2.5 short of the kerb, for ramps
		-- let into their ends (Commerce Park's stood 2.5 out in the road)
		+ clipSidewalk(-788.5, -492, -569.5, -414.5) -- Commerce Way's north side: the Loop's crossing and the north arm's (Sawyer's side)
		+ clipSidewalk(-751.5, -300, -385.5, math.huge) -- Commerce Way's south side, east of the Service Road (site 8's side)
		+ clipSidewalk(-453.5, -300, -385.5, math.huge) -- Gateway Drive's north side, east of the Service Road (Star Laundry's side)
	local road, walks = WB.model(m, "Road"), WB.model(m, "Sidewalk")
	-- At a crossing (A, B, site 10's) the curb ramp is let into the sidewalk's end: its foot on the kerb
	-- where the crossing's centre line (v = SIDE / 2) meets the curve, square to the curve, 3 wide and
	-- 2 deep, none of it past the kerb (it stood out 2.3 into the road before). The sidewalk's end is
	-- built round it in three fans.
	local RAMPW, RAMPD = 3, 2
	local function angleOf(c, u, v)
		local t = math.atan2(v - c.r, u - c.r)
		return t < 0 and t + 2 * math.pi or t
	end
	local function curbRamp(c)
		local t = arcAt(c, SIDE / 2)
		local pu, pv = c.r + c.r * math.cos(t), c.r + c.r * math.sin(t)
		local au, av = -math.sin(t), math.cos(t) -- along the curve, from v SIDE towards v 0
		local nu, nv = -math.cos(t), -math.sin(t) -- into the sidewalk
		local h = RAMPW / 2
		local L1 = { pu - au * h, pv - av * h }
		local L2 = { pu + au * h, pv + av * h }
		local T1 = { L1[1] + nu * RAMPD, L1[2] + nv * RAMPD }
		local T2 = { L2[1] + nu * RAMPD, L2[2] + nv * RAMPD }
		return L1, L2, T1, T2
	end
	local RAMPED = { A = true, B = true, T = true }
	for _, key in { "A", "B", "C", "T" } do
		local c = CORNERS[key]
		local t5 = arcAt(c, SIDE)
		if RAMPED[key] then
			local L1, L2, T1, T2 = curbRamp(c)
			local w = function(p) return uv(c, p[1], p[2]) end
			local hub = uv(c, c.r, SIDE)
			local left = arcPoints({ w(T1) }, c, t5, angleOf(c, L1[1], L1[2]), 3)
			table.insert(left, w(L1))
			fan(walks, "SidewalkEnd", left, 0, WALKY, L.walk)
			fan(walks, "SidewalkEnd", { hub, onArc(c, t5), w(T1), w(T2) }, 0, WALKY, L.walk)
			local right = arcPoints({ w(T2), w(L2) }, c, angleOf(c, L2[1], L2[2]), 1.5 * math.pi, 6)
			table.insert(right, hub)
			fan(walks, "SidewalkEnd", right, 0, WALKY, L.walk)
			local mid = (w(L1) + w(L2) + w(T1) + w(T2)) / 4
			local out = (w(L1) + w(L2) - w(T1) - w(T2)).Unit
			local pos = V(mid.X, (Y + WALKY) / 2, mid.Z)
			local cr = Build.part(walks, "CurbRamp", V(RAMPW, WALKY - Y, RAMPD), CFrame.lookAt(pos, pos + out), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
			cr:SetAttribute("Corner", key)
		else
			fan(walks, "SidewalkEnd", arcPoints({ uv(c, c.r, SIDE) }, c, t5, 1.5 * math.pi, 8), 0, WALKY, L.walk)
		end
		local vmax = key == "C" and SIDE or c.r
		fan(road, "Fillet", arcPoints({ uv(c, 0, 0), uv(c, 0, vmax) }, c, arcAt(c, vmax), 1.5 * math.pi, key == "C" and 8 or 12), 0, FILL_Y, L.asphalt)
	end
	-- site 10's corner: the curve passes 0.3 inside the street lamp's pole, so the sidewalk keeps a
	-- round pad at its base (outside the 13 the trucks need there; it stops at Commerce Way's kerb)
	do
		local lampAt, rp = V(-372, 0, -786.7), 1.5
		local a = math.asin((CORNERS.T.cz - lampAt.Z) / rp)
		local pad = {}
		for i = 0, 10 do
			local t = (math.pi - a) + (math.pi + 2 * a) * i / 10
			table.insert(pad, lampAt + V(rp * math.cos(t), 0, rp * math.sin(t)))
		end
		fan(walks, "LampPad", pad, 0, WALKY - 0.01, L.walk)
	end

	-- 2. the crossings over the Service Road and the north arm: each stays in line with its sidewalk and
	-- runs on towards the new kerb (more stripes; the kerb cuts the last one where it curves across it).
	-- Commerce Park's old curb ramps are set aside; the new ones are let into the sidewalks' ends (1).
	local cw = cp.Roads:FindFirstChild("Crossings")
	local xing = WB.model(m, "Crossings")
	for _, s in {
		{ "A", -751.5, -410.75, { -390, -410, -414, -418 } },
		{ "B", -453.5, -410.75, { -390, -410, -414, -418 } },
		{ "T", -788.5, -389.25, { -410, -390, -386, -382, -378 } }, -- (-378 reaches the ramp's foot)
	} do
		n += setAside(find(cw, "CurbRamp", s[3], s[2]), "CurbRamp" .. s[1])
		local stripes = WB.model(xing, "Crosswalk", { Corner = s[1] })
		for _, x in s[4] do WB.rect(stripes, "Stripe", x - 1, s[2] - 2.5, x + 1, s[2] + 2.5, Y, Y + 0.03, PAINT) end
	end
	-- the crossings' other ends, at square kerbs (2026-12-17): the ramp is let into the sidewalk's end,
	-- the sidewalk's full width, its foot on the kerb; the stripes run on to 1 short of it (above)
	for _, e in {
		{ "T_W", -412, -788.5, "W", -410.75 }, -- the north arm's crossing, Sawyer's side
		{ "A_E", -388, -751.5, "E", -389.25 }, -- the Service Road's crossing at Commerce Way, site 8's side
		{ "B_E", -388, -453.5, "E", -389.25 }, -- the Service Road's crossing at Gateway Drive, Star Laundry's side
		{ "Loop_E", -572, -788.5, "E" }, -- the Loop's crossing (below), Commerce Way's side
	} do
		if e[5] then n += setAside(find(cw, "CurbRamp", e[5], e[3]), "CurbRamp" .. e[1]) end
		local x0, x1 = e[4] == "W" and e[2] - 2.5 or e[2], e[4] == "W" and e[2] or e[2] + 2.5
		R(walks, "RampBase", x0, e[3] - 2.5, x1, e[3] + 2.5, 0, Y, L.walk)
		ramp(walks, "CurbRamp", x0, e[3] - 2.5, x1, e[3] + 2.5, Y, WALKY, e[4], L.walk):SetAttribute("Corner", e[1])
	end
	-- the crossing over the Loop's north leg (approved 2026-12-17), in line with Commerce Way's north
	-- sidewalk, 2 short of each kerb like the gaps between its stripes. Its west end lands on the
	-- academy's frontage walk, level with the road there (Site). The Loop's southbound stop line moves
	-- back 5, 1.4 short of it.
	local lx = WB.model(xing, "Crosswalk", { Corner = "Loop" })
	for _, x in { -591, -587, -583, -579, -575 } do WB.rect(lx, "Stripe", x - 1, -791, x + 1, -786, Y, Y + 0.03, PAINT) end
	n += setAside(find(cp.Roads:FindFirstChild("StopLines"), "StopLine", -588.5, -787.4), "StopLineLoop")
	R(m, "StopLine", -594, -792.8, -583, -792, Y, Y + 0.03, PAINT)

	-- 3. the Service Road's northbound stop line at Commerce Way: 4 back, 10.4 short of Commerce Way
	n += setAside(find(cp.Roads:FindFirstChild("StopLines"), "StopLine", -394, -747.6), "StopLine")
	R(m, "StopLine", -400, -744, -388, -743.2, Y, Y + 0.03, PAINT)

	-- 4. C: WB Produce's accessible stall moves one space north (z -474..-465) with its symbol and sign,
	-- its back line 1.5 in from the Loop and the strip behind it hatched, a curb ramp at its head onto
	-- the walkway; what's left of the old stall is a grass island, its low kerb 1 back from the road
	local west = cp.Parking:FindFirstChild("West")
	n += setAside(find(west, "AccessibleStall", -564, -460.5), "AccessibleStall")
	n += setAside(find(west, "WheelchairSymbol", -563.7, -460.5), "WheelchairSymbol")
	n += setAside(find(west, "SignPost", -555.7, -460.5), "SignPost")
	n += setAside(find(west, "AccessibleSign", -555.7, -460.5), "AccessibleSign")
	local st = WB.model(m, "AccessibleStall", { Stalls = "WB Produce's car park: 9 (was 10)" })
	local S = { x0 = -570.5, x1 = -557, z0 = -474, z1 = -465 } -- the back line's centre to the head; the stall lines
	R(st, "AccessibleStall", S.x0 + 0.15, S.z0 + 0.15, S.x1, S.z1 - 0.15, Y, Y + 0.02, BLUE)
	wheelchairSymbol(st, (S.x0 + 0.15 + S.x1) / 2, (S.z0 + S.z1) / 2, V(1, 0, 0))
	R(st, "BackLine", S.x0 - 0.15, S.z0 - 0.15, S.x0 + 0.15, S.z1 + 0.15, Y, Y + 0.03, PAINT)
	for z = S.z1 - 0.3, S.z0 + 1.1, -1.5 do
		paint(st, V(-571.85, 0, z), V(S.x0 - 0.3, 0, z - 1.05), 0.25)
	end
	-- the sign at the head (Commerce Park's), beside the ramp
	-- (Julie's playtest 2026-12-20, section 5; World's sign audit) the sign is a little thicker than
	-- the post (0.3 to its 0.24), so the post doesn't show across either lettered face, and the post
	-- stops 0.1 under the sign's top
	local sx, sz = -555.7, -466.2
	R(st, "SignPost", sx - 0.12, sz - 0.12, sx + 0.12, sz + 0.12, WALKY, 5.9, L.metal)
	local sign = R(st, "AccessibleSign", sx - 0.15, sz - 0.9, sx + 0.15, sz + 0.9, 4.0, 6.0, { color = rgb(40, 92, 168) })
	for _, f in { Enum.NormalId.Left, Enum.NormalId.Right } do
		WB.signText(sign, f, "ACCESSIBLE\nPARKING", SERIF, rgb(255, 255, 255), 40)
	end
	-- the curb ramp let into the walkway at the stall's head (as at The Copper Spoon's stall)
	local cut = K.cutOut(west, -556, -471, -554, -468, "Academy streets: accessible stall ramp")
	R(st, "RampBase", -556, -471, -554, -468, 0, Y, L.walk)
	ramp(st, "CurbRamp", -556, -471, -554, -468, Y, WALKY, "E", L.walk):SetAttribute("Accessible", true)
	-- the island: the old stall, out to the walkway, inside 19 of corner C's centre
	local oc = uv(CORNERS.C, 20, 20)
	local function island(z0, x1, z1, r)
		local function xAt(z) return oc.X - math.sqrt(r * r - (z - oc.Z) ^ 2) end
		local pts = { V(x1, 0, z0), V(x1, 0, z1) }
		local ta, tb = math.atan2(z1 - oc.Z, xAt(z1) - oc.X), math.atan2(z0 - oc.Z, xAt(z0) - oc.X)
		for i = 0, 10 do
			local t = ta + (tb - ta) * i / 10
			table.insert(pts, oc + V(r * math.cos(t), 0, r * math.sin(t)))
		end
		return pts
	end
	local isl = WB.model(st, "Island")
	fan(isl, "Curb", island(-464.85, -556, -456, 19), 0, 0.65, L.walk)
	fan(isl, "Lawn", island(-464.35, -556.5, -456.5, 18.5), 0.65, 0.72, L.lawn)

	m:SetAttribute("Corners", "A 18, B 18, C 20, site 10's 20, G 12 in Site") -- (50 characters at most)
	m:SetAttribute("StopLine", "Service Road north at Commerce Way: 10.4 short") -- (was 6.4)
	m:SetAttribute("SidewalksCut", clipped)
	m:SetAttribute("SetAside", n)
	m:SetAttribute("PartsCut", cut)
	return m
end

local SECTIONS = {
	Site = AC.site,
	Shell = AC.shell,
	Docks = AC.docks,
	Warehouse = AC.warehouse,
	Academy = AC.academy,
	Yard = AC.yard,
	Fleet = AC.fleet,
	Streets = AC.streets,
}

function AC.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	m:SetAttribute("Lights", LIGHTS)
	return m, WB.finish(m)
end

----------------------------------------------------------------------------------------------------
-- The asset library: the academy's reusable pieces, saved for future towns (2026-12-17)
----------------------------------------------------------------------------------------------------
-- Each is a copy of the built piece: its pivot at the centre of its footprint at floor level, facing
-- as built, with the academy's station marks taken off (a builder marks it again where it goes, and
-- WB.finish sets its lettering's draw distance there). Run after the academy is built, and again
-- after rebuilding a section it copies from:
--   require(kit.Academy).saveLibrary(game.ServerStorage.GrindLineAssets)
-- `About` is short: Roblox refuses attribute text over 50 characters (2026-12-19). The full
-- descriptions are in docs/world/ASSET_LIBRARY.md (the "Academy library" row).
local ABOUT_MAX = 50
local LIBRARY = {
	{ "AcademyFleetVan", { "Fleet", "Van1" }, "Vehicle", "The academy's van with STUDENT DRIVER plates" },
	{ "AcademyFleetBoxTruck", { "Fleet", "BoxTruck1" }, "Vehicle", "26-ft box truck (Class B) in the academy's livery" },
	{ "AcademyFleetRig", { "Fleet", "TractorTrailer1" }, "Vehicle", "Day cab and 28-ft pup (Class A), 39.5 long" },
	{ "AcademyForklift", { "Warehouse", "Forklifts", "Forklift" }, "Warehouse", "Sit-down forklift, 3.9 x 10.85, mast 7.9 lowered" },
	{ "AcademyPalletJack", { "Warehouse", "PracticeLane", "PalletJack" }, "Warehouse", "Manual pallet jack (CPKit.palletJack)" },
	{ "AcademyPalletRack", { "Warehouse", "Racks", "PalletRack" }, "Warehouse", "Loaded pallet-rack run, 18 long, two 9-stud bays" },
	{ "AcademyPallet", { "Warehouse", "Racks", "Pallet" }, "Warehouse", "Slatted pallet, 3.4 across the forks, 4.0 along" },
	{ "AcademyDrivingSimulator", { "Academy", "GroundFloor", "Classroom", "DrivingPractice", "DrivingSimulator" }, "Training", "Driving simulator: three screens, 7.5 x 6 x 3.9" },
	{ "AcademyFlatbedDeck", { "Yard", "InspectionBay", "FlatbedDeck" }, "Training", "Cargo securement trainer: a 33-ft flatbed" },
	{ "AcademyGearRack", { "Yard", "InspectionBay", "GearRack" }, "Training", "Securement gear rack (2.2 x 7 x 16)" },
	{ "AcademyHalfLandingStair", { "Shell", "Stair" }, "Stair", "Half-landing stair, 15 between floors, 4 wide" },
}

local function libFind(root, path)
	local x = root
	for _, n in path do x = x and x:FindFirstChild(n) end
	return x
end

function AC.saveLibrary(lib)
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	local ta = cp and cp:FindFirstChild("TransportAcademy")
	assert(ta and lib, "saveLibrary: build the academy first, and pass the library folder")
	for _, e in LIBRARY do -- checked before anything is saved, so a long text can't stop it halfway
		assert(#e[4] <= ABOUT_MAX, `saveLibrary: {e[1]}'s About is over {ABOUT_MAX} characters`)
	end
	local saved = {}
	local function put(src, name, kind, about)
		local old = lib:FindFirstChild(name)
		if old then old:Destroy() end
		local c = src:Clone()
		c.Name = name
		for _, d in { c, table.unpack(c:GetDescendants()) } do
			for _, a in { "Station", "StationNumber", "Area" } do
				if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
			end
		end
		c:SetAttribute("Source", "TransportAcademy")
		c:SetAttribute("LibraryKind", kind)
		c:SetAttribute("About", about)
		local cf, size = c:GetBoundingBox()
		c.WorldPivot = CFrame.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
		c:PivotTo(CFrame.new())
		c.Parent = lib
		table.insert(saved, name)
	end
	for _, e in LIBRARY do
		local src = libFind(ta, e[2])
		if src then put(src, e[1], e[3], e[4]) else warn("[Academy] library: missing " .. table.concat(e[2], ".")) end
	end
	-- the classroom posters, one model each, named by their title (AcademyPosterPreTripInspection ...)
	for _, p in ta:GetDescendants() do
		if p:IsA("Model") and p.Name == "Poster" then
			local t = p:GetAttribute("Poster") or "Poster"
			local words = (t:lower():gsub("(%a)(%w*)", function(a, b) return a:upper() .. b end))
			put(p, "AcademyPoster" .. (words:gsub("%W", "")), "Poster", string.sub(t .. ", a framed 3 x 4.2 poster", 1, ABOUT_MAX))
		end
	end
	return saved
end

return AC
