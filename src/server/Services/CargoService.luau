-- Cargo accessories on vehicles (Milestone 7A, docs/gameplay/MILESTONE_7A_PLAN.md).
--
--   * What's fitted to each owned vehicle is saved (Inventory.VehicleFit) and decided here, never
--     on the client: the client sends only ("Fit" | "Remove", vehicleId, accessoryId). Ownership,
--     compatibility and the slot come from Config/Items, Config/Cargo and the save (Util/Cargo).
--   * A vehicle's capacity is the sum of its fitted accessories. Nothing can change during a cargo
--     route (JobService says when one is under way).
--   * A newly bought accessory is fitted to the vehicle at once if its slot is free. A newly bought
--     bicycle gets the accessories its owner already has (2026-12-25), so it carries as much.
--   * VehicleService asks for the Garage's cargo view and draws the fitted accessories on the bike
--     (this service never requires VehicleService; it tells it about changes through onChanged).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CargoConfig = require(ReplicatedStorage.Shared.Config.Cargo)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Net = require(ReplicatedStorage.Shared.Net)
local Cargo = require(ReplicatedStorage.Shared.Util.Cargo)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local InventoryService = require(script.Parent.InventoryService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local CargoService = {}

export type Result = { ok: boolean, reason: string?, message: string? }

-- Set by JobService: is this player on a cargo route now (no changes to the fit then)?
local busyCheck: (player: Player) -> boolean = function(_player: Player)
	return false
end
function CargoService.setBusyCheck(fn: (player: Player) -> boolean)
	busyCheck = fn
end

-- Called when a player's fit changes (VehicleService redraws the bike and refreshes the Garage).
local changed: { (Player, string) -> () } = {}
function CargoService.onChanged(fn: (Player, string) -> ())
	table.insert(changed, fn)
end
local function notify(player: Player, vehicleId: string)
	for _, fn in changed do
		task.spawn(fn, player, vehicleId)
	end
end

local function ownsFn(data): (id: string) -> boolean
	return function(id: string): boolean
		return data.Inventory.Items[id] ~= nil
	end
end

local function fitTable(data, vehicleId: string): Cargo.Fit
	local all = data.Inventory.VehicleFit
	if type(all) ~= "table" then
		all = {}
		data.Inventory.VehicleFit = all
	end
	local fit = all[vehicleId]
	if type(fit) ~= "table" then
		fit = {}
		all[vehicleId] = fit
	end
	return fit
end

-- What's fitted to a vehicle now (a clean copy: only valid, owned accessories).
function CargoService.fitOf(player: Player, vehicleId: string): Cargo.Fit
	local data = PlayerDataService.get(player)
	if not data then
		return {}
	end
	return Cargo.clean(vehicleId, (data.Inventory.VehicleFit or {})[vehicleId], ownsFn(data))
end

-- Cargo units the vehicle carries with what's fitted.
function CargoService.capacity(player: Player, vehicleId: string): number
	return Cargo.capacity(vehicleId, CargoService.fitOf(player, vehicleId))
end

function CargoService.canCarry(player: Player, vehicleId: string, size: string, count: number): boolean
	return Cargo.canCarry(vehicleId, CargoService.fitOf(player, vehicleId), size, count)
end

-- The most a player's vehicles can carry (the biggest of any owned vehicle), for offering routes.
function CargoService.bestCapacity(player: Player): (number, string?)
	local data = PlayerDataService.get(player)
	if not data then
		return 0, nil
	end
	local best, bestId = 0, nil
	for vehicleId in CargoConfig.VEHICLE_SLOTS do
		if data.Inventory.Items[vehicleId] ~= nil then
			local c = CargoService.capacity(player, vehicleId)
			if c > best then
				best, bestId = c, vehicleId
			end
		end
	end
	return best, bestId
end

local function change(player: Player, action: string, vehicleId: unknown, accessoryId: unknown): Result
	if type(vehicleId) ~= "string" or type(accessoryId) ~= "string" then
		return { ok = false, reason = "Unknown", message = Cargo.message("Unknown") }
	end
	local ok, reason = false, "Unknown" :: string?
	local updated = PlayerDataService.update(player, function(data)
		ok, reason = Cargo.canFit(vehicleId, accessoryId, ownsFn(data), busyCheck(player))
		if not ok then
			return
		end
		local fit = fitTable(data, vehicleId)
		if action == "Fit" then
			Cargo.fit(fit, accessoryId)
		else
			Cargo.remove(fit, accessoryId)
		end
	end)
	if not updated then
		return { ok = false, reason = "NotLoaded", message = "Your save is still loading" }
	elseif not ok then
		return { ok = false, reason = reason, message = Cargo.message(reason) }
	end
	notify(player, vehicleId)
	return { ok = true }
end

function CargoService.fit(player: Player, vehicleId: unknown, accessoryId: unknown): Result
	return change(player, "Fit", vehicleId, accessoryId)
end

function CargoService.remove(player: Player, vehicleId: unknown, accessoryId: unknown): Result
	return change(player, "Remove", vehicleId, accessoryId)
end

-- The Garage's cargo section for each owned vehicle that takes cargo: what fits it, what's owned
-- and fitted, the capacity, and why it can't be changed now (nil: it can).
export type VehicleCargo = {
	capacity: number,
	locked: string?,
	accessories: { { id: string, name: string, units: number, owned: boolean, fitted: boolean } },
}
function CargoService.viewFor(player: Player, vehicleIds: { string }): { [string]: VehicleCargo }
	local data = PlayerDataService.get(player)
	local out = {}
	if not data then
		return out
	end
	local busy = busyCheck(player)
	for _, vehicleId in vehicleIds do
		if not CargoConfig.VEHICLE_SLOTS[vehicleId] then
			continue
		end
		local fit = CargoService.fitOf(player, vehicleId)
		local list = {}
		for _, a in CargoConfig.ACCESSORIES do
			if table.find(a.fits, vehicleId) then
				local item = Items.get(a.id)
				table.insert(list, {
					id = a.id,
					name = if item then item.name else a.id,
					units = a.units,
					owned = data.Inventory.Items[a.id] ~= nil,
					fitted = fit[a.slot] == a.id,
				})
			end
		end
		out[vehicleId] = {
			capacity = Cargo.capacity(vehicleId, fit),
			locked = if busy then Cargo.message("Busy") else nil,
			accessories = list,
		}
	end
	return out
end

function CargoService.Start()
	-- Puts an owned accessory on an owned vehicle, if its slot is free.
	local function fitNew(player: Player, vehicleId: string, a: CargoConfig.Accessory)
		local fitted = false
		PlayerDataService.update(player, function(data)
			local owns = ownsFn(data)
			if not (owns(vehicleId) and owns(a.id)) then
				return
			end
			local fit = fitTable(data, vehicleId)
			if fit[a.slot] == nil and not busyCheck(player) then
				fit[a.slot] = a.id
				fitted = true
			end
		end)
		if fitted then
			notify(player, vehicleId)
		end
	end
	-- A new accessory goes on every vehicle it fits; a new vehicle gets every accessory that fits it.
	InventoryService.onBought(function(player: Player, item)
		local a = CargoConfig.accessory(item.id)
		if a then
			for _, vehicleId in a.fits do
				fitNew(player, vehicleId, a)
			end
		elseif CargoConfig.VEHICLE_SLOTS[item.id] then
			for _, other in CargoConfig.ACCESSORIES do
				if table.find(other.fits, item.id) then
					fitNew(player, item.id, other)
				end
			end
		end
	end)

	-- Anything in a save that isn't valid any more is dropped when it loads.
	PlayerDataService.onLoaded(function(_player, data)
		local all = data.Inventory.VehicleFit
		if type(all) ~= "table" then
			data.Inventory.VehicleFit = {}
			return
		end
		for vehicleId, fit in all do
			if type(vehicleId) ~= "string" or not CargoConfig.VEHICLE_SLOTS[vehicleId] then
				all[vehicleId] = nil
			else
				all[vehicleId] = Cargo.clean(vehicleId, fit, ownsFn(data))
			end
		end
	end)

	local limiter = RateLimiter.new(4, 1)
	Net.func("CargoAction").OnServerInvoke = function(
		player: Player,
		action: unknown,
		vehicleId: unknown,
		accessoryId: unknown
	)
		if action ~= "Fit" and action ~= "Remove" then
			return { ok = false, reason = "Unknown", message = Cargo.message("Unknown") }
		end
		if not limiter:allow(player) then
			return { ok = false, reason = "Busy", message = "One moment" }
		end
		return change(player, action :: string, vehicleId, accessoryId)
	end
end

return CargoService
