--!strict
-- Phone apps, in home-screen order. Locked apps still show on the home screen with the level
-- that unlocks them, so the phone doubles as a map of what's coming.
-- This module has no requires and no Roblox APIs, so it can be unit-tested with Lune.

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
	-- get their screens in Milestone 5.2, Community in 5A, the Garage in Milestone 6.3.
	{ id = "Shopping", name = "Shopping", icon = "🛒", color = { 236, 72, 153 }, unlockLevel = 2 },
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
	-- Wallpapers (2026-12-13, Config/Wallpapers): pick, buy and use phone wallpapers. Open from the
	-- start, since the free ones are everyone's. Green, the phone's own color.
	{
		id = "Wallpapers",
		name = "Wallpapers",
		icon = "🖼️",
		color = { 14, 122, 91 },
		unlockLevel = 1,
	},
}

Apps.LIST = LIST

function Apps.get(id: string): AppDef?
	for _, app in Apps.LIST do
		if app.id == id then
			return app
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
