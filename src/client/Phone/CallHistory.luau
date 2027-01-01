--!strict
-- The Grind Line app's call history (Level 11 playtest fix 4, approved by Julie on 2026-12-19, L8):
--   * One row per customer, newest first: the portrait, the name, the latest job and its place,
--     how many calls, how long ago, and the latest result as a pill.
--   * Tapping a row shows that customer's own calls.
--   * Two tabs, All and Missed. A customer whose missed call still needs the player is red.
--   * One Call back per customer, on the row, and only while the server would allow it (the
--     customer's newest call is missed or declined and not yet called back: Calls.canCallBack).
--   * A finished job shows what was actually paid (its pay and the customer's tip, read from the
--     Wallet's payments), not the job's base pay. When that payment has dropped out of the last
--     25, the base pay shows, as it did before. A job that was given up has its pill and
--     no amount, as on the list (2026-12-31).
-- Display only: no change to the server's calls, the 20-call limit or the save.
--
-- The grouping and the amounts are pure. `draw` builds the screen with the phone kit, with every
-- name, place and number passed in, so Lune can test all of it.

export type Call = {
	id: string,
	npcId: string,
	jobId: string,
	status: string,
	time: number,
	calledBack: boolean?,
	-- (Level 15) a whole property's call: all of its stops
	property: { id: string, name: string, of: number, stops: { { jobId: string } } }?,
}

export type Payment = { amount: number, reason: string, time: number }

export type Customer = {
	npcId: string,
	calls: { Call }, -- newest first
	latest: Call,
	needsPlayer: boolean, -- a missed call not called back, with no answered call since
	callBack: Call?, -- the call to call back, if the customer's newest call allows it
}

local CallHistory = {}

-- A call the player answered, whatever came of the job (as Badges reads it).
local ANSWERED = { Accepted = true, Finished = true, NotFinished = true }

-- How long after a job's pay its tip can be recorded (both come in the same server step).
CallHistory.TIP_WINDOW = 5

-- The result pill for a call's status (Tokens.pill kinds).
local PILL = {
	Finished = "Done",
	NotFinished = "Unfinished",
	Missed = "Missed",
	Declined = "Declined",
	Accepted = "Active",
	Ringing = "Active",
}

function CallHistory.pillFor(status: string): string
	return PILL[status] or "Declined"
end

-- (Level 15) A whole property's call is about all of it: "Active" until its last stop is done, however the
-- stop it began with ended, and "Done" once it has paid.
local function resultOf(call: Call, amount: number?, underWay: ((id: string) -> boolean)?): string
	if call.property and ANSWERED[call.status] then
		if underWay and underWay(call.property.id) then
			return PILL.Accepted
		elseif amount then
			return PILL.Finished
		end
	end
	return CallHistory.pillFor(call.status)
end
local function called(call: Call, jobName: (jobId: string) -> string): string
	local property = call.property
	return if property then `{property.name} · {property.of} stops` else jobName(call.jobId)
end

-- Whether the server would take a Call back for this call (Calls.canCallBack, kept in step).
function CallHistory.canCallBack(call: Call): boolean
	return (call.status == "Missed" or call.status == "Declined") and not call.calledBack
end

-- Groups recent calls (newest first, as the server sends them) by customer, newest customer first.
function CallHistory.group(recent: { Call }): { Customer }
	local list: { Customer } = {}
	local byNpc: { [string]: Customer } = {}
	for _, call in recent do
		local customer = byNpc[call.npcId]
		if not customer then
			customer = {
				npcId = call.npcId,
				calls = {},
				latest = call,
				needsPlayer = false,
				callBack = if CallHistory.canCallBack(call) then call else nil,
			}
			byNpc[call.npcId] = customer
			table.insert(list, customer)
		end
		table.insert(customer.calls, call)
	end
	-- A missed call still needs the player when it isn't called back and no answered call from the
	-- same customer came after it (the badge's rule, without "looked at").
	for _, customer in list do
		for _, call in customer.calls do
			if ANSWERED[call.status] then
				break
			end
			if call.status == "Missed" and not call.calledBack then
				customer.needsPlayer = true
				break
			end
		end
	end
	return list
end

-- The Missed tab: the customers whose missed calls still need the player.
function CallHistory.missed(customers: { Customer }): { Customer }
	local list = {}
	for _, customer in customers do
		if customer.needsPlayer then
			table.insert(list, customer)
		end
	end
	return list
end

-- Is this a job's own payment? "Job: Lawn Mowing", or "Job: Parcel Route (3 of 5)" for a delivery route cut
-- short; (Level 17) "Job, Long Lawn Company: Lawn Mowing" for one in the player's company's books. No company's
-- name has a colon in it.
local function isPay(reason: string, job: string): boolean
	local kind, name = string.match(reason, "^([^:]+): (.+)$")
	if not kind or not name or (kind ~= "Job" and string.sub(kind, 1, 5) ~= "Job, ") then
		return false
	end
	return name == job or string.sub(name, 1, #job + 2) == `{job} (`
end

-- What each finished (or part-finished) call actually paid, by call id: the job's payment (`isPay`)
-- and the customer's tip ("Tip: <customer name>") right after it. Payments are matched oldest first,
-- each used once, so the same job done twice gets its own two payments. A job is over before the next
-- call, so one that was given up never takes a later one's pay (2026-12-31). A call with no payment
-- found is left out.
function CallHistory.paid(
	recent: { Call },
	payments: { Payment },
	jobName: (jobId: string) -> string?,
	npcName: (npcId: string) -> string?
): { [string]: number }
	local result: { [string]: number } = {}
	local used: { [number]: boolean } = {}
	-- oldest first
	local calls = {}
	local before: { [string]: number } = {} -- when the player's next job began to ring
	local last: Call? = nil
	for i = #recent, 1, -1 do
		local call = recent[i]
		if ANSWERED[call.status] then
			if last and not last.property then -- (a whole property's stops can go on after other calls)
				before[last.id] = call.time
			end
			last = call
		end
		if call.status == "Finished" or call.status == "NotFinished" then
			table.insert(calls, call)
		end
	end
	local function earliest(match: (p: Payment) -> boolean, from: number, to: number?): number?
		local best: number? = nil
		for i, p in payments do
			if not used[i] and p.time >= from and (to == nil or p.time <= to) and match(p) then
				if best == nil or p.time < payments[best].time then
					best = i
				end
			end
		end
		return best
	end
	local jobs: { { call: Call, jobId: string } } = {}
	for _, call in calls do
		-- (Level 15) every stop of a whole property that has been paid since its call
		local stops: { { jobId: string } } = if call.property
			then call.property.stops
			else { { jobId = call.jobId } }
		for _, stop in stops do
			table.insert(jobs, { call = call, jobId = stop.jobId })
		end
	end
	for _, one in jobs do
		local call, job = one.call, jobName(one.jobId)
		if job then
			local payIndex = earliest(function(p)
				return p.amount > 0 and isPay(p.reason, job)
			end, call.time, before[call.id])
			if payIndex then
				used[payIndex] = true
				local pay = payments[payIndex]
				local total = pay.amount
				local npc = npcName(call.npcId)
				if npc then
					local tipReason = `Tip: {npc}`
					local tipIndex = earliest(function(p)
						return p.amount > 0 and p.reason == tipReason
					end, pay.time, pay.time + CallHistory.TIP_WINDOW)
					if tipIndex then
						used[tipIndex] = true
						total += payments[tipIndex].amount
					end
				end
				result[call.id] = (result[call.id] or 0) + total
			end
		end
	end
	return result
end

-- What the screen needs to know, all of it already looked up.
export type Look = {
	name: (npcId: string) -> string,
	place: (npcId: string, jobId: string) -> string?, -- the job's own (a customer's home), or theirs
	portrait: (npcId: string) -> string?,
	job: (jobId: string) -> string,
	basePay: (call: Call) -> number, -- the job's pay before the tip, as the old rows showed it
	ago: (seconds: number) -> string,
	cash: (amount: number) -> string,
	underWay: ((propertyId: string) -> boolean)?, -- (Level 15) is this whole property being done?
}

export type View = {
	tab: number, -- 1 All, 2 Missed
	selected: string?, -- a customer's npcId: their own calls
	recent: { Call },
	paid: { [string]: number },
	busy: boolean, -- a call ringing or a job under way: no Call back
	now: number,
	emptyLine: string,
}

export type Actions = {
	onTab: (tab: number) -> (),
	onOpen: (npcId: string) -> (),
	onCallBack: (callId: string) -> (),
}

local function plural(n: number, word: string): string
	return if n == 1 then `1 {word}` else `{n} {word}s`
end

-- One customer's row.
local function customerRow(
	kit: any,
	parent: any,
	order: number,
	customer: Customer,
	view: View,
	look: Look,
	act: Actions
)
	local latest = customer.latest
	local place = if latest.property then nil else look.place(customer.npcId, latest.jobId)
	local what = called(latest, look.job)
	local first = if place then `{what} · {place}` else what
	local second = `{plural(#customer.calls, "call")} · {look.ago(view.now - latest.time)}`
	local amount = view.paid[latest.id]
	if amount then
		second = `{second} · {look.cash(amount)} paid`
	end
	local back = if customer.callBack and not view.busy then customer.callBack else nil
	return kit.row(parent, {
		name = "Customer",
		title = look.name(customer.npcId),
		alert = customer.needsPlayer,
		subtitle = `{first}\n{second}`,
		avatar = {
			name = look.name(customer.npcId),
			id = customer.npcId,
			portrait = look.portrait(customer.npcId),
		},
		button = if back
			then {
				text = "Call back",
				busyText = "Calling…",
				variant = "Primary",
				onTap = function()
					act.onCallBack(back.id)
				end,
			}
			else nil,
		pill = if back then nil else { kind = resultOf(latest, amount, look.underWay) },
		onTap = function()
			act.onOpen(customer.npcId)
		end,
		order = order,
	})
end

-- One of a customer's own calls.
local function callRow(kit: any, parent: any, order: number, call: Call, view: View, look: Look)
	local amount = view.paid[call.id]
	-- (one that was given up has the main list's pill, "Part done": no pay in grey, as if it had been paid)
	local basePay = call.status == "Finished" and not call.property
	return kit.row(parent, {
		name = "Call",
		title = called(call, look.job),
		alert = call.status == "Missed" and not call.calledBack,
		subtitle = look.ago(view.now - call.time),
		value = if amount then look.cash(amount) elseif basePay then look.cash(look.basePay(call)) else nil,
		valueColor = if amount then kit.tokens.mix(kit.tokens.COLORS.Money, { 0, 0, 0 }, 0.3) else nil,
		pill = if amount or basePay then nil else { kind = resultOf(call, amount, look.underWay) },
		order = order,
	})
end

-- Draws the history into `body` from `order` on, and returns the next free order. The tabs, then
-- the customers (or, with one selected, that customer's calls and their Call back).
function CallHistory.draw(kit: any, body: any, order: number, view: View, look: Look, act: Actions): number
	local customers = CallHistory.group(view.recent)
	local function nextOrder(): number
		order += 1
		return order
	end
	if view.selected then
		local customer: Customer? = nil
		for _, c in customers do
			if c.npcId == view.selected then
				customer = c
			end
		end
		if customer then
			local name = look.name(customer.npcId)
			kit.section(body, { text = `Calls from {name}`, order = nextOrder() })
			local back = if customer.callBack and not view.busy then customer.callBack else nil
			if back then
				local button
				button = kit.button(body, {
					name = "CallBack",
					text = `Call {name} back`,
					variant = "Primary",
					onTap = function()
						button.setText("Calling…")
						button.setState("Disabled")
						act.onCallBack(back.id)
					end,
					order = nextOrder(),
				})
			end
			for _, call in customer.calls do
				callRow(kit, body, nextOrder(), call, view, look)
			end
			return order
		end
		-- the customer's calls have all dropped out of the last 20: back to the list
	end
	kit.section(body, { text = "Recent calls", order = nextOrder() })
	local missed = CallHistory.missed(customers)
	local tabs = kit.tabs(body, {
		items = { "All", if #missed > 0 then `Missed ({#missed})` else "Missed" },
		selected = view.tab,
		onSelect = act.onTab,
		order = nextOrder(),
	})
	tabs.root.Name = "HistoryTabs"
	local shown = if view.tab == 2 then missed else customers
	if #shown == 0 then
		kit.emptyState(body, {
			icon = if view.tab == 2 then "✓" else "📞",
			line = if view.tab == 2 then "No missed calls waiting for you." else view.emptyLine,
			order = nextOrder(),
		})
		return order
	end
	for _, customer in shown do
		customerRow(kit, body, nextOrder(), customer, view, look, act)
	end
	return order
end

return CallHistory
