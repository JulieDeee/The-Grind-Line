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
	},
}

return Districts
