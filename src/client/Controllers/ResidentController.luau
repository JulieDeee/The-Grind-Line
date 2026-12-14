-- The people of Maplewood, drawn on this screen: the customers' bodies (Milestone 4A,
-- Config/Residents) and the neighborhood pedestrians (Milestone 4B, Config/Pedestrians). The
-- server writes each one's plan (ReplicatedStorage.ResidentStates and PedestrianStates;
-- ResidentService, PedestrianService); this works out where they are from it and the server clock
-- every frame, so every player sees them in the same place without anything being sent while they
-- move. Drawing choices below only change how often and how many are drawn on this screen, never
-- where anyone is.
--   * They're drawn nearest first, within a distance and up to a count (customers and pedestrians
--     each have their own) that step down while this screen's frames run slow and back up when
--     they recover (Config/Residents and Config/Pedestrians DRAW_LEVELS).
--   * At most one body is built or brought back per frame, so a group coming into view never
--     causes a pause. A body that goes out of range is kept for a while (KEEP_SECONDS) and reused.
--   * Farther people update less often (NEAR, FAR, MID_RATE, FAR_RATE).
--   * Their body never collides, can't be clicked or hit by tools and raycasts, and doesn't touch
--     anything, so they never block doors, tools, job spots or players.
--   * They stand on whatever ground is under them (walks, steps, the sidewalk), turn smoothly
--     toward where they're going, and play the animation for what they're doing. The walk (or a
--     jogger's run) is played at the pace that keeps their feet from sliding.
--   * Pedestrians step aside around customers and each other when they'd otherwise touch, and a
--     dog walker's dog walks beside them (PedestrianDogs).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LongText = require(ReplicatedStorage.Shared.Util.LongText)
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Pedestrians = require(ReplicatedStorage.Shared.Config.Pedestrians)
local Residents = require(ReplicatedStorage.Shared.Config.Residents)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)
local PedestrianDogs = require(script.Parent.PedestrianDogs)

local ResidentController = {}

local TURN_RATE = 7 -- how quickly they turn toward where they're going (per second)
local MAX_TURN = 3.2 -- radians a second at most, so they never spin round
local FADE = 0.35 -- seconds to blend from one animation to the next
local GROUND_UP, GROUND_DOWN = 3.5, 8 -- the ground ray starts this far above their feet
local CHOOSE_SECONDS = 0.25 -- how often to re-pick who is drawn
local LEVEL_WINDOW = 3 -- seconds of frame times behind each draw-level decision
local STEP_ASIDE_RATE = 4 -- how quickly a pedestrian eases aside (per second)

-- What a body is drawn with: a customer's Config/Residents entry, or a pedestrian's template.
type Def = {
	model: string,
	animations: { [string]: string },
	walkAnimationPace: number,
	runAnimationPace: number?,
	walkWeight: number?,
	walkUpright: number?,
	animationSpeeds: { [string]: number }?,
	sitLift: number?, -- a pedestrian's root above a seat while sitting (Config/Pedestrians)
}

type Group = {
	library: string, -- the folder of body models in ReplicatedStorage
	levels: { { distance: number, count: number } },
}

local RESIDENTS: Group = { library = "Residents", levels = Residents.DRAW_LEVELS }
local PEDESTRIANS: Group = { library = "Pedestrians", levels = Pedestrians.DRAW_LEVELS }

type Body = {
	id: string,
	group: Group,
	def: Def?,
	state: Configuration,
	plan: Routine.Plan?,
	model: Model?,
	root: BasePart?,
	parkedAt: number?, -- when it was put away (out of range), while kept for reuse
	lift: number, -- from the ground to the root part's center
	scale: number,
	tracks: { [string]: AnimationTrack },
	playing: string?,
	near: boolean?, -- whether `playing` was chosen while near (a softened walk keeps its underlay)
	playSpeed: number?,
	yaw: number?,
	groundY: number?,
	lastX: number?,
	lastZ: number?,
	asideX: number, -- a pedestrian's step aside (eased)
	asideZ: number,
	wait: number, -- seconds since its last update, when it's updated less often
	wanted: boolean, -- picked to be drawn this moment
	distance: number,
	hip: Instance?, -- the joint between the root and the hips, to cancel drift built into an animation
	waist: Instance?, -- the joint between the hips and the chest, to stand them up straighter as they walk
	dog: PedestrianDogs.Dog?,
}

local bodies: { [string]: Body } = {}
local container: Folder
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local level = 1 -- index into the DRAW_LEVELS
local frameTimes: { number } = {}
local levelChecked = 0
local here: { [Body]: Routine.State } = {} -- where everyone drawn is this frame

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
	local json = LongText.get(b.state, "Plan") -- (11.4) a StringValue, not an attribute
	if type(json) == "string" then
		local ok, plan = pcall(HttpService.JSONDecode, HttpService, json)
		if ok then
			b.plan = plan
		end
	end
end

-- The ground's height under (x, z), looked for from near `lastY`.
local function groundAt(x: number, z: number, lastY: number?): number
	local from = (lastY or 0) + GROUND_UP
	local hit =
		Workspace:Raycast(Vector3.new(x, from, z), Vector3.new(0, -(GROUND_UP + GROUND_DOWN), 0), rayParams)
	if not hit then
		hit = Workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -20, 0), rayParams)
	end
	return if hit then hit.Position.Y else (lastY or 0)
end

-- Makes this screen's copy of their body: walk-through, untouchable, its own animations. A kept
-- body is simply put back.
local function build(b: Body): boolean
	if b.model then
		b.model.Parent = container
		b.parkedAt, b.playing = nil, nil
		return true
	end
	local def = b.def
	local models = ReplicatedStorage:FindFirstChild(b.group.library)
	local template = def and models and models:FindFirstChild(def.model)
	if not (def and template and template:IsA("Model")) then
		return false
	end
	local model = template:Clone()
	model.Name = b.id
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			-- touches nothing (ResidentService): Roblox turns the torso's collision back on
			d.CollisionGroup = "Residents"
		end
	end
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid) then
		model:Destroy()
		return false
	end
	root.Anchored = true
	if b.scale ~= 1 then
		model:ScaleTo(model:GetScale() * b.scale)
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false
	humanoid.BreakJointsOnDeath = false
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	model.Parent = container
	b.lift = humanoid.HipHeight + root.Size.Y / 2
	b.tracks = {}
	for pose, id in def.animations do
		local anim = Instance.new("Animation")
		anim.AnimationId = id
		local track = animator:LoadAnimation(anim)
		track.Looped = true
		track.Priority = if pose == "Walk" or pose == "Run"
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
	if b.group == PEDESTRIANS then
		b.dog = PedestrianDogs.make(b.state, model, model:FindFirstChild("RightHand") :: BasePart?)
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
	if b.dog then
		b.dog.groundY = nil
	end
end

-- Let a kept body go.
local function release(b: Body)
	if b.dog then
		PedestrianDogs.destroy(b.dog)
		b.dog = nil
	end
	if b.model then
		b.model:Destroy()
	end
	b.model, b.root, b.tracks, b.playing, b.groundY, b.parkedAt = nil, nil, {}, nil, nil, nil
	b.hip, b.waist, b.yaw = nil, nil, nil
end

local function play(b: Body, pose: string, near: boolean, speed: number)
	local def = b.def :: Def
	local want = if b.tracks[pose] then pose elseif pose == "Run" and b.tracks.Walk then "Walk" else "Idle"
	local track = b.tracks[want]
	if b.playing ~= want or b.near ~= near then
		-- A softened walk keeps their standing pose underneath it (walkWeight), up close; farther
		-- away the walk plays alone.
		local blend = if want == "Walk" then def.walkWeight else nil
		local underlay = blend ~= nil and near
		for name, t in b.tracks do
			if name ~= want and t.IsPlaying and not (underlay and name == "Idle") then
				t:Stop(FADE)
			end
		end
		local idle = b.tracks.Idle
		if underlay and idle and not idle.IsPlaying then
			idle:Play(FADE)
		end
		-- only a change of distance (not of pose) leaves the main animation running as it is
		if track and (b.playing ~= want or not track.IsPlaying) then
			track:Play(FADE, blend or 1)
		end
		b.playing, b.near, b.playSpeed = want, near, nil
	end
	-- the walk (or run) at the pace that keeps their feet from sliding
	local rate
	if want == "Walk" then
		rate = speed / (def.walkAnimationPace * b.scale)
	elseif want == "Run" then
		rate = speed / ((def.runAnimationPace or def.walkAnimationPace) * b.scale)
	else
		local speeds = def.animationSpeeds
		rate = if speeds and speeds[want] then speeds[want] else 1
	end
	if track and b.playSpeed ~= rate then
		track:AdjustSpeed(rate)
		b.playSpeed = rate
	end
end

local function angleTo(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

-- A pedestrian's step aside: away from any customer or other pedestrian closer than
-- PERSONAL_SPACE (a customer doesn't move for them; two pedestrians each take half).
local function asideFrom(b: Body, s: Routine.State): (number, number)
	local space = Pedestrians.PERSONAL_SPACE
	local px, pz = 0, 0
	for o, other in here do
		if o == b then
			continue
		end
		local dx, dz = s.x - other.x, s.z - other.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < space then
			if d < 0.05 then
				-- right on top of each other: step to their right
				dx, dz, d = math.cos(s.yaw), -math.sin(s.yaw), 1
			end
			local share = if o.group == PEDESTRIANS then 0.5 else 1
			local push = (space - d) * share / d
			px += dx * push
			pz += dz * push
		end
	end
	return px, pz
end

-- Moves and animates one drawn person.
local function step(b: Body, dt: number, s: Routine.State, now: number)
	local root = b.root :: BasePart
	local x, z = s.x, s.z
	local def = b.def :: Def
	local sitting = s.pose == "Sit" and def.sitLift ~= nil
	if b.group == PEDESTRIANS and not sitting then
		local ax, az = asideFrom(b, s)
		local k = math.min(1, STEP_ASIDE_RATE * dt)
		b.asideX += (ax - b.asideX) * k
		b.asideZ += (az - b.asideZ) * k
		x += b.asideX
		z += b.asideZ
	end
	-- the ground under them, looked up again only when they've moved
	if not b.groundY or b.lastX ~= x or b.lastZ ~= z then
		b.groundY = groundAt(x, z, b.groundY)
		b.lastX, b.lastZ = x, z
	end
	-- turn smoothly toward the way they face
	local yaw = b.yaw or s.yaw
	local turn = angleTo(yaw, s.yaw) * math.min(1, TURN_RATE * dt)
	turn = math.clamp(turn, -MAX_TURN * dt, MAX_TURN * dt)
	yaw += turn
	b.yaw = yaw
	-- sitting: on the seat (the ground found under them is the seat), the backs of the thighs on it
	local lift = if sitting then (def.sitLift :: number) * b.scale else b.lift
	local place = CFrame.new(x, (b.groundY :: number) + lift, z) * CFrame.Angles(0, yaw, 0)
	-- Some animations move the hips forward over the loop and jump back at its end. Take that
	-- sideways and forward movement back out, so the body stays where the routine puts it.
	local hip = b.hip
	if hip then
		local moved = (hip :: any).Transform.Position
		place *= CFrame.new(-moved.X, 0, -moved.Z)
	end
	root.CFrame = place
	if b.distance > Residents.FAR and not s.moving and not sitting then
		-- far off and standing: resting pose, no animation (someone sitting keeps their pose)
		if b.playing then
			stopAll(b, FADE)
		end
	else
		play(b, s.pose, b.distance <= Residents.NEAR, s.speed)
	end
	local dog, plan = b.dog, b.plan
	if dog and plan then
		PedestrianDogs.step(dog, plan, now, dt, groundAt)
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

-- Who is drawn: in each group the nearest, within this level's distance and count. Someone away
-- (a pedestrian who has left the neighborhood for a while) isn't drawn.
local function choose(camera: Vector3, now: number)
	local lists: { [Group]: { Body } } = { [RESIDENTS] = {}, [PEDESTRIANS] = {} }
	for _, b in bodies do
		b.wanted = false
		local plan = b.plan
		if plan and b.def and plan.activity ~= "Away" then
			local s = Routine.at(plan, now)
			local dx, dz = s.x - camera.X, s.z - camera.Z
			b.distance = math.sqrt(dx * dx + dz * dz)
			local limits = b.group.levels[math.min(level, #b.group.levels)]
			if b.distance <= limits.distance then
				table.insert(lists[b.group], b)
			end
		end
	end
	for group, list in lists do
		table.sort(list, function(a, c)
			return a.distance < c.distance
		end)
		local limits = group.levels[math.min(level, #group.levels)]
		for i = 1, math.min(#list, limits.count) do
			list[i].wanted = true
		end
	end
end

local function pedestrianDef(state: Instance): Def?
	local name = state:GetAttribute("Template")
	local t = if type(name) == "string" then Pedestrians.look(name) else nil
	if not t then
		return nil
	end
	return {
		model = t.model,
		animations = Pedestrians.ANIMATIONS,
		walkAnimationPace = t.walkAnimationPace,
		runAnimationPace = t.runAnimationPace,
		walkWeight = t.walkWeight,
		sitLift = t.sitLift,
	}
end

local function add(state: Instance, group: Group)
	if not state:IsA("Configuration") then
		return
	end
	local def: Def?
	if group == RESIDENTS then
		def = Residents.list[state.Name] :: any
		if not def then
			return
		end
	else
		def = pedestrianDef(state)
	end
	local scale = state:GetAttribute("Scale")
	local b: Body = {
		id = state.Name,
		group = group,
		def = def,
		state = state,
		lift = 3,
		scale = if type(scale) == "number" then scale else 1,
		tracks = {},
		asideX = 0,
		asideZ = 0,
		wait = 0,
		wanted = false,
		distance = math.huge,
	}
	bodies[`{group.library}/{state.Name}`] = b
	LongText.onChanged(state, "Plan", function()
		readPlan(b)
	end)
	if group == PEDESTRIANS then
		-- Someone new came in (another body from the library): let the old body go.
		local function redress()
			release(b)
			b.def = pedestrianDef(state)
			local s = state:GetAttribute("Scale")
			b.scale = if type(s) == "number" then s else 1
		end
		state:GetAttributeChangedSignal("Template"):Connect(redress)
		state:GetAttributeChangedSignal("Scale"):Connect(redress)
		state:GetAttributeChangedSignal("DogBreed"):Connect(redress)
	end
end

local function watch(folderName: string, group: Group)
	task.spawn(function()
		local states = ReplicatedStorage:WaitForChild(folderName, 60)
		if not states then
			return
		end
		for _, s in states:GetChildren() do
			add(s, group)
		end
		states.ChildAdded:Connect(function(s)
			add(s, group)
		end)
	end)
end

function ResidentController.Start()
	container = Instance.new("Folder")
	container.Name = "ResidentBodies"
	container.Parent = Workspace
	watch("ResidentStates", RESIDENTS)
	watch("PedestrianStates", PEDESTRIANS)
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
			local def = b.def
			local upright, waist, walk = def and def.walkUpright, b.waist, b.tracks.Walk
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
		-- where everyone drawn is this frame (pedestrians step around them)
		table.clear(here)
		for _, b in bodies do
			if b.wanted and b.plan then
				here[b] = Routine.at(b.plan, now)
			end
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
			local s = here[b]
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
			step(b, b.wait, s, now)
			b.wait = 0
		end
		if nextUp and build(nextUp) then
			nextUp.wait = 0
			step(nextUp, 0, here[nextUp] or Routine.at(nextUp.plan :: Routine.Plan, now), now)
		end
	end)
end

return ResidentController
