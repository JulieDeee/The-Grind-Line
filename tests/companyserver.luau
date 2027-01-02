-- The server's part of a player's own company, for the phone's pages (Department 12's tests/companyphone.luau and
-- tests/companypages.luau): the game's own CompanyService, CallService and EconomyService, off Studio, with the
-- company's switch on. It took the place of the stand-in the pages were first drawn on (Gameplay, 2026-12-31).
--
-- Jobs are what's pretended here: a stop is begun, and finished when a test says so. The real ones, from the walk
-- there to the Wallet, are tests/company.luau's. Two things differ from the game: the new park's contract has two
-- other jobs while its own aren't built, and a name may be checked more than once a minute.

local roblox = require("@lune/roblox")
local Sandbox = require("./server-sandbox")
local V = roblox.Vector3

local DESK = V.new(100, 5, 20)
local STREET = V.new(100, 5, 300)
local UNITS = {}
for n = 1, 6 do
	UNITS[`Unit{n}`] = V.new(140, 5, 60 * n)
end

-- One town for them all: each server asked for is another player in it.
local town: any = nil
local playing: any = nil
local filter = "on"
local taken = false
local units: { any }? = nil -- the game's own list, kept while a test plays a town where none is built
local jobs: { [any]: any } = {}

local function build(): any
	local completed, ended = {}, {}
	local world: any
	local function rules(): any
		return world.require("src/Shared/Util/CompanyRules")
	end
	local function tell(player: any)
		local job = jobs[player]
		local service = world.service("CompanyService")
		world.require("src/Shared/Net").event("JobUpdate"):FireClient(
			player,
			if job
				then {
					jobId = job.jobId,
					npcId = job.npcId,
					stop = job.stop,
					company = service.view(player).company.name,
				}
				else nil
		)
	end
	local JobService = {
		siteFor = function(_, jobId: string): string
			return jobId
		end,
		isFree = function(): boolean
			return not taken
		end,
		distanceTo = function(): number
			return 0 -- (so stops come in the contract's own order)
		end,
		reserve = function(): boolean
			return true
		end,
		getJob = function(player: any): any
			return jobs[player]
		end,
		onJob = function(player: any): boolean
			return jobs[player] ~= nil and not jobs[player].stop.free
		end,
		between = function(player: any): boolean
			return jobs[player] ~= nil and jobs[player].stop.free
		end,
		onCompleted = function(fn: any)
			table.insert(completed, fn)
		end,
		onEnded = function(fn: any)
			table.insert(ended, fn)
		end,
	}
	function JobService.begin(player: any, call: any)
		local stop = rules().stopInfo(world.data[player], call.visit, call.jobId, world.epoch)
		stop.free = true
		jobs[player] = { jobId = call.jobId, npcId = call.npcId, visit = call.visit, stop = stop }
		tell(player)
	end
	local function over(player: any, finished: boolean, reason: string)
		jobs[player] = nil
		tell(player)
		for _, fn in ended do
			fn(player, finished, reason)
		end
	end
	function JobService.putAside(player: any): boolean
		if not JobService.between(player) then
			return false
		end
		over(player, false, "Later")
		return true
	end
	-- a job's end, as JobService.complete has it: paid, and in the company's books with the save's next step
	function JobService.finish(player: any, job: any)
		local pay = job.pay or world.config("Jobs")[job.jobId].pay
		world.service("EconomyService").addCash(player, pay, `Job: {job.jobId}`)
		local noted = rules().jobDone(
			world.data[player],
			{ jobId = job.jobId, npcId = job.npcId, pay = pay, visit = job.visit },
			math.floor(world.epoch + world.clock)
		)
		for _, fn in completed do
			fn(player, { jobId = job.jobId, npcId = job.npcId, company = noted })
		end
		if jobs[player] == job then
			over(player, true, "Finished")
		end
	end

	world = Sandbox.new({
		real = { "EconomyService", "CallService", "CompanyService" },
		services = {
			JobService = JobService,
			ReputationService = {
				getStars = function(): number
					return 30
				end,
			},
			ContactService = {
				history = function(): any
					return { jobsDone = 0 }
				end,
			},
		},
		engine = {
			TextService = {
				FilterStringAsync = function(_, text: string)
					if filter == "off" then
						error("the filter can't be reached")
					end
					return {
						GetNonChatStringForBroadcastAsync = function()
							return if text:lower():find("rude") then "####" else text
						end,
					}
				end,
			},
		},
		patch = {
			Levels = function(source: string): string
				source = source:gsub("\nLevels%.LEVEL_16 = %a+\n", "\nLevels.LEVEL_16 = true\n")
				source = source:gsub("\nLevels%.COMPANIES = %a+\n", "\nLevels.COMPANIES = true\n")
				source = source:gsub("and Levels%.LEVEL_16 then 16\n", "and Levels.LEVEL_16 then 20\n")
				return (
					source:gsub(
						"\nexport type LevelInfo",
						"\nfor n = 16, 19 do\n\tLevels.XP_TO_NEXT[n] = 9000\nend\nexport type LevelInfo",
						1
					)
				)
			end,
			Companies = function(source: string): string
				source =
					source:gsub('visit%("ParkPaths", "ParkLawns"%)', 'visit("LindenParking", "TownhomeLawn")')
				-- (Car Care's own contracts aren't written yet: one stands in, so the desk says what comes at 18)
				source = source:gsub(
					"\nCompanies%.CONTRACTS = {\n",
					'%0{ id = "SpaRounds", kind = "CarCare", npcId = "Delgado", name = "The Auto Spa\'s rounds", line = "",'
						.. ' visits = visit("FleetWashRoute", "FleetWashRouteSix"), levels = { 18, 20 } },\n'
				)
				return (source:gsub("Companies%.NAME_SECONDS = 60", "Companies.NAME_SECONDS = 0"))
			end,
			-- (as the engine does it: a deferred thread runs after this one)
			CompanyService = function(source: string): string
				return (source:gsub("task%.defer%(", "task.delay(0, "))
			end,
		},
		prepare = function(w: any)
			local function point(at: any, place: string, service: string)
				w.part("ServicePoint", at.X, at.Y, at.Z, { PlaceId = place, Service = service })
			end
			point(DESK, "EnterpriseCenter", "BusinessRegistration")
			point(DESK, "EnterpriseCenter", "CommercialContracts")
			for id, at in UNITS do
				point(at, "BusinessUnits", id)
			end
		end,
	})
	world.finish = JobService.finish
	return world
end

-- options: level, cash, jobs { [kind]: finished }, units = false (none is built yet)
return function(options: { [string]: any }?): any
	local o = options or {}
	town = town or build()
	local world = town
	if playing then
		jobs[playing] = nil
		world.leave(playing)
	end
	filter, taken = "on", false
	local companies = world.config("Companies")
	local prices = companies.PRICES
	prices.register = 2000
	companies.NAME_SECONDS = 0
	units = units or companies.UNITS
	companies.UNITS = if o.units == false then {} else units
	world.epoch = 1798700000 - world.clock -- (Dec 31, 2026, whatever the clock has been through)

	local levels = world.config("Levels")
	local data = {}
	for key, value in world.require("src/Server/Data/Template") do
		data[key] = if type(value) == "table" then table.clone(value) else value
	end
	local done = o.jobs or { Grounds = 14, Cleaning = 6, Property = 11, CarCare = 0 }
	data.TotalXP, data.Cash, data.Stars = levels.xpToReach(o.level or 17), o.cash or 24300, 30
	data.Bank = { Transactions = {} }
	data.Stats.ByJob = {
		LawnMowing = done.Grounds,
		WindowCleaning = done.Cleaning,
		FencePainting = done.Property,
		CarWash = done.CarCare,
	}
	data.Contacts, data.Unlocks = {}, { Started = true, Known = {} }
	local player = world.join(data, DESK)
	playing = player
	local service = world.service("CompanyService")

	local s: any = {}
	local sent, seen = {}, #world.sent
	-- what this player's phone was sent: the company's, and the job's
	local function catchUp()
		world.advance(0.01) -- (what was put off until after the last step)
		while seen < #world.sent do
			seen += 1
			local one = world.sent[seen]
			if one.player == player and (one.name == "CompanyUpdate" or one.name == "JobUpdate") then
				if one.name == "CompanyUpdate" and s.dress then
					s.dress(one.args[2])
				end
				table.insert(sent, one)
			end
		end
	end
	local function saved(): any
		local all = data.Companies
		return if all and all.List then all.List["1"] else nil
	end
	local get: { [string]: () -> any } = {
		sent = function()
			return sent
		end,
		cash = function()
			return data.Cash
		end,
		invite = function()
			local invite = if data.Companies then data.Companies.Invite else nil
			return if not invite
				then ""
				elseif invite.Answer ~= "" then invite.Answer
				elseif invite.Rings > 0 then "Heard"
				else ""
		end,
		price = function()
			return prices
		end,
		job = function()
			return jobs[player]
		end,
		company = function()
			local company = saved()
			if not company then
				return nil
			end
			local contracts = {}
			for id, at in company.Contracts do
				contracts[id] = { visit = at.Visit, begun = at.Started, done = at.Done }
			end
			return setmetatable({
				name = service.view(player).company.name,
				kind = company.Kind,
				contracts = contracts,
				books = setmetatable({}, {
					-- (what was kept is worked out from it)
					__newindex = function(_, what: string, amount: number)
						if what == "wages" then
							company.Books.Wages, company.Books.Week.Wages = amount, amount
						end
					end,
				}),
			}, {
				__newindex = function(_, what: string)
					assert(what == "unknown", what)
					company.Kind = "Later" -- (a kind this server doesn't know)
				end,
			})
		end,
	}
	local set: { [string]: (v: any) -> () } = {
		cash = function(v)
			data.Cash = v
		end,
		filter = function(v)
			filter = v
		end,
		taken = function(v)
			taken = v
		end,
		-- how long after one typed name the next may be checked
		nameSeconds = function(v)
			companies.NAME_SECONDS = v
		end,
		-- where they stand: "desk", a unit's id, or anywhere else
		here = function(v)
			local at = if v == "desk" then DESK else UNITS[v] or STREET
			world.moveTo(player, at.X, at.Y, at.Z)
		end,
	}
	setmetatable(s, {
		__index = function(_, key)
			return if get[key] then get[key]() else nil
		end,
		__newindex = function(_, key, value)
			if set[key] then
				set[key](value)
			else
				rawset(s, key, value)
			end
		end,
	})
	s.asked = {}
	s.allowed = {} -- names the filter has let through
	function s.wait(seconds: number)
		world.advance(seconds)
	end
	-- (`s.dress`: what a later level's server adds to a view, while it isn't built: tests/companyteam.luau)
	function s.view(): any
		local view = service.view(player)
		if s.dress then
			s.dress(view)
		end
		return view
	end
	function s.tell(name: string, ...)
		catchUp()
		table.insert(sent, { name = name, args = table.pack(...) })
	end
	function s.update(why: string, extra: any?)
		if why == "Call" then
			-- (he's calling now, if he wasn't yet; the phone hears it in the test's words)
			if service.callIfDue(player) then
				catchUp()
				table.remove(sent)
			end
		end
		s.tell("CompanyUpdate", why, s.view(), extra)
	end
	function s.act(action: string, request: any): any
		table.insert(s.asked, action)
		local result = service.act(player, action, request)
		if s.dress then
			s.dress(result.view)
		end
		if action == "CheckName" and result.ok then
			s.allowed[request.name] = true
		end
		catchUp()
		return result
	end
	-- a job is finished: a visit's stop, or any other
	function s.finish(other: { npcId: string, pay: number }?)
		world.finish(
			player,
			if other then { jobId = "LawnMowing", npcId = other.npcId, pay = other.pay } else jobs[player]
		)
		catchUp()
	end
	-- and the next one begins, about five seconds later
	function s.follow()
		world.advance(world.config("Companies").NEXT_STOP_SECONDS + 0.2)
		catchUp()
	end
	catchUp()
	table.clear(sent) -- (joining told the phone how things stand, before there was one)
	return s
end
