--!strict
-- How busy each district is: how many people are out walking and how many vehicles are on the
-- road at once, and how long before someone new arrives after one leaves. PedestrianService and
-- TrafficService read the district they run (Maplewood, the only one so far).
--
-- Maplewood is a quiet suburb, so it's kept light. A later downtown or commercial district gets
-- its own entry here with higher numbers, alongside its own walking network and streets.
--
-- (D1, docs/gameplay/PHONE_LEVEL_11_30_DATA.md) Each district also says where it comes in the
-- phone's Maps list (`order`), the ground it covers (`area`) and its Maps places (`places`). The
-- phone reads them; it never edits this file.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

-- (D1) One place in the phone's Maps list.
export type MapPlace = {
	name: string, -- "Commerce Park"
	detail: string, -- one short line: "Warehouses and loading docks"
	level: number?, -- shown from this player level on (default: the district's unlockLevel)
}

-- (D1) A rectangle of ground in studs, the same bounds shape as Config/Lifestyle homes.
export type Area = { minX: number, maxX: number, minZ: number, maxZ: number }

export type District = {
	name: string,
	kind: string, -- "Residential", "Commercial", later "Downtown"
	-- Pedestrians out at once, by role (Config/Pedestrians MANNERS has each role's habits).
	pedestrians: { [string]: number },
	-- Seconds between a pedestrian leaving the neighborhood and the next one walking in.
	pedestrianAway: { number },
	-- Vehicles on the road at once.
	vehicles: number,
	-- Seconds between a vehicle leaving at the end of a street and the next one coming in.
	vehicleRespawn: { number },
	-- (Milestone 11.7, docs/world/DISTRICT_ARCHITECTURE.md) The player level at which this district's
	-- customers start calling. Maplewood: from the start.
	unlockLevel: number,
	-- (D1) Where it comes in Maps (without it: by unlockLevel, then name).
	order: number?,
	-- (D1) The ground a player stands on in this district: the status bar and the Grind Line empty
	-- screen name the district by it. It's not a grass zone; lawns keep their own. North is -Z.
	area: Area?,
	-- (D1) Maps' list for this district, in order. A district without places isn't listed.
	places: { MapPlace }?,
}

local Districts: { [string]: District } = {
	-- A quiet suburb: 6 people and 3 vehicles (at first 11 and 5; 9 and 4 still felt busy), with
	-- long gaps before someone new arrives, so the streets are often empty for a while.
	Maplewood = {
		name = "Maplewood",
		kind = "Residential",
		pedestrians = {
			casual = 2, -- strolling between the park, the shops, the corners and the green
			dog = 2, -- walking their own dog (nothing to do with the dog-walking job)
			jogger = 1, -- running laps of the park and the block
			shopper = 1, -- on Main Street: the windows and inside the shops
		},
		pedestrianAway = { 25, 60 },
		vehicles = 3,
		vehicleRespawn = { 15, 40 },
		unlockLevel = 1,
		order = 1,
		-- everything south of Maple Creek (the creek's south bank is z -342), Maple Creek Trail included
		area = { minX = -700, maxX = 700, minZ = -342, maxZ = 320 },
		-- the five places the phone has shown since Milestone 8, word for word
		places = {
			{ name = "Maplewood Apartments", detail = "Your studio, unit 1A" },
			{ name = "Oak Ln", detail = "Houses 12 to 18" },
			{ name = "Birch Ct", detail = "Houses 3 to 9" },
			{ name = "Main St", detail = "Shops" },
			{ name = "Maplewood Park", detail = "Across from the apartments" },
		},
	},
	-- (D1, 2026-12-19) Westbridge, across Maple Creek to the north: its customers call from Level 11
	-- (Districts.calls), with no starter-job shortcut. Nobody walks or drives here yet (W17):
	-- PedestrianService and TrafficService run Maplewood's entry only, so these numbers add no one.
	-- The places are its finished areas; Downtown's are added one by one as each is built. Their
	-- names and lines were proposed to Julie (World Development's report, section 3).
	Westbridge = {
		name = "Westbridge",
		kind = "Commercial",
		pedestrians = {},
		pedestrianAway = { 25, 60 },
		vehicles = 0,
		vehicleRespawn = { 15, 40 },
		unlockLevel = 11,
		order = 2,
		-- from the creek (the bridge included) to North Avenue's far side; x to +-700 for the academy
		area = { minX = -700, maxX = 700, minZ = -1440, maxZ = -342 },
		places = {
			{ name = "Westbridge Commons", detail = "Town Hall, the lake and the event lawn" },
			{ name = "Commerce Park", detail = "Warehouses and loading docks" },
			{ name = "Motor Row", detail = "Car dealers, car care and the Travel Center" },
			{ name = "Transportation & Logistics Academy", detail = "Forklift and truck driving training" },
		},
	},
}

-- (11.7) The first district: customers without a `district` (Config/NPCs) live here, and only its
-- customers ring new players about starter jobs.
local HOME = "Maplewood"

-- The district a customer lives in (their `district`, or the first district).
local function districtOf(npcDistrict: string?): string
	return npcDistrict or HOME
end

-- (11.7) Does a customer in this district call a player at this level? Their district must be
-- open to the player; a starter job (Config/Jobs `starter`) skips the customer's own level only in
-- the first district, so nobody new is rung across town to a district they haven't reached.
-- Returns: may they call at all, and does the starter-job shortcut apply.
local function calls(npcDistrict: string?, level: number): (boolean, boolean)
	local name = districtOf(npcDistrict)
	local d = Districts[name]
	if not d or level < d.unlockLevel then
		return false, false
	end
	return true, name == HOME
end

-- (Level 11) The district a spot on the map is in (its `area`), or nil outside every area: where
-- a call's site and the player are, for the travel allowance (Config/Calls.travelFor). On a line
-- between two, the first by name.
local function at(x: number, z: number): string?
	local names = {}
	for name in Districts do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		local a = Districts[name].area
		if a and x >= a.minX and x <= a.maxX and z >= a.minZ and z <= a.maxZ then
			return name
		end
	end
	return nil
end

return setmetatable(Districts, {
	__index = { HOME = HOME, districtOf = districtOf, calls = calls, at = at },
}) :: any
