--!strict
-- The phone's home screen (P12.2 step 2; approved by Julie 2026-12-18 and 2026-12-20): the clock, the
-- Wallet card, the app grid and the dock, with the picture icons.
--   * The four core apps (Config/Apps `dock`) are in the dock and only there; the grid holds the
--     rest, so no app shows twice. The bigger sideways phone has no dock: its grid holds every app
--     and its rail the clock and the Wallet card.
--   * A locked app shows its own icon, dimmed, with a lock and the level that opens it.
--   * A number counts things waiting; a dot marks something new (Phone/Badges).
--
-- Drawn with the kit, so Lune can build and check it off Studio. PhoneController decides what each
-- app shows and what a tap does; nothing here knows the player.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Badges = if script then require(script.Parent.Badges) else (require :: any)("./Badges")
local Glyphs = if script then require(script.Parent.Glyphs) else (require :: any)("./Glyphs")

local HomeScreen = {}

export type AppModel = {
	id: string,
	name: string,
	emoji: string, -- the built-in icon, for an app with no picture
	color: { number },
	image: string?, -- its picture in the icon pack in use
	level: number, -- the level that opens it
	unlocked: boolean,
	dock: boolean,
	waiting: number, -- things waiting: a number
	new: number, -- something newly unlocked: a dot
}

export type Shape = {
	expanded: boolean, -- the bigger sideways phone
	compact: boolean, -- a short phone: no big clock
	width: number, -- the screen inside the bezel, in design px
	height: number,
}

-- Sizes in design px, from the approved drawings.
HomeScreen.ICON = 54
HomeScreen.RAIL = 118 -- the bigger sideways phone's left side
HomeScreen.INSET = 10 -- what's on that side, in from its edges
local SIDE = 16
local DOCK = { height = 74, foot = 20, side = 12 }
local WIDGET = { height = 84, short = 56 }
local CELL = { width = 60, widest = 88, height = 92 } -- the icon, the name and "Lv N"
local ACROSS = 6 -- apps in a row on the bigger sideways phone (fewer only where six don't fit)
local TIGHT = 226 -- the bigger phone's screen is this short: no date, so its buttons keep their room
local LOCK = 22
local DIM = 0.5

-- The grid's apps and the dock's, each in order. `everything`: no dock, so the grid holds them all.
function HomeScreen.split(apps: { AppModel }, everything: boolean): ({ AppModel }, { AppModel })
	local grid, dock = {}, {}
	for _, app in apps do
		if app.dock and not everything then
			table.insert(dock, app)
		else
			table.insert(grid, app)
		end
	end
	return grid, dock
end

-- The bigger sideways phone's grid: how many apps across, and how wide each is.
function HomeScreen.across(width: number): (number, number)
	local room = math.floor(width) - HomeScreen.RAIL - 8
	local across = math.clamp(room // CELL.width, 4, ACROSS)
	return across, math.min(CELL.widest, room // across)
end

local function badge(kit: any, icon: any, app: AppModel)
	local E = kit.env
	local kind, label = Badges.look(app.waiting, app.new)
	if kind == "None" then
		return
	end
	local dot = kind == "Dot"
	local size = if dot then 12 else 20
	local root = kit.make("Frame", {
		Name = "Badge",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		Position = E.UDim2.new(1, -4, 0, 4),
		Size = E.UDim2.fromOffset(size, size),
		AutomaticSize = if dot then E.Enum.AutomaticSize.None else E.Enum.AutomaticSize.X,
		BackgroundColor3 = kit.color(Tokens.COLORS.Danger),
		ZIndex = 4,
		Parent = icon,
	}, { kit.corner(nil) })
	kit.make("UIStroke", {
		Color = kit.color(Tokens.COLORS.Shell),
		Transparency = 0.4,
		Thickness = 2,
		Parent = root,
	})
	if not dot then
		kit.text("Min", {
			Name = "Count",
			Size = E.UDim2.fromOffset(size, size),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextWrapped = false,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextYAlignment = E.Enum.TextYAlignment.Center,
			TextColor3 = kit.color(Tokens.COLORS.White),
			Text = label,
			ZIndex = 5,
			Parent = root,
		})
	end
end

-- One app's icon: its picture (or the built-in emoji on its colour), dimmed with a lock while it's
-- locked. `track` is given each picture, so its tile can show until the picture has loaded.
function HomeScreen.icon(kit: any, parent: any, app: AppModel, size: number, track: ((any) -> ())?): any
	local E = kit.env
	local radius = math.floor(size * 0.27)
	local root = kit.make("Frame", {
		Name = "Icon",
		Size = E.UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	if app.image then
		local picture = kit.make("ImageLabel", {
			Name = "Picture",
			Size = E.UDim2.fromScale(1, 1),
			BackgroundColor3 = kit.color(app.color),
			BackgroundTransparency = 1,
			Image = app.image,
			ScaleType = E.Enum.ScaleType.Crop, -- fills the icon (no see-through bars)
			Parent = root,
		}, { kit.corner(radius) })
		if not app.unlocked then
			picture.ImageTransparency = DIM
			picture.ImageColor3 = kit.color(Tokens.COLORS.LockedIcon)
		elseif track then
			track(picture)
		end
	else
		kit.make("Frame", {
			Name = "Tile",
			Size = E.UDim2.fromScale(1, 1),
			BackgroundColor3 = kit.color(app.color),
			BackgroundTransparency = if app.unlocked then 0 else 0.7,
			Parent = root,
		}, { kit.corner(radius) })
		kit.text("Title", {
			Name = "Emoji",
			Size = E.UDim2.fromScale(1, 1),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextYAlignment = E.Enum.TextYAlignment.Center,
			TextSize = math.floor(size * 0.48),
			TextTransparency = if app.unlocked then 0 else 0.6,
			Text = app.emoji,
			Parent = root,
		})
	end
	if not app.unlocked then
		local lock = kit.make("Frame", {
			Name = "Lock",
			AnchorPoint = E.Vector2.new(0.5, 0.5),
			Position = E.UDim2.new(1, -6, 1, -6),
			Size = E.UDim2.fromOffset(LOCK, LOCK),
			BackgroundColor3 = kit.color(Tokens.COLORS.ShellRaised),
			ZIndex = 3,
			Parent = root,
		}, { kit.corner(nil) })
		kit.make("UIStroke", {
			Color = kit.color(Tokens.COLORS.White),
			Transparency = 0.75,
			Thickness = 2,
			Parent = lock,
		})
		local glyph = Glyphs.draw(kit, lock, "Padlock", 12, Tokens.COLORS.White)
		glyph.AnchorPoint = E.Vector2.new(0.5, 0.5)
		glyph.Position = E.UDim2.fromScale(0.5, 0.5)
		glyph.ZIndex = 4
	else
		badge(kit, root, app)
	end
	return root
end

-- The home screen, built once; `place` lays it out for the phone's shape and `draw` fills in the
-- apps. on: open(id), track(picture).
function HomeScreen.new(kit: any, parent: any, on: { open: (string) -> (), track: ((any) -> ())? }): any
	local E = kit.env
	local WHITE = kit.color(Tokens.COLORS.White)
	local screen: any = {}

	-- The bigger sideways phone's left side, behind the clock and the Wallet card.
	local rail = kit.make("Frame", {
		Name = "HomeRail",
		Size = E.UDim2.new(0, HomeScreen.RAIL, 1, 0),
		BackgroundColor3 = kit.color(Tokens.COLORS.Shell),
		BackgroundTransparency = 0.45,
		Visible = false,
		Parent = parent,
	})
	local clock = kit.text("Clock", {
		Name = "Clock",
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextWrapped = false,
		TextColor3 = WHITE,
		Text = "",
		Parent = parent,
	})
	local date = kit.text("Min", {
		Name = "Date",
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextColor3 = WHITE,
		TextTransparency = 0.12,
		Text = "",
		Parent = parent,
	})

	-- The Wallet card: cash, level and stars. It opens the Wallet.
	local widget = kit.make("TextButton", {
		Name = "BankWidget",
		BackgroundColor3 = kit.color(Tokens.COLORS.ShellRaised),
		BackgroundTransparency = 0.12,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	}, { kit.corner(Tokens.CORNER.Card) })
	local glyph = Glyphs.draw(kit, widget, "Wallet", 14, Tokens.COLORS.InkOnDarkMuted)
	local label = kit.text("Min", {
		Name = "Label",
		Size = E.UDim2.fromOffset(80, 16),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextColor3 = kit.color(Tokens.COLORS.InkOnDarkMuted),
		Text = "WALLET",
		Parent = widget,
	})
	local cash = kit.text("Cash", {
		Name = "Cash",
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextScaled = true, -- (a big balance shrinks to fit its line)
		TextColor3 = WHITE,
		Text = "$0",
		Parent = widget,
	})
	local cashSize = kit.make("UITextSizeConstraint", {
		MinTextSize = Tokens.TEXT.Min.size,
		MaxTextSize = Tokens.TEXT.Cash.size,
		Parent = cash,
	})
	local info = kit.text("Min", {
		Name = "Info",
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextWrapped = false,
		TextColor3 = WHITE,
		TextTransparency = 0.18,
		Text = "",
		Parent = widget,
	})
	local chevron = kit.text("Display", {
		Name = "Chevron",
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.new(1, -14, 0.5, 0),
		Size = E.UDim2.fromOffset(12, 28),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextColor3 = kit.color(Tokens.COLORS.InkOnDarkMuted),
		Text = "›",
		Parent = widget,
	})
	E.connect(widget, "Activated", function()
		on.open("Bank")
	end)

	local gridLayout = kit.make("UIGridLayout", {
		CellSize = E.UDim2.fromOffset(CELL.width, CELL.height),
		CellPadding = E.UDim2.fromOffset(0, 4),
		HorizontalAlignment = E.Enum.HorizontalAlignment.Center,
		SortOrder = E.Enum.SortOrder.LayoutOrder,
		FillDirectionMaxCells = 4,
	})
	local grid = kit.make("ScrollingFrame", {
		Name = "Apps",
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = WHITE,
		CanvasSize = E.UDim2.new(),
		AutomaticCanvasSize = E.Enum.AutomaticSize.Y,
		ScrollingDirection = E.Enum.ScrollingDirection.Y,
		Parent = parent,
	}, { kit.padding(8, 0, 0, 0), gridLayout })

	local dock = kit.make("Frame", {
		Name = "Dock",
		AnchorPoint = E.Vector2.new(0.5, 1),
		Position = E.UDim2.new(0.5, 0, 1, -DOCK.foot),
		Size = E.UDim2.new(1, -DOCK.side * 2, 0, DOCK.height),
		BackgroundColor3 = kit.color(Tokens.COLORS.Shell),
		BackgroundTransparency = 0.38,
		Parent = parent,
	}, {
		kit.corner(Tokens.CORNER.Dock),
		kit.make("UIListLayout", {
			FillDirection = E.Enum.FillDirection.Horizontal,
			HorizontalAlignment = E.Enum.HorizontalAlignment.Center,
			VerticalAlignment = E.Enum.VerticalAlignment.Center,
			Padding = E.UDim.new(0, 8),
			SortOrder = E.Enum.SortOrder.LayoutOrder,
		}),
	})
	kit.make("UIStroke", { Color = WHITE, Transparency = 0.92, Thickness = 1, Parent = dock })

	local shape: Shape = { expanded = false, compact = false, width = 276, height = 596 }
	local shown: { AppModel } = {}
	local line = { long = "", short = "" }
	local balance = { whole = "$0", short = "$0" }

	screen.grid, screen.dock, screen.widget, screen.clock, screen.date = grid, dock, widget, clock, date

	function screen.draw(apps: { AppModel })
		shown = apps
		for _, holder in { grid, dock } do
			for _, child in holder:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
		end
		local inGrid, inDock = HomeScreen.split(apps, shape.expanded)
		for i, app in inGrid do
			-- the whole tile is the button, so the name is easy to tap too
			local tile = kit.make("TextButton", {
				Name = app.id,
				LayoutOrder = i,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				Parent = grid,
			})
			E.connect(tile, "Activated", function()
				on.open(app.id)
			end)
			local icon = HomeScreen.icon(kit, tile, app, HomeScreen.ICON, on.track)
			icon.AnchorPoint = E.Vector2.new(0.5, 0)
			icon.Position = E.UDim2.fromScale(0.5, 0)
			local name = kit.text("Min", {
				Name = "Label",
				Position = E.UDim2.fromOffset(-6, HomeScreen.ICON + 4),
				Size = E.UDim2.new(1, 12, 0, 16),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextWrapped = false,
				TextXAlignment = E.Enum.TextXAlignment.Center,
				TextColor3 = WHITE,
				TextTransparency = if app.unlocked then 0 else 0.3,
				Text = app.name,
				Parent = tile,
			})
			-- (readable on any wallpaper)
			kit.make("UIStroke", {
				Color = kit.color(Tokens.COLORS.Shell),
				Transparency = 0.6,
				Thickness = 1,
				Parent = name,
			})
			if not app.unlocked then
				kit.text("Min", {
					Name = "Level",
					Position = E.UDim2.fromOffset(-6, HomeScreen.ICON + 19),
					Size = E.UDim2.new(1, 12, 0, 16),
					AutomaticSize = E.Enum.AutomaticSize.None,
					TextWrapped = false,
					TextXAlignment = E.Enum.TextXAlignment.Center,
					TextColor3 = kit.color(Tokens.COLORS.Gold),
					Text = `Lv {app.level}`,
					Parent = tile,
				})
			end
		end
		for i, app in inDock do
			local button = kit.make("TextButton", {
				Name = app.id,
				LayoutOrder = i,
				Size = E.UDim2.fromOffset(HomeScreen.ICON, HomeScreen.ICON),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				Parent = dock,
			})
			E.connect(button, "Activated", function()
				on.open(app.id)
			end)
			HomeScreen.icon(kit, button, app, HomeScreen.ICON, on.track)
		end
	end

	-- The icon a locked app shakes when it's tapped.
	function screen.iconOf(id: string): any
		local tile = grid:FindFirstChild(id) or dock:FindFirstChild(id)
		return tile and tile:FindFirstChild("Icon")
	end

	function screen.place(to: Shape)
		local before = shape
		shape = to
		local wide = to.expanded
		rail.Visible = wide
		clock.Visible = wide or not to.compact
		local tight = wide and to.height < TIGHT
		date.Visible = clock.Visible and not tight
		date.Text = if wide then line.short else line.long
		cash.Text = if wide then balance.short else balance.whole
		chevron.Visible = not wide
		info.Visible = not wide
		dock.Visible = not wide
		local middle = E.Enum.TextXAlignment.Center
		local left = E.Enum.TextXAlignment.Left
		clock.TextXAlignment = if wide then left else middle
		date.TextXAlignment = clock.TextXAlignment
		if wide then
			clock.Position = E.UDim2.fromOffset(14, 10)
			clock.Size = E.UDim2.fromOffset(HomeScreen.RAIL - 20, 30)
			clock.TextSize = Tokens.TEXT.Display.size
			date.Position = E.UDim2.fromOffset(14, 40)
			date.Size = E.UDim2.fromOffset(HomeScreen.RAIL - 20, 32)
			date.TextYAlignment = E.Enum.TextYAlignment.Top
			widget.Position = E.UDim2.fromOffset(HomeScreen.INSET, if tight then 44 else 76)
			widget.Size = E.UDim2.fromOffset(HomeScreen.RAIL - HomeScreen.INSET * 2, WIDGET.short)
			glyph.Position = E.UDim2.fromOffset(10, 9)
			label.Position = E.UDim2.fromOffset(28, 8)
			cash.Position = E.UDim2.fromOffset(10, 26)
			cash.Size = E.UDim2.new(1, -16, 0, 24)
			cashSize.MaxTextSize = Tokens.TEXT.Heading.size
			grid.Position = E.UDim2.fromOffset(HomeScreen.RAIL + 4, 34)
			grid.Size = E.UDim2.new(1, -(HomeScreen.RAIL + 8), 1, -40)
			local across, cell = HomeScreen.across(to.width)
			gridLayout.FillDirectionMaxCells = across
			gridLayout.CellSize = E.UDim2.fromOffset(cell, CELL.height - 8)
		else
			clock.Position = E.UDim2.fromOffset(0, 46)
			clock.Size = E.UDim2.new(1, 0, 0, 48)
			clock.TextSize = Tokens.TEXT.Clock.size
			date.Position = E.UDim2.fromOffset(0, 94)
			date.Size = E.UDim2.new(1, 0, 0, 18)
			local top = if to.compact then 48 else 122
			widget.Position = E.UDim2.fromOffset(SIDE, top)
			widget.Size = E.UDim2.new(1, -SIDE * 2, 0, WIDGET.height)
			glyph.Position = E.UDim2.fromOffset(14, 11)
			label.Position = E.UDim2.fromOffset(33, 10)
			cash.Position = E.UDim2.fromOffset(14, 27)
			cash.Size = E.UDim2.new(1, -44, 0, 32)
			cashSize.MaxTextSize = Tokens.TEXT.Cash.size
			info.Position = E.UDim2.fromOffset(14, 60)
			info.Size = E.UDim2.new(1, -44, 0, 16)
			-- the grid fills what's left above the dock, and scrolls if a later level needs more rows
			local from = top + WIDGET.height + 6
			grid.Position = E.UDim2.fromOffset(8, from)
			grid.Size = E.UDim2.new(1, -16, 0, math.max(0, to.height - DOCK.foot - DOCK.height - 6 - from))
			gridLayout.FillDirectionMaxCells = 4
			gridLayout.CellSize = E.UDim2.fromOffset(math.min(66, (to.width - 24) // 4), CELL.height)
		end
		if before.expanded ~= wide and #shown > 0 then
			screen.draw(shown) -- the dock's apps move into the grid, or back
		end
	end

	-- `long`: the whole line ("Friday · Maplewood · 72°"); `short`: what fits beside the bigger
	-- phone's apps ("Friday · Maplewood").
	function screen.setClock(time: string, long: string, short: string)
		clock.Text = time
		line.long, line.short = long, short
		date.Text = if shape.expanded then short else long
	end

	-- `short`: a big balance as "$1.2M", for the bigger phone's narrow card.
	function screen.setWallet(whole: string, under: string, short: string?)
		balance.whole, balance.short = whole, short or whole
		cash.Text = if shape.expanded then balance.short else whole
		info.Text = under
	end

	return screen
end

return HomeScreen
