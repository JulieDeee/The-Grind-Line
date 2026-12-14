--!strict
-- The phone's Wallpapers app (2026-12-13; Config/Wallpapers). Three sections of pictures: Free,
-- Buy with cash and Robux. Tap one to see it large, then Use it, or Buy it (cash), or Buy it with
-- Robux (Roblox's own purchase prompt). Owned ones always show Use, never Buy.
--
-- Every change goes through the server (WallpaperAction); WallpaperService checks ownership and
-- prices and sends the result back (WallpaperUpdate). The home screen shows the wallpaper in use
-- (ctx.setWallpaper).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wallpapers = require(ReplicatedStorage.Shared.Config.Wallpapers)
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

local WallpaperApp = {}

local ctx: { [string]: any } = {}
local current = Wallpapers.DEFAULT
local owned: { [string]: boolean } = {}
local selected: string? = nil -- the wallpaper shown large, or nil for the list
local busy = false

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

-- A small pill over a picture's corner: "In use", "Owned" or the price.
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
		BackgroundColor3 = C.Navy2,
		Image = w.image,
		ScaleType = Enum.ScaleType.Crop,
		AutoButtonColor = true,
		Parent = parent,
	}, {
		corner(10),
	})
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

local function list(body: Instance)
	local now = Wallpapers.get(current)
	ctx.card(
		body,
		1,
		"Your phone's wallpaper",
		if now then `In use: {now.name}. Tap a picture to see it large.` else "Tap a picture to see it large."
	)
	local order = 2
	for _, section in Wallpapers.SECTIONS do
		ctx.sectionTitle(body, order, section.title)
		order += 1
		if section.kind == "Cash" then
			sectionNote(
				body,
				order,
				`{Wallpapers.priceText(Wallpapers.ofKind("Cash")[1])} each, from your Bank.`
			)
			order += 1
		elseif section.kind == "Robux" then
			sectionNote(body, order, `R$ {Wallpapers.ROBUX_PRICE} each, through Roblox. Buy once, keep it.`)
			order += 1
		end
		grid(body, order, Wallpapers.ofKind(section.kind))
		order += 1
	end
end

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
		ctx.renderApp()
		ctx.scrollTop()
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
	local picture = make("ImageLabel", {
		Name = "Picture",
		Size = UDim2.fromOffset(150, 267),
		BackgroundColor3 = C.Navy2,
		Image = w.image,
		ScaleType = Enum.ScaleType.Crop,
		Parent = frame,
	}, {
		corner(16),
		make("UIStroke", { Color = C.Navy, Thickness = 3 }),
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
		status = `R$ {w.price} through Roblox · buy once, keep it`
	else
		status = `{Wallpapers.priceText(w)} from your Bank · buy once, keep it`
	end
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = status,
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
		bigButton(body, 4, `Buy for R$ {w.price}`, C.Navy, ROBUX_GOLD, function()
			act("Buy", w)
		end)
	else
		bigButton(body, 4, `Buy for {Wallpapers.priceText(w)}`, C.Gold, INK, function()
			act("Buy", w)
		end)
	end
end

local function render(body: Instance)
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

WallpaperApp.screens = {
	Wallpapers = render,
}

-- Opening the app starts on the list.
function WallpaperApp.reset()
	selected = nil
end

-- Shows one wallpaper large (when the app is open).
function WallpaperApp.show(id: string)
	if Wallpapers.get(id) then
		selected = id
		if ctx.appId and ctx.appId() == "Wallpapers" then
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
		if setView(raw) and ctx.appId() == "Wallpapers" then
			ctx.renderApp()
		end
	end)
	task.spawn(function()
		local ok, raw = pcall(function()
			return Net.func("GetWallpapers"):InvokeServer()
		end)
		if ok and setView(raw) and ctx.appId() == "Wallpapers" then
			ctx.renderApp()
		end
	end)
end

return WallpaperApp
