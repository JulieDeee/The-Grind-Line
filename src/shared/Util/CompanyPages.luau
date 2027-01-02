--!strict
-- (Level 17, off; Department 12) What the phone and the desks say about a player's own company: the words of
-- docs/business/COMPANY_PAGES.md, which Julie approved "so far" on 2026-12-31 (APPROVALS_2026-12-31.md, item 16),
-- put together with what the server gives (GetCompany; docs/business/COMPANY_PAGES_PHONE.md has the list).
-- Every price, level, amount, name and count is the server's: none is written here.
--
-- (Level 18, off; APPROVALS_2027-01-01.md, items 11, 15 and 18) Somebody to work for the company: the words of
-- docs/business/WORDS_FOR_JULIE_LEVEL_18.md, sections A to C. None of it shows until the server sends `team`.
--
-- Each function gives one page's model for Phone/BusinessView (or Phone/PropertyView's card), with what its
-- buttons do from `on`.
--
-- Pure Luau, no Roblox APIs, so Lune can test it.

local CompanyPages = {}

type Fn = () -> ()
export type Face = { id: string, name: string, portrait: string?, look: string? }
export type Tools = {
	cash: (amount: number) -> string,
	face: (npcId: string) -> Face,
	day: (at: number) -> string, -- "Jan 3"
	date: (at: number) -> string, -- "January 3, 2027"
}

export type Stop = { jobId: string, name: string, pay: number, xp: number?, done: boolean? }
export type Visit = { name: string?, stops: { Stop }, pay: number } -- no name: every visit is the same
-- (Level 18) An employee's own stop of a visit that's begun. `look`: whose body they have (Config/Pedestrians);
-- `kept`: what the company keeps of it; `xp`: what the player gets for it, all of the job's.
export type Helping = {
	id: string,
	name: string,
	look: string?,
	job: string,
	npcId: string,
	kept: number,
	xp: number,
}
-- Somebody who can be hired, or who has been. `here`: they work for the company now.
export type Person = {
	id: string,
	name: string,
	look: string?,
	here: boolean,
	stops: number,
	earned: number, -- the company's part
}
export type Team = {
	level: number, -- the first can be hired from this level on
	second: number, -- and the second from this one
	places: number, -- how many are paid for (two at the most)
	free: number, -- and how many of those have nobody
	price: number, -- a new place, once
	share: number, -- the percent of their stop that an employee keeps
	people: { Person }, -- all there are, as the jobs board shows them
}
export type Offer = {
	id: string,
	name: string,
	npcId: string,
	line: string,
	visits: { Visit },
	pay: number,
}
export type Contract = {
	id: string,
	name: string,
	npcId: string,
	visit: number,
	of: number,
	visitName: string?,
	begun: boolean,
	next: boolean?, -- a stop is just done, and the next follows by itself
	stops: { Stop },
	pay: number,
	left: number,
	team: { Helping }?, -- while it's begun
}
export type Sums = { jobs: number, came: number, wages: number, kept: number, visits: number? }
export type Company = {
	id: string,
	kind: string,
	name: string, -- already filtered
	since: number,
	unknown: boolean?,
	unit: { id: string, name: string, street: string }?,
	wait: number,
	contracts: { Contract },
	offers: { Offer },
	finished: { { id: string, name: string, npcId: string, times: number } },
	books: {
		week: Sums,
		all: Sums,
		-- `by`: the employee who did it (their name)
		lines: { { at: number, name: string, npcId: string, came: number, wages: number?, by: string? } },
	},
	wall: { { npcId: string, jobs: number } },
}
export type Kind = {
	id: string,
	name: string,
	level: number,
	jobs: number,
	need: number,
	first: string, -- who signs its first contract
	firstName: string, -- and what for
}
export type View = {
	open: boolean,
	level: number,
	cash: number,
	prices: { register: number, unit: number },
	kinds: { Kind },
	ready: { { id: string, name: string, kind: string } },
	invite: { answer: string }?,
	company: Company?,
	team: Team?, -- (Level 18; nil: nobody can be hired yet, and nothing says so)
}
-- A name being chosen, at the desk or on the phone.
export type Naming = {
	typed: string,
	ready: string?, -- a ready name's id
	sign: string?, -- the name the sign may show: a ready one, or one the server has said yes to
	wrong: string?,
	again: boolean?, -- it's only the check that couldn't be made: the same name can be tried again
	checking: boolean?,
}

CompanyPages.LONGEST = 20 -- letters in a name
CompanyPages.BETWEEN = 3 -- other jobs between two visits (the words say "three")

CompanyPages.SIGN = "Your company"
CompanyPages.WAY = "Show me the way"
CompanyPages.MOMENT = "One moment…"
CompanyPages.LATER = "It's in the Business app whenever you like"
CompanyPages.SAFE = { "Your company is safe", "Try again later" }

local PAID = "You're paid at every stop, and tips are extra."
local RULE = "After each visit, finish three other jobs before the next."
local FREE = "No deadline. You can end it any time, for free."
local SHORT = "Three other jobs between visits. No deadline, and ending it is free."
local NO_BILLS = "No rent and no bills."

-- What each kind does, by its id.
local KINDS: { [string]: { icon: string, line: string } } = {
	Grounds = { icon = "🌿", line = "Lawns, gardens and leaves." },
	Cleaning = { icon = "🧽", line = "Floors, windows and counters." },
	Property = { icon = "🔧", line = "Painting, washing and upkeep." },
	CarCare = { icon = "🚗", line = "Cars, trucks and big rigs." },
}

local function count(n: number, one: string, many: string): string
	return `{n} {if n == 1 then one else many}`
end

local function kindOf(view: View, id: string): Kind?
	for _, k in view.kinds do
		if k.id == id then
			return k
		end
	end
	return nil
end

local function kindName(view: View, id: string): string
	local k = kindOf(view, id)
	return if k then k.name else ""
end

-- Who can be hired, or nil while nothing at all is said about it: before its level.
local function teamOf(view: View): Team?
	local team = view.team
	return if team and view.company and view.level >= team.level then team else nil
end

-- Those who work for the company now.
local function working(team: Team?): { Person }
	local list: { Person } = {}
	if team then
		for _, p in team.people do
			if p.here then
				table.insert(list, p)
			end
		end
	end
	return list
end

-- The stops they have on a contract's visit: none before it's begun.
local function helpers(c: Contract): { Helping }
	return if c.begun and c.team then c.team else {}
end

-- Can somebody be hired? "Free": a place that's paid for has nobody. "Buy": there's one to pay for. "Second": not
-- before that level. "Full": two work here.
local function opening(view: View, team: Team): string
	if team.free > 0 then
		return "Free"
	elseif team.places == 0 or (team.places == 1 and view.level >= team.second) then
		return "Buy"
	end
	return if team.places == 1 then "Second" else "Full"
end

local function personFace(p: { id: string, name: string, look: string? }): Face
	return { id = p.id, name = p.name, look = p.look }
end

-- The tabs, as they stand in the bar: Team comes with Level 18, and the books are always the last.
function CompanyPages.tabs(view: View): { string }
	return if teamOf(view)
		then { "Company", "Contracts", "Team", "Books" }
		else { "Company", "Contracts", "Books" }
end

type Button = { name: string, text: string, kind: string, onTap: Fn? }
local function button(kind: string, name: string, text: string, onTap: Fn?): Button
	return { name = name, text = text, kind = kind, onTap = onTap }
end

-- The button that asks the server, or "One moment…" in its place until the answer's there.
local function asks(busy: boolean?, name: string, text: string, onTap: Fn): Button
	return if busy then button("Wait", name, CompanyPages.MOMENT) else button("Main", name, text, onTap)
end

----------------------------------------------------------------------------------------------------
-- Before there's a company
----------------------------------------------------------------------------------------------------

-- Mr. Langford's call: the box under what he says, and the green button (two lines).
function CompanyPages.call(where: string): { big: string, small: string, yes: string, long: boolean }
	return {
		big = `At {where}`,
		small = "New calls wait while you're on your way",
		yes = "Show me\nthe way",
		long = true,
	}
end

function CompanyPages.start(view: View, t: Tools, onShow: Fn): any
	return {
		sign = CompanyPages.SIGN,
		title = "Start your company",
		line = "Your own name, your own customers, and a place of your own.",
		facts = {
			`{t.cash(view.prices.register)} to register. {NO_BILLS}`,
			"Your tools stay yours.",
			"Every other call carries on as before.",
		},
		have = `You have {t.cash(view.cash)}`,
		buttons = { button("Main", "Show", CompanyPages.WAY, onShow) },
	}
end

-- Why a kind can't be picked yet: "4 more cleaning jobs first".
function CompanyPages.jobsFirst(kind: Kind): string?
	local left = kind.need - kind.jobs
	if left <= 0 then
		return nil
	end
	return `{count(left, `more {string.lower(kind.name)} job`, `more {string.lower(kind.name)} jobs`)} first`
end

-- 1. What it will do. With a company already, the same card changes what it does.
function CompanyPages.kinds(view: View, t: Tools, on: { pick: (kind: string) -> (), close: Fn }): any
	local company = view.company
	local cells, soon = {}, {}
	for _, k in view.kinds do
		if k.level > view.level then
			table.insert(soon, `{k.name}  ·  Level {k.level}`)
			continue
		end
		local about = KINDS[k.id]
		local need = CompanyPages.jobsFirst(k)
		if company and company.kind == k.id then
			need = "Your kind now"
		elseif company and #company.contracts > 0 then
			need = "Between contracts"
		end
		table.insert(cells, {
			id = k.id,
			name = k.name,
			icon = about and about.icon,
			line = if about then about.line else "",
			face = t.face(k.first),
			first = k.firstName,
			need = need,
			onTap = function()
				on.pick(k.id)
			end,
		})
	end
	return {
		place = "REGISTRATION DESK",
		title = if company then "Change the kind" else "What will your company do?",
		says = if company
			then "It's free. Your name, your unit, your books and your customers stay."
			else "Pick the work you like best. We'll do the paperwork.",
		first = "First contract",
		choose = "Choose",
		notNow = "Not now",
		soon = if #soon > 0 then table.concat(soon, "    ") else nil,
		note = if company then nil else "You can change this later, for free.",
		kinds = cells,
		onClose = on.close,
	}
end

-- "17 of 20", beside the name while it's typed.
function CompanyPages.counted(typed: string): string
	return `{utf8.len(typed) or #typed} of {CompanyPages.LONGEST}`
end

-- What's typed, no longer than a name may be.
function CompanyPages.trimmed(typed: string): string
	local long = utf8.len(typed)
	if long == nil or long <= CompanyPages.LONGEST then
		return typed
	end
	return string.sub(typed, 1, (utf8.offset(typed, CompanyPages.LONGEST + 1) :: number) - 1)
end

-- 2. Its name, at the desk, or on the phone to change it.
function CompanyPages.name(
	view: View,
	kind: string,
	naming: Naming,
	busy: boolean?,
	on: {
		use: Fn,
		back: Fn,
		close: Fn?,
		ready: (id: string, name: string) -> (),
		box: ((box: any, count: any, width: number) -> ())?,
	}
): any
	local names, ids, picked = {}, {}, nil
	for _, r in view.ready do
		if r.kind == kind then
			table.insert(names, r.name)
			ids[r.name] = r.id
			if r.id == naming.ready then
				picked = r.name
			end
		end
	end
	local use: Button
	if naming.checking then
		use = button("Wait", "Use", "Checking the name…")
	elseif naming.wrong and not naming.again then
		use = button("Need", "Use", "Pick another name")
	elseif naming.typed == "" then
		use = button("Need", "Use", "Type or pick a name")
	else
		use = asks(busy, "Use", "Use this name", on.use)
	end
	return {
		place = "REGISTRATION DESK",
		title = "Name your company",
		hint = "Type a name",
		typed = naming.typed,
		count = CompanyPages.counted(naming.typed),
		sign = naming.sign or CompanyPages.SIGN,
		empty = naming.sign == nil,
		wrong = naming.wrong,
		-- (the button says it's being checked; the box takes no typing meanwhile)
		checking = if naming.checking then CompanyPages.MOMENT else nil,
		picked = picked,
		note = "You can change it whenever you like, for free.",
		ready = "Or pick one",
		names = names,
		buttons = { button("Other", "Back", "Back", on.back), use },
		onClose = on.close,
		onReady = function(name: string)
			on.ready(ids[name], name)
		end,
		onBox = on.box,
	}
end

-- What it costs, what they have and what's left; `sure`: it has asked once.
local function paying(have: number, price: number, t: Tools, what: string, rent: boolean): { { string } }
	local sums = { { what, t.cash(price) } }
	if rent then
		table.insert(sums, { "Rent", "None" })
	end
	table.insert(sums, { "You have", t.cash(have) })
	table.insert(
		sums,
		if have >= price
			then { "Afterwards", t.cash(have - price), "last" }
			else { "Still to go", t.cash(price - have), "last" }
	)
	return sums
end

type Paying = { sure: boolean?, busy: boolean?, message: string? }
type PayOn = { pay: Fn, sure: Fn, back: Fn, close: Fn }

local function payButtons(
	have: number,
	price: number,
	t: Tools,
	s: Paying,
	on: PayOn,
	says: { back: string, pay: string, yes: string }
): { Button }
	if have < price then
		return {
			button("Other", "Back", says.back, on.back),
			button("Need", "Pay", `You need {t.cash(price - have)} more`),
		}
	elseif s.sure then
		return { button("Other", "Back", "Not yet", on.back), asks(s.busy, "Pay", says.yes, on.pay) }
	end
	return { button("Other", "Back", says.back, on.back), button("Main", "Pay", says.pay, on.sure) }
end

-- 3. Registering it, once.
function CompanyPages.register(view: View, kind: string, name: string, t: Tools, s: Paying, on: PayOn): any
	local price = view.prices.register
	return {
		place = "REGISTRATION DESK",
		title = name,
		sign = name,
		says = s.message or `{kindName(view, kind)}. {NO_BILLS}`,
		sums = paying(view.cash, price, t, "Registration and license, once", false),
		sure = if s.sure and view.cash >= price then "Are you sure?" else nil,
		buttons = payButtons(view.cash, price, t, s, on, {
			back = "Back",
			pay = `Register for {t.cash(price)}`,
			yes = "Yes, register",
		}),
		onClose = on.close,
	}
end

-- The license. `from`: the district it's registered in.
function CompanyPages.license(
	view: View,
	owner: string,
	from: string,
	t: Tools,
	on: { later: Fn, first: Fn }
): any
	local company = view.company :: Company
	return {
		title = "Business License",
		from = from,
		name = company.name,
		kind = kindName(view, company.kind),
		day = t.date(company.since),
		registered = "Registered",
		owner = owner,
		office = "Owner",
		open = "You're open for business!",
		buttons = {
			button("Other", "Later", "Later", on.later),
			button("Main", "First", "See my first contract", on.first),
		},
	}
end

-- The unit, at its own door.
function CompanyPages.unit(
	view: View,
	unit: { name: string, street: string },
	t: Tools,
	s: Paying,
	on: PayOn
): any
	local price = view.prices.unit
	return {
		place = string.upper(unit.street),
		title = unit.name,
		sign = (view.company :: Company).name,
		says = s.message or "Your own place, with your name on the sign. Only you and your guests go in.",
		sums = paying(view.cash, price, t, "Once, with the sign", true),
		sure = if s.sure and view.cash >= price then "Are you sure?" else nil,
		buttons = payButtons(view.cash, price, t, s, on, {
			back = "Not now",
			pay = `Get this unit for {t.cash(price)}`,
			yes = "Yes, it's mine",
		}),
		onClose = on.close,
	}
end

function CompanyPages.welcome(name: string): string
	return `Welcome to {name}`
end

-- A desk or a door with nothing to do just now, and why.
function CompanyPages.nothing(place: string, title: string, says: string, on: { close: Fn, show: Fn? }): any
	return {
		place = place,
		title = title,
		says = says,
		buttons = if on.show
			then {
				button("Other", "Close", "Not now", on.close),
				button("Main", "Show", CompanyPages.WAY, on.show),
			}
			else { button("Main", "Close", "OK", on.close) },
		onClose = on.close,
	}
end

----------------------------------------------------------------------------------------------------
-- Contracts and their visits
----------------------------------------------------------------------------------------------------

local function stopsOf(offer: Offer): number
	local n = 0
	for _, v in offer.visits do
		n += #v.stops
	end
	return n
end

-- "3 visits, 8 stops"
function CompanyPages.size(offer: Offer): string
	return `{count(#offer.visits, "visit", "visits")}, {count(stopsOf(offer), "stop", "stops")}`
end

-- The visits one under the other; where they're all the same, their stops once and what each visit pays.
function CompanyPages.visits(offer: Offer, t: Tools): { any }
	local rows: { any } = {}
	local first = offer.visits[1]
	if first and first.name then
		for _, v in offer.visits do
			table.insert(rows, { name = v.name or "", pay = t.cash(v.pay) })
		end
	elseif first then
		for _, s in first.stops do
			table.insert(rows, { name = s.name })
		end
		table.insert(rows, { name = "Every visit", pay = t.cash(first.pay) })
	end
	return rows
end

local function stopRows(c: Contract, t: Tools): { any }
	local rows = {}
	for _, s in c.stops do
		table.insert(rows, { name = s.name, pay = t.cash(s.pay), done = s.done == true })
	end
	return rows
end

-- "Visit 2 of 3  ·  Linden Court Apartments"
local function visitLine(c: Contract): string
	local at = `Visit {c.visit} of {c.of}`
	return if c.visitName then `{at}  ·  {c.visitName}` else at
end

local function moreJobs(n: number): string
	return `after {count(n, "more job", "more jobs")}`
end
function CompanyPages.readyAfter(wait: number): string
	return `Ready {moreJobs(wait)}`
end

local function dots(wait: number, says: string): any
	local of = math.max(CompanyPages.BETWEEN, wait)
	return { done = of - wait, of = of, says = says }
end

-- The contract whose visit is under way, put aside too. Only one is, whoever it's for, so with two contracts (from
-- Level 19) the other's can't begin meanwhile (Executive Development, 2027-01-02).
function CompanyPages.underWay(company: Company): Contract?
	for _, c in company.contracts do
		if c.begun then
			return c
		end
	end
	return nil
end
local FIRST = "Finish this visit first"

-- How a contract's visit stands: "Begun", "Other" (another's is under way), "Wait" or "Ready"; and its button.
local function standing(company: Company, c: Contract): string
	return if c.begun
		then "Begun"
		elseif CompanyPages.underWay(company) then "Other"
		elseif company.wait > 0 then "Wait"
		else "Ready"
end
local GO = { Begun = "Carry on", Ready = "Start the visit" }

type VisitOn = { start: (contract: string) -> (), later: Fn }
-- What the page needs to know besides the server's view: is a request out, is a job under way, and is it one of a
-- contract's own stops (`free`: on the way there, so it can still be put aside for nothing).
export type Now = {
	busy: string?,
	onJob: boolean?,
	at: { id: string, says: string, free: boolean? }?,
}

local function goButtons(c: Contract, how: string, now: Now, on: VisitOn): ({ Button }?, string?)
	local put = { button("Other", "Later", "Carry on later", on.later) }
	if now.at and now.at.id == c.id then
		return if now.at.free then put else nil, now.at.says
	elseif c.next then
		return put, "The next stop comes up in a moment."
	elseif now.onJob then
		return nil, "Finish this job first"
	end
	return {
		asks(now.busy == "Start", "Start", GO[how], function()
			on.start(c.id)
		end),
	}, nil
end

CompanyPages.stops = stopRows

-- "Commons Flower Beds, for Ms. Tran"
local function theirStop(h: Helping, t: Tools): string
	return `{h.job}, for {t.face(h.npcId).name}`
end

-- What the company's people do on this visit: before it, one line each; once it's begun, each with their stop.
function CompanyPages.helping(view: View, c: Contract, t: Tools): { any }?
	local list: { any } = {}
	if c.begun then
		for _, h in helpers(c) do
			table.insert(list, {
				face = personFace(h),
				title = theirStop(h, t),
				line = `{t.cash(h.kept)} for the company  ·  Working while you do`,
			})
		end
	else
		for _, p in working(teamOf(view)) do
			table.insert(list, { face = personFace(p), title = `{p.name} does one more stop` })
		end
	end
	return if #list > 0 then list else nil
end

-- One contract on Contracts: its card, and what else can be done with it.
function CompanyPages.contract(
	view: View,
	c: Contract,
	t: Tools,
	now: Now,
	on: {
		start: (contract: string) -> (),
		later: Fn,
		leave: (c: Contract) -> (),
		stop: (c: Contract) -> (),
	}
): { open: any, small: { any }, team: { any }? }
	local company = view.company :: Company
	local how = standing(company, c)
	local team = CompanyPages.helping(view, c, t)
	local open: any = {
		face = t.face(c.npcId),
		title = c.name,
		line = visitLine(c),
		rows = stopRows(c, t),
	}
	if how == "Wait" then
		open.waits = dots(company.wait, CompanyPages.readyAfter(company.wait))
	elseif how == "Other" then
		open.note = FIRST
	else
		open.buttons, open.note = goButtons(c, how, now, on)
	end
	local small: { any } = {}
	if now.onJob then
		return { open = open, small = small, team = team } -- (neither can be done in the middle of a job)
	end
	if c.begun then
		table.insert(small, {
			name = "Leave",
			what = "Leave the rest of this visit",
			onTap = function()
				on.leave(c)
			end,
		})
	end
	table.insert(small, {
		name = "End",
		what = "End the contract",
		onTap = function()
			on.stop(c)
		end,
	})
	return { open = open, small = small, team = team }
end

local function offerCard(offer: Offer, t: Tools, open: (id: string) -> ()): any
	return {
		face = t.face(offer.npcId),
		title = offer.name,
		line = `{CompanyPages.size(offer)}  ·  {t.cash(offer.pay)}`,
		opens = true,
		onTap = function()
			open(offer.id)
		end,
	}
end

local TIMES = { "once", "twice" }

function CompanyPages.contracts(
	view: View,
	t: Tools,
	now: Now,
	on: {
		tab: (i: number) -> (),
		open: (offer: string) -> (),
		start: (contract: string) -> (),
		later: Fn,
		leave: (c: Contract) -> (),
		stop: (c: Contract) -> (),
	}
): any
	local company = view.company :: Company
	local m: any = { tabs = CompanyPages.tabs(view), on = 2, onTab = on.tab, opens = {}, offers = {} }
	for _, c in company.contracts do
		table.insert(m.opens, CompanyPages.contract(view, c, t, now, on))
	end
	if #company.contracts == 0 then
		m.none = CompanyPages.noContract(company)
	end
	for _, offer in company.offers do
		table.insert(m.offers, offerCard(offer, t, on.open))
	end
	if #company.finished > 0 then
		m.finished = { title = "Finished", list = {} }
		for _, f in company.finished do
			table.insert(m.finished.list, {
				face = t.face(f.npcId),
				title = f.name,
				line = `Finished {TIMES[f.times] or `{f.times} times`}`,
			})
		end
	end
	return m
end

-- "No contract yet", or "right now" once there has been one. (Before the first is finished or ended, only that
-- one is offered.)
function CompanyPages.noContract(company: Company): string
	local before = #company.finished > 0 or #company.offers > 1
	return `No contract {if before then "right now" else "yet"}. Your calls carry on as always.`
end

-- One that's offered, on the phone.
function CompanyPages.sign(offer: Offer, t: Tools, now: Now, on: { sign: Fn, back: Fn }): any
	return {
		says = offer.line,
		lines = { PAID, RULE, FREE },
		open = {
			face = t.face(offer.npcId),
			title = offer.name,
			line = `{CompanyPages.size(offer)}  ·  {t.cash(offer.pay)}`,
			rows = CompanyPages.visits(offer, t),
			buttons = {
				button("Other", "NotNow", "Not now", on.back),
				asks(now.busy == "Sign", "Sign", "Sign", on.sign),
			},
		},
	}
end

-- After signing: "Signed! Your first visit is ready." (`before`: the company as it was.)
function CompanyPages.signed(before: Company): string
	return if CompanyPages.underWay(before)
		then "Signed!" -- (not ready yet: its card says why)
		elseif before.wait > 0 then `Signed! {CompanyPages.readyAfter(before.wait)}.`
		else "Signed! Your first visit is ready."
end

-- And at the contracts desk (Phone/PropertyView's card). `low`: the smallest phone, held sideways: two of the
-- three lines in one, and no list of a visit's stops where it's long.
type DeskButton = { name: string, text: string, main: boolean?, onTap: Fn }
local function deskButton(name: string, text: string, main: boolean, onTap: Fn): DeskButton
	return { name = name, text = text, main = main, onTap = onTap }
end

function CompanyPages.offered(
	offer: Offer,
	t: Tools,
	low: boolean,
	s: { signed: string?, ready: boolean?, busy: boolean? },
	on: { sign: Fn, start: Fn, close: Fn }
): any
	local rows = CompanyPages.visits(offer, t)
	if low and #rows > 3 then
		rows = { rows[#rows] }
	end
	local buttons
	if s.busy then
		buttons = {
			deskButton("NotNow", "Not now", false, on.close),
			deskButton("Sign", CompanyPages.MOMENT, true, function() end),
		}
	elseif s.signed and s.ready then
		buttons = {
			deskButton("Later", "Later", false, on.close),
			deskButton("Start", "Start the visit", true, on.start),
		}
	elseif s.signed then
		buttons = { deskButton("Close", "OK", true, on.close) }
	else
		buttons = {
			deskButton("NotNow", "Not now", false, on.close),
			deskButton("Sign", "Sign", true, on.sign),
		}
	end
	return {
		place = "CONTRACTS DESK",
		face = t.face(offer.npcId),
		quote = if s.signed then nil else offer.line,
		says = s.signed,
		lines = if low then { SHORT } else { PAID, RULE, FREE },
		property = {
			name = offer.name,
			rows = rows,
			allName = CompanyPages.size(offer),
			allPay = t.cash(offer.pay),
		},
		buttons = buttons,
		onClose = on.close,
	}
end

-- The desk while a contract is open: how its visit stands.
function CompanyPages.atDesk(
	company: Company,
	c: Contract,
	t: Tools,
	now: Now,
	on: { start: Fn, close: Fn }
): any
	local how = standing(company, c)
	local buttons
	if not GO[how] or now.onJob or c.next then
		buttons = { deskButton("Close", "OK", true, on.close) }
	else
		buttons = {
			deskButton("Later", "Later", false, on.close),
			deskButton(
				"Start",
				if now.busy then CompanyPages.MOMENT else GO[how],
				true,
				if now.busy then function() end else on.start
			),
		}
	end
	return {
		place = "CONTRACTS DESK",
		face = t.face(c.npcId),
		says = if how == "Wait"
			then `Visit {c.visit} {moreJobs(company.wait)}`
			elseif how == "Other" then FIRST
			elseif how == "Begun" then "Your visit is waiting"
			else `Visit {c.visit} is ready`,
		lines = { visitLine(c) },
		property = {
			name = c.name,
			rows = stopRows(c, t),
			allName = "This visit",
			allPay = t.cash(c.pay),
		},
		buttons = buttons,
		onClose = on.close,
	}
end

-- Two are offered, at the desk: which one? (The kinds' card.)
function CompanyPages.which(company: Company, t: Tools, on: { pick: (offer: string) -> (), close: Fn }): any
	local cells = {}
	for _, offer in company.offers do
		local face = t.face(offer.npcId)
		table.insert(cells, {
			id = offer.id,
			name = offer.name,
			line = `{CompanyPages.size(offer)}  ·  {t.cash(offer.pay)}`,
			face = face,
			first = face.name,
			onTap = function()
				on.pick(offer.id)
			end,
		})
	end
	return {
		place = "CONTRACTS DESK",
		title = "Two to choose from",
		says = "Which one would you like to look at?",
		first = "From",
		choose = "Look at it",
		notNow = "Not now",
		kinds = cells,
		onClose = on.close,
	}
end

-- The questions before the two that can't be taken back, and what's said after the last visit.
export type Question = { title: string, body: string, keep: string, go: string, variant: string }

-- An employee's stop goes with the visit.
local function endsToo(c: Contract): string
	local says = ""
	for _, h in helpers(c) do
		says ..= ` {h.name}'s stop ends too, unpaid.`
	end
	return says
end
function CompanyPages.leaving(c: Contract): Question
	return {
		title = "Leave the rest?",
		body = `You keep what you've been paid. The next visit comes after three other jobs.{endsToo(c)}`,
		keep = "Go back",
		go = "Leave it",
		variant = "Danger",
	}
end
function CompanyPages.ending(c: Contract, customer: string): Question
	return {
		title = `End the contract with {customer}?`,
		body = `You keep what you've been paid. It's free.{endsToo(c)}`,
		keep = "Go back",
		go = "End it",
		variant = "Danger",
	}
end
function CompanyPages.done(customer: string, pay: number, t: Tools): Question
	return {
		title = "Contract finished!",
		body = `{t.cash(pay)}, and {customer} is happy.`,
		keep = "Later",
		go = "See what's next",
		variant = "Primary",
	}
end

----------------------------------------------------------------------------------------------------
-- The Business app
----------------------------------------------------------------------------------------------------

export type HomeOn = {
	tab: (i: number) -> (),
	start: (contract: string) -> (),
	later: Fn,
	offers: Fn,
	desk: Fn, -- the way to the registration desk
	unit: Fn?, -- the way to the unit, or to one that's free; nil: there's no unit to go to (none is built yet)
	board: Fn?, -- (Level 18) the way to the jobs board; nil: there's none to go to
	customers: Fn,
	rename: Fn,
}

-- "You can hire somebody now", once it's true: there's a place, and the cash for one that has to be paid.
local function canHire(view: View): boolean
	local team = teamOf(view)
	local how = if team then opening(view, team) else "Full"
	return how == "Free" or (how == "Buy" and view.cash >= (team :: Team).price)
end
local function hireStep(onShow: Fn): any
	return {
		title = "You can hire somebody now",
		buttons = { button("Main", "Hire", CompanyPages.WAY, onShow) },
	}
end

-- One next step, always one: whichever fits first.
function CompanyPages.next(view: View, t: Tools, now: Now, on: HomeOn): any
	local company = view.company :: Company
	local first: { [string]: Contract } = {}
	for _, c in company.contracts do
		local how = standing(company, c)
		first[how] = first[how] or c
	end
	local go = first.Begun or first.Ready
	if go then
		local how = standing(company, go)
		local buttons, note = goButtons(go, how, now, on)
		return {
			face = t.face(go.npcId),
			title = if how == "Ready"
				then `Visit {go.visit} is ready`
				elseif go.next or now.onJob then go.name
				else "Your visit is waiting",
			line = go.visitName or go.name,
			buttons = buttons,
			note = note,
		}
	elseif #company.contracts == 0 and #company.offers > 0 then
		return {
			title = if CompanyPages.noContract(company):find("right now", 1, true)
				then "No contract right now"
				else "No contract yet",
			buttons = { button("Main", "Offers", "See what's offered", on.offers) },
		}
	elseif not company.unit and on.unit then
		return {
			title = "Get a place of your own",
			buttons = { button("Main", "Unit", CompanyPages.WAY, on.unit) },
		}
	elseif on.board and canHire(view) then
		return hireStep(on.board)
	elseif first.Wait then
		local c = first.Wait
		return {
			face = t.face(c.npcId),
			title = c.name,
			line = `Visit {c.visit} of {c.of}`,
			waits = dots(company.wait, `Visit {c.visit} {moreJobs(company.wait)}`),
		}
	end
	return { title = "No contract right now", line = "Your calls carry on as always." }
end

local function wall(company: Company, t: Tools): { any }
	local list = {}
	for _, one in company.wall do
		local face = t.face(one.npcId)
		table.insert(list, {
			id = face.id,
			name = face.name,
			portrait = face.portrait,
			line = count(one.jobs, "job", "jobs"),
		})
	end
	return list
end

local function soFar(n: number): string
	return if n == 0 then "Customers served" else `{count(n, "customer", "customers")} so far`
end

function CompanyPages.company(view: View, t: Tools, now: Now, on: HomeOn): any
	local company = view.company :: Company
	local week = company.books.week
	local unit = company.unit
	local day = t.date(company.since)
	local kind = kindName(view, company.kind)
	local tabs = CompanyPages.tabs(view)
	return {
		tabs = tabs,
		on = 1,
		onTab = on.tab,
		name = company.name,
		about = if day == "" then kind else `{kind}  ·  Since {day}`,
		next = CompanyPages.next(view, t, now, on),
		unit = if unit
			then {
				name = `{unit.name}, {unit.street}`,
				line = if on.unit then CompanyPages.WAY else nil,
				onTap = on.unit,
			}
			else nil,
		week = if week.jobs > 0
			then {
				name = "This week",
				line = `{count(week.jobs, "job", "jobs")}  ·  {t.cash(week.kept)} kept`,
				onTap = function()
					on.tab(#tabs)
				end,
			}
			else nil,
		wall = {
			says = soFar(#company.wall),
			none = "Everybody you work for gets a card here.",
			list = wall(company, t),
			onTap = on.customers,
		},
		settings = {
			{ name = "Name", what = "Change the name", onTap = on.rename },
			{
				name = "Kind",
				what = "Change the kind",
				line = "Between contracts, at the registration desk",
				onTap = on.desk,
			},
		},
	}
end

function CompanyPages.customers(company: Company, t: Tools): any
	return { says = soFar(#company.wall), list = wall(company, t) }
end

-- What came in. Wages, and what's kept, show once somebody has earned some.
function CompanyPages.books(
	view: View,
	span: number,
	t: Tools,
	on: { tab: (i: number) -> (), span: (i: number) -> () }
): any
	local books = (view.company :: Company).books
	local tabs = CompanyPages.tabs(view)
	local sums = if span == 1 then books.week else books.all
	local list = {}
	for _, l in books.lines do
		local who, day = t.face(l.npcId).name, t.day(l.at)
		if l.by then
			who = `{who}  ·  {l.by}`
		end
		table.insert(list, {
			what = l.name,
			who = if day == "" then who else `{who}  ·  {day}`,
			pay = `+{t.cash(l.came)}`,
		})
	end
	local waged = books.all.wages > 0
	return {
		tabs = tabs,
		on = #tabs,
		onTab = on.tab,
		spans = { "This week", "All time" },
		span = span,
		onSpan = on.span,
		lines = if waged then { { "Came in", t.cash(sums.came) }, { "Wages", t.cash(sums.wages) } } else nil,
		big = {
			says = if waged then "Kept" else "Came in",
			amount = t.cash(if waged then sums.kept else sums.came),
			note = "This money is already in your Wallet. Tips are extra.",
		},
		latest = {
			title = if #list > 0 then "The last 20 jobs" else "",
			empty = "Your first job will show here.",
			list = list,
		},
	}
end

----------------------------------------------------------------------------------------------------
-- (Level 18) Somebody to work for the company
----------------------------------------------------------------------------------------------------

local TWO = "Two is the most for now"
local PAID_FOR = "Nothing to pay. This place is already yours."
local function secondAt(team: Team): string
	return `A second employee: Level {team.second}`
end

-- "14 stops  ·  brought in $2,310 for the company"; before their first one, what comes.
local function record(view: View, p: Person, t: Tools): string
	if p.stops > 0 then
		return `{count(p.stops, "stop", "stops")}  ·  brought in {t.cash(p.earned)} for the company`
	end
	for _, c in (view.company :: Company).contracts do
		for _, h in helpers(c) do
			if h.id == p.id then
				return theirStop(h, t)
			end
		end
	end
	return CompanyPages.starts(p.name)
end

-- Once they're hired.
function CompanyPages.starts(name: string): string
	return `{name} starts with your next visit`
end

-- When a visit begins, and (two lines) when it's over.
function CompanyPages.sets(h: Helping, t: Tools): string
	return `{h.name}'s stop: {theirStop(h, t)}`
end
function CompanyPages.finishes(h: Helping, t: Tools): (string, string)
	return `{h.name} finished {h.job}`, `{t.cash(h.kept)} for the company  ·  +{h.xp} XP`
end

-- Team: everybody who works here, and the place that's still to be had.
function CompanyPages.team(
	view: View,
	t: Tools,
	on: { tab: (i: number) -> (), person: (id: string) -> (), board: Fn? }
): any
	local team = teamOf(view) :: Team
	local how = opening(view, team)
	local list = {}
	for _, p in working(team) do
		table.insert(list, {
			face = personFace(p),
			title = p.name,
			line = record(view, p, t),
			opens = true,
			onTap = function()
				on.person(p.id)
			end,
		})
	end
	return {
		tabs = CompanyPages.tabs(view),
		on = 3,
		onTab = on.tab,
		list = list,
		next = if on.board and canHire(view)
			then hireStep(on.board)
			elseif how == "Buy" or how == "Free" then {
				title = "Somebody to work with you",
				line = if how == "Free" then PAID_FOR else `{t.cash(team.price)}, once`,
				note = if canHire(view) then nil else `You need {t.cash(team.price - view.cash)} more`,
			}
			else nil,
		more = if how == "Second" then secondAt(team) elseif how == "Full" then TWO else nil,
	}
end

-- One of them, and letting them go. nil: they don't work here any more.
function CompanyPages.person(view: View, id: string, t: Tools, onLetGo: (name: string) -> ()): any
	local one: Person? = nil
	for _, p in working(teamOf(view)) do
		one = if p.id == id then p else one
	end
	if not one then
		return nil
	end
	local name, busy = one.name, CompanyPages.underWay(view.company :: Company) ~= nil
	return {
		who = { face = personFace(one), title = name, line = record(view, one, t) },
		small = {
			{
				name = "LetGo",
				what = `Let {name} go`,
				line = if busy then FIRST else nil,
				onTap = if busy
					then nil
					else function()
						onLetGo(name)
					end,
			},
		},
	}
end
function CompanyPages.lettingGo(name: string): Question
	return {
		title = `Let {name} go?`,
		body = "You can pick somebody else at the jobs board, for free.",
		keep = `Keep {name}`,
		go = "Let go",
		variant = "Danger",
	}
end

-- The jobs board's card. `picked`: who's looked at; nobody yet: the first who doesn't work here.
function CompanyPages.hire(
	view: View,
	picked: string?,
	t: Tools,
	s: Paying,
	on: { pick: (id: string) -> (), pay: Fn, sure: Fn, back: Fn, close: Fn }
): any
	local team = teamOf(view) :: Team
	local how, price = opening(view, team), team.price
	local at = 1
	for i = #team.people, 1, -1 do
		local p = team.people[i]
		if (picked and p.id == picked) or (not picked and not p.here) then
			at = i
		end
	end
	local one = team.people[at]
	local people = {}
	for _, p in team.people do
		table.insert(people, {
			id = p.id,
			face = personFace(p),
			name = p.name,
			mark = if p.here then "Works for you" else nil,
			onTap = function()
				on.pick(p.id)
			end,
		})
	end
	local lines = {
		"Does one extra stop on every visit, while you do yours.",
		`Keeps {team.share}% of what that stop pays. The company keeps {100 - team.share}%. You get all of its XP.`,
		"Works only while you do. No wages to pay when nobody's working.",
	}
	if #(view.company :: Company).contracts == 0 then
		table.insert(lines, "Sign a contract first, so there's work to do")
	end
	local cost = if how == "Free" then PAID_FOR elseif how == "Buy" then `{t.cash(price)}, once` else nil
	if cost then
		table.insert(lines, cost)
	end
	local need = if one.here
		then `{one.name} works for you already`
		elseif how == "Second" then secondAt(team)
		elseif how == "Full" then TWO
		else nil
	local buttons
	if need then
		buttons = { button("Other", "Back", "Not now", on.back), button("Need", "Pay", need) }
	elseif how == "Free" then
		buttons = {
			button("Other", "Back", "Not now", on.back),
			asks(s.busy, "Pay", `Pick {one.name}`, on.pay),
		}
	else
		buttons = payButtons(view.cash, price, t, s, on, {
			back = "Not now",
			pay = `Hire for {t.cash(price)}`,
			yes = "Yes, hire",
		})
	end
	return {
		place = "RECRUITMENT DESK",
		title = "Somebody to work with you",
		people = people,
		picked = at,
		-- (what the server is asked to agree to: nothing for a place that's paid for)
		price = if how == "Free" then 0 else price,
		lines = lines,
		cost = cost,
		wrong = s.message,
		sure = if s.sure and how == "Buy" and not need and view.cash >= price then "Are you sure?" else nil,
		buttons = buttons,
		onClose = on.close,
	}
end

return CompanyPages
