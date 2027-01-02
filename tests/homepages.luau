-- The home buying pages (Department 12): what each page says, what each button asks the server for, and what
-- a player sees when something goes wrong. The phone is tests/homephone.luau's, on Gameplay's real server
-- code; run by tests/run.luau, which hands over `test`, `eq` and its home bench.

local roblox = require("@lune/roblox")

local FloorPlan = require("../src/client/Phone/FloorPlan")
local HomeBars = require("../src/client/Phone/HomeBars")
local HomeBuying = require("../src/shared/Util/HomeBuying")
local HomeLayout = require("../src/shared/Util/HomeLayout")
local HomePlans = require("../src/shared/Config/HomePlans")
local Homes = require("../src/shared/Config/Homes")
local Interiors = require("../src/shared/Config/Interiors")
local Items = require("../src/shared/Config/Items")
local Kit = require("../src/client/Phone/Kit")
local Lifestyle = require("../src/shared/Config/Lifestyle")
local Realty = require("../src/shared/Config/Realty")
local homesPhone = require("./homephone")

local A2, A3, A4, STUDIO = "LindenApartmentsA2", "LindenApartmentsA3", "LindenApartmentsA4", "Studio1A"
local HEARD = "HomeDeal Answer {answer=Heard group=Condo}"
local WORLD = { paint = true, visit = true, leave = true, desk = true }

-- The page's shapes: its cards' width, what it shows at once, and the bigger phone's rail.
local SHAPES = {
	{ "usual", 248, 334 },
	{ "tablet", 248, 484 },
	{ "upright", 253, 373 },
	{ "upright, smallest", 232, 349 },
	{ "bigger", 376, 227, 96 },
	{ "bigger, smallest", 309, 194, 96 },
	{ "bigger, widest", 575, 273, 96 },
}

return function(T: { test: any, eq: any, bench: any })
	local test, eq, bench = T.test, T.eq, T.bench

	-- A player at Level 16 (or `level`) in the studio with a sofa and a TV of their own, on the phone.
	local function phone(cash: number, options: any?, level: number?, items: { string }?): any
		local server = bench.server()
		server.data = bench.save(level or 16, cash, items or { "UrbanLivingSofa", "UrbanLivingTV" })
		server.data.Homes.Layouts[STUDIO] =
			{ Spots = { Sofa = "UrbanLivingSofa", TV = "UrbanLivingTV" }, Decor = {} }
		local o: any = { world = WORLD, height = 334 }
		for k, v in options or {} do
			o[k] = v
		end
		local p = homesPhone(server, o)
		p.start()
		return p
	end
	-- the same player, who bought Condo A2 and lives there
	local function owner(cash: number, options: any?, level: number?): any
		local p = phone(cash, options, level)
		p.data.Homes.Owned[A2] = { boughtAt = 1, price = 20000, currency = "Cash", level = 16 }
		p.data.Homes.Current = A2
		p.server.home.send(p.server.me)
		p.catchUp()
		p.start()
		return p
	end
	local function says(p: any, text: string, why: string?)
		eq(p.says(text), true, `{why or text}: "{text}" is in: {table.concat(p.words(), " | ")}`)
	end
	local function never(p: any, text: string)
		eq(p.says(text), false, `"{text}" isn't in: {table.concat(p.words(), " | ")}`)
	end
	local function buyA2(p: any)
		p.tap("My Homes")
		p.tap("Find a Home")
		p.tap("Condo A2")
		p.tap("Buy")
		p.tap("Buy this home")
		p.tap("Yes, buy it")
	end
	local function design(p: any)
		p.tap("Move in")
		p.tap("Bring it")
		p.tap("Live here")
		p.tap("Meet Ms. Costa")
		p.tap("Meet the designer")
	end

	------------------------------------------------------------------------------------------------
	-- Buying
	------------------------------------------------------------------------------------------------

	test("home pages: off, the Home app is today's and nothing of the pages is there", function()
		bench.closed(function()
			local p = phone(24300)
			eq(p.pages.on(), false, "off")
			eq(p.gui, nil, "no bars")
			never(p, "Rooms")
			never(p, "Find a Home")
			eq(p.header == nil or p.header.note == nil, true, "nothing in the header")
			p.fire("HomeCall", { group = "Condo", from = 20000, seconds = 20 })
			eq(p.call, nil, "no call")
			p.pages.open("find")
			never(p, "Mr. Lockwood")
			eq(#p.sent, 0, "nothing asked")
		end)
	end)

	test("home pages: finding a home, its price, and what comes with it", function()
		bench.open(function()
			local p = phone(24300)
			eq(p.header.title, "Home", "the app's name")
			eq(p.header.note, "Your studio", "the home it's about")
			p.tap("My Homes")
			says(p, "You live here")
			says(p, "See what's for sale in Westbridge")
			p.tap("Find a Home")
			eq(p.header.note, "$24,300", "the money")
			eq(p.header.money, true, "in green")
			for _, name in { "Condo A2", "Condo A3", "Condo A4", "Condo A5" } do
				says(p, name)
			end
			says(p, "$20,000")
			says(p, "You can buy it")
			says(p, "Townhomes", "coming later")
			says(p, "3 floors · Level 18")
			never(p, "Call Mr. Lockwood") -- (he hasn't rung yet)
			p.tap("Condo A2")
			eq(p.header.title, "Condo A2", "the home's own page")
			for _, line in Realty.COMES do
				says(p, line)
			end
			says(p, "Plain walls and floors")
			says(p, "Furniture isn't included.")
			says(p, "A bed costs $250.")
			says(p, "Both your pieces fit here")
			never(p, "The rest stay")
			eq(#p.sent, 0, "looking asks for nothing")
		end, true)
	end)

	test("home pages: buying asks first, once, with the price shown", function()
		bench.open(function()
			local p = phone(24300)
			p.tap("My Homes")
			p.tap("Find a Home")
			p.tap("Condo A2")
			p.tap("Buy")
			says(p, "$4,300", "what's left")
			says(p, "No rent and no bills, ever.")
			says(p, "Furniture isn't included. A bed costs $250.")
			p.tap("Buy this home")
			says(p, "Buy Condo A2 for $20,000?")
			says(p, "You'll have $4,300 left.")
			eq(#p.sent, 0, "nothing yet")
			p.tap("Not yet")
			eq(p.find("Sheet"), nil, "closed")
			eq(p.data.Cash, 24300, "nothing paid")
			p.tap("Buy this home")
			p.slow = true
			p.tap("Yes, buy it")
			says(p, "One moment…")
			eq(p.find("Buy this home"), nil, "no second tap while the answer is on its way")
			p.slow = false
			p.tick()
			eq(#p.sent, 1, "one request")
			eq(p.lastSent(), `HomeDeal Buy \{home={A2} price=20000}`, "the home and the price it showed")
			eq(p.data.Cash, 4300, "paid once")
			says(p, "WELCOME HOME")
			says(p, "Linden Court Apartments, Westbridge")
			says(p, "You earned the First Home medal")
			eq(p.need("Medal"):FindFirstChild("Medal"):GetAttribute("Locked"), false, "in color")
			eq(p.back(), true, "Back from the welcome page")
			never(p, "Buy this home")
		end, true)
	end)

	test("home pages: moving in, and the two questions", function()
		bench.open(function()
			local p = phone(24300)
			buyA2(p)
			p.tap("Move in")
			says(p, "Both your pieces have a place here.")
			eq(p.find("Meet Ms. Costa"), nil, "both questions first")
			p.tap("Bring it")
			eq(p.lastSent(), `HomeDeal Bring \{from={STUDIO} home={A2}}`, "from the studio")
			says(p, "✓ 2 pieces moved in")
			p.tap("Live here")
			eq(p.lastSent(), `HomeDeal Live \{home={A2}}`, "")
			says(p, "✓ You live here")
			eq(p.data.Homes.Current, A2, "saved")
			eq(p.data.Homes.Layouts[A2].Spots["Living.Sofa"], "UrbanLivingSofa", "the sofa stands there")
			p.tap("Meet Ms. Costa")
			says(p, "Paint is $50 a room, and a new floor $100 a room.")
			says(p, "Nothing is paid until you tap Keep.")

			local q = phone(24300)
			buyA2(q)
			q.tap("Move in")
			local asked = #q.sent
			q.tap("Not now")
			q.tap("Not now")
			eq(#q.sent, asked, "a Not now asks for nothing")
			q.tap("Meet Ms. Costa")
			eq(q.data.Homes.Current, STUDIO, "still at home in the studio")

			local none = phone(24300, nil, 16, {})
			none.data.Homes.Layouts[STUDIO] = nil
			none.start()
			buyA2(none)
			none.tap("Move in")
			never(none, "Bring my furniture?")
		end, true)
	end)

	test("home pages: not enough money says how much more, and there's nothing to buy with", function()
		bench.open(function()
			local p = phone(16300)
			p.tap("My Homes")
			p.tap("Find a Home")
			never(p, "You can buy it")
			says(p, "$3,700 to go")
			p.tap("Condo A2")
			eq(p.need("Need").Text, "You need\n$3,700 more", "the money on a line of its own")
			eq(p.find("Buy"), nil, "no Buy")
			p.walkIn(A2) -- (looking is for everybody)
			eq(p.visiting, A2, "there")
			p.close()
			says(p, "$3,700 more")
			eq(#p.sent, 0, "nothing asked")
		end, true)
	end)

	test("home pages: a price that changed, a busy server and a lost answer cost nothing", function()
		bench.open(function()
			local p = phone(24300)
			p.tap("My Homes")
			p.tap("Find a Home")
			p.tap("Condo A2")
			p.tap("Buy")
			p.tap("Buy this home")
			p.data.Cash = 100 -- (spent on another device a moment ago)
			p.tap("Yes, buy it")
			eq(p.data.Homes.Owned[A2], nil, "not bought")
			eq(p.data.Cash, 100, "nothing taken")
			eq(p.toast() ~= nil and p.toast() ~= "", true, "and it says so")
			says(p, "more", "the page is up to date")

			local q = phone(24300)
			q.tap("My Homes")
			q.tap("Find a Home")
			q.tap("Condo A2")
			q.tap("Buy")
			q.tap("Buy this home")
			q.broken = true
			q.tap("Yes, buy it")
			eq(q.toast(), "Couldn't do that, try again", "")
			q.broken = false
			q.tap("Buy this home") -- (the button is back)
			q.tap("Yes, buy it")
			eq(q.data.Cash, 4300, "")
		end, true)
	end)

	test("home pages: a home of theirs isn't sold to them again", function()
		bench.open(function()
			local p = owner(60000)
			p.tap("My Homes")
			p.tap("Find a Home")
			never(p, "Condo A2")
			p.pages.open("home", A2)
			says(p, "This home is yours")
			eq(p.find("Buy"), nil, "")
			eq(p.find("Visit"), nil, "")
		end, true)
	end)

	-- A dearer home, as the townhomes will be once their rooms are drawn.
	local function withDearA3(fn: () -> ())
		local sale: any = nil
		for _, s in Homes.LIST do
			if s.id == A3 then
				sale = s
			end
		end
		sale.price = 45000
		local ok, err = pcall(fn)
		sale.price = 20000
		if not ok then
			error(err, 0)
		end
	end

	test("home pages: trading in shows the server's own amount, and is off until Julie decides", function()
		withDearA3(function()
			bench.open(function()
				local p = owner(31500)
				p.tap("My Homes")
				p.tap("Find a Home")
				p.tap("Condo A3")
				p.tap("Buy")
				local value = p.server.data.Homes.Owned[A2].price -- (what tradeInValue gives today)
				says(p, `You get back ${string.format("%d,000", value / 1000)}.`)
				says(p, "You pay $25,000")
				says(p, "$6,500 left")
				says(p, "Keep both homes")
				says(p, "$13,500 to go")
				never(p, "you paid")
				never(p, "it cost")
				p.tap("Buy this home")
				says(p, "Trade in Condo A2 and buy Condo A3?")
				p.tap("Yes, buy it")
				eq(
					p.lastSent(),
					`HomeDeal Buy \{home={A3} price=45000 trade={A2} value=20000}`,
					"the amount it showed"
				)
				eq(p.data.Homes.Owned[A2], nil, "traded in")
				eq(p.data.Cash, 6500, "")

				local q = owner(50000)
				q.tap("My Homes")
				q.tap("Find a Home")
				q.tap("Condo A3")
				q.tap("Buy")
				q.tap("Keep both homes")
				q.tap("Buy this home")
				says(q, "Buy Condo A3 for $45,000?")
				q.tap("Yes, buy it")
				eq(q.lastSent(), `HomeDeal Buy \{home={A3} price=45000}`, "no trade")
				eq(q.data.Homes.Owned[A2] ~= nil, true, "both theirs")
			end)
			bench.open(function()
				local p = owner(50000)
				p.tap("My Homes")
				p.tap("Find a Home")
				p.tap("Condo A3")
				p.tap("Buy")
				never(p, "Trade in")
				never(p, "You get back")
				p.tap("Buy this home")
				p.tap("Yes, buy it")
				eq(
					p.data.Homes.Owned[A2] ~= nil and p.data.Homes.Owned[A3] ~= nil,
					true,
					"keeping both needs no trading"
				)
			end, true)
		end)
	end)

	test("home pages: nothing calls anything a gift, and no home counts down", function()
		bench.open(function()
			for _, shape in { SHAPES[1], SHAPES[5] } do
				local p = phone(24300, { width = shape[2], height = shape[3], left = shape[4] })
				local seen: { string } = {}
				local function look()
					for _, w in p.words() do
						table.insert(seen, string.lower(w))
					end
				end
				look()
				p.tap("My Homes")
				look()
				p.tap("Find a Home")
				look()
				p.tap("Condo A2")
				look()
				p.tap("Buy")
				look()
				p.tap("Buy this home")
				look()
				p.tap("Yes, buy it")
				look()
				design(p)
				look()
				p.standing = A2
				p.tap("Urban Living")
				look()
				p.tap(if p.find("Change a room") then "Change a room" else "Rooms")
				look()
				for _, w in seen do
					for _, bad in { "gift", "only one left", "hurry", "price you paid", "r$", "robux" } do
						eq(string.find(w, bad, 1, true), nil, `"{bad}" in "{w}"`)
					end
					if string.find(w, "free", 1, true) then
						local fine = string.find(w, "try", 1, true) or w == "free forever" -- (trying, and the studio)
						eq(fine ~= nil and fine ~= false, true, `"free" in "{w}"`)
					end
				end
			end
		end, true)
	end)

	------------------------------------------------------------------------------------------------
	-- Looking round, and the design visit
	------------------------------------------------------------------------------------------------

	test("home pages: looking round a home for sale, on the game's screen", function()
		bench.open(function()
			local p = phone(24300)
			p.tap("My Homes")
			p.tap("Find a Home")
			p.tap("Condo A2")
			p.tap("Visit")
			eq(p.toast(), "Follow the gold trail to Condo A2", "they walk there")
			eq(p.directions, "Condo A2", "the trail leads")
			eq(p.visiting, A2, "and its doors open for them")
			p.close()
			p.tick()
			eq(p.gui.Enabled, false, "no bar on the way")
			p.standing = A2
			p.tick()
			eq(p.directions, nil, "there: no trail")
			eq(p.gui.Enabled, true, "the bar is there")
			says(p, "Look around as long as you like. Both your pieces fit here.")
			p.tap("See another")
			eq(p.open, true, "")
			eq(p.visiting, nil, "back from the visit")
			eq(p.gui.Enabled, false, "no bar")
			says(p, "Condo A3")
			p.tap("Condo A2")
			p.tap("Visit")
			eq(p.gui.Enabled, true, "still inside: at once")
			p.tap("Buy")
			says(p, "Buy this home?", "straight to buying")
			eq(p.back(), true, "")
			eq(p.header.title, "Condo A2", "and Back to the home's page")
			p.tap("Visit")
			p.tap("Leave")
			eq(p.visiting, nil, "")
			eq(p.gui.Enabled, false, "")

			local q = phone(24300, { world = { paint = true } }) -- before the visits are built
			q.tap("My Homes")
			q.tap("Find a Home")
			q.tap("Condo A2")
			eq(q.find("Visit"), nil, "no button that does nothing")
			q.need("Buy")
		end, true)
	end)

	test("home pages: on the way to a home for sale, a player can stop, take a job or walk off", function()
		bench.open(function()
			local V = roblox.Vector3
			local DOOR = V.new(100, 0, 0)
			local p = phone(24300)
			p.door = DOOR
			p.position = V.new(0, 0, 0)
			local function page()
				p.start()
				p.tap("My Homes")
				p.tap("Find a Home")
				p.tap("Condo A2")
			end
			local function off(why: string)
				eq(p.visiting, nil, `{why}: its doors are shut again`)
				eq(p.directions, nil, `{why}: no trail`)
				eq(p.gui.Enabled, false, `{why}: no bar`)
				page()
				p.need("Visit")
				p.standing = A2
				p.tick()
				p.close()
				eq(p.gui.Enabled, false, `{why}: walking in later is no visit`)
				p.standing = nil
			end
			page()
			p.tap("Visit")
			eq(p.trail, DOOR, "to its front door")
			for _ = 1, 5 do
				p.tick()
			end
			eq(p.visiting, A2, "as long as it takes")
			page()
			p.tap("Stop directions")
			eq(p.toast(), "Directions off", "")
			off("stopped on the phone")

			page()
			p.tap("Visit")
			p.directions = nil -- (a job starts, or they stop it somewhere else)
			p.tick()
			off("a job took its place")

			-- at the door the trail stops by itself: they're still visiting, until they walk off
			page()
			p.tap("Visit")
			p.position = V.new(94, 0, 0)
			p.directions = nil
			p.tick()
			eq(p.visiting, A2, "at the door")
			p.position = V.new(60, 0, 0)
			p.tick()
			eq(p.visiting, A2, "a few steps back")
			p.position = V.new(-50, 0, 0)
			p.tick()
			off("walked off from the door")

			-- inside, then out on the stairs, then well away
			page()
			p.position = V.new(1, 0, 0)
			p.walkIn(A2)
			p.close()
			eq(p.gui.Enabled, true, "")
			p.standing = nil
			p.position = V.new(30, 0, 0)
			p.tick()
			eq(p.gui.Enabled, true, "on the balcony or the stairs it goes on")
			p.position = V.new(150, 0, 0)
			p.tick()
			off("left")

			-- the phone they're reading stays up when they walk in, and the bar comes once it's away
			page()
			p.tap("Visit")
			p.standing = A2
			p.tick()
			eq(p.open, true, "still reading")
			eq(p.gui.Enabled, false, "")
			p.close()
			eq(p.gui.Enabled, true, "")
			p.tap("Leave")
			p.standing = nil

			-- another home instead, then buying it on the way
			page()
			p.tap("Visit")
			p.back()
			p.tap("Condo A3")
			local left = p.left
			p.tap("Visit")
			eq(p.left, left + 1, "the first one's over")
			eq(p.visiting, A3, "")
			eq(p.directions, "Condo A3", "")
			p.tap("Buy")
			p.tap("Buy this home")
			p.tap("Yes, buy it")
			says(p, "Move in")
			eq(p.visiting, nil, "bought: the visit is over")
			eq(p.directions, nil, "")

			p.noVisit = true
			page()
			p.tap("Visit")
			eq(p.toast(), "You can't visit just now", "")
			off("not now")
		end, true)
	end)

	test(
		"home pages: a look is tried for nothing, kept for its price, and costs only what it changes",
		function()
			bench.open(function()
				local p = phone(24300)
				buyA2(p)
				design(p)
				says(p, "The price is for the whole home.")
				says(p, "$450", "3 rooms, walls and floor")
				says(p, "$200", "Modern Comfort's walls and one floor are there already")
				p.standing = A2
				local paid = p.data.Cash
				p.tap("Natural Retreat")
				eq(p.open, false, "the phone is away, to see it on the walls")
				eq(p.paints[#p.paints].record.Look, "NaturalRetreat", "on the walls")
				eq(p.data.Cash, paid, "nothing paid")
				says(p, "$450 for the whole home")
				p.tap("Other looks")
				eq(p.paints[#p.paints].record, nil, "the walls are as they were")
				p.tap("Natural Retreat")
				p.tap("Keep this look · $450")
				eq(
					p.lastSent(),
					`HomeDeal Look \{home={A2} look=NaturalRetreat price=450}`,
					"the price it showed"
				)
				eq(p.data.Cash, paid - 450, "")
				says(p, "Natural Retreat look, every room")
				says(p, "You spent")
				p.tap("See my home")
				says(p, "WALLS · SAGE")

				-- after a room of one's own the look says what it replaces
				p.tap("Pick a look")
				says(p, "Yours already")
			end, true)
		end
	)

	test("home pages: a room's walls and floor, one at a time, and what's kept stays shown", function()
		bench.open(function()
			local p = phone(24300)
			buyA2(p)
			design(p)
			p.standing = A2
			p.tap("Natural Retreat")
			p.tap("Change a room")
			says(p, "Sage · free to try", "her look suggests its color")
			p.tap("PaintDustyBlue")
			eq(p.paints[#p.paints].record.Changes["Living.Walls"], "PaintDustyBlue", "on the walls")
			p.tap("Keep · $50")
			eq(
				p.lastSent(),
				`HomeDeal Finish \{finish=PaintDustyBlue group=Walls home={A2} price=50 room=Living}`,
				""
			)
			says(p, "Dusty Blue · yours", "their color, not the look's again")
			says(p, "✓ Kept")
			p.tap("Floor")
			says(p, "Keep · $100")
			p.tap("Next room")
			eq(p.data.Homes.Visit[A2].rooms.Living, true, "she remembers the room")
			says(p, "Bedroom")
			eq(
				p.data.Homes.Interiors[A2].Changes["Living.Floor"],
				nil,
				"a floor that wasn't kept isn't theirs"
			)
			p.tap("Next room")
			p.tap("Furniture")
			says(p, "Place 1 of")
			p.tap("Done")
			says(p, "Living room walls: Dusty Blue", "the last page lists it")
			says(p, "$50")
		end, true)
	end)

	test("home pages: walking out ends it, and nothing is paid", function()
		bench.open(function()
			local p = phone(24300)
			buyA2(p)
			design(p)
			p.standing = A2
			p.tap("Urban Living")
			local cash = p.data.Cash
			p.tick()
			eq(p.gui.Enabled, true, "still inside")
			p.standing = nil
			p.tick()
			eq(p.gui.Enabled, false, "the bar is gone")
			eq(p.paints[#p.paints].record, nil, "the walls are as they were")
			eq(p.data.Cash, cash, "")
		end, true)
	end)

	test("home pages: off to visit another home while a look is being tried, theirs goes back", function()
		bench.open(function()
			local p = phone(24300)
			buyA2(p)
			design(p)
			p.standing = A2
			local function visitA3()
				p.start() -- the phone comes back up, at Rooms
				p.tap("My Homes")
				p.tap("Find a Home")
				p.tap("Condo A3")
				p.tap("Visit")
				eq(p.visiting, A3, "off to see it")
				p.close()
			end
			p.tap("Urban Living")
			eq(p.paints[#p.paints].record.Look, "UrbanLiving", "on the walls")
			visitA3()
			eq(p.paints[#p.paints].home, A2, "")
			eq(p.paints[#p.paints].record, nil, "their own walls again")
			local paints = #p.paints
			p.standing = A3
			p.tick()
			p.tap("Leave")
			eq(p.visiting, nil, "")
			eq(#p.paints, paints, "told once")
			p.standing = A2

			-- a piece shown in its place goes too
			p.start()
			p.tap("Pick a look")
			p.tap("Keep it plain")
			p.tap("Modern Comfort")
			eq(p.pieces[#p.pieces], `{A2} Living.Sofa ModernComfortSofa`, "shown in its place")
			visitA3()
			eq(p.pieces[#p.pieces], "ended", "the piece that was being tried is gone")
		end, true)
	end)

	test("home pages: away from home a look and a color show as pictures", function()
		bench.open(function()
			local p = owner(5000)
			p.tap("Pick a look")
			p.tap("Natural Retreat")
			eq(p.open, true, "the phone stays")
			says(p, "Go to your home to see it on your own walls.")
			says(p, "Sage, Honey Oak")
			p.tap("Other looks")
			p.tap("Keep it plain")
			says(p, "You kept everything as it was, and paid nothing.")
			p.tap("See my home")
			p.tap("PaintDustyBlue")
			says(p, "Dusty Blue in your living room. Free to try.")
			p.tap("Never mind")
			eq(p.find("Trying"), nil, "")
			p.tap("PaintDustyBlue")
			p.tap("Bedroom")
			eq(p.find("Trying"), nil, "another room starts afresh")
			p.tap("Living room")
			p.tap("PaintDustyBlue")
			p.tap("Keep the walls\n$50")
			eq(p.data.Cash, 4950, "")
			says(p, "WALLS · DUSTY BLUE")

			local poor = owner(20)
			poor.tap("PaintDustyBlue")
			poor.need("Need")
			eq(#poor.sent, 0, "")
		end, true)
	end)

	------------------------------------------------------------------------------------------------
	-- The metal finish of a kitchen and a bathroom
	------------------------------------------------------------------------------------------------

	local KITCHEN, BATH = Interiors.METAL_PRICES.Kitchen, Interiors.METAL_PRICES.Bathroom

	test("home pages: a metal finish at home, tried on the kitchen itself and paid for once", function()
		bench.open(function()
			local p = phone(24300)
			buyA2(p)
			design(p)
			p.standing = A2
			p.tap("Natural Retreat")
			p.tap("Change a room")
			p.tap("Metal")
			says(p, "Silver · yours", "the look suggests no metal")
			says(p, "✓ Kept")
			says(p, "Kitchen")
			says(p, "The handles, tap, sink, fridge, hood and oven panel, and most door handles.")
			for _, words in { "Included", "$100", "$250" } do
				says(p, words)
			end
			local cash, sent = p.data.Cash, #p.sent
			p.tap("Gold")
			eq(p.paints[#p.paints].record.Changes["Living.Metal"], "Gold", "on their own kitchen")
			eq(p.data.Cash, cash, "free to try")
			eq(#p.sent, sent, "nothing is asked of the server")
			says(p, "Gold · free to try")
			p.tap("Keep · $250")
			eq(p.lastSent(), `HomeDeal Metal \{finish=Gold home={A2} price=250 room=Living}`, "")
			eq(p.data.Cash, cash - KITCHEN.Gold, "")
			eq(p.toast(), "Gold is yours to keep", "")
			says(p, "Gold · yours")
			says(p, "✓ Kept")

			-- silver again, for nothing, and back to the gold that's theirs
			p.tap("Silver")
			says(p, "Silver · yours already")
			p.tap("Use it")
			eq(p.lastSent(), `HomeDeal Metal \{finish=Silver home={A2} price=0 room=Living}`, "")
			eq(p.toast(), "Kitchen metal: Silver", "")
			says(p, "Yours", "the gold")
			never(p, "$250")
			p.tap("Gold")
			p.tap("Use it")
			eq(p.lastSent(), `HomeDeal Metal \{finish=Gold home={A2} price=0 room=Living}`, "")
			eq(p.data.Cash, cash - KITCHEN.Gold, "paid for once")

			-- a bedroom has no metal; the bathroom's is bought apart
			p.tap("Next room")
			says(p, "Bedroom")
			eq(p.find("Metal"), nil, "no such choice there")
			never(p, "Metal")
			p.tap("Next room")
			p.tap("Metal")
			says(p, "Silver · yours", "the kitchen's gold isn't the bathroom's")
			says(p, "The bath tap, shower, towel rail, mirror edge and door handle.")
			p.tap("Gold")
			p.tap("Keep · $100")
			eq(p.lastSent(), `HomeDeal Metal \{finish=Gold home={A2} price=100 room=Bathroom}`, "")
			eq(p.data.Cash, cash - KITCHEN.Gold - BATH.Gold, "")
			p.tap("Furniture")
			p.tap("Done")
			says(p, "Kitchen metal: Gold", "the last page lists it")
			says(p, "Bathroom metal: Gold")
			never(p, "Kitchen metal: Silver")
		end, true)
	end)

	test("home pages: a look tried or bought leaves the metal as it is, and the page says so", function()
		bench.open(function()
			local p = owner(5000)
			p.tap("Pick a look")
			never(p, "Your metal finish stays.")
			says(p, "Keep it plain")
			p.start()
			p.tap("Chrome")
			p.tap("Keep the metal\n$100")
			p.tap("Pick a look")
			says(p, "The price is for the whole home. Trying one on is free. Your metal finish stays.")
			says(p, "Keep it as it is")
			never(p, "It replaces the rooms you've changed.")

			p.standing = A2
			p.tap("Urban Living")
			local shown = p.paints[#p.paints].record
			eq(shown.Look, "UrbanLiving", "")
			eq(shown.Changes["Living.Metal"], "Chrome", "their chrome under her look")
			p.tap("Keep")
			eq(p.data.Homes.Interiors[A2].Look, "UrbanLiving", "")
			eq(p.data.Homes.Interiors[A2].Changes["Living.Metal"], "Chrome", "still there")

			-- a room they painted is what a look replaces
			p.start()
			p.standing = nil
			p.tap("PaintDustyBlue")
			p.tap("Keep the walls\n$50")
			p.tap("Pick a look")
			says(p, "It replaces the rooms you've changed. Your metal finish stays.")
		end, true)
	end)

	test("home pages: away from home the metal shows as a picture of the kitchen or the bathroom", function()
		bench.open(function()
			local p = owner(400)
			says(p, "KITCHEN METAL · SILVER")
			says(
				p,
				"The handles, tap, sink, fridge, hood and oven panel, and most door handles. You pay once for each finish."
			)
			p.tap("Gold")
			eq(p.open, true, "the phone stays")
			eq(#p.paints, 0, "")
			says(p, "Gold in your kitchen. Free to try.")
			eq(p.need("Trying"):FindFirstChild("Oven", true) ~= nil, true, "a picture of a kitchen")
			eq(p.need("LabelGold", p.need("Trying")).Text, "$250", "the swatches with it")
			eq(p.find("Metal", p.body), nil, "and only there")
			p.tap("Never mind")
			eq(p.find("Trying"), nil, "")
			says(p, "KITCHEN METAL · SILVER")
			p.tap("Gold")
			p.tap("Keep the metal\n$250")
			eq(p.data.Cash, 150, "")
			says(p, "KITCHEN METAL · GOLD")
			eq(p.need("Gold"):GetAttribute("Selected"), true, "")
			eq(p.need("LabelGold").Text, "Yours", "")
			eq(p.need("LabelSilver").Text, "Included", "")
			eq(p.need("LabelChrome").Text, "$100", "")
			p.tap("Gold")
			eq(p.find("Trying"), nil, "what's there already isn't tried")

			p.tap("Silver")
			says(p, "Silver in your kitchen. It's yours already.")
			p.tap("Use it")
			eq(p.lastSent(), `HomeDeal Metal \{finish=Silver home={A2} price=0 room=Living}`, "")
			eq(p.data.Cash, 150, "for nothing")

			p.tap("Bedroom")
			eq(p.find("Metal"), nil, "no metal in a bedroom")
			p.tap("Bathroom")
			says(p, "BATHROOM METAL · SILVER")
			eq(p.need("LabelGold").Text, "$100", "the kitchen's gold isn't the bathroom's")
			p.tap("Gold")
			eq(p.need("Trying"):FindFirstChild("Bath", true) ~= nil, true, "a picture of a bathroom")
			-- it follows the homes' own bathroom: its tiles, and the two pieces only while the homes have them
			local X, tiles = Interiors.BATH_EXTRAS, Interiors.FIXED.Tiles.color
			local shown = p.need("Tiles", p.need("Trying")).BackgroundColor3
			for i, v in { shown.R, shown.G, shown.B } do
				eq(math.round(v * 255), tiles[i], "the bathroom's own tiles")
			end
			local rail, edge = X.rail, X.mirrorEdge
			for _, has in { true, false } do
				X.rail, X.mirrorEdge = has, has
				p.tap("Chrome")
				p.tap("Gold")
				for _, piece in { "TowelRail", "MirrorEdge" } do
					eq(p.need("Trying"):FindFirstChild(piece, true) ~= nil, has, piece)
				end
			end
			X.rail, X.mirrorEdge = rail, edge
			p.tap("Keep the metal\n$100")
			eq(p.data.Cash, 50, "")

			-- not enough for the next one: the button says so, and nothing is asked
			p.tap("Living room")
			local sent = #p.sent
			p.tap("Chrome")
			eq(p.need("Need").Text, "You need\n$50 more", "")
			eq(#p.sent, sent, "")
			-- what's theirs needs no cash
			p.tap("Gold")
			p.tap("Use it")
			eq(p.data.Homes.Interiors[A2].Changes["Living.Metal"], "Gold", "")
			eq(p.data.Cash, 50, "")
		end, true)
	end)

	test("home pages: the metal's swatches have names and prices that fit, on every phone", function()
		bench.open(function()
			for _, shape in SHAPES do
				local p = owner(5000, { width = shape[2], height = shape[3], left = shape[4] })
				local card = p.need("Metal")
				for _, id in { "Silver", "Chrome", "Gold" } do
					local chip = card:FindFirstChild(id, true)
					eq(chip.Size.Y.Offset >= 36, true, `{shape[1]}: {id} is tall enough for a finger`)
					local across = (shape[2] - 22) / 3 - 4
					for _, words in
						{ card:FindFirstChild(`Name{id}`, true), card:FindFirstChild(`Label{id}`, true) }
					do
						eq(#words.Text * words.TextSize * 0.6 <= across, true, `{shape[1]}: {words.Text}`)
						eq(words.TextSize >= 12, true, "")
					end
				end
			end
		end, true)
	end)

	test("home buying sums: the metal finishes, silver first and then by price", function()
		bench.open(function()
			local plan = HomePlans.forHome(A2)
			local rooms = {}
			for _, tab in HomeBuying.rooms(plan) do
				rooms[tab.id] = tab.room
			end
			local function words(record: any, room: any): string
				local out = {}
				for _, f in HomeBuying.finishes(record, room, "Metal") do
					table.insert(out, `{f.name} {f.label}{if f.on then "*" else ""}`)
				end
				return table.concat(out, ", ")
			end
			eq(words(nil, rooms.Living), "Silver Included*, Chrome $100, Gold $250", "")
			eq(words(nil, rooms.Bathroom), "Silver Included*, Chrome $50, Gold $100", "")
			eq(words(nil, rooms.Bedroom1), "", "")
			local home = HomeBuying.homes({
				[A2] = {
					look = "UrbanLiving",
					changes = { ["Living.Metal"] = "Gold" },
					bought = { ["Living.Metal.Gold"] = true, ["Living.Metal.Chrome"] = "yes", [4] = true },
				},
			})[A2]
			eq(words(home.record, rooms.Living), "Silver Included, Chrome $100, Gold Yours*", "")
			eq(HomeBuying.changedRooms(home.record), false, "")
			eq(HomeBuying.changedMetal(home.record), true, "")
			eq(HomeBuying.price(home.record, rooms.Living, "Metal", "Gold"), 0, "")
			eq(HomeBuying.price(home.record, rooms.Bathroom, "Metal", "Gold"), BATH.Gold, "")
			eq(HomeBuying.price(home.record, rooms.Living, "Floor", "x"), 100, "")
			eq(table.concat(HomeBuying.groups(rooms.Living), " "), "Walls Floor Metal", "")
			eq(table.concat(HomeBuying.groups(rooms.Bedroom1), " "), "Walls Floor", "")
		end, true)
	end)

	------------------------------------------------------------------------------------------------
	-- Furniture
	------------------------------------------------------------------------------------------------

	test("home pages: furniture bought for a home stands there, and one piece moves between homes", function()
		bench.open(function()
			local p = owner(5000)
			p.tap("PlaceLiving.Sofa")
			says(p, "In Condo A2")
			says(p, "Empty")
			says(p, "In Your studio", "where their sofa stands")
			p.tap("Move it here")
			eq(p.lastSent(), `HomeAction Place Living.Sofa UrbanLivingSofa {A2}`, "")
			eq(p.toast(), "Urban Living Sofa moved here from Your studio", "")
			eq(p.data.Homes.Layouts[STUDIO].Spots.Sofa, nil, "it left the studio")
			says(p, "✓ Here now")
			p.tap("Put away")
			eq(p.lastSent(), `HomeAction Clear Living.Sofa nil {A2}`, "")
			says(p, "Yours, in storage")
			local cash = p.data.Cash
			p.tap("Buy · $200", p.need("PieceModernComfortSofa"))
			says(p, "It goes in its place right away.")
			eq(p.data.Cash, cash, "asked first")
			p.tap("Yes, buy it")
			eq(p.data.Cash, cash - 200, "")
			eq(p.data.Homes.Layouts[A2].Spots["Living.Sofa"], "ModernComfortSofa", "it stands there")
			eq(p.back(), true, "")
			eq(p.need("PlaceLiving.Sofa") ~= nil, true, "back at the rooms")
		end, true)
	end)

	test("home pages: a second one of a piece, for the second home", function()
		bench.open(function()
			local p = owner(5000)
			p.tap("PlaceLiving.Sofa")
			local card = p.need("PieceUrbanLivingSofa")
			says(p, "Another · $200")
			p.tap("Another · $200", card)
			says(p, "Buy another Urban Living Sofa for $200?")
			says(p, "You have 1.")
			p.tap("Yes, buy it")
			eq(p.data.Homes.Layouts[STUDIO].Spots.Sofa, "UrbanLivingSofa", "the first stays")
			eq(p.data.Homes.Layouts[A2].Spots["Living.Sofa"], "UrbanLivingSofa", "the second is here")
			eq(p.data.Cash, 4800, "")
		end, true)
	end)

	test("home pages: furniture on the screen, one place after the other", function()
		bench.open(function()
			local p = phone(24300)
			buyA2(p)
			design(p)
			p.standing = A2
			p.tap("Keep it plain")
			eq(p.open, false, "the phone is away")
			says(p, "Place 1 of")
			says(p, "Here now", "the sofa that moved in")
			p.tap("Modern Comfort")
			eq(p.pieces[#p.pieces], `{A2} Living.Sofa ModernComfortSofa`, "shown in its place")
			local cash = p.data.Cash
			p.tap("Buy · $200")
			eq(p.data.Cash, cash - 200, "")
			says(p, "Put away")
			local steps = 0
			while p.find("Next place") do
				p.tap("Next place")
				steps += 1
				assert(steps < 30, "an end")
			end
			p.tap("Finish")
			eq(p.open, true, "")
			says(p, "Modern Comfort Sofa")
			says(p, "You spent")
			eq(p.gui.Enabled, false, "")
		end, true)
	end)

	test("home pages: the studio keeps what it can do, and says plainly where nothing fits", function()
		bench.open(function()
			local p = phone(5000)
			eq(p.find("Segments", p.body) ~= nil, true, "the tabs")
			never(p, "WALLS ·") -- (the studio isn't painted)
			never(p, "Pick a look")
			says(p, "Restore the original furniture")
			p.tap("Restore original")
			says(p, "Restore the original furniture?")
			p.tap("Yes")
			eq(p.lastSent(), `HomeAction Restore nil nil {STUDIO}`, "")
			eq(next(p.data.Homes.Layouts[STUDIO].Spots), nil, "")
			p.tap("Decorations")
			eq(p.find("PlacesPlan") ~= nil, true, "its walls and tables")

			local q = owner(5000)
			q.tap("Decorations")
			-- (Julie, 2027-01-01: twelve places; the chest's top waits until a chest is on sale)
			eq(q.find("PlacesPlan") ~= nil, true, "the condo's too")
			says(q, "Picture, bathroom")
			never(q, "Condo A2 has no places for decorations yet.")
			q.tap("Rooms")
			says(q, "Put everything away")
			says(q, "Paint and floors stay.")
		end, true)
	end)

	-- (Gameplay, Turn 1, 2026-12-31: the studio's places were drawn 13.6 studs too far left, partly off the page)
	test("home plans: every place, number and name of every home is inside its plan", function()
		bench.open(function()
			local kit = Kit.new({
				Instance = roblox.Instance,
				Color3 = roblox.Color3,
				UDim = roblox.UDim,
				UDim2 = roblox.UDim2,
				Vector2 = roblox.Vector2,
				Enum = roblox.Enum,
				connect = function() end,
			}, {})
			local studio = Lifestyle.home(STUDIO)
			local homes: { any } = { { home = studio, plan = FloorPlan.ofStudio(studio) } }
			for _, sale in Homes.forSale() do
				table.insert(homes, { home = Homes.get(sale.id), plan = HomePlans.forHome(sale.id) })
			end
			eq(#homes >= 5, true, "the studio and the condos")
			local function all()
				return true
			end
			for _, h in homes do
				for _, group in { "spots", "decor" } do
					local places = HomeBuying.places(h.home, h.plan, group, all)
					for storey = 0, h.plan.storeys - 1 do
						local here = {}
						for _, p in places do
							if p.storey == storey then
								table.insert(here, p)
							end
						end
						for _, width in { 226, 180 } do
							local root, wide, tall = FloorPlan.draw(kit, roblox.Instance.new("Frame"), {
								plan = h.plan,
								storey = storey,
								width = width,
								places = here,
							})
							for _, d in root:GetChildren() do
								local w = d.Size.X.Scale * wide + d.Size.X.Offset
								local t = d.Size.Y.Scale * tall + d.Size.Y.Offset
								local x = d.Position.X.Scale * wide
									+ d.Position.X.Offset
									- d.AnchorPoint.X * w
								local y = d.Position.Y.Scale * tall
									+ d.Position.Y.Offset
									- d.AnchorPoint.Y * t
								local say = `{h.home.name}, {group}, {width}: {d.Name} {if d.Name
										== "Own"
									then d.Text
									else ""}`
								eq(
									x >= -1 and y >= -1 and x + w <= wide + 1 and y + t <= tall + 1,
									true,
									`{say} at {x}, {y}, {w} by {t} of {wide} by {tall}`
								)
								if d.Name == "Own" then
									eq(t >= 12 and w >= 6 * #d.Text, true, `{say}: room for the word`)
								end
							end
						end
					end
				end
			end
			-- and the studio's bed is where its plan draws the bed, the sofa left of the TV
			local plan = homes[1].plan
			local at = {}
			for _, p in HomeBuying.places(studio, plan, "spots", all) do
				at[p.id] = p
			end
			for _, set in plan.rooms[1].sets do
				if set.name == "Bed" then
					eq(math.abs(set.x - at.Bed.x) < 0.5 and math.abs(set.z - at.Bed.z) < 0.5, true, "the bed")
				end
			end
			eq(at.Sofa.x < 0 and at.TV.x > 0, true, "the sofa on the left, the TV on the right")
		end, true)
	end)

	test("home pages: My Homes: where they live, the way there, and moving back", function()
		bench.open(function()
			local p = owner(5000)
			eq(p.header.note, "Condo A2", "the tabs are about where they live")
			p.tap("My Homes")
			local mine, studio = p.need(`Own{A2}`), p.need(`Own{STUDIO}`)
			eq(mine.LayoutOrder < studio.LayoutOrder, true, "where they live first")
			says(p, "Free forever")
			eq(p.find("Live here", mine), nil, "they live there already")
			p.tap("Go there", mine)
			eq(p.directions, "Condo A2", "")
			p.tap("Stop directions")
			eq(p.directions, nil, "")
			p.tap("Decorate", p.need(`Own{STUDIO}`))
			eq(p.header.note, "Your studio", "")
			p.tap("My Homes")
			p.tap("Live here")
			eq(p.lastSent(), `HomeDeal Live \{home={STUDIO}}`, "")
			eq(p.data.Homes.Current, STUDIO, "")

			local lost = owner(5000, { noWay = true })
			lost.tap("My Homes")
			eq(lost.find("Go there"), nil, "no button without a way there")
		end, true)
	end)

	------------------------------------------------------------------------------------------------
	-- Mr. Lockwood
	------------------------------------------------------------------------------------------------

	test("home pages: his call says what homes start at, and is answered once", function()
		bench.open(function()
			local p = phone(24300)
			p.fire("HomeCall", { group = "Condo", from = 20000, seconds = 20 })
			says(p, "INCOMING CALL")
			says(p, "Condos from $20,000")
			says(p, "You have $24,300")
			p.tap("Button", p.need("Visit"))
			eq(p.call, nil, "")
			eq(p.lastSent(), "HomeDeal Answer {answer=Visit group=Condo}", "")
			eq(p.directions, Realty.COMPANY, "the way to his desk")
			eq(p.keptUp, true, "the phone stays up a moment")

			local q = phone(24300)
			q.fire("HomeCall", { group = "Condo", from = 20000, seconds = 20 })
			q.tap("Button", q.need("NotNow"))
			eq(q.lastSent(), "HomeDeal Answer {answer=NotNow group=Condo}", "")
			eq(q.directions, nil, "")

			local over = phone(24300)
			over.fire("HomeCall", { group = "Condo", from = 20000, seconds = 20 })
			over.fire("HomeCall", nil)
			eq(over.call, nil, "it stops by itself")
			eq(
				table.concat(over.sent, "; "),
				HEARD,
				"the server knows it rang, and nothing is answered for them"
			)

			local busy = phone(24300)
			busy.busy = true -- a customer is on the line, or they're driving
			busy.fire("HomeCall", { group = "Condo", from = 20000, seconds = 20 })
			eq(busy.call, nil, "")
			eq(#busy.sent, 0, "never heard, so it doesn't count")

			local odd = phone(24300)
			for _, raw in { 5, "Condo", {}, { group = "Castle", from = 1 }, { group = "Condo" } } :: { any } do
				odd.fire("HomeCall", raw)
				eq(odd.call, nil, "not a call")
			end
		end, true)
	end)

	test(
		"home pages: his call waits for the drive to end, and counts only once it's on the screen",
		function()
			bench.open(function()
				local ring = { group = "Condo", from = 20000, seconds = 20 }
				local p = phone(24300)
				p.fire("HomeCall", ring)
				p.drive(true)
				eq(p.call, nil, "he goes off the screen")
				eq(table.concat(p.sent, "; "), HEARD, "and nothing is answered for them")
				p.drive(false)
				says(p, "Condos from $20,000", "back, as he's still ringing")
				eq(#p.sent, 1, "heard once")
				p.tap("Button", p.need("NotNow"))
				p.drive(true)
				p.drive(false)
				eq(p.call, nil, "answered: he doesn't ring again")
				eq(#p.sent, 2, "")

				local start = phone(24300)
				start.drive(true)
				start.fire("HomeCall", ring)
				eq(start.call, nil, "not at the wheel")
				eq(#start.sent, 0, "")
				start.drive(false)
				says(start, "INCOMING CALL", "but once they've parked")
				eq(start.lastSent(), HEARD, "and only now it counts")

				local late = phone(24300)
				late.drive(true)
				late.fire("HomeCall", ring)
				late.fire("HomeCall", nil)
				late.drive(false)
				eq(late.call, nil, "he has rung off")
				eq(#late.sent, 0, "a call they never heard")
			end, true)
		end
	)

	-- The phone's own side of it, from PhoneController's words: who has the screen, and who lowers the phone.
	test(
		"home pages: his call gives way to a customer and the wheel, and never outlives the phone",
		function()
			local source = require("@lune/fs").readFile("src/client/Controllers/PhoneController.luau")
			local function part(from: string, to: string): string
				local a = source:find(from, 1, true)
				assert(a, `no "{from}"`)
				local _, b = source:find(to, a, true)
				assert(b, `no end of "{from}"`)
				return source:sub(a, b)
			end
			local shown =
				"\tring.autoOpened = not state.open\n\tif not state.open and not driving() then\n\t\tsetOpen(true, true)"
			eq(source:find(shown, 1, true) ~= nil, true, "a customer's call raises the phone as below")
			local code = table.concat({
				"local drawOtherCall, toggleVibrate = function() end, nil",
				part("toggleVibrate = function()\n", "\nend\n"),
				part("local function setOpen(", "\nend\n"),
				part("local function lowerAfterCall()", "\nend\n"),
				part("local function putOtherCallAway(", "\nend\n"),
				part("local function driving(): boolean", "\nend\n"),
				"local function showCall(call)\n\tring.id = call.id\n"
					.. shown
					.. "\n\tend\n\tif not vibrate then\n\t\tui.ringtone:Play()\n\tend\nend",
				part("local function hideCall()", "\nend\n"),
				part("local function respond(", "\nend\n"),
				part("local CALL_FIRST_TAP = ", "\nend\n"), -- (and callComesUp)
				part("local function setCalls(", "\nend\n"),
				part("type CallPage =", "\n"),
				part("local function overCall(", "\nend\n"),
				part('player:GetAttributeChangedSignal("DrivingRole"):Connect(function()', "\n\tend)\n"),
				"return { over = overCall, calls = setCalls, open = setOpen, respond = respond, vibrate = toggleVibrate }",
			}, "\n")
			local function handset(open: boolean?): any
				local p: any = { gone = 0, attributes = {}, heard = {}, now = 0, later = {} }
				local state = { open = open == true, auto = false }
				local ring = { id = nil, autoOpened = false }
				local function view()
					return { Visible = false }
				end
				local sound: any = { SoundId = "ring" }
				function sound.Play()
					p.sound = true
				end
				function sound.Stop()
					p.sound = false
				end
				local ui: any = {
					gui = {},
					holder = {},
					peekButton = {},
					keyHint = {},
					otherView = view(),
					callView = view(),
					callHold = view(),
					driveCall = view(),
					ringtone = sound,
					body = {},
				}
				local function nothing() end
				local env: any = {
					applyScreen = nothing,
					positions = nothing,
					refreshRingMode = nothing,
					showToast = nothing,
					openApp = nothing,
					HomeApp = { phoneMoved = nothing },
					Net = {
						event = function()
							return { FireServer = nothing }
						end,
					},
					TweenService = {
						Create = function()
							return { Play = nothing, Cancel = nothing }
						end,
					},
					state = state,
					ring = ring,
					ui = ui,
					calls = {},
					vibrate = false,
					holdToasts = function(held)
						p.held = held
					end,
					fit = function()
						ui.otherCall.page = { Destroy = function() end }
					end,
					refreshCallBadge = function() end,
					markCallsSeen = function() end,
					renderApp = function() end,
					UDim2 = { new = function() end },
					os = {
						clock = function()
							return p.now
						end,
					},
					task = {
						spawn = function() end,
						delay = function(seconds, fn)
							table.insert(p.later, { at = p.now + seconds, fn = fn })
						end,
					},
					player = {
						GetAttribute = function(_, name)
							return p.attributes[name]
						end,
						GetAttributeChangedSignal = function(_, name)
							return {
								Connect = function(_, fn)
									p.heard[name] = fn
								end,
							}
						end,
					},
				}
				p.state, p.ring, p.ui = state, ring, ui
				local made = require("@lune/luau").load(code, { environment = env })()
				function p.lockwood(mine: boolean?)
					return made.over(function() end, mine == true, function()
						p.gone += 1
					end)
				end
				function p.customer(id: string?)
					made.calls({ ringing = if id then { id = id } else nil })
				end
				function p.set(name: string, value: any)
					p.attributes[name] = value
					if p.heard[name] then
						p.heard[name]()
					end
				end
				p.raise, p.respond, p.vibrate = made.open, made.respond, made.vibrate
				-- is the phone's screen still taking no taps, this long after?
				function p.covered(seconds: number): boolean
					p.now += seconds
					for i = #p.later, 1, -1 do
						if p.later[i].at <= p.now + 1e-6 then
							table.remove(p.later, i).fn()
						end
					end
					return ui.callHold.Visible
				end
				return p
			end

			local a = handset()
			a.lockwood()
			eq(a.state.open, true, "his call raises the phone")
			a.set("DrivingRole", "Driver")
			eq(a.ui.otherCall, nil, "at the wheel he goes")
			eq(a.state.open, false, "and the phone with him, off the steering")
			eq(a.sound, false, "quiet")
			eq(a.held, false, "messages show again")
			eq(a.gone, 1, "the Home app is told")
			eq(a.lockwood(), nil, "and he doesn't come up while they drive")

			local up = handset(true)
			up.lockwood()
			up.set("DrivingRole", "Driver")
			eq(up.state.open, true, "a phone they raised themselves is theirs to lower")

			local both = handset()
			both.lockwood()
			both.customer("c1")
			eq(both.ui.otherCall, nil, "a customer's call takes his place")
			eq(both.ring.id, "c1", "")
			eq(both.gone, 1, "")
			eq(both.state.open, true, "the phone stays up for it")
			both.set("DrivingRole", "Driver")
			eq(both.state.open, false, "and goes down for the strip: a call raised it")
			both.set("DrivingRole", nil)
			eq(both.state.open, true, "back up for the call")
			both.customer(nil)
			eq(both.state.open, false, "and down after it")

			local theirs = handset(true)
			theirs.lockwood()
			theirs.customer("c1")
			eq(theirs.ring.autoOpened, false, "raised by hand: still theirs")
			theirs.customer(nil)
			eq(theirs.state.open, true, "")

			local bike = handset()
			bike.set("Riding", true)
			eq(bike.lockwood(), nil, "not on a bike")
			eq(bike.state.open, false, "")
			bike.set("Riding", nil)
			eq(bike.lockwood() ~= nil, true, "but after it")
			bike.set("Riding", true)
			eq(bike.gone, 0, "one that's up stays up, as a customer's does")
			local rang = handset(true)
			rang.set("Riding", true)
			eq(rang.lockwood(true) ~= nil, true, "ringing him from a bike is their own choice")

			-- the player rang him, then a customer rings: answered, declined, or rung out
			for _, how in { "Accept", "Decline", "rings out" } do
				local mine = handset(true)
				mine.lockwood(true)
				eq(mine.sound, nil, "no ringtone for a call they made")
				mine.customer("c1")
				eq(
					`{mine.ui.otherCall} {mine.gone} {mine.sound}`,
					"nil 1 true",
					`{how}: his call is over, theirs rings`
				)
				if how == "rings out" then
					mine.customer(nil)
				else
					mine.respond(how)
				end
				eq(mine.state.open, how ~= "Accept", `{how}: the phone as after any call`)
				eq(`{mine.sound} {mine.held}`, "false false", `{how}: quiet, and messages show`)
				mine.customer(nil)
				mine.raise(true)
				eq(mine.lockwood(true) ~= nil, true, `{how}: and they can ring him again`)
			end

			-- the player rang him, then puts the phone down: nothing else would end it
			local down = handset(true)
			down.lockwood(true)
			down.raise(false)
			eq(
				`{down.ui.otherCall} {down.gone} {down.held}`,
				"nil 1 false",
				"it's over, and nothing waits for it"
			)
			down.raise(true)
			eq(down.lockwood(true) ~= nil, true, "and they can ring him again")
			local kept = handset()
			kept.lockwood()
			kept.raise(false)
			eq(kept.gone, 0, "his own call goes on ringing, as a customer's does")
			kept.set("DrivingRole", "Driver")
			eq(`{kept.gone} {kept.state.open} {kept.sound}`, "1 false false", "until they drive")

			-- the bell on his screen
			local bell = handset()
			bell.lockwood()
			eq(bell.sound, true, "")
			bell.vibrate()
			eq(bell.sound, false, "vibrate stops it")
			bell.vibrate()
			eq(bell.sound, true, "and the ringer brings it back")
			local quiet = handset(true)
			quiet.lockwood(true)
			quiet.vibrate()
			quiet.vibrate()
			eq(quiet.sound, false, "never for a call they made")

			-- (QA, 2026-12-31) a call that comes up under a finger: no taps for its first moment, whoever rings and
			-- whether the phone was up or down; half a second at most (Executive Development)
			for _, was in { false, true } do
				for who, rings in { customer = "customer", lockwood = "lockwood" } do
					local new = handset(was)
					eq(new.covered(1), false, "no call: the phone takes its taps")
					new[rings](if who == "customer" then "c1" else nil)
					eq(new.ui.callHold.Visible, true, `{who}: his first moment`)
					eq(new.covered(0.45), true, `{who}: a tap already on its way`)
					eq(new.covered(0.05), false, `{who}: then it can be answered`)
					eq(new.state.open, true, `{who}: still ringing`)
				end
			end
			local again = handset()
			again.customer("c1")
			again.covered(0.4)
			again.customer("c1") -- (the server sends the same call again: a new badge, say)
			eq(again.covered(0.1), false, "the same call doesn't start it again")
			again.customer("c2")
			eq(again.covered(0.3), true, "another one does")
			again.customer("c3")
			eq(again.covered(0.3), true, "and an older one's end doesn't end it early")
			eq(again.covered(0.2), false, "")
			-- it ends during the moment: a missed call, as ever
			local gone = handset()
			gone.customer("c1")
			gone.covered(0.2)
			gone.customer(nil)
			eq(`{gone.state.open} {gone.ring.id} {gone.sound}`, "false nil false", "away again, and quiet")
			eq(gone.covered(0.3), false, "and the phone is as it was")
			-- getting out at the wheel with a call ringing brings the phone up
			local out = handset()
			out.set("DrivingRole", "Driver")
			out.customer("c1")
			eq(out.covered(2), false, "the strip over the road has rung a while")
			out.set("DrivingRole", nil)
			eq(
				`{out.state.open} {out.covered(0.3)}`,
				"true true",
				"the phone comes up for it: its first moment"
			)
			eq(out.covered(0.2), false, "")
		end
	)

	test("home pages: a home with a look isn't called plain", function()
		bench.open(function()
			local p = owner(5000)
			p.app.open("looks", A2)
			p.settle()
			says(p, "Keep it plain")
			p.data.Homes.Interiors = p.data.Homes.Interiors or {}
			p.data.Homes.Interiors[A2] = { Look = "ModernComfort", Changes = {} }
			p.server.home.send(p.server.me)
			p.catchUp()
			p.app.open("looks", A2)
			p.settle()
			says(p, "Keep it as it is")
			never(p, "Keep it plain")
		end, true)
	end)

	test("home pages: after his call the player can ring him from Find a Home", function()
		bench.open(function()
			local p = phone(24300)
			p.data.Homes.Calls = { Condo = { answer = "NotNow", rings = 1, at = 0 } }
			p.tap("My Homes")
			p.tap("Find a Home")
			p.tap("Call Mr. Lockwood")
			says(p, "ON THE LINE")
			local asked = #p.sent
			p.tap("Button", p.need("NotNow"))
			eq(#p.sent, asked, "a changed mind isn't an answer: his number stays")
			p.tap("Call Mr. Lockwood")
			p.drive(true)
			eq(p.call, nil, "the phone took it off the screen")
			p.drive(false)
			eq(p.call, nil, "a call they made doesn't come back by itself")
			p.tap("Call Mr. Lockwood")
			says(p, "ON THE LINE", "but they can ring again")
			p.tap("Button", p.need("NotNow"))
			eq(#p.sent, asked, "")
			p.need("Call Mr. Lockwood")
		end, true)
	end)

	test("home pages: the desks at Lakewalk Realty open the phone at the right page", function()
		bench.open(function()
			local p = owner(60000)
			p.open = false
			p.pages.open("find")
			eq(p.header.title, "Find a Home", "")
			p.pages.open("home", A3)
			eq(p.header.title, "Condo A3", "")
			eq(p.back(), true, "")
			eq(p.header.title, "Find a Home", "")
			p.pages.open("designer", A2)
			says(p, "Ms. Costa")
			-- her desk needn't say which home: the bought one they live in, or their newest
			local function about(): string?
				p.pages.open("designer")
				p.tap("Later")
				return p.header.note
			end
			eq(about(), "Condo A2", "the one they live in")
			p.data.Homes.Owned[A3] = { boughtAt = 5, price = 20000, currency = "Cash", level = 16 }
			p.data.Homes.Owned[A4] = { boughtAt = 9, price = 20000, currency = "Cash", level = 16 }
			p.server.home.send(p.server.me)
			p.catchUp()
			eq(about(), "Condo A2", "still that one")
			p.data.Homes.Current = STUDIO
			p.server.home.send(p.server.me)
			p.catchUp()
			eq(about(), "Condo A4", "they live in the studio: the newest")
			p.data.Homes.Current = A2
			p.server.home.send(p.server.me)
			p.catchUp()
			p.pages.open("mine")
			says(p, "You live here")
			p.pages.open("rooms", STUDIO)
			eq(p.header.note, "Your studio", "")
			p.start()
			eq(p.header.note, "Condo A2", "opened from the home screen it's about where they live")
			eq(p.back(), false, "nothing to go back to")
			local renter = phone(1000)
			renter.pages.open("designer")
			eq(renter.header.title, "Find a Home", "nothing bought: a home first")
		end, true)
	end)

	test("home pages: Shopping hears which pieces the home they live in has no place for", function()
		bench.closed(function()
			eq(phone(1000).atHome, nil, "only while homes are for sale")
		end)
		bench.open(function()
			local studio, condo = phone(1000).atHome, owner(1000)
			local plan = Homes.get(A2)
			for _, item in Items.LIST do
				if item.category == "Furniture" then
					eq(studio.without(item), nil, `the studio has a place for {item.id}`)
					local places = #HomeLayout.placesFor(plan, item)
					eq(condo.atHome.without(item), if places > 0 then nil else "Condo A2", item.id)
				end
			end
			eq(condo.atHome.without(Items.get("UrbanLivingSofa")), nil, "a sofa has one")
			eq(condo.atHome.without(Items.get("UrbanLivingCoffeeTable")), "Condo A2", "a coffee table hasn't")
			-- the preview: a piece without a place shows nothing and says nothing; the other names the home
			local before = condo.toast()
			condo.atHome.preview("UrbanLivingCoffeeTable")
			eq(condo.toast(), before, "nothing to show")
			condo.atHome.preview("UrbanLivingSofa")
			eq(condo.toast(), "Previewing in Condo A2 for a minute: head home to see it", "")
			eq(#condo.pieces, 1, "only the sofa was shown")
			-- standing in it, the phone goes away so it can be seen
			condo.standing = A2
			condo.atHome.preview("UrbanLivingTV")
			eq(condo.toast(), "Previewing it in your home for a minute", "")
			local home = phone(1000)
			home.atHome.preview("UrbanLivingCoffeeTable")
			eq(home.toast(), "Previewing in your studio for a minute: head home to see it", "as today")
		end, true)
	end)

	------------------------------------------------------------------------------------------------
	-- Sizes
	------------------------------------------------------------------------------------------------

	test("home pages: on every size of phone the buttons are tall enough and beside the rail", function()
		bench.open(function()
			for _, shape in SHAPES do
				local p = phone(24300, { width = shape[2], height = shape[3], left = shape[4] })
				local function check(where: string)
					for _, d in p.view:GetDescendants() do
						if d:IsA("TextButton") and p.taps[d] and d.Name ~= "Sheet" then
							local tall = d.Size.Y.Offset
							if d.AutomaticSize == roblox.Enum.AutomaticSize.None and d.Size.Y.Scale == 0 then
								local plan = string.match(d.Name, "^Number")
									or d:FindFirstAncestor("PlacesPlan")
								eq(tall >= 36 or plan ~= nil, true, `{shape[1]}, {where}: {d.Name} is {tall}`)
							end
						end
					end
				end
				check("rooms")
				p.tap("My Homes")
				check("my homes")
				p.tap("Find a Home")
				check("find")
				p.tap("Condo A2")
				check("one home")
				p.tap("Buy")
				p.tap("Buy this home")
				local panel = p.need("Sheet"):FindFirstChild("Panel")
				eq(panel.Position.X.Offset, shape[4] or 0, `{shape[1]}: the question beside the rail`)
				check("sure")
				p.tap("Yes, buy it")
				design(p)
				check("looks")
				p.need("Later")
				p.need("Keep it plain")
				if shape[4] and shape[2] >= 330 then
					eq(p.need("Keep it plain"):FindFirstAncestor("Body"), nil, `{shape[1]}: always in view`)
				end
			end
		end, true)
	end)

	test("home pages: the phone turned round is laid out again, on the same page", function()
		bench.open(function()
			local p = phone(24300, { width = 376, height = 227, left = 96 })
			p.tap("My Homes")
			p.tap("Find a Home")
			p.tap("Condo A2")
			local drawn = p.renders
			p.shape(248, 334)
			p.pages.refit()
			eq(p.renders, drawn + 1, "once")
			eq(p.header.title, "Condo A2", "")
			p.pages.refit()
			eq(p.renders, drawn + 1, "and not again")
		end, true)
	end)

	test(
		"home bars: clear of the stick and the jump button, and a long name keeps all its letters",
		function()
			for _, s in { { 568, 262 }, { 667, 317 }, { 852, 335 }, { 932, 372 }, { 1024, 700 } } do
				local screen = { width = s[1], height = s[2], touch = true }
				local at = HomeBars.bar(screen)
				eq(at.left >= 112 and at.right >= 96, true, `{s[1]}`)
				eq(screen.width - at.left - at.right >= 300, true, `{s[1]}: room for its buttons`)
				local panel = HomeBars.panel(screen)
				eq(panel.height <= screen.height - 8, true, `{s[1]}: the panel fits`)
				eq(
					screen.width - panel.right - panel.width >= 290,
					true,
					`{s[1]}: the room and the stick beside it`
				)
			end
			bench.open(function()
				local p = phone(24300, { screen = { width = 568, height = 262 } })
				buyA2(p)
				design(p)
				p.standing = A2
				p.tap("Natural Retreat")
				local title = p.need("LookBar"):FindFirstChild("Title", true)
				eq(title.TextWrapped, true, "on two lines")
				eq(title.Size.Y.Offset, 36, "")
				p.need("Keep")
				says(p, "Keep · $450", "the price on its button")
			end, true)
		end
	)

	------------------------------------------------------------------------------------------------
	-- The sums
	------------------------------------------------------------------------------------------------

	test("home buying sums: fits, money and furniture in words", function()
		eq(HomeBuying.fit(0, 0), nil, "")
		eq(HomeBuying.fit(1, 1), "Your piece fits here", "")
		eq(HomeBuying.fit(0, 1), "Your piece has no place here", "")
		eq(HomeBuying.fit(2, 2), "Both your pieces fit here", "")
		eq(HomeBuying.fit(3, 3), "All 3 of your pieces fit here", "")
		eq(HomeBuying.fit(1, 5), "1 of your 5 fits here", "")
		eq(HomeBuying.fit(4, 5), "4 of your 5 fit here", "")
		eq(HomeBuying.fit(0, 3), "None of your 3 pieces fit here", "")
		eq(HomeBuying.need(16300, 20000), "You need $3,700 more", "")
		local s = HomeBuying.sum(45000, 31500, { id = A2, name = "Condo A2", value = 20000 })
		eq(s.pay, 25000, "")
		eq(s.left, 6500, "")
		eq(s.enough, true, "")
		eq(HomeBuying.sum(45000, 31500, nil).enough, false, "")
		-- a trade-in worth as much as the home isn't offered: it would hand out cash
		local market = HomeBuying.market({
			trade = {
				{ id = A2, name = "Condo A2", value = 20000 },
				{ id = A4, name = "Condo A4", value = 24000 },
			},
		})
		eq(#HomeBuying.trades(market, 20000), 0, "")
		eq(#HomeBuying.trades(market, 22000), 1, "")
		eq(#HomeBuying.trades(market, 45000), 2, "")
	end)

	test("home buying sums: whatever the server sends, the page has something it can show", function()
		for _, raw in
			{ {}, { homes = 5, later = "x", trade = { 1 }, missing = { {} }, lockwood = 3 } } :: { any }
		do
			local m = HomeBuying.market(raw)
			eq(type(m.homes), "table", "")
			eq(#m.homes, 0, "")
			eq(#HomeBuying.trades(m, 1000), 0, "")
			eq(type(HomeBuying.furniture(m)), "string", "")
		end
		for _, raw in { nil, 5, { x = 1 }, { [A2] = { spots = 3, changes = "x" } } } :: { any } do
			eq(type(HomeBuying.homes(raw)), "table", "")
		end
	end)

	test("realty: the people, the words and the kinds are all there", function()
		for _, who in { Realty.AGENT, Realty.DESIGNER } do
			eq(#who.name > 0 and #who.id > 0 and #who.portrait > 0, true, who.name)
		end
		for _, group in Homes.GROUPS do
			local kind = Realty.kind(group)
			eq(kind ~= nil and #kind.plural > 0 and #kind.call > 0, true, group)
		end
		eq(Interiors.price("Walls"), 50, "")
		eq(Interiors.price("Floor"), 100, "")
	end)
end
