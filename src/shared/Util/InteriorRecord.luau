--!strict
-- Util/InteriorRecord (Interior Design; docs/world/SWAPPABLE_INTERIOR_STANDARD.md section 3, "Saved",
-- and docs/world/HOME_BUYING_SAVE_AND_STEPS.md section 1): the rules for a home's interior record, so
-- the server and every screen read it the same way.
--
-- A record is { Look = <a look's id>, Changes = { ["<Room>.<Group>"] = <finish id> } }: the look the
-- owner picked and the rooms they've changed since, one entry for a room's walls and one for its
-- floor (Config/Interiors). `Look = ""` (or none, or one this server doesn't know) is Keep it plain,
-- the finish every home comes with.
--
--   * resolve: the finish every surface of the plan is drawn with. A change that isn't allowed in
--     that room (a carpet in a kitchen, an unknown id, a ceiling) is ignored, so a bad save can
--     never draw anything odd: the room keeps its look.
--   * A room that `paintsWith` another (the flats' hall and laundry closet go with the living room)
--     shows that room's walls and floor and isn't sold on its own.
--   * check: whether one change may be bought, and its price. The server checks before taking the
--     cash (Gameplay's part); the Home app shows the same answer.
--   * lookCost: what switching the whole home to another look would cost, room by room, counting
--     only the walls and floors that would actually change.
--
-- A plan is Residential's (Shared.Config.HomePlans, src/shared/Config/HomePlans.luau); these
-- rules read only its rooms' id, uses, paintsWith and surfaces { id, group }. No Roblox APIs, so it's
-- tested with Lune (tests/interiors.luau).

local Interiors = if script
	then require(script.Parent.Parent.Config.Interiors)
	else (require :: any)("../Config/Interiors")

local InteriorRecord = {}

export type Surface = { id: string, group: string }
export type Room = { id: string, uses: { string }, paintsWith: string?, surfaces: { Surface } }
export type Plan = { id: string, rooms: { Room } }
export type Record = { Look: string?, Changes: { [string]: string }? }

-- A drawn surface: either a finish id (walls, floors) or one of the standard package's fixed ones
-- (ceilings, tiles, splashbacks), as { material, color }.
export type Drawn = { finish: string?, material: string, color: { number } }

local SOLD = { Walls = true, Floor = true }

function InteriorRecord.key(roomId: string, group: string): string
	return roomId .. "." .. group
end

-- (Home buying) A record in one line, the same for the same look and changes in any order: how the screen
-- tells whether a home's saved look (or a look being tried) is the one already drawn.
-- Anything that isn't a room's finish (a save's stray entry) is left out, so it never fails.
function InteriorRecord.signature(record: Record?): string
	local parts = {}
	local changes: any = if type(record) == "table" then record.Changes else nil
	for where, finish in if type(changes) == "table" then changes else {} do
		if type(where) == "string" and type(finish) == "string" then
			table.insert(parts, where .. "=" .. finish)
		end
	end
	table.sort(parts)
	return InteriorRecord.lookOf(if type(record) == "table" then record else nil) .. " " .. table.concat(parts, " ")
end

-- A clean copy of a record passed in (the phone's), with only its look and its rooms' finishes: what the
-- screen keeps while a look is tried, so nothing the caller does to theirs later changes it. nil: none.
function InteriorRecord.copy(record: any): Record?
	if type(record) ~= "table" then return nil end
	local changes: { [string]: string } = {}
	if type(record.Changes) == "table" then
		for where, finish in record.Changes do
			if type(where) == "string" and type(finish) == "string" then
				changes[where] = finish
			end
		end
	end
	return { Look = if type(record.Look) == "string" then record.Look else "", Changes = changes }
end

-- The look a record shows: its own if it's a known look, Keep it plain otherwise.
function InteriorRecord.lookOf(record: Record?): string
	local id = record and record.Look
	if id and id ~= "" and Interiors.look(id) then return id end
	return Interiors.PLAIN
end

-- How a look is saved: "" for Keep it plain (the save's own word for it), else its id.
function InteriorRecord.savedLook(lookId: string): string
	return if lookId == Interiors.PLAIN or not Interiors.look(lookId) then "" else lookId
end

local function findRoom(plan: Plan, roomId: string): Room?
	for _, room in plan.rooms do
		if room.id == roomId then return room end
	end
	return nil
end

-- The room whose walls and floor this one shows: itself, or the one it paints with.
function InteriorRecord.paintRoom(plan: Plan, room: Room): Room
	local host = room.paintsWith and findRoom(plan, room.paintsWith)
	return host or room
end

-- The finish id a room's walls or floor shows under this record: the owner's change if it's allowed
-- there, the look's otherwise. (`room` is the room that's sold: see paintRoom.)
function InteriorRecord.finishFor(room: Room, group: string, record: Record?): string?
	if not SOLD[group] then return nil end
	local changes = record and record.Changes
	local changed = changes and changes[InteriorRecord.key(room.id, group)]
	if changed and Interiors.allows(room.uses, group, changed) then return changed end
	return Interiors.lookFinish(InteriorRecord.lookOf(record), room.uses, group)
end

-- How one surface of a room is drawn, or nil for none (outdoors, or a group nobody draws).
function InteriorRecord.drawnFor(plan: Plan, room: Room, group: string, record: Record?): Drawn?
	local id = InteriorRecord.finishFor(InteriorRecord.paintRoom(plan, room), group, record)
	if id then
		local f = Interiors.get(id) :: any
		return { finish = id, material = f.material, color = f.color }
	end
	local fixed = (Interiors.FIXED :: any)[group]
	if fixed and Interiors.lookRow(room.uses) ~= nil then
		return { material = fixed.material, color = fixed.color }
	end
	return nil
end

-- How each surface of the plan is drawn: { [surface id] = Drawn }, surface ids being "<Room>.<id>".
function InteriorRecord.resolve(plan: Plan, record: Record?): { [string]: Drawn }
	local out = {}
	for _, room in plan.rooms do
		for _, s in room.surfaces do
			local drawn = InteriorRecord.drawnFor(plan, room, s.group, record)
			if drawn then out[room.id .. "." .. s.id] = drawn end
		end
	end
	return out
end

-- Whether a room's walls or floor may be changed to this finish, and what it costs. Returns
-- (true, price) or (false, reason). Changing to what the room already shows is refused, so nobody
-- pays for nothing.
function InteriorRecord.check(plan: Plan, record: Record?, roomId: string, group: string, id: string): (boolean, any)
	local room = findRoom(plan, roomId)
	if not room then return false, "no such room" end
	if room.paintsWith then return false, "goes with " .. room.paintsWith end
	if not SOLD[group] then return false, "not for sale" end
	if Interiors.lookRow(room.uses) == nil then return false, "outdoors" end
	if not Interiors.allows(room.uses, group, id) then return false, "not for this room" end
	if InteriorRecord.finishFor(room, group, record) == id then return false, "already there" end
	return true, Interiors.price(group)
end

-- The record after a paid change (a new table; the old one is untouched). Choosing exactly what the
-- look gives clears the room's entry, so the record stays small.
function InteriorRecord.withChange(record: Record?, room: Room, group: string, id: string): Record
	local changes: { [string]: string } = {}
	local before: { [string]: string } = (record and record.Changes) or {}
	for k, v in before do changes[k] = v end
	local lookId = InteriorRecord.lookOf(record)
	local key = InteriorRecord.key(room.id, group)
	if Interiors.lookFinish(lookId, room.uses, group) == id then
		changes[key] = nil
	else
		changes[key] = id
	end
	return { Look = InteriorRecord.savedLook(lookId), Changes = changes }
end

-- The rooms that are sold, one by one: every room that isn't outdoors or painted with another.
function InteriorRecord.soldRooms(plan: Plan): { Room }
	local out = {}
	for _, room in plan.rooms do
		if not room.paintsWith and Interiors.lookRow(room.uses) ~= nil then table.insert(out, room) end
	end
	return out
end

-- What switching the whole home to `lookId` costs: each sold room's walls and floor (where the room
-- has them) that would show a different finish, at the room prices. Returns the total and the
-- { "<Room>.<Group>" } that change.
function InteriorRecord.lookCost(plan: Plan, record: Record?, lookId: string): (number, { string })
	local total, changed = 0, {}
	local target: Record = { Look = lookId, Changes = {} }
	for _, room in InteriorRecord.soldRooms(plan) do
		local has = {}
		for _, s in room.surfaces do has[s.group] = true end
		for _, group in { "Walls", "Floor" } do
			if not has[group] then continue end
			local now = InteriorRecord.finishFor(room, group, record)
			local after = InteriorRecord.finishFor(room, group, target)
			if now ~= after then
				total += Interiors.price(group) :: number
				table.insert(changed, InteriorRecord.key(room.id, group))
			end
		end
	end
	return total, changed
end

return InteriorRecord
