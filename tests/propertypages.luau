-- Whole properties on the phone (Department 12, Level 15): what each page says, what each button does on
-- Gameplay's real server code, and that everything fits on every phone. The phone is tests/propertyphone.luau's;
-- run by tests/run.luau, which hands over `test`, `eq`, its town and its widths of Builder Sans.

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local CallHistory = require("../src/client/Phone/CallHistory")
local Format = require("../src/shared/Util/Format")
local HudLayout = require("../src/shared/Util/HudLayout")
local JobBar = require("../src/shared/Util/JobBar")
local Jobs = require("../src/shared/Config/Jobs")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")
local Properties = require("../src/shared/Config/Properties")
local PropertyPages = require("../src/shared/Util/PropertyPages")
local PropertyRules = require("../src/shared/Util/PropertyRules")
local PropertyView = require("../src/client/Phone/PropertyView")
local jobHud = require("./jobhud")
local propertyPhone = require("./propertyphone")

-- The screens inside Roblox's safe area, held sideways and upright.
local SCREENS = {
	{ "iPhone 7", 667, 317 },
	{ "iPhone 17 Pro", 750, 344 },
	{ "smallest", 568, 262 },
	{ "low", 640, 240 },
	{ "a big one", 932, 372 },
}

-- What's on the call screen besides its two buttons (PhoneController's ui).
local PIECES = {
	"callCard",
	"callJob",
	"callPay",
	"callStats",
	"callTag",
	"callTagText",
	"callPortrait",
	"callName",
	"callPlace",
	"callQuote",
}

return function(T: { test: any, eq: any, bench: any, measure: any, activated: { [any]: () -> () } })
	local test, eq, bench, measure = T.test, T.eq, T.bench, T.measure

	local function propertyOf(id: string, done: { [string]: boolean }?): any
		return PropertyRules.view(if done then { Open = id, Done = done } else nil, Properties.byId[id], Jobs)
	end
	-- every shape the phone has on these screens, and on a computer and a tablet
	local function layouts(): { any }
		local out = {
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
	local function phone(world: any, me: any, options: any?): any
		local o = options or {}
		o.measure = measure
		return propertyPhone(world, me, o)
	end
	-- Somebody at Level 15 whom Mr. Langford has asked over before, in front of the crescent's fifth house.
	local function working(options: any?): (any, any, any)
		local world = bench.town()
		local me = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(-350, 3, -1080))
		world.data[me].Properties = { Asked = { First = 1 }, Wait = 0, Rang = {} }
		return world, me, phone(world, me, options)
	end
	local function untilHeCalls(p: any): any
		for _ = 1, 100 do
			p.pass(1)
			if p.calls.ringing then
				return p.calls.ringing
			end
		end
		error("nobody called")
	end
	local function has(p: any, words: string, root: any?)
		eq(p.says(words, root), true, `"{words}" is in: {table.concat(p.words(root), " | ")}`)
	end
	local function hasNot(p: any, words: string, root: any?)
		eq(p.says(words, root), false, `"{words}" isn't in: {table.concat(p.words(root), " | ")}`)
	end

	test("whole properties: the words, from the server's own figures", function()
		local cash = Format.cash
		local crescent = propertyOf("WillowCrescent")
		local pays = {}
		for i, stop in crescent.stops do
			pays[i] = cash(stop.pay)
		end
		local call = PropertyPages.call(crescent, crescent.stops[2].jobId, cash)
		eq(call.first == `{pays[2]} first` and call.all == `{cash(crescent.pay)} in all`, true, "the pay")
		eq(call.tag == "3 STOPS" and call.allName == "All 3 stops", true, "how many")
		eq(
			`{call.rows[1].name}, {call.rows[2].name}, {call.rows[3].name}`,
			"Yards 4 to 6, Yards 1 to 3, Yards 7 to 9",
			"the one it starts with first"
		)
		eq(
			call.rows[1].now == true and not call.rows[2].now and call.rows[2].pay == pays[1],
			true,
			"which stands out"
		)
		eq(
			PropertyPages.strip(crescent, crescent.stops[2].jobId, cash),
			`{pays[2]} first, {cash(crescent.pay)} in all · Willow Crescent`,
			"the strip: the same words"
		)
		eq(
			PropertyPages.call(propertyOf("MaplewoodYards"), "OakLaneYards", cash).allName,
			"Both stops",
			"of two"
		)
		local stop = {
			id = "WillowCrescent",
			name = "Willow Crescent",
			stop = "Yards 4 to 6",
			at = 2,
			of = 3,
			total = 845,
		}
		eq(
			PropertyPages.at(stop) == "Stop 2 of 3" and PropertyPages.done(stop) == "2 of 3 stops done",
			true,
			"a stop"
		)
		eq(PropertyPages.all(stop, cash), nil, "no total before the last")
		stop.at = 3
		local name, all = PropertyPages.all(stop, cash)
		eq(
			PropertyPages.done(stop) == "All 3 stops done"
				and name == "All 3, before tips"
				and all == cash(845),
			true,
			"the last"
		)
		stop.at, stop.of = 2, 2
		eq(PropertyPages.done(stop), "Both stops done", "of two")
		local begun = propertyOf(
			"WillowCrescent",
			{ [crescent.stops[1].jobId] = true, [crescent.stops[2].jobId] = true }
		)
		eq(PropertyPages.left(begun, cash), `1 stop left  ·  {pays[3]} to earn`, "what's left")
		local rows = PropertyPages.rows(begun, cash)
		eq(
			rows[1].done == true and rows[1].pay == nil and rows[3].done == false and rows[3].pay == pays[3],
			true,
			"ticks"
		)
		eq(PropertyPages.giveUp(crescent).body, "It costs nothing.", "nothing done yet")
		eq(
			PropertyPages.giveUp(begun).body,
			"It costs nothing, and the 2 stops you finished stay paid.",
			"two done"
		)
		-- (Julie: "about one in every ten calls unless you have a high score for landscaping then 2 out of 10")
		eq(PropertyPages.often(Properties.GAP), "about 1 call in 10", "as Julie said")
		eq(PropertyPages.often(Properties.GAP_REGULAR), "about 2 calls in 10", "and regularly")
		-- no figure is written into a page
		for _, file in
			{
				"shared/Util/PropertyPages",
				"client/Phone/PropertyView",
				"client/Phone/CallPage",
				"client/Controllers/PropertyApp",
			}
		do
			for line in fs.readFile(`src/{file}.luau`):gmatch("[^\n]+") do
				local code = line:gsub("%-%-.*", "")
				eq(code:find("%$%d"), nil, `{file}: {line}`)
			end
		end
	end)

	test("whole properties: the slim bar says which stop it is, and still fits", function()
		local function lay(words: any): any
			return JobBar.lay(words, measure, HudLayout.BAR_WIDEST)
		end
		for _, property in Properties.LIST do
			for i, id in property.stops do
				local at = `Stop {i} of {#property.stops}`
				local way = lay(JobBar.travel(property.names[id], at))
				eq(
					way.name and way.name.text,
					`{at}: {property.names[id]}`,
					"on the way: whole, on every phone"
				)
				for _, step in Jobs[id].steps do
					for _, done in { 0, 64, 100 } do
						local words = JobBar.work(
							{ label = step.label, kind = step.kind, cleared = done, needed = 100, at = at } :: any
						)
						local laid = lay(words)
						eq(laid.name.text:sub(1, #at + 2), `{at}: `, `{id}: {laid.name.text}`)
						eq(laid.width <= HudLayout.BAR_WIDEST, true, `{id}: {laid.width} px`)
					end
				end
			end
		end
		-- every other job's bar is as it was
		eq(#JobBar.travel("Junction Freight & Parcel").forms, 1, "a place alone")
		eq(
			JobBar.work({ label = "Sweep the store", kind = "Trash", cleared = 1, needed = 9 } :: any).forms[1]
				:find("Stop"),
			nil,
			"a step alone"
		)
	end)

	test(
		"whole properties: the call and the driving strip fit on every phone, and an ordinary call is as before",
		function()
			local world, me = working()
			for _, shape in layouts() do
				local name, L = shape[1], shape[2]
				for _, screen in if name == "computer" then SCREENS else { SCREENS[1] } do
					local p =
						phone(world, me, { layout = L, screen = { width = screen[2], height = screen[3] } })
					local ui = p.ui
					local wide = L.kind == "Expanded"
					local inner =
						{ w = L.w - (if L.full then 0 else 24), h = L.h - (if L.full then 0 else 24) }
					local function across(label: any): number
						return measure(label.Text, label.TextSize, label.Font.Name:find("Extra") ~= nil)
					end
					-- the job card's own box, and the row of buttons under it (beside it on the bigger phone)
					local function check(what: string, slack: number?)
						local card = ui.callCard
						local top, tall = card.Position.Y.Offset, card.Size.Y.Offset
						local bottom = if wide
							then inner.h
							else inner.h + ui.answerButton.Parent.Position.Y.Offset - 92
						eq(
							top + tall <= bottom + (slack or 0),
							true,
							`{name}: {what}: its card ends at {top + tall}, room to {bottom}`
						)
						local room = (if wide then card.Size.X.Scale * inner.w else inner.w - 32) - 28
						eq(across(ui.callPay) <= room, true, `{name}: {what}: the pay`)
						-- the name's lines end above the pay
						local nameRoom = room - (if ui.callTag.Visible then 84 else 0)
						local lines = p.measured(
							ui.callJob.Text,
							15,
							ui.callJob.Font,
							roblox.Vector2.new(nameRoom, 0)
						).Y / 18
						eq(
							10 + lines * 18 <= ui.callPay.Position.Y.Offset + 4,
							true,
							`{name}: {what}: the name over the pay`
						)
						if ui.callQuote.Visible then
							local quote = p.measured(
								ui.callQuote.Text,
								13,
								ui.callQuote.Font,
								roblox.Vector2.new(inner.w - 48, 0)
							).Y
							eq(
								ui.callQuote.Position.Y.Offset + math.min(quote, 48) <= top,
								true,
								`{name}: {what}: what they say`
							)
						end
						return room
					end
					for _, property in Properties.LIST do
						for _, jobId in property.stops do
							local view = propertyOf(property.id)
							p.showCall({
								id = jobId,
								jobId = jobId,
								npcId = property.npcId,
								line = world.config("NPCs")[property.npcId].needs[jobId][1],
								property = view,
							})
							local room = check(property.name)
							eq(
								ui.callJob.Text == property.name and ui.callTagText.Text == `{view.of} STOPS`,
								true,
								"its name and how many"
							)
							eq(ui.callStats.Visible, false, "no XP, time or gear")
							if wide then
								-- Decline and Answer stand clear of each other, of the card and of the screen's edge
								local no, yes = ui.declineButton, ui.answerButton
								local half = yes.Size.X.Offset / 2
								local noAt = no.Parent.Position.X.Scale * inner.w
								local yesAt = yes.Parent.Position.X.Scale * inner.w
								local cardEnd = (ui.callCard.Position.X.Scale + ui.callCard.Size.X.Scale)
									* inner.w
								eq(half >= 26 and no.Size == yes.Size, true, `{name}: room for a finger`)
								eq(
									yesAt - noAt - 2 * half >= 11.99
										and noAt - half - cardEnd >= 7.99
										and inner.w - yesAt - half >= 11.99,
									true,
									`{name}: {yesAt - noAt - 2 * half} px between Decline and Answer, {noAt - half - cardEnd} to the card`
								)
								local place = ui.callPlace
								eq(
									place.Position.X.Offset
											+ place.Size.X.Scale * inner.w
											+ place.Size.X.Offset
										<= ui.callCard.Position.X.Scale * inner.w - 6,
									true,
									`{name}: the place ends before the card beside it`
								)
								local places = p.measured(
									place.Text,
									place.TextSize,
									place.Font,
									roblox.Vector2.new(place.Size.X.Scale * inner.w - 16, 0)
								).Y
								eq(
									place.Position.Y.Offset + places <= inner.h,
									true,
									`{name}: "{place.Text}" is on the screen`
								)
							end
							local list = ui.callCard:FindFirstChild("Stops")
							local beside = ui.callCard:FindFirstChild("InAll")
							eq(
								#list:GetChildren(),
								view.of + (if beside then 0 else 1),
								`{name}: every stop, and the total once`
							)
							if beside then
								eq(
									across(ui.callPay) + 8 + across(beside) <= room,
									true,
									`{name}: the total beside the pay`
								)
							end
							for _, row in list:GetChildren() do
								eq(
									across(row:FindFirstChild("Name")) + 8 + across(row:FindFirstChild("Pay"))
										<= room,
									true,
									`{name}: {row.Name}`
								)
							end
							-- the strip over the road: the money whole, the name after it, two lines at most
							local line = ui.driveJob
							local stripRoom = math.clamp(0.46 * screen[2], 280, 400) - 176
							local function linesOf(words: string): number
								return p.measured(
									words,
									line.TextSize,
									line.Font,
									roblox.Vector2.new(stripRoom, 0)
								).Y / math.ceil(line.TextSize * 1.2)
							end
							-- (where the name has no room, how many stops it is)
							local tall = linesOf(line.Text)
							eq(
								tall <= 2 and line.TextSize >= 12,
								true,
								`{screen[1]}: the strip's "{line.Text}" in {tall} lines at {line.TextSize}`
							)
							local short = line.Text:find(` · {view.of} stops`, 1, true) ~= nil
							eq(
								short or line.Text:find(` · {property.name}`, 1, true) ~= nil,
								true,
								`{screen[1]}: the money, then the name or the stops: "{line.Text}"`
							)
							if screen[2] >= 667 or property.id == "WillowCrescent" then
								eq(short, false, `{screen[1]}: the name`)
							end
						end
					end
					-- an ordinary call after it: nothing of the property's is left (where it all goes is
					-- tests/callscreen.luau's)
					local plain = {
						id = "plain",
						jobId = "LawnMowing",
						npcId = "Collins",
						line = "My lawn needs mowing.",
					}
					p.showCall(plain)
					check("an ordinary call")
					local fresh =
						phone(world, me, { layout = L, screen = { width = screen[2], height = screen[3] } })
					fresh.showCall(plain)
					for _, piece in PIECES do
						local now, before = ui[piece], fresh.ui[piece]
						eq(
							now.Position == before.Position
								and now.Size == before.Size
								and now.Visible == before.Visible,
							true,
							`{name}: an ordinary call's {piece}, as if no property had called`
						)
						if now:IsA("TextLabel") then
							eq(
								now.Text == before.Text and now.TextSize == before.TextSize,
								true,
								`{name}: {piece}'s words`
							)
						end
					end
					for _, button in { "declineButton", "answerButton" } do
						eq(
							ui[button].Size == fresh.ui[button].Size
								and ui[button].Position == fresh.ui[button].Position
								and ui[button].Parent.Position == fresh.ui[button].Parent.Position,
							true,
							`{name}: an ordinary call's {button}`
						)
					end
					eq(
						ui.callStats.Visible
							and ui.callTagText.Text == "STANDARD"
							and ui.callPay.TextSize == 32,
						true,
						"as it was"
					)
					eq(
						ui.callCard:FindFirstChild("Stops") == nil
							and ui.callCard:FindFirstChild("InAll") == nil,
						true,
						"no stops"
					)
					eq(ui.driveJob.Text == fresh.ui.driveJob.Text, true, `{name}: the strip's words`)
				end
			end
		end
	)

	-- (Level 16) on the smallest phone held upright a total like "$1,320 in all" doesn't fit beside the pay
	test("whole properties: a total of $1,000 and more ends on the call's card, on every phone", function()
		local world, me = working()
		for _, shape in layouts() do
			local name, L = shape[1], shape[2]
			local p = phone(world, me, {
				layout = L,
				screen = { width = SCREENS[1][2], height = SCREENS[1][3] },
			})
			local ui, wide = p.ui, L.kind == "Expanded"
			local tall = L.h - (if L.full then 0 else 24)
			local wideness = L.w - (if L.full then 0 else 24)
			local function show(property: any, each: number?): (number, any)
				local view = propertyOf(property.id)
				if each then
					view.pay = each * view.of
					for _, stop in view.stops do
						stop.pay = each
					end
				end
				local jobId = property.stops[1]
				p.showCall({
					id = jobId,
					jobId = jobId,
					npcId = property.npcId,
					line = world.config("NPCs")[property.npcId].needs[jobId][1],
					property = view,
				})
				local card = ui.callCard
				local bottom = if wide then tall else tall + ui.answerButton.Parent.Position.Y.Offset - 92
				return bottom - card.Position.Y.Offset - card.Size.Y.Offset, card:FindFirstChild("InAll")
			end
			for _, property in Properties.LIST do
				for _, each in { 440, 990 } do
					local spare, beside = show(property, each)
					eq(spare >= 0, true, `{name}: {#property.stops} x ${each}: {spare} px left`)
					local room = (if wide then ui.callCard.Size.X.Scale * wideness else wideness - 32) - 28
					local pay = measure(ui.callPay.Text, ui.callPay.TextSize, true)
					eq(pay <= room, true, `{name}: {ui.callPay.Text}`)
					if beside then
						local all =
							measure(beside.Text, beside.TextSize, beside.Font.Name:find("Extra") ~= nil)
						eq(pay + 8 + all <= room, true, `{name}: {beside.Text} beside {ui.callPay.Text}`)
					end
				end
				-- a smaller total: the pay is as big as it was (only the smallest phone's bigger one has it at 26)
				if property.id ~= "CenterField" then
					show(property)
					eq(
						ui.callPay.TextSize,
						if name == "smallest, bigger" then 26 else 32,
						`{name}: {property.name}`
					)
				end
			end
		end
	end)

	test(
		"whole properties: called, put aside, carried on and given up from the phone, on the real server",
		function()
			local world, me, p = working()
			p.start()
			hasNot(p, "Carry on")
			local call = untilHeCalls(p)
			eq(
				call.property ~= nil and p.ui.callView.Visible,
				true,
				"Mr. Langford's property is on the call screen"
			)
			eq(
				p.ui.callName.Text == "Mr. Langford" and p.ui.callJob.Text == "Willow Crescent",
				true,
				"who and what"
			)
			world.send(me, "CallAction", "Accept", call.id)
			p.pass(0.3)
			p.render()
			-- on the way: the stop, and "Carry on later"
			has(p, "Willow Crescent")
			has(p, "Stop 1 of 3  ·  Yards 4 to 6")
			hasNot(p, "CURRENT JOB")
			local function first(): any -- the highest card in the app
				local found = nil
				for _, card in p.body:GetChildren() do
					if card:IsA("Frame") and (not found or card.LayoutOrder < found.LayoutOrder) then
						found = card
					end
				end
				return found.Name
			end
			eq(first(), "Property", "the stop's at the top, not under the settings")
			p.tap("Carry on later")
			p.pass(0.3)
			eq(p.calls.active, nil, "put aside")
			has(p, "3 stops left")
			has(p, "Carry on")
			hasNot(p, "CURRENT JOB")
			eq(
				p.body:FindFirstChild("Property").LayoutOrder < p.body:FindFirstChild("Card").LayoutOrder,
				true,
				"at the top"
			)
			-- its call in the history: the property, and still under way
			has(p, "Willow Crescent · 3 stops")
			-- carry on: the phone goes down, the trail is in view
			p.tap("CarryOn")
			eq(p.open, false, "the phone goes down")
			p.pass(0.3)
			eq(p.calls.active ~= nil, true, "on the way again")
			-- work it; between two stops the next one is announced, and can be put aside there too
			bench.mow(world, me)
			p.catchUp()
			p.start()
			eq(p.calls.active, nil, "done and paid")
			has(p, "The next stop comes up in a moment.")
			has(p, "✓  Yards 4 to 6")
			p.tap("Later")
			p.pass(Properties.NEXT_STOP_SECONDS + 1)
			eq(p.calls.active, nil, "it doesn't start")
			has(p, "2 stops left")
			-- somebody else's job first: it waits, without its buttons
			p.calls.active = { id = "x", npcId = "Collins", jobId = "LawnMowing" }
			p.render()
			has(p, "Carry on once this job is done.")
			eq(p.body:FindFirstChild("Property"):FindFirstChild("CarryOn", true), nil, "no button")
			p.calls.active = nil
			p.render()
			-- a call that's ringing is answered first
			if p.calls.ringing then
				p.tap("CarryOn")
				eq(p.toast(), "Answer your call first", "the server says so")
				table.clear(p.toasts)
				world.send(me, "CallAction", "Decline", p.calls.ringing.id)
				p.pass(1)
			end
			-- an ordinary job has its own place, as ever
			p.calls.active = { id = "x", npcId = "Collins", jobId = "LawnMowing" }
			p.render()
			has(p, "CURRENT JOB")
			p.calls.active = nil
			p.render()
			-- the work begun: no more "Carry on later"
			p.tap("CarryOn")
			p.pass(0.3)
			eq(p.toast(), nil, "no trouble")
			local start = world.last("JobUpdate").target
			world.moveTo(me, start.X, start.Y + 3, start.Z)
			p.pass(Properties.LATER_SECONDS + 1)
			p.start()
			has(p, "Stop 2 of 3")
			hasNot(p, "Carry on later")
			world.send(me, "JobCommand", "Quit")
			p.pass(0.3)
			-- given up, after asking
			p.tap("GiveUp")
			has(p, "Give up Willow Crescent?")
			has(p, "It costs nothing, and the stop you finished stays paid.")
			p.tap("Keep it")
			eq(world.data[me].Properties.Open, "WillowCrescent", "kept")
			p.tap("GiveUp")
			p.tap("Give it up")
			p.pass(0.3)
			eq(world.data[me].Properties.Open, "", "given up")
			hasNot(p, "stops left")
			-- a request that doesn't get there says so, and the next one works
			p.broken = true
			world.data[me].Properties.Open = "WillowCrescent"
			p.broken = false
			bench.noTrouble(world)
		end
	)

	test(
		"whole properties: Carry on when somebody's at every stop, and an answer that never comes",
		function()
			local world, me, p = working()
			world.data[me].Properties = { Asked = { First = 1 }, Wait = 9, Open = "MaplewoodYards" }
			p.pass(0.5)
			local JobService = world.service("JobService")
			local other = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(60, 3, 10))
			for _, jobId in Properties.byId.MaplewoodYards.stops do
				eq(
					JobService.reserve(other, JobService.siteFor("Collins", jobId, other)),
					true,
					"somebody's there"
				)
				other = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(60, 3, 10))
			end
			p.pages.hide()
			p.start()
			world.ask(me, "GetProperty")
			world.service("PropertyService").goOn(me)
			p.pass(0.3)
			has(p, "Maplewood's front yards")
			has(p, "2 stops left")
			p.tap("CarryOn")
			eq(
				p.toast(),
				"Somebody's working at every stop that's left. Try again in a few minutes",
				"why not"
			)
			eq(p.open, true, "the phone stays up")
			p.pass(2)
			p.broken = true
			p.tap("CarryOn")
			eq(p.toast(), "That didn't work. Please try again", "no answer")
			p.broken = false
		end
	)

	test("whole properties: a long notice takes the lines it needs on every phone", function()
		local world, me = working()
		for _, shape in layouts() do
			local p = phone(world, me, { layout = shape[2] })
			local inner = shape[2].w - (if shape[2].full then 0 else 24)
			local box, long = p.say("Ringer on")
			eq(long, false, "a short one's a line")
			eq(
				box.AutomaticSize == roblox.Enum.AutomaticSize.X and box.Size.Y.Offset == 32,
				true,
				"as it was"
			)
			for _, words in
				{
					"Somebody's working at every stop that's left. Try again in a few minutes",
					"Nothing needs doing right now. He'll call when something does",
				}
			do
				box, long = p.say(words)
				local label = p.ui.toastText
				eq(long, measure(words, 13, false) > inner - 48, true)
				if long then
					eq(
						math.abs(box.Size.X.Offset - (inner - 20)) < 1,
						true,
						`{shape[1]}: ten px from each side`
					)
					local tall =
						p.measured(words, label.TextSize, label.Font, roblox.Vector2.new(inner - 48, 0)).Y
					eq(
						box.Size.Y.Offset >= tall + 16 and label.TextWrapped,
						true,
						`{shape[1]}: all of its lines`
					)
				end
			end
			eq(p.say("Ringer on").Size.Y.Offset, 32, "a line again")
		end
	end)

	test("whole properties: Mr. Langford's call asks the player over, once it can be shown", function()
		local world = bench.town()
		local me = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(400, 13, -819))
		local p = phone(world, me)
		p.drive("Driver")
		local PropertyService = world.service("PropertyService")
		eq(PropertyService.callIfDue(me) ~= nil, true, "he calls")
		p.catchUp()
		eq(p.call, nil, "not over the road")
		eq(table.find(p.sent, "PropertyAct Heard"), nil, "he hasn't asked yet")
		p.drive(nil)
		eq(p.call ~= nil, true, "out of the seat: he's still ringing")
		eq(table.find(p.sent, "PropertyAct Heard") ~= nil, true, "now he has")
		for _, words in
			{
				"INCOMING CALL",
				"Mr. Langford",
				"Fernway Property Care",
				`“{Properties.VISITS.First}”`,
				"Visit him",
				"Not now",
			}
		do
			has(p, words)
		end
		p.tap("Visit")
		eq(p.call, nil, "answered")
		eq(p.directions.name, "Mr. Langford's office", "the way there")
		eq(p.toast(), "Follow the gold trail to Mr. Langford's office", "said")
		p.pass(1)
		eq(p.open, false, "the phone goes down")
		local heard = 0
		for _, sent in p.sent do
			heard += if sent == "PropertyAct Heard" then 1 else 0
		end
		eq(heard, 1, "told once")
		eq(world.data[me].Properties.Asked.First ~= nil, true, "saved")
		-- a customer's call takes the screen from his
		local you = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(400, 13, -819))
		local q = phone(world, you)
		eq(PropertyService.callIfDue(you) ~= nil, true, "another player's")
		q.catchUp()
		eq(q.call ~= nil, true, "on the screen")
		q.tap("NotNow")
		eq(q.call == nil and q.directions == nil, true, "not now")
	end)

	-- (Found in Studio on a small phone held sideways, 2027-01-01: "Come by the office and I'll show you." was left
	-- out. Roblox drops the last line of a text whose own margins leave it a pixel short.)
	test("whole properties: every line of what Mr. Langford says has its room, on every phone", function()
		for _, shape in layouts() do
			local world = bench.town()
			local me =
				world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(400, 13, -819))
			local p = phone(world, me, { layout = shape[2] })
			eq(world.service("PropertyService").callIfDue(me) ~= nil, true, "he calls")
			p.catchUp()
			local quote = p.call.screen:FindFirstChild("Quote", true)
			eq(quote.Text, `“{Properties.VISITS.First}”`, `{shape[1]}: what he says`)
			eq(
				quote.TextWrapped and quote.AutomaticSize == roblox.Enum.AutomaticSize.Y,
				true,
				`{shape[1]}: as tall as its lines`
			)
			eq(
				quote.Parent:FindFirstChildOfClass("UIPadding") ~= nil,
				true,
				`{shape[1]}: the margins are around it`
			)
			for _, d in p.call.screen:GetDescendants() do
				if d:IsA("TextLabel") and d.AutomaticSize == roblox.Enum.AutomaticSize.Y then
					eq(
						d:FindFirstChildOfClass("UIPadding"),
						nil,
						`{shape[1]}: {d.Name} has no margins of its own`
					)
				end
			end
		end
	end)

	test("whole properties: his desk: the regular work, the offer, carrying on, and nothing to do", function()
		local at = Properties.DESK.stand
		local world = bench.town()
		local levels = world.config("Levels")
		local PropertyService = world.service("PropertyService")
		local function visitor(change: ((data: any) -> ())?): (any, any)
			local data = bench.save(world, levels)
			data.Properties = { Asked = { First = 1 }, Wait = 0, Rang = {} }
			if change then
				change(data)
			end
			local me = world.join(data, roblox.Vector3.new(at[1], at[2] + 3, at[3]))
			local p = phone(world, me)
			p.start()
			PropertyService.openDesk(me)
			p.catchUp()
			return me, p
		end
		local function good(data: any)
			data.SkillXP = table.clone(data.SkillXP or {})
			data.SkillXP.Landscaping = 1e6
		end
		-- the offer
		local me, p = visitor()
		eq(p.gui.Enabled and not p.open, true, "his card, and the phone's down")
		has(p, "Mr. Langford")
		has(p, "FERNWAY PROPERTY CARE")
		has(p, "Willow Crescent")
		has(p, "All nine front yards need mowing.")
		has(p, "All 3 stops")
		has(p, Format.cash(propertyOf("WillowCrescent").pay))
		hasNot(p, "Regular work")
		p.tap("Take it")
		eq(p.gui.Enabled, false, "taken: the card goes")
		p.pass(0.3)
		eq(
			world.data[me].Properties.Open == "WillowCrescent" and p.calls.active ~= nil,
			true,
			"and it starts"
		)
		-- the question first, for somebody good at it
		local you, q = visitor(good)
		has(q, `“{Properties.VISITS.Regular}”`)
		has(q, "Yes: about 2 calls in 10 is for a whole property.")
		has(q, "No: about 1 call in 10 is. You can change it here any time.")
		hasNot(q, "Take it")
		q.tap("Yes")
		eq(world.data[you].Properties.Regular, "Yes", "saved")
		has(q, "Take it")
		has(q, "Regular work")
		has(q, "About 2 calls in 10")
		q.pass(1)
		q.tap("Regular")
		eq(world.data[you].Properties.Regular, "No", "changed there")
		has(q, "About 1 call in 10")
		q.tap("Not now")
		eq(
			q.gui.Enabled == false and q.sent[#q.sent] == "PropertyAct Close",
			true,
			"closed, and the server knows"
		)
		-- one that's waiting
		local them, r = visitor(function(data)
			data.Properties.Open, data.Properties.Done = "MaplewoodYards", { OakLaneYards = true }
		end)
		has(r, "You can carry on with Maplewood's front yards")
		has(r, "✓  Oak Lane")
		has(r, "1 stop left")
		r.tap("CarryOn")
		r.pass(0.3)
		eq(r.gui.Enabled == false and r.calls.active.jobId, "BirchCourtYards", "on the way")
		-- somebody's at every stop of what he offers: he says so on his card, as the phone is put away
		local late, w = visitor(function() end)
		local JobService = world.service("JobService")
		for _, jobId in Properties.byId.WillowCrescent.stops do
			local other = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(60, 3, 10))
			JobService.reserve(other, JobService.siteFor("Langford", jobId, other))
		end
		has(w, "Take it")
		w.tap("Take it")
		w.pass(0.3)
		eq(w.gui.Enabled and #w.toasts == 0, true, "the card stays, and nothing's said on the phone")
		has(w, "Somebody's working at every stop that's left. Try again in a few minutes")
		hasNot(w, "Take it")
		eq(world.data[late].Properties.Open, "", "nothing taken")
		w.tap("OK")
		eq(w.gui.Enabled, false, "and it closes")
		-- a job under way, then nothing to do; and walking off closes it
		PropertyService.openDesk(them)
		r.catchUp()
		has(r, "You have a job under way. Come back when it's done")
		eq(#r.gui:FindFirstChild("Buttons", true):GetChildren(), 2, "only OK (and the row's list)")
		local last, s = visitor(function(data)
			data.Properties.Taken = { WillowCrescent = 1, MaplewoodYards = 1 }
			data.Properties.Rang = { WillowCrescent = 1 }
			data.Properties.Wait = 9
		end)
		has(s, "Nothing needs doing right now. He'll call when something does")
		world.moveTo(last, at[1], at[2] + 3, at[3] - 40)
		s.pass(0.5)
		s.pass(0.5)
		eq(s.gui.Enabled, false, "gone")
		eq(s.sent[#s.sent], "PropertyAct Close", "and the server knows")
	end)

	-- (Gameplay, 2027-01-01: the card said "Mrs. Bennett's bike lane painting: market street")
	test("the finished card: each job's name as it's written, streets and shops included", function()
		local world = bench.town()
		local hud = jobHud({
			screen = { width = 667, height = 317 },
			measure = measure,
			config = function(folder: string, name: string): any
				return world.require(`src/Shared/{folder}/{name}`)
			end,
		})
		local function title(jobId: string, npcId: string): string
			hud.fire("JobReward", {
				jobId = jobId,
				npcId = npcId,
				pay = 120,
				total = 120,
				tip = 0,
				tipShare = 0,
				xp = 40,
				stars = 1,
				quality = 1,
			})
			local words = hud.words()
			local at = table.find(words, "JOB COMPLETE")
			assert(at, jobId)
			hud.pass(12)
			return words[at + 1]
		end
		eq(title("FencePainting", "Brooks"), "Mr. Brooks's Fence Painting")
		-- every customer with each job they call about, the ones that aren't open yet too
		local jobs = world.config("Jobs")
		local count, the, alone = 0, 0, 0
		for npcId, npc in world.config("NPCs") do
			for _, jobId in npc.jobs or {} do
				local name = jobs[jobId].displayName
				if string.sub(name, 1, 4) == "The " then
					the += 1
					name = string.sub(name, 5)
				end
				count += 1
				-- (Gameplay) "Put the Delivery Away" tells what to do, so nobody's name is in front of it
				if jobs[jobId].nameAlone then
					alone += 1
					eq(title(jobId, npcId), name, jobId)
				else
					eq(title(jobId, npcId), `{npc.displayName}'s {name}`, jobId)
				end
			end
		end
		eq(count > 250 and the > 0, true, `{count} of them, {the} with "The" in front`)
		eq(alone > 0, true, "and some whose name stands alone")
		eq(title("ProducePutAway", "Ortiz"), "Put the Delivery Away")
	end)

	test(
		"whole properties: the job card, the slim bar and the reward say which stop it is, on the real server",
		function()
			for _, screen in
				{
					{ width = 667, height = 317 },
					{ width = 375, height = 609 },
					{ width = 750, height = 344 },
				}
			do
				local world = bench.town()
				local me =
					world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(-350, 3, -1080))
				world.data[me].Properties = { Asked = { First = 1 }, Wait = 9, Open = "WillowCrescent" }
				local hud = jobHud({
					screen = screen,
					measure = measure,
					config = function(folder: string, name: string): any
						return world.require(`src/Shared/{folder}/{name}`)
					end,
				})
				local seen = #world.sent
				local function catchUp()
					while seen < #world.sent do
						seen += 1
						local one = world.sent[seen]
						if one.player == nil or one.player == me then
							hud.fire(one.name, table.unpack(one.args, 1, one.args.n))
						end
					end
				end
				local function said(words: string): boolean
					return table.concat(hud.words(), "\n"):find(words, 1, true) ~= nil
				end
				local function has(words: string)
					eq(said(words), true, `"{words}" is in: {table.concat(hud.words(), " | ")}`)
				end
				local function hasNot(words: string)
					eq(said(words), false, `"{words}" isn't in: {table.concat(hud.words(), " | ")}`)
				end
				local quit = nil :: any
				for _, button in hud.playerGui:GetDescendants() do
					if button:IsA("TextButton") and button.Text == "Quit" and T.activated[button] then
						quit = button
					end
				end
				-- an ordinary job first
				local plain = {
					callId = "x",
					jobId = "LawnMowing",
					npcId = "Collins",
					phase = "Travel",
					address = "12 Oak Ln",
					target = roblox.Vector3.new(0, 0, 0),
					step = 1,
					clearedCount = 0,
					needed = 10,
					minimum = 10,
					gear = {},
				}
				hud.fire("JobUpdate", plain)
				has("ACTIVE ASSIGNMENT")
				eq(quit.Text == "Quit" and quit.Size.X.Offset == 78, true, "Quit, as ever")
				T.activated[quit]()
				eq(#hud.sent, 0, "which asks first")
				hud.fire("JobUpdate", nil)
				hud.fire("JobReward", {
					jobId = "LawnMowing",
					npcId = "Collins",
					pay = 120,
					total = 128,
					tip = 8,
					tipShare = 0.1,
					xp = 40,
					stars = 1,
					quality = 1,
				})
				has("JOB COMPLETE")
				hasNot("before tips")
				hud.pass(12)

				local total, jobs = 0, world.config("Jobs")
				for n = 1, 3 do
					if n == 1 then
						eq(world.ask(me, "PropertyAct", "CarryOn").ok, true, "carry on")
					end
					world.advance(0.3)
					catchUp()
					local job = world.service("JobService").getJob(me)
					total += jobs[job.jobId].pay
					-- on the way: which stop, and "Carry on later" in Quit's place, wide enough for its words
					has(`STOP {n} OF 3`)
					hasNot("ACTIVE ASSIGNMENT")
					eq(quit.Text, "Carry on later", "on the way")
					eq(
						measure(quit.Text, quit.TextSize, true) + 16 <= quit.Size.X.Offset,
						true,
						"its words fit"
					)
					if n == 2 then
						-- it's asked for at once: no star, no question
						local before = #hud.sent
						T.activated[quit]()
						eq(
							#hud.sent == before + 1 and hud.sent[#hud.sent] == "JobCommand Later",
							true,
							"no question"
						)
					end
					-- the card folds away; the slim bar says it on the way
					hud.pass(6)
					has(`Stop {n} of 3: Yards`)
					hasNot("Carry on later")
					local start = world.last("JobUpdate").target
					world.moveTo(me, start.X, start.Y + 3, start.Z)
					world.advance(world.config("Properties").LATER_SECONDS + 1)
					catchUp()
					eq(quit.Text == "Quit" and quit.Size.X.Offset == 78, true, "the work has begun: Quit")
					has(`STOP {n} OF 3`)
					bench.mow(world, me)
					catchUp()
					has(if n == 3 then "ALL 3 STOPS DONE" else `{n} OF 3 STOPS DONE`)
					has(jobs[job.jobId].displayName)
					hasNot("Mr. Langford's")
					if n == 3 then
						has("All 3, before tips")
						has(Format.cash(total))
					else
						hasNot("before tips")
					end
					world.advance(world.config("Properties").NEXT_STOP_SECONDS + 0.5)
					hud.pass(4) -- (the reward's gone before the next one's card)
					hasNot("STOPS DONE")
					catchUp()
				end
				bench.noTrouble(world)
			end
		end
	)

	test("whole properties: the calls list shows a property once, and what all of it paid", function()
		local property = propertyOf("WillowCrescent")
		local call = {
			id = "a",
			npcId = "Langford",
			jobId = property.stops[2].jobId,
			status = "Finished",
			time = 100,
			property = property,
		}
		local function job(id: string): string?
			return Jobs[id] and Jobs[id].displayName
		end
		local function who(): string
			return "Mr. Langford"
		end
		local payments = {}
		for i, stop in property.stops do
			table.insert(
				payments,
				1,
				{ amount = stop.pay, reason = `Job: {job(stop.jobId)}`, time = 200 * i }
			)
			table.insert(payments, 1, { amount = 10, reason = "Tip: Mr. Langford", time = 200 * i + 1 })
		end
		eq(
			CallHistory.paid({ call } :: any, payments, job, who).a,
			property.pay + 30,
			"every stop and its tip"
		)
		eq(CallHistory.paid({ call } :: any, { payments[6] }, job, who).a, property.stops[1].pay, "so far")
		-- an ordinary call's as before
		local plain =
			{ id = "b", npcId = "Langford", jobId = property.stops[1].jobId, status = "Finished", time = 100 }
		eq(
			CallHistory.paid({ plain } :: any, payments, job, who).b,
			property.stops[1].pay + 10,
			"one job, one tip"
		)
	end)

	test("whole properties: switched off, nothing of it is on the phone", function()
		local world = bench.town(nil, false)
		local me = world.join(bench.save(world, world.config("Levels")), roblox.Vector3.new(0, 3, 0))
		world.data[me].Properties = { Open = "WillowCrescent" }
		local p = phone(world, me)
		p.start()
		eq(p.gui, nil, "no card")
		eq(p.body:FindFirstChild("Property"), nil, "nothing in the app")
		eq(#p.sent, 0, "and nothing's asked")
	end)

	test("whole properties: his card has room for a finger and stays on the screen's width", function()
		for _, s in SCREENS do
			for _, turned in { false, true } do
				local screen = if turned
					then { width = s[3], height = s[2] }
					else { width = s[2], height = s[3] }
				local size = PropertyView.deskSize(screen)
				eq(size.width <= screen.width - 24 and size.tall >= 44, true, `{s[1]}: {size.width} px wide`)
				eq(size.beside, not turned, `{s[1]}: the property beside his words when it's held sideways`)
			end
		end
	end)
end
