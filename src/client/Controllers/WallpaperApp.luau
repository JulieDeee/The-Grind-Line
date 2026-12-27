--!strict
-- The phone's wallpapers (2026-12-13; Config/Wallpapers), in Shopping › Phone Studio since
-- 2026-12-21. Three sections of pictures: Free,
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
-- given, and keeps its own list, filters, lazy loading, purchases and server calls. Until
-- 2026-12-21 the phone hosted it as the "Wallpapers" app; now Shopping › Phone Studio hosts the
-- same screen on its Wallpapers tab (Julie: "get rid of the app and move it all over to
-- shopping"). The host calls WallpaperApp.render(body, order, bar), back() and reset(), and the phone
-- passes ctx.isShowing() (true while the Wallpapers tab is on view) so updates redraw it there.
-- The "Wallpapers" id stays (Config/Apps' HOSTED): a link to it opens Phone Studio's Wallpapers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wallpapers = require(ReplicatedStorage.Shared.Config.Wallpapers)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local ActionBar = require(script.Parent.Parent.Phone.ActionBar)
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
local SHADE = rgb(T.Shade)
local TOUCH = 44 -- smallest touch target, in phone points
local ASPECT = 9 / 16 -- the pictures are portrait 9:16
local TILE_ASPECT = 0.81 -- in the list, a shorter cut of each (P12.2); a tap shows all of it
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
local lastBody: Instance? = nil -- the body the screen was last drawn into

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
local zoom = ActionBar.zoom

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
		label, bg, fg = "✓ In use", BLUE, WHITE
	elseif owns(w) then
		label, bg, fg = "✓ Owned", SHADE, rgb(T.OwnedInk)
		if w.kind == "Free" then
			label, fg = "Free", rgb(T.MoneyOnDark)
		end
	elseif w.kind == "Robux" then
		label, bg, fg = Wallpapers.priceText(w), INK, rgb(T.Charcoal)
	else
		label, bg, fg = Wallpapers.priceText(w), SHADE, WHITE
	end
	make("TextLabel", {
		Name = "Tag",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 5),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = bg,
		BackgroundTransparency = if bg == SHADE then 0.18 else 0,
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
		BackgroundColor3 = RAISED, -- shown until the thumbnail loads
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
			Color = rgb(T.NewDot),
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = button,
		})
	end
	-- the name along the bottom, over a soft shadow; a long one takes two lines
	make("Frame", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = Color3.new(0, 0, 0),
		ZIndex = 2,
		Parent = button,
	}, {
		corner(10),
		make("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new(1, 0.25),
		}),
	})
	text({
		Name = "Name",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 7, 1, -5),
		Size = UDim2.new(1, -10, 0, 30),
		Text = w.name,
		TextColor3 = WHITE,
		Font = F.Bold,
		TextSize = 12,
		TextWrapped = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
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
	-- Three across; each cell's height follows its width (set from the real width, and again whenever
	-- the phone changes size).
	local layout = make("UIGridLayout", {
		CellSize = UDim2.fromOffset(77, 95),
		CellPadding = UDim2.fromOffset(GAP, GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = holder,
	})
	local function fit()
		local inner = holder.AbsoluteSize.X / zoom(holder)
		local width = math.max(60, math.floor((inner - GAP * 2) / 3))
		layout.CellSize = UDim2.fromOffset(width, math.floor(width / TILE_ASPECT))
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
			BackgroundColor3 = if on then BLUE else CARD,
			Text = choice.label,
			TextColor3 = if on then WHITE else INK_MUTED,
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

-- A section's heading: "Free · 10", "$300 each · 10".
local function heading(kind: Wallpapers.Kind, title: string, count: number): string
	if kind == "Cash" then
		return `{Wallpapers.priceText(Wallpapers.ofKind("Cash")[1])} each · {count}`
	elseif kind == "Robux" then
		return `Premium · {Format.robux(Wallpapers.ROBUX_PRICE)} each · {count}`
	end
	return `{title} · {count}`
end

local function list(body: Instance, base: number)
	filters(body, base)
	local order = base + 1
	local any = false
	for _, section in Wallpapers.SECTIONS do
		local items = shown(section.kind)
		if #items > 0 then
			any = true
			ctx.sectionTitle(body, order, heading(section.kind, section.title, #items))
			order += 1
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
	onTap: (() -> ())?,
	fills: boolean? -- (in the bar at the foot, which has the button's size)
)
	local b = make("TextButton", {
		Name = "Action",
		LayoutOrder = order,
		Size = if fills then UDim2.fromScale(1, 1) else UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = bg,
		Text = label,
		TextColor3 = fg,
		Font = F.Heavy,
		TextSize = 15,
		AutoButtonColor = onTap ~= nil,
		Parent = parent,
	}, { corner(12) })
	if onTap then
		b.Activated:Connect(onTap)
	end
end

-- `bar` (a short phone; Phone/ActionBar): where the button goes, at the foot of the screen, and how
-- high the page is.
type Bar = { place: Instance, height: number }

local function detail(body: Instance, w: Wallpapers.Wallpaper, base: number, bar: Bar?)
	-- the picture, large, in a phone-shaped frame ("‹ Wallpapers" in the header goes back)
	local frame = make("Frame", {
		Name = "Preview",
		LayoutOrder = base + 1,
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
		BackgroundColor3 = RAISED,
		Image = w.thumb,
		ScaleType = Enum.ScaleType.Crop,
		Parent = frame,
	}, {
		corner(16),
		make("UIStroke", { Color = RAISED, Thickness = 3 }),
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
	-- 62% of the screen's width, 9:16; on a short phone no taller than what shows above the button
	local most = if bar then math.floor((ActionBar.room(bar.height) - 8) * ASPECT) else math.huge
	local function fit()
		local width = math.max(100, math.floor(frame.AbsoluteSize.X / zoom(frame) * 0.62))
		width = math.min(width, math.max(70, most))
		picture.Size = UDim2.fromOffset(width, math.floor(width / ASPECT))
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	local info = ctx.card(body, base + 2, w.name, nil)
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
	local function button(label: string, bg: Color3, fg: Color3, onTap: (() -> ())?)
		bigButton(if bar then bar.place else body, base + 3, label, bg, fg, onTap, bar ~= nil)
	end
	if w.id == current then
		button("In use", RAISED, INK_MUTED, nil)
	elseif owns(w) then
		button("Use this wallpaper", BLUE, WHITE, function()
			act("Use", w)
		end)
	elseif w.kind == "Robux" then
		button(`Buy for {Wallpapers.priceText(w)}`, INK, rgb(T.Charcoal), function()
			act("Buy", w)
		end)
	else
		button(`Buy for {Wallpapers.priceText(w)}`, BLUE, WHITE, function()
			act("Buy", w)
		end)
	end
end

-- The screen, drawn into the host's body from `order` on (1 when not given).
local function render(body: Instance, order: number?, bar: Bar?)
	stopLazy()
	lastBody = body
	local base = order or 1
	local w = selected and Wallpapers.get(selected)
	if w then
		detail(body, w, base, bar)
	else
		list(body, base)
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

-- Is the Wallpapers screen on view? Its host says (ctx.isShowing: Phone Studio's Wallpapers tab).
local function showing(): boolean
	return ctx.isShowing ~= nil and ctx.isShowing() == true
end

-- The screen itself, for its host (Shopping › Phone Studio).
WallpaperApp.render = render

-- Is one wallpaper shown large? (The host's Back then goes to the list, not out of Phone Studio.)
function WallpaperApp.isOnPage(): boolean
	return selected ~= nil and Wallpapers.get(selected) ~= nil
end

-- Back from one wallpaper to the list, at the same place. Returns false on the list. `quiet`: the
-- caller redraws (the phone's own Back button does, after Shopping's back).
function WallpaperApp.back(quiet: boolean?): boolean
	if not WallpaperApp.isOnPage() then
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
		-- back to the same place, once the list has its height
		task.defer(function()
			task.wait()
			body.CanvasPosition = was
		end)
	end
	return true
end

-- Opening Phone Studio's Wallpapers starts on the list, unfiltered.
function WallpaperApp.reset()
	selected = nil
	filter = nil
	listScroll = nil
end

-- Shows one wallpaper large (when the screen is on view).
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
