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
} :: { [string]: string }

function Calls.familyOf(jobId: string): string
	return Calls.FAMILIES[jobId] or jobId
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
function Calls.focusOffers(
	offers: { Offer },
	skill: string?,
	jobs: { [string]: any },
	roll: number,
	share: number?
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
	return if roll < (share or Calls.COURSE_FOCUS_SHARE) then inSkill else other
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
