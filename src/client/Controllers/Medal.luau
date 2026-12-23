--!strict
-- An achievement medal (Milestone 5A.5).
--   Medal.new(parent, achievement, size, locked, onDark) -> Frame  (size x size*1.25: ribbon above
--   the disc). `onDark`: on a charcoal page a locked medal is dimmer, so the earned ones stand out.
-- (2026-12-22) A medal with one of Julie's pictures (Config/MedalArt) shows the picture, whole and
-- never cut to a circle, since her medals have different outlines; locked, it shows the picture's
-- grey copy with the lock on top. A medal without a picture is drawn as before, with a few frames,
-- a gradient and strokes: colours from the rarity (Config/Achievements RARITIES): bronze, silver,
-- gold, and purple and platinum for the elite. A locked drawn medal is plain grey with the lock.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local MedalArt = require(ReplicatedStorage.Shared.Config.MedalArt)
local Theme = require(ReplicatedStorage.Shared.Theme)

local Medal = {}

-- The picture's square, as a share of `size`. Every finished picture has its medal 97% as tall as the
-- square (tools/medals), so at this size the medal fills the frame top to bottom and never leaves it.
local PICTURE = 1.28

-- Does this medal show a picture (locked or not)?
function Medal.hasPicture(id: string, locked: boolean): boolean
	local art = MedalArt[id]
	if not art then
		return false
	end
	return if locked then art.locked ~= nil else true
end

local LOCKED: Achievements.MedalStyle = {
	name = "Locked",
	face = { { 241, 243, 246 }, { 214, 219, 226 }, { 178, 186, 198 } },
	rim = { 160, 170, 184 },
	ribbon = { { 196, 203, 212 }, { 172, 181, 193 } },
	ink = { 128, 140, 158 },
}

local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

-- How far a locked medal fades on a charcoal page, and the card it fades into.
local FADE = 0.38
local CHARCOAL = Color3.fromRGB(31, 33, 38)

local function circle(parent: Instance, name: string, size: number, color: Color3): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(size, size)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	f.Parent = parent
	return f
end

-- One tail of the ribbon: a strip hanging from the disc's top, tilted out, with a notched end.
local function tail(parent: Instance, x: number, width: number, height: number, angle: number, color: Color3)
	local strip = Instance.new("Frame")
	strip.Name = "Ribbon"
	strip.AnchorPoint = Vector2.new(0.5, 0)
	strip.Position = UDim2.fromOffset(x, 0)
	strip.Size = UDim2.fromOffset(width, height)
	strip.Rotation = angle
	strip.BackgroundColor3 = color
	strip.BorderSizePixel = 0
	strip.Parent = parent
	-- a pale stripe down the middle
	local stripe = Instance.new("Frame")
	stripe.AnchorPoint = Vector2.new(0.5, 0)
	stripe.Position = UDim2.fromScale(0.5, 0)
	stripe.Size = UDim2.new(0, math.max(1, math.floor(width * 0.22)), 1, 0)
	stripe.BackgroundColor3 = Color3.new(1, 1, 1)
	stripe.BackgroundTransparency = 0.55
	stripe.BorderSizePixel = 0
	stripe.Parent = strip
end

-- The lock on a locked medal: a white disc at the bottom right with a padlock drawn in it (no
-- emoji, which looks different on every device).
local function lockBadge(root: Frame, size: number, onDark: boolean?)
	local d = math.max(12, math.floor(size * 0.36))
	local badge =
		circle(root, "Lock", d, Color3.fromRGB(255, 255, 255):Lerp(CHARCOAL, if onDark then 0.3 else 0))
	badge.Position = UDim2.fromOffset(size * 0.84, math.floor(size * 1.25) - size * 0.16)
	badge.ZIndex = 3
	local slate = Color3.fromRGB(71, 85, 105)
	local shackle = Instance.new("Frame")
	shackle.Name = "Shackle"
	shackle.AnchorPoint = Vector2.new(0.5, 0)
	shackle.Position = UDim2.fromScale(0.5, 0.18)
	shackle.Size = UDim2.fromScale(0.36, 0.42)
	shackle.BackgroundTransparency = 1
	shackle.ZIndex = 3
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0.5, 0)
	round.Parent = shackle
	local stroke = Instance.new("UIStroke")
	stroke.Color = slate
	stroke.Thickness = math.max(1, d / 11)
	stroke.Parent = shackle
	shackle.Parent = badge
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.fromScale(0.5, 0.42)
	body.Size = UDim2.fromScale(0.52, 0.38)
	body.BackgroundColor3 = slate
	body.BorderSizePixel = 0
	body.ZIndex = 4
	local bodyRound = Instance.new("UICorner")
	bodyRound.CornerRadius = UDim.new(0, math.max(1, math.floor(d / 10)))
	bodyRound.Parent = body
	body.Parent = badge
end

-- One of Julie's pictures, whole, centred on where the drawn medal would be.
local function picture(root: Frame, image: string, size: number, fade: number)
	local side = math.floor(size * PICTURE)
	local pic = Instance.new("ImageLabel")
	pic.Name = "Picture"
	pic.AnchorPoint = Vector2.new(0.5, 0.5)
	pic.Position = UDim2.fromScale(0.5, 0.5)
	pic.Size = UDim2.fromOffset(side, side)
	pic.BackgroundTransparency = 1
	pic.Image = image
	pic.ImageTransparency = fade
	pic.ScaleType = Enum.ScaleType.Fit
	pic.Parent = root
end

function Medal.new(
	parent: Instance?,
	a: Achievements.Achievement,
	size: number,
	locked: boolean,
	onDark: boolean?
): Frame
	local style = if locked then LOCKED else Achievements.RARITIES[a.rarity]
	local root = Instance.new("Frame")
	root.Name = "Medal"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(size, math.floor(size * 1.25))

	local art = MedalArt[a.id]
	local image = if art then (if locked then art.locked else art.image) else nil
	if image then
		picture(root, image, size, if locked and onDark then FADE else 0)
		if locked then
			lockBadge(root, size, onDark)
		end
		root.Parent = parent
		return root
	end

	-- The ribbon: two tails behind the disc, up to the top edge.
	local ribbonH = math.floor(size * 0.62)
	local ribbonW = math.floor(size * 0.3)
	tail(root, size * 0.36, ribbonW, ribbonH, 14, rgb(style.ribbon[1]))
	tail(root, size * 0.64, ribbonW, ribbonH, -14, rgb(style.ribbon[2]))

	-- The disc: a rim, the metal face with its sheen, a struck inner ring and the emblem.
	local discY = math.floor(size * 1.25) - size / 2
	local rim = circle(root, "Disc", size, rgb(style.rim))
	rim.Position = UDim2.fromOffset(size / 2, discY)
	local face = circle(rim, "Face", math.floor(size * 0.88), Color3.new(1, 1, 1))
	face.Position = UDim2.fromScale(0.5, 0.5)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 55
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(style.face[1])),
		ColorSequenceKeypoint.new(0.45, rgb(style.face[2])),
		ColorSequenceKeypoint.new(1, rgb(style.face[3])),
	})
	gradient.Parent = face
	local ring = circle(face, "Ring", math.floor(size * 0.7), Color3.new(1, 1, 1))
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.BackgroundTransparency = 1
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Color = rgb(if not locked and a.rarity == "Elite" then style.rim else style.ink)
	ringStroke.Transparency = if locked then 0.6 else 0.45
	ringStroke.Thickness = math.max(1, size / 40)
	ringStroke.Parent = ring

	local emblem = Instance.new("TextLabel")
	emblem.Name = "Emblem"
	emblem.AnchorPoint = Vector2.new(0.5, 0.5)
	emblem.Position = UDim2.fromScale(0.5, 0.5)
	emblem.Size = UDim2.fromScale(0.9, 0.9)
	emblem.BackgroundTransparency = 1
	emblem.Font = Theme.Fonts.Heavy
	emblem.Text = a.emblem
	emblem.TextColor3 = rgb(style.ink)
	-- (work medals) four figures ("1000") smaller, as wide as three: inside the struck ring (0.7)
	emblem.TextSize =
		math.floor(size * (if #a.emblem >= 4 then 0.23 elseif #a.emblem >= 3 then 0.3 else 0.38))
	emblem.Parent = face

	-- Elite: a small star over the number.
	if not locked and a.rarity == "Elite" then
		local star = Instance.new("TextLabel")
		star.Name = "Star"
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Position = UDim2.fromScale(0.5, 0.2)
		star.Size = UDim2.fromScale(0.4, 0.2)
		star.BackgroundTransparency = 1
		star.Font = Theme.Fonts.Heavy
		star.Text = "★"
		star.TextColor3 = rgb(style.rim)
		star.TextSize = math.floor(size * 0.16)
		star.Parent = face
	end

	if locked then
		lockBadge(root, size, onDark)
	end

	root.Parent = parent
	return root
end

return Medal
