--!nocheck
-- QA's call-selection simulator (Julie's Level 11 playtest report, 2026-12-19, section 5).
--
--   lune run tools/call-sim/run                       today's rules (the working tree)
--   lune run tools/call-sim/run -- --rev <git rev>    the same runs on another revision's rules
--   options: --calls N (default 1000), --sessions N (50-call sessions, default 2000),
--            --out <file> (also write the report there), --quick (fewer runs, for a check)
--
-- Every call is chosen by the game's own CallService (tools/call-sim/harness.luau says what is
-- real and what stands in). This file only sets up players, answers their phones, and counts.

local fs = require("@lune/fs")
local process = require("@lune/process")
local Harness = require("./harness")

local args = process.args
local function arg(name: string): string?
	for i, a in args do
		if a == name then
			return args[i + 1] or ""
		end
	end
	return nil
end
local REV = arg("--rev")
local QUICK = arg("--quick") ~= nil
local CALLS = tonumber(arg("--calls") or "") or (if QUICK then 300 else 1000)
local SESSIONS = tonumber(arg("--sessions") or "") or (if QUICK then 200 else 2000)
local OUT = arg("--out")

local L = Harness.loader(REV)
local NPCs = L.shared("src/shared/Config/NPCs.luau")
local Jobs = L.shared("src/shared/Config/Jobs.luau")
local Calls = L.shared("src/shared/Config/Calls.luau")
local Districts = L.shared("src/shared/Config/Districts.luau")
local Deliveries = L.shared("src/shared/Config/Deliveries.luau")
local DogWalks = L.shared("src/shared/Config/DogWalks.luau")
local QualConfig = L.shared("src/shared/Config/Qualifications.luau")
local Levels = L.shared("src/shared/Config/Levels.luau")

local LEVEL = 11
local EPOCH = 1_800_000_000

local lines: { string } = {}
local function out(s: string?)
	table.insert(lines, s or "")
end

local function districtOf(npcId: string): string
	local npc = NPCs[npcId]
	return Districts.districtOf(npc and npc.district)
end
local function isWB(npcId: string): boolean
	return districtOf(npcId) ~= Districts.HOME
end

local function sortedKeys(t): { string }
	local keys = {}
	for k in t do
		table.insert(keys, k)
	end
	table.sort(keys)
	return keys
end

local function pct(a: number, b: number): string
	if b == 0 then
		return "–"
	end
	return string.format("%.0f%%", 100 * a / b)
end

local function customerIds(): { string }
	local ids = {}
	for id, npc in NPCs do
		if type(npc) == "table" and npc.id == id then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	return ids
end
local CUSTOMERS = customerIds()

-- The Level 11 Westbridge customers (Config/NPCs levelRequired at or below the level)
local function westbridgeAt(level: number): { string }
	local ids = {}
	for _, id in CUSTOMERS do
		if isWB(id) and NPCs[id].levelRequired <= level then
			table.insert(ids, id)
		end
	end
	return ids
end

local function courseFor(skill: string): string?
	for id, c in QualConfig.courseById do
		if c.skill == skill then
			return id
		end
	end
	return nil
end

--------------------------------------------------------------------------------------------------
-- Saves

--[[
save(o):
  o.westbridge: "new" (just reached Level 11: no welcome yet, nobody met) or "settled" (all of the
                level's Westbridge customers met, a couple of jobs each)
  o.cargo: 0 (no bike), "bike" (a bike, nothing fitted), 2 (the basket), 4 (basket and panniers)
  o.motor: true to own the Work Pickup too (the only motor vehicle in Config/Vehicles)
  o.course: a skill with its course on; o.preferred: a Preferred Work skill
]]
local function save(o)
	local data = {
		Contacts = {},
		MessageState = {
			Started = EPOCH - 86400 * 7,
			Intros = {},
			Milestones = {},
			LastIntro = EPOCH - 86400,
			LastAny = EPOCH - 3600,
		},
		Stats = { ByJob = {}, LargestRoute = 0 },
		Inventory = { Items = {}, VehicleFit = {} },
		Settings = { PreferredWork = o.preferred or "" },
		Training = { Course = o.course and courseFor(o.course) or "", Jobs = {} },
	}
	-- a well-used Maplewood save: every Maplewood customer the level reaches is a contact
	for _, id in CUSTOMERS do
		local npc = NPCs[id]
		if not isWB(id) and npc.levelRequired <= (o.level or LEVEL) then
			data.Contacts[id] = { unlocked = true, jobsDone = 6, byJob = {}, metAt = EPOCH - 86400 * 7, lastJob = npc.jobs[1] }
			data.MessageState.Intros[id] = 0
			for _, jobId in npc.jobs do
				data.Stats.ByJob[jobId] = (data.Stats.ByJob[jobId] or 0) + 6
			end
		end
	end
	data.Stats.LargestRoute = 4
	if o.westbridge == "settled" then
		data.MessageState.Milestones[(L.shared("src/shared/Config/MessageTexts.luau")).WESTBRIDGE_WELCOME.id] = EPOCH
			- 86400
		-- settled: every Westbridge job the level reaches done twice, in the contact and in
		-- Stats.ByJob (a rule that reads finished jobs, such as Gameplay's first-call proposal 4f,
		-- sees a player who has worked there)
		for _, id in westbridgeAt(o.level or LEVEL) do
			data.MessageState.Intros[id] = EPOCH - 86400
			local byJob, done = {}, 0
			for _, jobId in NPCs[id].jobs do
				if Jobs[jobId] and Jobs[jobId].unlockLevel <= (o.level or LEVEL) then
					byJob[jobId] = 2
					done += 2
					data.Stats.ByJob[jobId] = (data.Stats.ByJob[jobId] or 0) + 2
				end
			end
			data.Contacts[id] = { unlocked = true, jobsDone = done, byJob = byJob, metAt = EPOCH - 86400, lastJob = NPCs[id].jobs[1] }
		end
	end
	local items = data.Inventory.Items
	if o.cargo ~= 0 then
		items.CruiserBicycle = 1
	end
	if o.cargo == 2 or o.cargo == 4 then
		items.FrontCargoBasket = 1
		data.Inventory.VehicleFit.CruiserBicycle = { FrontCargo = "FrontCargoBasket" }
	end
	if o.cargo == 4 then
		items.RearRackPanniers = 1
		data.Inventory.VehicleFit.CruiserBicycle.RearCargo = "RearRackPanniers"
	end
	if o.motor then
		items.WorkPickup = 1
	end
	return data
end

--------------------------------------------------------------------------------------------------
-- The player's answers

-- policy(world, call, rand) -> "Accept" | "Decline" | "Miss"
local POLICIES = {
	accept = function()
		return "Accept"
	end,
	declineMaplewood = function(_, call)
		return if isWB(call.npcId) then "Accept" else "Decline"
	end,
	mixed = function(_, _, rand)
		local r = rand()
		return if r < 0.7 then "Accept" elseif r < 0.9 then "Decline" else "Miss"
	end,
	declineAll = function()
		return "Decline"
	end,
	-- Julie's way in her screenshots (captures/level-11-playtest-2026-12-19): every Westbridge call
	-- taken, Maplewood declined again and again, about one Maplewood call in ten taken.
	julie = function(_, call, rand)
		if isWB(call.npcId) then
			return "Accept"
		end
		return if rand() < 0.1 then "Accept" else "Decline"
	end,
}

-- How long a job takes: its estimated time, a little more or less, plus the ride there (longer
-- across Maple Creek). Only timing: where the player is never changes which call rings.
local function jobSeconds(world, call, rand): number
	local job = Jobs[call.jobId]
	local there = districtOf(call.npcId)
	local ride = if there == world.at then 25 else 80
	world.at = there
	return ride + (job.estimatedSeconds or 120) * (1.0 + 0.4 * rand())
end

--------------------------------------------------------------------------------------------------
-- One run

--[[
o: save options (above), plus
  o.policy: a POLICIES name; o.calls: how many calls ring; o.seed
  o.at: where the player stands at the start ("Maplewood" or "Westbridge")
  o.noSite: { ["npc|job"] = true }
Returns { log = { ring }, world, minutes }
]]
local function run(o)
	local rand = Harness.xorshift(o.seed * 7919 + 17)
	local log = {}
	local policy = POLICIES[o.policy]
	local world
	world = Harness.newWorld(L, {
		seed = o.seed,
		level = o.level or LEVEL,
		stars = o.stars or 3,
		data = save(o),
		noSite = o.noSite,
		joinedAgo = o.joinedAgo or 1800,
		messageTickAt = 1 + math.floor(rand() * 60),
		onRing = function(w, call)
			local entry = {
				t = w.clock,
				npcId = call.npcId,
				jobId = call.jobId,
				wb = isWB(call.npcId),
				fallback = w.fallbackShown,
				callBack = call.isCallBack == true,
			}
			table.insert(log, entry)
			local action = policy(w, call, rand)
			entry.action = action
			if action ~= "Miss" then
				w.answer(action, call.id, 2 + 4 * rand())
			end
		end,
	})
	world.at = o.at or "Maplewood"
	world.onJobStart = function(w, call)
		w.job.endsAt = w.clock + jobSeconds(w, call, rand)
	end
	local guard = 0
	while #log < o.calls do
		if world.job and world.job.endsAt then
			-- nothing rings during a job: skip to its end (or the next message tick)
			local nextT = math.min(world.job.endsAt, world.nextMessageTick)
			if nextT > world.clock + 0.5 then
				world.clock = math.floor((nextT - 0.25) * 4) / 4
			end
		end
		world.advance(0.25)
		guard += 1
		if guard > 4e7 then
			error("[call-sim] the run stopped making calls")
		end
	end
	return { log = log, world = world, minutes = world.clock / 60 }
end

--------------------------------------------------------------------------------------------------
-- What's open to the player now, and why the rest isn't (QA's reading of CallService's rules,
-- checked against CallService.offersFor itself)

local function knows(data, npcId: string): boolean
	return data.Contacts[npcId] ~= nil or (data.MessageState.Intros or {})[npcId] ~= nil
end

local function eligibility(world)
	local data = world.data
	local level = world.level
	local capacity = world.CargoService.bestCapacity(world.player)
	local real = {}
	local offers = world.CallService.offersFor(world.player, nil)
	for _, offer in offers do
		real[`{offer.npcId}|{offer.jobId}`] = true
	end
	local rows = {}
	for _, npcId in CUSTOMERS do
		local npc = NPCs[npcId]
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			local open, starterOk = Districts.calls(npc.district, level)
			local starter = starterOk and job.starter == true
			local offerLevel = Calls.offerLevel(job.unlockLevel, npc.levelRequired, Districts.districtOf(npc.district) == Districts.HOME and job.starter == true)
			local why
			if not open then
				why = "district not open"
			elseif level < job.unlockLevel then
				why = "job above the player's level"
			elseif isWB(npcId) and not knows(data, npcId) then
				why = "Westbridge customer not introduced yet"
			elseif not (starter or (level >= npc.levelRequired and world.stars >= npc.starsRequired)) then
				why = "customer's level or stars"
			elseif Calls.belowWindow(offerLevel, level) then
				why = "below the six-level window"
			elseif not Calls.inWindow(offerLevel, level) then
				why = "outside the window"
			elseif world.JobService.siteFor(npcId, jobId, world.player) == nil then
				why = "no job site"
			else
				local route = job.cargoRoute and Deliveries.byId[job.cargoRoute]
				if route then
					local size = Deliveries.eligible(route, level, capacity, data.Stats.ByJob, data.Stats.LargestRoute)
					if not size then
						why = if capacity == 0 then "route: no cargo on the bike" else "route: cargo or the relationship first"
					end
				end
				if not why and job.pack then
					local size = DogWalks.packFor(job, level) or job.pack[1]
					local pack = world.JobService.packFor(world.player, npcId, size.dogs)
					if #pack < 2 then
						why = "group walk: not enough dogs"
					end
				end
			end
			table.insert(rows, {
				npcId = npcId,
				jobId = jobId,
				wb = isWB(npcId),
				why = why,
				real = real[`{npcId}|{jobId}`] == true,
			})
		end
	end
	local agree = true
	for _, r in rows do
		if (r.why == nil) ~= r.real then
			agree = false
		end
	end
	return rows, agree, #offers
end

--------------------------------------------------------------------------------------------------
-- Counting

local function stats(log)
	local s = {
		n = #log,
		wb = 0,
		jobs = {},
		wbJobs = {},
		mwJobs = {},
		customers = {},
		places = {},
		wbCustomers = {},
		pairs = {},
		sameJobAsLast = 0,
		sameCustomerAsLast = 0,
		jobInLast5 = 0,
		longestJob = 0,
		longestJobId = nil,
		longestCustomer = 0,
		longestCustomerId = nil,
		longestNoWB = 0,
		fallback = 0,
		accepted = 0,
		acceptedWB = 0,
	}
	local runJob, runCustomer, noWB = 0, 0, 0
	for i, e in log do
		local prev = log[i - 1]
		if e.wb then
			s.wb += 1
			s.wbJobs[e.jobId] = (s.wbJobs[e.jobId] or 0) + 1
			s.wbCustomers[e.npcId] = true
			noWB = 0
		else
			s.mwJobs[e.jobId] = (s.mwJobs[e.jobId] or 0) + 1
			noWB += 1
			s.longestNoWB = math.max(s.longestNoWB, noWB)
		end
		if e.fallback then
			s.fallback += 1
		end
		if e.action == "Accept" then
			s.accepted += 1
			if e.wb then
				s.acceptedWB += 1
			end
		end
		s.jobs[e.jobId] = (s.jobs[e.jobId] or 0) + 1
		s.customers[e.npcId] = (s.customers[e.npcId] or 0) + 1
		s.places[NPCs[e.npcId].address] = true
		s.pairs[`{e.npcId}|{e.jobId}`] = true
		if prev and prev.jobId == e.jobId then
			s.sameJobAsLast += 1
			runJob += 1
		else
			runJob = 1
		end
		if runJob > s.longestJob then
			s.longestJob, s.longestJobId = runJob, e.jobId
		end
		if prev and prev.npcId == e.npcId then
			s.sameCustomerAsLast += 1
			runCustomer += 1
		else
			runCustomer = 1
		end
		if runCustomer > s.longestCustomer then
			s.longestCustomer, s.longestCustomerId = runCustomer, e.npcId
		end
		for k = math.max(1, i - 5), i - 1 do
			if log[k].jobId == e.jobId then
				s.jobInLast5 += 1
				break
			end
		end
	end
	local function count(t)
		local n = 0
		for _ in t do
			n += 1
		end
		return n
	end
	s.nJobs, s.nWBJobs, s.nMWJobs = count(s.jobs), count(s.wbJobs), count(s.mwJobs)
	s.nCustomers, s.nWBCustomers, s.nPairs = count(s.customers), count(s.wbCustomers), count(s.pairs)
	s.nPlaces = count(s.places)
	-- the customers who call most: the busiest one's share, the top two's, and the most calls from
	-- one customer in any 10 calls in a row
	local ranked = {}
	for id, c in s.customers do
		table.insert(ranked, { id = id, c = c })
	end
	table.sort(ranked, function(a, b)
		return if a.c == b.c then a.id < b.id else a.c > b.c
	end)
	s.ranked = ranked
	s.busiest = ranked[1]
	s.topTwo = (ranked[1] and ranked[1].c or 0) + (ranked[2] and ranked[2].c or 0)
	s.maxIn10 = 0
	for i = 1, #log do
		local inWindow = {}
		for k = i, math.min(#log, i + 9) do
			local id = log[k].npcId
			inWindow[id] = (inWindow[id] or 0) + 1
			s.maxIn10 = math.max(s.maxIn10, inWindow[id])
		end
	end
	s.wbMaxSame = 0
	for _, c in s.wbJobs do
		s.wbMaxSame = math.max(s.wbMaxSame, c)
	end
	return s
end

local function name(npcId: string): string
	local npc = NPCs[npcId]
	return if npc then `{npc.name or npcId} ({npc.address})` else npcId
end

--------------------------------------------------------------------------------------------------
-- The runs

local PROFILES = {
	{ key = "P1", label = "Settled at Level 11: bike with basket and panniers, accepts every call", westbridge = "settled", cargo = 4, policy = "accept" },
	{ key = "P2", label = "Settled: no bike (no cargo), accepts every call", westbridge = "settled", cargo = 0, policy = "accept" },
	{ key = "P3", label = "Settled: bike, nothing fitted, plus the Work Pickup (car/van stand-in)", westbridge = "settled", cargo = "bike", motor = true, policy = "accept" },
	{ key = "P4", label = "Settled: bike with the basket only", westbridge = "settled", cargo = 2, policy = "accept" },
	{ key = "P5", label = "Settled: standing in Westbridge at the start", westbridge = "settled", cargo = 4, policy = "accept", at = "Westbridge" },
	{ key = "P6", label = "Settled: declines every Maplewood call", westbridge = "settled", cargo = 4, policy = "declineMaplewood" },
	{ key = "P7", label = "Settled: mixed answers (70% accept, 20% decline, 10% missed)", westbridge = "settled", cargo = 4, policy = "mixed" },
	{ key = "P8", label = "Settled: on the Cleaning course", westbridge = "settled", cargo = 4, policy = "accept", course = "Cleaning" },
	{ key = "P9", label = "Settled: Preferred Work Landscaping", westbridge = "settled", cargo = 4, policy = "accept", preferred = "Landscaping" },
	{ key = "P10", label = "Just reached Level 11 (Westbridge's introductions start now), accepts every call", westbridge = "new", cargo = 4, policy = "accept" },
	{ key = "P11", label = "Just reached Level 11, declines every Maplewood call", westbridge = "new", cargo = 4, policy = "declineMaplewood" },
	{ key = "P12", label = "Just reached Level 11, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined)", westbridge = "new", cargo = 4, policy = "julie" },
	{ key = "P13", label = "Settled at Level 12 (for Gameplay's figure; everyone met)", westbridge = "settled", cargo = 4, policy = "accept", level = 12 },
}

local header = if REV then `rules at {REV}` else "today's rules (working tree)"
out(`# Call-selection simulation: {header}`)
out()
local commit = process.exec("git", { "rev-parse", "--short", REV or "HEAD" })
out(`Source: {if REV then REV else "working tree"} (HEAD {string.gsub(commit.stdout, "%s+$", "")}). Level {LEVEL}. Version 6 window on: {tostring(Calls.WINDOW)}. {CALLS} calls a profile; {SESSIONS} sessions of 50 calls.`)
out()

-- 1. What can ring at Level 11
do
	local r = run({ seed = 1, calls = 1, westbridge = "settled", cargo = 4, policy = "accept" })
	local rows, agree, nOffers = eligibility(r.world)
	local byWhy, wbRows, kinds, wbKinds, mwKinds = {}, {}, {}, {}, {}
	for _, row in rows do
		local why = row.why or "can ring"
		byWhy[why] = (byWhy[why] or 0) + 1
		if row.wb and NPCs[row.npcId].levelRequired <= LEVEL + 1 then
			table.insert(wbRows, row)
		end
		if not row.why then
			kinds[row.jobId] = true
			if row.wb then
				wbKinds[row.jobId] = true
			else
				mwKinds[row.jobId] = true
			end
		end
	end
	local function n(t)
		local c = 0
		for _ in t do
			c += 1
		end
		return c
	end
	out("## 1. What can ring at Level 11 (a settled save, everyone free)")
	out()
	out(`Customer jobs in Config/NPCs: {#rows}. CallService.offersFor gives {nOffers} offers; QA's reasons below agree with it: {if agree then "yes" else "NO"}.`)
	out()
	out(`Different jobs that can ring: **{n(kinds)}**: {n(mwKinds)} Maplewood, {n(wbKinds)} Westbridge. CallService picks a job first, each with the same chance (Calls.pickOffer), so Westbridge's share is about {n(wbKinds)} in {n(kinds)} = {pct(n(wbKinds), n(kinds))}, before the last-two-jobs rule and the delivery cap.`)
	out()
	out("| Reason | Customer jobs |")
	out("|---|---|")
	for _, why in sortedKeys(byWhy) do
		out(`| {why} | {byWhy[why]} |`)
	end
	out()
	out("Maplewood jobs that can ring: " .. table.concat(sortedKeys(mwKinds), ", ") .. ".")
	out()
	out("**Westbridge, job by job:**")
	out()
	out("| Customer | Job | Level | Can ring? |")
	out("|---|---|---|---|")
	table.sort(wbRows, function(a, b)
		return if a.npcId == b.npcId then a.jobId < b.jobId else a.npcId < b.npcId
	end)
	for _, row in wbRows do
		out(`| {name(row.npcId)} | {row.jobId} | {Jobs[row.jobId].unlockLevel} | {row.why or "yes"} |`)
	end
	out()
	-- equipment: what the cargo changes
	out("**What the bike's cargo changes** (the only equipment CallService reads, through CargoService.bestCapacity):")
	out()
	out("| Equipment | Cargo units | Jobs that can ring | Excluded for cargo |")
	out("|---|---|---|---|")
	for _, c in { { 0, "No bike" }, { "bike", "Bike, nothing fitted" }, { 2, "Bike and basket" }, { 4, "Bike, basket and panniers" } } do
		local rr = run({ seed = 1, calls = 1, westbridge = "settled", cargo = c[1], policy = "accept" })
		local rws = eligibility(rr.world)
		local k, cargo = {}, 0
		for _, row in rws do
			if not row.why then
				k[row.jobId] = true
			elseif string.find(row.why, "^route") then
				cargo += 1
			end
		end
		out(`| {c[2]} | {rr.world.CargoService.bestCapacity(rr.world.player)} | {n(k)} | {cargo} |`)
	end
	out()
end

-- 2. 1,000-call profiles
out(`## 2. {CALLS} calls a profile`)
out()
out("| # | Profile | Westbridge share | Jobs offered (MW + WB) | Customers (WB) | Same job as the call before | Job seen in the 5 calls before | Longest run, same job | Longest run, same customer | Longest stretch with no Westbridge call | Calls an hour |")
out("|---|---|---|---|---|---|---|---|---|---|---|")
local detail = {}
local sameAs = {}
for _, p in PROFILES do
	local o = table.clone(p)
	o.seed = 1000 + #detail
	o.calls = CALLS
	local r = run(o)
	local s = stats(r.log)
	table.insert(detail, { p = p, s = s, r = r })
	out(
		`| {p.key} | {p.label} | {pct(s.wb, s.n)} ({s.wb} of {s.n}) | {s.nJobs} ({s.nMWJobs} + {s.nWBJobs}) | {s.nCustomers} ({s.nWBCustomers}) | {pct(s.sameJobAsLast, s.n)} | {pct(s.jobInLast5, s.n)} | {s.longestJob} | {s.longestCustomer} | {s.longestNoWB} | {string.format("%.0f", s.n / (r.minutes / 60))} |`
	)
	if p.key == "P1" or p.key == "P5" then
		sameAs[p.key] = r.log
	end
end
out()
-- location: the same seed from each district gives the same calls?
do
	local a = run({ seed = 77, calls = 200, westbridge = "settled", cargo = 4, policy = "accept", at = "Maplewood" })
	local b = run({ seed = 77, calls = 200, westbridge = "settled", cargo = 4, policy = "accept", at = "Westbridge" })
	local same = true
	for i = 1, 200 do
		if a.log[i].jobId ~= b.log[i].jobId or a.log[i].npcId ~= b.log[i].npcId then
			same = false
		end
	end
	out(`**Where the player stands:** with the same random numbers, 200 calls started in Maplewood and 200 started in Westbridge were {if same then "**identical, call for call**" else "different"}. CallService never reads the player's position; only the ride to each job (timing) changes.`)
	out()
end
-- the customers who call most, per profile
out("**Customers:** who calls most (Gameplay asked for the busiest customer's share and the longest run of one customer).")
out()
out("| # | Busiest customer | Second | The two together | Most calls from one customer in any 10 in a row | Longest run, same customer |")
out("|---|---|---|---|---|---|")
for _, d in detail do
	local s = d.s
	local a, b = s.ranked[1], s.ranked[2]
	out(
		`| {d.p.key} | {a and `{a.id} {pct(a.c, s.n)}` or "–"} | {b and `{b.id} {pct(b.c, s.n)}` or "–"} | {pct(s.topTwo, s.n)} | {s.maxIn10} | {s.longestCustomer} |`
	)
end
out()
-- per-profile Westbridge breakdown
out("**Westbridge calls by job** (calls in each 1,000-call profile):")
out()
local wbJobIds = {}
local jobOwner: { [string]: string } = {}
for _, id in westbridgeAt(LEVEL) do
	for _, j in NPCs[id].jobs do
		if Jobs[j].unlockLevel <= LEVEL then
			table.insert(wbJobIds, j)
			jobOwner[j] = id
		end
	end
end
table.sort(wbJobIds)
out("| # | " .. table.concat(wbJobIds, " | ") .. " |")
out("|---|" .. string.rep("---|", #wbJobIds))
for _, d in detail do
	local cells = {}
	for _, j in wbJobIds do
		table.insert(cells, tostring(d.s.wbJobs[j] or 0))
	end
	out(`| {d.p.key} | ` .. table.concat(cells, " | ") .. " |")
end
out()
-- the most offered jobs in P1
do
	local s = detail[1].s
	local ranked = {}
	for j, c in s.jobs do
		table.insert(ranked, { j = j, c = c })
	end
	table.sort(ranked, function(a, b)
		return if a.c == b.c then a.j < b.j else a.c > b.c
	end)
	local parts = {}
	for i = 1, #ranked do
		table.insert(parts, `{ranked[i].j} {ranked[i].c}`)
	end
	out(`**P1, calls by job:** ` .. table.concat(parts, ", ") .. ".")
	out()
end
-- accepted vs declined
out("**Answers:** what each profile accepted.")
out()
out("| # | Accepted | Westbridge share of accepted jobs | Minutes for the calls |")
out("|---|---|---|---|")
for _, d in detail do
	out(`| {d.p.key} | {d.s.accepted} | {pct(d.s.acceptedWB, d.s.accepted)} | {string.format("%.0f", d.r.minutes)} |`)
end
out()
-- the introductions, for the new players
for _, d in detail do
	if d.p.westbridge == "new" then
		local parts = {}
		for _, intro in d.r.world.intros do
			table.insert(parts, `{intro.npcId} at {string.format("%.0f", intro.at / 60)} min`)
		end
		out(`**{d.p.key}, Westbridge introductions:** ` .. table.concat(parts, ", ") .. ".")
		out()
	end
end

-- 3. 50-call sessions like Julie's
out(`## 3. {SESSIONS} sessions of 50 calls, like Julie's`)
out()
out("An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).")
out()
out("**Julie's session** (her report and her 9 screenshots): about 50 calls, 11 of them Westbridge's from 5 jobs (Junction's sweep 3, Sawyer's yard 3, Harvest Foods' windows 2, Mr. Ortiz's leaves 2, the Travel Center's wash 1). None from Mrs. Bennett or Mr. Delgado. Maplewood declined again and again, a few taken.")
out()
local function p1(x: number): string
	return string.format("%.1f%%", 100 * x)
end
local function mean(t)
	local sum = 0
	for _, v in t do
		sum += v
	end
	return if #t > 0 then sum / #t else 0
end
local function sessions(o, n)
	local buildable, canCall = 0, {}
	for _, j in wbJobIds do
		if not (o.noSite and o.noSite[`{jobOwner[j]}|{j}`]) then
			buildable += 1
			canCall[jobOwner[j]] = true
		end
	end
	local wbCounts = {}
	local c = {
		uniq = {},
		repeats = {},
		minutes = {},
		firstWB = {},
		metAll = {},
		busiest = {},
		topTwo = {},
		collinsFoster = {},
		maxIn10 = {},
		bennettAt = {},
		delgadoAt = {},
	}
	local k = { three = 0, allRang = 0, balanced = 0, noBennett = 0, noDelgado = 0, neither = 0, hers = 0, metN = 0, everyone = 0 }
	local nCanCall = 0
	for _ in canCall do
		nCanCall += 1
	end
	for i = 1, n do
		local oo = table.clone(o)
		oo.seed = 50000 + i
		oo.calls = 50
		local r = run(oo)
		local s = stats(r.log)
		table.insert(wbCounts, s.wb)
		table.insert(c.uniq, s.nWBJobs)
		table.insert(c.repeats, s.wb - s.nWBJobs)
		table.insert(c.minutes, r.minutes)
		table.insert(c.busiest, s.busiest.c / s.n)
		table.insert(c.topTwo, s.topTwo / s.n)
		table.insert(c.collinsFoster, ((s.customers.Collins or 0) + (s.customers.Foster or 0)) / s.n)
		table.insert(c.maxIn10, s.maxIn10)
		if s.wbMaxSame >= 3 then
			k.three += 1
		end
		if s.nWBCustomers >= nCanCall then
			k.everyone += 1
		end
		if s.nWBJobs >= buildable then
			k.allRang += 1
		end
		if s.wb == 0 or s.wbMaxSame <= 2 * s.wb / buildable then
			k.balanced += 1
		end
		for _, e in r.log do
			if e.wb then
				table.insert(c.firstWB, e.t / 60)
				break
			end
		end
		if #r.world.intros >= #westbridgeAt(LEVEL) then
			table.insert(c.metAll, r.world.intros[#r.world.intros].at / 60)
			k.metN += 1
		end
		-- Mrs. Bennett and Mr. Delgado: did they call, and how many calls came after their
		-- introduction (the calls they could have had)?
		local calledB, calledD = (s.customers.Bennett or 0) > 0, (s.customers.Delgado or 0) > 0
		if not calledB then
			k.noBennett += 1
		end
		if not calledD then
			k.noDelgado += 1
		end
		if not calledB and not calledD then
			k.neither += 1
			if s.wb <= 11 then
				k.hers += 1
			end
		end
		local introAt = {}
		for _, intro in r.world.intros do
			introAt[intro.npcId] = intro.at
		end
		for who, list in { Bennett = c.bennettAt, Delgado = c.delgadoAt } do
			local after = 0
			for _, e in r.log do
				if introAt[who] and e.t > introAt[who] then
					after += 1
				end
			end
			if o.westbridge == "settled" then
				after = #r.log
			end
			table.insert(list, after)
		end
	end
	table.sort(wbCounts)
	return {
		wbMean = mean(wbCounts),
		wbP10 = wbCounts[math.max(1, math.floor(n * 0.1))],
		wbP90 = wbCounts[math.max(1, math.floor(n * 0.9))],
		uniq = mean(c.uniq),
		repeats = mean(c.repeats),
		minutes = mean(c.minutes),
		firstWB = mean(c.firstWB),
		metAll = mean(c.metAll),
		metShare = k.metN / n,
		busiest = mean(c.busiest),
		topTwo = mean(c.topTwo),
		collinsFoster = mean(c.collinsFoster),
		maxIn10 = mean(c.maxIn10),
		bennettAfter = mean(c.bennettAt),
		delgadoAfter = mean(c.delgadoAt),
		three = k.three / n,
		allRang = k.allRang / n,
		balanced = k.balanced / n,
		noBennett = k.noBennett / n,
		noDelgado = k.noDelgado / n,
		neither = k.neither / n,
		everyone = k.everyone / n,
		hers = k.hers / n,
	}
end
local SESSION_KINDS = {
	{ label = "S1. Accepts every call", o = { westbridge = "new", cargo = 4, policy = "accept" } },
	{ label = "S2. Accepts every call, on the Cleaning course", o = { westbridge = "new", cargo = 4, policy = "accept", course = "Cleaning" } },
	{ label = "S3. Mixed answers (70% accept, 20% decline, 10% missed)", o = { westbridge = "new", cargo = 4, policy = "mixed" } },
	{ label = "S4. Settled save (everyone met), accepts every call", o = { westbridge = "settled", cargo = 4, policy = "accept" } },
	{ label = "S5. Julie's way: Westbridge taken, 9 in 10 Maplewood calls declined", o = { westbridge = "new", cargo = 4, policy = "julie" } },
	{ label = "S6. Julie's way, every Maplewood call declined", o = { westbridge = "new", cargo = 4, policy = "declineMaplewood" } },
	{
		label = "S7. Julie's way, if Mrs. Bennett's two jobs and Mr. Delgado's detail had no site",
		o = {
			westbridge = "new",
			cargo = 4,
			policy = "julie",
			noSite = {
				["Bennett|TownHallDocuments"] = true,
				["Bennett|TownHallLawn"] = true,
				["Delgado|ExteriorDetail"] = true,
			},
		},
	},
}
local results = {}
for _, kind in SESSION_KINDS do
	table.insert(results, { label = kind.label, r = sessions(kind.o, SESSIONS) })
end
out("**Westbridge in 50 calls:**")
out()
out("| Session | Westbridge calls of 50 (mean; 10th–90th percentile) | Different Westbridge jobs (mean) | Westbridge calls repeating a job already offered (mean) | A Westbridge job offered 3 or more times | Minutes (mean) |")
out("|---|---|---|---|---|---|")
for _, v in results do
	local r = v.r
	out(`| {v.label} | {string.format("%.1f", r.wbMean)} ({r.wbP10}–{r.wbP90}) | {string.format("%.1f", r.uniq)} | {string.format("%.1f", r.repeats)} | {p1(r.three)} | {string.format("%.0f", r.minutes)} |`)
end
out()
out("**The customers Julie never heard from:** how often a session has no call from them, and how many calls came after each was introduced (the calls they could have had).")
out()
out("| Session | No call from Mrs. Bennett | Calls after her introduction (mean) | No call from Mr. Delgado | Calls after his introduction (mean) | Neither called | Neither called, and 11 or fewer Westbridge calls (like hers) | Every Westbridge customer who can call did |")
out("|---|---|---|---|---|---|---|---|")
for _, v in results do
	local r = v.r
	out(`| {v.label} | {p1(r.noBennett)} | {string.format("%.0f", r.bennettAfter)} | {p1(r.noDelgado)} | {string.format("%.0f", r.delgadoAfter)} | {p1(r.neither)} | {p1(r.hers)} | {p1(r.everyone)} |`)
end
out()
out("**Variety, customers and timing:** (\"built\": the Level 11 Westbridge jobs the session lets ring)")
out()
out("| Session | Every built Westbridge job rang | The busiest Westbridge job at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |")
out("|---|---|---|---|---|---|---|---|")
for _, v in results do
	local r = v.r
	out(
		`| {v.label} | {p1(r.allRang)} | {p1(r.balanced)} | {p1(r.busiest)} | {p1(r.collinsFoster)} | {string.format("%.1f", r.maxIn10)} | {string.format("%.0f", r.firstWB)} | {if r.metShare == 0 then "– (already met)" else `{string.format("%.0f", r.metAll)} ({p1(r.metShare)})`} |`
	)
end
out()

local warnings = {}
for _, d in detail do
	for _, w in d.r.world.warnings do
		warnings[w] = true
	end
end
if next(warnings) then
	out("**Warnings from the game's code during the runs:**")
	for _, w in sortedKeys(warnings) do
		out("- " .. w)
	end
	out()
end

local text = table.concat(lines, "\n")
print(text)
if OUT then
	fs.writeFile(OUT, text .. "\n")
end
