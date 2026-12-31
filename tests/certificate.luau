-- The certificate for passing a course (Department 12; docs/gameplay/CERTIFICATE_PROMPT.md): what's on it, that
-- it fits every phone, when it comes up and what it steps aside for, and the way to it from Skills.
-- Run by tests/run.luau, which hands over `test` and `eq`.

local fs = require("@lune/fs")

local CertificateLayout = require("../src/shared/Util/CertificateLayout")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")
local Training = require("../src/shared/Config/Training")
local screen = require("./certificatescreen")

-- The screen inside Roblox's top bar and the safe area.
local SCREENS = {
	{ "iPhone 7, sideways", 667, 317 },
	{ "iPhone 7, upright", 375, 609 },
	{ "iPhone 17 Pro, sideways", 749, 323 },
	{ "iPhone 17 Pro, upright", 402, 758 },
	{ "smallest, sideways", 568, 262 },
	{ "smallest, upright", 320, 510 },
	{ "tablet", 1180, 762 },
	{ "computer", 1280, 662 },
	{ "a big computer", 2560, 1382 },
}
local ROUND = 0.004 -- places are whole pixels
-- (Roblox: a display name is 20 letters at most)
local NAMES = { "Jordan Rivera", "Bo", "WWWWWWWWWWWWWWWWWWWW", "MaximilianTheBuilder" }

return function(T: { test: any, eq: any })
	local test, eq = T.test, T.eq

	test(
		"certificate: it fits every screen, and its words stay on the paper and clear of the seal",
		function()
			eq(CertificateLayout.LEAST, PhoneLayout.TEXT.Min, "the phone's smallest text")
			for _, at in SCREENS do
				local where, width, height = at[1] :: string, at[2] :: number, at[3] :: number
				local fit = CertificateLayout.fit(width, height)
				eq(
					fit.card.w + 8 <= width and fit.card.h + 8 <= height,
					true,
					`{where}: the card's on the screen`
				)
				eq(math.abs(fit.paper.w / fit.paper.h - 1.5) < 0.01, true, `{where}: the picture's own shape`)
				eq(
					fit.foot <= fit.paper.w and CertificateLayout.FOOT >= 44,
					true,
					`{where}: a button for a finger`
				)
				for i, name in NAMES do
					-- (the widest day there is, with the others)
					local day = if i == 1 then "December 26, 2026" else "September 28, 2026"
					local s = screen({ width = width, height = height, name = name, day = day })
					s.start()
					s.passed()
					s.pass(1)
					eq(s.up(), true, `{where}: it's up`)
					local short = day:gsub("^(%a%a%a)%a*", "%1")
					local said = s.find("Day").Text
					local small = where:find("smallest", 1, true) ~= nil
					eq(said == day or (small and said == short), true, `{where}: the day ({said})`)
					local rows = {}
					for line in CertificateLayout.LINES do
						local label = s.find(line)
						local x, w = label.Position.X.Offset / fit.paper.w, label.Size.X.Offset / fit.paper.w
						-- the words themselves, in the middle of their box
						local h = label.TextSize / fit.paper.h
						local y = (label.Position.Y.Offset + label.Size.Y.Offset / 2) / fit.paper.h - h / 2
						local say = `{where}, {name}: {line}`
						eq(
							label.Size.Y.Offset >= label.TextSize * 1.25,
							true,
							`{say}: room for the letters' tails`
						)
						eq(label.TextSize >= 12, true, `{say} can be read ({label.TextSize})`)
						local wide = s.measure(label.Text, label.TextSize, label.Font)
						eq(wide <= label.Size.X.Offset, true, `{say} fits ({wide} of {label.Size.X.Offset})`)
						-- the picture's free paper (docs/gameplay/CERTIFICATE_PROMPT.md)
						local seal = y + h > 0.655
						if seal then
							local half = wide / fit.paper.w / 2
							local middle = x + w / 2
							eq(
								middle - half >= 0.075 and middle + half <= 0.925,
								true,
								`{say}: inside the border`
							)
							eq(middle + half <= 0.41 or middle - half >= 0.59, true, `{say}: beside the seal`)
							eq(y >= 0.655 and y + h <= 0.9, true, `{say}: over the border's foot`)
						else
							eq(
								x >= 0.1 - ROUND and x + w <= 0.9 + ROUND and y >= 0.09 and y + h <= 0.64,
								true,
								`{say}: on the free paper`
							)
						end
						table.insert(rows, { line = line, x = x, y = y, w = w, h = h })
					end
					for i, a in rows do
						for j = i + 1, #rows do
							local b = rows[j]
							local apart = a.x + a.w <= b.x
								or b.x + b.w <= a.x
								or a.y + a.h <= b.y
								or b.y + b.h <= a.y
							eq(apart, true, `{where}, {name}: {a.line} and {b.line} don't touch`)
						end
					end
				end
			end
			-- the name is the largest of them, on the phones too
			for _, at in SCREENS do
				local s = screen({ width = at[2], height = at[3] })
				s.start()
				s.passed()
				s.pass(1)
				for line in CertificateLayout.LINES do
					eq(
						line == "Name" or s.find(line).TextSize < s.find("Name").TextSize,
						true,
						`{at[1]}: {line} is smaller`
					)
				end
			end
		end
	)

	test("certificate: only the approved words are on it, from the course's own settings", function()
		local s = screen()
		s.start()
		s.passed()
		s.pass(1)
		local words = "Certificate of Completion | Transportation & Logistics Academy | Jordan Rivera | "
			.. "Certified Forklift Operator | December 26, 2026 | Mrs. Ingram | T&L Academy"
		eq(s.words(), `{words} | +250 XP | Continue`, "just passed")
		eq(s.find("Picture").Image, Training.byId.ForkliftOperator.certificate.picture, "on Julie's paper")
		eq(s.asked[1], s.find("Picture").Image, "asked for ahead of time")
		-- a player who passed before there was one: no XP
		s = screen()
		s.start()
		s.earlier()
		s.pass(1)
		eq(s.words(), `{words} | Continue`, "on the next visit")
		eq(s.find("Go").Size.X.Scale, 1, "the button has the row")
		-- a course with no picture yet
		local paper = Training.byId.ForkliftOperator.certificate
		local picture = paper.picture
		paper.picture = ""
		s = screen()
		s.start()
		s.passed()
		s.pass(0.2)
		local plain = s.up() and s.find("Picture") == nil and s.find("Plain") ~= nil and #s.asked == 0
		paper.picture = picture
		eq(plain, true, "plain paper, at once")
		-- credited with no day (as Skills allows)
		s = screen()
		s.start()
		s.earlier(true)
		s.pass(1)
		eq(s.find("Day"), nil, "no day")
		eq(s.find("UnderDay"), nil, "and no line for it")
		local signed, office = CertificateLayout.signed("Mr. Boone")
		eq(`{signed}/{office}`, "Mr. Boone/", "a signature alone")
	end)

	test("certificate: it opens once, and the server hears of it when the player closes it", function()
		local s = screen()
		s.start()
		s.pass(1)
		eq(s.up(), false, "nothing to show")
		eq(s.controller.IsDue(), false, "nothing due")
		s.passed()
		s.pass(0.5)
		eq(s.up(), true, "the last stage passed")
		eq(s.controller.IsDue() and s.controller.IsUp(), true, "a level-up card waits")
		eq(
			`{s.chimes} {s.entrances} {#s.sent}`,
			"1 1 0",
			"one chime, one entrance, nothing sent for opening it"
		)
		-- the same one comes with every view until it's been seen: a new level, a forklift that's free
		for _ = 1, 3 do
			s.passed()
			s.pass(0.5)
		end
		eq(`{s.up()} {s.chimes} {s.entrances} {#s.sent}`, "true 1 1 0", "it doesn't start over")
		s.tap(s.find("Go"))
		eq(
			`{s.up()} {table.concat(s.sent, ", ")}`,
			"false TrainingAction Seen ForkliftOperator",
			"closed: seen"
		)
		eq(s.controller.IsDue(), false, "the level-up card can come")
		-- a view that was already on its way
		s.save.CertificatesSeen = {}
		s.passed()
		s.pass(2)
		eq(s.up(), false, "it stays closed")
		s.earlier(nil, true)
		s.pass(1)
		eq(`{s.up()} {#s.sent}`, "false 1", "told once")
		-- the course taken again while it's up: the server says nothing's due, and it goes without "Seen"
		s = screen()
		s.start()
		s.passed()
		s.pass(1)
		s.onCourse(1)
		s.pass(0.5)
		eq(`{s.up()} {#s.sent}`, "false 0", "on the course again")
		s.passed()
		s.pass(0.5)
		eq(`{s.up()} {s.chimes}`, "true 1", "back after it")
	end)

	test(
		"certificate: it waits for what's going on, and steps aside for a call, the phone and a drive",
		function()
			local covers: { { any } } = {
				{
					"a ringing call",
					function(s, on)
						s.ringing = on
					end,
				},
				{
					"an open phone",
					function(s, on)
						s.phoneOpen = on
					end,
				},
				{
					"a drive",
					function(s, on)
						s.role = if on then "Driver" else nil
					end,
				},
				{
					"a ride",
					function(s, on)
						s.riding = on
					end,
				},
				{
					"a level-up card that's up",
					function(s, on)
						s.levelCard.Enabled = on
					end,
				},
			}
			for _, cover in covers do
				local s = screen()
				s.start()
				cover[2](s, true)
				s.passed()
				s.pass(8)
				eq(`{s.up()} {s.chimes}`, "false 0", `{cover[1]}: it waits`)
				eq(s.controller.IsDue(), true, `{cover[1]}: still due`)
				cover[2](s, false)
				s.pass(0.3)
				eq(`{s.up()} {s.chimes}`, "true 1", `{cover[1]}: then it's up`)
				cover[2](s, true)
				s.pass(0.2)
				eq(s.up(), false, `{cover[1]}: it steps aside`)
				s.pass(12)
				cover[2](s, false)
				s.pass(0.2)
				eq(`{s.up()} {s.chimes} {s.entrances} {#s.sent}`, "true 1 1 0", `{cover[1]}: back as it was`)
				s.pass(1) -- (tests/cardtaps.luau: just back, it takes no taps)
				s.tap(s.find("Go"))
				eq(#s.sent, 1, `{cover[1]}: seen when closed`)
			end
			-- a computer's phone stands at the side
			local s = screen({ touch = false, width = 1280, height = 662 })
			s.start()
			s.phoneOpen = true
			s.passed()
			s.pass(1)
			eq(s.up(), true, "beside a computer's phone")
			s.phoneFull = true
			s.pass(0.2)
			eq(s.up(), false, "not under a full one")
			-- a call that ended in a job: it was up already, so it comes back to be closed
			s = screen()
			s.start()
			s.passed()
			s.pass(1)
			s.ringing = true
			s.pass(3)
			s.ringing = false
			s.server("JobUpdate", { callId = "a" })
			s.pass(0.3)
			eq(s.up(), true, "back after the call that was answered")
		end
	)

	test("certificate: a new one waits for the job, the run and their reward cards", function()
		local s = screen()
		s.start()
		s.server("JobUpdate", { callId = "a" })
		s.passed()
		s.pass(5)
		eq(s.up(), false, "on a job")
		s.server("JobReward", {})
		s.server("JobUpdate", nil)
		s.pass(4)
		eq(s.up(), false, "the job's own card first")
		s.pass(0.8)
		eq(s.up(), true, "then the certificate")
		s = screen()
		s.start()
		s.events = { { id = "Run", me = { status = "Running" } } }
		s.earlier()
		s.pass(5)
		eq(s.up(), false, "on a run")
		s.events = { { id = "Run", me = { status = "Finished" } } }
		s.server("EventUpdate", "Reward", {})
		s.pass(5.5)
		eq(s.up(), false, "the run's own card first")
		s.pass(1)
		eq(s.up(), true, "then the certificate")
		-- its picture: asked for while the course is on, and three seconds are enough to wait
		s = screen({ slowPicture = 60 })
		s.start()
		s.onCourse(3)
		eq(#s.asked, 1, "asked for on the course")
		s.pass(1)
		s.passed()
		s.pass(1.5)
		eq(s.up(), false, "a moment for the picture")
		s.pass(1)
		eq(s.up(), true, "then the plain paper will do")
	end)

	test("certificate: Skills opens it again, over the phone", function()
		local s = screen()
		s.start()
		s.earlier(nil, true)
		s.phoneOpen, s.phoneFull = true, true
		s.pass(1)
		eq(s.up(), false, "not by itself")
		local page = s.skillsPage(228)
		local row = page.Credentials.ForkliftOperator
		eq(row.ClassName, "TextButton", "the credential can be tapped")
		eq(`{row.Text}{row.See.Text}`, "See your certificate  ›", "it says so")
		s.tap(row)
		eq(s.up(), true, "the certificate")
		eq(
			s.words():find("| Close", 1, true) ~= nil and s.words():find("XP", 1, true) == nil,
			true,
			"no XP again"
		)
		eq(s.gui.DisplayOrder > 10 and s.gui.Dim.Active, true, "over the phone, which takes no taps under it")
		eq(`{s.chimes} {s.controller.IsDue()}`, "0 false", "quietly")
		s.pass(3)
		s.tap(s.find("Go"))
		eq(`{s.up()} {#s.sent}`, "false 0", "closed, and nothing to tell the server")
		-- a call needs the phone, and a phone that goes down takes it along
		for _, why in { "ringing", "phoneOpen" } do
			s.tap(row)
			s.pass(0.2)
			eq(s.up(), true, "up")
			s[why] = why == "ringing"
			s.pass(0.2)
			eq(s.up(), false, `gone: {why}`)
			s.ringing, s.phoneOpen = false, true
			s.pass(1)
			eq(s.up(), false, "it doesn't come back by itself")
		end
		-- opened there while it's still to be shown: that's the once
		s.earlier()
		s.pass(1)
		s.tap(row)
		s.tap(s.find("Go"))
		eq(table.concat(s.sent, ", "), "TrainingAction Seen ForkliftOperator", "seen")
		s.phoneOpen = false
		s.pass(2)
		eq(s.up(), false, "not a second time")
		-- not held yet: a line as before
		s.save.Certified = {}
		s.send()
		local plain = s.skillsPage(228).Credentials.ForkliftOperator
		eq(`{plain.ClassName} {plain:FindFirstChild("See")}`, "Frame nil", "nothing to open")
		s.controller.Open("ForkliftOperator")
		eq(s.up(), false, "nor by asking")
	end)

	test("certificate: the screen turned while it's up, and the taps it takes", function()
		local s = screen()
		s.start()
		s.passed()
		s.pass(1)
		s.turn(375, 609)
		local fit = CertificateLayout.fit(375, 609)
		eq(s.find("Card").Size.X.Offset, fit.card.w, "as big as this way allows")
		eq(#s.gui:GetChildren(), 3, "one card, the dim and the chime")
		eq(`{s.up()} {s.chimes} {s.entrances}`, "true 1 1", "it doesn't start over")
		eq(s.find("Card").Active and not s.gui.Dim.Active, true, "the thumbstick is free round the card")
		eq(s.gui.DisplayOrder, 8, "where the level-up card is, under the phone")
		s.pass(1)
		s.tap(s.find("Go"))
		s.turn(667, 317)
		eq(s.up(), false, "closed is closed")
	end)

	test("certificate: the level-up card comes after it", function()
		local card = fs.readFile("src/client/Controllers/UnlockController.luau"):gsub("\r\n", "\n")
		eq(
			card:find("or CertificateController.IsDue()\n\tdo", 1, true) ~= nil,
			true,
			"it waits for one that's due"
		)
		eq(
			card:find("phoneInFront() or CertificateController.IsUp()", 1, true) ~= nil,
			true,
			"and is never on top of one"
		)
		local names = {}
		local order = fs.readFile("src/client/init.client.luau"):match("CONTROLLER_ORDER = (%b{})")
		for name in order:gsub("%-%-[^\n]*", ""):gmatch('"(%a+)"') do
			table.insert(names, name)
		end
		local at = table.find(names, "CertificateController") :: number
		eq(
			at > table.find(names, "TrainingController") and at > table.find(names, "PhoneController"),
			true,
			"its place"
		)
		eq(at < table.find(names, "UnlockController"), true, "before the level-up card")
		-- both words the server knows it by
		local rules = fs.readFile("src/server/Services/TrainingService.luau")
		eq(rules:find('"Seen"', 1, true) ~= nil, true, "the server listens for Seen")
	end)
end
