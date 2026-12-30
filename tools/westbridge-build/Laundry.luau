--!nocheck
-- (Milestone 12.3f) Star Laundry: the commercial laundry on plot 6 (the Service Road's east side, on
-- the corner of Gateway Drive). A commercial laundry processing plant and Brightwater Linen's partner
-- (site 32, next door): it sorts, washes, dries, irons, folds and packs the linen Brightwater
-- collects and sends it back clean, and keeps its own customers too (Threads' garments, the
-- Community Center's towels). See MASTER_DEVELOPMENT_ROADMAP.md, "Linen and laundry partnership".
-- Its own identity (12.3 review: every Commerce Park business has its own name and architecture):
--   a buff-brick daylight factory: brick pilasters, tall steel-framed windows in cobalt blue, a
--   brick parapet with a cobalt coping; a raised clerestory monitor over the wash floor and two
--   stainless steam stacks over the boiler room; "STAR LAUNDRY" in white on cobalt sign boards with
--   a red star; a heritage vertical LAUNDRY blade sign on the Gateway Drive corner. Palette: buff
--   brick, cobalt blue, white, a red star.
--   Site      the truck well, the transfer yard toward Brightwater, the bin pad, the front garden on
--             Gateway Drive with the entrance plaza, planting and birches, the monument, truck sign.
--   Shell     walls, pilasters and windows, the roof deck, parapet and monitor, steam stacks and
--             vents, the entrance and its canopy, staff doors, sign boards, the blade sign.
--   Docks     three docks (soiled in, clean out) with their canopies, the linen transfer door.
--   Interior  the soiled side (receiving, the scale, sorting), the barrier wall with four pass-through
--             washer-extractors, the clean side (dryers, the flatwork ironer, folding, packing,
--             outbound staging, the stretch wrapper, the pallet jack, the forklift bay), the boiler room, the staff
--             room, the front office (drop-off counter, garment rail, press, offices upstairs),
--             service points.
-- Washers, dryers, the boiler and the garment press are Studio-generated meshes kept in
-- ServerStorage.GrindLineAssets (LaundryWasher, LaundryDryer, LaundryBoiler, LaundryPress); the long
-- flatwork ironer is built from parts (its generation came out as a small press). Game safety: no
-- JobType attribute anywhere; the ServicePoints use the new, inert PlaceId "StarLaundry". Grind Line
-- Test ONLY; see README.md: Laundry.build("Site"), then Shell, Docks, Interior. Site must run after
-- CommercePark Aprons (it cuts the apron round the well).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit) -- the shared Commerce Park kit

local SL = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light

-- plan (north is -Z): the plant along the Service Road, the front office on the Gateway Drive corner
local B = { x0 = -348, x1 = -248, z0 = -530, z1 = -478 }
local WELL = { x0 = -387, x1 = B.x0, z0 = -527, z1 = -481, pad = -3.0, base = -3.4, rampAt = -367 }
local DOCKS = { -517, -504, -491 } -- dock door centres (z) on the west face, 9 wide
local DOCK_GOODS = { "SOILED IN", "CLEAN OUT", "CLEAN OUT" }
local XFER = { x0 = -333, x1 = -323, h = 10.0 } -- the linen transfer door in the north wall, toward Brightwater
local BAR = -510 -- the barrier wall's clean face (z): the soiled side, boiler room and staff room lie north
local PLANT = { x0 = -290, x1 = -268 } -- the boiler room, then the staff room to the east wall
local FRONT = { x0 = -268 } -- the front office, two storeys, from here to the east wall, BAR to the south wall
local FLOOR = 0.8
local APRON_Y = 0.2
local EAVE = 22.0 -- the roof deck's top
local PARAPET = 24.0
local MON = { x0 = -336, x1 = -280, z0 = -506, z1 = -488, glass0 = 24.6, glass1 = 28.4, top = 29.4 } -- the clerestory monitor
local WIN = { 3.6, 17.2 } -- the hall's windows
local LO, HI = { 3.2, 8.8 }, { 12.6, 18.2 } -- the office's two storeys of windows
local CEIL, UPPER, UCEIL = 10.32, 11.04, 19.4
local ENTRY = { -256.5, -250.5 } -- the front doors (x), south face
local STAFF_S = { -346, -343, FLOOR, 8.8 } -- by the docks
local STAFF_N = { -262, -259, FLOOR, 8.8 } -- the staff room
local WASHERS = { -327, -320, -313, -306 } -- in the barrier wall, loaded from the soiled side
local DRYERS = { -328, -322, -316, -310, -304 } -- facing the washers

local SANS = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local WHITE_TEXT = rgb(252, 252, 248)
local COBALT_TEXT = rgb(26, 70, 146)

-- Roblox's own brick, tinted (the shared GL_FoundationBrick variant has a red map and reads as red brick)
local BRICK = { color = rgb(214, 192, 154), finish = { material = Enum.Material.Brick } } -- buff brick
local BRICKD = { color = rgb(132, 108, 88), finish = { material = Enum.Material.Brick } } -- the plinth's darker brick
local STONE = { color = rgb(224, 216, 198), finish = { material = Enum.Material.Limestone } } -- sills, lintels, caps
local COBALT = { color = rgb(28, 76, 156), finish = Build.Finish.Metal } -- frames, coping, canopies, cladding
local COBALTP = { color = rgb(30, 80, 162) } -- painted sign boards
local RED = { color = rgb(206, 48, 44) }
local WHITE = { color = rgb(248, 248, 244) }
local ROOFD = { color = rgb(226, 226, 222), finish = { material = Enum.Material.Concrete } } -- white membrane
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } }
local FLOORC = { color = rgb(168, 172, 170), finish = { material = Enum.Material.Concrete }, reflectance = 0.05 }
local GLASS = { color = rgb(150, 178, 186), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local CLEAR = { color = rgb(196, 220, 228), finish = Build.Finish.Glass, transparency = 0.45, reflectance = 0.1 } -- the clerestory
local METAL = { color = rgb(170, 174, 178), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal, reflectance = 0.15 } -- stainless
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SHELTER = { color = RUBBER.color, finish = RUBBER.finish, collide = false } -- soft: a truck backs into it
local SAFETY = { color = rgb(234, 188, 34) }
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local JOINT = { color = rgb(198, 202, 200), finish = Build.Finish.Metal, shadow = false }
local INWALL = { color = rgb(238, 238, 232), finish = Build.Finish.Plaster } -- white glazed block
local CLOTH = { material = Enum.Material.SmoothPlastic } -- pressed linen
local WOOD = { color = rgb(176, 132, 88), finish = Build.Finish.Wood }
local CARPET = { color = rgb(110, 118, 132), finish = Build.Finish.Fabric }
local FABRIC = { color = rgb(44, 92, 172), finish = { material = Enum.Material.Plastic } } -- cobalt vinyl seats (fabric reads near-black)
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 248, 236), finish = { material = Enum.Material.Neon }, shadow = false }
-- Brightwater's linen: wrapped bales going back clean, folded linen, soiled bags coming in
local function bale(variant, tint)
	return { color = tint or rgb(255, 255, 255), finish = { material = Enum.Material.Plastic, variant = variant } }
end
local LOADS = { bale("GL_BWTowels"), bale("GL_BWSheets"), bale("GL_BWTable"), bale("GL_BWTowels", rgb(236, 244, 250)) }
local function folded(tint)
	return { color = tint or rgb(252, 252, 250), finish = { material = Enum.Material.Fabric, variant = "GL_BWFolded" } }
end
local STACKS = { folded(), folded(), folded(rgb(250, 244, 230)), folded(rgb(222, 232, 244)) }
local BIN_CLEAN = { color = rgb(30, 80, 162), finish = { material = Enum.Material.Plastic } }
local BIN_SOILED = { color = rgb(112, 118, 126), finish = { material = Enum.Material.Plastic } }
local BAGS = { color = rgb(136, 160, 190), finish = { material = Enum.Material.Plastic } } -- soiled linen in blue-grey poly bags
local PALLET = { color = rgb(64, 96, 126), finish = { material = Enum.Material.Plastic } }

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("StarLaundry") or Build.model(cp, "StarLaundry", {
		Business = "Star Laundry",
		Site = 6,
		SiteName = "Commercial laundry",
		Partner = "Brightwater Linen", -- site 32 sends its linen here to be washed
		PlannedJobType = "LaundryService", -- inert until a later milestone (never JobType)
		PlannedAddress = "Gateway Drive and the Service Road",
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

-- A generated prop from ServerStorage.GrindLineAssets, its base at `at`, its front facing `facing`.
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
local function prop(parent, kind, at, facing, scale)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	if not src then return nil end
	local m = src:Clone()
	if scale and scale ~= 1 then m:ScaleTo(scale) end
	local _, size = m:GetBoundingBox()
	m:PivotTo(CFrame.lookAt(at, at + facing) * CFrame.new(0, size.Y / 2, 0))
	m.Parent = parent
	return m
end

local function text(part, face, s, color, pps)
	local gui = WB.signText(part, face, s, SANS, color or WHITE_TEXT, pps or 40)
	local lab = gui:FindFirstChildOfClass("TextLabel")
	lab.Size = UDim2.fromScale(0.9, 0.84) -- keeps scaled text inside its board
	lab.Position = UDim2.fromScale(0.05, 0.08)
	return gui
end

-- The brand mark: a white disc with a red star, on a face looking along `n`, centred at `at`.
local function star(parent, at, n, d)
	local p = Build.part(parent, "Star", V(0.3, d, d), CFrame.fromMatrix(at + n * 0.15, n, V(0, 1, 0)), { color = WHITE.color, shape = Enum.PartType.Cylinder })
	WB.signText(p, Enum.NormalId.Right, "★", SANS, RED.color, 40)
	return p
end

-- A sign board standing off a face (in front of the pilasters), white lettering.
local function board(parent, f, a0, a1, y0, y1, s, pps)
	local p = onFace(parent, f, "SignBoard", a0, a1, y0, y1, 0.55, 0.8, COBALTP)
	local face = f.runsX and (f.out > 0 and Enum.NormalId.Back or Enum.NormalId.Front) or (f.out > 0 and Enum.NormalId.Right or Enum.NormalId.Left)
	text(p, face, s, WHITE_TEXT, pps)
	return p
end

-- A post sign with a cobalt panel, read from both sides.
local function postSign(parent, at, alongZ, w, h, s)
	local m = WB.model(parent, "Sign")
	local hw = w / 2
	-- (Julie's playtest 2026-12-20, section 5) the panel is a little thicker than the posts (0.36 to
	-- their 0.3), so they sit inside it, and they stop 0.1 under its top: nothing of a post shows
	-- across either face or above, only below the panel
	local t = 0.18
	for _, d in { -hw + 0.3, hw - 0.3 } do
		local x, z = at.X + (alongZ and 0 or d), at.Z + (alongZ and d or 0)
		WB.rect(m, "Post", x - 0.15, z - 0.15, x + 0.15, z + 0.15, at.Y, at.Y + h + 3.9, DARK)
	end
	local p
	if alongZ then
		p = WB.rect(m, "Panel", at.X - t, at.Z - hw, at.X + t, at.Z + hw, at.Y + 4.0, at.Y + 4.0 + h, COBALTP)
		text(p, Enum.NormalId.Left, s)
		text(p, Enum.NormalId.Right, s)
	else
		p = WB.rect(m, "Panel", at.X - hw, at.Z - t, at.X + hw, at.Z + t, at.Y + 4.0, at.Y + 4.0 + h, COBALTP)
		text(p, Enum.NormalId.Front, s)
		text(p, Enum.NormalId.Back, s)
	end
	return m
end

-- A steel-framed industrial window in a wall opening: the pane set back, a cobalt frame and a grid of
-- glazing bars, a cast-stone sill and lintel.
local function steelWindow(parent, f, a0, a1, y0, y1, cols, rows)
	onFace(parent, f, "Glass", a0, a1, y0, y1, -0.55, -0.45, GLASS)
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.62, -0.3, COBALT)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.62, -0.3, COBALT)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.62, -0.3, COBALT)
	onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.62, -0.3, COBALT)
	for k = 1, cols - 1 do
		local a = a0 + k * (a1 - a0) / cols
		onFace(parent, f, "Bar", a - 0.07, a + 0.07, y0, y1, -0.6, -0.4, COBALT)
	end
	for k = 1, rows - 1 do
		local y = y0 + k * (y1 - y0) / rows
		onFace(parent, f, "Bar", a0, a1, y - 0.07, y + 0.07, -0.6, -0.4, COBALT)
	end
	onFace(parent, f, "Sill", a0 - 0.3, a1 + 0.3, y0 - 0.45, y0, -0.6, 0.35, STONE)
	onFace(parent, f, "Lintel", a0 - 0.3, a1 + 0.3, y1, y1 + 0.6, 0, 0.12, STONE)
end

-- the four faces (outside planes) and their openings
local FACES = {
	S = { runsX = true, t = B.z1, out = 1, a0 = B.x0, a1 = B.x1, pil = { -348, -338, -328, -318, -308, -298, -288, -278, -268, -258, -248 } },
	N = { runsX = true, t = B.z0, out = -1, a0 = B.x0, a1 = B.x1, pil = { -348, -338, -318, -308, -298, -288, -278, -268, -258, -248 } },
	W = { runsX = false, t = B.x0, out = -1, a0 = B.z0, a1 = B.z1, pil = { -530, -478 } },
	E = { runsX = false, t = B.x1, out = 1, a0 = B.z0, a1 = B.z1, pil = { -530, -519, -510, -499, -488, -478 } },
}
local WINDOWS = { S = {}, N = {}, E = {} } -- { a0, a1, y0, y1, cols, rows }
for a = -338, -278, 10 do table.insert(WINDOWS.S, { a + 1.7, a + 8.3, WIN[1], WIN[2], 4, 6 }) end
table.insert(WINDOWS.S, { -266.3, -259.7, LO[1], LO[2], 4, 3 })
table.insert(WINDOWS.S, { -266.3, -259.7, HI[1], HI[2], 4, 3 })
table.insert(WINDOWS.S, { -256.3, -249.9, HI[1], HI[2], 4, 3 })
for _, a in { -318, -308, -298, -288, -278 } do table.insert(WINDOWS.N, { a + 2.0, a + 8.0, 11.6, 17.2, 4, 3 }) end
table.insert(WINDOWS.N, { -256.3, -249.9, LO[1], LO[2], 4, 3 })
table.insert(WINDOWS.E, { -527.6, -521.4, LO[1], LO[2], 4, 3 })
for _, b in { { -510, -499 }, { -499, -488 }, { -488, -478 } } do
	table.insert(WINDOWS.E, { b[1] + 1.8, b[2] - 1.8, LO[1], LO[2], 4, 3 })
	table.insert(WINDOWS.E, { b[1] + 1.8, b[2] - 1.8, HI[1], HI[2], 4, 3 })
end
local HOLES = { S = {}, N = {}, E = {}, W = {} }
for k, ws in WINDOWS do
	for _, w in ws do table.insert(HOLES[k], { w[1], w[2], w[3], w[4] }) end
end
table.insert(HOLES.S, STAFF_S)
table.insert(HOLES.S, { ENTRY[1], ENTRY[2], FLOOR, 9.0 })
table.insert(HOLES.N, STAFF_N)
table.insert(HOLES.N, { XFER.x0, XFER.x1, FLOOR, XFER.h })
for _, c in DOCKS do table.insert(HOLES.W, { c - 4.5, c + 4.5, FLOOR, 10.8 }) end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function SL.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/06 Commercial laundry"), "CommercePark")
	local wb = workspace:FindFirstChild("Westbridge")
	local cut = K.cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Star Laundry truck well")
	local cp = wb and wb:FindFirstChild("CommercePark")
	cut += K.cutOut(cp and cp:FindFirstChild("Aprons"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Star Laundry truck well")
	m:SetAttribute("PartsCut", cut)
	-- the truck well: a level pad at the docks, a ramp up to the apron, retaining walls with rails
	local w = WB.model(m, "TruckWell")
	WB.rect(w, "Pad", WELL.rampAt, WELL.z0 + 1, WELL.x1, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.x0, WELL.z0 + 1, WELL.rampAt, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	Build.part(w, "Ramp", V(WELL.z1 - WELL.z0 - 2, APRON_Y - WELL.pad, WELL.rampAt - WELL.x0), CFrame.new((WELL.x0 + WELL.rampAt) / 2, (WELL.pad + APRON_Y) / 2, (WELL.z0 + WELL.z1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	WB.rect(w, "DockFace", WELL.x1 - 0.04, WELL.z0 + 1, WELL.x1 + 1, WELL.z1 - 1, WELL.base, 0, CONCRETE)
	WB.rect(w, "Drain", WELL.x1 - 2.8, WELL.z0 + 3, WELL.x1 - 2, WELL.z1 - 3, WELL.pad, WELL.pad + 0.03, DARK)
	for k = 1, #DOCKS - 1 do -- lane lines between the docks
		local z = (DOCKS[k] + DOCKS[k + 1]) / 2
		WB.rect(w, "LaneLine", WELL.rampAt, z - 0.15, WELL.x1 - 1, z + 0.15, WELL.pad, WELL.pad + 0.02, L.yellow)
	end
	for _, z in { WELL.z0, WELL.z1 - 1 } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, APRON_Y, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, WELL.x1 - 1, z + 1, APRON_Y, APRON_Y + 0.04, L.yellow)
		for x = WELL.x0 + 2, WELL.x1 - 3, 8 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, APRON_Y, APRON_Y + 3.6, SAFETY)
		end
		for _, y in { 2.0, 3.6 } do
			WB.rect(w, "Rail", WELL.x0 + 2, z + 0.35, WELL.x1 - 3, z + 0.65, APRON_Y + y - 0.15, APRON_Y + y + 0.15, SAFETY)
		end
	end
	WB.noGrass(w, WELL.x0, WELL.z0, WELL.x1, WELL.z1)
	-- the transfer yard: Brightwater's van lane carried on to the transfer door (the linen shuttle
	-- between the two), a marked bay and a ramp at the door; the bin pad beside it
	local ty = WB.model(m, "TransferYard")
	WB.rect(ty, "Yard", B.x0, -544, -300, B.z0, 0, APRON_Y, L.asphalt)
	WB.noGrass(ty, B.x0, -544, -300, B.z0)
	for _, x in { XFER.x0 - 0.6, XFER.x1 + 0.6 } do
		WB.rect(ty, "BayLine", x - 0.15, -543, x + 0.15, B.z0 - 2.6, APRON_Y, APRON_Y + 0.02, L.yellow)
	end
	Build.part(ty, "DoorRamp", V(XFER.x1 - XFER.x0, FLOOR - APRON_Y, 2.4), CFrame.new((XFER.x0 + XFER.x1) / 2, APRON_Y + (FLOOR - APRON_Y) / 2, B.z0 - 1.2), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	WB.rect(ty, "BinPad", -298, -541, -286, B.z0, 0, FLOOR, L.walk)
	WB.rect(ty, "Dumpster", -296.6, -540.4, -290.6, -538.0, FLOOR + 0.4, FLOOR + 4.2, COBALT)
	WB.rect(ty, "DumpsterLid", -296.7, -540.5, -290.5, -537.9, FLOOR + 4.2, FLOOR + 4.4, { color = rgb(30, 30, 32) })
	WB.rect(ty, "RecycleBin", -289.2, -540.2, -286.6, -538.2, FLOOR + 0.3, FLOOR + 3.6, { color = rgb(40, 120, 70) })
	for _, x in { -296, -291.2 } do WB.rect(ty, "Caster", x - 0.3, -539.5, x + 0.3, -538.9, FLOOR, FLOOR + 0.4, DARK) end
	WB.noGrass(ty, -298, -541, -286, B.z0)
	-- behind: the staff walk from the east walkway to the staff door, a bed of birches and shrubs
	local pr = Random.new(606)
	local rear = WB.model(m, "Rear")
	WB.rect(rear, "StaffWalk", -268, B.z0 - 4, -238, B.z0, 0, FLOOR, L.walk)
	WB.noGrass(rear, -268, B.z0 - 4, -238, B.z0)
	WB.rect(rear, "Mulch", -284, -546, -250, -535, 0, 0.1, L.mulch)
	WB.noGrass(rear, -284, -546, -250, -535)
	for x = -282.5, -251.5, 3.1 do
		Scene.place(rear, "Boxwood", CFrame.new(x, 0.1, -535.9) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(0.75, 0.9))
	end
	for i, x in { -277, -262 } do
		WB.tree(rear, "StoreBirch", x, -541.5, 0.5, 600 + i, 0.1)
		for _, d in { { -3, "ParkGrass" }, { 3, "ParkHydrangea" } } do
			Scene.place(rear, d[2], CFrame.new(x + d[1], 0.1, -542) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), 1)
		end
	end
	-- the front garden on Gateway Drive: the entrance plaza and walk, foundation beds along the
	-- front, birches on the lawn, bike hoops and a bench, the monument on the corner
	local fr = WB.model(m, "Front")
	WB.rect(fr, "Plaza", -268, B.z1, -246, B.z1 + 8, 0, FLOOR, L.pavers)
	WB.rect(fr, "Walk", -257, B.z1 + 8, -250, -456, 0, FLOOR, L.pavers)
	WB.rect(fr, "StaffWalk", -347, B.z1, -342, -456, 0, FLOOR, L.walk)
	WB.noGrass(fr, -268, B.z1, -246, B.z1 + 8)
	WB.noGrass(fr, -257, B.z1, -250, -456)
	WB.noGrass(fr, -347, B.z1, -342, -456)
	WB.rect(fr, "BedCurb", -340, B.z1, -270, B.z1 + 4.4, 0, 0.5, STONE)
	WB.rect(fr, "BedSoil", -339.7, B.z1 + 0.3, -270.3, B.z1 + 4.1, 0.5, 0.55, L.mulch)
	WB.noGrass(fr, -340, B.z1, -270, B.z1 + 4.4)
	local k = 0
	for x = -338.4, -272, 2.7 do
		k += 1
		local kind = ({ "ParkHydrangea", "Boxwood", "ParkGrass", "Boxwood" })[(k - 1) % 4 + 1]
		Scene.place(fr, kind, CFrame.new(x, 0.55, B.z1 + 1.5) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(0.8, 1.0))
		if k % 2 == 0 then
			Scene.place(fr, k % 4 == 0 and "ParkCatmint" or "ParkAlyssum", CFrame.new(x + 1.3, 0.55, B.z1 + 3.3) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(0.85, 1.0))
		end
	end
	for i, x in { -332, -310, -288 } do WB.tree(fr, "StoreBirch", x, -466, 0.52, 610 + i, 0) end
	WB.tree(fr, "StoreBirch", -263, -464, 0.45, 615, 0)
	for i = 0, 1 do K.bikeHoop(fr, V(-248.2, FLOOR, B.z1 + 2.2 + i * 2.8)) end
	K.bike(fr, "Bicycle", V(-248.2, FLOOR, B.z1 + 2.2), false)
	WB.bench(fr, V(-264.5, FLOOR, B.z1 + 5.4), V(-264.5, FLOOR, -456))
	local mo = WB.model(fr, "Monument")
	WB.rect(mo, "Plinth", -247.6, -462.6, -238.8, -461.0, 0, 1.0, BRICKD)
	WB.rect(mo, "Wall", -247.4, -462.4, -239.0, -461.2, 1.0, 5.0, BRICK)
	WB.rect(mo, "Cap", -247.7, -462.7, -238.7, -460.9, 5.0, 5.4, STONE)
	local mp = WB.rect(mo, "Panel", -245.6, -461.2, -239.4, -460.95, 1.8, 4.6, COBALTP)
	text(mp, Enum.NormalId.Back, "STAR LAUNDRY\nCOMMERCIAL LAUNDRY")
	star(mo, V(-246.5, 3.2, -460.95), V(0, 0, 1), 1.4)
	WB.noGrass(mo, -248.1, -463, -238.4, -460.5)
	for _, x in { -246.2, -240.2 } do Scene.place(mo, "ParkSalvia", CFrame.new(x, 0, -459.6), 0.9) end
	-- for drivers on the Service Road
	postSign(m, V(-386, APRON_Y, -470), true, 7, 3.2, "STAR LAUNDRY\nTrucks: docks 1–3\nTransfer: north door")
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------
function SL.shell()
	local m = section("Shell")
	WB.rect(m, "Floor", B.x0, B.z0, B.x1, B.z1, 0, FLOOR, FLOORC)
	WB.noGrass(m, B.x0 - 1, B.z0 - 1, B.x1 + 1, B.z1 + 1)
	-- walls: buff brick to the parapet
	local wl = WB.model(m, "Walls")
	wall(wl, "Brick", true, B.x0, B.x1, B.z1 - 1, B.z1, 0, PARAPET, HOLES.S, BRICK)
	wall(wl, "Brick", true, B.x0, B.x1, B.z0, B.z0 + 1, 0, PARAPET, HOLES.N, BRICK)
	wall(wl, "Brick", false, B.z0 + 1, B.z1 - 1, B.x0, B.x0 + 1, 0, PARAPET, HOLES.W, BRICK)
	wall(wl, "Brick", false, B.z0 + 1, B.z1 - 1, B.x1 - 1, B.x1, 0, PARAPET, HOLES.E, BRICK)
	-- the roof deck (white membrane) round the monitor's opening; steel joists under it
	local rf = WB.model(m, "Roof")
	local d0, d1 = EAVE - 0.6, EAVE
	WB.rect(rf, "Deck", B.x0 + 1, B.z0 + 1, B.x1 - 1, MON.z0, d0, d1, ROOFD)
	WB.rect(rf, "Deck", B.x0 + 1, MON.z1, B.x1 - 1, B.z1 - 1, d0, d1, ROOFD)
	WB.rect(rf, "Deck", B.x0 + 1, MON.z0, MON.x0, MON.z1, d0, d1, ROOFD)
	WB.rect(rf, "Deck", MON.x1, MON.z0, B.x1 - 1, MON.z1, d0, d1, ROOFD)
	for x = -338, -258, 10 do WB.rect(rf, "Joist", x - 0.2, B.z0 + 1, x + 0.2, B.z1 - 1, d0 - 0.8, d0, DARK) end
	-- the monitor: cobalt cladding, a band of clerestory glass on both long sides, a white cap
	local mn = WB.model(rf, "Monitor")
	for _, s in { { MON.z0 - 0.4, MON.z0 }, { MON.z1, MON.z1 + 0.4 } } do
		WB.rect(mn, "Cladding", MON.x0 - 0.4, s[1], MON.x1 + 0.4, s[2], d0, MON.glass0, COBALT)
		WB.rect(mn, "Clerestory", MON.x0, s[1] + 0.15, MON.x1, s[2] - 0.15, MON.glass0, MON.glass1, CLEAR)
		WB.rect(mn, "Fascia", MON.x0 - 0.4, s[1], MON.x1 + 0.4, s[2], MON.glass1, MON.top, COBALT)
		for x = MON.x0, MON.x1 + 0.01, 4 do WB.rect(mn, "Mullion", x - 0.15, s[1] - 0.05, x + 0.15, s[2] + 0.05, MON.glass0, MON.glass1, COBALT) end
	end
	for _, x in { { MON.x0 - 0.4, MON.x0 }, { MON.x1, MON.x1 + 0.4 } } do
		WB.rect(mn, "EndWall", x[1], MON.z0, x[2], MON.z1, d0, MON.top, COBALT)
	end
	WB.rect(mn, "Cap", MON.x0 - 0.9, MON.z0 - 0.9, MON.x1 + 0.9, MON.z1 + 0.9, MON.top, MON.top + 0.6, ROOFD)
	WB.rect(mn, "CapEdge", MON.x0 - 0.95, MON.z0 - 0.95, MON.x1 + 0.95, MON.z1 + 0.95, MON.top + 0.25, MON.top + 0.5, COBALT)
	for _, x in { -322, -308, -294 } do WB.rect(mn, "Truss", x - 0.25, MON.z0, x + 0.25, MON.z1, MON.top - 0.8, MON.top, DARK) end
	-- the parapet's cobalt coping and the cast-stone band under it
	local tr = WB.model(m, "Trim")
	for _, f in { FACES.S, FACES.N } do
		onFace(tr, f, "Coping", B.x0 - 0.2, B.x1 + 0.2, PARAPET, PARAPET + 0.3, -1.1, 0.2, COBALT)
		onFace(tr, f, "Band", B.x0, B.x1, EAVE, EAVE + 0.5, 0, 0.15, STONE)
	end
	for _, f in { FACES.W, FACES.E } do
		onFace(tr, f, "Coping", B.z0 + 0.8, B.z1 - 0.8, PARAPET, PARAPET + 0.3, -1.1, 0.2, COBALT)
		onFace(tr, f, "Band", B.z0, B.z1, EAVE, EAVE + 0.5, 0, 0.15, STONE)
	end
	-- the darker brick plinth and the pilasters with stone caps
	for k, f in FACES do
		for _, s in runs(f.a0, f.a1, HOLES[k], 0.9) do onFace(tr, f, "Plinth", s[1], s[2], 0, 1.6, 0, 0.15, BRICKD) end
		for _, a in f.pil do
			onFace(tr, f, "Pilaster", a - 0.7, a + 0.7, 0, PARAPET, 0, 0.5, BRICK)
			onFace(tr, f, "PilasterCap", a - 0.85, a + 0.85, PARAPET, PARAPET + 0.45, -0.1, 0.65, STONE)
		end
	end
	-- windows: tall steel-framed windows in the hall, two storeys in the office, high windows behind
	local wn = WB.model(m, "Windows")
	for k, ws in WINDOWS do
		for _, w in ws do steelWindow(wn, FACES[k], w[1], w[2], w[3], w[4], w[5], w[6]) end
	end
	-- the steam stacks over the boiler room (a faint plume), roof vents, the dryers' exhaust caps
	local st = WB.model(rf, "Stacks")
	for _, x in { -285, -276 } do
		local c = V(x, 0, -521)
		Build.part(st, "Stack", V(16.6, 1.6, 1.6), CFrame.new(c.X, d0 + 8.3, c.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, reflectance = 0.15, shape = Enum.PartType.Cylinder })
		Build.part(st, "StackBand", V(0.5, 1.8, 1.8), CFrame.new(c.X, d0 + 15.9, c.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = DARK.color, finish = DARK.finish, shape = Enum.PartType.Cylinder })
		local cap = Build.part(st, "RainCap", V(0.3, 2.6, 2.6), CFrame.new(c.X, d0 + 17.4, c.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, shape = Enum.PartType.Cylinder })
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "Steam"
		pe.Rate = 3
		pe.Lifetime = NumberRange.new(3, 4.5)
		pe.Speed = NumberRange.new(1.5, 2.5)
		pe.SpreadAngle = Vector2.new(12, 12)
		pe.EmissionDirection = Enum.NormalId.Right -- the cylinder's axis points up
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 6.5) })
		pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) })
		pe.Color = ColorSequence.new(rgb(244, 246, 248))
		pe.LightInfluence = 1
		pe.Rotation = NumberRange.new(0, 360)
		pe.RotSpeed = NumberRange.new(-12, 12)
		pe:AddTag("NearOnlyEffect") -- runs only while a player is near (Config/Scenery NearOnly, SceneryController)
		pe.Parent = cap
	end
	for _, x in { -338, -322, -306 } do
		WB.rect(st, "Vent", x - 1.6, -524, x + 1.6, -520.8, d1, d1 + 2.4, METAL)
		WB.rect(st, "VentLouvre", x - 1.65, -524.05, x + 1.65, -523.95, d1 + 0.6, d1 + 2.0, DARK)
	end
	for _, x in DRYERS do
		Build.part(st, "ExhaustCap", V(1.6, 1.4, 1.4), CFrame.new(x, MON.top + 1.4, -499.2) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, shape = Enum.PartType.Cylinder })
		Build.part(st, "ExhaustHood", V(0.2, 2.2, 2.2), CFrame.new(x, MON.top + 2.3, -499.2) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, shape = Enum.PartType.Cylinder })
	end
	-- the entrance: glazed doors in cobalt frames under a flat cobalt canopy on two posts
	local en = WB.model(m, "Entrance")
	local sf = FACES.S
	local leaf = { color = GLASS.color, finish = GLASS.finish, transparency = 0.5, reflectance = 0.12, collide = false } -- walk-through, as at Brightwater
	onFace(en, sf, "DoorGlass", ENTRY[1], ENTRY[2], FLOOR, 9.0, -0.55, -0.45, leaf)
	onFace(en, sf, "DoorFrame", ENTRY[1], ENTRY[1] + 0.35, FLOOR, 9.0, -0.65, -0.3, COBALT)
	onFace(en, sf, "DoorFrame", ENTRY[2] - 0.35, ENTRY[2], FLOOR, 9.0, -0.65, -0.3, COBALT)
	onFace(en, sf, "DoorFrame", ENTRY[1], ENTRY[2], 8.65, 9.0, -0.65, -0.3, COBALT)
	onFace(en, sf, "DoorMeet", (ENTRY[1] + ENTRY[2]) / 2 - 0.1, (ENTRY[1] + ENTRY[2]) / 2 + 0.1, FLOOR, 8.65, -0.62, -0.38, { color = COBALT.color, finish = COBALT.finish, collide = false })
	for _, x in { -254.3, -252.7 } do onFace(en, sf, "Pull", x - 0.06, x + 0.06, 3.6, 6.2, 0, 0.25, { color = STEEL.color, finish = STEEL.finish, collide = false }) end
	-- (Level 12, 2026-12-24) the inside cleaning job's way in, agreed with Gameplay: the front doors, facing
	-- out south (the WorkEntrance tag the route guide leads to first; an empty model, nothing visible)
	WB.workEntrance(en, V((ENTRY[1] + ENTRY[2]) / 2, FLOOR, B.z1 - 0.5), V(0, 0, 1), "Star Laundry", "front doors")
	WB.rect(en, "Canopy", -259.4, B.z1, -249.6, B.z1 + 6.4, 9.7, 10.3, COBALT)
	WB.rect(en, "Soffit", -259.2, B.z1, -249.8, B.z1 + 6.2, 9.62, 9.7, WHITE)
	for _, x in { -258.9, -250.1 } do WB.rect(en, "CanopyPost", x - 0.2, B.z1 + 5.6, x + 0.2, B.z1 + 6.0, FLOOR, 9.7, COBALT) end
	for _, x in { -256.5, -252.5 } do
		local f = WB.rect(en, "Downlight", x - 0.6, B.z1 + 2.6, x + 0.6, B.z1 + 3.8, 9.56, 9.62, NEON)
		light(f, Enum.NormalId.Bottom, 1.2, 16)
		f:AddTag("WestbridgeNightLight")
	end
	-- staff doors, each with a small cobalt hood and a wall light
	local sd = WB.model(m, "StaffDoors")
	-- (Q-T4, 2026-12-19) the staff room's door out to the staff walk is walk-through, as the entrance
	-- is (it was solid: nobody could use it); the one by the docks stays a closed emergency exit
	for _, d in { { FACES.S, STAFF_S }, { FACES.N, STAFF_N, true } } do
		local f, h = d[1], d[2]
		local door = onFace(sd, f, "StaffDoor", h[1], h[2], FLOOR, 8.8, -0.6, -0.4, { color = rgb(30, 80, 162), finish = Build.Finish.Metal, collide = not d[3] })
		if d[3] then door:SetAttribute("WalkThrough", true) end
		onFace(sd, f, "DoorFrame", h[1] - 0.25, h[2] + 0.25, 8.8, 9.1, -0.1, 0.1, STONE)
		onFace(sd, f, "DoorHood", h[1] - 1, h[2] + 1, 10.4, 10.7, 0, 2.2, COBALT)
		local lens = onFace(sd, f, "WallLight", h[2] + 1.4, h[2] + 2.2, 9.4, 10.1, 0, 0.5, NEON)
		light(lens, nil, 0.8, 14)
		lens:AddTag("WestbridgeNightLight")
	end
	-- the brand: sign boards on the front, the Service Road side and the car park side; the star;
	-- the vertical LAUNDRY blade sign on the corner
	local sg = WB.model(m, "Signs")
	board(sg, FACES.S, -334, -282, 18.4, 21.6, "STAR  LAUNDRY")
	star(sg, V(-337.2, 20.0, B.z1 + 0.8), V(0, 0, 1), 3.4)
	board(sg, FACES.W, -522, -486, 16.0, 19.6, "STAR  LAUNDRY")
	star(sg, V(B.x0 - 0.8, 17.8, -525.0), V(-1, 0, 0), 3.4)
	board(sg, FACES.E, -506.8, -482, 19.4, 21.8, "STAR  LAUNDRY")
	local nb = board(sg, FACES.N, -318, -290, 19.4, 21.8, "STAR  LAUNDRY")
	nb.Name = "SignBoardRear"
	local bl = WB.model(sg, "BladeSign")
	local blade = WB.rect(bl, "Blade", -248.7, B.z1 + 0.8, -247.9, B.z1 + 4.6, 11.0, 21.4, COBALTP)
	for _, f in { Enum.NormalId.Left, Enum.NormalId.Right } do
		text(blade, f, "L\nA\nU\nN\nD\nR\nY", WHITE_TEXT, 30)
	end
	WB.rect(bl, "BladeEdge", -248.8, B.z1 + 0.7, -247.8, B.z1 + 4.7, 21.4, 21.7, STONE)
	for _, y in { 12.2, 20.2 } do WB.rect(bl, "Bracket", -248.5, B.z1 + 0.5, -248.1, B.z1 + 0.8, y - 0.15, y + 0.15, DARK) end
	local bs = Build.part(bl, "BladeStar", V(0.3, 2.6, 2.6), CFrame.fromMatrix(V(-248.3, 23.2, B.z1 + 2.7), V(1, 0, 0), V(0, 1, 0)), { color = WHITE.color, shape = Enum.PartType.Cylinder })
	WB.signText(bs, Enum.NormalId.Right, "★", SANS, RED.color, 40)
	WB.signText(bs, Enum.NormalId.Left, "★", SANS, RED.color, 40)
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks
----------------------------------------------------------------------------------------------------
function SL.docks()
	local m = section("Docks")
	local face = FACES.W
	for i, c in DOCKS do
		local d = WB.model(m, "Dock" .. i, { Dock = i, Goods = DOCK_GOODS[i] })
		local open = i ~= 1 -- the clean docks are open; soiled returns closed between loads
		onFace(d, face, "ShelterSide", c - 5.7, c - 4.5, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, face, "ShelterSide", c + 4.5, c + 5.7, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, face, "ShelterHead", c - 5.7, c + 5.7, 10.8, 12.8, 0, 1.6, SHELTER)
		onFace(d, face, "Nosing", c - 4.5, c + 4.5, FLOOR - 0.35, FLOOR, -0.02, 0.05, SAFETY)
		for _, s in { -1, 1 } do -- laminated rubber bumpers on steel plates
			local bc = c + s * 3.6
			onFace(d, face, "BumperPlate", bc - 0.8, bc + 0.8, -1.9, 0.4, 0, 0.12, METAL)
			onFace(d, face, "Bumper", bc - 0.6, bc + 0.6, -1.7, 0.3, 0.12, 1.0, RUBBER)
		end
		WB.rect(d, "Leveler", B.x0 + 1, c - 3.6, B.x0 + 7, c + 3.6, FLOOR, FLOOR + 0.06, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
		WB.rect(d, "DoorHood", B.x0 + 1.0, c - 4.9, B.x0 + 2.4, c + 4.9, 10.9, 12.5, METAL)
		if open then -- door up: strip curtains hang in the opening
			for k = 0, 5 do
				WB.rect(d, "Strip", B.x0 + 1.6, c - 4.5 + k * 1.5 + 0.04, B.x0 + 1.7, c - 3.0 + k * 1.5 - 0.04, FLOOR + 0.3, 10.8, STRIP)
			end
		else -- door down: a white ribbed sectional door with a vision strip
			WB.rect(d, "Door", B.x0 + 0.55, c - 4.5, B.x0 + 0.8, c + 4.5, FLOOR, 10.8, { color = rgb(232, 234, 232), finish = Build.Finish.Metal })
			for y = FLOOR + 2.0, 10.0, 2.0 do
				WB.rect(d, "DoorRib", B.x0 + 0.5, c - 4.5, B.x0 + 0.55, c + 4.5, y - 0.06, y + 0.06, JOINT)
			end
			WB.rect(d, "VisionStrip", B.x0 + 0.5, c - 3.6, B.x0 + 0.56, c + 3.6, 6.4, 7.0, { color = rgb(70, 92, 104), finish = Build.Finish.Glass, transparency = 0.25 })
		end
		-- a cobalt canopy over each dock, its fascia carrying the number and what the dock takes
		onFace(d, face, "Canopy", c - 6.0, c + 6.0, 13.6, 14.0, 0, 5.4, COBALT)
		onFace(d, face, "CanopyRod", c - 5.6, c - 5.4, 14.0, 17.4, 0, 0.2, DARK)
		onFace(d, face, "CanopyRod", c + 5.4, c + 5.6, 14.0, 17.4, 0, 0.2, DARK)
		local num = onFace(d, face, "Number", c - 6.0, c - 3.6, 12.6, 13.6, 5.2, 5.4, WHITE)
		text(num, Enum.NormalId.Left, tostring(i), COBALT_TEXT)
		local lab = onFace(d, face, "Goods", c - 3.4, c + 6.0, 12.6, 13.6, 5.2, 5.4, i == 1 and { color = rgb(112, 118, 126) } or COBALTP)
		text(lab, Enum.NormalId.Left, DOCK_GOODS[i])
		local f = onFace(d, face, "CanopyLight", c - 0.8, c + 0.8, 13.52, 13.6, 2.2, 3.4, NEON)
		light(f, Enum.NormalId.Bottom, 1.3, 18)
		f:AddTag("WestbridgeNightLight")
		-- signal lights (green: come in; red: wait)
		onFace(d, face, "Signal", c + 6.4, c + 7.2, 6.8, 9.2, 0, 0.5, DARK)
		onFace(d, face, "RedLamp", c + 6.5, c + 7.1, 8.2, 8.9, 0.5, 0.56, { color = rgb(220, 40, 30), finish = { material = open and Enum.Material.SmoothPlastic or Enum.Material.Neon }, shadow = false })
		onFace(d, face, "GreenLamp", c + 6.5, c + 7.1, 7.1, 7.8, 0.5, 0.56, { color = rgb(40, 200, 80), finish = { material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic }, shadow = false })
	end
	-- the linen transfer door: up, a hood inside, cobalt jambs and head, a sign, bollards
	local xd = WB.model(m, "TransferDoor")
	local north = FACES.N
	WB.rect(xd, "DoorHood", XFER.x0 - 0.4, B.z0 + 1.0, XFER.x1 + 0.4, B.z0 + 2.4, XFER.h + 0.1, XFER.h + 1.7, METAL)
	onFace(xd, north, "Jamb", XFER.x0 - 0.4, XFER.x0, FLOOR, XFER.h + 0.4, 0, 0.3, COBALT)
	onFace(xd, north, "Jamb", XFER.x1, XFER.x1 + 0.4, FLOOR, XFER.h + 0.4, 0, 0.3, COBALT)
	onFace(xd, north, "Head", XFER.x0 - 0.4, XFER.x1 + 0.4, XFER.h, XFER.h + 0.4, 0, 0.3, COBALT)
	local xs = onFace(xd, north, "TransferSign", XFER.x0 + 0.8, XFER.x1 - 0.8, XFER.h + 1.0, XFER.h + 2.6, 0, 0.2, COBALTP)
	text(xs, Enum.NormalId.Front, "LINEN TRANSFER")
	local xl = onFace(xd, north, "WallLight", XFER.x1 + 1.2, XFER.x1 + 2.0, 9.4, 10.1, 0, 0.5, NEON)
	light(xl, nil, 0.8, 14)
	xl:AddTag("WestbridgeNightLight")
	for _, x in { XFER.x0 - 1.2, XFER.x1 + 1.2 } do K.bollard(xd, x, B.z0 - 1.0, APRON_Y) end
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------

-- A linen cart on casters: a poly bin and its load mounded a little over the rim.
local function cart(parent, cx, cz, alongX, bin, top)
	local m = WB.model(parent, "LinenCart")
	local hx, hz = alongX and 1.6 or 1.1, alongX and 1.1 or 1.6
	WB.rect(m, "Casters", cx - hx + 0.25, cz - hz + 0.25, cx + hx - 0.25, cz + hz - 0.25, FLOOR, FLOOR + 0.5, DARK)
	WB.rect(m, "Bin", cx - hx, cz - hz, cx + hx, cz + hz, FLOOR + 0.5, FLOOR + 3.6, bin)
	WB.rect(m, "Rim", cx - hx - 0.08, cz - hz - 0.08, cx + hx + 0.08, cz + hz + 0.08, FLOOR + 3.6, FLOOR + 3.8, bin)
	WB.rect(m, "Linen", cx - hx + 0.15, cz - hz + 0.15, cx + hx - 0.15, cz + hz - 0.15, FLOOR + 3.6, FLOOR + 4.4, top)
	return m
end

-- A stainless work table along X: folding (folded linen on top) or packing (wrapped bundles, film).
local function table_(parent, r, x0, x1, z0, z1, packing)
	local m = WB.model(parent, packing and "PackTable" or "FoldTable")
	WB.rect(m, "Top", x0, z0, x1, z1, FLOOR + 3.0, FLOOR + 3.2, STEEL)
	WB.rect(m, "Shelf", x0 + 0.2, z0 + 0.2, x1 - 0.2, z1 - 0.2, FLOOR + 0.6, FLOOR + 0.8, METAL)
	for _, x in { x0 + 0.2, x1 - 0.4 } do
		for _, z in { z0 + 0.2, z1 - 0.4 } do WB.rect(m, "Leg", x, z, x + 0.2, z + 0.2, FLOOR, FLOOR + 3.0, DARK) end
	end
	local cz = (z0 + z1) / 2
	for x = x0 + 0.8, x1 - 2.0, 2.3 do
		if r:NextNumber() < 0.8 then
			if packing then
				WB.rect(m, "Bundle", x, cz - 0.7, x + 1.6, cz + 0.7, FLOOR + 3.2, FLOOR + 3.2 + r:NextNumber(0.8, 1.3), LOADS[r:NextInteger(1, #LOADS)])
			else
				WB.rect(m, "Pile", x, cz - 0.8, x + 1.7, cz + 0.8, FLOOR + 3.2, FLOOR + 3.2 + r:NextNumber(0.5, 1.4), STACKS[r:NextInteger(1, #STACKS)])
			end
		end
	end
	WB.rect(m, "Stock", x0 + 0.4, z0 + 0.3, x1 - 0.4, z1 - 0.3, FLOOR + 0.8, FLOOR + 1.9, STACKS[r:NextInteger(1, #STACKS)])
	if packing then
		Build.part(m, "FilmRoll", V(1.6, 0.5, 0.5), CFrame.new(x1 - 0.9, FLOOR + 3.45, z0 + 0.45) * CFrame.Angles(0, math.pi / 2, 0), { color = rgb(226, 236, 240), finish = Build.Finish.Glass, transparency = 0.3, shape = Enum.PartType.Cylinder })
	end
	return m
end

-- Steel shelving along Z against a wall, with stacks of folded linen.
local function shelves(parent, r, x0, x1, z0, z1)
	local m = WB.model(parent, "Shelving")
	for _, x in { x0, x1 - 0.2 } do
		for _, z in { z0, z1 - 0.2 } do WB.rect(m, "Post", x, z, x + 0.2, z + 0.2, FLOOR, FLOOR + 8.4, METAL) end
	end
	for _, y in { 1.0, 3.2, 5.4, 7.6 } do
		WB.rect(m, "Shelf", x0, z0, x1, z1, FLOOR + y - 0.1, FLOOR + y, METAL)
		for z = z0 + 0.3, z1 - 2.2, 2.4 do
			if r:NextNumber() < 0.9 then
				WB.rect(m, "Stack", x0 + 0.2, z, x1 - 0.2, z + 2.0, FLOOR + y, FLOOR + y + r:NextNumber(1.0, 1.8), STACKS[r:NextInteger(1, #STACKS)])
			end
		end
	end
	return m
end

-- An office desk along X centred at (x, z), its user to the north (-Z) facing south, or `flip`.
local function desk(parent, x, z, flip, y)
	local m = WB.model(parent, "Desk")
	local s = flip and -1 or 1
	y = y or FLOOR
	WB.rect(m, "Top", x - 2.6, z - 1.3, x + 2.6, z + 1.3, y + 2.5, y + 2.7, WOOD)
	for _, dx in { -2.4, 2.4 } do WB.rect(m, "Side", x + dx - 0.12, z - 1.2, x + dx + 0.12, z + 1.2, y, y + 2.5, WHITE) end
	WB.rect(m, "Monitor", x - 1.0, z + s * 0.6 - 0.06, x + 1.0, z + s * 0.6 + 0.06, y + 3.1, y + 4.4, DARK)
	WB.rect(m, "MonitorStand", x - 0.15, z + s * 0.6 - 0.15, x + 0.15, z + s * 0.6 + 0.15, y + 2.7, y + 3.1, DARK)
	K.chair(m, V(x, y, z - s * 2.4), V(0, 0, s), FABRIC, DARK)
	return m
end

-- A high-bay light hung from `top`; `unlit` fixtures glow but carry no light (the light budget).
local function highBay(parent, at, top, unlit)
	Build.part(parent, "HighBay", V(1.2, 2.6, 2.6), CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), { color = METAL.color, finish = METAL.finish, shape = Enum.PartType.Cylinder })
	local lens = Build.part(parent, "HighBayLens", V(0.1, 2.2, 2.2), CFrame.new(at - V(0, 0.65, 0)) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(250, 250, 246), finish = { material = Enum.Material.Neon }, shape = Enum.PartType.Cylinder, shadow = false })
	WB.rect(parent, "Hanger", at.X - 0.05, at.Z - 0.05, at.X + 0.05, at.Z + 0.05, at.Y + 0.6, top, DARK)
	if not unlit then light(lens, nil, 1.3, 30, rgb(248, 250, 255)) end
end

local function sign(parent, x0, z0, x1, z1, y0, y1, face, s, look, color)
	local p = WB.rect(parent, "Sign", x0, z0, x1, z1, y0, y1, look or COBALTP)
	text(p, face, s, color)
	return p
end

-- (Q-T4) the inside doors, open: each leaf at its hinge, square to the wall, on the side with room
-- (x0, z0, x1, z1): the hand-wash door and the boiler and staff room doors into the soiled side's
-- rooms, the office door into the clean side south of the walkway
local OPEN_DOORS = {
	{ -301.5, BAR - 3.6, -301.3, BAR - 0.6 }, -- the hand-wash door (3 wide), hinged on its west side
	{ -285.0, BAR - 4.6, -284.8, BAR - 0.6 }, -- the boiler room (4 wide)
	{ -266.0, BAR - 3.6, -265.8, BAR - 0.6 }, -- the staff room (3 wide)
	{ FRONT.x0 - 4.3, -495.2, FRONT.x0 - 0.3, -495.0 }, -- the office (4 wide), hinged on its south side
}
local DOOR_OPEN = { color = rgb(30, 80, 162), finish = Build.Finish.Metal, collide = false }

-- (gameplay-ready) Each machine and workstation names itself for the laundry jobs to come: the kind
-- of station, its number, and the area it stands in (Soiled, Clean, Barrier for the pass-through
-- washers, BoilerRoom, Office). Attributes only: no PlaceId (that marks service points) and never
-- JobType. Returns `inst`, which may be nil when a generated prop is missing.
local function station(inst, kind, n, area, extra)
	if not inst then return nil end
	inst:SetAttribute("Station", kind)
	if n then inst:SetAttribute("StationNumber", n) end
	inst:SetAttribute("Area", area)
	for k, v in extra or {} do inst:SetAttribute(k, v) end
	return inst
end

function SL.interior()
	local m = section("Interior")
	local r = Random.new(6)
	-- (2026-12-17, corrections S1 and S2) two marked staging places in each dock lane (white: a back
	-- line and the line between them): 1.4 apart, their centres 2.4 either side of the lane's centre,
	-- 0.6 in from the leveler (the levelers run x -347 .. -341); the back line 0.75 inside the mouth
	local function places(parent, c)
		WB.rect(parent, "PlaceLine", -336.2, c - 4.2, -336.05, c + 4.2, FLOOR, FLOOR + 0.02, L.paint)
		WB.rect(parent, "PlaceLine", -340.4, c - 0.075, -336.2, c + 0.075, FLOOR, FLOOR + 0.02, L.paint)
	end
	-- the barrier wall: the soiled side north, the clean side south; the only ways through are the
	-- washers and a staff door with a hand-wash station. Partitions for the boiler and staff rooms.
	-- The washers pass through the wall rather than through openings cut in it: the wall runs on
	-- unbroken inside each machine's body, out of sight, so the renderer can treat the barrier as one
	-- solid wall (with openings, it saw past the narrow pieces between them and drew the scenery
	-- beyond the building through the transfer door and the south windows: +570k triangles from
	-- the Service Road).
	-- (2026-12-17, correction S3, approved 2026-12-18) the hand-wash door moved from beside the dock
	-- lanes (x -346 .. -343) to just east of the last washer (x -301.5 .. -298.5), where walkways on both
	-- sides reach it 0.6 or more from any lane; the way east of the lanes is left to the pallet jack
	local wa = WB.model(m, "Walls")
	local barHoles = { { -301.5, -298.5, FLOOR, 8.8 }, { -285, -281, FLOOR, 8.8 }, { -266, -263, FLOOR, 8.8 } }
	wall(wa, "Barrier", true, B.x0 + 1, B.x1 - 1, BAR - 0.6, BAR, FLOOR, EAVE - 0.6, barHoles, INWALL)
	wall(wa, "Partition", false, B.z0 + 1, BAR - 0.6, PLANT.x0 - 0.3, PLANT.x0, FLOOR, EAVE - 0.6, {}, INWALL)
	wall(wa, "Partition", false, B.z0 + 1, BAR - 0.6, PLANT.x1 - 0.3, PLANT.x1, FLOOR, EAVE - 0.6, {}, INWALL)
	wall(wa, "Partition", false, BAR, B.z1 - 1, FRONT.x0 - 0.3, FRONT.x0, FLOOR, EAVE - 0.6, { { -499, -495, FLOOR, 8.8 }, { -506, -500, 12.6, 17.0 } }, INWALL)
	WB.rect(wa, "OfficeGlass", FRONT.x0 - 0.2, -506, FRONT.x0 - 0.1, -500, 12.6, 17.0, GLASS)
	-- (Q-T4, 2026-12-19) the four inside doors stand open against the wall (they were solid slabs
	-- across their openings: nobody could walk from the office into the plant, or into the boiler
	-- and staff rooms); open, they never collide
	for _, s in OPEN_DOORS do WB.rect(wa, "DoorOpen", s[1], s[2], s[3], s[4], FLOOR, 8.8, DOOR_OPEN) end
	-- the washers: four washer-extractors set in the barrier, loaded from the soiled side (a door on
	-- the soiled face), emptied on the clean side; a drain along their clean side
	local ws = WB.model(m, "Washers")
	for i, x in WASHERS do
		station(prop(ws, "LaundryWasher", V(x, FLOOR, -511.2), V(0, 0, 1), 1.1), "Washer", i, "Barrier", { LoadFrom = "Soiled", UnloadTo = "Clean" })
		WB.rect(ws, "LoadPanel", x - 2.5, -513.95, x + 2.5, -513.7, FLOOR + 0.6, FLOOR + 7.0, STEEL)
		local door = Build.part(ws, "LoadDoor", V(0.2, 3.0, 3.0), CFrame.new(x, FLOOR + 3.8, -514.12) * CFrame.Angles(0, math.pi / 2, 0), { color = rgb(170, 196, 206), finish = Build.Finish.Glass, transparency = 0.3, shape = Enum.PartType.Cylinder })
		station(door, "WasherLoadDoor", i, "Soiled")
		Build.part(ws, "LoadRing", V(0.15, 3.5, 3.5), CFrame.new(x, FLOOR + 3.8, -514.02) * CFrame.Angles(0, math.pi / 2, 0), { color = DARK.color, finish = DARK.finish, shape = Enum.PartType.Cylinder })
	end
	WB.rect(ws, "Drain", -330, -508.0, -302, -507.5, FLOOR, FLOOR + 0.03, DARK)
	-- the soiled side: dock 1's lane, the transfer door's landing, the scale, sorting tables and
	-- the sorting bins, soiled carts waiting to be sorted and by the washers' loading doors
	local so = WB.model(m, "SoiledSide")
	for _, z in { DOCKS[1] - 4.5, DOCKS[1] + 4.5 } do WB.rect(so, "LaneLine", B.x0 + 1, z - 0.15, -335, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow) end
	WB.rect(so, "LaneLine", -335.3, DOCKS[1] - 4.5, -335, DOCKS[1] + 4.5, FLOOR, FLOOR + 0.02, L.yellow)
	places(so, DOCKS[1]) -- the carts and bags coming off the truck
	station(WB.rect(so, "Scale", -334, -522, -330, -518, FLOOR, FLOOR + 0.15, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } }), "Scale", 1, "Soiled")
	WB.rect(so, "ScalePost", -329.7, -522, -329.5, -521.8, FLOOR, FLOOR + 4.2, DARK)
	local sd = WB.rect(so, "ScaleDisplay", -329.9, -522.2, -329.3, -521.6, FLOOR + 4.2, FLOOR + 5.0, DARK)
	WB.signText(sd, Enum.NormalId.Back, "142 lb", SANS, rgb(90, 230, 120), 40)
	local bins = { { "TOWELS", rgb(30, 80, 162), "Towels" }, { "SHEETS", rgb(46, 140, 90), "Sheets" }, { "TABLE LINEN", rgb(214, 160, 40), "TableLinen" }, { "UNIFORMS", rgb(196, 60, 50), "Uniforms" } }
	for i = 0, 7 do
		local x0 = -316 + i * 3.0
		local b = bins[i % 4 + 1]
		local bm = station(WB.model(so, "SortBin"), "SortBin", i + 1, "Soiled", { LinenType = b[3] })
		WB.rect(bm, "Bin", x0 + 0.15, B.z0 + 1.1, x0 + 2.85, B.z0 + 3.1, FLOOR, FLOOR + 3.6, { color = b[2], finish = { material = Enum.Material.Plastic } })
		WB.rect(bm, "Linen", x0 + 0.3, B.z0 + 1.25, x0 + 2.7, B.z0 + 2.95, FLOOR + 3.6, FLOOR + 4.0, BAGS)
		local lb = WB.rect(bm, "Label", x0 + 0.3, B.z0 + 1.0, x0 + 2.7, B.z0 + 1.05, FLOOR + 5.0, FLOOR + 6.0, WHITE)
		WB.signText(lb, Enum.NormalId.Back, b[1], SANS, b[2], 40)
	end
	-- (clearance) 3.5 between the bins and the sorting tables, and between the tables and the carts at
	-- the washers' loading doors
	for i, x0 in { -315, -303 } do
		local t = station(WB.model(so, "SortTable"), "SortTable", i, "Soiled")
		WB.rect(t, "Top", x0, -523.4, x0 + 8, -520.2, FLOOR + 3.0, FLOOR + 3.2, STEEL)
		for _, x in { x0 + 0.2, x0 + 7.6 } do
			for _, z in { -523.2, -520.6 } do WB.rect(t, "Leg", x, z, x + 0.2, z + 0.2, FLOOR, FLOOR + 3.0, DARK) end
		end
		for x = x0 + 0.6, x0 + 6.0, 2.6 do
			WB.rect(t, "Heap", x, -522.8, x + 2.0, -520.8, FLOOR + 3.2, FLOOR + 3.2 + r:NextNumber(0.4, 0.9), { color = rgb(236, 236, 230), finish = CLOTH })
		end
	end
	for _, c in { { -343.2, -527.6 }, { -339.8, -527.6 }, { -336.4, -527.6 }, { -320.2, -526.4 } } do station(cart(so, c[1], c[2], true, BIN_SOILED, BAGS), "LinenCart", nil, "Soiled") end
	for _, x in WASHERS do station(cart(so, x + 0.4, -515.5, true, BIN_SOILED, BAGS), "LinenCart", nil, "Soiled") end -- at the loading doors
	-- the hand-wash station beside the staff door through the barrier (moved with it, S3)
	station(WB.rect(so, "Sink", -298.2, BAR - 2.2, -296.0, BAR - 0.6, FLOOR, FLOOR + 3.2, STEEL), "HandWash", 1, "Soiled")
	sign(so, -298.2, BAR - 0.65, -295.2, BAR - 0.6, FLOOR + 4.4, FLOOR + 5.6, Enum.NormalId.Front, "WASH HANDS", WHITE, COBALT_TEXT)
	sign(so, -329, BAR - 0.65, -303, BAR - 0.6, 10.2, 11.8, Enum.NormalId.Front, "SOILED SIDE · SORT, THEN LOAD", { color = rgb(112, 118, 126) })
	-- the clean side: the dryers face the washers, the flatwork ironer behind them
	local dr = WB.model(m, "Dryers")
	for i, x in DRYERS do
		station(prop(dr, "LaundryDryer", V(x, FLOOR, -499.2), V(0, 0, -1), 1.15), "Dryer", i, "Clean")
		Build.part(dr, "Duct", V(MON.top - (FLOOR + 8.7), 1.1, 1.1), CFrame.new(x, (FLOOR + 8.7 + MON.top) / 2, -499.2) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, shape = Enum.PartType.Cylinder })
	end
	sign(dr, -330, BAR + 0.0, -302, BAR + 0.05, 10.2, 11.8, Enum.NormalId.Back, "CLEAN SIDE · WASH · DRY · IRON · FOLD")
	-- (clearance) the carts stand against the washers they empty, leaving 4.6 open in front of the dryers
	for _, c in { { -324.5, -507.4 }, { -317.5, -507.4 }, { -310.5, -507.4 } } do station(cart(dr, c[1], c[2], true, BIN_CLEAN, STACKS[r:NextInteger(1, #STACKS)]), "LinenCart", nil, "Clean") end
	local ir = station(WB.model(m, "Ironer"), "FlatworkIroner", 1, "Clean", { FeedSide = "South" }) -- part-built: the cobalt base, grey casing, steel rolls, the feed table, a sheet going in, the stacker
	WB.rect(ir, "Base", -330, -491.6, -306, -487.2, FLOOR, FLOOR + 2.8, COBALT)
	WB.rect(ir, "Casing", -330, -491.6, -306, -488.0, FLOOR + 2.8, FLOOR + 5.0, METAL)
	WB.rect(ir, "Hood", -329.6, -491.2, -306.4, -488.4, FLOOR + 5.0, FLOOR + 5.6, DARK)
	for _, y in { FLOOR + 3.7, FLOOR + 2.4 } do
		Build.part(ir, "Roll", V(23.2, 1.5, 1.5), CFrame.new(-318, y, -487.6), { color = STEEL.color, finish = STEEL.finish, reflectance = 0.2, shape = Enum.PartType.Cylinder })
	end
	WB.rect(ir, "FeedTable", -329, -487.2, -307, -485.2, FLOOR + 3.0, FLOOR + 3.15, STEEL)
	WB.rect(ir, "Sheet", -326, -487.0, -310, -485.25, FLOOR + 3.15, FLOOR + 3.2, { color = rgb(252, 252, 250), finish = CLOTH })
	WB.rect(ir, "SheetDrop", -326, -485.3, -310, -485.2, FLOOR + 1.4, FLOOR + 3.15, { color = rgb(252, 252, 250), finish = CLOTH })
	WB.rect(ir, "Stacker", -305.6, -491.0, -301.8, -486.8, FLOOR, FLOOR + 3.0, METAL)
	WB.rect(ir, "Stacked", -305.2, -490.6, -302.2, -487.2, FLOOR + 3.0, FLOOR + 4.4, STACKS[1])
	local cp = WB.rect(ir, "Controls", -331.2, -490.4, -330, -488.4, FLOOR + 2.8, FLOOR + 5.0, DARK)
	WB.rect(ir, "Lamp", -331.25, -489.6, -331.2, -489.2, FLOOR + 4.3, FLOOR + 4.6, { color = rgb(40, 200, 80), finish = { material = Enum.Material.Neon }, shadow = false })
	cp:SetAttribute("Machine", "FlatworkIroner")
	Build.part(ir, "IronerDuct", V(MON.top - (FLOOR + 5.6), 1.2, 1.2), CFrame.new(-318, (FLOOR + 5.6 + MON.top) / 2, -490) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, shape = Enum.PartType.Cylinder })
	-- (clearance) against the south wall, leaving 3.6 along the feed table
	for _, c in { { -316, -480.4 }, { -310, -480.4 } } do station(cart(ir, c[1], c[2], true, BIN_CLEAN, STACKS[r:NextInteger(1, #STACKS)]), "LinenCart", nil, "Clean") end
	-- steam and condensate from the boiler room, along the barrier's clean face to the wash floor
	for _, y in { 18.2, 19.4 } do
		Build.part(ir, "SteamPipe", V(PLANT.x0 + 2 - -332, 0.8, 0.8), CFrame.new((PLANT.x0 + 2 + -332) / 2, y, BAR + 0.8), { color = rgb(214, 216, 216), finish = Build.Finish.Metal, shape = Enum.PartType.Cylinder })
	end
	WB.rect(ir, "SteamDrop", -326.3, BAR + 0.5, -325.7, BAR + 1.1, FLOOR + 7.2, 18.2, METAL)
	WB.rect(ir, "SteamRiser", -288.4, BAR - 3, -287.6, BAR + 1.2, 17.8, 19.8, METAL) -- through the barrier into the boiler room
	-- folding and packing: tables between the boiler room door and the office, shelves of folded
	-- linen on the office wall, clean carts
	-- (Julie, 2026-12-30, APPROVALS item 6: "the blue things and the tables are all in the way") the
	-- two middle folding tables (x -299 .. -279, z -497 .. -493.6) and the three carts between the
	-- tables came out. The other two folding tables and the two packing tables stand against the
	-- walls, so the middle is one open floor (28 x 23): folding table 1 against the barrier, 0.5 east
	-- of the hand-wash door and 5 west of the boiler room door; folding table 2 and the packing
	-- tables along the south wall, 3.8 clear of the shelves on the office wall. The green walkway is
	-- unchanged. The removed pieces' random numbers are drawn and thrown away, and each kept table
	-- draws its own as before, so every other piece in the building builds the same.
	local fo = WB.model(m, "Folding")
	local spare = Instance.new("Model") -- never parented: the removed tables' draws
	local FOLD_AT = { { -298, -290, -509.4, -506 }, { -300.6, -292.6, -482.9, -479.5 } } -- tables 1 and 2, where they stand now
	local nf = 0
	for _, z in { { -506, -502.6 }, { -497, -493.6 } } do
		for _, x in { { -299, -291 }, { -287, -279 } } do
			nf += 1
			local at = FOLD_AT[nf]
			if at then
				station(table_(fo, r, at[1], at[2], at[3], at[4], false), "FoldTable", nf, "Clean")
			else
				table_(spare, r, x[1], x[2], z[1], z[2], false)
			end
		end
	end
	spare:Destroy()
	station(table_(fo, r, -291.6, -283.6, -482.5, -479.5, true), "PackTable", 1, "Clean")
	station(table_(fo, r, -282.6, -274.6, -482.5, -479.5, true), "PackTable", 2, "Clean")
	shelves(fo, r, FRONT.x0 - 2.8, FRONT.x0 - 0.3, -509.4, -501)
	shelves(fo, r, FRONT.x0 - 2.8, FRONT.x0 - 0.3, -491, -480.2)
	for _ = 1, 3 do r:NextInteger(1, #STACKS) end -- the three carts' loads, drawn and not used
	sign(fo, -299, BAR + 0.0, -287, BAR + 0.05, 10.2, 11.8, Enum.NormalId.Back, "FOLDING & PACKING")
	-- outbound staging at docks 2 and 3: Brightwater's linen going back wrapped on pallets, clean
	-- carts, the stretch wrapper, the pallet jack and the forklift bay
	local sg = WB.model(m, "Outbound")
	for i = 2, 3 do
		local c = DOCKS[i]
		for _, z in { c - 4.5, c + 4.5 } do WB.rect(sg, "LaneLine", B.x0 + 1, z - 0.15, -335, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow) end
		WB.rect(sg, "LaneLine", -335.3, c - 4.5, -335, c + 4.5, FLOOR, FLOOR + 0.02, L.yellow)
		-- (2026-12-17, correction S1: the pallet and the cart stood on the leveler, blocking the door)
		-- the wrapped pallet waits in the first place, the clean cart in the second
		places(sg, c)
		local px, pz = -338.4, c - 2.4
		K.pallet(sg, CFrame.new(px, FLOOR, pz))
		for _, dz in { -0.85, 0.85 } do
			for _, dx in { -1.0, 1.0 } do
				WB.rect(sg, "Bale", px + dx - 0.9, pz + dz - 0.8, px + dx + 0.9, pz + dz + 0.8, FLOOR + 0.5, FLOOR + 0.5 + r:NextNumber(3.0, 3.8), LOADS[r:NextInteger(1, #LOADS)])
			end
		end
		station(cart(sg, px, c + 2.4, true, BIN_CLEAN, STACKS[r:NextInteger(1, #STACKS)]), "LinenCart", nil, "Clean")
	end
	sign(sg, B.x0 + 1.05, -503.5, B.x0 + 1.25, -491.5, 13.0, 14.4, Enum.NormalId.Right, "OUTBOUND · BRIGHTWATER LINEN")
	local wr = station(WB.model(sg, "StretchWrapper"), "StretchWrapper", 1, "Clean")
	local wc = V(-325.4, FLOOR, -482.6)
	Build.part(wr, "Turntable", V(0.6, 5.0, 5.0), CFrame.new(wc.X, FLOOR + 0.3, wc.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = DARK.color, finish = DARK.finish, shape = Enum.PartType.Cylinder })
	WB.rect(wr, "Mast", wc.X + 3.0, wc.Z - 0.3, wc.X + 3.6, wc.Z + 0.3, FLOOR, FLOOR + 8.0, COBALT)
	Build.part(wr, "Film", V(1.6, 0.6, 0.6), CFrame.new(wc.X + 2.6, FLOOR + 3.4, wc.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(226, 236, 240), finish = Build.Finish.Glass, transparency = 0.3, shape = Enum.PartType.Cylinder })
	K.pallet(wr, CFrame.new(wc.X, FLOOR + 0.6, wc.Z))
	WB.rect(wr, "Wrapped", wc.X - 1.8, wc.Z - 1.7, wc.X + 1.8, wc.Z + 1.7, FLOOR + 1.1, FLOOR + 4.9, LOADS[2])
	-- (2026-12-17, correction S3, approved 2026-12-18) the forklift is kept for other suitable work (the
	-- approval's condition), parked between docks 2 and 3 with its forks to the pier between the doors
	-- (0.35 off it) and 0.5 inside the bay's end line. The lane lines are the bay's sides: 3.9 in 4.0,
	-- as at Produce. Its old bay along the south wall is now the floor the pallet jack turns on at the
	-- stretch wrapper (parked there, it stood where the jack's operator must stand). With docks 2 and 3
	-- clear of staged loads it can line up at either door, to unload supplies; the wrapped linen goes
	-- to the docks by pallet jack
	WB.rect(sg, "BayLine", -335.3, -499.35, -335.0, -495.65, FLOOR, FLOOR + 0.02, L.yellow)
	K.forklift(sg, CFrame.lookAt(V(-340.55, FLOOR, -497.5), V(-360, FLOOR, -497.5)), { colour = rgb(30, 80, 162) })
	sign(sg, -347.0, -499.2, -346.8, -495.8, 9.0, 10.8, Enum.NormalId.Right, "FORKLIFT\nPARKING", SAFETY, rgb(26, 26, 28))
	-- The pallet jack for the outgoing docks, in a marked
	-- spot at the north end of the way east of the lanes, beside dock 2: 0.7 from the lane line, its
	-- forks toward the docks' way south
	local JX = -332.85
	K.palletJack(sg, CFrame.lookAt(V(JX, FLOOR, -507.8), V(JX, FLOOR, -490)), { colour = rgb(30, 80, 162) })
	for _, s in { { -334.3, -509.8, -331.4, -509.65 }, { -334.3, -503.25, -331.4, -503.1 }, { -334.3, -509.65, -334.15, -503.25 }, { -331.55, -509.65, -331.4, -503.25 } } do
		WB.rect(sg, "JackSpotLine", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, L.yellow)
	end
	-- the staff door by the docks is kept as an emergency exit only (S3): no walkway can reach it 0.6
	-- off the lanes, so staff come and go through the office
	sign(sg, -346.2, B.z1 - 1.2, -342.8, B.z1 - 1.0, 9.2, 10.2, Enum.NormalId.Front, "EMERGENCY EXIT", { color = rgb(24, 132, 66) }, WHITE_TEXT)
	-- (2026-12-17, correction S2) marked walkways, green: on the clean side from the office door
	-- through the folding area and along the aisle between the dryers and the ironer; on the soiled
	-- side along the aisle between the sorting tables and the washers' loading doors. Neither crosses
	-- a forklift route. (2026-12-17, S3, approved 2026-12-18) and from the moved hand-wash door, on
	-- both sides, to those walkways
	local GREEN_WALK = { color = rgb(40, 158, 88), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	local wk = WB.model(m, "Walkway")
	for _, s in { { -270.8, -499.8, -268.3, -495.0 }, { -300.9, -499.8, -270.8, -498.2 }, { -300.9, -498.2, -299.3, -495.0 }, { -330.0, -495.0, -299.3, -493.4 }, { -329.5, -519.2, -295.0, -517.6 }, { -300.9, BAR, -299.3, -499.8 }, { -300.9, -517.6, -299.3, BAR - 0.6 } } do
		WB.rect(wk, "Walk", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, GREEN_WALK)
	end
	-- lights: high bays over the soiled side, the docks, folding and packing; under the monitor
	local lt = WB.model(m, "Lights")
	local hang = EAVE - 0.6 -- the deck's underside
	for _, x in { -340, -326, -312, -298 } do highBay(lt, V(x, 19.2, -520), hang) end
	for _, z in { -504, -491 } do highBay(lt, V(-341, 19.2, z), hang) end
	for _, x in { -293, -283 } do
		highBay(lt, V(x, 19.2, -500), MON.top, x == -283) -- under the monitor
		highBay(lt, V(x, 19.2, -484), hang, x == -293)
	end
	for _, x in { -330, -316, -302 } do highBay(lt, V(x, 21.2, -495), MON.top) end
	-- the boiler room: the boiler, a hot-water tank, softeners, chemical drums and the dosing panel
	local pl = WB.model(m, "BoilerRoom")
	station(prop(pl, "LaundryBoiler", V(-281, FLOOR, -520.5), V(0, 0, 1), 1.2), "Boiler", 1, "BoilerRoom")
	Build.part(pl, "HotWaterTank", V(11, 4.2, 4.2), CFrame.new(-271.6, FLOOR + 5.5, -525.8) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(214, 216, 216), finish = Build.Finish.Metal, shape = Enum.PartType.Cylinder })
	for _, z in { -517.5, -514.6 } do
		Build.part(pl, "Softener", V(6, 1.9, 1.9), CFrame.new(-270.6, FLOOR + 3, z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(30, 80, 162), shape = Enum.PartType.Cylinder })
	end
	for i = 0, 2 do
		Build.part(pl, "Drum", V(2.8, 1.8, 1.8), CFrame.new(-288.4, FLOOR + 1.4, -527.6 + i * 2.1) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(40, 96, 176), finish = { material = Enum.Material.Plastic }, shape = Enum.PartType.Cylinder })
	end
	WB.rect(pl, "DosingPanel", PLANT.x0 + 0.05, -520, PLANT.x0 + 0.4, -516, FLOOR + 3.4, FLOOR + 7.0, { color = rgb(236, 236, 232), finish = { material = Enum.Material.Plastic } })
	local pp = WB.rect(pl, "LightPanel", -281, -515.6, -277, -513.6, EAVE - 0.68, EAVE - 0.6, NEON)
	light(pp, nil, 0.9, 20)
	sign(pl, -286.2, BAR + 0.0, -279.8, BAR + 0.05, 9.4, 10.8, Enum.NormalId.Back, "BOILER ROOM\nSTAFF ONLY", { color = rgb(196, 60, 50) })
	-- the staff room: lockers, a table and chairs
	local sr = WB.model(m, "StaffRoom")
	for i = 0, 5 do WB.rect(sr, "Locker", PLANT.x1, B.z0 + 1.2 + i * 2.0, PLANT.x1 + 2.0, B.z0 + 3.0 + i * 2.0, FLOOR, FLOOR + 7.2, COBALT) end
	WB.rect(sr, "Table", -262, -521, -255, -517, FLOOR + 2.6, FLOOR + 2.8, WOOD)
	WB.rect(sr, "TableBase", -259, -519.4, -258, -518.6, FLOOR, FLOOR + 2.6, DARK)
	for _, p in { { -261, -522.6, 1 }, { -256, -522.6, 1 }, { -261, -515.4, -1 }, { -256, -515.4, -1 } } do K.chair(sr, V(p[1], FLOOR, p[2]), V(0, 0, p[3]), FABRIC, DARK) end
	local sp = WB.rect(sr, "LightPanel", -261, -520, -257, -518, EAVE - 0.68, EAVE - 0.6, NEON)
	light(sp, nil, 0.8, 18)
	-- the front office: two storeys, tiles below and carpet above
	local fb = WB.model(m, "FrontOffice")
	local fx0, fx1 = FRONT.x0, B.x1 - 1
	WB.rect(fb, "TileFloor", fx0, BAR, fx1, B.z1 - 1, FLOOR, FLOOR + 0.04, { color = rgb(214, 210, 202), finish = { material = Enum.Material.CeramicTiles } })
	WB.rect(fb, "Ceiling", fx0, BAR, fx1, B.z1 - 1, CEIL, CEIL + 0.08, INWALL)
	WB.rect(fb, "UpperFloor", fx0, BAR, fx1, B.z1 - 1, CEIL + 0.08, UPPER - 0.04, CONCRETE)
	WB.rect(fb, "Carpet", fx0, BAR, fx1, B.z1 - 1, UPPER - 0.04, UPPER, CARPET)
	WB.rect(fb, "UpperCeiling", fx0, BAR, fx1, B.z1 - 1, UCEIL, UCEIL + 0.08, INWALL)
	for _, p in { { -262, -485, true }, { -256, -485 }, { -262, -500 }, { -256, -500, true } } do -- two of the four carry a light
		local lp = WB.rect(fb, "LightPanel", p[1] - 1.5, p[2] - 1, p[1] + 1.5, p[2] + 1, CEIL - 0.08, CEIL, NEON)
		if p[3] then light(lp, nil, 0.9, 20) end
	end
	-- the drop-off and pickup counter facing the doors: a cobalt front and a white top, a hanging
	-- sign; behind it the garment rail (pressed garments in clear bags), the press, wrapped orders
	local lc = WB.model(fb, "Counter")
	station(WB.rect(lc, "Counter", -267.4, -493.2, -256, -491.2, FLOOR, 4.0, COBALT), "DropOffCounter", 1, "Office")
	WB.rect(lc, "CounterTop", -267.6, -493.4, -255.8, -491.0, 4.0, 4.25, WHITE)
	WB.rect(lc, "Monitor", -262.2, -492.6, -260.2, -492.45, 4.25, 5.6, DARK)
	for x = -267.0, -264.0, 1.6 do WB.rect(lc, "Order", x, -492.9, x + 1.3, -491.6, 4.25, 4.25 + r:NextNumber(0.6, 1.0), STACKS[r:NextInteger(1, #STACKS)]) end
	local hs = WB.rect(lc, "HangingSign", -265, -492.3, -257, -492.1, 7.2, 8.8, COBALTP)
	text(hs, Enum.NormalId.Back, "DROP-OFF & PICKUP")
	text(hs, Enum.NormalId.Front, "STAR LAUNDRY")
	for _, x in { -263, -259 } do WB.rect(lc, "SignRod", x - 0.05, -492.25, x + 0.05, -492.15, 8.8, CEIL, DARK) end
	local garments = { rgb(250, 250, 248), rgb(214, 226, 240), rgb(30, 34, 40), rgb(250, 250, 248), rgb(150, 30, 40), rgb(226, 222, 210), rgb(40, 70, 130) }
	for _, z in { -497.5, -503 } do
		WB.rect(lc, "Rail", -262, z - 0.06, -254, z + 0.06, 8.0, 8.15, STEEL)
		for _, x in { -262, -254 } do WB.rect(lc, "RailPost", x - 0.1, z - 0.1, x + 0.1, z + 0.1, FLOOR, 8.15, STEEL) end
		for x = -261.4, -254.6, 0.7 do
			local len = r:NextNumber(3.2, 5.0)
			WB.rect(lc, "Garment", x - 0.08, z - 0.9, x + 0.08, z + 0.9, 7.9 - len, 7.9, { color = garments[r:NextInteger(1, #garments)], finish = CLOTH, transparency = 0.08 })
		end
	end
	station(prop(lc, "LaundryPress", V(-258.5, FLOOR, -507.2), V(0, 0, 1), 1.0), "GarmentPress", 1, "Office")
	shelves(lc, r, -253.2, -250.4, -509.4, -500)
	-- the customer side: waiting chairs, a plant, the star on the wall
	for _, z in { -489, -486.6, -484.2 } do K.chair(lc, V(-250.6, FLOOR, z), V(-1, 0, 0), FABRIC, DARK) end
	Scene.place(lc, "HousePlant", CFrame.new(-266.4, FLOOR, -480.6), 0.75)
	star(lc, V(FRONT.x0, 6.6, -486.0), V(1, 0, 0), 2.2)
	-- upstairs (seen through the windows): desks, a light panel each side
	local up = WB.model(fb, "Upstairs")
	desk(up, -263, -483.4, true, UPPER)
	desk(up, -255.5, -483.4, true, UPPER)
	desk(up, -254.0, -496, false, UPPER)
	desk(up, -254.0, -505, false, UPPER)
	Scene.place(up, "HousePlant", CFrame.new(-266.4, UPPER, -480.6), 0.8)
	for _, z in { -486, -502 } do
		local ul = WB.rect(up, "LightPanel", -262, z - 1, -258, z + 1, UCEIL - 0.08, UCEIL, NEON)
		if z == -486 then light(ul, nil, 0.9, 24) end -- one light upstairs
	end
	-- service points (inert until a later milestone)
	local function servicePoint(x0, z0, x1, z1, service)
		local p = WB.rect(m, "ServicePoint", x0, z0, x1, z1, FLOOR, FLOOR + 6, GHOST)
		p.CanQuery = false
		p:SetAttribute("PlaceId", "StarLaundry")
		p:SetAttribute("Service", service)
	end
	servicePoint(-267, -491, -249, -479, "LaundryCounter")
	servicePoint(B.x0 + 1, B.z0 + 1, PLANT.x0 - 0.3, BAR - 0.6, "SoiledIntake")
	servicePoint(XFER.x0, B.z0 + 1, XFER.x1, B.z0 + 6, "Transfer")
	servicePoint(-331, BAR, -301, -496, "WashFloor")
	servicePoint(-331, -496, -301, -480, "Ironer")
	servicePoint(-300, BAR, FRONT.x0 - 3, -488, "Folding")
	servicePoint(-300, -488, FRONT.x0 - 3, -479.5, "Packing")
	servicePoint(B.x0 + 1, BAR, -335, -486, "CleanDispatch")
	servicePoint(-347, -499.5, -335, -495.5, "ForkliftBay") -- (S3, 2026-12-18) between docks 2 and 3
	servicePoint(-334.3, -509.8, -331.4, -503.1, "PalletJack")
	return m
end

----------------------------------------------------------------------------------------------------
-- (Q-T4, Julie's phone playtest 2026-12-19: "a furniture reduction") Star Laundry's walking room.
-- SL.survey() measures the people's routes (WB.walkSurvey: the narrowest place on each and what
-- stands there). SL.clearance() corrects the standing building in place (it isn't rebuilt): the
-- inside doors opened and the staff room's outside door made walk-through, as SL.interior and
-- SL.shell now build them, and the pieces in REDUCE set aside in
-- ServerStorage.GreyboxReplaced.StarLaundry (kept, never deleted), each marked with why.
----------------------------------------------------------------------------------------------------
local ROUTES = {
	{ "front doors to the counter (customers' side)", V(-253.5, 0, -480), V(-261, 0, -489.6) },
	{ "front doors to behind the counter", V(-253.5, 0, -480), V(-262, 0, -494.8) },
	{ "behind the counter through the office door", V(-262, 0, -494.8), V(-271, 0, -497.4) },
	{ "office door to the folding aisle", V(-271, 0, -497.4), V(-285, 0, -499.8) },
	{ "folding aisle to the packing tables", V(-285, 0, -499.8), V(-287.6, 0, -484.2) }, -- (2026-12-30) now along the south wall
	{ "folding aisle to folding table 1", V(-285, 0, -499.8), V(-294, 0, -504.8) },
	{ "folding aisle to folding table 2", V(-285, 0, -499.8), V(-296.6, 0, -484.6) },
	{ "folding aisle to the hand-wash door (clean side)", V(-285, 0, -499.8), V(-300.1, 0, -508.8) },
	{ "through the hand-wash door", V(-300.1, 0, -508.8), V(-300.1, 0, -512.2) },
	{ "hand-wash door to the soiled walkway's west end", V(-300.1, 0, -512.2), V(-327, 0, -519.2) },
	{ "soiled walkway to the sorting bins", V(-310, 0, -518.4), V(-305, 0, -525.2) },
	{ "soiled walkway to the scale", V(-327, 0, -519.2), V(-332, 0, -520) },
	{ "soiled walkway to the transfer door", V(-327, 0, -519.2), V(-328, 0, -527.8) },
	{ "folding area into the boiler room", V(-283, 0, -507.5), V(-283, 0, -513) },
	{ "boiler room door to the dosing panel", V(-283, 0, -513), V(-288.5, 0, -518) },
	{ "behind the counter into the staff room", V(-262, 0, -494.8), V(-264, 0, -514) },
	{ "staff room to its outside door", V(-264, 0, -514), V(-260.5, 0, -528.6) },
	{ "clean walkway to the dryers' fronts", V(-300.1, 0, -499), V(-316, 0, -505) },
	{ "clean walkway along the ironer's aisle", V(-300.1, 0, -494.2), V(-329, 0, -494.2) },
	{ "ironer's aisle round to its feed table", V(-329, 0, -494.2), V(-318, 0, -483.8) },
}
function SL.survey()
	return WB.walkSurvey({ x0 = B.x0, z0 = B.z0, x1 = B.x1, z1 = B.z1, y = FLOOR, routes = ROUTES })
end

-- What the survey found too tight (2026-12-19, measured piece to piece; the doorways are their own
-- width, 3 to 4, and stay). { name, x, z, why } sets aside the one piece called `name` nearest
-- (x, z); { name, x0, z0, x1, z1, why } every piece called `name` whose middle is in that box.
-- Each is set aside and listed in the report. 14 of the 18 linen carts stay.
local CARTS_SOILED = "the soiled walkway: it stood at a washer's loading door, 3.5 from the sort tables"
local CARTS_IRONER = "the ironer's feed aisle: it stood 3.6 behind the feed table"
local RAIL_1 = "behind the counter: the first garment rail stood 3.2 behind it (the second rail stays)"
local REDUCE = {
	{ "LinenCart", -305.6, -515.5, CARTS_SOILED },
	{ "LinenCart", -312.6, -515.5, CARTS_SOILED },
	{ "LinenCart", -316.0, -480.4, CARTS_IRONER },
	{ "LinenCart", -310.0, -480.4, CARTS_IRONER },
	{ "Rail", -258.0, -497.5, RAIL_1 },
	{ "RailPost", -262.5, -498.5, -253.5, -496.5, RAIL_1 },
	{ "Garment", -262.0, -498.5, -254.0, -496.5, RAIL_1 },
}

-- The interior piece called `name` whose middle is nearest (x, z), within 1.5.
local function pieceAt(m, name, x, z)
	local best, bd = nil, 1.5
	for _, d in m:GetDescendants() do
		if d.Name == name and (d:IsA("Model") or d:IsA("BasePart")) then
			local cf = d:IsA("Model") and d:GetBoundingBox() or d.CFrame
			local dist = math.sqrt((cf.Position.X - x) ^ 2 + (cf.Position.Z - z) ^ 2)
			if dist < bd then best, bd = d, dist end
		end
	end
	return best
end

-- Every interior piece called `name` whose middle is in the box x0..x1, z0..z1.
local function piecesIn(m, name, x0, z0, x1, z1)
	local found = {}
	for _, d in m:GetDescendants() do
		if d.Name == name and (d:IsA("Model") or d:IsA("BasePart")) then
			local p = (d:IsA("Model") and d:GetBoundingBox() or d.CFrame).Position
			if p.X >= x0 and p.X <= x1 and p.Z >= z0 and p.Z <= z1 then table.insert(found, d) end
		end
	end
	return found
end

local function reduce(m)
	local done = {}
	for _, p in REDUCE do
		local why = p[#p]
		local pieces = #p == 6 and piecesIn(m, p[1], p[2], p[3], p[4], p[5]) or { pieceAt(m, p[1], p[2], p[3]) }
		for _, piece in pieces do
			local at = (piece:IsA("Model") and piece:GetBoundingBox() or piece.CFrame).Position
			piece:SetAttribute("SetAsideFor", "Q-T4 walking room") -- (the reason is in the report: attribute text is 50 at most)
			WB.setAside(piece, "StarLaundry")
			table.insert(done, string.format("set aside %s at (%.1f, %.1f): %s", p[1], at.X, at.Z, why))
		end
		if #pieces == 0 then
			table.insert(done, string.format("not found (already set aside?): %s near (%.1f, %.1f)", p[1], p[2], p[3]))
		end
	end
	return done
end

function SL.clearance()
	local r = root()
	local inside, shell = r:FindFirstChild("Interior"), r:FindFirstChild("Shell")
	assert(inside and shell, "Clearance: Star Laundry's Shell and Interior must stand")
	local report = {}
	local walls = inside:FindFirstChild("Walls")
	if walls and not walls:FindFirstChild("DoorOpen") then
		for _, d in walls:GetChildren() do
			if d.Name == "Door" and d:IsA("BasePart") then
				d:SetAttribute("SetAsideFor", "Q-T4: replaced by the open door")
				WB.setAside(d, "StarLaundry")
			end
		end
		for _, s in OPEN_DOORS do WB.rect(walls, "DoorOpen", s[1], s[2], s[3], s[4], FLOOR, 8.8, DOOR_OPEN) end
		table.insert(report, "the four inside doors opened (the closed slabs set aside)")
	end
	local sd = shell:FindFirstChild("StaffDoors")
	for _, d in sd and sd:GetChildren() or {} do
		if d.Name == "StaffDoor" and d:IsA("BasePart") and d.Position.Z < B.z0 + 1 and d.CanCollide then
			d.CanCollide = false
			d:SetAttribute("WalkThrough", true)
			table.insert(report, "the staff room's outside door made walk-through")
		end
	end
	for _, s in reduce(inside) do table.insert(report, s) end
	return report
end

-- (2026-12-22, Level 12's put-away at Star Laundry; Executive Development) An empty garment rail for
-- the library, the twin of the front office's rail: stainless, 8 long between its two posts, the
-- rail's top 7.35 above the posts' feet (the rail there stands from FLOOR to 8.15). Gameplay puts it
-- out as a step 0 piece while the job is on, along the front office's west partition, and hangs the
-- delivered pieces on it; it is not scenery. Built at the origin, long along X, its base centred on
-- its pivot and its front to -Z like the library's other pieces. Four attachments on the rail's
-- top, Hang1..Hang4 (x -2.7, -0.9, 0.9, 2.7: 1.8 apart), are where the pieces hang. Replaces an
-- earlier copy of itself, never another model of that name. Returns the model.
----------------------------------------------------------------------------------------------------
-- (Julie, 2026-12-30, APPROVALS_2026-12-30.md item 6) The folding area as SL.interior now builds it,
-- on the standing building (it isn't rebuilt): folding tables 3 and 4 and the three carts between the
-- tables set aside in ServerStorage.GreyboxReplaced.StarLaundry (kept, never deleted), folding tables
-- 1 and 2 and the two packing tables moved against the walls with their linen. Run once: a second run
-- finds the pieces gone or in their places and moves nothing. Returns the report.
----------------------------------------------------------------------------------------------------
local FOLDING_MOVES = { -- { station, number, the top's middle before, the move }
	{ "FoldTable", 1, V(-295, 0, -504.3), V(1, 0, -3.4) }, -- to x -298..-290, z -509.4..-506 (the barrier)
	{ "FoldTable", 2, V(-283, 0, -504.3), V(-13.6, 0, 23.1) }, -- to x -300.6..-292.6, z -482.9..-479.5 (the south wall)
	{ "PackTable", 1, V(-295, 0, -483.5), V(7.4, 0, 2.5) }, -- to x -291.6..-283.6, z -482.5..-479.5
	{ "PackTable", 2, V(-283, 0, -483.5), V(4.4, 0, 2.5) }, -- to x -282.6..-274.6, z -482.5..-479.5
}
local FOLDING_OUT = "Julie 2026-12-30: the folding floor opened" -- (50 at most)
function SL.foldingFloor()
	local inside = root():FindFirstChild("Interior")
	local fo = inside and inside:FindFirstChild("Folding")
	assert(fo, "foldingFloor: Star Laundry's Interior.Folding must stand")
	local report = {}
	local function at(model)
		local top = model:FindFirstChild("Top")
		return top and Vector3.new(top.Position.X, 0, top.Position.Z)
	end
	for _, c in fo:GetChildren() do
		if c:IsA("Model") then
			local kind, n = c:GetAttribute("Station"), c:GetAttribute("StationNumber")
			if (kind == "FoldTable" and (n == 3 or n == 4)) or kind == "LinenCart" then
				local p = c:GetBoundingBox().Position
				c:SetAttribute("SetAsideFor", FOLDING_OUT)
				WB.setAside(c, "StarLaundry")
				table.insert(report, string.format("set aside %s%s at (%.1f, %.1f)", kind, n and (" " .. n) or "", p.X, p.Z))
			end
		end
	end
	for _, mv in FOLDING_MOVES do
		local found
		for _, c in fo:GetChildren() do
			if c:IsA("Model") and c:GetAttribute("Station") == mv[1] and c:GetAttribute("StationNumber") == mv[2] then found = c end
		end
		local p = found and at(found)
		if not p then
			table.insert(report, string.format("not found: %s %d", mv[1], mv[2]))
		elseif (p - mv[3]).Magnitude < 0.3 then
			found:PivotTo(found:GetPivot() + mv[4])
			local q = at(found)
			table.insert(report, string.format("moved %s %d from (%.1f, %.1f) to (%.1f, %.1f)", mv[1], mv[2], p.X, p.Z, q.X, q.Z))
		elseif (p - (mv[3] + mv[4])).Magnitude < 0.3 then
			table.insert(report, string.format("%s %d already in its place", mv[1], mv[2]))
		else
			table.insert(report, string.format("left alone: %s %d stands at (%.1f, %.1f), not where it was built", mv[1], mv[2], p.X, p.Z))
		end
	end
	return report
end

local RAIL_SOURCE = "Laundry.luau saveRail (2026-12-22)"
local RAIL_LEN, RAIL_TOP = 8, 8.15 - FLOOR
function SL.saveRail(assets)
	assets = assets or game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	assert(assets, "saveRail: ServerStorage.GrindLineAssets is missing")
	local old = assets:FindFirstChild("LaundryGarmentRail")
	if old then
		assert(old:GetAttribute("Source") == RAIL_SOURCE, "saveRail: another LaundryGarmentRail is in the library")
		old:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = "LaundryGarmentRail"
	local h = RAIL_LEN / 2
	local rail = WB.rect(m, "Rail", -h, -0.06, h, 0.06, RAIL_TOP - 0.15, RAIL_TOP, STEEL)
	for _, x in { -h, h } do WB.rect(m, "RailPost", x - 0.1, -0.1, x + 0.1, 0.1, 0, RAIL_TOP, STEEL) end
	for i, x in { -2.7, -0.9, 0.9, 2.7 } do
		local a = Instance.new("Attachment")
		a.Name = "Hang" .. i
		a.CFrame = rail.CFrame:Inverse() * CFrame.new(x, RAIL_TOP, 0) -- on the rail's top
		a.Parent = rail
	end
	m.WorldPivot = CFrame.new()
	m:SetAttribute("Item", "Garment rail, 8 long, stainless, empty")
	m:SetAttribute("HangPoints", 4)
	m:SetAttribute("FirstUsed", "Star Laundry put-away (Level 12)")
	m:SetAttribute("Source", RAIL_SOURCE)
	m.Parent = assets
	return m
end

local SECTIONS = {
	Site = SL.site,
	Shell = SL.shell,
	Docks = SL.docks,
	Interior = SL.interior,
}

function SL.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	if name == "Clearance" then return SL.clearance() end -- (Q-T4) corrects in place, returns the report
	if name == "FoldingFloor" then return SL.foldingFloor() end -- (2026-12-30) corrects in place, returns the report
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	local m = f()
	if name == "Interior" and #REDUCE > 0 then reduce(m) end -- (Q-T4) a rebuild keeps the reduction
	return m, WB.finish(m)
end

SL.B, SL.WELL, SL.DOCKS = B, WELL, DOCKS
return SL
