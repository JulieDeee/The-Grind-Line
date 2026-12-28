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
