--!strict
-- What event jobs set out (JobService placePiece, putAwayPiece): the event kit's pieces and the ones put
-- together from parts, each built standing on its pivot with its front to -Z. Nothing here runs by itself.
--   from the kit (ServerStorage.GrindLineAssets, tools/westbridge-build/EventKit.luau): the chairs, the
--     high tables, the arch, the flowers, some of them at a size of their own (FITTED);
--   from parts: a bare table and its cloth, a plate of food and a tray of them, a round table, the bride
--     and groom's table with its two places laid (World's place setting, Hospitality.luau), a dance floor
--     panel, a napkin, a glass, and the white tent.
local ServerStorage = game:GetService("ServerStorage")

local EventPieces = {}

local SMOOTH = Enum.Material.SmoothPlastic
local METAL = Enum.Material.Metal
local UP = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder standing: its axis is its X

-- World's colors (EventKit.luau's EK.Look, Hospitality.luau's Look)
local IVORY = Color3.fromRGB(238, 230, 214)
local CHINA = Color3.fromRGB(250, 250, 248)
local WELL = Color3.fromRGB(242, 242, 240)
local GOLD = Color3.fromRGB(212, 172, 92)
local BLUSH = Color3.fromRGB(236, 190, 190)
local CANVAS = Color3.fromRGB(246, 245, 240)
local STEEL = Color3.fromRGB(70, 72, 76)
local FRAME = Color3.fromRGB(200, 204, 208)

-- What the players can bump into, by piece, and what the camera stays inside of; the rest is walked through,
-- as every event's chairs and tables are.
EventPieces.SOLID = {
	EventTent = { Leg = true, Roof = true, Gable = true },
	EventDancePanel = { Panel = true },
} :: { [string]: { [string]: boolean } }

-- A kit piece at a size of its own: how wide it is across its widest side.
local FITTED: { [string]: { kit: string, width: number } } = {
	EventWeddingArch = { kit = "EventArch", width = 7.2 }, -- as World's own ceremony has it
	EventRoundTableFlowers = { kit = "EventCenterpiece", width = 1.5 }, -- and its wedding table
	EventHighTopFlowers = { kit = "EventCenterpiece", width = 1.1 },
}

local function add(
	model: Model,
	name: string,
	size: Vector3,
	at: CFrame,
	color: Color3,
	material: Enum.Material?,
	class: ("Part" | "WedgePart")?
): BasePart
	local p: BasePart = (
		if class == "WedgePart" then Instance.new("WedgePart") else Instance.new("Part")
	) :: any
	p.Name = name
	p.Size = size
	p.CFrame = at
	p.Color = color
	p.Material = material or SMOOTH
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

-- A round slab from `y0` up to `y1`.
local function disc(
	model: Model,
	name: string,
	x: number,
	z: number,
	r: number,
	y0: number,
	y1: number,
	color: Color3
)
	local p =
		add(model, name, Vector3.new(y1 - y0, r * 2, r * 2), CFrame.new(x, (y0 + y1) / 2, z) * UP, color)
	local part = p :: Part
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- The kit's own piece, copied, as a model.
local function copyOf(name: string): Model?
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local tableware = assets and assets:FindFirstChild("Tableware")
	local source = tableware and tableware:FindFirstChild(name) or assets and assets:FindFirstChild(name)
	if source and source:IsA("Model") then
		return source:Clone()
	elseif source and source:IsA("BasePart") then
		local model = Instance.new("Model")
		source:Clone().Parent = model
		return model
	end
	return nil
end

-- A copy standing at `at` (its base there, its front to the frame's -Z), `width` across if given.
local function stand(parent: Model, name: string, at: CFrame, width: number?): Model?
	local model = copyOf(name)
	if not model then
		return nil
	end
	local _, size = model:GetBoundingBox()
	local widest = math.max(size.X, size.Z)
	if width and widest > 0 then
		model:ScaleTo(model:GetScale() * width / widest)
	end
	model:PivotTo(at)
	local cf, fitted = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + at.Position - (cf.Position - Vector3.new(0, fitted.Y / 2, 0)))
	model.Name = name
	model.Parent = parent
	return model
end

local function plainChair(): Model
	local chair = Instance.new("Model")
	local white = Color3.fromRGB(242, 240, 234)
	add(chair, "Seat", Vector3.new(1.3, 0.15, 1.3), CFrame.new(0, 1.5, 0), white)
	add(chair, "Back", Vector3.new(1.3, 1.4, 0.12), CFrame.new(0, 2.3, 0.6), white) -- (the front is -Z)
	for _, leg in { { -0.55, -0.55 }, { 0.55, -0.55 }, { -0.55, 0.55 }, { 0.55, 0.55 } } do
		add(chair, "Leg", Vector3.new(0.12, 1.45, 0.12), CFrame.new(leg[1], 0.725, leg[2]), white)
	end
	return chair
end

-- (Level 12) Event serving's small plate: white china with one of The Copper Spoon's plated dishes
-- on it (GrindLineAssets' catering dishes, as on its tasting tables), the four in turn.
local DISHES = { "CateringDishChicken", "CateringDishSalad", "CateringDishTart", "CateringDishMacarons" }
local platesMade = 0
local function nextDish(): string
	platesMade += 1
	return DISHES[(platesMade - 1) % #DISHES + 1]
end
local function servingPlate(): Model
	local plate = Instance.new("Model")
	disc(plate, "Plate", 0, 0, 0.35, 0, 0.06, Color3.fromRGB(250, 249, 246))
	stand(plate, nextDish(), CFrame.new(0, 0.06, 0), 0.42)
	return plate
end

-- (Level 18) Harvest Foods' tray, its lid off: four of those dishes on a steel tray with a rim.
local function platter(): Model
	local tray = Instance.new("Model")
	add(tray, "Tray", Vector3.new(1.5, 0.05, 1.1), CFrame.new(0, 0.025, 0), Color3.fromRGB(202, 201, 199))
	for _, side in { -1, 1 } do
		add(
			tray,
			"Rim",
			Vector3.new(1.5, 0.12, 0.05),
			CFrame.new(0, 0.06, side * 0.525),
			Color3.fromRGB(202, 201, 199)
		)
		add(
			tray,
			"Rim",
			Vector3.new(0.05, 0.12, 1.0),
			CFrame.new(side * 0.725, 0.06, 0),
			Color3.fromRGB(202, 201, 199)
		)
	end
	for _, x in { -0.36, 0.36 } do
		for _, z in { -0.26, 0.26 } do
			stand(tray, nextDish(), CFrame.new(x, 0.05, z), 0.44)
		end
	end
	return tray
end

-- (Level 12, 2026-12-22) Ms. Parker's banquet tables: GrindLineAssets' EventBanquetTable is its top
-- and its cloth (to the ground), so a bare one is the top on folding legs, and the cloth goes on
-- in a step of its own (a sheet over the top and the drape, in the asset's own cloth). Built on
-- the lawn point under the table's middle (the pivot). (2026-12-23) The asset's parts are inside
-- it, not at its top level; in Fabric the cloth looked dark grey and woven in Studio, so it's the
-- asset's own SmoothPlastic and colour.
EventPieces.TABLE_TOP = 2.5
local TABLE_TOP = EventPieces.TABLE_TOP
local function banquetPiece(cloth: boolean): Model
	local model = Instance.new("Model")
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local source = assets and assets:FindFirstChild("EventBanquetTable")
	local top = source and source:FindFirstChild("Top", true)
	local drape = source and source:FindFirstChild("Cloth", true)
	local size = if top and top:IsA("BasePart") then top.Size else Vector3.new(6, 0.1, 2.5)
	if cloth then
		local white = if drape and drape:IsA("BasePart") then drape.Color else IVORY
		add(
			model,
			"Sheet",
			Vector3.new(size.X + 0.12, 0.04, size.Z + 0.12),
			CFrame.new(0, TABLE_TOP + 0.02, 0),
			white
		)
		add(
			model,
			"Drape",
			Vector3.new(size.X + 0.08, TABLE_TOP - 0.04, size.Z + 0.08),
			CFrame.new(0, (TABLE_TOP - 0.04) / 2 + 0.02, 0),
			white
		)
		return model
	end
	local board = if top and top:IsA("BasePart") then top:Clone() else nil
	if board then
		board.CFrame = CFrame.new(0, TABLE_TOP - size.Y / 2, 0)
		board.Parent = model
	else
		add(
			model,
			"Top",
			size,
			CFrame.new(0, TABLE_TOP - size.Y / 2, 0),
			Color3.fromRGB(232, 230, 224),
			Enum.Material.Plastic
		)
	end
	local high = TABLE_TOP - size.Y
	for _, x in { -1, 1 } do
		local across = x * (size.X / 2 - 0.35)
		for _, z in { -1, 1 } do
			add(
				model,
				"Leg",
				Vector3.new(0.12, high, 0.12),
				CFrame.new(across, high / 2, z * (size.Z / 2 - 0.3)),
				STEEL,
				METAL
			)
		end
		add(model, "Brace", Vector3.new(0.08, 0.08, size.Z - 0.6), CFrame.new(across, 0.5, 0), STEEL, METAL)
	end
	return model
end

-- (Level 16) The wedding's round table for six, in ivory to the ground (EventKit's roundTable).
local function roundTable(): Model
	local model = Instance.new("Model")
	disc(model, "Cloth", 0, 0, 2.95, 0, 2.4, IVORY)
	disc(model, "Top", 0, 0, 3, 2.4, TABLE_TOP, IVORY)
	return model
end

-- One place laid at the table's top (Hospitality.luau's placeSetting, the approved one): -Z of `at` is
-- across the table, +X the guest's right.
local function placeSetting(model: Model, at: CFrame)
	local p = at.Position
	disc(model, "Charger", p.X, p.Z, 0.6, p.Y, p.Y + 0.04, GOLD)
	disc(model, "Plate", p.X, p.Z, 0.47, p.Y + 0.04, p.Y + 0.08, CHINA)
	disc(model, "Well", p.X, p.Z, 0.3, p.Y + 0.08, p.Y + 0.085, WELL)
	add(model, "Napkin", Vector3.new(0.3, 0.04, 0.54), at * CFrame.new(-1.08, 0.02, 0), BLUSH)
	local fold = BLUSH:Lerp(Color3.new(1, 1, 1), 0.25)
	add(model, "NapkinFold", Vector3.new(0.2, 0.025, 0.54), at * CFrame.new(-1.03, 0.052, 0), fold)
	stand(model, "TablewareFork", at * CFrame.new(-0.8, 0, 0.02))
	stand(model, "TablewareKnife", at * CFrame.new(0.8, 0, 0.02))
	stand(model, "TablewareSpoon", at * CFrame.new(0, 0.021, -0.74) * CFrame.Angles(0, math.pi / 2, 0))
	stand(model, "TablewareGoblet", at * CFrame.new(0.86, 0, -0.5))
	stand(model, "TablewareFlute", at * CFrame.new(1.12, 0, -0.27))
end

-- (Level 16) The bride and groom's: 5.6 by 2.4 in ivory, two places laid on the side they sit (its back),
-- low flowers between them and the guests. The only table with places laid (the plan, section 4).
local function couplesTable(): Model
	local model = Instance.new("Model")
	add(model, "Cloth", Vector3.new(5.5, 2.4, 2.3), CFrame.new(0, 1.2, 0), IVORY)
	add(model, "Top", Vector3.new(5.6, 0.1, 2.4), CFrame.new(0, 2.45, 0), IVORY)
	for _, x in { -1.35, 1.35 } do
		placeSetting(model, CFrame.new(x, TABLE_TOP, 0.4))
	end
	stand(model, "EventCenterpiece", CFrame.new(0, TABLE_TOP, -0.65), 1.0)
	return model
end

-- (Level 17) A champagne glass: the approved flute, else a plain one.
local function flute(): Model
	local made = copyOf("TablewareFlute")
	if made then
		return made
	end
	local model = Instance.new("Model")
	disc(model, "Foot", 0, 0, 0.12, 0, 0.03, CHINA)
	disc(model, "Stem", 0, 0, 0.03, 0.03, 0.3, CHINA)
	disc(model, "Bowl", 0, 0, 0.09, 0.3, 0.7, CHINA)
	return model
end

-- (Level 18) One panel of a white dance floor, 3 by 3: a grey bed with the gloss a little inside its edge,
-- so the seams show where two panels meet.
EventPieces.PANEL = 3
local function dancePanel(): Model
	local model = Instance.new("Model")
	local wide = EventPieces.PANEL
	add(model, "Panel", Vector3.new(wide, 0.13, wide), CFrame.new(0, 0.065, 0), Color3.fromRGB(214, 214, 212))
	local gloss = add(
		model,
		"Gloss",
		Vector3.new(wide - 0.06, 0.02, wide - 0.06),
		CFrame.new(0, 0.14, 0),
		Color3.fromRGB(246, 246, 244)
	)
	gloss.Reflectance = 0.12
	return model
end

-- (Level 18) The white tent, 40 across (X) and 30 deep: steel legs every 10, its canvas pitched along the
-- long side, a valance round the eaves, open on every side (EventKit's frameTent, taller: a player on a
-- phone sees under it from behind).
EventPieces.TENT = { x = 40, z = 30, eave = 9, peak = 13.5, bay = 10 }
local function tent(): Model
	local model = Instance.new("Model")
	local T = EventPieces.TENT
	local hx, hz, rise = T.x / 2, T.z / 2, T.peak - T.eave
	local function leg(x: number, z: number)
		local p = add(
			model,
			"Leg",
			Vector3.new(T.eave, 0.35, 0.35),
			CFrame.new(x, T.eave / 2, z) * UP,
			FRAME,
			METAL
		) :: Part
		p.Shape = Enum.PartType.Cylinder
	end
	for x = -hx, hx, T.bay do
		leg(x, -hz)
		leg(x, hz)
	end
	for z = -hz + T.bay, hz - T.bay, T.bay do
		leg(-hx, z)
		leg(hx, z)
	end
	for _, side in { -1, 1 } do
		add(model, "Rail", Vector3.new(T.x, 0.3, 0.3), CFrame.new(0, T.eave - 0.15, side * hz), FRAME, METAL)
		add(model, "Rail", Vector3.new(0.3, 0.3, T.z), CFrame.new(side * hx, T.eave - 0.15, 0), FRAME, METAL)
		-- a slope from its eave, 0.3 out, up to the ridge
		local from, to = Vector3.new(0, T.eave, side * (hz + 0.3)), Vector3.new(0, T.peak, 0)
		add(
			model,
			"Roof",
			Vector3.new(T.x + 0.6, 0.15, (to - from).Magnitude),
			CFrame.lookAt((from + to) / 2, to) * CFrame.new(0, -0.075, 0),
			CANVAS
		)
		-- each end closed under the roof: two wedges, tall where they meet
		for _, half in { -1, 1 } do
			add(
				model,
				"Gable",
				Vector3.new(0.1, rise, hz + 0.3),
				CFrame.new(side * (hx + 0.25), T.eave + rise / 2, half * (hz + 0.3) / 2)
					* CFrame.Angles(0, if half < 0 then 0 else math.pi, 0),
				CANVAS,
				SMOOTH,
				"WedgePart"
			)
		end
		add(
			model,
			"Valance",
			Vector3.new(T.x + 0.7, 0.9, 0.1),
			CFrame.new(0, T.eave - 0.45, side * (hz + 0.3)),
			CANVAS
		)
		add(
			model,
			"Valance",
			Vector3.new(0.1, 0.9, T.z + 0.5),
			CFrame.new(side * (hx + 0.3), T.eave - 0.45, 0),
			CANVAS
		)
	end
	return model
end

-- (Level 16) A linen napkin folded in three.
local function napkin(): Model
	local model = Instance.new("Model")
	add(model, "Napkin", Vector3.new(0.62, 0.05, 0.42), CFrame.new(0, 0.025, 0), BLUSH)
	add(
		model,
		"Fold",
		Vector3.new(0.62, 0.03, 0.2),
		CFrame.new(0, 0.065, 0),
		BLUSH:Lerp(Color3.new(1, 1, 1), 0.25)
	)
	return model
end

local BUILT: { [string]: () -> Model } = {
	ServingPlate = servingPlate,
	EventPlatter = platter,
	EventBanquetTableBare = function()
		return banquetPiece(false)
	end,
	EventTableCloth = function()
		return banquetPiece(true)
	end,
	EventRoundTable = roundTable,
	EventCouplesTable = couplesTable,
	EventFlute = flute,
	EventDancePanel = dancePanel,
	EventTent = tent,
	EventNapkin = napkin,
	PlainChair = plainChair,
}

-- The piece, or nil if there's no such one: not put together here and not in the kit (a place without it).
function EventPieces.build(item: string): Model?
	local fitted = FITTED[item]
	local model: Model?
	if BUILT[item] then
		model = BUILT[item]()
		if model then
			model.WorldPivot = CFrame.new()
		end
	elseif fitted then
		local made = Instance.new("Model")
		if stand(made, fitted.kit, CFrame.new(), fitted.width) then
			made.WorldPivot = CFrame.new()
			model = made
		end
	else
		model = copyOf(item)
	end
	if model then
		model.Name = item
	end
	return model
end

return EventPieces
