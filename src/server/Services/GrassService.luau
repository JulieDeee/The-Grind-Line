-- Real grass. Roblox only grows grass blades on Terrain, and Rojo can't sync terrain, so the map
-- (tools/build-map, "Grass" section) marks where blades should grow and this service fills terrain
-- there when the server starts:
--   * every Map.Grass "Zone" part becomes Grass terrain (blades),
--   * the rest of the neighborhood becomes LeafyGrass terrain (no blades, so none poke through
--     roads, sidewalks or driveways),
--   * parts tagged TerrainGrass = "Replace" (the ground, lawns) are hidden so the terrain shows.
--     Lawns stay as invisible job-site parts.
--   * anything with the attribute NoGrass = true (the Studio-built houses, garages and walks in
--     Workspace.Maplewood) gets bladeless terrain under its footprint, so no blades poke through
--     low floors and steps.
--
-- The terrain surface must end up at Y = 0, level with the roads and sidewalks that sit on it. How
-- high a filled block's surface lands depends on Roblox's voxel smoothing, so after filling, the
-- service measures the surface with a raycast and refills lower or higher until it is within
-- TOLERANCE of Y = 0. If it can't get there, it clears the terrain and keeps the part ground, so
-- terrain never buries the streets.
--
-- The blades themselves are switched on by Terrain.Decoration in default.project.json; scripts
-- can't change that property.

local Workspace = game:GetService("Workspace")

local GrassService = {}

local GRASS = Color3.fromRGB(92, 130, 62)
local SHORT_GRASS = Color3.fromRGB(88, 124, 60)
local DEPTH = 4 -- one voxel layer of terrain
local TARGET_Y = 0
local TOLERANCE = 0.1
local MAX_TRIES = 5

local function fill(
	terrain: Terrain,
	top: number,
	x: number,
	z: number,
	sizeX: number,
	sizeZ: number,
	material: Enum.Material
)
	terrain:FillBlock(CFrame.new(x, top - DEPTH / 2, z), Vector3.new(sizeX, DEPTH, sizeZ), material)
end

local SETTLE_FRAMES = 30

-- Height of the terrain surface at (x, z), ignoring every part. Freshly filled terrain isn't
-- solid to raycasts until the next frame, so this waits (up to SETTLE_FRAMES) for a hit.
local function surfaceAt(terrain: Terrain, x: number, z: number): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { terrain }
	for _ = 1, SETTLE_FRAMES do
		task.wait()
		local hit = Workspace:Raycast(Vector3.new(x, 50, z), Vector3.new(0, -100, 0), params)
		if hit then
			return hit.Position.Y
		end
	end
	return nil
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

	local zones = {}
	local probe: BasePart? = nil
	for _, zone in marks:GetChildren() do
		if zone:IsA("BasePart") then
			table.insert(zones, zone)
			-- Measure in the middle of the biggest zone, far from any edge.
			if not probe or zone.Size.X * zone.Size.Z > probe.Size.X * probe.Size.Z then
				probe = zone
			end
		end
	end
	if not probe then
		warn("[GrassService] no grass zones; keeping part ground")
		return
	end

	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Grass, GRASS)
	terrain:SetMaterialColor(Enum.Material.LeafyGrass, SHORT_GRASS)

	local function grow(top: number)
		terrain:Clear()
		fill(terrain, top, 0, 0, half * 2, half * 2, Enum.Material.LeafyGrass)
		for _, zone in zones do
			local p, s = zone.Position, zone.Size
			fill(terrain, top, p.X, p.Z, s.X, s.Z, Enum.Material.Grass)
		end
		for _, item in Workspace:GetDescendants() do
			if item:GetAttribute("NoGrass") == true then
				local cf, s
				if item:IsA("Model") then
					cf, s = item:GetBoundingBox()
				elseif item:IsA("BasePart") then
					cf, s = item.CFrame, item.Size
				end
				if cf and s then
					fill(
						terrain,
						top,
						cf.Position.X,
						cf.Position.Z,
						s.X + 1,
						s.Z + 1,
						Enum.Material.LeafyGrass
					)
				end
			end
		end
	end

	local top, surface = TARGET_Y, nil
	for try = 1, MAX_TRIES do
		grow(top)
		surface = surfaceAt(terrain, probe.Position.X, probe.Position.Z)
		print(
			string.format("[GrassService] try %d: filled to %.2f, surface at %s", try, top, tostring(surface))
		)
		if not surface or math.abs(surface - TARGET_Y) <= TOLERANCE then
			break
		end
		top -= surface - TARGET_Y
	end
	if not surface or math.abs(surface - TARGET_Y) > TOLERANCE then
		terrain:Clear()
		warn("[GrassService] couldn't level the terrain at Y = 0; keeping part ground")
		return
	end

	-- Terrain is in place and level; hide the part ground it replaces.
	for _, part in map:GetDescendants() do
		if part:IsA("BasePart") and part:GetAttribute("TerrainGrass") == "Replace" then
			part.Transparency = 1
			part.CanCollide = false
			part.CastShadow = false
		end
	end
	print(`[GrassService] grew grass in {#zones} zones, surface at {string.format("%.2f", surface)}`)
end

return GrassService
