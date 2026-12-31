--!strict
-- Level unlocks on this player's screen (the server's UnlockService decides what and when):
--   * the level-up card: the new level and what it opens, by kind (apps, vehicles, equipment,
--     furniture, clothing, clubs and events). Never jobs (Julie, 2026-12-25). Equipment and
--     vehicles show their price, a short benefit, and whether the player can afford them now. Each
--     line's Open button goes straight to its phone app. It ends with what the next level opens;
--     with nothing to list, it's a short card.
--   * it never comes during a job or an event (the server holds it), and it waits for the job's or
--     the run's reward card to go first;
--   * the phone's badges for apps with new things (PhoneController), cleared when the app is
--     opened.
--   * (Milestone 7.5) a career milestone (Maplewood Professional at level 10) gets its own look on
--     the same card: forest green and gold, the emblem, the player's work summary and what it gave
--     (the Skills app, the cap, Mr. Collins's message, the achievement), each with an Open button.
--     It also waits while a call rings.
--   * (2026-12-28) a certificate still to be shown (CertificateController) comes first.
-- The card stays until the player closes it (or opens an app from it); only then is it marked
-- seen, so leaving the game first means it shows on the next visit, once.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Milestones = require(ReplicatedStorage.Shared.Config.Milestones)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Net = require(ReplicatedStorage.Shared.Net)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Unlocks = require(ReplicatedStorage.Shared.Util.Unlocks)
local CertificateController = require(script.Parent.CertificateController)
local CommunityApp = require(script.Parent.CommunityApp)
local PhoneController = require(script.Parent.PhoneController)
local SkillsApp = require(script.Parent.SkillsApp)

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
	{ kind = "Course", title = "TRAINING" }, -- (Level 14)
	{ kind = "Opportunity", title = "CLUBS AND EVENTS" },
}

type Card = {
	from: number,
	to: number,
	count: number,
	entries: { Unlocks.Entry },
	nextLevel: number?,
	nextName: string?,
	milestone: { [string]: any }?, -- (7.5) a career milestone's card: its summary and gifts
}

local gui: ScreenGui
local panel: Frame

-- The space the card has: the screen as laid out now (inside the safe area, after any turn), or
-- the camera's view before the screen is ready.
local function screenSize(): Vector2
	local size = if gui then gui.AbsoluteSize else Vector2.zero
	if size.X > 0 and size.Y > 0 then
		return size
	end
	local camera = Workspace.CurrentCamera
	return if camera then camera.ViewportSize else Vector2.new(1280, 720)
end

-- A card is as tall as its list, up to most of the screen. (2026-12-25) The card opens small and
-- grows, and a layout measures what is on screen: the growing is taken out here, and the list is
-- measured once more at full size, where its lines wrap as they will be read. A card drawn again
-- while it is up (the screen turns, the cash changes) follows its list as the lines wrap.
-- (2026-12-29) A list a little too long for that shows whole if the screen has room for it: on a phone
-- held sideways the last line was cut through, just above Continue.
local EDGE = 12 -- between a whole list's card and the screen's top and bottom
local refit: (() -> ())? = nil
local function fitList(
	scroll: ScrollingFrame,
	layout: UIListLayout,
	width: number,
	around: number,
	least: number,
	maxHeight: number
)
	local scale = panel:FindFirstChildOfClass("UIScale") :: UIScale
	local function fit()
		local listHeight = math.ceil(layout.AbsoluteContentSize.Y / scale.Scale) + 16
		local whole = around + listHeight <= screenSize().Y - EDGE * 2
		local most = if whole then listHeight else maxHeight - around
		local h = math.clamp(listHeight, least, math.max(least, most))
		scroll.Size = UDim2.new(1, 0, 0, h)
		panel.Size = UDim2.fromOffset(width, around + h)
	end
	refit = fit
	task.defer(fit)
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if scale.Scale == 1 then
			fit()
		end
	end)
end
local current: Card? = nil
local waitUntil = 0 -- os.clock(): a reward card is up until then
local chime: Sound? = nil

-- (QA, 2026-12-31) On a phone a call's Decline and Answer stand where Continue does. The call ended just
-- before the tap, the card came back under the finger, and the tap closed it unread. A card that has just
-- come up takes no taps for a moment: the player has seen it by then.
local FIRST_TAP = 0.8
local tapsFrom = 0 -- os.clock(): when the card that's up begins to take taps

local function onTap(button: TextButton, act: () -> ())
	button.Activated:Connect(function()
		if os.clock() >= tapsFrom then
			act()
		end
	end)
end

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
local function row(parent: Instance, order: number, e: Unlocks.Entry, width: number, bg: Color3?)
	local priceLine: string? = nil
	local priceColor = C.Muted
	if e.price then
		local note, canAfford = Unlocks.affordText(e, cash())
		local price = if e.currency == "Robux" then Format.robux(e.price) else Format.cash(e.price)
		if e.each then
			price ..= " each"
		end
		priceLine = if note then `{price}  ·  {note}` else price
		priceColor = if canAfford then C.Emerald else C.Gold
	end
	local app = Apps.get(e.app)
	local canOpen = app ~= nil and app.available ~= false and Apps.isUnlocked(app, math.max(level(), e.level))
	-- (playtest 2026-12-13) the row's padding (16), the icon column (38) and the Open button with a
	-- gap (78): the text used to run 4 px under the button
	local textWidth = width - 16 - 38 - (if canOpen then 78 else 0)

	local holder = make("Frame", {
		Name = e.key,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = bg or C.Navy2,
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
		onTap(open, function()
			-- an item opens on its own product page in Shopping, and a group (the wall paintings) on its
			-- own list there; anything else opens its app
			local itemId = string.match(e.key, "^Item:(.+)$")
			if itemId or e.shop then
				close(nil)
				PhoneController.OpenShop(e.shop, itemId)
			else
				if e.kind == "Course" then
					SkillsApp.openOnCareer() -- (Level 14) where its credential is
				elseif e.key == `Event:{Rowing.NEWS.id}` then
					CommunityApp.openOnFitness() -- (Level 15) where its card is
				end
				close(app.id)
			end
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- (Milestone 7.5) A career milestone's card: Maplewood Professional at level 10, in forest green and
-- gold, with the player's work summary (from the server's save) and what it gave them. Shown once,
-- on the same card and rules as any level-up; Continue closes it.
----------------------------------------------------------------------------------------------------

local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end
local MC = Milestones.COLORS
local GREEN, GREEN_DARK, GREEN_LIGHT = rgb(MC.green), rgb(MC.greenDark), rgb(MC.greenLight)
local GOLD, GOLD_LIGHT, CREAM = rgb(MC.gold), rgb(MC.goldLight), rgb(MC.cream)
local SOFT = Color3.fromRGB(190, 214, 198)

-- 12345 -> "12,345"
local function commas(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- One figure of the work summary.
local function tile(parent: Instance, order: number, label: string, value: string, note: string?)
	local t = make("Frame", {
		Name = label,
		LayoutOrder = order,
		Size = UDim2.new(0.5, -4, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = GREEN_DARK,
		Parent = parent,
	}, {
		corner(10),
		make("UIPadding", {
			PaddingTop = UDim.new(0, 7),
			PaddingBottom = UDim.new(0, 7),
			PaddingLeft = UDim.new(0, 9),
			PaddingRight = UDim.new(0, 9),
		}),
		make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }),
	})
	text({
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = label,
		Font = F.Bold,
		TextSize = 12,
		TextColor3 = GOLD_LIGHT,
		Parent = t,
	})
	text({
		Name = "Value",
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = value,
		Font = F.Heavy,
		TextSize = 18,
		TextColor3 = CREAM,
		Parent = t,
	})
	if note then
		text({
			LayoutOrder = 3,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = note,
			TextSize = 12,
			TextColor3 = SOFT,
			Parent = t,
		})
	end
end

-- One thing the milestone gave, with its Open button.
local function gift(
	parent: Instance,
	order: number,
	name: string,
	icon: string,
	title: string,
	detail: string,
	width: number,
	onOpen: () -> ()
)
	local holder = make("Frame", {
		Name = name,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = GREEN_DARK,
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
		Text = icon,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = holder,
	})
	local column = make("Frame", {
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.fromOffset(width - 16 - 38 - 78, 0), -- (padding, icon, Open button)
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = holder,
	}, { make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }) })
	text({
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = title,
		Font = F.Bold,
		TextSize = 16,
		TextColor3 = CREAM,
		Parent = column,
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = detail,
		TextSize = 13,
		TextColor3 = SOFT,
		Parent = column,
	})
	local open = make("TextButton", {
		Name = "Open",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(68, 36),
		BackgroundColor3 = GOLD,
		Text = "Open",
		Font = F.Bold,
		TextSize = 14,
		TextColor3 = GREEN_DARK,
		AutoButtonColor = true,
		Parent = holder,
	}, { corner(18) })
	onTap(open, onOpen)
end

local function sectionTitle(parent: Instance, order: number, title: string)
	text({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 18),
		Text = title,
		Font = F.Heavy,
		TextSize = 12,
		TextColor3 = GOLD,
		Parent = parent,
	})
end

local function renderMilestone(card: Card)
	local m = card.milestone :: any
	local s = m.summary or {}
	local view = screenSize()
	local width = math.floor(math.min(400, view.X - 24))
	local compact = view.Y < 560 -- a phone held sideways
	local maxHeight = math.floor(view.Y * (if compact then 0.95 else 0.86))
	panel.Size = UDim2.fromOffset(width, 0)
	panel.BackgroundColor3 = GREEN
	local stroke = panel:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = GOLD
	end

	-- the header: the emblem, the level, the title and the line
	local headerHeight = if compact then 122 else 178
	local emblemSize = if compact then 38 else 64
	local emblemTop = if compact then 6 else 10
	local header = make("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, headerHeight),
		BackgroundColor3 = GREEN_LIGHT,
		ClipsDescendants = true,
		Parent = panel,
	}, {
		corner(14),
		make("UIGradient", {
			Color = ColorSequence.new(GREEN_LIGHT, GREEN_DARK),
			Rotation = 90,
		}),
	})
	make("Frame", { -- (square off the header's bottom corners)
		Position = UDim2.new(0, 0, 1, -14),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = GREEN_DARK,
		BorderSizePixel = 0,
		Parent = header,
	})
	local emblem = make("Frame", {
		Name = "Emblem",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, emblemTop),
		Size = UDim2.fromOffset(emblemSize, emblemSize),
		BackgroundColor3 = GREEN_DARK,
		ZIndex = 3,
		Parent = header,
	}, {
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		make("UIStroke", { Color = GOLD, Thickness = 3 }),
		make("UIGradient", {
			Color = ColorSequence.new(GREEN, GREEN_DARK),
			Rotation = 45,
		}),
		make("UIScale", { Scale = 0.4 }),
	})
	text({
		Size = UDim2.fromScale(1, 0.3),
		Position = UDim2.fromScale(0, 0.06),
		Text = "★",
		Font = F.Heavy,
		TextSize = if compact then 10 else 13,
		TextColor3 = GOLD_LIGHT,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
		Parent = emblem,
	})
	text({
		Size = UDim2.fromScale(1, 0.62),
		Position = UDim2.fromScale(0, 0.28),
		Text = m.emblem or tostring(m.level),
		Font = F.Heavy,
		TextSize = if compact then 22 else 30,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
		Parent = emblem,
	})
	local y = emblemTop + emblemSize + (if compact then 2 else 6)
	text({
		Name = "Level",
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.new(1, 0, 0, 16),
		Text = `LEVEL {m.level}  ·  {if card.to > card.from then "LEVEL UP" else "NEW IN MAPLEWOOD"}`,
		Font = F.Heavy,
		TextSize = 12,
		TextColor3 = GOLD_LIGHT,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
	})
	text({
		Name = "Headline",
		Position = UDim2.fromOffset(0, y + 16),
		Size = UDim2.new(1, 0, 0, if compact then 26 else 32),
		Text = m.headline,
		Font = F.Heavy,
		TextSize = if compact then 22 else 27,
		TextColor3 = CREAM,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
	})
	text({
		Name = "Tagline",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, y + (if compact then 42 else 50)),
		Size = UDim2.new(1, -28, 0, if compact then 32 else 38),
		Text = m.tagline,
		TextSize = if compact then 13 else 15,
		TextColor3 = CREAM,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = header,
	})
	-- a single soft gold shine across the header
	local shine = make("Frame", {
		Position = UDim2.fromScale(-0.5, 0),
		Size = UDim2.fromScale(0.35, 1),
		BackgroundColor3 = GOLD_LIGHT,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = header,
	}, {
		make("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
		}),
	})
	task.delay(0.25, function()
		local tween = TweenService:Create(
			shine,
			TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ Position = UDim2.fromScale(1.2, 0) }
		)
		tween.Completed:Connect(function()
			shine:Destroy()
		end)
		tween:Play()
	end)
	local emblemScale = emblem:FindFirstChildOfClass("UIScale") :: UIScale
	task.delay(0.1, function()
		TweenService:Create(
			emblemScale,
			TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
	end)

	-- the list
	local footerHeight = if compact then 54 else 64
	local scroll = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(0, headerHeight),
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = GOLD,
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
	local inner = width - 24
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	-- what the player has done, from the save
	sectionTitle(scroll, nextOrder(), "YOUR WORK IN MAPLEWOOD")
	local grid = make("Frame", {
		Name = "Summary",
		LayoutOrder = nextOrder(),
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = scroll,
	}, {
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Wraps = true,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
	})
	local quality = if s.quality then `{s.quality}%` else "Not recorded yet"
	local qualityNote = if s.quality and (s.rated or 0) < (s.jobs or 0)
		then `From your {s.rated} rated jobs`
		else nil
	tile(grid, 1, "Jobs finished", commas(s.jobs or 0))
	tile(
		grid,
		2,
		"Career earnings",
		Format.cash(s.earnings or 0),
		`Pay and tips. Wallet now: {Format.cash(s.bank or 0)}`
	)
	tile(grid, 3, "Tips earned", Format.cash(s.tips or 0))
	tile(grid, 4, "Average quality", quality, qualityNote)
	tile(grid, 5, "Perfect jobs", commas(s.perfect or 0))
	tile(grid, 6, "Customers served", commas(s.customers or 0))
	tile(grid, 7, "Reputation", `★ {commas(s.stars or 0)}`)
	tile(grid, 8, "Skill experience", `{commas(s.skillXp or 0)} XP`)
	tile(
		grid,
		9,
		"Strongest skill",
		if s.topSkill then `{s.topSkill.icon} {s.topSkill.name}` else "None yet",
		if s.topSkill then `{commas(s.topSkill.xp)} XP` else nil
	)
	tile(
		grid,
		10,
		"Most finished job",
		if s.topJob then s.topJob.name else "None yet",
		if s.topJob then (if s.topJob.count == 1 then "Once" else `{commas(s.topJob.count)} times`) else nil
	)

	-- what the milestone gave
	sectionTitle(scroll, nextOrder(), "NOW YOURS")
	gift(
		scroll,
		nextOrder(),
		"Skills",
		"🎓",
		"The Skills app",
		"Your professional experience and work history",
		inner,
		function()
			close(m.app or "Skills")
		end
	)
	if m.cap then
		gift(
			scroll,
			nextOrder(),
			"Cap",
			"🧢",
			"Maplewood Professional Cap",
			"Free and yours for good. Wear it any time from the Wardrobe.",
			inner,
			function()
				close(nil)
				PhoneController.OpenWardrobe()
			end
		)
	end
	if m.message then
		gift(
			scroll,
			nextOrder(),
			"Message",
			"💬",
			"A message from Mr. Collins",
			"From the Community Center",
			inner,
			function()
				close("Messages")
			end
		)
	end
	if m.achievement then
		gift(
			scroll,
			nextOrder(),
			"Achievement",
			"🏅",
			"Achievement: Maplewood Professional",
			"Career  ·  in your collection in the Community app",
			inner,
			function()
				close("Community")
			end
		)
	end

	-- anything else this level opened (the usual lines)
	for _, section in SECTIONS do
		local first = true
		for _, e in card.entries do
			if e.kind ~= section.kind or e.kind == "Milestone" or e.key == `App:{m.app}` then
				continue
			end
			if first then
				first = false
				sectionTitle(scroll, nextOrder(), section.title)
			end
			row(scroll, nextOrder(), e, inner, GREEN_DARK)
		end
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
		Size = UDim2.new(1, -24, 0, if compact then 40 else 44),
		BackgroundColor3 = GOLD,
		Text = "Continue",
		Font = F.Bold,
		TextSize = 17,
		TextColor3 = GREEN_DARK,
		Parent = footer,
	}, { corner(22) })
	onTap(done, function()
		close(nil)
	end)

	fitList(scroll, layout, width, headerHeight + footerHeight, 60, maxHeight)
end

local function render(card: Card)
	for _, child in panel:GetChildren() do
		if not (child:IsA("UICorner") or child:IsA("UIStroke") or child:IsA("UIScale")) then
			child:Destroy()
		end
	end
	if card.milestone then
		renderMilestone(card)
		return
	end
	panel.BackgroundColor3 = C.Navy
	local stroke = panel:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = C.Gold
	end
	local view = screenSize()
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
		Text = if leveled then "LEVEL UP!" else "NEW FOR YOU",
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
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, -- never over the Open buttons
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
	local empty = #card.entries == 0
	if empty then
		order += 1
		text({
			Name = "WellDone",
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "Well done!",
			Font = F.Heavy,
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = scroll,
		})
	end
	text({
		Name = "Next",
		LayoutOrder = order + 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = if card.nextLevel and card.nextName
			then `Next at Level {card.nextLevel}: {card.nextName}`
			else "Keep working to grow your name.",
		TextSize = if empty then 16 else 14,
		TextColor3 = if empty then C.OffWhite else C.Muted,
		TextXAlignment = if empty then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
		Parent = scroll,
	})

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
	onTap(done, function()
		close(nil)
	end)

	fitList(scroll, layout, width, 76 + footerHeight, 40, maxHeight)
end

-- On a touch screen the open phone stands in the middle, full screen or not: the card would come up
-- behind it, with the phone's Rotate button over its Continue (QA, 2026-12-26). A computer's phone
-- stands at the side.
local function phoneInFront(): boolean
	return PhoneController.IsFullScreen()
		or (PhoneController.IsOpen() and UserInputService.PreferredInput == Enum.PreferredInput.Touch)
end

local function show(card: Card)
	current = card
	-- (an older card still up goes: this one has everything on it, and closing that one would have told
	-- the server this one was seen)
	gui.Enabled = false
	-- the job's or the run's own reward card goes first, a ringing call (7.5), an open phone the
	-- card would be behind (it shows once the phone goes down), and a certificate they've just earned
	while
		os.clock() < waitUntil
		or PhoneController.IsRinging()
		or phoneInFront()
		or CertificateController.IsDue()
	do
		task.wait(0.25)
	end
	if current ~= card then
		return -- a newer card took its place
	end
	render(card)
	tapsFrom = os.clock() + FIRST_TAP
	gui.Enabled = true
	local scale = panel:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = 0.6
	local grow = TweenService:Create(
		scale,
		TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Scale = 1 }
	)
	grow.Completed:Once(function()
		if current and refit then
			refit()
		end
	end)
	grow:Play()
	if chime then
		SoundService:PlayLocalSound(chime)
	end
	-- a call, or the player, can bring the phone up over the card: it steps aside meanwhile
	while current == card do
		local covered = phoneInFront() or CertificateController.IsUp()
		if gui.Enabled == covered then
			if not covered then
				render(card) -- (the screen may have turned, or the cash changed)
				tapsFrom = os.clock() + FIRST_TAP
			end
			gui.Enabled = not covered
		end
		task.wait(0.1)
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
	if Rowing.open() then -- (Level 15) a finished row's own card (RowFinishController), as a run's
		Net.event("RowingUpdate").OnClientEvent:Connect(function(kind: unknown)
			if kind == "Reward" then
				waitUntil = math.max(waitUntil, os.clock() + AFTER_EVENT_REWARD)
			end
		end)
	end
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
	-- (playtest 2026-12-13) laid out again when the screen turns (portrait and landscape), and
	-- once the device has finished turning after the full-screen phone closes
	local relayout = false
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if relayout then
			return
		end
		relayout = true
		task.delay(0.1, function()
			relayout = false
			if current and gui.Enabled then
				render(current)
			end
		end)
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
