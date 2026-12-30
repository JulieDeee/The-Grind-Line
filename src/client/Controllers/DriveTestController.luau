--!strict
-- The private driving test panel and readout (Vehicle Gameplay M0; docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md,
-- section 6). It appears only once the server says this player is a tester (DriveTestService):
-- Studio, or a listed tester in Grind Line Test. Everyone else never sees or builds it.
-- The readout: speed and limit, who moves the vehicle, frame time, ping, corrections, server stops,
-- control fixes, stalls. Only while seated in a vehicle (driver or passenger), in the strip under the
-- drive controls (Julie, 2026-12-19: it covered the assignment card at the top middle).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Net = require(ReplicatedStorage.Shared.Net)

local DriveTestController = {}

local player = Players.LocalPlayer

local MPH = 3600 / 5280 -- studs/s to mph at the plan's scale, 1 stud to 1 ft (44 studs/s is 30 mph)

-- Where the readout goes (UI/UX & Phone, 2026-12-19). The top middle is the HUD's assignment card and
-- the driving call strip. On a phone: the strip under the steer slider and the pedals, which start 36
-- above the bottom; at most 400 wide, so a 667-wide phone keeps its phone button clear. With a keyboard
-- or a gamepad: over DrivingController's keys hint (1, -10, 24 high).
local TOUCH_AT, KEYS_AT = UDim2.new(0.5, 0, 1, -4), UDim2.new(0.5, 0, 1, -40)
local TOUCH_MAX, KEYS_MAX = Vector2.new(400, 28), Vector2.new(560, 28)

local gui: ScreenGui? = nil
local panel: Frame
local list: ScrollingFrame
local message: TextLabel
local task_: TextLabel -- (Level 14) what the forklift test asks for next
local readout: TextLabel
local readoutMax: UISizeConstraint
local toggle: TextButton
local built = false
local lastData: any = nil

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function label(parent: Instance, text: string, height: number, bold: boolean?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0, height)
	l.TextColor3 = Color3.fromRGB(235, 235, 235)
	l.Font = if bold then Enum.Font.GothamBold else Enum.Font.Gotham
	l.TextSize = if bold then 15 else 13
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Text = text
	l.Parent = parent
	return l
end

local function button(parent: Instance, text: string, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 28)
	b.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 13
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Text = "  " .. text
	b.Parent = parent
	corner(b, 6)
	b.Activated:Connect(onClick)
	return b
end

local function send(action: string, arg: any?)
	Net.event("DriveTest"):FireServer(action, arg)
end

-- A forklift test puts them in front of the truck, facing it, but the view keeps its old direction and can
-- end up inside the truck: once they've been moved, it goes behind them.
local function lookAhead()
	local character = player.Character
	if not character then
		return
	end
	local last, begun = character:GetPivot().Position, os.clock()
	while os.clock() - begun < 8 and player.Character == character do
		RunService.PostSimulation:Wait()
		local at = character:GetPivot()
		if (at.Position - last).Magnitude > 3 then
			local cam = workspace.CurrentCamera
			if cam.CameraType == Enum.CameraType.Custom then
				local head = at.Position + Vector3.new(0, 1.5, 0)
				cam.CFrame = CFrame.lookAt(head - at.LookVector * 12 + Vector3.new(0, 4, 0), head)
			end
			return
		end
		last = at.Position
	end
end

local function build()
	built = true
	local screen = Instance.new("ScreenGui")
	screen.Name = "DriveTest"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 8
	screen.Parent = player:WaitForChild("PlayerGui")
	gui = screen

	toggle = Instance.new("TextButton")
	toggle.Name = "Toggle"
	toggle.AnchorPoint = Vector2.new(1, 0)
	toggle.Position = UDim2.new(1, -12, 0, 58) -- under Get out, above the driving buttons
	toggle.Size = UDim2.fromOffset(110, 30)
	toggle.BackgroundColor3 = Color3.fromRGB(30, 70, 110)
	toggle.TextColor3 = Color3.new(1, 1, 1)
	toggle.Font = Enum.Font.GothamBold
	toggle.TextSize = 13
	toggle.Text = "Drive test"
	toggle.Parent = screen
	corner(toggle, 8)

	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -12, 0, 120)
	panel.Size = UDim2.new(0, 300, 1, -132) -- (all of it on a phone held sideways, so the end of the list can be reached)
	local tall = Instance.new("UISizeConstraint")
	tall.MaxSize = Vector2.new(300, 420)
	tall.Parent = panel
	panel.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
	panel.BackgroundTransparency = 0.08
	panel.Visible = false
	panel.Parent = screen
	corner(panel, 10)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = panel
	label(panel, "Driving test (testers only)", 20, true)
	message = label(panel, "", 30)
	message.Position = UDim2.fromOffset(0, 20)
	message.TextColor3 = Color3.fromRGB(150, 210, 255)

	list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(0, 54)
	list.Size = UDim2.new(1, 0, 1, -54)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 5
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	toggle.Activated:Connect(function()
		panel.Visible = not panel.Visible
	end)

	task_ = Instance.new("TextLabel")
	task_.Name = "Task"
	task_.Visible = false
	task_.AnchorPoint = Vector2.new(0.5, 0)
	task_.Position = UDim2.new(0.5, 0, 0, 44)
	task_.Size = UDim2.fromOffset(300, 30)
	task_.BackgroundColor3 = Color3.fromRGB(30, 70, 110)
	task_.BackgroundTransparency = 0.15
	task_.TextColor3 = Color3.new(1, 1, 1)
	task_.Font = Enum.Font.GothamMedium
	task_.TextSize = 13
	task_.TextWrapped = true
	task_.Parent = screen
	corner(task_, 8)

	-- the readout: hidden until the tester sits in a vehicle, then bottom middle (TOUCH_AT, KEYS_AT)
	readout = Instance.new("TextLabel")
	readout.Name = "Readout"
	readout.Visible = false
	readout.AnchorPoint = Vector2.new(0.5, 1)
	readout.Position = TOUCH_AT
	readout.Size = UDim2.new(1, -16, 0, 28)
	readoutMax = Instance.new("UISizeConstraint")
	readoutMax.MaxSize = TOUCH_MAX
	readoutMax.Parent = readout
	readout.BackgroundColor3 = Color3.fromRGB(16, 18, 20)
	readout.BackgroundTransparency = 0.3
	readout.TextColor3 = Color3.fromRGB(230, 240, 230)
	readout.Font = Enum.Font.Code
	readout.TextScaled = true
	local text = Instance.new("UITextSizeConstraint")
	text.MaxTextSize = 12
	text.MinTextSize = 7
	text.Parent = readout
	readout.Parent = screen
	corner(readout, 6)
end

local function fill(data: any)
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local order = 0
	local function add(o: GuiObject)
		order += 1
		o.LayoutOrder = order
	end
	add(label(list, "Rowing practice (Level 15)", 18, true))
	for _, r in data.rowings or {} do
		add(button(list, r.name, function()
			panel.Visible = false
			send("Row", r.id)
		end))
	end
	add(label(list, "Forklift practice (Level 14)", 18, true))
	if data.forklift then
		add(button(list, `End: {data.forklift}`, function()
			send("EndForklift")
		end))
	end
	for _, f in data.forklifts or {} do
		add(button(list, f.name, function()
			panel.Visible = false
			task.spawn(lookAhead)
			send("Forklift", f.id)
		end))
	end
	local current = data.current
	add(label(list, if current then `Driving test vehicle: {current}` else "No test vehicle", 18, true))
	if current then
		add(button(list, "Reset (upright, clear spot)", function()
			send("Reset")
		end))
		add(button(list, "Remove", function()
			send("Remove")
		end))
	end
	add(label(list, "Spawn beside you", 18, true))
	for _, v in data.vehicles or {} do
		add(button(list, v.name, function()
			send("Spawn", v.id)
		end))
	end
	add(label(list, `Parked obstacles ({data.obstacles or 0} of 3)`, 18, true))
	for _, v in data.vehicles or {} do
		add(button(list, `Park a {v.name} beside you`, function()
			send("Obstacle", v.id)
		end))
	end
	add(button(list, "Clear obstacles", function()
		send("ClearObstacles")
	end))
	add(label(list, "Test sites", 18, true))
	for _, s in data.sites or {} do
		add(button(list, s.name, function()
			send("Site", s.id)
		end))
	end
end

function DriveTestController.Start()
	Net.event("DriveTestUpdate").OnClientEvent:Connect(function(data: any)
		if type(data) ~= "table" then
			return
		end
		if not built then
			build()
		end
		-- (Level 15) rowing from here: the list is back with the time once it's over
		if data.rowing == nil and lastData and lastData.rowing then
			panel.Visible = true
		end
		lastData = data
		fill(data)
		message.Text = if type(data.message) == "string" then data.message else ""
		task_.Visible = type(data.task) == "string"
		task_.Text = if type(data.task) == "string" then data.task else ""
	end)

	-- the readout
	local Driving = require(script.Parent.DrivingController)
	local Boat = require(script.Parent.BoatController)
	local onWater = false
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		if not gui then
			return
		end
		acc += dt
		if acc < 0.2 then
			return
		end
		acc = 0
		-- (Level 15) in any row, this button and its panel make way for the course's name and buoy count
		-- (Department 12, 2026-12-30: a row from the deck's button never told this panel)
		local rowing = Boat.rowing() or (lastData ~= nil and lastData.rowing ~= nil)
		if rowing and not onWater then
			panel.Visible = false
		end
		onWater = rowing
		toggle.Visible = not rowing
		local status, model, role = Driving.status()
		-- only while seated in a vehicle: on foot and on the bike, nothing on screen
		local seated = model ~= nil and role ~= nil
		readout.Visible = seated
		if not model or not role then
			return
		end
		local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
		readout.Position = if touch then TOUCH_AT else KEYS_AT
		readoutMax.MaxSize = if touch then TOUCH_MAX else KEYS_MAX
		local ping = math.floor(player:GetNetworkPing() * 1000 + 0.5)
		local stops = (model:GetAttribute("Stops") :: number?) or 0
		local fixes = (model:GetAttribute("Fixes") :: number?) or 0
		local stalls = (model:GetAttribute("Stalls") :: number?) or 0
		local root = model.PrimaryPart
		local who = if root and root.Anchored
			then "parked"
			elseif role == "Driver" then (if status.owned then "moved by this device" else "moved by the server")
			else "moved by the driver"
		-- two short lines, so the text stays readable in a 400-wide strip ("stops" are the server's
		-- stops, "fixes" the control fixes)
		readout.Text = string.format(
			"%s · %s · %.0f mph · %.0f/%d studs/s · %s\nframe %.1f ms · ping %d ms · corrections %d · stops %d · fixes %d · stalls %d",
			status.id,
			role,
			math.abs(status.speed) * MPH,
			math.abs(status.speed),
			status.limit,
			who,
			status.frameMs,
			ping,
			status.snaps,
			stops,
			fixes,
			stalls
		)
	end)
	-- asking is harmless for non-testers: the server ignores them and never answers
	task.delay(2, function()
		if not lastData then
			send("Hello")
		end
	end)
end

return DriveTestController
