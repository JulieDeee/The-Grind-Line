-- HUD: cash pill, level badge with XP bar and reputation stars (top-left); the active job
-- tracker and short messages like "job finished" (top-center).
-- Reads the attributes PlayerDataService sets on the local Player; the client never changes them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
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
	column.Size = UDim2.fromOffset(260, 200)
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

	-- Active job tracker (top-center, hidden with no job)
	local tracker = Instance.new("Frame")
	tracker.Name = "JobTracker"
	tracker.AnchorPoint = Vector2.new(0.5, 0)
	tracker.Position = UDim2.new(0.5, 0, 0, 12)
	tracker.Size = UDim2.fromOffset(320, 0)
	tracker.AutomaticSize = Enum.AutomaticSize.Y
	tracker.BackgroundColor3 = C.Navy
	tracker.BackgroundTransparency = Theme.PanelTransparency
	tracker.Visible = false
	corner(tracker, Theme.CornerCard)
	padding(tracker, 14, 10)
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
	local trackerName = label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 20),
		Text = "",
		TextSize = 16,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = tracker,
	})
	local trackerStatus = label({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 18),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextColor3 = C.OffWhite,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = tracker,
	})
	local progressBack = Instance.new("Frame")
	progressBack.LayoutOrder = 4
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

	-- Short message (top-center), e.g. "+1 ★ · Mrs. Henderson's garden cleanup is done"
	local toast = label({
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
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

	gui.Parent = player:WaitForChild("PlayerGui")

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
		progressBack = progressBack,
		progressFill = progressFill,
		toast = toast,
	}
end

function HudController.Start()
	local hud = buildHud()

	-- Cash counts up/down smoothly to the new value.
	local shownCash = Instance.new("NumberValue")
	shownCash.Changed:Connect(function(v)
		hud.cashText.Text = Format.cash(v)
	end)
	local function refreshCash(animate: boolean)
		local target = player:GetAttribute("Cash") or 0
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

	Net.event("JobUpdate").OnClientEvent:Connect(function(info: unknown, message: unknown)
		local previous = job
		job = if type(info) == "table" and typeof((info :: any).target) == "Vector3" then info :: any else nil
		local current = job
		if current then
			local def, npc = Jobs[current.jobId], NPCs[current.npcId]
			hud.trackerPay.Text = if def then Format.cash(def.pay) else ""
			hud.trackerName.Text =
				`{if def then def.displayName else "Job"} · {if npc then npc.displayName else ""}`
			local working = current.phase == "Working"
			hud.progressBack.Visible = working
			hud.progressFill.Size = UDim2.fromScale(0, 1)
			hud.trackerStatus.Text = if working
				then `You're at {current.address}. Time to get to work!`
				else `📍 Head to {current.address}`
			hud.tracker.Visible = true
			hud.toast.Visible = false
			if not previous or previous.phase ~= current.phase then
				popAnim(hud.tracker :: any, if working then C.EmeraldDark else nil)
			end
		else
			hud.tracker.Visible = false
		end
		if type(message) == "string" then
			showToast(message)
		end
	end)

	-- While heading to the job, keep the distance current.
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		local current = job
		if elapsed < 0.2 or not current or current.phase ~= "Travel" then
			return
		end
		elapsed = 0
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local distance = if root
			then Vector3.new(current.target.X - root.Position.X, 0, current.target.Z - root.Position.Z).Magnitude
			else 0
		hud.trackerStatus.Text = `📍 Head to {current.address}  ·  {Format.distance(distance)}`
	end)
end

return HudController
