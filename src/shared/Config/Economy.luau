--!strict
-- (Milestone 10.5) The economic framework for Westbridge and beyond: one set of rules that later
-- districts fill in. NOTHING here is gameplay yet. No service reads this file in Milestone 10; it
-- holds the agreed rules and the shapes later code will use, and tests/run.luau checks the rules.
--
-- Approved guidelines (Milestone 10 approval, section 4):
--   * prices come from realistic earning potential and hours of play at each stage;
--   * money earned in Maplewood keeps its value: no cash caps, forced spending, resets or inflation;
--   * employee wages are tied to active, revenue-generating assignments (no idle wages);
--   * offline income and recurring operating expenses are deferred (fields here, off);
--   * accounting stays simple; players can follow several professions and own several businesses.
--
-- Every number below is Proposed: a starting point to be set from real play (Milestone 10.1's
-- analytics) when each district is designed, and approved then. Approved by Julie since (2026-12-31,
-- docs/business/LEVEL_17_BUSINESS_PLAN.md): the prices of registering a company and of an employee, and how an
-- employee's stop is shared. What companies cost in the game is Config/Companies.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

local Economy = {}

-- Expected hourly income by level for an Intermediate player (Util/EconomyModel's profile), in
-- cash. Maplewood's are the model's estimates from the real configs (Level 10: $3,396 an hour);
-- Westbridge's are targets, rising $500 a level from Level 11.
Economy.INCOME_BANDS = {
	[1] = 1500,
	[5] = 2250,
	[10] = 3400,
	[11] = 4500,
	[12] = 5000,
	[13] = 5500,
	[14] = 6000,
	[15] = 6500,
	[16] = 7000,
	[17] = 7500,
	[18] = 8000,
	[19] = 8500,
	[20] = 9000,
} :: { [number]: number }

-- The hourly income at a level (the nearest band at or below it).
function Economy.incomeAt(level: number): number
	for l = math.floor(level), 1, -1 do
		local band = Economy.INCOME_BANDS[l]
		if band then
			return band
		end
	end
	return Economy.INCOME_BANDS[1]
end

-- Prices are rounded to this (a clean price on a tag).
Economy.PRICE_STEP = 500

-- What everything a district sells or offers is. `hours` is the effort at the level it opens
-- (min, max): its price is that many hours of that level's income. 0 hours = free.
export type Kind =
	"Vehicle"
	| "Property"
	| "Training"
	| "Certification"
	| "Business"
	| "Equipment"
	| "Employee"
	| "Contract"
	| "Expansion"

export type Entry = {
	id: string,
	kind: Kind,
	name: string,
	opens: number, -- the level it opens at
	hours: { number }, -- { min, max } hours of play at `opens`
	price: number?, -- approved by Julie: it's this, whatever its hours would make it
	note: string?,
}

-- Every framework entity the approval lists, with Proposed openings and effort. Brookhaven
-- (21-30) adds its own entries in its own design.
Economy.CATALOG = {
	-- vehicles (the existing Config/Vehicles shape: price, level, speed, cargo, category)
	{ id = "CompactCar", kind = "Vehicle", name = "Compact car", opens = 12, hours = { 4, 6 } },
	{ id = "Pickup", kind = "Vehicle", name = "Pickup truck", opens = 13, hours = { 6, 8 } },
	{ id = "CargoVan", kind = "Vehicle", name = "Cargo van", opens = 13, hours = { 8, 10 } },
	-- homes of your own (bought outright; no rent or upkeep while recurring costs are deferred)
	{
		id = "PrivateApartment",
		kind = "Property",
		name = "Private apartment",
		opens = 14,
		hours = { 10, 14 },
	},
	{ id = "Townhouse", kind = "Property", name = "Townhouse", opens = 17, hours = { 18, 24 } },
	{ id = "House", kind = "Property", name = "Residential property", opens = 19, hours = { 25, 35 } },
	-- training: Maplewood's courses are free and stay free
	{ id = "AdvancedCourse", kind = "Training", name = "Advanced training", opens = 11, hours = { 0.5, 1 } },
	{
		id = "SpecializedCertification",
		kind = "Certification",
		name = "Specialized certification",
		opens = 14,
		hours = { 1, 2 },
	},
	-- businesses: one system, a category per profession
	{
		id = "BusinessRegistration",
		kind = "Business",
		name = "Business registration",
		opens = 17,
		hours = { 0.25, 0.3 },
		price = 2000,
	},
	{
		id = "CommercialEquipment",
		kind = "Equipment",
		name = "Commercial equipment",
		opens = 13,
		hours = { 1, 3 },
	},
	{
		id = "EmployeeHire",
		kind = "Employee",
		name = "Recruiting an employee",
		opens = 18,
		hours = { 0.3, 0.35 },
		price = 2500,
		note = "a one-off cost; wages come only from the jobs they finish",
	},
	-- contracts: no price; paid per job finished
	{ id = "FixedContract", kind = "Contract", name = "Commercial contract", opens = 17, hours = { 0, 0 } },
	{
		id = "ServiceAgreement",
		kind = "Contract",
		name = "Recurring service agreement",
		opens = 19,
		hours = { 0, 0 },
	},
	-- growing a business (a second one is Cedarbrook's)
	{
		id = "BusinessUpgrade",
		kind = "Expansion",
		name = "Business expansion",
		opens = 20,
		hours = { 10, 15 },
	},
} :: { Entry }

Economy.byId = {} :: { [string]: Entry }
for _, entry in Economy.CATALOG do
	Economy.byId[entry.id] = entry
end

local function round(amount: number): number
	return math.floor(amount / Economy.PRICE_STEP + 0.5) * Economy.PRICE_STEP
end

-- The price range an entry's hours give at its level: (min, max). An approved price is both.
function Economy.priceRange(entry: Entry): (number, number)
	if entry.price then
		return entry.price, entry.price
	end
	local hourly = Economy.incomeAt(entry.opens)
	return round(entry.hours[1] * hourly), round(entry.hours[2] * hourly)
end

-- Whether a price set later sits in its entry's hours-of-play band.
function Economy.priceFits(entry: Entry, price: number): boolean
	local low, high = Economy.priceRange(entry)
	return price >= low and price <= high
end

-- How many hours of play a price is for a player at a level.
function Economy.hoursFor(price: number, level: number): number
	return price / Economy.incomeAt(level)
end

-- Commercial assignments: pay = the level's rate x the job's real length x a cargo factor. Bigger
-- vehicles pay back through bigger jobs, never through a multiplier on all pay.
Economy.CARGO_FACTORS = { Small = 1.0, Medium = 1.15, Large = 1.3 } :: { [string]: number }
-- The share of an hour that is paid work (the rest is travel, calls and choosing): the measured
-- Maplewood figure is close to this.
Economy.WORK_SHARE = 0.8

function Economy.assignmentPay(level: number, minutes: number, cargo: string?): number
	local factor = Economy.CARGO_FACTORS[cargo or "Small"] or 1
	local perWorkMinute = Economy.incomeAt(level) / 60 / Economy.WORK_SHARE
	return math.floor(perWorkMinute * minutes * factor + 0.5)
end

-- Employees: paid a share of each assignment THEY finish, nothing while idle, so a business can
-- never lose money by hiring and wages are always tied to revenue. (Julie, 2027-01-01) An employee gets 25% of what
-- the one stop they finish pays, never of the whole visit, and the company keeps 75%: of $280, $70 and $210. The same
-- for a second employee.
Economy.EMPLOYEE_SHARE = 0.25
-- An employee's stop is an ordinary-size job: never one that pays more than this, so that two employees on the dearest
-- jobs can't bring their owner too much (docs/business/CONTRACT_SUMS.md has the sums).
Economy.EMPLOYEE_MAX_STOP = 315
function Economy.employeeMay(pay: number): boolean
	return pay > 0 and pay <= Economy.EMPLOYEE_MAX_STOP
end
-- One employee's finished assignments an hour (they work at a steady Intermediate pace).
Economy.EMPLOYEE_JOBS_PER_HOUR = 6

-- (wage, owner's share) of one finished assignment.
function Economy.splitPay(pay: number): (number, number)
	local wage = math.floor(pay * Economy.EMPLOYEE_SHARE + 0.5)
	return wage, pay - wage
end

-- The owner's hourly income from employees: capped by the work actually available, so it grows
-- with employees only until the work runs out (no compounding).
function Economy.ownerHourly(employees: number, jobsAvailablePerHour: number, pay: number): number
	local jobs = math.min(employees * Economy.EMPLOYEE_JOBS_PER_HOUR, jobsAvailablePerHour)
	local _, owner = Economy.splitPay(pay)
	return jobs * owner
end

-- Contracts: a set number of jobs and a total, paid per job finished. No deposits to lose, no
-- penalty for leaving one (it just ends). No bids: every stop pays its own approved pay.
Economy.CONTRACT = {
	deposit = 0,
	paidPer = "Job",
	missedVisit = "Unpaid", -- a recurring agreement's missed visit is simply not paid
}

-- A company has no bank account of its own: what it earns is in the owner's Wallet, and its books only record it
-- (Util/CompanyRules).

-- Players can follow several professions and own several businesses (later: the second in Cedarbrook). No limit is
-- set until a district designs it.
Economy.SEVERAL_PROFESSIONS = true
Economy.SEVERAL_BUSINESSES = true

-- Deferred until business ownership is designed: each is a field, OFF, and needs approval to switch
-- on. Nothing in the game charges or pays any of these.
Economy.OPERATING_COSTS = {
	enabled = false,
	fuel = 0,
	maintenance = 0,
	insurance = 0,
	financing = 0,
	rent = 0,
	idleWages = 0,
}
Economy.OFFLINE_INCOME = { enabled = false, perHour = 0 }

-- (Proposed; needs approval before Westbridge levels are built) Regular XP earned at a district's
-- cap can take a player to the first level of the next district, never further: the XP counted
-- toward leveling is at most what that one level needs. Lifetime XP keeps all of it.
function Economy.bankedLevelXp(bankedXp: number, xpForNextLevel: number): number
	return math.clamp(bankedXp, 0, xpForNextLevel)
end

return Economy
