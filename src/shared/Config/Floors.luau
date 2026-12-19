--!strict
-- Floor sweeping (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md): the floors swept inside the
-- Main Street shops and the Community Center lobby. Data only, so it can be tested with Lune.
-- JobService puts an invisible marker over each area and lays dust on the floor there, not under
-- the shelves, displays and counters.
--
-- Each floor is its own work area (its property is `{address} floor`), so sweeping inside doesn't
-- hold the shop's windows or sidewalk, and the other way round. The owner still waits at the till
-- (or Mr. Collins at reception) while someone sweeps: a floor counts as at their place. No dust goes
-- in `keepOut`: behind each counter, where the owner works, and round reception.
--
-- Measured from the place (2026-12-11): every shop floor is z -35 to -63 at height 0.85, from its
-- west wall to its east wall; the Community Center's center block floor is x 50 to 82, z -137 to
-- -99, at height 1.45. Each area stops a stud short of the front wall, so standing outside on the
-- sidewalk never counts as arriving. The counters are Config/Pedestrians.KEEP_CLEAR's.

local Floors = {}

export type Area = { x0: number, x1: number, z0: number, z1: number }
export type Place = { y: number, areas: { Area }, keepOut: { Area } }

-- How a floor's work area is named (what gets reserved).
function Floors.property(address: string): string
	return `{address} floor`
end

-- True if x, z is in one of these areas.
function Floors.within(areas: { Area }, x: number, z: number): boolean
	for _, a in areas do
		if x >= a.x0 and x <= a.x1 and z >= a.z0 and z <= a.z1 then
			return true
		end
	end
	return false
end

local SHOP = { z0 = -62.4, z1 = -36 } -- a shop floor, front to back

Floors.PLACES = {
	["Maple Market"] = {
		y = 0.85,
		areas = { { x0 = 27.6, x1 = 70.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		-- the counter runs along z by the west wall; Mr. Russo works between it and the wall
		keepOut = { { x0 = 27, x1 = 32.6, z0 = -50, z1 = -37.5 } },
	},
	["Spoke & Pedal"] = {
		y = 0.85,
		areas = { { x0 = 83.6, x1 = 116.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		keepOut = { { x0 = 102, x1 = 117, z0 = -63, z1 = -56.4 } },
	},
	["Threads"] = {
		y = 0.85,
		areas = { { x0 = 129.6, x1 = 166.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		keepOut = { { x0 = 131.5, x1 = 148, z0 = -63, z1 = -59.4 } },
	},
	["Hartwell Hardware"] = {
		y = 0.85,
		areas = { { x0 = 179.6, x1 = 216.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		keepOut = { { x0 = 204, x1 = 217, z0 = -63, z1 = -57.4 } },
	},
	-- the lobby: in from the front doors (west) to the back wall, between the wings' doorways
	["Community Center"] = {
		y = 1.45,
		areas = { { x0 = 51, x1 = 81.4, z0 = -136.4, z1 = -99.6 } },
		keepOut = { { x0 = 50, x1 = 54.5, z0 = -116, z1 = -109 } }, -- reception, by the door
	},
	-- (Level 11) Junction Freight & Parcel's sort floor (Mr. Hayes), on the green walkway paint
	-- (y 0.83). The racks, the sorter and the lanes stand on most of it: spots under them are left
	-- out, so the sweep follows the walkways and the open floor.
	["Junction Freight & Parcel"] = {
		y = 0.83,
		areas = { { x0 = -291, x1 = -227, z0 = -859, z1 = -822 } },
		keepOut = {},
	},
} :: { [string]: Place }

return Floors
