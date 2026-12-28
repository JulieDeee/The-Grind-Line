--!strict
-- The main button of a page in Shopping (Buy, Wear, Use this wallpaper), kept at the foot of the
-- screen on a short phone (QA, 2026-12-27). A page's button comes under its picture and words, and on
-- a sideways phone that was the very bottom edge: only a strip of it showed, and a tap there hit the
-- phone's home bar instead. On a short phone the button now has its own bar above the home bar, in
-- view however long the page is; the page scrolls behind it. Where the page is tall enough for its
-- button (a computer, a tablet, the largest upright phones), nothing changes.
-- Built with the kit, so Lune checks it off Studio.

local ActionBar = {}

ActionBar.TALL = 480 -- a page at least this high (design px) shows its own button without scrolling
ActionBar.BUTTON = 48
local ABOVE, BELOW = 8, 8 -- around the button (BELOW also keeps a thumb off the home bar)
ActionBar.HEIGHT = ABOVE + ActionBar.BUTTON + BELOW
local GAP, FOOT = 10, 10 -- between the phone's cards, and under the last one (PhoneController's list)

-- How the phone is zoomed at `inst` (its UIScale): a measured size is divided by this.
function ActionBar.zoom(inst: any): number
	local z = 1
	local node = inst
	while node do
		local s = node:FindFirstChildOfClass("UIScale")
		if s then
			z *= s.Scale
		end
		node = node.Parent
	end
	return if z > 0 then z else 1
end

-- The height the page shows at once, in design px. 0: not measured yet.
function ActionBar.pageHeight(body: any): number
	return math.floor(body.AbsoluteSize.Y / ActionBar.zoom(body) + 0.5)
end

function ActionBar.needed(height: number): boolean
	return height > 0 and height < ActionBar.TALL
end

-- What shows above the bar on a page this high.
function ActionBar.room(height: number): number
	return height - ActionBar.HEIGHT
end

-- The bar over the foot of `body`, in the app's view beside it. Returns where the button goes (a
-- button there fills it). The caller takes the bar down (`close`) before it draws again.
-- `look`: a light page's bar (the Home app), and how tall its buttons are; without it, Shopping's.
function ActionBar.open(kit: any, body: any, look: { light: boolean?, button: number? }?): (any, () -> ())
	local E = kit.env
	local light = look ~= nil and look.light == true
	local tall = look and look.button or ActionBar.BUTTON
	local high = ABOVE + tall + BELOW
	local left = body.Position.X.Offset -- (the bigger sideways phone's strip of buttons)
	local under = -(body.Position.Y.Offset + body.Size.Y.Offset) -- (the home bar's place, if it has one)
	local bar = kit.make("Frame", {
		Name = "ActionBar",
		AnchorPoint = E.Vector2.new(0, 1),
		Position = E.UDim2.new(0, left, 1, 0),
		Size = E.UDim2.new(1, -left, 0, high + under),
		BackgroundColor3 = kit.color(
			if light then kit.tokens.COLORS.White else kit.tokens.COLORS.CharcoalDeep
		),
		BorderSizePixel = 0,
		Active = true, -- (a tap beside the button doesn't press what's behind)
		ZIndex = 2, -- over the page, under the home bar and the purchase sheet
		Parent = body.Parent,
	}, {
		kit.make("Frame", {
			Name = "Edge",
			Size = E.UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = kit.color(
				if light then kit.surface.divider else kit.tokens.COLORS.DividerDark
			),
			BorderSizePixel = 0,
		}),
	})
	local place = kit.make("Frame", {
		Name = "Place",
		Position = E.UDim2.fromOffset(14, ABOVE),
		Size = E.UDim2.new(1, -28, 0, tall),
		BackgroundTransparency = 1,
		Parent = bar,
	})
	-- the page scrolls on until its last card is clear of the bar
	kit.make("Frame", {
		Name = "BarRoom",
		LayoutOrder = 1000,
		Size = E.UDim2.new(1, 0, 0, high - FOOT),
		BackgroundTransparency = 1,
		Parent = body,
	})
	return place, function()
		bar:Destroy()
	end
end

-- The most a picture can take so that `under` px of what follows it still show above the bar.
function ActionBar.picture(height: number, under: number, most: number, least: number): number
	return math.clamp(ActionBar.room(height) - 4 - GAP - under, least, most)
end

return ActionBar
