--!nocheck
-- (Milestone 12.3f) Harvest Foods: wholesale food distribution on plot 31 (the Service Road, the
-- middle plot row, behind WB Produce). A food-service distributor supplying restaurants, caterers
-- and the market with dry goods, chilled and frozen food, with its own identity (12.3 review: every
-- Commerce Park business has its own name, architecture and colours):
--   a warehouse in charcoal ribbed metal over a red brick base, a deep navy band with the name and
--   the gold ear of wheat (the brand mark, Julie's choice A), a north-light sawtooth roof; a two-storey red brick office block with
--   limestone keystone lintels, its entrance and will-call counter facing the car park; four truck
--   docks in a truck well off the Service Road (dock 3 for the cold store) and a ground-level fleet
--   door; a fenced refrigeration yard behind.
--   Site      the truck well (the ground and the apron cut round it), the service walk, bin pad and
--             refrigeration yard behind, the staff walk, bike pad and planting in front, signs.
--   Shell     walls with their openings, the brick base and its cap, the navy band, roofs and the
--             sawtooth clerestories, the office block's brick, windows, entrance portal and signs.
--   Docks     shelters, bumpers, levelers, doors and strip curtains, numbers, signals, dock lights,
--             the dock canopy, and the fleet door.
--   Interior  dry-goods racking (aisles 13 wide), the freezer and cooler, dock staging lanes, the
--             order-assembly lane, a forklift bay and the fleet bay, high-bay lights; the office
--             block's lobby, will-call counter and reception, the offices upstairs; service points.
-- Built to the Commerce Park warehouse standard (CPKit) so forklift work can come later. Step-free:
-- the floor is level with the walkway (0.8); trucks drop into the well (dock height 3.8). Game
-- safety: no JobType attribute anywhere; the ServicePoints use the new, inert PlaceId
-- "KeystoneFoods". Grind Line Test ONLY; see README.md: Keystone.build("Site"), then Shell, Docks,
-- Interior. Site must run after CommercePark Aprons (it cuts the apron and the ground round the well).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit) -- the shared Commerce Park kit
local Emblem = require(script.Parent.HarvestEmblem) -- the brand mark's blocks

local KF = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light

-- plan (north is -Z): the warehouse, the office block in its south-west corner, the truck well east
local B = { x0 = -552, x1 = -452, z0 = -642, z1 = -566 }
local FRONT = { x0 = -552, x1 = -520, z0 = -596, z1 = -566 }
local WELL = { x0 = -452, x1 = -412, z0 = -642, z1 = -587, pad = -3.0, base = -3.4, rampAt = -432 }
local DOCKS = { -634, -621, -608, -595 } -- dock door centres (z) on the east face, 9 wide
local DOCK_LABEL = { "DRY", "DRY", "COLD", "DRY" } -- dock 3 lines up with aisle 2 and the cold store
local FLEET = { z0 = -583, z1 = -571 } -- the ground-level fleet door, 12 wide
-- (2026-12-17, correction K5, approved 2026-12-18) the cold store's walls raised from 16.0 to 22.8 (its
-- ceiling 22.8..23.4, under the roof steel at 24.0), so a forklift's mast clears its top beam by 8.5
-- and the evaporators hang 8.7 over it; only its own inside walls and linings: the building's walls,
-- cladding and window band are unchanged
local COLD = { x0 = -551, x1 = -521, z0 = -641, z1 = -611, split = -536, h = 22.8 } -- freezer | cooler
local FLOOR = 0.8 -- level with the walkway
local TOP = 28.0 -- the warehouse parapet
local BRICK_TOP = 10.0 -- the red brick base
local BAND_Y = 24.4 -- the navy band, to the parapet
local SLAB = 27.0 -- the roof's top; the sawtooth teeth stand on it
local TOOTH_H = 5.4
local FTOP = 19.6 -- the office block's parapet
local APRON_Y = 0.2
local LB = { 17.0, 20.4 } -- the daylight bands' bottom and top

local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local SANS = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local WHITE_TEXT = rgb(248, 246, 238)
local NAVY_TEXT = rgb(30, 48, 90)

local BRICK = { color = rgb(190, 116, 96), finish = Build.Finish.Brick } -- a fine red brick (GL_FoundationBrick)
local CLAD = { color = rgb(122, 128, 136), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } } -- charcoal ribbed metal
local NAVY = { color = rgb(42, 66, 120) } -- the brand's navy
local NAVYM = { color = rgb(36, 56, 100), finish = Build.Finish.Metal } -- canopies, fascias, jambs
local GOLD = { color = rgb(214, 168, 60), reflectance = 0.12 } -- the keystone
local CAP = { color = rgb(214, 208, 196), finish = { material = Enum.Material.Limestone } } -- caps, sills, lintels
local BRONZE = { color = rgb(58, 52, 46), finish = Build.Finish.Metal } -- window frames
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } }
local FLOORC = { color = rgb(120, 128, 140), finish = { material = Enum.Material.Concrete }, reflectance = 0.04 }
local ROOF = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local GLASS = { color = rgb(150, 178, 186), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.12 }
local TINT = { color = rgb(70, 92, 104), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.25 }
local DAYLIGHT = { color = rgb(176, 200, 210), finish = Build.Finish.Glass, transparency = 0.4, reflectance = 0.15 } -- the daylight bands
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SHELTER = { color = RUBBER.color, finish = RUBBER.finish, collide = false } -- dock shelters: soft curtains a truck backs into
local SAFETY = { color = rgb(234, 188, 34) }
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local JOINT = { color = rgb(198, 202, 200), finish = Build.Finish.Metal, shadow = false }
local UPRIGHT = { color = rgb(92, 96, 104), finish = Build.Finish.Metal } -- rack uprights
local BEAM = { color = rgb(226, 112, 32) } -- rack beams
local PALLET = { color = rgb(176, 138, 92), finish = Build.Finish.Wood }
local WOOD = { color = rgb(150, 108, 70), finish = Build.Finish.Wood }
local INWALL = { color = rgb(236, 234, 228), finish = Build.Finish.Plaster }
local INSUL = { color = rgb(236, 240, 242), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } } -- the cold store's insulated panels (profiled steel faces)
local FABRIC = { color = rgb(46, 62, 98), finish = Build.Finish.Fabric }
local MESH = { color = rgb(70, 74, 78), finish = Build.Finish.Metal, transparency = 0.7 }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 244, 224), finish = { material = Enum.Material.Neon }, shadow = false }
-- printed Harvest cartons and stretch-wrapped loads (MaterialService GL_KF*, shared by every load)
local function carton(variant)
	return { color = rgb(255, 255, 255), finish = { material = Enum.Material.Cardboard, variant = variant } }
end
local WRAPPED = { color = rgb(240, 232, 218), finish = { material = Enum.Material.Plastic, variant = "GL_KFWrapped" } }
local LOADS = { carton("GL_KFTomatoes"), carton("GL_KFFlour"), carton("GL_KFRice"), carton("GL_KFPasta"), carton("GL_KFOil"), WRAPPED, WRAPPED }
-- frozen and chilled loads: the same stretch-wrapped printed cartons, with a cool frosted tint
local COLD_LOADS = {
	{ color = rgb(224, 234, 246), finish = { material = Enum.Material.Plastic, variant = "GL_KFWrapped" } },
	{ color = rgb(206, 222, 240), finish = { material = Enum.Material.Plastic, variant = "GL_KFWrapped" } },
	WRAPPED,
}
-- the cooler also holds chilled produce bought from WB Produce, in its printed cartons
local COOLER_LOADS = { carton("GL_CartonLettuce"), carton("GL_CartonTomatoes"), carton("GL_CartonApples"), COLD_LOADS[1] }
-- (2026-12-17, corrections K4 and K6, approved 2026-12-18) the top load level taken off: the top beam
-- at 13.2, 10.7 under the high-bay lenses and 11.6 under the roof joists (at 19.4 it was 4.5 and 5.4)
local LEVELS = { FLOOR, 7.0, 13.2 } -- the bottoms of the loads: the floor, then two beam levels
local COLD_LEVELS = { FLOOR, 6.0, 11.2 }

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("KeystoneFoods") or Build.model(cp, "KeystoneFoods", {
		Business = "Harvest Foods",
		Site = 31,
		SiteName = "Wholesale food distribution",
		PlannedJobType = "FoodDistribution", -- inert until a later milestone (never JobType)
		PlannedAddress = "The Service Road, behind WB Produce",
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

-- One warehouse face: red brick to BRICK_TOP, ribbed cladding above (base = false: cladding only).
local function face(parent, runsX, a0, a1, t0, t1, holes, base)
	if base == false then
		wall(parent, "Cladding", runsX, a0, a1, t0, t1, 0, TOP, holes, CLAD)
	else
		wall(parent, "Brick", runsX, a0, a1, t0, t1, 0, BRICK_TOP, holes, BRICK)
		wall(parent, "Cladding", runsX, a0, a1, t0, t1, BRICK_TOP, TOP, holes, CLAD)
	end
end

-- A face's trim: the limestone cap on the brick base, the navy band and the metal coping.
-- f = { runsX, a0, a1, t, out, holes, noCap }
local function skin(parent, f)
	if not f.noCap then
		for _, s in runs(f.a0, f.a1, f.holes, BRICK_TOP + 0.2) do onFace(parent, f, "BrickCap", s[1], s[2], BRICK_TOP, BRICK_TOP + 0.4, 0, 0.3, CAP) end
	end
	onFace(parent, f, "Band", f.a0 - 0.2, f.a1 + 0.2, BAND_Y, TOP, 0, 0.2, NAVY)
	onFace(parent, f, "Coping", f.a0 - 0.2, f.a1 + 0.2, TOP, TOP + 0.3, -1, 0.35, METAL)
end

-- Glazing in a wall opening: the pane 0.5 in from the face, a bronze frame, a limestone sill
-- (windows), a mullion in wide ones. door = frame only.
local function glazing(parent, f, a0, a1, y0, y1, look, door)
	if not door then onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, look) end
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, BRONZE)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, BRONZE)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, BRONZE)
	if not door then
		onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, BRONZE)
		onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.35, y0, -0.7, 0.25, CAP)
		if a1 - a0 > 5 then
			local mid = (a0 + a1) / 2
			onFace(parent, f, "Mullion", mid - 0.12, mid + 0.12, y0, y1, -0.7, -0.3, BRONZE)
		end
	end
end

-- A window with the office block's limestone lintel and its keystone.
local function window(parent, f, h, look)
	glazing(parent, f, h[1], h[2], h[3], h[4], look)
	onFace(parent, f, "Lintel", h[1] - 0.5, h[2] + 0.5, h[4], h[4] + 0.9, 0, 0.2, CAP)
	local mid = (h[1] + h[2]) / 2
	onFace(parent, f, "Keystone", mid - 0.45, mid + 0.45, h[4] - 0.2, h[4] + 1.2, 0, 0.35, CAP)
end

-- The brand mark (Julie chose A, 2026-12-19, picture 33): a single gold ear of wheat, the blocks of
-- HarvestEmblem.luau laid flat on a wall facing `n` (a unit vector out of the wall), `right` along the
-- wall to the viewer's right; centre `at` on the wall's face, `h` the mark's height and `depth` how far
-- it stands out. (Until then it was a gold keystone, kept from the old name, Keystone Foods: `_w` is
-- that keystone's width, unused now, so the six calls keep their numbers.) The blocks stand out
-- 0, 0.02 or 0.04 less in turn, so where grains overlap their faces never fight.
local EAR = Emblem.DESIGNS[1]
assert(EAR.key == "Ear", "Harvest Foods: HarvestEmblem's first design isn't the ear")
local function emblem(parent, at, n, right, _w, h, depth, look)
	local m = WB.model(parent, "Emblem", { Design = EAR.key })
	look = look or GOLD
	local up = V(0, 1, 0)
	local s = h / Emblem.HEIGHT
	for i, b in EAR.blocks do
		local a = math.rad(b.a)
		local bx = right * math.cos(a) + up * math.sin(a) -- the block's width, turned a anticlockwise as seen
		local by = up * math.cos(a) - right * math.sin(a)
		local d = math.max(depth - 0.02 * (i % 3), 0.05)
		local pos = at + right * (b.u * s) + up * (b.v * s) + n * (d / 2)
		Build.part(m, b.name, V(b.w * s, b.h * s, d), CFrame.fromMatrix(pos, bx, by, n), look)
	end
	return m
end

local function bollard(parent, x, z, y)
	return K.bollard(parent, x, z, y)
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function KF.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/31 Wholesale food distribution"), "CommercePark")
	local wb = workspace:FindFirstChild("Westbridge")
	local cut = K.cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Keystone truck well")
	local cp = wb and wb:FindFirstChild("CommercePark")
	cut += K.cutOut(cp and cp:FindFirstChild("Aprons"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Keystone truck well")
	m:SetAttribute("PartsCut", cut)
	-- the truck well: a level pad at the docks, a ramp up to the apron, retaining walls with rails
	local w = WB.model(m, "TruckWell")
	WB.rect(w, "Pad", WELL.x0, WELL.z0 + 1, WELL.rampAt, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.rampAt, WELL.z0 + 1, WELL.x1, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	Build.part(w, "Ramp", V(WELL.z1 - WELL.z0 - 2, APRON_Y - WELL.pad, WELL.x1 - WELL.rampAt), CFrame.new((WELL.rampAt + WELL.x1) / 2, (WELL.pad + APRON_Y) / 2, (WELL.z0 + WELL.z1) / 2) * CFrame.Angles(0, math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	WB.rect(w, "DockFace", B.x1 - 1, WELL.z0 + 1, B.x1 + 0.04, WELL.z1 - 1, WELL.base, 0, CONCRETE)
	WB.rect(w, "Drain", WELL.x0 + 2, WELL.z0 + 3, WELL.x0 + 2.8, WELL.z1 - 3, WELL.pad, WELL.pad + 0.03, DARK)
	for k = 1, #DOCKS - 1 do -- lane lines between the docks
		local z = (DOCKS[k] + DOCKS[k + 1]) / 2
		WB.rect(w, "LaneLine", WELL.x0 + 1, z - 0.15, WELL.rampAt, z + 0.15, WELL.pad, WELL.pad + 0.02, L.yellow)
	end
	for _, z in { WELL.z0, WELL.z1 - 1 } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, APRON_Y, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, WELL.x1, z + 1, APRON_Y, APRON_Y + 0.04, L.yellow)
		for x = WELL.x0 + 2, WELL.x1 - 2, 8 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, APRON_Y, APRON_Y + 3.6, SAFETY)
		end
		for _, y in { 2.0, 3.6 } do
			WB.rect(w, "Rail", WELL.x0 + 2, z + 0.35, WELL.x1 - 2, z + 0.65, APRON_Y + y - 0.15, APRON_Y + y + 0.15, SAFETY)
		end
	end
	WB.noGrass(w, WELL.x0, WELL.z0, WELL.x1, WELL.z1)
	-- behind the building: the raised service walk from the car-park walkway to the apron, with a ramp
	-- down; a bin pad with a navy dumpster and empty pallets; wall lights over the rear doors
	local rear = WB.model(m, "Rear")
	WB.rect(rear, "ServiceWalk", B.x0, -646, B.x1, B.z0, 0, FLOOR, L.walk)
	Build.part(rear, "Ramp", V(4, FLOOR - APRON_Y, 4), CFrame.new(B.x1 + 2, APRON_Y + (FLOOR - APRON_Y) / 2, -644) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	WB.rect(rear, "BinPad", -470, -650, B.x1, -646, 0, FLOOR, L.walk)
	WB.rect(rear, "Dumpster", -468, -649.7, -462, -647.3, FLOOR + 0.4, FLOOR + 4.2, { color = NAVYM.color, finish = Build.Finish.Metal })
	WB.rect(rear, "DumpsterLid", -468.1, -649.8, -461.9, -647.2, FLOOR + 4.2, FLOOR + 4.4, { color = rgb(30, 30, 32) })
	for _, x in { -467.4, -462.6 } do WB.rect(rear, "Caster", x - 0.3, -648.8, x + 0.3, -648.2, FLOOR, FLOOR + 0.4, DARK) end
	K.palletStack(rear, CFrame.new(-456, FLOOR, -648), 5)
	WB.noGrass(rear, B.x0, -650, B.x1, B.z0)
	for _, p in { { true, -518.5, B.z0 }, { false, -604.5, B.x0 } } do
		local f = { runsX = p[1], t = p[3], out = -1 }
		onFace(rear, f, "WallLight", p[2] - 0.5, p[2] + 0.5, 11.2, 11.9, 0, 0.6, DARK)
		local lens = onFace(rear, f, "WallLightLens", p[2] - 0.4, p[2] + 0.4, 11.15, 11.2, 0.05, 0.55, NEON)
		light(lens, Enum.NormalId.Bottom, 1, 14)
		lens:AddTag("WestbridgeNightLight")
	end
	-- the refrigeration yard (the freezer and cooler's plant) behind the cold store: a concrete pad,
	-- two condensers with fans, insulated pipes over the walk into the wall, a mesh fence and gate
	local yard = WB.model(m, "RefrigerationYard")
	WB.rect(yard, "Pad", -550, -653, -526, -646, 0, 0.4, CONCRETE)
	for _, x in { -544, -532 } do
		WB.rect(yard, "Condenser", x - 4, -652, x + 4, -647.6, 0.4, 4.6, METAL)
		WB.rect(yard, "Louvres", x - 3.6, -647.65, x + 3.6, -647.5, 0.9, 4.1, DARK)
		for _, dx in { -2, 2 } do
			Build.part(yard, "Fan", V(0.3, 3.2, 3.2), CFrame.new(x + dx, 4.7, -649.8) * CFrame.Angles(0, 0, math.pi / 2), { color = DARK.color, finish = DARK.finish, shape = Enum.PartType.Cylinder })
		end
		WB.rect(yard, "Pipe", x - 0.4, -648.2, x + 0.4, -647.4, 4.6, 8.6, RUBBER)
		WB.rect(yard, "Pipe", x - 0.4, -648.2, x + 0.4, B.z0, 8.0, 8.6, RUBBER)
	end
	for _, s in { { -550, -653, -526, -652.9 }, { -550.1, -653, -550, -646 }, { -526, -653, -525.9, -646 }, { -550, -646.1, -540, -646 }, { -536, -646.1, -526, -646 } } do
		WB.rect(yard, "Fence", s[1], s[2], s[3], s[4], 0.4, 7.4, MESH)
	end
	for _, p in { { -550, -653 }, { -538, -653 }, { -526, -653 }, { -550, -646 }, { -540, -646 }, { -536, -646 }, { -526, -646 } } do
		WB.rect(yard, "FencePost", p[1] - 0.15, p[2] - 0.15, p[1] + 0.15, p[2] + 0.15, 0.4, 7.6, DARK)
	end
	WB.rect(yard, "Gate", -539.9, -646.3, -536.1, -646.2, 0.6, 7.2, MESH)
	WB.noGrass(yard, -550, -653, -526, -646)
	-- the north planting strip: small oaks with catmint and phlox, a low boxwood row
	local pr = Random.new(131)
	local nb = WB.model(m, "NorthBed")
	WB.rect(nb, "Mulch", -522, -655, -474, -650, 0, 0.1, L.mulch)
	WB.noGrass(nb, -522, -655, -474, -650)
	for x = -520.5, -475.5, 3.2 do
		Scene.place(nb, "Boxwood", CFrame.new(x, 0.1, -650.9) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(0.75, 0.9))
	end
	for i, x in { -512, -498, -484 } do
		WB.tree(nb, "StoreOak", x, -653, 0.55, 600 + i, 0.1)
		for _, d in { { -2.6, "ParkCatmint" }, { 2.6, "ParkPhlox" } } do
			Scene.place(nb, d[2], CFrame.new(x + d[1], 0.1, -653.4) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), 1)
		end
	end
	-- in front: the bike pad by the car-park walkway, the staff walk to the apron, planting under the
	-- office windows and along the warehouse, two small maples
	local fr = WB.model(m, "Front")
	WB.rect(fr, "BikePad", B.x0, B.z1, -538, -560, 0, FLOOR, L.pavers)
	WB.noGrass(fr, B.x0, B.z1, -538, -560)
	for i = 0, 3 do K.bikeHoop(fr, V(-550 + i * 3, FLOOR, -562.6)) end
	K.bike(fr, "Bicycle", V(-549.2, FLOOR, -562.6), true)
	WB.bench(fr, V(-540, FLOOR, -561.2), V(-540, FLOOR, -540)) -- looking south over the planting
	WB.rect(fr, "StaffWalk", -491, B.z1, B.x1, -562.6, 0, FLOOR, L.walk)
	WB.noGrass(fr, -491, B.z1, B.x1, -562.6)
	Build.part(fr, "Ramp", V(3.4, FLOOR - APRON_Y, 4), CFrame.new(B.x1 + 2, APRON_Y + (FLOOR - APRON_Y) / 2, -564.3) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	local beds = {
		{ -537, -521, { { "Boxwood", 0.8 }, { "ParkHydrangea", 0.9 } } }, -- under the office windows
		{ -517, -493, { { "ParkGrass", 0.8 }, { "Boxwood", 0.75 }, { "ParkSalvia", 1.0 } } }, -- along the warehouse
	}
	for _, bd in beds do
		WB.rect(fr, "BedCurb", bd[1], B.z1, bd[2], B.z1 + 2.6, 0, 0.5, CAP)
		WB.rect(fr, "BedSoil", bd[1] + 0.3, B.z1, bd[2] - 0.3, B.z1 + 2.3, 0.5, 0.55, L.mulch)
		WB.noGrass(fr, bd[1], B.z1, bd[2], B.z1 + 2.6)
		local k = 0
		for x = bd[1] + 1.4, bd[2] - 1.2, 2.4 do
			k += 1
			local p = bd[3][(k - 1) % #bd[3] + 1]
			Scene.place(fr, p[1], CFrame.new(x, 0.55, B.z1 + 1.2) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), p[2] * pr:NextNumber(0.9, 1.1))
		end
	end
	for i, t in { { -505, 0.45 }, { -470, 0.39 } } do WB.tree(fr, "StoreMaple", t[1], -559.5, t[2], 640 + i, 0) end -- crowns clear of the south wall (z -566)
	-- direction signs on the apron, for drivers coming up the Service Road
	local function postSign(at, text)
		-- (Julie's playtest 2026-12-20, section 5) the board is a little thicker than the posts (0.3 to
		-- their 0.24), so they sit inside it, and they stop 0.1 under its top: nothing of a post shows
		-- across either face or above, only below the board
		local s = WB.model(fr, "DirectionSign")
		for _, dz in { -1.6, 1.6 } do
			WB.rect(s, "Post", at.X - 0.12, at.Z + dz - 0.12, at.X + 0.12, at.Z + dz + 0.12, APRON_Y, APRON_Y + 5.9, DARK)
		end
		local b = WB.rect(s, "Board", at.X - 0.15, at.Z - 2.2, at.X + 0.15, at.Z + 2.2, APRON_Y + 3.6, APRON_Y + 6.0, NAVY)
		WB.signText(b, Enum.NormalId.Right, text, SANS, WHITE_TEXT, 40)
		WB.signText(b, Enum.NormalId.Left, text, SANS, WHITE_TEXT, 40)
	end
	postSign(V(WELL.x1 - 2.5, 0, WELL.z0 - 3.5), "RECEIVING\nDocks 1-4")
	postSign(V(WELL.x1 - 2.5, 0, FLEET.z1 + 7), "HARVEST FLEET\nGround-level door")
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------
function KF.shell()
	local m = section("Shell")
	WB.rect(m, "Floor", B.x0, B.z0, B.x1, B.z1, 0, FLOOR, FLOORC)
	WB.noGrass(m, B.x0 - 1, B.z0 - 1, B.x1 + 1, B.z1 + 1)
	-- the warehouse: brick base, ribbed cladding, daylight bands, the roof
	local wh = WB.model(m, "Warehouse")
	local northHoles = { { -520, -517, FLOOR, 8.8 }, { -512, -462, LB[1], LB[2] } }
	local westHoles = { { -606, -603, FLOOR, 8.8 }, { -636, -612, LB[1], LB[2] } }
	local dockHoles, shelterHoles = {}, {}
	for _, c in DOCKS do
		table.insert(dockHoles, { c - 4.5, c + 4.5, FLOOR, 10.8 })
		table.insert(shelterHoles, { c - 5.7, c + 5.7, FLOOR, 12.8 })
	end
	local eastHoles = table.clone(dockHoles)
	table.insert(eastHoles, { FLEET.z0, FLEET.z1, FLOOR, 12.8 })
	local southHoles = { { -488, -485, FLOOR, 8.8 }, { -512, -462, LB[1], LB[2] } }
	local behindHoles = { { -530, -526, FLOOR, 8.8 }, { -548, -540, 12.4, 16.4 } } -- the office block's north wall
	local sideHoles = { { -572, -568, FLOOR, 8.8 } } -- the office block's east wall, to the walkway
	face(wh, true, B.x0, B.x1, B.z0, B.z0 + 1, northHoles)
	face(wh, false, B.z0 + 1, FRONT.z0, B.x0, B.x0 + 1, westHoles)
	face(wh, false, B.z0 + 1, B.z1, B.x1 - 1, B.x1, eastHoles)
	face(wh, true, FRONT.x1, B.x1 - 1, B.z1 - 1, B.z1, southHoles)
	face(wh, true, B.x0 + 1, FRONT.x1, FRONT.z0 - 1, FRONT.z0, behindHoles, false)
	face(wh, false, FRONT.z0, B.z1, FRONT.x1 - 1, FRONT.x1, sideHoles, false)
	WB.rect(wh, "Roof", B.x0, B.z0, B.x1, FRONT.z0, SLAB - 0.8, SLAB, ROOF)
	WB.rect(wh, "Roof", FRONT.x1, FRONT.z0, B.x1, B.z1, SLAB - 0.8, SLAB, ROOF)
	-- the daylight bands: translucent glazing in dark frames, a mullion about every 4.5
	for _, b in { { true, -512, -462, B.z0, -1 }, { false, -636, -612, B.x0, -1 }, { true, -512, -462, B.z1, 1 } } do
		local f = { runsX = b[1], t = b[4], out = b[5] }
		onFace(wh, f, "LightBand", b[2], b[3], LB[1], LB[2], -0.6, -0.4, DAYLIGHT)
		onFace(wh, f, "BandFrame", b[2], b[3], LB[1], LB[1] + 0.25, -0.7, 0.05, DARK)
		onFace(wh, f, "BandFrame", b[2], b[3], LB[2] - 0.25, LB[2], -0.7, 0.05, DARK)
		local n = math.floor((b[3] - b[2]) / 4.5 + 0.5)
		for k = 0, n do
			local a = b[2] + k * (b[3] - b[2]) / n
			onFace(wh, f, "BandMullion", a - 0.1, a + 0.1, LB[1], LB[2], -0.7, 0.05, DARK)
		end
	end
	WB.rect(wh, "OfficeWindow", -548, FRONT.z0 - 0.6, -540, FRONT.z0 - 0.4, 12.4, 16.4, GLASS)
	-- staff doors (closed), each with a small navy canopy
	for _, d in { { true, -520, -517, B.z0, -1 }, { false, -606, -603, B.x0, -1 }, { true, -488, -485, B.z1, 1 } } do
		local f = { runsX = d[1], t = d[4], out = d[5] }
		onFace(wh, f, "StaffDoor", d[2], d[3], FLOOR, 8.8, -0.6, -0.4, { color = rgb(96, 104, 116), finish = Build.Finish.Metal })
		onFace(wh, f, "DoorFrame", d[2] - 0.25, d[3] + 0.25, 8.8, 9.1, -0.1, 0.1, NAVYM)
		onFace(wh, f, "DoorCanopy", d[2] - 1, d[3] + 1, 10.6, 10.9, 0, 2.2, NAVYM)
	end
	-- the trim: brick caps, the navy band and coping; corner trims
	local sk = WB.model(m, "Skin")
	skin(sk, { runsX = true, a0 = B.x0, a1 = B.x1, t = B.z0, out = -1, holes = northHoles })
	skin(sk, { runsX = false, a0 = B.z0, a1 = FRONT.z0, t = B.x0, out = -1, holes = westHoles })
	skin(sk, { runsX = false, a0 = B.z0, a1 = WELL.z1, t = B.x1, out = 1, holes = shelterHoles, noCap = true })
	skin(sk, { runsX = false, a0 = WELL.z1, a1 = B.z1, t = B.x1, out = 1, holes = { { FLEET.z0, FLEET.z1, FLOOR, 12.8 } } })
	skin(sk, { runsX = true, a0 = FRONT.x1, a1 = B.x1, t = B.z1, out = 1, holes = southHoles })
	skin(sk, { runsX = true, a0 = B.x0, a1 = FRONT.x1, t = FRONT.z0, out = 1, noCap = true })
	skin(sk, { runsX = false, a0 = FRONT.z0, a1 = B.z1, t = FRONT.x1 - 1, out = -1, noCap = true })
	for _, c in { { B.x0, B.z0 }, { B.x1, B.z0 }, { B.x1, B.z1 } } do
		WB.rect(sk, "CornerTrim", c[1] - 0.35, c[2] - 0.35, c[1] + 0.35, c[2] + 0.35, BRICK_TOP + 0.4, BAND_Y, METAL)
	end
	for _, p in { { -552.6, -639.5 }, { B.x1, -568 } } do -- downpipes, near the corners: clear of the lettering and the docks
		WB.rect(sk, "Downpipe", p[1], p[2] - 0.3, p[1] + 0.6, p[2] + 0.3, 0, TOP - 1, METAL)
	end
	for _, x in { -536, -476 } do WB.rect(sk, "Downpipe", x - 0.3, B.z0 - 0.6, x + 0.3, B.z0, 0, TOP - 1, METAL) end
	-- the sawtooth roof: five north-light teeth on the slab, glazed on their north faces
	local rt = WB.model(m, "Sawtooth")
	local teeth = {
		{ B.x0 + 1, B.x1 - 1, -641, -626 }, { B.x0 + 1, B.x1 - 1, -626, -611 }, { B.x0 + 1, B.x1 - 1, -611, -596 },
		{ FRONT.x1 + 1, B.x1 - 1, -596, -581.5 }, { FRONT.x1 + 1, B.x1 - 1, -581.5, -567 },
	}
	for _, t in teeth do
		local x0, x1, z0, z1 = t[1], t[2], t[3], t[4]
		Build.part(rt, "Tooth", V(x1 - x0, TOOTH_H, z1 - z0), CFrame.new((x0 + x1) / 2, SLAB + TOOTH_H / 2, (z0 + z1) / 2) * CFrame.Angles(0, math.pi, 0), { class = "WedgePart", color = ROOF.color, finish = ROOF.finish })
		WB.rect(rt, "Clerestory", x0, z0 - 0.14, x1, z0 - 0.04, SLAB + 0.3, SLAB + TOOTH_H - 0.3, TINT)
		WB.rect(rt, "Rail", x0, z0 - 0.3, x1, z0, SLAB, SLAB + 0.3, DARK)
		WB.rect(rt, "Rail", x0, z0 - 0.3, x1, z0, SLAB + TOOTH_H - 0.3, SLAB + TOOTH_H, DARK)
		for x = x0 + 12.5, x1 - 4, 12.5 do
			WB.rect(rt, "Mullion", x - 0.15, z0 - 0.3, x + 0.15, z0, SLAB + 0.3, SLAB + TOOTH_H - 0.3, DARK)
		end
	end
	-- the brand on the warehouse band: east over the docks, west to the car park
	local signs = WB.model(m, "Signs")
	local function letters(x0, z0, x1, z1, y0, y1, face, text, pps)
		WB.signText(WB.rect(signs, "Letters", x0, z0, x1, z1, y0, y1, GHOST), face, text, SERIF, WHITE_TEXT, pps or 24)
	end
	letters(B.x1 + 0.22, -632, B.x1 + 0.24, -601, BAND_Y + 0.5, TOP - 0.5, Enum.NormalId.Right, "HARVEST FOODS") -- reads south to north, after the ear of wheat
	emblem(signs, V(B.x1 + 0.2, BAND_Y + 1.8, -597.5), V(1, 0, 0), V(0, 0, -1), 2.6, 2.9, 0.4)
	letters(B.x0 - 0.24, -631, B.x0 - 0.22, -600, BAND_Y + 0.5, TOP - 0.5, Enum.NormalId.Left, "HARVEST FOODS") -- reads north to south, after the ear of wheat
	emblem(signs, V(B.x0 - 0.2, BAND_Y + 1.8, -635), V(-1, 0, 0), V(0, 0, 1), 2.6, 2.9, 0.4)
	-- and on the north face, to the Maple Creek Trail: reads east to west, after the ear of wheat
	letters(-517.5, B.z0 - 0.24, -486.5, B.z0 - 0.22, BAND_Y + 0.5, TOP - 0.5, Enum.NormalId.Front, "HARVEST FOODS")
	emblem(signs, V(-482.5, BAND_Y + 1.8, B.z0 - 0.2), V(0, 0, -1), V(-1, 0, 0), 2.6, 2.9, 0.4)
	-- the office block: red brick, limestone base, string course, lintels with keystones and coping
	local fb = WB.model(m, "OfficeBlock")
	local west = { runsX = false, t = B.x0, out = -1 }
	local south = { runsX = true, t = B.z1, out = 1 }
	local door = { -584, -578, FLOOR, 9.0 }
	local westGround = { { -594, -588, 2.8, 9.0 }, { -574, -568, 2.8, 9.0 } }
	local westUpper = { { -594, -590, 12.0, 15.6 }, { -587, -583, 12.0, 15.6 }, { -579, -575, 12.0, 15.6 }, { -572, -568, 12.0, 15.6 } }
	local southGround = { { -549, -543, 2.8, 9.0 }, { -539, -533, 2.8, 9.0 }, { -529, -523, 2.8, 9.0 } }
	local southUpper = { { -548, -544, 12.0, 15.6 }, { -538, -534, 12.0, 15.6 }, { -528, -524, 12.0, 15.6 } }
	local westHolesF = { door }
	for _, h in westGround do table.insert(westHolesF, h) end
	for _, h in westUpper do table.insert(westHolesF, h) end
	local southHolesF = {}
	for _, h in southGround do table.insert(southHolesF, h) end
	for _, h in southUpper do table.insert(southHolesF, h) end
	wall(fb, "Brick", false, FRONT.z0, B.z1, B.x0, B.x0 + 1, 0, FTOP, westHolesF, BRICK)
	wall(fb, "Brick", true, B.x0 + 1, FRONT.x1 - 1, B.z1 - 1, B.z1, 0, FTOP, southHolesF, BRICK)
	for _, h in westGround do window(fb, west, h, GLASS) end
	for _, h in westUpper do window(fb, west, h, TINT) end
	for _, h in southGround do window(fb, south, h, GLASS) end
	for _, h in southUpper do window(fb, south, h, TINT) end
	glazing(fb, west, door[1], door[2], door[3], door[4], GLASS, true)
	for _, s in runs(FRONT.z0, B.z1, { door }, 0.9) do onFace(fb, west, "BaseCourse", s[1], s[2], 0, 1.0, 0, 0.15, CAP) end
	onFace(fb, south, "BaseCourse", B.x0, FRONT.x1, 0, 1.0, 0, 0.15, CAP)
	onFace(fb, west, "StringCourse", FRONT.z0, B.z1, 10.4, 11.0, 0, 0.15, CAP)
	onFace(fb, south, "StringCourse", B.x0, FRONT.x1, 10.4, 11.0, 0, 0.15, CAP)
	onFace(fb, west, "Coping", FRONT.z0, B.z1 + 0.15, FTOP, FTOP + 0.4, -1.15, 0.15, CAP)
	onFace(fb, south, "Coping", B.x0 - 0.15, FRONT.x1, FTOP, FTOP + 0.4, -1.15, 0.15, CAP)
	WB.rect(fb, "UpperFloor", B.x0 + 1, FRONT.z0, FRONT.x1 - 1, B.z1 - 1, 10.4, 11.0, CONCRETE)
	WB.rect(fb, "Roof", B.x0, FRONT.z0, FRONT.x1 - 1, B.z1, 18.4, 19.2, ROOF)
	WB.rect(fb, "RooftopUnit", -540, -590, -532, -585, 19.2, 22.0, METAL)
	WB.rect(fb, "RooftopGrille", -539.6, -585.05, -532.4, -584.95, 19.7, 21.6, DARK)
	-- the glass doors, open behind the fixed glass
	WB.rect(fb, "DoorGlass", B.x0 + 0.4, door[1], B.x0 + 0.6, door[1] + 0.3, FLOOR, door[4], GLASS)
	for _, z in { door[1] + 0.2, door[2] - 3.2 } do
		WB.rect(fb, "DoorLeaf", B.x0 + 0.85, z, B.x0 + 1.0, z + 3.0, FLOOR, door[4] - 0.3, { color = GLASS.color, finish = GLASS.finish, transparency = 0.55, collide = false })
	end
	-- (Wave A, 2026-12-20) the warehouse sweeps' way in for the route guide: these doors, through
	-- the front of house (the staff doors are built closed)
	WB.workEntrance(fb, V(B.x0 + 0.5, FLOOR, (door[1] + door[2]) / 2), V(-1, 0, 0), "Harvest Foods", "main entrance")
	-- the entrance portal: brick pilasters, a limestone head, the navy canopy lettered, and the great
	-- gold keystone above it
	local pt = WB.model(fb, "Portal")
	for _, z in { { -585.8, -584.4 }, { -577.6, -576.2 } } do
		WB.rect(pt, "Pilaster", B.x0 - 0.8, z[1], B.x0, z[2], 0, 9.0, BRICK)
		WB.rect(pt, "PilasterBase", B.x0 - 0.95, z[1] - 0.15, B.x0, z[2] + 0.15, 0, 1.0, CAP)
	end
	WB.rect(pt, "Head", B.x0 - 0.9, -586, B.x0, -576, 9.0, 10.2, CAP)
	WB.rect(pt, "Canopy", B.x0 - 3.4, -586.5, B.x0, -575.5, 10.2, 10.6, NAVYM)
	local cf = WB.rect(pt, "CanopyFascia", B.x0 - 3.6, -586.5, B.x0 - 3.4, -575.5, 9.8, 10.8, NAVY)
	WB.signText(cf, Enum.NormalId.Left, "ENTRANCE  ·  WILL CALL", SANS, WHITE_TEXT, 40)
	local dl = WB.rect(pt, "Downlight", B.x0 - 2.2, -582, B.x0 - 1.4, -580, 10.1, 10.2, NEON)
	light(dl, Enum.NormalId.Bottom, 1.2, 14)
	dl:AddTag("WestbridgeNightLight")
	emblem(pt, V(B.x0, 12.5, -581), V(-1, 0, 0), V(0, 0, 1), 2.6, 3.0, 0.5)
	-- the name on the office block's parapet, facing the car park, and a smaller one to the south
	local board = WB.rect(fb, "SignBoard", B.x0 - 0.6, -591, B.x0 - 0.1, -571, FTOP + 0.6, FTOP + 3.6, NAVY)
	WB.rect(fb, "SignFrame", B.x0 - 0.5, -591.2, B.x0 - 0.15, -570.8, FTOP + 0.4, FTOP + 3.8, GOLD)
	board.Name = "SignBoard"
	WB.signText(WB.rect(fb, "Letters", B.x0 - 0.64, -587, B.x0 - 0.62, -572, FTOP + 0.9, FTOP + 3.3, GHOST), Enum.NormalId.Left, "HARVEST FOODS", SERIF, WHITE_TEXT, 24)
	emblem(fb, V(B.x0 - 0.6, FTOP + 2.1, -589.2), V(-1, 0, 0), V(0, 0, 1), 1.8, 2.0, 0.25)
	for _, z in { -588, -574 } do WB.rect(fb, "SignStay", B.x0 + 0.2, z - 0.1, B.x0 + 1.6, z + 0.1, FTOP, FTOP + 3.2, DARK) end
	local sb = WB.rect(fb, "SouthSign", -546, B.z1 + 0.1, -527, B.z1 + 0.4, 16.8, 18.6, NAVY)
	WB.signText(sb, Enum.NormalId.Back, "HARVEST FOODS  ·  WHOLESALE", SERIF, WHITE_TEXT, 40)
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks
----------------------------------------------------------------------------------------------------
function KF.docks()
	local m = section("Docks")
	local east = { runsX = false, t = B.x1, out = 1 }
	for i, c in DOCKS do
		local d = WB.model(m, "Dock" .. i, { Dock = i, Goods = DOCK_LABEL[i] })
		local open = i == 2 or i == 3
		onFace(d, east, "ShelterSide", c - 5.7, c - 4.5, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, east, "ShelterSide", c + 4.5, c + 5.7, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, east, "ShelterHead", c - 5.7, c + 5.7, 10.8, 12.8, 0, 1.6, SHELTER)
		onFace(d, east, "Nosing", c - 4.5, c + 4.5, FLOOR - 0.35, FLOOR, -0.02, 0.05, SAFETY)
		for _, s in { -1, 1 } do -- laminated rubber bumpers on steel plates, 1 out from the wall
			local bc = c + s * 3.6
			onFace(d, east, "BumperPlate", bc - 0.8, bc + 0.8, -1.9, 0.4, 0, 0.12, METAL)
			onFace(d, east, "Bumper", bc - 0.6, bc + 0.6, -1.7, 0.3, 0.12, 1.0, RUBBER)
			for _, y in { -1.0, -0.3 } do
				onFace(d, east, "BumperGroove", bc - 0.62, bc + 0.62, y - 0.04, y + 0.04, 0.12, 1.01, { color = rgb(14, 14, 16), shadow = false })
			end
		end
		WB.rect(d, "Leveler", B.x1 - 7, c - 3.6, B.x1 - 1, c + 3.6, FLOOR, FLOOR + 0.06, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
		WB.rect(d, "DoorHood", B.x1 - 2.4, c - 4.9, B.x1 - 1.0, c + 4.9, 10.9, 12.5, METAL)
		if open then -- door up: strip curtains hang in the opening
			for k = 0, 5 do
				WB.rect(d, "Strip", B.x1 - 1.7, c - 4.5 + k * 1.5 + 0.04, B.x1 - 1.6, c - 3.0 + k * 1.5 - 0.04, FLOOR + 0.3, 10.8, STRIP)
			end
		else -- door down: a ribbed sectional door with a vision strip
			WB.rect(d, "Door", B.x1 - 0.8, c - 4.5, B.x1 - 0.55, c + 4.5, FLOOR, 10.8, { color = rgb(206, 212, 220), finish = Build.Finish.Metal })
			for y = FLOOR + 2.0, 10.0, 2.0 do
				WB.rect(d, "DoorRib", B.x1 - 0.55, c - 4.5, B.x1 - 0.5, c + 4.5, y - 0.06, y + 0.06, JOINT)
			end
			WB.rect(d, "VisionStrip", B.x1 - 0.56, c - 3.6, B.x1 - 0.5, c + 3.6, 6.4, 7.0, TINT)
		end
		-- the number and the goods it takes, signal lights (green: come in; red: wait), a dock light
		local num = onFace(d, east, "Number", c - 2.6, c - 0.4, 13.2, 14.6, 0, 0.2, NAVY)
		WB.signText(num, Enum.NormalId.Right, tostring(i), SANS, WHITE_TEXT, 40)
		local lab = onFace(d, east, "Goods", c - 0.2, c + 3.0, 13.2, 14.6, 0, 0.2, { color = DOCK_LABEL[i] == "COLD" and rgb(120, 176, 214) or rgb(240, 236, 226) })
		WB.signText(lab, Enum.NormalId.Right, DOCK_LABEL[i], SANS, NAVY_TEXT, 40)
		onFace(d, east, "Signal", c + 6.2, c + 7.0, 6.8, 9.2, 0, 0.5, DARK)
		onFace(d, east, "RedLamp", c + 6.3, c + 6.9, 8.2, 8.9, 0.5, 0.56, { color = rgb(220, 40, 30), finish = { material = open and Enum.Material.SmoothPlastic or Enum.Material.Neon }, shadow = false })
		onFace(d, east, "GreenLamp", c + 6.3, c + 6.9, 7.1, 7.8, 0.5, 0.56, { color = rgb(40, 200, 80), finish = { material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic }, shadow = false })
		onFace(d, east, "LampArm", c - 7.0, c - 6.7, 10.6, 10.9, 0, 3.5, DARK)
		onFace(d, east, "LampHead", c - 7.4, c - 6.3, 9.8, 10.8, 2.9, 4.0, DARK)
	end
	-- the dock canopy: cantilevered on tie rods, a navy fascia, lights over each dock
	local cn = WB.model(m, "Canopy")
	WB.rect(cn, "Canopy", B.x1, WELL.z0 + 1, B.x1 + 9, WELL.z1 - 1, 15.0, 15.5, METAL)
	WB.rect(cn, "Fascia", B.x1 + 8.8, WELL.z0 + 1, B.x1 + 9.2, WELL.z1 - 1, 14.4, 16.0, NAVY)
	for _, z in { WELL.z0 + 2, -627.5, -614.5, -601.5, WELL.z1 - 2 } do
		local a, b = V(B.x1, 21.5, z), V(B.x1 + 8.6, 15.5, z)
		local len = (b - a).Magnitude
		Build.part(cn, "TieRod", V(0.25, 0.25, len), CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2), DARK)
		WB.rect(cn, "RodPlate", B.x1, z - 0.4, B.x1 + 0.15, z + 0.4, 21.1, 21.9, DARK)
	end
	for _, c in DOCKS do
		local f = WB.rect(cn, "CanopyLight", B.x1 + 5, c - 0.8, B.x1 + 6.6, c + 0.8, 14.7, 15.0, NEON)
		light(f, Enum.NormalId.Bottom, 1.4, 18)
		f:AddTag("WestbridgeNightLight")
	end
	-- the ground-level fleet door: up, a hood inside, a ramp from the apron, bollards, a sign
	local fl = WB.model(m, "FleetDoor")
	WB.rect(fl, "DoorHood", B.x1 - 2.4, FLEET.z0 - 0.4, B.x1 - 1.0, FLEET.z1 + 0.4, 12.9, 14.5, METAL)
	onFace(fl, east, "Jamb", FLEET.z0 - 0.4, FLEET.z0, FLOOR, 12.8, 0, 0.3, NAVYM)
	onFace(fl, east, "Jamb", FLEET.z1, FLEET.z1 + 0.4, FLOOR, 12.8, 0, 0.3, NAVYM)
	onFace(fl, east, "Head", FLEET.z0 - 0.4, FLEET.z1 + 0.4, 12.8, 13.2, 0, 0.3, NAVYM)
	Build.part(fl, "Ramp", V(FLEET.z1 - FLEET.z0 + 2, FLOOR - APRON_Y, 6), CFrame.new(B.x1 + 3, APRON_Y + (FLOOR - APRON_Y) / 2, (FLEET.z0 + FLEET.z1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	for _, z in { FLEET.z0 - 1.2, FLEET.z1 + 1.2 } do bollard(fl, B.x1 + 1.0, z, APRON_Y) end
	local fs = onFace(fl, east, "Sign", FLEET.z0 + 0.5, FLEET.z1 - 0.5, 13.6, 15.2, 0, 0.2, NAVY)
	WB.signText(fs, Enum.NormalId.Right, "HARVEST FLEET", SANS, WHITE_TEXT, 40)
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior
----------------------------------------------------------------------------------------------------
-- A floor load: a load on the standard pallet (CPKit), centred in the rectangle.
local function floorLoad(parent, r, x0, z0, x1, z1, loads)
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	K.pallet(parent, CFrame.new(cx, FLOOR, cz))
	loads = loads or LOADS
	WB.rect(parent, "Load", cx - 1.85, cz - 1.55, cx + 1.85, cz + 1.55, FLOOR + 0.5, FLOOR + 0.5 + r:NextNumber(3.0, 4.6), loads[r:NextInteger(1, #loads)])
end

-- A small printed carton, bottom centre at `at`.
local function smallCarton(parent, r, at, s)
	s = s or 1
	return WB.rect(parent, "Carton", at.X - 0.7 * s, at.Z - 0.55 * s, at.X + 0.7 * s, at.Z + 0.55 * s, at.Y, at.Y + 1.0 * s, LOADS[r:NextInteger(1, 5)])
end

-- An office desk along X centred at (x, z), its user to the north (-Z) facing south, or `flip`.
local function desk(parent, x, z, flip, y)
	local m = WB.model(parent, "Desk")
	local s = flip and -1 or 1
	y = y or FLOOR
	WB.rect(m, "Top", x - 2.6, z - 1.3, x + 2.6, z + 1.3, y + 2.5, y + 2.7, WOOD)
	for _, dx in { -2.4, 2.4 } do WB.rect(m, "Side", x + dx - 0.12, z - 1.2, x + dx + 0.12, z + 1.2, y, y + 2.5, WOOD) end
	WB.rect(m, "Monitor", x - 1.0, z + s * 0.6 - 0.06, x + 1.0, z + s * 0.6 + 0.06, y + 3.1, y + 4.4, DARK)
	WB.rect(m, "MonitorStand", x - 0.15, z + s * 0.6 - 0.15, x + 0.15, z + s * 0.6 + 0.15, y + 2.7, y + 3.1, DARK)
	K.chair(m, V(x, y, z - s * 2.4), V(0, 0, s), FABRIC, DARK)
	return m
end

-- Steel shelving along X with printed cartons (picked orders).
local function shelving(parent, r, x0, x1, z0, z1)
	local m = WB.model(parent, "Shelving")
	for _, x in { x0, x1 - 0.2 } do
		for _, z in { z0, z1 - 0.2 } do WB.rect(m, "Post", x, z, x + 0.2, z + 0.2, FLOOR, 8.0, DARK) end
	end
	for _, y in { 1.4, 3.8, 6.2 } do
		WB.rect(m, "Shelf", x0, z0, x1, z1, y - 0.15, y, METAL)
		for x = x0 + 1.1, x1 - 1.0, 1.7 do
			if r:NextNumber() < 0.8 then smallCarton(m, r, V(x, y, (z0 + z1) / 2)) end
		end
	end
	return m
end

function KF.interior()
	local m = section("Interior")
	local r = Random.new(31)
	-- the warehouse: roof steel, high-bay lights, racking, aisle lines
	local wh = WB.model(m, "Warehouse")
	for x = -545.5, -458, 12.5 do
		local zEnd = x > FRONT.x1 and B.z1 - 1 or FRONT.z0 - 1
		WB.rect(wh, "Joist", x - 0.3, B.z0 + 1, x + 0.3, zEnd, 24.8, SLAB - 0.8, DARK)
	end
	WB.rect(wh, "Girder", B.x0 + 1, -611, B.x1 - 1, -610, 24.0, 24.8, DARK) -- over aisle 2, clear of the top loads
	WB.rect(wh, "Girder", FRONT.x1, -590, B.x1 - 1, -589, 24.0, 24.8, DARK)
	local function highBay(at)
		local h = Build.part(wh, "HighBay", V(1.2, 2.6, 2.6), CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), { color = METAL.color, finish = METAL.finish, shape = Enum.PartType.Cylinder })
		local lens = Build.part(wh, "HighBayLens", V(0.1, 2.2, 2.2), CFrame.new(at - V(0, 0.65, 0)) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(250, 250, 246), finish = { material = Enum.Material.Neon }, shape = Enum.PartType.Cylinder, shadow = false })
		WB.rect(wh, "Hanger", at.X - 0.05, at.Z - 0.05, at.X + 0.05, at.Z + 0.05, at.Y + 0.6, SLAB - 0.8, DARK)
		light(lens, nil, 1.3, 32, rgb(248, 248, 255))
		return h
	end
	-- over the aisles and the cross aisle at 24.6, above a forklift's raised mast at the top beam level:
	-- between the joists and clear of the girders
	for _, z in { -630.5, -609.5, -588.5 } do
		for _, x in { -502, -489 } do highBay(V(x, 24.6, z + 1.5)) end
		highBay(V(-473, 24.6, z + 1.5))
	end
	highBay(V(-536, 22.6, -604)) -- the cold-store staging
	highBay(V(-460, 22.6, -577)) -- the fleet bay
	highBay(V(-500, 22.6, -569.5)) -- the walkway and order assembly
	-- dry-goods racking: four runs of four bays, aisles 13 wide between them (the warehouse standard).
	-- (2026-12-17, corrections K6 and A1, approved 2026-12-18) loads up to 4.5, 0.6 under the beam
	-- above; two standard pallets to a bay the usual way round; the 12.9 aisles kept (workable)
	for i, run in { { -641, -637 }, { -624, -616 }, { -603, -595 }, { -582, -578 } } do
		K.rackRun(wh, { a0 = -516, a1 = -480, b0 = run[1], b1 = run[2], levels = LEVELS, top = 18.5, upright = UPRIGHT, beam = BEAM, pallet = PALLET, loads = LOADS, maxH = 4.5, slot = K.PALLET_STANDARD, seed = 310 + i })
	end
	for _, z in { -636.6, -624.4, -615.6, -603.4, -594.6, -582.4, -577.6 } do
		WB.rect(wh, "AisleLine", -516, z - 0.15, -480, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow)
	end
	WB.rect(wh, "CrossAisleLine", -480.15, B.z0 + 1, -479.85, B.z1 - 1, FLOOR, FLOOR + 0.02, L.yellow)
	-- aisle signs for order picking, hung over both ends of each aisle (PickAisle = the picking lists' number)
	for i, z in { -630.5, -609.5, -588.5 } do
		for _, x in { -479.2, -516.8 } do
			local s = WB.rect(wh, "AisleSign", x - 0.1, z - 2.4, x + 0.1, z + 2.4, 17.4, 19.6, NAVY)
			s:SetAttribute("PickAisle", i)
			WB.signText(s, Enum.NormalId.Right, "AISLE " .. i, SANS, WHITE_TEXT, 40)
			WB.signText(s, Enum.NormalId.Left, "AISLE " .. i, SANS, WHITE_TEXT, 40)
			for _, dz in { -1.8, 1.8 } do WB.rect(wh, "SignRod", x - 0.05, z + dz - 0.05, x + 0.05, z + dz + 0.05, 19.6, SLAB - 0.8, DARK) end
		end
	end
	-- the order-assembly lane south of the last rack: six marked pallet spots, orders waiting
	local oa = WB.model(wh, "OrderAssembly")
	for k = 0, 6 do
		local x = -516 + k * 6
		WB.rect(oa, "SpotLine", x - 0.15, -577.2, x + 0.15, -572, FLOOR, FLOOR + 0.02, L.yellow)
	end
	for _, k in { 0, 1, 3, 4 } do
		floorLoad(oa, r, -515.5 + k * 6, -576.8, -510.5 + k * 6, -572.4)
	end
	-- the pedestrian walkway along the south wall (office door to the cross aisle), green-edged
	local walkLine = { color = rgb(70, 150, 96), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	WB.rect(wh, "WalkwayLine", -520, -571.6, -480.4, -571.3, FLOOR, FLOOR + 0.02, walkLine)
	for x = -517, -483, 6 do -- hatching
		WB.rect(wh, "WalkwayMark", x - 1.2, -570, x + 1.2, -569, FLOOR, FLOOR + 0.02, walkLine)
	end
	-- (2026-12-17, correction K2) more marked walkways, green, with white zebra bars where forklifts
	-- cross: from the north staff door down the passage beside the cold store and the office block to
	-- the south walkway (bars across the ends of the three aisles and the way into the cold store);
	-- a branch along the office block to its warehouse door; and a crossing of the cross aisle from
	-- the south walkway to the fleet bay
	local GREEN_WALK = { color = rgb(40, 158, 88), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	local wk = WB.model(wh, "Walkway")
	for _, s in { { -519.9, -640.9, -518.3, -571.7 }, { -530.0, -598.7, -519.9, -597.1 }, { -479.7, -569.4, -466.6, -567.8 } } do
		WB.rect(wk, "Walk", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, GREEN_WALK)
	end
	local function zebraZ(z0, n) for k = 0, n - 1 do WB.rect(wk, "Zebra", -519.7, z0 + k - 0.25, -518.5, z0 + k + 0.25, FLOOR + 0.02, FLOOR + 0.03, L.paint) end end
	zebraZ(-636.1, 12) -- aisle 1's end
	zebraZ(-615.1, 18) -- aisle 2's end and the way into the cold store
	zebraZ(-594.1, 12) -- aisle 3's end
	for k = 0, 9 do WB.rect(wk, "Zebra", -529.75 + k, -598.5, -529.25 + k, -597.3, FLOOR + 0.02, FLOOR + 0.03, L.paint) end
	for k = 0, 12 do WB.rect(wk, "Zebra", -479.45 + k, -569.2, -478.95 + k, -568.0, FLOOR + 0.02, FLOOR + 0.03, L.paint) end
	-- dock staging: a lane marked in front of each door, loads waiting at the open docks
	local st = WB.model(wh, "Staging")
	-- (2026-12-17, correction K3) two marked places in each lane (white: a back line and the line
	-- between them): 1.4 apart, their centres 2.4 either side of the lane's centre, 1.0 in from the
	-- leveler (the levelers run x -459 .. -453). The loads wait in the places of docks 2 and 3
	for i, c in DOCKS do
		for _, z in { c - 4.5, c + 4.5 } do WB.rect(st, "LaneLine", -466, z - 0.15, B.x1 - 1, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow) end
		WB.rect(st, "LaneLine", -466.3, c - 4.5, -466, c + 4.5, FLOOR, FLOOR + 0.02, L.yellow)
		WB.rect(st, "PlaceLine", -464.35, c - 4.2, -464.2, c + 4.2, FLOOR, FLOOR + 0.02, L.paint)
		WB.rect(st, "PlaceLine", -464.2, c - 0.075, -460, c + 0.075, FLOOR, FLOOR + 0.02, L.paint)
		if i == 2 then
			floorLoad(st, r, -464, c - 4.1, -460, c - 0.7)
			floorLoad(st, r, -464, c + 0.7, -460, c + 4.1)
		elseif i == 3 then
			floorLoad(st, r, -464, c - 4.1, -460, c - 0.7, COLD_LOADS)
		end
	end
	-- the forklift bay between dock 4 and the fleet bay (2026-12-17, correction K1: it was at the
	-- cross aisle's north end, its rear in the way into dock 1's lane): between dock 4's lane line and
	-- the fleet bay's line, its own mouth line in line with the lanes'; the forklift 1.15 inside the
	-- lines, forks to the wall, both doors clear
	local FZ = (DOCKS[4] + 4.5 + FLEET.z0 - 1) / 2
	WB.rect(st, "BayLine", -466.3, DOCKS[4] + 4.5, -466, FLEET.z0 - 1, FLOOR, FLOOR + 0.02, L.yellow)
	local ps = WB.rect(st, "ParkingSign", B.x1 - 1.2, FZ - 1.85, B.x1 - 1, FZ + 1.85, 9.0, 10.8, SAFETY)
	WB.signText(ps, Enum.NormalId.Left, "FORKLIFT\nPARKING", SANS, rgb(26, 26, 28), 40)
	K.forklift(st, CFrame.lookAt(V(-459.95, FLOOR, FZ), V(-440, FLOOR, FZ)))
	-- the fleet bay inside the ground-level door: a marked bay, orders staged, the pallet jack
	local fb = WB.model(wh, "FleetBay")
	WB.rect(fb, "BayLine", -466, FLEET.z0 - 1.15, B.x1 - 1, FLEET.z0 - 0.85, FLOOR, FLOOR + 0.02, L.yellow)
	WB.rect(fb, "BayLine", -466, FLEET.z1 + 0.85, B.x1 - 1, FLEET.z1 + 1.15, FLOOR, FLOOR + 0.02, L.yellow)
	WB.rect(fb, "BayLine", -466.3, FLEET.z0 - 1, -466, FLEET.z1 + 1, FLOOR, FLOOR + 0.02, L.yellow)
	floorLoad(fb, r, -465, -583.5, -461, -579.5)
	floorLoad(fb, r, -465, -579, -461, -575)
	K.palletJack(fb, CFrame.lookAt(V(-458, FLOOR, -568.4), V(-470, FLOOR, -568.4))) -- by the wall, clear of the cross aisle
	-- the cold store: a freezer and a cooler in insulated panels, open doors with strip curtains
	local cs = WB.model(m, "ColdStore")
	local coldHoles = { { -546, -540, FLOOR, 10.0 }, { -532, -526, FLOOR, 10.0 } }
	wall(cs, "Panel", true, COLD.x0, COLD.x1, COLD.z1 - 0.8, COLD.z1, FLOOR, COLD.h, coldHoles, INSUL)
	wall(cs, "Panel", false, COLD.z0, COLD.z1 - 0.8, COLD.x1 - 0.8, COLD.x1, FLOOR, COLD.h, {}, INSUL)
	wall(cs, "Panel", false, COLD.z0, COLD.z1 - 0.8, COLD.split - 0.4, COLD.split + 0.4, FLOOR, COLD.h, {}, INSUL)
	WB.rect(cs, "Ceiling", COLD.x0, COLD.z0, COLD.x1, COLD.z1, COLD.h, COLD.h + 0.6, INSUL)
	-- panels lining the warehouse's own west and north walls too, so no brick shows inside
	WB.rect(cs, "Lining", COLD.x0, COLD.z0, COLD.x0 + 0.15, COLD.z1 - 0.8, FLOOR, COLD.h, INSUL)
	WB.rect(cs, "Lining", COLD.x0 + 0.15, COLD.z0, COLD.x1 - 0.8, COLD.z0 + 0.15, FLOOR, COLD.h, INSUL)
	WB.rect(cs, "KickPlate", COLD.x0, COLD.z1, COLD.x1 + 0.1, COLD.z1 + 0.1, FLOOR, FLOOR + 1.2, { color = rgb(120, 176, 214) })
	WB.rect(cs, "KickPlate", COLD.x1, COLD.z0, COLD.x1 + 0.1, COLD.z1 + 0.1, FLOOR, FLOOR + 1.2, { color = rgb(120, 176, 214) })
	for i, h in coldHoles do
		local f = { runsX = true, t = COLD.z1, out = 1 }
		onFace(cs, f, "DoorFrame", h[1] - 0.4, h[1], FLOOR, 10.4, 0, 0.3, METAL)
		onFace(cs, f, "DoorFrame", h[2], h[2] + 0.4, FLOOR, 10.4, 0, 0.3, METAL)
		onFace(cs, f, "DoorFrame", h[1] - 0.4, h[2] + 0.4, 10.0, 10.4, 0, 0.3, METAL)
		onFace(cs, f, "DoorTrack", h[1] - 4.8, h[2] + 0.4, 10.6, 11.0, 0, 0.4, DARK)
		for k = 0, 3 do
			onFace(cs, f, "Strip", h[1] + k * 1.5 + 0.04, h[1] + (k + 1) * 1.5 - 0.04, FLOOR + 0.3, 10.0, -0.45, -0.35, STRIP)
		end
		local sg = onFace(cs, f, "Sign", h[1] - 0.5, h[2] + 0.5, 11.6, 13.4, 0, 0.2, i == 1 and { color = rgb(42, 96, 160) } or { color = rgb(120, 176, 214) })
		WB.signText(sg, Enum.NormalId.Back, i == 1 and "FREEZER  -10°F" or "COOLER  34°F", SANS, i == 1 and WHITE_TEXT or NAVY_TEXT, 40)
	end
	-- (2026-12-17, corrections K5 and A1, approved 2026-12-18) loads up to 3.5, 0.6 under the beam
	-- above; two standard pallets to a bay the usual way round
	K.rackRun(cs, { alongZ = true, a0 = -640, a1 = -613, b0 = COLD.x0 + 0.2, b1 = COLD.x0 + 4.2, levels = COLD_LEVELS, top = 15.5, upright = UPRIGHT, beam = BEAM, pallet = PALLET, loads = COLD_LOADS, maxH = 3.5, slot = K.PALLET_STANDARD, seed = 321 })
	K.rackRun(cs, { alongZ = true, a0 = -640, a1 = -613, b0 = COLD.x1 - 5.0, b1 = COLD.x1 - 1.0, levels = COLD_LEVELS, top = 15.5, upright = UPRIGHT, beam = BEAM, pallet = PALLET, loads = COOLER_LOADS, maxH = 3.5, slot = K.PALLET_STANDARD, seed = 322 })
	-- the lights on the raised ceiling, their reach lengthened by the 6.8 they went up (the floor lit as before)
	for _, x in { -543.5, -528.5 } do
		local lp = WB.rect(cs, "ColdLight", x - 1.5, -628, x + 1.5, -624, COLD.h - 0.08, COLD.h, { color = rgb(226, 240, 255), finish = { material = Enum.Material.Neon }, shadow = false })
		light(lp, nil, 0.9, 18 + (COLD.h - 16), rgb(214, 232, 255))
	end
	-- a refrigeration unit (evaporator) on each room's ceiling at the back, blowing toward the door:
	-- raised with the ceiling (EY), the drip pans 8.7 over the top beam
	local EY = COLD.h - 16
	for _, x in { -541.2, -530.8 } do
		WB.rect(cs, "Evaporator", x - 3.2, -640.85, x + 3.2, -638.2, 13.4 + EY, 15.9 + EY, { color = rgb(214, 218, 222), finish = Build.Finish.Metal })
		WB.rect(cs, "EvaporatorGrille", x - 3.0, -638.2, x + 3.0, -638.1, 13.6 + EY, 15.7 + EY, DARK)
		for _, dx in { -1.5, 1.5 } do
			Build.part(cs, "EvaporatorFan", V(0.12, 2.0, 2.0), CFrame.new(x + dx, 14.65 + EY, -638.04) * CFrame.Angles(0, math.pi / 2, 0), { color = rgb(150, 154, 158), finish = Build.Finish.Metal, shape = Enum.PartType.Cylinder })
		end
		WB.rect(cs, "DripPan", x - 3.3, -640.85, x + 3.3, -638.0, 13.1 + EY, 13.4 + EY, METAL)
	end
	-- cold-store staging, in front of the doors: chilled loads waiting
	floorLoad(cs, r, -550, -601, -546, -597.6, COLD_LOADS)
	floorLoad(cs, r, -545.4, -601, -541.4, -597.6, COLD_LOADS)
	WB.rect(cs, "StagingLine", COLD.x0, -602.15, -540.8, -601.85, FLOOR, FLOOR + 0.02, L.yellow)
	-- the office block: lobby, will-call counter and reception; offices upstairs
	local ob = WB.model(m, "OfficeBlock")
	WB.rect(ob, "Lining", B.x0 + 1, FRONT.z0, -530, FRONT.z0 + 0.1, FLOOR, 10.32, INWALL) -- round the warehouse door
	WB.rect(ob, "Lining", -526, FRONT.z0, FRONT.x1 - 1, FRONT.z0 + 0.1, FLOOR, 10.32, INWALL)
	WB.rect(ob, "Lining", -530, FRONT.z0, -526, FRONT.z0 + 0.1, 8.8, 10.32, INWALL)
	WB.rect(ob, "Lining", FRONT.x1 - 1.1, FRONT.z0, FRONT.x1 - 1, -572, FLOOR, 10.32, INWALL)
	WB.rect(ob, "Lining", FRONT.x1 - 1.1, -568, FRONT.x1 - 1, B.z1 - 1, FLOOR, 10.32, INWALL)
	WB.rect(ob, "Lining", FRONT.x1 - 1.1, -572, FRONT.x1 - 1, -568, 8.8, 10.32, INWALL)
	WB.rect(ob, "Ceiling", B.x0 + 1, FRONT.z0, FRONT.x1 - 1, B.z1 - 1, 10.32, 10.4, INWALL)
	WB.rect(ob, "TileFloor", B.x0 + 1, FRONT.z0, FRONT.x1 - 1, B.z1 - 1, FLOOR, FLOOR + 0.04, { color = rgb(196, 192, 184), finish = { material = Enum.Material.CeramicTiles } })
	for _, p in { { -544, -593.5 }, { -530, -593.5 }, { -544, -576 }, { -530, -576 } } do
		local lp = WB.rect(ob, "LightPanel", p[1] - 2, p[2] - 1, p[1] + 2, p[2] + 1, 10.24, 10.32, { color = rgb(252, 250, 244), finish = { material = Enum.Material.Neon }, shadow = false })
		light(lp, nil, 0.8, 18)
	end
	-- will call: the counter across the lobby, picked orders on shelves behind, a hanging sign, the
	-- staff gate at its end and the door through to the warehouse
	local wc = WB.model(ob, "WillCall")
	WB.rect(wc, "Counter", -549, -591.6, -533, -590, FLOOR, 4.0, WOOD)
	WB.rect(wc, "CounterBand", -549, -590.02, -533, -589.9, 3.2, 3.9, NAVY)
	WB.rect(wc, "CounterTop", -549.2, -591.8, -532.8, -589.7, 4.0, 4.25, CAP)
	WB.rect(wc, "Kick", -549, -590.05, -533, -589.95, FLOOR, 1.2, DARK)
	WB.rect(wc, "Gate", -532.9, -591.2, -531, -591, FLOOR, 3.6, WOOD)
	WB.rect(wc, "CardReader", -537.5, -591.2, -536.9, -590.6, 4.25, 4.9, DARK)
	WB.rect(wc, "Scale", -545, -591.4, -543, -590.2, 4.25, 4.55, METAL)
	for x = -548.2, -546.4, 1.8 do smallCarton(wc, r, V(x, 4.25, -590.8), 0.8) end
	shelving(wc, r, -549, -541, -595.8, -593.8)
	shelving(wc, r, -539, -533, -595.8, -593.8)
	local hs = WB.rect(wc, "HangingSign", -547, -590.9, -535, -590.5, 7.4, 9.0, NAVY)
	WB.signText(hs, Enum.NormalId.Back, "WILL CALL  ·  ORDER PICKUP", SANS, WHITE_TEXT, 40)
	WB.signText(hs, Enum.NormalId.Front, "ORDERS READY", SANS, WHITE_TEXT, 40)
	for _, x in { -545, -537 } do WB.rect(wc, "SignRod", x - 0.05, -590.75, x + 0.05, -590.65, 9.0, 10.32, DARK) end
	for k = 0, 2 do -- strip curtain in the warehouse door
		WB.rect(wc, "Strip", -530 + k * 1.33 + 0.04, FRONT.z0 - 0.55, -528.67 + k * 1.33 - 0.04, FRONT.z0 - 0.45, FLOOR + 0.3, 8.8, STRIP)
	end
	-- reception: a desk facing the door, the name on the wall behind it, waiting chairs, a product
	-- display of the brand's cartons, plants
	local rc = WB.model(ob, "Reception")
	WB.rect(rc, "Desk", -527, -580, -525.6, -572.6, FLOOR, 4.2, WOOD)
	WB.rect(rc, "DeskTop", -527.2, -580.2, -525.2, -572.4, 4.2, 4.4, CAP)
	local dp = WB.rect(rc, "DeskPanel", -527.06, -579, -527.0, -573.6, 1.4, 3.8, NAVY)
	WB.signText(dp, Enum.NormalId.Left, "RECEPTION", SANS, WHITE_TEXT, 40)
	WB.rect(rc, "Monitor", -525.9, -577.4, -525.75, -575.4, 4.4, 5.8, DARK)
	K.chair(rc, V(-524, FLOOR, -576.3), V(-1, 0, 0), FABRIC, DARK)
	local wsign = WB.rect(rc, "WallSign", FRONT.x1 - 1.2, -581.4, FRONT.x1 - 1.1, -572.4, 6.0, 8.2, NAVY) -- clear of the door at -572
	WB.signText(WB.rect(rc, "WallLetters", FRONT.x1 - 1.24, -578.9, FRONT.x1 - 1.22, -572.9, 6.3, 7.9, GHOST), Enum.NormalId.Left, "HARVEST FOODS", SERIF, WHITE_TEXT, 30)
	wsign.Name = "WallSign"
	emblem(rc, V(FRONT.x1 - 1.2, 7.1, -580.0), V(-1, 0, 0), V(0, 0, 1), 1.4, 1.6, 0.12)
	for _, z in { -575, -572.5, -570 } do K.chair(rc, V(-549.6, FLOOR, z), V(1, 0, 0), FABRIC, DARK) end
	WB.rect(rc, "Display", -539, -569.4, -533, -567.2, FLOOR, 1.8, WOOD)
	WB.rect(rc, "DisplayStep", -538.2, -568.6, -533.8, -567.2, 1.8, 2.8, WOOD)
	for x = -538.2, -534.0, 1.5 do smallCarton(rc, r, V(x + 0.2, 1.8, -569.0), 0.7) end
	for x = -537.4, -534.4, 1.5 do smallCarton(rc, r, V(x + 0.2, 2.8, -567.9), 0.7) end
	Scene.place(rc, "HousePlant", CFrame.new(-550, FLOOR, -586.6), 0.75)
	Scene.place(rc, "HousePlant", CFrame.new(-550, FLOOR, -568.2), 0.75)
	-- upstairs, seen through the windows: two desks by the west windows, a meeting table by the south
	local up = WB.model(ob, "Upstairs")
	-- finished like the lobby: plaster walls round the windows, a ceiling and carpet
	local UY0, UY1 = 11.0, 18.32
	wall(up, "Lining", true, B.x0 + 1, FRONT.x1 - 1, FRONT.z0, FRONT.z0 + 0.1, UY0, UY1, { { -548, -540, 12.4, 16.4 } }, INWALL) -- the window onto the warehouse
	wall(up, "Lining", false, FRONT.z0 + 0.1, B.z1 - 1, FRONT.x1 - 1.1, FRONT.x1 - 1, UY0, UY1, {}, INWALL)
	wall(up, "Lining", false, FRONT.z0 + 0.1, B.z1 - 1, B.x0 + 1, B.x0 + 1.1, UY0, UY1, { { -594, -590, 12.0, 15.6 }, { -587, -583, 12.0, 15.6 }, { -579, -575, 12.0, 15.6 }, { -572, -568, 12.0, 15.6 } }, INWALL)
	wall(up, "Lining", true, B.x0 + 1.1, FRONT.x1 - 1.1, B.z1 - 1.1, B.z1 - 1, UY0, UY1, { { -548, -544, 12.0, 15.6 }, { -538, -534, 12.0, 15.6 }, { -528, -524, 12.0, 15.6 } }, INWALL)
	WB.rect(up, "Ceiling", B.x0 + 1, FRONT.z0, FRONT.x1 - 1, B.z1 - 1, UY1, 18.4, INWALL)
	WB.rect(up, "Carpet", B.x0 + 1.1, FRONT.z0 + 0.1, FRONT.x1 - 1.1, B.z1 - 1.1, UY0, UY0 + 0.04, { color = rgb(132, 138, 148), finish = Build.Finish.Fabric })
	WB.rect(up, "WhiteboardFrame", FRONT.x1 - 1.15, -576.1, FRONT.x1 - 1.1, -569.9, 13.3, 16.3, DARK)
	WB.rect(up, "Whiteboard", FRONT.x1 - 1.2, -576, FRONT.x1 - 1.15, -570, 13.4, 16.2, { color = rgb(246, 246, 244) })
	for _, x in { -536, -532.6 } do WB.rect(up, "FileCabinet", x, FRONT.z0 + 0.1, x + 3, FRONT.z0 + 1.6, UY0, 15.0, METAL) end
	desk(up, -547.5, -590.5, false, 11.0)
	desk(up, -547.5, -578.5, false, 11.0)
	WB.rect(up, "Table", -539, -572, -531, -569, 13.6, 13.9, WOOD)
	WB.rect(up, "TableBase", -535.5, -571, -534.5, -570, 11.0, 13.6, DARK)
	for _, p in { { -537, -573.4, 1 }, { -533, -573.4, 1 }, { -537, -568.1, -1 }, { -533, -568.1, -1 } } do
		K.chair(up, V(p[1], 11.0, p[2]), V(0, 0, p[3]), FABRIC, DARK)
	end
	Scene.place(up, "HousePlant", CFrame.new(-523.4, 11.0, -568.4), 0.8)
	local ul = WB.rect(up, "LightPanel", -537, -580, -533, -578, 18.3, 18.4, { color = rgb(252, 250, 244), finish = { material = Enum.Material.Neon }, shadow = false })
	light(ul, nil, 0.7, 18)
	-- service points (inert until a later milestone)
	local function servicePoint(x0, z0, x1, z1, service)
		local p = WB.rect(m, "ServicePoint", x0, z0, x1, z1, FLOOR, FLOOR + 6, GHOST)
		p.CanQuery = false
		p:SetAttribute("PlaceId", "KeystoneFoods")
		p:SetAttribute("Service", service)
	end
	servicePoint(-534, -580, -527.4, -572, "Reception")
	servicePoint(-549, -589.6, -533, -583, "WillCall")
	servicePoint(-466, -639, -454, -590, "Deliveries")
	servicePoint(-466, -584, -454, -570, "Fleet")
	-- reserved for later gameplay: order picking, forklift work, order assembly, cold storage and staging
	for i, z in { -630.5, -609.5, -588.5 } do servicePoint(-516, z - 6, -480, z + 6, "PickAisle" .. i) end
	-- (2026-12-20) where correction K1 moved the forklift: between Deliveries and the fleet bay (it
	-- was still at the bay's old place, x -480..-466.3, z -641..-637)
	servicePoint(-466, DOCKS[4] + 5, -454, FLEET.z0 - 1, "ForkliftBay")
	servicePoint(-516, -577.2, -480, -572, "OrderAssembly")
	servicePoint(COLD.x0, COLD.z0, COLD.split, COLD.z1, "Freezer")
	servicePoint(COLD.split, COLD.z0, COLD.x1, COLD.z1, "Cooler")
	servicePoint(COLD.x0, -602, -540.8, -597, "ColdStaging")
	return m
end

----------------------------------------------------------------------------------------------------
-- Emblem (2026-12-19): the gold keystones already in the place swapped for the ear of wheat, each in
-- its own frame (read from its Core), so nothing else is rebuilt. Shell and Interior draw the ear
-- themselves when next run, so this is needed once. The window lintels' keystones (Parts) stay.
----------------------------------------------------------------------------------------------------
function KF.emblems()
	local r = root()
	local n = 0
	for _, d in r:GetDescendants() do
		local core = d:IsA("Model") and d.Name == "Keystone" and d:FindFirstChild("Core")
		if core then
			local cf, s = core.CFrame, core.Size
			local out = cf.ZVector -- the core was built facing out of its wall along its Z
			emblem(d.Parent, cf.Position - out * (s.Z / 2), out, cf.XVector, s.X / 0.64, s.Y, s.Z)
			d:Destroy()
			n += 1
		end
	end
	print(string.format("[Harvest Foods] %d gold keystones swapped for the ear of wheat", n))
	return nil
end

local SECTIONS = {
	Site = KF.site,
	Shell = KF.shell,
	Docks = KF.docks,
	Interior = KF.interior,
	Emblem = KF.emblems,
}

function KF.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	local m = f()
	return m, WB.finish(m)
end

KF.B, KF.WELL, KF.DOCKS = B, WELL, DOCKS
return KF
