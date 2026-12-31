--!strict
-- Phone apps, in home-screen order. Locked apps still show on the home screen with the level
-- that unlocks them, so the phone doubles as a map of what's coming.
-- No Roblox APIs, so it can be unit-tested with Lune.

local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")

export type AppDef = {
	id: string,
	name: string,
	icon: string, -- emoji shown on the icon
	color: { number }, -- icon background, RGB 0-255
	unlockLevel: number, -- player level that opens the app (1 = from the start)
	dock: boolean?, -- also shown in the dock at the bottom of the home screen
	-- false: the icon is on the phone but its screen isn't built yet ("Coming soon"). The level-up
	-- card only announces apps that are built; switch this on when the screen lands.
	available: boolean?,
	-- true: not on the home screen before its level (the others show there with the level they open at).
	notBefore: boolean?,
	-- (P12.2; Julie, 2026-12-21) a screen that lives inside another app, with no home-screen icon:
	-- opening it opens that app there (Wallpapers: Shopping's Phone Studio). Only in Apps.HOSTED.
	host: string?,
}

local Apps = {}

local LIST: { AppDef } = {
	{
		id = "GrindLine",
		name = "Grind Line",
		icon = "📞",
		color = { 16, 185, 129 },
		unlockLevel = 1,
		dock = true,
	},
	{ id = "Bank", name = "Wallet", icon = "💰", color = { 245, 184, 61 }, unlockLevel = 1, dock = true },
	{ id = "Maps", name = "Maps", icon = "🗺️", color = { 59, 130, 246 }, unlockLevel = 1, dock = true },
	{
		id = "Contacts",
		name = "Contacts",
		icon = "👥",
		color = { 139, 92, 246 },
		unlockLevel = 1,
		dock = true,
	},
	-- Unlock levels approved 2026-12-11 (docs/gameplay/MILESTONE_5_PLAN.md). Shopping and Inventory
	-- get their screens in Milestone 5.2, Community in 5A, the Garage in Milestone 6.3. Shopping is
	-- open from Level 1 since P12.2 (approved 2026-12-18): Phone Studio's icon packs first, and each
	-- category once one of its products is reached.
	{ id = "Shopping", name = "Shopping", icon = "🛒", color = { 47, 99, 240 }, unlockLevel = 1 },
	{ id = "Inventory", name = "Inventory", icon = "🧰", color = { 217, 119, 6 }, unlockLevel = 2 },
	-- Home (Milestone 7.2): your home, its furniture and decorations, your properties. Warm brown.
	{ id = "Home", name = "Home", icon = "🏠", color = { 146, 64, 14 }, unlockLevel = 2 },
	-- Community (Milestone 5A.4): forest green, the app's own accent.
	{ id = "Community", name = "Community", icon = "🏃", color = { 22, 101, 52 }, unlockLevel = 3 },
	{
		id = "Messages",
		name = "Messages",
		icon = "💬",
		color = { 14, 165, 233 },
		unlockLevel = 5, -- (Milestone 7.4)
	},
	-- The Garage (Milestone 6.3): the player's vehicles. Teal, the app's own accent.
	{
		id = "Garage",
		name = "Garage",
		icon = "🚲",
		color = { 15, 118, 110 },
		unlockLevel = 5,
	},
	{
		id = "Skills",
		name = "Skills",
		icon = "🎓",
		color = { 234, 88, 12 },
		unlockLevel = 10, -- (Milestone 7.5) with Maplewood Professional
	},
}

-- Business (Level 17, off; Julie, 2026-12-31): the player's own company. It isn't there before its level, and it's
-- the twelfth: two full rows of four over the dock. Its pictures are made, one for each icon pack, and wait for
-- Julie's yes to upload them; until then it has this chart on navy.
-- (The switch comes to Config/Levels with the server's part; without it, it's off.)
if (Levels :: any).COMPANIES == true then
	table.insert(LIST, {
		id = "Business",
		name = "Business",
		icon = "📈",
		color = { 30, 58, 95 },
		unlockLevel = 17,
		notBefore = true,
	})
end

-- Screens that were apps and now live inside another one: no home-screen icon, no "new app" on the
-- level-up card. The id, its saves and every link to it stay: opening one opens its host there.
local HOSTED: { AppDef } = {
	-- Wallpapers (2026-12-13, Config/Wallpapers): pick, buy and use phone wallpapers. Since
	-- 2026-12-21 in Shopping › Phone Studio, from Level 2 (Julie: "start
	-- wallpaper at level 2 so we can get rid of the app and move it all over to shopping"). Every
	-- phone shows the default wallpaper before then, and a wallpaper already picked stays on.
	{
		id = "Wallpapers",
		name = "Wallpapers",
		icon = "🖼️",
		color = { 14, 122, 91 },
		unlockLevel = 2,
		host = "Shopping",
	},
}

-- The home screen's apps, in order (the level-up card announces these).
Apps.LIST = LIST
Apps.HOSTED = HOSTED

function Apps.get(id: string): AppDef?
	for _, list in { LIST, HOSTED } do
		for _, app in list do
			if app.id == id then
				return app
			end
		end
	end
	return nil
end

function Apps.isUnlocked(app: AppDef, level: number): boolean
	return level >= app.unlockLevel
end

-- Text under a home-screen icon: the name, plus "Lv N" while the app is locked.
function Apps.label(app: AppDef, level: number): string
	if Apps.isUnlocked(app, level) then
		return app.name
	end
	return `{app.name}\nLv {app.unlockLevel}`
end

return Apps
