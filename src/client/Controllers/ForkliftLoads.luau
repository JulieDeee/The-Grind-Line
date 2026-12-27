--!strict
-- (Level 14) The working pallets' looks, on the driver's screen: a slatted pallet and what's on it, the size
-- of the ones in the warehouses (CPKit.PALLET_STANDARD: 3.4 wide, 4 deep, 4.4 high at most). By the
-- pallet's name; anything it doesn't know is a stack of cartons.
--
-- If ReplicatedStorage has a folder ForkliftLoads with a model of the same name, that one is used: that's where
-- better-looking loads go once Julie has seen them. Its pivot is the pallet's bottom centre, its depth along Z.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ForkliftLoads = {}

local WIDE, DEEP, PALLET = 3.4, 4, 0.5
local WOOD = Color3.fromRGB(176, 138, 92)
local CARTON = Color3.fromRGB(196, 160, 112)
local CARTON2 = Color3.fromRGB(184, 147, 99)

local function part(model: Model, name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material, variant: string?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = at
	p.Color = color
	p.Material = material
	if variant then
		p.MaterialVariant = variant
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

-- Boxes standing in rows: `nx` by `nz` by `ny`, each a hair smaller than its share, `high` in all.
local function boxes(model: Model, nx: number, nz: number, ny: number, high: number, material: Enum.Material, colors: { Color3 }, variant: string?)
	local w, d, h = 3.2 / nx, 3.8 / nz, high / ny
	for y = 0, ny - 1 do
		for x = 0, nx - 1 do
			for z = 0, nz - 1 do
				local at = CFrame.new((x + 0.5) * w - 1.6, PALLET + (y + 0.5) * h, (z + 0.5) * d - 1.9)
				part(model, "Load", Vector3.new(w - 0.05, h - 0.03, d - 0.05), at, colors[(x + y + z) % #colors + 1], material, variant)
			end
		end
	end
end

local function cartons(variant: string?): (Model) -> ()
	return function(model)
		boxes(model, 2, 2, 2, 3.2, Enum.Material.Cardboard, if variant then { Color3.new(1, 1, 1) } else { CARTON, CARTON2 }, variant)
	end
end

local LOADS: { [string]: (Model) -> () } = {
	Drums = function(model)
		for _, x in { -0.82, 0.82 } do
			for _, z in { -0.92, 0.92 } do
				local at = CFrame.new(x, PALLET + 1.35, z) * CFrame.Angles(0, 0, math.pi / 2)
				local drum = part(model, "Load", Vector3.new(2.7, 1.56, 1.56), at, Color3.fromRGB(38, 84, 140), Enum.Material.Metal)
				drum.Shape = Enum.PartType.Cylinder
				for _, y in { -0.45, 0.45, 1.3 } do
					local rib = part(model, "Load", Vector3.new(0.1, 1.64, 1.64), at * CFrame.new(y, 0, 0), Color3.fromRGB(30, 68, 116), Enum.Material.Metal)
					rib.Shape = Enum.PartType.Cylinder
				end
			end
		end
	end,
	Crates = function(model)
		boxes(model, 1, 2, 2, 3.0, Enum.Material.WoodPlanks, { Color3.fromRGB(158, 120, 78), Color3.fromRGB(146, 109, 70) })
	end,
	Apples = cartons("GL_CartonApples"),
	Greens = cartons("GL_CartonLettuce"),
	Oranges = cartons("GL_CartonOranges"),
	Lemons = cartons("GL_CartonLemons"),
}

-- A new pallet with its load, its pivot at the bottom centre. Nothing in it collides or is anchored yet.
function ForkliftLoads.new(name: string): Model
	local made = ReplicatedStorage:FindFirstChild("ForkliftLoads")
	local better = made and made:FindFirstChild(name)
	local model: Model
	if better and better:IsA("Model") then
		model = better:Clone()
	else
		model = Instance.new("Model")
		for _, x in { -WIDE / 2 + 0.25, 0, WIDE / 2 - 0.25 } do
			part(model, "Runner", Vector3.new(0.5, PALLET - 0.12, DEEP), CFrame.new(x, (PALLET - 0.12) / 2, 0), WOOD, Enum.Material.Wood)
		end
		for k = 0, 4 do
			part(model, "Deck", Vector3.new(WIDE, 0.12, 0.6), CFrame.new(0, PALLET - 0.06, -DEEP / 2 + 0.3 + k * (DEEP - 0.6) / 4), WOOD, Enum.Material.Wood)
		end
		local fill: (Model) -> () = LOADS[name] or cartons()
		fill(model)
		model.WorldPivot = CFrame.identity
	end
	model.Name = name
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Massless = true
			p.Anchored = false
		end
	end
	return model
end

return ForkliftLoads
