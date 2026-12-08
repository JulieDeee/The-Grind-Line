-- The work at every job site: tall grass, weeds, mud. Everyone sees it (the server sends each
-- job's work to all players), and each player's equipment comes from the server (EquipmentService).
--   * Lawn mowing: tall grass over the whole lawn. Grass under the mower is cut short, in light and
--     dark stripes, and the terrain grass blades under it go away (a 4-stud terrain cell at a time,
--     once all the grass on it is cut).
--   * Gardening (stand-in until Day 8): weeds on the flower beds; walk up to one to pull it.
--   * Car wash (stand-in until Day 9): mud on the driveway; walk over it to hose it off.
-- The client clears spots right away so it feels instant, then tells the server which ones
-- (JobAction). The server checks each one; any it refuses come back and are put back.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Net = require(ReplicatedStorage.Shared.Net)

local player = Players.LocalPlayer

local WorkController = {}

local SEND_EVERY = 0.15 -- seconds between JobAction messages
local MAX_PER_MESSAGE = 40 -- matches the server's limit
local KEEP_AFTER = 8 -- seconds a finished lawn stays mowed before it grows back
local VOXEL = 4 -- terrain cell size

local TALL = Color3.fromRGB(78, 118, 50)
local STRIPE_LIGHT = Color3.fromRGB(128, 172, 84)
local STRIPE_DARK = Color3.fromRGB(100, 146, 64)
local WEED = Color3.fromRGB(70, 110, 40)
local MUD = Color3.fromRGB(96, 70, 46)

type Work = {
	owner: number, -- user id of the player doing the job
	callId: string,
	jobId: string,
	def: Jobs.JobDef,
	spots: { Vector3 }, -- on the ground (y = ground height)
	cleared: { [number]: boolean },
	visuals: { [number]: BasePart | Model },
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

-- The mower --------------------------------------------------------------------------------------
-- The server puts the mower on the character (EquipmentService) so everyone sees it. Here we only
-- throw grass clippings out of it (for anyone's mower), and make the engine of this player's own
-- mower work harder while they walk.

local function mowerDeck(owner: Player?): BasePart?
	local character = owner and owner.Character
	local equipment = character and character:FindFirstChild("JobEquipment")
	return equipment and equipment:FindFirstChild("Deck") :: BasePart?
end

local function throwClippings(w: Work)
	local deck = mowerDeck(Players:GetPlayerByUserId(w.owner))
	local emitter = deck and deck:FindFirstChild("Clippings") :: ParticleEmitter?
	if emitter then
		emitter:Emit(2)
	end
end

-- Spot visuals --------------------------------------------------------------------------------

local function cellSize(w: Work): number
	return w.def.work.cellSize * 1.04
end

local function makeSpot(w: Work, index: number): BasePart | Model
	local spot = w.spots[index]
	if w.jobId == "LawnMowing" then
		local h = random:NextNumber(0.75, 1.1)
		local s = cellSize(w)
		local shade = random:NextNumber(-0.06, 0.06)
		local color = Color3.new(TALL.R + shade, TALL.G + shade, TALL.B + shade * 0.5)
		return part(
			w.folder,
			Vector3.new(s, h, s),
			CFrame.new(spot + Vector3.new(0, h / 2, 0)),
			color,
			Enum.Material.Grass
		)
	elseif w.jobId == "Gardening" then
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
	else
		local d = random:NextNumber(1.6, 2.4)
		local mud = part(
			w.folder,
			Vector3.new(0.05, d, d),
			CFrame.new(spot + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			MUD:Lerp(Color3.fromRGB(70, 50, 34), random:NextNumber(0, 1)),
			Enum.Material.Mud
		)
		mud.Shape = Enum.PartType.Cylinder
		return mud
	end
end

local function fadeAway(visual: BasePart | Model, rise: number, seconds: number)
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local list = if visual:IsA("Model") then visual:GetChildren() else { visual }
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

-- Shows a spot as done: grass cut into a stripe, a weed pulled, mud washed off.
local function showCleared(w: Work, index: number)
	local visual = w.visuals[index]
	if not visual then
		return
	end
	if w.jobId == "LawnMowing" and visual:IsA("BasePart") then
		local spot = w.spots[index]
		local lane = math.floor(spot.X / w.def.work.cellSize + 0.5) % 2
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
		throwClippings(w)
	elseif w.jobId == "Gardening" then
		w.visuals[index] = nil
		fadeAway(visual, 1.6, 0.35)
	else
		w.visuals[index] = nil
		local mud = visual :: BasePart
		TweenService
			:Create(mud, TweenInfo.new(0.4), { Transparency = 1, Size = mud.Size * Vector3.new(1, 0.3, 0.3) })
			:Play()
		task.delay(0.4, function()
			mud:Destroy()
		end)
	end
end

local function clear(w: Work, index: number, tell: boolean)
	if w.cleared[index] then
		return
	end
	w.cleared[index] = true
	showCleared(w, index)
	if tell then
		table.insert(w.queue, index)
	end
end

-- The server refused a spot: put it back.
local function restore(w: Work, index: number)
	if not w.cleared[index] then
		return
	end
	w.cleared[index] = false
	local old = w.visuals[index]
	if old then
		old:Destroy()
	end
	w.visuals[index] = makeSpot(w, index)
	if w.jobId == "LawnMowing" then
		local key = w.voxelOf[index]
		w.uncutIn[key] += 1
		setBlades(w, key, true)
	end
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
	for i, spot in w.spots do
		w.visuals[i] = makeSpot(w, i)
		if def.id == "LawnMowing" then
			local key = voxelKey(spot)
			w.voxelOf[i] = key
			w.uncutIn[key] = (w.uncutIn[key] or 0) + 1
		end
	end
	if type(info.cleared) == "table" then
		for _, index in info.cleared do
			if type(index) == "number" and w.spots[index] then
				clear(w, index, false)
			end
		end
	end
	works[owner] = w
end

-- The job is finished: everything left is tidied up in a quick sweep.
local function sweep(w: Work)
	local left = {}
	for i in w.spots do
		if not w.cleared[i] then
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
		cleanup(old, if finished == true then KEEP_AFTER else 0)
	end
	if type(info) == "table" then
		begin(owner, info :: any)
	end
end

function WorkController.Start()
	Net.event("WorkUpdate").OnClientEvent:Connect(onWorkUpdate)

	-- Spots the server accepted. This player's own were already cleared on their screen.
	Net.event("WorkCleared").OnClientEvent:Connect(function(owner: unknown, indices: unknown)
		local w = if type(owner) == "number" then works[owner] else nil
		if not w or owner == player.UserId or type(indices) ~= "table" then
			return
		end
		for _, index in indices :: { unknown } do
			if type(index) == "number" and w.spots[index] then
				clear(w, index, false)
			end
		end
	end)

	Net.event("JobProgress").OnClientEvent
		:Connect(function(_cleared: unknown, _needed: unknown, refused: unknown)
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
		local tool = w.def.work
		if w.jobId == "LawnMowing" then
			local deck = mowerDeck(player)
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
		local at = (root.CFrame * CFrame.new(0, 0, -tool.ahead)).Position
		local feetY = root.Position.Y - 3
		for i, spot in w.spots do
			if not w.cleared[i] and math.abs(spot.Y - feetY) < 4 then
				local dx, dz = spot.X - at.X, spot.Z - at.Z
				if dx * dx + dz * dz <= tool.reach * tool.reach then
					clear(w, i, true)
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
