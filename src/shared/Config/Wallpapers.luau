--!strict
-- Phone wallpapers (2026-12-13; docs/gameplay/WALLPAPER_PROMPTS.md). Cosmetic only: a wallpaper
-- changes the phone's home screen and nothing else.
--
--   * Free: everyone has them; pick one any time.
--   * Cash: bought once with in-game cash (WallpaperService, all checks on the server).
--   * Robux: bought once through Roblox (a developer product each, 5 Robux). The server grants it
--     when Roblox sends the receipt, saves it, and never charges twice: owned ones show "Use".
--
-- Two pictures each, uploaded to Roblox (2026-12-18, for a collection of 100 and more):
--   image  576x1024, the full picture: the home screen and the large preview (Roblox's limit is 1024)
--   thumb  216x384, what the Wallpapers grid shows, loaded only as it scrolls into view; about a
--          seventh of the full picture's memory
-- tools/wallpapers/prepare.ps1 makes both from the full-size originals in the project's wallpapers/
-- folder. Ids never change once shipped (they're keys in saves).
--
-- Themes: every wallpaper has one or more from THEMES; the Wallpapers app filters by them.
-- PENDING: new designs uploaded but not given a price yet (Julie decides free, cash or Robux). They
-- are never shown or usable (Wallpapers.get doesn't know them); a priced one moves into LIST.
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type Kind = "Free" | "Cash" | "Robux"

export type Wallpaper = {
	id: string,
	name: string,
	kind: Kind,
	price: number, -- 0 for Free; dollars for Cash; Robux for Robux
	image: string, -- rbxassetid, 576x1024
	thumb: string, -- rbxassetid, 216x384
	themes: { string },
	productId: number?, -- Robux only: the developer product
}

-- A design waiting for its price (PENDING).
export type Design = {
	id: string,
	name: string,
	image: string,
	thumb: string,
	themes: { string },
}

local Wallpapers = {}

-- The wallpaper every phone starts with: Blue Hour (Julie's pick, 2026-12-18; P12.2 decision 2).
-- It was Green Ribbons from 2026-12-13, which stays free for anyone to pick. Changing this changes
-- the phone of every player who never picked one, and nobody else's.
Wallpapers.DEFAULT = "BlueHour"

-- Cash price of every Cash wallpaper ($300, the user's choice on 2026-12-13: in line with the
-- furniture and tools, about 20 minutes of work for a new player).
Wallpapers.CASH_PRICE = 300
-- Robux price of every Robux wallpaper (each developer product is set to this in Creator Hub).
Wallpapers.ROBUX_PRICE = 5

-- The shop's sections, in order.
Wallpapers.SECTIONS = {
	{ kind = "Free" :: Kind, title = "Free" },
	{ kind = "Cash" :: Kind, title = "Buy with cash" },
	{ kind = "Robux" :: Kind, title = "Robux" },
}

-- The themes, in the order the app shows them. Add one here before using it below.
Wallpapers.THEMES = {
	"Abstract",
	"Animals",
	"City",
	"Music",
	"Street art",
	"Vehicles",
	"Sports",
	"Space",
	"Nature",
	"Gaming",
	"Fantasy",
}

-- What a purchase is called in the Bank app.
Wallpapers.PURCHASE_LABEL = "Wallpaper Purchase"

local function asset(n: number): string
	return `rbxassetid://{n}`
end

local function free(id: string, name: string, image: number, thumb: number, themes: { string }): Wallpaper
	return {
		id = id,
		name = name,
		kind = "Free",
		price = 0,
		image = asset(image),
		thumb = asset(thumb),
		themes = themes,
	}
end

local function cash(id: string, name: string, image: number, thumb: number, themes: { string }): Wallpaper
	return {
		id = id,
		name = name,
		kind = "Cash",
		price = Wallpapers.CASH_PRICE,
		image = asset(image),
		thumb = asset(thumb),
		themes = themes,
	}
end

local function robux(
	id: string,
	name: string,
	image: number,
	thumb: number,
	themes: { string },
	product: number
): Wallpaper
	return {
		id = id,
		name = name,
		kind = "Robux",
		price = Wallpapers.ROBUX_PRICE,
		image = asset(image),
		thumb = asset(thumb),
		themes = themes,
		productId = product,
	}
end

-- id, name, picture, thumbnail, themes (and the developer product for Robux ones)
local LIST: { Wallpaper } = {
	free("BlueHour", "Blue Hour", 137888129896861, 70923997699987, { "Nature", "Space" }),
	free("GreenRibbons", "Green Ribbons", 89809887403254, 129706306863010, { "Abstract" }),
	free("CleanGreen", "Clean Green", 99908746688197, 132669760594784, { "Abstract" }),
	free("CleanTeal", "Clean Teal", 135697977407002, 125589384583948, { "Abstract" }),
	free("MaplewoodDusk", "Maplewood Dusk", 131844460095002, 80372395930871, { "City" }),
	free("CityGlow", "City Glow", 75668078497697, 138853385878039, { "City" }),
	free("NeonGamingRoom", "Neon Gaming Room", 87818883606964, 91249521957049, { "Gaming" }),
	free("MegaShark", "Mega Shark", 96684514499491, 140729056861415, { "Animals", "Nature" }),
	free("BunnyCloud", "Bunny Cloud", 84526910932558, 114370900812426, { "Animals" }),
	free("PuppyPile", "Puppy Pile", 97525351698495, 137086012289974, { "Animals" }),
	free("SprayWall", "Spray Wall", 136056095338097, 126160131103187, { "Street art" }),

	cash("PaintSplash", "Paint Splash", 135417079744898, 75262467883812, { "Abstract" }),
	cash("SkatePark", "Skate Park", 82522660699764, 106272122457265, { "Street art", "Sports" }),
	cash("BoomboxBurst", "Boombox Burst", 110643575911646, 119279359850129, { "Music" }),
	cash("NeonSkyline", "Neon Skyline", 127563722496298, 136381257215031, { "City" }),
	cash("KittenGarden", "Kitten Garden", 127723571241481, 90642261054043, { "Animals" }),
	cash("PuppyBalloons", "Puppy Balloons", 95707151833355, 132168394235588, { "Animals" }),
	cash("PandaTreats", "Panda Treats", 90806019609624, 130637053863485, { "Animals" }),
	cash("DragonStorm", "Dragon Storm", 105265712554508, 80705930819153, { "Fantasy" }),
	cash("DirtBikeJump", "Dirt Bike Jump", 87143939623034, 138187056959753, { "Vehicles", "Sports" }),
	cash("Astronaut", "Astronaut", 93810239887501, 94734486262354, { "Space" }),

	robux("VinylFire", "Vinyl Fire", 83720137408362, 125516490778736, { "Music" }, 3745422413),
	robux("AutobahnBlur", "Autobahn Blur", 84990997498825, 105578490769500, { "Vehicles" }, 3745422553),
	robux("PunkPatch", "Punk Patch", 100862300547439, 71244754108321, { "Music", "Street art" }, 3745422559),
	robux("AmpStack", "Amp Stack", 114131130055297, 120932598515480, { "Music" }, 3745422566),
	robux("DripTag", "Drip Tag", 117893426212175, 92413662731904, { "Street art" }, 3745422571),
	robux("SplashGalaxy", "Splash Galaxy", 125955385355629, 135503398971900, { "Space" }, 3745422743),
	robux("SprayCanBurst", "Spray Can Burst", 77434961446926, 87134886093073, { "Street art" }, 3745422747),
	robux("Rooftop", "Rooftop", 73717995128110, 89984194931590, { "City" }, 3745422752),
	robux("ElectricRiff", "Electric Riff", 78909700491440, 74189506888511, { "Music" }, 3745422758),
	robux("MoshColors", "Mosh Colors", 85562367456620, 77838652292979, { "Abstract", "Music" }, 3745422763),
	robux("TrackDay", "Track Day", 128205768490407, 77584811427131, { "Vehicles", "Sports" }, 3745422895),
	robux("EuroNightMarket", "Euro Night Market", 70888073489544, 116617401035060, { "City" }, 3745422903),
	robux("ChromeWave", "Chrome Wave", 104576708725397, 93714247173699, { "Abstract" }, 3745422909),
	robux("PaintPour", "Paint Pour", 134189949109836, 118657001422854, { "Abstract" }, 3745422917),
	robux("StageLights", "Stage Lights", 100467451819229, 78367491403535, { "Music" }, 3745422923),
}

Wallpapers.LIST = LIST

-- New designs uploaded but not priced yet, one per line:
--   { id = "SummerLake", name = "Summer Lake", image = "rbxassetid://…", thumb = "rbxassetid://…",
--     themes = { "Nature" } },
-- Never shown and never usable until Julie gives them a price and they move into LIST.
Wallpapers.PENDING = {} :: { Design }

local byId: { [string]: Wallpaper } = {}
local byProduct: { [number]: Wallpaper } = {}
for _, w in LIST do
	byId[w.id] = w
	if w.productId then
		byProduct[w.productId] = w
	end
end

function Wallpapers.get(id: unknown): Wallpaper?
	if type(id) ~= "string" then
		return nil
	end
	return byId[id]
end

-- The Robux wallpaper a developer product unlocks, or nil.
function Wallpapers.forProduct(productId: unknown): Wallpaper?
	if type(productId) ~= "number" then
		return nil
	end
	return byProduct[productId]
end

-- The wallpapers of one kind, in list order.
function Wallpapers.ofKind(kind: Kind): { Wallpaper }
	local out = {}
	for _, w in LIST do
		if w.kind == kind then
			table.insert(out, w)
		end
	end
	return out
end

function Wallpapers.hasTheme(w: Wallpaper, theme: string): boolean
	return table.find(w.themes, theme) ~= nil
end

-- The wallpapers of a list that have a theme (all of them for nil), in list order.
function Wallpapers.withTheme(list: { Wallpaper }, theme: string?): { Wallpaper }
	if theme == nil then
		return list
	end
	local out = {}
	for _, w in list do
		if Wallpapers.hasTheme(w, theme) then
			table.insert(out, w)
		end
	end
	return out
end

-- The themes at least one wallpaper of a list has, in THEMES order (so no filter ever shows an
-- empty page).
function Wallpapers.themesIn(list: { Wallpaper }): { string }
	local out = {}
	for _, theme in Wallpapers.THEMES do
		for _, w in list do
			if Wallpapers.hasTheme(w, theme) then
				table.insert(out, theme)
				break
			end
		end
	end
	return out
end

-- "Free", "$300" or "R$ 5".
function Wallpapers.priceText(w: Wallpaper): string
	if w.kind == "Free" then
		return "Free"
	elseif w.kind == "Robux" then
		return `R$ {w.price}`
	end
	local s = tostring(math.floor(w.price))
	while true do
		local n
		s, n = string.gsub(s, "^(%d+)(%d%d%d)", "%1,%2")
		if n == 0 then
			break
		end
	end
	return `${s}`
end

return Wallpapers
