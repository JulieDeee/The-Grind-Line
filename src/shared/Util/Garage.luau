--!strict
-- The Garage app's rules (Milestone 6.3), pure so Lune can test them: the collection (how many
-- vehicles, what they cost), each vehicle's status, and the buttons it gets. Works for any vehicle
-- in Config/Vehicles (bicycles now; motorcycles, cars, pickups and the rest later).
--
-- Nothing is decided here. The server (VehicleService) says where each vehicle is and why an action
-- can't happen now; this only turns that into what the Garage shows.

local Garage = {}

export type Status = "Riding" | "Parked" | "Stored"
export type ActionId = "Ride" | "Bring" | "GetOff" | "PutAway"

-- What the server sends (VehicleService's view): which vehicle is out, whether it's being ridden,
-- and per owned vehicle why Ride or Retrieve can't happen right now (nil: it can).
export type View = {
	owned: { string },
	out: string?,
	riding: boolean,
	near: boolean?, -- the parked vehicle is within reach (Ride gets straight on)
	why: { [string]: { ride: string?, bring: string? } }?,
	-- (Milestone 7A) each vehicle's cargo: capacity, why it can't change now, and its accessories
	cargo: { [string]: CargoView }?,
}

export type CargoAccessory = { id: string, name: string, units: number, owned: boolean, fitted: boolean }
export type CargoView = { capacity: number, locked: string?, accessories: { CargoAccessory } }

export type Action = {
	id: ActionId,
	label: string,
	enabled: boolean,
	why: string?, -- shown under the buttons when it can't be done now
	primary: boolean?,
}

export type Owned = { boughtAt: number?, price: number? }
export type ItemLike = { id: string, price: number }

Garage.STATUS_TEXT = {
	Riding = "Riding now",
	Parked = "Parked outside",
	Stored = "In the Garage",
} :: { [Status]: string }

----------------------------------------------------------------------------------------------------
-- Levels 11–30 (docs/gameplay/PHONE_LEVEL_11_30_DATA.md, L4): every field below comes from
-- Config/Vehicles and Config/Items as Department 03 sets it. With only the Cruiser Bicycle, the
-- Garage reads exactly as it did before.
----------------------------------------------------------------------------------------------------

export type Mount = "Carried" | "Seated"

-- How a vehicle is used, by its `mount`: a bicycle is ridden (Carried); a car or a truck is driven
-- (Seated). A vehicle without `mount` counts as Seated (Department 03, 2026-12-18).
export type Words = {
	ride: string, -- getting on beside it
	rideHere: string, -- bringing it out and getting on
	getOff: string,
	riding: string, -- the status while in use
}

Garage.WORDS = {
	-- "Get off", as on the bike's own button (Executive Development, 2026-12-20; was "Dismount")
	Carried = { ride = "Ride", rideHere = "Ride here", getOff = "Get off", riding = "Riding now" },
	Seated = { ride = "Drive", rideHere = "Drive here", getOff = "Get out", riding = "Driving now" },
} :: { [Mount]: Words }

function Garage.mountOf(vehicle: { mount: string? }?): Mount
	return if vehicle and vehicle.mount == "Carried" then "Carried" else "Seated"
end

function Garage.words(mount: string?): Words
	return Garage.WORDS[mount :: Mount] or Garage.WORDS.Seated
end

-- What a vehicle is called in a sentence ("Directions to your bike"), by its Config/Vehicles kind.
Garage.NOUN = {
	Bicycle = "bike",
	Motorcycle = "motorcycle",
	Car = "car",
	Pickup = "pickup",
	Luxury = "car",
} :: { [string]: string }

function Garage.noun(kind: string?): string
	return kind and Garage.NOUN[kind] or "vehicle"
end

-- The picture on the status pill and a coming vehicle's card, by kind.
Garage.ICON = {
	Bicycle = "🚲",
	Motorcycle = "🏍️",
	Car = "🚗",
	Pickup = "🛻",
	Luxury = "🚘",
	Commercial = "🚚",
} :: { [string]: string }

function Garage.icon(kind: string?): string
	return kind and Garage.ICON[kind] or "🚗"
end

-- The status pill's words: "Riding now" on a bicycle, "Driving now" in a car.
function Garage.statusText(status: Status, mount: string?): string
	if status == "Riding" then
		return Garage.words(mount).riding
	end
	return Garage.STATUS_TEXT[status]
end

-- Config/Vehicles' classes, in the Garage's order, with their headings.
Garage.CLASSES = {
	{ id = "Personal", name = "Personal vehicles" },
	{ id = "Commercial", name = "Commercial vehicles" },
}

export type Group = { class: string, heading: string?, ids: { string } }

-- The owned vehicles (`ids`, in the Garage's order) grouped by class. While every one is Personal
-- there's one group and no heading, as before; otherwise Personal comes first, then Commercial,
-- then any other class, each under its heading.
function Garage.groups(ids: { string }, classOf: (id: string) -> string?): { Group }
	local byClass: { [string]: { string } } = {}
	local order: { string } = {}
	for _, id in ids do
		local class = classOf(id) or "Personal"
		if not byClass[class] then
			byClass[class] = {}
			table.insert(order, class)
		end
		table.insert(byClass[class], id)
	end
	if #order == 0 then
		return {}
	elseif #order == 1 and order[1] == "Personal" then
		return { { class = "Personal", heading = nil, ids = byClass.Personal } }
	end
	local out: { Group } = {}
	local named: { [string]: boolean } = {}
	for _, c in Garage.CLASSES do
		named[c.id] = true
		if byClass[c.id] then
			table.insert(out, { class = c.id, heading = c.name, ids = byClass[c.id] })
		end
	end
	for _, class in order do
		if not named[class] then
			table.insert(out, { class = class, heading = `{class} vehicles`, ids = byClass[class] })
		end
	end
	return out
end

-- (Julie, 2026-12-19) A vehicle that isn't on sale yet, has an approved level and that Julie has
-- agreed to announce (Config/Items `announced = true`, T&L 2026-12-20) shows as a locked card: its
-- name, its kind and "🔒 Level N", never a price or a Buy button. Without a level, or not announced,
-- nothing shows: an entry can be priced or tested before anyone sees it. Only Config/Vehicles' LIST
-- is read (what players own), never DRIVEN.
export type Upcoming = { id: string, name: string, kind: string, level: number, reached: boolean }
export type CatalogLike = {
	id: string,
	name: string,
	available: boolean?,
	announced: boolean?, -- (T&L) set once Julie approves announcing it; until then nothing shows
	requires: { level: number? }?,
}

function Garage.upcoming(
	vehicles: { { id: string, kind: string } },
	items: (id: string) -> CatalogLike?,
	owned: { [string]: any },
	level: number
): { Upcoming }
	local out: { Upcoming } = {}
	for _, v in vehicles do
		local item = items(v.id)
		local need = item and item.requires and item.requires.level
		if
			item
			and not owned[v.id]
			and item.available ~= true
			and item.announced == true
			and type(need) == "number"
		then
			table.insert(
				out,
				{ id = v.id, name = item.name, kind = v.kind, level = need, reached = level >= need }
			)
		end
	end
	table.sort(out, function(a, b)
		if a.level ~= b.level then
			return a.level < b.level
		end
		return a.name < b.name
	end)
	return out
end

-- The pill on a coming vehicle's card: "🔒 Level 14", or "Coming soon" once the level is reached
-- but it isn't on sale yet.
function Garage.upcomingText(u: Upcoming): string
	return if u.reached then "Coming soon" else `🔒 Level {u.level}`
end

-- An empty View, for before the server has answered.
function Garage.emptyView(): View
	return { owned = {}, out = nil, riding = false, near = false, why = {}, cargo = {} }
end

-- Checks a View from the network before it's used; anything odd falls back to safe values.
function Garage.cleanView(raw: unknown, known: (id: string) -> boolean): View
	local v = Garage.emptyView()
	if type(raw) ~= "table" then
		return v
	end
	local r = raw :: { [string]: any }
	if type(r.owned) == "table" then
		for _, id in r.owned do
			if type(id) == "string" and known(id) then
				table.insert(v.owned, id)
			end
		end
	end
	v.out = if type(r.out) == "string" and known(r.out) then r.out else nil
	v.riding = r.riding == true and v.out ~= nil
	v.near = r.near == true
	local why = {}
	if type(r.why) == "table" then
		for id, w in r.why do
			if type(id) == "string" and type(w) == "table" then
				why[id] = {
					ride = if type(w.ride) == "string" then w.ride else nil,
					bring = if type(w.bring) == "string" then w.bring else nil,
				}
			end
		end
	end
	v.why = why
	local cargo = {}
	if type(r.cargo) == "table" then
		for id, c in r.cargo do
			if
				type(id) == "string"
				and known(id)
				and type(c) == "table"
				and type(c.accessories) == "table"
			then
				local list = {}
				for _, a in c.accessories do
					if type(a) == "table" and type(a.id) == "string" and type(a.name) == "string" then
						table.insert(list, {
							id = a.id,
							name = a.name,
							units = if type(a.units) == "number" then a.units else 0,
							owned = a.owned == true,
							fitted = a.fitted == true and a.owned == true,
						})
					end
				end
				cargo[id] = {
					capacity = if type(c.capacity) == "number"
						then math.max(0, math.floor(c.capacity))
						else 0,
					locked = if type(c.locked) == "string" then c.locked else nil,
					accessories = list,
				}
			end
		end
	end
	v.cargo = cargo
	return v
end

-- The cargo line under a vehicle: "Carries 4 packages", "No cargo fitted".
function Garage.cargoText(c: CargoView?): string
	if not c or c.capacity <= 0 then
		return "No cargo fitted"
	end
	return if c.capacity == 1 then "Carries 1 package" else `Carries {c.capacity} packages`
end

function Garage.status(view: View, vehicleId: string): Status
	if view.out == vehicleId then
		return if view.riding then "Riding" else "Parked"
	end
	return "Stored"
end

-- The buttons for one vehicle, in order. Disabled ones carry the reason. `mount` words them (L4:
-- Garage.mountOf(vehicle)); left out, they're a bicycle's, as before.
function Garage.actions(view: View, vehicleId: string, mount: string?): { Action }
	local status = Garage.status(view, vehicleId)
	local why = (view.why or {})[vehicleId] or {}
	local words = if mount == nil then Garage.WORDS.Carried else Garage.words(mount)
	if status == "Riding" then
		return {
			{ id = "GetOff", label = words.getOff, enabled = true, primary = true },
			{ id = "PutAway", label = "Store", enabled = true },
		}
	end
	local ride: Action = {
		id = "Ride",
		label = if status == "Parked" and view.near then words.ride else words.rideHere,
		enabled = why.ride == nil,
		why = why.ride,
		primary = true,
	}
	local bring: Action = {
		id = "Bring",
		label = if status == "Parked" then "Bring here" else "Retrieve",
		enabled = why.bring == nil,
		why = why.bring,
	}
	if status == "Parked" then
		return { ride, bring, { id = "PutAway", label = "Store", enabled = true } }
	end
	return { ride, bring }
end

-- A short text that changes whenever anything the Garage shows changes.
function Garage.signature(view: View): string
	local parts =
		{ table.concat(view.owned, ","), view.out or "-", tostring(view.riding), tostring(view.near) }
	local ids = {}
	for id in view.why or {} do
		table.insert(ids, id)
	end
	table.sort(ids)
	for _, id in ids do
		local w = (view.why :: any)[id]
		table.insert(parts, `{id}:{w.ride or ""}:{w.bring or ""}`)
	end
	local cargoIds = {}
	for id in view.cargo or {} do
		table.insert(cargoIds, id)
	end
	table.sort(cargoIds)
	for _, id in cargoIds do
		local c = (view.cargo :: any)[id]
		local bits = { `{id}:{c.capacity}:{c.locked or ""}` }
		for _, a in c.accessories do
			table.insert(bits, `{a.id}{if a.owned then "o" else ""}{if a.fitted then "f" else ""}`)
		end
		table.insert(parts, table.concat(bits, ","))
	end
	return table.concat(parts, "|")
end

-- The one reason to show under a vehicle's buttons (the first disabled action's), or nil.
function Garage.reason(actions: { Action }): string?
	for _, a in actions do
		if not a.enabled and a.why then
			return a.why
		end
	end
	return nil
end

-- What the player paid for a vehicle: the recorded price, or the catalog's if none was recorded
-- (an old save, or one given in Studio for testing).
function Garage.paid(record: Owned?, item: ItemLike): number
	local price = record and record.price
	if type(price) == "number" and price > 0 then
		return price
	end
	return item.price
end

-- How many vehicles the player owns and what they cost in all. `vehicles` is the vehicle list in
-- order; `items` finds each one's catalog entry; `owned` is the inventory's records.
function Garage.collection(
	vehicles: { { id: string } },
	items: (id: string) -> ItemLike?,
	owned: { [string]: Owned }
): { count: number, value: number, ids: { string } }
	local count, value, ids = 0, 0, {}
	for _, v in vehicles do
		local item = items(v.id)
		if item and owned[v.id] then
			count += 1
			value += Garage.paid(owned[v.id], item)
			table.insert(ids, v.id)
		end
	end
	return { count = count, value = value, ids = ids }
end

-- "26 studs/s · about 1.6× walking"
function Garage.speedText(speed: number, walking: number): string
	local times = math.floor(speed / walking * 10 + 0.5) / 10
	return `{speed} studs/s · about {times}× walking`
end

-- "About 1.6× your walking speed" (under a card that already shows the speed)
function Garage.paceText(speed: number, walking: number): string
	local times = math.floor(speed / walking * 10 + 0.5) / 10
	return `About {times}× your walking speed`
end

return Garage
