-- Incoming job calls (docs/DESIGN_BRIEF_RESPONSE.md section 2.6).
--
--   * First call 10 s after the player's character first spawns (from whoever has work free,
--     even for a brand-new player), or as soon as their data loads if that takes longer.
--   * A call rings for 12 s; unanswered it becomes a missed call (next call ~45 s later).
--   * Decline: no penalty, next call ~20 s later.
--   * Accept: the job becomes the player's one active assignment; no calls ring until it ends.
--     JobService runs the job; when it ends, the next call comes 5-12 s later.
--   * A missed or declined call can be called back once from Recent calls.
--   * What the customer says depends on their history with the player (Util/Dialogue): an
--     introduction, a returning customer, or a regular.
--   * Job-first: a job type is picked from the ones the player's level unlocks (the last two offered
--     less often), then a customer who wants it: their level and star requirements met and their
--     property free (JobService reserves it while ringing). See Calls.pickOffer.
--   * (Level 11, Julie 2026-12-19 late, L1) From Level 11 on, Calls.pickCall instead: the rotation
--     (this session's calls rung and finished, jobs never done), the customer balance and, at
--     Levels 11–12, her 30/70 district split with its ramp.
--   * (L2) The first Level 11 call is Mrs. Bennett's documents run (Calls.FIRST_CALL), with her
--     introduction sent first (MessageService, through CallService.setIntroducer).
--   * Quitting a job: the normal wait, longer when the player keeps quitting (Calls.gapAfterQuit).
--   * (Milestone 10.2) On a training course, about half of calls are for jobs that build its skill
--     and half are other work (Calls.focusOffers), chosen among the offers every rule allows.
--   * (Preferred Work) With no course on, a player can choose a preferred skill in the Grind Line
--     app: about half of calls lean to it in the same way (Calls.focusFor). Saved; "Any" removes it.
--   * (Level 15) Whole properties (Config/Properties, PropertyService): now and then one calls in an ordinary
--     call's place, and while one is being done the next stop follows a finished one without a call.
--   * (Level 17, off) A company's visits (Config/Companies, CompanyService) go on the same way, and never ring: the
--     player starts them. The jobs of a contract that's open don't ring for its owner meanwhile.
--   * Off duty (the switch in the Grind Line app): no calls ring. Going off duty while a call rings
--     declines it (no penalty); a job already taken carries on. Back on duty, a call comes a few
--     seconds later. Off duty lasts for the session.
--
-- Recent calls last for the session only. Timings and caller choice live in Config/Calls.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Companies = require(ReplicatedStorage.Shared.Config.Companies)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Deliveries = require(ReplicatedStorage.Shared.Config.Deliveries)
local Detailing = require(ReplicatedStorage.Shared.Config.Detailing)
local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Net = require(ReplicatedStorage.Shared.Net)
local Dialogue = require(ReplicatedStorage.Shared.Util.Dialogue)
local Qualifications = require(ReplicatedStorage.Shared.Util.Qualifications)
local QualConfig = require(ReplicatedStorage.Shared.Config.Qualifications)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local TrainingRules = require(ReplicatedStorage.Shared.Util.TrainingRules)
local ContactService = require(script.Parent.ContactService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local MetricsService = require(script.Parent.MetricsService)
local JobService = require(script.Parent.JobService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)
local CargoService = require(script.Parent.CargoService)

type CallInfo = Calls.CallInfo

type State = {
	ringing: CallInfo?,
	ringEnds: number, -- os.clock() when the ringing call is missed
	active: CallInfo?,
	recent: { CallInfo },
	nextAt: number, -- os.clock() when the next call may ring
	lastCaller: string?,
	recentJobs: { string }, -- job types offered, newest first (the last two)
	quitTimes: { number }, -- os.clock() of recent quits, newest first
	firstCall: boolean,
	offDuty: boolean,
	-- Calls paused by a community event the player is taking part in (Milestone 5A, EventService):
	-- the event's name. Separate from offDuty, so the player's own duty choice is kept.
	pausedBy: string?,
	-- (Preferred Work) the skill the player chose in the Grind Line app, saved in
	-- Settings.PreferredWork; nil for any available work.
	preferred: string?,
	-- (2026-12-19) the last offers came partly from below the six-level window (Calls.widen)
	fallback: boolean?,
	-- (Level 11, L1) this session's calls for Calls.pickCall: the calls rung, newest first (the last
	-- few), how many have rung, and when (callCount) each assignment was last finished
	calls: { Calls.Rung },
	rung: { [string]: number }, -- Calls.familyOf(jobId) -> times it has rung this session
	callCount: number,
	finishedAt: { [string]: number },
	-- (Level 11, L2) the first Level 11 call (Calls.FIRST_CALL): how often it has rung this
	-- session, at which callCount it last rang, and since when calls have waited for its
	-- customer's introduction
	firstRings: number,
	firstAt: number,
	firstWaitFrom: number?,
	-- (Level 15) a stop of a whole property is done, or (Level 17) of a company's visit: the next one starts at nextAt
	goOn: ("Property" | "Visit")?,
	heldTo: number?, -- (Level 15) calls wait until then for a visit to Mr. Langford (CallService.hold)
}

-- (Level 15) What PropertyService does for the calls.
export type PropertyHooks = {
	due: (player: Player) -> (Calls.Offer?, { [string]: any }?), -- a property's call, instead of an ordinary one
	again: (player: Player, id: string) -> (Calls.Offer?, { [string]: any }?), -- the player calls back about one
	rang: (player: Player, id: string?) -> (), -- a call has rung: a property's, or an ordinary one
	accepted: (player: Player, id: string) -> (),
	ended: (player: Player, jobId: string, finished: boolean, reason: string) -> number?, -- seconds to the next stop
	goOn: (player: Player) -> boolean, -- starts the next stop; false: none is free
	changed: (player: Player) -> (), -- the next stop won't follow by itself now: the property waits on the phone
}

-- (Level 17) And what CompanyService does for them.
export type VisitHooks = {
	ended: (player: Player, call: CallInfo, finished: boolean) -> number?, -- seconds to the next stop
	goOn: (player: Player) -> boolean, -- starts the next stop; false: none is free
	changed: (player: Player) -> (), -- the next stop won't follow by itself now
	signed: (player: Player) -> { [string]: boolean }, -- the jobs of the contracts that are open
	greeting: (player: Player, npcId: string, jobId: string) -> string?, -- a customer who knows the company's name
}

local CallService = {}

local states: { [Player]: State } = {}
local properties: PropertyHooks? = nil
local visits: VisitHooks? = nil
local firstSpawn: { [Player]: number } = {} -- os.clock() when each player's character first spawned
local nextId = 0
local rng = Random.new()

-- (Level 15) The next stop of a whole property won't follow by itself any more; the phone is told, so "Carry on"
-- shows. False: none was about to. (Level 17) The same for a company's visit.
local function dontGoOn(player: Player, s: State): boolean
	local whose = s.goOn
	if not whose then
		return false
	end
	s.goOn = nil
	if whose == "Visit" and visits then
		visits.changed(player)
	elseif whose == "Property" and properties then
		properties.changed(player)
	end
	return true
end

-- (Level 17) The jobs of this player's open contracts: no customer calls them about one of those.
function CallService.signedJobs(player: Player): { [string]: boolean }
	return if visits then visits.signed(player) else {}
end

local function stateOf(s: State): Calls.CallState
	return {
		ringing = s.ringing,
		active = s.active,
		recent = s.recent,
		offDuty = s.offDuty,
		paused = s.pausedBy,
		preferred = s.preferred,
		fallback = s.fallback,
	}
end

local function send(player: Player)
	local s = states[player]
	if s then
		Net.event("CallUpdate"):FireClient(player, stateOf(s))
	end
end

local function addRecent(s: State, call: CallInfo)
	table.insert(s.recent, 1, call)
	while #s.recent > Calls.MAX_RECENT do
		table.remove(s.recent)
	end
end

-- A group dog walk for this player: the customers whose dogs come (the caller first), sized by
-- the player's level (the smallest size below its level, for the Studio dev panel). Nil if it
-- isn't a group walk; fewer than 2 means there aren't enough free dogs for one.
local function packFor(player: Player, npcId: string, jobId: string): { string }?
	local job = Jobs[jobId]
	if not job or not job.pack then
		return nil
	end
	local size = DogWalks.packFor(job, ProgressionService.getLevel(player)) or job.pack[1]
	return JobService.packFor(player, npcId, size.dogs, jobId)
end

-- (Milestone 7A) A delivery route: how many packages this player may be offered now, by their
-- level, their bike's cargo and the relationship first (Config/Deliveries.eligible). 0: not now;
-- nil: not a route. The Studio dev panel (`dev`) skips the level and the relationship, never the
-- cargo.
local function packagesFor(player: Player, jobId: string, dev: boolean?): number?
	local job = Jobs[jobId]
	local route = job and job.cargoRoute and Deliveries.byId[job.cargoRoute]
	if not route then
		return nil
	end
	local capacity = CargoService.bestCapacity(player)
	local size
	if dev then
		size = Deliveries.sizeFor(route, math.huge, capacity)
	else
		local data = PlayerDataService.get(player)
		size = data
			and Deliveries.eligible(
				route,
				ProgressionService.getLevel(player),
				capacity,
				data.Stats.ByJob,
				data.Stats.LargestRoute
			)
	end
	return if size then size.packages else 0
end

-- Rings with a customer's job. Their job site is reserved for this player while it rings.
-- A group dog walk also holds the other dogs' homes.
local function ring(
	player: Player,
	s: State,
	npcId: string,
	jobId: string,
	siteId: string,
	isCallBack: boolean,
	packages: number?,
	property: { [string]: any }?
)
	local pack = packFor(player, npcId, jobId)
	-- (2026-12-20) a detail: its cars, by the player's level (Config/Detailing), held with the site
	local hold = JobService.packHomes(pack, jobId)
	local cars, carCount = JobService.chooseCars(
		player,
		siteId,
		Detailing.carsFor(ProgressionService.getLevel(player)) or Detailing.CARS[1].cars
	)
	if cars then
		hold = cars
	end
	-- (11.6) what the customer says is worked out before the site is reserved, so an error there
	-- never leaves a reservation behind; and a site someone else just took isn't rung about
	local history = ContactService.history(player, npcId)
	local function pick(n: number): number
		return rng:NextInteger(1, n)
	end
	local instead = Detailing.nextDoorLine(jobId, JobService.carsPerLot(player, siteId)) -- (Level 14: cars on two lots)
	-- (Level 17) now and then somebody who knows the company's name, if it fits
	local greeting = if visits and not property then visits.greeting(player, npcId, jobId) else nil
	local line = if greeting
		then Dialogue.lineFor(NPCs[npcId], jobId, history, Jobs, pick, instead, greeting)
		else nil
	if not line or #line > Companies.GREETING_LETTERS then
		line = Dialogue.lineFor(NPCs[npcId], jobId, history, Jobs, pick, instead)
	end
	if not JobService.reserve(player, siteId, hold) then
		return
	end
	dontGoOn(player, s) -- (calling somebody back in the seconds between two stops)
	nextId += 1
	s.ringing = {
		id = tostring(nextId),
		npcId = npcId,
		jobId = jobId,
		siteId = siteId,
		status = "Ringing",
		time = os.time(),
		ringEndsAt = Workspace:GetServerTimeNow() + Calls.RING_SECONDS,
		isCallBack = if isCallBack then true else nil,
		pack = pack,
		packages = packages or packagesFor(player, jobId),
		cars = carCount,
		line = line,
		property = property,
	}
	s.ringEnds = os.clock() + Calls.RING_SECONDS
	s.lastCaller = npcId
	table.insert(s.recentJobs, 1, jobId)
	while #s.recentJobs > #Calls.RECENT_JOB_WEIGHTS do
		table.remove(s.recentJobs)
	end
	-- (Level 11) every call rung counts, whether it's accepted, declined or missed
	s.callCount += 1
	local family = Calls.familyOf(jobId)
	s.rung[family] = (s.rung[family] or 0) + 1
	table.insert(s.calls, 1, { jobId = jobId, npcId = npcId, at = os.clock() })
	while #s.calls > Calls.SESSION_CALLS_KEPT do
		table.remove(s.calls)
	end
	if npcId == Calls.FIRST_CALL.npcId and jobId == Calls.FIRST_CALL.jobId then
		s.firstRings += 1
		s.firstAt = s.callCount
	end
	-- The customer is in the player's Contacts from their first call on.
	ContactService.introduce(player, npcId)
	if properties and not isCallBack then
		properties.rang(player, property and property.id)
	end
	send(player)
end

-- True if this customer will call this player now: level and stars high enough.
local function customerReady(npcId: string, level: number, stars: number): boolean
	local npc = NPCs[npcId]
	return npc ~= nil and level >= npc.levelRequired and stars >= npc.starsRequired
end

-- True if this customer will call this player about this job now: their district is open to the
-- player (11.7, Config/Districts), and then their own level and stars, or any time for a starter
-- job (Config/Jobs `starter`) in the first district.
-- (Level 11) Does the player know this customer: introduced (Westbridge's messages,
-- MessageService) or in their Contacts?
local function knows(player: Player, npcId: string): boolean
	local data = PlayerDataService.get(player) :: any
	if not data then
		return false
	end
	local contacts, state = data.Contacts, data.MessageState
	return (type(contacts) == "table" and contacts[npcId] ~= nil)
		or (type(state) == "table" and type(state.Intros) == "table" and state.Intros[npcId] ~= nil)
end

local function customerCalls(
	player: Player,
	npcId: string,
	jobId: string,
	level: number,
	stars: number
): boolean
	local npc = NPCs[npcId]
	if not npc then
		return false
	end
	-- (Level 14) forklift work: for a player with the credential, and Junction's once they've done one at
	-- Westbridge Produce
	local wants = Jobs[jobId]
	if wants and not TrainingRules.mayWork(PlayerDataService.get(player), wants) then
		return false
	end
	local open, starterOk = Districts.calls(npc.district, level)
	if not open then
		return false
	end
	-- (Level 11) outside Maplewood, only once introduced
	if Districts.districtOf(npc.district) ~= Districts.HOME and not knows(player, npcId) then
		return false
	end
	local job = Jobs[jobId]
	return (starterOk and job ~= nil and job.starter == true) or customerReady(npcId, level, stars)
end

-- False for a group dog walk with fewer than 2 dogs free to go on it.
local function enoughDogs(player: Player, npcId: string, jobId: string): boolean
	local pack = packFor(player, npcId, jobId)
	return pack == nil or #pack >= 2
end

-- (Julie, 2026-12-19 evening) The level a customer's job first rings at (Config/Calls.offerLevel),
-- for the player's six-level window.
local function offerLevelOf(npc: any, job: any): number
	local home = Districts.districtOf(npc.district) == Districts.HOME
	return Calls.offerLevel(job.unlockLevel, npc.levelRequired, home and job.starter == true)
end

-- The call this customer's job would be now, if its property and everything it needs are free.
local function available(player: Player, npcId: string, jobId: string): Calls.Offer?
	local siteId = JobService.siteFor(npcId, jobId, player)
	if
		siteId
		and JobService.isFree(siteId, player)
		and enoughDogs(player, npcId, jobId)
		and (packagesFor(player, jobId) or 1) > 0
		and JobService.carsReady(player, siteId)
	then
		return { jobId = jobId, npcId = npcId, siteId = siteId }
	end
	return nil
end

-- Every call the player could get right now: each job their level unlocks, from each customer
-- who wants it and will call them, at a property nobody else has, within the six-level window.
-- When the window has too little free, or nothing for `focus` (the course or preferred skill),
-- the nearest work below it comes back (Calls.widen); the second result says so.
-- (2026-12-24) A job retired at this level (Calls.retired) doesn't ring, nor come back that way.
function CallService.offersFor(player: Player, focus: string?): ({ Calls.Offer }, boolean)
	local level = ProgressionService.getLevel(player)
	local stars = ReputationService.getStars(player)
	local open = CallService.callableJobs(player, true) -- (2026-12-23) for Calls.outgrown
	-- (Level 17) never one under contract; its older version doesn't come back in its place either (`open`)
	local signed = CallService.signedJobs(player)
	local s = states[player]
	local quiet = Calls.quieted(if s then s.finishedAt else {}, Jobs) -- (Level 15)
	local out = {}
	local older: { Calls.Older } = {}
	for npcId, npc in NPCs do
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			if
				job
				and not job.pending -- (Wave A) nothing rings before Julie approves its pay and XP
				and not job.stopOf -- (Level 15) a property's stop: the property calls (PropertyHooks.due)
				and not signed[jobId]
				and level >= job.unlockLevel
				and not Calls.outgrown(job, open, Jobs) -- never both versions of one route
				and not quiet[jobId]
				and not Calls.retired(jobId, level) -- (2026-12-24) the Level 12 ladder (Calls.RETIRED_FROM)
				and customerCalls(player, npcId, jobId, level, stars)
			then
				local offerLevel = offerLevelOf(npc, job)
				if Calls.inWindow(offerLevel, level) then
					local offer = available(player, npcId, jobId)
					if offer then
						table.insert(out, offer)
					end
				elseif Calls.belowWindow(offerLevel, level) then
					table.insert(older, { jobId = jobId, npcId = npcId, level = offerLevel })
				end
			end
		end
	end
	return Calls.widen(out, older, function(c)
		return available(player, c.npcId, c.jobId)
	end, focus, Jobs)
end

-- (QA, 2026-12-20) The jobs a customer would call this player about at their level, by offersFor's
-- rules for the job and the customer (approved, unlocked, the customer's district open, introduced,
-- their own level and stars), whether or not the property is free this minute: job id -> true.
-- Skills → Career's "Your next steps" names one of these first (Util/WorkHistory.openJobsFor).
-- The six-level window isn't checked here: it only chooses what rings (offersFor), and older work
-- still rings when the window is short (Calls.widen). A job retired at this level (Calls.retired)
-- isn't called about any more, so it isn't named either.
-- (Level 17) Nor is one under contract (CallService.signedJobs), unless `signedToo`: that's done on a visit.
function CallService.callableJobs(player: Player, signedToo: boolean?): { [string]: boolean }
	local level = ProgressionService.getLevel(player)
	local stars = ReputationService.getStars(player)
	local out = {}
	for npcId, npc in NPCs do
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			if
				job
				and not job.pending
				and not job.stopOf
				and level >= job.unlockLevel
				and not Calls.retired(jobId, level) -- (2026-12-24) the Level 12 ladder
				and customerCalls(player, npcId, jobId, level, stars)
			then
				out[jobId] = true
			end
		end
	end
	-- (2026-12-23) a job whose bigger version can ring isn't called about any more (Calls.outgrown)
	for jobId in out do
		if Calls.outgrown(Jobs[jobId], out, Jobs) then
			out[jobId] = nil
		end
	end
	for jobId in if signedToo then {} else CallService.signedJobs(player) do
		out[jobId] = nil
	end
	return out
end

-- (Level 11, L2) Sends Westbridge's welcome or an introduction now, if one is due
-- (MessageService sets it: MessageService needs CallService, so not the other way round).
local introduceNow: ((player: Player) -> ())? = nil

function CallService.setIntroducer(fn: (player: Player) -> ())
	introduceNow = fn
end

-- (Level 11, L2) The first Level 11 call (Calls.FIRST_CALL). True if it rang, or if calls are
-- waiting for its customer's introduction (at most waitSeconds); false: the normal pick goes on.
-- Returns whether the call was handled here (her call rang, or calls wait for her introduction),
-- and whether her assignment is held out of the normal pick until its return is due (QA's FC3).
local function firstCall(player: Player, s: State, data: any): (boolean, boolean)
	local first = Calls.FIRST_CALL
	local level = ProgressionService.getLevel(player)
	local byJob = data and data.Stats and data.Stats.ByJob or {}
	local doneCount = tonumber(byJob[first.jobId]) or 0
	if Calls.firstCallPending(level, doneCount) and not knows(player, first.npcId) and introduceNow then
		introduceNow(player) -- her introduction first (the welcome before it, if it hasn't come)
	end
	local intros = data and type(data.MessageState) == "table" and data.MessageState.Intros
	local introducedAt = type(intros) == "table" and tonumber(intros[first.npcId]) or nil
	local now = os.clock()
	local args: Calls.FirstCallArgs = {
		level = level,
		doneCount = doneCount,
		rings = s.firstRings,
		callsSince = s.callCount - s.firstAt,
		known = knows(player, first.npcId),
		introAge = if introducedAt then os.time() - introducedAt else nil,
		waited = if s.firstWaitFrom then now - s.firstWaitFrom else 0,
	}
	local step = Calls.firstCallStep(args)
	if step == "wait" then
		s.firstWaitFrom = s.firstWaitFrom or now
		s.nextAt = now + 1 -- look again in a second
		return true, false
	elseif step ~= "ring" then
		-- the normal pick (after the wait: hers comes once she's introduced); between her two rings,
		-- without hers
		return false, Calls.firstCallHeld(args)
	end
	local job = Jobs[first.jobId]
	if
		not job
		or level < job.unlockLevel
		or not customerCalls(player, first.npcId, first.jobId, level, ReputationService.getStars(player))
	then
		return false, false
	end
	local offer = available(player, first.npcId, first.jobId)
	if not offer then
		return false, false -- her property is taken: the normal pick this time, hers when it's free
	end
	ring(player, s, offer.npcId, offer.jobId, offer.siteId, false)
	return s.ringing ~= nil, false
end

local function offerNext(player: Player, s: State)
	-- (Milestone 10.2) Course focus: on a course, about half of calls build its skill.
	-- (Preferred Work) otherwise about half lean to the player's preferred skill, if they chose one.
	local data = PlayerDataService.get(player)
	local courseId = data and Qualifications.active(data, QualConfig.courseById)
	local course = courseId and QualConfig.courseById[courseId]
	local focus, share = Calls.focusFor(course and course.skill, s.preferred)
	local offers, fallback = CallService.offersFor(player, focus)
	if (s.fallback == true) ~= fallback then
		s.fallback = fallback or nil
		send(player)
	end
	if s.firstCall then
		s.firstCall = false
		if RunService:IsStudio() and firstSpawn[player] then
			print(
				string.format(
					"[CallService] first call %.2f s after %s spawned",
					os.clock() - firstSpawn[player],
					player.Name
				)
			)
		end
	end
	-- (Level 11, L2) the first Level 11 call comes before any pick
	local handled, held = firstCall(player, s, data)
	if handled then
		return
	end
	if properties then
		local offer, property = properties.due(player)
		if offer then
			ring(player, s, offer.npcId, offer.jobId, offer.siteId, false, nil, property)
			return
		end
	end
	if held then
		offers = Calls.withoutFirstCall(offers) -- (QA's FC3) back after two other calls, not sooner
	end
	-- Even a brand-new player's first call is from whoever has starter work free (2026-12-11);
	-- it used to always be Mrs. Henderson's garden.
	-- (Julie's playtest, 2026-12-20, section 3) from Level 11 on, focus narrows only to customers
	-- the repeat rules allow (Calls.heldBack)
	local level = ProgressionService.getLevel(player)
	local rules = level >= Calls.RULES_FROM_LEVEL
	local recent = if rules then s.calls else nil
	local now = os.clock()
	offers = Calls.focusOffers(offers, focus, Jobs, rng:NextNumber(), share, s.lastCaller, recent, now)
	-- (Level 11) from Westbridge on, deliveries together are at most a share of calls
	local deliveryShare = Calls.deliveryShareFor(level)
	local cap = if deliveryShare
		then {
			share = deliveryShare,
			isDelivery = function(jobId: string): boolean
				return Calls.isDelivery(Jobs[jobId])
			end,
		}
		else nil
	local pick
	if rules then
		-- (Level 11, L1) the rotation, the customer balance and Julie's district split
		local byJob = data and data.Stats and data.Stats.ByJob or {}
		local finished = {}
		for key, at in s.finishedAt do
			finished[key] = s.callCount - at
		end
		pick = Calls.pickCall(offers, {
			level = level,
			recent = s.calls,
			finished = finished,
			rung = s.rung,
			done = function(jobId: string): number
				return tonumber(byJob[jobId]) or 0
			end,
			districtOf = function(npcId: string): string
				local npc = NPCs[npcId]
				return Districts.districtOf(npc and npc.district)
			end,
			mechanicOf = function(jobId: string): string
				return Calls.mechanic(jobId, Jobs[jobId])
			end,
			random = function()
				return rng:NextNumber()
			end,
			cap = cap,
			now = os.clock(),
		})
	else
		pick = Calls.pickOffer(offers, s.recentJobs, s.lastCaller, function()
			return rng:NextNumber()
		end, cap)
	end
	if not pick then
		s.nextAt = os.clock() + Calls.IDLE_GAP_SECONDS
		return
	end
	ring(player, s, pick.npcId, pick.jobId, pick.siteId, false)
end

-- Studio dev panel: ring now with this job, from any customer who wants it and whose property is
-- free (level and stars are not checked, so any job can be tested). False if nobody can. With
-- `onlyNpc`, only that customer (timing a job at the same site with each tool).
function CallService.ringJob(player: Player, jobId: string, onlyNpc: string?): boolean
	local s = states[player]
	if not s or s.ringing or s.active or s.pausedBy then
		return false
	end
	local ids = {}
	for npcId, npc in NPCs do
		if table.find(npc.jobs, jobId) and (onlyNpc == nil or npcId == onlyNpc) then
			table.insert(ids, npcId)
		end
	end
	table.sort(ids)
	-- Take turns: start after whoever called last, so each customer can be tried.
	local last = table.find(ids, s.lastCaller or "") or 0
	local packages = packagesFor(player, jobId, true)
	if packages == 0 then
		return false -- a route needs cargo room on the bike, even here
	end
	for n = 1, #ids do
		local npcId = ids[(last + n - 1) % #ids + 1]
		local siteId = JobService.siteFor(npcId, jobId, player)
		if
			siteId
			and JobService.isFree(siteId, player)
			and enoughDogs(player, npcId, jobId)
			and JobService.carsReady(player, siteId)
		then
			ring(player, s, npcId, jobId, siteId, false, packages)
			return true
		end
	end
	return false
end

-- Starts the job of an accepted call (`s.active`).
local function begin(player: Player, s: State, call: CallInfo, gapSeconds: number): boolean
	local ok, problem = pcall(JobService.begin, player, call)
	if not ok then
		warn(`[CallService] starting {call.jobId}: {problem}`)
	end
	-- (11.6) the job didn't start (its site was taken, or an error): the call is over, the site
	-- is freed and calls carry on, instead of waiting forever for a job that isn't there
	if not JobService.getJob(player) and s.active == call then
		s.active = nil
		JobService.release(player, call.siteId)
		s.nextAt = os.clock() + gapSeconds
		send(player)
		return false
	end
	return true
end

-- Ends the ringing call as "Accepted", "Declined" or "Missed".
local function answer(player: Player, s: State, status: Calls.Status, gapSeconds: number)
	local call = s.ringing
	if not call then
		return
	end
	s.ringing = nil
	call.status = status
	call.ringEndsAt = nil
	MetricsService.call(player, call.jobId, status) -- (10.1) acceptance, declines, popularity
	if status == "Accepted" then
		s.active = call
	else
		JobService.release(player, call.siteId)
		s.nextAt = os.clock() + gapSeconds
	end
	addRecent(s, call)
	send(player)
	if status == "Accepted" then
		if properties and call.property then
			properties.accepted(player, call.property.id)
		end
		begin(player, s, call, gapSeconds)
	end
end

local function callBack(player: Player, s: State, callId: string)
	if s.ringing or s.active then
		return
	end
	if s.pausedBy then
		send(player) -- paused for a community event; refresh the phone's button
		return
	end
	for _, call in s.recent do
		if call.id == callId and call.property then
			-- (Level 15) a whole property: the stop that's nearest and free now
			local offer, property = nil, nil
			if properties and Calls.canCallBack(call) then
				offer, property = properties.again(player, call.property.id)
			end
			if offer then
				call.calledBack = true
				ring(player, s, offer.npcId, offer.jobId, offer.siteId, true, nil, property)
			else
				send(player)
			end
			return
		elseif call.id == callId then
			local npc = NPCs[call.npcId]
			local siteId = JobService.siteFor(call.npcId, call.jobId, player)
			if
				Calls.canCallBack(call)
				and not CallService.signedJobs(player)[call.jobId] -- (Level 17) under contract since it rang
				and npc
				and siteId
				and JobService.isFree(siteId, player)
				and customerCalls(
					player,
					call.npcId,
					call.jobId,
					ProgressionService.getLevel(player),
					ReputationService.getStars(player)
				)
				and ProgressionService.getLevel(player) >= Jobs[call.jobId].unlockLevel
				and (packagesFor(player, call.jobId) or 1) > 0
				and JobService.carsReady(player, siteId)
			then
				call.calledBack = true
				ring(player, s, call.npcId, call.jobId, siteId, true)
			else
				send(player) -- can't call back right now; refresh the phone's button
			end
			return
		end
	end
end

-- The accepted job's call, if any.
function CallService.getActive(player: Player): CallInfo?
	local s = states[player]
	return s and s.active
end

-- True while a call is ringing or a job is accepted (Milestone 5A: events never interrupt either).
function CallService.isBusy(player: Player): boolean
	local s = states[player]
	-- (Level 15) on the way to a whole property's next stop, nothing has to wait
	return s ~= nil and (s.ringing ~= nil or (s.active ~= nil and not JobService.between(player)))
end

-- Are this player's calls waiting for something they're at: a community event, or (Level 14) a course?
function CallService.isPaused(player: Player): boolean
	local s = states[player]
	return s ~= nil and s.pausedBy ~= nil
end

-- Community events (Milestone 5A): `reason` (the event's name) pauses new calls for this player;
-- nil ends the pause. A call ringing when the pause starts is declined at no cost. The player's own
-- On/Off duty choice isn't touched, so it's just as it was afterwards; the next call comes after
-- the usual short gap. An accepted job is never affected (EventService never pauses a busy player).
function CallService.setPaused(player: Player, reason: string?)
	local s = states[player]
	if not s or s.pausedBy == reason then
		return
	end
	s.pausedBy = reason
	if reason then
		if s.ringing then
			answer(player, s, "Declined", 0)
		end
		CallService.stopHere(player) -- (Level 15) and a property's next stop waits on the phone
	else
		s.nextAt = math.max(
			s.nextAt,
			os.clock() + rng:NextNumber(Calls.AFTER_JOB_MIN_SECONDS, Calls.AFTER_JOB_MAX_SECONDS)
		)
	end
	send(player)
end

-- Ends the pause made for `reason`, and no other: a run that's over mustn't ring somebody who has gone rowing, or
-- started a course, since they finished it.
function CallService.endPause(player: Player, reason: string)
	local s = states[player]
	if s and s.pausedBy == reason then
		CallService.setPaused(player, nil)
	end
end

-- Called (through JobService.onEnded) when the active job ends. The next call rings a few seconds
-- later; after a quit, longer if the player keeps quitting.
local function endAssignment(player: Player, finished: boolean, reason: string)
	local s = states[player]
	if not s or not s.active then
		return
	end
	s.active.status = if finished then "Finished" else "NotFinished"
	if finished then
		s.finishedAt[Calls.key(s.active.npcId, s.active.jobId)] = s.callCount -- (Level 11, L1)
	end
	local call = s.active
	s.active = nil
	local now = os.clock()
	local gap = rng:NextNumber(Calls.AFTER_JOB_MIN_SECONDS, Calls.AFTER_JOB_MAX_SECONDS)
	-- (Level 15) a whole property goes on with its next stop, (Level 17) and so does a company's visit
	local wait
	if call.visit then
		wait = if visits then visits.ended(player, call, finished) else nil
	elseif properties then
		wait = properties.ended(player, call.jobId, finished, reason)
	end
	s.goOn = if not wait then nil elseif call.visit then "Visit" else "Property"
	gap = wait or gap
	if reason == "Quit" then
		table.insert(s.quitTimes, 1, now)
		while #s.quitTimes > 5 do
			table.remove(s.quitTimes)
		end
		gap = Calls.gapAfterQuit(s.quitTimes, now, gap)
	end
	s.nextAt = now + gap
	send(player)
end

-- (Home buying, 2026-12-27) Someone who may call in a job call's place: `fn` is asked at the moment one would
-- ring, so never during a job, an event or a course, never while off duty, and never as the session's first
-- call. It returns how many seconds job calls wait for it, or nil: nobody wants to call.
-- (Level 15) More than one may: they're asked in the order they were set.
local visitors: { (player: Player) -> number? } = {}
function CallService.setVisitor(fn: (player: Player) -> number?)
	table.insert(visitors, fn)
end

local function visitorFor(player: Player): number?
	for _, fn in visitors do
		local wait = fn(player)
		if wait then
			return wait
		end
	end
	return nil
end

-- (Level 15) Whole properties: PropertyService runs them, and needs this service, so not the other way round.
function CallService.setProperties(hooks: PropertyHooks)
	properties = hooks
end

-- (Level 17) And a company's visits: CompanyService.
function CallService.setVisits(hooks: VisitHooks)
	visits = hooks
end

-- Has the player a job, or one about to follow? (Not while a whole property waits on the phone.)
function CallService.goesOn(player: Player): boolean
	local s = states[player]
	return s ~= nil and (s.active ~= nil or s.goOn ~= nil)
end

-- Is a property's next stop about to follow the one just finished?
function CallService.follows(player: Player): boolean
	local s = states[player]
	return s ~= nil and s.goOn == "Property"
end

-- Is the player free for a job without a call now: a property's next stop, one from Mr. Langford's desk?
function CallService.isFree(player: Player): boolean
	local s = states[player]
	return s ~= nil and s.ringing == nil and s.active == nil and s.pausedBy == nil
end

-- Starts a stop of a whole property without a call, or (Level 17) of a contract's visit (`visit`: the contract). It
-- isn't one of the recent calls.
function CallService.take(player: Player, offer: Calls.Offer, visit: string?): boolean
	local s = states[player]
	if not s or not CallService.isFree(player) or not JobService.reserve(player, offer.siteId) then
		return false
	end
	nextId += 1
	s.goOn, s.heldTo = nil, nil
	local call: CallInfo = {
		id = tostring(nextId),
		npcId = offer.npcId,
		jobId = offer.jobId,
		siteId = offer.siteId,
		status = "Accepted",
		time = os.time(),
		visit = visit,
	}
	s.active = call
	s.lastCaller = offer.npcId
	send(player)
	return begin(player, s, call, Calls.AFTER_JOB_MIN_SECONDS)
end

-- "Carry on later": the stop they're heading to is let go, or the next one doesn't follow. Ordinary calls carry on.
function CallService.stopHere(player: Player)
	JobService.putAside(player)
	local s = states[player]
	if s and dontGoOn(player, s) then
		s.nextAt = os.clock() + rng:NextNumber(Calls.AFTER_JOB_MIN_SECONDS, Calls.AFTER_JOB_MAX_SECONDS)
	end
end

-- Calls wait for up to this long: the player is on the way to Mr. Langford, or at his desk.
function CallService.hold(player: Player, seconds: number)
	local s = states[player]
	if s and not s.active and not s.goOn then
		s.heldTo = os.clock() + seconds
	end
end

-- And ring as usual again.
function CallService.letGo(player: Player)
	local s = states[player]
	if s and s.heldTo then
		s.heldTo = nil
		s.nextAt = math.max(
			s.nextAt,
			os.clock() + rng:NextNumber(Calls.AFTER_JOB_MIN_SECONDS, Calls.AFTER_JOB_MAX_SECONDS)
		)
	end
end

-- Studio testing: ring as soon as nothing else is going on.
function CallService.ringSoon(player: Player)
	local s = states[player]
	if s then
		s.nextAt = 0
	end
end

function CallService.Start()
	JobService.onEnded(endAssignment)
	PlayerDataService.onLoaded(function(player, data)
		if states[player] then
			return
		end
		local saved = data and data.Settings and (data.Settings :: any).PreferredWork
		states[player] = {
			ringEnds = 0,
			recent = {},
			recentJobs = {},
			quitTimes = {},
			-- Waits for the first spawn if it hasn't happened yet (see below).
			nextAt = if firstSpawn[player] then firstSpawn[player] + Calls.FIRST_CALL_SECONDS else math.huge,
			firstCall = true,
			offDuty = false,
			preferred = if Skills.isSkill(saved) then saved else nil,
			calls = {},
			rung = {},
			callCount = 0,
			finishedAt = {},
			firstRings = 0,
			firstAt = 0,
		}
		send(player)
	end)
	local function watchSpawn(player: Player)
		local function spawned()
			if firstSpawn[player] then
				return
			end
			firstSpawn[player] = os.clock()
			local s = states[player]
			if s and s.nextAt == math.huge then
				s.nextAt = firstSpawn[player] + Calls.FIRST_CALL_SECONDS
			end
		end
		if player.Character then
			spawned()
		end
		player.CharacterAdded:Once(spawned)
	end
	for _, player in Players:GetPlayers() do
		watchSpawn(player)
	end
	Players.PlayerAdded:Connect(watchSpawn)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
		firstSpawn[player] = nil
	end)

	local getLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetCalls").OnServerInvoke = function(player: Player)
		local s = states[player]
		if not s or not getLimiter:allow(player) then
			return nil
		end
		return stateOf(s)
	end

	local actionLimiter = RateLimiter.new(6, 2)
	Net.event("CallAction").OnServerEvent:Connect(function(player: Player, action: unknown, callId: unknown)
		if type(action) ~= "string" or type(callId) ~= "string" or #callId > 24 then
			return
		end
		if not actionLimiter:allow(player) then
			return
		end
		local s = states[player]
		if not s then
			return
		end
		if action == "Accept" or action == "Decline" then
			local call = s.ringing
			if
				action == "Accept"
				and call
				and call.id == callId
				and call.packages
				and CargoService.bestCapacity(player) < call.packages
			then
				-- (Milestone 7A) the cargo was taken off since it rang: the call goes, no penalty
				answer(player, s, "Declined", 0)
				JobService.tell(player, `Needs room for {call.packages} packages`)
				return
			end
			if s.ringing and s.ringing.id == callId and not s.active then
				answer(
					player,
					s,
					if action == "Accept" then "Accepted" else "Declined",
					Calls.DECLINE_GAP_SECONDS
				)
			end
		elseif action == "CallBack" then
			callBack(player, s, callId)
		elseif action == "Prefer" then
			-- (Preferred Work) a skill id, or "Any" for any available work. Free, any time.
			local preferred = if Skills.isSkill(callId) then callId else nil
			if callId ~= "Any" and not preferred then
				return
			end
			if preferred == s.preferred then
				return
			end
			s.preferred = preferred
			PlayerDataService.update(player, function(data)
				(data.Settings :: any).PreferredWork = preferred or ""
			end)
			send(player)
		elseif action == "Duty" then
			local off = callId == "Off"
			if off == s.offDuty then
				return
			end
			s.offDuty = off
			if off then
				if s.ringing then
					answer(player, s, "Declined", 0)
				end
			else
				s.nextAt = math.max(
					s.nextAt,
					os.clock() + rng:NextNumber(Calls.AFTER_JOB_MIN_SECONDS, Calls.AFTER_JOB_MAX_SECONDS)
				)
			end
			send(player)
		end
	end)

	-- One loop for everyone: miss calls that rang out, and ring players who are due a call.
	task.spawn(function()
		while true do
			task.wait(0.25)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				local clock = os.clock()
				for player, s in states do
					if s.ringing then
						if clock >= s.ringEnds then
							answer(player, s, "Missed", Calls.IDLE_GAP_SECONDS)
						end
					elseif s.goOn and not s.active then
						-- (Level 15) also while off duty: it's work they're in the middle of
						if clock >= s.nextAt then
							local hooks: any = if s.goOn == "Visit" then visits else properties
							s.goOn = nil
							if hooks and not hooks.goOn(player) then
								s.nextAt = clock + Calls.AFTER_JOB_MIN_SECONDS
							end
						end
					elseif
						not s.active
						and not s.offDuty
						and not s.pausedBy
						and clock >= math.max(s.nextAt, s.heldTo or 0)
					then
						local wait = if not s.firstCall then visitorFor(player) else nil
						if wait then
							s.nextAt = clock + wait
						else
							offerNext(player, s)
						end
					end
				end
			end)
			if not ok then
				warn(`[CallService] tick: {problem}`)
			end
		end
	end)
end

return CallService
