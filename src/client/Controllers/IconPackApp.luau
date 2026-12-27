--!strict
-- Shopping › Phone Studio › Icon packs (Julie, 2026-12-20: "you can add the icon packs to the
-- shopping page"; docs/gameplay/ICON_PACKS.md). Every pack, with its name, a preview of its icons and
-- its price, in three sections: Free (Standard first), Buy with cash, and Robux.
--   * Tap a pack to see all 11 of its icons, then Use it (free or owned) or Buy it (cash).
--   * A Robux pack shows its Robux price with the Robux icon and "Coming soon" in place of Buy, until
--     its developer product exists and Julie approves purchase testing (Config/IconPacks).
--   * The pack in use draws the phone's icons: the home screen, the dock and each app's header
--     (IconPackApp.image, read by PhoneController; it redraws through IconPackApp.onChange).
--
-- Every change goes through the server (IconPackAction); IconPackService checks ownership, prices
-- and cash, and sends the result back (IconPackUpdate). Phone/PackView decides what each pack shows.
-- Hosted by ShopApps (Phone Studio's Icon packs tab): it calls render(body, order, bar), back() and reset().

--
-- Loading (Julie, 2026-12-21: "it took awhile for the icon packs to load"): every pack picture is
-- one small copy (PackView.SMALL), fetched quietly in the background a little after joining, in the
-- list's order (PackView.preloadList), so the list and the packs' pages are ready when Shopping
-- opens. An icon still on its way shows as a soft tile, not a gap.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local IconPacks = require(ReplicatedStorage.Shared.Config.IconPacks)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local PackView = require(script.Parent.Parent.Phone.PackView)
local Tokens = require(script.Parent.Parent.Phone.Tokens)

local F = Theme.Fonts

-- Shopping's charcoal page (P12.2 step 3)
local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end
local T = Tokens.COLORS
local WHITE = rgb(T.White)
local BLUE = rgb(T.RoyalBlue)
local INK = rgb(T.InkOnDark)
local INK_MUTED = rgb(T.InkOnDarkMuted)
local CARD = rgb(T.CardDark)
local RAISED = rgb(T.RaisedDark)
local TOUCH = 44 -- smallest touch target, in phone points
local ROW_ICON = 36 -- the small icons on a pack's row
local PAGE_COLUMNS = 4 -- the icons on a pack's own page, four across
local PLACEHOLDER = RAISED -- the soft tile under an icon still loading

-- The background fetch: it starts this long after the packs arrive (the world loads first), a few
-- pictures at a time.
local PRELOAD_AFTER = 8
local PRELOAD_BATCH = 6

local SECTIONS = {
	{ kind = "Free", title = "Free" },
	{ kind = "Cash", title = "Buy with cash" },
	{ kind = "Robux", title = "Robux" },
}

local IconPackApp = {}

local ctx: { [string]: any } = {}
local view = PackView.new(IconPacks)
local selected: string? = nil -- the pack shown on its own page, or nil for the list
local listScroll: Vector2? = nil -- where the list was when a pack was opened
local busy = false
local lastBody: Instance? = nil -- the body the section was last drawn into
local listeners: { () -> () } = {}
local loading: { ImageLabel } = {} -- icons showing their soft tile until their picture arrives
local watching = false
local preloading = false

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

-- Icons still loading keep their soft tile; it goes as each picture arrives. One check a few times a
-- second while any are waiting (an icon taken off the screen stops being watched).
local function watchLoading()
	if watching then
		return
	end
	watching = true
	task.spawn(function()
		while #loading > 0 do
			task.wait(0.2)
			local i = 1
			while i <= #loading do
				local image = loading[i]
				if image.Parent == nil or image.IsLoaded then
					image.BackgroundTransparency = 1
					loading[i] = loading[#loading]
					loading[#loading] = nil
				else
					i += 1
				end
			end
		end
		watching = false
	end)
end

-- Shows `picture`'s soft tile until it has loaded (already fetched: none at all). The home screen's
-- icons use it too.
function IconPackApp.watch(picture: ImageLabel)
	picture.BackgroundTransparency = if picture.IsLoaded then 1 else 0
	if not picture.IsLoaded then
		table.insert(loading, picture)
		watchLoading()
	end
end

-- One app's icon in a pack: the pack's picture, or the phone's built-in icon in the app's colour
-- (an app with no picture yet).
local function appTile(parent: Instance, order: number, packId: string, appId: string, size: number)
	local app = Apps.get(appId)
	local image = view:picture(packId, appId, PackView.SMALL)
	local tile = make(if image then "ImageLabel" else "TextLabel", {
		Name = appId,
		LayoutOrder = order,
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = if image
			then PLACEHOLDER
			elseif app then Color3.fromRGB(app.color[1], app.color[2], app.color[3])
			else RAISED,
		Parent = parent,
	}, { corner(math.floor(size * 0.24)) })
	if image then
		local picture = tile :: ImageLabel
		picture.Image = image
		picture.ScaleType = Enum.ScaleType.Crop
		IconPackApp.watch(picture)
	else
		local label = tile :: TextLabel
		label.Text = if app then app.icon else "?"
		label.TextSize = math.floor(size * 0.5)
		label.Font = F.Bold
		label.TextColor3 = WHITE
	end
	return tile
end

-- The list --------------------------------------------------------------------------------------

local function tagPill(parent: Instance, p: IconPacks.Pack)
	local s = view:state(p)
	local bg, fg = RAISED, WHITE
	if s == "InUse" then
		bg, fg = BLUE, WHITE
	elseif s == "Free" then
		fg = rgb(T.MoneyOnDark)
	elseif s == "Owned" then
		fg = rgb(T.OwnedInk)
	elseif s == "Soon" then
		fg = INK_MUTED
	elseif p.kind == "Robux" then
		bg, fg = INK, rgb(T.Charcoal)
	end
	make("TextLabel", {
		Name = "Tag",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = bg,
		Text = view:tag(p),
		TextColor3 = fg,
		Font = F.Heavy,
		TextSize = 12,
		Parent = parent,
	}, {
		corner(11),
		make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})
end

local function packRow(parent: Instance, order: number, p: IconPacks.Pack)
	local row = make("TextButton", {
		Name = p.id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 22 + 8 + ROW_ICON + 24),
		BackgroundColor3 = CARD,
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		}),
	})
	if p.id == view.current then
		make("UIStroke", {
			Color = rgb(T.NewDot),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = row,
		})
	end
	text({
		Name = "Name",
		Size = UDim2.new(1, -96, 0, 22),
		Text = p.name,
		TextColor3 = INK,
		Font = F.Bold,
		TextSize = 15,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	tagPill(row, p)
	local strip = make("Frame", {
		Name = "Icons",
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, ROW_ICON),
		BackgroundTransparency = 1,
		Parent = row,
	}, {
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, appId in PackView.ROW_APPS do
		appTile(strip, i, p.id, appId, ROW_ICON)
	end
	row.Activated:Connect(function()
		local body = parent
		listScroll = if body:IsA("ScrollingFrame") then body.CanvasPosition else nil
		selected = p.id
		ctx.renderApp()
		ctx.scrollTop()
	end)
end

local function note(body: Instance, order: number, s: string)
	text({
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = s,
		TextColor3 = INK_MUTED,
		Font = F.Medium,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body,
	})
end

local function list(body: Instance, order: number): number
	local now = IconPacks.get(view.current)
	local have, total = view:count()
	ctx.card(
		body,
		order,
		"Icon packs",
		`In use: {if now then now.name else "Standard"}. You can use {have} of {total}. Tap a pack to see all its icons.`
	)
	order += 1
	for _, section in SECTIONS do
		local packs = IconPacks.ofKind(section.kind :: IconPacks.Kind)
		if #packs > 0 then
			ctx.sectionTitle(body, order, `{section.title} · {#packs}`)
			order += 1
			if section.kind == "Cash" then
				note(body, order, "Buy once from your Wallet, and keep it.")
				order += 1
			elseif section.kind == "Robux" and not IconPacks.ROBUX_ON_SALE then
				note(body, order, "Robux packs are coming soon.")
				order += 1
			end
			for _, p in packs do
				packRow(body, order, p)
				order += 1
			end
		end
	end
	return order
end

-- One pack, on its own page -------------------------------------------------------------------

local function act(action: string, p: IconPacks.Pack)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("IconPackAction"):InvokeServer(action, p.id)
		end)
		busy = false
		if not ok or type(result) ~= "table" then
			ctx.showToast("Something went wrong. Try again.")
		elseif not result.ok then
			ctx.showToast(result.message or "That didn't work")
		elseif action == "Use" then
			ctx.showToast(`{p.name} is on your phone`)
		end
		-- a cash purchase says so itself (IconPackUpdate's message)
	end)
end

-- `bar` (a short phone; Phone/ActionBar): where the button goes, at the foot of the screen.
type Bar = { place: Instance }

local function page(body: Instance, order: number, p: IconPacks.Pack, bar: Bar?): number
	-- ("‹ Icon packs" in the header goes back)
	local info = ctx.card(body, order, p.name, nil)
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = view:status(p),
		TextColor3 = INK_MUTED,
		Font = F.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = info,
	})
	order += 1
	-- all 11 icons, four across, each with its app's name under it
	local grid = make("Frame", {
		Name = "Preview",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = CARD,
		Parent = body,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		}),
		make("UIGridLayout", {
			CellSize = UDim2.new(1 / PAGE_COLUMNS, -6, 0, 82),
			CellPadding = UDim2.fromOffset(8, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, appId in IconPacks.APPS do
		local cell = make("Frame", {
			Name = appId,
			LayoutOrder = i,
			BackgroundTransparency = 1,
			Parent = grid,
		})
		local tile = appTile(cell, 1, p.id, appId, 56)
		tile.AnchorPoint = Vector2.new(0.5, 0)
		tile.Position = UDim2.fromScale(0.5, 0)
		local app = Apps.get(appId)
		text({
			Position = UDim2.fromOffset(-5, 60),
			Size = UDim2.new(1, 10, 0, 20),
			Text = if app then app.name else appId,
			TextColor3 = INK,
			Font = F.Medium,
			TextSize = 12,
			TextWrapped = true,
			Parent = cell,
		})
	end
	order += 1
	local label, action = view:button(p)
	local s = view:state(p)
	local bg, fg = BLUE, WHITE
	if s == "InUse" or s == "Soon" then
		bg, fg = RAISED, INK_MUTED
	elseif action ~= "Use" and p.kind == "Robux" then
		bg, fg = INK, rgb(T.Charcoal)
	end
	local b = make("TextButton", {
		Name = "Action",
		LayoutOrder = order,
		Size = if bar then UDim2.fromScale(1, 1) else UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = bg,
		AutoButtonColor = action ~= nil,
		Text = label,
		TextColor3 = fg,
		Font = F.Heavy,
		TextSize = 15,
		Parent = if bar then bar.place else body,
	}, { corner(12) })
	if action then
		b.Activated:Connect(function()
			act(action, p)
		end)
	end
	return order + 1
end

-- The section, drawn into Shopping's body from `order` on. Returns the next free order.
function IconPackApp.render(body: Instance, order: number, bar: Bar?): number
	lastBody = body
	local p = selected and IconPacks.get(selected)
	if p then
		return page(body, order, p, bar)
	end
	return list(body, order)
end

-- Is a pack's own page open? (Shopping's Back then goes to the list, not out of Phone Studio.)
function IconPackApp.isOnPage(): boolean
	return selected ~= nil and IconPacks.get(selected) ~= nil
end

-- Back from a pack's own page to the list, at the same place. Returns false on the list. `quiet`:
-- the caller redraws (the phone's own Back button does, after Shopping's back).
function IconPackApp.back(quiet: boolean?): boolean
	if not IconPackApp.isOnPage() then
		return false
	end
	selected = nil
	local was = listScroll
	listScroll = nil
	if not quiet then
		ctx.renderApp()
		ctx.scrollTop()
	end
	local body = lastBody
	if was and body and body:IsA("ScrollingFrame") then
		task.defer(function()
			task.wait()
			body.CanvasPosition = was
		end)
	end
	return true
end

-- Opening Phone Studio starts on the list.
function IconPackApp.reset()
	selected = nil
	listScroll = nil
end

-- The picture an app draws with the pack in use, or nil for the phone's built-in icon.
function IconPackApp.image(appId: string): string?
	return view:image(appId)
end

-- Called whenever the pack in use may have changed (the phone redraws its icons).
function IconPackApp.onChange(fn: () -> ())
	table.insert(listeners, fn)
end

local function setView(raw: unknown): boolean
	local before = view.current
	if not view:setView(raw) then
		return false
	end
	if view.current ~= before then
		for _, fn in listeners do
			task.spawn(fn)
		end
	end
	if type(raw) == "table" and type((raw :: any).message) == "string" then
		ctx.showToast((raw :: any).message)
	end
	return true
end

-- Fetches every pack picture in the background, once per session, a few at a time and in the list's
-- order, so Shopping's packs and their pages show at once. Pictures already fetched return at once.
local function preload()
	if preloading then
		return
	end
	preloading = true
	task.wait(PRELOAD_AFTER)
	local kinds = {}
	for _, section in SECTIONS do
		table.insert(kinds, section.kind)
	end
	local queue = view:preloadList(kinds)
	for i = 1, #queue, PRELOAD_BATCH do
		local batch = table.move(queue, i, math.min(i + PRELOAD_BATCH - 1, #queue), 1, {})
		pcall(function()
			ContentProvider:PreloadAsync(batch)
		end)
	end
end

function IconPackApp.init(context: { [string]: any })
	ctx = context
	Net.event("IconPackUpdate").OnClientEvent:Connect(function(raw: unknown)
		if setView(raw) and ctx.isShowing and ctx.isShowing() then
			ctx.renderApp()
		end
	end)
	task.spawn(function()
		local ok, raw = pcall(function()
			return Net.func("GetIconPacks"):InvokeServer()
		end)
		if ok and setView(raw) and ctx.isShowing and ctx.isShowing() then
			ctx.renderApp()
		end
		preload() -- (after the pack in use is known: its icons come first)
	end)
end

return IconPackApp
