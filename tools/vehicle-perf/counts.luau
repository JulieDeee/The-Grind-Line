--!nocheck
-- Vehicle library measurements, part 1 of 4 (docs/world/VEHICLE_LIBRARY.md section 14, "Before-and-
-- after measurements"). Run with the MCP's execute_luau in EDIT (or on the SERVER in a playtest).
-- Read-only: it only counts.
--
-- Returns, for each library vehicle, its instances, parts, MeshParts, unions, textured pieces,
-- lights and Paint parts; then Motor Row's instances, in all and in its vehicles, site by site.
-- The same script gives the "before" and the "after" sets.

local SS = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")

local function isVehicle(m: Instance): boolean
	if not m:IsA("Model") then
		return false
	end
	local wheels, paint = 0, false
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("Paint") then
				paint = true
			end
			if string.find(string.lower(d.Name), "wheel") or string.find(string.lower(d.Name), "tyre") then
				wheels += 1
			end
		end
	end
	return paint and wheels >= 3
end

local function count(m: Instance)
	local c = { instances = 0, parts = 0, meshParts = 0, unions = 0, textured = 0, lights = 0, paint = 0 }
	for _, d in m:GetDescendants() do
		c.instances += 1
		if d:IsA("BasePart") then
			c.parts += 1
			if d:IsA("MeshPart") then
				c.meshParts += 1
				if d.TextureID ~= "" then
					c.textured += 1
				end
			elseif d:IsA("PartOperation") then
				c.unions += 1
			end
			if d:GetAttribute("Paint") then
				c.paint += 1
			end
		elseif d:IsA("SurfaceAppearance") then
			c.textured += 1
		elseif d:IsA("Light") then
			c.lights += 1
		end
	end
	return c
end

local function line(name: string, c): string
	return string.format(
		"%s | %d | %d | %d | %d | %d | %d | %d",
		name, c.instances, c.parts, c.meshParts, c.unions, c.textured, c.lights, c.paint
	)
end

local out = { "Vehicle | instances | parts | MeshParts | unions | textured | lights | Paint parts" }
local names = {}
local A = SS:FindFirstChild("GrindLineAssets")
local sources = {}
if A then
	for _, m in A:GetChildren() do
		if isVehicle(m) then
			table.insert(sources, m)
		end
	end
end
local traffic = RS:FindFirstChild("Vehicles")
if traffic then
	for _, m in traffic:GetChildren() do
		if m:IsA("Model") then
			table.insert(sources, m)
		end
	end
end
table.sort(sources, function(a, b)
	return a:GetFullName() < b:GetFullName()
end)
for _, m in sources do
	names[m.Name] = true
	table.insert(out, line((if m:IsDescendantOf(RS) then "Traffic " else "") .. m.Name, count(m)))
end
names.Trailer = true -- a rig's trailer (the Travel Center's SleeperRig1, 2 and 6: Tractor + Trailer)

-- Motor Row, site by site: everything, and the vehicles in it (models named after a library vehicle)
local row = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
if row then
	table.insert(out, "")
	table.insert(out, "Motor Row site | instances | parts | MeshParts | vehicles | their instances | their parts | which")
	local all = { instances = 0, parts = 0, meshParts = 0, vehicles = 0, vi = 0, vp = 0 }
	for _, site in row:GetChildren() do
		local c = count(site)
		local vehicles, vi, vp, which = 0, 0, 0, {}
		local found = {}
		local function inside(d: Instance): boolean
			local p = d.Parent
			while p and p ~= site do
				if found[p] then
					return true
				end
				p = p.Parent
			end
			return false
		end
		-- a vehicle: a model with a library vehicle's name; or, since builders rename some (the
		-- Travel Center's rigs), the innermost model made like one (Paint parts, 3+ wheels), so a
		-- folder of several vehicles isn't taken for one
		local function innermost(d: Instance): boolean
			for _, k in d:GetDescendants() do
				if k:IsA("Model") and isVehicle(k) then
					return false
				end
			end
			return true
		end
		for _, d in site:GetDescendants() do
			if d:IsA("Model") and not inside(d) and (names[d.Name] or (isVehicle(d) and innermost(d))) then
				found[d] = true
				local vc = count(d)
				vehicles += 1
				vi += vc.instances + 1
				vp += vc.parts
				which[d.Name] = (which[d.Name] or 0) + 1
			end
		end
		local list = {}
		for n, k in which do
			table.insert(list, n .. " " .. k)
		end
		table.sort(list)
		table.insert(out, string.format("%s | %d | %d | %d | %d | %d | %d | %s", site.Name, c.instances, c.parts, c.meshParts, vehicles, vi, vp, table.concat(list, ", ")))
		all.instances += c.instances
		all.parts += c.parts
		all.meshParts += c.meshParts
		all.vehicles += vehicles
		all.vi += vi
		all.vp += vp
	end
	table.insert(out, string.format("All of Motor Row | %d | %d | %d | %d | %d | %d |", all.instances, all.parts, all.meshParts, all.vehicles, all.vi, all.vp))
end
return table.concat(out, "\n")
