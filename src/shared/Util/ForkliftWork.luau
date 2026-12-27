--!strict
-- (Level 14) One player's pallets: where each stands, which is on the forks, and what may be picked up
-- and set down (docs/world/FORKLIFT_DRIVING_PROPOSAL.md, sections 1 to 3 and 8). Pure Luau: the server
-- keeps the real one and checks every move with it; the driver's screen uses the same rules for its
-- markers. Every player has their own, so nobody can take or block anyone else's.
--
-- A pallet is always at a place or on the forks. There is nowhere else for it to be, so none can be
-- lost, dropped or left in the way.

local ForkliftDrive = if script then require(script.Parent.ForkliftDrive) else (require :: any)("./ForkliftDrive")

local ForkliftWork = {}

-- (Util/ForkliftDrive's own types, written out: a require that runs in Lune too carries none)
type Pose = { x: number, z: number, heading: number }
type Load = { width: number, depth: number, height: number }
type Aim = { along: number, side: number, turn: number, ready: boolean, why: string? }
type Solid = { x: number, z: number, hx: number, hz: number, turn: number?, y0: number, y1: number }

export type Place = {
	id: string, -- plain ("Dock 1 north") and never changed once in use: jobs refer to it
	x: number,
	z: number,
	y: number, -- over the work floor: 0, or the shelf's height
	heading: number, -- radians: the way a pallet's length lies
	open: number?, -- radians: a rack's place is reached facing this way only (a place on the floor: either)
}

export type Pallet = {
	id: string,
	at: string?, -- its place; nil on the forks
	start: string, -- where it stood when the work began
	from: string, -- where it was last picked up
}

export type Work = {
	places: { [string]: Place },
	pallets: { [string]: Pallet },
	load: Load, -- every pallet's size
	carrying: string?, -- the pallet on the forks
	last: string?, -- the one last set down
}

export type Event = { kind: "PickedUp" | "SetDown" | "PutBack", pallet: string, place: string, neat: number? }

-- Starts the work: each pallet at its place. Refuses a place it doesn't know, or one used twice.
function ForkliftWork.new(places: { Place }, pallets: { { id: string, at: string } }, load: Load): (Work?, string?)
	local work: Work = { places = {}, pallets = {}, load = load }
	for _, p in places do
		if work.places[p.id] then
			return nil, `two places called {p.id}`
		end
		work.places[p.id] = p
	end
	local taken: { [string]: boolean } = {}
	for _, p in pallets do
		if work.pallets[p.id] then
			return nil, `two pallets called {p.id}`
		elseif not work.places[p.at] then
			return nil, `no place called {p.at}`
		elseif taken[p.at] then
			return nil, `two pallets at {p.at}`
		end
		taken[p.at] = true
		work.pallets[p.id] = { id = p.id, at = p.at, start = p.at, from = p.at }
	end
	return work, nil
end

-- The pallet standing at a place.
function ForkliftWork.palletAt(work: Work, place: string): string?
	for id, p in work.pallets do
		if p.at == place then
			return id
		end
	end
	return nil
end

local function facing(place: Place, p: Pose): boolean
	local open = place.open
	return open == nil or math.cos(p.heading - open) > 0
end

-- The place the forks are lined up with best, of those holding a pallet (`full`) or empty: the place,
-- how it's lined up, and whether that's good enough at this height. The nearest within reach even when
-- it isn't, so a marker or a short line can say what to do.
function ForkliftWork.nearest(work: Work, pose: Pose, lift: number, full: boolean): (Place?, Aim?, string?)
	local best: Place?, bestAim: Aim?, bestWhy: string?, bestOff = nil, nil, nil, 6
	for id, place in work.places do
		if (ForkliftWork.palletAt(work, id) ~= nil) == full and facing(place, pose) then
			local aim = ForkliftDrive.aim(pose, place.x, place.z, place.heading, work.load.depth)
			local level = lift - place.y
			-- (a shelf over another is one place in the plan: the forks' height tells them apart)
			local off = math.sqrt(aim.along ^ 2 + aim.side ^ 2) + math.abs(level) * 0.5
			if off < bestOff then
				local why = aim.why
				if aim.ready and math.abs(level) > (if full then ForkliftDrive.LEVEL else ForkliftDrive.CARRY + ForkliftDrive.LEVEL) then
					why = if level < 0 then "Raise the forks" else "Lower the forks"
				end
				best, bestAim, bestWhy, bestOff = place, aim, why, off
			end
		end
	end
	return best, bestAim, bestWhy
end

-- Up, at a pallet. Returns what happened, or a short line saying why not.
function ForkliftWork.pickUp(work: Work, pose: Pose, lift: number): (Event?, string?)
	if work.carrying then
		return nil, "The forks are full"
	end
	local place, aim, why = ForkliftWork.nearest(work, pose, lift, true)
	if not place or not aim then
		return nil, "No pallet here"
	elseif why then
		return nil, why
	end
	local id = ForkliftWork.palletAt(work, place.id) :: string
	local pallet = work.pallets[id]
	pallet.at = nil
	pallet.from = place.id
	work.carrying = id
	return { kind = "PickedUp", pallet = id, place = place.id }, nil
end

-- Down, with a pallet. It settles square in the place, or nothing happens and a short line says why.
function ForkliftWork.setDown(work: Work, pose: Pose, lift: number): (Event?, string?)
	local id = work.carrying
	if not id then
		return nil, "The forks are empty"
	end
	local place, aim, why = ForkliftWork.nearest(work, pose, lift, false)
	if not place or not aim then
		return nil, "There's no place for it here"
	elseif why then
		return nil, why
	end
	work.pallets[id].at = place.id
	work.carrying = nil
	work.last = id
	return { kind = "SetDown", pallet = id, place = place.id, neat = ForkliftDrive.neatness(aim) }, nil
end

-- Put it back: the pallet on the forks to where it was picked up; with empty forks, the last one set
-- down to where it stood at the start. Also when the driver gets out while carrying.
function ForkliftWork.putBack(work: Work): Event?
	local id = work.carrying
	if id then
		local pallet = work.pallets[id]
		pallet.at = pallet.from
		work.carrying = nil
		return { kind = "PutBack", pallet = id, place = pallet.from }
	end
	id = work.last
	if id then
		local pallet = work.pallets[id]
		if pallet.at ~= pallet.start and ForkliftWork.palletAt(work, pallet.start) == nil then
			pallet.at = pallet.start
			work.last = nil
			return { kind = "PutBack", pallet = id, place = pallet.start }
		end
	end
	return nil
end

-- The standing pallets as solid things, for driving round them (Util/ForkliftDrive). A pallet's
-- runners are left out, so the forks slide in under its deck even when they're a little off.
function ForkliftWork.solids(work: Work): { Solid }
	local list: { Solid } = {}
	for _, p in work.pallets do
		local place = if p.at then work.places[p.at] else nil
		if place then
			table.insert(list, {
				x = place.x,
				z = place.z,
				hx = work.load.depth / 2,
				hz = work.load.width / 2,
				turn = place.heading,
				y0 = place.y + 0.38,
				y1 = place.y + work.load.height,
			})
		end
	end
	return list
end

return ForkliftWork
