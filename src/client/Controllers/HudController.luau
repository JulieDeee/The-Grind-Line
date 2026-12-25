-- HUD: cash pill, level badge with XP bar and reputation stars (top-left); the active job
-- tracker with work progress, short messages, the job-finished card with coins flying to the cash,
-- and the level-up banner.
-- Reads the attributes PlayerDataService sets on the local Player; the client never changes them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Ambience = require(ReplicatedStorage.Shared.Config.Ambience)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local HudLayout = require(ReplicatedStorage.Shared.Util.HudLayout)
local JobCard = require(ReplicatedStorage.Shared.Util.JobCard)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Theme = require(ReplicatedStorage.Shared.Theme)

local player = Players.LocalPlayer
local C = Theme.Colors

local HudController = {}

local function corner(parent: Instance, radius: UDim)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius
	c.Parent = parent
end

local function padding(parent: Instance, x: number, y: number)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, x)
	p.PaddingRight = UDim.new(0, x)
	p.PaddingTop = UDim.new(0, y)
	p.PaddingBottom = UDim.new(0, y)
	p.Parent = parent
end

local function label(props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.TextColor3 = C.White
	l.Font = Theme.Fonts.Bold
	l.TextXAlignment = Enum.TextXAlignment.Left
	for k, v in props do
		(l :: any)[k] = v
	end
	return l
end

-- The active assignment card: its width, side padding and title size (titleLine measures with them).
local TRACKER_WIDTH = HudLayout.CARD
local TRACKER_PAD = 14
local TITLE_SIZE = 16
-- One line only with a tenth of the width to spare: on phones the HUD is scaled down, and small text
-- can come out a little wider than measured.
local TITLE_FIT = 0.9

-- (Julie's playtest of 2026-12-20, section 7) "Job · Customer" on one line when it fits the card,
-- else the customer on the next line, so a name is never cut off or split; a long title wraps.
local function titleLine(title: string, who: string): string
	if who == "" then
		return title
	end
	local one = `{title} · {who}`
	local width =
		TextService:GetTextSize(one, TITLE_SIZE, Theme.Fonts.Bold, Vector2.new(math.huge, math.huge)).X
	if width <= (TRACKER_WIDTH - 2 * TRACKER_PAD) * TITLE_FIT then
		return one
	end
	return `{title}\n{who}`
end

local function pill(name: string, order: number, parent: Instance): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.LayoutOrder = order
	f.AutomaticSize = Enum.AutomaticSize.X
	f.Size = UDim2.fromOffset(0, 44)
	f.BackgroundColor3 = C.Navy
	f.BackgroundTransparency = Theme.PanelTransparency
	corner(f, Theme.CornerPill)
	padding(f, 6, 6)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = f
	local pop = Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Parent = f
	f.Parent = parent
	return f
end

local function popAnim(frame: Frame, flashColor: Color3?)
	local scale = frame:FindFirstChild("Pop") :: UIScale
	scale.Scale = 1.15
	TweenService
		:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		:Play()
	if flashColor then
		frame.BackgroundColor3 = flashColor
		frame.BackgroundTransparency = 0
		TweenService:Create(frame, TweenInfo.new(0.6), {
			BackgroundColor3 = C.Navy,
			BackgroundTransparency = Theme.PanelTransparency,
		}):Play()
	end
end

local function buildHud()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Enabled = false -- shown once data has loaded

	-- Scale the whole HUD down on small (phone) screens.
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = gui
	local function rescale()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local size = camera.ViewportSize
		uiScale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 720) * 1.1, 0.72, 1.15)
	end

	local column = Instance.new("Frame")
	column.Name = "TopLeft"
	column.BackgroundTransparency = 1
	column.Position = UDim2.fromOffset(16, 12)
	column.Size = UDim2.fromOffset(260, 260)
	column.Parent = gui
	local colLayout = Instance.new("UIListLayout")
	colLayout.Padding = UDim.new(0, 8)
	colLayout.SortOrder = Enum.SortOrder.LayoutOrder
	colLayout.Parent = column

	-- Cash
	local cash = pill("Cash", 1, column)
	local coin = Instance.new("Frame")
	coin.Size = UDim2.fromOffset(32, 32)
	coin.BackgroundColor3 = C.Emerald
	coin.LayoutOrder = 1
	corner(coin, Theme.CornerPill)
	coin.Parent = cash
	label({
		Size = UDim2.fromScale(1, 1),
		Text = "$",
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Theme.Fonts.Heavy,
		TextSize = 18,
		Parent = coin,
	})
	local cashText = label({
		Name = "Amount",
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 32),
		Text = "$0",
		Font = Theme.Fonts.Heavy,
		TextSize = 22,
		Parent = cash,
	})
	local cashEndPad = Instance.new("Frame")
	cashEndPad.BackgroundTransparency = 1
	cashEndPad.Size = UDim2.fromOffset(2, 1)
	cashEndPad.LayoutOrder = 3
	cashEndPad.Parent = cash

	-- Level card
	local levelCard = Instance.new("Frame")
	levelCard.Name = "Level"
	levelCard.LayoutOrder = 2
	levelCard.Size = UDim2.fromOffset(240, 50)
	levelCard.BackgroundColor3 = C.Navy
	levelCard.BackgroundTransparency = Theme.PanelTransparency
	corner(levelCard, Theme.CornerCard)
	levelCard.Parent = column
	local levelPop = Instance.new("UIScale")
	levelPop.Name = "Pop"
	levelPop.Parent = levelCard

	local badge = Instance.new("Frame")
	badge.Position = UDim2.fromOffset(8, 8)
	badge.Size = UDim2.fromOffset(34, 34)
	badge.BackgroundColor3 = C.Gold
	corner(badge, UDim.new(0, 10))
	badge.Parent = levelCard
	local badgeText = label({
		Size = UDim2.fromScale(1, 1),
		Text = "1",
		TextColor3 = C.Navy,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Theme.Fonts.Heavy,
		TextSize = 20,
		Parent = badge,
	})
	local levelText = label({
		Position = UDim2.fromOffset(52, 7),
		Size = UDim2.new(1, -62, 0, 16),
		Text = "Level 1 · 0/25 XP",
		TextSize = 14,
		Parent = levelCard,
	})
	local barBack = Instance.new("Frame")
	barBack.Position = UDim2.fromOffset(52, 28)
	barBack.Size = UDim2.new(1, -62, 0, 10)
	barBack.BackgroundColor3 = C.White
	barBack.BackgroundTransparency = 0.85
	corner(barBack, Theme.CornerPill)
	barBack.Parent = levelCard
	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = C.Emerald
	corner(barFill, Theme.CornerPill)
	barFill.Parent = barBack

	-- Stars
	local stars = pill("Stars", 3, column)
	label({
		LayoutOrder = 1,
		Size = UDim2.fromOffset(22, 32),
		Text = "★",
		TextColor3 = C.Gold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 22,
		Parent = stars,
	})
	local starsText = label({
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 32),
		Text = "0",
		Font = Theme.Fonts.Heavy,
		TextSize = 20,
		Parent = stars,
	})
	local starsEndPad = cashEndPad:Clone()
	starsEndPad.Parent = stars

	-- The bike button (Milestone 6.3): once you own a vehicle, one tap gets on (it comes to you
	-- outdoors) or off. 44 points tall like the pills, for phones. The server decides; a refusal
	-- comes back as a toast (VehicleUpdate's message).
	local bike = Instance.new("TextButton")
	bike.Name = "Bike"
	bike.LayoutOrder = 4
	bike.Text = ""
	bike.AutoButtonColor = true
	bike.AutomaticSize = Enum.AutomaticSize.X
	bike.Size = UDim2.fromOffset(0, 44)
	bike.BackgroundColor3 = C.Navy
	bike.BackgroundTransparency = Theme.PanelTransparency
	bike.Visible = false
	corner(bike, Theme.CornerPill)
	padding(bike, 6, 6)
	local bikeLayout = Instance.new("UIListLayout")
	bikeLayout.FillDirection = Enum.FillDirection.Horizontal
	bikeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	bikeLayout.Padding = UDim.new(0, 10)
	bikeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bikeLayout.Parent = bike
	local bikeIcon = Instance.new("Frame")
	bikeIcon.LayoutOrder = 1
	bikeIcon.Size = UDim2.fromOffset(32, 32)
	bikeIcon.BackgroundColor3 = Color3.fromRGB(15, 118, 110) -- the Garage's teal
	corner(bikeIcon, Theme.CornerPill)
	bikeIcon.Parent = bike
	label({
		Size = UDim2.fromScale(1, 1),
		Text = "🚲",
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 18,
		Parent = bikeIcon,
	})
	local bikeText = label({
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 32),
		Text = "Ride",
		Font = Theme.Fonts.Heavy,
		TextSize = 18,
		Parent = bike,
	})
	local bikeEndPad = cashEndPad:Clone()
	bikeEndPad.Parent = bike
	bike.Parent = column
	-- The HUD shrinks to 0.72 on small screens; on touch screens the bike button keeps a real
	-- 44-point tap height anyway (Phase 6.4: it was 32 on a Galaxy A06 in the device simulator).
	local function fitBike()
		local scale = math.max(uiScale.Scale, 0.1)
		local height = if UserInputService.TouchEnabled then math.max(44, math.ceil(44 / scale)) else 44
		bike.Size = UDim2.fromOffset(0, height)
	end
	uiScale:GetPropertyChangedSignal("Scale"):Connect(fitBike)
	fitBike()
	local riding = false
	local function showBike(view: unknown)
		if type(view) ~= "table" then
			return
		end
		local v = view :: { [string]: any }
		bike.Visible = type(v.owned) == "table" and #v.owned > 0
		riding = v.riding == true
		bikeText.Text = if riding then "Get off" else "Ride"
	end
	local function askBike()
		task.spawn(function()
			local ok, view = pcall(function()
				return Net.func("GetVehicles"):InvokeServer()
			end)
			if ok then
				showBike(view)
			end
		end)
	end
	local lastPress = 0
	bike.Activated:Connect(function()
		if os.clock() - lastPress < 0.6 then
			return
		end
		lastPress = os.clock()
		Net.event("VehicleAction"):FireServer(if riding then "GetOff" else "Ride")
	end)
	Net.event("VehicleUpdate").OnClientEvent:Connect(showBike)
	Net.event("InventoryUpdate").OnClientEvent:Connect(askBike) -- a vehicle bought: the button shows
	player:GetAttributeChangedSignal("DataLoaded"):Connect(askBike)
	if player:GetAttribute("DataLoaded") then
		askBike()
	end

	-- Active job tracker (top-center, or under the pills on a narrow screen; hidden with no job)
	local tracker = Instance.new("Frame")
	tracker.Name = "JobTracker"
	tracker.AnchorPoint = Vector2.new(0.5, 0)
	tracker.Position = UDim2.new(0.5, 0, 0, HudLayout.TOP)
	tracker.Size = UDim2.fromOffset(TRACKER_WIDTH, 0)
	tracker.AutomaticSize = Enum.AutomaticSize.Y
	tracker.BackgroundColor3 = C.Navy
	tracker.BackgroundTransparency = Theme.PanelTransparency
	tracker.Visible = false
	corner(tracker, Theme.CornerCard)
	padding(tracker, TRACKER_PAD, 10)
	local trackerLayout = Instance.new("UIListLayout")
	trackerLayout.Padding = UDim.new(0, 3)
	trackerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	trackerLayout.Parent = tracker
	local trackerPop = Instance.new("UIScale")
	trackerPop.Name = "Pop"
	trackerPop.Parent = tracker
	tracker.Parent = gui

	local header = Instance.new("Frame")
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, 16)
	header.LayoutOrder = 1
	header.Parent = tracker
	label({
		Size = UDim2.fromScale(1, 1),
		Text = "ACTIVE ASSIGNMENT",
		TextColor3 = C.Emerald,
		TextSize = 11,
		Parent = header,
	})
	local trackerPay = label({
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextColor3 = C.Gold,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Theme.Fonts.Heavy,
		TextSize = 16,
		Parent = header,
	})
	-- (Julie's playtest of 2026-12-20, section 7) The job and the customer wrap instead of being cut
	-- off; titleLine puts the customer on a line of its own when both don't fit on one.
	local trackerName = label({
		Name = "Title",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		TextSize = TITLE_SIZE,
		TextWrapped = true,
		Parent = tracker,
	})
	-- (Level 11 fix 3, Department 12) The instruction wraps instead of being cut off, and the tip
	-- hint has its own smaller, muted line under it; the card grows to fit both.
	local trackerStatus = label({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextColor3 = C.OffWhite,
		TextWrapped = true,
		Parent = tracker,
	})
	local trackerHint = label({
		Name = "Hint",
		LayoutOrder = 4,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextColor3 = C.OffWhite,
		TextTransparency = 0.35,
		TextWrapped = true,
		Visible = false,
		Parent = tracker,
	})
	local progressBack = Instance.new("Frame")
	progressBack.LayoutOrder = 5
	progressBack.Size = UDim2.new(1, 0, 0, 8)
	progressBack.BackgroundColor3 = C.White
	progressBack.BackgroundTransparency = 0.85
	progressBack.Visible = false
	corner(progressBack, Theme.CornerPill)
	progressBack.Parent = tracker
	local progressFill = Instance.new("Frame")
	progressFill.Size = UDim2.fromScale(0, 1)
	progressFill.BackgroundColor3 = C.Emerald
	corner(progressFill, Theme.CornerPill)
	progressFill.Parent = progressBack
	-- A small gold tick where the minimum is (85%): past it the player may move on.
	local minTick = Instance.new("Frame")
	minTick.Name = "Minimum"
	minTick.AnchorPoint = Vector2.new(0.5, 0.5)
	minTick.Position = UDim2.fromScale(0.85, 0.5)
	minTick.Size = UDim2.new(0, 3, 1, 6)
	minTick.BackgroundColor3 = C.Gold
	minTick.BorderSizePixel = 0
	minTick.ZIndex = 2
	minTick.Parent = progressBack

	-- Next step / Finish job (once the step's minimum is cleared) and Quit.
	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.LayoutOrder = 6
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.new(1, 0, 0, 34)
	actions.Parent = tracker
	local function button(name: string, text: string, color: Color3): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = true
		b.BackgroundColor3 = color
		b.Font = Theme.Fonts.Heavy
		b.TextSize = 14
		b.TextColor3 = C.White
		b.Text = text
		corner(b, Theme.CornerPill)
		return b
	end
	local moveOnButton = button("MoveOn", "Next step  ›", C.Emerald)
	moveOnButton.AnchorPoint = Vector2.new(0, 0.5)
	moveOnButton.Position = UDim2.fromScale(0, 0.5)
	moveOnButton.Size = UDim2.new(1, -86, 0, 32)
	moveOnButton.Visible = false
	moveOnButton.Parent = actions
	local quitButton = button("Quit", "Quit", C.Navy3)
	quitButton.AnchorPoint = Vector2.new(1, 0.5)
	quitButton.Position = UDim2.fromScale(1, 0.5)
	quitButton.Size = UDim2.fromOffset(78, 32)
	quitButton.TextColor3 = C.OffWhite
	quitButton.Parent = actions
	local quitStroke = Instance.new("UIStroke")
	quitStroke.Color = C.Danger
	quitStroke.Transparency = 0.4
	quitStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	quitStroke.Parent = quitButton

	-- "Abandon Assignment?" (middle of the screen), before a quit goes to the server.
	local confirm = Instance.new("Frame")
	confirm.Name = "AbandonConfirm"
	confirm.AnchorPoint = Vector2.new(0.5, 0.5)
	confirm.Position = UDim2.fromScale(0.5, 0.42)
	confirm.Size = UDim2.fromOffset(340, 0)
	confirm.AutomaticSize = Enum.AutomaticSize.Y
	confirm.BackgroundColor3 = C.Navy
	confirm.BackgroundTransparency = 0.02
	confirm.Visible = false
	confirm.ZIndex = 20
	corner(confirm, UDim.new(0, 18))
	padding(confirm, 20, 18)
	local confirmStroke = Instance.new("UIStroke")
	confirmStroke.Color = C.Danger
	confirmStroke.Thickness = 2
	confirmStroke.Transparency = 0.3
	confirmStroke.Parent = confirm
	local confirmLayout = Instance.new("UIListLayout")
	confirmLayout.Padding = UDim.new(0, 10)
	confirmLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	confirmLayout.SortOrder = Enum.SortOrder.LayoutOrder
	confirmLayout.Parent = confirm
	local confirmPop = Instance.new("UIScale")
	confirmPop.Name = "Pop"
	confirmPop.Parent = confirm
	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 26),
		Text = "Abandon Assignment?",
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Theme.Fonts.Heavy,
		TextSize = 22,
		ZIndex = 21,
		Parent = confirm,
	})
	label({
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "Abandoning this assignment will negatively affect your reputation. You will lose 1 reputation star and will not receive payment or XP.",
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Theme.Fonts.Medium,
		TextSize = 15,
		TextColor3 = C.OffWhite,
		ZIndex = 21,
		Parent = confirm,
	})
	local confirmButtons = Instance.new("Frame")
	confirmButtons.LayoutOrder = 3
	confirmButtons.BackgroundTransparency = 1
	confirmButtons.Size = UDim2.new(1, 0, 0, 40)
	confirmButtons.ZIndex = 21
	confirmButtons.Parent = confirm
	local keepButton = button("ContinueWorking", "Continue Working", C.Emerald)
	keepButton.Size = UDim2.new(0.5, -5, 1, 0)
	keepButton.ZIndex = 22
	keepButton.Parent = confirmButtons
	local abandonButton = button("AbandonJob", "Abandon Job", C.Danger)
	abandonButton.AnchorPoint = Vector2.new(1, 0)
	abandonButton.Position = UDim2.fromScale(1, 0)
	abandonButton.Size = UDim2.new(0.5, -5, 1, 0)
	abandonButton.ZIndex = 22
	abandonButton.Parent = confirmButtons
	confirm.Parent = gui

	-- Short message (top-center, under the job card), e.g. "+1 ★ · Mrs. Henderson's garden cleanup is done"
	local toast = label({
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, HudLayout.TOP),
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Navy,
		BackgroundTransparency = Theme.PanelTransparency,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "",
		TextSize = 16,
		Visible = false,
		Parent = gui,
	})
	corner(toast, Theme.CornerPill)
	padding(toast, 18, 0)

	-- (QA, 2026-12-24) The card keeps clear of the pills, and the message of the card (Util/HudLayout).
	-- With the card under the pills, `cardSpace` holds its room in their column: the medal and event
	-- notices go under the column's last one, so they come below the card.
	local cardSpace = Instance.new("Frame")
	cardSpace.Name = "CardSpace"
	cardSpace.LayoutOrder = 5
	cardSpace.BackgroundTransparency = 1
	cardSpace.Visible = false
	cardSpace.Parent = column
	local function placeCard()
		local scale = math.max(uiScale.Scale, 0.1)
		local heights = {}
		for _, child in column:GetChildren() do
			if child:IsA("GuiObject") and child.Visible and child ~= cardSpace then
				table.insert(heights, child.Size.Y.Offset)
			end
		end
		local screen = gui.AbsoluteSize / scale
		local right, top = HudLayout.card(screen.X, screen.Y, HudLayout.columnBottom(heights))
		tracker.Position = UDim2.new(0.5, right, 0, top)
		-- (its own height, whatever its pop is doing)
		local tall = if tracker.Visible
			then tracker.AbsoluteSize.Y / scale / math.max(trackerPop.Scale, 0.1)
			else nil
		toast.Position = UDim2.new(0.5, 0, 0, HudLayout.message(top, tall))
		cardSpace.Size = UDim2.fromOffset(HudLayout.COLUMN, tall or 0)
		cardSpace.Visible = tall ~= nil and top > HudLayout.TOP
	end
	for _, watched in
		{
			{ gui, "AbsoluteSize" },
			{ uiScale, "Scale" },
			{ bike, "Visible" },
			{ bike, "Size" },
			{ tracker, "Visible" },
			{ tracker, "AbsoluteSize" },
		} :: { { any } }
	do
		watched[1]:GetPropertyChangedSignal(watched[2]):Connect(placeCard)
	end
	placeCard()

	-- Job finished card (middle of the screen): who it was for, the pay, XP and stars.
	local reward = Instance.new("Frame")
	reward.Name = "JobReward"
	reward.AnchorPoint = Vector2.new(0.5, 0.5)
	reward.Position = UDim2.fromScale(0.5, 0.36)
	reward.Size = UDim2.fromOffset(300, 0)
	reward.AutomaticSize = Enum.AutomaticSize.Y
	reward.BackgroundColor3 = C.Navy
	reward.BackgroundTransparency = 0.04
	reward.Visible = false
	corner(reward, UDim.new(0, 18))
	padding(reward, 18, 16)
	local rewardStroke = Instance.new("UIStroke")
	rewardStroke.Color = C.Gold
	rewardStroke.Thickness = 2
	rewardStroke.Transparency = 0.3
	rewardStroke.Parent = reward
	local rewardLayout = Instance.new("UIListLayout")
	rewardLayout.Padding = UDim.new(0, 4)
	rewardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rewardLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rewardLayout.Parent = reward
	local rewardPop = Instance.new("UIScale")
	rewardPop.Name = "Pop"
	rewardPop.Parent = reward
	reward.Parent = gui
	local function centered(order: number, height: number, props: { [string]: any }): TextLabel
		local l = label(props)
		l.LayoutOrder = order
		l.Size = UDim2.new(1, 0, 0, height)
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.Parent = reward
		return l
	end
	centered(
		1,
		16,
		{ Text = "JOB COMPLETE", TextColor3 = C.Emerald, TextSize = 13, Font = Theme.Fonts.Heavy }
	)
	-- (Julie's playtest of 2026-12-20, section 7) A long job name wraps instead of being cut off.
	local rewardTitle = centered(
		2,
		22,
		{ Name = "Title", Text = "", TextSize = 17, TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y }
	)
	local rewardPay =
		centered(3, 52, { Text = "", TextColor3 = C.Gold, TextSize = 46, Font = Theme.Fonts.Heavy })
	-- Base pay, customer tip and quality, one line each (label left, amount right).
	local breakdown = Instance.new("Frame")
	breakdown.Name = "Breakdown"
	breakdown.LayoutOrder = 4
	breakdown.BackgroundColor3 = C.Navy3
	breakdown.BackgroundTransparency = 0.2
	breakdown.Size = UDim2.fromScale(1, 0)
	breakdown.AutomaticSize = Enum.AutomaticSize.Y
	corner(breakdown, UDim.new(0, 10))
	padding(breakdown, 12, 8)
	local breakdownLayout = Instance.new("UIListLayout")
	breakdownLayout.Padding = UDim.new(0, 2)
	breakdownLayout.SortOrder = Enum.SortOrder.LayoutOrder
	breakdownLayout.Parent = breakdown
	breakdown.Parent = reward
	local function line(order: number, name: string): (TextLabel, TextLabel)
		local row = Instance.new("Frame")
		row.LayoutOrder = order
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 20)
		row.Parent = breakdown
		local left = label({
			Size = UDim2.fromScale(0.7, 1),
			Text = name,
			Font = Theme.Fonts.Medium,
			TextSize = 15,
			TextColor3 = C.OffWhite,
			Parent = row,
		})
		local right = label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.5, 1),
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Right,
			Font = Theme.Fonts.Heavy,
			TextSize = 15,
			Parent = row,
		})
		return left, right
	end
	local _, rewardBase = line(1, "Base pay")
	local rewardTipName, rewardTip = line(2, "Customer tip")
	local _, rewardQuality = line(3, "Quality")
	local rewardExtras = Instance.new("Frame")
	rewardExtras.LayoutOrder = 5
	rewardExtras.BackgroundTransparency = 1
	rewardExtras.Size = UDim2.new(1, 0, 0, 30)
	rewardExtras.Parent = reward
	local extrasLayout = Instance.new("UIListLayout")
	extrasLayout.FillDirection = Enum.FillDirection.Horizontal
	extrasLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	extrasLayout.Padding = UDim.new(0, 8)
	extrasLayout.SortOrder = Enum.SortOrder.LayoutOrder
	extrasLayout.Parent = rewardExtras
	local function chip(order: number, color: Color3): TextLabel
		local l = label({
			LayoutOrder = order,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 30),
			BackgroundColor3 = color,
			BackgroundTransparency = 0,
			TextColor3 = C.Navy,
			TextXAlignment = Enum.TextXAlignment.Center,
			Font = Theme.Fonts.Heavy,
			TextSize = 16,
			Text = "",
			Parent = rewardExtras,
		})
		corner(l, Theme.CornerPill)
		padding(l, 12, 0)
		return l
	end
	local rewardXp = chip(1, C.Emerald)
	local rewardStars = chip(2, C.Gold)

	-- (The level-up card is UnlockController's: the level and everything it opens up.)

	gui.Parent = player:WaitForChild("PlayerGui")

	-- Coins fly from the job card to the cash pill. Their own ScreenGui (no UIScale), so screen
	-- positions can be used as they are.
	local coins = Instance.new("ScreenGui")
	coins.Name = "Coins"
	coins.ResetOnSpawn = false
	coins.DisplayOrder = 5
	coins.Parent = player:WaitForChild("PlayerGui")

	rescale()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	return {
		gui = gui,
		cash = cash,
		cashText = cashText,
		levelCard = levelCard,
		badgeText = badgeText,
		levelText = levelText,
		barFill = barFill,
		stars = stars,
		starsText = starsText,
		tracker = tracker,
		trackerPay = trackerPay,
		trackerName = trackerName,
		trackerStatus = trackerStatus,
		trackerHint = trackerHint,
		progressBack = progressBack,
		progressFill = progressFill,
		minTick = minTick,
		actions = actions,
		moveOnButton = moveOnButton,
		quitButton = quitButton,
		confirm = confirm,
		keepButton = keepButton,
		abandonButton = abandonButton,
		rewardBase = rewardBase,
		rewardTipName = rewardTipName,
		rewardTip = rewardTip,
		rewardQuality = rewardQuality,
		toast = toast,
		reward = reward,
		rewardTitle = rewardTitle,
		rewardPay = rewardPay,
		rewardXp = rewardXp,
		rewardStars = rewardStars,
		coins = coins,
	}
end

-- Pops a frame in from nothing, holds it, then shrinks it away.
local function showFor(frame: GuiObject, seconds: number)
	local scale = frame:FindFirstChild("Pop") :: UIScale
	scale.Scale = 0.2
	frame.Visible = true
	TweenService
		:Create(scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		:Play()
	task.delay(seconds, function()
		local out =
			TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 0,
			})
		out:Play()
		out.Completed:Wait()
		frame.Visible = false
	end)
end

local COIN_COUNT = 8

-- Coins burst out of `from` and fly to `to`; onArrive runs as each lands.
local function flyCoins(layer: ScreenGui, from: GuiObject, to: GuiObject, onArrive: () -> ())
	local start = from.AbsolutePosition + from.AbsoluteSize / 2
	local finish = to.AbsolutePosition + Vector2.new(22, to.AbsoluteSize.Y / 2)
	for i = 1, COIN_COUNT do
		local coin = Instance.new("TextLabel")
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Size = UDim2.fromOffset(26, 26)
		coin.Position = UDim2.fromOffset(start.X, start.Y)
		coin.BackgroundColor3 = C.Gold
		coin.Text = "$"
		coin.TextColor3 = C.Navy
		coin.Font = Theme.Fonts.Heavy
		coin.TextSize = 16
		corner(coin, Theme.CornerPill)
		local stroke = Instance.new("UIStroke")
		stroke.Color = C.GoldDark
		stroke.Thickness = 2
		stroke.Parent = coin
		coin.Parent = layer
		local angle = (i / COIN_COUNT) * math.pi * 2
		local burst = start + Vector2.new(math.cos(angle), math.sin(angle)) * 60
		local out =
			TweenService:Create(coin, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(burst.X, burst.Y),
			})
		out:Play()
		task.delay(0.3 + i * 0.06, function()
			local fly = TweenService:Create(
				coin,
				TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{
					Position = UDim2.fromOffset(finish.X, finish.Y),
					Size = UDim2.fromOffset(16, 16),
				}
			)
			fly:Play()
			fly.Completed:Wait()
			coin:Destroy()
			onArrive()
		end)
	end
end

-- Where the job card says to head: the stop, or the address with (playtest 2026-12-13) an
-- upstairs apartment's way in ("Maplewood Apts 2B · upstairs, back stairs").
local function headTo(current: any): string
	if current.stopName then
		return current.stopName
	elseif type(current.unitHint) == "string" then
		return `{current.address}  ·  {current.unitHint}`
	end
	return current.address
end

-- (Level 11, Julie 2026-12-19 late, L6) The work, named on the way: "  ·  a floor sweep, inside".
local function workWords(current: any): string
	if type(current.work) ~= "string" or current.work == "" then
		return ""
	end
	return `  ·  {current.work}{if current.inside == true then ", inside" else ""}`
end

function HudController.Start()
	local hud = buildHud()

	-- (Level 11 fix 3) The card's instruction, and the tip hint on its own line under it (none: hidden).
	local function setStatus(line: string, hint: string?)
		hud.trackerStatus.Text = line
		hud.trackerHint.Text = hint or ""
		hud.trackerHint.Visible = hint ~= nil and hint ~= ""
	end

	-- Cash counts up/down smoothly to the new value.
	local shownCash = Instance.new("NumberValue")
	shownCash.Changed:Connect(function(v)
		hud.cashText.Text = Format.cash(v)
	end)
	-- After a job, the cash waits for the reward coins to land before it counts up.
	local cashHoldUntil = 0
	local cashWaiting = false
	local function refreshCash(animate: boolean)
		local target = player:GetAttribute("Cash") or 0
		local wait = cashHoldUntil - os.clock()
		if animate and wait > 0 then
			if not cashWaiting then
				cashWaiting = true
				task.delay(wait, function()
					cashWaiting = false
					refreshCash(true)
				end)
			end
			return
		end
		if animate and target ~= shownCash.Value then
			popAnim(hud.cash, if target > shownCash.Value then C.EmeraldDark else C.Danger)
			TweenService:Create(shownCash, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Value = target })
				:Play()
		else
			shownCash.Value = target
			hud.cashText.Text = Format.cash(target)
		end
	end

	local lastLevel = 0
	local function refreshLevel(animate: boolean)
		local level = player:GetAttribute("Level") or 1
		local into = player:GetAttribute("XPIntoLevel") or 0
		local forNext = player:GetAttribute("XPForNext") or 0
		hud.badgeText.Text = tostring(level)
		hud.levelText.Text = if forNext > 0
			then `Level {level} · {into}/{forNext} XP`
			else `Level {level} · MAX`
		local fraction = if forNext > 0 then math.clamp(into / forNext, 0, 1) else 1
		if animate then
			TweenService:Create(hud.barFill, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
				Size = UDim2.fromScale(fraction, 1),
			}):Play()
			if level > lastLevel and lastLevel > 0 then
				popAnim(hud.levelCard :: Frame, nil)
			end
		else
			hud.barFill.Size = UDim2.fromScale(fraction, 1)
		end
		lastLevel = level
	end

	local lastStars = 0
	local function refreshStars(animate: boolean)
		local count = player:GetAttribute("Stars") or 0
		hud.starsText.Text = tostring(count)
		if animate and count ~= lastStars then
			popAnim(hud.stars, if count > lastStars then C.GoldDark else C.Danger)
		end
		lastStars = count
	end

	local function showWhenLoaded()
		if player:GetAttribute("DataLoaded") ~= true then
			return
		end
		refreshCash(false)
		refreshLevel(false)
		refreshStars(false)
		hud.gui.Enabled = true
	end

	player:GetAttributeChangedSignal("DataLoaded"):Connect(showWhenLoaded)
	player:GetAttributeChangedSignal("Cash"):Connect(function()
		refreshCash(true)
	end)
	-- XPIntoLevel/XPForNext/Level are set together; listen to TotalXP so we refresh once per change.
	player:GetAttributeChangedSignal("TotalXP"):Connect(function()
		refreshLevel(true)
	end)
	player:GetAttributeChangedSignal("Stars"):Connect(function()
		refreshStars(true)
	end)
	showWhenLoaded()

	-- Active job tracker and messages
	local job: { [string]: any }? = nil
	local toastToken = 0
	local function showToast(message: string)
		toastToken += 1
		local token = toastToken
		hud.toast.Text = message
		hud.toast.Visible = true
		popAnim(hud.toast :: any, nil)
		task.delay(3.5, function()
			if toastToken == token then
				hud.toast.Visible = false
			end
		end)
	end
	-- The toast needs a Pop scale like the pills
	local toastPop = Instance.new("UIScale")
	toastPop.Name = "Pop"
	toastPop.Parent = hud.toast

	-- Work progress: the bar fills as the current step's spots are cleared (counted by the
	-- server). Jobs with several steps say which step: "Step 2 of 4 · Rake the leaves · 40%".
	local lastStep = 0
	local deliveryLine: string? = nil -- what to do now on a delivery; the tip's time goes under it
	local function setProgress(step: number, cleared: number, needed: number, minimum: number?)
		local current = job
		local def = current and Jobs[current.jobId]
		local steps = if def then def.steps else {}
		local stepDef = steps[step]
		local fraction = if needed > 0 then math.clamp(cleared / needed, 0, 1) else 0
		-- Past the minimum (but not all done) the player may move on, or keep going for a tip.
		local least = minimum or needed
		local canMoveOn = needed > 0 and cleared >= least and cleared < needed
		hud.minTick.Visible = needed > 0 and least < needed
		hud.minTick.Position = UDim2.fromScale(if needed > 0 then least / needed else 1, 0.5)
		local wasShown = hud.moveOnButton.Visible
		hud.moveOnButton.Visible = canMoveOn
		hud.moveOnButton.Text = if stepDef and stepDef.moveOnLabel
			then stepDef.moveOnLabel
			elseif step >= #steps then "Finish job  ✓"
			else "Next step  ›"
		if canMoveOn and not wasShown then
			popAnim(hud.tracker :: any, C.EmeraldDark)
		end
		-- A new step starts the bar from empty instead of sliding back.
		if step ~= lastStep then
			hud.progressFill.Size = UDim2.fromScale(0, 1)
			if lastStep ~= 0 and hud.tracker.Visible then
				popAnim(hud.tracker :: any, C.EmeraldDark)
			end
			lastStep = step
		end
		TweenService:Create(hud.progressFill, TweenInfo.new(0.15), { Size = UDim2.fromScale(fraction, 1) })
			:Play()
		local what = if stepDef then stepDef.label else "Get to work"
		-- "Walk {dog}": the dog's name from the customer.
		local npc = current and NPCs[current.npcId]
		what = string.gsub(what, "{dog}", if npc and npc.dog then npc.dog.name else "the dog")
		-- "Deliver to {place}": where the grocery order goes.
		what =
			string.gsub(what, "{place}", if current and current.place then current.place else "the customer")
		local hint = if stepDef and stepDef.hint then stepDef.hint else "100% earns a bigger tip"
		if #steps > 1 then
			what = `Step {step} of {#steps}  ·  {what}`
		end
		-- A walk counts stops, not a percentage.
		local done = if stepDef and stepDef.kind == "Drop"
			then "hand it over on foot"
			elseif stepDef and stepDef.kind == "Stop" then (if canMoveOn
				then `{cleared} of {needed}`
				else `stop {math.min(cleared + 1, needed)} of {needed}`)
			else `{math.floor(fraction * 100)}%`
		-- (Level 11 fix 3) line 1 is the step and its progress; line 2 the hint, where one was shown
		deliveryLine = nil
		if fraction >= 1 and step >= #steps then
			setStatus("Finishing up…")
		elseif current and stepDef and stepDef.orders then
			-- (Level 12) orders loaded into parked cars; the tip's line only if they're timed
			local line = JobCard.order(cleared, needed, current.stopName)
			if current.dueAt then
				deliveryLine = line
				setStatus(line, JobCard.tip(current.dueAt - os.clock(), current.lateAt - os.clock()))
			else
				setStatus(line)
			end
		elseif current and stepDef and current.dueAt and current.place then
			-- (Julie, 2026-12-24) a delivery: what to do now, on every step (Util/JobCard)
			local line = JobCard.delivery({
				step = step,
				steps = #steps,
				label = stepDef.label,
				place = current.place,
				cleared = cleared,
				needed = needed,
				putAway = stepDef.putAway ~= nil,
				packages = tonumber(current.packages),
				delivered = tonumber(current.delivered),
				pickup = current.pickingUp == true,
			})
			deliveryLine = line
			setStatus(line, JobCard.tip(current.dueAt - os.clock(), current.lateAt - os.clock()))
		elseif canMoveOn then
			setStatus(`{what}  ·  {done}`, hint)
		else
			setStatus(`{what}  ·  {done}`)
		end
	end
	Net.event("JobProgress").OnClientEvent
		:Connect(
			function(step: unknown, cleared: unknown, needed: unknown, _refused: unknown, minimum: unknown)
				if
					job
					and job.phase == "Working"
					and type(step) == "number"
					and type(cleared) == "number"
					and type(needed) == "number"
				then
					setProgress(step, cleared, needed, tonumber(minimum))
				end
			end
		)

	-- Next step / Finish job: the server checks the minimum again.
	hud.moveOnButton.Activated:Connect(function()
		if job and hud.moveOnButton.Visible then
			hud.moveOnButton.Visible = false
			Net.event("JobCommand"):FireServer("MoveOn")
		end
	end)
	-- Quit: ask first. Only "Abandon Job" sends the quit (the server takes the star once).
	hud.quitButton.Activated:Connect(function()
		if job then
			hud.confirm.Visible = true
			popAnim(hud.confirm :: any, nil)
		end
	end)
	hud.keepButton.Activated:Connect(function()
		hud.confirm.Visible = false
	end)
	hud.abandonButton.Activated:Connect(function()
		hud.confirm.Visible = false
		if job then
			Net.event("JobCommand"):FireServer("Quit")
		end
	end)

	-- "Cha-ching" when a job pays (only this player hears it).
	local chaChing = Instance.new("Sound")
	chaChing.Name = "CashSound"
	chaChing.SoundId = Sounds.Cash
	chaChing.Volume = 0.4 -- (0.7 was a little loud, 2026-12-13)
	chaChing.Parent = SoundService
	-- the background sounds dip while it plays (it plays as a copy, so it says when it started)
	chaChing:AddTag(Ambience.KEEP_AUDIBLE_TAG)

	-- Job finished: the reward card, coins flying to the cash, and a level-up banner.
	-- Vehicle messages (VehicleService): why you got off, why it can't come out here, and so on.
	Net.event("VehicleUpdate").OnClientEvent:Connect(function(info: unknown)
		local message = type(info) == "table" and (info :: any).message
		if type(message) == "string" and message ~= "" then
			showToast(`🚲  {message}`)
		end
	end)

	Net.event("JobReward").OnClientEvent:Connect(function(info: unknown)
		if type(info) ~= "table" then
			return
		end
		local r = info :: { [string]: any }
		local def, npc = Jobs[r.jobId], NPCs[r.npcId]
		if not def then
			return
		end
		hud.tracker.Visible = false
		-- Under "JOB COMPLETE", so the job's own name reads right whatever it is: "Mrs. Becker's
		-- storefront windows", "Mr. Brooks's fence painting".
		hud.rewardTitle.Text = if npc
			then `{npc.displayName}'s {string.lower(def.displayName)}`
			else def.displayName
		local pay = tonumber(r.pay) or 0
		local tip = tonumber(r.tip) or 0
		hud.rewardPay.Text = `+{Format.cash(tonumber(r.total) or pay + tip)}`
		hud.rewardBase.Text = Format.cash(pay)
		local share = math.floor((tonumber(r.tipShare) or 0) * 100 + 0.5)
		hud.rewardTipName.Text = if share > 0 then `Customer tip  ({share}%)` else "Customer tip"
		hud.rewardTip.Text = if tip > 0 then `+{Format.cash(tip)}` else "—"
		hud.rewardTip.TextColor3 = if tip > 0 then C.Gold else C.OffWhite
		local quality = tonumber(r.quality) or 0
		hud.rewardQuality.Text = if type(r.tier) == "string" then `{quality}%  ·  {r.tier}` else `{quality}%`
		hud.rewardQuality.TextColor3 = if quality >= 100 then C.Emerald else C.White
		hud.rewardXp.Text = `+{r.xp} XP`
		local stars = tonumber(r.stars) or 0
		hud.rewardStars.Visible = stars > 0
		hud.rewardStars.Text = `+{stars} ★`
		cashHoldUntil = os.clock() + 0.9
		hud.confirm.Visible = false
		showFor(hud.reward, 3.4)
		if Sounds.Cash ~= "" then
			chaChing:SetAttribute("PlayedAt", os.clock())
			SoundService:PlayLocalSound(chaChing)
		end
		task.delay(0.35, function()
			local landed = 0
			flyCoins(hud.coins, hud.rewardPay, hud.cash, function()
				landed += 1
				if landed == 1 then
					refreshCash(true)
				end
				popAnim(hud.cash, nil)
			end)
		end)
		if r.leveledUp then
			-- the level pill pops; UnlockController's card follows once this card has gone
			task.delay(3.9, function()
				popAnim(hud.levelCard :: Frame, C.GoldDark)
			end)
		end
	end)

	Net.event("JobUpdate").OnClientEvent:Connect(function(info: unknown, message: unknown)
		local previous = job
		job = if type(info) == "table" and typeof((info :: any).target) == "Vector3" then info :: any else nil
		local current = job
		if current and type(current.dueIn) == "number" then
			-- A delivery: when the full tip runs out, and when the smaller one does.
			current.dueAt = os.clock() + current.dueIn
			current.lateAt = current.dueAt + (tonumber(current.targetSeconds) or 0) * 0.5
		end
		if current then
			local def, npc = Jobs[current.jobId], NPCs[current.npcId]
			hud.trackerPay.Text = if def
				then Format.cash((DogWalks.terms(def, tonumber(current.dogs))))
				else ""
			hud.trackerName.Text =
				titleLine(if def then def.displayName else "Job", if npc then npc.displayName else "")
			local working = current.phase == "Working"
			hud.progressBack.Visible = working
			if working then
				local cleared = tonumber(current.clearedCount) or 0
				setProgress(
					tonumber(current.step) or 1,
					cleared,
					tonumber(current.needed) or 0,
					tonumber(current.minimum)
				)
			else
				lastStep = 0
				deliveryLine = nil
				hud.moveOnButton.Visible = false
				setStatus(`📍 {headTo(current)}{workWords(current)}`)
			end
			hud.tracker.Visible = true
			hud.toast.Visible = false
			if not previous or previous.phase ~= current.phase then
				popAnim(hud.tracker :: any, if working then C.EmeraldDark else nil)
			end
		else
			lastStep = 0
			deliveryLine = nil
			hud.tracker.Visible = false
			hud.confirm.Visible = false
		end
		if type(message) == "string" then
			showToast(message)
		elseif
			current
			and current.phase == "Working"
			and (not previous or previous.phase ~= "Working")
			and type(current.gear) == "table"
		then
			-- The work starts with a pro tool: say so, so the player knows it's helping.
			local names = {}
			for _, id in current.gear do
				local item = Items.get(id)
				if item then
					table.insert(names, Items.fullName(item))
				end
			end
			if #names > 0 then
				showToast(`🧰 Using your {table.concat(names, " and ")}`)
			end
		end
	end)

	-- While heading to the job, keep the distance current; on a delivery, the time left for a tip.
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		local current = job
		if elapsed < 0.2 or not current then
			return
		end
		elapsed = 0
		if current.phase == "Working" and deliveryLine then
			-- only the tip's line changes with the clock: the instruction stays (Julie, 2026-12-24)
			local now = os.clock()
			setStatus(deliveryLine, JobCard.tip(current.dueAt - now, current.lateAt - now))
			return
		elseif current.phase ~= "Travel" then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local distance = if root
			then Vector3.new(current.target.X - root.Position.X, 0, current.target.Z - root.Position.Z).Magnitude
			else 0
		-- (L6) the distance first, so the part that changes as the player moves is never cut off
		-- (Department 12's fix 3 lays the card out): "📍 121 m · Junction Freight & Parcel · a floor
		-- sweep, inside"
		setStatus(`📍 {Format.distance(distance)}  ·  {headTo(current)}{workWords(current)}`)
	end)
end

return HudController
