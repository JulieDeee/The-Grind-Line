--!strict
-- FarPlantController (2026-12-26): plants that belong to the map, seen from far away. The builder tags
-- each one's mesh, with one of two tags, each with its own distances (Util/FarFlowers):
--   * "FarPlant": the townhomes' window boxes, front gardens and back terraces (COURTYARD);
--   * "FarPlantOpen": beds on open ground, Willow Crescent Park's (OPEN_GROUND, 2026-12-28).
-- Near the player they're as built; farther off they fade out one at a time, and past GONE none is drawn.
-- Coming nearer brings them back whole. Each player's own screen, by its camera's distance: on the server
-- they never change, and no plant is removed.
--
-- Why: down the courtyard both rows read 1,062,298 triangles against a reference of 800,000, over half of
-- them in 314 plants (Residential, 2026-12-26). The park's 36 clumps of flowers draw 288,000 (World, 2026-12-28).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local FarFlowers = require(ReplicatedStorage.Shared.Util.FarFlowers)

local FarPlantController = {}

local RANGES: { [string]: FarFlowers.Range } = {
	FarPlant = FarFlowers.COURTYARD,
	FarPlantOpen = FarFlowers.OPEN_GROUND,
}
local PATCH = 32 -- studs: the plants are gone through a square of ground at a time

type Plant = { mesh: BasePart, at: Vector3, turn: number, faded: number }
type Patch = {
	tag: string,
	range: FarFlowers.Range,
	plants: { Plant },
	middle: Vector3,
	reach: number, -- from the middle to its farthest plant
	shown: number?, -- 1: every plant whole; 0: none drawn; nil: in between
}

local patches: { [string]: Patch } = {}
local patchOf: { [Instance]: string } = {}
local count = 0

local function fit(patch: Patch)
	local sum = Vector3.zero
	for _, plant in patch.plants do
		sum += plant.at
	end
	patch.middle = sum / #patch.plants
	patch.reach = 0
	for _, plant in patch.plants do
		patch.reach = math.max(patch.reach, (plant.at - patch.middle).Magnitude)
	end
	patch.shown = nil
end

local function add(tag: string, mesh: Instance)
	-- (one that isn't solid as built, a hidden part tagged by mistake, stays as it is)
	if patchOf[mesh] or not mesh:IsA("BasePart") or mesh.Transparency ~= 0 then
		return
	end
	local range = RANGES[tag]
	local at = mesh.Position
	local key = `{tag} {at.X // PATCH} {at.Z // PATCH}`
	local patch = patches[key] or { tag = tag, range = range, plants = {}, middle = at, reach = 0 }
	patches[key] = patch
	patchOf[mesh] = key
	count += 1
	local plant: Plant = { mesh = mesh, at = at, turn = FarFlowers.spread(count), faded = 0 }
	-- one that comes in while it's far (streaming) starts as it should be: nobody sees it go
	local camera = Workspace.CurrentCamera
	if camera then
		plant.faded = FarFlowers.wanted((at - camera.CFrame.Position).Magnitude, plant.turn, range)
		mesh.Transparency = plant.faded
	end
	table.insert(patch.plants, plant)
	fit(patch)
end

local function remove(tag: string, mesh: Instance)
	local key = patchOf[mesh]
	local patch = key and patches[key]
	if not key or not patch or patch.tag ~= tag then
		return
	end
	patchOf[mesh] = nil
	for i, plant in patch.plants do
		if plant.mesh == mesh then
			table.remove(patch.plants, i)
			plant.mesh.Transparency = 0
			break
		end
	end
	if #patch.plants == 0 then
		patches[key] = nil
	else
		fit(patch)
	end
end

-- The plants as seen from `from`, `seconds` after the last look.
function FarPlantController.look(from: Vector3, seconds: number)
	for _, patch in patches do
		local range = patch.range
		-- nothing to do for one that's whole and near, or gone and far
		local away = (patch.middle - from).Magnitude
		if
			(patch.shown == 1 and away + patch.reach <= range.START)
			or (patch.shown == 0 and away - patch.reach >= range.GONE)
		then
			continue
		end
		local whole, gone = true, true
		for _, plant in patch.plants do
			local distance = (plant.at - from).Magnitude
			local wanted = FarFlowers.wanted(distance, plant.turn, range)
			local faded = FarFlowers.toward(plant.faded, wanted, distance, seconds, range)
			if faded ~= plant.faded then
				plant.faded = faded
				plant.mesh.Transparency = faded
			end
			whole = whole and faded == 0
			gone = gone and faded == 1
		end
		patch.shown = if whole then 1 elseif gone then 0 else nil
	end
end

function FarPlantController.Start()
	for tag in RANGES do
		CollectionService:GetInstanceAddedSignal(tag):Connect(function(mesh: Instance)
			add(tag, mesh)
		end)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(mesh: Instance)
			remove(tag, mesh)
		end)
		for _, mesh in CollectionService:GetTagged(tag) do
			add(tag, mesh)
		end
	end
	while true do
		local seconds = task.wait(FarFlowers.CHECK_SECONDS)
		local camera = Workspace.CurrentCamera
		if camera then
			FarPlantController.look(camera.CFrame.Position, seconds)
		end
	end
end

return FarPlantController
