-- The work at every job site: tall grass, weeds, leaves, flowers, mud. Everyone sees it (the
-- server sends each job's work to all players), and each player's equipment comes from the server
-- (EquipmentService).
--   * Lawn mowing: tall grass over the whole lawn. Grass under the mower is cut short, in light and
--     dark stripes, and the terrain grass blades under it go away (a 4-stud terrain cell at a time,
--     once all the grass on it is cut).
--   * Gardening, in four steps: pull the weeds, rake the leaves, plant flowers in the holes, then
--     water the flowers so they perk up.
--   * Car wash (stand-in until Day 9): mud on the driveway; walk over it to hose it off.
-- Only the current step's spots can be cleared. The client clears spots right away so it feels
-- instant, then tells the server which ones (JobAction). The server checks each one; any it
-- refuses come back and are put back.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Net = require(ReplicatedStorage.Shared.Net)
local Steps = require(ReplicatedStorage.Shared.Util.Steps)

local player = Players.LocalPlayer

local WorkController = {}

local SEND_EVERY = 0.15 -- seconds between JobAction messages
local MAX_PER_MESSAGE = 40 -- matches the server's limit
local KEEP_AFTER = 8 -- seconds a finished lawn or driveway stays done before it's reset
local KEEP_GARDEN = 20 -- a finished garden's flowers stay longer, to be admired
local VOXEL = 4 -- terrain cell size

local TALL = Color3.fromRGB(78, 118, 50)
local STRIPE_LIGHT = Color3.fromRGB(128, 172, 84)
local STRIPE_DARK = Color3.fromRGB(100, 146, 64)
local WEED = Color3.fromRGB(70, 110, 40)
local MUD = Color3.fromRGB(96, 70, 46)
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
local FLOWER_SIZE = 1.35 -- planted flowers grow to this scale

-- Kinds of spot that are on the site from the start (the mess). The others appear when their
-- step starts: the holes to plant in.
local SHOWN_FROM_START = { Grass = true, Weed = true, Leaves = true, Mud = true }

type Work = {
	owner: number, -- user id of the player doing the job
	callId: string,
	jobId: string,
	def: Jobs.JobDef,
	spots: { Vector3 }, -- on the ground (y = ground height)
	ranges: { Steps.Range }, -- which spots belong to each step
	stepOf: { number },
	counts: { number }, -- spots cleared in each step
	step: number, -- the step being worked on (one past the last when all are done)
	built: { [number]: boolean }, -- steps whose spots have been put in the world
	cleared: { [number]: boolean },
	visuals: { [number]: Instance },
	folder: Folder,
	queue: { number },
	-- lawn only: terrain cells and how many uncut spots are on each
	voxelOf: { [number]: string },
	uncutIn: { [string]: number },
	bladesOff: { [string]: Region3 },
}

local works: { [number]: Work } = {} -- every job being worked on, by the worker's user id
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

local function voxelKey(position: Vector3): string
	return `{math.floor(position.X / VOXEL)},{math.floor(position.Z / VOXEL)}`
end

local function voxelRegion(key: string): Region3
	local parts = string.split(key, ",")
	local vx, vz = tonumber(parts[1]) :: number, tonumber(parts[2]) :: number
	return Region3.new(
		Vector3.new(vx * VOXEL, -2 * VOXEL, vz * VOXEL),
		Vector3.new((vx + 1) * VOXEL, VOXEL, (vz + 1) * VOXEL)
	)
end

local function setBlades(w: Work, key: string, on: boolean)
	local terrain = Workspace.Terrain
	if on then
		local region = w.bladesOff[key]
		if region then
			terrain:ReplaceMaterial(region, VOXEL, Enum.Material.LeafyGrass, Enum.Material.Grass)
			w.bladesOff[key] = nil
		end
	elseif not w.bladesOff[key] then
		local region = voxelRegion(key)
		terrain:ReplaceMaterial(region, VOXEL, Enum.Material.Grass, Enum.Material.LeafyGrass)
		w.bladesOff[key] = region
	end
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

-- Spot visuals ------------------------------------------------------------------------------------

local function kindOf(w: Work, index: number): Jobs.Kind
	return w.def.steps[w.stepOf[index]].kind
end

local function makeWeed(w: Work, spot: Vector3): Model
	local weed = Instance.new("Model")
	local base = CFrame.new(spot) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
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
	for n = 1, 8 do
		local angle = random:NextNumber(0, math.pi * 2)
		local r = random:NextNumber(0, 0.8)
		local at = spot + Vector3.new(math.cos(angle) * r, 0.04 + n * 0.03, math.sin(angle) * r)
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

-- A dug hole with a flower in a clay pot waiting beside it: plant it here. (The pot makes the
-- spot easy to see; a hole alone is dark on dark soil.)
local function makeHole(w: Work, spot: Vector3): Model
	local hole = Instance.new("Model")
	disc(hole, 1.1, spot + Vector3.new(0, 0.04, 0), HOLE, Enum.Material.Ground)
	local side = CFrame.new(spot)
		* CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
		* CFrame.new(0.9, 0, 0)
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

-- A flower in a patch of dug soil. Its "Plant" part bends and fades when thirsty (setBloom).
local function makeFlower(w: Work, index: number, spot: Vector3): Model
	local flower = Instance.new("Model")
	flower.Name = "Flower"
	local base = CFrame.new(spot) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local soil = disc(flower, 1.2, spot + Vector3.new(0, 0.04, 0), DUG_SOIL, Enum.Material.Ground)
	soil.Name = "Soil"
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
	flower:SetAttribute("Base", base)
	flower.Parent = w.folder
	return flower
end

-- bloom 0 = thirsty (drooping, faded), 1 = watered (upright, bright). size: how grown it is.
local function setBloom(flower: Model, bloom: number, size: number?)
	local plant = flower:FindFirstChild("Plant") :: Model?
	local base = flower:GetAttribute("Base")
	if not plant or typeof(base) ~= "CFrame" or not flower.Parent then
		return
	end
	if size then
		plant:ScaleTo(math.max(0.05, size))
	end
	plant:PivotTo(base * CFrame.Angles(WILT_TILT * (1 - bloom), 0, 0))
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

-- The flower planted at the spot this watering spot belongs to.
local function flowerFor(w: Work, index: number): Model?
	local s = w.stepOf[index]
	local from = w.def.steps[s].sameSpotsAs
	local planted = from and Steps.matching(w.ranges, index, s, from)
	local visual = planted and w.visuals[planted]
	return if visual and visual:IsA("Model") and visual.Name == "Flower" then visual else nil
end

-- The not-yet-done look of a spot (nil if it has none of its own: watering uses the flower).
local function makeSpot(w: Work, index: number): Instance?
	local spot = w.spots[index]
	local kind = kindOf(w, index)
	if kind == "Grass" then
		local h = random:NextNumber(0.75, 1.1)
		local s = w.def.steps[w.stepOf[index]].cellSize * 1.04
		local shade = random:NextNumber(-0.06, 0.06)
		local color = Color3.new(TALL.R + shade, TALL.G + shade, TALL.B + shade * 0.5)
		return part(
			w.folder,
			Vector3.new(s, h, s),
			CFrame.new(spot + Vector3.new(0, h / 2, 0)),
			color,
			Enum.Material.Grass
		)
	elseif kind == "Weed" then
		return makeWeed(w, spot)
	elseif kind == "Leaves" then
		return makeLeaves(w, spot)
	elseif kind == "Plant" then
		return makeHole(w, spot)
	elseif kind == "Mud" then
		local d = random:NextNumber(1.6, 2.4)
		return disc(
			w.folder,
			d,
			spot + Vector3.new(0, 0.03, 0),
			MUD:Lerp(Color3.fromRGB(70, 50, 34), random:NextNumber(0, 1)),
			Enum.Material.Mud
		)
	end
	return nil
end

local function fadeAway(visual: Instance, rise: number, seconds: number)
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local list = if visual:IsA("BasePart") then { visual } else visual:GetDescendants()
	for _, p in list do
		if p:IsA("BasePart") then
			TweenService:Create(p, info, { Transparency = 1, CFrame = p.CFrame + Vector3.new(0, rise, 0) })
				:Play()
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
	if kind == "Grass" then
		if not visual or not visual:IsA("BasePart") then
			return
		end
		local lane = math.floor(spot.X / w.def.steps[w.stepOf[index]].cellSize + 0.5) % 2
		local h = 0.12
		TweenService:Create(visual, TweenInfo.new(0.12), {
			Size = Vector3.new(visual.Size.X, h, visual.Size.Z),
			CFrame = CFrame.new(spot + Vector3.new(0, h / 2, 0)),
			Color = if lane == 0 then STRIPE_LIGHT else STRIPE_DARK,
		}):Play()
		local key = w.voxelOf[index]
		w.uncutIn[key] -= 1
		if w.uncutIn[key] <= 0 then
			setBlades(w, key, false)
		end
		emit(w.owner, "Deck", "Clippings", 2)
	elseif kind == "Weed" then
		w.visuals[index] = nil
		if visual then
			fadeAway(visual, 1.6, 0.35)
		end
	elseif kind == "Leaves" then
		w.visuals[index] = nil
		if visual then
			scatter(visual)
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
end

-- Moves on to whichever step now needs work, putting its spots out.
local function refreshStep(w: Work)
	w.step = Steps.current(w.ranges, w.counts)
	build(w, w.step)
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
		if flower then
			setBloom(flower, 0)
		end
	else
		local old = w.visuals[index]
		if old then
			old:Destroy()
		end
		w.visuals[index] = makeSpot(w, index)
		if kind == "Grass" then
			local key = w.voxelOf[index]
			w.uncutIn[key] += 1
			setBlades(w, key, true)
		end
	end
	refreshStep(w)
end

-- Start and end ---------------------------------------------------------------------------------

local function cleanup(w: Work, delay: number)
	if works[w.owner] == w then
		works[w.owner] = nil
	end
	task.delay(delay, function()
		for key in w.bladesOff do
			setBlades(w, key, true)
		end
		for _, visual in w.visuals do
			fadeAway(visual, 0, 1)
		end
		task.delay(1.1, function()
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
				table.insert(ranges, { first = r.first, last = r.last, needed = tonumber(r.needed) or 0 })
			end
		end
	end
	if #ranges == 0 then
		ranges[1] = { first = 1, last = spotCount, needed = spotCount }
	end
	return ranges
end

local function begin(owner: number, info: { [string]: any })
	local def = Jobs[info.jobId]
	if not def or type(info.spots) ~= "table" then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "JobWork"
	folder.Parent = Workspace
	local w: Work = {
		owner = owner,
		callId = info.callId,
		jobId = info.jobId,
		def = def,
		spots = {},
		ranges = {},
		stepOf = {},
		counts = {},
		step = 1,
		built = {},
		cleared = {},
		visuals = {},
		folder = folder,
		queue = {},
		voxelOf = {},
		uncutIn = {},
		bladesOff = {},
	}
	local ignore: { Instance } = { folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	for i, spot in info.spots do
		if typeof(spot) == "Vector3" then
			w.spots[i] = Vector3.new(spot.X, groundAt(spot, ignore), spot.Z)
		end
	end
	w.ranges = readRanges(info, #w.spots)
	for s, range in w.ranges do
		w.counts[s] = 0
		for i = range.first, range.last do
			w.stepOf[i] = s
		end
	end
	-- Spots outside every step (shouldn't happen) are dropped.
	for i in w.spots do
		if not w.stepOf[i] or not def.steps[w.stepOf[i]] then
			w.spots[i] = nil
		end
	end
	for i, spot in w.spots do
		if kindOf(w, i) == "Grass" then
			local key = voxelKey(spot)
			w.voxelOf[i] = key
			w.uncutIn[key] = (w.uncutIn[key] or 0) + 1
		end
	end
	for s, step in def.steps do
		if SHOWN_FROM_START[step.kind] then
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
		for _, index in done do
			clear(w, index, false)
		end
	end
	works[owner] = w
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
		local keep = if old.jobId == "Gardening" then KEEP_GARDEN else KEEP_AFTER
		cleanup(old, if finished == true then keep else 0)
	end
	if type(info) == "table" then
		begin(owner, info :: any)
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

	-- Work already going on when this player joined.
	task.spawn(function()
		local ok, list = pcall(function()
			return Net.func("GetWork"):InvokeServer()
		end)
		if ok and type(list) == "table" then
			for owner, info in list do
				local id = tonumber(owner)
				if id and not works[id] then
					onWorkUpdate(id, info, nil)
				end
			end
		end
	end)

	-- Clear what the tool touches; send the list to the server a few times a second.
	local sinceSend = 0
	RunService.Heartbeat:Connect(function(dt)
		local w = works[player.UserId]
		local root = rootPart()
		if not w or not root then
			return
		end
		local step = w.def.steps[w.step]
		local range = w.ranges[w.step]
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
		if step and range then
			local at = (root.CFrame * CFrame.new(0, 0, -step.ahead)).Position
			local feetY = root.Position.Y - 3
			local reach2 = step.reach * step.reach
			for i = range.first, range.last do
				local spot = w.spots[i]
				if spot and not w.cleared[i] and math.abs(spot.Y - feetY) < 4 then
					local dx, dz = spot.X - at.X, spot.Z - at.Z
					if dx * dx + dz * dz <= reach2 then
						clear(w, i, true)
					end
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
