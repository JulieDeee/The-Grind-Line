--!strict
-- Shopping's flat clothes (a classic shirt or pants template: Lifestyle's Shirt2D and Pants2D) shown
-- worn, on a plain grey figure, instead of a flat square of their cloth (Executive Development,
-- 2026-12-23). The figure is Roblox's standard body cut down to what the piece covers, like a shop's
-- dress form: a plain neck, no head, face or hair, and only that one piece on it. Under jeans stand
-- plain shoes: a pair of legs that just ends at the cuffs reads as shorts.
--
-- Kept light for small phones:
--   * the figure is made once per visit; each card copies only the few parts it needs;
--   * a card gets its copy once it has been on screen for a moment, so a quick flick through the
--     list makes none, and drops it again when it's scrolled well away;
--   * it stands still, so the phone draws it once.
-- The flat picture stays until the clothing's art has come and the figure has had time to be drawn
-- (HOLD), and for good if the art doesn't come or the body can't wear it.
--
-- Fashion's conditions (2026-12-23): the body comes from an empty description, never the player's own
-- or one of Roblox's modern bodies (those never show classic clothing); every body colour is set, a
-- mid-grey that stands apart from the cream tee, the dark jacket and the shelf; and the words about
-- what the player can wear still come from the player's own character, never from this figure.
--
-- Nothing here runs when the module loads, so Lune can test the sums.

type RGB = { number }

local WornView = {}

WornView.NEAR = 40 -- a card this close to the list's window gets its figure (UI pixels)
WornView.FAR = 120 -- and keeps it until it's this far out
WornView.SETTLE = 0.12 -- seconds a card is near before its figure is made
WornView.FOV = 16 -- narrow, so the near side doesn't look bigger than the far one
WornView.ROOM = 1.14 -- the space left around the figure, so no cuff or hem is cut
-- Seconds the figure stands unseen before the flat picture goes. This is a wait, not a check: Roblox
-- doesn't tell us when a figure has been drawn. On a PC in Studio (2026-12-23) a new one was first drawn,
-- already dressed, about half a second after it was made; the rest is for a slow phone (Fashion).
WornView.HOLD = 2

-- pale enough to stand clear of the shelf and of dark clothes, greyer than the cream shirt
local SKIN: RGB = { 178, 182, 190 }
-- degrees the arms and legs stand away from the middle, turned at the shoulder and the hip (the legs
-- so that jeans don't read as one block)
local ARM_OUT, LEG_OUT = 5, 3
local TOE_OUT = 6 -- degrees each shoe points outward
-- Seen from just above and a little to the side of the chest's patch (the figure faces -Z); jeans
-- from further round, so both legs show.
local FROM: { [string]: RGB } = {
	Shirt2D = { -0.2, 0.08, -1 },
	Pants2D = { -0.42, 0.1, -1 },
}

WornView.PARTS = {
	Shirt2D = {
		"UpperTorso",
		"LowerTorso",
		"LeftUpperArm",
		"LeftLowerArm",
		"LeftHand",
		"RightUpperArm",
		"RightLowerArm",
		"RightHand",
	},
	Pants2D = {
		"LowerTorso",
		"LeftUpperLeg",
		"LeftLowerLeg",
		"LeftFoot",
		"RightUpperLeg",
		"RightLowerLeg",
		"RightFoot",
	},
} :: { [string]: { string } }

export type Shoe = { wide: number, tall: number, heel: number, toe: number }

-- A plain shoe under a cuff `width` across and `depth` front to back: a little narrower than the cuff,
-- its heel (how far back it goes from the leg's middle) hidden under it and its round toe (how far
-- forward the toe's own middle is; it's `wide` across) showing in front.
function WornView.shoe(width: number, depth: number): Shoe
	return { wide = width * 0.86, tall = width * 0.36, heel = depth * 0.42, toe = depth * 0.4 }
end

-- Can this product be shown worn? Only a flat piece whose art is made.
function WornView.can(item: any): boolean
	return type(item) == "table"
		and type(item.art) == "string"
		and item.art ~= ""
		and WornView.PARTS[item.look] ~= nil
end

-- Should a card have its figure? `top` and `height` are the card's on the screen, `from` and `window`
-- the list's. A card that `has` one keeps it a little longer, so it isn't made again and again.
function WornView.wanted(top: number, height: number, from: number, window: number, has: boolean): boolean
	local margin = if has then WornView.FAR else WornView.NEAR
	return height > 0 and top + height > from - margin and top < from + window + margin
end

-- How far the camera stands from the middle of a figure this wide, tall and deep, seen from the
-- direction `from`, to show every corner of it in a picture `shape` times as wide as it's tall.
function WornView.distance(wide: number, tall: number, deep: number, from: RGB, shape: number): number
	local long = math.sqrt(from[1] ^ 2 + from[2] ^ 2 + from[3] ^ 2)
	local fx, fy, fz = from[1] / long, from[2] / long, from[3] / long
	-- the picture's own right and up
	local flat = math.sqrt(fx ^ 2 + fz ^ 2)
	local rx, rz = fz / flat, -fx / flat
	local ux, uy, uz = fy * rz, fz * rx - fx * rz, -fy * rx
	local half = math.tan(math.rad(WornView.FOV / 2))
	local far = 0
	for _, x in { -wide / 2, wide / 2 } do
		for _, y in { -tall / 2, tall / 2 } do
			for _, z in { -deep / 2, deep / 2 } do
				local across = math.abs(x * rx + z * rz) / shape
				local up = math.abs(x * ux + y * uy + z * uz)
				local toward = x * fx + y * fy + z * fz
				far = math.max(far, math.max(across, up) * WornView.ROOM / half + toward)
			end
		end
	end
	return far
end

----------------------------------------------------------------------------------------------------
-- The figure
----------------------------------------------------------------------------------------------------

local standard: Model? = nil -- the whole standard body, made once
local making = false

local function body(): Model?
	while making do
		task.wait(0.05)
	end
	if standard then
		return standard
	end
	making = true
	local ok, made = pcall(function()
		local grey = Color3.fromRGB(SKIN[1], SKIN[2], SKIN[3])
		local plain = Instance.new("HumanoidDescription")
		for _, limb in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
			(plain :: any)[`{limb}Color`] = grey
		end
		return game:GetService("Players")
			:CreateHumanoidModelFromDescriptionAsync(plain, Enum.HumanoidRigType.R15)
	end)
	making = false
	if ok then
		standard = made
	end
	return standard
end

-- Has this art come? (A figure whose shirt never loads would stand there bare.)
local function loaded(clothing: Instance): boolean
	local ok, came = pcall(function()
		local good = false
		game:GetService("ContentProvider"):PreloadAsync({ clothing }, function(_, status)
			good = status == Enum.AssetFetchStatus.Success
		end)
		return good
	end)
	return ok and came
end

-- Turns a limb about its top end by `degrees`, seen from the front.
local function turnOut(figure: Model, side: string, limb: { string }, degrees: number)
	local upper = figure:FindFirstChild(side .. limb[1])
	if not (upper and upper:IsA("BasePart")) then
		return
	end
	local top = CFrame.new(upper.Position + Vector3.new(0, upper.Size.Y / 2, 0))
	local swing = top
		* CFrame.Angles(0, 0, math.rad(if side == "Left" then -degrees else degrees))
		* top:Inverse()
	for _, name in limb do
		local part = figure:FindFirstChild(side .. name)
		if part and part:IsA("BasePart") then
			part.CFrame = swing * part.CFrame
		end
	end
end

-- A bare part of the figure: the neck and the shoes, which no clothing covers.
local function plain(name: string, shape: Enum.PartType, size: Vector3, at: CFrame, figure: Model)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	-- a cylinder's length lies along X, so it's stood up
	part.CFrame = if shape == Enum.PartType.Cylinder then at * CFrame.Angles(0, 0, math.rad(90)) else at
	part.Color = Color3.fromRGB(SKIN[1], SKIN[2], SKIN[3])
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CastShadow = false
	part.Parent = figure
end

-- A copy of the body with only the parts the piece covers, wearing it; nil if this body can't show
-- it (`blocked`: Util/ClassicFit) or its art doesn't come.
local function dressed(look: string, art: string, blocked: (Model, string) -> boolean): Model?
	local whole = body()
	if not whole or blocked(whole, look) then
		return nil
	end
	local clothing: Instance
	if look == "Pants2D" then
		local pants = Instance.new("Pants")
		pants.PantsTemplate = art
		clothing = pants
	else
		local shirt = Instance.new("Shirt")
		shirt.ShirtTemplate = art
		clothing = shirt
	end
	if not loaded(clothing) then
		clothing:Destroy()
		return nil
	end
	local grey = Color3.fromRGB(SKIN[1], SKIN[2], SKIN[3])
	local keep = {}
	for _, name in WornView.PARTS[look] do
		keep[name] = true
	end
	local figure = Instance.new("Model")
	figure.Name = "Worn"
	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.RigType = Enum.HumanoidRigType.R15
	for _, child in whole:GetChildren() do
		if child:IsA("BasePart") and keep[child.Name] then
			local part = child:Clone()
			for _, inside in part:GetDescendants() do
				if not inside:IsA("Attachment") and not inside:IsA("WrapTarget") then
					inside:Destroy()
				end
			end
			part.Color = grey
			part.Anchored = true
			part.CastShadow = false
			part.Parent = figure
		end
	end
	for _, side in { "Left", "Right" } do
		turnOut(figure, side, { "UpperArm", "LowerArm", "Hand" }, ARM_OUT)
		turnOut(figure, side, { "UpperLeg", "LowerLeg", "Foot" }, LEG_OUT)
	end
	local chest = figure:FindFirstChild("UpperTorso")
	if chest and chest:IsA("BasePart") then
		plain(
			"Neck",
			Enum.PartType.Cylinder,
			Vector3.new(0.5, 0.8, 0.8),
			CFrame.new(chest.Position + Vector3.new(0, chest.Size.Y / 2 + 0.2, 0)),
			figure
		)
	end
	-- the cloth's hem is painted on the body's own feet, so the shoes stand under them
	for _, side in { "Left", "Right" } do
		local cuff = figure:FindFirstChild(side .. "Foot")
		if cuff and cuff:IsA("BasePart") then
			local s = WornView.shoe(cuff.Size.X, cuff.Size.Z)
			local under = cuff.CFrame * Vector3.new(0, -cuff.Size.Y / 2, 0) - Vector3.new(0, s.tall / 2, 0)
			local at = CFrame.new(under)
				* CFrame.Angles(0, math.rad(if side == "Left" then TOE_OUT else -TOE_OUT), 0)
			plain(
				"Shoe",
				Enum.PartType.Block,
				Vector3.new(s.wide, s.tall, s.heel + s.toe),
				at * CFrame.new(0, 0, (s.heel - s.toe) / 2),
				figure
			)
			plain(
				"Toe",
				Enum.PartType.Cylinder,
				Vector3.new(s.tall, s.wide, s.wide),
				at * CFrame.new(0, 0, -s.toe),
				figure
			)
		end
	end
	local colors = Instance.new("BodyColors")
	for _, limb in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		(colors :: any)[`{limb}Color3`] = grey
	end
	colors.Parent = figure
	humanoid.Parent = figure
	clothing.Parent = figure
	return figure
end

local function viewOf(figure: Model, look: string): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.Name = "Worn"
	view.ZIndex = 0 -- under the product page's band
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundTransparency = 1
	view.ImageTransparency = 0.99 -- drawn, but not seen until its clothing is on
	view.Ambient = Color3.fromRGB(165, 168, 175)
	view.LightColor = Color3.fromRGB(255, 252, 245)
	view.LightDirection = Vector3.new(-0.6, -1, 0.8)
	figure.Parent = view
	local middle, size = figure:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = WornView.FOV
	local side = FROM[look]
	local from = Vector3.new(side[1], side[2], side[3]).Unit
	-- as large as the card's shape lets it be
	local function frame()
		local at = view.AbsoluteSize
		local shape = if at.X > 0 and at.Y > 0 then at.X / at.Y else 1
		local far = WornView.distance(size.X, size.Y, size.Z, side, shape)
		camera.CFrame = CFrame.lookAt(middle.Position + from * far, middle.Position)
	end
	frame()
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(frame)
	camera.Parent = view
	view.CurrentCamera = camera
	return view
end

----------------------------------------------------------------------------------------------------
-- On a card
----------------------------------------------------------------------------------------------------

-- Shows `item` worn in `tile` while the tile is on screen; `flat` is its flat picture, hidden
-- once the figure is dressed. `blocked` is Util/ClassicFit's. Does nothing for a product that can't be
-- shown worn.
function WornView.attach(tile: GuiObject, item: any, flat: GuiObject, blocked: (Model, string) -> boolean)
	if not WornView.can(item) then
		return
	end
	task.defer(function()
		local scroller = tile:FindFirstAncestorWhichIsA("ScrollingFrame")
		local view: ViewportFrame? = nil
		local near = false
		local turn = 0 -- goes up whenever the card comes near or leaves, so an old wait gives up
		local watch: RBXScriptConnection? = nil

		local function show(mine: number)
			task.wait(WornView.SETTLE)
			if mine ~= turn or view or not tile:IsDescendantOf(game) then
				return
			end
			local figure = dressed(item.look, item.art, blocked)
			if not figure then
				return
			end
			if mine ~= turn or view or not tile:IsDescendantOf(game) then
				figure:Destroy()
				return
			end
			local made = viewOf(figure, item.look)
			made.Parent = tile
			view = made
			task.wait(WornView.HOLD)
			if view == made then
				made.ImageTransparency = 0
				flat.Visible = false
			end
		end

		local function check()
			local wanted = true
			if scroller then
				wanted = WornView.wanted(
					tile.AbsolutePosition.Y,
					tile.AbsoluteSize.Y,
					scroller.AbsolutePosition.Y,
					scroller.AbsoluteSize.Y,
					near
				)
			end
			if wanted == near then
				return
			end
			near = wanted
			turn += 1
			if wanted then
				task.spawn(show, turn)
			elseif view then
				view:Destroy()
				view = nil
				flat.Visible = true
			end
		end

		if not tile:IsDescendantOf(game) then
			return
		end
		if scroller then
			watch = scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(check)
		end
		tile:GetPropertyChangedSignal("AbsolutePosition"):Connect(check)
		tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(check)
		tile.Destroying:Once(function()
			turn += 1
			if watch then
				watch:Disconnect()
			end
		end)
		check()
	end)
end

return WornView
