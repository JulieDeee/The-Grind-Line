--!strict
-- The homes a player can own (Gameplay, 2026-12-27; docs/world/HOME_BUYING_PLAN.md, approved by Julie the
-- same day, and docs/world/HOME_BUYING_SAVE_AND_STEPS.md).
--
--   * Everyone has the studio (Config/Lifestyle). It's free, forever, and never for sale.
--   * The 28 homes for sale are Westbridge's, by kind: level and price are the kind's. The other five are
--     where customers live. Any number of players can own the same address; each sees their own inside.
--   * A home is only for sale once its rooms are written (Config/HomePlans), so this list opens home by home
--     with no other change. An id never changes: it's the save's key, and the model's HomeId in the map.
--   * Levels.HOMES_FOR_SALE is the one switch. Off, this module knows the studio and nothing else, and a
--     home somebody already owns is left alone in their save (Util/HomeLayout.shown).
--
-- Homes.get(id) gives a home in Lifestyle.HOMES's shape, with its rooms' places named "<Room>.<Place>".
-- No Roblox APIs, so Lune tests it.

local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")
local Lifestyle = if script then require(script.Parent.Lifestyle) else (require :: any)("./Lifestyle")
-- Residential's rooms and places. In tools/ until they're put in Config in a Studio turn: change the
-- second path then. Without them no home is ready, so none is for sale.
local HomePlans: any = nil
if script then
	local module = script.Parent:FindFirstChild("HomePlans")
	HomePlans = if module then require(module) else nil
else
	HomePlans = (require :: any)("../../../tools/westbridge-build/HomePlans")
end

local Homes = {}

export type Kind = {
	id: string,
	group: "Condo" | "Townhome" | "House", -- what Mr. Lockwood calls about, and the page's headings
	level: number,
	price: number, -- cash, the whole price
}

export type Sale = {
	id: string,
	kind: string,
	group: string,
	level: number,
	price: number,
	name: string, -- "Condo A2", "5 Linden Court"
	place: string?, -- the building, for a condo
	storey: string?, -- "2nd floor"
	district: string,
	order: number,
}

-- Prices and levels: approved by Julie on 2026-12-27 ("yes too all"), cash only.
Homes.KINDS = {
	{ id = "CondoA", group = "Condo", level = 16, price = 20000 },
	{ id = "CondoB", group = "Condo", level = 16, price = 28000 },
	{ id = "Townhome", group = "Townhome", level = 18, price = 45000 },
	{ id = "House", group = "House", level = 20, price = 80000 },
} :: { Kind }

Homes.GROUPS = { "Condo", "Townhome", "House" }

-- Trading a home in for a dearer one: built and tested, and off for players until Julie decides what a home
-- gives back (Data/HomeSave.tradeInValue; she's thinking about homes gaining value, 2026-12-27). Off, no page
-- offers it and the server refuses it. Keeping both homes doesn't need it.
Homes.TRADE_IN = false

local DISTRICT = "Westbridge"
local CONDOS = "Linden Court Apartments"
local STOREYS = { "Ground floor", "2nd floor", "2nd floor", "3rd floor", "3rd floor" }

local KIND_BY_ID: { [string]: Kind } = {}
for _, kind in Homes.KINDS do
	KIND_BY_ID[kind.id] = kind
end

Homes.LIST = {} :: { Sale }
local SALES: { [string]: Sale } = {}
local function add(kindId: string, id: string, name: string, place: string?, storey: string?)
	local kind = KIND_BY_ID[kindId]
	local sale: Sale = {
		id = id,
		kind = kindId,
		group = kind.group,
		level = kind.level,
		price = kind.price,
		name = name,
		place = place,
		storey = storey,
		district = DISTRICT,
		order = #Homes.LIST + 1,
	}
	table.insert(Homes.LIST, sale)
	SALES[id] = sale
end
for n = 2, 5 do -- (A1 is Ms. Young's)
	add("CondoA", `LindenApartmentsA{n}`, `Condo A{n}`, CONDOS, STOREYS[n])
end
for n = 1, 5 do
	add("CondoB", `LindenApartmentsB{n}`, `Condo B{n}`, CONDOS, STOREYS[n])
end
for n = 1, 14 do
	if n ~= 7 then -- (Mr. Ellis's)
		add("Townhome", string.format("LindenCourt%02d", n), `{n} Linden Court`)
	end
end
for n = 4, 9 do -- (1 to 3 are Mrs. Chen's, Ms. Vasquez's and Mrs. Bennett's)
	add("House", `WillowCrescent{n}`, `{n} Willow Crescent`)
end

-- Whether homes are for sale at all: the one switch.
function Homes.open(): boolean
	return Levels.HOMES_FOR_SALE == true
end

-- A home's rooms (Residential's plan as drawn), or nil until they're written.
function Homes.plan(id: string): any
	local entry = HomePlans and HomePlans.HOMES[id]
	return entry and HomePlans.PLANS[entry.plan] or nil
end

-- What a home costs and needs, or nil: not for sale (now, yet, or ever).
function Homes.sale(id: unknown): Sale?
	local sale = if type(id) == "string" then SALES[id] else nil
	if not sale or not Homes.open() or not Homes.plan(sale.id) then
		return nil
	end
	return sale
end

-- Every home for sale now, in the list's order.
function Homes.forSale(): { Sale }
	local out = {}
	for _, sale in Homes.LIST do
		if Homes.sale(sale.id) then
			table.insert(out, sale)
		end
	end
	return out
end

-- The groups with nothing for sale yet, and the level each opens at: the page's "Coming later".
function Homes.later(): { { group: string, level: number } }
	local ready: { [string]: boolean } = {}
	for _, sale in Homes.forSale() do
		ready[sale.group] = true
	end
	local out = {}
	for _, group in Homes.GROUPS do
		local level: number? = nil
		for _, kind in Homes.KINDS do
			if kind.group == group then
				level = math.min(level or kind.level, kind.level)
			end
		end
		if not ready[group] and level then
			table.insert(out, { group = group, level = level })
		end
	end
	return out
end

-- "DressingTable" -> "Dressing table"; the studio's places keep the names they have.
local NAMES: { [string]: string } = {}
for _, spot in (Lifestyle.HOMES[Lifestyle.FIRST_HOME] :: any).spots do
	NAMES[spot.id] = spot.name
end
local function nameOf(kind: string): string
	if NAMES[kind] then
		return NAMES[kind]
	end
	local words = string.gsub(kind, "(%l)(%u)", "%1 %2")
	return string.sub(words, 1, 1) .. string.lower(string.sub(words, 2))
end

-- The plan's places in the shape layouts use (Util/HomeLayout), the living room's first. A place not on
-- an approved drawing yet (`proposed`) isn't used, nor one that stands on another piece (`on`), until
-- layouts can take it away with that piece.
local function placesOf(plan: any, mirrored: boolean): ({ any }, { any })
	local rooms = {}
	for _, room in plan.rooms do
		table.insert(rooms, if room.id == "Living" then 1 else #rooms + 1, room)
	end
	local function list(field: string): { any }
		local out = {}
		for _, room in rooms do
			local seen: { [string]: number } = {}
			for _, p in room[field] do
				if p.proposed or p.on then
					continue
				end
				seen[p.kind] = (seen[p.kind] or 0) + 1
				local n = seen[p.kind]
				table.insert(out, {
					id = `{room.id}.{p.id}`,
					name = if n > 1 then `{nameOf(p.kind)} {n}` else nameOf(p.kind),
					kind = p.kind,
					room = room.id,
					storey = room.storey,
					x = if mirrored then -p.x else p.x,
					z = p.z,
					w = p.w,
					d = p.d,
					height = p.height,
					faceX = if mirrored and p.faceX ~= 0 then -p.faceX else p.faceX,
					faceZ = p.faceZ,
				})
			end
		end
		return out
	end
	return list("spots"), list("decor")
end

local made: { [string]: any } = {}

-- A home this server can show: the studio, or one for sale. nil for anything else, a home from a newer
-- version included.
function Homes.get(id: unknown): any
	local studio = Lifestyle.home(id)
	if studio then
		return studio
	end
	local sale = Homes.sale(id)
	if not sale then
		return nil
	end
	if not made[sale.id] then
		local entry = HomePlans.HOMES[sale.id]
		local spots, decor = placesOf(Homes.plan(sale.id), entry.mirrored == true)
		made[sale.id] = {
			id = sale.id,
			name = sale.name,
			address = sale.place or sale.name,
			homeType = sale.group,
			district = sale.district,
			kind = sale.kind,
			level = sale.level,
			plan = entry.plan,
			mirrored = entry.mirrored == true,
			spots = spots,
			decor = decor,
		}
	end
	return made[sale.id]
end

return Homes
