-- What the player works with during a job step (Config/Jobs "tool"), made on the server so every
-- player sees it:
--   * Mower: a push mower in front of the player, with the engine running.
--   * Trowel: a hand trowel in the right hand (pulling weeds, planting).
--   * Rake: a leaf rake held across the body, its head on the ground in front.
--   * WateringCan: a watering can in the right hand.
--   * Hose: a pistol-grip hose nozzle in the right hand, spraying water.
--   * Sponge: a soapy sponge in the right hand.  * Cloth: a polishing cloth in the right hand.
-- The nozzle, sponge and cloth are realistic generated meshes (Config/Props, PropService).
-- It lives in a "JobEquipment" model inside the character, welded to it and weightless, so it
-- moves with the player and never changes how they walk. It is put back after a respawn, swapped
-- when a step needs a different tool, and removed when the job ends.
--
-- The mower's "Clippings" and the watering can's "Water" particles are fired by each player's
-- screen as the work happens (WorkController), which also matches the mower's engine sound to
-- how fast its player is walking.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local PropService = require(script.Parent.PropService)

local EquipmentService = {}

local NAME = "JobEquipment"
local RED = Color3.fromRGB(205, 52, 44)
local DARK = Color3.fromRGB(38, 40, 44)
local STEEL = Color3.fromRGB(190, 194, 200)
local WOOD = Color3.fromRGB(150, 98, 52)
local CAN = Color3.fromRGB(64, 150, 120)

type Holding = { tool: Jobs.Tool, ahead: number }
local current: { [Player]: Holding } = {}

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Parent = parent
	return p
end

-- Welds every part of the model to `base`, and `base` to the character part `to`.
local function weldAll(model: Model, base: BasePart, to: BasePart)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p ~= base then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = base
			weld.Part1 = p
			weld.Parent = p
		end
	end
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = to
	weld.Part1 = base
	weld.Parent = base
end

-- Water sprinkling from a watering can's spout (the client emits bursts from it: "Water").
local function waterFrom(spout: BasePart)
	local water = Instance.new("ParticleEmitter")
	water.Name = "Water"
	water.Rate = 0
	water.Lifetime = NumberRange.new(0.35, 0.55)
	water.Speed = NumberRange.new(5, 8)
	water.SpreadAngle = Vector2.new(14, 14)
	water.Acceleration = Vector3.new(0, -35, 0)
	water.Size = NumberSequence.new(0.14)
	water.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	water.Color = ColorSequence.new(Color3.fromRGB(170, 215, 255))
	water.LightEmission = 0.3
	water.EmissionDirection = Enum.NormalId.Front
	water.Parent = spout
end

-- A realistic mesh prop (Config/Props) made into a part of `model`, unanchored and weightless,
-- ready to weld. nil if its mesh won't load.
local function heldMesh(model: Model, propName: string, scale: number, cf: CFrame): BasePart?
	local built = PropService.build(propName, cf, scale, nil)
	local mesh = built and built:FindFirstChildWhichIsA("BasePart")
	if not built or not mesh then
		return nil
	end
	mesh.Anchored = false
	mesh.Massless = true
	mesh.CanCollide = false
	mesh.CanQuery = false
	mesh.CanTouch = false
	mesh.Parent = model
	built:Destroy()
	return mesh
end

-- A push mower: deck on the ground `ahead` studs in front, handle up to the player's hands.
local function mower(model: Model, root: BasePart, humanoid: Humanoid, ahead: number)
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local at = root.CFrame
	local deckCf = at * CFrame.new(0, -feet + 0.55, -ahead)

	local deck = part(model, "Deck", Vector3.new(2.6, 0.45, 2.4), deckCf, RED)
	-- A realistic mower (Config/Props): wheels on the ground, deck where the grass gets cut,
	-- handle reaching back to the player's hands. The "Deck" part stays as an invisible holder
	-- for the clippings and the engine sound.
	local real = heldMesh(model, "Mower", 1, at * CFrame.new(0, -feet + 1.5 + 0.02, -ahead + 0.2))
	if real then
		deck.Transparency = 1
	end
	part(model, "Skirt", Vector3.new(2.7, 0.12, 2.5), deckCf * CFrame.new(0, -0.24, 0), DARK)
	local engine = part(
		model,
		"Engine",
		Vector3.new(0.9, 1.3, 1.3),
		deckCf * CFrame.new(0, 0.6, 0.1) * CFrame.Angles(0, 0, math.pi / 2),
		DARK,
		Enum.Material.Metal
	)
	engine.Shape = Enum.PartType.Cylinder
	part(model, "Cap", Vector3.new(0.5, 0.25, 0.5), deckCf * CFrame.new(0, 1.1, 0.1), RED)
	for _, x in { -1.25, 1.25 } do
		for _, z in { -0.95, 0.95 } do
			-- A cylinder's axis is its X, so the axle runs across the mower.
			local wheel =
				part(model, "Wheel", Vector3.new(0.3, 0.75, 0.75), deckCf * CFrame.new(x, -0.18, z), DARK)
			wheel.Shape = Enum.PartType.Cylinder
		end
	end
	-- Handle: two bars from the back of the deck up to a grip at hand height.
	local grip = at * CFrame.new(0, -0.9, -1.1)
	for _, x in { -0.85, 0.85 } do
		local from = (deckCf * CFrame.new(x, 0.2, 1.1)).Position
		local to = (grip * CFrame.new(x, 0, 0)).Position
		part(
			model,
			"Handle",
			Vector3.new(0.12, 0.12, (to - from).Magnitude),
			CFrame.lookAt((from + to) / 2, to),
			STEEL,
			Enum.Material.Metal
		)
	end
	part(model, "Grip", Vector3.new(1.9, 0.2, 0.2), grip, DARK)
	if real then
		-- The realistic mower replaces the block-built one.
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p ~= deck and p ~= real then
				p:Destroy()
			end
		end
	end

	-- Grass clippings thrown out behind the deck as each spot is cut (fired by WorkController):
	-- small green flecks that tumble and drop.
	local clippings = Instance.new("ParticleEmitter")
	clippings.Name = "Clippings"
	clippings.Texture = "rbxasset://textures/particles/SquareParticle.png"
	clippings.Rate = 0
	clippings.Lifetime = NumberRange.new(0.35, 0.65)
	clippings.Speed = NumberRange.new(3, 6)
	clippings.SpreadAngle = Vector2.new(30, 50)
	clippings.Acceleration = Vector3.new(0, -24, 0)
	clippings.Drag = 2
	clippings.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1, 0.03),
		NumberSequenceKeypoint.new(1, 0.07, 0.02),
	})
	clippings.Squash = NumberSequence.new(1.6) -- long and thin, like cut blades
	clippings.Rotation = NumberRange.new(0, 360)
	clippings.RotSpeed = NumberRange.new(-400, 400)
	clippings.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.75, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	clippings.LightInfluence = 1
	clippings.Color = ColorSequence.new(Color3.fromRGB(122, 164, 72), Color3.fromRGB(80, 118, 48))
	clippings.EmissionDirection = Enum.NormalId.Back
	clippings.Parent = deck

	if Sounds.Mower ~= "" then
		local sound = Instance.new("Sound")
		sound.Name = "Engine"
		sound.SoundId = Sounds.Mower
		sound.Looped = true
		sound.Volume = 0.45
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 8
		sound.RollOffMaxDistance = 90
		sound.Parent = deck
		sound:Play()
	end

	weldAll(model, deck, root)
end

-- A leaf rake held across the body: the head on the ground `ahead` studs in front, the handle up
-- to the right hand. Welded to the body (not the hand) so it sweeps steadily while walking.
local function rake(model: Model, root: BasePart, humanoid: Humanoid, ahead: number)
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local at = root.CFrame
	-- A little above the ground, so it shows over the raised flower beds (0.6 studs tall).
	local headCf = at * CFrame.new(0.2, -feet + 0.75, -ahead)
	local head = part(model, "Head", Vector3.new(2, 0.12, 0.16), headCf, STEEL, Enum.Material.Metal)
	-- A realistic rake (Config/Props): its head lies at `ahead`, the handle rises back to the hands.
	-- "Head" stays as an invisible holder it's welded to.
	local scale = 5.5
	local real = heldMesh(
		model,
		"Rake",
		scale,
		headCf * CFrame.new(-0.2, 0.3 * scale / 2 - 0.13, 0.5216 * scale / 2 - 0.1)
	)
	-- Tines fan forward from the head bar, lying on the ground.
	for n = 0, 8 do
		local x = -0.9 + n * 0.225
		part(
			model,
			"Tine",
			Vector3.new(0.06, 0.05, 0.55),
			headCf * CFrame.new(x, -0.03, -0.3) * CFrame.Angles(0, x * -0.15, 0),
			STEEL,
			Enum.Material.Metal
		)
	end
	-- Two braces from the ends of the head to where the handle meets it.
	local neck = (headCf * CFrame.new(0, 0.05, 0.7)).Position
	for _, x in { -0.95, 0.95 } do
		local from = (headCf * CFrame.new(x, 0, 0)).Position
		part(
			model,
			"Brace",
			Vector3.new(0.05, 0.05, (neck - from).Magnitude),
			CFrame.lookAt((from + neck) / 2, neck),
			STEEL,
			Enum.Material.Metal
		)
	end
	local grip = (at * CFrame.new(0.75, -0.5, -0.8)).Position
	part(
		model,
		"Handle",
		Vector3.new(0.14, 0.14, (grip - neck).Magnitude),
		CFrame.lookAt((grip + neck) / 2, grip),
		WOOD,
		Enum.Material.Wood
	)
	if real then
		head.Transparency = 1
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p ~= head and p ~= real then
				p:Destroy()
			end
		end
	end
	weldAll(model, head, root)
end

-- Something held in the right hand, pointing forward.
local function inHand(model: Model, character: Model, tool: Jobs.Tool)
	local hand = (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	if not hand then
		return
	end
	-- The bottom of the hand, facing where the hand faces.
	local at = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	local base: BasePart
	-- Realistic trowel (Config/Props): blade forward, handle in the hand.
	local realTrowel = if tool == "Trowel"
		then heldMesh(
			model,
			"Trowel",
			8,
			at * CFrame.new(0, -0.05, -0.5) * CFrame.Angles(math.rad(-12), 0, 0)
		)
		else nil
	-- Realistic watering can, hanging from its top handle, spout forward.
	local canScale = 1.75
	local realCan = if tool == "WateringCan"
		then heldMesh(model, "WateringCan", canScale, at * CFrame.new(0, -0.657 * canScale / 2 - 0.05, -0.1))
		else nil
	if realTrowel then
		base = realTrowel
	elseif realCan then
		base = realCan
		-- The water comes out of the sprinkler head at the end of the spout.
		local tip = (realCan.CFrame * CFrame.new(-0.39 * canScale, 0.19 * canScale, 0)).Position -- spout: -X as generated
		local spout = part(
			model,
			"Spout",
			Vector3.new(0.2, 0.2, 0.1),
			CFrame.lookAt(tip, tip + at.LookVector + Vector3.new(0, -1.2, 0)),
			STEEL
		)
		spout.Transparency = 1
		waterFrom(spout)
	elseif tool == "Trowel" then
		base = part(
			model,
			"Handle",
			Vector3.new(0.25, 0.25, 0.9),
			at * CFrame.new(0, 0, -0.2),
			WOOD,
			Enum.Material.Wood
		)
		part(
			model,
			"Neck",
			Vector3.new(0.08, 0.08, 0.35),
			at * CFrame.new(0, 0, -0.8),
			STEEL,
			Enum.Material.Metal
		)
		local blade = part(
			model,
			"Blade",
			Vector3.new(0.45, 0.06, 0.8),
			at * CFrame.new(0, -0.05, -1.3) * CFrame.Angles(math.rad(-12), 0, 0),
			STEEL,
			Enum.Material.Metal
		)
		blade.Reflectance = 0.15
	elseif tool == "WateringCan" then
		-- Carried by the handle on top; the body hangs below the hand, the spout points forward.
		base = part(model, "Handle", Vector3.new(0.12, 0.12, 0.7), at, CAN)
		for _, z in { -0.3, 0.3 } do
			part(model, "Post", Vector3.new(0.1, 0.25, 0.1), at * CFrame.new(0, -0.12, z), CAN)
		end
		local body = part(
			model,
			"Body",
			Vector3.new(0.8, 0.8, 0.8),
			at * CFrame.new(0, -0.65, 0) * CFrame.Angles(0, 0, math.pi / 2),
			CAN,
			Enum.Material.Metal
		)
		body.Shape = Enum.PartType.Cylinder
		local from = (at * CFrame.new(0, -0.85, -0.35)).Position
		local tip = (at * CFrame.new(0, -0.35, -1.25)).Position
		part(
			model,
			"Neck",
			Vector3.new(0.12, 0.12, (tip - from).Magnitude),
			CFrame.lookAt((from + tip) / 2, tip),
			CAN,
			Enum.Material.Metal
		)
		-- The sprinkler head, facing forward and down, where the water comes out.
		local forward = at.LookVector
		local spout = part(
			model,
			"Spout",
			Vector3.new(0.3, 0.3, 0.12),
			CFrame.lookAt(tip, tip + forward + Vector3.new(0, -1.2, 0)),
			STEEL,
			Enum.Material.Metal
		)
		waterFrom(spout)
	elseif tool == "Sponge" or tool == "Cloth" then
		-- Realistic meshes (Config/Props), held flat under the hand.
		local held = heldMesh(model, tool, 1.15, at * CFrame.new(0, -0.15, -0.15))
		if not held then
			return
		end
		base = held
		if tool == "Sponge" then
			-- Soapy water dripping off it.
			local drips = Instance.new("ParticleEmitter")
			drips.Name = "Suds"
			drips.Rate = 5
			drips.Lifetime = NumberRange.new(0.5, 0.9)
			drips.Speed = NumberRange.new(0.5, 1.5)
			drips.SpreadAngle = Vector2.new(30, 30)
			drips.Acceleration = Vector3.new(0, -12, 0)
			drips.Size = NumberSequence.new(0.12)
			drips.Transparency = NumberSequence.new(0.2)
			drips.Color = ColorSequence.new(Color3.fromRGB(250, 252, 255))
			drips.EmissionDirection = Enum.NormalId.Bottom
			drips.Parent = held
		end
	else
		local green = Color3.fromRGB(46, 140, 70)
		-- A realistic pistol-grip nozzle (Config/Props "Nozzle"): grip in the hand, head forward.
		-- The water comes out of the "Nozzle" point at the front of its head.
		local scale = 1.25
		local grip = heldMesh(model, "Nozzle", scale, at * CFrame.new(0, 0.2, -0.2))
		local nozzle: BasePart
		if grip then
			grip.Name = "Grip"
			base = grip
			nozzle = part(
				model,
				"Nozzle",
				Vector3.new(0.1, 0.1, 0.1),
				grip.CFrame * CFrame.new(0, 0.25 * scale, -0.32 * scale),
				STEEL
			)
			nozzle.Transparency = 1
		else
			base = part(model, "Grip", Vector3.new(0.3, 0.55, 0.3), at * CFrame.new(0, 0.1, -0.1), green)
			nozzle = part(
				model,
				"Nozzle",
				Vector3.new(0.18, 0.18, 0.8),
				at * CFrame.new(0, 0.3, -0.6),
				STEEL,
				Enum.Material.Metal
			)
		end
		-- Hose: drops from the grip down to the ground behind the player.
		local from = (at * CFrame.new(0, -0.15, 0)).Position
		local to = (at * CFrame.new(0, -1.9, 1.4)).Position
		part(
			model,
			"Hose",
			Vector3.new(0.18, 0.18, (to - from).Magnitude),
			CFrame.lookAt((from + to) / 2, to),
			green
		)
		local spray = Instance.new("ParticleEmitter")
		spray.Name = "Spray"
		spray.Rate = 120
		spray.Lifetime = NumberRange.new(0.35, 0.55)
		spray.Speed = NumberRange.new(14, 18)
		spray.SpreadAngle = Vector2.new(10, 10)
		spray.Acceleration = Vector3.new(0, -40, 0)
		spray.Size =
			NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.8) })
		spray.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.7, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		spray.Color = ColorSequence.new(Color3.fromRGB(225, 242, 255))
		spray.LightEmission = 0.5
		spray.EmissionDirection = Enum.NormalId.Front
		spray.Parent = nozzle
	end
	weldAll(model, base, hand)
end

local function remove(player: Player)
	local character = player.Character
	local old = character and character:FindFirstChild(NAME)
	if old then
		old:Destroy()
	end
end

local function build(player: Player)
	remove(player)
	local holding = current[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not holding or not character or not root or not humanoid then
		return
	end
	local model = Instance.new("Model")
	model.Name = NAME
	model:SetAttribute("Tool", holding.tool)
	if holding.tool == "Mower" then
		mower(model, root, humanoid, holding.ahead)
	elseif holding.tool == "Rake" then
		rake(model, root, humanoid, holding.ahead)
	else
		inHand(model, character, holding.tool)
	end
	model.Parent = character
end

-- Hands the player a tool (`ahead`: how far in front of them it works, for the mower and rake).
function EquipmentService.give(player: Player, tool: Jobs.Tool, ahead: number)
	current[player] = { tool = tool, ahead = ahead }
	build(player)
end

-- Takes the equipment away (the job ended).
function EquipmentService.take(player: Player)
	current[player] = nil
	remove(player)
end

function EquipmentService.Start()
	local function watch(player: Player)
		player.CharacterAppearanceLoaded:Connect(function()
			if current[player] then
				build(player)
			end
		end)
	end
	-- Load the tool meshes now, so handing one over later doesn't wait on the download.
	task.spawn(function()
		for _, name in { "Nozzle", "Sponge", "Cloth" } do
			local warm = PropService.build(name, CFrame.new(), 1, nil)
			if warm then
				warm:Destroy()
			end
		end
	end)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		current[player] = nil
	end)
end

return EquipmentService
