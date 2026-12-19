--!strict
-- Incoming job calls: timing, who calls next, and how a call's outcome is shown.
-- See docs/DESIGN_BRIEF_RESPONSE.md section 2.6 and mockups/index.html section 7.

local Districts = if script then require(script.Parent.Districts) else (require :: any)("./Districts")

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
	-- (D2, Level 11) Dollars of travel allowance this call pays, paid with the job on completion
	-- only: getting there from Maplewood (approved rule: $6 per 100 studs of road at bicycle speed).
	-- Nil for a job in Maplewood. A delivery's own leg is paid as work time, not travel.
	travel: number?,
	-- (D2, Level 11) The one-time first-job bonus for a new customer, if this call carries it. Paid
	-- with the job on completion only, once per customer ever.
	newCustomer: { cash: number, xp: number }?,
}

export type CallState = {
	ringing: CallInfo?,
	active: CallInfo?, -- the accepted job in progress (one at a time)
	recent: { CallInfo }, -- newest first
	offDuty: boolean?, -- the player switched calls off (the Grind Line app)
	paused: string?, -- calls paused for a community event (its name; Milestone 5A)
	preferred: string?, -- (Preferred Work) the skill the player prefers, nil for any work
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

-- (Level 11) The travel allowance (approved 2026-12-15): a fixed amount for the road from
-- Maplewood to the part of Westbridge a job starts in, from the greybox's measured routes ($6 per
-- 100 studs, from fixed points, never from where the player stands: Commerce Park's pickups about
-- 1,080 studs, Motor Row 838). A customer's `area` (Config/NPCs) -> dollars.
Calls.TRAVEL = { CommercePark = 65, MotorRow = 50 } :: { [string]: number }
-- The allowance's XP, as for pay: about 0.4 XP a dollar, to the nearest 5 ($65: 25, $50: 20).
Calls.TRAVEL_XP_PER_DOLLAR = 0.4
-- (Level 11, approved 2026-12-19 subject to playtesting) once for each new customer, on the first
-- job finished for them.
Calls.NEW_CUSTOMER_BONUS = { cash = 50, xp = 25 }

-- The allowance a call pays, or nil: only for a job that starts outside Maplewood (`jobDistrict`,
-- where its site is), for a customer with an area, when the call rings while the player is in
-- Maplewood (`playerDistrict`). Job to job in Westbridge pays none, and a delivery's own leg is paid
-- as work, never as travel. Paid with the job on completion only, so accepting and abandoning
-- earns nothing.
function Calls.travelFor(area: string?, jobDistrict: string?, playerDistrict: string?): number?
	local amount = if area then Calls.TRAVEL[area] else nil
	if
		not amount
		or jobDistrict == nil
		or jobDistrict == Districts.HOME
		or playerDistrict ~= Districts.HOME
	then
		return nil
	end
	return amount
end

-- The XP an allowance gives (0 for none).
function Calls.travelXp(dollars: number?): number
	if not dollars or dollars <= 0 then
		return 0
	end
	return math.floor(dollars * Calls.TRAVEL_XP_PER_DOLLAR / 5 + 0.5) * 5
end

-- The one-time bonus a call carries, or nil: a customer outside Maplewood (`npcDistrict`) whose
-- first job for this player isn't finished yet (`jobsDone`, from Contacts: it rises only when a
-- job is finished, and it's saved). Declined, missed and abandoned calls never use it up, and a
-- finished job can't earn it twice. JobService checks again when the job is finished.
function Calls.newCustomerFor(npcDistrict: string?, jobsDone: number?): { cash: number, xp: number }?
	if npcDistrict == nil or npcDistrict == Districts.HOME or (jobsDone or 0) > 0 then
		return nil
	end
	return { cash = Calls.NEW_CUSTOMER_BONUS.cash, xp = Calls.NEW_CUSTOMER_BONUS.xp }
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
