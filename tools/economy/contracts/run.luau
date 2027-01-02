--!nocheck
-- Department 05: a company's contracts, run through the game's own call picker (2026-12-31, on paper: nothing here
-- is in the game). It answers for docs/business/LEVEL_17_BUSINESS_PLAN.md: what an owner earns an hour with contracts,
-- and what employees add, at Levels 17 to 20.
--
-- From the project folder: first each part (they can run side by side), then the report from all of them.
--   lune run tools/economy/contracts/run -- --dir <folder> --level 17 --set Grounds
--       --set: Ordinary, Today, Grounds, Cleaning, Property, Short, or a LATER contract; --level: 15 (a check) to 20
--       --sessions N (default 120, 50 ordinary calls each), --rev <git rev> (default main)
--   lune run tools/economy/contracts/run -- --dir <folder> --report
--   lune run tools/economy/contracts/run -- --dir <folder> --steps 8000,11000,...    hours from 15 to 16, 16 to 17, and on
--   lune run tools/economy/contracts/run -- --list 20    the jobs a player of that level can get, with pay and time
--
-- harness.luau is a copy of QA's tools/call-sim/harness.luau (2026-12-31): it loads the game's own CallService and
-- PropertyService. This file is Department 05's.
--   * Real: every call and whole property is chosen by CallService and PropertyService; a contract's stop starts with
--     CallService.take, as a whole property's next stop does.
--   * Added in memory only: the switches for Levels 16 to 20, the approved jobs that aren't in Config yet (EXTRA below,
--     docs/gameplay/JOB_LIST_BY_LEVEL.md, approved 2026-12-28), and the 9-in-10 Westbridge split carried on past 16.
--   * Not known: Levels 19 and 20 have almost no new jobs planned, so Level 20's list is what's left of 15 to 19.
--   * Time is counted afterwards, from the jobs in the order they came, in several ways (TIMES below).

local fs = require("@lune/fs")
local process = require("@lune/process")
local Harness = require("./harness")
local REAL = table.clone(require("../real-times"))

local function arg(name: string): string?
	for i, a in process.args do
		if a == name then
			return process.args[i + 1] or ""
		end
	end
	return nil
end
local SESSIONS = tonumber(arg("--sessions") or "") or 120
local CALLS = 50
local REV = arg("--rev") or "main"
local EPOCH = 1_800_000_000

local L = Harness.loader(REV, {
	["src/shared/Config/Levels.luau"] = function(text: string): string
		local a, n = string.gsub(text, "Levels%.LEVEL_16 = false", "Levels.LEVEL_16 = true")
		local b, m = string.gsub(a, "Levels%.LEVEL_16 then 16", "Levels.LEVEL_16 then 20")
		assert(n == 1 and m == 1, "Config/Levels has changed: look at this patch again")
		return (
			string.gsub(
				b,
				"\nexport type LevelInfo",
				"\nfor n = 16, 19 do\n\tLevels.XP_TO_NEXT[n] = 9000\nend\nexport type LevelInfo",
				1
			)
		)
	end,
	["src/shared/Config/Calls.luau"] = function(text: string): string
		local a, n = string.gsub(text, "fromLevel = 15, toLevel = 16", "fromLevel = 15, toLevel = 20")
		assert(n == 1, "Config/Calls has changed: look at this patch again")
		return a
	end,
})
local Jobs = L.shared("src/shared/Config/Jobs.luau")
local NPCs = L.shared("src/shared/Config/NPCs.luau")
local Calls = L.shared("src/shared/Config/Calls.luau")
local Districts = L.shared("src/shared/Config/Districts.luau")
local Properties = L.shared("src/shared/Config/Properties.luau")
local MessageTexts = L.shared("src/shared/Config/MessageTexts.luau")

-- Four live jobs' pay by the measured time (Julie, 2027-01-01, items 14 and 20), until main has it: pay, XP, seconds
local BY_TIME = {
	DryGoodsRun = { 345, 245, 165 },
	MarketRestock = { 315, 225, 150 },
	FourDogWalk = { 405, 230, 195 },
	LakeDogWalk = { 375, 265, 180 },
}
for id, x in BY_TIME do
	Jobs[id].pay, Jobs[id].xp, Jobs[id].estimatedSeconds = x[1], x[2], x[3]
end
-- Some jobs of Levels 11 to 13 were measured before steps were added to them (Dry Goods Run: 40 s, and 165 today).
-- Their pay goes by the newer time, so that one counts here.
for id, job in Jobs do
	if type(job) == "table" and job.id == id and REAL[id] and (job.unlockLevel or 0) >= 11 then
		if REAL[id].work < 0.75 * job.estimatedSeconds then
			REAL[id] = nil
		end
	end
end

-- The approved jobs that aren't in Config yet: like, who calls, level, pay, XP, seconds, outgrows
local EXTRA = {
	{ "ParkLawnsAndLoop", "GroundsMowing", { "Foster" }, 17, 470, 260, 225 },
	{ "OfficeDogWalk", "BigNeighborhoodWalk", { "Hayes", "Bennett" }, 17, 565, 380, 270 },
	{ "ParkPaths", "LeafBlowing", { "Langford" }, 17, 220, 165, 105 },
	{ "ParkLawns", "GroundsMowing", { "Langford" }, 17, 440, 300, 210 },
	{ "SquareWash", "PressureWashing", { "Tran" }, 17, 250, 185, 120 },
	{ "OpenTheShop", "FloorSweeping", { "Pham" }, 17, 155, 130, 75 },
	{ "StockTheShelves", "HartwellRestock", { "Pham" }, 17, 155, 130, 75 },
	{ "NeighborhoodOrders", "GroceryRoute", { "Pham" }, 17, 155, 140, 75 },
	{ "SittingAreaCare", "HomeCleaning", { "Bennett" }, 18, 220, 165, 105 },
	{ "MarketDaySetup", "EventSetup", { "Parker" }, 18, 315, 225, 150 },
	{ "BoxesFromMainStreet", "HartwellRestock", { "Russo" }, 18, 190, 150, 90 },
}
if not NPCs.Pham then
	local shop = table.clone(NPCs.Moretti)
	shop.id, shop.jobs, shop.needs = "Pham", {}, {}
	shop.levelRequired, shop.address = 17, "MapleMarketWestbridge"
	NPCs.Pham = shop
end
for _, x in EXTRA do
	local id, like = x[1], x[2]
	assert(Jobs[like], like)
	if not Jobs[id] then
		local job = table.clone(Jobs[like])
		job.id, job.displayName, job.unlockLevel, job.pay, job.xp, job.estimatedSeconds =
			id, id, x[4], x[5], x[6], x[7]
		job.pending, job.outgrownBy, job.stopOf, job.starter, job.quiets = nil, nil, nil, nil, nil
		job.like = Jobs[like].like or like
		Jobs[id] = job
		for _, who in x[3] do
			assert(NPCs[who], who)
			table.insert(NPCs[who].jobs, id)
			NPCs[who].needs[id] = { "." }
		end
	end
end
for _, job in Jobs do
	if type(job) == "table" and job.pending then
		job.pending = nil
	end
end

if arg("--list") then
	local level, rows = tonumber(arg("--list")) :: number, {}
	for id, job in Jobs do
		if
			type(job) == "table"
			and job.id == id
			and job.unlockLevel
			and Calls.inWindow(job.unlockLevel, level)
		then
			local who = {}
			for npcId, npc in NPCs do
				if type(npc) == "table" and npc.id == npcId and table.find(npc.jobs, id) then
					table.insert(who, npcId)
				end
			end
			table.sort(who)
			local best, most = "?", 0
			for skill, n in job.skills or {} do
				if skill ~= "CustomerService" and n > most then
					best, most = skill, n
				end
			end
			if #who > 0 or job.stopOf then
				local kind = job.like or id
				table.insert(
					rows,
					`{job.unlockLevel}|{id}|{job.displayName}|{kind}|{table.concat(who, "+")}|{job.stopOf or ""}|{best}|${job.pay}|{job.xp}|{if REAL[id]
						then `{REAL[id].work} s`
						else `est {job.estimatedSeconds} s`}|{job.outgrownBy or ""}`
				)
			end
		end
	end
	table.sort(rows)
	print(table.concat(rows, "\n"))
	return
end

-- The contracts (section 5 of the plan). One visit after another, round and round.
local CONTRACTS = {
	Grounds = {
		npc = "Langford",
		visits = {
			{ "WillowYardsOneToThree", "WillowYardsFourToSix", "WillowYardsSevenToNine" },
			{ "LindenCourtyard", "LindenBeds", "LindenParking" },
			{ "TownhomeLawn", "TownhomeGardens" },
		},
	},
	Cleaning = { npc = "Collins", visits = { { "CenterLobbyWindows", "CenterClassroom", "CenterTestRoom" } } },
	Property = {
		npc = "Bennett",
		visits = { { "TownHallGrounds", "CommerceBikeLanePainting", "GatewayBikeLanePainting" } },
	},
	-- the contracts after the first (docs/business/COMPANY_STEP_1.md section 6)
	NewPark = { npc = "Langford", visits = { { "ParkPaths", "ParkLawns" } } },
	CityParks = { npc = "Tran", visits = { { "BandstandLawns", "TrailGrounds" } } },
	Greens = { npc = "Foster", visits = { { "TheGreen", "ParkLawnsAndLoop" } } },
	Center = { npc = "Collins", visits = { { "CenterTestRoom", "CenterOpenHouse" } } },
	TravelCenter = { npc = "Dawson", visits = { { "TravelCenterInside", "TravelCenterGrounds" } } },
	CornerShop = { npc = "Pham", visits = { { "OpenTheShop", "StockTheShelves" } } },
	Square = { npc = "Bennett", visits = { { "TownHallCare", "SittingAreaCare" } } },
	TrailAndSquare = { npc = "Tran", visits = { { "CreekTrailLeaves", "SquareWash" } } },
	-- Car Care, from Level 18 (docs/business/CAR_CARE_CONTRACTS.md)
	AutoSpaSix = { npc = "Delgado", visits = { { "FleetWashRouteSix", "AutoSpaContractSix" } } },
	AutoSpaSeven = { npc = "Delgado", visits = { { "FleetWashRouteSix", "AutoSpaContractSeven" } } },
	TruckDealer = { npc = "Turner", visits = { { "CommercialMotorsCare", "WorkTruckDetail" } } },
	Academy = { npc = "Ingram", visits = { { "AcademyCare", "EmployeesCars" } } },
	TowYard = { npc = "Jensen", visits = { { "CollisionCare", "TowTruckWash" } } },
	TruckStop = { npc = "Dawson", visits = { { "TravelCenterGrounds", "TruckStopWashWhole" } } },
}
-- Car Care's contracts that are tried past the six-level window, to see what that would do
local PAST = { TruckDealer = true, Academy = true, TowYard = true, TruckStop = true }
local CAR_CARE = { "AutoSpaSix", "AutoSpaSeven", "TruckDealer", "Academy", "TowYard", "TruckStop" }
local LATER =
	{ "NewPark", "CityParks", "Greens", "Center", "TravelCenter", "CornerShop", "Square", "TrailAndSquare" }
table.move(CAR_CARE, 1, #CAR_CARE, #LATER + 1, LATER)

local function wb(npcId: string): boolean
	return Districts.districtOf(NPCs[npcId].district) ~= Districts.HOME
end

-- A player who has met everybody, with a bike, basket and panniers.
local function save(level: number)
	local data = {
		Contacts = {},
		MessageState = {
			Started = EPOCH - 86400 * 7,
			Intros = {},
			Milestones = { [MessageTexts.WESTBRIDGE_WELCOME.id] = EPOCH - 86400 },
			LastIntro = EPOCH - 86400,
			LastAny = EPOCH - 3600,
		},
		Stats = { ByJob = {}, LargestRoute = 4 },
		Inventory = {
			Items = { CruiserBicycle = 1, FrontCargoBasket = 1, RearRackPanniers = 1 },
			VehicleFit = {
				CruiserBicycle = { FrontCargo = "FrontCargoBasket", RearCargo = "RearRackPanniers" },
			},
		},
		Settings = { PreferredWork = "" },
		Training = { Course = "", Jobs = {} },
		SkillXP = { Landscaping = 4500 },
		Properties = { Met = true, Asked = { First = EPOCH - 86400 }, Regular = "No" },
	}
	for id, npc in NPCs do
		if type(npc) == "table" and npc.id == id and npc.levelRequired <= level then
			data.Contacts[id] = {
				unlocked = true,
				jobsDone = 6,
				byJob = {},
				metAt = EPOCH - 86400 * 7,
				lastJob = npc.jobs[1],
			}
			data.MessageState.Intros[id] = EPOCH - 86400
			for _, jobId in npc.jobs do
				if Jobs[jobId] and Jobs[jobId].unlockLevel <= level then
					data.Stats.ByJob[jobId] = (data.Stats.ByJob[jobId] or 0) + 2
				end
			end
		end
	end
	return data
end

--[[ One session: CALLS ordinary calls. Returns the jobs in order, { id, npc, kind }, kind being "call", "stop" (a whole
property's), or "visit" (a contract's); `first`: the first of its visit or property.
  o.contract: a CONTRACTS name; o.every: finished jobs between two visits; o.whole: whole properties ring
  o.pick: "all", or "short": a player who only takes the calls of 2 minutes or less, to get to the next visit sooner ]]
local function session(o)
	local rand = Harness.xorshift(o.seed * 7919 + 17)
	local contract = o.contract and CONTRACTS[o.contract]
	local noSite = {}
	if contract then
		for _, visit in contract.visits do
			for _, id in visit do
				noSite[id] = true -- (nobody calls about a job that's under contract: CompanyRules.signedJobs)
				assert(
					PAST[o.contract] or Calls.inWindow(Jobs[id].unlockLevel, o.level),
					`{id} is outside the six-level window at {o.level}`
				)
			end
		end
	end
	-- (a stop under contract doesn't ring as well: a Grounds Care owner has Mr. Langford's properties as visits)
	local levels = {}
	for _, property in Properties.LIST do
		levels[property] = property.level
		if not o.whole or (o.contract == "Grounds" and property.npcId == "Langford") then
			property.level = 99
		end
	end
	local log, calls, declined = {}, 0, 0
	local since, visitNo, queue = 0, 0, nil
	local kind = "call"
	local world
	world = Harness.newWorld(L, {
		seed = o.seed,
		level = o.level,
		stars = 5,
		data = save(o.level),
		joinedAgo = 1800,
		messageTickAt = 1 + math.floor(rand() * 60),
		onRing = function(w, call)
			if o.pick == "short" and not call.property and Jobs[call.jobId].estimatedSeconds > 120 then
				declined += 1
				w.answer("Decline", call.id, 3)
				return
			end
			kind = if call.property then "stop" else "call"
			w.answer("Accept", call.id, 2 + 4 * rand())
		end,
	})
	-- (noSite after the start: siteFor reads it live, and a contract's own stops need their site)
	local realSite = world.JobService.siteFor
	local taking = false
	world.JobService.siteFor = function(npcId, jobId, p)
		if not taking and noSite[jobId] then
			return nil
		end
		return realSite(npcId, jobId, p)
	end
	local property = nil
	world.onJobStart = function(w, call)
		local k = if queue then "visit" elseif Jobs[call.jobId].stopOf then "stop" else "call"
		local first = true
		if k == "visit" then
			first = queue.at == 1
		elseif k == "stop" then
			first = property ~= Jobs[call.jobId].stopOf
			property = Jobs[call.jobId].stopOf
		end
		if k ~= "stop" then
			property = nil
		end
		if k == "call" then
			calls += 1
		end
		table.insert(log, { id = call.jobId, npc = call.npcId, kind = k, first = first, declined = declined })
		declined = 0
		w.job.endsAt = w.clock + 40 + Jobs[call.jobId].estimatedSeconds
	end
	local function startStop()
		local visit = contract.visits[queue.visit]
		local id = visit[queue.at]
		taking = true
		local ok = world.CallService.take(
			world.player,
			{ jobId = id, npcId = contract.npc, siteId = realSite(contract.npc, id, world.player) }
		)
		taking = false
		assert(ok, "a contract's stop couldn't start")
	end
	world.onJobEnd = function(_, call)
		if queue then
			if queue.at < #contract.visits[queue.visit] then
				queue.at += 1
				queue.next = world.clock + 5
			else
				queue = nil
				since = 0
			end
		elseif Jobs[call.jobId].stopOf then
			-- (a whole property counts as one finished job, on its last stop)
			local list = Properties.byId[Jobs[call.jobId].stopOf].stops
			local n = 0
			for i = #log, 1, -1 do
				if log[i].kind ~= "stop" or Jobs[log[i].id].stopOf ~= Jobs[call.jobId].stopOf then
					break
				end
				n += 1
			end
			if n == #list then
				since += 1
			end
		else
			since += 1
		end
	end
	-- (a session begins with the wait, so this is a company's steady pace; only its very first visit is ready at once)
	local guard = 0
	while calls < CALLS or queue or world.job do
		if world.job and world.job.endsAt then
			local nextT = math.min(world.job.endsAt, world.nextEvent())
			if nextT > world.clock + 0.5 then
				world.clock = math.floor((nextT - 0.25) * 4) / 4
			end
		elseif
			contract
			and world.CallService.isFree(world.player)
			and not world.CallService.goesOn(world.player)
		then
			if queue and world.clock >= queue.next then
				startStop()
			elseif not queue and since >= o.every and calls < CALLS then
				visitNo += 1
				queue = { visit = (visitNo - 1) % #contract.visits + 1, at = 1, next = 0 }
				startStop()
			end
		end
		world.advance(0.25)
		guard += 1
		assert(guard < 4e6, "the run stopped")
	end
	for _, p in Properties.LIST do
		p.level = levels[p]
	end
	assert(#world.warnings == 0, table.concat(world.warnings, "; "))
	return log, visitNo
end

-- Ways to count the time. `between`: from one job's reward to the next one's work; `gap`: the same between two stops.
-- The game's economy model: 90, 60 and 45 seconds for a slow, an ordinary and a quick player (MILESTONE_10_PLAN);
-- Gameplay's Level 15 counts: 95 and 15; the cash monitor's perfect bike rider: 23.5 in Westbridge, 27.5 in Maplewood.
local TIMES = {
	{
		name = "Gameplay's Level 15 way: the call's own time, 95 s between jobs",
		between = 95,
		gap = 20,
		est = true,
	},
	{ name = "Measured times, 95 s between jobs", between = 95, gap = 20 },
	{ name = "Measured times, 60 s between jobs", between = 60, gap = 20 },
	{ name = "Measured times, 45 s between jobs, a quick player", between = 45, gap = 15, work = 0.8 },
	{ name = "Measured times, never standing still (about 24 s)", between = 23.5, home = 27.5, gap = 15 },
}
local function seconds(id: string, t): number
	local job, real = Jobs[id], REAL[id]
	if t.helper and job.stopOf then
		-- (the helper does a third of a whole property's work: a stop is 11 to 38% shorter, HELPER_SERVER.md; 25% here)
		return seconds(id, { est = t.est, work = t.work }) * 0.75
	end
	if t.est or not real then
		return math.max(job.estimatedSeconds * (t.work or 1), if t.est then 0 else (job.minSeconds or 0))
	end
	return math.max(real.work * (t.work or 1), real.min)
end

-- What an hour comes to over many sessions. employees: how many; pays: what an employee's stop pays; gives: its XP,
-- all of which is the player's (Julie, 2027-01-01, item 11).
-- share: how much of the work between visits counts. 0.5: two contracts, both visits begun before either is finished.
local function hour(logs, t, employees: number, pays: number, keep: number, gives: number?, share: number?)
	local cash, time, xp, cut, visits, visitCash, jobs = 0, 0, 0, 0, 0, 0, 0
	for _, log in logs do
		for _, e in log do
			local job = Jobs[e.id]
			local w = if e.kind == "visit" then 1 else share or 1
			cash += job.pay * w
			xp += job.xp * w
			jobs += w
			local between = if t.home and not wb(e.npc) then t.home else t.between
			time += (seconds(e.id, t) + (if e.first then between else t.gap) + e.declined * 25) * w -- (3 to say no, 20 to the next, 2 ringing)
			if e.kind == "visit" then
				visitCash += job.pay
				if e.first then
					visits += 1
					cut += employees * pays * keep
					xp += employees * (gives or 0)
				end
			end
		end
	end
	local h = 3600 / time
	return {
		cash = (cash + cut) * h,
		xp = xp * h,
		cut = cut * h,
		visits = visits * h,
		jobs = jobs * h,
		per = cut / math.max(1, visits),
		hours = time / 3600,
	}
end

local KEEP = 0.75 -- the company's part of an employee's stop (Julie, 2027-01-01; it was 0.6)
local BEFORE = 0.6

local function money(x: number): string
	local s = tostring(math.floor(x + 0.5))
	return "$" .. (s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end
local function pct(a: number, b: number): string
	return string.format("%+.1f%%", (a / b - 1) * 100)
end

local SETS = {
	Ordinary = { whole = false },
	Today = { whole = true },
	Grounds = { whole = true, contract = "Grounds", every = 3 },
	Cleaning = { whole = true, contract = "Cleaning", every = 3 },
	Property = { whole = true, contract = "Property", every = 3 },
	Short = { whole = true, contract = "Grounds", every = 3, pick = "short" },
}
for _, name in LATER do
	SETS[name] = { whole = true, contract = name, every = 3 }
end
local DIR = assert(arg("--dir"), "--dir <folder>")

local PAIRS = table.find(process.args, "--pairs") ~= nil
if arg("--report") == nil and arg("--steps") == nil and not PAIRS then
	local level, name = tonumber(arg("--level")), arg("--set")
	local out = {}
	for i = 1, SESSIONS do
		local o = table.clone(SETS[name])
		o.level, o.seed = level, i
		local log = session(o)
		local parts = {}
		for _, e in log do
			table.insert(parts, `{e.id},{e.npc},{e.kind},{if e.first then 1 else 0},{e.declined}`)
		end
		table.insert(out, table.concat(parts, " "))
	end
	fs.writeFile(`{DIR}/{level}-{name}.txt`, table.concat(out, "\n"))
	return
end

local function read(level: number, name: string)
	local path = `{DIR}/{level}-{name}.txt`
	if not fs.isFile(path) then
		return nil
	end
	local logs = {}
	for _, line in fs.readFile(path):split("\n") do
		local log = {}
		for _, part in line:split(" ") do
			local f = part:split(",")
			table.insert(
				log,
				{ id = f[1], npc = f[2], kind = f[3], first = f[4] == "1", declined = tonumber(f[5]) }
			)
		end
		table.insert(logs, log)
	end
	return logs
end
local function about(logs)
	local pay, est, measured, n, seen, kinds, top = 0, 0, 0, 0, {}, 0, 0
	for _, log in logs do
		for _, e in log do
			local job = Jobs[e.id]
			n += 1
			pay += job.pay
			est += job.estimatedSeconds
			measured += if REAL[e.id] then 1 else 0
			top = math.max(top, job.pay)
			if not seen[e.id] then
				seen[e.id] = true
				kinds += 1
			end
		end
	end
	return { pay = pay / n, est = est / n, measured = measured / n, kinds = kinds, n = n, top = top }
end

local STEPS = arg("--steps")
for _, level in if STEPS or PAIRS then {} else { 15, 16, 17, 18, 19, 20 } do
	local none, today = read(level, "Ordinary"), read(level, "Today")
	if not none or not today then
		continue
	end
	local a0 = about(none)
	print(
		`\n## Level {level}\n\nDifferent jobs that rang: {a0.kinds}, in {a0.n} calls. An ordinary job: {money(
			a0.pay
		)}, {math.floor(a0.est + 0.5)} s on its call; {math.floor(a0.measured * 100 + 0.5)}% have a measured time; the best pays {money(
			a0.top
		)}.`
	)
	for _, t in TIMES do
		local a, b = hour(none, t, 0, 0, 0), hour(today, t, 0, 0, 0)
		print(`\n### {t.name}\n`)
		print(
			"| | An hour | Over ordinary calls | Over today | XP an hour | Visits an hour | Each employee adds | $2,500 back in |"
		)
		print("|---|---|---|---|---|---|---|---|")
		print(
			`| Ordinary calls only | {money(a.cash)} | | {pct(a.cash, b.cash)} | {math.floor(a.xp)} | | | |`
		)
		print(
			`| Today, with whole properties | {money(b.cash)} | {pct(b.cash, a.cash)} | | {math.floor(b.xp)} | | | |`
		)
		for _, kind in { "Grounds", "Cleaning", "Property", table.unpack(LATER) } do
			local logs = read(level, kind)
			if logs then
				local c = hour(logs, t, 1, a0.pay, KEEP)
				local own = c.cash - c.cut
				print(
					`| Owner, {kind} | {money(own)} | {pct(own, a.cash)} | {pct(own, b.cash)} | {math.floor(
						c.xp
					)} | {string.format("%.1f", c.visits)} | {money(c.cut)} | {string.format(
						"%.1f h",
						2500 / c.cut
					)} |`
				)
			end
		end
		local short = read(level, "Short")
		if short then
			local c = hour(short, t, 0, 0, 0)
			print(
				`| Grounds, taking only calls of 2 minutes or less | {money(c.cash)} | {pct(c.cash, a.cash)} | {pct(
					c.cash,
					b.cash
				)} | {math.floor(c.xp)} | {string.format("%.1f", c.visits)} | {money(
					c.visits * a0.pay * KEEP
				)} | |`
			)
		end
	end
end

-- What an employee may be given (docs/business/COMPANY_HIRING.md section 3): a job of the company's kind that opened at
-- Level 13 or later, at $220 to $315, never an event or part of a whole property. Returns their average pay, how many, and their average XP.
local SKILL = {
	Grounds = "Landscaping",
	Cleaning = "Cleaning",
	Property = "PropertyMaintenance",
	CarCare = "AutomotiveCare",
}
local function employeeJobs(kind: string, level: number): (number, number, number)
	local pay, n, xp = 0, 0, 0
	for id, job in Jobs do
		if type(job) ~= "table" or job.id ~= id or not job.unlockLevel or not job.skills or job.stopOf then
			continue
		end
		local called, event = false, true
		for _, npc in NPCs do
			called = called or (type(npc) == "table" and npc.jobs ~= nil and table.find(npc.jobs, id) ~= nil)
		end
		for _, step in job.steps or {} do
			event = event and step.surface == "Layout"
		end
		local most = 0
		for skill, amount in job.skills do
			most = if skill ~= "CustomerService" then math.max(most, amount) else most
		end
		local first = nil
		for _, k in { "Grounds", "Cleaning", "Property", "CarCare" } do
			first = first or (if most > 0 and job.skills[SKILL[k]] == most then k else nil)
		end
		if
			called
			and not event
			and first == kind
			and job.unlockLevel >= 13
			and job.unlockLevel <= level
			and job.pay >= 220
			and job.pay <= 315
		then
			pay += job.pay
			xp += job.xp
			n += 1
		end
	end
	return pay / math.max(1, n), n, xp / math.max(1, n)
end

local PLAYERS = {
	{ "95 s between jobs", TIMES[2] },
	{ "60 s between jobs", TIMES[3] },
	{ "quick, 45 s", TIMES[4] },
	{ "quick, 45 s, with the helper", { between = 45, gap = 15, work = 0.8, helper = true } },
}
-- Each kind's contract at a level, and the kind its employees' jobs are of
local function owners(level: number)
	return {
		{ "Grounds", "Grounds" },
		{ if level == 17 then "Cleaning" else "Center", "Cleaning" },
		{ if level <= 18 then "Property" else "Square", "Property" },
		if level == 17 then nil else { if level == 18 then "AutoSpaSix" else "AutoSpaSeven", "CarCare" },
	}
end

-- Hours from each level to the next, by the XP each step would need: with no company, and for an owner (the lowest
-- and the highest of the kinds) with as many employees as the level allows: one at 18 and 19, two at 20.
if STEPS then
	local STEP_PLAYERS = table.clone(PLAYERS)
	table.insert(STEP_PLAYERS, 2, { "95 s, with the helper", { between = 95, gap = 20, helper = true } })
	print("| Step | XP | Player | No company | Jobs | Cash | Owner, none | Owner, one | Owner, two |")
	print("|---|---|---|---|---|---|---|---|---|")
	for i, text in STEPS:split(",") do
		local level, need = 14 + i, tonumber(text) :: number
		local today = assert(read(level, "Today"), `{level}-Today`)
		for _, who in STEP_PLAYERS do
			local t = who[2]
			local a = hour(today, t, 0, 0, 0)
			local cells = { "", "", "" }
			for many = 0, if level < 17 then -1 elseif level == 17 then 0 elseif level < 20 then 1 else 2 do
				local low, high = math.huge, 0
				for _, kind in owners(level) do
					local logs = assert(read(level, kind[1]), `{level}-{kind[1]}`)
					local _, _, xp = employeeJobs(kind[2], level)
					local h = need / hour(logs, t, many, 0, 0, xp).xp
					low, high = math.min(low, h), math.max(high, h)
				end
				cells[many + 1] = string.format("%.1f to %.1f h", low, high)
			end
			print(
				`| {level} to {level + 1} | {need} | {who[1]} | {string.format("%.1f h", need / a.xp)} | {math.floor(
					need / a.xp * a.jobs + 0.5
				)} | {money(need / a.xp * a.cash)} | {table.concat(cells, " | ")} |`
			)
		end
	end
	return
end

-- Two contracts at once, from 19: one visit at a time, against both begun before either is finished (Gameplay, 2027-01-02).
-- Only kinds with two customers at that level.
if PAIRS then
	print(
		"| Level | Owner | Player | Today | Employees | One at a time: cash | XP | Both begun: cash | XP | XP more | Visits an hour |"
	)
	print("|---|---|---|---|---|---|---|---|---|---|---|")
	for _, x in
		{
			{ 19, "Grounds", "Grounds", "Grounds" },
			{ 19, "Property", "TrailAndSquare", "Square" },
			{ 19, "CarCare", "AutoSpaSeven", "Academy" },
			{ 20, "Grounds", "Grounds", "CityParks" },
			{ 20, "CarCare", "AutoSpaSeven", "Academy" },
		}
	do
		local level, kind = x[1], x[2]
		local today, logs = read(level, "Today"), {}
		for n = 3, 4 do
			for _, log in assert(read(level, x[n]), `{level}-{x[n]}`) do
				table.insert(logs, log)
			end
		end
		local pays, _, gives = employeeJobs(kind, level)
		for n = 1, 3 do
			local t = PLAYERS[n][2]
			local base = hour(today, t, 0, 0, 0)
			for many = 0, if level == 19 then 1 else 2 do
				local a = hour(logs, t, many, pays, KEEP, gives)
				local b = hour(logs, t, many, pays, KEEP, gives, 0.5)
				print(
					`| {level} | {kind} | {PLAYERS[n][1]} | {money(base.cash)} | {many} | {money(a.cash)} ({pct(
						a.cash,
						base.cash
					)}) | {math.floor(a.xp)} | {money(b.cash)} ({pct(b.cash, base.cash)}) | {math.floor(
						b.xp
					)} | {pct(b.xp, a.xp)} | {string.format("%.1f to %.1f", a.visits, b.visits)} |`
				)
			end
		end
	end
	return
end

-- Employees (Level 18 on, two from 20): one extra stop a visit each. What an owner earns an hour.
local LARGEST = 315 -- the proposed limit on what an employee's stop pays
print("\n## Employees\n")
print(
	"Best: the dearest job of that kind the level has. Limit: a stop that pays $315. The company keeps 75% (Julie, 2027-01-01); the last two columns are the 60% it was before.\n"
)
print(
	"| Level | Owner | Player | Today, no company | Owner, none | One | Two | Two, all at the limit | Two, all at $250 | Two, all at the best, no limit | $2,500 back in | Two, at 60% | $2,500 back in, at 60% |"
)
print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
local notes = {}
for _, level in { 18, 19, 20 } do
	local today = read(level, "Today")
	for _, kind in
		{
			"Grounds",
			"Center",
			if level == 18 then "Property" else "Square",
			if level == 18 then "AutoSpaSix" else "AutoSpaSeven",
			"TruckDealer",
		}
	do
		local logs = read(level, kind)
		if not logs then
			continue
		end
		local pays, many = employeeJobs(
			if kind == "Center"
				then "Cleaning"
				elseif kind == "Square" then "Property"
				elseif table.find(CAR_CARE, kind) then "CarCare"
				else kind,
			level
		)
		table.insert(notes, `{level}, {kind}: {many} jobs, {money(pays)} on average`)
		for _, who in
			{
				{ "95 s between jobs", TIMES[2] },
				{ "60 s between jobs", TIMES[3] },
				{ "quick, 45 s", TIMES[4] },
				{ "quick, 45 s, with the helper", { between = 45, gap = 15, work = 0.8, helper = true } },
			}
		do
			if who[2].helper and kind ~= "Grounds" then
				continue
			end
			local t = who[2]
			local function with(n: number, stop: number, keep: number): string
				return money(hour(logs, t, n, stop, keep).cash)
			end
			local one = hour(logs, t, 1, pays, KEEP)
			local small = hour(logs, t, 1, pays, BEFORE)
			print(
				`| {level} | {kind} | {who[1]} | {money(hour(today, t, 0, 0, 0).cash)} | {with(0, 0, 0)} | {money(
					one.cash
				)} | {with(2, pays, KEEP)} | {with(2, LARGEST, KEEP)} | {with(2, 250, KEEP)} | {with(
					2,
					530,
					KEEP
				)} | {string.format("%.1f h", 2500 / one.cut)} | {with(2, pays, BEFORE)} | {string.format(
					"%.1f h",
					2500 / small.cut
				)} |`
			)
		end
	end
end
print(`\nWhat an employee can be given: {table.concat(notes, "; ")}.`)

-- The same in XP: an employee's stop gives the player all of its XP (Julie, 2027-01-01, item 11).
print("\n## XP an hour\n")
print(
	"An employee's stop gives the player all of that job's XP. Employees start at Level 18; the second comes at 20.\n"
)
print("| Level | Owner | Player | Today, no company | Owner, none | One | Two | Each adds |")
print("|---|---|---|---|---|---|---|---|")
local given = {}
for _, level in { 17, 18, 19, 20 } do
	local today = read(level, "Today")
	for _, kind in owners(level) do
		local logs = read(level, kind[1])
		if not today or not logs then
			continue
		end
		local _, _, xp = employeeJobs(kind[2], level)
		if level >= 18 then
			table.insert(given, `{level}, {kind[1]}: {math.floor(xp + 0.5)} XP`)
		end
		for i, who in PLAYERS do
			if i == 4 and kind[1] ~= "Grounds" then
				continue
			end
			local function with(n: number): number
				return math.floor(hour(logs, who[2], n, 0, 0, xp).xp + 0.5)
			end
			print(
				`| {level} | {kind[1]} | {who[1]} | {math.floor(hour(today, who[2], 0, 0, 0).xp + 0.5)} | {with(
					0
				)} | {if level >= 18 then with(1) else ""} | {if level >= 20 then with(2) else ""} | {if level
						>= 18
					then with(1) - with(0)
					else ""} |`
			)
		end
	end
end
print(`\nAn employee's stop, on average: {table.concat(given, "; ")}.`)
