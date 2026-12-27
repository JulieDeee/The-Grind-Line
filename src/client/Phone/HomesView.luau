--!strict
-- The home buying pages, drawn (Department 12; approved by Julie on 2026-12-27, "i love the home
-- buying pages!!!"; docs/gameplay/HOME_BUYING_PAGES.md). HomesApp says what's on each page and what
-- a tap does; this only draws it, with the phone's kit in the Home app's brown.
--
--   HomesView.draw(kit, body, size, page, model, on)
--     size: { width = the page's width in design px, tap = a button's height there }
--     on: what each tap does; a page with buttons at its foot lists them in `model.foot`
--   HomesView.foot(kit, place, size, buttons)   the buttons at the foot of a page
--   HomesView.call(kit, screen, size, model, on)   Mr. Lockwood's call, over the whole phone
--
-- A page is one column on the usual phone and two on the bigger one held sideways (WIDE). Nothing
-- here knows a price, a level or a street: every word comes in the model, or from Config/Realty.
-- Built with the kit's `env`, so Lune draws and checks every page off Studio.

local FloorPlan = if script then require(script.Parent.FloorPlan) else (require :: any)("./FloorPlan")
local HomePictures = if script
	then require(script.Parent.HomePictures)
	else (require :: any)("./HomePictures")

local HomesView = {}

type RGB = { number }
-- width: of the page's cards; tap: a button's height; height: what the page shows at once
export type Size = { width: number, tap: number, height: number? }
export type FootButton = { text: string, kind: "Main" | "Other" | "Need" | "Wait", onTap: (() -> ())? }

HomesView.ACCENT = { 146, 64, 14 } -- the Home app's brown
HomesView.WIDE = 330 -- from this width on, two columns

local GAP = 8
local DARK = { 120, 53, 15 } -- the brown for words
-- a small tag's colours: { behind, words }
local TAGS: { [string]: { RGB } } = {
	Good = { { 209, 250, 229 }, { 6, 95, 70 } },
	Short = { { 255, 237, 213 }, { 154, 52, 18 } },
	Mine = { HomesView.ACCENT, { 255, 255, 255 } },
	Plain = { { 226, 231, 237 }, { 81, 98, 122 } },
}
HomesView.TAGS = TAGS

----------------------------------------------------------------------------------------------------
-- Pieces the pages share
----------------------------------------------------------------------------------------------------

local function stack(kit: any, parent: any, order: number, gap: number?, props: any?): any
	local E = kit.env
	local given: { [string]: any } = {
		Name = "Stack",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	}
	for k, v in props or {} do
		given[k] = v
	end
	return kit.make("Frame", given, { kit.list(gap or GAP) })
end

local function sideBySide(kit: any, parent: any, order: number, gap: number, center: boolean?): any
	local E = kit.env
	local row = kit.make("Frame", {
		Name = "Row",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.list(gap, true) })
	if not center then
		row:FindFirstChildOfClass("UIListLayout").VerticalAlignment = E.Enum.VerticalAlignment.Top
	end
	return row
end

-- `count` columns beside each other, or under each other on a narrow page.
local function columns(kit: any, parent: any, order: number, count: number, beside: boolean): { any }
	local E = kit.env
	local holder = if beside then sideBySide(kit, parent, order, GAP) else stack(kit, parent, order, GAP)
	local out = {}
	for i = 1, count do
		local column = stack(kit, holder, i, GAP)
		if beside then
			column.Size = E.UDim2.new(1 / count, -math.ceil(GAP * (count - 1) / count), 0, 0)
		end
		table.insert(out, column)
	end
	return out
end

local function card(kit: any, parent: any, order: number, gap: number?, props: any?): any
	local E = kit.env
	local given: { [string]: any } = {
		Name = "Card",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.card),
		LayoutOrder = order,
		Parent = parent,
	}
	local class = "Frame"
	for k, v in props or {} do
		if k == "class" then
			class = v
		else
			given[k] = v
		end
	end
	if class == "TextButton" then
		given.Text = ""
		given.AutoButtonColor = true
	end
	return kit.make(class, given, { kit.corner(12), kit.padding(10, 11), kit.list(gap or 4) })
end

local function words(kit: any, parent: any, order: number, style: string, says: string, props: any?): any
	local given: { [string]: any } = { Text = says, LayoutOrder = order, Parent = parent }
	for k, v in props or {} do
		given[k] = v
	end
	return kit.text(style, given)
end

local function muted(kit: any, parent: any, order: number, says: string, props: any?): any
	local label = words(kit, parent, order, "Min", says, props)
	label.TextColor3 = kit.color((props and props.ink) or kit.surface.inkMuted)
	return label
end

-- A small heading in capitals over a group.
local function caption(kit: any, parent: any, order: number, says: string): any
	return words(kit, parent, order, "Min", string.upper(says), {
		Name = "Caption",
		Font = kit.env.Enum.Font[kit.tokens.TEXT.Title.font],
		TextColor3 = kit.color(kit.surface.inkMuted),
	})
end

local function tag(kit: any, parent: any, order: number, says: string, look: string): any
	local E = kit.env
	local colors = TAGS[look]
	return kit.text("Min", {
		Name = "Tag",
		Size = E.UDim2.fromOffset(0, 22),
		AutomaticSize = E.Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		BackgroundColor3 = kit.color(colors[1]),
		TextColor3 = kit.color(colors[2]),
		Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
		TextWrapped = false,
		Text = says,
		LayoutOrder = order,
		Parent = parent,
	})
end

local function tagged(kit: any, parent: any, order: number, says: string, look: string): any
	local t = tag(kit, parent, order, says, look)
	kit.corner(nil).Parent = t
	kit.padding(0, 9).Parent = t
	return t
end

-- A button as tall as a finger needs on this page. kind: "Main", "Other", or "Need" (it can't be
-- used, and says why). "Wait": the server is working on it.
local function button(kit: any, parent: any, order: number, tall: number, b: FootButton, width: any?): any
	local E = kit.env
	if b.kind == "Need" or b.kind == "Wait" then
		local colors = if b.kind == "Need" then TAGS.Short else TAGS.Plain
		local label = kit.text("Title", {
			Name = b.kind,
			Size = E.UDim2.new(width or E.UDim.new(1, 0), E.UDim.new(0, tall)),
			AutomaticSize = E.Enum.AutomaticSize.None,
			BackgroundTransparency = 0,
			BackgroundColor3 = kit.color(colors[1]),
			TextColor3 = kit.color(colors[2]),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			Text = b.text,
			LayoutOrder = order,
			Parent = parent,
		})
		kit.corner(12).Parent = label
		return label
	end
	local made = kit.button(parent, {
		name = b.text,
		text = b.text,
		variant = if b.kind == "Main" then "Primary" else "Outline",
		width = width,
		order = order,
		onTap = b.onTap,
	})
	made.root.Size = E.UDim2.new(made.root.Size.X, E.UDim.new(0, tall))
	made.root.TextWrapped = true
	if b.kind ~= "Main" then
		made.root.BackgroundTransparency = 0
		made.root.BackgroundColor3 = kit.color(kit.surface.card)
		made.root.TextColor3 = kit.color(DARK)
	end
	return made.root
end

local function buttons(kit: any, parent: any, order: number, tall: number, list: { FootButton }): any
	local E = kit.env
	local row = sideBySide(kit, parent, order, GAP, true)
	row.Name = "Buttons"
	row.Size = E.UDim2.new(1, 0, 0, tall)
	row.AutomaticSize = E.Enum.AutomaticSize.None
	local share = E.UDim.new(1 / #list, -math.ceil(GAP * (#list - 1) / #list))
	for i, b in list do
		button(kit, row, i, tall, b, share)
	end
	return row
end

-- Somebody's picture beside what they say or are.
local function person(
	kit: any,
	parent: any,
	order: number,
	who: any,
	title: string?,
	line: string?,
	size: number?
): (any, any)
	local E = kit.env
	local holder = card(kit, parent, order, 0, { Name = `Person{who.id}` })
	local row = sideBySide(kit, holder, 1, 10, true)
	local face = size or 40
	kit.avatar(row, { name = who.name, id = who.id, portrait = who.portrait, size = face, order = 1 })
	local lines = stack(kit, row, 2, 2)
	lines.Size = E.UDim2.new(1, -face - 10, 0, 0)
	if title and line then
		words(kit, lines, 1, "Title", title)
		muted(kit, lines, 2, line)
	elseif line then
		words(kit, lines, 1, "Body", line)
	end
	return row, lines
end

local function quote(says: string): string
	return `“{says}”`
end

local function dotted(kit: any, parent: any, order: number, says: string, strong: boolean?): any
	local E = kit.env
	local row = sideBySide(kit, parent, order, 6)
	kit.make("Frame", {
		Name = "Dot",
		Size = E.UDim2.fromOffset(5, 16),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = row,
	}, {
		kit.make("Frame", {
			Position = E.UDim2.fromOffset(0, 6),
			Size = E.UDim2.fromOffset(5, 5),
			BackgroundColor3 = kit.color(HomesView.ACCENT),
		}, { kit.corner(nil) }),
	})
	return words(kit, row, 2, if strong then "Title" else "Body", says, {
		Size = E.UDim2.new(1, -11, 0, 0),
		TextSize = kit.tokens.TEXT.Body.size,
	})
end

-- A home's picture beside its name and lines; under each other on a narrow page if `big`.
local function lead(kit: any, parent: any, order: number, size: Size, home: any, big: boolean): any
	local E = kit.env
	local under = big and size.width < 290 -- (the smallest bigger phone has them side by side as well)
	local holder = if under then stack(kit, parent, order, 6) else sideBySide(kit, parent, order, 11)
	local wide = if not big then 58 elseif size.width < HomesView.WIDE then 110 else 150
	HomePictures.home(kit, holder, {
		kind = home.kind,
		image = home.picture,
		size = if under
			then E.UDim2.new(1, 0, 0, 92)
			else E.UDim2.fromOffset(wide, if big then math.floor(wide * 0.7) else wide),
		order = 1,
		radius = 10,
	})
	local lines = stack(kit, holder, 2, 2)
	if not under then
		lines.Size = E.UDim2.new(1, -wide - 11, 0, 0)
	end
	return lines
end

-- What a page shows at once above the buttons at its foot.
local function over(size: Size): number
	return (size.height or 0) - size.tap - 16
end

HomesView.stack, HomesView.card, HomesView.words, HomesView.muted = stack, card, words, muted
HomesView.button, HomesView.buttons, HomesView.person, HomesView.quote = button, buttons, person, quote

----------------------------------------------------------------------------------------------------
-- Finding a home
----------------------------------------------------------------------------------------------------

local PAGES: { [string]: (kit: any, body: any, size: Size, m: any, on: any) -> () } = {}

-- A home for sale, on Find a Home. The whole card opens it.
local function homeCard(kit: any, parent: any, order: number, high: number, h: any, on: any)
	local E = kit.env
	local root = kit.make("TextButton", {
		Name = `Home{h.id}`,
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.card),
		AutoButtonColor = true,
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(12), kit.list(0) })
	HomePictures.home(kit, root, {
		kind = h.kind,
		image = h.picture,
		size = E.UDim2.new(1, 0, 0, high),
		order = 1,
		radius = 12,
	})
	local lines = stack(kit, root, 2, 2)
	kit.padding(6, 10, 9).Parent = lines
	words(kit, lines, 1, "Title", h.name)
	muted(kit, lines, 2, h.short)
	local row = sideBySide(kit, lines, 3, 6, true)
	words(kit, row, 1, "Title", h.price, {
		Name = "Price",
		Size = E.UDim2.fromOffset(0, 22),
		AutomaticSize = E.Enum.AutomaticSize.X,
		TextWrapped = false,
	})
	tagged(kit, row, 2, h.money, if h.enough then "Good" else "Short")
	E.connect(root, "Activated", function()
		on.openHome(h.id)
	end)
end

PAGES.find = function(kit, body, size, m, on)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	local order = 1
	if m.call then
		-- after a "Not now", or a missed call: he doesn't ring again, he waits here
		local row, lines = person(kit, body, order, m.agent, m.agent.name, m.company)
		if wide then
			lines.Size = E.UDim2.new(1, -50 - 160, 0, 0)
			button(
				kit,
				row,
				3,
				size.tap,
				{ text = m.call, kind = "Main", onTap = on.callAgent },
				E.UDim.new(0, 150)
			)
		else
			button(kit, row.Parent, 2, size.tap, { text = m.call, kind = "Main", onTap = on.callAgent })
			row.Parent:FindFirstChildOfClass("UIListLayout").Padding = E.UDim.new(0, 8)
		end
	else
		person(kit, body, order, m.agent, `{m.agent.name} · {m.company}`, quote(m.agent.says.find))
	end
	for _, section in m.sections do
		caption(kit, body, order + 1, section.title)
		local n = if wide then 2 else 1
		for i = 1, #section.homes, n do
			local cells = columns(kit, body, order + 1 + i, n, wide)
			for k = 1, n do
				if section.homes[i + k - 1] then
					homeCard(kit, cells[k], 1, if wide then 58 else 66, section.homes[i + k - 1], on)
				end
			end
		end
		order += 2 + #section.homes
	end
	if #m.sections == 0 then
		local none = card(kit, body, order + 1)
		words(kit, none, 1, "Title", m.none.title)
		muted(kit, none, 2, m.none.line)
		order += 2
	end
	if #m.later > 0 then
		caption(kit, body, order + 1, "Coming later")
		local cells = columns(kit, body, order + 2, #m.later, wide)
		for i, l in m.later do
			local c = card(kit, cells[i], 1, 2, { Name = "Later" })
			words(kit, c, 1, "Title", `🔒  {l.name}`)
			muted(kit, c, 2, l.line)
		end
	end
end

PAGES.home = function(kit, body, size, m)
	local wide = size.width >= HomesView.WIDE
	local top = lead(kit, body, 1, size, m.home, true)
	words(kit, top, 1, "Heading", m.home.name)
	muted(kit, top, 2, m.where)
	words(kit, top, 3, "Display", m.price, { Name = "Price" })
	muted(kit, top, 4, m.about)
	local half = columns(kit, body, 2, 2, wide)
	if m.plan then
		local c = card(kit, half[1], 1, 6, { Name = "PlanCard" })
		caption(kit, c, 1, "Floor plan")
		local room = (if wide then (size.width - GAP) / 2 else size.width) - 22
		for storey = 0, m.plan.storeys - 1 do
			if m.plan.storeys > 1 then
				muted(kit, c, 2 + storey * 2, `Floor {storey + 1}`)
			end
			FloorPlan.draw(kit, c, { plan = m.plan, storey = storey, width = room, order = 3 + storey * 2 })
		end
	end
	local c = card(kit, half[2], 1, 3, { Name = "Comes" })
	caption(kit, c, 1, "Comes with it")
	for i, line in m.comes do
		dotted(kit, c, 1 + i, line)
	end
	local f = card(kit, half[2], 2, 3, { Name = "Furniture" })
	caption(kit, f, 1, "Your furniture")
	words(kit, f, 2, "Body", "Furniture isn't included.")
	words(kit, f, 3, "Body", m.furniture, {
		Name = "FurnitureCost",
		Font = kit.env.Enum.Font[kit.tokens.TEXT.Title.font],
	})
	if m.fit then
		dotted(kit, f, 4, m.fit, true)
		if m.rest then
			muted(kit, f, 5, "The rest stay where they are.")
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Buying
----------------------------------------------------------------------------------------------------

local function figure(kit: any, parent: any, order: number, label: string, amount: string, good: boolean?)
	local c = stack(kit, parent, order, 0)
	c.Size = kit.env.UDim2.new(1 / 3, 0, 0, 0)
	muted(kit, c, 1, label)
	local n = words(kit, c, 2, "Title", amount, { Name = label })
	if good then
		n.TextColor3 = kit.color(kit.tokens.COLORS.MoneyInk)
	end
end

-- "Trade in" or "Keep both homes": a card with a round mark, the chosen one outlined.
local function choice(kit: any, parent: any, order: number, c: any, onTap: () -> ())
	local E = kit.env
	local root = card(kit, parent, order, 3, { class = "TextButton", Name = c.name })
	kit.make("UIStroke", {
		ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
		Color = kit.color(if c.on then HomesView.ACCENT else kit.surface.divider),
		Thickness = if c.on then 2.5 else 1.5,
		Parent = root,
	})
	local row = sideBySide(kit, root, 1, 7, true)
	kit.make("Frame", {
		Name = "Mark",
		Size = E.UDim2.fromOffset(14, 14),
		BackgroundColor3 = kit.color(if c.on then HomesView.ACCENT else kit.surface.card),
		LayoutOrder = 1,
		Parent = row,
	}, {
		kit.corner(nil),
		kit.make("UIStroke", {
			ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
			Color = kit.color(if c.on then HomesView.ACCENT else kit.surface.inkMuted),
			Thickness = 1.5,
		}),
	})
	words(kit, row, 2, "Title", c.title, { Size = E.UDim2.new(1, -21, 0, 0) })
	muted(kit, root, 2, c.line)
	words(kit, root, 3, "Title", c.pay, { Name = "Pay" })
	tagged(kit, root, 4, c.money, if c.enough then "Good" else "Short")
	E.connect(root, "Activated", onTap)
end

PAGES.buy = function(kit, body, size, m, on)
	local wide = size.width >= HomesView.WIDE
	local c = card(kit, body, 1, 6)
	local top = lead(kit, c, 1, size, m.home, false)
	if m.choices then
		words(kit, top, 1, "Heading", m.home.name)
		muted(kit, top, 2, m.where)
		words(kit, top, 3, "Title", m.price, { Name = "Price" })
		muted(kit, c, 2, m.have)
		local cells = columns(kit, body, 2, #m.choices, wide and #m.choices == 2)
		for i, one in m.choices do
			choice(kit, cells[i], 1, one, function()
				on.choose(one.id)
			end)
		end
	else
		muted(kit, top, 1, "Buy this home?")
		words(kit, top, 2, "Heading", m.home.name)
		muted(kit, top, 3, m.where)
		local row = sideBySide(kit, c, 2, 0)
		figure(kit, row, 1, "Price", m.price)
		figure(kit, row, 2, "You have", m.cash)
		figure(kit, row, 3, if m.enough then "After buying" else "Still to go", m.left, m.enough)
	end
	local last = if m.choices then card(kit, body, 3, 2) else c
	muted(kit, last, 5, `Furniture isn't included. {m.furniture}`, { Name = "FurnitureCost" })
	muted(kit, last, 6, "Yours for good. No rent and no bills, ever.")
end

PAGES.welcome = function(kit, body, size, m)
	local E = kit.env
	local top
	if m.medal then
		-- the First Home medal, just earned, in the home's picture's place
		local across = if size.width >= HomesView.WIDE then 70 else 76
		local row = sideBySide(kit, body, 1, 16, true)
		m.medal.draw(
			kit.make("Frame", {
				Name = "Medal",
				Size = E.UDim2.fromOffset(across, math.ceil(across * 1.25)),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Parent = row,
			}),
			across
		)
		top = stack(kit, row, 2, 2)
		top.Size = E.UDim2.new(1, -across - 16, 0, 0)
	else
		top = lead(kit, body, 1, size, m.home, true)
	end
	caption(kit, top, 1, "Welcome home")
	words(kit, top, 2, "Display", m.home.name)
	muted(kit, top, 3, m.address)
	if m.medal then
		words(kit, top, 4, "Body", m.medal.line, {
			Name = "Earned",
			TextColor3 = kit.color({ 146, 98, 10 }),
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
		})
	end
	person(kit, body, 2, m.agent, nil, quote(m.agent.says.key))
end

PAGES.moving = function(kit, body, size, m, on)
	local wide = size.width >= HomesView.WIDE
	local cells = columns(kit, body, 1, #m.questions, wide)
	for i, q in m.questions do
		local c = card(kit, cells[i], 1, 4, { Name = q.name })
		words(kit, c, 1, "Title", q.title, if wide then { TextSize = 14 } else nil)
		muted(kit, c, 2, q.line)
		if q.done then
			tagged(kit, c, 3, q.done, "Good")
		else
			buttons(kit, c, 3, size.tap, {
				{
					text = "Not now",
					kind = "Other",
					onTap = function()
						on.answer(q.name, false)
					end,
				},
				{
					text = q.yes,
					kind = "Main",
					onTap = function()
						on.answer(q.name, true)
					end,
				},
			})
		end
	end
	muted(kit, body, 2, "You can change both later in the Home app, under My Homes.", {
		TextXAlignment = kit.env.Enum.TextXAlignment.Center,
	})
end

----------------------------------------------------------------------------------------------------
-- The design visit
----------------------------------------------------------------------------------------------------

PAGES.designer = function(kit, body, size, m)
	local _, lines =
		person(kit, body, 1, m.designer, nil, nil, if size.width >= HomesView.WIDE then 72 else 64)
	caption(kit, lines, 1, m.department)
	words(kit, lines, 2, "Heading", m.designer.name)
	words(kit, lines, 3, "Body", quote(m.designer.says.hello))
	local c = card(kit, body, 2)
	words(kit, c, 1, "Body", m.prices)
	muted(kit, c, 2, "Trying anything is free. Nothing is paid until you tap Keep.")
end

PAGES.looks = function(kit, body, size, m, on)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	person(kit, body, 1, m.designer, "Pick a look for your home", m.line, if wide then 34 else nil)
	local cells = columns(kit, body, 2, #m.looks, wide)
	-- (beside each other, the three and the buttons at the foot are all in view)
	local high = if wide then math.clamp(over(size) - 115, 50, 90) else 84
	for i, l in m.looks do
		local root = kit.make("TextButton", {
			Name = `Look{l.id}`,
			Size = E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundColor3 = kit.color(kit.surface.card),
			AutoButtonColor = true,
			Text = "",
			LayoutOrder = 1,
			Parent = cells[i],
		}, { kit.corner(12), kit.list(0) })
		HomePictures.room(kit, root, {
			wall = l.wall,
			floor = l.floor,
			sofa = l.sofa,
			size = E.UDim2.new(1, 0, 0, high),
			high = high,
			order = 1,
			radius = 12,
		})
		local under = stack(kit, root, 2, 1)
		kit.padding(6, 6, 9).Parent = under
		words(kit, under, 1, "Body", l.name, {
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
			TextXAlignment = E.Enum.TextXAlignment.Center,
		})
		muted(kit, under, 2, l.price, { Name = "Price", TextXAlignment = E.Enum.TextXAlignment.Center })
		E.connect(root, "Activated", function()
			on.pickLook(l.id)
		end)
	end
	if m.after then
		buttons(kit, body, 3, size.tap, m.after)
	end
end

-- A look away from home: a picture of each room in it.
PAGES.look = function(kit, body, size, m)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	person(kit, body, 1, m.designer, m.look.name, m.line)
	local n = if wide then 2 else 1
	for i = 1, #m.rooms, n do
		local cells = columns(kit, body, 1 + i, n, wide)
		for k = 1, n do
			local r = m.rooms[i + k - 1]
			if r then
				local c = card(kit, cells[k], 1, 4)
				HomePictures.room(kit, c, {
					wall = r.wall.color,
					floor = r.floor.color,
					kind = r.floor.kind,
					sofa = if r.sofa then m.look.sofa else nil,
					size = E.UDim2.new(1, 0, 0, 84),
					high = 84,
					order = 1,
					radius = 8,
				})
				words(kit, c, 2, "Title", r.name)
				muted(kit, c, 3, `{r.wall.name}, {r.floor.name}`)
			end
		end
	end
end

PAGES.done = function(kit, body, _size, m)
	local E = kit.env
	person(kit, body, 1, m.designer, nil, quote(m.designer.says.done))
	local c = card(kit, body, 2, 5)
	local function line(order: number, label: string, amount: string, total: boolean?)
		local row = sideBySide(kit, c, order, 8)
		words(kit, row, 1, if total then "Title" else "Body", label, { Size = E.UDim2.new(1, -84, 0, 0) })
		words(kit, row, 2, if total then "Title" else "Body", amount, {
			Name = if total then "Total" else "Amount",
			Size = E.UDim2.fromOffset(76, 0),
			TextXAlignment = E.Enum.TextXAlignment.Right,
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
		})
	end
	for i, l in m.lines do
		line(i, l.label, l.amount)
	end
	if #m.lines > 0 then
		kit.make("Frame", {
			Name = "Rule",
			Size = E.UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = kit.color(kit.surface.divider),
			LayoutOrder = 100,
			Parent = c,
		})
		line(101, "You spent", m.total, true)
	else
		words(kit, c, 1, "Body", "You kept everything as it was, and paid nothing.")
	end
end

----------------------------------------------------------------------------------------------------
-- The Home app's own tabs
----------------------------------------------------------------------------------------------------

-- Tabs, or the rooms: one row of equal parts, in rows of three when there are more than four.
function HomesView.segments(
	kit: any,
	parent: any,
	order: number,
	tall: number,
	items: { string },
	on: number,
	onTap: (number) -> ()
)
	local E = kit.env
	local across = if #items > 4 then 3 else #items
	local rows = math.ceil(#items / across)
	local bar = kit.make("Frame", {
		Name = "Segments",
		Size = E.UDim2.new(1, 0, 0, rows * tall + 6),
		BackgroundColor3 = kit.color(kit.surface.divider),
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(12) })
	for i, name in items do
		local column, row = (i - 1) % across, (i - 1) // across
		local b = kit.make("TextButton", {
			Name = name,
			Position = E.UDim2.new(column / across, 3, 0, 3 + row * tall),
			Size = E.UDim2.new(1 / across, -6, 0, tall),
			BackgroundColor3 = kit.color(if i == on then kit.surface.card else kit.surface.divider),
			AutoButtonColor = i ~= on,
			Text = name,
			TextColor3 = kit.color(if i == on then DARK else kit.surface.inkMuted),
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
			TextSize = kit.tokens.TEXT.Body.size,
			TextWrapped = true,
			Parent = bar,
		}, { kit.corner(10) })
		b:SetAttribute("Selected", i == on)
		if i ~= on then
			E.connect(b, "Activated", function()
				onTap(i)
			end)
		end
	end
	return bar
end

-- The colours a wall or a floor can have, four or three across, the one that's there marked.
-- Also in the room panel on the screen (Phone/HomeBars).
function HomesView.chips(
	kit: any,
	parent: any,
	order: number,
	finishes: { any },
	high: number,
	across: number,
	onTap: (string) -> ()
): any
	local E = kit.env
	local gap = 6
	local rows = math.ceil(#finishes / across)
	local grid = kit.make("Frame", {
		Name = "Chips",
		Size = E.UDim2.new(1, 0, 0, rows * high + (rows - 1) * gap),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	})
	for i, f in finishes do
		local column, row = (i - 1) % across, (i - 1) // across
		local c = f.color
		local chip = kit.make("TextButton", {
			Name = f.id,
			Position = E.UDim2.new(column / across, column * gap / across, 0, row * (high + gap)),
			Size = E.UDim2.new(1 / across, -gap * (across - 1) / across, 0, high),
			BackgroundColor3 = kit.color(c),
			AutoButtonColor = true,
			Text = "",
			Parent = grid,
		}, {
			kit.corner(9),
			kit.make("UIStroke", {
				ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
				Color = kit.color(if f.on then HomesView.ACCENT else { 200, 206, 214 }),
				Thickness = if f.on then 3 else 1,
			}),
		})
		chip:SetAttribute("Selected", f.on == true)
		if f.kind ~= "Paint" then
			HomePictures.lines(kit, chip, c, f.kind, high, 11)
		end
		if f.on then
			local bright = 0.3 * c[1] + 0.59 * c[2] + 0.11 * c[3] > 140
			kit.text("Heading", {
				Name = "On",
				Size = E.UDim2.fromScale(1, 1),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextXAlignment = E.Enum.TextXAlignment.Center,
				TextColor3 = kit.color(if bright then kit.tokens.COLORS.Ink else kit.tokens.COLORS.White),
				Text = "✓",
				ZIndex = 2,
				Parent = chip,
			})
		end
		E.connect(chip, "Activated", function()
			onTap(f.id)
		end)
	end
	return grid
end

-- Furniture places, or decorations: the plan with numbers and the same numbers with their names.
function HomesView.places(kit: any, body: any, order: number, size: Size, m: any, on: any)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	local half = columns(kit, body, order, 2, wide)
	local c = card(kit, half[1], 1, 6, { Name = "PlacesPlan" })
	caption(kit, c, 1, m.title)
	local room = (if wide then (size.width - GAP) / 2 else size.width) - 22
	local n = 1
	for i, storey in m.storeys do
		if #m.storeys > 1 then
			muted(kit, c, i * 2, `Floor {storey.storey + 1}`)
		end
		FloorPlan.draw(kit, c, {
			plan = m.plan,
			storey = storey.storey,
			width = room,
			order = i * 2 + 1,
			places = storey.places,
			first = n,
			filled = m.filled,
			onTap = on.openPlace,
		})
		n += #storey.places
	end
	local names = stack(kit, half[2], 1, 4, { Name = "PlaceNames" })
	n = 0
	for _, storey in m.storeys do
		for _, p in storey.places do
			n += 1
			local mine = m.filled(p.id)
			local b = kit.make("TextButton", {
				Name = `Place{p.id}`,
				Size = E.UDim2.new(1, 0, 0, size.tap),
				BackgroundColor3 = kit.color(kit.surface.card),
				AutoButtonColor = true,
				Text = "",
				LayoutOrder = n,
				Parent = names,
			}, { kit.corner(9) })
			FloorPlan.number(kit, b, n, mine, 21, { Position = E.UDim2.new(0, 18, 0.5, 0) })
			kit.text("Body", {
				Name = "Name",
				Position = E.UDim2.fromOffset(36, 0),
				Size = E.UDim2.new(1, -40, 1, 0),
				AutomaticSize = E.Enum.AutomaticSize.None,
				Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
				Text = p.name,
				Parent = b,
			})
			E.connect(b, "Activated", function()
				on.openPlace(p.id)
			end)
		end
	end
end

PAGES.rooms = function(kit, body, size, m, on)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	if #m.rooms > 0 and not (wide and m.trying) then
		local names = {}
		for i, r in m.rooms do
			names[i] = r.name
		end
		HomesView.segments(kit, body, 2, size.tap - 6, names, m.room, on.pickRoom)
	end
	if m.trying then
		-- away from home, a colour that's being tried shows as a picture
		local c = card(kit, body, 3, 5, { Name = "Trying" })
		local high = if wide then math.clamp(over(size) - 54, 60, 130) else 92
		HomePictures.room(kit, c, {
			wall = m.trying.wall.color,
			floor = m.trying.floor.color,
			kind = m.trying.floor.kind,
			size = E.UDim2.new(1, 0, 0, high),
			high = high,
			order = 1,
			radius = 8,
		})
		muted(kit, c, 2, m.trying.line)
	end
	local half = if m.walls then columns(kit, body, 4, 2, wide) else {}
	for i, g in if m.walls then { m.walls, m.floor } else {} do
		local c = card(kit, half[i], 1, 7, { Name = g.group })
		caption(kit, c, 1, `{g.title} · {g.now}`)
		HomesView.chips(kit, c, 2, g.finishes, size.tap, if g.group == "Walls" then 4 else 3, function(id)
			on.try(g.group, id)
		end)
		muted(kit, c, 3, g.price)
	end
	if m.places then
		HomesView.places(kit, body, 5, size, m.places, on)
	end
	if m.costa then
		-- a whole look at once, with Ms. Costa, whenever they like
		local root = card(kit, body, 6, 0, { class = "TextButton", Name = "PickALook" })
		local row = sideBySide(kit, root, 1, 10, true)
		kit.avatar(
			row,
			{ name = m.costa.name, id = m.costa.id, portrait = m.costa.portrait, size = 40, order = 1 }
		)
		local lines = stack(kit, row, 2, 2)
		lines.Size = E.UDim2.new(1, -80, 0, 0)
		words(kit, lines, 1, "Title", "Pick a look")
		muted(kit, lines, 2, `Do the whole home at once with {m.costa.name}`)
		words(kit, row, 3, "Display", "›", {
			Size = E.UDim2.fromOffset(20, 26),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextColor3 = kit.color(kit.surface.inkMuted),
			TextXAlignment = E.Enum.TextXAlignment.Center,
		})
		E.connect(root, "Activated", on.pickALook)
	end
	if m.restore then
		local c = card(kit, body, 7, 6, { Name = "Restore" })
		words(kit, c, 1, "Title", m.restore.title)
		muted(kit, c, 2, m.restore.line)
		buttons(kit, c, 3, size.tap, { { text = m.restore.button, kind = "Other", onTap = on.restore } })
	end
	muted(kit, body, 8, "It's yours for good, with no upkeep. It never changes jobs, pay or XP.")
end

-- The decorations of a home: what they are, then the places.
PAGES.decorations = function(kit, body, size, m, on)
	muted(kit, body, 2, m.line)
	if m.places then
		HomesView.places(kit, body, 3, size, m.places, on)
	else
		words(kit, card(kit, body, 3), 1, "Body", m.none, { Name = "None" })
	end
end

-- One place: what stands there now, and every piece for it, the player's own first. Each piece says
-- where it stands or what it costs, and its button what a tap does.
PAGES.place = function(kit, body, size, m, on)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	local head = card(kit, body, 1, 5, { Name = "Now" })
	words(kit, head, 1, "Heading", m.name)
	muted(kit, head, 2, m.where)
	local row = sideBySide(kit, head, 3, 8, true)
	words(
		kit,
		row,
		1,
		"Title",
		m.now,
		{ Name = "Standing", Size = E.UDim2.new(if m.away then 0.6 else 1, -8, 0, 0) }
	)
	if m.away then
		button(
			kit,
			row,
			2,
			size.tap,
			{ text = m.away, kind = "Other", onTap = on.putAway },
			E.UDim.new(0.4, 0)
		)
	end
	caption(kit, body, 2, "Pieces for this place")
	local n = if wide then 2 else 1
	for i = 1, #m.pieces, n do
		local cells = columns(kit, body, 2 + i, n, wide)
		for k = 1, n do
			local p = m.pieces[i + k - 1]
			if p then
				local c = card(kit, cells[k], 1, 5, { Name = `Piece{p.id}` })
				if p.picture then
					local place = kit.make("Frame", {
						Name = "Picture",
						Size = E.UDim2.new(1, 0, 0, 104),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						Parent = c,
					})
					p.picture(place)
				end
				words(kit, c, 2, "Title", p.name)
				tagged(kit, c, 3, p.tag, p.look)
				if #p.buttons > 0 then
					buttons(kit, c, 4, size.tap, p.buttons)
				end
			end
		end
	end
end

-- One of the player's homes, on My Homes.
local function ownCard(kit: any, parent: any, order: number, size: Size, h: any, on: any)
	local E = kit.env
	local wide = size.width >= HomesView.WIDE
	local root = card(kit, parent, order, 7, { Name = `Own{h.id}` })
	local row = sideBySide(kit, root, 1, 10, wide)
	local side = if wide then 78 else 52
	HomePictures.home(kit, row, {
		kind = h.kind,
		image = h.picture,
		size = E.UDim2.fromOffset(side, side),
		order = 1,
		radius = 10,
	})
	local lines = stack(kit, row, 2, 3)
	lines.Size = E.UDim2.new(1, -side - 10, 0, 0)
	local look = if h.here then "Mine" else "Plain"
	if wide then
		-- the tag beside the name, and the buttons beside the picture
		local name = sideBySide(kit, lines, 1, 8, true)
		words(kit, name, 1, "Title", h.name, {
			Size = E.UDim2.fromOffset(0, 22),
			AutomaticSize = E.Enum.AutomaticSize.X,
			TextWrapped = false,
		})
		tagged(kit, name, 2, h.tag, look)
		muted(kit, lines, 2, h.where)
	else
		words(kit, lines, 1, "Title", h.name)
		muted(kit, lines, 2, h.where)
		tagged(kit, lines, 3, h.tag, look)
	end
	local list: { FootButton } = {}
	if h.go then
		table.insert(list, {
			text = h.go,
			kind = "Other",
			onTap = function()
				on.goThere(h.id)
			end,
		})
	end
	if not h.here then
		table.insert(list, {
			text = "Live here",
			kind = "Other",
			onTap = function()
				on.liveHere(h.id)
			end,
		})
	end
	table.insert(list, {
		text = "Decorate",
		kind = if h.here then "Main" else "Other",
		onTap = function()
			on.decorate(h.id)
		end,
	})
	if wide then
		buttons(kit, lines, 4, size.tap, list)
	else
		buttons(kit, root, 2, size.tap, list)
	end
end

PAGES.mine = function(kit, body, size, m, on)
	local E = kit.env
	for i, h in m.homes do
		ownCard(kit, body, 1 + i, size, h, on)
	end
	if m.find then
		local root = card(kit, body, 100, 0, { class = "TextButton", Name = "FindAHome" })
		local row = sideBySide(kit, root, 1, 10, true)
		kit.avatar(row, {
			name = m.find.agent.name,
			id = m.find.agent.id,
			portrait = m.find.agent.portrait,
			size = 40,
			order = 1,
		})
		local lines = stack(kit, row, 2, 2)
		lines.Size = E.UDim2.new(1, -80, 0, 0)
		words(kit, lines, 1, "Title", "Find a Home")
		muted(kit, lines, 2, m.find.line)
		words(kit, row, 3, "Display", "›", {
			Size = E.UDim2.fromOffset(20, 26),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextColor3 = kit.color(kit.surface.inkMuted),
			TextXAlignment = E.Enum.TextXAlignment.Center,
		})
		E.connect(root, "Activated", on.find)
	end
end

----------------------------------------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------------------------------------

function HomesView.has(page: string): boolean
	return PAGES[page] ~= nil
end

function HomesView.draw(kit: any, body: any, size: Size, page: string, model: any, on: any)
	PAGES[page](kit, body, size, model, on)
end

-- The buttons at a page's foot. Two beside each other on a narrow phone have the money on a line of its own.
function HomesView.foot(kit: any, place: any, size: Size, list: { FootButton })
	local row = buttons(kit, place, 1, size.tap, list)
	if #list > 1 and size.width < HomesView.WIDE then
		for _, b in row:GetChildren() do
			if b:IsA("GuiObject") then
				b.Text = string.gsub(string.gsub(b.Text, " · %$", "\n$"), "need %$", "need\n$")
			end
		end
	end
end

-- Mr. Lockwood's call, over the phone's whole screen, laid out as a customer's call is. `size`: the
-- screen's. Returns the page, and what moves on it while it rings (`t`: seconds so far).
function HomesView.call(
	kit: any,
	screen: any,
	size: { width: number, height: number },
	m: any,
	on: any
): (any, (number) -> ())
	local E = kit.env
	local C = kit.tokens.COLORS
	local wide = size.width >= 400 -- the bigger sideways phone: three columns
	local short = size.height < 536
	local least = size.height < 220 -- (the smallest of those)
	-- the three columns: him, what he offers, and the two answers beside each other
	local round = if wide and size.width < 480 then 58 else 64
	local visitAt = if wide then size.width - math.max(size.width * 0.08, round / 2 + 12) else 0
	local notNowAt = visitAt - math.max(size.width * 0.13, round + 12)
	local offerAt = size.width * (if least then 0.33 else 0.35)
	local root = kit.make("Frame", {
		Name = "RealtyCall",
		Size = E.UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = screen,
	})
	local function lines(name: string, x: number, w: number, y: number, side: number): any
		local s = stack(kit, root, 1, 4, {
			Name = name,
			Position = E.UDim2.fromOffset(x, y),
			Size = E.UDim2.fromOffset(w, 0),
		})
		s:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = E.Enum.HorizontalAlignment.Center
		kit.padding(0, side).Parent = s
		return s
	end
	local function say(parent: any, order: number, name: string, style: string, what: string, ink: RGB): any
		local label = words(kit, parent, order, style, what, {
			Name = name,
			TextXAlignment = E.Enum.TextXAlignment.Center,
		})
		label.TextColor3 = kit.color(ink)
		return label
	end
	local bold = E.Enum.Font[kit.tokens.TEXT.Title.font]

	local who = lines(
		"Who",
		0,
		if wide then offerAt else size.width,
		if least then 26 else 40,
		if wide then 8 else 16
	)
	say(who, 1, "Label", "Min", m.title, C.Money).Font = bold
	local face = if wide then 64 elseif short then 68 else 96
	local photo = kit.make("Frame", {
		Name = "Portrait",
		Size = E.UDim2.fromOffset(face + 10, face + 10),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = who,
	})
	local rings = {}
	for i = 1, 2 do
		local ring = kit.make("Frame", {
			Name = "Ring",
			AnchorPoint = E.Vector2.new(0.5, 0.5),
			Position = E.UDim2.fromScale(0.5, 0.5),
			Size = E.UDim2.fromOffset(face, face),
			BackgroundTransparency = 1,
			Parent = photo,
		}, { kit.corner(nil) })
		rings[i] = kit.make("UIStroke", {
			Color = kit.color(C.Money),
			Thickness = 2,
			Transparency = 1,
			Parent = ring,
		})
	end
	local portrait = kit.avatar(photo, {
		name = m.agent.name,
		id = m.agent.id,
		portrait = m.agent.portrait,
		size = face,
	})
	portrait.AnchorPoint = E.Vector2.new(0.5, 0.5)
	portrait.Position = E.UDim2.fromScale(0.5, 0.5)
	say(who, 3, "Caller", if least then "Heading" else "Display", m.agent.name, C.White)
	say(who, 4, "Place", "Body", m.place, C.InkOnDarkMuted)

	local offer = if wide
		then lines("Offer", offerAt, notNowAt - round / 2 - 8 - offerAt, if least then 28 else 44, 6)
		else who
	local quoted = say(offer, 5, "Quote", "Body", quote(m.line), C.InkOnDark)
	kit.padding(4, if wide then 0 else 8, 6).Parent = quoted
	local money = kit.make("Frame", {
		Name = "Money",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(C.White),
		BackgroundTransparency = 0.9,
		LayoutOrder = 6,
		Parent = offer,
	}, {
		kit.corner(16),
		if least then kit.padding(7, 9) else kit.padding(9, 14),
		kit.list(1),
		kit.make("UIStroke", { Color = kit.color(C.White), Transparency = 0.8, Thickness = 1 }),
	})
	words(
		kit,
		money,
		1,
		if least then "Title" else "Heading",
		m.from,
		{ Name = "From", TextColor3 = kit.color(C.Gold) }
	)
	words(kit, money, 2, "Body", m.have, { Name = "Have", TextColor3 = kit.color(C.InkOnDark) })

	local foot = if wide then 30 elseif short then 26 else 40
	local function answer(name: string, x: number, fill: RGB, says: string, onTap: () -> ()): any
		local holder = kit.make("Frame", {
			Name = name,
			AnchorPoint = E.Vector2.new(0.5, 1),
			Position = E.UDim2.new(0, x, 1, -foot),
			Size = E.UDim2.fromOffset(round + 12, round + 28),
			BackgroundTransparency = 1,
			Parent = root,
		})
		local b = kit.make("TextButton", {
			Name = "Button",
			AnchorPoint = E.Vector2.new(0.5, 0),
			Position = E.UDim2.fromScale(0.5, 0),
			Size = E.UDim2.fromOffset(round, round),
			BackgroundColor3 = kit.color(fill),
			AutoButtonColor = true,
			Font = bold,
			Text = if name == "Visit" then "📞" else "",
			TextColor3 = kit.color(C.White),
			TextSize = 26,
			Parent = holder,
		}, { kit.corner(nil) })
		if name ~= "Visit" then
			-- an X from two bars (the font has no such letter)
			for _, angle in { 45, -45 } do
				kit.make("Frame", {
					AnchorPoint = E.Vector2.new(0.5, 0.5),
					Position = E.UDim2.fromScale(0.5, 0.5),
					Size = E.UDim2.fromOffset(26, 4),
					Rotation = angle,
					BackgroundColor3 = kit.color(C.White),
					Parent = b,
				}, { kit.corner(2) })
			end
		end
		kit.text("Body", {
			Name = "Says",
			Position = E.UDim2.fromOffset(0, round + 6),
			Size = E.UDim2.new(1, 0, 0, 18),
			AutomaticSize = E.Enum.AutomaticSize.None,
			Font = bold,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextWrapped = false,
			TextColor3 = kit.color(C.White),
			Text = says,
			Parent = holder,
		})
		E.connect(b, "Activated", onTap)
		return b
	end
	answer("NotNow", if wide then notNowAt else size.width * 0.27, { 71, 85, 105 }, "Not now", on.notNow)
	local visit = answer("Visit", if wide then visitAt else size.width * 0.73, C.Money, m.yes, on.visit)

	return root,
		function(t: number)
			for i, stroke in rings do
				local p = (t / 1.6 + (i - 1) * 0.5) % 1
				local s = face * (1 + 0.45 * p)
				stroke.Parent.Size = E.UDim2.fromOffset(s, s)
				stroke.Transparency = 0.3 + 0.7 * p
			end
			visit.Rotation = if t % 1.2 < 0.5 then math.sin(t * 20) * 10 else 0
		end
end

return HomesView
