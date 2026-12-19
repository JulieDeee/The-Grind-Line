--!strict
-- Driving (Vehicle Gameplay M1; docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md, sections 2.2, 2.6, 2.7):
--   * the driver's own vehicle: the controls (the Input Action System, and on-screen pedals and a
--     steering slider on touch screens), the driving step (Util/Chassis), the wheels' suspension and
--     grip, the camera;
--   * riding along: a Get out button;
--   * every driven vehicle near this screen: wheels turning and steering, lamps, engine and horn;
--   * the door prompts: "Drive" shows only to the vehicle's owner.
-- The driver's device moves the vehicle (the server gave it control); the server checks it.
-- The bicycle (VehicleController) is separate and unchanged.

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local Net = require(ReplicatedStorage.Shared.Net)
local Chassis = require(ReplicatedStorage.Shared.Util.Chassis)

local DrivingController = {}

local player = Players.LocalPlayer

-- How the wheels hold the body up and grip the road (per wheel: the spring's natural frequency in
-- rad/s and its damping ratio), and the most the grip can change its motion. These are forces the
-- physics engine applies on every one of its steps, so a slow frame doesn't weaken them.
local SPRING_W = 8
local DAMPING = 0.7
local GRIP_ACCEL = 120 -- studs/s²: the most the road's grip can speed it up, slow it or hold it
local YAW_ACCEL = 8 -- rad/s²: the most the turning can change its turn rate
local TURN_TIME = 0.12 -- seconds the turning takes to catch up with the steering
local TILT_RATE = 3 -- rad/s: the most it may roll or pitch (upset protection)
local PEOPLE_SPEED = 30 -- below this it brakes gently for someone right in front
local EFFECTS_RANGE = 250
local SOUND_RANGE = 120

-- one corner: its tyre and hub on joints about the same middle
type Wheel = { joints: { Motor6D }, rest: CFrame, front: boolean, side: number, x: number, spin: number }
type Body = {
	model: Model,
	root: BasePart,
	driven: Vehicles.Driven,
	pivotOffset: CFrame,
	wheels: { Wheel },
	lamps: { BasePart },
	prompts: { ProximityPrompt },
	beam: SpotLight?,
	engine: AudioPlayer?,
	horn: AudioPlayer?,
	steer: number,
	sounding: boolean,
}

local bodies: { [Model]: Body } = {}

-- The driver's own vehicle's physics, made on this screen only while driving: a spring force at each
-- wheel's hub, the road's grip (a velocity constraint, sideways and along, with limited force) and
-- the turning (a limited torque about the up axis).
type Rig = {
	made: { Instance },
	springs: { VectorForce },
	grip: LinearVelocity,
	turn: Torque,
	rearAhead: number, -- how far the centre of mass is ahead of the rear axle's middle
	inertia: number, -- about the up axis
}
local rig: Rig? = nil

-- what this player is doing
local role: string? = nil -- "Driver" | "Passenger"
local current: Body? = nil
local state = Chassis.new()
local status = { speed = 0, limit = 0, gear = "Drive", owned = false, snaps = 0, frameMs = 0, id = "" }
local lastPos: Vector3? = nil
local exiting = false
local manualLights = false
local signal = "" -- "Left" | "Right" | "Hazard" | ""
local signalSince = 0
local sent = { lights = false, brake = false, reverse = false, signal = "" }
local sentAt = 0
-- the wheels' and camera's rays look through the vehicle and every character
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true

-- input
local context: InputContext
local actions: { [string]: InputAction } = {}
local touch = { gas = 0, brake = 0, steer = 0 }
local lookYaw, lookPitch, lookIdle = 0, 0, 0
local camYaw: number? = nil

-- interface
local gui: ScreenGui
local touchPanel: Frame
local keysHint: TextLabel
local gasPedal: TextButton
local brakePedal: TextButton
local buttonRow: Frame
local placeCards: () -> () -- (below: where the notice and ride requests go)
local phoneCheck = 0
local getOutButton: TextButton
local requestCard: Frame
local noticeLabel: TextLabel
local savedTouchControls = true

----------------------------------------------------------------------------------------------------
-- Vehicles near this screen

local function bodyOf(model: Model): Body?
	local existing = bodies[model]
	if existing then
		return existing
	end
	local d = Vehicles.driven(model:GetAttribute("Driven"))
	local root = model.PrimaryPart
	if not d or not root then
		return nil
	end
	local b: Body = {
		model = model,
		root = root,
		driven = d,
		pivotOffset = root.PivotOffset,
		wheels = {},
		lamps = {},
		prompts = {},
		beam = nil,
		engine = nil,
		horn = nil,
		steer = 0,
		sounding = false,
	}
	local wheels = model:FindFirstChild("Wheels")
	if wheels then
		local corners: { [string]: Wheel } = {}
		for _, j in wheels:GetChildren() do
			if j:IsA("Motor6D") then
				local w = corners[j.Name]
				if not w then
					local fresh: Wheel = {
						joints = {},
						rest = j.C0,
						front = j:GetAttribute("Axle") == "Front",
						side = (j:GetAttribute("Side") :: number?) or 1,
						x = 0,
						spin = 0,
					}
					corners[j.Name] = fresh
					table.insert(b.wheels, fresh)
					w = fresh
				end
				table.insert((w :: Wheel).joints, j)
			end
		end
	end
	local lamps = model:FindFirstChild("Lamps")
	if lamps then
		for _, p in lamps:GetChildren() do
			if p:IsA("BasePart") then
				table.insert(b.lamps, p)
			end
		end
	end
	for _, d2 in model:GetDescendants() do
		if d2:IsA("ProximityPrompt") then
			table.insert(b.prompts, d2)
		end
	end
	local beamAt = root:FindFirstChild("Headlights")
	b.beam = beamAt and beamAt:FindFirstChildOfClass("SpotLight")
	bodies[model] = b
	return b
end

local function soundOn(b: Body)
	if b.sounding then
		return
	end
	b.sounding = true
	local function make(asset: string, looping: boolean, volume: number): AudioPlayer
		local p = Instance.new("AudioPlayer")
		p.Asset = asset
		p.Looping = looping
		p.Volume = volume
		p.Parent = b.root
		local emitter = Instance.new("AudioEmitter")
		emitter:SetDistanceAttenuation({ [0] = 1, [SOUND_RANGE * 0.35] = 0.45, [SOUND_RANGE] = 0 })
		emitter.Parent = b.root
		local wire = Instance.new("Wire")
		wire.SourceInstance = p
		wire.TargetInstance = emitter
		wire.Parent = p
		return p
	end
	b.engine = make(b.driven.sounds.engine, true, 0.4)
	b.horn = make(b.driven.sounds.horn, true, 0.8)
	;(b.engine :: AudioPlayer):Play()
end

local function soundOff(b: Body)
	if not b.sounding then
		return
	end
	b.sounding = false
	for _, p in { b.engine, b.horn } do
		if p then
			local emitter = p.Parent and p.Parent:FindFirstChildOfClass("AudioEmitter")
			p:Destroy()
			if emitter then
				emitter:Destroy()
			end
		end
	end
	b.engine, b.horn = nil, nil
end

local function isNight(): boolean
	local t = Lighting.ClockTime
	return t < 6.6 or t > 17.9
end

-- Each lamp from the vehicle's state: lit lamps glow, unlit ones are invisible (the model shows).
local function lampsFor(b: Body, lights: boolean, brake: boolean, reverse: boolean, sig: string, near: boolean)
	local blink = (os.clock() % 0.8) < 0.45
	for _, p in b.lamps do
		local kind = p:GetAttribute("Kind")
		local side = p:GetAttribute("Side")
		local signalling = sig == "Hazard" or (sig == "Left" and side == -1) or (sig == "Right" and side == 1)
		local t = 1
		if kind == "Head" then
			t = if lights then 0.15 else 1
		elseif kind == "Tail" then
			if signalling and blink then
				t = 0
			elseif brake then
				t = if signalling then 1 else 0
			elseif lights then
				t = if signalling then 1 else 0.45
			end
		elseif kind == "Brake" then
			t = if brake then 0 else 1
		elseif kind == "Reverse" then
			t = if reverse then 0.1 else 1
		elseif kind == "Signal" then
			t = if signalling and blink then 0 else 1
		end
		if p.Transparency ~= t then
			p.Transparency = t
		end
	end
	if b.beam then
		b.beam.Enabled = lights and near
	end
end

-- Wheels: spin with the distance driven, steer, and (on the driver's screen) ride the suspension.
local function wheelsFor(b: Body, speed: number, angle: number, dt: number, suspension: boolean)
	local r = b.driven.wheels.radius
	for _, w in b.wheels do
		w.spin = (w.spin + speed * dt / r) % (math.pi * 2)
		local lift = if suspension then math.clamp(w.x, -b.driven.wheels.travel, b.driven.wheels.travel) else 0
		local steer = if w.front then CFrame.Angles(0, -angle, 0) else CFrame.identity
		local t = CFrame.new(0, lift, 0) * steer * CFrame.Angles(-w.spin, 0, 0)
		for _, j in w.joints do
			j.Transform = t
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Input

local function newAction(name: string, kind: Enum.InputActionType, bindings: { { [string]: any } }): InputAction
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
	return a
end

local function axis(name: string): number
	local a = actions[name]
	if not a then
		return 0
	end
	local s = a:GetState()
	if typeof(s) == "number" then
		return s
	elseif typeof(s) == "Vector2" then
		return s.X
	end
	return 0
end

local function setupInput()
	local folder = Instance.new("Folder")
	folder.Name = "DrivingInputs"
	context = Instance.new("InputContext")
	context.Name = "Driving"
	context.Priority = 2000
	context.Sink = true
	context.Enabled = false
	context.Parent = folder
	local K = Enum.KeyCode
	newAction("Gas", Enum.InputActionType.Direction1D, { { KeyCode = K.W }, { KeyCode = K.Up }, { KeyCode = K.ButtonR2 } })
	newAction("Brake", Enum.InputActionType.Direction1D, { { KeyCode = K.S }, { KeyCode = K.Down }, { KeyCode = K.ButtonL2 } })
	newAction("Steer", Enum.InputActionType.Direction2D, {
		{ Left = K.A, Right = K.D },
		{ Left = K.Left, Right = K.Right },
		{ KeyCode = K.Thumbstick1 },
	})
	newAction("Look", Enum.InputActionType.Direction2D, { { KeyCode = K.Thumbstick2 } })
	newAction("Horn", Enum.InputActionType.Bool, { { KeyCode = K.H }, { KeyCode = K.ButtonX } })
	newAction("Lights", Enum.InputActionType.Bool, { { KeyCode = K.L }, { KeyCode = K.DPadUp } })
	newAction("SignalLeft", Enum.InputActionType.Bool, { { KeyCode = K.Q }, { KeyCode = K.DPadLeft } })
	newAction("SignalRight", Enum.InputActionType.Bool, { { KeyCode = K.E }, { KeyCode = K.DPadRight } })
	newAction("Hazard", Enum.InputActionType.Bool, { { KeyCode = K.X }, { KeyCode = K.DPadDown } })
	newAction("Reset", Enum.InputActionType.Bool, { { KeyCode = K.R }, { KeyCode = K.ButtonSelect } })
	newAction("GetOut", Enum.InputActionType.Bool, { { KeyCode = K.F }, { KeyCode = K.ButtonA } })
	-- (keys also sunk while riding along, so jumping doesn't throw a passenger out)
	newAction("Sink", Enum.InputActionType.Bool, { { KeyCode = K.Space }, { KeyCode = K.ButtonB } })
	folder.Parent = ReplicatedStorage
end

----------------------------------------------------------------------------------------------------
-- Interface

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function button(parent: Instance, text: string, size: UDim2, pos: UDim2, anchor: Vector2?): TextButton
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.AnchorPoint = anchor or Vector2.zero
	b.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	b.BackgroundTransparency = 0.25
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 10)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.18, 0)
	pad.PaddingBottom = UDim.new(0.18, 0)
	pad.PaddingLeft = UDim.new(0.1, 0)
	pad.PaddingRight = UDim.new(0.1, 0)
	pad.Parent = b
	return b
end

local function notice(text: string)
	noticeLabel.Text = text
	noticeLabel.Visible = true
	local shown = text
	task.delay(3, function()
		if noticeLabel.Text == shown then
			noticeLabel.Visible = false
		end
	end)
end

-- A pedal held by a finger: 1 while pressed.
local function pedal(b: TextButton, key: "gas" | "brake")
	b.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			touch[key] = 1
		end
	end)
	b.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			touch[key] = 0
		end
	end)
end

local function getOut()
	if role == "Driver" then
		exiting = true
	elseif role == "Passenger" then
		local b = current
		if b and b.root.AssemblyLinearVelocity.Magnitude > 4 then
			notice("Wait until it stops")
			return
		end
		Net.event("DriveAction"):FireServer("GetOut")
	end
end

local function setSignal(which: string)
	signal = if signal == which then "" else which
	signalSince = os.clock()
end

local function setupGui()
	gui = Instance.new("ScreenGui")
	gui.Name = "DriveControls"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- touch: a steering slider at the left thumb, pedals at the right, small buttons above them
	touchPanel = Instance.new("Frame")
	touchPanel.Name = "Touch"
	touchPanel.BackgroundTransparency = 1
	touchPanel.Size = UDim2.fromScale(1, 1)
	touchPanel.Parent = gui

	local slider = Instance.new("Frame")
	slider.Name = "Steer"
	slider.AnchorPoint = Vector2.new(0, 1)
	slider.Position = UDim2.new(0, 28, 1, -36)
	slider.Size = UDim2.fromOffset(250, 84)
	slider.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	slider.BackgroundTransparency = 0.45
	slider.Active = true
	slider.Parent = touchPanel
	corner(slider, 42)
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.5, 0.5)
	knob.Size = UDim2.fromOffset(72, 72)
	knob.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
	knob.BackgroundTransparency = 0.1
	knob.Parent = slider
	corner(knob, 36)
	local steerTouch: InputObject? = nil
	local function follow(input: InputObject)
		local half = slider.AbsoluteSize.X / 2 - 36
		local x = (input.Position.X - (slider.AbsolutePosition.X + slider.AbsoluteSize.X / 2)) / math.max(half, 1)
		touch.steer = math.clamp(x, -1, 1)
		knob.Position = UDim2.new(0.5, touch.steer * half, 0.5, 0)
	end
	slider.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			steerTouch = input
			follow(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if steerTouch and (input == steerTouch or (input.UserInputType == Enum.UserInputType.MouseMovement and steerTouch.UserInputType == Enum.UserInputType.MouseButton1)) then
			follow(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if steerTouch and (input == steerTouch or (input.UserInputType == Enum.UserInputType.MouseButton1 and steerTouch.UserInputType == Enum.UserInputType.MouseButton1)) then
			steerTouch = nil
			touch.steer = 0
			knob.Position = UDim2.fromScale(0.5, 0.5)
		end
	end)

	local gas = button(touchPanel, "Gas", UDim2.fromOffset(96, 132), UDim2.new(1, -28, 1, -36), Vector2.new(1, 1))
	gas.BackgroundColor3 = Color3.fromRGB(40, 120, 60)
	pedal(gas, "gas")
	gasPedal = gas
	local brake = button(touchPanel, "Brake", UDim2.fromOffset(96, 104), UDim2.new(1, -136, 1, -36), Vector2.new(1, 1))
	brake.BackgroundColor3 = Color3.fromRGB(150, 45, 40)
	pedal(brake, "brake")
	brakePedal = brake

	local row = Instance.new("Frame")
	row.Name = "Buttons"
	row.AnchorPoint = Vector2.new(1, 1)
	row.Position = UDim2.new(1, -28, 1, -184)
	row.Size = UDim2.fromOffset(300, 44)
	row.BackgroundTransparency = 1
	row.Parent = touchPanel
	buttonRow = row
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.Padding = UDim.new(0, 6)
	layout.Parent = row
	local small = UDim2.fromOffset(44, 44)
	local left = button(row, "◀", small, UDim2.new())
	left.Activated:Connect(function()
		setSignal("Left")
	end)
	local right = button(row, "▶", small, UDim2.new())
	right.Activated:Connect(function()
		setSignal("Right")
	end)
	local lights = button(row, "Lights", UDim2.fromOffset(60, 44), UDim2.new())
	lights.Activated:Connect(function()
		manualLights = not manualLights
	end)
	local horn = button(row, "Horn", UDim2.fromOffset(56, 44), UDim2.new())
	horn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			Net.event("DriveAction"):FireServer("Horn", true)
		end
	end)
	horn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			Net.event("DriveAction"):FireServer("Horn", false)
		end
	end)
	local reset = button(row, "Reset", UDim2.fromOffset(56, 44), UDim2.new())
	reset.Activated:Connect(function()
		Net.event("DriveAction"):FireServer("Reset")
	end)

	-- everyone: Get out (the top corner, clear of the pedals and buttons on a short phone screen),
	-- and (keyboard and gamepad) the keys
	getOutButton = button(gui, "Get out", UDim2.fromOffset(110, 44), UDim2.new(1, -28, 0, 8), Vector2.new(1, 0))
	getOutButton.Activated:Connect(getOut)
	keysHint = Instance.new("TextLabel")
	keysHint.Name = "Keys"
	keysHint.AnchorPoint = Vector2.new(0.5, 1)
	keysHint.Position = UDim2.new(0.5, 0, 1, -10)
	keysHint.Size = UDim2.fromOffset(720, 24)
	keysHint.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
	keysHint.BackgroundTransparency = 0.4
	keysHint.TextColor3 = Color3.new(1, 1, 1)
	keysHint.Font = Enum.Font.Gotham
	keysHint.TextSize = 14
	keysHint.Parent = gui
	corner(keysHint, 8)

	noticeLabel = Instance.new("TextLabel")
	noticeLabel.Name = "Notice"
	noticeLabel.AnchorPoint = Vector2.new(0.5, 0)
	noticeLabel.Position = UDim2.new(0.5, 0, 0, 96)
	noticeLabel.Size = UDim2.fromOffset(420, 34)
	noticeLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
	noticeLabel.BackgroundTransparency = 0.25
	noticeLabel.TextColor3 = Color3.new(1, 1, 1)
	noticeLabel.Font = Enum.Font.GothamMedium
	noticeLabel.TextSize = 16
	noticeLabel.TextWrapped = true
	noticeLabel.Visible = false
	corner(noticeLabel, 8)
	-- (notices and ride requests live in their own always-on screen: they show when not driving too)
	local noticeGui = Instance.new("ScreenGui")
	noticeGui.Name = "DriveNotices"
	noticeGui.ResetOnSpawn = false
	noticeGui.DisplayOrder = 7
	noticeGui.Parent = gui.Parent
	noticeLabel.Parent = noticeGui

	-- a ride request, on the owner's screen
	requestCard = Instance.new("Frame")
	requestCard.Name = "RideRequest"
	requestCard.AnchorPoint = Vector2.new(0.5, 0)
	requestCard.Position = UDim2.new(0.5, 0, 0, 140)
	requestCard.Size = UDim2.fromOffset(360, 84)
	requestCard.BackgroundColor3 = Color3.fromRGB(24, 26, 30)
	requestCard.BackgroundTransparency = 0.1
	requestCard.Visible = false
	requestCard.Parent = noticeGui
	corner(requestCard, 12)
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(12, 8)
	text.Size = UDim2.new(1, -24, 0, 30)
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Font = Enum.Font.GothamMedium
	text.TextSize = 16
	text.TextWrapped = true
	text.Parent = requestCard
	local yes = button(requestCard, "Allow", UDim2.new(0.5, -18, 0, 36), UDim2.new(0, 12, 1, -8), Vector2.new(0, 1))
	yes.BackgroundColor3 = Color3.fromRGB(40, 120, 60)
	local no = button(requestCard, "Not now", UDim2.new(0.5, -18, 0, 36), UDim2.new(1, -12, 1, -8), Vector2.new(1, 1))
	local asking: number? = nil
	local function answer(ok: boolean)
		if asking then
			Net.event("DriveAction"):FireServer("Answer", asking, ok)
		end
		asking = nil
		requestCard.Visible = false
		placeCards()
	end
	yes.Activated:Connect(function()
		answer(true)
	end)
	no.Activated:Connect(function()
		answer(false)
	end)
	Net.event("DriveUpdate").OnClientEvent:Connect(function(kind: string, data: any)
		if kind == "Request" and type(data) == "table" then
			asking = data.userId
			text.Text = `{data.name} would like a ride`
			requestCard.Visible = true
			placeCards()
			local was = data.userId
			task.delay(25, function()
				if asking == was then
					asking = nil
					requestCard.Visible = false
					placeCards()
				end
			end)
		elseif kind == "Notice" and type(data) == "string" then
			notice(data)
		end
	end)
end

-- The phone's own button sits at the right edge where the jump button was, and is drawn above these
-- controls. On a short screen it lands on the gas pedal, so the pedals move left until it's clear.
local function clearOfPhone()
	local shift = 0
	local phone = player.PlayerGui:FindFirstChild("PhoneButton")
	local holder = phone and phone:FindFirstChild("Holder")
	if phone and phone:IsA("ScreenGui") and phone.Enabled and holder and holder:IsA("GuiObject") and holder.Visible then
		local y = holder.AbsolutePosition.Y -- (measured from the same point as these, inset or not)
		local size = touchPanel.AbsoluteSize
		local top, bottom = size.Y - 36 - gasPedal.AbsoluteSize.Y, size.Y - 36
		local right = size.X - 28
		local left = holder.AbsolutePosition.X
		if y < bottom and y + holder.AbsoluteSize.Y > top and left < right then
			shift = right - left + 8
		end
	end
	gasPedal.Position = UDim2.new(1, -28 - shift, 1, -36)
	brakePedal.Position = UDim2.new(1, -136 - shift, 1, -36)
end

-- The notice and the ride-request card sit top middle. On a phone while driving that's where the
-- buttons and the brake are, so there they move into the clear space between the HUD at the left
-- and the buttons at the right, above the steering slider (and below where the phone rings).
placeCards = function()
	local text = requestCard:FindFirstChild("Text") :: TextLabel
	if touchPanel.Visible and buttonRow then
		local right = buttonRow.AbsolutePosition.X - 8
		local width = math.max(math.min(right - 48, 420), 200)
		local bottom = touchPanel.AbsoluteSize.Y - 126 -- (above the steering slider)
		noticeLabel.AnchorPoint = Vector2.new(1, 0)
		noticeLabel.Size = UDim2.fromOffset(width, 44)
		noticeLabel.TextSize = 14
		requestCard.AnchorPoint = Vector2.new(1, 0)
		if 128 + 84 <= bottom then
			-- room for both: the notice above, the card below it
			noticeLabel.Position = UDim2.fromOffset(right, 78)
			requestCard.Position = UDim2.fromOffset(right, 128)
			requestCard.Size = UDim2.fromOffset(math.min(width, 360), 84)
			text.Position = UDim2.fromOffset(12, 8)
			text.Size = UDim2.new(1, -24, 0, 30)
		else
			-- a short screen (a phone held sideways): a slimmer card on top, and while it shows,
			-- the notice under it
			requestCard.Position = UDim2.fromOffset(right, 78)
			requestCard.Size = UDim2.fromOffset(math.min(width, 360), 70)
			text.Position = UDim2.fromOffset(12, 5)
			text.Size = UDim2.new(1, -24, 0, 20)
			local top = if requestCard.Visible then 78 + 70 + 6 else 78
			noticeLabel.Position = UDim2.fromOffset(right, top)
			noticeLabel.Size = UDim2.fromOffset(width, math.clamp(bottom - top, 30, 44))
		end
	else
		text.Position = UDim2.fromOffset(12, 8)
		text.Size = UDim2.new(1, -24, 0, 30)
		noticeLabel.AnchorPoint = Vector2.new(0.5, 0)
		noticeLabel.Position = UDim2.new(0.5, 0, 0, 96)
		noticeLabel.Size = UDim2.fromOffset(420, 34)
		noticeLabel.TextSize = 16
		requestCard.AnchorPoint = Vector2.new(0.5, 0)
		requestCard.Position = UDim2.new(0.5, 0, 0, 140)
		requestCard.Size = UDim2.fromOffset(360, 84)
	end
end

local function layout()
	local touchScreen = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	touchPanel.Visible = role == "Driver" and touchScreen
	if touchPanel.Visible then
		clearOfPhone()
	end
	placeCards()
	keysHint.Visible = not touchScreen
	if role == "Driver" then
		keysHint.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			then "RT gas · LT brake (hold to reverse) · stick steer · A get out · X horn · D-pad lights and signals"
			else "W gas · S brake (hold to reverse) · A D steer · F get out · H horn · L lights · Q E signals · X hazards · R reset"
	else
		keysHint.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then "A get out" else "F get out"
	end
end

----------------------------------------------------------------------------------------------------
-- Seated and getting out

local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function dropRig()
	local r = rig
	rig = nil
	if r then
		for _, inst in r.made do
			inst:Destroy()
		end
	end
end

local function makeRig(b: Body)
	dropRig()
	local root = b.root
	local d = b.driven
	local pivot = root.CFrame * b.pivotOffset
	local com = root.AssemblyCenterOfMass
	local made: { Instance } = {}
	-- the grip and the turning act at the centre of mass, in the vehicle's own directions
	local at = Instance.new("Attachment")
	at.Name = "DriveGrip"
	at.CFrame = root.CFrame:ToObjectSpace(CFrame.new(com) * pivot.Rotation)
	at.Parent = root
	table.insert(made, at)
	local grip = Instance.new("LinearVelocity")
	grip.Attachment0 = at
	grip.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	grip.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
	grip.ForceLimitsEnabled = true
	grip.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	grip.MaxAxesForce = Vector3.zero
	grip.VectorVelocity = Vector3.zero
	grip.Parent = at
	local turn = Instance.new("Torque")
	turn.Attachment0 = at
	turn.RelativeTo = Enum.ActuatorRelativeTo.World
	turn.Torque = Vector3.zero
	turn.Parent = at
	local springs: { VectorForce } = {}
	for i, w in b.wheels do
		local hub = Instance.new("Attachment")
		hub.Name = "DriveSpring"
		hub.CFrame = w.rest
		hub.Parent = root
		table.insert(made, hub)
		local f = Instance.new("VectorForce")
		f.Attachment0 = hub
		f.RelativeTo = Enum.ActuatorRelativeTo.World
		f.ApplyAtCenterOfMass = false
		f.Force = Vector3.zero
		f.Parent = hub
		springs[i] = f
	end
	local rear = (pivot * CFrame.new(0, 0, d.wheels.rear)).Position
	local m = root.AssemblyMass
	local up = pivot.UpVector
	local ok, alpha = pcall(function()
		return root:TorqueToAngularAcceleration(up)
	end)
	rig = {
		made = made,
		springs = springs,
		grip = grip,
		turn = turn,
		rearAhead = (com - rear):Dot(pivot.LookVector),
		inertia = if ok and typeof(alpha) == "Vector3" and alpha:Dot(up) > 1e-6
			then 1 / alpha:Dot(up)
			else m * (d.length * d.length + (d.sides * 2) ^ 2) / 12,
	}
end

local function begin(kind: string, model: Model)
	local b = bodyOf(model)
	if not b then
		return
	end
	role = kind
	current = b
	state = Chassis.new()
	exiting = false
	manualLights = false
	signal = ""
	lastPos = nil
	status.snaps = 0
	status.id = b.driven.id
	status.limit = b.driven.limit
	context.Enabled = true
	savedTouchControls = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	end
	if kind == "Driver" then
		local filter: { Instance } = { model }
		for _, p in Players:GetPlayers() do
			if p.Character then
				table.insert(filter, p.Character)
			end
		end
		rayParams.FilterDescendantsInstances = filter
		makeRig(b)
		Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		camYaw = nil
		lookYaw, lookPitch = 0, 0
	end
	gui.Enabled = true
	layout()
	-- (the phone rings as a strip at the top while the player drives, clear of the controls.) Set
	-- last and in a pcall: a Player's attributes share 1,024 bytes, and a refused write mid-way
	-- left a driver with no controls (the version 87 regression, 2026-12-19). If it's refused, the
	-- controls still work; only a ringing call opens the phone instead of the strip.
	local set, why = pcall(player.SetAttribute, player, "DrivingRole", kind)
	if not set then
		warn(`DrivingController: the player's DrivingRole wasn't set ({why})`)
	end
end

local function finish()
	if not role then
		return
	end
	role = nil
	pcall(player.SetAttribute, player, "DrivingRole", nil)
	current = nil
	dropRig()
	context.Enabled = false
	touch.gas, touch.brake, touch.steer = 0, 0, 0
	-- (the thumbstick stays off while the full-screen phone is up, as the phone wants)
	local phone = player.PlayerGui:FindFirstChild("Phone")
	GuiService.TouchControlsEnabled = savedTouchControls and not (phone ~= nil and phone:GetAttribute("FullScreen") == true)
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	end
	local camera = Workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Custom
	if h then
		camera.CameraSubject = h
	end
	touchPanel.Visible = false
	placeCards()
	gui.Enabled = false
end

----------------------------------------------------------------------------------------------------
-- The driving step on the driver's screen

local function people(b: Body): { Vector3 }
	local list = {}
	local here = b.root.Position
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if p ~= player and hrp and hrp:IsA("BasePart") and (hrp.Position - here).Magnitude < 40 and not hrp:IsDescendantOf(b.model) then
			local seated = c and c:FindFirstChildOfClass("Humanoid")
			if not (seated and seated.SeatPart and seated.SeatPart:IsDescendantOf(b.model)) then
				table.insert(list, hrp.Position)
			end
		end
	end
	for _, name in { "ResidentBodies", "TrafficBodies" } do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			for _, m in folder:GetChildren() do
				if m:IsA("Model") then
					local p = m:GetPivot().Position
					if (p - here).Magnitude < 40 then
						table.insert(list, p)
					end
				end
			end
		end
	end
	return list
end

local peopleCache: { Vector3 } = {}
local peopleAt = 0

local function drive(b: Body, dt: number)
	local d = b.driven
	local h = d.handling :: Chassis.Handling
	local W = d.wheels
	local root = b.root
	if root.Anchored then
		-- parked by the server (or just stopped by its checks)
		if exiting then
			exiting = false
			Net.event("DriveAction"):FireServer("GetOut")
		end
		return
	end
	local r = rig
	if not r then
		return
	end
	local pivot = root.CFrame * b.pivotOffset

	-- what the pedals and wheel ask for
	local touchScreen = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local input = {
		gas = math.max(axis("Gas"), touch.gas),
		brake = math.max(math.abs(axis("Brake")), touch.brake),
		steer = math.clamp(axis("Steer") + touch.steer, -1, 1),
		touch = touchScreen,
	}
	if exiting then
		-- (2026-12-19) the stop pedal for the gear it's in: in reverse that's the gas
		input.gas, input.brake = Chassis.stopping(state)
	end
	-- gently brake for a person or a bike right in front, at low speed
	local now = os.clock()
	if now - peopleAt > 0.3 then
		peopleAt = now
		peopleCache = people(b)
	end
	if math.abs(state.speed) < PEOPLE_SPEED and math.abs(state.speed) > 0.3 then
		local ahead = d.length / 2 + 3 + math.abs(state.speed) * 0.4
		for _, p in peopleCache do
			local q = pivot:PointToObjectSpace(p)
			local inPath = math.abs(q.X) < d.sides + 1.5
			local front = if state.speed > 0 then (q.Z < -d.length / 2 + 1 and q.Z > -ahead) else (q.Z > d.length / 2 - 1 and q.Z < ahead)
			if inPath and front then
				input.gas = 0
				input.brake = math.max(input.brake, 0.6)
				if state.gear == "Reverse" then
					input.gas, input.brake = 0.6, 0
				end
				break
			end
		end
	end
	-- (on a phone the steering uses the vehicle's touchSteerTime; the slider's curve is in Chassis)
	Chassis.step(h, state, input, dt)

	-- the wheels on the ground: springs hold the body up at its designed height
	local m = root.AssemblyMass
	local g = Workspace.Gravity
	-- each axle carries its own share of the weight (the cab end is heavier), so each wheel's spring
	-- is set for its load and the body rests level
	local ahead = (root.AssemblyCenterOfMass - (pivot * CFrame.new(0, 0, W.rear)).Position):Dot(pivot.LookVector)
	local frontShare = math.clamp(ahead / (W.rear - W.front), 0.2, 0.8)
	local up = pivot.UpVector
	local filter = { b.model }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(filter, p.Character)
		end
	end
	rayParams.FilterDescendantsInstances = filter
	local grounded, normal = 0, Vector3.zero
	for i, w in b.wheels do
		local hub = root.CFrame * w.rest
		local top = hub.Position + up * W.travel
		local hit = Workspace:Raycast(top, -up * (W.travel * 2 + W.radius), rayParams)
		local x = if hit then (W.travel + W.radius) - (hit.Position - top).Magnitude else -W.travel - 0.05
		local xdot = (x - w.x) / dt
		w.x = x
		local force = 0
		if hit then
			grounded += 1
			normal += hit.Normal
			local load = m * (if w.front then frontShare else 1 - frontShare) / 2
			local k = load * SPRING_W * SPRING_W
			local c = 2 * DAMPING * math.sqrt(k * load)
			force = load * g + k * x + c * xdot
			if x > W.travel then
				force += k * 4 * (x - W.travel) -- the bump stop
			end
		end
		local spring = r.springs[i]
		if spring then
			spring.Force = up * math.max(force, 0)
		end
	end

	-- grip: the rear axle goes where the driving step says; the heading turns at its yaw rate
	if grounded > 0 then
		local n = (normal / grounded).Unit
		local look = pivot.LookVector
		local f = look - n * look:Dot(n)
		f = if f.Magnitude > 1e-3 then f.Unit else look
		local yaw = Chassis.yawRate(h, state)
		local axle = (pivot * CFrame.new(0, W.radius, W.rear)).Position
		-- the rear axle's actual speed along the road: a wall or a kerb it can't climb holds it back
		local actual = root:GetVelocityAtPosition(axle):Dot(f)
		if state.speed > 0 and actual < state.speed - 4 then
			state.speed = math.max(actual + 2, 0)
		elseif state.speed < 0 and actual > state.speed + 4 then
			state.speed = math.min(actual - 2, 0)
		end
		local share = math.min(grounded / 4, 1)
		-- (the centre of mass, ahead of the rear axle, swings out to the side of the turn)
		r.grip.VectorVelocity = Vector3.new(yaw * r.rearAhead, 0, -state.speed)
		r.grip.MaxAxesForce = Vector3.new(1, 0, 1) * (m * GRIP_ACCEL * share)
		r.grip.Enabled = true
		local w = root.AssemblyAngularVelocity
		local want = math.clamp((-yaw - w:Dot(n)) / TURN_TIME, -YAW_ACCEL, YAW_ACCEL)
		r.turn.Torque = n * (want * r.inertia * share)
		-- upset protection: no fast rolls or flips
		local tilt = w - n * w:Dot(n)
		if tilt.Magnitude > TILT_RATE then
			root.AssemblyAngularVelocity = w - tilt + tilt.Unit * TILT_RATE
		end
	else
		-- in the air: no grip and no steering
		r.grip.Enabled = false
		r.turn.Torque = Vector3.zero
	end

	-- corrections: the vehicle jumping somewhere this screen didn't drive it
	local p = root.Position
	if lastPos then
		local moved = (p - lastPos).Magnitude
		if moved > root.AssemblyLinearVelocity.Magnitude * dt + 3 then
			status.snaps += 1
		end
	end
	lastPos = p
	status.speed = state.speed
	status.gear = state.gear
	status.owned = root.ReceiveAge == 0

	-- out once it has stopped
	if exiting and math.abs(state.speed) < 1 then
		exiting = false
		Net.event("DriveAction"):FireServer("GetOut")
	end

	-- lamps: tell the server when they change (everyone else sees them from it)
	local brakeOn = (input.brake > 0.1 and state.gear == "Drive") or (input.gas > 0.1 and state.gear == "Reverse")
		or (math.abs(state.speed) < 0.5 and input.gas < 0.05 and state.gear == "Drive")
	local lights = manualLights or isNight()
	local reverse = state.gear == "Reverse"
	-- a signal cancels itself once its turn is done (the wheel turned that way, then came back)
	if signal == "Left" or signal == "Right" then
		local dir = if signal == "Left" then -1 else 1
		if state.steer * dir > 0.35 then
			b.steer = dir
		elseif b.steer == dir and math.abs(state.steer) < 0.08 and now - signalSince > 1 then
			signal = ""
			b.steer = 0
		end
	else
		b.steer = 0
	end
	if (lights ~= sent.lights or brakeOn ~= sent.brake or reverse ~= sent.reverse or signal ~= sent.signal) and now - sentAt > 0.15 then
		sent = { lights = lights, brake = brakeOn, reverse = reverse, signal = signal }
		sentAt = now
		Net.event("DriveAction"):FireServer("Lamps", sent)
	end
end

----------------------------------------------------------------------------------------------------
-- The camera: behind and a little above, pulled back with speed and with the vehicle's size;
-- looking a little into turns; round to the back when reversing slowly; drag to look around.

local function camera(b: Body, dt: number)
	local cam = Workspace.CurrentCamera
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local d = b.driven
	local pivot = b.root.CFrame * b.pivotOffset
	local look = pivot.LookVector
	local heading = math.atan2(-look.X, -look.Z)
	local behind = heading
	if state.gear == "Reverse" and state.speed < -1 then
		behind = heading + math.pi
	end
	behind -= state.steer * math.rad(8) -- (swung the other way, so it looks into the turn)
	if not camYaw then
		camYaw = behind
	end
	local diff = (behind - (camYaw :: number) + math.pi) % (2 * math.pi) - math.pi
	camYaw = (camYaw :: number) + diff * math.min(1, dt * 3.5)
	-- looking around
	local stick = actions.Look and actions.Look:GetState()
	if typeof(stick) == "Vector2" and stick.Magnitude > 0.1 then
		lookYaw -= stick.X * 2.5 * dt
		lookPitch = math.clamp(lookPitch + stick.Y * 1.5 * dt, -0.5, 0.6)
		lookIdle = 0
	end
	lookIdle += dt
	if lookIdle > 1.2 then
		lookYaw *= math.max(0, 1 - dt * 2)
		lookPitch *= math.max(0, 1 - dt * 2)
	end
	local yaw = (camYaw :: number) + lookYaw
	local distance = d.camera.distance + math.abs(state.speed) * 0.08
	local height = d.camera.height + lookPitch * distance * 0.6
	local focus = pivot.Position + Vector3.new(0, d.camera.height * 0.45, 0)
	local offset = Vector3.new(math.sin(yaw) * distance, height, math.cos(yaw) * distance)
	-- keep walls and trees from standing between the camera and the vehicle
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = rayParams.FilterDescendantsInstances
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(focus, offset, params)
	if hit then
		offset = offset.Unit * math.max((hit.Position - focus).Magnitude - 1, 6)
	end
	cam.CFrame = CFrame.lookAt(focus + offset, focus)
end

----------------------------------------------------------------------------------------------------

function DrivingController.status()
	return status, current and current.model or nil, role
end

function DrivingController.Start()
	setupInput()
	setupGui()
	-- The phone turns the thumbstick back on when it lays itself out (a call ringing, say). While
	-- seated it stays off, and getting out gives back what the phone wanted.
	GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(function()
		if role and GuiService.TouchControlsEnabled then
			savedTouchControls = true
			GuiService.TouchControlsEnabled = false
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if role then
			layout()
		end
	end)
	actions.GetOut.Pressed:Connect(getOut)
	actions.Horn.Pressed:Connect(function()
		if role == "Driver" then
			Net.event("DriveAction"):FireServer("Horn", true)
		end
	end)
	actions.Horn.Released:Connect(function()
		if role == "Driver" then
			Net.event("DriveAction"):FireServer("Horn", false)
		end
	end)
	actions.Lights.Pressed:Connect(function()
		manualLights = not manualLights
	end)
	actions.SignalLeft.Pressed:Connect(function()
		setSignal("Left")
	end)
	actions.SignalRight.Pressed:Connect(function()
		setSignal("Right")
	end)
	actions.Hazard.Pressed:Connect(function()
		setSignal("Hazard")
	end)
	actions.Reset.Pressed:Connect(function()
		if role == "Driver" and math.abs(state.speed) < 3 then
			Net.event("DriveAction"):FireServer("Reset")
		end
	end)

	-- the mouse (right button held) and a finger on the open screen look around
	UserInputService.InputChanged:Connect(function(input, processed)
		if role ~= "Driver" or processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			lookYaw -= input.Delta.X * 0.005
			lookPitch = math.clamp(lookPitch + input.Delta.Y * 0.003, -0.5, 0.6)
			lookIdle = 0
		elseif input.UserInputType == Enum.UserInputType.Touch then
			lookYaw -= input.Delta.X * 0.006
			lookPitch = math.clamp(lookPitch + input.Delta.Y * 0.004, -0.5, 0.6)
			lookIdle = 0
		end
	end)

	Net.event("DriveUpdate").OnClientEvent:Connect(function(kind: string, data: any)
		if kind ~= "Seat" then
			return
		end
		if type(data) ~= "table" then
			finish()
			return
		end
		-- (a passenger's screen may not have the vehicle yet: it's on its way)
		local model = data.model
		if typeof(model) ~= "Instance" and type(data.name) == "string" then
			local folder = Workspace:FindFirstChild("DrivenVehicles")
			model = folder and folder:WaitForChild(data.name, 5)
		end
		if typeof(model) == "Instance" and model:IsA("Model") then
			begin(data.role, model)
		end
	end)
	player.CharacterAdded:Connect(function()
		finish()
	end)

	-- driving, every physics step
	RunService.PreSimulation:Connect(function(dt)
		local b = current
		if role == "Driver" and b and b.model.Parent then
			drive(b, math.min(dt, 0.1))
		end
	end)

	-- every driven vehicle near this screen: wheels, lamps, sounds; the camera; the prompts
	local folder = Workspace:WaitForChild("DrivenVehicles", 30)
	local frameAvg = 1 / 60
	RunService.RenderStepped:Connect(function(dt)
		frameAvg += (dt - frameAvg) * 0.05
		status.frameMs = frameAvg * 1000
		-- (the phone's button can move: a call, a turned screen)
		phoneCheck += dt
		if phoneCheck > 0.5 and touchPanel.Visible then
			phoneCheck = 0
			clearOfPhone()
			placeCards()
		end
		local cam = Workspace.CurrentCamera
		local camPos = cam.CFrame.Position
		if folder then
			for _, model in folder:GetChildren() do
				if not model:IsA("Model") then
					continue
				end
				local b = bodyOf(model)
				if not b then
					continue
				end
				local dist = (b.root.Position - camPos).Magnitude
				if dist > EFFECTS_RANGE then
					soundOff(b)
					continue
				end
				local mine = role == "Driver" and current == b
				local speed, angle
				if mine then
					speed = state.speed
					angle = Chassis.angle(b.driven.handling :: Chassis.Handling, state)
				else
					local pivot = b.root.CFrame * b.pivotOffset
					local v = b.root.AssemblyLinearVelocity
					speed = v:Dot(pivot.LookVector)
					local yaw = -b.root.AssemblyAngularVelocity:Dot(pivot.UpVector)
					if math.abs(speed) > 1 then
						local maxA = Chassis.maxAngle(b.driven.handling :: Chassis.Handling)
						angle = math.clamp(math.atan(yaw * b.driven.handling.wheelbase / speed), -maxA, maxA)
					else
						angle = 0
					end
				end
				wheelsFor(b, speed, angle, dt, mine)
				local driving = (model:GetAttribute("DriverId") :: number?) ~= 0
				if mine then
					lampsFor(b, sent.lights, sent.brake, sent.reverse, signal, dist < 150)
				else
					lampsFor(
						b,
						model:GetAttribute("Lights") == true,
						model:GetAttribute("Brake") == true,
						model:GetAttribute("Reverse") == true,
						(model:GetAttribute("Signal") :: string?) or "",
						dist < 150
					)
				end
				-- engine: on while someone drives it; its pitch climbs through the gears
				if driving and dist < SOUND_RANGE then
					soundOn(b)
					local top = b.driven.handling.topSpeed
					local share = math.clamp(math.abs(speed) / top, 0, 1)
					local gear = math.min(math.floor(share * 3), 2)
					local within = share * 3 - gear
					if b.engine then
						b.engine.PlaybackSpeed = 0.75 + gear * 0.12 + within * 0.35
						b.engine.Volume = 0.3 + share * 0.3
					end
					if b.horn then
						local on = model:GetAttribute("Horn") == true
						if on and not b.horn.IsPlaying then
							b.horn:Play()
						elseif not on and b.horn.IsPlaying then
							b.horn:Stop()
						end
					end
				else
					soundOff(b)
				end
				-- the prompts: "Drive" only for the owner; none while you're inside it
				local inside = current == b
				local owner = model:GetAttribute("OwnerId") == player.UserId
				for _, prompt in b.prompts do
					local seat = prompt:GetAttribute("Seat")
					local show = not inside and (owner or seat ~= 1)
					if prompt.Enabled ~= show then
						prompt.Enabled = show
					end
				end
			end
		end
		for model, b in bodies do
			if not model.Parent then
				soundOff(b)
				bodies[model] = nil
			end
		end
		local b = current
		if role == "Driver" and b and b.model.Parent then
			camera(b, dt)
		elseif role == "Passenger" and b and b.model.Parent then
			status.speed = b.root.AssemblyLinearVelocity.Magnitude
		end
	end)
end

return DrivingController
