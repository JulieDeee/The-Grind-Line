--!strict
-- Main Street's shops, built in Studio from the kit and saved in the place (Workspace.MainStreet):
-- Maple Market (grocery), Spoke & Pedal (bikes), Threads (clothing) and Hartwell Hardware (Hartwell
-- gear). They stand where the map's shop sites are (tools/build-map.luau "Shops": the plaza in
-- front, z -34 to -22, and a ShopId marker for each), and set the look for commercial buildings:
-- the Maplewood house style (lap siding, shingle roofs, the same trim) over a lit shop front.
--
-- Each shop has a working glass door, a lit sales floor and a counter with an invisible
-- "PurchasePoint" (attributes ShopId, Purpose) where buying will hook in.
--
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.MainStreet).build(); kit:Destroy()

local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)
local Home = require(script.Parent.Home)
local Scene = require(script.Parent.Scene)
local Lot = require(script.Parent.Lot)
local Market = require(script.Parent.Market)
local Storefront = require(script.Parent.Storefront)

local MainStreet = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

local FRONT_Z = -34 -- the shops' front walls (the plaza runs from here to the street)
local FLOOR = 0.8 -- plaza and shop floor height
local DEPTH = 30

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function font(family: string, weight: Enum.FontWeight): Font
	return Font.new(`rbxasset://fonts/families/{family}.json`, weight)
end

local function opening(kind: string, x: number, w: number, h: number): Home.Opening
	return { kind = kind, x = x, y = FLOOR, w = w, h = h }
end

export type Shop = {
	id: string,
	centerX: number,
	colors: Home.Colors,
	plan: Home.Plan,
	sign: Storefront.SignStyle,
	signAt: { x: number, y: number, w: number, h: number },
	floor: Color3,
	floorFinish: Build.Finish,
	ceiling: number,
	glow: boolean?, -- extra warm glow behind the display windows
	dress: (m: Model, f: CFrame, origin: CFrame, shop: Shop, house: Model) -> (),
}

-- Helpers for dressing, in the shop's front face frame (x across, z out of the wall, y from the
-- ground). Inside the shop z runs from -1 (front wall) to -(DEPTH - 1). `origin` is the Home frame.
local function place(
	m: Instance,
	name: string,
	f: CFrame,
	x: number,
	y: number,
	z: number,
	turn: number?,
	scale: number?
)
	return Scene.place(m, name, f * CFrame.new(x, y, z) * CFrame.Angles(0, turn or 0, 0), scale)
end

local CRATES = { "CrateApples", "CrateOranges", "CrateGreens", "CrateLemons" }

-- A two-tier wooden stand on the sidewalk, crates of produce along both tiers.
local function produceStand(m: Instance, f: CFrame, x0: number, x1: number, seed: number)
	local wood = { color = rgb(150, 104, 66), finish = F.Wood }
	box(m, "StandLow", f, V(x0, FLOOR, 1.5), V(x1, FLOOR + 0.8, 2.9), wood)
	box(m, "StandHigh", f, V(x0, FLOOR, 0.3), V(x1, FLOOR + 1.6, 1.5), wood)
	local n = math.max(2, math.floor((x1 - x0) / 2.2))
	for i = 0, n - 1 do
		local x = x0 + (x1 - x0) * (i + 0.5) / n
		place(m, CRATES[(i + seed) % #CRATES + 1], f, x, FLOOR + 0.8, 2.2, (i % 2) * math.pi)
		place(m, CRATES[(i + seed + 2) % #CRATES + 1], f, x, FLOOR + 1.6, 0.9, ((i + 1) % 2) * math.pi)
	end
end

-- A low display platform just inside a shop window.
local function platform(m: Instance, f: CFrame, x0: number, x1: number, h: number, color: Color3)
	box(
		m,
		"DisplayPlatform",
		f,
		V(x0, FLOOR, -4.4),
		V(x1, FLOOR + h, -1.4),
		{ color = color, finish = F.Wood }
	)
end

-- An A-frame chalkboard sign on the sidewalk.
local function chalkboard(m: Instance, f: CFrame, x: number, z: number, text: string)
	local s = Build.model(m, "Chalkboard")
	local wood = { color = rgb(120, 84, 54), finish = F.Wood }
	for _, side in { -1, 1 } do
		local cf = f
			* CFrame.new(x, FLOOR + 1.75, z + side * 0.45)
			* CFrame.Angles(side * math.rad(-14), 0, 0)
		box(s, "Leg", cf, V(-1.05, -1.75, -0.08), V(1.05, 1.75, 0.08), wood)
		local slate =
			box(s, "Slate", cf, V(-0.85, -1.25, 0.11 * side - 0.03), V(0.85, 1.45, 0.11 * side + 0.03), {
				color = rgb(38, 42, 40),
				finish = { material = Enum.Material.Slate },
			})
		if side == 1 then
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Back
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 60
			gui.LightInfluence = 0.8
			gui.Parent = slate
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.FontFace = font("PatrickHand", Enum.FontWeight.Regular)
			label.TextScaled = true
			label.Text = text
			label.TextColor3 = rgb(244, 240, 228)
			label.Parent = gui
			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0.08, 0)
			pad.PaddingBottom = UDim.new(0.08, 0)
			pad.PaddingLeft = UDim.new(0.1, 0)
			pad.PaddingRight = UDim.new(0.1, 0)
			pad.Parent = label
		end
	end
end

-- A row of inverted-U bike hoops on the sidewalk, each square to the wall.
local function bikeRack(m: Instance, f: CFrame, x0: number, count: number, z: number): Model
	local rack = Build.model(m, "BikeRack", { ShopId = "BikeShop" })
	local metal = { color = rgb(36, 40, 50), finish = F.Metal }
	for i = 0, count - 1 do
		local x = x0 + i * 3
		box(rack, "Post", f, V(x - 0.12, FLOOR, z - 0.12), V(x + 0.12, FLOOR + 2.8, z + 0.12), metal)
		box(rack, "Post", f, V(x - 0.12, FLOOR, z + 2.08), V(x + 0.12, FLOOR + 2.8, z + 2.32), metal)
		box(rack, "Bar", f, V(x - 0.12, FLOOR + 2.8, z - 0.12), V(x + 0.12, FLOOR + 3.04, z + 2.32), metal)
	end
	return rack
end

local MAPLE_GREEN = rgb(56, 92, 62)
local SAGE = rgb(150, 174, 128)
local CREAM = rgb(244, 236, 214)

-- Hartwell's colors (Config/Items tiers): Pro orange with black, the store's red siding.
local HARTWELL_ORANGE = rgb(240, 120, 24)
local HARTWELL_BLACK = rgb(30, 30, 32)
local BARN_RED = rgb(150, 58, 48)

-- Hartwell gear on show: placeholders for realistic props (Config/Props, sizes as generated) that
-- PropService fits when the server starts, the same meshes players work with.
local GEAR_SIZE = {
	Mower = V(2.067, 3, 3.569),
	WasherMachine = V(0.891, 2.4, 1),
	Blower = V(0.571, 1.4, 1.945),
	LeafBag = V(1.415, 1.943, 1.2),
	PaintCan = V(0.8, 1.014, 0.738),
	Bucket = V(1.4, 1.431, 1.02),
	WateringCan = V(0.8, 0.657, 0.392),
} :: { [string]: Vector3 }

-- One piece of gear standing at (x, y, z) in the face frame, its front (-Z as generated) turned by
-- `turn` from facing into the shop (turn pi faces the street).
local function gear(
	m: Instance,
	f: CFrame,
	name: string,
	scale: number,
	x: number,
	y: number,
	z: number,
	turn: number
)
	local size = GEAR_SIZE[name] * scale
	local p = Build.part(m, name, size, f * CFrame.new(x, y + size.Y / 2, z) * CFrame.Angles(0, turn, 0), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("Prop", name)
	return p
end

-- A row of gear along a shelf from x0 to x1 at height y, spaced `gap` apart.
local function gearRow(
	m: Instance,
	f: CFrame,
	name: string,
	scale: number,
	x0: number,
	x1: number,
	y: number,
	z: number,
	gap: number,
	turn: number
)
	local n = math.max(1, math.floor((x1 - x0) / gap))
	for i = 0, n - 1 do
		gear(m, f, name, scale, x0 + (x1 - x0) * (i + 0.5) / n, y, z, turn)
	end
end

local SHELF_METAL = { color = rgb(214, 216, 212), finish = F.Metal }
local PEGBOARD = { color = rgb(186, 150, 108), finish = F.Wood }

-- A double-sided shelving unit (a gondola) from x0 to x1, centered at z, with a pegboard spine and
-- three shelves each side. `stock[side][shelf]` is the gear on it (side 1 faces the street).
local function gondola(m: Instance, f: CFrame, x0: number, x1: number, z: number, stock: { { string } })
	local g = Build.model(m, "Gondola")
	local d = 1.3
	box(
		g,
		"Base",
		f,
		V(x0, FLOOR, z - d),
		V(x1, FLOOR + 0.5, z + d),
		{ color = HARTWELL_BLACK, finish = F.Metal }
	)
	box(g, "Spine", f, V(x0, FLOOR + 0.5, z - 0.08), V(x1, FLOOR + 5.8, z + 0.08), PEGBOARD)
	for _, x in { x0, x1 - 0.2 } do
		box(g, "Upright", f, V(x, FLOOR, z - d), V(x + 0.2, FLOOR + 5.9, z + d), SHELF_METAL)
	end
	box(g, "Header", f, V(x0, FLOOR + 5.8, z - 0.3), V(x1, FLOOR + 6.4, z + 0.3), { color = HARTWELL_ORANGE })
	local heights = { FLOOR + 0.5, FLOOR + 2.3, FLOOR + 4.1 }
	for side, shelves in stock do
		local s = if side == 1 then 1 else -1
		for i, name in shelves do
			local y = heights[i]
			if i > 1 then
				local a, b = z + s * 0.08, z + s * d
				box(
					g,
					"Shelf",
					f,
					V(x0 + 0.2, y - 0.12, math.min(a, b)),
					V(x1 - 0.2, y, math.max(a, b)),
					SHELF_METAL
				)
			end
			local scale = if name == "WateringCan" then 1.6 else 1
			local gap = if name == "PaintCan" then 1.4 else 2.0
			gearRow(
				g,
				f,
				name,
				scale,
				x0 + 0.4,
				x1 - 0.4,
				y,
				z + s * 0.7,
				gap,
				if side == 1 then math.pi else 0
			)
		end
	end
	return g
end

MainStreet.Shops = {
	{
		id = "Grocery",
		centerX = 49,
		colors = { siding = SAGE, trim = CREAM, accent = MAPLE_GREEN, roof = rgb(70, 72, 78) },
		plan = {
			hw = 23,
			hd = DEPTH / 2,
			floor0 = FLOOR,
			wallTop = 17,
			roof = { side = true, pitch = 34, eave = 1.2, rake = 1.0 },
			front = {
				opening("display", -13, 15.5, 10.4),
				opening("shopdoor", 0, 6.4, 10.4),
				opening("display", 13, 15.5, 10.4),
			},
			back = {},
			sides = {},
			dormers = { -11, 11 },
			inside = rgb(246, 240, 226),
		},
		sign = {
			text = "MAPLE MARKET",
			board = CREAM,
			frame = MAPLE_GREEN,
			ink = rgb(40, 74, 48),
			font = font("Merriweather", Enum.FontWeight.Bold),
		},
		signAt = { x = 0, y = 12.75, w = 27, h = 3.1 },
		glow = true,
		floor = rgb(232, 226, 212),
		floorFinish = { material = Enum.Material.Marble },
		ceiling = 12.4,
		dress = function(m, f, _origin, shop, _house)
			Storefront.stripedAwning(m, f, -21.4, 21.4, 12.2, 4.6, 2.3, { MAPLE_GREEN, CREAM })
			produceStand(m, f, -20.4, -5.8, 0)
			produceStand(m, f, 5.8, 20.4, 1)
			chalkboard(m, f, 4.6, 4.2, "FRESH\nPRODUCE\nDAILY")
			Storefront.planter(m, f * CFrame.new(-22.2, FLOOR, 1.5), 2.2, rgb(70, 74, 72))
			Storefront.planter(m, f * CFrame.new(22.2, FLOOR, 1.5), 2.2, rgb(70, 74, 72), "Hydrangea")
			-- inside: produce tables in the windows, two aisles, the till, and the departments
			local wood = { color = rgb(150, 104, 66), finish = F.Wood }
			for _, span in { { -19.6, -6.4 }, { 6.4, 19.6 } } do
				box(m, "ProduceTable", f, V(span[1], FLOOR, -4.6), V(span[2], FLOOR + 2.2, -2.0), wood)
				for i = 0, 4 do
					local x = span[1] + (span[2] - span[1]) * (i + 0.5) / 5
					place(m, CRATES[i % #CRATES + 1], f, x, FLOOR + 2.2, -3.3, math.pi * (i % 2), 0.9)
				end
			end
			-- the departments along the walls and the shop's signs (src/kit/Market.luau)
			Market.dress(m, f, {
				floor = FLOOR,
				board = MAPLE_GREEN,
				ink = CREAM,
				font = font("Merriweather", Enum.FontWeight.Bold),
			})
			for _, x in { -9.5, 9.5 } do
				place(m, "GroceryShelf", f, x, FLOOR, -15.6, math.pi)
				place(m, "GroceryShelf", f, x, FLOOR, -17.7, 0)
			end
			Storefront.counter(
				m,
				f * CFrame.new(-15.5, FLOOR, -9.5) * CFrame.Angles(0, -math.pi / 2, 0),
				7,
				MAPLE_GREEN,
				shop.id,
				"Checkout"
			)
		end,
	},
	{
		id = "BikeShop",
		centerX = 100,
		colors = {
			siding = rgb(152, 172, 192),
			trim = rgb(248, 248, 244),
			accent = rgb(32, 44, 74),
			roof = rgb(62, 64, 72),
		},
		plan = {
			hw = 18,
			hd = DEPTH / 2,
			floor0 = FLOOR,
			wallTop = 16,
			roof = { side = false, pitch = 32, eave = 1.0, rake = 1.2 },
			front = {
				opening("display", -4, 22, 10.2),
				opening("shopdoor", 11.5, 6.2, 10.2),
			},
			back = {},
			sides = {},
			frontVent = false,
			inside = rgb(242, 242, 238),
		},
		sign = {
			text = "SPOKE & PEDAL",
			board = rgb(36, 50, 82),
			frame = rgb(230, 124, 52),
			ink = rgb(246, 240, 226),
			font = font("Montserrat", Enum.FontWeight.ExtraBold),
		},
		signAt = { x = -3, y = 12.95, w = 18, h = 2.7 },
		glow = true, -- (playtest 2026-12-13) the shop looks lit and open
		floor = rgb(168, 128, 92),
		floorFinish = F.Hardwood,
		ceiling = 12.4,
		dress = function(m, f, _origin, shop, house)
			local c = shop.colors
			Storefront.canopy(m, f, -15.8, 7.8, 11.4, 3.2, c.accent, rgb(230, 124, 52))
			Storefront.portico(m, f, 11.5, 7.8, 12.5, 3.0, c)
			local roof = house:FindFirstChild("Roof")
			if roof then
				Storefront.gableWindow(m, roof, f, 18.2, 3.4, 4.2, c)
			end
			bikeRack(m, f, -13, 4, 4.2)
			place(m, "BikeSport", f, -10, FLOOR, 5.3)
			place(m, "Bicycle", f, 16.4, FLOOR, 3.4)
			Storefront.planter(m, f * CFrame.new(-17.2, FLOOR, 1.4), 1.8, rgb(178, 98, 62))
			-- inside: bikes in the window, more on the floor and on the back wall, the sales desk
			platform(m, f, -14.8, 6.8, 0.9, rgb(70, 74, 82))
			for i, x in { -10.5, -4, 2.5 } do
				place(m, if i == 2 then "Bicycle" else "BikeSport", f, x, FLOOR + 0.9, -2.9, math.pi / 2)
			end
			for i, x in { -12, -6, 0 } do
				place(m, if i % 2 == 0 then "Bicycle" else "BikeSport", f, x, FLOOR, -13, 0)
			end
			box(m, "SlatWall", f, V(-16.6, FLOOR + 2.5, -28.95), V(16.6, FLOOR + 10.5, -28.8), {
				color = rgb(196, 176, 150),
				finish = F.Wood,
			})
			for i, x in { -13, -6.5, 0, 6.5 } do
				place(m, if i % 2 == 0 then "BikeSport" else "Bicycle", f, x, FLOOR + 5.0, -28.2, math.pi / 2)
			end
			Storefront.counter(
				m,
				f * CFrame.new(10, FLOOR, -21) * CFrame.Angles(0, math.pi, 0),
				8,
				c.accent,
				shop.id,
				"BuyBike"
			)
		end,
	},
	{
		id = "Clothing",
		centerX = 148,
		colors = {
			siding = rgb(150, 124, 168),
			trim = rgb(244, 238, 226),
			accent = rgb(196, 126, 138),
			roof = rgb(68, 66, 76),
		},
		plan = {
			hw = 20,
			hd = DEPTH / 2,
			floor0 = FLOOR,
			wallTop = 16,
			roof = { side = true, pitch = 30, eave = 1.2, rake = 1.0 },
			front = {
				opening("shopdoor", -13, 6.4, 10.2),
				opening("display", 4, 24, 10.2),
			},
			back = {},
			sides = {},
			inside = rgb(248, 240, 236),
		},
		sign = {
			text = "THREADS",
			board = rgb(206, 132, 142),
			frame = rgb(244, 238, 226),
			ink = rgb(255, 255, 255),
			font = font("Montserrat", Enum.FontWeight.Bold),
		},
		signAt = { x = 0, y = 12.2, w = 18, h = 2.7 },
		glow = true,
		floor = rgb(196, 160, 124),
		floorFinish = F.Hardwood,
		ceiling = 12.4,
		dress = function(m, f, origin, shop, _house)
			local c = shop.colors
			local cross = Storefront.crossGable(m, origin, shop.plan, c, 7, 14, 40)
			Storefront.gableWindow(m, cross, f, 17.5, 2.6, 2.8, c)
			Storefront.stripedAwning(
				m,
				f,
				-17.4,
				17.4,
				11.75,
				4.4,
				2.2,
				{ rgb(222, 130, 140), rgb(248, 238, 228) }
			)
			place(m, "Bench", f, 4, FLOOR, 2.2, math.pi)
			Storefront.planter(m, f * CFrame.new(-18.4, FLOOR, 1.4), 1.8, rgb(238, 234, 226), "Hydrangea")
			Storefront.planter(m, f * CFrame.new(18.2, FLOOR, 1.4), 1.8, rgb(238, 234, 226))
			-- inside: mannequins and a rack in the window, racks on the floor, a mirror, the till
			platform(m, f, -7.4, 15.4, 0.7, rgb(236, 226, 218))
			place(m, "Mannequin", f, -3, FLOOR + 0.7, -2.9, math.pi)
			place(m, "ClothingRack", f, 4, FLOOR + 0.7, -3.0, math.pi)
			place(m, "Mannequin", f, 11, FLOOR + 0.7, -2.9, math.pi)
			-- (east of the walk from the door to the till: the racks used to stand in it, one
			-- right against the counter, 2026-12-12)
			for _, x in { -1, 7.5, 16 } do
				place(m, "ClothingRack", f, x, FLOOR, -13, math.pi)
				place(m, "ClothingRack", f, x, FLOOR, -19, 0)
			end
			box(
				m,
				"MirrorFrame",
				f,
				V(18.7, FLOOR + 0.5, -9.6),
				V(18.95, FLOOR + 7.5, -6.4),
				{ color = rgb(214, 170, 72), finish = F.Metal }
			)
			box(m, "Mirror", f, V(18.6, FLOOR + 0.8, -9.3), V(18.7, FLOOR + 7.2, -6.7), {
				color = rgb(220, 226, 230),
				finish = F.Glass,
				reflectance = 0.6,
			})
			Storefront.counter(
				m,
				f * CFrame.new(-10, FLOOR, -24) * CFrame.Angles(0, math.pi, 0),
				8,
				c.accent,
				shop.id,
				"Checkout"
			)
		end,
	},
	-- Hartwell Hardware (2026-12-11): Mr. Wilson's store, east of Threads, selling Hartwell gear.
	-- Inside: gear in the window, two aisles of shelving on the west side, mowers and pressure
	-- washers on a low stand in the middle, wall shelves at the back, the counter at the back right.
	{
		id = "Hardware",
		centerX = 198,
		colors = { siding = BARN_RED, trim = CREAM, accent = HARTWELL_BLACK, roof = rgb(58, 58, 62) },
		plan = {
			hw = 20,
			hd = DEPTH / 2,
			floor0 = FLOOR,
			wallTop = 16,
			roof = { side = true, pitch = 30, eave = 1.2, rake = 1.0 },
			front = {
				opening("display", -5, 24, 10.2),
				opening("shopdoor", 13, 6.4, 10.2),
			},
			back = {},
			sides = {},
			dormers = { -10, 10 },
			inside = rgb(240, 236, 226),
		},
		sign = {
			text = "HARTWELL HARDWARE",
			board = HARTWELL_BLACK,
			frame = HARTWELL_ORANGE,
			ink = rgb(250, 246, 238),
			font = font("Montserrat", Enum.FontWeight.ExtraBold),
		},
		signAt = { x = -5, y = 12.7, w = 22, h = 2.7 },
		glow = true, -- (playtest 2026-12-13) the shop looks lit and open
		floor = rgb(150, 150, 146),
		floorFinish = F.Concrete,
		ceiling = 12.4,
		dress = function(m, f, _origin, shop, _house)
			local c = shop.colors
			Storefront.canopy(m, f, -18.2, 8.2, 11.2, 3.4, HARTWELL_BLACK, HARTWELL_ORANGE)
			Storefront.portico(m, f, 13, 7.8, 12.5, 3.0, c)
			Storefront.planter(m, f * CFrame.new(-19.2, FLOOR, 1.4), 1.8, rgb(84, 88, 90), "Hydrangea")
			Storefront.planter(m, f * CFrame.new(18.8, FLOOR, 1.4), 1.8, rgb(84, 88, 90))
			-- out front, against the wall under the canopy: a mower, a pressure washer, leaf bags
			local out = Build.model(m, "SidewalkDisplay")
			box(out, "Pallet", f, V(-16.5, FLOOR, 0.4), V(-8.5, FLOOR + 0.45, 3.0), {
				color = rgb(170, 128, 84),
				finish = F.Wood,
			})
			gear(out, f, "Mower", 1, -14, FLOOR + 0.45, 1.7, math.pi / 2)
			gear(out, f, "WasherMachine", 1, -10.8, FLOOR + 0.45, 1.7, math.pi)
			gear(out, f, "LeafBag", 1, -9.4, FLOOR + 0.45, 1.3, math.pi)
			chalkboard(m, f, 3.5, 3.4, "HARTWELL\nPRO GEAR\nIN STOCK")
			-- inside: gear in the window
			platform(m, f, -16.5, 6.5, 0.9, rgb(70, 72, 76))
			local y = FLOOR + 0.9
			gear(m, f, "Mower", 1, -13.5, y, -2.9, math.pi / 2)
			gear(m, f, "WasherMachine", 1, -9, y, -2.9, math.pi)
			gear(m, f, "Blower", 1.4, -6, y, -2.9, math.pi / 2)
			gear(m, f, "LeafBag", 1, -2.5, y, -2.9, math.pi)
			gear(m, f, "Mower", 1, 2.5, y, -2.9, -math.pi / 2)
			-- two aisles of shelving on the west side
			gondola(m, f, -17, -4, -11.5, {
				{ "Bucket", "PaintCan", "WateringCan" },
				{ "LeafBag", "PaintCan", "Bucket" },
			})
			gondola(m, f, -17, -4, -18.5, {
				{ "Bucket", "WateringCan", "PaintCan" },
				{ "LeafBag", "Bucket", "PaintCan" },
			})
			-- mowers and pressure washers on a low stand in the middle
			box(m, "GearStand", f, V(-1, FLOOR, -16), V(5, FLOOR + 0.5, -9), {
				color = HARTWELL_BLACK,
				finish = F.Metal,
			})
			gear(m, f, "Mower", 1, 0.6, FLOOR + 0.5, -10.9, math.pi)
			gear(m, f, "Mower", 1, 3.4, FLOOR + 0.5, -10.9, math.pi)
			for _, x in { 0.4, 2, 3.6 } do
				gear(m, f, "WasherMachine", 1, x, FLOOR + 0.5, -14.4, math.pi)
			end
			-- wall shelves along the back, west of the counter, under a Hartwell sign
			local wall = Build.model(m, "WallShelves")
			box(wall, "Back", f, V(-18.8, FLOOR, -28.95), V(3, FLOOR + 7.4, -28.8), PEGBOARD)
			for _, x in { -18.8, -11.6, -4.4, 2.8 } do
				box(wall, "Upright", f, V(x, FLOOR, -28.8), V(x + 0.2, FLOOR + 7.4, -26.8), SHELF_METAL)
			end
			local rows = { "LeafBag", "Bucket", "PaintCan", "WateringCan" }
			for i, name in rows do
				local h = FLOOR + 0.2 + (i - 1) * 1.8
				box(wall, "Shelf", f, V(-18.6, h - 0.12, -28.8), V(2.8, h, -26.8), SHELF_METAL)
				local scale = if name == "WateringCan" then 1.6 else 1
				local gap = if name == "PaintCan" then 1.4 else 2.0
				gearRow(wall, f, name, scale, -18.2, 2.4, h, -27.8, gap, math.pi)
			end
			Storefront.sign(m, f * CFrame.new(0, 0, -28.8), -8, 8.8, 14, 2.2, {
				text = "HARTWELL",
				board = HARTWELL_ORANGE,
				frame = HARTWELL_BLACK,
				ink = HARTWELL_BLACK,
				font = font("Montserrat", Enum.FontWeight.ExtraBold),
			})
			Storefront.counter(
				m,
				f * CFrame.new(13.5, FLOOR, -22) * CFrame.Angles(0, math.pi, 0),
				7,
				HARTWELL_BLACK,
				shop.id,
				"Equipment"
			)
		end,
	},
} :: { Shop }

-- Builds one shop into `parent`.
function MainStreet.buildShop(parent: Instance, shop: Shop): Model
	local m = Build.model(parent, shop.id, { ShopId = shop.id })
	-- Home frame: the building's middle at the ground, front (-Z) facing the street (+Z).
	local origin = CFrame.new(shop.centerX, 0, FRONT_Z - shop.plan.hd) * CFrame.Angles(0, math.pi, 0)
	local house = Home.build(m, origin, shop.plan, shop.colors)
	house.Name = "Building"
	local f = Home.faceFrame(origin, V(0, 0, -shop.plan.hd), V(0, 0, -1))
	Storefront.solidFront(house, f, shop.plan)
	Storefront.interior(
		m,
		origin,
		shop.plan,
		{ floor = shop.floor, finish = shop.floorFinish, ceiling = shop.ceiling, bright = true }
	)
	local s = shop.signAt
	Storefront.sign(m, f, s.x, s.y, s.w, s.h, shop.sign)
	shop.dress(m, f, origin, shop, house)
	if shop.glow then
		Storefront.warmWindows(m)
	end
	m:SetAttribute("NoGrass", true)
	return m
end

-- The street in front of the shops (world frame): the plaza runs from the shop fronts (z -34) to
-- the sidewalk (z -22), and the sidewalk to the curb (z -14), from x 22 to 226.
local STREET = { x0 = 22, x1 = 226, back = -34, walk = -22, curb = -14 }

-- Planted strips in the gaps between shops (x from, x to). The gap between Maple Market and
-- Spoke & Pedal carries the path to the Community Center (x 73 to 79), so it is planted along the
-- path's east side only.
local GAP_BEDS = {
	{ x0 = 79.4, x1 = 81.6, tree = false },
	{ x0 = 118.6, x1 = 127.4, tree = true },
	-- a smaller tree here: the gap is narrow for its crown, which would reach into the store
	{ x0 = 168.6, x1 = 177.4, tree = true, treeScale = 0.42 }, -- Threads and Hartwell Hardware
}
local BED_BACK = -56

local function joints(m: Instance)
	local s = STREET
	local line = {
		color = rgb(128, 130, 134),
		finish = F.Concrete,
		collide = false,
		shadow = false,
	}
	local parts = {}
	local n = math.floor((s.x1 - s.x0) / 6 + 0.5)
	for i = 1, n - 1 do
		local x = s.x0 + (s.x1 - s.x0) * i / n
		table.insert(
			parts,
			box(
				nil,
				"Joint",
				CFrame.new(),
				V(x - 0.06, FLOOR, s.back + 0.05),
				V(x + 0.06, FLOOR + 0.015, s.curb - 0.3),
				line
			)
		)
	end
	for _, z in { (s.back + s.walk) / 2, s.walk, (s.walk + s.curb) / 2 } do
		table.insert(
			parts,
			box(
				nil,
				"Joint",
				CFrame.new(),
				V(s.x0 + 0.3, FLOOR, z - 0.06),
				V(s.x1, FLOOR + 0.015, z + 0.06),
				line
			)
		)
	end
	Build.merge(m, "Joints", parts)
end

local function lamp(m: Instance, x: number, z: number)
	local post = Scene.place(m, "StreetLamp", CFrame.new(x, FLOOR, z) * CFrame.Angles(0, math.pi / 2, 0))
	if not post then
		return
	end
	local bulb = Build.part(post, "Bulb", V(0.5, 0.5, 0.5), CFrame.new(x, FLOOR + 11.6, z), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 1.2
	light.Range = 22
	light.Shadows = false
	light.Parent = bulb
end

-- A mulch bed between two shops with a stone border, shrubs, flowers along the front and,
-- where there is room, a small flowering tree and a fence across the back.
local function gapBed(m: Instance, g: { x0: number, x1: number, tree: boolean, treeScale: number? })
	local bed = Build.model(m, "GapBed")
	local z0, z1 = BED_BACK, STREET.back - 0.4
	local e = 0.45
	box(bed, "Mulch", CFrame.new(), V(g.x0, 0, z0), V(g.x1, 0.85, z1), { color = P.Mulch, finish = F.Mulch })
	local stone = { color = rgb(198, 164, 124), finish = { material = Enum.Material.Cobblestone } }
	local edge = {
		box(nil, "Edging", CFrame.new(), V(g.x0 - e, 0, z1), V(g.x1 + e, 1.1, z1 + e), stone),
		box(nil, "Edging", CFrame.new(), V(g.x0 - e, 0, z0), V(g.x0, 1.1, z1), stone),
		box(nil, "Edging", CFrame.new(), V(g.x1, 0, z0), V(g.x1 + e, 1.1, z1), stone),
	}
	Build.merge(bed, "Border", edge, true)
	local cx = (g.x0 + g.x1) / 2
	local w = g.x1 - g.x0
	-- flowers along the front
	local kinds = { "Petunias", "Alyssum", "Geraniums", "Alyssum" }
	local count = math.max(2, math.floor(w / 1.3))
	for i = 0, count - 1 do
		local x = g.x0 + 0.6 + (w - 1.2) * i / math.max(1, count - 1)
		Scene.place(
			bed,
			kinds[i % #kinds + 1],
			CFrame.new(x, 0.8, z1 - 0.8) * CFrame.Angles(0, i * 1.3, 0),
			0.8
		)
	end
	if g.tree then
		Scene.place(bed, "Boxwood", CFrame.new(g.x0 + 1.4, 0.8, z1 - 2.6), 0.9)
		Scene.place(bed, "Hydrangea", CFrame.new(cx, 0.8, z1 - 3.0))
		Scene.place(bed, "Boxwood", CFrame.new(g.x1 - 1.4, 0.8, z1 - 2.6), 0.9)
		local tree = Scene.place(
			bed,
			"StoreDogwood",
			CFrame.new(cx, 0.8, -45) * CFrame.Angles(0, 2.1, 0),
			g.treeScale or 0.6,
			true -- by the street: a quarter smaller, not under 12 (Julie, 2026-12-26)
		)
		if tree then
			-- (playtest 2026-12-13, your approval) the canopy kept inside the gap, so no leaves
			-- show inside the shops either side; height and spot unchanged (the street runs along x)
			local half = w / 2 + 0.2
			local reach = 0
			for _, p in tree:GetDescendants() do
				if p:IsA("BasePart") and p.Name ~= "TrunkCollider" then
					reach = math.max(reach, math.abs(p.Position.X - cx) + p.ExtentsSize.X / 2)
				end
			end
			local f = math.min(1, half / math.max(reach, 1e-3))
			for _, p in tree:GetDescendants() do
				if p:IsA("BasePart") and p.Name ~= "TrunkCollider" then
					local x = p.Position.X
					if p.Name == "OuterLeaves" or p.Name == "Trunk" then
						p.Size = if math.abs(p.CFrame.RightVector.X) > 0.9
							then V(p.Size.X * f, p.Size.Y, p.Size.Z)
							else V(p.Size.X, p.Size.Y, p.Size.Z * f)
					end
					p.CFrame = CFrame.new(cx + (x - cx) * f - x, 0, 0) * p.CFrame
				end
			end
		end
		for _, z in { -50.5, -53.5 } do
			Scene.place(bed, "Boxwood", CFrame.new(g.x0 + 1.4, 0.8, z), 0.9)
			Scene.place(bed, "Boxwood", CFrame.new(g.x1 - 1.4, 0.8, z), 0.9)
		end
		Lot.fence(bed, CFrame.new(g.x0 - e, 0, z0 - 0.4), w + 2 * e, 5)
	else
		for z = z1 - 2.4, z0 + 1.5, -3.2 do
			Scene.place(bed, "Boxwood", CFrame.new(cx, 0.8, z) * CFrame.Angles(0, z, 0), 0.85)
		end
	end
	bed:SetAttribute("NoGrass", true)
end

-- Sidewalk dressing: expansion joints in the concrete, streetlights along the curb, a few planters
-- and the planted strips between the shops.
function MainStreet.street(root: Instance): Model
	local m = Build.model(root, "Street", { NoGrass = true })
	joints(m)
	-- lamps line up with the gaps between shops and the ends of the block, so none stands in front
	-- of a sign; the low planters go in front of each shop
	for _, x in { 24, 77, 123, 172, 222 } do
		lamp(m, x, STREET.curb - 1.6)
	end
	for _, x in { 49, 100, 148, 198 } do
		Storefront.planter(m, CFrame.new(x, FLOOR, STREET.curb - 1.8), 2.0, rgb(84, 88, 90), "Hydrangea")
	end
	for _, g in GAP_BEDS do
		gapBed(m, g)
	end
	return m
end
function MainStreet.build(): Model
	local old = Workspace:FindFirstChild("MainStreet")
	if old then
		old:Destroy()
	end
	local root = Build.model(Workspace, "MainStreet")
	for _, shop in MainStreet.Shops do
		MainStreet.buildShop(root, shop)
		task.wait()
	end
	MainStreet.street(root)
	return root
end

return MainStreet
