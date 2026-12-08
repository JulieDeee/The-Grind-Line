-- Real grass. Roblox only grows grass blades on Terrain, and Rojo can't sync terrain, so the map
-- (tools/build-map, "Grass" section) marks where blades should grow and this service fills terrain
-- there when the server starts:
--   * every Map.Grass "Zone" part becomes Grass terrain (blades),
--   * the rest of the neighborhood becomes LeafyGrass terrain (no blades, so none poke through
--     roads, sidewalks or driveways),
--   * parts tagged TerrainGrass = "Replace" (the ground, lawns) are hidden so the terrain shows.
--     Lawns stay as invisible job-site parts.
-- Terrain top sits at Y = 0, the same height as the ground parts it replaces.
--
-- The blades themselves are switched on by Terrain.Decoration in default.project.json; scripts
-- can't change that property.

local Workspace = game:GetService("Workspace")

local GrassService = {}

local GRASS = Color3.fromRGB(92, 130, 62)
local SHORT_GRASS = Color3.fromRGB(88, 124, 60)
local DEPTH = 4 -- one voxel layer, from Y = -4 up to Y = 0

local function fill(
	terrain: Terrain,
	x: number,
	z: number,
	sizeX: number,
	sizeZ: number,
	material: Enum.Material
)
	terrain:FillBlock(CFrame.new(x, -DEPTH / 2, z), Vector3.new(sizeX, DEPTH, sizeZ), material)
end

function GrassService.Start()
	local map = Workspace:WaitForChild("Map", 30)
	local marks = map and map:WaitForChild("Grass", 30)
	if not marks then
		warn("[GrassService] Map.Grass not found; keeping part ground")
		return
	end
	local half = marks:GetAttribute("AreaHalfSize")
	if typeof(half) ~= "number" then
		warn("[GrassService] Map.Grass has no AreaHalfSize; keeping part ground")
		return
	end

	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Grass, GRASS)
	terrain:SetMaterialColor(Enum.Material.LeafyGrass, SHORT_GRASS)

	fill(terrain, 0, 0, half * 2, half * 2, Enum.Material.LeafyGrass)
	local zones = 0
	for _, zone in marks:GetChildren() do
		if zone:IsA("BasePart") then
			local p, s = zone.Position, zone.Size
			fill(terrain, p.X, p.Z, s.X, s.Z, Enum.Material.Grass)
			zones += 1
		end
	end

	-- Terrain is in place; hide the part ground it replaces.
	for _, part in map:GetDescendants() do
		if part:IsA("BasePart") and part:GetAttribute("TerrainGrass") == "Replace" then
			part.Transparency = 1
			part.CanCollide = false
			part.CastShadow = false
		end
	end
	print(`[GrassService] grew grass in {zones} zones`)
end

return GrassService
