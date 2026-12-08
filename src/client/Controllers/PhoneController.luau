-- The player's in-game smartphone: home screen (clock, bank widget, app grid, dock) and simple app
-- screens. Apps come from Config/Apps; locked apps show the level that unlocks them.
--
-- Desktop: the phone peeks up at the bottom-right corner. Press P or click it to raise it; P, the
--   home bar, or dragging the top edge down lowers it again. The game keeps running behind it.
-- Touch:   a phone button sits above the jump button. Tapping it slides the phone up to full
--   height; swipe down on the top edge or tap the home bar to put it away.
--
-- Other controllers can use PhoneController.Open(appId?), .Close(), .IsOpen() and
-- .SetBadge(appId, count) (e.g. the Grind Line app for incoming calls, Day 4).

local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Theme = require(ReplicatedStorage.Shared.Theme)

local player = Players.LocalPlayer
local C = Theme.Colors

local PhoneController = {}

-- The phone is laid out at this design size, then scaled to the screen with a UIScale.
local W, H = 300, 620
local H_COMPACT = 470 -- short touch screens (landscape phones): no big clock, so icons can be bigger
local COMPACT_BELOW = 520 -- screen height (points) under which touch uses the compact phone
local BEZEL = 12

local PEEK = 150 -- how much of the phone shows at the screen edge while it's down (desktop)
local MARGIN = 16
local DISMISS_DRAG = 90 -- dragging the top edge down this far puts the phone away
local SLIDE = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BODY = Color3.fromRGB(11, 19, 32)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local WEEKDAYS = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }

local state = {
	open = false,
	touch = false,
	scale = 1,
	h = H, -- current phone height (H, or H_COMPACT)
	appId = nil :: string?,
}
local ui: { [string]: any } = {}
local clockLabels: { TextLabel } = {}
local badges: { [string]: number } = {}

-- Bank payments from the server, newest first (see EconomyService).
type Payment = { amount: number, reason: string, time: number }
local payments: { Payment } = {}

----------------------------------------------------------------------------------------------------
-- Small UI helpers
----------------------------------------------------------------------------------------------------

local function make(className: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = inst
	end
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(radius: number): UICorner
	return make("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function text(props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		TextColor3 = C.White,
		Font = Theme.Fonts.Bold,
		TextSize = 14,
	}
	for k, v in props do
		base[k] = v
	end
	return make("TextLabel", base)
end

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function level(): number
	return player:GetAttribute("Level") or 1
end

local function stars(): number
	return player:GetAttribute("Stars") or 0
end

----------------------------------------------------------------------------------------------------
-- Pieces shared by the home screen and app screens
----------------------------------------------------------------------------------------------------

local function statusBar(parent: Instance, color: Color3)
	local clock = text({
		Name = "Time",
		Position = UDim2.fromOffset(24, 10),
		Size = UDim2.fromOffset(60, 20),
		Text = "",
		TextColor3 = color,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
	table.insert(clockLabels, clock)
	text({
		Name = "Signal",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 10),
		Size = UDim2.fromOffset(80, 20),
		Text = "5G  100%",
		TextColor3 = color,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = parent,
	})
	-- Notch
	make("Frame", {
		Name = "Notch",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(90, 22),
		BackgroundColor3 = BODY,
		Parent = parent,
	}, { corner(11) })
end

-- Thin bar at the bottom of the screen. Tap: leave the app, or put the phone away from home.
local function homeBar(parent: Instance, color: Color3, onTap: () -> ())
	local hit = make("TextButton", {
		Name = "HomeBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.fromOffset(150, 20),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 5,
		Parent = parent,
	})
	make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(110, 5),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.25,
		ZIndex = 5,
		Parent = hit,
	}, { corner(3) })
	hit.Activated:Connect(onTap)
end

local function badgeDot(parent: Instance, count: number)
	if count <= 0 then
		return
	end
	make("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.Danger,
		ZIndex = 4,
		Parent = parent,
	}, {
		corner(10),
		text({
			Size = UDim2.fromScale(1, 1),
			Text = tostring(count),
			TextSize = 12,
			ZIndex = 4,
		}),
	})
end

----------------------------------------------------------------------------------------------------
-- App screens (light background, header with a back button)
----------------------------------------------------------------------------------------------------

local function card(parent: Instance, order: number, title: string, subtitle: string?)
	local f = make("Frame", {
		Name = "Card",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	text({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 20),
		Text = title,
		TextColor3 = C.Navy,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = f,
	})
	if subtitle then
		text({
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = subtitle,
			TextColor3 = INK_MUTED,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = f,
		})
	end
	return f
end

local function sectionTitle(parent: Instance, order: number, title: string)
	text({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 18),
		Text = string.upper(title),
		TextColor3 = INK_MUTED,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

-- One Bank payment: what it was for and when on the left, the amount on the right.
-- Reasons look like "Job: Lawn Mowing"; the part before the colon goes under the name.
local function paymentRow(parent: Instance, order: number, payment: Payment, now: number)
	local kind, detail = string.match(payment.reason, "^([^:]+):%s*(.+)$")
	local when = Format.ago(now - payment.time)
	local row = make("Frame", {
		Name = "Payment",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
	})
	text({
		Position = UDim2.fromOffset(0, 9),
		Size = UDim2.new(1, -84, 0, 18),
		Text = detail or payment.reason,
		TextColor3 = C.Navy,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	text({
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, -84, 0, 14),
		Text = if kind then `{kind} · {when}` else when,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local deposit = payment.amount > 0
	text({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(80, 20),
		Text = (if deposit then "+" else "-") .. Format.cash(math.abs(payment.amount)),
		TextColor3 = if deposit then C.EmeraldDark else C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
end

local APP_SCREENS: { [string]: (body: Instance) -> () } = {
	GrindLine = function(body)
		sectionTitle(body, 1, "Recent & available jobs")
		card(
			body,
			2,
			"No calls yet",
			"Customers in Maplewood will call you here when they need a hand. Keep your phone handy."
		)
		local bar =
			card(body, 3, `Reputation  {stars()} ★`, "Finish jobs to earn stars. Quitting a job costs one.")
		bar.BackgroundColor3 = C.Navy
		for _, child in bar:GetChildren() do
			if child:IsA("TextLabel") then
				child.TextColor3 = if child.LayoutOrder == 1 then C.Gold else C.OffWhite
			end
		end
	end,

	Bank = function(body)
		local balance = card(body, 1, "Balance")
		text({
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 40),
			Text = Format.cash(player:GetAttribute("Cash") or 0),
			TextColor3 = C.EmeraldDark,
			Font = Theme.Fonts.Heavy,
			TextSize = 34,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = balance,
		})
		sectionTitle(body, 2, "Recent activity")
		if #payments == 0 then
			card(body, 3, "No payments yet", "Money you earn from jobs will show up here.")
			return
		end
		local now = Workspace:GetServerTimeNow()
		for i, payment in payments do
			paymentRow(body, i + 2, payment, now)
		end
	end,

	Maps = function(body)
		sectionTitle(body, 1, "Maplewood")
		local places = {
			{ "Maplewood Apartments", "Your studio, unit 1A" },
			{ "Oak Ln", "Houses 12 to 18" },
			{ "Birch Ct", "Houses 3 to 9" },
			{ "Main St", "Shops" },
			{ "Maplewood Park", "Across from the apartments" },
		}
		for i, place in places do
			card(body, i + 1, place[1], place[2])
		end
		card(
			body,
			#places + 2,
			"Directions",
			"When you take a job, the way there shows up here and on your screen."
		)
	end,

	Contacts = function(body)
		sectionTitle(body, 1, "Customers")
		local list = {}
		for _, npc in NPCs do
			table.insert(list, npc)
		end
		table.sort(list, function(a, b)
			if a.starsRequired ~= b.starsRequired then
				return a.starsRequired < b.starsRequired
			end
			return a.displayName < b.displayName
		end)
		for i, npc in list do
			local note = if stars() >= npc.starsRequired
				then npc.address
				else `{npc.address} · calls at {npc.starsRequired} ★`
			local c = card(body, i + 1, npc.displayName, note)
			if stars() < npc.starsRequired then
				c.BackgroundTransparency = 0.4
			end
		end
	end,
}

----------------------------------------------------------------------------------------------------
-- Positioning, opening and closing
----------------------------------------------------------------------------------------------------

-- Phone position when it's up, and when it's down (peeking on desktop, off screen on touch).
local function positions(): (UDim2, UDim2)
	local s = state.scale
	if state.touch then
		return UDim2.new(0.5, 0, 1, -(state.h * s + 8)), UDim2.new(0.5, 0, 1, 8)
	end
	return UDim2.new(1, -MARGIN, 1, -(state.h * s + MARGIN)), UDim2.new(1, -MARGIN, 1, -PEEK * s)
end

local function showToast(message: string)
	ui.toastText.Text = message
	ui.toast.Visible = true
	local token = {}
	ui.toastToken = token
	task.delay(2, function()
		if ui.toastToken == token then
			ui.toast.Visible = false
		end
	end)
end

local function shake(target: GuiObject)
	local home = target.Position
	for _, dx in { -5, 5, -3, 3, 0 } do
		target.Position = home + UDim2.fromOffset(dx, 0)
		task.wait(0.04)
	end
	target.Position = home
end

local function setOpen(open: boolean)
	if not ui.gui then
		return
	end
	state.open = open
	local openPos, closedPos = positions()
	ui.holder.Visible = true
	local tween = TweenService:Create(ui.holder, SLIDE, { Position = if open then openPos else closedPos })
	tween:Play()
	if not open and state.touch then
		tween.Completed:Once(function()
			if not state.open then
				ui.holder.Visible = false
			end
		end)
	end
	ui.peekButton.Visible = not open and not state.touch
	ui.keyHint.Visible = not open and not state.touch
end

local function goHome()
	state.appId = nil
	local view = ui.appView
	TweenService:Create(view, SLIDE, { Position = UDim2.fromScale(1, 0) }):Play()
	task.delay(SLIDE.Time, function()
		if state.appId == nil then
			view.Visible = false
		end
	end)
end

-- (Re)draw the open app's content, e.g. after cash or stars change while it's on screen.
local function renderApp()
	for _, child in ui.appBody:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local build = state.appId and APP_SCREENS[state.appId]
	if build then
		build(ui.appBody)
	end
end

local function openApp(id: string)
	local app = Apps.get(id)
	if not app then
		return
	end
	if not Apps.isUnlocked(app, level()) then
		showToast(`{app.name} unlocks at Level {app.unlockLevel}`)
		local tile = ui.grid:FindFirstChild(app.id)
		local icon = tile and tile:FindFirstChild("Icon")
		if icon then
			task.spawn(shake, icon)
		end
		return
	end
	state.appId = id
	ui.appTitle.Text = app.name
	ui.appIcon.Text = app.icon
	ui.appIcon.BackgroundColor3 = rgb(app.color)
	renderApp()
	ui.appBody.CanvasPosition = Vector2.zero
	local view = ui.appView
	view.Position = UDim2.fromScale(1, 0)
	view.Visible = true
	TweenService:Create(view, SLIDE, { Position = UDim2.fromScale(0, 0) }):Play()
end

----------------------------------------------------------------------------------------------------
-- Home screen
----------------------------------------------------------------------------------------------------

-- An app icon. Interactive icons (the dock) are buttons; grid icons are plain labels inside a
-- tile button that also covers the name, so the whole tile is easy to tap.
local function appIcon(app: Apps.AppDef, size: number, parent: Instance, interactive: boolean): GuiObject
	local unlocked = Apps.isUnlocked(app, level())
	local icon = make(if interactive then "TextButton" else "TextLabel", {
		Name = "Icon",
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = if unlocked then rgb(app.color) else C.White,
		BackgroundTransparency = if unlocked then 0 else 0.88,
		Text = if unlocked then app.icon else "🔒",
		TextSize = math.floor(size * (if unlocked then 0.48 else 0.36)),
		TextTransparency = if unlocked then 0 else 0.35,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.White,
		Parent = parent,
	}, { corner(math.floor(size * 0.29)) })
	badgeDot(icon, badges[app.id] or 0)
	if interactive then
		(icon :: TextButton).Activated:Connect(function()
			openApp(app.id)
		end)
	end
	return icon
end

local function refreshHome()
	if not ui.grid then
		return
	end
	for _, child in ui.grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for _, child in ui.dock:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local lv = level()
	for i, app in Apps.LIST do
		local cell = make("TextButton", {
			Name = app.id,
			LayoutOrder = i,
			BackgroundTransparency = 1,
			Text = "",
			Parent = ui.grid,
		})
		cell.Activated:Connect(function()
			openApp(app.id)
		end)
		local icon = appIcon(app, 52, cell, false)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromScale(0.5, 0)
		text({
			Position = UDim2.fromOffset(-4, 56),
			Size = UDim2.new(1, 8, 0, 28),
			Text = Apps.label(app, lv),
			TextSize = 11,
			Font = Theme.Fonts.Medium,
			TextTransparency = if Apps.isUnlocked(app, lv) then 0 else 0.45,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = cell,
		})
		if app.dock then
			local d = appIcon(app, 46, ui.dock, true)
			d.LayoutOrder = i
		end
	end
	-- The touch-screen phone button shows the total of all badges.
	if ui.buttonBadge then
		local total = 0
		for _, n in badges do
			total += n
		end
		ui.buttonBadge.Visible = total > 0
		ui.buttonBadgeText.Text = tostring(total)
	end
end

local function refreshWidget()
	if not ui.widgetCash then
		return
	end
	ui.widgetCash.Text = Format.cash(player:GetAttribute("Cash") or 0)
	ui.widgetInfo.Text = `Level {level()}  ·  {stars()} ★`
end

local function refreshClock()
	local t = Format.clock(Lighting:GetMinutesAfterMidnight())
	for _, l in clockLabels do
		l.Text = t
	end
	if ui.bigClock then
		ui.bigClock.Text = t
		ui.date.Text = `{WEEKDAYS[os.date("*t").wday]}  ·  Maplewood  ·  ☀ 72°`
	end
end

----------------------------------------------------------------------------------------------------
-- Build
----------------------------------------------------------------------------------------------------

local function build()
	local gui = make("ScreenGui", {
		Name = "Phone",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 10,
		Enabled = false, -- shown once data has loaded
	})
	ui.gui = gui

	local holder = make("Frame", {
		Name = "Phone",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(W, H),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	ui.holder = holder
	ui.scale = make("UIScale", { Parent = holder })

	local body = make("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BODY,
		Parent = holder,
	}, {
		corner(44),
		make("UIStroke", { Color = Color3.fromRGB(43, 58, 82), Thickness = 2 }),
	})

	-- The screen clips to its rounded corners (CanvasGroup), so sliding app screens stay inside.
	local screen = make("CanvasGroup", {
		Name = "Screen",
		Position = UDim2.fromOffset(BEZEL, BEZEL),
		Size = UDim2.new(1, -BEZEL * 2, 1, -BEZEL * 2),
		BackgroundColor3 = C.White,
		Parent = body,
	}, { corner(34) })

	-- Home: wallpaper
	local home = make("Frame", {
		Name = "Home",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.White,
		Parent = screen,
	}, {
		make("UIGradient", {
			Rotation = 70,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 209, 155)),
				ColorSequenceKeypoint.new(0.35, Color3.fromRGB(14, 122, 91)),
				ColorSequenceKeypoint.new(0.8, C.Navy),
				ColorSequenceKeypoint.new(1, C.Navy),
			}),
		}),
	})
	statusBar(home, C.White)
	ui.bigClock = text({
		Name = "Clock",
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 0, 62),
		Text = "",
		Font = Theme.Fonts.Regular,
		TextSize = 56,
		Parent = home,
	})
	ui.date = text({
		Name = "Date",
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 18),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextTransparency = 0.15,
		Parent = home,
	})

	-- Bank widget
	local widget = make("TextButton", {
		Name = "BankWidget",
		Position = UDim2.fromOffset(18, 140),
		Size = UDim2.new(1, -36, 0, 76),
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.88,
		AutoButtonColor = false,
		Text = "",
		Parent = home,
	}, { corner(18) })
	text({
		Position = UDim2.fromOffset(14, 9),
		Size = UDim2.new(1, -28, 0, 14),
		Text = "BANK",
		TextSize = 11,
		TextTransparency = 0.25,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = widget,
	})
	ui.widgetCash = text({
		Position = UDim2.fromOffset(14, 24),
		Size = UDim2.new(1, -28, 0, 30),
		Text = "$0",
		TextColor3 = C.Gold,
		Font = Theme.Fonts.Heavy,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = widget,
	})
	ui.widgetInfo = text({
		Position = UDim2.fromOffset(14, 54),
		Size = UDim2.new(1, -28, 0, 14),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 11,
		TextTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = widget,
	})
	ui.widget = widget
	widget.Activated:Connect(function()
		openApp("Bank")
	end)

	-- App grid: 4 columns
	ui.grid = make("Frame", {
		Name = "Apps",
		Position = UDim2.fromOffset(12, 234),
		Size = UDim2.new(1, -24, 0, 200),
		BackgroundTransparency = 1,
		Parent = home,
	}, {
		make("UIGridLayout", {
			CellSize = UDim2.fromOffset(60, 86),
			CellPadding = UDim2.fromOffset(4, 6),
			FillDirectionMaxCells = 4,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	-- Dock
	ui.dock = make("Frame", {
		Name = "Dock",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -26),
		Size = UDim2.new(1, -28, 0, 64),
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.86,
		Parent = home,
	}, {
		corner(24),
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	homeBar(home, C.White, function()
		setOpen(false)
	end)

	-- App view: slides in from the right over the home screen
	local appView = make("Frame", {
		Name = "AppView",
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.OffWhite,
		Visible = false,
		ZIndex = 2,
		Parent = screen,
	})
	ui.appView = appView
	statusBar(appView, C.Navy)
	local back = make("TextButton", {
		Name = "Back",
		Position = UDim2.fromOffset(8, 40),
		Size = UDim2.fromOffset(34, 38),
		BackgroundTransparency = 1,
		Text = "‹",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Bold,
		TextSize = 36,
		Parent = appView,
	})
	back.Activated:Connect(goHome)
	ui.appIcon = text({
		Name = "AppIcon",
		Position = UDim2.fromOffset(44, 44),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0,
		Text = "",
		TextSize = 16,
		Parent = appView,
	})
	corner(9).Parent = ui.appIcon
	ui.appTitle = text({
		Name = "Title",
		Position = UDim2.fromOffset(82, 42),
		Size = UDim2.new(1, -96, 0, 34),
		Text = "",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = appView,
	})
	ui.appBody = make("ScrollingFrame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 1, -112),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.Muted,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = appView,
	}, {
		make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 10),
		}),
	})
	homeBar(appView, C.Navy, goHome)

	-- Toast for messages like "Messages unlocks at Level 5"
	ui.toast = make("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -102),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Navy,
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 10,
		Parent = screen,
	}, {
		corner(16),
		make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
	})
	ui.toastText = text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		TextSize = 13,
		ZIndex = 10,
		Parent = ui.toast,
	})

	-- Drag the top edge down to put the phone away.
	local handle = make("TextButton", {
		Name = "DragHandle",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 20,
		Parent = holder,
	})
	local dragStart: Vector3? = nil
	handle.InputBegan:Connect(function(input)
		if
			state.open
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			dragStart = input.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			dragStart
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			local dy = math.max(0, input.Position.Y - dragStart.Y)
			holder.Position = (positions()) + UDim2.fromOffset(0, dy)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			dragStart
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			local dy = input.Position.Y - dragStart.Y
			dragStart = nil
			setOpen(dy < DISMISS_DRAG * state.scale)
		end
	end)

	-- Desktop: click the peeking phone to raise it (it lifts a little on hover).
	local peek = make("TextButton", {
		Name = "PeekButton",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 30,
		Parent = holder,
	})
	ui.peekButton = peek
	peek.Activated:Connect(function()
		setOpen(true)
	end)
	peek.MouseEnter:Connect(function()
		if not state.open then
			local _, closedPos = positions()
			TweenService
				:Create(holder, SLIDE, { Position = closedPos - UDim2.fromOffset(0, 18 * state.scale) })
				:Play()
		end
	end)
	peek.MouseLeave:Connect(function()
		if not state.open then
			local _, closedPos = positions()
			TweenService:Create(holder, SLIDE, { Position = closedPos }):Play()
		end
	end)

	-- Desktop key hint beside the peeking phone
	local hint = make("Frame", {
		Name = "KeyHint",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Navy,
		BackgroundTransparency = 0.2,
		Parent = gui,
	}, {
		corner(8),
		make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 10) }),
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 7),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	ui.keyHint = hint
	make("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.White,
		Parent = hint,
	}, {
		corner(4),
		text({ Size = UDim2.fromScale(1, 1), Text = "P", TextColor3 = C.Navy, TextSize = 13 }),
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "Phone",
		TextSize = 13,
		Parent = hint,
	})

	-- Touch: phone button above the jump button (own ScreenGui so it can use full-screen
	-- coordinates, like Roblox's touch controls)
	local buttonGui = make("ScreenGui", {
		Name = "PhoneButton",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 5,
		Enabled = false,
	})
	ui.buttonGui = buttonGui
	local holderButton = make("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(54, 58),
		BackgroundTransparency = 1,
		Parent = buttonGui,
	})
	ui.buttonHolder = holderButton
	make("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(0, 4),
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = C.EmeraldDark,
		Parent = holderButton,
	}, { corner(16) })
	local phoneButton = make("TextButton", {
		Name = "Button",
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = C.Emerald,
		Text = "📱",
		TextSize = 26,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.White,
		Parent = holderButton,
	}, { corner(16) })
	phoneButton.Activated:Connect(function()
		setOpen(not state.open)
	end)
	ui.buttonBadge = make("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 2),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = C.Danger,
		Visible = false,
		ZIndex = 2,
		Parent = phoneButton,
	}, { corner(11) })
	ui.buttonBadgeText = text({
		Size = UDim2.fromScale(1, 1),
		Text = "0",
		TextSize = 12,
		ZIndex = 2,
		Parent = ui.buttonBadge,
	})

	local playerGui = player:WaitForChild("PlayerGui")
	gui.Parent = playerGui
	buttonGui.Parent = playerGui
end

-- Which layout the last input asked for. Devices with both a touch screen and a keyboard (touch
-- laptops, Studio's device simulator) switch to whichever the player used last.
local lastInputKind: "touch" | "desktop" | nil = nil

local function kindOf(inputType: Enum.UserInputType): ("touch" | "desktop")?
	if inputType == Enum.UserInputType.Touch then
		return "touch"
	elseif
		inputType == Enum.UserInputType.Keyboard
		or inputType == Enum.UserInputType.MouseButton1
		or inputType == Enum.UserInputType.MouseMovement
		or inputType == Enum.UserInputType.MouseWheel
	then
		return "desktop"
	end
	return nil
end

-- Size the phone to the screen and switch between desktop and touch layouts.
local function fit()
	local size = ui.gui.AbsoluteSize
	if size.Y <= 0 then
		return
	end
	state.touch = if lastInputKind
		then lastInputKind == "touch"
		else UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	-- Compact phone on short touch screens: the big clock and date go (the time stays in the status
	-- bar) and everything moves up, so the phone is shorter and scales up to bigger tap targets.
	local compact = state.touch and size.Y < COMPACT_BELOW
	state.h = if compact then H_COMPACT else H
	ui.holder.Size = UDim2.fromOffset(W, state.h)
	ui.bigClock.Visible = not compact
	ui.date.Visible = not compact
	ui.widget.Position = UDim2.fromOffset(18, if compact then 44 else 140)
	ui.grid.Position = UDim2.fromOffset(12, if compact then 134 else 234)
	if state.touch then
		state.scale = math.min((size.Y - 16) / state.h, (size.X - 2 * MARGIN) / W)
		ui.holder.AnchorPoint = Vector2.new(0.5, 0)
	else
		state.scale = math.clamp(size.Y * 0.74 / H, 0.55, 1.05)
		ui.holder.AnchorPoint = Vector2.new(1, 0)
	end
	ui.scale.Scale = state.scale
	local openPos, closedPos = positions()
	ui.holder.Position = if state.open then openPos else closedPos
	ui.holder.Visible = state.open or not state.touch
	ui.peekButton.Visible = not state.open and not state.touch
	ui.keyHint.Visible = not state.open and not state.touch
	ui.keyHint.Position = UDim2.new(1, -(W * state.scale + MARGIN + 10), 1, -MARGIN)
	ui.buttonGui.Enabled = ui.gui.Enabled and state.touch

	-- Roblox's default jump button (bottom-right): 70 px on small screens, 120 px otherwise.
	local camera = Workspace.CurrentCamera
	if camera then
		local vp = camera.ViewportSize
		local small = math.min(vp.X, vp.Y) <= 500
		local jumpSize = if small then 70 else 120
		local jumpX = vp.X - (if small then 95 else 170) + jumpSize / 2
		local jumpTop = vp.Y - (if small then 90 else 210)
		ui.buttonHolder.Position = UDim2.fromOffset(jumpX, jumpTop - 12)
	end
end

----------------------------------------------------------------------------------------------------
-- Public API
----------------------------------------------------------------------------------------------------

function PhoneController.Open(appId: string?)
	setOpen(true)
	if appId then
		openApp(appId)
	end
end

function PhoneController.Close()
	setOpen(false)
end

function PhoneController.IsOpen(): boolean
	return state.open
end

function PhoneController.SetBadge(appId: string, count: number)
	badges[appId] = if count > 0 then count else nil
	refreshHome()
end

function PhoneController.Start()
	build()
	refreshHome()
	refreshWidget()
	refreshClock()

	ui.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(fit)
	UserInputService.LastInputTypeChanged:Connect(function(inputType)
		local kind = kindOf(inputType)
		if kind and kind ~= lastInputKind then
			lastInputKind = kind
			fit()
		end
	end)
	fit()

	ContextActionService:BindAction("TogglePhone", function(_, inputState)
		if inputState == Enum.UserInputState.Begin and ui.gui.Enabled then
			setOpen(not state.open)
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.P, Enum.KeyCode.ButtonY)

	-- Bank payments: the server sends the list after every change; we ask once on join.
	local function setPayments(list: unknown)
		if type(list) ~= "table" then
			return
		end
		local clean = {}
		for _, p in list :: { any } do
			if type(p) == "table" and type(p.amount) == "number" and type(p.time) == "number" then
				table.insert(clean, { amount = p.amount, reason = tostring(p.reason or ""), time = p.time })
			end
		end
		payments = clean
		if state.appId == "Bank" then
			renderApp()
		end
	end
	Net.event("BankHistory").OnClientEvent:Connect(setPayments)
	local askedForPayments = false

	local function showWhenLoaded()
		if player:GetAttribute("DataLoaded") ~= true then
			return
		end
		refreshHome()
		refreshWidget()
		ui.gui.Enabled = true
		fit()
		if not askedForPayments then
			askedForPayments = true
			task.spawn(function()
				local ok, list = pcall(function()
					return Net.func("GetBankHistory"):InvokeServer()
				end)
				if ok then
					setPayments(list)
				end
			end)
		end
	end
	player:GetAttributeChangedSignal("DataLoaded"):Connect(showWhenLoaded)
	local function refreshData()
		refreshWidget()
		if state.appId then
			renderApp()
		end
	end
	player:GetAttributeChangedSignal("Cash"):Connect(refreshData)
	player:GetAttributeChangedSignal("Stars"):Connect(refreshData)
	player:GetAttributeChangedSignal("Level"):Connect(function()
		refreshWidget()
		refreshHome() -- new apps may have unlocked
	end)
	showWhenLoaded()

	task.spawn(function()
		local ticks = 0
		while true do
			refreshClock()
			ticks += 1
			-- Keep "5 min ago" on Bank payments current while the app is on screen.
			if ticks % 30 == 0 and state.open and state.appId == "Bank" and #payments > 0 then
				renderApp()
			end
			task.wait(1)
		end
	end)
end

return PhoneController
