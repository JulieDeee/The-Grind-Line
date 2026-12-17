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
--
-- Shorter blades: Roblox's shortest blade (Terrain.GrassLength 0.1) is still shin-high. So the
-- grass zones are lowered SINK studs below the ground and each zone part becomes an invisible floor
-- at Y = 0: players walk at the old height and only the top of each blade shows, like a mown lawn.
-- Blades next to a walk or driveway end up under its slab instead of leaning across it.

local Workspace = game:GetService("Workspace")

local GrassService = {}

local GRASS = Color3.fromRGB(92, 130, 62)
local SHORT_GRASS = Color3.fromRGB(88, 124, 60)
local DEPTH = 4 -- one voxel layer of terrain
local TARGET_Y = 0
local TOLERANCE = 0.1
local MAX_TRIES = 5
local SINK = 0.9 -- how far the blade zones sit below the ground (studs)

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

	-- Bladeless ground under everything marked NoGrass (houses, garages, walks). Only inside the
	-- grass area: outside it there is no terrain and no blades to keep off, and filling there would
	-- lay lawn over Westbridge's lake, creek and sunken truck wells (found 2026-12-17).
	local function clearUnder(top: number)
		for _, item in Workspace:GetDescendants() do
			if item:GetAttribute("NoGrass") == true then
				local cf, s
				if item:IsA("Model") then
					cf, s = item:GetBoundingBox()
				elseif item:IsA("BasePart") then
					cf, s = item.CFrame, item.Size
				end
				if cf and s then
					-- The footprint (plus 0.5 each side), clipped to the grass area.
					local x0 = math.max(cf.Position.X - s.X / 2 - 0.5, -half)
					local x1 = math.min(cf.Position.X + s.X / 2 + 0.5, half)
					local z0 = math.max(cf.Position.Z - s.Z / 2 - 0.5, -half)
					local z1 = math.min(cf.Position.Z + s.Z / 2 + 0.5, half)
					if x1 > x0 and z1 > z0 then
						fill(terrain, top, (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0, Enum.Material.LeafyGrass)
					end
				end
			end
		end
	end

	local function grow(top: number)
		terrain:Clear()
		fill(terrain, top, 0, 0, half * 2, half * 2, Enum.Material.LeafyGrass)
		for _, zone in zones do
			local p, s = zone.Position, zone.Size
			fill(terrain, top, p.X, p.Z, s.X, s.Z, Enum.Material.Grass)
		end
		clearUnder(top)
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

	-- Lower the blade zones (see SINK), measuring like above. Each try empties the zone's column
	-- and refills it, so the tries don't stack up.
	local low, sunk = top - SINK, nil
	for try = 1, MAX_TRIES do
		for _, zone in zones do
			local p, s = zone.Position, zone.Size
			terrain:FillBlock(
				CFrame.new(p.X, TARGET_Y, p.Z),
				Vector3.new(s.X, DEPTH * 2, s.Z),
				Enum.Material.Air
			)
			fill(terrain, low, p.X, p.Z, s.X, s.Z, Enum.Material.Grass)
		end
		sunk = surfaceAt(terrain, probe.Position.X, probe.Position.Z)
		print(
			string.format("[GrassService] sink %d: filled to %.2f, surface at %s", try, low, tostring(sunk))
		)
		if not sunk or math.abs(sunk - (TARGET_Y - SINK)) <= TOLERANCE then
			break
		end
		low -= sunk - (TARGET_Y - SINK)
	end
	if sunk and math.abs(sunk - (TARGET_Y - SINK)) <= TOLERANCE then
		clearUnder(top)
		-- The zone parts (top at Y = 0) are the floor over the lowered grass.
		for _, zone in zones do
			zone.CanCollide = true
			zone.CanQuery = true
			zone.Transparency = 1
		end
	else
		-- Couldn't lower them: put the zones back level (tall blades, but nothing to fall into).
		warn("[GrassService] couldn't lower the grass zones; keeping them level")
		grow(top)
	end

	-- Westbridge's ground meets the grass area's north edge (z = -half). Smooth terrain slopes away
	-- at an edge, which left a trench along the town line with a crack under Westbridge's ground
	-- part. One more row of voxels north of the edge, at the lowered zones' height (under that part,
	-- out of sight), keeps the lawn level right up to it (2026-12-17).
	if Workspace:FindFirstChild("Westbridge") then
		fill(terrain, top - SINK, 0, -half - 2, half * 2, DEPTH, Enum.Material.LeafyGrass)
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
