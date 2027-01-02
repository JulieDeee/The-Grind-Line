-- (Level 16; docs/gameplay/LEVEL_16_PLAN.md) What's behind its switch: off, nothing has changed; on, levels go to 16 and
-- its eight jobs ring (the bike lane on Market Street has its own test, tests/bikelanes). Then the field beside the Community Center, the wedding on it, and Dog Visits: its rules, and a
-- whole visit on the game's own server code. Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs, luau = require("@lune/fs"), require("@lune/luau")
	local Levels = require("../src/shared/Config/Levels")
	local Jobs = require("../src/shared/Config/Jobs")
	local NPCs = require("../src/shared/Config/NPCs")
	local WorkSites = require("../src/shared/Config/WorkSites")
	local Properties = require("../src/shared/Config/Properties")
	local EventLayouts = require("../src/shared/Config/EventLayouts")
	local DogVisits = require("../src/shared/Config/DogVisits")
	local Porches = require("../src/shared/Config/Porches")
	local DogWalks = require("../src/shared/Config/DogWalks")
	local JobBar = require("../src/shared/Util/JobBar")
	local Rules = require("../src/shared/Util/DogVisitRules")

	-- The one line here that changes when Level 16 opens, on Julie's word only.
	local OPEN = false
	-- the eight approved jobs (docs/gameplay/JOB_LIST_BY_LEVEL.md; the bike lane since 2026-12-31), the field one
	-- property in three stops
	local FIELD = { "CenterFieldNorth", "CenterFieldMiddle", "CenterFieldSouth" }
	local SINGLE = {
		"CenterClassroom",
		"WeddingSetup",
		"PartyLinens",
		"TrailGrounds",
		"TheGreen",
		"DogVisits",
		"MarketBikeLanePainting",
	}

	-- the game's own Levels and Jobs with the switches thrown
	local function thrown(fifteen: boolean, sixteen: boolean): (any, any)
		local source, n = fs.readFile("src/shared/Config/Levels.luau")
			:gsub("\nLevels%.LEVEL_15 = %a+\n", `\nLevels.LEVEL_15 = {fifteen}\n`)
		eq(n, 1, "Level 15's switch")
		source, n = source:gsub("\nLevels%.LEVEL_16 = %a+\n", `\nLevels.LEVEL_16 = {sixteen}\n`)
		eq(n, 1, "Level 16's switch")
		local levels = luau.load(source, { debugName = "Levels" })()
		local jobs = luau.load(fs.readFile("src/shared/Config/Jobs.luau"), {
			debugName = "Jobs",
			environment = {
				require = function(path: string)
					return if path == "./Levels"
						then levels
						else (require :: any)(
							(
								path:gsub("^%./", "../src/shared/Config/")
									:gsub("^%.%./Util", "../src/shared/Util")
							)
						)
				end,
			},
		})()
		return levels, jobs
	end

	test(
		"Dog Visits: the testers' door button at 1 Willow Crescent is off while they're on, and only there",
		function()
			local entry = fs.readFile("src/client/Controllers/HomeTestEntry.luau")
			local chunk = entry:match("\n\t\t\t(if t%.prompt and t%.home == .-\n\t\t\tend)\n") or ""
			eq(chunk ~= "", true, "the rule")
			local function on(home: string, visiting: boolean, inside: boolean?): boolean
				local prompt = { Enabled = true }
				luau.load(chunk, {
					environment = {
						t = { home = home, prompt = prompt },
						indoors = function(id: string)
							return inside == true and id == home
						end,
						Workspace = {
							FindFirstChild = function(_, name: string)
								return if visiting and name == "DogVisits" then {} else nil
							end,
						},
					},
				})()
				return prompt.Enabled
			end
			eq(on("WillowCrescent1", true), false, "off while the dogs wait")
			eq(on("WillowCrescent1", false), true, "and back after")
			eq(on("WillowCrescent1", true, true), true, "on for somebody indoors: it's their way out")
			eq(on("Townhome1", true), true, "every other door keeps its own")
			-- and who counts as indoors: over the home's own floor, not on its porch or under it
			local rule = entry:match("\n(local function indoors.-\nend)\n") or ""
			local at = { X = 0, Y = 0, Z = 0 }
			local player = {
				Character = {
					FindFirstChild = function()
						return {
							IsA = function()
								return true
							end,
							Position = at,
						}
					end,
				},
			}
			local home = {}
			local floor = {
				IsA = function()
					return true
				end,
				IsDescendantOf = function(_, of)
					return of == home
				end,
				Size = setmetatable({}, {
					__div = function()
						return { X = 10, Y = 0.1, Z = 20 }
					end,
				}),
				CFrame = {
					PointToObjectSpace = function(_, p)
						return p
					end,
				},
			}
			local indoors = luau.load(rule .. "\nreturn indoors", {
				environment = {
					player = player,
					tagged = function()
						return home
					end,
					CollectionService = {
						GetTagged = function()
							return { floor }
						end,
					},
					math = math,
				},
			})()
			for _, case in
				{
					{ 0, 3, 0, true },
					{ 9, 3, -19, true },
					{ 0, 3, 21, false },
					{ 11, 3, 0, false },
					{ 0, -2, 0, false },
					{ 0, 14, 0, false },
				}
			do
				at.X, at.Y, at.Z = case[1], case[2], case[3]
				eq(indoors("WillowCrescent1"), case[4], `at {at.X}, {at.Y}, {at.Z}`)
			end
			player.Character = nil
			eq(indoors("WillowCrescent1"), false, "nobody there")
			-- the folder it looks for is the one the visits make
			local visits = fs.readFile("src/client/Controllers/DogVisitController.luau")
			eq(
				visits:find('parent.Name = "DogVisits"\n\tparent.Parent = Workspace', 1, true) ~= nil,
				true,
				"its name"
			)
			-- and no other home with a dog has such a door
			local doors = {}
			for home in entry:gmatch('home = "(%w+)"') do
				doors[home] = true
			end
			eq(doors.WillowCrescent1, true, "the house's door is the testers'")
			for _, home in DogVisits.HOMES do
				local id = home.at:match("^(%d) Willow Crescent$")
				if id and id ~= "1" then
					eq(doors["WillowCrescent" .. id], nil, `{home.at}: no testers' door`)
				end
			end
		end
	)

	test(
		"Dog Visits: the player's own bike keeps its Ride button off beside a dog with something left to do, and gets it back",
		function()
			local client = fs.readFile("src/client/Controllers/DogVisitController.luau")
			local near = client:match("\n(local function workNear.-\nend)\n") or ""
			local beside = client:match("\n(local aside: .-\nend)\n") or ""
			eq(near ~= "" and beside ~= "", true, "both rules")
			-- what `near` measures with: no more of a Vector3 than it asks for
			local vector = {}
			vector.__index = vector
			vector.__sub = function(p, q)
				local x, y, z = p.X - q.X, p.Y - q.Y, p.Z - q.Z
				return { Magnitude = math.sqrt(x * x + y * y + z * z) }
			end
			local function at(x: number, y: number, z: number)
				return setmetatable({ X = x, Y = y, Z = z }, vector)
			end
			local done = {}
			local places = {}
			for home in DogVisits.HOMES do
				places[home] = { prompts = {} }
				for k = 1, Rules.EACH do
					places[home].prompts[Rules.mark(home, k)] = true
				end
			end
			local workNear = luau.load(near .. "\nreturn workNear", {
				environment = {
					places = places,
					done = done,
					Rules = Rules,
					DogVisits = DogVisits,
					Vector3 = { new = at },
				},
			})() :: (any) -> boolean
			for home, one in DogVisits.HOMES do
				local stand = one.stand
				eq(
					workNear({ Position = at(stand[1], stand[2] + 3, stand[3]) }),
					true,
					`{one.at}: where the guide ends`
				)
				eq(
					workNear({ Position = at(one.dog[1] + 20, one.dog[2] + 3, one.dog[3] + 20) }),
					false,
					`{one.at}: away`
				)
				for k = 1, Rules.EACH do
					done[Rules.mark(home, k)] = 1
				end
				eq(
					workNear({ Position = at(stand[1], stand[2] + 3, stand[3]) }),
					false,
					`{one.at}: all done there`
				)
			end
			eq(workNear(nil), false, "nobody there")

			-- the button itself: only the player's own, and back as soon as it may be
			local parked
			local function bike(owner: number)
				local one = { owner = owner, parked = true }
				local ride = { Enabled = true }
				function ride.IsDescendantOf(_, of)
					return of == parked and one.parked
				end
				one.ride = ride
				function one.GetAttribute(_, name: string)
					return if name == "Owner" then owner else nil
				end
				function one.FindFirstChild(_, name: string, deep: boolean)
					return if name == "RidePrompt" and deep then ride else nil
				end
				return one
			end
			local mine, theirs = bike(7), bike(8)
			parked = {
				GetChildren = function()
					local out = {}
					for _, one in { theirs, mine } do
						if one.parked then
							table.insert(out, one)
						end
					end
					return out
				end,
			}
			local bikeAside = luau.load(beside .. "\nreturn bikeAside", {
				environment = {
					player = { UserId = 7 },
					Workspace = {
						FindFirstChild = function(_, name: string)
							return if name == "Vehicles" then parked else nil
						end,
					},
				},
			})() :: (boolean) -> ()
			bikeAside(false)
			eq(mine.ride.Enabled, true, "on, away from a dog")
			bikeAside(true)
			eq(mine.ride.Enabled, false, "off beside one")
			eq(theirs.ride.Enabled, true, "another player's is left alone")
			mine.ride.Enabled = true -- (parked again: VehicleController puts it on)
			bikeAside(true)
			eq(mine.ride.Enabled, false, "and stays off")
			bikeAside(false)
			eq(mine.ride.Enabled, true, "back when they're done there, or walk away, or give the job up")
			bikeAside(true)
			mine.parked = false -- got on with the button at the top of the screen
			bikeAside(false)
			eq(mine.ride.Enabled, false, "never on while it's ridden")
			mine.parked = true
			eq(
				client:find("places, done = {}, {}\n\tbikeAside(false)", 1, true) ~= nil,
				true,
				"and given back when the visits are cleared away"
			)
		end
	)

	test(
		"Level 16's switch: off, as it is now, nothing of it rings; on, levels go to 16 and its jobs wait no more",
		function()
			eq(Levels.LEVEL_16, OPEN, "Config/Levels")
			for _, id in table.move(FIELD, 1, 3, #SINGLE + 1, table.clone(SINGLE)) do
				eq(Jobs[id].unlockLevel, 16, `{id}: from Level 16`)
				eq(Jobs[id].pending, if OPEN then nil else true, `{id}: waiting`)
			end
			local off, waiting = thrown(true, false)
			eq(off.MAX_LEVEL == 15 and #off.XP_TO_NEXT == 14, true, "off: Level 15 is the last")
			local on, jobs = thrown(true, true)
			eq(on.MAX_LEVEL == 16 and #on.XP_TO_NEXT == 15, true, "on: Level 16 is")
			eq(on.XP_TO_NEXT[15], 8000, "15 to 16: 8,000 XP (proposed; Julie decides)")
			for i = 1, 14 do
				eq(on.XP_TO_NEXT[i], off.XP_TO_NEXT[i], `Level {i}'s XP is as it was`)
			end
			local sixteen = 0
			for id, job in jobs do
				if type(job) == "table" and job.unlockLevel == 16 then
					sixteen += 1
					eq(job.pending, nil, `on: {id} rings`)
				elseif type(job) == "table" and job.unlockLevel and job.unlockLevel ~= 16 then
					eq(job.pending, waiting[id].pending, `on: {id} is as it was`)
				end
			end
			eq(sixteen, 10, "the eight jobs, the field's three stops one of them")
			-- never without Level 15
			local alone, none = thrown(false, true)
			eq(alone.MAX_LEVEL, 14, "not over a closed Level 15")
			eq(none.TheGreen.pending, true, "nor its jobs")
		end
	)

	test(
		"Level 16's field: one property in three stops, the approved pay, side by side, clear of the wedding's place",
		function()
			local property
			for _, one in Properties.LIST do
				property = if one.id == "CenterField" then one else property
			end
			eq(property ~= nil and property.level, 16, "a property of its own")
			eq(property.npcId, "Collins", "Mr. Collins's")
			local last = nil
			for i, id in FIELD do
				local job = Jobs[id]
				eq(job.stopOf, "CenterField", `{id}: one of its stops`)
				eq(
					job.pay == 375 and job.xp == 215 and job.estimatedSeconds == 180,
					true,
					`{id}: $375, 215 XP, 180 s`
				)
				eq(job.minSeconds <= 0.45 * job.estimatedSeconds, true, `{id}: the shortest time`)
				eq(table.find(NPCs.Collins.jobs, id) ~= nil, true, `{id}: Mr. Collins has it`)
				local site
				for _, entry in WorkSites.LIST do
					site = if entry.jobId == id then entry else site
				end
				local area = site.areas[1]
				eq(area.x0 == 94 and area.x1 == 230, true, `{id}: the field's whole width`)
				eq(
					last == nil or math.abs(area.z0 - last) < 0.01,
					true,
					`{id}: it begins where the one before ends`
				)
				last = area.z1
				-- the wedding is set up on the middle one, and they're never on at once
				local holds = false
				for _, entry in WorkSites.LIST do
					holds = holds or (entry.jobId == "WeddingSetup" and entry.property == site.property)
				end
				eq(holds, i == 2, `{id}: shared with the wedding only if it's the middle`)
				if i == 2 then
					for _, mark in EventLayouts.wedding().marks do
						local inside = mark.x > area.x0
							and mark.x < area.x1
							and mark.z > area.z0
							and mark.z < area.z1
						eq(inside, true, `the wedding's {mark.item} at {mark.x}, {mark.z} is on it`)
					end
				end
			end
			-- the four trees on the field stay where they are (nothing planted comes out): the wedding keeps clear of them
			for _, mark in EventLayouts.wedding().marks do
				for _, tree in EventLayouts.FIELD_TREES do
					local away = math.sqrt((mark.x - tree[1]) ^ 2 + (mark.z - tree[2]) ^ 2)
					eq(away >= 12, true, `the wedding's {mark.item} is {away} from a tree`)
				end
			end
		end
	)

	test("Dog Visits: the approved figures, the five dogs, who calls, and what they say", function()
		local job = Jobs.DogVisits
		eq(job.pay == 220 and job.xp == 165 and job.estimatedSeconds == 105, true, "$220, 165 XP, 105 s")
		eq(job.skills.AnimalCare == 90 and job.skills.CustomerService == 10, true, "its skills")
		eq(job.minSeconds <= 0.45 * job.estimatedSeconds, true, "the shortest time")
		eq(#DogVisits.HOMES, 5, "five homes")
		local names, seen = {}, {}
		for _, home in DogVisits.HOMES do
			local dog = NPCs[home.npcId].dog
			eq(dog ~= nil and not seen[home.npcId], true, `{home.npcId}: a dog of their own`)
			seen[home.npcId] = true
			eq(DogWalks.BREEDS[dog.breed].coats[dog.coat] ~= nil, true, `{dog.name}: a look the game has`)
			table.insert(names, dog.name)
		end
		eq(table.concat(names, " "), "Pearl Rusty Maggie Duke Skip", "the approved ones")
		for _, id in { "Ellis", "Young", "Langford" } do
			local npc, site = NPCs[id], nil
			eq(table.find(npc.jobs, "DogVisits") ~= nil, true, `{id} calls about it`)
			for _, line in npc.needs.DogVisits do
				eq(line:find("bowl") ~= nil and line:lower():find("out") ~= nil, true, `{id}: what's to do`)
			end
			for _, entry in WorkSites.LIST do
				site = if entry.jobId == "DogVisits" and entry.address == npc.address then entry else site
			end
			eq(site ~= nil and #site.areas, 5, `{id}: it begins at any of the five`)
		end
		-- "{last} looked sharp all week" is never said of the dogs' visits
		local Dialogue = require("../src/shared/Util/Dialogue")
		for _, id in { "Ellis", "Young", "Langford" } do
			for pick = 1, 3 do
				local said = Dialogue.lineFor(
					NPCs[id],
					"DogVisits",
					{ jobsDone = 1, lastJob = "DogVisits" },
					Jobs,
					function(n)
						return math.min(pick, n)
					end
				)
				eq(said:find("visits", 1, true), nil, `{id}: {said}`)
				eq(#said <= 230, true, `{id}: {#said} letters`)
			end
		end
		eq(JobBar.counted({ dogs = 5, done = 2 }), "2 of 5 dogs")
		eq(select(2, JobBar.counted({ dogs = 5, done = 2 })), "2 of 5")
	end)

	test("Dog Visits: out first, then both bowls, then the ball; every dog is back in time", function()
		eq(Rules.EACH == 5 and Rules.MARKS == 25, true, "five things at five homes")
		for mark = 1, Rules.MARKS do
			local home, kind, throw = Rules.of(mark)
			eq(Rules.mark(home, (mark - 1) % 5 + 1), mark, "numbered home by home")
			eq(
				kind == "Ball" and throw or 1,
				if (mark - 1) % 5 == 4 then 2 else 1,
				`mark {mark}: which throw`
			)
		end
		local done = {}
		eq(Rules.waits(done, 1, 100), 0, "let out at once")
		for mark = 2, 5 do
			eq(Rules.waits(done, mark, 100), nil, "nothing else before that")
		end
		done[1] = 100
		eq(Rules.waits(done, 1, 101), nil, "once only")
		eq(Rules.waits(done, 2, 101) == 0 and Rules.waits(done, 3, 101) == 0, true, "either bowl")
		done[3] = 102
		eq(Rules.waits(done, 4, 120), nil, "no ball with an empty bowl")
		done[2] = 103
		eq(Rules.waits(done, 4, 104), 100 + DogVisits.BACK - 104, "nor before the dog is back")
		eq(Rules.waits(done, 4, 120), 0, "then the ball")
		eq(Rules.waits(done, 5, 120), nil, "one throw at a time")
		done[4] = 120
		eq(Rules.waits(done, 5, 121), DogVisits.FETCH - 1, "until it has brought it back")
		eq(Rules.finished(done, 1) or Rules.count(done) > 0, false, "not done yet")
		done[5] = 130
		eq(Rules.finished(done, 1) and Rules.count(done) == 1, true, "one dog done")
		eq(Rules.waits(done, 26, 130), nil, "no sixth home")

		for home, at in DogVisits.HOMES do
			eq(Rules.takes(home, "Out") <= DogVisits.BACK, true, `{at.at}: back from the grass in time`)
			eq(Rules.takes(home, "Ball") <= DogVisits.FETCH, true, `{at.at}: and with the ball`)
			for _, kind in { "Out", "Ball" } do
				local last, t = at.dog, 0
				while true do
					local trip = Rules.trip(home, kind :: any, t)
					if not trip then
						break
					end
					local x, z = if t == 0 then at.dog[1] else last[1], if t == 0 then at.dog[3] else last[2]
					local moved = math.sqrt((trip.x - x) ^ 2 + (trip.z - z) ^ 2)
					eq(moved <= DogVisits.RUN * 0.05 + 0.01, true, `{at.at}: it never jumps`)
					last, t = { trip.x, trip.z }, t + 0.05
				end
				local away = math.sqrt((last[1] - at.dog[1]) ^ 2 + (last[2] - at.dog[3]) ^ 2)
				eq(away <= DogVisits.RUN * 0.05 + 0.01, true, `{at.at}: and it ends at its door`)
			end
			-- from one place there both bowls and the dog are near enough for their buttons
			for _, spot in { at.food, at.water } do
				local away = math.sqrt((spot[1] - at.dog[1]) ^ 2 + (spot[3] - at.dog[3]) ^ 2)
				eq(away > 1 and away < DogVisits.PROMPT, true, `{at.at}: a bowl beside the dog`)
			end
			local steps = math.sqrt((at.stand[1] - at.dog[1]) ^ 2 + (at.stand[3] - at.dog[3]) ^ 2)
			eq(steps < DogVisits.NEAR - 4, true, `{at.at}: the guide's place is near it`)
			-- where the guide leads, the dog's button shows: with a little to spare, as a player stops about there
			eq(steps <= DogVisits.PROMPT - 2, true, `{at.at}: {steps} studs from the dog`)
			-- and up the steps, if it waits on a porch: the trail knows the way there
			local porch = Porches.at(at.stand[1], at.stand[2], at.stand[3])
			eq(
				porch ~= nil,
				Porches.at(at.dog[1], at.dog[2], at.dog[3]) ~= nil,
				`{at.at}: both on the porch, or neither`
			)
		end

		-- the guide: the nearest, and it doesn't flicker between two
		local one, two = DogVisits.HOMES[1].stand, DogVisits.HOMES[2].stand
		eq((Rules.lead({}, one[1], one[3])), 1, "the one the player is at")
		local mid = (one[3] + two[3]) / 2
		eq(
			(Rules.lead({}, one[1], mid - 4, 1)) == 1 and (Rules.lead({}, one[1], mid - 4, 2)) == 2,
			true,
			"keeps to its own"
		)
		eq((Rules.lead(done, one[1], one[3], 1)), 2, "on to the next once it's done")
	end)

	test(
		"Dog Visits on the real server: five homes from the call to the pay, and nothing out of its turn",
		function()
			local world = require("./server-sandbox").new({
				real = { "JobService" },
				patch = {
					Levels = function(source: string): string
						local out, n = source:gsub("\nLevels%.LEVEL_16 = %a+\n", "\nLevels.LEVEL_16 = true\n")
						eq(n, 1, "the switch")
						return out
					end,
				},
			})
			local JobService = world.service("JobService")
			local data = world.require("src/Server/Data/Template")
			data.TotalXP, data.Bank = 200000, 0
			local p, other = world.join(data), world.join(data)
			for _, id in { "Ellis", "Young", "Langford" } do
				local at = JobService.siteFor(id, "DogVisits", p)
				eq(at ~= nil and JobService.isFree(at, p), true, `{id}: a place to start`)
			end
			local site = JobService.siteFor("Langford", "DogVisits", p)
			eq(JobService.reserve(p, site), true, "Mr. Langford's")
			eq(
				JobService.isFree(JobService.siteFor("Young", "DogVisits", other), other),
				true,
				"Ms. Young's waits for nobody"
			)
			-- the phone rings by Linden Court: the guide leads to the nearest dog, not to the first of the list
			world.moveTo(p, -420, 3, -940)
			JobService.begin(p, { id = "v", npcId = "Langford", jobId = "DogVisits", siteId = site })
			local update = world.last("JobUpdate")
			eq(update.address, "7 Linden Court", "on the way: the nearest home")
			eq(update.stopName, "7 Linden Court", "and on the pin")
			local before = world.data[p].Bank

			local function near(place: { number })
				world.moveTo(p, place[1] + 1, place[2] + 3, place[3])
				world.advance(0.6)
			end
			local visited = {}
			for turn = 1, 5 do
				local target = world.last("JobUpdate").target
				local home = nil
				for h, at in DogVisits.HOMES do
					if math.abs(at.stand[1] - target.X) < 0.1 and math.abs(at.stand[3] - target.Z) < 0.1 then
						home = h
					end
				end
				eq(
					home ~= nil and not visited[home],
					true,
					`turn {turn}: the guide leads to a home that's left`
				)
				visited[home] = true
				local at = DogVisits.HOMES[home]
				world.moveTo(p, target.X, target.Y + 3, target.Z)
				world.advance(1)
				local job = JobService.getJob(p)
				eq(job.phase, "Working", "at work")
				local first = Rules.mark(home, 1)
				local function press(k: number, want: boolean, why: string)
					local mark = first + k - 1
					near(Rules.place(mark))
					world.send(p, "JobAction", { mark })
					world.advance(0.2)
					eq(job.cleared[mark] == true, want, `{at.at}: {why}`)
				end
				press(2, false, "no food before it's out")
				press(1, true, "let out")
				press(4, false, "no ball yet")
				press(2, true, "its food")
				press(3, true, "its water")
				press(4, false, "the ball waits for the dog")
				world.advance(DogVisits.BACK)
				-- from across the lawn it isn't taken
				world.moveTo(p, at.dog[1] + 30, at.dog[2] + 3, at.dog[3])
				world.send(p, "JobAction", { first + 3 })
				eq(job.cleared[first + 3], nil, `{at.at}: not from so far off`)
				press(4, true, "the ball")
				press(5, false, "not twice at once")
				world.advance(DogVisits.FETCH)
				press(5, true, "and again")
				world.advance(1)
				local count = world.last("JobUpdate") and world.last("JobUpdate").count
				if turn < 5 then
					eq(count.dogs == 5 and count.done == turn, true, `{turn} of 5 dogs`)
					eq(world.last("JobUpdate").leading, true, "and on to the next")
					eq(world.last("JobUpdate").stopName ~= nil, true, "by its name")
				end
			end
			world.advance(3)
			eq(JobService.getJob(p), nil, "done")
			eq(world.data[p].Bank - before >= 220, true, "paid")
			for _, said in world.warnings do
				eq(said:find("tick", 1, true) or said:find("DogVisits", 1, true), nil, said) -- (the rest: this map is empty)
			end
		end
	)
end
