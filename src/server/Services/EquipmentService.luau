-- What the player works with during a job, made on the server so every player sees it:
--   * Lawn mowing: a push mower in front of the player, with the engine running.
--   * Gardening: a trowel in the right hand.
--   * Car wash: a hose nozzle in the right hand, spraying water.
-- It lives in a "JobEquipment" model inside the character, welded to it and weightless, so it
-- moves with the player and never changes how they walk. It is put back after a respawn and
-- removed when the job ends.
--
-- The mower's "Clippings" particles are only fired by the mowing player's own screen
-- (WorkController), which also matches the engine sound to how fast they're walking.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)

local EquipmentService = {}

local NAME = "JobEquipment"
local RED = Color3.fromRGB(205, 52, 44)
local DARK = Color3.fromRGB(38, 40, 44)
local STEEL = Color3.fromRGB(190, 194, 200)

local current: { [Player]: string } = {} -- player -> job id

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

-- A push mower: deck on the ground `ahead` studs in front, handle up to the player's hands.
local function mower(model: Model, root: BasePart, humanoid: Humanoid, ahead: number)
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local at = root.CFrame
	local deckCf = at * CFrame.new(0, -feet + 0.55, -ahead)

	local deck = part(model, "Deck", Vector3.new(2.6, 0.45, 2.4), deckCf, RED)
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

	local clippings = Instance.new("ParticleEmitter")
	clippings.Name = "Clippings"
	clippings.Rate = 0
	clippings.Lifetime = NumberRange.new(0.4, 0.7)
	clippings.Speed = NumberRange.new(4, 7)
	clippings.SpreadAngle = Vector2.new(35, 35)
	clippings.Acceleration = Vector3.new(0, -25, 0)
	clippings.Size = NumberSequence.new(0.18)
	clippings.Color = ColorSequence.new(Color3.fromRGB(128, 172, 84), Color3.fromRGB(78, 118, 50))
	clippings.EmissionDirection = Enum.NormalId.Right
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

-- Something held in the right hand, pointing forward.
local function inHand(model: Model, character: Model, jobId: string)
	local hand = (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	if not hand then
		return
	end
	-- The bottom of the hand, facing where the hand faces.
	local at = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2, 0)
	local base: BasePart
	if jobId == "Gardening" then
		base = part(
			model,
			"Handle",
			Vector3.new(0.25, 0.25, 0.9),
			at * CFrame.new(0, 0, -0.2),
			Color3.fromRGB(150, 98, 52),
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
	else
		local green = Color3.fromRGB(46, 140, 70)
		base = part(model, "Grip", Vector3.new(0.3, 0.55, 0.3), at * CFrame.new(0, 0.1, -0.1), green)
		local nozzle = part(
			model,
			"Nozzle",
			Vector3.new(0.18, 0.18, 0.8),
			at * CFrame.new(0, 0.3, -0.6),
			STEEL,
			Enum.Material.Metal
		)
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
	local jobId = current[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local def = jobId and Jobs[jobId]
	if not jobId or not character or not root or not humanoid or not def then
		return
	end
	local model = Instance.new("Model")
	model.Name = NAME
	model:SetAttribute("JobId", jobId)
	if jobId == "LawnMowing" then
		mower(model, root, humanoid, def.work.ahead)
	else
		inHand(model, character, jobId)
	end
	model.Parent = character
end

-- Hands the player the equipment for this job.
function EquipmentService.give(player: Player, jobId: string)
	current[player] = jobId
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
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		current[player] = nil
	end)
end

return EquipmentService
