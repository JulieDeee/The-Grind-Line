-- The Paint Sprayer (Level 14, Hartwell's Commercial blue) and the dogs' food and water bowls (Level 16's dog
-- visits): what Studio's generator is asked for, and where the results wait. Julie's yes to make and upload
-- them: 2026-12-27, through Executive Development. Hidden from players until Julie has seen the pictures: they are
-- saved in ServerStorage as <Name>Candidate, a name no script looks for.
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
		size = V(1.1, 0.4, 1.1),
		triangles = 4000,
		prompt = "Realistic round stainless steel dog food bowl with a black rubber ring round its base, filled with "
			.. "brown dry dog food kibble, heaped a little in the middle. One single object. "
			.. REAL,
	},
	DogWaterBowl = {
		size = V(1.1, 0.4, 1.1),
		triangles = 4000,
		prompt = "Realistic round stainless steel dog water bowl with a black rubber ring round its base, full of clear "
			.. "clean water, its flat water surface just below the rim. One single object. "
			.. REAL,
	},
}

-- `turn`: degrees about the upright axis that bring its front to -Z (looked at first).
function SB.save(generated: Model, name: string, turn: number?): Model
	local item = SB.ITEMS[name]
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
	mesh.Size = s * k
	mesh.CFrame = CFrame.new(0, mesh.Size.Y / 2, 0) * CFrame.Angles(0, math.rad(turn or 0), 0)
	mesh.Anchored = true
	mesh.CanCollide = false
	mesh.CanTouch = false
	mesh.CanQuery = false
	mesh.Parent = model
	model.PrimaryPart = mesh
	model:SetAttribute("Made", "2026-12-27: Studio mesh generation")
	model.Parent = assets
	return model
end

return SB
