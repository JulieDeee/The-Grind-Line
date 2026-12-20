-- The phone's Garage app (Milestone 6.3; docs/gameplay/MILESTONE_6_PLAN.md): the player's vehicle
-- collection. A summary (how many vehicles, what they cost in all), then a card per vehicle with its
-- picture, name and kind, purchase price, top speed, where it is now (in the Garage, parked
-- outside, being ridden) and the buttons that fit: Ride, Retrieve, Dismount, Store. A button that
-- can't be used right now is greyed out with the reason underneath. Players with no vehicle yet get
-- a welcome screen pointing to Spoke & Pedal and the Shopping app's Vehicles.
--
-- Built for every kind of vehicle in Config/Vehicles (bicycles now; motorcycles, cars, pickups,
-- luxury and commercial vehicles later): nothing here is about the bicycle in particular.
--
-- (Levels 11–30, L4; docs/gameplay/PHONE_LEVEL_11_30_DATA.md) Department 03's fields word and
-- group it: `mount` words the buttons (a bicycle is ridden, a car or truck driven), `class` groups
-- the vehicles (Personal, Commercial) once a player owns more than personal ones, and a vehicle
-- with an approved level that isn't on sale yet shows as a locked card, with no price. Only what
-- players own (Vehicles.LIST) is read, never the test drives. With the bicycle alone, it's as before.
--
-- Nothing is decided here. Buttons send VehicleAction to the server (VehicleService), which checks
-- everything again; the vehicles' whereabouts and the reasons come from its view (GetVehicles,
-- VehicleUpdate). Ownership is the inventory the server sends (ShopApps).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Garage = require(ReplicatedStorage.Shared.Util.Garage)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local NavigationController = require(script.Parent.NavigationController)
local ShopApps = require(script.Parent.ShopApps)

local player = Players.LocalPlayer
local C = Theme.Colors

-- Teal: the Garage's own accent (the rest of the phone is emerald and navy).
local TEAL = Color3.fromRGB(15, 118, 110)
local TEAL_DARK = Color3.fromRGB(17, 94, 89)
local TEAL_LIGHT = Color3.fromRGB(204, 251, 241)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local LINE = Color3.fromRGB(226, 232, 240)
local AMBER_BG = Color3.fromRGB(255, 237, 213)
local AMBER_INK = Color3.fromRGB(194, 65, 12)
local TOUCH = 44 -- smallest touch target, in phone points
local REFRESH_SECONDS = 2 -- while the Garage is on screen, ask where things stand this often

local SHOP_NAME = "Spoke & Pedal"
local SHOP_POINT = { "MainStreet", "BikeShop", "Counter", "PurchasePoint" }

local STATUS_LOOK: { [Garage.Status]: { bg: Color3, ink: Color3, icon: string } } = {
	Riding = { bg = TEAL, ink = C.White, icon = "🚲" },
	Parked = { bg = TEAL_LIGHT, ink = TEAL_DARK, icon = "🅿️" },
	Stored = { bg = LINE, ink = INK_MUTED, icon = "🏠" },
}

local GarageApp = {}

local ctx: { [string]: any } = {}
local view: Garage.View = Garage.emptyView()
local viewLoaded = false
local sent = false -- an action is on its way (one at a time; the server answers with VehicleUpdate)

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

local function padding(px: number, py: number?)
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, py or px),
		PaddingBottom = UDim.new(0, py or px),
	})
end

local function list(gap: number, horizontal: boolean?)
	return make("UIListLayout", {
		Padding = UDim.new(0, gap),
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	})
end

local function line(parent: Instance, order: number, label: string, props: { [string]: any }?)
	local t = text({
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
	})
	for k, v in props or {} do
		(t :: any)[k] = v
	end
	return t
end

local function whiteCard(parent: Instance, order: number, gap: number?): Frame
	return make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = parent,
	}, { corner(14), padding(12, 12), list(gap or 6) })
end

type Style = "primary" | "outline" | "disabled"
local function button(parent: Instance, order: number, label: string, style: Style, onPress: (() -> ())?)
	local b = make("TextButton", {
		Name = label,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = if style == "primary" then TEAL elseif style == "outline" then C.White else LINE,
		AutoButtonColor = style ~= "disabled",
		Text = label,
		TextColor3 = if style == "primary"
			then C.White
			elseif style == "outline" then TEAL_DARK
			else INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 15,
		Parent = parent,
	}, { corner(12) })
	if style == "outline" then
		make("UIStroke", {
			Color = TEAL,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = b,
		})
	end
	if style ~= "disabled" and onPress then
		b.Activated:Connect(onPress)
	end
	return b
end

-- Two facts side by side: a small label over a strong value.
local function fact(parent: Instance, order: number, label: string, value: string)
	local f = make("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(0.5, -4, 0, 38),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent,
	}, { list(0) })
	text({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = string.upper(label),
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = value,
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 16,
		TextWrapped = true, -- (7B) wraps rather than being cut off
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
end

----------------------------------------------------------------------------------------------------
-- Talking to the server
----------------------------------------------------------------------------------------------------

local function known(id: string): boolean
	return Vehicles.get(id) ~= nil
end

-- Returns true if anything the screen shows changed (so the regular refresh redraws only then).
-- Where the parked vehicle is (the server's parkedAt), and how far away in 10-stud steps, so the
-- distance on screen stays about right without redrawing every refresh.
local parkedAt: Vector3? = nil
local function distanceStep(): number
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (parkedAt and root) then
		return -1
	end
	return math.floor((parkedAt - root.Position).Magnitude / 10)
end

local function setView(raw: unknown): boolean
	local before = Garage.signature(view)
	local stepBefore = distanceStep()
	local wasLoaded = viewLoaded
	view = Garage.cleanView(raw, known)
	local at = type(raw) == "table" and (raw :: any).parkedAt
	parkedAt = if typeof(at) == "Vector3" then at else nil
	viewLoaded = true
	sent = false
	return not wasLoaded or Garage.signature(view) ~= before or distanceStep() ~= stepBefore
end

local function fetch()
	task.spawn(function()
		local ok, raw = pcall(function()
			return Net.func("GetVehicles"):InvokeServer()
		end)
		if ok and raw ~= nil and setView(raw) then
			if ctx.appId() == "Garage" then
				ctx.renderApp()
			end
		end
	end)
end

local function act(action: Garage.ActionId, vehicleId: string)
	if sent then
		return
	end
	sent = true
	Net.event("VehicleAction"):FireServer(action, vehicleId)
	-- (the answer, VehicleUpdate, redraws; a message there shows as a toast on the HUD)
	task.delay(3, function()
		sent = false
	end)
	if action == "Ride" or action == "Bring" then
		task.delay(0.4, ctx.close) -- out of the way, so you see the bike arrive
	end
end

-- (Milestone 7A) Fit or remove a cargo accessory; the server checks it all and the Garage is
-- asked again.
local cargoBusy = false
local function cargoAct(action: "Fit" | "Remove", vehicleId: string, accessoryId: string)
	if cargoBusy then
		return
	end
	cargoBusy = true
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("CargoAction"):InvokeServer(action, vehicleId, accessoryId)
		end)
		cargoBusy = false
		if ok and type(result) == "table" and result.ok then
			ctx.showToast(if action == "Fit" then "Fitted" else "Taken off")
		else
			ctx.showToast(
				if ok and type(result) == "table" and result.message then result.message else "Try again"
			)
		end
		fetch()
	end)
end

----------------------------------------------------------------------------------------------------
-- Pieces of the screen
----------------------------------------------------------------------------------------------------

-- The teal summary at the top: how many vehicles and what they cost.
local function summary(parent: Instance, order: number, count: number, value: number)
	local f = make("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 92),
		BackgroundColor3 = TEAL,
		Parent = parent,
	}, {
		corner(16),
		padding(14, 12),
		make("UIGradient", {
			Color = ColorSequence.new(TEAL, TEAL_DARK),
			Rotation = 35,
		}),
	})
	text({
		Size = UDim2.new(1, 0, 0, 16),
		Text = "MY GARAGE",
		TextColor3 = TEAL_LIGHT,
		Font = Theme.Fonts.Heavy,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	local row = make("Frame", {
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		Parent = f,
	})
	local function stat(x: number, big: string, small: string)
		text({
			Position = UDim2.fromScale(x, 0),
			Size = UDim2.new(0.5, 0, 0, 28),
			Text = big,
			TextColor3 = C.White,
			Font = Theme.Fonts.Heavy,
			TextSize = 26,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		text({
			Position = UDim2.new(x, 0, 0, 28),
			Size = UDim2.new(0.5, 0, 0, 16),
			Text = small,
			TextColor3 = TEAL_LIGHT,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
	end
	stat(0, tostring(count), if count == 1 then "vehicle owned" else "vehicles owned")
	stat(0.5, Format.cash(value), "collection value")
end

-- A heading over a group of vehicles ("Commercial vehicles"), drawn like the phone's section titles.
local function heading(parent: Instance, order: number, title: string)
	text({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 18),
		Text = string.upper(title),
		TextColor3 = INK_MUTED,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

local function statusPill(parent: Instance, order: number, status: Garage.Status, vehicle: Vehicles.Vehicle)
	local look = STATUS_LOOK[status]
	local icon = if status == "Riding" then Garage.icon(vehicle.kind) else look.icon
	local pill = make("Frame", {
		Name = "Status",
		LayoutOrder = order,
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = look.bg,
		Parent = parent,
	}, { corner(13), padding(10, 0) })
	text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = `{icon}  {Garage.statusText(status, Garage.mountOf(vehicle))}`,
		TextColor3 = look.ink,
		Font = Theme.Fonts.Bold,
		TextSize = 13,
		Parent = pill,
	})
end

local function vehicleCard(parent: Instance, order: number, vehicle: Vehicles.Vehicle, record)
	local item = Items.get(vehicle.id)
	if not item then
		return
	end
	local f = whiteCard(parent, order, 8)
	f.Name = vehicle.id
	ShopApps.picture(f, item, UDim2.new(1, 0, 0, 150), { order = 1 })
	line(f, 2, item.name, { Font = Theme.Fonts.Heavy, TextSize = 19 })
	line(f, 3, `{Vehicles.KIND_NAME[vehicle.kind] or vehicle.kind} · {item.brand}`, {
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})
	local status = Garage.status(view, vehicle.id)
	local mount = Garage.mountOf(vehicle)
	local words = Garage.words(mount)
	local noun = Garage.noun(vehicle.kind)
	statusPill(f, 4, status, vehicle)

	local facts = make("Frame", {
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
	}, { list(8, true) })
	facts.Parent = f
	fact(facts, 1, "Purchase price", Format.cash(Garage.paid(record, item)))
	fact(facts, 2, "Top speed", `{vehicle.speed} studs/s`)
	line(f, 6, Garage.paceText(vehicle.speed, Fitness.DEFAULT_SPEED), {
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})

	-- The buttons that fit where it is now: the main one full width, the rest side by side.
	local actions = Garage.actions(view, vehicle.id, mount)
	local main = actions[1]
	if main then
		button(f, 7, main.label, if main.enabled then "primary" else "disabled", function()
			act(main.id, vehicle.id)
		end)
	end
	if #actions > 1 then
		local row = make("Frame", {
			LayoutOrder = 8,
			Size = UDim2.new(1, 0, 0, TOUCH),
			BackgroundTransparency = 1,
			Parent = f,
		}, { list(8, true) })
		local others = #actions - 1
		for i = 2, #actions do
			local a = actions[i]
			local b = button(row, i, a.label, if a.enabled then "outline" else "disabled", function()
				act(a.id, vehicle.id)
			end)
			b.Size = UDim2.new(1 / others, -8 * (others - 1) / others, 1, 0)
		end
	end
	local why = Garage.reason(actions)
	if why then
		local note = make("Frame", {
			Name = "Why",
			LayoutOrder = 9,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = AMBER_BG,
			Parent = f,
		}, { corner(10), padding(10, 8) })
		line(note, 1, `ⓘ  {why}`, { TextColor3 = AMBER_INK, Font = Theme.Fonts.Bold, TextSize = 12 })
	end
	if status == "Stored" and (main and main.enabled) then
		line(
			f,
			10,
			`{words.rideHere} brings it out beside you, outdoors.`,
			{ TextColor3 = INK_MUTED, TextSize = 12 }
		)
	end
	-- (Milestone 7A) Cargo: what it carries, and each accessory that fits it.
	local cargo = view.cargo and view.cargo[vehicle.id]
	if cargo then
		local box = make("Frame", {
			Name = "Cargo",
			LayoutOrder = 20,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(244, 247, 247),
			Parent = f,
		}, { corner(10), padding(10, 10), list(6) })
		line(box, 1, "CARGO", { TextColor3 = INK_MUTED, Font = Theme.Fonts.Bold, TextSize = 12 })
		line(box, 2, Garage.cargoText(cargo), { Font = Theme.Fonts.Heavy, TextSize = 15 })
		for i, a in cargo.accessories do
			local row = make("Frame", {
				LayoutOrder = 2 + i,
				Size = UDim2.new(1, 0, 0, TOUCH),
				BackgroundTransparency = 1,
				Parent = box,
			})
			text({
				Size = UDim2.new(0.6, -6, 1, 0),
				Text = `{a.name}\n{if a.fitted then "Fitted" elseif a.owned then "Owned" else "Not owned"} · {a.units} packages`,
				TextColor3 = C.Navy,
				Font = Theme.Fonts.Bold,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})
			local label, style, press
			if not a.owned then
				label, style, press = "Shop", "outline", function()
					ctx.openShop("Vehicle")
				end
			elseif cargo.locked then
				label, style = if a.fitted then "Remove" else "Fit", "disabled"
			elseif a.fitted then
				label, style, press =
					"Remove", "outline", function()
						cargoAct("Remove", vehicle.id, a.id)
					end
			else
				label, style, press =
					"Fit", "primary", function()
						cargoAct("Fit", vehicle.id, a.id)
					end
			end
			local b = button(row, 1, label, style, press)
			b.AnchorPoint = Vector2.new(1, 0)
			b.Position = UDim2.fromScale(1, 0)
			b.Size = UDim2.fromScale(0.4, 1)
		end
		if cargo.locked then
			line(
				box,
				10,
				`ⓘ  {cargo.locked}`,
				{ TextColor3 = AMBER_INK, Font = Theme.Fonts.Bold, TextSize = 12 }
			)
		end
	end
	-- Parked: how far, and directions back to it when it's out of reach.
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local at = parkedAt
	if status == "Parked" and at and root then
		local far = (at - root.Position).Magnitude > Vehicles.PARK.reach
		line(
			f,
			11,
			if far
				then `Parked {Format.distance((at - root.Position).Magnitude)} away`
				else "Parked beside you",
			{
				TextColor3 = INK_MUTED,
				Font = Theme.Fonts.Bold,
				TextSize = 12,
			}
		)
		local name = `Your {noun}`
		if far and NavigationController.directionsTo() == name then
			button(f, 12, "Stop directions", "outline", function()
				NavigationController.setDirections(nil)
				ctx.showToast("Directions off")
				ctx.renderApp()
			end)
		elseif far then
			button(f, 12, `📍  Directions to your {noun}`, "outline", function()
				NavigationController.setDirections(at, name, Vehicles.PARK.reach)
				ctx.showToast(`Follow the gold trail to your {noun}`)
				task.delay(0.6, ctx.close)
			end)
		end
	end
end

-- Where to get more: the Shopping app's Vehicles, and the shop itself.
local function shopCard(parent: Instance, order: number, first: boolean)
	local f = whiteCard(parent, order, 6)
	line(f, 1, if first then "Get your first vehicle" else "More vehicles", {
		Font = Theme.Fonts.Heavy,
		TextSize = 15,
	})
	line(
		f,
		2,
		`Buy in the Shopping app or at the counter in {SHOP_NAME} on Main St. More kinds of vehicles are on the way.`,
		{ TextColor3 = INK_MUTED, TextSize = 12 }
	)
	button(f, 3, "Browse vehicles", if first then "primary" else "outline", function()
		ctx.openShop("Vehicle")
	end)
	local point = Workspace:FindFirstChild(SHOP_POINT[1])
	for i = 2, #SHOP_POINT do
		point = point and point:FindFirstChild(SHOP_POINT[i])
	end
	if point and point:IsA("BasePart") then
		local name = SHOP_NAME
		if NavigationController.directionsTo() == name then
			button(f, 4, "Stop directions", "outline", function()
				NavigationController.setDirections(nil)
				ctx.showToast("Directions off")
				ctx.renderApp()
			end)
		else
			button(f, 4, `📍  Directions to {SHOP_NAME}`, "outline", function()
				NavigationController.setDirections(point.Position, name, 8)
				ctx.showToast(`Follow the gold trail to {SHOP_NAME}`)
				task.delay(0.6, ctx.close)
			end)
		end
	end
end

-- No vehicle yet: a welcome, what a bike does, and what it costs against your cash.
local function welcome(parent: Instance)
	local f = whiteCard(parent, 1, 6)
	local badge = make("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 76),
		BackgroundTransparency = 1,
		Parent = f,
	})
	local circle = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(72, 72),
		BackgroundColor3 = TEAL_LIGHT,
		Parent = badge,
	}, { corner(36) })
	text({ Size = UDim2.fromScale(1, 1), Text = "🚲", TextSize = 38, Parent = circle })
	line(f, 2, "Welcome to your Garage", {
		Font = Theme.Fonts.Heavy,
		TextSize = 19,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	line(
		f,
		3,
		"It's empty for now. Vehicles you buy live here for good: ride them, park them and put them away from this screen.",
		{ TextColor3 = INK_MUTED, TextXAlignment = Enum.TextXAlignment.Center }
	)
	-- The first vehicle on sale, with its price against your cash.
	for _, vehicle in Vehicles.LIST do
		local item = Items.get(vehicle.id)
		if not (item and item.available) then
			continue
		end
		local offer = make("Frame", {
			LayoutOrder = 4,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.OffWhite,
			Parent = f,
		}, { corner(12), padding(10, 10), list(3) })
		line(offer, 1, `{item.name} · {Items.priceText(item)}`, { Font = Theme.Fonts.Heavy, TextSize = 15 })
		line(offer, 2, Garage.speedText(vehicle.speed, Fitness.DEFAULT_SPEED), {
			TextColor3 = INK_MUTED,
			TextSize = 12,
		})
		local cash = tonumber(player:GetAttribute("Cash")) or 0
		local need = item.requires.level
		local levelOk = not need or ctx.level() >= need
		line(
			offer,
			3,
			if not levelOk
				then `🔒 Level {need}`
				elseif cash >= item.price then "✓ You can afford it"
				else `{Format.cash(item.price - cash)} more to go`,
			{
				TextColor3 = if levelOk and cash >= item.price then C.EmeraldDark else AMBER_INK,
				Font = Theme.Fonts.Bold,
				TextSize = 12,
			}
		)
		break
	end
end

-- (L4) A vehicle with an approved level that isn't on sale yet: its name, its kind and the level,
-- with no price, picture or button.
local function upcomingCard(parent: Instance, order: number, u: Garage.Upcoming)
	local f = whiteCard(parent, order, 4)
	f.Name = `Coming{u.id}`
	line(f, 1, `{Garage.icon(u.kind)}  {u.name}`, { Font = Theme.Fonts.Heavy, TextSize = 15 })
	line(
		f,
		2,
		Vehicles.KIND_NAME[u.kind :: Vehicles.Kind] or u.kind,
		{ TextColor3 = INK_MUTED, TextSize = 12 }
	)
	local pill = make("Frame", {
		Name = "Lock",
		LayoutOrder = 3,
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = LINE,
		Parent = f,
	}, { corner(13), padding(10, 0) })
	text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = Garage.upcomingText(u),
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 13,
		Parent = pill,
	})
end

-- (L4) The coming vehicles, after the player's own; nothing while there are none.
local function upcoming(body: Instance, order: number, owned: { [string]: any })
	local coming = Garage.upcoming(Vehicles.LIST, Items.get :: any, owned, ctx.level())
	if #coming == 0 then
		return
	end
	heading(body, order, "Coming later")
	for i, u in coming do
		upcomingCard(body, order + i, u)
	end
end

local function garage(body: Instance)
	local owned, loaded = ShopApps.owned()
	if not loaded then
		ctx.card(body, 1, "Opening the Garage…", nil)
		return
	end
	local c = Garage.collection(Vehicles.LIST, Items.get :: any, owned)
	if c.count == 0 then
		welcome(body)
		shopCard(body, 2, true)
		upcoming(body, 200, owned)
		return
	end
	summary(body, 1, c.count, c.value)
	if not viewLoaded then
		ctx.card(body, 2, "Checking where your vehicles are…", nil)
	end
	-- (L4) by class; one group without a heading while every vehicle is personal
	local order = 2
	local groups = Garage.groups(c.ids, function(id: string): string?
		local v = Vehicles.get(id)
		return v and v.class
	end)
	for _, group in groups do
		if group.heading then
			order += 1
			heading(body, order, group.heading)
		end
		for _, id in group.ids do
			local vehicle = Vehicles.get(id)
			if vehicle then
				order += 1
				vehicleCard(body, order, vehicle, owned[id])
			end
		end
	end
	shopCard(body, 100, false)
	upcoming(body, 200, owned)
end

----------------------------------------------------------------------------------------------------
-- Connections to PhoneController
----------------------------------------------------------------------------------------------------

GarageApp.screens = {
	Garage = garage,
}

-- The Garage was opened: ask where things stand now.
function GarageApp.reset()
	fetch()
end

-- VehicleUpdate from the server. True if the Garage should be redrawn.
function GarageApp.setView(raw: unknown): boolean
	return setView(raw)
end

-- A purchase (or anything else) changed what's owned: ask again where things stand.
function GarageApp.refresh()
	fetch()
end

function GarageApp.init(context: { [string]: any })
	ctx = context
	-- While the Garage is on screen, keep its statuses and reasons current (you may walk indoors,
	-- take a job, or the bike may be sent back).
	task.spawn(function()
		while true do
			task.wait(REFRESH_SECONDS)
			if ctx.appId() == "Garage" and ctx.isOpen() then
				fetch()
			end
		end
	end)
end

return GarageApp
