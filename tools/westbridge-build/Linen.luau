--!nocheck
-- (Milestone 12.3f) Brightwater Linen: linen supply on plot 32 (the Service Road's east side, the
-- middle plot row, beside the laundry). A linen service that rents, collects and delivers table
-- linen, towels, sheets and uniforms to restaurants, caterers, the Community Center and, later, the
-- hotel; the laundry next door (site 6) washes it. Its own identity (12.3 review: every Commerce
-- Park business has its own name, architecture and colours):
--   white precast concrete panels with fine reveals on a charcoal plinth; a silver barrel-vault
--   roof with skylights along its crown, its arched ends trimmed in deep teal; tall slot windows;
--   the loading court recessed under the west arch (three docks in a truck well: soiled returns in,
--   clean linen out) and a ground-level van door; a two-storey glass entrance under a flat white
--   canopy, facing the east car park. Palette: white, deep teal, sea glass, light timber.
--   Site      the truck well (the ground and the apron cut round it), the van lane, the service walk
--             and bin pad behind, the entrance plaza, planting, trees, the monument and truck signs.
--   Shell     walls and openings, plinth and reveals, the barrel roof and skylights, the gables and
--             their teal arches, slot and ribbon windows, the curtain wall, canopy, staff doors, signs.
--   Docks     the loading court (soffit, lights), shelters, bumpers, levelers, doors and strip
--             curtains, numbers, signals, the van door.
--   Interior  arch ribs and lights; the soiled-linen room, clean dispatch lanes with linen carts,
--             pallet racking of wrapped linen (aisles 13 wide), packing tables, the hanging rail,
--             folded-linen shelves, a forklift bay and the fleet bay; the front block's lobby and
--             linen counter, offices and the offices upstairs; service points.
-- Built to the Commerce Park warehouse standard (CPKit) so forklift work can come later. Step-free:
-- the floor is level with the walkways (0.8); trucks drop into the well (dock height 3.8). Game
-- safety: no JobType attribute anywhere; the ServicePoints use the new, inert PlaceId
-- "BrightwaterLinen". Grind Line Test ONLY; see README.md: Linen.build("Site"), then Shell, Docks,
-- Interior. Site must run after CommercePark Aprons (it cuts the apron round the well).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit) -- the shared Commerce Park kit

local LN = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light

-- plan (north is -Z): the building, its loading court under the west arch, the front block at the
-- east end facing the car park, the truck well west of the court off the Service Road's apron
local B = { x0 = -348, x1 = -256, z0 = -630, z1 = -576 }
local DOCKX = -337 -- the dock face (the hall's west wall, outer face); the court lies west of it
local COURT = { x0 = -348, x1 = DOCKX, z0 = -626, z1 = -580, h = 16 }
local WELL = { x0 = -376, x1 = DOCKX, z0 = -626, z1 = -580, pad = -3.0, base = -3.4, rampAt = -356 }
local DOCKS = { -616, -603, -590 } -- dock door centres (z), 9 wide
local DOCK_GOODS = { "SOILED IN", "CLEAN OUT", "CLEAN OUT" }
local VAN = { x0 = -334, x1 = -324, h = 10.0 } -- the ground-level van door in the south wall
local FRONT = { x0 = -272, x1 = B.x1 } -- the front block, two storeys, across the east end
local ENTRY = { z0 = -612, z1 = -594 } -- the curtain wall
local SOIL = { x0 = -336, x1 = -321, z0 = -629, z1 = -609, h = 12 } -- the soiled-linen room
local RACK = { a0 = -309, a1 = -282 } -- three bays of 9
local RUNS = { { -629, -625 }, { -612, -604 }, { -591, -587 } }
local AISLES = { -618.5, -597.5 } -- aisle centres, 13 wide
local FLOOR = 0.8
local EAVE = 22.0 -- the long walls' top; the arch springs here
local RISE = 7.0 -- the arch's rise: the crown at 29
local APRON_Y = 0.2
local CW_TOP = 19.4 -- the curtain wall's head
local SLOT = { 4.0, 15.0 } -- the slot windows' bottom and top
local NORTH_SLOTS = { -325, -306.6, -288.2, -269.8 }
local SOUTH_SLOTS = { -306.6, -288.2, -269.8 }
local STAFF_N = { -280, -277, FLOOR, 8.8 }
local STAFF_S = { -280, -277, FLOOR, 8.8 }
local BACK_DOOR = { -606, -602, FLOOR, 8.8 } -- front block to the warehouse
local SKYLIGHTS = { { -334, -322 }, { -316, -304 }, { -298, -286 } }
local EAST_HOLES = {
	{ ENTRY.z0, ENTRY.z1, FLOOR, CW_TOP },
	{ -627, -616, 3.0, 8.6 }, { -590, -579, 3.0, 8.6 },
	{ -627, -616, 13.4, 18.4 }, { -590, -579, 13.4, 18.4 },
}

-- the barrel vault: an arc across the building (Z) from eave to eave, in N flat panels
local N = 12
local HALF = (B.z1 - B.z0) / 2
local ZC = (B.z0 + B.z1) / 2
local R = (HALF * HALF + RISE * RISE) / (2 * RISE)
local YC = EAVE + RISE - R
local function archY(z)
	local u = z - ZC
	return YC + math.sqrt(math.max(0, R * R - u * u))
end
local AZ, AY = {}, {}
for k = 0, N do
	AZ[k] = B.z0 + k * (B.z1 - B.z0) / N
	AY[k] = archY(AZ[k])
end

local SANS = Font.new(Font.fromEnum(Enum.Font.JosefinSans).Family, Enum.FontWeight.Bold)
local TEAL_TEXT = rgb(16, 104, 108)
local WHITE_TEXT = rgb(250, 250, 246)

local PANEL = { color = rgb(226, 224, 216), finish = { material = Enum.Material.Concrete } } -- white precast
local REVEAL = { color = rgb(176, 174, 166), finish = { material = Enum.Material.Concrete }, shadow = false }
local PLINTH = { color = rgb(74, 78, 82), finish = { material = Enum.Material.Concrete } }
local SILL = { color = rgb(204, 202, 194), finish = { material = Enum.Material.Concrete } }
local TEAL = { color = rgb(16, 110, 114), finish = Build.Finish.Metal } -- trims, frames, fascias
local TEALP = { color = rgb(18, 116, 120) } -- painted signs
local SEA = { color = rgb(150, 204, 196) } -- sea glass
local SMOOTH = { color = rgb(240, 240, 236), finish = Build.Finish.Plaster } -- the canopy
local TIMBER = { color = rgb(196, 152, 104), finish = Build.Finish.Wood }
local ROOFM = { color = rgb(186, 192, 196), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } } -- silver standing seam
local SKY = { color = rgb(214, 230, 232), finish = Build.Finish.Glass, transparency = 0.35, reflectance = 0.1 }
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } }
local FLOORC = { color = rgb(170, 176, 180), finish = { material = Enum.Material.Concrete }, reflectance = 0.05 } -- sealed pale grey
local GLASS = { color = rgb(150, 178, 186), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.12 }
local TINT = { color = rgb(70, 96, 104), finish = Build.Finish.Glass, transparency = 0.25, reflectance = 0.25 }
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SHELTER = { color = RUBBER.color, finish = RUBBER.finish, collide = false } -- soft: a truck backs into it
local SAFETY = { color = rgb(234, 188, 34) }
local STRIP = { color = rgb(210, 226, 232), finish = Build.Finish.Glass, transparency = 0.6, collide = false, shadow = false }
local JOINT = { color = rgb(198, 202, 200), finish = Build.Finish.Metal, shadow = false }
local UPRIGHT = { color = rgb(206, 210, 212), finish = Build.Finish.Metal } -- rack uprights, light grey
local BEAM = { color = rgb(20, 118, 122), finish = Build.Finish.Metal } -- rack beams, teal
local PALLET = { color = rgb(64, 96, 126), finish = { material = Enum.Material.Plastic } } -- blue-grey plastic pallets
local CLOTH = { material = Enum.Material.SmoothPlastic } -- pressed linen (the Fabric material reads dark and knitted)
local WOOD = { color = rgb(196, 152, 104), finish = Build.Finish.Wood }
local INWALL = { color = rgb(238, 238, 234), finish = Build.Finish.Plaster }
local CARPET = { color = rgb(126, 136, 138), finish = Build.Finish.Fabric }
local FABRIC = { color = rgb(18, 104, 108), finish = Build.Finish.Fabric } -- teal seats
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 248, 236), finish = { material = Enum.Material.Neon }, shadow = false }
-- wrapped linen bales and folded linen (MaterialService GL_BW*, printed with the brand and contents)
local function bale(variant, tint)
	return { color = tint or rgb(255, 255, 255), finish = { material = Enum.Material.Plastic, variant = variant } }
end
local LOADS = {
	bale("GL_BWTowels"), bale("GL_BWSheets"), bale("GL_BWTable"),
	bale("GL_BWTowels", rgb(236, 244, 250)), bale("GL_BWSheets", rgb(252, 248, 238)),
}
local function folded(tint)
	return { color = tint or rgb(252, 252, 250), finish = { material = Enum.Material.Fabric, variant = "GL_BWFolded" } }
end
local STACKS = { folded(), folded(), folded(rgb(250, 244, 230)), folded(rgb(214, 236, 232)), folded(rgb(222, 232, 244)) }
local BIN_CLEAN = { color = rgb(18, 112, 116), finish = { material = Enum.Material.Plastic } }
local BIN_SOILED = { color = rgb(112, 118, 126), finish = { material = Enum.Material.Plastic } }
local BAGS = { color = rgb(126, 148, 172), finish = Build.Finish.Fabric } -- soiled linen in blue-grey bags
local LEVELS = { FLOOR, 6.4, 12.0 } -- the bottoms of the loads: the floor, then two beam levels
local RACK_TOP = 17.6

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("BrightwaterLinen") or Build.model(cp, "BrightwaterLinen", {
		Business = "Brightwater Linen",
		Site = 32,
		SiteName = "Linen supply",
		PlannedJobType = "LinenDelivery", -- inert until a later milestone (never JobType)
		PlannedAddress = "The Service Road, beside the laundry",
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

-- A plate along X from xA to xB on the arch's chord between points k0 and k1: `thick` thick, its
-- inner face `off` out from the chord (negative: below it); `extra` lengthens it to close the joints.
local function chordPart(parent, name, xA, xB, k0, k1, thick, off, look, extra)
	local dz, dy = AZ[k1] - AZ[k0], AY[k1] - AY[k0]
	local len = math.sqrt(dz * dz + dy * dy)
	local n = V(0, dz / len, -dy / len)
	local mid = V((xA + xB) / 2, (AY[k0] + AY[k1]) / 2, (AZ[k0] + AZ[k1]) / 2) + n * (off + thick / 2)
	return Build.part(parent, name, V(xB - xA, thick, len + (extra or 0)), CFrame.fromMatrix(mid, V(1, 0, 0), n), look)
end

-- The arch-topped wall above the eaves between x = xa and xb: a block and a wedge under each panel.
local function gable(parent, xa, xb, look)
	for k = 0, N - 1 do
		local zA, zB, yA, yB = AZ[k], AZ[k + 1], AY[k], AY[k + 1]
		local lo, hi = math.min(yA, yB), math.max(yA, yB)
		if lo > EAVE + 0.01 then WB.rect(parent, "Gable", xa, zA, xb, zB, EAVE, lo, look) end
		if hi - lo > 0.01 then
			local cf = CFrame.new((xa + xb) / 2, (lo + hi) / 2, (zA + zB) / 2)
			if yA > yB then cf = cf * CFrame.Angles(0, math.pi, 0) end -- high end toward -Z
			Build.part(parent, "GableTop", V(xb - xa, hi - lo, zB - zA), cf, { class = "WedgePart", color = look.color, finish = look.finish })
		end
	end
end

-- Glazing in a wall opening: the pane 0.5 in from the face, teal frames, a sill, mullions every ~step.
local function glazing(parent, f, a0, a1, y0, y1, look, step)
	onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, look)
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, TEAL)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, TEAL)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, TEAL)
	onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, TEAL)
	onFace(parent, f, "Sill", a0 - 0.15, a1 + 0.15, y0 - 0.3, y0, -0.7, 0.2, SILL)
	local n = math.floor((a1 - a0) / (step or 3.0) + 0.5)
	for k = 1, n - 1 do
		local a = a0 + k * (a1 - a0) / n
		onFace(parent, f, "Mullion", a - 0.1, a + 0.1, y0, y1, -0.7, -0.3, TEAL)
	end
end

local function slotHoles(xs)
	local h = {}
	for _, x in xs do table.insert(h, { x - 0.8, x + 0.8, SLOT[1], SLOT[2] }) end
	return h
end

-- The pieces of a vertical line at `a` from y0 to y1, round the openings it crosses.
local function vspan(a, y0, y1, holes)
	local cuts = {}
	for _, h in holes do
		if a > h[1] - 0.2 and a < h[2] + 0.2 then table.insert(cuts, { h[3], h[4] }) end
	end
	table.sort(cuts, function(p, q) return p[1] < q[1] end)
	local out, y = {}, y0
	for _, c in cuts do
		if c[1] > y then table.insert(out, { y, c[1] }) end
		y = math.max(y, c[2])
	end
	if y1 > y then table.insert(out, { y, y1 }) end
	return out
end

local function letters(parent, x0, z0, x1, z1, y0, y1, face, text, color, pps)
	return WB.signText(WB.rect(parent, "Letters", x0, z0, x1, z1, y0, y1, GHOST), face, text, SANS, color or TEAL_TEXT, pps or 24)
end

-- The brand mark: a teal disc with three white waves, on a wall facing `n`, centred at `at`.
local function badge(parent, at, n, d)
	local p = Build.part(parent, "Badge", V(0.3, d, d), CFrame.fromMatrix(at + n * 0.15, n, V(0, 1, 0)), { color = TEALP.color, shape = Enum.PartType.Cylinder })
	WB.signText(p, Enum.NormalId.Right, "≈", SANS, WHITE_TEXT, 40)
	return p
end

-- Keeps scaled sign text inside its panel (bold JosefinSans can overrun the edges).
local function padded(gui)
	local lab = gui:FindFirstChildOfClass("TextLabel")
	lab.Size = UDim2.fromScale(0.86, 0.84)
	lab.Position = UDim2.fromScale(0.07, 0.08)
	return gui
end

-- A post sign with a teal panel, read from both sides.
local function postSign(parent, at, alongZ, w, h, text)
	local s = WB.model(parent, "Sign")
	local hw = w / 2
	-- (Julie's playtest 2026-12-20, section 5) the panel is a little thicker than the posts (0.36 to
	-- their 0.3), so they sit inside it, and they stop 0.1 under its top: nothing of a post shows
	-- across either face or above, only below the panel
	local t = 0.18
	for _, d in { -hw + 0.3, hw - 0.3 } do
		local x, z = at.X + (alongZ and 0 or d), at.Z + (alongZ and d or 0)
		WB.rect(s, "Post", x - 0.15, z - 0.15, x + 0.15, z + 0.15, at.Y, at.Y + h + 3.9, DARK)
	end
	local p
	if alongZ then
		p = WB.rect(s, "Panel", at.X - t, at.Z - hw, at.X + t, at.Z + hw, at.Y + 4.0, at.Y + 4.0 + h, TEALP)
		padded(WB.signText(p, Enum.NormalId.Left, text, SANS, WHITE_TEXT, 40))
		padded(WB.signText(p, Enum.NormalId.Right, text, SANS, WHITE_TEXT, 40))
	else
		p = WB.rect(s, "Panel", at.X - hw, at.Z - t, at.X + hw, at.Z + t, at.Y + 4.0, at.Y + 4.0 + h, TEALP)
		padded(WB.signText(p, Enum.NormalId.Front, text, SANS, WHITE_TEXT, 40))
		padded(WB.signText(p, Enum.NormalId.Back, text, SANS, WHITE_TEXT, 40))
	end
	return s
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function LN.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/32 Linen supply"), "CommercePark")
	local wb = workspace:FindFirstChild("Westbridge")
	local cut = K.cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Brightwater truck well")
	local cp = wb and wb:FindFirstChild("CommercePark")
	cut += K.cutOut(cp and cp:FindFirstChild("Aprons"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Brightwater truck well")
	m:SetAttribute("PartsCut", cut)
	-- the truck well: a level pad into the loading court, a ramp up to the apron, retaining walls with
	-- rails outside the court
	local w = WB.model(m, "TruckWell")
	WB.rect(w, "Pad", WELL.rampAt, WELL.z0 + 1, WELL.x1, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.x0, WELL.z0 + 1, WELL.rampAt, WELL.z1 - 1, WELL.base, WELL.pad, CONCRETE)
	Build.part(w, "Ramp", V(WELL.z1 - WELL.z0 - 2, APRON_Y - WELL.pad, WELL.rampAt - WELL.x0), CFrame.new((WELL.x0 + WELL.rampAt) / 2, (WELL.pad + APRON_Y) / 2, (WELL.z0 + WELL.z1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	WB.rect(w, "DockFace", DOCKX - 0.04, WELL.z0 + 1, DOCKX + 1, WELL.z1 - 1, WELL.base, 0, CONCRETE)
	WB.rect(w, "Drain", WELL.x1 - 2.8, WELL.z0 + 3, WELL.x1 - 2, WELL.z1 - 3, WELL.pad, WELL.pad + 0.03, DARK)
	for k = 1, #DOCKS - 1 do -- lane lines between the docks
		local z = (DOCKS[k] + DOCKS[k + 1]) / 2
		WB.rect(w, "LaneLine", WELL.rampAt, z - 0.15, WELL.x1 - 1, z + 0.15, WELL.pad, WELL.pad + 0.02, L.yellow)
	end
	for _, z in { WELL.z0, WELL.z1 - 1 } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, APRON_Y, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, COURT.x0, z + 1, APRON_Y, APRON_Y + 0.04, L.yellow)
		for x = WELL.x0 + 2, COURT.x0 - 2, 8 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, APRON_Y, APRON_Y + 3.6, SAFETY)
		end
		for _, y in { 2.0, 3.6 } do
			WB.rect(w, "Rail", WELL.x0 + 2, z + 0.35, COURT.x0 - 1, z + 0.65, APRON_Y + y - 0.15, APRON_Y + y + 0.15, SAFETY)
		end
	end
	WB.noGrass(w, WELL.x0, WELL.z0, WELL.x1, WELL.z1)
	-- the van lane south of the building, off the apron: deep enough for a van to swing round and
	-- back up to the door; a marked bay at the door, a ramp up to it
	local vl = WB.model(m, "VanLane")
	WB.rect(vl, "Lane", B.x0, B.z1, -300, -544, 0, APRON_Y, L.asphalt)
	WB.noGrass(vl, B.x0, B.z1, -300, -544)
	for _, x in { VAN.x0 - 0.6, VAN.x1 + 0.6 } do
		WB.rect(vl, "BayLine", x - 0.15, -573.6, x + 0.15, -557, APRON_Y, APRON_Y + 0.02, L.yellow)
	end
	Build.part(vl, "DoorRamp", V(VAN.x1 - VAN.x0, FLOOR - APRON_Y, 2.4), CFrame.new((VAN.x0 + VAN.x1) / 2, APRON_Y + (FLOOR - APRON_Y) / 2, B.z1 + 1.2) * CFrame.Angles(0, math.pi, 0), { class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish })
	-- behind (north): the service walk from the apron to the plaza, a bin pad, a planted strip with oaks
	local pr = Random.new(232)
	local rear = WB.model(m, "Rear")
	WB.rect(rear, "ServiceWalk", B.x0 + 4, B.z0 - 4, B.x1, B.z0, 0, FLOOR, L.walk)
	Build.part(rear, "Ramp", V(4, FLOOR - APRON_Y, 4), CFrame.new(B.x0 + 2, APRON_Y + (FLOOR - APRON_Y) / 2, B.z0 - 2) * CFrame.Angles(0, math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	WB.rect(rear, "BinPad", -330, -640, -316, B.z0 - 4, 0, FLOOR, L.walk)
	WB.rect(rear, "Dumpster", -328.6, -639.6, -322.6, -637.2, FLOOR + 0.4, FLOOR + 4.2, TEAL)
	WB.rect(rear, "DumpsterLid", -328.7, -639.7, -322.5, -637.1, FLOOR + 4.2, FLOOR + 4.4, { color = rgb(30, 30, 32) })
	WB.rect(rear, "RecycleBin", -320.8, -639.4, -317.6, -637.4, FLOOR + 0.3, FLOOR + 3.6, { color = rgb(40, 86, 150) })
	for _, x in { -328, -323.2 } do WB.rect(rear, "Caster", x - 0.3, -638.7, x + 0.3, -638.1, FLOOR, FLOOR + 0.4, DARK) end
	WB.noGrass(rear, B.x0, -640, B.x1, B.z0)
	WB.rect(rear, "Mulch", -312, -647, -262, -638, 0, 0.1, L.mulch)
	WB.noGrass(rear, -312, -647, -262, -638)
	for x = -310.5, -263.5, 3.1 do
		Scene.place(rear, "Boxwood", CFrame.new(x, 0.1, -638.9) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(0.75, 0.9))
	end
	for i, x in { -304, -287, -270 } do
		WB.tree(rear, "StoreOak", x, -643, 0.5, 700 + i, 0.1)
		for _, d in { { -2.8, "ParkHydrangea" }, { 2.8, "ParkGrass" } } do
			Scene.place(rear, d[2], CFrame.new(x + d[1], 0.1, -643.6) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), 1)
		end
	end
	-- the south side: a walk from the staff door to the van lane, planting with two maples
	local so = WB.model(m, "South")
	WB.rect(so, "Walk", -300, B.z1, -276, B.z1 + 3, 0, FLOOR, L.walk)
	Build.part(so, "Ramp", V(3, FLOOR - APRON_Y, 2), CFrame.new(-301, APRON_Y + (FLOOR - APRON_Y) / 2, B.z1 + 1.5) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	WB.noGrass(so, -302, B.z1, -276, B.z1 + 3)
	WB.rect(so, "Mulch", -296, -570, -262, -560, 0, 0.1, L.mulch)
	WB.noGrass(so, -296, -570, -262, -560)
	for i, x in { -288, -270 } do
		WB.tree(so, "StoreMaple", x, -565, 0.5, 720 + i, 0.1)
		for _, d in { { -3, "Boxwood" }, { 3, "ParkHydrangea" } } do
			Scene.place(so, d[2], CFrame.new(x + d[1], 0.1, -563.4) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), 0.9)
		end
	end
	-- the entrance plaza: pavers from the car-park walkway to the doors, white planting either side,
	-- bike hoops and a bench, two small maples, the monument sign at the corner
	local pl = WB.model(m, "Plaza")
	WB.rect(pl, "Pavers", B.x1, ENTRY.z0, -238, ENTRY.z1, 0, FLOOR, L.pavers)
	WB.noGrass(pl, B.x1, ENTRY.z0, -238, ENTRY.z1)
	for bi, bd in { { -628, -614 }, { -592, -578 } } do
		WB.rect(pl, "BedCurb", -254, bd[1], -240, bd[2], 0, 0.5, SILL)
		WB.rect(pl, "BedSoil", -253.7, bd[1] + 0.3, -240.3, bd[2] - 0.3, 0.5, 0.55, L.mulch)
		WB.noGrass(pl, -254, bd[1], -240, bd[2])
		local function plant(kind, x, z, s0, s1)
			Scene.place(pl, kind, CFrame.new(x, 0.55, z) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(s0, s1))
		end
		-- layered like a commercial bed: shrubs at the back, grasses and salvia, a low edge to the walk
		local k = 0
		for z = bd[1] + 1.4, bd[2] - 1.2, 2.6 do
			k += 1
			plant(({ "ParkHydrangea", "Boxwood", "ParkGrass" })[(k - 1) % 3 + 1], -252.6, z, 0.8, 1.0)
		end
		for z = bd[1] + 2.0, bd[2] - 1.8, 3.0 do
			k += 1
			plant(k % 2 == 0 and "ParkSalvia" or "ParkGrass", -249.4, z, 0.8, 1.0)
		end
		local tz = bi == 1 and -621 or -585
		plant("ParkPhlox", -246, tz - 3.6, 0.85, 1.0)
		plant("ParkPhlox", -246, tz + 3.6, 0.85, 1.0)
		for z = bd[1] + 1.0, bd[2] - 0.9, 1.8 do
			k += 1
			plant(k % 2 == 0 and "ParkAlyssum" or "ParkCatmint", -241.6, z, 0.85, 1.0)
		end
	end
	WB.tree(pl, "StoreMaple", -246, -621, 0.42, 731, 0.55)
	WB.tree(pl, "StoreMaple", -246, -585, 0.42, 732, 0.55)
	for i = 0, 1 do K.bikeHoop(pl, V(-242, FLOOR, -609.6 + i * 2.8)) end
	K.bike(pl, "Bicycle", V(-242, FLOOR, -609.6), false)
	WB.bench(pl, V(-242, FLOOR, -596.4), V(-242, FLOOR, -620))
	local mo = WB.model(pl, "Monument")
	WB.rect(mo, "Plinth", -243.4, -639, -241.6, -630, 0, 1.2, PLINTH) -- north of the bed
	WB.rect(mo, "Panel", -243.2, -638.8, -241.8, -630.2, 1.2, 5.6, PANEL)
	letters(mo, -241.78, -636.4, -241.76, -630.8, 2.6, 4.4, Enum.NormalId.Right, "brightwater", TEAL_TEXT, 32)
	letters(mo, -241.78, -636.0, -241.76, -631.2, 1.7, 2.5, Enum.NormalId.Right, "LINEN  SERVICE", TEAL_TEXT, 32)
	badge(mo, V(-241.8, 3.5, -637.6), V(1, 0, 0), 1.6)
	WB.noGrass(mo, -244, -639.5, -241, -629.5)
	-- for drivers on the Service Road
	postSign(m, V(-386, APRON_Y, -634), true, 7, 3.2, "BRIGHTWATER LINEN\nTrucks: docks 1–3\nVans: south door")
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------
function LN.shell()
	local m = section("Shell")
	WB.rect(m, "Floor", DOCKX, B.z0, B.x1, B.z1, 0, FLOOR, FLOORC)
	for _, z in { { B.z0, COURT.z0 }, { COURT.z1, B.z1 } } do WB.rect(m, "Floor", B.x0, z[1], DOCKX, z[2], 0, FLOOR, FLOORC) end
	WB.noGrass(m, B.x0 - 1, B.z0 - 1, B.x1 + 1, B.z1 + 1)
	-- walls: white precast panels; the west face open over the loading court between two piers
	local wl = WB.model(m, "Walls")
	local nH, sH = slotHoles(NORTH_SLOTS), slotHoles(SOUTH_SLOTS)
	table.insert(nH, STAFF_N)
	table.insert(sH, STAFF_S)
	table.insert(sH, { VAN.x0, VAN.x1, FLOOR, VAN.h })
	wall(wl, "Panel", true, B.x0, B.x1, B.z0, B.z0 + 1, 0, EAVE, nH, PANEL)
	wall(wl, "Panel", true, B.x0, B.x1, B.z1 - 1, B.z1, 0, EAVE, sH, PANEL)
	wall(wl, "Panel", false, B.z0 + 1, B.z1 - 1, B.x0, B.x0 + 1, 0, EAVE, { { COURT.z0, COURT.z1, 0, COURT.h } }, PANEL)
	WB.rect(wl, "Pier", B.x0 + 1, B.z0 + 1, DOCKX, COURT.z0, 0, COURT.h, PANEL)
	WB.rect(wl, "Pier", B.x0 + 1, COURT.z1, DOCKX, B.z1 - 1, 0, COURT.h, PANEL)
	local dockHoles = {}
	for _, c in DOCKS do table.insert(dockHoles, { c - 4.5, c + 4.5, FLOOR, 10.8 }) end
	wall(wl, "Panel", false, B.z0 + 1, B.z1 - 1, DOCKX, DOCKX + 1, 0, EAVE, dockHoles, PANEL)
	wall(wl, "Panel", false, B.z0 + 1, B.z1 - 1, B.x1 - 1, B.x1, 0, EAVE, EAST_HOLES, PANEL)
	wall(wl, "Inner", false, B.z0 + 1, B.z1 - 1, FRONT.x0 - 1, FRONT.x0, FLOOR, EAVE, { BACK_DOOR }, INWALL)
	-- the arched gables: the west face, the hall's west end behind the court, the front block's back
	-- wall and the east face
	local gb = WB.model(m, "Gables")
	gable(gb, B.x0, B.x0 + 1, PANEL)
	gable(gb, DOCKX, DOCKX + 1, PANEL)
	gable(gb, FRONT.x0 - 1, FRONT.x0, INWALL)
	gable(gb, B.x1 - 1, B.x1, PANEL)
	-- the barrel roof: standing-seam panels, skylights along the crown over the hall, teal arches on
	-- both ends, gutters and downpipes
	local rf = WB.model(m, "Roof")
	for k = 0, N - 1 do
		if k == N / 2 - 1 or k == N / 2 then
			local a = B.x0 - 0.8
			for _, s in SKYLIGHTS do
				chordPart(rf, "Roof", a, s[1], k, k + 1, 0.6, 0, ROOFM, 0.25)
				chordPart(rf, "Skylight", s[1], s[2], k, k + 1, 0.3, 0.15, SKY, 0.25)
				a = s[2]
			end
			chordPart(rf, "Roof", a, B.x1 + 0.8, k, k + 1, 0.6, 0, ROOFM, 0.25)
		else
			chordPart(rf, "Roof", B.x0 - 0.8, B.x1 + 0.8, k, k + 1, 0.6, 0, ROOFM, 0.25)
		end
	end
	for _, xs in { { B.x0 - 1.1, B.x0 - 0.7 }, { B.x1 + 0.7, B.x1 + 1.1 } } do
		for k = 0, N - 1 do chordPart(rf, "Arch", xs[1], xs[2], k, k + 1, 1.8, -0.9, TEAL, 0.3) end
	end
	WB.rect(rf, "Gutter", B.x0 - 0.8, B.z0 - 0.55, B.x1 + 0.8, B.z0, EAVE - 0.4, EAVE + 0.15, TEAL)
	WB.rect(rf, "Gutter", B.x0 - 0.8, B.z1, B.x1 + 0.8, B.z1 + 0.55, EAVE - 0.4, EAVE + 0.15, TEAL)
	for _, p in { { B.z0, -1, -344.5 }, { B.z0, -1, -259.5 }, { B.z1, 1, -344.5 }, { B.z1, 1, -259.5 } } do
		onFace(rf, { runsX = true, t = p[1], out = p[2] }, "Downpipe", p[3] - 0.2, p[3] + 0.2, 0, EAVE - 0.4, 0.05, 0.45, TEAL)
	end
	-- the charcoal plinth and the panel reveals
	local tr = WB.model(m, "Trim")
	local faces = {
		{ runsX = true, t = B.z0, out = -1, a0 = B.x0, a1 = B.x1, holes = nH },
		{ runsX = true, t = B.z1, out = 1, a0 = B.x0, a1 = B.x1, holes = sH },
		{ runsX = false, t = B.x1, out = 1, a0 = B.z0, a1 = B.z1, holes = EAST_HOLES },
	}
	for _, f in faces do
		for _, s in runs(f.a0, f.a1, f.holes, 0.9) do onFace(tr, f, "Plinth", s[1], s[2], 0, 1.6, 0, 0.15, PLINTH) end
		for _, s in runs(f.a0, f.a1, f.holes, 11) do onFace(tr, f, "Reveal", s[1], s[2], 10.9, 11.1, 0, 0.04, REVEAL) end
	end
	for _, z in { { B.z0, COURT.z0 }, { COURT.z1, B.z1 } } do
		onFace(tr, { runsX = false, t = B.x0, out = -1 }, "Plinth", z[1], z[2], 0, 1.6, 0, 0.15, PLINTH)
	end
	for fi = 1, 2 do
		local f = faces[fi]
		for i = 1, 9 do
			local a = B.x0 + i * 9.2
			for _, s in vspan(a, 1.6, EAVE - 0.6, f.holes) do onFace(tr, f, "Reveal", a - 0.12, a + 0.12, s[1], s[2], 0, 0.04, REVEAL) end
		end
	end
	for _, a in { B.z0 + 9, B.z1 - 9 } do
		for _, s in vspan(a, 1.6, EAVE - 0.6, EAST_HOLES) do onFace(tr, faces[3], "Reveal", a - 0.12, a + 0.12, s[1], s[2], 0, 0.04, REVEAL) end
	end
	-- windows: tall slots in the long walls, ribbon windows in the east face
	local wn = WB.model(m, "Windows")
	for _, x in NORTH_SLOTS do glazing(wn, faces[1], x - 0.8, x + 0.8, SLOT[1], SLOT[2], TINT) end
	for _, x in SOUTH_SLOTS do glazing(wn, faces[2], x - 0.8, x + 0.8, SLOT[1], SLOT[2], TINT) end
	for i = 2, 5 do
		local h = EAST_HOLES[i]
		glazing(wn, faces[3], h[1], h[2], h[3], h[4], i <= 3 and GLASS or TINT, 2.8)
	end
	-- the curtain wall: two storeys of glass in teal frames, the doors open behind the fixed glass
	local cw = WB.model(m, "CurtainWall")
	local ef = faces[3]
	local dz0, dz1 = -605, -601
	onFace(cw, ef, "Glass", ENTRY.z0, dz0, FLOOR, 10.2, -0.6, -0.5, GLASS)
	onFace(cw, ef, "Glass", dz1, ENTRY.z1, FLOOR, 10.2, -0.6, -0.5, GLASS)
	onFace(cw, ef, "Glass", dz0, dz1, 9.3, 10.2, -0.6, -0.5, GLASS)
	onFace(cw, ef, "Glass", ENTRY.z0, ENTRY.z1, 11.2, CW_TOP, -0.6, -0.5, GLASS)
	onFace(cw, ef, "Spandrel", ENTRY.z0, ENTRY.z1, 10.2, 11.2, -0.7, -0.2, TEAL)
	onFace(cw, ef, "Frame", ENTRY.z0, ENTRY.z0 + 0.35, FLOOR, CW_TOP, -0.7, -0.2, TEAL)
	onFace(cw, ef, "Frame", ENTRY.z1 - 0.35, ENTRY.z1, FLOOR, CW_TOP, -0.7, -0.2, TEAL)
	onFace(cw, ef, "Frame", ENTRY.z0, ENTRY.z1, CW_TOP - 0.35, CW_TOP, -0.7, -0.2, TEAL)
	for _, s in { { ENTRY.z0, dz0 }, { dz1, ENTRY.z1 } } do onFace(cw, ef, "Frame", s[1], s[2], FLOOR, FLOOR + 0.3, -0.7, -0.2, TEAL) end
	for k = 1, 5 do
		local z = ENTRY.z0 + k * 3
		local y0 = (z > dz0 and z < dz1) and 9.3 or FLOOR
		onFace(cw, ef, "Mullion", z - 0.12, z + 0.12, y0, CW_TOP, -0.7, -0.25, TEAL)
	end
	onFace(cw, ef, "Transom", dz0, dz1, 9.0, 9.3, -0.7, -0.25, TEAL)
	for _, z in { dz0 - 0.15, dz1 } do onFace(cw, ef, "Jamb", z, z + 0.15, FLOOR, 9.0, -0.7, -0.25, TEAL) end
	for _, z in { dz0 - 2.0, dz1 } do
		WB.rect(cw, "DoorLeaf", B.x1 - 1.0, z, B.x1 - 0.85, z + 2.0, FLOOR, 9.0, { color = GLASS.color, finish = GLASS.finish, transparency = 0.55, collide = false })
	end
	-- (Level 12, 2026-12-24) the inside cleaning job's way in, agreed with Gameplay: the curtain wall's doors,
	-- facing out east onto the plaza (the WorkEntrance tag the route guide leads to; nothing visible)
	WB.workEntrance(cw, V(B.x1 - 0.5, FLOOR, (dz0 + dz1) / 2), V(1, 0, 0), "Brightwater Linen", "front doors")
	-- the entrance canopy: a thin white slab with a timber soffit and a teal edge, on tie rods
	local cn = WB.model(m, "Canopy")
	WB.rect(cn, "Canopy", B.x1, -611, B.x1 + 8, -595, 9.7, 10.3, SMOOTH)
	WB.rect(cn, "Soffit", B.x1, -610.8, B.x1 + 7.8, -595.2, 9.62, 9.7, TIMBER)
	WB.rect(cn, "Edge", B.x1 + 7.8, -611.1, B.x1 + 8.15, -594.9, 9.55, 10.45, TEAL)
	for _, z in { -609.5, -596.5 } do
		local a, b = V(B.x1, 16.5, z), V(B.x1 + 7.4, 10.3, z)
		local len = (b - a).Magnitude
		Build.part(cn, "TieRod", V(0.22, 0.22, len), CFrame.lookAt(a, b) * CFrame.new(0, 0, -len / 2), DARK)
	end
	for _, z in { -606, -600 } do
		local f = WB.rect(cn, "Downlight", B.x1 + 3.4, z - 0.6, B.x1 + 4.6, z + 0.6, 9.56, 9.62, NEON)
		light(f, Enum.NormalId.Bottom, 1.2, 16)
		f:AddTag("WestbridgeNightLight")
	end
	-- staff doors, each with a small teal canopy and a wall light
	local sd = WB.model(m, "StaffDoors")
	for _, d in { { faces[1], STAFF_N }, { faces[2], STAFF_S } } do
		local f, h = d[1], d[2]
		onFace(sd, f, "StaffDoor", h[1], h[2], FLOOR, 8.8, -0.6, -0.4, { color = rgb(214, 216, 214), finish = Build.Finish.Metal })
		onFace(sd, f, "DoorFrame", h[1] - 0.25, h[2] + 0.25, 8.8, 9.1, -0.1, 0.1, TEAL)
		onFace(sd, f, "DoorCanopy", h[1] - 1, h[2] + 1, 10.6, 10.9, 0, 2.2, TEAL)
		local lens = onFace(sd, f, "WallLight", h[2] + 1.4, h[2] + 2.2, 9.6, 10.3, 0, 0.5, NEON)
		light(lens, nil, 0.8, 14)
		lens:AddTag("WestbridgeNightLight")
	end
	-- the brand: on both gables, on both long walls; the teal portal round the loading court
	local sg = WB.model(m, "Signs")
	letters(sg, B.x1 + 0.22, -616, B.x1 + 0.24, -590, 21.2, 25.2, Enum.NormalId.Right, "brightwater")
	letters(sg, B.x1 + 0.22, -610, B.x1 + 0.24, -596, 19.75, 20.95, Enum.NormalId.Right, "LINEN  SERVICE", TEAL_TEXT, 32)
	letters(sg, B.x0 - 0.24, -615, B.x0 - 0.22, -591, 17.8, 21.4, Enum.NormalId.Left, "brightwater")
	badge(sg, V(B.x0, 24.7, -603), V(-1, 0, 0), 4.0)
	letters(sg, -298, B.z0 - 0.24, -266, B.z0 - 0.22, 16.2, 20.6, Enum.NormalId.Front, "brightwater")
	badge(sg, V(-261.5, 18.4, B.z0), V(0, 0, -1), 4.4)
	letters(sg, -298, B.z1 + 0.22, -266, B.z1 + 0.24, 16.2, 20.6, Enum.NormalId.Back, "brightwater")
	badge(sg, V(-302.5, 18.4, B.z1), V(0, 0, 1), 4.4)
	local pf = { runsX = false, t = B.x0, out = -1 }
	onFace(sg, pf, "Portal", COURT.z0 - 1.2, COURT.z0, 0, COURT.h + 1.2, 0, 0.8, TEAL)
	onFace(sg, pf, "Portal", COURT.z1, COURT.z1 + 1.2, 0, COURT.h + 1.2, 0, 0.8, TEAL)
	onFace(sg, pf, "Portal", COURT.z0, COURT.z1, COURT.h, COURT.h + 1.2, 0, 0.8, TEAL)
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks
----------------------------------------------------------------------------------------------------
function LN.docks()
	local m = section("Docks")
	local face = { runsX = false, t = DOCKX, out = -1 }
	for i, c in DOCKS do
		local d = WB.model(m, "Dock" .. i, { Dock = i, Goods = DOCK_GOODS[i] })
		local open = i ~= 1 -- the clean docks are open; soiled returns closed between loads
		onFace(d, face, "ShelterSide", c - 5.7, c - 4.5, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, face, "ShelterSide", c + 4.5, c + 5.7, FLOOR, 12.8, 0, 1.6, SHELTER)
		onFace(d, face, "ShelterHead", c - 5.7, c + 5.7, 10.8, 12.8, 0, 1.6, SHELTER)
		onFace(d, face, "Nosing", c - 4.5, c + 4.5, FLOOR - 0.35, FLOOR, -0.02, 0.05, SAFETY)
		for _, s in { -1, 1 } do -- laminated rubber bumpers on steel plates, 1 out from the wall
			local bc = c + s * 3.6
			onFace(d, face, "BumperPlate", bc - 0.8, bc + 0.8, -1.9, 0.4, 0, 0.12, METAL)
			onFace(d, face, "Bumper", bc - 0.6, bc + 0.6, -1.7, 0.3, 0.12, 1.0, RUBBER)
			for _, y in { -1.0, -0.3 } do
				onFace(d, face, "BumperGroove", bc - 0.62, bc + 0.62, y - 0.04, y + 0.04, 0.12, 1.01, { color = rgb(14, 14, 16), shadow = false })
			end
		end
		WB.rect(d, "Leveler", DOCKX + 1, c - 3.6, DOCKX + 7, c + 3.6, FLOOR, FLOOR + 0.06, { color = rgb(128, 130, 132), finish = { material = Enum.Material.DiamondPlate } })
		WB.rect(d, "DoorHood", DOCKX + 1.0, c - 4.9, DOCKX + 2.4, c + 4.9, 10.9, 12.5, METAL)
		if open then -- door up: strip curtains hang in the opening
			for k = 0, 5 do
				WB.rect(d, "Strip", DOCKX + 1.6, c - 4.5 + k * 1.5 + 0.04, DOCKX + 1.7, c - 3.0 + k * 1.5 - 0.04, FLOOR + 0.3, 10.8, STRIP)
			end
		else -- door down: a white ribbed sectional door with a vision strip
			WB.rect(d, "Door", DOCKX + 0.55, c - 4.5, DOCKX + 0.8, c + 4.5, FLOOR, 10.8, { color = rgb(232, 234, 232), finish = Build.Finish.Metal })
			for y = FLOOR + 2.0, 10.0, 2.0 do
				WB.rect(d, "DoorRib", DOCKX + 0.5, c - 4.5, DOCKX + 0.55, c + 4.5, y - 0.06, y + 0.06, JOINT)
			end
			WB.rect(d, "VisionStrip", DOCKX + 0.5, c - 3.6, DOCKX + 0.56, c + 3.6, 6.4, 7.0, TINT)
		end
		-- the number and what the dock takes, signal lights (green: come in; red: wait), a dock light
		local num = onFace(d, face, "Number", c - 3.4, c - 1.2, 13.2, 14.6, 0, 0.2, TEALP)
		WB.signText(num, Enum.NormalId.Left, tostring(i), SANS, WHITE_TEXT, 40)
		local lab = onFace(d, face, "Goods", c - 1.0, c + 3.8, 13.2, 14.6, 0, 0.2, i == 1 and { color = rgb(120, 128, 136) } or SEA)
		WB.signText(lab, Enum.NormalId.Left, DOCK_GOODS[i], SANS, i == 1 and WHITE_TEXT or TEAL_TEXT, 40)
		onFace(d, face, "Signal", c + 6.2, c + 7.0, 6.8, 9.2, 0, 0.5, DARK)
		onFace(d, face, "RedLamp", c + 6.3, c + 6.9, 8.2, 8.9, 0.5, 0.56, { color = rgb(220, 40, 30), finish = { material = open and Enum.Material.SmoothPlastic or Enum.Material.Neon }, shadow = false })
		onFace(d, face, "GreenLamp", c + 6.3, c + 6.9, 7.1, 7.8, 0.5, 0.56, { color = rgb(40, 200, 80), finish = { material = open and Enum.Material.Neon or Enum.Material.SmoothPlastic }, shadow = false })
		onFace(d, face, "LampArm", c - 7.0, c - 6.7, 10.6, 10.9, 0, 3.5, DARK)
		onFace(d, face, "LampHead", c - 7.4, c - 6.3, 9.8, 10.8, 2.9, 4.0, DARK)
	end
	-- the loading court: a white soffit with a light over each truck position
	local ct = WB.model(m, "Court")
	WB.rect(ct, "Soffit", B.x0 + 1, COURT.z0, DOCKX, COURT.z1, COURT.h, COURT.h + 0.6, SMOOTH)
	for _, c in DOCKS do
		local f = WB.rect(ct, "CourtLight", B.x0 + 4, c - 0.8, B.x0 + 5.6, c + 0.8, COURT.h - 0.08, COURT.h, NEON)
		light(f, Enum.NormalId.Bottom, 1.4, 18)
		f:AddTag("WestbridgeNightLight")
	end
	-- the van door: up, a hood inside, teal jambs and head, a sign, bollards on the lane
	local vd = WB.model(m, "VanDoor")
	local south = { runsX = true, t = B.z1, out = 1 }
	WB.rect(vd, "DoorHood", VAN.x0 - 0.4, B.z1 - 2.4, VAN.x1 + 0.4, B.z1 - 1.0, VAN.h + 0.1, VAN.h + 1.7, METAL)
	onFace(vd, south, "Jamb", VAN.x0 - 0.4, VAN.x0, FLOOR, VAN.h + 0.4, 0, 0.3, TEAL)
	onFace(vd, south, "Jamb", VAN.x1, VAN.x1 + 0.4, FLOOR, VAN.h + 0.4, 0, 0.3, TEAL)
	onFace(vd, south, "Head", VAN.x0 - 0.4, VAN.x1 + 0.4, VAN.h, VAN.h + 0.4, 0, 0.3, TEAL)
	local vs = onFace(vd, south, "VanSign", VAN.x0 + 1.5, VAN.x1 - 1.5, VAN.h + 1.0, VAN.h + 2.4, 0, 0.2, TEALP)
	WB.signText(vs, Enum.NormalId.Back, "VAN LOADING", SANS, WHITE_TEXT, 40)
	for _, x in { VAN.x0 - 1.2, VAN.x1 + 1.2 } do K.bollard(vd, x, B.z1 + 1.0, APRON_Y) end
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

-- A packing table: a white top on a steel frame, bundles being wrapped, a roll of film.
local function packTable(parent, r, x0, x1, z0, z1)
	local m = WB.model(parent, "PackTable")
	WB.rect(m, "Top", x0, z0, x1, z1, FLOOR + 3.0, FLOOR + 3.2, SMOOTH)
	WB.rect(m, "Shelf", x0 + 0.2, z0 + 0.2, x1 - 0.2, z1 - 0.2, FLOOR + 0.6, FLOOR + 0.8, METAL)
	for _, x in { x0 + 0.2, x1 - 0.4 } do
		for _, z in { z0 + 0.2, z1 - 0.4 } do WB.rect(m, "Leg", x, z, x + 0.2, z + 0.2, FLOOR, FLOOR + 3.0, DARK) end
	end
	local cz = (z0 + z1) / 2
	for x = x0 + 1.0, x1 - 1.6, 1.9 do
		if r:NextNumber() < 0.75 then
			WB.rect(m, "Bundle", x, cz - 0.7, x + 1.5, cz + 0.7, FLOOR + 3.2, FLOOR + 3.2 + r:NextNumber(0.7, 1.3), LOADS[r:NextInteger(1, #LOADS)])
		end
	end
	WB.rect(m, "Bundles", x0 + 0.4, z0 + 0.3, x1 - 0.4, z1 - 0.3, FLOOR + 0.8, FLOOR + 1.9, STACKS[r:NextInteger(1, #STACKS)])
	Build.part(m, "FilmRoll", V(1.6, 0.5, 0.5), CFrame.new(x1 - 0.9, FLOOR + 3.45, z0 + 0.45) * CFrame.Angles(0, math.pi / 2, 0), { color = rgb(226, 236, 240), finish = Build.Finish.Glass, transparency = 0.3, shape = Enum.PartType.Cylinder })
	return m
end

-- The hanging rail: tablecloths, chef coats and aprons on hangers along X at z.
local function clothRail(parent, r, x0, x1, z)
	local m = WB.model(parent, "HangingRail")
	for _, x in { x0, x1 } do
		WB.rect(m, "Post", x - 0.1, z - 0.1, x + 0.1, z + 0.1, FLOOR, FLOOR + 7.3, METAL)
		WB.rect(m, "Foot", x - 0.1, z - 1.0, x + 0.1, z + 1.0, FLOOR, FLOOR + 0.2, METAL)
	end
	WB.rect(m, "Rail", x0, z - 0.06, x1, z + 0.06, FLOOR + 7.0, FLOOR + 7.15, METAL)
	local looks = {
		{ color = rgb(250, 250, 248), finish = CLOTH }, { color = rgb(244, 238, 224), finish = CLOTH },
		{ color = rgb(250, 250, 248), finish = CLOTH }, { color = rgb(30, 32, 36), finish = CLOTH },
		{ color = rgb(150, 204, 196), finish = CLOTH }, { color = rgb(214, 216, 218), finish = CLOTH },
	}
	for x = x0 + 0.6, x1 - 0.5, 0.55 do
		local len = r:NextNumber(3.0, 5.6)
		WB.rect(m, "Cloth", x - 0.05, z - 0.9, x + 0.05, z + 0.9, FLOOR + 6.95 - len, FLOOR + 6.95, looks[r:NextInteger(1, #looks)])
	end
	return m
end

-- Steel shelving along Z against a wall, with stacks of folded linen. `gap` { z0, z1 }, if given,
-- leaves a way through (a post either side, no shelf or stack in it); the random stacks draw the
-- same numbers either way, so the rest of the building's linen is unchanged. `firstOnly` keeps only
-- the run before the gap (its stacks as before), the numbers again drawn the same.
local function linenShelves(parent, r, x0, x1, z0, z1, gap, firstOnly)
	local m = WB.model(parent, "Shelving")
	local runs = gap and { { z0, gap[1] }, { gap[2], z1 } } or { { z0, z1 } }
	if gap and firstOnly then runs = { runs[1] } end
	for _, x in { x0, x1 - 0.2 } do
		for _, run in runs do
			for _, z in { run[1], run[2] - 0.2 } do WB.rect(m, "Post", x, z, x + 0.2, z + 0.2, FLOOR, FLOOR + 8.4, METAL) end
		end
	end
	for _, y in { 1.0, 3.2, 5.4, 7.6 } do
		for _, run in runs do WB.rect(m, "Shelf", x0, run[1], x1, run[2], FLOOR + y - 0.1, FLOOR + y, METAL) end
		for z = z0 + 0.3, z1 - 2.2, 2.4 do
			if r:NextNumber() < 0.9 then
				local h, look = r:NextNumber(1.0, 1.8), STACKS[r:NextInteger(1, #STACKS)]
				if not (gap and z < gap[2] and z + 2.0 > gap[1]) and not (gap and firstOnly and z + 2.0 > gap[1]) then
					WB.rect(m, "Stack", x0 + 0.2, z, x1 - 0.2, z + 2.0, FLOOR + y, FLOOR + y + h, look)
				end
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
	for _, dx in { -2.4, 2.4 } do WB.rect(m, "Side", x + dx - 0.12, z - 1.2, x + dx + 0.12, z + 1.2, y, y + 2.5, SMOOTH) end
	WB.rect(m, "Monitor", x - 1.0, z + s * 0.6 - 0.06, x + 1.0, z + s * 0.6 + 0.06, y + 3.1, y + 4.4, DARK)
	WB.rect(m, "MonitorStand", x - 0.15, z + s * 0.6 - 0.15, x + 0.15, z + s * 0.6 + 0.15, y + 2.7, y + 3.1, DARK)
	K.chair(m, V(x, y, z - s * 2.4), V(0, 0, s), FABRIC, DARK)
	return m
end

function LN.interior()
	local m = section("Interior")
	local r = Random.new(32)
	local wh = WB.model(m, "Warehouse")
	-- the arch ribs (steel) under the roof
	for _, x in { -320, -304, -288 } do
		for j = 0, N / 2 - 1 do chordPart(wh, "Rib", x - 0.25, x + 0.25, 2 * j, 2 * j + 2, 0.95, -0.75, DARK) end
	end
	-- high-bay lights at 19.8, over the rack tops and a raised mast, hung from the arch
	local function highBay(at)
		local h = Build.part(wh, "HighBay", V(1.2, 2.6, 2.6), CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), { color = METAL.color, finish = METAL.finish, shape = Enum.PartType.Cylinder })
		local lens = Build.part(wh, "HighBayLens", V(0.1, 2.2, 2.2), CFrame.new(at - V(0, 0.65, 0)) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(250, 250, 246), finish = { material = Enum.Material.Neon }, shape = Enum.PartType.Cylinder, shadow = false })
		WB.rect(wh, "Hanger", at.X - 0.05, at.Z - 0.05, at.X + 0.05, at.Z + 0.05, at.Y + 0.6, archY(at.Z) - 0.1, DARK)
		light(lens, nil, 1.3, 32, rgb(248, 250, 255))
		return h
	end
	-- (2026-12-17, correction B3, approved 2026-12-18) the six lights over the aisles raised 1.6: their
	-- lenses at 20.7, 8.7 over the top beam, the fittings 3.9 under the lowest roof rib (shorter hangers)
	for _, z in AISLES do
		for _, x in { -302, -289 } do highBay(V(x, 21.4, z)) end
		highBay(V(-315, 21.4, z))
	end
	highBay(V(-315, 19.8, -582))
	highBay(V(-295.5, 19.8, -581.5)) -- packing
	highBay(V(-329.5, 19.8, -603)) -- the clean lanes
	highBay(V(-329.5, 19.8, -590))
	highBay(V(-329.5, 19.8, -581)) -- the fleet bay
	highBay(V(-277, 19.8, -603)) -- the walkway
	-- pallet racking of wrapped linen: three runs of three bays, aisles 13 wide (the warehouse standard).
	-- (2026-12-17, corrections B3 and A1, approved 2026-12-18) loads up to 3.9, 0.6 under the beam
	-- above; two standard pallets to a bay the usual way round; the 12.9 aisles kept (workable)
	for i, run in RUNS do
		K.rackRun(wh, { a0 = RACK.a0, a1 = RACK.a1, b0 = run[1], b1 = run[2], levels = LEVELS, top = RACK_TOP, upright = UPRIGHT, beam = BEAM, pallet = PALLET, loads = LOADS, minH = 2.6, maxH = 3.9, slot = K.PALLET_STANDARD, seed = 320 + i })
	end
	for _, z in { -624.6, -612.4, -603.6, -591.4, -586.6 } do
		WB.rect(wh, "AisleLine", RACK.a0, z - 0.15, RACK.a1, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow)
	end
	WB.rect(wh, "CrossAisleLine", RACK.a0 - 0.15, B.z0 + 1, RACK.a0 + 0.15, -587, FLOOR, FLOOR + 0.02, L.yellow)
	-- aisle signs for order picking at both ends of each aisle (PickAisle = the picking lists' number)
	for i, z in AISLES do
		for _, x in { RACK.a0 - 0.8, RACK.a1 + 0.8 } do
			local s = WB.rect(wh, "AisleSign", x - 0.1, z - 2.4, x + 0.1, z + 2.4, 17.8, 19.0, TEALP)
			s:SetAttribute("PickAisle", i)
			WB.signText(s, Enum.NormalId.Right, "AISLE " .. i, SANS, WHITE_TEXT, 40)
			WB.signText(s, Enum.NormalId.Left, "AISLE " .. i, SANS, WHITE_TEXT, 40)
			for _, dz in { -1.8, 1.8 } do WB.rect(wh, "SignRod", x - 0.05, z + dz - 0.05, x + 0.05, z + dz + 0.05, 19.0, archY(z + dz) - 0.1, DARK) end
		end
	end
	-- the walkway along the front block (green-edged), office door to both staff doors
	local walkLine = { color = rgb(70, 150, 96), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	WB.rect(wh, "WalkwayLine", RACK.a1 + 1.4, B.z0 + 1, RACK.a1 + 1.7, B.z1 - 1, FLOOR, FLOOR + 0.02, walkLine)
	-- (2026-12-17, correction B1) the walkways marked green: along the front block between the two
	-- staff doors, a branch to the front block's back door, and along the packing area to the fleet
	-- bay, with white zebra bars where it passes the cross aisle's south end
	local GREEN_WALK = { color = rgb(40, 158, 88), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	local wk = WB.model(wh, "Walkway")
	for _, s in { { -279.3, B.z0 + 1, -277.7, B.z1 - 1 }, { -277.7, -604.8, FRONT.x0 - 1, -603.2 }, { -321.0, -582.6, -279.3, -581.0 } } do
		WB.rect(wk, "Walk", s[1], s[2], s[3], s[4], FLOOR, FLOOR + 0.02, GREEN_WALK)
	end
	for k = 0, 11 do WB.rect(wk, "Zebra", -320.75 + k, -582.4, -320.25 + k, -581.2, FLOOR + 0.02, FLOOR + 0.03, L.paint) end
	-- the soiled-linen room: its own walls and ceiling, a cart door with a strip curtain, the dock 1 lane
	local so = WB.model(m, "SoiledRoom")
	wall(so, "Panel", true, SOIL.x0, SOIL.x1, SOIL.z1 - 0.3, SOIL.z1, FLOOR, SOIL.h, {}, INWALL)
	wall(so, "Panel", false, SOIL.z0, SOIL.z1, SOIL.x1 - 0.3, SOIL.x1, FLOOR, SOIL.h, { { -616, -611, FLOOR, 9.0 } }, INWALL)
	WB.rect(so, "Ceiling", SOIL.x0, SOIL.z0, SOIL.x1, SOIL.z1, SOIL.h, SOIL.h + 0.4, INWALL)
	WB.rect(so, "KickPlate", SOIL.x0, SOIL.z1, SOIL.x1 + 0.05, SOIL.z1 + 0.05, FLOOR, FLOOR + 1.2, BIN_SOILED)
	for _, s in { { SOIL.z0, -616 }, { -611, SOIL.z1 } } do
		WB.rect(so, "KickPlate", SOIL.x1, s[1], SOIL.x1 + 0.05, s[2], FLOOR, FLOOR + 1.2, BIN_SOILED)
	end
	for k = 0, 3 do
		WB.rect(so, "Strip", SOIL.x1 - 0.2, -616 + k * 1.25 + 0.04, SOIL.x1 - 0.1, -614.75 + k * 1.25 - 0.04, FLOOR + 0.3, 9.0, STRIP)
	end
	local ss = WB.rect(so, "Sign", SOIL.x1 + 0.05, -619.6, SOIL.x1 + 0.25, -611.4, 9.6, 11.2, { color = rgb(120, 128, 136) })
	WB.signText(ss, Enum.NormalId.Right, "SOILED LINEN · RETURNS", SANS, WHITE_TEXT, 40)
	local sl = WB.rect(so, "LightPanel", -330.5, -621, -326.5, -619, SOIL.h - 0.08, SOIL.h, NEON)
	light(sl, nil, 0.9, 18)
	for _, x in { -333.8, -330.2, -326.6 } do cart(so, x, -627.6, true, BIN_SOILED, BAGS) end
	for _, z in { -618.4, -613.6 } do cart(so, -327.6, z, false, BIN_SOILED, BAGS) end -- in dock 1's marked places
	-- the clean lanes at docks 2 and 3, linen carts waiting behind the levelers; lane lines
	local st = WB.model(m, "Dispatch")
	for i, c in DOCKS do
		for _, z in { c - 4.5, c + 4.5 } do WB.rect(st, "LaneLine", DOCKX + 1, z - 0.15, -323, z + 0.15, FLOOR, FLOOR + 0.02, L.yellow) end
		WB.rect(st, "LaneLine", -323.3, c - 4.5, -323, c + 4.5, FLOOR, FLOOR + 0.02, L.yellow)
		-- (2026-12-17, correction B1) marked cart staging at each door (white): a line 0.4 in from the
		-- leveler (the levelers run x -336 .. -330) and the line between the two places, their centres
		-- 2.4 either side of the lane's centre; the carts clear of the lane's mouth line
		WB.rect(st, "PlaceLine", -329.6, c - 4.35, -329.45, c + 4.35, FLOOR, FLOOR + 0.02, L.paint)
		WB.rect(st, "PlaceLine", -329.45, c - 0.075, -323.3, c + 0.075, FLOOR, FLOOR + 0.02, L.paint)
		if i > 1 then
			for _, x in { -327.9, -324.7 } do
				for _, dz in { -2.4, 2.4 } do cart(st, x, c + dz, false, BIN_CLEAN, STACKS[r:NextInteger(1, 2)]) end
			end
		end
	end
	-- the fleet bay inside the van door: carts for the vans, the pallet jack beside the packing area
	local fb = WB.model(m, "FleetBay")
	WB.rect(fb, "BayLine", DOCKX + 1, -585.45, -321, -585.15, FLOOR, FLOOR + 0.02, L.yellow)
	for _, x in { -334.3, -331, -327.7 } do cart(fb, x, -582.4, true, BIN_CLEAN, STACKS[r:NextInteger(1, #STACKS)]) end
	K.palletJack(fb, CFrame.lookAt(V(-307.6, FLOOR, -578.6), V(-290, FLOOR, -578.6)), { colour = rgb(18, 112, 116) })
	-- the forklift bay at the cross aisle's north end (its dead end), the forklift in Brightwater teal
	WB.rect(fb, "BayLine", -321, -624.85, -309, -624.55, FLOOR, FLOOR + 0.02, L.yellow)
	local ps = WB.rect(fb, "ParkingSign", -317.5, B.z0 + 1, -312.5, B.z0 + 1.2, 9.0, 10.8, SAFETY)
	WB.signText(ps, Enum.NormalId.Back, "FORKLIFT\nPARKING", SANS, rgb(26, 26, 28), 40)
	-- (2026-12-17) 0.25 further east: its fork tips stood 0.1 into the soiled room's wall
	K.forklift(fb, CFrame.lookAt(V(-314.75, FLOOR, -627), V(-330, FLOOR, -627)), { colour = rgb(18, 112, 116) })
	-- the packing area south of the racks: three tables, the hanging rail along the wall
	local pa = WB.model(m, "PackArea")
	for _, t in { { -307, -301 }, { -299, -293 }, { -291, -285 } } do packTable(pa, r, t[1], t[2], -586.2, -583.2) end
	clothRail(pa, r, -296, -284, -579.4)
	-- folded-linen shelves against the front block's back wall
	linenShelves(pa, r, FRONT.x0 - 3.6, FRONT.x0 - 1.1, -628.5, -618.5)
	linenShelves(pa, r, FRONT.x0 - 3.6, FRONT.x0 - 1.1, -588.5, -578.5)
	-- the front block: two storeys, plaster linings, tiles below and carpet above
	local ob = WB.model(m, "FrontBlock")
	local fx0, fx1 = FRONT.x0, B.x1 - 1
	local slotH = slotHoles({ -269.8 })
	local eastIn = { EAST_HOLES[1], EAST_HOLES[2], EAST_HOLES[3], EAST_HOLES[4], EAST_HOLES[5] }
	for _, lv in { { FLOOR, 10.32 }, { 11.04, CW_TOP - 0.08 } } do
		wall(ob, "Lining", true, fx0, fx1, B.z0 + 1, B.z0 + 1.1, lv[1], lv[2], slotH, INWALL)
		wall(ob, "Lining", true, fx0, fx1, B.z1 - 1.1, B.z1 - 1, lv[1], lv[2], slotH, INWALL)
		wall(ob, "Lining", false, B.z0 + 1.1, B.z1 - 1.1, fx1 - 0.1, fx1, lv[1], lv[2], eastIn, INWALL)
	end
	WB.rect(ob, "TileFloor", fx0, B.z0 + 1, fx1, B.z1 - 1, FLOOR, FLOOR + 0.04, { color = rgb(214, 210, 202), finish = { material = Enum.Material.CeramicTiles } })
	WB.rect(ob, "Ceiling", fx0, B.z0 + 1, fx1, B.z1 - 1, 10.32, 10.4, INWALL)
	WB.rect(ob, "UpperFloor", fx0, B.z0 + 1, fx1, B.z1 - 1, 10.4, 11.0, CONCRETE)
	WB.rect(ob, "Carpet", fx0, B.z0 + 1.1, fx1 - 0.1, B.z1 - 1.1, 11.0, 11.04, CARPET)
	WB.rect(ob, "UpperCeiling", fx0, B.z0 + 1, fx1, B.z1 - 1, CW_TOP - 0.08, CW_TOP, INWALL)
	-- ground floor: the lobby between two offices, doors near the back
	for _, z in { ENTRY.z0, ENTRY.z1 } do
		wall(ob, "Partition", true, fx0, fx1 - 0.1, z - 0.15, z + 0.15, FLOOR, 10.32, { { -270.5, -267.5, FLOOR, 8.8 } }, INWALL)
	end
	for _, p in { { -268, -620.5 }, { -261, -620.5 }, { -268, -585.5 }, { -261, -585.5 }, { -268, -603 }, { -261, -603 } } do
		local lp = WB.rect(ob, "LightPanel", p[1] - 1.5, p[2] - 1, p[1] + 1.5, p[2] + 1, 10.24, 10.32, NEON)
		light(lp, nil, 0.8, 18)
	end
	-- the linen counter facing the doors: timber with a teal band, a hanging sign, shelves behind
	local lc = WB.model(ob, "LinenCounter")
	WB.rect(lc, "Counter", -266.5, -609, -264.5, -597, FLOOR, 4.0, TIMBER)
	WB.rect(lc, "CounterBand", -264.52, -609, -264.4, -597, 3.0, 3.7, TEAL)
	WB.rect(lc, "CounterTop", -266.7, -609.2, -264.2, -596.8, 4.0, 4.25, SMOOTH)
	WB.rect(lc, "Monitor", -266.2, -603.2, -266.05, -601.2, 4.25, 5.6, DARK)
	for z = -608.2, -605.0, 1.6 do WB.rect(lc, "Bundle", -266.3, z, -265.0, z + 1.3, 4.25, 5.0, LOADS[r:NextInteger(1, #LOADS)]) end
	local hs = WB.rect(lc, "HangingSign", -265.6, -608, -265.4, -598, 7.4, 9.0, TEALP)
	padded(WB.signText(hs, Enum.NormalId.Right, "LINEN SERVICE\nPICKUP & RETURNS", SANS, WHITE_TEXT, 40))
	WB.signText(hs, Enum.NormalId.Left, "brightwater", SANS, WHITE_TEXT, 40)
	for _, z in { -606, -600 } do WB.rect(lc, "SignRod", -265.55, z - 0.05, -265.45, z + 0.05, 9.0, 10.32, DARK) end
	-- (Level 12, 2026-12-24, with Gameplay) a way through the shelves to the back door (z -606 to
	-- -602), so staff and the Hall Sweep job get from the front doors to the hall: behind the
	-- counter, then west through the gap
	-- (Julie, 2026-12-30, APPROVALS item 6: "if you just removed the one on the left it should work
	-- fine") the south run (z -600.8 to -595.5, the left one seen from the front doors) came out, so
	-- the way round the counter's south end opens onto 5.3 of floor behind it; the north run and its
	-- linen are as before
	linenShelves(lc, r, fx0 + 0.1, fx0 + 2.6, -610.5, -595.5, { -607.6, -600.8 }, true)
	-- the customer side: a table dressed in the linen, waiting chairs, the brand on the wall, plants
	Build.part(lc, "TableCloth", V(2.7, 4.0, 4.0), CFrame.new(-260.5, FLOOR + 1.35, -609.0) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(250, 250, 248), finish = CLOTH, shape = Enum.PartType.Cylinder })
	Build.part(lc, "Runner", V(0.06, 1.0, 4.1), CFrame.new(-260.5, FLOOR + 2.73, -609.0) * CFrame.Angles(0, 0, math.pi / 2), { color = SEA.color, finish = CLOTH })
	for _, x in { -261.4, -259.6 } do WB.rect(lc, "Napkin", x - 0.35, -609.35, x + 0.35, -608.65, FLOOR + 2.7, FLOOR + 3.0, { color = SEA.color, finish = CLOTH }) end
	-- (Level 12, 2026-12-24) two waiting chairs, not three: the west one stood 1.0 from the counter's
	-- corner and closed the way round its south end, the only way behind it (the table closes the north)
	for _, z in { -595.2 } do
		for _, x in { -260.4, -258.2 } do K.chair(lc, V(x, FLOOR, z), V(0, 0, -1), FABRIC, DARK) end
	end
	letters(lc, -263.6, ENTRY.z0 + 0.16, -258.4, ENTRY.z0 + 0.18, 6.6, 8.2, Enum.NormalId.Back, "brightwater")
	badge(lc, V(-265.2, 7.4, ENTRY.z0 + 0.15), V(0, 0, 1), 1.6)
	Scene.place(lc, "HousePlant", CFrame.new(-258.2, FLOOR, -610.6), 0.75)
	Scene.place(lc, "HousePlant", CFrame.new(-258.2, FLOOR, -598.4), 0.75)
	-- the offices either side: desks facing the windows
	local of = WB.model(ob, "Offices")
	desk(of, -262.5, -625.5, false)
	desk(of, -262.5, -617.5, false)
	desk(of, -262.5, -580.5, true)
	desk(of, -262.5, -588.5, true)
	Scene.place(of, "HousePlant", CFrame.new(-269.6, FLOOR, -627.6), 0.75)
	Scene.place(of, "HousePlant", CFrame.new(-269.6, FLOOR, -578.4), 0.75)
	-- upstairs (seen through the glass): desks by the windows, a meeting table behind the curtain wall
	local up = WB.model(ob, "Upstairs")
	desk(up, -262.5, -624.5, false, 11.04)
	desk(up, -262.5, -581.5, true, 11.04)
	WB.rect(up, "Table", -265, -607, -260, -599, 13.6, 13.9, WOOD)
	WB.rect(up, "TableBase", -263, -603.5, -262, -602.5, 11.04, 13.6, DARK)
	for _, p in { { -266.6, -605, 1 }, { -266.6, -601, 1 }, { -258.4, -605, -1 }, { -258.4, -601, -1 } } do
		K.chair(up, V(p[1], 11.04, p[2]), V(p[3], 0, 0), FABRIC, DARK)
	end
	WB.rect(up, "WhiteboardFrame", fx0 + 0.05, -608.1, fx0 + 0.1, -597.9, 13.3, 16.8, DARK)
	WB.rect(up, "Whiteboard", fx0 + 0.1, -608, fx0 + 0.15, -598, 13.4, 16.7, { color = rgb(246, 246, 244) })
	Scene.place(up, "HousePlant", CFrame.new(-269.6, 11.04, -627.6), 0.8)
	for _, z in { -616, -590 } do
		local ul = WB.rect(up, "LightPanel", -266, z - 1, -262, z + 1, CW_TOP - 0.16, CW_TOP - 0.08, NEON)
		light(ul, nil, 0.7, 18)
	end
	-- service points (inert until a later milestone)
	local function servicePoint(x0, z0, x1, z1, service)
		local p = WB.rect(m, "ServicePoint", x0, z0, x1, z1, FLOOR, FLOOR + 6, GHOST)
		p.CanQuery = false
		p:SetAttribute("PlaceId", "BrightwaterLinen")
		p:SetAttribute("Service", service)
	end
	servicePoint(-264.2, -609, -258, -597, "LinenCounter")
	servicePoint(DOCKX + 1, -607.5, -323, -585.5, "Deliveries")
	servicePoint(SOIL.x0, SOIL.z0, SOIL.x1, SOIL.z1, "SoiledReturns")
	servicePoint(DOCKX + 1, -585, -321, -577, "Fleet")
	-- reserved for later gameplay: order picking, forklift work and packing
	for i, z in AISLES do servicePoint(RACK.a0, z - 6, RACK.a1, z + 6, "PickAisle" .. i) end
	servicePoint(-321, -629, -309, -625, "ForkliftBay")
	servicePoint(RACK.a0, -587, RACK.a1, -577, "PackArea")
	return m
end

local SECTIONS = {
	Site = LN.site,
	Shell = LN.shell,
	Docks = LN.docks,
	Interior = LN.interior,
}

-- (Julie, 2026-12-30, APPROVALS_2026-12-30.md item 6) The counter's shelving as LN.interior now builds
-- it, on the standing building (it isn't rebuilt): the south run, z -600.8 to -595.5 (the left one
-- seen from the front doors), its posts, shelves and linen, set aside in
-- ServerStorage.GreyboxReplaced.BrightwaterLinen (kept, never deleted). The north run stays. Run once:
-- a second run finds nothing there and moves nothing. Returns the report.
function LN.leftShelfOut()
	local inside = root():FindFirstChild("Interior")
	local fb = inside and inside:FindFirstChild("FrontBlock")
	local lc = fb and fb:FindFirstChild("LinenCounter")
	local sh = lc and lc:FindFirstChild("Shelving")
	assert(sh, "leftShelfOut: Brightwater's Interior.FrontBlock.LinenCounter.Shelving must stand")
	local counts = {}
	for _, p in sh:GetChildren() do
		local c = p:IsA("BasePart") and p.Position
		if c and c.X > FRONT.x0 and c.X < FRONT.x0 + 2.8 and c.Z > -601.0 and c.Z < -595.3 then
			p:SetAttribute("SetAsideFor", "Julie 2026-12-30: the way in behind the counter")
			WB.setAside(p, "BrightwaterLinen")
			counts[p.Name] = (counts[p.Name] or 0) + 1
		end
	end
	local report = {}
	for _, k in { "Post", "Shelf", "Stack" } do
		if counts[k] then table.insert(report, string.format("set aside %d %s%s", counts[k], k, counts[k] > 1 and "s" or "")) end
	end
	if #report == 0 then table.insert(report, "the south run is already out: nothing moved") end
	return report
end

function LN.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	if name == "LeftShelfOut" then return LN.leftShelfOut() end -- (2026-12-30) corrects in place, returns the report
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	local m = f()
	return m, WB.finish(m)
end

LN.B, LN.WELL, LN.DOCKS = B, WELL, DOCKS
return LN
