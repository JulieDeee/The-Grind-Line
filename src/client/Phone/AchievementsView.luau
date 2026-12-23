--!strict
-- The Achievements screens, drawn with the phone kit (Julie approved the look on 2026-12-22, inside
-- Community's Achievements tab):
--   * tab: the count with each metal, the newest medal, the three closest to being earned, then
--     every medal two across (three on the bigger sideways phone) under its heading. "Show" picks
--     one kind;
--   * page: one medal large, how to earn it, its date or the progress, "Show on my card" and the
--     rest of its set;
--   * case: the three medals on a player's card, and earnedList for its "See all".
-- What's shown and in what order is Util/MedalView's; the apps (CommunityApp, PeopleApp) hold the
-- state and pass it in. Colours, text sizes and corners are the kit's, so the screens follow the
-- page they're on, light or charcoal.
--
-- The medal itself (Controllers/Medal) and the dates come in through `deps`, so Lune can build and
-- check these screens off Studio.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")
local Glyphs = if script then require(script.Parent.Glyphs) else (require :: any)("./Glyphs")
local MedalView = if script
	then require((game :: any):GetService("ReplicatedStorage").Shared.Util.MedalView)
	else (require :: any)("../../shared/Util/MedalView")

type RGB = { number }

export type Deps = {
	kit: any, -- KitModule.new(env, { surface, accent })
	achievements: any, -- Config/Achievements
	districts: { [string]: boolean }, -- the districts' names (Config/Districts)
	medal: (parent: any, a: any, size: number, locked: boolean) -> any, -- Medal.new
	date: (at: number, long: boolean) -> string, -- "Dec 17" or "December 17, 2026"
}

export type State = {
	owned: { [string]: { at: number, backfilled: boolean? } },
	stats: { [string]: number },
}

local AchievementsView = {}

-- Medal sizes (the disc's width; the ribbon adds a quarter above it).
AchievementsView.SIZE = { Page = 88, Tile = 60, Card = 52, Newest = 44, Close = 30, Set = 26 }
AchievementsView.TILE_HEIGHT = 168
AchievementsView.WIDE = 440 -- a body at least this wide shows three medals across

local METALS = { "Bronze", "Silver", "Gold", "Elite" }

----------------------------------------------------------------------------------------------------
-- Pieces
----------------------------------------------------------------------------------------------------

local goldInk, linkInk, onTap, box, caption, chevron =
	Parts.goldInk, Parts.linkInk, Parts.onTap, Parts.box, Parts.caption, Parts.chevron

-- A heading on the left and a count on the right of one line. `style`: the heading's text style.
local function headingLine(
	kit: any,
	parent: any,
	order: number,
	style: string,
	words: string,
	ink: RGB,
	count: string
): any
	local E = kit.env
	local line = box(kit, parent, "Line", order)
	kit.text(style, {
		Name = "Heading",
		Text = words,
		TextColor3 = kit.color(ink),
		Size = E.UDim2.new(1, -64, 0, 0),
		Parent = line,
	})
	kit.text("Min", {
		Name = "Got",
		Text = count,
		TextColor3 = kit.color(kit.surface.inkMuted),
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextWrapped = false,
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.fromScale(1, 0.5),
		Size = E.UDim2.fromOffset(60, 0),
		Parent = line,
	})
	return line
end

local function progressBar(kit: any, parent: any, order: number, fraction: number, height: number): any
	return Parts.bar(kit, parent, order, fraction, height, Tokens.COLORS.Gold)
end

----------------------------------------------------------------------------------------------------
-- The tab
----------------------------------------------------------------------------------------------------

-- The count, each metal, and the newest medal.
local function summary(body: any, order: number, deps: Deps, state: State, open: (string) -> ())
	local kit, E = deps.kit, deps.kit.env
	local A = deps.achievements
	local metals = MedalView.metals(A.LIST, state.owned)
	local got = 0
	for _, metal in METALS do
		got += metals[metal]
	end
	local newest = MedalView.newest(A.LIST, state.owned)
	local side = if newest then 92 else 0

	local card = kit.make("Frame", {
		Name = "Summary",
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Card), kit.padding(Tokens.INSIDE_CARD) })
	Parts.goldCard(kit, card)
	local left = box(kit, card, "Count", 1, { kit.list(Tokens.SPACE.XS) })
	left.Size = E.UDim2.new(1, -side, 0, 0)
	kit.text("Min", {
		Name = "Label",
		Text = "YOUR MEDALS",
		TextColor3 = kit.color(goldInk(kit)),
		LayoutOrder = 1,
		Parent = left,
	})
	local number = box(kit, left, "Number", 2, { kit.list(Tokens.SPACE.XS, true) })
	kit.text("Hero", {
		Name = "Earned",
		Text = tostring(got),
		TextWrapped = false,
		Size = E.UDim2.fromOffset(0, 0),
		AutomaticSize = E.Enum.AutomaticSize.XY,
		LayoutOrder = 1,
		Parent = number,
	})
	local total = kit.text("Title", {
		Name = "Total",
		Text = `of {#A.LIST}`,
		TextWrapped = false,
		TextColor3 = kit.color(kit.surface.inkMuted),
		Size = E.UDim2.fromOffset(0, 0),
		AutomaticSize = E.Enum.AutomaticSize.XY,
		LayoutOrder = 2,
		Parent = number,
	})
	Parts.baseline(kit, number, total, 6)
	progressBar(kit, left, 3, if #A.LIST > 0 then got / #A.LIST else 0, 6)
	local row = box(kit, left, "Metals", 4, { kit.list(Tokens.SPACE.S, true) })
	for i, metal in METALS do
		local style = A.RARITIES[metal]
		local one = kit.make("Frame", {
			Name = metal,
			BackgroundTransparency = 1,
			Size = E.UDim2.fromOffset(0, 16),
			AutomaticSize = E.Enum.AutomaticSize.X,
			LayoutOrder = i,
			Parent = row,
		}, { kit.list(Tokens.SPACE.XS, true) })
		kit.make("Frame", {
			Name = "Metal",
			BackgroundColor3 = kit.color(if metal == "Elite" then style.ribbon[1] else style.face[2]),
			Size = E.UDim2.fromOffset(10, 10),
			LayoutOrder = 1,
			Parent = one,
		}, { kit.corner(nil) })
		kit.text("Min", {
			Name = "Number",
			Text = tostring(metals[metal]),
			TextWrapped = false,
			Size = E.UDim2.fromOffset(0, 16),
			AutomaticSize = E.Enum.AutomaticSize.X,
			LayoutOrder = 2,
			Parent = one,
		})
	end

	if newest then
		local button = kit.make("TextButton", {
			Name = "Newest",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			AnchorPoint = E.Vector2.new(1, 0.5),
			Position = E.UDim2.fromScale(1, 0.5),
			Size = E.UDim2.fromOffset(side - 8, 80),
			Text = "",
			Parent = card,
		})
		local m = deps.medal(button, newest, AchievementsView.SIZE.Newest, false)
		m.AnchorPoint = E.Vector2.new(0.5, 0)
		m.Position = E.UDim2.fromScale(0.5, 0)
		kit.text("Min", {
			Name = "When",
			AnchorPoint = E.Vector2.new(0.5, 1),
			Position = E.UDim2.fromScale(0.5, 1),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextWrapped = false,
			TextColor3 = kit.color(goldInk(kit)),
			Text = `New · {deps.date(state.owned[newest.id].at, false)}`,
			Parent = button,
		})
		onTap(kit, button, function()
			open(newest.id)
		end)
	end
end

-- "9 of 12 customers" with the numbers in gold.
local function progressText(kit: any, parent: any, order: number, a: any, p: any, short: boolean): any
	local gold = goldInk(kit)
	local units = if p.target == 1 then a.requirement.unit else a.requirement.units
	local shown = `{MedalView.number(p.current)} of {MedalView.number(p.target)}` -- "37 of 1,000"
	return kit.text("Min", {
		Name = "Progress",
		RichText = true,
		Text = `<font color="rgb({gold[1]},{gold[2]},{gold[3]})"><b>{shown}</b></font>`
			.. (if short then "" else ` {units}`),
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = order,
		Parent = parent,
	})
end

local function closeRows(
	body: any,
	order: number,
	deps: Deps,
	state: State,
	close: { any },
	open: (string) -> ()
)
	local kit, E = deps.kit, deps.kit.env
	local card = kit.make("Frame", {
		Name = "Close",
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Card), kit.list(0) })
	kit.edge(card)
	for i, a in close do
		local p = MedalView.progress(a, state.stats)
		if i > 1 then
			kit.make("Frame", {
				Name = "Divider",
				BackgroundColor3 = kit.color(kit.surface.divider),
				Size = E.UDim2.new(1, 0, 0, 1),
				LayoutOrder = i * 2 - 1,
				Parent = card,
			})
		end
		local row = kit.make("TextButton", {
			Name = a.id,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, 0, 0, 64), -- (room for a name on two lines)
			Text = "",
			LayoutOrder = i * 2,
			Parent = card,
		}, { kit.padding(Tokens.SPACE.XS, Tokens.SPACE.M) })
		local m = deps.medal(row, a, AchievementsView.SIZE.Close, true)
		m.AnchorPoint = E.Vector2.new(0, 0.5)
		m.Position = E.UDim2.fromScale(0, 0.5)
		local words = kit.make("Frame", {
			Name = "Words",
			BackgroundTransparency = 1,
			AnchorPoint = E.Vector2.new(0, 0.5),
			Position = E.UDim2.new(0, 38, 0.5, 0),
			Size = E.UDim2.new(1, -52, 0, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			Parent = row,
		}, { kit.list(2) })
		kit.text("Body", {
			Name = "Name",
			Font = E.Enum.Font[Tokens.TEXT.Title.font],
			Text = a.name,
			LayoutOrder = 1,
			Parent = words,
		})
		progressBar(kit, words, 2, p.fraction, 5)
		progressText(kit, words, 3, a, p, false)
		chevron(kit, row)
		onTap(kit, row, function()
			open(a.id)
		end)
	end
end

-- "ALL MEDALS  8 of 16" with "Show: All" and its arrow, and the menu under it while it's open.
local function allHeading(
	body: any,
	order: number,
	deps: Deps,
	state: State,
	model: { [string]: any },
	actions: { [string]: any }
)
	local kit, E = deps.kit, deps.kit.env
	local A = deps.achievements
	local kinds = MedalView.kinds(A.LIST, state.owned, A.CATEGORIES)
	local line = kit.make("Frame", {
		Name = "AllMedals",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, Tokens.TOUCH),
		LayoutOrder = order,
		Parent = body,
	})
	kit.text("Min", {
		Name = "Caption",
		Text = "ALL MEDALS",
		TextColor3 = kit.color(kit.surface.inkMuted),
		AutomaticSize = E.Enum.AutomaticSize.None,
		Size = E.UDim2.fromScale(0.4, 1),
		Parent = line,
	})
	local show = kit.make("TextButton", {
		Name = "Show",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		AnchorPoint = E.Vector2.new(1, 0),
		Position = E.UDim2.fromScale(1, 0),
		Size = E.UDim2.fromScale(0.6, 1),
		Text = "",
		Parent = line,
	})
	kit.text("Body", {
		Name = "Label",
		Font = E.Enum.Font[Tokens.TEXT.Title.font],
		Text = `Show: {MedalView.kindName(kinds, model.show)}`,
		TextColor3 = kit.color(linkInk(kit)),
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextWrapped = false,
		AutomaticSize = E.Enum.AutomaticSize.None,
		Size = E.UDim2.new(1, -18, 1, 0),
		Parent = show,
	})
	local arrow = Glyphs.draw(kit, show, if model.menuOpen then "Up" else "Down", 13, linkInk(kit))
	arrow.AnchorPoint = E.Vector2.new(1, 0.5)
	arrow.Position = E.UDim2.fromScale(1, 0.5)
	onTap(kit, show, actions.toggleMenu)
	if not model.menuOpen then
		return
	end
	local menu = kit.make("Frame", {
		Name = "Menu",
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order + 1,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Card), kit.list(0) })
	kit.edge(menu)
	local chosen = model.show or MedalView.ALL
	for i, k in kinds do
		local row = kit.make("TextButton", {
			Name = k.id,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1, 0, 0, Tokens.TOUCH),
			Text = "",
			LayoutOrder = i,
			Parent = menu,
		}, { kit.padding(0, Tokens.SPACE.L) })
		row:SetAttribute("Selected", k.id == chosen)
		kit.text("Body", {
			Name = "Check",
			Text = if k.id == chosen then "✓" else "",
			TextColor3 = kit.color(linkInk(kit)),
			AutomaticSize = E.Enum.AutomaticSize.None,
			Size = E.UDim2.new(0, 20, 1, 0),
			Parent = row,
		})
		kit.text("Body", {
			Name = "Name",
			Font = E.Enum.Font[Tokens.TEXT.Title.font],
			Text = k.name,
			AutomaticSize = E.Enum.AutomaticSize.None,
			Position = E.UDim2.fromOffset(20, 0),
			Size = E.UDim2.new(1, -56, 1, 0),
			Parent = row,
		})
		kit.text("Min", {
			Name = "Number",
			Text = tostring(k.count),
			TextColor3 = kit.color(kit.surface.inkMuted),
			TextXAlignment = E.Enum.TextXAlignment.Right,
			AutomaticSize = E.Enum.AutomaticSize.None,
			AnchorPoint = E.Vector2.new(1, 0),
			Position = E.UDim2.fromScale(1, 0),
			Size = E.UDim2.new(0, 36, 1, 0),
			Parent = row,
		})
		onTap(kit, row, function()
			actions.setShow(k.id)
		end)
	end
end

-- The gold outline on a medal the player hasn't looked at yet (and on the open one in its set).
local function newOutline(kit: any, root: any)
	kit.make("UIStroke", {
		Name = "Outline",
		ApplyStrokeMode = kit.env.Enum.ApplyStrokeMode.Border,
		Color = kit.color(Tokens.COLORS.Gold),
		Thickness = 1.5,
		Parent = root,
	})
end

-- One medal in the grid: the medal, its name, then its date or how far along it is. `public`: a
-- medal of another player's, with its name only (their dates and progress are private).
local function tile(
	parent: any,
	order: number,
	columns: number,
	deps: Deps,
	a: any,
	state: State?,
	fresh: boolean,
	open: (string) -> ()
): any
	local kit, E = deps.kit, deps.kit.env
	local gap = Tokens.BETWEEN_CARDS
	local mine = state and state.owned[a.id]
	local locked = state ~= nil and mine == nil
	local root = kit.make("TextButton", {
		Name = a.id,
		AutoButtonColor = false,
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(
			1 / columns,
			-math.ceil(gap * (columns - 1) / columns),
			0,
			if state then AchievementsView.TILE_HEIGHT else AchievementsView.TILE_HEIGHT - 26
		),
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(Tokens.CORNER.Tile) })
	if fresh then
		newOutline(kit, root)
	else
		kit.edge(root)
	end
	local m = deps.medal(root, a, AchievementsView.SIZE.Tile, locked)
	m.AnchorPoint = E.Vector2.new(0.5, 0)
	m.Position = E.UDim2.new(0.5, 0, 0, Tokens.SPACE.M)
	kit.text("Body", {
		Name = "Name",
		Font = E.Enum.Font[Tokens.TEXT.Title.font],
		Text = a.name,
		TextColor3 = kit.color(if locked then kit.surface.inkMuted else kit.surface.ink),
		TextXAlignment = E.Enum.TextXAlignment.Center,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextTruncate = E.Enum.TextTruncate.AtEnd,
		AutomaticSize = E.Enum.AutomaticSize.None,
		Position = E.UDim2.fromOffset(Tokens.SPACE.XS, 92),
		Size = E.UDim2.new(1, -Tokens.SPACE.S, 0, 34),
		Parent = root,
	})
	if not state then
		onTap(kit, root, function()
			open(a.id)
		end)
		return root
	end
	local foot = kit.make("Frame", {
		Name = "Foot",
		BackgroundTransparency = 1,
		Position = E.UDim2.fromOffset(Tokens.SPACE.M, 130),
		Size = E.UDim2.new(1, -Tokens.SPACE.M * 2, 0, 28),
		Parent = root,
	}, { kit.list(Tokens.SPACE.XS, false, true) })
	if mine then
		kit.text("Min", {
			Name = "Earned",
			Text = `Earned {deps.date(mine.at, false)}`,
			TextColor3 = kit.color(goldInk(kit)),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextWrapped = false,
			LayoutOrder = 1,
			Parent = foot,
		})
	else
		local p = MedalView.progress(a, state.stats)
		progressBar(kit, foot, 1, p.fraction, 5)
		progressText(kit, foot, 2, a, p, true).TextXAlignment = E.Enum.TextXAlignment.Center
	end
	onTap(kit, root, function()
		open(a.id)
	end)
	return root
end

-- Medals `columns` across, in rows under `parent`.
local function grid(
	parent: any,
	order: number,
	columns: number,
	deps: Deps,
	medals: { any },
	state: State?,
	unseen: { [string]: boolean }?,
	open: (string) -> ()
): any
	local kit = deps.kit
	local holder = box(kit, parent, "Medals", order, { kit.list(Tokens.BETWEEN_CARDS) })
	local row
	for i, a in medals do
		if (i - 1) % columns == 0 then
			row = box(kit, holder, "Row", i, { kit.list(Tokens.BETWEEN_CARDS, true) })
		end
		tile(row, i, columns, deps, a, state, unseen ~= nil and unseen[a.id] == true, open)
	end
	return holder
end

-- A heading's only medal: one wide card instead of half a row.
local function wideCard(
	parent: any,
	order: number,
	deps: Deps,
	a: any,
	state: State,
	unseen: { [string]: boolean }?,
	open: (string) -> ()
): any
	local kit, E = deps.kit, deps.kit.env
	local mine = state.owned[a.id]
	local root = kit.make("TextButton", {
		Name = a.id,
		AutoButtonColor = false,
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, 84),
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(Tokens.CORNER.Tile), kit.padding(Tokens.SPACE.M) })
	if unseen and unseen[a.id] then
		newOutline(kit, root)
	else
		kit.edge(root)
	end
	local m = deps.medal(root, a, AchievementsView.SIZE.Newest, mine == nil)
	m.AnchorPoint = E.Vector2.new(0, 0.5)
	m.Position = E.UDim2.fromScale(0, 0.5)
	local words = kit.make("Frame", {
		Name = "Words",
		BackgroundTransparency = 1,
		AnchorPoint = E.Vector2.new(0, 0.5),
		Position = E.UDim2.new(0, 58, 0.5, 0),
		Size = E.UDim2.new(1, -58, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		Parent = root,
	}, { kit.list(Tokens.SPACE.XS) })
	kit.text("Title", {
		Name = "Name",
		Text = a.name,
		TextColor3 = kit.color(if mine then kit.surface.ink else kit.surface.inkMuted),
		LayoutOrder = 1,
		Parent = words,
	})
	if mine then
		kit.text("Min", {
			Name = "Earned",
			Text = `Earned {deps.date(mine.at, false)}`,
			TextColor3 = kit.color(goldInk(kit)),
			LayoutOrder = 2,
			Parent = words,
		})
	else
		local p = MedalView.progress(a, state.stats)
		progressBar(kit, words, 2, p.fraction, 5)
		progressText(kit, words, 3, a, p, false)
	end
	onTap(kit, root, function()
		open(a.id)
	end)
	return root
end

-- How many medals across a body this wide (design px) shows.
function AchievementsView.columns(width: number?): number
	return if (width or 0) >= AchievementsView.WIDE then 3 else 2
end

-- Draws the tab into `body` (a list, from `order` on).
--   model:   state, show (a "Show" choice), menuOpen, unseen ({ [id] = true }), width (the body's)
--   actions: open(id), setShow(id), toggleMenu()
-- Returns the next free LayoutOrder.
function AchievementsView.tab(
	body: any,
	order: number,
	deps: Deps,
	model: { [string]: any },
	actions: { [string]: any }
): number
	local kit = deps.kit
	local A = deps.achievements
	local state: State = model.state
	summary(body, order, deps, state, actions.open)
	order += 1
	local close = MedalView.closest(A.LIST, state.owned, state.stats)
	if #close > 0 then
		caption(kit, body, order, "CLOSE TO EARNING")
		closeRows(body, order + 1, deps, state, close, actions.open)
		order += 2
	end
	allHeading(body, order, deps, state, model, actions)
	order += 2
	local columns = AchievementsView.columns(model.width)
	local sections = MedalView.sections(A.LIST, state.owned, A.CATEGORIES, model.show, deps.districts)
	for _, s in sections do
		-- (the heading's name, so the app can scroll to it: Fitness's "Running Club medals")
		headingLine(kit, body, order, "Title", s.title, kit.surface.ink, `{s.got} of {s.count}`):SetAttribute(
			"Section",
			s.key
		)
		if #s.medals == 1 then
			wideCard(body, order + 1, deps, s.medals[1], state, model.unseen, actions.open)
		else
			grid(body, order + 1, columns, deps, s.medals, state, model.unseen, actions.open)
		end
		order += 2
	end
	return order
end

----------------------------------------------------------------------------------------------------
-- A medal's own page
----------------------------------------------------------------------------------------------------

-- "Show on my card": the whole row is the switch.
local function cardSwitch(
	body: any,
	order: number,
	deps: Deps,
	model: { [string]: any },
	id: string,
	set: (string, boolean) -> ()
)
	local kit, E = deps.kit, deps.kit.env
	local on = model.picked == true
	local full = not on and (model.pickedCount or 0) >= MedalView.CARD_MAX
	local row = kit.make("TextButton", {
		Name = "ShowOnCard",
		AutoButtonColor = false,
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		Text = "",
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Card), kit.padding(Tokens.INSIDE_CARD) })
	row:SetAttribute("On", on)
	kit.edge(row)
	local words = box(kit, row, "Words", 1, { kit.list(2) })
	words.Size = E.UDim2.new(1, -60, 0, 0)
	kit.text("Title", { Name = "Title", Text = "Show on my card", LayoutOrder = 1, Parent = words })
	kit.text("Min", {
		Name = "Note",
		Text = if full
			then `You're showing {MedalView.CARD_MAX}. Turn one off first.`
			else `Up to {MedalView.CARD_MAX}, for other players`,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 2,
		Parent = words,
	})
	Parts.switch(kit, row, on, full)
	onTap(
		kit,
		row,
		if full
			then nil
			else function()
				set(id, not on)
			end
	)
end

-- The rest of a medal's set, each a tap away, and the next one to earn.
local function setCard(
	body: any,
	order: number,
	deps: Deps,
	a: any,
	set: { any },
	state: State,
	open: (string) -> ()
)
	local kit, E = deps.kit, deps.kit.env
	local card = kit.card(body, { name = "Set", order = order })
	local got = 0
	for _, b in set do
		if state.owned[b.id] then
			got += 1
		end
	end
	local title = string.upper(MedalView.sectionKey(a, deps.districts))
	headingLine(kit, card, 1, "Min", title, kit.surface.inkMuted, `{got} of {#set}`)
	-- each medal keeps a full touch target, so a long set takes a second row on a small phone
	local cells = box(kit, card, "Medals", 2, {
		kit.make("UIGridLayout", {
			CellSize = E.UDim2.fromOffset(Tokens.TOUCH, Tokens.TOUCH),
			CellPadding = E.UDim2.fromOffset(0, Tokens.SPACE.XS),
			SortOrder = E.Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, b in set do
		local current = b.id == a.id
		local cell = kit.make("TextButton", {
			Name = b.id,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = E.UDim2.fromOffset(Tokens.TOUCH, Tokens.TOUCH),
			Text = "",
			LayoutOrder = i,
			Parent = cells,
		}, { kit.corner(Tokens.CORNER.Tile) })
		if current then
			newOutline(kit, cell)
		end
		local m = deps.medal(cell, b, AchievementsView.SIZE.Set, state.owned[b.id] == nil)
		m.AnchorPoint = E.Vector2.new(0.5, 0.5)
		m.Position = E.UDim2.fromScale(0.5, 0.5)
		onTap(
			kit,
			cell,
			if current
				then nil
				else function()
					open(b.id)
				end
		)
	end
	local nextUp = MedalView.nextIn(set, state.owned)
	if nextUp and nextUp.id ~= a.id then
		local p = MedalView.progress(nextUp, state.stats)
		kit.text("Min", {
			Name = "Next",
			Text = `Next: {nextUp.name} · {MedalView.moreText(nextUp, p)}`,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 3,
			Parent = card,
		})
	end
end

-- The medal large with its metal named, then its name, kind and how it's earned. Returns the next
-- free LayoutOrder.
local function about(body: any, order: number, deps: Deps, a: any, locked: boolean): number
	local kit, E = deps.kit, deps.kit.env
	local A = deps.achievements
	local hero = kit.make("Frame", {
		Name = "Hero",
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, 150),
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Card) })
	kit.edge(hero)
	local style = A.RARITIES[a.rarity]
	kit.make("Frame", {
		Name = "Metal",
		BackgroundColor3 = kit.color(style.face[2]),
		Position = E.UDim2.fromOffset(Tokens.SPACE.M, Tokens.SPACE.M),
		Size = E.UDim2.fromOffset(0, 22),
		AutomaticSize = E.Enum.AutomaticSize.X,
		Parent = hero,
	}, {
		kit.corner(nil),
		kit.padding(0, Tokens.SPACE.S),
		kit.text("Min", {
			Name = "Label",
			Text = MedalView.metalName(a, A.RARITIES),
			TextColor3 = kit.color(style.ink),
			TextWrapped = false,
			Size = E.UDim2.fromOffset(0, 22),
			AutomaticSize = E.Enum.AutomaticSize.X,
		}),
	})
	local m = deps.medal(hero, a, AchievementsView.SIZE.Page, locked)
	m.AnchorPoint = E.Vector2.new(0.5, 0.5)
	m.Position = E.UDim2.fromScale(0.5, 0.5)

	local words = box(kit, body, "About", order + 1, { kit.list(Tokens.SPACE.XS) })
	kit.text("Display", { Name = "Name", Text = a.name, LayoutOrder = 1, Parent = words })
	kit.text("Body", {
		Name = "Kind",
		Font = E.Enum.Font[Tokens.TEXT.Title.font],
		Text = MedalView.kindLine(a, A.CATEGORIES, deps.districts),
		TextColor3 = kit.color(goldInk(kit)),
		LayoutOrder = 2,
		Parent = words,
	})
	kit.text("Body", {
		Name = "Description",
		Text = a.description,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 3,
		Parent = words,
	})
	return order + 2
end

-- Draws one medal's page into `body`.
--   model:   id, state, canPick (the server keeps card medals), picked, pickedCount
--   actions: open(id) another medal of the set, setCard(id, on)
-- Returns the next free LayoutOrder.
function AchievementsView.page(
	body: any,
	order: number,
	deps: Deps,
	model: { [string]: any },
	actions: { [string]: any }
): number
	local kit, E = deps.kit, deps.kit.env
	local A = deps.achievements
	local a = A.byId[model.id]
	if not a then
		return order
	end
	local state: State = model.state
	local mine = state.owned[a.id]
	order = about(body, order, deps, a, mine == nil)
	if mine then
		local card = kit.card(body, { name = "Earned", order = order })
		kit.text("Title", {
			Name = "When",
			Text = `✓  Earned {deps.date(mine.at, true)}`,
			LayoutOrder = 1,
			Parent = card,
		})
		if mine.backfilled then
			kit.text("Min", {
				Name = "Past",
				Text = "For your past progress",
				TextColor3 = kit.color(kit.surface.inkMuted),
				LayoutOrder = 2,
				Parent = card,
			})
		end
		order += 1
		if model.canPick then
			cardSwitch(body, order, deps, model, a.id, actions.setCard)
			order += 1
		end
	else
		local p = MedalView.progress(a, state.stats)
		local units = if p.target == 1 then a.requirement.unit else a.requirement.units
		local card = kit.card(body, { name = "Progress", order = order })
		local number = box(kit, card, "Number", 1, { kit.list(Tokens.SPACE.XS, true) })
		kit.text("Hero", {
			Name = "Current",
			Text = MedalView.number(p.current),
			TextWrapped = false,
			Size = E.UDim2.fromOffset(0, 0),
			AutomaticSize = E.Enum.AutomaticSize.XY,
			LayoutOrder = 1,
			Parent = number,
		})
		local target = kit.text("Title", {
			Name = "Target",
			Text = `of {MedalView.number(p.target)} {units}`,
			TextWrapped = false,
			TextColor3 = kit.color(kit.surface.inkMuted),
			Size = E.UDim2.fromOffset(0, 0),
			AutomaticSize = E.Enum.AutomaticSize.XY,
			LayoutOrder = 2,
			Parent = number,
		})
		Parts.baseline(kit, number, target, 6)
		progressBar(kit, card, 2, p.fraction, 8)
		kit.text("Min", {
			Name = "Left",
			Text = `{MedalView.number(p.left)} more to go`,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 3,
			Parent = card,
		})
		order += 1
	end

	local set = MedalView.setOf(a, A.LIST, deps.districts)
	if #set > 1 then
		setCard(body, order, deps, a, set, state, actions.open)
		order += 1
	end
	return order
end

-- Another player's medal, opened from their card: what it is and how it's earned. No date or
-- progress, which stay private: `note` says so.
function AchievementsView.publicPage(body: any, order: number, deps: Deps, id: string, note: string): number
	local kit = deps.kit
	local a = deps.achievements.byId[id]
	if not a then
		return order
	end
	order = about(body, order, deps, a, false)
	kit.text("Min", {
		Name = "Note",
		Text = note,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = order,
		Parent = body,
	})
	return order + 1
end

----------------------------------------------------------------------------------------------------
-- A player's card
----------------------------------------------------------------------------------------------------

-- The case on a player's card: up to three medals and "See all".
--   model:   shown ({ id }), earned (how many they have), total
--   actions: open(id), seeAll()
function AchievementsView.case(
	parent: any,
	order: number,
	deps: Deps,
	model: { [string]: any },
	actions: { [string]: any }
): any
	-- the case is the kit's dark card on every page, so it's drawn with the charcoal inks
	local kit, E = deps.kit.variant({ surface = "Dark" }), deps.kit.env
	local A = deps.achievements
	local card = kit.card(parent, { name = "MedalCase", kind = "Hero", order = order })
	headingLine(kit, card, 1, "Min", "ACHIEVEMENTS", Tokens.COLORS.Gold, `{model.earned} of {model.total}`)
	local shown = MedalView.known(model.shown, A.LIST)
	if #shown == 0 then
		kit.text("Body", {
			Name = "Empty",
			Text = "No medals yet.",
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = card,
		})
		return card
	end
	local row = box(kit, card, "Medals", 2, {
		kit.make("UIListLayout", {
			FillDirection = E.Enum.FillDirection.Horizontal,
			HorizontalAlignment = E.Enum.HorizontalAlignment.Center,
			SortOrder = E.Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, id in shown do
		if i > MedalView.CARD_MAX then
			break
		end
		local a = A.byId[id]
		local cell = kit.make("TextButton", {
			Name = id,
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = E.UDim2.new(1 / MedalView.CARD_MAX, 0, 0, 108),
			Text = "",
			LayoutOrder = i,
			Parent = row,
		})
		local m = deps.medal(cell, a, AchievementsView.SIZE.Card, false)
		m.AnchorPoint = E.Vector2.new(0.5, 0)
		m.Position = E.UDim2.fromScale(0.5, 0)
		kit.text("Min", {
			Name = "Name",
			Text = a.name,
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextYAlignment = E.Enum.TextYAlignment.Top,
			AutomaticSize = E.Enum.AutomaticSize.None,
			Position = E.UDim2.fromOffset(0, 72),
			Size = E.UDim2.new(1, 0, 0, 36),
			Parent = cell,
		})
		onTap(kit, cell, function()
			actions.open(id)
		end)
	end
	if model.earned > #shown then
		kit.button(card, {
			name = "SeeAll",
			text = `See all {model.earned} medals ›`,
			variant = "Secondary",
			accent = Tokens.COLORS.Gold,
			order = 3,
			onTap = actions.seeAll,
		})
	end
	return card
end

-- "See all" on a player's card: every medal they've earned, by name.
function AchievementsView.earnedList(
	body: any,
	order: number,
	deps: Deps,
	ids: { string },
	width: number?,
	open: (string) -> ()
): number
	local A = deps.achievements
	local has: { [string]: boolean } = {}
	for _, id in ids do
		has[id] = true
	end
	local medals = {}
	for _, a in A.LIST do
		if has[a.id] then
			table.insert(medals, a)
		end
	end
	grid(body, order, AchievementsView.columns(width), deps, medals, nil, nil, open)
	return order + 1
end

return AchievementsView
