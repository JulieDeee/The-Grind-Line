-- Studio-only test buttons (bottom-left). Never shown in a live game, and the server
-- ignores these requests outside Studio anyway (see DevService).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.Colors

local DevPanelController = {}

local BUTTONS = {
	{ action = "RingNow", text = "Ring now  (next job call)", color = C.Navy3 },
	{ action = "FinishJob", text = "Finish job  (pay, XP, +1 ★)", color = C.Emerald },
	{ action = "NotFinished", text = "Job not finished  (−1 ★)", color = C.Danger },
	{ action = "Reset", text = "Reset my data", color = C.Navy3 },
}

function DevPanelController.Start()
	if not RunService:IsStudio() then
		return
	end

	local remote = Net.event("DevAction")

	local gui = Instance.new("ScreenGui")
	gui.Name = "DevPanel"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.Position = UDim2.new(0, 16, 1, -16)
	frame.Size = UDim2.fromOffset(250, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundColor3 = C.Navy
	frame.BackgroundTransparency = 0.2
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 16)
	title.Font = Theme.Fonts.Bold
	title.TextSize = 13
	title.TextColor3 = C.Gold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "DEV (Studio only)"
	title.LayoutOrder = 0
	title.Parent = frame

	for i, def in BUTTONS do
		local button = Instance.new("TextButton")
		button.LayoutOrder = i
		button.Size = UDim2.new(1, 0, 0, 30)
		button.BackgroundColor3 = def.color
		button.Font = Theme.Fonts.Bold
		button.TextSize = 14
		button.TextColor3 = C.White
		button.Text = def.text
		button.AutoButtonColor = true
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 8)
		bc.Parent = button
		button.Activated:Connect(function()
			remote:FireServer(def.action)
		end)
		button.Parent = frame
	end

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

return DevPanelController
