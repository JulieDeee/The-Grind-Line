--!strict
-- The phone's Wallpapers app (2026-12-13; Config/Wallpapers). Three sections of pictures: Free,
-- Buy with cash and Robux. Tap one to see it large, then Use it, or Buy it (cash), or Buy it with
-- Robux (Roblox's own purchase prompt). Owned ones always show Use, never Buy.
--
-- Built for a collection of 100 and more (2026-12-18):
--   * The grid shows small thumbnails (216x384), and each loads only when it comes within a
--     screen of the visible part of the list, so a long list costs little memory or download.
--   * The large preview and the home screen use the full picture (576x1024). The preview shows
--     the thumbnail at once, and the full picture covers it as soon as it has loaded.
--   * A row of filters: All, Owned, and each theme that has a wallpaper (Config/Wallpapers.THEMES).
--   * Every picture is marked: "In use" with a green outline, "Owned", "Free", or its price.
--   * Back from a large picture returns to the same place in the list.
--
-- Every change goes through the server (WallpaperAction); WallpaperService checks ownership and
-- prices and sends the result back (WallpaperUpdate). The home screen shows the wallpaper in use
-- (ctx.setWallpaper).
--
-- Hosting (P12.2): this module is the whole Wallpapers screen. It draws into whatever body it is
-- given, and keeps its own list, filters, lazy loading, purchases and server calls. Today the
-- phone hosts it as the "Wallpapers" app. In the redesign, Shopping › Phone Studio hosts the same
-- screen: it calls WallpaperApp.render(body) and WallpaperApp.reset() on entry, and passes
-- ctx.isShowing() (true while the Wallpapers screen is on view) so updates redraw it there.
-- Without ctx.isShowing, "showing" means the open app is "Wallpapers", as before.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wallpapers = require(ReplicatedStorage.Shared.Config.Wallpapers)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.Colors
local F = Theme.Fonts

local GREEN = Color3.fromRGB(14, 122, 91) -- the app's color (Config/Apps)
local GREEN_LIGHT = Color3.fromRGB(209, 250, 229)
local INK = C.Navy
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local ROBUX_GOLD = Color3.fromRGB(217, 154, 28)
local TOUCH = 44 -- smallest touch target, in phone points
local ASPECT = 9 / 16 -- the pictures are portrait 9:16
local GAP = 8 -- between pictures in the grid
local OWNED = "Owned" -- the filter for the player's own (not a theme name)

local WallpaperApp = {}

local ctx: { [string]: any } = {}
local current = Wallpapers.DEFAULT
local owned: { [string]: boolean } = {}
local selected: string? = nil -- the wallpaper shown large, or nil for the list
local filter: string? = nil -- nil for All, OWNED, or a theme
local listScroll: Vector2? = nil -- where the list was when a picture was opened
local busy = false

-- Thumbnails waiting to load: each tile's button and picture, until it is near the visible part.
local waiting: { { button: ImageButton, image: string } } = {}
local lazyConnections: { RBXScriptConnection } = {}

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

-- The phone is drawn at a design size and zoomed to the screen (a UIScale): sizes are set in design
-- points, so a measured screen size is divided by the zoom.
local function zoom(inst: Instance): number
	local z = 1
	local node: Instance? = inst
	while node do
		local s = node:FindFirstChildOfClass("UIScale")
		if s then
			z *= s.Scale
		end
		node = node.Parent
	end
	return if z > 0 then z else 1
end

local function owns(w: Wallpapers.Wallpaper): boolean
	return w.kind == "Free" or owned[w.id] == true
end

-- Lazy thumbnails ---------------------------------------------------------------------------

local function stopLazy()
	for _, c in lazyConnections do
		c:Disconnect()
	end
	table.clear(lazyConnections)
	table.clear(waiting)
end

-- Loads the thumbnails within a screen above or below the visible part of the list.
local function loadNear(scroller: ScrollingFrame)
	local top = scroller.AbsolutePosition.Y
	local height = scroller.AbsoluteSize.Y
	local from, to = top - height, top + height * 2
	local i = 1
	while i <= #waiting do
		local item = waiting[i]
		local button = item.button
		if button.Parent == nil then
			stopLazy() -- the list is gone (redrawn, or another app opened)
			return
		end
		local y = button.AbsolutePosition.Y
		if y + button.AbsoluteSize.Y >= from and y <= to then
			button.Image = item.image
			waiting[i] = waiting[#waiting]
			waiting[#waiting] = nil
		else
			i += 1
		end
	end
	if #waiting == 0 then
		stopLazy()
	end
end

local function startLazy(scroller: Instance)
	if not scroller:IsA("ScrollingFrame") or #waiting == 0 then
		return
	end
	local function check()
		loadNear(scroller)
	end
	table.insert(lazyConnections, scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(check))
	table.insert(lazyConnections, scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(check))
	-- the grid's cells get their places a frame or two after they are made
	table.insert(lazyConnections, scroller:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(check))
	task.defer(check)
end

-- The list -------------------------------------------------------------------------------------

-- A small pill over a picture's corner: "In use", "Owned", "Free" or the price.
local function tag(parent: Instance, w: Wallpapers.Wallpaper)
	local label, bg, fg
	if w.id == current then
		label, bg, fg = "In use", C.Emerald, C.White
	elseif owns(w) then
		label, bg, fg = if w.kind == "Free" then "Free" else "Owned", C.White, GREEN
	elseif w.kind == "Robux" then
		label, bg, fg = Wallpapers.priceText(w), C.Navy, C.Gold
	else
		label, bg, fg = Wallpapers.priceText(w), C.White, INK
	end
	make("TextLabel", {
		Name = "Tag",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 5),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = bg,
		BackgroundTransparency = 0.05,
		Text = label,
		TextColor3 = fg,
		Font = F.Heavy,
		TextSize = 12,
		ZIndex = 3,
		Parent = parent,
	}, {
		corner(9),
		make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
	})
end

local function tile(parent: Instance, order: number, w: Wallpapers.Wallpaper)
	local button = make("ImageButton", {
		Name = w.id,
		LayoutOrder = order,
		BackgroundColor3 = C.Navy2, -- shown until the thumbnail loads
		Image = "", -- set by loadNear
		ScaleType = Enum.ScaleType.Crop,
		AutoButtonColor = true,
		Parent = parent,
	}, {
		corner(10),
	}) :: ImageButton
	table.insert(waiting, { button = button, image = w.thumb })
	if w.id == current then
		make("UIStroke", {
			Color = C.Emerald,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = button,
		})
	end
	-- the name, on a dark band along the bottom
	text({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.4,
		Text = w.name,
		TextColor3 = C.White,
		Font = F.Bold,
		TextSize = 12,
		TextWrapped = true,
		ZIndex = 2,
		Parent = button,
	})
	tag(button, w)
	button.Activated:Connect(function()
		local body = parent.Parent
		listScroll = if body and body:IsA("ScrollingFrame") then body.CanvasPosition else nil
		selected = w.id
		ctx.renderApp()
		ctx.scrollTop()
	end)
end

local function grid(body: Instance, order: number, list: { Wallpapers.Wallpaper })
	local holder = make("Frame", {
		Name = "Grid",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	})
	-- Three across; each cell as tall as a 9:16 picture of its width (set from the real width, and
	-- again whenever the phone changes size).
	local layout = make("UIGridLayout", {
		CellSize = UDim2.fromOffset(80, 142),
		CellPadding = UDim2.fromOffset(GAP, GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = holder,
	})
	local function fit()
		local inner = holder.AbsoluteSize.X / zoom(holder)
		local width = math.max(60, math.floor((inner - GAP * 2) / 3))
		layout.CellSize = UDim2.fromOffset(width, math.floor(width / ASPECT))
	end
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	for i, w in list do
		tile(holder, i, w)
	end
end

local function sectionNote(body: Instance, order: number, s: string)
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

-- The filters, in a row that scrolls sideways: All, Owned, then each theme with a wallpaper.
local function filters(body: Instance, order: number)
	local row = make("ScrollingFrame", {
		Name = "Filters",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Parent = body,
	}, {
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	})
	local choices: { { label: string, value: string? } } = {
		{ label = "All", value = nil },
		{ label = OWNED, value = OWNED },
	}
	for _, theme in Wallpapers.themesIn(Wallpapers.LIST) do
		table.insert(choices, { label = theme, value = theme })
	end
	for i, choice in choices do
		local on = filter == choice.value
		local chip = make("TextButton", {
			Name = choice.label,
			LayoutOrder = i,
			Size = UDim2.fromOffset(0, TOUCH - 8),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = if on then GREEN else GREEN_LIGHT,
			Text = choice.label,
			TextColor3 = if on then C.White else GREEN,
			Font = F.Bold,
			TextSize = 13,
			Parent = row,
		}, {
			corner(18),
			make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
		})
		chip.Activated:Connect(function()
			if filter ~= choice.value then
				filter = choice.value
				local keep = row.CanvasPosition -- the chips stay where they were
				local host = row.Parent
				ctx.renderApp()
				ctx.scrollTop()
				local newRow = host and host:FindFirstChild("Filters")
				if newRow and newRow:IsA("ScrollingFrame") then
					task.defer(function()
						newRow.CanvasPosition = keep
					end)
				end
			end
		end)
	end
end

-- The wallpapers of one section that pass the filter.
local function shown(kind: Wallpapers.Kind): { Wallpapers.Wallpaper }
	local list = Wallpapers.ofKind(kind)
	if filter == OWNED then
		local out = {}
		for _, w in list do
			if owns(w) then
				table.insert(out, w)
			end
		end
		return out
	end
	return Wallpapers.withTheme(list, filter)
end

local function list(body: Instance)
	local now = Wallpapers.get(current)
	local have = 0
	for _, w in Wallpapers.LIST do
		if owns(w) then
			have += 1
		end
	end
	local yours = `You have {have} of {#Wallpapers.LIST}.`
	ctx.card(
		body,
		1,
		"Your phone's wallpaper",
		if now
			then `In use: {now.name}. {yours} Tap a picture to see it large.`
			else `{yours} Tap a picture to see it large.`
	)
	filters(body, 2)
	local order = 3
	local any = false
	for _, section in Wallpapers.SECTIONS do
		local items = shown(section.kind)
		if #items > 0 then
			any = true
			ctx.sectionTitle(body, order, `{section.title} ({#items})`)
			order += 1
			if section.kind == "Cash" then
				sectionNote(
					body,
					order,
					`{Wallpapers.priceText(Wallpapers.ofKind("Cash")[1])} each, from your Wallet.`
				)
				order += 1
			elseif section.kind == "Robux" then
				sectionNote(
					body,
					order,
					`{Format.robux(Wallpapers.ROBUX_PRICE)} each, through Roblox. Buy once, keep it.`
				)
				order += 1
			end
			grid(body, order, items)
			order += 1
		end
	end
	if not any then
		sectionNote(body, order, "Nothing here yet.")
	end
	startLazy(body)
end

-- One wallpaper, large ------------------------------------------------------------------------

local function act(action: string, w: Wallpapers.Wallpaper)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("WallpaperAction"):InvokeServer(action, w.id)
		end)
		busy = false
		if not ok or type(result) ~= "table" then
			ctx.showToast("Something went wrong. Try again.")
		elseif not result.ok then
			ctx.showToast(result.message or "That didn't work")
		elseif action == "Use" then
			ctx.showToast(`{w.name} is on your phone`)
		elseif w.kind == "Cash" then
			ctx.showToast(`Bought {w.name}. It's on your phone now.`)
		end
	end)
end

local function bigButton(
	parent: Instance,
	order: number,
	label: string,
	bg: Color3,
	fg: Color3,
	onTap: (() -> ())?
)
	local b = make("TextButton", {
		Name = "Action",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = bg,
		Text = label,
		TextColor3 = fg,
		Font = F.Heavy,
		TextSize = 15,
		AutoButtonColor = onTap ~= nil,
		Parent = parent,
	}, { corner(22) })
	if onTap then
		b.Activated:Connect(onTap)
	end
end

local function detail(body: Instance, w: Wallpapers.Wallpaper)
	local back = make("TextButton", {
		Name = "Back",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = GREEN_LIGHT,
		Text = "‹  All wallpapers",
		TextColor3 = GREEN,
		Font = F.Bold,
		TextSize = 14,
		Parent = body,
	}, { corner(22) })
	back.Activated:Connect(function()
		selected = nil
		local was = listScroll
		listScroll = nil
		ctx.renderApp()
		ctx.scrollTop()
		if was and body:IsA("ScrollingFrame") then
			-- back to the same place, once the list has its height
			task.defer(function()
				task.wait()
				body.CanvasPosition = was
			end)
		end
	end)
	-- the picture, large, in a phone-shaped frame
	local frame = make("Frame", {
		Name = "Preview",
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center }),
	})
	-- The thumbnail at once (the list already loaded it), and the full picture over it: an image
	-- still loading draws nothing, so the thumbnail shows until the full one arrives. (Not hidden
	-- with ImageTransparency = 1 until IsLoaded: Roblox never loads a fully transparent image.)
	local picture = make("ImageLabel", {
		Name = "Picture",
		Size = UDim2.fromOffset(150, 267),
		BackgroundColor3 = C.Navy2,
		Image = w.thumb,
		ScaleType = Enum.ScaleType.Crop,
		Parent = frame,
	}, {
		corner(16),
		make("UIStroke", { Color = C.Navy, Thickness = 3 }),
	})
	make("ImageLabel", {
		Name = "Full",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = w.image,
		ScaleType = Enum.ScaleType.Crop,
		Parent = picture,
	}, {
		corner(16),
	})
	-- 62% of the screen's width, 9:16
	local function fit()
		local width = math.max(100, math.floor(frame.AbsoluteSize.X / zoom(frame) * 0.62))
		picture.Size = UDim2.fromOffset(width, math.floor(width / ASPECT))
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	local info = ctx.card(body, 3, w.name, nil)
	local status
	if w.id == current then
		status = "On your phone now"
	elseif owns(w) then
		status = if w.kind == "Free" then "Free for everyone" else "You own this"
	elseif w.kind == "Robux" then
		status = `{Wallpapers.priceText(w)} through Roblox · buy once, keep it`
	else
		status = `{Wallpapers.priceText(w)} from your Wallet · buy once, keep it`
	end
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = `{status}\n{table.concat(w.themes, " · ")}`,
		TextColor3 = INK_MUTED,
		Font = F.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = info,
	})
	if w.id == current then
		bigButton(body, 4, "In use", C.OffWhite, INK_MUTED, nil)
	elseif owns(w) then
		bigButton(body, 4, "Use this wallpaper", C.Emerald, C.White, function()
			act("Use", w)
		end)
	elseif w.kind == "Robux" then
		bigButton(body, 4, `Buy for {Wallpapers.priceText(w)}`, C.Navy, ROBUX_GOLD, function()
			act("Buy", w)
		end)
	else
		bigButton(body, 4, `Buy for {Wallpapers.priceText(w)}`, C.Gold, INK, function()
			act("Buy", w)
		end)
	end
end

local function render(body: Instance)
	stopLazy()
	local w = selected and Wallpapers.get(selected)
	if w then
		detail(body, w)
	else
		list(body)
	end
end

-- Takes the server's view ({ current, owned, message? }). Returns true if it was usable.
local function setView(raw: unknown): boolean
	if type(raw) ~= "table" then
		return false
	end
	local view = raw :: any
	if type(view.current) == "string" and Wallpapers.get(view.current) then
		current = view.current
	end
	owned = {}
	if type(view.owned) == "table" then
		for id, on in view.owned do
			if type(id) == "string" and on == true then
				owned[id] = true
			end
		end
	end
	local w = Wallpapers.get(current)
	if w and ctx.setWallpaper then
		ctx.setWallpaper(w.image)
	end
	if type(view.message) == "string" then
		ctx.showToast(view.message)
	end
	return true
end

-- Is the Wallpapers screen on view? The host can say (ctx.isShowing); otherwise it is the app.
local function showing(): boolean
	if ctx.isShowing then
		return ctx.isShowing() == true
	end
	return ctx.appId ~= nil and ctx.appId() == "Wallpapers"
end

WallpaperApp.screens = {
	Wallpapers = render,
}

-- The screen itself, for a host other than the Wallpapers app (Shopping › Phone Studio).
WallpaperApp.render = render

-- Opening the app starts on the list, unfiltered.
function WallpaperApp.reset()
	selected = nil
	filter = nil
	listScroll = nil
end

-- Shows one wallpaper large (when the app is open).
function WallpaperApp.show(id: string)
	if Wallpapers.get(id) then
		selected = id
		if showing() then
			ctx.renderApp()
			ctx.scrollTop()
		end
	end
end

-- The picture of the wallpaper in use (rbxassetid).
function WallpaperApp.currentImage(): string
	local w = Wallpapers.get(current) or Wallpapers.get(Wallpapers.DEFAULT)
	return if w then w.image else ""
end

function WallpaperApp.init(context: { [string]: any })
	ctx = context
	Net.event("WallpaperUpdate").OnClientEvent:Connect(function(raw: unknown)
		if setView(raw) and showing() then
			ctx.renderApp()
		end
	end)
	task.spawn(function()
		local ok, raw = pcall(function()
			return Net.func("GetWallpapers"):InvokeServer()
		end)
		if ok and setView(raw) and showing() then
			ctx.renderApp()
		end
	end)
end

return WallpaperApp
