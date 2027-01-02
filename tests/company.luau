-- (Level 17, off; docs/business/COMPANY_STEP_1.md) A player's own company, the server's part: what there is to
-- choose (Config/Companies), the rules and the save (Util/CompanyRules), and the service with the game's own calls,
-- jobs, whole properties and money. Run by tests/run.luau, which hands over `bench`: the town whole properties are
-- tested in. Fernway's three visits are all the crescent's here, as that's the property the town has.
return function(given)
	local test, eq, bench = given.test, given.eq, given.bench
	local fs = require("@lune/fs")
	local Sandbox = require("./server-sandbox")
	local V = require("@lune/roblox").Vector3
	local Levels = require("../src/shared/Config/Levels")
	local Companies = require("../src/shared/Config/Companies")
	local Achievements = require("../src/shared/Config/Achievements")
	local Migrations = require("../src/server/Data/Migrations")
	local Template = fs.readFile("src/server/Data/Template.luau")

	local DESK, CONTRACTS = V.new(0, 3, 500), V.new(0, 3, 540)
	local DOORS = { Unit1 = V.new(100, 3, 500), Unit2 = V.new(130, 3, 500) }
	local CRESCENT = V.new(-470, 3, -1080)

	local function copy(v: any): any
		if type(v) ~= "table" then
			return v
		end
		local out = {}
		for key, value in v do
			out[key] = copy(value)
		end
		return out
	end
	local function same(a: any, b: any): boolean
		if type(a) ~= "table" or type(b) ~= "table" then
			return a == b or (a ~= a and b ~= b) -- (what isn't a number is the same as itself here)
		end
		for key, value in a do
			if not same(value, b[key]) then
				return false
			end
		end
		for key in b do
			if a[key] == nil then
				return false
			end
		end
		return true
	end

	-- The town, with the company's service and the real money. `options`: on (Levels.COMPANIES), units (are they
	-- built?), real (Fernway's own three properties), filter (Roblox's answer: "on", "off"), services (stand-ins).
	local function town(options: any?): any
		local o = options or {}
		local state = { filter = o.filter or "on", asked = {}, riding = false, metrics = {}, medals = 0 }
		local TextService = {
			FilterStringAsync = function(_, text: string)
				table.insert(state.asked, text)
				if state.filter == "off" then
					error("the filter can't be reached")
				end
				return {
					GetNonChatStringForBroadcastAsync = function()
						return if text:lower():find("rude") then text:gsub("[Rr]ude", "####") else text
					end,
				}
			end,
		}
		local services = o.services or {}
		services.VehicleService = {
			isRiding = function()
				return state.riding
			end,
		}
		services.MetricsService = {
			event = function(_, name: string, amount: number, ...)
				table.insert(state.metrics, { name = name, amount = amount, ... })
			end,
			cashOut = function(_, amount: number, what: string)
				table.insert(state.metrics, { name = "cashOut", amount = amount, what })
			end,
		}
		services.AchievementService = {
			check = function()
				state.medals += 1
				return {}
			end,
		}
		local world = bench.town(services, true, function(made: any): any
			if services.JobService then
				table.remove(made.real, table.find(made.real, "JobService")) -- (the test's own)
			end
			table.insert(made.real, "EconomyService")
			table.insert(made.real, "CompanyService")
			made.engine = { TextService = TextService }
			made.patch.Levels = function(source: string): string
				local n
				source = source:gsub("\nLevels%.LEVEL_16 = %a+\n", "\nLevels.LEVEL_16 = true\n")
				source, n =
					source:gsub("\nLevels%.COMPANIES = %a+\n", `\nLevels.COMPANIES = {o.on ~= false}\n`)
				eq(n, 1, "the company's switch")
				source, n = source:gsub("and Levels%.LEVEL_16 then 16\n", "and Levels.LEVEL_16 then 20\n")
				eq(n, 1, "the last level")
				return (
					source:gsub(
						"\nexport type LevelInfo",
						"\nfor n = 16, 19 do\n\tLevels.XP_TO_NEXT[n] = 9000\nend\nexport type LevelInfo",
						1
					)
				)
			end
			local function later(source: string): string
				return (source:gsub("task%.defer%(", "task.delay(0, "))
			end
			made.patch.CompanyService = later
			made.patch.CompanyRules = o.rules
			if not o.real then
				made.patch.Companies = function(source: string): string
					local out, n = source:gsub(
						'properties%("WillowCrescent", "LindenApartments", "LindenTownhomes"%)',
						'properties("WillowCrescent", "WillowCrescent", "WillowCrescent")'
					)
					eq(n, 1, "Fernway's visits")
					return if o.companies then o.companies(out) else out
				end
			end
			local ground = made.prepare
			made.prepare = function(w: any)
				ground(w)
				local function point(at: any, place: string, service: string)
					w.part("ServicePoint", at.X, at.Y, at.Z, { PlaceId = place, Service = service })
				end
				point(DESK, "EnterpriseCenter", "BusinessRegistration")
				point(CONTRACTS, "EnterpriseCenter", "CommercialContracts")
				for id, at in if o.units == false then {} else DOORS do
					point(at, "BusinessUnits", id)
				end
			end
			return Sandbox.new(made)
		end)
		world.state = state
		world.epoch = 1798700000
		return world
	end

	-- A save at this level, with cash, and so many jobs of each kind.
	local DONE = { LawnMowing = 14, WindowCleaning = 6, FencePainting = 11, DogWalking = 30 }
	local function saveAt(world: any, level: number, cash: number?, jobs: any?): any
		local levels = world.config("Levels")
		local data = bench.save(world, levels)
		data.TotalXP = levels.xpToReach(level)
		data.Cash, data.Bank = cash or 24300, { Transactions = {} }
		data.Stats.ByJob = copy(jobs or DONE)
		data.Stars = 30
		return data
	end
	-- what this player was sent, newest last
	local function told(world: any, p: any, name: string, from: number?): { any }
		local out = {}
		for i = (from or 0) + 1, #world.sent do
			local one = world.sent[i]
			if one.name == name and one.player == p then
				table.insert(out, one.args)
			end
		end
		return out
	end
	-- a call that's ringing for them is declined
	local function decline(world: any, p: any)
		local sent = told(world, p, "CallUpdate")
		local ringing = if #sent > 0 then sent[#sent][1].ringing else nil
		if ringing then
			world.send(p, "CallAction", "Decline", ringing.id)
		end
	end
	local function act(world: any, p: any, what: string, request: any?): any
		world.advance(0.6) -- (no faster than a phone asks)
		if what == "Start" then
			decline(world, p)
		end
		return world.ask(p, "CompanyAct", what, request)
	end
	local REGISTER = { kind = "Grounds", ready = "LongLawnCompany", price = 2000 }
	local function owner(world: any, level: number?, cash: number?): any
		local p = world.join(saveAt(world, level or 17, cash), DESK)
		local answer = act(world, p, "Register", REGISTER)
		eq(answer.message, nil, "registered")
		world.moveTo(p, CRESCENT.X, CRESCENT.Y, CRESCENT.Z)
		return p
	end
	local function whys(world: any, p: any, from: number?): string
		local out = {}
		for _, args in told(world, p, "CompanyUpdate", from) do
			table.insert(out, args[1])
		end
		return table.concat(out, " ")
	end
	-- an ordinary job, taken as from a call and finished at once
	local function work(world: any, p: any, npcId: string, jobId: string)
		local JobService, CallService = world.service("JobService"), world.service("CallService")
		decline(world, p)
		local siteId = JobService.siteFor(npcId, jobId, p)
		eq(
			siteId ~= nil and CallService.take(p, { jobId = jobId, npcId = npcId, siteId = siteId }),
			true,
			`{jobId}: on it`
		)
		JobService.complete(p, 1)
		world.advance(0.3)
	end

	----------------------------------------------------------------------------------------------------
	test("Company: switched off, and what there is to choose fits the game", function()
		eq(Levels.COMPANIES, false, "off until Julie opens it")
		eq(
			Levels.COMPANIES and Levels.MAX_LEVEL < Companies.LEVEL,
			false,
			"never on while levels stop before 17"
		)
		eq(Achievements.byId.FirstCompany, nil, "its medal isn't in the collection")
		eq(Template:find("Companies", 1, true), nil, "a new save has nothing of it: no new save version")

		-- with everything open to Level 20
		local world = town({ real = true })
		local open, Calls, Jobs, NPCs =
			world.config("Companies"), world.config("Calls"), world.config("Jobs"), world.config("NPCs")
		local Rules = world.require("src/Shared/Util/CompanyRules")
		eq(world.config("Achievements").byId.FirstCompany.name, "Open for Business", "on: the medal's there")
		local ready = {}
		for _, contract in open.CONTRACTS do
			local id = contract.id
			eq(
				open.kindById[contract.kind] ~= nil and NPCs[contract.npcId] ~= nil,
				true,
				`{id}: its kind, its customer`
			)
			eq(
				#contract.visits == 1 or #contract.visits == open.VISITS,
				true,
				`{id}: one visit three times, or three`
			)
			eq(
				contract.levels[1] >= open.LEVEL and contract.levels[1] <= contract.levels[2],
				true,
				`{id}: its levels`
			)
			for _, visit in contract.visits do
				eq(#visit.stops >= 2, true, `{id}: several stops`)
				for _, stop in visit.stops do
					local job = Jobs[stop.jobId]
					eq(#stop.name > 0 and #stop.name <= 26, true, `{id}, {stop.name}: fits a list`)
					if job then
						eq(
							(NPCs[contract.npcId].needs or {})[stop.jobId] ~= nil,
							true,
							`{id}, {stop.jobId}: its customer's own`
						)
						eq(stop.name:find("^[^:]+: "), nil, `{id}: {stop.name} says it once`)
					end
				end
			end
			for after, first in contract.before or {} do
				eq(
					open.jobsOf(contract)[after] and open.jobsOf(contract)[first],
					true,
					`{id}: both are its stops`
				)
			end
			if open.ready(contract) then
				table.insert(ready, id)
				-- all the while it's offered, its jobs would still ring for this player
				for level = contract.levels[1], contract.levels[2] do
					for jobId in open.jobsOf(contract) do
						eq(Calls.inWindow(Jobs[jobId].unlockLevel, level), true, `{id}, {jobId} at {level}`)
					end
				end
			end
		end
		eq(
			table.concat(ready, " "),
			"FernwayProperties CityParks TravelCenter TownHallLanes",
			"with Level 16 open, these could be signed (the Community Center's wait for Level 17's jobs)"
		)
		for _, kind in { "Grounds", "Cleaning", "Property" } do
			for level = 17, 20 do
				local company = { Kind = kind, Contracts = {}, Finished = {}, Ended = {} }
				eq(
					#Rules.offers(company, { level = level, stars = 99 }) > 0
						or (kind ~= "Grounds" and level >= 19),
					true,
					`{kind} at {level}: an offer`
				)
			end
		end
		-- names
		local seen = {}
		for _, one in open.READY do
			eq(Rules.nameProblem(one.name), nil, `{one.name}: as the rules want`)
			eq(seen[one.name] or seen[one.id], nil, `{one.name}: once`)
			seen[one.name], seen[one.id] = true, true
		end
		eq(#open.READY, 18, "six for each kind")
		-- kinds: events, dogs and deliveries are nobody's; an even split goes to the first
		for jobId, kind in
			{
				LawnMowing = "Grounds",
				WindowCleaning = "Cleaning",
				FencePainting = "Property",
				CarWash = "CarCare",
				TravelCenterWindows = "Cleaning",
			}
		do
			eq(open.kindOf(jobId), kind, jobId)
		end
		for _, jobId in { "WeddingSetup", "DogWalking", "GroceryDelivery", "Nothing" } do
			eq(open.kindOf(jobId), nil, `{jobId}: no company's`)
		end
		for _, greeting in open.GREETINGS do
			eq(
				greeting:find("{company}", 1, true) ~= nil and greeting:find("{need}", 1, true) ~= nil,
				true,
				greeting
			)
		end
	end)

	test("Company: switched off, nothing of it is there, for a save that has one either", function()
		local world = town({ on = false })
		local mine = { Open = "1", List = { ["1"] = { Kind = "Later", Anything = { 1, 2 } } } }
		local data = saveAt(world, 17)
		data.Companies = copy(mine)
		local p = world.join(data, DESK)
		world.advance(1)
		eq(same(world.ask(p, "GetCompany"), { open = false }), true, "not open")
		for _, what in
			{
				"Answer",
				"CheckName",
				"Register",
				"Unit",
				"Sign",
				"Start",
				"Later",
				"Skip",
				"End",
				"Rename",
				"Kind",
				"?",
			}
		do
			local answer = world.ask(p, "CompanyAct", what, REGISTER)
			eq(answer.ok == false and answer.reason, "Closed", what)
		end
		work(world, p, "Langford", "WillowYardsOneToThree")
		world.advance(200)
		eq(same(world.data[p].Companies, mine), true, "the save's own part hasn't been touched")
		eq(#told(world, p, "CompanyUpdate"), 0, "and the phone isn't told a thing")
		eq(#world.state.asked, 0, "nor the filter asked")
		eq(world.last("JobReward").company, nil, "no company on the reward")
		for _, line in world.data[p].Bank.Transactions do
			eq(line.reason:find("Company", 1, true), nil, line.reason)
		end
		local prompts = 0
		for _, one in world.workspace:GetDescendants() do
			prompts += if one.Name == "CompanyPrompt" then 1 else 0
		end
		eq(prompts, 0, "no button at a desk")
		bench.noTrouble(world)
	end)

	----------------------------------------------------------------------------------------------------
	test("Company: registering: every refusal in its order, paid once, and a save that goes on", function()
		local world = town()
		local function try(level: number, cash: number, request: any, at: any?): any
			local p = world.join(saveAt(world, level, cash), at or DESK)
			local before = copy(world.data[p])
			local answer = act(world, p, "Register", request)
			eq(answer.view ~= nil and answer.view.open, true, "the answer brings how things stand")
			if not answer.ok then
				local after = copy(world.data[p])
				after.Companies, before.Companies = nil, nil
				if before.Cash ~= before.Cash then
					after.Cash, before.Cash = nil, nil -- (not a number: never equal to itself)
				end
				eq(same(after, before), true, `{answer.reason}: nothing has changed`)
				eq(answer.view.company, nil, `{answer.reason}: no company`)
			end
			world.leave(p)
			return answer
		end
		local function with(change: any): any
			local request = copy(REGISTER)
			for key, value in change do
				request[key] = value
			end
			return request
		end
		local AWAY = V.new(0, 3, 520)
		for _, case in
			{
				-- each has everything wrong that comes after it, too
				{ 16, 0, { kind = "Baking" }, AWAY, "Unknown", "That didn't work. Please try again" },
				{ 16, 0, {}, AWAY, "Unknown" },
				{ 16, 0, with({ kind = "CarCare", price = 1 }), AWAY, "Level", "Opens at Level 17" },
				{
					17,
					0,
					with({ kind = "CarCare", price = 1 }),
					AWAY,
					"NotHere",
					"Come to the registration desk at the Enterprise Center",
				},
				{ 17, 0, with({ kind = "CarCare", price = 1 }), DESK, "Kind", "Opens at Level 18" },
				{ 17, 0, with({ kind = "Cleaning", price = 1 }), DESK, "Jobs", "4 more cleaning jobs first" },
				{ 17, 0, with({ ready = "NoSuchName", price = 1 }), DESK, "Unknown" },
				{
					17,
					0,
					{ kind = "Grounds", name = "Ab", price = 1 },
					DESK,
					"Short",
					"A little longer, please: 3 letters at least",
				},
				{
					17,
					0,
					{ kind = "Grounds", name = "Nobody Has Looked", price = 1 },
					DESK,
					"Name",
					"That name can't be used. Try another",
				},
				{
					17,
					0,
					with({ price = 1 }),
					DESK,
					"Changed",
					"The price has changed. Please have another look",
				},
				{ 17, 1600, REGISTER, DESK, "Funds", "You need $400 more" },
				{ 17, 0 / 0, REGISTER, DESK, "Funds" },
			} :: { any }
		do
			local answer = try(case[1], case[2], case[3], case[4])
			eq(answer.reason, case[5], `{case[5]}`)
			if case[6] then
				eq(answer.message, case[6], `{case[5]}: its words`)
			end
		end

		local p = world.join(saveAt(world, 17), DESK)
		world.advance(1)
		local from = #world.sent
		local answer = act(world, p, "Register", REGISTER)
		eq(answer.ok and answer.view.company.name, "Long Lawn Company", "registered")
		local data = world.data[p]
		eq(data.Cash, 22300, "$2,000, once")
		eq(data.Stats.LifetimeEarnings, 0, "never earnings")
		eq(
			data.Bank.Transactions[1].reason == "Company: registration" and data.Bank.Transactions[1].amount,
			-2000,
			"the Wallet's line"
		)
		eq(whys(world, p, from), "Registered", "the phone is told")
		eq(world.state.medals, 1, "the medal is looked at")
		answer = act(world, p, "Register", REGISTER)
		eq(answer.reason == "Owned" and answer.message, "You already have a company", "a second tap")
		eq(data.Cash, 22300, "paid once")
		eq(
			world.require("src/Shared/Util/AchievementLogic").STATS.CompaniesOwned(data),
			1,
			"what earns the medal"
		)
		-- a broken line in the Wallet: it's paid for and theirs all the same
		local q = world.join(saveAt(world, 17), DESK)
		world.data[q].Bank.Transactions = nil
		eq(act(world, q, "Register", REGISTER).reason, "Unknown", "something broke")
		eq(
			world.data[q].Cash == 22300 and act(world, q, "Register", REGISTER).reason,
			"Owned",
			"paid, and theirs"
		)

		-- the save as it is now: through the loading steps of a server from before companies, and back
		local saved = copy(data)
		local loaded = copy(saved)
		Migrations.run(loaded, loaded.DataVersion)
		eq(same(loaded, saved), true, "carried along as it was")
		world.leave(p)
		p = world.join(loaded, DESK)
		world.advance(1)
		eq(whys(world, p), "State", "told on joining")
		eq(world.ask(p, "GetCompany").company.name, "Long Lawn Company", "and it's all there")
		bench.noTrouble(world)
	end)

	test("Company: requests that make no sense, too many at once, and before the save is there", function()
		local world = town()
		local p = world.join(saveAt(world, 17), DESK)
		for _, raw in
			{
				5,
				"x",
				{ kind = 5 },
				{ kind = ("x"):rep(65) },
				{ price = "2000" },
				{ name = {} },
				{ name = ("x"):rep(500) },
			} :: { any }
		do
			eq(act(world, p, "Register", raw).reason, "Unknown", "a broken request")
		end
		eq(
			act(world, p, "Fly").reason == "Unknown" and act(world, p, nil :: any).reason,
			"Unknown",
			"no such step"
		)
		for _, what in { "Unit", "Sign", "Start", "Later", "Skip", "End", "Rename", "Kind" } do
			local answer = act(world, p, what, { contract = "FernwayProperties" })
			eq(
				answer.reason == "Company" and answer.message,
				"Register your company first, at the Enterprise Center",
				what
			)
		end
		local busy = 0
		for _ = 1, 20 do
			busy += if world.ask(p, "CompanyAct", "Start").reason == "Busy" then 1 else 0
		end
		eq(busy >= 12, true, "one moment")
		world.advance(20)
		local data = world.data[p]
		world.data[p] = nil
		eq(world.ask(p, "GetCompany"), nil, "no save yet: nothing")
		eq(act(world, p, "Register", REGISTER).message, "Your save is still loading", "and no step")
		world.data[p] = data
		bench.noTrouble(world)
	end)

	----------------------------------------------------------------------------------------------------
	test(
		"Company: a name of their own: the game's rules, Roblox's filter once a minute, and after a rejoin",
		function()
			local world = town()
			local state = world.state
			local p = world.join(saveAt(world, 17), DESK)
			local function check(name: string): any
				return act(world, p, "CheckName", { name = name })
			end
			for name, reason in
				{
					["Ab"] = "Short",
					["  A & B  "] = "Short",
					["A Name That Is Far Too Long"] = "Long",
					["Green#Gate"] = "Letters",
					["Café Lawns"] = "Letters",
					["Lawns\nLawns"] = "",
				}
			do
				local answer = check(name)
				if reason ~= "" then
					eq(answer.reason, reason, name)
				end
			end
			eq(
				table.concat(state.asked, "|"),
				"Lawns Lawns",
				"the game's own rules come first: asked only about the good one"
			)
			local soon = check("Maple & Son")
			eq(soon.reason, "Soon", "one a minute")
			local seconds = tonumber(
				soon.message:match("^You can check another name in (%d+) seconds, or pick a ready one$")
			)
			eq(seconds ~= nil and seconds > 50 and seconds <= 60, true, soon.message)
			eq(check("Lawns Lawns").ok and #state.asked, 1, "one that's known to be fine isn't asked again")
			world.advance(61)
			eq(check("Rude Lawns").reason == "Name" and #state.asked, 2, "one that may not be shown")
			eq(check("Rude Lawns").reason == "Name" and #state.asked, 2, "nor asked again")
			world.advance(61)
			eq(check("  Maple   & Son’s ").ok, true, "spaces and a curly apostrophe are put right")
			eq(state.asked[3], "Maple & Son's", "as it'll be kept")
			local answer =
				act(world, p, "Register", { kind = "Grounds", name = "Maple & Son's", price = 2000 })
			eq(answer.ok and answer.view.company.name, "Maple & Son's", "registered under it")

			-- back later: not shown before the filter has answered again; its kind's name until then
			local data = world.data[p]
			state.filter = "off"
			world.leave(p)
			p = world.join(data, DESK)
			world.advance(1)
			eq(world.ask(p, "GetCompany").company.name, "Grounds Care", "can't be checked: the kind's name")
			answer = check("Another Name")
			eq(
				answer.reason == "NoFilter" and answer.message,
				"Names can't be checked right now. Pick a ready one, and change it later for free",
				"nor can a new one"
			)
			state.filter = "on"
			world.advance(31)
			eq(world.ask(p, "GetCompany").company.name, "Maple & Son's", "asked again by itself: it passes")
			eq(whys(world, p):find("State State", 1, true) ~= nil, true, "and the phone is told")
			-- changing it is free
			local cash = data.Cash
			eq(
				act(world, p, "Rename", { name = "maple & son's" }).reason,
				"Name",
				"never one that hasn't been asked about"
			)
			eq(
				act(world, p, "Rename", { name = "Maple & Son's" }).message,
				"That's its name already",
				"its name already"
			)
			eq(
				act(world, p, "Rename", { ready = "TallOakGrounds" }).view.company.name,
				"Tall Oak Grounds",
				"a ready one"
			)
			eq(act(world, p, "Rename", { ready = "TallOakGrounds" }).reason, "Same", "already")
			eq(act(world, p, "Rename", {}).reason == "Unknown" and data.Cash, cash, "for free")
			eq(data.Companies.List["1"].Name, "", "the typed one isn't kept beside it")
			bench.noTrouble(world)
		end
	)

	test("Company: the unit and the kind", function()
		local world = town()
		local p = owner(world, 17, 4900)
		local function unit(id: string?, price: number?): any
			return act(world, p, "Unit", { unit = id, price = price or 3000 })
		end
		local place = world.ask(p, "GetCompany").places.unit
		eq(place.name == "Commerce Way" and place.at[1], 100, "the way to one that's free")
		eq(unit("Unit9").reason, "Unknown", "no such unit")
		local answer = unit("Unit1")
		eq(answer.reason == "NotHere" and answer.message, "Come to the unit's door", "at its door")
		world.moveTo(p, 100, 3, 508)
		eq(unit("Unit1", 1).reason, "Changed", "another price")
		answer = unit("Unit1")
		eq(answer.reason == "Funds" and answer.message, "You need $100 more", "$2,900 left")
		world.data[p].Cash = 3000
		answer = unit("Unit1")
		eq(answer.ok and answer.view.company.unit.name, "Unit 1", "theirs")
		eq(world.data[p].Cash == 0 and world.data[p].Bank.Transactions[1].reason, "Company: the unit", "paid")
		eq(unit("Unit1").message, "You already have a unit", "once")
		eq(world.ask(p, "GetCompany").places.unit.name, "Unit 1", "the way to their own")
		-- two with the same unit: each has their own copy of it, and the way goes to one nobody here has
		local q = owner(world)
		eq(world.ask(q, "GetCompany").places.unit.at[1], 130, "the next one first")
		world.moveTo(q, 100, 3, 500)
		eq(act(world, q, "Unit", { unit = "Unit1", price = 3000 }).ok, true, "but the same one is fine too")
		-- the kind: free, at the desk, between contracts, with the experience
		local function kind(id: string?): any
			return act(world, q, "Kind", { kind = id })
		end
		eq(
			kind("Baking").reason == "Unknown" and kind("Grounds").message,
			"That's its kind already",
			"already"
		)
		eq(kind("Property").reason, "NotHere", "at the desk")
		world.moveTo(q, DESK.X, DESK.Y, DESK.Z)
		eq(
			kind("Cleaning").message == "4 more cleaning jobs first" and kind("CarCare").message,
			"Opens at Level 18",
			"experience"
		)
		eq(act(world, q, "Sign", { contract = "FernwayProperties" }).ok, true, "a contract")
		answer = kind("Property")
		eq(
			answer.reason == "Contract" and answer.message,
			"Between contracts only: finish or end yours first",
			"not now"
		)
		eq(act(world, q, "End", { contract = "FernwayProperties" }).ok, true, "ended")
		answer = kind("Property")
		eq(answer.ok and answer.view.company.kind, "Property", "changed")
		eq(answer.view.company.name, "Long Lawn Company", "the name stays")
		-- the units aren't built yet: nowhere to send anybody
		local early = town({ units = false })
		local r = owner(early)
		eq(early.ask(r, "GetCompany").places.unit, nil, "no way to one")
		eq(act(early, r, "Unit", { unit = "Unit1", price = 3000 }).reason, "NotHere", "nor one to buy")
		bench.noTrouble(world)
	end)

	----------------------------------------------------------------------------------------------------
	local FERNWAY = { contract = "FernwayProperties" }
	local YARDS = { "WillowYardsOneToThree", "WillowYardsFourToSix", "WillowYardsSevenToNine" }
	-- the visit's stop that's on, finished at once; then the next, if one follows
	local function finish(world: any, p: any, n: number?)
		for i = 1, n or 1 do
			eq(world.service("JobService").getJob(p) ~= nil, true, `stop {i}: on it`)
			world.service("JobService").complete(p, 1)
			world.advance(world.config("Companies").NEXT_STOP_SECONDS + 1)
		end
	end
	local function contractOf(world: any, p: any): any
		return world.ask(p, "GetCompany").company.contracts[1]
	end

	test("Company: a contract from signing it to its last stop, on the game's own jobs", function()
		local world = town()
		local JobService, CallService = world.service("JobService"), world.service("CallService")
		local p = owner(world)
		local data = world.data[p]
		local company = world.ask(p, "GetCompany").company
		eq(#company.offers == 1 and company.offers[1].id, "FernwayProperties", "the kind's first, alone")
		eq(company.offers[1].pay == 845 * 3 and #company.offers[1].visits, 3, "what it pays in all")
		eq(
			act(world, p, "Sign", { contract = "TownHallLanes" }).message,
			"That contract isn't open right now",
			"another kind's"
		)
		eq(act(world, p, "Sign", { contract = "Baking" }).reason, "Unknown", "no such")
		eq(act(world, p, "Start", FERNWAY).message, "Sign a contract first", "nothing's signed")
		local answer = act(world, p, "Sign", FERNWAY)
		eq(answer.ok and answer.view.company.contracts[1].visit, 1, "signed")
		eq(data.Contacts.Langford.unlocked, true, "they know each other")
		eq(act(world, p, "Sign", FERNWAY).message, "You've signed this one", "once")
		eq(
			act(world, p, "Sign", { contract = "CityParks" }).message,
			"Finish the contract you have first",
			"one at a time"
		)
		eq(act(world, p, "Skip", FERNWAY).message, "This visit hasn't started", "nothing to skip")
		-- nobody else calls about its jobs, nor is the crescent waiting as a whole property
		local callable = CallService.callableJobs(p)
		for _, jobId in YARDS do
			eq(callable[jobId], nil, `{jobId}: nobody calls`)
		end
		eq(callable.LawnMowing, true, "other mowing does ring")

		-- the first stop
		answer = act(world, p, "Start", FERNWAY)
		eq(answer.ok and answer.view.company.contracts[1].begun, true, "begun")
		local job = JobService.getJob(p)
		eq(job ~= nil and job.visit == "FernwayProperties" and job.phase, "Travel", "on the way")
		local card = world.last("JobUpdate")
		eq(
			card.company == "Long Lawn Company" and card.stop.name,
			"Willow Crescent",
			"the card says whose, and where"
		)
		eq(
			card.stop.at == 1 and card.stop.of == 3 and card.stop.total == 845 and card.stop.free,
			true,
			"stop 1 of 3"
		)
		eq(act(world, p, "Start", FERNWAY).message, "Finish this job first", "once")
		local from = #world.sent
		bench.mow(world, p)
		local pay = world.config("Jobs")[job.jobId].pay
		local line = data.Bank.Transactions[#data.Bank.Transactions]
		for _, one in data.Bank.Transactions do
			line = if one.itemId == nil and one.reason:find("^Job") then one else line
		end
		eq(
			line.amount == pay and line.reason,
			`Job, Company: {world.config("Jobs")[job.jobId].displayName}`,
			"the Wallet's line"
		)
		local shown = world.last("BankHistory")
		local found = 0
		for _, one in shown do
			found += if one.reason
					== `Job, Long Lawn Company: {world.config("Jobs")[job.jobId].displayName}`
				then 1
				else 0
			eq(one.reason:find("Job, Company", 1, true), nil, "never shown as it's saved")
		end
		eq(found, 1, "under the company's name")
		local reward = told(world, p, "JobReward", from)[1][1]
		eq(reward.stop.of == 3 and reward.company, "Long Lawn Company", "the reward card too")
		eq(whys(world, p, from), "Stop", "the phone is told, once")
		eq(contractOf(world, p).next == true and contractOf(world, p).left, 845 - pay, "the next one follows")
		eq(
			data.Properties == nil or next(data.Properties.Done or {}) == nil,
			true,
			"the whole property isn't touched"
		)
		eq(CallService.goesOn(p) and not CallService.follows(p), true, "and it's no property's stop")

		-- by itself, without a call; and "Carry on later": for nothing
		world.advance(world.config("Companies").NEXT_STOP_SECONDS + 1)
		local second = JobService.getJob(p)
		eq(second ~= nil and second.jobId ~= job.jobId and world.last("JobUpdate").stop.at, 2, "on to stop 2")
		local stars, cash = data.Stars, data.Cash
		answer = act(world, p, "Later", FERNWAY)
		eq(
			answer.ok and JobService.getJob(p) == nil and answer.view.company.contracts[1].begun,
			true,
			"put aside"
		)
		eq(data.Stars == stars and data.Cash, cash, "for nothing")
		eq(contractOf(world, p).next, nil, "nothing follows by itself")
		-- calls carry on, never about its yards, as one job or as a whole property
		local rung = 0
		for _ = 1, 400 do
			world.advance(1)
			local now = world.last("CallUpdate").ringing
			if now then
				rung += 1
				eq(now.property == nil or now.property.name ~= "Willow Crescent", true, "not the crescent")
				eq(table.find(YARDS, now.jobId), nil, "nor its yards")
				world.send(p, "CallAction", "Decline", now.id)
			end
		end
		eq(rung >= 2, true, "calls carry on")

		-- away and back; and on, with the nearest that's left
		world.leave(p)
		p = world.join(data, V.new(-500 + 8 * 30, 3, -1080))
		world.advance(1)
		local at = contractOf(world, p)
		eq(at.begun and at.visit == 1 and at.left, 845 - pay, "after a rejoin it's where it was")
		answer = act(world, p, "Start", FERNWAY)
		local third = JobService.getJob(p)
		eq(answer.ok and third.jobId, "WillowYardsSevenToNine", "the nearest that's left")
		-- once it's being worked: as any job
		local start = world.last("JobUpdate").target
		world.moveTo(p, start.X, start.Y + 3, start.Z)
		world.advance(world.config("Properties").LATER_SECONDS + 1)
		eq(third.phase, "Working", "at work")
		for _, what in { "Later", "Skip", "End", "Start" } do
			eq(act(world, p, what, FERNWAY).message, "Finish this job first", `{what}: not now`)
		end
		world.send(p, "JobCommand", "Quit")
		world.advance(0.3)
		local quit = world.state.metrics[#world.state.metrics]
		eq(
			JobService.getJob(p) == nil and quit.name == "JobQuit" and quit[1],
			third.jobId,
			"quit, as any job is"
		)
		eq(contractOf(world, p).begun and contractOf(world, p).left, 845 - pay, "the visit isn't lost")

		-- to the end of the visit
		eq(act(world, p, "Start", FERNWAY).ok, true, "on we go")
		from = #world.sent
		finish(world, p, 2)
		at = contractOf(world, p)
		eq(at.visit == 2 and not at.begun and #at.stops == 3 and at.left, 845, "visit 2 is next")
		eq(JobService.getJob(p) == nil and not CallService.goesOn(p), true, "nothing follows")
		eq(whys(world, p, from), "Stop Stop Stop", "each stop, and the one that followed by itself")
		answer = act(world, p, "Start", FERNWAY)
		eq(answer.reason == "Wait" and answer.message, "Ready after 3 more jobs", "other work first")
		-- three jobs: of any kind, one at a time
		for n = 2, 0, -1 do
			from = #world.sent
			work(world, p, "Henderson", "LawnMowing")
			eq(world.ask(p, "GetCompany").company.wait, n, `{n} to go`)
			eq(whys(world, p, from), "Books", "the phone is told")
		end
		for visit = 2, 3 do
			data.Companies.List["1"].Wait = 0
			from = #world.sent
			eq(act(world, p, "Start", FERNWAY).ok, true, `visit {visit}`)
			finish(world, p, 3)
		end
		company = world.ask(p, "GetCompany").company
		eq(#company.contracts == 0 and company.finished[1].times, 1, "finished")
		local over = nil
		for _, args in told(world, p, "CompanyUpdate", from) do
			over = if args[1] == "Finished" then args[3] else over
		end
		eq(
			over ~= nil and over.name == "Fernway's properties" and over.npcId == "Langford" and over.pay,
			845 * 3,
			"told, with what it paid"
		)
		eq(
			company.offers[1].id == "CityParks" and company.offers[2].id,
			"FernwayProperties",
			"two to choose from now, the new one first"
		)
		-- the books are the Wallet's own money
		local books = company.books.all
		eq(books.jobs == 12 and books.visits, 3, "nine stops, three jobs, three visits")
		eq(
			books.came == 845 * 3 + 3 * world.config("Jobs").LawnMowing.pay and books.kept,
			books.came,
			"each job's pay"
		)
		eq(data.Stats.BaseEarnings, books.came, "as the save has it")
		eq(
			company.books.week.came == books.came and #company.books.lines,
			12,
			"this week's, and the last lines"
		)
		eq(
			company.wall[1].npcId == "Langford" and company.wall[1].jobs == 9 and company.wall[2].jobs,
			3,
			"the wall"
		)
		for _, jobId in YARDS do
			eq(data.Stats.ByJob[jobId], 3, `{jobId}: counts as a job`)
		end
		bench.noTrouble(world)
	end)

	test("Company: ended, left and put off ten times over, nothing is won by it", function()
		local world = town()
		local JobService = world.service("JobService")
		local p = owner(world)
		local data = world.data[p]
		local cash = data.Cash
		-- signed and ended before it began: free, and it may be signed again
		for _ = 1, 10 do
			eq(
				act(world, p, "Sign", FERNWAY).ok and act(world, p, "End", FERNWAY).ok,
				true,
				"signed, and ended"
			)
		end
		eq(data.Cash == cash and data.Companies.List["1"].Wait, 0, "nothing for it")
		eq(data.Companies.List["1"].Ended.FernwayProperties, 10, "counted")
		eq(#world.ask(p, "GetCompany").company.offers, 2, "the first needn't come first any more")
		-- begun: the next visit waits, whoever's it is
		eq(act(world, p, "Sign", FERNWAY).ok and act(world, p, "Start", FERNWAY).ok, true, "begun")
		eq(act(world, p, "End", FERNWAY).ok and JobService.getJob(p) == nil, true, "ended on the way: free")
		act(world, p, "Sign", FERNWAY)
		eq(act(world, p, "Start", FERNWAY).message, "Ready after 3 more jobs", "but other work comes first")
		-- skipped right after it began: used
		data.Companies.List["1"].Wait = 0
		eq(act(world, p, "Start", FERNWAY).ok and act(world, p, "Skip", FERNWAY).ok, true, "skipped")
		eq(JobService.getJob(p) == nil and contractOf(world, p).visit, 2, "it counts as used")
		eq(data.Companies.List["1"].Wait, 3, "and the wait starts")
		-- skipped between two stops: what's done stays paid, nothing follows
		data.Companies.List["1"].Wait = 0
		act(world, p, "Start", FERNWAY)
		JobService.complete(p, 1)
		world.advance(0.5)
		eq(contractOf(world, p).next, true, "one follows")
		eq(act(world, p, "Skip", FERNWAY).ok, true, "skipped")
		world.advance(world.config("Companies").NEXT_STOP_SECONDS + 2)
		eq(JobService.getJob(p) == nil and contractOf(world, p).visit, 3, "nothing came")
		-- the last one skipped: the contract is over, ended, never finished
		data.Companies.List["1"].Wait = 0
		act(world, p, "Start", FERNWAY)
		eq(act(world, p, "Skip", FERNWAY).ok, true, "the last one left")
		local company = world.ask(p, "GetCompany").company
		eq(#company.contracts == 0 and #company.finished, 0, "over, and not finished")
		eq(company.books.all.jobs == 1 and company.books.all.visits, 0, "one stop in the books, no visit")
		-- a stop can't be done twice for the same visit, however it's asked for
		data.Companies.List["1"].Wait = 0
		act(world, p, "Sign", FERNWAY)
		act(world, p, "Start", FERNWAY)
		local job = JobService.getJob(p)
		JobService.complete(p, 1)
		JobService.complete(p, 1)
		eq(
			data.Companies.List["1"].Books.Jobs == 2
				and data.Companies.List["1"].Contracts.FernwayProperties.Done[job.jobId],
			true,
			"once"
		)
		bench.noTrouble(world)
	end)

	----------------------------------------------------------------------------------------------------
	-- Employees (docs/business/COMPANY_HIRING.md). Hiring itself isn't built, so a test puts them in the save.
	----------------------------------------------------------------------------------------------------
	local function hire(data: any, ...: string)
		local team = { Places = {}, People = {} }
		for i, id in { ... } do
			team.Places[i] = { At = i, Price = 2500, Currency = "Cash" }
			team.People[id] = { At = i, Here = true, Stops = 0, Earned = 0, Last = "" }
		end
		data.Companies.List["1"].Team = team
	end
	-- everything in a save that only the player's own work may change
	local function own(data: any): any
		local stats = copy(data.Stats)
		local contacts = copy(data.Contacts)
		for _, one in contacts do
			one.metAt, one.lastJobAt = nil, nil -- (the time of day)
		end
		return {
			stats = stats,
			skills = copy(data.SkillXP),
			records = copy(data.SkillStats),
			stars = data.Stars,
			weekly = copy(data.Weekly),
			goals = copy(data.Goals),
			contacts = contacts,
		}
	end

	test(
		"Company: an employee's job is done with the visit's last stop: 75% of its pay, and all of its XP",
		function()
			local world = town()
			local Jobs, NPCs, Economy =
				world.config("Jobs"), world.config("NPCs"), world.require("src/Shared/Config/Economy")
			local open = world.config("Companies")
			local JobService, CallService = world.service("JobService"), world.service("CallService")
			local told_ = 0
			JobService.onCompleted(function()
				told_ += 1
			end)
			-- two owners, the same but for who works there
			local p, alone = owner(world, 20), owner(world, 20)
			local data, other = world.data[p], world.data[alone]
			hire(data, "Ben", "Nora")
			act(world, p, "Sign", FERNWAY)
			eq(data.Companies.List["1"].Contracts.FernwayProperties.Team, nil, "signed: nobody's at work yet")
			eq(act(world, p, "Start", FERNWAY).ok, true, "begun")
			local team = copy(data.Companies.List["1"].Contracts.FernwayProperties.Team)
			eq(team.Ben ~= nil and team.Nora ~= nil, true, "each has a job of their own")
			eq(
				team.Ben.Job ~= team.Nora.Job and team.Ben.From ~= team.Nora.From,
				true,
				"not the same, nor there"
			)
			local quiet, kept, xp, wages = CallService.signedJobs(p), 0, 0, 0
			for id, one in team do
				local job = Jobs[one.Job]
				eq(
					job.pay >= 220 and job.pay <= 315 and job.unlockLevel >= 13,
					true,
					`{id}: an ordinary-size job`
				)
				eq(
					open.kindOf(one.Job) == "Grounds" and job.stopOf,
					nil,
					`{id}: the company's kind, no property's`
				)
				eq(
					one.From ~= "Langford" and NPCs[one.From].needs[one.Job] ~= nil,
					true,
					`{id}: their customer's own`
				)
				eq(quiet[one.Job], true, `{id}: nobody calls the player about it meanwhile`)
				local wage, company = Economy.splitPay(job.pay)
				wages, kept, xp = wages + wage, kept + company, xp + job.xp
			end

			-- two stops in: the player's own pay and XP, and nothing else
			local before, cash, total = own(data), data.Cash, data.TotalXP
			local function paid(from: number): (number, number)
				local sum, points = 0, 0
				for _, args in told(world, p, "JobReward", from) do
					sum += args[1].total
					points += args[1].xp
				end
				return sum, points
			end
			local from = #world.sent
			local Rules = world.require("src/Shared/Util/CompanyRules")
			for left = 3, 2, -1 do
				local jobId = JobService.getJob(p).jobId
				eq(
					Rules.teamXp(data, "FernwayProperties", jobId, world.epoch),
					0,
					`{left} to go: none of it's due`
				)
				finish(world, p, 1)
			end
			local due = Rules.teamXp(data, "FernwayProperties", JobService.getJob(p).jobId, world.epoch)
			eq(due, xp, "with the last one it is")
			local mine, points = paid(from)
			eq(
				data.Cash == cash + mine and data.TotalXP,
				total + points,
				"nothing of theirs before the last stop"
			)
			eq(
				same(data.Companies.List["1"].Contracts.FernwayProperties.Team, team),
				true,
				"they're still at it"
			)

			-- the last one
			finish(world, p, 1)
			mine, points = paid(from)
			eq(data.Cash, cash + mine + kept, "75% of each job's pay")
			eq(data.TotalXP, total + points + xp, "and all of its XP")
			local company = data.Companies.List["1"]
			eq(company.Contracts.FernwayProperties.Team, nil, "and that was it")
			for id, one in team do
				local person, _, part = company.Team.People[id], Economy.splitPay(Jobs[one.Job].pay)
				eq(person.Stops == 1 and person.Earned == part and person.Last, one.Job, `{id}: one more`)
				eq(company.Served[one.From], 1, `{id}: on the wall`)
			end
			eq(
				company.Books.Jobs == 5 and company.Books.Visits == 1 and company.Books.Wages,
				wages,
				"the books"
			)
			eq(company.Books.In, 845 + wages + kept, "each job's whole pay came in")
			eq(
				company.Books.Week.In == company.Books.In and company.Books.Week.Wages,
				wages,
				"this week's too"
			)
			local lines = 0
			for _, line in company.Books.Lines do
				if line.By then
					lines += 1
					eq(
						line.Job == team[line.By].Job and line.From,
						team[line.By].From,
						`{line.By}: their line`
					)
				end
			end
			eq(lines, 2, "a line for each")
			local wallet = {}
			for _, line in data.Bank.Transactions do
				wallet[line.reason] = line.amount
				eq(
					line.reason:find("^Job: .*Ben") or line.reason:find("^Job, .*Ben"),
					nil,
					"never as the player's own"
				)
			end
			for id, one in team do
				local _, part = Economy.splitPay(Jobs[one.Job].pay)
				eq(wallet[`Company: {Jobs[one.Job].displayName} ({id})`], part, `{id}: in the Wallet`)
			end
			eq(world.last("BankHistory")[1].reason, data.Bank.Transactions[1].reason, "and the phone has it")

			-- the same three stops by the one without employees: nothing else is any different
			act(world, alone, "Sign", FERNWAY)
			eq(act(world, alone, "Start", FERNWAY).ok, true, "begun")
			finish(world, alone, 3)
			eq(other.Companies.List["1"].Contracts.FernwayProperties.Visit, 2, "a visit done")
			local a, b = own(data), own(other)
			eq(a.stats.JobsCompleted == b.stats.JobsCompleted and told_, 6, "three jobs each")
			eq(same(a, before), false, "(their own work counts)")
			for what in a do
				a.stats.PlaySeconds, b.stats.PlaySeconds = nil, nil
				eq(same(a[what], b[what]), true, `{what}: only the player's own work`)
			end
			eq(
				data.TotalXP - other.TotalXP == xp and data.Cash - other.Cash,
				kept,
				"only the XP and the cash"
			)
			bench.noTrouble(world)
		end
	)

	test("Company: an employee's job is given once, however a visit is left, quit or come back to", function()
		local world = town()
		local Jobs = world.config("Jobs")
		local JobService = world.service("JobService")
		local p = owner(world, 20)
		local data = world.data[p]
		hire(data, "Ben", "Ruth")
		act(world, p, "Sign", FERNWAY)
		local company = function(): any
			return data.Companies.List["1"]
		end
		local function team(): any
			return copy(company().Contracts.FernwayProperties.Team)
		end
		local function gone()
			JobService.dropFor(p)
			world.leave(p)
			p = world.join(data, CRESCENT)
			world.advance(1)
		end
		local function stops(): number
			return company().Team.People.Ben.Stops + company().Team.People.Ruth.Stops
		end
		-- begun, and left in every way there is: the same jobs wait, and nothing is given for them
		act(world, p, "Start", FERNWAY)
		local theirs, total, cash = team(), data.TotalXP, data.Cash
		eq(theirs.Ben ~= nil and theirs.Ruth ~= nil, true, "at work")
		for round = 1, 10 do
			for _, way in { "later", "quit", "gone" } do
				if way == "later" then
					act(world, p, "Later", FERNWAY)
				elseif way == "quit" then
					world.send(p, "JobCommand", "Quit")
					world.advance(0.3)
				else
					gone()
				end
				eq(JobService.getJob(p), nil, `{round}, {way}: off it`)
				eq(same(team(), theirs), true, `{round}, {way}: the same jobs wait`)
				eq(act(world, p, "Start", FERNWAY).ok, true, `{round}, {way}: on again`)
				eq(same(team(), theirs), true, `{round}, {way}: no better ones`)
			end
		end
		eq(data.TotalXP == total and data.Cash == cash and stops(), 0, "and nothing's given for it")
		-- one stop, then the rest left: nothing of theirs
		local first = JobService.getJob(p).jobId
		JobService.complete(p, 1)
		world.advance(0.5)
		total += Jobs[first].xp
		eq(act(world, p, "Skip", FERNWAY).ok and data.TotalXP, total, "the rest of the visit left")
		eq(company().Contracts.FernwayProperties.Team == nil and stops(), 0, "theirs ended with it")
		-- a whole visit; its last stop finished again and again, and left right after
		company().Wait = 0
		act(world, p, "Start", FERNWAY)
		theirs = team()
		finish(world, p, 2)
		for _ = 1, 5 do
			gone()
			eq(same(team(), theirs) and stops(), 0, "between two stops: still waiting")
			eq(act(world, p, "Start", FERNWAY).ok, true, "back at the last one")
		end
		total = data.TotalXP
		local last = JobService.getJob(p)
		for _ = 1, 5 do
			JobService.complete(p, 1)
		end
		total += Jobs[last.jobId].xp + Jobs[theirs.Ben.Job].xp + Jobs[theirs.Ruth.Job].xp
		eq(data.TotalXP == total and stops(), 2, "once")
		cash = data.Cash
		gone()
		eq(data.TotalXP == total and data.Cash == cash and stops(), 2, "and never again")
		-- the rules themselves, asked again about the same stop
		local Rules = world.require("src/Shared/Util/CompanyRules")
		local again = { jobId = last.jobId, npcId = "Langford", pay = 300, visit = "FernwayProperties" }
		eq(Rules.teamXp(data, "FernwayProperties", last.jobId, world.epoch), 0, "nothing's left to give")
		Rules.jobDone(data, again, world.epoch)
		eq(data.TotalXP == total and data.Cash == cash and stops(), 2, "a stop of a visit that's over")
		-- ended with the visit begun, and signed again
		company().Contracts.FernwayProperties.Done = {}
		company().Wait = 0
		for _ = 1, 10 do
			eq(act(world, p, "Start", FERNWAY).ok, true, "begun")
			eq(act(world, p, "End", FERNWAY).ok, true, "ended")
			eq(act(world, p, "Sign", FERNWAY).ok, true, "signed again")
			eq(act(world, p, "Start", FERNWAY).reason, "Wait", "other work first")
			company().Wait = 0
		end
		eq(data.TotalXP == total and data.Cash == cash and stops(), 2, "nothing for any of it")
		-- hired in the middle of a visit: they start with the next one
		act(world, p, "Start", FERNWAY)
		act(world, p, "Later", FERNWAY)
		hire(data, "Ben", "Nora")
		company().Contracts.FernwayProperties.Team = nil
		act(world, p, "Start", FERNWAY)
		eq(team(), nil, "nobody starts halfway")
		finish(world, p, 3)
		eq(company().Team.People.Ben.Stops + company().Team.People.Nora.Stops, 0, "so nothing for it")
		bench.noTrouble(world)
	end)

	test(
		"Company: an employee's XP that brings a level shows on the same reward, with one level-up",
		function()
			local world = town()
			local Jobs, levels = world.config("Jobs"), world.config("Levels")
			local JobService = world.service("JobService")
			local p = owner(world, 18)
			local data = world.data[p]
			hire(data, "Nora")
			act(world, p, "Sign", FERNWAY)
			act(world, p, "Start", FERNWAY)
			finish(world, p, 2)
			local theirs = Jobs[data.Companies.List["1"].Contracts.FernwayProperties.Team.Nora.Job].xp
			local stop = Jobs[JobService.getJob(p).jobId].xp
			-- the player's own stop isn't enough by itself: one XP short
			data.TotalXP = levels.xpToReach(19) - stop - 1
			local from = #world.sent
			JobService.complete(p, 1)
			world.advance(0.3)
			local rewards = told(world, p, "JobReward", from)
			eq(#rewards == 1 and rewards[1][1].xp, stop, "the reward's XP is their own stop's")
			eq(rewards[1][1].leveledUp and rewards[1][1].level, 19, "and the level is where they are now")
			eq(data.TotalXP, levels.xpToReach(19) - 1 + theirs, "what's over is kept")
			eq(levels.ofData(data).level, 19, "one level")
			bench.noTrouble(world)
		end
	)

	test("Company: 1,000 visits for each kind and level: an employee always has a job that fits", function()
		local world = town()
		local Rules, Jobs, NPCs, open =
			world.require("src/Shared/Util/CompanyRules"),
			world.config("Jobs"),
			world.config("NPCs"),
			world.config("Companies")
		local seed = 11
		local function dice(n: number): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed // 65536 % n + 1
		end
		local now = 1798700000
		for _, contract in open.CONTRACTS do
			if not open.ready(contract) then
				continue
			end
			for level = 18, 20 do
				local me = { level = level, stars = 99 }
				local people = if level >= 20 then { "Ben", "Ruth" } else { "Ben" }
				local data = saveAt(world, level)
				data.Companies = {
					Open = "1",
					List = { ["1"] = { Kind = contract.kind, Ready = "", Name = "", Contracts = {} } },
				}
				hire(data, table.unpack(people))
				local given, last, rounds = {}, {}, 1000
				for _ = 1, rounds do
					local company = data.Companies.List["1"]
					company.Contracts[contract.id] = { At = 1, Visit = 1, Started = false, Done = {} }
					Rules.started(data, contract.id, now, me, dice)
					local team = (Rules.find(data, now) :: any).Contracts[contract.id].Team or {}
					local jobs, customers = {}, { [contract.npcId] = true }
					for _, id in people do
						local one = team[id]
						eq(one ~= nil, true, `{contract.id} at {level}: {id} has one`)
						local job, npc = Jobs[one.Job], NPCs[one.From]
						eq(
							open.kindOf(one.Job) == contract.kind
								and job.pay >= 220
								and job.pay <= 315
								and job.unlockLevel >= 13
								and job.unlockLevel <= level
								and not job.pending
								and not job.stopOf
								and npc.needs[one.Job] ~= nil
								and npc.levelRequired <= level,
							true,
							`{contract.id} at {level}: {one.Job} fits`
						)
						eq(open.jobsOf(contract)[one.Job] or jobs[one.Job], nil, `{one.Job}: nobody else's`)
						eq(customers[one.From], nil, `{one.Job}: {one.From} only once`)
						eq(last[id] ~= one.Job, true, `{one.Job}: not twice running`)
						jobs[one.Job], customers[one.From], given[one.Job] = true, true, true
						last[id] = one.Job
					end
					-- the last stop: theirs is done, once
					local left = Rules.left(contract, (Rules.find(data, now) :: any).Contracts[contract.id])
					for i, stop in left do
						local total = data.TotalXP
						local noted = Rules.jobDone(data, {
							jobId = stop.jobId,
							npcId = contract.npcId,
							pay = Jobs[stop.jobId].pay,
							visit = contract.id,
						}, now)
						eq(#(noted.team or {}), if i == #left then #people else 0, "with the last stop only")
						local xp = 0
						for _, one in noted.team or {} do
							xp += one.xp
							eq(one.xp == Jobs[one.jobId].xp and one.wage + one.kept, one.pay, "all of it")
						end
						eq(data.TotalXP, total + xp, "the XP")
					end
				end
				local kinds = 0
				for _ in given do
					kinds += 1
				end
				eq(kinds >= 3, true, `{contract.id} at {level}: {kinds} different jobs`)
				local people_ = data.Companies.List["1"].Team.People
				eq(people_.Ben.Stops, rounds, "every one of them counted")
			end
		end
	end)

	test(
		"Company: a save with employees is put right, and left alone with somebody this server doesn't know",
		function()
			local world = town()
			local Rules = world.require("src/Shared/Util/CompanyRules")
			local now = 1798700000
			local function read(change: (c: any) -> ()): (any, boolean, any)
				local data = saveAt(world, 20)
				data.Companies = {
					Open = "1",
					List = {
						["1"] = {
							Kind = "Grounds",
							Ready = "LongLawnCompany",
							Contracts = {
								FernwayProperties = { At = 1, Visit = 1, Started = true, Done = {} },
							},
						},
					},
				}
				hire(data, "Ben", "Nora")
				data.Companies.List["1"].Contracts.FernwayProperties.Team = {
					Ben = { Job = "CommonsFlowerBeds", From = "Tran" },
					Nora = { Job = "WelcomeSignGarden", From = "Bennett" },
				}
				change(data.Companies.List["1"])
				local before = copy(data.Companies)
				local company, newer = Rules.find(data, now)
				return company, newer, same(before, data.Companies)
			end
			local company, newer, untouched = read(function(c)
				c.Team.People.Ivy = { At = 3, Here = false, Stops = 2, Earned = 400, Last = "" }
			end)
			eq(company == nil and newer and untouched, true, "somebody new: left exactly as it is")
			company = read(function() end)
			eq(
				company.Team.People.Ben.Here and company.Contracts.FernwayProperties.Team.Ben.Job,
				"CommonsFlowerBeds",
				"both go on"
			)
			company = read(function(c)
				c.Team.Places[2] = nil
			end)
			eq(
				company.Team.People.Ben.Here and not company.Team.People.Nora.Here,
				true,
				"one place paid: the longest there"
			)
			eq(company.Contracts.FernwayProperties.Team.Nora, nil, "and nobody works who isn't there")
			company = read(function(c)
				c.Contracts.FernwayProperties.Started = false
			end)
			eq(company.Contracts.FernwayProperties.Team, nil, "nobody works on a visit that hasn't begun")
			company = read(function(c)
				c.Contracts.FernwayProperties.Team.Ben.Job = "NoSuchJob"
				c.Contracts.FernwayProperties.Team.Nora.From = "Nobody"
			end)
			eq(
				company.Contracts.FernwayProperties.Team,
				nil,
				"a job or a customer that's gone: no job, no pay"
			)
			company = read(function(c)
				c.Contracts.FernwayProperties.Done = {
					WillowYardsOneToThree = true,
					WillowYardsFourToSix = true,
					WillowYardsSevenToNine = true,
				}
			end)
			eq(
				company.Contracts.FernwayProperties.Visit == 2
					and company.Contracts.FernwayProperties.Team == nil
					and company.Team.People.Ben.Stops,
				0,
				"a visit that ends while it's read: theirs ends too, unpaid"
			)
		end
	)

	test("Company: a whole property and a contract with the same yards, and two players at once", function()
		local world = town()
		local JobService = world.service("JobService")
		local p = owner(world)
		world.data[p].Properties = { Asked = { First = 1 }, Wait = 9, Open = "WillowCrescent" }
		act(world, p, "Sign", FERNWAY)
		local answer = act(world, p, "Start", FERNWAY)
		eq(
			answer.reason == "Property" and answer.message,
			"Finish Willow Crescent first, or give up the rest",
			"one or the other"
		)
		-- the property's own way still works, and a stop of it is no visit's
		eq(world.ask(p, "PropertyAct", "CarryOn").ok, true, "the property carries on")
		eq(JobService.getJob(p).visit == nil and world.last("JobUpdate").company, nil, "as it always has")
		JobService.complete(p, 1)
		world.advance(0.5)
		eq(
			contractOf(world, p).begun == false and contractOf(world, p).left,
			845,
			"the contract's visit hasn't begun"
		)
		eq(
			world.data[p].Companies.List["1"].Books.Jobs,
			1,
			"but it's the company's kind of work: in the books"
		)
		world.ask(p, "PropertyAct", "Later")
		eq(world.ask(p, "PropertyAct", "GiveUp").ok, true, "given up")
		eq(
			act(world, p, "Start", FERNWAY).ok and JobService.getJob(p).visit,
			"FernwayProperties",
			"now the visit"
		)
		-- giving up a property never stops a visit
		world.data[p].Properties.Open = "MaplewoodYards"
		eq(world.ask(p, "PropertyAct", "GiveUp").ok and JobService.getJob(p) ~= nil, true, "the stop goes on")
		-- another with the same contract: their own copy of it, and only the stop being worked is held
		local q = owner(world)
		act(world, q, "Sign", FERNWAY)
		eq(
			act(world, q, "Start", FERNWAY).ok and JobService.getJob(q).jobId ~= JobService.getJob(p).jobId,
			true,
			"another yard"
		)
		local r = owner(world)
		act(world, r, "Sign", FERNWAY)
		eq(act(world, r, "Start", FERNWAY).ok, true, "the third")
		local s = owner(world)
		act(world, s, "Sign", FERNWAY)
		answer = act(world, s, "Start", FERNWAY)
		eq(
			answer.message,
			"Somebody's working at every stop that's left. Try again in a few minutes",
			"none is free"
		)
		eq(contractOf(world, s).begun, false, "and it hasn't begun")
		-- leaving in the middle: the yard is free again, the visit is where it was
		local data = world.data[p]
		world.service("JobService").dropFor(p)
		world.leave(p)
		eq(act(world, s, "Start", FERNWAY).ok, true, "free again")
		eq(
			data.Companies.List["1"].Contracts.FernwayProperties.Started,
			true,
			"the one who left carries on another time"
		)
		bench.noTrouble(world)
	end)

	test("Company: the wait counts a whole property once, and never the visit's own stops", function()
		local world = town()
		local JobService = world.service("JobService")
		local p = owner(world)
		act(world, p, "Sign", FERNWAY)
		world.data[p].Properties = { Asked = { First = 1 }, Wait = 9, Open = "MaplewoodYards" }
		world.data[p].Companies.List["1"].Wait = 3
		world.moveTo(p, 60, 3, 10)
		eq(world.ask(p, "PropertyAct", "CarryOn").ok, true, "Maplewood's yards")
		JobService.complete(p, 1)
		world.advance(0.5)
		eq(world.data[p].Companies.List["1"].Wait, 3, "a stop of it isn't a job yet")
		world.advance(world.config("Properties").NEXT_STOP_SECONDS + 1)
		JobService.complete(p, 1)
		world.advance(0.5)
		eq(world.data[p].Companies.List["1"].Wait, 2, "all of it is one")
		eq(world.data[p].Companies.List["1"].Books.Jobs, 2, "both streets in the books")
	end)

	test(
		"Company: a job's own customers, the order of two stops, and a stop somebody took meanwhile",
		function()
			local world = town()
			local JobService, CallService = world.service("JobService"), world.service("CallService")
			-- the next stop should come by itself, but somebody's at every one that's left
			local p, others = owner(world), { owner(world), owner(world) }
			act(world, p, "Sign", FERNWAY)
			act(world, p, "Start", FERNWAY)
			local mine = JobService.getJob(p).jobId
			for _, q in others do
				act(world, q, "Sign", FERNWAY)
				eq(act(world, q, "Start", FERNWAY).ok, true, "another yard")
			end
			JobService.complete(p, 1)
			local from = #world.sent
			world.advance(world.config("Companies").NEXT_STOP_SECONDS + 1)
			eq(JobService.getJob(p), nil, "none is free")
			local notices = {}
			for _, args in told(world, p, "JobUpdate", from) do
				if type(args[2]) == "string" then
					table.insert(notices, args[2])
				end
			end
			eq(
				table.concat(notices, "|"),
				"Somebody's working at every stop that's left. Try again in a few minutes",
				"told once"
			)
			eq(contractOf(world, p).begun and contractOf(world, p).next, nil, "it waits on the phone")
			eq(
				contractOf(world, p).left < 845
					and contractOf(world, p).stops[1].jobId == YARDS[1]
					and mine ~= nil,
				true,
				"with what's done"
			)
			-- calls come again after it
			world.advance(120)
			eq(#told(world, p, "CallUpdate", from) > 0, true, "calls carry on")
			-- while a call rings, or a player's busy with something else, a visit doesn't begin over it
			decline(world, p)
			for _, q in others do
				JobService.complete(q, 1)
			end
			for _ = 1, 200 do
				world.advance(1)
				local sent = told(world, p, "CallUpdate")
				if sent[#sent][1].ringing then
					break
				end
			end
			eq(world.ask(p, "CompanyAct", "Start", FERNWAY).message, "Answer your call first", "a call rings")
			decline(world, p)
			CallService.setPaused(p, "Studio test: an event")
			eq(act(world, p, "Start", FERNWAY).message, "That can wait until you're done here", "at an event")
			bench.noTrouble(world)

			-- the leaves come off a walk before it's washed: the later one only once the first is taken or done
			local free: { [string]: boolean } = { TravelCenterInside = true, TravelCenterGrounds = true }
			local near = { TravelCenterInside = 300, TravelCenterGrounds = 5 }
			local taken: any = nil
			local ends: any = nil
			local stand: any = {
				siteFor = function(_, jobId: string): string?
					return if near[jobId] then jobId else nil
				end,
				isFree = function(siteId: string): boolean
					return free[siteId] == true
				end,
				distanceTo = function(_, siteId: string): number
					return near[siteId]
				end,
				onEnded = function(fn: any)
					ends = fn
				end,
				carsReady = function(): boolean
					return true
				end,
				reserve = function(): boolean
					return true
				end,
				getJob = function(): any
					return taken
				end,
				begin = function(_, call: any): boolean
					taken = call
					return true
				end,
			}
			local other = town({ services = { JobService = stand } })
			local save = saveAt(other, 17)
			save.Stats.ByJob.WindowCleaning = 10
			local q = other.join(save, DESK)
			eq(
				act(other, q, "Register", { kind = "Cleaning", ready = "GoodBroomCleaning", price = 2000 }).ok,
				true,
				"a cleaning company"
			)
			local company = other.ask(q, "GetCompany").company
			eq(#company.offers == 1 and company.offers[1].id, "TravelCenter", "the one that's built")
			local TRAVEL = { contract = "TravelCenter" }
			eq(act(other, q, "Sign", TRAVEL).ok, true, "signed")
			local result = act(other, q, "Start", TRAVEL)
			eq(result.message, nil, "begun")
			eq(
				taken.jobId == "TravelCenterInside" and taken.visit,
				"TravelCenter",
				"inside first, though the forecourt is nearer"
			)
			taken = nil
			ends(q, false, "Later")
			free.TravelCenterInside = false
			eq(
				act(other, q, "Start", TRAVEL).ok and taken.jobId,
				"TravelCenterGrounds",
				"somebody's inside: the forecourt meanwhile"
			)
		end
	)

	test("Company: two contracts from Level 19 on, and what's offered by level", function()
		local world = town()
		local p = owner(world, 19)
		local data = world.data[p]
		data.Companies.List["1"].Finished.FernwayProperties = 2
		local company = world.ask(p, "GetCompany").company
		eq(#company.offers == 2 and company.offers[1].id == "CityParks", true, "the one finished least first")
		eq(act(world, p, "Sign", { contract = "CityParks" }).ok, true, "one")
		eq(#world.ask(p, "GetCompany").company.offers, 1, "another beside it")
		eq(act(world, p, "Sign", FERNWAY).ok, true, "two")
		company = world.ask(p, "GetCompany").company
		eq(#company.offers == 0 and #company.contracts, 2, "no third")
		-- the wait is the company's, not each contract's
		eq(act(world, p, "Start", FERNWAY).ok and act(world, p, "Skip", FERNWAY).ok, true, "one visit used")
		eq(act(world, p, "Start", { contract = "CityParks" }).reason, "Wait", "the other waits too")
		local signed = world.service("CallService").signedJobs(p)
		eq(
			signed.BandstandLawns and signed.TrailGrounds and signed.WillowYardsOneToThree,
			true,
			"nobody calls about either"
		)
	end)

	test(
		"Company: with two contracts, at 19 and at 20, one visit at a time and one after every three jobs",
		function()
			local PARKS = { contract = "CityParks" }
			for _, level in { 19, 20 } do
				local world = town()
				local p = owner(world, level)
				local data = world.data[p]
				local function saved(): any
					return data.Companies.List["1"]
				end
				local function begun(): string
					local out = {}
					for _, c in world.ask(p, "GetCompany").company.contracts do
						if c.begun then
							table.insert(out, c.id)
						end
					end
					return table.concat(out, " ")
				end
				saved().Finished.FernwayProperties = 2
				eq(world.ask(p, "GetCompany").level, level, `Level {level}`)
				eq(
					act(world, p, "Sign", PARKS).ok and act(world, p, "Sign", FERNWAY).ok,
					true,
					`{level}: both signed`
				)
				eq(begun(), "", `{level}: neither begun`)

				-- while one's under way the other can't begin: on a stop, put aside, or back after leaving the game
				eq(act(world, p, "Start", FERNWAY).ok, true, `{level}: they choose Fernway`)
				local answer = act(world, p, "Start", PARKS)
				eq(
					answer.reason == "Visit" and answer.message,
					"Finish this visit first",
					`{level}: one at a time`
				)
				eq(begun(), "FernwayProperties", `{level}: and the page is told which`)
				finish(world, p, 1)
				act(world, p, "Later")
				eq(act(world, p, "Start", PARKS).reason, "Visit", `{level}: nor while it's put aside`)
				work(world, p, "Henderson", "LawnMowing")
				eq(saved().Wait, 0, `{level}: another job meanwhile counts for no visit`)
				eq(act(world, p, "Start", PARKS).reason, "Visit", `{level}: nor after it`)
				eq(saved().Contracts.CityParks.Started, false, `{level}: untouched`)
				eq(act(world, p, "Start", FERNWAY).ok, true, `{level}: theirs goes on`)
				finish(world, p, 2)
				eq(begun(), "", `{level}: done`)

				-- then three other jobs, for both, and again they choose
				for left = 3, 1, -1 do
					for _, which in { FERNWAY, PARKS } do
						answer = act(world, p, "Start", which)
						eq(
							answer.reason == "Wait" and answer.message,
							`Ready after {left} more {if left == 1 then "job" else "jobs"}`,
							`{level}: {which.contract} waits`
						)
					end
					work(world, p, "Henderson", "LawnMowing")
				end
				eq(act(world, p, "Start", PARKS).ok, true, `{level}: the other customer now`)
				eq(act(world, p, "Start", FERNWAY).reason, "Visit", `{level}: and Fernway's waits for it`)

				-- leaving the rest of it, or ending its contract, is no way round the wait
				world.service("JobService").cancel(p, "")
				world.advance(1)
				eq(act(world, p, "Skip", PARKS).ok, true, `{level}: the rest is left`)
				eq(act(world, p, "Start", FERNWAY).reason, "Wait", `{level}: three jobs all the same`)
				for _ = 1, 3 do
					work(world, p, "Henderson", "LawnMowing")
				end
				eq(act(world, p, "Start", PARKS).ok, true, `{level}: begun again`)
				world.service("JobService").cancel(p, "")
				world.advance(1)
				eq(act(world, p, "End", PARKS).ok, true, `{level}: that contract is ended`)
				eq(act(world, p, "Start", FERNWAY).reason, "Wait", `{level}: and still three jobs`)
			end

			-- over 3,000 steps by somebody who begins a visit whenever they may, the pace holds
			local world = town()
			local Rules, open = world.require("src/Shared/Util/CompanyRules"), world.config("Companies")
			local now = 1798700000
			for _, level in { 19, 20 } do
				local data, me = saveAt(world, level), { level = level, stars = 99 }
				local check = {
					now = now,
					near = true,
					passed = function()
						return true
					end,
				}
				eq((Rules.register(data, me, REGISTER, check)), true, "registered")
				local seed, others, visits, last = level, open.BETWEEN, 0, {}
				local function dice(n: number): number
					seed = (seed * 1103515245 + 12345) % 2147483648
					return seed // 65536 % n + 1
				end
				for _ = 1, 3000 do
					now += 100
					for _, contract in Rules.offers((Rules.find(data, now)), me) do
						Rules.sign(data, me, contract.id, now)
					end
					local company = (Rules.find(data, now)) :: any
					local ids = {}
					for id in company.Contracts do
						table.insert(ids, id)
					end
					table.sort(ids)
					local id = ids[dice(#ids)]
					local on = company.Contracts[id].Started
					if Rules.mayStart(company, id) then
						if not on then
							eq(others >= open.BETWEEN, true, `{level}: a visit after {others} other jobs`)
							others, visits = 0, visits + 1
							last[id] = true
							Rules.started(data, id, now, me, dice)
						end
						company = (Rules.find(data, now)) :: any
						local stop = Rules.left(open.byId[id], company.Contracts[id])[1].jobId
						local noted = Rules.jobDone(
							data,
							{ jobId = stop, npcId = "Langford", pay = 100, visit = id },
							now
						)
						others = if noted.last then 0 else others
					else
						Rules.jobDone(data, { jobId = "LawnMowing", npcId = "Henderson", pay = 20 }, now)
						others += 1
					end
					local under = 0
					for _, at in (Rules.find(data, now) :: any).Contracts do
						under += if at.Started then 1 else 0
					end
					eq(under <= 1, true, `{level}: never two at once`)
				end
				eq(
					visits > 300 and last.FernwayProperties and last.CityParks,
					true,
					`{level}: {visits} visits, both of them`
				)
			end
		end
	)

	----------------------------------------------------------------------------------------------------
	test("Company: Mr. Langford's call, the desks' buttons, and people who know its name", function()
		local world = town()
		local open = world.config("Companies")
		local function calls(p: any, from: number?): { any }
			local out = {}
			for _, args in told(world, p, "CompanyUpdate", from) do
				if args[1] == "Call" then
					table.insert(out, args[3] or false)
				end
			end
			return out
		end
		local function untilCalled(p: any, seconds: number): boolean
			local from = #world.sent
			for _ = 1, seconds do
				world.advance(1)
				if #calls(p, from) > 0 then
					return true
				end
				decline(world, p)
			end
			return false
		end
		-- not before Level 17, nor while the level-up card waits, nor on a bike
		local young = world.join(saveAt(world, 16), CRESCENT)
		eq(untilCalled(young, 300), false, "not at Level 16")
		world.leave(young)
		local p = world.join(saveAt(world, 17), CRESCENT)
		world.data[p].Unlocks.Pending = { Level = 17 }
		eq(untilCalled(p, 200), false, "not before the level-up card is read")
		world.data[p].Unlocks.Pending = nil
		world.state.riding = true
		eq(untilCalled(p, 200), false, "not on a bike")
		world.state.riding = false
		eq(untilCalled(p, 200), true, "now")
		local call = calls(p)[1]
		eq(
			call.npcId == "Langford" and call.line == open.CALL and call.seconds,
			world.config("Calls").RING_SECONDS,
			"the call"
		)
		eq(world.last("CallUpdate").ringing, nil, "no other call over it")
		eq(world.data[p].Companies.Invite.Rings, 0, "not rung until it's on the screen")
		-- it never got on the screen: once more, after the next job call
		world.advance(call.seconds + 1)
		eq(calls(p)[2], false, "over")
		eq(untilCalled(p, 400), true, "again")
		eq(act(world, p, "Answer", { answer = "Maybe" }).reason, "Unknown", "no such answer")
		eq(
			act(world, p, "Answer", { answer = "Heard" }).ok and world.data[p].Companies.Invite.Rings,
			1,
			"on the screen"
		)
		world.advance(call.seconds + 1)
		eq(untilCalled(p, 300), false, "nobody answered: not again today")
		world.epoch += 86400
		eq(untilCalled(p, 300), true, "but once more on another day")
		act(world, p, "Answer", { answer = "Heard" })
		eq(act(world, p, "Answer", { answer = "Show" }).view.invite.answer, "Show", "on their way")
		local from = #world.sent
		world.advance(open.WAY_WAIT - 5)
		for _, args in told(world, p, "CallUpdate", from) do
			eq(args[1].ringing, nil, "no calls while they're on their way")
		end
		world.epoch += 86400
		eq(untilCalled(p, 300), false, "he never calls again")

		-- the desks
		local buttons = {}
		for _, one in world.workspace:GetDescendants() do
			if one.ClassName == "ProximityPrompt" and one.Parent.Name == "CompanyPrompt" then
				buttons[one.Parent.Parent:GetAttribute("Service")] = one
			end
		end
		eq(
			buttons.BusinessRegistration.ActionText == "Register a company"
				and buttons.CommercialContracts.ActionText,
			"Look at contracts",
			"two at the center"
		)
		eq(buttons.Unit1 ~= nil and buttons.Unit2 ~= nil, true, "and one at each unit's door")
		world.moveTo(p, DESK.X, DESK.Y, DESK.Z)
		buttons.BusinessRegistration.Triggered:Fire(p)
		local why, view, card = world.last("CompanyUpdate")
		eq(why == "Desk" and card.desk == "Registration" and card.says == nil and view.open, true, "the card")
		eq(card.at[3] == DESK.Z and card.near, open.NEAR, "where they stand")
		buttons.Unit2.Triggered:Fire(p)
		_, _, card = world.last("CompanyUpdate")
		eq(card.desk == "Unit" and card.unit.id, "Unit2", "a unit's door")
		local early = world.join(saveAt(world, 15), DESK)
		buttons.CommercialContracts.Triggered:Fire(early)
		_, _, card = world.last("CompanyUpdate")
		eq(card.desk == "Contracts" and card.says, "Opens at Level 17", "before then it says so")
		world.leave(early)

		-- a customer who has met them twice knows the name; nobody new does
		eq(act(world, p, "Register", REGISTER).ok, true, "registered")
		world.moveTo(p, CRESCENT.X, CRESCENT.Y, CRESCENT.Z)
		world.data[p].Contacts = {}
		local greeted, plain = 0, 0
		for round = 1, 2 do
			for _ = 1, 500 do
				world.advance(1)
				local ringing = world.last("CallUpdate").ringing
				if ringing then
					local named = ringing.line:find("Long Lawn Company", 1, true) ~= nil
					local grounds = open.kindOf(ringing.jobId) == "Grounds"
					eq(
						named,
						round == 2 and grounds and ringing.property == nil,
						`{ringing.jobId}: {ringing.line}`
					)
					eq(ringing.line:find("[{}]"), nil, "nothing left to fill in")
					greeted += if named then 1 else 0
					plain += if named then 0 else 1
					decline(world, p)
				end
			end
			for npcId in world.config("NPCs") do
				world.data[p].Contacts[npcId] = { unlocked = true, jobsDone = 2, byJob = {}, metAt = 1 }
			end
		end
		eq(greeted > 0 and plain > 0, true, `{greeted} by name, {plain} as always`)
		bench.noTrouble(world)
	end)

	test("Company: without one, calls are what they'd be with it switched off", function()
		local rung = {}
		for i, on in { true, false } do
			local world = town({ on = on })
			local p = world.join(saveAt(world, 16), CRESCENT) -- (Mr. Langford calls from 17 on)
			rung[i] = {}
			for _ = 1, 900 do
				world.advance(1)
				local call = world.last("CallUpdate")
				if call and call.ringing then
					table.insert(rung[i], `{call.ringing.jobId} {call.ringing.npcId} {call.ringing.line}`)
					decline(world, p)
				end
			end
		end
		eq(
			#rung[1] > 5 and table.concat(rung[1], "\n"),
			table.concat(rung[2], "\n"),
			"the same calls, in the same words"
		)
	end)

	----------------------------------------------------------------------------------------------------
	test("Company: a save with something in it this server doesn't know is left exactly as it is", function()
		local world = town()
		for what, change in
			{
				["a kind"] = function(c: any)
					c.Kind = "Baking"
				end,
				["a ready name"] = function(c: any)
					c.Ready = "QuiteNewName"
				end,
				["a contract"] = function(c: any)
					c.Contracts =
						{ Harbor = { At = 1, Visit = 2, Started = true, Done = { DockWash = true } } }
				end,
				["a contract whose jobs aren't here"] = function(c: any)
					c.Contracts = { NewPark = { At = 1, Visit = 1, Started = false, Done = {} } }
				end,
				["a unit"] = function(c: any)
					c.Unit = { Id = "Unit44", At = 1, Price = 9000, Currency = "Cash" }
				end,
				["what Level 18 saves"] = function(c: any)
					c.Needs = 2
					c.Team = { ["1"] = { Name = "Ben", Level = 1, At = 1 } }
					c.Unit = { Id = "Unit1", At = 1, Price = 3000, Currency = "Cash", Desk = "Oak" }
					c.Contracts = {
						FernwayProperties = {
							At = 1,
							Visit = 2,
							Started = true,
							Done = { WillowYardsOneToThree = true },
							Team = { ["1"] = { Job = "CommonsFlowerBeds", From = "Tran", Done = false } },
						},
					}
					c.Books.Lines = {
						{
							At = 1,
							Job = "CommonsFlowerBeds",
							From = "Tran",
							By = "Ben",
							In = 280,
							Wages = 112,
						},
					}
				end,
				["a second company"] = function(_, saved: any)
					saved.Open = "2"
					saved.List["2"] = { Kind = "Grounds", Anything = true }
				end,
			} :: { [string]: (any, any?) -> () }
		do
			local p = owner(world)
			local data = world.data[p]
			change(data.Companies.List["1"], data.Companies)
			local before = copy(data.Companies)
			local cash = data.Cash
			world.leave(p)
			p = world.join(data, DESK)
			world.advance(1)
			local view = world.ask(p, "GetCompany")
			eq(view.company.unknown, true, `{what}: the phone says it's safe`)
			for _, step in { "Register", "Unit", "Sign", "Start", "Skip", "End", "Rename", "Kind", "Answer" } do
				local answer = act(world, p, step, {
					kind = "Grounds",
					ready = "TallOakGrounds",
					price = 2000,
					answer = "Show",
					contract = "FernwayProperties",
					unit = "Unit1",
				})
				eq(
					answer.reason == "Newer" and answer.message,
					"Your company is safe. Try again later",
					`{what}: {step}`
				)
			end
			work(world, p, "Henderson", "LawnMowing")
			eq(
				data.Bank.Transactions[2].reason,
				`Job: {world.config("Jobs").LawnMowing.displayName}`,
				`{what}: an ordinary job`
			)
			eq(
				world.require("src/Shared/Util/CompanyRules").callDue(data, { level = 20, stars = 99 }, 0),
				false,
				`{what}: no call about one`
			)
			eq(same(data.Companies, before), true, `{what}: nothing has changed`)
			eq(data.Cash >= cash, true, `{what}: nor been paid for`)
			world.leave(p)
		end
		bench.noTrouble(world)
	end)

	test("Company: the number in the save is only a later server's, and one that knows it goes on", function()
		local function read(world: any, needs: any): (any, boolean)
			local p = owner(world)
			local data = world.data[p]
			data.Companies.List["1"].Needs = needs
			local company, newer = world.require("src/Shared/Util/CompanyRules").find(data, 1798700000)
			return if company then { Needs = company.Needs, Name = company.Ready } else nil, newer
		end
		local world = town()
		eq(world.config("Companies").SAVE, 1, "today's")
		for _, needs in { 1, 0, -3, 0 / 0, math.huge, "2", true, {} } :: { any } do
			local company, newer = read(world, needs)
			eq(newer, false, `{needs}: this server's own`)
			eq(company.Name == "LongLawnCompany" and company.Needs, nil, `{needs}: and not kept`)
		end
		eq(select(2, read(world, nil)), false, "without one")
		eq(select(2, read(world, 2)), true, "a later one's")
		-- Level 18's server
		local later = town({
			companies = function(source: string): string
				local out, n = source:gsub("\nCompanies%.SAVE = 1\n", "\nCompanies.SAVE = 2\n")
				eq(n, 1, "its number")
				return out
			end,
		})
		local company, newer = read(later, 2)
		eq(not newer and company.Needs, 2, "known there, and it stays in the save")
		eq(select(2, read(later, 3)), true, "but not the one after")
		bench.noTrouble(world)
	end)

	test("Company: a kind is at the desk only with a contract this player could sign", function()
		-- Car Care with two contracts, the first with a job nobody can have yet
		local function carCare(jobId: string): (string) -> string
			return function(source: string): string
				local out, n = source:gsub(
					"\nCompanies%.CONTRACTS = {\n",
					`%0\{ id = "SpaBig", kind = "CarCare", npcId = "Delgado", name = "The Auto Spa's big rounds", line = "",`
						.. ` visits = visit("FleetWashRouteSix", "AutoSpaContractSix"), levels = \{ 18, 20 },`
						.. ` first = \{ 18, math.huge } },\n`
						.. `\{ id = "SpaRounds", kind = "CarCare", npcId = "Delgado", name = "The Auto Spa's rounds", line = "",`
						.. ` visits = visit("FleetWashRouteSix", "{jobId}"), levels = \{ 18, 19 } },\n`
				)
				eq(n, 1, "Car Care's contracts")
				return out
			end
		end
		local function atDesk(world: any, level: number, stars: number?, change: ((any) -> ())?): string
			local data = saveAt(world, level)
			data.Stars = stars or 30
			if change then
				change(data)
			end
			local p = world.join(data, DESK)
			local out = {}
			for _, kind in world.ask(p, "GetCompany").kinds do
				table.insert(out, `{kind.id} {kind.level}: {kind.first}, {kind.firstName}`)
			end
			world.leave(p)
			return table.concat(out, "; ")
		end
		local FERNWAY_FIRST = "Grounds 17: Langford, Fernway's properties"
		local TRAVEL = "Cleaning 17: Dawson, The Travel Center"
		local LANES = "Property 17: Bennett, Town Hall and the bike lanes"

		-- today: Car Care has none, so it isn't promised either; and the Community Center's jobs aren't open
		local world = town()
		for _, level in { 12, 17, 18 } do
			eq(atDesk(world, level), `{FERNWAY_FIRST}; {TRAVEL}; {LANES}`, `Level {level}`)
		end
		eq(atDesk(world, 19), FERNWAY_FIRST, "Level 19: the others' wait for Level 17's jobs")
		local p = world.join(saveAt(world, 19, nil, { WindowCleaning = 20, LawnMowing = 20 }), DESK)
		local cash = world.data[p].Cash
		for _, kind in { "Cleaning", "CarCare" } do
			local answer = act(world, p, "Register", { kind = kind, ready = "LongLawnCompany", price = 2000 })
			eq(answer.ok == false and answer.reason, "Unknown", `{kind}: not to be registered`)
		end
		eq(world.data[p].Cash, cash, "nor paid for")
		world.leave(p)

		-- a company whose kind has nothing to sign just now is still that kind, with its name on the pages
		local function cleaners(data: any)
			data.Companies = {
				Open = "1",
				Invite = { Rings = 1, At = 5, Answer = "Show" },
				List = { ["1"] = { Kind = "Cleaning", Ready = "LongLawnCompany", At = 1, Level = 17 } },
			}
		end
		local theirs = atDesk(world, 19, nil, cleaners)
		eq(
			theirs,
			`{FERNWAY_FIRST}; Cleaning 17: Collins, The Community Center`,
			"theirs is always there, and so is what they could change to"
		)
		-- one they've had doesn't come first again
		eq(
			atDesk(world, 17, nil, function(data)
				cleaners(data)
				data.Companies.List["1"].Kind = "Property"
				data.Companies.List["1"].Ended = { FernwayProperties = 1 }
			end),
			`{FERNWAY_FIRST}; {TRAVEL}; {LANES}`,
			"ended once, it's still one to sign"
		)
		bench.noTrouble(world)

		-- with jobs that are open, it's promised below its level, and there from then on
		local ready = town({ companies = carCare("FleetWashRoute") })
		local SPA = "CarCare 18: Delgado, The Auto Spa's rounds"
		eq(
			atDesk(ready, 17),
			`{FERNWAY_FIRST}; {TRAVEL}; {LANES}; {SPA}`,
			"coming at 18, with the one they'd get"
		)
		eq(atDesk(ready, 18), `{FERNWAY_FIRST}; {TRAVEL}; {LANES}; {SPA}`, "at 18")
		eq(atDesk(ready, 20), FERNWAY_FIRST, "at 20 only its big rounds are left, and they aren't open")
		p = ready.join(saveAt(ready, 18, nil, { FleetWashRoute = 10 }), DESK)
		local answer =
			act(ready, p, "Register", { kind = "CarCare", ready = "LongLawnCompany", price = 2000 })
		eq(answer.ok and answer.view.company.kind, "CarCare", "registered")
		eq(answer.view.company.offers[1].id, "SpaRounds", "and the first contract is the one the desk named")
		ready.leave(p)
		bench.noTrouble(ready)

		-- and while none of their jobs is open, it isn't there at all
		local closed = town({ companies = carCare("AutoSpaContractSeven") })
		for _, level in { 17, 18, 20 } do
			eq(atDesk(closed, level):find("CarCare"), nil, `Level {level}: nothing of it`)
		end
		bench.noTrouble(closed)
	end)

	test("Company: a broken save is put right, whatever's in it, and every step still works", function()
		local world = town()
		local Rules = world.require("src/Shared/Util/CompanyRules")
		local open = world.config("Companies")
		local seed = 7
		local function dice(n: number): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed // 65536 % n + 1
		end
		local WORDS = {
			"",
			"1",
			"Grounds",
			"Cleaning",
			"LongLawnCompany",
			"FernwayProperties",
			"Langford",
			"WillowYardsOneToThree",
			"Unit1",
			"2026_51",
		}
		local function junk(depth: number): any
			local n = dice(if depth > 2 then 7 else 9)
			if n == 1 then
				return nil
			elseif n == 2 then
				return WORDS[dice(#WORDS)]
			elseif n == 3 then
				return dice(5) - 2
			elseif n == 4 then
				return ({ 0 / 0, math.huge, -math.huge, 1e300, 2.5 })[dice(5)]
			elseif n == 5 then
				return dice(2) == 1
			elseif n <= 7 then
				return 1798600000
			end
			local out = {}
			for _ = 1, dice(4) do
				out[if dice(3) == 1 then dice(3) else WORDS[dice(#WORDS)]] = junk(depth + 1)
			end
			return out
		end
		local good = {
			Kind = "Grounds",
			Name = "",
			Ready = "LongLawnCompany",
			At = 1,
			Level = 17,
			Paid = 2000,
			Currency = "Cash",
			Unit = { Id = "Unit1", At = 1, Price = 3000, Currency = "Cash" },
			Wait = 2,
			Contracts = {
				FernwayProperties = {
					At = 1,
					Visit = 2,
					Started = true,
					Done = { WillowYardsOneToThree = true },
				},
			},
			Finished = { FernwayProperties = 1 },
			Ended = {},
			Served = { Langford = 4 },
			Team = {},
			Needs = 1,
			Books = {
				Jobs = 4,
				Visits = 1,
				In = 900,
				Wages = 0,
				Week = { Id = "x", Jobs = 1, In = 1, Wages = 0 },
				Lines = { { At = 1, Job = "LawnMowing", From = "Langford", In = 65, Wages = 0 } },
			},
		}
		local function break_(t: any, chance: number)
			for key, value in table.clone(t) do
				if dice(chance) == 1 then
					t[key] = junk(1)
				elseif type(value) == "table" then
					break_(value, chance)
				end
			end
		end
		local me = { level = 19, stars = 99 }
		local known = 0
		for round = 1, 3000 do
			local data = {
				Cash = 99999,
				Stats = { ByJob = { LawnMowing = 20 } },
				Companies = {
					Open = "1",
					Invite = { Rings = 1, At = 5, Answer = "" },
					List = { ["1"] = copy(good) },
				},
			} :: any
			break_(data, 1 + dice(9))
			data.Cash = 99999
			if dice(30) == 1 then
				data.Companies = junk(0)
			end
			local now = 1798700000 + round
			local company, newer = Rules.find(data, now)
			local view = Rules.view(data, me, { places = {} }, now)
			eq(view.open and (view.company ~= nil) == (company ~= nil or newer), true, `{round}: a view`)
			if newer then
				continue
			end
			known += 1
			local check = {
				now = now,
				near = true,
				passed = function()
					return true
				end,
			}
			if not company then
				Rules.callDue(data, me, now)
				Rules.rang(data, now)
				Rules.answer(data, "NotNow", now)
				local ok, why = Rules.register(
					data,
					me,
					{ kind = "Grounds", ready = "TallOakGrounds", price = 2000 },
					check
				)
				eq(ok or why == "Jobs", true, `{round}: one can be registered: {why}`)
				if not ok then
					continue
				end
			end
			-- once it's right it stays so: read twice, it's the same
			local once = copy(data.Companies)
			Rules.find(data, now)
			eq(same(once, data.Companies), true, `{round}: put right once`)
			for _, step in { "jobDone", "sign", "start", "done", "skip", "stop", "unit", "rename", "kind" } do
				if step == "jobDone" then
					local noted =
						Rules.jobDone(data, { jobId = "LawnMowing", npcId = "Henderson", pay = 65 }, now)
					eq(noted.booked ~= nil, true, `{round}: a job`)
				elseif step == "sign" then
					Rules.sign(data, me, "FernwayProperties", now)
				elseif step == "start" then
					Rules.started(data, "FernwayProperties", now)
				elseif step == "done" then
					Rules.jobDone(data, {
						jobId = "WillowYardsOneToThree",
						npcId = "Langford",
						pay = 300,
						visit = "FernwayProperties",
					}, now)
				elseif step == "skip" then
					Rules.skip(data, "FernwayProperties", now)
				elseif step == "stop" then
					Rules.stop(data, "FernwayProperties", now)
				elseif step == "unit" then
					Rules.buyUnit(data, { unit = "Unit2", price = 3000 }, check)
				elseif step == "rename" then
					Rules.rename(data, { name = "Maple Lawns" }, check)
				else
					Rules.changeKind(data, me, "Property", check)
				end
				local after = (Rules.find(data, now))
				eq(after.Wait >= 0 and after.Wait <= open.BETWEEN, true, `{round}, {step}: the wait`)
				for id, at in after.Contracts do
					eq(
						at.Visit >= 1 and at.Visit <= open.VISITS and #Rules.left(open.byId[id], at) > 0,
						true,
						`{round}, {step}: {id}`
					)
				end
				eq(
					#after.Books.Lines <= open.LINES and after.Books.In >= after.Books.Wages - 1e15,
					true,
					`{round}, {step}: the books`
				)
			end
		end
		eq(known > 1000, true, `{known} of them were this server's own`)
	end)

	test("Company: over 2,000 jobs the books are the Wallet's own money", function()
		local world = town()
		local Rules, Jobs, open =
			world.require("src/Shared/Util/CompanyRules"), world.config("Jobs"), world.config("Companies")
		local Boards = world.require("src/Shared/Util/Leaderboards")
		local ids = {}
		for jobId, job in Jobs do
			if type(job) == "table" and job.pay then
				table.insert(ids, jobId)
			end
		end
		table.sort(ids)
		local data = saveAt(world, 19)
		local now = 1798700000
		local check = {
			now = now,
			near = true,
			passed = function()
				return true
			end,
		}
		local me = { level = 19, stars = 99 }
		eq((Rules.register(data, me, REGISTER, check)), true, "registered")
		local seed, came, jobs, week, weekCame, visits = 3, 0, 0, "", 0, 0
		local function dice(n: number): number
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed // 65536 % n + 1
		end
		for _ = 1, 2000 do
			now += dice(4000)
			local company = (Rules.find(data, now)) :: any
			local id = next(company.Contracts)
			local jobId, visit = ids[dice(#ids)], nil
			if not id then
				eq(
					(Rules.sign(data, me, if dice(2) == 1 then "FernwayProperties" else "CityParks", now))
						~= nil,
					true,
					"signed, or not yet"
				)
			elseif (Rules.mayStart(company, id)) and dice(2) == 1 then
				Rules.started(data, id, now)
				local left = Rules.left(open.byId[id], (Rules.find(data, now) :: any).Contracts[id])
				jobId, visit = left[dice(#left)].jobId, id
			end
			local pay = Jobs[jobId].pay
			local booked = Rules.isBooked(data, jobId, visit, now)
			local noted = Rules.jobDone(
				data,
				{ jobId = jobId, npcId = "Langford", pay = pay, visit = visit },
				now
			) :: any
			eq(noted.booked, booked, "the Wallet's line and the books agree")
			eq(
				booked,
				visit ~= nil or open.kindOf(jobId) == "Grounds",
				`{jobId}: its own kind, or a contract's`
			)
			if Boards.weekKey(now) ~= week then
				week, weekCame = Boards.weekKey(now), 0
			end
			if booked then
				came += pay
				jobs += 1
				weekCame += pay
			end
			visits += if noted.last then 1 else 0
			local books = (Rules.find(data, now) :: any).Books
			eq(books.In == came and books.Jobs == jobs and books.Visits == visits, true, "in all")
			eq(books.Week.In, weekCame, "this week")
			eq(#books.Lines, math.min(jobs, open.LINES), "the last lines")
		end
		eq(visits > 20 and jobs > 200, true, `{jobs} jobs, {visits} visits`)
	end)

	test("Company: if its books ever went wrong, the job still ends, paid once", function()
		for _, where in { "jobDone", "isBooked" } do
			local world = town({
				rules = function(source: string): string
					-- (the company is there and may start; it's only noting the job that fails)
					return `{source:gsub("\nreturn CompanyRules%s*$", "")}\nfunction CompanyRules.{where}()\n\terror("the books")\nend\nreturn CompanyRules\n`
				end,
			})
			local p = owner(world)
			local data = world.data[p]
			local cash = data.Cash
			local function jobLines(): (number, number)
				local n, tip = 0, 0
				for _, line in data.Bank.Transactions do
					n += if line.reason:find("^Job") then 1 else 0
					tip += if line.reason:find("^Tip") then line.amount else 0
				end
				return n, tip
			end
			work(world, p, "Henderson", "LawnMowing")
			local pay = world.config("Jobs").LawnMowing.pay
			local n, tip = jobLines()
			eq(n, 1, `{where}: one line`)
			eq(data.Cash, cash + pay + tip, `{where}: paid once`)
			eq(data.Stats.ByJob.LawnMowing, DONE.LawnMowing + 1, `{where}: counted once`)
			eq(world.service("JobService").getJob(p), nil, `{where}: and it's over`)
			world.advance(0.6)
			eq(world.ask(p, "GetCompany").company.name, "Long Lawn Company", `{where}: the company stands`)
			if where == "jobDone" then
				-- on a visit: the stop isn't ticked off, and nobody is stuck on it
				act(world, p, "Sign", FERNWAY)
				eq(act(world, p, "Start", FERNWAY).ok, true, "started")
				cash = data.Cash
				world.service("JobService").complete(p, 1)
				eq(data.Cash > cash, true, "the stop is paid")
				act(world, p, "Later")
				work(world, p, "Henderson", "LawnMowing")
			end
		end
	end)

	test("Company: the customer thanks the company once a visit, at its last stop", function()
		local world = town()
		local p = owner(world)
		act(world, p, "Sign", FERNWAY)
		act(world, p, "Start", FERNWAY)
		local function thanks(): number
			local n = 0
			for _, m in world.data[p].Messages and world.data[p].Messages.List or {} do
				n += if m.From == "Langford" and m.Kind ~= "NewCustomer" then 1 else 0
			end
			return n
		end
		finish(world, p, 2)
		world.service("CallService").stopHere(p)
		world.advance(400)
		eq(thanks(), 0, "not in the middle")
		act(world, p, "Start", FERNWAY)
		finish(world, p, 1)
		world.advance(400)
		eq(thanks(), 1, "once, at the end")
	end)

	test(
		"Company: the three to choose from look as Julie picked them, each their own, and never like the helper",
		function()
			local Pedestrians = require("../src/shared/Config/Pedestrians")
			local Helper = require("../src/shared/Config/Helper")
			local WANT = { Ben = "ManHoodie", Nora = "WomanCardigan", Ruth = "WomanTote" } -- (2027-01-01, item 15)
			eq(#Companies.PEOPLE, 3, "three")
			for _, person in Companies.PEOPLE do
				eq(person.look, WANT[person.id], `{person.id}: the picture's`)
				eq(Pedestrians.TEMPLATES[person.look] ~= nil, true, `{person.id}: a townsperson there is`)
				eq(person.look ~= Helper.LOOK, true, `{person.id}: not the helper's`)
			end
			eq(Helper.LOOK, "ManVest", "the helper: the green vest (items 15 and 19)")
			-- and the phone's stand-in shows the same three
			local stand = fs.readFile("tests/companyteam.luau")
			for id, look in WANT do
				eq(stand:find(`\{ "{id}", "{look}" }`, 1, true) ~= nil, true, `{id}: the phone's`)
			end
		end
	)
end
