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
}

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

-- An empty View, for before the server has answered.
function Garage.emptyView(): View
	return { owned = {}, out = nil, riding = false, near = false, why = {} }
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
	return v
end

function Garage.status(view: View, vehicleId: string): Status
	if view.out == vehicleId then
		return if view.riding then "Riding" else "Parked"
	end
	return "Stored"
end

-- The buttons for one vehicle, in order. Disabled ones carry the reason.
function Garage.actions(view: View, vehicleId: string): { Action }
	local status = Garage.status(view, vehicleId)
	local why = (view.why or {})[vehicleId] or {}
	if status == "Riding" then
		return {
			{ id = "GetOff", label = "Dismount", enabled = true, primary = true },
			{ id = "PutAway", label = "Store", enabled = true },
		}
	end
	local ride: Action = {
		id = "Ride",
		label = if status == "Parked" and view.near then "Ride" else "Ride here",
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
