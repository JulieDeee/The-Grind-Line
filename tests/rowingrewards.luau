-- (Level 15) What a row on Commons Lake gives (Gameplay; docs/gameplay/ROWING_PLAN.md): whose turn each course is, the
-- two rewarded rows an hour, points, the club boat, the medals, and the whole of it on the game's own server code with
-- Transportation & Logistics' boats. Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local Boats = require("../src/shared/Config/Boats")
	local Rowing = require("../src/shared/Config/Rowing")
	local Levels = require("../src/shared/Config/Levels")
	local Achievements = require("../src/shared/Config/Achievements")
	local AchievementLogic = require("../src/shared/Util/AchievementLogic")
	local MessageRules = require("../src/shared/Util/MessageRules")
	local MessageTexts = require("../src/shared/Config/MessageTexts")
	local Messages = require("../src/shared/Config/Messages")
	local BoatDrive = require("../src/shared/Util/BoatDrive")
	local Rules = require("../src/shared/Util/RowingRules")
	local Rower = require("./rower")
	local HOUR = 3600

	test("Level 15, rowing: Julie's numbers, and every course at the runs' own rate", function()
		eq(Rowing.LEVEL, 15)
		eq(Rowing.POINTS == 10 and Rowing.CEDARBROOK_POINTS == 200, true, "20 rows for Cedarbrook")
		eq(Rowing.CLUB_BOAT_AFTER == 10 and Rowing.REWARDED_AN_HOUR == 2, true, "the club boat after 10, two rewards an hour")
		local n, last = 0, 0
		for _, course in Boats.COURSES do
			local r = Rowing.REWARDS[course.id]
			eq(r ~= nil, true, `{course.id}: its reward`)
			local by = r.seconds / Rowing.RATE.seconds
			-- (the plan's figures are round: within a twelfth of the exact rate)
			eq(math.abs(r.fitnessXp / (Rowing.RATE.fitnessXp * by) - 1) < 1 / 12, true, `{course.id}: {r.fitnessXp} Fitness XP for {r.seconds} s`)
			eq(math.abs(r.playerXp / (Rowing.RATE.playerXp * by) - 1) < 1 / 12, true, `{course.id}: {r.playerXp} XP for {r.seconds} s`)
			-- and the times are the boat's own, rowed by an ordinary thumb
			local sum = 0
			for seed = 1, 3 do
				local rower = Rower.new(course, Rower.STYLES[2], seed * 7919)
				while not rower.done and rower.time < 200 do
					Rower.step(rower, 1 / 60)
				end
				sum += rower.time / 3
			end
			eq(math.abs(sum / r.seconds - 1) < 0.06, true, `{course.id}: {sum} s, reckoned {r.seconds}`)
			n += 1
		end
		for _ in Rowing.REWARDS do
			last += 1
		end
		eq(last, n, "no reward for a course that isn't there")
		-- nobody rowing by is offered another boat: the rower sits up to 0.8 nearer than the boat's middle
		local b = Rowing.BUTTON
		local nearest = math.huge
		for x = b.x - 14, b.x + 14, 0.25 do
			for z = b.z - 14, b.z + 14, 0.25 do
				if BoatDrive.clearance(Boats.LAKE.shore, x, z) >= Boats.LAKE.hard then
					nearest = math.min(nearest, math.sqrt((x - b.x) ^ 2 + (z - b.z) ^ 2))
				end
			end
		end
		eq(nearest - 0.8 > b.reach, true, `the nearest a boat's middle comes to the button is {nearest}`)
		eq(math.abs(b.x - Boats.LAKE.deck.x) < b.reach and math.abs(b.z - Boats.LAKE.deck.z) < 3, true, "back on the deck, the next row is in reach")
	end)

	test("Level 15, rowing: off for players until the boats and the level are both on", function()
		eq(Rowing.open(), Boats.OPEN and Levels.LEVEL_14 and Levels.LEVEL_15, "both")
		for _, a in Achievements.ROWING do
			eq(Achievements.byId[a.id] ~= nil, Rowing.open(), `{a.id}: in the collection only when it's open`)
		end
		for _, m in MessageTexts.COMMUNITY do
			eq(m.id == MessageTexts.ROWING.id, false, "Ms. Tran's message is MessageService's to add")
		end
	end)

	test("Level 15, rowing: the courses take turns, ten rows in the lake boat, then the club boat", function()
		local data = { TotalXP = 0 }
		local seen = {}
		for i = 1, 12 do
			table.insert(seen, Rules.nextCourse(data).id)
			eq(Rules.boat(data), if i <= 10 then "Lake" else "Club", `row {i}'s boat`)
			Rules.setOff(data)
			local g = Rules.finish(data, seen[i], 100 * HOUR)
			eq(g.clubBoat, i == 10, `row {i}: the club boat next`)
			eq(g.rows == i and g.totalPoints == i * 10 and g.points == 10, true, `row {i}: its points`)
		end
		for i, id in seen do
			eq(id, Boats.COURSES[(i - 1) % 4 + 1].id, `row {i}: whose turn`)
		end
		-- one that's stopped still passes its turn on, and nothing else
		local before = Rules.nextCourse(data).id
		Rules.setOff(data)
		eq(Rules.nextCourse(data).id ~= before and data.Rowing.Rows == 12 and data.Rowing.Points == 120, true, "a row that was stopped")
	end)

	test("Level 15, rowing: the first two finished in each clock hour give Fitness XP and XP, every one gives points", function()
		local data = { TotalXP = 1000 }
		local t = 500 * HOUR + 600
		eq(Rules.rewardsLeft(data, t) == 2 and Rules.rewardsAgainAt(data, t) == nil, true, "two at first")
		local a = Rules.finish(data, "TwoLaps", t)
		eq(a.fitnessXp == 100 and a.playerXp == 25, true, "the first")
		local b = Rules.finish(data, "FourLaps", t + 200)
		eq(b.fitnessXp == 200 and b.playerXp == 50, true, "the second")
		eq(Rules.rewardsLeft(data, t + 200) == 0 and Rules.rewardsAgainAt(data, t + 200) == 501 * HOUR, true, "again on the hour")
		local c = Rules.finish(data, "FourLaps", t + 400)
		eq(c.fitnessXp == 0 and c.playerXp == 0 and c.points == 10, true, "the third: points")
		eq(data.TotalXP == 1075 and data.Fitness.XP == 300 and data.Rowing.Points == 30, true, "all of it saved")
		eq(a.fitnessBefore.level == 1 and a.fitnessAfter.level == 2, true, "Fitness 2 at 100")
		-- a minute into the next hour
		eq(Rules.rewardsLeft(data, 501 * HOUR + 60), 2, "two more")
		eq(Rules.finish(data, "BuoyWeave", 501 * HOUR + 60).fitnessXp, 140)
		eq(Rules.rewardsLeft(data, 501 * HOUR + 90), 1, "and one left")
	end)

	test("Level 15, rowing: 200 points opens Cedarbrook's rowing, once, and points only go up", function()
		local data = { TotalXP = 0 }
		local told = {}
		for i = 1, 25 do
			if Rules.finish(data, "TwoLaps", 7 * HOUR).cedarbrook then
				table.insert(told, i)
			end
		end
		eq(#told == 1 and told[1] == 20, true, "at the 20th row")
		eq(data.Rowing.Points, 250)
	end)

	test("Level 15, rowing: old saves and broken ones start in order, and showing it changes nothing", function()
		for _, broken in { {}, { Rowing = 5 }, { Rowing = { Rows = -3, Points = 0 / 0, Turn = 99, Hour = "x", Rewarded = math.huge } }, { Rowing = { Turn = 2.7 } } } do
			broken.TotalXP = 0
			local was = broken.Rowing
			local copy = if type(was) == "table" then table.clone(was) else was
			local view = Rules.view(broken, 9 * HOUR)
			eq(view.rows == 0 and view.points == 0 and view.boat == "Lake" and view.rewardsLeft == 2 and view.next.name ~= nil, true, "a fresh start")
			eq(broken.Rowing, was, "the save as it was")
			for key, value in if type(copy) == "table" then copy else {} do
				eq(broken.Rowing[key] == value or value ~= value, true, `{key} as it was`)
			end
			local g = Rules.finish(broken, "TwoLaps", 9 * HOUR)
			eq(g.rows == 1 and g.totalPoints == 10 and broken.TotalXP == 25, true, "and it rows")
		end
		local view = Rules.view({ Rowing = { Rows = 12, Points = 120, Turn = 3, Hour = 9, Rewarded = 2 } }, 9 * HOUR + 5)
		eq(view.next.id == "FigureEight" and view.next.fitnessXp == 175 and view.boat == "Club", true)
		eq(view.rewardsLeft == 0 and view.againAt == 10 * HOUR and view.pointsFor == 200, true)
	end)

	test("Level 15, rowing: what the Row button says", function()
		local function clock(at)
			return `{at // HOUR} o'clock`
		end
		local view = Rules.view({}, 9 * HOUR)
		local function says(v, level, refused)
			local action, object = Rules.button(v, level, clock, refused)
			return `{action} | {object}`
		end
		eq(says(view, 14), "Opens at Level 15 | Rowing")
		eq(says(view, 15), "Row | Next: Two Laps")
		eq(says(nil, 15), "Row | Commons Lake", "before the save has loaded")
		eq(says(view, 15, "Finish your job first, then row"), "Row | Finish your job first, then row")
		view.againAt = 10 * HOUR
		eq(says(view, 15), "Row | Two Laps  ·  Fitness reward again at 10 o'clock")
	end)

	test("Level 15, rowing: its five medals, at the counts on Julie's pictures", function()
		local want = {
			{ "RowFirstStrokes", "First Strokes", 1, "Bronze" },
			{ "RowLakeRegular", "Lake Regular", 10, "Bronze" },
			{ "RowSteadyRower", "Steady Rower", 25, "Silver" },
			{ "RowChampion", "Rowing Champion", 50, "Gold" },
			{ "RowLegend", "Legend of the Lake", 100, "Elite" },
		}
		local prompts = fs.readFile("docs/gameplay/MEDAL_PROMPTS.md")
		eq(#Achievements.ROWING, #want)
		for i, w in want do
			local a = Achievements.ROWING[i]
			eq(a.id == w[1] and a.name == w[2] and a.requirement.count == w[3] and a.rarity == w[4], true, w[2])
			eq(a.emblem, tostring(w[3]), `{w[2]}: its number`)
			eq(prompts:find(`{w[1]}.png`, 1, true) ~= nil, true, `{w[2]}: its picture's name`)
		end
		local data = { Rowing = { Rows = 24, Points = 240 } }
		eq(table.concat(AchievementLogic.unlock(data, Achievements.ROWING, 1, false), " "), "RowFirstStrokes RowLakeRegular")
		data.Rowing.Rows = 100
		eq(#AchievementLogic.unlock(data, Achievements.ROWING, 2, false), 3, "the other three")
		eq(AchievementLogic.STATS.RowsFinished({}), 0, "none in an older save")
		-- rows are no runs
		eq(AchievementLogic.STATS.RunningClubRuns(data) == 0 and AchievementLogic.STATS.CommunityActivities(data) == 0, true)
	end)

	test("Level 15, rowing: Ms. Tran's one message, from Level 15, with the way to the deck", function()
		local texts = { COMMUNITY = { MessageTexts.ROWING } }
		local function due(level, sent)
			return MessageRules.community({
				texts = texts,
				events = {},
				level = level,
				eventStats = {},
				now = 5000,
				state = { Community = sent } :: any,
				pick = function()
					return 1
				end,
			} :: any)
		end
		eq(due(14, {}), nil, "not at 14")
		local m = due(15, {}) :: any
		eq(m.from == "Tran" and m.button.Target == "LakeDeck", true)
		eq(#m.text <= Messages.TEXT_MAX, true, "it fits")
		eq(due(20, { RowingOpen = 1 }), nil, "once")
		local place = Messages.PLACES.LakeDeck :: any
		eq(math.abs(place.at[1] - Rowing.BUTTON.x) < 1 and math.abs(place.at[3] - Rowing.BUTTON.z) < Rowing.BUTTON.reach, true, "the button's in reach there")
	end)

	-- The game's own server ----------------------------------------------------------------------------
	local function lake(open, extra)
		local world = require("./server-sandbox").new({
			real = { "BoatService", "RowingService", "JobService", "CallService", "ContactService", "AchievementService", table.unpack(extra or {}) },
			services = {
				ReputationService = {
					getStars = function()
						return 30
					end,
				},
				CargoService = {
					bestCapacity = function()
						return 0
					end,
				},
			},
			patch = {
				Boats = function(source)
					return (source:gsub("\nBoats%.OPEN = %a+\n", `\nBoats.OPEN = {open}\n`))
				end,
				Levels = function(source)
					return (source:gsub("\nLevels%.LEVEL_15 = %a+\n", `\nLevels.LEVEL_15 = {open}\n`))
				end,
			},
		})
		world.epoch = 1000 * HOUR -- (its clock starts 1,000 s into an hour)
		return world
	end
	local function start(world, names)
		for _, name in names do
			world.service(name).Start()
		end
		table.clear(world.warnings) -- (its map is empty: JobService says what isn't there)
	end
	local ALL = { "JobService", "CallService", "BoatService", "RowingService" }
	local function saveAt(world, level)
		local data = table.clone(world.require("src/Server/Data/Template"))
		for key, value in data do
			if type(value) == "table" then
				data[key] = table.clone(value)
			end
		end
		data.TotalXP = world.config("Levels").xpToReach(level)
		data.Stats.ByJob = { [world.config("Calls").FIRST_CALL.jobId] = 1 }
		data.Unlocks = { Started = true, Known = {} }
		return data
	end
	local function press(world, player)
		world.workspace:FindFirstChild("RowButton"):FindFirstChild("Row").Triggered:Fire(player)
	end
	local function sent(world, player, kind)
		local out = {}
		for _, one in world.sent do
			if one.player == player and one.name == "RowingUpdate" and one.args[1] == kind then
				table.insert(out, one.args[2])
			end
		end
		return out
	end
	-- rows the course they're on to its end; or, with `most`, for that many seconds
	local function rowOut(world, player, course, most)
		local r = Rower.new(course, Rower.STYLES[1], 7919)
		local model = world.workspace:FindFirstChild("RowBoats"):FindFirstChild(`RowBoat_{player.UserId}`)
		while not r.done and r.time < (most or 200) do
			for _ = 1, 6 do
				Rower.step(r, 1 / 60)
			end
			if not model.PrimaryPart or not model.Parent then
				break
			end
			local s = r.state
			local at = roblox.Vector3.new(s.x, Boats.LAKE.surface, s.z)
			model.PrimaryPart.CFrame = roblox.CFrame.lookAt(at, at + roblox.Vector3.new(math.cos(s.heading), 0, math.sin(s.heading)))
			world.advance(0.1)
		end
	end
	local function noTrouble(world)
		eq(#world.warnings, 0, world.warnings[1] or "")
	end

	test("Level 15 on the real server: from the Row button to the reward, three rows in an hour, then the next hour", function()
		local world = lake(true)
		start(world, ALL)
		local p = world.join(saveAt(world, 15), roblox.Vector3.new(-110, 3, -638))
		local data = world.data[p]
		local Row, Call = world.service("RowingService"), world.service("CallService")
		world.advance(1)
		local xp, cash = data.TotalXP, data.Bank
		local totals = { { 100, 25 }, { 140, 35 }, { 0, 0 }, { 200, 50 } }
		for i, want in totals do
			if i == 4 then
				world.epoch += HOUR -- (an hour later)
			end
			press(world, p)
			eq(Row.isRowing(p) and Call.isPaused(p), true, `row {i}: in the boat, calls waiting`)
			local view = world.ask(p, "GetRowing")
			eq(view.rowing, Boats.COURSES[i].id, `row {i}: the next course`)
			press(world, p) -- (a second press does nothing)
			eq(#sent(world, p, "Refused"), 0)
			rowOut(world, p, Boats.COURSES[i])
			eq(Row.isRowing(p) or Call.isPaused(p) or world.service("BoatService").isRowing(p), false, `row {i}: back on the deck, calls back`)
			local rewards = sent(world, p, "Reward")
			eq(#rewards, i, `row {i}: one reward`)
			local g = rewards[i]
			eq(g.fitnessXp == want[1] and g.playerXp == want[2] and g.points == 10 and g.rows == i, true, `row {i}: {g.fitnessXp} and {g.playerXp}`)
			eq(g.seconds > 50 and g.seconds < 125 and g.course == Boats.COURSES[i].id, true, `row {i}: {g.seconds} s`)
			xp += want[2]
			eq(data.TotalXP == xp and data.Bank == cash, true, `row {i}: XP, never cash`)
			world.advance(1)
			local at = p.Character:FindFirstChild("HumanoidRootPart").Position
			local b = Rowing.BUTTON
			eq((at - roblox.Vector3.new(b.x, b.y, b.z)).Magnitude < b.reach, true, `row {i}: the button's in reach for the next`)
		end
		eq(sent(world, p, "Reward")[2].againAt, 1001 * HOUR, "when it's back, after the second")
		eq(data.Rowing.Rows == 4 and data.Rowing.Points == 40 and data.Fitness.XP == 440, true, "saved")
		eq(data.Achievements.RowFirstStrokes ~= nil and data.Achievements.RowLakeRegular == nil, true, "First Strokes")
		-- the tenth: the club boat from the next, and its medal
		data.Rowing.Rows, data.Rowing.Points = 9, 90
		press(world, p)
		rowOut(world, p, Boats.COURSES[1])
		eq(world.last("RowingUpdate") == "State" and sent(world, p, "Reward")[5].clubBoat, true)
		eq(data.Achievements.RowLakeRegular ~= nil, true, "Lake Regular")
		press(world, p)
		eq(world.workspace:FindFirstChild("RowBoats"):FindFirstChild(`RowBoat_{p.UserId}`) ~= nil and world.ask(p, "GetRowing").boat == "Club", true)
		noTrouble(world)
	end)

	test("Level 15 on the real server: a row that's stopped, or that a player leaves, gives nothing and costs nothing", function()
		local world = lake(true)
		start(world, ALL)
		local p = world.join(saveAt(world, 15), roblox.Vector3.new(-110, 3, -638))
		local data, xp = world.data[p], world.data[p].TotalXP
		local Row, Call = world.service("RowingService"), world.service("CallService")
		press(world, p)
		rowOut(world, p, Boats.COURSES[1], 20)
		world.send(p, "BoatAction", "Stop")
		eq(Row.isRowing(p) or Call.isPaused(p), false, "stopped: calls are back")
		eq(#sent(world, p, "Reward") == 0 and data.TotalXP == xp and data.Rowing.Rows == 0 and data.Rowing.Points == 0, true, "nothing for it")
		eq(world.ask(p, "GetRowing").next.id, "BuoyWeave", "the next course")
		eq(world.ask(p, "GetRowing").rewardsLeft, 2, "and both rewards still there")
		-- the character resets halfway
		world.advance(3)
		press(world, p)
		eq(Row.isRowing(p), true)
		p.CharacterRemoving:Fire(p.Character)
		eq(Row.isRowing(p) or Call.isPaused(p), false, "after a reset too")
		-- the boat goes wrong: no fault of theirs, and it costs nothing
		world.advance(3)
		press(world, p)
		eq(Row.isRowing(p), true)
		world.workspace:FindFirstChild("RowBoats"):FindFirstChild(`RowBoat_{p.UserId}`):Destroy()
		world.advance(1)
		eq(Row.isRowing(p) or Call.isPaused(p), false, "a lost boat ends the row")
		eq(world.ask(p, "GetRowing").rewardsLeft == 2 and data.Rowing.Rows == 0 and #sent(world, p, "Refused") == 0, true, "and nothing else")
		-- and leaving
		world.advance(3)
		press(world, p)
		eq(Row.isRowing(p), true)
		world.leave(p)
		eq(Row.isRowing(p) or #sent(world, p, "Reward") > 0 or data.Rowing.Rows > 0, false)
		noTrouble(world)
	end)

	test("Level 15 on the real server: who can't row just now is told why, and stays where they are", function()
		local onEvent = {}
		local world = lake(true)
		world.service("EventService").isTakingPart = function(player)
			return onEvent[player] == true
		end
		start(world, ALL)
		local Row, Call, Job = world.service("RowingService"), world.service("CallService"), world.service("JobService")
		local young = world.join(saveAt(world, 14), roblox.Vector3.new(-110, 3, -638))
		press(world, young)
		eq(Row.isRowing(young) or #sent(world, young, "Refused") > 0, false, "Level 14: the button says so by itself")
		local p = world.join(saveAt(world, 15), roblox.Vector3.new(-110, 3, -638))
		local function refused(why, what)
			press(world, p)
			local list = sent(world, p, "Refused")
			eq(Row.isRowing(p), false, what)
			eq(list[#list], why, what)
		end
		local getJob, onJob = Job.getJob, Job.onJob
		Job.onJob = function(player)
			return player == p
		end
		refused("Finish your job first, then row", "on a job")
		Job.onJob, Job.getJob = onJob, getJob
		onEvent[p] = true
		refused("Finish your run first, then row", "in a run")
		onEvent[p] = nil
		Call.setPaused(p, "forklift course")
		refused("Finish what you're doing first, then row", "on a course")
		eq(Call.isPaused(p), true, "whose pause stays")
		Call.setPaused(p, nil)
		-- every boat out
		local Boat = world.service("BoatService")
		local free = Boat.isFree
		Boat.isFree = function()
			return false
		end
		refused("Every boat is out. Try again in a minute", "no boat")
		Boat.isFree = free
		press(world, p)
		eq(Row.isRowing(p), true, "and then they row")
		noTrouble(world)
	end)

	test("Level 15 on the real server: a run that's over never ends the pause of somebody who's rowing now", function()
		local world = lake(true)
		start(world, ALL)
		local p = world.join(saveAt(world, 15), roblox.Vector3.new(-110, 3, -638))
		local Call = world.service("CallService")
		press(world, p)
		Call.endPause(p, "Westbridge Running Club")
		eq(Call.isPaused(p), true, "still waiting")
		Call.endPause(p, Rowing.PAUSE)
		eq(Call.isPaused(p), false)
		local events = fs.readFile("src/server/Services/EventService.luau")
		eq(events:find("CallService.setPaused(player, nil)", 1, true), nil, "events only end their own")
		local _, n = events:gsub("CallService%.endPause%(player, ", "")
		eq(n, 3, "in all three places")
	end)

	test("Level 15 on the real server: the testers' boats give nothing, and before it opens there's no button", function()
		local world = lake(true)
		start(world, ALL)
		local p = world.join(saveAt(world, 15), roblox.Vector3.new(-110, 3, -638))
		eq(world.service("BoatService").test(p, "Club", "TwoLaps"), true, "a test boat")
		rowOut(world, p, Boats.COURSES[1])
		eq(#sent(world, p, "Reward") == 0 and world.data[p].Rowing == nil, true, "nothing of it is counted")
		-- the real thing comes before a test
		press(world, p)
		eq(world.service("RowingService").isRowing(p), true)
		noTrouble(world)

		local shut = lake(false)
		start(shut, ALL)
		local q = shut.join(saveAt(shut, 14), roblox.Vector3.new(-110, 3, -638))
		shut.advance(1)
		eq(shut.workspace:FindFirstChild("RowButton"), nil, "no button")
		eq(shut.ask(q, "GetRowing").open, false, "the phone can tell")
		shut.service("RowingService").row(q)
		eq(shut.service("RowingService").isRowing(q) or shut.data[q].Rowing ~= nil or #sent(shut, q, "State") > 0, false, "nothing at all")
		noTrouble(shut)
	end)

	test("Level 15, rowing: once it's open, the medals, the message and the level-up card have it", function()
		local world = lake(true, { "MessageService", "UnlockService" })
		for _, a in Achievements.ROWING do
			eq(world.config("Achievements").byId[a.id] ~= nil, true, `{a.name}`)
		end
		world.service("MessageService")
		eq(world.config("MessageTexts").COMMUNITY[1].id, "RowingOpen", "Ms. Tran's message, first")
		local Unlocks = require("../src/shared/Util/Unlocks")
		local source = fs.readFile("src/server/Services/UnlockService.luau")
		eq(source:find("table.insert(activities, Rowing.NEWS)", 1, true) ~= nil and source:find("events = activities,", 1, true) ~= nil, true)
		local list = Unlocks.build({ events = { Rowing.NEWS } })
		eq(#list == 1 and list[1].level == 15 and list[1].app == "Community" and list[1].key == "Event:Rowing", true, "on the card at 15")
		-- (luau compiles the button's own screen code too)
		eq(pcall(luau.compile, fs.readFile("src/client/Controllers/RowingController.luau")), true)
	end)
end
