--!strict
-- What's on the screen while a player walks through a home (Department 12; the home buying pages
-- Julie approved on 2026-12-27): the phone is away, and only these show.
--   * the viewing bar: the home, its price, Leave, See another and Buy;
--   * the look bar: a look's name and price, Change a room, and Keep this look with its price;
--   * the panel at the right: a room's walls and floor, or a place's furniture, one at a time.
-- Trying is free, and the price is on the button that pays.
--
-- They keep clear of the thumbstick and the jump button. The panel covers the jump button (nobody
-- jumps while choosing a wall) and leaves the stick free, so the player can walk round the room.
--
-- Built with the kit's `env`, so Lune draws and checks them off Studio.

local HomesView = if script then require(script.Parent.HomesView) else (require :: any)("./HomesView")

local HomeBars = {}

type RGB = { number }
export type Screen = { width: number, height: number, touch: boolean } -- the safe area, in screen px

local TALL = 46 -- a button's height
local STICK, JUMP = 112, 96 -- kept free at the left and right of a phone's bar
local STICK_BIG, JUMP_BIG = 190, 190 -- (a tablet's controls are bigger)
local NAVY, BUTTON = { 15, 27, 45 }, { 34, 57, 92 }
HomeBars.PANEL = 252 -- the panel's width
HomeBars.PANEL_MOST = 312 -- and its height, on a screen that has the room

-- Where a bar goes: between the controls on a touch screen, in the middle of a computer's.
function HomeBars.bar(screen: Screen): { left: number, right: number, bottom: number }
	if not screen.touch then
		local side = math.max(12, (screen.width - 660) / 2)
		return { left = side, right = side, bottom = 14 }
	end
	local big = math.min(screen.width, screen.height) >= 500
	return {
		left = if big then STICK_BIG else STICK,
		right = if big then JUMP_BIG else JUMP,
		bottom = 10,
	}
end

-- The panel's place: down the right side. On a computer it stays above the phone's top edge there.
function HomeBars.panel(screen: Screen): { width: number, height: number, bottom: number, right: number }
	local bottom = if screen.touch then 6 else 150
	return {
		width = HomeBars.PANEL,
		height = math.min(HomeBars.PANEL_MOST, screen.height - bottom - 2),
		bottom = bottom,
		right = if screen.touch then 6 else 16,
	}
end

local function dark(
	kit: any,
	parent: any,
	order: number,
	says: string,
	wide: number,
	main: boolean,
	onTap: () -> ()
)
	local E = kit.env
	local b = kit.button(parent, {
		name = says,
		text = says,
		variant = "Primary",
		accent = if main then HomesView.ACCENT else BUTTON,
		width = E.UDim.new(0, wide),
		order = order,
		onTap = onTap,
	})
	b.root.Size = E.UDim2.fromOffset(wide, TALL)
	return b.root
end

-- About how wide a button for these words is.
local function wideFor(says: string): number
	return math.max(TALL, math.ceil(#says * 7.9) + 24)
end

-- A bar at the foot of the screen, with a line over it if there's one to say.
-- m: { title, line, short?, tip?, face?, buttons = { { text, short?, main?, onTap } } }
function HomeBars.draw(kit: any, gui: any, screen: Screen, m: any): any
	local E = kit.env
	local at = HomeBars.bar(screen)
	local room = screen.width - at.left - at.right
	local root = kit.make("Frame", {
		Name = m.name or "HomeBar",
		AnchorPoint = E.Vector2.new(0, 1),
		Position = E.UDim2.new(0, at.left, 1, -at.bottom),
		Size = E.UDim2.fromOffset(room, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = gui,
	}, { kit.list(6, false, true) })
	if m.tip then
		local tip = kit.make("Frame", {
			Name = "Tip",
			Size = E.UDim2.fromOffset(0, 0),
			AutomaticSize = E.Enum.AutomaticSize.XY,
			BackgroundColor3 = kit.color(NAVY),
			BackgroundTransparency = 0.18,
			LayoutOrder = 1,
			Parent = root,
		}, {
			kit.corner(14),
			kit.padding(5, 12),
			kit.list(8, true),
			kit.make("UISizeConstraint", { MaxSize = E.Vector2.new(room, 200) }),
		})
		local face = 0
		if m.face then
			kit.avatar(
				tip,
				{ name = m.face.name, id = m.face.id, portrait = m.face.portrait, size = 26, order = 1 }
			)
			face = 34
		end
		kit.text("Body", {
			Name = "Says",
			Size = E.UDim2.fromOffset(0, 0),
			AutomaticSize = E.Enum.AutomaticSize.XY,
			TextColor3 = kit.color(kit.tokens.COLORS.White),
			Text = m.tip,
			LayoutOrder = 2,
			Parent = tip,
		})
		kit.make("UISizeConstraint", {
			MaxSize = E.Vector2.new(math.max(80, room - 24 - face), 200),
			Parent = tip.Says,
		})
	end
	-- the buttons' own words where they fit beside the name, their shorter ones where they don't
	local function across(short: boolean): number
		local w = 0
		for _, b in m.buttons do
			w += wideFor(if short and b.short then b.short else b.text) + 7
		end
		return w
	end
	local NAME = 92 -- the least the name gets
	local short = across(false) + NAME + 14 > room
	local bar = kit.make("Frame", {
		Name = "Bar",
		Size = E.UDim2.new(1, 0, 0, TALL + 14),
		BackgroundColor3 = kit.color(NAVY),
		BackgroundTransparency = 0.08,
		Active = true, -- (a tap beside a button doesn't turn the camera)
		LayoutOrder = 2,
		Parent = root,
	}, { kit.corner(16), kit.padding(7), kit.list(7, true) })
	local taken = across(short)
	local name = kit.make("Frame", {
		Name = "What",
		Size = E.UDim2.new(1, -taken, 1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = bar,
	}, { kit.list(0, false), kit.padding(0, 0, 0, 5) })
	name:FindFirstChildOfClass("UIListLayout").VerticalAlignment = E.Enum.VerticalAlignment.Center
	-- a name too long for what's left takes both lines
	local own = room - 14 - taken - 5
	local two = #m.title * 8.6 > own
	local line = if #m.line * 6.9 > own and m.short then m.short else m.line
	for i, says in if two then { m.title } else { m.title, line } do
		kit.text(if i == 1 then "Title" else "Body", {
			Name = if i == 1 then "Title" else "Line",
			Size = E.UDim2.new(1, 0, 0, if two then 36 elseif i == 1 then 18 else 16),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextWrapped = two,
			TextTruncate = E.Enum.TextTruncate.AtEnd,
			TextColor3 = kit.color(if i == 1 then kit.tokens.COLORS.White else kit.tokens.COLORS.Gold),
			Text = says,
			LayoutOrder = i,
			Parent = name,
		})
	end
	for i, b in m.buttons do
		local says = if short and b.short then b.short else b.text
		local wide = wideFor(says)
		local made
		if b.need then
			made =
				HomesView.button(kit, bar, 1 + i, TALL, { text = says, kind = "Need" }, E.UDim.new(0, wide))
		else
			made = dark(kit, bar, 1 + i, says, wide, b.main == true, b.onTap)
		end
		made.Name = b.name or b.text
	end
	return root
end

-- The panel. m: { title, line, tabs? = { items, on, onTap }, finishes? , about? (a line under them), across,
--   pieces?, buttons, onDone, onPick }
function HomeBars.drawPanel(kit: any, gui: any, screen: Screen, m: any): any
	local E = kit.env
	local at = HomeBars.panel(screen)
	local root = kit.make("Frame", {
		Name = "HomePanel",
		AnchorPoint = E.Vector2.new(1, 1),
		Position = E.UDim2.new(1, -at.right, 1, -at.bottom),
		Size = E.UDim2.fromOffset(at.width, at.height),
		BackgroundColor3 = kit.color(kit.surface.page),
		Active = true,
		Parent = gui,
	}, { kit.corner(16) })
	kit.text("Heading", {
		Name = "Title",
		Position = E.UDim2.fromOffset(12, 8),
		Size = E.UDim2.new(1, -90, 0, 22),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextTruncate = E.Enum.TextTruncate.AtEnd,
		TextWrapped = false,
		Text = m.title,
		Parent = root,
	})
	kit.text("Body", {
		Name = "Line",
		Position = E.UDim2.fromOffset(12, 30),
		Size = E.UDim2.new(1, -90, 0, 18),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextTruncate = E.Enum.TextTruncate.AtEnd,
		TextWrapped = false,
		TextColor3 = kit.color(kit.surface.inkMuted),
		Text = m.line,
		Parent = root,
	})
	local done = kit.button(root, {
		name = "Done",
		text = "Done",
		variant = "Secondary",
		width = E.UDim.new(0, 66),
		onTap = m.onDone,
	}).root
	done.AnchorPoint = E.Vector2.new(1, 0)
	done.Position = E.UDim2.new(1, -8, 0, 7)
	local top = 56
	if m.tabs then
		local holder = kit.make("Frame", {
			Name = "Tabs",
			Position = E.UDim2.fromOffset(10, top),
			Size = E.UDim2.new(1, -20, 0, 44),
			BackgroundTransparency = 1,
			Parent = root,
		})
		HomesView.segments(kit, holder, 1, 38, m.tabs.items, m.tabs.on, m.tabs.onTap)
		top += 50
	end
	-- the choices, which scroll where the screen is too low for them all
	local foot = TALL + 14
	local list = kit.make("ScrollingFrame", {
		Name = "Choices",
		Position = E.UDim2.fromOffset(10, top),
		Size = E.UDim2.new(1, -20, 1, -top - foot),
		BackgroundTransparency = 1,
		CanvasSize = E.UDim2.new(),
		AutomaticCanvasSize = E.Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollingDirection = E.Enum.ScrollingDirection.Y,
		Parent = root,
	}, { kit.list(6), kit.padding(3, 3) })
	if m.finishes then
		local paint = m.finishes[1] and m.finishes[1].kind == "Paint"
		HomesView.chips(kit, list, 1, m.finishes, if paint then 40 else 52, if paint then 4 else 3, m.onPick)
	end
	if m.about then
		kit.text("Body", {
			Name = "About",
			TextColor3 = kit.color(kit.surface.inkMuted),
			Text = m.about,
			LayoutOrder = 2,
			Parent = list,
		})
	end
	for i, p in m.pieces or {} do
		local row = kit.make("TextButton", {
			Name = `Piece{p.id}`,
			Size = E.UDim2.new(1, 0, 0, 58),
			BackgroundColor3 = kit.color(kit.surface.card),
			AutoButtonColor = true,
			Text = "",
			LayoutOrder = i,
			Parent = list,
		}, {
			kit.corner(11),
			kit.make("UIStroke", {
				ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
				Color = kit.color(if p.on then HomesView.ACCENT else kit.surface.divider),
				Thickness = if p.on then 2.5 else 1,
			}),
		})
		row:SetAttribute("Selected", p.on == true)
		if p.picture then
			local place = kit.make("Frame", {
				Name = "Picture",
				Position = E.UDim2.fromOffset(4, 4),
				Size = E.UDim2.fromOffset(64, 50),
				BackgroundTransparency = 1,
				Parent = row,
			})
			p.picture(place)
		end
		kit.text("Body", {
			Name = "Name",
			Position = E.UDim2.fromOffset(74, 8),
			Size = E.UDim2.new(1, -100, 0, 20),
			AutomaticSize = E.Enum.AutomaticSize.None,
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
			TextTruncate = E.Enum.TextTruncate.AtEnd,
			TextWrapped = false,
			Text = p.name,
			Parent = row,
		})
		kit.text("Body", {
			Name = "Price",
			Position = E.UDim2.fromOffset(74, 29),
			Size = E.UDim2.new(1, -100, 0, 18),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextColor3 = kit.color(if p.mine then kit.tokens.COLORS.MoneyInk else kit.surface.inkMuted),
			Text = p.line,
			TextTruncate = E.Enum.TextTruncate.AtEnd,
			TextWrapped = false,
			Parent = row,
		})
		if p.on then
			kit.text("Title", {
				Name = "On",
				AnchorPoint = E.Vector2.new(1, 0.5),
				Position = E.UDim2.new(1, -10, 0.5, 0),
				Size = E.UDim2.fromOffset(16, 20),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextColor3 = kit.color(HomesView.ACCENT),
				Text = "✓",
				Parent = row,
			})
		end
		E.connect(row, "Activated", function()
			m.onPick(p.id)
		end)
	end
	local place = kit.make("Frame", {
		Name = "Foot",
		AnchorPoint = E.Vector2.new(0, 1),
		Position = E.UDim2.new(0, 10, 1, -8),
		Size = E.UDim2.new(1, -20, 0, TALL),
		BackgroundTransparency = 1,
		Parent = root,
	})
	HomesView.buttons(kit, place, 1, TALL, m.buttons)
	return root
end

return HomeBars
