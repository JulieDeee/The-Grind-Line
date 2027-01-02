-- The player's own company on their screen (Department 12, Level 17, off): the call, the desks, the license, the
-- Business app, the job card's line and the Wallet's. The phone is tests/companyphone.luau's, on the stand-in
-- server of tests/companyserver.luau. Run by tests/run.luau, which hands over `test`, `eq` and Builder Sans' widths.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Apps = require("../src/shared/Config/Apps")
local CompanyPages = require("../src/shared/Util/CompanyPages")
local Format = require("../src/shared/Util/Format")
local Levels = require("../src/shared/Config/Levels")
local Pedestrians = require("../src/shared/Config/Pedestrians")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")
local BusinessView = require("../src/client/Phone/BusinessView")
local FaceView = require("../src/client/Phone/FaceView")
local WalletView = require("../src/client/Phone/WalletView")
local companyPhone = require("./companyphone")
local companyServer = require("./companyserver")
local companyTeam = require("./companyteam")
local jobHud = require("./jobhud")

return function(T: { test: any, eq: any, measure: any })
	local test, eq, measure = T.test, T.eq, T.measure

	local LONG_LAWN = "Long Lawn Company"
	local function phone(o: any?, options: any?): (any, any)
		local given = table.clone(o or {})
		given.money = Format.cash
		local s = companyServer(given)
		local p = companyPhone(s, options)
		p.pass()
		return p, s
	end
	-- a step on the server that isn't what's being tested
	local function act(s: any, action: string, request: any?)
		local result = s.act(action, request)
		assert(result.ok, `{action}: {result.message}`)
	end
	local function registered(o: any?, options: any?): (any, any)
		local p, s = phone(o, options)
		act(s, "Register", { kind = "Grounds", ready = "LongLawnCompany", price = 2000 })
		p.catchUp()
		return p, s
	end
	local function signed(o: any?, options: any?): (any, any)
		local p, s = registered(o, options)
		act(s, "Sign", { contract = "FernwayProperties" })
		s.update("Stop")
		p.catchUp()
		return p, s
	end
	local function other(s: any, n: number?)
		for _ = 1, n or 1 do
			s.finish({ npcId = "Dawson", name = "Corner Lawn Mowing", pay = 250, kind = "Grounds" })
		end
	end
	-- a whole visit, from its start (or from where it stands) to its last stop
	local function visit(s: any)
		local id = next(s.company.contracts)
		if not s.job then
			act(s, "Start", { contract = id })
		end
		local at = s.company.contracts[id].visit
		repeat
			s.finish()
			s.follow()
		until not s.job or not s.company.contracts[id] or s.company.contracts[id].visit ~= at
	end
	local function atDesk(s: any, p: any, desk: string, extra: any?)
		local raw = table.clone(extra or {})
		raw.desk = desk
		s.update("Desk", raw)
		p.catchUp()
	end
	local function askedFor(s: any, action: string): number
		local n = 0
		for _, one in s.asked do
			n += if one == action then 1 else 0
		end
		return n
	end

	test("company: with the switch off there's no app, no card and no call, and nothing is asked", function()
		eq((Levels :: any).COMPANIES == true, false, "it's off in the game")
		eq(#Apps.LIST, 11, "eleven apps")
		for _, app in Apps.LIST do
			eq(app.id ~= "Business", true, "not on the phone")
		end
		local p, s = phone(nil, { off = true })
		eq(p.pages.on(), false, "off")
		eq(p.desk == nil and p.paper == nil, true, "no cards made")
		s.update("Call", { npcId = "Langford", line = "Time you had your own company!" })
		s.update("Desk", { desk = "Registration" })
		p.catchUp()
		eq(p.call, nil, "no call")
		eq(#s.asked, 0, "nothing asked")
	end)

	test("company: switched on, Business is the twelfth app, and it isn't there before Level 17", function()
		local on = luau.load(fs.readFile("src/shared/Config/Apps.luau"), {
			debugName = "Apps",
			environment = {
				script = { Parent = { Levels = setmetatable({ COMPANIES = true }, { __index = Levels }) } },
				require = function(module)
					return module
				end,
			},
		})()
		eq(#on.LIST, 12, "twelve")
		local app = on.LIST[12]
		eq(`{app.id} {app.name} {app.unlockLevel}`, "Business Business 17", "the last one")
		eq(app.notBefore, true, "not shown locked")
		for _, one in on.LIST do
			eq(one.notBefore == true, one.id == "Business", `{one.id} shows before its level as it did`)
		end
		for i, one in Apps.LIST do
			eq(on.LIST[i].id, one.id, "the others are where they were")
		end
		-- and the icon packs show its picture in the shop from then on
		local packs = luau.load(fs.readFile("src/shared/Config/IconPacks.luau"), {
			debugName = "IconPacks",
			environment = {
				script = {
					Parent = {
						Levels = setmetatable({ COMPANIES = true }, { __index = Levels }),
						Parent = { Util = { Format = require("../src/shared/Util/Format") } },
					},
				},
				require = function(module)
					return module
				end,
			},
		})()
		eq(#packs.APPS, 12, "twelve in a pack")
		eq(packs.APPS[12], "Business")
		for _, p in packs.LIST do
			eq(p.icons.Business ~= nil, p.id ~= "Standard", `{p.id}'s Business picture`)
		end
		eq(packs.icon("Standard", "Business"), nil, "Standard: the app's emoji until its picture is up")
		local source = fs.readFile("src/client/Controllers/PhoneController.luau")
		eq(
			source:find("if app.notBefore and not Apps.isUnlocked(app, lv) then", 1, true) ~= nil,
			true,
			"the home screen leaves it out"
		)
	end)

	test("company: Mr. Langford's call, Not now, and one short notice", function()
		local p, s = phone()
		p.role = "Driver"
		local LINE = "Time you had your own company! Register at the Enterprise Center."
		s.update("Call", { npcId = "Langford", line = LINE })
		p.catchUp()
		eq(p.call, nil, "not at the wheel")
		eq(s.invite, "", "so he hasn't been heard")
		p.drive(nil)
		eq(p.says("Mr. Langford") and p.says(LINE), true, "it's on the screen when they're out")
		eq(p.says("At the Enterprise Center") and p.says("New calls wait while you're on your way"), true)
		eq(s.invite, "Heard", "and the server knows")
		eq(askedFor(s, "Answer"), 1, "once")
		p.tap("NotNow")
		eq(p.call, nil, "gone")
		eq(s.invite, "NotNow", "told")
		eq(p.notice(), "It's in the Business app whenever you like")
		eq(p.dot, true, "the app has its red dot")
		p.start()
		eq(p.dot, false, "until it's opened")
		eq(p.says("Start your company"), true)
	end)

	test("company: Show me the way leads to the desk, and a customer's call comes first", function()
		local p, s = phone()
		s.update("Call", { npcId = "Langford", line = "Time you had your own company!" })
		p.catchUp()
		p.ring({ id = 1 })
		eq(p.call, nil, "the customer has the phone")
		p.ring(nil)
		s.update("Call", { npcId = "Langford", line = "Time you had your own company!" })
		p.catchUp()
		eq(askedFor(s, "Answer"), 2, "a new call is heard again")
		p.tap("Visit")
		eq(s.invite, "Show")
		eq(p.directions.name, "the Enterprise Center")
		eq(`{p.directions.at.X} {p.directions.at.Z} {p.directions.radius}`, "100 20 8", "the server's place")
		eq(p.toast(), "Follow the gold trail to the Enterprise Center")
		-- the same from the app
		p.directions = nil
		p.start()
		p.tap("Show me the way")
		eq(p.directions.name, "the Enterprise Center")
		p.pass()
		eq(p.open, false, "and the phone goes down")
	end)

	test("company: registering with a ready name, from the kind to the license", function()
		local p, s = phone()
		atDesk(s, p, "Registration")
		eq(p.says("What will your company do?"), true)
		eq(p.says("4 more cleaning jobs first"), true, "too few of a kind says how many")
		eq(p.can("4 more cleaning jobs first"), false, "and can't be picked")
		eq(p.says("Car Care  ·  Level 18"), true, "what comes later is one small line")
		p.tap("Grounds Care")
		eq(p.says("Name your company"), true)
		eq(p.says("Type or pick a name"), true)
		eq(p.can("Type or pick a name"), false, "nothing to use yet")
		eq(p.says("YOUR COMPANY"), true, "the sign waits")
		eq(p.says("Blue Bucket Cleaning"), false, "only this kind's names")
		p.tap("Green Gate Grounds")
		p.tap(LONG_LAWN)
		eq(p.box().Text, LONG_LAWN, "in the box")
		eq(p.says("17 of 20"), true)
		p.tap("Use this name")
		eq(p.says("Grounds Care. No rent and no bills."), true)
		eq(
			p.says("$2,000") and p.says("$24,300") and p.says("$22,300"),
			true,
			"what it costs and what's left"
		)
		p.tap("Register for $2,000")
		eq(s.company, nil, "it asks first")
		eq(p.says("Are you sure?"), true)
		p.tap("Not yet")
		eq(p.says("Are you sure?"), false)
		p.tap("Register for $2,000")
		p.tap("Yes, register")
		eq(s.company.name, LONG_LAWN)
		eq(s.cash, 22300)
		eq(p.desk.Enabled, false, "the desk's card is done")
		eq(p.paper.Enabled, true, "the license")
		for _, words in
			{ "Business License", "Westbridge", LONG_LAWN, "Grounds Care", "RiverOak22", "Registered" }
		do
			eq(p.says(words, p.paper), true, words)
		end
		p.ring({ id = 1 })
		eq(p.paper.Enabled, false, "a customer's call needs the screen")
		p.ring(nil)
		eq(p.paper.Enabled, true, "it's back after that")
		p.tap("See my first contract")
		eq(p.paper.Enabled, false)
		eq(p.says("Fernway's properties") and p.says("3 visits, 8 stops  ·  $2,035"), true)
		eq(p.can("Sign"), true)
	end)

	test(
		"company: a license whose company is told only afterwards still shows, and Later puts it away",
		function()
			local p, s = phone()
			p.bare = true -- (the answer brings no view: CompanyUpdate does)
			atDesk(s, p, "Registration")
			p.tap("Grounds Care")
			p.tap(LONG_LAWN)
			p.tap("Use this name")
			p.tap("Register for $2,000")
			p.tap("Yes, register")
			eq(p.paper.Enabled, true)
			p.tap("Later")
			eq(p.paper.Enabled, false)
			eq(p.open, false, "back to the game")
		end
	)

	test(
		"company: a typed name is checked once, when they've finished, and only a yes goes on the sign",
		function()
			local p, s = phone()
			atDesk(s, p, "Registration")
			p.tap("Grounds Care")
			p.focus()
			local box = p.box()
			for _, typed in { "J", "Ju", "Juniper & S" } do
				p.letters(typed)
			end
			eq(p.box(), box, "nothing is drawn again under their fingers")
			eq(askedFor(s, "CheckName"), 0, "and nothing's asked while they type")
			eq(p.says("11 of 20"), true, "the count follows")
			s.update("Stop") -- (money came in, say)
			p.catchUp()
			eq(p.box(), box, "not even then")
			p.letters("Juniper & Son")
			eq(p.says("YOUR COMPANY"), true, "the sign waits")
			p.slow = true
			p.done()
			eq(p.says("Checking the name…"), true)
			eq(p.box().TextEditable, false, "no typing meanwhile")
			p.answer()
			eq(askedFor(s, "CheckName"), 1, "asked once")
			eq(p.can("Use this name"), true)
			eq(p.says("JUNIPER & SON"), true, "and it's on the sign")
			-- a tap in the box and out again asks nothing
			p.type("Juniper & Son")
			eq(askedFor(s, "CheckName"), 1)
			-- twenty letters is all there's room for
			p.focus()
			p.letters("Juniper & Son and Daughters")
			eq(p.box().Text, "Juniper & Son and Da")
			eq(p.says("20 of 20"), true)
			p.done()
			eq(s.allowed["Juniper & Son and Da"], true)
			-- the spaces at its ends don't count
			p.type("  Tall Pines ")
			eq(p.box().Text, "Tall Pines")
			p.tap("Use this name")
			p.tap("Register for $2,000")
			p.tap("Yes, register")
			eq(s.company.name, "Tall Pines")
		end
	)

	test("company: names that can't be used say why, and a ready one always can", function()
		local p, s = phone()
		atDesk(s, p, "Registration")
		p.tap("Grounds Care")
		for typed, why in
			{
				["Jo"] = "A little longer, please: 3 letters at least",
				["Lawns #1"] = "Letters, numbers, spaces and & ' - . only",
				["Rude Lawns"] = "That name can't be used. Try another",
			}
		do
			p.type(typed)
			eq(p.says(why), true, why)
			eq(p.says("Pick another name"), true)
			eq(p.can("Pick another name"), false, "nothing to use")
			eq(p.box().Text, typed, "what they typed is still there")
			eq(p.says(string.upper(typed)), false, "and never on the sign")
		end
		s.filter = "off"
		p.type("Juniper & Son")
		eq(p.says("Names can't be checked right now. Pick a ready one, and change it later for free"), true)
		p.tap("Tall Oak Grounds")
		eq(p.can("Use this name"), true, "a ready one needs no check")
		p.type("")
		eq(p.says("Type or pick a name"), true)
		-- the connection is gone: it says so
		p.broken = true
		p.type("Juniper & Son")
		eq(p.says("That didn't work. Please try again"), true)
		-- (and the same name can be: nobody has said no to it)
		p.broken, s.filter = false, "on"
		p.tap("Use this name")
		eq(p.says("JUNIPER & SON"), true, "on the sign")
		eq(p.says("That didn't work. Please try again"), false)
	end)

	-- (Gameplay, 2026-12-31: Roblox checks one typed name a minute)
	test("company: a second name too soon says when, and the same one is tried again", function()
		local p, s = phone()
		atDesk(s, p, "Registration")
		p.tap("Grounds Care")
		s.nameSeconds = 60
		p.type("Rude Lawns")
		eq(p.can("Pick another name"), false)
		s.wait(20)
		p.type("Juniper & Son")
		eq(p.says("You can check another name in 40 seconds, or pick a ready one"), true)
		eq(p.says("JUNIPER & SON"), false, "not on the sign yet")
		eq(p.says("Pick another name"), false, "nothing's wrong with this one")
		p.tap("Use this name")
		eq(p.says("You can check another name in"), true, "still too soon: it says so again")
		eq(p.box().Text, "Juniper & Son")
		s.wait(41)
		p.tap("Use this name")
		eq(p.says("JUNIPER & SON"), true, "on the sign")
		eq(p.says("You can check another name in"), false)
		-- a ready one never waits
		p.type("Two Rivers")
		p.tap("Tall Oak Grounds")
		eq(p.says("You can check another name in"), false)
		p.tap("Use this name")
		eq(p.says("Register for $2,000"), true)
	end)

	test("company: what's typed is kept when the card closes, and a ready name goes with its kind", function()
		local p, s = phone({ jobs = { Grounds = 10, Cleaning = 10, Property = 10 } })
		atDesk(s, p, "Registration")
		p.tap("Grounds Care")
		p.type("Juniper & Son")
		p.tap("Close")
		eq(p.desk.Enabled, false)
		atDesk(s, p, "Registration")
		p.tap("Cleaning")
		eq(p.box().Text, "Juniper & Son", "still theirs, for any kind")
		p.tap("Clear Pane Cleaning")
		p.tap("Back")
		p.tap("Property Care")
		eq(p.box().Text, "", "a cleaning company's ready name isn't")
		eq(p.says("Steady Hand Care"), true)
	end)

	test("company: registering says no in the server's words, and nothing is paid", function()
		local p, s = phone({ cash = 1600 })
		atDesk(s, p, "Registration")
		p.tap("Grounds Care")
		p.tap(LONG_LAWN)
		p.tap("Use this name")
		eq(p.says("You need $400 more") and p.says("Still to go"), true, "too little says how much")
		eq(p.can("You need $400 more"), false)
		s.cash = 5000
		s.update("Books")
		p.catchUp()
		eq(p.can("Register for $2,000"), true, "money that came in counts at once")
		p.tap("Register for $2,000")
		s.here = "street"
		p.tap("Yes, register")
		eq(p.says("Come to the registration desk at the Enterprise Center"), true)
		eq(p.can("Register for $2,000"), true, "and they can try again")
		s.here, s.price.register = "desk", 2500
		p.tap("Register for $2,000")
		p.tap("Yes, register")
		eq(p.says("The price has changed. Please have another look"), true)
		eq(p.can("Register for $2,500"), true, "with the new price on the button")
		eq(s.cash, 5000, "nothing paid")
	end)

	test("company: one request at a time, whatever is tapped", function()
		local p, s = phone()
		atDesk(s, p, "Registration")
		p.tap("Grounds Care")
		p.tap(LONG_LAWN)
		p.tap("Use this name")
		p.tap("Register for $2,000")
		p.slow = true
		p.tap("Yes, register")
		eq(p.says("One moment…"), true)
		eq(p.can("One moment…"), false, "nothing to tap twice")
		p.answer()
		eq(askedFor(s, "Register"), 1)
		eq(s.cash, 22300, "paid once")
	end)

	test(
		"company: a card closes when they walk off or a customer rings, and says so before Level 17",
		function()
			local p, s = phone()
			atDesk(s, p, "Registration", { at = { 0, 5, 0 }, near = 12 })
			p.position = roblox.Vector3.new(0, 5, 11)
			p.pass()
			eq(p.desk.Enabled, true, "still there")
			p.position = roblox.Vector3.new(0, 5, 13)
			p.pass()
			eq(p.desk.Enabled, false, "walked off")
			atDesk(s, p, "Registration")
			p.ring({ id = 1 })
			eq(p.desk.Enabled, false, "a customer's call")
			p.ring(nil)
			atDesk(s, p, "Registration", { says = "Opens at Level 17" })
			eq(p.says("Opens at Level 17"), true)
			p.tap("OK")
			eq(p.desk.Enabled, false)
		end
	)

	test("company: the card moves up when the phone's letters would cover the name", function()
		local p, s = phone()
		atDesk(s, p, "Registration")
		p.tap("Grounds Care")
		p.box().AbsolutePosition = roblox.Vector2.new(100, 120)
		p.box().AbsoluteSize = roblox.Vector2.new(200, 44)
		p.focus()
		p.keyboard(150 + 36) -- (counted from the glass's top)
		eq(p.desk.Card.Position.Y.Offset, 150 - (120 + 44 + 12), "so the box stands over them")
		p.keyboard(nil)
		eq(p.desk.Card.Position.Y.Offset, 0, "and back")
	end)

	test("company: the first contract, its visits one after another, and three jobs between", function()
		local p, s = registered()
		p.start()
		eq(p.says(string.upper(LONG_LAWN)) and p.says("No contract yet"), true)
		eq(p.says("Everybody you work for gets a card here."), true)
		p.tap("See what's offered")
		p.tap("Fernway's properties")
		for _, words in
			{
				"You're paid at every stop, and tips are extra.",
				"After each visit, finish three other jobs before the next.",
				"No deadline. You can end it any time, for free.",
				"$845",
				"$785",
				"$405",
			}
		do
			eq(p.says(words), true, words)
		end
		p.tap("Sign")
		eq(p.toast(), "Signed! Your first visit is ready.")
		eq(p.says("Visit 1 of 3  ·  Willow Crescent"), true)
		eq(p.can("Leave the rest of this visit"), false, "it hasn't begun")
		p.tap("Start the visit")
		eq(p.open, false, "the way there is in view")
		p.start()
		eq(p.says("Stop 1 of 3  ·  Yards 1 to 3"), true, "the stop under way")
		p.tap("Carry on later")
		eq(s.job, nil)
		eq(p.says("Your visit is waiting") and p.can("Carry on"), true, "it waits where it was")
		p.tap("Carry on")
		s.job.stop.free = false -- (they're at work)
		s.tell(
			"JobUpdate",
			{ jobId = s.job.jobId, npcId = "Langford", stop = s.job.stop, company = LONG_LAWN }
		)
		p.catchUp()
		p.start()
		eq(p.can("Carry on later"), false, "not in the middle of the work")
		p.tap("Contracts")
		eq(p.can("Leave the rest of this visit") or p.can("End the contract"), false, "nor these")
		p.tap("Company")
		local renders = p.renders
		s.tell(
			"JobUpdate",
			{ jobId = s.job.jobId, npcId = "Langford", stop = s.job.stop, company = LONG_LAWN }
		)
		p.catchUp()
		eq(p.renders, renders, "a bit of the work draws nothing again")
		s.finish()
		p.catchUp()
		eq(p.says("The next stop comes up in a moment."), true)
		s.follow()
		p.catchUp()
		eq(p.says("Stop 2 of 3  ·  Yards 4 to 6"), true)
		visit(s)
		p.catchUp()
		eq(p.says("Get a place of your own"), true, "between visits, without a unit")
		p.tap("Contracts")
		eq(p.says("Visit 2 of 3  ·  Linden Court Apartments"), true)
		eq(p.says("Ready after 3 more jobs"), true)
		eq(p.can("Start the visit"), false)
		other(s, 2)
		p.catchUp()
		eq(p.says("Ready after 1 more job"), true, "one job, not one jobs")
		other(s)
		p.catchUp()
		eq(p.can("Start the visit"), true)
		p.tap("Company")
		eq(p.says("Visit 2 is ready") and p.says("Linden Court Apartments"), true)
	end)

	test(
		"company: a visit's stop is at the top of the Grind Line app, and put aside from there too",
		function()
			local p, s = signed()
			act(s, "Start", { contract = "FernwayProperties" })
			p.catchUp()
			local top = roblox.Instance.new("Frame")
			p.pages.stopCard(top, 1, "Langford")
			for _, words in { "Willow Crescent", "Stop 1 of 3  ·  Yards 1 to 3", "$315", "$250", "$280" } do
				eq(p.says(words, top), true, words)
			end
			local later = top:FindFirstChild("Later", true)
			p.taps[later]()
			p.catchUp()
			eq(s.job, nil, "put aside")
			top = roblox.Instance.new("Frame")
			p.pages.stopCard(top, 1, "Langford")
			eq(#top:GetChildren(), 0, "and then there's no card")
			-- PropertyApp gives it the place when the job is the company's
			local source = fs.readFile("src/client/Controllers/PropertyApp.luau")
			eq(source:find("BusinessApp.stopCard(body, order + 1, active.npcId)", 1, true) ~= nil, true)
			eq(source:find("ofCompany = stop ~= nil and info.company ~= nil", 1, true) ~= nil, true)
		end
	)

	test("company: while they're on another job the visit waits for it", function()
		local p, s = signed()
		p.start()
		eq(p.can("Start the visit"), true)
		p.onJob({ npcId = "Dawson", jobId = "LawnMowing" })
		eq(p.says("Finish this job first"), true, "with the page open")
		eq(p.can("Start the visit"), false)
		p.onJob(nil)
		s.taken = true
		p.tap("Start the visit")
		eq(
			p.toast(),
			"Somebody's working at every stop that's left. Try again in a few minutes",
			"the server's no"
		)
		eq(p.open, true, "the phone stays")
	end)

	test("company: leaving the rest and ending it both ask first", function()
		local p, s = signed()
		act(s, "Start", { contract = "FernwayProperties" })
		s.finish()
		act(s, "Later")
		s.update("Stop")
		p.catchUp()
		p.start()
		p.tap("Contracts")
		p.tap("Leave the rest of this visit")
		eq(p.says("Leave the rest?"), true)
		p.tap("Go back")
		eq(p.says("Leave the rest?"), false)
		eq(askedFor(s, "Skip"), 0)
		p.tap("Leave the rest of this visit")
		eq(p.back(), true, "the phone's back button is a no too")
		eq(askedFor(s, "Skip"), 0)
		p.tap("Leave the rest of this visit")
		p.tap("Leave it")
		eq(p.says("Visit 2 of 3") and p.says("Ready after 3 more jobs"), true)
		p.tap("End the contract")
		eq(p.says("End the contract with Mr. Langford?"), true)
		p.tap("End it")
		eq(next(s.company.contracts), nil)
		eq(p.says("No contract right now. Your calls carry on as always."), true)
		eq(
			p.says("Fernway's properties") and p.says("The new park"),
			true,
			"two to choose from after the first"
		)
	end)

	test("company: a contract finished says so once, also when the phone was away", function()
		local p, s = signed()
		for _ = 1, 3 do
			visit(s)
			other(s, 3)
		end
		p.catchUp()
		eq(p.dot, true, "a red dot")
		p.start()
		eq(p.dot, false)
		eq(p.says("Contract finished!") and p.says("$2,035, and Mr. Langford is happy."), true)
		p.tap("See what's next")
		eq(p.says("Contract finished!"), false)
		eq(p.says("Finished once"), true)
		eq(p.says("The new park") and p.says("The city's parks"), true, "and two that are new")
		p.start()
		eq(p.says("Contract finished!"), false, "once")
	end)

	test("company: with two contracts, one visit at a time, on the phone and at the desk", function()
		local p, s = signed({ level = 19 })
		for _ = 1, 3 do
			visit(s)
			other(s, 3)
		end
		p.catchUp()
		p.start()
		p.tap("See what's next")
		-- the second customer is signed while the first one's visit is under way
		p.tap("The new park")
		p.tap("Sign")
		eq(p.toast(), "Signed! Your first visit is ready.")
		local first = next(s.company.contracts)
		act(s, "Start", { contract = first })
		s.update("State")
		p.catchUp()
		p.tap("The city's parks")
		p.tap("Sign")
		eq(p.toast(), "Signed!", "its visit can't begin yet")
		local both, second = {}, nil
		for id in s.company.contracts do
			table.insert(both, id)
			second = if id == first then second else id
		end
		eq(#both, 2)
		local refused = s.act("Start", { contract = second })
		eq(refused.message, "Finish this visit first", "the server's own words")
		-- put aside, it still comes first
		act(s, "Later")
		s.update("State")
		p.catchUp()
		eq(p.says("Finish this visit first"), true, "on the other's card")
		eq(p.can("Carry on") and not p.can("Start the visit"), true, "one button, for the one under way")
		p.tap("Company")
		eq(p.says("Your visit is waiting") and p.can("Carry on"), true)
		atDesk(s, p, "Contracts")
		eq(p.says("Your visit is waiting") and p.can("Carry on"), true, "the desk has the one under way")
		p.tap("Later")
		-- on another customer's job the other card says the same: that job's end wouldn't be enough
		p.start()
		p.tap("Contracts")
		p.onJob({ npcId = "Dawson", jobId = "LawnMowing" })
		eq(p.says("Finish this job first") and p.says("Finish this visit first"), true)
		p.onJob(nil)
		-- its last stop done: both wait for three jobs, and then either can begin
		act(s, "Start", { contract = first })
		repeat
			s.finish()
			s.follow()
		until not s.job
		p.catchUp()
		eq(p.says("Finish this visit first") or p.can("Start the visit"), false)
		eq(p.says("Ready after 3 more jobs"), true)
		other(s, 3)
		p.catchUp()
		eq(p.can("Start the visit") and not p.says("Finish this visit first"), true)
	end)

	test("company: one signed at the desk during another's visit can't be started there", function()
		local p, s = signed({ level = 19 })
		for _ = 1, 3 do
			visit(s)
			other(s, 3)
		end
		atDesk(s, p, "Contracts")
		p.tap("The city's parks")
		-- (with that card still up, the other one is signed and begun)
		for _, offer in s.view().company.offers do
			if offer.name == "The new park" then
				act(s, "Sign", { contract = offer.id })
				act(s, "Start", { contract = offer.id })
			end
		end
		s.update("State")
		p.catchUp()
		p.tap("Sign")
		eq(p.says("Signed!") and not p.says("is ready"), true)
		eq(p.can("Start the visit"), false, "the server would say no")
		p.tap("OK")
		eq(p.desk.Enabled, false)
	end)

	test("company: whichever contract is under way, the desk and the other's card go by it", function()
		local function contract(id: string, begun: boolean): any
			return {
				id = id,
				name = id,
				npcId = "Langford",
				visit = 1,
				of = 3,
				begun = begun,
				stops = {},
				pay = 1,
			}
		end
		local t = {
			cash = tostring,
			face = function()
				return { name = "Mr. Langford" }
			end,
		}
		for begun = 0, 2 do
			local company = { wait = 0, contracts = { contract("A", begun == 1), contract("B", begun == 2) } }
			local under = CompanyPages.underWay(company :: any)
			eq(if under then under.id else "", ({ "", "A", "B" })[begun + 1])
			for i, c in company.contracts do
				local says = CompanyPages.atDesk(company :: any, c :: any, t :: any, {}, {} :: any)
				local buttons = {}
				for _, b in says.buttons do
					table.insert(buttons, b.text)
				end
				eq(
					`{says.says}: {table.concat(buttons, ", ")}`,
					if begun == 0
						then "Visit 1 is ready: Later, Start the visit"
						elseif i == begun then "Your visit is waiting: Later, Carry on"
						else "Finish this visit first: OK",
					`{c.id}, with {begun} under way`
				)
			end
		end
	end)

	test("company: the contracts desk signs, starts, and lets them choose between two", function()
		local p, s = phone()
		atDesk(s, p, "Contracts")
		eq(p.says("Register your company first, at the registration desk"), true)
		p.tap("Show me the way")
		eq(p.directions.name, "the Enterprise Center")
		p, s = registered()
		atDesk(s, p, "Contracts")
		eq(p.says("Mr. Langford") and p.says("Look after all three for me"), true)
		p.tap("Sign")
		eq(p.says("Signed! Your first visit is ready."), true)
		p.tap("Start the visit")
		eq(p.desk.Enabled, false)
		eq(s.job.jobId, "WillowYardsOneToThree")
		atDesk(s, p, "Contracts")
		eq(p.can("Start the visit") or p.can("Carry on"), false, "not twice")
		p.tap("OK")
		visit(s)
		p.catchUp()
		atDesk(s, p, "Contracts")
		eq(p.says("Visit 2 after 3 more jobs"), true)
		p.tap("OK")
		act(s, "End", { contract = "FernwayProperties" })
		atDesk(s, p, "Contracts")
		eq(p.says("Two to choose from"), true)
		p.tap("The new park")
		eq(p.says("Mr. Langford") and p.says("Every visit"), true, "the same every time")
		p.tap("Sign")
		eq(p.says("Signed! Ready after 3 more jobs."), true, "the wait is still theirs")
		p.tap("OK")
		eq(p.desk.Enabled, false)
	end)

	test("company: a place of its own, at its door", function()
		local UNIT = { id = "Unit3", name = "Unit 3", street = "Commerce Way" }
		local p, s = phone()
		atDesk(s, p, "Unit", { unit = UNIT })
		eq(p.says("COMMERCE WAY") and p.says("Register your company first, at the Enterprise Center"), true)
		p, s = registered()
		s.here = "Unit3"
		atDesk(s, p, "Unit", { unit = UNIT })
		eq(p.says("Unit 3") and p.says("$3,000") and p.says("$19,300"), true)
		eq(p.says("Your own place, with your name on the sign. Only you and your guests go in."), true)
		p.tap("Get this unit for $3,000")
		p.tap("Yes, it's mine")
		eq(s.cash, 19300)
		eq(p.notice(), `Welcome to {LONG_LAWN}`)
		eq(p.desk.Enabled, false)
		atDesk(s, p, "Unit", { unit = UNIT })
		eq(p.says("You already have a unit"), true)
		p.tap("OK")
		p.start()
		eq(p.says("Unit 3, Commerce Way"), true)
		p.tap("Unit 3, Commerce Way")
		eq(p.directions.name, "Unit 3")
	end)

	-- (Gameplay, 2026-12-31: the units are built later than the rest)
	test("company: while no unit is built, nothing sends them to one", function()
		local p, s = registered({ units = false })
		p.start()
		eq(s.view().places.unit, nil, "the server knows of none")
		eq(p.says("See what's offered"), true, "no contract yet: that's the next step")
		act(s, "Sign", { contract = "FernwayProperties" })
		s.update("Stop")
		p.catchUp()
		visit(s)
		p.catchUp()
		eq(s.company.contracts.FernwayProperties.visit, 2, "between two visits")
		eq(p.says("Get a place of your own"), false)
		eq(p.says("Visit 2 of 3"), true, "the next visit is the next step")
		-- the same with units: that comes first
		p, s = signed()
		p.start()
		visit(s)
		p.catchUp()
		eq(p.says("Get a place of your own"), true)
		-- theirs, in a town where its door can't be found: its name, and no way there
		s.here = "Unit3"
		act(s, "Unit", { unit = "Unit3", price = 3000 })
		s.update("State")
		p.catchUp()
		eq(p.can("Unit 3, Commerce Way") and p.says("Show me the way"), true)
		local view = s.view()
		view.places.unit = nil
		s.tell("CompanyUpdate", "State", view)
		p.catchUp()
		eq(p.says("Unit 3, Commerce Way"), true)
		eq(p.says("Show me the way"), false)
		p.directions = nil
		p.tap("Unit 3, Commerce Way")
		eq(p.directions, nil, "a tap does nothing")
	end)

	test("company: changing the name, on the phone, for free", function()
		local p, s = registered()
		p.start()
		p.tap("Change the name")
		eq(p.box().Text, LONG_LAWN)
		p.tap("Use this name")
		eq(askedFor(s, "Rename"), 0, "its own name asks nothing")
		p.tap("Change the name")
		p.type("Juniper & Son")
		p.tap("Use this name")
		eq(s.company.name, "Juniper & Son")
		eq(p.says("JUNIPER & SON") and p.box() == nil, true, "back at the company")
		p.tap("Change the name")
		p.tap("Tall Oak Grounds")
		p.tap("Back")
		eq(s.company.name, "Juniper & Son", "Back changes nothing")
	end)

	test("company: money that comes in while they type a new name keeps the letters", function()
		local p, s = registered()
		p.start()
		p.tap("Change the name")
		p.focus()
		p.letters("Juni")
		local renders = p.renders
		other(s)
		p.catchUp()
		eq(p.renders, renders, "the page isn't drawn again")
		p.pages.draw(p.body) -- (the phone draws it again for its own reasons)
		eq(p.box().Text, "Juni", "the letters are in the new box")
		p.letters("Juniper")
		p.done()
		eq(s.allowed.Juniper, true, "and they go on in it")
	end)

	test("company: changing the kind, at the registration desk, between contracts", function()
		local p, s = signed({ jobs = { Grounds = 12, Cleaning = 3, Property = 11 } })
		atDesk(s, p, "Registration")
		eq(p.says("Change the kind") and p.says("Your kind now"), true)
		eq(p.says("Between contracts") and not p.can("Between contracts"), true, "not with one open")
		eq(p.says("Car Care  ·  Level 18"), true)
		act(s, "End", { contract = "FernwayProperties" })
		s.update("Stop")
		p.catchUp()
		eq(p.says("7 more cleaning jobs first"), true)
		p.tap("Property Care")
		eq(s.company.kind, "Property")
		eq(p.notice(), "Your company's kind is Property Care now")
		eq(s.company.name, LONG_LAWN, "its name stays")
		eq(p.desk.Enabled, false)
	end)

	test("company: the books, and the customers on the wall", function()
		local p, s = signed()
		p.start()
		p.tap("Books")
		eq(p.says("Your first job will show here."), true)
		eq(p.says("Came in") and p.says("$0"), true)
		visit(s)
		other(s)
		p.catchUp()
		eq(p.says("$1,095"), true, "845 and 250")
		eq(p.says("Wages") or p.says("Kept"), false, "nobody has earned any")
		eq(p.says("Willow Crescent: Yards 7 to 9") and p.says("+$280"), true)
		eq(p.says("Mr. Dawson  ·  Dec 31"), true)
		p.tap("All time")
		eq(p.says("$1,095"), true)
		-- an employee's 25% of the $280 job (Julie, 2027-01-01)
		s.company.books.wages, s.company.books.kept = 70, 1025
		s.update("Books")
		p.catchUp()
		eq(p.says("Wages") and p.says("$70") and p.says("Kept") and p.says("$1,025"), true)
		p.tap("Company")
		eq(p.says("4 jobs  ·  $1,025 kept"), true)
		eq(p.says("2 customers so far"), true)
		p.tap("2 customers so far")
		eq(p.header, "Customers")
		eq(p.says("Mr. Langford") and p.says("3 jobs") and p.says("1 job"), true)
		eq(p.back(), true)
		eq(p.header, "Business")
	end)

	test("company: one this server doesn't know is safe, and says nothing else", function()
		local p, s = registered()
		s.company.unknown = true
		p.start()
		eq(p.says("Your company is safe") and p.says("Try again later"), true)
		eq(p.says(string.upper(LONG_LAWN)), false)
		atDesk(s, p, "Registration")
		eq(p.says("Your company is safe"), true)
		eq(p.can("Choose"), false)
	end)

	test("company: every page stands on every phone, with buttons a finger can hit", function()
		local shapes = {
			{ "computer", PhoneLayout.choose(false, 1280, 720, false), { width = 1280, height = 662 } },
			{ "sideways", PhoneLayout.choose(true, 667, 317, false), { width = 667, height = 317 } },
			{ "bigger", PhoneLayout.choose(true, 667, 317, true), { width = 667, height = 317 } },
			{ "smallest, bigger", PhoneLayout.choose(true, 568, 262, true), { width = 568, height = 262 } },
			{ "upright", PhoneLayout.choose(true, 375, 609, false), { width = 375, height = 609 } },
			{ "narrow", PhoneLayout.choose(true, 320, 510, false), { width = 320, height = 510 } },
		}
		for _, shape in shapes do
			local options = {
				layout = shape[2],
				rail = if shape[2].kind == "Expanded" then 104 else 0,
				screen = shape[3],
				medal = true,
			}
			local seen = 0
			local function check(p: any, where: string)
				for _, at in p.onScreen() do
					for _, d in at:GetDescendants() do
						if
							d:IsA("TextButton")
							and p.taps[d]
							and d.Size.Y.Scale == 0
							and d.Size.Y.Offset > 0
						then
							seen += 1
							eq(
								d.Size.Y.Offset >= 34,
								true,
								`{shape[1]}, {where}: {d.Name} is {d.Size.Y.Offset}`
							)
						elseif d:IsA("TextLabel") and d.Text ~= "" and d.Text:find("%a") then
							eq(d.TextSize >= 12, true, `{shape[1]}, {where}: "{d.Text}" is {d.TextSize}`)
						end
					end
				end
			end
			local p, s = phone(nil, options)
			s.update("Call", { npcId = "Langford", line = "Time you had your own company!" })
			p.catchUp()
			check(p, "the call")
			p.tap("NotNow")
			p.start()
			check(p, "start")
			atDesk(s, p, "Registration")
			check(p, "kinds")
			p.tap("Grounds Care")
			check(p, "name")
			p.tap(LONG_LAWN)
			p.tap("Use this name")
			check(p, "pay")
			p.tap("Register for $2,000")
			check(p, "sure")
			p.tap("Yes, register")
			check(p, "license")
			local medal = p.paper:FindFirstChild("Medal", true)
			eq(medal and medal:GetAttribute("Locked"), false, `{shape[1]}: the medal is on the license`)
			p.tap("See my first contract")
			check(p, "sign")
			p.tap("Sign")
			visit(s)
			other(s)
			p.catchUp()
			for _, tab in CompanyPages.tabs(s.view()) do
				p.tap(tab)
				check(p, tab)
			end
			p.tap("Company")
			p.tap("Change the name")
			check(p, "rename")
			-- (Level 18) Car Care makes it four kinds, each a button as a whole
			p, s = phone(
				{ level = 18, jobs = { Grounds = 12, Cleaning = 3, Property = 12, CarCare = 12 } },
				options
			)
			atDesk(s, p, "Registration")
			check(p, "four kinds")
			for _, words in
				{
					"Grounds Care",
					"Cleaning",
					"7 more cleaning jobs first",
					"Property Care",
					"Cars, trucks and big rigs.",
				}
			do
				eq(p.says(words), true, `{shape[1]}: {words}`)
			end
			eq(p.can("Cleaning"), false, `{shape[1]}: not yet`)
			p.tap("Car Care")
			eq(p.box() ~= nil, true, `{shape[1]}: on to its name`)
			-- somebody to work with
			p, s = phone({ level = 20, cash = 30000 }, options)
			act(s, "Register", { kind = "Grounds", ready = "LongLawnCompany", price = 2000 })
			local t = companyTeam(s)
			atDesk(s, p, "Jobs")
			check(p, "the jobs board")
			p.tap("Hire for $2,500")
			check(p, "sure to hire")
			p.tap("Yes, hire")
			act(s, "Hire", { person = "Nora", price = t.price })
			act(s, "Sign", { contract = "FernwayProperties" })
			act(s, "Start", { contract = "FernwayProperties" })
			s.update("State")
			atDesk(s, p, "Jobs")
			check(p, "the jobs board, full")
			eq(
				p.says("Works only while you do. No wages to pay when nobody's working."),
				true,
				`{shape[1]}: nothing but the cost is ever left out`
			)
			local card = BusinessView.deskSize(shape[3], 620).width
			local each = (if card >= 500 then (card - 28 - 14) / 2 else card - 28) / 3 - 8 * 2 / 3 - 8
			eq(
				measure("Works for you", 12, false) <= each,
				true,
				`{shape[1]}: the mark is one line in {each}`
			)
			p.tap("Close")
			p.start()
			for _, tab in CompanyPages.tabs(s.view()) do
				p.tap(tab)
				check(p, `{tab}, with two`)
			end
			p.tap("Team")
			p.tap("Nora")
			check(p, "one of them")
			-- two customers, with the one's visit under way
			act(s, "End", { contract = "FernwayProperties" })
			for _ = 1, 2 do
				act(s, "Sign", { contract = s.view().company.offers[1].id })
			end
			other(s, 3)
			act(s, "Start", { contract = s.view().company.contracts[1].id })
			s.update("State")
			p.catchUp()
			p.start()
			p.tap("Contracts")
			check(p, "two contracts")
			eq(p.says("Finish this visit first"), true, `{shape[1]}: on the other's card`)
			eq(seen > 20, true, `{shape[1]}: {seen} buttons`)
		end
	end)

	test("company: the job card and the reward carry its name before the stop, on every screen", function()
		local WIDE = string.rep("W", 20)
		for _, screen in { { 1280, 662 }, { 667, 317 }, { 375, 609 }, { 320, 510 } } do
			for _, name in { LONG_LAWN, WIDE } do
				local where = `{screen[1]} wide, {name}`
				local hud = jobHud({
					screen = { width = screen[1], height = screen[2] },
					touch = false,
					measure = measure,
					config = function(folder: string, module: string): any
						return (require :: any)(`../src/shared/{folder}/{module}`)
					end,
				})
				local function has(words: string): boolean
					return table.concat(hud.words(), "\n"):find(words, 1, true) ~= nil
				end
				local stop = {
					id = "FernwayProperties",
					name = "Willow Crescent",
					stop = "Yards 4 to 6",
					at = 2,
					of = 3,
					total = 845,
					free = true,
				}
				local job = {
					callId = "one",
					jobId = "WillowYardsFourToSix",
					npcId = "Langford",
					address = "Willow Crescent",
					target = roblox.Vector3.new(0, 0, 0),
					phase = "Travel",
					stop = stop,
					company = name,
				}
				hud.fire("JobUpdate", job)
				eq(has("STOP 2 OF 3"), true, where)
				eq(has("LONG LAWN COMPANY  ·  STOP 2 OF 3"), name == LONG_LAWN, `{where}: the card's line`)
				eq(has(WIDE), false, `{where}: one too wide for the line is left out`)
				eq(has("Carry on later"), true, `{where}: free on the way there`)
				-- a property's own stop, and an ordinary job, are as they were
				job.company = nil
				hud.fire("JobUpdate", job)
				eq(has("COMPANY  ·"), false, where)
				hud.fire("JobUpdate", nil)
				hud.fire("JobReward", {
					jobId = "WillowYardsFourToSix",
					npcId = "Langford",
					pay = 250,
					total = 250,
					tip = 0,
					tipShare = 0,
					xp = 185,
					stars = 1,
					quality = 1,
					stop = stop,
					company = name,
				})
				eq(has("2 OF 3 STOPS DONE") and has(string.upper(name)), true, `{where}: the reward has both`)
				local kind = nil
				for _, d in hud.playerGui:GetDescendants() do
					if d:IsA("TextLabel") and d.Text:find("2 OF 3 STOPS DONE", 1, true) then
						kind = d
					end
				end
				local lines = string.split(kind.Text, "\n")
				eq(kind.Size.Y.Offset, 16 * #lines, `{where}: room for its {#lines} lines`)
				for _, line in lines do
					eq(measure(line, kind.TextSize, true) <= 264, true, `{where}: "{line}" fits the reward`)
				end
				hud.say("Welcome to " .. name)
				eq(has("Welcome to " .. name), true, `{where}: a notice under the job card`)
			end
		end
	end)

	test("company: its name keeps a tenth of the job card's line free, and all the ready ones fit", function()
		local hud = jobHud({
			screen = { width = 667, height = 317 },
			touch = true,
			measure = measure,
			config = function(folder: string, module: string): any
				return (require :: any)(`../src/shared/{folder}/{module}`)
			end,
		})
		-- its line, and how wide it is beside the pay
		local function line(name: string): (string, number)
			hud.fire("JobUpdate", {
				callId = "one",
				jobId = "WillowYardsFourToSix",
				npcId = "Langford",
				address = "Willow Crescent",
				target = roblox.Vector3.new(0, 0, 0),
				phase = "Travel",
				stop = {
					id = "FernwayProperties",
					name = "Willow Crescent",
					stop = "Yards 4 to 6",
					at = 2,
					of = 3,
				},
				company = name,
			})
			for _, d in hud.playerGui:GetDescendants() do
				if d:IsA("TextLabel") and d.Text:find("STOP 2 OF 3", 1, true) then
					return d.Text, measure(d.Text, d.TextSize, false)
				end
			end
			error("no line")
		end
		local room = require("../src/shared/Util/HudLayout").CARD - 28 - measure("$250", 16, true) - 8
		local ready = companyServer({ money = Format.cash }).view().ready
		eq(#ready, 18, "the eighteen")
		for _, one in ready do
			local says, width = line(one.name)
			eq(says, `{string.upper(one.name)}  ·  STOP 2 OF 3`, one.name)
			eq(width <= room * 0.9, true, `{one.name}: {width} of {room}`)
		end
		local shown = 0
		for letters = 1, 20 do
			local says, width = line(string.rep("W", letters))
			if says ~= "STOP 2 OF 3" then
				shown += 1
				eq(width <= room * 0.9, true, `{letters} wide letters: {width} of {room}`)
			end
		end
		eq(shown > 0 and shown < 20, true, `{shown} of the 20 fit; the wider ones are left out`)
	end)

	test("company: opened before the save has loaded, the app fills in once the server sends it", function()
		local s = companyServer({ money = Format.cash })
		act(s, "Register", { kind = "Grounds", ready = "LongLawnCompany", price = 2000 })
		table.clear(s.sent) -- (that was another day)
		local real, loaded = s.view, false
		s.view = function(...)
			return if loaded then real(...) else nil
		end
		local p = companyPhone(s)
		p.start()
		p.pass()
		eq(p.says("LONG LAWN COMPANY"), false, "not known yet")
		eq(p.says("Start your company"), false, "and it doesn't say there's none")
		loaded = true
		s.update("State")
		p.catchUp()
		eq(p.says("LONG LAWN COMPANY"), true, "there it is")
	end)

	test("company: the Wallet's lines", function()
		local kind, name = WalletView.split("Job, Long Lawn Company: Willow Crescent: Yards 1 to 3")
		eq(name, "Willow Crescent: Yards 1 to 3")
		eq(WalletView.kindText(kind :: string), "Job, Long Lawn Company", "with its capitals")
		eq(
			WalletView.iconOf(kind, "Lawn Mowing", true, { ["Lawn Mowing"] = "🌿" }),
			"🌿",
			"the job's own picture"
		)
		eq(select(2, WalletView.split("Company: the unit")), "The unit", "a capital at the front")
		eq(select(2, WalletView.split("Job: lawn")), "lawn", "the others as they come")
		kind, name = WalletView.split("Company: registration")
		eq(WalletView.iconOf(kind, name, false, {}), "📈")
		eq(WalletView.kindText("Equipment Purchase"), "Equipment purchase", "the others as they were")
	end)

	-- (Level 18) Hiring, on a stand-in for the server's part until that's built: tests/companyteam.luau. `hired`: who
	-- works there already. A company with a contract, at the jobs board's level unless `o` says so.
	local function team(hired: { string }?, o: any?, options: any?): (any, any, any)
		local given = table.clone(o or {})
		given.level = given.level or 18
		local p, s = signed(given, options)
		local t = companyTeam(s)
		for _, name in hired or {} do
			act(s, "Hire", { person = name, price = t.price })
		end
		s.update("State")
		p.catchUp()
		return p, s, t
	end

	test(
		"company: until the server sends a team, and before its level, nothing says somebody can be hired",
		function()
			local p, s = signed({ level = 18 })
			local function quiet(where: string)
				p.start()
				for _, tab in { "Company", "Contracts", "Books" } do
					p.tap(tab)
					eq(p.can("Team"), false, `{where}: no fourth tab on {tab}`)
					eq(p.says("hire"), false, `{where}: {tab}`)
				end
			end
			quiet("today's server")
			local early, es, et = team(nil, { level = 17 })
			p = early
			quiet("at 17")
			eq(#et.asked == 0 and es.view().team ~= nil, true, "though it was sent")
			-- and the jobs board's card from a server that sends none says no more than that it didn't work
			atDesk(s, p, "Jobs")
			eq(#s.asked > 0, true)
		end
	)

	test("company: hiring somebody, from the company's page to the jobs board", function()
		local p, s, t = team(nil, { cash = 30000 })
		p.start()
		eq(p.says("You can hire somebody now"), false, "the visit that's ready comes first")
		s.here = "Unit3"
		act(s, "Unit", { unit = "Unit3", price = 3000 })
		s.here = "street"
		visit(s)
		s.update("State")
		p.catchUp()
		p.start()
		eq(p.says("You can hire somebody now"), true, "between visits")
		p.tap("Show me the way")
		eq(p.directions.name, "the Enterprise Center")
		atDesk(s, p, "Jobs")
		for _, words in
			{
				"RECRUITMENT DESK",
				"Somebody to work with you",
				"Does one extra stop on every visit, while you do yours.",
				"Keeps 25% of what that stop pays. The company keeps 75%. You get all of its XP.",
				"Works only while you do. No wages to pay when nobody's working.",
				"$2,500, once",
			}
		do
			eq(p.says(words), true, words)
		end
		eq(p.says("Sign a contract first, so there's work to do"), false, "there is one")
		p.tap("Nora")
		p.tap("Hire for $2,500")
		eq(p.says("Are you sure?"), true)
		p.tap("Not yet")
		p.tap("Hire for $2,500")
		p.tap("Ruth")
		eq(p.says("Are you sure?"), false, "somebody else is asked about again")
		p.tap("Nora")
		p.tap("Hire for $2,500")
		eq(#t.asked, 0, "nothing's asked before the yes")
		local cash = s.cash
		p.slow = true
		p.tap("Yes, hire")
		eq(p.says("One moment…"), true)
		p.tap("Ben")
		p.answer()
		eq(`{t.asked[1].person} {t.asked[1].price} {#t.asked}`, "Nora 2500 1", "once, and for her")
		eq(cash - s.cash, 2500)
		eq(p.desk.Enabled, false)
		eq(p.notice(), "Nora starts with your next visit")
		p.start()
		eq(p.says("You can hire somebody now"), false, "one is all there is before the second's level")
		p.tap("Contracts")
		eq(p.says("Nora does one more stop"), true)
		p.tap("Team")
		eq(p.says("Nora starts with your next visit") and p.says("A second employee: Level 20"), true)
	end)

	test("company: their stop, from the visit's start to the two lines at its end", function()
		local p, s, t = team({ "Ben" })
		act(s, "Start", { contract = "FernwayProperties" })
		t.began()
		p.catchUp()
		eq(p.notice(), nil, "the job card comes first, and puts away what's there")
		p.pass()
		eq(p.notice(), "Ben's stop: Commons Flower Beds, for Ms. Tran")
		p.start()
		p.tap("Contracts")
		eq(p.says("Commons Flower Beds, for Ms. Tran"), true)
		eq(p.says("$210 for the company  ·  Working while you do"), true)
		p.tap("Team")
		eq(
			p.says("Commons Flower Beds, for Ms. Tran"),
			true,
			"nothing brought in yet, so it's what they're on"
		)
		p.tap("Ben")
		eq(p.says("Let Ben go") and p.says("Finish this visit first"), true)
		p.tap("LetGo")
		eq(p.says("Let Ben go?"), false, "not in the middle of a visit")
		s.update("State")
		act(s, "Later")
		p.catchUp()
		p.back()
		p.tap("Contracts")
		p.tap("Leave the rest of this visit")
		eq(p.says("three other jobs. Ben's stop ends too, unpaid."), true)
		p.tap("Go back")
		p.tap("End the contract")
		eq(p.says("It's free. Ben's stop ends too, unpaid."), true)
		p.tap("Go back")
		act(s, "Start", { contract = "FernwayProperties" })
		visit(s)
		t.done()
		p.catchUp()
		p.open = false
		p.pass()
		eq(p.notice(), "Ben finished Commons Flower Beds\n$210 for the company  ·  +205 XP")
		p.open = true
		t.done()
		p.catchUp()
		p.pass()
		eq(
			p.toast(),
			"Ben finished Commons Flower Beds  ·  $210 for the company  ·  +205 XP",
			"the phone's wraps"
		)
		p.start()
		p.tap("Team")
		eq(p.says("2 stops  ·  brought in $420 for the company"), true)
		p.tap("Contracts")
		p.tap("End the contract")
		eq(p.says("stop ends too"), false, "no visit is under way")
	end)

	test("company: letting somebody go, and picking somebody else for free", function()
		local p, s, t = team({ "Ben" }, { cash = 9000 })
		p.start()
		p.tap("Team")
		p.tap("Ben")
		p.tap("Let Ben go")
		eq(p.says("Let Ben go?"), true)
		eq(p.says("You can pick somebody else at the jobs board, for free."), true)
		p.tap("Keep Ben")
		eq(#t.asked, 1, "only the hiring")
		p.tap("Let Ben go")
		p.tap("Let go")
		eq(t.asked[2].action, "LetGo")
		eq(p.can("Ben"), false, "back on Team, and he's not on it")
		eq(p.says("You can hire somebody now"), true)
		p.tap("Show me the way")
		atDesk(s, p, "Jobs")
		eq(p.says("Nothing to pay. This place is already yours."), true)
		eq(p.says("$2,500"), false, "no price anywhere")
		p.tap("Ruth")
		local cash = s.cash
		p.tap("Pick Ruth")
		eq(`{t.asked[3].person} {t.asked[3].price}`, "Ruth 0")
		eq(s.cash, cash)
		eq(p.notice(), "Ruth starts with your next visit")
	end)

	test("company: the jobs board says why not, and a second one comes at its level", function()
		-- no contract, and not enough cash
		local p, s = registered({ level = 18, cash = 3000 })
		local t = companyTeam(s)
		s.update("State")
		p.start()
		p.tap("Team")
		eq(p.says("$2,500, once") and p.says("You need $1,500 more"), true)
		atDesk(s, p, "Jobs")
		eq(p.says("Sign a contract first, so there's work to do"), true)
		eq(p.says("You need $1,500 more"), true)
		eq(p.can("Hire for $2,500"), false)
		-- the first one's there, before 20: theirs is marked, and nobody else can come yet
		p, s, t = team({ "Ben" }, { cash = 30000 })
		atDesk(s, p, "Jobs")
		eq(p.says("Works for you") and p.says("A second employee: Level 20"), true)
		p.tap("Ben")
		eq(p.says("Ben works for you already"), true)
		p.tap("Not now")
		eq(p.desk.Enabled, false)
		-- at 20 there's a second, and then no more
		p, s, t = team({ "Ben" }, { level = 20, cash = 30000 })
		atDesk(s, p, "Jobs")
		p.tap("Hire for $2,500")
		p.tap("Yes, hire")
		eq(t.asked[2].person, "Nora", "the first who isn't there yet")
		p.start()
		p.tap("Team")
		eq(p.can("Ben") and p.can("Nora") and p.says("Two is the most for now"), true)
		atDesk(s, p, "Jobs")
		p.tap("Ruth")
		eq(p.says("Two is the most for now"), true)
		-- the server's own no is said on the card, and the card stays
		p, s, t = team(nil, { cash = 30000 })
		t.away = true
		atDesk(s, p, "Jobs")
		p.tap("Hire for $2,500")
		p.tap("Yes, hire")
		eq(p.says("Come to the jobs board at the Enterprise Center") and p.can("Hire for $2,500"), true)
		-- without a company, or under a later version's
		p, s = phone({ level = 18 })
		companyTeam(s)
		atDesk(s, p, "Jobs")
		eq(p.says("Register your company first, at the registration desk"), true)
	end)

	test("company: the books and the Wallet's side of an employee's stop", function()
		local p, s = team({ "Ben" })
		other(s)
		local dress = s.dress
		s.dress = function(view)
			dress(view)
			if view and view.company and not view.company.unknown then
				view.company.books.lines = {
					{
						at = s.view and 1799000000 or 0,
						name = "Commons Flower Beds",
						npcId = "Tran",
						came = 280,
						wages = 70,
						by = "Ben",
					},
					{
						at = 1799000000,
						name = "Willow Crescent: Yards 1 to 3",
						npcId = "Langford",
						came = 250,
					},
				}
			end
		end
		s.update("State")
		p.catchUp()
		p.start()
		p.tap("Books")
		eq(p.says("Ms. Tran  ·  Ben  ·  "), true, "who it was for, who did it, and the day")
		eq(p.says("Mr. Langford  ·  "), true)
		eq(p.says("Mr. Langford  ·  Ben"), false)
	end)

	test("company: an employee's face is their own head, and never a cut-off one", function()
		for _, tall in { 0.8, 1.2, 2 } do
			local eye, middle = FaceView.camera({ 10, 5, 20 }, { 0, 0, -1 }, tall)
			local far = math.sqrt((eye[1] - middle[1]) ^ 2 + (eye[3] - middle[3]) ^ 2)
			eq(math.abs(far - FaceView.distance(tall)) < 0.001, true, "as far as the sum says")
			eq(eye[3] < 20 and eye[2] == middle[2], true, "in front, and level")
			-- the head, seen in the picture's height
			local half = math.tan(math.rad(FaceView.FOV / 2)) * far
			eq(middle[2] + half > 5 + tall / 2 and middle[2] - half < 5 - tall / 2, true, "all of it")
		end
		local looks = {}
		for _, p in Pedestrians.TEMPLATES do
			looks[p.model] = true
		end
		local p, s, t = team()
		atDesk(s, p, "Jobs")
		local seen = 0
		for _, d in p.desk:GetDescendants() do
			if d:GetAttribute("Look") then
				seen += 1
				eq(looks[d:GetAttribute("Look")], true, `{d:GetAttribute("Look")} walks about in town`)
			end
		end
		eq(seen, #t.people)
	end)

	test(
		"company: the two lines at a visit's end fit every screen, for every job they could be given",
		function()
			local Companies = require("../src/shared/Config/Companies")
			local Jobs = require("../src/shared/Config/Jobs")
			for _, screen in { { 1280, 662 }, { 667, 317 }, { 568, 262 }, { 375, 609 }, { 320, 510 } } do
				local hud = jobHud({
					screen = { width = screen[1], height = screen[2] },
					touch = screen[1] < 1000,
					measure = measure,
					config = function(folder: string, module: string): any
						return (require :: any)(`../src/shared/{folder}/{module}`)
					end,
				})
				local toast = hud.find("Toast")
				local zoom = toast.Parent:FindFirstChildOfClass("UIScale").Scale
				hud.say("Signed! Your first visit is ready.")
				eq(toast.Size.Y.Offset, 40, "one line is as it was")
				local widest, which = 0, ""
				for id, job in Jobs :: any do
					if Companies.kindOf(id) then
						local wide = measure(`Nora finished {job.displayName}`, toast.TextSize, true)
						if wide > widest then
							widest, which = wide, job.displayName
						end
					end
				end
				hud.say(`Nora finished {which}\n$210 for the company  ·  +205 XP`)
				eq(
					toast.Visible and toast.Size.Y.Offset >= 2 * toast.TextSize * 1.2 + 16,
					true,
					"two lines tall"
				)
				eq((widest + 36) * zoom <= screen[1], true, `{which} on {screen[1]}: {(widest + 36) * zoom}`)
			end
		end
	)

	test("company: no price, level, pay or district is written in its files", function()
		for _, file in
			{ "shared/Util/CompanyPages", "client/Phone/BusinessView", "client/Controllers/BusinessApp" }
		do
			for line in fs.readFile(`src/{file}.luau`):gmatch("[^\n]+") do
				local code = line:gsub("%-%-.*", "")
				eq(code:find("%$%d") or code:find("%d,%d%d%d"), nil, `{file}: {line}`)
				eq(code:find("Level %d"), nil, `{file}: {line}`)
				for _, district in { "Maplewood", "Westbridge", "Cedarbrook" } do
					eq(code:find(district, 1, true), nil, `{file}: {line}`)
				end
			end
		end
	end)
end
