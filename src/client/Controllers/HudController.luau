-- Top-left HUD: cash pill, level badge with XP bar, reputation stars.
-- Reads the attributes PlayerDataService sets on the local Player; the client never changes them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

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
end

return HudController
