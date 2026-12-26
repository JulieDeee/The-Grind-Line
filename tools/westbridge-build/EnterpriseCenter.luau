--!nocheck
-- (Downtown, 2026-12-19) The Westbridge Enterprise Center, site 16 (docs/world/ENTERPRISE_CENTER_PLAN.md,
-- every decision approved by Julie on 2026-12-19; pictures 28 and 29). Grind Line Test ONLY; see
-- README.md to run:
--   EnterpriseCenter.build("Building") -- then Interior, Forecourt, Circle, Layby (or build("All"))
--   EnterpriseCenter.report()          -- the counts against the plan's budget, every service point
--   EnterpriseCenter.survey()          -- the step-free routes from the kerb ramp to every desk
--
-- A three-storey limestone podium (110 x 65, 36 high) with a granite base course, 11 bays of glass
-- between piers on the front, a frieze with the name in bronze, gallery windows and a cornice; the
-- glass tower (70 x 45) between limestone fins to 130; a setback ledge; the lantern crown (50 x 30,
-- glowing by its material) to 150; the bronze spire to 190. The tower and crown are a cheap shell:
-- each glass face is one piece, every fin and floor line one piece its full height or width.
--
-- Inside, one step-free working floor level with the forecourt: the vestibule with two sliding
-- doors (open), the three-storey atrium (welcome desk, two lounges, the light sculpture, closed
-- galleries above on three sides), and the six desks Gameplay confirmed: the west wing's career
-- guidance (three advisers), certification counter and classroom; the east wing's registration and
-- licensing counter (two windows), recruitment (the jobs board and two interview booths) and
-- commercial contracts (with a meeting table for 8). Each desk's service point is an invisible part
-- named ServicePoint (PlaceId "EnterpriseCenter", its Service; no JobType), 8 wide and 6 high on the
-- public side with 8 studs of clear floor in front. They stay inert: Config/CareerCenters keeps the
-- Center Planned until Gameplay opens it. The lifts' doors are scenery; the back rooms (the stair to
-- the gallery, the store, the service room, the restrooms, the staff room) are closed for now.
--
-- Outside: the forecourt (120 x 25) with a kerb ramp at the drop-off, two limestone planters, four
-- benches, two lamps that glow by their material, 12 bike spaces and four maples; the side walks to
-- North Avenue (17 wide; the hotel's greybox block trimmed to x 72, the annex's to -72) with four
-- more maples; the boulevard's turning circle (56 across, round an island with the monument; the
-- two accessible drop-off places either side of the kerb ramp); the van lay-by on North Avenue
-- (40 x 10 with a 44-stud taper at its west end and 6 at its east: enterprise-layby-check.luau).
--
-- Set aside to ServerStorage.GreyboxReplaced/Downtown, never deleted: the greybox's site 16 and its
-- forecourt. Trimmed in place (their first size and place kept in EnterpriseCenterSize and
-- EnterpriseCenterPosition attributes, so a rerun starts from them): the boulevard's last stretch
-- (the finished asphalt to z -1150 and its paint to -1166, which Entrance.luau now matches; the
-- greybox sidewalks to -1150 and the median to -1158), North Avenue's south sidewalk and bike lane
-- (cut at the lay-by, the bike lane dashed across it), and the hotel's and the annex's greybox
-- blocks. No unions: the circle's walk is straight pieces round the island, 0.03 below the forecourt
-- where they meet it, so nothing waits on a device loading a union's shape.
--
-- Lights: 15, none casting shadows (the plan allows 16; the closed restrooms don't need theirs).
-- Coordinates in studs; north is -Z; the front faces south (+Z), down the boulevard.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local H = require(script.Parent.Hospitality)
local K = require(script.Parent.CPKit)

local EC = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local F = Build.Finish

----------------------------------------------------------------------------------------------------
-- The plan's numbers
----------------------------------------------------------------------------------------------------
local Y0 = 0.8 -- the forecourt, the walks and the ground floor: one level, step-free
local ROAD_Y = 0.2
local B = { x0 = -55, x1 = 55, zf = -1240, zb = -1305 } -- the podium's outer faces
local IN = { x0 = -54, x1 = 54, zf = -1241, zb = -1304 } -- their inner faces
local CEIL = Y0 + 21 -- the wings' ceilings, level with the glass's head
local GAL = Y0 + 21 -- the galleries' floor slab (its underside)
local ATRIUM_TOP = Y0 + 34
local CIRCLE = { x = 0, z = -1188, r = 28, walk = 34, island = 10 }
local LAYBY = { x0 = 9, x1 = 49, z0 = -1319, z1 = -1309, west = 44, east = 6 }
local NAVE_WALK = { z0 = -1319, z1 = -1314 } -- North Avenue's south sidewalk
EC.LAYBY = LAYBY

local LIGHTS = 0

----------------------------------------------------------------------------------------------------
-- Looks
----------------------------------------------------------------------------------------------------
local LIME = { color = rgb(214, 206, 190), finish = { material = Enum.Material.Limestone } } -- Town Hall's
local LIME_DARK = { color = rgb(194, 183, 159), finish = { material = Enum.Material.Limestone } }
local GRANITE = { color = rgb(59, 61, 66), finish = { material = Enum.Material.Granite } }
local BRONZE = { color = rgb(94, 74, 51), finish = F.Metal }
local BRONZE_DARK = { color = rgb(58, 46, 32), finish = F.Metal }
local GLASS = { color = rgb(176, 204, 208), finish = F.Glass, transparency = 0.6 }
local LEAF = { color = rgb(176, 204, 208), finish = F.Glass, transparency = 0.6, collide = false }
local FROSTED = { color = rgb(236, 240, 240), finish = F.Glass, transparency = 0.25 }
local DARK_GLASS = { color = rgb(66, 92, 96), finish = F.Glass, transparency = 0.1, reflectance = 0.08 }
local TOWER_GLASS = { color = rgb(127, 162, 166), finish = F.Glass, transparency = 0.3, reflectance = 0.12 }
local TOWER_CORE = { color = rgb(46, 62, 66), shadow = false }
local OFFICE_LIGHT = { color = rgb(246, 232, 198), shadow = false }
local LANTERN_GLASS = { color = rgb(247, 230, 189), finish = F.Glass, transparency = 0.35, shadow = false }
local LANTERN = { color = rgb(232, 196, 126), finish = { material = Enum.Material.Neon }, shadow = false }
local BLIND = { color = rgb(231, 225, 211), finish = F.Fabric }
local PLASTER = { color = rgb(242, 237, 227), finish = F.Plaster }
local CEILING = { color = rgb(246, 244, 238), finish = F.Plaster, shadow = false }
local MARBLE = { color = rgb(228, 222, 210), finish = { material = Enum.Material.Marble } }
local CARPET_W = { color = rgb(92, 104, 96), finish = F.Fabric } -- the careers wing: sage
local CARPET_E = { color = rgb(96, 92, 104), finish = F.Fabric } -- business services: slate
local OAK = { color = rgb(176, 132, 88), finish = F.Wood }
local DARK = { color = rgb(48, 50, 54), finish = F.Metal }
local STEEL = { color = rgb(170, 174, 178), finish = F.Metal }
local WHITEBOARD = { color = rgb(246, 247, 246) }
local CORK = { color = rgb(58, 78, 66), finish = F.Fabric } -- the jobs board's felt
local PAPER = { color = rgb(250, 248, 240), collide = false, shadow = false }
local MAT = { color = rgb(48, 50, 52), finish = F.Fabric, collide = false }
local PAVING = { color = rgb(216, 205, 180), finish = { material = Enum.Material.Pavement } } -- Bridge Square's warm pavers
local RAMP = { color = rgb(214, 176, 62), finish = { material = Enum.Material.Concrete } } -- the kerb ramp, tactile yellow
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local PAINT = L.paint
local GHOST = { transparency = 1, collide = false, shadow = false }
local GROW = { color = rgb(255, 214, 150), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }

local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local SANS = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local SANS_M = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local CREAM = rgb(244, 236, 214)
local INK = rgb(34, 38, 44)
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left }

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

-- A part on one face of the podium: along the face b0..b1, d0..d1 out from the face (negative in).
local FS = { runsX = true, t = B.zf, out = 1 } -- the front, facing south
local FN = { runsX = true, t = B.zb, out = -1 } -- the back, facing North Avenue
local FW = { runsX = false, t = B.x0, out = -1 }
local FE = { runsX = false, t = B.x1, out = 1 }
local function onFace(parent, f, name, b0, b1, y0, y1, d0, d1, look)
	local p0, p1 = f.t + f.out * d0, f.t + f.out * d1
	if f.runsX then return R(parent, name, b0, p0, b1, p1, y0, y1, look) end
	return R(parent, name, p0, b0, p1, b1, y0, y1, look)
end

local function light(part, face, brightness, range, color)
	LIGHTS += 1
	return K.light(part, face, brightness, range, color or rgb(255, 238, 214))
end

-- Lines of lettering on a part's face (rows: { text, colour, top, bottom } as fractions, with
-- optional x0, x1, font, align).
local function words(part, face, rows, pps, font)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps or 40
	gui.LightInfluence = 0.6
	gui.Parent = part
	for _, r in rows do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		local x0, x1 = r.x0 or 0.05, r.x1 or 0.95
		l.Position = UDim2.fromScale(x0, r[3])
		l.Size = UDim2.fromScale(x1 - x0, r[4] - r[3])
		l.FontFace = r.font or font or SANS
		l.TextScaled = true
		l.TextWrapped = true
		l.Text = r[1]
		l.TextColor3 = r[2]
		l.TextXAlignment = r.align or Enum.TextXAlignment.Center
		l.Parent = gui
	end
	return gui
end

-- A sign: a dark bronze board with cream lettering (one line, or `rows`).
local function sign(parent, x0, z0, x1, z1, y0, y1, face, text, rows, look)
	local b = R(parent, "Sign", x0, z0, x1, z1, y0, y1, look or BRONZE_DARK)
	words(b, FACE[face], rows or { { text, CREAM, 0.14, 0.86 } }, 40, SANS)
	return b
end

local function servicePoint(parent, x0, z0, x1, z1, service)
	local p = R(parent, "ServicePoint", x0, z0, x1, z1, Y0, Y0 + 6, GHOST)
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("PlaceId", "EnterpriseCenter")
	p:SetAttribute("Service", service)
	return p
end

-- A desk: an oak top on two dark panel ends (along its longer side).
local function desk(parent, x0, z0, x1, z1, h)
	h = h or 3.0
	local m = WB.model(parent, "Desk")
	R(m, "Top", x0, z0, x1, z1, Y0 + h - 0.2, Y0 + h, OAK)
	if (z1 - z0) > (x1 - x0) then
		for _, z in { z0 + 0.3, z1 - 0.5 } do R(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, Y0, Y0 + h - 0.2, DARK) end
	else
		for _, x in { x0 + 0.3, x1 - 0.5 } do R(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, Y0, Y0 + h - 0.2, DARK) end
	end
	return m
end

-- A counter: a kick, a body and a stone top.
local function counter(parent, name, x0, z0, x1, z1, h, body, top)
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, Y0, Y0 + 0.4, DARK)
	R(m, "Body", x0, z0, x1, z1, Y0 + 0.4, Y0 + h - 0.2, body or OAK)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, Y0 + h - 0.2, Y0 + h, top or LIME)
	return m
end

-- Library pieces (GrindLineAssets). A chair faces `dir`, the way its sitter looks; walk-through.
local function chair(parent, x, z, dir)
	return H.prop(parent, "CateringConferenceChair", V(x, Y0, z), dir, nil, "soft")
end
-- The library's desk computers face +X (their user's side): `toward` is the user's side here.
local function computer(parent, x, z, y, toward)
	return H.prop(parent, "DeskComputer", V(x, y, z), V(toward.Z, 0, -toward.X), nil, "tiny")
end
local function plant(parent, x, z)
	return H.prop(parent, "HousePlant", V(x, Y0, z), V(0, 0, 1), nil, "soft")
end

-- A ceiling pendant (Town Hall's: a dark bronze body, a warm diffuser), lit or not.
local function pendant(parent, x, z, ceil, lit, range)
	local m = WB.model(parent, "Pendant")
	local y = ceil - 4.5
	R(m, "Body", x - 1.8, z - 1.8, x + 1.8, z + 1.8, y, y + 0.4, BRONZE_DARK)
	local d = R(m, "Diffuser", x - 1.65, z - 1.65, x + 1.65, z + 1.65, y - 0.08, y, { color = rgb(250, 234, 204), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	for _, s in { -1, 1 } do R(m, "Hanger", x + s * 1.3 - 0.04, z - 0.04, x + s * 1.3 + 0.04, z + 0.04, y + 0.4, ceil, BRONZE_DARK) end
	if lit then light(d, nil, 0.9, range or 26) end
	return m
end

-- Resizes `p` to the box (its height kept); its first size and place kept in attributes, so a
-- rerun starts from them.
local function original(p)
	local s, c = p:GetAttribute("EnterpriseCenterSize") or p.Size, p:GetAttribute("EnterpriseCenterPosition") or p.Position
	p:SetAttribute("EnterpriseCenterSize", s)
	p:SetAttribute("EnterpriseCenterPosition", c)
	return s, c
end
local function reshape(p, x0, x1, z0, z1, c)
	p.Size = V(x1 - x0, p.Size.Y, z1 - z0)
	p.Position = V((x0 + x1) / 2, c.Y, (z0 + z1) / 2)
end
local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do node = node and node:FindFirstChild(part) end
	return node
end

local function downtown()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	return wb:FindFirstChild("Downtown") or Build.model(wb, "Downtown", { Area = "Downtown Westbridge" })
end
local function center()
	local d = downtown()
	return d:FindFirstChild("EnterpriseCenter") or Build.model(d, "EnterpriseCenter", { PlaceId = "EnterpriseCenter", NoGrass = true })
end
local function streets()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	return wb:FindFirstChild("Streets") or Build.model(wb, "Streets", { Area = "Westbridge Streets" })
end
local function section(root, name)
	local old = root:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(root, name)
end

----------------------------------------------------------------------------------------------------
-- The podium's faces
----------------------------------------------------------------------------------------------------
local PIER = 1.3 -- the piers' half width
local GALLERY_W = 2.8 -- the gallery windows' half width

-- The glass in one bay (b0..b1): the pane set in, a transom at 15, mullions (the bay's middle unless
-- given); "blind" adds a pale blind drawn behind (a closed room), "frosted" is one frosted pane.
local function bay(m, f, b0, b1, kind, mullions)
	if kind == "solid" then
		onFace(m, f, "Panel", b0, b1, Y0 + 2, Y0 + 21, -1, 0.2, LIME)
		return
	end
	if kind == "frosted" then
		onFace(m, f, "Glass", b0, b1, Y0 + 2, Y0 + 21, -0.6, -0.4, FROSTED)
		onFace(m, f, "Transom", b0, b1, Y0 + 15, Y0 + 15.3, -0.7, -0.3, BRONZE)
		return
	end
	onFace(m, f, "Glass", b0, b1, Y0 + 2, Y0 + 21, -0.6, -0.4, GLASS)
	onFace(m, f, "Transom", b0, b1, Y0 + 15, Y0 + 15.3, -0.7, -0.3, BRONZE)
	for _, c in mullions or { (b0 + b1) / 2 } do
		onFace(m, f, "Mullion", c - 0.125, c + 0.125, Y0 + 2, Y0 + 21, -0.7, -0.3, BRONZE)
	end
	if kind == "blind" then onFace(m, f, "Blind", b0, b1, Y0 + 2.5, Y0 + 20.5, -0.95, -0.85, BLIND) end
end

-- One face: o.piers (centres), o.bays (a kind per bay, the corners' inner edges at o.a0 and o.a1),
-- o.mullions (per bay, optional), o.gaps (no base course: doors), o.uppers (the gallery windows'
-- centres). The bands run the face's full length o.e0..o.e1, past the corners by their depth.
local function face(m, f, o)
	local edges = { o.a0 }
	for _, c in o.piers do
		onFace(m, f, "Pier", c - PIER, c + PIER, 0, Y0 + 22, -1, 0.6, LIME)
		table.insert(edges, c - PIER)
		table.insert(edges, c + PIER)
	end
	table.insert(edges, o.a1)
	for i = 1, #edges // 2 do
		local kind = o.bays[i]
		if kind ~= "open" then bay(m, f, edges[2 * i - 1], edges[2 * i], kind, o.mullions and o.mullions[i]) end
	end
	-- the granite base course, broken at the doors and the entrance
	local a = o.e0 - 0.7
	local cuts = table.clone(o.gaps or {})
	table.sort(cuts, function(p, q) return p[1] < q[1] end)
	for _, g in cuts do
		onFace(m, f, "BaseCourse", a, g[1], 0, Y0 + 2, -1, 0.7, GRANITE)
		a = g[2]
	end
	onFace(m, f, "BaseCourse", a, o.e1 + 0.7, 0, Y0 + 2, -1, 0.7, GRANITE)
	onFace(m, f, "Head", o.e0 - 0.1, o.e1 + 0.1, Y0 + 21, Y0 + 22, -1, 0.1, BRONZE)
	onFace(m, f, "Frieze", o.e0 - 0.4, o.e1 + 0.4, Y0 + 22, Y0 + 29, -1, 0.4, LIME)
	onFace(m, f, "Band", o.e0 - 0.2, o.e1 + 0.2, Y0 + 29, Y0 + 34, -1, 0.2, LIME)
	for _, c in o.uppers do
		onFace(m, f, "GalleryFrame", c - GALLERY_W - 0.2, c + GALLERY_W + 0.2, Y0 + 29.4, Y0 + 33.8, 0.2, 0.26, BRONZE)
		onFace(m, f, "GalleryGlass", c - GALLERY_W, c + GALLERY_W, Y0 + 29.6, Y0 + 33.6, 0.26, 0.3, DARK_GLASS)
	end
	onFace(m, f, "Cornice", o.e0 - 1.5, o.e1 + 1.5, Y0 + 34, Y0 + 36, -1, 1.5, LIME_DARK)
end

-- A door in a back bay (a0..a1, inside b0..b1): bronze jambs and head, two closed dark leaves, the
-- limestone above, and a sign.
local function backDoor(m, b0, b1, a0, a1, text)
	local f = FN
	onFace(m, f, "Jamb", b0, a0, Y0, Y0 + 10.3, -1, 0.2, BRONZE)
	onFace(m, f, "Jamb", a1, b1, Y0, Y0 + 10.3, -1, 0.2, BRONZE)
	onFace(m, f, "DoorHead", a0, a1, Y0 + 10, Y0 + 10.3, -1, 0.2, BRONZE)
	local mid = (a0 + a1) / 2
	onFace(m, f, "DoorLeaf", a0, mid - 0.03, Y0, Y0 + 10, -0.6, -0.4, BRONZE_DARK)
	onFace(m, f, "DoorLeaf", mid + 0.03, a1, Y0, Y0 + 10, -0.6, -0.4, BRONZE_DARK)
	onFace(m, f, "Panel", b0, b1, Y0 + 10.3, Y0 + 21, -1, 0.2, LIME)
	local s = onFace(m, f, "DoorSign", a0 - 0.5, a1 + 0.5, Y0 + 11.2, Y0 + 12.6, 0.2, 0.3, BRONZE_DARK)
	words(s, FACE.N, { { text, CREAM, 0.15, 0.85 } }, 40, SANS)
	return s
end

local function podium(m)
	local p = WB.model(m, "Podium")
	-- the corner piers, wrapping both faces
	for _, sx in { -1, 1 } do
		for _, zc in { { B.zf - 2.4, B.zf + 0.6 }, { B.zb - 0.6, B.zb + 2.4 } } do
			R(p, "CornerPier", sx * (B.x1 + 0.6), zc[1], sx * (B.x1 - 2.4), zc[2], 0, Y0 + 22, LIME)
		end
	end
	local grid = {}
	for x = -50, 50, 10 do table.insert(grid, x) end

	-- the front: 11 bays of 10, the middle three the entrance; the two beside it closed rooms
	face(p, FS, {
		a0 = -52.6, a1 = 52.6, e0 = B.x0, e1 = B.x1,
		piers = { -45, -35, -25, -15, 15, 25, 35, 45 },
		bays = { "glass", "glass", "glass", "blind", "open", "blind", "glass", "glass", "glass" },
		gaps = { { -13.7, 13.7 } },
		uppers = grid,
	})
	-- the sides: six bays each, a mullion where the rooms' wall at z -1276 meets the glass
	local sp = {}
	for k = 5, 1, -1 do table.insert(sp, B.zf - 65 * k / 6) end
	for _, f in { FW, FE } do
		local edges = { -1302.6 }
		for _, c in sp do table.insert(edges, c - PIER); table.insert(edges, c + PIER) end
		table.insert(edges, -1242.4)
		local uppers, mull = {}, {}
		for i = 1, #edges // 2 do
			local b0, b1 = edges[2 * i - 1], edges[2 * i]
			table.insert(uppers, (b0 + b1) / 2)
			if b0 < -1276 and b1 > -1276 then mull[i] = { -1276 } end
		end
		face(p, f, {
			a0 = -1302.6, a1 = -1242.4, e0 = B.zb, e1 = B.zf,
			piers = sp,
			bays = { "blind", "glass", "glass", "glass", "glass", "glass" },
			mullions = mull,
			uppers = uppers,
		})
	end
	-- the back, on North Avenue: the staff door and the service door, the restrooms' frosted glass,
	-- closed rooms' blinds, the lift lobby's solid wall
	local bp = {}
	for x = -45, 45, 10 do table.insert(bp, x) end
	face(p, FN, {
		a0 = -52.6, a1 = 52.6, e0 = B.x0, e1 = B.x1,
		piers = bp,
		bays = { "blind", "blind", "open", "solid", "solid", "solid", "solid", "solid", "open", "frosted", "blind" },
		gaps = { { -33, -27 }, { 27, 33 } },
		uppers = grid,
	})
	backDoor(p, -33.7, -26.3, -33, -27, "STAFF ENTRANCE")
	backDoor(p, 26.3, 33.7, 27, 33, "DELIVERIES")
	local dl = onFace(p, FN, "DoorLight", 29, 31, Y0 + 13, Y0 + 13.3, 0.2, 1.2, GROW)
	dl:AddTag("WestbridgeNightLight")
	light(dl, Enum.NormalId.Bottom, 1.1, 18)

	-- the entrance: a glazed screen between the piers at x -15 and 15 with two sliding doors 8.4 wide
	-- (open, their leaves slid behind the fixed glass), mats inside
	local en = WB.model(p, "Entrance")
	for _, j in { { -13.7, -13.3 }, { -4.9, -4.6 }, { 4.6, 4.9 }, { 13.3, 13.7 } } do
		onFace(en, FS, "Mullion", j[1], j[2], Y0, Y0 + 21, -0.7, -0.3, BRONZE)
	end
	for _, d in { { -13.3, -4.9 }, { 4.9, 13.3 } } do
		onFace(en, FS, "DoorHead", d[1], d[2], Y0 + 10, Y0 + 10.3, -0.7, -0.3, BRONZE)
		onFace(en, FS, "Glass", d[1], d[2], Y0 + 10.3, Y0 + 21, -0.6, -0.4, GLASS)
		onFace(en, FS, "Mat", d[1], d[2], Y0, Y0 + 0.04, -3.6, -1, MAT)
	end
	onFace(en, FS, "Glass", -4.6, 4.6, Y0, Y0 + 21, -0.6, -0.4, GLASS)
	for _, lf in { { -17.5, -13.3, -1.2, -1.05 }, { -4.9, -0.7, -0.85, -0.7 }, { 0.7, 4.9, -0.85, -0.7 }, { 13.3, 17.5, -1.2, -1.05 } } do
		onFace(en, FS, "DoorLeaf", lf[1], lf[2], Y0, Y0 + 10, lf[3], lf[4], LEAF)
	end
	-- the canopy: a thin bronze slab on two tie rods, two downlights
	onFace(en, FS, "Canopy", -21, 21, Y0 + 13.6, Y0 + 15.2, 0, 6, BRONZE)
	onFace(en, FS, "Soffit", -20.6, 20.6, Y0 + 13.45, Y0 + 13.6, 0.3, 5.7, BRONZE_DARK)
	for _, x in { -7, 7 } do
		local dlt = onFace(en, FS, "Downlight", x - 1, x + 1, Y0 + 13.35, Y0 + 13.45, 2.6, 3.4, GROW)
		dlt:AddTag("WestbridgeNightLight")
		light(dlt, Enum.NormalId.Bottom, 1.0, 18)
	end
	for _, x in { -18, 18 } do
		local a, b = V(x, Y0 + 21, B.zf + 0.4), V(x, Y0 + 15.2, B.zf + 5.6)
		Build.part(en, "TieRod", V(0.22, 0.22, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), DARK)
	end
	-- the name on the frieze, in bronze (it keeps no draw limit: SignDistance's rule)
	local name = onFace(p, FS, "Name", -47, 47, Y0 + 23.2, Y0 + 27.8, 0.4, 0.45, GHOST)
	words(name, FACE.S, { { "WESTBRIDGE ENTERPRISE CENTER", rgb(112, 86, 54), 0, 1, x0 = 0, x1 = 1, font = SERIF } }, 20)
	-- the roof inside the cornice
	R(p, "Roof", IN.x0, IN.zb, IN.x1, IN.zf, Y0 + 35.3, Y0 + 35.8, { color = rgb(150, 146, 140), finish = { material = Enum.Material.Pebble } })
	return p
end

----------------------------------------------------------------------------------------------------
-- The tower, the lantern crown and the spire
----------------------------------------------------------------------------------------------------
local function tower(m)
	local t = WB.model(m, "Tower")
	local y0, y1 = Y0 + 35.8, Y0 + 130
	local x0, x1, z0, z1 = -35, 35, -1295, -1250
	R(t, "Core", x0 + 0.4, z0 + 0.4, x1 - 0.4, z1 - 0.4, y0, y1, TOWER_CORE)
	R(t, "Glass", -32, z1 - 0.3, 32, z1, y0, y1, TOWER_GLASS)
	R(t, "Glass", -32, z0, 32, z0 + 0.3, y0, y1, TOWER_GLASS)
	R(t, "Glass", x1 - 0.3, -1292, x1, -1253, y0, y1, TOWER_GLASS)
	R(t, "Glass", x0, -1292, x0 + 0.3, -1253, y0, y1, TOWER_GLASS)
	-- the lit floors behind the glass (pale, not glowing)
	for y = 48, 132, 12 do
		local top = math.min(Y0 + y - 0.7, y1 - 0.4)
		R(t, "OfficeLight", -33, z1 - 0.42, 33, z1 - 0.38, top - 0.5, top, OFFICE_LIGHT)
		R(t, "OfficeLight", -33, z0 + 0.38, 33, z0 + 0.42, top - 0.5, top, OFFICE_LIGHT)
	end
	-- the corner piers, the fins, the floor lines every 12
	for _, sx in { -1, 1 } do
		for _, zz in { { z1 - 3, z1 + 0.3 }, { z0 - 0.3, z0 + 3 } } do
			R(t, "CornerPier", sx * 32, zz[1], sx * (35.3), zz[2], y0, y1, LIME)
		end
	end
	for _, x in { -25, -15, -5, 5, 15, 25 } do
		R(t, "Fin", x - 0.8, z1 - 0.3, x + 0.8, z1 + 1.0, y0, y1, LIME)
		R(t, "Fin", x - 0.8, z0 - 1.0, x + 0.8, z0 + 0.3, y0, y1, LIME)
	end
	for _, z in { -1261.25, -1272.5, -1283.75 } do
		R(t, "Fin", x1 - 0.3, z - 0.8, x1 + 1.0, z + 0.8, y0, y1, LIME)
		R(t, "Fin", x0 - 1.0, z - 0.8, x0 + 0.3, z + 0.8, y0, y1, LIME)
	end
	for y = 48, 120, 12 do
		R(t, "FloorLine", x0 - 0.2, z0 - 0.2, x1 + 0.2, z1 + 0.2, Y0 + y - 0.5, Y0 + y + 0.5, BRONZE)
	end
	R(t, "Ledge", -36.5, -1296.5, 36.5, -1248.5, y1, Y0 + 132.5, LIME_DARK)

	-- the lantern crown: warm glass round a glowing core, limestone fins every 5
	local c = WB.model(m, "Crown")
	local cy0, cy1 = Y0 + 132.5, Y0 + 148
	local cx0, cx1, cz0, cz1 = -25, 25, -1287, -1257
	R(c, "Core", cx0 + 0.6, cz0 + 0.6, cx1 - 0.6, cz1 - 0.6, cy0, cy1, LANTERN)
	R(c, "Glass", cx0, cz1 - 0.3, cx1, cz1, cy0, cy1, LANTERN_GLASS)
	R(c, "Glass", cx0, cz0, cx1, cz0 + 0.3, cy0, cy1, LANTERN_GLASS)
	R(c, "Glass", cx1 - 0.3, cz0 + 0.3, cx1, cz1 - 0.3, cy0, cy1, LANTERN_GLASS)
	R(c, "Glass", cx0, cz0 + 0.3, cx0 + 0.3, cz1 - 0.3, cy0, cy1, LANTERN_GLASS)
	for x = cx0, cx1, 5 do
		R(c, "Fin", x - 0.6, cz1 - 0.3, x + 0.6, cz1 + 0.6, cy0, cy1, LIME)
		R(c, "Fin", x - 0.6, cz0 - 0.6, x + 0.6, cz0 + 0.3, cy0, cy1, LIME)
	end
	for z = cz0 + 5, cz1 - 5, 5 do
		R(c, "Fin", cx1 - 0.3, z - 0.6, cx1 + 0.6, z + 0.6, cy0, cy1, LIME)
		R(c, "Fin", cx0 - 0.6, z - 0.6, cx0 + 0.3, z + 0.6, cy0, cy1, LIME)
	end
	R(c, "Cornice", -26.5, -1288.5, 26.5, -1255.5, cy1, Y0 + 150, LIME_DARK)

	-- the spire: a bronze base, a small glowing drum, the needle (tapering in six pieces)
	local s = WB.model(m, "Spire")
	local at = V(0, 0, -1272)
	R(s, "Base", -5, -1277, 5, -1267, Y0 + 150, Y0 + 156, BRONZE)
	WB.disc(s, "Drum", at, 3.5, Y0 + 156, Y0 + 164, LANTERN)
	WB.disc(s, "Rim", at, 3.8, Y0 + 156, Y0 + 156.5, BRONZE)
	WB.disc(s, "Rim", at, 3.8, Y0 + 163.5, Y0 + 164, BRONZE)
	local r, y = 2.2, Y0 + 164
	for _, piece in { { 2.2, 6 }, { 1.7, 6 }, { 1.2, 5 }, { 0.8, 4 }, { 0.45, 3.5 }, { 0.2, 1.5 } } do
		r = piece[1]
		WB.disc(s, "Needle", at, r, y, y + piece[2], BRONZE)
		y += piece[2]
	end
	return t
end

----------------------------------------------------------------------------------------------------
-- Inside: the floor, the walls, the galleries
----------------------------------------------------------------------------------------------------
local OPENINGS = { -1256, -1269, -1284.5 } -- each room's 10-wide opening onto the atrium (centres)

local function shell(m)
	local s = WB.model(m, "Walls")
	-- floors: the atrium's marble (with the vestibule and the lift lobby), the wings' carpet
	R(s, "Floor", -24, IN.zb, 24, IN.zf, 0, Y0, MARBLE)
	R(s, "Floor", IN.x0, IN.zb, -24, IN.zf, 0, Y0, CARPET_W)
	R(s, "Floor", 24, IN.zb, IN.x1, IN.zf, 0, Y0, CARPET_E)
	-- the atrium's side walls, full depth, with the three openings (12 high)
	for _, sx in { -1, 1 } do
		local holes = {}
		for _, z in OPENINGS do table.insert(holes, { z - 5, z + 5, Y0, Y0 + 12 }) end
		K.wall(s, "Wall", false, IN.zb, IN.zf, math.min(sx * 24, sx * 24.4), math.max(sx * 24, sx * 24.4), Y0, CEIL, holes, LIME)
		-- the rooms' walls between them, and in front of the back rooms
		for _, z in { -1262, -1276, -1294 } do
			R(s, "Wall", sx * 24.4, z - 0.2, sx * IN.x1, z + 0.2, Y0, CEIL, PLASTER)
		end
		-- the back rooms' partitions (closed: the stair and store; the service room, restrooms, staff)
		for _, x in (sx < 0 and { -40 } or { 34, 46 }) do
			R(s, "Wall", x - 0.2, IN.zb, x + 0.2, -1294.2, Y0, CEIL, PLASTER)
		end
		-- the wings' ceilings (over the galleries' slab where it reaches)
		R(s, "Ceiling", sx * IN.x1, IN.zf, sx * 24, -1248, CEIL, CEIL + 0.3, CEILING)
		R(s, "Ceiling", sx * IN.x1, -1290, sx * 24, IN.zb, CEIL, CEIL + 0.3, CEILING)
		R(s, "Ceiling", sx * IN.x1, -1248, sx * 30, -1290, CEIL, CEIL + 0.3, CEILING)
		-- the vestibule's side walls and the closed front rooms beside it
		R(s, "Wall", sx * 14, IN.zf, sx * 14.4, -1247.6, Y0, Y0 + 16.3, PLASTER)
		-- the lift lobby's side walls
		R(s, "Wall", sx * 14, -1290.4, sx * 14.4, IN.zb, Y0, Y0 + 16, PLASTER)
	end
	-- the atrium's south wall: the opening from the vestibule (12 wide, 12 high), a clerestory over
	-- the vestibule's ceiling (the light from the front's glass); above the galleries, wider
	K.wall(s, "Wall", true, -24, 24, -1248, -1247.6, Y0, CEIL, { { -6, 6, Y0, Y0 + 12 }, { -12, 12, Y0 + 17, CEIL } }, LIME)
	R(s, "Clerestory", -12, -1247.85, 12, -1247.75, Y0 + 17, CEIL, GLASS)
	R(s, "Wall", -30.4, -1248, 30.4, -1247.6, CEIL, ATRIUM_TOP, LIME)
	R(s, "Ceiling", -14, IN.zf, 14, -1247.6, Y0 + 16, Y0 + 16.3, CEILING)
	-- the north wall: the opening to the lifts (10 wide); the free wall x 5 to 24 stays clear
	K.wall(s, "Wall", true, -24, 24, -1290.4, -1290, Y0, CEIL, { { -5, 5, Y0, Y0 + 12 } }, LIME)
	R(s, "Ceiling", -14, -1290.4, 14, IN.zb, Y0 + 16, Y0 + 16.3, CEILING)
	R(s, "Ceiling", -30.4, -1296.4, 30.4, -1247.6, ATRIUM_TOP, ATRIUM_TOP + 0.4, CEILING)

	-- the galleries on three sides (offices, closed): the slab, a glass balustrade with a bronze
	-- rail, the office fronts behind with frosted panels
	local g = WB.model(m, "Galleries")
	for _, sx in { -1, 1 } do
		R(g, "Slab", sx * 24, -1290, sx * 30, -1248, GAL, GAL + 1, PLASTER)
		R(g, "Balustrade", sx * 24.1, -1290, sx * 24.3, -1248, GAL + 1, GAL + 4.5, GLASS)
		R(g, "Rail", sx * 24.05, -1290, sx * 24.35, -1248, GAL + 4.5, GAL + 4.7, BRONZE)
		R(g, "OfficeFront", sx * 30, -1296.4, sx * 30.4, -1248, GAL + 1, ATRIUM_TOP, PLASTER)
		for _, z in { -1255, -1269, -1283 } do
			R(g, "OfficeGlass", sx * 29.95, z - 5, sx * 30, z + 5, GAL + 2, GAL + 10.5, FROSTED)
		end
		-- the wing's name on the slab's edge, facing the atrium
		local hdr = R(g, "WingName", sx * 23.9, -1279, sx * 23.95, -1259, GAL + 0.15, GAL + 0.85, GHOST)
		words(hdr, sx < 0 and FACE.E or FACE.W, { { sx < 0 and "CAREERS AND TRAINING" or "BUSINESS SERVICES", rgb(112, 86, 54), 0, 1, x0 = 0, x1 = 1 } }, 40)
	end
	R(g, "Slab", -30, -1296, 30, -1290, GAL, GAL + 1, PLASTER)
	R(g, "Balustrade", -24, -1290.3, 24, -1290.1, GAL + 1, GAL + 4.5, GLASS)
	R(g, "Rail", -24, -1290.35, 24, -1290.05, GAL + 4.5, GAL + 4.7, BRONZE)
	R(g, "OfficeFront", -30, -1296.4, 30, -1296, GAL + 1, ATRIUM_TOP, PLASTER)
	for _, x in { -16, 0, 16 } do
		R(g, "OfficeGlass", x - 6, -1296, x + 6, -1295.95, GAL + 2, GAL + 10.5, FROSTED)
	end
	return s
end

----------------------------------------------------------------------------------------------------
-- Inside: the atrium, the six desks
----------------------------------------------------------------------------------------------------
local function atriumSign(parent, sx, z, text)
	local x = sx * 23.85
	return sign(parent, x, z - 4.5, x + sx * 0.12, z + 4.5, Y0 + 13, Y0 + 14.8, sx < 0 and "E" or "W", text)
end

local function atrium(m)
	local a = WB.model(m, "Atrium")
	-- the welcome desk: a bronze-fronted counter with a limestone top, two staff places behind
	counter(a, "WelcomeDesk", -8, -1265, 8, -1262, 3.6, BRONZE, LIME)
	local front = R(a, "DeskFront", -6, -1261.9, 6, -1261.85, Y0 + 1.4, Y0 + 2.8, GHOST)
	words(front, FACE.S, { { "WELCOME  ·  INFORMATION", CREAM, 0, 1, x0 = 0, x1 = 1 } }, 40)
	for _, x in { -3.5, 3.5 } do
		chair(a, x, -1266.6, V(0, 0, 1))
		computer(a, x + 1.4, -1264.0, Y0 + 3.6, V(0, 0, -1))
	end
	-- the two lounges: sofas facing each other over a low table, on a rug
	for _, sx in { -1, 1 } do
		local x = sx * 15
		R(a, "Rug", x - 5, -1257.5, x + 5, -1248.8, Y0, Y0 + 0.03, { color = rgb(150, 136, 116), finish = F.Fabric, collide = false })
		H.prop(a, "Sofa", V(x, Y0, -1255.4), V(0, 0, 1), nil, "solid")
		H.prop(a, "Sofa", V(x, Y0, -1250.6), V(0, 0, -1), nil, "solid")
		R(a, "LowTable", x - 1.6, -1253.8, x + 1.6, -1252.2, Y0 + 1.25, Y0 + 1.45, OAK)
		R(a, "LowTableBase", x - 1.2, -1253.4, x + 1.2, -1252.6, Y0, Y0 + 1.25, DARK)
	end
	-- the floor inlay before the welcome desk: three discs, granite, bronze, granite
	WB.disc(a, "Inlay", V(0, 0, -1256), 4.5, Y0, Y0 + 0.02, { color = rgb(70, 72, 76), finish = { material = Enum.Material.Granite }, collide = false })
	WB.disc(a, "Inlay", V(0, 0, -1256), 3.9, Y0, Y0 + 0.03, { color = rgb(150, 112, 64), finish = F.Metal, collide = false })
	WB.disc(a, "Inlay", V(0, 0, -1256), 3.3, Y0, Y0 + 0.04, { color = rgb(70, 72, 76), finish = { material = Enum.Material.Granite }, collide = false })
	-- the light sculpture: three glowing discs on cables, bronze rims (one light each)
	local ls = WB.model(a, "LightSculpture")
	for i, d in { { 4.6, 26 }, { 3.6, 22.5 }, { 2.6, 19 } } do
		local at = V(0, 0, -1284)
		WB.disc(ls, "Rim", at, d[1] + 0.25, Y0 + d[2] - 0.05, Y0 + d[2] + 0.35, { color = rgb(150, 112, 64), finish = F.Metal, collide = false })
		local glow = WB.disc(ls, "Glow", at, d[1], Y0 + d[2] - 0.12, Y0 + d[2] + 0.42, { color = rgb(255, 230, 186), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
		light(glow, nil, 1.1, if i == 1 then 34 else 26)
		for _, k in { 0, 1, 2 } do
			local ang = k * math.pi * 2 / 3 + i
			local cx, cz = math.cos(ang) * (d[1] - 0.4), -1284 + math.sin(ang) * (d[1] - 0.4)
			R(ls, "Cable", cx - 0.03, cz - 0.03, cx + 0.03, cz + 0.03, Y0 + d[2] + 0.35, ATRIUM_TOP, DARK).CanCollide = false
		end
	end
	for _, p in { { -22, -1276.75 }, { 22, -1276.75 }, { -21.5, -1250 }, { 21.5, -1250 } } do plant(a, p[1], p[2]) end
	-- the room signs over the openings
	atriumSign(a, -1, OPENINGS[1], "CAREER GUIDANCE")
	atriumSign(a, -1, OPENINGS[2], "CERTIFICATIONS")
	atriumSign(a, -1, OPENINGS[3], "TRAINING")
	atriumSign(a, 1, OPENINGS[1], "REGISTRATION · LICENSING")
	atriumSign(a, 1, OPENINGS[2], "RECRUITMENT")
	atriumSign(a, 1, OPENINGS[3], "COMMERCIAL CONTRACTS")
	-- the vestibule: a directory on its west wall
	local dir = R(a, "Directory", -14.0, -1246.6, -13.88, -1242.2, Y0 + 3, Y0 + 9.4, BRONZE_DARK)
	words(dir, FACE.E, {
		{ "WESTBRIDGE ENTERPRISE CENTER", CREAM, 0.05, 0.16, font = SERIF },
		{ "WEST  ·  CAREERS AND TRAINING", rgb(214, 190, 140), 0.24, 0.33 },
		{ "Career guidance  ·  Certifications  ·  Training", CREAM, 0.35, 0.43, font = SANS_M },
		{ "EAST  ·  BUSINESS SERVICES", rgb(214, 190, 140), 0.53, 0.62 },
		{ "Registration and licensing  ·  Recruitment", CREAM, 0.64, 0.72, font = SANS_M },
		{ "Commercial contracts", CREAM, 0.73, 0.81, font = SANS_M },
		{ "Welcome desk ahead", rgb(214, 190, 140), 0.88, 0.95, font = SANS_M },
	}, 40)
	-- the lifts (scenery): three pairs of steel doors in bronze surrounds, a floor indicator each
	local lf = WB.model(a, "Lifts")
	for _, x in { -8, 0, 8 } do
		R(lf, "Surround", x - 3, IN.zb, x + 3, IN.zb + 0.1, Y0, Y0 + 9.6, BRONZE)
		R(lf, "LiftDoor", x - 2.5, IN.zb + 0.1, x - 0.02, IN.zb + 0.22, Y0, Y0 + 9, STEEL)
		R(lf, "LiftDoor", x + 0.02, IN.zb + 0.1, x + 2.5, IN.zb + 0.22, Y0, Y0 + 9, STEEL)
		local ind = R(lf, "Indicator", x - 1, IN.zb + 0.1, x + 1, IN.zb + 0.2, Y0 + 10.1, Y0 + 10.8, { color = rgb(24, 28, 34), finish = F.Glass })
		words(ind, FACE.S, { { "G", rgb(255, 196, 110), 0.1, 0.9 } }, 40)
	end
	for _, x in { -4, 4 } do R(lf, "CallButtons", x - 0.3, IN.zb + 0.1, x + 0.3, IN.zb + 0.18, Y0 + 3.6, Y0 + 4.6, STEEL) end
	pendant(lf, 0, -1297, Y0 + 16, false)
	pendant(a, 0, -1244.3, Y0 + 16, false)
	return a
end

local function westWing(m)
	local w = WB.model(m, "CareersAndTraining")
	-- desk 1, career guidance: three advisers' desks facing north, the advisers by the front glass
	local d1 = WB.model(w, "CareerGuidance")
	for _, x in { -50, -41, -32 } do
		desk(d1, x, -1247, x + 6, -1244, 3.0)
		chair(d1, x + 3, -1242.6, V(0, 0, -1))
		computer(d1, x + 4.6, -1245.0, Y0 + 3.0, V(0, 0, 1))
		for _, dx in { 1.5, 4.5 } do chair(d1, x + dx, -1248.7, V(0, 0, 1)) end
		servicePoint(d1, x - 1, -1247.6, x + 7, -1247, "CareerGuidance")
	end
	pendant(d1, -46, -1252, CEIL, true)
	pendant(d1, -32, -1252, CEIL, true)
	plant(d1, -26.6, -1259.6)
	plant(d1, -52.4, -1259.6)
	-- desk 2, specialized certifications: the counter along the west wall, its staff behind it
	local d2 = WB.model(w, "Certifications")
	counter(d2, "CertificationCounter", -51, -1274, -49, -1264, 3.4)
	chair(d2, -52.6, -1269, V(1, 0, 0))
	computer(d2, -50.3, -1271.2, Y0 + 3.4, V(-1, 0, 0))
	servicePoint(d2, -49, -1273, -48.4, -1265, "SpecializedCertification")
	sign(d2, IN.x0, -1273, IN.x0 + 0.12, -1265, Y0 + 11, Y0 + 13.4, "E", "SPECIALIZED CERTIFICATIONS")
	pendant(d2, -40, -1269, CEIL, true)
	plant(d2, -26.6, -1274.8)
	-- desk 3, advanced training: the classroom for 12 facing the board, the instructor's desk east
	local d3 = WB.model(w, "Classroom")
	for row = 0, 2 do
		for col = 0, 3 do
			local x0, z0 = -53 + col * 4.5, -1287 + row * 3.6
			R(d3, "StudentDesk", x0, z0, x0 + 3.5, z0 + 1.4, Y0 + 2.6, Y0 + 2.8, OAK)
			R(d3, "DeskPanel", x0 + 0.2, z0 + 0.05, x0 + 3.3, z0 + 0.25, Y0, Y0 + 2.6, DARK)
			chair(d3, x0 + 1.75, z0 + 2.3, V(0, 0, -1))
		end
	end
	R(d3, "BoardFrame", -52.2, -1293.8, -39.8, -1293.7, Y0 + 3.8, Y0 + 10.2, DARK)
	local board = R(d3, "Whiteboard", -52, -1293.7, -40, -1293.6, Y0 + 4, Y0 + 10, WHITEBOARD)
	words(board, FACE.S, {
		{ "ADVANCED TRAINING", INK, 0.08, 0.22 },
		{ "Today: planning a job from quote to invoice", rgb(52, 80, 132), 0.34, 0.44, font = SANS_M },
		{ "1. Measure  ·  2. Price  ·  3. Schedule  ·  4. Deliver", rgb(52, 80, 132), 0.52, 0.62, font = SANS_M },
	}, 40)
	desk(d3, -33, -1291.5, -28, -1289.5, 3.0)
	chair(d3, -30.5, -1292.6, V(0, 0, 1))
	computer(d3, -29.2, -1290.9, Y0 + 3.0, V(0, 0, -1))
	servicePoint(d3, -34.5, -1289.5, -26.5, -1288.9, "AdvancedTraining")
	pendant(d3, -45, -1282, CEIL, true)
	pendant(d3, -33, -1284, CEIL, true)
	return w
end

local function eastWing(m)
	local e = WB.model(m, "BusinessServices")
	-- desk 4, business registration and licensing: a counter with two windows 10 apart, its staff
	-- on the south side, a glass screen above
	local d4 = WB.model(e, "RegistrationLicensing")
	counter(d4, "Counter", 30, -1251, 52, -1249, 3.4)
	local top = Y0 + 3.4
	for _, g in { { 30, 34 }, { 38, 44 }, { 48, 52 } } do R(d4, "Screen", g[1], -1250.1, g[2], -1249.9, top, top + 4.1, GLASS) end
	for _, g in { { 34, 38 }, { 44, 48 } } do R(d4, "Screen", g[1], -1250.1, g[2], -1249.9, top + 3.1, top + 4.1, GLASS) end
	R(d4, "Header", 30, -1250.3, 52, -1249.7, top + 4.1, top + 5.6, BRONZE_DARK)
	for _, w in { { 36, "WINDOW 1  ·  BUSINESS REGISTRATION", "BusinessRegistration" }, { 46, "WINDOW 2  ·  LICENSING", "Licensing" } } do
		local s = R(d4, "WindowSign", w[1] - 4.8, -1250.35, w[1] + 4.8, -1250.3, top + 4.3, top + 5.4, GHOST)
		words(s, FACE.N, { { w[2], CREAM, 0.1, 0.9, x0 = 0, x1 = 1 } }, 40)
		chair(d4, w[1], -1247.4, V(0, 0, -1))
		computer(d4, w[1] - 1.6, -1249.5, top, V(0, 0, 1))
		servicePoint(d4, w[1] - 4, -1251.6, w[1] + 4, -1251, w[3])
	end
	pendant(d4, 33, -1256, CEIL, true)
	pendant(d4, 47, -1256, CEIL, true)
	plant(d4, 26.6, -1259.6)
	plant(d4, 52.4, -1243)
	-- desk 5, employee recruitment: the jobs board on the east wall, two interview booths
	local d5 = WB.model(e, "Recruitment")
	R(d5, "BoardFrame", IN.x1 - 0.2, -1274.2, IN.x1, -1263.8, Y0 + 2.8, Y0 + 10.7, BRONZE)
	local jb = R(d5, "JobsBoard", IN.x1 - 0.3, -1274, IN.x1 - 0.2, -1264, Y0 + 3, Y0 + 10.5, CORK)
	words(jb, FACE.W, { { "JOBS BOARD", CREAM, 0.03, 0.14 } }, 40)
	local r = Random.new(1605)
	for i = 0, 7 do
		local col, row = i % 4, i // 4
		local z = -1273 + col * 2.4 + r:NextNumber(-0.2, 0.2)
		local y = Y0 + 4 + row * 3 + r:NextNumber(-0.3, 0.3)
		R(d5, "Notice", IN.x1 - 0.33, z, IN.x1 - 0.3, z + 1.7, y, y + 2.2, PAPER)
	end
	servicePoint(d5, IN.x1 - 0.9, -1273, IN.x1 - 0.3, -1265, "EmployeeRecruitment")
	-- (the booths stand against the room's north wall, so the way in from the opening past their open
	-- fronts is 7.6 wide: the survey measured 5.4 with them 1.8 further south)
	for i, b in { { 28, 35 }, { 37, 44 } } do
		local bo = WB.model(d5, "InterviewBooth")
		R(bo, "Glass", b[1], -1275.8, b[2], -1275.6, Y0, Y0 + 8, GLASS)
		R(bo, "Glass", b[1], -1275.6, b[1] + 0.2, -1269.8, Y0, Y0 + 8, GLASS)
		R(bo, "Glass", b[2] - 0.2, -1275.6, b[2], -1269.8, Y0, Y0 + 8, GLASS)
		R(bo, "Rail", b[1], -1275.8, b[2], -1269.8, Y0 + 8, Y0 + 8.25, BRONZE).CanCollide = false
		local cx = (b[1] + b[2]) / 2
		desk(bo, cx - 2, -1274.2, cx + 2, -1272.4, 3.0)
		chair(bo, cx, -1275.0, V(0, 0, 1))
		chair(bo, cx, -1271.4, V(0, 0, -1))
		local lab = R(bo, "Label", b[1] + 0.21, -1274.3, b[1] + 0.24, -1271.3, Y0 + 6.2, Y0 + 7, GHOST)
		words(lab, FACE.E, { { "INTERVIEW " .. i, INK, 0, 1 } }, 40)
	end
	pendant(d5, 40, -1266, CEIL, true)
	-- desk 6, commercial contracts: the contracts desk facing the opening, a whiteboard, the meeting
	-- table for 8
	local d6 = WB.model(e, "CommercialContracts")
	desk(d6, 33, -1291, 35, -1281, 3.0)
	chair(d6, 36.4, -1286, V(-1, 0, 0))
	computer(d6, 34.0, -1284.0, Y0 + 3.0, V(1, 0, 0))
	servicePoint(d6, 32.4, -1290, 33, -1282, "CommercialContracts")
	R(d6, "BoardFrame", IN.x1 - 0.1, -1292.2, IN.x1, -1283.8, Y0 + 3.8, Y0 + 9.2, DARK)
	local wbd = R(d6, "Whiteboard", IN.x1 - 0.2, -1292, IN.x1 - 0.1, -1284, Y0 + 4, Y0 + 9, WHITEBOARD)
	words(wbd, FACE.W, {
		{ "CONTRACT PIPELINE", INK, 0.08, 0.24 },
		{ "Tender  →  Quote  →  Signed  →  Delivered", rgb(52, 80, 132), 0.42, 0.56, font = SANS_M },
	}, 40)
	R(d6, "TableTop", 40, -1291, 50, -1286, Y0 + 2.8, Y0 + 3.0, OAK)
	for _, x in { 42, 48 } do R(d6, "TableBase", x - 0.6, -1289.3, x + 0.6, -1287.7, Y0, Y0 + 2.8, DARK) end
	for _, x in { 41.5, 44.5, 47.5 } do
		chair(d6, x, -1292.3, V(0, 0, 1))
		chair(d6, x, -1284.7, V(0, 0, -1))
	end
	chair(d6, 38.8, -1288.5, V(1, 0, 0))
	chair(d6, 51.2, -1288.5, V(-1, 0, 0))
	pendant(d6, 45, -1288.5, CEIL, true)
	plant(d6, 26.6, -1292.6)
	return e
end

----------------------------------------------------------------------------------------------------
-- The forecourt and the side walks
----------------------------------------------------------------------------------------------------
local function grass(parent, r, x, z, y)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.3))
end
local function shrub(parent, r, x, z, y, s)
	return Scene.place(parent, "Boxwood", CFrame.new(x, y, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), s or r:NextNumber(1.0, 1.2))
end

local function treePit(parent, x, z, y)
	WB.disc(parent, "TreeGrate", V(x, 0, z), 2.2, y, y + 0.03, { color = rgb(44, 46, 50), finish = F.Metal, collide = false })
	WB.disc(parent, "TreePit", V(x, 0, z), 1.7, y, y + 0.04, { color = L.mulch.color, finish = L.mulch.finish, collide = false })
end

local function forecourt(m)
	local f = WB.model(m, "Forecourt")
	-- the paving, with the kerb ramp at the drop-off (rising north from the road, 4 long)
	R(f, "Paving", -60, -1240, -2.5, -1215, 0, Y0, PAVING)
	R(f, "Paving", 2.5, -1240, 60, -1215, 0, Y0, PAVING)
	R(f, "Paving", -2.5, -1240, 2.5, -1219, 0, Y0, PAVING)
	R(f, "RampBase", -2.5, -1219, 2.5, -1215, 0, ROAD_Y, PAVING)
	local turn = math.pi -- rising toward -Z
	Build.part(f, "KerbRamp", V(5, Y0 - ROAD_Y, 4), CFrame.new(0, (ROAD_Y + Y0) / 2, -1217) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = RAMP.color, finish = RAMP.finish })
	-- two limestone planters of boxwood and grass, four benches before them
	local r = Random.new(1616)
	for _, sx in { -1, 1 } do
		local x0, x1 = math.min(sx * 16, sx * 32), math.max(sx * 16, sx * 32)
		local pl = WB.model(f, "Planter")
		R(pl, "Stone", x0, -1236, x1, -1232, Y0, Y0 + 2.2, LIME)
		R(pl, "Soil", x0 + 0.35, -1235.65, x1 - 0.35, -1232.35, Y0 + 2.2, Y0 + 2.25, L.mulch)
		for x = x0 + 1.2, x1 - 1.0, 2.25 do shrub(pl, r, x, -1234.9, Y0 + 2.25) end
		for x = x0 + 2.3, x1 - 1.5, 2.6 do grass(pl, r, x, -1233.1, Y0 + 2.25) end
		for _, bx in { 21, 27 } do WB.bench(f, V(sx * bx, Y0, -1229), V(sx * bx, Y0, -1220)) end
	end
	-- two lamps that glow by their material (no light of their own)
	for _, sx in { -1, 1 } do
		local post = WB.lamp(f, V(sx * 37, Y0, -1238), 1)
		local bulb = post and post:FindFirstChild("Bulb")
		if bulb then
			for _, l in bulb:GetChildren() do if l:IsA("Light") then l:Destroy() end end
			bulb.Shape = Enum.PartType.Ball
			bulb.Size = V(0.7, 0.7, 0.7)
			bulb.Material = Enum.Material.Neon
			bulb.Color = rgb(255, 214, 160)
			bulb.Transparency = 0
		end
	end
	-- 12 bike spaces: six hoops at the east end of the front wall
	for i = 0, 5 do K.bikeHoop(f, V(41.5 + i * 2.6, Y0, -1232.5)) end
	-- the drop-off's accessible-parking signs, their lettering toward the bays (the library sign's
	-- lettering is on the side its pivot faces away from)
	for _, sx in { -1, 1 } do
		H.prop(f, "TCSignAccessibleParking", V(sx * 6.2, Y0, -1216.6), V(0, 0, -1), nil, "solid")
	end
	-- four maples on the forecourt in tree grates
	local t = WB.model(f, "Trees")
	for i, x in { -50, -38, 38, 50 } do
		treePit(t, x, -1222, Y0)
		WB.tree(t, "StoreMaple", x, -1222, 0.95, 1600 + i, Y0, true) -- as given (Executive Development, 2026-12-26): a smaller crown would bring its leaves lower over the walks
	end
	return f
end

local function walks(m)
	local w = WB.model(m, "Walks")
	R(w, "Walk", -72, -1314, -55, B.zf, 0, Y0, PAVING)
	R(w, "Walk", 55, -1314, 72, B.zf, 0, Y0, PAVING)
	local t = WB.model(w, "Trees")
	for i, p in { { -63.5, -1262 }, { -63.5, -1290 }, { 63.5, -1262 }, { 63.5, -1290 } } do
		treePit(t, p[1], p[2], Y0)
		WB.tree(t, "StoreMaple", p[1], p[2], 0.95, 1610 + i, Y0, true) -- as given (Executive Development, 2026-12-26): a smaller crown would bring its leaves lower over the walks
	end
	return w
end

----------------------------------------------------------------------------------------------------
-- The turning circle (in Westbridge.Streets)
----------------------------------------------------------------------------------------------------
local function circle()
	local c = section(streets(), "EnterpriseCircle")
	local cz = CIRCLE.z
	-- the asphalt: the disc, the straight sides to z -1166 and the flare to the boulevard at -1150
	-- (the disc's northmost stud lies under the forecourt's paving, where the kerb is straight)
	local road = WB.model(c, "Road")
	WB.disc(road, "Asphalt", V(0, 0, cz), CIRCLE.r + 0.1, 0, ROAD_Y - 0.01, L.asphalt)
	R(road, "Asphalt", -28, cz, 28, -1166, 0, ROAD_Y, L.asphalt)
	R(road, "Asphalt", -24, -1166, 24, -1150, 0, ROAD_Y, L.asphalt)
	for _, sx in { -1, 1 } do
		WB.triangle(road, "Asphalt", V(sx * 24, ROAD_Y / 2, -1150), V(sx * 28, ROAD_Y / 2, -1166), V(sx * 24, ROAD_Y / 2, -1166), ROAD_Y, L.asphalt)
	end
	-- the walk round it: 24 straight pieces round the north half (0.03 below the forecourt, which
	-- covers them where they meet), the sides' boxes, the flares' boxes and triangles
	local walk = WB.model(c, "Walk")
	local WALKTOP = Y0 - 0.03
	local n = 24
	for i = 0, n - 1 do
		local a = math.pi + math.pi * (i + 0.5) / n
		local u = V(math.cos(a), 0, math.sin(a))
		local half = CIRCLE.walk * math.tan(math.pi / n / 2) + 0.05
		local mid = V(0, 0, cz) + u * ((CIRCLE.r + CIRCLE.walk) / 2)
		-- skip a piece the forecourt covers entirely (all of it north of z -1215)
		local t = V(-u.Z, 0, u.X)
		local south = -math.huge
		for _, rr in { CIRCLE.r, CIRCLE.walk } do
			for _, s in { -1, 1 } do south = math.max(south, (V(0, 0, cz) + u * rr + t * s * half).Z) end
		end
		if south > -1215 then
			Build.part(walk, "Sidewalk", V(CIRCLE.walk - CIRCLE.r, WALKTOP, half * 2), CFrame.lookAt(V(mid.X, WALKTOP / 2, mid.Z), V(mid.X, WALKTOP / 2, mid.Z) + u), L.walk)
		end
	end
	for _, sx in { -1, 1 } do
		R(walk, "Sidewalk", sx * 28, cz, sx * 34, -1166, 0, Y0, L.walk)
		R(walk, "Sidewalk", sx * 28, -1166, sx * 30, -1150, 0, Y0, L.walk)
		WB.triangle(walk, "Sidewalk", V(sx * 30, Y0 / 2, -1150), V(sx * 34, Y0 / 2, -1166), V(sx * 30, Y0 / 2, -1166), Y0, L.walk)
		WB.triangle(walk, "Sidewalk", V(sx * 28, Y0 / 2, -1150), V(sx * 24, Y0 / 2, -1150), V(sx * 28, Y0 / 2, -1166), Y0, L.walk)
	end
	-- the island: a limestone kerb, low planting round the monument
	local isl = WB.model(c, "Island")
	WB.disc(isl, "Kerb", V(0, 0, cz), CIRCLE.island, 0, 0.95, LIME)
	WB.disc(isl, "Bed", V(0, 0, cz), CIRCLE.island - 0.5, 0, 1.0, L.mulch)
	WB.noGrass(isl, -CIRCLE.island, cz - CIRCLE.island, CIRCLE.island, cz + CIRCLE.island)
	local mon = WB.model(isl, "Monument")
	R(mon, "Base", -8.4, cz - 1.4, 8.4, cz + 1.4, 1.0, 1.5, GRANITE)
	local wall = R(mon, "Stone", -8, cz - 1, 8, cz + 1, 1.5, 4.4, LIME)
	R(mon, "Cap", -8.2, cz - 1.2, 8.2, cz + 1.2, 4.4, 4.7, LIME_DARK)
	for _, fc in { FACE.S, FACE.N } do
		words(wall, fc, {
			{ "WESTBRIDGE", rgb(112, 86, 54), 0.1, 0.5, font = SERIF },
			{ "ENTERPRISE CENTER", rgb(112, 86, 54), 0.56, 0.86, font = SERIF },
		}, 24)
	end
	local r = Random.new(1688)
	for _, sz in { -1, 1 } do
		-- a boxwood row each side of the monument, grass round the island's edge
		for x = -7, 7, 2.3 do shrub(isl, r, x, cz + sz * 2.6, 1.0, 1.0) end
		for k = 0, 6 do
			local a = (sz < 0 and math.pi or 0) + math.pi * (k + 0.5) / 7
			grass(isl, r, math.cos(a) * 7.6, cz + math.sin(a) * 7.6, 1.0)
		end
	end
	-- paint: the dashed guide round the island, the arrows in and out, the accessible places
	local paint = WB.model(c, "Paint")
	for _, span in { { 20, 160 }, { 200, 340 } } do
		local a0, a1 = math.rad(span[1]), math.rad(span[2])
		local len = 19 * (a1 - a0)
		local dashes = math.floor(len / 6)
		for k = 0, dashes - 1 do
			local s0 = a0 + (a1 - a0) * (k + 0.25) / dashes
			local s1 = a0 + (a1 - a0) * (k + 0.75) / dashes
			WB.line(paint, V(math.cos(s0) * 19, 0, cz + math.sin(s0) * 19), V(math.cos(s1) * 19, 0, cz + math.sin(s1) * 19), 0.35, PAINT, ROAD_Y)
		end
	end
	for _, ar in { { 12, -1152, -1172 }, { -12, -1172, -1152 } } do
		local x, z0, z1 = ar[1], ar[2], ar[3]
		local dir = if z1 < z0 then -1 else 1
		WB.line(paint, V(x, 0, z0), V(x, 0, z1 - dir * 3), 0.8, PAINT, ROAD_Y)
		local y = ROAD_Y + 0.015
		WB.triangle(paint, "Arrow", V(x - 1.6, y, z1 - dir * 3), V(x + 1.6, y, z1 - dir * 3), V(x, y, z1), 0.03, PAINT)
	end
	-- the two accessible drop-off places beside the kerb ramp (x 2.8 to 9.2 each side), the aisle
	-- in front of the ramp hatched so it stays clear
	for _, sx in { -1, 1 } do
		local x0, x1 = math.min(sx * 2.8, sx * 9.2), math.max(sx * 2.8, sx * 9.2)
		for _, x in { x0, x1 } do WB.line(paint, V(x, 0, -1215.2), V(x, 0, -1208), 0.3, PAINT, ROAD_Y) end
		WB.line(paint, V(x0, 0, -1208.15), V(x1, 0, -1208.15), 0.3, PAINT, ROAD_Y)
		local mid = V((x0 + x1) / 2, 0, -1211.4)
		R(paint, "SymbolGround", mid.X - 1.6, mid.Z - 1.6, mid.X + 1.6, mid.Z + 1.6, ROAD_Y, ROAD_Y + 0.02, BLUE)
		local up, s, y = V(0, 0, -1), 0.5, ROAD_Y + 0.02
		local right = V(-up.Z, 0, up.X)
		local function at(u, v) return mid + up * (u * s) + right * (v * s) end
		WB.disc(paint, "Wheel", at(-0.9, -0.1), 1.75 * s, y, y + 0.04, PAINT)
		WB.disc(paint, "WheelHole", at(-0.9, -0.1), 1.3 * s, y, y + 0.06, BLUE)
		WB.disc(paint, "Head", at(2.6, -0.5), 0.5 * s, y, y + 0.08, PAINT)
		WB.strip(paint, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, y, y + 0.08, PAINT)
		WB.strip(paint, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, y, y + 0.08, PAINT)
		WB.strip(paint, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, y, y + 0.08, PAINT)
		WB.strip(paint, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, y, y + 0.08, PAINT)
	end
	WB.line(paint, V(-2.8, 0, -1208.15), V(2.8, 0, -1208.15), 0.3, PAINT, ROAD_Y)
	for _, z in { -1214.5, -1212.6, -1210.7 } do
		WB.line(paint, V(-2.4, 0, z), V(2.4, 0, z + 2.2), 0.3, PAINT, ROAD_Y)
	end
	return c
end

----------------------------------------------------------------------------------------------------
-- The lay-by on North Avenue (in Westbridge.Streets) and the paving behind the building
----------------------------------------------------------------------------------------------------
-- North Avenue's south sidewalk and eastbound bike lane, cut at the lay-by (the west piece keeps the
-- greybox part, the east is a clone tagged EnterpriseCenterCut); returns the bike lane's look.
local function cutNorthAvenue(w0, e1)
	local nave = greybox("Roads/North Avenue")
	assert(nave, "Layby: the greybox's North Avenue not found")
	for _, d in nave:GetChildren() do
		if d:GetAttribute("EnterpriseCenterCut") then d:Destroy() end
	end
	local function find(name, zc)
		for _, p in nave:GetChildren() do
			if p.Name == name and p:IsA("BasePart") then
				local s, c = p:GetAttribute("EnterpriseCenterSize") or p.Size, p:GetAttribute("EnterpriseCenterPosition") or p.Position
				if math.abs(c.Z - zc) < 0.1 and c.X - s.X / 2 < w0 and c.X + s.X / 2 > e1 then return p end
			end
		end
		return nil
	end
	local function cut(p)
		local s, c = original(p)
		local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
		reshape(p, a0, w0, c.Z - s.Z / 2, c.Z + s.Z / 2, c)
		local east = p:Clone()
		for k in east:GetAttributes() do east:SetAttribute(k, nil) end
		east:SetAttribute("EnterpriseCenterCut", true)
		east.Parent = p.Parent
		reshape(east, e1, a1, c.Z - s.Z / 2, c.Z + s.Z / 2, c)
		return s, c
	end
	local walk = find("Sidewalk", (NAVE_WALK.z0 + NAVE_WALK.z1) / 2)
	assert(walk, "Layby: North Avenue's south sidewalk not found")
	cut(walk)
	local lane = find("BikeLane", -1321)
	assert(lane, "Layby: North Avenue's eastbound bike lane not found")
	local ls, lc = cut(lane)
	return { color = lane.Color, finish = { material = lane.Material }, transparency = lane.Transparency, collide = false, shadow = false }, lc.Y - ls.Y / 2, lc.Y + ls.Y / 2
end

local function layby()
	local lb = section(streets(), "EnterpriseLayby")
	local w0, e1 = LAYBY.x0 - LAYBY.west, LAYBY.x1 + LAYBY.east
	local bike, by0, by1 = cutNorthAvenue(w0, e1)
	local road = WB.model(lb, "Road")
	R(road, "Asphalt", LAYBY.x0, LAYBY.z0, LAYBY.x1, LAYBY.z1, 0, ROAD_Y, L.asphalt)
	local hy = ROAD_Y / 2
	WB.triangle(road, "Asphalt", V(w0, hy, LAYBY.z0), V(LAYBY.x0, hy, LAYBY.z0), V(LAYBY.x0, hy, LAYBY.z1), ROAD_Y, L.asphalt)
	WB.triangle(road, "Asphalt", V(LAYBY.x1, hy, LAYBY.z0), V(e1, hy, LAYBY.z0), V(LAYBY.x1, hy, LAYBY.z1), ROAD_Y, L.asphalt)
	-- the walk round it: the tapers' kerb triangles, the walk behind the bay (4 wide), the apron
	-- behind the building west of it (the staff path's end)
	local walk = WB.model(lb, "Walk")
	local wy = Y0 / 2
	WB.triangle(walk, "Sidewalk", V(w0, wy, LAYBY.z0), V(w0, wy, LAYBY.z1), V(LAYBY.x0, wy, LAYBY.z1), Y0, L.walk)
	WB.triangle(walk, "Sidewalk", V(e1, wy, LAYBY.z0), V(e1, wy, LAYBY.z1), V(LAYBY.x1, wy, LAYBY.z1), Y0, L.walk)
	R(walk, "Sidewalk", w0, LAYBY.z1, B.x1, B.zb, 0, Y0, L.walk)
	R(walk, "Sidewalk", B.x0, NAVE_WALK.z1, w0, B.zb, 0, Y0, L.walk)
	-- paint: the bike lane dashed across the lay-by's mouth, the bay's edge dashed
	local paint = WB.model(lb, "Paint")
	for x = w0, e1 - 4, 8 do R(paint, "BikeLaneDash", x, -1323, x + 4, -1319, by0, by1, bike) end
	for x = LAYBY.x0, LAYBY.x1 - 2, 4 do WB.line(paint, V(x, 0, -1318.85), V(x + 2, 0, -1318.85), 0.3, PAINT, ROAD_Y) end
	-- the sign at the bay's west end, read by drivers coming east
	local sg = WB.model(lb, "LoadingSign")
	R(sg, "Post", LAYBY.x0 + 0.85, -1308.15, LAYBY.x0 + 1.15, -1307.85, Y0, Y0 + 7.6, DARK)
	local board = R(sg, "Board", LAYBY.x0 + 0.85, -1309.0, LAYBY.x0 + 1.15, -1307.0, Y0 + 5.2, Y0 + 7.6, { color = rgb(30, 76, 140) })
	for _, fc in { FACE.W, FACE.E } do
		words(board, fc, { { "LOADING", CREAM, 0.12, 0.5 }, { "ZONE", CREAM, 0.5, 0.88 } }, 40)
	end
	return lb
end

----------------------------------------------------------------------------------------------------
-- The greybox: set aside, and the trims
----------------------------------------------------------------------------------------------------
local function setAsideGreybox()
	WB.setAside(greybox("Sites/16 Westbridge Enterprise Center"), "Downtown")
	WB.setAside(greybox("Roads/Forecourt"), "Downtown")
end

-- The boulevard's last stretch: the finished asphalt to -1150, its paint to -1166 (Entrance.luau's
-- BLVD_END and PAINT_END); the greybox sidewalks to -1150 and the median to -1158.
local function trimBoulevard()
	local function trim(p, zFrom)
		local s, c = original(p)
		local zBot, zTop = c.Z - s.Z / 2, c.Z + s.Z / 2
		if zBot < zFrom - 0.01 and zTop > zFrom then
			reshape(p, c.X - s.X / 2, c.X + s.X / 2, zFrom, zTop, c)
		end
	end
	local ent = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("Entrance")
	local blvd = ent and ent:FindFirstChild("Boulevard")
	if blvd then
		local road = blvd:FindFirstChild("Road")
		if road then for _, p in road:GetChildren() do if p.Name == "Asphalt" then trim(p, -1150) end end end
		local paint = blvd:FindFirstChild("Paint")
		if paint then
			for _, p in paint:GetChildren() do
				if p.Name == "BikeLane" or p.Name == "EdgeLine" then trim(p, -1166) end
			end
		end
	end
	local gb = greybox("Roads/Westbridge Boulevard")
	if gb then
		for _, p in gb:GetChildren() do
			if p:IsA("BasePart") and p.Name == "Sidewalk" then trim(p, -1150) end
			if p:IsA("BasePart") and p.Name == "Median" then trim(p, -1158) end
		end
	end
end

-- The neighbours' greybox blocks clear of the side walks: the hotel's west side to x 72 (decision 4)
-- and the annex's east side and its training yard to -72. A piece wholly on the walk (the annex's
-- covered link, x -70 to -55, which stood across the west walk) is set aside: when the annex is
-- designed, its link can cross the walk as a canopy.
local function trimNeighbours()
	local function clip(folder, xMin, xMax)
		if not folder then return end
		for _, p in folder:GetChildren() do
			if p:IsA("BasePart") then
				local s, c = original(p)
				local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
				local b0, b1 = math.max(a0, xMin), math.min(a1, xMax)
				if b1 - b0 < 0.5 then
					WB.setAside(p, "Downtown")
				elseif b0 ~= a0 or b1 ~= a1 then
					reshape(p, b0, b1, c.Z - s.Z / 2, c.Z + s.Z / 2, c)
				end
			end
		end
	end
	clip(greybox("Sites/21 Hotel and event venue"), 72, math.huge)
	clip(greybox("Sites/16a Training annex (reserved)"), -math.huge, -72)
end

----------------------------------------------------------------------------------------------------
-- Build, report, survey
----------------------------------------------------------------------------------------------------
local SECTIONS = {
	Building = function()
		setAsideGreybox()
		local m = section(center(), "Building")
		podium(m)
		task.wait()
		tower(m)
		return m
	end,
	Interior = function()
		local m = section(center(), "Interior")
		shell(m)
		task.wait()
		atrium(m)
		westWing(m)
		task.wait()
		eastWing(m)
		return m
	end,
	Forecourt = function()
		setAsideGreybox()
		trimNeighbours()
		local m = section(center(), "Grounds")
		forecourt(m)
		walks(m)
		return m
	end,
	Circle = function()
		trimBoulevard()
		return circle()
	end,
	Layby = function()
		return layby()
	end,
}
local ORDER = { "Building", "Interior", "Forecourt", "Circle", "Layby" }

function EC.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	if name == "All" then
		local out = {}
		for _, n in ORDER do
			local _, parts = EC.build(n)
			table.insert(out, n .. " " .. parts)
		end
		return out
	end
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = fn()
	return m, m and WB.finish(m) or 0
end

-- The counts against the plan's budget (section 5) and every service point.
function EC.report()
	local lines = {}
	local root = center()
	local parts, lights, shadows, meshes = 0, 0, 0, 0
	local function count(inst)
		for _, d in inst:GetDescendants() do
			if d:IsA("BasePart") then
				parts += 1
				if d:IsA("MeshPart") then meshes += 1 end
			elseif d:IsA("Light") then
				lights += 1
				if d.Shadows then shadows += 1 end
			end
		end
	end
	count(root)
	local st = streets()
	for _, n in { "EnterpriseCircle", "EnterpriseLayby" } do
		if st:FindFirstChild(n) then count(st[n]) end
	end
	table.insert(lines, string.format("parts %d (budget 2,000), of them library meshes %d; lights %d (16), casting shadows %d", parts, meshes, lights, shadows))
	local services = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "ServicePoint" and d:GetAttribute("PlaceId") == "EnterpriseCenter" then
			local s = d.Size
			table.insert(services, string.format("  %s at (%.1f, %.1f): %.1f wide, %.1f high, JobType %s", tostring(d:GetAttribute("Service")), d.Position.X, d.Position.Z, math.max(s.X, s.Z), s.Y, tostring(d:GetAttribute("JobType"))))
		end
	end
	table.sort(services)
	table.insert(lines, string.format("service points %d (9):", #services))
	for _, s in services do table.insert(lines, s) end
	local gb = greybox("Sites/16 Westbridge Enterprise Center")
	table.insert(lines, "greybox site 16 in the workspace: " .. tostring(gb ~= nil))
	return lines
end

-- The step-free routes from the top of the kerb ramp to each desk's clear floor (WB.walkSurvey).
local DESKS = {
	{ "career guidance 1", V(-47, Y0, -1251.6) },
	{ "career guidance 2", V(-38, Y0, -1251.6) },
	{ "career guidance 3", V(-29, Y0, -1251.6) },
	{ "certifications", V(-44.4, Y0, -1269) },
	{ "training", V(-30.5, Y0, -1284.9) },
	{ "registration (window 1)", V(36, Y0, -1255.6) },
	{ "licensing (window 2)", V(46, Y0, -1255.6) },
	{ "recruitment", V(49.1, Y0, -1269) },
	{ "commercial contracts", V(28.4, Y0, -1286) },
}
function EC.survey()
	local routes = {}
	for _, d in DESKS do table.insert(routes, { "the kerb ramp to " .. d[1], V(0, Y0, -1221), d[2] }) end
	table.insert(routes, { "the kerb ramp to the welcome desk", V(0, Y0, -1221), V(0, Y0, -1259.5) })
	return WB.walkSurvey({ x0 = -60, z0 = IN.zb, x1 = 60, z1 = -1215, y = Y0, cell = 0.5, routes = routes })
end

-- Camera views for PerfViews (name, camera, look at).
EC.VIEWS = {
	{ "Enterprise Center from the bridge", V(0, 9, -362), V(0, 80, -1272) },
	{ "Enterprise Center from the town line", V(10, 7, -250), V(0, 90, -1272) },
	{ "Enterprise Center from Market Street", V(0, 7, -1040), V(0, 40, -1272) },
	{ "Enterprise Center forecourt", V(0, 7, -1205), V(0, 9, -1250) },
}

return EC
