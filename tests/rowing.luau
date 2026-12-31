-- (Level 15) The row boats (Transportation & Logistics, 2026-12-28): how they move, the lake, the four courses, and
-- the server's own BoatService with a rower in it.
return function(given)
	local test, eq = given.test, given.eq
	local Boats = require("../src/shared/Config/Boats")
	local BoatDrive = require("../src/shared/Util/BoatDrive")
	local Rower = require("./rower")
	local LAKE, H = Boats.LAKE, Boats.HANDLING
	local function clear(x, z)
		return (BoatDrive.clearance(LAKE.shore, x, z))
	end
	local function near(a, b, by, what)
		eq(math.abs(a - b) <= by, true, `{what}: {a}, wanted {b}`)
	end

	test("the row boat: rows at 9, glides to a stop, turns on the spot, and backs up slower", function()
		local s = BoatDrive.new({ x = -112, z = -596, heading = 0 })
		local function go(row, steer, seconds, dt)
			for _ = 1, math.floor(seconds / dt + 0.5) do
				BoatDrive.step(H, s, { row = row, steer = steer }, LAKE, dt)
			end
		end
		go(1, 0, 3, 1 / 60)
		eq(s.speed, 9, "full speed in under 3 seconds (Julie's 9)")
		near(s.z, -596, 0.01, "straight on")
		local x = s.x
		go(0, 0, 8, 1 / 60)
		eq(s.speed == 0 and s.x - x > 8 and s.x - x < 16, true, `glides {s.x - x}`)
		x = s.x
		local heading = s.heading
		go(0, 1, 1.5, 1 / 60)
		near(s.x, x, 0.01, "on the spot")
		eq(s.heading > heading + 1, true, "+ turns right")
		go(0, 0, 3, 1 / 60)
		go(-1, 0, 3, 1 / 60)
		eq(s.speed, -4, "backward")
		-- the same rowing at 30 and at 60 frames a second ends up in the same place
		local ends = {}
		for _, dt in { 1 / 30, 1 / 60, 1 / 240 } do
			s = BoatDrive.new({ x = -130, z = -600, heading = 0 })
			go(1, 0, 2, dt)
			go(1, 0.5, 2, dt)
			table.insert(ends, { s.x, s.z })
		end
		near(ends[1][1], ends[3][1], 0.35, "30 frames")
		near(ends[1][2], ends[3][2], 0.35, "30 frames")
	end)

	test("the row boat's stick: up is straight on, up and to a side is still full speed, sideways only turns", function()
		local function stick(degrees, size)
			local a = math.rad(degrees)
			return BoatDrive.stick(math.sin(a) * (size or 1), math.cos(a) * (size or 1))
		end
		local row, steer = stick(0)
		eq(row > 0.999 and steer == 0, true, "up")
		row, steer = stick(4)
		eq(row > 0.999 and steer == 0, true, "a little off straight doesn't steer")
		row, steer = stick(45)
		eq(row > 0.999 and steer > 0.6, true, `up and right {steer}`)
		row, steer = stick(-45)
		eq(row > 0.999 and steer < -0.6, true, "up and left")
		row, steer = stick(90)
		eq(math.abs(row) < 0.01 and steer > 0.999, true, "right")
		row = stick(180)
		eq(row < -0.999, true, "down")
		row = stick(0, 0.5)
		eq(row > 0.3 and row < 0.6, true, "half way is slower")
		row, steer = stick(30, 0.1)
		eq(row == 0 and steer == 0, true, "a resting thumb does nothing")
	end)

	test("the lake: a boat rowed anywhere, any way, never touches the shore or the deck, and is never stuck", function()
		eq(LAKE.hard > Boats.SIZE.length / 2 and LAKE.soft > LAKE.hard, true, "more than half the boat")
		eq(clear(LAKE.start.x, LAKE.start.z) >= LAKE.hard, true, "the start is on the water")
		eq(clear(LAKE.deck.x, LAKE.deck.z) < 0, true, "the deck isn't")
		for k = 0, 47 do
			local s = BoatDrive.new({ x = -112, z = -596, heading = k * math.pi / 24 })
			local lowest = math.huge
			for i = 1, 60 * 20 do
				-- straight at the shore, then hard one way, the other, and backward
				local steer = if i < 600 then 0 elseif i < 800 then 1 elseif i < 1000 then -1 else 0.2
				BoatDrive.step(H, s, { row = if i < 1000 then 1 else -1, steer = steer }, LAKE, 1 / 60)
				lowest = math.min(lowest, clear(s.x, s.z))
			end
			eq(lowest >= LAKE.hard - 0.01, true, `at {k * 7.5} degrees it got to {lowest}`)
			-- and from there it can always row home
			for _ = 1, 60 * 45 do
				local off = (math.atan2(-596 - s.z, -112 - s.x) - s.heading + math.pi) % (2 * math.pi) - math.pi
				local row, steer = BoatDrive.stick(math.sin(math.clamp(off, -1.5, 1.5)), math.cos(math.clamp(off, -1.5, 1.5)))
				BoatDrive.step(H, s, { row = row, steer = steer }, LAKE, 1 / 60)
				if (s.x + 112) ^ 2 + (s.z + 596) ^ 2 < 16 then
					break
				end
			end
			eq((s.x + 112) ^ 2 + (s.z + 596) ^ 2 < 16, true, `back to the middle from {k * 7.5} degrees`)
		end
	end)

	test("the lake's edge turns a boat along the shore instead of stopping it", function()
		-- at the west shore, 40 degrees off it: still moving, and along it
		local s = BoatDrive.new({ x = -150, z = -590, heading = math.rad(140) })
		local slowest = math.huge
		for i = 1, 60 * 5 do
			BoatDrive.step(H, s, { row = 1, steer = 0 }, LAKE, 1 / 60)
			if i > 180 then
				slowest = math.min(slowest, s.speed)
			end
		end
		eq(slowest > 6, true, `never slower than {slowest}`)
		eq(math.abs(math.sin(s.heading)) > 0.9, true, "along it")
	end)

	test("the four courses: on the water, 9 clear of the shore and the deck, and 1 to 2 minutes (Julie, 2026-12-24)", function()
		eq(#Boats.BUOYS, 9)
		local ids = {}
		for i, b in Boats.BUOYS do
			eq(clear(b.x, b.z) > 14, true, `buoy {i}`)
		end
		local longest = 0
		for _, course in Boats.COURSES do
			table.insert(ids, course.id)
			eq(course.turns[#course.turns].buoy, 1, "each ends by the deck")
			local path = Rower.line(course)
			for i = 21, #path - 20 do
				eq(clear(path[i][1], path[i][2]) >= 9, true, `{course.name} at {path[i][1]}, {path[i][2]}`)
			end
			for k = 1, 2 do
				local r = Rower.new(course, Rower.STYLES[k], 7919)
				while not r.done and r.time < 200 do
					Rower.step(r, 1 / 60)
				end
				eq(r.done and r.time > 55 and r.time < 121, true, `{course.name}: {r.time} s`)
				longest = math.max(longest, r.time)
			end
		end
		eq(table.concat(ids, " "), "TwoLaps BuoyWeave FigureEight FourLaps")
		eq(longest > 105, true, "the long one is near 2 minutes")
	end)

	-- (Julie, 2026-12-31: "i couldnt tell which way to go especially when i was supposed to go to the yellow bouy in the
	-- middle") The gold arrows on the water
	local BoatGuide = require("../src/shared/Util/BoatGuide")
	test("the way to the next buoy: over its line on the right side, on toward the one after, and off the shore", function()
		for _, course in Boats.COURSES do
			local gates, from = Boats.gates(course), LAKE.start
			for i, g in gates do
				local way = BoatGuide.way(LAKE, gates, i, Boats.PASS, LAKE.start, from)
				assert(way, `{course.id}: a way to buoy {i}`)
				local crossed = 0
				local last = from
				for k, p in way.points do
					eq(clear(p.x, p.z) >= BoatGuide.CLEAR, true, `{course.id} {i}: {clear(p.x, p.z)} from the shore`)
					eq((p.x - last.x) ^ 2 + (p.z - last.z) ^ 2 < 1.05, true, "no gap in it")
					if k <= way.gate + 1 and BoatDrive.passed(g, last.x, last.z, p.x, p.z) then
						crossed += 1
					end
					last = p
				end
				eq(crossed, 1, `{course.id}: it crosses buoy {i}'s line once`)
				eq(way.gate < 36 and #way.points > way.gate + 4, true, `{course.id} {i}: no loop, and it leads on`)
				from = way.points[way.gate]
			end
		end
		-- the middle buoy's words: to the west half the first time, to the east half the second
		local eight = Boats.gates(Boats.COURSES[3])
		eq(BoatGuide.after(eight, 13, Boats.PASS, LAKE.start), "left")
		eq(BoatGuide.after(eight, 18, Boats.PASS, LAKE.start), "right")
		eq(BoatGuide.after(eight, 23, Boats.PASS, LAKE.start), "left")
		-- the pointer: 0 is up the screen, + to the right (heading 0 is east, so south is on the right)
		near(BoatGuide.bearing(0, 0, 0, 10, 0), 0, 0.01, "ahead")
		near(BoatGuide.bearing(0, 0, 0, 0, 10), 90, 0.01, "right")
		near(BoatGuide.bearing(0, 0, math.pi / 2, 10, 0), -90, 0.01, "left")
	end)

	test("a rower who only follows the arrows on the water rows every course, and finds the way back after a mistake", function()
		for _, course in Boats.COURSES do
			for k = 1, 2 do
				local r = Rower.led(course, Rower.STYLES[k], 7919)
				while not r.done and r.time < 200 do
					Rower.follow(r, 1 / 60)
				end
				eq(r.done and r.time < 121, true, `{course.name}: {r.time} s`)
				eq(r.longest < 7, true, `{course.name}: at most {r.longest} s between two buoys`)
			end
		end
		-- in the Figure Eight, from the buoy before the middle to the one after it: they look away and row straight on,
		-- or lean the wrong way
		for turn = 12, 14 do
			for _, steer in { 0, 1, -1 } do
				for _, seconds in { 2, 5 } do
					local r = Rower.led(Boats.COURSES[3], Rower.STYLES[2], 7919, { turn = turn, seconds = seconds, steer = steer, after = 1 })
					while not r.done and r.time < 200 do
						Rower.follow(r, 1 / 60)
					end
					eq(r.done and r.longest < 21, true, `buoy {turn}, {steer} for {seconds} s: {r.longest} s to the next`)
				end
			end
		end
	end)

	test("the boats' models: their oarlocks and oars are where the server's rig has them", function()
		local kit = require("@lune/fs").readFile("tools/westbridge-build/VehicleKit.luau")
		local L, F = Boats.FIT.lock, Boats.FIT
		eq(kit:find(`lock = V({L.x}, {L.y}, {L.z})`, 1, true) ~= nil, true, "the oarlocks")
		local mid, long = kit:match("Oar = { mid = V%(([%d.]+), 0, 0%), size = V%(([%d.]+)")
		near(tonumber(mid) + tonumber(long) / 2, F.outboard, 0.02, "the blade's end")
		near(tonumber(long) / 2 - tonumber(mid), F.inboard, 0.02, "the handle's end")
		for _, b in Boats.BOATS do
			eq(kit:find(`{b.id} = "{b.model}"`, 1, true) ~= nil, true, b.model)
		end
	end)

	test("a buoy counts only when the boat crosses its line, on the right side of it", function()
		local gate = { x = 0, z = 0, outX = 0, outZ = -1, reach = 13, short = 2 }
		local function pass(x0, z0, x1, z1)
			return BoatDrive.passed(gate, x0, z0, x1, z1)
		end
		eq(pass(-1, -7, 1, -7), true, "past it")
		eq(pass(1, -7, -1, -7), true, "either way round")
		eq(pass(-1, -1.5, 1, 1), true, "right over it")
		eq(pass(-1, 4, 1, 4), false, "on the wrong side")
		eq(pass(-1, -15, 1, -15), false, "too far out")
		eq(pass(-3, -7, -1, -7), false, "not there yet")
	end)

	test("the water check: rowing always passes, however late it arrives; anything faster doesn't", function()
		for _, every in { 1, 3, 20 } do -- (ten looks a second: every one, late ones, and two seconds' silence)
			local r = Rower.new(Boats.COURSES[4], Rower.STYLES[2], 7919)
			local w = BoatDrive.watch(LAKE.start)
			local refused, i = 0, 0
			while not r.done do
				for _ = 1, 6 do
					Rower.step(r, 1 / 60)
				end
				i += 1
				local seen = if i % every == 0 then r.state else w
				refused += if BoatDrive.check(H, w, LAKE, seen.x, seen.z, 0.1) then 0 else 1
			end
			eq(refused, 0, `a message every {every} looks`)
		end
		-- 12 studs a second for a while
		local w, x, stopped = BoatDrive.watch({ x = -150, z = -596, heading = 0 }), -150, false
		for _ = 1, 60 do
			x += 1.2
			stopped = stopped or not BoatDrive.check(H, w, LAKE, x, -596, 0.1)
		end
		eq(stopped, true, "too fast")
		w = BoatDrive.watch({ x = -150, z = -596, heading = 0 })
		eq(BoatDrive.check(H, w, LAKE, -140, -596, 0.1), false, "a jump")
		eq(w.x, -150, "it's put back where it was")
		w = BoatDrive.watch({ x = -110, z = -628, heading = 0 })
		eq(BoatDrive.check(H, w, LAKE, -110, -633, 2), false, "onto the deck")
		eq(BoatDrive.check(H, w, LAKE, 0 / 0, 0, 0.1), false, "nowhere at all")
	end)

	-- the real BoatService ------------------------------------------------------------------------------
	local function lake(real, open)
		local world = require("./server-sandbox").new({
			real = real,
			services = {},
			patch = {
				Boats = function(source)
					return (source:gsub("\nBoats%.OPEN = %a+\n", `\nBoats.OPEN = {open}\n`))
				end,
			},
		})
		return world
	end
	local roblox = require("@lune/roblox")
	local function rowing(world, player, course)
		local r = Rower.new(course, Rower.STYLES[1], 7919)
		local model = world.workspace:FindFirstChild("RowBoats"):FindFirstChild(`RowBoat_{player.UserId}`)
		while not r.done and r.time < 200 do
			for _ = 1, 6 do
				Rower.step(r, 1 / 60)
			end
			if not model.PrimaryPart then
				break
			end
			local s = r.state
			local at = roblox.Vector3.new(s.x, LAKE.surface, s.z)
			model.PrimaryPart.CFrame = roblox.CFrame.lookAt(at, at + roblox.Vector3.new(math.cos(s.heading), 0, math.sin(s.heading)))
			world.advance(0.1)
		end
		return r
	end

	test("Level 15 on the real server: every course rowed from the deck, buoy by buoy, and back on the deck", function()
		local world = lake({ "BoatService" }, "true")
		local a, b = world.join({}), world.join({})
		local BoatService = world.service("BoatService")
		local heard = {}
		BoatService.onEvent(function(player, event)
			if player == a then
				table.insert(heard, event)
			end
		end)
		for i, course in Boats.COURSES do
			table.clear(heard)
			eq(BoatService.begin(a, if i == 1 then "Club" else "Lake", course.id), true, course.id)
			eq(BoatService.isRowing(a) and a.Character:FindFirstChildOfClass("Humanoid").Sit, true, "in the seat")
			eq(BoatService.begin(a, "Lake", course.id), false, "one boat each")
			rowing(world, a, course)
			eq(#heard, #course.turns + 1, `{course.id}: every buoy, and the finish`)
			local last = heard[#heard]
			eq(last.kind == "Finished" and last.of == #course.turns and last.seconds > 50 and last.seconds < 125, true, `{course.id}: {last.kind} {last.seconds}`)
			BoatService.finish(a)
			eq(BoatService.isRowing(a) or a.Character:FindFirstChildOfClass("Humanoid").Sit, false, "out of it")
			local at = a.Character:FindFirstChild("HumanoidRootPart").Position
			eq(math.abs(at.X + 110) < 4 and at.Z < -636 and at.Z > -642 and at.Y > 2, true, `on the deck at {at}`)
			eq(#world.workspace:FindFirstChild("RowBoats"):GetChildren(), 0, "and the boat's gone")
			world.advance(1)
		end
		-- two at once, and one leaving halfway
		table.clear(heard)
		eq(BoatService.begin(a, "Lake", "TwoLaps") and BoatService.begin(b, "Lake", "FourLaps"), true, "two boats out")
		world.advance(2)
		world.send(a, "BoatAction", "Stop")
		eq(#heard == 1 and heard[1].kind == "Out" and heard[1].why == "Stopped", true, "it says so")
		eq(BoatService.isRowing(b) and not BoatService.isRowing(a), true, "the other rows on")
		world.leave(b)
		eq(#world.workspace:FindFirstChild("RowBoats"):GetChildren(), 0, "nothing left on the lake")
		eq(BoatService.begin(a, "Lake", "Nowhere") or BoatService.begin(a, "Canoe", "TwoLaps"), false, "nothing that isn't there")
		eq(#world.warnings, 0, world.warnings[1] or "")
	end)

	test("Level 15 on the real server: a boat that jumps ahead is put back, and earns no buoy by it", function()
		local world = lake({ "BoatService" }, "true")
		local a = world.join({})
		local BoatService = world.service("BoatService")
		local passed = 0
		BoatService.onEvent(function(_, event)
			passed += if event.kind == "Passed" then 1 else 0
		end)
		BoatService.begin(a, "Lake", "TwoLaps")
		world.advance(0.5)
		local root = world.workspace:FindFirstChild("RowBoats"):FindFirstChild(`RowBoat_{a.UserId}`).PrimaryPart
		for _, to in { { -65, -600 }, { -110, -596 }, { -160, -600 }, { 0, 0 } } do
			root.CFrame = roblox.CFrame.new(to[1], LAKE.surface, to[2])
			world.advance(0.1)
			local at = root.CFrame.Position
			eq(math.abs(at.X - LAKE.start.x) < 0.1 and math.abs(at.Z - LAKE.start.z) < 0.1, true, `put back from {to[1]}, {to[2]}`)
		end
		root.CFrame = roblox.CFrame.new(LAKE.start.x, 30, LAKE.start.z)
		world.advance(0.1)
		eq(math.abs(root.CFrame.Position.Y - LAKE.surface) < 0.1, true, "out of the air too")
		eq(passed, 0)
	end)

	test("Level 15's boats: any rower's hands stay on the oars, the whole stroke, going straight and turning", function()
		local FIT = Boats.FIT
		-- the arm and shoulder of a tester's body, measured in the game, at sizes from the smallest up
		for _, size in { 0.85, 0.9, 1, 1.05, 1.3 } do
			local r = { hipY = 0.9, hipZ = FIT.seat.z, x = 0.91 * size, y = 1.62 * size, z = 0.16 * size, arm = 1.26 * size, hand = 0.59 * size }
			local mid, half = BoatDrive.sweep(FIT, r)
			eq(half * 2 > math.rad(50), true, `{size}: a real stroke ({math.deg(half * 2)})`)
			local worst, short = 0, 0
			for i = 0, 99 do
				local back = BoatDrive.back(BoatDrive.lean(i / 100))
				for _, pull in { 1, 0.4, 0, -0.6 } do
					local along, rise = BoatDrive.oar(i / 100, pull)
					local dip = BoatDrive.dip(FIT, rise)
					local want = mid + half * along
					local swing = math.min(want, BoatDrive.within(FIT, r, back, dip))
					if pull == 1 then
						short = math.max(short, want - swing)
					end
					local g = FIT.grip * math.cos(dip)
					local x = FIT.lock.x - g * math.cos(swing) - r.x
					local y = FIT.lock.y + FIT.grip * math.sin(dip) - (r.hipY + r.y * math.cos(back) - r.z * math.sin(back)) + r.hand * math.sin(BoatDrive.FINGERS)
					local z = FIT.lock.z + g * math.sin(swing) - (r.hipZ - r.y * math.sin(back) - r.z * math.cos(back)) - r.hand * math.cos(BoatDrive.FINGERS)
					worst = math.max(worst, math.sqrt(x * x + y * y + z * z) / r.arm)
				end
			end
			eq(worst <= 0.98, true, `{size}: within the arm ({worst})`)
			eq(short < math.rad(4), true, `{size}: and the stroke isn't cut short ({math.deg(short)})`)
		end
		local mid, half = BoatDrive.sweep(FIT, nil)
		eq(mid, 0, "a body that can't be measured: the plain stroke")
		eq(half, BoatDrive.SWEEP.half)
	end)

	test("Level 15's boats: with the switch off, shut for players; the testers' panel rows both", function()
		local world = lake({ "BoatService", "DriveTestService" }, "false")
		local a = world.join({})
		local BoatService = world.service("BoatService")
		eq(BoatService.begin(a, "Lake", "TwoLaps"), false, "shut")
		eq(world.workspace:FindFirstChild("RowBoats"), nil, "nothing of it in the world")
		world.advance(5)
		local panel = world.last("DriveTestUpdate")
		eq(#panel.rowings, 6, "four courses, the club boat, and rowing about")
		world.send(a, "DriveTest", "Row", "TwoLaps")
		eq(BoatService.isRowing(a), true, "a test boat")
		world.send(a, "DriveTest", "Spawn", "WorkPickup")
		eq(world.last("DriveTestUpdate").message, "Stop rowing first", "no pickup beside a boat")
		eq(world.last("DriveTestUpdate").current, nil)
		rowing(world, a, Boats.COURSES[1])
		world.advance(1)
		eq(BoatService.isRowing(a), false, "back on the deck when it's done")
		eq(string.match(world.last("DriveTestUpdate").message, "^Two Laps, lake boat: %d+ seconds$") ~= nil, true, "with the time")
		world.advance(2)
		world.send(a, "DriveTest", "Row", "About")
		world.advance(3)
		world.send(a, "BoatAction", "Stop")
		eq(world.last("DriveTestUpdate").message, "Back on the deck")
		eq(#world.warnings, 0, world.warnings[1] or "")
	end)

	test("rowing: the testers' Drive test button makes way in every row, the deck's too", function()
		local src = require("@lune/fs").readFile("src/client/Controllers/DriveTestController.luau"):gsub("\r\n", "\n")
		local lines = src:match("(\n\t\tlocal rowing = Boat%.rowing.-\n\t\ttoggle%.Visible = not rowing)\n")
		assert(lines, "the button's lines")
		local env = { panel = { Visible = true }, toggle = {}, onWater = false } :: any
		local function look(inBoat: boolean, last: any, opened: boolean?)
			if opened ~= nil then
				env.panel.Visible = opened
			end
			env.Boat = {
				rowing = function()
					return inBoat
				end,
			}
			env.lastData = last
			env.onWater = require("@lune/luau").load(lines .. "\nreturn onWater", { environment = env })()
			return env.toggle.Visible, env.panel.Visible
		end
		local function same(a: boolean, b: boolean, wantA: boolean, wantB: boolean, words: string)
			eq(a, wantA, words .. ": the button")
			eq(b, wantB, words .. ": its panel")
		end
		local a, b = look(false, {}, true)
		same(a, b, true, true, "ashore, the panel open")
		a, b = look(true, {})
		same(a, b, false, false, "a row from the deck's button")
		a, b = look(false, {})
		same(a, b, true, false, "ashore again")
		a, b = look(true, { rowing = "TwoLaps" })
		same(a, b, false, false, "a test row")
		a, b = look(true, {}, true)
		same(a, b, false, true, "a test row just over, its list back")
		a, b = look(false, nil)
		same(a, b, true, true, "nothing heard yet")
	end)
end
