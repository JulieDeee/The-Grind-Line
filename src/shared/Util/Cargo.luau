--!strict
-- Cargo rules (Milestone 7A): what a vehicle can carry with its fitted accessories, and whether an
-- accessory may be fitted. Pure, so Lune can test it; CargoService and JobService ask it, and the
-- server decides. Works for any vehicle in Config/Cargo.
-- (in Roblox by instance; in Lune, which has no `script`, by path)
local CargoConfig = if script
	then require(script.Parent.Parent.Config.Cargo)
	else (require :: any)("../Config/Cargo")

local Cargo = {}

-- What's fitted to one vehicle: slot -> accessory item id (saved, Inventory.VehicleFit).
export type Fit = { [string]: string }

-- (2026-12-25) Where an accessory goes on this vehicle, in studs from the vehicle body's pivot.
function Cargo.offset(accessory: CargoConfig.Accessory, vehicleId: string): { number }
	return accessory.offsets and accessory.offsets[vehicleId] or accessory.offset
end

-- Cargo units a vehicle carries with this fit (accessories that don't fit it are ignored).
function Cargo.capacity(vehicleId: string, fit: Fit?): number
	local units = CargoConfig.BUILT_IN[vehicleId] or 0
	local slots = CargoConfig.VEHICLE_SLOTS[vehicleId]
	if not slots or not fit then
		return units
	end
	for _, slot in slots do
		local a = CargoConfig.accessory(fit[slot])
		if a and a.slot == slot and table.find(a.fits, vehicleId) then
			units += a.units
		end
	end
	return units
end

-- The biggest package size every fitted accessory takes (nil: nothing fitted).
function Cargo.maxSize(vehicleId: string, fit: Fit?): string?
	local best: number? = nil
	for _, slot in CargoConfig.VEHICLE_SLOTS[vehicleId] or {} do
		local a = fit and CargoConfig.accessory(fit[slot])
		if a and table.find(a.fits, vehicleId) then
			local r = CargoConfig.rank(a.maxSize) or 1
			best = if best then math.min(best, r) else r
		end
	end
	return if best then CargoConfig.SIZES[best].id else nil
end

-- Can `count` packages of `size` go on this vehicle with this fit?
function Cargo.canCarry(vehicleId: string, fit: Fit?, size: string, count: number): boolean
	local units = CargoConfig.units(size)
	local max = Cargo.maxSize(vehicleId, fit)
	if not units or not max then
		return false
	end
	local rank, maxRank = CargoConfig.rank(size), CargoConfig.rank(max)
	if not rank or not maxRank or rank > maxRank then
		return false
	end
	return units * count <= Cargo.capacity(vehicleId, fit)
end

export type FitReason = "Unknown" | "NotOwned" | "WrongVehicle" | "VehicleNotOwned" | "Busy"

-- Can this accessory be fitted to this vehicle now? `owns(id)` says what the player owns; `busy`
-- is true during a cargo route (no changes then).
function Cargo.canFit(
	vehicleId: string,
	accessoryId: unknown,
	owns: (id: string) -> boolean,
	busy: boolean
): (boolean, FitReason?)
	local a = CargoConfig.accessory(accessoryId)
	if not a then
		return false, "Unknown"
	elseif busy then
		return false, "Busy"
	elseif not owns(vehicleId) then
		return false, "VehicleNotOwned"
	elseif not table.find(a.fits, vehicleId) then
		return false, "WrongVehicle"
	elseif not owns(a.id) then
		return false, "NotOwned"
	end
	return true, nil
end

-- Fits it (in place; call canFit first). Returns the fit.
function Cargo.fit(fit: Fit, accessoryId: string): Fit
	local a = CargoConfig.accessory(accessoryId)
	if a then
		fit[a.slot] = a.id
	end
	return fit
end

-- Takes it off (in place). Returns the fit.
function Cargo.remove(fit: Fit, accessoryId: string): Fit
	local a = CargoConfig.accessory(accessoryId)
	if a and fit[a.slot] == a.id then
		fit[a.slot] = nil
	end
	return fit
end

-- Drops anything a save holds that isn't valid any more (an unknown accessory, one in the wrong
-- slot or for another vehicle, or one no longer owned). Returns the clean fit.
function Cargo.clean(vehicleId: string, fit: unknown, owns: (id: string) -> boolean): Fit
	local out: Fit = {}
	if type(fit) ~= "table" then
		return out
	end
	for slot, id in fit :: { [any]: any } do
		local a = CargoConfig.accessory(id)
		if
			type(slot) == "string"
			and a
			and a.slot == slot
			and table.find(a.fits, vehicleId)
			and owns(a.id)
		then
			out[slot] = a.id
		end
	end
	return out
end

local MESSAGES = {
	Unknown = "Unknown accessory",
	NotOwned = "You don't own this",
	WrongVehicle = "It doesn't fit this vehicle",
	VehicleNotOwned = "You don't own this vehicle",
	Busy = "Finish your route first",
}
function Cargo.message(reason: string?): string
	return MESSAGES[reason or ""] or "Can't do that now"
end

return Cargo
