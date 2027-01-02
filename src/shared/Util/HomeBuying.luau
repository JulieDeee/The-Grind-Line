--!strict
-- What the home buying pages say (Department 12; docs/gameplay/HOME_BUYING_PAGES.md, the pages Julie
-- approved on 2026-12-27), worked out from what the server sent and the config. Nothing is decided
-- here: the server checks every purchase again.
--
-- Rules the pages keep:
--   * what's shown is what's paid: a trade-in's amount, a look's price and the money left come from
--     the server's answer and the config, never from a number typed into a page;
--   * a button that can't be used says why ("You need $3,700 more");
--   * a furniture place is listed only once a piece for it is on sale;
--   * no hurry: no countdowns, no "only one left". Cash only.
--
-- Pure Luau: no Roblox APIs, so Lune tests it (tests/run, "Home buying").

local Format = if script then require(script.Parent.Format) else (require :: any)("./Format")
local InteriorRecord = if script
	then require(script.Parent.InteriorRecord)
	else (require :: any)("./InteriorRecord")
local Interiors = if script
	then require(script.Parent.Parent.Config.Interiors)
	else (require :: any)("../Config/Interiors")

local HomeBuying = {}

-- A home for sale, as GetHomeMarket sends it (docs/gameplay/HOME_BUYING_SERVER.md, section 2).
export type Sale = {
	id: string,
	kind: string, -- "CondoA"
	group: string, -- "Condo": a Realty kind
	name: string, -- "Condo A2", "5 Linden Court"
	place: string?, -- "Linden Court Apartments"
	floor: string?, -- "2nd floor"
	district: string?,
	level: number,
	price: number,
	owned: boolean,
	fits: number, -- how many of the player's pieces have a place here
	pieces: number, -- how many they have
}
export type Trade = { id: string, name: string, value: number } -- `value`: what it gives back today
export type Market = {
	open: boolean,
	homes: { Sale }, -- in the order to show them
	later: { { group: string, level: number } },
	trade: { Trade },
	missing: { { kind: string, price: number } }, -- the bed and the sofa they don't have yet
	canCall: boolean, -- Mr. Lockwood waits for the player to ring him
	callGroup: string?, -- and what about
}
-- One of the player's homes, as HomeUpdate sends it (section 4).
export type Own = {
	spots: { [string]: string }, -- place id -> piece id
	decor: { [string]: string },
	record: InteriorRecord.Record, -- its paint and floors
	met: boolean, -- the design visit: met Ms. Costa, and the rooms done
	rooms: { [string]: boolean },
	boughtAt: number?,
}
type Kind = { id: string, name: string, plural: string, about: string? }

local function text(v: unknown): string?
	return if type(v) == "string" and v ~= "" then v else nil
end
local function whole(v: unknown, default: number): number
	return if type(v) == "number" and v == v and v >= 0 and v < math.huge then math.floor(v) else default
end
local function map(v: unknown): { [any]: any }
	return if type(v) == "table" then v :: any else {}
end
local function pairsOf(v: unknown): { [string]: string }
	local out = {}
	for key, value in map(v) do
		if type(key) == "string" and type(value) == "string" then
			out[key] = value
		end
	end
	return out
end

-- The market as the pages may read it, with anything odd left out, so no page can break on it.
function HomeBuying.market(raw: unknown): Market
	local r = map(raw)
	local out: Market = {
		open = r.open == true,
		homes = {},
		later = {},
		trade = {},
		missing = {},
		canCall = map(r.lockwood).canCall == true,
		callGroup = text(map(r.lockwood).group),
	}
	for _, h in map(r.homes) do
		local id, name, group, price = text(map(h).id), text(map(h).name), text(map(h).group), map(h).price
		if id and name and group and type(price) == "number" and price > 0 then
			table.insert(out.homes, {
				id = id,
				kind = text(h.kind) or group,
				group = group,
				name = name,
				place = text(h.place),
				floor = text(h.floor),
				district = text(h.district),
				level = whole(h.level, 1),
				price = whole(price, 0),
				owned = h.owned == true,
				fits = whole(h.fits, 0),
				pieces = whole(h.pieces, 0),
			})
		end
	end
	for _, l in map(r.later) do
		local group = text(map(l).group)
		if group then
			table.insert(out.later, { group = group, level = whole(l.level, 1) })
		end
	end
	for _, t in map(r.trade) do
		local id, name, value = text(map(t).id), text(map(t).name), map(t).value
		if id and name and type(value) == "number" and value > 0 then
			table.insert(out.trade, { id = id, name = name, value = whole(value, 0) })
		end
	end
	for _, m in map(r.missing) do
		local kind, price = text(map(m).kind), map(m).price
		if kind and type(price) == "number" and price > 0 then
			table.insert(out.missing, { kind = kind, price = whole(price, 0) })
		end
	end
	return out
end

-- The player's homes, the same way.
function HomeBuying.homes(raw: unknown): { [string]: Own }
	local out = {}
	for id, h in map(raw) do
		if type(id) == "string" then
			local rooms = {}
			for room, done in map(map(h).rooms) do
				if type(room) == "string" and done == true then
					rooms[room] = true
				end
			end
			local bought = map(h).boughtAt
			out[id] = {
				spots = pairsOf(map(h).spots),
				decor = pairsOf(map(h).decor),
				record = {
					Look = text(map(h).look) or "",
					Changes = pairsOf(map(h).changes),
					Bought = InteriorRecord.boughtOf({ Bought = map(h).bought }), -- (metal finishes paid for)
				},
				met = map(h).met == true,
				rooms = rooms,
				boughtAt = if type(bought) == "number" then bought else nil,
			}
		end
	end
	return out
end

function HomeBuying.find(market: Market?, homeId: string?): Sale?
	for _, h in if market then market.homes else {} do
		if h.id == homeId then
			return h
		end
	end
	return nil
end

----------------------------------------------------------------------------------------------------
-- A home's own words
----------------------------------------------------------------------------------------------------

local function counted(n: number, one: string, many: string?): string
	return if n == 1 then `1 {one}` else `{n} {many or one .. "s"}`
end

local function has(uses: { string }, use: string): boolean
	return table.find(uses, use) ~= nil
end

local function isBedroom(room: any): boolean
	return string.sub(room.uses[1] or "", 1, 7) == "Bedroom"
end

-- "a", "a and b", "a, b and c"
function HomeBuying.joined(words: { string }): string
	if #words < 2 then
		return words[1] or ""
	end
	return `{table.concat(words, ", ", 1, #words - 1)} and {words[#words]}`
end

-- "1 bedroom", counted from the home's plan.
function HomeBuying.bedrooms(plan: any?): string?
	local n = 0
	for _, room in if plan then plan.rooms else {} do
		if isBedroom(room) then
			n += 1
		end
	end
	return if n > 0 then counted(n, "bedroom") else nil
end

-- Under a home's name on its card: "1 bedroom · 2nd floor".
function HomeBuying.short(home: { floor: string? }, plan: any?): string
	local parts = {}
	table.insert(parts, HomeBuying.bedrooms(plan))
	table.insert(
		parts,
		home.floor or (if plan and plan.storeys > 1 then counted(plan.storeys, "floor") else nil)
	)
	return table.concat(parts, " · ")
end

-- Where it is: "Linden Court Apartments, 2nd floor", or its district.
function HomeBuying.where(home: Sale): string
	if home.place then
		return if home.floor then `{home.place}, {home.floor}` else home.place
	end
	return home.district or ""
end

-- "Linden Court Apartments, Westbridge"
function HomeBuying.address(place: string?, name: string, district: string?): string
	local at = if place ~= name then place else nil
	return if at and district then `{at}, {district}` else at or district or ""
end

-- The rooms, in a sentence, from the plan: "1 bedroom, 1 bathroom, a living room with its kitchen, a
-- dining end and a balcony".
function HomeBuying.about(plan: any?): string
	if not plan then
		return ""
	end
	local parts = {}
	table.insert(parts, HomeBuying.bedrooms(plan))
	local baths = 0
	for _, room in plan.rooms do
		if room.uses[1] == "Bathroom" or room.uses[1] == "EnSuite" then
			baths += 1
		end
	end
	if baths > 0 then
		table.insert(parts, counted(baths, "bathroom"))
	end
	local later = {}
	for _, room in plan.rooms do
		local main = room.uses[1]
		if main == "Living" then
			table.insert(
				parts,
				if has(room.uses, "Kitchen") then "a living room with its kitchen" else "a living room"
			)
			if has(room.uses, "Dining") then
				table.insert(parts, "a dining end")
			end
		elseif main == "Kitchen" or main == "Dining" or main == "Study" then
			table.insert(parts, `a {string.lower(room.name)}`)
		elseif main == "Outdoor" or main == "Balcony" or main == "Terrace" then
			table.insert(later, `a {string.lower(room.name)}`)
		end
	end
	table.move(later, 1, #later, #parts + 1, parts)
	return HomeBuying.joined(parts)
end

----------------------------------------------------------------------------------------------------
-- Find a Home
----------------------------------------------------------------------------------------------------

export type Section = { group: string, title: string, homes: { Sale } }
export type Later = { name: string, line: string }

-- The homes the player can buy at their level, by kind, in the server's order; and the kinds that open
-- later, each with its level. A home they own isn't listed.
function HomeBuying.forSale(kinds: { Kind }, market: Market, level: number): ({ Section }, { Later })
	local sections: { Section }, later: { Later } = {}, {}
	for _, kind in kinds do
		local list: { Sale } = {}
		local opens: number? = nil
		for _, home in market.homes do
			if home.group == kind.id then
				if level < home.level then
					opens = math.min(opens or home.level, home.level)
				elseif not home.owned then
					table.insert(list, home)
				end
			end
		end
		for _, l in market.later do
			if l.group == kind.id then
				opens = l.level
			end
		end
		if #list > 0 then
			-- the building's name once, over them all, if they share it
			local place = list[1].place
			for _, home in list do
				if home.place ~= place then
					place = nil
				end
			end
			table.insert(sections, {
				group = kind.id,
				title = string.upper(if place then `{kind.plural} · {place}` else kind.plural),
				homes = list,
			})
		elseif opens then
			-- (its level reached and its homes still being built: no level to wait for)
			local line = if level < opens then `Level {opens}` else "Soon"
			table.insert(
				later,
				{ name = kind.plural, line = if kind.about then `{kind.about} · {line}` else line }
			)
		end
	end
	return sections, later
end

-- The cheapest home the player can buy at their level ("Condos from $20,000"), or nil.
function HomeBuying.from(market: Market, group: string): number?
	local least: number? = nil
	for _, home in market.homes do
		if home.group == group and not home.owned then
			least = math.min(least or home.price, home.price)
		end
	end
	return least
end

----------------------------------------------------------------------------------------------------
-- Money
----------------------------------------------------------------------------------------------------

-- Beside a price: "You can buy it", or how much is missing.
function HomeBuying.afford(cash: number, price: number): (boolean, string)
	if cash >= price then
		return true, "You can buy it"
	end
	return false, `{Format.cash(price - cash)} to go`
end

-- A button that can't be used says why.
function HomeBuying.need(cash: number, price: number): string
	return `You need {Format.cash(price - cash)} more`
end

-- The homes that can be traded in for one at `price`: each worth less than the new one costs. The
-- server lists none while trading in is off, and never the studio.
function HomeBuying.trades(market: Market, price: number): { Trade }
	local out: { Trade } = {}
	for _, t in market.trade do
		if t.value < price then
			table.insert(out, t)
		end
	end
	return out
end

export type Sum = { price: number, back: number, pay: number, have: number, left: number, enough: boolean }

function HomeBuying.sum(price: number, cash: number, trade: Trade?): Sum
	local back = if trade then trade.value else 0
	local pay = price - back
	return { price = price, back = back, pay = pay, have = cash, left = cash - pay, enough = cash >= pay }
end

-- What a player without a bed or a sofa has to know before buying (Residential's words, agreed):
-- furniture isn't part of a home, and what the cheapest of each on sale costs. The server says which
-- they don't have (`missing`). With both: "Your bed and sofa fit here."
function HomeBuying.furniture(market: Market): string
	local bed: number?, sofa: number? = nil, nil
	for _, m in market.missing do
		if m.kind == "Bed" then
			bed = m.price
		elseif m.kind == "Sofa" then
			sofa = m.price
		end
	end
	if bed and sofa then
		return `A bed and a sofa cost {Format.cash(bed + sofa)}.`
	elseif bed then
		return `A bed costs {Format.cash(bed)}.`
	elseif sofa then
		return `A sofa costs {Format.cash(sofa)}.`
	end
	return "Your bed and sofa fit here."
end

-- How many of the player's pieces have a place in a home: "5 of your 10 fit here". Nil: they own none.
function HomeBuying.fit(fits: number, pieces: number): string?
	if pieces < 1 then
		return nil
	end
	local n = math.min(fits, pieces)
	if n == pieces then
		return if n == 1
			then "Your piece fits here"
			elseif n == 2 then "Both your pieces fit here"
			else `All {n} of your pieces fit here`
	elseif n < 1 then
		return if pieces == 1 then "Your piece has no place here" else `None of your {pieces} pieces fit here`
	end
	return `{n} of your {pieces} {if n == 1 then "fits" else "fit"} here`
end

----------------------------------------------------------------------------------------------------
-- Rooms, looks and furniture places
----------------------------------------------------------------------------------------------------

-- "DiningTable" -> "Dining table", "TV" -> "TV"
function HomeBuying.kindName(kind: string): string
	local words = string.gsub(kind, "(%l)(%u)", function(a, b)
		return `{a} {string.lower(b)}`
	end)
	return words
end

-- A room's short name on a tab: "Living room and kitchen" is "Living room".
function HomeBuying.roomName(room: any): string
	return (string.gsub(room.name, " and .*$", ""))
end

export type RoomTab = { id: string, name: string, room: any }

-- The rooms with walls and a floor of their own, for the Rooms page and the design visit.
function HomeBuying.rooms(plan: any): { RoomTab }
	local out = {}
	for _, room in InteriorRecord.soldRooms(plan) do
		table.insert(out, { id = room.id, name = HomeBuying.roomName(room), room = room })
	end
	return out
end

-- The room a design visit goes on with: the first one not done, else the first.
function HomeBuying.nextRoom(own: Own?, rooms: { RoomTab }): number
	local done = if own then own.rooms else {}
	for i, r in rooms do
		if not done[r.id] then
			return i
		end
	end
	return 1
end

----------------------------------------------------------------------------------------------------
-- A room's walls, its floor, and the metal of a kitchen or a bathroom (Julie, 2026-12-28: "yes the finishes
-- should cost money and yes they should be able to add it to the bathroom for an upgrade"). A metal finish is
-- paid for once in each home and room, and going back to one is free (Util/InteriorRecord).
----------------------------------------------------------------------------------------------------

local METAL = "Metal"
local METAL_ABOUT: { [string]: string } = { -- (Config/Interiors: what each finish covers)
	Kitchen = "The handles, tap, sink, fridge, hood and oven panel, and most door handles.",
	Bathroom = "The bath tap, shower, towel rail, mirror edge and door handle.",
}

-- What can be changed in a room.
function HomeBuying.groups(room: any): { string }
	return if Interiors.metalRow(room.uses) then { "Walls", "Floor", METAL } else { "Walls", "Floor" }
end

-- Whose metal it is: "Kitchen", also in an open living room, or the bathroom's own name.
function HomeBuying.metalPlace(room: any): string
	return if Interiors.metalRow(room.uses) == "Kitchen" then "Kitchen" else HomeBuying.roomName(room)
end

function HomeBuying.metalAbout(room: any): string
	return METAL_ABOUT[Interiors.metalRow(room.uses) or ""] or ""
end

-- What a room shows now.
function HomeBuying.shown(record: InteriorRecord.Record?, room: any, group: string): string?
	return if group == METAL
		then InteriorRecord.metalFor(room, record)
		else InteriorRecord.finishFor(room, group, record)
end

-- The record with one thing changed, to try it on and to see what it would be.
function HomeBuying.tried(
	record: InteriorRecord.Record?,
	room: any,
	group: string,
	id: string
): InteriorRecord.Record
	return if group == METAL
		then InteriorRecord.withMetal(record, room, id)
		else InteriorRecord.withChange(record, room, group, id)
end

-- What a change costs; 0 for a metal finish that's this home's already.
function HomeBuying.price(record: InteriorRecord.Record?, room: any, group: string, id: string): number
	if group ~= METAL then
		return Interiors.price(group) or 0
	elseif InteriorRecord.ownsMetal(room, record, id) then
		return 0
	end
	return Interiors.metalPrice(Interiors.metalRow(room.uses) or "", id) or 0
end

-- (the record's own changes: "Living.Walls", "Bathroom.Metal")
local function hasChange(record: InteriorRecord.Record, metal: boolean): boolean
	for key in (record.Changes or {}) :: { [string]: string } do
		if (string.sub(key, -#METAL - 1) == `.{METAL}`) == metal then
			return true
		end
	end
	return false
end

-- Has the player changed a room's walls or floor themselves? (A look replaces those, never the metal.)
function HomeBuying.changedRooms(record: InteriorRecord.Record): boolean
	return hasChange(record, false)
end

-- Does it show a metal finish the player bought?
function HomeBuying.changedMetal(record: InteriorRecord.Record): boolean
	return hasChange(record, true)
end

-- `label`: a metal finish's price in words; the swatch says it, with the name.
export type Finish =
	{ id: string, name: string, color: { number }, kind: string, on: boolean, label: string? }

local function metals(record: InteriorRecord.Record?, room: any): { Finish }
	local row = Interiors.metalRow(room.uses)
	local now = InteriorRecord.metalFor(room, record)
	local out, cost = {}, {}
	for id, f in (if row then Interiors.METAL_FINISHES else {}) :: { [string]: any } do
		local price = Interiors.metalPrice(row :: string, id)
		if price then
			cost[id] = price
			table.insert(out, {
				id = id,
				name = id,
				color = f.color,
				kind = METAL,
				on = id == now,
				label = if id == Interiors.METAL_INCLUDED
					then "Included"
					elseif InteriorRecord.ownsMetal(room, record, id) then "Yours"
					else Format.cash(price),
			})
		end
	end
	-- the one every home comes with first, then by price
	table.sort(out, function(a, b)
		return if cost[a.id] == cost[b.id] then a.id < b.id else cost[a.id] < cost[b.id]
	end)
	return out
end

-- What a room's walls, floor or metal can be, the look's own first, with the one it has now marked.
function HomeBuying.finishes(record: InteriorRecord.Record?, room: any, group: string): { Finish }
	if group == METAL then
		return metals(record, room)
	end
	local out = {}
	local now = InteriorRecord.finishFor(room, group, record)
	for _, id in Interiors.options(InteriorRecord.lookOf(record), room.uses, group) do
		local f = Interiors.get(id) :: any
		table.insert(out, { id = id, name = f.name, color = f.color, kind = f.kind, on = id == now })
	end
	return out
end

export type Look = {
	id: string,
	name: string,
	price: number, -- for the whole home, only what would change
	wall: { number },
	floor: { number },
	sofa: { number },
}

-- The three looks with what each costs in this home now, and their colours for the picture.
function HomeBuying.looks(plan: any, record: InteriorRecord.Record?): { Look }
	local out = {}
	for _, look in Interiors.LOOKS do
		if look.id ~= Interiors.PLAIN then
			table.insert(out, {
				id = look.id,
				name = look.name,
				price = (InteriorRecord.lookCost(plan, record, look.id)),
				wall = (Interiors.get(look.LivingWalls) :: any).color,
				floor = (Interiors.get(look.LivingFloor) :: any).color,
				sofa = (look :: any).fabric.color,
			})
		end
	end
	return out
end

export type Place = {
	id: string, -- "Living.Sofa"; in the studio "Sofa"
	kind: string,
	name: string, -- "Sofa"; "Sofa, den" when two rooms have one
	room: string, -- the room's id
	storey: number,
	x: number,
	z: number,
	w: number,
	d: number,
}

-- A home's places for furniture (`group` "spots") or decorations ("decor") that something on sale can
-- stand in, room by room, each with a name nobody can mix up. `home`: as Config/Homes gives it, so
-- the ids are the server's; `sold`: is a piece for this kind of place on sale?
function HomeBuying.places(home: any, plan: any, group: string, sold: (kind: string) -> boolean): { Place }
	local rooms: { [string]: any } = {}
	for _, room in plan.rooms do
		rooms[room.id] = room
	end
	-- (a plan is drawn from its middle; the studio's own list is measured from the building's middle wall)
	local middle = plan.middle or { x = 0, z = 0 }
	local out: { Place } = {}
	local many: { [string]: { [string]: number } } = {} -- of each kind, in each room
	for _, p in home[group] do
		-- (the studio's places have no kind: there the id is the kind)
		local kind = p.kind or p.id
		if sold(kind) then
			local room = rooms[p.room or ""] or plan.rooms[1]
			table.insert(out, {
				id = p.id,
				kind = kind,
				name = if not p.room
					then p.name
					elseif kind == "Wall" then "Picture"
					else HomeBuying.kindName(kind),
				room = room.id,
				storey = room.storey or 0,
				x = p.x - middle.x,
				z = p.z - middle.z,
				w = math.max(p.w or 0, 1.6), -- (a picture has no size on the plan)
				d = math.max(p.d or 0, 1.6),
			})
			many[kind] = many[kind] or {}
			many[kind][room.id] = (many[kind][room.id] or 0) + 1
		end
	end
	if #plan.rooms < 2 then
		return out -- (the studio's own names)
	end
	local seen: { [string]: number } = {}
	for _, p in out do
		local inRooms = 0
		for _ in many[p.kind] do
			inRooms += 1
		end
		local key = `{p.room}.{p.kind}`
		seen[key] = (seen[key] or 0) + 1
		local name = p.name
		if many[p.kind][p.room] > 1 then
			name = `{name} {seen[key]}`
		end
		p.name = if inRooms > 1 or group == "decor"
			then `{name}, {string.lower(HomeBuying.roomName(rooms[p.room]))}`
			else name
	end
	return out
end

export type Stand = { home: string, place: string }

-- Where the copies of a piece stand, over all the player's homes.
function HomeBuying.stands(homes: { [string]: Own }, itemId: string): { Stand }
	local out: { Stand } = {}
	for homeId, own in homes do
		for _, group in { own.spots, own.decor } do
			for place, item in group do
				if item == itemId then
					table.insert(out, { home = homeId, place = place })
				end
			end
		end
	end
	table.sort(out, function(a, b)
		return if a.home ~= b.home then a.home < b.home else a.place < b.place
	end)
	return out
end

export type PieceState = {
	is: "Here" | "Stored" | "Elsewhere" | "Buy" | "Short" | "Locked" | "Soon",
	at: Stand?, -- Elsewhere: where the copy that would move stands now
	more: boolean, -- another one could be bought now
}

-- What a tap on a piece would do for one place: it's here, it's in storage, it would move from
-- somewhere else, or it's bought. `count`: how many the player owns.
function HomeBuying.piece(
	item: any,
	homes: { [string]: Own },
	at: Stand,
	count: number,
	level: number,
	cash: number
): PieceState
	local need = item.requires and item.requires.level or 1
	local more = item.listed == true and level >= need and cash >= item.price
	if count > 0 then
		local stands = HomeBuying.stands(homes, item.id)
		for _, s in stands do
			if s.home == at.home and s.place == at.place then
				return { is = "Here", more = more }
			end
		end
		if count > #stands then
			return { is = "Stored", more = more }
		end
		-- (the server takes the copy in this home first, else another home's)
		local from = stands[1]
		for _, s in stands do
			if s.home == at.home then
				from = s
				break
			end
		end
		return { is = "Elsewhere", at = from, more = more }
	elseif not item.listed then
		return { is = "Soon", more = false }
	elseif level < need then
		return { is = "Locked", more = false }
	end
	return { is = if cash >= item.price then "Buy" else "Short", more = more }
end

return HomeBuying
