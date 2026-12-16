--!strict
-- Small movements that make Maplewood feel alive, drawn on this screen only (settings in
-- Config/Scenery):
--   * water pouring over the rims of the park fountain's two bowls, with rings spreading where it
--     lands;
--   * a light breeze that the lawn grass bends in, and the trees near you leaning and swaying a
--     little with it (only the nearest ones, so it costs little however many trees there are);
--   * butterflies fluttering over the park's flower beds and now and then settling on a flower;
--   * (12.3) light effects tagged near-only, such as Star Laundry's steam, running only while
--     you're near them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Scenery = require(ReplicatedStorage.Shared.Config.Scenery)
local Trees = require(script.Parent.Trees)

local SceneryController = {}

local random = Random.new()

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

local function cameraPosition(): Vector3
	return Workspace.CurrentCamera.CFrame.Position
end

local function quietPart(name: string, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Parent = parent
	return part
end

-- Fountain ---------------------------------------------------------------------------------------

local WATER = Color3.fromRGB(235, 245, 252)
local STREAK = "rbxasset://textures/particles/smoke_main.dds"
local RING = "rbxasset://textures/particles/explosion01_shockwave_main.dds"

local function buildFountain(folder: Folder): { Beam | ParticleEmitter }
	local cfg = Scenery.Fountain
	local center = Vector3.new(cfg.x, 0, cfg.z)
	local shown: { Beam | ParticleEmitter } = {}
	local streams = quietPart("Streams", folder)
	streams.CFrame = CFrame.new(center)
	for _, fall in cfg.falls do
		-- a ring of thin streams from the rim down to the water below, each with a moving streak
		for i = 1, fall.streams do
			local angle = (i + (if fall.fromRadius > 2 then 0.5 else 0)) / fall.streams * math.pi * 2
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local top = Instance.new("Attachment")
			top.Position = out * fall.fromRadius + Vector3.new(0, fall.fromY, 0)
			top.Parent = streams
			local bottom = Instance.new("Attachment")
			bottom.Position = out * fall.toRadius + Vector3.new(0, fall.toY, 0)
			bottom.Parent = streams
			local beam = Instance.new("Beam")
			beam.Attachment0 = top
			beam.Attachment1 = bottom
			beam.FaceCamera = true
			beam.Width0 = fall.width
			beam.Width1 = fall.width * 1.35
			beam.Texture = STREAK
			beam.TextureMode = Enum.TextureMode.Wrap
			beam.TextureLength = 4
			beam.TextureSpeed = 2.2
			beam.Color = ColorSequence.new(WATER)
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.85, 0.45),
				NumberSequenceKeypoint.new(1, 0.85),
			})
			beam.LightEmission = 0.2
			beam.LightInfluence = 1
			beam.Segments = 4
			beam.Parent = streams
			table.insert(shown, beam)
		end
		-- drops tumbling off the rim, falling under gravity
		local rim = quietPart("Rim", folder)
		rim.Size = Vector3.new(fall.fromRadius * 2, 0.05, fall.fromRadius * 2)
		rim.CFrame = CFrame.new(cfg.x, fall.fromY, cfg.z)
		local drops = Instance.new("ParticleEmitter")
		drops.Texture = STREAK
		drops.Shape = Enum.ParticleEmitterShape.Cylinder
		drops.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		drops.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		drops.Speed = NumberRange.new(0.7, 1.1)
		drops.Acceleration = Vector3.new(0, -30, 0)
		local fallTime = math.sqrt(2 * (fall.fromY - fall.toY) / 30)
		drops.Lifetime = NumberRange.new(fallTime * 0.95, fallTime * 1.05)
		drops.Rate = fall.drops
		drops.Orientation = Enum.ParticleOrientation.VelocityParallel
		drops.Size = NumberSequence.new(fall.dropSize, fall.dropSize * 1.3)
		drops.Squash = NumberSequence.new(-0.6, -1.6)
		drops.Color = ColorSequence.new(Color3.fromRGB(215, 232, 242))
		drops.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.75, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		drops.LightEmission = 0.05
		drops.LightInfluence = 0.9
		drops.Parent = rim
		table.insert(shown, drops)
	end
	-- rings spreading on the water where it lands
	for _, r in cfg.ripples do
		local surface = quietPart("Ripples", folder)
		surface.Size = Vector3.new(r.radius * 2, 0.05, r.radius * 2)
		surface.CFrame = CFrame.new(cfg.x, r.y, cfg.z)
		local rings = Instance.new("ParticleEmitter")
		rings.Texture = RING
		rings.Shape = Enum.ParticleEmitterShape.Cylinder
		rings.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		rings.EmissionDirection = Enum.NormalId.Top
		rings.Speed = NumberRange.new(0.01)
		rings.Lifetime = NumberRange.new(1.1, 1.5)
		rings.Rate = r.rate
		rings.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		rings.Size = NumberSequence.new(0.3, 1.8)
		rings.Color = ColorSequence.new(Color3.fromRGB(230, 245, 255))
		rings.Transparency = NumberSequence.new(0.55, 1)
		rings.LightEmission = 0.1
		rings.Parent = surface
		table.insert(shown, rings)
	end
	return shown
end

local function startFountain(folder: Folder)
	local cfg = Scenery.Fountain
	local shown = buildFountain(folder)
	local where = Vector3.new(cfg.x, 4, cfg.z)
	local visible = true
	-- only drawn while you're near enough to see it
	while true do
		local near = (cameraPosition() - where).Magnitude <= cfg.SHOW_WITHIN
		if near ~= visible then
			visible = near
			for _, effect in shown do
				effect.Enabled = near
			end
		end
		task.wait(0.5)
	end
end

-- Trees ------------------------------------------------------------------------------------------

local function startSway()
	local cfg = Scenery.Sway
	local wind = Vector3.new(cfg.WIND_X, 0, cfg.WIND_Z).Unit
	Workspace.GlobalWind = wind * cfg.BREEZE
	local trees = Trees.all() -- (11.2) the same list, kept up to date as trees stream in and out
	local axis = Vector3.new(wind.Z, 0, -wind.X) -- leaning about this tips the top downwind
	local lean = math.rad(cfg.LEAN)
	local slow, quick = math.pi * 2 / cfg.SLOW, math.pi * 2 / cfg.QUICK
	-- gusts travel through the trees with the wind, each tree a little out of step
	local phase: { [Trees.Tree]: number } = setmetatable({}, { __mode = "k" }) :: any
	local function phaseOf(tree: Trees.Tree): number
		local p = phase[tree]
		if not p then
			p = -tree.base:Dot(wind) / 14 + random:NextNumber(0, 0.6)
			phase[tree] = p
		end
		return p
	end

	local swaying: { Trees.Tree } = {}
	local lastPick = -math.huge
	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}

	-- (11.2, streaming) only trees whose parts are on this screen are moved
	local function present(tree: Trees.Tree): boolean
		local first = tree.parts[1]
		return first ~= nil and first:IsDescendantOf(Workspace)
	end

	local function settle(tree: Trees.Tree)
		if present(tree) then
			Workspace:BulkMoveTo(tree.parts, tree.cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end

	local function pick(now: number)
		lastPick = now
		local from = cameraPosition()
		local near: { { tree: Trees.Tree, d: number } } = {}
		for _, tree in trees do
			local d = (tree.base - from).Magnitude
			if d <= cfg.RANGE and Trees.load(tree) then
				table.insert(near, { tree = tree, d = d })
			end
		end
		table.sort(near, function(a, b)
			return a.d < b.d
		end)
		local chosen: { [Trees.Tree]: boolean } = {}
		local list: { Trees.Tree } = {}
		local count = 0
		for _, n in near do
			if #list >= cfg.MAX_TREES or count + #n.tree.parts > cfg.MAX_PARTS then
				break
			end
			count += #n.tree.parts
			chosen[n.tree] = true
			table.insert(list, n.tree)
		end
		for _, tree in swaying do
			if not chosen[tree] then
				settle(tree) -- back to standing still
			end
		end
		swaying = list
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < 1 / cfg.UPDATES then
			return
		end
		elapsed = 0
		local now = os.clock()
		if now - lastPick > 1 then
			pick(now)
		end
		table.clear(parts)
		table.clear(cframes)
		for _, tree in swaying do
			if not present(tree) then
				continue
			end
			local p = phaseOf(tree)
			local amount = lean
				* (0.55 + 0.3 * math.sin(now * slow + p) + 0.15 * math.sin(now * quick + p * 2.3))
			local turn = CFrame.new(tree.base) * CFrame.fromAxisAngle(axis, amount) * CFrame.new(-tree.base)
			for i, part in tree.parts do
				table.insert(parts, part)
				table.insert(cframes, turn * tree.cframes[i])
			end
		end
		if #parts > 0 then
			Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

-- Butterflies ------------------------------------------------------------------------------------

type Butterfly = {
	model: Model,
	body: BasePart,
	left: BasePart,
	right: BasePart,
	leftOffset: CFrame,
	rightOffset: CFrame,
	bed: Scenery.Bed,
	position: Vector3,
	yaw: number,
	target: Vector3,
	landing: boolean,
	restUntil: number,
	flap: number,
	seed: number,
}

local function startButterflies(folder: Folder)
	local cfg = Scenery.Butterflies
	local store = ReplicatedStorage:WaitForChild("Scenery", 10)
	local template = store and store:FindFirstChild("Butterfly")
	if not (template and template:IsA("Model")) then
		return
	end
	local park = Workspace:FindFirstChild("Park")
	local beds = park and park:FindFirstChild("Beds")
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = if beds then { beds } else {}

	local function aim(b: Butterfly)
		local angle = random:NextNumber(0, math.pi * 2)
		local reach = random:NextNumber(0, cfg.ROAM)
		local x, z = b.bed.x + math.cos(angle) * reach, b.bed.z + math.sin(angle) * reach
		b.landing = false
		if beds and random:NextNumber() < cfg.REST_CHANCE then
			-- settle on a flower: find the top of the planting there
			local hit = Workspace:Raycast(Vector3.new(x, b.bed.y + 3, z), Vector3.new(0, -6, 0), rayParams)
			if hit then
				b.target = hit.Position + Vector3.new(0, 0.05, 0)
				b.landing = true
				return
			end
		end
		b.target = Vector3.new(x, b.bed.y + between(cfg.HEIGHT), z)
	end

	local flock: { Butterfly } = {}
	for _, bed in cfg.beds do
		for _ = 1, bed.count do
			local model = template:Clone()
			model:ScaleTo(random:NextNumber(0.85, 1.1))
			local body = model:FindFirstChild("Body") :: BasePart
			local left = model:FindFirstChild("LeftWing") :: BasePart
			local right = model:FindFirstChild("RightWing") :: BasePart
			local b: Butterfly = {
				model = model,
				body = body,
				left = left,
				right = right,
				leftOffset = body.CFrame:ToObjectSpace(left.CFrame),
				rightOffset = body.CFrame:ToObjectSpace(right.CFrame),
				bed = bed,
				position = Vector3.new(bed.x, bed.y + 1, bed.z),
				yaw = random:NextNumber(0, math.pi * 2),
				target = Vector3.zero,
				landing = false,
				restUntil = 0,
				flap = random:NextNumber(0, 10),
				seed = random:NextNumber(0, 10),
			}
			aim(b)
			table.insert(flock, b)
		end
	end

	local parts: { BasePart } = {}
	local cframes: { CFrame } = {}
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		local from = cameraPosition()
		table.clear(parts)
		table.clear(cframes)
		for _, b in flock do
			local near = (b.position - from).Magnitude <= cfg.SHOW_WITHIN
			if not near then
				if b.model.Parent then
					b.model.Parent = nil
				end
				continue
			end
			if not b.model.Parent then
				b.model.Parent = folder
			end
			local wings: number
			local bob = 0
			if now < b.restUntil then
				-- sitting on a flower, slowly opening and closing its wings
				wings = math.rad(50 + 32 * math.sin(now * 1.6 + b.seed))
			else
				local offset = b.target - b.position
				local distance = offset.Magnitude
				if distance < 0.15 then
					if b.landing then
						b.restUntil = now + between(cfg.REST)
					end
					aim(b)
				else
					local move = offset.Unit * math.min(distance, cfg.SPEED * dt)
					-- a fluttery, wandering line rather than a straight one
					local wander = Vector3.new(math.sin(now * 2.3 + b.seed), 0, math.cos(now * 1.9 + b.seed))
					b.position += move + wander * (0.6 * dt)
					local heading = math.atan2(-offset.X, -offset.Z)
					local turn = (heading - b.yaw + math.pi) % (math.pi * 2) - math.pi
					b.yaw += turn * math.min(1, dt * 5)
				end
				b.flap += dt * cfg.FLAPS * math.pi * 2
				wings = math.rad(10 + 70 * (0.5 + 0.5 * math.sin(b.flap)))
				bob = 0.08 * math.sin(b.flap * 0.5)
			end
			local bodyCf = CFrame.new(b.position + Vector3.new(0, bob, 0)) * CFrame.Angles(0, b.yaw, 0)
			table.insert(parts, b.body)
			table.insert(cframes, bodyCf)
			table.insert(parts, b.left)
			table.insert(cframes, bodyCf * CFrame.Angles(0, 0, -wings) * b.leftOffset)
			table.insert(parts, b.right)
			table.insert(cframes, bodyCf * CFrame.Angles(0, 0, wings) * b.rightOffset)
		end
		if #parts > 0 then
			Workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

-- Effects that run only near you ----------------------------------------------------------------

-- (12.3) Particle emitters tagged NearOnly (Star Laundry's steam plumes) are switched on only while
-- the camera is within SHOW_WITHIN of them, as the fountain is. With streaming they come and go,
-- so the tagged list is read afresh at each check.
local CollectionService = game:GetService("CollectionService")

local function startNearOnly()
	local cfg = Scenery.NearOnly
	while true do
		local from = cameraPosition()
		for _, inst in CollectionService:GetTagged(cfg.TAG) do
			if not inst:IsA("ParticleEmitter") then
				continue
			end
			local emitter = inst :: ParticleEmitter
			local holder = emitter.Parent
			local at: Vector3? = nil
			if holder and holder:IsA("BasePart") then
				at = (holder :: BasePart).Position
			elseif holder and holder:IsA("Attachment") then
				at = (holder :: Attachment).WorldPosition
			end
			if at then
				local near = (at - from).Magnitude <= cfg.SHOW_WITHIN
				if emitter.Enabled ~= near then
					emitter.Enabled = near
				end
			end
		end
		task.wait(cfg.CHECK_EVERY)
	end
end

function SceneryController.Start()
	local folder = Instance.new("Folder")
	folder.Name = "LocalScenery"
	folder.Parent = Workspace
	task.spawn(startFountain, folder)
	task.spawn(startSway)
	task.spawn(startButterflies, folder)
	task.spawn(startNearOnly)
end

return SceneryController
