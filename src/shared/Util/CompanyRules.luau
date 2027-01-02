--!strict
-- (Level 17, off) What's saved of a player's own company, and the rules for it (docs/business/COMPANY_STEP_1.md;
-- what there is to choose is Config/Companies). CompanyService and JobService call these inside one
-- PlayerDataService.update.
--
-- A save update doesn't undo itself, so every step here makes all its checks first, in the order of the design's
-- tables, and then only changes that can't fail: a company is paid for and theirs, or nothing happened.
--
-- It's a part of its own, `Companies`, that the save gets the first time it's read with the switch on: the save
-- keeps its version, and a server from before companies carries it along without looking at it (a test runs
-- such a save through the loading steps).
--
-- Saved shape:
--   Open   = "1"                          the company the phone shows ("": none); "1" is the only one so far
--   Invite = { Rings, At, Answer }        Mr. Langford's call: "", "NotNow" or "Show"
--   List   = { ["1"] = Company }          (below)
--
-- Stops, contracts, customers and units are saved by name, never by number, so a changed list can't mark the
-- wrong one done. The books only record: the job pays, as it does today (JobService.complete).

local Companies = require("../Config/Companies")
local Economy = require("../Config/Economy")
local Jobs = require("../Config/Jobs")
local NPCs = require("../Config/NPCs")
local Leaderboards = require("./Leaderboards")

export type Signed = {
	At: number, -- when it was signed
	Visit: number, -- the one that's next, or being done: 1 to 3
	Started: boolean, -- it has begun
	Done: { [string]: boolean }, -- its finished stops (job ids)
	Team: { [string]: { Job: string, From: string } }?, -- begun: each employee's own job, and whose it is
}
export type Line = { At: number, Job: string, From: string, In: number, Wages: number, By: string? } -- (By: an employee)
export type Person = {
	At: number, -- hired
	Here: boolean, -- works there now
	Stops: number, -- jobs finished
	Earned: number, -- what the company kept of them
	Last: string, -- the last one, so the next is different
}
export type Team = {
	Places: { { At: number, Price: number, Currency: string } }, -- one for each hiring that was paid for
	People: { [string]: Person },
}
export type Books = {
	Jobs: number,
	Visits: number,
	In: number, -- each job's pay, without tips
	Wages: number, -- (kept is In - Wages: worked out, never saved)
	Week: { Id: string, Jobs: number, In: number, Wages: number },
	Lines: { Line }, -- the last ones, newest first
}
export type Company = {
	Kind: string,
	Name: string, -- what the player typed; "" with a ready name
	Ready: string, -- a ready name's id; "" with a typed one
	At: number, -- registered: when, at which level and what it cost
	Level: number,
	Paid: number,
	Currency: string,
	Unit: { Id: string, At: number, Price: number, Currency: string }?,
	Wait: number, -- other finished jobs until the next visit; 0: ready
	Contracts: { [string]: Signed },
	Finished: { [string]: number }, -- contract id -> how often it was finished
	Ended: { [string]: number }, -- and how often ended early, or left at its last visit
	Served: { [string]: number }, -- customer id -> the jobs done for them (the wall)
	Books: Books,
	Team: Team, -- who works there, from Level 18 (nobody can be hired yet)
	Needs: number?, -- what a server must know to change any of it (Companies.SAVE); nil: 1
}
export type Saved = {
	Open: string,
	Invite: { Rings: number, At: number, Answer: string },
	List: { [string]: any },
}
-- What the rules need to know about the player now.
export type Standing = { level: number, stars: number }

local CompanyRules = {}

local ONE = "1"
local DAY = 86400

----------------------------------------------------------------------------------------------------
-- The save, put right
----------------------------------------------------------------------------------------------------

local function tableOf(v: unknown): any
	return if type(v) == "table" then v else {}
end
local function wordOf(v: unknown): string
	return if type(v) == "string" then v else ""
end
-- A whole number from 0 up; anything else is 0.
local function countOf(v: unknown): number
	return if type(v) == "number" and v > 0 and v < 1e15 then math.floor(v) else 0
end
local function countsOf(v: unknown): { [string]: number }
	local out = {}
	for key, n in tableOf(v) do
		if type(key) == "string" and countOf(n) > 0 then
			out[key] = countOf(n)
		end
	end
	return out
end

-- Is there something in it this server doesn't know? Then nothing of it is changed: an older server never
-- empties a newer company.
local function isNewer(company: any): boolean
	if countOf(company.Needs) > Companies.SAVE then
		return true -- (settle would lose what a later server keeps in a contract, the unit or the books)
	elseif type(company.Kind) == "string" and not Companies.kindById[company.Kind] then
		return true
	elseif company.Ready ~= nil and company.Ready ~= "" and not Companies.readyById[company.Ready] then
		return true
	end
	for id in tableOf(company.Contracts) do
		local contract = Companies.byId[id]
		if not contract or not Companies.built(contract) then
			return true
		end
	end
	for id in tableOf(tableOf(company.Team).People) do
		if not Companies.personById[id] then
			return true
		end
	end
	local unit = company.Unit
	return type(unit) == "table" and type(unit.Id) == "string" and not Companies.unitById[unit.Id]
end

local function emptyBooks(week: string): Books
	return {
		Jobs = 0,
		Visits = 0,
		In = 0,
		Wages = 0,
		Week = { Id = week, Jobs = 0, In = 0, Wages = 0 },
		Lines = {},
	}
end

local function booksOf(v: unknown, now: number): Books
	local saved, week = tableOf(v), Leaderboards.weekKey(now)
	local books = emptyBooks(week)
	books.Jobs, books.Visits = countOf(saved.Jobs), countOf(saved.Visits)
	books.In, books.Wages = countOf(saved.In), countOf(saved.Wages)
	local was = tableOf(saved.Week)
	if was.Id == week then
		books.Week.Jobs, books.Week.In, books.Week.Wages =
			countOf(was.Jobs), countOf(was.In), countOf(was.Wages)
	end
	for _, line in tableOf(saved.Lines) do
		if type(line) == "table" and type(line.Job) == "string" and #books.Lines < Companies.LINES then
			table.insert(books.Lines, {
				At = countOf(line.At),
				Job = line.Job,
				From = wordOf(line.From),
				In = countOf(line.In),
				Wages = countOf(line.Wages),
				By = if type(line.By) == "string" then line.By else nil,
			})
		end
	end
	return books
end

-- The stops of the visit that's next or being done that are still to do, in the contract's order.
function CompanyRules.left(contract: Companies.Contract, at: Signed): { Companies.Stop }
	local out = {}
	for _, stop in Companies.visit(contract, at.Visit).stops do
		if at.Done[stop.jobId] ~= true then
			table.insert(out, stop)
		end
	end
	return out
end

-- A visit is over, finished or left: the next one is after some other jobs, or the contract is done with. True: it was
-- the last.
local function visitOver(company: Company, id: string, finished: boolean): boolean
	local at = company.Contracts[id]
	at.Visit += 1
	at.Started = false
	at.Done = {}
	at.Team = nil -- (paid by now, if the visit was finished: CompanyRules.jobDone)
	company.Wait = Companies.BETWEEN
	if at.Visit <= Companies.VISITS then
		return false
	end
	company.Contracts[id] = nil
	local times = if finished then company.Finished else company.Ended
	times[id] = (times[id] or 0) + 1
	return true
end

-- Who works there now, the longest there first.
local function staff(team: Team): { string }
	local here = {}
	for id, person in team.People do
		if person.Here then
			table.insert(here, id)
		end
	end
	table.sort(here, function(a, b)
		local x, y = team.People[a].At, team.People[b].At
		return if x == y then a < b else x < y
	end)
	return here
end

local function teamOf(v: unknown): Team
	local saved, team = tableOf(v), { Places = {}, People = {} } :: Team
	for _, place in tableOf(saved.Places) do
		if type(place) == "table" and #team.Places < Companies.EMPLOYEES then
			table.insert(team.Places, {
				At = countOf(place.At),
				Price = countOf(place.Price),
				Currency = if type(place.Currency) == "string" then place.Currency else "Cash",
			})
		end
	end
	for id, one in tableOf(saved.People) do
		local person = tableOf(one)
		team.People[id] = {
			At = countOf(person.At),
			Here = person.Here == true,
			Stops = countOf(person.Stops),
			Earned = countOf(person.Earned),
			Last = wordOf(person.Last),
		}
	end
	for i, id in staff(team) do
		team.People[id].Here = i <= #team.Places -- (never more than were paid for)
	end
	return team
end

-- Anything missing or of the wrong kind put right, in a company this server knows all of.
local function settle(company: any, now: number)
	if type(company.Kind) ~= "string" then
		company.Kind = Companies.KINDS[1].id -- (it can be changed for free)
	end
	company.Name, company.Ready = wordOf(company.Name), wordOf(company.Ready)
	company.At, company.Level, company.Paid =
		countOf(company.At), countOf(company.Level), countOf(company.Paid)
	company.Currency = if type(company.Currency) == "string" then company.Currency else "Cash"
	local unit = company.Unit
	if unit ~= nil then
		company.Unit = if type(unit) == "table" and type(unit.Id) == "string"
			then {
				Id = unit.Id,
				At = countOf(unit.At),
				Price = countOf(unit.Price),
				Currency = if type(unit.Currency) == "string" then unit.Currency else "Cash",
			}
			else nil
	end
	company.Wait = math.min(countOf(company.Wait), Companies.BETWEEN)
	company.Finished, company.Ended = countsOf(company.Finished), countsOf(company.Ended)
	company.Served = countsOf(company.Served)
	company.Books = booksOf(company.Books, now)
	company.Team = teamOf(company.Team)
	company.Needs = if countOf(company.Needs) > 1 then countOf(company.Needs) else nil
	local contracts = {}
	for id, saved in tableOf(company.Contracts) do
		local signed: any = tableOf(saved)
		local at: Signed = {
			At = countOf(signed.At),
			Visit = math.clamp(countOf(signed.Visit), 1, Companies.VISITS),
			Started = signed.Started == true,
			Done = {},
		}
		for _, stop in Companies.visit(Companies.byId[id], at.Visit).stops do
			if tableOf(signed.Done)[stop.jobId] == true then
				at.Done[stop.jobId] = true -- (one that's no longer in the visit is dropped)
			end
		end
		at.Started = at.Started or next(at.Done) ~= nil
		for person, one in if at.Started then tableOf(signed.Team) else {} do
			local theirs, job, from =
				company.Team.People[person], wordOf(tableOf(one).Job), wordOf(tableOf(one).From)
			if theirs and theirs.Here and tableOf((Jobs :: any)[job]).xp and (NPCs :: any)[from] then
				local team = at.Team or {}
				team[person] = { Job = job, From = from }
				at.Team = team
			end
		end
		contracts[id] = at
	end
	company.Contracts = contracts
	for id, at in table.clone(contracts) do
		if #CompanyRules.left(Companies.byId[id], at) == 0 then
			-- (all that's still in the visit was done before the list changed; an employee's job ends with it, unpaid)
			visitOver(company, id, true)
		end
	end
end

-- The player's part of the save, with anything broken put right. Second: is there a company in it that this server
-- doesn't know all of? That one is left exactly as it is.
function CompanyRules.of(data: any, now: number): (Saved, boolean)
	local saved = data.Companies
	if type(saved) ~= "table" then
		saved = {}
		data.Companies = saved
	end
	if type(saved.List) ~= "table" then
		saved.List = {}
	end
	local open = saved.Open
	if type(open) == "string" and open ~= "" and open ~= ONE and type(saved.List[open]) == "table" then
		return saved, true -- (a second company, of a later server's)
	end
	local company = saved.List[ONE]
	if type(company) == "table" and isNewer(company) then
		return saved, true
	end
	local invite: any = tableOf(saved.Invite)
	saved.Invite = { Rings = countOf(invite.Rings), At = countOf(invite.At), Answer = wordOf(invite.Answer) }
	if type(company) == "table" then
		saved.Open = ONE
		settle(company, now)
	else
		saved.Open = ""
		saved.List[ONE] = nil
	end
	return saved, false
end

-- The player's company, if this server knows all of it. Second: they have one it doesn't know.
-- (Each call puts it right again, with new tables inside it: don't keep one of its parts across two calls.)
function CompanyRules.find(data: any, now: number): (Company?, boolean)
	local saved, newer = CompanyRules.of(data, now)
	return if newer or saved.Open == "" then nil else saved.List[ONE], newer
end

----------------------------------------------------------------------------------------------------
-- Names
----------------------------------------------------------------------------------------------------

-- A typed name as it's kept: no spaces at the ends, one between words, and a phone's curly apostrophe made plain.
function CompanyRules.cleanName(typed: string): string
	local name = string.gsub(typed, "\u{2018}", "'")
	name = string.gsub(name, "\u{2019}", "'")
	name = string.gsub(name, "%s+", " ")
	return string.match(name, "^ ?(.-) ?$") :: string
end

-- What's wrong with a typed name, before Roblox's filter is asked: "Short", "Long" or "Letters"; nil: nothing.
function CompanyRules.nameProblem(name: string): string?
	local letters = utf8.len(name)
	if not letters then
		return "Letters"
	end
	local counted = 0
	for _, code in utf8.codes(name) do
		-- (letters of other alphabets count here, so the answer is about them and not about the length)
		counted += if code >= 128 or string.find(string.char(code), "%w") then 1 else 0
	end
	if counted < Companies.NAME.shortest then
		return "Short"
	elseif letters > Companies.NAME.longest then
		return "Long"
	elseif string.find(name, "[^%w &'%-%.]") then
		return "Letters"
	end
	return nil
end

-- The name a request asks for, as it's saved: (typed, ready), or why not. `passed`: has the filter let it through?
type Naming = { name: string?, ready: string? }
local function namingOf(request: Naming, passed: (name: string) -> boolean): (string?, string?, string?)
	if request.ready ~= nil then
		if not Companies.readyById[request.ready] then
			return nil, nil, "Unknown"
		end
		return "", request.ready, nil
	elseif request.name == nil then
		return nil, nil, "Unknown"
	end
	local name = CompanyRules.cleanName(request.name)
	local problem = CompanyRules.nameProblem(name)
	if problem then
		return nil, nil, problem
	elseif not passed(name) then
		return nil, nil, "Name"
	end
	return name, "", nil
end

-- The name to show. A typed one only if the filter has let it through on this visit; until then, its kind's.
function CompanyRules.shownName(company: Company, passed: (name: string) -> boolean): string
	local ready = Companies.readyById[company.Ready]
	if ready then
		return ready.name
	elseif company.Name ~= "" and passed(company.Name) then
		return company.Name
	end
	return Companies.kindById[company.Kind].name
end

----------------------------------------------------------------------------------------------------
-- Registering, the unit, the name and the kind
----------------------------------------------------------------------------------------------------

-- How many jobs of a kind the player has finished, of all they've ever done.
function CompanyRules.jobsDone(data: any, kind: string): number
	local done = 0
	for jobId, times in tableOf(tableOf(data.Stats).ByJob) do
		if Companies.kindOf(jobId) == kind then
			done += countOf(times)
		end
	end
	return done
end

-- The contract they'd be offered first with this kind: a new company, or theirs (`company`) once it's changed to it.
-- nil: there's none they could sign now.
local function firstWith(company: Company?, kind: string, me: Standing): Companies.Contract?
	local as: any = {
		Kind = kind,
		Contracts = {},
		Finished = if company then company.Finished else {},
		Ended = if company then company.Ended else {},
	}
	return CompanyRules.offers(as, me)[1]
end

-- May they do this kind of work? If not, why, and the level it opens at or the jobs still missing. One with nothing to
-- sign isn't at the desk (CompanyRules.view), so nobody is told why.
local function kindOpen(data: any, me: Standing, id: string, company: Company?): (string?, number?)
	local kind = Companies.kindById[id]
	if kind.level > me.level then
		return "Kind", kind.level
	elseif not firstWith(company, id, me) then
		return "Unknown", nil
	end
	local missing = Companies.JOBS_FIRST - CompanyRules.jobsDone(data, id)
	if missing > 0 then
		return "Jobs", missing
	end
	return nil, nil
end

-- (written as "not >=" so a broken balance is refused too)
local function shortOf(data: any, price: number): number?
	if type(data.Cash) ~= "number" or not (data.Cash >= price) then
		return price - (if type(data.Cash) == "number" and data.Cash == data.Cash then data.Cash else 0)
	end
	return nil
end

export type Checks = {
	now: number,
	near: boolean, -- are they at the desk, or the door, this step is for?
	passed: (name: string) -> boolean, -- has Roblox's filter let this name through on this visit?
}

-- Each step returns whether it went through, why not, and a number for the words: a level, jobs, cash.
export type Registering = { kind: string?, name: string?, ready: string?, price: number? }
function CompanyRules.register(
	data: any,
	me: Standing,
	request: Registering,
	check: Checks
): (boolean, string?, number?)
	local kind = request.kind
	if not kind or not Companies.kindById[kind] then
		return false, "Unknown"
	end
	local saved, newer = CompanyRules.of(data, check.now)
	if newer or saved.Open ~= "" then
		return false, "Owned" -- (a second tap ends here)
	elseif me.level < Companies.LEVEL then
		return false, "Level", Companies.LEVEL
	elseif not check.near then
		return false, "NotHere"
	end
	local closed, n = kindOpen(data, me, kind)
	if closed then
		return false, closed, n
	end
	local name, ready, problem = namingOf(request, check.passed)
	if problem then
		return false, problem
	elseif request.price ~= Companies.PRICES.register then
		return false, "Changed"
	end
	local short = shortOf(data, Companies.PRICES.register)
	if short then
		return false, "Funds", short
	end
	data.Cash -= Companies.PRICES.register
	local company: Company = {
		Kind = kind,
		Name = name :: string,
		Ready = ready :: string,
		At = check.now,
		Level = me.level,
		Paid = Companies.PRICES.register,
		Currency = "Cash",
		Unit = nil,
		Wait = 0,
		Contracts = {},
		Finished = {},
		Ended = {},
		Served = {},
		Books = emptyBooks(Leaderboards.weekKey(check.now)),
		Team = { Places = {}, People = {} },
	}
	saved.List[ONE] = company
	saved.Open = ONE
	return true
end

function CompanyRules.buyUnit(
	data: any,
	request: { unit: string?, price: number? },
	check: Checks
): (boolean, string?, number?)
	local company = CompanyRules.find(data, check.now) :: Company
	local unit = Companies.unitById[request.unit or ""]
	if not unit then
		return false, "Unknown"
	elseif company.Unit then
		return false, "HaveUnit"
	elseif not check.near then
		return false, "NotHere"
	elseif request.price ~= Companies.PRICES.unit then
		return false, "Changed"
	end
	local short = shortOf(data, Companies.PRICES.unit)
	if short then
		return false, "Funds", short
	end
	data.Cash -= Companies.PRICES.unit
	company.Unit = { Id = unit.id, At = check.now, Price = Companies.PRICES.unit, Currency = "Cash" }
	return true
end

function CompanyRules.rename(data: any, request: Naming, check: Checks): (boolean, string?, number?)
	local company = CompanyRules.find(data, check.now) :: Company
	if
		(request.ready ~= nil and request.ready == company.Ready)
		or (
			request.ready == nil
			and request.name
			and company.Name ~= ""
			and CompanyRules.cleanName(request.name) == company.Name
		)
	then
		return false, "Same"
	end
	local name, ready, problem = namingOf(request, check.passed)
	if problem then
		return false, problem
	end
	company.Name, company.Ready = name :: string, ready :: string
	return true
end

function CompanyRules.changeKind(
	data: any,
	me: Standing,
	kind: string?,
	check: Checks
): (boolean, string?, number?)
	local company = CompanyRules.find(data, check.now) :: Company
	local known = Companies.kindById[kind or ""]
	if not known then
		return false, "Unknown"
	elseif known.id == company.Kind then
		return false, "Same"
	elseif next(company.Contracts) ~= nil then
		return false, "Contract"
	elseif not check.near then
		return false, "NotHere"
	end
	local closed, n = kindOpen(data, me, known.id, company)
	if closed then
		return false, closed, n
	end
	company.Kind = known.id
	return true
end

----------------------------------------------------------------------------------------------------
-- Contracts
----------------------------------------------------------------------------------------------------

-- The jobs of the contracts that are open, and the employees' own while a visit is on: no customer calls this player
-- about one of them meanwhile.
function CompanyRules.signedJobs(data: any, now: number): { [string]: boolean }
	local out = {}
	local company = CompanyRules.find(data, now)
	for id, at in if company then company.Contracts else {} do
		for jobId in Companies.jobsOf(Companies.byId[id]) do
			out[jobId] = true
		end
		for _, one in at.Team or {} do
			out[one.Job] = true
		end
	end
	return out
end

-- Could this player sign it now, by its levels, its jobs and its customer?
local function signable(contract: Companies.Contract, me: Standing): boolean
	local levels = contract.levels
	local npc = (NPCs :: any)[contract.npcId]
	return levels ~= nil
		and me.level >= levels[1]
		and me.level <= levels[2]
		and Companies.ready(contract)
		and npc ~= nil
		and me.level >= npc.levelRequired
		and me.stars >= npc.starsRequired
end

-- The contracts offered now: the kind's first, alone, until one of this kind has been finished or ended; after that
-- up to two, the one finished least often first. None while no more can be signed.
function CompanyRules.offers(company: Company, me: Standing): { Companies.Contract }
	local open, taken = 0, {}
	for id in company.Contracts do
		open += 1
		for jobId in Companies.jobsOf(Companies.byId[id]) do
			taken[jobId] = true
		end
	end
	if open >= Companies.contractsAt(me.level) then
		return {}
	end
	local out, place, had = {}, {}, false
	for i, contract in Companies.CONTRACTS do
		if contract.kind ~= company.Kind then
			continue
		end
		place[contract.id] = i
		had = had or company.Finished[contract.id] ~= nil or company.Ended[contract.id] ~= nil
		local free = company.Contracts[contract.id] == nil and signable(contract, me)
		for jobId in Companies.jobsOf(contract) do
			free = free and not taken[jobId] -- (two contracts never share a job)
		end
		if free then
			table.insert(out, contract)
		end
	end
	local first = Companies.first(company.Kind, me.level)
	if not had and first then
		if company.Contracts[first.id] then
			return {}
		elseif table.find(out, first) then
			return { first }
		end
	end
	table.sort(out, function(a, b)
		local x, y = company.Finished[a.id] or 0, company.Finished[b.id] or 0
		return if x == y then place[a.id] < place[b.id] else x < y
	end)
	return table.move(out, 1, math.min(#out, Companies.OFFERS), 1, {})
end

function CompanyRules.sign(data: any, me: Standing, id: string?, now: number): (boolean, string?, number?)
	local company = CompanyRules.find(data, now) :: Company
	local contract = Companies.byId[id or ""]
	if not contract then
		return false, "Unknown"
	elseif company.Contracts[contract.id] then
		return false, "Signed"
	end
	local open = 0
	for _ in company.Contracts do
		open += 1
	end
	if open >= Companies.contractsAt(me.level) then
		return false, "Full"
	elseif not table.find(CompanyRules.offers(company, me), contract) then
		return false, "NotOffered"
	end
	company.Contracts[contract.id] = { At = now, Visit = 1, Started = false, Done = {} }
	return true
end

-- May its visit begin, or go on, as far as the save knows? "NoContract"; "Visit": another contract's is under way; or
-- "Wait" and how many jobs. One visit at a time for the whole company, whichever customer comes next, so with two
-- contracts too there's one visit after every three other jobs (Executive Development, 2027-01-02).
function CompanyRules.mayStart(company: Company, id: string?): (boolean, string?, number?)
	local at = company.Contracts[id or ""]
	if not at then
		return false, "NoContract"
	elseif at.Started then
		return true
	end
	for _, other in company.Contracts do
		if other.Started then
			return false, "Visit"
		end
	end
	if company.Wait > 0 then
		return false, "Wait", company.Wait
	end
	return true
end

----------------------------------------------------------------------------------------------------
-- The employees' own jobs
----------------------------------------------------------------------------------------------------

-- The jobs an employee can be given, by the company's kind, with who calls about each. Never a part of a whole
-- property, nor one that asks for a certificate (events, dogs and deliveries are no kind's: Companies.kindOf).
type Extra = { jobId: string, level: number, from: { string } }
local EXTRAS: { [string]: { Extra } } = {}
for jobId, job in Jobs :: any do
	local kind = Companies.kindOf(jobId)
	if
		kind
		and not job.pending
		and not job.stopOf
		and not job.credential
		and job.unlockLevel >= Companies.EMPLOYEE_JOBS.level
		and job.pay >= Companies.EMPLOYEE_JOBS.least
		and Economy.employeeMay(job.pay)
	then
		local from = {}
		for npcId, npc in NPCs :: any do
			if type(npc) == "table" and table.find(npc.jobs or {}, jobId) then
				table.insert(from, npcId)
			end
		end
		table.sort(from)
		EXTRAS[kind] = EXTRAS[kind] or {}
		table.insert(EXTRAS[kind], { jobId = jobId, level = job.unlockLevel, from = from })
	end
end
for _, list in EXTRAS do
	table.sort(list, function(a, b)
		return a.jobId < b.jobId
	end)
end

-- What this employee could do while the player does a visit of contract `id`: nothing that's under contract or another
-- employee's, nobody the visit or another employee works for, and not their last job again if there's another.
local function extrasFor(company: Company, me: Standing, id: string, person: string): { Extra }
	local taken, busy = {}, { [Companies.byId[id].npcId] = true }
	for other, at in company.Contracts do
		for jobId in Companies.jobsOf(Companies.byId[other]) do
			taken[jobId] = true
		end
		for _, one in at.Team or {} do
			taken[one.Job], busy[one.From] = true, true
		end
	end
	local out, last = {}, nil
	for _, extra in EXTRAS[company.Kind] or {} do
		local from = {}
		for _, npcId in if extra.level <= me.level and not taken[extra.jobId] then extra.from else {} do
			local npc = (NPCs :: any)[npcId]
			if not busy[npcId] and me.level >= npc.levelRequired and me.stars >= npc.starsRequired then
				table.insert(from, npcId)
			end
		end
		if #from > 0 then
			table.insert(out, { jobId = extra.jobId, level = extra.level, from = from })
			last = if extra.jobId == company.Team.People[person].Last then #out else last
		end
	end
	if last and #out > 1 then
		table.remove(out, last)
	end
	return out
end

-- A stop of its visit has begun to be headed to. With the visit's first, each employee gets a job of their own, saved
-- with it: leaving and coming back never brings a better one. `roll(n)`: any number from 1 to n.
function CompanyRules.started(data: any, id: string, now: number, me: Standing, roll: (n: number) -> number)
	local company = CompanyRules.find(data, now)
	local at = if company then company.Contracts[id] else nil
	if not company or not at or at.Started then
		return
	end
	at.Started = true
	for _, person in staff(company.Team) do
		local extras = extrasFor(company, me, id, person)
		if #extras > 0 then
			local extra = extras[roll(#extras)]
			local team = at.Team or {}
			team[person] = { Job = extra.jobId, From = extra.from[roll(#extra.from)] }
			at.Team = team
		end
	end
end

-- The rest of a visit isn't wanted: it counts as used.
function CompanyRules.skip(data: any, id: string?, now: number): (boolean, string?, number?)
	local company = CompanyRules.find(data, now) :: Company
	local at = company.Contracts[id or ""]
	if not at then
		return false, "NoContract"
	elseif not at.Started then
		return false, "NotBegun"
	end
	visitOver(company, id :: string, false)
	return true
end

function CompanyRules.stop(data: any, id: string?, now: number): (boolean, string?, number?)
	local company = CompanyRules.find(data, now) :: Company
	local at = company.Contracts[id or ""]
	if not at then
		return false, "NoContract"
	elseif at.Started then
		company.Wait = Companies.BETWEEN
	end
	company.Contracts[id :: string] = nil
	company.Ended[id :: string] = (company.Ended[id :: string] or 0) + 1
	return true
end

----------------------------------------------------------------------------------------------------
-- A finished job
----------------------------------------------------------------------------------------------------

export type Finished = {
	jobId: string,
	npcId: string,
	pay: number, -- without the tip
	visit: string?, -- the contract this was a stop of
	part: boolean?, -- a stop of a whole property, and not its last: the wait doesn't count it
}
-- What an employee finished, and what came of it.
export type Helped = {
	person: string,
	name: string,
	jobId: string,
	npcId: string,
	pay: number, -- the job's own
	wage: number, -- their part of it
	kept: number, -- and the company's: the player's cash
	xp: number, -- all of the job's, for the player
}
export type Noted = {
	booked: boolean, -- it's in the books
	visit: string?, -- the contract it was a stop of
	last: boolean?, -- its visit's last stop
	finished: boolean?, -- and the contract's
	pay: number?, -- then: all three visits', without tips
	team: { Helped }?, -- the employees' jobs, done and paid with the visit's last stop
}

-- Will this job go into the company's books? One of the company's kind does, and every stop of a visit.
local function goesIn(company: Company, jobId: string, visit: string?): boolean
	return (visit ~= nil and company.Contracts[visit] ~= nil) or Companies.kindOf(jobId) == company.Kind
end
function CompanyRules.isBooked(data: any, jobId: string, visit: string?, now: number): boolean
	local company = CompanyRules.find(data, now)
	return company ~= nil and goesIn(company, jobId, visit)
end

-- What a contract pays in all, by its jobs' own pay.
function CompanyRules.payOf(contract: Companies.Contract): number
	local pay = 0
	for n = 1, Companies.VISITS do
		for _, stop in Companies.visit(contract, n).stops do
			pay += (Jobs :: any)[stop.jobId].pay
		end
	end
	return pay
end

-- The employees' jobs, if `jobId` is the last stop that's left of this visit: they're done with it, never before.
local function helpedWith(company: Company, contract: Companies.Contract, jobId: string): { Helped }
	local at, out = company.Contracts[contract.id], {}
	local left = CompanyRules.left(contract, at)
	if #left ~= 1 or left[1].jobId ~= jobId then
		return out
	end
	for _, person in staff(company.Team) do
		local one = if at.Team then at.Team[person] else nil
		if one then
			local job = (Jobs :: any)[one.Job]
			local wage, kept = Economy.splitPay(job.pay)
			table.insert(out, {
				person = person,
				name = Companies.personById[person].name,
				jobId = one.Job,
				npcId = one.From,
				pay = job.pay,
				wage = wage,
				kept = kept,
				xp = job.xp,
			})
		end
	end
	return out
end

-- The XP the employees bring with this stop, before it's given: for the level the reward shows.
function CompanyRules.teamXp(data: any, id: string, jobId: string, now: number): number
	local company, contract, xp = CompanyRules.find(data, now), Companies.byId[id], 0
	for _, one in
		if company and contract and company.Contracts[id] then helpedWith(company, contract, jobId) else {}
	do
		xp += one.xp
	end
	return xp
end

-- A job in the books and on the wall: the player's own, or an employee's (`By`, with their wage).
local function book(company: Company, line: Line)
	local books = company.Books
	for _, sums in { books :: any, books.Week :: any } do
		sums.Jobs += 1
		sums.In += line.In
		sums.Wages += line.Wages
	end
	table.insert(books.Lines, 1, line)
	books.Lines[Companies.LINES + 1] = nil
	company.Served[line.From] = (company.Served[line.From] or 0) + 1
end

-- A job has been finished and paid: in the same save update, its stop is marked done, the books and the wall go up,
-- and the wait goes down. nil: they have no company (or one this server doesn't know).
--
-- With a visit's last stop the employees' jobs are done too: the company's part of their pay and all of their XP
-- (Julie, 2027-01-01) go to the player here, and the visit and those jobs are over in the same update. So nothing
-- that's left, quit, put aside or come back to can bring either of them twice. It's never skill, stars, tips, a
-- weekly goal, a job count or lifetime earnings: those are the player's own work.
function CompanyRules.jobDone(data: any, job: Finished, now: number): Noted?
	local company = CompanyRules.find(data, now)
	if not company then
		return nil
	end
	local contract = if job.visit then Companies.byId[job.visit] else nil
	local at = if contract then company.Contracts[contract.id] else nil
	local mine = false
	for _, stop in if contract and at then CompanyRules.left(contract, at) else {} do
		mine = mine or stop.jobId == job.jobId
	end
	-- (worked out before anything is written, so a mistake here can't leave half of it in the save)
	local helped = if mine and contract then helpedWith(company, contract, job.jobId) else {}
	local noted: Noted = { booked = goesIn(company, job.jobId, job.visit) }
	if noted.booked then
		book(company, { At = now, Job = job.jobId, From = job.npcId, In = job.pay, Wages = 0 })
	end
	if mine and contract and at then
		at.Started = true
		at.Done[job.jobId] = true
		noted.visit = contract.id
		noted.last = #CompanyRules.left(contract, at) == 0
		if noted.last then
			for _, one in helped do
				data.Cash += one.kept
				data.TotalXP += one.xp
				book(company, {
					At = now,
					Job = one.jobId,
					From = one.npcId,
					In = one.pay,
					Wages = one.wage,
					By = one.person,
				})
				local person = company.Team.People[one.person]
				person.Stops += 1
				person.Earned += one.kept
				person.Last = one.jobId
			end
			noted.team = if #helped > 0 then helped else nil
			company.Books.Visits += 1
			noted.finished = visitOver(company, contract.id, true)
			noted.pay = if noted.finished then CompanyRules.payOf(contract) else nil
		end
	elseif not job.visit and not job.part and company.Wait > 0 then
		company.Wait -= 1
	end
	return noted
end

----------------------------------------------------------------------------------------------------
-- Mr. Langford's call
----------------------------------------------------------------------------------------------------

-- Should he call about a company now? Once, and a call nobody answered once more on another day; any answer ends it.
function CompanyRules.callDue(data: any, me: Standing, now: number): boolean
	local saved, newer = CompanyRules.of(data, now)
	local invite = saved.Invite
	return not newer
		and saved.Open == ""
		and me.level >= Companies.LEVEL
		and invite.Answer == ""
		and (
			invite.Rings == 0 or (invite.Rings == 1 and math.floor(now / DAY) ~= math.floor(invite.At / DAY))
		)
end

function CompanyRules.rang(data: any, now: number)
	local invite = CompanyRules.of(data, now).Invite
	invite.Rings += 1
	invite.At = now
end

function CompanyRules.answer(data: any, answer: string, now: number)
	CompanyRules.of(data, now).Invite.Answer = answer
end

----------------------------------------------------------------------------------------------------
-- What the phone shows
----------------------------------------------------------------------------------------------------

local function stopsOf(visit: Companies.Visit, done: { [string]: boolean }?): ({ any }, number, number)
	local out, pay, left = {}, 0, 0
	for _, stop in visit.stops do
		local job = (Jobs :: any)[stop.jobId]
		pay += job.pay
		left += if done and done[stop.jobId] then 0 else job.pay
		table.insert(out, {
			jobId = stop.jobId,
			name = stop.name,
			pay = job.pay,
			xp = job.xp,
			done = if done then done[stop.jobId] == true else nil,
		})
	end
	return out, pay, left
end

-- A stop that's on, for the job card and the reward: as a whole property's (JobService Stops.info).
function CompanyRules.stopInfo(data: any, id: string, jobId: string, now: number): any
	local contract = Companies.byId[id]
	local company = CompanyRules.find(data, now)
	local at: Signed = if company and company.Contracts[id]
		then company.Contracts[id]
		else { At = 0, Visit = 1, Started = true, Done = {} }
	local visit = Companies.visit(contract, at.Visit)
	local stops, pay = stopsOf(visit, at.Done)
	local name, done = jobId, 0
	for _, stop in stops do
		name = if stop.jobId == jobId then stop.name else name
		done += if stop.done then 1 else 0
	end
	return {
		id = id,
		name = visit.name or contract.name,
		stop = name,
		at = math.min(done + 1, #stops),
		of = #stops,
		total = pay,
	}
end

local function sumsOf(books: any): any
	return {
		jobs = books.Jobs,
		visits = books.Visits,
		came = books.In,
		wages = books.Wages,
		kept = books.In - books.Wages,
	}
end

-- All the pages need (GetCompany). `name`: the company's, as it may be shown; `follows`: the contract whose next stop
-- comes by itself in a moment; `places`: where the desks and the unit are.
export type Around = { name: string?, follows: string?, places: any }
function CompanyRules.view(data: any, me: Standing, around: Around, now: number): any
	local company, newer = CompanyRules.find(data, now)
	local kinds, ready = {}, {}
	-- a kind is at the desk only with something to sign: now, or for one that comes later, at its level. Theirs always
	-- is (the pages take its name from here).
	for _, kind in Companies.KINDS do
		local later = kind.level > me.level
		local first =
			firstWith(company, kind.id, if later then { level = kind.level, stars = math.huge } else me)
		local theirs = company ~= nil and company.Kind == kind.id
		if first or theirs then
			first = first or Companies.first(kind.id, me.level)
			table.insert(kinds, {
				id = kind.id,
				name = kind.name,
				level = kind.level,
				jobs = CompanyRules.jobsDone(data, kind.id),
				need = Companies.JOBS_FIRST,
				first = if first then first.npcId else "",
				firstName = if first then first.name else "",
			})
		end
	end
	for _, one in Companies.READY do
		table.insert(ready, { id = one.id, name = one.name, kind = one.kind })
	end
	local view: any = {
		open = true,
		level = me.level,
		cash = data.Cash,
		prices = { register = Companies.PRICES.register, unit = Companies.PRICES.unit },
		kinds = kinds,
		ready = ready,
		invite = if newer then nil else { answer = data.Companies.Invite.Answer },
		places = around.places,
	}
	if newer then
		view.company = { id = ONE, unknown = true }
		return view
	elseif not company then
		return view
	end
	local contracts, finished, offers, wall, lines = {}, {}, {}, {}, {}
	for _, contract in Companies.CONTRACTS do
		local at = company.Contracts[contract.id]
		if at then
			local visit = Companies.visit(contract, at.Visit)
			local stops, pay, left = stopsOf(visit, at.Done)
			table.insert(contracts, {
				id = contract.id,
				name = contract.name,
				npcId = contract.npcId,
				visit = at.Visit,
				of = Companies.VISITS,
				visitName = visit.name,
				begun = at.Started,
				next = if around.follows == contract.id then true else nil,
				stops = stops,
				pay = pay,
				left = left,
			})
		end
		if company.Finished[contract.id] then
			table.insert(finished, {
				id = contract.id,
				name = contract.name,
				npcId = contract.npcId,
				times = company.Finished[contract.id],
			})
		end
	end
	for _, contract in CompanyRules.offers(company, me) do
		local visits = {}
		for n = 1, Companies.VISITS do
			local visit = Companies.visit(contract, n)
			local stops, pay = stopsOf(visit)
			table.insert(visits, { name = visit.name, stops = stops, pay = pay })
		end
		table.insert(offers, {
			id = contract.id,
			name = contract.name,
			npcId = contract.npcId,
			line = contract.line,
			visits = visits,
			pay = CompanyRules.payOf(contract),
		})
	end
	for npcId, jobs in company.Served do
		if (NPCs :: any)[npcId] then
			table.insert(wall, { npcId = npcId, jobs = jobs })
		end
	end
	table.sort(wall, function(a, b)
		return if a.jobs == b.jobs then a.npcId < b.npcId else a.jobs > b.jobs
	end)
	for _, line in company.Books.Lines do
		local job = (Jobs :: any)[line.Job]
		if job and (NPCs :: any)[line.From] then
			table.insert(lines, {
				at = line.At,
				name = job.displayName,
				npcId = line.From,
				came = line.In,
				wages = line.Wages,
			})
		end
	end
	local unit = if company.Unit then Companies.unitById[company.Unit.Id] else nil
	view.company = {
		id = ONE,
		kind = company.Kind,
		name = around.name or Companies.kindById[company.Kind].name,
		since = company.At,
		unit = if unit then { id = unit.id, name = unit.name, street = unit.street } else nil,
		wait = company.Wait,
		contracts = contracts,
		offers = offers,
		finished = finished,
		books = { week = sumsOf(company.Books.Week), all = sumsOf(company.Books), lines = lines },
		wall = wall,
	}
	return view
end

return CompanyRules
