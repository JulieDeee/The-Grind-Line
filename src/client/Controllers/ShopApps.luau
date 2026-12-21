-- The phone's Shopping and Inventory apps (Milestone 5.2; docs/gameplay/MILESTONE_5_PLAN.md).
--
-- Shopping: a catalog by category, a product screen, and a confirm sheet. Inventory: the
-- equipment the player owns and which tool each job uses. PhoneController draws these inside its
-- app view (ShopApps.screens) and asks ShopApps.back() when its back button is pressed.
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
local Net = require(ReplicatedStorage.Shared.Net)
local ClassicFit = require(ReplicatedStorage.Shared.Util.ClassicFit)
local OwnClothes = require(ReplicatedStorage.Shared.Util.OwnClothes)
local ClothingPlan = require(ReplicatedStorage.Shared.Util.ClothingPlan)
local ClothingLoader = require(script.Parent.ClothingLoader)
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

local ShopApps = {}

-- Set by ShopApps.init (PhoneController's helpers and the pieces of its app view).
local ctx: { [string]: any } = {}

-- What Shopping shows: the catalog or one product, and the confirm sheet when it's up.
-- doneAt: when the success screen came up (a fast double tap on Confirm must not also press Done).
type Sheet = {
	itemId: string,
	stage: "confirm" | "busy" | "done",
	balance: number,
	doneAt: number?,
	bundle: Items.ItemDef?, -- (Milestone 7A) buying a bundle (the delivery kit): its card's item
}
local shop = {
	view = "catalog" :: "catalog" | "product",
	category = "Equipment",
	itemId = nil :: string?,
	sheet = nil :: Sheet?,
}
local sheetFrame: GuiObject? = nil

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
local CATEGORY_ICON =
	{ Clothing = "👕", Accessory = "🧢", Furniture = "🛋️", Vehicle = "🚲", Equipment = "🧰" }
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

-- "Hartwell · Professional", or the shop for a vehicle ("Spoke & Pedal").
local function isFurniture(item: Items.ItemDef): boolean
	return item.category == "Furniture"
end

local function isClothing(item: Items.ItemDef): boolean
	return (item :: any).wear ~= nil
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
		return `{item.brand} collection` -- (Milestone 7.2) furniture has no Hartwell tier
	end
	return if isVehicle(item) then item.brand else `{item.brand} · {Items.tier(item).name}`
end

local function jobName(jobId: string): string
	local job = Jobs[jobId]
	return if job then job.displayName else jobId
end

-- "Garden Cleanup, Grounds Gardening and Center Gardening"
local function joinNames(names: { string }): string
	if #names <= 1 then
		return names[1] or ""
	end
	return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

local function jobNames(item: Items.ItemDef): { string }
	local names = {}
	for _, jobId in item.jobs do
		table.insert(names, jobName(jobId))
	end
	return names
end

-- Where a product stands for this player, and the words for it.
type Status = "Owned" | "Equipped" | "ComingSoon" | "Locked" | "Funds" | "Available" | "Unfit"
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
	local needs = item.needs and Items.get(item.needs)
	if needs and not owns(needs) then
		return "Locked", `🔒 Needs the {needs.name}`
	end
	if cash() < item.price then
		return "Funds", `Need {Format.cash(item.price - cash())} more`
	end
	return "Available", "Available"
end

local STATUS_COLORS: { [Status]: { Color3 } } = {
	Owned = { C.Navy, C.White },
	Equipped = { C.Emerald, C.White },
	ComingSoon = { LINE, INK_MUTED },
	Locked = { LINE, INK_MUTED },
	Funds = { AMBER_BG, AMBER_INK },
	Available = { C.EmeraldLight, C.EmeraldDark },
	Unfit = { LINE, INK_MUTED },
}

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
}
local KIT_VIEW = Vector3.new(0.15, 0.45, 1).Unit -- a kit's tools in a row, seen from the front

local function viewFrom(name: string): Vector3
	local look = Hartwell.LOOKS[name]
	return (VIEW_FROM[if look then look.base else name] or Vector3.new(1, 0.6, 1)).Unit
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
		copy:ScaleTo(copy:GetScale() * 2 / biggest) -- the same size on screen, whatever the tool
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

local function hartwellBadge(parent: Instance, item: Items.ItemDef, small: boolean)
	local tier = Items.tier(item)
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
		TextColor3 = C.White,
		Font = Theme.Fonts.Heavy,
		TextSize = 12,
		Parent = badge,
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = TIER_SHORT[item.tier] or tier.name,
		Visible = not isVehicle(item) and not isFurniture(item) and not isClothing(item), -- brand only
		TextColor3 = rgb(tier.colors.primary),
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

local function furnitureView(tile: Instance, prop: Model)
	local view = make("ViewportFrame", {
		ZIndex = 0, -- under the collection badge and the band
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(165, 168, 175),
		LightColor = Color3.fromRGB(255, 252, 245),
		LightDirection = Vector3.new(-0.6, -1, -0.8),
		Parent = tile,
	})
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local copy = prop:Clone()
	copy:PivotTo(CFrame.new())
	copy.Parent = view
	local middle, box = copy:GetBoundingBox()
	local radius = box.Magnitude / 2
	camera.CFrame = CFrame.lookAt(
		middle.Position + FURNITURE_VIEW * (radius / math.sin(math.rad(15)) * 0.92),
		middle.Position
	)
	camera.Parent = view
	view.CurrentCamera = camera
end

local function picture(
	parent: Instance,
	item: Items.ItemDef,
	size: UDim2,
	opts: { badge: boolean?, order: number? }?
)
	local o = opts or {}
	local tier = Items.tier(item)
	local tile = make("Frame", {
		Name = "Picture",
		LayoutOrder = o.order or 0,
		Size = size,
		BackgroundColor3 = TILE,
		ClipsDescendants = true,
		Parent = parent,
	}, { corner(12) })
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
			camera.CFrame = CFrame.lookAt(
				middle.Position + from * (radius / math.sin(math.rad(15)) * 0.92),
				middle.Position
			)
		else
			-- A kit: its tools in a row, each turned so its good side faces the camera.
			local x = 0
			local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, entry in found do
				local copy = toolCopy(entry.name, entry.prop)
				local from = viewFrom(entry.name)
				local turn = math.atan2(KIT_VIEW.X, KIT_VIEW.Z) - math.atan2(from.X, from.Z)
				copy:PivotTo(CFrame.Angles(0, turn, 0))
				local a, b = worldBox(copy)
				copy:PivotTo(
					CFrame.new(x - a.X + 0.15, -(a.Y + b.Y) / 2, -(a.Z + b.Z) / 2) * CFrame.Angles(0, turn, 0)
				)
				x += (b.X - a.X) + 0.3
				copy.Parent = view
				local a2, b2 = worldBox(copy)
				low, high = low:Min(a2), high:Max(b2)
			end
			local middle = (low + high) / 2
			local radius = (high - low).Magnitude / 2
			camera.CFrame =
				CFrame.lookAt(middle + KIT_VIEW * (radius / math.sin(math.rad(15)) * 0.85), middle)
		end
		camera.Parent = view
		view.CurrentCamera = camera
	elseif (item :: any).art then
		-- (Milestone 7.3) a 2D top or pants: the front of its art
		local pants = (item :: any).look == "Pants2D"
		make("ImageLabel", {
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
	else
		local furniture = item.category == "Furniture"
		local clothing = isClothing(item)
		local icon = text({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromScale(1, 0.6),
			Text = if furniture
				then "🛋️"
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
					icon.Visible = false
					furnitureView(tile, prop)
				end
			end)
		end
	end
	-- The tier's band along the bottom: its color over black.
	make("Frame", {
		Name = "Band",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundColor3 = rgb(tier.colors.primary),
		BorderSizePixel = 0,
		Parent = tile,
	})
	if o.badge ~= false then
		hartwellBadge(tile, item, size.Y.Offset < 120)
	end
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
	local colors = {
		primary = { C.Emerald, C.White },
		outline = { C.White, C.Navy },
		disabled = { LINE, INK_MUTED },
	}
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
			{ Color = C.Navy, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b }
		)
	end
	if onTap and style ~= "disabled" then
		b.Activated:Connect(onTap)
	end
	return b
end

local function pill(parent: Instance, order: number, label: string, status: Status, height: number)
	local colors = STATUS_COLORS[status]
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

-- A white card that stacks what's put in it.
local function stack(parent: Instance, order: number, gap: number?)
	return make("Frame", {
		Name = "Card",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = parent,
	}, { corner(14), padding(12, 12), list(gap or 6) })
end

local function line(parent: Instance, order: number, label: string, props: { [string]: any }?)
	local base = {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = label,
		TextColor3 = C.Navy,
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

-- Two-way switch: Standard | Pro. Used on every job, or on one job. Each half is a 44 px target.
local function segmented(
	parent: Instance,
	order: number,
	proOn: boolean,
	onPick: (pro: boolean) -> (),
	widthPx: number?
)
	local holder = make("Frame", {
		Name = "Switch",
		LayoutOrder = order,
		Size = if widthPx then UDim2.fromOffset(widthPx, 50) else UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = C.OffWhite,
		Parent = parent,
	}, { corner(12), padding(3, 3), list(3, true) })
	for i, choice in { { false, "Standard" }, { true, "Pro" } } do
		local on = choice[1] == proOn
		local b = make("TextButton", {
			LayoutOrder = i,
			Size = UDim2.new(0.5, -2, 1, 0),
			BackgroundColor3 = if on then C.Navy else C.OffWhite,
			BackgroundTransparency = if on then 0 else 1,
			AutoButtonColor = not on,
			Text = choice[2],
			TextColor3 = if on then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = holder,
		}, { corner(10) })
		if not on then
			b.Activated:Connect(function()
				onPick(choice[1])
			end)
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
local kitCard: (parent: Instance, order: number, bundleId: string) -> ()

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
		TextColor3 = if strong then C.Navy else INK_MUTED,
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
		TextColor3 = if strong then C.EmeraldDark else C.Navy,
		Font = if strong then Theme.Fonts.Heavy else Theme.Fonts.Bold,
		TextSize = if strong then 16 else 14,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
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
	local busy = sheet.stage == "busy"
	local overlay = make("TextButton", {
		Name = "PurchaseSheet",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Navy,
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
	local panel = make("TextButton", { -- a button so taps on it don't fall through to the overlay
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -30),
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		AutoButtonColor = false,
		Text = "",
		Parent = overlay,
	}, { corner(18), padding(16, 16), list(8) })

	if sheet.stage == "done" then
		local mark = make("Frame", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(52, 52),
			BackgroundColor3 = C.EmeraldLight,
			Parent = panel,
		}, { corner(26) })
		text({
			Size = UDim2.fromScale(1, 1),
			Text = "✓",
			TextColor3 = C.EmeraldDark,
			Font = Theme.Fonts.Heavy,
			TextSize = 28,
			Parent = mark,
		})
		line(panel, 2, "Purchase complete", { Font = Theme.Fonts.Heavy, TextSize = 19 })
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
				then `{Items.fullName(item)} is yours for good. It's in your home now.`
				elseif #names > 0 then `{Items.fullName(item)} is yours. It's now selected for {joinNames(
					names
				)}.`
				else `{Items.fullName(item)} is yours.`,
			{ TextColor3 = INK_MUTED }
		)
		line(panel, 4, "Your Wallet shows the payment.", { TextColor3 = INK_MUTED, TextSize = 12 })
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
		line(panel, 1, "Confirm purchase", { Font = Theme.Fonts.Heavy, TextSize = 19 })
		local head = make("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 60),
			BackgroundTransparency = 1,
			Parent = panel,
		})
		picture(head, item, UDim2.fromOffset(60, 60), { badge = false })
		text({
			Position = UDim2.fromOffset(72, 0),
			Size = UDim2.new(1, -72, 0, 38),
			Text = item.name,
			TextColor3 = C.Navy,
			TextSize = 16,
			TextWrapped = true, -- (7B) two lines rather than being cut off
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			Parent = head,
		})
		text({
			Position = UDim2.fromOffset(72, 40),
			Size = UDim2.new(1, -72, 0, 18),
			Text = maker(item),
			TextColor3 = INK_MUTED,
			Font = Theme.Fonts.Medium,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = head,
		})
		make("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = LINE,
			BorderSizePixel = 0,
			Parent = panel,
		})
		if sheet.bundle then
			line(panel, 4, bundleNote(sheet.itemId), { TextColor3 = INK_MUTED, TextSize = 12 })
		end
		sheetRow(panel, 4, "Price", Items.priceText(item))
		sheetRow(panel, 5, "Your balance", Format.cash(sheet.balance))
		sheetRow(panel, 6, "After purchase", Format.cash(sheet.balance - item.price), true)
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
	shop.sheet = { itemId = item.id, stage = "confirm", balance = cash() }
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

local function productCard(parent: Instance, order: number, item: Items.ItemDef)
	local status, label = statusOf(item)
	local b = make("TextButton", {
		Name = item.id,
		LayoutOrder = order,
		BackgroundColor3 = C.White,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	}, { corner(14), padding(6, 6), list(4) })
	picture(b, item, UDim2.new(1, 0, 0, 100), { order = 1 })
	text({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 34),
		Text = item.name,
		TextColor3 = C.Navy,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = b,
	})
	local row = make("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = b,
	})
	text({
		Size = UDim2.fromScale(0.6, 1),
		Text = Items.priceText(item),
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local need = item.requires.level
	text({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.4, 1),
		Text = if need then `Lv {need}` else "",
		TextColor3 = if need and ctx.level() >= need then C.EmeraldDark else INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	-- A coming-soon note is too long for a card ("Coming with the Garage (level 5)"): the product
	-- screen shows it in full.
	pill(b, 4, if status == "ComingSoon" then "Coming soon" else label, status, 26)
	b.Activated:Connect(function()
		openProduct(item)
	end)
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

kitCard = function(parent: Instance, order: number, bundleId: string)
	local item = bundleItem(bundleId)
	if not item then
		return
	end
	local status: Status, label: string = "Owned", "✓ Owned"
	if not bundleOwned(bundleId) then
		status, label = statusOf(item)
	end
	local b = make("TextButton", {
		Name = bundleId,
		LayoutOrder = order,
		BackgroundColor3 = C.White,
		AutoButtonColor = false,
		Text = "",
		Parent = parent,
	}, { corner(14), padding(6, 6), list(4) })
	picture(b, item, UDim2.new(1, 0, 0, 100), { order = 1 })
	text({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 34),
		Text = item.name,
		TextColor3 = C.Navy,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = b,
	})
	local row = make("Frame", {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Parent = b,
	})
	text({
		Size = UDim2.fromScale(0.6, 1),
		Text = if status == "Owned" then "Kit" else Items.priceText(item),
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local need = item.requires.level
	text({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.4, 1),
		Text = if need then `Lv {need}` else "",
		TextColor3 = if need and ctx.level() >= need then C.EmeraldDark else INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	pill(b, 4, label, status, 26)
	b.Activated:Connect(function()
		if status == "Available" then
			askToBuyBundle(bundleId)
		elseif status == "Owned" then
			ctx.openApp("Garage")
		else
			ctx.showToast(bundleNote(bundleId) .. ". " .. label)
		end
	end)
end

local function categoryTabs(parent: Instance, order: number)
	local bar = make("ScrollingFrame", {
		Name = "Categories",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		Parent = parent,
	}, { list(6, true) })
	for i, category in Items.SHOP_CATEGORIES do
		local on = shop.category == category.id
		local count = #Items.shopList(category.id)
		local b = make("TextButton", {
			Name = category.id,
			LayoutOrder = i,
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = if on then C.Navy else C.White,
			AutoButtonColor = not on,
			Text = if count > 0 then `{category.name}  {count}` else category.name,
			TextColor3 = if on then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = bar,
		}, { corner(22), padding(14, 0) })
		b.Activated:Connect(function()
			if shop.category ~= category.id then
				shop.category = category.id
				ctx.renderApp()
			end
		end)
	end
	-- Phone Studio, last: the wallpapers and the icon packs
	local on = shop.category == PHONE_STUDIO
	local studio = make("TextButton", {
		Name = PHONE_STUDIO,
		LayoutOrder = #Items.SHOP_CATEGORIES + 1,
		Size = UDim2.fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = if on then C.Navy else C.White,
		AutoButtonColor = not on,
		Text = "Phone Studio",
		TextColor3 = if on then C.White else C.Navy,
		Font = Theme.Fonts.Bold,
		TextSize = 13,
		Parent = bar,
	}, { corner(22), padding(14, 0) })
	studio.Activated:Connect(function()
		if shop.category ~= PHONE_STUDIO then
			shop.category = PHONE_STUDIO :: any
			WallpaperApp.reset()
			IconPackApp.reset()
			ctx.renderApp()
		end
	end)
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

-- (Julie, 2026-12-20 and 2026-12-21) Phone Studio: its open tabs, full width (no bar for one), then
-- the tab's screen.
local function phoneStudio(body: Instance, order: number)
	local tabs = openTabs()
	local bar = make("Frame", {
		Name = "StudioTabs",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = C.White,
		Visible = #tabs > 1,
		Parent = body,
	}, { corner(24), padding(2), list(4, true) })
	for i, tab in tabs do
		local on = studioTab == tab.id
		local b = make("TextButton", {
			Name = tab.id,
			LayoutOrder = i,
			Size = UDim2.new(1 / #tabs, -2, 1, 0),
			BackgroundColor3 = if on then C.Navy else C.White,
			AutoButtonColor = not on,
			Text = tab.name,
			TextColor3 = if on then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			Parent = bar,
		}, { corner(22) })
		b.Activated:Connect(function()
			if studioTab ~= tab.id then
				studioTab = tab.id
				WallpaperApp.reset()
				IconPackApp.reset()
				ctx.renderApp()
				ctx.scrollTop()
			end
		end)
	end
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

local function balanceCard(parent: Instance, order: number)
	local f = make("Frame", {
		Name = "Balance",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 66),
		BackgroundColor3 = C.Navy,
		Parent = parent,
	}, { corner(14), padding(14, 10) })
	text({
		Size = UDim2.new(1, -90, 0, 16),
		Text = "Available cash",
		TextColor3 = C.Muted,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	text({
		Name = "Cash",
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, -90, 0, 30),
		Text = Format.cash(cash()),
		TextColor3 = C.White,
		Font = Theme.Fonts.Heavy,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(76, 28),
		BackgroundColor3 = C.Navy3,
		Parent = f,
	}, {
		corner(14),
		text({
			Size = UDim2.fromScale(1, 1),
			Text = `Level {ctx.level()}`,
			TextColor3 = C.White,
			TextSize = 13,
		}),
	})
end

local function catalog(body: Instance)
	balanceCard(body, 1)
	if shop.category == PHONE_STUDIO and studioOnPage() then
		-- one wallpaper large, or one pack's own page, each with its own Back
		if studioTab == "Wallpapers" then
			WallpaperApp.render(body, 2)
		else
			IconPackApp.render(body, 2)
		end
		return
	end
	categoryTabs(body, 2)
	if shop.category == PHONE_STUDIO then
		phoneStudio(body, 3)
		return
	end
	local items = Items.shopList(shop.category :: any)
	-- (Milestone 7.3) Threads pieces not made yet show as Coming soon after the ones on sale
	if shop.category == "Clothing" or shop.category == "Accessory" then
		for _, piece in Lifestyle.ITEMS do
			if piece.category == shop.category and not piece.listed and not piece.grant then
				table.insert(items, piece :: any)
			end
		end
	end
	if #items == 0 then
		local name = shop.category
		for _, c in Items.SHOP_CATEGORIES do
			if c.id == shop.category then
				name = c.name
			end
		end
		local f = stack(body, 3, 4)
		text({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 40),
			Text = CATEGORY_ICON[shop.category] or "🛍️",
			TextSize = 30,
			Parent = f,
		})
		line(
			f,
			2,
			`{name} is coming soon`,
			{ Font = Theme.Fonts.Heavy, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center }
		)
		line(
			f,
			3,
			"New things to buy arrive in later updates. Check back as Maplewood grows.",
			{ TextColor3 = INK_MUTED, TextXAlignment = Enum.TextXAlignment.Center }
		)
		return
	end
	local grid = make("Frame", {
		Name = "Products",
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	}, {
		make("UIGridLayout", {
			CellSize = UDim2.new(0.5, -5, 0, 204),
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, item in items do
		productCard(grid, i, item)
	end
	-- (Milestone 7A) the bike's delivery kit, after the bike and its two parts
	if shop.category == "Vehicle" then
		for i, bundle in Items.BUNDLES do
			kitCard(grid, #items + i, bundle.id)
		end
	end
	if shop.category == "Equipment" then
		line(
			body,
			4,
			"Standard Hartwell tools are free on every job, so you never have to buy anything to work.",
			{ TextColor3 = INK_MUTED, TextSize = 12 }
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
		{ TextColor3 = if covers then AMBER_INK else INK_MUTED, TextSize = 12 }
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
	local status, label = statusOf(item)
	local tier = Items.tier(item)
	if (item :: any).wear then
		ClothingLoader.prefetch(item) -- (F07.3) clothing: ready by the time Try on or Wear is tapped
	end
	picture(body, item, UDim2.new(1, 0, 0, 180), { order = 1 })

	local head = make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	}, { list(2) })
	line(head, 1, maker(item), {
		TextColor3 = if item.tier == 1 then INK_MUTED else rgb(tier.colors.primary),
		Font = Theme.Fonts.Heavy,
		TextSize = 12,
	})
	line(head, 2, item.name, { Font = Theme.Fonts.Heavy, TextSize = 22 })
	line(head, 3, item.description, { TextColor3 = INK_MUTED })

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
		TextColor3 = C.Navy,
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
		Text = if not need
			then ""
			elseif levelOk then `✓ Level {need}`
			else `🔒 Level {need}  (you're {ctx.level()})`,
		TextColor3 = if levelOk then C.EmeraldDark else INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = true,
		Parent = row,
	})
	if status == "Available" then
		bigButton(priceCard, 2, `Buy for {Items.priceText(item)}`, "primary", function()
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
					elseif using == 0 then "Not in use: you chose Standard tools."
					else `In use on {using} of {#item.jobs} jobs.`,
				{ TextColor3 = INK_MUTED }
			)
		end
		if isClothing(item) then
			local wear = (item :: any).wear
			local working = busyText(item.id) or busyText(wear)
			if working then
				bigButton(priceCard, 3, working, "disabled")
			elseif unfitHere(item) then
				-- (F07.3) still owned; it just can't go on this avatar's body (or would be hidden)
				bigButton(
					priceCard,
					3,
					if classicHere(item) then "Can't show on your avatar" else "Hidden by your own clothes",
					"disabled"
				)
			elseif isWorn(item) and not showing(item) then
				-- (Part R) saved, but not on the body: say so, and let them put it on again
				bigButton(priceCard, 3, "Put it on again", "primary", function()
					wardrobe("Wear", item.id, `Wearing the {item.name}`)
				end)
			elseif isWorn(item) then
				bigButton(priceCard, 3, "Take off", "outline", function()
					wardrobe("Remove", wear, `Took off the {item.name}`)
				end)
			else
				bigButton(priceCard, 3, "Wear", "primary", function()
					wardrobe("Wear", item.id, `Wearing the {item.name}`)
				end)
			end
			bigButton(priceCard, 4, "Open Wardrobe", "outline", function()
				invTab = "Wardrobe"
				ctx.openApp("Inventory")
			end)
		elseif isVehicle(item) or item.category == "VehicleAccessory" then
			bigButton(priceCard, 4, "Open the Garage", "outline", function()
				ctx.openApp("Garage")
			end)
		elseif isFurniture(item) then
			bigButton(priceCard, 4, "Arrange in Home", "outline", function()
				ctx.openApp("Home")
			end)
		else
			bigButton(priceCard, 4, "Manage in Inventory", "outline", function()
				ctx.openApp("Inventory")
			end)
		end
	else
		bigButton(priceCard, 2, label, "disabled")
	end

	-- Furniture: see it in your own home first (Milestone 7.2).
	if isFurniture(item) and item.model and ctx.previewHome and status ~= "Owned" then
		bigButton(priceCard, 5, "Preview in your home", "outline", function()
			ctx.previewHome(item.id)
		end)
	end
	-- Clothing: try it on first (Milestone 7.3). Not saved, gone after a minute.
	if isClothing(item) and unfitHere(item) then
		-- (F07.3) said before anyone pays; nothing to try on
		line(priceCard, 5, unfitMessage(item), { TextColor3 = INK_MUTED, TextSize = 12 })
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
	line(uses, 1, "USED ON", { TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 })
	if #item.jobs == 0 then
		line(
			uses,
			2,
			if item.category == "Vehicle"
				then "Getting around Maplewood"
				elseif isFurniture(item) then "Your home"
				elseif isClothing(item) then "Your look"
				else "Everyday use"
		)
	else
		for i, jobId in item.jobs do
			line(uses, i + 1, `• {jobName(jobId)}`, { Font = Theme.Fonts.Bold })
		end
	end

	local gains = stack(body, 5, 4)
	line(
		gains,
		1,
		if item.category == "Vehicle" then "WHAT IT WILL DO" else "WHAT IT DOES",
		{ TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 }
	)
	line(gains, 2, item.benefits.summary, { Font = Theme.Fonts.Bold })
	line(
		gains,
		3,
		if item.category == "Vehicle"
			then "Yours for good once bought. Ride, park and put it away from the Garage app."
			elseif
				isFurniture(item)
			then "For your home only: no effect on jobs. Yours for good, with no upkeep. Swap it any time in the Home app."
			elseif
				isClothing(item)
			then "For your look only: no effect on jobs, pay or speed. Yours for good. Everyone sees what you wear; change it any time in Inventory's Wardrobe."
			else "It works from your next job on. Switch between Standard and Pro any time in Inventory.",
		{ TextColor3 = INK_MUTED, TextSize = 12 }
	)
end

----------------------------------------------------------------------------------------------------
-- Inventory
----------------------------------------------------------------------------------------------------

local function choose(item: Items.ItemDef, pro: boolean, jobId: string?)
	if selecting then
		return
	end
	local standard = Items.standardFor(item.slot)
	local pick = if pro then item else standard
	if not pick then
		return
	end
	selecting = true
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("SelectItem"):InvokeServer(pick.id, jobId)
		end)
		selecting = false
		if ok and type(result) == "table" and result.ok == true then
			local where = if jobId then jobName(jobId) else "every job"
			ctx.showToast(if pro then `{item.name} on {where}` else `Standard tools on {where}`)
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

local function ownedCard(parent: Instance, order: number, item: Items.ItemDef)
	local f = stack(parent, order, 8)
	local head = make("Frame", {
		LayoutOrder = 1,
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
	hartwellBadge(badgeRow, item, true)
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
			TextColor3 = if using > 0 then C.EmeraldDark else INK_MUTED,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
		}
	)
	line(f, 2, `Used on {joinNames(jobNames(item))}.`, { TextColor3 = INK_MUTED, TextSize = 12 })

	line(f, 3, "EVERY JOB", { TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 })
	segmented(f, 4, inv.equipped[item.slot] == item.id, function(pro)
		choose(item, pro, nil)
	end)
	if #item.jobs > 1 then
		line(f, 5, "BY JOB", { TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 })
		for i, jobId in item.jobs do
			local row = make("Frame", {
				LayoutOrder = 5 + i,
				Size = UDim2.new(1, 0, 0, 52),
				BackgroundTransparency = 1,
				Parent = f,
			})
			text({
				Size = UDim2.new(1, -136, 1, 0),
				Text = jobName(jobId),
				TextColor3 = C.Navy,
				Font = Theme.Fonts.Bold,
				TextSize = 13,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})
			local switch = segmented(row, 0, inUse(item.slot, jobId) == item.id, function(pro)
				choose(item, pro, jobId)
			end, 132)
			switch.AnchorPoint = Vector2.new(1, 0.5)
			switch.Position = UDim2.fromScale(1, 0.5)
		end
	end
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
			TextColor3 = if missing then AMBER_INK elseif wearing or trying then C.EmeraldDark else INK_MUTED,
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
			{ TextColor3 = AMBER_INK, TextSize = 12 }
		)
	elseif otherItem and (status == "Owned" or status == "Available" or status == "Funds") then
		line(info, 3, `Replaces your {otherItem.name}`, { TextColor3 = INK_MUTED, TextSize = 12 })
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
	line(top, 1, "WEARING", { TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 })
	line(
		top,
		2,
		if #worn == 0 then "Your own avatar" else joinNames(worn),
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
		line(top, 3, "⚠ " .. table.concat(notes, " "), { TextColor3 = AMBER_INK, TextSize = 12 })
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
		{ TextColor3 = INK_MUTED, TextSize = 12 }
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
		line(f, 2, "Only for a minute, and it isn't saved.", { TextColor3 = INK_MUTED, TextSize = 12 })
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
				{ TextColor3 = INK_MUTED, TextSize = 12 }
			)
		end
	end
	line(
		body,
		200,
		"Clothing is for your look only: no effect on jobs, pay, XP or speed. Everyone sees what you wear.",
		{ TextColor3 = INK_MUTED, TextSize = 12 }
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
			{ TextColor3 = INK_MUTED, TextXAlignment = Enum.TextXAlignment.Center }
		)
		bigButton(f, 4, "Browse Shopping", "primary", function()
			ctx.openApp("Shopping")
		end)
	else
		ctx.sectionTitle(body, 1, `My equipment  ·  {#owned}`)
		for i, item in owned do
			ownedCard(body, i + 1, item)
		end
	end
	line(
		body,
		100,
		"Standard Hartwell tools are provided free on every job by the customer. You don't need to buy anything to work.",
		{ TextColor3 = INK_MUTED, TextSize = 12 }
	)
end

----------------------------------------------------------------------------------------------------
-- Connections to PhoneController
----------------------------------------------------------------------------------------------------

ShopApps.screens = {
	Shopping = function(body: Instance)
		if shop.view == "product" then
			product(body)
		else
			catalog(body)
		end
		drawSheet() -- redrawn with the rest (the cash may have changed), at the stage it's at
	end,
	Inventory = inventory,
}

-- Opens Inventory on its Wardrobe tab next time (the level-up card, Threads).
function ShopApps.showWardrobe()
	invTab = "Wardrobe"
end

-- The app was opened (or the phone went home): start Shopping at its catalog.
function ShopApps.reset()
	shop.view = "catalog"
	shop.itemId = nil
	closeSheet()
	studioTab = "Wallpapers" -- Phone Studio opens on its first tab
	WallpaperApp.reset()
	IconPackApp.reset()
end

-- The back button: true if it was handled here (product → catalog), false to go home.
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
ShopApps.picture = picture

function ShopApps.ownsItem(itemId: string): boolean
	local item = Items.get(itemId)
	return item ~= nil and owns(item)
end

-- The owned records as the server last sent them ({ [itemId]: { boughtAt, price } }), and whether
-- they have arrived yet.
function ShopApps.owned(): ({ [string]: { boughtAt: number?, price: number? } }, boolean)
	return inv.owned, inv.loaded
end

-- Call right after Shopping opens: show a category, or one product (and its Buy sheet if `buy`
-- and it can be bought now).
function ShopApps.show(category: string?, itemId: string?, withSheet: boolean?)
	local item = findItem(itemId)
	if item then
		shop.category = item.category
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
		card = ctx.card,
		sectionTitle = ctx.sectionTitle,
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
