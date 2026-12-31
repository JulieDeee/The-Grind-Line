--!nocheck
-- (Milestone 12.3g) The Copper Spoon Catering Co.: the catering company on plot 7 (Commerce Way and
-- the Service Road, at the Westbridge Loop end). Approved concept: docs/world/westbridge/10 and 11
-- (tools/westbridge-plan/copper-spoon.luau), "the chef's house and the kitchen hall":
--   an ivory limestone front house (u 0..24) under a copper mansard roof with dormers, for guests: the
--   tasting room on Commerce Way, the lobby, the event design studio, offices upstairs; a charcoal-
--   brick kitchen hall (u 24..80) with tall black-steel windows and a copper-capped roof light: the
--   pastry kitchen, plating, dispatch, the main kitchen, the dish room, the stores and receiving; a
--   covered van court on the Service Road side. Palette: ivory, charcoal, copper, wine, walnut.
--   Fonts: AccanthisADFStd (the brand, no other business uses it), Nunito (labels), Kalam (chalk).
--   Site        the terrace and pergola, two dogwoods, the herb garden, the entry and front walks,
--               bay trees at the door, the staff path, bikes, the service yard and bins, the curb
--               ramp at the accessible stall (moved opposite the entrance: CommercePark ACCESSIBLE_W).
--   Shell       floors, walls, trim, windows, the mansard and dormers, the kitchen hall's roof and
--               roof light, fans and condensers, the entrance, the terrace doors, the staff door, signs.
--   Service     the east doors, the receiving canopy, the van court, the delivery bay, a parked van.
--   FrontHouse  the tasting room, the lobby and stair, the event design studio, guest WCs, cleaning.
--   Kitchen     pastry, plating, dispatch, the main kitchen, dish room, equipment store, staff room,
--               dry store, walk-in cooler and freezer, receiving; the service points.
--   Upstairs    the upper floor: offices, meeting room, landing, archive, kitchenette.
-- Plans: u east from the west face (x = -532 + u), v south from the north face (z = -732 + v).
-- (gameplay-ready, as at Star Laundry) every workstation and machine names itself: Station,
-- StationNumber, Area; equipment that runs by itself also carries Timer (what it does) and Unattended,
-- so a later milestone can let players start it and do something else meanwhile. Attributes only: no
-- mechanics, pay or XP. Game safety: no JobType anywhere; the ServicePoints use the new, inert
-- PlaceId "CopperSpoon". Generated meshes: ServerStorage.GrindLineAssets Catering*; the
-- tableware is shared (Hospitality.luau, GrindLineAssets.Tableware). Grind Line Test
-- ONLY; see README.md: CopperSpoon.build("Site"), then Shell, Service, FrontHouse, Kitchen, Upstairs.
-- Site must run after CommercePark Parking (it cuts the walkway for the curb ramp).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit) -- the shared Commerce Park kit
local Hospitality = require(script.Parent.Hospitality) -- the shared tableware and place setting

local CS = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light
local box = Build.box
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball

-- plan
local B = { x0 = -532, x1 = -452, z0 = -732, z1 = -678 }
local FH = 24 -- the front house's depth (u); the kitchen hall is u 24..80
local function X(u) return B.x0 + u end
local function Z(v) return B.z0 + v end
local function P(u, y, v) return V(X(u), y, Z(v)) end
local FX1 = X(FH) + 0.3 -- the party wall's east face, the front house's roof edge
local FLOOR, APRON_Y = 0.8, 0.2
local CEIL, UPPER, UCEIL = 12.0, 13.0, 21.6 -- the front house: ground ceiling, upper floor, upper ceiling
local CORNICE, MTOP, INSET = 22.5, 30, 2.6 -- the mansard: from the cornice up to its flat top, set in
local PARAPET, DECK0, DECK1 = 20, 17.4, 18.0 -- the kitchen hall
local MON = { u0 = 26, u1 = 66, v0 = 22, v1 = 30, glass0 = 21.2, glass1 = 24.2, top = 25.0 } -- the roof light
local COLD = 10.6 -- the walk-ins' ceiling
local LOW, HIGH = { 2, 11 }, { 14.6, 20.6 } -- the front house's two storeys of windows
local ENTRY = { 25.4, 30.6, 10.6 } -- the guest entrance (v), its head (with the transom)
local FRENCH = { 8, 16, 10.8 } -- the terrace doors (u)
local STAFF = { 26.5, 29.5, 9.0 } -- the staff door (u), south face
local EDOORS = { { 3, 13, 10, "DISPATCH" }, { 20, 25, 10, "RETURNS" }, { 28, 34, 10, "EQUIPMENT" }, { 40, 52, 13, "RECEIVING" } } -- (v) east face
local COURT = { x0 = B.x1, x1 = -430, z0 = -740, z1 = -696, roof = 12.0 } -- the van court
local VANS = { -733.2, -719, -705 } -- the van stalls' centres (z), 14 wide

local SERIF = Font.new("rbxasset://fonts/families/AccanthisADFStd.json", Enum.FontWeight.Bold)
local SANS = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
local SCRIPT = Font.new("rbxasset://fonts/families/Kalam.json", Enum.FontWeight.Bold)
local WHITE_TEXT = rgb(252, 250, 244)
local COPPER_TEXT = rgb(196, 126, 60)
local IVORY_TEXT = rgb(240, 232, 214)
local WINE_TEXT = rgb(110, 32, 52)
local CHALK = rgb(242, 240, 232)
local INK = rgb(40, 40, 44)

-- looks
local IVORY = { color = rgb(232, 224, 206), finish = { material = Enum.Material.Limestone } }
local IVORYD = { color = rgb(211, 200, 175), finish = { material = Enum.Material.Limestone } }
local PLASTER = { color = rgb(240, 234, 222), finish = Build.Finish.Plaster } -- the guests' partitions
local CHAR = { color = rgb(62, 61, 64), finish = { material = Enum.Material.Brick } }
local CHARP = { color = rgb(52, 51, 54) } -- charcoal paint
local COPPER = { color = rgb(184, 115, 51), finish = Build.Finish.Metal }
local COPPERD = { color = rgb(142, 85, 40), finish = Build.Finish.Metal }
local SEAMS = { color = rgb(184, 115, 51), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } } -- standing-seam copper
local COPPERP = { color = rgb(176, 108, 48) } -- painted copper sign boards
local WINE = { color = rgb(110, 32, 52) }
local WINEF = { color = rgb(110, 32, 52), finish = Build.Finish.Fabric }
local WALNUT = { color = rgb(107, 74, 51), finish = Build.Finish.Wood }
local BOARDS = { color = rgb(107, 74, 51), finish = Build.Finish.Hardwood } -- walnut boards (soffits)
local BLACK = { color = rgb(34, 35, 38), finish = Build.Finish.Metal }
local STAIN = { color = rgb(201, 205, 209), finish = Build.Finish.Metal, reflectance = 0.12 } -- stainless
local STAIND = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local MARBLE = { color = rgb(242, 240, 235), finish = { material = Enum.Material.Marble } }
local QUARRY = { color = rgb(158, 92, 70), finish = { material = Enum.Material.CeramicTiles } } -- the kitchen hall floor
local TILE = { color = rgb(242, 242, 238), finish = { material = Enum.Material.CeramicTiles } } -- its walls
local TILEG = { color = rgb(214, 214, 210), finish = { material = Enum.Material.CeramicTiles } }
local OAKD = { color = rgb(150, 104, 70), finish = Build.Finish.Hardwood } -- the tasting room
local OAKP = { color = rgb(214, 186, 150), finish = Build.Finish.Hardwood } -- the studio, upstairs, the stair
local MEMBRANE = { color = rgb(141, 145, 150), finish = { material = Enum.Material.Concrete } }
local CONCRETE = { color = rgb(150, 154, 160), finish = { material = Enum.Material.Concrete } }
local PAVERS = { color = rgb(206, 194, 172), finish = { material = Enum.Material.Pavement } }
local PANEL = { color = rgb(236, 238, 238), finish = { material = Enum.Material.Plastic } } -- the walk-ins' panels
local CABINET = { color = rgb(246, 244, 238), finish = { material = Enum.Material.Plastic } }
local VINYL = { color = rgb(178, 174, 166), finish = { material = Enum.Material.Plastic } } -- (final corrections) a neutral commercial vinyl
local LEATHER = { color = rgb(140, 84, 50), finish = { material = Enum.Material.Leather } }
local GLASS = { color = rgb(157, 183, 198), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = GLASS.color, finish = GLASS.finish, transparency = 0.5, reflectance = 0.12, collide = false } -- walk-through door glass
local DGLASS = { color = rgb(48, 60, 72), finish = Build.Finish.Glass, transparency = 0.15, reflectance = 0.25 } -- the dormers (the attic behind)
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local NEON = { color = rgb(255, 236, 204), finish = { material = Enum.Material.Neon }, shadow = false }
local GHOST = { transparency = 1, collide = false, shadow = false }
local PLAIN = Enum.Material.SmoothPlastic
-- small decor: no collision, no shadow
local function deco(c, mat) return { color = c, finish = { material = mat or PLAIN }, collide = false, shadow = false } end
local CHINA = deco(rgb(250, 250, 248))
local GOLD = { color = rgb(212, 172, 92), finish = Build.Finish.Metal, collide = false, shadow = false }
local SILVER = { color = rgb(214, 216, 220), finish = Build.Finish.Metal, collide = false, shadow = false }
-- (the Fabric material darkens light colours badly at this scale: light textiles are smooth; folded
-- linen reuses Brightwater's folded-linen material, as at Star Laundry)
local function cloth(c) return { color = c, finish = { material = PLAIN } } end
local function folded(tint) return { color = tint or rgb(252, 252, 250), finish = { material = Enum.Material.Fabric, variant = "GL_BWFolded" }, collide = false, shadow = false } end
-- the event linens (Brightwater's): blush, mint, lavender, lemon, peach, sky, sage, gold, wine, navy
local LINENS = { rgb(244, 196, 200), rgb(184, 226, 206), rgb(204, 188, 230), rgb(250, 236, 160), rgb(250, 204, 170), rgb(176, 210, 240), rgb(170, 190, 150), rgb(214, 180, 100), rgb(122, 36, 58), rgb(40, 52, 92) }
local BLUSH, MINT, LAVENDER = LINENS[1], LINENS[2], LINENS[3]

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("CopperSpoon") or Build.model(cp, "CopperSpoon", {
		Business = "The Copper Spoon Catering Co.",
		Site = 7,
		SiteName = "Catering company",
		Suppliers = "WB Produce, Harvest Foods, Brightwater Linen", -- produce, wholesale food, table linen
		PlannedJobType = "CateringService", -- inert until a later milestone (never JobType)
		PlannedAddress = "Commerce Way and the Service Road",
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

-- A world box from (u0, v0) to (u1, v1).
local function R(parent, name, u0, v0, u1, v1, y0, y1, look)
	return WB.rect(parent, name, X(math.min(u0, u1)), Z(math.min(v0, v1)), X(math.max(u0, u1)), Z(math.max(v0, v1)), y0, y1, look)
end

-- A generated prop from ServerStorage.GrindLineAssets, its base centred at `at`, its front facing
-- `facing`. mode: "solid" (collides), "soft" (walk-through), "tiny" (walk-through, no shadow).
-- `fit`: scale it instead so its widest side is that many studs.
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
local function prop(parent, kind, at, facing, scale, mode, fit)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	if not src then
		warn("[CopperSpoon] missing asset " .. kind)
		return nil
	end
	local m = src:Clone()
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

local function text(part, face, s, font, color, pps, glow)
	local gui = WB.signText(part, face, s, font or SANS, color or WHITE_TEXT, pps or 40)
	if glow then
		gui.LightInfluence = 0
		gui.Brightness = glow
	end
	local lab = gui:FindFirstChildOfClass("TextLabel")
	lab.Size = UDim2.fromScale(0.92, 0.84) -- keeps scaled text inside its board
	lab.Position = UDim2.fromScale(0.04, 0.08)
	return gui
end

-- the face of a wall part looking out of face f
local function outFace(f)
	if f.runsX then return f.out > 0 and Enum.NormalId.Back or Enum.NormalId.Front end
	return f.out > 0 and Enum.NormalId.Right or Enum.NormalId.Left
end

-- a point on face f: a along it, y up, d out from it
local function fp(f, a, y, d)
	local t = f.t + f.out * d
	return f.runsX and V(a, y, t) or V(t, y, a)
end

-- A rod from a to b (not vertical), square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- (gameplay-ready) a workstation or machine names itself for the jobs to come
local function station(inst, kind, n, area, extra)
	if not inst then return nil end
	inst:SetAttribute("Station", kind)
	if n then inst:SetAttribute("StationNumber", n) end
	inst:SetAttribute("Area", area)
	for k, v in extra or {} do inst:SetAttribute(k, v) end
	return inst
end
local function timer(kind) return { Timer = kind, Unattended = true } end
-- (12.3 review) the pastry jobs to come: each station also names its Stage in the bake (Mix, Bake, Proof,
-- Cool, Prepare, Decorate, Package) and what it takes and gives; the cakes and cupcakes on show carry
-- ItemState (Plain, Decorated, Boxed), so a job can swap a plain item for a decorated one later
local function with(a, b)
	local t = table.clone(a or {})
	for k, v in b do t[k] = v end
	return t
end

-- where a worker stands at a bench (an invisible marker, for the jobs to come)
local function spot(parent, kind, n, area, u0, v0, u1, v1, y)
	local p = R(parent, "StationSpot", u0, v0, u1, v1, y or FLOOR, (y or FLOOR) + 0.2, GHOST)
	p.CanQuery = false
	return station(p, kind, n, area)
end

-- The brand mark: a copper spoon on a charcoal disc in a copper ring, facing n (horizontal), centred
-- at `at`, radius r; `both`: hung free, the mark on both faces; else mounted on a face at `at`.
local function logo(parent, at, n, r, both)
	local m = WB.model(parent, "Logo")
	local t = both and 0.3 or 0.2
	local cf = CFrame.fromMatrix(both and at or at + n * 0.12, n, V(0, 1, 0))
	Build.part(m, "Ring", V(t, r * 2, r * 2), cf, { color = COPPER.color, finish = COPPER.finish, shape = CYL })
	Build.part(m, "Disc", V(t + 0.06, r * 1.78, r * 1.78), cf, { color = CHARP.color, shape = CYL })
	for _, s in (both and { 1, -1 } or { 1 }) do
		local face = cf * CFrame.new(s * (t / 2 + 0.06), 0, 0) * CFrame.Angles(math.rad(s * 40), 0, 0)
		Build.part(m, "SpoonBowl", V(0.06, r * 0.5, r * 0.5), face * CFrame.new(0, r * 0.3, 0), { color = COPPER.color, finish = COPPER.finish, shape = CYL, shadow = false })
		Build.part(m, "SpoonHandle", V(0.06, r * 0.85, r * 0.12), face * CFrame.new(0, -r * 0.3, 0), { color = COPPER.color, finish = COPPER.finish, shadow = false })
	end
	return m
end

-- A plate of lettering on face f (a sign board, or `look` = GHOST for letters straight on the wall).
local function plate(parent, f, name, a0, a1, y0, y1, s, font, color, look, d)
	local p = onFace(parent, f, name, a0, a1, y0, y1, 0, d or 0.12, look or COPPERP)
	if look == GHOST then p.CanQuery = false end
	text(p, outFace(f), s, font, color)
	return p
end

-- A black-steel window in a wall opening: the pane set back, a frame and glazing bars; a carved
-- limestone head and sill on the front house (`stone`), an ivory sill on the kitchen hall.
local function window(parent, f, a0, a1, y0, y1, cols, rows, stone)
	onFace(parent, f, "Glass", a0, a1, y0, y1, -0.55, -0.45, GLASS)
	for _, s in { { a0, a0 + 0.22, y0, y1 }, { a1 - 0.22, a1, y0, y1 }, { a0, a1, y1 - 0.22, y1 }, { a0, a1, y0, y0 + 0.22 } } do
		onFace(parent, f, "Frame", s[1], s[2], s[3], s[4], -0.62, -0.32, BLACK)
	end
	for k = 1, cols - 1 do
		local a = a0 + k * (a1 - a0) / cols
		onFace(parent, f, "Bar", a - 0.06, a + 0.06, y0, y1, -0.6, -0.4, BLACK)
	end
	for k = 1, rows - 1 do
		local y = y0 + (stone and 0.72 or k / rows) * (y1 - y0)
		onFace(parent, f, "Bar", a0, a1, y - 0.06, y + 0.06, -0.6, -0.4, BLACK)
	end
	if stone then
		onFace(parent, f, "Hood", a0 - 0.7, a1 + 0.7, y1, y1 + 0.8, 0, 0.18, IVORYD)
		onFace(parent, f, "Sill", a0 - 0.8, a1 + 0.8, y0 - 0.45, y0, -0.55, 0.32, IVORYD)
	else
		onFace(parent, f, "Sill", a0 - 0.5, a1 + 0.5, y0 - 0.7, y0 - 0.2, -0.5, 0.3, IVORY)
	end
end

-- the faces (outside planes); a runs along x on north/south faces, along z on east/west faces
local FACES = {
	FW = { runsX = false, t = B.x0, out = -1 }, -- the front house: west (the entrance), north, south
	FN = { runsX = true, t = B.z0, out = -1 },
	FS = { runsX = true, t = B.z1, out = 1 },
	PE = { runsX = false, t = FX1, out = 1 }, -- the party wall's east face (above the kitchen roof)
	KN = { runsX = true, t = B.z0, out = -1 }, -- the kitchen hall: north (Commerce Way), south, east
	KS = { runsX = true, t = B.z1, out = 1 },
	KE = { runsX = false, t = B.x1, out = 1 },
}
local WIN = { FW = {}, FN = {}, FS = {}, KN = {}, KE = {}, KS = {} } -- { a0, a1, y0, y1, cols, rows }
for _, v in { 4, 12, 43, 50 } do table.insert(WIN.FW, { Z(v - 1.7), Z(v + 1.7), LOW[1], LOW[2], 2, 2 }) end
for _, v in { 4, 12, 20, 28, 36, 43, 50 } do table.insert(WIN.FW, { Z(v - 1.5), Z(v + 1.5), HIGH[1], HIGH[2], 2, 2 }) end
for _, u in { 3.5, 20.5 } do table.insert(WIN.FN, { X(u - 1.5), X(u + 1.5), LOW[1], LOW[2], 2, 2 }) end
for _, u in { 4, 12, 20 } do table.insert(WIN.FN, { X(u - 1.5), X(u + 1.5), HIGH[1], HIGH[2], 2, 2 }) end
for _, u in { 4, 8, 20 } do table.insert(WIN.FS, { X(u - 1.5), X(u + 1.5), HIGH[1], HIGH[2], 2, 2 }) end
for _, w in { { 26.5, 31 }, { 33, 37.5 }, { 44, 48.5 }, { 50.5, 55 }, { 57, 61.5 }, { 63.5, 66 } } do
	table.insert(WIN.KN, { X(w[1]), X(w[2]), 3, 13.2, w[2] - w[1] > 3 and 2 or 1, 3 })
end
for _, w in { { 3.5, 12.5 }, { 20.5, 33.5 } } do table.insert(WIN.KE, { Z(w[1]), Z(w[2]), 14.4, 17.6, 4, 1 }) end
table.insert(WIN.KS, { X(66), X(78), 14.4, 17.6, 4, 1 })
local HOLES = { FW = {}, FN = {}, FS = {}, KN = {}, KE = {}, KS = {} }
for k, ws in WIN do
	for _, w in ws do table.insert(HOLES[k], { w[1], w[2], w[3], w[4] }) end
end
table.insert(HOLES.FW, { Z(ENTRY[1]), Z(ENTRY[2]), FLOOR, ENTRY[3] })
table.insert(HOLES.FN, { X(FRENCH[1]), X(FRENCH[2]), FLOOR, FRENCH[3] })
table.insert(HOLES.KS, { X(STAFF[1]), X(STAFF[2]), FLOOR, STAFF[3] })
for _, d in EDOORS do table.insert(HOLES.KE, { Z(d[1]), Z(d[2]), FLOOR, d[3] }) end
-- the party wall (a = z): the pastry window (guests watch the bakers from the tasting room), the
-- service door to the kitchen, the cleaning room's door, the head chef's window over the kitchen
local PARTY = { { Z(2), Z(9), 3.4, 9.4 }, { Z(16.5), Z(19.5), FLOOR, 9.0 }, { Z(48), Z(51), FLOOR, 9.0 }, { Z(16), Z(25), 14.6, 17.0 } }

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function CS.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/07 Catering company"), "CommercePark")
	-- the accessible stall, now opposite the entrance (z -710..-701): a curb ramp onto the walkway
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	local pk = cp and cp:FindFirstChild("Parking")
	m:SetAttribute("PartsCut", K.cutOut(pk and pk:FindFirstChild("West"), -556, -704.5, -554, -701.5, "Copper Spoon curb ramp"))
	Build.part(m, "CurbRamp", V(3, FLOOR - APRON_Y, 2), CFrame.new(-555, (APRON_Y + FLOOR) / 2, -703) * CFrame.Angles(0, math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	-- the walks: from the parking walkway to the door, along the west front, the terrace on Commerce
	-- Way (level with the floor), the staff path round the back
	local wk = WB.model(m, "Walks")
	for _, r in {
		{ "EntryWalk", -552, -707, -536, -701, PAVERS }, { "FrontWalk", -536, B.z0, B.x0, B.z1, PAVERS },
		{ "Terrace", -536, -747.5, -500, B.z0, PAVERS },
		{ "StaffPath", -552, -668, -502, -664, PAVERS }, { "StaffPath", -506, B.z1, -502, -668, PAVERS },
		{ "BikePad", -521, -675, -511, -668, PAVERS },
	} do
		WB.rect(wk, r[1], r[2], r[3], r[4], r[5], 0, FLOOR, r[6])
		WB.noGrass(wk, r[2], r[3], r[4], r[5])
	end
	for _, e in { { -536, -747.5, -500, -747 }, { -536, -747, -535.5, B.z0 }, { -500.5, -747, -500, B.z0 } } do
		WB.rect(wk, "TerraceEdge", e[1], e[2], e[3], e[4], 0, FLOOR + 0.02, IVORY)
	end
	-- the terrace: a black-steel and walnut pergola strung with festoon lamps (they glow; no lights),
	-- three tables, lavender in copper pots
	local te = WB.model(m, "Terrace")
	local px0, px1, pz0, pz1 = -532, -514, -746, -736
	for _, x in { px0, px1 } do
		for _, z in { pz0, pz1 } do WB.rect(te, "Post", x - 0.25, z - 0.25, x + 0.25, z + 0.25, FLOOR, 9.8, BLACK) end
	end
	for _, z in { pz0, pz1 } do WB.rect(te, "Beam", px0 - 0.6, z - 0.2, px1 + 0.6, z + 0.2, 9.8, 10.4, WALNUT) end
	for x = px0 + 1, px1 - 0.9, 3 do WB.rect(te, "Rafter", x - 0.15, pz0 - 0.8, x + 0.15, pz1 + 0.8, 10.4, 10.8, WALNUT) end
	for _, z in { -744, -741, -738 } do
		WB.rect(te, "Festoon", px0, z - 0.03, px1, z + 0.03, 9.36, 9.42, BLACK)
		for k = 0, 4 do
			local x = px0 + 2 + k * 3.5
			local sag = 0.5 - math.abs(k - 2) * 0.2
			Build.part(te, "Bulb", V(0.38, 0.38, 0.38), CFrame.new(x, 9.2 - sag, z), { color = rgb(255, 222, 160), finish = { material = Enum.Material.Neon }, shape = BALL, collide = false, shadow = false })
		end
	end
	for _, t in { { -528, -741 }, { -518.5, -741 }, { -506, -740 } } do Scene.place(te, "DiningSet", CFrame.new(t[1], FLOOR, t[2])) end -- 4.3 between
	for _, p in { { -534.6, -746 }, { -501.4, -746 }, { -514.2, -733.3 } } do
		WB.disc(te, "Pot", V(p[1], 0, p[2]), 0.75, FLOOR, FLOOR + 1.4, COPPER)
		Scene.place(te, "ParkSalvia", CFrame.new(p[1], FLOOR + 1.4, p[2]), 1.0)
	end
	-- two small dogwoods, either side of the terrace
	for i, t in { { -540.5, -742 }, { -497.5, -742.5 } } do
		WB.disc(te, "TreeRing", V(t[1], 0, t[2]), 2.6, 0, 0.08, L.mulch)
		WB.tree(te, "StoreDogwood", t[1], t[2], 0.55, 700 + i, 0.08)
	end
	-- the kitchen herb garden between the parking and the front: raised limestone beds on gravel, each
	-- with its slate label; a strip of herbs under the kitchen hall's windows on Commerce Way
	local hg = WB.model(m, "HerbGarden")
	local HERBS = {
		{ "LAVENDER", "ParkSalvia", "ParkCatmint" }, { "ROSEMARY", "ParkGrass", "Boxwood" }, { "THYME", "Boxwood", "ParkAlyssum" },
		{ "SAGE", "ParkCatmint", "ParkGrass" }, { "MINT", "ParkPhlox", "Boxwood" }, { "BASIL", "Boxwood", "ParkCatmint" },
	}
	local hr = Random.new(707)
	local nb = 0
	for _, g in { { -730, -707, -729.4, -710.6, 1 }, { -701, -682, -697.4, -682.6, -1 } } do
		WB.rect(hg, "Gravel", -550, g[1], -536, g[2], 0, 0.1, L.gravel)
		WB.noGrass(hg, -550, g[1], -536, g[2])
		for _, x in { -548, -543, -538 } do
			nb += 1
			local h = HERBS[nb]
			WB.rect(hg, "Bed", x - 1.4, g[3], x + 1.4, g[4], 0, 1.2, IVORY)
			WB.rect(hg, "Soil", x - 1.15, g[3] + 0.25, x + 1.15, g[4] - 0.25, 1.2, 1.26, L.mulch)
			local n = 5
			for k = 0, n - 1 do
				local z = g[3] + 1.6 + k * (g[4] - g[3] - 3.2) / (n - 1)
				local kind = h[2 + k % 2]
				Scene.place(hg, kind, CFrame.new(x + hr:NextNumber(-0.3, 0.3), 1.26, z) * CFrame.Angles(0, hr:NextNumber(0, 6.28), 0), kind == "Boxwood" and 0.6 or hr:NextNumber(0.75, 0.95))
			end
			local lz = g[5] > 0 and g[4] or g[3] -- the end by the entry walk
			local tag = WB.rect(hg, "Label", x - 0.6, math.min(lz + g[5] * 0.02, lz + g[5] * 0.12), x + 0.6, math.max(lz + g[5] * 0.02, lz + g[5] * 0.12), 0.5, 1.1, { color = rgb(58, 60, 64), finish = { material = Enum.Material.Slate } })
			text(tag, g[5] > 0 and Enum.NormalId.Back or Enum.NormalId.Front, h[1], SANS, CHALK, 60)
		end
	end
	local hs = WB.model(m, "HerbStrip")
	WB.rect(hs, "Bed", -496, -735.2, -460, B.z0, 0, 0.9, IVORY)
	WB.rect(hs, "Soil", -495.7, -734.9, -460.3, B.z0, 0.9, 0.95, L.mulch)
	WB.noGrass(hs, -496, -735.2, -460, B.z0)
	local strip = { "ParkCatmint", "ParkGrass", "ParkSalvia", "Boxwood" }
	for k = 0, 11 do
		local kind = strip[k % 4 + 1]
		Scene.place(hs, kind, CFrame.new(-494.5 + k * 3.0, 0.95, -733.6) * CFrame.Angles(0, hr:NextNumber(0, 6.28), 0), kind == "Boxwood" and 0.7 or hr:NextNumber(0.8, 1.0))
	end
	-- clipped bay trees in copper planters either side of the entrance
	for _, v in { 21, 35 } do
		local z = Z(v)
		WB.rect(hs, "Planter", -535.5, z - 0.9, -533.7, z + 0.9, FLOOR, FLOOR + 1.8, COPPER)
		WB.rect(hs, "PlanterRim", -535.6, z - 1.0, -533.6, z + 1.0, FLOOR + 1.8, FLOOR + 1.95, COPPERD)
		WB.rect(hs, "BayTrunk", -534.7, z - 0.1, -534.5, z + 0.1, FLOOR + 1.95, FLOOR + 3.4, WALNUT)
		Scene.place(hs, "Boxwood", CFrame.new(-534.6, FLOOR + 3.2, z), 1.4)
	end
	-- round the back: the bike rack, the service yard and the bins behind a brick wall with copper gates
	local bk = WB.model(m, "Back")
	for _, x in { -519, -516, -513 } do K.bikeHoop(bk, V(x, FLOOR, -671.5)) end
	K.bike(bk, "Bicycle", V(-517.5, FLOOR, -671.5), true)
	WB.rect(bk, "ServiceYard", -476, B.z1, -452, -660, 0, APRON_Y, CONCRETE)
	WB.noGrass(bk, -476, B.z1, -452, -660)
	for _, w in { { -470, -674, -455, -673.4 }, { -470, -662.6, -455, -662 }, { -470, -673.4, -469.4, -662.6 } } do
		WB.rect(bk, "BinWall", w[1], w[2], w[3], w[4], APRON_Y, 6.2, CHAR)
		WB.rect(bk, "BinWallCap", w[1] - 0.1, w[2] - 0.1, w[3] + 0.1, w[4] + 0.1, 6.2, 6.45, COPPER)
	end
	for _, g in { { -673.3, -668.1 }, { -667.9, -662.7 } } do
		WB.rect(bk, "Gate", -455.3, g[1], -455.1, g[2], APRON_Y + 0.4, 5.6, COPPER)
	end
	WB.rect(bk, "Dumpster", -468.8, -673.2, -462.8, -670.6, APRON_Y + 0.4, APRON_Y + 4.2, { color = WINE.color, finish = Build.Finish.Metal })
	WB.rect(bk, "DumpsterLid", -468.9, -673.3, -462.7, -670.5, APRON_Y + 4.2, APRON_Y + 4.4, { color = rgb(30, 30, 32) })
	WB.rect(bk, "RecycleBin", -461.8, -673.1, -459.2, -670.9, APRON_Y, APRON_Y + 3.6, { color = rgb(40, 120, 70), finish = { material = Enum.Material.Plastic } })
	WB.rect(bk, "FoodWasteBin", -468.6, -664.8, -466.4, -662.9, APRON_Y, APRON_Y + 3.2, { color = rgb(96, 70, 48), finish = { material = Enum.Material.Plastic } })
	Build.part(bk, "OilDrum", V(3.0, 1.9, 1.9), CFrame.new(-463, APRON_Y + 1.5, -664.0) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(214, 166, 40), shape = CYL })
	-- for drivers on the Service Road: on the island, midway between its boxwoods at x -425 and -419
	local sg = WB.model(m, "DriverSign")
	-- (2026-12-20, Julie's playtest section 5) the panel 0.36 thick, so the 0.3 posts sit inside it,
	-- and the posts end under its top: they show only below it, never on either face or above it
	for _, d in { -2.3, 2.3 } do WB.rect(sg, "Post", -422.15, -653 + d - 0.15, -421.85, -653 + d + 0.15, APRON_Y, 7.1, BLACK) end
	local sp = WB.rect(sg, "Panel", -422.18, -655.6, -421.82, -650.4, 4.0, 7.2, COPPERP)
	text(sp, Enum.NormalId.Right, "THE COPPER SPOON\nVans: the covered court\nDeliveries: receiving door", SANS, WHITE_TEXT)
	text(sp, Enum.NormalId.Left, "THE COPPER SPOON\nCATERING CO.", SERIF, WHITE_TEXT)
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------

-- One sloped face of the mansard: from its bottom edge base0..base1 (at the cornice) up and in to the
-- flat top; d = its outward direction. The middle as one plate, the ends as triangles, the outer face
-- on the roof plane.
local function mansardFace(parent, base0, base1, d)
	local along = (base1 - base0).Unit
	local rise = V(0, MTOP - CORNICE, 0) - d * INSET
	local b0, b1 = base0 + along * INSET, base1 - along * INSET
	local t0, t1 = b0 + rise, b1 + rise
	local n = (d * (MTOP - CORNICE) + V(0, INSET, 0)).Unit
	local sh = -n * 0.2
	local bm, tm = (b0 + b1) / 2, (t0 + t1) / 2
	Build.part(parent, "Slope", V((b1 - b0).Magnitude, 0.4, (tm - bm).Magnitude), CFrame.lookAt((bm + tm) / 2 + sh, tm + sh), SEAMS)
	WB.triangle(parent, "SlopeEnd", base0 + sh, b0 + sh, t0 + sh, 0.4, SEAMS)
	WB.triangle(parent, "SlopeEnd", base1 + sh, b1 + sh, t1 + sh, 0.4, SEAMS)
	rod(parent, "Hip", base0, t0, 0.3, COPPERD)
end

-- A dormer on face f at a: a limestone box out of the slope, a black-steel window, a copper cap and
-- pediment.
local function dormer(parent, f, a)
	local m = WB.model(parent, "Dormer")
	onFace(m, f, "Box", a - 1.8, a + 1.8, CORNICE + 1.2, MTOP - 1.4, -3.0, -0.3, IVORY)
	onFace(m, f, "Cap", a - 2.0, a + 2.0, MTOP - 1.4, MTOP - 1.15, -3.0, -0.1, COPPER)
	onFace(m, f, "Frame", a - 1.25, a + 1.25, CORNICE + 1.45, MTOP - 2.45, -0.3, -0.25, BLACK)
	onFace(m, f, "Glass", a - 1.1, a + 1.1, CORNICE + 1.6, MTOP - 2.6, -0.25, -0.2, DGLASS)
	onFace(m, f, "Bar", a - 0.07, a + 0.07, CORNICE + 1.6, MTOP - 2.6, -0.25, -0.15, BLACK)
	WB.triangle(m, "Pediment", fp(f, a - 2.3, MTOP - 1.15, -0.35), fp(f, a + 2.3, MTOP - 1.15, -0.35), fp(f, a, MTOP + 0.4, -0.35), 0.3, COPPER)
	return m
end

function CS.shell()
	local m = section("Shell")
	-- floors (their finishes): oak in the tasting room, marble in the lobby, pale oak in the studio,
	-- tiles in the WCs, red quarry tile through the kitchen hall
	local fl = WB.model(m, "Floors")
	R(fl, "Floor", 0, 0, 24, 20, 0, FLOOR, OAKD)
	R(fl, "Floor", 0, 20, 24, 36, 0, FLOOR, MARBLE)
	R(fl, "Floor", 0, 36, 12, 54, 0, FLOOR, OAKP)
	R(fl, "Floor", 12, 36, 24, 54, 0, FLOOR, TILEG)
	R(fl, "Floor", 24, 0, 80, 54, 0, FLOOR, QUARRY)
	WB.noGrass(fl, B.x0 - 1, B.z0 - 1, B.x1 + 1, B.z1 + 1)
	-- walls: ivory limestone round the front house (to the cornice), charcoal brick round the kitchen
	-- hall (to its parapet), white tile inside the kitchen hall
	local wl = WB.model(m, "Walls")
	wall(wl, "Limestone", false, B.z0, B.z1, B.x0, B.x0 + 1, 0, CORNICE, HOLES.FW, IVORY)
	wall(wl, "Limestone", true, B.x0 + 1, FX1, B.z0, B.z0 + 1, 0, CORNICE, HOLES.FN, IVORY)
	wall(wl, "Limestone", true, B.x0 + 1, FX1, B.z1 - 1, B.z1, 0, CORNICE, HOLES.FS, IVORY)
	wall(wl, "PartyWall", false, B.z0 + 1, B.z1 - 1, X(FH) - 0.5, FX1, 0, CORNICE, PARTY, IVORY)
	wall(wl, "Brick", true, FX1, B.x1, B.z0, B.z0 + 1, 0, PARAPET, HOLES.KN, CHAR)
	wall(wl, "Brick", true, FX1, B.x1, B.z1 - 1, B.z1, 0, PARAPET, HOLES.KS, CHAR)
	wall(wl, "Brick", false, B.z0 + 1, B.z1 - 1, B.x1 - 1, B.x1, 0, PARAPET, HOLES.KE, CHAR)
	local T = 0.12
	wall(wl, "Tile", true, FX1, B.x1 - 1, B.z0 + 1, B.z0 + 1 + T, FLOOR, DECK0, HOLES.KN, TILE)
	wall(wl, "Tile", true, FX1, B.x1 - 1, B.z1 - 1 - T, B.z1 - 1, FLOOR, DECK0, HOLES.KS, TILE)
	wall(wl, "Tile", false, B.z0 + 1 + T, B.z1 - 1 - T, B.x1 - 1 - T, B.x1 - 1, FLOOR, DECK0, HOLES.KE, TILE)
	wall(wl, "Tile", false, B.z0 + 1 + T, B.z1 - 1 - T, FX1, FX1 + T, FLOOR, DECK0, PARTY, TILE)
	-- trim: the tooled limestone base course and the string course between the floors, the copper
	-- cornice under the mansard; the kitchen hall's limestone base and copper coping
	local tr = WB.model(m, "Trim")
	for _, k in { "FW", "FN", "FS" } do
		local f = FACES[k]
		local a0, a1 = f.runsX and B.x0 or B.z0, f.runsX and FX1 or B.z1
		for _, s in runs(a0, a1, HOLES[k], 0.9) do onFace(tr, f, "BaseCourse", s[1], s[2], 0, 1.8, 0, 0.15, IVORYD) end
		onFace(tr, f, "StringCourse", a0, a1, 12.6, 13.3, 0, 0.2, IVORYD)
	end
	for _, c in {
		{ FACES.FW, B.z0 - 0.6, B.z1 + 0.6 }, { FACES.FN, B.x0 - 0.6, FX1 + 0.6 }, { FACES.FS, B.x0 - 0.6, FX1 + 0.6 }, { FACES.PE, B.z0 - 0.6, B.z1 + 0.6 },
	} do
		onFace(tr, c[1], "Cornice", c[2], c[3], CORNICE - 1.1, CORNICE + 0.1, 0, 0.6, COPPER)
		onFace(tr, c[1], "CorniceBed", c[2] + 0.1, c[3] - 0.1, CORNICE - 1.4, CORNICE - 1.1, 0, 0.45, COPPERD)
	end
	for _, k in { "KN", "KS", "KE" } do
		local f = FACES[k]
		local a0, a1 = f.runsX and FX1 or B.z0, f.runsX and B.x1 or B.z1
		for _, s in runs(a0, a1, HOLES[k], 0.9) do onFace(tr, f, "BaseCourse", s[1], s[2], 0, 1.8, 0, 0.15, IVORY) end
		onFace(tr, f, "Coping", a0 - (f.runsX and 0 or 0.2), a1 + 0.2, PARAPET, PARAPET + 1, -1.1, 0.2, COPPER)
	end
	-- windows
	local wn = WB.model(m, "Windows")
	for k, ws in WIN do
		for _, w in ws do window(wn, FACES[k], w[1], w[2], w[3], w[4], w[5], w[6], string.sub(k, 1, 1) == "F") end
	end
	-- the mansard: standing-seam copper on all four sides, hips, a copper top; five dormers (three on
	-- the entrance front, two on Commerce Way)
	local mr = WB.model(m, "Mansard")
	local c = CORNICE
	mansardFace(mr, V(B.x0, c, B.z0), V(FX1, c, B.z0), V(0, 0, -1))
	mansardFace(mr, V(FX1, c, B.z1), V(B.x0, c, B.z1), V(0, 0, 1))
	mansardFace(mr, V(B.x0, c, B.z1), V(B.x0, c, B.z0), V(-1, 0, 0))
	mansardFace(mr, V(FX1, c, B.z0), V(FX1, c, B.z1), V(1, 0, 0))
	WB.rect(mr, "Top", B.x0 + INSET - 0.2, B.z0 + INSET - 0.2, FX1 - INSET + 0.2, B.z1 - INSET + 0.2, MTOP - 0.05, MTOP + 0.3, COPPERD)
	for _, v in { 12, 28, 43 } do dormer(mr, FACES.FW, Z(v)) end
	for _, u in { 8, 16 } do dormer(mr, FACES.FN, X(u)) end
	-- inside: the upper ceiling closes off the attic
	WB.rect(mr, "UpperCeiling", B.x0 + 1, B.z0 + 1, X(FH) - 0.5, B.z1 - 1, UCEIL, UCEIL + 0.2, PLASTER)
	-- the kitchen hall's roof: a membrane deck round the roof light; the roof light's charcoal cladding,
	-- a band of glass all round, a copper cap; the hood's two exhaust fans on the cap, condensers over
	-- the walk-ins
	local rf = WB.model(m, "Roof")
	local mx0, mx1, mz0, mz1 = X(MON.u0), X(MON.u1), Z(MON.v0), Z(MON.v1)
	local kx0, kx1, kz0, kz1 = FX1, B.x1 - 1, B.z0 + 1, B.z1 - 1
	WB.rect(rf, "Deck", kx0, kz0, kx1, mz0, DECK0, DECK1, MEMBRANE)
	WB.rect(rf, "Deck", kx0, mz1, kx1, kz1, DECK0, DECK1, MEMBRANE)
	WB.rect(rf, "Deck", kx0, mz0, mx0, mz1, DECK0, DECK1, MEMBRANE)
	WB.rect(rf, "Deck", mx1, mz0, kx1, mz1, DECK0, DECK1, MEMBRANE)
	local mn = WB.model(rf, "RoofLight")
	for _, s in { { mx0 - 0.4, mz0 - 0.4, mx1 + 0.4, mz0 }, { mx0 - 0.4, mz1, mx1 + 0.4, mz1 + 0.4 }, { mx0 - 0.4, mz0, mx0, mz1 }, { mx1, mz0, mx1 + 0.4, mz1 } } do
		WB.rect(mn, "Cladding", s[1], s[2], s[3], s[4], DECK1 - 0.6, MON.glass0, CHAR)
		WB.rect(mn, "Glass", s[1], s[2], s[3], s[4], MON.glass0, MON.glass1, GLASS)
		WB.rect(mn, "Fascia", s[1], s[2], s[3], s[4], MON.glass1, MON.top, CHAR)
	end
	for x = mx0, mx1 + 0.01, 5 do
		for _, z in { mz0 - 0.2, mz1 + 0.2 } do WB.rect(mn, "Mullion", x - 0.12, z - 0.26, x + 0.12, z + 0.26, MON.glass0, MON.glass1, BLACK) end
	end
	WB.rect(mn, "Cap", mx0 - 0.9, mz0 - 0.9, mx1 + 0.9, mz1 + 0.9, MON.top, MON.top + 0.5, COPPER)
	WB.rect(mn, "CapEdge", mx0 - 0.95, mz0 - 0.95, mx1 + 0.95, mz1 + 0.95, MON.top - 0.15, MON.top, COPPERD)
	for _, u in { 36, 46, 56 } do WB.rect(mn, "Truss", X(u) - 0.2, mz0, X(u) + 0.2, mz1, MON.top - 0.7, MON.top, BLACK) end
	for _, u in { 48, 56 } do
		local cx, cz = X(u), Z(25.5)
		WB.rect(rf, "FanCurb", cx - 1.3, cz - 1.3, cx + 1.3, cz + 1.3, MON.top + 0.5, MON.top + 1.0, STAIN)
		WB.disc(rf, "ExhaustFan", V(cx, 0, cz), 1.2, MON.top + 1.0, MON.top + 2.4, STAIN)
		WB.disc(rf, "FanHood", V(cx, 0, cz), 1.45, MON.top + 2.4, MON.top + 2.6, STAIND)
	end
	for _, u in { 62, 66 } do
		local cx, cz = X(u), Z(44)
		WB.rect(rf, "Condenser", cx - 1.2, cz - 1.2, cx + 1.2, cz + 1.2, DECK1, DECK1 + 2.6, { color = rgb(214, 216, 216), finish = Build.Finish.Metal })
		WB.disc(rf, "CondenserFan", V(cx, 0, cz), 0.95, DECK1 + 2.6, DECK1 + 2.68, BLACK)
	end
	-- the guest entrance on the west front: limestone pilasters and a surround, walnut-and-glass doors
	-- (walk-through) under a glazed transom, a copper canopy with a walnut ceiling, copper lanterns,
	-- the hanging sign
	local en = WB.model(m, "Entrance")
	local fw = FACES.FW
	for _, a in { 22.8, 31.8 } do
		onFace(en, fw, "Pilaster", Z(a), Z(a + 1.4), 0, 12.4, 0, 0.5, IVORYD)
		onFace(en, fw, "PilasterCap", Z(a) - 0.15, Z(a + 1.4) + 0.15, 12.4, 12.8, -0.1, 0.65, IVORY)
	end
	onFace(en, fw, "Surround", Z(24.6), Z(ENTRY[1]), FLOOR, ENTRY[3], 0, 0.25, IVORYD)
	onFace(en, fw, "Surround", Z(ENTRY[2]), Z(31.4), FLOOR, ENTRY[3], 0, 0.25, IVORYD)
	onFace(en, fw, "Surround", Z(24.6), Z(31.4), ENTRY[3], ENTRY[3] + 0.4, 0, 0.25, IVORYD)
	local door = { color = WALNUT.color, finish = WALNUT.finish, collide = false }
	onFace(en, fw, "DoorGlass", Z(25.9), Z(27.8), 1.6, 8.4, -0.55, -0.45, LEAF)
	onFace(en, fw, "DoorGlass", Z(28.2), Z(30.1), 1.6, 8.4, -0.55, -0.45, LEAF)
	for _, s in { { 25.4, 25.9, FLOOR, 9.0 }, { 30.1, 30.6, FLOOR, 9.0 }, { 27.8, 28.2, FLOOR, 9.0 }, { 25.4, 30.6, 8.4, 9.2 }, { 25.4, 30.6, FLOOR, 1.6 } } do
		onFace(en, fw, "DoorFrame", Z(s[1]), Z(s[2]), s[3], s[4], -0.62, -0.38, door)
	end
	onFace(en, fw, "Transom", Z(ENTRY[1]), Z(ENTRY[2]), 9.2, ENTRY[3], -0.55, -0.45, GLASS)
	for _, a in { 27.45, 28.55 } do onFace(en, fw, "Pull", Z(a) - 0.07, Z(a) + 0.07, 3.8, 6.6, -0.38, -0.2, { color = WINE.color, finish = Build.Finish.Metal, collide = false }) end
	local cn = onFace(en, fw, "Canopy", Z(22.2), Z(33.8), 11.0, 12.9, 0, 4.5, COPPER)
	text(cn, Enum.NormalId.Left, "THE COPPER SPOON", SERIF, WHITE_TEXT, 40)
	onFace(en, fw, "CanopyCeiling", Z(22.3), Z(33.7), 10.85, 11.0, 0, 4.4, BOARDS)
	for _, a in { 22.6, 33.4 } do rod(en, "TieRod", fp(fw, Z(a), 16.0, 0.1), fp(fw, Z(a), 12.9, 4.2), 0.16, BLACK) end
	for i, a in { 25.5, 30.5 } do
		local dl = onFace(en, fw, "Downlight", Z(a) - 0.5, Z(a) + 0.5, 10.78, 10.85, 1.8, 2.8, NEON)
		if i == 1 then
			light(dl, Enum.NormalId.Bottom, 1.2, 18)
			dl:AddTag("WestbridgeNightLight")
		end
	end
	for _, a in { 23.5, 32.5 } do
		onFace(en, fw, "LanternArm", Z(a) - 0.08, Z(a) + 0.08, 7.9, 8.1, 0.5, 1.2, BLACK)
		onFace(en, fw, "Lantern", Z(a) - 0.45, Z(a) + 0.45, 6.0, 7.5, 0.7, 1.6, { color = rgb(255, 214, 150), finish = { material = Enum.Material.Neon }, shadow = false, transparency = 0.15 })
		onFace(en, fw, "LanternCap", Z(a) - 0.6, Z(a) + 0.6, 7.5, 7.9, 0.55, 1.75, COPPER)
	end
	-- the hanging sign: the logo on a black bracket, out over the front walk
	local hb = WB.model(en, "HangingSign")
	onFace(hb, fw, "Bracket", Z(18.6) - 0.1, Z(18.6) + 0.1, 12.1, 12.35, 0, 3.8, BLACK)
	rod(hb, "Brace", fp(fw, Z(18.6), 10.6, 0.05), fp(fw, Z(18.6), 12.1, 2.2), 0.12, BLACK)
	for _, d in { 1.6, 3.2 } do onFace(hb, fw, "Hanger", Z(18.6) - 0.04, Z(18.6) + 0.04, 11.5, 12.1, d - 0.04, d + 0.04, BLACK) end
	logo(hb, fp(fw, Z(18.6), 9.5, 2.4), V(0, 0, 1), 2.0, true)
	-- the terrace doors on Commerce Way: four glazed leaves (walk-through) under a wine awning
	local fd = WB.model(m, "TerraceDoors")
	local fn = FACES.FN
	onFace(fd, fn, "DoorGlass", X(FRENCH[1]), X(FRENCH[2]), FLOOR, FRENCH[3], -0.55, -0.45, LEAF)
	local leafFrame = { color = BLACK.color, finish = BLACK.finish, collide = false }
	for _, s in { { 8, 8.25, FLOOR, 10.8 }, { 15.75, 16, FLOOR, 10.8 }, { 8, 16, 10.55, 10.8 }, { 8, 16, FLOOR, 1.4 }, { 8, 16, 8.6, 8.75 } } do
		onFace(fd, fn, "Frame", X(s[1]), X(s[2]), s[3], s[4], -0.62, -0.38, leafFrame)
	end
	for _, u in { 10, 12, 14 } do onFace(fd, fn, "Bar", X(u) - 0.08, X(u) + 0.08, FLOOR, 10.8, -0.6, -0.4, leafFrame) end
	for _, u in { 7.2, 16 } do onFace(fd, fn, "Surround", X(u), X(u + 0.8), FLOOR, 11.0, 0, 0.25, IVORYD) end
	local aw = WB.model(fd, "Awning")
	local a0, a1 = fp(fn, X(7), 12.5, 0), fp(fn, X(7), 11.4, 2.8)
	local len = (a1 - a0).Magnitude
	Build.part(aw, "Awning", V(10.2, 0.12, len), CFrame.lookAt((a0 + a1) / 2 + V(5.1, 0, 0), a1 + V(5.1, 0, 0)), WINEF)
	onFace(aw, fn, "Valance", X(7), X(17.2), 10.6, 11.45, 2.75, 2.85, WINEF)
	-- the staff door on the south side: a charcoal door (walk-through), a copper hood, a wall light
	local sd = WB.model(m, "StaffDoor")
	local ks = FACES.KS
	onFace(sd, ks, "Door", X(STAFF[1]), X(STAFF[2]), FLOOR, STAFF[3], -0.6, -0.4, { color = CHARP.color, finish = Build.Finish.Metal, collide = false })
	-- (Level 12, 2026-12-24) the inside cleaning job's way in, agreed with Gameplay: the staff entrance,
	-- facing out south onto the staff path, into the staff room and on to the kitchen (the WorkEntrance
	-- tag the route guide leads to; nothing visible)
	WB.workEntrance(sd, V(X((STAFF[1] + STAFF[2]) / 2), FLOOR, B.z1 - 0.5), V(0, 0, 1), "The Copper Spoon", "staff entrance")
	onFace(sd, ks, "Handle", X(STAFF[2]) - 0.6, X(STAFF[2]) - 0.45, 4.2, 5.6, -0.4, -0.25, { color = STAIN.color, finish = STAIN.finish, collide = false })
	onFace(sd, ks, "DoorHood", X(STAFF[1]) - 1, X(STAFF[2]) + 1, 10.2, 10.5, 0, 2.0, COPPER)
	plate(sd, ks, "Sign", X(STAFF[1]), X(STAFF[2]), 9.25, 9.95, "STAFF ENTRANCE", SANS, WHITE_TEXT, COPPERP)
	local sl = onFace(sd, ks, "WallLight", X(STAFF[2]) + 1.4, X(STAFF[2]) + 2.2, 9.2, 9.9, 0, 0.5, NEON)
	light(sl, nil, 0.8, 14)
	sl:AddTag("WestbridgeNightLight")
	-- the name: copper letters on the kitchen hall (seen from Commerce Way), the roundel on its corner
	local sg = WB.model(m, "Signs")
	local kn = FACES.KN
	plate(sg, kn, "Wordmark", X(28), X(64), 15.4, 18.6, "THE COPPER SPOON", SERIF, COPPER_TEXT, GHOST, 0.06)
	plate(sg, kn, "Wordmark", X(38.5), X(53.5), 13.9, 15.2, "C A T E R I N G   C O .", SERIF, rgb(214, 150, 92), GHOST, 0.06)
	logo(sg, fp(kn, X(74), 10.5, 0), V(0, 0, -1), 3.4, false)
	return m
end

----------------------------------------------------------------------------------------------------
-- Service: the east side, the van court
----------------------------------------------------------------------------------------------------
function CS.service()
	local m = section("Service")
	local ke = FACES.KE
	-- the service doors: up, strip curtains in the opening, the roll-up drum inside, a steel head and a
	-- label outside, a ramp down to the apron
	for i, d in EDOORS do
		local dm = WB.model(m, "Door" .. i, { Door = d[4] })
		local z0, z1, h = Z(d[1]), Z(d[2]), d[3]
		local n = math.max(3, math.floor((z1 - z0) / 1.5 + 0.5))
		for k = 0, n - 1 do
			local s0 = z0 + k * (z1 - z0) / n
			WB.rect(dm, "Strip", B.x1 - 1.75, s0 + 0.03, B.x1 - 1.65, s0 + (z1 - z0) / n - 0.03, FLOOR + 0.3, h, STRIP)
		end
		WB.rect(dm, "Drum", B.x1 - 2.6, z0 - 0.3, B.x1 - 1.2, z1 + 0.3, h + 0.1, h + 1.4, { color = rgb(170, 174, 178), finish = Build.Finish.Metal })
		onFace(dm, ke, "Head", z0 - 0.3, z1 + 0.3, h, h + 0.45, 0, 0.22, BLACK)
		if i < 4 then plate(dm, ke, "Label", z0 + 0.4, z1 - 0.4, h + 0.7, h + 1.6, d[4], SANS, WHITE_TEXT, COPPERP) end
		Build.part(dm, "Ramp", V(z1 - z0, FLOOR - APRON_Y, 2.4), CFrame.new(B.x1 + 1.2, (APRON_Y + FLOOR) / 2, (z0 + z1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	end
	-- the receiving canopy (supplier trucks back up under it), bollards either side
	local rc = WB.model(m, "ReceivingCanopy")
	local r0, r1 = Z(39.2), Z(52.8)
	local cv = onFace(rc, ke, "Canopy", r0, r1, 14.0, 15.3, 0, 5.0, { color = CHARP.color, finish = Build.Finish.Metal })
	text(cv, Enum.NormalId.Right, "RECEIVING · DELIVERIES", SANS, WHITE_TEXT, 40)
	onFace(rc, ke, "CanopyEdge", r0, r1, 15.3, 15.6, 0, 5.05, COPPER)
	for _, z in { r0 + 0.3, r1 - 0.3 } do rod(rc, "TieRod", fp(ke, z, 18.6, 0.1), fp(ke, z, 15.3, 4.7), 0.16, BLACK) end
	local rl = onFace(rc, ke, "CanopyLight", Z(45.2), Z(46.8), 13.92, 14.0, 2.0, 3.0, NEON)
	light(rl, Enum.NormalId.Bottom, 1.2, 20)
	rl:AddTag("WestbridgeNightLight")
	for _, z in { Z(40) - 1.0, Z(52) + 1.0 } do K.bollard(rc, B.x1 + 0.8, z, APRON_Y) end
	-- the delivery bay: lines on the apron and the word, for trucks backing up to receiving
	local db = WB.model(m, "DeliveryBay")
	for _, z in { Z(40), Z(52) } do WB.rect(db, "BayLine", B.x1 + 2.6, z - 0.15, -425, z + 0.15, APRON_Y, APRON_Y + 0.02, L.yellow) end
	local dw = WB.rect(db, "Word", -431, Z(43), -427, Z(49), APRON_Y, APRON_Y + 0.02, GHOST)
	dw.CanQuery = false
	text(dw, Enum.NormalId.Top, "DELIVERIES", SANS, rgb(214, 176, 62), 30)
	-- the van court: a walnut-slat ceiling and a membrane roof on black-steel posts (at the stall
	-- lines), a copper fascia with the name; three stalls, two lights
	local vc = WB.model(m, "VanCourt")
	WB.rect(vc, "Ceiling", COURT.x0, COURT.z0, COURT.x1, COURT.z1, COURT.roof - 0.4, COURT.roof, BOARDS)
	WB.rect(vc, "Roof", COURT.x0, COURT.z0, COURT.x1, COURT.z1, COURT.roof, COURT.roof + 0.6, MEMBRANE)
	local fe = WB.rect(vc, "Fascia", COURT.x1 - 0.4, COURT.z0 - 0.5, COURT.x1 + 0.1, COURT.z1 + 0.5, COURT.roof - 0.4, 14.6, COPPER)
	text(fe, Enum.NormalId.Right, "THE COPPER SPOON  ·  CATERING VANS", SERIF, WHITE_TEXT, 30)
	local fnn = WB.rect(vc, "Fascia", COURT.x0 - 0.5, COURT.z0 - 0.5, COURT.x1 - 0.4, COURT.z0, COURT.roof - 0.4, 14.6, COPPER)
	text(fnn, Enum.NormalId.Front, "CATERING VANS", SERIF, WHITE_TEXT, 30)
	WB.rect(vc, "Fascia", COURT.x0, COURT.z1, COURT.x1 - 0.4, COURT.z1 + 0.5, COURT.roof - 0.4, 14.6, COPPER)
	WB.rect(vc, "Fascia", COURT.x0 - 0.5, COURT.z0, COURT.x0, B.z0, COURT.roof - 0.4, 14.6, COPPER)
	for _, z in { -739.6, -726, -712, -696.4 } do WB.rect(vc, "Post", COURT.x1 - 0.65, z - 0.25, COURT.x1 - 0.15, z + 0.25, APRON_Y, COURT.roof - 0.4, BLACK) end
	WB.rect(vc, "Post", COURT.x0 + 0.05, -739.85, COURT.x0 + 0.55, -739.35, APRON_Y, COURT.roof - 0.4, BLACK)
	for i, z in { -726, -712 } do
		local cl = WB.rect(vc, "Downlight", -442, z - 0.8, -440, z + 0.8, COURT.roof - 0.48, COURT.roof - 0.4, NEON)
		light(cl, Enum.NormalId.Bottom, 1.2, 22)
		cl:AddTag("WestbridgeNightLight")
		cl:SetAttribute("Light", i)
	end
	for _, z in { -740, -726, -712, -698 } do WB.rect(vc, "StallLine", B.x1 + 0.6, z - 0.15, COURT.x1 - 1.0, z + 0.15, APRON_Y, APRON_Y + 0.02, L.paint) end
	for i, z in VANS do
		local w = WB.rect(vc, "VanNumber", -435.4, z - 2.4, -432.2, z + 2.4, APRON_Y, APRON_Y + 0.02, GHOST)
		w.CanQuery = false
		text(w, Enum.NormalId.Top, "VAN " .. i, SANS, rgb(236, 236, 232), 30)
		local bay = WB.rect(vc, "VanBay", B.x1 + 0.6, z - 6.8, COURT.x1 - 0.8, z + 6.8, APRON_Y, APRON_Y + 8, GHOST)
		bay.CanQuery = false
		station(bay, "VanBay", i, "VanCourt", { LoadsFrom = i == 1 and "Dispatch" or (i == 2 and "Dispatch" or "Equipment") })
	end
	-- a catering van in stall 1, backed up to the building (the game's van, anchored, its livery added)
	local src = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	src = src and src:FindFirstChild("Van")
	if src then
		local van = src:Clone()
		for _, d in van:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanTouch = false
			elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") then
				d:Destroy()
			end
		end
		-- (2026-12-25, T&L) the game's van has its pivot where the wheels meet the ground: set down on the
		-- apron, not 0.5 over it (it floated); the livery's and the collider's heights came down with it
		local c = V(-441.0, APRON_Y, VANS[1])
		van:PivotTo(CFrame.lookAt(c, c + V(1, 0, 0))) -- its front (the cab) east, toward the road
		van.Name = "CateringVan"
		van:SetAttribute("Livery", "The Copper Spoon")
		van:SetAttribute("Operational", false)
		van.Parent = vc
		-- (12.3 review) the livery, the same on both sides, measured from the van's own body so it sits on
		-- it (the game's van: its parts take no queries, so they are switched on just for this):
		--   the wine stripe along the lower body, one straight band an even 0.5 deep from the rear corner
		--   to the front corner, just above the wheel arches: it stands on the body where the side is flat
		--   and is let into the gentle shoulders over the wheels (0.14 proud), so it never floats or steps;
		--   on the cargo panel (between the rear corner and the cab door at x -438.6, under the roof) the
		--   brand mark, the copper spoon in its ring, and THE COPPER SPOON in AccanthisADFStd, CATERING
		--   CO. smaller underneath, centred as one group. The mark leads, so it is at the rear on one
		--   side and the front on the other, and the name reads left to right on both.
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { van }
		local blind = {}
		for _, d in van:GetDescendants() do
			if d:IsA("BasePart") and not d.CanQuery then
				d.CanQuery = true
				table.insert(blind, d)
			end
		end
		local function side(s, x, y) -- the side's z at (x, y), nil off the body
			local hit = workspace:Raycast(V(x, y, VANS[1] + s * 8), V(0, 0, -s * 8), params)
			return hit and hit.Position.Z
		end
		local function outer(s, a, b) return (a and b) and (s > 0 and math.max(a, b) or math.min(a, b)) or a or b end
		local ST = { x0 = -449.9, x1 = -433.4, y0 = 3.65, y1 = 4.15 } -- the stripe
		local CP = { x0 = -449.7, x1 = -439.0, y0 = 4.65, y1 = 7.0 } -- the cargo panel (flat; the roof is at 7.4)
		local LTEXT = rgb(150, 86, 34) -- deep copper, for contrast on white
		for _, s in { -1, 1 } do
			-- the stripe: the side sampled every 0.25 along both its edges; one band from just inside the
			-- side's innermost point to 0.03 beyond its outermost
			local zo, zi
			for k = 0, math.floor((ST.x1 - ST.x0) / 0.25) do
				local x = ST.x0 + k * 0.25
				for _, y in { ST.y0, ST.y1 } do
					local z = side(s, x, y)
					if z then
						zo = zo and outer(s, zo, z) or z
						zi = zi and (s > 0 and math.min(zi, z) or math.max(zi, z)) or z
					end
				end
			end
			if zo and zi then
				local front, back = zo + s * 0.03, zi - s * 0.01
				WB.rect(vc, "Stripe", ST.x0, math.min(front, back), ST.x1, math.max(front, back), ST.y0, ST.y1, deco(WINE.color))
			end
			-- the cargo panel's plane: through its outermost points, so nothing sinks into the body
			local zb, zt
			for x = CP.x0 + 0.5, CP.x1 - 0.5, 0.5 do
				zb, zt = outer(s, zb, side(s, x, CP.y0)), outer(s, zt, side(s, x, CP.y1))
			end
			if zb and zt then
				local pb, pt = V(0, CP.y0, zb), V(0, CP.y1, zt)
				local up = (pt - pb).Unit
				local out = V(0, -up.Z, up.Y) * s
				local bulge = 0 -- how far the side stands out of that line anywhere between
				for x = CP.x0 + 0.5, CP.x1 - 0.5, 1 do
					for y = CP.y0 + 0.2, CP.y1 - 0.2, 0.3 do
						local z = side(s, x, y)
						if z then
							local t = (y - CP.y0) / (CP.y1 - CP.y0)
							bulge = math.max(bulge, (z - (zb + (zt - zb) * t)) * s)
						end
					end
				end
				local function on(x, y, d) -- a point on the panel at (x, height y), d out from it
					local t = (y - CP.y0) / (CP.y1 - CP.y0)
					return V(x, y, zb + (zt - zb) * t) + out * (bulge + d)
				end
				-- the mark's radius, the gap; the name fills the rest (in this font THE COPPER SPOON sets 7.83
				-- times as wide as its size, so 8.2 wide makes letters 1.05 tall, 40% up on the old livery)
				local R0, GAP = 0.95, 0.3
				local TW = (CP.x1 - CP.x0) - 0.3 - 2 * R0 - GAP
				local cx = (CP.x0 + CP.x1) / 2
				local w = 2 * R0 + GAP + TW
				local markX = cx - s * (w / 2 - R0)
				local nameX = cx + s * (w / 2 - TW / 2)
				local yMid = (CP.y0 + CP.y1) / 2
				-- the mark: copper ring, charcoal disc, the copper spoon at a slant
				local lm = WB.model(vc, "Logo")
				local base = CFrame.fromMatrix(on(markX, yMid, 0.02), out, up)
				local LOOK = { color = COPPER.color, finish = COPPER.finish, shape = CYL, collide = false, shadow = false }
				Build.part(lm, "Ring", V(0.03, R0 * 2, R0 * 2), base, LOOK)
				Build.part(lm, "Disc", V(0.03, R0 * 1.8, R0 * 1.8), base * CFrame.new(0.015, 0, 0), { color = CHARP.color, shape = CYL, collide = false, shadow = false })
				local face = base * CFrame.new(0.035, 0, 0) * CFrame.Angles(math.rad(40), 0, 0) -- as the brand mark, on both sides
				Build.part(lm, "SpoonBowl", V(0.03, R0 * 0.5, R0 * 0.5), face * CFrame.new(0, R0 * 0.3, 0), LOOK)
				Build.part(lm, "SpoonHandle", V(0.03, R0 * 0.85, R0 * 0.12), face * CFrame.new(0, -R0 * 0.3, 0), { color = COPPER.color, finish = COPPER.finish, collide = false, shadow = false })
				for _, d in lm:GetDescendants() do if d:IsA("BasePart") then d.CanQuery = false end end
				-- the name, and CATERING CO. under it
				local function line(name, y0, y1, str, color)
					local mid = on(nameX, (y0 + y1) / 2, 0.04)
					local lp = Build.part(vc, name, V(TW, (y1 - y0) / up.Y, 0.03), CFrame.fromMatrix(mid, V(1, 0, 0), up), GHOST)
					lp.CanQuery = false
					local gui = text(lp, s > 0 and Enum.NormalId.Back or Enum.NormalId.Front, str, SERIF, color, 60)
					local lab = gui:FindFirstChildOfClass("TextLabel")
					lab.Size = UDim2.fromScale(1, 1) -- the full panel: the name as large as the panel allows
					lab.Position = UDim2.fromScale(0, 0)
					return lp
				end
				local top = yMid + 0.82
				line("Lettering", top - 1.12, top, "THE COPPER SPOON", LTEXT)
				line("LetteringSub", top - 1.64, top - 1.19, "C A T E R I N G   C O .", WINE_TEXT)
			end
		end
		for _, d in blind do d.CanQuery = false end
		-- players walk round the parked van, not through it (an invisible box round its body)
		local _, bs = van:GetBoundingBox()
		WB.rect(vc, "VanCollider", c.X - bs.Z / 2 + 0.3, VANS[1] - bs.X / 2 + 0.65, c.X + bs.Z / 2 - 0.3, VANS[1] + bs.X / 2 - 0.65, APRON_Y + 0.2, APRON_Y + bs.Y - 0.8, { transparency = 1, collide = true, shadow = false })
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Inside: shared pieces
----------------------------------------------------------------------------------------------------

-- An inside wall 0.3 thick along u (at v) or along v (at u), from y0 to y1, with doors { a0, a1, top }.
local function wallU(parent, v, u0, u1, y0, y1, doors, look)
	local holes = {}
	for _, d in doors or {} do table.insert(holes, { X(d[1]), X(d[2]), y0, d[3] or y0 + 8.4 }) end
	wall(parent, "Wall", true, X(u0), X(u1), Z(v) - 0.15, Z(v) + 0.15, y0, y1, holes, look)
end
local function wallV(parent, u, v0, v1, y0, y1, doors, look)
	local holes = {}
	for _, d in doors or {} do table.insert(holes, { Z(d[1]), Z(d[2]), y0, d[3] or y0 + 8.4 }) end
	wall(parent, "Wall", false, Z(v0), Z(v1), X(u) - 0.15, X(u) + 0.15, y0, y1, holes, look)
end

-- A place setting on a table top (y) at (u, v) for a guest facing `dir` (toward the table's middle):
-- the approved setting (12.3 final corrections, approved 2026-12-16), now shared by every Westbridge
-- restaurant, hospitality business and event venue (Hospitality.luau): a gold charger, a porcelain
-- plate, the folded napkin, the generated fork, knife and dessert spoon, the water goblet and the
-- champagne flute above and to the right of the plate; `dish`, a plated tasting dish in the well.
local function setting(parent, u, v, y, dir, napkin, dish)
	return Hospitality.placeSetting(parent, P(u, y, v), y, dir, { charger = GOLD, china = CHINA, napkin = napkin, dish = dish })
end

-- A steel worktable (top at FLOOR + 3) from (u0, v0) to (u1, v1): the top, an undershelf, end legs.
local function worktable(parent, name, u0, v0, u1, v1, top)
	local m = WB.model(parent, name)
	R(m, "Top", u0, v0, u1, v1, FLOOR + 2.85, FLOOR + 3.0, top or STAIN)
	R(m, "Shelf", u0 + 0.15, v0 + 0.15, u1 - 0.15, v1 - 0.15, FLOOR + 0.55, FLOOR + 0.7, STAIND)
	if u1 - u0 > v1 - v0 then
		for _, u in { u0 + 0.15, u1 - 0.35 } do R(m, "Legs", u, v0 + 0.15, u + 0.2, v1 - 0.15, FLOOR, FLOOR + 2.85, STAIND) end
	else
		for _, v in { v0 + 0.15, v1 - 0.35 } do R(m, "Legs", u0 + 0.15, v, u1 - 0.15, v + 0.2, FLOOR, FLOOR + 2.85, STAIND) end
	end
	return m
end

-- Shelving from (u0, v0) to (u1, v1): end panels, three shelves; `goods` a list of looks for a row
-- of stock on each shelf (or nil).
local function shelving(parent, u0, v0, u1, v1, look, goods, top)
	local m = WB.model(parent, "Shelving")
	top = top or FLOOR + 6.6
	if u1 - u0 > v1 - v0 then
		for _, u in { u0, u1 - 0.15 } do R(m, "End", u, v0, u + 0.15, v1, FLOOR, top, look) end
	else
		for _, v in { v0, v1 - 0.15 } do R(m, "End", u0, v, u1, v + 0.15, FLOOR, top, look) end
	end
	for k, y in { FLOOR + 0.5, FLOOR + 2.6, FLOOR + 4.7 } do
		R(m, "Shelf", u0, v0, u1, v1, y - 0.1, y, look)
		if goods and goods[k] then
			local inset = 0.25
			R(m, "Stock", u0 + inset, v0 + inset, u1 - inset, v1 - inset, y, y + goods[k].h, goods[k].look)
		end
	end
	return m
end

-- (Gameplay's find, 2026-12-31: the dry store's stock read as knitted cloth, one row as a plain red bar)
-- The dry store's stock as real goods with gaps between them: Harvest Foods cartons (the wholesaler
-- on Commerce Way; their printed faces are the pictures of MaterialService's GL_KF* carton finishes,
-- here as decals on the faces the aisles see), plain cartons, catering tins and jars (GrindLineAssets'
-- grocery rows, larger) and paper sacks. All inside the old stock's outline: the fronts stay 0.25
-- inside each shelf's aisle edge, so nothing comes further into the ways between the shelves.
local HARVEST = {
	flour = "rbxassetid://74802377782569",
	rice = "rbxassetid://120919152662655",
	pasta = "rbxassetid://104338692908899",
	oil = "rbxassetid://72087456487836",
	tomatoes = "rbxassetid://102423953543427",
}
local CARTON = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local CARTON2 = { color = rgb(170, 132, 92), finish = { material = Enum.Material.Cardboard } }
local SACKS = {
	{ color = rgb(236, 228, 208), finish = { material = Enum.Material.Cardboard } }, -- paper
	{ color = rgb(244, 241, 234), finish = { material = Enum.Material.Cardboard } }, -- white paper
	{ color = rgb(206, 178, 138), finish = { material = Enum.Material.Cardboard } }, -- kraft paper
}
local SACK_WORDS = { "FLOUR  ·  25 LB", "SUGAR  ·  25 LB", "BREAD FLOUR  ·  25 LB" }
local SACK_INK = rgb(28, 44, 88) -- Harvest Foods' navy
local DUNNAGE = { color = rgb(70, 74, 78), finish = { material = Enum.Material.Plastic } }
-- the shelvings (u0, v0, u1, v1) and the aisle side each is seen from: +1 east, -1 west, 0 both. Two,
-- on the walls: the middle one (u 39.4..40.8, v 39..50.6) came out (Julie, 2026-12-31: "take out the
-- middle shelf in copper spoons dry storage"), leaving one way about 8.8 wide.
local DRY = { { 34.3, 38.5, 35.6, 52.6, 1 }, { 44.4, 38.5, 45.7, 52.6, -1 } }
-- (QA, 2026-12-31: with gaps between the goods, a player walking into a shelving climbed it like a
-- ladder, onto the walk-in's ceiling and over the kitchen's walls) each shelving stands in an
-- invisible guard over its own footprint, flush with its boards' fronts and up to the roof deck:
-- smooth, nothing to climb or stand on, and the way between the two as wide as before. The goods on
-- the boards don't collide (the tins and jars never did).
local CLIMB_GUARD = { transparency = 1, collide = true, shadow = false }
local function loose(look)
	return { color = look.color, finish = look.finish, collide = false }
end
-- what stands on each board, bottom to top, from the north (door) end, 0.15 apart:
-- { "c", kind, n } printed carton(s) n high; { "p", 1|2, n } a plain carton(s); { "t", n } a row of
-- tins (n layers); { "j" } a row of jars; { "s", n } paper sacks n high
local DRY_STOCK = {
	{ -- the west wall's shelving
		{ { "s", 3 }, { "s", 2 }, { "c", "flour", 2 }, { "c", "flour", 1 }, { "s", 3 }, { "c", "rice", 2 }, { "c", "rice", 2 }, { "s", 2 } },
		{ { "t", 2 }, { "t", 1 }, { "t", 2 }, { "c", "tomatoes", 2 }, { "j" }, { "j" }, { "c", "oil", 1 }, { "t", 1 }, { "t", 2 }, { "p", 2, 1 } },
		{ { "c", "pasta", 2 }, { "p", 1, 1 }, { "c", "flour", 1 }, { "c", "rice", 2 }, { "p", 2, 2 }, { "c", "oil", 2 }, { "c", "pasta", 1 }, { "p", 1, 1 }, { "c", "tomatoes", 1 } },
	},
	{ -- the east wall's shelving
		{ { "c", "oil", 2 }, { "c", "oil", 2 }, { "s", 3 }, { "s", 3 }, { "c", "tomatoes", 2 }, { "c", "tomatoes", 1 }, { "s", 2 }, { "p", 1, 2 } },
		{ { "j" }, { "j" }, { "t", 2 }, { "t", 2 }, { "t", 1 }, { "c", "rice", 2 }, { "c", "pasta", 2 }, { "t", 1 }, { "t", 1 }, { "j" } },
		{ { "p", 2, 1 }, { "c", "flour", 2 }, { "c", "flour", 1 }, { "p", 1, 2 }, { "c", "pasta", 1 }, { "c", "pasta", 2 }, { "c", "rice", 1 }, { "p", 2, 1 }, { "c", "oil", 1 } },
	},
}

-- A paper sack lying flat, its footprint u0..u1 x v0..v1 on y: a firm body under a soft, slightly
-- rounded top, its contents printed on the faces `faces` sees. With `soft` it doesn't collide (a
-- ClimbGuard stands round it).
local function sack(parent, u0, v0, u1, v1, y, q, faces, soft)
	local look = SACKS[q]
	local body = R(parent, "Sack", u0 + 0.03, v0 + 0.03, u1 - 0.03, v1 - 0.03, y, y + 0.28, soft and loose(look) or look)
	for _, f in faces do
		text(body, f, SACK_WORDS[q], SANS, SACK_INK, 120)
	end
	local top = R(parent, "SackTop", u0, v0, u1, v1, y + 0.19, y + 0.37, { color = look.color, finish = look.finish, collide = false, shadow = false })
	top.CanQuery = false
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = top
	return y + 0.37
end

-- One shelving's stock (DRY[i], DRY_STOCK[i]) in the model `parent`.
local function dryStock(parent, i)
	local s, plan = DRY[i], DRY_STOCK[i]
	local u0, v0, u1, v1, side = s[1], s[2], s[3], s[4], s[5]
	-- the band the goods stand in: 0.25 inside each aisle edge, 0.1 off a wall
	local a0, a1 = u0 + (side == 1 and 0.1 or 0.25), u1 - (side == -1 and 0.1 or 0.25)
	local faces = side == 1 and { Enum.NormalId.Right } or side == -1 and { Enum.NormalId.Left } or { Enum.NormalId.Right, Enum.NormalId.Left }
	local facing = V(side == -1 and -1 or 1, 0, 0)
	for k, y in { FLOOR + 0.5, FLOOR + 2.6, FLOOR + 4.7 } do
		local v = v0 + 0.25
		for j, it in plan[k] do
			local kind = it[1]
			local len = kind == "s" and 1.7 or kind == "t" and 1.12 or kind == "j" and 0.99 or kind == "c" and 1.15 or (it[2] == 1 and 1.3 or 1.0)
			local c0, c1 = v, v + len
			if kind == "c" or kind == "p" then
				local h = kind == "c" and 0.95 or (it[2] == 1 and 0.75 or 0.9)
				local d = math.min(a1 - a0, kind == "c" and 1.0 or 0.9)
				local b0, b1 = side == -1 and a0 or a1 - d, side == -1 and a0 + d or a1
				if side == 0 then b0, b1 = a0, a1 end
				for n = 1, it[3] do
					local off = (n % 2 == 0) and ((j % 2 == 0) and 0.04 or -0.04) or 0
					local ct = R(parent, kind == "c" and "Carton" or "PlainCarton", b0, c0 + off, b1, c1 + off, y + (n - 1) * h, y + n * h, loose((kind == "p" and n % 2 == 0) and CARTON2 or CARTON))
					if kind == "c" then
						for _, f in faces do
							local dc = Instance.new("Decal")
							dc.Face = f
							dc.Texture = HARVEST[it[2]]
							dc.Parent = ct
						end
					end
				end
			elseif kind == "s" then
				local d = math.min(a1 - a0, 0.95)
				local b0 = side == -1 and a0 or (side == 1 and a1 - d or (a0 + a1 - d) / 2)
				local top = y
				for n = 1, it[2] do
					local off = (n % 2 == 0) and 0.05 or 0
					top = sack(parent, b0, c0 + off, b0 + d, c1 + off - 0.05, top, (i + j) % 3 + 1, faces, true)
				end
			else
				local at = P(side == 0 and (a0 + a1) / 2 or (side == 1 and a1 - 0.47 or a0 + 0.47), y, (c0 + c1) / 2)
				local layers = kind == "t" and it[2] or 1
				for _ = 1, layers do
					local m = prop(parent, kind == "t" and "GroceryTinRow" or "GroceryJarRow", at, facing, kind == "t" and 2 or 1.6, "tiny")
					if m then
						local _, sz = m:GetBoundingBox()
						at += V(0, sz.Y, 0)
					end
				end
			end
			v = c1 + 0.15
		end
		if v - 0.15 > v1 - 0.25 then warn(string.format("[CopperSpoon] dry store shelving %d, board %d: stock runs %.2f past its end", i, k, v - 0.15 - (v1 - 0.25))) end
	end
end

-- The dry store's floor stock: paper sacks three high on a low dunnage stand (where the one block of
-- sacks stood: u 36.2..38.8, v 50.4..52.6). (QA, 2026-12-31) The gaps between the sacks made a short
-- ladder: the sacks don't collide and one smooth invisible ClimbGuard stands round the stack, as high
-- as its top (players can still jump onto it, as onto the old block).
local SACK_STACK = { 36.25, 50.45, 38.75, 52.55, FLOOR + 0.2 + 3 * 0.37 }
local function drySacks(parent)
	local m = WB.model(parent, "FlourSacks")
	R(m, "Dunnage", 36.25, 50.45, 38.75, 52.55, FLOOR, FLOOR + 0.2, DUNNAGE)
	local y = FLOOR + 0.2
	for n = 1, 3 do
		local off = (n == 2) and 0.06 or 0
		local top
		for _, u in { { 36.3, 37.5 }, { 37.55, 38.7 } } do
			top = sack(m, u[1], 50.5 + off, u[2], 52.5 - 0.06 + off, y, 1, { Enum.NormalId.Front }, true)
		end
		y = top
	end
	local s = SACK_STACK
	R(m, "ClimbGuard", s[1], s[2], s[3], s[4], FLOOR, s[5], CLIMB_GUARD)
	return m
end

-- A hand-wash basin on a wall (its back on the wall), with a tap.
local function handWash(parent, u0, v0, u1, v1, n, area)
	local m = station(WB.model(parent, "HandWash"), "HandWash", n, area)
	R(m, "Basin", u0, v0, u1, v1, FLOOR + 2.2, FLOOR + 3.0, STAIN)
	R(m, "Pedestal", (u0 + u1) / 2 - 0.25, (v0 + v1) / 2 - 0.25, (u0 + u1) / 2 + 0.25, (v0 + v1) / 2 + 0.25, FLOOR, FLOOR + 2.2, STAIND)
	R(m, "Tap", (u0 + u1) / 2 - 0.08, (v0 + v1) / 2 - 0.08, (u0 + u1) / 2 + 0.08, (v0 + v1) / 2 + 0.08, FLOOR + 3.0, FLOOR + 3.7, SILVER)
	return m
end

-- A ceiling pendant: a black bar with a glowing diffuser hung from `top`; `lit` carries the room's light.
local function pendant(parent, u, v, y, top, alongU, lit, range)
	local m = WB.model(parent, "Pendant")
	local hu, hv = alongU and 2.2 or 0.3, alongU and 0.3 or 2.2
	R(m, "Body", u - hu, v - hv, u + hu, v + hv, y, y + 0.35, BLACK)
	local d = R(m, "Diffuser", u - hu + 0.1, v - hv + 0.1, u + hu - 0.1, v + hv - 0.1, y - 0.05, y, NEON)
	for _, s in { -1, 1 } do
		local cu, cv = u + (alongU and s * 1.6 or 0), v + (alongU and 0 or s * 1.6)
		R(m, "Hanger", cu - 0.03, cv - 0.03, cu + 0.03, cv + 0.03, y + 0.35, top, BLACK)
	end
	if lit then light(d, nil, 1.1, range or 24, rgb(255, 244, 228)) end
	return m
end

-- An office desk at (u, v) on floor y, the user facing `facing` (the monitor that way).
local function desk(parent, u, v, facing, y, seat)
	local m = WB.model(parent, "Desk")
	local c = P(u, y, v)
	local f = CFrame.lookAt(c, c + facing)
	box(m, "Top", f, V(-2.4, 2.5, -1.2), V(2.4, 2.7, 1.2), WALNUT)
	for _, x in { -2.25, 2.25 } do box(m, "Side", f, V(x - 0.1, 0, -1.1), V(x + 0.1, 2.5, 1.1), WALNUT) end
	box(m, "Monitor", f, V(-0.9, 3.0, -0.78), V(0.9, 4.2, -0.68), BLACK)
	box(m, "Stand", f, V(-0.12, 2.7, -0.8), V(0.12, 3.0, -0.6), BLACK)
	K.chair(m, c - facing * 2.1, facing, seat or LEATHER, BLACK)
	return m
end

-- A sign plate on an inside wall: (u0, v0)-(u1, v1) its footprint, text on `face`.
local function sign(parent, u0, v0, u1, v1, y0, y1, face, s, look, color, font)
	local p = R(parent, "Sign", u0, v0, u1, v1, y0, y1, look or COPPERP)
	text(p, face, s, font or SANS, color or WHITE_TEXT)
	return p
end

-- a strip curtain across a doorway along u (at v) or v (at u)
local function curtain(parent, alongU, at, a0, a1, top)
	local n = math.max(3, math.floor((a1 - a0) / 1.4 + 0.5))
	for k = 0, n - 1 do
		local s0, s1 = a0 + k * (a1 - a0) / n + 0.03, a0 + (k + 1) * (a1 - a0) / n - 0.03
		if alongU then R(parent, "Strip", s0, at - 0.05, s1, at + 0.05, FLOOR + 0.3, top, STRIP)
		else R(parent, "Strip", at - 0.05, s0, at + 0.05, s1, FLOOR + 0.3, top, STRIP) end
	end
end

local function servicePoint(parent, u0, v0, u1, v1, service, y)
	local p = R(parent, "ServicePoint", u0, v0, u1, v1, y or FLOOR, (y or FLOOR) + 6, GHOST)
	p.CanQuery = false
	p:SetAttribute("PlaceId", "CopperSpoon")
	p:SetAttribute("Service", service)
	return p
end

----------------------------------------------------------------------------------------------------
-- FrontHouse: the guests' rooms on the ground floor
----------------------------------------------------------------------------------------------------
function CS.frontHouse()
	local m = section("FrontHouse")
	local r = Random.new(77)
	-- partitions (warm plaster to the ceiling): the tasting room | lobby (a wide cased opening), the
	-- lobby | studio and WCs, the studio | WCs and cleaning, the WCs | cleaning; walnut door casings
	local wa = WB.model(m, "Walls")
	wallU(wa, 20, 0.5, 23.5, FLOOR, CEIL, { { 9, 15, 9.6 } }, PLASTER)
	wallU(wa, 36, 0.5, 23.5, FLOOR, CEIL, { { 4, 9, 9.2 }, { 12.6, 15.6, 9.2 } }, PLASTER)
	wallV(wa, 12, 36.15, 53, FLOOR, CEIL, {}, PLASTER)
	wallU(wa, 46, 12.15, 23.5, FLOOR, CEIL, {}, PLASTER)
	for _, d in { { 20, 9, 15, 9.6 }, { 36, 4, 9, 9.2 }, { 36, 12.6, 15.6, 9.2 } } do
		R(wa, "Casing", d[2] - 0.3, d[1] - 0.22, d[2], d[1] + 0.22, FLOOR, d[4] + 0.3, WALNUT)
		R(wa, "Casing", d[3], d[1] - 0.22, d[3] + 0.3, d[1] + 0.22, FLOOR, d[4] + 0.3, WALNUT)
		R(wa, "Casing", d[2] - 0.3, d[1] - 0.22, d[3] + 0.3, d[1] + 0.22, d[4], d[4] + 0.3, WALNUT)
	end
	-- the tasting room: a walnut table for ten on gold chairs, a wine runner, place settings and roses,
	-- a crystal chandelier; the buffet (two chafers) under the north window; the lounge by the west
	-- windows; the chalkboard menu; the window into the pastry kitchen
	local ta = WB.model(m, "TastingRoom")
	local tt = station(WB.model(ta, "TastingTable"), "TastingTable", 1, "Tasting")
	local top = FLOOR + 2.5
	R(tt, "Top", 5, 7, 17.6, 11, top - 0.2, top, WALNUT)
	for _, u in { 6.6, 16.0 } do
		R(tt, "Trestle", u - 0.3, 7.8, u + 0.3, 10.2, FLOOR, top - 0.2, WALNUT)
		R(tt, "TrestleFoot", u - 0.35, 7.5, u + 0.35, 10.5, FLOOR, FLOOR + 0.3, WALNUT)
	end
	-- (12.3 review) a smooth wine runner (satin, not the fabric finish); ivory napkins; a plated tasting
	-- dish at every place, four kinds in turn (the menu on the chalkboard); smaller centrepieces
	R(tt, "Runner", 5.3, 8.4, 17.3, 9.6, top, top + 0.02, { color = WINE.color, finish = { material = PLAIN }, reflectance = 0.06, collide = false, shadow = false })
	local DISHES = { "CateringDishChicken", "CateringDishSalad", "CateringDishTart", "CateringDishMacarons" }
	for i = 0, 4 do
		local u = 6.3 + i * 2.5
		prop(tt, "CateringChair", P(u, FLOOR, 5.9), V(0, 0, 1), 1, "soft")
		prop(tt, "CateringChair", P(u, FLOOR, 12.1), V(0, 0, -1), 1, "soft")
		setting(tt, u, 7.75, top, V(0, 0, 1), nil, DISHES[(i * 2) % 4 + 1])
		setting(tt, u, 10.25, top, V(0, 0, -1), nil, DISHES[(i * 2 + 1) % 4 + 1])
	end
	for _, u in { 8.8, 13.8 } do prop(tt, "CateringCenterpiece", P(u, top + 0.02, 9), V(0, 0, 1), 0.68, "tiny") end
	local ch = prop(ta, "CateringChandelier", P(11.3, CEIL - 3.75, 9), V(0, 0, 1), 1.3, "tiny")
	R(ta, "ChandelierRod", 11.25, 8.95, 11.35, 9.05, CEIL - 0.6, CEIL, BLACK)
	local cl = R(ta, "ChandelierLight", 11.1, 8.8, 11.5, 9.2, CEIL - 2.4, CEIL - 2.0, GHOST)
	light(cl, nil, 1.1, 22, rgb(255, 236, 206))
	if ch then ch:SetAttribute("Light", "Tasting") end
	local bu = station(WB.model(ta, "Buffet"), "TastingBuffet", 1, "Tasting")
	R(bu, "Credenza", 17, 1.1, 23.4, 2.9, FLOOR, FLOOR + 2.0, WALNUT)
	R(bu, "CredenzaTop", 16.9, 1.05, 23.5, 3.0, FLOOR + 2.0, FLOOR + 2.15, MARBLE)
	for _, u in { 18.6, 21.6 } do prop(bu, "CateringChafer", P(u, FLOOR + 2.15, 2.05), V(0, 0, 1), 1, "tiny") end
	Scene.place(ta, "Sofa", CFrame.lookAt(P(2.6, FLOOR, 16.8), P(9, FLOOR, 16.8)))
	R(ta, "CoffeeTable", 5.0, 15.2, 7.4, 18.4, FLOOR + 1.2, FLOOR + 1.4, WALNUT)
	R(ta, "CoffeeTableBase", 5.4, 15.6, 7.0, 18.0, FLOOR, FLOOR + 1.2, BLACK)
	prop(ta, "CateringMacarons", P(6.2, FLOOR + 1.4, 16.8), V(1, 0, 0), 0.6, "tiny")
	-- (12.3 review) an ivory upholstered armchair (generated), in place of the royal-blue one
	if not prop(ta, "CateringArmchair", P(9.8, FLOOR, 16.8), V(-1, 0, 0), 0.94, "solid") then
		Scene.place(ta, "Armchair", CFrame.lookAt(P(9.8, FLOOR, 16.8), P(4, FLOOR, 16.8)))
	end
	Scene.place(ta, "HousePlant", CFrame.new(P(22.6, FLOOR, 13.2)), 0.9)
	local cb = R(ta, "Chalkboard", 23.32, 10, 23.5, 15.4, 4.2, 8.8, { color = rgb(40, 44, 42), finish = { material = Enum.Material.Slate } })
	text(cb, Enum.NormalId.Left, "Today's tasting\nlemon tart · rose macarons\nherb chicken · spring salad", SCRIPT, CHALK, 50)
	R(ta, "ChalkFrame", 23.28, 9.85, 23.5, 15.55, 8.8, 9.0, WALNUT)
	-- the window into the pastry kitchen: black-steel frame on the tasting room side
	for _, s in { { 2, 2.2, 3.4, 9.4 }, { 8.8, 9, 3.4, 9.4 }, { 2, 9, 9.2, 9.4 }, { 2, 9, 3.4, 3.6 }, { 5.45, 5.55, 3.4, 9.4 } } do
		R(ta, "PastryWindowFrame", 23.3, s[1], 23.55, s[2], s[3], s[4], BLACK)
	end
	R(ta, "PastryWindow", 23.6, 2, 23.7, 9, 3.4, 9.4, GLASS)
	-- the lobby: the reception desk (walnut, a marble top, the brand on its front), two cake display
	-- cases, a wedding cake on a pedestal, the copper logo on the wall, a copper pendant; the stair
	local lo = WB.model(m, "Lobby")
	local dk = station(WB.model(lo, "ReceptionDesk"), "Reception", 1, "Lobby")
	R(dk, "Desk", 10, 24, 12.5, 32, FLOOR, FLOOR + 3.4, WALNUT)
	R(dk, "DeskTop", 9.85, 23.85, 12.65, 32.15, FLOOR + 3.4, FLOOR + 3.6, MARBLE)
	logo(dk, P(10, FLOOR + 1.9, 28), V(-1, 0, 0), 1.2, false)
	R(dk, "Monitor", 11.6, 26.6, 11.7, 28.4, FLOOR + 3.9, FLOOR + 5.0, BLACK)
	R(dk, "MonitorStand", 11.6, 27.4, 11.9, 27.6, FLOOR + 3.6, FLOOR + 3.9, BLACK)
	K.chair(dk, P(14.0, FLOOR, 28), V(-1, 0, 0), LEATHER, BLACK)
	station(prop(lo, "CateringDisplay", P(2.6, FLOOR, 22.8), V(1, 0, 0), 1.35, "solid"), "CakeDisplay", 1, "Lobby")
	station(prop(lo, "CateringDisplay", P(17.45, FLOOR, 21.6), V(0, 0, 1), 1.35, "solid"), "CakeDisplay", 2, "Lobby")
	R(lo, "Pedestal", 1.4, 32.7, 3.0, 34.3, FLOOR, FLOOR + 2.6, WALNUT)
	prop(lo, "CateringCake", P(2.2, FLOOR + 2.6, 33.5), V(1, 0, 0), 1.0, "tiny")
	R(lo, "BrandPanel", 23.3, 20.6, 23.5, 25.6, 4.6, 10.6, WALNUT)
	logo(lo, P(23.3, 8.6, 23.1), V(-1, 0, 0), 1.6, false)
	local bp = R(lo, "BrandName", 23.25, 20.9, 23.3, 25.3, 5.2, 6.5, GHOST)
	bp.CanQuery = false
	text(bp, Enum.NormalId.Left, "THE COPPER SPOON", SERIF, rgb(222, 160, 98))
	local pd = WB.model(lo, "Pendant")
	R(pd, "Cord", 7.95, 27.95, 8.05, 28.05, CEIL - 2.2, CEIL, BLACK)
	WB.disc(pd, "Shade", P(8, 0, 28), 1.1, CEIL - 2.8, CEIL - 2.2, COPPER)
	local pl = WB.disc(pd, "Glow", P(8, 0, 28), 0.85, CEIL - 2.86, CEIL - 2.8, NEON)
	light(pl, nil, 1.1, 22, rgb(255, 236, 206))
	R(lo, "Doormat", 1.05, 25.7, 3.6, 30.3, FLOOR, FLOOR + 0.04, deco(WINE.color, Enum.Material.Fabric))
	Scene.place(lo, "HousePlant", CFrame.new(P(10.8, FLOOR, 35.0)), 0.8)
	sign(lo, 4, 35.82, 9, 35.85, 9.5, 10.6, Enum.NormalId.Front, "EVENT DESIGN STUDIO", { color = rgb(60, 58, 62) }, rgb(232, 196, 150))
	sign(lo, 12.6, 35.82, 15.6, 35.85, 9.5, 10.6, Enum.NormalId.Front, "RESTROOMS", { color = rgb(60, 58, 62) }, rgb(232, 196, 150))
	-- the stair: a straight oak flight up the party wall, rising south to the upper floor, a glass
	-- balustrade with a copper rail on its open side
	local st = WB.model(lo, "Stair")
	local rise = (UPPER - FLOOR) / 16
	for i = 1, 16 do R(st, "Step", 19.6, 26 + (i - 1) * 0.6, 23.5, 26 + i * 0.6, FLOOR, FLOOR + i * rise, OAKP) end
	local g0, g1 = P(19.45, FLOOR + rise + 1.8, 26.3), P(19.45, UPPER + 1.8, 35.6)
	rod(st, "Balustrade", g0, g1, 0.1, { color = GLASS.color, finish = GLASS.finish, transparency = 0.5 }).Size = V(0.1, 3.0, (g1 - g0).Magnitude)
	rod(st, "Handrail", g0 + V(0, 1.6, 0), g1 + V(0, 1.6, 0), 0.18, COPPER)
	-- the event design studio: a round sample table (blush cloth, gold chairs, settings, roses); the
	-- dessert table (mint cloth) before a rose flower wall under a neon "Let's celebrate!" and a balloon
	-- garland; the linen swatch rail and napkin shelf; the dinnerware rack; a blush accent wall; a
	-- chandelier
	local es = WB.model(m, "EventStudio")
	local stb = station(WB.model(es, "SampleTable"), "SampleTable", 1, "EventStudio")
	local c = P(5.4, 0, 42.4)
	WB.disc(stb, "Cloth", c, 2.25, FLOOR, FLOOR + 2.4, cloth(BLUSH))
	WB.disc(stb, "Top", c, 2.3, FLOOR + 2.4, FLOOR + 2.5, cloth(rgb(252, 248, 244)))
	prop(stb, "CateringCenterpiece", P(5.4, FLOOR + 2.5, 42.4), V(0, 0, 1), 0.42, "tiny") -- (12.3 review) small and delicate
	local napkins = { MINT, LAVENDER, LINENS[4], LINENS[6] }
	for k = 0, 3 do
		local a = math.rad(45 + k * 90)
		local dx, dz = math.cos(a), math.sin(a)
		prop(stb, "CateringChair", P(5.4 + dx * 3.2, FLOOR, 42.4 + dz * 3.2), V(-dx, 0, -dz), 1, "soft")
		-- (final corrections) 1.65 out, not 1.55: the shared setting is 2.4 wide, so on this small round
		-- table each flute stood almost against the next guest's fork; the napkins stay on the cloth
		setting(stb, 5.4 + dx * 1.65, 42.4 + dz * 1.65, FLOOR + 2.5, V(-dx, 0, -dz), napkins[k + 1])
	end
	-- (12.3 review) the cakes are the focus: the wedding cake raised on a tall porcelain pedestal in the
	-- middle; either side, a small celebration cake and the cupcakes on stands of different heights;
	-- the macaron tower at the end. Before an ivory wall with box moulding (the rose wall is gone), the
	-- "Let's celebrate!" sign kept above; the balloons gathered in one corner; a warm spot on the cakes.
	local dt = station(WB.model(es, "DessertTable"), "DessertDisplay", 1, "EventStudio")
	R(dt, "Cloth", 2, 48.8, 10, 51.2, FLOOR, FLOOR + 2.6, cloth(MINT))
	R(dt, "Runner", 2, 49.5, 10, 50.5, FLOOR + 2.6, FLOOR + 2.63, GOLD)
	local tt = FLOOR + 2.63
	local PORCELAIN = deco(rgb(250, 250, 247))
	local function stand(u, v, h, r) -- a pedestal cake stand: foot, column, plate with a gold rim
		local s = WB.model(dt, "CakeStand")
		WB.disc(s, "Foot", P(u, 0, v), r * 0.62, tt, tt + 0.08, PORCELAIN)
		WB.disc(s, "Column", P(u, 0, v), r * 0.2, tt + 0.08, tt + h - 0.1, PORCELAIN)
		WB.disc(s, "Rim", P(u, 0, v), r, tt + h - 0.1, tt + h - 0.06, GOLD)
		WB.disc(s, "Plate", P(u, 0, v), r - 0.04, tt + h - 0.06, tt + h, PORCELAIN)
		return tt + h
	end
	local wcake = prop(dt, "CateringCake", P(6, stand(6, 50, 1.25, 1.12), 50), V(0, 0, -1), 1.0, "tiny")
	if wcake then wcake:SetAttribute("ItemState", "Decorated") end
	local sc = prop(dt, "CateringCakeSmall", P(8.1, stand(8.1, 49.9, 0.7, 0.8), 49.9), V(0, 0, -1), 1.0, "tiny")
	if sc then sc:SetAttribute("ItemState", "Decorated") end
	local cc = prop(dt, "CateringCupcakes", P(3.95, stand(3.95, 49.9, 0.35, 0.95), 49.9), V(0, 0, -1), 0.9, "tiny")
	if cc then cc:SetAttribute("ItemState", "Decorated") end
	prop(dt, "CateringMacarons", P(9.45, tt, 50.2), V(0, 0, -1), 0.8, "tiny")
	prop(dt, "CateringMacarons", P(2.45, tt, 50.2), V(0, 0, -1), 0.65, "tiny")
	-- the ivory wall: a painted face, a skirting, a chair rail, three moulded panels, a cornice
	local bw = station(WB.model(es, "Backdrop"), "Backdrop", 1, "EventStudio")
	-- a warm ivory, set light: the wall faces away from the sun, and the sky's cool light greys it
	local IVORYP = { color = rgb(255, 238, 206), finish = Build.Finish.Plaster }
	local MOULD = { color = rgb(255, 246, 228), finish = Build.Finish.Plaster }
	-- (on the south wall, whose face is at v 53, between the west wall at u 1 and the accent wall)
	R(bw, "Face", 1.0, 52.94, 11.8, 53.0, FLOOR, CEIL, IVORYP)
	R(bw, "Skirting", 1.0, 52.82, 11.8, 52.94, FLOOR, FLOOR + 0.55, MOULD)
	R(bw, "ChairRail", 1.0, 52.84, 11.8, 52.94, FLOOR + 2.85, FLOOR + 3.0, MOULD)
	R(bw, "Cornice", 1.0, 52.76, 11.8, 52.94, CEIL - 0.35, CEIL, MOULD)
	for k = 0, 2 do
		local u0 = 1.375 + k * 3.45
		local u1 = u0 + 3.15
		local y0, y1 = FLOOR + 3.4, FLOOR + 7.0
		R(bw, "Moulding", u0, 52.86, u1, 52.94, y1 - 0.12, y1, MOULD)
		R(bw, "Moulding", u0, 52.86, u1, 52.94, y0, y0 + 0.12, MOULD)
		R(bw, "Moulding", u0, 52.86, u0 + 0.12, 52.94, y0 + 0.12, y1 - 0.12, MOULD)
		R(bw, "Moulding", u1 - 0.12, 52.86, u1, 52.94, y0 + 0.12, y1 - 0.12, MOULD)
	end
	local ne = R(es, "NeonSign", 2.6, 52.86, 9.4, 52.92, 8.4, 10.4, GHOST)
	ne.CanQuery = false
	text(ne, Enum.NormalId.Front, "Let's celebrate!", SCRIPT, rgb(255, 120, 190), 60, 2.2)
	-- the balloons: a pastel bunch in the corner by the accent wall, tied to a small gold weight
	local bb = WB.model(es, "Balloons")
	local weight = P(10.85, FLOOR, 51.75)
	WB.disc(bb, "Weight", weight, 0.2, FLOOR, FLOOR + 0.32, GOLD)
	local BUNCH = { { 0.06, 0.05, 9.3, BLUSH }, { -0.55, 0.25, 8.75, MINT }, { 0.42, 0.3, 8.6, LAVENDER }, { -0.15, -0.5, 8.4, LINENS[4] }, { 0.35, -0.35, 9.0, LINENS[6] }, { -0.5, -0.3, 9.6, LINENS[5] } }
	for _, b in BUNCH do
		local c = P(10.85 + b[1], b[3], 51.75 + b[2])
		Build.part(bb, "Balloon", V(0.85, 0.85, 0.85), CFrame.new(c), { color = b[4], finish = { material = Enum.Material.SmoothPlastic }, reflectance = 0.12, shape = BALL, collide = false, shadow = false })
		-- (final corrections) fine, pale, half see-through strings
		rod(bb, "String", weight + V(0, 0.32, 0), c - V(0, 0.42, 0), 0.007, { color = rgb(236, 236, 236), finish = { material = PLAIN }, transparency = 0.35, collide = false, shadow = false })
	end
	-- a warm spot over the dessert table, so the cakes catch the light
	local spot0 = R(es, "CakeSpot", 5.8, 49.4, 6.2, 49.8, CEIL - 0.3, CEIL - 0.05, { color = rgb(34, 35, 38), finish = Build.Finish.Metal, shadow = false })
	local sl = Instance.new("SpotLight")
	sl.Face = Enum.NormalId.Bottom
	sl.Angle = 70
	sl.Range = 13
	sl.Brightness = 1.4
	sl.Color = rgb(255, 232, 200)
	sl.Shadows = false
	sl.Parent = spot0
	R(es, "AccentWall", 11.8, 44.6, 11.85, 52.9, FLOOR, CEIL, { color = rgb(240, 200, 204), finish = Build.Finish.Plaster })
	local sw = station(WB.model(es, "LinenSwatches"), "LinenSwatches", 1, "EventStudio", { Partner = "Brightwater Linen" })
	R(sw, "Rail", 11.55, 37.1, 11.7, 44.3, 8.6, 8.8, COPPER)
	for k = 0, 7 do
		local v0 = 37.3 + k * 0.86
		R(sw, "Swatch", 11.6, v0, 11.66, v0 + 0.78, 5.0, 8.6, deco(LINENS[k + 1]))
	end
	R(sw, "NapkinShelf", 10.6, 37.2, 11.85, 44.2, 3.4, 3.55, WALNUT)
	for k = 0, 3 do
		local v0 = 37.6 + k * 1.7
		R(sw, "Napkins", 10.8, v0, 11.7, v0 + 1.2, 3.55, 3.55 + r:NextNumber(0.4, 0.7), folded(LINENS[k + 5]))
	end
	local dw = station(WB.model(es, "DinnerwareRack"), "DinnerwareDisplay", 1, "EventStudio")
	R(dw, "Back", 1.0, 44.9, 1.15, 48.1, 3.4, 9.4, WALNUT)
	-- (final corrections) each plate on its own small gold easel stand, smaller and spaced apart, so no
	-- two plates touch (they overlapped before, which showed as odd cut-out shapes)
	local plates = { rgb(250, 250, 248), BLUSH, rgb(212, 172, 92), MINT }
	for k, y in { 3.6, 5.6, 7.6 } do
		R(dw, "Shelf", 1.0, 44.9, 2.0, 48.1, y - 0.12, y, WALNUT)
		for j = 0, 2 do
			local v = 45.5 + j * 1.0
			local col = plates[(k + j) % 4 + 1]
			-- the plate leans back 12 degrees on its stand, its lower edge on the stand's ledge
			local pc = CFrame.new(P(1.5, y + 0.49, v)) * CFrame.Angles(0, 0, 0.21)
			Build.part(dw, "Plate", V(0.05, 0.86, 0.86), pc, { color = col, shape = CYL, collide = false, shadow = false })
			Build.part(dw, "PlateWell", V(0.012, 0.52, 0.52), pc * CFrame.new(0.03, 0, 0), { color = col:Lerp(Color3.new(0, 0, 0), 0.06), shape = CYL, collide = false, shadow = false })
			R(dw, "StandBase", 1.3, v - 0.28, 1.75, v + 0.28, y, y + 0.03, GOLD)
			R(dw, "StandLip", 1.66, v - 0.22, 1.72, v + 0.22, y + 0.03, y + 0.1, GOLD)
			rod(dw, "StandBack", P(1.34, y + 0.03, v), P(1.38, y + 0.62, v), 0.035, GOLD)
		end
	end
	prop(es, "CateringChandelier", P(5.4, CEIL - 3.2, 42.4), V(0, 0, 1), 1.1, "tiny")
	R(es, "ChandelierRod", 5.35, 42.35, 5.45, 42.45, CEIL - 0.4, CEIL, BLACK)
	local el = R(es, "ChandelierLight", 5.2, 42.2, 5.6, 42.6, CEIL - 2.0, CEIL - 1.6, GHOST)
	light(el, nil, 1.1, 20, rgb(255, 236, 214))
	-- the guest WCs: a vestibule with a double vanity, two WCs
	local wc = WB.model(m, "GuestWCs")
	wallU(wc, 39.75, 12.15, 23.5, FLOOR, CEIL, { { 13.4, 16.4, 9.0 }, { 18.4, 21.4, 9.0 } }, PLASTER)
	wallV(wc, 18, 39.9, 45.85, FLOOR, CEIL, {}, PLASTER)
	R(wc, "Vanity", 21.6, 36.4, 23.5, 39.4, FLOOR + 2.6, FLOOR + 2.9, MARBLE)
	R(wc, "VanityBase", 21.8, 36.6, 23.5, 39.2, FLOOR, FLOOR + 2.6, WALNUT)
	for _, v in { 37.3, 38.5 } do WB.disc(wc, "Basin", P(22.6, 0, v), 0.42, FLOOR + 2.9, FLOOR + 3.0, CHINA) end
	R(wc, "Mirror", 23.4, 36.5, 23.5, 39.3, FLOOR + 3.6, FLOOR + 7.4, { color = rgb(200, 214, 222), finish = Build.Finish.Glass, reflectance = 0.5 })
	for _, u in { 15, 21 } do
		R(wc, "Toilet", u - 0.6, 44.1, u + 0.6, 45.85, FLOOR, FLOOR + 1.5, CHINA)
		R(wc, "Cistern", u - 0.8, 45.3, u + 0.8, 45.85, FLOOR + 1.5, FLOOR + 3.0, CHINA)
	end
	-- the cleaning room (off the staff room): a mop sink, shelves, a mop bucket
	local cr = WB.model(m, "Cleaning")
	R(cr, "MopSink", 12.3, 51, 14.5, 53, FLOOR, FLOOR + 1.6, STAIN)
	shelving(cr, 15.5, 51.5, 21, 52.95, STAIND, { { h = 0.9, look = deco(rgb(70, 140, 200)) }, { h = 1.1, look = deco(rgb(236, 236, 230)) }, nil })
	R(cr, "MopBucket", 16, 48.2, 17.4, 49.6, FLOOR, FLOOR + 1.3, { color = rgb(234, 188, 34), finish = { material = Enum.Material.Plastic } })
	-- service points
	servicePoint(m, 1, 20.15, 19.5, 35.85, "Reception")
	servicePoint(m, 1, 1, 23.5, 19.85, "Tasting")
	servicePoint(m, 1, 36.15, 11.85, 53, "EventStudio")
	return m
end

----------------------------------------------------------------------------------------------------
-- Kitchen: the kitchen hall
----------------------------------------------------------------------------------------------------
function CS.kitchen()
	local m = section("Kitchen")
	local r = Random.new(7)
	-- partitions (white glazed tile to the roof deck; the walk-ins in insulated panels to their own
	-- ceiling): pastry and plating | kitchen; pastry | plating; plating and the kitchen | dispatch, the
	-- dish room and the equipment store; the kitchen | the back rooms; the back rooms between them
	local wa = WB.model(m, "Walls")
	local W = DECK0
	wallU(wa, 16, 24.42, 68, FLOOR, W, { { 36, 40 }, { 50, 56 } }, TILE)
	wallV(wa, 42, 1.12, 15.85, FLOOR, W, {}, TILE)
	wallV(wa, 68, 1.12, 35.85, FLOOR, W, { { 4, 10 }, { 19.6, 23.4 }, { 29, 33 } }, TILE)
	wallU(wa, 16, 68.15, 78.88, FLOOR, W, {}, TILE)
	wallU(wa, 26, 68.15, 78.88, FLOOR, W, { { 73, 77 } }, TILE)
	wallU(wa, 36, 24.42, 46, FLOOR, W, { { 28, 32 }, { 38, 42 } }, TILE)
	wallU(wa, 36, 46, 64, FLOOR, COLD, { { 49, 53, 8.4 }, { 58, 62, 8.4 } }, PANEL)
	wallU(wa, 36, 64, 78.88, FLOOR, W, { { 64.3, 68 } }, TILE)
	wallV(wa, 34, 36.15, 52.88, FLOOR, W, {}, TILE)
	for _, u in { 46, 56 } do wallV(wa, u, 36.15, 52.88, FLOOR, COLD, {}, PANEL) end
	wallV(wa, 64, 36.15, 52.88, FLOOR, COLD, { { 44, 48, 8.4 } }, PANEL)
	R(wa, "WalkInCeiling", 46, 35.85, 64.15, 52.88, COLD, COLD + 0.4, PANEL)
	-- door labels on the kitchen side of the back rooms
	local DARK = { color = rgb(60, 58, 62) }
	local LABEL = rgb(232, 196, 150)
	for _, d in { { 28, 32, "STAFF ONLY" }, { 38, 42, "DRY STORE" }, { 49, 53, "WALK-IN COOLER" }, { 58, 62, "FREEZER" }, { 64.3, 68, "RECEIVING" } } do
		sign(wa, d[1], 35.78, d[2], 35.83, 9.5, 10.5, Enum.NormalId.Front, d[3], DARK, LABEL)
	end
	sign(wa, 36, 16.17, 40, 16.22, 9.6, 10.6, Enum.NormalId.Back, "PASTRY", DARK, LABEL)
	sign(wa, 50, 16.17, 56, 16.22, 9.6, 10.6, Enum.NormalId.Back, "PLATING & PACKING", DARK, LABEL)

	-- the pastry kitchen: the marble decorating island (two cake and two cupcake stations, a hanging
	-- sign); the dessert prep bench under the windows with a finished wedding cake on show; the deck
	-- oven, the rack oven and its speed rack; two mixers; the proofer and the blast chiller; a hand-wash
	local pa = WB.model(m, "Pastry")
	local isl = WB.model(pa, "DecoratingIsland")
	R(isl, "Base", 30.2, 7.1, 34.8, 9.7, FLOOR, FLOOR + 2.85, CABINET)
	R(isl, "Top", 30, 6.9, 35, 9.9, FLOOR + 2.85, FLOOR + 3.0, MARBLE)
	local itop = FLOOR + 3.0
	for i, u in { 31.3, 33.7 } do
		station(prop(isl, "CateringDecorating", P(u, itop, 7.7), V(0, 0, -1), 1.0, "tiny"), "CakeDecorating", i, "Pastry", { Stage = "Decorate", Steps = "Frost, Pipe, Decorate", Takes = "PlainCake", Gives = "DecoratedCake" })
		-- cupcake station 1 has a tray just out of the oven, not yet frosted; station 2's are finished
		local cup = station(prop(isl, i == 1 and "CateringCupcakesPlain" or "CateringCupcakeTray", P(u, itop, 9.2), V(0, 0, 1), i == 1 and nil or 0.9, "tiny", i == 1 and 1.35 or nil), "CupcakeDecorating", i, "Pastry", { Stage = "Decorate", Steps = "Frost, Decorate", Takes = "PlainCupcakes", Gives = "DecoratedCupcakes" })
		if cup then cup:SetAttribute("ItemState", i == 1 and "Plain" or "Decorated") end
		spot(isl, "CakeDecorating", i, "Pastry", u - 1, 4.6, u + 1, 6.6)
		spot(isl, "CupcakeDecorating", i, "Pastry", u - 1, 10.2, u + 1, 12.2)
	end
	for _, s in { { 30.5, 8.4, BLUSH }, { 34.5, 8.4, MINT } } do -- piping bags
		Build.part(isl, "PipingBag", V(0.35, 0.9, 0.35), CFrame.new(P(s[1], itop + 0.3, s[2])) * CFrame.Angles(0, 0, math.rad(70)), { class = "WedgePart", color = s[3], collide = false, shadow = false })
	end
	local hsg = R(isl, "HangingSign", 30.5, 8.33, 34.5, 8.47, 10.2, 11.4, { color = rgb(250, 236, 238) })
	text(hsg, Enum.NormalId.Front, "CAKE & CUPCAKE DECORATING", SANS, WINE_TEXT)
	text(hsg, Enum.NormalId.Back, "CAKE & CUPCAKE DECORATING", SANS, WINE_TEXT)
	for _, u in { 31, 34 } do R(isl, "SignRod", u - 0.03, 8.37, u + 0.03, 8.43, 11.4, DECK0, BLACK) end
	local pb = worktable(pa, "PrepBench", 26, 1.12, 36.6, 3.4)
	for i, u in { 28.4, 32.4 } do
		local kit = station(WB.model(pb, "DessertPrep"), "DessertPrep", i, "Pastry", { Stage = "Prepare", Steps = "Batter, Fill, Crumb coat", Gives = "PlainCake" })
		WB.disc(kit, "Bowl", P(u, 0, 2.2), 0.55, FLOOR + 3.0, FLOOR + 3.5, SILVER)
		R(kit, "Board", u + 0.8, 1.6, u + 2.2, 2.8, FLOOR + 3.0, FLOOR + 3.08, deco(rgb(176, 136, 96), Enum.Material.Wood))
		WB.disc(kit, "Tub", P(u - 1.2, 0, 2.3), 0.4, FLOOR + 3.0, FLOOR + 3.7, deco(rgb(250, 248, 240)))
		spot(kit, "DessertPrep", i, "Pastry", u - 1, 3.6, u + 1.4, 5.4)
	end
	-- a plain sponge, baked and filled, waiting on prep 2's board to be frosted
	local plain = prop(pb, "CateringCakePlain", P(33.9, FLOOR + 3.08, 2.2), V(0, 0, 1), nil, "tiny", 1.1)
	if plain then plain:SetAttribute("ItemState", "Plain") end
	local done = prop(pb, "CateringCake", P(35.4, FLOOR + 3.0, 2.3), V(0, 0, 1), 0.9, "tiny")
	if done then done:SetAttribute("ItemState", "Decorated") end
	local BAKE = with(timer("Bake"), { Stage = "Bake", Bakes = "Cakes, Cupcakes, Tarts" })
	station(prop(pa, "CateringDeckOven", P(39.7, FLOOR, 3.8), V(-1, 0, 0), 1.0, "solid"), "DeckOven", 1, "Pastry", BAKE)
	local ro = station(WB.model(pa, "RackOven"), "RackOven", 1, "Pastry", BAKE)
	R(ro, "Body", 38.6, 7.2, 41.75, 11.6, FLOOR, FLOOR + 8.2, STAIN)
	R(ro, "Window", 38.52, 7.8, 38.6, 11.0, FLOOR + 1.0, FLOOR + 6.8, { color = rgb(150, 84, 44), finish = Build.Finish.Glass, transparency = 0.15, reflectance = 0.2 })
	R(ro, "Controls", 38.52, 11.05, 38.6, 11.5, FLOOR + 5.6, FLOOR + 7.4, BLACK)
	R(ro, "Handle", 38.35, 10.6, 38.5, 10.75, FLOOR + 2.8, FLOOR + 5.0, SILVER)
	R(ro, "Hood", 38.4, 7.0, 41.75, 11.8, FLOOR + 8.2, FLOOR + 9.0, STAIN)
	local sr = station(WB.model(pa, "SpeedRack"), "SpeedRack", 1, "Pastry")
	for _, v in { 12.2, 14.45 } do R(sr, "Side", 40.2, v, 41.8, v + 0.15, FLOOR, FLOOR + 6.2, STAIND) end
	for k = 0, 5 do
		local y = FLOOR + 0.8 + k * 0.9
		R(sr, "Tray", 40.25, 12.35, 41.75, 14.45, y, y + 0.08, STAIND)
		if k % 2 == 0 or k == 3 then R(sr, "Bakes", 40.4, 12.5, 41.6, 14.3, y + 0.08, y + 0.35, deco(k == 3 and rgb(244, 196, 200) or rgb(214, 160, 92))) end
	end
	for i, v in { 10.8, 13.8 } do station(prop(pa, "CateringMixer", P(25.5, FLOOR, v), V(1, 0, 0), 1.0, "solid"), "Mixer", i, "Pastry", with(timer("Mix"), { Stage = "Mix", Makes = "Batter, Buttercream" })) end
	for i, s in { { 28.5, 31.5, "Proofer", "Proof", "Proof" }, { 32.2, 35.4, "BlastChiller", "Chill", "Cool" } } do
		local cab = station(WB.model(pa, s[3]), s[3], 1, "Pastry", with(timer(s[4]), { Stage = s[5] }))
		R(cab, "Body", s[1], 13.6, s[2], 15.85, FLOOR, FLOOR + 6.5, STAIN)
		R(cab, "Door", s[1] + 0.2, 13.52, s[2] - 0.2, 13.6, FLOOR + 0.4, FLOOR + 6.1, i == 1 and { color = rgb(170, 190, 200), finish = Build.Finish.Glass, transparency = 0.3 } or STAIND)
		R(cab, "Handle", s[2] - 0.55, 13.38, s[2] - 0.4, 13.52, FLOOR + 2.4, FLOOR + 4.6, SILVER)
		R(cab, "Display", s[1] + 0.4, 13.5, s[1] + 1.4, 13.52, FLOOR + 5.4, FLOOR + 5.9, { color = rgb(80, 220, 120), finish = { material = Enum.Material.Neon }, shadow = false })
	end
	handWash(pa, 26.8, 14.8, 28.2, 15.85, 2, "Pastry")
	local tb = R(pa, "Chalkboard", 28.5, 15.78, 35.4, 15.85, 8.4, 11.6, { color = rgb(40, 44, 42), finish = { material = Enum.Material.Slate } })
	text(tb, Enum.NormalId.Front, "TODAY'S BAKES\nlemon tarts · rose macarons\nvanilla cupcakes · 3-tier wedding cake", SCRIPT, CHALK, 50)
	pendant(pa, 33.5, 4.6, 12.4, DECK0, true, true)

	-- plating and packing: the packing bench under the windows (insulated carriers, film, labels), the
	-- plating line under heat lamps, hot holding, cold holding, the tray rack
	local pk = WB.model(m, "Plating")
	local bench = worktable(pk, "PackingBench", 44, 1.12, 66.4, 3.4)
	for i, s in { { 44.6, 55 }, { 55.4, 65.8 } } do spot(bench, "PackingBench", i, "Plating", s[1], 3.6, s[2], 5.4) end
	local CARRIER = { color = rgb(30, 30, 32), finish = { material = Enum.Material.Plastic } }
	for _, u in { 45.2, 48.0 } do R(bench, "Carrier", u, 1.4, u + 2.4, 3.2, FLOOR + 3.0, FLOOR + 4.7, CARRIER) end
	Build.part(bench, "FilmRoll", V(1.8, 0.5, 0.5), CFrame.new(P(52.2, FLOOR + 3.25, 2.2)), { color = rgb(226, 236, 240), finish = Build.Finish.Glass, transparency = 0.3, shape = CYL, collide = false })
	R(bench, "LabelPrinter", 54.2, 1.6, 55.4, 2.8, FLOOR + 3.0, FLOOR + 3.8, deco(rgb(236, 236, 232)))
	-- (12.3 review) the pastry's last stage too: white cake boxes tied with wine ribbon, ready to go out
	bench:SetAttribute("Stage", "Package")
	bench:SetAttribute("Packs", "Catering orders, Cakes, Cupcakes")
	local boxes = WB.model(bench, "CakeBoxes")
	boxes:SetAttribute("ItemState", "Boxed")
	for k, b in { { 55.65, 1.45, 57.25, 3.05, 0.75 }, { 55.75, 1.55, 57.15, 2.95, 0.65 }, { 55.85, 1.65, 57.05, 2.85, 0.55 } } do
		local y0 = FLOOR + 3.0 + ({ 0, 0.75, 1.4 })[k]
		R(boxes, "Box", b[1], b[2], b[3], b[4], y0, y0 + b[5], deco(rgb(250, 249, 245)))
		if k == 3 then
			local um, vm = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2
			R(boxes, "Ribbon", um - 0.06, b[2] - 0.01, um + 0.06, b[4] + 0.01, y0 + b[5], y0 + b[5] + 0.02, deco(WINE.color))
			R(boxes, "Ribbon", b[1] - 0.01, vm - 0.06, b[3] + 0.01, vm + 0.06, y0 + b[5], y0 + b[5] + 0.02, deco(WINE.color))
		end
	end
	for k, u in { 57.5, 60.5, 63.5 } do
		R(bench, "Trays", u, 1.5, u + 2.2, 3.0, FLOOR + 3.0, FLOOR + 3.0 + 0.3 * k, deco(rgb(220, 222, 224), Enum.Material.Metal))
	end
	local pl = WB.model(pk, "PlatingLine")
	worktable(pl, "Line", 45, 6.9, 63, 9.3)
	for _, u in { 45.3, 62.7 } do R(pl, "LampPost", u - 0.1, 8.0, u + 0.1, 8.2, FLOOR + 3.0, FLOOR + 6.4, BLACK) end
	R(pl, "LampBar", 45.2, 7.8, 62.8, 8.4, FLOOR + 6.2, FLOOR + 6.5, BLACK)
	R(pl, "HeatLamps", 45.6, 7.85, 62.4, 8.35, FLOOR + 6.12, FLOOR + 6.2, { color = rgb(255, 120, 60), finish = { material = Enum.Material.Neon }, shadow = false })
	local foods = { rgb(214, 120, 70), rgb(110, 160, 80), rgb(236, 200, 120), rgb(186, 60, 60) }
	for k = 0, 5 do
		local u = 46.6 + k * 2.9
		WB.disc(pl, "Plate", P(u, 0, 8.1), 0.5, FLOOR + 3.0, FLOOR + 3.08, CHINA)
		Build.part(pl, "Food", V(0.55, 0.3, 0.55), CFrame.new(P(u, FLOOR + 3.2, 8.1)), { color = foods[k % 4 + 1], shape = BALL, collide = false, shadow = false })
	end
	for i = 1, 3 do spot(pl, "PlatingStation", i, "Plating", 45 + (i - 1) * 6, 9.6, 45 + i * 6, 11.6) end
	local hh = station(WB.model(pk, "HotHolding"), "HotHolding", 1, "Plating", timer("Hold"))
	R(hh, "Body", 43.4, 13, 49.5, 15.85, FLOOR, FLOOR + 5.8, STAIN)
	R(hh, "Seam", 46.4, 12.95, 46.5, 13, FLOOR + 0.3, FLOOR + 5.5, BLACK)
	R(hh, "Display", 43.8, 12.95, 45.0, 13, FLOOR + 4.8, FLOOR + 5.3, { color = rgb(255, 120, 60), finish = { material = Enum.Material.Neon }, shadow = false })
	local chd = station(WB.model(pk, "ColdHolding"), "ColdHolding", 1, "Plating")
	R(chd, "Body", 57, 13, 61.5, 15.85, FLOOR, FLOOR + 6.8, STAIN)
	R(chd, "Door", 57.3, 12.92, 61.2, 13, FLOOR + 0.5, FLOOR + 6.4, { color = rgb(170, 200, 214), finish = Build.Finish.Glass, transparency = 0.35 })
	R(chd, "Inside", 57.4, 13.3, 61.1, 15.5, FLOOR + 2.2, FLOOR + 3.4, deco(rgb(120, 180, 110)))
	station(shelving(pk, 62.2, 13, 67.6, 15.85, STAIND, { { h = 0.5, look = SILVER }, { h = 0.7, look = CHINA }, { h = 0.4, look = GOLD } }), "TrayRack", 1, "Plating")
	pendant(pk, 55, 4.6, 12.4, DECK0, true, true)

	-- dispatch: the dispatch desk, today's events on the board, stacked carriers, a loading trolley
	local dp = WB.model(m, "Dispatch")
	station(desk(dp, 75.2, 14.4, V(0, 0, 1), FLOOR), "DispatchDesk", 1, "Dispatch")
	local eb = R(dp, "EventBoard", 70, 1.12, 78, 1.2, 4.8, 9.4, deco(rgb(250, 250, 246)))
	text(eb, Enum.NormalId.Back, "TODAY'S EVENTS\n11:00  Town Hall lunch  ·  Van 1\n2:00  Commons picnic  ·  Van 2\n6:30  Wedding reception  ·  Van 3", SANS, INK, 40)
	R(dp, "BoardFrame", 69.9, 1.12, 78.1, 1.25, 9.4, 9.6, WALNUT)
	for k = 0, 2 do R(dp, "Carrier", 68.4, 12.6, 70.8, 15.6, FLOOR + k * 1.7, FLOOR + k * 1.7 + 1.65, CARRIER) end
	local tro = station(WB.model(dp, "Trolley"), "LoadingCart", 1, "Dispatch")
	for _, y in { FLOOR + 0.6, FLOOR + 3.0 } do R(tro, "Shelf", 72, 1.4, 76, 3.2, y - 0.12, y, STAIN) end
	for _, u in { 72, 75.8 } do R(tro, "End", u, 1.4, u + 0.2, 3.2, FLOOR, FLOOR + 3.6, STAIND) end
	R(tro, "Load", 72.3, 1.6, 75.6, 3.0, FLOOR + 3.0, FLOOR + 4.2, CARRIER)
	pendant(dp, 74, 15.5, 12.4, DECK0, true, true, 26) -- lights dispatch and the dish room

	-- the main kitchen: prep sinks along the party wall, the vegetable table and the meat and fish
	-- table apart; the island under one canopy hood (ranges, griddle, grill and fryers to the north;
	-- combi and convection ovens, braising pan, steam kettle and a worktop to the south); the hand-wash
	local kt = WB.model(m, "MainKitchen")
	for i, v in { 21, 26 } do
		local sk = station(WB.model(kt, "PrepSink"), "PrepSink", i, "Kitchen")
		R(sk, "Body", 24.42, v, 26.6, v + 4, FLOOR, FLOOR + 3.0, STAIN)
		R(sk, "Bowls", 24.7, v + 0.3, 26.3, v + 3.7, FLOOR + 2.98, FLOOR + 3.02, STAIND)
		R(sk, "Tap", 24.5, v + 1.9, 24.7, v + 2.1, FLOOR + 3.0, FLOOR + 4.4, SILVER)
	end
	handWash(kt, 24.42, 31.5, 25.8, 32.9, 1, "Kitchen")
	sign(kt, 24.43, 31.4, 24.45, 33.0, 4.6, 5.4, Enum.NormalId.Right, "WASH HANDS", deco(rgb(250, 250, 246)), INK)
	sign(kt, 24.43, 22, 24.45, 28, 9.2, 10.6, Enum.NormalId.Right, "PREP", DARK, LABEL)
	local vt = worktable(kt, "VegTable", 30.1, 22, 32.7, 33)
	local veg = { rgb(220, 60, 50), rgb(240, 140, 40), rgb(90, 160, 70), rgb(240, 210, 80) }
	for i, v in { 24.5, 29.5 } do
		local kit = station(WB.model(vt, "VegPrep"), "VegPrep", i, "Kitchen")
		R(kit, "Board", 30.4, v - 0.9, 32.2, v + 0.9, FLOOR + 3.0, FLOOR + 3.08, deco(rgb(70, 150, 90), Enum.Material.Plastic))
		for k = 0, 1 do Build.part(kit, "Veg", V(0.5, 0.5, 0.5), CFrame.new(P(30.9 + k * 0.8, FLOOR + 3.33, v + 0.2 - k * 0.5)), { color = veg[(i + k) % 4 + 1], shape = BALL, collide = false, shadow = false }) end
		spot(kit, "VegPrep", i, "Kitchen", 27.2, v - 1, 29.6, v + 1)
	end
	Scene.place(vt, "CrateGreens", CFrame.new(P(31.3, FLOOR + 0.7, 27)))
	local mt = worktable(kt, "MeatFishTable", 36.2, 22, 38.8, 33)
	for _, s in { { 24.5, rgb(200, 60, 60), "MeatPrep", rgb(214, 120, 120) }, { 29.5, rgb(60, 110, 200), "FishPrep", rgb(232, 170, 150) } } do
		local kit = station(WB.model(mt, s[3]), s[3], 1, "Kitchen")
		R(kit, "Board", 36.6, s[1] - 0.9, 38.4, s[1] + 0.9, FLOOR + 3.0, FLOOR + 3.08, deco(s[2], Enum.Material.Plastic))
		R(kit, "Cut", 37.0, s[1] - 0.4, 38.0, s[1] + 0.4, FLOOR + 3.08, FLOOR + 3.3, deco(s[4]))
		spot(kit, s[3], 1, "Kitchen", 39.0, s[1] - 1, 41.4, s[1] + 1)
	end
	-- the island
	local il = WB.model(kt, "Island")
	R(il, "Spine", 44, 25.3, 61, 25.7, FLOOR, FLOOR + 4.6, STAIN)
	R(il, "PassShelf", 44, 24.9, 61, 26.1, FLOOR + 4.6, FLOOR + 4.75, STAIN)
	local N, S = V(0, 0, -1), V(0, 0, 1)
	for i, u in { 45.6, 48.8 } do station(prop(il, "CateringRange", P(u, FLOOR, 23.35), N, 1.0, "solid"), "Range", i, "Kitchen", timer("Cook")) end
	local function unit(name, kind, n, u0, u1, v0, v1, extra)
		local um = station(WB.model(il, name), kind, n, "Kitchen", extra)
		R(um, "Base", u0, v0, u1, v1, FLOOR, FLOOR + 2.9, STAIN)
		return um
	end
	local gr = unit("Griddle", "Griddle", 1, 50.4, 53.4, 22.3, 25.2, timer("Cook"))
	R(gr, "Plate", 50.5, 22.4, 53.3, 25.1, FLOOR + 2.9, FLOOR + 3.1, BLACK)
	R(gr, "Splash", 50.4, 24.9, 53.4, 25.2, FLOOR + 3.1, FLOOR + 3.8, STAIN)
	local gl = unit("Charbroiler", "Grill", 1, 53.4, 56.4, 22.3, 25.2, timer("Grill"))
	R(gl, "Grate", 53.5, 22.4, 56.3, 24.9, FLOOR + 2.9, FLOOR + 3.05, { color = rgb(26, 26, 28), finish = { material = Enum.Material.DiamondPlate } })
	R(gl, "Embers", 53.7, 22.6, 56.1, 24.7, FLOOR + 2.86, FLOOR + 2.9, { color = rgb(255, 110, 40), finish = { material = Enum.Material.Neon }, shadow = false })
	for i, u in { 56.4, 58.4 } do
		local fr = unit("Fryer", "Fryer", i, u, u + 2, 22.3, 25.2, timer("Fry"))
		R(fr, "Oil", u + 0.2, 22.5, u + 1.8, 24.6, FLOOR + 2.9, FLOOR + 2.95, { color = rgb(196, 150, 60), finish = Build.Finish.Glass, reflectance = 0.2 })
		R(fr, "Basket", u + 0.4, 22.4, u + 1.6, 23.6, FLOOR + 2.95, FLOOR + 3.6, SILVER)
	end
	station(prop(il, "CateringCombi", P(45.8, FLOOR, 27.65), S, 1.0, "solid"), "CombiOven", 1, "Kitchen", timer("Roast"))
	local co = unit("ConvectionOven", "ConvectionOven", 1, 47.6, 51, 25.8, 28.8, timer("Bake"))
	R(co, "Oven", 47.7, 25.9, 50.9, 28.7, FLOOR + 2.9, FLOOR + 6.2, STAIN)
	R(co, "Window", 48.2, 28.7, 50.4, 28.78, FLOOR + 3.4, FLOOR + 5.4, { color = rgb(150, 84, 44), finish = Build.Finish.Glass, transparency = 0.2 })
	local bp = unit("BraisingPan", "BraisingPan", 1, 51, 54.4, 25.8, 28.8, timer("Braise"))
	R(bp, "Pan", 51.2, 26.0, 54.2, 28.6, FLOOR + 2.9, FLOOR + 3.7, STAIND)
	R(bp, "Lid", 51.2, 25.85, 54.2, 26.0, FLOOR + 3.7, FLOOR + 5.6, STAIN)
	local ket = station(WB.model(il, "SteamKettle"), "SteamKettle", 1, "Kitchen", timer("Simmer"))
	R(ket, "Stand", 54.8, 26.2, 57.0, 28.4, FLOOR, FLOOR + 1.6, STAIND)
	WB.disc(ket, "Kettle", P(55.9, 0, 27.3), 1.25, FLOOR + 1.6, FLOOR + 3.6, STAIN)
	WB.disc(ket, "Rim", P(55.9, 0, 27.3), 1.35, FLOOR + 3.6, FLOOR + 3.75, STAIN)
	local wt = unit("Worktop", "Worktop", 1, 57.4, 61, 25.8, 28.8)
	R(wt, "Top", 57.3, 25.7, 61.1, 28.9, FLOOR + 2.9, FLOOR + 3.0, STAIN)
	-- the canopy hood: lights under its edge, ducts up to the fans
	local hd = WB.model(kt, "Hood")
	R(hd, "Canopy", 43.4, 21.4, 61.6, 29.6, 10.4, 12.6, STAIN)
	for i, v in { 22.0, 29.0 } do
		local hl = R(hd, "HoodLight", 44.4, v - 0.2, 60.6, v + 0.2, 10.32, 10.4, NEON)
		if i == 1 then light(hl, Enum.NormalId.Bottom, 1.2, 22, rgb(255, 246, 232)) end
	end
	for _, u in { 48, 56 } do
		local c = P(u, 0, 25.5)
		Build.part(hd, "Duct", V(MON.top + 1.0 - 12.6, 1.6, 1.6), CFrame.new(c.X, (12.6 + MON.top + 1.0) / 2, c.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = STAIN.color, finish = STAIN.finish, shape = CYL })
	end
	local hot = R(hd, "HotLine", 49.5, 21.35, 55.5, 21.4, 10.8, 12.2, DARK)
	text(hot, Enum.NormalId.Front, "HOT LINE", SANS, LABEL)
	local fs = R(kt, "FoodSafety", 67.8, 24.4, 67.85, 28.6, 4.8, 8.8, deco(rgb(250, 250, 246)))
	text(fs, Enum.NormalId.Left, "FOOD SAFETY\n1  Wash your hands\n2  Keep raw food apart\n3  Cook to 165°F\n4  Chill below 41°F\n5  Label and date", SANS, INK, 40)
	pendant(kt, 36, 33.8, 12.4, DECK0, true, true, 26) -- lights the prep tables, the staff room and the dry store

	-- the dish room: clean table, dish machine, soiled table with its pre-rinse by the returns door;
	-- the pot sink
	local dr = WB.model(m, "DishRoom")
	local ct = station(WB.model(dr, "CleanTable"), "CleanTable", 1, "DishRoom")
	R(ct, "Top", 68.5, 16.3, 72.8, 19.4, FLOOR + 2.8, FLOOR + 3.0, STAIN)
	R(ct, "Front", 68.6, 19.2, 72.7, 19.35, FLOOR, FLOOR + 2.8, STAIND)
	R(ct, "Racks", 69.0, 16.6, 72.2, 19.0, FLOOR + 3.0, FLOOR + 4.4, deco(rgb(70, 90, 110), Enum.Material.Plastic))
	local dm = station(WB.model(dr, "DishMachine"), "DishMachine", 1, "DishRoom", timer("Wash"))
	R(dm, "Body", 72.8, 16.3, 76.4, 19.4, FLOOR, FLOOR + 3.0, STAIN)
	R(dm, "Hood", 73.0, 16.5, 76.2, 19.2, FLOOR + 3.0, FLOOR + 7.0, STAIN)
	R(dm, "Panel", 73.2, 19.2, 74.4, 19.28, FLOOR + 5.6, FLOOR + 6.4, { color = rgb(80, 220, 120), finish = { material = Enum.Material.Neon }, shadow = false })
	local so = station(WB.model(dr, "SoiledTable"), "SoiledTable", 1, "DishRoom")
	R(so, "Top", 76.4, 16.3, 78.88, 19.4, FLOOR + 2.8, FLOOR + 3.0, STAIN)
	R(so, "Front", 76.5, 19.2, 78.8, 19.35, FLOOR, FLOOR + 2.8, STAIND)
	R(so, "Basin", 76.8, 16.6, 78.4, 18.4, FLOOR + 2.98, FLOOR + 3.02, STAIND)
	R(so, "Sprayer", 77.5, 17.2, 77.65, 17.35, FLOOR + 3.0, FLOOR + 6.2, SILVER)
	local ps = station(WB.model(dr, "PotSink"), "PotSink", 1, "DishRoom")
	R(ps, "Body", 69, 23.4, 72.4, 25.85, FLOOR, FLOOR + 3.0, STAIN)
	R(ps, "Bowls", 69.3, 23.7, 72.1, 25.5, FLOOR + 2.98, FLOOR + 3.02, STAIND)
	R(ps, "Tap", 70.6, 25.5, 70.8, 25.7, FLOOR + 3.0, FLOOR + 4.6, SILVER)

	-- the equipment store: shelves of chafers, platters, cambros, glass racks and linens
	local eq = WB.model(m, "EquipmentStore")
	local n1 = station(shelving(eq, 68.4, 26.3, 72.6, 27.8, STAIND, nil), "EquipmentShelf", 1, "EquipmentStore")
	for _, y in { FLOOR + 0.5, FLOOR + 2.6 } do prop(n1, "CateringChafer", P(70.5, y, 27.05), V(0, 0, 1), 1, "tiny") end
	R(n1, "Platters", 69, 26.5, 72, 27.6, FLOOR + 4.7, FLOOR + 5.1, SILVER)
	local s1 = station(shelving(eq, 68.4, 34.3, 78.8, 35.85, STAIND, nil), "EquipmentShelf", 2, "EquipmentStore")
	for k = 0, 3 do
		local u = 68.8 + k * 2.5
		R(s1, "Cambro", u, 34.5, u + 2.2, 35.6, FLOOR + 0.5, FLOOR + 2.1, CARRIER)
		if k % 2 == 0 then
			R(s1, "GlassRack", u, 34.5, u + 2.2, 35.6, FLOOR + 2.6, FLOOR + 3.8, deco(rgb(110, 120, 130), Enum.Material.Plastic))
		else
			R(s1, "Linen", u, 34.5, u + 2.2, 35.6, FLOOR + 2.6, FLOOR + 3.8, folded())
		end
		WB.disc(s1, "PlatterStack", P(u + 1.1, 0, 35.05), 0.5, FLOOR + 4.7, FLOOR + 5.2, SILVER)
	end

	-- the staff room: lockers, a hand-wash, the break table, the time clock and notices, a staff WC
	local sf = WB.model(m, "Staff")
	-- (final corrections) neutral commercial vinyl in place of the purple
	R(sf, "Floor", 24.42, 36.15, 33.85, 52.88, FLOOR, FLOOR + 0.03, VINYL)
	-- (12.3 review) the aisle widened from 3.1 to 3.9: shallower lockers, a slimmer bench nearer the table.
	-- (final corrections) eight lockers in four wine cabinets of two, each with its own door, a chrome
	-- handle on its free edge, vents top and bottom and a brass number plate
	local VENT = deco(rgb(40, 14, 22))
	local CHROME = { color = rgb(214, 216, 220), finish = { material = Enum.Material.Metal }, reflectance = 0.25, collide = false, shadow = false }
	for k = 0, 3 do
		local v0, v1 = 37.6 + k * 2.4, 39.9 + k * 2.4
		local lk = WB.model(sf, "Lockers")
		R(lk, "Cabinet", 24.42, v0, 25.62, v1, FLOOR, FLOOR + 7.0, { color = rgb(78, 24, 38), finish = Build.Finish.Metal })
		for d = 0, 1 do
			local a = v0 + 0.06 + d * 1.1
			local b = a + 1.06
			R(lk, "Door", 25.62, a, 25.66, b, FLOOR + 0.4, FLOOR + 6.85, { color = WINE.color, finish = Build.Finish.Metal })
			local hv = d == 0 and b - 0.16 or a + 0.1 -- the two doors hinge on the cabinet's outer sides
			R(lk, "Handle", 25.66, hv, 25.72, hv + 0.06, FLOOR + 3.3, FLOOR + 3.95, CHROME)
			for i = 0, 2 do
				R(lk, "Vent", 25.66, a + 0.25, 25.67, b - 0.25, FLOOR + 6.25 + i * 0.16, FLOOR + 6.3 + i * 0.16, VENT)
				R(lk, "Vent", 25.66, a + 0.25, 25.67, b - 0.25, FLOOR + 0.7 + i * 0.16, FLOOR + 0.75 + i * 0.16, VENT)
			end
			R(lk, "NumberPlate", 25.66, (a + b) / 2 - 0.12, 25.67, (a + b) / 2 + 0.12, FLOOR + 5.7, FLOOR + 5.85, deco(rgb(196, 160, 92), Enum.Material.Metal))
		end
	end
	handWash(sf, 26.4, 36.15, 27.8, 37.5, 3, "Staff")
	-- (final corrections) the break table on two black steel T-legs, the bench a slatted walnut seat on
	-- steel frames, both where they were
	local bt = WB.model(sf, "BreakTable")
	R(bt, "Top", 30.8, 38.6, 33.6, 44.2, FLOOR + 2.58, FLOOR + 2.7, WALNUT)
	R(bt, "Apron", 31.0, 38.8, 33.4, 44.0, FLOOR + 2.45, FLOOR + 2.58, BLACK)
	for _, v in { 39.7, 43.1 } do
		R(bt, "Leg", 32.1, v - 0.09, 32.3, v + 0.09, FLOOR + 0.1, FLOOR + 2.45, BLACK)
		R(bt, "LegFoot", 31.2, v - 0.12, 33.2, v + 0.12, FLOOR, FLOOR + 0.1, BLACK)
	end
	for i, v in { 40.4, 42.6 } do
		WB.disc(bt, "Mug", P(31.6 + i * 0.6, 0, v), 0.11, FLOOR + 2.7, FLOOR + 2.98, deco(i == 1 and rgb(250, 250, 248) or WINE.color))
	end
	local bn = WB.model(sf, "Bench")
	for i = 0, 2 do R(bn, "Slat", 29.5 + i * 0.31, 38.8, 29.76 + i * 0.31, 44.0, FLOOR + 1.45, FLOOR + 1.6, WALNUT) end
	for _, v in { 39.2, 43.6 } do
		R(bn, "Rail", 29.55, v - 0.06, 30.35, v + 0.06, FLOOR + 1.33, FLOOR + 1.45, BLACK)
		for _, u in { 29.55, 30.23 } do R(bn, "Leg", u, v - 0.06, u + 0.12, v + 0.06, FLOOR, FLOOR + 1.33, BLACK) end
	end
	-- (final corrections) a compact kitchenette against the WC wall: an under-counter fridge and a
	-- cupboard under a worktop, the microwave on it (generated models). The notice board moved up
	-- 0.9 to clear the microwave.
	local kn = WB.model(sf, "Kitchenette")
	R(kn, "Worktop", 31.95, 44.45, 33.85, 47.0, FLOOR + 2.85, FLOOR + 3.0, { color = rgb(236, 232, 224), finish = { material = Enum.Material.Marble } })
	R(kn, "Cupboard", 32.1, 46.3, 33.85, 47.0, FLOOR, FLOOR + 2.85, { color = rgb(236, 232, 224), finish = { material = PLAIN } })
	R(kn, "Knob", 32.04, 46.4, 32.1, 46.48, FLOOR + 2.3, FLOOR + 2.42, CHROME)
	if not prop(kn, "CateringMiniFridge", P(33.0, FLOOR, 45.35), V(-1, 0, 0), nil, "solid") then
		R(kn, "Fridge", 32.15, 44.5, 33.85, 46.2, FLOOR, FLOOR + 2.8, STAIN)
	end
	prop(kn, "CateringMicrowave", P(32.95, FLOOR + 3.0, 45.6), V(-1, 0, 0), nil, "tiny")
	local tc = station(R(sf, "TimeClock", 32.4, 36.15, 33.6, 36.3, 4.4, 5.8, BLACK), "TimeClock", 1, "Staff")
	text(tc, Enum.NormalId.Back, "TIME\nCLOCK", SANS, rgb(120, 230, 140), 40)
	local nb = R(sf, "Notices", 33.78, 44.6, 33.85, 46.8, 5.3, 8.3, deco(rgb(196, 160, 116), Enum.Material.Wood))
	text(nb, Enum.NormalId.Left, "STAFF NOTICES\nSafety first\nLabel and date", SANS, INK, 40)
	wallV(sf, 30.8, 47, 52.88, FLOOR, W, { { 49.4, 52 } }, TILE)
	wallU(sf, 47, 30.8, 33.85, FLOOR, W, {}, TILE)
	R(sf, "Toilet", 32.2, 50.6, 33.4, 52.2, FLOOR, FLOOR + 1.5, CHINA)
	R(sf, "Cistern", 33.3, 50.4, 33.85, 52.4, FLOOR + 1.5, FLOOR + 3.0, CHINA)

	-- the dry store: two wall shelvings of Harvest Foods cartons, tins, jars and paper sacks (dryStock), sacks
	-- on the floor; no middle shelving (Julie, 2026-12-31); each shelving in its invisible ClimbGuard (QA)
	local ds = station(WB.model(m, "DryStore"), "DryStore", 1, "DryStore")
	for i, s in DRY do
		local sh = shelving(ds, s[1], s[2], s[3], s[4], STAIND, nil)
		dryStock(WB.model(sh, "Stock"), i)
		R(sh, "ClimbGuard", s[1], s[2], s[3], s[4], FLOOR, DECK0, CLIMB_GUARD)
	end
	drySacks(ds)

	-- the walk-in cooler (produce from WB Produce in its crates) and the freezer; strip curtains
	local cd = WB.model(m, "WalkIns")
	local cool = station(WB.model(cd, "Cooler"), "WalkInCooler", 1, "Cooler", { Temperature = "38F", Supplier = "WB Produce" })
	local crates = { "CrateApples", "CrateGreens", "CrateOranges", "CrateLemons" }
	for i, s in { { 46.3, 47.6 }, { 54.4, 55.7 } } do
		local sh = shelving(cool, s[1], 39, s[2], 52.6, STAIND, nil)
		for k, y in { FLOOR + 0.5, FLOOR + 2.6, FLOOR + 4.7 } do
			for j = 0, 1 do
				Scene.place(sh, crates[(i + k + j) % 4 + 1], CFrame.new(P((s[1] + s[2]) / 2, y, 41.5 + j * 7 + (k - 1) * 1.2)) * CFrame.Angles(0, math.pi / 2, 0), 0.8)
			end
		end
	end
	curtain(cool, true, 36.3, 49, 53, 8.4)
	local fz = station(WB.model(cd, "Freezer"), "WalkInFreezer", 1, "Freezer", { Temperature = "0F" })
	shelving(fz, 56.3, 39, 57.6, 52.6, STAIND, { { h = 1.4, look = deco(rgb(236, 242, 248)) }, { h = 1.2, look = deco(rgb(170, 200, 230)) }, { h = 1.0, look = deco(rgb(236, 242, 248)) } })
	curtain(fz, true, 36.3, 58, 62, 8.4)
	curtain(fz, false, 63.7, 44, 48, 8.4)
	for _, d in { { 53.4, "COOLER  38°F" }, { 62.3, "FREEZER  0°F" } } do
		local dsp = R(cd, "Display", d[1], 35.78, d[1] + 1.6, 35.83, 6.4, 7.2, { color = rgb(24, 26, 30) })
		text(dsp, Enum.NormalId.Front, d[2], SANS, rgb(120, 230, 140), 40)
	end

	-- receiving: Brightwater's linen cage, the receiving desk, the scale, a Harvest pallet being
	-- checked in, WB Produce crates, the pallet jack
	local rv = WB.model(m, "Receiving")
	local lc = station(WB.model(rv, "LinenCage"), "LinenCage", 1, "Receiving", { Partner = "Brightwater Linen" })
	R(lc, "Cage", 75.6, 36.3, 78.88, 39.6, FLOOR, FLOOR + 6.4, { color = rgb(120, 126, 132), finish = Build.Finish.Metal, transparency = 0.6 })
	R(lc, "CageTop", 75.5, 36.25, 78.88, 39.7, FLOOR + 6.4, FLOOR + 6.6, BLACK)
	for k = 0, 2 do
		local v0 = 36.6 + k * 1.0
		R(lc, "Bale", 75.9, v0, 78.6, v0 + 0.9, FLOOR, FLOOR + 1.6 + (k % 2) * 0.8, folded())
	end
	local tag = R(lc, "Tag", 75.55, 37.2, 75.6, 38.8, FLOOR + 4.2, FLOOR + 5.0, deco(rgb(30, 110, 114)))
	text(tag, Enum.NormalId.Left, "BRIGHTWATER LINEN", SANS, WHITE_TEXT)
	station(desk(rv, 68, 51.0, V(0, 0, 1), FLOOR), "ReceivingDesk", 1, "Receiving")
	local sc = station(WB.model(rv, "Scale"), "Scale", 1, "Receiving")
	R(sc, "Platform", 71.2, 50.2, 73.8, 52.8, FLOOR, FLOOR + 0.15, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
	R(sc, "Post", 73.9, 52.4, 74.1, 52.6, FLOOR, FLOOR + 4.2, BLACK)
	local sdp = R(sc, "Readout", 73.7, 52.2, 74.3, 52.8, FLOOR + 4.2, FLOOR + 5.0, BLACK)
	text(sdp, Enum.NormalId.Left, "58 lb", SANS, rgb(90, 230, 120), 40)
	local pal = station(WB.model(rv, "Staging"), "PalletStaging", 1, "Receiving", { Supplier = "Harvest Foods" })
	K.pallet(pal, CFrame.new(P(74, FLOOR, 45.7)))
	local cases = { { color = rgb(38, 54, 79), finish = { material = Enum.Material.Cardboard } }, { color = rgb(176, 136, 96), finish = { material = Enum.Material.Cardboard } } }
	for k = 0, 3 do
		local du, dv = (k % 2) * 2, math.floor(k / 2) * 1.7
		R(pal, "Case", 72.1 + du, 44.1 + dv, 73.9 + du, 45.6 + dv, FLOOR + 0.5, FLOOR + 0.5 + r:NextNumber(1.6, 2.4), cases[k % 2 + 1])
	end
	for k, c in { "CrateApples", "CrateOranges" } do Scene.place(rv, c, CFrame.new(P(76.6, FLOOR + (k - 1) * 1.4, 49))) end
	K.palletJack(rv, CFrame.lookAt(P(69.5, FLOOR, 43), P(80, FLOOR, 43)))
	pendant(rv, 71, 44, 12.4, DECK0, false, true, 26) -- lights receiving and the equipment store

	-- service points
	servicePoint(m, 24.42, 1.12, 41.85, 15.85, "Pastry")
	servicePoint(m, 42.15, 1.12, 67.85, 15.85, "Plating")
	servicePoint(m, 68.15, 1.12, 78.88, 15.85, "Dispatch")
	servicePoint(m, 24.42, 16.15, 67.85, 35.85, "Kitchen")
	servicePoint(m, 68.15, 16.15, 78.88, 25.85, "DishRoom")
	servicePoint(m, 68.15, 26.15, 78.88, 35.85, "EquipmentStore")
	servicePoint(m, 34.15, 36.15, 63.85, 52.88, "Storage")
	servicePoint(m, 64.15, 36.15, 78.88, 52.88, "Receiving")
	local vcp = WB.rect(m, "ServicePoint", COURT.x0, COURT.z0, COURT.x1, COURT.z1, APRON_Y, APRON_Y + 6, GHOST)
	vcp.CanQuery = false
	vcp:SetAttribute("PlaceId", "CopperSpoon")
	vcp:SetAttribute("Service", "VanCourt")
	return m
end

----------------------------------------------------------------------------------------------------
-- Upstairs: the offices
----------------------------------------------------------------------------------------------------
function CS.upstairs()
	local m = section("Upstairs")
	-- the floor: a plaster slab (the ceiling below) with oak boards on it, open over the stair
	local fl = WB.model(m, "Floor")
	for _, s in { { 1, 1, 23.5, 26 }, { 1, 35.6, 23.5, 53 }, { 1, 26, 19.6, 35.6 } } do
		R(fl, "Slab", s[1], s[2], s[3], s[4], CEIL, UPPER - 0.06, PLASTER)
		R(fl, "Boards", s[1], s[2], s[3], s[4], UPPER - 0.06, UPPER, OAKP)
	end
	R(fl, "Balustrade", 19.5, 26.15, 19.6, 35.6, UPPER, UPPER + 3.2, { color = GLASS.color, finish = GLASS.finish, transparency = 0.5 })
	R(fl, "Handrail", 19.4, 26.15, 19.7, 35.6, UPPER + 3.2, UPPER + 3.45, COPPER)
	-- the walls: owner's office | meeting room; the north rooms | the rest; the head chef | the landing;
	-- the events and sales office | the landing and the admin office; events | the admin office and the
	-- archive; the archive | the kitchenette
	local wa = WB.model(m, "Walls")
	local y0, y1 = UPPER, UCEIL
	local dh = y0 + 8.0
	wallV(wa, 14.5, 1, 14, y0, y1, { { 5, 8, dh } }, PLASTER)
	wallU(wa, 14, 1, 23.5, y0, y1, { { 5, 8, dh }, { 16, 19, dh } }, PLASTER)
	wallU(wa, 26, 12, 23.5, y0, y1, { { 13, 16, dh } }, PLASTER)
	wallV(wa, 12, 14, 53, y0, y1, { { 30, 34, dh }, { 48, 51, dh } }, PLASTER)
	wallU(wa, 38, 1, 12, y0, y1, { { 7, 10, dh } }, PLASTER)
	wallU(wa, 40, 12, 23.5, y0, y1, { { 13, 16, dh } }, PLASTER) -- set back: a landing 4.2 deep at the stair top
	wallU(wa, 46, 12, 23.5, y0, y1, { { 19, 22, dh } }, PLASTER)
	-- the owner's office: a desk facing the door, a bookcase, a plant
	local ow = WB.model(m, "OwnersOffice")
	desk(ow, 7.5, 5.8, V(0, 0, 1), UPPER)
	R(ow, "Bookcase", 1, 6.2, 2.2, 9.8, UPPER, UPPER + 7.0, WALNUT)
	for k, c in ipairs({ rgb(122, 36, 58), rgb(40, 52, 92), rgb(184, 115, 51) }) do
		R(ow, "Books", 2.2, 6.4, 2.35, 9.6, UPPER + 1.0 + (k - 1) * 2.0, UPPER + 2.4 + (k - 1) * 2.0, deco(c))
	end
	Scene.place(ow, "HousePlant", CFrame.new(P(12.6, UPPER, 2.2)), 0.8)
	local ol = R(ow, "LightPanel", 6, 5.6, 9, 7.6, UCEIL - 0.08, UCEIL, NEON)
	light(ol, nil, 0.9, 22)
	-- the meeting room: the contracts table, a screen. (final corrections) Upholstered conference
	-- chairs (generated) in place of the gold banquet chairs: two each side of a walnut table for four
	-- (3.6 by 2.8) set across the room, so the chairs take the room's length and there is at least 2.5
	-- to walk round (the room is 8.7 wide). On the table: two leather portfolios with the copper spoon
	-- for the clients, menu samples for the hosts, a tasting-menu card. The screen in a slim frame.
	local mt = WB.model(m, "MeetingRoom")
	local mu, mv = 18.98, 7.6
	local tab = WB.model(mt, "MeetingTable")
	R(tab, "Top", mu - 1.8, mv - 1.4, mu + 1.8, mv + 1.4, UPPER + 2.42, UPPER + 2.6, WALNUT)
	R(tab, "Pedestal", mu - 1.0, mv - 0.25, mu + 1.0, mv + 0.25, UPPER + 0.12, UPPER + 2.42, WALNUT)
	R(tab, "Foot", mu - 1.35, mv - 0.6, mu + 1.35, mv + 0.6, UPPER, UPPER + 0.12, BLACK)
	for _, s in { -1, 1 } do
		for _, w in { -0.9, 0.9 } do
			local at = P(mu + w, UPPER, mv + s * 2.15)
			if not prop(mt, "CateringConferenceChair", at, V(0, 0, -s), nil, "soft") then
				prop(mt, "CateringChair", at, V(0, 0, -s), 0.92, "soft")
			end
		end
	end
	local ty = UPPER + 2.6
	local LEATHERW = { color = WINE.color, finish = { material = Enum.Material.Leather }, collide = false, shadow = false }
	for _, w in { -0.9, 0.9 } do
		local pf = WB.model(tab, "Portfolio") -- at the clients' places (north)
		R(pf, "Cover", mu + w - 0.36, mv - 1.25, mu + w + 0.36, mv - 0.3, ty, ty + 0.06, LEATHERW)
		WB.disc(pf, "Ring", P(mu + w, 0, mv - 0.95), 0.12, ty + 0.06, ty + 0.065, deco(COPPER.color, Enum.Material.Metal))
		WB.disc(pf, "Logo", P(mu + w, 0, mv - 0.95), 0.095, ty + 0.06, ty + 0.068, deco(CHARP.color))
		local ms = WB.model(tab, "MenuSample") -- at the hosts' places (south), the top of the page away from them
		R(ms, "Card", mu + w - 0.3, mv + 0.35, mu + w + 0.3, mv + 1.2, ty, ty + 0.012, deco(rgb(250, 246, 236)))
		R(ms, "Band", mu + w - 0.3, mv + 0.38, mu + w + 0.3, mv + 0.47, ty + 0.012, ty + 0.016, deco(WINE.color))
		for k = 0, 3 do R(ms, "Line", mu + w - 0.18, mv + 0.6 + k * 0.13, mu + w + 0.18, mv + 0.63 + k * 0.13, ty + 0.012, ty + 0.014, deco(rgb(150, 140, 130))) end
	end
	rod(tab, "Pen", P(mu + 1.4, ty + 0.03, mv - 1.15), P(mu + 1.4, ty + 0.03, mv - 0.5), 0.04, BLACK)
	local mc = WB.model(tab, "MenuCard") -- a folded card standing in the middle, its two leaves leaning together
	for _, s in { -1, 1 } do
		local leaf = Build.part(mc, "Leaf", V(0.62, 0.42, 0.012), CFrame.new(P(mu, ty + 0.203, mv + s * 0.054)) * CFrame.Angles(-s * 0.26, 0, 0), deco(rgb(250, 246, 236)))
		if s < 0 then text(leaf, Enum.NormalId.Front, "Tasting Menu", SERIF, WINE_TEXT, 60) end
	end
	-- a slim graphite frame round a dark glossy screen (switched off: the glass finish caught the sky and
	-- read bright blue), a small badge on the lower edge
	local tv = WB.model(mt, "Screen")
	R(tv, "Frame", 23.36, 4.4, 23.5, 10.0, UPPER + 2.2, UPPER + 5.4, { color = rgb(44, 45, 48), finish = Build.Finish.Metal })
	R(tv, "Glass", 23.34, 4.5, 23.36, 9.9, UPPER + 2.34, UPPER + 5.3, { color = rgb(16, 17, 20), finish = { material = PLAIN }, reflectance = 0.1, collide = false, shadow = false })
	R(tv, "Badge", 23.355, 7.1, 23.36, 7.3, UPPER + 2.25, UPPER + 2.29, deco(rgb(200, 202, 206), Enum.Material.Metal))
	-- events and sales: two desks by the windows, the mood board of colours and flowers
	local ev = WB.model(m, "EventsAndSales")
	desk(ev, 4.8, 21.5, V(-1, 0, 0), UPPER)
	desk(ev, 4.8, 30.5, V(-1, 0, 0), UPPER)
	local mb = station(WB.model(ev, "MoodBoard"), "MoodBoard", 1, "Office")
	R(mb, "Board", 11.78, 16, 11.85, 23, UPPER + 2.4, UPPER + 6.8, deco(rgb(196, 160, 116), Enum.Material.Wood))
	for k = 0, 5 do
		local v0 = 16.4 + (k % 3) * 2.2
		local yy = UPPER + 3.0 + math.floor(k / 3) * 2.0
		R(mb, "Swatch", 11.74, v0, 11.78, v0 + 1.8, yy, yy + 1.6, deco(LINENS[k + 1]))
	end
	local el = R(ev, "LightPanel", 5, 24.8, 8, 27.2, UCEIL - 0.08, UCEIL, NEON)
	light(el, nil, 0.9, 24)
	-- the head chef's office, its window over the kitchen
	local hc = WB.model(m, "HeadChef")
	desk(hc, 20.4, 19.5, V(1, 0, 0), UPPER)
	local menu = R(hc, "Menus", 12.15, 15.4, 12.2, 22.4, UPPER + 2.6, UPPER + 6.6, deco(rgb(40, 44, 42), Enum.Material.Slate))
	text(menu, Enum.NormalId.Right, "MENUS\nspring wedding · garden party\ncorporate lunch · kids' party", SCRIPT, CHALK, 40)
	-- the admin office: a desk, filing cabinets
	local ad = WB.model(m, "Admin")
	desk(ad, 6, 44.5, V(0, 0, 1), UPPER)
	for k = 0, 1 do R(ad, "FilingCabinet", 1, 39 + k * 1.8, 2.7, 40.6 + k * 1.8, UPPER, UPPER + 4.2, deco(rgb(120, 124, 130), Enum.Material.Metal)) end
	-- the archive: shelves of menus and samples
	local ar = WB.model(m, "Archive")
	R(ar, "Shelves", 12.3, 44.4, 18.6, 45.85, UPPER, UPPER + 6.6, WALNUT)
	for k, c in ipairs({ rgb(236, 228, 208), rgb(122, 36, 58), rgb(236, 228, 208) }) do
		R(ar, "Files", 12.5, 44.3, 18.4, 44.4, UPPER + 0.6 + (k - 1) * 2.0, UPPER + 1.8 + (k - 1) * 2.0, deco(c))
	end
	-- the kitchenette
	local kn = WB.model(m, "Kitchenette")
	R(kn, "Counter", 12.3, 51.6, 20.0, 53, UPPER, UPPER + 2.8, CABINET)
	R(kn, "CounterTop", 12.2, 51.5, 20.1, 53, UPPER + 2.8, UPPER + 3.0, MARBLE)
	R(kn, "Fridge", 21.0, 51.0, 23.4, 53, UPPER, UPPER + 6.2, STAIN)
	return m
end

-- (Gameplay's find, 2026-12-31) In the place, without rebuilding the kitchen: the dry store's old stock
-- blocks (and the one block of floor sacks) go to ServerStorage.GreyboxReplaced.CopperSpoonDryStore
-- and the new stock goes in. `which`: "walls" (the two wall shelvings), "floor", or nil for both. A
-- shelving that already has its Stock model (not the old Stock parts) is skipped.
function CS.dryStock(which)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local ds = workspace.Westbridge.CommercePark.CopperSpoon.Kitchen.DryStore
	local done = {}
	for _, sh in ds:GetChildren() do
		if sh:IsA("Model") and sh.Name == "Shelving" then
			local x = math.huge
			for _, p in sh:GetChildren() do
				if p:IsA("BasePart") then x = math.min(x, p.Position.X - p.Size.X / 2) end
			end
			for i, s in DRY do
				local want = which == nil or which == "walls"
				if want and math.abs(x - X(s[1])) < 0.05 and not sh:FindFirstChildWhichIsA("Model") then
					for _, p in sh:GetChildren() do
						if p:IsA("BasePart") and p.Name == "Stock" then WB.setAside(p, "CopperSpoonDryStore") end
					end
					dryStock(WB.model(sh, "Stock"), i)
					table.insert(done, "shelving " .. i)
				end
			end
		end
	end
	if which == nil or which == "floor" then
		local old = ds:FindFirstChild("FlourSacks")
		if old and old:IsA("BasePart") then
			WB.setAside(old, "CopperSpoonDryStore")
			drySacks(ds)
			table.insert(done, "floor sacks")
		end
	end
	return "the dry store's stock: " .. (#done > 0 and table.concat(done, ", ") or "nothing to do")
end

-- (Julie, 2026-12-31) In the place: the dry store's middle shelving (its ends at u 39.4..40.8), with
-- whatever stock it has, goes to ServerStorage.GreyboxReplaced.CopperSpoonDryStore. Run once; it skips
-- if the middle shelving is already gone.
function CS.dryMiddleOut()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local ds = workspace.Westbridge.CommercePark.CopperSpoon.Kitchen.DryStore
	for _, sh in ds:GetChildren() do
		if sh:IsA("Model") and sh.Name == "Shelving" then
			local x = math.huge
			for _, p in sh:GetChildren() do
				if p:IsA("BasePart") then x = math.min(x, p.Position.X - p.Size.X / 2) end
			end
			if math.abs(x - X(39.4)) < 0.05 then
				local n = 0
				for _, d in sh:GetDescendants() do
					if d:IsA("BasePart") then n += 1 end
				end
				WB.setAside(sh, "CopperSpoonDryStore")
				return string.format("the dry store's middle shelving set aside (%d parts)", n)
			end
		end
	end
	return "the dry store's middle shelving: already gone"
end

-- (QA, 2026-12-31) In the place: each wall shelving in the dry store gets its ClimbGuard (CLIMB_GUARD)
-- and the goods on its boards stop colliding; so does the floor's stack of sacks (SACK_STACK). Nothing
-- is moved or removed. Whatever already has its guard is skipped.
function CS.dryGuards()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local ds = workspace.Westbridge.CommercePark.CopperSpoon.Kitchen.DryStore
	local done = {}
	for _, sh in ds:GetChildren() do
		if sh:IsA("Model") and sh.Name == "Shelving" and not sh:FindFirstChild("ClimbGuard") then
			local x = math.huge
			for _, p in sh:GetChildren() do
				if p:IsA("BasePart") then x = math.min(x, p.Position.X - p.Size.X / 2) end
			end
			for i, s in DRY do
				if math.abs(x - X(s[1])) < 0.05 then
					local n = 0
					local stock = sh:FindFirstChild("Stock")
					for _, p in stock and stock:GetDescendants() or {} do
						if p:IsA("BasePart") and p.CanCollide then
							p.CanCollide = false
							n += 1
						end
					end
					R(sh, "ClimbGuard", s[1], s[2], s[3], s[4], FLOOR, DECK0, CLIMB_GUARD)
					table.insert(done, string.format("shelving %d (%d goods)", i, n))
				end
			end
		end
	end
	local fs = ds:FindFirstChild("FlourSacks")
	if fs and fs:IsA("Model") and not fs:FindFirstChild("ClimbGuard") then
		local n = 0
		for _, p in fs:GetDescendants() do
			if p:IsA("BasePart") and p.Name == "Sack" and p.CanCollide then
				p.CanCollide = false
				n += 1
			end
		end
		local s = SACK_STACK
		R(fs, "ClimbGuard", s[1], s[2], s[3], s[4], FLOOR, s[5], CLIMB_GUARD)
		table.insert(done, string.format("floor sacks (%d sacks)", n))
	end
	return "the dry store's guards: " .. (#done > 0 and table.concat(done, ", ") or "nothing to do")
end

local SECTIONS = {
	Site = CS.site,
	Shell = CS.shell,
	Service = CS.service,
	FrontHouse = CS.frontHouse,
	Kitchen = CS.kitchen,
	Upstairs = CS.upstairs,
}

function CS.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	local m = f()
	return m, WB.finish(m)
end

CS.B, CS.COURT, CS.VANS = B, COURT, VANS
return CS
