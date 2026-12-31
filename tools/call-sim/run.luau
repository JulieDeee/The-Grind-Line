--!nocheck
-- QA's call-selection simulator (Julie's Level 11 playtest report, 2026-12-19, section 5).
--
--   lune run tools/call-sim/run                       today's rules (the working tree)
--   lune run tools/call-sim/run -- --rev <git rev>    the same runs on another revision's rules
--   options: --calls N (default 1000), --sessions N (50-call sessions, default 2000),
--            --out <file> (also write the report there), --quick (fewer runs, for a check),
--            --level N (the level the report judges, default 11; 12 for the 60-jobs ladder)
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

-- (QA, 2026-12-24) --settled: a preview of Level 12's settled list before it's switched on. This
-- run loads Config/Calls with LEVEL_12_SETTLED on and every pending job unpending (the eight new
-- jobs, on gameplay/level12-jobs), as the save that switches them on will. The files don't change.
local SETTLED = arg("--settled") ~= nil
local PATCH: { [string]: (string) -> string }? = if SETTLED
	then {
		["src/shared/Config/Calls.luau"] = function(text: string): string
			local changed, n = string.gsub(text, "Calls%.LEVEL_12_SETTLED = false", "Calls.LEVEL_12_SETTLED = true")
			if n ~= 1 then
				error("[call-sim] --settled: no `Calls.LEVEL_12_SETTLED = false` in Config/Calls")
			end
			return changed
		end,
	}
	else nil
-- (QA, 2026-12-25) --level13: Level 13 switched on (Config/Levels LEVEL_13), as the save that opens it
-- will: its 34 new jobs and two customers unpend, the 85% split and the level cap follow the switch.
-- Use it with --level 13. The files don't change.
if arg("--level13") ~= nil then
	PATCH = PATCH or {}
	PATCH["src/shared/Config/Levels.luau"] = function(text: string): string
		local changed, n = string.gsub(text, "Levels%.LEVEL_13 = false", "Levels.LEVEL_13 = true")
		if n ~= 1 then
			error("[call-sim] --level13: no `Levels.LEVEL_13 = false` in Config/Levels")
		end
		return changed
	end
end
-- (Gameplay, 2026-12-26) --level14: Level 14 switched on the same way. Use it with --level 14.
if arg("--level14") ~= nil then
	PATCH = PATCH or {}
	PATCH["src/shared/Config/Levels.luau"] = function(text: string): string
		local changed, n = string.gsub(text, "Levels%.LEVEL_14 = false", "Levels.LEVEL_14 = true")
		if n ~= 1 then
			error("[call-sim] --level14: no `Levels.LEVEL_14 = false` in Config/Levels")
		end
		return changed
	end
end
-- (Gameplay, 2026-12-28) --level15: Level 15 switched on, with its whole properties (PropertyService). Use it with
-- --level 15.
if arg("--level15") ~= nil then
	PATCH = PATCH or {}
	PATCH["src/shared/Config/Levels.luau"] = function(text: string): string
		local changed, n = string.gsub(text, "Levels%.LEVEL_15 = false", "Levels.LEVEL_15 = true")
		if n ~= 1 then
			error("[call-sim] --level15: no `Levels.LEVEL_15 = false` in Config/Levels")
		end
		return changed
	end
end
-- (Gameplay, 2026-12-31) --level16: Level 16 switched on. Use it with --level 16.
if arg("--level16") ~= nil then
	PATCH = PATCH or {}
	PATCH["src/shared/Config/Levels.luau"] = function(text: string): string
		local changed, n = string.gsub(text, "Levels%.LEVEL_16 = false", "Levels.LEVEL_16 = true")
		if n ~= 1 then
			error("[call-sim] --level16: no `Levels.LEVEL_16 = false` in Config/Levels")
		end
		return changed
	end
end
local L = Harness.loader(REV, PATCH)
local NPCs = L.shared("src/shared/Config/NPCs.luau")
local Jobs = L.shared("src/shared/Config/Jobs.luau")
local Calls = L.shared("src/shared/Config/Calls.luau")
local UNPENDED: { string } = {}
if SETTLED then
	for id, job in Jobs do
		if type(job) == "table" and job.pending then
			job.pending = nil
			table.insert(UNPENDED, id)
		end
	end
	table.sort(UNPENDED)
end
-- (Gameplay, 2026-12-24) A job replaced by a bigger one (`outgrownBy` in Config/Jobs) stops being
-- offered once that one can ring for this player: the game's own rule, Calls.outgrown.
local function isOutgrown(world, job): boolean
	if type(Calls.outgrown) ~= "function" or type(job) ~= "table" or job.outgrownBy == nil then
		return false
	end
	return Calls.outgrown(job, world.CallService.callableJobs(world.player), Jobs)
end
-- For the per-job tables, which aren't one player's: a job whose bigger job is open at this level
-- (not pending, not retired, unlocked) is left out.
local function outgrownAt(jobId: string, level: number): boolean
	-- (Level 13) the whole line of bigger versions, as Calls.outgrown looks along it
	local id = Jobs[jobId] and Jobs[jobId].outgrownBy
	for _ = 1, 5 do
		local big = id and Jobs[id]
		if not big then
			return false
		elseif not big.pending and big.unlockLevel <= level and not (type(Calls.retired) == "function" and Calls.retired(id, level)) then
			return true
		end
		id = big.outgrownBy
	end
	return false
end
local Districts = L.shared("src/shared/Config/Districts.luau")
local Deliveries = L.shared("src/shared/Config/Deliveries.luau")
local DogWalks = L.shared("src/shared/Config/DogWalks.luau")
local QualConfig = L.shared("src/shared/Config/Qualifications.luau")
local Levels = L.shared("src/shared/Config/Levels.luau")
-- (QA, 2026-12-22) A job type is what the game's pick weighs: a family (Calls.FAMILIES, the
-- delivery routes or the Motor Row managers' details) is one job type. R1, R3 and the balance count
-- job types, as Gameplay's unit test does; before this they counted job ids, so the five dealer
-- details (one job type shared by five customers) could never all ring.
local typeOf: (string) -> string = if type(Calls.familyOf) == "function" then Calls.familyOf else function(jobId)
	return jobId
end

-- (QA, 2026-12-24) --level 12: the whole report at Level 12. Its "just reached" saves have met
-- every Level 11 customer and done their jobs, with Level 12's introductions starting now (as
-- --audit's A6). Section 4 (the first Level 11 call) stays at Level 11 in every report.
local LEVEL = tonumber(arg("--level") or "") or 11
-- (Julie, 2026-12-24, "Yes, use the plan": the 60-jobs ladder) Jobs that stop ringing from a level.
-- QA's reasons read the game's own list, so R5 and R10 judge what the game offers at Level 12.
local function atLevel(text: string): string
	if LEVEL == 11 then
		return text
	end
	return (string.gsub(text, "Level 11", `Level {LEVEL}`))
end
local function isRetired(jobId: string, level: number): boolean
	if Jobs[jobId] and Jobs[jobId].stopOf then
		return true -- (Level 15) a whole property's stop never rings by itself: the property does (WHOLE)
	end
	if type(Calls.retired) == "function" then
		return Calls.retired(jobId, level) == true
	end
	local at = type(Calls.RETIRED_FROM) == "table" and Calls.RETIRED_FROM[jobId] or nil
	return at ~= nil and level >= at
end
local EPOCH = 1_800_000_000
-- (Level 15) Calls about whole properties come on top of the ordinary ones the report judges: how many, of all.
local WHOLE = { calls = 0, all = 0 }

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

-- R11 reads Julie's balance in the pick itself. While PROBE.on, every PROBE.every-th
-- Calls.pickCall that CallService makes is swept exactly: its one random roll maps to the offers
-- in pickCall's own order (job, then customer), so bisecting the roll gives each offer's chance.
-- The customers with a chance in that pick are the district's average, as in the balance.
local PROBE = { on = false, every = 20, n = 0, picks = 0, worst = 0, where = "", key = "" }
-- (Wave A) Jobs that are built but whose pay and XP wait for Julie (Config/Jobs `pending`):
-- CallService never offers them. W1 counts every offer and every call of one, over the whole run.
local PENDING: { [string]: boolean } = {}
for id, job in Jobs do
	if type(job) == "table" and job.pending then
		PENDING[id] = true
	end
end
local PENDING_SEEN = { picks = 0, offers = 0, rung = 0 }
if type(Calls.pickCall) == "function" then
	local pickCall = Calls.pickCall
	local function sweep(offers, ctx)
		local function at(r: number)
			local c = table.clone(ctx)
			c.random = function()
				return r
			end
			return pickCall(offers, c)
		end
		local function same(a, b)
			return a ~= nil and b ~= nil and a.jobId == b.jobId and a.npcId == b.npcId
		end
		local chance: { [string]: number } = {}
		local lo, cur = 0, at(0)
		while cur do
			local a, b = lo, 1
			if same(at(1 - 1e-12), cur) then
				chance[cur.npcId] = (chance[cur.npcId] or 0) + (1 - lo)
				break
			end
			for _ = 1, 32 do
				local m = (a + b) / 2
				if same(at(m), cur) then
					a = m
				else
					b = m
				end
			end
			chance[cur.npcId] = (chance[cur.npcId] or 0) + (b - lo)
			lo, cur = b, at(b)
		end
		local byD = {}
		for id, p in chance do
			if p > 1e-9 then
				local d = districtOf(id)
				byD[d] = byD[d] or { total = 0, n = 0, top = 0, who = "" }
				local v = byD[d]
				v.total += p
				v.n += 1
				if p > v.top then
					v.top, v.who = p, id
				end
			end
		end
		for d, v in byD do
			if v.n > 1 then
				local ratio = v.top / (v.total / v.n)
				if ratio > PROBE.worst then
					PROBE.worst, PROBE.where = ratio, `{v.who} in {PROBE.key}, {d}`
				end
			end
		end
		PROBE.picks += 1
	end
	Calls.pickCall = function(offers, ctx)
		PENDING_SEEN.picks += 1
		for _, offer in offers do
			if PENDING[offer.jobId] then
				PENDING_SEEN.offers += 1
			end
		end
		if PROBE.on then
			PROBE.n += 1
			if PROBE.n % PROBE.every == 0 then
				sweep(offers, ctx)
			end
		end
		return pickCall(offers, ctx)
	end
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
		-- (Level 15) not one who only calls about whole properties (Mr. Langford): theirs aren't in the report
		local own = false
		for _, jobId in if type(npc) == "table" and npc.id == id then npc.jobs else {} do
			own = own or not (Jobs[jobId] and Jobs[jobId].stopOf)
		end
		if own then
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
		-- (o.metUpTo: only the customers of that level and below met, e.g. 11 for a save that has
		-- just reached Level 12, whose Level 12 introductions start now)
		for _, id in westbridgeAt(o.metUpTo or o.level or LEVEL) do
			data.MessageState.Intros[id] = EPOCH - 86400
			local byJob, done = {}, 0
			for _, jobId in NPCs[id].jobs do
				if Jobs[jobId] and not Jobs[jobId].pending and Jobs[jobId].unlockLevel <= (o.metUpTo or o.level or LEVEL) then
					byJob[jobId] = 2
					done += 2
					data.Stats.ByJob[jobId] = (data.Stats.ByJob[jobId] or 0) + 2
				end
			end
			data.Contacts[id] = { unlocked = true, jobsDone = done, byJob = byJob, metAt = EPOCH - 86400, lastJob = NPCs[id].jobs[1] }
		end
	end
	if o.westbridge == "hers" then
		-- like Julie's save (Executive Development, after her playtest): the welcome and every Level
		-- 11 introduction but Mrs. Bennett's, the jobs her screenshots show done, and no introduction
		-- of Mrs. Bennett ever recorded
		data.MessageState.Milestones[(L.shared("src/shared/Config/MessageTexts.luau")).WESTBRIDGE_WELCOME.id] = EPOCH
			- 86400
		local done = { Ortiz = { FrontageLeaves = 2 }, Sawyer = { YardCleanup = 1 }, Hayes = { WarehouseSweep = 1 } }
		if o.hers == "gameplay" then
			-- Gameplay's Studio Play save: the six other Level 11 Westbridge customers met, one job each
			done = {}
			for _, id in westbridgeAt(o.level or LEVEL) do
				local jobId = NPCs[id].jobs[1]
				if id ~= "Bennett" and Jobs[jobId] and not Jobs[jobId].pending and Jobs[jobId].unlockLevel <= (o.level or LEVEL) then
					done[id] = { [jobId] = 1 }
				end
			end
		end
		for _, id in westbridgeAt(o.level or LEVEL) do
			if id ~= "Bennett" then
				data.MessageState.Intros[id] = EPOCH - 7200
				if done[id] then
					local n = 0
					for jobId, c in done[id] do
						n += c
						data.Stats.ByJob[jobId] = (data.Stats.ByJob[jobId] or 0) + c
					end
					data.Contacts[id] = { unlocked = true, jobsDone = n, byJob = table.clone(done[id]), metAt = EPOCH - 7200, lastJob = NPCs[id].jobs[1] }
				end
			end
		end
		data.MessageState.LastIntro = EPOCH - 3600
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
	-- the first-call checks (Mrs. Bennett's documents run, Julie's decision L2): the documents run
	-- declined or missed the first time (or the first two times) it rings; everything else taken
	declineDocs1 = function(w, call)
		if call.jobId == "TownHallDocuments" then
			w.docsSeen = (w.docsSeen or 0) + 1
			if w.docsSeen <= 1 then
				return "Decline"
			end
		end
		return "Accept"
	end,
	missDocs1 = function(w, call)
		if call.jobId == "TownHallDocuments" then
			w.docsSeen = (w.docsSeen or 0) + 1
			if w.docsSeen <= 1 then
				return "Miss"
			end
		end
		return "Accept"
	end,
	declineDocs2 = function(w, call)
		if call.jobId == "TownHallDocuments" then
			w.docsSeen = (w.docsSeen or 0) + 1
			if w.docsSeen <= 2 then
				return "Decline"
			end
		end
		return "Accept"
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
	-- (world.pace: the share of the call's time a quicker player takes; 1, the call's own time)
	return ride + (job.estimatedSeconds or 120) * (world.pace or 1) * (1.0 + 0.4 * rand())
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
	if (o.level or LEVEL) > 11 and o.westbridge == "new" and not o.metUpTo then
		o = table.clone(o)
		o.westbridge, o.metUpTo = "settled", (o.level or LEVEL) - 1
	end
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
			WHOLE.all += 1
			if call.property then
				WHOLE.calls += 1
				local action = policy(w, call, rand)
				if action ~= "Miss" then
					w.answer(action, call.id, 2 + 4 * rand())
				end
				return
			end
			local entry = {
				t = w.clock,
				npcId = call.npcId,
				jobId = call.jobId,
				wb = isWB(call.npcId),
				fallback = w.fallbackShown,
				callBack = call.isCallBack == true,
				siteId = call.siteId,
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
	world.pace = o.pace
	world.onJobStart = function(w, call)
		w.job.endsAt = w.clock + jobSeconds(w, call, rand)
	end
	local guard = 0
	local switched = false
	while #log < o.calls do
		-- (o.switchAt, o.switchTo) Preferred Work set from the phone partway through, as Julie did in
		-- her Level 12 play (2026-12-20): once call switchAt is answered and its job is over, the
		-- player chooses switchTo (CallService's "Prefer" action)
		if o.switchAt and not switched and #log >= o.switchAt and world.pending == nil and world.job == nil then
			switched = true
			world.handlers.CallAction(world.player, "Prefer", o.switchTo)
		end
		if world.job and world.job.endsAt then
			-- nothing rings during a job: skip to its end (or the next message tick)
			local nextT = math.min(world.job.endsAt, world.nextEvent())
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
			if job.pending then
				why = "pending: its pay and XP wait for Julie"
			elseif isRetired(jobId, level) then
				why = "retired at this level (the 60-jobs ladder)"
			elseif isOutgrown(world, job) then
				why = `outgrown: its bigger job {job.outgrownBy} can ring`
			elseif not open then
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
		wbTypes = {},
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
		if PENDING[e.jobId] then
			PENDING_SEEN.rung += 1
		end
		if e.wb then
			s.wb += 1
			s.wbJobs[e.jobId] = (s.wbJobs[e.jobId] or 0) + 1
			s.wbTypes[typeOf(e.jobId)] = (s.wbTypes[typeOf(e.jobId)] or 0) + 1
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
	s.wbMaxSameType = 0
	for _, c in s.wbTypes do
		s.wbMaxSameType = math.max(s.wbMaxSameType, c)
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
for _, p in PROFILES do
	p.label = atLevel(p.label)
end

--------------------------------------------------------------------------------------------------
-- (Julie's Level 11 and 12 live playtest, 2026-12-20, section 3, and her answer: "automotive care
-- but i did half way thorugh") --switch: settled Level 12 sittings of 50 calls with no focus, with
-- Automotive Care from the start, and with it switched on after call 25, each at the calls' own
-- times and at a quicker player's pace. Each half (calls 1-25, 26-50) is counted apart: Mr.
-- Delgado's calls, his most in any 10 minutes, repeats within a few calls, and Automotive Care's
-- share of calls (her "Yes, call more"). Only this report runs.
if arg("--switch") ~= nil then
	local SSESSIONS = tonumber(arg("--sessions") or "") or (if QUICK then 40 else 300)
	local PACE = tonumber(arg("--pace") or "") or 0.35
	local SKILL = "AutomotiveCare"
	local base = { level = 12, westbridge = "settled", cargo = 4, policy = "accept" }
	local SP = {}
	for _, pace in { 1, PACE } do
		local when = if pace == 1 then "the calls' own times" else `{math.floor(pace * 100 + 0.5)}% of the calls' times`
		local function add(key, label, extra)
			local p = table.clone(base)
			p.key, p.label, p.pace = `{key}{if pace == 1 then "" else " quick"}`, `{label}, at {when}`, if pace == 1 then nil else pace
			for k, v in extra do
				p[k] = v
			end
			table.insert(SP, p)
		end
		add("S1", "Level 12, settled, no Preferred Work", {})
		add("S2", "Level 12, settled, Preferred Work Automotive Care from the start", { preferred = SKILL })
		add("S3", "Level 12, settled, Automotive Care switched on after call 25 (Julie's way)", { switchAt = 25, switchTo = SKILL })
	end
	local function pct(a: number, b: number): string
		return if b > 0 then string.format("%.1f%%", 100 * a / b) else "–"
	end
	local function gives(jobId: string, skill: string): boolean
		local job = Jobs[jobId]
		local v = job and job.skills and job.skills[skill]
		return type(v) == "number" and v > 0
	end
	-- per half: Delgado's calls; his most in any 600 s starting in the half; sittings with 3 or more
	-- of his in 10 minutes; 3 of his in 5 calls in a row; calls with the same job / customer among
	-- the 3 before; the skill's calls
	local function halfStats()
		return {
			calls = 0, delgado = 0, most10 = 0, three10 = 0, three5 = 0, jobIn3 = 0, custIn3 = 0, skill = 0, minutes = 0,
			anyThree10 = 0, -- sittings where any one customer has 3 or more calls in 10 minutes
			skillPairs = {}, -- the skill's calls by customer and job
		}
	end
	local res = {}
	for i, p in SP do
		local halves = { halfStats(), halfStats() }
		for s = 1, SSESSIONS do
			local so = table.clone(p)
			so.seed, so.calls = 80000 + i * 1000 + s, 50
			local log = run(so).log
			for h = 1, 2 do
				local st = halves[h]
				local from, to = if h == 1 then 1 else 26, if h == 1 then 25 else 50
				local most10, most5 = 0, 0
				local anyThree = false
				for n = from, to do
					local c = log[n]
					st.calls += 1
					if gives(c.jobId, SKILL) then
						st.skill += 1
						local k = `{c.npcId}|{c.jobId}`
						st.skillPairs[k] = (st.skillPairs[k] or 0) + 1
					end
					local same = 0
					for m = n, #log do
						if log[m].t - c.t >= 600 then
							break
						end
						if log[m].npcId == c.npcId then
							same += 1
						end
					end
					anyThree = anyThree or same >= 3
					local jobSeen, custSeen = false, false
					for b = math.max(1, n - 3), n - 1 do
						jobSeen = jobSeen or log[b].jobId == c.jobId
						custSeen = custSeen or log[b].npcId == c.npcId
					end
					if jobSeen then
						st.jobIn3 += 1
					end
					if custSeen then
						st.custIn3 += 1
					end
					if c.npcId == "Delgado" then
						st.delgado += 1
						local inTen, inFive = 0, 0
						for m = n, #log do
							if log[m].t - c.t >= 600 then
								break
							end
							if log[m].npcId == "Delgado" then
								inTen += 1
							end
						end
						for m = n, math.min(#log, n + 4) do
							if log[m].npcId == "Delgado" then
								inFive += 1
							end
						end
						most10, most5 = math.max(most10, inTen), math.max(most5, inFive)
					end
				end
				st.minutes += (log[to].t - log[from].t) / 60
				st.most10 += most10
				if anyThree then
					st.anyThree10 += 1
				end
				if most10 >= 3 then
					st.three10 += 1
				end
				if most5 >= 3 then
					st.three5 += 1
				end
			end
		end
		res[i] = { p = p, halves = halves }
		print(`[switch] {p.key} done`)
	end

	local header = if REV then `rules at {REV}` else "today's rules (working tree)"
	local commit = process.exec("git", { "rev-parse", "--short", REV or "HEAD" })
	out(`# Automotive Care switched on partway through a Level 12 sitting: {header}`)
	out()
	out(`Source: {if REV then REV else "working tree"} (HEAD {string.gsub(commit.stdout, "%s+$", "")}). {SSESSIONS} sittings of 50 calls a profile. Julie's Level 11 and 12 live playtest (2026-12-20), section 3, and her answer: she set Automotive Care partway through her Level 12 play.`)
	out()
	out(`**How:** QA's call simulator runs the game's own CallService, Calls, MessageService and configs on a simulated clock, one player, a settled Level 12 save (everyone met), every call accepted. Preferred Work is switched with CallService's own "Prefer" action, once call 25 is answered and its job is over. Each job takes the ride (25 s in the district, 80 s across) plus its call's time, a little more or less; "quick" profiles take {math.floor(PACE * 100 + 0.5)}% of the call's time, about what Gameplay measured for Westbridge's jobs (gameplay-job-times-2026-12-20), since most end at their minimum. Each half of the sitting is counted apart: calls 1–25 and 26–50.`)
	out()
	out("## The profiles")
	out()
	for _, x in res do
		out(`- **{x.p.key}:** {x.p.label}.`)
	end
	out()
	out("## Each half of the sitting")
	out()
	out("| Profile | Half | Minutes (mean) | Mr. Delgado's calls (mean) | His most in any 10 minutes (mean) | Sittings with 3 or more of his in 10 minutes | Sittings with 3 of his in 5 calls in a row | Sittings with any one customer 3 or more times in 10 minutes | Same job in the 3 calls before | Same customer in the 3 calls before | Automotive Care's share of calls |")
	out("|---|---|---|---|---|---|---|---|---|---|---|")
	for _, x in res do
		for h, st in x.halves do
			out(`| {x.p.key} | {if h == 1 then "calls 1–25" else "calls 26–50"} | {string.format("%.0f", st.minutes / SSESSIONS)} | {string.format("%.1f", st.delgado / SSESSIONS)} | {string.format("%.1f", st.most10 / SSESSIONS)} | {pct(st.three10, SSESSIONS)} | {pct(st.three5, SSESSIONS)} | {pct(st.anyThree10, SSESSIONS)} | {pct(st.jobIn3, st.calls)} | {pct(st.custIn3, st.calls)} | {pct(st.skill, st.calls)} |`)
		end
	end
	out()
	-- every Automotive Care job that can ring (CallService's offers on the settled save, with the
	-- skill), and how often each rang after the switch: every one must ring (Julie's new jobs, 2026-12-20)
	local e = table.clone(base)
	e.seed, e.calls = 1, 1
	local acRows = {}
	for _, row in eligibility(run(e).world) do
		if not row.why and gives(row.jobId, SKILL) then
			table.insert(acRows, row)
		end
	end
	table.sort(acRows, function(a, b)
		return if a.npcId ~= b.npcId then a.npcId < b.npcId else a.jobId < b.jobId
	end)
	out("## Automotive Care's jobs after the switch (calls 26–50)")
	out()
	out("Every Automotive Care assignment that can ring on the settled Level 12 save, and its calls per sitting in the second half. The share is of Automotive Care's calls there.")
	out()
	local cols = {}
	for _, x in res do
		if x.p.switchAt or x.p.preferred then
			table.insert(cols, x)
		end
	end
	local head, sep = "| Customer | Job |", "|---|---|"
	for _, x in cols do
		head ..= ` {x.p.key} |`
		sep ..= "---|"
	end
	out(head)
	out(sep)
	for _, row in acRows do
		local line = `| {name(row.npcId)} | {row.jobId} |`
		for _, x in cols do
			local st = x.halves[2]
			local c = st.skillPairs[`{row.npcId}|{row.jobId}`] or 0
			line ..= ` {string.format("%.2f", c / SSESSIONS)} ({pct(c, st.skill)}) |`
		end
		out(line)
	end
	out()
	out("Automotive Care calls from below the six-level window (not in the list above), per sitting in the second half:")
	out()
	for _, x in cols do
		local st, n = x.halves[2], 0
		for k, c in st.skillPairs do
			local listed = false
			for _, row in acRows do
				listed = listed or k == `{row.npcId}|{row.jobId}`
			end
			if not listed then
				n += c
			end
		end
		out(`- **{x.p.key}:** {string.format("%.2f", n / SSESSIONS)}.`)
	end
	out()

	local text = table.concat(lines, "\n")
	print(text)
	if OUT then
		fs.writeFile(OUT, text .. "\n")
	end
	return
end

--------------------------------------------------------------------------------------------------
-- (Julie's Level 11 and 12 live playtest, 2026-12-20, section 9) --audit: representative Level 11
-- and 12 saves (just reached and settled; Preferred Work on a skill with no Westbridge work; her
-- way of answering), each as one long run (distribution, frequency, never offered, repeats) and as
-- 50-call sessions (what one sitting gives, like her report). "Target" is the call's work site:
-- CallService offers one site per customer and job (JobService.siteFor, the first free slot), so a
-- repeated assignment is a repeated target. Only this report runs.
if arg("--audit") ~= nil then
	local ACALLS = tonumber(arg("--calls") or "") or (if QUICK then 600 else 4000)
	local ASESSIONS = tonumber(arg("--sessions") or "") or (if QUICK then 60 else 300)
	local AP = {
		{ key = "A1", label = "Level 11, just reached (Westbridge's introductions start now), accepts every call", level = 11, westbridge = "new" },
		{ key = "A2", label = "Level 11, just reached, answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined)", level = 11, westbridge = "new", policy = "julie" },
		{ key = "A3", label = "Level 11, just reached, Preferred Work Animal Care (a skill with no Westbridge work)", level = 11, westbridge = "new", preferred = "AnimalCare" },
		{ key = "A4", label = "Level 11, settled (every Level 11 customer met), accepts every call", level = 11 },
		{ key = "A5", label = "Level 11, settled, Preferred Work Animal Care", level = 11, preferred = "AnimalCare" },
		{ key = "A6", label = "Level 12, just reached (Level 11's customers met, Level 12's introductions start now), accepts every call", level = 12, metUpTo = 11 },
		{ key = "A7", label = "Level 12, settled (everyone met), accepts every call", level = 12 },
		{ key = "A8", label = "Level 12, settled, answered as Julie did", level = 12, policy = "julie" },
		{ key = "A9", label = "Level 12, settled, Preferred Work Automotive Care", level = 12, preferred = "AutomotiveCare" },
	}
	for _, p in AP do
		p.westbridge, p.cargo, p.policy = p.westbridge or "settled", 4, p.policy or "accept"
	end
	local function pct(a: number, b: number): string
		return if b > 0 then string.format("%.1f%%", 100 * a / b) else "–"
	end
	local function offerLevelOf(npcId: string, jobId: string): number
		local npc, job = NPCs[npcId], Jobs[jobId]
		return Calls.offerLevel(job.unlockLevel, npc.levelRequired, Districts.districtOf(npc.district) == Districts.HOME and job.starter == true)
	end
	local function gives(jobId: string, skill: string): boolean
		local job = Jobs[jobId]
		local v = job and job.skills and job.skills[skill]
		return type(v) == "number" and v > 0
	end
	-- the most of one key in any `width` calls in a row
	local function mostInWindow(log, width: number, keyOf: (any) -> string?, only: string?): number
		local best = 0
		for i = 1, #log do
			local counts = {}
			for j = i, math.min(#log, i + width - 1) do
				local k = keyOf(log[j])
				if k and (only == nil or k == only) then
					counts[k] = (counts[k] or 0) + 1
					best = math.max(best, counts[k])
				end
			end
		end
		return best
	end
	local function jobKey(c)
		return c.jobId
	end
	local function customerKey(c)
		return c.npcId
	end
	local function percentile(list: { number }, q: number): number
		local s = table.clone(list)
		table.sort(s)
		return s[math.clamp(math.floor(q * #s + 0.5), 1, #s)]
	end

	local res = {}
	for i, p in AP do
		local o = table.clone(p)
		o.seed, o.calls = 7000 + i, ACALLS
		local r = run(o)
		local e = table.clone(p)
		e.seed, e.calls, e.westbridge, e.metUpTo, e.policy = 1, 1, "settled", nil, "accept"
		local rows = eligibility(run(e).world)
		local x = { p = p, log = r.log, minutes = r.minutes, rows = rows }
		-- the long run
		local pairCount, jobCount, custCount, wbJobCount = {}, {}, {}, {}
		local wb, below, sameJob, sameCust, jobGap1, jobIn5, custGap1, siteIn5, delgado, delgadoGap1 = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		for n, c in r.log do
			local k = `{c.npcId}|{c.jobId}`
			pairCount[k] = (pairCount[k] or 0) + 1
			jobCount[c.jobId] = (jobCount[c.jobId] or 0) + 1
			custCount[c.npcId] = (custCount[c.npcId] or 0) + 1
			if c.wb then
				wb += 1
				wbJobCount[c.jobId] = (wbJobCount[c.jobId] or 0) + 1
			end
			if Calls.belowWindow(offerLevelOf(c.npcId, c.jobId), p.level) then
				below += 1
			end
			if c.npcId == "Delgado" then
				delgado += 1
			end
			local p1, p2 = r.log[n - 1], r.log[n - 2]
			if p1 and p1.jobId == c.jobId then
				sameJob += 1
			end
			if p1 and p1.npcId == c.npcId then
				sameCust += 1
			end
			if p2 and p2.jobId == c.jobId then
				jobGap1 += 1
			end
			if p2 and p2.npcId == c.npcId then
				custGap1 += 1
				if c.npcId == "Delgado" then
					delgadoGap1 += 1
				end
			end
			local seenJob, seenSite = false, false
			for b = math.max(1, n - 5), n - 1 do
				seenJob = seenJob or r.log[b].jobId == c.jobId
				seenSite = seenSite or (c.siteId ~= nil and r.log[b].siteId == c.siteId)
			end
			if seenJob then
				jobIn5 += 1
			end
			if seenSite then
				siteIn5 += 1
			end
		end
		local eligible, never, wbEligibleJobs, wbFocusJobs = {}, {}, {}, 0
		for _, row in rows do
			if not row.why then
				table.insert(eligible, row)
				if (pairCount[`{row.npcId}|{row.jobId}`] or 0) == 0 then
					table.insert(never, `{name(row.npcId)}: {row.jobId}`)
				end
				if isWB(row.npcId) and not wbEligibleJobs[row.jobId] then
					wbEligibleJobs[row.jobId] = true
					if p.preferred and gives(row.jobId, p.preferred) then
						wbFocusJobs += 1
					end
				end
			end
		end
		local jobsOffered, jobsEligible, pairsOffered = 0, 0, 0
		local jobSeen = {}
		for _, row in eligible do
			if not jobSeen[row.jobId] then
				jobSeen[row.jobId] = true
				jobsEligible += 1
				if (jobCount[row.jobId] or 0) > 0 then
					jobsOffered += 1
				end
			end
			if (pairCount[`{row.npcId}|{row.jobId}`] or 0) > 0 then
				pairsOffered += 1
			end
		end
		local wbList = {}
		for jobId in wbEligibleJobs do
			table.insert(wbList, { k = jobId, c = wbJobCount[jobId] or 0 })
		end
		table.sort(wbList, function(a, b)
			return if a.c ~= b.c then a.c > b.c else a.k < b.k
		end)
		local custList = {}
		for id, c in custCount do
			table.insert(custList, { k = id, c = c })
		end
		table.sort(custList, function(a, b)
			return if a.c ~= b.c then a.c > b.c else a.k < b.k
		end)
		x.long = {
			n = #r.log, wb = wb, below = below, sameJob = sameJob, sameCust = sameCust, jobGap1 = jobGap1,
			custGap1 = custGap1, jobIn5 = jobIn5, siteIn5 = siteIn5, delgado = delgado, delgadoGap1 = delgadoGap1,
			jobsOffered = jobsOffered, jobsEligible = jobsEligible, pairsOffered = pairsOffered,
			pairsEligible = #eligible, never = never, wbList = wbList, custList = custList, wbFocusJobs = wbFocusJobs,
			callsAnHour = #r.log / math.max(r.minutes / 60, 1e-9),
		}
		-- 50-call sessions
		local wbCounts, wbJobsSeen, cust3in5, job3in5, delg3in5, jobAgainGap1, delgAny = {}, 0, 0, 0, 0, 0, 0
		local fewJobs, noBennett = 0, 0 -- her section 2: four different Westbridge jobs, none from Mrs. Bennett
		for s = 1, ASESSIONS do
			local so = table.clone(p)
			so.seed, so.calls = 50000 + i * 1000 + s, 50
			local log = run(so).log
			local w, seen = 0, {}
			local distinct = 0
			local gap1 = false
			local bennett = false
			for n, c in log do
				bennett = bennett or c.npcId == "Bennett"
				if c.wb then
					w += 1
					if not seen[c.jobId] then
						seen[c.jobId] = true
						distinct += 1
					end
				end
				if log[n - 2] and log[n - 2].jobId == c.jobId then
					gap1 = true
				end
				if c.npcId == "Delgado" then
					delgAny += 1
				end
			end
			table.insert(wbCounts, w)
			wbJobsSeen += distinct
			if distinct <= 4 then
				fewJobs += 1
			end
			if not bennett then
				noBennett += 1
			end
			if mostInWindow(log, 5, customerKey) >= 3 then
				cust3in5 += 1
			end
			if mostInWindow(log, 5, jobKey) >= 3 then
				job3in5 += 1
			end
			if mostInWindow(log, 5, customerKey, "Delgado") >= 3 then
				delg3in5 += 1
			end
			if gap1 then
				jobAgainGap1 += 1
			end
		end
		local sum = 0
		for _, w in wbCounts do
			sum += w
		end
		x.sessions = {
			n = ASESSIONS, wbMean = sum / ASESSIONS, wb10 = percentile(wbCounts, 0.1), wb90 = percentile(wbCounts, 0.9),
			wbMin = percentile(wbCounts, 0), wbJobsMean = wbJobsSeen / ASESSIONS, cust3in5 = cust3in5, job3in5 = job3in5,
			delg3in5 = delg3in5, jobAgainGap1 = jobAgainGap1, delgPerSession = delgAny / ASESSIONS,
			fewJobs = fewJobs, noBennett = noBennett,
		}
		res[i] = x
		print(`[audit] {p.key} done`)
	end

	local header = if REV then `rules at {REV}` else "today's rules (working tree)"
	local commit = process.exec("git", { "rev-parse", "--short", REV or "HEAD" })
	out(`# Call selection audit at Levels 11 and 12: {header}`)
	out()
	out(`Source: {if REV then REV else "working tree"} (HEAD {string.gsub(commit.stdout, "%s+$", "")}). Version 6 window on: {tostring(Calls.WINDOW)}. Each profile: one run of {ACALLS} calls, and {ASESSIONS} sessions of 50 calls. Julie's Level 11 and 12 live playtest (2026-12-20), section 9.`)
	out()
	out("**How:** QA's call simulator (tools/call-sim) runs the game's own CallService, Calls, MessageService and configs at this commit on a simulated clock, one player, fixed seeds. \"Eligible\" is what CallService.offersFor offers on the profile's settled save. A \"target\" is the work site the call sends the player to.")
	out()
	out("## 1. The profiles")
	out()
	for _, x in res do
		out(`- **{x.p.key}:** {x.p.label}.`)
	end
	out()
	out(`## 2. District distribution and variety ({ACALLS} calls a profile)`)
	out()
	out("| Profile | Westbridge | Maplewood | From below the six-level window | Jobs offered (of eligible) | Customer–job assignments offered (of eligible) | Westbridge jobs eligible (with the Preferred Work skill) | Calls an hour |")
	out("|---|---|---|---|---|---|---|---|")
	for _, x in res do
		local l = x.long
		out(`| {x.p.key} | {pct(l.wb, l.n)} | {pct(l.n - l.wb, l.n)} | {pct(l.below, l.n)} | {l.jobsOffered} of {l.jobsEligible} | {l.pairsOffered} of {l.pairsEligible} | {#l.wbList}{if x.p.preferred then ` ({l.wbFocusJobs})` else ""} | {string.format("%.0f", l.callsAnHour)} |`)
	end
	out()
	out("## 3. Assignment and customer frequency")
	out()
	out("| Profile | Most-offered Westbridge job (share of Westbridge calls) | Least-offered Westbridge job | Busiest customer (share of all calls) | Second | Mr. Delgado (share of all calls) |")
	out("|---|---|---|---|---|---|")
	for _, x in res do
		local l = x.long
		local top, low = l.wbList[1], l.wbList[#l.wbList]
		local c1, c2 = l.custList[1], l.custList[2]
		out(`| {x.p.key} | {top and `{top.k} {pct(top.c, l.wb)}` or "–"} | {low and `{low.k} {pct(low.c, l.wb)}` or "–"} | {c1 and `{name(c1.k)} {pct(c1.c, l.n)}` or "–"} | {c2 and `{name(c2.k)} {pct(c2.c, l.n)}` or "–"} | {pct(l.delgado, l.n)} |`)
	end
	out()
	out("## 4. Repeats and targets")
	out()
	out("| Profile | Same job as the call before | Same customer as the call before | Same job with one call between | Same customer with one call between | Job seen in the 5 calls before | Same target (work site) in the 5 calls before | Mr. Delgado with one call between (share of his calls) |")
	out("|---|---|---|---|---|---|---|---|")
	for _, x in res do
		local l = x.long
		out(`| {x.p.key} | {pct(l.sameJob, l.n)} | {pct(l.sameCust, l.n)} | {pct(l.jobGap1, l.n)} | {pct(l.custGap1, l.n)} | {pct(l.jobIn5, l.n)} | {pct(l.siteIn5, l.n)} | {pct(l.delgadoGap1, l.delgado)} |`)
	end
	out()
	out("## 5. Jobs that never appear despite being eligible")
	out()
	for _, x in res do
		local l = x.long
		out(`- **{x.p.key}:** {if #l.never == 0 then "none" else table.concat(l.never, ", ")}.`)
	end
	out()
	out(`## 6. One sitting: {ASESSIONS} sessions of 50 calls`)
	out()
	out("| Profile | Westbridge calls of 50 (mean; 10th–90th percentile; lowest) | Different Westbridge jobs (mean) | At most 4 different Westbridge jobs | No call from Mrs. Bennett | A customer 3 times in 5 calls in a row | A job 3 times in 5 calls in a row | Mr. Delgado 3 times in 5 calls in a row | A job again with one call between | Mr. Delgado's calls a session (mean) |")
	out("|---|---|---|---|---|---|---|---|---|---|")
	for _, x in res do
		local s = x.sessions
		out(`| {x.p.key} | {string.format("%.1f", s.wbMean)} ({s.wb10}–{s.wb90}; {s.wbMin}) | {string.format("%.1f", s.wbJobsMean)} | {pct(s.fewJobs, s.n)} | {pct(s.noBennett, s.n)} | {pct(s.cust3in5, s.n)} | {pct(s.job3in5, s.n)} | {pct(s.delg3in5, s.n)} | {pct(s.jobAgainGap1, s.n)} | {string.format("%.1f", s.delgPerSession)} |`)
	end
	out()

	local text = table.concat(lines, "\n")
	print(text)
	if OUT then
		fs.writeFile(OUT, text .. "\n")
	end
	return
end

--------------------------------------------------------------------------------------------------
-- (Julie's directive, 2026-12-20, section 7) --variety: the call distribution at Levels 11 and 12,
-- with and without Preferred Work and courses, by district, customer, job, mechanic and unlock
-- level, and every eligible job that's never offered. Only this report runs (not sections 1-7).
if arg("--variety") ~= nil then
	local VCALLS = tonumber(arg("--calls") or "") or (if QUICK then 500 else 4000)
	local SKILLS = { "Landscaping", "PropertyMaintenance", "Cleaning", "AutomotiveCare", "AnimalCare", "Logistics" }
	local vp = {}
	for _, level in { 11, 12 } do
		local function add(p)
			p.level, p.westbridge, p.cargo, p.policy = level, p.westbridge or "settled", p.cargo or 4, p.policy or "accept"
			table.insert(vp, p)
		end
		add({ key = `L{level}`, label = `Level {level}: settled (every customer it reaches met), bike with basket and panniers, accepts every call`, base = true })
		add({ key = `L{level} no bike`, label = `Level {level}: settled, no bike (no cargo)`, cargo = 0 })
		if level == 11 then
			add({ key = "L11 Julie's way", label = "Level 11: just reached it (Westbridge's introductions start now), answered as Julie did (Westbridge taken, 9 in 10 Maplewood calls declined)", westbridge = "new", policy = "julie" })
		end
		for _, s in SKILLS do
			add({ key = `L{level} PW {s}`, label = `Level {level}: settled, Preferred Work {s}`, preferred = s, focus = s })
		end
		for _, s in SKILLS do
			if courseFor(s) then
				add({ key = `L{level} course {s}`, label = `Level {level}: settled, on the {s} course`, course = s, focus = s })
			end
		end
	end

	local function mechanicOf(jobId: string): string
		local job = Jobs[jobId]
		return (job and job.like) or jobId
	end
	local function offerLevelOf(npcId: string, jobId: string): number
		local npc, job = NPCs[npcId], Jobs[jobId]
		return Calls.offerLevel(job.unlockLevel, npc.levelRequired, Districts.districtOf(npc.district) == Districts.HOME and job.starter == true)
	end
	local function gives(jobId: string, skill: string): boolean
		local job = Jobs[jobId]
		local v = job and job.skills and job.skills[skill]
		return type(v) == "number" and v > 0
	end
	local function pct(a: number, b: number): string
		return if b > 0 then string.format("%.1f%%", 100 * a / b) else "–"
	end

	local res = {}
	for i, p in vp do
		local o = table.clone(p)
		o.seed, o.calls = 9000 + i, VCALLS
		local r = run(o)
		local e = table.clone(p)
		e.seed, e.calls, e.westbridge, e.policy = 1, 1, "settled", "accept"
		local rows = eligibility(run(e).world)
		local pairCount, jobCount, custCount, mechCount, lvlCount = {}, {}, {}, {}, {}
		local below, belowPairs = 0, {}
		for _, c in r.log do
			if Calls.belowWindow(offerLevelOf(c.npcId, c.jobId), p.level) then
				below += 1
				local k = `{name(c.npcId)}: {c.jobId} (Level {offerLevelOf(c.npcId, c.jobId)}, ${Jobs[c.jobId].pay})`
				belowPairs[k] = (belowPairs[k] or 0) + 1
			end
			pairCount[`{c.npcId}|{c.jobId}`] = (pairCount[`{c.npcId}|{c.jobId}`] or 0) + 1
			jobCount[c.jobId] = (jobCount[c.jobId] or 0) + 1
			custCount[c.npcId] = (custCount[c.npcId] or 0) + 1
			local m = mechanicOf(c.jobId)
			mechCount[m] = (mechCount[m] or 0) + 1
			local lv = offerLevelOf(c.npcId, c.jobId)
			lvlCount[lv] = (lvlCount[lv] or 0) + 1
		end
		local eligible, never, whyCount = {}, {}, {}
		for _, row in rows do
			local why = row.why or "can ring"
			whyCount[why] = (whyCount[why] or 0) + 1
			if not row.why then
				table.insert(eligible, row)
				if (pairCount[`{row.npcId}|{row.jobId}`] or 0) == 0 then
					table.insert(never, `{name(row.npcId)}: {row.jobId}`)
				end
			end
		end
		local focusShare, focusBase = nil, nil
		if p.focus then
			local n = 0
			for _, c in r.log do
				if gives(c.jobId, p.focus) then
					n += 1
				end
			end
			focusShare = n / #r.log
		end
		res[i] = { below = below, belowPairs = belowPairs, p = p, r = r, s = stats(r.log), rows = rows, eligible = eligible, never = never, whyCount = whyCount, pairCount = pairCount, jobCount = jobCount, custCount = custCount, mechCount = mechCount, lvlCount = lvlCount, focusShare = focusShare, focusBase = focusBase }
	end
	local byKey = {}
	for _, x in res do
		byKey[x.p.key] = x
	end
	-- each focus profile's skill share without the focus, from the same level's base profile
	for _, x in res do
		if x.p.focus then
			local base, n = byKey[`L{x.p.level}`], 0
			for _, c in base.r.log do
				if gives(c.jobId, x.p.focus) then
					n += 1
				end
			end
			x.focusBase = n / #base.r.log
		end
	end

	local header = if REV then `rules at {REV}` else "today's rules (working tree)"
	out(`# Call variety at Levels 11 and 12: {header}`)
	out()
	local commit = process.exec("git", { "rev-parse", "--short", REV or "HEAD" })
	out(`Source: {if REV then REV else "working tree"} (HEAD {string.gsub(commit.stdout, "%s+$", "")}). Version 6 window on: {tostring(Calls.WINDOW)}. {VCALLS} calls a profile, {#vp} profiles: {#vp * VCALLS} calls in all. Julie's directive, 2026-12-20, section 7.`)
	out()
	out("**How:** QA's call simulator (tools/call-sim) runs the game's own CallService, Calls, MessageService and configs at this commit on a simulated clock, one player, with fixed seeds. \"Eligible\" is what CallService.offersFor offers on that profile's settled save (QA's reasons agree with it); \"never offered\" is an eligible customer and job that didn't ring once in the profile's calls. The six-level window and Julie's R11p rule are as built.")
	out()

	-- 1. Each profile
	out("## 1. Each profile")
	out()
	out("| Profile | Westbridge | Maplewood | Jobs offered (of eligible) | Customer–job pairs offered (of eligible) | Eligible, never offered | Same job as the call before | Same customer as the call before | Job seen in the 5 calls before | Busiest customer (share of all calls) | Focus skill's share (without the focus) | From below the window (the fallback) |")
	out("|---|---|---|---|---|---|---|---|---|---|---|---|")
	for _, x in res do
		local s, n = x.s, #x.r.log
		local eligJobs, offeredJobs = {}, {}
		for _, row in x.eligible do
			eligJobs[row.jobId] = true
			if (x.jobCount[row.jobId] or 0) > 0 then
				offeredJobs[row.jobId] = true
			end
		end
		local function count(t)
			local k = 0
			for _ in t do
				k += 1
			end
			return k
		end
		local busiest, bc = "", 0
		for id, c in x.custCount do
			if c > bc or (c == bc and id < busiest) then
				busiest, bc = id, c
			end
		end
		local focus = if x.focusShare then string.format("%s %.0f%% (%.0f%%)", x.p.focus, 100 * x.focusShare, 100 * x.focusBase) else "–"
		out(`| {x.p.key} | {pct(s.wb, n)} | {pct(n - s.wb, n)} | {count(offeredJobs)} of {count(eligJobs)} | {#x.eligible - #x.never} of {#x.eligible} | {if #x.never == 0 then "none" else table.concat(x.never, ", ")} | {pct(s.sameJobAsLast, n)} | {pct(s.sameCustomerAsLast, n)} | {pct(s.jobInLast5, n)} | {name(busiest)} {pct(bc, n)} | {focus} | {if x.below == 0 then "none" else pct(x.below, n)} |`)
	end
	out()
	for _, x in res do
		out(`- **{x.p.key}:** {x.p.label}.`)
	end
	out()

	-- the base profiles, for the tables below
	local cols = {}
	for _, k in { "L11", "L11 Julie's way", "L11 no bike", "L12", "L12 no bike" } do
		if byKey[k] then
			table.insert(cols, byKey[k])
		end
	end
	local colHead = {}
	for _, x in cols do
		table.insert(colHead, x.p.key)
	end
	local function sep(nFixed)
		return "|" .. string.rep("---|", nFixed + #cols)
	end

	-- 2. By district and mechanic
	out("## 2. By district and mechanic (share of all calls)")
	out()
	local mechs, mechDistrict = {}, {}
	for _, x in res do
		for _, row in x.eligible do
			local m = mechanicOf(row.jobId)
			if not mechs[m] then
				mechs[m] = {}
			end
			mechs[m][if row.wb then "Westbridge" else "Maplewood"] = true
		end
	end
	local mechList = sortedKeys(mechs)
	table.sort(mechList, function(a, b)
		local da = if mechs[a].Westbridge and not mechs[a].Maplewood then 2 elseif mechs[a].Westbridge then 1 else 0
		local db = if mechs[b].Westbridge and not mechs[b].Maplewood then 2 elseif mechs[b].Westbridge then 1 else 0
		return if da ~= db then da < db else a < b
	end)
	out(`| Mechanic | Where | {table.concat(colHead, " | ")} |`)
	out(sep(2))
	for _, m in mechList do
		local where = if mechs[m].Westbridge and mechs[m].Maplewood then "both" elseif mechs[m].Westbridge then "Westbridge" else "Maplewood"
		local cells = {}
		for _, x in cols do
			table.insert(cells, pct(x.mechCount[m] or 0, #x.r.log))
		end
		out(`| {m} | {where} | {table.concat(cells, " | ")} |`)
	end
	local wbCells, mwCells = {}, {}
	for _, x in cols do
		table.insert(wbCells, pct(x.s.wb, #x.r.log))
		table.insert(mwCells, pct(#x.r.log - x.s.wb, #x.r.log))
	end
	out(`| **Westbridge, all** | | {table.concat(wbCells, " | ")} |`)
	out(`| **Maplewood, all** | | {table.concat(mwCells, " | ")} |`)
	out()
	out("A mechanic is the job's `like` in Config/Jobs (the work it reuses), or the job itself.")
	out()

	-- 3. By unlock level
	out("## 3. By unlock level (the level each customer's job is offered from; share of all calls)")
	out()
	local lvls = {}
	for _, x in res do
		for lv in x.lvlCount do
			lvls[lv] = true
		end
		for _, row in x.eligible do
			lvls[offerLevelOf(row.npcId, row.jobId)] = true
		end
	end
	local lvList = {}
	for lv in lvls do
		table.insert(lvList, lv)
	end
	table.sort(lvList)
	out(`| Offered from level | {table.concat(colHead, " | ")} |`)
	out(sep(1))
	for _, lv in lvList do
		local cells = {}
		for _, x in cols do
			local nElig = 0
			for _, row in x.eligible do
				if offerLevelOf(row.npcId, row.jobId) == lv then
					nElig += 1
				end
			end
			table.insert(cells, if nElig == 0 then "–" else `{pct(x.lvlCount[lv] or 0, #x.r.log)} ({nElig})`)
		end
		out(`| {lv} | {table.concat(cells, " | ")} |`)
	end
	out()
	out("In brackets: the customer–job pairs eligible from that level. The six-level window keeps the earlier levels' work.")
	out()

	-- 4. By customer
	out("## 4. By customer (share of their district's calls, and against their district's average customer)")
	out()
	local custs = {}
	for _, x in cols do
		for _, row in x.eligible do
			custs[row.npcId] = true
		end
	end
	local custList = sortedKeys(custs)
	table.sort(custList, function(a, b)
		if isWB(a) ~= isWB(b) then
			return not isWB(a)
		end
		return name(a) < name(b)
	end)
	out(`| Customer | District | {table.concat(colHead, " | ")} |`)
	out(sep(2))
	for _, id in custList do
		local cells = {}
		for _, x in cols do
			local inD, nD = 0, 0
			local present = {}
			for _, row in x.eligible do
				if isWB(row.npcId) == isWB(id) then
					present[row.npcId] = true
				end
			end
			for cid in present do
				nD += 1
			end
			for cid, c in x.custCount do
				if isWB(cid) == isWB(id) then
					inD += c
				end
			end
			local mine = x.custCount[id] or 0
			if not present[id] then
				table.insert(cells, "–")
			else
				local share = if inD > 0 then mine / inD else 0
				table.insert(cells, string.format("%.1f%%, %.2f×", 100 * share, share * nD))
			end
		end
		out(`| {name(id)} | {if isWB(id) then "Westbridge" else "Maplewood"} | {table.concat(cells, " | ")} |`)
	end
	out()
	out("\"–\": not eligible on that profile (level, window or cargo).")
	out()

	-- 5. By job
	out("## 5. By customer and job (calls per 1,000)")
	out()
	local pairsAll = {}
	for _, x in res do
		for _, row in x.eligible do
			pairsAll[`{row.npcId}|{row.jobId}`] = row
		end
	end
	local pairList = sortedKeys(pairsAll)
	table.sort(pairList, function(a, b)
		local ra, rb = pairsAll[a], pairsAll[b]
		if ra.wb ~= rb.wb then
			return not ra.wb
		end
		if name(ra.npcId) ~= name(rb.npcId) then
			return name(ra.npcId) < name(rb.npcId)
		end
		return ra.jobId < rb.jobId
	end)
	out(`| Customer | Job | Mechanic | Offered from level | {table.concat(colHead, " | ")} | Fewest in a focus profile (which) |`)
	out(sep(5))
	for _, key in pairList do
		local row = pairsAll[key]
		local cells = {}
		for _, x in cols do
			local elig = false
			for _, r2 in x.eligible do
				if r2.npcId == row.npcId and r2.jobId == row.jobId then
					elig = true
					break
				end
			end
			table.insert(cells, if elig then string.format("%.1f", 1000 * (x.pairCount[key] or 0) / #x.r.log) else "–")
		end
		local fewest, fewestK = math.huge, ""
		for _, x in res do
			if x.p.focus then
				local elig = false
				for _, r2 in x.eligible do
					if r2.npcId == row.npcId and r2.jobId == row.jobId then
						elig = true
						break
					end
				end
				if elig then
					local v = 1000 * (x.pairCount[key] or 0) / #x.r.log
					if v < fewest then
						fewest, fewestK = v, x.p.key
					end
				end
			end
		end
		out(`| {name(row.npcId)} | {row.jobId} | {mechanicOf(row.jobId)} | {offerLevelOf(row.npcId, row.jobId)} | {table.concat(cells, " | ")} | {if fewest < math.huge then string.format("%.1f (%s)", fewest, fewestK) else "–"} |`)
	end
	out()

	-- 6. Not eligible, and why
	out("## 6. The customer jobs that can't ring, and why (each base profile's settled save)")
	out()
	local whys = {}
	for _, x in cols do
		for w in x.whyCount do
			whys[w] = true
		end
	end
	out(`| Reason | {table.concat(colHead, " | ")} |`)
	out(sep(1))
	for _, w in sortedKeys(whys) do
		local cells = {}
		for _, x in cols do
			table.insert(cells, tostring(x.whyCount[w] or 0))
		end
		out(`| {w} | {table.concat(cells, " | ")} |`)
	end
	out()
	local fb = {}
	for _, x in res do
		if x.s.fallback > 0 then
			table.insert(fb, `{x.p.key} {x.s.fallback}`)
		end
	end
	local pendingRung, allCalls = 0, 0
	for _, x in res do
		for _, c in x.r.log do
			allCalls += 1
			if Jobs[c.jobId] and Jobs[c.jobId].pending then
				pendingRung += 1
			end
		end
	end
	out(`**Pending jobs rung** (Config/Jobs \`pending\`: their pay and XP wait for Julie): {pendingRung} of {allCalls} calls.`)
	out()
	out(`**Calls shown with the fallback** (Calls.widen: work from below the window comes back when the window has fewer than {Calls.FALLBACK_MIN_JOBS} different jobs free, or none of the focus skill's work): {if #fb == 0 then "none in any profile" else table.concat(fb, ", ")}.`)
	out()
	for _, x in res do
		if x.below > 0 then
			local list = {}
			for k, c in x.belowPairs do
				table.insert(list, { k = k, c = c })
			end
			table.sort(list, function(a, b)
				return if a.c ~= b.c then a.c > b.c else a.k < b.k
			end)
			local parts = {}
			for _, e in list do
				table.insert(parts, `{e.k} {pct(e.c, #x.r.log)}`)
			end
			out(`- **{x.p.key}, from below the window:** {table.concat(parts, "; ")}.`)
		end
	end
	out()

	local text = table.concat(lines, "\n")
	print(text)
	if OUT then
		fs.writeFile(OUT, text .. "\n")
	end
	return
end

-- what the requirements (section 5) read from the sections before
local CHECK = {}
local header = if REV then `rules at {REV}` else "today's rules (working tree)"
out(`# Call-selection simulation: {header}`)
out()
local commit = process.exec("git", { "rev-parse", "--short", REV or "HEAD" })
out(`Source: {if REV then REV else "working tree"} (HEAD {string.gsub(commit.stdout, "%s+$", "")}). Level {LEVEL}. Version 6 window on: {tostring(Calls.WINDOW)}. {CALLS} calls a profile; {SESSIONS} sessions of 50 calls.`)
if SETTLED then
	out()
	out(`**A preview with --settled:** Config/Calls loaded with LEVEL_12_SETTLED on, and {#UNPENDED} pending jobs switched on for this run only ({table.concat(UNPENDED, ", ")}). The files are unchanged.`)
end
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
	out(`## 1. What can ring at Level {LEVEL} (a settled save, everyone free)`)
	out()
	CHECK.agree = agree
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
	PROBE.on, PROBE.key = p.course == nil and p.preferred == nil, p.key -- R11: Julie's balance without a course or Preferred Work
	PROBE.every = if QUICK then 50 else 20
	local r = run(o)
	PROBE.on = false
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
	CHECK.locationSame = same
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
		if Jobs[j].unlockLevel <= LEVEL and not Jobs[j].pending and not isRetired(j, LEVEL) and not outgrownAt(j, LEVEL) then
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
out(if LEVEL > 11 then `An existing player who has just reached Level {LEVEL}: every Maplewood customer and every Level {LEVEL - 1} Westbridge customer known, their jobs done, Level {LEVEL}'s introductions starting now; the bike with basket and panniers. (Below, "Julie's session" is her Level 11 report.)` else "An existing player who has just reached Level 11: every Maplewood customer known, Westbridge's welcome and introductions starting now (the real MessageRules.westbridgeDue, every 60 s), the bike with basket and panniers (her routes were on: screenshot 01).")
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
	-- the job types the session lets ring, and each type's customers; a type with more than one
	-- built job (the dealer details) is shared, and a customer whose built jobs are all of shared
	-- types has no job of their own
	local types, nTypes, jobsOfType = {}, 0, {}
	for _, j in wbJobIds do
		if not (o.noSite and o.noSite[`{jobOwner[j]}|{j}`]) then
			local t = typeOf(j)
			if not types[t] then
				types[t] = {}
				nTypes += 1
			end
			types[t][jobOwner[j]] = true
			jobsOfType[t] = (jobsOfType[t] or 0) + 1
		end
	end
	local ownJob, sharedOnly = {}, {}
	for t, owners in types do
		for npcId in owners do
			if jobsOfType[t] == 1 then
				ownJob[npcId] = true
			end
		end
	end
	for t, owners in types do
		for npcId in owners do
			if jobsOfType[t] > 1 and not ownJob[npcId] then
				sharedOnly[npcId] = true
			end
		end
	end
	local typeRang, custRang, maxSameType = {}, {}, {}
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
	local k = { three = 0, allRang = 0, balanced = 0, noBennett = 0, noDelgado = 0, neither = 0, hers = 0, metN = 0, everyone = 0, ownAll = 0, atMost3 = 0, in10 = 0 }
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
		if s.maxIn10 <= 3 then
			k.in10 += 1
		end
		if s.wbMaxSame >= 3 then
			k.three += 1
		end
		if s.nWBCustomers >= nCanCall then
			k.everyone += 1
		end
		local typesRang, ownCalled, ownN = 0, 0, 0
		for t in types do
			if s.wbTypes[t] then
				typesRang += 1
				typeRang[t] = (typeRang[t] or 0) + 1
			end
		end
		for npcId in s.wbCustomers do
			custRang[npcId] = (custRang[npcId] or 0) + 1
		end
		for npcId in ownJob do
			ownN += 1
			if s.wbCustomers[npcId] then
				ownCalled += 1
			end
		end
		if ownCalled >= ownN then
			k.ownAll += 1
		end
		table.insert(maxSameType, s.wbMaxSameType)
		if s.wbMaxSameType <= 3 then
			k.atMost3 += 1
		end
		if typesRang >= nTypes then
			k.allRang += 1
		end
		if s.wb == 0 or s.wbMaxSameType <= 2 * s.wb / nTypes then
			k.balanced += 1
		end
		for _, e in r.log do
			if e.wb then
				table.insert(c.firstWB, e.t / 60)
				break
			end
		end
		-- (QA, 2026-12-24) a level with no new Westbridge customers (Level 13) has nobody to meet
		local toMeet = #westbridgeAt(LEVEL) - (if LEVEL > 11 then #westbridgeAt(LEVEL - 1) else 0)
		if toMeet > 0 and #r.world.intros >= toMeet then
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
	table.sort(maxSameType)
	local typeShares = {}
	for t in types do
		table.insert(typeShares, { id = t, share = (typeRang[t] or 0) / n, jobs = jobsOfType[t] })
	end
	table.sort(typeShares, function(a, b)
		return if a.share == b.share then a.id < b.id else a.share < b.share
	end)
	local sharedShares = {}
	for npcId in sharedOnly do
		table.insert(sharedShares, { id = npcId, share = (custRang[npcId] or 0) / n })
	end
	table.sort(sharedShares, function(a, b)
		return if a.share == b.share then a.id < b.id else a.share < b.share
	end)
	-- (QA, 2026-12-24) each customer with a job of their own on their own, beside R12's
	-- "every one of them called" (ownAll), so a miss names who
	local ownShares = {}
	for npcId in ownJob do
		table.insert(ownShares, { id = npcId, share = (custRang[npcId] or 0) / n })
	end
	table.sort(ownShares, function(a, b)
		return if a.share == b.share then a.id < b.id else a.share < b.share
	end)
	return {
		ownShares = ownShares,
		nTypes = nTypes,
		typeShares = typeShares,
		sharedShares = sharedShares,
		ownAll = k.ownAll / n,
		atMost3 = k.atMost3 / n,
		maxSameTypeP50 = maxSameType[math.max(1, math.ceil(n * 0.5))],
		maxSameTypeP90 = maxSameType[math.max(1, math.ceil(n * 0.9))],
		maxSameTypeMax = maxSameType[n],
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
		in10 = k.in10 / n,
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
for _, p in SESSION_KINDS do
	p.label = atLevel(p.label)
end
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
out("**Variety, customers and timing:** (\"built\": the Level 11 Westbridge job types the session lets ring; a family, like the five dealer details, is one job type, as in the game's pick)")
out()
out("| Session | Every built Westbridge job type rang | The busiest Westbridge job type at most twice the average | Busiest customer's share (mean) | Mr. Collins and Mrs. Foster together (mean) | Most calls from one customer in any 10 in a row (mean) | First Westbridge call (minutes, mean) | Every Level 11 Westbridge customer met (minutes, mean; sessions where all were) |")
out("|---|---|---|---|---|---|---|---|")
for _, v in results do
	local r = v.r
	out(
		`| {v.label} | {p1(r.allRang)} | {p1(r.balanced)} | {p1(r.busiest)} | {p1(r.collinsFoster)} | {string.format("%.1f", r.maxIn10)} | {string.format("%.0f", r.firstWB)} | {if r.metShare == 0 then "– (already met)" else `{string.format("%.0f", r.metAll)} ({p1(r.metShare)})`} |`
	)
end
out()
-- (QA, 2026-12-22) each job type on its own, for R3's figure once Westbridge has more job types
-- than one session's calls can hold together
out(`**Each Westbridge job type in 50 calls:** the share of sessions it rang in ({results[1].r.nTypes} built job types in S1), the most calls of one job type in a session, and the customers whose jobs are all of a shared type (the dealer details), each on their own.`)
out()
out("| Session | Job types | Lowest job type (rang in) | Second lowest | Job types under 65% / 70% / 80% | Most calls of one job type (median; 90th percentile; most) | At most 3 calls of one job type | Every customer with a job of their own called | Shared-type customers (lowest–highest) |")
out("|---|---|---|---|---|---|---|---|---|")
for _, v in results do
	local r = v.r
	local ts = r.typeShares
	local u65, u70, u80 = 0, 0, 0
	for _, x in ts do
		u65 += if x.share < 0.65 then 1 else 0
		u70 += if x.share < 0.7 then 1 else 0
		u80 += if x.share < 0.8 then 1 else 0
	end
	local sh = r.sharedShares
	local shText = if #sh == 0 then "none" else `{#sh}: {sh[1].id} {p1(sh[1].share)} – {sh[#sh].id} {p1(sh[#sh].share)}`
	out(
		`| {v.label} | {r.nTypes} | {if ts[1] then `{ts[1].id} {p1(ts[1].share)}` else "–"} | {if ts[2] then `{ts[2].id} {p1(ts[2].share)}` else "–"} | {u65} / {u70} / {u80} | {r.maxSameTypeP50}; {r.maxSameTypeP90}; {r.maxSameTypeMax} | {p1(r.atMost3)} | {p1(r.ownAll)} | {shText} |`
	)
end
out()
out("**S1, job type by job type** (the share of 50-call sessions each rang in, lowest first; S4 and S5 beside it):")
out()
out("| Job type | Jobs | S1 | S4 | S5 |")
out("|---|---|---|---|---|")
do
	local byId4, byId5 = {}, {}
	for _, x in results[4].r.typeShares do
		byId4[x.id] = x.share
	end
	for _, x in results[5].r.typeShares do
		byId5[x.id] = x.share
	end
	for _, x in results[1].r.typeShares do
		out(`| {x.id} | {x.jobs} | {p1(x.share)} | {if byId4[x.id] then p1(byId4[x.id]) else "–"} | {if byId5[x.id] then p1(byId5[x.id]) else "–"} |`)
	end
end
out()

-- 4. The first Level 11 call: Mrs. Bennett's documents run (Julie's decision L2, Gameplay's 4B)
local FC_RUNS = math.max(50, math.floor(SESSIONS / 4))
local FC_CALLS = 30
out(`## 4. The first Level 11 call: Mrs. Bennett's documents run ({FC_RUNS} runs of {FC_CALLS} calls each)`)
out()
out("Julie approved (L2): the first Level 11 call is Mrs. Bennett's documents run (TownHallDocuments), for every Level 11 player who hasn't done it, her own save included. Her introduction comes first. If the run is declined or missed, it comes back once after two other calls; after a second decline it joins the rotation at twice the chance. A save that has done it is left alone.")
out()
CHECK.fcWarnings = {}
local DOCS = "TownHallDocuments"
local WELCOME_ID = (L.shared("src/shared/Config/MessageTexts.luau")).WESTBRIDGE_WELCOME.id
local FC_KINDS = {
	{ key = "FC-A", label = "Just reached Level 11, accepts every call", o = { level = 11, westbridge = "new", cargo = 4, policy = "accept" } },
	{ key = "FC-B", label = "Just reached Level 11, declines the documents run the first time", o = { level = 11, westbridge = "new", cargo = 4, policy = "declineDocs1" } },
	{ key = "FC-C", label = "Just reached Level 11, misses the documents run the first time", o = { level = 11, westbridge = "new", cargo = 4, policy = "missDocs1" } },
	{ key = "FC-D", label = "Just reached Level 11, declines the documents run twice", o = { level = 11, westbridge = "new", cargo = 4, policy = "declineDocs2" } },
	{ key = "FC-E", label = "A save like Julie's (everyone met but Mrs. Bennett, never introduced), from the moment she joins, accepts every call", o = { level = 11, westbridge = "hers", cargo = 4, policy = "accept", joinedAgo = 0 } },
	{ key = "FC-F", label = "A save like Julie's, from the moment she joins, answered her way", o = { level = 11, westbridge = "hers", cargo = 4, policy = "julie", joinedAgo = 0 } },
	{ key = "FC-G", label = "Settled save (the documents run done twice), accepts every call", o = { level = 11, westbridge = "settled", cargo = 4, policy = "accept" } },
	{ key = "FC-H", label = "A save like Julie's, from the moment she joins, declines the documents run the first time", o = { level = 11, westbridge = "hers", cargo = 4, policy = "declineDocs1", joinedAgo = 0 } },
	{ key = "FC-I", label = "A save like Julie's, from the moment she joins, misses the documents run the first time", o = { level = 11, westbridge = "hers", cargo = 4, policy = "missDocs1", joinedAgo = 0 } },
}
local fc = {}
for i, kind in FC_KINDS do
	local t = {
		runs = FC_RUNS,
		introduced = 0, -- Mrs. Bennett introduced (or already known) by the end of the run
		called = 0, -- she called at least once
		introFirst = 0, -- her introduction came before her first call
		firstIsDocs = 0, -- the first call after her introduction was the documents run
		firstOfRunIsDocs = 0, -- the run's first call was the documents run
		wait = {}, -- seconds from her introduction to the documents run, when it was the next call
		introAt = {}, -- minutes, when introduced during the run
		welcomeGap = {}, -- seconds from the welcome to her introduction, when both came in the run
		quietOk = 0, -- runs where no call rang before her introduction, unless 60 s had passed
		quietRuns = 0, -- runs where she was introduced during the run
		declined = 0, -- runs where the documents run was declined or missed the first time
		backThird = 0, -- ... and rang again as the third call after (two other calls between)
		backWithin3 = 0, -- ... and rang again within the next 3 calls
		declined2 = 0, -- runs where it was declined twice
		forcedAfter2 = 0, -- ... and rang again as the third call after the second decline
	}
	for run_ = 1, FC_RUNS do
		local o = table.clone(kind.o)
		o.seed = 90000 + i * 10000 + run_
		o.calls = FC_CALLS
		local r = run(o)
		for _, w in r.world.warnings do
			CHECK.fcWarnings[w] = true
		end
		local introAt
		for _, intro in r.world.intros do
			if intro.npcId == "Bennett" then
				introAt = intro.at
			end
		end
		local known = introAt ~= nil or o.westbridge == "settled"
		if known then
			t.introduced += 1
		end
		if introAt then
			table.insert(t.introAt, introAt / 60)
		end
		if introAt then
			t.quietRuns += 1
			local ok = true
			for _, e in r.log do
				if e.t < introAt and e.t < 60 then
					ok = false
				end
			end
			if ok then
				t.quietOk += 1
			end
			local welcomeAt = r.world.data.MessageState.Milestones[WELCOME_ID]
			if type(welcomeAt) == "number" and welcomeAt >= EPOCH then
				table.insert(t.welcomeGap, introAt - (welcomeAt - EPOCH))
			end
		end
		if r.log[1] and r.log[1].jobId == DOCS then
			t.firstOfRunIsDocs += 1
		end
		local firstFromHer
		for idx, e in r.log do
			if e.npcId == "Bennett" then
				firstFromHer = idx
				break
			end
		end
		if firstFromHer then
			t.called += 1
			if (introAt and introAt <= r.log[firstFromHer].t) or (introAt == nil and known) then
				t.introFirst += 1
			end
		end
		if introAt then
			for _, e in r.log do
				if e.t >= introAt then
					if e.jobId == DOCS then
						t.firstIsDocs += 1
						table.insert(t.wait, e.t - introAt)
					end
					break
				end
			end
		end
		-- declined or missed: when does it come back?
		local docsIdx = {}
		for idx, e in r.log do
			if e.jobId == DOCS then
				table.insert(docsIdx, idx)
			end
		end
		local first = docsIdx[1] and r.log[docsIdx[1]]
		if first and first.action ~= "Accept" then
			t.declined += 1
			local nextIdx = docsIdx[2]
			if nextIdx == docsIdx[1] + 3 then
				t.backThird += 1
			end
			if nextIdx and nextIdx <= docsIdx[1] + 3 then
				t.backWithin3 += 1
			end
			local second = docsIdx[2] and r.log[docsIdx[2]]
			if second and second.action ~= "Accept" then
				t.declined2 += 1
				if docsIdx[3] == docsIdx[2] + 3 then
					t.forcedAfter2 += 1
				end
			end
		end
	end
	fc[kind.key] = t
	t.label = kind.label
end
local function share(a, b)
	return if b > 0 then string.format("%.1f%%", 100 * a / b) else "–"
end
local function stat(list)
	if #list == 0 then
		return "–"
	end
	local sum, hi = 0, 0
	for _, v in list do
		sum += v
		hi = math.max(hi, v)
	end
	return string.format("%.0f (at most %.0f)", sum / #list, hi)
end
out("| # | Run | Mrs. Bennett known by the end | She called (in the run's calls) | Her introduction before her first call | The first call after her introduction is the documents run | Seconds from her introduction to it (mean, max) | The run's very first call is the documents run | Introduced at (minutes, mean) |")
out("|---|---|---|---|---|---|---|---|---|")
for _, kind in FC_KINDS do
	local t = fc[kind.key]
	local introMean = "–"
	if #t.introAt > 0 then
		local sum = 0
		for _, v in t.introAt do
			sum += v
		end
		introMean = string.format("%.1f", sum / #t.introAt)
	end
	out(
		`| {kind.key} | {t.label} | {share(t.introduced, t.runs)} | {share(t.called, t.runs)} | {share(t.introFirst, t.called)} | {share(t.firstIsDocs, #t.introAt)} | {stat(t.wait)} | {share(t.firstOfRunIsDocs, t.runs)} | {introMean} |`
	)
end
out()
out("**Declined or missed:** when the documents run comes back.")
out()
out("| # | Run | Runs where it was declined or missed the first time | It rang again as the third call after (two other calls between) | It rang again within 3 calls | Declined twice | After the second decline, it rang again as the third call after |")
out("|---|---|---|---|---|---|---|")
for _, key in { "FC-B", "FC-C", "FC-D", "FC-H", "FC-I" } do
	local t = fc[key]
	out(`| {key} | {t.label} | {t.declined} | {share(t.backThird, t.declined)} | {share(t.backWithin3, t.declined)} | {t.declined2} | {share(t.forcedAfter2, t.declined2)} |`)
end
out()
out("**Her introduction and the start of the session:** how long after the welcome her introduction comes, and whether calls wait for it. On a save like Julie's the run starts the moment she joins, so the 2-minute quiet start applies.")
out()
out("| # | Run | The welcome to her introduction (seconds, mean and most) | No call rang before her introduction, unless 60 seconds had passed |")
out("|---|---|---|---|")
for _, kind in FC_KINDS do
	local t = fc[kind.key]
	if t.quietRuns > 0 then
		out(`| {kind.key} | {t.label} | {stat(t.welcomeGap)} | {share(t.quietOk, t.quietRuns)} |`)
	end
end
out()
CHECK.fc = fc

local warnings = {}
for _, d in detail do
	for _, w in d.r.world.warnings do
		warnings[w] = true
	end
end
for w in CHECK.fcWarnings do
	warnings[w] = true
end
if next(warnings) then
	out("**Warnings from the game's code during the runs:**")
	for _, w in sortedKeys(warnings) do
		out("- " .. w)
	end
	out()
end

-- 5. The requirements (CALL_SELECTION_SIMULATION.md section 3), with Julie's approved figures
-- (docs/world/LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md, L1 and L2)
do
	-- Westbridge's share: 70% at Levels 11-12, approved (L1); 85% at Level 13 (Julie, 2026-12-24: "yes 85%",
	-- Calls.DISTRICT_SPLIT_13), so Maplewood's floor in R5 moves with it (100 less the target, less 5).
	-- (Level 15) and 90% from there on (Julie, 2026-12-27: "2. yes"), by the game's own rule
	local split13 = if type(Calls.splitFor) == "function" then Calls.splitFor(LEVEL) else Calls.DISTRICT_SPLIT_13
	local TARGET = if LEVEL >= 13 and split13 and Levels.LEVEL_13 then math.floor(split13.share * 100 + 0.5) else 70
	local BALANCE = 2 -- no customer above twice their district's average chance, approved (L1)
	local SAMPLING = 1.1 -- 1,000 calls measure a chance to within about 10%
	out("## 5. The requirements, checked")
	out()
	if WHOLE.calls > 0 then
		out(string.format("Whole properties (Level 15; Config/Properties): %d of %d calls, %.1f%%. They're not in the figures below.", WHOLE.calls, WHOLE.all, WHOLE.calls / WHOLE.all * 100))
		out()
	end
	out(`Julie's approved figures (L1, L2): Westbridge {TARGET}% of calls at Levels 11–12; no customer above twice their district's average; the documents run first. The balance (R11) is read in the pick itself: every {PROBE.every}th pick of every profile without a course or Preferred Work is swept exactly, so no sampling (with either on, Julie decided the customers who do that work may call more, 2026-12-20; R6 judges those profiles). On a commit without Calls.pickCall, R11 compares the share over each session, allowing 10% for sampling (up to {BALANCE * SAMPLING}× the district's average).`)
	out()
	local rows = {}
	-- `waits`: who decides whether it applies ("Julie"): not passing, it's shown as their decision
	-- and left out of the count
	local function check(id, what, pass, value, waits: string?)
		-- (--level) the requirement's words name the level judged; FC1 to FC5 stay at Level 11
		if string.sub(id, 1, 2) ~= "FC" then
			what = atLevel(what)
		end
		table.insert(rows, { id = id, what = what, pass = pass, value = value, waits = waits })
	end
	local byKey = {}
	for _, d in detail do
		byKey[d.p.key] = d
	end
	local function wbShare(key)
		local d = byKey[key]
		return 100 * d.s.wb / d.s.n
	end
	-- what can ring in each profile (its own save, settled, so every customer it reaches is known)
	local canRing = {}
	for _, d in detail do
		local o = table.clone(d.p)
		o.seed, o.calls, o.westbridge = 1, 1, "settled"
		local rr = run(o)
		local rws = eligibility(rr.world)
		local mw, wb = {}, {}
		for _, row in rws do
			if not row.why then
				if row.wb then
					wb[row.jobId] = true
				else
					mw[row.jobId] = true
				end
			end
		end
		canRing[d.p.key] = { mw = mw, wb = wb }
	end

	-- R1: every built Westbridge job rings at least 20 times in each 1,000-call profile
	do
		-- by job type (a family together, as the game's pick weighs it); the fewest single job of a
		-- shared type is shown beside it
		local worst, where, ok = math.huge, "", true
		local worstOut, whereOut = math.huge, ""
		local worstJob, whereJob = math.huge, ""
		for _, d in detail do
			if (d.p.level or LEVEL) ~= LEVEL then
				continue -- Level 11's jobs; P13 (Level 12) is shown in section 2
			end
			local seen = {}
			for jobId in canRing[d.p.key].wb do
				local t = typeOf(jobId)
				if t ~= jobId then
					local cj = d.s.wbJobs[jobId] or 0
					if cj < worstJob then
						worstJob, whereJob = cj, `{jobId} in {d.p.key}`
					end
				end
				if seen[t] then
					continue
				end
				seen[t] = true
				local c = d.s.wbTypes[t] or 0
				-- (Executive Development, 2026-12-23: QA's proposed figure, used from now on) at least 10,
				-- in every profile but the course and Preferred Work ones (P8, P9), shown apart
				local judged = d.p.key ~= "P8" and d.p.key ~= "P9"
				if judged and c < worst then
					worst, where = c, `{t} in {d.p.key}`
				elseif not judged and c < worstOut then
					worstOut, whereOut = c, `{t} in {d.p.key}`
				end
				if c < 10 and judged then
					ok = false
				end
			end
		end
		check(
			"R1",
			"Every built Westbridge job type rings (at least 10 times in each Level 11 1,000-call profile but P8, P9; a family is one job type)",
			ok,
			`fewest: {worst} ({where}); in P8, P9: {worstOut} ({whereOut})` .. (if worstJob < math.huge then `; the fewest one job of a shared type: {worstJob} ({whereJob})` else "")
		)
	end
	-- R2: Westbridge within 5 points of 70% in every profile but the course and Preferred Work ones
	do
		local ok, lo, hi, loK, hiK = true, math.huge, -math.huge, "", ""
		for _, d in detail do
			if d.p.key ~= "P8" and d.p.key ~= "P9" and (d.p.level or LEVEL) == LEVEL then
				local v = wbShare(d.p.key)
				if v < lo then
					lo, loK = v, d.p.key
				end
				if v > hi then
					hi, hiK = v, d.p.key
				end
				if math.abs(v - TARGET) > 5 then
					ok = false
				end
			end
		end
		check("R2", `Westbridge's share within 5 points of {TARGET}% (every profile but P8, P9)`, ok, string.format("%.0f%% (%s) to %.0f%% (%s)", lo, loK, hi, hiK))
	end
	-- R3: variety in 50 calls
	local R3_BAR = if LEVEL >= 12 then 1 / 3 else 0.4
	local R3_TEXT = if LEVEL >= 12 then "1 in 3" else "40%"
	do
		local ok, parts = true, {}
		for _, idx in { 1, 4, 5 } do
			local r = results[idx].r
			-- (Executive Development, 2026-12-23: 60%, a test figure, with Julie's "about 60 jobs to
			-- choose from at any level") each job type rings in at least 60% of fifty-call sessions,
			-- and no job type gets more than 4 calls in 9 of 10
			-- (Julie, 2026-12-24, "Yes, use the plan": she approved lowering the bar) 40% at Level 11
			-- and 1 in 3 at Level 12, what about 60 jobs to choose from can give
			local lowest = if r.typeShares[1] then r.typeShares[1].share else 0
			if lowest < R3_BAR or r.maxSameTypeP90 > 4 then
				ok = false
			end
			table.insert(parts, string.format("S%d: lowest %.1f%%, most of one type %d (90th percentile)", idx, 100 * lowest, r.maxSameTypeP90))
		end
		check("R3", `Each built Westbridge job type rings in at least {R3_TEXT} of fifty-call sessions (Julie lowered it from 60%, 2026-12-24), and none gets more than 4 calls in 9 of 10 (S1, S4, S5)`, ok, table.concat(parts, "; ") .. string.format("; every job type together: %.0f%% (S1), %.0f%% (S4), %.0f%% (S5) of sessions", 100 * results[1].r.allRang, 100 * results[4].r.allRang, 100 * results[5].r.allRang))
	end
	-- R4: no back-to-back repeats
	do
		local ok, worstJob, worstCust = true, 0, 0
		for _, d in detail do
			worstJob = math.max(worstJob, d.s.sameJobAsLast / d.s.n)
			worstCust = math.max(worstCust, d.s.sameCustomerAsLast)
		end
		ok = worstJob < 0.02 and worstCust == 0
		check("R4", "The same job twice in a row under 2% of calls; the same customer twice in a row never", ok, string.format("same job at most %.1f%%; same customer %d times", 100 * worstJob, worstCust))
	end
	-- R5: Maplewood stays: every Maplewood job that can ring rings at least once, and Maplewood keeps 25% or more (10% at Level 13's 85%)
	do
		local ok, missing, lowest, lowK = true, {}, math.huge, ""
		for _, d in detail do
			for jobId in canRing[d.p.key].mw do
				if (d.s.mwJobs[jobId] or 0) == 0 then
					ok = false
					table.insert(missing, `{jobId} ({d.p.key})`)
				end
			end
			if d.p.key ~= "P8" and d.p.key ~= "P9" and (d.p.level or LEVEL) == LEVEL then
				local mwShare = 100 - wbShare(d.p.key)
				if mwShare < lowest then
					lowest, lowK = mwShare, d.p.key
				end
				if mwShare < 100 - TARGET - 5 then
					ok = false
				end
			end
		end
		check("R5", `Every Maplewood job that can ring rings; Maplewood keeps at least {100 - TARGET - 5}%`, ok, string.format("lowest Maplewood share %.0f%% (%s); %s", lowest, lowK, if #missing > 0 then "never rang: " .. table.concat(missing, ", ") else "every Maplewood job rang"))
	end
	-- R6: no profile left out: no cargo within R2; a course and Preferred Work lean about half to their skill
	do
		local function skillShare(key, skill)
			local d, n = byKey[key], 0
			for _, e in d.r.log do
				local job = Jobs[e.jobId]
				local gives = job and job.skills and job.skills[skill]
				if type(gives) == "number" and gives > 0 then
					n += 1
				end
			end
			return 100 * n / #d.r.log
		end
		local cleaning, cleaningBase = skillShare("P8", "Cleaning"), skillShare("P1", "Cleaning")
		local land, landBase = skillShare("P9", "Landscaping"), skillShare("P1", "Landscaping")
		local ok = math.abs(wbShare("P2") - TARGET) <= 5 and math.abs(wbShare("P3") - TARGET) <= 5 and cleaning >= 40 and cleaning <= 60 and land >= 40 and land <= 60
		check(
			"R6",
			"No bike or no cargo (P2, P3) within R2; the Cleaning course (P8) and Preferred Work Landscaping (P9) give about half their calls (40–60%) to the skill",
			ok,
			string.format("P2 %.0f%%, P3 %.0f%%; Cleaning %.0f%% of P8's calls (%.0f%% in P1); Landscaping %.0f%% of P9's (%.0f%% in P1)", wbShare("P2"), wbShare("P3"), cleaning, cleaningBase, land, landBase)
		)
	end
	-- R7: declining doesn't game it
	do
		-- 1,000 calls measure a share to about ±1.5 points, so the difference of two to about ±2:
		-- too coarse for 3 points. R7 runs its four profiles again at 4,000 calls (±1 point).
		local R7_CALLS = if QUICK then CALLS else math.max(CALLS, 4000)
		local function share(key)
			if R7_CALLS == CALLS then
				return wbShare(key)
			end
			local o = table.clone(byKey[key].p)
			o.seed = 7000 + tonumber(string.sub(key, 2))
			o.calls = R7_CALLS
			local s = stats(run(o).log)
			return 100 * s.wb / s.n
		end
		local a, b = share("P6") - share("P1"), share("P11") - share("P10")
		check(
			"R7",
			`Declining every Maplewood call changes Westbridge's share by 3 points at most (P6 against P1, P11 against P10, {R7_CALLS} calls each)`,
			math.abs(a) <= 3 and math.abs(b) <= 3,
			string.format("%+.1f and %+.1f points", a, b)
		)
	end
	-- R8: location
	check("R8", "Where the player stands changes nothing (Julie kept it so)", CHECK.locationSame == true, if CHECK.locationSame then "identical, call for call" else "different")
	-- R9: a new Level 11 player meets everyone within 35 minutes; first Westbridge call within 10
	do
		local r = results[1].r
		check("R9", "Just reached Level 11 (S1): every Level 11 Westbridge customer met within 35 minutes on average; the first Westbridge call within 10", r.metAll <= 35 and r.firstWB <= 10 and r.metShare >= 0.99, string.format("met by %.0f min (%.0f%% of sessions); first call at %.0f min", r.metAll, 100 * r.metShare, r.firstWB))
	end
	-- R10: clean runs
	do
		local n = 0
		for _ in warnings do
			n += 1
		end
		for _ in CHECK.fcWarnings or {} do
			n += 1
		end
		check("R10", "No warnings from the game's code; QA's reasons agree with offersFor", n == 0 and CHECK.agree == true, `{n} warnings; reasons agree: {if CHECK.agree then "yes" else "no"}`)
	end
	-- R11: Julie's balance, in the profiles without a course or Preferred Work. Where the commit has
	-- Calls.pickCall it's read in the pick itself (exact, every PROBE.every-th pick of those
	-- profiles). Over a session it's sampling: Maplewood's 16 customers share about 300 of 1,000
	-- calls. With a course or Preferred Work (P8, P9), Julie decided (2026-12-20, "Yes, call more")
	-- that the customers who do that work may call more: R6's 40-60% judges those profiles, and
	-- their highest share is only shown here.
	do
		local plainWorst, plainWhere, focusWorst, focusWhere = 0, "", 0, ""
		for _, d in detail do
			local focus = d.p.course ~= nil or d.p.preferred ~= nil
			local byDistrict = {}
			for id, c in d.s.customers do
				local k = if isWB(id) then "Westbridge" else "Maplewood"
				byDistrict[k] = byDistrict[k] or { total = 0, n = 0, list = {} }
				byDistrict[k].total += c
				byDistrict[k].n += 1
				table.insert(byDistrict[k].list, { id = id, c = c })
			end
			for k, v in byDistrict do
				local avg = v.total / v.n
				for _, e in v.list do
					local ratio = e.c / avg
					if focus and ratio > focusWorst then
						focusWorst, focusWhere = ratio, `{e.id} in {d.p.key}, {k}`
					elseif not focus and ratio > plainWorst then
						plainWorst, plainWhere = ratio, `{e.id} in {d.p.key}, {k}`
					end
				end
			end
		end
		local focusNote = string.format(
			"with a course or Preferred Work (judged by R6, Julie's decision) %.2f× (%s)",
			focusWorst,
			focusWhere
		)
		if PROBE.picks > 0 then
			check(
				"R11",
				`No customer above twice their district's average, in the pick itself (every {PROBE.every}th pick of every profile without a course or Preferred Work, swept exactly)`,
				PROBE.worst <= BALANCE + 0.01,
				string.format(
					`highest %.2f× (%s), in %d picks; over {CALLS}-call sessions %.2f× (%s), sampling; %s`,
					PROBE.worst,
					PROBE.where,
					PROBE.picks,
					plainWorst,
					plainWhere,
					focusNote
				)
			)
		else
			check(
				"R11",
				`No customer above twice their district's average (no Calls.pickCall in this commit: over {CALLS}-call sessions without a course or Preferred Work, at most {BALANCE * SAMPLING}×)`,
				plainWorst <= BALANCE * SAMPLING,
				string.format("highest %.2f× (%s); %s", plainWorst, plainWhere, focusNote)
			)
		end
	end
	-- R12: every Westbridge customer calls, in 9 of 10 sessions (S1 and S5); 8 in 10 at Level 13
	do
		-- (Executive Development, 2026-12-25) at Level 13 the figure for tests and this simulator is 8 in
		-- 10: Executive Development's figure, not Julie's. (With 67 jobs to choose from, the dealers' own
		-- details came out at 81 to 83%.) Levels 11 and 12 keep 9 in 10.
		local OWN = if LEVEL >= 13 and Levels.LEVEL_13 then 0.8 else 0.9
		local ownWords = if OWN < 0.9 then "8 in 10" else "9 in 10"
		-- (Executive Development, 2026-12-23: QA's proposed figure, used from now on) every customer
		-- with a job of their own calls in 9 of 10 sessions; each customer whose jobs are all of a
		-- shared type (the dealer details) calls in at least 1 of 3
		-- (Executive Development, 2026-12-24) each customer on their own, as the rules table says.
		-- Before this the check read the sessions in which every one of them called (the joint
		-- count, still printed); at Level 12 that missed (73%) while no customer was under 9 in 10.
		local function lowestOf(list)
			local x = list[1]
			return if x then x.share else 1, if x then x.id else "–"
		end
		local oa, oaId = lowestOf(results[1].r.ownShares)
		local ob, obId = lowestOf(results[5].r.ownShares)
		local sa, saId = lowestOf(results[1].r.sharedShares)
		local sb, sbId = lowestOf(results[5].r.sharedShares)
		local function under(r)
			local t = {}
			for _, x in r.ownShares do
				if x.share < OWN then
					table.insert(t, string.format("%s %.1f%%", x.id, 100 * x.share))
				end
			end
			return if #t > 0 then table.concat(t, ", ") else "none"
		end
		local function nextLowest(r)
			local t = {}
			for i = 1, math.min(4, #r.ownShares) do
				table.insert(t, string.format("%s %.1f%%", r.ownShares[i].id, 100 * r.ownShares[i].share))
			end
			return table.concat(t, ", ")
		end
		check(
			"R12",
			`Every Level 11 Westbridge customer with a job of their own calls in {(string.gsub(ownWords, " in ", " of "))} fifty-call sessions, each on their own, and each customer sharing a job type in at least 1 of 3 (S1, S5)`,
			oa >= OWN and ob >= OWN and sa >= 1 / 3 and sb >= 1 / 3,
			string.format(
				"own job, lowest: S1 %s %.1f%%, S5 %s %.1f%% (under " .. ownWords .. ": S1 %s; S5 %s); the four lowest: S1 %s; S5 %s; shared type, lowest: S1 %s %.1f%%, S5 %s %.1f%%; for information, sessions in which every own-job customer called (the reading before 2026-12-24): S1 %.1f%%, S5 %.1f%%",
				oaId, 100 * oa, obId, 100 * ob, under(results[1].r), under(results[5].r), nextLowest(results[1].r), nextLowest(results[5].r),
				saId, 100 * sa, sbId, 100 * sb, 100 * results[1].r.ownAll, 100 * results[5].r.ownAll
			)
		)
	end
	-- the "3 in 10" check: no customer more than 3 times in any 10 calls in a row, in 9 of 10 sessions
	do
		local parts, ok = {}, true
		for _, idx in { 1, 5 } do
			local v = results[idx].r.in10
			if v < 0.9 then
				ok = false
			end
			table.insert(parts, string.format("S%d %.0f%%", idx, 100 * v))
		end
		check("3 in 10", "No customer more than 3 times in any 10 calls in a row, in 9 of 10 fifty-call sessions (S1, S5)", ok, table.concat(parts, ", "))
	end
	-- the first call (L2)
	do
		local f = CHECK.fc
		local function r(a, b)
			return if b > 0 then a / b else 0
		end
		local a = f["FC-A"]
		check("FC1", "The first call after Mrs. Bennett's introduction is her documents run, for a player new to Level 11 (FC-A) and a save like Julie's (FC-E, FC-F), in every run", r(a.firstIsDocs, #a.introAt) >= 0.999 and r(f["FC-E"].firstIsDocs, #f["FC-E"].introAt) >= 0.999 and r(f["FC-F"].firstIsDocs, #f["FC-F"].introAt) >= 0.999, string.format("FC-A %.0f%%, FC-E %.0f%%, FC-F %.0f%%", 100 * r(a.firstIsDocs, #a.introAt), 100 * r(f["FC-E"].firstIsDocs, #f["FC-E"].introAt), 100 * r(f["FC-F"].firstIsDocs, #f["FC-F"].introAt)))
		local e = f["FC-E"]
		check("FC2", "A save like Julie's gets Mrs. Bennett's introduction, before her first call (FC-E)", r(e.introduced, e.runs) >= 0.999 and r(e.introFirst, e.called) >= 0.999, string.format("introduced in %.0f%% of runs; before her first call in %.0f%%", 100 * r(e.introduced, e.runs), 100 * r(e.introFirst, e.called)))
		local ok, parts = true, {}
		for _, key in { "FC-B", "FC-C", "FC-H", "FC-I" } do
			local t = f[key]
			if r(t.backThird, t.declined) < 0.999 then
				ok = false
			end
			table.insert(parts, string.format("%s %.0f%%", key, 100 * r(t.backThird, t.declined)))
		end
		local d = f["FC-D"]
		table.insert(parts, string.format("after a second decline, as the third call again in %.0f%% (FC-D)", 100 * r(d.forcedAfter2, d.declined2)))
		if r(d.forcedAfter2, d.declined2) > 0.5 then
			ok = false
		end
		check("FC3", "Declined or missed, it comes back once, after two other calls (FC-B, FC-C, and on a save like Julie's FC-H, FC-I); after a second decline it isn't forced again (FC-D)", ok, table.concat(parts, "; "))
		local function quiet(key)
			local t = f[key]
			return r(t.quietOk, t.quietRuns)
		end
		check("FC5", "On a save like Julie's, no call rings before Mrs. Bennett's introduction, unless 60 seconds have passed (FC-E, FC-F)", quiet("FC-E") >= 0.999 and quiet("FC-F") >= 0.999, string.format("FC-E %.0f%%, FC-F %.0f%% of runs", 100 * quiet("FC-E"), 100 * quiet("FC-F")))
		local g = f["FC-G"]
		check("FC4", "A save that has done the documents run is left alone: its first call is rarely the documents run (FC-G, under 20%)", r(g.firstOfRunIsDocs, g.runs) < 0.2, string.format("%.0f%% of runs", 100 * r(g.firstOfRunIsDocs, g.runs)))
	end
	-- W1 (Wave A): a pending job is never offered or rung, in any run of this simulation. Only on a
	-- commit that has pending jobs, so older results keep their count.
	if next(PENDING) then
		local names = {}
		for id in PENDING do
			table.insert(names, id)
		end
		table.sort(names)
		check("W1", `Nothing pending is ever offered or rung ({#names} pending: {table.concat(names, ", ")})`, PENDING_SEEN.offers == 0 and PENDING_SEEN.rung == 0, `{PENDING_SEEN.offers} offers of one in {PENDING_SEEN.picks} picks; {PENDING_SEEN.rung} calls of one rung`)
	end

	local passed, counted, waiting = 0, 0, {}
	for _, row in rows do
		if row.pass then
			passed += 1
			counted += 1
		elseif row.waits then
			table.insert(waiting, row.id)
		else
			counted += 1
		end
	end
	out(`**{passed} of {counted} pass.**{if #waiting > 0 then ` {table.concat(waiting, ", ")} awaits Julie's decision.` else ""}`)
	out()
	out("| # | Requirement | Result | Measured |")
	out("|---|---|---|---|")
	for _, row in rows do
		local result = if row.pass then "✅ pass" elseif row.waits then `⏳ {row.waits}'s decision` else "❌ fail"
		out(`| {row.id} | {row.what} | {result} | {row.value} |`)
	end
	out()
end

-- 6. Gameplay's figure: a save like Julie's with every call declined (its Studio Play and its own
-- Lune run of that save: Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge calls, the others
-- 12.1-12.5%, against a cap of 2/7 = 28.6%)
do
	local N = if QUICK then 2000 else 20000
	out(`## 6. A save like Julie's, every call declined ({N} calls each)`)
	out()
	out("Gameplay's Studio Play and its own simulation of this save gave Westbridge 69.8%, Mrs. Bennett 25.7% of Westbridge's calls, and each other Westbridge customer 12.1–12.5%. The customer balance holds each customer to twice their district's average: for Westbridge's 7, 2/7 = 28.6% of its calls.")
	out()
	out("| Save | Westbridge share | Mrs. Bennett's share of Westbridge's calls | The other six (lowest–highest) | Highest customer against their district's average | Documents run forced (rings in the first 10 calls) |")
	out("|---|---|---|---|---|---|")
	for i, v in { { label = "Julie's known jobs (Mr. Ortiz's leaves twice, Mr. Sawyer's yard, Mr. Hayes's sweep)", hers = "julie" }, { label = "Gameplay's Studio save (the six others met, one job each)", hers = "gameplay" } } do
		local r = run({ seed = 70000 + i, calls = N, westbridge = "hers", hers = v.hers, cargo = 4, policy = "declineAll", joinedAgo = 0 })
		local s = stats(r.log)
		local wbBy, wbTotal = {}, 0
		local byDistrict = {}
		for id, c in s.customers do
			local k = if isWB(id) then "Westbridge" else "Maplewood"
			byDistrict[k] = byDistrict[k] or { total = 0, n = 0 }
			byDistrict[k].total += c
			byDistrict[k].n += 1
			if isWB(id) then
				wbBy[id] = c
				wbTotal += c
			end
		end
		local worst, where = 0, ""
		for id, c in s.customers do
			local d = byDistrict[if isWB(id) then "Westbridge" else "Maplewood"]
			local ratio = c / (d.total / d.n)
			if ratio > worst then
				worst, where = ratio, id
			end
		end
		local lo, hi = math.huge, 0
		for id, c in wbBy do
			if id ~= "Bennett" then
				lo, hi = math.min(lo, c / wbTotal), math.max(hi, c / wbTotal)
			end
		end
		local forced = 0
		for k = 1, math.min(10, #r.log) do
			if r.log[k].jobId == "TownHallDocuments" then
				forced += 1
			end
		end
		out(
			string.format(
				"| %s | %s | %.1f%% | %.1f–%.1f%% | %.2f× (%s) | %d |",
				v.label,
				pct(s.wb, s.n),
				100 * (wbBy.Bennett or 0) / math.max(1, wbTotal),
				100 * lo,
				100 * hi,
				worst,
				where,
				forced
			)
		)
	end
	out()
end

-- 7. The customer balance in one pick, exactly: Calls.pickCall's chance for each customer on a
-- settled save, found by sweeping its one random roll (no sampling)
do
	out("## 7. The customer balance in one pick (exact, no sampling)")
	out()
	if type(Calls.pickCall) ~= "function" then
		out("This commit has no `Calls.pickCall` (the pick before Julie's L1): nothing to sweep.")
		out()
	else
		local world = Harness.newWorld(L, { seed = 1, level = LEVEL, stars = 3, data = save({ westbridge = "settled", cargo = 4 }), joinedAgo = 1800 })
		local offers = world.CallService.offersFor(world.player, nil)
		local byJob = world.data.Stats.ByJob
		local share = Calls.deliveryShareFor(LEVEL)
		local N = if QUICK then 20000 else 100000
		local function chances(recent)
			local c = {}
			for k = 0, N - 1 do
				local pick = Calls.pickCall(offers, {
					level = LEVEL,
					recent = recent,
					finished = {},
					done = function(jobId: string): number
						return tonumber(byJob[jobId]) or 0
					end,
					districtOf = districtOf,
					mechanicOf = function(jobId: string): string
						return Calls.mechanic(jobId, Jobs[jobId])
					end,
					random = function()
						return (k + 0.5) / N
					end,
					cap = if share
						then {
							share = share,
							isDelivery = function(jobId: string): boolean
								return Calls.isDelivery(Jobs[jobId])
							end,
						}
						else nil,
				})
				if pick then
					c[pick.npcId] = (c[pick.npcId] or 0) + 1 / N
				end
			end
			return c
		end
		out("A settled save (everyone met, every job done), the session's first call, everyone free. Each customer's chance, and against their district's average customer (the customers with a chance). Julie's balance: at most 2×.")
		out()
		out("| District | Customers with a chance | Highest (chance of the call, against the average) | Second | Lowest |")
		out("|---|---|---|---|---|")
		local c = chances({})
		local byD = {}
		for id, p in c do
			local d = districtOf(id)
			byD[d] = byD[d] or { total = 0, list = {} }
			byD[d].total += p
			table.insert(byD[d].list, { id = id, p = p })
		end
		for _, d in sortedKeys(byD) do
			local v = byD[d]
			table.sort(v.list, function(a, b)
				return if a.p ~= b.p then a.p > b.p else a.id < b.id
			end)
			local avg = v.total / #v.list
			local function cell(e)
				return string.format("%s %.1f%%, %.2f×", e.id, 100 * e.p, e.p / avg)
			end
			out(`| {d} | {#v.list} | {cell(v.list[1])} | {if v.list[2] then cell(v.list[2]) else "–"} | {cell(v.list[#v.list])} |`)
		end
		out()
	end
end

local text = table.concat(lines, "\n")
print(text)
if OUT then
	fs.writeFile(OUT, text .. "\n")
end
