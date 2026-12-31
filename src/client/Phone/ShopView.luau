--!strict
-- Shopping's pages on charcoal (P12.2 step 3; approved by Julie 2026-12-18 and 2026-12-19):
--   * landing: the new-products banner, then the category blocks, two across (three on a wide
--     screen), each with its photo, its name underneath, how many products it has and a blue dot
--     for something new. With one block it runs the full width, with a note on what comes next;
--   * heading: a category's name and "10 products · 2 new";
--   * cards: the products, with their picture, name, price and "Owned" or "New".
-- What to show comes in as plain tables from ShopApps (and Phone/Shelf); a product's picture is
-- drawn by the caller, since most are 3D. Built with the kit, so Lune checks it off Studio.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Glyphs = if script then require(script.Parent.Glyphs) else (require :: any)("./Glyphs")
local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")
local ShopArt = if script then require(script.Parent.ShopArt) else (require :: any)("./ShopArt")

type RGB = { number }

export type BlockModel = {
	id: string, -- a category of Config/Items, or "PhoneStudio"
	name: string,
	count: number?, -- nil: no number (Phone Studio)
	new: boolean,
	note: string?, -- small words under the name, on a full-width block
}
export type Landing = {
	banner: { caption: string, title: string, text: string }?,
	blocks: { BlockModel },
	note: string?, -- "More categories appear here…"
	width: number, -- the page's, in design px
}
export type CardModel = {
	id: string,
	name: string,
	price: string,
	owned: string?, -- "Owned", "Wearing": its pill, and the price greys out
	new: boolean,
	remark: string?, -- why it can't be bought yet ("Coming soon"), across the foot of the picture
	light: boolean?, -- a lighter shelf (clothes and accessories), so dark pieces keep their outline
}

local ShopView = {}

-- Sizes in design px, from the approved drawings.
ShopView.THREE_FROM = 340 -- a page at least this wide has the blocks three across
local BLOCK = { gap = 12, row = 10, height = 88, short = 80, wide = 150 }
-- The full-width block's photo is at most this wide for its height (3:2 photos lose their top and
-- bottom in a wider one): it grows a little taller, or on a wide page keeps its height and has its
-- name beside it, so a sideways phone shows both without scrolling (the photo then at least
-- NARROWEST for its height).
local WIDEST, NARROWEST, BESIDE = 2.3, 1.7, 140
local WALL_AROUND = 1.12 -- a painting's picture shows this much more than the painting
local WIDEST_OF_THREE = 2.12 -- the same for three across, on the largest phones
local BANNER = { height = 78, art = 64, side = 14 }
local CARD = { gap = 10, narrowest = 112, picture = 82, straight = 12, side = 10, line = 17, foot = 24 }
local LETTER = 6.9 -- a letter's usual width in a card's name (a little over, so none is cut off)
local WIDE_EM = 0.525 -- the same for a category's bold name, as a share of its text size
local APART = 6 -- at least this much between a price and its "Owned"

-- The text size for the category names, all alike: the biggest that keeps the longest on one line
-- in `width` px. (At the smallest one a longer name still wraps.)
function ShopView.nameSize(names: { string }, width: number): number
	local longest = 1
	for _, name in names do
		longest = math.max(longest, #name)
	end
	local fits = math.floor(width / (longest * WIDE_EM))
	return math.clamp(fits, Tokens.TEXT.Min.size, Tokens.TEXT.Body.size)
end

function ShopView.across(width: number): number
	return if width >= ShopView.THREE_FROM then 3 else 2
end

-- The width of the full-width block's photo when its name goes beside it (nil: underneath).
function ShopView.photoBeside(width: number): number?
	local photo = math.min(math.floor(BLOCK.wide * WIDEST), math.floor(width) - BLOCK.gap - BESIDE)
	return if photo >= BLOCK.wide * NARROWEST then photo else nil
end

-- Its height, on a page `width` px wide.
function ShopView.photoHeight(width: number): number
	return if ShopView.photoBeside(width) then BLOCK.wide else math.max(BLOCK.wide, math.ceil(width / WIDEST))
end

-- How far a camera with this field of view (in degrees) stands in front of something hung on a wall
-- (`size`: its width, height and depth) to show all of it, with a little wall around it, in a picture
-- `shape` times as wide as it's tall. From its middle.
function ShopView.hungAt(size: { number }, fov: number, shape: number): number
	local half = math.max(size[2], size[1] / shape) / 2
	return half * WALL_AROUND / math.tan(math.rad(fov / 2)) + size[3] / 2
end

-- Product cards in a row, two at least.
function ShopView.cardsAcross(width: number): number
	return math.clamp(math.floor((width + CARD.gap) / (CARD.narrowest + CARD.gap)), 2, 4)
end

-- About how many lines a name takes at `width` px (whole words).
function ShopView.lines(name: string, width: number): number
	local room = math.max(1, math.floor(width / LETTER))
	local lines, used = 1, 0
	for word in name:gmatch("%S+") do
		local size = #word
		if used > 0 and used + 1 + size > room then
			lines += 1
			used = size
		else
			used += size + (if used > 0 then 1 else 0)
		end
	end
	return lines
end

local function bold(kit: any): any
	return kit.env.Enum.Font[Tokens.TEXT.Title.font]
end

-- Text on one line, as wide as its words.
local function words(kit: any, style: string, props: { [string]: any }): any
	local E = kit.env
	props.TextWrapped = false
	props.AutomaticSize = E.Enum.AutomaticSize.XY
	props.Size = E.UDim2.fromOffset(0, 0)
	return kit.text(style, props)
end

-- Fills `parent` from `top` to `bottom` in colour.
local function shaded(kit: any, parent: any, top: RGB, bottom: RGB)
	local E = kit.env
	parent.BackgroundColor3 = kit.color(Tokens.COLORS.White) -- (the gradient's base)
	kit.make("UIGradient", {
		Rotation = 90,
		Color = E.ColorSequence.new(kit.color(top), kit.color(bottom)),
		Parent = parent,
	})
end

-- A small label over a picture.
local function chip(kit: any, parent: any, name: string, label: string, fill: RGB, clear: number): any
	local E = kit.env
	return kit.make("Frame", {
		Name = name,
		BackgroundColor3 = kit.color(fill),
		BackgroundTransparency = clear,
		Position = E.UDim2.fromOffset(7, 7),
		Size = E.UDim2.fromOffset(0, 22),
		AutomaticSize = E.Enum.AutomaticSize.X,
		ZIndex = 3,
		Parent = parent,
	}, {
		kit.corner(nil),
		kit.padding(0, 8),
		kit.text("Min", {
			Name = "Label",
			Font = bold(kit),
			Size = E.UDim2.fromOffset(0, 22),
			AutomaticSize = E.Enum.AutomaticSize.X,
			TextWrapped = false,
			TextColor3 = kit.color(Tokens.COLORS.White),
			TextYAlignment = E.Enum.TextYAlignment.Center,
			Text = label,
			ZIndex = 3,
		}),
	})
end

-- The part of a photo a block shows when it is wider for its height (`shape`) than the photo: the
-- row it starts at and how many rows, in the photo's pixels. nil: the whole height. It is the
-- middle, or lower when that would cut the products off (their `reach`).
function ShopView.rows(size: { number }, reach: number, shape: number): (number?, number?)
	local width, height = size[1], size[2]
	if shape <= width / height then
		return nil, nil
	end
	local rows = math.floor(width / shape)
	local top = math.max((height - rows) / 2, math.min(reach, 1) * height - rows)
	return math.floor(top), rows
end

-- A category's photo in `parent`, over colors that show until it has loaded. `shape`: the block's
-- width for its height (nil: about square).
function ShopView.art(kit: any, parent: any, id: string, radius: number, shape: number?)
	local E = kit.env
	local art = ShopArt[id]
	shaded(kit, parent, art.top, art.bottom)
	if art.image ~= "" then
		local top, rows = ShopView.rows(art.size, art.reach, shape or 1)
		kit.make("ImageLabel", {
			Name = "Photo",
			BackgroundTransparency = 1,
			Size = E.UDim2.fromScale(1, 1),
			Image = art.image,
			ImageRectOffset = E.Vector2.new(0, top or 0),
			ImageRectSize = if rows then E.Vector2.new(art.size[1], rows) else E.Vector2.new(0, 0),
			ScaleType = E.Enum.ScaleType.Crop,
			Parent = parent,
		}, { kit.corner(radius) })
	else
		kit.text("Hero", {
			Name = "Emoji",
			AutomaticSize = E.Enum.AutomaticSize.None,
			Size = E.UDim2.fromScale(1, 1),
			TextXAlignment = E.Enum.TextXAlignment.Center,
			TextYAlignment = E.Enum.TextYAlignment.Center,
			Text = art.emoji,
			Parent = parent,
		})
	end
end

----------------------------------------------------------------------------------------------------
-- The landing page
----------------------------------------------------------------------------------------------------

-- "NEW AT LEVEL 10 · 5 new products · Including the Leather Jacket", with one of them pictured.
local function banner(
	kit: any,
	parent: any,
	order: number,
	m: { caption: string, title: string, text: string },
	on: { banner: () -> (), bannerPicture: (parent: any) -> () }
)
	local E, C = kit.env, Tokens.COLORS
	local root = kit.make("TextButton", {
		Name = "Banner",
		AutoButtonColor = false,
		Text = "",
		Size = E.UDim2.new(1, 0, 0, BANNER.height),
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(Tokens.CORNER.Card) })
	root.BackgroundColor3 = kit.color(C.White) -- (the gradient's base)
	kit.make("UIGradient", {
		Rotation = 20,
		Color = E.ColorSequence.new({
			E.ColorSequenceKeypoint.new(0, kit.color(C.BannerLight)),
			E.ColorSequenceKeypoint.new(0.55, kit.color(C.BannerMid)),
			E.ColorSequenceKeypoint.new(1, kit.color(C.BannerDeep)),
		}),
		Parent = root,
	})
	-- the soft circle in its corner, cut to the banner's round corners
	local clip = kit.make("CanvasGroup", {
		Name = "Shine",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = E.UDim2.fromScale(1, 1),
		Parent = root,
	}, { kit.corner(Tokens.CORNER.Card) })
	kit.make("Frame", {
		Name = "Circle",
		BackgroundColor3 = kit.color(C.White),
		BackgroundTransparency = 0.9,
		Position = E.UDim2.new(1, -120, 0, -40),
		Size = E.UDim2.fromOffset(150, 150),
		Parent = clip,
	}, { kit.corner(nil) })
	local plate = kit.make("Frame", {
		Name = "Plate",
		AnchorPoint = E.Vector2.new(1, 0.5),
		BackgroundColor3 = kit.color(C.White),
		BackgroundTransparency = 0.84,
		Position = E.UDim2.new(1, -8, 0.5, 0),
		Size = E.UDim2.fromOffset(BANNER.art, BANNER.art),
		ZIndex = 2,
		Parent = root,
	}, { kit.corner(nil) })
	on.bannerPicture(plate)
	local column = kit.make("Frame", {
		Name = "Words",
		AnchorPoint = E.Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = E.UDim2.new(0, BANNER.side, 0.5, 0),
		Size = E.UDim2.new(1, -(BANNER.side + BANNER.art + 14), 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		ZIndex = 3,
		Parent = root,
	}, { kit.list(2) })
	local top = kit.make("Frame", {
		Name = "Caption",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 14),
		LayoutOrder = 1,
		Parent = column,
	}, { kit.list(5, true) })
	Glyphs.draw(kit, top, "Spark", 12, C.BannerInk)
	words(kit, "Min", {
		Name = "Level",
		Font = bold(kit),
		Text = m.caption,
		TextColor3 = kit.color(C.BannerInk),
		LayoutOrder = 2,
		Parent = top,
	})
	kit.text("Title", {
		Name = "Title",
		Text = m.title,
		TextColor3 = kit.color(C.White),
		LayoutOrder = 2,
		Parent = column,
	})
	kit.text("Min", {
		Name = "Text",
		Text = m.text,
		TextColor3 = kit.color(C.BannerInk),
		LayoutOrder = 3,
		Parent = column,
	})
	Parts.onTap(kit, root, on.banner)
end

local function block(
	kit: any,
	parent: any,
	order: number,
	m: BlockModel,
	across: number,
	nameSize: number,
	beside: number?, -- its photo's width, with the name beside it
	width: number, -- its photo's
	height: number,
	onTap: () -> ()
)
	local E, C = kit.env, Tokens.COLORS
	local gap = BLOCK.gap * (across - 1)
	local root = kit.make("TextButton", {
		Name = m.id,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		Size = E.UDim2.new(1 / across, -math.ceil(gap / across), 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = parent,
	}, { if beside then kit.list(BLOCK.gap, true) else kit.list(5) })
	local art = kit.make("Frame", {
		Name = "Art",
		Size = E.UDim2.new(if beside then 0 else 1, beside or 0, 0, height),
		LayoutOrder = 1,
		Parent = root,
	}, { kit.corner(Tokens.CORNER.Card) })
	ShopView.art(kit, art, m.id, Tokens.CORNER.Card, width / height)
	if m.count then
		chip(kit, art, "Count", tostring(m.count), C.Shade, 0.12) -- (dark enough over a white photo)
	end
	if m.new then
		kit.make("Frame", {
			Name = "New",
			AnchorPoint = E.Vector2.new(1, 0),
			BackgroundColor3 = kit.color(C.NewDot),
			Position = E.UDim2.new(1, -9, 0, 9),
			Size = E.UDim2.fromOffset(9, 9),
			ZIndex = 3,
			Parent = art,
		}, {
			kit.corner(nil),
			kit.make("UIStroke", { Color = kit.color(C.CharcoalDeep), Thickness = 2 }),
		})
	end
	local names = kit.make("Frame", {
		Name = "Names",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, if beside then -(beside + BLOCK.gap) else 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Parent = root,
	}, { kit.padding(0, 0, 0, 2), kit.list(1) })
	kit.text("Body", {
		Name = "Label",
		Font = bold(kit),
		TextSize = nameSize,
		Text = m.name,
		LayoutOrder = 1,
		Parent = names,
	})
	if m.note then
		kit.text("Min", {
			Name = "Note",
			Text = m.note,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = names,
		})
	end
	Parts.onTap(kit, root, onTap)
end

-- on: open(id), banner(), bannerPicture(parent)
function ShopView.landing(kit: any, body: any, order: number, m: Landing, on: { [string]: any }): number
	local E = kit.env
	if m.banner then
		banner(kit, body, order, m.banner, on :: any)
		order += 1
	end
	local page = Parts.box(kit, body, "Categories", order, { kit.list(BLOCK.row) })
	kit.text("Title", { Name = "Heading", Text = "Shop by category", LayoutOrder = 0, Parent = page })
	local only = #m.blocks == 1
	local across = if only then 1 else ShopView.across(m.width)
	local names = {}
	for i, b in m.blocks do
		names[i] = b.name
	end
	local each = (m.width - BLOCK.gap * (across - 1)) / across
	local nameSize = ShopView.nameSize(names, each - 2)
	local beside = if only then ShopView.photoBeside(m.width) else nil
	local height = if only
		then ShopView.photoHeight(m.width)
		elseif across >= 3 then math.max(BLOCK.short, math.ceil(each / WIDEST_OF_THREE))
		else BLOCK.height
	local row: any = nil
	for i, b in m.blocks do
		if (i - 1) % across == 0 then
			row = Parts.box(kit, page, "Row", i)
			local line = kit.list(BLOCK.gap, true)
			line.VerticalAlignment = E.Enum.VerticalAlignment.Top
			line.Parent = row
		end
		block(kit, row, i, b, across, nameSize, beside, beside or each, height, function()
			on.open(b.id)
		end)
	end
	order += 1
	if m.note then
		local soft = Parts.panel(kit, body, "More", order)
		kit.padding(11, 13).Parent = soft
		local line = kit.list(10, true)
		line.Parent = soft
		local dot = kit.make("Frame", {
			Name = "Dot",
			BackgroundColor3 = kit.color(Tokens.tint(Tokens.COLORS.NewDot, kit.surface)),
			Size = E.UDim2.fromOffset(30, 30),
			LayoutOrder = 1,
			Parent = soft,
		}, { kit.corner(nil) })
		local spark = Glyphs.draw(kit, dot, "Spark", 16, Tokens.COLORS.AccentOnDark)
		spark.AnchorPoint = E.Vector2.new(0.5, 0.5)
		spark.Position = E.UDim2.fromScale(0.5, 0.5)
		kit.text("Body", {
			Name = "Text",
			Text = m.note,
			TextColor3 = kit.color(kit.surface.inkMuted),
			Size = E.UDim2.new(1, -40, 0, 0),
			LayoutOrder = 2,
			Parent = soft,
		})
		order += 1
	end
	return order
end

----------------------------------------------------------------------------------------------------
-- A category
----------------------------------------------------------------------------------------------------

-- The category's name (with its own small photo, for Phone Studio) and a line under it.
function ShopView.heading(kit: any, body: any, order: number, name: string, note: string?, art: string?)
	local E = kit.env
	local root = Parts.box(kit, body, "CategoryHeading", order, { kit.padding(0, 2, 2, 2), kit.list(2) })
	local line = Parts.box(kit, root, "Line", 1, { kit.list(10, true) })
	if art then
		local mini = kit.make("Frame", {
			Name = "Art",
			Size = E.UDim2.fromOffset(34, 34),
			LayoutOrder = 1,
			Parent = line,
		}, { kit.corner(10) })
		ShopView.art(kit, mini, art, 10)
	end
	kit.text("Page", {
		Name = "Heading",
		Text = name,
		Size = E.UDim2.new(1, if art then -44 else 0, 0, 0),
		LayoutOrder = 2,
		Parent = line,
	})
	if note then
		kit.text("Body", {
			Name = "Note",
			Text = note,
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = root,
		})
	end
end

-- "✓ Owned"
-- What fits beside an owned product's price in `width` px: the pill's check mark goes first, then the
-- price itself.
function ShopView.ownedFits(price: string, label: string, width: number): (boolean, boolean)
	local cost = #price * 8.6 + 4
	local pill = #label * 7.4 + 16
	if cost + pill + 15 + APART <= width then
		return true, true
	end
	return cost + pill + APART <= width, false
end

local function ownedPill(kit: any, parent: any, label: string, check: boolean): any
	local E, ink = kit.env, Tokens.COLORS.OwnedInk
	local pill = kit.make("Frame", {
		Name = "Owned",
		AnchorPoint = E.Vector2.new(1, 0),
		BackgroundColor3 = kit.color(Tokens.tint(Tokens.COLORS.NewDot, kit.surface)),
		Position = E.UDim2.fromScale(1, 0),
		Size = E.UDim2.fromOffset(0, CARD.foot),
		AutomaticSize = E.Enum.AutomaticSize.X,
		Parent = parent,
	}, { kit.corner(nil), kit.padding(0, 8), kit.list(4, true) })
	if check then
		Glyphs.draw(kit, pill, "Check", 11, ink)
	end
	words(
		kit,
		"Min",
		{ Name = "Label", Text = label, TextColor3 = kit.color(ink), LayoutOrder = 2, Parent = pill }
	)
	return pill
end

-- The products of a category. on: open(id), picture(parent, id)
function ShopView.cards(
	kit: any,
	body: any,
	order: number,
	cards: { CardModel },
	width: number,
	on: { [string]: any }
)
	local E, C = kit.env, Tokens.COLORS
	local across = ShopView.cardsAcross(width)
	local each = (width - CARD.gap * (across - 1)) / across
	local lines = 2
	for _, m in cards do
		lines = math.max(lines, ShopView.lines(m.name, each - CARD.side * 2))
	end
	local nameTop = CARD.picture + 7
	local footTop = nameTop + lines * CARD.line + 5
	local grid = Parts.box(kit, body, "Products", order, {
		kit.make("UIGridLayout", {
			CellSize = E.UDim2.new(
				1 / across,
				-math.ceil(CARD.gap * (across - 1) / across),
				0,
				footTop + CARD.foot + 9
			),
			CellPadding = E.UDim2.fromOffset(CARD.gap, CARD.gap),
			SortOrder = E.Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, m in cards do
		local card = kit.make("TextButton", {
			Name = m.id,
			AutoButtonColor = false,
			BackgroundColor3 = kit.color(kit.surface.card),
			Text = "",
			LayoutOrder = i,
			Parent = grid,
		}, { kit.corner(Tokens.CORNER.Card) })
		kit.edge(card)
		-- the picture, over a soft light: round at the top, straight where the words start
		local shelf = kit.make("Frame", {
			Name = "Shelf",
			Size = E.UDim2.new(1, 0, 0, CARD.picture),
			Parent = card,
		}, { kit.corner(Tokens.CORNER.Card) })
		local light = if m.light then C.WearLight else C.ShelfLight
		local deep = if m.light then C.WearDeep else C.ShelfDeep
		shaded(kit, shelf, light, deep)
		local join = kit.make("Frame", {
			Name = "Foot",
			AnchorPoint = E.Vector2.new(0, 1),
			Position = E.UDim2.fromScale(0, 1),
			Size = E.UDim2.new(1, 0, 0, CARD.straight),
			Parent = shelf,
		})
		-- its light goes on from the shelf's at that height, so no line shows across the picture
		local down = 1 - CARD.straight / CARD.picture
		local function part(k: number): number
			return light[k] + (deep[k] - light[k]) * down
		end
		shaded(kit, join, { part(1), part(2), part(3) }, deep)
		local holder = kit.make("Frame", {
			Name = "Holder",
			BackgroundTransparency = 1,
			Position = E.UDim2.fromOffset(8, 4),
			Size = E.UDim2.new(1, -16, 1, -6),
			ZIndex = 2,
			Parent = shelf,
		})
		on.picture(holder, m.id)
		if m.new then
			chip(kit, shelf, "NewTag", "New", C.RoyalBlue, 0)
		end
		if m.remark then
			kit.text("Min", {
				Name = "Remark",
				AnchorPoint = E.Vector2.new(0, 1),
				BackgroundColor3 = kit.color(C.Shade),
				BackgroundTransparency = 0.3,
				Position = E.UDim2.fromScale(0, 1),
				TextColor3 = kit.color(C.White),
				TextXAlignment = E.Enum.TextXAlignment.Center,
				Text = m.remark,
				ZIndex = 3,
				Parent = shelf,
			})
		end
		kit.text("Body", {
			Name = "Label",
			AutomaticSize = E.Enum.AutomaticSize.None,
			Font = bold(kit),
			Position = E.UDim2.fromOffset(CARD.side, nameTop),
			Size = E.UDim2.new(1, -CARD.side * 2, 0, lines * CARD.line),
			TextYAlignment = E.Enum.TextYAlignment.Top,
			Text = m.name,
			Parent = card,
		})
		local foot = kit.make("Frame", {
			Name = "Price",
			BackgroundTransparency = 1,
			Position = E.UDim2.fromOffset(CARD.side, footTop),
			Size = E.UDim2.new(1, -CARD.side * 2, 0, CARD.foot),
			Parent = card,
		})
		local priced, check = true, true
		if m.owned then
			priced, check = ShopView.ownedFits(m.price, m.owned, each - CARD.side * 2)
		end
		kit.text("Title", {
			Name = "Amount",
			Visible = priced,
			AutomaticSize = E.Enum.AutomaticSize.None,
			Size = E.UDim2.fromScale(1, 1),
			TextWrapped = false,
			TextColor3 = kit.color(if m.owned then C.PriceOwned else kit.surface.ink),
			TextYAlignment = E.Enum.TextYAlignment.Center,
			Text = m.price,
			Parent = foot,
		})
		if m.owned then
			ownedPill(kit, foot, m.owned, check)
		end
		Parts.onTap(kit, card, function()
			on.open(m.id)
		end)
	end
end

-- Where a piece just bought for the home is. `placed` is the server's word on it: false when every
-- place for it was taken (a home has two walls for pictures and one tabletop, and 13 wall pieces to
-- buy), so it waits in the Home app; nil from a server that doesn't say.
-- `without` (Home buying): the home they live in, if it has no place for such a piece at all.
function ShopView.inHome(item: any, placed: boolean?, without: string?): string
	if placed ~= false then
		return "It's in your home now."
	elseif without then
		return `{without} has no place for it, so it's in storage.`
	elseif item.decor == "Wall" then
		return "Your walls are full, so swap it in from the Home app."
	elseif item.decor == "Tabletop" then
		return "Your tabletop is taken, so swap it in from the Home app."
	end
	return "Put it in place from the Home app."
end

-- (Home buying) Said before they pay: the home they live in has no place for the piece. `short`: where
-- there's room for one line only.
function ShopView.noPlace(home: string, short: boolean?): string
	return `{home} has no place for this.{if short then "" else " It would go to your storage."}`
end

return ShopView
