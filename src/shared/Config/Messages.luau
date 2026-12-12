--!strict
-- Messages (Milestone 7, docs/gameplay/MILESTONE_7_PLAN.md): the kinds of message the Messages app
-- (level 5) shows, who sends them, and the buttons a message may carry. Phase 7.1 is the data only;
-- the app and the texts come in 7.4.
--
-- Every message is fixed text written by the game: players never type any, so nothing to filter.
-- Job offers are never messages: they stay on Grind Line (approved 2026-12-12).
--
-- Kinds that later milestones fill are listed now and switched off, so the app and the save need no
-- change when they come: careers (Milestone 9), businesses and properties.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type Kind = {
	id: string,
	name: string,
	enabled: boolean, -- false: reserved for a later milestone; Inbox.add refuses it
	later: string?, -- what brings it
}

export type Sender = {
	id: string,
	name: string,
	npc: string?, -- Config/NPCs id, for the portrait
	place: string?, -- a shop or building, for Directions
}

local Messages = {}

Messages.KINDS = {
	Thanks = { id = "Thanks", name = "Thank-yous", enabled = true },
	NewCustomer = { id = "NewCustomer", name = "New customers", enabled = true },
	ShopNews = { id = "ShopNews", name = "Shop news", enabled = true },
	Community = { id = "Community", name = "Community events", enabled = true },
	Career = { id = "Career", name = "Career opportunities", enabled = false, later = "Milestone 9" },
	Business = {
		id = "Business",
		name = "Business opportunities",
		enabled = false,
		later = "Business ownership",
	},
	Property = { id = "Property", name = "Properties", enabled = false, later = "Private homes" },
} :: { [string]: Kind }

-- Senders that aren't customers (customers send as their Config/NPCs id).
Messages.SHOPS = {
	MapleMarket = { id = "MapleMarket", name = "Maple Market", place = "Grocery" },
	Threads = { id = "Threads", name = "Threads", place = "Clothing" },
	SpokeAndPedal = { id = "SpokeAndPedal", name = "Spoke & Pedal", place = "BikeShop" },
	Hartwell = { id = "Hartwell", name = "Hartwell Hardware", place = "Hardware" },
	CommunityCenter = { id = "CommunityCenter", name = "Maplewood Community Center", npc = "Collins" },
} :: { [string]: Sender }

-- What a message's one button can do.
Messages.BUTTONS = { OpenApp = true, Directions = true } :: { [string]: boolean }

Messages.CAP = 100 -- saved messages, newest first; the oldest go past this
Messages.TEXT_MAX = 400 -- characters, to keep saves small

return Messages
