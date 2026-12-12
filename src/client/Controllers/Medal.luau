--!strict
-- An achievement medal drawn with a few frames, a gradient and strokes (Milestone 5A.5): no images,
-- so every medal costs nothing to load and any new achievement gets one from its config.
--   Medal.new(parent, achievement, size, locked) -> Frame  (size x size*1.25: ribbon above the disc)
-- Colors come from the rarity (Config/Achievements RARITIES): bronze, silver, gold, and purple and
-- platinum for the elite. A locked medal is plain grey with a small lock.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local Theme = require(ReplicatedStorage.Shared.Theme)

local Medal = {}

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

function Medal.new(parent: Instance?, a: Achievements.Achievement, size: number, locked: boolean): Frame
	local style = if locked then LOCKED else Achievements.RARITIES[a.rarity]
	local root = Instance.new("Frame")
	root.Name = "Medal"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(size, math.floor(size * 1.25))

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
	emblem.TextSize = math.floor(size * (if #a.emblem >= 3 then 0.3 else 0.38))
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
		local badge = circle(root, "Lock", math.floor(size * 0.36), Color3.fromRGB(255, 255, 255))
		badge.Position = UDim2.fromOffset(size * 0.84, math.floor(size * 1.25) - size * 0.16)
		local lock = Instance.new("TextLabel")
		lock.BackgroundTransparency = 1
		lock.Size = UDim2.fromScale(1, 1)
		lock.Text = "🔒"
		lock.TextSize = math.floor(size * 0.2)
		lock.Parent = badge
	end

	root.Parent = parent
	return root
end

return Medal
