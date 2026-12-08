--!strict
-- Purchasable items for Phase 1 (data only; shop arrives on Day 11).

export type ItemDef = {
	id: string,
	displayName: string,
	price: number,
	category: "Vehicle" | "Equipment",
	levelRequired: number,
	speedMultiplier: number?, -- vehicles: walk speed multiplier
	jobSpeedBonus: number?, -- equipment: fraction faster (0.2 = 20%)
	forJob: string?,
}

local Items: { [string]: ItemDef } = {
	Bicycle = {
		id = "Bicycle",
		displayName = "Cruiser Bicycle",
		price = 300,
		category = "Vehicle",
		levelRequired = 3,
		speedMultiplier = 1.6,
	},
	GardenGloves = {
		id = "GardenGloves",
		displayName = "Pro Garden Gloves",
		price = 150,
		category = "Equipment",
		levelRequired = 2,
		jobSpeedBonus = 0.2,
		forJob = "Gardening",
	},
	PushMower2 = {
		id = "PushMower2",
		displayName = "Wide-Deck Mower",
		price = 250,
		category = "Equipment",
		levelRequired = 3,
		jobSpeedBonus = 0.2,
		forJob = "LawnMowing",
	},
	DetailKit = {
		id = "DetailKit",
		displayName = "Detailing Kit",
		price = 200,
		category = "Equipment",
		levelRequired = 4,
		jobSpeedBonus = 0.2,
		forJob = "CarWash",
	},
}

return Items
