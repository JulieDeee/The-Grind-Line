--!strict
-- Maple Market's sales floor (src/kit/MainStreet.luau dresses the shop and calls Market.dress):
-- real departments with their own fixtures and products, and signs so the shop reads as a market.
--
--   * Back wall: a dairy case (open, lit, milk jugs, cartons, yogurt and cheese), the bakery
--     (wooden racks of loaves, rolls and a basket of baguettes) and a drinks cooler (glass doors,
--     rows of bottles).
--   * Left wall: canned goods. Right wall: cereal and snacks.
--   * Hanging signs over the two aisles and the produce tables, and a department sign over each
--     fixture.
--
-- Everything is built in the shop's face frame `f` (x across, y up from the ground, z out of the
-- front wall toward the street; the sales floor runs from z -1 to -29 and x -22 to 22). The
-- fixtures are solid; the products are walk-through and cast no shadows (there are a lot of them).

local Build = require(script.Parent.Build)

local Market = {}

local V = Vector3.new
local box = Build.box

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

export type Style = { floor: number, board: Color3, ink: Color3, font: Font }

local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2) -- a Cylinder part's axis is its X: stand it up
local STEEL = { color = rgb(196, 198, 200), finish = Build.Finish.Metal }
local SHELF_WHITE = { color = rgb(236, 236, 232), finish = Build.Finish.Paint }
local WOOD = { color = rgb(184, 138, 92), finish = Build.Finish.Wood }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Paint }

-- A product: walk-through, no shadow.
local function item(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	shape: Enum.PartType?,
	extra: { transparency: number?, reflectance: number?, material: Enum.Material? }?
): BasePart
	local e = extra or {}
	return Build.part(parent, name, size, cf, {
		color = color,
		finish = { material = e.material or Enum.Material.SmoothPlastic },
		collide = false,
		shadow = false,
		shape = shape,
		transparency = e.transparency,
		reflectance = e.reflectance,
	})
end

-- Runs of the same product side by side, `run` at a time, then the next brand.
local function brands(rng: Random, palette: { Color3 }, count: number, run: number): { Color3 }
	local out = {}
	local color = palette[rng:NextInteger(1, #palette)]
	for i = 1, count do
		if (i - 1) % run == 0 then
			color = palette[rng:NextInteger(1, #palette)]
		end
		out[i] = color
	end
	return out
end

-- A sign board with text on the side facing +Z of `cf` (and on its back too if `twoSided`).
local function signBoard(
	parent: Instance,
	cf: CFrame,
	w: number,
	h: number,
	text: string,
	s: Style,
	twoSided: boolean?
)
	local board = Build.part(parent, "SignBoard", V(w, h, 0.2), cf, { color = s.board, collide = false })
	for _, face in if twoSided then { Enum.NormalId.Back, Enum.NormalId.Front } else { Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0.6
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.FontFace = s.font
		label.TextScaled = true
		label.Text = text
		label.TextColor3 = s.ink
		label.Parent = gui
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.14, 0)
		pad.PaddingBottom = UDim.new(0.12, 0)
		pad.PaddingLeft = UDim.new(0.05, 0)
		pad.PaddingRight = UDim.new(0.05, 0)
		pad.Parent = label
	end
	-- a thin trim round the edge
	local t = 0.08
	for _, r in
		{
			{ V(-w / 2 - t, -h / 2 - t, -0.12), V(w / 2 + t, -h / 2, 0.12) },
			{ V(-w / 2 - t, h / 2, -0.12), V(w / 2 + t, h / 2 + t, 0.12) },
			{ V(-w / 2 - t, -h / 2, -0.12), V(-w / 2, h / 2, 0.12) },
			{ V(w / 2, -h / 2, -0.12), V(w / 2 + t, h / 2, 0.12) },
		}
	do
		box(parent, "SignTrim", cf, r[1], r[2], { color = s.ink, collide = false, shadow = false })
	end
	return board
end

-- A sign hanging from the ceiling on two rods, readable from both sides (faces +Z and -Z of `f`).
local function hangingSign(m: Instance, f: CFrame, x: number, z: number, w: number, text: string, s: Style)
	local sign = Build.model(m, "HangingSign")
	local y = 9.6
	local h = 1.3
	signBoard(sign, f * CFrame.new(x, y, z), w, h, text, s, true)
	for _, dx in { -w / 2 + 0.4, w / 2 - 0.4 } do
		box(sign, "Rod", f, V(x + dx - 0.04, y + h / 2, z - 0.04), V(x + dx + 0.04, 12.4, z + 0.04), {
			color = rgb(60, 60, 64),
			finish = Build.Finish.Metal,
			collide = false,
			shadow = false,
		})
	end
end

-- Open shelving against a wall, in its own frame `g` (back at z 0, front at z `depth`, x from -w/2
-- to w/2, y from the floor). Returns the shelves' top heights (the lowest is the base deck).
local function shelving(
	m: Instance,
	g: CFrame,
	w: number,
	depth: number,
	height: number,
	levels: number,
	finish: Build.Props
): { number }
	box(m, "ShelfBack", g, V(-w / 2, 0, 0), V(w / 2, height, 0.15), finish)
	box(m, "ShelfBase", g, V(-w / 2, 0, 0), V(w / 2, 0.5, depth), finish)
	for _, sx in { -1, 1 } do
		box(m, "ShelfEnd", g, V(sx * w / 2 - 0.08, 0, 0), V(sx * w / 2 + 0.08, height, depth), finish)
	end
	local tops = { 0.5 }
	for i = 1, levels - 1 do
		local y = 0.5 + i * (height - 0.9) / levels
		box(m, "Shelf", g, V(-w / 2, y - 0.1, 0), V(w / 2, y, depth), finish)
		table.insert(tops, y)
	end
	return tops
end

-- Products along a shelf at height `y`, `pitch` apart, set `z` out from the back: `make` builds
-- one at the local position given (its base on the shelf).
local function row(
	g: CFrame,
	w: number,
	pitch: number,
	y: number,
	z: number,
	make: (at: CFrame, i: number) -> ()
)
	local n = math.floor((w - 0.4) / pitch)
	local x0 = -(n - 1) * pitch / 2
	for i = 1, n do
		make(g * CFrame.new(x0 + (i - 1) * pitch, y, z), i)
	end
end

----------------------------------------------------------------------------------------------------
-- Departments
----------------------------------------------------------------------------------------------------

local CAN_LABELS = {
	rgb(196, 40, 36), -- tomato soup
	rgb(36, 112, 56), -- green beans
	rgb(232, 196, 52), -- sweet corn
	rgb(32, 72, 148), -- tuna
	rgb(240, 236, 224), -- chicken noodle
	rgb(152, 52, 40), -- chili
	rgb(236, 140, 36), -- peaches
}

local function cannedGoods(m: Instance, g: CFrame, w: number, rng: Random)
	local unit = Build.model(m, "CannedGoods")
	local products = Build.model(unit, "Products")
	local tops = shelving(unit, g, w, 1.8, 6.4, 5, STEEL)
	for _, y in tops do
		local labels = brands(rng, CAN_LABELS, 40, 6)
		for _, z in { 0.55, 1.25 } do
			row(g, w, 0.58, y, z, function(at, i)
				local tall = 0.62
				item(
					products,
					"Can",
					V(tall, 0.5, 0.5),
					at * CFrame.new(0, tall / 2, 0) * UPRIGHT,
					labels[i],
					Enum.PartType.Cylinder
				)
			end)
		end
	end
end

local BOX_COLORS = {
	rgb(220, 60, 44), -- corn flakes red
	rgb(242, 196, 48), -- honey oats
	rgb(64, 120, 196), -- bran
	rgb(120, 70, 150), -- berry
	rgb(236, 232, 220), -- rice crisps
	rgb(48, 140, 92), -- granola
}
local BAG_COLORS = {
	rgb(236, 200, 40), -- plain chips
	rgb(40, 96, 190), -- salt and vinegar
	rgb(214, 54, 40), -- barbecue
	rgb(46, 150, 70), -- sour cream
	rgb(236, 120, 30), -- cheese puffs
}

local function cerealAndSnacks(m: Instance, g: CFrame, w: number, rng: Random)
	local unit = Build.model(m, "CerealAndSnacks")
	local products = Build.model(unit, "Products")
	local tops = shelving(unit, g, w, 1.8, 6.6, 4, SHELF_WHITE)
	for level, y in tops do
		if level <= 2 then
			-- cereal boxes, faces out
			local colors = brands(rng, BOX_COLORS, 30, 4)
			row(g, w, 0.85, y, 1.0, function(at, i)
				local h = 1.15 + (i % 2) * 0.05
				item(products, "CerealBox", V(0.78, h, 0.32), at * CFrame.new(0, h / 2, 0.4), colors[i])
				item(
					products,
					"BoxLabel",
					V(0.5, 0.4, 0.02),
					at * CFrame.new(0, h * 0.58, 0.57),
					rgb(248, 244, 232)
				)
				item(products, "CerealBox", V(0.78, h, 0.32), at * CFrame.new(0, h / 2, -0.1), colors[i])
			end)
		else
			-- chip bags, leaning back a little
			local colors = brands(rng, BAG_COLORS, 30, 3)
			row(g, w, 0.9, y, 1.0, function(at, i)
				item(
					products,
					"ChipBag",
					V(0.8, 1.05, 0.34),
					at * CFrame.new(0, 0.52, 0.2) * CFrame.Angles(-0.12, 0, 0),
					colors[i],
					nil,
					{ reflectance = 0.12 }
				)
			end)
		end
	end
end

-- The dairy case: an open refrigerated case with a lit canopy, a dark lining and four shelves.
local function dairy(m: Instance, g: CFrame, w: number, rng: Random)
	local unit = Build.model(m, "DairyCase")
	local products = Build.model(unit, "Products")
	local white = { color = rgb(240, 240, 236), finish = Build.Finish.Paint }
	local h, d = 7.4, 2.8
	box(unit, "CaseBack", g, V(-w / 2, 0, 0), V(w / 2, h, 0.3), DARK)
	box(unit, "CaseBase", g, V(-w / 2, 0, 0), V(w / 2, 1.2, d), white)
	box(unit, "Bumper", g, V(-w / 2, 1.0, d), V(w / 2, 1.3, d + 0.15), STEEL)
	for _, sx in { -1, 1 } do
		box(unit, "CaseEnd", g, V(sx * w / 2 - 0.15, 0, 0), V(sx * w / 2 + 0.15, h, d), white)
	end
	local canopy = box(unit, "Canopy", g, V(-w / 2, h - 0.6, 0), V(w / 2, h, d - 0.6), white)
	local light = Instance.new("SurfaceLight")
	light.Face = Enum.NormalId.Bottom
	light.Brightness = 1.2
	light.Range = 8
	light.Color = rgb(226, 238, 255)
	light.Parent = canopy
	box(unit, "LightStrip", g, V(-w / 2 + 0.3, h - 0.65, d - 0.9), V(w / 2 - 0.3, h - 0.6, d - 0.7), {
		color = rgb(240, 248, 255),
		finish = { material = Enum.Material.Neon },
		collide = false,
		shadow = false,
	})
	local tops = { 1.2 }
	for i = 1, 3 do
		local y = 1.2 + i * 1.45
		box(unit, "Shelf", g, V(-w / 2, y - 0.08, 0.3), V(w / 2, y, d - 0.3), STEEL)
		table.insert(tops, y)
	end
	local caps = { rgb(36, 90, 190), rgb(200, 40, 40), rgb(46, 150, 70), rgb(236, 196, 40) }
	for level, y in tops do
		if level <= 2 then
			-- gallon jugs of milk, capped by kind
			row(g, w, 0.72, y, 1.5, function(at, i)
				local cap = caps[math.floor((i - 1) / 4) % #caps + 1]
				item(
					products,
					"MilkJug",
					V(0.6, 0.9, 0.6),
					at * CFrame.new(0, 0.45, 0),
					rgb(246, 246, 242),
					nil,
					{
						transparency = 0.05,
					}
				)
				item(
					products,
					"JugCap",
					V(0.12, 0.22, 0.22),
					at * CFrame.new(0, 0.96, 0) * UPRIGHT,
					cap,
					Enum.PartType.Cylinder
				)
			end)
		elseif level == 3 then
			-- cartons (juice, cream) and blocks of cheese
			row(g, w, 0.62, y, 1.5, function(at, i)
				if i % 7 < 4 then
					local c = ({ rgb(236, 140, 36), rgb(240, 236, 220), rgb(220, 70, 60) })[i % 3 + 1]
					item(products, "Carton", V(0.46, 0.8, 0.46), at * CFrame.new(0, 0.4, 0), c)
					item(products, "CartonTop", V(0.46, 0.12, 0.3), at * CFrame.new(0, 0.86, 0), c)
				else
					local c = if rng:NextNumber() < 0.5 then rgb(246, 196, 64) else rgb(236, 150, 46)
					item(products, "Cheese", V(0.55, 0.3, 0.42), at * CFrame.new(0, 0.15, 0), c)
					item(products, "Cheese", V(0.55, 0.3, 0.42), at * CFrame.new(0, 0.45, 0), c)
				end
			end)
		else
			-- yogurt cups, two deep
			local colors = brands(
				rng,
				{ rgb(244, 200, 210), rgb(250, 250, 246), rgb(200, 180, 230), rgb(250, 226, 150) },
				40,
				5
			)
			for _, z in { 1.1, 1.7 } do
				row(g, w, 0.42, y, z, function(at, i)
					item(
						products,
						"Yogurt",
						V(0.38, 0.36, 0.36),
						at * CFrame.new(0, 0.19, 0) * UPRIGHT,
						colors[i],
						Enum.PartType.Cylinder
					)
				end)
			end
		end
	end
end

-- The bakery: two wooden racks of loaves and rolls, and a basket of baguettes between them.
local function bakery(m: Instance, g: CFrame, w: number, rng: Random)
	local unit = Build.model(m, "Bakery")
	local products = Build.model(unit, "Products")
	local crust = { rgb(176, 116, 60), rgb(150, 92, 44), rgb(200, 150, 86), rgb(124, 78, 42) }
	local rackW = (w - 2.6) / 2
	for _, side in { -1, 1 } do
		local rg = g * CFrame.new(side * (w / 2 - rackW / 2), 0, 0)
		local tops = shelving(unit, rg, rackW, 1.9, 6.2, 4, WOOD)
		for level, y in tops do
			if level == 1 then
				continue -- the base deck stays clear (crates of flour sacks below would be next)
			end
			if level % 2 == 0 then
				row(rg, rackW, 1.0, y, 0.95, function(at, i)
					local c = crust[(i + level) % #crust + 1]
					item(products, "Loaf", V(0.85, 0.48, 0.55), at * CFrame.new(0, 0.26, 0), c, nil, {
						material = Enum.Material.Sand,
					})
				end)
			else
				row(rg, rackW, 0.55, y, 0.7, function(at, i)
					for _, z in { 0, 0.6 } do
						item(
							products,
							"Roll",
							V(0.45, 0.36, 0.45),
							at * CFrame.new(0, 0.18, z),
							crust[(i + rng:NextInteger(0, 1)) % #crust + 1],
							Enum.PartType.Ball,
							{ material = Enum.Material.Sand }
						)
					end
				end)
			end
		end
	end
	-- the baguette basket
	local bg = g * CFrame.new(0, 0, 1.2)
	box(unit, "Basket", bg, V(-0.9, 0, -0.7), V(0.9, 2.4, 0.7), WOOD)
	for i = 1, 9 do
		local a = (i - 5) * 0.06
		item(
			products,
			"Baguette",
			V(2.6, 0.26, 0.26),
			bg
				* CFrame.new(-0.6 + (i % 3) * 0.6, 3.1, -0.45 + math.floor((i - 1) / 3) * 0.45)
				* CFrame.Angles(a, 0, math.pi / 2 + a),
			crust[3],
			Enum.PartType.Cylinder,
			{ material = Enum.Material.Sand }
		)
	end
end

-- Solid, not see-through: see-through parts behind the cooler's glass doors do not draw.
local DRINKS = {
	{ color = rgb(70, 30, 20), transparency = 0 }, -- cola
	{ color = rgb(170, 210, 236), transparency = 0 }, -- water
	{ color = rgb(240, 150, 40), transparency = 0 }, -- orange juice
	{ color = rgb(90, 190, 80), transparency = 0 }, -- lime soda
	{ color = rgb(214, 40, 60), transparency = 0 }, -- fruit punch
	{ color = rgb(236, 220, 120), transparency = 0 }, -- lemonade
}

-- The drinks cooler: a steel cabinet with three glass doors and lit shelves of bottles.
local function drinks(m: Instance, g: CFrame, w: number, rng: Random)
	local unit = Build.model(m, "DrinksCooler")
	local products = Build.model(unit, "Products")
	local h, d = 7.8, 2.6
	box(
		unit,
		"CoolerBack",
		g,
		V(-w / 2, 0, 0),
		V(w / 2, h, 0.3),
		{ color = rgb(226, 230, 232), finish = Build.Finish.Metal }
	)
	box(unit, "CoolerBase", g, V(-w / 2, 0, 0), V(w / 2, 0.8, d), STEEL)
	box(unit, "CoolerTop", g, V(-w / 2, h - 1.0, 0), V(w / 2, h, d), STEEL)
	for _, sx in { -1, 1 } do
		box(unit, "CoolerSide", g, V(sx * w / 2 - 0.2, 0, 0), V(sx * w / 2 + 0.2, h, d), STEEL)
	end
	local inside =
		box(unit, "CoolerLight", g, V(-w / 2 + 0.3, h - 1.05, 0.3), V(w / 2 - 0.3, h - 1.0, d - 0.3), {
			color = rgb(240, 248, 255),
			finish = { material = Enum.Material.Neon },
			collide = false,
			shadow = false,
		})
	local light = Instance.new("SurfaceLight")
	light.Face = Enum.NormalId.Bottom
	light.Brightness = 1
	light.Range = 8
	light.Color = rgb(226, 238, 255)
	light.Parent = inside
	local doors = 3
	local dw = (w - 0.4) / doors
	for i = 0, doors - 1 do
		local x0 = -w / 2 + 0.2 + i * dw
		box(unit, "DoorFrame", g, V(x0, 0.8, d - 0.1), V(x0 + 0.12, h - 1.0, d + 0.05), STEEL)
		box(unit, "DoorFrame", g, V(x0 + dw - 0.12, 0.8, d - 0.1), V(x0 + dw, h - 1.0, d + 0.05), STEEL)
		box(unit, "DoorGlass", g, V(x0 + 0.12, 0.8, d - 0.05), V(x0 + dw - 0.12, h - 1.0, d), {
			color = rgb(200, 220, 230),
			finish = Build.Finish.Glass,
			transparency = 0.7,
			reflectance = 0.08,
			shadow = false,
		})
		box(unit, "Handle", g, V(x0 + dw - 0.45, 3.0, d + 0.05), V(x0 + dw - 0.3, 5.4, d + 0.2), STEEL)
	end
	for level = 0, 3 do
		local y = 0.8 + level * 1.45
		if level > 0 then
			box(unit, "Shelf", g, V(-w / 2 + 0.2, y - 0.06, 0.3), V(w / 2 - 0.2, y, d - 0.3), STEEL)
		end
		local kinds = brands(rng, { 1, 2, 3, 4, 5, 6 } :: any, 40, 5) :: any
		row(g, w, 0.46, y, 1.3, function(at, i)
			local drink = DRINKS[kinds[i]]
			item(
				products,
				"Bottle",
				V(0.82, 0.36, 0.36),
				at * CFrame.new(0, 0.41, 0) * UPRIGHT,
				drink.color,
				Enum.PartType.Cylinder,
				{
					transparency = drink.transparency,
					reflectance = 0.1,
				}
			)
			item(
				products,
				"BottleCap",
				V(0.14, 0.18, 0.18),
				at * CFrame.new(0, 0.89, 0) * UPRIGHT,
				rgb(236, 236, 236),
				Enum.PartType.Cylinder
			)
		end)
	end
end

-- A stack of shopping baskets by the door.
local function baskets(m: Instance, f: CFrame, x: number, z: number)
	local stack = Build.model(m, "Baskets")
	for i = 0, 5 do
		box(stack, "Basket", f, V(x - 0.8, 0.8 + i * 0.22, z - 0.55), V(x + 0.8, 1.0 + i * 0.22, z + 0.55), {
			color = rgb(200, 40, 40),
			collide = i == 0,
			shadow = false,
		})
	end
	box(
		stack,
		"Handle",
		f,
		V(x - 0.05, 2.1, z - 0.5),
		V(x + 0.05, 2.5, z + 0.5),
		{ color = rgb(40, 40, 40), collide = false }
	)
end

----------------------------------------------------------------------------------------------------

-- Builds the departments and signs into `m`. The aisles' own shelves (GroceryShelf, at x -9.5 and
-- 9.5, z -15.6 and -17.7), the produce tables in the windows and the checkout stay in MainStreet.
function Market.dress(m: Instance, f: CFrame, s: Style)
	local rng = Random.new(31)
	local floor = s.floor
	local back = -29 -- the back wall's inside face
	-- back wall: dairy, bakery, drinks
	dairy(m, f * CFrame.new(-14.5, floor, back), 13, rng)
	bakery(m, f * CFrame.new(0, floor, back), 13, rng)
	drinks(m, f * CFrame.new(14.5, floor, back), 13, rng)
	-- side walls: canned goods (left, behind the checkout) and cereal and snacks (right)
	cannedGoods(m, f * CFrame.new(-22, floor, -20.2) * CFrame.Angles(0, math.pi / 2, 0), 11.4, rng)
	cerealAndSnacks(m, f * CFrame.new(22, floor, -17) * CFrame.Angles(0, -math.pi / 2, 0), 17.6, rng)
	baskets(m, f, 4.6, -3.4)

	-- signs
	local signs = Build.model(m, "Signs")
	local wallY = 9.6
	for _, w in
		{
			{ -14.5, "DAIRY" },
			{ 0, "BAKERY" },
			{ 14.5, "BEVERAGES" },
		}
	do
		signBoard(signs, f * CFrame.new(w[1] :: number, wallY, back + 0.15), 7, 1.5, w[2] :: string, s)
	end
	signBoard(
		signs,
		f * CFrame.new(-21.85, wallY - 1.6, -20.2) * CFrame.Angles(0, math.pi / 2, 0),
		7,
		1.3,
		"CANNED GOODS",
		s
	)
	signBoard(
		signs,
		f * CFrame.new(21.85, wallY - 1.6, -17) * CFrame.Angles(0, -math.pi / 2, 0),
		8,
		1.3,
		"CEREAL & SNACKS",
		s
	)
	hangingSign(signs, f, -9.5, -16.65, 7, "AISLE 1  ·  PASTA & SAUCE", s)
	hangingSign(signs, f, 9.5, -16.65, 7, "AISLE 2  ·  BREAKFAST", s)
	hangingSign(signs, f, -13, -3.3, 6, "FRESH PRODUCE", s)
	hangingSign(signs, f, 13, -3.3, 6, "FRESH PRODUCE", s)
end

return Market
