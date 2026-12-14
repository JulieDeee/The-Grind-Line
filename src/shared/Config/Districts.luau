--!strict
-- How busy each district is: how many people are out walking and how many vehicles are on the
-- road at once, and how long before someone new arrives after one leaves. PedestrianService and
-- TrafficService read the district they run (Maplewood, the only one so far).
--
-- Maplewood is a quiet suburb, so it's kept light. A later downtown or commercial district gets
-- its own entry here with higher numbers, alongside its own walking network and streets.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type District = {
	name: string,
	kind: string, -- "Residential", later "Commercial", "Downtown"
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

return setmetatable(Districts, {
	__index = { HOME = HOME, districtOf = districtOf, calls = calls },
}) :: any
