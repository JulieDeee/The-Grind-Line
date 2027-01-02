-- Hiring, as the server will have it (docs/business/COMPANY_HIRING.md, sections 7 and 10), for the phone's pages
-- (Department 12). Gameplay's part isn't built yet, so this stands in for it on tests/companyserver.luau's server: once
-- CompanyService sends `team` itself, this file goes and the tests in tests/companypages.luau play on the real one.
--
-- What the phone needs from it is listed in docs/business/COMPANY_PAGES_PHONE.md.

local PEOPLE = { { "Ben", "ManHoodie" }, { "Nora", "WomanCardigan" }, { "Ruth", "WomanTote" } }
local WORK = { -- what they'd be given on a visit; the real one draws from the company's own jobs
	{ job = "Commons Flower Beds", npcId = "Tran", pay = 280, xp = 205 },
	{ job = "Corner Lawn Mowing", npcId = "Dawson", pay = 220, xp = 150 },
}

-- options: price, share, second. `s`: the company's server.
return function(s: any, options: { [string]: any }?): any
	local o = options or {}
	local t: any = { price = o.price or 2500, share = 25, level = 18, second = 20, places = 0, people = {} }
	local visits: { [string]: { any } } = {}
	for i, p in PEOPLE do
		t.people[i] = { id = p[1], name = p[1], look = p[2], here = false, stops = 0, earned = 0 }
	end
	local function working(): number
		local n = 0
		for _, p in t.people do
			n += if p.here then 1 else 0
		end
		return n
	end
	local function begun(): boolean
		for _, at in if s.company then s.company.contracts else {} do
			if at.begun then
				return true
			end
		end
		return false
	end
	-- what a view says besides the company's own
	function s.dress(view: any)
		if not view then
			return
		end
		local people = {}
		for _, p in t.people do
			table.insert(people, table.clone(p))
		end
		view.team = {
			level = t.level,
			second = t.second,
			places = t.places,
			free = t.places - working(),
			price = t.price,
			share = t.share,
			people = people,
		}
		view.places.board = view.places.desk
		for _, c in if view.company and view.company.contracts then view.company.contracts else {} do
			if c.begun and not visits[c.id] then
				local list = {}
				for _, p in t.people do
					if p.here then
						local w = WORK[#list + 1]
						local wages = math.floor(w.pay * t.share / 100)
						table.insert(list, {
							id = p.id,
							name = p.name,
							look = p.look,
							job = w.job,
							npcId = w.npcId,
							kept = w.pay - wages,
							wages = wages,
							xp = w.xp,
						})
					end
				end
				visits[c.id] = list
			elseif not c.begun then
				visits[c.id] = nil
			end
			c.team = if c.begun then visits[c.id] else nil
		end
	end
	local function person(id: string): any
		for _, p in t.people do
			if p.id == id then
				return p
			end
		end
		return nil
	end
	local steps: { [string]: (request: any) -> string? } = {}
	function steps.Hire(request): string?
		local p = person(request.person)
		local pays = if t.places > working() then 0 else t.price
		if not p then
			return "That didn't work. Please try again"
		elseif p.here then
			return `{p.name} works for you already`
		elseif working() == 2 then
			return "Two is the most for now"
		elseif t.away then
			return "Come to the jobs board at the Enterprise Center"
		elseif request.price ~= pays then
			return "The price has changed"
		elseif s.cash < pays then
			return "You don't have enough cash"
		end
		if pays > 0 then
			s.cash -= pays
			t.places += 1
		end
		p.here = true
		return nil
	end
	function steps.LetGo(request): string?
		if begun() then
			return "Finish this visit first"
		end
		person(request.person).here = false
		return nil
	end
	t.asked = {}
	local act = s.act
	function s.act(action: string, request: any): any
		if not steps[action] then
			return act(action, request)
		end
		table.insert(t.asked, { action = action, person = request.person, price = request.price })
		local message = steps[action](request)
		return { ok = message == nil, message = message, view = s.view() }
	end
	-- a visit begins, and its last stop is done
	function t.began()
		local _, c = next(s.view().company.contracts)
		s.update("TeamBegan", { team = c.team })
		t.work = c.team
	end
	function t.done()
		for _, h in t.work do
			local p = person(h.id)
			p.stops += 1
			p.earned += h.kept
		end
		s.update("TeamDone", { team = t.work })
	end
	return t
end
