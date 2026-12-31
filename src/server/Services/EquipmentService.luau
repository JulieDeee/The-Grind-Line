-- What the player works with during a job step (Config/Jobs "tool"), made on the server so every
-- player sees it:
--   * Mower: a push mower in front of the player, with the engine running.
--   * Trowel: a hand trowel in the right hand (pulling weeds, planting).
--   * Rake: a leaf rake held across the body, its head on the ground in front.
--   * Broom: a push broom, its head on the floor in front and the handle in both hands.
--   * WateringCan: a watering can in the right hand.
--   * Hose: a pistol-grip hose nozzle in the right hand, spraying water.
--   * Sponge: a soapy sponge in the right hand.  * Cloth: a polishing cloth in the right hand.
--   * Leash: the loop of a dog's leash in the right hand. The dog itself is drawn by every
--     screen (DogController) from the character's "Dog" attributes, which walkDog sets; the leash
--     runs from the "LeashGrip" point to the dog's collar. The player walks at the dog's pace.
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
local RunService = game:GetService("RunService")

local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Groceries = require(ReplicatedStorage.Shared.Config.Groceries)
local Hartwell = require(ReplicatedStorage.Shared.Config.Hartwell)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Props = require(ReplicatedStorage.Shared.Config.Props).Props
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local ToolMotion = require(ReplicatedStorage.Shared.Config.ToolMotion)
local BroomPose = require(ReplicatedStorage.Shared.Util.BroomPose)
local CleanerPose = require(ReplicatedStorage.Shared.Util.CleanerPose)
local MovementService = require(script.Parent.MovementService)
local PropService = require(script.Parent.PropService)

local EquipmentService = {}

local NAME = "JobEquipment"
local ARM = "JobArm" -- the IKControls that put the hands on the tool
local HAND_TARGET = "JobHandTarget" -- where the right hand goes, moved by each screen
local RED = Color3.fromRGB(205, 52, 44)
local DARK = Color3.fromRGB(38, 40, 44)
local STEEL = Color3.fromRGB(190, 194, 200)
local WOOD = Color3.fromRGB(150, 98, 52)
local CAN = Color3.fromRGB(64, 150, 120)

type Holding = { tool: Jobs.Tool, ahead: number, order: string?, longer: number? }
local current: { [Player]: Holding } = {}
type Dog = NPCs.Dog?
-- The dogs each player is walking, by slot: 1 is the customer's, more on a group walk.
local dogs: { [Player]: { [number]: NPCs.Dog } } = {}
-- (dog walks from Level 10 on) Players whose walk keeps to narrow sidewalks: its dogs walk closer together.
local closeDogs: { [Player]: boolean } = {}
local MAX_DOGS = 4
-- A pro leash on this job (JobService, from Util/Gear): walking speed by dogs on it, sniff scale.
local leashes: { [Player]: { speeds: { number }, sniffScale: number? } } = {}
-- The tier of each tool slot on this job (JobService, from the items the player chose): each tool
-- is built in its item's Hartwell look (Config/Hartwell), so everyone sees Standard or Pro.
local gearTiers: { [Player]: { [string]: number } } = {}
-- The tier of the tool being built right now (heldMesh picks the look by it).
local building = 1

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

-- Welds every part of the model to `base`, and `base` to the character part `to`. A `movable`
-- tool is joined by a Weld named "Attach" whose C0 each screen moves (the rake's strokes).
-- The tool's own pieces use Welds with their offsets written in, not WeldConstraints: a
-- WeldConstraint works its offset out on each screen from where the pieces are when it arrives,
-- and a player who is still walking when the tool is handed over could get it out of place.
local function weldAll(model: Model, base: BasePart, to: BasePart, movable: boolean?)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p ~= base then
			local weld = Instance.new("Weld")
			weld.Part0 = base
			weld.Part1 = p
			weld.C0 = base.CFrame:ToObjectSpace(p.CFrame)
			weld.Parent = p
		end
	end
	if movable then
		local weld = Instance.new("Weld")
		weld.Name = "Attach"
		weld.Part0 = to
		weld.Part1 = base
		weld.C0 = to.CFrame:ToObjectSpace(base.CFrame)
		weld.Parent = base
		return
	end
	local weld = Instance.new("Weld")
	weld.Part0 = to
	weld.Part1 = base
	weld.C0 = to.CFrame:ToObjectSpace(base.CFrame)
	weld.Parent = base
end

-- Welds one part to another where it is.
local function weldTo(p: BasePart, to: BasePart, name: string?)
	local weld = Instance.new("Weld")
	weld.Name = name or "Weld"
	weld.Part0 = to
	weld.Part1 = p
	weld.C0 = to.CFrame:ToObjectSpace(p.CFrame)
	weld.Parent = p
end

-- A point on `holder` at the world position `at`, for a hand to hold.
local function gripPoint(holder: BasePart, name: string, at: Vector3): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Parent = holder
	attachment.WorldPosition = at
	return attachment
end

-- Puts one arm on IK: its hand reaches for `target` (the elbow bends naturally). A `turned` hand
-- also takes the target's angle (a tool held in the hand); otherwise only its place (a handle).
local function armTo(character: Model, humanoid: Humanoid, side: string, target: Attachment, turned: boolean?)
	local upper = character:FindFirstChild(`{side}UpperArm`)
	local hand = character:FindFirstChild(`{side}Hand`)
	if not (upper and upper:IsA("BasePart") and hand and hand:IsA("BasePart")) then
		return -- not an R15 body: the tool is still held, the arm just doesn't follow it
	end
	local ik = Instance.new("IKControl")
	ik.Name = ARM
	ik.Type = if turned then Enum.IKControlType.Transform else Enum.IKControlType.Position
	ik.ChainRoot = upper
	ik.EndEffector = hand
	ik.Target = target
	ik.SmoothTime = 0.05
	ik.Parent = humanoid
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

-- Water spraying, looped (the car wash hose, the pressure washer's jet); everyone nearby hears it.
local function spraySound(parent: BasePart, volume: number)
	if Sounds.Spray == "" then
		return
	end
	local sound = Instance.new("Sound")
	sound.Name = "Spray"
	sound.SoundId = Sounds.Spray
	sound.Looped = true
	sound.Volume = volume
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 6
	sound.RollOffMaxDistance = 50
	sound.Parent = parent
	sound:Play()
end

-- A realistic mesh prop (Config/Props) made into a part of `model`, unanchored and weightless,
-- ready to weld. nil if its mesh won't load.
-- A realistic tool (Config/Props) in the Hartwell look of the tool being built: Standard or Pro
-- (a Pro tool bigger where its benefit is, with its add-ons and plate).
local function heldMesh(model: Model, propName: string, scale: number, cf: CFrame): BasePart?
	local name = Hartwell.prop(propName, building)
	local built = PropService.build(name, cf, scale, nil)
	local mesh = built and built:FindFirstChildWhichIsA("BasePart")
	if not built or not mesh then
		return nil
	end
	mesh.Anchored = false
	mesh.Massless = true
	mesh.CanCollide = false
	mesh.CanQuery = false
	mesh.CanTouch = false
	local stretch = Hartwell.stretch(name)
	if stretch then
		mesh.Size *= stretch
	end
	mesh.Parent = model
	built:Destroy()
	Hartwell.dress(mesh, name, scale)
	return mesh
end

-- How much longer (Z) the pressure washer's gun is in this look (the Pro lance).
local function gunLength(): number
	local stretch = Hartwell.stretch(Hartwell.prop("WasherGun", building))
	return if stretch then stretch.Z else 1
end

-- The Pro Gardening Kit's gloves: each hand again in Hartwell orange, a little bigger, with a black
-- cuff at the wrist. Welded to the hands (after the tool is built and welded).
local function gloves(model: Model, character: Model)
	for _, side in { "Left", "Right" } do
		local hand = character:FindFirstChild(`{side}Hand`)
		if not (hand and hand:IsA("BasePart")) then
			continue
		end
		local glove: BasePart
		local copy = if hand:IsA("MeshPart") then hand:Clone() else nil
		if copy then
			copy:ClearAllChildren()
			copy.TextureID = ""
			glove = copy
		else
			glove = Instance.new("Part")
		end
		glove.Name = `{side}Glove`
		glove.Size = hand.Size * 1.06
		glove.CFrame = hand.CFrame
		glove.Color = Hartwell.ORANGE
		glove.Material = Enum.Material.SmoothPlastic -- coated work gloves
		glove.Transparency = 0
		glove.Anchored = false
		glove.CanCollide = false
		glove.CanQuery = false
		glove.CanTouch = false
		glove.Massless = true
		glove.CastShadow = false
		glove.Parent = model
		local cuff = Instance.new("Part")
		cuff.Name = `{side}Cuff`
		cuff.Shape = Enum.PartType.Cylinder -- along its X: turned to run up the arm
		local across = math.min(hand.Size.X, hand.Size.Z) * 1.02
		cuff.Size = Vector3.new(0.14, across, across)
		cuff.CFrame = hand.CFrame * CFrame.new(0, hand.Size.Y / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
		cuff.Color = Hartwell.BLACK
		cuff.Material = Enum.Material.SmoothPlastic
		cuff.CanCollide = false
		cuff.CanQuery = false
		cuff.CanTouch = false
		cuff.Massless = true
		cuff.CastShadow = false
		cuff.Parent = model
		for _, p in { glove, cuff } do
			local weld = Instance.new("Weld")
			weld.Part0 = hand
			weld.Part1 = p
			weld.C0 = hand.CFrame:ToObjectSpace(p.CFrame)
			weld.Parent = p
		end
	end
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
	-- Both hands on the grip bar.
	local character = humanoid.Parent :: Model
	for _, side in { "Left", "Right" } do
		local x = if side == "Left" then -0.55 else 0.55
		armTo(character, humanoid, side, gripPoint(deck, `{side}Grip`, (grip * CFrame.new(x, 0, 0)).Position))
	end
end

-- A leaf rake held across the body: the head on the ground `ahead` studs in front, the handle up
-- to the right hand. Welded to the body (not the hand) so it sweeps steadily while walking.
-- A window tool on an aluminium extension pole, held up in front in both hands and leaning a
-- little toward the glass, with a realistic strip washer or squeegee head (Config/Props) on top
-- at window height. Like the rake it hangs on a joint each screen moves (ToolMotion), and the
-- hands follow grips on the pole, so the pole stays upright whatever the wrists do.
-- (Level 15) `longer`: this much more pole above the hands, for Town Hall's tall windows.
local function windowPole(model: Model, root: BasePart, humanoid: Humanoid, tool: Jobs.Tool, longer: number)
	local at = root.CFrame
	local bottom = (at * CFrame.new(0.45, -1.7, -0.75)).Position
	local top = (at * CFrame.new(0.45, 3.9, -1.55)).Position
	local up = (top - bottom).Unit
	local grip = top -- (the hands stay where they are, however long the pole)
	top += up * longer
	if longer > 0 then
		model:SetAttribute("Motion", `Long{tool}`) -- (Config/ToolMotion: its head is higher up)
	end
	-- The joint's holder: at the top of the pole, turned like the body (so the motion's side to
	-- side and up and down are the player's).
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), CFrame.new(top) * at.Rotation, STEEL)
	holder.Transparency = 1
	local pole = part(
		model,
		"Pole",
		Vector3.new((top - bottom).Magnitude, 0.13, 0.13),
		CFrame.fromMatrix((top + bottom) / 2, up, at.RightVector:Cross(up)),
		STEEL,
		Enum.Material.Metal
	)
	pole.Shape = Enum.PartType.Cylinder
	-- The head: across the top of the pole, facing the glass.
	local scale = 2.4
	local size = if tool == "Washer" then 0.5 else 0.45
	local facing = CFrame.fromMatrix(top, at.RightVector, up)
	local head = heldMesh(model, tool, scale, facing * CFrame.new(0, size * scale / 2 - 0.08, 0))
	if head and tool == "Washer" then
		-- Soapy water dripping off the sleeve.
		local drips = Instance.new("ParticleEmitter")
		drips.Name = "Drips"
		drips.Rate = 4
		drips.Lifetime = NumberRange.new(0.6, 1)
		drips.Speed = NumberRange.new(0.3, 1)
		drips.SpreadAngle = Vector2.new(20, 20)
		drips.Acceleration = Vector3.new(0, -20, 0)
		drips.Size = NumberSequence.new(0.1)
		drips.Transparency = NumberSequence.new(0.25)
		drips.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
		drips.EmissionDirection = Enum.NormalId.Bottom
		drips.Parent = head
	end
	weldAll(model, holder, root, true)
	-- Right hand at chest height on the pole, left hand lower down it.
	local character = humanoid.Parent :: Model
	armTo(character, humanoid, "Right", gripPoint(holder, "RightGrip", bottom:Lerp(grip, 0.36)))
	armTo(character, humanoid, "Left", gripPoint(holder, "LeftGrip", bottom:Lerp(grip, 0.18)))
end

-- A leaf blower held at the right hip by its top handle, the tube pointing forward and down at
-- the ground in front. Like the rake it hangs on a joint each screen moves (swept side to side).
-- Air and bits of leaf blow out of the nozzle, and the motor runs (everyone nearby hears it).
local function blower(model: Model, root: BasePart, humanoid: Humanoid)
	local scale = 1.6
	local at = root.CFrame * CFrame.new(0.95, -1.7, -0.6)
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), at, STEEL)
	holder.Transparency = 1
	-- Generated with the tube to +Z: turned round so it points forward.
	local facing = at * CFrame.Angles(0, math.pi, 0)
	local body = heldMesh(model, "Blower", scale, facing)
	if not body then
		-- A plain blower if the mesh won't load: an orange motor and a black tube.
		part(model, "Motor", Vector3.new(0.8, 0.9, 1), at, Color3.fromRGB(226, 110, 30))
		part(
			model,
			"Tube",
			Vector3.new(0.3, 0.3, 2.2),
			at * CFrame.new(0, -0.5, -1.4) * CFrame.Angles(math.rad(-25), 0, 0),
			DARK
		)
	end
	-- The nozzle at the end of the tube: the air comes out of it (the Pro blower's wide flat
	-- nozzle reaches a little farther, and blows a wider, faster stream).
	local pro = building >= 2
	local tip = (facing * if pro
		then CFrame.new(0, -0.665 * scale, 1.22 * scale)
		else CFrame.new(0, -0.55 * scale, 0.97 * scale)).Position
	local nozzle = part(
		model,
		"Nozzle",
		Vector3.new(0.2, 0.2, 0.1),
		CFrame.lookAt(tip, tip + at.LookVector * 2 + Vector3.new(0, -1.1, 0)),
		STEEL
	)
	nozzle.Transparency = 1
	local air = Instance.new("ParticleEmitter")
	air.Name = "Air"
	air.Rate = if pro then 22 else 14
	air.Lifetime = NumberRange.new(0.25, 0.45)
	air.Speed = if pro then NumberRange.new(17, 24) else NumberRange.new(14, 20)
	air.SpreadAngle = if pro then Vector2.new(22, 22) else Vector2.new(12, 12)
	air.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, if pro then 0.95 else 0.7),
	})
	air.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
	air.Color = ColorSequence.new(Color3.fromRGB(205, 196, 176))
	air.EmissionDirection = Enum.NormalId.Front
	air.Parent = nozzle
	if Sounds.Blower ~= "" then
		local sound = Instance.new("Sound")
		sound.Name = "Engine"
		sound.SoundId = Sounds.Blower
		sound.Looped = true
		sound.Volume = 0.3
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 8
		sound.RollOffMaxDistance = 90
		sound.Parent = holder
		sound:Play()
	end
	weldAll(model, holder, root, true)
	local character = humanoid.Parent :: Model
	armTo(
		character,
		humanoid,
		"Right",
		gripPoint(holder, "RightGrip", (facing * CFrame.new(0, 0.53 * scale, -0.33 * scale)).Position)
	)
end

-- An order carried in front with both arms, hands at its lower sides: a grocery bag, a Hartwell
-- box or a Threads bag (Config/Groceries.ORDERS, by the step's tool). Like the rake it hangs on a
-- joint each screen moves (a little bob with each step), and the hands follow it.
-- (Level 11, L3) The job's own order, when JobService names it, so the package in hand is the one
-- on the bike: Mrs. Bennett's papers in their document box, not a Hartwell box.
local CARRIED = { Bags = "GroceryDelivery", Box = "HardwareDelivery", ShoppingBag = "ThreadsDelivery" }

local function carryOrder(model: Model, root: BasePart, humanoid: Humanoid, tool: string, orderId: string?)
	local own = orderId and Groceries.ORDERS[orderId]
	local order = if own and Props[own.carry]
		then own
		else Groceries.ORDERS[CARRIED[tool] or "GroceryDelivery"]
	local size = Props[order.carry].size * order.scale
	local at = root.CFrame * CFrame.new(0, 0.1, -(0.75 + size.Z / 2))
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), at, STEEL)
	holder.Transparency = 1
	local bag = heldMesh(model, order.carry, order.scale, at)
	if not bag then
		-- A plain paper bag if the mesh won't load.
		bag = part(model, "Bag", size, at, Color3.fromRGB(196, 160, 112))
		bag.Material = Enum.Material.Cardboard
	end
	weldAll(model, holder, root, true)
	local character = humanoid.Parent :: Model
	local half = size.X / 2
	local low = -math.min(0.35, size.Y * 0.3)
	armTo(
		character,
		humanoid,
		"Right",
		gripPoint(holder, "RightGrip", (at * CFrame.new(half, low, 0.05)).Position)
	)
	armTo(
		character,
		humanoid,
		"Left",
		gripPoint(holder, "LeftGrip", (at * CFrame.new(-half, low, 0.05)).Position)
	)
end

-- A canister vacuum (one mesh: the canister on its wheels, the wand and the floor brush at -Z as
-- generated): rolled along in front, the brush `ahead` studs out, the right hand on the handle at
-- the top of the wand. It hangs on a joint each screen moves, so the brush is pushed in and out.
local function vacuum(model: Model, root: BasePart, humanoid: Humanoid, ahead: number)
	local scale = 2
	local size = Vector3.new(0.674, 1.827, 1.2) * scale
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local at = root.CFrame * CFrame.new(0.35, -feet + size.Y / 2, -(ahead - size.Z / 2))
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), at, STEEL)
	holder.Transparency = 1
	local body = heldMesh(model, "Vacuum", scale, at)
	if not body then
		-- A plain vacuum if the mesh won't load: a red canister and a grey wand.
		part(
			model,
			"Canister",
			Vector3.new(1.1, 1.2, 1.4),
			at * CFrame.new(0, -1.2, 0.4),
			Color3.fromRGB(196, 40, 36)
		)
		part(model, "Wand", Vector3.new(0.15, 3, 0.15), at * CFrame.Angles(math.rad(-30), 0, 0), STEEL)
	end
	if Sounds.Vacuum ~= "" then
		local sound = Instance.new("Sound")
		sound.Name = "Engine"
		sound.SoundId = Sounds.Vacuum
		sound.Looped = true
		sound.PlaybackRegionsEnabled = true
		sound.LoopRegion = NumberRange.new(3, 12) -- the motor running (not switching on and off)
		sound.Volume = 0.35
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 6
		sound.RollOffMaxDistance = 60
		sound.Parent = holder
		sound:Play()
	end
	weldAll(model, holder, root, true)
	local character = humanoid.Parent :: Model
	armTo(
		character,
		humanoid,
		"Right",
		gripPoint(holder, "RightGrip", (at * CFrame.new(0, 0.42 * size.Y, 0.22 * size.Z)).Position)
	)
end

-- The pressure washer's motor, heard from the tool.
local function washerSound(holder: BasePart)
	if Sounds.PressureWasher == "" then
		return
	end
	local sound = Instance.new("Sound")
	sound.Name = "Engine"
	sound.SoundId = Sounds.PressureWasher
	sound.Looped = true
	sound.Volume = 0.35
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = 70
	sound.Parent = holder
	sound:Play()
end

-- A pressure washer's spray gun held low in both hands, the lance angled down so the jet hits the
-- ground `ahead` studs in front, where a cloud of spray rises. Swept side to side (ToolMotion).
-- (Level 17) `up`: the jet goes at a truck's side, this far off the ground, with the gun held level.
local function pressureWasher(model: Model, root: BasePart, humanoid: Humanoid, ahead: number, up: number)
	local scale = 2.2
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local tilt = if up > 0 then 6 else -32
	local at = root.CFrame * CFrame.new(0.55, -0.85, -0.95) * CFrame.Angles(math.rad(tilt), 0, 0)
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), at, STEEL)
	holder.Transparency = 1
	if not heldMesh(model, "WasherGun", scale, at) then
		-- A plain gun if the mesh won't load: a yellow grip and a steel lance.
		part(
			model,
			"Grip",
			Vector3.new(0.3, 0.7, 0.5),
			at * CFrame.new(0, -0.3, 0.5),
			Color3.fromRGB(230, 180, 40)
		)
		part(model, "Lance", Vector3.new(0.1, 0.1, 2), at * CFrame.new(0, 0.1, -0.6), STEEL)
	end
	-- The jet, from the nozzle at the end of the lance to the ground in front (the Pro lance is
	-- longer: the whole gun is built longer, so its points move with it).
	local long = gunLength()
	local tip = (at * CFrame.new(0, 0.2 * scale, -0.52 * scale * long)).Position
	local hit = (root.CFrame * CFrame.new(0, -feet + 0.1 + up, -ahead)).Position
	local nozzle = part(model, "Nozzle", Vector3.new(0.1, 0.1, 0.1), CFrame.lookAt(tip, hit), STEEL)
	nozzle.Transparency = 1
	local jet = Instance.new("ParticleEmitter")
	jet.Name = "Jet"
	jet.Rate = 110
	jet.Lifetime = NumberRange.new(0.08, 0.12)
	jet.Speed = NumberRange.new((hit - tip).Magnitude / 0.1)
	jet.SpreadAngle = Vector2.new(3, 3)
	jet.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 0.32),
	})
	jet.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 0.6),
	})
	jet.Color = ColorSequence.new(Color3.fromRGB(215, 235, 255))
	jet.LightEmission = 0.2
	jet.EmissionDirection = Enum.NormalId.Front
	jet.Parent = nozzle
	local ground = part(model, "Spray", Vector3.new(0.2, 0.2, 0.2), CFrame.new(hit), STEEL)
	ground.Transparency = 1
	local mist = Instance.new("ParticleEmitter")
	mist.Name = "Mist"
	mist.Rate = 45
	mist.Lifetime = NumberRange.new(0.35, 0.7)
	mist.Speed = NumberRange.new(2, 5)
	mist.SpreadAngle = Vector2.new(70, 70)
	mist.Acceleration = Vector3.new(0, -6, 0)
	mist.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1.1),
	})
	mist.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	mist.Color = ColorSequence.new(Color3.fromRGB(225, 238, 250))
	mist.EmissionDirection = Enum.NormalId.Top
	mist.Parent = ground
	spraySound(ground, 0.25)
	washerSound(holder)
	weldAll(model, holder, root, true)
	local character = humanoid.Parent :: Model
	armTo(
		character,
		humanoid,
		"Right",
		gripPoint(holder, "RightGrip", (at * CFrame.new(0, -0.1 * scale, 0.25 * scale * long)).Position)
	)
	armTo(
		character,
		humanoid,
		"Left",
		gripPoint(holder, "LeftGrip", (at * CFrame.new(0, 0.12 * scale, -0.12 * scale * long)).Position)
	)
end

-- A black trash bag carried in the left hand, hanging at the side (bobbing a little as the player
-- walks); the trash picked up goes in it.
local function trashBag(model: Model, root: BasePart, humanoid: Humanoid)
	local scale = 1.3
	local at = root.CFrame * CFrame.new(-1.25, -1.45, -0.15)
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), at, STEEL)
	holder.Transparency = 1
	local bag = heldMesh(model, "TrashBag", scale, at)
	if not bag then
		bag = part(model, "Bag", Vector3.new(1.1, 1.5, 1), at, Color3.fromRGB(26, 26, 28))
		bag.Material = Enum.Material.Plastic
	end
	bag.Name = "Bag"
	weldAll(model, holder, root, true)
	local character = humanoid.Parent :: Model
	armTo(
		character,
		humanoid,
		"Left",
		gripPoint(holder, "LeftGrip", (at * CFrame.new(0, 1.261 * scale / 2, 0)).Position)
	)
end

-- The Pro Litter Picker: the hoop bag hanging open from the left hand, and the grabber in the right,
-- reaching down and forward to the ground. False if its meshes won't load (the plain bag is carried
-- instead).
-- Both are fixed to the hands themselves, their handles through the fists, so they stay in the hands
-- on every body, standing and walking; the arms are then posed so the grabber's jaws meet the ground
-- and the bag hangs level, clear of the leg.
local HOOP_SCALE = 1.25 -- (on a body whose middle is 3 studs up; bigger on a taller one, as below)
local HOOP_SIZE = Vector3.new(1.25, 1.4651, 0.9036) -- the bag at scale 1, its handle along X
local HOOP_HANDLE = 0.47 -- the handle's bar, this much of its height above its middle
local HOOP_CLEAR = 0.35 -- the bag's underside at least this far off the ground
local PICKER_SCALE = 1.45
-- On the mesh at scale 1: the middle of its handle, which leans back from straight down, and from
-- there to the jaws (forward, up).
local PICKER_HANDLE = Vector3.new(0, -0.07, 1.02)
local PICKER_RAKE = math.rad(-19)
local PICKER_REACH = Vector2.new(2.1, 0.15)
local PICKER_CLEAR = 0.2 -- the jaws' middle this far off the ground (so their underside just clears it)

-- One arm as this body has it: its shoulder (from the root) and its length to the fist.
local function armOf(character: Model, root: BasePart, side: string): (Vector3, number)
	local function joint(limb: string, name: string): Attachment?
		local p = character:FindFirstChild(limb)
		local a = p and p:FindFirstChild(name)
		return if a and a:IsA("Attachment") then a else nil
	end
	local shoulder = joint(`{side}UpperArm`, `{side}ShoulderRigAttachment`)
	local elbowA = joint(`{side}UpperArm`, `{side}ElbowRigAttachment`)
	local elbowB = joint(`{side}LowerArm`, `{side}ElbowRigAttachment`)
	local wristA = joint(`{side}LowerArm`, `{side}WristRigAttachment`)
	local wristB = joint(`{side}Hand`, `{side}WristRigAttachment`)
	if not (shoulder and elbowA and elbowB and wristA and wristB) then
		return Vector3.new(if side == "Left" then -1 else 1, 0.75, 0), 1.6
	end
	return root.CFrame:PointToObjectSpace(shoulder.WorldPosition),
		(shoulder.Position - elbowA.Position).Magnitude
			+ (elbowB.Position - wristA.Position).Magnitude
			+ wristB.Position.Magnitude
end

-- A shoulder joint with the body standing at rest (root space), from its joints: a player who comes
-- running or jumping into the work has it somewhere else for a moment. nil for an R6 body.
local function restShoulder(character: Model, side: string): Vector3?
	local function joint(limb: string, name: string): CFrame?
		local p = character:FindFirstChild(limb)
		local a = p and p:FindFirstChild(name)
		return if a and a:IsA("Attachment") then a.CFrame else nil
	end
	local hips, hipsOn =
		joint("HumanoidRootPart", "RootRigAttachment"), joint("LowerTorso", "RootRigAttachment")
	local waist, waistOn =
		joint("LowerTorso", "WaistRigAttachment"), joint("UpperTorso", "WaistRigAttachment")
	local shoulder = joint("UpperTorso", `{side}ShoulderRigAttachment`)
	if not (hips and hipsOn and waist and waistOn and shoulder) then
		return nil
	end
	return (hips * hipsOn:Inverse() * waist * waistOn:Inverse() * shoulder).Position
end

-- A hand (R6: the end of the arm), and where its palm is on it.
local function handOf(character: Model, side: string): (BasePart?, Vector3)
	local hand = character:FindFirstChild(`{side}Hand`) or character:FindFirstChild(`{side} Arm`)
	if not (hand and hand:IsA("BasePart")) then
		return nil, Vector3.zero
	end
	local grip = hand:FindFirstChild(`{side}GripAttachment`)
	return hand,
		if grip and grip:IsA("Attachment") then grip.Position else Vector3.new(0, -hand.Size.Y / 2, 0)
end

local function litterPicker(model: Model, root: BasePart, humanoid: Humanoid): boolean
	local character = humanoid.Parent :: Model
	local hand, palm = handOf(character, "Right")
	local left, leftPalm = handOf(character, "Left")
	if not (hand and left) then
		return false
	end
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local body = math.clamp(feet / 3, 0.75, 1.4)
	local scale = PICKER_SCALE * body

	-- The grabber: its handle along the fist (front to back), its rod on past the knuckles.
	local handle = CFrame.new(PICKER_HANDLE * scale) * CFrame.Angles(PICKER_RAKE, 0, 0)
	local held = Instance.new("Model")
	held.Name = "Grabber"
	local grabber = heldMesh(
		held,
		"LitterPicker",
		scale,
		hand.CFrame * CFrame.new(palm) * CFrame.Angles(-math.pi / 2, 0, 0) * handle:Inverse()
	)

	-- The bag: its handle's bar through the other fist, front to back, the bag hanging below.
	local bagSize = HOOP_SIZE * HOOP_SCALE * body
	local bag = heldMesh(
		model,
		"HoopBag",
		HOOP_SCALE * body,
		left.CFrame
			* CFrame.new(leftPalm - Vector3.new(0, bagSize.Y * HOOP_HANDLE, 0))
			* CFrame.Angles(0, math.rad(90), 0)
	)
	if not bag or not grabber then
		held:Destroy()
		model:ClearAllChildren()
		return false
	end
	bag.Name = "Bag"
	weldAll(held, grabber, hand)
	weldTo(bag, left)
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), root.CFrame, STEEL)
	holder.Transparency = 1
	weldTo(holder, root, "Attach")
	held.Parent = model

	-- The left arm: down at the side, out just enough for the bag to clear the leg, and no lower than
	-- keeps the bag off the ground.
	local shoulder, length = armOf(character, root, "Left")
	local leg = character:FindFirstChild("LeftUpperLeg") or character:FindFirstChild("Left Leg")
	local side = if leg and leg:IsA("BasePart")
		then root.CFrame:PointToObjectSpace(leg.Position).X - leg.Size.X / 2
		else shoulder.X
	local lowest = bagSize.Y * (0.5 + HOOP_HANDLE) + HOOP_CLEAR * body - feet - leftPalm.Y
	local hang = gripPoint(holder, "LeftGrip", root.Position)
	hang.WorldCFrame = root.CFrame
		* CFrame.new(
			math.min(side - bagSize.Z / 2, shoulder.X),
			math.max(shoulder.Y - 0.82 * length, lowest),
			shoulder.Z - 0.12 * length
		)
	armTo(character, humanoid, "Left", hang, true)

	-- The right arm: a little bent, down and forward, turned so the jaws just clear the ground.
	shoulder, length = armOf(character, root, "Right")
	local fist = shoulder + Vector3.new(0.05, -0.73, -0.53) * length
	local reach = PICKER_REACH * scale
	local drop = (feet + fist.Y + palm.Y - PICKER_CLEAR * scale) / reach.Magnitude
	local down = math.asin(math.clamp(drop, 0.3, 0.97)) + math.atan2(reach.Y, reach.X)
	local target = gripPoint(holder, "RightGrip", root.Position)
	-- (the rod runs on 19 degrees above the line of the hand)
	target.WorldCFrame = root.CFrame
		* CFrame.new(fist)
		* CFrame.Angles(math.pi / 2 - down + PICKER_RAKE, 0, 0)
	armTo(character, humanoid, "Right", target, true)
	return true
end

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
	weldAll(model, head, root, true)
	-- Right hand near the top of the handle, left hand lower down it.
	local character = humanoid.Parent :: Model
	armTo(character, humanoid, "Right", gripPoint(head, "RightGrip", grip))
	armTo(character, humanoid, "Left", gripPoint(head, "LeftGrip", grip:Lerp(neck, 0.35)))
end

-- A push broom (floor sweeping): the head flat on the floor in front, the handle leaning back to
-- the hands. A realistic mesh (Config/Props), or a plain broom if it won't load.
-- (Executive Development, 2026-12-23) Both hands on the handle on every body, the right near its
-- top and the left lower, each fist round it (Util/BroomPose): the lean, the broom's size, its head
-- (at most 1.2 nearer than `ahead`, inside the circle the sweeping clears) and the fists' places
-- are worked out from this body's arms, so both hands reach. Before, the hands were sent to fixed
-- places out of their reach and hung in the air above the handle's end.
local function vec(p: Vector3): BroomPose.Vec
	return BroomPose.v(p.X, p.Y, p.Z)
end
local function world(p: BroomPose.Vec): Vector3
	return Vector3.new(p.x, p.y, p.z)
end

-- A long-handled tool standing on the ground in front, in both fists: `draw` builds it at `foot`
-- (the middle of its bottom edge on the ground; the handle runs up its Y axis) for this body's pose.
-- `level`: its strokes run flat along the ground (a roller), not along the tool's own lean.
local function longHandled(
	model: Model,
	root: BasePart,
	humanoid: Humanoid,
	ahead: number,
	level: boolean,
	draw: (pose: BroomPose.Pose, foot: CFrame, body: number) -> ()
)
	local character = humanoid.Parent :: Model
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local body = math.clamp(feet / 3, 0.75, 1.4)
	local function arm(side: string): BroomPose.Arm
		local shoulder, length = armOf(character, root, side)
		local _, palm = handOf(character, side)
		return { shoulder = vec(shoulder), length = length, palm = vec(palm) }
	end
	local chest = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local depth = if chest and chest:IsA("BasePart") then chest.Size.Z else 1
	local pose =
		BroomPose.solve(arm("Right"), arm("Left"), -feet + 0.03, -(depth / 2 + 0.2 * body), ahead, body)
	-- the middle of the bristles' bottom edge, on the floor in front; the handle rises from it
	local foot = root.CFrame * CFrame.new(world(pose.foot)) * CFrame.Angles(pose.lean, 0, 0)
	local at = foot * CFrame.new(0, BroomPose.MESH_Y * pose.scale / 2, 0)
	if level then
		at = root.CFrame.Rotation + at.Position -- (the holder's own z is what a stroke runs along)
	end
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), at, STEEL)
	holder.Transparency = 1
	-- (for the check in Studio: each hand's distance from its shoulder, as a share of the arm)
	model:SetAttribute("Reach", string.format("%.2f %.2f", pose.right.reach, pose.left.reach))
	draw(pose, foot, body)
	weldAll(model, holder, root, true)
	-- Each fist round the handle (its turn too), on the holder, so the strokes move the hands with it.
	for _, side in { "Right", "Left" } do
		local fist = if side == "Right" then pose.right else pose.left
		local target = gripPoint(holder, `{side}Grip`, root.Position)
		target.WorldCFrame = root.CFrame
			* CFrame.fromMatrix(world(fist.at), world(fist.right), world(fist.up), world(fist.back))
		armTo(character, humanoid, side, target, true)
	end
end

local function broom(model: Model, root: BasePart, humanoid: Humanoid, ahead: number)
	longHandled(model, root, humanoid, ahead, false, function(pose, foot)
		local size = BroomPose.MESH_Y * pose.scale
		if heldMesh(model, "Broom", pose.scale, foot * CFrame.new(0, size / 2, 0)) then
			return
		end
		local k = pose.scale / 1.4 -- (the plain broom's parts were sized at scale 1.4)
		part(
			model,
			"Head",
			Vector3.new(2.1, 0.35, 0.45) * k,
			foot * CFrame.new(0, 0.5 * k, 0),
			WOOD,
			Enum.Material.Wood
		)
		part(
			model,
			"Bristles",
			Vector3.new(2, 0.4, 0.4) * k,
			foot * CFrame.new(0, 0.2 * k, 0),
			Color3.fromRGB(30, 30, 30),
			Enum.Material.Fabric
		)
		part(
			model,
			"Handle",
			Vector3.new(0.14 * k, size - 0.6 * k, 0.14 * k),
			foot * CFrame.new(0, 0.6 * k + (size - 0.6 * k) / 2, 0),
			WOOD,
			Enum.Material.Wood
		)
	end)
end

-- (Level 13) A paint roller on a long pole, for paint on the ground: a wound lambswool sleeve full of
-- paint lies flat on the paving, a steel yoke holds it at both ends, and the yoke's grip is screwed onto
-- the pole, up to both fists. Realistic meshes (Config/Props); the pole is a plain round rod. The sleeve
-- is the color being rolled (Config/Jobs: "Roller" the spaces' blue, "WhiteRoller" white). The standard
-- one has a black grip and a wooden pole. An owner of the Pro Paintbrush has the wider one: orange
-- ends and grip, on a metal pole.
local SLEEVES = {
	Roller = { prop = "RollerSleeveBlue", color = Color3.fromRGB(40, 92, 168) },
	WhiteRoller = { prop = "RollerSleeveWhite", color = Color3.fromRGB(240, 240, 235) },
	-- (Level 14) the bike lanes' green: the same wound sleeve, plain green without the white one's picture
	GreenRoller = { prop = "RollerSleeveWhite", color = Color3.fromRGB(70, 140, 92), plain = true },
} :: { [string]: { prop: string, color: Color3, plain: boolean? } }
type Sleeve = typeof(SLEEVES.Roller)
-- What the Paint Sprayer sprays (Level 14): the coat's own color on the ground, and at a fence a pale mist.
local MIST = Color3.fromRGB(238, 234, 224)
local TURNED = CFrame.Angles(0, 0, math.pi) -- (the yoke and grip were made with the sleeve at the top)
local function roller(model: Model, root: BasePart, humanoid: Humanoid, ahead: number, sleeve: Sleeve)
	local pro = building >= 2
	longHandled(model, root, humanoid, ahead, true, function(pose, foot, body)
		local wide = (if pro then 2 else 1.5) * body
		local r = 0.21 * body -- the sleeve's radius: it rests on the ground, on the pole's line
		local middle = foot * CFrame.new(0, r / math.cos(pose.lean), 0)
		-- a round rod from one point to another, both from the sleeve's middle (x across, y up the pole)
		local function rod(
			name: string,
			a: Vector3,
			b: Vector3,
			thick: number,
			tint: Color3,
			material: Enum.Material
		)
			local from, to = middle * a, middle * b
			local p = part(
				model,
				name,
				Vector3.new((to - from).Magnitude, thick, thick),
				CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.rad(90), 0),
				tint,
				material
			)
			p.Shape = Enum.PartType.Cylinder
		end
		local function across(x: number): Vector3
			return Vector3.new(x, 0, 0)
		end
		local function up(y: number): Vector3
			return Vector3.new(0, y, 0)
		end
		-- a mesh `size` big at `cf` from the sleeve's middle; false if it won't load
		local function mesh(prop: string, size: Vector3, cf: CFrame): boolean
			local p = heldMesh(model, prop, 1, middle * cf)
			if p then
				p.Size = size
			end
			return p ~= nil
		end
		local trim = if pro then Hartwell.ORANGE else DARK
		local wound = mesh(sleeve.prop, Vector3.new(wide, 2 * r, 2 * r), CFrame.identity)
		local held = if wound and sleeve.plain then model:FindFirstChild(sleeve.prop) else nil
		if held and held:IsA("MeshPart") then
			held.TextureID = ""
			held.Color = sleeve.color
			held.Material = Enum.Material.Fabric
		end
		if not wound then
			rod("Sleeve", across(-wide / 2), across(wide / 2), 2 * r, sleeve.color, Enum.Material.Fabric)
		end
		if not pro then -- (the sleeves' own ends are the Pro's orange)
			for _, side in { -1, 1 } do
				rod(
					"Cap",
					across(side * (wide / 2 - 0.05 * body)),
					across(side * (wide / 2 + 0.015 * body)),
					1.72 * r,
					DARK,
					Enum.Material.SmoothPlastic
				)
			end
		end
		local yoke = Vector3.new(wide * 1.09, 0.84 * body, 0.125 * body)
		if
			not mesh(
				if pro then "RollerYokePro" else "RollerYoke",
				yoke,
				CFrame.new(0, 0.365 * body, 0) * TURNED
			)
		then
			rod("Frame", up(0), up(0.8 * body), 0.075 * body, STEEL, Enum.Material.Metal)
		end
		local grip = Vector3.new(0.25, 0.93, 0.25) * body
		if
			not mesh(
				if pro then "RollerGripPro" else "RollerGrip",
				grip,
				CFrame.new(0, 1.2 * body, 0) * TURNED
			)
		then
			rod("Grip", up(0.74 * body), up(1.66 * body), 0.21 * body, trim, Enum.Material.SmoothPlastic)
		end
		-- the pole, the collar that holds it in the grip, and the cap on its end
		local top = BroomPose.MESH_Y * pose.scale - r
		rod("Collar", up(1.6 * body), up(1.74 * body), 0.21 * body, DARK, Enum.Material.SmoothPlastic)
		rod(
			"Pole",
			up(1.6 * body),
			up(top),
			0.15 * body,
			if pro then STEEL else WOOD,
			if pro then Enum.Material.Metal else Enum.Material.Wood
		)
		rod("End", up(top - 0.18 * body), up(top + 0.02), 0.18 * body, trim, Enum.Material.SmoothPlastic)
	end)
end

-- (2026-12-24) The Commercial Pressure Washer's surface cleaner: a round floor head pushed along in
-- front, a wand up from its swivel and a handlebar held in both fists (Util/CleanerPose, from this
-- body's own arms). The head and the wand are each on a joint of their own, which every screen moves
-- (CleanerMotion): it lies on the ground, keeps out of walls and rails, and the hands stay on the bar.
local RUBBER = Color3.fromRGB(26, 26, 28)
local BAR = 0.15 -- the tubes' thickness
local function surfaceCleaner(model: Model, root: BasePart, humanoid: Humanoid, ahead: number)
	local character = humanoid.Parent :: Model
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local body = math.clamp(feet / 3, 0.75, 1.4)
	local function arm(side: string): BroomPose.Arm
		local shoulder, length = armOf(character, root, side)
		local _, palm = handOf(character, side)
		return {
			shoulder = vec(restShoulder(character, side) or shoulder),
			length = length,
			palm = vec(palm),
		}
	end
	local chest = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	local depth = if chest and chest:IsA("BasePart") then chest.Size.Z else 1
	local pose = CleanerPose.solve(arm("Right"), arm("Left"), -feet, -(depth / 2 + 0.1 * body), body)
	local bar = root.CFrame * CFrame.new(world(pose.bar))
	model:SetAttribute("Motion", "SurfaceCleaner")
	model:SetAttribute("Ahead", ahead)
	-- (for the check in Studio: each hand's distance from its shoulder, as a share of the arm)
	model:SetAttribute("Reach", string.format("%.2f %.2f", pose.right.reach, pose.left.reach))
	local holder = part(model, "Holder", Vector3.new(0.2, 0.2, 0.2), bar, STEEL)
	holder.Transparency = 1
	weldTo(holder, root, "Attach")

	-- A round tube along the holder's X, `x` from the bar's middle.
	local function tube(
		name: string,
		length: number,
		thick: number,
		x: number,
		color: Color3,
		material: Enum.Material
	)
		local p =
			part(model, name, Vector3.new(length, thick, thick), bar * CFrame.new(x, 0, 0), color, material)
		p.Shape = Enum.PartType.Cylinder
		weldTo(p, holder, "Joint")
		return p
	end
	local wide = pose.right.grip.x
	tube("Bar", 2 * wide + 0.62 * body, BAR, 0, STEEL, Enum.Material.Metal)
	for _, x in { -wide, wide } do
		tube("Grip", 0.56 * body, BAR + 0.07, x, RUBBER, Enum.Material.Rubber)
	end
	-- the valve where the wand meets the bar, in the Commercial blue
	tube("Valve", 0.42, BAR + 0.15, 0, Hartwell.BLUE, Enum.Material.Metal)

	-- The head flat on the ground, and the wand from the bar to its swivel.
	local place = CleanerPose.place(ahead, body, {}, 0)
	local headAt = root.CFrame * CFrame.new(place.x, -feet, place.z)
	local held = Instance.new("Model")
	local head = heldMesh(held, "SurfaceCleaner", 1, headAt)
	if head then
		head.CFrame = headAt * CFrame.new(0, head.Size.Y / 2, 0)
	else
		-- A plain round cover if the mesh won't load.
		head = part(
			held,
			"Cover",
			Vector3.new(2 * CleanerPose.RADIUS, 0.4, 2 * CleanerPose.RADIUS),
			headAt * CFrame.new(0, 0.2, 0),
			Hartwell.BLUE
		)
		local round = Instance.new("SpecialMesh")
		round.MeshType = Enum.MeshType.Sphere
		round.Parent = head
	end
	local cover = head :: BasePart
	cover.Name = "Head"
	cover.Parent = model
	held:Destroy()
	for _, p in cover:GetDescendants() do -- (its plate and add-ons)
		if p:IsA("BasePart") then
			p.Anchored = false
			weldTo(p, cover)
		end
	end
	weldTo(cover, holder, "Joint")
	local top = bar.Position
	local foot = (root.CFrame * CFrame.new(world(CleanerPose.hub(place, -feet, 0)))).Position
	local wand = tube("Wand", (foot - top).Magnitude, BAR - 0.02, 0, STEEL, Enum.Material.Metal)
	wand.CFrame = CFrame.lookAt((top + foot) / 2, foot) * CFrame.Angles(0, math.rad(90), 0)
	local joint = wand:FindFirstChild("Joint") :: Weld
	joint.C0 = holder.CFrame:ToObjectSpace(wand.CFrame)

	-- Spray from under the head's skirt, all round it.
	local r = CleanerPose.RADIUS
	local ring = part(model, "Spray", Vector3.new(2 * r, 0.1, 2 * r), headAt * CFrame.new(0, 0.08, 0), STEEL)
	ring.Transparency = 1
	weldTo(ring, cover)
	local mist = Instance.new("ParticleEmitter")
	mist.Name = "Mist"
	mist.Shape = Enum.ParticleEmitterShape.Cylinder
	mist.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	mist.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	mist.EmissionDirection = Enum.NormalId.Top
	mist.Rate = 60
	mist.Lifetime = NumberRange.new(0.25, 0.5)
	mist.Speed = NumberRange.new(1, 2.5)
	mist.Acceleration = Vector3.new(0, -5, 0)
	mist.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 0.7),
	})
	mist.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	mist.Color = ColorSequence.new(Color3.fromRGB(225, 238, 250))
	mist.Parent = ring
	spraySound(ring, 0.25)
	washerSound(holder)

	for _, side in { "Right", "Left" } do
		local fist = if side == "Right" then pose.right else pose.left
		local target = gripPoint(holder, `{side}Grip`, root.Position)
		target.WorldCFrame = root.CFrame
			* CFrame.fromMatrix(world(fist.at), world(fist.right), world(fist.up), world(fist.back))
		armTo(character, humanoid, side, target, true)
	end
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
		-- The Pro can is bigger all round: lowered so its handle is still in the hand.
		local grown = realCan.Size.Y - 0.657 * canScale
		if grown > 0 then
			realCan.CFrame *= CFrame.new(0, -grown / 2, 0)
		end
		-- The water comes out of the sprinkler head at the end of the spout (-X as generated).
		local tip = (realCan.CFrame * CFrame.new(-0.4875 * realCan.Size.X, 0.289 * realCan.Size.Y, 0)).Position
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
	elseif tool == "Brush" then
		-- A paintbrush (Config/Props, generated bristles up): turned over so the handle is in the fist
		-- and the bristles stick out past the fingers, toward what is being painted.
		local brush = heldMesh(
			model,
			"PaintBrush",
			1.4,
			at * CFrame.new(0, -0.25, -0.05) * CFrame.Angles(math.pi, 0, 0)
		)
		if not brush then
			return
		end
		base = brush
	elseif tool == "Leash" then
		-- The leash's hand loop, hanging from the fist; the leash leaves from its bottom. Standard:
		-- a plain black loop. Pro: a thicker padded black grip with an orange band (DogController
		-- draws the cord to match, from the "Tier" on the equipment).
		local pro = building >= 2
		base = part(
			model,
			"Handle",
			if pro then Vector3.new(0.2, 0.7, 0.36) else Vector3.new(0.12, 0.6, 0.28),
			at * CFrame.new(0, -0.15, 0),
			if pro then Hartwell.BLACK else Color3.fromRGB(52, 54, 58)
		)
		base.Material = Enum.Material.Fabric
		if pro then
			local band = part(
				model,
				"Band",
				Vector3.new(0.22, 0.14, 0.38),
				base.CFrame * CFrame.new(0, -0.12, 0),
				Hartwell.ORANGE,
				Enum.Material.Fabric
			)
			band.CastShadow = false
		end
		local grip = Instance.new("Attachment")
		grip.Name = "LeashGrip"
		grip.Position = Vector3.new(0, -0.3, 0)
		grip.Parent = base
	elseif tool == "Sponge" or tool == "ScrubSponge" or tool == "Cloth" or tool == "DustCloth" then
		-- Realistic meshes (Config/Props), held flat under the hand.
		-- (The dust cloth is the polishing cloth, held low over tabletops; (Level 12) the scrubbing
		-- sponge is the car's sponge, held low over a toilet or a sink.)
		local held = heldMesh(
			model,
			if tool == "DustCloth" then "Cloth" elseif tool == "ScrubSponge" then "Sponge" else tool,
			1.15,
			at * CFrame.new(0, -0.15, -0.15)
		)
		if not held then
			return
		end
		base = held
		if tool == "Sponge" or tool == "ScrubSponge" then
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
		spraySound(nozzle, 0.22)
	end
	-- The hand works at a point in front of the body that each screen moves (ToolMotion); the tool
	-- is turned in the hand to suit that pose.
	local motion = ToolMotion.TOOLS[tool]
	if motion and motion.grip then
		local turn = at * CFrame.Angles(math.rad(motion.grip), 0, 0) * at:Inverse()
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.CFrame = turn * p.CFrame
			end
		end
	end
	weldAll(model, base, hand)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if motion and motion.hand and root and humanoid then
		local target = Instance.new("Attachment")
		target.Name = HAND_TARGET
		target.CFrame = ToolMotion.handAt(motion, 0, 0)
		target.Parent = root
		armTo(character, humanoid, "Right", target, true)
	end
end

-- (Level 14) The Paint Sprayer, in the right hand in place of the brush or the roller: a cordless spray
-- gun with its own paint cup. At a fence it points straight ahead; over the ground it's tipped toward
-- the point `ahead` that's being painted. Its fan of paint (droplets in a soft cone, which stays smooth
-- on a slow phone) and its hiss are off until a screen sees paint go on (WorkController). false if its mesh won't load, so the brush or roller is built instead.
local SPRAYER = {
	SCALE = 1.1,
	GRIP = Vector3.new(0, 0.085, 0.127), -- the middle of its grip, and its muzzle, on the mesh
	MUZZLE = Vector3.new(0, 0.37, -0.462),
}
local function paintSprayer(
	model: Model,
	character: Model,
	root: BasePart,
	humanoid: Humanoid,
	ahead: number,
	sleeve: Sleeve?
): boolean
	local hand = (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	if not hand then
		return false
	end
	local name = if sleeve then "GroundSprayer" else "Sprayer"
	local motion = ToolMotion.TOOLS[name]
	local s = SPRAYER.SCALE
	local gun = heldMesh(
		model,
		"PaintSprayer",
		s,
		hand.CFrame * CFrame.Angles(math.rad(motion.grip or 0), 0, 0) * CFrame.new(-SPRAYER.GRIP * s)
	)
	if not gun then
		return false
	end
	model:SetAttribute("Motion", name)
	-- where the muzzle is at rest and what it's aimed at, from the root; then the same way from the gun
	local rest = ToolMotion.handAt(motion, 0, 0)
		* CFrame.Angles(math.rad(motion.grip or 0), 0, 0)
		* CFrame.new(-SPRAYER.GRIP * s)
	local tip = rest * (SPRAYER.MUZZLE * s)
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local hit = if sleeve then Vector3.new(0, -feet, -ahead) else tip + Vector3.new(0, 0, -1.4)
	local muzzle = part(
		model,
		"Muzzle",
		Vector3.new(0.1, 0.1, 0.1),
		gun.CFrame * rest:ToObjectSpace(CFrame.lookAt(tip, hit)),
		STEEL
	)
	muzzle.Transparency = 1
	local far = (hit - tip).Magnitude
	-- (half white: in the coat's own color it can't be seen against the paint)
	local tint = ColorSequence.new(if sleeve then sleeve.color:Lerp(Color3.new(1, 1, 1), 0.5) else MIST)
	local fan = Instance.new("ParticleEmitter")
	fan.Name = "Fan"
	fan.Enabled = false
	fan.LockedToPart = true -- (or a walking player would leave it behind)
	fan.Rate = 120
	fan.Lifetime = NumberRange.new(0.16, 0.2)
	fan.Speed = NumberRange.new(far / 0.18)
	fan.SpreadAngle = Vector2.new(14, 5)
	fan.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 0.85),
	})
	fan.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(0.75, 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	fan.Color = tint
	fan.EmissionDirection = Enum.NormalId.Front
	fan.Parent = muzzle
	local from, to = Instance.new("Attachment"), Instance.new("Attachment")
	to.Position = Vector3.new(0, 0, -far)
	from.Parent, to.Parent = muzzle, muzzle
	local cone = Instance.new("Beam")
	cone.Name = "Cone"
	cone.Enabled = false
	cone.Attachment0, cone.Attachment1 = from, to
	cone.Width0, cone.Width1 = 0.05, 0.4 * far
	cone.FaceCamera = true
	cone.Segments = 1
	cone.LightInfluence = 1
	cone.LightEmission = 0
	cone.Color = tint
	cone.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.6, 0.7),
		NumberSequenceKeypoint.new(1, 1),
	})
	cone.Parent = muzzle
	if Sounds.Spray ~= "" then
		local hiss = Instance.new("Sound")
		hiss.Name = "Hiss"
		hiss.SoundId = Sounds.Spray
		hiss.Looped = true
		hiss.PlaybackSpeed = 1.6 -- (the hose's water, finer)
		hiss.Volume = 0.14
		hiss.RollOffMode = Enum.RollOffMode.InverseTapered
		hiss.RollOffMinDistance = 5
		hiss.RollOffMaxDistance = 45
		hiss.Parent = muzzle
	end
	weldAll(model, gun, hand)
	local target = Instance.new("Attachment")
	target.Name = HAND_TARGET
	target.CFrame = ToolMotion.handAt(motion, 0, 0)
	target.Parent = root
	armTo(character, humanoid, "Right", target, true)
	return true
end

-- A paint can hanging from the left hand by its wire handle (fence painting, with the brush).
local function paintCan(model: Model, character: Model)
	local hand = (character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")) :: BasePart?
	if not hand then
		return
	end
	local scale = 0.85
	local can = heldMesh(
		model,
		"PaintCan",
		scale,
		hand.CFrame * CFrame.new(0, -hand.Size.Y / 2 - 1.014 * scale / 2 + 0.2, 0)
	)
	if not can then
		return
	end
	can.Name = "Can"
	local weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = can
	weld.C0 = hand.CFrame:ToObjectSpace(can.CFrame)
	weld.Parent = can
end

local function strip(character: Model)
	local old = character:FindFirstChild(NAME)
	if old then
		old:Destroy()
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	for _, holder in { humanoid, character:FindFirstChild("HumanoidRootPart") } do
		for _, child in (holder :: Instance):GetChildren() do
			if child.Name == ARM or child.Name == HAND_TARGET then
				child:Destroy()
			end
		end
	end
end
local function remove(player: Player)
	if player.Character then
		strip(player.Character)
	end
end

-- Puts the dogs on the character (every screen draws them) and sets the walking pace (through
-- MovementService). Slot 1's
-- attributes are "Dog", "DogName", "DogCoat" and "DogSize"; slot 2's "Dog2", "DogName2" and so on.
local function applyDog(player: Player)
	local walking = dogs[player] or {}
	local character = player.Character
	if not character then
		if next(walking) == nil then
			MovementService.setJobSpeed(player, nil)
		end
		return
	end
	for slot = 1, MAX_DOGS do
		local dog = walking[slot]
		local suffix = if slot == 1 then "" else tostring(slot)
		-- Which dog goes last when one arrives and first when it leaves: a screen draws the dog as
		-- soon as it sees which one, so its name, coat, size and nature must already be there (or it
		-- walks as a plain dog with no nature).
		if not dog then
			character:SetAttribute(`Dog{suffix}`, nil)
		end
		character:SetAttribute(`DogName{suffix}`, if dog then dog.name else nil)
		character:SetAttribute(`DogCoat{suffix}`, if dog then dog.coat else nil)
		character:SetAttribute(`DogSize{suffix}`, if dog then dog.size else nil)
		character:SetAttribute(`DogNature{suffix}`, if dog then dog.nature else nil)
		if dog then
			character:SetAttribute(`Dog{suffix}`, dog.breed)
		end
	end
	-- A pro leash (Util/Gear): faster with more dogs, and they stop to sniff less (DogController).
	local count = 0
	for _ in walking do
		count += 1
	end
	local leash = leashes[player]
	local speed = DogWalks.WALK_SPEED
	if leash and count > 0 then
		speed = math.max(speed, leash.speeds[math.min(count, #leash.speeds)] or speed)
	end
	character:SetAttribute("SniffScale", if leash and count > 0 then leash.sniffScale else nil)
	character:SetAttribute("DogsClose", if count > 0 then closeDogs[player] else nil)
	if count == 0 then
		character:SetAttribute("DogPull", nil) -- (a favorite place's sniffing and a dog that pulls: JobService)
		character:SetAttribute("DogsSniff", nil)
	end
	-- The dog walk's pace is a job restriction: Fitness never changes it (MovementService).
	MovementService.setJobSpeed(player, if count > 0 then speed else nil)
end

-- (2026-12-25) Building waits when a tool's mesh hasn't been loaded on this server yet, and the player may
-- walk on meanwhile (or be handed something else): the pieces would be left where they were. So a build
-- that waited is thrown away and made again, now without a wait. `frame` counts the server's frames.
local frame = 0
local MAX_BUILDS = 4 -- (each new one can only wait for a mesh the ones before it didn't need)

-- The tool itself on a body, in this tier's Hartwell look.
type Holding = { tool: Jobs.Tool, ahead: number, order: string?, longer: number? }
local function assemble(
	character: Model,
	root: BasePart,
	humanoid: Humanoid,
	holding: Holding,
	slot: string?,
	tier: number
): Model
	local model = Instance.new("Model")
	model.Name = NAME
	model:SetAttribute("Tool", holding.tool)
	building = tier
	model:SetAttribute("Tier", building)
	if holding.tool == "Mower" then
		mower(model, root, humanoid, holding.ahead)
	elseif holding.tool == "Rake" then
		rake(model, root, humanoid, holding.ahead)
	elseif holding.tool == "Washer" or holding.tool == "Squeegee" then
		windowPole(model, root, humanoid, holding.tool, holding.longer or 0)
	elseif CARRIED[holding.tool] then
		carryOrder(model, root, humanoid, holding.tool, holding.order)
	elseif holding.tool == "Blower" then
		blower(model, root, humanoid)
	elseif holding.tool == "Broom" then
		broom(model, root, humanoid, holding.ahead)
	elseif SLEEVES[holding.tool] then
		local sleeve = SLEEVES[holding.tool]
		if building < 3 or not paintSprayer(model, character, root, humanoid, holding.ahead, sleeve) then
			roller(model, root, humanoid, holding.ahead, sleeve)
		end
	elseif holding.tool == "Brush" then
		if building < 3 or not paintSprayer(model, character, root, humanoid, holding.ahead) then
			inHand(model, character, holding.tool)
			paintCan(model, character) -- (after the brush is welded: the can goes in the other hand)
		end
	elseif holding.tool == "Vacuum" then
		vacuum(model, root, humanoid, holding.ahead)
	elseif holding.tool == "PressureWasher" then
		local up = holding.longer or 0
		if building >= 3 and up == 0 then
			surfaceCleaner(model, root, humanoid, holding.ahead)
		else
			-- (Level 17) the Commercial machine's round head is for the ground: a truck gets the Pro's lance
			building = math.min(building, 2)
			model:SetAttribute("Tier", building)
			pressureWasher(model, root, humanoid, holding.ahead, up)
		end
	elseif holding.tool == "TrashBag" then
		if building < 2 or not litterPicker(model, root, humanoid) then
			trashBag(model, root, humanoid)
		end
	elseif holding.tool ~= "Hands" then -- (Level 11) event setup: nothing held
		inHand(model, character, holding.tool)
	end
	if slot == "GardenHands" and building >= 2 then
		gloves(model, character) -- the Pro Gardening Kit's gloves, on both hands
	end
	building = 1
	return model
end

local function build(player: Player, builds: number?)
	remove(player)
	local holding = current[player]
	local started = frame
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not holding or not character or not root or not humanoid then
		return
	end
	-- The look: the tier of the item in this tool's slot (Standard if none).
	local slot = Hartwell.TOOL_SLOT[holding.tool]
	local tiers = gearTiers[player] or {}
	local model =
		assemble(character, root, humanoid, holding :: any, slot, if slot then tiers[slot] or 1 else 1)
	local made = builds or 1
	if frame ~= started and made < MAX_BUILDS then
		model:Destroy()
		build(player, made + 1)
		return
	end
	model.Parent = character
	applyDog(player)
end

-- Hands the player a tool (`ahead`: how far in front of them it works, for the mower and rake;
-- `order`: for a carried package, the Config/Groceries.ORDERS id whose package it is).
-- (Level 15) `longer`: how much longer than usual a window pole is. (Level 17) Or how far off the ground a
-- pressure washer's jet goes, at a truck's side.
function EquipmentService.give(
	player: Player,
	tool: Jobs.Tool,
	ahead: number,
	order: string?,
	longer: number?
)
	current[player] = { tool = tool, ahead = ahead, order = order, longer = longer }
	build(player)
end

-- (Config/Helper) The same tools on a body that isn't a player's: the helper's, in the Standard look. Its root is
-- anchored, so nothing moves while a mesh loads (this waits for it: one tool at a time). nil takes it away.
function EquipmentService.equip(character: Model, tool: Jobs.Tool?, ahead: number, longer: number?)
	strip(character)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not tool or not root or not humanoid then
		return
	end
	local holding = { tool = tool, ahead = ahead, longer = longer }
	local model = assemble(character, root, humanoid, holding, Hartwell.TOOL_SLOT[tool], 1)
	model.Parent = character
end

-- The player is walking this dog (until the equipment is taken away). `close`: narrow sidewalks, so the
-- dogs of this walk keep closer together (DogController).
function EquipmentService.walkDog(player: Player, dog: Dog, close: boolean?)
	dogs[player] = if dog then { [1] = dog } else nil
	closeDogs[player] = if dog and close then true else nil
	applyDog(player)
end

-- A group walk: one more dog on the leash, in this slot (2 to 4).
function EquipmentService.addDog(player: Player, slot: number, dog: Dog)
	if not dog or slot < 1 or slot > MAX_DOGS then
		return
	end
	dogs[player] = dogs[player] or {}
	(dogs[player] :: { [number]: NPCs.Dog })[slot] = dog
	applyDog(player)
end

-- A group walk: the dog in this slot is home (it fades away at its door).
function EquipmentService.dropDog(player: Player, slot: number)
	local walking = dogs[player]
	if walking and walking[slot] then
		walking[slot] = nil
		applyDog(player)
	end
end

-- Takes the equipment away (the job ended).
-- This job's walks use a pro leash: walking speed for 1, 2, 3, 4 dogs, and the sniff scale. Lasts
-- until the equipment is taken away (the job ends).
function EquipmentService.setLeash(player: Player, speeds: { number }, sniffScale: number?)
	leashes[player] = { speeds = table.clone(speeds), sniffScale = sniffScale }
	if dogs[player] then
		applyDog(player)
	end
end

-- The items this job uses (slot -> item, InventoryService.equippedFor): each tool is built in its
-- item's Hartwell look. Lasts until the equipment is taken away (the job ends).
function EquipmentService.setGear(player: Player, items: { [string]: { tier: number } })
	local tiers = {}
	for slot, item in items do
		tiers[slot] = item.tier
	end
	gearTiers[player] = tiers
	if current[player] then
		build(player)
	end
end

-- The tier of the item in this slot on the player's job (1, Standard, if none).
function EquipmentService.tierFor(player: Player, slot: string): number
	local tiers = gearTiers[player]
	return tiers and tiers[slot] or 1
end

function EquipmentService.take(player: Player)
	current[player] = nil
	leashes[player] = nil
	gearTiers[player] = nil
	remove(player)
	closeDogs[player] = nil
	if dogs[player] then
		dogs[player] = nil
		applyDog(player)
	end
	MovementService.setJobSpeed(player, nil) -- whatever the job was, its restriction is over
end

function EquipmentService.Start()
	RunService.Heartbeat:Connect(function()
		frame += 1
	end)
	local function watch(player: Player)
		player.CharacterAppearanceLoaded:Connect(function()
			if current[player] then
				build(player)
			end
		end)
	end
	-- Load the tool meshes now, so handing one over later doesn't wait on the download.
	task.spawn(function()
		for _, name in
			{
				"Nozzle",
				"Sponge",
				"Cloth",
				"Blower",
				"Vacuum",
				"Broom",
				"TrashBag",
				"PaintBrush",
				"PaintCan",
				"WasherGun",
				"WasherMachine",
				"WasherTrolley",
				"SurfaceCleaner",
				"LitterPicker",
				"HoopBag",
				"Mower",
				"Rake",
				"Trowel",
				"WateringCan",
				"Washer",
				"Squeegee",
				-- (Level 13)
				"RollerSleeveBlue",
				"RollerSleeveWhite",
				"RollerYoke",
				"RollerYokePro",
				"RollerGrip",
				"RollerGripPro",
				"SqueegeeWide",
				"WasherWide",
				"WashPad",
				"DryingTowel",
				"WideNozzle",
				-- (Level 14)
				"PaintSprayer",
			}
		do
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
		dogs[player] = nil
		closeDogs[player] = nil
		leashes[player] = nil
		gearTiers[player] = nil
	end)
end

return EquipmentService
