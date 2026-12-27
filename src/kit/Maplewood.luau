--!strict
-- Maplewood's houses, built in Studio from the kit and saved in the place (Workspace.Maplewood).
--
-- The map (tools/build-map.luau -> Workspace.Map) keeps each lot's job sites, front walk and
-- mailbox. This adds, per lot: the house, a one-car garage at the end of the driveway, a short walk
-- up to the porch steps, soft shading, and 2 to 5 trees (front and back yard together, a fixed
-- random pick per lot). Three designs repeat along the streets; every house has its own colors.
--
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Maplewood).build(); kit:Destroy()

local Build = require(script.Parent.Build)
local Colonial = require(script.Parent.Colonial)
local Home = require(script.Parent.Home)
local MaplewoodLots = require(script.Parent.MaplewoodLots)
local Scene = require(script.Parent.Scene)
local Shade = require(script.Parent.Shade)

local Maplewood = {}

local V = Vector3.new
local P = Build.Palette

-- Lot-local coordinates: x across the lot from its west edge, z back from the sidewalk. They match
-- tools/build-map.luau buildLot: lawn x 2-46 from z 1, front walk x 20-25 z 1-34, driveway x 48-62
-- z 0-46. Which house goes where, and its flower beds, are in MaplewoodLots (shared with the map). The lot frame is read from each lot's Lawn part.
local WALK_X0, WALK_X1, WALK_END = 20, 25, 34
local WALK_TOP = 0.4 -- the front walk's top; porch steps come down to it
local DOOR_X = 22.5 -- every house's front door lines up with the walk
local GARAGE_X, GARAGE_Z = 55, 54.4 -- garage front (and its door trim) just behind the driveway end (z 46)

export type HouseInfo = MaplewoodLots.HouseInfo

Maplewood.Houses = MaplewoodLots.Houses
local FRONT_WALL = MaplewoodLots.FrontWall
-- The two big Colonials with a furnished living room for House Cleaning (Colonial.furnish).
local FURNISHED = { ["7 Birch Ct"] = true, ["12 Oak Ln"] = true }

-- Tree spots (lot x, z). Front spots sit on the strip west of the lawn; the rest are behind the
-- garage and across the backyard. None is on the lawn, beds, walk, driveway or house.
local TREE_SPOTS = {
	{ 0.5, 12 },
	{ 0.5, 29 },
	{ 55, 70 },
	{ 7, 81 },
	{ 20, 83 },
	{ 33, 81 },
	{ 46, 82 },
	{ 59, 79 },
}
local SPECIES =
	{ "StoreMaple", "StoreBirch", "StoreDogwood", "StoreBlossom", "StoreOak", "StorePine", "StorePine2" }
local SCALE = {
	StoreMaple = { 0.7, 0.9 },
	StoreOak = { 0.6, 0.8 },
	StoreBlossom = { 0.65, 0.85 },
	StoreBirch = { 0.85, 1.05 },
	StoreDogwood = { 0.64, 0.71 }, -- about 13 to 15 studs: a small tree with a clear trunk under the blossoms
	StorePine = { 0.9, 1.15 },
	StorePine2 = { 0.85, 1.1 },
}
-- (Executive Development, 2026-12-26) the yard trees that don't get a quarter smaller, by lot and
-- kind: false keeps the tree's size, a number is the share of its height it shrinks to. A smaller
-- crown would bring these trees' leaves lower over the sidewalk.
local YARD_TREE: { [string]: boolean | number } = {
	["OakLn16/StoreOak"] = false,
}
-- (Julie, 2026-12-26) four yard dogwoods by the sidewalks, by lot and tree spot (its number in
-- TREE_SPOTS): where each stands (lot x, z, in place of the spot's jitter) and its scale (which sizes
-- its trunk's collider). 12 Oak Ln's and 5 Birch Ct's moved back from the walks. The two in the front
-- strips stay on their spots with a smaller crown on a taller bare trunk (Maplewood.raiseCrown: the
-- crown's share, its leaves' height above the trunk's foot, the trunk's width), so the lowest
-- blossoms over the walk are above 7 studs.
-- (Julie, 2026-12-26: "that tree is on the sidewalk") 7 Birch Ct's moved off the walk onto the grass
-- strip (x 22 to 24, the lawn beyond). Its stem stands 0.7 east of the tree's pivot, so the stem is
-- centred on the strip and `collider` (lot x, z) puts the trunk's collider round the stem.
type YardSpot = { kind: string, at: { number }, scale: number, crown: { number }?, collider: { number }? }
local YARD_SPOT: { [string]: YardSpot } = {
	["OakLn12/7"] = { kind = "StoreDogwood", at = { 49.0, 76.0 }, scale = 0.64539 },
	["BirchCt5/8"] = { kind = "StoreDogwood", at = { 54.0, 72.0 }, scale = 0.64539 },
	["OakLn16/2"] = { kind = "StoreDogwood", at = { 0.8973, 30.0638 }, scale = 0.64539, crown = { 0.75, 8, 0.8 } },
	["BirchCt7/2"] = {
		kind = "StoreDogwood",
		at = { 0.3, 28.1133 },
		scale = 0.71429,
		crown = { 0.75, 8, 0.8 },
		collider = { 1.0, 28.1133 },
	},
}
-- (Julie, 2026-12-26: "remove the big maple from 7 birch") yard trees taken out, by lot and tree spot,
-- and the kind drawn there. Their draws are still made, so the lot's other trees don't change.
local YARD_GONE: { [string]: string } = {
	["BirchCt7/1"] = "StoreMaple", -- the front strip's big maple, at (23.25, 156.35)
}

local function seedOf(text: string): number
	local h = 7
	for i = 1, #text do
		h = (h * 31 + string.byte(text, i)) % 2147483647
	end
	return h
end

local function yHalf(p: BasePart): number
	local c, z = p.CFrame, p.Size
	return (math.abs(c.RightVector.Y) * z.X + math.abs(c.UpVector.Y) * z.Y + math.abs(c.LookVector.Y) * z.Z) / 2
end

-- A dogwood over a sidewalk (World, 2026-12-26): its crown (the leaves and blossoms) `share` of its
-- size, the leaves' bottom `clear` studs above the trunk's foot, and its one trunk mesh stretched up
-- into the crown at `across` of its width, so there's no join. The trunk's foot and collider stay.
function Maplewood.raiseCrown(m: Model, share: number, clear: number, across: number)
	local trunk = m:FindFirstChild("Trunk") :: BasePart
	local leaves = m:FindFirstChild("OuterLeaves") :: BasePart
	local collider = m:FindFirstChild("TrunkCollider") :: BasePart?
	local foot = trunk.Position.Y - yHalf(trunk)
	local gap = (leaves.Position.Y + yHalf(leaves)) - (trunk.Position.Y + yHalf(trunk)) -- the crown over the branch tips
	local keepCF, keepSize = if collider then collider.CFrame else nil, if collider then collider.Size else nil
	m:ScaleTo(m:GetScale() * share)
	if collider and keepCF and keepSize then
		collider.CFrame, collider.Size = keepCF, keepSize
	end
	local lift = Vector3.new(0, foot + clear - (leaves.Position.Y - yHalf(leaves)), 0)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p ~= trunk and p ~= collider then
			p.CFrame = p.CFrame + lift
		end
	end
	local top = leaves.Position.Y + yHalf(leaves) - gap * share
	local at, c = m:GetPivot().Position, trunk.Position
	local stretch = (top - foot) / (2 * yHalf(trunk)) -- the trunk stands upright (Scene.place only turns it)
	trunk.Size = Vector3.new(trunk.Size.X * across, trunk.Size.Y * stretch, trunk.Size.Z * across)
	trunk.CFrame = trunk.CFrame.Rotation
		+ Vector3.new(at.X + (c.X - at.X) * across, (foot + top) / 2, at.Z + (c.Z - at.Z) * across)
end

local function plant(parent: Instance, lotId: string, at: (number, number) -> CFrame)
	local rng = Random.new(seedOf(lotId))
	local count = rng:NextInteger(2, 5)
	local order = {}
	for i = 1, #TREE_SPOTS do
		table.insert(order, i)
	end
	rng:Shuffle(order)
	-- at least one tree in the backyard
	local hasBack = false
	for i = 1, count do
		if TREE_SPOTS[order[i]][2] > 60 then
			hasBack = true
		end
	end
	if not hasBack then
		for i = count + 1, #order do
			if TREE_SPOTS[order[i]][2] > 60 then
				order[count], order[i] = order[i], order[count]
				break
			end
		end
	end
	local trees = Build.model(parent, "Trees")
	for i = 1, count do
		local spot = TREE_SPOTS[order[i]]
		local kind = SPECIES[rng:NextInteger(1, #SPECIES)]
		local range = SCALE[kind]
		-- the same draws in the same order for every lot, so a mark changes only its own tree
		local lx, lz = spot[1] + rng:NextNumber(-1, 1), spot[2] + rng:NextNumber(-1.5, 1.5)
		local turn = rng:NextNumber(0, math.pi * 2)
		local scale = rng:NextNumber(range[1], range[2])
		if YARD_GONE[lotId .. "/" .. order[i]] == kind then
			continue -- taken out, after its draws
		end
		local mark = YARD_SPOT[lotId .. "/" .. order[i]]
		if mark and mark.kind ~= kind then
			mark = nil
		end
		if mark then
			lx, lz, scale = mark.at[1], mark.at[2], mark.scale
		end
		local tree = Scene.place(
			trees,
			kind,
			at(lx, lz) * CFrame.Angles(0, turn, 0),
			scale,
			-- a yard tree: a quarter smaller (Julie, 2026-12-26; Scene.streetTreeHeight), unless YARD_TREE says
			if YARD_TREE[lotId .. "/" .. kind] == nil then true else YARD_TREE[lotId .. "/" .. kind]
		)
		local crown = mark and mark.crown
		if tree and crown then
			Maplewood.raiseCrown(tree, crown[1], crown[2], crown[3])
		end
		local stem = mark and mark.collider
		local collider = tree and tree:FindFirstChild("TrunkCollider") :: BasePart?
		if stem and collider then
			collider.CFrame = collider.CFrame.Rotation
				+ at(stem[1], stem[2]).Position
				+ Vector3.new(0, collider.Position.Y, 0)
		end
	end
end

local function buildLot(root: Instance, lot: Model, info: HouseInfo)
	local lawn = lot:FindFirstChild("Lawn") :: BasePart
	local lotId = lot:GetAttribute("LotId") :: string
	local address = lot:GetAttribute("Address") :: string
	local number = string.match(address, "^(%d+)") or ""
	local x0 = lawn.Position.X - lawn.Size.X / 2 - 2
	local z0 = lawn.Position.Z - lawn.Size.Z / 2 - 1
	local function at(lx: number, lz: number): CFrame
		return CFrame.new(x0 + lx, 0, z0 + lz)
	end

	local m = Build.model(root, lotId, { LotId = lotId, Address = address, Design = info.design })
	local colors = Home.Colors[info.colors]
	local frontWall = FRONT_WALL[info.design]
	local shade = Build.model(m, "Shading")
	local stepsFront

	if info.design == "Colonial" then
		local D = Colonial.Dimensions
		-- the colonial's door is at local x -1.0
		local origin = at(DOOR_X + 1.0, frontWall + D.halfDepth)
		local house = Colonial.build(m, origin, colors, WALK_TOP)
		if FURNISHED[address] then
			Colonial.furnish(house, address)
		end
		house:SetAttribute("NoGrass", true) -- GrassService grows no blades under it
		local face = Home.faceFrame(origin, V(0, 0, -D.halfDepth), V(0, 0, -1))
		Home.number(house, face, 1.0, D.floor0 + 8.6 + 0.55, number, D.porchFront - 0.62 + 0.7)
		Shade.house(shade, origin, D.halfWidth + 0.1, D.halfDepth + 0.1, 24, { { -15.2, 2.7 } })
		Shade.porch(shade, origin, -15, 2.6, -D.halfDepth, D.floor0 + 8.6 + 1.0)
		stepsFront = Colonial.stepsFront(WALK_TOP)
	else
		local plan = if info.design == "Ranch" then Home.Ranch else Home.CapeCod
		local origin = at(DOOR_X, frontWall + plan.hd)
		local house, hinfo = Home.build(m, origin, plan, colors, number)
		house:SetAttribute("NoGrass", true)
		local gaps = {}
		local porch = plan.porch
		if porch then
			table.insert(gaps, { -porch.x1 - 0.2, -porch.x0 + 0.2 })
			Shade.porch(shade, origin, -porch.x1, -porch.x0, -plan.hd, plan.floor0 + porch.colH + 1.0)
		end
		Shade.house(shade, origin, plan.hw + 0.1, plan.hd + 0.1, plan.wallTop, gaps)
		stepsFront = hinfo.stepsFront
	end

	-- walk from the end of the map's front walk up to the steps
	local walkTo = frontWall - stepsFront
	if walkTo > WALK_END then
		Build.box(
			m,
			"FrontWalk",
			at(0, 0),
			V(WALK_X0, 0, WALK_END - 0.05),
			V(WALK_X1, WALK_TOP, walkTo + 0.3),
			{
				color = P.Concrete,
				finish = Build.Finish.Concrete,
			}
		)
			:SetAttribute("NoGrass", true)
	end

	-- garage at the end of the driveway, in the house's colors
	local garageOrigin = at(GARAGE_X, GARAGE_Z)
	local garage = Home.build(m, garageOrigin, Home.Garage, colors)
	garage.Name = "Garage"
	garage:SetAttribute("NoGrass", true)
	Shade.house(shade, garageOrigin, Home.Garage.hw + 0.1, Home.Garage.hd + 0.1, Home.Garage.wallTop, {
		{ -5.6, 5.6 },
	})

	plant(m, lotId, at)
	return m
end

-- Builds (or rebuilds) Workspace.Maplewood from the lots in Workspace.Map.Houses.
function Maplewood.build(): Model
	local old = workspace:FindFirstChild("Maplewood")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Model")
	root.Name = "Maplewood"
	root.Parent = workspace
	local houses = workspace:WaitForChild("Map"):WaitForChild("Houses")
	for _, lot in houses:GetDescendants() do
		if lot:IsA("Model") and lot:GetAttribute("LotId") then
			local info = Maplewood.Houses[lot:GetAttribute("LotId") :: string]
			if info then
				buildLot(root, lot, info)
				task.wait()
			end
		end
	end
	return root
end

return Maplewood
