--!strict
-- The trees in the world, found once and shared: the birds sing from them (AmbienceController)
-- and the nearest ones sway in the wind (SceneryController). A tree is any model with a part named
-- TrunkCollider; trees in the test lot far outside town are left out.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ambience = require(ReplicatedStorage.Shared.Config.Ambience)

local Trees = {}

export type Tree = {
	model: Model,
	base: Vector3, -- the middle of the trunk, on the ground
	height: number,
	parts: { BasePart }, -- everything but the trunk collider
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

function Trees.all(): { Tree }
	if list then
		return list
	end
	local found: { Tree } = {}
	for _, d in Workspace:GetDescendants() do
		local model = d.Parent
		if
			d.Name == "TrunkCollider"
			and d:IsA("BasePart")
			and model
			and model:IsA("Model")
			and not skipped(model)
		then
			local box, size = model:GetBoundingBox()
			local parts, cframes = {}, {}
			for _, p in model:GetDescendants() do
				if p:IsA("BasePart") and p ~= d and p.Anchored then
					table.insert(parts, p)
					table.insert(cframes, p.CFrame)
				end
			end
			table.insert(found, {
				model = model,
				base = Vector3.new(d.Position.X, box.Y - size.Y / 2, d.Position.Z),
				height = size.Y,
				parts = parts,
				cframes = cframes,
			})
		end
	end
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
