-- The customers' bodies (Milestone 4A), drawn on this screen. The server writes each resident's
-- plan (ReplicatedStorage.ResidentStates, ResidentService); this works out where they are from it
-- and the server clock every frame, so every player sees them in the same place without anything
-- being sent while they move.
--   * A resident is only drawn within Config/Residents DRAW_DISTANCE of the camera; farther ones
--     are taken out of the world (kept for when you come back).
--   * Their body never collides, can't be clicked or hit by tools and raycasts, and doesn't touch
--     anything, so they never block doors, tools, job spots or players.
--   * They stand on whatever ground is under them (walks, steps, the sidewalk), turn smoothly
--     toward where they're going, and play the animation for what they're doing. The walk is
--     played at the pace that keeps their feet from sliding.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Residents = require(ReplicatedStorage.Shared.Config.Residents)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)

local ResidentController = {}

local TURN_RATE = 7 -- how quickly they turn toward where they're going (per second)
local MAX_TURN = 3.2 -- radians a second at most, so they never spin round
local FADE = 0.35 -- seconds to blend from one animation to the next
local GROUND_UP, GROUND_DOWN = 3.5, 8 -- the ground ray starts this far above their feet

type Body = {
	id: string,
	def: Residents.Resident,
	state: Configuration,
	plan: Routine.Plan?,
	model: Model?,
	root: BasePart?,
	lift: number, -- from the ground to the root part's center
	tracks: { [string]: AnimationTrack },
	playing: string?,
	yaw: number?,
	groundY: number?,
	lastX: number?,
	lastZ: number?,
	hip: Instance?, -- the joint between the root and the hips, to cancel drift built into an animation
	waist: Instance?, -- the joint between the hips and the chest, to stand them up straighter as they walk
}

local bodies: { [string]: Body } = {}
local container: Folder
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function refreshIgnore()
	local ignore: { Instance } = { container }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	rayParams.FilterDescendantsInstances = ignore
end

local function readPlan(b: Body)
	local json = b.state:GetAttribute("Plan")
	if type(json) == "string" then
		local ok, plan = pcall(HttpService.JSONDecode, HttpService, json)
		if ok then
			b.plan = plan
		end
	end
end

-- Makes this screen's copy of their body: walk-through, untouchable, its own animations.
local function build(b: Body): boolean
	local models = ReplicatedStorage:FindFirstChild("Residents")
	local template = models and models:FindFirstChild(b.def.model)
	if not (template and template:IsA("Model")) then
		return false
	end
	local model = template:Clone()
	model.Name = b.id
	model:SetAttribute("NpcId", b.id)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid) then
		model:Destroy()
		return false
	end
	root.Anchored = true
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false
	humanoid.BreakJointsOnDeath = false
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	model.Parent = container
	b.lift = humanoid.HipHeight + root.Size.Y / 2
	b.tracks = {}
	for pose, id in b.def.animations do
		local anim = Instance.new("Animation")
		anim.AnimationId = id
		local track = animator:LoadAnimation(anim)
		track.Looped = true
		track.Priority = if pose == "Walk"
			then Enum.AnimationPriority.Movement
			else Enum.AnimationPriority.Idle
		b.tracks[pose] = track
	end
	b.hip, b.waist = nil, nil
	for _, j in model:GetDescendants() do
		if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then
			if j.Name == "Root" then
				b.hip = j
			elseif j.Name == "Waist" then
				b.waist = j
			end
		end
	end
	b.model, b.root, b.playing = model, root, nil
	return true
end

local function hide(b: Body)
	if b.model then
		b.model:Destroy()
	end
	b.model, b.root, b.tracks, b.playing, b.groundY = nil, nil, {}, nil, nil
	b.hip, b.waist = nil, nil
end

local function play(b: Body, pose: string)
	local want = if b.tracks[pose] then pose else "Idle"
	if b.playing == want then
		return
	end
	-- A softened walk keeps their standing pose underneath it (Config/Residents walkWeight).
	local blend = if want == "Walk" then b.def.walkWeight else nil
	for name, track in b.tracks do
		if name ~= want and track.IsPlaying and not (blend and name == "Idle") then
			track:Stop(FADE)
		end
	end
	local idle = b.tracks.Idle
	if blend and idle and not idle.IsPlaying then
		idle:Play(FADE)
	end
	local track = b.tracks[want]
	if track then
		track:Play(FADE, blend or 1)
		local speeds = b.def.animationSpeeds
		if want == "Walk" then
			track:AdjustSpeed(b.def.walkSpeed / b.def.walkAnimationPace)
		elseif speeds and speeds[want] then
			track:AdjustSpeed(speeds[want])
		end
	end
	b.playing = want
end

local function angleTo(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

local function step(b: Body, dt: number, camera: Vector3, now: number)
	local plan = b.plan
	if not plan then
		return
	end
	local s = Routine.at(plan, now)
	local dx, dz = s.x - camera.X, s.z - camera.Z
	if dx * dx + dz * dz > Residents.DRAW_DISTANCE ^ 2 then
		if b.model then
			hide(b)
		end
		return
	end
	if not b.model and not build(b) then
		return
	end
	local root = b.root :: BasePart
	-- the ground under them, looked up again only when they've moved
	if not b.groundY or b.lastX ~= s.x or b.lastZ ~= s.z then
		local from = (b.groundY or 0) + GROUND_UP
		local hit = Workspace:Raycast(
			Vector3.new(s.x, from, s.z),
			Vector3.new(0, -(GROUND_UP + GROUND_DOWN), 0),
			rayParams
		)
		if not hit then
			hit = Workspace:Raycast(Vector3.new(s.x, 6, s.z), Vector3.new(0, -20, 0), rayParams)
		end
		b.groundY = if hit then hit.Position.Y else (b.groundY or 0)
		b.lastX, b.lastZ = s.x, s.z
	end
	-- turn smoothly toward the way they face
	local yaw = b.yaw or s.yaw
	local turn = angleTo(yaw, s.yaw) * math.min(1, TURN_RATE * dt)
	turn = math.clamp(turn, -MAX_TURN * dt, MAX_TURN * dt)
	yaw += turn
	b.yaw = yaw
	local place = CFrame.new(s.x, (b.groundY :: number) + b.lift, s.z) * CFrame.Angles(0, yaw, 0)
	-- Some animations move the hips forward over the loop and jump back at its end. Take that
	-- sideways and forward movement back out, so the body stays where the routine puts it.
	local hip = b.hip
	if hip then
		local moved = (hip :: any).Transform.Position
		place *= CFrame.new(-moved.X, 0, -moved.Z)
	end
	root.CFrame = place
	play(b, s.pose)
end

local function add(state: Instance)
	if not state:IsA("Configuration") then
		return
	end
	local def = Residents.list[state.Name]
	if not def then
		return
	end
	local b: Body = {
		id = state.Name,
		def = def,
		state = state,
		lift = 3,
		tracks = {},
	}
	bodies[state.Name] = b
	readPlan(b)
	state:GetAttributeChangedSignal("Plan"):Connect(function()
		readPlan(b)
	end)
end

function ResidentController.Start()
	container = Instance.new("Folder")
	container.Name = "ResidentBodies"
	container.Parent = Workspace
	local states = ReplicatedStorage:WaitForChild("ResidentStates", 60)
	if not states then
		return
	end
	for _, s in states:GetChildren() do
		add(s)
	end
	states.ChildAdded:Connect(add)
	refreshIgnore()
	task.spawn(function()
		while true do
			task.wait(2)
			refreshIgnore()
		end
	end)
	-- After the animations have posed them for this frame: stand them up a little straighter while
	-- they walk, if their walk leans more than suits them (Config/Residents walkUpright).
	RunService.PreSimulation:Connect(function()
		for _, b in bodies do
			local upright, waist, walk = b.def.walkUpright, b.waist, b.tracks.Walk
			if upright and waist and walk and walk.IsPlaying then
				local joint = waist :: any
				joint.Transform *= CFrame.Angles(math.rad(upright) * walk.WeightCurrent, 0, 0)
			end
		end
	end)
	RunService.PreRender:Connect(function(dt)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local at = camera.CFrame.Position
		local now = Workspace:GetServerTimeNow()
		for _, b in bodies do
			step(b, dt, at, now)
		end
	end)
end

return ResidentController
