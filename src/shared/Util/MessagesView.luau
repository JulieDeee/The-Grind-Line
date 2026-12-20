--!strict
-- What the Messages app says about where its messages come from, worked out from config (Levels
-- 11–30, L8; docs/gameplay/PHONE_LEVEL_11_30_DATA.md), so a new district or sender needs no phone
-- change:
--   * the empty inbox's line follows the districts the player has reached (Config/Districts
--     `unlockLevel`), in the phone's order;
--   * a conversation's last line names the sender's own district (Config/NPCs `district`);
--   * (D5) Directions to a shop: a Config/Messages PLACES entry as before, or else the shop's own
--     sender entry, its `path` from Workspace (default MainStreet[place]).
-- With Maplewood alone every line reads exactly as it did before.
--
-- Pure Luau with no requires: the app passes the config in, so Lune tests any levels and districts.

local MessagesView = {}

export type DistrictLike = { name: string, unlockLevel: number, order: number? }

-- The districts open at this level, in the phone's order (`order`, then unlockLevel, then name).
function MessagesView.reached(districts: { [string]: any }, level: number): { string }
	local list: { DistrictLike } = {}
	for _, d in districts do
		if
			type(d) == "table"
			and type(d.name) == "string"
			and type(d.unlockLevel) == "number"
			and d.unlockLevel <= level
		then
			table.insert(list, d)
		end
	end
	table.sort(list, function(a, b)
		local oa, ob = a.order or math.huge, b.order or math.huge
		if oa ~= ob then
			return oa < ob
		elseif a.unlockLevel ~= b.unlockLevel then
			return a.unlockLevel < b.unlockLevel
		end
		return a.name < b.name
	end)
	local names = {}
	for _, d in list do
		table.insert(names, d.name)
	end
	return names
end

-- "Maplewood", "Maplewood and Westbridge", "Maplewood, Westbridge and Cedarbrook".
function MessagesView.joined(names: { string }): string
	if #names <= 1 then
		return names[1] or ""
	end
	return `{table.concat(names, ", ", 1, #names - 1)} and {names[#names]}`
end

-- The empty inbox's line. One district: as before ("Maplewood's residents, shops and the Community
-- Center…"); more: every district reached, by name.
function MessagesView.emptyText(names: { string }): string
	if #names <= 1 then
		local only = names[1]
		return if only
			then `{only}'s residents, shops and the Community Center write to you here as you work around town.`
			else "Residents, shops and the Community Center write to you here as you work around town."
	end
	return `Residents, shops and businesses in {MessagesView.joined(names)} write to you here as you work `
		.. "around town."
end

-- The line under a conversation.
function MessagesView.footer(district: string?): string
	return if district
		then `Messages from {district} can't be replied to.`
		else "These messages can't be replied to."
end

export type SenderLike = { id: string, name: string, place: string?, path: { string }? }

-- (D5) The way to a shop that has no PLACES entry: its sender entry's `path` from Workspace, or
-- MainStreet[place]. Nil when the shop is unknown or names neither.
function MessagesView.shopPath(shops: { [string]: SenderLike }, id: string): ({ string }?, string?)
	local shop = shops[id]
	if type(shop) ~= "table" then
		return nil, nil
	end
	if type(shop.path) == "table" and #shop.path > 0 then
		return shop.path, shop.name
	elseif type(shop.place) == "string" then
		return { "MainStreet", shop.place }, shop.name
	end
	return nil, nil
end

return MessagesView
