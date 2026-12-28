--!strict
-- (Level 15, off; Department 12) A whole property on the phone and at Mr. Langford's desk, drawn. PropertyApp
-- says what's on each and what a tap does; the words are Util/PropertyPages'.
--
--   PropertyView.callCard(kit, card, beside, top, call)  its stops, in the call screen's job card
--   PropertyView.card(kit, body, order, model, on)       at the top of the Grind Line app
--   PropertyView.desk(kit, gui, screen, model, on)       Mr. Langford's card, over the game
--
-- Built with the kit's `env`, so Lune draws and checks it off Studio.

local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")

local PropertyView = {}

type RGB = { number }
type Row = { name: string, pay: string?, done: boolean?, now: boolean? }
export type Button = { name: string, text: string, main: boolean?, onTap: () -> () }

local ROW = 16 -- a stop's line on the call

-- A line with its words on the left and its amount on the right.
local function line(kit: any, parent: any, name: string, says: string, pay: string?, o: any): any
	local E = kit.env
	local row = kit.make("Frame", {
		Name = name,
		Size = E.UDim2.new(1, 0, 0, o.tall),
		Position = E.UDim2.fromOffset(0, o.y or 0),
		BackgroundTransparency = 1,
		LayoutOrder = o.order or 0,
		Parent = parent,
	})
	for i, words in { says, pay or false } :: { any } do
		if words then
			kit.text("Min", {
				Name = if i == 1 then "Name" else "Pay",
				Position = E.UDim2.fromScale(if i == 1 then 0 else 0.7, 0),
				Size = E.UDim2.fromScale(if i == 2 then 0.3 elseif pay then 0.7 else 1, 1),
				AutomaticSize = E.Enum.AutomaticSize.None,
				Font = E.Enum.Font[kit.tokens.TEXT[if o.bold or i == 2 then "Title" else "Min"].font],
				TextSize = o.size or 12,
				TextXAlignment = E.Enum.TextXAlignment[if i == 1 then "Left" else "Right"],
				TextWrapped = false,
				TextColor3 = kit.color(o.ink),
				Text = words,
				Parent = row,
			})
		end
	end
	return row
end

-- The stops of a property that's calling, in the call screen's own job card, from `top` down. The total goes
-- `beside` the first stop's pay, or under the stops where that has no room. Returns the card's height. With no
-- `call`, an ordinary customer's: whatever was drawn goes.
function PropertyView.callCard(kit: any, card: any, beside: boolean, top: number, call: any?): number
	local E, C = kit.env, kit.tokens.COLORS
	for _, name in { "Stops", "InAll" } do
		local old = card:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	if not call then
		return top
	end
	local list = kit.make("Frame", {
		Name = "Stops",
		Position = E.UDim2.fromOffset(14, top),
		Size = E.UDim2.new(1, -28, 0, 0),
		BackgroundTransparency = 1,
		Parent = card,
	})
	local y = 0
	for i, row: Row in call.rows do
		line(kit, list, `Stop{i}`, row.name, row.pay, {
			tall = ROW,
			y = y,
			ink = if row.now then C.Gold else C.InkOnDark,
			bold = row.now,
		})
		y += ROW
	end
	if beside then
		kit.text("Body", {
			Name = "InAll",
			AnchorPoint = E.Vector2.new(1, 1),
			Position = E.UDim2.new(1, -14, 0, top - 8),
			Size = E.UDim2.fromOffset(90, 18),
			AutomaticSize = E.Enum.AutomaticSize.None,
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
			TextXAlignment = E.Enum.TextXAlignment.Right,
			TextWrapped = false,
			TextColor3 = kit.color(C.White),
			Text = call.all,
			Parent = card,
		})
	else
		line(kit, list, "All", call.allName, call.allPay, { tall = ROW, y = y, ink = C.White, bold = true })
		y += ROW
	end
	list.Size = E.UDim2.new(1, -28, 0, y)
	return top + y + 10
end

-- At the top of the Grind Line app: the property that waits, or the stop that's under way.
-- m: { face, title, line, rows?, note?, buttons = { Button } }
function PropertyView.card(kit: any, body: any, order: number, m: any): any
	local E, C = kit.env, kit.tokens.COLORS
	local root = kit.make("Frame", {
		Name = "Property",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(C.Shell),
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(kit.tokens.CORNER.Card), kit.padding(12), kit.list(9) })
	local head = kit.make("Frame", {
		Name = "Head",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = root,
	}, { kit.list(10, true) })
	kit.avatar(head, { name = m.face.name, id = m.face.id, portrait = m.face.portrait, size = 40, order = 1 })
	local says = kit.make("Frame", {
		Name = "Says",
		Size = E.UDim2.new(1, -50, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = head,
	}, { kit.list(1) })
	kit.text(
		"Title",
		{ Name = "Title", Text = m.title, TextColor3 = kit.color(C.White), LayoutOrder = 1, Parent = says }
	)
	kit.text(
		"Body",
		{ Name = "Line", Text = m.line, TextColor3 = kit.color(C.Gold), LayoutOrder = 2, Parent = says }
	)
	if m.rows then
		local list = kit.make("Frame", {
			Name = "Stops",
			Size = E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Parent = root,
		}, { kit.list(0) })
		for i, row: Row in m.rows do
			line(kit, list, `Stop{i}`, if row.done then `✓  {row.name}` else row.name, row.pay, {
				tall = 19,
				order = i,
				size = 13,
				ink = if row.done then C.MoneyOnDark else C.InkOnDark,
			})
		end
	end
	if m.note then
		kit.text("Body", {
			Name = "Note",
			Text = m.note,
			TextColor3 = kit.color(C.InkOnDarkMuted),
			LayoutOrder = 3,
			Parent = root,
		})
	end
	if m.buttons and #m.buttons > 0 then
		PropertyView.buttons(kit, root, 4, 44, m.buttons, C.ShellRaised, 92)
	end
	return root
end

-- Buttons beside each other: the main one green, with the room the others leave (`other` px each).
function PropertyView.buttons(
	kit: any,
	parent: any,
	order: number,
	tall: number,
	list: { Button },
	quiet: RGB,
	other: number?,
	size: number?
): any
	local E, C = kit.env, kit.tokens.COLORS
	local gap = 8
	local row = kit.make("Frame", {
		Name = "Buttons",
		Size = E.UDim2.new(1, 0, 0, tall),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.list(gap, true) })
	local light = not Parts.isDark(kit) and quiet ~= C.ShellRaised
	for i, b in list do
		local width = if #list == 1
			then E.UDim.new(1, 0)
			elseif other then (if b.main
				then E.UDim.new(1, -(other + gap) * (#list - 1))
				else E.UDim.new(0, other))
			else E.UDim.new(1 / #list, -math.ceil(gap * (#list - 1) / #list))
		local made = kit.button(row, {
			name = b.name,
			text = b.text,
			variant = "Primary",
			accent = if b.main then C.MoneyInk else quiet,
			width = width,
			order = i,
			onTap = b.onTap,
		}).root
		made.Size = E.UDim2.new(width, E.UDim.new(0, tall))
		made.TextSize = size or 15
		if light and not b.main then
			made.TextColor3 = kit.color(C.Ink)
		end
	end
	return row
end

----------------------------------------------------------------------------------------------------
-- Mr. Langford's card, at his desk. Over the game, not on the phone: the Academy's counter is its model
-- (TrainingController), with his picture and two answers. Sizes are the screen's own pixels.
----------------------------------------------------------------------------------------------------

export type Screen = { width: number, height: number } -- the safe area

PropertyView.SHORT = 400 -- a screen this low has the property beside his words, not under them

function PropertyView.deskSize(screen: Screen): { width: number, beside: boolean, tall: number }
	local short = screen.height < PropertyView.SHORT
	return {
		width = math.min(if short then 620 else 440, screen.width - 24),
		beside = short and screen.width >= 520,
		tall = if short then 44 else 48,
	}
end

-- m: { place, face, quote?, says?, lines? = { string }, note?, property? = { name, rows, allName, allPay },
--   regular? = { on, text, line, onTap }, buttons = { Button }, onClose }
function PropertyView.desk(kit: any, gui: any, screen: Screen, m: any): any
	local E, C = kit.env, kit.tokens.COLORS
	local size = PropertyView.deskSize(screen)
	local small = size.tall < 48
	local HEAD = if small then 52 else 60
	local bold = E.Enum.Font[kit.tokens.TEXT.Title.font]
	local root = kit.make("Frame", {
		Name = "Card",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		Position = E.UDim2.fromScale(0.5, 0.5),
		Size = E.UDim2.fromOffset(size.width, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.page),
		Active = true, -- (a tap on the card is never one on the world behind it)
		Parent = gui,
	}, {
		kit.corner(18),
		kit.make("UIStroke", { Color = kit.color(C.Gold), Thickness = 2 }),
		kit.list(0),
	})

	-- who it is, and the way out
	local head = kit.make("Frame", {
		Name = "Head",
		Size = E.UDim2.new(1, 0, 0, HEAD),
		BackgroundColor3 = kit.color(C.Shell),
		LayoutOrder = 1,
		Parent = root,
	}, { kit.corner(18) })
	kit.make("Frame", { -- (its lower corners are square)
		Name = "Square",
		Position = E.UDim2.new(0, 0, 1, -18),
		Size = E.UDim2.new(1, 0, 0, 18),
		BackgroundColor3 = kit.color(C.Shell),
		Parent = head,
	})
	local face =
		kit.avatar(head, { name = m.face.name, id = m.face.id, portrait = m.face.portrait, size = HEAD - 12 })
	face.Position = E.UDim2.fromOffset(12, 6)
	for i, says in { m.place, m.face.name } do
		kit.text(if i == 1 then "Min" else "Display", {
			Name = if i == 1 then "Place" else "Who",
			Position = E.UDim2.fromOffset(HEAD + 10, if i == 1 then HEAD / 2 - 20 else HEAD / 2 - 4),
			Size = E.UDim2.new(1, -(HEAD + 66), 0, if i == 1 then 16 else 24),
			AutomaticSize = E.Enum.AutomaticSize.None,
			Font = bold,
			TextSize = if i == 1 then 13 else 20,
			TextWrapped = false,
			TextColor3 = kit.color(if i == 1 then C.Gold else C.White),
			Text = says,
			Parent = head,
		})
	end
	local x = kit.make("TextButton", {
		Name = "Close",
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.new(1, -8, 0.5, 0),
		Size = E.UDim2.fromOffset(44, 44),
		BackgroundColor3 = kit.color(C.White),
		BackgroundTransparency = 0.85,
		AutoButtonColor = true,
		Text = "X", -- (the game's font has no ✕)
		Font = bold,
		TextSize = 18,
		TextColor3 = kit.color(C.White),
		Parent = head,
	}, { kit.corner(nil) })
	E.connect(x, "Activated", m.onClose)

	-- what he says and what it means on the left, the property on the right; on a tall screen one under the other
	local beside = size.beside and m.property ~= nil
	local gap = 10
	local body = kit.make("Frame", {
		Name = "Body",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = root,
	}, { kit.padding(if small then 10 else 14, 14), kit.list(gap, beside) })
	if beside then
		body:FindFirstChildOfClass("UIListLayout").VerticalAlignment = E.Enum.VerticalAlignment.Top
	end
	local function column(name: string, order: number, space: number, props: any?): any
		local given: any = {
			Name = name,
			Size = if beside then E.UDim2.new(0.5, -gap / 2, 0, 0) else E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Parent = body,
		}
		for k, v in props or {} do
			given[k] = v
		end
		return kit.make("Frame", given, { kit.list(space) })
	end
	local left = column("Words", 1, 8)
	if m.quote or m.says then
		kit.text("Heading", {
			Name = if m.quote then "Quote" else "Says",
			TextSize = if small then 16 else 18,
			Text = if m.quote then `“{m.quote}”` else m.says,
			LayoutOrder = 1,
			Parent = left,
		})
	end
	for i, says in m.lines or {} do
		kit.text("Body", {
			Name = `Line{i}`,
			TextSize = 15,
			TextColor3 = kit.color(kit.surface.inkMuted),
			Text = says,
			LayoutOrder = 1 + i,
			Parent = left,
		})
	end
	if m.regular then
		local row = kit.make("TextButton", {
			Name = "Regular",
			Size = E.UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = kit.color(kit.surface.card),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = 9,
			Parent = left,
		}, { kit.corner(12), kit.padding(0, 11) })
		kit.edge(row)
		for i, says in { m.regular.text, m.regular.line } do
			kit.text(if i == 1 then "Title" else "Min", {
				Name = if i == 1 then "What" else "HowOften",
				Position = E.UDim2.fromOffset(0, if i == 1 then 6 else 25),
				Size = E.UDim2.new(1, -56, 0, 18),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextWrapped = false,
				TextSize = if i == 1 then 15 else 13,
				TextColor3 = kit.color(if i == 1 then kit.surface.ink else kit.surface.inkMuted),
				Text = says,
				Parent = row,
			})
		end
		Parts.switch(kit, row, m.regular.on)
		E.connect(row, "Activated", m.regular.onTap)
	end
	if m.property then
		local box = column("Property", 2, 0, {
			BackgroundTransparency = 0,
			BackgroundColor3 = kit.color(kit.surface.card),
		})
		kit.corner(12).Parent = box
		kit.padding(8, 12).Parent = box
		kit.edge(box)
		kit.text("Title", {
			Name = "Name",
			TextSize = 17,
			Text = m.property.name,
			LayoutOrder = 0,
			Parent = box,
		})
		for i, row: Row in m.property.rows do
			line(kit, box, `Stop{i}`, if row.done then `✓  {row.name}` else row.name, row.pay, {
				tall = 22,
				order = i,
				size = 15,
				ink = if row.done then C.MoneyInk else kit.surface.inkMuted,
			})
		end
		line(kit, box, "All", m.property.allName, m.property.allPay, {
			tall = 24,
			order = 20,
			size = 16,
			ink = kit.surface.ink,
			bold = true,
		})
	end

	local foot = kit.make("Frame", {
		Name = "Foot",
		Size = E.UDim2.new(1, 0, 0, size.tall + 14),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Parent = root,
	}, { kit.padding(0, 14, 14) })
	PropertyView.buttons(kit, foot, 1, size.tall, m.buttons, kit.surface.divider, nil, 17)
	return root
end

return PropertyView
