-- (Level 17, off; docs/business/COMPANY_STEP_1.md) A player's own company: registering it at the Enterprise Center,
-- its name, its unit, its contracts and their visits. What there is to choose is Config/Companies, the rules and
-- what's saved Util/CompanyRules. This service takes the phone's request, runs one step inside one save update,
-- writes the Wallet's lines and tells the phone (docs/business/COMPANY_PAGES_PHONE.md). A stop is worked, paid and
-- quit as any job (JobService), which marks it done, with the books, in the same save update as its counts.
--
-- All of it is behind Levels.COMPANIES: while that's off, GetCompany answers "not open", every request is
-- refused, no call or job is any different, and nothing here reads or changes a save.
--
-- The client sends ids, the price it showed and a typed name. Every price, level, count and offer is worked out
-- again here. Companies are bought with the game's cash only. A typed name is never shown to anybody, its owner
-- included, before Roblox's filter has let it through on this visit: not when it's typed, and not when it comes
-- back out of the save.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Companies = require(ReplicatedStorage.Shared.Config.Companies)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local CompanyRules = require(ReplicatedStorage.Shared.Util.CompanyRules)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Metrics = require(ReplicatedStorage.Shared.Util.Metrics)
local PropertyRules = require(ReplicatedStorage.Shared.Util.PropertyRules)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local AchievementService = require(script.Parent.AchievementService)
local CallService = require(script.Parent.CallService)
local ContactService = require(script.Parent.ContactService)
local DrivingService = require(script.Parent.DrivingService)
local EconomyService = require(script.Parent.EconomyService)
local JobService = require(script.Parent.JobService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)
local VehicleService = require(script.Parent.VehicleService)

export type Result = { ok: boolean, reason: string?, message: string?, [string]: any }

local CompanyService = {}

local random = Random.new()

-- What's known of a player only while they're here.
type Session = {
	passed: { [string]: boolean }, -- typed names Roblox's filter has answered about: may it be shown?
	askedAt: number?, -- os.clock() when it was last asked about one they typed
	running: boolean, -- a step of theirs is under way
	ringing: { heard: boolean }?, -- Mr. Langford's call, being made now
	missed: boolean?, -- his last call never got through: the next job call goes first
	follows: string?, -- the contract whose next stop comes by itself in a moment
	done: CompanyRules.Noted?, -- what the stop just finished did, until the phone is told
}
local sessions: { [Player]: Session } = {}
local function sessionOf(player: Player): Session
	local session = sessions[player]
	if not session then
		session = { passed = {}, running = false }
		if player.Parent == Players then
			sessions[player] = session -- (nothing's kept for somebody who's leaving)
		end
	end
	return session
end

-- The desks' and the units' service points, once found in the world (Config/Companies DESKS and UNITS).
local desks: { [string]: BasePart } = {}
local doors: { [string]: BasePart } = {}

local TAKEN = "Somebody's working at every stop that's left. Try again in a few minutes"
local MESSAGES = {
	Closed = "Companies aren't open yet",
	NotLoaded = "Your save is still loading",
	Busy = "One moment",
	Unknown = "That didn't work. Please try again",
	Company = "Register your company first, at the Enterprise Center",
	Newer = "Your company is safe. Try again later",
	-- a name
	Short = `A little longer, please: {Companies.NAME.shortest} letters at least`,
	Long = `{Companies.NAME.longest} letters at the most`,
	Letters = "Letters, numbers, spaces and & ' - . only",
	NoFilter = "Names can't be checked right now. Pick a ready one, and change it later for free",
	Name = "That name can't be used. Try another",
	-- paying
	Owned = "You already have a company",
	HaveUnit = "You already have a unit",
	Changed = "The price has changed. Please have another look",
	-- contracts
	Signed = "You've signed this one",
	Full = "Finish the contract you have first",
	NotOffered = "That contract isn't open right now",
	NoContract = "Sign a contract first",
	NotBegun = "This visit hasn't started",
	Visit = "Finish this visit first", -- (another contract's is under way)
	OnJob = "Finish this job first",
	Paused = "That can wait until you're done here",
	Ringing = "Answer your call first",
	Taken = TAKEN,
	Contract = "Between contracts only: finish or end yours first",
}
local function refuse(reason: string, message: string?): Result
	return { ok = false, reason = reason, message = message or MESSAGES[reason] or MESSAGES.Unknown }
end

local AT_THE_DESK = "Come to the registration desk at the Enterprise Center"
-- The reasons with a number or a place in their words.
local function refuseWith(reason: string?, n: number?, kind: string?): Result
	if reason == "Level" or reason == "Kind" then
		return refuse(reason :: string, `Opens at Level {n}`)
	elseif reason == "Jobs" then
		local name = string.lower(Companies.kindById[kind :: string].name)
		return refuse("Jobs", `{n} more {name} {if n == 1 then "job" else "jobs"} first`)
	elseif reason == "Funds" then
		return refuse("Funds", `You need {Format.cash(n :: number)} more`)
	elseif reason == "Wait" then
		return refuse("Wait", `Ready after {n} more {if n == 1 then "job" else "jobs"}`)
	end
	return refuse(reason or "Unknown")
end

local function standingOf(player: Player): CompanyRules.Standing
	return { level = ProgressionService.getLevel(player), stars = ReputationService.getStars(player) }
end

-- The company of a player whose save is loaded, if this server knows all of it.
local function companyOf(player: Player): CompanyRules.Company?
	local data = PlayerDataService.get(player)
	return if data then (CompanyRules.find(data, os.time())) else nil
end

----------------------------------------------------------------------------------------------------
-- Names
----------------------------------------------------------------------------------------------------

local function passedFor(player: Player): (name: string) -> boolean
	local passed = sessionOf(player).passed
	return function(name: string): boolean
		return passed[name] == true
	end
end

-- Asks Roblox's filter, for a name others can see (a sign). Waits for the answer. nil: it can't be reached. One that
-- comes back changed is refused, never shown with "####" in it.
local function filter(player: Player, name: string): boolean?
	local ok, shown = pcall(function()
		return TextService:FilterStringAsync(name, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	if not ok or type(shown) ~= "string" then
		return nil
	end
	return shown == name
end

-- The company's name as it may be shown: its kind's, until the filter has let the saved one through.
local function nameOf(player: Player): string?
	local company = companyOf(player)
	return if company then CompanyRules.shownName(company, passedFor(player)) else nil
end

----------------------------------------------------------------------------------------------------
-- What the phone is told
----------------------------------------------------------------------------------------------------

local function placeAt(part: BasePart?, name: string): any
	local at = if part then part.Position else nil
	return if at then { name = name, at = { at.X, at.Y, at.Z }, radius = Companies.REACH } else nil
end

-- Their own unit's door; without one, a door nobody else here has, or the first of those with the fewest.
local function unitPlace(player: Player, company: CompanyRules.Company?): any
	local mine = if company and company.Unit then company.Unit.Id else nil
	if not mine then
		local owners: { [string]: number } = {}
		for _, other in Players:GetPlayers() do
			local theirs = if other ~= player then companyOf(other) else nil
			if theirs and theirs.Unit then
				owners[theirs.Unit.Id] = (owners[theirs.Unit.Id] or 0) + 1
			end
		end
		for _, unit in Companies.UNITS do
			if doors[unit.id] and (not mine or (owners[unit.id] or 0) < (owners[mine] or 0)) then
				mine = unit.id
			end
		end
	end
	local unit = Companies.unitById[mine or ""]
	return if unit
		then placeAt(doors[unit.id], if company and company.Unit then unit.name else unit.street)
		else nil
end

-- How things stand: what every page needs.
function CompanyService.view(player: Player): any
	if not Companies.open() then
		return { open = false }
	end
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local now = os.time()
	local company = CompanyRules.find(data, now)
	return CompanyRules.view(data, standingOf(player), {
		name = nameOf(player),
		follows = sessionOf(player).follows,
		places = {
			desk = placeAt(desks.Registration, Companies.CENTER),
			contracts = placeAt(desks.Contracts, Companies.CENTER),
			unit = unitPlace(player, company),
		},
	}, now)
end

local function send(player: Player, why: string, extra: any?)
	local view = CompanyService.view(player)
	if view and view.open then
		Net.event("CompanyUpdate"):FireClient(player, why, view, extra)
	end
end

----------------------------------------------------------------------------------------------------
-- A visit
----------------------------------------------------------------------------------------------------

-- Among these stops, the nearest to the player that's free now. One that should wait for another (the leaves come
-- off a walk before it's washed) does, while that one's free too.
local function nearestFree(
	player: Player,
	contract: Companies.Contract,
	stops: { Companies.Stop }
): Calls.Offer?
	local free: { [string]: string } = {}
	for _, stop in stops do
		local siteId = JobService.siteFor(contract.npcId, stop.jobId, player)
		if siteId and JobService.isFree(siteId, player) then
			free[stop.jobId] = siteId
		end
	end
	local before = contract.before or {}
	local best: Calls.Offer?, near = nil, math.huge
	for _, stop in stops do
		local siteId, first = free[stop.jobId], before[stop.jobId]
		if siteId and not (first and free[first]) then
			local away = JobService.distanceTo(player, siteId)
			if not best or away < near then
				best, near = { jobId = stop.jobId, npcId = contract.npcId, siteId = siteId }, away
			end
		end
	end
	return best
end

-- Starts the nearest stop that's free of a contract's visit. If somebody's at every one that's left, the visit stays
-- as it was, and the result says so.
local function goOn(player: Player, id: string): Result
	sessionOf(player).follows = nil
	local company = companyOf(player)
	local at = if company then company.Contracts[id] else nil
	local contract = Companies.byId[id]
	if not at or not contract then
		return refuse("NoContract")
	end
	local offer = nearestFree(player, contract, CompanyRules.left(contract, at))
	if not offer or not CallService.take(player, offer, id) then
		return refuse("Taken")
	end
	PlayerDataService.update(player, function(data)
		CompanyRules.started(data, id, os.time(), standingOf(player), function(n: number): number
			return random:NextInteger(1, n)
		end)
	end)
	return { ok = true }
end

-- Is the player headed to a stop of this contract (or of any), or is one about to follow? Not yet at work on it.
local function onTheWay(player: Player, id: string?): boolean
	local follows, active = sessionOf(player).follows, CallService.getActive(player)
	local visit = follows or (if active and JobService.between(player) then active.visit else nil)
	return visit ~= nil and (id == nil or visit == id)
end

local hooks: CallService.VisitHooks = {
	ended = function(player: Player, call: Calls.CallInfo, finished: boolean): number?
		local session, id = sessionOf(player), call.visit :: string
		local done = session.done
		session.done = nil
		if done and done.finished then
			local contract = Companies.byId[id]
			task.defer(
				send,
				player,
				"Finished",
				{ name = contract.name, npcId = contract.npcId, pay = done.pay }
			)
		else
			task.defer(send, player, "Stop")
		end
		local company = companyOf(player)
		local at = if company then company.Contracts[id] else nil
		-- (the visit's last stop: the next visit is another day's, and ordinary calls carry on)
		if finished and at and at.Started then
			session.follows = id
			return Companies.NEXT_STOP_SECONDS
		end
		return nil
	end,
	goOn = function(player: Player): boolean
		local id = sessionOf(player).follows
		if not id then
			return false
		end
		-- (nobody asked: a notice says why nothing follows; the phone shows the answer to its own button)
		local result = goOn(player, id)
		if result.reason == "Taken" then
			JobService.tell(player, TAKEN)
		end
		task.defer(send, player, "Stop")
		return result.ok
	end,
	changed = function(player: Player)
		sessionOf(player).follows = nil
		task.defer(send, player, "Stop")
	end,
	signed = function(player: Player): { [string]: boolean }
		local data = PlayerDataService.get(player)
		return if data then CompanyRules.signedJobs(data, os.time()) else {}
	end,
	greeting = function(player: Player, npcId: string, jobId: string): string?
		local company = companyOf(player)
		if
			not company
			or Companies.kindOf(jobId) ~= company.Kind
			or (company.Ready == "" and not passedFor(player)(company.Name))
			or ContactService.history(player, npcId).jobsDone < Companies.GREETING_JOBS
			or random:NextNumber() >= Companies.GREETING_SHARE
		then
			return nil
		end
		local words = {
			company = nameOf(player) :: string,
			customer = NPCs[npcId].displayName,
		}
		return (
			string.gsub(
				Companies.GREETINGS[random:NextInteger(1, #Companies.GREETINGS)],
				"{(%a+)}",
				function(word)
					return words[word] -- (nil: what they need stays for Dialogue to fill in)
				end
			)
		)
	end,
}

-- A job is finished and paid, and the save has it all (JobService.complete).
local function onCompleted(player: Player, info: { jobId: string, company: CompanyRules.Noted? })
	local noted = info.company
	if not noted then
		return
	elseif not noted.visit then
		task.defer(send, player, "Books")
		return
	end
	sessionOf(player).done = noted -- (told once the job has ended: `ended`)
	if noted.last then
		MetricsService.event(
			player,
			if noted.finished then Metrics.EVENTS.CompanyFinished else Metrics.EVENTS.CompanyVisit,
			1,
			noted.visit
		)
	end
end

----------------------------------------------------------------------------------------------------
-- Mr. Langford's call
----------------------------------------------------------------------------------------------------

local function endCall(player: Player)
	local session = sessionOf(player)
	if session.ringing then
		session.ringing = nil
		send(player, "Call", nil)
	end
end

-- He calls about starting a company, if it's time (CompanyRules.callDue). CallService asks when a job call is about to
-- ring; returns how long job calls wait for his. Like Mr. Lockwood's (HomeBuyingService): not at the wheel or on a
-- bike, not with a level-up card waiting, and it counts as rung only once the phone says it's on the screen
-- ("Heard"); one nobody heard is tried again after the next job call.
function CompanyService.callIfDue(player: Player): number?
	local data: any = PlayerDataService.get(player)
	local session = sessionOf(player)
	if not data or session.ringing or (type(data.Unlocks) == "table" and data.Unlocks.Pending) then
		return nil
	elseif DrivingService.isSeated(player) or VehicleService.isRiding(player) then
		return nil
	elseif not CompanyRules.callDue(data, standingOf(player), os.time()) then
		return nil
	elseif session.missed then
		session.missed = nil
		return nil
	end
	local call = { heard = false }
	session.ringing = call
	send(player, "Call", { npcId = Companies.CALLER, line = Companies.CALL, seconds = Calls.RING_SECONDS })
	task.delay(Calls.RING_SECONDS, function()
		if session.ringing == call then
			session.missed = if call.heard then nil else true
			if sessions[player] == session then
				endCall(player)
			end
		end
	end)
	return Calls.RING_SECONDS + Calls.AFTER_JOB_MIN_SECONDS
end

----------------------------------------------------------------------------------------------------
-- What the phone asks for
----------------------------------------------------------------------------------------------------

local STEPS: { [string]: (player: Player, request: any) -> Result } = {}

-- Is the player where this is done: at that desk, or that unit's door?
local function near(player: Player, part: BasePart?): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return part ~= nil and root ~= nil and (root.Position - part.Position).Magnitude <= Companies.NEAR
end

local function checksAt(player: Player, part: BasePart?): CompanyRules.Checks
	return { now = os.time(), near = near(player, part), passed = passedFor(player) }
end

-- One step of the rules, in one save update. `paid`: the Wallet's line for it, if it costs something.
local function change(
	player: Player,
	step: (data: any) -> (boolean, string?, number?),
	paid: { price: number, line: string, what: string }?
): (boolean, string?, number?)
	local ok, reason, n = false, "NotLoaded" :: string?, nil :: number?
	PlayerDataService.update(player, function(data)
		ok, reason, n = step(data)
		if ok and paid then
			-- (never earnings, and never part of lifetime earnings)
			EconomyService.logTransaction(data, -paid.price, paid.line, "Company", paid.what)
		end
	end)
	if ok and paid then
		EconomyService.sendHistory(player)
		MetricsService.cashOut(player, paid.price, paid.what, "Company")
	end
	return ok, reason, n
end

-- His call: it's on the screen ("Heard"), "NotNow", or "Show": they're on their way. Any answer ends it for good.
function STEPS.Answer(player: Player, request: any): Result
	local answer = request.answer
	local session = sessionOf(player)
	local call = session.ringing
	if answer ~= "Heard" and answer ~= "NotNow" and answer ~= "Show" then
		return refuse("Unknown")
	end
	if call and not call.heard then
		call.heard = PlayerDataService.update(player, function(data)
			CompanyRules.rang(data, os.time())
		end)
	end
	if answer == "Heard" then
		return { ok = true }
	end
	PlayerDataService.update(player, function(data)
		CompanyRules.answer(data, answer, os.time())
	end)
	endCall(player)
	if answer == "Show" then
		CallService.hold(player, Companies.WAY_WAIT)
	end
	return { ok = true }
end

-- A typed name: the game's own rules first, then Roblox's filter, asked once when the player has sent it. Roblox
-- asks for one a minute at the most; a name it has already answered about isn't asked again.
function STEPS.CheckName(player: Player, request: any): Result
	if not request.name then
		return refuse("Unknown")
	end
	local session = sessionOf(player)
	local name = CompanyRules.cleanName(request.name)
	local problem = CompanyRules.nameProblem(name)
	if problem then
		return refuse(problem)
	elseif session.passed[name] ~= nil then
		return if session.passed[name] then { ok = true } else refuse("Name")
	end
	local wait = if session.askedAt then session.askedAt + Companies.NAME_SECONDS - os.clock() else 0
	if wait > 0 then
		local seconds = math.ceil(wait)
		return refuse(
			"Soon",
			`You can check another name in {seconds} {if seconds == 1 then "second" else "seconds"}, or pick a ready one`
		)
	end
	session.askedAt = os.clock()
	local passes = filter(player, name)
	if passes == nil then
		return refuse("NoFilter")
	end
	session.passed[name] = passes
	return if passes then { ok = true } else refuse("Name")
end

function STEPS.Register(player: Player, request: any): Result
	local price = Companies.PRICES.register
	local checks = checksAt(player, desks.Registration)
	local ok, reason, n = change(player, function(data)
		return CompanyRules.register(data, standingOf(player), request, checks)
	end, { price = price, line = "Company: registration", what = "Registration" })
	if not ok then
		return if reason == "NotHere"
			then refuse("NotHere", AT_THE_DESK)
			else refuseWith(reason, n, request.kind)
	end
	MetricsService.event(
		player,
		Metrics.EVENTS.CompanyRegistered,
		1,
		request.kind,
		if request.ready then "Ready name" else "Own name",
		Metrics.levelField(ProgressionService.getLevel(player))
	)
	endCall(player)
	AchievementService.check(player)
	send(player, "Registered")
	return { ok = true }
end

function STEPS.Unit(player: Player, request: any): Result
	local checks = checksAt(player, doors[request.unit or ""])
	local ok, reason, n = change(player, function(data)
		return CompanyRules.buyUnit(data, request, checks)
	end, { price = Companies.PRICES.unit, line = "Company: the unit", what = "Unit" })
	if not ok then
		return if reason == "NotHere"
			then refuse("NotHere", "Come to the unit's door")
			else refuseWith(reason, n)
	end
	return { ok = true }
end

function STEPS.Sign(player: Player, request: any): Result
	local ok, reason = change(player, function(data)
		return CompanyRules.sign(data, standingOf(player), request.contract, os.time())
	end)
	if not ok then
		return refuseWith(reason)
	end
	ContactService.introduce(player, Companies.byId[request.contract].npcId)
	MetricsService.event(player, Metrics.EVENTS.CompanySigned, 1, request.contract)
	return { ok = true }
end

-- A visit, or the rest of one.
function STEPS.Start(player: Player, request: any): Result
	local company = companyOf(player) :: CompanyRules.Company
	local id = request.contract
	local ok, reason, n = CompanyRules.mayStart(company, id)
	if not ok then
		return refuseWith(reason, n)
	elseif CallService.goesOn(player) then
		return refuse("OnJob")
	end
	local property, waiting = PropertyRules.current(PlayerDataService.get(player))
	for _, stop in if property then CompanyRules.left(Companies.byId[id], company.Contracts[id]) else {} do
		if table.find(waiting, stop.jobId) then
			return refuse("Property", `Finish {(property :: any).name} first, or give up the rest`)
		end
	end
	if CallService.isPaused(player) then
		return refuse("Paused")
	elseif sessionOf(player).ringing or not CallService.isFree(player) then
		return refuse("Ringing")
	end
	return goOn(player, id)
end

-- "Carry on later": free, until the next stop's work begins. The visit stays begun.
function STEPS.Later(player: Player): Result
	if JobService.onJob(player) then
		return refuse("OnJob")
	elseif onTheWay(player) then
		CallService.stopHere(player)
	end
	return { ok = true }
end

-- The rest of a visit, or of the contract, isn't wanted any more: free, and never in the middle of a stop.
local function leaves(
	rule: (data: any, id: string?, now: number) -> (boolean, string?, number?),
	what: string
)
	return function(player: Player, request: any): Result
		local id = request.contract
		local company = companyOf(player) :: CompanyRules.Company
		local at = company.Contracts[id or ""]
		if at and (at.Started or what == "Ended") and JobService.onJob(player) then
			return refuse("OnJob")
		end
		local ok, reason, n = change(player, function(data)
			return rule(data, id, os.time())
		end)
		if not ok then
			return refuseWith(reason, n)
		end
		if onTheWay(player, id) then
			CallService.stopHere(player)
		end
		MetricsService.event(player, Metrics.EVENTS.CompanyLeft, 1, id, what)
		return { ok = true }
	end
end
STEPS.Skip = leaves(CompanyRules.skip, "Skipped")
STEPS.End = leaves(CompanyRules.stop, "Ended")

function STEPS.Rename(player: Player, request: any): Result
	local checks = checksAt(player, nil)
	local ok, reason = change(player, function(data)
		return CompanyRules.rename(data, request, checks)
	end)
	if not ok then
		return if reason == "Same" then refuse("Same", "That's its name already") else refuseWith(reason)
	end
	EconomyService.sendHistory(player) -- (its older lines show the new name)
	return { ok = true }
end

function STEPS.Kind(player: Player, request: any): Result
	local checks = checksAt(player, desks.Registration)
	local ok, reason, n = change(player, function(data)
		return CompanyRules.changeKind(data, standingOf(player), request.kind, checks)
	end)
	if not ok then
		if reason == "Same" then
			return refuse("Same", "That's its kind already")
		end
		return if reason == "NotHere"
			then refuse("NotHere", AT_THE_DESK)
			else refuseWith(reason, n, request.kind)
	end
	return { ok = true }
end

-- What each request may carry, and how long a word may be. Anything else is dropped, so the steps never see a value of
-- the wrong kind. (A typed name may be far too long: that has an answer of its own.)
local WORDS = { kind = 64, ready = 64, unit = 64, contract = 64, answer = 64, name = 400 }

-- The request as the steps may read it, or nil if it's broken.
function CompanyService.read(raw: unknown): any
	if raw == nil then
		return {}
	elseif type(raw) ~= "table" then
		return nil
	end
	local out: any = {}
	for word, longest in WORDS do
		local v = (raw :: any)[word]
		if v ~= nil then
			if type(v) ~= "string" or #v > longest then
				return nil
			end
			out[word] = v
		end
	end
	local price = (raw :: any).price
	if price ~= nil and type(price) ~= "number" then
		return nil
	end
	out.price = price
	return out
end

-- The steps for somebody who has no company yet.
local BEFORE = { Answer = true, CheckName = true, Register = true }

-- One step at a time for each player (`tooMany`: they're tapping too fast). The answer always brings how things stand.
function CompanyService.act(player: Player, action: unknown, raw: unknown, tooMany: boolean?): Result
	if not Companies.open() then
		return refuse("Closed")
	end
	local data = PlayerDataService.get(player)
	if not data then
		return refuse("NotLoaded")
	end
	local session = sessionOf(player)
	local step = if type(action) == "string" then STEPS[action] else nil
	local request = CompanyService.read(raw)
	local company, newer = CompanyRules.find(data, os.time())
	local result: Result
	if tooMany or session.running then
		result = refuse("Busy")
	elseif not step or not request then
		result = refuse("Unknown")
	elseif newer then
		result = refuse("Newer")
	elseif not company and not BEFORE[action :: string] then
		result = refuse("Company")
	else
		session.running = true
		local ok, answer = pcall(step, player, request)
		session.running = false
		if not ok then
			warn(`[CompanyService] {action}: {answer}`)
		end
		result = if ok then answer else refuse("Unknown")
	end
	result.view = CompanyService.view(player)
	return result
end

----------------------------------------------------------------------------------------------------
-- The desks and the doors
----------------------------------------------------------------------------------------------------

-- Somebody uses the button at a desk, or at a unit's door.
local function openDesk(player: Player, desk: string, unit: any?)
	local part = if unit then doors[unit.id] else desks[desk]
	if not PlayerDataService.get(player) then
		return
	end
	local at = part.Position
	local card: any = { desk = desk, unit = unit, at = { at.X, at.Y, at.Z }, near = Companies.NEAR }
	if ProgressionService.getLevel(player) < Companies.LEVEL then
		card.says = `Opens at Level {Companies.LEVEL}`
	else
		endCall(player)
		CallService.hold(player, Companies.CARD_WAIT)
	end
	send(player, "Desk", card)
end

local function button(part: BasePart, text: string, name: string, used: (player: Player) -> ())
	local attachment = Instance.new("Attachment")
	attachment.Name = "CompanyPrompt"
	attachment.Parent = part
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = text
	prompt.ObjectText = name
	prompt.MaxActivationDistance = Companies.REACH
	prompt.RequiresLineOfSight = false
	prompt.Parent = attachment
	prompt.Triggered:Connect(used)
end

local function setUpDesks()
	for _, part in Workspace:GetDescendants() do
		if not part:IsA("BasePart") or part.Name ~= "ServicePoint" then
			continue
		end
		local place, service = part:GetAttribute("PlaceId"), part:GetAttribute("Service")
		for id, desk in Companies.DESKS do
			if desk.place == place and desk.service == service and not desks[id] then
				desks[id] = part
				button(part, desk.text, `{id} desk`, function(player)
					openDesk(player, id)
				end)
			end
		end
		local unit = if place == Companies.UNIT_PLACE then Companies.unitById[service :: any] else nil
		if unit and not doors[unit.id] then
			doors[unit.id] = part
			button(part, "Look at this unit", unit.name, function(player)
				openDesk(player, "Unit", unit)
			end)
		end
	end
end

-- The save's own name is asked about again, as Roblox wants for text that was stored; until it has passed, the
-- kind's name stands in. If the filter can't be reached it's tried again, less and less often.
local function checkSavedName(player: Player)
	local session = sessionOf(player)
	local wait = 30
	while sessions[player] == session do
		local company = companyOf(player)
		local name = if company and company.Ready == "" then company.Name else ""
		if name == "" or session.passed[name] ~= nil then
			return
		end
		local passes = filter(player, name)
		if passes ~= nil then
			session.passed[name] = passes
			if passes and sessions[player] == session then
				send(player, "State")
				EconomyService.sendHistory(player)
			end
			return
		end
		task.wait(wait)
		wait = math.min(wait * 2, 600)
	end
end

function CompanyService.Start()
	local getLimiter = RateLimiter.new(4, 1)
	local actLimiter = RateLimiter.new(6, 2)
	Net.func("GetCompany").OnServerInvoke = function(player: Player)
		return if getLimiter:allow(player) then CompanyService.view(player) else nil
	end
	Net.func("CompanyAct").OnServerInvoke = function(player: Player, action: unknown, request: unknown)
		return CompanyService.act(player, action, request, not actLimiter:allow(player))
	end
	if not Companies.open() then
		return
	end
	CallService.setVisits(hooks)
	CallService.setVisitor(CompanyService.callIfDue)
	JobService.setCompanyName(nameOf)
	JobService.onCompleted(onCompleted)
	EconomyService.setWording(function(player: Player)
		local name = nameOf(player)
		local was, now = `{Companies.WALLET}: `, if name then `Job, {name}: ` else "Job: "
		return function(reason: string): string
			return if string.sub(reason, 1, #was) == was then now .. string.sub(reason, #was + 1) else reason
		end
	end)
	setUpDesks()
	PlayerDataService.onLoaded(function(player: Player)
		sessionOf(player)
		send(player, "State")
		checkSavedName(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		sessions[player] = nil
		getLimiter:forget(player)
		actLimiter:forget(player)
		task.delay(10, function()
			sessions[player] = nil -- (and what their last job's end asked for meanwhile)
		end)
	end)
end

return CompanyService
