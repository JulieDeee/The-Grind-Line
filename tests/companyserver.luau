-- A stand-in for the server's part of a player's own company (Level 17, not built yet), so the phone's pages can
-- be used off Studio (Department 12). It answers GetCompany and CompanyAct as docs/business/COMPANY_STEP_1.md
-- says they will: its refusals, in its order and words, and what every step changes. It isn't the game's: once
-- Gameplay's own is there, tests/companypages.luau runs on that one and this file goes.
--
-- Jobs' names and pay are Config/Jobs'; who signs what, and the ready names, are the documents'.

local Jobs = require("../src/shared/Config/Jobs")

local KINDS = {
	{
		id = "Grounds",
		name = "Grounds Care",
		level = 17,
		first = "Langford",
		firstName = "Fernway's properties",
	},
	{ id = "Cleaning", name = "Cleaning", level = 17, first = "Collins", firstName = "The Community Center" },
	{
		id = "Property",
		name = "Property Care",
		level = 17,
		first = "Bennett",
		firstName = "Town Hall and the bike lanes",
	},
	{ id = "CarCare", name = "Car Care", level = 18, first = "Dawson", firstName = "" },
}
local READY = {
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
local CONTRACTS = {
	{
		id = "FernwayProperties",
		kind = "Grounds",
		npcId = "Langford",
		name = "Fernway's properties",
		line = "The crescent, the apartments and the townhomes. Look after all three for me, one visit at a time.",
		visits = {
			{
				name = "Willow Crescent",
				jobs = { "WillowYardsOneToThree", "WillowYardsFourToSix", "WillowYardsSevenToNine" },
			},
			{ name = "Linden Court Apartments", jobs = { "LindenCourtyard", "LindenBeds", "LindenParking" } },
			{ name = "Linden Court Townhomes", jobs = { "TownhomeLawn", "TownhomeGardens" } },
		},
	},
	{
		id = "NewPark",
		kind = "Grounds",
		npcId = "Langford",
		name = "The new park",
		line = "The neighborhood park is ours to look after now. Its paths and its big lawn need somebody steady.",
		visits = { { jobs = { "LindenParking", "TownhomeLawn" } } }, -- (its own two jobs aren't built yet)
	},
	{
		id = "CityParks",
		kind = "Grounds",
		npcId = "Tran",
		name = "The city's parks",
		line = "The bandstand's lawns and the trail grow faster than I can keep up! Would your company take them on?",
		visits = { { jobs = { "BandstandLawns", "TrailGrounds" } } },
	},
	{
		id = "CommunityCenter",
		kind = "Cleaning",
		npcId = "Collins",
		name = "The Community Center",
		line = "The center is busy all week, and it shows! I'd love one company to keep the whole place shining.",
		visits = { { jobs = { "CenterLobbyWindows", "CenterClassroom", "CenterTestRoom" } } },
	},
	{
		id = "TownHallLanes",
		kind = "Property",
		npcId = "Bennett",
		name = "Town Hall and the bike lanes",
		line = "The mayor wants Town Hall and the bike lanes kept in good order. I'd sooner sign with one company.",
		visits = { { jobs = { "TownHallGrounds", "CommerceBikeLanePainting", "GatewayBikeLanePainting" } } },
	},
}

local function visitOf(contract: any, i: number): any
	return contract.visits[i] or contract.visits[1]
end

local function stopOf(jobId: string): any
	local def = (Jobs :: any)[jobId]
	local name = def.displayName
	return {
		jobId = jobId,
		name = string.match(name, "^[^:]+: (.+)$") or name,
		pay = def.pay,
		xp = def.xp,
	}
end

-- options: level, cash, jobs { [kind]: finished }, at (os.time()), money (how cash is written)
return function(options: { [string]: any }?): any
	local o = options or {}
	local s: any = {
		open = true,
		level = o.level or 17,
		cash = o.cash or 24300,
		jobs = o.jobs or { Grounds = 14, Cleaning = 6, Property = 11, CarCare = 0 },
		at = o.at or 1798700000,
		price = { register = 2000, unit = 3000 },
		filter = "on", -- or "off"
		here = "desk", -- where they stand: "desk", a unit's id, or anywhere else
		invite = "",
		allowed = {}, -- names the filter has let through on this visit
		company = nil,
		paid = {}, -- the Wallet's own lines
		job = nil, -- the stop, or any other job, that's under way: { stop = {…} } or {}
		sent = {},
		asked = {},
	}
	local money = o.money

	local function contractOf(id: string): any
		for _, c in CONTRACTS do
			if c.id == id then
				return c
			end
		end
		return nil
	end
	local function openOf(id: string?): any
		return s.company and s.company.contracts[id or ""]
	end

	function s.offers(): { string }
		local c = s.company
		local mine = {}
		for i, one in CONTRACTS do
			if one.kind == c.kind and not c.contracts[one.id] then
				table.insert(mine, { id = one.id, at = i, times = c.finished[one.id] or 0 })
			end
		end
		local first = nil
		for _, one in CONTRACTS do
			if one.kind == c.kind then
				first = one.id
				break
			end
		end
		if next(c.contracts) then
			return {}
		elseif not c.over[first] then
			return { first }
		end
		table.sort(mine, function(a, b)
			return if a.times == b.times then a.at < b.at else a.times < b.times
		end)
		local out = {}
		for i = 1, math.min(2, #mine) do
			out[i] = mine[i].id
		end
		return out
	end

	local function company(): any
		local c = s.company
		if not c then
			return nil
		elseif c.unknown then
			return { id = "1", kind = c.kind, unknown = true }
		end
		local contracts, offers, finished, wall = {}, {}, {}, {}
		for _, def in CONTRACTS do
			local at = c.contracts[def.id]
			if at then
				local visit = visitOf(def, at.visit)
				local stops, pay, left = {}, 0, 0
				for _, id in visit.jobs do
					local stop = stopOf(id)
					stop.done = at.done[id] == true
					pay += stop.pay
					left += if stop.done then 0 else stop.pay
					table.insert(stops, stop)
				end
				table.insert(contracts, {
					id = def.id,
					name = def.name,
					npcId = def.npcId,
					visit = at.visit,
					of = 3,
					visitName = visit.name,
					begun = at.begun,
					next = at.next,
					stops = stops,
					pay = pay,
					left = left,
				})
			end
			if c.finished[def.id] then
				table.insert(finished, {
					id = def.id,
					name = def.name,
					npcId = def.npcId,
					times = c.finished[def.id],
				})
			end
		end
		for _, id in s.offers() do
			local def = contractOf(id)
			local visits, all = {}, 0
			for i = 1, 3 do
				local visit = visitOf(def, i)
				local stops, pay = {}, 0
				for _, jobId in visit.jobs do
					local stop = stopOf(jobId)
					pay += stop.pay
					table.insert(stops, stop)
				end
				all += pay
				table.insert(visits, { name = visit.name, stops = stops, pay = pay })
			end
			table.insert(offers, {
				id = id,
				name = def.name,
				npcId = def.npcId,
				line = def.line,
				visits = visits,
				pay = all,
			})
		end
		for npcId, jobs in c.wall do
			table.insert(wall, { npcId = npcId, jobs = jobs })
		end
		table.sort(wall, function(a, b)
			return if a.jobs == b.jobs then a.npcId < b.npcId else a.jobs > b.jobs
		end)
		return {
			id = "1",
			kind = c.kind,
			name = c.name,
			since = c.since,
			unit = c.unit,
			wait = c.wait,
			contracts = contracts,
			offers = offers,
			finished = finished,
			books = {
				week = table.clone(c.books),
				all = table.clone(c.books),
				lines = table.clone(c.lines),
			},
			wall = wall,
		}
	end

	function s.view(): any
		if not s.open then
			return { open = false }
		end
		local kinds, ready = {}, {}
		for _, k in KINDS do
			table.insert(kinds, {
				id = k.id,
				name = k.name,
				level = k.level,
				jobs = s.jobs[k.id] or 0,
				need = 10,
				first = k.first,
				firstName = k.firstName,
			})
			for _, name in READY[k.id] or {} do
				table.insert(ready, { id = name:gsub("%W", ""), name = name, kind = k.id })
			end
		end
		return {
			open = true,
			level = s.level,
			cash = s.cash,
			prices = { register = s.price.register, unit = s.price.unit },
			kinds = kinds,
			ready = ready,
			invite = { answer = s.invite },
			company = company(),
			places = {
				desk = { name = "the Enterprise Center", at = { 100, 5, 20 }, radius = 10 },
				unit = if s.company and s.company.unit
					then { name = s.company.unit.name, at = { 140, 5, 60 }, radius = 8 }
					else { name = "Commerce Way", at = { 150, 5, 60 }, radius = 8 },
			},
		}
	end

	-- what the phone is told (tests/companyphone.luau hands it on)
	function s.tell(name: string, ...)
		table.insert(s.sent, { name = name, args = table.pack(...) })
	end
	function s.update(why: string, extra: any?)
		s.tell("CompanyUpdate", why, s.view(), extra)
	end

	local function no(reason: string, message: string): any
		return { ok = false, reason = reason, message = message }
	end
	local WAY = "Register your company first, at the Enterprise Center"
	local BROKEN = no("Unknown", "That didn't work. Please try again")
	local function short(price: number): any
		return no("Funds", `You need {money(price - s.cash)} more`)
	end

	local function checked(request: any): (string?, any)
		if request.ready ~= nil then
			for _, names in READY do
				for _, name in names do
					if (name:gsub("%W", "")) == request.ready then
						return name, nil
					end
				end
			end
			return nil, BROKEN
		elseif not s.allowed[request.name] then
			return nil, no("Name", "That name can't be used. Try another")
		end
		return request.name, nil
	end

	local function kindOf(id: string): any
		for _, k in KINDS do
			if k.id == id then
				return k
			end
		end
		return nil
	end
	local function kindOpen(id: string): any
		local k = kindOf(id)
		if k.level > s.level then
			return no("Kind", `Opens at Level {k.level}`)
		end
		local left = 10 - (s.jobs[id] or 0)
		return if left > 0 then no("Jobs", `{left} more {k.name:lower()} jobs first`) else nil
	end

	local STEPS: { [string]: (any) -> any } = {}
	function STEPS.Answer(request)
		s.invite = request.answer
		return { ok = true }
	end
	function STEPS.CheckName(request)
		local name = request.name
		if #name:gsub("[^%w]", "") < 3 then
			return no("Short", "A little longer, please: 3 letters at least")
		elseif utf8.len(name) > 20 then
			return no("Long", "20 letters at the most")
		elseif name:find("[^%w &'%-%.]") then
			return no("Letters", "Letters, numbers, spaces and & ' - . only")
		elseif s.filter == "off" then
			return no(
				"NoFilter",
				"Names can't be checked right now. Pick a ready one, and change it later for free"
			)
		elseif name:lower():find("rude") then
			return no("Name", "That name can't be used. Try another")
		end
		s.allowed[name] = true
		return { ok = true }
	end
	function STEPS.Register(request)
		if s.company then
			return no("Owned", "You already have a company")
		elseif s.level < 17 then
			return no("Level", "Opens at Level 17")
		elseif s.here ~= "desk" then
			return no("NotHere", "Come to the registration desk at the Enterprise Center")
		end
		local refused = kindOpen(request.kind)
		if refused then
			return refused
		end
		local name, wrong = checked(request)
		if not name then
			return wrong
		elseif request.price ~= s.price.register then
			return no("Changed", "The price has changed. Please have another look")
		elseif s.cash < request.price then
			return short(request.price)
		end
		s.cash -= request.price
		table.insert(s.paid, { reason = "Company: registration", amount = -request.price })
		s.company = {
			kind = request.kind,
			name = name,
			since = s.at,
			wait = 0,
			contracts = {},
			finished = {},
			over = {}, -- finished or ended once
			books = { jobs = 0, visits = 0, came = 0, wages = 0, kept = 0 },
			lines = {},
			wall = {},
		}
		s.update("Registered")
		return { ok = true }
	end
	function STEPS.Unit(request)
		if s.company.unit then
			return no("HaveUnit", "You already have a unit")
		elseif s.here ~= request.unit then
			return no("NotHere", "Come to the unit's door")
		elseif request.price ~= s.price.unit then
			return no("Changed", "The price has changed. Please have another look")
		elseif s.cash < request.price then
			return short(request.price)
		end
		s.cash -= request.price
		table.insert(s.paid, { reason = "Company: the unit", amount = -request.price })
		s.company.unit =
			{ id = request.unit, name = request.unit:gsub("(%a)(%d)", "%1 %2"), street = "Commerce Way" }
		return { ok = true }
	end
	function STEPS.Sign(request)
		if openOf(request.contract) then
			return no("Signed", "You've signed this one")
		elseif next(s.company.contracts) then
			return no("Full", "Finish the contract you have first")
		elseif not table.find(s.offers(), request.contract) then
			return no("NotOffered", "That contract isn't open right now")
		end
		s.company.contracts[request.contract] = { visit = 1, begun = false, done = {} }
		return { ok = true }
	end
	local function begin(id: string)
		local at, def = openOf(id), contractOf(id)
		local visit = visitOf(def, at.visit)
		local jobId, i, total = nil, 1, 0
		for n, one in visit.jobs do
			total += (Jobs :: any)[one].pay
			if not at.done[one] and not jobId then
				jobId, i = one, n
			end
		end
		at.begun, at.next = true, nil
		s.job = {
			jobId = jobId,
			contract = id,
			npcId = def.npcId,
			stop = {
				id = id,
				name = visit.name or def.name,
				stop = stopOf(jobId).name,
				at = i,
				of = #visit.jobs,
				total = total,
				free = true,
			},
		}
		s.tell("JobUpdate", { jobId = jobId, npcId = def.npcId, stop = s.job.stop, company = s.company.name })
	end
	function STEPS.Start(request)
		local at = openOf(request.contract)
		if not at then
			return no("NoContract", "Sign a contract first")
		elseif not at.begun and s.company.wait > 0 then
			local n = s.company.wait
			return no("Wait", `Ready after {n} more {if n == 1 then "job" else "jobs"}`)
		elseif s.job then
			return no("OnJob", "Finish this job first")
		elseif s.taken then
			return no("Taken", "Somebody's working at every stop that's left. Try again in a few minutes")
		end
		begin(request.contract)
		return { ok = true }
	end
	function STEPS.Later()
		if s.job and not s.job.stop.free then
			return no("OnJob", "Finish this job first")
		end
		s.job = nil
		for _, at in s.company.contracts do
			at.next = nil
		end
		s.tell("JobUpdate", nil)
		return { ok = true }
	end
	local function used(at: any, id: string): boolean
		at.done, at.begun, at.next = {}, false, nil
		at.visit += 1
		s.company.wait = 3
		if at.visit > 3 then
			s.company.contracts[id] = nil
			s.company.over[id] = true
			return true
		end
		return false
	end
	function STEPS.Skip(request)
		local at = openOf(request.contract)
		if not at then
			return no("NoContract", "Sign a contract first")
		elseif not at.begun then
			return no("NotBegun", "This visit hasn't started")
		elseif s.job then
			return no("OnJob", "Finish this job first")
		end
		used(at, request.contract)
		return { ok = true }
	end
	function STEPS.End(request)
		local at = openOf(request.contract)
		if not at then
			return no("NoContract", "Sign a contract first")
		elseif s.job then
			return no("OnJob", "Finish this job first")
		end
		if at.begun then
			s.company.wait = 3
		end
		s.company.contracts[request.contract] = nil
		s.company.over[request.contract] = true
		return { ok = true }
	end
	function STEPS.Rename(request)
		local name, wrong = checked(request)
		if name == s.company.name then
			return no("Same", "That's its name already")
		elseif not name then
			return wrong
		end
		s.company.name = name
		return { ok = true }
	end
	function STEPS.Kind(request)
		if request.kind == s.company.kind then
			return no("Same", "That's its kind already")
		elseif next(s.company.contracts) then
			return no("Contract", "Between contracts only: finish or end yours first")
		elseif s.here ~= "desk" then
			return no("NotHere", "Come to the registration desk at the Enterprise Center")
		end
		local refused = kindOpen(request.kind)
		if refused then
			return refused
		end
		s.company.kind = request.kind
		return { ok = true }
	end

	function s.act(action: string, request: any): any
		table.insert(s.asked, action)
		if not s.open then
			return no("Closed", "Companies aren't open yet")
		elseif not STEPS[action] then
			return BROKEN
		elseif not s.company and not table.find({ "Answer", "CheckName", "Register" }, action) then
			return no("Company", WAY)
		elseif s.company and s.company.unknown then
			return no("Newer", "Your company is safe. Try again later")
		end
		local result = STEPS[action](request or {})
		result.view = s.view()
		return result
	end

	-- a job is finished: a visit's stop, or any other
	function s.finish(other: { npcId: string, name: string, pay: number, kind: string }?)
		local c = s.company
		local function book(name: string, npcId: string, pay: number)
			c.books.jobs += 1
			c.books.came += pay
			c.books.kept += pay
			c.wall[npcId] = (c.wall[npcId] or 0) + 1
			table.insert(c.lines, 1, { at = s.at, name = name, npcId = npcId, came = pay })
			c.lines[21] = nil
		end
		if other then
			s.cash += other.pay
			if c then
				c.wait = math.max(0, c.wait - 1)
				if other.kind == c.kind then
					book(other.name, other.npcId, other.pay)
				end
				s.update("Books")
			end
			return
		end
		local job = s.job
		local at, def = openOf(job.contract), contractOf(job.contract)
		local pay = (Jobs :: any)[job.jobId].pay
		s.job = nil
		s.cash += pay
		at.done[job.jobId] = true
		book((Jobs :: any)[job.jobId].displayName, def.npcId, pay)
		s.tell("JobUpdate", nil)
		if job.stop.at < job.stop.of then
			at.next = true
		elseif used(at, job.contract) then
			c.finished[job.contract] = (c.finished[job.contract] or 0) + 1
			c.books.visits += 1
			local all = 0
			for i = 1, 3 do
				for _, id in visitOf(def, i).jobs do
					all += (Jobs :: any)[id].pay
				end
			end
			s.update("Finished", { name = def.name, npcId = def.npcId, pay = all })
			return
		else
			c.books.visits += 1
		end
		s.update("Stop")
	end
	-- and the next one begins, about five seconds later
	function s.follow()
		for id, at in s.company.contracts do
			if at.next then
				begin(id)
				s.update("Stop")
			end
		end
	end
	return s
end
