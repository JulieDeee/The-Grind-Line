--!strict
-- The phone kit's components (P12.2 section 4): the one header, tab bar, card, row, button, pill,
-- badge, tile, grid, sheet, banner and empty state every app draws with, built from Tokens. An app
-- never sets its own colours, text sizes or corners (tests/run checks the kit's files for it).
--
-- Every component takes its parent and a props table and returns what it built. Sizes are design
-- px: the phone's UIScale does the rest. Widths are Scale, heights automatic, so a component works
-- at any width the phone's layouts give it.
--
-- The Roblox classes come in through `env`, so Lune can build and check the components off Studio.
-- In the game, KitModule.new() takes them from the engine.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Format = if script
	then require((game :: any):GetService("ReplicatedStorage").Shared.Util.Format)
	else (require :: any)("../../shared/Util/Format")

type RGB = { number }
type ButtonState = "Normal" | "Pressed" | "Disabled" | "Busy"

export type Env = {
	Instance: any,
	Color3: any,
	UDim: any,
	UDim2: any,
	Vector2: any,
	Enum: any,
	ColorSequence: any,
	ColorSequenceKeypoint: any?, -- (a glow in three colours)
	NumberSequence: any?, -- (with its keypoint: a picture's shade)
	NumberSequenceKeypoint: any?,
	-- Connects `fn` to `event` on `inst` (in the game, inst[event]:Connect).
	connect: (inst: any, event: string, fn: (...any) -> ()) -> (),
	-- Eases `inst` to `props` over `seconds` (in the game, TweenService); nil sets them at once.
	tween: ((inst: any, seconds: number, props: { [string]: any }) -> ())?,
}

export type Options = {
	surface: ("Light" | "Dark")?, -- "Light" (every app) or "Dark" (Shopping, Phone Studio)
	accent: RGB?, -- the app's colour: its header icon, selected tab and primary buttons
}

export type Button = { root: any, setState: (state: ButtonState) -> (), setText: (text: string) -> () }

local KitModule = {}

-- The engine's classes, for the game.
function KitModule.gameEnv(): Env
	local TweenService = (game :: any):GetService("TweenService")
	local TweenInfoClass = TweenInfo :: any
	return {
		Instance = Instance,
		Color3 = Color3,
		UDim = UDim,
		UDim2 = UDim2,
		Vector2 = Vector2,
		Enum = Enum,
		ColorSequence = ColorSequence,
		ColorSequenceKeypoint = ColorSequenceKeypoint,
		NumberSequence = NumberSequence,
		NumberSequenceKeypoint = NumberSequenceKeypoint,
		connect = function(inst: any, event: string, fn: (...any) -> ())
			inst[event]:Connect(fn)
		end,
		tween = function(inst: any, seconds: number, props: { [string]: any })
			local info = TweenInfoClass.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(inst, info, props):Play()
		end,
	}
end

function KitModule.new(env: Env?, options: Options?): any
	local E: Env = env or KitModule.gameEnv()
	local opts: Options = options or {}
	local surface = Tokens.surface(opts.surface)
	local accent: RGB = opts.accent or Tokens.COLORS.Money
	local C = Tokens.COLORS
	local dark = opts.surface == "Dark"

	local kit: any = { tokens = Tokens, surface = surface, accent = accent, env = E }

	-- Another kit for a different page or app, sharing this one's env.
	function kit.variant(o: Options): any
		return KitModule.new(E, {
			surface = o.surface or opts.surface,
			accent = o.accent or opts.accent,
		})
	end

	------------------------------------------------------------------------------------------------
	-- Helpers
	------------------------------------------------------------------------------------------------

	function kit.color(c: RGB): any
		return E.Color3.fromRGB(c[1], c[2], c[3])
	end
	local color = kit.color

	-- GUI objects drop the engine's default 1 px border (it shows on anything without a UICorner).
	local BORDERLESS = {
		Frame = true,
		TextLabel = true,
		TextButton = true,
		ImageLabel = true,
		ImageButton = true,
		ScrollingFrame = true,
	}

	function kit.make(className: string, props: { [string]: any }?, children: { any }?): any
		local inst = E.Instance.new(className)
		if BORDERLESS[className] then
			inst.BorderSizePixel = 0
		end
		local p = props or {}
		for k, v in p do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
		for _, child in children or {} do
			child.Parent = inst
		end
		if p.Parent then
			inst.Parent = p.Parent
		end
		return inst
	end
	local make = kit.make

	function kit.corner(radius: number?): any
		-- nil: fully round (a pill)
		return make("UICorner", {
			CornerRadius = if radius then E.UDim.new(0, radius) else E.UDim.new(1, 0),
		})
	end
	local corner = kit.corner

	function kit.padding(top: number, right: number?, bottom: number?, left: number?): any
		local r = right or top
		return make("UIPadding", {
			PaddingTop = E.UDim.new(0, top),
			PaddingRight = E.UDim.new(0, r),
			PaddingBottom = E.UDim.new(0, bottom or top),
			PaddingLeft = E.UDim.new(0, left or r),
		})
	end
	local padding = kit.padding

	function kit.list(gap: number?, horizontal: boolean?, center: boolean?): any
		return make("UIListLayout", {
			SortOrder = E.Enum.SortOrder.LayoutOrder,
			FillDirection = if horizontal
				then E.Enum.FillDirection.Horizontal
				else E.Enum.FillDirection.Vertical,
			VerticalAlignment = if horizontal or center
				then E.Enum.VerticalAlignment.Center
				else E.Enum.VerticalAlignment.Top,
			HorizontalAlignment = if center
				then E.Enum.HorizontalAlignment.Center
				else E.Enum.HorizontalAlignment.Left,
			Padding = E.UDim.new(0, gap or Tokens.SPACE.S),
		})
	end
	local list = kit.list

	-- A text label in one of the kit's styles, full width and as tall as its text by default.
	function kit.text(style: string, props: { [string]: any }): any
		local s = Tokens.TEXT[style]
		local base: { [string]: any } = {
			BackgroundTransparency = 1,
			Font = E.Enum.Font[s.font],
			TextSize = s.size,
			TextColor3 = color(surface.ink),
			TextXAlignment = E.Enum.TextXAlignment.Left,
			TextWrapped = true,
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			Text = "",
		}
		for k, v in props do
			base[k] = v
		end
		return make("TextLabel", base)
	end
	local text = kit.text

	-- Taps, with the short press dip. Nothing is connected without `onTap`.
	local function tappable(button: any, onTap: (() -> ())?)
		if not onTap then
			button.Active = false
			return
		end
		local scale = make("UIScale", { Parent = button })
		E.connect(button, "Activated", function()
			onTap()
		end)
		E.connect(button, "MouseButton1Down", function()
			if E.tween then
				E.tween(scale, Tokens.MOTION.Press, { Scale = 0.97 })
			end
		end)
		E.connect(button, "MouseButton1Up", function()
			if E.tween then
				E.tween(scale, Tokens.MOTION.Press, { Scale = 1 })
			end
		end)
		E.connect(button, "MouseLeave", function()
			scale.Scale = 1
		end)
	end

	-- A picture: an image id ("rbxassetid://…") as an ImageLabel, anything else as text (an emoji).
	local function glyph(parent: any, icon: string, size: number, ink: RGB?): any
		if string.find(icon, "^rbxasset") or string.find(icon, "^rbxthumb") then
			return make("ImageLabel", {
				Name = "Icon",
				BackgroundTransparency = 1,
				Size = E.UDim2.fromOffset(size, size),
				Image = icon,
				ScaleType = E.Enum.ScaleType.Fit,
				Parent = parent,
			})
		end
		return text("Title", {
			Name = "Icon",
			Size = E.UDim2.fromOffset(size, size),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextSize = math.max(Tokens.TEXT.Min.size, math.floor(size * 0.6)),
			TextColor3 = color(ink or surface.ink),
			Text = icon,
			Parent = parent,
		})
	end
	kit.glyph = glyph

	------------------------------------------------------------------------------------------------
	-- Buttons, pills, badges
	------------------------------------------------------------------------------------------------

	-- props: text, variant ("Primary"), state ("Normal"), onTap, order, width (UDim; full width)
	function kit.button(parent: any, props: { [string]: any }): Button
		local variant: string = props.variant or "Primary"
		local label = props.text or ""
		local root = make("TextButton", {
			Name = props.name or "Button",
			AutoButtonColor = false,
			Size = E.UDim2.new(props.width or E.UDim.new(1, 0), E.UDim.new(0, Tokens.TOUCH)),
			Font = E.Enum.Font[Tokens.TEXT.Title.font],
			TextSize = Tokens.TEXT.Title.size,
			Text = label,
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { corner(Tokens.CORNER.Button) })
		local stroke = make("UIStroke", {
			ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
			Thickness = 1.5,
			Enabled = false,
			Parent = root,
		})
		local state: ButtonState = props.state or "Normal"
		local function paint()
			local look = Tokens.button(variant, state, props.accent or accent, surface)
			root.BackgroundColor3 = color(look.fill or surface.card)
			root.BackgroundTransparency = if look.fill then look.transparency else 1
			root.TextColor3 = color(look.ink)
			root.TextTransparency = look.transparency
			root.Text = look.label or label
			root.Active = look.active
			root.AutoButtonColor = false
			root:SetAttribute("State", state)
			root:SetAttribute("Variant", variant)
			stroke.Enabled = look.stroke ~= nil
			if look.stroke then
				stroke.Color = color(look.stroke)
			end
		end
		paint()
		tappable(
			root,
			if props.onTap
				then function()
					if state == "Normal" or state == "Pressed" then
						props.onTap()
					end
				end
				else nil
		)
		return {
			root = root,
			setState = function(s: ButtonState)
				state = s
				paint()
			end,
			setText = function(t: string)
				label = t
				paint()
			end,
		}
	end

	-- A round icon button: a 24 px glyph inside a 44 px target. props: icon, onTap, order, ink
	function kit.iconButton(parent: any, props: { [string]: any }): any
		local root = make("TextButton", {
			Name = props.name or "IconButton",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = E.UDim2.fromOffset(Tokens.TOUCH, Tokens.TOUCH),
			Text = "",
			LayoutOrder = props.order or 0,
			Parent = parent,
		})
		local g = glyph(root, props.icon or "", Tokens.ICON, props.ink or accent)
		g.AnchorPoint = E.Vector2.new(0.5, 0.5)
		g.Position = E.UDim2.fromScale(0.5, 0.5)
		tappable(root, props.onTap)
		return root
	end

	-- props: kind (Tokens.PillKind), value (level or price), order
	function kit.pill(parent: any, props: { [string]: any }): any
		local look = Tokens.pill(props.kind, props.value, Format.cash, Format.robux)
		local root = make("Frame", {
			Name = "Pill",
			BackgroundColor3 = color(look.fill),
			Size = E.UDim2.fromOffset(0, 24),
			AutomaticSize = E.Enum.AutomaticSize.X,
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { corner(nil), padding(0, Tokens.SPACE.S), list(Tokens.SPACE.XS, true) })
		root:SetAttribute("Kind", props.kind)
		if look.icon then
			text("Min", {
				Name = "Icon",
				Size = E.UDim2.fromOffset(0, 24),
				AutomaticSize = E.Enum.AutomaticSize.X,
				TextWrapped = false,
				TextColor3 = color(look.ink),
				Text = look.icon,
				LayoutOrder = 1,
				Parent = root,
			})
		end
		text("Min", {
			Name = "Label",
			Size = E.UDim2.fromOffset(0, 24),
			AutomaticSize = E.Enum.AutomaticSize.X,
			TextWrapped = false,
			TextColor3 = color(look.ink),
			Text = look.text,
			LayoutOrder = 2,
			Parent = root,
		})
		return root
	end

	-- A badge on the top-right corner of `parent`: a number for waiting items (calls, messages), or
	-- a dot for new unlocks. Returns nil when there's nothing to show.
	function kit.badge(parent: any, props: { [string]: any }): any?
		if props.dot then
			return make("Frame", {
				Name = "Badge",
				AnchorPoint = E.Vector2.new(1, 0),
				Position = E.UDim2.new(1, 2, 0, -2),
				Size = E.UDim2.fromOffset(10, 10),
				BackgroundColor3 = color(C.NewDot),
				ZIndex = 5,
				Parent = parent,
			}, { corner(nil) })
		end
		local t = Tokens.badgeText(props.count or 0)
		if not t then
			return nil
		end
		local root = make("Frame", {
			Name = "Badge",
			AnchorPoint = E.Vector2.new(1, 0),
			Position = E.UDim2.new(1, 4, 0, -4),
			Size = E.UDim2.fromOffset(18, 18),
			AutomaticSize = E.Enum.AutomaticSize.X,
			BackgroundColor3 = color(C.Danger),
			ZIndex = 5,
			Parent = parent,
		}, { corner(nil), padding(0, Tokens.SPACE.XS) })
		text("Min", {
			Name = "Count",
			Size = E.UDim2.fromOffset(10, 18),
			AutomaticSize = E.Enum.AutomaticSize.X,
			TextWrapped = false,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextColor3 = color(C.White),
			Text = t,
			ZIndex = 5,
			Parent = root,
		})
		return root
	end

	------------------------------------------------------------------------------------------------
	-- Pages: scaffold, tabs, cards
	------------------------------------------------------------------------------------------------

	-- An app's page: its header (back, the app's icon, its name, one action) and a scrolling body.
	-- props: title, icon, back (fn), action ({ text | icon, onTap }), parent's full size
	-- Returns { root, header, body, setTitle, onLayout }.
	function kit.scaffold(parent: any, props: { [string]: any }): any
		local HEADER = 56
		local root = make("Frame", {
			Name = props.name or "App",
			BackgroundColor3 = color(surface.page),
			BorderSizePixel = 0,
			Size = E.UDim2.fromScale(1, 1),
			ClipsDescendants = true,
			Parent = parent,
		})
		if surface.pageBottom ~= surface.page then
			-- A UIGradient multiplies the colour under it, so the page is white beneath the gradient.
			root.BackgroundColor3 = color(C.White)
			make("UIGradient", {
				Rotation = 90,
				Color = E.ColorSequence.new(color(surface.page), color(surface.pageBottom)),
				Parent = root,
			})
		end
		local header = make("Frame", {
			Name = "Header",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, 0, 0, HEADER),
			Parent = root,
		}, { padding(0, Tokens.SPACE.S, 0, Tokens.SPACE.XS), list(Tokens.SPACE.S, true) })
		if props.back then
			kit.iconButton(
				header,
				{ name = "Back", icon = "‹", ink = surface.ink, onTap = props.back, order = 1 }
			)
		end
		if props.icon then
			local chip = make("Frame", {
				Name = "AppIcon",
				BackgroundColor3 = color(accent),
				Size = E.UDim2.fromOffset(28, 28),
				LayoutOrder = 2,
				Parent = header,
			}, { corner(8) })
			local g = glyph(chip, props.icon, 20, C.White)
			g.AnchorPoint = E.Vector2.new(0.5, 0.5)
			g.Position = E.UDim2.fromScale(0.5, 0.5)
		end
		local title = text("Display", {
			Name = "Title",
			Size = E.UDim2.new(1, -140, 0, HEADER),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextWrapped = false,
			TextTruncate = E.Enum.TextTruncate.AtEnd,
			Text = props.title or "",
			LayoutOrder = 3,
			Parent = header,
		})
		if props.action then
			if props.action.icon then
				kit.iconButton(
					header,
					{ name = "Action", icon = props.action.icon, onTap = props.action.onTap, order = 4 }
				)
			else
				kit.button(header, {
					name = "Action",
					text = props.action.text,
					variant = "Quiet",
					width = E.UDim.new(0, 72),
					onTap = props.action.onTap,
					order = 4,
				})
			end
		end
		local body = make("ScrollingFrame", {
			Name = "Body",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = E.UDim2.fromOffset(0, HEADER),
			Size = E.UDim2.new(1, 0, 1, -HEADER),
			CanvasSize = E.UDim2.new(),
			AutomaticCanvasSize = E.Enum.AutomaticSize.Y,
			ScrollBarThickness = 0,
			ScrollingDirection = E.Enum.ScrollingDirection.Y,
			Parent = root,
		}, {
			padding(Tokens.SPACE.XS, Tokens.SCREEN_SIDE, Tokens.SPACE.XL, Tokens.SCREEN_SIDE),
			list(Tokens.BETWEEN_CARDS),
		})
		return {
			root = root,
			header = header,
			body = body,
			setTitle = function(t: string)
				title.Text = t
			end,
			-- Expanded shows the header's back and name on the rail instead.
			onLayout = function(layout: { kind: string })
				local onRail = layout.kind == "Expanded"
				header.Visible = not onRail
				body.Position = E.UDim2.fromOffset(0, if onRail then 0 else HEADER)
				body.Size = E.UDim2.new(1, 0, 1, if onRail then 0 else -HEADER)
			end,
		}
	end

	-- One segmented tab style, the selected tab in the app's colour. Each tab is a full 44 px target.
	-- props: items ({ string }), selected (1), onSelect (fn(i)), order. Returns { root, select }.
	function kit.tabs(parent: any, props: { [string]: any }): any
		local items: { string } = props.items or {}
		local root = make("Frame", {
			Name = "Tabs",
			BackgroundColor3 = color(if dark then surface.card else surface.divider),
			Size = E.UDim2.new(1, 0, 0, Tokens.TOUCH),
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { corner(Tokens.CORNER.Button), list(0, true) })
		local tabs = {}
		local selected = props.selected or 1
		local function paint()
			for i, tab in tabs do
				local on = i == selected
				tab.fill.Visible = on
				tab.label.TextColor3 = color(if on then C.White else surface.inkMuted)
				tab.button:SetAttribute("Selected", on)
			end
		end
		for i, name in items do
			local button = make("TextButton", {
				Name = name,
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Size = E.UDim2.new(1 / math.max(1, #items), 0, 1, 0),
				Text = "",
				LayoutOrder = i,
				Parent = root,
			})
			local fill = make("Frame", {
				Name = "Fill",
				BackgroundColor3 = color(if dark then C.AccentOnDark else accent),
				Position = E.UDim2.fromOffset(4, 4),
				Size = E.UDim2.new(1, -8, 1, -8),
				Parent = button,
			}, { corner(Tokens.CORNER.Button - 4) })
			local label = text("Min", {
				Name = "Label",
				Size = E.UDim2.fromScale(1, 1),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextWrapped = false,
				TextTruncate = E.Enum.TextTruncate.AtEnd,
				TextXAlignment = E.Enum.TextXAlignment.Center,
				Text = name,
				ZIndex = 2,
				Parent = button,
			})
			tabs[i] = { button = button, fill = fill, label = label }
			tappable(button, function()
				selected = i
				paint()
				if props.onSelect then
					props.onSelect(i)
				end
			end)
		end
		paint()
		return {
			root = root,
			select = function(i: number)
				selected = i
				paint()
			end,
		}
	end

	-- A card: "Plain", "Tinted" (in the app's colour) or "Hero" (dark). props: kind, title,
	-- subtitle, order. Returns the card; put its contents in it (they follow the title).
	function kit.card(parent: any, props: { [string]: any }): any
		local kind = props.kind or "Plain"
		local fill = if kind == "Hero"
			then C.Shell
			elseif kind == "Tinted" then Tokens.tint(accent, surface)
			else surface.card
		local root = make("Frame", {
			Name = props.name or "Card",
			BackgroundColor3 = color(fill),
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { corner(Tokens.CORNER.Card), padding(Tokens.INSIDE_CARD), list(Tokens.SPACE.S) })
		root:SetAttribute("Kind", kind)
		if kind ~= "Hero" then
			kit.edge(root)
		end
		local onDark = kind == "Hero" or dark
		if props.title then
			text("Title", {
				Name = "Title",
				Text = props.title,
				TextColor3 = color(if onDark then C.InkOnDark else surface.ink),
				LayoutOrder = -2,
				Parent = root,
			})
		end
		if props.subtitle then
			text("Body", {
				Name = "Subtitle",
				Text = props.subtitle,
				TextColor3 = color(if onDark then C.InkOnDarkMuted else surface.inkMuted),
				LayoutOrder = -1,
				Parent = root,
			})
		end
		return root
	end

	-- On charcoal, a card has a thin edge, since it's close to the page's colour. `ink`: another edge
	-- (the gold one on the Fitness level). Nothing on a light page.
	function kit.edge(root: any, ink: RGB?)
		if dark then
			make("UIStroke", {
				Name = "Edge",
				ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
				Color = color(ink or surface.divider),
				Thickness = 1,
				Parent = root,
			})
		end
	end

	-- A section heading between cards. props: text, order
	function kit.section(parent: any, props: { [string]: any }): any
		return text(
			"Heading",
			{ Name = "Section", Text = props.text or "", LayoutOrder = props.order or 0, Parent = parent }
		)
	end

	------------------------------------------------------------------------------------------------
	-- Rows and portraits
	------------------------------------------------------------------------------------------------

	-- A round portrait: the picture once it's in, the initials on a soft colour until then.
	-- props: name, id, portrait (image id or nil), size (40), order
	function kit.avatar(parent: any, props: { [string]: any }): any
		local size = props.size or 40
		local face = text("Title", {
			Name = "Portrait",
			Size = E.UDim2.fromOffset(size, size),
			AutomaticSize = E.Enum.AutomaticSize.None,
			BackgroundTransparency = 0,
			BackgroundColor3 = color(Tokens.portraitColor(props.id or props.name or "")),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextWrapped = false,
			TextColor3 = color(C.Ink),
			TextSize = math.max(Tokens.TEXT.Min.size, math.floor(size * 0.36)),
			Text = Tokens.initials(props.name or ""),
			LayoutOrder = props.order or 0,
			Parent = parent,
		})
		corner(nil).Parent = face
		if props.portrait and props.portrait ~= "" then
			face.Text = ""
			make("ImageLabel", {
				Name = "Photo",
				BackgroundTransparency = 1,
				Size = E.UDim2.fromScale(1, 1),
				Image = props.portrait,
				ScaleType = E.Enum.ScaleType.Crop,
				Parent = face,
			}, { corner(nil) })
		end
		return face
	end

	-- A list row: an icon or portrait, two lines, then a value, a button or a chevron.
	-- props: title, subtitle, value, valueColor (RGB), icon, avatar ({ name, id, portrait }),
	--   button ({ text, variant, onTap }), pill ({ kind, value }), chevron, onTap, order,
	--   alert (the title in red: a missed call that still needs the player)
	function kit.row(parent: any, props: { [string]: any }): any
		local root = make(if props.onTap then "TextButton" else "Frame", {
			Name = props.name or "Row",
			BackgroundColor3 = color(surface.card),
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, {
			corner(Tokens.CORNER.Tile),
			padding(Tokens.SPACE.M, Tokens.SPACE.M),
			list(Tokens.SPACE.M, true),
			make("UISizeConstraint", { MinSize = E.Vector2.new(0, 56) }),
		})
		if props.onTap then
			root.AutoButtonColor = false
			root.Text = ""
		end
		local lead = 0
		if props.avatar then
			kit.avatar(root, {
				name = props.avatar.name,
				id = props.avatar.id,
				portrait = props.avatar.portrait,
				size = 40,
				order = 1,
			})
			lead = 40
		elseif props.icon then
			local chip = make("Frame", {
				Name = "IconChip",
				BackgroundColor3 = color(Tokens.tint(accent, surface)),
				Size = E.UDim2.fromOffset(40, 40),
				LayoutOrder = 1,
				Parent = root,
			}, { corner(Tokens.CORNER.Tile) })
			local g = glyph(chip, props.icon, Tokens.ICON, accent)
			g.AnchorPoint = E.Vector2.new(0.5, 0.5)
			g.Position = E.UDim2.fromScale(0.5, 0.5)
			lead = 40
		end
		local trailing = if props.button
			then 96
			elseif props.value or props.pill then 84
			elseif props.chevron then 24
			else 0
		local gaps = (if lead > 0 then Tokens.SPACE.M else 0) + (if trailing > 0 then Tokens.SPACE.M else 0)
		local middle = make("Frame", {
			Name = "Lines",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, -(lead + trailing + gaps), 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Parent = root,
		}, { list(2) })
		local title =
			text("Title", { Name = "Title", Text = props.title or "", LayoutOrder = 1, Parent = middle })
		if props.alert then
			title.TextColor3 = color(C.Danger)
			root:SetAttribute("Alert", true)
		end
		if props.subtitle then
			text("Min", {
				Name = "Subtitle",
				Text = props.subtitle,
				TextColor3 = color(surface.inkMuted),
				LayoutOrder = 2,
				Parent = middle,
			})
		end
		if props.button then
			-- busyText: once tapped, the button shows it and waits (the server's answer redraws the row)
			local spec = props.button
			local button: Button
			button = kit.button(root, {
				name = "RowButton",
				text = spec.text,
				variant = spec.variant or "Secondary",
				width = E.UDim.new(0, 96),
				onTap = if spec.onTap
					then function()
						if spec.busyText then
							button.setText(spec.busyText)
							button.setState("Disabled")
						end
						spec.onTap()
					end
					else nil,
				order = 3,
			})
		elseif props.pill then
			local holder = make("Frame", {
				Name = "Trailing",
				BackgroundTransparency = 1,
				Size = E.UDim2.fromOffset(84, 24),
				LayoutOrder = 3,
				Parent = root,
			}, { make("UIListLayout", { HorizontalAlignment = E.Enum.HorizontalAlignment.Right }) })
			kit.pill(holder, props.pill)
		elseif props.value then
			text("Title", {
				Name = "Value",
				Size = E.UDim2.fromOffset(84, 0),
				TextXAlignment = E.Enum.TextXAlignment.Right,
				TextColor3 = color(props.valueColor or surface.ink),
				Text = props.value,
				LayoutOrder = 3,
				Parent = root,
			})
		elseif props.chevron then
			text("Title", {
				Name = "Chevron",
				Size = E.UDim2.fromOffset(24, 0),
				TextXAlignment = E.Enum.TextXAlignment.Center,
				TextColor3 = color(surface.inkMuted),
				Text = "›",
				LayoutOrder = 3,
				Parent = root,
			})
		end
		tappable(root, props.onTap)
		return root
	end

	-- A sound row (Ringtones): play/stop preview, name, status pill, Equip.
	-- props: name, playing, pill ({ kind, value }), onPlay, onEquip (nil: no button), order
	function kit.audioRow(parent: any, props: { [string]: any }): any
		local root = make("Frame", {
			Name = "AudioRow",
			BackgroundColor3 = color(surface.card),
			Size = E.UDim2.new(1, 0, 0, 64),
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, {
			corner(Tokens.CORNER.Tile),
			padding(Tokens.SPACE.S, Tokens.SPACE.M),
			list(Tokens.SPACE.M, true),
		})
		kit.iconButton(
			root,
			{ name = "Play", icon = if props.playing then "■" else "▶", onTap = props.onPlay, order = 1 }
		)
		local equip = if props.onEquip then 96 else 0
		local middle = make("Frame", {
			Name = "Lines",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, -(Tokens.TOUCH + equip + Tokens.SPACE.M * 2), 1, 0),
			LayoutOrder = 2,
			Parent = root,
		}, { list(Tokens.SPACE.XS, false, false) })
		text("Title", { Name = "Title", Text = props.name or "", LayoutOrder = 1, Parent = middle })
		if props.pill then
			kit.pill(middle, { kind = props.pill.kind, value = props.pill.value, order = 2 })
		end
		if props.onEquip then
			kit.button(root, {
				name = "Equip",
				text = "Equip",
				variant = "Secondary",
				width = E.UDim.new(0, 96),
				onTap = props.onEquip,
				order = 3,
			})
		end
		return root
	end

	------------------------------------------------------------------------------------------------
	-- Tiles and grids
	------------------------------------------------------------------------------------------------

	-- A grid of tiles, two across (three in Expanded). Its cells keep `ratio` (width / height).
	-- props: columns, ratio (1), order. Put tiles straight into the returned frame.
	function kit.grid(parent: any, props: { [string]: any }): any
		local columns = props.columns or 2
		local gap = Tokens.BETWEEN_CARDS
		local root = make("Frame", {
			Name = props.name or "Grid",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			LayoutOrder = props.order or 0,
			Parent = parent,
		})
		local layout = make("UIGridLayout", {
			SortOrder = E.Enum.SortOrder.LayoutOrder,
			CellPadding = E.UDim2.fromOffset(gap, gap),
			CellSize = E.UDim2.new(1 / columns, -math.ceil(gap * (columns - 1) / columns), 0, 0),
			FillDirectionMaxCells = columns,
			Parent = root,
		})
		-- The cell's height follows its width (CellSize gives only the width).
		make("UIAspectRatioConstraint", {
			AspectRatio = props.ratio or 1,
			AspectType = E.Enum.AspectType.ScaleWithParentSize,
			DominantAxis = E.Enum.DominantAxis.Width,
			Parent = layout,
		})
		root:SetAttribute("Columns", columns)
		return root
	end

	-- A large drawn category block with its product count. Returns nil when the category is empty
	-- (empty categories are never shown). props: title, count, image, onTap, order
	function kit.categoryBlock(parent: any, props: { [string]: any }): any?
		local count = props.count or 0
		if count <= 0 then
			return nil
		end
		local root = make("TextButton", {
			Name = props.name or props.title or "Category",
			AutoButtonColor = false,
			BackgroundColor3 = color(if dark then surface.card else Tokens.tint(accent, surface)),
			Text = "",
			ClipsDescendants = true,
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { corner(Tokens.CORNER.Card) })
		if props.image then
			make("ImageLabel", {
				Name = "Picture",
				BackgroundTransparency = 1,
				Size = E.UDim2.fromScale(1, 1),
				Image = props.image,
				ScaleType = E.Enum.ScaleType.Crop,
				Parent = root,
			}, { corner(Tokens.CORNER.Card) })
		end
		local caption = make("Frame", {
			Name = "Caption",
			AnchorPoint = E.Vector2.new(0, 1),
			Position = E.UDim2.fromScale(0, 1),
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 2,
			Parent = root,
		}, { padding(Tokens.SPACE.M), list(2) })
		local onPicture = props.image ~= nil or dark
		text("Title", {
			Name = "Title",
			Text = props.title or "",
			TextColor3 = color(if onPicture then C.White else surface.ink),
			ZIndex = 2,
			LayoutOrder = 1,
			Parent = caption,
		})
		text("Min", {
			Name = "Count",
			Text = if count == 1 then "1 item" else `{count} items`,
			TextColor3 = color(if onPicture then C.InkOnDark else surface.inkMuted),
			ZIndex = 2,
			LayoutOrder = 2,
			Parent = caption,
		})
		tappable(root, props.onTap)
		return root
	end

	-- A product tile: picture, name, price or status pill, tier tag.
	-- props: image, icon (no picture yet), title, pill ({ kind, value }), tier ("PRO"), onTap, order
	function kit.productTile(parent: any, props: { [string]: any }): any
		local root = make("TextButton", {
			Name = props.name or "Tile",
			AutoButtonColor = false,
			BackgroundColor3 = color(surface.card),
			Text = "",
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { corner(Tokens.CORNER.Tile), padding(Tokens.SPACE.S), list(Tokens.SPACE.XS) })
		local picture = make("Frame", {
			Name = "Picture",
			BackgroundColor3 = color(if dark then C.Charcoal else surface.page),
			Size = E.UDim2.new(1, 0, 0.58, 0),
			LayoutOrder = 1,
			Parent = root,
		}, { corner(Tokens.CORNER.Tile - 4) })
		if props.image then
			make("ImageLabel", {
				Name = "Image",
				BackgroundTransparency = 1,
				Size = E.UDim2.fromScale(1, 1),
				Image = props.image,
				ScaleType = E.Enum.ScaleType.Fit,
				Parent = picture,
			})
		elseif props.icon then
			local g = glyph(picture, props.icon, 40)
			g.AnchorPoint = E.Vector2.new(0.5, 0.5)
			g.Position = E.UDim2.fromScale(0.5, 0.5)
		end
		if props.tier then
			local tag = make("Frame", {
				Name = "Tier",
				Position = E.UDim2.fromOffset(4, 4),
				Size = E.UDim2.fromOffset(0, 18),
				AutomaticSize = E.Enum.AutomaticSize.X,
				BackgroundColor3 = color(C.Gold),
				ZIndex = 2,
				Parent = picture,
			}, { corner(nil), padding(0, 6) })
			text("Min", {
				Size = E.UDim2.fromOffset(0, 18),
				AutomaticSize = E.Enum.AutomaticSize.X,
				TextWrapped = false,
				TextColor3 = color(C.Ink),
				Text = props.tier,
				ZIndex = 2,
				Parent = tag,
			})
		end
		text("Title", {
			Name = "Title",
			Size = E.UDim2.new(1, 0, 0, 0),
			TextTruncate = E.Enum.TextTruncate.AtEnd,
			Text = props.title or props.label or "",
			LayoutOrder = 2,
			Parent = root,
		})
		if props.pill then
			kit.pill(root, { kind = props.pill.kind, value = props.pill.value, order = 3 })
		end
		tappable(root, props.onTap)
		return root
	end

	------------------------------------------------------------------------------------------------
	-- Hero, sheet, banner, empty state
	------------------------------------------------------------------------------------------------

	-- The balance first, in Hero size on a dark card. props: label, amount (text), line, order
	function kit.balanceHero(parent: any, props: { [string]: any }): any
		local root = kit.card(parent, { name = "BalanceHero", kind = "Hero", order = props.order })
		text("Min", {
			Name = "Label",
			Text = props.label or "",
			TextColor3 = color(C.InkOnDarkMuted),
			LayoutOrder = 1,
			Parent = root,
		})
		text("Hero", {
			Name = "Amount",
			Text = props.amount or "",
			TextColor3 = color(C.White),
			LayoutOrder = 2,
			Parent = root,
		})
		if props.line then
			text("Body", {
				Name = "Line",
				Text = props.line,
				TextColor3 = color(C.InkOnDarkMuted),
				LayoutOrder = 3,
				Parent = root,
			})
		end
		return root
	end

	-- A bottom sheet over the app, with an optional cost and balance, Confirm and Cancel.
	-- props: title, body, cost (text), balance (text), confirm ({ text, variant, onTap }),
	--   cancelText ("Cancel"), cancelVariant ("Secondary"), onCancel, left (px kept free at its left: the
	--   bigger phone's rail). Tapping outside cancels. Returns { root, close, confirm }.
	function kit.sheet(parent: any, props: { [string]: any }): any
		local root = make("TextButton", {
			Name = "Sheet",
			AutoButtonColor = false,
			BackgroundColor3 = color(C.Ink),
			BackgroundTransparency = 0.45,
			Size = E.UDim2.fromScale(1, 1),
			Text = "",
			ZIndex = 20,
			Parent = parent,
		})
		local panel = make("Frame", {
			Name = "Panel",
			AnchorPoint = E.Vector2.new(0, 1),
			Position = E.UDim2.new(0, props.left or 0, 1, 0),
			Size = E.UDim2.new(1, -(props.left or 0), 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundColor3 = color(surface.card),
			ZIndex = 21,
			Active = true, -- taps on the panel don't fall through to the backdrop
			Parent = root,
		}, {
			corner(Tokens.CORNER.Sheet),
			padding(Tokens.SPACE.L, Tokens.SCREEN_SIDE, Tokens.SPACE.XL, Tokens.SCREEN_SIDE),
			list(Tokens.SPACE.M),
		})
		local closed = false
		local function close()
			if not closed then
				closed = true
				root:Destroy()
			end
		end
		text(
			"Heading",
			{ Name = "Title", Text = props.title or "", ZIndex = 21, LayoutOrder = 1, Parent = panel }
		)
		if props.body then
			text("Body", {
				Name = "Body",
				Text = props.body,
				TextColor3 = color(surface.inkMuted),
				ZIndex = 21,
				LayoutOrder = 2,
				Parent = panel,
			})
		end
		local function figure(name: string, label: string, value: string, order: number)
			local line = make("Frame", {
				Name = name,
				BackgroundTransparency = 1,
				Size = E.UDim2.new(1, 0, 0, 24),
				LayoutOrder = order,
				Parent = panel,
			})
			text("Body", {
				Name = "Label",
				Size = E.UDim2.new(0.5, 0, 1, 0),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextColor3 = color(surface.inkMuted),
				Text = label,
				ZIndex = 21,
				Parent = line,
			})
			text("Title", {
				Name = "Value",
				Position = E.UDim2.fromScale(0.5, 0),
				Size = E.UDim2.new(0.5, 0, 1, 0),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextXAlignment = E.Enum.TextXAlignment.Right,
				Text = value,
				ZIndex = 21,
				Parent = line,
			})
		end
		if props.cost then
			figure("Cost", "Cost", props.cost, 3)
		end
		if props.balance then
			figure("Balance", "Your balance", props.balance, 4)
		end
		local buttons = make("Frame", {
			Name = "Buttons",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, 0, 0, Tokens.TOUCH),
			LayoutOrder = 5,
			Parent = panel,
		}, { list(Tokens.TOUCH_GAP, true) })
		local function cancel()
			close()
			if props.onCancel then
				props.onCancel()
			end
		end
		local half = E.UDim.new(0.5, -Tokens.TOUCH_GAP / 2)
		local cancelButton = kit.button(buttons, {
			name = "Cancel",
			text = props.cancelText or "Cancel",
			variant = props.cancelVariant or "Secondary",
			width = half,
			onTap = cancel,
			order = 1,
		})
		cancelButton.root.ZIndex = 21
		local confirm = props.confirm or {}
		local confirmButton = kit.button(buttons, {
			name = "Confirm",
			text = confirm.text or "OK",
			variant = confirm.variant or "Primary",
			width = half,
			onTap = function()
				if confirm.onTap then
					confirm.onTap()
				end
				close()
			end,
			order = 2,
		})
		confirmButton.root.ZIndex = 21
		E.connect(root, "Activated", cancel)
		return { root = root, panel = panel, close = close, confirm = confirmButton }
	end

	-- A notification banner: icon, two lines, a tap target. The shell shows one at a time from the
	-- notice queue (Notices). props: icon, title, line, onTap
	function kit.banner(parent: any, props: { [string]: any }): any
		local root = make("TextButton", {
			Name = "Banner",
			AutoButtonColor = false,
			BackgroundColor3 = color(C.ShellRaised),
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			Text = "",
			ZIndex = 30,
			Parent = parent,
		}, {
			corner(Tokens.CORNER.Card),
			padding(Tokens.SPACE.M),
			list(Tokens.SPACE.M, true),
			make("UISizeConstraint", { MinSize = E.Vector2.new(0, 56) }),
		})
		local lead = 0
		if props.icon then
			local g = glyph(root, props.icon, 32, C.White)
			g.LayoutOrder = 1
			g.ZIndex = 30
			lead = 32 + Tokens.SPACE.M
		end
		local lines = make("Frame", {
			Name = "Lines",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, -lead, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			ZIndex = 30,
			Parent = root,
		}, { list(2) })
		text("Title", {
			Name = "Title",
			Text = props.title or "",
			TextColor3 = color(C.White),
			ZIndex = 30,
			LayoutOrder = 1,
			Parent = lines,
		})
		if props.line then
			text("Min", {
				Name = "Line",
				Text = props.line,
				TextColor3 = color(C.InkOnDarkMuted),
				ZIndex = 30,
				LayoutOrder = 2,
				Parent = lines,
			})
		end
		tappable(root, props.onTap)
		return root
	end

	-- What an empty screen says: an icon, one line, one action. props: icon, line, action
	-- ({ text, onTap }), order
	function kit.emptyState(parent: any, props: { [string]: any }): any
		local root = make("Frame", {
			Name = "Empty",
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, 0, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			LayoutOrder = props.order or 0,
			Parent = parent,
		}, { padding(Tokens.SPACE.XL, Tokens.SPACE.L), list(Tokens.SPACE.M, false, true) })
		if props.icon then
			glyph(root, props.icon, 48, surface.inkMuted).LayoutOrder = 1
		end
		text("Body", {
			Name = "Line",
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextColor3 = color(surface.inkMuted),
			Text = props.line or "",
			LayoutOrder = 2,
			Parent = root,
		})
		if props.action then
			kit.button(root, {
				name = "Action",
				text = props.action.text,
				variant = "Secondary",
				width = E.UDim.new(0, 160),
				onTap = props.action.onTap,
				order = 3,
			})
		end
		return root
	end

	return kit
end

return KitModule
