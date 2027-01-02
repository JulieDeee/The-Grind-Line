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
local JobBar = require(ReplicatedStorage.Shared.Util.JobBar)
local JobCard = require(ReplicatedStorage.Shared.Util.JobCard)
local PropertyPages = require(ReplicatedStorage.Shared.Util.PropertyPages)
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
local QUIT_WIDTH, LATER_WIDTH = 78, 128 -- Quit's, and "Carry on later"'s in its place
local REWARD_WIDTH, REWARD_PAD = 300, 18
local REWARD_ROOM = REWARD_WIDTH - 2 * REWARD_PAD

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

-- (Julie, 2026-12-28) "Step 2 of 5  ·  Wash the windows  ·  3 of 10 windows" on one line; where that's too long
-- the count is said shorter ("3 of 10"), so its last word is never on a line alone and the card keeps its height.
local STATUS_SIZE = 13
local function countOn(what: string, count: string, brief: string?): string
	local one = `{what}  ·  {count}`
	local width =
		TextService:GetTextSize(one, STATUS_SIZE, Theme.Fonts.Medium, Vector2.new(math.huge, math.huge)).X
	return if brief and width > (TRACKER_WIDTH - 2 * TRACKER_PAD) * TITLE_FIT then brief else count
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

-- (Julie, 2026-12-25) For a player on a touch screen the job card folds to a slim bar (Util/JobBar).
-- Roblox's PreferredInput says who that is, whatever the screen's size.
local function onTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- A text's width on the bar, with a little to spare: scaled down on phones, small text can come out
-- wider than measured.
local function barText(text: string, size: number, heavy: boolean): number
	local font = if heavy then Theme.Fonts.Heavy else Theme.Fonts.Bold
	return math.ceil(TextService:GetTextSize(text, size, font, Vector2.new(math.huge, math.huge)).X * 1.02)
end

-- (Level 17, off; Department 12) On a visit of the player's own company its name stands before the stop: "LONG LAWN
-- COMPANY  ·  STOP 2 OF 3". One too wide for the line is left out on the job card; the reward gives it its own line.
local function withCompany(company: unknown, says: string, room: number, heavy: boolean): (string, boolean)
	if type(company) ~= "string" or company == "" then
		return says, false
	end
	local name = string.upper(company)
	local both = `{name}  ·  {says}`
	if barText(both, if heavy then 13 else 11, heavy) <= room then
		return both, false
	end
	return if heavy then `{name}\n{says}` else says, heavy
end

-- The bar itself, inside the job card: the card's only part while it's folded. `draw` puts the words
-- on it and says how wide it is.
local function buildBar(tracker: Frame)
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.LayoutOrder = 0
	bar.BackgroundTransparency = 1
	bar.Size = UDim2.new(1, 0, 0, HudLayout.BAR)
	bar.Visible = false
	bar.Parent = tracker
	local function part(name: string, color: Color3): TextLabel
		return label({
			Name = name,
			AnchorPoint = Vector2.new(0, 0.5),
			Text = "",
			TextColor3 = color,
			TextSize = JobBar.TEXT,
			Visible = false,
			Parent = bar,
		})
	end
	local pin = part("Pin", C.White)
	pin.Text = "📍"
	local name = part("Words", C.White)
	local count = part("Count", C.Emerald)
	local tip = part("Tip", C.Gold)
	local moveOn = Instance.new("TextButton")
	moveOn.Name = "BarMoveOn"
	moveOn.AnchorPoint = Vector2.new(0, 0.5)
	moveOn.BackgroundColor3 = C.EmeraldDark
	moveOn.Font = Theme.Fonts.Heavy
	moveOn.TextSize = JobBar.BUTTON_TEXT
	moveOn.TextColor3 = C.White
	moveOn.Text = ""
	moveOn.Visible = false
	corner(moveOn, Theme.CornerPill)
	moveOn.Parent = bar
	local line = Instance.new("Frame")
	line.Name = "Line"
	line.AnchorPoint = Vector2.new(0.5, 1)
	line.Position = UDim2.new(0.5, 0, 1, -2)
	line.Size = UDim2.new(1, -2 * JobBar.PAD, 0, 4)
	line.BackgroundColor3 = C.White
	line.BackgroundTransparency = 0.85
	line.Visible = false
	corner(line, Theme.CornerPill)
	line.Parent = bar
	local done = Instance.new("Frame")
	done.Name = "Done"
	done.Size = UDim2.fromScale(0, 1)
	done.BackgroundColor3 = C.Emerald
	corner(done, Theme.CornerPill)
	done.Parent = line

	local function draw(words: JobBar.Words): number
		local laid = JobBar.lay(words, barText, HudLayout.BAR_WIDEST)
		-- (the words sit a little high, clear of the line)
		local up = if words.line then -2 else 0
		local function place(o: GuiObject, at: { x: number, width: number }?, height: number)
			o.Visible = at ~= nil
			if at then
				o.Position = UDim2.new(0, at.x, 0.5, up)
				o.Size = UDim2.fromOffset(at.width, height)
			end
		end
		place(pin, if laid.pin then { x = laid.pin, width = JobBar.PIN } else nil, 24)
		place(name, laid.name, 24)
		name.Text = if laid.name then laid.name.text else ""
		name.TextSize = if laid.name then laid.name.size else JobBar.TEXT
		place(count, laid.count, 24)
		count.Text = laid.said or ""
		place(tip, laid.tip, 24)
		tip.Text = words.tip or ""
		tip.TextColor3 = if words.late then C.OffWhite else C.Gold
		place(moveOn, laid.button, 28)
		moveOn.Text = words.button or ""
		line.Visible = words.line ~= nil
		return laid.width
	end
	return { frame = bar, moveOn = moveOn, done = done, draw = draw }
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

	-- A finger's room around the job card or its bar: a tap opens the card, and a second one closes it.
	-- It's under them, so the card's own buttons take their taps first.
	local jobTap = Instance.new("TextButton")
	jobTap.Name = "JobTap"
	jobTap.AnchorPoint = Vector2.new(0.5, 0)
	jobTap.BackgroundTransparency = 1
	jobTap.Text = ""
	jobTap.AutoButtonColor = false
	jobTap.ZIndex = 0
	jobTap.Visible = false
	jobTap.Parent = gui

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
	local trackerCorner = tracker:FindFirstChildOfClass("UICorner") :: UICorner
	local trackerPadding = tracker:FindFirstChildOfClass("UIPadding") :: UIPadding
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
	local trackerKind = label({
		Name = "Kind",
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
		TextSize = STATUS_SIZE,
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
	moveOnButton.Size = UDim2.new(1, -(QUIT_WIDTH + 8), 0, 32)
	moveOnButton.Visible = false
	moveOnButton.Parent = actions
	local quitButton = button("Quit", "Quit", C.Navy3)
	quitButton.AnchorPoint = Vector2.new(1, 0.5)
	quitButton.Position = UDim2.fromScale(1, 0.5)
	quitButton.Size = UDim2.fromOffset(QUIT_WIDTH, 32)
	quitButton.TextColor3 = C.OffWhite
	quitButton.Parent = actions
	local quitStroke = Instance.new("UIStroke")
	quitStroke.Color = C.Danger
	quitStroke.Transparency = 0.4
	quitStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	quitStroke.Parent = quitButton
	-- (Level 15) On the way to a stop of a whole property "Carry on later" is in Quit's place. It costs
	-- nothing, so it isn't red; nothing's beside it then.
	local function nameQuit(words: string, free: boolean)
		quitButton.Text = words
		quitButton.Size = UDim2.fromOffset(if free then LATER_WIDTH else QUIT_WIDTH, 32)
		quitStroke.Color = if free then C.OffWhite else C.Danger
	end

	local bar = buildBar(tracker)
	-- Room for a finger over each of the card's small buttons on a touch screen, drawn no bigger.
	local reaches: { TextButton } = {}
	local function reach(over: TextButton): TextButton
		local r = Instance.new("TextButton")
		r.Name = "Reach"
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.BackgroundTransparency = 1
		r.Text = ""
		r.AutoButtonColor = false
		r.Visible = false
		r.Parent = over
		table.insert(reaches, r)
		return r
	end
	local moveOnReach, quitReach, barReach = reach(moveOnButton), reach(quitButton), reach(bar.moveOn)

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
	-- (2026-12-27) On a layer of its own: on a phone the driving buttons (the pickup's and the forklift's,
	-- layer 6) covered part of "Abandon Job". Still under the phone (10).
	local question = Instance.new("ScreenGui")
	question.Name = "HudQuestion"
	question.ResetOnSpawn = false
	question.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	question.DisplayOrder = 8
	local questionScale = Instance.new("UIScale")
	questionScale.Scale = uiScale.Scale
	questionScale.Parent = question
	uiScale:GetPropertyChangedSignal("Scale"):Connect(function()
		questionScale.Scale = uiScale.Scale
	end)
	confirm.Parent = question
	question.Parent = player:WaitForChild("PlayerGui")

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
	local folded, barWide = false, 0 -- (the slim bar in the card's place, and its width)
	local function placeCard()
		local scale = math.max(uiScale.Scale, 0.1)
		local heights = {}
		for _, child in column:GetChildren() do
			if child:IsA("GuiObject") and child.Visible and child ~= cardSpace then
				table.insert(heights, child.Size.Y.Offset)
			end
		end
		local screen = gui.AbsoluteSize / scale
		local right, top = HudLayout.card(
			screen.X,
			screen.Y,
			HudLayout.columnBottom(heights),
			if folded then HudLayout.BAR_WIDEST else HudLayout.CARD
		)
		tracker.Position = UDim2.new(0.5, right, 0, top)
		-- (its own height, whatever its pop is doing)
		local tall = if not tracker.Visible
			then nil
			elseif folded then HudLayout.BAR
			else tracker.AbsoluteSize.Y / scale / math.max(trackerPop.Scale, 0.1)
		toast.Position = UDim2.new(0.5, 0, 0, HudLayout.message(top, tall))
		cardSpace.Size = UDim2.fromOffset(HudLayout.COLUMN, tall or 0)
		cardSpace.Visible = tall ~= nil and top > HudLayout.TOP
		-- a finger's room, on a touch screen only
		local touch = onTouch()
		jobTap.Visible = touch and tall ~= nil
		local tapTop, tapTall = HudLayout.reach(top, tall or 0, scale)
		jobTap.Position = UDim2.new(0.5, right, 0, tapTop)
		jobTap.Size = UDim2.fromOffset(math.max(if folded then barWide else TRACKER_WIDTH, tapTall), tapTall)
		for _, r in reaches do
			r.Visible = touch
			r.Size = UDim2.new(1, 0, 0, math.ceil(HudLayout.TAP / scale))
		end
	end
	-- Folded, the card is the bar alone; open, it's the whole card. `shows` are the parts of the whole
	-- card that come and go with the work.
	local shows = { hint = false, progress = false }
	local function dressCard()
		for _, part in { header, trackerName, trackerStatus, actions } :: { GuiObject } do
			part.Visible = not folded
		end
		trackerHint.Visible = shows.hint and not folded
		progressBack.Visible = shows.progress and not folded
		bar.frame.Visible = folded
	end
	local function fold(on: boolean)
		folded = on
		dressCard()
		local side, ends = if on then 0 else TRACKER_PAD, if on then 0 else 10
		trackerPadding.PaddingLeft, trackerPadding.PaddingRight = UDim.new(0, side), UDim.new(0, side)
		trackerPadding.PaddingTop, trackerPadding.PaddingBottom = UDim.new(0, ends), UDim.new(0, ends)
		trackerCorner.CornerRadius = if on then Theme.CornerPill else Theme.CornerCard
		tracker.AutomaticSize = if on then Enum.AutomaticSize.None else Enum.AutomaticSize.Y
		tracker.Size = if on
			then UDim2.fromOffset(barWide, HudLayout.BAR)
			else UDim2.fromOffset(TRACKER_WIDTH, 0)
		placeCard()
	end
	local function drawBar(words: JobBar.Words)
		barWide = bar.draw(words)
		if folded then
			tracker.Size = UDim2.fromOffset(barWide, HudLayout.BAR)
			placeCard()
		end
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
	reward.Size = UDim2.fromOffset(REWARD_WIDTH, 0)
	reward.AutomaticSize = Enum.AutomaticSize.Y
	reward.BackgroundColor3 = C.Navy
	reward.BackgroundTransparency = 0.04
	reward.Visible = false
	corner(reward, UDim.new(0, 18))
	padding(reward, REWARD_PAD, 16)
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
	local rewardKind = centered(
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
	-- (Level 15) the last stop of a whole property: what they all paid
	local rewardAllName, rewardAll = line(4, "")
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
		trackerKind = trackerKind,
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
		nameQuit = nameQuit,
		moveOnReach = moveOnReach,
		quitReach = quitReach,
		barMoveOn = bar.moveOn,
		barReach = barReach,
		barDone = bar.done,
		jobTap = jobTap,
		shows = shows,
		dressCard = dressCard,
		fold = fold,
		isFolded = function(): boolean
			return folded
		end,
		drawBar = drawBar,
		confirm = confirm,
		keepButton = keepButton,
		abandonButton = abandonButton,
		rewardBase = rewardBase,
		rewardTipName = rewardTipName,
		rewardTip = rewardTip,
		rewardQuality = rewardQuality,
		rewardKind = rewardKind,
		rewardAllName = rewardAllName,
		rewardAll = rewardAll,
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

-- (Level 17, off; Department 12) A short message under the job card, as the server's own (BusinessApp's).
local sayHere: ((message: string) -> ())? = nil
function HudController.Say(message: string)
	if sayHere then
		sayHere(message)
	end
end

function HudController.Start()
	local hud = buildHud()

	-- (Level 11 fix 3) The card's instruction, and the tip hint on its own line under it (none: hidden).
	local function setStatus(line: string, hint: string?)
		hud.trackerStatus.Text = line
		hud.trackerHint.Text = hint or ""
		hud.shows.hint = hint ~= nil and hint ~= ""
		hud.dressCard()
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
	local course: { [string]: any }? = nil -- (Level 14) a course they're on now (showCourse)
	local toastToken = 0
	local function showToast(message: string)
		toastToken += 1
		local token = toastToken
		-- (Level 18: "Ben finished Commons Flower Beds", and what it brought in under it: two lines, a little longer)
		local two = string.find(message, "\n", 1, true) ~= nil
		hud.toast.Size = UDim2.fromOffset(0, if two then 58 else 40)
		hud.toast.Text = message
		hud.toast.Visible = true
		popAnim(hud.toast :: any, nil)
		task.delay(if two then 5 else 3.5, function()
			if toastToken == token then
				hud.toast.Visible = false
			end
		end)
	end
	sayHere = showToast
	-- The toast needs a Pop scale like the pills
	local toastPop = Instance.new("UIScale")
	toastPop.Name = "Pop"
	toastPop.Parent = hud.toast

	-- (Julie, 2026-12-25) On a touch screen the card is a slim bar (Util/JobBar). The whole card shows at
	-- a new job or step, and when the bar is tapped; it folds again by itself.
	local cardTurn = 0
	local openedAt = 0
	local barWords: JobBar.Words? = nil
	local barDrawn = ""
	local barLine: number? = nil
	local barButtonAt = 0 -- when the bar's own button came up
	local function sayOnBar(words: JobBar.Words?)
		if words and words.button and not (barWords and barWords.button) then
			barButtonAt = os.clock()
		end
		barWords = words
		if not words or not onTouch() then
			barDrawn, barLine = "", nil
			return
		end
		local now =
			table.concat({ words.forms[1], words.count or "", words.tip or "", words.button or "" }, "\n")
		if now ~= barDrawn then
			barDrawn = now
			hud.drawBar(words)
		end
		if words.line ~= barLine then
			barLine = words.line
			TweenService:Create(hud.barDone, TweenInfo.new(0.15), {
				Size = UDim2.fromScale(words.line or 0, 1),
			}):Play()
		end
	end
	local function closeCard()
		cardTurn += 1
		if onTouch() and not hud.isFolded() then
			barButtonAt = os.clock()
			hud.fold(true)
			popAnim(hud.tracker :: any, nil)
		end
	end
	local function openCard(seconds: number)
		cardTurn += 1
		local turn = cardTurn
		openedAt = os.clock()
		hud.fold(false)
		if onTouch() then
			task.delay(seconds, function()
				if cardTurn == turn then
					closeCard()
				end
			end)
		end
	end
	hud.jobTap.Activated:Connect(function()
		if not (job or course) then
			return
		elseif hud.isFolded() then
			openCard(JobBar.LOOK)
			popAnim(hud.tracker :: any, nil)
		elseif os.clock() - openedAt >= JobBar.SETTLE then
			closeCard()
		end
	end)
	-- A tablet's keyboard, or a finger on a laptop's screen: the card follows what's in use.
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if onTouch() then
			sayOnBar(barWords)
			closeCard()
		else
			cardTurn += 1
			hud.fold(false)
		end
	end)

	-- Work progress: the bar fills as the current step's spots are cleared (counted by the
	-- server). Jobs with several steps say which step: "Step 2 of 4 · Rake the leaves · 40%".
	local lastStep = 0
	local deliveryLine: string? = nil -- what to do now on a delivery; the tip's time goes under it
	-- `count`: what the server counts in place of the percentage, windows or the last pieces (JobBar.counted).
	local function setProgress(
		step: number,
		cleared: number,
		needed: number,
		minimum: number?,
		count: unknown
	)
		local current = job
		local def = current and Jobs[current.jobId]
		local steps = if def then def.steps else {}
		local stepCount = (current and tonumber(current.steps)) or #steps -- (Level 14: a detail on one lot)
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
			elseif step >= stepCount then "Finish job  ✓"
			else "Next step  ›"
		if canMoveOn and not wasShown then
			popAnim(hud.tracker :: any, C.EmeraldDark)
		end
		-- A new step starts the bar from empty instead of sliding back.
		if step ~= lastStep then
			hud.progressFill.Size = UDim2.fromScale(0, 1)
			hud.barDone.Size = UDim2.fromScale(0, 1)
			barLine = nil
			if lastStep ~= 0 and hud.tracker.Visible then
				openCard(JobBar.NEW)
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
		local clean = if canMoveOn then JobBar.clean(count) else nil
		if clean then
			hint = `{clean}  ·  {hint}` -- (Julie, 2026-12-29) the percentage above, the windows here
		end
		local counted, brief = JobBar.counted(count, canMoveOn)
		sayOnBar(JobBar.work({
			label = what,
			kind = stepDef and stepDef.kind,
			place = current and current.place,
			stop = current and current.stopName,
			cleared = cleared,
			needed = needed,
			putAway = stepDef and stepDef.putAway ~= nil,
			orders = stepDef and stepDef.orders == true,
			pickup = current and current.pickingUp == true,
			finishing = fraction >= 1 and step >= stepCount,
			moveOn = if canMoveOn then hud.moveOnButton.Text else nil,
			full = if current and current.dueAt then current.dueAt - os.clock() else nil,
			smaller = if current and current.dueAt then current.lateAt - os.clock() else nil,
			at = if current and current.stop then PropertyPages.at(current.stop) else nil,
			count = counted,
			brief = brief,
		}))
		if stepCount > 1 then
			what = `Step {step} of {stepCount}  ·  {what}`
		end
		-- A walk counts stops, not a percentage.
		local done = if stepDef and stepDef.kind == "Drop"
			then "hand it over on foot"
			elseif stepDef and stepDef.kind == "Stop" then (if canMoveOn
				then `{cleared} of {needed}`
				else `stop {math.min(cleared + 1, needed)} of {needed}`)
			elseif stepDef and stepDef.kind == "Forklift" then `{cleared} of {needed}` -- (Level 14) pallets
			elseif counted then countOn(what, counted, brief) -- (Julie, 2026-12-28) "3 of 10 windows"
			else JobBar.percent(cleared, needed)
		-- (Level 11 fix 3) line 1 is the step and its progress; line 2 the hint, where one was shown
		deliveryLine = nil
		if fraction >= 1 and step >= stepCount then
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
				steps = stepCount,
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
		elseif canMoveOn or (onTouch() and hud.minTick.Visible) then
			-- (a phone's card is only opened to look at: the tip's hint is there from the start)
			setStatus(`{what}  ·  {done}`, hint)
		else
			setStatus(`{what}  ·  {done}`)
		end
	end
	Net.event("JobProgress").OnClientEvent:Connect(
		function(
			step: unknown,
			cleared: unknown,
			needed: unknown,
			_refused: unknown,
			minimum: unknown,
			count: unknown
		)
			if
				job
				and job.phase == "Working"
				and type(step) == "number"
				and type(cleared) == "number"
				and type(needed) == "number"
			then
				setProgress(step, cleared, needed, tonumber(minimum), count)
			end
		end
	)

	-- Next step / Finish job: the server checks the minimum again.
	local function moveOn()
		if job and hud.moveOnButton.Visible then
			hud.moveOnButton.Visible = false
			if barWords and barWords.button then
				local words = table.clone(barWords)
				words.button = nil
				sayOnBar(words)
			end
			Net.event("JobCommand"):FireServer("MoveOn")
		end
	end
	hud.moveOnButton.Activated:Connect(moveOn)
	hud.moveOnReach.Activated:Connect(moveOn)
	-- the bar's own: not for a finger that was on its way to the bar when the button came up there
	local function moveOnFromBar()
		if os.clock() - barButtonAt >= JobBar.SETTLE then
			moveOn()
		end
	end
	hud.barMoveOn.Activated:Connect(moveOnFromBar)
	hud.barReach.Activated:Connect(moveOnFromBar)
	-- Quit: ask first. Only "Abandon Job" sends the quit (the server takes the star once).
	local function askQuit()
		if job and job.stop and job.stop.free then
			-- (Level 15) on the way to a whole property's next stop: "Carry on later" costs nothing either
			Net.event("JobCommand"):FireServer("Later")
		elseif job then
			hud.confirm.Visible = true
			popAnim(hud.confirm :: any, nil)
		elseif course then
			-- (Level 14) leaving a course costs nothing and keeps the stages passed: no question
			Net.event("TrainingAction"):FireServer("Leave", course.id)
		end
	end
	hud.quitButton.Activated:Connect(askQuit)
	hud.quitReach.Activated:Connect(askQuit)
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
		-- Under "JOB COMPLETE", so the job's own name reads right whatever it is: "Mr. Brooks's Fence Painting". As it's
		-- written, since many have a street or a shop in them ("Bike Lane Painting: Market Street"), but for a "The" in
		-- front ("Mrs. Foster's Green"). A name that tells what to do stands alone ("Put the Delivery Away").
		-- (Level 15) A stop has a place's name, so it stays as it's written; over it, how many are done.
		local stop: PropertyPages.At? = if type(r.stop) == "table" then r.stop else nil
		local kind, two = withCompany(
			if stop then r.company else nil,
			if stop then string.upper(PropertyPages.done(stop)) else "JOB COMPLETE",
			REWARD_ROOM,
			true
		)
		hud.rewardKind.Text = kind
		hud.rewardKind.Size = UDim2.new(1, 0, 0, if two then 32 else 16)
		hud.rewardTitle.Text = if npc
				and not stop
				and not def.nameAlone
			then `{npc.displayName}'s {(string.gsub(def.displayName, "^The ", ""))}`
			else def.displayName
		local allName, all = nil, nil
		if stop then
			allName, all = PropertyPages.all(stop, Format.cash)
		end
		hud.rewardAllName.Text, hud.rewardAll.Text = allName or "", all or ""
		hud.rewardAllName.Parent.Visible = all ~= nil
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

	-- (Level 14; Department 12) A course under way has the job card and its bar: the stage, what to do now, and
	-- Leave in Quit's place. The two never meet, as calls wait during a course and it can't start on a job.
	local function showCourse(fresh: boolean)
		local now = course
		if not now or job then
			return
		end
		local done, of = tonumber(now.done) or 0, tonumber(now.of) or 0
		hud.trackerName.Text = titleLine(now.name, now.center)
		hud.trackerPay.Text = ""
		hud.trackerKind.Text = "TRAINING"
		hud.nameQuit("Leave", false)
		hud.moveOnButton.Visible = false
		hud.minTick.Visible = false
		hud.shows.progress = true
		if fresh then
			hud.progressFill.Size = UDim2.fromScale(0, 1)
			hud.barDone.Size = UDim2.fromScale(0, 1)
			barLine = nil
		end
		TweenService:Create(hud.progressFill, TweenInfo.new(0.15), {
			Size = UDim2.fromScale(if of > 0 then math.clamp(done / of, 0, 1) else 0, 1),
		}):Play()
		setStatus(JobCard.course(now))
		sayOnBar(JobBar.work({ label = tostring(now.say), kind = "Forklift", cleared = done, needed = of }))
		hud.tracker.Visible = true
		if fresh then
			openCard(JobBar.NEW)
			popAnim(hud.tracker :: any, C.EmeraldDark)
		end
	end
	Net.event("TrainingUpdate").OnClientEvent:Connect(function(_why: unknown, view: unknown, message: unknown)
		if type(view) ~= "table" then
			return
		end
		local before, now = course, view :: { [string]: any }
		if now.running then
			course = now
			showCourse(not before or before.id ~= now.id or before.stage ~= now.stage)
		elseif before and before.id == now.id then
			course = nil
			if not job then
				hud.tracker.Visible = false
			end
		end
		if type(message) == "string" then
			showToast(message)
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
			local stop: PropertyPages.At? = if type(current.stop) == "table" then current.stop else nil
			current.stop = stop
			local pay = if def then Format.cash((DogWalks.terms(def, tonumber(current.dogs)))) else ""
			hud.trackerKind.Text = withCompany(
				if stop then current.company else nil,
				if stop then string.upper(PropertyPages.at(stop)) else "ACTIVE ASSIGNMENT",
				(TRACKER_WIDTH - 2 * TRACKER_PAD - barText(pay, 16, true) - 8) * TITLE_FIT,
				false
			)
			if stop and stop.free then
				hud.nameQuit(PropertyPages.LATER, true)
			else
				hud.nameQuit("Quit", false)
			end
			hud.trackerPay.Text = pay
			hud.trackerName.Text =
				titleLine(if def then def.displayName else "Job", if npc then npc.displayName else "")
			local working = current.phase == "Working"
			hud.shows.progress = working
			hud.dressCard()
			if working then
				local cleared = tonumber(current.clearedCount) or 0
				setProgress(
					tonumber(current.step) or 1,
					cleared,
					tonumber(current.needed) or 0,
					tonumber(current.minimum),
					current.count
				)
			else
				lastStep = 0
				deliveryLine = nil
				hud.moveOnButton.Visible = false
				setStatus(`📍 {headTo(current)}{workWords(current)}`)
				sayOnBar(
					if stop
						then JobBar.travel(stop.stop, PropertyPages.at(stop))
						else JobBar.travel(current.stopName or current.address)
				)
			end
			hud.tracker.Visible = true
			hud.toast.Visible = false
			local started = not previous or previous.phase ~= current.phase
			if started or (previous :: any).callId ~= current.callId then
				-- (Level 15: a little longer on the way to a stop, for "Carry on later")
				openCard(if stop and stop.free then JobBar.LOOK else JobBar.NEW)
			end
			if started then
				popAnim(hud.tracker :: any, if working then C.EmeraldDark else nil)
			end
		else
			lastStep = 0
			deliveryLine = nil
			hud.tracker.Visible = false
			hud.confirm.Visible = false
			showCourse(false)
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
			if barWords and barWords.tip then
				local words = table.clone(barWords)
				words.tip, words.late = JobBar.tip(current.dueAt - now, current.lateAt - now)
				sayOnBar(words)
			end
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
