--!strict
-- The art benchmark scene: one Colonial house on its lot, dressed with props and furniture and
-- a parked car, built in Workspace.EnvironmentTest (away from the neighborhood in Workspace.Map).
--
-- Props and furniture meshes live in ServerStorage.GrindLineAssets (made in Studio, saved with
-- the place); simple furniture (TV, bed, coffee table) is built here from parts.
--
-- Run in Studio (Edit) from the command bar or a plugin:
--   local kit = game.ServerStorage.GrindLineKit:Clone()
--   require(kit.Scene).build(); kit:Destroy()

local ServerStorage = game:GetService("ServerStorage")

local Build = require(script.Parent.Build)
local Colonial = require(script.Parent.Colonial)
local Lot = require(script.Parent.Lot)
local Shade = require(script.Parent.Shade)

local Scene = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

Scene.Origin = CFrame.new(3000, 0, 0) * CFrame.Angles(0, math.rad(90), 0) -- front door faces -X, toward the sun

-- Each asset: target height, the turn that makes it face -Z (its front) in our frames, and how
-- players bump into it: "solid" (furniture, mailbox), "trunk" (trees: only the trunk blocks, so
-- players walk under the canopy), "own" (keeps the asset's own collisions and is placed by its
-- pivot, for the neighborhood's trees) or nothing (plants and lights are walk-through).
-- MapMaple and MapBirch are copies of the neighborhood's own trees (tools/build-trees), so the
-- benchmark and the neighborhood share one tree style.
-- sink: how far to set it into the ground, as a share of its height (hides tree roots)
-- maxHeight: the tallest it may be made, whatever scale a caller asks for
-- fidelity: what its meshes left on Automatic draw as (the ones set otherwise keep their own). The
-- single trees (World, 2026-12-26, tree-weight note, fix 1): on Automatic they draw in full however
-- far off (an oak 32,079 triangles at 600 studs, a blossom 512,079); Performance draws them in full
-- within 250 studs and lighter beyond (the oak 15,453 at 300 and 7,409 at 600). The woods' trees
-- (tools/build-map) are another kind and stay as they are.
type AssetInfo = {
	height: number,
	turn: number?,
	collide: string?,
	sink: number?,
	maxHeight: number?,
	fidelity: Enum.RenderFidelity?,
}
local FAR = Enum.RenderFidelity.Performance
local ASSETS: { [string]: AssetInfo } = {
	-- yard trees: realistic leaf trees from the Creator Store (birch, maple, a spreading shade
	-- tree, ponderosa pines), set upright with their base at the pivot
	StoreBirch = { height = 24, collide = "trunk", sink = 0.15, fidelity = FAR },
	StoreMaple = { height = 21, collide = "trunk", sink = 0.065, fidelity = FAR },
	StoreOak = { height = 25, collide = "trunk", sink = 0.03, fidelity = FAR },
	-- The pines are set 30% into the ground: their lowest branches are bare brown twigs.
	StorePine = { height = 28, collide = "trunk", sink = 0.3, fidelity = FAR },
	StorePine2 = { height = 26, collide = "trunk", sink = 0.3, fidelity = FAR },
	StoreDogwood = { height = 21, collide = "trunk", maxHeight = 15, fidelity = FAR }, -- the store maple with generated white and pink dogwood flowers; not sunk, so its trunk shows under the blossoms (its leaves start about a sixth of the way up)
	StoreBlossom = { height = 22, collide = "trunk", sink = 0.03, fidelity = FAR }, -- the spreading tree with pale pink blossom clusters
	MapMaple = { height = 0, collide = "own" },
	MapBirch = { height = 0, collide = "own" },
	TreeLarge = { height = 21, collide = "trunk" },
	TreeSmall = { height = 15, collide = "trunk" },
	Boxwood = { height = 2.4 },
	Hydrangea = { height = 2.5 },
	Flowers = { height = 1.2 },
	-- bed flowers (heights before the random size change)
	Foxglove = { height = 3.4 },
	Cosmos = { height = 2.8 },
	Daisies = { height = 1.7 },
	Geraniums = { height = 1.6 },
	Asters = { height = 1.6 },
	Petunias = { height = 1.1 },
	Alyssum = { height = 0.55 },
	Mailbox = { height = 4.2, collide = "solid" },
	Lantern = { height = 1.7 },
	Sofa = { height = 2.9, collide = "solid" },
	Armchair = { height = 3.1, collide = "solid" },
	DiningSet = { height = 3.4, collide = "solid" },
	HousePlant = { height = 5.0 },
	-- Main Street shop props (AI-generated)
	CrateApples = { height = 1.4, collide = "solid" },
	CrateOranges = { height = 1.4, collide = "solid" },
	CrateGreens = { height = 1.4, collide = "solid" },
	CrateLemons = { height = 1.4, collide = "solid" },
	Bicycle = { height = 3.4, collide = "solid" },
	BikeSport = { height = 3.4, collide = "solid" },
	Bench = { height = 2.6, collide = "solid" },
	StreetLamp = { height = 13, collide = "solid" },
	-- Maplewood Park (AI-generated; their own precise collision, so players walk into the gazebo)
	Gazebo = { height = 17, collide = "solid" },
	ParkFountain = { height = 9.1, collide = "solid" },
	-- park planting: realistic clumps in a quiet palette (AI-generated, about 4,000 triangles each)
	ParkAlyssum = { height = 0.8 },
	ParkCatmint = { height = 1.5 },
	ParkPhlox = { height = 1.8 },
	ParkPhloxLow = { height = 1.8 }, -- its lighter look-alike (1,466 triangles), approved 2026-12-22 for the townhomes' window boxes only
	ParkCatmintLow = { height = 1.5 }, -- ParkCatmint's lighter look-alike (1,493 triangles), the same approval
	ParkSalvia = { height = 2.0 },
	ParkGrass = { height = 2.6 },
	ParkGrassLow = { height = 2.6 }, -- its lighter look-alike (1,494 triangles), approved 2026-12-18 for Motor Row
	ParkHydrangea = { height = 2.6 },
	PlayStructure = { height = 12, collide = "solid" },
	SwingSet = { height = 9, collide = "solid" },
	SpringRider = { height = 2.4, collide = "solid" },
	Mannequin = { height = 5.6, collide = "solid" },
	ClothingRack = { height = 5.4, collide = "solid" },
	GroceryShelf = { height = 6.4, collide = "solid" },
}

local function asset(name: string): Model?
	local folder = ServerStorage:FindFirstChild("GrindLineAssets")
	local a = folder and folder:FindFirstChild(name)
	if a and a:IsA("Model") then
		return a
	end
	warn(`[GrindLineKit] missing asset {name} in ServerStorage.GrindLineAssets`)
	return nil
end

-- (Julie, 2026-12-26: "make the trees near the streets, homes, building smaller and keep the ones in
-- the woods as they are") A tree placed with `street` (by a street, a home, a building, a car park
-- or a planter) stands a quarter smaller than its kind and scale make it, but never under
-- STREET_TREE_MIN; one already under that stays as it is. The woods, the parks' inner trees, the
-- creek's far bank and the willows are placed without it. Only what's seen gets smaller: the trunk
-- collider stays as the tree's scale makes it (Gameplay, 2026-12-26: the jobs lay out their spots
-- round it, so a thinner one would free a few spots by each tree). `share`: a tree that shrinks
-- less, to that share of its height (Executive Development, 2026-12-26: so its leaves don't come
-- lower over a walk, or under Gameplay's 8 studs where the jobs look for the ground).
Scene.STREET_TREE = 0.75
Scene.STREET_TREE_MIN = 12
function Scene.streetTreeHeight(height: number, share: number?): number
	if height < Scene.STREET_TREE_MIN then
		return height
	end
	return math.max(height * (share or Scene.STREET_TREE), Scene.STREET_TREE_MIN)
end

-- Places a copy of an asset with its bounding box's bottom center at `cf`, scaled to its height.
-- `street`: a tree by a street, a home or a building (Scene.streetTreeHeight): true, or the share
-- of its height for one that shrinks less.
function Scene.place(parent: Instance, name: string, cf: CFrame, heightScale: number?, street: (boolean | number)?): Model?
	local source = asset(name)
	if not source then
		return nil
	end
	local info = ASSETS[name] or { height = 0 }
	local m = source:Clone()
	if info.collide == "own" then
		m:ScaleTo(m:GetScale() * (heightScale or 1))
		if street then
			local _, own = m:GetBoundingBox()
			m:ScaleTo(m:GetScale() * Scene.streetTreeHeight(own.Y, if type(street) == "number" then street else nil) / own.Y)
		end
		m:PivotTo(cf * CFrame.Angles(0, info.turn or 0, 0))
		m.Parent = parent
		return m
	end
	local _, size = m:GetBoundingBox()
	if info.height > 0 then
		-- Some trees have a size cap (the dogwood comes only small or medium).
		local height = info.height * (heightScale or 1)
		if info.maxHeight then
			height = math.min(height, info.maxHeight)
		end
		if street then
			height = Scene.streetTreeHeight(height, if type(street) == "number" then street else nil)
		end
		m:ScaleTo(m:GetScale() * height / size.Y)
	end
	local boxCF, boxSize = m:GetBoundingBox()
	local pivotInBox = boxCF:ToObjectSpace(m:GetPivot())
	m:PivotTo(cf * CFrame.Angles(0, info.turn or 0, 0) * CFrame.new(0, boxSize.Y / 2, 0) * pivotInBox)
	if info.sink then
		m:PivotTo(m:GetPivot() - Vector3.new(0, info.sink * boxSize.Y, 0))
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = info.collide == "solid"
			d.CanTouch = false
		end
		if info.fidelity and d:IsA("MeshPart") and d.RenderFidelity == Enum.RenderFidelity.Automatic then
			d.RenderFidelity = info.fidelity -- set in Edit (the builders); a running game ignores it
		end
	end
	if info.collide == "trunk" then
		local trunk = Build.part(
			m,
			"TrunkCollider",
			Vector3.new(8, 2.4 * (heightScale or 1), 2.4 * (heightScale or 1)),
			cf * CFrame.new(0, 4, 0) * CFrame.Angles(0, 0, math.rad(90)),
			{
				shape = Enum.PartType.Cylinder,
				transparency = 1,
				shadow = false,
			}
		)
		trunk.CanTouch = false
	end
	m.Parent = parent
	return m
end

-- Furniture built from parts (simple shapes read cleanest in this style).
local function tvConsole(parent: Instance, cf: CFrame)
	local m = Build.model(parent, "TVConsole")
	local wood = Color3.fromRGB(120, 78, 48)
	box(m, "Cabinet", cf, V(-3, 0.5, -0.8), V(3, 2.2, 0.8), { color = wood, finish = F.Wood })
	for _, x in { -2.8, 2.8 } do
		box(
			m,
			"Leg",
			cf,
			V(x - 0.15, 0, -0.6),
			V(x + 0.15, 0.5, 0.6),
			{ color = wood:Lerp(Color3.new(), 0.3), finish = F.Wood }
		)
	end
	for _, x in { -1.5, 1.5 } do
		box(
			m,
			"Door",
			cf,
			V(x - 1.4, 0.65, -0.86),
			V(x + 1.4, 2.05, -0.8),
			{ color = wood:Lerp(Color3.new(1, 1, 1), 0.08), finish = F.Wood }
		)
		box(
			m,
			"Pull",
			cf,
			V(x - 0.3, 1.8, -0.92),
			V(x + 0.3, 1.88, -0.86),
			{ color = P.Brass, finish = F.Metal }
		)
	end
	box(
		m,
		"TVStand",
		cf,
		V(-0.5, 2.2, -0.3),
		V(0.5, 2.35, 0.3),
		{ color = Color3.fromRGB(30, 30, 32), finish = F.Metal }
	)
	box(
		m,
		"TVNeck",
		cf,
		V(-0.12, 2.35, 0.0),
		V(0.12, 2.9, 0.15),
		{ color = Color3.fromRGB(30, 30, 32), finish = F.Metal }
	)
	box(m, "TV", cf, V(-2.6, 2.6, -0.12), V(2.6, 5.6, 0.12), { color = Color3.fromRGB(22, 22, 24) })
	box(m, "Screen", cf, V(-2.5, 2.7, -0.15), V(2.5, 5.5, -0.12), {
		color = Color3.fromRGB(14, 18, 26),
		reflectance = 0.15,
		finish = { material = Enum.Material.Glass },
	})
end

local function bed(parent: Instance, cf: CFrame)
	local m = Build.model(parent, "Bed")
	local wood = Color3.fromRGB(150, 110, 74)
	box(m, "Frame", cf, V(-3.1, 0.4, -3.9), V(3.1, 1.3, 3.9), { color = wood, finish = F.Wood })
	box(
		m,
		"Headboard",
		cf,
		V(-3.3, 0.4, 3.9),
		V(3.3, 4.6, 4.3),
		{ color = Color3.fromRGB(236, 232, 224), finish = F.Fabric }
	)
	box(
		m,
		"Mattress",
		cf,
		V(-2.95, 1.3, -3.75),
		V(2.95, 2.3, 3.85),
		{ color = Color3.fromRGB(248, 246, 240), finish = F.Fabric }
	)
	box(m, "Duvet", cf, V(-3.05, 1.6, -3.85), V(3.05, 2.5, 1.6), { color = P.Navy, finish = F.Fabric })
	box(
		m,
		"Fold",
		cf,
		V(-3.07, 2.3, 1.2),
		V(3.07, 2.62, 1.9),
		{ color = Color3.fromRGB(244, 240, 232), finish = F.Fabric }
	)
	for _, x in { -1.45, 1.45 } do
		Build.part(
			m,
			"Pillow",
			V(2.5, 0.7, 1.3),
			cf * CFrame.new(x, 2.65, 3.1) * CFrame.Angles(math.rad(-12), 0, 0),
			{ color = Color3.new(1, 1, 1), finish = F.Fabric }
		)
	end
	for _, x in { -4.3, 4.3 } do
		box(m, "Nightstand", cf, V(x - 0.9, 0, 3.0), V(x + 0.9, 2.2, 4.3), { color = wood, finish = F.Wood })
		Build.part(
			m,
			"LampBase",
			V(0.6, 1.1, 0.6),
			cf * CFrame.new(x, 2.75, 3.7),
			{ color = Color3.fromRGB(214, 200, 170), shape = Enum.PartType.Ball }
		)
		local shade = Build.part(
			m,
			"LampShade",
			V(1.0, 0.9, 1.0),
			cf * CFrame.new(x, 3.6, 3.7) * CFrame.Angles(0, 0, math.rad(90)),
			{
				color = Color3.fromRGB(252, 246, 230),
				shape = Enum.PartType.Cylinder,
				finish = F.Fabric,
			}
		)
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 210, 150)
		glow.Brightness = 0.4
		glow.Range = 8
		glow.Parent = shade
	end
end

local function coffeeTable(parent: Instance, cf: CFrame)
	local m = Build.model(parent, "CoffeeTable")
	local wood = Color3.fromRGB(140, 96, 60)
	box(m, "Top", cf, V(-2.2, 1.4, -1.1), V(2.2, 1.7, 1.1), { color = wood, finish = F.Wood })
	box(m, "Shelf", cf, V(-2.0, 0.4, -0.95), V(2.0, 0.55, 0.95), { color = wood, finish = F.Wood })
	for _, x in { -1.95, 1.95 } do
		for _, z in { -0.85, 0.85 } do
			box(
				m,
				"Leg",
				cf,
				V(x - 0.15, 0, z - 0.15),
				V(x + 0.15, 1.4, z + 0.15),
				{ color = wood:Lerp(Color3.new(), 0.25), finish = F.Wood }
			)
		end
	end
	Build.part(
		m,
		"Bowl",
		V(1.0, 0.4, 1.0),
		cf * CFrame.new(0.6, 1.9, 0),
		{ color = Color3.fromRGB(226, 120, 70), shape = Enum.PartType.Ball }
	)
end

local function paint(car: Model, color: Color3)
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Color" then
			d.Color = color
		end
	end
end

export type Options = { style: Colonial.Style?, carColor: Color3? }

function Scene.build(options: Options?): Model
	local o = options or {}
	local old = workspace:FindFirstChild("EnvironmentTest")
	if old then
		old:Destroy()
	end
	local env = Build.model(workspace, "EnvironmentTest", {
		-- (attribute text is 50 characters at most: kept apart from Workspace.Map, the neighborhood)
		Note = "Art benchmark scene; rebuild with Scene.build",
	})
	local origin = Scene.Origin
	local lot = Lot.build(env, origin, { address = "1 Benchmark Way", lotId = "BenchmarkLot" })
	local house = Colonial.build(env, origin, o.style)

	-- soft shading where the house meets the ground, under the eaves and under the porch roof
	local shade = Build.model(house, "Shading")
	Shade.house(shade, origin, 15.1, 13.1, 24, { { -15.2, 2.7 } })
	Shade.porch(shade, origin, -15, 2.6, -13.0, 11.6)
	local up = Vector3.new(0, 1, 0)
	local toward = origin:VectorToWorldSpace(Vector3.new(0, 0, 1))
	local right = origin:VectorToWorldSpace(Vector3.new(1, 0, 0))
	Shade.strip(shade, origin * Vector3.new(-6.25, 0.02, -21.6), up, toward, 17.8, 3.2, 0.42) -- in front of the porch
	Shade.strip(shade, origin * Vector3.new(-16.7, 0.02, -16.5), up, right, 7, 3.2, 0.42) -- porch ends
	Shade.strip(shade, origin * Vector3.new(4.2, 0.02, -16.5), up, -right, 7, 3.2, 0.42)

	-- yard: trees, shrubs and flowers, mailbox, porch lanterns
	local yard = Build.model(lot, "Plants")
	Scene.place(yard, "StoreBirch", origin * Lot.Spots.BigTree * CFrame.Angles(0, 2.5, 0), 1.05)
	Scene.place(yard, "StoreMaple", origin * Lot.Spots.StreetTree * CFrame.Angles(0, 1.3, 0), 0.8)
	Scene.place(yard, "StoreOak", origin * Lot.Spots.BackTreeA * CFrame.Angles(0, 2.2, 0))
	Scene.place(yard, "StorePine", origin * Lot.Spots.BackTreeB * CFrame.Angles(0, 0.6, 0))
	Scene.place(yard, "StorePine2", origin * Lot.Spots.FarTreeA * CFrame.Angles(0, 4.0, 0), 1.1)
	Scene.place(yard, "StoreBlossom", origin * Lot.Spots.FarTreeB * CFrame.Angles(0, 5.1, 0), 0.9)
	Scene.place(yard, "StoreDogwood", origin * Lot.Spots.Dogwood * CFrame.Angles(0, 0.8, 0), 0.7)
	-- flower beds, planted like a cottage border: tall spikes at the back, mounded flowers in the
	-- middle, low spilling flowers along the front edge, packed so no mulch shows between them
	local rows: { { kinds: { string }, depth: number, spacing: number } } = {
		{ kinds = { "Foxglove", "Cosmos", "Foxglove", "Cosmos", "Asters" }, depth = 0.8, spacing = 1.25 },
		{ kinds = { "Cosmos", "Geraniums", "Daisies", "Asters" }, depth = 2.2, spacing = 1.5 },
		{ kinds = { "Daisies", "Petunias", "Asters", "Geraniums", "Petunias" }, depth = 3.8, spacing = 1.6 },
		{ kinds = { "Petunias", "Alyssum", "Daisies", "Alyssum" }, depth = 4.9, spacing = 1.5 },
		{ kinds = { "Alyssum", "Petunias", "Alyssum" }, depth = 5.95, spacing = 1.4 },
	}
	local brng = Random.new(11)
	for bi, b in Lot.Beds do
		for ri, row in rows do
			local z = b.back - row.depth
			if z > b.z0 + 0.4 then
				local n = math.max(2, math.floor((b.x1 - b.x0 - 0.6) / row.spacing))
				for k = 0, n - 1 do
					local x = b.x0 + 0.5 + (k + 0.5) * (b.x1 - b.x0 - 1) / n + brng:NextNumber(-0.25, 0.25)
					local kind = row.kinds[(k + ri + bi) % #row.kinds + 1]
					local at = CFrame.new(x, Lot.BedTop, z + brng:NextNumber(-0.3, 0.3))
					Scene.place(
						yard,
						kind,
						origin * at * CFrame.Angles(0, brng:NextNumber(0, 6.28), 0),
						brng:NextNumber(0.85, 1.15)
					)
				end
			end
		end
	end
	Scene.place(lot, "Mailbox", origin * Lot.Spots.Mailbox)

	-- backdrop: trees around the block, so every view ends in greenery instead of bare horizon
	local backdrop = Build.model(env, "Backdrop")
	local rng = Random.new(7)
	local treeSpots = {}
	for i = 0, 13 do
		table.insert(treeSpots, V(-90 + i * 13.8, 0, 58 + rng:NextNumber(0, 26))) -- behind the back fence
	end
	for _, sx in { -1, 1 } do
		for i = 0, 5 do
			table.insert(treeSpots, V(sx * rng:NextNumber(50, 70), 0, -30 + i * 14)) -- beside the lot
		end
	end
	for i = 0, 11 do
		table.insert(treeSpots, V(-84 + i * 15.3, 0, -112 - rng:NextNumber(0, 24))) -- across the street
	end
	for i, p in treeSpots do
		local kinds = {
			"StoreMaple",
			"StorePine",
			"StoreOak",
			"StoreBirch",
			"StoreDogwood",
			"StorePine2",
			"StoreBlossom",
		}
		Scene.place(
			backdrop,
			kinds[i % #kinds + 1],
			origin * CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0),
			rng:NextNumber(0.8, 1.2)
		)
	end

	local frontFace = origin * CFrame.fromMatrix(V(0, 0, -13), V(-1, 0, 0), V(0, 1, 0))
	for _, x in { -2.35, 4.35 } do
		Scene.place(
			house,
			"Lantern",
			frontFace * CFrame.new(x, Colonial.Dimensions.floor0 + 5.0, 0.05) * CFrame.Angles(0, math.pi, 0)
		)
	end

	-- furniture
	local furniture = Build.model(house, "Furniture")
	local spots = Colonial.FurnitureSpots
	Scene.place(furniture, "Sofa", origin * spots.Sofa)
	Scene.place(furniture, "Armchair", origin * spots.Armchair)
	Scene.place(furniture, "DiningSet", origin * spots.Dining)
	Scene.place(furniture, "HousePlant", origin * spots.Plant)
	Scene.place(furniture, "HousePlant", origin * spots.BedroomPlant, 0.8)
	Scene.place(furniture, "HousePlant", origin * spots.OfficePlant, 0.9)
	tvConsole(furniture, origin * spots.TV)
	coffeeTable(furniture, origin * CFrame.new(7, Colonial.Dimensions.floor0, -3.6))
	bed(furniture, origin * spots.Bed)
	for _, rug in Colonial.Rugs do
		Build.part(furniture, "Rug", rug.size, origin * rug.cf * CFrame.new(0, rug.size.Y / 2, 0), {
			color = rug.color,
			finish = F.Fabric,
			collide = false,
		})
	end

	-- the family car on the driveway
	local sedan = asset("Sedan")
	if sedan then
		local car = sedan:Clone()
		local _, size = car:GetBoundingBox()
		car:PivotTo(origin * Lot.Spots.Car * CFrame.new(0, size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0))
		paint(car, o.carColor or Color3.fromRGB(236, 236, 232))
		car.Name = "Car"
		car.Parent = lot
	end
	return env
end

return Scene
