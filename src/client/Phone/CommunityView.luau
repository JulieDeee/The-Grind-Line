--!strict
-- The Community app's Events and Fitness screens, drawn with the phone kit (Julie approved the look
-- on 2026-12-23: pictures D and E of the Community proposal, on the charcoal page):
--   * header and tabs: the app's icon and name, and the three tabs ("Achievements" is the longest,
--     so the tabs aren't equal). The Achievements tab itself is Phone/AchievementsView;
--   * events: the event that's on (or the next one) leads, then the others in time order, the
--     week's goals and the board's top three. On a sideways phone the first two sit side by side;
--   * eventPage: everything about one event;
--   * board: the week's top ten; levels: every Fitness level's walking speed;
--   * fitness: the level, the walking speed, the runs, how to earn more and the club's medals.
-- What to show comes in as plain tables from CommunityApp, which holds the state and the times.
-- Countdowns are handed to `actions.live` so the app can tick them without drawing again. Colours,
-- text sizes and corners are the kit's. Lune builds and checks these screens off Studio.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")
local Glyphs = if script then require(script.Parent.Glyphs) else (require :: any)("./Glyphs")

type RGB = { number }

export type Deps = {
	kit: any, -- KitModule.new(env, { surface, accent })
	icon: (parent: any, size: number) -> any, -- the app's own icon, as on the home screen
	medal: ((parent: any, a: any, size: number, locked: boolean) -> any)?, -- Medal.new
}

-- One event, as the screens show it.
export type EventModel = {
	id: string,
	name: string,
	image: string?,
	glyph: string, -- drawn when it has no picture (Glyphs.SHAPES)
	phase: "Upcoming" | "Gathering" | "In Progress",
	clock: string, -- the countdown: "0:40"
	starts: string, -- its next start on the player's clock: "4:00"
	away: string, -- "in 15 min"
	level: number,
	locked: boolean, -- the player is below its level
	reminder: boolean?, -- nil: it has none
	reminderTimes: string, -- "5 min and 1 min"
	directions: "Go" | "Stop" | "None",
	canInvite: boolean,
	here: { count: string, who: string }?, -- "3 here", "Maya, Theo and you"
	part: string?, -- this player's part in it, or why they can't join yet
	meeting: string,
	route: { title: string, text: string }?,
	gives: { title: string, text: string },
	howLong: string,
	blurb: string,
	xp: string?, -- the Fitness XP it gives: "+65 to 110 XP"
}

export type Actions = { [string]: any }

local CommunityView = {}

CommunityView.TABS = {
	{ id = "Events", label = "Events", share = 0.25 },
	{ id = "Fitness", label = "Fitness", share = 0.26 },
	{ id = "Achievements", label = "Achievements", share = 0.49 },
}
-- A body at least this wide shows the lead event and what's coming up side by side.
CommunityView.SIDE_BY_SIDE = 340
-- A lead card at least this wide has room for Invite beside Directions.
CommunityView.TWO_BUTTONS = 200

local THUMB = 46

----------------------------------------------------------------------------------------------------
-- Pieces
----------------------------------------------------------------------------------------------------

-- Text with no wrap, as wide as its words.
local function words(kit: any, style: string, props: { [string]: any }): any
	local E = kit.env
	props.TextWrapped = false
	props.AutomaticSize = E.Enum.AutomaticSize.XY
	props.Size = E.UDim2.fromOffset(0, 0)
	return kit.text(style, props)
end

local function bold(kit: any): any
	return kit.env.Enum.Font[Tokens.TEXT.Title.font]
end

local function rich(ink: RGB, text: string): string
	return `<font color="rgb({ink[1]},{ink[2]},{ink[3]})"><b>{text}</b></font>`
end

-- "4:00 · in 15 min", the time standing out.
function CommunityView.whenText(kit: any, starts: string, away: string): string
	return `{rich(kit.surface.ink, starts)} · {away}`
end

-- A blue (or soft blue) button with a drawn icon before its words.
local function actionButton(
	kit: any,
	parent: any,
	order: number,
	props: {
		name: string,
		text: string,
		glyph: string?,
		soft: boolean?,
		width: any,
		onTap: () -> (),
	}
): any
	local E = kit.env
	local link = Parts.linkInk(kit)
	local ink = if props.soft then link else Tokens.COLORS.White
	local b = kit.make("TextButton", {
		Name = props.name,
		AutoButtonColor = false,
		BackgroundColor3 = kit.color(if props.soft then Tokens.tint(link, kit.surface) else kit.accent),
		Size = E.UDim2.new(props.width, E.UDim.new(0, Tokens.TOUCH)),
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	}, {
		kit.corner(Tokens.CORNER.Button),
		kit.make("UIListLayout", {
			FillDirection = E.Enum.FillDirection.Horizontal,
			HorizontalAlignment = E.Enum.HorizontalAlignment.Center,
			VerticalAlignment = E.Enum.VerticalAlignment.Center,
			Padding = E.UDim.new(0, 6),
			SortOrder = E.Enum.SortOrder.LayoutOrder,
		}),
	})
	if props.glyph then
		Glyphs.draw(kit, b, props.glyph, 15, ink).LayoutOrder = 1
	end
	words(kit, "Title", {
		Name = "Label",
		Text = props.text,
		TextColor3 = kit.color(ink),
		LayoutOrder = 2,
		Parent = b,
	})
	Parts.onTap(kit, b, props.onTap)
	return b
end

-- An event's picture, or its drawn icon on a soft blue until it has one.
local function picture(
	kit: any,
	parent: any,
	m: EventModel,
	size: any,
	radius: number,
	glyphSize: number
): any
	local E = kit.env
	local link = Parts.linkInk(kit)
	local pic = kit.make("ImageLabel", {
		Name = "Picture",
		BackgroundColor3 = kit.color(
			Tokens.tint(if m.locked then kit.surface.inkMuted else link, kit.surface)
		),
		Image = if m.locked then "" else m.image or "",
		ScaleType = E.Enum.ScaleType.Crop,
		Size = size,
		Parent = parent,
	}, { kit.corner(radius) })
	if m.locked or not m.image then
		local icon = Glyphs.draw(
			kit,
			pic,
			if m.locked then "Lock" else m.glyph,
			glyphSize,
			if m.locked then kit.surface.inkMuted else link
		)
		icon.AnchorPoint = E.Vector2.new(0.5, 0.5)
		icon.Position = E.UDim2.fromScale(0.5, 0.5)
	end
	return pic
end

-- The event's status on its picture: "Gathering" in gold, "On now" in blue, "Upcoming" quiet.
local function statusPill(kit: any, parent: any, phase: string)
	local E, C = kit.env, Tokens.COLORS
	local fill: RGB, ink: RGB, text = C.CharcoalDeep, C.InkOnDark, "Upcoming"
	if phase == "Gathering" then
		fill, ink, text = C.Gold, Tokens.mix(C.Gold, { 0, 0, 0 }, 0.75), "Gathering"
	elseif phase == "In Progress" then
		fill, ink, text = C.RoyalBlue, C.White, "On now"
	end
	local pill = kit.make("Frame", {
		Name = "Status",
		BackgroundColor3 = kit.color(fill),
		BackgroundTransparency = if phase == "Upcoming" then 0.2 else 0,
		Position = E.UDim2.fromOffset(9, 9),
		Size = E.UDim2.fromOffset(0, 24),
		AutomaticSize = E.Enum.AutomaticSize.X,
		ZIndex = 3,
		Parent = parent,
	}, { kit.corner(nil), kit.padding(0, 10), kit.list(5, true) })
	pill:SetAttribute("Phase", phase)
	if phase ~= "Upcoming" then
		kit.make("Frame", {
			Name = "Dot",
			BackgroundColor3 = kit.color(ink),
			Size = E.UDim2.fromOffset(7, 7),
			LayoutOrder = 1,
			ZIndex = 3,
			Parent = pill,
		}, { kit.corner(nil) })
	end
	kit.text("Min", {
		Name = "Label",
		Font = bold(kit),
		Text = text,
		TextColor3 = kit.color(ink),
		TextWrapped = false,
		Size = E.UDim2.fromOffset(0, 24),
		AutomaticSize = E.Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 3,
		Parent = pill,
	})
end

-- The picture darkens toward its foot, so the event's name reads on it.
local function shade(kit: any, pic: any, radius: number)
	local E = kit.env
	local cover = kit.make("Frame", {
		Name = "Shade",
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.fromScale(1, 1),
		Parent = pic,
	}, { kit.corner(radius) })
	local S, K = E.NumberSequence, E.NumberSequenceKeypoint
	if S and K then
		kit.make("UIGradient", {
			Rotation = 90,
			Transparency = S.new({ K.new(0, 1), K.new(0.35, 1), K.new(1, 0) }),
			Parent = cover,
		})
	else
		cover.BackgroundTransparency = 0.6
	end
end

-- The countdown and what it counts to. `caption`: "until it starts".
local function countdown(
	kit: any,
	parent: any,
	order: number,
	m: EventModel,
	caption: string,
	actions: Actions
)
	local line = Parts.box(kit, parent, "Countdown", order, { kit.list(6, true) })
	local label = words(kit, "Display", { Name = "Clock", Text = m.clock, LayoutOrder = 1, Parent = line })
	actions.live(m.id, "Clock", label)
	local until_ = words(kit, "Body", {
		Name = "Until",
		Font = bold(kit),
		Text = caption,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 2,
		Parent = line,
	})
	Parts.baseline(kit, line, until_, 3)
end

-- Who's there, and this player's part in it.
local function people(kit: any, parent: any, order: number, m: EventModel)
	local E = kit.env
	if m.here then
		local line = Parts.box(kit, parent, "Here", order)
		Glyphs.draw(kit, line, "People", 15, kit.surface.inkMuted)
		kit.text("Min", {
			Name = "Who",
			RichText = true,
			Text = `{rich(kit.surface.ink, m.here.count .. ":")} {m.here.who}`,
			TextColor3 = kit.color(kit.surface.inkMuted),
			Position = E.UDim2.fromOffset(22, 0),
			Size = E.UDim2.new(1, -22, 0, 0),
			Parent = line,
		})
	end
	if m.part then
		kit.text("Min", {
			Name = "Part",
			Font = bold(kit),
			Text = m.part,
			TextColor3 = kit.color(Parts.linkInk(kit)),
			LayoutOrder = order + 1,
			Parent = parent,
		})
	end
end

-- Directions (or Stop) and Invite, side by side when there's room.
local function eventButtons(
	kit: any,
	parent: any,
	order: number,
	m: EventModel,
	actions: Actions,
	label: string,
	invite: boolean
)
	local E = kit.env
	local go = m.directions ~= "None"
	if not go and not invite then
		return
	end
	local row = Parts.box(kit, parent, "Buttons", order, { kit.list(Tokens.TOUCH_GAP, true) })
	if go then
		local stop = m.directions == "Stop"
		actionButton(kit, row, 1, {
			name = "Directions",
			text = if stop then "Stop" else label,
			glyph = if stop then nil else "Arrow",
			soft = stop,
			width = if invite then E.UDim.new(1, -92 - Tokens.TOUCH_GAP) else E.UDim.new(1, 0),
			onTap = function()
				actions.directions(m.id)
			end,
		})
	end
	if invite then
		actionButton(kit, row, 2, {
			name = "Invite",
			text = "Invite",
			glyph = "Plus",
			soft = true,
			width = if go then E.UDim.new(0, 92) else E.UDim.new(1, 0),
			onTap = function()
				actions.invite(m.id)
			end,
		})
	end
end

----------------------------------------------------------------------------------------------------
-- The header and the tabs
----------------------------------------------------------------------------------------------------

function CommunityView.header(body: any, order: number, deps: Deps, title: string)
	local kit, E = deps.kit, deps.kit.env
	local line = kit.make("Frame", {
		Name = "AppHeader",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 36),
		LayoutOrder = order,
		Parent = body,
	}, { kit.list(10, true) })
	deps.icon(line, 34).LayoutOrder = 1
	words(kit, "Display", { Name = "Title", Text = title, LayoutOrder = 2, Parent = line })
end

-- model: selected (a tab's id), dot (the Achievements tab has something new)
function CommunityView.tabs(
	body: any,
	order: number,
	deps: Deps,
	model: { selected: string, dot: boolean },
	onSelect: (string) -> ()
): any
	local kit, E = deps.kit, deps.kit.env
	local bar = kit.make("Frame", {
		Name = "Tabs",
		BackgroundColor3 = kit.color(kit.surface.card),
		Size = E.UDim2.new(1, 0, 0, Tokens.TOUCH + 6),
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Tile + 2), kit.padding(3), kit.list(0, true) })
	kit.edge(bar)
	for i, t in CommunityView.TABS do
		local on = t.id == model.selected
		local b = kit.make("TextButton", {
			Name = t.id,
			AutoButtonColor = false,
			BackgroundColor3 = kit.color(Parts.trackInk(kit)),
			BackgroundTransparency = if on then 0 else 1,
			Size = E.UDim2.fromScale(t.share, 1),
			Text = "",
			LayoutOrder = i,
			Parent = bar,
		}, {
			kit.corner(Tokens.CORNER.Button - 1),
			kit.make("UIListLayout", {
				FillDirection = E.Enum.FillDirection.Horizontal,
				HorizontalAlignment = E.Enum.HorizontalAlignment.Center,
				VerticalAlignment = E.Enum.VerticalAlignment.Center,
				Padding = E.UDim.new(0, 5),
				SortOrder = E.Enum.SortOrder.LayoutOrder,
			}),
		})
		b:SetAttribute("Selected", on)
		words(kit, "Body", {
			Name = "Label",
			Font = bold(kit),
			Text = t.label,
			TextColor3 = kit.color(if on then kit.surface.ink else kit.surface.inkMuted),
			LayoutOrder = 1,
			Parent = b,
		})
		if t.id == "Achievements" and model.dot then
			kit.make("Frame", {
				Name = "NewDot",
				BackgroundColor3 = kit.color(Tokens.COLORS.NewDot),
				Size = E.UDim2.fromOffset(8, 8),
				LayoutOrder = 2,
				Parent = b,
			}, { kit.corner(nil) })
		end
		Parts.onTap(
			kit,
			b,
			if on
				then nil
				else function()
					onSelect(t.id)
				end
		)
	end
	return bar
end

----------------------------------------------------------------------------------------------------
-- Events
----------------------------------------------------------------------------------------------------

-- The event that's on, or the next one: its picture, the countdown, who's there and Directions.
local function leadCard(
	parent: any,
	order: number,
	deps: Deps,
	m: EventModel,
	width: number,
	actions: Actions
): any
	local kit, E = deps.kit, deps.kit.env
	local card = Parts.panel(kit, parent, m.id, order, "TextButton")
	kit.list(0).Parent = card
	local small = width < CommunityView.TWO_BUTTONS
	local pic = picture(kit, card, m, E.UDim2.new(1, 0, 0, if small then 84 else 112), Tokens.CORNER.Card, 40)
	pic.LayoutOrder = 1
	if m.image and not m.locked then
		shade(kit, pic, Tokens.CORNER.Card)
	end
	statusPill(kit, pic, m.phase)
	kit.text(if small then "Title" else "Heading", {
		Name = "Name",
		Text = m.name,
		TextColor3 = kit.color(if m.image then Tokens.COLORS.White else kit.surface.ink),
		AnchorPoint = E.Vector2.new(0, 1),
		Position = E.UDim2.new(0, Tokens.SPACE.M, 1, -Tokens.SPACE.S),
		Size = E.UDim2.new(1, -Tokens.SPACE.M * 2, 0, 0),
		ZIndex = 3,
		Parent = pic,
	})
	local inside = Parts.box(
		kit,
		card,
		"Inside",
		2,
		{ kit.padding(Tokens.SPACE.S, Tokens.SPACE.M, Tokens.SPACE.M), kit.list(6) }
	)
	countdown(
		kit,
		inside,
		1,
		m,
		if m.phase == "In Progress" then "left" elseif small then "to go" else "until it starts",
		actions
	)
	if not small then
		people(kit, inside, 2, m)
	end
	eventButtons(kit, inside, 4, m, actions, "Directions", m.canInvite and not small)
	Parts.onTap(kit, card, function()
		actions.open(m.id)
	end)
	return card
end

-- One event in a list: its picture, name, when it starts, and the bell (or, on Fitness, the XP it
-- gives). An event above the player's level is one grey line.
local function eventRow(
	parent: any,
	order: number,
	deps: Deps,
	m: EventModel,
	actions: Actions,
	kind: "Bell" | "Xp" | "Plain"
): any
	local kit, E = deps.kit, deps.kit.env
	-- (with its XP it has three lines or, where a long name wraps, four: as tall as its words)
	local grows = kind == "Xp" and not m.locked
	local height = if grows then 0 elseif m.locked then 64 else 76
	local row = kit.make("TextButton", {
		Name = m.id,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, height),
		AutomaticSize = if grows then E.Enum.AutomaticSize.Y else E.Enum.AutomaticSize.None,
		Text = "",
		LayoutOrder = order,
		Parent = parent,
	})
	row:SetAttribute("Locked", m.locked)
	local pic = picture(kit, row, m, E.UDim2.fromOffset(THUMB, THUMB), Tokens.CORNER.Tile, 22)
	pic.AnchorPoint = E.Vector2.new(0, 0.5)
	pic.Position = E.UDim2.new(0, 9, 0.5, 0)
	local bell = kind == "Bell" and not m.locked and m.reminder ~= nil
	local right = if bell then Tokens.TOUCH elseif kind == "Xp" and not m.locked then 26 else 10
	local left = 9 + THUMB + 11
	local text = kit.make("Frame", {
		Name = "Words",
		BackgroundTransparency = 1,
		AnchorPoint = E.Vector2.new(0, if grows then 0 else 0.5),
		Position = if grows then E.UDim2.fromOffset(left, 0) else E.UDim2.new(0, left, 0.5, 0),
		Size = E.UDim2.new(1, -left - right, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		Parent = row,
	}, { kit.list(2), if grows then kit.padding(10, 0) else nil })
	kit.text("Title", {
		Name = "Name",
		Text = m.name,
		TextColor3 = kit.color(if m.locked then kit.surface.inkMuted else kit.surface.ink),
		LayoutOrder = 1,
		Parent = text,
	})
	if m.locked then
		kit.text("Min", {
			Name = "Opens",
			Text = `Opens at Level {m.level}`,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = text,
		})
	else
		local when = kit.text("Min", {
			Name = "When",
			RichText = true,
			Text = if m.phase == "Upcoming"
				then CommunityView.whenText(kit, m.starts, m.away)
				else rich(kit.surface.ink, if m.phase == "Gathering" then "Gathering now" else "On now"),
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = text,
		})
		if m.phase == "Upcoming" then
			actions.live(m.id, "When", when)
		end
		if kind == "Xp" and m.xp then
			kit.text("Body", {
				Name = "Xp",
				Font = bold(kit),
				Text = m.xp,
				TextColor3 = kit.color(Parts.goldInk(kit)),
				LayoutOrder = 3,
				Parent = text,
			})
		end
	end
	if bell then
		local b = kit.make("TextButton", {
			Name = "Bell",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			AnchorPoint = E.Vector2.new(1, 0.5),
			Position = E.UDim2.fromScale(1, 0.5),
			Size = E.UDim2.fromOffset(Tokens.TOUCH, Tokens.TOUCH),
			Text = "",
			ZIndex = 2,
			Parent = row,
		})
		b:SetAttribute("On", m.reminder)
		local icon = Glyphs.draw(
			kit,
			b,
			if m.reminder then "Bell" else "BellOff",
			18,
			if m.reminder then Parts.linkInk(kit) else kit.surface.inkMuted
		)
		icon.AnchorPoint = E.Vector2.new(0.5, 0.5)
		icon.Position = E.UDim2.fromScale(0.5, 0.5)
		Parts.onTap(kit, b, function()
			actions.remind(m.id, not m.reminder)
		end)
	elseif kind == "Xp" and not m.locked then
		Parts.chevron(kit, row).Position = E.UDim2.new(1, -Tokens.SPACE.M, 0.5, 0)
	end
	Parts.onTap(kit, row, function()
		actions.open(m.id)
	end)
	return row
end

local function eventList(
	parent: any,
	order: number,
	deps: Deps,
	events: { EventModel },
	actions: Actions,
	kind: "Bell" | "Xp" | "Plain"
): any
	local kit = deps.kit
	local card = Parts.panel(kit, parent, "List", order)
	kit.list(0).Parent = card
	for i, m in events do
		if i > 1 then
			Parts.divider(kit, card, i * 2 - 1)
		end
		eventRow(card, i * 2, deps, m, actions, kind)
	end
	return card
end

-- A link at the foot of a card: "See the top 10 ›".
local function moreRow(kit: any, card: any, order: number, name: string, text: string, onTap: () -> ())
	local E = kit.env
	Parts.divider(kit, card, order)
	local row = kit.make("TextButton", {
		Name = name,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, Tokens.TOUCH),
		Text = "",
		LayoutOrder = order + 1,
		Parent = card,
	}, { kit.padding(0, Tokens.SPACE.M) })
	kit.text("Body", {
		Name = "Label",
		Font = bold(kit),
		Text = text,
		TextColor3 = kit.color(Parts.linkInk(kit)),
		AutomaticSize = E.Enum.AutomaticSize.None,
		Size = E.UDim2.new(1, -20, 1, 0),
		Parent = row,
	})
	Parts.chevron(kit, row).TextColor3 = kit.color(Parts.linkInk(kit))
	Parts.onTap(kit, row, onTap)
end

-- model.goals: rows ({ text, progress, target, done }), completed, weeks
local function goalsCard(body: any, order: number, deps: Deps, g: { [string]: any })
	local kit, E = deps.kit, deps.kit.env
	local dark = Parts.isDark(kit)
	local card = Parts.panel(kit, body, "Goals", order)
	kit.list(0).Parent = card
	for i, goal in g.rows do
		if i > 1 then
			Parts.divider(kit, card, i * 2 - 1)
		end
		local row = Parts.box(kit, card, "Goal", i * 2, { kit.padding(9, 13), kit.list(6) })
		local line = Parts.box(kit, row, "Line", 1)
		kit.text("Body", { Name = "Text", Text = goal.text, Size = E.UDim2.new(1, -56, 0, 0), Parent = line })
		kit.text("Body", {
			Name = "Got",
			Font = bold(kit),
			Text = if goal.done then "Done" else `{goal.progress} of {goal.target}`,
			TextColor3 = kit.color(
				if goal.done
					then (if dark then Tokens.COLORS.MoneyOnDark else Tokens.COLORS.Money)
					else kit.surface.ink
			),
			TextXAlignment = E.Enum.TextXAlignment.Right,
			TextWrapped = false,
			AnchorPoint = E.Vector2.new(1, 0),
			Position = E.UDim2.fromScale(1, 0),
			Size = E.UDim2.fromOffset(52, 0),
			Parent = line,
		})
		Parts.bar(
			kit,
			row,
			2,
			if goal.done then 1 else goal.progress / math.max(1, goal.target),
			5,
			if goal.done then Tokens.COLORS.Money else Tokens.COLORS.NewDot
		)
	end
	Parts.divider(kit, card, 90)
	local foot = Parts.box(kit, card, "Gift", 91, { kit.padding(9, 13) })
	kit.make("UISizeConstraint", { MinSize = E.Vector2.new(0, 48), Parent = foot })
	Parts.chip(kit, foot, "Award")
	local weeks = tonumber(g.weeks) or 0
	local count = if weeks > 0 then ` · {weeks} {if weeks == 1 then "week" else "weeks"} so far` else ""
	kit.text("Min", {
		Name = "Text",
		Text = if g.completed
			then `All three done. Your gift is in your things{count}`
			else `All three: a gift and a week on your profile{count}`,
		TextColor3 = kit.color(kit.surface.inkMuted),
		AnchorPoint = E.Vector2.new(0, 0.5),
		Position = E.UDim2.new(0, 39, 0.5, 0),
		Size = E.UDim2.new(1, -39, 0, 0),
		Parent = foot,
	})
end

-- The player's place, then the board's lines (Community.boardRows).
local function boardCard(body: any, order: number, deps: Deps, b: { [string]: any }): any
	local kit, E = deps.kit, deps.kit.env
	local card = Parts.panel(kit, body, "Board", order)
	kit.list(0).Parent = card
	local top = Parts.box(kit, card, "Place", 1, { kit.padding(10, 13, 6), kit.list(2) })
	local line = Parts.box(kit, top, "Line", 1, { kit.list(6, true) })
	words(kit, "Heading", { Name = "You", Text = b.place, LayoutOrder = 1, Parent = line })
	if b.jobs > 0 then
		local jobs = words(kit, "Body", {
			Name = "Jobs",
			Font = bold(kit),
			Text = `{b.jobs} {if b.jobs == 1 then "job" else "jobs"}`,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = line,
		})
		Parts.baseline(kit, line, jobs, 2)
	else
		kit.text("Min", {
			Name = "Join",
			Text = "Finish a job this week to join it.",
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = top,
		})
	end
	if #b.rows == 0 then
		local none = Parts.box(kit, card, "Empty", 2, { kit.padding(4, 13, 12) })
		kit.text("Body", {
			Name = "Text",
			Text = "Nobody has finished a job yet this week.",
			TextColor3 = kit.color(kit.surface.inkMuted),
			Parent = none,
		})
	end
	for i, r in b.rows do
		local row = kit.make("Frame", {
			Name = "Row",
			BackgroundColor3 = kit.color(Tokens.tint(Parts.linkInk(kit), kit.surface)),
			BackgroundTransparency = if r.me then 0 else 1,
			BorderSizePixel = 0,
			Size = E.UDim2.new(1, 0, 0, 34),
			LayoutOrder = 1 + i,
			Parent = card,
		}, { kit.padding(0, 13) })
		row:SetAttribute("Me", r.me)
		local function cell(name: string, x: any, width: any, text: string, ink: RGB, strong: boolean): any
			local props: { [string]: any } = {
				Name = name,
				Text = text,
				TextColor3 = kit.color(ink),
				TextWrapped = false,
				TextTruncate = E.Enum.TextTruncate.AtEnd,
				AutomaticSize = E.Enum.AutomaticSize.None,
				Position = E.UDim2.new(x, E.UDim.new(0, 0)),
				Size = E.UDim2.new(width, E.UDim.new(1, 0)),
				Parent = row,
			}
			if strong then
				props.Font = bold(kit)
			end
			return kit.text("Body", props)
		end
		cell(
			"Rank",
			E.UDim.new(0, 0),
			E.UDim.new(0, 30),
			tostring(r.rank),
			if r.rank <= 3 then Parts.goldInk(kit) else kit.surface.inkMuted,
			true
		)
		cell("Name", E.UDim.new(0, 30), E.UDim.new(1, -78), r.name, kit.surface.ink, r.me)
		cell("Number", E.UDim.new(1, -44), E.UDim.new(0, 44), tostring(r.jobs), kit.surface.ink, true).TextXAlignment =
			E.Enum.TextXAlignment.Right
	end
	return card
end

-- A quiet card for something that's still coming from the server.
local function waiting(body: any, order: number, deps: Deps, text: string)
	local kit = deps.kit
	local card = kit.card(body, { name = "Waiting", order = order })
	kit.text("Body", {
		Name = "Text",
		Text = text,
		TextColor3 = kit.color(kit.surface.inkMuted),
		Parent = card,
	})
end

-- Draws the Events tab into `body` (a list, from `order` on).
--   model: width (the body's), lead (the events on now, or the next one), leadNow (they're on),
--     coming (the others in time order, the ones above the player's level last), goals and board
--     (nil until the server sends them), daysLeft ("3 days left")
--   actions: open(id), directions(id), invite(id), remind(id, on), seeBoard(), live(id, kind, label)
function CommunityView.events(
	body: any,
	order: number,
	deps: Deps,
	model: { [string]: any },
	actions: Actions
): number
	local kit, E = deps.kit, deps.kit.env
	local width: number = model.width
	local lead: { EventModel }, coming: { EventModel } = model.lead, model.coming
	if #lead == 0 and #coming == 0 then
		waiting(body, order, deps, "Checking the schedule…")
		order += 1
	elseif width >= CommunityView.SIDE_BY_SIDE and #lead > 0 and #coming > 0 then
		local half = (width - Tokens.BETWEEN_CARDS) / 2
		local row = Parts.box(kit, body, "SideBySide", order, {
			kit.make("UIListLayout", {
				FillDirection = E.Enum.FillDirection.Horizontal,
				VerticalAlignment = E.Enum.VerticalAlignment.Top,
				Padding = E.UDim.new(0, Tokens.BETWEEN_CARDS),
				SortOrder = E.Enum.SortOrder.LayoutOrder,
			}),
		})
		local function column(i: number): any
			local c = Parts.box(kit, row, "Column", i, { kit.list(Tokens.BETWEEN_CARDS) })
			c.Size = E.UDim2.new(0.5, -Tokens.BETWEEN_CARDS / 2, 0, 0)
			return c
		end
		local left = column(1)
		for i, m in lead do
			leadCard(left, i, deps, m, half, actions)
		end
		eventList(
			column(2),
			1,
			deps,
			coming,
			actions,
			if half < CommunityView.TWO_BUTTONS then "Plain" else "Bell"
		)
		order += 1
	else
		if #lead > 0 then
			Parts.caption(kit, body, order, if model.leadNow then "ON NOW" else "UP NEXT")
			order += 1
			for _, m in lead do
				leadCard(body, order, deps, m, width, actions)
				order += 1
			end
		end
		if #coming > 0 then
			Parts.caption(kit, body, order, "COMING UP")
			eventList(body, order + 1, deps, coming, actions, "Bell")
			order += 2
		end
	end

	Parts.caption(kit, body, order, "THIS WEEK", if model.goals then model.daysLeft else nil)
	if model.goals then
		goalsCard(body, order + 1, deps, model.goals)
	else
		waiting(body, order + 1, deps, "Checking this week's goals…")
	end
	order += 2

	Parts.caption(kit, body, order, "COMMUNITY BOARD", "jobs this week")
	if model.board then
		local card = boardCard(body, order + 1, deps, model.board)
		if model.board.more then
			moreRow(kit, card, 90, "SeeAll", "See the top 10", actions.seeBoard)
		end
	else
		waiting(body, order + 1, deps, "Checking this week's board…")
	end
	return order + 2
end

-- One line of an event's page: a drawn icon, what it is, and the value under it.
local function detail(
	parent: any,
	order: number,
	deps: Deps,
	glyph: string,
	title: string,
	value: string,
	gold: boolean?,
	switch: { on: boolean, set: (boolean) -> () }?
): any
	local kit, E = deps.kit, deps.kit.env
	if order > 1 then
		Parts.divider(kit, parent, order * 2 - 1)
	end
	local row = Parts.box(kit, parent, title, order * 2, { kit.padding(Tokens.SPACE.S, Tokens.SPACE.M) })
	if switch then
		-- the whole row is the switch
		local button = kit.make("TextButton", {
			Name = "Tap",
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			Size = E.UDim2.fromScale(1, 1),
			ZIndex = 4,
			Parent = row,
		})
		button:SetAttribute("On", switch.on)
		Parts.onTap(kit, button, function()
			switch.set(not switch.on)
		end)
	end
	Parts.chip(kit, row, glyph, gold)
	local text = Parts.box(kit, row, "Words", 1, { kit.list(1) })
	text.Position = E.UDim2.fromOffset(41, 0)
	text.Size = E.UDim2.new(1, if switch then -95 else -41, 0, 0)
	kit.text("Min", {
		Name = "What",
		Text = title,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 1,
		Parent = text,
	})
	kit.text("Title", { Name = "Value", Text = value, LayoutOrder = 2, Parent = text })
	if switch then
		Parts.switch(kit, row, switch.on)
	end
	return row
end

-- An event's own page: everything about it, with Get Directions at the top.
function CommunityView.eventPage(
	body: any,
	order: number,
	deps: Deps,
	m: EventModel,
	actions: Actions
): number
	local kit, E = deps.kit, deps.kit.env
	local pic = picture(kit, body, m, E.UDim2.new(1, 0, 0, 150), Tokens.CORNER.Card, 56)
	pic.LayoutOrder = order
	statusPill(kit, pic, m.phase)
	local about = Parts.box(kit, body, "About", order + 1, { kit.list(Tokens.SPACE.XS) })
	kit.text("Display", { Name = "Name", Text = m.name, LayoutOrder = 1, Parent = about })
	countdown(
		kit,
		about,
		2,
		m,
		if m.phase == "Upcoming"
			then `until it starts, at {m.starts}`
			elseif m.phase == "Gathering" then "until it starts"
			else "left",
		actions
	)
	people(kit, about, 3, m)
	eventButtons(kit, body, order + 2, m, actions, "Get Directions", m.canInvite)

	local card = Parts.panel(kit, body, "Details", order + 3)
	kit.list(0).Parent = card
	local n = 1
	local function add(...: any)
		detail(card, n, deps, ...)
		n += 1
	end
	add("Pin", "Meeting point", m.meeting)
	if m.route then
		add("Route", m.route.title, m.route.text)
	end
	add("Award", m.gives.title, m.gives.text, true)
	add("Clock", "How long", m.howLong)
	add(
		"Steps",
		"Level",
		if m.locked
			then `Level {m.level} and up · reach Level {m.level} to join`
			else `Level {m.level} and up · you can join`
	)
	if m.reminder ~= nil then
		add("Bell", "Reminder", `{m.reminderTimes} before it starts`, false, {
			on = m.reminder,
			set = function(on: boolean)
				actions.remind(m.id, on)
			end,
		})
	end
	kit.text("Body", {
		Name = "Blurb",
		Text = m.blurb,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = order + 4,
		Parent = body,
	})
	return order + 5
end

-- The week's whole board, with when it starts again. model: board (all rows), foot
function CommunityView.board(body: any, order: number, deps: Deps, model: { [string]: any }): number
	local kit = deps.kit
	kit.text("Display", { Name = "Title", Text = "Community board", LayoutOrder = order, Parent = body })
	Parts.caption(kit, body, order + 1, "THE TOP 10", "jobs this week")
	boardCard(body, order + 2, deps, model.board)
	kit.text("Min", {
		Name = "Foot",
		Text = model.foot,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = order + 3,
		Parent = body,
	})
	return order + 4
end

----------------------------------------------------------------------------------------------------
-- Fitness
----------------------------------------------------------------------------------------------------

-- Two texts at the two ends of one line.
local function ends(kit: any, parent: any, order: number, left: string, right: string, name: string?): any
	local E = kit.env
	local line = Parts.box(kit, parent, name or "Ends", order)
	for i, text in { left, right } do
		kit.text("Min", {
			Name = if i == 1 then "Left" else "Right",
			RichText = true,
			Text = text,
			TextColor3 = kit.color(kit.surface.inkMuted),
			TextXAlignment = if i == 1 then E.Enum.TextXAlignment.Left else E.Enum.TextXAlignment.Right,
			TextWrapped = false,
			AnchorPoint = E.Vector2.new(if i == 1 then 0 else 1, 0),
			Position = E.UDim2.fromScale(if i == 1 then 0 else 1, 0),
			Size = E.UDim2.new(0.5, 0, 0, 0),
			Parent = line,
		})
	end
	return line
end

local function levelCard(body: any, order: number, deps: Deps, f: { [string]: any })
	local kit, E = deps.kit, deps.kit.env
	local gold = Parts.goldInk(kit)
	local card = kit.make("Frame", {
		Name = "FitnessLevel",
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = body,
	}, { kit.corner(Tokens.CORNER.Card), kit.padding(Tokens.INSIDE_CARD), kit.list(6) })
	Parts.goldCard(kit, card)
	kit.text("Min", {
		Name = "Label",
		Font = bold(kit),
		Text = "FITNESS LEVEL",
		TextColor3 = kit.color(gold),
		LayoutOrder = 1,
		Parent = card,
	})
	local line = Parts.box(kit, card, "Number", 2)
	local left = Parts.box(kit, line, "Level", 1, { kit.list(6, true) })
	left.Size = E.UDim2.new(1, -90, 0, 0)
	words(kit, "Hero", { Name = "Level", Text = tostring(f.level), LayoutOrder = 1, Parent = left })
	local of = words(kit, "Title", {
		Name = "Of",
		Text = `of {f.maxLevel}`,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 2,
		Parent = left,
	})
	Parts.baseline(kit, left, of, 6)
	kit.text("Body", {
		Name = "TotalXp",
		Font = bold(kit),
		Text = `{f.totalXp} XP`,
		TextColor3 = kit.color(gold),
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextWrapped = false,
		AnchorPoint = E.Vector2.new(1, 1),
		Position = E.UDim2.new(1, 0, 1, -4),
		Size = E.UDim2.fromOffset(90, 0),
		Parent = line,
	})
	Parts.bar(kit, card, 3, f.fraction, 8, Tokens.COLORS.Gold)
	if f.isMax then
		kit.text("Min", {
			Name = "Progress",
			Text = "Top level. Your Fitness XP keeps adding up.",
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 4,
			Parent = card,
		})
	else
		ends(
			kit,
			card,
			4,
			`{rich(kit.surface.ink, `{f.xpLeft} XP`)} to Level {f.level + 1}`,
			`{f.xpInto} of {f.xpFor}`,
			"Progress"
		)
	end
end

local function speedCard(body: any, order: number, deps: Deps, f: { [string]: any }, actions: Actions)
	local kit, E = deps.kit, deps.kit.env
	local card = Parts.panel(kit, body, "Speed", order)
	kit.list(0).Parent = card
	local inside = Parts.box(kit, card, "Inside", 1, { kit.padding(Tokens.SPACE.M, 13), kit.list(6) })
	kit.text("Min", {
		Name = "Label",
		Text = "Walking speed",
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 1,
		Parent = inside,
	})
	local line = Parts.box(kit, inside, "Number", 2)
	kit.text("Display", { Name = "Speed", Text = f.speed, Size = E.UDim2.new(0.4, 0, 0, 0), Parent = line })
	kit.text("Body", {
		Name = "Next",
		Font = bold(kit),
		Text = if f.isMax then "Top speed" else f.nextUnlock,
		TextColor3 = kit.color(Parts.goldInk(kit)),
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextWrapped = false,
		AnchorPoint = E.Vector2.new(1, 1),
		Position = E.UDim2.new(1, 0, 1, -3),
		Size = E.UDim2.new(0.6, 0, 0, 0),
		Parent = line,
	})
	local steps = kit.make("Frame", {
		Name = "Steps",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 8),
		LayoutOrder = 3,
		Parent = inside,
	})
	for i = 1, f.maxLevel do
		local step = kit.make("Frame", {
			Name = "Step",
			BackgroundColor3 = kit.color(if i <= f.level then Tokens.COLORS.Gold else Parts.trackInk(kit)),
			Position = E.UDim2.fromScale((i - 1) / f.maxLevel, 0),
			Size = E.UDim2.new(1 / f.maxLevel, -3, 1, 0),
			Parent = steps,
		}, { kit.corner(Tokens.SPACE.XS / 2) })
		step:SetAttribute("Lit", i <= f.level)
		if i == f.level then
			kit.make("UIStroke", { Color = kit.color(kit.surface.ink), Thickness = 1.5, Parent = step })
		end
	end
	ends(kit, inside, 4, `{f.slowest} at the start`, `{f.fastest} at Level {f.maxLevel}`)
	moreRow(kit, card, 2, "SeeLevels", "See every level", actions.seeLevels)
end

local function statTiles(body: any, order: number, deps: Deps, stats: { { [string]: string } })
	local kit, E = deps.kit, deps.kit.env
	local row = Parts.box(kit, body, "Stats", order, { kit.list(Tokens.BETWEEN_CARDS, true) })
	for i, s in stats do
		local tile = Parts.panel(kit, row, s.title, i)
		tile.AutomaticSize = E.Enum.AutomaticSize.None
		tile.Size = E.UDim2.new(1 / #stats, -Tokens.BETWEEN_CARDS * (#stats - 1) / #stats, 0, 82)
		kit.padding(10, 10).Parent = tile
		kit.list(1).Parent = tile
		kit.text("Min", {
			Name = "What",
			Text = s.title,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 1,
			Parent = tile,
		})
		kit.text(
			"Display",
			{ Name = "Value", Text = s.value, TextWrapped = false, LayoutOrder = 2, Parent = tile }
		)
		kit.text("Min", {
			Name = "Note",
			Text = s.note,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 3,
			Parent = tile,
		})
	end
end

-- (Level 15) Rowing on the lake: `r` is Util/RowingCard's card. Below its level, one quiet line as for an event.
local function rowingCard(body: any, order: number, deps: Deps, r: { [string]: any }, actions: Actions)
	local kit, E = deps.kit, deps.kit.env
	local card = Parts.panel(kit, body, "Rowing", order)
	kit.list(0).Parent = card
	card:SetAttribute("Locked", r.locked)
	local head = kit.make("Frame", {
		Name = "Head",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 64),
		LayoutOrder = 1,
		Parent = card,
	})
	local pic = picture(
		kit,
		head,
		{ locked = r.locked, glyph = "Rowing" } :: any,
		E.UDim2.fromOffset(THUMB, THUMB),
		Tokens.CORNER.Tile,
		24
	)
	pic.AnchorPoint = E.Vector2.new(0, 0.5)
	pic.Position = E.UDim2.new(0, 9, 0.5, 0)
	local left = 9 + THUMB + 11
	local text = Parts.box(kit, head, "Words", 1, { kit.list(2) })
	text.AnchorPoint = E.Vector2.new(0, 0.5)
	text.Position = E.UDim2.new(0, left, 0.5, 0)
	text.Size = E.UDim2.new(1, -left - 10, 0, 0)
	kit.text("Title", {
		Name = "Name",
		Text = "Rowing",
		TextColor3 = kit.color(if r.locked then kit.surface.inkMuted else kit.surface.ink),
		LayoutOrder = 1,
		Parent = text,
	})
	kit.text("Min", {
		Name = "Where",
		Text = if r.locked then `Opens at Level {r.level}` else `{r.place} · any time`,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 2,
		Parent = text,
	})
	if r.locked then
		return
	end
	detail(card, 2, deps, "Route", r.course.title, r.course.text)
	detail(card, 3, deps, "Clock", r.reward.title, r.reward.text, r.reward.open).Name = "FitnessReward"
	Parts.divider(kit, card, 9)
	local points = Parts.box(kit, card, "Points", 10, { kit.padding(10, 13), kit.list(6) })
	ends(kit, points, 1, `{rich(kit.surface.ink, r.points.now)} {r.points.of}`, r.rows, "Count")
	Parts.bar(kit, points, 2, r.points.fraction, 8, Tokens.COLORS.Gold)
	kit.text("Min", {
		Name = "Note",
		Text = r.points.note,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 3,
		Parent = points,
	})
	if r.medal then
		detail(card, 6, deps, "Award", "Next medal", r.medal)
	end
	if r.directions ~= "None" then
		local foot = Parts.box(kit, card, "Buttons", 20, { kit.padding(4, 10, 10) })
		actionButton(kit, foot, 1, {
			name = "Directions",
			text = if r.directions == "Stop" then "Stop" else "Directions",
			glyph = if r.directions == "Stop" then nil else "Arrow",
			soft = r.directions == "Stop",
			width = E.UDim.new(1, 0),
			onTap = actions.rowDirections,
		})
	end
end

-- A set of medals in one row (the Running Clubs', rowing's): tap for all of them in Achievements.
local function medalRow(
	body: any,
	order: number,
	deps: Deps,
	set: { [string]: any },
	onTap: () -> (),
	name: string?
)
	local kit, E = deps.kit, deps.kit.env
	local card = Parts.panel(kit, body, name or "Medals", order, "TextButton")
	kit.padding(10, Tokens.SPACE.M).Parent = card
	kit.list(Tokens.SPACE.S).Parent = card
	local line = Parts.box(kit, card, "Line", 1)
	kit.text("Title", { Name = "Title", Text = set.title, Size = E.UDim2.new(1, -56, 0, 0), Parent = line })
	kit.text("Body", {
		Name = "Got",
		Font = bold(kit),
		Text = `{set.got} of {#set.medals} ›`,
		TextColor3 = kit.color(Parts.linkInk(kit)),
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextWrapped = false,
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.fromScale(1, 0.5),
		Size = E.UDim2.fromOffset(54, 0),
		Parent = line,
	})
	local row = kit.make("Frame", {
		Name = "Row",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 34),
		LayoutOrder = 2,
		Parent = card,
	})
	for i, item in set.medals do
		local cell = kit.make("Frame", {
			Name = item.medal.id,
			BackgroundTransparency = 1,
			Position = E.UDim2.fromScale((i - 1) / #set.medals, 0),
			Size = E.UDim2.fromScale(1 / #set.medals, 1),
			Parent = row,
		})
		if deps.medal then
			local m = deps.medal(cell, item.medal, 24, not item.owned)
			m.AnchorPoint = E.Vector2.new(0.5, 0.5)
			m.Position = E.UDim2.fromScale(0.5, 0.5)
		end
	end
	Parts.onTap(kit, card, onTap)
end

-- Draws the Fitness tab into `body`.
--   model: fitness (level, maxLevel, totalXp, fraction, xpLeft, xpInto, xpFor, isMax, speed,
--     nextUnlock, slowest, fastest), jobPace (the speed a job sets now, or nil), stats, clubs (the
--     events that give Fitness XP), rowing (Util/RowingCard; nil while rowing is off or not sent
--     yet), medals and rowingMedals (nil until loaded)
--   actions: seeLevels(), open(id), seeMedals(), rowDirections(), seeRowingMedals(),
--     live(id, kind, label)
function CommunityView.fitness(
	body: any,
	order: number,
	deps: Deps,
	model: { [string]: any },
	actions: Actions
): number
	local kit = deps.kit
	levelCard(body, order, deps, model.fitness)
	speedCard(body, order + 1, deps, model.fitness, actions)
	order += 2
	if model.jobPace then
		kit.card(body, {
			name = "JobPace",
			title = `On this job you walk at {model.jobPace}`,
			subtitle = "That's the job's own pace. Your Fitness speed comes back when it's done.",
			order = order,
		})
		order += 1
	end
	statTiles(body, order, deps, model.stats)
	order += 1
	if #model.clubs > 0 then
		Parts.caption(kit, body, order, "EARN FITNESS XP")
		eventList(body, order + 1, deps, model.clubs, actions, "Xp")
		order += 2
	end
	if model.rowing then
		rowingCard(body, order, deps, model.rowing, actions)
		order += 1
	end
	if model.medals then
		medalRow(body, order, deps, model.medals, actions.seeMedals)
		order += 1
	end
	if model.rowing and model.rowingMedals then
		medalRow(body, order, deps, model.rowingMedals, actions.seeRowingMedals, "RowingMedals")
		order += 1
	end
	return order
end

-- Every Fitness level: the XP it takes and its walking speed. model: level, rows ({ xp, speed })
function CommunityView.levels(body: any, order: number, deps: Deps, model: { [string]: any }): number
	local kit, E = deps.kit, deps.kit.env
	kit.text("Display", { Name = "Title", Text = "Fitness levels", LayoutOrder = order, Parent = body })
	local card = Parts.panel(kit, body, "Levels", order + 1)
	kit.padding(6).Parent = card
	kit.list(0).Parent = card
	local function line(i: number, cells: { string }, here: boolean, ink: RGB): any
		local row = kit.make("Frame", {
			Name = "Level",
			BackgroundColor3 = kit.color(Parts.trackInk(kit)),
			BackgroundTransparency = if here then 0 else 1,
			Size = E.UDim2.new(1, 0, 0, 30),
			LayoutOrder = i,
			Parent = card,
		}, { kit.corner(Tokens.SPACE.S), kit.padding(0, 10) })
		row:SetAttribute("Here", here)
		for c, text in cells do
			local props: { [string]: any } = {
				Name = `Cell{c}`,
				Text = text,
				TextColor3 = kit.color(ink),
				TextXAlignment = if c == 1 then E.Enum.TextXAlignment.Left else E.Enum.TextXAlignment.Right,
				TextWrapped = false,
				AutomaticSize = E.Enum.AutomaticSize.None,
				Position = E.UDim2.fromScale(({ 0, 0.36, 0.7 })[c], 0),
				Size = E.UDim2.fromScale(({ 0.36, 0.34, 0.3 })[c], 1),
				Parent = row,
			}
			if here or c == 1 then
				props.Font = bold(kit)
			end
			kit.text(if i == 0 then "Min" else "Body", props)
		end
		return row
	end
	line(0, { "Level", "Fitness XP", "Speed" }, false, kit.surface.inkMuted)
	for i, r in model.rows do
		local reached = i <= model.level
		line(
			i,
			{ `{i}{if reached then "  ✓" else ""}`, r.xp, r.speed },
			i == model.level,
			if reached then kit.surface.ink else kit.surface.inkMuted
		)
	end
	kit.text("Min", {
		Name = "Foot",
		Text = "Fitness never goes down. A higher level walks faster everywhere, except on jobs with their own pace.",
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = order + 2,
		Parent = body,
	})
	return order + 3
end

return CommunityView
