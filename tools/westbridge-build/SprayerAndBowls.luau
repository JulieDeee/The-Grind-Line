-- The Paint Sprayer (Level 14, Hartwell's Commercial blue) and the dogs' food and water bowls (Level 16's dog
-- visits): what Studio's generator is asked for, and where the results wait. Julie's yes to make and upload
-- them: 2026-12-27, through Executive Development. They are saved in ServerStorage as <Name>Candidate, a name no
-- script looks for.
--
-- Made 2026-12-27 (Studio). In the hand the sprayer sits with its middle at the grip point times
-- CFrame.new(0, 0.02, -0.24), upright, at its own size.
-- The water bowl has the food bowl's design (Julie, 2026-12-27: "the dog bowl with food in it should be the dog
-- bowl for both food and water"). The food is part of the food bowl's mesh and heaped over its rim, so its own mesh
-- can't hold water. How the empty one was made: the food cut out of a copy, ten times its size
-- (GeometryService:SubtractAsync, a cylinder 7.48 wide from 1.0 up, and all above 3.12), a white inside put in, a
-- picture of that taken from above, evened out to clean white, and given to generate_mesh as hintImage with the
-- prompt below. (What SubtractAsync returns has no mesh id and isn't saved, so it can't be used itself.) Then
-- stretched to the food bowl's width and rim height, and the water is a part of its own. Three earlier water
-- bowls were dropped.
--
--   local SB = require(...)
--   SB.ITEMS[name]               prompt, size and triangles for generate_mesh (one piece each)
--   SB.save(generated, name)     one mesh, at the size below, front to -Z, under GrindLineAssets
--
-- Sizes are before the held tools' scale (EquipmentService holds the brush at 1.4): the sprayer is a real
-- handheld one, about as long as the washer's gun; the bowls suit a Labrador (its back about 2.3 studs up).

local ServerStorage = game:GetService("ServerStorage")

local SB = {}
local V = Vector3.new
local REAL = "Photorealistic, accurate proportions, clean studio product, no logos, no letters, no numbers, no people. "

SB.ITEMS = {
	PaintSprayer = {
		size = V(0.42, 1.0, 1.05),
		triangles = 8000,
		prompt = "Realistic handheld cordless airless paint sprayer, a professional painter's tool: a compact motor body "
			.. "with a pistol grip and trigger, a battery at the foot of the grip, a short spray nozzle with a "
			.. "black tip guard at the front, and a translucent white paint cup hanging under the front. Deep "
			.. "royal blue housing with black rubber grip and dark grey details. One single object. "
			.. REAL,
	},
	DogFoodBowl = {
		size = V(1, 1, 1), -- (1 wide; about 0.5 high with the food heaped)
		triangles = 4000,
		prompt = "Realistic round stainless steel dog food bowl with a black rubber ring round its base, filled with "
			.. "brown dry dog food kibble, heaped a little in the middle. One single object. "
			.. REAL,
	},
	DogWaterBowl = {
		size = V(1, 0.303, 1.001), -- the food bowl's, to its rim
		stretch = true, -- to exactly that size
		water = { wide = 0.8, at = 0.238 }, -- its middle's height; the rim is at 0.3
		triangles = 4000,
		prompt = "Empty round dog bowl exactly as in the picture: glossy pure white bowl with sides sloping outward to "
			.. "a wider base, a smooth rounded white rim, a deep hollow empty white inside with a flat white bottom, and "
			.. "a warm grey rubber ring round the base. Nothing in the bowl, no line on the rim. One single object. "
			.. "Photorealistic, clean product, no logos, no letters, no numbers.",
	},
}

-- `turn`: degrees about the upright axis that bring its front to -Z (looked at first).
function SB.save(generated: Model, name: string, turn: number?): Model
	local item = SB.ITEMS[name] :: any
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	assert(item and assets, "an item of this list, please")
	assert(not assets:FindFirstChild(`{name}Candidate`), `{name}Candidate is there already`)
	local meshes = {}
	for _, d in generated:GetDescendants() do
		if d:IsA("MeshPart") then
			table.insert(meshes, d)
		end
	end
	assert(#meshes == 1, `one mesh, please, not {#meshes}`)
	local model = Instance.new("Model")
	model.Name = `{name}Candidate`
	local mesh = meshes[1]:Clone()
	mesh.Name = name
	-- the same scale all round, so nothing is stretched: as large as fits the size
	local s = meshes[1].Size
	local k = math.min(item.size.X / s.X, item.size.Y / s.Y, item.size.Z / s.Z)
	mesh.Size = if item.stretch then item.size else s * k
	mesh.CFrame = CFrame.new(0, mesh.Size.Y / 2, 0) * CFrame.Angles(0, math.rad(turn or 0), 0)
	mesh.Anchored = true
	mesh.CanCollide = false
	mesh.CanTouch = false
	mesh.CanQuery = false
	mesh.Parent = model
	model.PrimaryPart = mesh
	if item.water then
		local water = Instance.new("Part")
		water.Name = "Water"
		water.Shape = Enum.PartType.Cylinder
		water.Size = V(0.05, item.water.wide, item.water.wide)
		water.CFrame = CFrame.new(0, item.water.at, 0) * CFrame.Angles(0, 0, math.pi / 2)
		water.Color = Color3.fromRGB(140, 198, 222)
		water.Material = Enum.Material.Glass
		water.Transparency = 0.4
		water.Reflectance = 0.15
		water.CastShadow = false
		water.Anchored = true
		water.CanCollide = false
		water.CanTouch = false
		water.CanQuery = false
		water.Parent = model
	end
	model:SetAttribute("Made", "2026-12-27: Studio mesh generation")
	model.Parent = assets
	return model
end

return SB
