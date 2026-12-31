-- The phone's Shopping and Inventory apps (Milestone 5.2; docs/gameplay/MILESTONE_5_PLAN.md).
--
-- Shopping (on charcoal since P12.2 step 3): the category blocks, a catalog for each, a product
-- screen, and a confirm sheet. Phone/Shelf decides what shows at the player's level and what's new,
-- and Phone/ShopView draws the blocks and cards. Inventory: the equipment the player owns and which
-- tool each job uses. PhoneController draws these inside its app view (ShopApps.screens) and asks
-- ShopApps.back() when its back button is pressed.
--
-- Nothing is decided here: buying and choosing tools go to the server (InventoryService, through
-- the BuyItem and SelectItem remotes), which checks everything again. This only shows the catalog
-- (Config/Items), the cash and level attributes, and the inventory the server sends.
--
-- Equipment does nothing different on the job until Phase 5.3, so benefits are shown as what the
-- item will do, not as active.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Hartwell = require(ReplicatedStorage.Shared.Config.Hartwell)
local Pieces = require(script.Parent.Pieces)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local ClassicFit = require(ReplicatedStorage.Shared.Util.ClassicFit)
local OwnClothes = require(ReplicatedStorage.Shared.Util.OwnClothes)
local ClothingPlan = require(ReplicatedStorage.Shared.Util.ClothingPlan)
local ClothingLoader = require(script.Parent.ClothingLoader)
local ActionBar = require(script.Parent.Parent.Phone.ActionBar)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local Shelf = require(script.Parent.Parent.Phone.Shelf)
local ShopView = require(script.Parent.Parent.Phone.ShopView)
local Tokens = require(script.Parent.Parent.Phone.Tokens)
local ToolChoice = require(script.Parent.Parent.Phone.ToolChoice)
local WornView = require(script.Parent.Parent.Phone.WornView)
local IconPackApp = require(script.Parent.IconPackApp)
local WallpaperApp = require(script.Parent.WallpaperApp)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.Colors
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local TILE = Color3.fromRGB(233, 237, 242) -- behind product pictures
local LINE = Color3.fromRGB(226, 232, 240)
local AMBER_BG = Color3.fromRGB(255, 237, 213)
local AMBER_INK = Color3.fromRGB(194, 65, 12)
local SHEET_Z = 30
-- (Julie, 2026-12-20) Shopping's Phone Studio category. Not one of Config/Items' categories, since
-- it sells no Items. Two tabs (2026-12-21: Julie moved the wallpapers here from their own app):
-- Wallpapers (WallpaperApp draws it) and Icon packs (IconPackApp).
local PHONE_STUDIO = "PhoneStudio"
type StudioTab = "Wallpapers" | "IconPacks"
local STUDIO_TABS: { { id: StudioTab, name: string } } = {
	{ id = "Wallpapers", name = "Wallpapers" },
	{ id = "IconPacks", name = "Icon packs" },
}
local studioTab: StudioTab = "Wallpapers"
-- Home & Furnishings' tab (Shelf.HOME_TABS); nil: the one it opens on.
local homeTab: string? = nil

local ShopApps = {}

-- Set by ShopApps.init (PhoneController's helpers and the pieces of its app view).
local ctx: { [string]: any } = {}

-- What Shopping shows: the category blocks, one category or one product, and the confirm sheet when
-- it's up.
-- doneAt: when the success screen came up (a fast double tap on Confirm must not also press Done).
type Sheet = {
	itemId: string,
	stage: "confirm" | "busy" | "done",
	balance: number,
	doneAt: number?,
	bundle: Items.ItemDef?, -- (Milestone 7A) buying a bundle (the delivery kit): its card's item
	placed: boolean?, -- a piece for the home: is it out already? (ShopView.inHome)
	without: string?, -- (Home buying) the home they live in, if it has no place for the piece
}
local shop = {
	view = "landing" :: "landing" | "catalog" | "product",
	category = "Equipment",
	itemId = nil :: string?,
	sheet = nil :: Sheet?,
}
local sheetFrame: GuiObject? = nil

-- What's new in Shopping (Phone/Shelf): the unlocks the player hasn't seen, by app, as the server
-- last counted them; the products those are; and the ones seen since, once their category has been
-- left (its cards keep their "New" while it's open).
local unseen: { shopping: number, home: number }? = nil
local fresh: { [string]: boolean } = {}
local looked: { [string]: boolean } = {}

-- The player's inventory as the server last sent it (InventoryService.snapshot).
local inv = {
	loaded = false,
	owned = {} :: { [string]: { boughtAt: number?, price: number? } },
	equipped = {} :: { [string]: string },
	jobEquipped = {} :: { [string]: { [string]: string } },
	worn = {} :: { [string]: string }, -- (Milestone 7.3) clothing worn, slot -> item id
	hideHair = true, -- (F07.3) "Your hair under hats": hidden unless the player keeps it
}
local selecting = false -- a SelectItem request is on its way

-- (Milestone 7.3) Inventory's tabs, and the Wardrobe's try-on (a piece shown for a minute, not saved).
local invTab: "Equipment" | "Wardrobe" = "Equipment"
local tryingOn: string? = nil
local dressing = false -- a WardrobeAction is on its way
-- (F07.3) What the Wardrobe is doing, shown on the button that started it ("Loading…",
-- "Putting it on…"); key: the item id, slot or action.
local changing: { key: string, text: string }? = nil
local wardrobe: (action: string, arg: string?, done: string?) -> () -- (defined with the product page)

-- Pictures for items with no prop to show (or before the prop has loaded), by slot.
local SLOT_ICON = {
	GardenHands = "🧤",
	Mower = "🌱",
	CarCare = "🧽",
	Leash = "🦮",
	Transport = "🚲",
	WindowTools = "🪟",
	Blower = "🍂",
	Vacuum = "🧹",
	Paintbrush = "🖌️",
	PressureWasher = "💦",
	Broom = "🧹",
	TrashBag = "🗑️",
}
-- Short tier names for the small Hartwell badge on pictures.
local TIER_SHORT = { "STANDARD", "PRO", "COMMERCIAL", "INDUSTRIAL", "ELITE" }

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function cash(): number
	return ctx.player:GetAttribute("Cash") or 0
end

local function setZ(root: GuiObject, z: number)
	root.ZIndex = z
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = z
		end
	end
end

local function padding(px: number, py: number?)
	local y = py or px
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, y),
		PaddingBottom = UDim.new(0, y),
	})
end

local function list(gap: number, horizontal: boolean?)
	return make("UIListLayout", {
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		VerticalAlignment = if horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	})
end

local function owns(item: Items.ItemDef): boolean
	return Items.isStandard(item) or inv.owned[item.id] ~= nil
end

local function isVehicle(item: Items.ItemDef): boolean
	return item.category == "Vehicle"
end

-- A vehicle, or something that goes on one (the rack, the basket).
local function isRide(item: Items.ItemDef): boolean
	return item.category == "Vehicle" or item.category == "VehicleAccessory"
end

-- "Hartwell · Professional", or the shop for a vehicle ("Spoke & Pedal").
local function isFurniture(item: Items.ItemDef): boolean
	return item.category == "Furniture"
end

local function isClothing(item: Items.ItemDef): boolean
	return (item :: any).wear ~= nil
end

-- Clothes and accessories stand on a lighter shelf: most are dark, and lost their outline on the dark
-- one (Fashion's request, seen in Studio 2026-12-23). So does wall art: some of its frames are black.
local function onLightShelf(item: Items.ItemDef): boolean
	return item.category == "Clothing" or item.category == "Accessory" or Shelf.isWallArt(item)
end

local function isWorn(item: Items.ItemDef): boolean
	local wear = (item :: any).wear
	return wear ~= nil and inv.worn[wear] == item.id
end

-- (Part R) Whether a piece is actually on this player's character now: the server lists what went
-- on the body (the character's ThreadsOn) and it has loaded on this screen. "Wearing" is said only
-- for these; a saved piece that isn't on says so (v86 said "Wearing" for pieces that never went on).
local WEAR_ORDER = ClothingPlan.order(Lifestyle.ITEMS)
local function showing(item: Items.ItemDef): boolean
	local character = ctx.player.Character
	if not character then
		return false
	end
	local on = ClothingPlan.decode(character:GetAttribute("ThreadsOn"), WEAR_ORDER)
	-- (2026-12-19) and the player's own clothes don't hide it (Util/OwnClothes)
	return table.find(on, item.id) ~= nil
		and ClothingLoader.state(item) ~= "failed"
		and not OwnClothes.hides(character, item)
end

-- (F07.3) A classic top or pants this player's avatar body can't show (Util/ClassicFit): never
-- tried on, sold or put on; owned ones stay owned.
-- (2026-12-19) So is a piece the player's own clothes, kept on, would hide (Util/OwnClothes: shoes
-- built into their own outfit swallowed the runners, and this said "Wearing").
local function classicHere(item: Items.ItemDef): boolean
	return isClothing(item) and ClassicFit.blocks(ctx.player.Character, item)
end
local function unfitHere(item: Items.ItemDef): boolean
	return classicHere(item) or (isClothing(item) and OwnClothes.hides(ctx.player.Character, item))
end
-- Why, in full.
local function unfitMessage(item: Items.ItemDef): string
	return if classicHere(item) then ClassicFit.MESSAGE else OwnClothes.MESSAGE
end

-- (F07.3) The words on a Wardrobe button while its change is under way, or nil.
local function busyText(key: string?): string?
	return if changing and key and changing.key == key then changing.text else nil
end

-- Any catalog entry by id, on sale or not (clothing that's still coming shows in Shopping).
local function findItem(id: string?): Items.ItemDef?
	if not id then
		return nil
	end
	return Items.get(id) or (Lifestyle.get(id) :: any)
end

local GROUP_ICON: { [string]: string } = {}
for _, g in Lifestyle.WARDROBE_GROUPS do
	GROUP_ICON[g.id] = g.icon
end

local function maker(item: Items.ItemDef): string
	if isClothing(item) then
		return item.brand -- (Milestone 7.3) "Threads", or "Maplewood" for the level 10 cap
	end
	if isFurniture(item) then
		-- (Milestone 7.2) furniture has no Hartwell tier; a painting may be in no collection
		return if (item :: any).collection then `{item.brand} collection` else item.brand
	end
	return if isRide(item) then item.brand else `{item.brand} · {Items.tier(item).name}`
end

local function jobName(jobId: string): string
	local job = Jobs[jobId]
	return if job then job.displayName else jobId
end

-- Whose job it is, for two customers' jobs of one name.
local function customerOf(jobId: string): string?
	for _, npc in NPCs :: { [string]: any } do
		if type(npc) == "table" and npc.jobs and table.find(npc.jobs, jobId) then
			return npc.displayName
		end
	end
	return nil
end

local function jobNames(item: Items.ItemDef): { string }
	return ToolChoice.jobNames(item.jobs, jobName, customerOf)
end

-- What a bike accessory goes on, in words. (Julie, 2026-12-25: the Road Bike) The basket goes on either
-- bicycle, and says so once this player's Shopping sells both; until then it names the one they can
-- buy. (Short: the page's button is one line.)
local function needsWords(item: Items.ItemDef): string
	for _, id in item.orNeeds or {} do
		local other = Items.get(id)
		if other and other.available and Shelf.reached(other, ctx.level()) then
			return "Needs either bicycle"
		end
	end
	local needed = Items.get(item.needs)
	return `Needs the {if needed then needed.name else item.needs}`
end

-- Where a product stands for this player, and the words for it.
type Status ="Owned" | "Equipped" | "ComingSoon" | "Locked" | "Funds" | "Available" | "Unfit"
local function statusOf(item: Items.ItemDef): (Status, string)
	if owns(item) then
		if isWorn(item) then
			-- (Part R) "Wearing" only once it's on the body
			return "Equipped",
				if showing(item)
					then "✓ Wearing"
					elseif unfitHere(item) then "Saved, can't show here"
					else "Saved, not showing"
		end
		return "Owned", "✓ Owned"
	end
	if not item.available or Items.isRobux(item) then
		return "ComingSoon", item.availableNote or "Coming soon"
	end
	if unfitHere(item) then
		-- (F07.3) said before anyone pays
		return "Unfit", if classicHere(item) then "Not for your avatar" else "Hidden by your own clothes"
	end
	local met, why = Items.requirementsMet(item, { level = ctx.level() })
	if not met then
		return "Locked", `🔒 {why or "Not unlocked yet"}`
	end
	-- (Milestone 7A) a bike accessory needs the bike (the rack, the basket)
	if item.needs and not Items.needsMet(item, ShopApps.ownsItem) then
		return "Locked", `🔒 {needsWords(item)}`
	end
	if cash() < item.price then
		return "Funds", `Need {Format.cash(item.price - cash())} more`
	end
	return "Available", "Available"
end

-- A page's colours. Shopping is on charcoal and Inventory on the light page, and the same pieces
-- draw both: `look` is the page being drawn.
type Pair = { Color3 } -- the background, the words
type Look = {
	dark: boolean,
	ink: Color3,
	muted: Color3,
	card: Color3,
	line: Color3,
	good: Color3, -- "✓ Level 5", what's left after buying
	warn: Color3,
	edge: Color3, -- around a second button
	main: Pair, -- buttons: the main one, a second one, one that can't be pressed
	quiet: Pair,
	off: Pair,
	status: { [Status]: Pair },
}
local LIGHT: Look = {
	dark = false,
	ink = C.Navy,
	muted = INK_MUTED,
	card = C.White,
	line = LINE,
	good = C.EmeraldDark,
	warn = AMBER_INK,
	edge = C.Navy,
	main = { C.Emerald, C.White },
	quiet = { C.White, C.Navy },
	off = { LINE, INK_MUTED },
	status = {
		Owned = { C.Navy, C.White },
		Equipped = { C.Emerald, C.White },
		ComingSoon = { LINE, INK_MUTED },
		Locked = { LINE, INK_MUTED },
		Funds = { AMBER_BG, AMBER_INK },
		Available = { C.EmeraldLight, C.EmeraldDark },
		Unfit = { LINE, INK_MUTED },
	},
}
local T = Tokens.COLORS
local function onCharcoal(c: { number }): Color3
	return rgb(Tokens.tint(c, Tokens.SURFACES.Dark))
end
local DARK: Look = {
	dark = true,
	ink = rgb(T.InkOnDark),
	muted = rgb(T.InkOnDarkMuted),
	card = rgb(T.CardDark),
	line = rgb(T.DividerDark),
	good = rgb(T.MoneyOnDark),
	warn = rgb(T.Gold),
	edge = rgb(T.PriceOwned),
	main = { rgb(T.RoyalBlue), C.White },
	quiet = { rgb(T.CardDark), rgb(T.InkOnDark) },
	off = { rgb(T.RaisedDark), rgb(T.InkOnDarkMuted) },
	status = {
		Owned = { onCharcoal(T.NewDot), rgb(T.OwnedInk) },
		Equipped = { rgb(T.RoyalBlue), C.White },
		ComingSoon = { rgb(T.RaisedDark), rgb(T.InkOnDarkMuted) },
		Locked = { rgb(T.RaisedDark), rgb(T.InkOnDarkMuted) },
		Funds = { onCharcoal(T.Gold), rgb(T.Gold) },
		Available = { onCharcoal(T.MoneyOnDark), rgb(T.MoneyOnDark) },
		Unfit = { rgb(T.RaisedDark), rgb(T.InkOnDarkMuted) },
	},
}
local look = LIGHT
local shopKit = KitModule.new(nil, { surface = "Dark", accent = T.RoyalBlue })

-- The tool a job uses in a slot: the job's own choice, else the slot's, else Standard.
local function inUse(slot: string, jobId: string): string?
	local choice = inv.jobEquipped[jobId]
	local id = choice and choice[slot]
	local item = id and Items.get(id)
	if item and item.slot == slot and owns(item) then
		return id
	end
	local standard = Items.standardFor(slot)
	return inv.equipped[slot] or (standard and standard.id)
end

-- The bought tools an item's jobs use instead of it.
local function usedInstead(item: Items.ItemDef): { Items.ItemDef }
	local out: { Items.ItemDef } = {}
	for _, jobId in item.jobs do
		local other = Items.get(inUse(item.slot, jobId))
		if other and other.id ~= item.id and other.tier > 1 and not table.find(out, other) then
			table.insert(out, other)
		end
	end
	return out
end

-- How many of an item's jobs use it.
local function jobsUsing(item: Items.ItemDef): number
	local n = 0
	for _, jobId in item.jobs do
		if inUse(item.slot, jobId) == item.id then
			n += 1
		end
	end
	return n
end

local function playCash()
	local sound = SoundService:FindFirstChild("CashSound")
	if sound and sound:IsA("Sound") then
		sound:SetAttribute("PlayedAt", os.clock())
		SoundService:PlayLocalSound(sound)
	end
end

----------------------------------------------------------------------------------------------------
-- Product pictures: the tool's Hartwell look (Config/Hartwell) in a little 3D view, the same
-- props the player is handed on the job: Standard or Pro, a Pro tool bigger where its benefit is.
-- A kit shows its tools side by side. Items with no prop get an emoji on the same tile.
----------------------------------------------------------------------------------------------------

-- Which way the camera looks at each tool (from its middle), so it reads well.
local VIEW_FROM = {
	Bicycle = Vector3.new(1, 0.3, 0.12), -- from the side, a little above
	RoadBike = Vector3.new(1, 0.3, 0.12), -- the same: its chain side, facing right
	Mower = Vector3.new(1.1, 0.9, -1),
	Blower = Vector3.new(1.3, 0.5, 0.8),
	Vacuum = Vector3.new(1.3, 0.6, 0.9),
	WasherGun = Vector3.new(1.4, 0.4, 0.3),
	WasherMachine = Vector3.new(0.6, 0.4, -1),
	Squeegee = Vector3.new(0.3, 0.3, 1),
	Washer = Vector3.new(0.3, 0.3, 1),
	PaintBrush = Vector3.new(0.4, 0.3, 1),
	Trowel = Vector3.new(0.6, 0.4, 1),
	Rake = Vector3.new(1, 0.6, 0.4),
	WateringCan = Vector3.new(0.4, 0.4, 1),
	Nozzle = Vector3.new(1, 0.4, 0.4),
	LitterPicker = Vector3.new(1, 0.35, 0.3),
	HoopBag = Vector3.new(0.5, 0.35, 1),
	SurfaceCleaner = Vector3.new(0.6, 0.4, -1), -- the round head in front, its handle rising behind it
	WasherTrolley = Vector3.new(1, 0.4, 0.4), -- its side, with the pump and both wheels
	SqueegeeWide = Vector3.new(0.3, 0.3, 1),
	WasherWide = Vector3.new(0.3, 0.3, 1),
	WashPad = Vector3.new(0.4, 0.5, 1),
	DryingTowel = Vector3.new(0.3, 0.3, 1),
	WideNozzle = Vector3.new(1, 0.4, 0.4),
	PaintSprayer = Vector3.new(1, 0.3, -0.4), -- its side, the muzzle and the paint cup to the front
}
-- A long tool in a kit, turned (`turn`: a litter picker stands up with its grip at the top), longer
-- than what's beside it (`grow`), moved by `at` and closer to the next tool by `overlap`, so the kit
-- fills its picture.
-- The camera stands `near` (0.85 for other kits) and looks `drop` below the middle.
type Standing = {
	turn: CFrame,
	grow: number,
	at: Vector3,
	overlap: number,
	near: number,
	drop: number,
}
local STANDING: { [string]: Standing } = {
	LitterPicker = {
		turn = CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-75), 0, 0),
		grow = 1.25,
		at = Vector3.new(0, 0.2, 0.6),
		overlap = 1.05,
		near = 0.72,
		drop = 0.1,
	},
	-- in front of its machine and a little lower
	SurfaceCleaner = {
		turn = CFrame.identity,
		grow = 1.15,
		at = Vector3.new(0, -0.35, 1.4),
		overlap = 1.5,
		near = 0.72,
		drop = 0,
	},
	-- hanging straight (its model leans back 70 degrees, for the hand), its folds and hem in front
	DryingTowel = {
		turn = CFrame.Angles(0, math.rad(120), 0) * CFrame.Angles(math.rad(70), 0, 0),
		grow = 1.35,
		at = Vector3.zero,
		overlap = 0.3,
		near = 0.8,
		drop = 0,
	},
}
-- (QA, 2026-12-24) A wide kit's ends are cut off in a small square: there the camera stands further
-- back. A card or a product page is wide enough as it is. By the kit's first tool: the window kits,
-- the garden kits and the car kits.
local SQUARE_NEAR =
	{ Squeegee = 1.05, SqueegeeWide = 1.05, Trowel = 1.05, Sponge = 1.05, WashPad = 1 }
local KIT_VIEW = Vector3.new(0.15, 0.45, 1).Unit -- a kit's tools in a row, seen from the front
-- A tool as tall as it's wide, on its own: with the Hartwell badge on the picture, the camera stands
-- further back (`near`) and looks above the middle (`lift`), or the badge would cover the tool's top.
local UNDER_BADGE = { PaintSprayer = { near = 1.04, lift = 0.08 } }

local function viewFrom(name: string): Vector3
	local tool = Hartwell.LOOKS[name]
	return (VIEW_FROM[if tool then tool.base else name] or Vector3.new(1, 0.6, 1)).Unit
end

local function standing(name: string): Standing?
	local tool = Hartwell.LOOKS[name]
	return tool and STANDING[tool.base]
end

-- A copy of a tool's prop as it is used: stretched and with its add-ons (Config/Hartwell).
local function toolCopy(name: string, prop: Instance): Model
	local copy = prop:Clone() :: Model
	local stretch = Hartwell.stretch(name)
	for _, p in copy:GetDescendants() do
		if p:IsA("BasePart") then
			if stretch then
				p.Size *= stretch
			end
			Hartwell.dress(p, name, 1, true) -- (no plate: text on a part doesn't show in a picture)
		end
	end
	local _, extents = copy:GetBoundingBox()
	local biggest = math.max(extents.X, extents.Y, extents.Z)
	if biggest > 0 then
		-- the same size on screen, whatever the tool
		local up = standing(name)
		copy:ScaleTo(copy:GetScale() * 2 / biggest * (if up then up.grow else 1))
	end
	return copy
end

-- The box around a model's parts, lined up with the world.
local function worldBox(model: Model): (Vector3, Vector3)
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			local half = p.Size / 2
			for _, sign in
				{
					Vector3.new(-1, -1, -1),
					Vector3.new(-1, -1, 1),
					Vector3.new(-1, 1, -1),
					Vector3.new(-1, 1, 1),
					Vector3.new(1, -1, -1),
					Vector3.new(1, -1, 1),
					Vector3.new(1, 1, -1),
					Vector3.new(1, 1, 1),
				}
			do
				local at = p.CFrame * (half * sign)
				low, high = low:Min(at), high:Max(at)
			end
		end
	end
	return low, high
end

local function hartwellBadge(parent: Instance, item: Items.ItemDef, small: boolean, room: number?)
	local tier = Items.tier(item)
	local tierName = TIER_SHORT[item.tier] or tier.name
	local tool = not isRide(item) and not isFurniture(item) and not isClothing(item) -- else: brand only
	local badge = make("Frame", {
		Name = "Hartwell",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.fromOffset(0, if small then 18 else 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = rgb(tier.colors.secondary),
		Parent = parent,
	}, { corner(if small then 9 else 11), padding(if small then 7 else 9, 0), list(4, true) })
	text({
		LayoutOrder = 1,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = string.upper(item.brand),
		-- (the tier alone where both don't fit: "HARTWELL COMMERCIAL" in Inventory on a small phone)
		Visible = not (tool and room) or ToolChoice.badgeFits(item.brand, tierName, room, 14),
		TextColor3 = C.White,
		Font = Theme.Fonts.Heavy,
		TextSize = 12,
		Parent = badge,
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = tierName,
		Visible = tool,
		TextColor3 = rgb(Tokens.legible(tier.colors.primary, tier.colors.secondary)),
		Font = Theme.Fonts.Heavy,
		TextSize = 12,
		Parent = badge,
	})
end

-- Calls fn once gui is on screen within its scrolling list (or at once if it isn't in one), so a
-- long list only loads what you scroll to.
local function whenVisible(gui: GuiObject, fn: () -> ())
	task.defer(function()
		local scroller = gui:FindFirstAncestorWhichIsA("ScrollingFrame")
		local done = false
		local conns: { RBXScriptConnection } = {}
		local function stop()
			done = true
			for _, c in conns do
				c:Disconnect()
			end
		end
		local function check()
			if done then
				return
			end
			if not gui:IsDescendantOf(game) then
				stop()
				return
			end
			local visible = true
			if scroller then
				local a, s = gui.AbsolutePosition, gui.AbsoluteSize
				local b, t = scroller.AbsolutePosition, scroller.AbsoluteSize
				visible = a.Y + s.Y > b.Y - 40
					and a.Y < b.Y + t.Y + 40
					and a.X + s.X > b.X - 40
					and a.X < b.X + t.X + 40
			end
			if visible then
				stop()
				task.spawn(fn)
			end
		end
		if scroller then
			table.insert(conns, scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(check))
		end
		table.insert(conns, gui:GetPropertyChangedSignal("AbsolutePosition"):Connect(check))
		table.insert(conns, gui.AncestryChanged:Connect(check))
		check()
	end)
end

-- Furniture is pictured from its front (generated facing -Z), a little to the right and above.
local FURNITURE_VIEW = Vector3.new(0.55, 0.42, -1).Unit

-- (Julie, 2026-12-25) Something for a wall (`hung`) is pictured from straight in front, as large as the
-- picture allows, so a painting shows whole. In even light with none from a side: its own colours, as
-- in Julie's file (205 and a side light of 70 showed them at 84%: a white mount looked grey).
local function furnitureView(tile: GuiObject, prop: Model, hung: boolean): GuiObject
	local view = make("ViewportFrame", {
		ZIndex = 0, -- under the collection badge and the band
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = if hung then Color3.new(1, 1, 1) else Color3.fromRGB(165, 168, 175),
		LightColor = if hung then Color3.new() else Color3.fromRGB(255, 252, 245),
		LightDirection = Vector3.new(-0.6, -1, -0.8),
		Parent = tile,
	})
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local copy = prop:Clone()
	copy:PivotTo(CFrame.new())
	copy.Parent = view
	if hung then
		local low, high = worldBox(copy)
		local middle, box = (low + high) / 2, high - low
		local seen = tile.AbsoluteSize
		local shape = if seen.Y > 0 then seen.X / seen.Y else 1
		local far = ShopView.hungAt({ box.X, box.Y, box.Z }, camera.FieldOfView, shape)
		camera.CFrame = CFrame.lookAt(middle - Vector3.zAxis * far, middle)
	else
		local middle, box = copy:GetBoundingBox()
		local radius = box.Magnitude / 2
		camera.CFrame = CFrame.lookAt(
			middle.Position + FURNITURE_VIEW * (radius / math.sin(math.rad(15)) * 0.92),
			middle.Position
		)
	end
	camera.Parent = view
	view.CurrentCamera = camera
	return view
end

-- Waits until the pictures of what's in `view` are on this device (yields), PICTURE_WAIT seconds at
-- the most: one that won't load is drawn as it is. Did they come?
local PICTURE_WAIT = 10
local function untilLoaded(view: Instance): boolean
	local parts = {}
	for _, d in view:GetDescendants() do
		if d:IsA("MeshPart") then
			table.insert(parts, d)
		end
	end
	local loaded = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(parts)
		end)
		loaded = true
	end)
	local from = os.clock()
	while not loaded and os.clock() - from < PICTURE_WAIT do
		task.wait(0.1)
	end
	return loaded
end
local arrived: { [string]: boolean } = {} -- the paintings whose picture has come: drawn at once

local function picture(
	parent: Instance,
	item: Items.ItemDef,
	size: UDim2,
	-- bare: the product alone (a card). worn: flat clothes on a figure (Shopping's cards and pages).
	opts: { badge: boolean?, order: number?, bare: boolean?, worn: boolean? }?
)
	local o = opts or {}
	local tier = Items.tier(item)
	local tile = make("Frame", {
		Name = "Picture",
		LayoutOrder = o.order or 0,
		Size = size,
		BackgroundColor3 = if look.dark then C.White else TILE,
		BackgroundTransparency = if o.bare then 1 else 0,
		ClipsDescendants = true,
		Parent = parent,
	}, { corner(12) })
	if look.dark and not o.bare then
		-- the same soft light as behind the cards' pictures
		local light = onLightShelf(item)
		make("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(
				rgb(if light then T.WearLight else T.ShelfLight),
				rgb(if light then T.WearDeep else T.ShelfDeep)
			),
			Parent = tile,
		})
	end
	local shared = ReplicatedStorage:FindFirstChild("PropMeshes")
	local names = item.preview or (if item.model then { item.model } else {})
	local found: { { name: string, prop: Instance } } = {}
	for _, name in names do
		local prop = shared and shared:FindFirstChild(name)
		if prop then
			table.insert(found, { name = name, prop = prop })
		end
	end
	if #found > 0 then
		local view = make("ViewportFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Ambient = Color3.fromRGB(165, 168, 175),
			LightColor = Color3.fromRGB(255, 252, 245),
			LightDirection = Vector3.new(-0.6, -1, -0.8),
			Parent = tile,
		})
		local camera = Instance.new("Camera")
		camera.FieldOfView = 30
		if #found == 1 then
			local copy = toolCopy(found[1].name, found[1].prop)
			copy:PivotTo(CFrame.new())
			copy.Parent = view
			local middle, box = copy:GetBoundingBox()
			local from = viewFrom(found[1].name)
			local radius = box.Magnitude / 2
			local lone = Hartwell.LOOKS[found[1].name]
			local under = if lone and o.badge ~= false then UNDER_BADGE[lone.base] else nil
			local target = middle.Position + Vector3.yAxis * (if under then under.lift * box.Y else 0)
			camera.CFrame = CFrame.lookAt(
				target + from * (radius / math.sin(math.rad(15)) * (if under then under.near else 0.92)),
				target
			)
		else
			-- A kit: its tools in a row, each turned so its good side faces the camera.
			local x = 0
			local near, drop = 0.85, 0
			local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, entry in found do
				local copy = toolCopy(entry.name, entry.prop)
				local from = viewFrom(entry.name)
				local turn = math.atan2(KIT_VIEW.X, KIT_VIEW.Z) - math.atan2(from.X, from.Z)
				local up = standing(entry.name)
				local pose = CFrame.Angles(0, turn, 0) * (if up then up.turn else CFrame.identity)
				copy:PivotTo(pose)
				local a, b = worldBox(copy)
				local at = Vector3.new(x - a.X + 0.15, -(a.Y + b.Y) / 2, -(a.Z + b.Z) / 2)
				copy:PivotTo(CFrame.new(if up then at + up.at else at) * pose)
				x += (b.X - a.X) + 0.3
				if up then
					x -= up.overlap
					near, drop = up.near, up.drop
				end
				copy.Parent = view
				local a2, b2 = worldBox(copy)
				low, high = low:Min(a2), high:Max(b2)
			end
			local lead = Hartwell.LOOKS[found[1].name]
			if lead and size.X.Scale == 0 then
				near = SQUARE_NEAR[lead.base] or near
			end
			local middle = (low + high) / 2 - Vector3.new(0, drop, 0)
			local radius = (high - low).Magnitude / 2
			camera.CFrame =
				CFrame.lookAt(middle + KIT_VIEW * (radius / math.sin(math.rad(15)) * near), middle)
		end
		camera.Parent = view
		view.CurrentCamera = camera
	elseif (item :: any).art then
		-- (Milestone 7.3) a 2D top or pants: the front of its art
		local pants = (item :: any).look == "Pants2D"
		local flat = make("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			BackgroundTransparency = 1,
			Image = (item :: any).art,
			ImageRectOffset = if pants then Vector2.new(217, 355) else Vector2.new(231, 74),
			ImageRectSize = if pants then Vector2.new(155, 128) else Vector2.new(128, 128),
			ScaleType = Enum.ScaleType.Fit,
			Parent = tile,
		})
		if o.worn then
			WornView.attach(tile, item, flat, ClassicFit.blocked)
		end
	else
		local furniture = item.category == "Furniture"
		local clothing = isClothing(item)
		local hung = Shelf.isWallArt(item)
		local icon = text({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromScale(1, 0.6),
			Text = if hung
				then "🖼️"
				elseif furniture then "🛋️"
				elseif clothing then GROUP_ICON[(item :: any).group] or "👕"
				else SLOT_ICON[item.slot] or "🧰",
			TextScaled = true,
			Parent = tile,
		})
		-- (Milestone 7.2) furniture (and 7.3 clothing) comes from the server only once its picture
		-- is on screen
		local model = item.model
		if (furniture or clothing) and model then
			whenVisible(tile, function()
				local prop = Pieces.get(model)
				if prop and tile:IsDescendantOf(game) then
					local view = furnitureView(tile, prop, hung)
					if hung and not arrived[model] then
						-- a painting is all picture: its first time here it was a grey square for some
						-- seconds (Gameplay, 2026-12-26), so the icon stays until the picture has come
						view.Visible = false
						arrived[model] = untilLoaded(view)
						view.Visible = true
					end
					icon.Visible = false
				end
			end)
		end
	end
	if o.bare then
		return tile
	end
	-- The tier's band along the bottom: its color over black. (In Shopping it stops where the round
	-- corners start, so its ends don't stick out past them.)
	local ends = if look.dark then 12 else 0
	make("Frame", {
		Name = "Band",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, ends, 1, 0),
		Size = UDim2.new(1, -ends * 2, 0, 5),
		BackgroundColor3 = rgb(tier.colors.primary),
		BorderSizePixel = 0,
		Parent = tile,
	}, if look.dark then { corner(3) } else nil)
	if o.badge ~= false and not Shelf.isWallArt(item) then -- (it would cover a painting's corner)
		hartwellBadge(tile, item, size.Y.Offset < 120)
	end
	return tile
end

-- The same for the light apps (the Garage), whatever page was drawn last.
local function lightPicture(...)
	local page = look
	look = LIGHT
	local tile = picture(...)
	look = page
	return tile
end

-- A full-width button. Disabled buttons are gray and can't be pressed.
local function bigButton(
	parent: Instance,
	order: number,
	label: string,
	style: "primary" | "outline" | "disabled",
	onTap: (() -> ())?
)
	local colors = { primary = look.main, outline = look.quiet, disabled = look.off }
	local b = make("TextButton", {
		Name = "Button",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = colors[style][1],
		AutoButtonColor = style ~= "disabled",
		Text = label,
		TextColor3 = colors[style][2],
		Font = Theme.Fonts.Heavy,
		TextSize = 15,
		Active = style ~= "disabled",
		Parent = parent,
	}, { corner(14) })
	if style == "outline" then
		make(
			"UIStroke",
			{ Color = look.edge, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b }
		)
	end
	if onTap and style ~= "disabled" then
		b.Activated:Connect(onTap)
	end
	return b
end

local function pill(parent: Instance, order: number, label: string, status: Status, height: number)
	local colors = look.status[status]
	return make("Frame", {
		Name = "Status",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = colors[1],
		Parent = parent,
	}, {
		corner(height // 2),
		text({
			Size = UDim2.new(1, -10, 1, 0),
			Position = UDim2.fromOffset(5, 0),
			Text = label,
			TextColor3 = colors[2],
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
	})
end

-- On charcoal a card has a thin edge, since it's close to the page's colour.
local function edge(root: Instance)
	if look.dark then
		make("UIStroke", { Name = "Edge", Color = look.line, Thickness = 1, Parent = root })
	end
end

-- (QA, 2026-12-27) On a short phone a page's main button has a bar at the foot of the screen
-- (Phone/ActionBar), so Buy is in view without scrolling. closeBar: takes down the one that's up.
local closeBar: (() -> ())? = nil
local function dropBar()
	if closeBar then
		closeBar()
		closeBar = nil
	end
end

-- Where this page's main button goes and what shows above it. Nil: the page has room for it.
local function openBar(body: Instance): { place: Instance, height: number }?
	local height = ActionBar.pageHeight(body)
	if not ActionBar.needed(height) then
		return nil
	end
	local place
	place, closeBar = ActionBar.open(shopKit, body)
	return { place = place, height = height }
end

-- A card that stacks what's put in it.
local function stack(parent: Instance, order: number, gap: number?)
	local card = make("Frame", {
		Name = "Card",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = look.card,
		Parent = parent,
	}, { corner(14), padding(12, 12), list(gap or 6) })
	edge(card)
	return card
end

local function line(parent: Instance, order: number, label: string, props: { [string]: any }?)
	local base = {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = label,
		TextColor3 = look.ink,
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	}
	for k, v in props or {} do
		base[k] = v
	end
	return text(base)
end

-- A switch: Standard | Pro, or Standard | Pro | Commercial once both are owned. Each choice is a 44 px
-- target. `width`: the room it has, in px.
local function segmented(
	parent: Instance,
	order: number,
	choices: { ToolChoice.Choice },
	chosen: string?,
	onPick: (id: string) -> (),
	width: number
)
	local rows = ToolChoice.rows(choices, width - 6)
	local holder = make("Frame", {
		Name = "Switch",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, #rows * 47 + 3),
		BackgroundColor3 = C.OffWhite,
		Parent = parent,
	}, { corner(12), padding(3, 3), list(3) })
	for r, row in rows do
		local strip = make("Frame", {
			Name = "Row",
			LayoutOrder = r,
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			Parent = holder,
		}, { list(3, true) })
		for _, cell in row do
			local choice = choices[cell.index]
			local on = choice.id == chosen
			local b = make("TextButton", {
				Name = choice.id,
				LayoutOrder = cell.index,
				Size = UDim2.new(cell.share, -2, 1, 0),
				BackgroundColor3 = if on then C.Navy else C.OffWhite,
				BackgroundTransparency = if on then 0 else 1,
				AutoButtonColor = not on,
				Text = choice.label,
				TextColor3 = if on then C.White else C.Navy,
				Font = Theme.Fonts.Bold,
				TextSize = 13,
				Parent = strip,
			}, { corner(10) })
			if not on then
				b.Activated:Connect(function()
					onPick(choice.id)
				end)
			end
		end
	end
	return holder
end

----------------------------------------------------------------------------------------------------
-- Buying
----------------------------------------------------------------------------------------------------

local function closeSheet()
	shop.sheet = nil
	if sheetFrame then
		sheetFrame:Destroy()
		sheetFrame = nil
	end
end

local drawSheet: () -> ()
local bundleNote: (bundleId: string) -> string

-- (Home buying) What the Home app's pages say about the home the player lives in, once homes are for sale:
-- its name if it has no place for a piece (the studio has one for every piece), and a preview there.
export type AtHome = { without: (item: Items.ItemDef) -> string?, preview: (itemId: string) -> () }
local atHome: AtHome? = nil
function ShopApps.setHome(home: AtHome)
	atHome = home
end
local function homeWithout(item: Items.ItemDef): string?
	return if atHome and isFurniture(item) then atHome.without(item) else nil
end

-- To the Home app to put a piece in its place: a decoration's are on its Decorations tab (HomeApp
-- asks as it opens).
local arranging = false
local function openHome(item: Items.ItemDef)
	arranging = (item :: any).decor ~= nil
	ctx.openApp("Home")
	arranging = false
end
function ShopApps.isArranging(): boolean
	return arranging
end

local function buy()
	local sheet = shop.sheet
	if not sheet or sheet.stage ~= "confirm" then
		return -- already on its way (a second tap) or finished
	end
	sheet.stage = "busy"
	drawSheet()
	task.spawn(function()
		local ok, result = pcall(function()
			if sheet.bundle then
				return Net.func("BuyBundle"):InvokeServer(sheet.itemId)
			end
			return Net.func("BuyItem"):InvokeServer(sheet.itemId)
		end)
		if shop.sheet ~= sheet then
			return -- the phone went home meanwhile
		end
		local item = sheet.bundle or Items.get(sheet.itemId)
		if ok and type(result) == "table" and result.ok == true and item then
			sheet.stage = "done"
			sheet.doneAt = os.clock()
			sheet.placed = result.placed
			local bundle = sheet.bundle and Items.bundle(sheet.itemId)
			for _, id in if bundle then bundle.items else { item.id } do
				local part = Items.get(id)
				if part then
					inv.owned[id] = inv.owned[id] or { boughtAt = os.time(), price = part.price }
				end
			end
			playCash()
			-- The success screen is the notice; a toast on top would cover it.
			ctx.renderApp()
		else
			closeSheet()
			local message = if ok
					and type(result) == "table"
					and type(result.message) == "string"
				then result.message
				else "Couldn't buy that. Try again."
			ctx.showToast(message)
			ctx.renderApp()
		end
	end)
end

local function sheetRow(parent: Instance, order: number, label: string, value: string, strong: boolean?)
	local row = make("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	text({
		Size = UDim2.fromScale(0.6, 1),
		Text = label,
		TextColor3 = if strong then look.ink else look.muted,
		Font = if strong then Theme.Fonts.Bold else Theme.Fonts.Medium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	text({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.4, 1),
		Text = value,
		TextColor3 = if strong then look.good else look.ink,
		Font = if strong then Theme.Fonts.Heavy else Theme.Fonts.Bold,
		TextSize = if strong then 16 else 14,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
end

-- The same on the bigger sideways phone, where the three stand side by side.
local function sheetCell(parent: Instance, order: number, label: string, value: string, strong: boolean?)
	local cell = make("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1 / 3, -6, 1, 0),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	text({
		Size = UDim2.new(1, 0, 0, 16),
		Text = label,
		TextColor3 = if strong then look.ink else look.muted,
		Font = if strong then Theme.Fonts.Bold else Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = cell,
	})
	text({
		Position = UDim2.fromOffset(0, 17),
		Size = UDim2.new(1, 0, 0, 22),
		Text = value,
		TextColor3 = if strong then look.good else look.ink,
		Font = if strong then Theme.Fonts.Heavy else Theme.Fonts.Bold,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = cell,
	})
end

-- The better tool of its kind that every job of `item` keeps using, if there is one (the server
-- decides; its list may come a moment after the purchase's answer).
local function betterInUse(item: Items.ItemDef): string?
	local others = usedInstead(item)
	return if jobsUsing(item) == 0 and others[1] and others[1].tier > item.tier then others[1].name else nil
end

drawSheet = function()
	if sheetFrame then
		sheetFrame:Destroy()
		sheetFrame = nil
	end
	local sheet = shop.sheet
	local item = sheet and (sheet.bundle or Items.get(sheet.itemId))
	if not sheet or not item then
		shop.sheet = nil
		return
	end
	look = DARK -- (Shopping's page)
	local busy = sheet.stage == "busy"
	local overlay = make("TextButton", {
		Name = "PurchaseSheet",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = rgb(T.Shade),
		BackgroundTransparency = 0.45,
		AutoButtonColor = false,
		Text = "",
		Parent = ctx.appView,
	})
	overlay.Activated:Connect(function()
		if shop.sheet and shop.sheet.stage == "confirm" then
			closeSheet() -- tapping outside cancels; nothing was bought
		end
	end)
	-- (2026-12-23, seen on the iPhone 7) the bigger sideways phone has its buttons on the left and is
	-- too short for the tall sheet: there it stands beside them, and is laid out flatter
	local rail = ctx.appView:FindFirstChild("Rail")
	local side = if rail and rail:IsA("GuiObject") and rail.Visible then rail.Size.X.Offset else 0
	local flat = side > 0
	local panel = make("TextButton", { -- a button so taps on it don't fall through to the overlay
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, side / 2, 1, if flat then -8 else -30),
		Size = UDim2.new(1, -20 - side, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = look.card,
		AutoButtonColor = false,
		Text = "",
		Parent = overlay,
	}, { corner(18), padding(16, if flat then 12 else 16), list(8) })
	edge(panel)

	if sheet.stage == "done" then
		local size = if flat then 40 else 52
		local top = make("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, size),
			BackgroundTransparency = 1,
			Parent = panel,
		})
		local mark = make("Frame", {
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = look.status.Available[1],
			Parent = top,
		}, { corner(size / 2) })
		text({
			Size = UDim2.fromScale(1, 1),
			Text = "✓",
			TextColor3 = look.good,
			Font = Theme.Fonts.Heavy,
			TextSize = if flat then 22 else 28,
			Parent = mark,
		})
		if flat then
			text({
				Position = UDim2.fromOffset(size + 12, 0),
				Size = UDim2.new(1, -size - 12, 1, 0),
				Text = "Purchase complete",
				TextColor3 = look.ink,
				Font = Theme.Fonts.Heavy,
				TextSize = 19,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = top,
			})
		else
			line(panel, 2, "Purchase complete", { Font = Theme.Fonts.Heavy, TextSize = 19 })
		end
		local names = jobNames(item)
		line(
			panel,
			3,
			if isVehicle(item)
				then `The {item.name} is yours for good. Ride it from the Garage app.`
				elseif
					item.category == "VehicleAccessory"
				then `The {item.name} is on your bike. Change what's fitted in the Garage app.`
				elseif
					isFurniture(item)
				then `{Items.fullName(item)} is yours for good. {ShopView.inHome(item, sheet.placed, sheet.without)}`
				elseif #names > 0 then ToolChoice.bought(Items.fullName(item), names, betterInUse(item))
				else `{Items.fullName(item)} is yours.`,
			{ TextColor3 = look.muted }
		)
		line(panel, 4, "Your Wallet shows the payment.", { TextColor3 = look.muted, TextSize = 12 })
		local buttons = make("Frame", {
			LayoutOrder = 5,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundTransparency = 1,
			Parent = panel,
		}, { list(8, true) })
		local nextApp = if isVehicle(item) or item.category == "VehicleAccessory"
			then "Garage"
			elseif isFurniture(item) then "Home"
			else "Inventory"
		local toInventory = bigButton(
			buttons,
			1,
			if isClothing(item) then "Wear it now" else `Open {nextApp}`,
			if isClothing(item) then "primary" else "outline",
			function()
				if os.clock() - (sheet.doneAt or 0) < 0.6 then
					return
				end
				closeSheet()
				if isClothing(item) then
					-- (F07.3) put on through the Wardrobe's safe path: loaded first, then worn
					wardrobe("Wear", item.id, `Wearing the {item.name}`)
					return
				end
				if isFurniture(item) then
					openHome(item)
					return
				end
				invTab = "Equipment"
				ctx.openApp(nextApp)
			end
		)
		toInventory.Size = UDim2.new(0.5, -4, 1, 0)
		toInventory.TextSize = 14
		local done = bigButton(buttons, 2, "Done", if isClothing(item) then "outline" else "primary", function()
			if os.clock() - (sheet.doneAt or 0) < 0.6 then
				return
			end
			closeSheet()
			ctx.renderApp()
		end)
		done.Size = UDim2.new(0.5, -4, 1, 0)
	else
		if not flat then
			line(panel, 1, "Confirm purchase", { Font = Theme.Fonts.Heavy, TextSize = 19 })
		end
		local head = make("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 60),
			BackgroundTransparency = 1,
			Parent = panel,
		})
		picture(head, item, UDim2.fromOffset(60, 60), { badge = false })
		if flat then
			text({
				Position = UDim2.fromOffset(72, 0),
				Size = UDim2.new(1, -72, 0, 16),
				Text = "Confirm purchase",
				TextColor3 = look.muted,
				Font = Theme.Fonts.Bold,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = head,
			})
		end
		text({
			Position = UDim2.fromOffset(72, if flat then 16 else 0),
			Size = UDim2.new(1, -72, 0, if flat then 24 else 38),
			Text = item.name,
			TextColor3 = look.ink,
			TextSize = 16,
			TextWrapped = true, -- (7B) two lines rather than being cut off
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			Parent = head,
		})
		text({
			Position = UDim2.fromOffset(72, 40),
			Size = UDim2.new(1, -72, 0, 18),
			-- (the flat sheet has no room for another line: there it's said in this one's place)
			Text = if flat and sheet.without then ShopView.noPlace(sheet.without, true) else maker(item),
			TextColor3 = look.muted,
			Font = Theme.Fonts.Medium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = head,
		})
		if not flat then
			make("Frame", {
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = look.line,
				BorderSizePixel = 0,
				Parent = panel,
			})
		end
		if sheet.bundle then
			line(panel, 4, bundleNote(sheet.itemId), { TextColor3 = look.muted, TextSize = 12 })
		elseif sheet.without and not flat then
			line(panel, 4, ShopView.noPlace(sheet.without), { TextColor3 = look.muted, TextSize = 12 })
		end
		local figures: Instance = panel
		if flat then
			figures = make("Frame", {
				LayoutOrder = 5,
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundTransparency = 1,
				Parent = panel,
			}, { list(8, true) })
		end
		local figure = if flat then sheetCell else sheetRow
		figure(figures, 4, "Price", Items.priceText(item))
		figure(figures, 5, "Your balance", Format.cash(sheet.balance))
		figure(figures, 6, "After purchase", Format.cash(sheet.balance - item.price), true)
		local buttons = make("Frame", {
			LayoutOrder = 7,
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundTransparency = 1,
			Parent = panel,
		}, { list(8, true) })
		local cancel = bigButton(buttons, 1, "Cancel", if busy then "disabled" else "outline", function()
			closeSheet()
		end)
		cancel.Size = UDim2.new(0.5, -4, 1, 0)
		local confirm = bigButton(
			buttons,
			2,
			if busy then "Buying…" else "Confirm",
			if busy then "disabled" else "primary",
			buy
		)
		confirm.Size = UDim2.new(0.5, -4, 1, 0)
	end
	setZ(overlay, SHEET_Z)
	sheetFrame = overlay
end

local function askToBuy(item: Items.ItemDef)
	if shop.sheet then
		return
	end
	shop.sheet = { itemId = item.id, stage = "confirm", balance = cash(), without = homeWithout(item) }
	drawSheet()
end

----------------------------------------------------------------------------------------------------
-- Shopping: the catalog
----------------------------------------------------------------------------------------------------

local function openProduct(item: Items.ItemDef)
	shop.view = "product"
	shop.itemId = item.id
	ctx.renderApp()
	ctx.scrollTop()
end

-- New: unlocked since the player last looked, and not theirs yet.
local function isNew(item: Items.ItemDef): boolean
	return fresh[item.id] == true and not owns(item)
end

-- One product's card. Why it can't be bought yet goes over the foot of its picture; the product
-- screen says it in full.
local function cardOf(item: Items.ItemDef): ShopView.CardModel
	local status, label = statusOf(item)
	return {
		id = item.id,
		name = item.name,
		price = Items.priceText(item),
		owned = if status == "Owned"
			then "Owned"
			elseif status == "Equipped" then (if showing(item) then "Wearing" else "Saved")
			else nil,
		new = isNew(item),
		remark = if status == "ComingSoon"
			then "Coming soon"
			elseif status == "Locked" or status == "Unfit" then (string.gsub(label, "^🔒 ", ""))
			else nil,
		light = onLightShelf(item),
	}
end

-- (Milestone 7A) A bundle shown as one product: the parts you don't own yet, at their total
-- (the server's BuyBundle checks it all again). Nil if a part isn't in the catalog.
local function bundleItem(bundleId: string): Items.ItemDef?
	local bundle = Items.bundle(bundleId)
	if not bundle then
		return nil
	end
	local price, last, previews = 0, nil, {}
	for _, id in bundle.items do
		local part = Items.get(id)
		if not part then
			return nil
		end
		if not owns(part) then
			price += part.price
		end
		if part.model then
			table.insert(previews, part.model)
		end
		last = part
	end
	local item = table.clone(last :: Items.ItemDef)
	item.id = bundle.id
	item.name = bundle.name
	item.brand = bundle.brand
	item.description = bundle.description
	item.price = price
	item.preview = previews
	item.model = nil
	-- the kit needs what its first part needs (the bike), not the part before it
	local first = Items.get(bundle.items[1])
	item.needs = first and first.needs
	item.orNeeds = first and first.orNeeds
	return item
end

local function bundleOwned(bundleId: string): boolean
	local bundle = Items.bundle(bundleId)
	if not bundle then
		return false
	end
	for _, id in bundle.items do
		local part = Items.get(id)
		if not (part and owns(part)) then
			return false
		end
	end
	return true
end

-- "Includes the Front Cargo Basket and the Rear Rack and Panniers", or what's left to buy.
bundleNote = function(bundleId: string): string
	local bundle = Items.bundle(bundleId)
	local missing, have = {}, {}
	for _, id in if bundle then bundle.items else {} do
		local part = Items.get(id)
		if part then
			table.insert(if owns(part) then have else missing, `the {part.name}`)
		end
	end
	local note = `Includes {table.concat(missing, " and ")}`
	if #have > 0 then
		note ..= ` (you have {table.concat(have, " and ")})`
	end
	return note
end

local function askToBuyBundle(bundleId: string)
	local item = bundleItem(bundleId)
	if shop.sheet or not item then
		return
	end
	shop.sheet = { itemId = bundleId, stage = "confirm", balance = cash(), bundle = item }
	drawSheet()
end

-- The kit's card, and what a tap on it does: its Buy sheet, the Garage once it's owned, or what it
-- still needs. Nil until its level is reached.
local function kitCard(bundleId: string): (ShopView.CardModel?, () -> ())
	local item = bundleItem(bundleId)
	if not item or not Shelf.reached(item, ctx.level()) then
		return nil, function() end
	end
	local card = cardOf(item)
	local owned = bundleOwned(bundleId)
	local status, label = statusOf(item)
	card.owned = if owned then "Owned" else nil
	card.price = if owned then "Kit" else card.price
	card.remark = if owned then nil else card.remark
	return card,
		function()
			if owned then
				ctx.openApp("Garage")
			elseif status == "Available" then
				askToBuyBundle(bundleId)
			else
				ctx.showToast(bundleNote(bundleId) .. ". " .. label)
			end
		end
end

-- What a category shows at the player's level, in the catalog's order. (Milestone 7.3) Threads pieces
-- not made yet come after the ones on sale, as Coming soon.
local function productsIn(category: string): { Items.ItemDef }
	local items = Items.shopList(category :: any, ctx.level())
	if category == "Clothing" or category == "Accessory" then
		for _, piece in Lifestyle.ITEMS do
			if
				piece.category == category
				and not piece.listed
				and not piece.grant
				and Shelf.reached(piece, ctx.level())
			then
				table.insert(items, piece :: any)
			end
		end
	elseif category == Shelf.FURNITURE then
		-- (2026-12-25) City Skyline moved up to Level 11: whoever bought it before still sees it here
		for _, item in Items.shopList(category) do
			if owns(item) and not Shelf.reached(item, ctx.level()) then
				table.insert(items, item)
			end
		end
	end
	return items
end

-- What the category on view lists, and Home & Furnishings' tabs: the ones it has, and the one open.
local function openShelf(): ({ Items.ItemDef }, { Shelf.HomeTab }, string?)
	local items = productsIn(shop.category)
	if shop.category ~= Shelf.FURNITURE then
		return items, {}, nil
	end
	local tabs = Shelf.homeTabs(items, fresh)
	for _, tab in tabs do
		if tab.id == homeTab then
			return tab.items, tabs, homeTab
		end
	end
	homeTab = Shelf.firstTab(tabs)
	for _, tab in tabs do
		if tab.id == homeTab then
			return tab.items, tabs, homeTab
		end
	end
	return items, tabs, nil
end

-- Works out what's new, once the server has said how much is (ShopApps.setUnseen).
local function findNew()
	local count = unseen
	if not count then
		return
	end
	unseen = nil
	local all = {}
	for _, category in Items.SHOP_CATEGORIES do
		for _, item in Items.shopList(category.id, ctx.level()) do
			table.insert(all, item)
		end
	end
	for id in Shelf.unseen(all, ctx.level(), count.shopping, count.home) do
		if not looked[id] then
			fresh[id] = true
		end
	end
end

-- The category on view (its open tab) has been looked through: nothing in it is new any more.
local function leaveCategory()
	if shop.view == "landing" or shop.category == PHONE_STUDIO then
		return
	end
	for _, item in (openShelf()) do
		fresh[item.id] = nil
		looked[item.id] = true
	end
end

local function categoryName(id: string): string
	for _, category in Items.SHOP_CATEGORIES do
		if category.id == id then
			return category.name
		end
	end
	return "Phone Studio"
end

-- Phone Studio's tabs open at the player's level: the Wallpapers tab at the Wallpapers id's level
-- (Config/Apps' HOSTED: Shopping's level today), so it never shows before then even if Shopping
-- someday opens earlier. Icon packs aren't an app: always open. The tab on view is an open one.
local function openTabs(): { { id: StudioTab, name: string } }
	local out = {}
	for _, tab in STUDIO_TABS do
		local app = Apps.get(tab.id)
		if not app or Apps.isUnlocked(app, ctx.level()) then
			table.insert(out, tab)
		end
	end
	local onView = false
	for _, tab in out do
		onView = onView or tab.id == studioTab
	end
	if not onView and out[1] then
		studioTab = out[1].id
	end
	return out
end

-- Two tabs side by side, full width (no bar for one). A dot: something new in a tab not open.
local function tabBar(
	body: Instance,
	order: number,
	name: string,
	tabs: { { id: string, name: string, new: boolean? } },
	open: string?,
	onTap: (id: string) -> ()
)
	local bar = make("Frame", {
		Name = name,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = look.card,
		Visible = #tabs > 1,
		Parent = body,
	}, { corner(14), padding(2), list(4, true) })
	edge(bar)
	for i, tab in tabs do
		local on = open == tab.id
		local b = make("TextButton", {
			Name = tab.id,
			LayoutOrder = i,
			Size = UDim2.new(1 / #tabs, -2, 1, 0),
			BackgroundColor3 = if on then look.off[1] else look.card,
			AutoButtonColor = not on,
			Text = tab.name,
			TextColor3 = if on then look.ink else look.muted,
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			Parent = bar,
		}, { corner(12) })
		if tab.new and not on then
			make("Frame", {
				Name = "New",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(9, 9),
				BackgroundColor3 = rgb(T.NewDot),
				Parent = b,
			}, { corner(5) })
		end
		b.Activated:Connect(function()
			if not on then
				onTap(tab.id)
				ctx.renderApp()
				ctx.scrollTop()
			end
		end)
	end
end

-- (Julie, 2026-12-20 and 2026-12-21) Phone Studio: its open tabs, then the tab's screen.
local function phoneStudio(body: Instance, order: number)
	local tabs = openTabs()
	tabBar(body, order, "StudioTabs", tabs, studioTab, function(id: string)
		studioTab = id :: StudioTab
		WallpaperApp.reset()
		IconPackApp.reset()
	end)
	if studioTab == "Wallpapers" then
		WallpaperApp.render(body, order + 1)
	else
		IconPackApp.render(body, order + 1)
	end
end

-- Phone Studio's open tab shows one wallpaper large, or one pack's page?
local function studioOnPage(): boolean
	openTabs() -- (the tab on view is an open one)
	return if studioTab == "Wallpapers" then WallpaperApp.isOnPage() else IconPackApp.isOnPage()
end

local function openCategory(id: string)
	shop.view = "catalog"
	shop.category = id
	shop.itemId = nil
	homeTab = nil
	if id == PHONE_STUDIO then
		WallpaperApp.reset()
		IconPackApp.reset()
	end
	ctx.renderApp()
	ctx.scrollTop()
end

-- The category blocks, with a banner for what the latest level opened. Phone Studio is always last.
local function landing(body: Instance)
	ctx.setBack("Home")
	local new, onSale = {}, {}
	local freshNow: { [string]: boolean } = {}
	for _, category in Items.SHOP_CATEGORIES do
		for _, item in Items.shopList(category.id) do
			table.insert(onSale, item)
			if isNew(item) then
				freshNow[item.id] = true
				-- (the banner lists only what can be bought now)
				local status = statusOf(item)
				if status == "Available" or status == "Funds" then
					table.insert(new, item)
				end
			end
		end
	end
	local blocks: { ShopView.BlockModel } = {}
	for _, b in Shelf.blocks(Items.SHOP_CATEGORIES :: any, productsIn, freshNow) do
		table.insert(blocks, { id = b.id, name = b.name, count = b.count, new = b.new })
	end
	local tabs = {}
	for i, tab in openTabs() do
		table.insert(tabs, if i == 1 then tab.name else string.lower(tab.name))
	end
	local only = #blocks == 0
	table.insert(blocks, {
		id = PHONE_STUDIO,
		name = "Phone Studio",
		new = false,
		note = if only then table.concat(tabs, " and ") else nil,
	})
	local first = if only then Shelf.firstLevel(onSale, ctx.level()) else nil
	local banner = Shelf.banner(new)
	ShopView.landing(shopKit, body, 1, {
		banner = if banner
			then { caption = `NEW AT LEVEL {banner.level}`, title = banner.title, text = banner.text }
			else nil,
		blocks = blocks,
		note = if first
			then `More categories appear here as you level up. The next opens at Level {first}.`
			else nil,
		width = ctx.width(),
	}, {
		open = openCategory,
		banner = function()
			if banner then
				openCategory(banner.category)
			end
		end,
		bannerPicture = function(plate: Instance)
			if banner then
				picture(plate, banner.item, UDim2.fromScale(1, 1), { bare = true, worn = true })
			end
		end,
	})
end

local function catalog(body: Instance)
	if shop.category == PHONE_STUDIO then
		if studioOnPage() then
			-- one wallpaper large, or one pack's own page: "‹" goes back to its list
			ctx.setBack(if studioTab == "Wallpapers" then "Wallpapers" else "Icon packs")
			local bar = openBar(body)
			if studioTab == "Wallpapers" then
				WallpaperApp.render(body, 2, bar)
			else
				IconPackApp.render(body, 2, bar)
			end
			return
		end
		ctx.setBack("Shopping")
		ShopView.heading(shopKit, body, 1, "Phone Studio", nil, PHONE_STUDIO)
		phoneStudio(body, 3)
		return
	end
	local items, tabs, open = openShelf()
	if #items == 0 then
		shop.view = "landing" -- (nothing reached here yet)
		landing(body)
		return
	end
	ctx.setBack("Shopping")
	local cards, taps = {}, {}
	local new = 0
	for _, item in items do
		local card = cardOf(item)
		new += if card.new then 1 else 0
		table.insert(cards, card)
		taps[item.id] = function()
			openProduct(item)
		end
	end
	local note = if #items == 1 then "1 product" else `{#items} products`
	-- (Milestone 7A) the bike's delivery kit, after the bike and its two parts
	if shop.category == "Vehicle" then
		for _, bundle in Items.BUNDLES do
			local card, tap = kitCard(bundle.id)
			if card then
				table.insert(cards, card)
				taps[card.id] = tap
				note ..= " · 1 kit"
			end
		end
	end
	if new > 0 then
		note ..= ` · {new} new`
	end
	ShopView.heading(shopKit, body, 1, categoryName(shop.category), note)
	if #tabs > 1 then
		tabBar(body, 2, "HomeTabs", tabs, open, function(id: string)
			leaveCategory() -- (this tab is looked through)
			homeTab = id
		end)
	end
	ShopView.cards(shopKit, body, 3, cards, ctx.width(), {
		open = function(id: string)
			taps[id]()
		end,
		picture = function(holder: Instance, id: string)
			local item = findItem(id) or bundleItem(id)
			if item then
				picture(holder, item, UDim2.fromScale(1, 1), { bare = true, worn = true })
			end
		end,
	})
	if shop.category == "Equipment" then
		line(
			body,
			4,
			"Standard Hartwell tools are free on every job, so you never have to buy anything to work.",
			{ TextColor3 = look.muted, TextSize = 12 }
		)
	end
end

----------------------------------------------------------------------------------------------------
-- Shopping: one product
----------------------------------------------------------------------------------------------------

-- (Milestone 7.3) Wardrobe actions: wear, take off, my own avatar, try on.
-- (F07.3) A piece is loaded on this screen before the server is asked to put it on (a piece that
-- can't load is never sent, so the player's own clothes stay on); the button says what's happening;
-- a tap while a change is under way gets "One moment" instead of nothing.
local WEAR_CONFIRM_SECONDS = 14 -- (Part R) longest a tap waits to see the piece on the body
function wardrobe(action: string, arg: string?, done: string?)
	if dressing then
		ctx.showToast("One moment: still changing your outfit")
		return
	end
	local item = if action == "Wear" or action == "Preview" then findItem(arg) else nil
	if item and unfitHere(item) then
		ctx.showToast(unfitMessage(item))
		return
	end
	dressing = true
	local state = {
		key = arg or action,
		text = if action == "Remove"
			then "Taking off…"
			elseif action == "Restore" then "Changing back…"
			elseif action == "HideHair" then "Changing…"
			elseif action == "EndPreview" then "Stopping…"
			else "Putting it on…",
	}
	changing = state
	ctx.renderApp()
	task.spawn(function()
		if item then
			if not ClothingLoader.isReady(item) then
				state.text = "Loading…"
				ctx.renderApp()
			end
			local loaded = ClothingLoader.ensure(item)
			if loaded ~= "ready" then
				dressing = false
				changing = nil
				ctx.showToast(
					if loaded == "failed"
						then `The {item.name} couldn't load. Your own clothes stay on.`
						else `The {item.name} is still loading. Try again in a moment.`
				)
				ctx.renderApp()
				return
			end
			state.text = "Putting it on…"
			ctx.renderApp()
		end
		local ok, result = pcall(function()
			return Net.func("WardrobeAction"):InvokeServer(action, arg)
		end)
		-- (Part R) a piece counts as on only once the server has it on the body (ThreadsOn): wait for
		-- that, still showing "Putting it on…", and say plainly if it doesn't come
		local onBody = true
		if item and ok and type(result) == "table" and result.ok == true then
			local waited = 0
			while not showing(item) and waited < WEAR_CONFIRM_SECONDS do
				waited += task.wait(0.1)
			end
			onBody = showing(item)
		end
		dressing = false
		changing = nil
		if ok and type(result) == "table" and result.ok == true and not onBody then
			tryingOn = nil
			local name = if item then item.name else "piece"
			ctx.showToast(
				if action == "Preview"
					then `The {name} couldn't go on your avatar. Try again in a moment.`
					else `The {name} is saved but isn't showing on your avatar. Tap Put on again.`
			)
		elseif ok and type(result) == "table" and result.ok == true then
			if action == "Preview" then
				tryingOn = arg
				local id = arg
				task.delay(60, function()
					if tryingOn == id then
						tryingOn = nil
						ctx.renderApp()
					end
				end)
				ctx.showToast("Trying it on for a minute")
				task.delay(0.5, ctx.closePhone)
			else
				tryingOn = nil
				if done then
					ctx.showToast(done)
				end
			end
		else
			ctx.showToast(
				if ok
						and type(result) == "table"
						and type(result.message) == "string"
					then result.message
					else "Couldn't change that. Try again."
			)
		end
		ctx.renderApp()
	end)
end

-- (F07.3) "Your hair under hats": Hide (unless chosen) or Keep, the player's choice, shown on every
-- hat's page and in the Wardrobe. Hair is only ever hidden, never changed: it's back exactly as it
-- was when the hat comes off.
local function hairChoice(parent: Instance, order: number)
	local f = make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent,
	}, { list(6) })
	line(f, 1, "💇  Your hair under hats", { Font = Theme.Fonts.Heavy, TextSize = 14 })
	local character = ctx.player.Character
	local covers = not inv.hideHair
		and character ~= nil
		and character:GetAttribute("ThreadsHairCoversHat") == true
	line(
		f,
		2,
		if inv.hideHair
			then "Hidden while you wear a Threads cap or beanie, and back exactly as it was when the hat comes off."
			elseif covers then "Kept: your hair is covering your hat right now. Hide it to see the hat."
			else "Kept: your hair shows with the hat. Big hairstyles can cover it.",
		{ TextColor3 = if covers then look.warn else look.muted, TextSize = 12 }
	)
	local buttons = make("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Parent = f,
	}, { list(8, true) })
	local working = busyText("on") or busyText("off")
	local function choice(order2: number, label: string, arg: string, hides: boolean)
		local chosen = inv.hideHair == hides
		local b = bigButton(
			buttons,
			order2,
			if chosen then `✓ {label}` else working or label,
			if chosen then "primary" elseif working then "disabled" else "outline",
			if chosen or working
				then nil
				else function()
					wardrobe(
						"HideHair",
						arg,
						if hides then "Your hair hides under hats" else "Your hair shows under hats"
					)
				end
		)
		b.Size = UDim2.new(0.5, -4, 1, 0)
		b.TextSize = 14
	end
	choice(1, "Hide my hair", "on", true)
	choice(2, "Keep my hair", "off", false)
end

local function product(body: Instance)
	local item = findItem(shop.itemId)
	if not item then
		shop.view = "catalog"
		catalog(body)
		return
	end
	-- (words that fit beside the cash)
	ctx.setBack(
		if Shelf.isWallArt(item)
			then "Wall art"
			elseif isFurniture(item) then "Furnishings"
			else categoryName(shop.category)
	)
	local status, label = statusOf(item)
	local tier = Items.tier(item)
	if (item :: any).wear then
		ClothingLoader.prefetch(item) -- (F07.3) clothing: ready by the time Try on or Wear is tapped
	end
	-- (a short phone: the main button at the foot, and a picture that leaves room for the name)
	local bar = openBar(body)
	local tall = if bar then ActionBar.picture(bar.height, 50, 180, 90) else 180
	picture(body, item, UDim2.new(1, 0, 0, tall), { order = 1, worn = true })

	local head = make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	}, { list(2) })
	line(head, 1, maker(item), {
		-- (a little lighter, to read on charcoal)
		TextColor3 = if item.tier == 1 or isRide(item)
			then look.muted
			else rgb(Tokens.mix(tier.colors.primary, T.White, 0.35)),
		Font = Theme.Fonts.Heavy,
		TextSize = 12,
	})
	line(head, 2, item.name, { Font = Theme.Fonts.Heavy, TextSize = 22 })
	line(head, 3, item.description, { TextColor3 = look.muted })

	-- Price and level, then the one thing to do.
	local priceCard = stack(body, 3, 10)
	local row = make("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Parent = priceCard,
	})
	text({
		Size = UDim2.fromScale(0.5, 1),
		Text = Items.priceText(item),
		TextColor3 = look.ink,
		Font = Theme.Fonts.Heavy,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local need = item.requires.level
	local levelOk = not need or ctx.level() >= need
	text({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.5, 1),
		Text = if not need or (owns(item) and not levelOk)
			then "" -- (nothing to reach: it's theirs already)
			elseif levelOk then `✓ Level {need}`
			else `🔒 Level {need}  (you're {ctx.level()})`,
		TextColor3 = if levelOk then look.good else look.muted,
		Font = Theme.Fonts.Bold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = true,
		Parent = row,
	})
	-- The page's main button: in the card, or at the foot of a short phone.
	local function mainButton(
		order: number,
		words: string,
		style: "primary" | "outline" | "disabled",
		onTap: (() -> ())?
	)
		local b = bigButton(if bar then bar.place else priceCard, order, words, style, onTap)
		if bar then
			b.Size = UDim2.fromScale(1, 1)
		end
	end
	if status == "Available" then
		mainButton(2, `Buy for {Items.priceText(item)}`, "primary", function()
			askToBuy(item)
		end)
	elseif status == "Owned" or status == "Equipped" then
		local using = jobsUsing(item)
		pill(priceCard, 2, label, status, 32)
		if #item.jobs > 0 then
			line(
				priceCard,
				3,
				if using == #item.jobs
					then "In use on every job it fits."
					elseif using == 0 then ToolChoice.notInUse(usedInstead(item))
					else `In use on {using} of {#item.jobs} jobs.`,
				{ TextColor3 = look.muted }
			)
		end
		if isClothing(item) then
			local wear = (item :: any).wear
			local working = busyText(item.id) or busyText(wear)
			if working then
				mainButton(3, working, "disabled")
			elseif unfitHere(item) then
				-- (F07.3) still owned; it just can't go on this avatar's body (or would be hidden)
				mainButton(
					3,
					if classicHere(item) then "Can't show on your avatar" else "Hidden by your own clothes",
					"disabled"
				)
			elseif isWorn(item) and not showing(item) then
				-- (Part R) saved, but not on the body: say so, and let them put it on again
				mainButton(3, "Put it on again", "primary", function()
					wardrobe("Wear", item.id, `Wearing the {item.name}`)
				end)
			elseif isWorn(item) then
				mainButton(3, "Take off", "outline", function()
					wardrobe("Remove", wear, `Took off the {item.name}`)
				end)
			else
				mainButton(3, "Wear", "primary", function()
					wardrobe("Wear", item.id, `Wearing the {item.name}`)
				end)
			end
			bigButton(priceCard, 4, "Open Wardrobe", "outline", function()
				invTab = "Wardrobe"
				ctx.openApp("Inventory")
			end)
		elseif isVehicle(item) or item.category == "VehicleAccessory" then
			mainButton(4, "Open the Garage", "outline", function()
				ctx.openApp("Garage")
			end)
		elseif isFurniture(item) then
			mainButton(4, "Arrange in Home", "outline", function()
				openHome(item)
			end)
		else
			mainButton(4, "Manage in Inventory", "outline", function()
				ctx.openApp("Inventory")
			end)
		end
	else
		-- (at the foot, the card with the price may be further down: say it here)
		mainButton(
			2,
			if bar and status == "Funds" then `{Items.priceText(item)}  ·  {string.lower(label)}` else label,
			"disabled"
		)
	end

	-- Furniture: see it in your own home first (Milestone 7.2).
	local without = homeWithout(item)
	if without and status ~= "Owned" then
		-- (Home buying) said before anyone pays; nothing to preview there
		line(priceCard, 5, ShopView.noPlace(without), { TextColor3 = look.muted, TextSize = 12 })
	elseif isFurniture(item) and item.model and ctx.previewHome and status ~= "Owned" then
		bigButton(priceCard, 5, "Preview in your home", "outline", function()
			local preview = if atHome then atHome.preview else ctx.previewHome
			preview(item.id)
		end)
	end
	-- Clothing: try it on first (Milestone 7.3). Not saved, gone after a minute.
	if isClothing(item) and unfitHere(item) then
		-- (F07.3) said before anyone pays; nothing to try on
		line(priceCard, 5, unfitMessage(item), { TextColor3 = look.muted, TextSize = 12 })
	elseif isClothing(item) and item.listed and status ~= "Owned" and status ~= "Equipped" then
		local working = busyText(item.id)
		bigButton(priceCard, 5, working or "Try on for a minute", if working then "disabled" else "outline", function()
			wardrobe("Preview", item.id)
		end)
	end
	-- (F07.3) Hats: the player's hair under them, chosen right here.
	if isClothing(item) and (item :: any).wear == "Head" then
		hairChoice(priceCard, 6)
	end

	-- What it's for.
	local uses = stack(body, 4, 4)
	line(uses, 1, "USED ON", { TextColor3 = look.muted, Font = Theme.Fonts.Bold, TextSize = 12 })
	if #item.jobs == 0 then
		line(
			uses,
			2,
			if item.category == "Vehicle"
				then "Getting around town"
				elseif isRide(item) then "Your bike"
				elseif isFurniture(item) then "Your home"
				elseif isClothing(item) then "Your look"
				else "Everyday use"
		)
	else
		for i, name in jobNames(item) do
			line(uses, i + 1, `• {name}`, { Font = Theme.Fonts.Bold })
		end
	end

	local gains = stack(body, 5, 4)
	line(
		gains,
		1,
		if item.category == "Vehicle" then "WHAT IT WILL DO" else "WHAT IT DOES",
		{ TextColor3 = look.muted, Font = Theme.Fonts.Bold, TextSize = 12 }
	)
	line(gains, 2, item.benefits.summary, { Font = Theme.Fonts.Bold })
	line(
		gains,
		3,
		if item.category == "Vehicle"
			then "Yours for good once bought. Ride, park and put it away from the Garage app."
			elseif isRide(item) then "Yours for good once bought. Choose what's fitted in the Garage app."
			elseif
				isFurniture(item)
			then "For your home only: no effect on jobs. Yours for good, with no upkeep. Swap it any time in the Home app."
			elseif
				isClothing(item)
			then "For your look only: no effect on jobs, pay or speed. Yours for good. Everyone sees what you wear; change it any time in Inventory's Wardrobe."
			else "It works from your next job on. Switch tools any time in Inventory.",
		{ TextColor3 = look.muted, TextSize = 12 }
	)
end

-- The card and the small heading Phone Studio's screens draw with, in the page's colours.
function ShopApps.studioCard(parent: Instance, order: number, title: string, note: string?): Frame
	local card = stack(parent, order, 2)
	line(card, 1, title, { Font = Theme.Fonts.Bold, TextSize = 15 })
	if note then
		line(card, 2, note, { TextColor3 = look.muted, TextSize = 12 })
	end
	return card
end

function ShopApps.studioTitle(parent: Instance, order: number, title: string)
	line(parent, order, string.upper(title), {
		TextColor3 = look.muted,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
	})
end

----------------------------------------------------------------------------------------------------
-- Inventory
----------------------------------------------------------------------------------------------------

-- One tool for every job it fits.
local function choose(id: string)
	local pick = Items.get(id)
	if selecting or not pick then
		return
	end
	selecting = true
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("SelectItem"):InvokeServer(pick.id)
		end)
		selecting = false
		if ok and type(result) == "table" and result.ok == true then
			ctx.showToast(`{if pick.tier > 1 then pick.name else "Standard tools"} on every job`)
		else
			ctx.showToast(
				if ok
						and type(result) == "table"
						and type(result.message) == "string"
					then result.message
					else "Couldn't change that. Try again."
			)
		end
	end)
end

-- One owned tool: its picture, name, maker and how many jobs use it. `room`: the card's width inside.
local function ownedHead(f: Instance, order: number, item: Items.ItemDef, room: number)
	local head = make("Frame", {
		Name = item.id,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 72),
		BackgroundTransparency = 1,
		Parent = f,
	})
	picture(head, item, UDim2.fromOffset(72, 72), { badge = false })
	local info = make("Frame", {
		Position = UDim2.fromOffset(82, 0),
		Size = UDim2.new(1, -82, 1, 0),
		BackgroundTransparency = 1,
		Parent = head,
	}, { list(2) })
	line(info, 1, item.name, { Font = Theme.Fonts.Heavy, TextSize = 15 })
	local badgeRow = make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = info,
	})
	hartwellBadge(badgeRow, item, true, room - 82)
	local badge = badgeRow:FindFirstChild("Hartwell") :: Frame
	badge.Position = UDim2.fromOffset(0, 1)
	local using = jobsUsing(item)
	line(
		info,
		3,
		if using == #item.jobs
			then "✓ In use on every job"
			elseif using == 0 then "Not in use"
			else `In use on {using} of {#item.jobs} jobs`,
		{
			TextColor3 = if using > 0 then look.good else look.muted,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
		}
	)
end

-- The owned tools of one kind and the one switch they share, for every job.
local function ownedCard(parent: Instance, order: number, tools: { Items.ItemDef })
	local f = stack(parent, order, 8)
	local room = ctx.width() - 24
	local slot = tools[1].slot
	for i, item in tools do
		ownedHead(f, i, item, room)
	end
	local jobs = {} -- every job one of them fits
	for _, item in tools do
		for _, jobId in item.jobs do
			if not table.find(jobs, jobId) then
				table.insert(jobs, jobId)
			end
		end
	end
	local names = ToolChoice.jobNames(jobs, jobName, customerOf)
	local at = #tools
	line(f, at + 1, ToolChoice.usedOn(names), { TextColor3 = look.muted, TextSize = 12 })

	line(f, at + 2, "USE ON EVERY JOB", { TextColor3 = look.muted, Font = Theme.Fonts.Bold, TextSize = 12 })
	local standard = Items.standardFor(slot)
	segmented(
		f,
		at + 3,
		ToolChoice.choices(standard, tools),
		ToolChoice.chosen(slot, inv.equipped[slot], standard and standard.id, inv.jobEquipped),
		choose,
		room
	)
end

-- Inventory's two tabs (Milestone 7.3): Equipment (tools) and Wardrobe (clothing). Each half is a
-- 44 px tap target.
local function inventoryTabs(body: Instance)
	local holder = make("Frame", {
		Name = "Tabs",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = C.White,
		Parent = body,
	}, { corner(12), padding(3, 3), list(3, true) })
	for i, tab in { "Equipment", "Wardrobe" } do
		local on = invTab == tab
		local b = make("TextButton", {
			Name = tab,
			LayoutOrder = i,
			Size = UDim2.new(0.5, -2, 1, 0),
			BackgroundColor3 = if on then C.Navy else C.White,
			AutoButtonColor = not on,
			Text = if tab == "Equipment" then "🧰  Equipment" else "👕  Wardrobe",
			TextColor3 = if on then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			Parent = holder,
		}, { corner(10) })
		if not on then
			b.Activated:Connect(function()
				invTab = tab :: any
				ctx.renderApp()
				ctx.scrollTop()
			end)
		end
	end
end

-- One Threads piece in the Wardrobe: picture, name, state, and its buttons.
local function wardrobeRow(parent: Instance, order: number, item: Items.ItemDef)
	local f = stack(parent, order, 8)
	local head = make("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		Parent = f,
	})
	picture(head, item, UDim2.fromOffset(64, 64), { badge = false })
	local info = make("Frame", {
		Position = UDim2.fromOffset(74, 0),
		Size = UDim2.new(1, -74, 1, 0),
		BackgroundTransparency = 1,
		Parent = head,
	}, { list(2) })
	line(info, 1, item.name, { Font = Theme.Fonts.Heavy, TextSize = 15 })
	local status, label = statusOf(item)
	local wearing = status == "Equipped"
	local trying = tryingOn == item.id
	-- (Part R) saved as worn, but not on the body (yet): said in amber, never "Wearing"
	local missing = wearing and not showing(item)
	line(
		info,
		2,
		if trying
			then "👀 Trying on (not saved)"
			elseif missing and classicHere(item) then "⚠ Saved, but can't show on this avatar's body"
			elseif missing and unfitHere(item) then "⚠ Saved, but hidden by your own clothes"
			elseif missing then "⚠ Saved, but not showing on your avatar"
			elseif status == "Owned" then "In your wardrobe"
			else label,
		{
			TextColor3 = if missing then look.warn elseif wearing or trying then look.good else look.muted,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
		}
	)
	local wear = (item :: any).wear
	local other = inv.worn[wear]
	local otherItem = other and other ~= item.id and findItem(other)
	local unfit = unfitHere(item)
	if status == "Owned" or wearing then
		ClothingLoader.prefetch(item) -- (F07.3) theirs: ready before they tap Wear
	end
	if unfit then
		-- (F07.3) a classic piece this avatar's body can't show, or (2026-12-19) one their own clothes
		-- would hide: said here, before trying or buying
		line(
			info,
			3,
			if classicHere(item) then "Classic tops and pants can't show on your avatar" else OwnClothes.SHORT,
			{ TextColor3 = look.warn, TextSize = 12 }
		)
	elseif otherItem and (status == "Owned" or status == "Available" or status == "Funds") then
		line(info, 3, `Replaces your {otherItem.name}`, { TextColor3 = look.muted, TextSize = 12 })
	end
	local buttons = make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		Parent = f,
	}, { list(8, true) })
	local function half(
		order2: number,
		text2: string,
		style: "primary" | "outline" | "disabled",
		fn: (() -> ())?
	)
		local b = bigButton(buttons, order2, text2, style, fn)
		b.Size = UDim2.new(0.5, -4, 1, 0)
		b.TextSize = 14
	end
	local working = busyText(item.id) or busyText(wear)
	-- (Part R) a saved piece that isn't on: put it on again (a classic piece this body can't show
	-- only offers Take off, below)
	if missing and not unfit then
		half(1, working or "Put on again", if working then "disabled" else "primary", function()
			wardrobe("Wear", item.id, `Wearing the {item.name}`)
		end)
		half(2, "Take off", if working then "disabled" else "outline", function()
			wardrobe("Remove", wear, `Took off the {item.name}`)
		end)
	elseif wearing then
		half(1, working or "Take off", if working then "disabled" else "outline", function()
			wardrobe("Remove", wear, `Took off the {item.name}`)
		end)
	elseif status == "Owned" then
		if unfit then
			half(1, "Can't show here", "disabled") -- (F07.3) still yours; just not on this body
		else
			half(1, working or "Wear", if working then "disabled" else "primary", function()
				wardrobe("Wear", item.id, `Wearing the {item.name}`)
			end)
		end
	else
		half(
			1,
			if unfit then "Can't try on" elseif trying then "Trying on…" else working or "Try on",
			if unfit or trying or working then "disabled" else "outline",
			function()
				wardrobe("Preview", item.id)
			end
		)
		half(
			2,
			if unfit then "Not for you" elseif status == "Available" then `Buy {Items.priceText(item)}` else "In Shopping",
			if unfit then "disabled" else "outline",
			function()
				ctx.openApp("Shopping")
				ShopApps.show(nil, item.id)
			end
		)
	end
end

local function wardrobePage(body: Instance)
	-- What's on now, and "My own avatar".
	local top = stack(body, 1, 8)
	-- (Part R) only what is actually on the body; saved pieces that aren't are counted apart
	local worn, missing, unfitSaved, hiddenSaved = {}, 0, 0, 0
	for _, slot in Lifestyle.WEAR_SLOTS do
		local item = findItem(inv.worn[slot])
		if item and showing(item) then
			table.insert(worn, item.name)
		elseif item and classicHere(item) then
			unfitSaved += 1 -- (Part R) a classic piece this body can't show, said apart
		elseif item and unfitHere(item) then
			hiddenSaved += 1 -- (2026-12-19) one their own clothes hide, said apart
		elseif item then
			missing += 1
		end
	end
	line(top, 1, "WEARING", { TextColor3 = look.muted, Font = Theme.Fonts.Bold, TextSize = 12 })
	line(
		top,
		2,
		if #worn == 0 then "Your own avatar" else ToolChoice.join(worn),
		{ Font = Theme.Fonts.Heavy, TextSize = 15 }
	)
	if missing > 0 or unfitSaved > 0 or hiddenSaved > 0 then
		local notes = {}
		if missing > 0 then
			table.insert(
				notes,
				if missing == 1
					then "1 saved piece isn't showing on your avatar: tap Put on again below."
					else `{missing} saved pieces aren't showing on your avatar: tap Put on again below.`
			)
		end
		if unfitSaved > 0 then
			table.insert(
				notes,
				"Classic tops and pants can't show on this avatar's body; your own clothes stay on."
			)
		end
		if hiddenSaved > 0 then
			table.insert(notes, OwnClothes.MESSAGE)
		end
		line(top, 3, "⚠ " .. table.concat(notes, " "), { TextColor3 = look.warn, TextSize = 12 })
	end
	local restoring = busyText("Restore")
	bigButton(
		top,
		4,
		restoring or "My own avatar",
		if (#worn == 0 and missing == 0 and unfitSaved == 0) or restoring then "disabled" else "outline",
		function()
			wardrobe("Restore", nil, "Back to your own avatar")
		end
	)
	line(
		top,
		5,
		"Threads pieces go over your own avatar. Your face, body, hair and accessories never change.",
		{ TextColor3 = look.muted, TextSize = 12 }
	)
	-- (F07.3) "Your hair under hats": Hide (unless chosen) or Keep, saved, and hair shows again
	-- exactly as it was when the hat comes off. (7.3's "Hide my hair under hats" switch was off by
	-- default, and big hair swallowed the hats.)
	hairChoice(stack(body, 2, 6), 1)
	if tryingOn then
		local item = findItem(tryingOn)
		local f = stack(body, 3, 6)
		line(
			f,
			1,
			`👀  Trying on the {item and item.name or "piece"}`,
			{ Font = Theme.Fonts.Heavy, TextSize = 14 }
		)
		line(f, 2, "Only for a minute, and it isn't saved.", { TextColor3 = look.muted, TextSize = 12 })
		bigButton(f, 3, "Stop trying on", "outline", function()
			wardrobe("EndPreview", nil, nil)
		end)
	end
	-- Each group: what you own first, then what's on sale, then a line for what's still coming.
	local order = 10
	for _, group in Lifestyle.WARDROBE_GROUPS do
		local owned, onSale, coming = {}, {}, 0
		for _, piece in Lifestyle.ITEMS do
			if piece.group ~= group.id then
				continue
			end
			local item = findItem(piece.id) :: Items.ItemDef
			if piece.listed and owns(item) then
				table.insert(owned, item)
			elseif piece.listed and not piece.grant then
				table.insert(onSale, item)
			elseif not piece.listed and not piece.grant then
				coming += 1 -- (a gift like the level 10 cap isn't sold, so it's never "coming soon")
			end
		end
		order += 1
		ctx.sectionTitle(body, order, `{group.icon}  {group.name}`)
		for _, item in owned do
			order += 1
			wardrobeRow(body, order, item)
		end
		for _, item in onSale do
			order += 1
			wardrobeRow(body, order, item)
		end
		if #owned == 0 and #onSale == 0 or coming > 0 then
			order += 1
			line(
				body,
				order,
				if coming > 0 then `{coming} more coming soon to Threads.` else "Nothing here yet.",
				{ TextColor3 = look.muted, TextSize = 12 }
			)
		end
	end
	line(
		body,
		200,
		"Clothing is for your look only: no effect on jobs, pay, XP or speed. Everyone sees what you wear.",
		{ TextColor3 = look.muted, TextSize = 12 }
	)
end

local function inventory(body: Instance)
	if not inv.loaded then
		ctx.card(body, 1, "Loading your gear…", nil)
		return
	end
	inventoryTabs(body)
	if invTab == "Wardrobe" then
		wardrobePage(body)
		return
	end
	-- Equipment only: vehicles live in the Garage (Milestone 6.3), clothing in the Wardrobe.
	local owned, vehicles, furniture = {}, 0, 0
	for _, category in Items.SHOP_CATEGORIES do
		for _, item in Items.shopList(category.id) do
			if inv.owned[item.id] then
				if isVehicle(item) then
					vehicles += 1
				elseif isFurniture(item) then
					furniture += 1 -- (Milestone 7.2) furniture lives in the Home app
				elseif not isClothing(item) then
					table.insert(owned, item)
				end
			end
		end
	end
	if vehicles > 0 then
		local f = stack(body, 99, 6)
		line(f, 1, `🚲  Your {if vehicles == 1 then "vehicle is" else "vehicles are"} in the Garage`, {
			Font = Theme.Fonts.Heavy,
			TextSize = 14,
		})
		bigButton(f, 2, "Open the Garage", "outline", function()
			ctx.openApp("Garage")
		end)
	end
	if furniture > 0 then
		local f = stack(body, 98, 6)
		line(f, 1, `🛋️  Your furniture is in the Home app`, {
			Font = Theme.Fonts.Heavy,
			TextSize = 14,
		})
		bigButton(f, 2, "Open Home", "outline", function()
			ctx.openApp("Home")
		end)
	end
	if #owned == 0 then
		local f = stack(body, 1, 6)
		text({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 48),
			Text = "🧰",
			TextSize = 38,
			Parent = f,
		})
		line(f, 2, "Your gear lives here", {
			Font = Theme.Fonts.Heavy,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		line(
			f,
			3,
			"Buy professional Hartwell equipment in Shopping and it shows up here, ready for your jobs.",
			{ TextColor3 = look.muted, TextXAlignment = Enum.TextXAlignment.Center }
		)
		bigButton(f, 4, "Browse Shopping", "primary", function()
			ctx.openApp("Shopping")
		end)
	else
		ctx.sectionTitle(body, 1, `My equipment  ·  {#owned}`)
		for i, tools in ToolChoice.groups(owned) do
			ownedCard(body, i + 1, tools)
		end
	end
	line(
		body,
		100,
		"Standard Hartwell tools are provided free on every job by the customer. You don't need to buy anything to work.",
		{ TextColor3 = look.muted, TextSize = 12 }
	)
end

----------------------------------------------------------------------------------------------------
-- Connections to PhoneController
----------------------------------------------------------------------------------------------------

-- The width and height the page on now was laid out for, and the body it's watched on.
local drawnWidth, drawnHeight = 0, 0
local watched: Instance? = nil

-- Shopping is drawn again when the phone turns or grows with it open: its columns, and the lines a
-- name takes, are counted for one width, and its height says where the main button goes. (The phone
-- keeps the place in the list.)
function ShopApps.refit()
	if ctx.appId() ~= "Shopping" then
		return
	end
	local height = if watched then ActionBar.pageHeight(watched) else 0
	-- (2 px: what rounding the zoom can make of the same height)
	if ctx.width() ~= drawnWidth or math.abs(height - drawnHeight) > 2 then
		ctx.renderApp()
	end
end

ShopApps.screens = {
	Shopping = function(body: Instance)
		if watched ~= body then
			watched = body
			body:GetPropertyChangedSignal("AbsoluteSize"):Connect(ShopApps.refit)
		end
		drawnWidth, drawnHeight = ctx.width(), ActionBar.pageHeight(body)
		dropBar()
		look = DARK
		findNew()
		if shop.view == "product" then
			product(body)
		elseif shop.view == "catalog" then
			catalog(body)
		else
			landing(body)
		end
		drawSheet() -- redrawn with the rest (the cash may have changed), at the stage it's at
	end,
	Inventory = function(body: Instance)
		look = LIGHT
		inventory(body)
	end,
}

-- Opens Inventory on its Wardrobe tab next time (the level-up card, Threads).
function ShopApps.showWardrobe()
	invTab = "Wardrobe"
end

-- The app was opened (or the phone went home): start Shopping at its category blocks.
function ShopApps.reset()
	leaveCategory()
	shop.view = "landing"
	shop.itemId = nil
	closeSheet()
	if ctx.appId() ~= nil then -- (going home, it slides away with the page; the next app takes it down)
		dropBar()
	end
	studioTab = "Wallpapers" -- Phone Studio opens on its first tab
	homeTab = nil
	WallpaperApp.reset()
	IconPackApp.reset()
end

-- What the player has been told is unlocked and hasn't looked at yet, by app (PhoneController's
-- unlock badges): Shopping's products, and the Home app's for furniture. Furniture seen here stays
-- seen, though the Home app keeps its own dot until it's opened.
function ShopApps.setUnseen(shopping: number, home: number)
	if shopping > 0 or home > 0 then
		unseen = { shopping = shopping, home = home }
	end
end

-- The back button: true if it was handled here (product → category → blocks), false to go home.
function ShopApps.back(appId: string?): boolean
	if appId == "Shopping" then
		if shop.sheet then
			if shop.sheet.stage ~= "busy" then
				closeSheet()
			end
			return true
		end
		if shop.view == "product" then
			shop.view = "catalog"
			shop.itemId = nil
			return true
		end
		-- one wallpaper goes back to the wallpapers, a pack's own page to the icon packs
		if shop.category == PHONE_STUDIO then
			local backed = if studioTab == "Wallpapers"
				then WallpaperApp.back(true)
				else IconPackApp.back(true)
			if backed then
				return true
			end
		end
		if shop.view == "catalog" then
			leaveCategory()
			shop.view = "landing"
			return true
		end
	end
	return false
end

-- The inventory from the server (InventoryUpdate, GetInventory). Checked before it's used.
function ShopApps.setInventory(snapshot: unknown): boolean
	if type(snapshot) ~= "table" then
		return false
	end
	local s = snapshot :: { [string]: any }
	local owned, equipped, jobEquipped = {}, {}, {}
	if type(s.owned) == "table" then
		for id, record in s.owned do
			if type(id) == "string" and Items.get(id) then
				owned[id] = if type(record) == "table" then record else {}
			end
		end
	end
	if type(s.equipped) == "table" then
		for slot, id in s.equipped do
			if type(slot) == "string" and type(id) == "string" then
				equipped[slot] = id
			end
		end
	end
	if type(s.jobEquipped) == "table" then
		for jobId, choice in s.jobEquipped do
			if type(jobId) == "string" and type(choice) == "table" then
				local clean = {}
				for slot, id in choice do
					if type(slot) == "string" and type(id) == "string" then
						clean[slot] = id
					end
				end
				jobEquipped[jobId] = clean
			end
		end
	end
	local worn = {}
	if type(s.worn) == "table" then
		for slot, id in s.worn do
			if type(slot) == "string" and type(id) == "string" then
				worn[slot] = id
			end
		end
	end
	inv.owned, inv.equipped, inv.jobEquipped, inv.worn, inv.loaded = owned, equipped, jobEquipped, worn, true
	inv.hideHair = s.hideHair == true
	return true
end

-- For the Garage (GarageApp), the Spoke & Pedal counter and the level-up card (Milestone 6.3).
ShopApps.picture = lightPicture

function ShopApps.ownsItem(itemId: string): boolean
	local item = Items.get(itemId)
	return item ~= nil and owns(item)
end

-- (Home buying, 2026-12-27) How many of a piece the player owns: a home of their own can have its own
-- sofa, so furniture can be bought again (the record's `count`; without one, 1).
function ShopApps.count(itemId: string): number
	if not ShopApps.ownsItem(itemId) then
		return 0
	end
	local count = inv.owned[itemId] and (inv.owned[itemId] :: any).count
	return if type(count) == "number" and count > 1 then math.floor(count) else 1
end

-- The owned records as the server last sent them ({ [itemId]: { boughtAt, price } }), and whether
-- they have arrived yet.
function ShopApps.owned(): ({ [string]: { boughtAt: number?, price: number? } }, boolean)
	return inv.owned, inv.loaded
end

-- Call right after Shopping opens: show a category, or one product (and its Buy sheet if `buy`
-- and it can be bought now). A product the player hasn't reached opens its category instead.
function ShopApps.show(category: string?, itemId: string?, withSheet: boolean?)
	local item = findItem(itemId)
	homeTab = if item and Shelf.isWallArt(item) then Shelf.WALL_ART else nil -- (where Back goes, too)
	if category == Shelf.WALL_ART then
		category, homeTab = Shelf.FURNITURE, Shelf.WALL_ART -- (the level-up card's "11 wall paintings")
	end
	if item and not owns(item) and not Shelf.reached(item, ctx.level()) then
		ctx.showToast(`{item.name} unlocks at Level {Shelf.levelOf(item)}`)
		category = Items.TAB[item.category] or item.category
		item = nil
	end
	if item then
		shop.category = Items.TAB[item.category] or item.category
		shop.view = "product"
		shop.itemId = item.id
		if withSheet and statusOf(item) == "Available" then
			askToBuy(item)
		end
	elseif category then
		shop.category = category :: any
		shop.view = "catalog"
		shop.itemId = nil
	end
	ctx.renderApp()
	ctx.scrollTop()
end

-- Call right after Shopping opens: Phone Studio at one of its tabs, on its list. A link to the
-- Wallpapers id (Config/Apps' HOSTED: the level-up card, the old app's links) comes here.
function ShopApps.showStudio(tab: string)
	shop.category = PHONE_STUDIO :: any
	shop.view = "catalog"
	shop.itemId = nil
	studioTab = if tab == "IconPacks" then "IconPacks" else "Wallpapers"
	WallpaperApp.reset()
	IconPackApp.reset()
	ctx.renderApp()
	ctx.scrollTop()
end

-- Is Phone Studio's Wallpapers tab on view? (WallpaperApp's ctx.isShowing: updates redraw it.)
function ShopApps.showingWallpapers(): boolean
	return ctx.appId ~= nil
		and ctx.appId() == "Shopping"
		and shop.view == "catalog"
		and shop.category == PHONE_STUDIO
		and studioTab == "Wallpapers"
end

function ShopApps.init(context: { [string]: any })
	ctx = context
	-- (Julie, 2026-12-20) the icon packs: loaded now, so the home screen draws the pack in use
	IconPackApp.init({
		make = ctx.make,
		text = ctx.text,
		corner = ctx.corner,
		card = ShopApps.studioCard,
		sectionTitle = ShopApps.studioTitle,
		showToast = ctx.showToast,
		renderApp = ctx.renderApp,
		scrollTop = ctx.scrollTop,
		isShowing = function(): boolean
			return ctx.appId() == "Shopping"
				and shop.view == "catalog"
				and shop.category == PHONE_STUDIO
				and studioTab == "IconPacks"
		end,
	})
	-- (Part R) what's on the body changes after a tap, a respawn or a rejoin: redraw what's open
	local function watchBody(character: Model)
		character:GetAttributeChangedSignal("ThreadsOn"):Connect(function()
			local open = ctx.appId()
			if open == "Shopping" or open == "Inventory" then
				ctx.renderApp()
			end
		end)
	end
	if ctx.player.Character then
		watchBody(ctx.player.Character)
	end
	ctx.player.CharacterAdded:Connect(watchBody)
	-- The tool models load in the background; a picture drawn before its model arrived stays
	-- empty, so load them once and redraw Shopping or Inventory if it's on screen.
	task.spawn(function()
		local shared = ReplicatedStorage:WaitForChild("PropMeshes", 60)
		if not shared then
			return
		end
		local parts = {}
		for _, item in Items.LIST do
			for _, name in item.preview or { item.model } do
				local model = shared:FindFirstChild(name)
				if model then
					for _, d in model:GetDescendants() do
						if d:IsA("MeshPart") then
							table.insert(parts, d)
						end
					end
				end
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(parts)
		end)
		local open = ctx.appId()
		if open == "Shopping" or open == "Inventory" then
			ctx.renderApp()
		end
	end)
end

return ShopApps
