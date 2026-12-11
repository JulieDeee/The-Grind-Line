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
	-- 9 people and 4 vehicles: about 15% quieter than at first (11 and 5), with a little longer
	-- between arrivals, so the streets feel peaceful rather than busy.
	Maplewood = {
		name = "Maplewood",
		kind = "Residential",
		pedestrians = {
			casual = 3, -- strolling between the park, the shops, the corners and the green
			dog = 2, -- walking their own dog (nothing to do with the dog-walking job)
			jogger = 2, -- running laps of the park and the block
			shopper = 2, -- on Main Street: the windows and inside the shops
		},
		pedestrianAway = { 10, 28 },
		vehicles = 4,
		vehicleRespawn = { 4, 12 },
	},
}

return Districts
