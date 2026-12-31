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
-- All are on sale as soon as Shopping opens: Level 2 for now (Julie, 2026-12-20: "Level 2 is fine"),
-- Level 1 once the Shopping redesign moves Shopping there. No level is set here.
--
-- Each pack has its 11 app icons, uploaded to Roblox on 2026-12-20 (the first 13 in slot 12a, the
-- 10 newer ones in slot 12q; all approved by moderation), and the Business app's, uploaded on 2026-12-31
-- (Julie: "yes upload all and match the plain one"). Standard's own Business icon isn't uploaded yet: Julie sees
-- it first, and until then the app draws its emoji. An app a pack has no icon for (one added
-- to the game later) shows its Standard icon: IconPacks.icon is the one lookup the phone uses. Pack
-- ids never change once shipped (they're keys in saves).
-- No Roblox APIs (it requires only Util/Format and Config/Levels), so it can be unit-tested with Lune.

-- (in Roblox by instance; in Lune, which has no `script`, by path)
local Format = if script
	then require(script.Parent.Parent.Util.Format)
	else (require :: any)("../Util/Format")
local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")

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
if (Levels :: any).COMPANIES == true then
	table.insert(IconPacks.APPS, "Business") -- (Level 17, off) not shown in the shop before the app is in the game
end

-- Each Robux pack's developer product, at the pack's price. They're made before publishing, in
-- whichever experience is published (Julie, 2026-12-20), and Julie approves each first. A Robux
-- pack with no product here can't be bought: the shop shows it, and Buy says it's coming soon.
-- (Buying also waits for ROBUX_ON_SALE.)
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

-- Julie's 23 packs and prices (2026-12-20: the first 13, then 10 more the same day). Rose Gold
-- Society was named Champagne Society until 2026-12-20 (Roblox's filter hid "Champagne"); its
-- pictures were uploaded under the old name.
local LIST: { Pack } = {
	-- Standard's own pictures (approved by Julie 2026-12-18, uploaded 2026-12-20): the phone's icons
	-- since the new home screen (P12.2 step 2).
	pack("Standard", "Standard", "Free", 0, {
		GrindLine = 136981978853556,
		Bank = 102217446772101,
		Maps = 90923495367236,
		Contacts = 97408585288429,
		Shopping = 94911313841092,
		Inventory = 116458525510924,
		Home = 121043484350385,
		Community = 136460172666528,
		Messages = 92368208224827,
		Garage = 133183515732881,
		Skills = 95496196884562,
	}),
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
		Business = 97786717630909,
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
		Business = 115134440189317,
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
		Business = 126533859953202,
	}),
	pack("ComicRush", "Comic Rush", "Free", 0, {
		GrindLine = 81177506663094,
		Bank = 76449204237123,
		Maps = 92558454598257,
		Contacts = 125660537160279,
		Shopping = 73271604038050,
		Inventory = 89703968267277,
		Home = 126343213048993,
		Community = 98813278219660,
		Messages = 115502607998294,
		Garage = 139075930555695,
		Skills = 88205637612846,
		Business = 80861290957838,
	}),
	pack("MatchaMood", "Matcha Mood", "Free", 0, {
		GrindLine = 134160426152044,
		Bank = 77257474290506,
		Maps = 128411625256880,
		Contacts = 92754350388895,
		Shopping = 102000737912293,
		Inventory = 117637158232937,
		Home = 76862508928620,
		Community = 79930414237312,
		Messages = 80726719242070,
		Garage = 74958525434577,
		Skills = 131382860635153,
		Business = 98099112799928,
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
		Business = 110344529102891,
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
		Business = 136387282074755,
	}),
	pack("SunsetBoulevard", "Sunset Boulevard", "Cash", 300, {
		GrindLine = 88594355018084,
		Bank = 134070367596693,
		Maps = 94524936837083,
		Contacts = 111573472653554,
		Shopping = 92170576762702,
		Inventory = 74724543174945,
		Home = 138062622701520,
		Community = 119134112058796,
		Messages = 126801676367489,
		Garage = 111588913676654,
		Skills = 82099324494109,
		Business = 137823735111500,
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
		Business = 86725141846695,
	}),
	pack("ArcticFrost", "Arctic Frost", "Cash", 400, {
		GrindLine = 123962711362136,
		Bank = 87923830722702,
		Maps = 77510688403888,
		Contacts = 72453183576910,
		Shopping = 93432737078175,
		Inventory = 121154898975396,
		Home = 108101942228734,
		Community = 87160711234783,
		Messages = 81036233236390,
		Garage = 116243714582608,
		Skills = 106642501267137,
		Business = 90646246828912,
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
		Business = 114196503280154,
	}),
	pack("HeavyDuty", "Heavy Duty", "Cash", 500, {
		GrindLine = 110502055923878,
		Bank = 86481248998694,
		Maps = 124309282410269,
		Contacts = 94428227783846,
		Shopping = 76664107594776,
		Inventory = 73142924341336,
		Home = 90490655414572,
		Community = 100042497154969,
		Messages = 97129468272044,
		Garage = 126758429475279,
		Skills = 85036819342763,
		Business = 116811096484709,
	}),
	pack("Blueprint", "Blueprint", "Cash", 500, {
		GrindLine = 102432793749045,
		Bank = 133811770622571,
		Maps = 130355719149022,
		Contacts = 139144396706463,
		Shopping = 92885435899853,
		Inventory = 93538613053050,
		Home = 99309155506043,
		Community = 100047877912813,
		Messages = 131128707933133,
		Garage = 110223566152168,
		Skills = 101530527132641,
		Business = 134116763814074,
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
		Business = 81143403243913,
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
		Business = 137616456388683,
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
		Business = 76629100051999,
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
		Business = 124986892380313,
	}),
	pack("HoloWave", "Holo Wave", "Robux", 10, {
		GrindLine = 89677229114222,
		Bank = 139033128379639,
		Maps = 108163445765707,
		Contacts = 77491008039651,
		Shopping = 130388021364901,
		Inventory = 118251001712029,
		Home = 109861257064485,
		Community = 81648165369068,
		Messages = 76453023061719,
		Garage = 133529726870237,
		Skills = 76318886429379,
		Business = 75984929079142,
	}),
	pack("MoonlightClub", "Moonlight Club", "Robux", 10, {
		GrindLine = 109523004232724,
		Bank = 86546497252949,
		Maps = 78166988076134,
		Contacts = 128250709316493,
		Shopping = 71215462559321,
		Inventory = 118175467106539,
		Home = 73710794040667,
		Community = 96665647554630,
		Messages = 90213675210913,
		Garage = 85329458987153,
		Skills = 124189254032035,
		Business = 89690338383948,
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
		Business = 124039125131837,
	}),
	pack("HeritageClub", "Heritage Club", "Robux", 15, {
		GrindLine = 117733372905508,
		Bank = 81413748366135,
		Maps = 79713868605692,
		Contacts = 110137326080751,
		Shopping = 130904971208026,
		Inventory = 105584713019565,
		Home = 87234685432374,
		Community = 139425210978066,
		Messages = 93931183724022,
		Garage = 139298035591086,
		Skills = 117846295336046,
		Business = 114386896691163,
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
		Business = 137704708600984,
	}),
	pack("EmeraldEmpire", "Emerald Empire", "Robux", 20, {
		GrindLine = 125533140354147,
		Bank = 106478905547653,
		Maps = 122828970743248,
		Contacts = 124708008988613,
		Shopping = 135846158169395,
		Inventory = 76788776226858,
		Home = 130795282715884,
		Community = 129810791479115,
		Messages = 131607745539955,
		Garage = 107749470989898,
		Skills = 93820605653883,
		Business = 87088744518077,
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
