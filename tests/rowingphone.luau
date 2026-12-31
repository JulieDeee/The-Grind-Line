-- (Level 15) Rowing on the phone (Department 12; docs/gameplay/ROWING_PLAN.md section 6): the Rowing card's words and
-- drawing, the card after a finished row, the rowing deck in Maps, Ms. Tran's button and the level-up card's line.
-- The Community app with rowing in it is in tests/run.luau with the rest of that app. Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs = require("@lune/fs")
	local roblox = require("@lune/roblox")
	local Achievements = require("../src/shared/Config/Achievements")
	local Boats = require("../src/shared/Config/Boats")
	local Fitness = require("../src/shared/Config/Fitness")
	local Levels = require("../src/shared/Config/Levels")
	local Messages = require("../src/shared/Config/Messages")
	local MessageTexts = require("../src/shared/Config/MessageTexts")
	local Rowing = require("../src/shared/Config/Rowing")
	local RowingCard = require("../src/shared/Util/RowingCard")
	local Rules = require("../src/shared/Util/RowingRules")
	local Unlocks = require("../src/shared/Util/Unlocks")
	local screenOf = require("./rowingscreen")
	local function Screen(options: any): any
		local o = options or {}
		o.activated = given.activated
		return screenOf(o)
	end
	local HOUR = 3600 * 495000

	local medals = {}
	for _, a in Achievements.ROWING do
		table.insert(medals, { name = a.name, count = a.requirement.count })
	end
	local function clock(at: number): string
		return `{(at // 3600) % 24}:{string.format("%02d", at // 60 % 60)}`
	end
	-- the server's own view of a player with these rows
	local function viewOf(rows: number, now: number, rewarded: number?): any
		local data: any = {
			Rowing = {
				Rows = rows,
				Points = rows * Rowing.POINTS,
				Turn = rows % 4 + 1,
				Hour = now // 3600,
				Rewarded = rewarded or 0,
			},
		}
		return Rules.view(data, now)
	end
	local function card(view: any, level: number?, now: number?, leading: boolean?): any
		return RowingCard.fitness(view, level or 15, medals, leading == true, now or HOUR + 60, clock)
	end

	test("rowing's card: points, rows, the next course and the next medal, for any number of rows", function()
		local first = card(viewOf(0, HOUR + 60))
		eq(first.locked, false)
		eq(first.place, "Commons Lake")
		eq(`{first.course.title}: {first.course.text}`, "Next course: Two Laps · about 1:00")
		eq(
			`{first.reward.title}: {first.reward.text}`,
			"Reward · 2 rows left this hour: +100 Fitness XP · +25 XP"
		)
		eq(`{first.points.now} {first.points.of}`, "0 of 200 points")
		eq(first.points.fraction, 0)
		eq(first.rows, "0 rows")
		eq(first.medal, "First Strokes · 0 of 1")
		local some = card(viewOf(13, HOUR + 60, 1))
		eq(some.course.text, "Buoy Weave · about 1:20")
		eq(
			`{some.reward.title}: {some.reward.text}`,
			"Reward · 1 row left this hour: +140 Fitness XP · +35 XP"
		)
		eq(`{some.points.now} {some.points.of}, {some.rows}`, "130 of 200 points, 13 rows")
		eq(math.abs(some.points.fraction - 0.65) < 1e-9, true)
		eq(some.medal, "Steady Rower · 13 of 25")
		eq(some.points.note, "Row in Cedarbrook: 200 points, Level 21")
		-- the 20th row fills the bar, and points go on after it
		local full = card(viewOf(20, HOUR + 60))
		eq(`{full.points.now} {full.points.of}`, "200 points")
		eq(full.points.fraction, 1)
		eq(full.points.note, "You can row in Cedarbrook from Level 21")
		local many = card(viewOf(123, HOUR + 60))
		eq(`{many.points.now} {many.points.of}`, "1,230 points")
		eq(many.medal, "You have them all")
		eq(card(viewOf(1, HOUR + 60)).rows, "1 row")
		-- every course's time to the nearest 5 seconds
		local times = {}
		for _, c in Boats.COURSES do
			table.insert(times, `{c.name} {RowingCard.about(Rowing.REWARDS[c.id].seconds)}`)
		end
		eq(
			table.concat(times, ", "),
			"Two Laps about 1:00, Buoy Weave about 1:20, Figure Eight about 1:45, Four Laps about 2:00"
		)
	end)

	test("rowing's card: whether this hour's Fitness reward is still open", function()
		local v = viewOf(6, HOUR + 60, 2)
		local shut = card(v)
		eq(shut.reward.open, false)
		eq(
			`{shut.reward.title}: {shut.reward.text}`,
			`Fitness reward: Fitness XP again at {clock(HOUR + 3600)}`
		)
		-- once the hour is over it's open again, before the server says so
		local later = card(v, 15, HOUR + 3600)
		eq(later.reward.open, true)
		eq(`{later.reward.title}: {later.reward.text}`, "Fitness reward: +175 Fitness XP · +45 XP")
		-- below its level, on the water, and with the guide leading there
		eq(card(v, 14).locked, true)
		eq(card(v).directions, "Go")
		eq(card(v, 15, nil, true).directions, "Stop")
		v.rowing = "FourLaps"
		local on = card(v, 15, nil, true)
		eq(`{on.course.title}: {on.course.text}, {on.directions}`, "On the water now: Four Laps, None")
	end)

	-- (2026-12-30, seen in Studio) the server's next course is the one after, as soon as they set off
	test("rowing's card on the water says what this row gives, not the next one", function()
		local data: any = { Fitness = { XP = 0 } }
		local set: any = Rules.nextCourse(data)
		Rules.setOff(data)
		local v: any = Rules.view(data, HOUR + 60)
		eq(v.next.id, "BuoyWeave")
		v.rowing = set.id
		local on = card(v)
		eq(`{on.course.text}: {on.reward.text}`, "Two Laps: +100 Fitness XP · +25 XP")
		eq(on.reward.title, "Reward · 2 rows left this hour")
		v.rowing = nil
		eq(card(v).reward.text, "+140 Fitness XP · +35 XP")
	end)

	-- One finished row as RowingService sends it.
	local function reward(over: { [string]: any }?): any
		local r: any = {
			course = "BuoyWeave",
			name = "Buoy Weave",
			seconds = 78.6,
			fitnessXp = 140,
			playerXp = 35,
			points = 10,
			rows = 12,
			totalPoints = 120,
			pointsFor = 200,
			clubBoat = false,
			cedarbrook = false,
			againAt = nil,
			level = 15,
			leveledUp = false,
			fitnessLevel = 4,
			fitnessLevelUp = false,
			walkSpeed = 17.5,
		}
		for k, v in over or {} do
			r[k] = v
		end
		return r
	end

	test("rowing: what the card after a row says, whatever the row gave", function()
		local f = RowingCard.finish(reward(), clock)
		eq(f.name, "Buoy Weave  ·  1:19")
		eq(f.xp, "+140 Fitness XP   +35 XP")
		eq(`{f.points}, {f.total}, {f.fraction}`, "+10 rowing points, 120 of 200, 0.6")
		eq(#f.news + #f.notes, 0, "nothing else to say")
		-- the hour's two rewards used: points only, and when Fitness XP is back
		local none = RowingCard.finish(reward({ fitnessXp = 0, playerXp = 0, againAt = HOUR + 3600 }), clock)
		eq(none.xp, nil)
		eq(none.points, "+10 rowing points")
		eq(table.concat(none.notes, "/"), `Fitness XP again at {clock(HOUR + 3600)}`)
		-- a new level and a new Fitness level; the club boat after the tenth; Cedarbrook after the twentieth
		local up = RowingCard.finish(
			reward({ leveledUp = true, level = 16, fitnessLevelUp = true, fitnessLevel = 5, walkSpeed = 18 }),
			clock
		)
		eq(table.concat(up.news, "/"), "Level 16!/Fitness 5!  ·  walk speed 18")
		-- the walking speed is the new Fitness level's own, at every level, by the server's rules
		for level = 2, Fitness.MAX_LEVEL do
			local data: any = { TotalXP = 0, Fitness = { XP = Fitness.LEVELS[level].xp - 1 } }
			local g = Rules.finish(data, "BuoyWeave", HOUR)
			eq(`{g.fitnessBefore.level} {g.fitnessAfter.level}`, `{level - 1} {level}`)
			local said = RowingCard.finish(
				reward({
					fitnessLevelUp = true,
					fitnessLevel = g.fitnessAfter.level,
					walkSpeed = g.fitnessAfter.speed,
				}),
				clock
			)
			eq(said.news[1], `Fitness {level}!  ·  walk speed {Fitness.LEVELS[level].speed}`)
		end
		local server = fs.readFile("src/server/Services/RowingService.luau")
		eq(server:find("walkSpeed = g.fitnessAfter.speed", 1, true) ~= nil, true, "after the row, not before")
		eq(
			RowingCard.finish(reward({ clubBoat = true }), clock).notes[1],
			"From now on you row the club boat"
		)
		local ready = RowingCard.finish(reward({ cedarbrook = true, totalPoints = 200 }), clock)
		eq(ready.notes[1], "Cedarbrook's rowing is ready for you at Level 21")
		eq(ready.total, "200 of 200")
		eq(RowingCard.finish(reward({ totalPoints = 1230 }), clock).total, "1,230 in all")
		-- all of it on every screen, and full size where it fits
		for _, high in { 262, 317, 344, 510, 720, 1040 } do
			for _, tall in { 180, 240, 320, 400 } do
				local y, scale = RowingCard.place(high, tall)
				assert(
					y - tall * scale / 2 >= 5.99 and y + tall * scale / 2 <= high - 5.99,
					`{tall} on {high}`
				)
				eq(scale == 1, tall <= high - 12, `{tall} on {high}: {scale}`)
			end
		end
	end)

	test(
		"rowing: the card after a row comes up, and goes by itself, at a tap or with the next row",
		function()
			eq(Screen({ open = false }).gui, nil, "switched off: nothing at all")
			local s = Screen()
			eq(s.card.Visible, false)
			s.fire("State", viewOf(3, HOUR))
			s.fire("Refused", "Every boat is out")
			eq(s.card.Visible, false, "only a finished row brings it")
			local function said(name)
				local l = s.card:FindFirstChild(name, true)
				return if l.Visible then l.Text else nil
			end
			s.fire("Reward", reward({ againAt = HOUR + 3600 }))
			eq(s.card.Visible, true)
			eq(said("Title"), "Row complete! 🎉")
			eq(said("Xp"), "+140 Fitness XP   +35 XP")
			eq(said("Gave"), "+10 rowing points")
			eq(said("Total"), "120 of 200")
			eq(math.abs(s.card:FindFirstChild("Fill", true).Size.X.Scale - 0.6) < 1e-6, true)
			eq(said("News"), nil, "no empty lines")
			eq(said("Notes"):sub(1, 19), "Fitness XP again at")
			s.pass(12)
			eq(s.card.Visible, false, "after 12 seconds, as a run's")
			s.fire("Reward", reward({ fitnessXp = 0, playerXp = 0 }))
			eq(said("Xp"), nil)
			eq(said("Notes"), nil)
			s.pass(6)
			s.tap(s.card:FindFirstChild("Done", true))
			eq(s.card.Visible, false, "at a tap")
			s.fire("Reward", reward())
			s.pass(7)
			eq(s.card.Visible, true, "the last one's time doesn't end this one")
			s.fire("State", { rowing = "TwoLaps" })
			eq(s.card.Visible, false, "off on the next row")
			-- a short screen: smaller, and all on it
			local low = Screen({ high = 262, tall = 320 })
			low.fire("Reward", reward())
			eq(math.abs(low.card:FindFirstChildOfClass("UIScale").Scale - 250 / 320) < 1e-4, true)
			eq(math.abs(low.card.Position.Y.Offset - 131) <= 1, true)
			-- its button is big enough for a thumb, and no words are under 12
			eq(s.card:FindFirstChild("Done", true).Size.Y.Offset, 44)
			for _, d in s.card:GetDescendants() do
				if d:IsA("TextLabel") then
					assert(d.TextSize >= 12, d.Name)
				end
			end
			-- the level-up card and an event's notice wait for it, as for a run's
			local unlock = fs.readFile("src/client/Controllers/UnlockController.luau"):gsub("\r\n", "\n")
			eq(unlock:find('Net.event("RowingUpdate").OnClientEvent:Connect', 1, true) ~= nil, true)
			local events = fs.readFile("src/client/Controllers/EventController.luau")
			eq(
				events:find(`"{s.gui.Name}"`, 1, true) ~= nil
					and events:find(`"{s.card.Name}"`, 1, true) ~= nil,
				true
			)
			local start = fs.readFile("src/client/init.client.luau")
			eq(start:find('"RowFinishController"', 1, true) ~= nil, true, "started with the others")
		end
	)

	test(
		"Maps: the rowing deck, with the guide leading there, from Level 15 and only once rowing is open",
		function()
			local function deck(s)
				return s.body:FindFirstChild("Rowing deck")
			end
			local function places(s)
				local out = {}
				for _, child in s.body:GetChildren() do
					table.insert(out, child:IsA("Frame") and child.Name or `[{child.Text}]`)
				end
				return table.concat(out, ", ")
			end
			local off = Screen({ open = false, level = 15, here = "Maplewood" })
			off.draw()
			eq(deck(off), nil, "switched off")
			eq(
				off.body:FindFirstChild("Directions", true):IsA("Frame"),
				true,
				"no button, only the card about jobs"
			)
			local before = places(off)
			eq(
				before:find("Maplewood Park", 1, true) ~= nil and before:find("Commerce Park", 1, true) ~= nil,
				true,
				"as it was"
			)
			local early = Screen({ level = 14, here = "Maplewood" })
			early.draw()
			eq(places(early), before, "Level 14: as it was")
			local s = Screen({ level = 15, here = "Westbridge" })
			s.draw()
			local card_ = deck(s)
			eq(card_:FindFirstChild("Label").Text, "Rowing deck")
			-- the last of the district it stands in, at the deck itself
			eq(card_.LayoutOrder, 6, "after Westbridge's four")
			local button = card_:FindFirstChild("Directions")
			eq(button.Size.Y.Offset, 44)
			eq(button.Text, "Directions")
			s.tap(button)
			eq(s.to, "the lake")
			eq(`{s.at.X}, {s.at.Z}`, "-110, -641")
			eq(s.toasts[1], "Follow the gold trail to the lake")
			eq(deck(s):FindFirstChild("Directions").Text, "Stop", "drawn again")
			eq(s.closed, nil)
			s.pass(0.7)
			eq(s.closed, true, "the phone goes down")
			eq(s.maps.leadingTo(s.maps.DECK), true)
			s.tap(deck(s):FindFirstChild("Directions"))
			eq(s.to, nil)
			eq(s.toasts[2], "Directions off")
			-- another app open: nothing to draw
			local n = s.draws
			s.app = "Community"
			s.maps.toggle(s.maps.DECK)
			eq(s.draws, n)
			-- on a job, and already there
			local busy = Screen({ job = true })
			busy.maps.toggle(busy.maps.DECK)
			eq(busy.toasts[1], "Directions saved for after your job")
			busy.pass(1)
			eq(busy.closed, nil, "the phone stays up")
			local there = Screen({ at = { X = -112, Z = -639 } })
			there.maps.toggle(there.maps.DECK)
			eq(there.toasts[1], "You're already at the lake")
			eq(there.to, nil)
		end
	)

	test(
		"rowing: Ms. Tran's button leads where Maps does, and the level-up card's line opens the Fitness page",
		function()
			local s = Screen()
			local button = MessageTexts.ROWING.button
			eq(button.Kind == "Directions" and button.Target == s.maps.DECK, true)
			eq(
				type((Messages.PLACES :: any)[button.Target].at),
				"table",
				"the phone finds it with nothing built there"
			)
			eq(MessageTexts.ROWING.level, Rowing.LEVEL)
			-- the line, among the clubs and events, for the level that opens it
			local line
			for _, e in Unlocks.build({ events = { Rowing.NEWS } }) do
				line = e
			end
			eq(`{line.name}, Level {line.level}, {line.app}`, "Rowing on Commons Lake, Level 15, Community")
			eq(line.kind, "Opportunity")
			local unlock = fs.readFile("src/client/Controllers/UnlockController.luau"):gsub("\r\n", "\n")
			eq(unlock:find("e.key == `Event:{Rowing.NEWS.id}`", 1, true) ~= nil, true)
			eq(line.key, `Event:{Rowing.NEWS.id}`)
			eq(Rowing.open(), Boats.OPEN and Levels.LEVEL_14 and Levels.LEVEL_15, "one switch for all of it")
		end
	)

	test("rowing: the screen names the course over its buoys, and the longest name fits", function()
		local src = fs.readFile("src/client/Controllers/BoatController.luau"):gsub("\r\n", "\n")
		-- (T&L's screen: the label's own lines, off Studio)
		local lines = src:match("(\n\tlocal passed = if turn then .-)\n\tif turn then")
		assert(lines, "the count's two lines")
		local function says(course: string?, next: number, of: number): string
			local count = {}
			local turn = if next <= of then {} else nil
			require("@lune/luau").load(lines, {
				environment = {
					count = count,
					turn = turn,
					r = { course = course, next = next, turns = table.create(of, {}) },
				} :: any,
			})()
			return count.Text
		end
		eq(says("Buoy Weave", 3, 16), "Buoy Weave\nBuoy 3 of 16")
		eq(says("Buoy Weave", 17, 16), "Buoy Weave\nFinished")
		eq(says(nil, 1, 4), "Buoy 1 of 4")
		-- the name comes with the course's turns, and a free row has neither
		eq(src:find("turns, course = c.turns, c.name", 1, true) ~= nil, true)
		eq(src:find("count.Visible = #r.turns > 0", 1, true) ~= nil, true)
		eq(src:find("count.Size = UDim2.fromOffset(130, 44)", 1, true) ~= nil, true)
		for _, c in Boats.COURSES do
			-- (Gotham Medium at 15 is under 0.62 of its size a letter)
			for _, words in { c.name, `Buoy {#c.turns} of {#c.turns}` } do
				assert(#words * 15 * 0.62 <= 130 - 8, words)
			end
		end
	end)

	test(
		"the helper's hire card is a drawing: the approved plan's words, and nothing in the game uses it",
		function()
			local HelperView = require("../src/client/Phone/HelperView")
			local Format = require("../src/shared/Util/Format")
			local plan = fs.readFile("docs/gameplay/HELPER_ROBUX_EXCEPTION_PROPOSAL.md")
				:gsub("%s+", " ")
				:gsub("[%*>]", "")
			plan = plan:gsub("%s+", " ")
			local offered = HelperView.words("Robux", Format.robux(199), "$15,000")
			local cash = HelperView.words("Cash", Format.robux(199), "$15,000")
			-- (Julie, 2026-12-29: "i would just say hire one now for 199 ( with robux symbol)")
			eq(#offered.text, 2)
			eq(offered.text[2], `Hire one now for {Format.ROBUX_ICON} 199.`)
			for _, line in offered.text do
				for _, gone in { "Level 17", "$15,000", "wait", "for good" } do
					eq(line:find(gone, 1, true), nil, gone)
				end
			end
			for _, w in { offered, cash } do
				for _, line in w.text do
					-- (the plan writes the icon out in words)
					local start = line:split(Format.ROBUX_ICON)
					for _, piece in start do
						local want = piece:gsub("^ 199", ""):gsub("^%s+", ""):gsub("%s+$", "")
						assert(want == "" or plan:find(want, 1, true), `not the plan's words: {want}`)
					end
				end
				eq(w.no, "Not now")
			end
			eq(offered.hire, `Hire for {Format.robux(199)}`)
			eq(cash.hire, "Hire for $15,000")
			eq(HelperView.words("Have", "", "").title, "Your helper is already with you.")
			-- drawn: no words under 12, both buttons the same size and big enough, and neither does anything
			local connected = 0
			local kit = require("../src/client/Phone/Kit").new({
				Instance = roblox.Instance,
				Color3 = roblox.Color3,
				UDim = roblox.UDim,
				UDim2 = roblox.UDim2,
				Vector2 = roblox.Vector2,
				Enum = roblox.Enum,
				connect = function()
					connected += 1
				end,
			}, { surface = "Dark" })
			local root = roblox.Instance.new("Frame")
			local drawn = HelperView.card(kit, root, offered, 400)
			HelperView.row(kit, root, 1, offered)
			HelperView.row(kit, root, 2, HelperView.words("Have", "", ""))
			eq(connected, 0, "no button does anything")
			local hire, no = drawn:FindFirstChild("Hire", true), drawn:FindFirstChild("NotNow", true)
			eq(hire.Size, no.Size, "saying no is as easy as saying yes")
			eq(hire.Size.Y.Offset >= 44, true)
			for _, d in root:GetDescendants() do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					assert(d.TextSize >= 12, d.Name)
				end
			end
			-- no code asks for it (there's no product, and the look needs Julie's yes)
			for _, folder in { "src/client", "src/client/Controllers", "src/client/Phone" } do
				for _, name in fs.readDir(folder) do
					if name:match("%.luau$") and name ~= "HelperView.luau" then
						eq(fs.readFile(`{folder}/{name}`):find("HelperView", 1, true), nil, name)
					end
				end
			end
		end
	)

	test(
		"rowing's five medals: Julie's pictures, each with its grey copy, unseen until rowing opens",
		function()
			local MedalArt = require("../src/shared/Config/MedalArt")
			eq(#Achievements.ROWING, 5)
			for _, a in Achievements.ROWING do
				eq(MedalArt[a.id] ~= nil and MedalArt[a.id].locked ~= nil, true, `{a.id}: both pictures`)
				eq(
					Achievements.byId[a.id] ~= nil,
					Rowing.open(),
					`{a.id}: in the collection only once it's open`
				)
			end
		end
	)

	-- The card on the page, for a narrow phone and a wide one.
	test(
		"rowing's card on the Fitness page: every line, big buttons, and one quiet line below its level",
		function()
			local View = require("../src/client/Phone/CommunityView")
			local Kit = require("../src/client/Phone/Kit")
			local Tokens = require("../src/client/Phone/Tokens")
			local handlers = {}
			local deps = {
				kit = Kit.new({
					Instance = roblox.Instance,
					Color3 = roblox.Color3,
					UDim = roblox.UDim,
					UDim2 = roblox.UDim2,
					Vector2 = roblox.Vector2,
					Enum = roblox.Enum,
					ColorSequence = roblox.ColorSequence,
					connect = function(inst, event, fn)
						if event == "Activated" then
							handlers[inst] = fn
						end
					end,
				}, { surface = "Dark", accent = Tokens.COLORS.RoyalBlue }),
				icon = function() end,
				medal = function(parent, a, _, locked)
					local f = roblox.Instance.new("Frame")
					f.Name = if locked then "Grey" else "Medal"
					f.Parent = parent
					return f
				end,
			}
			local function draw(rowing, set)
				local log = {}
				local body = roblox.Instance.new("Frame")
				View.fitness(body, 1, deps, {
					fitness = {
						level = 4,
						maxLevel = 10,
						totalXp = "1,350",
						fraction = 0.3,
						xpLeft = "650",
						xpInto = "350",
						xpFor = "1,000",
						isMax = false,
						speed = "17.5",
						nextUnlock = "18 at Level 5",
						slowest = "16",
						fastest = "21",
					},
					stats = { { title = "Runs finished", value = "21", note = "club runs" } },
					clubs = {},
					rowing = rowing,
					rowingMedals = set,
				}, {
					rowDirections = function()
						table.insert(log, "directions")
					end,
					seeRowingMedals = function()
						table.insert(log, "medals")
					end,
				})
				return body, log
			end
			local set = { title = "Rowing medals", got = 2, medals = {} }
			for i, a in Achievements.ROWING do
				table.insert(set.medals, { medal = a, owned = i <= 2 })
			end
			local body, log = draw(card(viewOf(13, HOUR + 60, 1)), set)
			local panel = body:FindFirstChild("Rowing")
			local said = {}
			for _, d in panel:GetDescendants() do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					if d.Text ~= "" then
						said[d.Text] = true
						assert(d.TextSize >= 12, d.Name)
					end
				end
				if handlers[d] then
					eq(d.Size.Y.Offset >= 44, true, `{d.Name}: big enough for a thumb`)
				end
			end
			for _, line in
				{
					"Rowing",
					"Commons Lake · any time",
					"Buoy Weave · about 1:20",
					"13 rows",
					"Steady Rower · 13 of 25",
					"Row in Cedarbrook: 200 points, Level 21",
					"Directions",
				}
			do
				assert(said[line], `missing: {line}`)
			end
			handlers[panel:FindFirstChild("Directions", true)]()
			local row = body:FindFirstChild("RowingMedals")
			eq(row:FindFirstChild("Title", true).Text, "Rowing medals")
			eq(row:FindFirstChild("Got", true).Text, "2 of 5 ›")
			eq(row:FindFirstChild("RowLegend", true):FindFirstChild("Grey") ~= nil, true, "grey until earned")
			handlers[row]()
			eq(table.concat(log, " "), "directions medals")
			-- on the water: no Directions
			local v = viewOf(13, HOUR + 60, 1)
			v.rowing = "TwoLaps"
			eq((draw(card(v), set)):FindFirstChild("Directions", true), nil)
			-- below its level: one quiet line
			local quiet = draw(card(viewOf(0, HOUR + 60), 14), nil):FindFirstChild("Rowing")
			eq(quiet:FindFirstChild("Where", true).Text, "Opens at Level 15")
			eq(quiet:FindFirstChild("Points", true), nil)
			eq(quiet:FindFirstChildOfClass("TextButton"), nil)
			-- switched off: the page as it was
			eq((draw(nil, set)):FindFirstChild("RowingMedals"), nil)
		end
	)
end
