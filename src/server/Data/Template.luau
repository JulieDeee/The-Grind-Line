--!strict
-- Default save data for a brand-new player.
-- Add new fields here freely (ProfileStore's Reconcile fills them in for existing players).
-- Renaming, moving or reshaping existing fields needs a step in Migrations.luau and a DataVersion bump.

local Migrations = require(script.Parent.Migrations)

-- reason reads "Kind: detail" ("Job: Lawn Mowing", "Equipment Purchase: Hartwell Pro Squeegee").
-- Purchases also keep the category and item id.
export type Transaction = {
	amount: number,
	reason: string,
	time: number,
	category: string?,
	itemId: string?,
}

export type Contact = {
	unlocked: boolean,
	jobsDone: number,
	byJob: { [string]: number }?,
	metAt: number?,
	lastJob: string?, -- job id of the last finished job for them
	lastJobAt: number?,
	earned: number?, -- pay and tips from them in all
}

export type PlayerData = {
	DataVersion: number,
	Cash: number,
	TotalXP: number, -- lifetime XP; it only ever grows
	-- (Level 11) Lifetime XP that doesn't count toward levels: what the Westbridge save update set
	-- aside past the start of Level 11 (Migrations step 5 -> 6). A player's level comes from
	-- TotalXP less this (Config/Levels.ofData). Never changed after that step, except by DevService.
	UnleveledXP: number,
	-- (2026-12-20) Leveling XP the curve move credited (Migrations.moveCurve), so a player keeps the
	-- level, and the XP into it, they had on the curve before Julie's. Config/Levels.ofData adds it;
	-- it's never in TotalXP. 0 for new players, set once for saves made before, never changed after
	-- except by DevService.
	CurveCreditXP: number,
	-- Professional skill experience (Config/Skills): skill id -> total, from finished jobs. Separate
	-- from TotalXP; a skill appears the first time it is earned.
	SkillXP: { [string]: number },
	-- Each skill's work record (Config/Skills Record): jobs, quality averages, perfect jobs.
	SkillStats: { [string]: any },
	Stars: number,
	Stats: {
		JobsCompleted: number,
		JobsNotFinished: number, -- before Milestone 3: jobs ended unfinished from the Studio dev panel
		JobsAbandoned: number, -- accepted jobs the player chose to quit (disconnects never count)
		LifetimeEarnings: number, -- all cash earned: base pay and tips
		BaseEarnings: number, -- base job pay (from Milestone 3 on)
		TipsEarned: number,
		PerfectJobs: number, -- finished at 100% quality
		ByJob: { [string]: number }, -- jobs finished, by job id
		-- Milestone 7A: packages delivered on routes (finished or not), counted apart from finished
		-- routes (ByJob), and the most packages on one finished route.
		PackagesDelivered: number,
		LargestRoute: number,
		-- (Milestone 10.1) seconds of play, all visits (MetricsService; time to each level)
		PlaySeconds: number,
	},
	Bank: {
		Transactions: { Transaction }, -- newest first, capped
	},
	-- Milestone 5 (Data/Inventory.luau, Config/Items). Free Standard items aren't listed.
	Inventory: {
		Items: { [string]: { boughtAt: number, price: number, migrated: boolean? } }, -- owned
		Equipped: { [string]: string }, -- slot -> item id used on every job
		JobEquipped: { [string]: { [string]: string } }, -- job id -> slot -> item id (overrides)
		-- Milestone 7A: the cargo accessories fitted to each owned vehicle (Util/Cargo).
		VehicleFit: { [string]: { [string]: string } }, -- vehicle id -> slot -> accessory item id
	},
	-- Customers the player has met (a first call rang), by customer id. jobsDone counts finished jobs
	-- for them; byJob splits that by job id. Times are os.time().
	Contacts: { [string]: Contact },
	Settings: {
		Vibrate: boolean, -- the phone buzzes instead of ringing
		EventReminders: boolean, -- a reminder before community events (Milestone 5A)
		-- Events whose reminder the player switched off in the Community app (Milestone 5A.4).
		RemindersOff: { [string]: boolean },
		-- (Preferred Work) a Config/Skills id, or "" for any available work (the default)
		PreferredWork: string,
	},
	-- Community events (Milestone 5A, Config/Events): per event id. LastRewarded is the last run
	-- rewarded (EventClock.key), so a run is never rewarded twice, on any server.
	Events: { [string]: EventStats },
	-- (Milestone 8.3) this week's finished assignments for the Community Board (Util/Leaderboards):
	-- `Week` is the ISO week ("2026_51"); a new week starts the count again
	Weekly: { Week: string, Jobs: number },
	-- Fitness (Milestone 5A): Fitness XP from confirmed activities only; never lost.
	Fitness: { XP: number },
	-- Achievements earned (Milestone 5A.5, Config/Achievements): id -> when (os.time()), and whether
	-- it was credited on joining for earlier progress. Never removed.
	Achievements: { [string]: { At: number, Backfilled: boolean? } },
	-- Level unlocks (UnlockService, Util/Unlocks), so each is announced once, on any server:
	--   Started: the first check has run (what was already open then was credited quietly);
	--   Level: the highest level whose level-up card was made;
	--   Known: every unlock key announced or credited;
	--   Unseen: unlock key -> the phone app whose icon shows a badge until it's opened;
	--   Pending: a card not yet seen (held during a job or an event, and kept over a rejoin).
	Unlocks: {
		Started: boolean,
		Level: number,
		Known: { [string]: boolean },
		Unseen: { [string]: string },
		Pending: { From: number, To: number, Keys: { string } }?,
	},
	-- Homes (Milestone 7, Config/Lifestyle, Util/HomeLayout): the home the player lives in, and each
	-- home's furniture layout (spot -> item id, decoration place -> item id), kept by home so a later
	-- private home reads the same layout. What's owned is in Inventory.Items, as for any item.
	-- (Home buying, 2026-12-27; Data/HomeSave) Owned: the homes bought, never the studio: when, the full
	-- price, and the player's level then. Interiors: each home's look and the rooms painted since
	-- (Util/InteriorRecord). Visit: how far the design visit got. Calls: Mr. Lockwood's, by kind of home.
	Homes: {
		Current: string,
		Layouts: { [string]: { Spots: { [string]: string }, Decor: { [string]: string } } },
		Owned: { [string]: { boughtAt: number, price: number, currency: string, level: number } },
		Interiors: { [string]: { Look: string, Changes: { [string]: string } } },
		Visit: { [string]: { met: boolean, rooms: { [string]: boolean } } },
		Calls: { [string]: { answer: string, rings: number, at: number } },
	},
	-- Clothing worn (Milestone 7.3, Util/Outfit): one Threads piece per slot (slot -> item id). What's
	-- owned is in Inventory.Items. The player's own avatar is never saved or changed. HatHair (F07.3):
	-- the player's "Your hair under hats" choice, "Keep" or "Hide"; unset means Hide (big hair
	-- swallowed the hats). HideHair: the 7.3 switch it replaces, kept in step (true = Hide).
	Wardrobe: {
		Worn: { [string]: string },
		HideHair: boolean?,
		HatHair: string?,
	},
	-- Messages (Milestone 7, Config/Messages, Util/Inbox): newest first, capped. Fixed texts from the
	-- game only; job offers stay on Grind Line.
	Messages: {
		List: { { [string]: any } },
		NextId: number,
	},
	-- What the Messages app has sent (Milestone 7.4, Util/MessageRules State): who has introduced
	-- themselves, what was advertised, the last times. Kept apart from the list, so trimming old
	-- messages never brings one back. Started: when the first inbox was sent (nil until level 5).
	MessageState: { [string]: any },
	FirstJoinTime: number,
	LastJoinTime: number,
	-- (Milestone 10.1) os.time() the player was last in the game (MetricsService, every 30 s): days away
	LastSeenTime: number,
	-- (Milestone 10.4) Weekly goals (Config/Retention): this week's progress, and the weeks with all
	-- three done (the profile emblem) and the rewards given. Never reduced.
	Goals: {
		Week: string,
		Progress: { [string]: number },
		Done: { [string]: boolean },
		Seen: { [string]: string },
		Completed: boolean,
		Weeks: number,
		Rewards: { string },
	},
	-- Phone wallpapers (2026-12-13, Config/Wallpapers, Data/WallpaperSave): the one in use ("" = the
	-- default), the bought ones, and the Robux receipts already granted (never granted twice).
	Wallpapers: {
		Current: string,
		Owned: { [string]: { boughtAt: number, price: number, currency: string } },
		Receipts: { string },
	},
	-- Phone icon packs (2026-12-20, Julie's decision 9; Config/IconPacks, Data/WallpaperSave's
	-- forTable): the same shape as Wallpapers. "" = Standard. Free packs are never listed. Added by
	-- Reconcile to older saves; no DataVersion change.
	IconPacks: {
		Current: string,
		Owned: { [string]: { boughtAt: number, price: number, currency: string } },
		Receipts: { string },
	},
}

export type EventStats = {
	Joined: number, -- runs signed in to
	Completed: number, -- runs finished (confirmed by the server)
	Distance: number, -- studs, from finished runs
	LastJoined: string?, -- run key
	LastRewarded: string?, -- run key
}

local Template: PlayerData = {
	DataVersion = Migrations.CURRENT_VERSION,
	Cash = 0,
	TotalXP = 0,
	UnleveledXP = 0,
	CurveCreditXP = 0,
	SkillXP = {},
	SkillStats = {},
	Stars = 0,
	Stats = {
		JobsCompleted = 0,
		JobsNotFinished = 0,
		JobsAbandoned = 0,
		LifetimeEarnings = 0,
		BaseEarnings = 0,
		TipsEarned = 0,
		PerfectJobs = 0,
		ByJob = {},
		PackagesDelivered = 0,
		LargestRoute = 0,
		PlaySeconds = 0,
	},
	Bank = {
		Transactions = {},
	},
	Inventory = {
		Items = {},
		Equipped = {},
		JobEquipped = {},
		VehicleFit = {},
	},
	Contacts = {},
	Settings = {
		Vibrate = false,
		EventReminders = true,
		-- (Milestone 7B) the phone: follow the device upright while it's open; the bigger sideways phone
		RotatePortrait = true,
		PhoneExpanded = false,
		-- (Milestone 8) who can invite me (Util/Invites: Everyone, Friends, NoOne); career earnings on
		-- my public profile
		InviteFrom = "Everyone",
		ShowEarnings = false,
		RemindersOff = {},
		-- (Preferred Work, 2026-12-13) calls lean to this skill (the Grind Line app); "" for any work
		PreferredWork = "",
	},
	Events = {},
	Weekly = { Week = "", Jobs = 0 },
	-- (Milestone 9) Training: the course in progress (a Config/Qualifications course id, "" for
	-- none) and its qualifying assignments so far. Trained / Certified: id -> os.time() finished or
	-- issued; never removed.
	Training = { Course = "", Jobs = 0 },
	Trained = {},
	Certified = {},
	-- (Level 14) Courses taught at a place (Config/Training): course id -> stages passed, until the
	-- credential is held (kept in Certified, like the certificates).
	Taught = {},
	-- (Julie, 2026-12-28) The courses whose certificate has been on the player's screen: course id -> true.
	CertificatesSeen = {},
	Fitness = { XP = 0 },
	Achievements = {},
	Unlocks = { Started = false, Level = 0, Known = {}, Unseen = {} },
	Homes = { Current = "Studio1A", Layouts = {}, Owned = {}, Interiors = {}, Visit = {}, Calls = {} },
	Wardrobe = { Worn = {}, HideHair = false },
	Messages = { List = {}, NextId = 1 },
	MessageState = {
		Intros = {},
		Advertised = {},
		Community = {},
		ThanksBy = {},
		ShopBy = {},
		Milestones = {},
	},
	FirstJoinTime = 0,
	LastJoinTime = 0,
	LastSeenTime = 0,
	Goals = { Week = "", Progress = {}, Done = {}, Seen = {}, Completed = false, Weeks = 0, Rewards = {} },
	Wallpapers = { Current = "", Owned = {}, Receipts = {} },
	IconPacks = { Current = "", Owned = {}, Receipts = {} },
}

return Template
