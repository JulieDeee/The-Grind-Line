--!strict
-- What a player's level opens up: one list built from the game's own configs, so anything with an
-- unlock level shows up in the level-up card and the phone's badges by itself (UnlockService on
-- the server, UnlockController on the client).
--
-- Pure Luau with no requires: the configs come in as arguments, so Lune can test it.
--
-- Each source turns its config into entries:
--   * apps (Config/Apps): an app whose screen is built (`available ~= false`);
--   * equipment and vehicles (Config/Items): on sale (`available`), with a price, gated by level
--     only, and from a tier that's built in Maplewood;
--   * opportunities: jobs some customer offers (Config/Jobs + Config/NPCs), bigger group dog walks
--     (a job's `pack` sizes), and community events (Config/Events).
-- A future config (careers, businesses, properties, districts) adds one source below: its entries
-- then get the same card, badges and "only once" saving with no other change.

local Unlocks = {}

export type Kind = "Milestone" | "App" | "Equipment" | "Vehicle" | "Home" | "Clothing" | "Opportunity"

export type Entry = {
	key: string, -- saved: "App:Garage", "Item:ProMower", "Job:CarWash"; never rename
	kind: Kind,
	name: string,
	icon: string?, -- an emoji for the card
	level: number, -- the player level that unlocks it
	app: string, -- the phone app where it's seen (its Open button goes there)
	-- false: on the card only, no badge on its app (new job types: Grind Line's badge is kept for
	-- missed calls)
	badge: boolean?,
	available: boolean, -- false: in the configs but not in the game yet (never announced)
	price: number?, -- equipment and vehicles
	currency: string?, -- "Cash" (default) or "Robux"
	detail: string?, -- one short line: a benefit, a pay range, what the app is for
	pay: number?, -- a job's pay, for a customer's line (Unlocks.byCustomer)
	-- (Milestone 7.5) never credited quietly: a save that first meets the unlock system already past
	-- its level still gets its card once (a career milestone)
	always: boolean?,
}

export type Sources = {
	apps: { any }?,
	items: { any }?,
	isItemTierActive: ((item: any) -> boolean)?,
	jobs: { [string]: any }?,
	npcs: { [string]: any }?,
	events: { any }?,
	milestones: { any }?, -- (Milestone 7.5) Config/Milestones
}

-- One line about each app, for the card.
Unlocks.APP_DETAIL = {
	Shopping = "Buy equipment, wallpapers and icon packs",
	Inventory = "Choose the equipment you use for each job",
	Community = "Join community events like the Running Club",
	Messages = "Messages from Maplewood",
	Garage = "Your vehicles: ride, bring here, put away",
	Skills = "Your professional experience and work history",
	Home = "Your home: furniture, decorations and properties",
} :: { [string]: string }

-- Where each kind of opportunity is seen.
Unlocks.JOB_APP = "GrindLine"
Unlocks.EVENT_APP = "Community"
Unlocks.ITEM_APP = "Shopping"
Unlocks.HOME_APP = "Home" -- furniture (Milestone 7.2)

local function fromApps(out: { Entry }, apps: { any })
	for _, app in apps do
		table.insert(out, {
			key = `App:{app.id}`,
			kind = "App",
			name = app.name,
			icon = app.icon,
			level = app.unlockLevel,
			app = app.id,
			available = app.available ~= false,
			detail = Unlocks.APP_DETAIL[app.id],
		})
	end
end

local function fromItems(out: { Entry }, items: { any }, tierActive: ((any) -> boolean)?)
	for _, item in items do
		local req = item.requires or {}
		-- only what a level opens: free Standard tools are everyone's, and items gated by a skill,
		-- certification or business level are announced by those systems when they come
		if item.price <= 0 or req.skill or req.certification or req.businessLevel then
			continue
		end
		local tierOk = if tierActive then tierActive(item) else true
		local home = item.category == "Furniture"
		local wear = item.wear ~= nil -- (Milestone 7.3) Threads clothing
		table.insert(out, {
			key = `Item:{item.id}`,
			kind = if item.category == "Vehicle" or item.category == "VehicleAccessory"
				then "Vehicle"
				elseif home then "Home"
				elseif wear then "Clothing"
				else "Equipment",
			-- furniture by its full name ("Urban Living Sofa"): the three collections share piece names
			name = if home then `{item.brand} {item.name}` else item.name,
			icon = if item.category == "Vehicle"
				then "🚲"
				elseif item.category == "VehicleAccessory" then "🧺"
				elseif home then "🛋️"
				elseif wear then "👕"
				else "🧰",
			level = req.level or 1,
			app = if home then Unlocks.HOME_APP else Unlocks.ITEM_APP,
			available = item.available == true and tierOk,
			price = item.price,
			currency = item.currency or "Cash",
			detail = item.benefits and item.benefits.summary or item.description,
		})
	end
end

local function fromJobs(out: { Entry }, jobs: { [string]: any }, npcs: { [string]: any }?)
	-- a job is only an opportunity if some customer offers it
	local offered: { [string]: boolean } = {}
	for _, npc in npcs or {} do
		for _, jobId in npc.jobs or {} do
			offered[jobId] = true
		end
	end
	for id, job in jobs do
		if type(job) ~= "table" or type(job.unlockLevel) ~= "number" then
			continue
		end
		table.insert(out, {
			key = `Job:{id}`,
			kind = "Opportunity",
			name = job.displayName,
			icon = "📞",
			level = job.unlockLevel,
			app = Unlocks.JOB_APP,
			badge = false,
			-- (Level 12, 2026-12-24) a job still being timed (`pending`) isn't announced
			available = not job.pending and (npcs == nil or offered[id] == true),
			detail = if job.routeSizes
				then `New calls: {job.routeSizes[1].packages} packages for about ${job.pay}`
				else `New calls: about ${job.pay} a job`,
			pay = job.pay,
		})
		-- (Milestone 7A) bigger delivery routes at later levels
		for _, size in job.routeSizes or {} do
			if size.level > job.unlockLevel then
				table.insert(out, {
					key = `JobRoute:{id}:{size.level}`,
					kind = "Opportunity",
					name = `{job.displayName}: {size.packages} packages`,
					icon = "📦",
					level = size.level,
					app = Unlocks.JOB_APP,
					badge = false,
					available = npcs == nil or offered[id] == true,
					detail = `Bigger routes: about ${size.pay} a route`,
				})
			end
		end
		-- bigger group walks at later levels
		for _, size in job.pack or {} do
			if size.level > job.unlockLevel then
				table.insert(out, {
					key = `JobPack:{id}:{size.level}`,
					kind = "Opportunity",
					name = `{job.displayName}: {size.dogs} dogs`,
					icon = "🐕",
					level = size.level,
					app = Unlocks.JOB_APP,
					badge = false,
					available = npcs == nil or offered[id] == true,
					detail = `Bigger walks: about ${size.pay} a walk`,
				})
			end
		end
	end
end

local function fromEvents(out: { Entry }, events: { any })
	for _, event in events do
		table.insert(out, {
			key = `Event:{event.id}`,
			kind = "Opportunity",
			name = event.displayName,
			icon = event.icon,
			level = event.requires and event.requires.level or 1,
			app = Unlocks.EVENT_APP,
			available = true,
			detail = event.blurb,
		})
	end
end

-- (Milestone 7.5) A career milestone (Maplewood Professional): the card shows it with its own look.
local function fromMilestones(out: { Entry }, milestones: { any })
	for _, m in milestones do
		table.insert(out, {
			key = `Milestone:{m.id}`,
			kind = "Milestone",
			name = m.name,
			icon = "🎓",
			level = m.level,
			app = m.app,
			badge = false, -- (its app's own entry gives the badge)
			available = true,
			detail = m.tagline,
			always = true,
		})
	end
end

local KIND_ORDER =
	{ Milestone = 0, App = 1, Vehicle = 2, Equipment = 3, Home = 4, Clothing = 5, Opportunity = 6 }

-- Every entry from the configs, by level, then kind, then price and name.
function Unlocks.build(sources: Sources): { Entry }
	local out: { Entry } = {}
	if sources.apps then
		fromApps(out, sources.apps)
	end
	if sources.items then
		fromItems(out, sources.items, sources.isItemTierActive)
	end
	if sources.jobs then
		fromJobs(out, sources.jobs, sources.npcs)
	end
	if sources.events then
		fromEvents(out, sources.events)
	end
	if sources.milestones then
		fromMilestones(out, sources.milestones)
	end
	table.sort(out, function(a, b)
		if a.level ~= b.level then
			return a.level < b.level
		elseif a.kind ~= b.kind then
			return KIND_ORDER[a.kind] < KIND_ORDER[b.kind]
		elseif (a.price or 0) ~= (b.price or 0) then
			return (a.price or 0) < (b.price or 0)
		end
		return a.key < b.key
	end)
	return out
end

-- What's open at this level and in the game now.
function Unlocks.openAt(entries: { Entry }, level: number): { Entry }
	local out = {}
	for _, e in entries do
		if e.available and e.level <= level then
			table.insert(out, e)
		end
	end
	return out
end

-- What a save meeting the unlock system for the first time is credited with quietly: everything open,
-- except entries that are always announced (a career milestone).
function Unlocks.quietAt(entries: { Entry }, level: number): { Entry }
	local out = {}
	for _, e in Unlocks.openAt(entries, level) do
		if not e.always then
			table.insert(out, e)
		end
	end
	return out
end

-- The milestone on a card, if any (its key's id).
function Unlocks.milestoneOf(entries: { Entry }): string?
	for _, e in entries do
		if e.kind == "Milestone" then
			return string.match(e.key, "^Milestone:(.+)$")
		end
	end
	return nil
end

-- What's open now that the player hasn't been told about (`known`: saved keys).
function Unlocks.fresh(entries: { Entry }, level: number, known: { [string]: any }): { Entry }
	local out = {}
	for _, e in Unlocks.openAt(entries, level) do
		if not known[e.key] then
			table.insert(out, e)
		end
	end
	return out
end

-- The card's lines. (Level 13) A Westbridge level opens dozens of jobs (58 lines at Level 11), so a
-- customer with more than one of them gets one line: how many, and what they pay. A job that several
-- customers call with (Maplewood's), and a customer's only new job, keep their own line.
function Unlocks.byCustomer(entries: { Entry }, npcs: { [string]: any }): { Entry }
	local owner: { [string]: string } = {}
	local shared: { [string]: boolean } = {}
	for npcId, npc in npcs do
		for _, jobId in npc.jobs or {} do
			if owner[jobId] and owner[jobId] ~= npcId then
				shared[jobId] = true
			end
			owner[jobId] = npcId
		end
	end
	local function customerOf(e: Entry): string?
		local jobId = string.match(e.key, "^Job:(.+)$")
		return if jobId and not shared[jobId] then owner[jobId] else nil
	end
	local theirs: { [string]: { Entry } } = {}
	for _, e in entries do
		local npcId = customerOf(e)
		if npcId then
			theirs[npcId] = theirs[npcId] or {}
			table.insert(theirs[npcId], e)
		end
	end
	local out: { Entry } = {}
	for _, e in entries do
		local npcId = customerOf(e)
		local list = npcId and theirs[npcId]
		if not npcId or not list or #list < 2 then
			table.insert(out, e)
		elseif list[1] == e then -- (where the first of them stood)
			local low, high = math.huge, 0
			for _, job in list do
				low, high = math.min(low, job.pay or 0), math.max(high, job.pay or 0)
			end
			local npc = npcs[npcId]
			local pay = if low == high then `about ${low} each` else `about ${low} to ${high} each`
			table.insert(out, {
				key = `Customer:{npcId}`,
				kind = "Opportunity",
				name = npc.displayName,
				icon = e.icon,
				level = e.level,
				app = e.app,
				badge = false,
				available = true,
				detail = `{string.match(npc.place, "^[^,]+")}: {#list} new jobs, {pay}`,
			})
		end
	end
	return out
end

-- The next level that opens something in the game, and its first entry (for "Next: ...").
function Unlocks.nextAfter(entries: { Entry }, level: number): (number?, Entry?)
	for _, e in entries do
		if e.available and e.level > level then
			return e.level, e
		end
	end
	return nil, nil
end

-- Badge counts by app, from the saved unseen keys ({ [key]: appId }).
function Unlocks.badges(unseen: { [string]: string }): { [string]: number }
	local out: { [string]: number } = {}
	for _, app in unseen do
		out[app] = (out[app] or 0) + 1
	end
	return out
end

-- The card's line for a price: "Can afford now" or "$X more to go" (cash only).
function Unlocks.affordText(entry: Entry, cash: number): (string?, boolean)
	if entry.price == nil then
		return nil, false
	elseif entry.currency == "Robux" then
		return "Robux item", false
	elseif cash >= entry.price then
		return "You can afford it", true
	end
	return `${math.ceil(entry.price - cash)} more to go`, false
end

return Unlocks
