--!strict
-- Phone icon packs (Julie, 2026-12-19 and 2026-12-20; docs/gameplay/ICON_PACKS.md). Cosmetic only:
-- a pack changes the look of the phone's app icons and nothing else. Every app, its unlock level
-- and its badges stay the same.
--
--   * Standard: the phone's own icons (P12.2, approved 2026-12-18). Always first, free, everyone's.
--   * Free: everyone has them; use one any time.
--   * Cash: bought once with in-game cash (IconPackService, all checks on the server).
--   * Robux: bought once through Roblox (a developer product each, at the pack's own price). The
--     server grants it when Roblox sends the receipt (WallpaperService's receipt handler, the
--     game's only one), saves it, and never grants a purchase id twice.
-- Bought packs are kept for good. Using one is free, and so is going back to Standard.
-- All are on sale from the start (Julie: "available when Shopping unlocks at Level 1").
--
-- Each pack has its 11 app icons, uploaded to Roblox on 2026-12-20 (slot 12a; all approved by
-- moderation). An app a pack has no icon for (one added to the game later) shows its Standard icon:
-- IconPacks.icon is the one lookup the phone uses. Pack ids never change once shipped (they're
-- keys in saves).
-- No Roblox APIs (it requires only Util/Format), so it can be unit-tested with Lune.

-- (in Roblox by instance; in Lune, which has no `script`, by path)
local Format = if script
	then require(script.Parent.Parent.Util.Format)
	else (require :: any)("../Util/Format")

export type Kind = "Free" | "Cash" | "Robux"

export type Pack = {
	id: string,
	name: string,
	kind: Kind,
	price: number, -- 0 for Free; dollars for Cash; Robux for Robux
	icons: { [string]: string }, -- app id -> rbxassetid
	productId: number?, -- Robux only: the developer product, once it's made
}

local IconPacks = {}

-- The pack every phone starts with, and the one "Use" on Standard goes back to.
IconPacks.DEFAULT = "Standard"

-- What a purchase is called in the Wallet.
IconPacks.PURCHASE_LABEL = "Icon Pack Purchase"

-- Robux packs are OFF SALE until Julie approves purchase testing (2026-12-20: "Purchases must
-- remain disabled until the required purchase testing is completed and approved."). While false,
-- Buy on a Robux pack opens no Roblox purchase window, even when its developer product exists: it
-- says the pack is coming soon. A receipt that arrives anyway is still granted by the shared
-- receipt handler, so a paid purchase is never lost. Free and game-cash packs aren't affected.
IconPacks.ROBUX_ON_SALE = false

-- The apps a pack draws, in the order the shop shows them (Config/Apps ids; Bank is the Wallet).
IconPacks.APPS = {
	"GrindLine",
	"Bank",
	"Maps",
	"Contacts",
	"Shopping",
	"Inventory",
	"Home",
	"Community",
	"Messages",
	"Garage",
	"Skills",
}

-- Each Robux pack's developer product, made in The Grind Line's experience at the pack's price
-- (Julie approves each first). A Robux pack with no product here can't be bought: the shop shows
-- it, and Buy says it's coming soon. (Buying also waits for ROBUX_ON_SALE.)
local PRODUCTS: { [string]: number } = {}

local function pack(id: string, name: string, kind: Kind, price: number, icons: { [string]: number }): Pack
	local images = {}
	for app, n in icons do
		images[app] = `rbxassetid://{n}`
	end
	return {
		id = id,
		name = name,
		kind = kind,
		price = price,
		icons = images,
		productId = if kind == "Robux" then PRODUCTS[id] else nil,
	}
end

-- Julie's 13 packs and prices (2026-12-20). Rose Gold Society was named Champagne Society until
-- 2026-12-20 (Roblox's filter hid "Champagne"); its pictures were uploaded under the old name.
local LIST: { Pack } = {
	-- Standard's own pictures come with the new home screen (P12.2 step 2); until then the phone
	-- draws its built-in icons for it.
	pack("Standard", "Standard", "Free", 0, {}),
	pack("SugarPop", "Sugar Pop", "Free", 0, {
		GrindLine = 119065269432647,
		Bank = 103051933664312,
		Maps = 140290551161155,
		Contacts = 88383447862015,
		Shopping = 127891621644048,
		Inventory = 84106142319434,
		Home = 130787969934487,
		Community = 119767195547476,
		Messages = 95503550405686,
		Garage = 84657220973621,
		Skills = 137342841081762,
	}),
	pack("RetroRemix", "Retro Remix", "Free", 0, {
		GrindLine = 112848397931086,
		Bank = 97787704749116,
		Maps = 97345987364523,
		Contacts = 94494553081979,
		Shopping = 127725057449307,
		Inventory = 135303382612232,
		Home = 133225885674046,
		Community = 94003158604097,
		Messages = 125180281198298,
		Garage = 133956126197881,
		Skills = 101783984422421,
	}),
	pack("WildTerrain", "Wild Terrain", "Free", 0, {
		GrindLine = 119160929273329,
		Bank = 71025753146657,
		Maps = 115986282329934,
		Contacts = 126164682895327,
		Shopping = 85794118844616,
		Inventory = 91692466531826,
		Home = 115174966935965,
		Community = 114068294683049,
		Messages = 107692026997649,
		Garage = 83361189744316,
		Skills = 95825540657941,
	}),
	pack("CoastalEscape", "Coastal Escape", "Cash", 300, {
		GrindLine = 92046730211573,
		Bank = 102396272877046,
		Maps = 113838907700121,
		Contacts = 77916806700339,
		Shopping = 78203765451818,
		Inventory = 122755585027184,
		Home = 118632436869681,
		Community = 97040360052001,
		Messages = 140058971197288,
		Garage = 71603328851736,
		Skills = 93607141787633,
	}),
	pack("BotanicalBliss", "Botanical Bliss", "Cash", 300, {
		GrindLine = 134111827716040,
		Bank = 134899842604240,
		Maps = 99234735468465,
		Contacts = 74652293003029,
		Shopping = 96035522362315,
		Inventory = 99767142820088,
		Home = 129720501158069,
		Community = 79047540846592,
		Messages = 99385004690282,
		Garage = 104708569185561,
		Skills = 85030377512937,
	}),
	pack("StreetEdition", "Street Edition", "Cash", 400, {
		GrindLine = 100834454446404,
		Bank = 82568034900638,
		Maps = 115489638108206,
		Contacts = 104495753841658,
		Shopping = 117312571898219,
		Inventory = 114612994931818,
		Home = 86593552369551,
		Community = 85291789445544,
		Messages = 111341405771851,
		Garage = 78346444058191,
		Skills = 117012937976547,
	}),
	pack("PixelOverdrive", "Pixel Overdrive", "Cash", 500, {
		GrindLine = 126012451964721,
		Bank = 110296874281357,
		Maps = 121478167931457,
		Contacts = 111741153092753,
		Shopping = 77606048726071,
		Inventory = 84165795579395,
		Home = 77603396502017,
		Community = 108076287141384,
		Messages = 139745857024978,
		Garage = 100916519279328,
		Skills = 91736936848267,
	}),
	pack("TurboX", "Turbo X", "Cash", 750, {
		GrindLine = 76439684721332,
		Bank = 116810335686107,
		Maps = 94358741908132,
		Contacts = 106861472583091,
		Shopping = 137693178487237,
		Inventory = 80702819960287,
		Home = 126726886416727,
		Community = 133101284021397,
		Messages = 84865587201009,
		Garage = 88928565649471,
		Skills = 130035640794015,
	}),
	pack("NeonNights", "Neon Nights", "Robux", 10, {
		GrindLine = 136950228258991,
		Bank = 96099245735046,
		Maps = 122897094151155,
		Contacts = 96748072432801,
		Shopping = 88301812230307,
		Inventory = 121712685113455,
		Home = 102647277006630,
		Community = 129980992621927,
		Messages = 90837377017147,
		Garage = 91068557417735,
		Skills = 93285973744783,
	}),
	pack("CosmicDreams", "Cosmic Dreams", "Robux", 10, {
		GrindLine = 85462660392298,
		Bank = 138405089342186,
		Maps = 139732931450422,
		Contacts = 136254002798689,
		Shopping = 115929185371941,
		Inventory = 101430315516207,
		Home = 104058541698911,
		Community = 124581894091792,
		Messages = 106335358406440,
		Garage = 128483088606280,
		Skills = 95165874276779,
	}),
	pack("MidnightCarbon", "Midnight Carbon", "Robux", 10, {
		GrindLine = 105730654865421,
		Bank = 76582562756100,
		Maps = 135986014437808,
		Contacts = 126683889969137,
		Shopping = 127824882881122,
		Inventory = 86227196595842,
		Home = 104411798465269,
		Community = 79895338953361,
		Messages = 91347818636098,
		Garage = 134888238717721,
		Skills = 100340917512082,
	}),
	pack("RoseGoldSociety", "Rose Gold Society", "Robux", 15, {
		GrindLine = 117700983106988,
		Bank = 91130805362403,
		Maps = 133123237620877,
		Contacts = 133805887608549,
		Shopping = 113501284903440,
		Inventory = 72570658773711,
		Home = 111171220567633,
		Community = 104687749066062,
		Messages = 103999305940420,
		Garage = 78207106837700,
		Skills = 104380569179012,
	}),
	pack("RoyalPrestige", "Royal Prestige", "Robux", 20, {
		GrindLine = 97550825930452,
		Bank = 96375438664147,
		Maps = 126602170260396,
		Contacts = 79802375370153,
		Shopping = 105525415158535,
		Inventory = 115962502874880,
		Home = 135117206816143,
		Community = 81193232061724,
		Messages = 75792268945171,
		Garage = 92015730586502,
		Skills = 115017705475468,
	}),
}

IconPacks.LIST = LIST

local byId: { [string]: Pack } = {}
local byProduct: { [number]: Pack } = {}
for _, p in LIST do
	assert(byId[p.id] == nil, `icon pack {p.id} listed twice`)
	byId[p.id] = p
	if p.productId then
		assert(byProduct[p.productId] == nil, `two icon packs share product {p.productId}`)
		byProduct[p.productId] = p
	end
end

function IconPacks.get(id: unknown): Pack?
	if type(id) ~= "string" then
		return nil
	end
	return byId[id]
end

-- The Robux pack a developer product unlocks, or nil.
function IconPacks.forProduct(productId: unknown): Pack?
	if type(productId) ~= "number" then
		return nil
	end
	return byProduct[productId]
end

-- The packs of one kind, in list order.
function IconPacks.ofKind(kind: Kind): { Pack }
	local out = {}
	for _, p in LIST do
		if p.kind == kind then
			table.insert(out, p)
		end
	end
	return out
end

-- The picture an app shows with a pack: the pack's own, else Standard's, else nil (the phone then
-- draws its built-in icon). An unknown pack counts as Standard.
function IconPacks.icon(packId: string?, appId: string): string?
	local p = if packId then byId[packId] else nil
	if p and p.icons[appId] then
		return p.icons[appId]
	end
	return byId[IconPacks.DEFAULT].icons[appId]
end

-- "Free", "$300" or "<Robux icon> 10".
function IconPacks.priceText(p: Pack): string
	if p.kind == "Free" then
		return "Free"
	elseif p.kind == "Robux" then
		return Format.robux(p.price)
	end
	return Format.cash(p.price)
end

return IconPacks
