--!strict
-- (Level 17, off) A player's own company: what kinds there are, the ready names, the contracts and what it all
-- costs (docs/business/COMPANY_STEP_1.md; the words are COMPANY_PAGES.md's, approved by Julie "so far",
-- docs/world/APPROVALS_2026-12-31.md items 13 and 16). What's saved and the rules for it are in
-- Util/CompanyRules; CompanyService runs it.
--
-- A contract is three visits, and a visit is a few stops: ordinary jobs of Config/Jobs that the customer already
-- calls about, at their own pay and XP. A contract adds nothing to either.
--
-- **Never take a kind, a contract or a unit out of these lists, and never rename an id:** they're saved by it, and
-- a company with one this server doesn't know is left alone until a server that does (CompanyRules.find). One
-- that shouldn't be signed any more gets `levels = nil`.
--
-- Pure data, no Roblox APIs, so it can be unit-tested with Lune.

local Jobs = require("./Jobs")
local Levels = require("./Levels")
local Properties = require("./Properties")

export type Kind = {
	id: string,
	name: string,
	skill: string, -- the jobs whose biggest skill this is, Customer Service left out (Companies.kindOf)
	level: number,
}
export type Stop = { jobId: string, name: string }
export type Visit = { name: string?, stops: { Stop } } -- `name`: only where the visits differ
export type Contract = {
	id: string,
	kind: string,
	npcId: string, -- who signs it, and who every one of its stops is for
	name: string,
	line: string, -- what they say when it's offered
	visits: { Visit }, -- three; or one, which is then done three times
	-- From which level to which it can be signed: where every stop still rings for the player (the six-level window,
	-- Calls.inWindow; a test checks). One that's signed may be finished later than that. nil: not any more.
	levels: { number }?,
	first: { number }?, -- its kind's first contract, for a player at one of these levels
	before: { [string]: string }?, -- this stop waits for that one, while that one's free (job ids)
}

local Companies = {}

-- The one switch (Config/Levels). Off: every step is refused, and nothing reads or writes `Companies` in a save.
function Companies.open(): boolean
	return Levels.COMPANIES == true
end

Companies.LEVEL = 17
Companies.PRICES = { register = 2000, unit = 3000 }
Companies.JOBS_FIRST = 10 -- finished jobs of a kind, before a company can do that kind
Companies.VISITS = 3 -- in every contract
Companies.BETWEEN = 3 -- other finished jobs between two visits
Companies.SECOND_CONTRACT_LEVEL = 19 -- two contracts at once from then on; one before
Companies.OFFERS = 2 -- at the most, at one time
Companies.LINES = 20 -- jobs in the books' list
Companies.NEXT_STOP_SECONDS = Properties.NEXT_STOP_SECONDS

-- How the Wallet's line for a job in the company's books is saved: "Job, Company: Lawn Mowing". Its name goes in as the
-- list is sent (EconomyService.setWording), so after a rename the older lines show the new one.
Companies.WALLET = "Job, Company"

function Companies.contractsAt(level: number): number
	return if level >= Companies.SECOND_CONTRACT_LEVEL then 2 else 1
end

-- How much of a saved company this server knows. A later version that saves more in one writes its own number on it,
-- as `Needs` (hiring at Level 18: 2), and a server that knows less leaves that company alone (Util/CompanyRules).
Companies.SAVE = 1

-- Who works there (Level 18 on; docs/business/COMPANY_HIRING.md). While the player does a visit, each employee does one
-- job of their own, and it's done with the visit's last stop: 25% of its pay is their wage, the company keeps 75%
-- (Economy.splitPay), and the player gets all of its XP (Julie, 2027-01-01). Util/CompanyRules has the rules.
-- **Nobody can be hired yet:** that step isn't built. Three townspeople to choose from, in a navy hoodie, a mustard cardigan
-- and a rust jacket (Julie, 2027-01-01): `look` is one of Config/Pedestrians' TEMPLATES, never the helper's. Never rename an
-- id: they're saved by it, and a company with somebody this server doesn't know is left alone.
Companies.PEOPLE = {
	{ id = "Ben", name = "Ben", look = "ManHoodie" },
	{ id = "Nora", name = "Nora", look = "WomanCardigan" },
	{ id = "Ruth", name = "Ruth", look = "WomanTote" },
} :: { { id: string, name: string, look: string } }
Companies.personById = {} :: { [string]: { id: string, name: string, look: string } }
for _, person in Companies.PEOPLE do
	Companies.personById[person.id] = person
end
Companies.EMPLOYEES = 2 -- at the most
-- What they can be given: a job that opened at this level or later and pays this much or more (Economy.employeeMay has
-- the most).
Companies.EMPLOYEE_JOBS = { level = 13, least = 220 }

----------------------------------------------------------------------------------------------------
-- What a company does
----------------------------------------------------------------------------------------------------

-- In the order the desk shows them. A job with two biggest skills belongs to the first of them here.
Companies.KINDS = {
	{ id = "Grounds", name = "Grounds Care", skill = "Landscaping", level = 17 },
	{ id = "Cleaning", name = "Cleaning", skill = "Cleaning", level = 17 },
	{ id = "Property", name = "Property Care", skill = "PropertyMaintenance", level = 17 },
	-- (It has no contracts and no ready names yet. It's shown, as coming at 18 too, once there's one to sign.)
	{ id = "CarCare", name = "Car Care", skill = "AutomotiveCare", level = 18 },
} :: { Kind }
Companies.kindById = {} :: { [string]: Kind }
for _, kind in Companies.KINDS do
	Companies.kindById[kind.id] = kind
end

-- Setting up an event is no company's kind, though its biggest skill is Property Maintenance: a wedding isn't
-- painting or washing. (Every step of it is furniture put in its place, or taken away.)
local function isEvent(job: any): boolean
	for _, step in job.steps or {} do
		if step.surface ~= "Layout" then
			return false
		end
	end
	return job.steps ~= nil and #job.steps > 0
end

local kindOfJob: { [string]: string } = {}
for jobId, job in Jobs :: any do
	local skills = if type(job) == "table" then job.skills else nil
	if type(skills) == "table" and not isEvent(job) then
		local most = 0
		for skill, amount in skills do
			if skill ~= "CustomerService" then
				most = math.max(most, amount)
			end
		end
		for _, kind in Companies.KINDS do
			if most > 0 and skills[kind.skill] == most then
				kindOfJob[jobId] = kind.id
				break
			end
		end
	end
end

-- The kind of company a job is for, or nil: deliveries, dogs and events are no company's.
function Companies.kindOf(jobId: string): string?
	return kindOfJob[jobId]
end

----------------------------------------------------------------------------------------------------
-- Names
----------------------------------------------------------------------------------------------------

Companies.NAME = { shortest = 3, longest = 20 }
Companies.NAME_SECONDS = 60 -- one typed name a minute goes to Roblox's filter, as Roblox asks (its chat guidelines)

-- Ready ones, six for each kind: always there, also when Roblox's filter can't be reached.
Companies.READY = {} :: { { id: string, name: string, kind: string } }
Companies.readyById = {} :: { [string]: { id: string, name: string, kind: string } }
local READY: { [string]: { string } } = {
	Grounds = {
		"Long Lawn Company",
		"Green Gate Grounds",
		"Clover Grounds Care",
		"Creekside Lawn Care",
		"Tall Oak Grounds",
		"First Light Lawns",
	},
	Cleaning = {
		"Blue Bucket Cleaning",
		"Sunny Side Cleaning",
		"Clear Pane Cleaning",
		"Good Broom Cleaning",
		"Bright Day Cleaning",
		"Top Shelf Cleaning",
	},
	Property = {
		"Fresh Coat Care",
		"Red Brick Care",
		"Steady Hand Care",
		"Front Porch Care",
		"Good Fence Care",
		"Square Corner Care",
	},
}
for _, kind in Companies.KINDS do
	for _, name in READY[kind.id] or {} do
		local ready = { id = (string.gsub(name, "%W", "")), name = name, kind = kind.id }
		table.insert(Companies.READY, ready)
		Companies.readyById[ready.id] = ready
	end
end

----------------------------------------------------------------------------------------------------
-- The contracts
----------------------------------------------------------------------------------------------------

-- A stop's short name where the job's own doesn't say enough in a list, or says too much.
local SHORT: { [string]: string } = {
	CenterLobbyWindows = "Lobby and front windows",
	CenterClassroom = "Classroom and forecourt",
	CenterTestRoom = "Test room and leaves",
	CenterOpenHouse = "Open house",
	BandstandLawns = "Bandstand lawns",
	TrailGrounds = "Trail grounds",
	TravelCenterInside = "Restrooms, store, windows",
	TravelCenterGrounds = "Forecourt, truck parking",
	TownHallGrounds = "Town Hall's forecourt",
	TownHallCare = "Lawn, leaves, 20 windows",
	CreekTrailLeaves = "Creek trail leaves",
	CommerceBikeLanePainting = "Commerce Way bike lane",
	GatewayBikeLanePainting = "Gateway Drive bike lane",
}
local function stop(jobId: string): Stop
	local job = (Jobs :: any)[jobId]
	return { jobId = jobId, name = SHORT[jobId] or (if job then job.displayName else jobId) }
end
local function visit(...: string): { Visit }
	local stops = {}
	for _, jobId in { ... } do
		table.insert(stops, stop(jobId))
	end
	return { { stops = stops } }
end
-- A whole property is a visit of its own, with its own names.
local function properties(...: string): { Visit }
	local visits = {}
	for _, id in { ... } do
		local property = Properties.byId[id]
		local stops = {}
		for _, jobId in property.stops do
			table.insert(stops, { jobId = jobId, name = property.names[jobId] })
		end
		table.insert(visits, { name = property.name, stops = stops })
	end
	return visits
end

-- The order matters: of two offered as often, the first here comes first. Those with a job that isn't built or
-- approved yet (ParkPaths, ParkLawns, SquareWash and SittingAreaCare: docs/gameplay/JOB_LIST_BY_LEVEL.md) are
-- offered by themselves once it is (Companies.ready).
Companies.CONTRACTS = {
	{
		id = "FernwayProperties",
		kind = "Grounds",
		npcId = "Langford",
		name = "Fernway's properties",
		line = "The crescent, the apartments and the townhomes. Look after all three for me, one visit at a time.",
		visits = properties("WillowCrescent", "LindenApartments", "LindenTownhomes"),
		levels = { 17, 20 },
		first = { 17, math.huge },
	},
	{
		id = "NewPark",
		kind = "Grounds",
		npcId = "Langford",
		name = "The new park",
		line = "The neighborhood park is ours to look after now. Its paths and its big lawn need somebody steady.",
		visits = visit("ParkPaths", "ParkLawns"),
		levels = { 17, 22 },
	},
	{
		id = "CityParks",
		kind = "Grounds",
		npcId = "Tran",
		name = "The city's parks",
		line = "The bandstand's lawns and the trail grow faster than I can keep up! Would your company take them on?",
		visits = visit("BandstandLawns", "TrailGrounds"),
		levels = { 17, 20 },
	},
	{
		id = "CommunityCenter",
		kind = "Cleaning",
		npcId = "Collins",
		name = "The Community Center",
		line = "The center is busy all week, and it shows! I'd love one company to keep the whole place shining.",
		visits = visit("CenterLobbyWindows", "CenterClassroom", "CenterTestRoom"),
		levels = { 17, 17 }, -- (from 18 the open house does the lobby and its windows)
		first = { 17, 17 },
		before = { CenterClassroom = "CenterTestRoom" }, -- the leaves come off the front walk before it's washed
	},
	{
		id = "CommunityCenterOpenHouse",
		kind = "Cleaning",
		npcId = "Collins",
		name = "The Community Center",
		line = "The center is busy all week, and it shows! I'd love one company to keep the whole place shining.",
		visits = visit("CenterTestRoom", "CenterOpenHouse"),
		levels = { 18, 22 },
		first = { 18, math.huge },
		before = { CenterOpenHouse = "CenterTestRoom" },
	},
	{
		id = "TravelCenter",
		kind = "Cleaning",
		npcId = "Dawson",
		name = "The Travel Center",
		line = "We never close, so we never stop needing a clean. Inside first, then the forecourt.",
		visits = visit("TravelCenterInside", "TravelCenterGrounds"),
		levels = { 17, 18 },
		before = { TravelCenterGrounds = "TravelCenterInside" },
	},
	{
		id = "TownHallLanes",
		kind = "Property",
		npcId = "Bennett",
		name = "Town Hall and the bike lanes",
		line = "The mayor wants Town Hall and the bike lanes kept in good order. I'd sooner sign with one company.",
		visits = visit("TownHallGrounds", "CommerceBikeLanePainting", "GatewayBikeLanePainting"),
		levels = { 17, 18 },
		first = { 17, 18 },
	},
	{
		id = "TrailAndSquare",
		kind = "Property",
		npcId = "Tran",
		name = "The creek trail and the square",
		line = "Leaves on the trail, footprints all over the square! Could your company see to both for me?",
		visits = visit("CreekTrailLeaves", "SquareWash"),
		levels = { 17, 19 },
	},
	{
		id = "TownHallSquare",
		kind = "Property",
		npcId = "Bennett",
		name = "Town Hall and Bridge Square",
		line = "Town Hall's lawn and windows, and the tables on the square. I'd feel better with a company I know.",
		visits = visit("TownHallCare", "SittingAreaCare"),
		levels = { 18, 20 },
		first = { 19, math.huge },
	},
} :: { Contract }
Companies.byId = {} :: { [string]: Contract }
for _, contract in Companies.CONTRACTS do
	Companies.byId[contract.id] = contract
end

-- The visit that's number `n` of a contract.
function Companies.visit(contract: Contract, n: number): Visit
	return contract.visits[n] or contract.visits[1]
end

-- Every job in any of a contract's visits.
function Companies.jobsOf(contract: Contract): { [string]: boolean }
	local out = {}
	for _, one in contract.visits do
		for _, s in one.stops do
			out[s.jobId] = true
		end
	end
	return out
end

-- Does this server have all its jobs (`built`), and are they all approved and open (`ready`)?
function Companies.built(contract: Contract): boolean
	for jobId in Companies.jobsOf(contract) do
		if (Jobs :: any)[jobId] == nil then
			return false
		end
	end
	return true
end
function Companies.ready(contract: Contract): boolean
	if not Companies.built(contract) then
		return false
	end
	for jobId in Companies.jobsOf(contract) do
		if (Jobs :: any)[jobId].pending then
			return false
		end
	end
	return true
end

-- A kind's first contract, for a player at this level.
function Companies.first(kind: string, level: number): Contract?
	for _, contract in Companies.CONTRACTS do
		local first = contract.first
		if contract.kind == kind and first and level >= first[1] and level <= first[2] then
			return contract
		end
	end
	return nil
end

----------------------------------------------------------------------------------------------------
-- Places, and what callers say
----------------------------------------------------------------------------------------------------

-- The desks are service points in the Westbridge Enterprise Center (docs/world/ENTERPRISE_CENTER_PLAN.md, the six
-- desks): an invisible part with these attributes, on the public side of the counter.
Companies.DESKS = {
	Registration = {
		place = "EnterpriseCenter",
		service = "BusinessRegistration",
		text = "Register a company",
	},
	Contracts = { place = "EnterpriseCenter", service = "CommercialContracts", text = "Look at contracts" },
} :: { [string]: { place: string, service: string, text: string } }
Companies.CENTER = "the Enterprise Center" -- as the guide calls it
Companies.REACH = 8 -- the button shows from here
Companies.NEAR = 14 -- and what it opens works from here

-- The small units on Commerce Way (docs/world/DOWNTOWN_SITES_17_18_22.md section 3), not built yet. Each door gets a
-- service point like the desks': PlaceId "BusinessUnits", Service "Unit1" to "Unit6". Any number of players can have
-- the same one.
Companies.UNITS = {} :: { { id: string, name: string, street: string } }
Companies.unitById = {} :: { [string]: { id: string, name: string, street: string } }
Companies.UNIT_PLACE = "BusinessUnits"
for i = 1, 6 do
	local unit = { id = `Unit{i}`, name = `Unit {i}`, street = "Commerce Way" }
	table.insert(Companies.UNITS, unit)
	Companies.unitById[unit.id] = unit
end

-- Mr. Langford's call at Level 17.
Companies.CALLER = "Langford"
Companies.CALL =
	"Time you had your own company! Register at the Enterprise Center. I'll be your first customer, if you like."
Companies.WAY_WAIT = Properties.VISIT_WAIT -- other calls wait this long, at most, for a player on the way there
Companies.CARD_WAIT = Properties.CARD_WAIT -- and this long while a card is open at a desk

-- Customers who know the company's name: now and then on an ordinary call of its kind, in place of their greeting.
Companies.GREETINGS = {
	"Is this {company}? It's {customer}. {need}",
	"Hello, {company}! {customer} here. {need}",
	"I was hoping {company} would pick up! It's {customer}. {need}",
}
Companies.GREETING_SHARE = 0.25
Companies.GREETING_JOBS = 2 -- only from somebody they've worked for this often
Companies.GREETING_LETTERS = 230 -- a longer one doesn't fit a phone held upright, so it isn't used for that call

return Companies
