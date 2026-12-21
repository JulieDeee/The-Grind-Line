--!strict
-- What the phone shows for each icon pack (Shopping › Phone Studio › Icon packs; Julie, 2026-12-20,
-- docs/gameplay/ICON_PACKS.md): its tag, its status line and its button, from the server's view of
-- the player's packs. Also which picture each app draws with the pack in use.
--
-- Pure Luau with no requires and no Roblox APIs: it's given Config/IconPacks, so Lune can test it.
-- Nothing is decided here. "Use" and "Buy" go to the server (IconPackAction), which checks
-- everything again.

local PackView = {}
PackView.__index = PackView

-- A pack's place in the shop: in use, owned (bought, or free for everyone), for sale, or coming soon
-- (a Robux pack before Julie approves purchase testing, or before its developer product exists).
export type State = "InUse" | "Owned" | "Free" | "Buy" | "Soon"

-- The apps a pack's row shows, small, in the list (the whole set of 11 is on the pack's own page).
PackView.ROW_APPS = { "GrindLine", "Bank", "Maps", "Shopping", "Messages" }

-- The size of picture the phone asks Roblox for, everywhere: the list, a pack's own page, the home
-- screen, the dock and the headers. The uploaded pictures are 512 x 512; drawing them at icon size
-- would load far more than the phone shows. (Julie, 2026-12-21: the packs took a while to load.)
-- One size means each icon is fetched once, so an icon fetched in the background (preloadList)
-- shows at once on the list, on its pack's page and on the home screen.
PackView.SMALL = 150

function PackView.new(IconPacks: any)
	local self = setmetatable({
		packs = IconPacks,
		current = IconPacks.DEFAULT :: string,
		owned = {} :: { [string]: boolean },
	}, PackView)
	return self
end

export type PackView = typeof(PackView.new({ DEFAULT = "" }))

-- Takes the server's view ({ current, owned }). Returns true if it was usable. An unknown pack in
-- use counts as Standard; unknown owned ids are dropped.
function PackView.setView(self: PackView, raw: unknown): boolean
	if type(raw) ~= "table" then
		return false
	end
	local view = raw :: any
	local IconPacks = self.packs
	self.current = if IconPacks.get(view.current) then view.current else IconPacks.DEFAULT
	local owned = {}
	if type(view.owned) == "table" then
		for id, on in view.owned do
			if on == true and IconPacks.get(id) then
				owned[id] = true
			end
		end
	end
	self.owned = owned
	return true
end

function PackView.owns(self: PackView, p: any): boolean
	return p.kind == "Free" or self.owned[p.id] == true
end

function PackView.state(self: PackView, p: any): State
	if p.id == self.current then
		return "InUse"
	elseif self:owns(p) then
		return if p.kind == "Free" then "Free" else "Owned"
	elseif p.kind == "Robux" and (not self.packs.ROBUX_ON_SALE or not p.productId) then
		return "Soon"
	end
	return "Buy"
end

-- The small pill on a pack's row: "In use", "Free", "Owned", or its price (the Robux price with the
-- Robux icon, also while it's coming soon).
function PackView.tag(self: PackView, p: any): string
	local s = self:state(p)
	if s == "InUse" then
		return "In use"
	elseif s == "Free" or s == "Owned" then
		return s
	end
	return self.packs.priceText(p)
end

-- The line under the pack's name on its own page.
function PackView.status(self: PackView, p: any): string
	local s = self:state(p)
	local price = self.packs.priceText(p)
	if s == "InUse" then
		return "On your phone now"
	elseif s == "Free" then
		return "Free for everyone"
	elseif s == "Owned" then
		return "You own this"
	elseif s == "Soon" then
		return `{price} through Roblox · coming soon`
	elseif p.kind == "Robux" then
		return `{price} through Roblox · buy once, keep it`
	end
	return `{price} from your Wallet · buy once, keep it`
end

-- The big button on the pack's own page, and what it sends ("Use", "Buy", or nil for none).
function PackView.button(self: PackView, p: any): (string, string?)
	local s = self:state(p)
	if s == "InUse" then
		return "In use", nil
	elseif s == "Free" or s == "Owned" then
		return "Use this icon pack", "Use"
	elseif s == "Soon" then
		return "Coming soon", nil
	end
	return `Buy for {self.packs.priceText(p)}`, "Buy"
end

-- How many packs the player can use now (Standard and the free ones count), of how many.
function PackView.count(self: PackView): (number, number)
	local have = 0
	for _, p in self.packs.LIST do
		if self:owns(p) then
			have += 1
		end
	end
	return have, #self.packs.LIST
end

-- A pack's picture for an app at a size: Roblox's own smaller copy of the uploaded picture
-- ("rbxthumb"), or nil when the pack has none (the phone then draws its built-in icon).
function PackView.picture(self: PackView, packId: string?, appId: string, size: number): string?
	local image = self.packs.icon(packId, appId)
	local id = if image then image:match("^rbxassetid://(%d+)$") else nil
	if not id then
		return nil
	end
	return `rbxthumb://type=Asset&id={id}&w={size}&h={size}`
end

-- The picture an app draws on the home screen, the dock and its header with the pack in use.
function PackView.image(self: PackView, appId: string): string?
	return self:picture(self.current, appId, PackView.SMALL)
end

-- Every pack picture, in the order the phone fetches them in the background after joining
-- (Julie, 2026-12-21: the packs took a while to load): first the icons the list shows on each
-- pack's row, pack by pack in the list's order (Free, Buy with cash, Robux), then the rest of each
-- pack's icons for its own page. The pack in use comes first, since the home screen shows it.
-- Each picture once; packs with no pictures (Standard, for now) are left out.
function PackView.preloadList(self: PackView, kinds: { string }): { string }
	local out, seen = {}, {}
	local function add(packId: string, appId: string)
		local image = self:picture(packId, appId, PackView.SMALL)
		if image and not seen[image] then
			seen[image] = true
			table.insert(out, image)
		end
	end
	local packs = { self.current }
	for _, kind in kinds do
		for _, p in self.packs.ofKind(kind) do
			if p.id ~= self.current then
				table.insert(packs, p.id)
			end
		end
	end
	for _, packId in packs do
		for _, appId in (if packId == self.current then self.packs.APPS else PackView.ROW_APPS) do
			add(packId, appId)
		end
	end
	for _, packId in packs do
		for _, appId in self.packs.APPS do
			add(packId, appId)
		end
	end
	return out
end

return PackView
