-- The work at every job site: tall grass, weeds, leaves, flowers, mud. Everyone sees it (the
-- server sends each job's work to all players), and each player's equipment comes from the server
-- (EquipmentService).
--   * Lawn mowing: a tuft of tall grass (a small textured mesh, Config/Props "GrassTuft") on every
--     mowing spot. Tufts are wider than a spot, so neighbors overlap into one continuous lawn. The
--     mower shrinks each tuft it passes into the ground, with a puff of clippings, and the short
--     terrain grass underneath shows through. The ground itself is never changed.
--   * Gardening, in four steps: pull the weeds, rake the leaves, plant flowers in the holes, then
--     water the flowers so they perk up.
--   * Car wash, in three steps on the car in the driveway: scrub the mud off with a sponge (it
--     turns to soap suds), rinse the suds off with the hose, then polish the wet paint dry.
--   * Dog walking: the stops are only points to reach, in order (the guide shows the next one);
--     nothing is put on the ground. The dog is DogController's.
--   * Window cleaning, in two steps on the building's ground-floor panes: wash the grime off with
--     the strip washer (it turns to a soapy film), then squeegee the film off. The pole tools work
--     a few patches a second, top to bottom, through whatever glass they reach (the step's pace).
--   * Leaf blowing: fallen leaves lie scattered over the lawn (or the sidewalk, the park path).
--     The blower works through the nearest leaves in front of it a few at a time; each patch
--     tumbles along the ground into the nearest pile, which grows. When the job is done the piles
--     go (the server leaves paper lawn bags there).
--   * Finished work stays done (Milestone 3): flowers stay planted, the lawn stays mowed, the car
--     stays clean, until the next job of that type at that site starts.
-- Only the current step's spots can be cleared. The client clears spots right away so it feels
-- instant, then tells the server which ones (JobAction). The server checks each one; any it
-- refuses come back and are put back.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Groceries = require(ReplicatedStorage.Shared.Config.Groceries)
local Floors = require(ReplicatedStorage.Shared.Config.Floors)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Leaves = require(ReplicatedStorage.Shared.Config.Leaves)
local Images = require(ReplicatedStorage.Shared.Config.Props).Images
local FenceColors = require(ReplicatedStorage.Shared.Config.Fences)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Windows = require(ReplicatedStorage.Shared.Config.Windows)
local Net = require(ReplicatedStorage.Shared.Net)
local BoxPlaces = require(ReplicatedStorage.Shared.Util.BoxPlaces)
local FarFlowers = require(ReplicatedStorage.Shared.Util.FarFlowers)
local Grid = require(ReplicatedStorage.Shared.Util.Grid)
local Steps = require(ReplicatedStorage.Shared.Util.Steps)
local Gear = require(ReplicatedStorage.Shared.Util.Gear)

local player = Players.LocalPlayer

local WorkController = {}

local SEND_EVERY = 0.15 -- seconds between JobAction messages
local MAX_PER_MESSAGE = 40 -- matches the server's limit
local TUFT_SPREAD = { 1.3, 1.55 } -- a tuft is this many spots wide (random), so tufts overlap
local TUFT_HEIGHT = { 1.0, 1.35 } -- studs
local EDGE_SPREAD = { 0.85, 0.95 } -- tufts on the edge of a lawn stay inside it, off walks and driveways
local CUT_SECONDS = 0.18 -- how long a tuft takes to shrink away under the mower
local WEED = Color3.fromRGB(70, 110, 40)
local WEED_GONE = 0.15 -- seconds for a pulled weed to go
local OLD_GONE = 0.25 -- and for an earlier job's flowers, as the next job in the bed begins
local LEAF_COLORS = {
	Color3.fromRGB(214, 120, 40),
	Color3.fromRGB(184, 70, 42),
	Color3.fromRGB(226, 176, 60),
	Color3.fromRGB(150, 96, 50),
}
local HOLE = Color3.fromRGB(52, 36, 24)
local DUG_SOIL = Color3.fromRGB(104, 74, 50)
local POT = Color3.fromRGB(204, 112, 70) -- clay flower pot
local WET_SOIL = Color3.fromRGB(58, 40, 28)
local DRY_SOIL = Color3.fromRGB(176, 146, 108) -- (Level 13) dry soil in a bed that's planted already
local STEM = Color3.fromRGB(72, 140, 58)
local FLOWER_MIDDLE = Color3.fromRGB(248, 204, 64)
local PETALS = {
	Color3.fromRGB(240, 96, 140),
	Color3.fromRGB(250, 250, 250),
	Color3.fromRGB(150, 100, 220),
	Color3.fromRGB(240, 70, 60),
	Color3.fromRGB(250, 150, 50),
}
local WILTED = Color3.fromRGB(130, 116, 78) -- a thirsty flower fades toward this
local WILT_TILT = 1.0 -- how far a thirsty flower droops (radians)
local FLOWER_SIZE = 1.9 -- planted flowers grow to this scale: about 2 studs across, so a finished bed is full

-- Kinds of spot that are on the site from the start (the mess). The others appear when their
-- step starts: the holes to plant in.
local SHOWN_FROM_START = {
	Grass = true,
	Weed = true,
	Leaves = true,
	Mud = true,
	Scrub = true,
	Grime = true,
	Blow = true,
	Trash = true,
	Wipe = true,
	Dust = true,
	Paint = true,
	Stain = true,
	Setup = true, -- (Level 11) the whole event layout's marks, chairs and tables alike
}

-- A finished flower: where it stands, its turn to go far away, and how faded it is (Util/FarFlowers).
type Bloom = { plant: BasePart, at: Vector3, turn: number, faded: number }

-- A tree's canopy, seen from above: an oval round its middle, and its top.
type Canopy = { x: number, z: number, rx: number, rz: number, top: number }

-- A plant of the map's in a bed that's watered: its own size and place, and which change to it is the latest.
type Dry = { plant: BasePart, size: Vector3, at: CFrame, go: number }

type Work = {
	owner: number, -- user id of the player doing the job
	callId: string,
	siteId: string?, -- the job site (a finished garden is kept by it)
	jobId: string,
	def: Jobs.JobDef,
	tools: { Gear.StepTool }, -- each step's reach, ahead and pace with the player's tools (Util/Gear)
	spots: { Vector3 }, -- on the ground (y = ground height), or on the car's paint
	normals: { Vector3 }, -- which way the surface faces at each spot
	ranges: { Steps.Range }, -- which spots belong to each step
	stepOf: { number },
	counts: { number }, -- spots cleared in each step
	step: number, -- the step being worked on (one past the last when all are done)
	built: { [number]: boolean }, -- steps whose spots have been put in the world
	cleared: { [number]: boolean },
	visuals: { [number]: Instance },
	folder: Folder,
	queue: { number },
	edge: { [number]: boolean }?, -- spots on the edge of their site (fewer than four neighbors)
	canopies: { Canopy }?, -- the trees over a mowing site (found once, with its first tufts)
	paceBudget: number, -- paced tools: spots the tool may clear now (it builds up at the step's pace)
	-- Leaf blowing: where the leaves are blown to, and the piles growing there (not kept work's).
	piles: { Vector3 }?,
	pileModels: { [number]: Model },
	pileSize: { [number]: number },
	loading: boolean?, -- putting in what was already cleared (a player joining): no animation
	bagged: boolean?, -- the leaf job is done: no more piles (the server leaves bags)
	-- Fence painting: the picket or post each spot paints (spot i, boards[i]).
	boards: { [number]: Instance }?,
	-- (Milestone 7A) A delivery route's counter stops (spot index): picked up there, nothing left.
	pickups: { [number]: boolean }?,
	back: Vector3?, -- the way to the back of a marked bed, when the server says (a house at an angle)
	lastStroke: number?, -- when the last stroke sound played (squeegee, brush)
	keptAt: number?, -- when it became finished work (os.clock)
	blooms: { Bloom }?, -- finished work's flowers, once they've stopped growing (farFlowers)
	bedMiddle: Vector3?, -- the middle of them, and how far they reach from it
	bedReach: number?,
	bedShown: number?, -- 1: all are drawn; 0: none is; nil: somewhere between
	-- Litter: the step being picked up, since when, and how much of it was picked up already (canPick).
	picking: { step: number, at: number, from: number }?,
	dry: { [number]: { Dry } }, -- (2026-12-31) the bed's own plants round each spot to water (droop)
	soaked: { [number]: boolean }, -- the watered steps whose soil is the bed's own again (soakIn)
}

local works: { [number]: Work } = {} -- every job being worked on, by the worker's user id
-- Finished work, by site id: it stays done (flowers planted, lawn mowed, car clean) until the next
-- job of that type there starts.
local kept: { [string]: Work } = {}
local random = Random.new()

local function rootPart(): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function part(
	parent: Instance,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- A flat disc lying on the ground.
local function disc(
	parent: Instance,
	diameter: number,
	at: Vector3,
	color: Color3,
	material: Enum.Material
): Part
	local d = part(
		parent,
		Vector3.new(0.06, diameter, diameter),
		CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2),
		color,
		material
	)
	d.Shape = Enum.PartType.Cylinder
	return d
end

-- Runs onStep(0..1) over `seconds`.
local function animate(seconds: number, style: Enum.EasingStyle, onStep: (number) -> ())
	local value = Instance.new("NumberValue")
	value.Changed:Connect(onStep)
	local tween =
		TweenService:Create(value, TweenInfo.new(seconds, style, Enum.EasingDirection.Out), { Value = 1 })
	tween.Completed:Connect(function()
		value:Destroy()
	end)
	tween:Play()
end

-- Height of the walkable ground under (x, z): terrain or solid parts, not hidden lawn parts.
local function groundAt(position: Vector3, ignore: { Instance }): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(position + Vector3.new(0, 4, 0), Vector3.new(0, -10, 0), params)
	return if hit then hit.Position.Y else position.Y
end

-- Equipment ---------------------------------------------------------------------------------------
-- The server puts the tools on the characters (EquipmentService) so everyone sees them. Here we
-- fire their particles as the work happens (for anyone's tools), and make the engine of this
-- player's own mower work harder while they walk.

local function equipmentPart(owner: number, name: string): BasePart?
	local who = Players:GetPlayerByUserId(owner)
	local character = who and who.Character
	local equipment = character and character:FindFirstChild("JobEquipment")
	return equipment and equipment:FindFirstChild(name) :: BasePart?
end

local function emit(owner: number, partName: string, emitterName: string, count: number)
	local holder = equipmentPart(owner, partName)
	local emitter = holder and holder:FindFirstChild(emitterName) :: ParticleEmitter?
	if emitter then
		emitter:Emit(count)
	end
end

-- (Level 14) The Paint Sprayer's fan of paint and its hiss, on while paint goes on and off a moment after
-- the last of it. false if this player isn't holding one (a brush or a roller makes its own sound).
local SPRAY_TAIL = 0.35
local sprayedAt: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local function sprayPaint(owner: number): boolean
	local muzzle = equipmentPart(owner, "Muzzle")
	local fan = muzzle and muzzle:FindFirstChild("Fan") :: ParticleEmitter?
	if not muzzle or not fan then
		return false
	end
	local function set(on: boolean)
		fan.Enabled = on
		local cone = muzzle:FindFirstChild("Cone")
		if cone and cone:IsA("Beam") then
			cone.Enabled = on
		end
		local hiss = muzzle:FindFirstChild("Hiss")
		if hiss and hiss:IsA("Sound") then
			hiss.Playing = on
		end
	end
	local now = os.clock()
	sprayedAt[muzzle] = now
	if not fan.Enabled then
		set(true)
	end
	task.delay(SPRAY_TAIL, function()
		if sprayedAt[muzzle] == now then
			set(false)
		end
	end)
	return true
end

-- Spot visuals ------------------------------------------------------------------------------------

local function kindOf(w: Work, index: number): Jobs.Kind
	return w.def.steps[w.stepOf[index]].kind
end

-- Realistic meshes ------------------------------------------------------------------------------
-- The garden and car-wash pieces are AI-generated meshes (Config/Props), which the server puts in
-- ReplicatedStorage.PropMeshes. If one hasn't loaded, the older block-built look is used instead.

local function meshTemplate(name: string): BasePart?
	local shared = ReplicatedStorage:FindFirstChild("PropMeshes")
	local model = shared and shared:FindFirstChild(name)
	return model and model:FindFirstChildWhichIsA("BasePart")
end

-- A copy of a prop mesh `width` studs across, standing with its bottom at `at` (turned as the
-- prop is turned, then by `at`).
local function meshAt(parent: Instance, name: string, width: number, at: CFrame): BasePart?
	local template = meshTemplate(name)
	if not template then
		return nil
	end
	local turn = template.CFrame.Rotation
	local function across(size: Vector3, axis: Vector3): number
		local r, u, b = turn.RightVector, turn.UpVector, turn.LookVector
		return math.abs(r:Dot(axis)) * size.X
			+ math.abs(u:Dot(axis)) * size.Y
			+ math.abs(b:Dot(axis)) * size.Z
	end
	local size = template.Size
		* (width / math.max(across(template.Size, Vector3.xAxis), across(template.Size, Vector3.zAxis)))
	local copy = template:Clone()
	copy.Anchored = true
	copy.CanCollide = false
	copy.CanQuery = false
	copy.CanTouch = false
	copy.Size = size
	copy.CFrame = at * CFrame.new(0, across(size, Vector3.yAxis) / 2, 0) * turn
	copy.Parent = parent
	return copy
end

local function makeWeed(w: Work, spot: Vector3): Model
	local weed = Instance.new("Model")
	local base = CFrame.new(spot) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local real = meshAt(weed, "Weed", random:NextNumber(1.1, 1.5), base)
	if real then
		weed.PrimaryPart = real
		weed.Parent = w.folder
		return weed
	end
	local heart =
		part(weed, Vector3.new(0.6, 0.6, 0.6), base * CFrame.new(0, 0.2, 0), WEED, Enum.Material.Grass)
	heart.Shape = Enum.PartType.Ball
	for leaf = 1, 4 do
		local angle = leaf * math.pi / 2 + random:NextNumber(-0.3, 0.3)
		local tilt = random:NextNumber(0.35, 0.6)
		part(
			weed,
			Vector3.new(0.35, 1.3, 0.12),
			base * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.55, 0.3) * CFrame.Angles(tilt, 0, 0),
			WEED:Lerp(Color3.fromRGB(120, 150, 60), random:NextNumber(0, 0.5)),
			Enum.Material.Grass
		)
	end
	weed.PrimaryPart = heart
	weed.Parent = w.folder
	return weed
end

local function makeLeaves(w: Work, spot: Vector3): Model
	local pile = Instance.new("Model")
	for n = 1, 9 do
		local angle = random:NextNumber(0, math.pi * 2)
		local r = random:NextNumber(0, 0.8)
		local at = spot + Vector3.new(math.cos(angle) * r, 0.04 + n * 0.03, math.sin(angle) * r)
		local lying = CFrame.new(at)
			* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
			* CFrame.Angles(random:NextNumber(-0.25, 0.25), 0, random:NextNumber(-0.25, 0.25))
		local kind = if random:NextNumber() < 0.6 then "MapleLeaf" else "OakLeaf"
		if meshAt(pile, kind, random:NextNumber(0.5, 0.75), lying - Vector3.new(0, 0.03, 0)) then
			continue
		end
		part(
			pile,
			Vector3.new(0.55, 0.05, 0.38),
			CFrame.new(at)
				* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
				* CFrame.Angles(random:NextNumber(-0.3, 0.3), 0, random:NextNumber(-0.3, 0.3)),
			LEAF_COLORS[random:NextInteger(1, #LEAF_COLORS)]
		)
	end
	pile.Parent = w.folder
	return pile
end

-- Fallen leaves for the blower: a few lying flat and loose over a patch a little wider than a
-- spot, so neighbouring patches run together into one natural scatter.
local function makeFallen(w: Work, spot: Vector3): Model
	local patch = Instance.new("Model")
	for _ = 1, 6 do
		local angle = random:NextNumber(0, math.pi * 2)
		local r = random:NextNumber(0, 1.2)
		local at = spot + Vector3.new(math.cos(angle) * r, 0.03, math.sin(angle) * r)
		local lying = CFrame.new(at)
			* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
			* CFrame.Angles(random:NextNumber(-0.15, 0.15), 0, random:NextNumber(-0.15, 0.15))
		local kind = if random:NextNumber() < 0.65 then "MapleLeaf" else "OakLeaf"
		if not meshAt(patch, kind, random:NextNumber(0.5, 0.75), lying - Vector3.new(0, 0.03, 0)) then
			part(
				patch,
				Vector3.new(0.55, 0.05, 0.38),
				lying,
				LEAF_COLORS[random:NextInteger(1, #LEAF_COLORS)]
			)
		end
	end
	patch.Parent = w.folder
	return patch
end

-- How big a leaf pile is (studs across the middle, and high) with this many patches blown in.
local function pileShape(count: number): (number, number)
	return 0.9 + 0.17 * math.sqrt(count), 0.25 + 0.06 * math.sqrt(count)
end

-- Where one more leaf lands on pile `p`: somewhere on its mound.
local function onPile(w: Work, p: number): CFrame
	local pile = (w.piles :: { Vector3 })[p]
	local radius, height = pileShape(w.pileSize[p] or 0)
	local angle = random:NextNumber(0, math.pi * 2)
	local d = math.sqrt(random:NextNumber()) * radius
	local y = height * (1 - (d / radius) ^ 2)
	return CFrame.new(pile + Vector3.new(math.cos(angle) * d, y, math.sin(angle) * d))
		* CFrame.Angles(
			random:NextNumber(-0.6, 0.6),
			random:NextNumber(0, math.pi * 2),
			random:NextNumber(-0.6, 0.6)
		)
end

-- A patch of leaves blown in: pile `p` gets a little bigger (a couple more leaves on top).
local function growPile(w: Work, p: number)
	local model = w.pileModels[p]
	if not model then
		model = Instance.new("Model")
		model.Name = "LeafPile"
		model.Parent = w.folder
		w.pileModels[p] = model
	end
	w.pileSize[p] = (w.pileSize[p] or 0) + 1
	for _ = 1, 2 do
		local kind = if random:NextNumber() < 0.65 then "MapleLeaf" else "OakLeaf"
		if not meshAt(model, kind, random:NextNumber(0.5, 0.75), onPile(w, p)) then
			part(
				model,
				Vector3.new(0.55, 0.05, 0.38),
				onPile(w, p),
				LEAF_COLORS[random:NextInteger(1, #LEAF_COLORS)]
			)
		end
	end
end

-- The blower hit these leaves: they tumble along the ground into the nearest pile, which grows
-- as they get there. Kept work (a finished job) has no piles: the leaves just go.
local function blowToPile(w: Work, index: number, visual: Instance?, instant: boolean)
	local piles = w.piles
	if not piles or #piles == 0 or w.owner == 0 then
		if visual then
			visual:Destroy()
		end
		return
	end
	local spot = w.spots[index]
	local flat = {}
	for i, pile in piles do
		flat[i] = { pile.X, pile.Z }
	end
	local p = Leaves.nearestPile(flat, spot.X, spot.Z)
	if instant or not visual then
		if visual then
			visual:Destroy()
		end
		growPile(w, p)
		return
	end
	local longest = 0
	for _, leaf in visual:GetChildren() do
		if leaf:IsA("BasePart") then
			local goal = onPile(w, p)
			local distance = (goal.Position - leaf.Position).Magnitude
			local seconds = math.clamp(distance / random:NextNumber(16, 24), 0.3, 1.6)
			longest = math.max(longest, seconds)
			-- A quick hop up as the air catches it, then along the ground, tumbling.
			local hop = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(leaf, hop, {
				CFrame = leaf.CFrame + Vector3.new(0, random:NextNumber(0.3, 0.8), 0) + (
					goal.Position - leaf.Position
				).Unit * 0.6,
			}):Play()
			task.delay(0.12, function()
				if leaf.Parent then
					TweenService
						:Create(
							leaf,
							TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
							{
								CFrame = goal
									* CFrame.Angles(random:NextNumber(-3, 3), 0, random:NextNumber(-3, 3)),
							}
						)
						:Play()
				end
			end)
		end
	end
	task.delay(longest + 0.15, function()
		visual:Destroy()
		if w.folder.Parent and not w.bagged then
			growPile(w, p)
		end
	end)
end

-- A dug hole with a flower in a clay pot waiting beside it: plant it here. (The pot makes the
-- spot easy to see; a hole alone is dark on dark soil.)
local function makeHole(w: Work, spot: Vector3): Model
	local hole = Instance.new("Model")
	disc(hole, 1.1, spot + Vector3.new(0, 0.04, 0), HOLE, Enum.Material.Ground)
	local side = CFrame.new(spot)
		* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
		* CFrame.new(0.75, 0, 0) -- close, so it stays on the bed with the holes 2 studs apart
	if meshAt(hole, "Seedling", 0.62, side) then
		hole.Parent = w.folder
		return hole
	end
	local pot = part(
		hole,
		Vector3.new(0.6, 0.6, 0.6),
		side * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2),
		POT
	)
	pot.Shape = Enum.PartType.Cylinder
	pot.Material = Enum.Material.Slate
	disc(
		hole,
		0.66,
		(side * CFrame.new(0, 0.62, 0)).Position,
		POT:Lerp(Color3.new(0, 0, 0), 0.2),
		Enum.Material.Slate
	)
	local sprout =
		part(hole, Vector3.new(0.5, 0.5, 0.5), side * CFrame.new(0, 0.8, 0), STEM, Enum.Material.Grass)
	sprout.Shape = Enum.PartType.Ball
	hole.Parent = w.folder
	return hole
end

-- Planted like a cottage border (the house beds' reference): tall spikes along the back of the bed,
-- by the house, and low mounded and spilling flowers along the front.
local TALL_FLOWERS = { "Salvia", "Phlox", "Salvia", "Petunia", "Phlox" }
local LOW_FLOWERS = { "Petunia", "Alyssum", "Pansy", "Catmint", "Marigold", "Alyssum", "Pansy" }

-- (2026-12-24, found by Residential: in 2 Plays of 3 every planted bed had the old block flowers) The
-- beds in flower are drawn as the player joins, and on a new server the realistic plants come a few
-- seconds later. So the drawing waits for them, up to 15 seconds. A flower drawn before its plant is
-- here anyway changes to it as soon as it comes (correctEarly).
local PLANTS_WAIT = 15

local function waitForPlants()
	local giveUp = os.clock() + PLANTS_WAIT
	for _, kinds in { TALL_FLOWERS, LOW_FLOWERS } do
		for _, name in kinds do
			while not meshTemplate(name) and os.clock() < giveUp do
				task.wait(0.1)
			end
		end
	end
end

-- (2026-12-24) The Pro Litter Picker's longer arm: litter past the job's own reach is only taken with
-- nothing solid between it and the player, so it never comes through a wall from the next room.
-- `room`: only the building itself counts, not the furniture that stands in the room, nor what nobody sees over it.
local function wallBetween(w: Work, from: Vector3, spot: Vector3, room: boolean?): boolean
	local ignore: { Instance } = { w.folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	local to = spot + Vector3.new(0, 0.5, 0) - from
	local hit = Workspace:Raycast(from, to, params)
	while room and hit do
		local at = hit.Instance :: BasePart
		if
			at.Transparency < 1
			and not (at:FindFirstAncestor("Furniture") or at:FindFirstAncestor("LivingRoom"))
		then
			break
		end
		params:AddToFilter(at)
		hit = Workspace:Raycast(from, to, params)
	end
	return hit ~= nil
end

-- (2026-12-25) The sponge reaches a whole toilet from its stall's doorway: only what the player has a
-- clear way to, never through a partition or a wall. Another toilet or sink isn't in the way, nor
-- what nobody sees (the block that keeps players off the toilet).
local function inSight(w: Work, from: Vector3, spot: Vector3, names: { [string]: any }): boolean
	local ignore: { Instance } = { w.folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	-- ((Level 15) a desk's top or a chair's seat is wiped from over it: from the player's middle, the desk's own front
	-- hid the far half of its top)
	local _, look = next(names)
	if look and look.flat then
		from = Vector3.new(from.X, math.max(from.Y, spot.Y + 1), from.Z)
	end
	local hit = Workspace:Raycast(from, spot - from, params)
	while hit and hit.Instance:IsA("BasePart") and hit.Instance.Transparency >= 1 do
		params:AddToFilter(hit.Instance)
		hit = Workspace:Raycast(from, spot - from, params)
	end
	local at: Instance? = if hit then hit.Instance else nil
	while at and at ~= Workspace do
		if names[at.Name] then
			return true
		end
		at = at.Parent
	end
	return hit == nil
end

-- The way to the wall (a house's, or its porch's) nearest a spot along Z, within 7 studs.
local function wallBehind(w: Work, spot: Vector3): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { w.folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local wall: Vector3?, nearest = nil, math.huge
	for _, dir in { Vector3.zAxis, -Vector3.zAxis } do
		for _, up in { 1.2, 2.5 } do -- low enough for a porch's brick base, high enough for a wall
			local hit = Workspace:Raycast(spot + Vector3.new(0, up, 0), dir * 7, params)
			if hit and hit.Distance < nearest then
				wall, nearest = dir, hit.Distance
			end
		end
	end
	return wall
end

-- True if a spot is in the back row of its bed: the house (or the porch) is the nearest thing
-- behind it along Z, and no other spot of the bed sits between it and that wall.
-- (2026-12-24) Where the server says which way the back is (w.back), that way is used as it is.
local function backRow(w: Work, index: number, spot: Vector3): boolean
	local wall = w.back or wallBehind(w, spot)
	if not wall then
		return false
	end
	local behind = spot + wall * 2
	local range = w.ranges[w.stepOf[index]]
	for j = range.first, range.last do
		local q = w.spots[j]
		if q and j ~= index and Vector2.new(q.X - behind.X, q.Z - behind.Z).Magnitude < 0.8 then
			return false
		end
	end
	return true
end

-- bloom 0 = thirsty (drooping, faded), 1 = watered (upright, bright). size: how grown it is.
local function setBloom(flower: Model, bloom: number, size: number?)
	local plant = flower:FindFirstChild("Plant") :: Model?
	local base = flower:GetAttribute("Base")
	if not plant or typeof(base) ~= "CFrame" or not flower.Parent then
		return
	end
	flower:SetAttribute("Bloom", bloom)
	if size then
		flower:SetAttribute("Grown", size)
	end
	if plant:GetAttribute("Mesh") then
		-- A realistic plant can't change colour (its picture is baked in): a thirsty one sags a
		-- little and shrinks back, and perks up and fills out when watered.
		local grown = flower:GetAttribute("Grown")
		if type(grown) == "number" then
			plant:ScaleTo(math.max(0.05, grown * (0.82 + 0.18 * bloom)))
		end
		plant:PivotTo(base * CFrame.Angles(0.3 * (1 - bloom), 0, 0.15 * (1 - bloom)))
	else
		if size then
			plant:ScaleTo(math.max(0.05, size))
		end
		plant:PivotTo(base * CFrame.Angles(WILT_TILT * (1 - bloom), 0, 0))
	end
	for _, p in plant:GetChildren() do
		local bright = p:GetAttribute("Bright")
		if p:IsA("BasePart") and typeof(bright) == "Color3" then
			p.Color = WILTED:Lerp(bright, 0.35 + 0.65 * bloom)
		end
	end
	local soil = flower:FindFirstChild("Soil") :: BasePart?
	if soil then
		soil.Color = DUG_SOIL:Lerp(WET_SOIL, bloom)
	end
end

-- A flower's realistic plant, standing at `base`. Nil if it hasn't arrived yet.
local function realPlant(flower: Model, kind: string, tall: boolean, base: CFrame): Model?
	local plant = Instance.new("Model")
	plant.Name = "Plant"
	local width = random:NextNumber(0.85, 1) * (if tall then 1.2 else 1) -- the back row stands a little taller
	if not meshAt(plant, kind, width, base) then
		return nil
	end
	plant:SetAttribute("Mesh", true)
	plant.WorldPivot = base
	plant.Parent = flower
	return plant
end

-- (2026-12-24) Flowers drawn with the old block look because their plant hadn't arrived. Each one
-- changes to its realistic plant when that comes, as grown and as watered as it was.
local early: { [Model]: { kind: string, tall: boolean } } = {}
local correcting = false

local function correctEarly()
	if correcting then
		return
	end
	correcting = true
	task.spawn(function()
		while next(early) do
			task.wait(0.5)
			for flower, was in early do
				if not flower.Parent then
					early[flower] = nil -- gone: weeded, or the bed was drawn again
				elseif meshTemplate(was.kind) then
					early[flower] = nil
					local blocks = flower:FindFirstChild("Plant")
					local base = flower:GetAttribute("Base") :: CFrame
					if realPlant(flower, was.kind, was.tall, base) then
						if blocks then
							blocks:Destroy()
						end
						setBloom(
							flower,
							(flower:GetAttribute("Bloom") :: number?) or 0,
							flower:GetAttribute("Grown") :: number?
						)
					end
				end
			end
		end
		correcting = false
	end)
end

-- A flower in a patch of dug soil. Its "Plant" part bends and fades when thirsty (setBloom).
local function makeFlower(w: Work, index: number, spot: Vector3): Model
	local flower = Instance.new("Model")
	flower.Name = "Flower"
	local base = CFrame.new(spot) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local soil = disc(flower, 1.2, spot + Vector3.new(0, 0.04, 0), DUG_SOIL, Enum.Material.Ground)
	soil.Name = "Soil"
	-- A realistic flowering plant: tall ones at the back, low ones in front, in turn along the bed.
	local tall = backRow(w, index, spot)
	local kinds = w.def.steps[w.stepOf[index]].plants or (if tall then TALL_FLOWERS else LOW_FLOWERS)
	local kind = kinds[index % #kinds + 1]
	flower:SetAttribute("Base", base)
	flower:SetAttribute("Tall", tall)
	if realPlant(flower, kind, tall, base) then
		flower.Parent = w.folder
		return flower
	end
	local plant = Instance.new("Model")
	plant.Name = "Plant"
	part(plant, Vector3.new(0.14, 1.3, 0.14), base * CFrame.new(0, 0.65, 0), STEM)
	for _, side in { -1, 1 } do
		part(
			plant,
			Vector3.new(0.45, 0.05, 0.22),
			base * CFrame.new(side * 0.22, 0.45, 0) * CFrame.Angles(0, 0, side * 0.5),
			STEM
		)
	end
	local middle = part(plant, Vector3.new(0.36, 0.36, 0.36), base * CFrame.new(0, 1.36, 0), FLOWER_MIDDLE)
	middle.Shape = Enum.PartType.Ball
	local petal = PETALS[index % #PETALS + 1]
	for k = 1, 6 do
		part(
			plant,
			Vector3.new(0.42, 0.06, 0.24),
			base
				* CFrame.new(0, 1.33, 0)
				* CFrame.Angles(0, k * math.pi / 3, 0)
				* CFrame.new(0.3, 0, 0)
				* CFrame.Angles(0, 0, 0.3),
			petal
		)
	end
	for _, p in plant:GetChildren() do
		p:SetAttribute("Bright", (p :: BasePart).Color)
	end
	plant.WorldPivot = base
	plant.Parent = flower
	flower.Parent = w.folder
	early[flower] = { kind = kind, tall = tall }
	correctEarly()
	return flower
end

-- The flower planted at the spot this watering spot belongs to.
local function flowerFor(w: Work, index: number): Model?
	local s = w.stepOf[index]
	local from = w.def.steps[s].sameSpotsAs
	local planted = from and Steps.matching(w.ranges, index, s, from)
	local visual = planted and w.visuals[planted]
	return if visual and visual:IsA("Model") and visual.Name == "Flower" then visual else nil
end

-- (Julie, 2026-12-31: "when watering the plants they did not enlarge like in other gardening jobs so you dont know
-- which one you watered") The plants that stand in the bed already, on the worker's screen only: a little small and
-- drooping while they're dry, and up to their own size once they're watered. `drooped` keeps each one's own size and
-- place until it's back at them, so a plant always ends exactly as the map has it.
local DRY_SIZE = 0.72
local DRY_LEAN = CFrame.Angles(0.3, 0, 0.15) -- (as a thirsty flower's, setBloom)
local PLANT_REACH = 2 -- studs from a spot: a plant belongs to the nearest one
local PLANT_TALLEST = 5 -- (the trees in a bed stay as they are)
local drooped: { [BasePart]: Dry } = {}

local function stand(dry: Dry, watered: boolean, seconds: number)
	dry.go += 1
	local go, size, at = dry.go, dry.size, dry.at
	if not watered then
		size *= DRY_SIZE
		at = dry.at * CFrame.new(0, -dry.size.Y / 2, 0) * DRY_LEAN * CFrame.new(0, size.Y / 2, 0)
	end
	local function settle()
		if dry.go == go then
			dry.plant.Size, dry.plant.CFrame = size, at
			if watered then
				drooped[dry.plant] = nil
			end
		end
	end
	if seconds <= 0 then
		settle()
		return
	end
	local style = if watered then Enum.EasingStyle.Back else Enum.EasingStyle.Quad
	local tween = TweenService:Create(dry.plant, TweenInfo.new(seconds, style), { Size = size, CFrame = at })
	tween.Completed:Connect(settle)
	tween:Play()
end

-- The plants round a step's spots, each with the nearest one, droop as the watering starts.
local function droop(w: Work, range: Steps.Range)
	local ours: { Instance } = { w.folder }
	for _, list in { works, kept } :: { any } do
		for _, other in list do
			table.insert(ours, other.folder)
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ours
	local nearest: { [BasePart]: { spot: number, away: number } } = {}
	local box = Vector3.new(PLANT_REACH * 2, PLANT_TALLEST + 1, PLANT_REACH * 2)
	for i = range.first, range.last do
		local spot = w.spots[i]
		if not spot or w.cleared[i] then
			continue
		end
		for _, p in
			Workspace:GetPartBoundsInBox(CFrame.new(spot + Vector3.new(0, box.Y / 2 - 0.5, 0)), box, params)
		do
			if not p:IsA("MeshPart") or p.Name ~= "body_geom" then
				continue
			end
			local known = drooped[p]
			local size, at = if known then known.size else p.Size, if known then known.at else p.CFrame
			local away = Vector2.new(at.X - spot.X, at.Z - spot.Z).Magnitude
			if
				size.Y <= PLANT_TALLEST
				and at.UpVector.Y > 0.99
				and math.abs(at.Y - size.Y / 2 - spot.Y) < 0.6 -- on this soil
				and away <= PLANT_REACH
				and (not nearest[p] or away < nearest[p].away)
			then
				nearest[p] = { spot = i, away = away }
			end
		end
	end
	for p, at in nearest do
		local dry = drooped[p] or { plant = p, size = p.Size, at = p.CFrame, go = 0 }
		drooped[p] = dry
		local list = w.dry[at.spot] or {}
		table.insert(list, dry)
		w.dry[at.spot] = list
		stand(dry, false, 0.4)
	end
end

-- Every plant this work drooped is its own size again (the job was cancelled, or is over).
local function standAll(w: Work)
	for _, list in w.dry do
		for _, dry in list do
			if drooped[dry.plant] == dry then
				stand(dry, true, 0.4)
			end
		end
	end
	w.dry = {}
end

-- Car wash --------------------------------------------------------------------------------------
-- Mud is a realistic splatter picture on the paint; scrubbing turns it into a puff of soap suds
-- (a realistic generated mesh, ReplicatedStorage.PropMeshes.Foam); rinsing washes the suds off;
-- polishing makes the spot sparkle.

-- Lying on the car's paint at a spot, `lift` studs out, facing out (a random turn on the paint).
local function onPaint(w: Work, index: number, lift: number): CFrame
	local n = w.normals[index] or Vector3.yAxis
	local spot = w.spots[index]
	local up = if math.abs(n.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
	return CFrame.lookAt(spot + n * lift, spot + n * (lift + 1), up)
		* CFrame.Angles(0, 0, random:NextNumber(0, math.pi * 2))
end

local function makeMud(w: Work, index: number): BasePart
	local size = random:NextNumber(1.5, 2.3)
	local holder = part(w.folder, Vector3.new(size, size, 0.02), onPaint(w, index, 0.05), Color3.new())
	holder.Name = "Mud"
	holder.Transparency = 1
	local decal = Instance.new("Decal")
	decal.Texture = Images.MudSplatter
	decal.Face = Enum.NormalId.Front
	decal.Parent = holder
	return holder
end

local function makeFoam(w: Work, index: number): BasePart
	local shared = ReplicatedStorage:FindFirstChild("PropMeshes")
	local model = shared and shared:FindFirstChild("Foam")
	local template = model and model:FindFirstChild("Foam") :: BasePart?
	local foam: BasePart
	if template then
		foam = template:Clone()
		foam.CanCollide = false
		foam.CanQuery = false
		foam.CanTouch = false
		foam.CastShadow = false
	else
		foam = part(w.folder, Vector3.one, CFrame.new(), Color3.fromRGB(250, 252, 255))
		foam.Shape = Enum.PartType.Ball
	end
	local width = random:NextNumber(1.4, 1.9)
	foam.Name = "Foam"
	foam.Size = Vector3.new(width, 0.5, width * random:NextNumber(0.85, 1.1))
	foam.CFrame = onPaint(w, index, 0.15) * CFrame.Angles(-math.pi / 2, 0, 0)
	foam.Parent = w.folder
	return foam
end

-- Water drops beaded on the paint where the suds were rinsed off (polished dry in the last step).
local function makeWet(w: Work, index: number): Model
	local n = w.normals[index] or Vector3.yAxis
	local spot = w.spots[index]
	local up = if math.abs(n.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
	local face = CFrame.lookAt(spot, spot + n, up)
	local wet = Instance.new("Model")
	wet.Name = "Wet"
	for _ = 1, 16 do
		local angle = random:NextNumber(0, math.pi * 2)
		local out = random:NextNumber(0, 0.8)
		local d = random:NextNumber(0.05, 0.12)
		local drop = part(
			wet,
			Vector3.new(d, d, d),
			face * CFrame.new(math.cos(angle) * out, math.sin(angle) * out, -d * 0.05),
			Color3.fromRGB(225, 238, 250),
			Enum.Material.Glass
		)
		drop.Shape = Enum.PartType.Ball
		drop.Transparency = 0.5
		drop.Reflectance = 0.3
	end
	wet.Parent = w.folder
	return wet
end

-- A short burst at a spot: water splashing off, or a polish sparkle.
local function burst(w: Work, index: number, style: "Splash" | "Sparkle")
	if w.owner == 0 then
		return -- finished work replayed for a player who joined later: no splashes
	end
	local n = w.normals[index] or Vector3.yAxis
	local spot = w.spots[index]
	local holder =
		part(w.folder, Vector3.new(0.2, 0.2, 0.2), CFrame.lookAt(spot + n * 0.2, spot + n), Color3.new())
	holder.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.EmissionDirection = Enum.NormalId.Front
	if style == "Sparkle" then
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.LightEmission = 1
		e.Lifetime = NumberRange.new(0.4, 0.8)
		e.Speed = NumberRange.new(0.5, 2)
		e.SpreadAngle = Vector2.new(70, 70)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
		e.RotSpeed = NumberRange.new(-120, 120)
	else
		e.Color = ColorSequence.new(Color3.fromRGB(200, 228, 255))
		e.LightEmission = 0.3
		e.Lifetime = NumberRange.new(0.3, 0.5)
		e.Speed = NumberRange.new(3, 6)
		e.SpreadAngle = Vector2.new(50, 50)
		e.Acceleration = Vector3.new(0, -30, 0)
		e.Size = NumberSequence.new(0.14)
		e.Transparency =
			NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	end
	e.Parent = holder
	e:Emit(if style == "Sparkle" then 8 else 14)
	task.delay(1.2, function()
		holder:Destroy()
	end)
end

-- The spot of the step this one reuses (the mud spot a rinse or polish spot sits on).
-- Window cleaning -------------------------------------------------------------------------------
-- Grime is a see-through dusty patch on the glass (Config/Props Images, drawn by
-- tools/textures/make-window-dirt.luau); patches overlap so a pane looks evenly dirty. Washing
-- turns a patch into a soapy film; the squeegee wipes the film off, leaving clean glass.

local GLASS_PATCH = 1.7 -- a patch is this many spots wide, so neighbors overlap
local GLASS_LOOK = {
	Grime = { lift = 0.03, transparency = 0 },
	Soap = { lift = 0.05, transparency = 0 },
}

local function makeGlassPatch(w: Work, index: number, look: "Grime" | "Soap"): BasePart
	local style = GLASS_LOOK[look]
	local size = w.def.steps[w.stepOf[index]].cellSize * GLASS_PATCH * random:NextNumber(0.9, 1.1)
	local holder = part(w.folder, Vector3.new(size, size, 0.02), onPaint(w, index, style.lift), Color3.new())
	holder.Name = look
	holder.Transparency = 1
	holder.CastShadow = false
	local decal = Instance.new("Decal")
	decal.Texture = if look == "Grime" then Images.WindowGrime else Images.WindowSoap
	decal.Transparency = style.transparency
	decal.Face = Enum.NormalId.Front
	decal.Parent = holder
	return holder
end

-- Fades a glass patch's picture out (the holder part is invisible, so fading it does nothing).
local function fadePatch(patch: Instance, seconds: number)
	local decal = patch:FindFirstChildOfClass("Decal")
	if decal then
		TweenService:Create(decal, TweenInfo.new(seconds), { Transparency = 1 }):Play()
	end
	task.delay(seconds, function()
		patch:Destroy()
	end)
end

-- Deliveries ------------------------------------------------------------------------------------
-- The bag (or box) the player carried, set down on the doorstep when the order is handed over. It
-- stays a while after the job ends (the job's own folder goes at once), then fades.

local DOORSTEP_SECONDS = 40

local function leaveBag(w: Work, index: number)
	if w.owner == 0 then
		return -- a finished job replayed for a player who joined later
	end
	local order = Groceries.ORDERS[w.def.id]
		or (
			if w.def.steps[1] and w.def.steps[1].route == "Delivery"
				then Groceries.ORDERS.GroceryDelivery
				else nil
		)
	if not order then
		return -- (Level 12) a job's own stop (event serving's trays): the next step sets the plates out
	end
	local after = w.def.steps[w.stepOf[index] + 1]
	if after and after.putAway then
		return -- (Level 12) the boxes are put away in their places next (the server sets them down)
	end
	local template = meshTemplate(order.carry)
	if not template then
		return
	end
	local bag = template:Clone()
	bag.Anchored = true
	bag.CanCollide = false
	bag.CanQuery = false
	bag.CanTouch = false
	bag.Size *= order.scale
	local spot = w.spots[index]
	bag.CFrame = CFrame.new(spot + Vector3.new(0, bag.Size.Y / 2, 0))
		* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	bag.Parent = Workspace
	task.delay(DOORSTEP_SECONDS, function()
		TweenService:Create(bag, TweenInfo.new(1.5), { Transparency = 1 }):Play()
		task.wait(1.6)
		bag:Destroy()
	end)
end

-- (Julie's playtest, 2026-12-27: "there wasnt anything to stock") The next box's place: a gold copy of
-- the box where it will stand, in a bright outline that shows through the counter in front of it.
-- One at a time, on the worker's own screen, where the guide's pin is. It's in the job's folder, so it
-- goes with the job. (Solid and tinted: Roblox draws no outline on a half-clear part, 2026-12-28.)
local BOX_LINE = Color3.fromRGB(255, 200, 60)
local nextBox: { w: Work, index: number, model: Model }? = nil
local function showNextBox(w: Work?, root: BasePart?)
	local step = w and w.def.steps[w.step]
	local range = w and w.ranges[w.step]
	local held = if nextBox and nextBox.w == w then nextBox.index else nil
	local index = if w
			and root
			and step
			and step.putAway
			and range
		then BoxPlaces.next(w.spots, range.first, range.last, w.cleared, root.Position, held)
		else nil
	if index and index == held then
		return
	end
	if nextBox then
		nextBox.model:Destroy()
		nextBox = nil
	end
	if not (w and index) then
		return
	end
	local order = Groceries.ORDERS[w.def.id]
	local template = order and meshTemplate(order.carry)
	local mark = BoxPlaces.markAt(w.spots[index])
	if not (order and template and mark) then
		return
	end
	local model = Instance.new("Model")
	model.Name = "NextBox"
	local box = template:Clone()
	box.Anchored = true
	box.CanCollide = false
	box.CanQuery = false
	box.CanTouch = false
	box.CastShadow = false
	box.Transparency = 0
	box.Size *= order.scale
	-- as the server sets it down (JobService putAwayPiece): on its place, or hung from its rail
	local half = box.Size.Y / 2
	box.CFrame = CFrame.new(w.spots[index] + Vector3.new(0, if mark.hang then 0.03 - half else half, 0))
		* CFrame.Angles(0, -math.rad(mark.facing), 0)
	box.Parent = model
	local line = Instance.new("Highlight")
	line.FillColor = BOX_LINE
	line.FillTransparency = 0.5
	line.OutlineColor = BOX_LINE
	line.OutlineTransparency = 0
	line.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	line.Parent = model
	model.Parent = w.folder
	nextBox = { w = w, index = index, model = model }
end

-- (Level 12) An order loaded into a parked car: the box goes from the worker's hands into the trunk
-- (the stop's `normal` is the way there) and is gone. The counter's stops, every other one, are
-- pickups: nothing to show.
local function loadTrunk(w: Work, index: number)
	local range = w.ranges[w.stepOf[index]]
	local template = meshTemplate(Groceries.ORDERS.MarketRestock.carry)
	if w.owner == 0 or w.loading or not range or not template or (index - range.first) % 2 == 0 then
		return
	end
	local spot, way = w.spots[index], w.normals[index]
	local out = Vector3.new(way.X, 0, way.Z).Unit
	local box = template:Clone()
	box.Anchored = true
	box.CanCollide = false
	box.CanQuery = false
	box.CanTouch = false
	box.Size *= Groceries.ORDERS.MarketRestock.scale
	box.CFrame = CFrame.lookAlong(spot + out * 1.2 + Vector3.new(0, 3, 0), out)
	box.Parent = Workspace
	TweenService:Create(box, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { Position = spot + way }):Play()
	task.delay(0.35, function()
		TweenService:Create(box, TweenInfo.new(0.35), { Transparency = 1 }):Play()
		task.wait(0.4)
		box:Destroy()
	end)
end

local function sharedSpot(w: Work, index: number): number?
	local s = w.stepOf[index]
	local from = w.def.steps[s].sameSpotsAs
	return from and Steps.matching(w.ranges, index, s, from)
end

-- A tuft of tall grass on a mowing spot, turned and sized at random so the lawn has no pattern.
-- One mesh per spot, with no collision, queries or shadows, so a whole lawn stays light on phones.
-- If the mesh hasn't loaded the spot shows nothing (the short lawn), never a block.
-- True if a spot is on the edge of its site: spots sit on a grid, so one inside has four neighbors a
-- cell away; one by a walk, the driveway, a bed or anything blocking the lawn has fewer.
local function onEdge(w: Work, index: number, cell: number): boolean
	local edge = w.edge or {}
	w.edge = edge
	local known = edge[index]
	if known ~= nil then
		return known
	end
	local p = w.spots[index]
	local range = w.ranges[w.stepOf[index]]
	local near = 0
	for j = range.first, range.last do
		local q = w.spots[j]
		if q and j ~= index then
			local dx, dz = q.X - p.X, q.Z - p.Z
			local d2 = dx * dx + dz * dz
			if d2 > (cell * 0.5) ^ 2 and d2 < (cell * 1.2) ^ 2 then
				near += 1
			end
		end
	end
	edge[index] = near < 4
	return edge[index]
end

-- (Julie, 2026-12-21: "i think the shaded grass should go back to normal") Tufts in a tree's full
-- shadow looked almost black. A spot under a canopy gets the shaded tuft (Props GrassTuftShade, lit
-- a little from within), so the grass there reads as grass in the shade. The trees are the models
-- whose TrunkCollider the server tags "TreeTrunk" (JobService), near the site, found once per job;
-- a canopy is CANOPY_SHARE of the tree's box across, so the sunny rim keeps the plain tuft.
local CANOPY_SHARE = 0.85
local CANOPY_REACH = 24 -- studs round the site to look for trunks (the widest canopy is about 40 across)

local function canopiesOver(w: Work): { Canopy }
	if w.canopies then
		return w.canopies
	end
	local list: { Canopy } = {}
	w.canopies = list
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, p in w.spots do
		minX, maxX = math.min(minX, p.X), math.max(maxX, p.X)
		minZ, maxZ = math.min(minZ, p.Z), math.max(maxZ, p.Z)
	end
	local seen: { [Instance]: boolean } = {}
	for _, trunk in CollectionService:GetTagged("TreeTrunk") do
		local tree = trunk.Parent
		local at = trunk:IsA("BasePart") and trunk.Position
		if
			at
			and tree
			and tree:IsA("Model")
			and not seen[tree]
			and at.X > minX - CANOPY_REACH
			and at.X < maxX + CANOPY_REACH
			and at.Z > minZ - CANOPY_REACH
			and at.Z < maxZ + CANOPY_REACH
		then
			seen[tree] = true
			local cf, box = tree:GetBoundingBox()
			table.insert(list, {
				x = cf.Position.X,
				z = cf.Position.Z,
				rx = box.X / 2 * CANOPY_SHARE,
				rz = box.Z / 2 * CANOPY_SHARE,
				top = cf.Position.Y + box.Y / 2,
			})
		end
	end
	return list
end

local function underCanopy(w: Work, at: Vector3): boolean
	for _, c in canopiesOver(w) do
		local dx, dz = (at.X - c.x) / c.rx, (at.Z - c.z) / c.rz
		if dx * dx + dz * dz <= 1 and c.top > at.Y + 4 then
			return true
		end
	end
	return false
end

local function makeTuft(w: Work, index: number): BasePart?
	local template = (underCanopy(w, w.spots[index]) and meshTemplate("GrassTuftShade"))
		or meshTemplate("GrassTuft")
	if not template then
		return nil
	end
	local cell = w.def.steps[w.stepOf[index]].cellSize
	local spread = if onEdge(w, index, cell) then EDGE_SPREAD else TUFT_SPREAD
	local width = cell * random:NextNumber(spread[1], spread[2])
	local h = random:NextNumber(TUFT_HEIGHT[1], TUFT_HEIGHT[2])
	local tuft = template:Clone()
	tuft.Anchored = true
	tuft.CanCollide = false
	tuft.CanQuery = false
	tuft.CanTouch = false
	tuft.CastShadow = false
	tuft.Size = Vector3.new(width, h, width * template.Size.Z / template.Size.X)
	tuft.CFrame = CFrame.new(w.spots[index] + Vector3.new(0, h / 2 - 0.05, 0))
		* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	tuft.Parent = w.folder
	return tuft
end

-- Cut: the tuft drops into the ground (its base never moves), then goes.
local function cutTuft(tuft: BasePart)
	local base = tuft.Position.Y - tuft.Size.Y / 2
	local stub = 0.05
	TweenService:Create(tuft, TweenInfo.new(CUT_SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = Vector3.new(tuft.Size.X, stub, tuft.Size.Z),
		CFrame = tuft.CFrame.Rotation + Vector3.new(tuft.Position.X, base + stub / 2, tuft.Position.Z),
	}):Play()
	task.delay(CUT_SECONDS, function()
		tuft:Destroy()
	end)
end

-- The not-yet-done look of a spot (nil if it has none of its own: watering uses the flower).
-- House cleaning ----------------------------------------------------------------------------------
-- Dust lies in soft patches (a little wider than a spot, so neighbors blend into one dusty floor
-- or tabletop) that fade as the vacuum or the cloth goes over them. Trash is realistic meshes that
-- fly into the bag when picked up.

local TRASH = {
	{ name = "PizzaBox", width = 1.25 },
	{ name = "SodaCan", width = 0.42 },
	{ name = "PaperBall", width = 0.5 },
}

local function makeDust(w: Work, index: number, image: string, spread: number, tint: Color3?): BasePart
	local size = w.def.steps[w.stepOf[index]].cellSize * spread * random:NextNumber(0.9, 1.15)
	local holder = part(w.folder, Vector3.new(size, size, 0.02), onPaint(w, index, 0.03), Color3.new())
	holder.Name = "Dust"
	holder.Transparency = 1
	local decal = Instance.new("Decal")
	decal.Texture = image
	if tint then
		decal.Color3 = tint
	end
	decal.Face = Enum.NormalId.Front
	decal.Parent = holder
	return holder
end

-- (Level 12) Toilet paper on a restroom floor: a crumpled ball, a strip of sheets lying in a loose
-- curve, or a roll on its side with a tail. (Smooth: the fabric material turns white paper dark.)
local PAPER = Color3.fromRGB(245, 244, 240)
local function makePaper(w: Work, index: number): Instance
	local paper = Instance.new("Model")
	paper.Name = "ToiletPaper"
	local at = CFrame.new(w.spots[index]) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local look = index % 3
	if look == 0 and meshAt(paper, "PaperBall", random:NextNumber(0.4, 0.55), at) then
		paper.Parent = w.folder
		return paper
	end
	local sheets = at
	if look == 1 then
		local roll = part(
			paper,
			Vector3.new(0.36, 0.44, 0.44),
			at * CFrame.new(0, 0.22, 0),
			PAPER,
			Enum.Material.SmoothPlastic
		)
		roll.Shape = Enum.PartType.Cylinder
		for _, side in { -1, 1 } do
			local core = part(
				paper,
				Vector3.new(0.01, 0.15, 0.15),
				at * CFrame.new(side * 0.181, 0.22, 0),
				Color3.fromRGB(150, 118, 84)
			)
			core.Shape = Enum.PartType.Cylinder
		end
		sheets = at * CFrame.new(0, 0, -0.1)
	end
	-- each sheet turns a little from the last, and lifts at its edge
	for k = 1, if look == 1 then 3 else random:NextInteger(4, 6) do
		sheets *= CFrame.new(0, 0, -0.17) * CFrame.Angles(0, math.rad(random:NextNumber(-22, 22)), 0)
		part(
			paper,
			Vector3.new(0.36, 0.012, 0.36),
			sheets
				* CFrame.new(0, 0.012 + 0.004 * k, 0)
				* CFrame.Angles(math.rad(random:NextNumber(-3, 3)), 0, math.rad(random:NextNumber(-4, 4))),
			PAPER,
			Enum.Material.SmoothPlastic
		)
		sheets *= CFrame.new(0, 0, -0.17)
	end
	paper.Parent = w.folder
	return paper
end

local function makeTrash(w: Work, index: number): Instance
	if w.def.steps[w.stepOf[index]].litter == "ToiletPaper" then
		return makePaper(w, index)
	end
	local pick = TRASH[(index % #TRASH) + 1]
	local scale = w.def.steps[w.stepOf[index]].itemScale or 1
	local at = CFrame.new(w.spots[index]) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local mesh = meshAt(w.folder, pick.name, pick.width * scale * random:NextNumber(0.9, 1.1), at)
	if mesh then
		return mesh
	end
	-- A crumpled paper ball if the meshes haven't loaded.
	return part(
		w.folder,
		Vector3.new(0.45, 0.45, 0.45) * scale,
		at + Vector3.new(0, 0.22 * scale, 0),
		Color3.fromRGB(236, 234, 226)
	)
end

-- Picked up: the piece of trash flies into the worker's bag (or just goes, if they have none).
local function intoBag(w: Work, visual: Instance)
	local bag = equipmentPart(w.owner, "Bag")
	if bag and visual:IsA("Model") then
		-- (Level 12) toilet paper: a few pieces, kept together
		local from = visual:GetPivot()
		animate(0.35, Enum.EasingStyle.Quad, function(t)
			if visual.Parent then
				local lift = Vector3.new(0, 0.6 * t + math.sin(t * math.pi) * 1.2, 0)
				visual:ScaleTo(1 - t * 0.7)
				visual:PivotTo(from.Rotation + from.Position:Lerp(bag.Position, t) + lift)
			end
		end)
		task.delay(0.36, function()
			visual:Destroy()
		end)
		return
	elseif not (bag and visual:IsA("BasePart")) then
		visual:Destroy()
		return
	end
	local start = visual.CFrame
	local size = visual.Size
	animate(0.35, Enum.EasingStyle.Quad, function(t)
		if not visual.Parent then
			return
		end
		local target = bag.Position + Vector3.new(0, 0.6, 0)
		local lift = math.sin(t * math.pi) * 1.2
		visual.CFrame = (start.Rotation + start.Position:Lerp(target, t) + Vector3.new(0, lift, 0))
		visual.Size = size * (1 - 0.7 * t)
	end)
	task.delay(0.36, function()
		visual:Destroy()
	end)
end

-- A short sound where a spot is cleared (a squeegee squeak, a brush stroke): at most one every
-- STROKE_GAP seconds for each job, and none while putting in work that was already done. With a
-- `length`, a stretch that long from somewhere in a longer recording.
local STROKE_GAP = 0.3
local function stroke(w: Work, index: number, id: string, volume: number, length: number?)
	local now = os.clock()
	local spot = w.spots[index]
	if id == "" or w.loading or not spot or now - (w.lastStroke or 0) < STROKE_GAP then
		return
	end
	w.lastStroke = now
	local holder = Instance.new("Attachment")
	holder.Parent = Workspace.Terrain
	holder.WorldPosition = spot
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.PlaybackSpeed = random:NextNumber(0.92, 1.08)
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 5
	sound.RollOffMaxDistance = 40
	sound.Parent = holder
	if length then
		sound.TimePosition = random:NextNumber(0, math.max(0, sound.TimeLength - length))
	end
	sound:Play()
	task.delay(length or 2, function()
		holder:Destroy()
	end)
end

-- Fence painting: the fence itself is the mess. Each spot's picket (or post) turns from weathered
-- grey to white as the brush goes over it, on every screen; a finished fence stays white (kept
-- work) until the next fence job there. Which work last coloured a board, so tidying up old work
-- never undoes newer paint.
local boardPainter: { [Instance]: Work } = setmetatable({}, { __mode = "k" }) :: any
-- (11.2, streaming) each board's colour on this screen: its parts can stream out and back in (as
-- the fence's original grey), so the colour goes back on when they arrive
local boardColor: { [Instance]: Color3 } = setmetatable({}, { __mode = "k" }) :: any

local function paintBoard(w: Work, index: number, painted: boolean, seconds: number)
	local board = w.boards and w.boards[index]
	if not board then
		return
	end
	boardPainter[board] = w
	local color = if painted then FenceColors.PAINTED else FenceColors.WEATHERED
	if boardColor[board] == nil then
		board.DescendantAdded:Connect(function(p)
			local now = boardColor[board]
			if now and p:IsA("BasePart") then
				p.Color = now
			end
		end)
	end
	boardColor[board] = color
	for _, p in board:GetDescendants() do
		if p:IsA("BasePart") then
			if seconds > 0 then
				TweenService:Create(p, TweenInfo.new(seconds, Enum.EasingStyle.Quad), { Color = color })
					:Play()
			else
				p.Color = color
			end
		end
	end
end

-- Old fence work going away (cancelled, or replaced): its boards go back to weathered, unless
-- newer work has coloured them since.
local function unpaint(w: Work)
	for index, board in w.boards or {} do
		if boardPainter[board] == w then
			paintBoard(w, index, false, 1)
			boardPainter[board] = nil
		end
	end
end

-- (Level 11) An event setup's mark on the lawn: a white chalk cross where a chair or table goes
-- (the server sets the piece down; everyone sees it). (Level 12) A plate's place on a white table
-- cover: a smaller grey cross, so it shows.
local CHALK = Color3.fromRGB(246, 246, 240)
local ON_TABLE = Color3.fromRGB(176, 176, 170)
local function makeMark(w: Work, index: number, spot: Vector3): Model
	local mark = Instance.new("Model")
	mark.Name = "SetupMark"
	local step = w.def.steps[w.stepOf[index]]
	local raised = spot.Y > 1 or (step ~= nil and step.smallMarks == true)
	local size = if raised then 0.5 else 1.1
	local colour = if raised then ON_TABLE else CHALK
	local turn = CFrame.new(spot + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, math.rad(45), 0)
	part(mark, Vector3.new(size, 0.02, 0.16 * size / 1.1 + 0.02), turn, colour, Enum.Material.SmoothPlastic)
	part(mark, Vector3.new(0.16 * size / 1.1 + 0.02, 0.02, size), turn, colour, Enum.Material.SmoothPlastic)
	mark.Parent = w.folder
	return mark
end

local WORN = Color3.fromRGB(168, 168, 170) -- (Level 13) worn paint on a car park's ground
local WEATHERED = Color3.fromRGB(158, 152, 142) -- (Level 14) a fence's boards gone silvery grey

local function makeSpot(w: Work, index: number): Instance?
	local spot = w.spots[index]
	local kind = kindOf(w, index)
	if kind == "Setup" and w.def.steps[w.stepOf[index]].putAway then
		return nil -- (2026-12-27) a delivery's boxes: only the next one's place shows (showNextBox)
	elseif kind == "Setup" then
		return makeMark(w, index, spot)
	elseif kind == "Grass" then
		return makeTuft(w, index)
	elseif kind == "Weed" then
		return makeWeed(w, spot)
	elseif kind == "Leaves" then
		return makeLeaves(w, spot)
	elseif kind == "Blow" then
		return makeFallen(w, spot)
	elseif kind == "Plant" then
		return makeHole(w, spot)
	elseif kind == "Water" and not w.def.steps[w.stepOf[index]].sameSpotsAs then
		-- (Level 13) dry soil round the plants that are there already
		local soil = disc(w.folder, 1.7, spot + Vector3.new(0, 0.05, 0), DRY_SOIL, Enum.Material.Ground)
		soil.Name = "DrySoil"
		return soil
	elseif kind == "Mud" then
		return makeMud(w, index)
	elseif kind == "Grime" then
		return makeGlassPatch(w, index, "Grime")
	elseif kind == "Trash" then
		return makeTrash(w, index)
	elseif kind == "Dust" then
		-- (playtest 2026-12-13) a shop's floor sweeping: darker dust, easy to see on the shop floors
		return makeDust(
			w,
			index,
			Images.FloorDust,
			1.9,
			if (Jobs[w.jobId] and Jobs[w.jobId].like or w.jobId) == "FloorSweeping"
				then Color3.fromRGB(70, 66, 62)
				else nil
		)
	elseif kind == "Wipe" then
		return makeDust(w, index, Images.SurfaceDust, 1.6)
	elseif kind == "Stain" and w.def.steps[w.stepOf[index]].surface == "Painted" then
		-- (Level 16) a bike lane's grime, over its worn paint: smaller patches, so they stay in the lane
		return makeDust(w, index, Images.DriveGrime, 1.5)
	elseif kind == "Stain" then
		return makeDust(w, index, Images.DriveGrime, 2.1)
	elseif kind == "Scrub" then
		-- (Level 12) brown-grey grime, small enough to sit on a toilet's curves
		return makeDust(w, index, Images.DriveGrime, 0.95, Color3.fromRGB(128, 112, 88))
	elseif kind == "Paint" and w.def.steps[w.stepOf[index]].surface == "Painted" then
		-- (Level 13) the paint on the ground worn through to grey: a patch over the map's own paint
		return makeDust(w, index, Images.DriveGrime, 1.3, WORN)
	elseif kind == "Paint" and w.def.steps[w.stepOf[index]].surface == "Boards" then
		-- (Level 14) and weathered boards: patches standing on the fence's own, which stays as built
		return makeDust(w, index, Images.DriveGrime, 1.35, WEATHERED)
	elseif kind == "Paint" then
		paintBoard(w, index, false, 0)
		return nil
	end
	return nil
end

local function fadeAway(visual: Instance, rise: number, seconds: number, easing: Enum.EasingDirection?)
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, easing or Enum.EasingDirection.In)
	local list = visual:GetDescendants()
	if visual:IsA("BasePart") then
		table.insert(list, visual)
	end
	for _, p in list do
		if p:IsA("BasePart") then
			TweenService:Create(p, info, { Transparency = 1, CFrame = p.CFrame + Vector3.new(0, rise, 0) })
				:Play()
		elseif p:IsA("Decal") then
			TweenService:Create(p, info, { Transparency = 1 }):Play()
		end
	end
	task.delay(seconds, function()
		visual:Destroy()
	end)
end

-- Leaves scatter up and away from the rake.
local function scatter(pile: Instance)
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, leaf in pile:GetChildren() do
		if leaf:IsA("BasePart") then
			local angle = random:NextNumber(0, math.pi * 2)
			local away = Vector3.new(math.cos(angle), 0, math.sin(angle)) * random:NextNumber(0.8, 1.8)
			TweenService:Create(leaf, info, {
				Transparency = 1,
				CFrame = (leaf.CFrame + away + Vector3.new(0, random:NextNumber(0.6, 1.2), 0))
					* CFrame.Angles(random:NextNumber(-1, 1), random:NextNumber(-2, 2), 0),
			}):Play()
		end
	end
	task.delay(0.5, function()
		pile:Destroy()
	end)
end

-- Shows a spot as done: grass cut into a stripe, a weed pulled, leaves raked, a flower planted
-- or watered, mud washed off.
local function showCleared(w: Work, index: number)
	local kind = kindOf(w, index)
	local visual = w.visuals[index]
	local spot = w.spots[index]
	if kind == "Drop" and w.def.steps[w.stepOf[index]].orders then
		loadTrunk(w, index)
	elseif kind == "Drop" then
		-- Delivered: the bag is left on the doorstep for a while (everyone sees it). (A route's
		-- counter stop is a pickup: nothing is left there.)
		if not (w.pickups and w.pickups[index]) then
			leaveBag(w, index)
		end
	elseif kind == "Grass" then
		w.visuals[index] = nil
		if visual and visual:IsA("BasePart") then
			cutTuft(visual)
		end
		emit(w.owner, "Deck", "Clippings", 4)
	elseif kind == "Weed" then
		w.visuals[index] = nil
		if visual then
			-- (Julie, 2026-12-31: "the flowers/ weeds seem to take a min to go away") out at once
			fadeAway(visual, 1.2, WEED_GONE, Enum.EasingDirection.Out)
		end
	elseif kind == "Leaves" then
		w.visuals[index] = nil
		if visual then
			scatter(visual)
		end
	elseif kind == "Blow" then
		w.visuals[index] = nil
		blowToPile(w, index, visual, w.loading == true)
	elseif kind == "Setup" then
		-- (Level 11) the piece is on its mark (the server's): the chalk goes
		w.visuals[index] = nil
		if visual then
			visual:Destroy()
		end
	elseif kind == "Plant" then
		if visual then
			visual:Destroy()
		end
		local flower = makeFlower(w, index, spot)
		w.visuals[index] = flower
		setBloom(flower, 0, 0.05)
		animate(0.35, Enum.EasingStyle.Back, function(grown)
			setBloom(flower, 0, grown * FLOWER_SIZE)
		end)
	elseif kind == "Water" then
		local flower = flowerFor(w, index)
		if flower then
			emit(w.owner, "Spout", "Water", 30)
			task.delay(0.15, function()
				animate(0.7, Enum.EasingStyle.Back, function(bloom)
					setBloom(flower, bloom)
				end)
			end)
		elseif visual and visual:IsA("BasePart") then
			-- (Level 13) the dry soil goes dark, and (2026-12-31) stays dark till the whole step is watered
			-- (soakIn); the bed's own plants there stand up to their full size
			emit(w.owner, "Spout", "Water", 30)
			TweenService:Create(visual, TweenInfo.new(0.5), { Color = WET_SOIL }):Play()
			local plants = w.dry[index]
			if plants then
				w.dry[index] = nil
				task.delay(if w.loading then 0 else 0.15, function()
					for _, dry in plants do
						if drooped[dry.plant] == dry then
							stand(dry, true, if w.loading then 0 else 0.7)
						end
					end
				end)
			end
		end
	elseif kind == "Mud" then
		-- Scrubbed: the mud fades under a puff of suds (kept on the mud spot for the next steps).
		if visual then
			fadeAway(visual, 0, 0.35)
		end
		local foam = makeFoam(w, index)
		local full = foam.Size
		foam.Size = full * 0.2
		TweenService:Create(foam, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = full }):Play()
		w.visuals[index] = foam
		emit(w.owner, "Sponge", "Suds", 6)
	elseif kind == "Scrub" then
		-- (Level 12) Scrubbed: the grime goes under a dab of suds, which is wiped off with it.
		w.visuals[index] = nil
		if visual then
			fadePatch(visual, 0.35)
		end
		if w.owner ~= 0 and not w.loading then
			local foam = makeFoam(w, index)
			local full = foam.Size * 0.45
			foam.Size = full * 0.2
			TweenService:Create(foam, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = full }):Play()
			task.delay(0.7, function()
				fadeAway(foam, -0.1, 0.4)
			end)
			emit(w.owner, "Sponge", "Suds", 5)
			stroke(w, index, Sounds.Brush, 0.12)
			if index % 4 == 0 then
				burst(w, index, "Sparkle")
			end
		end
	elseif kind == "Rinse" then
		-- Rinsed: the suds wash away, leaving wet, shiny paint to polish.
		local at = sharedSpot(w, index)
		local foam = at and w.visuals[at]
		if at and foam then
			fadeAway(foam, -0.4, 0.4)
			w.visuals[at] = makeWet(w, at)
		end
		burst(w, index, "Splash")
	elseif kind == "Polish" then
		-- Polished: the wet patch dries off and the paint sparkles.
		local at = sharedSpot(w, index)
		local wet = at and w.visuals[at]
		if at and wet then
			w.visuals[at] = nil
			fadeAway(wet, 0, 0.3)
		end
		burst(w, index, "Sparkle")
	elseif kind == "Grime" then
		-- Washed: the grime gives way to a soapy film (kept on the spot for the squeegee).
		if visual then
			fadePatch(visual, 0.3)
		end
		local soap = makeGlassPatch(w, index, "Soap")
		local decal = soap:FindFirstChildOfClass("Decal") :: Decal
		local full = decal.Transparency
		decal.Transparency = 1
		TweenService:Create(decal, TweenInfo.new(0.25), { Transparency = full }):Play()
		w.visuals[index] = soap
		-- (Level 15) Washed in one go: the film dries clear by itself, with no wipe.
		if w.def.steps[w.stepOf[index]].dries then
			task.delay(if w.loading then 0 else 1.2, function()
				if w.visuals[index] == soap and soap.Parent then
					w.visuals[index] = nil
					fadePatch(soap, 0.8)
					burst(w, index, "Sparkle")
				end
			end)
		end
		-- A fine mist of soapy water off the sleeve now and then.
		if index % 2 == 0 then
			burst(w, index, "Splash")
		end
	elseif kind == "Trash" then
		w.visuals[index] = nil
		if visual then
			intoBag(w, visual)
		end
	elseif kind == "Stain" then
		-- Washed off: the grime fades under the jet, with a splash now and then.
		w.visuals[index] = nil
		if visual then
			fadePatch(visual, 0.3)
		end
		if index % 4 == 0 and not w.loading then
			burst(w, index, "Splash")
		end
	elseif
		kind == "Paint"
		and (
			w.def.steps[w.stepOf[index]].surface == "Painted"
			or w.def.steps[w.stepOf[index]].surface == "Boards"
		)
	then
		-- (Level 13) Rolled fresh: the worn patch goes, and the paint under it is the map's own. (Level
		-- 14) A fence's boards the same.
		w.visuals[index] = nil
		if visual then
			fadePatch(visual, 0.35)
		end
		if not w.loading and not sprayPaint(w.owner) then
			stroke(w, index, Sounds.Brush, 0.14)
		end
	elseif kind == "Paint" then
		paintBoard(w, index, true, if w.loading then 0 else 0.4)
		if not w.loading and not sprayPaint(w.owner) then
			stroke(w, index, Sounds.Brush, 0.18)
		end
	elseif kind == "Dust" or kind == "Wipe" then
		-- Vacuumed up / wiped off: the dust fades, and a clean tabletop glints now and then.
		w.visuals[index] = nil
		if visual then
			fadePatch(visual, if kind == "Dust" then 0.25 else 0.35)
		end
		if kind == "Wipe" and index % 3 == 0 then
			burst(w, index, "Sparkle")
		end
	elseif kind == "Squeegee" then
		-- Wiped: the film comes off, leaving clean glass with a glint now and then.
		local at = sharedSpot(w, index)
		local soap = at and w.visuals[at]
		if at and soap then
			w.visuals[at] = nil
			fadePatch(soap, 0.25)
		end
		stroke(w, index, Sounds.Squeegee, 0.3, 0.45)
		if index % 3 == 0 then
			burst(w, index, "Sparkle")
		end
	elseif visual and visual:IsA("BasePart") then
		w.visuals[index] = nil
		TweenService:Create(
			visual,
			TweenInfo.new(0.4),
			{ Transparency = 1, Size = visual.Size * Vector3.new(1, 0.3, 0.3) }
		):Play()
		task.delay(0.4, function()
			visual:Destroy()
		end)
	end
end

-- A watering step that's done: its wet soil is the bed's own again.
local function soakIn(w: Work, s: number)
	local step, range = w.def.steps[s], w.ranges[s]
	if not step or step.kind ~= "Water" or step.sameSpotsAs or w.soaked[s] then
		return
	end
	w.soaked[s] = true
	task.delay(4, function()
		if w.step <= s then
			w.soaked[s] = nil -- (the server sent a spot back: it's still being watered)
			return
		end
		for i = range.first, range.last do
			local soil = w.visuals[i]
			if soil and w.cleared[i] then
				w.visuals[i] = nil
				fadeAway(soil, 0, 1.5)
			end
		end
	end)
end

-- Puts a step's spots in the world (once).
local function build(w: Work, s: number)
	local range = w.ranges[s]
	if w.built[s] or not range then
		return
	end
	w.built[s] = true
	for i = range.first, range.last do
		if not w.visuals[i] and not w.cleared[i] then
			w.visuals[i] = makeSpot(w, i)
		end
	end
	local step = w.def.steps[s]
	if w.owner == player.UserId and step and step.kind == "Water" and not step.sameSpotsAs then
		droop(w, range)
	end
end

-- Moves on to whichever step now needs work, putting its spots out. (Level 13) And the mess at the
-- next step's place, if that's another one (Step `from`): a business's whole round is up to a thousand
-- leaves, marks and panes, so each place's is drawn one step ahead, not all as the job starts.
local function refreshStep(w: Work)
	w.step = Steps.current(w.ranges, w.counts)
	for s = 1, w.step - 1 do
		soakIn(w, s)
	end
	build(w, w.step)
	local ahead = w.def.steps[w.step + 1]
	if ahead and ahead.from and SHOWN_FROM_START[ahead.kind] then
		build(w, w.step + 1)
	end
end

local function clear(w: Work, index: number, tell: boolean)
	if w.cleared[index] then
		return
	end
	w.cleared[index] = true
	local s = w.stepOf[index]
	w.counts[s] += 1
	showCleared(w, index)
	if tell then
		table.insert(w.queue, index)
	end
	refreshStep(w)
end

-- (2026-12-25) How many pieces of litter may be picked up now: only as fast as the server takes them.
-- The pieces past that were refused, and came back on the ground behind the player. Now they stay where
-- they are, and are picked up a moment later. (2026-12-27) The marks on a car too: rinsing and polishing
-- the vans and trucks of a fleet wash, 220 came back in one round. (2026-12-31) And the rest of a garden's work:
-- in Maplewood's, about 30 of a round's leaves and plants came back.
local AS_TAKEN = { Trash = true, Weed = true, Leaves = true, Plant = true, Water = true }
local function canPick(w: Work): number
	local s = w.step
	local picking = w.picking
	if not picking or picking.step ~= s then
		picking = { step = s, at = os.clock(), from = w.counts[s] }
		w.picking = picking
	end
	local now, tool = picking :: { step: number, at: number, from: number }, w.tools[s]
	return Grid.room(
		w.counts[s] - now.from,
		os.clock() - now.at,
		tool.maxPerSecond,
		Grid.BURST * tool.burstScale
	)
end

-- The server refused a spot: put it back.
local function restore(w: Work, index: number)
	if not w.cleared[index] then
		return
	end
	w.cleared[index] = false
	w.counts[w.stepOf[index]] -= 1
	local kind = kindOf(w, index)
	if kind == "Water" then
		local flower = flowerFor(w, index)
		local soil = w.visuals[index]
		if flower then
			setBloom(flower, 0)
		elseif soil and soil:IsA("BasePart") then
			TweenService:Create(soil, TweenInfo.new(0.2), { Color = DRY_SOIL }):Play()
		else
			w.visuals[index] = makeSpot(w, index)
		end
		if not flower and w.owner == player.UserId then
			droop(w, { first = index, last = index, needed = 1 })
		end
	elseif kind == "Rinse" or kind == "Polish" then
		-- Back to how the mud spot looked before this step: suds to rinse, or wet paint to polish.
		local at = sharedSpot(w, index)
		if at then
			local old = w.visuals[at]
			if old then
				old:Destroy()
			end
			w.visuals[at] = nil
			w.visuals[at] = if kind == "Rinse" then makeFoam(w, at) else makeWet(w, at)
		end
	elseif kind == "Squeegee" then
		-- Back to soap on the glass.
		local at = sharedSpot(w, index)
		if at then
			local old = w.visuals[at]
			if old then
				old:Destroy()
			end
			w.visuals[at] = makeGlassPatch(w, at, "Soap")
		end
	else
		local old = w.visuals[index]
		if old then
			old:Destroy()
		end
		w.visuals[index] = makeSpot(w, index)
	end
	refreshStep(w)
end

-- Start and end ---------------------------------------------------------------------------------

local function cleanup(w: Work, delay: number, seconds: number?)
	local gone = seconds or 1
	if works[w.owner] == w then
		works[w.owner] = nil
	end
	standAll(w)
	task.delay(delay, function()
		unpaint(w)
		for _, visual in w.visuals do
			fadeAway(visual, 0, gone)
		end
		for _, pile in w.pileModels do
			fadeAway(pile, 0, gone)
		end
		task.delay(gone + 0.1, function()
			w.folder:Destroy()
		end)
	end)
end

-- Reads the steps the server sent ({ first, last, needed } each).
local function readRanges(info: { [string]: any }, spotCount: number): { Steps.Range }
	local ranges = {}
	if type(info.steps) == "table" then
		for _, r in info.steps do
			if type(r) == "table" and type(r.first) == "number" and type(r.last) == "number" then
				table.insert(ranges, {
					first = r.first,
					last = r.last,
					needed = tonumber(r.needed) or 0,
					minimum = tonumber(r.minimum),
				})
			end
		end
	end
	if #ranges == 0 then
		ranges[1] = { first = 1, last = spotCount, needed = spotCount }
	end
	return ranges
end

local function begin(owner: number, info: { [string]: any }): Work?
	local def = Jobs[info.jobId]
	if not def or type(info.spots) ~= "table" then
		return nil
	end
	local siteId = if type(info.siteId) == "string" then info.siteId else nil
	-- New work where finished work was kept: the old makes way (the flowers for the weeds).
	local old = siteId and kept[siteId]
	if old then
		kept[siteId :: string] = nil
		cleanup(old, 0, OLD_GONE)
	end
	-- (Level 15) So do the flowers of the older jobs in the same beds (JobService replanted).
	for _, id in if type(info.replants) == "table" then info.replants else {} do
		local older = if type(id) == "string" then kept[id] else nil
		if older then
			kept[id] = nil
			cleanup(older, 0, OLD_GONE)
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "JobWork"
	folder.Parent = Workspace
	local w: Work = {
		owner = owner,
		callId = info.callId,
		siteId = siteId,
		jobId = info.jobId,
		def = def,
		tools = Gear.read(def, info.tools),
		spots = {},
		normals = {},
		ranges = {},
		stepOf = {},
		counts = {},
		step = 1,
		built = {},
		cleared = {},
		visuals = {},
		folder = folder,
		queue = {},
		paceBudget = 0,
		pileModels = {},
		pileSize = {},
		dry = {},
		soaked = {},
	}
	local ignore: { Instance } = { folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	w.ranges = readRanges(info, #info.spots)
	for s, range in w.ranges do
		w.counts[s] = 0
		for i = range.first, range.last do
			w.stepOf[i] = s
		end
	end
	if type(info.pickups) == "table" then
		local pickups = {}
		for _, i in info.pickups do
			if type(i) == "number" then
				pickups[i] = true
			end
		end
		w.pickups = pickups
	end
	if typeof(info.back) == "Vector3" then
		w.back = info.back
	end
	if type(info.boards) == "table" then
		local boards = {}
		for i, board in info.boards do
			if type(i) == "number" and typeof(board) == "Instance" then
				boards[i] = board
			end
		end
		w.boards = boards
	end
	if type(info.piles) == "table" then
		w.piles = {}
		for _, pile in info.piles do
			if typeof(pile) == "Vector3" then
				table.insert(w.piles :: { Vector3 }, Vector3.new(pile.X, groundAt(pile, ignore), pile.Z))
			end
		end
	end
	local normals = if type(info.normals) == "table" then info.normals else {}
	for i, spot in info.spots do
		local step = w.stepOf[i] and def.steps[w.stepOf[i]]
		if typeof(spot) == "Vector3" and step then
			-- Spots on the car's paint or a window's glass stay where they are; the rest sit on the
			-- ground. (Level 12, 2026-12-23) So do a layout's marks: each has its own height (the
			-- lawn, or event serving's plates on the cocktail tables' tops, which don't collide, so the
			-- ground below them is the grass).
			w.spots[i] = if step.surface == "Car"
					or step.surface == "Window"
					or step.surface == "Room"
					or step.surface == "Furniture"
					or step.surface == "Fixture"
					or step.surface == "Fence"
					or step.surface == "Layout"
					or step.surface == "Painted" -- (each coat at the paint's own height)
					or step.surface == "Boards"
					or step.surface == "Visits" -- (Level 16: a porch's own height)
				then spot
				else Vector3.new(spot.X, groundAt(spot, ignore), spot.Z)
			local n = normals[i]
			w.normals[i] = if typeof(n) == "Vector3" then n else Vector3.yAxis
		end
	end
	-- Spots outside every step (shouldn't happen) are dropped.
	for i in w.spots do
		if not w.stepOf[i] or not def.steps[w.stepOf[i]] then
			w.spots[i] = nil
		end
	end
	-- (2026-12-25, Julie: "had the garbage picker but only saw a sweeping job") A job that begins in
	-- other rooms (the truck stop's restrooms) keeps its own floor's dust until the sweep.
	local elsewhere = def.steps[1] ~= nil and def.steps[1].from ~= nil
	for s, step in def.steps do
		if
			SHOWN_FROM_START[step.kind]
			and not step.from -- (those: one step ahead, refreshStep)
			and not (elsewhere and step.surface == "Room")
		then
			build(w, s)
		end
	end
	refreshStep(w)
	if type(info.cleared) == "table" then
		local done = {}
		for _, index in info.cleared do
			if type(index) == "number" and w.spots[index] then
				table.insert(done, index)
			end
		end
		table.sort(done) -- earlier steps first: a flower is planted before it's watered
		w.loading = true
		for _, index in done do
			clear(w, index, false)
		end
		w.loading = nil
	end
	return w
end

-- The job is finished: everything left is tidied up in a quick sweep.
local function sweep(w: Work)
	local left = {}
	for i = 1, #w.spots do
		if w.spots[i] and not w.cleared[i] then
			table.insert(left, i)
		end
	end
	for n, index in left do
		task.delay(n / #left * 0.6, function()
			clear(w, index, false)
		end)
	end
end

-- Finished work stays done: it's no longer anyone's work, just flowers in the beds, a mowed lawn.
local function keepWork(w: Work)
	if works[w.owner] == w then
		works[w.owner] = nil
	end
	local siteId = w.siteId :: string
	local older = kept[siteId]
	if older and older ~= w then
		cleanup(older, 0)
	end
	kept[siteId] = w
	w.keptAt = os.clock()
end

-- (2026-12-25) A finished bed's plants, once they've stopped growing (nil until then).
local function bloomsOf(w: Work): { Bloom }?
	if w.blooms or os.clock() - (w.keptAt or 0) < FarFlowers.REST_SECONDS then
		return w.blooms
	end
	local blooms: { Bloom } = {}
	local sum = Vector3.zero
	for index, visual in w.visuals do
		if not (visual:IsA("Model") and visual.Name == "Flower") then
			continue
		elseif early[visual] then
			return nil -- its realistic plant is still on its way
		end
		local plant = visual:FindFirstChild("Plant")
		local mesh = if plant and plant:GetAttribute("Mesh")
			then plant:FindFirstChildWhichIsA("BasePart")
			else nil
		if mesh then
			local turn = FarFlowers.turn(visual:GetAttribute("Tall") == true, index)
			table.insert(blooms, { plant = mesh, at = mesh.Position, turn = turn, faded = 0 })
			sum += mesh.Position
		end
	end
	local middle = if #blooms > 0 then sum / #blooms else Vector3.zero
	local reach = 0
	for _, bloom in blooms do
		reach = math.max(reach, (bloom.at - middle).Magnitude)
	end
	w.blooms, w.bedMiddle, w.bedReach, w.bedShown = blooms, middle, reach, 1
	return blooms
end

-- Finished flowers seen from `from`: whole near by, thinning out far off, then not drawn (Util/FarFlowers).
local function farFlowers(w: Work, from: Vector3, seconds: number)
	local blooms = bloomsOf(w)
	if not blooms or #blooms == 0 then
		return
	end
	-- nothing to do for a bed that's whole and near, or gone and far
	local away, reach = ((w.bedMiddle :: Vector3) - from).Magnitude, w.bedReach :: number
	if
		(w.bedShown == 1 and away + reach <= FarFlowers.START)
		or (w.bedShown == 0 and away - reach >= FarFlowers.GONE)
	then
		return
	end
	local whole, gone = true, true
	for _, bloom in blooms do
		local distance = (bloom.at - from).Magnitude
		local wanted = FarFlowers.wanted(distance, bloom.turn)
		local faded = FarFlowers.toward(bloom.faded, wanted, distance, seconds)
		if faded ~= bloom.faded then
			bloom.faded = faded
			bloom.plant.Transparency = faded
		end
		whole = whole and faded == 0
		gone = gone and faded == 1
	end
	w.bedShown = if whole then 1 elseif gone then 0 else nil
end

-- A job's work started (info) or ended (nil) for the player with this user id.
local function onWorkUpdate(owner: unknown, info: unknown, finished: unknown)
	if type(owner) ~= "number" then
		return
	end
	local old = works[owner]
	if old then
		if finished == true then
			sweep(old)
		end
		if finished == true and next(old.pileModels) then
			-- The leaves are bagged (the server puts the bags there): the piles go.
			local piles = old.pileModels
			old.pileModels = {}
			old.bagged = true
			task.delay(1.2, function()
				for _, pile in piles do
					fadeAway(pile, 0, 0.6)
				end
			end)
		end
		if finished == true and old.siteId then
			keepWork(old)
		else
			cleanup(old, 0)
		end
	end
	if type(info) == "table" then
		works[owner] = begin(owner, info :: any)
	end
end

function WorkController.Start()
	Net.event("WorkUpdate").OnClientEvent:Connect(onWorkUpdate)

	-- Spots the server accepted or tidied away. This player's own were mostly cleared on their
	-- screen already (clearing twice does nothing).
	Net.event("WorkCleared").OnClientEvent:Connect(function(owner: unknown, indices: unknown)
		local w = if type(owner) == "number" then works[owner] else nil
		if not w or type(indices) ~= "table" then
			return
		end
		for _, index in indices :: { unknown } do
			if type(index) == "number" and w.spots[index] then
				clear(w, index, false)
			end
		end
	end)

	Net.event("JobProgress").OnClientEvent
		:Connect(function(_step: unknown, _cleared: unknown, _needed: unknown, refused: unknown)
			local w = works[player.UserId]
			if w and type(refused) == "table" then
				for _, index in refused :: { unknown } do
					if type(index) == "number" and w.spots[index] then
						restore(w, index)
					end
				end
			end
		end)

	-- Work already going on when this player joined. (Asked for after the wait for the plants, so the
	-- answer is still true when it's drawn.)
	task.spawn(function()
		waitForPlants()
		local ok, list, done = pcall(function()
			return Net.func("GetWork"):InvokeServer()
		end)
		if not ok then
			return
		end
		-- Finished work first, so work already going on at one of those sites replaces it.
		if type(done) == "table" then
			for siteId, info in done do
				if type(siteId) == "string" and type(info) == "table" and not kept[siteId] then
					local w = begin(0, info)
					if w then
						keepWork(w)
					end
				end
			end
		end
		if type(list) == "table" then
			for owner, info in list do
				local id = tonumber(owner)
				if id and not works[id] then
					onWorkUpdate(id, info, nil)
				end
			end
		end
	end)

	task.spawn(function()
		while true do
			local seconds = task.wait(FarFlowers.CHECK_SECONDS)
			local camera = Workspace.CurrentCamera
			if camera then
				for _, w in kept do
					farFlowers(w, camera.CFrame.Position, seconds)
				end
			end
		end
	end)

	-- Clear what the tool touches; send the list to the server a few times a second.
	local sinceSend = 0
	RunService.Heartbeat:Connect(function(dt)
		local w = works[player.UserId]
		local root = rootPart()
		showNextBox(w, root)
		if not w or not root then
			return
		end
		local step = w.def.steps[w.step]
		local range = w.ranges[w.step]
		local tool = w.tools[w.step] or step -- the step with the player's tools (a pro one reaches farther)
		if step and step.tool == "Mower" then
			local deck = equipmentPart(player.UserId, "Deck")
			local engine = deck and deck:FindFirstChild("Engine") :: Sound?
			if engine then
				-- Idle when standing, working harder while pushing.
				local v = root.AssemblyLinearVelocity
				local push = math.clamp(Vector3.new(v.X, 0, v.Z).Magnitude / 16, 0, 1)
				local ease = math.min(1, dt * 4)
				engine.PlaybackSpeed += (0.92 + 0.2 * push - engine.PlaybackSpeed) * ease
				engine.Volume += (0.3 + 0.25 * push - engine.Volume) * ease
			end
		end
		-- (Milestone 7A) a delivery route's package is handed over on foot, never from the bike
		local fromBike = step ~= nil and step.kind == "Drop" and player:GetAttribute("Riding") == true
		-- (Level 14) nor does walking past a pallet put it away: the forklift does (JobService); and a dog walk's
		-- favorite places count by standing still at them, which the server watches. (Level 16) And what's done for
		-- a dog at home has a button of its own (DogVisitController)
		if
			step
			and range
			and not fromBike
			and step.kind ~= "Forklift"
			and step.kind ~= "Visit"
			and not step.stand
		then
			local at = (root.CFrame * CFrame.new(0, 0, -tool.ahead)).Position
			local body = (root.Parent :: Instance):FindFirstChildOfClass("Humanoid")
			local feetY = Grid.feetY(root.Position.Y, root.Size.Y, if body then body.HipHeight else nil)
			-- Ground spots are at the feet; car spots go from the sills up to the roof.
			local below, above = 4, 4
			if step.surface == "Car" or step.surface == "Boards" then
				below, above = 1.5, 8 -- ((Level 14) a fence's boards too; a box truck's roof edge, 7.01)
			elseif step.surface == "Window" then
				-- from the feet up to as high as the pole reaches (Level 15: a longer one at Town Hall)
				below, above = 0, Windows.POLE + Windows.longer(step.from or w.def.id)
			elseif step.surface == "Fixture" then
				-- (Level 12) a toilet from the floor up, a sink's top; (2026-12-25) and its mirror's, 7
				below, above = 1, 7.5
			elseif step.putAway then
				below, above = 4, 8 -- (Level 12) up to a garment rail's top, 7.3 over the floor
			elseif step.surface == "Furniture" then
				-- (QA, 2026-12-29) up to a dresser's top: Mr. Davis's is 4.6 over the floor, and only came clean in a hop
				below, above = 4, 5.5
			end
			-- (QA, 2026-12-30) the cloth never goes through a wall: from the kitchen at 12 Oak Ln it dusted the living
			-- room's TV stand. Looked at from over the top, so that the piece itself isn't in the way
			local function shutOff(spot: Vector3): boolean
				return step.surface == "Furniture"
					and wallBetween(w, Vector3.new(root.Position.X, spot.Y + 1, root.Position.Z), spot, true)
			end
			local reach2 = tool.reach * tool.reach
			local function canReach(i: number): boolean
				local spot = w.spots[i]
				if not spot or w.cleared[i] or spot.Y - feetY <= -below or spot.Y - feetY >= above then
					return false
				end
				local dx, dz = spot.X - at.X, spot.Z - at.Z
				return dx * dx + dz * dz <= reach2
			end
			if tool.pace then
				-- Strokes: the tool works through what it reaches a few spots a second, top first.
				-- The allowance builds up only to one stroke, so arriving at a window wipes nothing
				-- at once.
				w.paceBudget += dt * (tool.pace :: number)
				local rooms = if step.surface == "Fixture" then Floors.BY_JOB[step.from or w.def.id] else nil
				local fixtures = if rooms and rooms.fixtures then rooms.fixtures.names else nil
				while w.paceBudget >= 1 do
					-- Windows top first; the blower the nearest leaves first.
					local best, bestScore = nil, -math.huge
					for i = range.first, range.last do
						if canReach(i) then
							local spot = w.spots[i]
							local score = if step.surface == "Window" or step.surface == "Boards"
								then spot.Y
								else -((spot.X - at.X) ^ 2 + (spot.Z - at.Z) ^ 2)
							if
								score > bestScore
								and (fixtures == nil or inSight(w, root.Position, spot, fixtures))
								and not shutOff(spot)
							then
								best, bestScore = i, score
							end
						end
					end
					if not best then
						w.paceBudget = math.min(w.paceBudget, 1)
						break
					end
					w.paceBudget -= 1
					clear(w, best, true)
				end
			end
			local room = if (AS_TAKEN[step.kind] or step.surface == "Car") and w.tools[w.step]
				then canPick(w)
				else math.huge
			for i = if tool.pace then range.last + 1 else range.first, range.last do
				if room < 1 then
					break
				end
				local spot = w.spots[i]
				if spot and not w.cleared[i] and spot.Y - feetY > -below and spot.Y - feetY < above then
					local dx, dz = spot.X - at.X, spot.Z - at.Z
					local d2 = dx * dx + dz * dz
					local through = step.kind == "Trash"
						and d2 <= reach2
						and d2 > step.reach * step.reach
						and wallBetween(w, Vector3.new(at.X, feetY + 1, at.Z), spot)
					if d2 <= reach2 and not through then
						clear(w, i, true)
						room -= 1
					end
				end
				-- A walk's stops count one at a time, in order.
				if step.inOrder and not w.cleared[i] then
					break
				end
			end
		end
		sinceSend += dt
		if sinceSend >= SEND_EVERY and #w.queue > 0 then
			sinceSend = 0
			local count = math.min(#w.queue, MAX_PER_MESSAGE)
			local batch = table.move(w.queue, 1, count, 1, {})
			w.queue = table.move(w.queue, count + 1, #w.queue, 1, {})
			Net.event("JobAction"):FireServer(batch)
		end
	end)
end

return WorkController
