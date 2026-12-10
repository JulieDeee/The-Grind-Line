-- The customers' bodies (Milestone 4A), drawn on this screen. The server writes each resident's
-- plan (ReplicatedStorage.ResidentStates, ResidentService); this works out where they are from it
-- and the server clock every frame, so every player sees them in the same place without anything
-- being sent while they move. Drawing choices below only change how often and how many are drawn
-- on this screen, never where anyone is.
--   * Residents are drawn nearest first, within a distance and up to a count that step down while
--     this screen's frames run slow and back up when they recover (Config/Residents DRAW_LEVELS).
--   * At most one body is built or brought back per frame, so a group coming into view never
--     causes a pause. A body that goes out of range is kept for a while (KEEP_SECONDS) and reused.
--   * Farther residents update less often (NEAR, FAR, MID_RATE, FAR_RATE).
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
local CHOOSE_SECONDS = 0.25 -- how often to re-pick which residents are drawn
local LEVEL_WINDOW = 3 -- seconds of frame times behind each draw-level decision

type Body = {
	id: string,
	def: Residents.Resident,
	state: Configuration,
	plan: Routine.Plan?,
	model: Model?,
	root: BasePart?,
	parkedAt: number?, -- when it was put away (out of range), while kept for reuse
	lift: number, -- from the ground to the root part's center
	tracks: { [string]: AnimationTrack },
	playing: string?,
	near: boolean?, -- whether `playing` was chosen while near (a softened walk keeps its underlay)
	yaw: number?,
	groundY: number?,
	lastX: number?,
	lastZ: number?,
	wait: number, -- seconds since its last update, when it's updated less often
	wanted: boolean, -- picked to be drawn this moment
	distance: number,
	hip: Instance?, -- the joint between the root and the hips, to cancel drift built into an animation
	waist: Instance?, -- the joint between the hips and the chest, to stand them up straighter as they walk
}

local bodies: { [string]: Body } = {}
local container: Folder
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local level = 1 -- index into Residents.DRAW_LEVELS
local frameTimes: { number } = {}
local levelChecked = 0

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

-- Makes this screen's copy of their body: walk-through, untouchable, its own animations. A kept
-- body is simply put back.
local function build(b: Body): boolean
	if b.model then
		b.model.Parent = container
		b.parkedAt, b.playing = nil, nil
		return true
	end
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
	b.model, b.root, b.playing, b.parkedAt = model, root, nil, nil
	return true
end

local function stopAll(b: Body, fade: number?)
	for _, track in b.tracks do
		if track.IsPlaying then
			track:Stop(fade)
		end
	end
	b.playing = nil
end

-- Out of range: put the body away, kept for reuse.
local function park(b: Body)
	stopAll(b, 0)
	if b.model then
		b.model.Parent = nil
	end
	b.parkedAt = os.clock()
	b.groundY = nil
end

-- Let a kept body go.
local function release(b: Body)
	if b.model then
		b.model:Destroy()
	end
	b.model, b.root, b.tracks, b.playing, b.groundY, b.parkedAt = nil, nil, {}, nil, nil, nil
	b.hip, b.waist = nil, nil
end

local function play(b: Body, pose: string, near: boolean)
	local want = if b.tracks[pose] then pose else "Idle"
	if b.playing == want and b.near == near then
		return
	end
	-- A softened walk keeps their standing pose underneath it (Config/Residents walkWeight), up
	-- close; farther away the walk plays alone.
	local blend = if want == "Walk" then b.def.walkWeight else nil
	local underlay = blend ~= nil and near
	for name, track in b.tracks do
		if name ~= want and track.IsPlaying and not (underlay and name == "Idle") then
			track:Stop(FADE)
		end
	end
	local idle = b.tracks.Idle
	if underlay and idle and not idle.IsPlaying then
		idle:Play(FADE)
	end
	local track = b.tracks[want]
	if track then
		-- only a change of distance (not of pose) leaves the main animation running as it is
		if b.playing ~= want or not track.IsPlaying then
			track:Play(FADE, blend or 1)
		end
		local speeds = b.def.animationSpeeds
		if want == "Walk" then
			track:AdjustSpeed(b.def.walkSpeed / b.def.walkAnimationPace)
		elseif speeds and speeds[want] then
			track:AdjustSpeed(speeds[want])
		end
	end
	b.playing, b.near = want, near
end

local function angleTo(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

-- Moves and animates one drawn resident.
local function step(b: Body, dt: number, s: Routine.State)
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
	if b.distance > Residents.FAR and not s.moving then
		-- far off and standing: resting pose, no animation
		if b.playing then
			stopAll(b, FADE)
		end
	else
		play(b, s.pose, b.distance <= Residents.NEAR)
	end
end

-- Steps the draw level down while frames run slow and back up when they're quick again.
local function adjustLevel(dt: number, now: number)
	table.insert(frameTimes, dt)
	if now - levelChecked < LEVEL_WINDOW then
		return
	end
	levelChecked = now
	local sorted = frameTimes
	frameTimes = {}
	if #sorted < 10 then
		return
	end
	table.sort(sorted)
	local median = sorted[math.ceil(#sorted / 2)]
	local levels = Residents.DRAW_LEVELS
	if median > Residents.SLOW_FRAME and level < #levels then
		level += 1
	elseif median < Residents.QUICK_FRAME and level > 1 then
		level -= 1
	end
end

-- Which residents are drawn: the nearest, within this level's distance and count.
local function choose(camera: Vector3, now: number)
	local limits = Residents.DRAW_LEVELS[level]
	local list: { Body } = {}
	for _, b in bodies do
		b.wanted = false
		local plan = b.plan
		if plan then
			local s = Routine.at(plan, now)
			local dx, dz = s.x - camera.X, s.z - camera.Z
			b.distance = math.sqrt(dx * dx + dz * dz)
			if b.distance <= limits.distance then
				table.insert(list, b)
			end
		end
	end
	table.sort(list, function(a, c)
		return a.distance < c.distance
	end)
	for i = 1, math.min(#list, limits.count) do
		list[i].wanted = true
	end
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
		wait = 0,
		wanted = false,
		distance = math.huge,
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
			if upright and waist and walk and walk.IsPlaying and b.parkedAt == nil then
				local joint = waist :: any
				joint.Transform *= CFrame.Angles(math.rad(upright) * walk.WeightCurrent, 0, 0)
			end
		end
	end)
	local chosen = 0
	RunService.PreRender:Connect(function(dt)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local at = camera.CFrame.Position
		local now = Workspace:GetServerTimeNow()
		local clock = os.clock()
		adjustLevel(dt, clock)
		if clock - chosen >= CHOOSE_SECONDS then
			chosen = clock
			choose(at, now)
		end
		local nextUp: Body? = nil
		for _, b in bodies do
			local plan = b.plan
			if not (b.wanted and plan) then
				if b.model and b.parkedAt == nil then
					park(b)
				elseif b.parkedAt and clock - b.parkedAt > Residents.KEEP_SECONDS then
					release(b)
				end
				continue
			end
			if not b.model or b.parkedAt then
				-- waiting to be built or brought back: the nearest goes first, one a frame
				if not nextUp or b.distance < nextUp.distance then
					nextUp = b
				end
				continue
			end
			local s = Routine.at(plan, now)
			local dx, dz = s.x - at.X, s.z - at.Z
			b.distance = math.sqrt(dx * dx + dz * dz)
			local rate = if b.distance <= Residents.NEAR
				then nil
				elseif b.distance <= Residents.FAR then Residents.MID_RATE
				else Residents.FAR_RATE
			b.wait += dt
			if rate and b.wait < 1 / rate then
				continue
			end
			step(b, b.wait, s)
			b.wait = 0
		end
		if nextUp and build(nextUp) then
			nextUp.wait = 0
			step(nextUp, 0, Routine.at(nextUp.plan :: Routine.Plan, now))
		end
	end)
end

return ResidentController
