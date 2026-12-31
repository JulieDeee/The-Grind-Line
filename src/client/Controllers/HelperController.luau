-- (Off; Config/Helper, HelperService) The helpers on this screen. The server makes each one's body and puts the tool in
-- their hands (Workspace.Helpers), and says where they are a few times a second ("At": x, the way they face, z) and what
-- they're doing ("Doing"). This walks them there smoothly, on whatever ground is under them, with the townspeople's
-- own animations. The body is anchored and nothing in it can be touched, so it's never in anyone's way.
--
-- A player's own helper always shows. Others' only within DRAW studs of the camera, like the townspeople.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Helper = require(ReplicatedStorage.Shared.Config.Helper)
local Pedestrians = require(ReplicatedStorage.Shared.Config.Pedestrians)
local HelperWork = require(ReplicatedStorage.Shared.Util.HelperWork)

local HelperController = {}

local DRAW = 160
local TURN_RATE, MAX_TURN = 7, 5 -- as the townspeople's, a little quicker: they turn at the end of every lane
local BLEND = 0.25 -- seconds from one animation to the next
local FADE = 0.6 -- seconds to appear and to go
local EVERY = 0.15 -- how often the server says where they are
local RUN_FROM = 9 -- studs a second
local LAG = 1.5 -- farther behind than this many studs a step: straight there
local ASIDE = 5 -- how quickly they step aside for someone
-- (Looked for from 3.5 studs up, their feet went onto the top of a porch column they brushed past, and on to the roof:
-- Studio, 2026-12-30.)
local STEP_UP = 1.6 -- as high as they step up at a time: a stair, not a railing or a column
local STRIDE = 0.8 -- the ground is looked at this often on the way, so a slow screen loses no stair

type Shown = {
	model: Model,
	root: BasePart,
	humanoid: Humanoid,
	look: Pedestrians.Template?,
	tracks: { [string]: AnimationTrack },
	playing: string?,
	x: number,
	z: number,
	yaw: number,
	toX: number,
	toZ: number,
	toYaw: number,
	speed: number, -- studs a second, to be there by the time the next word comes
	y: number?,
	gx: number, -- where that ground is
	gz: number,
	ax: number, -- off their line, for someone in the way
	az: number,
	alpha: number, -- 0 gone, 1 here
	drawn: number?, -- the alpha it was last drawn with
	parts: { [BasePart]: number }, -- each part and how see-through it is itself
	hip: Instance?,
	own: boolean,
}
local shown: { [Model]: Shown } = {}
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true

local function groundAt(x: number, z: number, near: number): number
	local ignore: { Instance } = {}
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	for _, name in { "Helpers", "ResidentBodies" } do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			table.insert(ignore, folder)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(Vector3.new(x, near + STEP_UP, z), Vector3.new(0, -40, 0), params)
	return if hit then hit.Position.Y else near
end

local function parts(s: Shown)
	for _, d in s.model:GetDescendants() do
		if d:IsA("BasePart") and s.parts[d] == nil then
			s.parts[d] = d.Transparency
			s.drawn = nil
		end
	end
end

local function add(child: Instance)
	if not child:IsA("Model") or shown[child] then
		return
	end
	local root = child:WaitForChild("HumanoidRootPart", 10)
	local humanoid = child:WaitForChild("Humanoid", 10)
	local at = child:GetAttribute("At")
	if
		not (root and root:IsA("BasePart") and humanoid and humanoid:IsA("Humanoid"))
		or typeof(at) ~= "Vector3"
		or child.Parent == nil
	then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local tracks = {}
	for pose, id in Pedestrians.ANIMATIONS do
		if pose == "Walk" or pose == "Run" or pose == "Idle" then
			local animation = Instance.new("Animation")
			animation.AnimationId = id
			local track = animator:LoadAnimation(animation)
			track.Looped = true
			track.Priority = if pose == "Idle"
				then Enum.AnimationPriority.Idle
				else Enum.AnimationPriority.Movement
			tracks[pose] = track
		end
	end
	local hip: Instance? = nil
	for _, joint in child:GetDescendants() do
		if (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) and joint.Name == "Root" then
			hip = joint
		end
	end
	local look = child:GetAttribute("Look")
	local s: Shown = {
		model = child,
		root = root,
		humanoid = humanoid,
		look = Pedestrians.look(if type(look) == "string" then look else Helper.LOOK),
		tracks = tracks,
		x = at.X,
		z = at.Z,
		yaw = at.Y,
		toX = at.X,
		toZ = at.Z,
		toYaw = at.Y,
		speed = 0,
		gx = 0,
		gz = 0,
		ax = 0,
		az = 0,
		alpha = 0,
		parts = {},
		hip = hip,
		own = child:GetAttribute("Owner") == Players.LocalPlayer.UserId,
	}
	shown[child] = s
	parts(s)
	child.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			parts(s) -- (the tool in their hands)
		end
	end)
	child:GetAttributeChangedSignal("At"):Connect(function()
		local to = child:GetAttribute("At")
		if typeof(to) == "Vector3" then
			s.toX, s.toZ, s.toYaw = to.X, to.Z, to.Y
			local d = math.sqrt((s.toX - s.x) ^ 2 + (s.toZ - s.z) ^ 2)
			s.speed = d / (EVERY * 1.25)
			if d > LAG * 8 then
				s.x, s.z = s.toX, s.toZ
			end
		end
	end)
end

local function play(s: Shown, pose: string, speed: number)
	local look = s.look
	if s.playing ~= pose then
		for name, track in s.tracks do
			if name ~= pose and name ~= "Idle" and track.IsPlaying then
				track:Stop(BLEND)
			end
		end
		if s.tracks.Idle and not s.tracks.Idle.IsPlaying then
			s.tracks.Idle:Play(BLEND) -- (always under the walk: their own standing pose softens it)
		end
		local track = s.tracks[pose]
		if track and pose ~= "Idle" then
			track:Play(BLEND, if pose == "Walk" and look then look.walkWeight else 1)
		end
		s.playing = pose
	end
	local track = s.tracks[pose]
	if track and look and pose ~= "Idle" then
		local pace = if pose == "Run" then look.runAnimationPace else look.walkAnimationPace
		track:AdjustSpeed(math.clamp(speed / pace, 0.35, 1.8))
	end
end

-- Everyone they could walk into: the players, and the residents, who stand about on their own lawns.
local people: { { number } } = {}
local function look()
	table.clear(people)
	for _, p in Players:GetPlayers() do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			table.insert(people, { root.Position.X, root.Position.Z })
		end
	end
	local folder = Workspace:FindFirstChild("ResidentBodies")
	for _, body in if folder then folder:GetChildren() else {} do
		local root = body:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			table.insert(people, { root.Position.X, root.Position.Z })
		end
	end
end

local function step(s: Shown, dt: number, camera: Vector3)
	local leaving = s.model:GetAttribute("Doing") == "Leave"
	local near = s.own or (Vector3.new(s.x, camera.Y, s.z) - camera).Magnitude <= DRAW
	local want = if leaving or not near then 0 else 1
	s.alpha += math.clamp(want - s.alpha, -dt / FADE, dt / FADE)
	if s.drawn ~= s.alpha then
		s.drawn = s.alpha
		for part, own in s.parts do
			part.LocalTransparencyModifier = if own >= 1 then 0 else 1 - s.alpha
		end
	end
	local dx, dz = s.toX - s.x, s.toZ - s.z
	local d = math.sqrt(dx * dx + dz * dz)
	local go = math.min(d, s.speed * dt)
	local moving = d > 0.02
	if moving then
		s.x += dx / d * go
		s.z += dz / d * go
	end
	if s.alpha <= 0 and not s.own then
		return
	end
	local ax, az = HelperWork.aside(s.yaw, s.x, s.z, people)
	local ease = math.min(1, ASIDE * dt)
	s.ax += (ax - s.ax) * ease
	s.az += (az - s.az) * ease
	local x, z = s.x + s.ax, s.z + s.az
	if moving or not s.y or math.abs(ax - s.ax) + math.abs(az - s.az) > 0.02 then
		local y = s.y
		if y then
			local gx, gz = s.gx, s.gz
			local strides = math.clamp(math.ceil(math.sqrt((x - gx) ^ 2 + (z - gz) ^ 2) / STRIDE), 1, 12)
			for k = 1, strides do
				y = groundAt(gx + (x - gx) * k / strides, gz + (z - gz) * k / strides, y)
			end
		else
			y = groundAt(x, z, s.root.Position.Y - 3)
		end
		s.y, s.gx, s.gz = y, x, z
	end
	local turn = ((s.toYaw - s.yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, TURN_RATE * dt)
	s.yaw += math.clamp(turn, -MAX_TURN * dt, MAX_TURN * dt)
	local lift = s.humanoid.HipHeight + s.root.Size.Y / 2
	local place = CFrame.new(x, (s.y :: number) + lift, z) * CFrame.Angles(0, s.yaw, 0)
	if s.hip then
		local moved = (s.hip :: any).Transform.Position -- (as ResidentController: no drift from an animation)
		place *= CFrame.new(-moved.X, 0, -moved.Z)
	end
	s.root.CFrame = place
	local speed = if moving then s.speed else 0
	play(s, if speed >= RUN_FROM then "Run" elseif speed > 0.4 then "Walk" else "Idle", speed)
end

function HelperController.Start()
	task.spawn(function()
		local folder = Workspace:WaitForChild("Helpers", 120)
		if not folder then
			return
		end
		folder.ChildAdded:Connect(add)
		folder.ChildRemoved:Connect(function(child)
			shown[child :: any] = nil
		end)
		for _, child in folder:GetChildren() do
			task.spawn(add, child)
		end
		RunService.PreRender:Connect(function(dt)
			local camera = Workspace.CurrentCamera
			if not camera or next(shown) == nil then
				return
			end
			look()
			for _, s in shown do
				step(s, dt, camera.CFrame.Position)
			end
		end)
	end)
end

return HelperController
