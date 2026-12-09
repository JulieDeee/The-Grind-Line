--!strict
-- Rounded, natural-looking yard trees in the style of the art reference: a tapered trunk, a few
-- branches, and a full crown made of soft leafy masses in three greens (lighter on top where the
-- sun hits, deeper underneath). Only the trunk blocks players.
--
-- Each shape is built once, merged per color, and cloned for every tree that uses it.

local Build = require(script.Parent.Build)

local Trees = {}

export type Kind = "Shade" | "Oval"

local LEAF_DARK = Color3.fromRGB(108, 152, 70)
local LEAF_MID = Color3.fromRGB(136, 178, 82)
local LEAF_SUN = Color3.fromRGB(166, 202, 96)
local BARK = Color3.fromRGB(100, 76, 58)
local LEAF_FINISH: Build.Finish = { material = Enum.Material.Grass } -- matte, leafy surface
local BARK_FINISH: Build.Finish = { material = Enum.Material.SmoothPlastic }

local cache: { [string]: Model } = {}

-- A cylinder from a to b (Roblox cylinders run along their X axis).
local function limb(parent: Instance, name: string, a: Vector3, b: Vector3, thick: number): BasePart
	local mid = (a + b) / 2
	return Build.part(
		parent,
		name,
		Vector3.new((b - a).Magnitude, thick, thick),
		CFrame.lookAt(mid, b) * CFrame.Angles(0, math.rad(90), 0),
		{ color = BARK, finish = BARK_FINISH, shape = Enum.PartType.Cylinder }
	)
end

-- Builds one tree 20 studs tall with its base at the origin.
local function make(kind: Kind, seed: number): Model
	local rng = Random.new(seed)
	local m = Instance.new("Model")
	m.Name = "Tree"
	local H = 20
	local oval = kind == "Oval"
	local trunkTop = H * (if oval then 0.36 else 0.4)
	local crownY = H * (if oval then 0.64 else 0.62)
	local R = H * (if oval then 0.2 else 0.29) -- crown radius across
	local RY = H * (if oval then 0.33 else 0.25) -- crown radius up and down
	local trunkW = if oval then 0.9 else 1.4

	-- trunk: a wide flared base and a slimmer, slightly leaning upper part
	local lean = Vector3.new(rng:NextNumber(-0.4, 0.4), 0, rng:NextNumber(-0.4, 0.4))
	local wood = {}
	table.insert(
		wood,
		limb(m, "Trunk", Vector3.new(0, -0.3, 0), Vector3.new(0, trunkTop * 0.55, 0), trunkW * 0.95)
	)
	table.insert(
		wood,
		limb(m, "Trunk", Vector3.new(0, trunkTop * 0.5, 0), Vector3.new(0, trunkTop, 0) + lean, trunkW * 0.95)
	)
	local top = Vector3.new(0, trunkTop, 0) + lean
	-- branches reaching up and out into the crown
	local branches = if oval then 3 else 4
	for i = 1, branches do
		local ang = (i / branches) * math.pi * 2 + rng:NextNumber(-0.4, 0.4)
		local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
		local tip = Vector3.new(0, crownY + rng:NextNumber(-1, 1.5), 0) + out * R * rng:NextNumber(0.45, 0.65)
		table.insert(wood, limb(m, "Branch", top - Vector3.new(0, 0.6, 0), tip, trunkW * 0.42))
	end
	local trunk = Build.merge(m, "Trunk", wood, true)

	-- crown: a core mass plus leafy clumps spread over an ellipsoid shell
	local sun, mid, dark = {}, {}, {}
	local function clump(pos: Vector3, size: number)
		local h = (pos.Y - crownY) / RY -- -1 bottom .. 1 top
		local list = if h > 0.25 then sun elseif h < -0.3 then dark else mid
		local p = Build.part(m, "Leaves", Vector3.new(size, size * 0.92, size), CFrame.new(pos), {
			color = if list == sun then LEAF_SUN elseif list == dark then LEAF_DARK else LEAF_MID,
			finish = LEAF_FINISH,
			shape = Enum.PartType.Ball,
			collide = false,
		})
		table.insert(list, p)
	end
	clump(Vector3.new(0, crownY, 0), math.min(R, RY) * 1.5)
	local count = if oval then 16 else 22
	for i = 1, count do
		-- even-ish spread over the shell (golden-angle spiral), jittered
		local t = (i - 0.5) / count
		local y = 1 - 2 * t
		local r = math.sqrt(1 - y * y)
		local a = i * 2.39996 + rng:NextNumber(-0.3, 0.3)
		local shell = rng:NextNumber(0.6, 0.82)
		local pos =
			Vector3.new(math.cos(a) * r * R * shell, crownY + y * RY * shell, math.sin(a) * r * R * shell)
		clump(pos, math.min(R, RY) * rng:NextNumber(0.7, 0.95))
	end
	local leaves = {}
	for _, group in { sun, mid, dark } do
		if #group > 0 then
			table.insert(leaves, Build.merge(m, "Leaves", group))
		end
	end
	for _, l in leaves do
		if l:IsA("BasePart") then
			l.CanCollide = false
			l.CanQuery = false
		end
	end
	if trunk:IsA("BasePart") then
		trunk.CanCollide = true
	end
	m.WorldPivot = CFrame.new()
	return m
end

-- Places a tree with its base at cf. height in studs (default 20); variant picks one of a few
-- shapes so a row of trees doesn't repeat.
function Trees.place(parent: Instance, kind: Kind, cf: CFrame, height: number?, variant: number?): Model
	local key = kind .. (variant or 1)
	local source = cache[key]
	if not source or not source.Parent then
		source = make(kind, (variant or 1) * 97 + (if kind == "Oval" then 5 else 0))
		source.Parent = game:GetService("ServerStorage")
		cache[key] = source
	end
	local tree = source:Clone()
	tree.Name = if kind == "Oval" then "OvalTree" else "ShadeTree"
	tree:ScaleTo((height or 20) / 20)
	tree:PivotTo(cf)
	tree.Parent = parent
	return tree
end

-- Clears the shapes built so far (they live in ServerStorage while a scene is built).
function Trees.resetCache()
	for _, m in cache do
		m:Destroy()
	end
	table.clear(cache)
end

return Trees
