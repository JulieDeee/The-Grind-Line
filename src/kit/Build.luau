--!strict
-- Shared building helpers for The Grind Line house kit (ServerStorage.GrindLineKit).
--
-- Kit pieces are built in a local frame: every helper takes a CFrame for the piece's frame and
-- sizes/offsets in studs inside it. Pieces of one color and finish are merged into one solid with
-- Build.merge (CSG), so a window's trim is one smooth piece, not a pile of boards.
--
-- Scale: an avatar is about 5.3 studs tall (5 ft 9 in), so 1 stud is about 1.1 ft. Doors are 7.2
-- studs, ceilings 10, one story 11.

local GeometryService = game:GetService("GeometryService")

local Build = {}

Build.Palette = {
	Cream = Color3.fromRGB(240, 226, 178),
	Trim = Color3.fromRGB(244, 242, 236),
	Navy = Color3.fromRGB(30, 40, 78),
	Roof = Color3.fromRGB(70, 74, 86),
	Glass = Color3.fromRGB(62, 78, 92),
	Brass = Color3.fromRGB(214, 170, 72),
	Concrete = Color3.fromRGB(196, 189, 178),
	PorchFloor = Color3.fromRGB(150, 156, 162),
	PorchCeiling = Color3.fromRGB(214, 234, 236),
	Plaster = Color3.fromRGB(242, 236, 224),
	Floor = Color3.fromRGB(196, 150, 104),
	Mulch = Color3.fromRGB(120, 80, 54),
	Fence = Color3.fromRGB(214, 178, 120),
	Asphalt = Color3.fromRGB(98, 98, 102),
	Lawn = Color3.fromRGB(96, 168, 56),
}

-- Finishes: material + optional MaterialVariant from MaterialService.
export type Finish = { material: Enum.Material, variant: string? }
Build.Finish = {
	Siding = { material = Enum.Material.WoodPlanks, variant = "GL_Siding" } :: Finish,
	Shingles = { material = Enum.Material.RoofShingles, variant = "GL_RoofShingles" } :: Finish,
	Brick = { material = Enum.Material.Brick, variant = "GL_FoundationBrick" } :: Finish,
	Paint = { material = Enum.Material.SmoothPlastic } :: Finish,
	Glass = { material = Enum.Material.Glass } :: Finish,
	Metal = { material = Enum.Material.Metal } :: Finish,
	Concrete = { material = Enum.Material.Concrete, variant = "GL_CleanConcrete" } :: Finish,
	PaintedDeck = { material = Enum.Material.WoodPlanks } :: Finish,
	Plaster = { material = Enum.Material.SmoothPlastic } :: Finish, -- painted drywall
	Hardwood = { material = Enum.Material.WoodPlanks } :: Finish,
	Wood = { material = Enum.Material.Wood } :: Finish,
	Mulch = { material = Enum.Material.Ground } :: Finish,
	Asphalt = { material = Enum.Material.Asphalt, variant = "GL_RoadAsphalt" } :: Finish,
	Lawn = { material = Enum.Material.Grass, variant = "GL_Lawn" } :: Finish,
	Fabric = { material = Enum.Material.Fabric } :: Finish,
}

export type Props = {
	color: Color3?,
	finish: Finish?,
	collide: boolean?,
	shadow: boolean?,
	transparency: number?,
	class: string?, -- "Part" (default) or "WedgePart"
	shape: Enum.PartType?,
	reflectance: number?,
}

-- A part of `size` whose center is at `cf`.
function Build.part(parent: Instance?, name: string, size: Vector3, cf: CFrame, props: Props?): BasePart
	local p = props or {}
	local part = Instance.new((p.class or "Part") :: any) :: BasePart
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cf
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	local finish = p.finish or Build.Finish.Paint
	part.Material = finish.material
	part.MaterialVariant = finish.variant or ""
	part.Color = p.color or Build.Palette.Trim
	part.CanCollide = if p.collide == nil then true else p.collide
	part.CastShadow = if p.shadow == nil then true else p.shadow
	part.Transparency = p.transparency or 0
	part.Reflectance = p.reflectance or 0
	if p.shape and part:IsA("Part") then
		part.Shape = p.shape
	end
	part.Parent = parent
	return part
end

-- A part spanning the box from local corner `a` to local corner `b` in frame `cf`.
function Build.box(
	parent: Instance?,
	name: string,
	cf: CFrame,
	a: Vector3,
	b: Vector3,
	props: Props?
): BasePart
	local lo = a:Min(b)
	local hi = a:Max(b)
	return Build.part(parent, name, hi - lo, cf * CFrame.new((lo + hi) / 2), props)
end

-- While true, Build.merge keeps the parts as plain parts instead of one CSG solid: the first part
-- takes the name and the rest are parented to it and welded to it. A union's shape loads on each
-- player's device in the background after joining (sometimes minutes later); plain parts show at
-- once. Used where players start (Apartment.plainOpenings).
Build.plain = false

-- Merges parts into one solid (they keep the first part's color and finish). Falls back to
-- grouping them in a Model if the merge fails.
function Build.merge(parent: Instance, name: string, parts: { BasePart }, collide: boolean?): Instance
	if Build.plain and #parts > 1 then
		local first = parts[1]
		first.Name = name
		first.CanCollide = collide == true
		for i = 2, #parts do
			local p = parts[i]
			p.CanCollide = collide == true
			p.Parent = first
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = first
			weld.Part1 = p
			weld.Parent = p
			p.Anchored = false
		end
		first.Parent = parent
		return first
	end
	if #parts == 0 then
		local empty = Instance.new("Model")
		empty.Name = name
		empty.Parent = parent
		return empty
	end
	if #parts == 1 then
		parts[1].Name = name
		parts[1].Parent = parent
		parts[1].CanCollide = collide == true
		return parts[1]
	end
	local first = parts[1]
	local rest = table.move(parts, 2, #parts, 1, {})
	local ok, result = pcall(function()
		return GeometryService:UnionAsync(first, rest, {
			CollisionFidelity = if collide
				then Enum.CollisionFidelity.PreciseConvexDecomposition
				else Enum.CollisionFidelity.Box,
			RenderFidelity = Enum.RenderFidelity.Precise,
			SplitApart = false,
		})
	end)
	if ok and result and result[1] then
		local union = result[1] :: BasePart
		union.Name = name
		union.Anchored = true
		union.CanCollide = collide == true
		union.Color = first.Color;
		(union :: any).UsePartColor = true
		union.Material = first.Material
		union.MaterialVariant = first.MaterialVariant
		union.CastShadow = first.CastShadow
		union.Parent = parent
		for _, p in parts do
			p:Destroy()
		end
		return union
	end
	warn(`[GrindLineKit] couldn't merge {name}: {result}`)
	local model = Instance.new("Model")
	model.Name = name
	for _, p in parts do
		p.CanCollide = collide == true
		p.Parent = model
	end
	model.Parent = parent
	return model
end

-- Cuts the holes (parts) out of `part`, keeping its finish. Precise collisions so players can walk
-- through door openings.
function Build.cut(part: BasePart, holes: { BasePart }): BasePart
	if #holes == 0 then
		return part
	end
	local ok, result = pcall(function()
		return GeometryService:SubtractAsync(part, holes, {
			CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition,
			RenderFidelity = Enum.RenderFidelity.Precise,
			SplitApart = false,
		})
	end)
	for _, h in holes do
		h:Destroy()
	end
	if ok and result and result[1] then
		local union = result[1] :: BasePart
		union.Name = part.Name
		union.Anchored = true
		union.CanCollide = part.CanCollide
		union.Color = part.Color;
		(union :: any).UsePartColor = true
		union.Material = part.Material
		union.MaterialVariant = part.MaterialVariant
		union.CastShadow = part.CastShadow
		union.Parent = part.Parent
		part:Destroy()
		return union
	end
	warn(`[GrindLineKit] couldn't cut {part.Name}: {result}`)
	return part
end

-- A loose hole shape for Build.cut (not parented).
function Build.hole(cf: CFrame, a: Vector3, b: Vector3): BasePart
	return Build.box(nil, "Hole", cf, a, b)
end

function Build.model(parent: Instance?, name: string, attributes: { [string]: any }?): Model
	local m = Instance.new("Model")
	m.Name = name
	for k, v in attributes or {} do
		m:SetAttribute(k, v)
	end
	m.Parent = parent
	return m
end

-- Welds every BasePart in `parts` to `root` (they become unanchored and move with it).
function Build.weldTo(root: BasePart, parts: { BasePart })
	for _, p in parts do
		if p ~= root then
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
			p.Anchored = false
		end
	end
end

return Build
