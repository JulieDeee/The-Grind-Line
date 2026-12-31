-- The phone's call screen and its notices, off Studio (Department 12, 2026-12-28): the real code, cut out of
-- PhoneController, with every job, customer and address in the game on every shape the phone has.
--
-- `open(file)` takes another copy of PhoneController: Studio's was checked with it too.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local RealKit = require("../src/client/Phone/Kit")
local Dialogue = require("../src/shared/Util/Dialogue")
local Places = require("../src/client/Phone/Places")
local PropertyView = require("../src/client/Phone/PropertyView")
local Districts = require("../src/shared/Config/Districts")
local DogWalks = require("../src/shared/Config/DogWalks")
local Homes = require("../src/shared/Config/Homes")
local Items = require("../src/shared/Config/Items")
local Jobs = require("../src/shared/Config/Jobs")
local NPCs = require("../src/shared/Config/NPCs")
local Format = require("../src/shared/Util/Format")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")

local E, V2 = roblox.Enum, roblox.Vector2
local BEZEL = 12
local COLORS = {
	Emerald = roblox.Color3.fromRGB(16, 185, 129),
	Navy = roblox.Color3.fromRGB(15, 27, 45),
	Gold = roblox.Color3.fromRGB(245, 184, 61),
	White = roblox.Color3.fromRGB(255, 255, 255),
	OffWhite = roblox.Color3.fromRGB(244, 246, 248),
	Danger = roblox.Color3.fromRGB(239, 68, 68),
}
local FONTS = {
	Medium = E.Font.BuilderSansMedium,
	Bold = E.Font.BuilderSansBold,
	Heavy = E.Font.BuilderSansExtraBold,
}

-- The screens inside Roblox's safe area, held sideways.
local SCREENS = {
	{ "iPhone 7", 667, 317 },
	{ "iPhone 17 Pro", 750, 344 },
	{ "smallest", 568, 262 },
	{ "low", 640, 240 },
	{ "a big one", 932, 372 },
}

local function shapes(): { any }
	local out: { any } = {
		{ "computer", PhoneLayout.choose(false, 1280, 720, false) },
		{ "tablet", PhoneLayout.choose(true, 1180, 760, false) },
	}
	for _, s in SCREENS do
		table.insert(out, { `{s[1]}, sideways`, PhoneLayout.choose(true, s[2], s[3], false) })
		table.insert(out, { `{s[1]}, bigger`, PhoneLayout.choose(true, s[2], s[3], true) })
		table.insert(out, { `{s[1]}, upright`, PhoneLayout.choose(true, s[3] + 58, s[2] - 58, false) })
	end
	return out
end

return function(T: { test: any, eq: any, measure: (string, number, boolean) -> number })
	local test, eq = T.test, T.eq

	-- (a picture symbol, such as the clock, is about 1.3 times as wide as the text's size)
	local function width(words: string, size: number, heavy: boolean): number
		local symbols = 0
		for _, code in utf8.codes(words) do
			if code >= 0x2300 then
				symbols += 1
			end
		end
		return T.measure(words, size, heavy) + math.ceil(symbols * 0.6 * size)
	end

	-- The words wrapped at a width, as Roblox wraps them: how wide and how tall.
	local function measured(words: string, size: number, font: any, bounds: any): any
		local heavy = string.find(font.Name, "Extra") ~= nil
		local lines, widest = 0, 0
		for _, paragraph in string.split(words, "\n") do
			local now = ""
			for _, word in string.split(paragraph, " ") do
				local longer = if now == "" then word else `{now} {word}`
				if now ~= "" and width(longer, size, heavy) > bounds.X then
					widest = math.max(widest, width(now, size, heavy))
					lines += 1
					now = word
				else
					now = longer
				end
			end
			widest = math.max(widest, width(now, size, heavy))
			lines += 1
		end
		return V2.new(widest, lines * math.ceil(size * 1.2))
	end

	-- PhoneController's call screen and notice, for one shape of the phone.
	local function open(L: any, file: string?): any
		local kit = RealKit.new({
			Instance = roblox.Instance,
			Color3 = roblox.Color3,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			Vector2 = V2,
			Enum = E,
			connect = function() end,
		}, {})
		local source = fs.readFile(file or "src/client/Controllers/PhoneController.luau"):gsub("\r\n", "\n")
		local function part(from: string, to: string): string
			local a = source:find(from, 1, true)
			local b = a and source:find(to, a :: number, true)
			assert(a and b, `PhoneController has "{from}"`)
			return source:sub(a, b - 1)
		end
		local ui: { [string]: any } =
			{ ringtone = { SoundId = "" }, gui = { AbsoluteSize = V2.new(1280, 720) } }
		local strip = roblox.Instance.new("Frame")
		local function text(props: any): any
			local base =
				{ BackgroundTransparency = 1, TextColor3 = COLORS.White, Font = FONTS.Bold, TextSize = 14 }
			for k, v in props do
				base[k] = v
			end
			return kit.make("TextLabel", base)
		end
		local environment: any = {
			ui = ui,
			state = { open = false, h = L.h, layout = L },
			ring = { id = nil },
			text = text,
			corner = kit.corner,
			make = function(class, props, children)
				if props.Parent == ui.gui then
					props.Parent = strip -- (the driving strip's on the game's screen)
				end
				return kit.make(class, props, children)
			end,
			C = COLORS,
			Theme = { Colors = COLORS, Fonts = FONTS },
			callKit = kit,
			PropertyView = PropertyView, -- (a whole property's card: none on an ordinary call)
			TextService = {
				GetTextSize = function(_, words, size, font, bounds)
					return measured(words, size, font, bounds)
				end,
			},
			task = { spawn = function() end },
			BODY = roblox.Color3.fromRGB(11, 19, 32),
			BEZEL = BEZEL,
			vibrate = false,
			Format = Format,
			DogWalks = DogWalks,
			Districts = Districts,
			Places = Places,
			NPCs = NPCs,
			Jobs = Jobs,
			Items = Items,
			player = {
				GetAttribute = function()
					return nil
				end,
			},
			statusBar = function() end,
			holdToasts = function() end,
			setOpen = function() end,
			respond = function() end,
			initials = function(name)
				return name:sub(1, 1)
			end,
			portraitColor = function()
				return COLORS.OffWhite
			end,
			Instance = roblox.Instance,
			Vector2 = V2,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			Color3 = roblox.Color3,
			ColorSequence = roblox.ColorSequence,
			ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
			Enum = E,
		}
		local wraps = source:find("local function fitToast()", 1, true) ~= nil
		local show, build, notice, fit, layout = luau.load(
			"local layoutCall: (wide: boolean) -> ()\n"
				.. part("local function jobTime(seconds: number)", "local function hideCall()")
				.. part("local function driving(): boolean", "-- New call state from the server.")
				.. part("local function buildCallView(screen: Instance)", "\n----------------")
				.. "\nlocal function buildToast(screen: Instance)\n"
				.. part("ui.toast = make(", "-- Drag the top edge down")
				.. "\nend\n"
				.. (if wraps
					then part("local function fitToast()", "-- Shows the next notice from the queue")
					else "local function fitToast() return false, false end\n")
				.. "return showCall, buildCallView, buildToast, fitToast, layoutCall\n",
			{ debugName = "the call screen", environment = environment }
		)()
		local screen = roblox.Instance.new("Frame")
		-- (inside the phone's edge: PhoneController's build)
		local edge = if L.full then 0 else 2 * BEZEL
		screen.Size = roblox.UDim2.fromOffset(L.w - edge, L.h - edge)
		build(screen)
		notice(screen)
		return {
			ui = ui,
			show = show,
			screen = screen,
			width = L.w - edge,
			height = L.h - edge,
			wide = L.kind == "Expanded",
			-- the phone is turned, or made bigger, while the call rings
			turn = function(to: any)
				environment.state.layout, environment.state.h = to, to.h
				layout(to.kind == "Expanded")
			end,
			-- (the notice's box, whether it wraps, and whether it stays 4 seconds)
			say = function(words: string): (any, boolean, boolean)
				ui.toastText.Text = words
				return ui.toast, fit()
			end,
		}
	end

	-- Every call the game can make: each customer with each of their jobs, and each size of it.
	local function calls(): { any }
		local out: { any } = {}
		local ids = {}
		for id in NPCs :: any do
			table.insert(ids, id)
		end
		table.sort(ids)
		for _, npcId in ids do
			for _, jobId in (NPCs :: any)[npcId].jobs or {} do
				local job = (Jobs :: any)[jobId]
				if not job then
					continue
				end
				table.insert(out, { id = "x", npcId = npcId, jobId = jobId, line = "" })
				for _, size in job.pack or {} do
					local pack = table.create(size.dogs, "Dog")
					table.insert(out, { id = "x", npcId = npcId, jobId = jobId, line = "", pack = pack })
				end
				for _, size in job.routeSizes or {} do
					table.insert(
						out,
						{ id = "x", npcId = npcId, jobId = jobId, line = "", packages = size.packages }
					)
				end
				for _, size in job.carSizes or {} do
					table.insert(out, { id = "x", npcId = npcId, jobId = jobId, line = "", cars = size.cars })
				end
			end
		end
		return out
	end

	-- What's wrong with a call as it's laid out: { [what]: words }.
	local function faults(p: any): { [string]: string }
		local ui, out = p.ui, {}
		local function lines(label: any, room: number): number
			return measured(label.Text, label.TextSize, label.Font, V2.new(room, 1000)).Y
				/ math.ceil(label.TextSize * 1.2)
		end
		local card = ui.callCard
		local cardWidth = card.Size.X.Scale * p.width + card.Size.X.Offset
		local name = lines(ui.callJob, cardWidth + ui.callJob.Size.X.Offset)
		-- (the name starts 10 down the card, at 18 a line; the pay's figures begin 4 inside its box)
		if ui.callJob.Position.Y.Offset + name * 18 > ui.callPay.Position.Y.Offset + 4 then
			out.name = `{ui.callJob.Text}: {name} lines`
		end
		local stats = ui.callStats
		local needs = measured(stats.Text, stats.TextSize, stats.Font, V2.new(10000, 1000)).X
		if stats.Position.X.Offset + needs > cardWidth - 2 then -- (inside the card)
			out.stats = `{stats.Text}: {needs} px in a card of {cardWidth}`
		elseif stats.Position.Y.Offset + stats.Size.Y.Offset > card.Size.Y.Offset - 10 then
			out.stats = `{stats.Text}: under the end of the card`
		end
		local caller = ui.callName
		local half = measured(caller.Text, caller.TextSize, caller.Font, V2.new(10000, 1000)).X / 2
		if p.wide and (half > 0.18 * p.width or 0.18 * p.width + half > card.Position.X.Scale * p.width) then
			out.caller = `{caller.Text} at {caller.TextSize}: {2 * half} px, and {0.32 * p.width} of room`
		end
		local no, yes = ui.declineButton, ui.answerButton
		half = yes.Size.X.Offset / 2
		local noAt, yesAt = no.Parent.Position.X.Scale * p.width, yes.Parent.Position.X.Scale * p.width
		if yesAt - noAt - 2 * half < 11.99 or p.width - yesAt - half < 11.99 then
			out.gap = `{yesAt - noAt - 2 * half} px between Decline and Answer`
		end
		if p.wide and noAt - half - (card.Position.X.Scale + card.Size.X.Scale) * p.width < 7.99 then
			out.gap = "Decline is against the job card"
		end
		local place = ui.callPlace
		local across = place.Size.X.Scale * p.width + place.Size.X.Offset
		local tall = lines(place, across) * math.ceil(place.TextSize * 1.2)
		if tall > place.Size.Y.Offset + 2 then
			out.place = `{place.Text}: {tall} px in {place.Size.Y.Offset}`
		end
		if not p.wide then
			local bottom = card.Position.Y.Offset + card.Size.Y.Offset
			local top = p.height + ui.answerButton.Parent.Position.Y.Offset - 92
			if bottom > top then
				out.card = `{bottom - top} px over Decline and Answer: {ui.callJob.Text}, {place.Text}`
			end
		elseif card.Position.Y.Offset + card.Size.Y.Offset > p.height then
			out.card = `off the screen: {ui.callJob.Text}`
		elseif place.Position.Y.Offset + tall > p.height then
			out.place = `off the screen: {place.Text}`
		end
		return out
	end

	-- (QA, 2026-12-31; when it comes and goes: tests/homepages.luau, "his call gives way")
	test(
		"the phone's call: its first moment covers Decline and Answer on every phone, and can't be seen",
		function()
			for _, shape in shapes() do
				local p = open(shape[2])
				local hold = p.ui.callHold
				eq(hold.ClassName, "TextButton", "a button takes the taps before any under it")
				eq(hold.Visible, false, `{shape[1]}: not there without a call`)
				eq(`{hold.BackgroundTransparency} "{hold.Text}"`, '1 ""', "nothing to see")
				eq(
					hold.Parent == p.screen and p.ui.callView.Parent == p.screen,
					true,
					"beside the call's screen"
				)
				eq(hold.ZIndex > p.ui.callView.ZIndex, true, "and over it")
				eq(hold.Size, roblox.UDim2.fromScale(1, 1), "all of it")
				for _, name in { "declineButton", "answerButton" } do
					eq(p.ui[name]:IsDescendantOf(p.ui.callView), true, name)
				end
			end
		end
	)

	-- (Gameplay, 2026-12-31: a tap beside a button of a customer's call reached the app behind it)
	test("the phone's call: a tap beside its buttons doesn't reach the app behind", function()
		local source = fs.readFile("src/client/Controllers/PhoneController.luau")
		for _, shape in shapes() do
			local view = open(shape[2]).ui.callView
			eq(view.Active, true, `{shape[1]}: it takes the taps`)
			eq(view.Size, roblox.UDim2.fromScale(1, 1), "all of it")
		end
		local a = source:find('Name = "OtherCall"', 1, true) :: number
		eq(source:sub(a, a + 160):find("Active = true", 1, true) ~= nil, true, "as Mr. Lockwood's does")
	end)

	-- (Gameplay, 2026-12-31: "Find a Home" beside $200,000 was only "Find a" on a phone held sideways)
	test("home pages: a page's name keeps all its words beside the money, on every phone", function()
		local source = fs.readFile("src/client/Controllers/PhoneController.luau"):gsub("\r\n", "\n")
		local a = source:find("local function homeHeader()", 1, true) :: number
		local _, b = source:find("\nend\n", a, true)
		local ui: any =
			{ headerPill = { TextSize = 13, Font = FONTS.Bold }, appTitle = { Font = FONTS.Heavy } }
		local state: any = { appId = "Home" }
		local draw = luau.load(source:sub(a, b :: number) .. "return homeHeader", {
			environment = {
				ui = ui,
				state = state,
				BEZEL = BEZEL,
				RAIL = PhoneLayout.RAIL,
				INK_MUTED = COLORS.Navy,
				TextService = {
					GetTextSize = function(_, words, size, font, bounds)
						return measured(words, size, font, bounds)
					end,
				},
				Color3 = roblox.Color3,
				UDim2 = roblox.UDim2,
				Vector2 = V2,
				Enum = E,
			} :: any,
		})()
		local headers: { any } = { { "Buy a home" }, { "Moving in" }, { "Home" } }
		local names = { "Your studio" }
		for _, sale in Homes.LIST do
			table.insert(names, sale.name)
		end
		for _, name in names do
			table.insert(headers, { "Home", name })
		end
		for _, cash in { 0, 24300, 200000, 1234567, 88888888 } do
			for _, name in { "Find a Home", "Design", table.unpack(names, 2) } do
				table.insert(headers, { name, Format.cash(cash), true })
			end
		end
		for _, shape in shapes() do
			state.layout, state.h = shape[2], shape[2].h
			for _, h in headers do
				ui.header = { app = "Home", title = h[1], note = h[2], money = h[3] == true }
				draw()
				local label = ui.appTitle
				-- the letters may come out up to a tenth wider than they measure
				local rail = state.layout.kind == "Expanded"
				local spare = if rail then PhoneLayout.RAIL - 10 - label.Size.X.Offset else 8 -- before the pill
				local room = V2.new(if label.TextWrapped then label.Size.X.Offset / 1.1 else 1000, 1000)
				local drawn = measured(label.Text, label.TextSize, label.Font, room)
				local say =
					`{shape[1]}: "{h[1]}" beside "{h[2] or ""}", {label.TextSize} in {label.Size.X.Offset}`
				eq(drawn.Y <= label.Size.Y.Offset, true, `{say}: every word shows`)
				eq(drawn.X * 1.1 <= label.Size.X.Offset + spare, true, `{say}: clear of what's beside it`)
				eq(label.TextSize >= PhoneLayout.TEXT.Min, true, `{say}: it can be read`)
			end
		end
	end)

	-- (2026-12-31: the Business app's Customers page would have said "Business")
	test("company: the phone's header says which page of the Business app it is", function()
		local source = fs.readFile("src/client/Controllers/PhoneController.luau"):gsub("\r\n", "\n")
		local a = source:find("local function homeHeader()", 1, true) :: number
		local from = source:find("local function headerOf(", a, true) :: number
		local _, b = source:find("\nend\n", from, true)
		for _, shape in shapes() do
			local ui: any = {
				headerPill = { TextSize = 13, Font = FONTS.Bold, Visible = false },
				appTitle = { Font = FONTS.Heavy, Text = "Business" },
			}
			local state: any = { appId = "Business", layout = shape[2], h = shape[2].h }
			local headerOf = luau.load(source:sub(a, b :: number) .. "return headerOf", {
				environment = {
					ui = ui,
					state = state,
					BEZEL = BEZEL,
					RAIL = PhoneLayout.RAIL,
					INK_MUTED = COLORS.Navy,
					TextService = {
						GetTextSize = function(_, words, size, font, bounds)
							return measured(words, size, font, bounds)
						end,
					},
					Color3 = roblox.Color3,
					UDim2 = roblox.UDim2,
					Vector2 = V2,
					Enum = E,
				} :: any,
			})()
			local business, home = headerOf("Business"), headerOf("Home")
			business("Customers", nil, false)
			eq(ui.appTitle.Text, "Customers", shape[1])
			eq(ui.headerPill.Visible, false, `{shape[1]}: nothing beside it`)
			eq(ui.appTitle.TextWrapped, false, `{shape[1]}: on one line`)
			eq(
				ui.appTitle.TextSize,
				if shape[2].kind == "Expanded" then 16 else 22,
				`{shape[1]}: as big as ever`
			)
			business("Business", nil, false)
			eq(ui.appTitle.Text, "Business", shape[1])
			-- one app's page never names another's
			home("Find a Home", "$200,000", true)
			eq(ui.appTitle.Text, "Business", shape[1])
			eq(ui.headerPill.Visible, false, shape[1])
			state.appId = "Home"
			home("Find a Home", "$200,000", true)
			eq(ui.appTitle.Text, "Find a Home", shape[1])
			business("Customers", nil, false)
			eq(ui.appTitle.Text, "Find a Home", shape[1])
		end
		-- and each app is given its own
		local function given(init: string): string
			local at = source:find(init, 1, true) :: number
			return source:sub(source:find("header = ", at, true) :: number, -1):match("^header = ([^\n]*),\n")
				or ""
		end
		eq(given("BusinessApp.init({"), 'headerOf("Business")', "")
		eq(given("HomeApp.init({"), 'headerOf("Home")', "")
	end)

	test("the phone's call: every job, customer and address fits on every phone", function()
		local every = calls()
		eq(#every > 250, true, `{#every} calls`)
		for _, shape in shapes() do
			local p = open(shape[2])
			for _, call in every do
				p.show(call)
				for what, words in faults(p) do
					error(`{shape[1]}: {what}: {words}`)
				end
				-- the picture stays big enough to know who it is, and the card grows only by the name's lines
				local face = p.ui.callPortrait.Size.X.Offset
				eq(face >= 30 and face <= 96, true, `{shape[1]}: the picture is {face}`)
				eq(
					p.ui.callJob.Size.X.Offset,
					if p.ui.callTag.Visible then -112 else -28,
					`{shape[1]}: the tag`
				)
				eq(not p.wide or not p.ui.callTag.Visible, true, "no tag on the bigger phone")
			end
		end
	end)

	test("the phone's call: a short name on a phone with room is laid out as it always was", function()
		for _, shape in shapes() do
			local p = open(shape[2])
			p.show({ id = "x", npcId = "Henderson", jobId = "LawnMowing", line = "" })
			local ui = p.ui
			eq(ui.callPay.Position.Y.Offset, 32, `{shape[1]}: the pay`)
			eq(ui.callStats.Position.Y.Offset, 74, `{shape[1]}: the time and XP`)
			-- (the gear has a line of its own where the card is narrow)
			local narrow = p.wide and p.width < 520
			eq(ui.callCard.Size.Y.Offset, if narrow then 120 else 104, `{shape[1]}: the card`)
			eq(string.find(ui.callStats.Text, "\n", 1, true) ~= nil, narrow, `{shape[1]}: the gear's line`)
			eq(ui.callStats.TextSize, 12, `{shape[1]}: no smaller letters`)
			eq(
				ui.answerButton.Size,
				roblox.UDim2.fromOffset(
					if shape[1] == "smallest, bigger" then 52 else 64,
					if shape[1] == "smallest, bigger" then 52 else 64
				),
				`{shape[1]}: the buttons`
			)
			eq(ui.callTag.Visible, not p.wide, `{shape[1]}: the tier tag`)
			if not string.find(shape[1], "^smallest") then
				local compact = p.wide or shape[2].h < 560
				eq(ui.callPortrait.Size.X.Offset, if compact then 64 else 96, `{shape[1]}: the picture`)
			end
		end
	end)

	test("the phone's call: what the customer says shows whole where there's room for it", function()
		-- each call's longest and shortest greeting
		local every = {}
		for _, call in calls() do
			local npc, longest, shortest = (NPCs :: any)[call.npcId], "", nil :: string?
			local job = (Jobs :: any)[call.jobId]
			if call.pack or call.packages or call.cars then
				continue
			end
			for _, history in { { jobsDone = 0 }, { jobsDone = 1, lastJob = call.jobId }, { jobsDone = 99 } } do
				local tier = Dialogue.tierFor(history.jobsDone)
				for a = 1, #npc.lines[tier] do
					for b = 1, #(npc.needs[call.jobId] or { "" }) do
						local picks = 0
						local line = Dialogue.lineFor(
							npc,
							call.jobId,
							history :: any,
							Jobs :: any,
							function(n)
								picks += 1
								return math.min(if picks == 1 then a else b, n)
							end
						)
						if #line > #longest then
							longest = line
						end
						if not shortest or #line < #(shortest :: string) then
							shortest = line
						end
					end
				end
			end
			for _, line in { longest, shortest :: string } do
				table.insert(
					every,
					{ id = "x", npcId = call.npcId, jobId = call.jobId, line = line, job = job }
				)
			end
		end
		eq(#every > 400, true, `{#every} greetings`)
		for _, shape in shapes() do
			local p, plain = open(shape[2]), open(shape[2])
			local ui = p.ui
			eq(ui.callQuote.TextTruncate, E.TextTruncate.AtEnd, "one with no room ends in …")
			local shown, whole = 0, 0
			for _, call in every do
				p.show(call)
				plain.show({ id = "x", npcId = call.npcId, jobId = call.jobId, line = "" })
				for what, words in faults(p) do
					error(`{shape[1]}: {what}: {words}`)
				end
				local quote, before = ui.callQuote, plain.ui
				eq(quote.Visible, before.callQuote.Visible, `{shape[1]}: shown where it always was`)
				local face, was = ui.callPortrait.Size.X.Offset, before.callPortrait.Size.X.Offset
				eq(face == was or (face < was and face >= 64), true, `{shape[1]}: the picture is {face}`)
				if not quote.Visible then
					eq(ui.callCard.Position, before.callCard.Position, `{shape[1]}: nothing moves for it`)
					continue
				end
				shown += 1
				local tall = quote.Size.Y.Offset
				local needs = measured(quote.Text, 13, quote.Font, V2.new(p.width - 48, 1000)).Y
				whole += if needs <= tall then 1 else 0
				eq(tall >= 54, true, `{shape[1]}: three lines at least`)
				if needs <= 50 then
					eq(face == was and tall == 54, true, `{shape[1]}: a short one is as it was`)
					eq(ui.callCard.Position, before.callCard.Position, `{shape[1]}: and its card`)
				end
				eq(
					quote.Position.Y.Offset + tall + 8 <= ui.callCard.Position.Y.Offset + 0.01,
					true,
					`{shape[1]}: over the card`
				)
				eq(
					ui.callPlace.Position.Y.Offset + ui.callPlace.Size.Y.Offset <= quote.Position.Y.Offset,
					true,
					`{shape[1]}: under the address`
				)
			end
			-- (the letters here are the Bold's, wider than the greeting's own: with those, all of them do)
			if shape[1] == "computer" or shape[1] == "tablet" or shape[1] == "a big one, upright" then
				eq(whole >= #every * 0.99, true, `{shape[1]}: {whole} of {#every} show whole`)
			elseif shape[1] == "iPhone 17 Pro, upright" then
				-- (of the longest ones; of all the game's greetings 96 in 100 do, and the rest end in …)
				eq(whole >= shown * 0.8, true, `{shape[1]}: {whole} of {shown} show whole`)
			end
		end
	end)

	-- (QA, 2026-12-31: 231 s read "3 min")
	test("the phone's call: a job's time is seconds below 2 minutes, then its nearest minute", function()
		local p = open(shapes()[1][2])
		local function said(seconds: number): string
			local id = "TimeTest"
			local jobs, npcs = Jobs :: any, NPCs :: any
			jobs[id] = table.clone(jobs.Gardening)
			jobs[id].estimatedSeconds = seconds
			npcs[id] = table.clone(npcs.Hayes)
			p.show({ id = "x", npcId = id, jobId = id, line = "" })
			jobs[id], npcs[id] = nil, nil
			return string.match(p.ui.callStats.Text, "⏱ (%d+ %a+)") or p.ui.callStats.Text
		end
		for seconds, words in
			{
				[45] = "45 s",
				[119] = "119 s",
				[120] = "2 min",
				[149] = "2 min",
				[150] = "3 min",
				[209] = "3 min",
				[218] = "4 min",
				[225] = "4 min",
				[231] = "4 min",
				[269] = "4 min",
				[270] = "5 min",
			}
		do
			eq(said(seconds), words, `{seconds} s`)
		end
		-- every call the game can make: never more than half a minute from the job's own time
		for _, call in calls() do
			local size = if call.pack then #call.pack else call.packages or call.cars
			local _, _, seconds = DogWalks.terms((Jobs :: any)[call.jobId], size)
			p.show(call)
			local n, unit = string.match(p.ui.callStats.Text, "⏱ (%d+) (%a+)")
			local shown = (tonumber(n) or 0) * (if unit == "min" then 60 else 1)
			eq(
				math.abs(shown - seconds) <= (if unit == "min" then 30 else 0),
				true,
				`{call.jobId}: {n} {unit}, {seconds} s`
			)
		end
	end)

	test(
		"the phone's call: turned or made bigger while it rings, it looks as if it had rung there",
		function()
			local call = { id = "x", npcId = "Hayes", jobId = "MotorRowParcelRound", line = "", packages = 3 }
			local function looks(p: any): string
				local out = {}
				local ui = p.ui
				for _, name in { "callCard", "callJob", "callPay", "callStats", "callPlace", "callPortrait" } do
					table.insert(out, `{name} {ui[name].Position} {ui[name].Size}`)
				end
				for _, button in { ui.declineButton, ui.answerButton } do
					table.insert(out, `{button.Position} {button.Size} {button.Parent.Position}`)
				end
				table.insert(out, `{ui.callStats.Text} {ui.callStats.TextSize} {ui.callTag.Visible}`)
				return table.concat(out, "\n")
			end
			for _, from in shapes() do
				for _, to in shapes() do
					local turned, fresh = open(from[2]), open(to[2])
					turned.show(call)
					turned.turn(to[2])
					fresh.show(call)
					eq(looks(turned), looks(fresh), `{from[1]} to {to[1]}`)
				end
			end
		end
	)

	test(
		"the phone's notices: one longer than the phone wraps inside it, a short one is as before",
		function()
			local long = "Previewing in your studio for a minute: head home to see it"
			for _, shape in shapes() do
				local p = open(shape[2])
				local box, wrapped, stays = p.say("Saved")
				eq(wrapped or stays, false, `{shape[1]}: a short one`)
				eq(box.AutomaticSize, E.AutomaticSize.X, shape[1])
				eq(box.Size, roblox.UDim2.fromOffset(0, 32), shape[1])
				eq(p.ui.toastText.TextWrapped, false, shape[1])
				local across = T.measure(long, 13, false) + 28
				box, wrapped, stays = p.say(long)
				eq(wrapped, across + 20 > p.width, `{shape[1]}: {across} px in {p.width}`)
				eq(stays, true, `{shape[1]}: as long to read on every phone, on one line too`)
				if wrapped then
					local inside = box.Size.X.Offset - 28
					eq(box.Size.X.Offset <= p.width - 20, true, `{shape[1]}: inside the phone`)
					local size = measured(long, 13, FONTS.Bold, V2.new(inside, 1000))
					eq(
						size.X <= inside and size.Y + 16 <= box.Size.Y.Offset,
						true,
						`{shape[1]}: all of it shows`
					)
					eq(p.ui.toastText.TextWrapped, true, shape[1])
				end
				-- and the next short one is small again
				box, wrapped = p.say("Saved")
				eq(wrapped or box.Size ~= roblox.UDim2.fromOffset(0, 32), false, `{shape[1]}: small again`)
			end
		end
	)

	test(
		"the phone's bell: a tap anywhere on it switches it, and the strip over it still pulls the phone down",
		function()
			local source = fs.readFile("src/client/Controllers/PhoneController.luau"):gsub("\r\n", "\n")
			local function signal(): any
				local heard = {}
				return {
					Connect = function(_, fn)
						table.insert(heard, fn)
					end,
					fire = function(input)
						for _, fn in heard do
							fn(input)
						end
					end,
				}
			end
			local buttons, input = {}, { InputChanged = signal(), InputEnded = signal() }
			local switched, phone = 0, { open = true, at = 0 }
			local from = source:find("local handle = make(", 1, true) :: number
			local to = source:find("-- Desktop: click the peeking phone", from, true) :: number
			luau.load(source:sub(from, to - 1), {
				debugName = "the bell and the strip",
				environment = {
					ui = {},
					state = { open = true, scale = 1, auto = false },
					holder = phone,
					BEZEL = BEZEL,
					DISMISS_DRAG = 90,
					UserInputService = input,
					positions = function()
						return roblox.UDim2.fromOffset(0, 0)
					end,
					setOpen = function(on)
						phone.open = on
					end,
					toggleVibrate = function()
						switched += 1
					end,
					make = function(_, props)
						props.InputBegan, props.Activated = signal(), signal()
						table.insert(buttons, props)
						return props
					end,
					UDim2 = roblox.UDim2,
					Vector2 = V2,
					Enum = E,
				},
			})()
			-- the bell as statusBar draws it, inside the phone's edge
			local x, y, w, h = source:match(
				'Name = "RingMode",\n%s+Position = UDim2%.fromOffset%((%d+), (%d+)%),\n%s+Size = UDim2%.fromOffset%((%d+), (%d+)%)'
			)
			x, y, w, h = BEZEL + tonumber(x), BEZEL + tonumber(y), tonumber(w), tonumber(h)
			-- a finger down at one place and up at another; the topmost button under it hears it
			local function finger(px: number, py: number, down: number)
				switched, phone.open = 0, true
				local function at(b: any): boolean
					local wide = b.Size.X.Scale == 1
					return (
						wide or (px >= b.Position.X.Offset and px < b.Position.X.Offset + b.Size.X.Offset)
					)
						and py >= (if b.Position then b.Position.Y.Offset else 0)
						and py < (if b.Position then b.Position.Y.Offset else 0) + b.Size.Y.Offset
				end
				local top
				for _, b in buttons do
					if at(b) and (top == nil or b.ZIndex > top.ZIndex) then
						top = b
					end
				end
				assert(top, `a button at {px}, {py}`)
				local touch =
					{ UserInputType = E.UserInputType.Touch, Position = roblox.Vector3.new(px, py, 0) }
				top.InputBegan.fire(touch)
				touch =
					{ UserInputType = E.UserInputType.Touch, Position = roblox.Vector3.new(px, py + down, 0) }
				input.InputChanged.fire(touch)
				input.InputEnded.fire(touch)
				top.Activated.fire(touch) -- (the button moves with the finger, so it hears a pull's end too)
			end
			for _, spot in { { 0.5, 0.5 }, { 0.1, 0.05 }, { 0.9, 0.95 }, { 0.5, 0.3 } } do
				finger(x + spot[1] * w, y + spot[2] * h, 0)
				eq(switched == 1 and phone.open, true, `a tap at {spot[1]}, {spot[2]} of the bell`)
				finger(x + spot[1] * w, y + spot[2] * h, 4)
				eq(switched == 1 and phone.open, true, "a finger that shakes a little")
				finger(x + spot[1] * w, y + spot[2] * h, 120)
				eq(switched == 0 and not phone.open, true, "a pull from the bell puts the phone away")
				finger(x + spot[1] * w, y + spot[2] * h, 50)
				eq(switched == 0 and phone.open, true, "too short a pull changes nothing")
			end
			for _, px in { 20, 60, 110, 150, 280 } do
				finger(px, 20, 120)
				eq(switched == 0 and not phone.open, true, `a pull from the strip at {px}`)
				finger(px, 20, 0)
				eq(switched == 0 and phone.open, true, `a tap on the strip at {px}`)
			end
		end
	)

	return {
		open = open,
		shapes = shapes,
		calls = calls,
		faults = faults,
		measured = measured,
	}
end
