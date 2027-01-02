--!strict
-- (Level 17, off; Department 12) A company's pages, drawn: the Business app, the cards at the desks and at the
-- unit's door, and the license. Julie approved the pages "so far" on 2026-12-31 (docs/world/APPROVALS_2026-12-31.md,
-- item 16) and looks again in the game before they open. Controllers/BusinessApp says what's on each and what a tap
-- does. `team`, `employee` and `hire` are Level 18's (off as well): the server says when there's a team.
--
--   BusinessView.draw(kit, body, size, page, model)     a page of the Business app
--   BusinessView.desk(kit, gui, screen, page, model)    a card over the game: registration, paying, the unit's door
--   BusinessView.license(kit, gui, screen, model)       the license, on the course certificate's paper
--
-- The words are Department 05's (Util/CompanyPages). Mr. Langford's call is Phone/CallPage's, and the contracts
-- desk's card Phone/PropertyView's.
-- No price, level or name is written here: every one comes in the model.
-- Built with the kit's `env`, so Lune draws and checks it off Studio.

local CertificateLayout = if script
	then (require :: any)((game :: any):GetService("ReplicatedStorage").Shared.Util.CertificateLayout)
	else (require :: any)("../../shared/Util/CertificateLayout")
local FaceView = if script then require(script.Parent.FaceView) else (require :: any)("./FaceView")
local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")
local PropertyView = if script
	then require(script.Parent.PropertyView)
	else (require :: any)("./PropertyView")

local BusinessView = {}

type RGB = { number }
export type Size = { width: number, tap: number, height: number? }
-- kind: "Main" (green), "Other" (quiet), "Need" (it can't be used, and says why), "Wait" (the server's answering)
export type Button = { name: string, text: string, kind: string, onTap: (() -> ())? }

BusinessView.ACCENT = { 30, 58, 95 } -- the app's navy
BusinessView.WIDE = 330 -- from this width on, two columns (as the home pages)

local GAP = 8
-- the sign over the unit's door, as in the building's approved drawing (picture 50)
local BRONZE = { { 116, 90, 56 }, { 84, 63, 38 } }
local SIGN_INK = { 247, 237, 214 }
local NEED = { { 255, 237, 213 }, { 154, 52, 18 } }
local WAIT = { { 226, 232, 240 }, { 71, 85, 105 } }
-- the course certificate's own colours
local PAPER = {
	Paper = { 249, 239, 220 },
	Border = { 24, 50, 110 },
	Ink = { 20, 38, 74 },
	Soft = { 74, 68, 54 },
	InkGold = { 128, 88, 14 },
	Gold = { 199, 154, 58 },
	Line = { 141, 134, 116 },
}
-- and its letters; the owner signs
local LETTERS, PEN = "Merriweather", "Fondamento"

local function nothing() end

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

local function side(kit: any, parent: any, order: number, gap: number, top: boolean?): any
	local E = kit.env
	local row = kit.make("Frame", {
		Name = "Row",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.list(gap, true) })
	if top then
		row:FindFirstChildOfClass("UIListLayout").VerticalAlignment = E.Enum.VerticalAlignment.Top
	end
	return row
end

local function columns(
	kit: any,
	parent: any,
	order: number,
	count: number,
	beside: boolean,
	gap: number?
): { any }
	local E = kit.env
	local space = gap or GAP
	local holder = if beside then side(kit, parent, order, space, true) else stack(kit, parent, order, space)
	local out = {}
	for i = 1, count do
		local column = stack(kit, holder, i, math.min(space, GAP))
		if beside then
			column.Size = E.UDim2.new(1 / count, -math.ceil(space * (count - 1) / count), 0, 0)
		end
		table.insert(out, column)
	end
	return out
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

local function caption(kit: any, parent: any, order: number, says: string): any
	return muted(kit, parent, order, string.upper(says), {
		Name = "Caption",
		Font = kit.env.Enum.Font[kit.tokens.TEXT.Title.font],
	})
end

-- Somebody's round picture. An employee has no portrait: they're one of the townspeople, so it's their own head, live.
local function avatar(kit: any, parent: any, face: any, size: number, order: number): any
	local made = kit.avatar(
		parent,
		{ name = face.name, id = face.id, portrait = face.portrait, size = size, order = order }
	)
	if face.look then
		FaceView.put(made, face.look)
	end
	return made
end

-- (with `onTap`, all of it is one button)
local function card(
	kit: any,
	parent: any,
	order: number,
	gap: number?,
	name: string?,
	onTap: (() -> ())?
): any
	local E = kit.env
	local root = kit.make(if onTap then "TextButton" else "Frame", {
		Name = name or "Card",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.card),
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(12), kit.padding(10, 12), kit.list(gap or 4) })
	if onTap then
		root.AutoButtonColor = false
		root.Text = ""
		E.connect(root, "Activated", onTap)
	end
	return root
end

local function buttons(
	kit: any,
	parent: any,
	order: number,
	tall: number,
	list: { Button },
	size: number?
): any
	local E, C = kit.env, kit.tokens.COLORS
	local row = kit.make("Frame", {
		Name = "Buttons",
		Size = E.UDim2.new(1, 0, 0, tall),
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.list(GAP, true) })
	for i, b in list do
		-- (the main one, or its reason, has twice the other's room)
		local share = if #list == 1 then 1 elseif b.kind == "Other" then 0.36 else 0.64
		local width = E.UDim.new(share, if #list == 1 then 0 else -GAP / 2)
		if b.kind == "Need" or b.kind == "Wait" then
			local look = if b.kind == "Need" then NEED else WAIT
			kit.text("Title", {
				Name = b.name,
				Size = E.UDim2.new(width, E.UDim.new(0, tall)),
				AutomaticSize = E.Enum.AutomaticSize.None,
				BackgroundTransparency = 0,
				BackgroundColor3 = kit.color(look[1]),
				TextColor3 = kit.color(look[2]),
				TextXAlignment = E.Enum.TextXAlignment.Center,
				TextSize = size or 15,
				Text = b.text,
				LayoutOrder = i,
				Parent = row,
			})
			kit.corner(12).Parent = row:FindFirstChild(b.name)
		else
			local main = b.kind == "Main"
			local made = kit.button(row, {
				name = b.name,
				text = b.text,
				variant = "Primary",
				accent = if main then C.MoneyInk else kit.surface.divider,
				width = width,
				order = i,
				onTap = b.onTap or nothing,
			}).root
			made.Size = E.UDim2.new(width, E.UDim.new(0, tall))
			made.TextSize = size or 15
			made.TextWrapped = true
			if not main then
				made.TextColor3 = kit.color(C.Ink)
			end
		end
	end
	return row
end

-- About how wide a name is, in points (the game measures it): twenty of the widest letters have to fit too.
local function roughly(name: string, size: number): number
	local wide = 0
	for letter in string.gmatch(name, ".") do
		wide += if string.find("WMwm@&", letter, 1, true)
			then 1.05
			elseif string.find(letter, "[%u%d]") then 0.72
			elseif letter == " " then 0.28
			else 0.58
	end
	return wide * size
end

-- The company's name as it stands over its door. A long name takes a second line; none is ever cut.
function BusinessView.sign(kit: any, parent: any, order: number, name: string, o: any): any
	local E = kit.env
	local root = kit.make("Frame", {
		Name = "Sign",
		Size = E.UDim2.new(1, 0, 0, o.tall),
		BackgroundColor3 = kit.color({ 255, 255, 255 }),
		LayoutOrder = order,
		Parent = parent,
	}, {
		kit.corner(6),
		kit.make("UIGradient", {
			Name = "Glow",
			Rotation = 90,
			Color = E.ColorSequence.new(kit.color(BRONZE[1]), kit.color(BRONZE[2])),
		}),
		kit.make("UIStroke", { Color = kit.color({ 58, 43, 26 }), Thickness = 1.5 }),
	})
	-- (small ones to the widest letters there are: 20 of them fit on two lines)
	kit.text("Display", {
		Name = "Name",
		Position = E.UDim2.fromOffset(8, 0),
		Size = E.UDim2.new(1, -16, 1, 0),
		AutomaticSize = E.Enum.AutomaticSize.None,
		Font = E.Enum.Font[kit.tokens.TEXT.Hero.font],
		TextXAlignment = E.Enum.TextXAlignment.Center,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextSize = o.size,
		TextColor3 = kit.color(if o.empty then { 196, 172, 134 } else SIGN_INK),
		Text = string.upper(name),
		Parent = root,
	})
	return root
end

-- A row that opens something: its words on the left, an arrow on the right. It grows with its words.
local function opens(
	kit: any,
	parent: any,
	order: number,
	name: string,
	what: string,
	line: string?,
	onTap: (() -> ())?
)
	local E = kit.env
	local root = kit.make("TextButton", {
		Name = name,
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, { kit.padding(if line then 7 else 11, 12), kit.list(8, true) })
	local lines = stack(kit, root, 1, 1)
	lines.Size = E.UDim2.new(1, -20, 0, 0)
	words(kit, lines, 1, "Title", what)
	if line then
		muted(kit, lines, 2, line)
	end
	if onTap then
		words(kit, root, 2, "Heading", "›", {
			Name = "Arrow",
			Size = E.UDim2.fromOffset(12, 0),
			TextXAlignment = E.Enum.TextXAlignment.Right,
			TextColor3 = kit.color(kit.surface.inkMuted),
		})
	end
	E.connect(root, "Activated", onTap or nothing)
	return root
end

-- Rows in one white card, a thin line between them.
local function rows(kit: any, parent: any, order: number, list: { any })
	local panel = Parts.panel(kit, parent, "Rows", order)
	kit.list(0).Parent = panel
	for i, r in list do
		if i > 1 then
			Parts.divider(kit, panel, i * 2 - 1)
		end
		opens(kit, panel, i * 2, r.name, r.what, r.line, r.onTap)
	end
	return panel
end

-- Two or three names in one bar, the open one white (as the Home app's).
local function segments(
	kit: any,
	parent: any,
	order: number,
	tall: number,
	items: { string },
	on: number,
	onTap: ((i: number) -> ())?
)
	local E = kit.env
	local bar = kit.make("Frame", {
		Name = "Segments",
		Size = E.UDim2.new(1, 0, 0, tall + 6),
		BackgroundColor3 = kit.color(kit.surface.divider),
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(12) })
	for i, name in items do
		local b = kit.make("TextButton", {
			Name = name,
			Position = E.UDim2.new((i - 1) / #items, 3, 0, 3),
			Size = E.UDim2.new(1 / #items, -6, 0, tall),
			BackgroundColor3 = kit.color(if i == on then kit.surface.card else kit.surface.divider),
			AutoButtonColor = i ~= on,
			Text = name,
			TextColor3 = kit.color(if i == on then kit.surface.ink else kit.surface.inkMuted),
			Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
			TextSize = 13,
			Parent = bar,
		}, { kit.corner(10) })
		E.connect(b, "Activated", function()
			if onTap and i ~= on then
				onTap(i)
			end
		end)
	end
	return bar
end

-- The three dots of the jobs to the next visit, the finished ones gold.
local function dots(kit: any, parent: any, order: number, done: number, of: number, says: string)
	local E, C = kit.env, kit.tokens.COLORS
	local row = side(kit, parent, order, 6)
	row.Name = "Dots"
	for i = 1, of do
		kit.make("Frame", {
			Name = `Dot{i}`,
			Size = E.UDim2.fromOffset(12, 12),
			BackgroundColor3 = kit.color(if i <= done then C.Gold else C.ShellRaised),
			LayoutOrder = i,
			Parent = row,
		}, { kit.corner(nil), kit.make("UIStroke", { Color = kit.color(C.Gold), Thickness = 1.5 }) })
	end
	words(kit, row, of + 1, "Body", says, {
		Name = "Jobs",
		Size = E.UDim2.new(1, -of * 18, 0, 0),
		TextColor3 = kit.color(C.InkOnDark),
	})
end

----------------------------------------------------------------------------------------------------
-- The Business app
----------------------------------------------------------------------------------------------------

local PAGES: { [string]: (kit: any, body: any, size: Size, m: any) -> () } = {}

local function tabs(kit: any, body: any, size: Size, m: any)
	segments(kit, body, 0, math.max(36, size.tap - 8), m.tabs, m.on, m.onTab)
end

-- A navy card like PropertyView's, for a step that has nobody's picture.
local function step(kit: any, parent: any, order: number, m: any): any
	local E, C = kit.env, kit.tokens.COLORS
	local root = kit.make("Frame", {
		Name = "Next",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(C.Shell),
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(kit.tokens.CORNER.Card), kit.padding(12), kit.list(9) })
	words(kit, root, 1, "Title", m.title, { TextColor3 = kit.color(C.White) })
	if m.line then
		words(kit, root, 2, "Body", m.line, { TextColor3 = kit.color(C.InkOnDark) })
	end
	if m.note then
		words(kit, root, 3, "Body", m.note, { Name = "Note", TextColor3 = kit.color(C.InkOnDark) })
	end
	return root
end

-- A contract, or the next thing to do: its card, and either its buttons or, in their place, what it waits for.
local function contract(kit: any, parent: any, order: number, c: any)
	local E, C = kit.env, kit.tokens.COLORS
	local root = if c.face
		then PropertyView.card(
			kit,
			parent,
			order,
			{ face = c.face, title = c.title, line = c.line, rows = c.rows, note = c.note }
		)
		else step(kit, parent, order, c)
	if c.waits then
		local box = kit.make("Frame", {
			Name = "Waits",
			Size = E.UDim2.new(1, 0, 0, 44),
			BackgroundColor3 = kit.color(C.ShellRaised),
			LayoutOrder = 4,
			Parent = root,
		}, { kit.corner(12), kit.padding(0, 12) })
		dots(kit, box, 1, c.waits.done, c.waits.of, c.waits.says)
		box:FindFirstChild("Dots").Size = E.UDim2.fromScale(1, 1)
		box:FindFirstChild("Dots").AutomaticSize = E.Enum.AutomaticSize.None
	end
	if c.buttons and #c.buttons > 0 then
		local list = {}
		for _, b in c.buttons do
			table.insert(
				list,
				{ name = b.name, text = b.text, main = b.kind == "Main", onTap = b.onTap or nothing }
			)
		end
		PropertyView.buttons(kit, root, 4, 44, list, C.ShellRaised, 92)
	end
	return root
end

-- Somebody's picture with two lines beside it, in a white card; with an arrow when it opens something.
local function person(kit: any, parent: any, order: number, p: any)
	local E = kit.env
	local c = kit.make("TextButton", {
		Name = "Person",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.card),
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(12), kit.padding(10, 12) })
	local row = side(kit, c, 1, 10)
	avatar(kit, row, p.face, 40, 1)
	local lines = stack(kit, row, 2, 1)
	lines.Size = E.UDim2.new(1, if p.opens then -70 else -50, 0, 0)
	words(kit, lines, 1, "Title", p.title)
	if p.line then
		muted(kit, lines, 2, p.line)
	end
	if p.opens then
		words(kit, row, 3, "Heading", "›", {
			Name = "Arrow",
			Size = E.UDim2.fromOffset(10, 0),
			TextColor3 = kit.color(kit.surface.inkMuted),
		})
	end
	E.connect(c, "Activated", p.onTap or nothing)
	return c
end

local function quote(kit: any, parent: any, order: number, face: any, says: string)
	local c = card(kit, parent, order, 0, "Asks")
	local row = side(kit, c, 1, 10)
	kit.avatar(row, { name = face.name, id = face.id, portrait = face.portrait, size = 40, order = 1 })
	words(kit, row, 2, "Body", `“{says}”`, { Size = kit.env.UDim2.new(1, -50, 0, 0) })
end

-- Label and amount across a card; the last one is what counts.
local function sums(kit: any, parent: any, order: number, list: { { string } }, size: number, tall: number)
	local E = kit.env
	for i, l in list do
		local strong = l[3] ~= nil
		local row = kit.make("Frame", {
			Name = `Sum{i}`,
			Size = E.UDim2.new(1, 0, 0, tall),
			BackgroundTransparency = 1,
			LayoutOrder = order + i,
			Parent = parent,
		})
		for k = 1, 2 do
			kit.text(if strong or k == 2 then "Title" else "Body", {
				Name = if k == 1 then "What" else "Amount",
				Size = E.UDim2.fromScale(1, 1),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextXAlignment = E.Enum.TextXAlignment[if k == 1 then "Left" else "Right"],
				TextYAlignment = E.Enum.TextYAlignment.Center,
				TextSize = size,
				TextColor3 = kit.color(if strong or k == 2 then kit.surface.ink else kit.surface.inkMuted),
				Text = l[k] or "",
				Parent = row,
			})
		end
	end
end

-- Before there's a company: what it is, what it costs, and the way there.
PAGES.start = function(kit, body, size, m)
	local E, C = kit.env, kit.tokens.COLORS
	local wide = size.width >= BusinessView.WIDE
	local cells = columns(kit, body, 1, 2, wide)
	local top = kit.make("Frame", {
		Name = "Top",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(C.Shell),
		LayoutOrder = 1,
		Parent = cells[1],
	}, { kit.corner(16), kit.padding(12), kit.list(8) })
	BusinessView.sign(kit, top, 1, m.sign, { tall = 40, size = 18, empty = true })
	words(kit, top, 2, "Heading", m.title, { TextColor3 = kit.color(C.White) })
	words(kit, top, 3, "Body", m.line, { TextColor3 = kit.color(C.InkOnDark) })
	local list = card(kit, cells[2], 1, 7, "Facts")
	for i, says in m.facts do
		local row = side(kit, list, i, 8, true)
		kit.make("Frame", { -- (a gold dot)
			Name = "Dot",
			Size = E.UDim2.fromOffset(8, 16),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = row,
		}, {
			kit.make("Frame", {
				Name = "Gold",
				Position = E.UDim2.fromOffset(0, 5),
				Size = E.UDim2.fromOffset(8, 8),
				BackgroundColor3 = kit.color(C.Gold),
			}, { kit.corner(nil) }),
		})
		words(kit, row, 2, "Body", says, { Size = E.UDim2.new(1, -16, 0, 0) })
	end
	muted(kit, cells[2], 2, m.have, { TextXAlignment = E.Enum.TextXAlignment.Center })
	buttons(kit, if wide then cells[2] else body, 9, 44, m.buttons)
end

-- The company's home: its sign, one next step, and the way to everything else.
PAGES.company = function(kit, body, size, m)
	local E = kit.env
	tabs(kit, body, size, m)
	local wide = size.width >= BusinessView.WIDE
	local cells = columns(kit, body, 1, 2, wide)
	local top = stack(kit, cells[1], 1, 5)
	BusinessView.sign(
		kit,
		top,
		1,
		m.name,
		{ tall = if wide then 40 else 50, size = if #m.name > 14 then 17 else 21 }
	)
	-- (held sideways, what's next comes straight under the sign: its button needs no scrolling)
	muted(
		kit,
		if wide then cells[1] else top,
		if wide then 3 else 2,
		m.about,
		{ TextXAlignment = E.Enum.TextXAlignment.Center }
	)
	contract(kit, cells[1], 2, m.next)
	if m.unit or m.week then
		local list = {}
		if m.unit then
			table.insert(
				list,
				{ name = "Unit", what = m.unit.name, line = m.unit.line, onTap = m.unit.onTap }
			)
		end
		if m.week then
			table.insert(
				list,
				{ name = "Week", what = m.week.name, line = m.week.line, onTap = m.week.onTap }
			)
		end
		rows(kit, cells[2], 1, list)
	end
	-- the customers, as on the wall in the unit
	local wall = card(kit, cells[2], 2, 8, "Wall", if #m.wall.list > 0 then m.wall.onTap else nil)
	local head = side(kit, wall, 1, 0)
	words(kit, head, 1, "Title", m.wall.says, { Size = E.UDim2.new(1, -12, 0, 0) })
	if #m.wall.list > 0 then
		words(kit, head, 2, "Heading", "›", {
			Name = "Arrow",
			Size = E.UDim2.fromOffset(12, 0),
			TextXAlignment = E.Enum.TextXAlignment.Right,
			TextColor3 = kit.color(kit.surface.inkMuted),
		})
		local faces = side(kit, wall, 2, 6)
		local fit = math.floor(
			((if size.width >= BusinessView.WIDE then size.width / 2 - 4 else size.width) - 24 + 6) / 38
		)
		for i = 1, math.min(#m.wall.list, fit) do
			local one = m.wall.list[i]
			kit.avatar(faces, { name = one.name, id = one.id, portrait = one.portrait, size = 32, order = i })
		end
	else
		muted(kit, wall, 2, m.wall.none)
	end
	rows(kit, cells[2], 3, m.settings)
end

-- One contract that's open: its card, who else works on the visit (Level 18: two at the most), then what else can be
-- done with it.
local function openContract(kit: any, body: any, order: number, wide: boolean, one: any)
	local E = kit.env
	local open, small, team = one.open, one.small, one.team or {}
	if not (small and wide) then
		contract(kit, body, order, open)
		for i, p in team do
			person(kit, body, order + i, p)
		end
		if small and #small > 0 then
			rows(kit, body, order + 3, small)
		end
		return
	end
	-- held sideways: the big button on the left, the visit's stops on the right
	local cells = columns(kit, body, order, 2, true)
	local short = table.clone(open)
	short.rows = nil
	contract(kit, cells[1], 1, short)
	for i, p in team do
		person(kit, cells[1], 1 + i, p)
	end
	local c = card(kit, cells[2], 1, 0, "Stops")
	for i, r in open.rows do
		local row = side(kit, c, i, 6, true)
		words(kit, row, 1, "Body", if r.done then `✓  {r.name}` else r.name, {
			Size = E.UDim2.new(1, -52, 0, 0),
			TextColor3 = kit.color(if r.done then kit.tokens.COLORS.MoneyInk else kit.surface.inkMuted),
		})
		words(kit, row, 2, "Title", r.pay or "", {
			Name = "Pay",
			Size = E.UDim2.fromOffset(46, 0),
			TextSize = 13,
			TextXAlignment = E.Enum.TextXAlignment.Right,
		})
	end
	if #small > 0 then
		rows(kit, cells[2], 2, small)
	end
end

-- The contract that's open (two from a later level), or what's offered; and those that are done.
PAGES.contracts = function(kit, body, size, m)
	tabs(kit, body, size, m)
	local wide = size.width >= BusinessView.WIDE
	for i, one in m.opens or {} do
		openContract(kit, body, 5 + i * 5, wide, one)
	end
	if m.none then
		words(kit, body, 1, "Body", m.none, { TextColor3 = kit.color(kit.surface.inkMuted) })
	end
	if m.offers and #m.offers > 0 then
		local cells = columns(kit, body, 20, #m.offers, wide)
		for i, one in m.offers do
			person(kit, cells[i], 1, one)
		end
	end
	if m.finished then
		caption(kit, body, 30, m.finished.title)
		local cells = columns(kit, body, 31, if wide then 2 else 1, wide)
		for i, one in m.finished.list do
			person(kit, cells[(i - 1) % #cells + 1], i, one)
		end
	end
end

-- One that's offered: who asks, the visits, and Sign.
PAGES.sign = function(kit, body, size, m)
	local wide = size.width >= BusinessView.WIDE
	local cells = columns(kit, body, 1, 2, wide)
	quote(kit, cells[1], 1, m.open.face, m.says)
	if wide then
		local c = card(kit, cells[1], 2, 5, "Lines")
		for i, l in m.lines do
			muted(kit, c, i, l)
		end
	end
	contract(kit, cells[2], 1, m.open)
	if not wide then
		local c = card(kit, body, 3, 5, "Lines")
		for i, l in m.lines do
			muted(kit, c, i, l)
		end
	end
end

-- What came in, this week and in all. (From 18, with somebody working there: the wages, and what's kept.)
PAGES.books = function(kit, body, size, m)
	local E, C = kit.env, kit.tokens.COLORS
	tabs(kit, body, size, m)
	local cells = columns(kit, body, 1, 2, size.width >= BusinessView.WIDE)
	segments(kit, cells[1], 1, 36, m.spans, m.span, m.onSpan)
	local hero = kit.make("Frame", {
		Name = "Money",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(C.Shell),
		LayoutOrder = 2,
		Parent = cells[1],
	}, { kit.corner(16), kit.padding(12), kit.list(2) })
	for i, l in m.lines or {} do
		local row = kit.make("Frame", {
			Name = `Line{i}`,
			Size = E.UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Parent = hero,
		})
		for k, says in l do
			kit.text(if k == 1 then "Body" else "Title", {
				Name = if k == 1 then "What" else "Amount",
				Size = E.UDim2.fromScale(1, 1),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextXAlignment = E.Enum.TextXAlignment[if k == 1 then "Left" else "Right"],
				TextColor3 = kit.color(C.InkOnDark),
				Text = says,
				Parent = row,
			})
		end
	end
	words(kit, hero, 6, "Body", m.big.says, { TextColor3 = kit.color(C.InkOnDark) })
	words(kit, hero, 7, "Hero", m.big.amount, { TextColor3 = kit.color(C.Gold) })
	words(kit, hero, 9, "Body", m.big.note, { TextColor3 = kit.color(C.InkOnDarkMuted) })
	local list = stack(kit, cells[2], 1, 6)
	if #m.latest.list == 0 then
		local c = card(kit, list, 1, 0, "Empty")
		words(kit, c, 1, "Body", m.latest.empty, { TextColor3 = kit.color(kit.surface.inkMuted) })
		return
	end
	caption(kit, list, 1, m.latest.title)
	local panel = Parts.panel(kit, list, "Latest", 2)
	kit.list(0).Parent = panel
	for i, l in m.latest.list do
		if i > 1 then
			Parts.divider(kit, panel, i * 2 - 1)
		end
		local one = kit.make("Frame", {
			Name = "Line",
			Size = E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = i * 2,
			Parent = panel,
		}, { kit.padding(7, 12), kit.list(8, true) })
		local lines = stack(kit, one, 1, 0)
		lines.Size = E.UDim2.new(1, -64, 0, 0)
		words(kit, lines, 1, "Title", l.what, { TextSize = 14 })
		muted(kit, lines, 2, l.who)
		words(kit, one, 2, "Title", l.pay, {
			Name = "Pay",
			Size = E.UDim2.fromOffset(56, 0),
			TextXAlignment = E.Enum.TextXAlignment.Right,
			TextColor3 = kit.color(C.MoneyInk),
		})
	end
end

-- Everybody the company has worked for: a card each, as on the wall in the unit.
PAGES.customers = function(kit, body, size, m)
	local E = kit.env
	local across = if size.width >= BusinessView.WIDE then 5 else 3
	words(kit, body, 1, "Title", m.says)
	for i = 1, #m.list, across do
		local cells = columns(kit, body, 1 + i, across, true, 6)
		for k = 1, across do
			local one = m.list[i + k - 1]
			if one then
				local c = kit.make("Frame", {
					Name = "Customer",
					Size = E.UDim2.fromScale(1, 0),
					AutomaticSize = E.Enum.AutomaticSize.Y,
					BackgroundColor3 = kit.color(kit.surface.card),
					Parent = cells[k],
				}, { kit.corner(12), kit.padding(8, 3), kit.list(2) })
				c:FindFirstChildOfClass("UIListLayout").HorizontalAlignment =
					E.Enum.HorizontalAlignment.Center
				kit.avatar(c, { name = one.name, id = one.id, portrait = one.portrait, size = 46, order = 1 })
				words(kit, c, 2, "Min", one.name, {
					Name = "Who",
					Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
					TextXAlignment = E.Enum.TextXAlignment.Center,
				})
				muted(kit, c, 3, one.line, { TextXAlignment = E.Enum.TextXAlignment.Center })
			end
		end
	end
end

-- (Level 18) Who works for the company, and the place that's still to be had.
PAGES.team = function(kit, body, size, m)
	tabs(kit, body, size, m)
	for i, one in m.list do
		person(kit, body, i, one)
	end
	if m.next then
		contract(kit, body, 8, m.next)
	end
	if m.more then
		words(kit, body, 9, "Body", m.more, { TextColor3 = kit.color(kit.surface.inkMuted) })
	end
end

-- One of them, and letting them go.
PAGES.employee = function(kit, body, _, m)
	person(kit, body, 1, m.who)
	rows(kit, body, 2, m.small)
end

----------------------------------------------------------------------------------------------------
-- The cards at the desks. The frame is Mr. Langford's (PropertyView.desk): navy head, gold edge.
----------------------------------------------------------------------------------------------------

export type Screen = { width: number, height: number } -- the safe area

BusinessView.LOW = 290 -- a screen lower than this (the smallest phone, held sideways) keeps only what's needed
BusinessView.LOW_UPRIGHT = 560 -- the same, held upright
BusinessView.FOUR_UPRIGHT = 700 -- from here on four kinds fit under each other as they are

function BusinessView.deskSize(screen: Screen, widest: number?): any
	local short = screen.height < PropertyView.SHORT
	local width = math.min(widest or (if short then 640 else 720), screen.width - 24)
	return {
		width = width,
		height = screen.height,
		wide = width >= 500,
		tall = if short then 44 else 48,
		low = screen.height < (if width >= 500 then BusinessView.LOW else BusinessView.LOW_UPRIGHT),
	}
end

local DESKS: { [string]: (kit: any, body: any, size: any, m: any) -> () } = {}
local WIDEST: { [string]: number } = { name = 620, pay = 560, note = 420, hire = 620 }

-- How big a typed name's letters are in a box this wide: a very wide name goes on two lines.
function BusinessView.nameSize(typed: string, width: number): number
	local room = width - 82
	return if roughly(typed, 17) <= room then 17 elseif roughly(typed, 15) <= room then 15 else 13
end

-- A name's box: what's typed, and how long it may be. `width` is the box's own. `m.onBox` gets the box and the
-- count beside it: whoever listens to the typing keeps both right without drawing the page again.
local function nameBox(kit: any, parent: any, order: number, m: any, tall: number, width: number)
	local E = kit.env
	local box = kit.make("Frame", {
		Name = "Box",
		Size = E.UDim2.new(1, 0, 0, tall),
		BackgroundColor3 = kit.color(kit.surface.card),
		LayoutOrder = order,
		Parent = parent,
	}, {
		kit.corner(12),
		kit.make("UIStroke", {
			ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
			Color = kit.color(if m.wrong then kit.tokens.COLORS.Danger else BusinessView.ACCENT),
			Thickness = 2,
		}),
	})
	local heading = kit.tokens.TEXT.Heading
	local typed = kit.make("TextBox", {
		Name = "Typed",
		Position = E.UDim2.fromOffset(12, 0),
		Size = E.UDim2.new(1, -70, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = E.Enum.Font[heading.font],
		TextSize = BusinessView.nameSize(m.typed, width),
		TextWrapped = true,
		TextXAlignment = E.Enum.TextXAlignment.Left,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextColor3 = kit.color(kit.surface.ink),
		PlaceholderColor3 = kit.color(kit.surface.inkMuted),
		PlaceholderText = m.hint,
		Text = m.typed,
		TextEditable = m.checking == nil,
		Parent = box,
	})
	local count = kit.text("Min", {
		Name = "Count",
		AnchorPoint = E.Vector2.new(1, 0),
		Position = E.UDim2.new(1, -10, 0, 0),
		Size = E.UDim2.new(0, 50, 1, 0),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextColor3 = kit.color(kit.surface.inkMuted),
		Text = m.count,
		Parent = box,
	})
	if m.onBox then
		m.onBox(typed, count, width)
	end
end

-- Ready names to tap, two across; the one that's picked is navy.
local function readyNames(kit: any, parent: any, order: number, m: any, tall: number)
	local E = kit.env
	for i = 1, #m.names, 2 do
		local cells = columns(kit, parent, order + i, 2, true, 6)
		for k = 0, 1 do
			local name = m.names[i + k]
			if name then
				local on = name == m.picked
				local b = kit.make("TextButton", {
					Name = "Ready",
					Size = E.UDim2.new(1, 0, 0, tall),
					BackgroundColor3 = kit.color(if on then BusinessView.ACCENT else kit.surface.card),
					AutoButtonColor = true,
					Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
					Text = name,
					TextSize = 13,
					TextWrapped = true,
					TextColor3 = kit.color(if on then { 255, 255, 255 } else BusinessView.ACCENT),
					Parent = cells[k + 1],
				}, { kit.corner(10) })
				if not on then
					kit.edge(b)
				end
				E.connect(b, "Activated", function()
					if m.onReady then
						m.onReady(name)
					end
				end)
			end
		end
	end
end

-- 1. The kinds, side by side; one under the other on an upright phone. The whole card can be tapped.
-- (Level 18) With Car Care there are four, too many for a phone at that size: a small card each, two by two or under
-- each other. All of it is the button, as with the big ones. The X is "Not now".
local function smallKind(kit: any, parent: any, order: number, size: any, m: any, k: any)
	local E, C = kit.env, kit.tokens.COLORS
	local c = kit.make("TextButton", {
		Name = "Kind",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.card),
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(12), kit.padding(if size.low and size.wide then 6 else 8, 11), kit.list(4) })
	kit.edge(c)
	if k.onTap and not k.need then
		E.connect(c, "Activated", k.onTap)
	end
	local pill = if size.low then 96 else 112
	local head = side(kit, c, 1, 6)
	kit.glyph(head, k.icon, 20).LayoutOrder = 1
	words(kit, head, 2, "Title", k.name, { Size = E.UDim2.new(1, -26 - 6 - pill, 0, 0), TextSize = 15 })
	local says = kit.text("Title", {
		Name = "Pill",
		Size = E.UDim2.fromOffset(pill, 30),
		AutomaticSize = E.Enum.AutomaticSize.None,
		BackgroundTransparency = 0,
		BackgroundColor3 = kit.color(if k.need then NEED[1] else C.MoneyInk),
		TextColor3 = kit.color(if k.need then NEED[2] else { 255, 255, 255 }),
		TextXAlignment = E.Enum.TextXAlignment.Center,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextSize = if k.need then 12 else 13,
		Text = k.need or m.choose,
		LayoutOrder = 3,
		Parent = head,
	})
	kit.corner(10).Parent = says
	muted(kit, c, 2, k.line)
	local first = side(kit, c, 3, 8)
	avatar(kit, first, k.face, 22, 1)
	words(kit, first, 2, "Title", if size.low then k.first else `{m.first}: {k.first}`, {
		Size = E.UDim2.new(1, -30, 0, 0),
		TextSize = 12,
	})
end

DESKS.kinds = function(kit, body, size, m)
	local E, C = kit.env, kit.tokens.COLORS
	local short = size.tall < 48
	if #m.kinds > 3 and (short or (not size.wide and size.height < BusinessView.FOUR_UPRIGHT)) then
		if not size.low then
			words(kit, body, 1, "Heading", m.says, { TextSize = 16 })
		end
		local across = if size.wide then 2 else 1
		local grid = stack(kit, body, 2, 8)
		for i = 1, #m.kinds, across do
			local cells = columns(kit, grid, i, across, size.wide, 8)
			for n, cell in cells do
				if m.kinds[i + n - 1] then
					smallKind(kit, cell, 1, size, m, m.kinds[i + n - 1])
				end
			end
		end
		return
	end
	if not size.low then
		words(kit, body, 1, "Heading", m.says, { TextSize = if size.wide and not short then 18 else 16 })
	end
	local cells = columns(kit, body, 2, #m.kinds, size.wide, if size.low then 7 else 10)
	for i, k in m.kinds do
		local c = kit.make("TextButton", {
			Name = "Kind",
			Size = E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundColor3 = kit.color(kit.surface.card),
			AutoButtonColor = false,
			Text = "",
			Parent = cells[i],
		}, { kit.corner(12), kit.padding(if short then 9 else 10, 11), kit.list(6) })
		kit.edge(c)
		if k.onTap and not k.need then
			E.connect(c, "Activated", k.onTap)
		end
		local head = side(kit, c, 1, 8)
		if k.icon then
			kit.glyph(head, k.icon, 24).LayoutOrder = 1
		end
		words(
			kit,
			head,
			2,
			"Title",
			k.name,
			{ Size = E.UDim2.new(1, if k.icon then -32 else 0, 0, 0), TextSize = 17 }
		)
		local about = words(kit, c, 2, "Body", k.line, { TextColor3 = kit.color(kit.surface.inkMuted) })
		if size.wide and size.low then
			about.AutomaticSize = E.Enum.AutomaticSize.None -- (two lines in each, so the buttons stand level)
			about.Size = E.UDim2.new(1, 0, 0, 33)
		end
		local first = side(kit, c, 3, 8)
		kit.avatar(
			first,
			{ name = k.face.name, id = k.face.id, portrait = k.face.portrait, size = 36, order = 1 }
		)
		local lines = stack(kit, first, 2, 0)
		lines.Size = E.UDim2.new(1, if size.wide then -44 else -44 - 128, 0, 0)
		muted(kit, lines, 1, m.first)
		words(kit, lines, 2, "Title", k.first, { TextSize = 14 })
		if size.wide then
			lines.Size = E.UDim2.new(1, -44, 0, 50) -- (the three buttons stand level)
			lines.AutomaticSize = E.Enum.AutomaticSize.None
		end
		local pill = kit.text("Title", {
			Name = "Pill",
			Size = if size.wide
				then E.UDim2.new(1, 0, 0, if short then 30 else 36)
				else E.UDim2.fromOffset(120, 40),
			AutomaticSize = E.Enum.AutomaticSize.None,
			BackgroundTransparency = 0,
			BackgroundColor3 = kit.color(if k.need then NEED[1] else C.MoneyInk),
			TextColor3 = kit.color(if k.need then NEED[2] else { 255, 255, 255 }),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextYAlignment = E.Enum.TextYAlignment.Center,
			TextSize = if size.wide and not size.low then 14 else 13,
			Text = k.need or m.choose,
			LayoutOrder = 4,
			Parent = if size.wide then c else first, -- (upright, beside the customer)
		})
		kit.corner(10).Parent = pill
	end
	if size.low then
		return -- (the X is "Not now" there)
	end
	-- what comes later, that it can be changed, and the way out
	local foot = side(kit, body, 3, 10)
	foot.Name = "Later"
	local lines = stack(kit, foot, 1, 1)
	lines.Size = E.UDim2.new(1, -130, 0, 0)
	for i, says in { m.soon or false, m.note or false } :: { any } do
		if says then
			muted(kit, lines, i, says)
		end
	end
	local out = buttons(
		kit,
		foot,
		2,
		size.tall,
		{ { name = "NotNow", text = m.notNow, kind = "Other", onTap = m.onClose } },
		15
	)
	out.Size = E.UDim2.fromOffset(120, size.tall)
end

-- 2. Its name, with the sign as it will stand over the door.
DESKS.name = function(kit, body, size, m)
	local short = size.tall < 48
	local cells = columns(kit, body, 1, 2, size.wide, 14)
	local left = cells[1]
	nameBox(kit, left, 2, m, 44, if size.wide then (size.width - 28) / 2 - 7 else size.width - 28)
	if m.wrong then
		words(kit, left, 3, "Body", m.wrong, { Name = "Wrong", TextColor3 = kit.color({ 185, 28, 28 }) })
	elseif m.checking then
		words(kit, left, 3, "Body", m.checking, { TextColor3 = kit.color(kit.surface.inkMuted) })
	end
	BusinessView.sign(kit, left, 4, m.sign, {
		tall = if short then 44 else 56,
		size = if #m.sign > 14 then 17 else 20,
		empty = m.empty,
	})
	if not size.low or not m.wrong then
		muted(kit, left, 5, m.note)
	end
	if not (size.low and size.wide) then
		muted(kit, cells[2], 1, m.ready)
	end
	readyNames(kit, cells[2], 2, m, if size.wide then 38 else 40)
end

-- 3. Paying: once for the company, and once for the unit, each at its own place.
DESKS.pay = function(kit, body, size, m)
	local short = size.tall < 48
	local cells = columns(kit, body, 1, 2, size.wide, 14)
	BusinessView.sign(
		kit,
		cells[1],
		1,
		m.sign,
		{ tall = if short then 46 else 56, size = if #m.sign > 14 then 17 else 20 }
	)
	words(kit, cells[1], 2, "Body", m.says, { TextColor3 = kit.color(kit.surface.inkMuted), TextSize = 14 })
	local box = card(kit, cells[2], 1, 0, "Sums")
	kit.edge(box)
	sums(kit, box, 1, m.sums, 15, if short then 23 else 26)
end

-- Why there's nothing to do here just now, and what to do about it.
DESKS.note = function(kit, body, size, m)
	words(kit, body, 1, "Heading", m.says, { TextSize = if size.tall < 48 then 16 else 18 })
end

-- (Level 18) Somebody to work for the company.
DESKS.hire = function(kit, body, size, m)
	local E = kit.env
	local cells = columns(kit, body, 1, 2, size.wide, 14)
	local faces = columns(kit, cells[1], 1, #m.people, true, 8)
	local marks = false
	for _, p in m.people do
		marks = marks or p.mark ~= nil
	end
	for i, p in m.people do
		local on = i == m.picked
		local c = kit.make("TextButton", {
			Name = "One",
			Size = E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundColor3 = kit.color(kit.surface.card),
			AutoButtonColor = false,
			Text = "",
			Parent = faces[i],
		}, {
			kit.corner(12),
			kit.padding(10, 4),
			kit.list(4),
			kit.make("UIStroke", {
				ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
				Color = kit.color(if on then kit.tokens.COLORS.MoneyInk else { 226, 231, 238 }),
				Thickness = if on then 3 else 1,
			}),
		})
		c:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = E.Enum.HorizontalAlignment.Center
		avatar(kit, c, p.face, if size.low then 44 else 56, 1)
		words(kit, c, 2, "Title", p.name, { TextXAlignment = E.Enum.TextXAlignment.Center, TextSize = 14 })
		if marks then
			-- (a line under each of them, so the three cards stay as tall as each other)
			local mark = muted(kit, c, 3, p.mark or "", {
				Name = "Mark",
				Size = E.UDim2.new(1, 0, 0, 16),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextXAlignment = E.Enum.TextXAlignment.Center,
			})
			mark.TextColor3 = kit.color(kit.tokens.COLORS.MoneyInk)
		end
		E.connect(c, "Activated", p.onTap or nothing)
	end
	if m.wrong then
		words(kit, cells[1], 2, "Body", m.wrong, { Name = "Wrong", TextColor3 = kit.color({ 185, 28, 28 }) })
	end
	if size.low and size.wide then
		cells[2]:FindFirstChildOfClass("UIListLayout").Padding = E.UDim.new(0, 4)
	end
	for i, l in m.lines do
		-- (the smallest phone leaves out what it costs: that's on the button)
		if not (size.low and size.wide and l == m.cost) then
			words(
				kit,
				cells[2],
				i,
				"Body",
				l,
				{ TextColor3 = kit.color(kit.surface.inkMuted), TextSize = 14 }
			)
		end
	end
end

-- The same name page in the phone, for changing it.
PAGES.rename = function(kit, body, size, m)
	local wide = size.width >= BusinessView.WIDE
	local cells = columns(kit, body, 1, 2, wide)
	nameBox(kit, cells[1], 1, m, 44, if wide then size.width / 2 - 4 else size.width)
	if m.wrong then
		words(kit, cells[1], 2, "Body", m.wrong, { Name = "Wrong", TextColor3 = kit.color({ 185, 28, 28 }) })
	end
	BusinessView.sign(
		kit,
		cells[1],
		3,
		m.sign,
		{ tall = 44, size = if #m.sign > 14 then 17 else 20, empty = m.empty }
	)
	buttons(kit, cells[1], 4, 44, m.buttons, if wide then 13 else 15)
	muted(kit, cells[2], 1, m.ready)
	readyNames(kit, cells[2], 2, m, 40)
	muted(kit, cells[2], 20, m.note)
end

function BusinessView.draw(kit: any, body: any, size: Size, page: string, model: any)
	PAGES[page](kit, body, size, model)
end

function BusinessView.desk(kit: any, gui: any, screen: Screen, page: string, m: any): any
	local E, C = kit.env, kit.tokens.COLORS
	local size: any = BusinessView.deskSize(screen, WIDEST[page])
	local small = size.tall < 48
	local HEAD = if small then 48 else 60
	local bold = E.Enum.Font[kit.tokens.TEXT.Title.font]
	local root = kit.make("Frame", {
		Name = "Card",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		Position = E.UDim2.fromScale(0.5, 0.5),
		Size = E.UDim2.fromOffset(size.width, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundColor3 = kit.color(kit.surface.page),
		Active = true,
		Parent = gui,
	}, {
		kit.corner(18),
		kit.make("UIStroke", { Color = kit.color(C.Gold), Thickness = 2 }),
		kit.list(0),
	})
	local head = kit.make("Frame", {
		Name = "Head",
		Size = E.UDim2.new(1, 0, 0, HEAD),
		BackgroundColor3 = kit.color(C.Shell),
		LayoutOrder = 1,
		Parent = root,
	}, { kit.corner(18) })
	kit.make("Frame", {
		Name = "Square",
		Position = E.UDim2.new(0, 0, 1, -18),
		Size = E.UDim2.new(1, 0, 0, 18),
		BackgroundColor3 = kit.color(C.Shell),
		Parent = head,
	})
	for i, says in { m.place, m.title } do
		kit.text(if i == 1 then "Min" else "Display", {
			Name = if i == 1 then "Place" else "Title",
			Position = E.UDim2.fromOffset(16, if i == 1 then HEAD / 2 - 20 else HEAD / 2 - 4),
			Size = E.UDim2.new(1, -72, 0, if i == 1 then 16 else 24),
			AutomaticSize = E.Enum.AutomaticSize.None,
			Font = bold,
			TextSize = if i == 1 then 13 elseif #says > 24 and size.width < 400 then 18 else 20,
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
		Text = "X",
		Font = bold,
		TextSize = 18,
		TextColor3 = kit.color(C.White),
		Parent = head,
	}, { kit.corner(nil) })
	E.connect(x, "Activated", m.onClose or nothing)
	local body = kit.make("Frame", {
		Name = "Body",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = root,
	}, { kit.padding(if small then 9 else 14, 14), kit.list(if small then 8 else 12) })
	DESKS[page](kit, body, size, m)
	if m.buttons then
		local foot = kit.make("Frame", {
			Name = "Foot",
			Size = E.UDim2.fromScale(1, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Parent = root,
		}, { kit.padding(0, 14, if small then 10 else 14), kit.list(6) })
		if m.sure and not size.wide then
			words(kit, foot, 1, "Heading", m.sure, { TextXAlignment = E.Enum.TextXAlignment.Center })
		end
		local row = buttons(kit, foot, 2, size.tall, m.buttons, 16)
		if m.sure and size.wide then
			-- "Are you sure?" beside its two answers
			row.Size = E.UDim2.new(0.66, 0, 0, size.tall)
			row.AnchorPoint = E.Vector2.new(1, 0)
			local line = kit.make("Frame", {
				Name = "Ask",
				Size = E.UDim2.new(1, 0, 0, size.tall),
				BackgroundTransparency = 1,
				Parent = foot,
			})
			row.Position = E.UDim2.fromScale(1, 0)
			row.Parent = line
			words(kit, line, 1, "Heading", m.sure, {
				Size = E.UDim2.fromScale(0.33, 1),
				AutomaticSize = E.Enum.AutomaticSize.None,
				TextYAlignment = E.Enum.TextYAlignment.Center,
			})
		end
	end
	return root
end

----------------------------------------------------------------------------------------------------
-- The license: the course certificate's paper and places, with the company's name, the owner's own hand,
-- and the medal where the seal is
----------------------------------------------------------------------------------------------------

function BusinessView.license(kit: any, gui: any, screen: Screen, m: any): any
	local E, C = kit.env, kit.tokens.COLORS
	local fit = CertificateLayout.fit(math.min(screen.width, 560), screen.height)
	local root = kit.make("Frame", {
		Name = "Card",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		Position = E.UDim2.fromScale(0.5, 0.5),
		Size = E.UDim2.fromOffset(fit.card.w, fit.card.h),
		BackgroundColor3 = kit.color(C.Shell),
		Active = true,
		Parent = gui,
	}, { kit.corner(12), kit.make("UIStroke", { Color = kit.color(C.Gold), Thickness = 2 }) })
	if screen.height - fit.card.h > 100 then
		-- (a phone held sideways has no room for it: there the medal's own notice says it)
		words(kit, root, 1, "Display", m.open, {
			AnchorPoint = E.Vector2.new(0.5, 1),
			Position = E.UDim2.new(0.5, 0, 0, -14),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextColor3 = kit.color(C.Gold),
		})
	end
	local paper = kit.make("Frame", {
		Name = "Paper",
		Position = E.UDim2.fromOffset(CertificateLayout.PAD, CertificateLayout.PAD),
		Size = E.UDim2.fromOffset(fit.paper.w, fit.paper.h),
		BackgroundColor3 = kit.color(PAPER.Border),
		Parent = root,
	})
	kit.make("Frame", {
		Name = "Plain",
		Position = E.UDim2.fromScale(0.03, 0.045),
		Size = E.UDim2.fromScale(0.94, 0.91),
		BackgroundColor3 = kit.color(PAPER.Paper),
		Parent = paper,
	}, { kit.make("UIStroke", { Color = kit.color(PAPER.Gold), Thickness = 2 }) })
	local function write(name: string, says: string, ink: RGB, given: number?)
		local at = CertificateLayout.LINES[name]
		local size = math.max(12, math.floor((given or at.size) * fit.scale))
		-- (a very wide name takes two smaller lines over its rule)
		local two = name == "Name" and roughly(says, size * 0.8) > at.w * fit.paper.w
		if two then
			size = math.max(12, math.floor(14 * fit.scale))
		end
		kit.text("Title", {
			Name = name,
			Position = E.UDim2.new(at.x, 0, at.y, 0),
			Size = E.UDim2.new(at.w, 0, 0, math.ceil(size * (if two then 2.5 else 1.3))),
			AutomaticSize = E.Enum.AutomaticSize.None,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextYAlignment = E.Enum.TextYAlignment.Center,
			TextWrapped = two,
			Font = E.Enum.Font[if name == "Signature" then PEN else LETTERS],
			TextSize = size,
			TextColor3 = kit.color(ink),
			Text = says,
			ZIndex = 3,
			Parent = paper,
		})
	end
	local function rule(name: string, ink: RGB)
		local at = CertificateLayout.RULES[name]
		kit.make("Frame", {
			Name = name,
			Position = E.UDim2.fromScale(at.x, at.y),
			Size = E.UDim2.new(at.w, 0, 0, math.max(1, math.floor(fit.scale + 0.5))),
			BackgroundColor3 = kit.color(ink),
			ZIndex = 3,
			Parent = paper,
		})
	end
	write("Title", m.title, PAPER.Ink)
	write("School", m.from, PAPER.Soft)
	write("Name", m.name, PAPER.Ink, if #m.name > 15 then 25 else 30)
	rule("UnderName", PAPER.Gold)
	write("Credential", m.kind, PAPER.InkGold)
	write("Day", m.day, PAPER.Ink)
	rule("UnderDay", PAPER.Line)
	local office = CertificateLayout.LINES.Office
	write("Office", m.office, PAPER.Soft)
	-- (what's under the day has the same place on its own side)
	kit.text("Title", {
		Name = "Registered",
		Position = E.UDim2.new(CertificateLayout.LINES.Day.x, 0, office.y, 0),
		Size = E.UDim2.new(office.w, 0, 0, math.ceil(math.max(12, math.floor(12 * fit.scale)) * 1.3)),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextXAlignment = E.Enum.TextXAlignment.Center,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextWrapped = false,
		Font = E.Enum.Font[LETTERS],
		TextSize = math.max(12, math.floor(12 * fit.scale)),
		TextColor3 = kit.color(PAPER.Soft),
		Text = m.registered,
		ZIndex = 3,
		Parent = paper,
	})
	write("Signature", m.owner, PAPER.Ink, if #m.owner > 12 then 14 else nil)
	rule("UnderSignature", PAPER.Line)
	local wide = math.floor(fit.paper.w * 0.17)
	m.medal(paper, {
		Name = "Medal",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		Position = E.UDim2.fromScale(0.5, 0.77),
		Size = E.UDim2.fromOffset(wide, wide),
		ZIndex = 4,
	})
	local foot = kit.make("Frame", {
		Name = "Foot",
		AnchorPoint = E.Vector2.new(0.5, 1),
		Position = E.UDim2.new(0.5, 0, 1, -CertificateLayout.PAD),
		Size = E.UDim2.fromOffset(fit.foot, CertificateLayout.FOOT),
		BackgroundTransparency = 1,
		Parent = root,
	})
	buttons(kit, foot, 1, CertificateLayout.FOOT, m.buttons, 16)
	return root
end

BusinessView.buttons = buttons

return BusinessView
