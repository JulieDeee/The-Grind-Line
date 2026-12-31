--!strict
-- The testers' save shortcut (Level 11, approved by Julie 2026-12-19; TesterSaveService): a small
-- panel to start a test save at Level 10 or 11, go back to it, or go back to your own save. It
-- appears only once the server says this player is a tester (Studio, or a listed tester in Grind
-- Line Test). Everyone else never sees or builds it. While a test save is open, its button says so
-- in amber, so it's never mistaken for your own save. While the player is seated in a vehicle the
-- shortcut is hidden (2026-12-19, QA's driving retest finding 2): on a phone in landscape its button
-- covered the drive controls' Reset. It comes back on getting out, with the panel closed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local TesterController = {}

local player = Players.LocalPlayer

local OWN_COLOR = Color3.fromRGB(30, 70, 110)
local TEST_COLOR = Color3.fromRGB(196, 120, 20)

local toggle: TextButton
local panel: Frame
local status: TextLabel
local note: TextLabel
local list: Frame
local built = false
-- (Config/Helper) a tester's trial helper: on, off, or nil while there's no work for one (Level 15's switch)
local trial: boolean? = nil
local last: any = nil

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
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.TextWrapped = true
	l.Text = text
	l.Parent = parent
	return l
end

local function send(action: string, arg: any?)
	Net.event("TesterSave"):FireServer(action, arg)
end

local function build()
	built = true
	local screen = Instance.new("ScreenGui")
	screen.Name = "TesterSaves"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 8
	screen.Parent = player:WaitForChild("PlayerGui")

	toggle = Instance.new("TextButton")
	toggle.Name = "Toggle"
	toggle.AnchorPoint = Vector2.new(1, 0)
	toggle.Position = UDim2.new(1, -12, 0, 92) -- under the driving test's button
	toggle.Size = UDim2.fromOffset(110, 26)
	toggle.BackgroundColor3 = OWN_COLOR
	toggle.TextColor3 = Color3.new(1, 1, 1)
	toggle.Font = Enum.Font.GothamBold
	toggle.TextSize = 12
	toggle.Text = "Test saves"
	toggle.Parent = screen
	corner(toggle, 8)

	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -130, 0, 58) -- beside the buttons, not over them
	panel.Size = UDim2.fromOffset(260, 210)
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

	label(panel, "Test saves (testers only)", 20, true)
	status = label(panel, "", 34)
	status.Position = UDim2.fromOffset(0, 22)
	note = label(panel, "", 30)
	note.Position = UDim2.fromOffset(0, 56)
	note.TextColor3 = Color3.fromRGB(150, 210, 255)

	list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Position = UDim2.fromOffset(0, 88)
	list.Size = UDim2.new(1, 0, 1, -88)
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	toggle.Activated:Connect(function()
		panel.Visible = not panel.Visible
	end)

	-- hidden while seated: DrivingController sets DrivingRole on this player while in a vehicle
	local function seated()
		local inVehicle = player:GetAttribute("DrivingRole") ~= nil
		toggle.Visible = not inVehicle
		if inVehicle then
			panel.Visible = false
		end
	end
	player:GetAttributeChangedSignal("DrivingRole"):Connect(seated)
	seated()
end

local function button(text: string, order: number, onClick: () -> ())
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 26)
	b.LayoutOrder = order
	b.BackgroundColor3 = Color3.fromRGB(48, 52, 60)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 13
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Text = "  " .. text
	b.Parent = list
	corner(b, 6)
	b.Activated:Connect(onClick)
end

local function show(state: any)
	if type(state) ~= "table" then
		return
	end
	last = state
	if not built then
		build()
	end
	local level = state.level
	if state.test then
		toggle.Text = `TEST SAVE · L{level}`
		toggle.BackgroundColor3 = TEST_COLOR
		status.Text = `You're on a test save that started at Level {level}. Your own save isn't open.`
	else
		toggle.Text = "Test saves"
		toggle.BackgroundColor3 = OWN_COLOR
		status.Text = "You're on your own save."
	end
	note.Text = if type(state.message) == "string" then state.message else ""
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	local order = 0
	for _, n in state.levels or {} do
		order += 1
		button(`New test save at Level {n}`, order, function()
			send("New", n)
		end)
	end
	if state.test then
		button("Back to my own save", order + 1, function()
			send("Own")
		end)
	elseif level then
		button(`Continue my Level {level} test save`, order + 1, function()
			send("Continue")
		end)
	end
	local on = trial
	if on ~= nil then
		button(if on then "Trial helper: on (this visit)" else "Trial helper: off", order + 2, function()
			Net.func("HelperAct"):InvokeServer("Trial", not on)
		end)
	end
	panel.Size = UDim2.fromOffset(260, if on ~= nil then 240 else 210)
end

local function helper(state: any)
	trial = if type(state) == "table" then state.trial else nil
	if last then
		show(last)
	end
end

function TesterController.Start()
	-- asking is harmless for non-testers: the server ignores them and never answers
	Net.event("TesterSaveUpdate").OnClientEvent:Connect(show)
	send("Hello")
	Net.event("HelperUpdate").OnClientEvent:Connect(helper)
	task.spawn(function()
		helper(Net.func("GetHelper"):InvokeServer())
	end)
end

return TesterController
