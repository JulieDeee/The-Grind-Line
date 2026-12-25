--!nocheck
-- (World, 2026-12-25) Office A's dressing after Executive Development's notes on its pictures, the
-- Studio half, for World's next turn (one Edit run of execute_luau, before FurnitureA is rebuilt):
--  1. the copy room's door, as OfficePark.luau now hangs it (at u 65.5, so it stands open away from
--     the copier): its leaf and handle move 3.65 along the corridor wall; nothing else changes, and a
--     second run finds nothing to move;
--  2. the home catalog's meshes the dressing uses (the two new prints and the document box), each
--     put into ServerStorage.PropMeshCache if it isn't there, under the cache's own naming;
--  3. which of the five generated supplies GrindLineAssets has yet (OfficePark stands a plain carton
--     for any it hasn't).
-- Prints what it did. Nothing is deleted.
local out = {}
local site = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("Business")
site = site and site:FindFirstChild("OfficePark")
local shell = site and site:FindFirstChild("OfficeA")

-- 1. the door: office A's (u, v) are x = 480 - u, z = -805 - v; the upper floor's top is 13.2
local OLD = Vector3.new(480 - 61.675, 13.2 + (0.05 + 8.0) / 2, -805 - 32.7) -- the leaf hung at 61.5
local SHIFT = Vector3.new(-3.65, 0, 0) -- u + 3.65
if not shell then
	table.insert(out, "door: no OfficeA, left alone")
else
	local moved = 0
	for _, d in shell:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "DoorLeaf" and (d.Position - OLD).Magnitude < 0.1 then
			local door = d.Parent
			for _, p in door:GetChildren() do
				if p:IsA("BasePart") and (p.Name == "DoorLeaf" or p.Name == "Handle") then
					p.CFrame = p.CFrame + SHIFT
					moved += 1
				end
			end
		end
	end
	table.insert(out, if moved > 0 then string.format("door: the copy room's leaf and handle moved (%d parts)", moved) else "door: nothing at the old place (already moved?)")
end

-- 2. the cache
local AssetService = game:GetService("AssetService")
local cache = game.ServerStorage:FindFirstChild("PropMeshCache")
local NEED = {
	ModernComfortAbstractPrint = 90093142369203,
	NaturalRetreatBotanicalPrint = 110725058576311,
	DocumentBox = 76996206326493,
}
if not cache then
	table.insert(out, "cache: no PropMeshCache, left alone")
else
	for kind, id in NEED do
		local prefix = "rbxassetid://" .. id .. "|"
		local found
		for _, c in cache:GetChildren() do
			if string.sub(c.Name, 1, #prefix) == prefix then found = c.Name break end
		end
		if found then
			table.insert(out, "cache: " .. kind .. " there (" .. found .. ")")
		else
			local ok, mp = pcall(function()
				return AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = Enum.CollisionFidelity.Box })
			end)
			if ok and mp then
				mp.Name = prefix .. "Box"
				mp.Anchored = true
				mp.Parent = cache
				table.insert(out, "cache: " .. kind .. " added as " .. mp.Name)
			else
				table.insert(out, "cache: " .. kind .. " couldn't load: " .. tostring(mp))
			end
		end
	end
end

-- 3. the generated supplies
local assets = game.ServerStorage:FindFirstChild("GrindLineAssets")
for _, kind in { "OfficeReamStack", "OfficeBinderRow", "CleaningSprayBottles", "CleaningRollPack", "CleaningJugs" } do
	table.insert(out, "supplies: " .. kind .. (if assets and assets:FindFirstChild(kind) then " there" else " not made yet"))
end
return table.concat(out, "\n")
