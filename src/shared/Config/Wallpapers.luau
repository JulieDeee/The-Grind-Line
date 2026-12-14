--!strict
-- Phone wallpapers (2026-12-13; docs/gameplay/WALLPAPER_PROMPTS.md). Cosmetic only: a wallpaper
-- changes the phone's home screen and nothing else.
--
--   * Free: everyone has them; pick one any time.
--   * Cash: bought once with in-game cash (WallpaperService, all checks on the server).
--   * Robux: bought once through Roblox (a developer product each, 5 Robux). The server grants it
--     when Roblox sends the receipt, saves it, and never charges twice: owned ones show "Use".
--
-- The pictures are 576x1024 images uploaded to Roblox (the project's wallpapers/ folder keeps the
-- full-size originals). Ids never change once shipped (they're keys in saves).
-- No requires and no Roblox APIs, so it can be unit-tested with Lune.

export type Kind = "Free" | "Cash" | "Robux"

export type Wallpaper = {
	id: string,
	name: string,
	kind: Kind,
	price: number, -- 0 for Free; dollars for Cash; Robux for Robux
	image: string, -- rbxassetid
	productId: number?, -- Robux only: the developer product
}

local Wallpapers = {}

-- The wallpaper every phone starts with (the user's pick, "for now", 2026-12-13).
Wallpapers.DEFAULT = "GreenRibbons"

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

-- What a purchase is called in the Bank app.
Wallpapers.PURCHASE_LABEL = "Wallpaper Purchase"

local function free(id: string, name: string, asset: number): Wallpaper
	return { id = id, name = name, kind = "Free", price = 0, image = `rbxassetid://{asset}` }
end

local function cash(id: string, name: string, asset: number): Wallpaper
	return {
		id = id,
		name = name,
		kind = "Cash",
		price = Wallpapers.CASH_PRICE,
		image = `rbxassetid://{asset}`,
	}
end

local function robux(id: string, name: string, asset: number, product: number): Wallpaper
	return {
		id = id,
		name = name,
		kind = "Robux",
		price = Wallpapers.ROBUX_PRICE,
		image = `rbxassetid://{asset}`,
		productId = product,
	}
end

local LIST: { Wallpaper } = {
	free("GreenRibbons", "Green Ribbons", 89809887403254),
	free("CleanGreen", "Clean Green", 99908746688197),
	free("CleanTeal", "Clean Teal", 135697977407002),
	free("MaplewoodDusk", "Maplewood Dusk", 131844460095002),
	free("CityGlow", "City Glow", 75668078497697),
	free("NeonGamingRoom", "Neon Gaming Room", 87818883606964),
	free("MegaShark", "Mega Shark", 96684514499491),
	free("BunnyCloud", "Bunny Cloud", 84526910932558),
	free("PuppyPile", "Puppy Pile", 97525351698495),
	free("SprayWall", "Spray Wall", 136056095338097),

	cash("PaintSplash", "Paint Splash", 135417079744898),
	cash("SkatePark", "Skate Park", 82522660699764),
	cash("BoomboxBurst", "Boombox Burst", 110643575911646),
	cash("NeonSkyline", "Neon Skyline", 127563722496298),
	cash("KittenGarden", "Kitten Garden", 127723571241481),
	cash("PuppyBalloons", "Puppy Balloons", 95707151833355),
	cash("PandaTreats", "Panda Treats", 90806019609624),
	cash("DragonStorm", "Dragon Storm", 105265712554508),
	cash("DirtBikeJump", "Dirt Bike Jump", 87143939623034),
	cash("Astronaut", "Astronaut", 93810239887501),

	robux("VinylFire", "Vinyl Fire", 83720137408362, 3745422413),
	robux("AutobahnBlur", "Autobahn Blur", 84990997498825, 3745422553),
	robux("PunkPatch", "Punk Patch", 100862300547439, 3745422559),
	robux("AmpStack", "Amp Stack", 114131130055297, 3745422566),
	robux("DripTag", "Drip Tag", 117893426212175, 3745422571),
	robux("SplashGalaxy", "Splash Galaxy", 125955385355629, 3745422743),
	robux("SprayCanBurst", "Spray Can Burst", 77434961446926, 3745422747),
	robux("Rooftop", "Rooftop", 73717995128110, 3745422752),
	robux("ElectricRiff", "Electric Riff", 78909700491440, 3745422758),
	robux("MoshColors", "Mosh Colors", 85562367456620, 3745422763),
	robux("TrackDay", "Track Day", 128205768490407, 3745422895),
	robux("EuroNightMarket", "Euro Night Market", 70888073489544, 3745422903),
	robux("ChromeWave", "Chrome Wave", 104576708725397, 3745422909),
	robux("PaintPour", "Paint Pour", 134189949109836, 3745422917),
	robux("StageLights", "Stage Lights", 100467451819229, 3745422923),
}

Wallpapers.LIST = LIST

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
