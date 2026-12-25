--!strict
-- Cargo (Milestone 7A, docs/gameplay/MILESTONE_7A_PLAN.md): what packages are, how much a vehicle
-- can carry and what fits it. Data only, so Lune can test it (Util/Cargo has the rules).
--
-- Built for every vehicle the roadmap names, not only bicycles: a vehicle's capacity is the sum of
-- its fitted cargo accessories' units, plus any it has built in (a car's trunk, later). A package
-- fits if its size is no bigger than every fitted accessory takes. Only Standard packages and the
-- Cruiser Bicycle's two accessories exist in Milestone 7A.
local Cargo = {}

-- Package sizes, smallest first, and the cargo units each takes.
export type Size = "Standard" | "Large" | "Bulky" | "Pallet"
Cargo.SIZES = {
	{ id = "Standard", units = 1 }, -- a grocery bag, a boxed order, a shopping bag
	{ id = "Large", units = 2 }, -- later: a bike wheel set, a crate of produce
	{ id = "Bulky", units = 4 }, -- later: a van only (furniture, event tables)
	{ id = "Pallet", units = 16 }, -- later: a box truck only
} :: { { id: Size, units: number } }

-- What's in a package, and how it looks on a vehicle or in hands (a Config/Props prop and scale).
export type Category =
	"Grocery"
	| "Retail"
	| "Hardware"
	| "Documents"
	| "BikeParts"
	| "Commercial"
	| "EventEquipment"
Cargo.LOOKS = {
	Grocery = { prop = "GroceryBag", scale = 0.85 },
	Retail = { prop = "ThreadsBag", scale = 0.9 },
	Hardware = { prop = "HartwellBox", scale = 0.85 },
} :: { [string]: { prop: string, scale: number } }

-- The cargo slots each vehicle has, by vehicle id (Config/Vehicles). One accessory per slot.
Cargo.VEHICLE_SLOTS = {
	CruiserBicycle = { "FrontCargo", "RearCargo" },
	RoadBike = { "FrontCargo", "RearCargo" }, -- (2026-12-25)
} :: { [string]: { string } }

-- Cargo built into a vehicle, without accessories (a car's trunk, later). Units by vehicle id.
Cargo.BUILT_IN = {} :: { [string]: number }

-- Each cargo accessory, by its Config/Items id: the slot it fills, the vehicles it fits, the units it
-- adds and the biggest package it takes, and the prop drawn on the vehicle (with where it goes, in
-- studs from the vehicle body's pivot, the middle of its bottom: x across, y up, z along, -z is
-- the front).
export type Accessory = {
	id: string,
	slot: string,
	fits: { string },
	units: number,
	maxSize: Size,
	prop: string,
	offset: { number },
	-- (2026-12-25) where it goes on a vehicle of another shape, by vehicle id (Util/Cargo.offset)
	offsets: { [string]: { number } }?,
	-- Where each package sits on it, in studs from the accessory's own pivot.
	spots: { { number } },
}
Cargo.ACCESSORIES = {
	{
		id = "FrontCargoBasket",
		slot = "FrontCargo",
		fits = { "CruiserBicycle", "RoadBike" },
		units = 2,
		maxSize = "Standard",
		prop = "CargoBasket",
		offset = { 0, 2.7, -2 }, -- over the front wheel, just under the handlebars
		offsets = { RoadBike = { 0, 2.81, -2.03 } }, -- on its front rack, between the drop bars
		spots = { { -0.27, 0.15, 0 }, { 0.27, 0.15, 0 } },
	},
	{
		id = "RearRackPanniers",
		slot = "RearCargo",
		fits = { "CruiserBicycle", "RoadBike" },
		units = 2,
		maxSize = "Standard",
		prop = "CargoPanniers",
		offset = { 0, 2.1, 1.7 }, -- over the rear wheel, behind the saddle
		offsets = { RoadBike = { 0, 2.02, 1.8 } },
		spots = { { -0.3, 0.75, 0 }, { 0.3, 0.75, 0 } }, -- on top of the rack
	},
} :: { Accessory }

Cargo.byId = {} :: { [string]: Accessory }
for _, a in Cargo.ACCESSORIES do
	assert(Cargo.byId[a.id] == nil, `Cargo: duplicate accessory {a.id}`)
	Cargo.byId[a.id] = a
end

function Cargo.accessory(id: unknown): Accessory?
	return if type(id) == "string" then Cargo.byId[id] else nil
end

function Cargo.units(size: string): number?
	for _, s in Cargo.SIZES do
		if s.id == size then
			return s.units
		end
	end
	return nil
end

-- 1 for Standard, 2 for Large, ...: a size's place in the order, for "no bigger than".
function Cargo.rank(size: string): number?
	for i, s in Cargo.SIZES do
		if s.id == size then
			return i
		end
	end
	return nil
end

return Cargo
