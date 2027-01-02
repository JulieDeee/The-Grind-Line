--!strict
-- Incoming job calls: timing, who calls next, and how a call's outcome is shown.
-- See docs/DESIGN_BRIEF_RESPONSE.md section 2.6 and mockups/index.html section 7.

local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")

local Calls = {}

Calls.FIRST_CALL_SECONDS = 10 -- after the player's character first spawns
Calls.RING_SECONDS = 12 -- unanswered after this -> missed
Calls.IDLE_GAP_SECONDS = 45 -- after a missed call
Calls.DECLINE_GAP_SECONDS = 20
Calls.AFTER_JOB_MIN_SECONDS = 5 -- next call after a job ends (finished or not)
Calls.AFTER_JOB_MAX_SECONDS = 12
Calls.MAX_RECENT = 20
-- Job-first calls: the job types offered last and second to last are picked less often (this share
-- of a normal chance) when other jobs can be offered.
Calls.RECENT_JOB_WEIGHTS = { 0.25, 0.5 }
-- Quitting an accepted job: the next call waits the normal gap, but quitting again soon after makes
-- the wait longer, so quitting can't be used to flick through jobs looking for a better one.
Calls.QUIT_WINDOW_SECONDS = 300 -- quits this close together count as repeated
Calls.REPEAT_QUIT_GAP_SECONDS = { 30, 60, 90 } -- the wait after the 2nd, 3rd, 4th+ quit in the window

export type Status = "Ringing" | "Missed" | "Declined" | "Accepted" | "Finished" | "NotFinished"

-- What the server sends the phone about one call.
export type CallInfo = {
	id: string,
	npcId: string,
	jobId: string,
	siteId: string?, -- the job site reserved for this call (see JobService)
	status: Status,
	time: number, -- os.time() when the call came in
	ringEndsAt: number?, -- server time (Workspace:GetServerTimeNow) when an unanswered call is missed
	isCallBack: boolean?, -- the player called this customer back, so the phone doesn't ring
	calledBack: boolean?, -- on a missed/declined call: already called back
	line: string?, -- what the customer says (picked by the server: first call, returning, regular)
	-- A group dog walk: the customers whose dogs come along, the caller first (its pay goes by how
	-- many, Config/DogWalks.terms).
	pack: { string }?,
	-- (Milestone 7A) A delivery route: how many packages (its pay goes by this, DogWalks.terms).
	packages: number?,
	-- (2026-12-20) A detail: how many cars (its pay goes by this too, Config/Detailing).
	cars: number?,
	-- (Level 15) A whole property (Config/Properties): its stops with their pay and XP
	-- (Util/PropertyRules.view). The call is for all of them; `jobId` is the one it starts with.
	property: { [string]: any }?,
	-- (Level 17) A stop of a contract's visit, of the player's own company (Config/Companies): the contract's id.
	visit: string?,
}

export type CallState = {
	ringing: CallInfo?,
	active: CallInfo?, -- the accepted job in progress (one at a time)
	recent: { CallInfo }, -- newest first
	offDuty: boolean?, -- the player switched calls off (the Grind Line app)
	paused: string?, -- calls paused for a community event (its name; Milestone 5A)
	preferred: string?, -- (Preferred Work) the skill the player prefers, nil for any work
	-- (2026-12-19) the last calls came partly from work below the six-level window, because the
	-- window had too little free right then (Calls.widen). The phone doesn't promise the span then.
	fallback: boolean?,
}

-- One call the player could be offered: a job type, the customer who wants it and the site.
export type Offer = { jobId: string, npcId: string, siteId: string }

-- (Milestone 7A) Job types that share one job type's chance in the job-first pick, so they can't
-- crowd other work out of calls: every delivery route together comes up about as often as any
-- one other job. Job id -> family.
Calls.FAMILIES = {
	GroceryRoute = "DeliveryRoutes",
	ThreadsRoute = "DeliveryRoutes",
	HardwareRoute = "DeliveryRoutes",
	MixedRoute = "DeliveryRoutes",
	-- (Julie's playtest, 2026-12-20) the Motor Row managers' details (Config/Jobs)
	LotDetail = "DealerDetails",
	ShowroomDetail = "DealerDetails",
	ServiceDetail = "DealerDetails",
	CollectionDetail = "DealerDetails",
	FleetDetail = "DealerDetails",
} :: { [string]: string }

function Calls.familyOf(jobId: string): string
	return Calls.FAMILIES[jobId] or jobId
end

-- (Julie, 2026-12-24: "Yes, use the plan") A family's chance in the job-first pick, in job types
-- (default 1). The five dealer details together count as five job types, so each Motor Row manager
-- calls in about 1 in 3 sessions (37% at Levels 11 and 12, over 2,000 sessions) instead of about 1
-- in 5. In the session rotation (`rung`) the family still counts as one, so a session doesn't fill
-- up with details.
Calls.FAMILY_WEIGHTS = {
	DealerDetails = 5,
} :: { [string]: number }

function Calls.familyWeight(jobId: string): number
	return Calls.FAMILY_WEIGHTS[Calls.familyOf(jobId)] or 1
end

-- (Julie, 2026-12-24: "Yes, use the plan", the Level 12 ladder) Job id -> the level from which it
-- stops ringing. Each is a shorter Westbridge job whose customer keeps a longer job of the same
-- kind, so Level 12 has about 60 jobs to choose from (64 with the bike's basket and panniers,
-- instead of 76). Only what rings changes (CallService.offersFor and callableJobs): a call that
-- rang before the player reached the level, an accepted job and one half done all carry on and pay
-- as before, a missed call can still be called back, and nothing in the save changes.
Calls.RETIRED_FROM = {
	HarvestAisleSweep = 12, -- Mrs. Becker: Warehouse Sweep: Cross Aisle and Front Office stays
	HarvestServiceWash = 12, -- her Dock Apron Wash halves stay
	ProduceStagingSweep = 12, -- Mr. Ortiz: Warehouse Sweep: Racked Aisles stays
	ProduceApronWashNorth = 12, -- his Produce Forecourt Wash stays
	ProduceApronWashSouth = 12,
	SawyerCarParkCleanup = 12, -- Mr. Sawyer: Yard Cleanup stays
	SawyerStaffLotCleanup = 12,
	DieselLaneWashD1 = 12, -- Mr. Dawson: Forecourt Pressure Wash stays
	DieselLaneWashD2 = 12,
	TruckParkingCleanupB = 12, -- his Truck Parking Cleanup: West Half stays
	JunctionRearLaneCleanup = 12, -- Mr. Hayes: Truck Court Cleanup stays
	SpaPayLaneWash = 12, -- Mr. Delgado: Vacuum Bays Wash stays
	-- (Julie, 2026-12-29: "yes lets make those job changes"; docs/world/JOB_LEVEL_REVIEW_2026-12-29.md) the four
	-- small leaf jobs, 15 and 30 seconds each: all four come back inside a bigger job at Level 13 or 14
	TownHallForecourtLeaves = 12, -- Mrs. Bennett: her lawn, sweep and portico stay
	FrontageLeaves = 12, -- Mr. Ortiz
	HarvestStripLeaves = 12, -- Mrs. Becker
	SawyerForecourtLeaves = 12, -- Mr. Sawyer
} :: { [string]: number }

-- (Julie, 2026-12-24: "stay at 5 and retire the two you mention"; docs/gameplay/
-- LEVEL_12_COMBINED_JOBS_PLAN.md section 4) Level 12's eight new jobs bring its list to 72, so six
-- deliveries first open at Level 13 instead, and each of their customers keeps other work. (The two
-- that stop are `outgrownBy` their bigger job in Config/Jobs, so each stays until that one rings.)
-- LEVEL_12_SETTLED goes with the eight, in the same save: on since 2026-12-24 (Julie: "go ahead and
-- switch the level 12 jobs on").
Calls.LEVEL_12_SETTLED = true
Calls.MOVED_UP = {
	LinenDelivery = 13, -- Ms. Vasquez: her Linen Round goes to Town Hall too
	GarmentCollection = 13, -- Mrs. Chen: her Laundry Collection stops at Threads too
	HartwellRestock = 13, -- Mr. Sawyer: his only delivery
	-- (Julie, 2026-12-29) The short delivery comes first now, and the long one at 13: the six before had it the
	-- other way round for these three customers.
	DryGoodsRun = 13, -- Mrs. Becker: her Kitchen Supply Run is at 12
	ShopParcels = 13, -- Mr. Hayes: his Parcel Round is at 12
	MarketRestock = 13, -- Mr. Ortiz: his Produce Round is at 12
	EventSetup = 14, -- Ms. Parker: the biggest job at any level up to 15
} :: { [string]: number }

-- True if this job no longer rings at this level (Calls.RETIRED_FROM).
function Calls.retired(jobId: string, level: number): boolean
	local from = Calls.RETIRED_FROM[jobId]
	return from ~= nil and level >= from
end

-- (Level 11, Julie 2026-12-19: Westbridge must not feel like a delivery simulator) From this
-- level on, while other work is on offer, every delivery together (single orders and routes,
-- Maplewood's and Westbridge's) gets at most this share of the job-first pick. Each delivery job
-- keeps its equal part of that share. Below it nothing changes: Maplewood's calls are as approved
-- (deliveries 20–33% of them from Level 2, measured from the roster).
-- Preferred Work and course focus still lean to deliveries: they narrow the offers first, and
-- when every offer left is a delivery nothing is scaled.
Calls.DELIVERY_SHARE_MAX = 0.3
Calls.DELIVERY_CAP_FROM_LEVEL = 11

-- Is this job a delivery (Config/Jobs: its first step goes to a door or counter)?
function Calls.isDelivery(job: any): boolean
	local first = type(job) == "table" and type(job.steps) == "table" and job.steps[1]
	return type(first) == "table" and first.route == "Delivery"
end

-- The delivery cap for a player at this level, or nil below DELIVERY_CAP_FROM_LEVEL.
function Calls.deliveryShareFor(level: number): number?
	return if level >= Calls.DELIVERY_CAP_FROM_LEVEL then Calls.DELIVERY_SHARE_MAX else nil
end

-- (Julie, 2026-12-19 evening: permanent) Rolling eligibility: calls come only for work from the
-- player's level and the LEVELS_BELOW levels under it (Level 11: 6–11; Level 20: 15–20). It
-- follows the level on its own, however many levels there are.
-- An offer's level is the level it first rings at: its job's level or its customer's, whichever
-- is higher (a Level 6 customer's sweeping is Level 6 work), or the job's own level for starter
-- work, which rings before its customer is due (Config/Jobs `starter`).
-- Only what rings is chosen this way. A call already ringing, missed or declined, and a job
-- under way, carry on as they are when the player levels up; old customers stay in Contacts and
-- call again for any of their work that is still in the window.
-- It comes with the new progression (version 6, Config/Levels V6): until Julie approves that
-- publication only Studio uses it, so a publication in the meantime leaves Maplewood's calls as
-- they are. False: every level the player has reached is open, as before.
-- (Julie, 2026-12-19 late: approved, Maplewood included) When the window has too little, the
-- fallback is Calls.widen.
Calls.LEVELS_BELOW = 5
Calls.WINDOW = Levels.V6

function Calls.offerLevel(jobLevel: number, customerLevel: number?, starter: boolean?): number
	if starter then
		return jobLevel
	end
	return math.max(jobLevel, customerLevel or 1)
end

-- Is work of this offer level open to a player at this level?
function Calls.inWindow(offerLevel: number, playerLevel: number): boolean
	if not Calls.WINDOW then
		return offerLevel <= playerLevel
	end
	return offerLevel <= playerLevel and offerLevel >= playerLevel - Calls.LEVELS_BELOW
end

-- Is work of this offer level below the player's window (reached, but too old to call)? Never
-- with the window off.
function Calls.belowWindow(offerLevel: number, playerLevel: number): boolean
	return Calls.WINDOW and offerLevel < playerLevel - Calls.LEVELS_BELOW
end

-- (Level 15) The jobs that don't ring for the rest of this visit, because the player has finished one that did
-- the same work (Config/Jobs `quiets`). `finished`: the session's finished jobs, by Calls.key. Only what rings
-- changes: their older versions don't come back in their place (CallService offersFor), and a missed call can
-- still be called back.
function Calls.quieted(finished: { [string]: any }, jobs: { [string]: any }): { [string]: boolean }
	local out = {}
	for key in finished do
		local jobId = key:match("|(.+)$")
		local job = if jobId then jobs[jobId] else nil
		for _, other in type(job) == "table" and job.quiets or {} do
			out[other] = true
		end
	end
	return out
end

-- (Executive Development, 2026-12-23) A job with a bigger version at a later level (Jobs'
-- `outgrownBy`) stops ringing once the bigger one can ring for the player, so nobody is offered both
-- versions of one route. (Its first two, Fresh Produce Order and Kitchen Ingredients, are retired:
-- Julie, "yes use the plan", 2026-12-23.) `open`: the jobs a customer would call this player about now (CallService.callableJobs).
-- (Level 13) `jobs` (Config/Jobs): a bigger version may have a bigger one itself (the Travel Center's
-- store sweep, Level 12's truck stop, Level 13's inside job), so the whole line is looked along: with
-- the last one ringing, the first doesn't come back because the middle one stopped.
function Calls.outgrown(job: any, open: { [string]: boolean }, jobs: { [string]: any }): boolean
	local bigger = type(job) == "table" and job.outgrownBy or nil
	for _ = 1, 5 do
		if not bigger then
			return false
		elseif open[bigger] == true then
			return true
		end
		bigger = jobs[bigger] and jobs[bigger].outgrownBy
	end
	return false
end

-- (Julie, 2026-12-19 late: "Provide a fallback when there are insufficient available assignments
-- within the current six-level window" and "Preserve preferred-work functionality") The fallback:
--   * too few: when the window has fewer than FALLBACK_MIN_JOBS different jobs free right now
--     (other players at the properties, customers resting, few jobs at that level), work from
--     below the window comes back, the nearest level first, one level at a time, until there are
--     that many (or nothing is left). Three, so the pick can still avoid repeating the last two
--     jobs (Calls.pickOffer);
--   * a focus with nothing: when the player's course or preferred skill has no work in the window,
--     that skill's work from the nearest level below that has some comes back too, so the lean
--     to it (Calls.focusOffers) still works (Animal Care has no work in the window from Level 10).
-- Never work above the player's level or not unlocked, never anything a call rule refuses
-- (`resolve` gives the offer only if the customer, property and job are all free now). Returns
-- the offers and whether any came from below the window.
Calls.FALLBACK_MIN_JOBS = 3

export type Older = { jobId: string, npcId: string, level: number }

function Calls.widen(
	offers: { Offer },
	older: { Older },
	resolve: (candidate: Older) -> Offer?,
	focus: string?,
	jobs: { [string]: any }
): ({ Offer }, boolean)
	if #older == 0 then
		return offers, false
	end
	local out = table.clone(offers)
	local kinds: { [string]: boolean } = {}
	local count = 0
	local function add(offer: Offer)
		table.insert(out, offer)
		if not kinds[offer.jobId] then
			kinds[offer.jobId] = true
			count += 1
		end
	end
	for _, offer in offers do
		if not kinds[offer.jobId] then
			kinds[offer.jobId] = true
			count += 1
		end
	end
	local function builds(jobId: string): boolean
		local job = jobs[jobId]
		local gives = focus and job and job.skills and job.skills[focus]
		return type(gives) == "number" and gives > 0
	end
	local sorted = table.clone(older)
	table.sort(sorted, function(a, b)
		if a.level ~= b.level then
			return a.level > b.level
		end
		return if a.jobId == b.jobId then a.npcId < b.npcId else a.jobId < b.jobId
	end)
	local tried: { [Older]: Offer | false } = {}
	local function try(c: Older): Offer?
		local got = tried[c]
		if got == nil then
			got = resolve(c) or false
			tried[c] = got
		end
		return if got then got else nil
	end
	local added = false
	local i = 1
	while count < Calls.FALLBACK_MIN_JOBS and i <= #sorted do
		local level = sorted[i].level
		while i <= #sorted and sorted[i].level == level do
			local offer = try(sorted[i])
			if offer then
				add(offer)
				added = true
			end
			i += 1
		end
	end
	if focus then
		local has = false
		for _, offer in out do
			if builds(offer.jobId) then
				has = true
				break
			end
		end
		if not has then
			local found: number? = nil
			for _, c in sorted do
				if found and c.level ~= found then
					break
				end
				if builds(c.jobId) then
					local offer = try(c)
					if offer and not table.find(out, offer) then
						add(offer)
						added = true
						found = c.level
					end
				end
			end
		end
	end
	return out, added
end

-- Job-first: picks a job type, then a customer who wants it. Job types offered in the last two
-- calls (`recentJobs`, newest first) get a smaller chance when there are others; the last caller is
-- skipped when another customer wants the same job, and a job only the last caller wants is skipped
-- when there are other jobs (so nobody calls twice in a row while someone else could call). `random()` returns a number in [0, 1).
-- (Level 11) `cap`, if given: every job `cap.isDelivery` says is a delivery shares at most
-- `cap.share` of the pick while anything else has a chance (Calls.deliveryShareFor).
function Calls.pickOffer(
	offers: { Offer },
	recentJobs: { string },
	lastCallerId: string?,
	random: () -> number,
	cap: { share: number, isDelivery: (jobId: string) -> boolean }?
): Offer?
	if #offers == 0 then
		return nil
	end
	local byJob: { [string]: { Offer } } = {}
	local jobIds = {}
	for _, offer in offers do
		if not byJob[offer.jobId] then
			byJob[offer.jobId] = {}
			table.insert(jobIds, offer.jobId)
		end
		table.insert(byJob[offer.jobId], offer)
	end
	table.sort(jobIds) -- stable order, so the same random numbers always pick the same offer
	local function onlyLastCaller(jobId: string): boolean
		if not lastCallerId then
			return false
		end
		for _, offer in byJob[jobId] do
			if offer.npcId ~= lastCallerId then
				return false
			end
		end
		return true
	end
	local skip = {}
	local kept = 0
	for _, jobId in jobIds do
		skip[jobId] = onlyLastCaller(jobId)
		if not skip[jobId] then
			kept += 1
		end
	end
	if kept == 0 then
		skip = {} -- only the last caller has work: they may call again
	end
	-- a family's job types share one job type's chance (Calls.FAMILIES)
	local familySize: { [string]: number } = {}
	for _, jobId in jobIds do
		local family = Calls.familyOf(jobId)
		familySize[family] = (familySize[family] or 0) + 1
	end
	local weights, total = {}, 0
	for i, jobId in jobIds do
		local w = if skip[jobId] then 0 else 1 / familySize[Calls.familyOf(jobId)]
		if #jobIds > 1 then
			for n, recent in recentJobs do
				if recent == jobId and Calls.RECENT_JOB_WEIGHTS[n] then
					w = math.min(w, Calls.RECENT_JOB_WEIGHTS[n] / familySize[Calls.familyOf(jobId)])
				end
			end
		end
		weights[i] = w
		total += w
	end
	if cap then
		local delivery, other = 0, 0
		for i, jobId in jobIds do
			if cap.isDelivery(jobId) then
				delivery += weights[i]
			else
				other += weights[i]
			end
		end
		if delivery > 0 and other > 0 and delivery / (delivery + other) > cap.share then
			-- scale the deliveries down so they hold exactly `share` of the total
			local scale = cap.share * other / ((1 - cap.share) * delivery)
			total = other
			for i, jobId in jobIds do
				if cap.isDelivery(jobId) then
					weights[i] *= scale
					total += weights[i]
				end
			end
		end
	end
	local roll = random() * total
	local chosen = jobIds[#jobIds]
	for i = #jobIds, 1, -1 do -- if rounding runs the roll past the end: the last one with a chance
		if weights[i] > 0 then
			chosen = jobIds[i]
			break
		end
	end
	for i, jobId in jobIds do
		roll -= weights[i]
		if roll < 0 then
			chosen = jobId
			break
		end
	end
	local candidates = byJob[chosen]
	table.sort(candidates, function(a, b)
		return a.npcId < b.npcId
	end)
	if #candidates > 1 and lastCallerId then
		local others = {}
		for _, offer in candidates do
			if offer.npcId ~= lastCallerId then
				table.insert(others, offer)
			end
		end
		if #others > 0 then
			candidates = others
		end
	end
	return candidates[math.clamp(math.floor(random() * #candidates) + 1, 1, #candidates)]
end

-- (Level 11, Julie 2026-12-19 late: "approve all", L1) The call rules from Level 11 on
-- (docs/gameplay/LEVEL_11_CALL_VARIETY.md 4a, 4b; Calls.pickCall). Below it, Maplewood's calls stay
-- as approved (Calls.pickOffer).
Calls.RULES_FROM_LEVEL = 11
-- The calls rung this session (accepted, declined or missed), newest first: an assignment's chance
-- by how far back it rang. The last one never comes straight back while anything else can.
Calls.RECENT_CALL_WEIGHTS = { 0, 0.25, 0.25, 0.5, 0.5, 0.5 }
-- A customer who called in the last few calls has half the chance; the last caller none, while
-- anyone else can call.
Calls.RECENT_CUSTOMER_CALLS = 3
Calls.RECENT_CUSTOMER_WEIGHT = 0.5
Calls.SAME_MECHANIC_WEIGHT = 0.5 -- the last call's kind of work (Calls.mechanic)
-- An assignment finished this session: a quarter of its chance for the next 8 calls. A decline or
-- a miss counts as offered (above), never as finished.
Calls.FINISHED_CALLS = 8
Calls.FINISHED_WEIGHT = 0.25
Calls.NEVER_DONE_WEIGHT = 2 -- a job the player has never finished (the saved Stats.ByJob)
-- (2026-12-20, QA's R3 and "3 in 10" with checkpoint 1's 8 live) The session's rotation: a job's
-- chance (a family together, like the pick's shares) is multiplied by this once for each time it
-- has rung this session more than the least-rung job on offer, so the jobs that haven't rung yet
-- come round first and none rings far more than the rest. By job, not by customer and job, so a
-- job several customers offer keeps its one share.
Calls.SESSION_RING_WEIGHT = 0.35
-- No customer more than `most` times in any `calls` calls in a row, while anyone else can call.
Calls.CUSTOMER_IN_CALLS = { calls = 10, most = 3 }
-- (Julie's Level 11 and 12 playtest, 2026-12-20, section 3: Mr. Delgado's Exterior Detail three
-- times in about 10 minutes) The same rules by the clock too, for a quick player, whose 10 calls
-- can take 10 minutes: in any REPEAT_WINDOW_SECONDS, one customer calls at most
-- CUSTOMER_IN_WINDOW times and an assignment (a customer's job) rings at most ASSIGNMENT_IN_WINDOW
-- times, while anyone else can call. A focus (a course or Preferred Work) keeps its share of
-- calls, spread over its skill's customers: it narrows only to the ones these rules allow
-- (Calls.focusOffers, Calls.heldBack).
Calls.REPEAT_WINDOW_SECONDS = 600
Calls.CUSTOMER_IN_WINDOW = 2
Calls.ASSIGNMENT_IN_WINDOW = 1
-- How many of the session's calls CallService keeps for the pick (the longest of the rules above;
-- 16 covers the clock's 10 minutes at the quickest calls).
Calls.SESSION_CALLS_KEPT = math.max(#Calls.RECENT_CALL_WEIGHTS, Calls.CUSTOMER_IN_CALLS.calls - 1, 16)
-- The customer balance: within a district, no customer above this many times the average
-- customer's chance (their own offers are scaled down to it).
Calls.CUSTOMER_MAX = 2
-- At most this many rounds of the balance and the delivery cap, each district (see pickCall).
Calls.BALANCE_ROUNDS = 8

-- (QA's R11, 2026-12-20) The customer balance's limit: the chance `c` the biggest customers are cut
-- to so that, once cut, nobody is above `most` times the new average. With the k biggest cut to c,
-- the average is (U + k·c) ÷ n (U: the others' total, n: customers with a chance), so
-- c = most·U ÷ (n − most·k), for the smallest k that leaves the next customer at or under c.
-- nil: nobody is over. (Cutting to `most` × the average before the cut left them above it.)
-- (QA's R11 on f71d286, 2026-12-20) U is summed from the smallest customer up, never as the total
-- less the biggest: late in a long session the rotation leaves some chances 16 orders of magnitude
-- under the biggest, and the subtraction left only the total's rounding, so the cut missed.
function Calls.balanceLimit(byCustomer: { [string]: number }, most: number): number?
	local sizes: { number } = {}
	for _, w in byCustomer do
		if w > 0 then
			table.insert(sizes, w)
		end
	end
	table.sort(sizes, function(a, b)
		return a > b
	end)
	local n = #sizes
	local rest: { number } = table.create(n + 1, 0) -- rest[k]: sizes[k..n], the smallest added first
	for i = n, 1, -1 do
		rest[i] = rest[i + 1] + sizes[i]
	end
	for k = 0, n - 1 do
		local room = n - most * k
		if room <= 0 then
			return nil
		end
		local c = most * rest[k + 1] / room
		if sizes[k + 1] <= c then
			return if k == 0 then nil else c
		end
	end
	return nil
end

-- (Section 9) A busy customer's chances cut to add up to `limit`, their biggest shares first.
-- Each offer's chance is its share of the job-first pick (`bases`) times everything else the pick
-- weighs (`factors`: the rotation, what was rung and finished, never done). The shares are capped
-- at one level t, min(base, t), chosen so that the chances add up to `limit`; the factors stay, so
-- the rotation still brings the jobs that haven't rung first. Returns the new chances, in order.
function Calls.trimTo(bases: { number }, factors: { number }, limit: number): { number }
	local order = {}
	for k = 1, #bases do
		order[k] = k
	end
	table.sort(order, function(a, b)
		return bases[a] < bases[b]
	end)
	-- With the n smallest shares kept whole: below = what they add up to, above = the other
	-- factors' total, so the chance at a level t is below + t × above.
	local above = 0
	for _, k in order do
		above += factors[k]
	end
	local below, t = 0, nil
	for _, k in order do
		if above > 0 and below + above * bases[k] >= limit then
			t = (limit - below) / above
			break
		end
		below += factors[k] * bases[k]
		above -= factors[k]
	end
	local out = {}
	for k = 1, #bases do
		out[k] = factors[k] * (if t then math.min(bases[k], t) else bases[k])
	end
	return out
end

-- Julie's split at Levels 11–12: Westbridge's share of calls, ramped by how many Westbridge jobs
-- can ring now (with fewer than `rampJobs`, share × jobs ÷ rampJobs, so the first customer
-- introduced doesn't get 70% of calls). If one side has nothing, the other gets the call.
Calls.DISTRICT_SPLIT = { district = "Westbridge", share = 0.7, rampJobs = 4, fromLevel = 11, toLevel = 12 }
-- (Julie, 2026-12-24: "yes 85%") and at Level 13, the same way, carried on to Level 14 (confirmed
-- 2026-12-26). (Nobody is Level 14 until Config/Levels.LEVEL_14 is on.)
Calls.DISTRICT_SPLIT_13 =
	{ district = "Westbridge", share = 0.85, rampJobs = 4, fromLevel = 13, toLevel = 14 }
-- (Julie, 2026-12-27: "2. yes") and 90% at Level 15, carried on to Level 16 as Level 13's was to 14. (Nobody is
-- Level 16 until Config/Levels.LEVEL_16 is on.)
Calls.DISTRICT_SPLIT_15 = { district = "Westbridge", share = 0.9, rampJobs = 4, fromLevel = 15, toLevel = 16 }

-- One call rung this session; `at`: os.clock() when it rang (CallService), for the rules by the clock.
export type Rung = { jobId: string, npcId: string, at: number? }

-- (Section 3) Is this customer's call held back by the repeat rules: the last caller, `most` of
-- the last `calls` calls already theirs (Calls.CUSTOMER_IN_CALLS), or, by the clock (`now`, as
-- os.clock()), too many of theirs or of this assignment in the last REPEAT_WINDOW_SECONDS. Each
-- holds only while someone else can call: the pick and the focus fall back when nothing else can.
function Calls.heldBack(offer: Offer, recent: { Rung }, now: number?): boolean
	if recent[1] and recent[1].npcId == offer.npcId then
		return true
	end
	local theirs, inWindow, sameInWindow = 0, 0, 0
	for n, rung in recent do
		if rung.npcId ~= offer.npcId then
			continue
		end
		if n <= Calls.CUSTOMER_IN_CALLS.calls - 1 then
			theirs += 1
		end
		if now and rung.at and now - rung.at < Calls.REPEAT_WINDOW_SECONDS then
			inWindow += 1
			if rung.jobId == offer.jobId then
				sameInWindow += 1
			end
		end
	end
	return theirs >= Calls.CUSTOMER_IN_CALLS.most
		or inWindow >= Calls.CUSTOMER_IN_WINDOW
		or sameInWindow >= Calls.ASSIGNMENT_IN_WINDOW
end

-- What the pick needs to know about the session and the player.
export type PickContext = {
	level: number,
	recent: { Rung }, -- the calls rung this session, newest first (the last 6 are enough)
	finished: { [string]: number }, -- Calls.key -> calls rung since it was finished this session
	rung: { [string]: number }?, -- Calls.familyOf(jobId) -> times it has rung this session
	done: (jobId: string) -> number, -- times the player has ever finished this job (Stats.ByJob)
	districtOf: (npcId: string) -> string, -- the customer's district (Config/Districts.districtOf)
	mechanicOf: (jobId: string) -> string, -- the job's kind of work (Calls.mechanic)
	random: () -> number, -- a number in [0, 1)
	-- the delivery cap (Calls.deliveryShareFor), within each district
	cap: { share: number, isDelivery: (jobId: string) -> boolean }?,
	now: number?, -- os.clock(), for the rules by the clock (Calls.heldBack); nil leaves them out
}

-- An assignment: a job at a customer.
function Calls.key(npcId: string, jobId: string): string
	return `{npcId}|{jobId}`
end

-- A job's kind of work: every delivery is one, a Westbridge job is the Maplewood job it works like
-- (Config/Jobs `like`), anything else is its own job type (a delivery family is one).
function Calls.mechanic(jobId: string, job: any): string
	if Calls.isDelivery(job) then
		return "Delivery"
	end
	return if type(job) == "table" and type(job.like) == "string" then job.like else Calls.familyOf(jobId)
end

-- Is Julie's district split on at this level?
function Calls.splitFor(level: number): typeof(Calls.DISTRICT_SPLIT)?
	for _, split in { Calls.DISTRICT_SPLIT, Calls.DISTRICT_SPLIT_13, Calls.DISTRICT_SPLIT_15 } do
		if level >= split.fromLevel and level <= split.toLevel then
			return split
		end
	end
	return nil
end

-- (L1) Picks the next call from Level 11 on: an assignment weighed by the rotation (the calls rung
-- and finished this session, what the player has never done), then the customer balance and the
-- delivery cap within each district, then Julie's district split. Pure: QA drives it as it is.
function Calls.pickCall(offers: { Offer }, ctx: PickContext): Offer?
	if #offers == 0 then
		return nil
	end
	local list = table.clone(offers)
	table.sort(list, function(a, b) -- stable order, so the same roll always picks the same offer
		if a.jobId ~= b.jobId then
			return a.jobId < b.jobId
		end
		return a.npcId < b.npcId
	end)
	-- Job-first, as before: each job type (a family together) one share, split among its customers.
	local perJob: { [string]: number } = {}
	for _, offer in list do
		perJob[offer.jobId] = (perJob[offer.jobId] or 0) + 1
	end
	local familySize: { [string]: number } = {}
	for jobId in perJob do
		local family = Calls.familyOf(jobId)
		familySize[family] = (familySize[family] or 0) + 1
	end
	-- the rotation counts from the least-rung job on offer, so the chances stay in range
	local fewest = math.huge
	for _, offer in list do
		fewest = math.min(fewest, ctx.rung and ctx.rung[Calls.familyOf(offer.jobId)] or 0)
	end
	local last = ctx.recent[1]
	local weights, soft, bases = {}, {}, {}
	local total = 0
	for i, offer in list do
		local family = Calls.familyOf(offer.jobId)
		-- (2026-12-24) a family's own share (Calls.FAMILY_WEIGHTS), split among its jobs
		local w = Calls.familyWeight(offer.jobId) / familySize[family] / perJob[offer.jobId]
		bases[i] = w
		if ctx.done(offer.jobId) < 1 then
			w *= Calls.NEVER_DONE_WEIGHT
		end
		local since = ctx.finished[Calls.key(offer.npcId, offer.jobId)]
		if since and since < Calls.FINISHED_CALLS then
			w *= Calls.FINISHED_WEIGHT
		end
		local times = (ctx.rung and ctx.rung[Calls.familyOf(offer.jobId)] or 0) - fewest
		if times > 0 then
			w *= Calls.SESSION_RING_WEIGHT ^ times
		end
		if last and ctx.mechanicOf(offer.jobId) == ctx.mechanicOf(last.jobId) then
			w *= Calls.SAME_MECHANIC_WEIGHT
		end
		soft[i] = w -- if only the last caller has work, they may call again
		for n = 1, math.min(#ctx.recent, #Calls.RECENT_CALL_WEIGHTS) do
			local rung = ctx.recent[n]
			if rung.jobId == offer.jobId and rung.npcId == offer.npcId then
				w *= Calls.RECENT_CALL_WEIGHTS[n]
				break
			end
		end
		for n = 1, math.min(#ctx.recent, Calls.RECENT_CUSTOMER_CALLS) do
			if ctx.recent[n].npcId == offer.npcId then
				w *= if n == 1 then 0 else Calls.RECENT_CUSTOMER_WEIGHT
				break
			end
		end
		if Calls.heldBack(offer, ctx.recent, ctx.now) then
			w = 0 -- (section 3) the last caller, 3 in 10 calls, and the rules by the clock
		end
		weights[i] = w
		total += w
	end
	if total <= 0 then
		weights = soft
	end
	-- Within each district: the customer balance, then the delivery cap.
	local districts: { [string]: { number } } = {}
	for i, offer in list do
		local d = ctx.districtOf(offer.npcId)
		districts[d] = districts[d] or {}
		table.insert(districts[d], i)
	end
	-- (QA's R11, 2026-12-20) The balance is cut to its exact limit (Calls.balanceLimit), and taken
	-- again after the delivery cap, which can lift the other customers above it.
	local function balance(members: { number })
		local byCustomer: { [string]: number } = {}
		for _, i in members do
			if weights[i] > 0 then
				local npcId = list[i].npcId
				byCustomer[npcId] = (byCustomer[npcId] or 0) + weights[i]
			end
		end
		local limit = Calls.balanceLimit(byCustomer, Calls.CUSTOMER_MAX)
		if limit then
			-- (Julie's playtest, 2026-12-20, section 9: QA's "eligible but almost never offered") A
			-- busy customer's biggest shares are trimmed first (Calls.trimTo), not every offer by the
			-- same factor: a job they share with many customers (Mr. Collins's and Mrs. Foster's
			-- pressure washing, an eighth of a share each) keeps its chance beside their own grounds
			-- work, instead of falling 20 times below the same job elsewhere.
			local theirs: { [string]: { number } } = {}
			for _, i in members do
				local npcId = list[i].npcId
				local own = byCustomer[npcId]
				if own and own > limit and weights[i] > 0 then
					theirs[npcId] = theirs[npcId] or {}
					table.insert(theirs[npcId], i)
				end
			end
			for _, idx in theirs do
				local shares, factors = {}, {}
				for k, i in idx do
					shares[k] = bases[i]
					factors[k] = weights[i] / bases[i]
				end
				for k, w in Calls.trimTo(shares, factors, limit) do
					weights[idx[k]] = w
				end
			end
		end
	end
	-- Whether the delivery cap cut anything.
	local function capDeliveries(members: { number }): boolean
		local cap = ctx.cap
		if not cap then
			return false
		end
		local delivery, other = 0, 0
		for _, i in members do
			if cap.isDelivery(list[i].jobId) then
				delivery += weights[i]
			else
				other += weights[i]
			end
		end
		if delivery <= 0 or other <= 0 or delivery / (delivery + other) <= cap.share + 1e-9 then
			return false
		end
		local scale = cap.share * other / ((1 - cap.share) * delivery)
		for _, i in members do
			if cap.isDelivery(list[i].jobId) then
				weights[i] *= scale
			end
		end
		return true
	end
	-- The two settle together in a few rounds. Where they can't both hold (one big customer without
	-- deliveries beside small delivery customers), the delivery cap comes last and holds.
	for _, members in districts do
		for _ = 1, Calls.BALANCE_ROUNDS do
			balance(members)
			if not capDeliveries(members) then
				break
			end
		end
	end
	-- Julie's split, with its ramp.
	local split = Calls.splitFor(ctx.level)
	if split then
		local inside, outside = 0, 0
		local jobs: { [string]: boolean } = {}
		local jobCount = 0
		for i, offer in list do
			if ctx.districtOf(offer.npcId) == split.district then
				inside += weights[i]
				local family = Calls.familyOf(offer.jobId)
				if weights[i] > 0 and not jobs[family] then
					jobs[family] = true
					jobCount += 1
				end
			else
				outside += weights[i]
			end
		end
		if inside > 0 and outside > 0 then
			local share = split.share * math.min(1, jobCount / split.rampJobs)
			for i, offer in list do
				if ctx.districtOf(offer.npcId) == split.district then
					weights[i] *= share / inside
				else
					weights[i] *= (1 - share) / outside
				end
			end
		end
	end
	total = 0
	for _, w in weights do
		total += w
	end
	local roll = ctx.random() * total
	for i, offer in list do
		roll -= weights[i]
		if roll < 0 then
			return offer
		end
	end
	for i = #list, 1, -1 do -- rounding ran the roll past the end: the last one with a chance
		if weights[i] > 0 then
			return list[i]
		end
	end
	return list[#list]
end

-- (Level 11, Julie 2026-12-19 late, L2) The first Level 11 call: Mrs. Bennett's Town Hall
-- Documents run, "almost like a friendly introduction to WestBridge". While a Level 11 player has
-- never finished it (the saved Stats.ByJob, so saves partway through Level 11 get it too), it's
-- the next call once she's introduced; MessageRules.westbridgeDue sends her introduction first.
-- At most `rings` times a session, the second after `again` other calls; after that it's in the
-- rotation at twice the chance (never done). Calls wait at most `waitSeconds` for her
-- introduction, then carry on. Its pay, XP and unlock are the job's own.
-- Her call rings at least `afterIntroSeconds` after her introduction, so it's read first.
Calls.FIRST_CALL = {
	level = 11,
	npcId = "Bennett",
	jobId = "TownHallDocuments",
	rings = 2,
	again = 2,
	waitSeconds = 60,
	afterIntroSeconds = 10,
}

-- Is the first Level 11 call still to come for this player (`doneCount`: times they've finished
-- it)?
function Calls.firstCallPending(level: number, doneCount: number): boolean
	return level == Calls.FIRST_CALL.level and doneCount < 1
end

export type FirstCallArgs = {
	level: number,
	doneCount: number, -- times the player has finished the first call's job (Stats.ByJob)
	rings: number, -- times it has rung this session
	callsSince: number, -- calls rung since it last rang
	known: boolean, -- its customer is introduced or in Contacts
	introAge: number?, -- seconds since its customer's introduction, if introduced by message
	waited: number, -- seconds calls have waited for it this session
}

-- What the next call is, for the first Level 11 call: "ring" (her call, if her property is free),
-- "wait" (for her introduction, a second at a time), or nil (the normal pick).
function Calls.firstCallStep(a: FirstCallArgs): ("ring" | "wait")?
	local first = Calls.FIRST_CALL
	if not Calls.firstCallPending(a.level, a.doneCount) or a.rings >= first.rings then
		return nil -- done, or offered twice this session: in the rotation now (never done, ×2)
	end
	if a.rings > 0 and a.callsSince < first.again then
		return nil -- declined or missed: once more after two other calls
	end
	if not a.known or (a.introAge ~= nil and a.introAge < first.afterIntroSeconds) then
		return if a.waited < first.waitSeconds then "wait" else nil
	end
	return "ring"
end

-- (QA's FC3, 2026-12-20) Between its two rings the first call stays out of the normal pick, so a
-- declined or missed one comes back as planned, after two other calls, and never sooner.
function Calls.firstCallHeld(a: FirstCallArgs): boolean
	local first = Calls.FIRST_CALL
	return Calls.firstCallPending(a.level, a.doneCount)
		and a.rings > 0
		and a.rings < first.rings
		and a.callsSince < first.again
end

-- The offers without the first call's assignment, while it's held; the offers as they are if
-- nothing else is left, so a call still comes.
function Calls.withoutFirstCall(offers: { Offer }): { Offer }
	local first = Calls.FIRST_CALL
	local out = {}
	for _, offer in offers do
		if not (offer.npcId == first.npcId and offer.jobId == first.jobId) then
			table.insert(out, offer)
		end
	end
	return if #out > 0 then out else offers
end

-- How long to wait for the next call after a quit. `quitTimes` are when the player quit (os.clock
-- times, this one included).
function Calls.gapAfterQuit(quitTimes: { number }, now: number, normalGap: number): number
	local recent = 0
	for _, t in quitTimes do
		if now - t <= Calls.QUIT_WINDOW_SECONDS then
			recent += 1
		end
	end
	if recent <= 1 then
		return normalGap
	end
	local list = Calls.REPEAT_QUIT_GAP_SECONDS
	return math.max(normalGap, list[math.min(recent - 1, #list)])
end

-- A missed or declined call can be called back once, if nothing else is going on.
function Calls.canCallBack(call: CallInfo): boolean
	return (call.status == "Missed" or call.status == "Declined") and not call.calledBack
end

-- Short word for a call's outcome in Recent calls.
function Calls.statusLabel(status: Status): string
	if status == "Ringing" then
		return "Ringing"
	elseif status == "Missed" then
		return "Missed"
	elseif status == "Declined" then
		return "Declined"
	elseif status == "Accepted" then
		return "In progress"
	elseif status == "Finished" then
		return "Done"
	end
	return "Not finished"
end

-- (Milestone 10.2) Course focus: while a player is on a training course, about this share of calls
-- are for jobs that build the course's skill (approved 2026-12-13). The rest are other work, so
-- players still get opportunities outside their profession.
Calls.COURSE_FOCUS_SHARE = 0.5

-- Course focus: narrows the offers to the jobs that build `skill` (roll < share) or to the others
-- (roll >= share). Every offer already passed every call rule (level, customer, reservation, cargo);
-- this only chooses among them. If either side has nothing free right now, all offers stay, so focus
-- never stops a call ringing. `jobs` is Config/Jobs.
-- (QA's call variety run, 2026-12-20) Focus never makes the same customer call twice in a row: if
-- everyone on the chosen side is `lastCallerId` (Mr. Delgado alone has Automotive Care work in
-- Level 11's window), all offers stay, and the pick passes the last caller over as usual.
-- (Julie's playtest, 2026-12-20, section 3) From Level 11 on, CallService also passes the session's
-- calls (`recent`, newest first) and the clock (`now`): the side is kept only if one of its
-- customers isn't held back (Calls.heldBack), so a focus can't bring one customer back three times
-- in ten minutes. The focus's share is spread over its skill's other customers instead.
function Calls.focusOffers(
	offers: { Offer },
	skill: string?,
	jobs: { [string]: any },
	roll: number,
	share: number?,
	lastCallerId: string?,
	recent: { Rung }?,
	now: number?
): { Offer }
	if not skill then
		return offers
	end
	local inSkill, other = {}, {}
	for _, offer in offers do
		local job = jobs[offer.jobId]
		local gives = job and job.skills and job.skills[skill]
		if type(gives) == "number" and gives > 0 then
			table.insert(inSkill, offer)
		else
			table.insert(other, offer)
		end
	end
	if #inSkill == 0 or #other == 0 then
		return offers
	end
	local side = if roll < (share or Calls.COURSE_FOCUS_SHARE) then inSkill else other
	if recent then
		-- (Julie's playtest, 2026-12-20, section 3) the side is kept only with something on it that
		-- isn't the last caller, isn't held back and isn't the job just rung (QA's "same job in the
		-- 3 calls before"), so a focus spreads over the skill's jobs instead of one job's customers
		local lastJob = recent[1] and recent[1].jobId
		for _, offer in side do
			if
				offer.npcId ~= lastCallerId
				and offer.jobId ~= lastJob
				and not Calls.heldBack(offer, recent, now)
			then
				return side
			end
		end
		return offers
	end
	if lastCallerId then
		for _, offer in side do
			if offer.npcId ~= lastCallerId then
				return side
			end
		end
		return offers
	end
	return side
end

-- (Preferred Work, approved 2026-12-13) an optional setting in the Grind Line app: about this
-- share of calls favor the player's chosen skill, in the same way as course focus.
Calls.PREFERRED_WORK_SHARE = 0.5

-- Which skill calls lean to, and how much: an active course comes first (one focus at a time,
-- never stacked), then the player's preferred work, else none (any available work).
function Calls.focusFor(courseSkill: string?, preferred: string?): (string?, number)
	if courseSkill then
		return courseSkill, Calls.COURSE_FOCUS_SHARE
	elseif preferred then
		return preferred, Calls.PREFERRED_WORK_SHARE
	end
	return nil, 0
end

return Calls
