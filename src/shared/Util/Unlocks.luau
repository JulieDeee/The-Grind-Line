--!strict
-- What a player's level opens up: one list built from the game's own configs, so anything with an
-- unlock level shows up in the level-up card and the phone's badges by itself (UnlockService on
-- the server, UnlockController on the client).
--
-- Pure Luau: the configs come in as arguments, so Lune can test it. It needs only Format (money).
--
-- Each source turns its config into entries:
--   * apps (Config/Apps): an app whose screen is built (`available ~= false`);
--   * equipment and vehicles (Config/Items): on sale (`available`), with a price, gated by level
--     only, and from a tier that's built in Maplewood;
--   * opportunities: community events (Config/Events), and jobs some customer offers (Config/Jobs +
--     Config/NPCs) with their bigger routes and walks. Jobs are never on the card (Julie, 2026-12-25:
--     "we do not need to list the new jobs"): they're kept here so saves know them (`card = false`);
--   * taught courses (Config/Training), from the level they open at (Level 14's forklift course).
-- A future config (careers, businesses, properties, districts) adds one source below: its entries
-- then get the same card, badges and "only once" saving with no other change.

local Format = if script then require(script.Parent.Format) else (require :: any)("./Format")

local Unlocks = {}

export type Kind =
	"Milestone"
	| "App"
	| "Equipment"
	| "Vehicle"
	| "Home"
	| "Clothing"
	| "Course"
	| "Opportunity"

export type Entry = {
	key: string, -- saved: "App:Garage", "Item:ProMower", "Job:CarWash"; never rename
	kind: Kind,
	name: string,
	icon: string?, -- an emoji for the card
	level: number, -- the player level that unlocks it
	app: string, -- the phone app where it's seen (its Open button goes there)
	-- false: no badge on its app (new job types: Grind Line's badge is kept for missed calls)
	badge: boolean?,
	card: boolean?, -- false: saved as known, but never on the card nor in "Next: ..." (jobs)
	available: boolean, -- false: in the configs but not in the game yet (never announced)
	price: number?, -- equipment and vehicles
	currency: string?, -- "Cash" (default) or "Robux"
	detail: string?, -- one short line: a benefit, a pay range, what the app is for
	-- (Milestone 7.5) never credited quietly: a save that first meets the unlock system already past
	-- its level still gets its card once (a career milestone)
	always: boolean?,
	-- (Julie, 2026-12-25: 11 wall paintings) what comes out together is one line on the card (GROUPS)
	group: string?,
	each: boolean?, -- a group's line: its price is for each one
	shop: string?, -- and where in Shopping its Open button goes (ShopApps.show)
}

export type Sources = {
	apps: { any }?,
	items: { any }?,
	isItemTierActive: ((item: any) -> boolean)?,
	jobs: { [string]: any }?,
	npcs: { [string]: any }?,
	events: { any }?,
	milestones: { any }?, -- (Milestone 7.5) Config/Milestones
	courses: { any }?, -- (Level 14) Config/Training COURSES, once they're open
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

-- One line on the card for all of a group's new pieces, by the items' `cardGroup` (Config/Lifestyle).
Unlocks.GROUPS = {
	WallArt = {
		many = "wall paintings",
		icon = "🖼️",
		detail = "Framed, for any wall in your home.",
		shop = "WallArt",
	},
} :: { [string]: { many: string, icon: string, detail: string, shop: string } }

-- Where each kind of opportunity is seen.
Unlocks.JOB_APP = "GrindLine"
Unlocks.EVENT_APP = "Community"
Unlocks.ITEM_APP = "Shopping"
Unlocks.HOME_APP = "Home" -- furniture (Milestone 7.2)
Unlocks.COURSE_APP = "Skills" -- a taught course's credential, on the Career tab (Level 14)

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
			name = if home and item.collection then `{item.brand} {item.name}` else item.name,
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
			group = item.cardGroup,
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
			level = job.unlockLevel,
			app = Unlocks.JOB_APP,
			badge = false,
			card = false,
			-- (Level 12, 2026-12-24) a job still being timed (`pending`) isn't known yet; (Level 14) and one
			-- that needs a credential isn't opened by a level (Config/Training)
			available = not job.pending and job.credential == nil and (npcs == nil or offered[id] == true),
		})
		-- (Milestone 7A) bigger delivery routes at later levels
		for _, size in job.routeSizes or {} do
			if size.level > job.unlockLevel then
				table.insert(out, {
					key = `JobRoute:{id}:{size.level}`,
					kind = "Opportunity",
					name = `{job.displayName}: {size.packages} packages`,
					level = size.level,
					app = Unlocks.JOB_APP,
					badge = false,
					card = false,
					available = npcs == nil or offered[id] == true,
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
					level = size.level,
					app = Unlocks.JOB_APP,
					badge = false,
					card = false,
					available = npcs == nil or offered[id] == true,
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

-- (Level 14) A course taught at a place: the T&L Academy's forklift course is the first.
local function fromCourses(out: { Entry }, courses: { any })
	for _, course in courses do
		table.insert(out, {
			key = `Course:{course.id}`,
			kind = "Course",
			name = course.name,
			icon = "📜",
			level = course.level,
			app = Unlocks.COURSE_APP,
			available = true,
			detail = `Free at the {course.center}. Pass it and you're a {course.credential}.`,
		})
	end
end

local KIND_ORDER = {
	Milestone = 0,
	App = 1,
	Vehicle = 2,
	Equipment = 3,
	Home = 4,
	Clothing = 5,
	Course = 6,
	Opportunity = 7,
}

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
	if sources.courses then
		fromCourses(out, sources.courses)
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

-- What the card lists: everything but jobs.
function Unlocks.onCard(entries: { Entry }): { Entry }
	local out = {}
	for _, e in entries do
		if e.card ~= false then
			table.insert(out, e)
		end
	end
	return out
end

-- A group's line in place of its pieces.
local function groupLine(e: Entry, name: string): Entry
	local group = Unlocks.GROUPS[e.group :: string]
	return {
		key = `Group:{e.group}`,
		kind = e.kind,
		name = name,
		icon = group.icon,
		level = e.level,
		app = e.app,
		available = true,
		price = e.price,
		currency = e.currency,
		detail = group.detail,
		each = true,
		shop = group.shop,
	}
end

-- The card's lines: two or more of a group's pieces are one line, where the first of them was ("11 wall
-- paintings"), counting the ones on this card. Only for showing: the save keeps every piece's own key.
function Unlocks.joined(entries: { Entry }): { Entry }
	local counts: { [string]: number } = {}
	for _, e in entries do
		if e.group and Unlocks.GROUPS[e.group] then
			counts[e.group] = (counts[e.group] or 0) + 1
		end
	end
	local out: { Entry }, done: { [string]: boolean } = {}, {}
	for _, e in entries do
		local count = if e.group then counts[e.group] or 0 else 0
		if count < 2 then
			table.insert(out, e)
		elseif not done[e.group :: string] then
			done[e.group :: string] = true
			table.insert(out, groupLine(e, `{count} {Unlocks.GROUPS[e.group :: string].many}`))
		end
	end
	return out
end

-- The next level that opens something the card would list, and its first entry (for "Next at Level 13: Road Bike"). A
-- group by its own name, with no number: the player may have one of its pieces already.
function Unlocks.nextAfter(entries: { Entry }, level: number): (number?, Entry?)
	for _, e in entries do
		if e.available and e.card ~= false and e.level > level then
			if e.group and Unlocks.GROUPS[e.group] then
				return e.level, groupLine(e, `new {Unlocks.GROUPS[e.group].many}`)
			end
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
	return `{Format.cash(math.ceil(entry.price - cash))} more to go`, false
end

return Unlocks
