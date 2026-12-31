--!strict
-- (Level 15) Rowing, on the rower's own screen (docs/world/NEXT_RIDES_PROPOSAL.md, section 2):
--   * the controls: on a phone the left thumb rows and steers wherever it lands on the left of the screen, and the
--     right thumb looks round; keys and a controller's sticks do the same;
--   * the rowing itself (Util/BoatDrive), checked by the server's BoatService;
--   * the camera: behind the boat, looking the way it goes, over the rower who faces it;
--   * the buoys, which one is next, and the way to it: gold arrows on the water and, when the buoy is out of view, a
--     pointer beside the boat (Util/BoatGuide; Julie, 2026-12-31).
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
local BoatGuide = require(ReplicatedStorage.Shared.Util.BoatGuide)

local BoatController = {}

local player = Players.LocalPlayer
local LAKE = Boats.LAKE
local HANDLING = Boats.HANDLING
local FIT = Boats.FIT
local EFFECTS_RANGE = 220
local STICK = 62 -- how far the thumb moves for full speed
local GOLD = Color3.fromRGB(255, 196, 60)
local ORANGE = Color3.fromRGB(226, 104, 36)
local BAND = Color3.fromRGB(218, 218, 206)

-- What this player is rowing: from the server's "Begin" to its "End".
type Row = {
	model: Model?,
	name: string,
	state: BoatDrive.State,
	turns: { Boats.Turn },
	course: string?, -- its name
	next: number,
	props: Folder,
	buoys: { Model },
	arrow: BillboardGui,
	label: TextLabel,
	words: TextLabel, -- over the middle buoy
	-- the way to the next one
	gates: { BoatGuide.Gate },
	way: BoatGuide.Way?,
	at: number, -- how far along it the boat is
	drawn: number, -- when it was last worked out
	marks: { Model },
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
local pointer: Frame
local pointerArrow: Frame
local pointerWords: TextLabel

-- A pose on the water, looking the way the bow points.
local function frame(p: BoatDrive.Pose): CFrame
	local at = Vector3.new(p.x, LAKE.surface, p.z)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(p.heading), 0, math.sin(p.heading)))
end

----------------------------------------------------------------------------------------------------
-- The buoys
----------------------------------------------------------------------------------------------------
-- The ones on the map if they're there (World's, Workspace.Westbridge.Commons.Rowing.Buoys.Buoy1 to Buoy9), else this screen's own.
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
	part("Body", Enum.PartType.Cylinder, Vector3.new(2.2, 1.5, 1.5), 0.6, ORANGE, true)
	part("Top", Enum.PartType.Ball, Vector3.new(1.5, 1.5, 1.5), 1.7, ORANGE)
	local band = part("Band", Enum.PartType.Cylinder, Vector3.new(0.22, 1.55, 1.55), 1.11, BAND, true)
	band.Material = Enum.Material.Neon
	m.Parent = parent
	return m
end

local function mark(r: Row)
	local turn = r.turns[r.next]
	for i, b in r.buoys do
		local band = b:FindFirstChild("Band")
		if band and band:IsA("BasePart") then
			band.Color = if turn and turn.buoy == i then GOLD else BAND
		end
	end
	r.arrow.Enabled = turn ~= nil
	count.Visible = #r.turns > 0
	r.words.Text = if turn and turn.side == "Any" then `Row past it, then {BoatGuide.after(r.gates, r.next, Boats.PASS, LAKE.start)}` else ""
	r.way = nil -- (the next frame works out the new one)
	local passed = if turn then `Buoy {r.next} of {#r.turns}` else "Finished"
	count.Text = if r.course then `{r.course}\n{passed}` else passed
	if turn then
		r.arrow.Adornee = r.buoys[turn.buoy]:FindFirstChild("Body") :: BasePart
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
-- The way to the next buoy
----------------------------------------------------------------------------------------------------
local MARK_EVERY = 4 -- studs between the arrows on the water
local MARKS = 14 -- at most this many at once
local BOW = 8 -- the first is this far ahead of the boat's middle, clear of its bow
local REDRAW = 0.35 -- seconds: a new way no more often than this

-- One arrow lying on the water, its point the way it's going (its front, -z).
local function chevron(parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = "Way"
	for _, s in { -1, 1 } do
		local p = Instance.new("Part")
		p.Name = "Arm"
		p.Size = Vector3.new(0.65, 0.08, 2.1)
		p.CFrame = CFrame.Angles(0, math.rad(42) * s, 0) * CFrame.new(0, 0, 0.9)
		p.Color = GOLD
		p.Material = Enum.Material.Neon
		p.Transparency = 1
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = m
	end
	m.WorldPivot = CFrame.identity
	m.Parent = parent
	return m
end

-- The arrows stay where they are on the water as the boat comes along them; it gets a new way when it passes a buoy,
-- or has left this one.
local function drawWay(r: Row)
	local s, now = r.state, os.clock()
	local way = r.way
	if way and r.turns[r.next] then
		local at, off = BoatGuide.follow(way, r.at, s)
		r.at = at
		if off and now - r.drawn > REDRAW then
			way = nil
		end
	end
	if not way and r.turns[r.next] then
		way = BoatGuide.way(LAKE, r.gates, r.next, Boats.PASS, LAKE.start, s)
		r.way, r.at, r.drawn = way, 1, now
	end
	local shown = 0
	if way then
		for k = MARK_EVERY, #way.points, MARK_EVERY do
			if k >= r.at + BOW and shown < MARKS then
				shown += 1
				local m, p = r.marks[shown], way.points[k]
				m:PivotTo(frame(p) + Vector3.new(0, 0.12, 0))
				-- a brighter wave runs along them, the way to go; past the buoy they're fainter
				local wave = 0.5 + 0.5 * math.cos((k / 20 - now * 0.9) * 2 * math.pi)
				local clear = 0.22 - 0.2 * wave + (if k > way.gate then 0.35 else 0) -- (any fainter and gold looks green on the water)
				for _, arm in m:GetChildren() do
					(arm :: BasePart).Transparency = clear
				end
			end
		end
	end
	for k = shown + 1, #r.marks do
		for _, arm in r.marks[k]:GetChildren() do
			(arm :: BasePart).Transparency = 1
		end
	end
end

-- The next buoy out of view: a pointer over the boat, moved toward the buoy's side. Its place is Department 12's: clear
-- of the boat, the thumb's stick, "Stop rowing", the buoys' count, the phone and the level and cash.
local function pointOff(r: Row)
	local turn = r.turns[r.next]
	local cam = Workspace.CurrentCamera
	if not turn or not cam then
		pointer.Visible = false
		return
	end
	local b = Boats.BUOYS[turn.buoy]
	local seenAt = cam:WorldToViewportPoint(Vector3.new(b.x, LAKE.surface + 1.5, b.z))
	local size = cam.ViewportSize
	-- (a little margin either way, so it doesn't blink at the edge)
	local edge = size.X * (if pointer.Visible then 0.1 else 0.04)
	pointer.Visible = seenAt.Z <= 0 or seenAt.X < edge or seenAt.X > size.X - edge or seenAt.Y < 0 or seenAt.Y > size.Y
	if not pointer.Visible then
		return
	end
	local ahead = cam.CFrame.LookVector
	local by = BoatGuide.bearing(r.state.x, r.state.z, math.atan2(ahead.Z, ahead.X), b.x, b.z)
	local room = gui.AbsoluteSize
	local a = math.rad(by)
	pointer.Position = UDim2.new(
		0.5,
		math.sin(a) * math.max(0, math.min(room.X * 0.26, 300, room.X / 2 - 250)),
		0.27,
		-math.cos(a) * math.min(room.Y * 0.1, 75)
	)
	pointerArrow.Rotation = by
	pointerWords.Text = if turn.buoy == Boats.MIDDLE then "Yellow buoy" else "Next buoy"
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
		-- (a new thumb always takes over: a phone can lose the end of a touch, and the old one would hold the stick for good)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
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
	local function letGo()
		finger = nil
		rest()
	end
	gui:GetPropertyChangedSignal("Enabled"):Connect(letGo)
	UserInputService.WindowFocusReleased:Connect(letGo)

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
	count.Size = UDim2.fromOffset(130, 44) -- (the course's name, and the buoys)
	count.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	count.BackgroundTransparency = 0.35
	count.TextColor3 = Color3.new(1, 1, 1)
	count.Font = Enum.Font.GothamMedium
	count.TextSize = 15
	count.Visible = false
	count.Parent = gui
	corner(count, UDim.new(0, 8))

	pointer = Instance.new("Frame")
	pointer.Name = "Pointer"
	pointer.AnchorPoint = Vector2.new(0.5, 0.5)
	pointer.Size = UDim2.fromOffset(58, 58)
	pointer.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	pointer.BackgroundTransparency = 0.3
	pointer.Visible = false
	pointer.Parent = gui
	corner(pointer, UDim.new(0.5, 0))
	-- (drawn, a shaft and two arms: a "▲" is small and off its middle on a phone, and the same on all three sides)
	pointerArrow = Instance.new("Frame")
	pointerArrow.Name = "Arrow"
	pointerArrow.Size = UDim2.fromScale(1, 1)
	pointerArrow.BackgroundTransparency = 1
	pointerArrow.Parent = pointer
	for _, bar in { { x = 0, y = 30, long = 32, turn = 0 }, { x = -5.5, y = 19.5, long = 20, turn = 45 }, { x = 5.5, y = 19.5, long = 20, turn = -45 } } do
		local f = Instance.new("Frame")
		f.Name = "Bar"
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, bar.x, 0, bar.y)
		f.Size = UDim2.fromOffset(7, bar.long)
		f.Rotation = bar.turn
		f.BackgroundColor3 = GOLD
		f.BorderSizePixel = 0
		f.Parent = pointerArrow
		corner(f, UDim.new(0.5, 0))
	end
	pointerWords = Instance.new("TextLabel")
	pointerWords.Name = "Words"
	pointerWords.AnchorPoint = Vector2.new(0.5, 0)
	pointerWords.Position = UDim2.new(0.5, 0, 1, 4)
	pointerWords.Size = UDim2.fromOffset(104, 22)
	pointerWords.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	pointerWords.BackgroundTransparency = 0.3
	pointerWords.TextColor3 = Color3.new(1, 1, 1)
	pointerWords.Font = Enum.Font.GothamBold
	pointerWords.TextSize = 14
	pointerWords.Parent = pointer
	corner(pointerWords, UDim.new(0, 8))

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
	-- (World's buoys stay: their bands go back to their own colour)
	r.turns = {}
	mark(r)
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
	local turns: { Boats.Turn }, course: string? = {}, nil
	for _, c in Boats.COURSES do
		if c.id == data.course then
			turns, course = c.turns, c.name
		end
	end
	local props = Instance.new("Folder")
	props.Name = "RowingCourse"
	local onMap: Instance? = Workspace:FindFirstChild("Westbridge")
	for _, name in { "Commons", "Rowing", "Buoys" } do
		onMap = onMap and onMap:FindFirstChild(name)
	end
	local buoys: { Model } = {}
	for i, b in Boats.BUOYS do
		local there = onMap and onMap:FindFirstChild(`Buoy{i}`)
		buoys[i] = if there and there:IsA("Model") and there:FindFirstChild("Body") then there else buoy(props, b.x, b.z)
	end
	props.Parent = Workspace
	local arrow = Instance.new("BillboardGui")
	arrow.Name = "NextBuoy"
	arrow.Size = UDim2.fromOffset(260, 64) -- (the arrow at the bottom, the middle buoy's words over it)
	arrow.SizeOffset = Vector2.new(0, 13 / 64)
	arrow.StudsOffset = Vector3.new(0, 3.2, 0) -- (up the screen: the other offset goes by the part's own way up, and a buoy's body lies on its side)
	arrow.AlwaysOnTop = true
	arrow.ResetOnSpawn = false
	arrow.Parent = player:WaitForChild("PlayerGui")
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.fromScale(0.5, 1)
	label.Size = UDim2.fromOffset(64, 38)
	label.BackgroundTransparency = 1
	label.TextColor3 = GOLD
	label.TextStrokeTransparency = 0.35
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "▼"
	label.Parent = arrow
	local words = Instance.new("TextLabel")
	words.Name = "Words"
	words.Size = UDim2.new(1, 0, 0, 24)
	words.BackgroundTransparency = 1
	words.TextColor3 = Color3.new(1, 1, 1)
	words.TextStrokeTransparency = 0.3
	words.Font = Enum.Font.GothamBold
	words.TextSize = 16
	words.Text = ""
	words.Parent = arrow
	local gates: { BoatGuide.Gate }, marks: { Model } = {}, {}
	for i, turn in turns do
		gates[i] = Boats.gate(turn, turns[i - 1], turns[i + 1])
	end
	if #turns > 0 then
		for i = 1, MARKS do
			marks[i] = chevron(props)
		end
	end
	local r: Row = {
		model = if typeof(data.model) == "Instance" and data.model:IsA("Model") then data.model else nil,
		name = data.name,
		state = BoatDrive.new(LAKE.start),
		turns = turns,
		course = course,
		next = 1,
		props = props,
		buoys = buoys,
		arrow = arrow,
		label = label,
		words = words,
		gates = gates,
		way = nil,
		at = 1,
		drawn = 0,
		marks = marks,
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
type Looks = { phase: number, left: number, right: number, heading: number, turn: number, rock: number, wake: { Trail }?, rower: Model?, body: BoatDrive.Rower?, mid: number, half: number, toMid: number, toHalf: number, back: number }
local seen: { [Model]: Looks } = {}

local function joint(at: Instance?, name: string): Motor6D?
	local m = at and at:FindFirstChild(name)
	return if m and m:IsA("Motor6D") then m else nil
end

-- Two fine pale lines left on the water, one off each corner of the stern, spreading and fading.
local function wakeOf(body: BasePart): { Trail }
	local wake = {}
	for _, s in { -1, 1 } do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(1.05 * s, 0.05, 5.3), Vector3.new(1.3 * s, 0.05, 5.3)
		a.Parent, b.Parent = body, body
		local t = Instance.new("Trail")
		t.Name = "Wake"
		t.Attachment0, t.Attachment1 = a, b
		t.FaceCamera = false
		t.Lifetime = 2
		t.MinLength = 0.5
		t.LightInfluence = 1
		t.Color = ColorSequence.new(Color3.fromRGB(214, 228, 222))
		t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.4, 0.78), NumberSequenceKeypoint.new(1, 1) })
		t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 3) })
		t.Parent = body
		table.insert(wake, t)
	end
	return wake
end

-- The rower's own measurements, from their joints as they sit leaning `back` (nil for a body without them: the oars
-- then swing as drawn).
local function measure(body: BasePart, character: Model, back: number): BoatDrive.Rower?
	local function at(part: string, name: string): Vector3?
		local p = character:FindFirstChild(part)
		local a = p and p:FindFirstChild(name)
		return if a and a:IsA("Attachment") then body.CFrame:PointToObjectSpace(a.WorldPosition) else nil
	end
	local hip = at("HumanoidRootPart", "RootRigAttachment")
	local shoulder, elbow = at("RightUpperArm", "RightShoulderRigAttachment"), at("RightUpperArm", "RightElbowRigAttachment")
	local fore, wrist = at("RightLowerArm", "RightElbowRigAttachment"), at("RightLowerArm", "RightWristRigAttachment")
	local hand, palm = at("RightHand", "RightWristRigAttachment"), at("RightHand", "RightGripAttachment")
	if not (hip and shoulder and elbow and fore and wrist and hand and palm) then
		return nil
	end
	-- (sat up straight again)
	local up, behind = shoulder.Y - hip.Y, hip.Z - shoulder.Z
	return {
		hipY = hip.Y,
		hipZ = hip.Z,
		x = math.abs(shoulder.X),
		y = up * math.cos(back) + behind * math.sin(back),
		z = behind * math.cos(back) - up * math.sin(back),
		arm = (shoulder - elbow).Magnitude + (fore - wrist).Magnitude,
		hand = (hand - palm).Magnitude,
	}
end

local function dress(model: Model, dt: number)
	local root, body = model.PrimaryPart, model:FindFirstChild("Body")
	if not root or not body or not body:IsA("BasePart") then
		return
	end
	local _, yaw = root.CFrame:ToOrientation()
	local l = seen[model]
	if not l then
		l = { phase = 0, left = 0, right = 0, heading = yaw, turn = 0, rock = math.random() * 6, wake = nil, rower = nil, body = nil, mid = 0, half = BoatDrive.SWEEP.half, toMid = 0, toHalf = BoatDrive.SWEEP.half, back = 0 }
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
	local seat = model:FindFirstChild("Seat")
	local humanoid = seat and seat:IsA("Seat") and seat.Occupant
	local rower = humanoid and humanoid.Parent
	if rower ~= l.rower then
		-- (a moment after they sit, so the body is where it stays)
		l.rower = rower :: Model?
		l.body = nil
		if rower then
			task.delay(0.6, function()
				if l.rower == rower and rower.Parent and body.Parent then
					l.body = measure(body, rower :: Model, l.back)
					l.toMid, l.toHalf = BoatDrive.sweep(FIT, l.body)
				end
			end)
		end
	end
	l.mid += (l.toMid - l.mid) * k
	l.half += (l.toHalf - l.half) * k
	if effort > 0.06 then
		l.phase = (l.phase + dt / HANDLING.stroke * (0.45 + 0.55 * effort)) % 1
	end
	l.rock += dt
	local surge = BoatDrive.lean(l.phase) * effort
	local back = BoatDrive.back(surge)
	l.back = back
	for name, pull in { OarLeft = l.left, OarRight = l.right } do
		local m = joint(body, name)
		if m then
			local along, rise = BoatDrive.oar(l.phase, pull)
			local share = math.min(1, math.abs(pull) * 4)
			rise = 0.25 + (rise - 0.25) * share
			local side = if name == "OarLeft" then -1 else 1
			-- the blade's height over the water is the oarlock's less the slope of the oar
			local dip = BoatDrive.dip(FIT, rise)
			local swing = l.mid + l.half * along
			if l.body then
				-- (in a turn the two oars are at different places in the stroke, and the body can only lean one way)
				swing = math.min(swing, BoatDrive.within(FIT, l.body, back, dip))
			end
			-- (the handle toward the stern is the blade toward the bow)
			-- and out of the water the blade turns flat for the way back
			local flat = math.clamp(rise / 0.4, 0, 1) * math.rad(70)
			m.Transform = CFrame.Angles(0, swing * side, 0) * CFrame.Angles(0, 0, -dip * side) * CFrame.Angles(flat, 0, 0)
			local hold = body:FindFirstChild(if side > 0 then "RowHoldLeft" else "RowHoldRight")
			if hold and hold:IsA("Attachment") then
				hold.CFrame = BoatDrive.hold(FIT, side, swing, dip)
			end
		end
	end
	-- the water: a slow rock always, the bow up a little with each pull, and over into a turn
	local rock = joint(root, "Rock")
	if rock then
		rock.Transform = CFrame.new(0, math.sin(l.rock * 1.1) * 0.04, 0)
			* CFrame.Angles(math.rad(math.sin(l.rock * 0.9) * 0.7 + surge * 0.9), 0, math.rad(math.sin(l.rock * 1.3) * 1.1 - l.turn * math.abs(speed) * 0.35))
	end
	-- the rower, from the hips
	local lean = body:FindFirstChild("RowLean")
	if lean and lean:IsA("Attachment") then
		lean.CFrame = CFrame.new(0, FIT.seat.y + 0.2, FIT.seat.z) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(back, 0, 0)
	end
	local wake = l.wake or wakeOf(body)
	l.wake = wake
	for _, t in wake do
		t.Enabled = math.abs(speed) > 2
	end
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

-- Whether this player is on the water now, in a row of their own or in one from the test panel
function BoatController.rowing(): boolean
	return row ~= nil
end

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
		drawWay(r)
		look(r, dt)
		pointOff(r)
	end)
end

return BoatController
