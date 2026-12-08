-- Reads the mesh asset IDs of the imported trees and saves them to assets/trees/mesh-ids.json,
-- which tools/build-map uses to place mesh trees.
--
--   lune run tools/import-tree-ids [file]     -- default file: assets/TreeModels.rbxm
--
-- The file is what Studio writes when you import assets/trees/*.obj with the 3D Importer, select the
-- four imported models, and use Save to File (see README, "Tree meshes").

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local path = process.args[1] or "assets/TreeModels.rbxm"
assert(fs.isFile(path), `{path} not found. Save the imported tree models there from Studio first.`)

local bounds = serde.decode("json", fs.readFile("assets/trees/bounds.json"))
local roots = roblox.deserializeModel(fs.readFile(path)) -- handles .rbxm and .rbxmx

-- Most specific names first, so "BarkMarks" is not taken for "Bark".
local GROUPS = { "BarkMarks", "Bark", "LeavesSun", "LeavesShade" }

local function speciesOf(inst: any): string?
	local node = inst
	while node do
		for name in bounds do
			if string.find(string.lower(node.Name), string.lower(name), 1, true) then
				return name
			end
		end
		node = node.Parent
	end
	return nil
end

local function groupOf(name: string): string?
	for _, g in GROUPS do
		if string.find(string.lower(name), string.lower(g), 1, true) then
			return g
		end
	end
	return nil
end

local function meshIdOf(p: any): string?
	for _, prop in { "MeshId", "MeshContent" } do
		local ok, value = pcall(function()
			return p[prop]
		end)
		if ok and value then
			local id = string.match(tostring(value), "(%d+)")
			if id then
				return id
			end
		end
	end
	return nil
end

local ids = {}
local found, problems = 0, {}
for _, root in roots do
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, inst in list do
		if inst:IsA("MeshPart") then
			local species, group = speciesOf(inst), groupOf(inst.Name)
			local id = meshIdOf(inst)
			if species and group and bounds[species].groups[group] then
				if not id then
					table.insert(problems, `{species}.{group}: no mesh ID (was the mesh uploaded?)`)
				else
					-- Freshly imported parts are at their native size; compare with the OBJ bounds to
					-- learn the importer's unit scale (and catch a rotated import).
					local b = bounds[species].groups[group].size
					local s = inst.Size
					local rx, ry, rz = s.X / b[1], s.Y / b[2], s.Z / b[3]
					local scale = ry
					if math.abs(rx - ry) / ry > 0.05 or math.abs(rz - ry) / ry > 0.05 then
						table.insert(
							problems,
							string.format(
								"%s.%s: size %.1f x %.1f x %.1f doesn't match the OBJ shape; was it rotated or resized?",
								species,
								group,
								s.X,
								s.Y,
								s.Z
							)
						)
					end
					ids[species] = ids[species] or {}
					ids[species][group] = { id = id, nativeScale = math.floor(scale * 10000 + 0.5) / 10000 }
					found += 1
				end
			end
		end
	end
end

for species, entry in bounds do
	for group in entry.groups do
		if not (ids[species] and ids[species][group]) then
			table.insert(problems, `{species}.{group}: not found in {path}`)
		end
	end
end

fs.writeFile("assets/trees/mesh-ids.json", serde.encode("json", ids, true))
print(`wrote assets/trees/mesh-ids.json ({found} meshes)`)
for _, p in problems do
	print(`  warning: {p}`)
end
