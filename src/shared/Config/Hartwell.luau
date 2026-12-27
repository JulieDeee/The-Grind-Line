--!strict
-- Hartwell equipment looks (Milestone 5, Phase 5.4). Every tool comes in two looks:
--   * Standard: gray and black.
--   * Commercial: Hartwell blue and black, a different machine (the pressure washer's, and the
--     window and car wash kits' own bigger tools).
--   * Professional: Hartwell orange and black, built bigger where its benefit is (a wider mower
--     deck, squeegee blade, brush, trowel and rake; a longer pressure-washer lance; a bigger
--     sponge, cloth, hose nozzle and watering can; a wide vacuum floor head; a wide blower nozzle).
-- Each look is the tool's own realistic mesh (Config/Props) with its texture recolored
-- (tools/textures/make-hartwell.luau, 512 x 512 for phones), a prop of its own named
-- "<Tool>Std", "<Tool>Pro" or "<Tool>Com" (Config/Props adds them). The bigger tools carry a HARTWELL plate.
-- EquipmentService builds the look of the item in use, so everyone sees which tier a player has;
-- Shopping and Inventory show the same props.

local Hartwell = {}

export type Look = {
	base: string, -- the Config/Props prop it recolors
	tier: number, -- Items tier: 1 Standard, 2 Professional, 3 Commercial
	texture: string,
	stretch: Vector3?, -- the mesh's size times this (a Pro tool's wider part)
}

local function V(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end

local function id(n: number): string
	return `rbxassetid://{n}`
end

Hartwell.LOOKS = {
	MowerStd = { base = "Mower", tier = 1, texture = id(116383811775585) },
	MowerPro = { base = "Mower", tier = 2, texture = id(114505443629454), stretch = V(1.3, 1, 1) },
	BlowerStd = { base = "Blower", tier = 1, texture = id(100617959717308) },
	BlowerPro = { base = "Blower", tier = 2, texture = id(132813285696618) }, -- + a wide nozzle
	VacuumStd = { base = "Vacuum", tier = 1, texture = id(109254020804507) },
	VacuumPro = { base = "Vacuum", tier = 2, texture = id(106386985641087) }, -- + a wide floor head
	WasherGunStd = { base = "WasherGun", tier = 1, texture = id(103603290008413) },
	WasherGunPro = { base = "WasherGun", tier = 2, texture = id(121395455792001), stretch = V(1, 1, 1.3) },
	WasherMachineStd = { base = "WasherMachine", tier = 1, texture = id(90586141310621) },
	WasherMachinePro = { base = "WasherMachine", tier = 2, texture = id(86078805379712) },
	SqueegeeStd = { base = "Squeegee", tier = 1, texture = id(92711120842866) },
	SqueegeePro = { base = "Squeegee", tier = 2, texture = id(111878807582983), stretch = V(1.25, 1, 1) },
	WasherStd = { base = "Washer", tier = 1, texture = id(128038866982990) },
	WasherPro = { base = "Washer", tier = 2, texture = id(81061488187403), stretch = V(1.25, 1, 1) },
	PaintBrushStd = { base = "PaintBrush", tier = 1, texture = id(131075807635062) },
	PaintBrushPro = { base = "PaintBrush", tier = 2, texture = id(122900621155643), stretch = V(1.3, 1, 1) },
	TrowelStd = { base = "Trowel", tier = 1, texture = id(89094249088819) },
	TrowelPro = { base = "Trowel", tier = 2, texture = id(128520130759670), stretch = V(1.3, 1, 1) },
	RakeStd = { base = "Rake", tier = 1, texture = id(129127764441114) },
	RakePro = { base = "Rake", tier = 2, texture = id(106675599971538), stretch = V(1.3, 1, 1) },
	WateringCanStd = { base = "WateringCan", tier = 1, texture = id(80454383963776) },
	WateringCanPro = {
		base = "WateringCan",
		tier = 2,
		texture = id(73470502145057),
		stretch = V(1.2, 1.2, 1.2),
	},
	SpongeStd = { base = "Sponge", tier = 1, texture = id(99301250144580) },
	SpongePro = { base = "Sponge", tier = 2, texture = id(75063906514082), stretch = V(1.25, 1.25, 1.25) },
	ClothStd = { base = "Cloth", tier = 1, texture = id(78053482176401) },
	ClothPro = { base = "Cloth", tier = 2, texture = id(92005064146634), stretch = V(1.25, 1, 1.25) },
	NozzleStd = { base = "Nozzle", tier = 1, texture = id(100854558349061) },
	NozzlePro = { base = "Nozzle", tier = 2, texture = id(94675443710031), stretch = V(1.15, 1.15, 1.15) },
	BroomStd = { base = "Broom", tier = 1, texture = id(131326418493346) },
	BroomPro = { base = "Broom", tier = 2, texture = id(79171161996338), stretch = V(1.35, 1, 1) }, -- + two braces
	-- (Level 11) The Pro Litter Picker's two, made in Hartwell's colors (their own textures).
	LitterPickerPro = { base = "LitterPicker", tier = 2, texture = id(138577732251557) }, -- + its rod
	HoopBagPro = { base = "HoopBag", tier = 2, texture = id(91234981365098), stretch = V(1.2, 1.2, 1.2) },
	-- (Level 11) The Commercial Pressure Washer's two, made in its blue (their own meshes and textures).
	WasherMachineCom = { base = "WasherTrolley", tier = 3, texture = id(119761258657371) },
	SurfaceCleanerCom = { base = "SurfaceCleaner", tier = 3, texture = id(76016645445252) },
	-- (Level 13) The two Commercial kits', made in its blue (their own meshes and textures).
	SqueegeeCom = { base = "SqueegeeWide", tier = 3, texture = id(135395289111726) },
	WasherCom = { base = "WasherWide", tier = 3, texture = id(139933365415200) },
	SpongeCom = { base = "WashPad", tier = 3, texture = id(136760918467687) },
	ClothCom = { base = "DryingTowel", tier = 3, texture = id(99223318120349) },
	NozzleCom = { base = "WideNozzle", tier = 3, texture = id(79044327156673) },
	-- (Level 14) The Paint Sprayer, as Julie approved it (2026-12-27): its own mesh, no plate.
	PaintSprayerCom = { base = "PaintSprayer", tier = 3, texture = id(103517489526738) },
} :: { [string]: Look }

-- The tier colors (the same as Items.TIERS), for plates, the leash and the gloves.
Hartwell.ORANGE = Color3.fromRGB(240, 120, 24)
Hartwell.GRAY = Color3.fromRGB(128, 132, 138)
Hartwell.BLACK = Color3.fromRGB(24, 24, 24)

-- The Commercial blue, and a lighter one that can be read on a black plate.
Hartwell.BLUE = Color3.fromRGB(40, 80, 200)

local SUFFIX = { "Std", "Pro", "Com" }

-- The prop for a tool in this tier ("Mower", 2 -> "MowerPro"). A tool with no look in its tier uses
-- the tier below's (the Commercial washer has its own); one with no Hartwell look keeps its own prop.
function Hartwell.prop(base: string, tier: number): string
	for t = math.clamp(tier, 1, #SUFFIX), 1, -1 do
		local name = base .. SUFFIX[t]
		if Hartwell.LOOKS[name] then
			return name
		end
	end
	return base
end

function Hartwell.stretch(name: string): Vector3?
	local look = Hartwell.LOOKS[name]
	return look and look.stretch
end

-- Which item slot each held tool belongs to (its look is that item's tier).
Hartwell.TOOL_SLOT = {
	Mower = "Mower",
	Trowel = "GardenHands",
	Rake = "GardenHands",
	WateringCan = "GardenHands",
	Sponge = "CarCare",
	Cloth = "CarCare",
	Hose = "CarCare",
	Leash = "Leash",
	Washer = "WindowTools",
	Squeegee = "WindowTools",
	Blower = "Blower",
	Vacuum = "Vacuum",
	Brush = "Paintbrush",
	Roller = "Paintbrush",
	WhiteRoller = "Paintbrush",
	GreenRoller = "Paintbrush",
	PressureWasher = "PressureWasher",
	Broom = "Broom",
	TrashBag = "TrashBag",
} :: { [string]: string }

----------------------------------------------------------------------------------------------------
-- Extra pieces: a Pro tool's add-ons and the HARTWELL plate. Placed by fractions of the mesh's
-- size, so they fit at any scale; parented under the mesh (EquipmentService welds them to it).
----------------------------------------------------------------------------------------------------

type Piece = {
	at: Vector3,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	tilt: number?,
	roll: number?,
	round: boolean?, -- a round rod along its length (Z)
	across: boolean?, -- a round rod along its width (X)
	picture: boolean?, -- only in a picture: in use, EquipmentService builds it to fit the body
}

-- Positions and sizes are fractions of the mesh's own size (before any stretch).
local ADDONS: { [string]: { Piece } } = {
	-- A wide floor head across the front of the wand's foot (the approved wider cleaning head).
	VacuumPro = {
		{ at = V(0, -0.475, -0.4), size = V(1.45, 0.05, 0.17), color = Color3.fromRGB(28, 28, 30) },
		{ at = V(0, -0.445, -0.4), size = V(1.3, 0.014, 0.09), color = Color3.fromRGB(240, 120, 24) },
	},
	-- A flat, flared nozzle on the end of the tube (the wider air stream).
	BlowerPro = {
		{
			at = V(0, -0.44, 0.55),
			size = V(1.35, 0.08, 0.17),
			color = Color3.fromRGB(240, 120, 24),
			tilt = 25,
		},
		{
			at = V(0, -0.475, 0.625),
			size = V(1.4, 0.07, 0.03),
			color = Color3.fromRGB(28, 28, 30),
			tilt = 25,
		},
	},
	-- The grabber's aluminium rod, from the grip down to the jaws.
	LitterPickerPro = {
		{
			at = V(-0.005, 0.3117, -0.0183),
			size = V(0.2114, 0.1626, 0.5816),
			color = Color3.fromRGB(196, 199, 204),
			material = Enum.Material.Metal,
			tilt = -3.38,
			round = true,
		},
	},
	-- Two steel braces from the wide head up to the handle.
	BroomPro = {
		{
			at = V(0.21, -0.258, 0),
			size = V(0.03, 0.26, 0.137),
			color = Color3.fromRGB(150, 153, 158),
			material = Enum.Material.Metal,
			roll = 41,
		},
		{
			at = V(-0.21, -0.258, 0),
			size = V(0.03, 0.26, 0.137),
			color = Color3.fromRGB(150, 153, 158),
			material = Enum.Material.Metal,
			roll = -41,
		},
	},
	-- In a picture: the wand up from the swivel, and the handlebar with its two grips and its valve.
	SurfaceCleanerCom = {
		{
			at = V(0, 1.528, 0.442),
			size = V(0.0433, 0.1806, 1.047),
			color = Color3.fromRGB(150, 153, 158),
			material = Enum.Material.Metal,
			tilt = -32.4,
			round = true,
			picture = true,
		},
		{
			at = V(0, 2.694, 0.883),
			size = V(0.9, 0.2083, 0.05),
			color = Color3.fromRGB(150, 153, 158),
			material = Enum.Material.Metal,
			across = true,
			picture = true,
		},
		{
			at = V(0.347, 2.694, 0.883),
			size = V(0.187, 0.3056, 0.0733),
			color = Color3.fromRGB(26, 26, 28),
			across = true,
			picture = true,
		},
		{
			at = V(-0.347, 2.694, 0.883),
			size = V(0.187, 0.3056, 0.0733),
			color = Color3.fromRGB(26, 26, 28),
			across = true,
			picture = true,
		},
		{
			at = V(0, 2.694, 0.883),
			size = V(0.14, 0.4167, 0.1),
			color = Color3.fromRGB(40, 80, 200),
			across = true,
			picture = true,
		},
	},
}

-- Where the HARTWELL plate goes: a point on the mesh (fractions of its size), the way that side
-- faces, and the plate's width and height in studs at scale 1.
local PLATES: { [string]: { at: Vector3, normal: Vector3, width: number, height: number } } = {
	Mower = { at = V(0, -0.2, 0.491), normal = V(0, 0.14, 0.99), width = 1, height = 0.25 },
	Vacuum = { at = V(0, -0.15, 0.31), normal = V(0, 0.1, 1), width = 0.34, height = 0.085 },
	Blower = { at = V(-0.47, -0.05, 0.05), normal = V(-1, 0.25, 0), width = 0.5, height = 0.12 },
	WasherMachine = { at = V(0, -0.2, -0.422), normal = V(0, 0.11, -0.99), width = 0.5, height = 0.13 },
	WasherTrolley = { at = V(0, -0.234, 0.497), normal = V(0, 0, 1), width = 1.1, height = 0.15 },
}

local function piece(parent: BasePart, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = parent.Anchored
	p.CastShadow = false
	p.Parent = parent
	return p
end

-- A small black plate with HARTWELL on it (and PRO in orange on a Pro tool, COMMERCIAL in blue).
local function plate(mesh: BasePart, base: string, tier: number, scale: number)
	local spot = PLATES[base]
	if not spot then
		return
	end
	local size = mesh.Size
	local at = mesh.CFrame * (spot.at * size)
	local normal = mesh.CFrame:VectorToWorldSpace(spot.normal.Unit)
	local up = mesh.CFrame.UpVector
	if math.abs(normal:Dot(up)) > 0.9 then
		up = mesh.CFrame.LookVector
	end
	local w, h = spot.width * scale, spot.height * scale
	local p = piece(
		mesh,
		"HartwellPlate",
		V(w, h, 0.02),
		CFrame.lookAt(at + normal * 0.012, at + normal * 2, up),
		Hartwell.BLACK
	)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = math.min(500, 400 / w) -- about 400 pixels across, whatever its size
	gui.LightInfluence = 1
	gui.MaxDistance = 80
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.RichText = true
	label.Text = if tier >= 3
		then `HARTWELL <font color="#78A5FF">COMMERCIAL</font>`
		elseif tier == 2 then `HARTWELL <font color="#F07818">PRO</font>`
		else "HARTWELL"
	label.TextColor3 = Color3.fromRGB(236, 236, 236)
	label.TextScaled = true
	label.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
	label.Parent = gui
end

-- Adds the look's extra pieces to a built mesh: a Pro tool's add-ons, and (unless `noPlate`, as
-- in a picture, where text on a part doesn't show) the HARTWELL plate. `scale` is the size the
-- tool was built at (Config/Props size times this).
function Hartwell.dress(mesh: BasePart, name: string, scale: number, noPlate: boolean?)
	local look = Hartwell.LOOKS[name]
	if not look then
		return
	end
	local size = mesh.Size / (look.stretch or Vector3.one)
	for n, a in ADDONS[name] or {} do
		if a.picture and not noPlate then
			continue
		end
		local cf = mesh.CFrame
			* CFrame.new(a.at * size)
			* CFrame.Angles(math.rad(a.tilt or 0), 0, math.rad(a.roll or 0))
		local s = a.size * size
		if a.round then
			cf *= CFrame.Angles(0, math.rad(90), 0) -- (a cylinder lies along its X)
			s = V(s.Z, s.Y, s.X)
		end
		local p = piece(mesh, `ProPart{n}`, s, cf, a.color)
		if a.round or a.across then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Material = a.material or Enum.Material.SmoothPlastic
	end
	if not noPlate then
		plate(mesh, look.base, look.tier, scale)
	end
end

-- The highest tier among the tools a job uses (slot -> item), leaving out transport.
function Hartwell.tierOf(items: { [string]: { tier: number, slot: string } }): number
	local best = 1
	for _, item in items do
		if item.slot ~= "Transport" then
			best = math.max(best, item.tier)
		end
	end
	return best
end

return Hartwell
