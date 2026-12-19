--!strict
-- The Player's attributes and their budget (2026-12-19; docs/gameplay/PLAYER_ATTRIBUTE_BUDGET.md).
-- No requires and no Roblox services (Lune tests).
--
-- Roblox gives all of an instance's attributes 1,024 bytes together. Past that, SetAttribute throws
-- "Attribute total payload exceeds 1024 bytes", and the code after it never runs: version 87's
-- driving stopped halfway through getting in that way, on a well-used save.
--
-- So every attribute any script writes on a Player is listed here, with who writes it and the most
-- it can hold, and tests/run.luau checks that:
--   * the list's worst case stays within BUDGET (the rest of the 1,024 is a margin);
--   * no script writes a Player attribute that isn't listed;
--   * Gameplay's services write through `set`, which can't throw.
-- A new Player attribute needs a line here, agreed with Gameplay (who keep the budget), and room for
-- it under BUDGET. Anything bigger, or anything about one job, home or vehicle, belongs on that
-- thing's own instance, or in a remote, not on the Player.

local PlayerAttributes = {}

PlayerAttributes.LIMIT = 1024 -- Roblox's total for one instance
-- The most the list below may add up to. The rest is a margin, as `cost` is an estimate.
PlayerAttributes.BUDGET = 896

export type Kind = "number" | "boolean" | "string"
export type Entry = {
	name: string,
	kind: Kind,
	maxLength: number?, -- a string's longest value
	owner: string, -- the script that writes it
	side: "server" | "client", -- client: on that player's own screen only (never replicated)
}

local function e(
	name: string,
	kind: Kind,
	owner: string,
	side: "server" | "client",
	maxLength: number?
): Entry
	return { name = name, kind = kind, owner = owner, side = side, maxLength = maxLength }
end

PlayerAttributes.LIST = {
	-- Gameplay: PlayerDataService (the HUD, the phone and the dev panel read these)
	e("Cash", "number", "PlayerDataService", "server"),
	e("Level", "number", "PlayerDataService", "server"),
	e("XPIntoLevel", "number", "PlayerDataService", "server"),
	e("XPForNext", "number", "PlayerDataService", "server"),
	e("TotalXP", "number", "PlayerDataService", "server"),
	e("Stars", "number", "PlayerDataService", "server"),
	e("Vibrate", "boolean", "PlayerDataService", "server"),
	e("EventReminders", "boolean", "PlayerDataService", "server"),
	e("RotatePortrait", "boolean", "PlayerDataService", "server"),
	e("PhoneExpanded", "boolean", "PlayerDataService", "server"),
	e("InviteFrom", "string", "PlayerDataService", "server", 8), -- Everyone, Friends or NoOne
	e("ShowEarnings", "boolean", "PlayerDataService", "server"),
	e("FitnessLevel", "number", "PlayerDataService", "server"),
	e("FitnessXP", "number", "PlayerDataService", "server"),
	e("DataLoaded", "boolean", "PlayerDataService", "server"),
	-- Gameplay: MovementService
	e("WalkSpeed", "number", "MovementService", "server"),
	e("WalkSpeedFrom", "string", "MovementService", "server", 7), -- Job, Vehicle, Fitness, Default
	-- Transportation & Logistics
	e("Riding", "boolean", "VehicleService", "server"),
	e("DrivingRole", "string", "DrivingController", "client", 9), -- Driver or Passenger
	-- Fashion
	e("ThreadsLeftOff", "string", "WardrobeService", "server", 50),
	e("ThreadsScreenWait", "number", "WardrobeService", "server"),
	e("ThreadsJoinMode", "string", "ClothingLoader", "client", 4), -- all or some
	e("ThreadsJoinPieces", "number", "ClothingLoader", "client"),
	e("ThreadsJoinSeconds", "number", "ClothingLoader", "client"),
	e("ThreadsJoinRetried", "number", "ClothingLoader", "client"),
	e("ThreadsJoinFailed", "number", "ClothingLoader", "client"),
} :: { Entry }

local byName: { [string]: Entry } = {}
for _, entry in PlayerAttributes.LIST do
	byName[entry.name] = entry
end

function PlayerAttributes.find(name: string): Entry?
	return byName[name]
end

-- About what one attribute costs of the 1,024 bytes: its name, its value and 10 bytes more (QA's
-- measure, 2026-12-19). A number is 8 bytes, true or false 1, a string its length.
function PlayerAttributes.costOf(name: string, value: any): number
	local size = if type(value) == "string" then #value elseif type(value) == "boolean" then 1 else 8
	return #name + size + 10
end

-- The most one listed attribute can cost.
function PlayerAttributes.cost(entry: Entry): number
	local size = if entry.kind == "string"
		then entry.maxLength or 50
		elseif entry.kind == "boolean" then 1
		else 8
	return #entry.name + size + 10
end

-- The list's worst case: the server's attributes (every screen sees them), or with "client" also
-- the ones a player's own screen adds (the most that player's copy holds).
function PlayerAttributes.worstCase(side: "server" | "client"): number
	local total = 0
	for _, entry in PlayerAttributes.LIST do
		if entry.side == "server" or side == "client" then
			total += PlayerAttributes.cost(entry)
		end
	end
	return total
end

-- What an instance's attributes cost now, by `costOf` (GetAttributes' table).
function PlayerAttributes.estimate(attributes: { [string]: any }): number
	local total = 0
	for name, value in attributes do
		total += PlayerAttributes.costOf(name, value)
	end
	return total
end

-- Players already warned about a name (weak keys, so a player who leaves is dropped).
local warned: { [any]: { [string]: boolean } } = setmetatable({}, { __mode = "k" }) :: any

-- Sets one of the Player's attributes so it can never stop the code that calls it. A refused write
-- is warned about once per player and name, and the old value stays. Writes only when the value
-- differs. True when the attribute holds `value` afterwards.
function PlayerAttributes.set(player: Instance, name: string, value: any): boolean
	if player:GetAttribute(name) == value then
		return true
	end
	local ok, err = pcall(player.SetAttribute, player, name, value)
	if not ok then
		local seen = warned[player]
		if not seen then
			seen = {}
			warned[player] = seen
		end
		if not seen[name] then
			seen[name] = true
			warn(`[PlayerAttributes] {player.Name}: {name} wasn't set ({err})`)
		end
	end
	return ok
end

return PlayerAttributes
