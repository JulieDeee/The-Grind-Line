-- The phone's Home app (Milestone 7.2; docs/gameplay/MILESTONE_7_PLAN.md), from level 2.
--
-- Three tabs:
--   * My home: where you live (your studio), a floor plan with a number on each furniture spot, and
--     the spots in a list with the same numbers. Tap one to see every piece for it.
--   * Decorations: the wall and desk places, the same way.
--   * Properties: your homes. The studio now; later homes are listed here when they exist.
--
-- A place's page lists the original piece (or "Empty") and every piece from the three collections,
-- each clearly marked: In your home, Owned, a price (available), Locked (its level) or Coming soon.
-- Owned pieces swap freely; any piece can be previewed in your home first; buying opens the usual
-- Shopping purchase (server-checked, paid from cash, in the Bank) and the piece goes in its place.
--
-- Nothing is decided here: HomeAction goes to the server (HomeService), which checks everything;
-- the layout comes back as HomeUpdate (HomeController draws it in your home).
--
-- (Levels 11–30, L6; docs/gameplay/PHONE_LEVEL_11_30_DATA.md) Residential Development's fields
-- (D4) show on each home's card: its type and its district. Properties lists the player's own
-- homes (the first home and the one they live in), never every home in Config/Lifestyle, and a
-- home with an approved level shows as a locked card with no price (Util/HomeView). Buying and
-- moving are Residential's feature, with its own approval; "More homes" keeps its words till then.
--
-- (Home buying, 2026-12-27; docs/gameplay/HOME_BUYING_PAGES.md) Once homes are for sale
-- (Levels.HOMES_FOR_SALE), HomesApp draws this app instead, with the tabs Rooms, Decorations and My
-- Homes. With the switch off, nothing below is different.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local HomeView = require(ReplicatedStorage.Shared.Util.HomeView)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local HomeController = require(script.Parent.HomeController)
local HomesApp = require(script.Parent.HomesApp)
local NavigationController = require(script.Parent.NavigationController)
local ShopApps = require(script.Parent.ShopApps)

local player = Players.LocalPlayer
local C = Theme.Colors

-- Warm brown: the Home app's own accent.
local BROWN = Color3.fromRGB(146, 64, 14)
local BROWN_DARK = Color3.fromRGB(120, 53, 15)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local LINE = Color3.fromRGB(226, 232, 240)
local FLOOR = Color3.fromRGB(237, 224, 205)
local KEPT = Color3.fromRGB(203, 213, 225)
local AMBER_BG = Color3.fromRGB(255, 237, 213)
local AMBER_INK = Color3.fromRGB(194, 65, 12)
local PAGE = Color3.fromRGB(241, 245, 249) -- a name beside the floor plan
local TOUCH = 44

type Tab = "MyHome" | "Decorations" | "Properties"
local TABS: { { id: Tab, name: string } } = {
	{ id = "MyHome", name = "My home" },
	{ id = "Decorations", name = "Decorations" },
	{ id = "Properties", name = "Properties" },
}

local HomeApp = {}

local ctx: { [string]: any } = {}
local state = {
	tab = "MyHome" :: Tab,
	place = nil :: string?, -- a spot or decoration place's page
	busy = false, -- a HomeAction is on its way
	confirmRestore = 0, -- os.clock() of the first "Restore" tap
}

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

local function padding(px: number, py: number?)
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, py or px),
		PaddingBottom = UDim.new(0, py or px),
	})
end

local function list(gap: number, horizontal: boolean?)
	return make("UIListLayout", {
		Padding = UDim.new(0, gap),
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
end

local function line(parent: Instance, order: number, label: string, props: { [string]: any }?)
	local t = text({
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = label,
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
	for k, v in props or {} do
		(t :: any)[k] = v
	end
	return t
end

local function whiteCard(parent: Instance, order: number, gap: number?): Frame
	return make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = parent,
	}, { corner(14), padding(12, 12), list(gap or 6) })
end

type Style = "primary" | "outline" | "disabled"
local function button(parent: Instance, order: number, label: string, style: Style, onPress: (() -> ())?)
	local b = make("TextButton", {
		Name = label,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = if style == "primary" then BROWN elseif style == "outline" then C.White else LINE,
		AutoButtonColor = style ~= "disabled",
		Text = label,
		TextColor3 = if style == "primary"
			then C.White
			elseif style == "outline" then BROWN_DARK
			else INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 15,
		Parent = parent,
	}, { corner(12) })
	if style == "outline" then
		make("UIStroke", {
			Color = BROWN,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = b,
		})
	end
	if style ~= "disabled" and onPress then
		b.Activated:Connect(onPress)
	end
	return b
end

-- Two buttons side by side.
local function pair(parent: Instance, order: number): Frame
	return make("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundTransparency = 1,
		Parent = parent,
	}, { list(8, true) })
end

local function half(b: GuiObject)
	b.Size = UDim2.new(0.5, -4, 1, 0)
	return b
end

type Status = "Placed" | "Owned" | "Available" | "Funds" | "Locked" | "ComingSoon"
local PILL: { [Status]: { bg: Color3, ink: Color3 } } = {
	Placed = { bg = BROWN, ink = C.White },
	Owned = { bg = C.Navy, ink = C.White },
	Available = { bg = C.EmeraldLight, ink = C.EmeraldDark },
	Funds = { bg = AMBER_BG, ink = AMBER_INK },
	Locked = { bg = LINE, ink = INK_MUTED },
	ComingSoon = { bg = LINE, ink = INK_MUTED },
}

local function pill(parent: Instance, order: number, label: string, status: Status)
	local look = PILL[status]
	return make("TextLabel", {
		LayoutOrder = order,
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = look.bg,
		Text = label,
		TextColor3 = look.ink,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
		Parent = parent,
	}, { corner(12), padding(10, 0) })
end

----------------------------------------------------------------------------------------------------
-- What the player has
----------------------------------------------------------------------------------------------------

local function cash(): number
	return player:GetAttribute("Cash") or 0
end

local function fullName(item: any): string
	return HomeView.pieceName(item)
end

local function home(): any
	local snap = HomeController.snapshot()
	return Lifestyle.home(snap and snap.current) or Lifestyle.home(Lifestyle.FIRST_HOME)
end

-- What stands in a place now (an item id), or nil for the original / empty.
local function standing(placeId: string): string?
	local snap = HomeController.snapshot()
	if not snap then
		return nil
	end
	return snap.spots[placeId] or snap.decor[placeId]
end

local function findPlace(h: any, placeId: string): (any, boolean)
	for _, s in h.spots do
		if s.id == placeId then
			return s, true
		end
	end
	for _, d in h.decor do
		if d.id == placeId then
			return d, false
		end
	end
	return nil, false
end

local function piecesFor(place: any, isSpot: boolean): { any }
	return HomeView.pieces(Lifestyle.ITEMS, Lifestyle.COLLECTIONS, place, isSpot)
end

local function statusOf(item: any, placeId: string): (Status, string)
	if standing(placeId) == item.id then
		return "Placed", "✓ In your home"
	end
	if not item.listed or not Items.get(item.id) then
		return "ComingSoon", "Coming soon"
	end
	if ShopApps.ownsItem(item.id) then
		return "Owned", "Owned"
	end
	local need = item.requires.level or 1
	if ctx.level() < need then
		return "Locked", `🔒 Level {need}`
	end
	if cash() < item.price then
		return "Funds", `{Format.cash(item.price)} · need {Format.cash(item.price - cash())} more`
	end
	return "Available", Format.cash(item.price)
end

----------------------------------------------------------------------------------------------------
-- Talking to the server
----------------------------------------------------------------------------------------------------

local function act(action: string, a: string?, b: string?, done: string?)
	if state.busy then
		return
	end
	state.busy = true
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("HomeAction"):InvokeServer(action, a, b)
		end)
		state.busy = false
		if ok and type(result) == "table" and result.ok then
			if done then
				ctx.showToast(done)
			end
		else
			local why = ok and type(result) == "table" and result.message
			ctx.showToast(if type(why) == "string" then why else "Couldn't do that, try again")
		end
		if ctx.appId() == "Home" then
			ctx.renderApp()
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- Screens
----------------------------------------------------------------------------------------------------

local function tabs(body: Instance)
	local bar = make("Frame", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = LINE,
		Parent = body,
	}, { corner(12), padding(3, 3), list(3, true) })
	for i, t in TABS do
		local on = state.tab == t.id
		local b = make("TextButton", {
			LayoutOrder = i,
			Size = UDim2.new(1 / #TABS, -2, 1, 0),
			BackgroundColor3 = if on then C.White else LINE,
			AutoButtonColor = not on,
			Text = t.name,
			TextColor3 = if on then BROWN_DARK else INK_MUTED,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = bar,
		}, { corner(10) })
		b.Activated:Connect(function()
			if state.tab ~= t.id then
				state.tab = t.id
				state.place = nil
				ctx.renderApp()
				ctx.scrollTop()
			end
		end)
	end
end

-- The residence card: where you live, and the way there.
local function residence(body: Instance, order: number)
	local h = home()
	local f = whiteCard(body, order, 4)
	line(f, 1, `🏠  {h.name}`, { Font = Theme.Fonts.Heavy, TextSize = 18 })
	line(f, 2, `{h.address}  ·  Current residence`, { TextColor3 = BROWN_DARK, Font = Theme.Fonts.Bold })
	if HomeView.shared(h) then
		line(
			f,
			3,
			"A shared building: your furniture shows on your screen, and others see their own.",
			{ TextColor3 = INK_MUTED, TextSize = 12 }
		)
	end
	local name = "Your home"
	if HomeController.isHome() then
		line(f, 4, "✓ You're home", { TextColor3 = C.EmeraldDark, Font = Theme.Fonts.Bold })
	elseif NavigationController.directionsTo() == name then
		button(f, 4, "Stop directions", "outline", function()
			NavigationController.setDirections(nil)
			ctx.showToast("Directions off")
			ctx.renderApp()
		end)
	else
		button(f, 4, "📍  Directions home", "outline", function()
			local at = HomeController.homePosition()
			if at then
				NavigationController.setDirections(at, name, 8)
				ctx.showToast("Follow the gold trail home")
				task.delay(0.6, ctx.close)
			end
		end)
	end
end

-- The phone is drawn at a design size and zoomed to the screen (a UIScale), so a measured size has
-- this zoom in it (as in WallpaperApp).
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

-- A place's number, on the plan and on its row of the list: brown when something of yours is there.
local function number(
	class: string,
	parent: Instance,
	n: number,
	filled: boolean,
	size: number,
	props: { [string]: any }
)
	local p: { [string]: any } = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = if filled then BROWN else C.White,
		Text = tostring(n),
		TextColor3 = if filled then C.White else BROWN_DARK,
		Font = Theme.Fonts.Heavy,
		TextSize = 14,
		Parent = parent,
	}
	for k, v in props do
		p[k] = v
	end
	return make(class, p, {
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		make("UIStroke", {
			Color = if filled then C.White else BROWN,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})
end

-- A floor plan of the home: the pieces that are always there in grey, each spot (or decoration
-- place) as a box with its number (its row in the list below has the same one), brown when
-- something of yours is in it. Both open the place.
local function floorPlan(body: Instance, order: number, decorations: boolean)
	local h = home()
	local b = h.bounds
	local width, depth = b.maxX - b.minX, b.maxZ - b.minZ
	local card = whiteCard(body, order, 6)
	line(
		card,
		1,
		if decorations then "WHERE DECORATIONS GO" else "YOUR FLOOR PLAN",
		{ TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 }
	)
	local holder = make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 160),
		BackgroundTransparency = 1,
		Parent = card,
	})
	-- the long side across: left is the front wall (the door), top the side wall
	local plan = make("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = FLOOR,
		ClipsDescendants = true,
		Parent = holder,
	}, {
		corner(8),
	})
	-- the same names as the list below, where the plan alone would be taller than the screen
	local beside = make("Frame", {
		Name = "Names",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, HomeView.NAMES, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = holder,
	})
	-- as tall as the room is deep for its width (an aspect constraint can't size inside an
	-- automatically sized card)
	local boxes: { HomeView.Box } = {} -- each place's, in the list's order
	local numbers: { GuiObject } = {}
	local names: { { label: TextLabel, box: HomeView.Box } } = {} -- the home's own pieces' names
	local function fit()
		local across = holder.AbsoluteSize.X
		if across > 0 then
			local z = zoom(holder)
			local page = holder:FindFirstAncestorWhichIsA("ScrollingFrame")
			local shape = HomeView.planLayout(
				width,
				depth,
				across / z,
				if page then page.AbsoluteSize.Y / z else 0,
				#boxes
			)
			local w, tall = shape.wide, shape.tall
			if holder.Size.Y.Offset ~= shape.high then
				holder.Size = UDim2.new(1, 0, 0, shape.high)
			end
			plan.Size = UDim2.fromOffset(w, tall)
			beside.Visible = shape.beside
			beside.Size = UDim2.new(1, -w - 10, 1, 0)
			local function area(q: HomeView.Box): HomeView.Area
				return { x = q.u * w, y = q.v * tall, w = q.su * w, h = q.sv * tall }
			end
			-- what stands on the home's own pieces: each place, and its number
			local covers: { HomeView.Area } = {}
			for _, q in boxes do
				table.insert(covers, area(q))
			end
			for i, at in HomeView.planNumbers(boxes, w, tall) do
				numbers[i].Position = UDim2.fromOffset(at.x, at.y)
				numbers[i].Visible = true
				table.insert(covers, {
					x = at.x - HomeView.NUMBER / 2,
					y = at.y - HomeView.NUMBER / 2,
					w = HomeView.NUMBER,
					h = HomeView.NUMBER,
				})
			end
			for _, n in names do
				local at = HomeView.planLabel(area(n.box), utf8.len(n.label.Text) or 1, covers)
				n.label.Visible = at ~= nil
				if at then
					n.label.Position = UDim2.fromOffset(at.x, at.y)
					n.label.Size = UDim2.fromOffset(at.w, at.h)
				end
			end
		end
	end
	holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	task.defer(fit)
	local function box(x: number, z: number, w: number, d: number): (UDim2, UDim2)
		local at = HomeView.planBox(b, x, z, w, d)
		return UDim2.fromScale(at.u, at.v), UDim2.fromScale(at.su, at.sv)
	end
	local replaced: { [string]: boolean } = {} -- the home's own pieces a spot on this plan stands in for
	for _, s in if decorations then {} else h.spots do
		if s.replaces then
			replaced[s.replaces] = true
		end
	end
	for _, k in h.keep do
		local pos, size = box(k.x, k.z, k.w, k.d)
		make("Frame", {
			Position = pos,
			Size = size,
			BackgroundColor3 = KEPT,
			BorderSizePixel = 0,
			Parent = plan,
		})
		if not replaced[k.name] then
			local label = make("TextLabel", {
				BackgroundTransparency = 1,
				Text = k.name,
				TextColor3 = INK_MUTED,
				Font = Theme.Fonts.Medium,
				TextScaled = true,
				Visible = false, -- until the plan's size is known
				Parent = plan,
			}, { make("UITextSizeConstraint", { MaxTextSize = 12 }) })
			table.insert(names, { label = label, box = HomeView.planBox(b, k.x, k.z, k.w, k.d) })
		end
	end
	local door = h.clear[2]
	if door then
		local pos, size = box(door.x, door.z, door.w, 0.8)
		make("Frame", {
			Position = pos - UDim2.fromScale(size.X.Scale / 2, 0),
			Size = size,
			BackgroundColor3 = C.Gold,
			BorderSizePixel = 0,
			Parent = plan,
		})
	end
	local places = {}
	if decorations then
		for n, d in h.decor do
			table.insert(places, { n = n, place = d, x = d.x, z = d.z, w = 3.5, d = 6 })
		end
	else
		for n, s in h.spots do
			table.insert(places, { n = n, place = s, x = s.x, z = s.z, w = s.w, d = s.d })
		end
	end
	for _, p in places do
		boxes[p.n] = HomeView.planBox(b, p.x, p.z, p.w, p.d)
	end
	local function open(place: any)
		state.place = place.id
		ctx.renderApp()
		ctx.scrollTop()
	end
	local down = HomeView.planLayout(width, depth, 0, 0, #places).down
	local columns = math.ceil(#places / down)
	for _, p in places do
		local column, row = (p.n - 1) // down, (p.n - 1) % down
		local name = make("TextButton", {
			Position = UDim2.new(column / columns, column * 2, 0, row * (HomeView.NAME + 2)),
			Size = UDim2.new(1 / columns, if columns > 1 then -2 else 0, 0, HomeView.NAME),
			BackgroundColor3 = PAGE,
			AutoButtonColor = true,
			Text = "",
			Parent = beside,
		}, { corner(8) })
		number("TextLabel", name, p.n, standing(p.place.id) ~= nil, 19, {
			Position = UDim2.new(0, 12, 0.5, 0),
			TextSize = 12,
		})
		text({
			Position = UDim2.fromOffset(25, 0),
			Size = UDim2.new(1, -26, 1, 0),
			Text = p.place.name,
			TextColor3 = C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = name,
		})
		name.Activated:Connect(function()
			open(p.place)
		end)
	end
	-- the rug spot under the rest
	table.sort(places, function(p, q)
		return p.w * p.d > q.w * q.d
	end)
	for i, p in places do
		local pos, size = box(p.x, p.z, p.w, p.d)
		local filled = standing(p.place.id) ~= nil
		local t = make("TextButton", {
			ZIndex = 2 + i,
			Position = pos,
			Size = size,
			BackgroundColor3 = if filled then BROWN else C.White,
			BackgroundTransparency = if p.place.id == "Rug" then 0.6 else 0.1,
			Text = "",
			AutoButtonColor = true,
			Parent = plan,
		}, {
			corner(4),
			make("UIStroke", {
				Color = BROWN,
				Thickness = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
		})
		local num = number("TextButton", plan, p.n, filled, HomeView.NUMBER, {
			ZIndex = 3 + #places,
			Visible = false, -- until the plan's size is known
			AutoButtonColor = true,
		})
		numbers[p.n] = num
		for _, target in { t, num } do
			target.Activated:Connect(function()
				open(p.place)
			end)
		end
	end
	line(card, 3, HomeView.planKey(h), { TextColor3 = INK_MUTED, TextSize = 12 })
end

-- One row per place: its number on the floor plan, its name, what's in it, and how many pieces you
-- own for it. Tall enough for a finger on the smallest phone held sideways (44 of its points).
local function placeRow(parent: Instance, order: number, n: number, place: any, isSpot: boolean)
	local current = standing(place.id)
	local item = current and Lifestyle.get(current)
	local owned = 0
	for _, piece in piecesFor(place, isSpot) do
		if ShopApps.ownsItem(piece.id) then
			owned += 1
		end
	end
	local row = make("TextButton", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 67),
		AutomaticSize = Enum.AutomaticSize.Y, -- (7B) taller when the piece's name wraps
		BackgroundColor3 = C.White,
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}, { corner(12), padding(12, 13) })
	number("TextLabel", row, n, item ~= nil, 26, { Position = UDim2.new(0, 13, 0.5, 0) })
	text({
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -62, 0, 22),
		Text = place.name,
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	text({
		Position = UDim2.fromOffset(38, 22),
		Size = UDim2.new(1, -62, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = (if item then fullName(item) elseif isSpot then Lifestyle.starterName(place) else "Empty")
			.. (if owned > 0 then `  ·  {owned} owned` else ""),
		TextColor3 = if item then BROWN_DARK else INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	text({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(20, 30),
		Text = "›",
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 26,
		Parent = row,
	})
	row.Activated:Connect(function()
		state.place = place.id
		ctx.renderApp()
		ctx.scrollTop()
	end)
end

local function myHome(body: Instance)
	residence(body, 1)
	floorPlan(body, 2, false)
	local h = home()
	local furnished = 0
	for _, s in h.spots do
		if standing(s.id) then
			furnished += 1
		end
	end
	ctx.sectionTitle(body, 3, `Furniture  ·  {furnished} of {#h.spots} spots`)
	for i, s in h.spots do
		placeRow(body, 3 + i, i, s, true)
	end
	local f = whiteCard(body, 50, 6)
	line(f, 1, "Restore the original furniture", { Font = Theme.Fonts.Heavy })
	line(f, 2, HomeView.restoreText(h), { TextColor3 = INK_MUTED, TextSize = 12 })
	local armed = os.clock() - state.confirmRestore < 4
	button(f, 3, if armed then "Tap again to restore" else "Restore original", "outline", function()
		if os.clock() - state.confirmRestore < 4 then
			state.confirmRestore = 0
			act("Restore", nil, nil, "Original furniture restored")
		else
			state.confirmRestore = os.clock()
			ctx.renderApp()
		end
	end)
	line(
		body,
		51,
		"Furniture is for your home only: it never changes jobs, pay or XP, and it's yours for good with no upkeep.",
		{ TextColor3 = INK_MUTED, TextSize = 12 }
	)
end

local function decorations(body: Instance)
	line(
		body,
		1,
		"Prints for the walls and small pieces for the desk, from any collection.",
		{ TextColor3 = INK_MUTED }
	)
	floorPlan(body, 2, true)
	local h = home()
	ctx.sectionTitle(body, 3, "Decoration places")
	for i, d in h.decor do
		placeRow(body, 3 + i, i, d, false)
	end
end

local function properties(body: Instance)
	local snap = HomeController.snapshot()
	local currentId = snap and snap.current or Lifestyle.FIRST_HOME
	local order = 1
	-- (L6) the player's own homes only, each with its type (D4) and district
	local mine = HomeView.owned(Lifestyle.HOMES :: any, Lifestyle.FIRST_HOME, currentId)
	for _, h in mine do
		local current = currentId == h.id
		local f = whiteCard(body, order, 4)
		line(f, 1, `🏠  {h.name}`, { Font = Theme.Fonts.Heavy, TextSize = 17 })
		line(f, 2, `{h.address}  ·  {HomeView.districtName(h, Districts.HOME)}`, { TextColor3 = INK_MUTED })
		local row = make("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			Parent = f,
		}, { list(6, true) })
		if current then
			pill(row, 1, "Current residence", "Placed")
		end
		pill(row, 2, HomeView.typeName(h), "Locked")
		line(
			f,
			4,
			`{#(h :: any).spots} furniture spots  ·  {#(h :: any).decor} decoration places`,
			{ TextColor3 = INK_MUTED, TextSize = 12 }
		)
		order += 1
	end
	-- (L6) homes with an approved level the player doesn't have: locked, never a price or a Buy button
	local coming = HomeView.upcoming(Lifestyle.HOMES :: any, mine, ctx.level())
	if #coming > 0 then
		ctx.sectionTitle(body, 100, "Coming later")
		for i, u in coming do
			local f = whiteCard(body, 100 + i, 4)
			f.Name = `Coming{u.home.id}`
			line(f, 1, `🏠  {u.home.name}`, { Font = Theme.Fonts.Heavy, TextSize = 15 })
			line(
				f,
				2,
				`{HomeView.typeName(u.home)}  ·  {HomeView.districtName(u.home, Districts.HOME)}`,
				{ TextColor3 = INK_MUTED, TextSize = 12 }
			)
			local row = make("Frame", {
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundTransparency = 1,
				Parent = f,
			}, { list(6, true) })
			pill(row, 1, HomeView.upcomingText(u), if u.reached then "ComingSoon" else "Locked")
		end
	end
	local more = whiteCard(body, 1000, 4)
	line(more, 1, "More homes", { Font = Theme.Fonts.Heavy })
	line(
		more,
		2,
		"New places to live will be listed here in a future update. Everything you own moves with you.",
		{ TextColor3 = INK_MUTED, TextSize = 12 }
	)
end

-- One piece on a place's page.
local function pieceCard(parent: Instance, order: number, item: any, placeId: string)
	local status, label = statusOf(item, placeId)
	local f = whiteCard(parent, order, 6)
	local elsewhere = if status == "Owned"
		then HomeView.elsewhere(home().decor, standing, item.id, placeId)
		else nil
	local listed = Items.get(item.id)
	if listed and item.model then
		ShopApps.picture(f, listed, UDim2.new(1, 0, 0, 120), { order = 1 })
	end
	line(f, 2, fullName(item), { Font = Theme.Fonts.Heavy, TextSize = 15 })
	local row = make("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		Parent = f,
	}, { list(6, true) })
	pill(row, 1, label, status)
	if status == "Placed" or status == "Owned" then
		text({
			LayoutOrder = 2,
			Size = UDim2.fromOffset(0, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = if status == "Placed"
				then "Owned"
				elseif elsewhere then `Now: {elsewhere}`
				else "In storage",
			TextColor3 = INK_MUTED,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			Parent = row,
		})
	end
	local previewing = HomeController.previewing() == item.id
	if status == "Placed" then
		button(f, 4, "Put away", "outline", function()
			act("Clear", placeId, nil, `{fullName(item)} put away`)
		end)
	elseif status == "Owned" then
		button(f, 4, if elsewhere then "Move here" else "Place here", "primary", function()
			act("Place", placeId, item.id, `{fullName(item)} is in your home`)
		end)
	elseif status == "ComingSoon" then
		line(f, 4, "This piece is being made. Check back after an update.", {
			TextColor3 = INK_MUTED,
			TextSize = 12,
		})
	else
		local two = pair(f, 4)
		if previewing then
			half(button(two, 1, "End preview", "outline", function()
				HomeController.endPreview()
				ctx.renderApp()
			end))
		else
			half(button(two, 1, "Preview", "outline", function()
				HomeController.preview(item.id, placeId)
				if HomeController.isHome() then
					ctx.showToast(`Previewing the {fullName(item)} for a minute`)
					task.delay(0.6, ctx.close)
				else
					ctx.showToast(HomeView.previewAway(home()))
					ctx.renderApp()
				end
			end))
		end
		if status == "Available" then
			half(button(two, 2, `Buy {Format.cash(item.price)}`, "primary", function()
				HomeController.endPreview()
				ctx.openShop("Furniture", item.id, true)
			end))
		elseif status == "Funds" then
			half(button(two, 2, `Need {Format.cash(item.price - cash())}`, "disabled"))
		else
			half(button(two, 2, `Level {item.requires.level or 1}`, "disabled"))
		end
	end
end

local function placePage(body: Instance, placeId: string)
	local h = home()
	local place, isSpot = findPlace(h, placeId)
	if not place then
		state.place = nil
		myHome(body)
		return
	end
	local current = standing(placeId)
	local head = whiteCard(body, 1, 4)
	line(head, 1, place.name, { Font = Theme.Fonts.Heavy, TextSize = 20 })
	line(
		head,
		2,
		if isSpot
			then `A furniture spot in {string.lower(h.name)}`
			else `A place for a {string.lower(place.kind)} decoration`,
		{ TextColor3 = INK_MUTED }
	)
	-- the original piece, or nothing
	local starter = whiteCard(body, 2, 6)
	local starterName = if isSpot then Lifestyle.starterName(place) else "Empty"
	line(starter, 1, starterName, { Font = Theme.Fonts.Heavy, TextSize = 15 })
	if current == nil then
		local row = make("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			Parent = starter,
		}, { list(6, true) })
		pill(row, 1, "✓ In your home", "Placed")
	else
		button(starter, 2, if place.replaces then "Use the original" else "Leave empty", "outline", function()
			act("Clear", placeId, nil, "Done")
		end)
	end
	ctx.sectionTitle(body, 3, "Pieces for this place")
	local pieces = piecesFor(place, isSpot)
	if not isSpot then
		pieces = HomeView.ownFirst(pieces, ShopApps.ownsItem) -- (a wall has a dozen to choose from)
	end
	for i, item in pieces do
		pieceCard(body, 3 + i, item, placeId)
	end
end

local function screen(body: Instance)
	if HomesApp.on() then
		HomesApp.draw(body)
		return
	end
	if not HomeController.snapshot() then
		ctx.card(body, 1, "Loading your home…", nil)
		return
	end
	if state.place then
		placePage(body, state.place)
		return
	end
	tabs(body)
	if state.tab == "MyHome" then
		myHome(body)
	elseif state.tab == "Decorations" then
		decorations(body)
	else
		properties(body)
	end
end

----------------------------------------------------------------------------------------------------
-- Connections to PhoneController
----------------------------------------------------------------------------------------------------

HomeApp.screens = {
	Home = screen,
}

-- The app was opened: start at My home, or at Decorations from a painting in Shopping.
function HomeApp.reset()
	if HomesApp.on() then
		HomesApp.reset()
		return
	end
	state.tab = if ShopApps.isArranging() then "Decorations" else "MyHome"
	state.place = nil
	state.confirmRestore = 0
end

-- The back button: true if it was handled here (a place's page → its tab).
function HomeApp.back(appId: string?): boolean
	if HomesApp.on() then
		return HomesApp.back()
	end
	if appId == "Home" and state.place then
		state.place = nil
		return true
	end
	return false
end

-- (Home buying) The phone left the app; it went up or down; and one of its pages from outside the phone.
function HomeApp.hide()
	HomesApp.hide()
end

function HomeApp.phoneMoved()
	HomesApp.phoneMoved()
end

function HomeApp.open(page: string, homeId: string?)
	HomesApp.open(page, homeId)
end

function HomeApp.init(context: { [string]: any })
	ctx = context
	HomesApp.init(context)
	HomeController.onChanged(function()
		if ctx.appId() == "Home" then
			ctx.renderApp()
		end
	end)
end

return HomeApp
