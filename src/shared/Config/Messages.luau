--!strict
-- Messages (Milestone 7, docs/gameplay/MILESTONE_7_PLAN.md): the kinds of message the Messages app
-- (level 5) shows, who sends them, the buttons a message may carry, and how often each kind comes.
-- The texts are in Config/MessageTexts; the rules that pick them are in Util/MessageRules.
--
-- Every message is fixed text written by the game: players never type any, so nothing to filter.
-- Job offers are never messages: they stay on Grind Line (approved 2026-12-12).
--
-- Kinds that later milestones fill are listed now and switched off, so the app and the save need no
-- change when they come.
--
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type Kind = {
	id: string,
	name: string, -- shown on the message ("Thank-you")
	enabled: boolean, -- false: reserved for a later milestone; Inbox.add refuses it
	later: string?, -- what brings it
	keep: boolean?, -- one-time messages kept when the inbox trims older routine ones
}

export type Sender = {
	id: string,
	name: string,
	npc: string?, -- Config/NPCs id: who writes for it (and their portrait)
	place: string?, -- the Main Street shop (Workspace.MainStreet child), for Directions
	-- (D5, Level 11) the shop's instance from Workspace, for Directions to a shop outside Main
	-- Street, e.g. { "Westbridge", "CommercePark", "Keystone" }. Without it: MainStreet[place].
	path: { string }?,
}

export type Place = {
	name: string, -- on the directions pin and the button
	path: { string }?, -- an instance under Workspace whose position is the target
	at: { number }?, -- or a fixed spot { x, y, z }
	radius: number, -- directions end this close
}

local Messages = {}

-- The four kinds of Phase 7.4, and the later ones (documentation only, switched off).
Messages.KINDS = {
	Thanks = { id = "Thanks", name = "Thank-you", enabled = true },
	NewCustomer = { id = "NewCustomer", name = "Introduction", enabled = true, keep = true },
	ShopNews = { id = "ShopNews", name = "Shop news", enabled = true },
	Community = { id = "Community", name = "Community", enabled = true },
	-- (Milestone 7.5) A career milestone's one special message (Config/Milestones: Mr. Collins at
	-- level 10). Sent once, saved at once, never trimmed. Not the Career kind below, which stays off.
	Milestone = { id = "Milestone", name = "Milestone", enabled = true, keep = true },
	-- Later (not in Milestone 7):
	Career = { id = "Career", name = "Career opportunity", enabled = false, later = "Milestone 9" },
	Certification = {
		id = "Certification",
		name = "Certification",
		enabled = false,
		later = "Milestone 9 (Community Center courses)",
	},
	Contract = { id = "Contract", name = "Commercial contract", enabled = false, later = "Westbridge" },
	Business = {
		id = "Business",
		name = "Business",
		enabled = false,
		later = "Business ownership",
	},
	Employee = { id = "Employee", name = "Your team", enabled = false, later = "Business ownership" },
	Supplier = { id = "Supplier", name = "Supplier", enabled = false, later = "Business ownership" },
	Property = { id = "Property", name = "Property", enabled = false, later = "Private homes" },
	-- (Level 11) Mr. Collins's Westbridge welcome: sent once (MessageState.Milestones), never trimmed.
	District = { id = "District", name = "New district", enabled = true, keep = true },
	Achievement = { id = "Achievement", name = "Recognition", enabled = false, later = "Later milestone" },
	Investment = { id = "Investment", name = "Investment", enabled = false, later = "Later milestone" },
} :: { [string]: Kind }

-- The Main Street shops, and who writes for each (the owner, with their portrait).
Messages.SHOPS = {
	MapleMarket = { id = "MapleMarket", name = "Maple Market", npc = "Russo", place = "Grocery" },
	Threads = { id = "Threads", name = "Threads", npc = "Harper", place = "Clothing" },
	SpokeAndPedal = { id = "SpokeAndPedal", name = "Spoke & Pedal", npc = "Cooper", place = "BikeShop" },
	Hartwell = { id = "Hartwell", name = "Hartwell Hardware", npc = "Wilson", place = "Hardware" },
	CommunityCenter = { id = "CommunityCenter", name = "Maplewood Community Center", npc = "Collins" },
} :: { [string]: Sender }

-- Where a Directions button can lead (Target = a key here).
Messages.PLACES = {
	MapleMarket = {
		name = "Maple Market",
		path = { "MainStreet", "Grocery", "Counter", "PurchasePoint" },
		radius = 8,
	},
	Threads = {
		name = "Threads",
		path = { "MainStreet", "Clothing", "Counter", "PurchasePoint" },
		radius = 8,
	},
	SpokeAndPedal = {
		name = "Spoke & Pedal",
		path = { "MainStreet", "BikeShop", "Counter", "PurchasePoint" },
		radius = 8,
	},
	Hartwell = {
		name = "Hartwell Hardware",
		path = { "MainStreet", "Hardware", "Counter", "PurchasePoint" },
		radius = 8,
	},
	-- the Running Club's meeting point (Config/Events)
	Fountain = { name = "the park fountain", at = { -150, 0.35, -108 }, radius = 18 },
	-- (Level 11) Westbridge's businesses, at the counter or place their jobs start (their service
	-- points share one name, so a path can't pick one out). Checked with the first playtest.
	WestbridgeProduce = { name = "Westbridge Produce", at = { -511, 0.8, -475.5 }, radius = 10 },
	KeystoneFoods = { name = "Harvest Foods", at = { -541, 0.8, -586.3 }, radius = 10 },
	CopperSpoon = { name = "The Copper Spoon", at = { -460.5, 0.8, -687.5 }, radius = 10 },
	SawyerLumber = { name = "Sawyer Lumber", at = { -497, 0.8, -817 }, radius = 10 },
	StarLaundry = { name = "Star Laundry", at = { -258, 0.8, -485 }, radius = 10 },
	BrightwaterLinen = { name = "Brightwater Linen", at = { -261.1, 0.8, -603 }, radius = 10 },
	LakesideEventRentals = { name = "Lakeside Event Rentals", at = { -279.25, 0.8, -706 }, radius = 10 },
	JunctionFreight = { name = "Junction Freight & Parcel", at = { -224.5, 0.8, -811.2 }, radius = 10 },
	TownHall = { name = "Westbridge Town Hall", at = { -142.5, 2.6, -478.15 }, radius = 10 },
	TravelCenter = { name = "the Westbridge Travel Center", at = { 539.5, 0.2, -543 }, radius = 16 },
	AutoSpa = { name = "Precision Auto Spa", at = { 654, 0.25, -516 }, radius = 12 },
	-- (2026-12-20) Motor Row's first lot from Gateway Drive: its drive (tools/westbridge-build/EconomyMotors)
	EconomyMotors = { name = "Economy Motors", at = { 321, 0.2, -460 }, radius = 14 },
	-- (Level 13) the event lawn's gravel path, where the walk from the club plaza meets it, and the
	-- Academy's enrollment counter (Config/Deliveries)
	WestbridgeCommons = { name = "Westbridge Commons", at = { 62, 0.2, -524 }, radius = 14 },
	TransportAcademy = { name = "the T&L Academy", at = { -658.25, 0.8, -860.25 }, radius = 10 },
	-- (Level 18) the front walk, between the bakery's door and the trattoria's (World's RestaurantRow builder)
	RestaurantRow = { name = "Restaurant Row", at = { 110, 0.8, -907.5 }, radius = 20 },
	-- (Level 15) the deck's far end, by the Row button (Config/Rowing BUTTON)
	LakeDeck = { name = "the lake", at = { -110, 0.6, -641 }, radius = 7 },
	-- (Level 15) in front of Mr. Langford's desk, upstairs (Config/Properties DESK)
	Fernway = { name = "Mr. Langford's office", at = { 521.35, 13.2, -819 }, radius = 6 },
} :: { [string]: Place }

-- What a message's one button can do:
--   OpenApp (Target: an app id in BUTTON_APPS), Product (Target: an item id: its Shopping page),
--   Directions (Target: a PLACES key), Contact (Target: a customer: opens Contacts).
Messages.BUTTONS =
	{ OpenApp = true, Directions = true, Product = true, Contact = true } :: { [string]: boolean }

-- Apps a button may open. (D5, Level 11) Bank (shown as the Wallet) and Home too.
Messages.BUTTON_APPS = {
	Shopping = true,
	Community = true,
	Contacts = true,
	Garage = true,
	Skills = true,
	Bank = true,
	Home = true,
} :: { [string]: boolean }

-- Retention: saved messages, newest first. Past CAP, the oldest routine message goes first
-- (thank-yous, shop news, community); introductions (`keep`) go only if nothing else can.
-- Delivery history (who has introduced themselves, what was advertised) is saved apart, in
-- MessageState, so trimming never brings a message back.
Messages.CAP = 60
Messages.TEXT_MAX = 400 -- characters, to keep saves small

-- How often messages come (seconds of real time; MessageState keeps the last times, so they hold
-- across rejoining). Defaults proposed 2026-12-12, for review.
Messages.FREQUENCY = {
	-- The server looks for a due message this often while the player is in the game.
	tickSeconds = 60,
	-- Nothing routine in the first minutes after joining.
	joinQuietSeconds = 120,
	-- Never two routine messages closer than this (a thank-you after a job, and the first inbox
	-- when Messages opens, don't wait for it).
	minGapSeconds = 240,
	-- Thank-yous: a chance after a finished job, by how well the customer knows the player.
	thanks = {
		chance = { New = 0.6, Returning = 0.3, Regular = 0.2 },
		minQuality = 0.6, -- below this, no thank-you
		perCustomerSeconds = 1800, -- the same customer thanks at most once in 30 min
		anySeconds = 420, -- at most one thank-you in 7 min, from anyone
		delay = { 20, 45 }, -- it arrives this many seconds after the job
	},
	-- Introductions: once per customer, when the player can first work for them and hasn't met them.
	intro = { gapSeconds = 300 },
	-- (Level 11) Westbridge's welcome and introductions (MessageRules.westbridgeDue): one every 3
	-- minutes from the welcome on; one that waits on a first job is due anyway 20 minutes after
	-- that customer was introduced. Proposed with the Level 11 build, for the playtest.
	-- (Julie, 2026-12-19 late, L2) The first Level 11 call's customer, Mrs. Bennett, is introduced
	-- firstGapSeconds after the welcome while her call is still to come.
	westbridge = { gapSeconds = 180, fallbackSeconds = 1200, firstGapSeconds = 30 },
	-- Shop news: each product at most once, never one the player owns; one every 30 min at most, the
	-- same shop at most once an hour.
	shop = { gapSeconds = 1800, perShopSeconds = 3600 },
	-- Community: each message once, or again only after its own repeat time; one an hour at most.
	-- The Running Club's own reminder (EventService, at :55) is unchanged and separate.
	community = { gapSeconds = 3600 },
	-- When Messages opens (reaching level 5, or the first join after this update for a player
	-- already there): a small first inbox, at most this many.
	firstInbox = 3,
}

-- How a new message shows: the app's badge (and the phone button's count) always; a quiet note on the
-- phone's screen only while the phone is already open. No sound and nothing over the game.
Messages.NOTIFY = {
	phoneToast = true,
}

return Messages
