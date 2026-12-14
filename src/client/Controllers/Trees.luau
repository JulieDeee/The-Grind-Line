--!strict
-- The trees in the world, found once and shared: the birds sing from them (AmbienceController)
-- and the nearest ones sway in the wind (SceneryController). A tree is any model with a part named
-- TrunkCollider; trees in the test lot far outside town are left out.
--
-- (Milestone 11.2, streaming) With StreamingEnabled, each tree streams whole (its model is Atomic)
-- and only near the player, and it can leave again. Each tree model carries its trunk base and
-- height as attributes ("TreeBase", "TreeHeight", set in Studio, the same values the parts give).
-- The list starts with the trees here now, adds each tree that streams in and drops each one that
-- streams out, so it's always the trees on this screen. A tree's parts are gathered when it's needed
-- (Trees.load). With streaming off, every tree is here from the start and nothing changes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ambience = require(ReplicatedStorage.Shared.Config.Ambience)

local Trees = {}

export type Tree = {
	model: Model,
	base: Vector3, -- the middle of the trunk, on the ground
	height: number,
	parts: { BasePart }, -- everything but the trunk collider (empty until loaded)
	cframes: { CFrame }, -- where each part stands, unmoved
}

local list: { Tree }? = nil

local function skipped(model: Instance): boolean
	for _, name in Ambience.SKIP do
		if model:FindFirstAncestor(name) then
			return true
		end
	end
	return false
end

-- Gathers the tree's parts (if they're on this screen). True when it has parts to move.
function Trees.load(tree: Tree): boolean
	local first = tree.parts[1]
	if first and first:IsDescendantOf(Workspace) then
		return true
	end
	table.clear(tree.parts)
	table.clear(tree.cframes)
	local trunk = tree.model:FindFirstChild("TrunkCollider")
	for _, p in tree.model:GetDescendants() do
		if p:IsA("BasePart") and p ~= trunk and p.Anchored then
			table.insert(tree.parts, p)
			table.insert(tree.cframes, p.CFrame)
		end
	end
	return #tree.parts > 0
end

-- Where the tree stands and how tall it is: the attributes, or else its parts (streaming off).
local function measure(model: Model): (Vector3?, number?)
	local base, height = model:GetAttribute("TreeBase"), model:GetAttribute("TreeHeight")
	if typeof(base) == "Vector3" and type(height) == "number" then
		return base, height
	end
	local trunk = model:FindFirstChild("TrunkCollider")
	if not (trunk and trunk:IsA("BasePart")) then
		return nil, nil
	end
	local box, size = model:GetBoundingBox()
	return Vector3.new(trunk.Position.X, box.Y - size.Y / 2, trunk.Position.Z), size.Y
end

local seen: { [Model]: boolean } = {}

-- Adds a tree model (once), and drops it again when it leaves the world (streamed out).
local function addTree(found: { Tree }, d: Instance)
	local model: Instance? = if d:IsA("Model") and d:GetAttribute("TreeBase") ~= nil
		then d
		elseif d.Name == "TrunkCollider" and d:IsA("BasePart") then d.Parent
		else nil
	if not (model and model:IsA("Model")) or seen[model] or skipped(model) then
		return
	end
	local base, height = measure(model)
	if not (base and height) then
		return
	end
	seen[model] = true
	local tree: Tree = { model = model, base = base, height = height, parts = {}, cframes = {} }
	Trees.load(tree)
	table.insert(found, tree)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then
			seen[model] = nil
			local i = table.find(found, tree)
			if i then
				table.remove(found, i)
			end
		end
	end)
end

function Trees.all(): { Tree }
	if list then
		return list
	end
	local found: { Tree } = {}
	for _, d in Workspace:GetDescendants() do
		addTree(found, d)
	end
	Workspace.DescendantAdded:Connect(function(d)
		-- (2026-12-14) a tree without the attributes (found by its trunk) comes back too, after
		-- streaming out and in again
		if (d:IsA("Model") and d:GetAttribute("TreeBase") ~= nil) or d.Name == "TrunkCollider" then
			addTree(found, d)
		end
	end)
	list = found
	return found
end

-- A random tree between `near` and `far` studs from `position` (on the ground), if there is one.
function Trees.around(position: Vector3, near: number, far: number, random: Random): Tree?
	local choices = {}
	for _, tree in Trees.all() do
		local d = Vector3.new(tree.base.X - position.X, 0, tree.base.Z - position.Z).Magnitude
		if d >= near and d <= far then
			table.insert(choices, tree)
		end
	end
	if #choices == 0 then
		return nil
	end
	return choices[random:NextInteger(1, #choices)]
end

return Trees
