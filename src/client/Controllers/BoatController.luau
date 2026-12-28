--!strict
-- (Level 15) Rowing, on the rower's own screen (docs/world/NEXT_RIDES_PROPOSAL.md, section 2):
--   * the controls: on a phone the left thumb rows and steers wherever it lands on the left of the screen, and the
--     right thumb looks round; keys and a controller's sticks do the same;
--   * the rowing itself (Util/BoatDrive), checked by the server's BoatService;
--   * the camera: behind the boat, looking the way it goes, over the rower who faces it;
--   * the buoys, and which one is next.
-- And for everyone: every boat near this screen, its oars, its rocking and its rower's back moving with the stroke.
--
-- The bikes (VehicleController), the pickup (DrivingController) and the forklift are separate and unchanged.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Boats = require(ReplicatedStorage.Shared.Config.Boats)
local Net = require(ReplicatedStorage.Shared.Net)
local BoatDrive = require(ReplicatedStorage.Shared.Util.BoatDrive)

local BoatController = {}

local player = Players.LocalPlayer
local LAKE = Boats.LAKE
local HANDLING = Boats.HANDLING
local FIT = Boats.FIT
local EFFECTS_RANGE = 220
local STICK = 62 -- how far the thumb moves for full speed
local GOLD = Color3.fromRGB(255, 196, 60)
local ORANGE = Color3.fromRGB(226, 104, 36)

-- What this player is rowing: from the server's "Begin" to its "End".
type Row = {
	model: Model?,
	name: string,
	state: BoatDrive.State,
	turns: { Boats.Turn },
	next: number,
	props: Folder,
	buoys: { Model },
	arrow: BillboardGui,
	label: TextLabel,
}
local row: Row? = nil

-- input
local context: InputContext
local actions: { [string]: InputAction } = {}
local thumb = Vector2.zero -- x right, y up
local lookYaw, lookPitch, lookIdle = 0, 0, 0
local cameraYaw: number? = nil
local savedTouchControls = true

-- interface
local gui: ScreenGui
local pad: Frame
local ring: Frame
local knob: Frame
local keysHint: TextLabel
local count: TextLabel

-- A pose on the water, looking the way the bow points.
local function frame(p: BoatDrive.Pose): CFrame
	local at = Vector3.new(p.x, LAKE.surface, p.z)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(p.heading), 0, math.sin(p.heading)))
end

----------------------------------------------------------------------------------------------------
-- The buoys
----------------------------------------------------------------------------------------------------
-- The ones on the map if they're there (Workspace.Westbridge.Commons.Lake.Buoys, named 1 to 9), else this screen's own.
local function buoy(parent: Instance, x: number, z: number): Model
	local m = Instance.new("Model")
	m.Name = "Buoy"
	local function part(name: string, shape: Enum.PartType, size: Vector3, y: number, color: Color3, lying: boolean?)
		local p = Instance.new("Part")
		p.Name = name
		p.Shape = shape
		p.Size = size
		p.CFrame = CFrame.new(x, LAKE.surface + y, z) * (if lying then CFrame.Angles(0, 0, math.pi / 2) else CFrame.identity)
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = m
		return p
	end
	part("Float", Enum.PartType.Ball, Vector3.new(1.3, 1.3, 1.3), 0.15, ORANGE)
	part("Band", Enum.PartType.Cylinder, Vector3.new(0.22, 1.33, 1.33), 0.25, Color3.fromRGB(244, 244, 240), true)
	part("Post", Enum.PartType.Cylinder, Vector3.new(0.7, 0.16, 0.16), 1.05, Color3.fromRGB(60, 62, 66), true)
	local lamp = part("Lamp", Enum.PartType.Ball, Vector3.new(0.34, 0.34, 0.34), 1.5, Color3.fromRGB(255, 236, 190))
	lamp.Material = Enum.Material.Neon
	m.Parent = parent
	return m
end

local function mark(r: Row)
	local turn = r.turns[r.next]
	for i, b in r.buoys do
		local lamp = b:FindFirstChild("Lamp")
		if lamp and lamp:IsA("BasePart") then
			lamp.Color = if turn and turn.buoy == i then GOLD else Color3.fromRGB(150, 144, 130)
			lamp.Size = Vector3.one * (if turn and turn.buoy == i then 0.55 else 0.34)
		end
	end
	r.arrow.Enabled = turn ~= nil
	count.Visible = #r.turns > 0
	count.Text = if turn then `Buoy {r.next} of {#r.turns}` else "Finished"
	if turn then
		r.arrow.Adornee = r.buoys[turn.buoy]:FindFirstChild("Float") :: BasePart
	end
end

-- The arrow over the next buoy leans to the side the course passes it on.
local function pointArrow(r: Row)
	local turn = r.turns[r.next]
	local cam = Workspace.CurrentCamera
	if not turn or not cam then
		return
	end
	r.label.Text = "▼"
	if turn.side ~= "Any" then
		local b = Boats.BUOYS[turn.buoy]
		local s = if turn.side == "In" then -1 else 1
		local across = cam.CFrame.RightVector:Dot(Vector3.new(b.outX * s, 0, b.outZ * s))
		if math.abs(across) > 0.35 then
			r.label.Text = if across > 0 then "▼ ›" else "‹ ▼"
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Interface
----------------------------------------------------------------------------------------------------
local function corner(parent: Instance, r: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = r
	c.Parent = parent
end

local function setupGui()
	gui = Instance.new("ScreenGui")
	gui.Name = "BoatControls"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- the left thumb: a stick that comes up under it, wherever it lands in this part of the screen
	pad = Instance.new("Frame")
	pad.Name = "Pad"
	pad.AnchorPoint = Vector2.new(0, 1)
	pad.Position = UDim2.fromScale(0, 1)
	pad.Size = UDim2.fromScale(0.45, 0.68)
	pad.BackgroundTransparency = 1
	pad.Active = true
	pad.Parent = gui
	ring = Instance.new("Frame")
	ring.Name = "Ring"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Size = UDim2.fromOffset(STICK * 2 + 26, STICK * 2 + 26)
	ring.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	ring.BackgroundTransparency = 0.6
	ring.Parent = pad
	corner(ring, UDim.new(0.5, 0))
	local line = Instance.new("UIStroke")
	line.Color = Color3.new(1, 1, 1)
	line.Transparency = 0.6
	line.Thickness = 2
	line.Parent = ring
	knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.5, 0.5)
	knob.Size = UDim2.fromOffset(62, 62)
	knob.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
	knob.BackgroundTransparency = 0.1
	knob.Parent = ring
	corner(knob, UDim.new(0.5, 0))
	local function rest()
		ring.Position = UDim2.new(0, 112, 1, -104)
		knob.Position = UDim2.fromScale(0.5, 0.5)
		ring.BackgroundTransparency = 0.6
		thumb = Vector2.zero
	end
	rest()
	local finger: InputObject? = nil
	local middle = Vector2.zero
	local function same(input: InputObject): boolean
		local f = finger
		return f ~= nil
			and (input == f :: any or (f.UserInputType == Enum.UserInputType.MouseButton1 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1)))
	end
	local function follow(input: InputObject)
		local off = Vector2.new(input.Position.X, input.Position.Y) - middle
		if off.Magnitude > STICK then
			off = off.Unit * STICK
		end
		thumb = Vector2.new(off.X, -off.Y) / STICK
		knob.Position = UDim2.new(0.5, off.X, 0.5, off.Y)
	end
	pad.InputBegan:Connect(function(input)
		if finger or (input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then
			return
		end
		finger = input
		-- (the whole ring stays on the screen, so there's always room to pull back)
		local size, half = pad.AbsoluteSize, STICK + 13
		local at = Vector2.new(input.Position.X, input.Position.Y) - pad.AbsolutePosition
		at = Vector2.new(math.clamp(at.X, half, math.max(half, size.X - half)), math.clamp(at.Y, half, math.max(half, size.Y - half)))
		ring.Position = UDim2.fromOffset(at.X, at.Y)
		ring.BackgroundTransparency = 0.45
		middle = pad.AbsolutePosition + at
		follow(input)
	end)
	UserInputService.InputChanged:Connect(function(input)
		if same(input) then
			follow(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if same(input) then
			finger = nil
			rest()
		end
	end)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		finger = nil
		rest()
	end)

	local stop = Instance.new("TextButton")
	stop.Name = "Stop"
	stop.AnchorPoint = Vector2.new(1, 0)
	stop.Position = UDim2.new(1, -28, 0, 8)
	stop.Size = UDim2.fromOffset(130, 44)
	stop.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	stop.BackgroundTransparency = 0.25
	stop.TextColor3 = Color3.new(1, 1, 1)
	stop.Font = Enum.Font.GothamBold
	stop.TextSize = 17
	stop.Text = "Stop rowing"
	stop.Parent = gui
	corner(stop, UDim.new(0, 10))
	stop.Activated:Connect(function()
		Net.event("BoatAction"):FireServer("Stop")
	end)

	count = Instance.new("TextLabel")
	count.Name = "Count"
	count.AnchorPoint = Vector2.new(1, 0)
	count.Position = UDim2.new(1, -28, 0, 58)
	count.Size = UDim2.fromOffset(130, 30)
	count.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	count.BackgroundTransparency = 0.35
	count.TextColor3 = Color3.new(1, 1, 1)
	count.Font = Enum.Font.GothamMedium
	count.TextSize = 15
	count.Visible = false
	count.Parent = gui
	corner(count, UDim.new(0, 8))

	keysHint = Instance.new("TextLabel")
	keysHint.Name = "Keys"
	keysHint.AnchorPoint = Vector2.new(0.5, 1)
	keysHint.Position = UDim2.new(0.5, 0, 1, -10)
	keysHint.Size = UDim2.fromOffset(560, 24)
	keysHint.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
	keysHint.BackgroundTransparency = 0.4
	keysHint.TextColor3 = Color3.new(1, 1, 1)
	keysHint.Font = Enum.Font.Gotham
	keysHint.TextSize = 14
	keysHint.Parent = gui
	corner(keysHint, UDim.new(0, 8))
end

local function layout()
	local kind = UserInputService.PreferredInput
	pad.Visible = kind == Enum.PreferredInput.Touch
	keysHint.Visible = not pad.Visible
	keysHint.Text = if kind == Enum.PreferredInput.Gamepad
		then "left stick row and steer · right stick look round · B stop rowing"
		else "W row · A D steer · S back · right mouse button look round · F stop rowing"
end

----------------------------------------------------------------------------------------------------
-- Input
----------------------------------------------------------------------------------------------------
local function setupInput()
	local folder = Instance.new("Folder")
	folder.Name = "BoatInputs"
	context = Instance.new("InputContext")
	context.Name = "Boat"
	context.Priority = 2000
	context.Sink = true
	context.Enabled = false
	context.Parent = folder
	local K, T = Enum.KeyCode, Enum.InputActionType
	local function new(name: string, kind: Enum.InputActionType, bindings: { { [string]: any } })
		local a = Instance.new("InputAction")
		a.Name = name
		a.Type = kind
		for _, props in bindings do
			local b = Instance.new("InputBinding")
			for k, v in props do
				(b :: any)[k] = v
			end
			b.Parent = a
		end
		a.Parent = context
		actions[name] = a
	end
	new("Keys", T.Direction2D, { { Up = K.W, Down = K.S, Left = K.A, Right = K.D }, { Up = K.Up, Down = K.Down, Left = K.Left, Right = K.Right } })
	new("Stick", T.Direction2D, { { KeyCode = K.Thumbstick1 } })
	new("Look", T.Direction2D, { { KeyCode = K.Thumbstick2 } })
	new("Stop", T.Bool, { { KeyCode = K.F }, { KeyCode = K.ButtonB } })
	new("Sink", T.Bool, { { KeyCode = K.Space }, { KeyCode = K.ButtonA } }) -- (so jumping doesn't throw the rower out)
	folder.Parent = ReplicatedStorage
	actions.Stop.Pressed:Connect(function()
		if row then
			Net.event("BoatAction"):FireServer("Stop")
		end
	end)
end

local function stateOf(name: string): Vector2
	local s = actions[name]:GetState()
	return if typeof(s) == "Vector2" then s else Vector2.zero
end

----------------------------------------------------------------------------------------------------
-- In and out
----------------------------------------------------------------------------------------------------
local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function finish()
	local r = row
	if not r then
		return
	end
	row = nil
	r.props:Destroy()
	r.arrow:Destroy()
	pcall(player.SetAttribute, player, "DrivingRole", nil)
	context.Enabled = false
	gui.Enabled = false
	local phone = player.PlayerGui:FindFirstChild("Phone")
	GuiService.TouchControlsEnabled = savedTouchControls and not (phone ~= nil and phone:GetAttribute("FullScreen") == true)
	local h = humanoid()
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		cam.CameraSubject = h
	end
end

local function begin(data: any)
	finish()
	local turns: { Boats.Turn } = {}
	for _, c in Boats.COURSES do
		if c.id == data.course then
			turns = c.turns
		end
	end
	local props = Instance.new("Folder")
	props.Name = "RowingCourse"
	local onMap: Instance? = Workspace:FindFirstChild("Westbridge")
	for _, name in { "Commons", "Lake", "Buoys" } do
		onMap = onMap and onMap:FindFirstChild(name)
	end
	local buoys: { Model } = {}
	for i, b in Boats.BUOYS do
		local there = onMap and onMap:FindFirstChild(tostring(i))
		buoys[i] = if there and there:IsA("Model") and there:FindFirstChild("Float") then there else buoy(props, b.x, b.z)
	end
	props.Parent = Workspace
	local arrow = Instance.new("BillboardGui")
	arrow.Name = "NextBuoy"
	arrow.Size = UDim2.fromOffset(64, 38)
	arrow.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
	arrow.AlwaysOnTop = true
	arrow.ResetOnSpawn = false
	arrow.Parent = player:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = GOLD
	label.TextStrokeTransparency = 0.35
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "▼"
	label.Parent = arrow
	local r: Row = {
		model = if typeof(data.model) == "Instance" and data.model:IsA("Model") then data.model else nil,
		name = data.name,
		state = BoatDrive.new(LAKE.start),
		turns = turns,
		next = 1,
		props = props,
		buoys = buoys,
		arrow = arrow,
		label = label,
	}
	row = r
	cameraYaw = nil
	lookYaw, lookPitch, lookIdle = 0, 0, 0
	savedTouchControls = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	context.Enabled = true
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	end
	Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	gui.Enabled = true
	layout()
	mark(r)
	-- (as in the pickup and the forklift: a call that rings shows as a strip clear of the controls)
	pcall(player.SetAttribute, player, "DrivingRole", "Driver")
end

----------------------------------------------------------------------------------------------------
-- Rowing, every physics step
----------------------------------------------------------------------------------------------------
local function rowOn(r: Row, root: BasePart, dt: number)
	local s = r.state
	if root.Anchored then
		return -- (the server is putting it somewhere)
	end
	local keys, stick = stateOf("Keys"), stateOf("Stick")
	local ahead, steer
	if keys.Magnitude > 0.1 then
		ahead, steer = keys.Y, keys.X -- (two keys at once are full speed and full turn)
		ahead, steer = math.sign(math.round(ahead * 2)), math.sign(math.round(steer * 2))
	else
		local v = if thumb.Magnitude > stick.Magnitude then thumb else stick
		ahead, steer = BoatDrive.stick(v.X, v.Y)
	end
	BoatDrive.step(HANDLING, s, { row = ahead, steer = steer }, LAKE, dt)
	local at = frame(s)
	root.CFrame = at
	-- (up just enough that a frame of falling, in physics' steps of 1/240 s, ends level)
	local up = Workspace.Gravity * (dt + 1 / 240) / 2
	root.AssemblyLinearVelocity = at.LookVector * s.speed + Vector3.new(0, up, 0)
	root.AssemblyAngularVelocity = Vector3.new(0, -s.turn, 0)
end

----------------------------------------------------------------------------------------------------
-- The camera
----------------------------------------------------------------------------------------------------
local function look(r: Row, dt: number)
	local cam = Workspace.CurrentCamera
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local s = r.state
	local behind = math.atan2(-math.cos(s.heading), -math.sin(s.heading))
	local yaw = cameraYaw or behind
	yaw += ((behind - yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 2.6)
	cameraYaw = yaw
	local stick = stateOf("Look")
	if stick.Magnitude > 0.1 then
		lookYaw -= stick.X * 2.5 * dt
		lookPitch = math.clamp(lookPitch + stick.Y * 1.5 * dt, -0.5, 0.7)
		lookIdle = 0
	end
	lookIdle += dt
	if lookIdle > 2 then
		lookYaw *= math.max(0, 1 - dt * 2)
		lookPitch *= math.max(0, 1 - dt * 2)
	end
	local turned = yaw + lookYaw
	local at = Vector3.new(s.x, LAKE.surface, s.z)
	local ahead = Vector3.new(math.cos(s.heading), 0, math.sin(s.heading))
	-- (looking round, it turns about the boat instead of what's ahead of it)
	local focus = at + ahead * (5 * math.max(0, math.cos(lookYaw))) + Vector3.new(0, 2.6, 0)
	-- over the water: near the shore it comes in and up, so it's never in the trees or the deck's railing
	local way = Vector3.new(math.sin(turned), 0, math.cos(turned))
	local distance = 14
	while distance > 7 do
		local p = at + way * distance
		if BoatDrive.clearance(LAKE.shore, p.X, p.Z) > 1 then
			break
		end
		distance -= 0.5
	end
	local height = 7 + (14 - distance) * 0.35 + lookPitch * 10
	local from = at + way * distance + Vector3.new(0, math.max(2.5, height), 0)
	local was = cam.CFrame.Position
	-- (its height and distance change smoothly)
	if (was - from).Magnitude < 12 then
		from = was:Lerp(from, math.min(1, dt * 9))
	end
	cam.CFrame = CFrame.lookAt(from, focus)
end

----------------------------------------------------------------------------------------------------
-- Every boat near this screen
----------------------------------------------------------------------------------------------------
type Looks = { phase: number, left: number, right: number, heading: number, turn: number, rock: number, wake: Trail? }
local seen: { [Model]: Looks } = {}

local function joint(at: Instance?, name: string): Motor6D?
	local m = at and at:FindFirstChild(name)
	return if m and m:IsA("Motor6D") then m else nil
end

-- A soft pale line left on the water behind the stern.
local function wakeOf(body: BasePart): Trail
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(-0.9, 0.06, 5.6), Vector3.new(0.9, 0.06, 5.6)
	a.Parent, b.Parent = body, body
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = a, b
	t.FaceCamera = false
	t.Lifetime = 2.2
	t.MinLength = 0.3
	t.LightInfluence = 1
	t.Color = ColorSequence.new(Color3.fromRGB(214, 228, 222))
	t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 1) })
	t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 2.4) })
	t.Parent = body
	return t
end

local function dress(model: Model, dt: number)
	local root, body = model.PrimaryPart, model:FindFirstChild("Body")
	if not root or not body or not body:IsA("BasePart") then
		return
	end
	local _, yaw = root.CFrame:ToOrientation()
	local l = seen[model]
	if not l then
		l = { phase = 0, left = 0, right = 0, heading = yaw, turn = 0, rock = math.random() * 6, wake = nil }
		seen[model] = l
	end
	local r = row
	local mine = r ~= nil and r.model == model
	local speed: number
	if mine and r then
		speed, l.turn = r.state.speed, r.state.turn
	else
		speed = root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector)
		local turned = -((yaw - l.heading + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, 1 / 240)
		l.turn += (turned - l.turn) * math.min(1, dt * 6)
	end
	l.heading = yaw
	if (root.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude > EFFECTS_RANGE then
		return
	end
	-- how hard each oar pulls, and the stroke: quicker the harder; stopped, the blades rest just over the water
	local left, right = BoatDrive.pulls(HANDLING, speed, l.turn)
	local k = math.min(1, dt * 5)
	l.left += (left - l.left) * k
	l.right += (right - l.right) * k
	local effort = math.max(math.abs(l.left), math.abs(l.right))
	if effort > 0.06 then
		l.phase = (l.phase + dt / HANDLING.stroke * (0.45 + 0.55 * effort)) % 1
	end
	l.rock += dt
	for name, pull in { OarLeft = l.left, OarRight = l.right } do
		local m = joint(body, name)
		if m then
			local swing, rise = BoatDrive.oar(l.phase, pull)
			local share = math.min(1, math.abs(pull) * 4)
			rise = 0.25 + (rise - 0.25) * share
			local side = if name == "OarLeft" then -1 else 1
			-- the blade's height over the water is the oarlock's less the slope of the oar
			local dip = math.asin(math.clamp((FIT.lock.y - rise) / FIT.outboard, -0.6, 0.6))
			-- (the handle toward the stern is the blade toward the bow)
			-- and out of the water the blade turns flat for the way back
			local flat = math.clamp(rise / 0.4, 0, 1) * math.rad(70)
			m.Transform = CFrame.Angles(0, swing * side, 0) * CFrame.Angles(0, 0, -dip * side) * CFrame.Angles(flat, 0, 0)
		end
	end
	-- the water: a slow rock always, the bow up a little with each pull, and over into a turn
	local surge = BoatDrive.lean(l.phase) * effort
	local rock = joint(root, "Rock")
	if rock then
		rock.Transform = CFrame.new(0, math.sin(l.rock * 1.1) * 0.04, 0)
			* CFrame.Angles(math.rad(math.sin(l.rock * 0.9) * 0.7 + surge * 0.9), 0, math.rad(math.sin(l.rock * 1.3) * 1.1 - l.turn * math.abs(speed) * 0.35))
	end
	-- the rower's back
	local lean = body:FindFirstChild("RowLean")
	if lean and lean:IsA("Attachment") then
		lean.CFrame = CFrame.new(0, FIT.seat.y + 1.2, FIT.seat.z) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(2 + surge * 20), 0, 0)
	end
	local wake = l.wake or wakeOf(body)
	l.wake = wake
	wake.Enabled = math.abs(speed) > 2
end

----------------------------------------------------------------------------------------------------
-- What the server says
----------------------------------------------------------------------------------------------------
local HEARS: { [string]: (data: any) -> () } = {
	Begin = begin,
	End = finish,
	Move = function(data)
		if row then
			local s = row.state
			s.x, s.z, s.heading, s.speed, s.turn = data.x, data.z, data.heading, 0, 0
		end
	end,
	Next = function(data)
		if row and type(data) == "number" then
			row.next = data
			mark(row)
		end
	end,
}

function BoatController.Start()
	-- (nothing at all runs here until the server has put a first boat out: no controls, no per-frame work. What it sent
	-- meanwhile is kept by the engine and heard once this is listening)
	local folder = Workspace:WaitForChild("RowBoats", math.huge)
	if not folder then
		return
	end
	setupInput()
	setupGui()
	Net.event("BoatUpdate").OnClientEvent:Connect(function(kind: string, data: any)
		local hear = HEARS[kind]
		if hear then
			hear(data)
		end
	end)
	-- (the phone turns the thumbstick back on when it lays itself out: as in the pickup)
	GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(function()
		if row and GuiService.TouchControlsEnabled then
			savedTouchControls = true
			GuiService.TouchControlsEnabled = false
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if row then
			layout()
		end
	end)

	-- the mouse (right button held) and a finger on the open screen look round
	UserInputService.InputChanged:Connect(function(input, processed)
		if processed or not row then
			return
		end
		local byMouse = input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		if byMouse or input.UserInputType == Enum.UserInputType.Touch then
			lookYaw -= input.Delta.X * 0.006
			lookPitch = math.clamp(lookPitch + input.Delta.Y * 0.004, -0.5, 0.7)
			lookIdle = 0
		end
	end)

	RunService.PreSimulation:Connect(function(dt)
		local r = row
		local root = r and r.model and r.model.PrimaryPart
		if r and root then
			rowOn(r, root, math.min(dt, 0.1))
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		for _, model in folder:GetChildren() do
			if model:IsA("Model") then
				dress(model, dt)
			end
		end
		for model in seen do
			if not model.Parent then
				seen[model] = nil
			end
		end
		local r = row
		if not r then
			return
		end
		if not r.model then
			-- (it was still on its way to this screen when the row began)
			local model = folder:FindFirstChild(r.name)
			r.model = if model and model:IsA("Model") then model else nil
		end
		pointArrow(r)
		look(r, dt)
	end)
end

return BoatController
