--!strict
-- Small pieces the phone's screens share, built with the kit (AchievementsView and CommunityView):
-- boxes, dividers, captions, bars, the switch and the drawn-icon chip. Colours, text sizes and
-- corners are the kit's, so they follow the page they're on, light or charcoal.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Glyphs = if script then require(script.Parent.Glyphs) else (require :: any)("./Glyphs")

type RGB = { number }

local Parts = {}

function Parts.isDark(kit: any): boolean
	return kit.surface == Tokens.SURFACES.Dark
end

-- Gold that reads on the page: the token on charcoal, a deeper one on white.
function Parts.goldInk(kit: any): RGB
	return if Parts.isDark(kit) then Tokens.COLORS.Gold else Tokens.mix(Tokens.COLORS.Gold, { 0, 0, 0 }, 0.5)
end

-- Links and the switch: the kit's blue on charcoal, the app's own colour on white.
function Parts.linkInk(kit: any): RGB
	return if Parts.isDark(kit) then Tokens.COLORS.AccentOnDark else kit.accent
end

-- A bar's empty part, and the selected tab on charcoal.
function Parts.trackInk(kit: any): RGB
	return if Parts.isDark(kit) then Tokens.COLORS.RaisedDark else kit.surface.divider
end

function Parts.onTap(kit: any, button: any, fn: (() -> ())?)
	if fn then
		kit.env.connect(button, "Activated", fn)
	else
		button.Active = false
	end
end

-- A see-through box as wide as its parent and as tall as what's in it.
function Parts.box(kit: any, parent: any, name: string, order: number, children: { any }?): any
	local E = kit.env
	return kit.make("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = parent,
	}, children)
end

-- A card's panel with nothing in it yet and no padding (rows bring their own). `props` are added.
function Parts.panel(kit: any, parent: any, name: string, order: number, className: string?): any
	local E = kit.env
	local root = kit.make(className or "Frame", {
		Name = name,
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(Tokens.CORNER.Card) })
	kit.edge(root)
	if className == "TextButton" then
		root.AutoButtonColor = false
		root.Text = ""
	end
	return root
end

-- The gold card (a tab's level or count): on charcoal, the card with a gold glow toward its top right
-- and a gold edge; on a light page, a soft gold.
function Parts.goldCard(kit: any, root: any)
	local E, gold = kit.env, Tokens.COLORS.Gold
	if not Parts.isDark(kit) then
		root.BackgroundColor3 = kit.color(Tokens.tint(gold, kit.surface))
		return
	end
	root.BackgroundColor3 = kit.color(Tokens.COLORS.White) -- (the gradient's base)
	kit.make("UIGradient", {
		Name = "Glow",
		Rotation = -35,
		Color = E.ColorSequence.new(
			kit.color(kit.surface.card),
			kit.color(Tokens.mix(gold, kit.surface.card, 0.74))
		),
		Parent = root,
	})
	kit.edge(root, Tokens.mix(gold, kit.surface.card, 0.6))
end

-- Small words after a big number in one line ("4 of 10") sit on its baseline: `lift` px up from the
-- line's foot.
function Parts.baseline(kit: any, line: any, small: any, lift: number)
	line:FindFirstChildOfClass("UIListLayout").VerticalAlignment = kit.env.Enum.VerticalAlignment.Bottom
	kit.padding(0, 0, lift, 0).Parent = small
end

function Parts.divider(kit: any, parent: any, order: number): any
	return kit.make("Frame", {
		Name = "Divider",
		BackgroundColor3 = kit.color(kit.surface.divider),
		BorderSizePixel = 0,
		Size = kit.env.UDim2.new(1, 0, 0, 1),
		LayoutOrder = order,
		Parent = parent,
	})
end

-- A small heading in capitals over a part of a tab ("COMING UP"), with a note on the right
-- ("3 days left") if given.
function Parts.caption(kit: any, parent: any, order: number, words: string, note: string?): any
	local E = kit.env
	local label = kit.text("Min", {
		Name = "Caption",
		Text = words,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = order,
	})
	if not note then
		label.Parent = parent
		return label
	end
	local line = Parts.box(kit, parent, "CaptionLine", order)
	label.Size = E.UDim2.new(0.6, 0, 0, 0)
	label.Parent = line
	kit.text("Min", {
		Name = "Note",
		Text = note,
		TextColor3 = kit.color(kit.surface.inkMuted),
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextWrapped = false,
		AnchorPoint = E.Vector2.new(1, 0),
		Position = E.UDim2.fromScale(1, 0),
		Size = E.UDim2.new(0.4, 0, 0, 0),
		Parent = line,
	})
	return line
end

function Parts.bar(kit: any, parent: any, order: number, fraction: number, height: number, fill: RGB): any
	local E = kit.env
	local track = kit.make("Frame", {
		Name = "Bar",
		BackgroundColor3 = kit.color(Parts.trackInk(kit)),
		Size = E.UDim2.new(1, 0, 0, height),
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(nil) })
	kit.make("Frame", {
		Name = "Fill",
		BackgroundColor3 = kit.color(fill),
		Size = E.UDim2.fromScale(math.clamp(fraction, 0, 1), 1),
		Visible = fraction > 0,
		Parent = track,
	}, { kit.corner(nil) })
	return track
end

function Parts.chevron(kit: any, parent: any): any
	local E = kit.env
	return kit.text("Title", {
		Name = "Chevron",
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.fromScale(1, 0.5),
		Size = E.UDim2.fromOffset(12, 20),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextColor3 = kit.color(kit.surface.inkMuted),
		Text = "›",
		Parent = parent,
	})
end

-- The switch at the right of a row (the row is the button). `faded`: it can't be turned on now.
function Parts.switch(kit: any, parent: any, on: boolean, faded: boolean?): any
	local E = kit.env
	local track = kit.make("Frame", {
		Name = "Switch",
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.fromScale(1, 0.5),
		Size = E.UDim2.fromOffset(46, 28),
		BackgroundColor3 = kit.color(
			if on
				then (if Parts.isDark(kit) then Tokens.COLORS.RoyalBlue else kit.accent)
				else Tokens.mix(kit.surface.divider, kit.surface.inkMuted, 0.4)
		),
		BackgroundTransparency = if faded then 0.5 else 0,
		Parent = parent,
	}, { kit.corner(nil) })
	kit.make("Frame", {
		Name = "Knob",
		AnchorPoint = E.Vector2.new(if on then 1 else 0, 0.5),
		Position = E.UDim2.new(if on then 1 else 0, if on then -3 else 3, 0.5, 0),
		Size = E.UDim2.fromOffset(22, 22),
		BackgroundColor3 = kit.color(Tokens.COLORS.White),
		Parent = track,
	}, { kit.corner(nil) })
	return track
end

-- A drawn icon in a soft round chip, at the left of a row. `gold` for rewards.
function Parts.chip(kit: any, parent: any, glyph: string, gold: boolean?): any
	local E = kit.env
	local ink = if gold then Parts.goldInk(kit) else Parts.linkInk(kit)
	local chip = kit.make("Frame", {
		Name = "Chip",
		AnchorPoint = E.Vector2.new(0, 0.5),
		Position = E.UDim2.fromScale(0, 0.5),
		Size = E.UDim2.fromOffset(30, 30),
		BackgroundColor3 = kit.color(Tokens.tint(ink, kit.surface)),
		Parent = parent,
	}, { kit.corner(nil) })
	local icon = Glyphs.draw(kit, chip, glyph, 16, ink)
	icon.AnchorPoint = E.Vector2.new(0.5, 0.5)
	icon.Position = E.UDim2.fromScale(0.5, 0.5)
	return chip
end

return Parts
