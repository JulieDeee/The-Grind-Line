--!strict
-- Plain drawings for the home buying pages (Department 12, 2026-12-27): the outside of a home and a
-- room in its colours, made of flat shapes, with nothing to upload or load. A home with a photo of
-- its own (`picture`, once Julie has said yes to that photo) shows the photo instead.
--
-- Built with the kit's `env`, so Lune draws and checks them off Studio.

local HomePictures = {}

type RGB = { number }

local function frame(
	kit: any,
	parent: any,
	x: number,
	y: number,
	w: number,
	h: number,
	c: RGB,
	props: any?
): any
	local E = kit.env
	local given: { [string]: any } = {
		Name = "Shape",
		Position = E.UDim2.fromScale(x, y),
		Size = E.UDim2.fromScale(w, h),
		BackgroundColor3 = kit.color(c),
		Parent = parent,
	}
	for k, v in props or {} do
		given[k] = v
	end
	return kit.make("Frame", given)
end

local function round(kit: any, inst: any, radius: number?): any
	kit.corner(radius).Parent = inst
	return inst
end

local SKY, GRASS, PATH = { 205, 224, 236 }, { 134, 160, 112 }, { 214, 206, 192 }
local GLASS, FRAME, LEAF = { 96, 118, 138 }, { 244, 242, 236 }, { 104, 134, 88 }

local function tree(kit: any, root: any, x: number, y: number, size: number)
	-- (round, whatever shape the picture has)
	local E = kit.env
	local leaf = frame(kit, root, x, y, size, size, LEAF, { Name = "Tree", ZIndex = 4 })
	kit.make("UIAspectRatioConstraint", {
		AspectRatio = 1,
		DominantAxis = E.Enum.DominantAxis.Height,
		Parent = leaf,
	})
	round(kit, leaf)
end

local function windows(kit: any, wall: any, columns: number, rows: number, top: number, bottom: number)
	local cw, ch = 1 / columns, (bottom - top) / rows
	for c = 1, columns do
		for r = 1, rows do
			frame(kit, wall, (c - 1 + 0.2) * cw, top + (r - 1 + 0.18) * ch, cw * 0.6, ch * 0.6, GLASS, {
				Name = "Window",
				ZIndex = 3,
			})
		end
	end
end

-- An apartment building: `floors` high, a balcony rail along each floor over the ground.
local function block(kit: any, root: any, wall: RGB, trim: RGB, floors: number, columns: number)
	local b = frame(kit, root, 0.14, 0.18, 0.72, 0.66, wall, { ZIndex = 2 })
	frame(kit, b, -0.02, -0.05, 1.04, 0.07, trim, { ZIndex = 3 })
	windows(kit, b, columns, floors, 0.06, 0.98)
	for i = 1, floors - 1 do
		frame(kit, b, 0, 0.06 + 0.92 * i / floors - 0.02, 1, 0.025, trim, { ZIndex = 3 })
	end
end

local DRAW: { [string]: (kit: any, root: any) -> () } = {
	Studio = function(kit, root)
		block(kit, root, { 176, 112, 88 }, { 236, 226, 208 }, 3, 5)
		tree(kit, root, 0.02, 0.5, 0.36)
	end,
	Condo = function(kit, root)
		block(kit, root, { 226, 214, 194 }, { 252, 249, 242 }, 3, 4)
		tree(kit, root, 0.03, 0.48, 0.38)
		tree(kit, root, 0.84, 0.54, 0.32)
	end,
	Townhome = function(kit, root)
		for i, c in { { 196, 146, 118 }, { 222, 210, 190 }, { 158, 172, 180 } } do
			local w = frame(
				kit,
				root,
				0.1 + (i - 1) * 0.27,
				0.14 + (i % 2) * 0.05,
				0.26,
				0.7 - (i % 2) * 0.05,
				c,
				{ ZIndex = 2 }
			)
			frame(kit, w, -0.02, -0.04, 1.04, 0.07, FRAME, { ZIndex = 3 })
			windows(kit, w, 2, 3, 0.06, 0.92)
			frame(kit, w, 0.38, 0.72, 0.24, 0.28, { 92, 66, 50 }, { Name = "Door", ZIndex = 4 })
		end
	end,
	House = function(kit, root)
		-- (the gable: a turned square, its lower half behind the house)
		local E = kit.env
		local roof = frame(kit, root, 0.5, 0.42, 0.42, 0.42, { 98, 82, 76 }, {
			Name = "Roof",
			AnchorPoint = E.Vector2.new(0.5, 0.5),
			Rotation = 45,
			ZIndex = 1,
		})
		kit.make("UIAspectRatioConstraint", { AspectRatio = 1, Parent = roof })
		local w = frame(kit, root, 0.22, 0.42, 0.56, 0.42, { 236, 230, 216 }, { ZIndex = 2 })
		windows(kit, w, 4, 1, 0.12, 0.72)
		frame(kit, w, 0.44, 0.42, 0.13, 0.58, { 92, 66, 50 }, { Name = "Door", ZIndex = 4 })
		tree(kit, root, 0.02, 0.46, 0.4)
		tree(kit, root, 0.86, 0.56, 0.3)
	end,
}

-- The outside of a home, filling a box of `size` (a UDim2). props: kind, image, size, order, radius
function HomePictures.home(kit: any, parent: any, props: { [string]: any }): any
	local E = kit.env
	if type(props.image) == "string" and props.image ~= "" then
		local photo = kit.make("ImageLabel", {
			Name = "HomePicture",
			Size = props.size,
			LayoutOrder = props.order or 0,
			BackgroundColor3 = kit.color(SKY),
			Image = props.image,
			ScaleType = E.Enum.ScaleType.Crop,
			Parent = parent,
		})
		return if props.radius then round(kit, photo, props.radius) else photo
	end
	local root = kit.make("Frame", {
		Name = "HomePicture",
		Size = props.size,
		LayoutOrder = props.order or 0,
		BackgroundColor3 = kit.color(SKY),
		ClipsDescendants = true,
		Parent = parent,
	})
	if props.radius then
		round(kit, root, props.radius)
	end
	local ground = frame(kit, root, 0, 0.82, 1, 0.18, GRASS, { ZIndex = 1 })
	if props.radius then
		round(kit, ground, props.radius)
	end
	frame(kit, root, 0.46, 0.84, 0.08, 0.16, PATH, { ZIndex = 2 })
	local draw = DRAW[props.kind or "Studio"] or DRAW.Condo
	draw(kit, root)
	return root
end

local function darker(c: RGB, by: number): RGB
	return { math.floor(c[1] * by), math.floor(c[2] * by), math.floor(c[3] * by) }
end

-- The lines of a floor: boards, tiles, or none for carpet. `kind`: an Interiors finish kind.
function HomePictures.lines(kit: any, root: any, color: RGB, kind: string, high: number, gap: number)
	local E = kit.env
	if kind == "Carpet" then
		return
	end
	local ink = kit.color(darker(color, 0.78))
	for y = gap, high - 3, gap do
		kit.make("Frame", {
			Name = "Line",
			Position = E.UDim2.fromOffset(0, y),
			Size = E.UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = ink,
			Parent = root,
		})
	end
	if kind == "Tile" or kind == "Stone" then
		for i = 1, 3 do
			kit.make("Frame", {
				Name = "Line",
				Position = E.UDim2.fromScale(i / 4, 0),
				Size = E.UDim2.new(0, 1, 1, 0),
				BackgroundColor3 = ink,
				Parent = root,
			})
		end
	end
end

-- The shine on a piece of metal: light from the top left, a little darker at the foot.
function HomePictures.sheen(kit: any, inst: any)
	local E = kit.env
	local function grey(v: number): any
		return kit.color({ v, v, v })
	end
	kit.make("UIGradient", {
		Name = "Sheen",
		Rotation = 60,
		Color = E.ColorSequence.new({
			E.ColorSequenceKeypoint.new(0, grey(255)),
			E.ColorSequenceKeypoint.new(0.35, grey(236)),
			E.ColorSequenceKeypoint.new(0.5, grey(255)),
			E.ColorSequenceKeypoint.new(1, grey(206)),
		}),
		Parent = inst,
	})
end

local CABINET, SEAM, STONE = { 246, 245, 241 }, { 214, 213, 208 }, { 206, 204, 199 }
local BLACK, WATER = { 28, 30, 34 }, { 186, 212, 220 }
local WOOD, MIRROR = { 193, 140, 84 }, { 196, 202, 206 }

-- The room behind a picture of its metal: the wall, the floor and the skirting.
local function shell(kit: any, parent: any, props: { [string]: any }): any
	local root = kit.make("Frame", {
		Name = "RoomPicture",
		Size = props.size,
		LayoutOrder = props.order or 0,
		BackgroundColor3 = kit.color(props.wall),
		ClipsDescendants = true,
		Parent = parent,
	})
	local floor = frame(kit, root, 0, 0.84, 1, 0.16, props.floor, { Name = "Floor", ZIndex = 1 })
	HomePictures.lines(kit, floor, props.floor, props.kind or "Wood", props.high * 0.16, 7)
	if props.radius then
		round(kit, root, props.radius)
		round(kit, floor, props.radius)
	end
	return root
end

-- A piece of metal in a picture.
local function metalPiece(
	kit: any,
	parent: any,
	x: number,
	y: number,
	w: number,
	h: number,
	c: RGB,
	z: number
): any
	return frame(kit, parent, x, y, w, h, c, { Name = "MetalPart", ZIndex = z })
end

-- A kitchen, straight on, as the condos' is: the hood, the oven, drawers, the sink and the fridge.
-- props: metal, tiles (RGB), wall, floor, kind, size, high, order, radius
function HomePictures.kitchen(kit: any, parent: any, props: { [string]: any }): any
	local root = shell(kit, parent, props)
	local metal: RGB = props.metal
	local line = darker(metal, 0.8)
	-- the splashback, the wall cupboards and the hood
	frame(kit, root, 0.12, 0.34, 0.54, 0.2, props.tiles, { Name = "Tiles", ZIndex = 2 })
	metalPiece(kit, root, 0.185, 0, 0.05, 0.24, darker(metal, 0.92), 2)
	HomePictures.sheen(kit, metalPiece(kit, root, 0.13, 0.23, 0.16, 0.07, metal, 3))
	for i = 0, 2 do
		local x = 0.33 + i * 0.11
		frame(kit, root, x, 0.06, 0.105, 0.26, CABINET, { Name = "Cupboard", ZIndex = 3 })
		metalPiece(kit, root, x + (if i % 2 == 0 then 0.085 else 0.012), 0.21, 0.008, 0.08, line, 4)
	end
	-- the worktop, with the sink and its tap
	frame(kit, root, 0.1, 0.54, 0.58, 0.04, STONE, { Name = "Worktop", ZIndex = 4 })
	metalPiece(kit, root, 0.53, 0.54, 0.11, 0.025, metal, 5)
	metalPiece(kit, root, 0.585, 0.42, 0.008, 0.12, line, 5)
	metalPiece(kit, root, 0.56, 0.42, 0.033, 0.02, line, 5)
	-- the oven, two rows of drawers, and the sink's doors
	frame(kit, root, 0.12, 0.58, 0.17, 0.27, BLACK, { Name = "Oven", ZIndex = 3 })
	HomePictures.sheen(kit, metalPiece(kit, root, 0.12, 0.58, 0.17, 0.05, metal, 4))
	metalPiece(kit, root, 0.135, 0.66, 0.14, 0.014, metal, 4)
	frame(kit, root, 0.295, 0.58, 0.17, 0.27, CABINET, { Name = "Drawers", ZIndex = 3 })
	for i = 0, 2 do
		if i > 0 then
			frame(kit, root, 0.295, 0.58 + i * 0.09, 0.17, 0.006, SEAM, { ZIndex = 4 })
		end
		metalPiece(kit, root, 0.35, 0.62 + i * 0.09, 0.06, 0.012, line, 5)
	end
	frame(kit, root, 0.47, 0.58, 0.19, 0.27, CABINET, { Name = "Doors", ZIndex = 3 })
	frame(kit, root, 0.564, 0.58, 0.002, 0.27, SEAM, { ZIndex = 4 })
	metalPiece(kit, root, 0.55, 0.62, 0.008, 0.09, line, 5)
	metalPiece(kit, root, 0.572, 0.62, 0.008, 0.09, line, 5)
	-- the fridge, with the freezer under it
	frame(kit, root, 0.7, 0.05, 0.2, 0.8, CABINET, { Name = "FridgeCabinet", ZIndex = 3 })
	for _, door in { { 0.17, 0.44 }, { 0.62, 0.22 } } do
		HomePictures.sheen(kit, metalPiece(kit, root, 0.71, door[1], 0.18, door[2], metal, 4))
		metalPiece(kit, root, 0.725, door[1] + 0.05, 0.008, door[2] - 0.1, line, 5)
	end
	metalPiece(kit, root, 0.77, 0.12, 0.06, 0.012, line, 5)
	return root
end

-- A bathroom, straight on, as the condos' is: the bath with its tap and shower, the tiled ledge with the towel
-- rail over it, and the basin with its mirror.
-- props: as the kitchen's, and extras ({ rail, mirrorEdge }: which of the two the homes have)
function HomePictures.bathroom(kit: any, parent: any, props: { [string]: any }): any
	local root = shell(kit, parent, props)
	local metal: RGB = props.metal
	local line = darker(metal, 0.82)
	local seam = darker(props.tiles, 0.92)
	-- the tiles: up the wall round the bath, and to the mirror's foot behind the basin
	local function tiled(x: number, y: number, w: number, columns: number, rows: number)
		local tiles = frame(kit, root, x, y, w, 0.84 - y, props.tiles, { Name = "Tiles", ZIndex = 2 })
		for i = 1, columns - 1 do
			frame(kit, tiles, i / columns, 0, 0.004, 1, seam, { ZIndex = 2 })
		end
		for i = 1, rows - 1 do
			frame(kit, tiles, 0, i / rows, 1, 0.008, seam, { ZIndex = 2 })
		end
	end
	tiled(0.04, 0.04, 0.6, 7, 5)
	tiled(0.64, 0.52, 0.32, 4, 2)
	-- the shower: its rail and its head
	metalPiece(kit, root, 0.118, 0.08, 0.016, 0.46, line, 4)
	metalPiece(kit, root, 0.118, 0.08, 0.09, 0.03, line, 4)
	HomePictures.sheen(kit, round(kit, metalPiece(kit, root, 0.155, 0.11, 0.1, 0.07, metal, 5), 3))
	for i = 0, 3 do
		frame(kit, root, 0.168 + i * 0.023, 0.2, 0.004, 0.2, WATER, { Name = "Water", ZIndex = 3 })
	end
	-- the tap, the bath under it, and the ledge at its end
	HomePictures.sheen(kit, round(kit, metalPiece(kit, root, 0.08, 0.48, 0.095, 0.07, metal, 5), 3))
	metalPiece(kit, root, 0.116, 0.55, 0.022, 0.06, line, 5)
	frame(kit, root, 0.47, 0.63, 0.17, 0.23, darker(props.tiles, 0.95), { Name = "Ledge", ZIndex = 4 })
	frame(kit, root, 0.47, 0.62, 0.17, 0.02, props.tiles, { Name = "Ledge", ZIndex = 4 })
	round(kit, frame(kit, root, 0.06, 0.63, 0.42, 0.23, FRAME, { Name = "Bath", ZIndex = 6 }), 6)
	frame(kit, root, 0.05, 0.61, 0.44, 0.045, { 255, 254, 250 }, { Name = "Bath", ZIndex = 7 })
	-- the towel rail over the ledge
	if props.extras.rail then
		for _, x in { 0.44, 0.608 } do
			metalPiece(kit, root, x, 0.425, 0.014, 0.06, line, 7)
		end
		local rail = metalPiece(kit, root, 0.44, 0.44, 0.182, 0.03, metal, 6)
		rail.Name = "TowelRail"
		HomePictures.sheen(kit, rail)
	end
	-- the basin's mirror, and its edge
	if props.extras.mirrorEdge then
		frame(kit, root, 0.705, 0.07, 0.19, 0.42, line, { Name = "MirrorEdge", ZIndex = 3 })
	end
	frame(kit, root, 0.72, 0.1, 0.16, 0.36, MIRROR, { Name = "Mirror", ZIndex = 4 })
	-- the basin on its cupboard
	round(
		kit,
		frame(kit, root, 0.69, 0.585, 0.22, 0.055, { 255, 254, 250 }, { Name = "Basin", ZIndex = 5 }),
		3
	)
	frame(kit, root, 0.705, 0.63, 0.19, 0.2, WOOD, { Name = "Cupboard", ZIndex = 4 })
	frame(kit, root, 0.799, 0.64, 0.003, 0.18, darker(WOOD, 0.75), { ZIndex = 5 })
	for _, x in { 0.715, 0.873 } do
		frame(kit, root, x, 0.83, 0.012, 0.05, darker(WOOD, 0.75), { Name = "Leg", ZIndex = 4 })
	end
	return root
end

-- A room, straight on: its wall, its floor, a window and a sofa.
-- props: wall, floor (RGB), kind (the floor's), sofa (RGB, optional), size, high (px), order, radius
function HomePictures.room(kit: any, parent: any, props: { [string]: any }): any
	local root = kit.make("Frame", {
		Name = "RoomPicture",
		Size = props.size,
		LayoutOrder = props.order or 0,
		BackgroundColor3 = kit.color(props.wall),
		ClipsDescendants = true,
		Parent = parent,
	})
	local floor = frame(kit, root, 0, 0.7, 1, 0.3, props.floor, { Name = "Floor", ZIndex = 1 })
	HomePictures.lines(kit, floor, props.floor, props.kind or "Wood", props.high * 0.3, 8)
	frame(kit, root, 0, 0.67, 1, 0.035, FRAME, { Name = "Skirting", ZIndex = 2 })
	if props.radius then
		round(kit, root, props.radius)
		round(kit, floor, props.radius)
	end
	local window = frame(kit, root, 0.66, 0.12, 0.24, 0.36, FRAME, { Name = "Window", ZIndex = 2 })
	frame(kit, window, 0.07, 0.08, 0.4, 0.84, SKY, { ZIndex = 3 })
	frame(kit, window, 0.53, 0.08, 0.4, 0.84, SKY, { ZIndex = 3 })
	if props.sofa then
		local sofa: RGB = props.sofa
		local shade = darker(sofa, 0.9)
		round(kit, frame(kit, root, 0.12, 0.44, 0.44, 0.26, shade, { Name = "Sofa", ZIndex = 3 }), 5)
		round(kit, frame(kit, root, 0.14, 0.59, 0.4, 0.15, sofa, { Name = "Sofa", ZIndex = 4 }), 3)
		for _, x in { 0.08, 0.53 } do
			round(kit, frame(kit, root, x, 0.53, 0.07, 0.25, sofa, { Name = "Sofa", ZIndex = 4 }), 4)
		end
		frame(kit, root, 0.335, 0.6, 0.004, 0.14, shade, { ZIndex = 5 })
	end
	local picture = frame(kit, root, 0.25, 0.14, 0.18, 0.2, FRAME, { Name = "Picture", ZIndex = 2 })
	frame(kit, picture, 0.1, 0.13, 0.8, 0.74, darker(props.floor, 1), { ZIndex = 3 })
	return root
end

return HomePictures
