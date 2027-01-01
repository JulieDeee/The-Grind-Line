--!strict
-- A call that isn't a customer's with a job (Department 12): somebody asks the player over, and they say yes
-- or not now. Mr. Lockwood's about a home (HomesView.call; the look Julie approved with the home buying pages
-- on 2026-12-27), and Mr. Langford's about a property (Level 15, PropertyApp). It covers the whole phone.
--
--   CallPage.draw(kit, screen, size, model, on)
--     size: the phone's screen in design px
--     model: { name?, title ("INCOMING CALL"), agent = { name, id, portrait }, place, line (what they say),
--       big, small (the two lines in the box), yes (the green button's words: one line, or two with a line break),
--       long? (he has a lot to say: smaller on the two smallest phones, so it all fits over the buttons) }
--     on: { notNow, visit }
-- Returns what it drew, and what moves it while it rings (seconds since it began).
--
-- Built with the kit's `env`, so Lune draws and checks it off Studio.

local CallPage = {}

type RGB = { number }

local function words(kit: any, parent: any, order: number, style: string, says: string, props: any?): any
	local given: { [string]: any } = { Text = says, LayoutOrder = order, Parent = parent }
	for k, v in props or {} do
		given[k] = v
	end
	return kit.text(style, given)
end

function CallPage.draw(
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
	local tight = m.long == true and (least or (not wide and size.height < 430))
	-- the three columns: him, what he offers, and the two answers beside each other
	local round = if wide and size.width < 480 then 58 else 64
	local visitAt = if wide then size.width - math.max(size.width * 0.08, round / 2 + 12) else 0
	local notNowAt = visitAt - math.max(size.width * 0.13, round + 12)
	local offerAt = size.width * (if least then 0.33 else 0.35)
	local root = kit.make("Frame", {
		Name = m.name or "CallPage",
		Size = E.UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = screen,
	})
	local function lines(name: string, x: number, w: number, y: number, side: number): any
		local s = kit.make("Frame", {
			Name = name,
			Position = E.UDim2.fromOffset(x, y),
			Size = E.UDim2.fromOffset(w, 0),
			AutomaticSize = E.Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = root,
		}, { kit.list(4) })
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
		if least then 26 elseif tight then 18 else 40,
		if wide then 8 else 16
	)
	say(who, 1, "Label", "Min", m.title, C.Money).Font = bold
	local face = if wide then 64 elseif tight then 52 elseif short then 68 else 96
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
		then lines(
			"Offer",
			offerAt,
			notNowAt - round / 2 - 8 - offerAt,
			if tight then 12 elseif least then 28 else 44,
			6
		)
		else who
	-- (its margins are on a frame around it: on the words themselves they could round their room down by a pixel, and
	-- Roblox then leaves out the whole last line, as it did on a small phone held sideways)
	local room = kit.make("Frame", {
		Name = "QuoteRoom",
		Size = E.UDim2.fromScale(1, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 5,
		Parent = offer,
	}, { kit.padding(4, if wide then 0 else 8, 6) })
	say(room, 1, "Quote", if tight then "Min" else "Body", `“{m.line}”`, C.InkOnDark)
	local box = kit.make("Frame", {
		Name = "Box",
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
		box,
		1,
		if least then "Title" else "Heading",
		m.big,
		{ Name = "Big", TextColor3 = kit.color(C.Gold) }
	)
	words(
		kit,
		box,
		2,
		if tight then "Min" else "Body",
		m.small,
		{ Name = "Small", TextColor3 = kit.color(C.InkOnDark) }
	)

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
		local two = string.find(says, "\n", 1, true) ~= nil
		kit.text("Body", {
			Name = "Says",
			Position = E.UDim2.fromOffset(if two then -12 else 0, round + 6),
			Size = E.UDim2.new(1, if two then 24 else 0, 0, if two then 34 else 18),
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

return CallPage
