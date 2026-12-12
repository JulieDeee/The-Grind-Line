--!strict
-- What a player wears (Milestone 7.3; Config/Lifestyle, docs/gameplay/CLOTHING_DESIGNS.md): one
-- Threads piece in each slot (Lifestyle.WEAR_SLOTS), saved as Data Wardrobe.Worn ({ [slot]: itemId }).
--
-- Only pieces the player owns. Nothing of the player's own avatar is saved here: their face, skin,
-- body, hair and accessories are never changed, so "My own avatar" is simply an empty outfit.
-- Wearing a piece replaces whatever was in its slot (a cap and a beanie are both Head), so two
-- pieces never fight over one place. A preview never goes through here: it isn't saved.
--
-- Pure Luau: items come in as arguments (Lifestyle.get), so Lune can test it.

export type Worn = { [string]: string }

local Outfit = {}

Outfit.REASONS = {
	Unknown = "Unknown",
	NotWearable = "NotWearable",
	NotOwned = "NotOwned",
	NotWorn = "NotWorn",
}

-- A piece that can be worn: a listed clothing piece with a slot and its model or art made.
function Outfit.isWearable(item: any): boolean
	return type(item) == "table"
		and type(item.wear) == "string"
		and item.listed == true
		and (item.model ~= nil or item.art ~= nil)
end

-- A saved outfit made safe: only known slots, each with an owned wearable piece meant for it.
function Outfit.clean(worn: unknown, slots: { string }, lookup: (string) -> any, owns: (any) -> boolean): Worn
	local out: Worn = {}
	if type(worn) ~= "table" then
		return out
	end
	for _, slot in slots do
		local id = (worn :: any)[slot]
		local item = if type(id) == "string" then lookup(id) else nil
		if item and Outfit.isWearable(item) and item.wear == slot and owns(item) then
			out[slot] = id
		end
	end
	return out
end

-- Puts a piece on. Returns (ok, reason, the id it replaced in that slot, if any).
function Outfit.wear(worn: Worn, item: any, owned: boolean): (boolean, string?, string?)
	if type(item) ~= "table" then
		return false, Outfit.REASONS.Unknown, nil
	end
	if not Outfit.isWearable(item) then
		return false, Outfit.REASONS.NotWearable, nil
	end
	if not owned then
		return false, Outfit.REASONS.NotOwned, nil
	end
	local before = worn[item.wear]
	worn[item.wear] = item.id
	return true, nil, if before ~= item.id then before else nil
end

-- Takes off whatever is in a slot.
function Outfit.remove(worn: Worn, slot: unknown): (boolean, string?)
	if type(slot) ~= "string" or worn[slot] == nil then
		return false, Outfit.REASONS.NotWorn
	end
	worn[slot] = nil
	return true, nil
end

-- "My own avatar": everything from Threads off at once.
function Outfit.restore(worn: Worn)
	table.clear(worn)
end

-- The pieces worn, in slot order (for dressing and for the Wardrobe).
function Outfit.pieces(worn: Worn, slots: { string }, lookup: (string) -> any): { any }
	local out = {}
	for _, slot in slots do
		local id = worn[slot]
		local item = id and lookup(id)
		if item then
			table.insert(out, item)
		end
	end
	return out
end

-- A preview on top of the outfit: the same, with one piece in its slot. Never saved.
function Outfit.withPreview(worn: Worn, item: any): Worn
	local out = table.clone(worn)
	if Outfit.isWearable(item) then
		out[item.wear] = item.id
	end
	return out
end

-- Given pieces due at this level and not yet owned (the level 10 cap), made ones only.
function Outfit.grantsDue(items: { any }, level: number, owns: (any) -> boolean): { any }
	local out = {}
	for _, item in items do
		local grant = item.grant
		if grant and item.listed == true and level >= grant.level and not owns(item) then
			table.insert(out, item)
		end
	end
	return out
end

return Outfit
