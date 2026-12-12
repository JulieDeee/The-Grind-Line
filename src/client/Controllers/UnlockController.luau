--!strict
-- Level unlocks on this player's screen (the server's UnlockService decides what and when):
--   * the level-up card: the new level and everything it opens, by kind (apps, vehicles,
--     equipment, opportunities). Equipment and vehicles show their price, a short benefit, and
--     whether the player can afford them now. Each line's Open button goes straight to its phone
--     app. With nothing new, it says what the next level opens.
--   * it never comes during a job or an event (the server holds it), and it waits for the job's or
--     the run's reward card to go first;
--   * the phone's badges for apps with new things (PhoneController), cleared when the app is
--     opened.
-- The card stays until the player closes it (or opens an app from it); only then is it marked
-- seen, so leaving the game first means it shows on the next visit, once.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Net = require(ReplicatedStorage.Shared.Net)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Unlocks = require(ReplicatedStorage.Shared.Util.Unlocks)
local PhoneController = require(script.Parent.PhoneController)

local player = Players.LocalPlayer
local C = Theme.Colors
local F = Theme.Fonts

local UnlockController = {}

-- How long the job's or the run's own reward card stays up before this card may come.
local AFTER_JOB_REWARD = 4.4
local AFTER_EVENT_REWARD = 6

local SECTIONS: { { kind: string, title: string } } = {
	{ kind = "App", title = "NEW APPS" },
	{ kind = "Vehicle", title = "VEHICLES" },
	{ kind = "Equipment", title = "EQUIPMENT" },
	{ kind = "Home", title = "FOR YOUR HOME" },
	{ kind = "Clothing", title = "AT THREADS" },
	{ kind = "Opportunity", title = "NEW OPPORTUNITIES" },
}

type Card = {
	from: number,
	to: number,
	count: number,
	entries: { Unlocks.Entry },
	nextLevel: number?,
	nextName: string?,
}

local gui: ScreenGui
local panel: Frame
local current: Card? = nil
local waitUntil = 0 -- os.clock(): a reward card is up until then
local chime: Sound? = nil

local function make(class: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(class)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = inst
	end
	inst.Parent = props.Parent
	return inst
end

local function corner(px: number): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	return c
end

local function text(props: { [string]: any }): TextLabel
	local defaults = {
		BackgroundTransparency = 1,
		Font = F.Medium,
		TextColor3 = C.White,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	}
	for k, v in props do
		defaults[k] = v
	end
	return make("TextLabel", defaults)
end

local function cash(): number
	local n = player:GetAttribute("Cash")
	return if type(n) == "number" then n else 0
end

local function level(): number
	local n = player:GetAttribute("Level")
	return if type(n) == "number" then n else 1
end

local function close(openApp: string?)
	local card = current
	if not card then
		return
	end
	current = nil
	gui.Enabled = false
	Net.event("UnlockAction"):FireServer("Shown", card.to, card.count)
	if openApp then
		PhoneController.Open(openApp)
	end
end

-- One line on the card.
local function row(parent: Instance, order: number, e: Unlocks.Entry, width: number)
	local priceLine: string? = nil
	local priceColor = C.Muted
	if e.price then
		local note, canAfford = Unlocks.affordText(e, cash())
		local price = if e.currency == "Robux" then `R$ {e.price}` else Format.cash(e.price)
		priceLine = if note then `{price}  ·  {note}` else price
		priceColor = if canAfford then C.Emerald else C.Gold
	end
	local app = Apps.get(e.app)
	local canOpen = app ~= nil and app.available ~= false and Apps.isUnlocked(app, math.max(level(), e.level))
	local textWidth = width - 44 - (if canOpen then 74 else 0)

	local holder = make("Frame", {
		Name = e.key,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Navy2,
		Parent = parent,
	}, {
		corner(10),
		make("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
	})
	text({
		Size = UDim2.fromOffset(30, 30),
		Text = e.icon or "✨",
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = holder,
	})
	local column = make("Frame", {
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.fromOffset(textWidth, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = holder,
	}, {
		make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
	})
	text({
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = e.name,
		Font = F.Bold,
		TextSize = 16,
		Parent = column,
	})
	if priceLine then
		text({
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = priceLine,
			Font = F.Bold,
			TextSize = 14,
			TextColor3 = priceColor,
			Parent = column,
		})
	end
	if e.detail then
		text({
			LayoutOrder = 3,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = e.detail,
			TextSize = 13,
			TextColor3 = C.OffWhite,
			Parent = column,
		})
	end
	if canOpen and app then
		local open = make("TextButton", {
			Name = "Open",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(68, 32),
			BackgroundColor3 = C.Emerald,
			Text = "Open",
			Font = F.Bold,
			TextSize = 14,
			TextColor3 = C.White,
			AutoButtonColor = true,
			Parent = holder,
		}, { corner(16) })
		open.Activated:Connect(function()
			-- an item opens on its own product page in Shopping; anything else opens its app
			local itemId = string.match(e.key, "^Item:(.+)$")
			if itemId then
				close(nil)
				PhoneController.OpenShop(nil, itemId)
			else
				close(app.id)
			end
		end)
	end
end

local function render(card: Card)
	for _, child in panel:GetChildren() do
		if not (child:IsA("UICorner") or child:IsA("UIStroke") or child:IsA("UIScale")) then
			child:Destroy()
		end
	end
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	local width = math.floor(math.min(380, view.X - 32))
	local maxHeight = math.floor(view.Y * 0.8)
	panel.Size = UDim2.fromOffset(width, 0)

	local leveled = card.to > card.from
	-- header
	local header = make("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 76),
		BackgroundColor3 = C.Gold,
		Parent = panel,
	}, { corner(14) })
	-- (square off the header's bottom corners)
	make("Frame", {
		Position = UDim2.new(0, 0, 1, -14),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = C.Gold,
		BorderSizePixel = 0,
		Parent = header,
	})
	text({
		Position = UDim2.fromOffset(0, 10),
		Size = UDim2.new(1, 0, 0, 20),
		Text = if leveled then "LEVEL UP!" else "NEW IN MAPLEWOOD",
		Font = F.Heavy,
		TextSize = 16,
		TextColor3 = C.Navy,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
	})
	text({
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 40),
		Text = if leveled then `Level {card.to}` else "Now open to you",
		Font = F.Heavy,
		TextSize = if leveled then 36 else 26,
		TextColor3 = C.Navy,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
		ZIndex = 2,
	})

	-- the list
	local footerHeight = 64
	local scroll = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(0, 76),
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.Muted,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = panel,
	}, {
		make("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
	})
	local layout = make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = scroll,
	})
	local order = 0
	local inner = width - 24
	for _, section in SECTIONS do
		local first = true
		for _, e in card.entries do
			if e.kind ~= section.kind then
				continue
			end
			if first then
				first = false
				order += 1
				text({
					LayoutOrder = order,
					Size = UDim2.new(1, 0, 0, 18),
					Text = section.title,
					Font = F.Heavy,
					TextSize = 12,
					TextColor3 = C.Gold,
					Parent = scroll,
				})
			end
			order += 1
			row(scroll, order, e, inner)
		end
	end
	if #card.entries == 0 or card.nextLevel then
		order += 1
		local nextText = if card.nextLevel and card.nextName
			then `Next: Level {card.nextLevel} opens {card.nextName}.`
			else "Keep working to grow your name in Maplewood."
		text({
			LayoutOrder = order,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = if #card.entries == 0 then `Nothing new opens at this level. {nextText}` else nextText,
			TextSize = 14,
			TextColor3 = C.Muted,
			Parent = scroll,
		})
	end

	-- the footer
	local footer = make("Frame", {
		Name = "Footer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, footerHeight),
		BackgroundTransparency = 1,
		Parent = panel,
	})
	local done = make("TextButton", {
		Name = "Continue",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -24, 0, 44),
		BackgroundColor3 = C.Emerald,
		Text = "Continue",
		Font = F.Bold,
		TextSize = 17,
		TextColor3 = C.White,
		Parent = footer,
	}, { corner(22) })
	done.Activated:Connect(function()
		close(nil)
	end)

	-- fit the list to its content, up to most of the screen
	task.defer(function()
		local listHeight = layout.AbsoluteContentSize.Y + 16
		local available = maxHeight - 76 - footerHeight
		local h = math.clamp(listHeight, 40, math.max(40, available))
		scroll.Size = UDim2.new(1, 0, 0, h)
		panel.Size = UDim2.fromOffset(width, 76 + h + footerHeight)
	end)
end

local function show(card: Card)
	current = card
	-- the job's or the run's own reward card goes first
	while os.clock() < waitUntil do
		task.wait(0.25)
	end
	if current ~= card then
		return -- a newer card took its place
	end
	render(card)
	gui.Enabled = true
	local scale = panel:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = 0.6
	TweenService
		:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		:Play()
	if chime then
		SoundService:PlayLocalSound(chime)
	end
end

function UnlockController.Start()
	gui = Instance.new("ScreenGui")
	gui.Name = "LevelUnlocks"
	gui.ResetOnSpawn = false -- respawning never brings it back or loses it
	gui.DisplayOrder = 8 -- over the HUD, under the phone
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")
	panel = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(360, 200),
		BackgroundColor3 = C.Navy,
		Active = true,
		Parent = gui,
	}, {
		corner(14),
		make("UIStroke", { Color = C.Gold, Thickness = 2 }),
		make("UIScale", { Scale = 1 }),
	})
	if Sounds.Achievement ~= "" then
		local s = Instance.new("Sound")
		s.SoundId = Sounds.Achievement
		s.Volume = 0.5
		s.Parent = gui
		chime = s
	end

	Net.event("JobReward").OnClientEvent:Connect(function()
		waitUntil = math.max(waitUntil, os.clock() + AFTER_JOB_REWARD)
	end)
	Net.event("EventUpdate").OnClientEvent:Connect(function(kind: unknown)
		if kind == "Reward" then
			waitUntil = math.max(waitUntil, os.clock() + AFTER_EVENT_REWARD)
		end
	end)
	Net.event("UnlockUpdate").OnClientEvent:Connect(function(kind: unknown, arg: unknown)
		if kind == "State" and type(arg) == "table" and type((arg :: any).badges) == "table" then
			PhoneController.SetUnlockBadges((arg :: any).badges)
		elseif kind == "Card" and type(arg) == "table" then
			task.spawn(show, arg :: any)
		end
	end)
	-- the price notes follow the player's cash while the card is up
	player:GetAttributeChangedSignal("Cash"):Connect(function()
		if current and gui.Enabled then
			render(current)
		end
	end)

	task.spawn(function()
		-- ask once the save has loaded; any waiting card follows
		for _ = 1, 20 do
			local state = Net.func("GetUnlocks"):InvokeServer()
			if type(state) == "table" and type(state.badges) == "table" then
				PhoneController.SetUnlockBadges(state.badges)
				return
			end
			task.wait(3)
		end
	end)
end

return UnlockController
