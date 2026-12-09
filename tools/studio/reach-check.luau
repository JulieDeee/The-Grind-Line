-- Studio check (paste into a Server execute during a playtest): can every possible job spot be
-- reached on foot? For each job site it lays out ALL cells (coverage ignored, so the random pick
-- can never land on a bad one), finds a place within reach to stand where a character fits, and
-- asks PathfindingService for a walking path there from the site's pin.
-- Prints and returns "N sites, M spots, K unreachable" plus each unreachable spot.
-- ONLY lists job types (nil = every type found on the map).

local ONLY: { [string]: boolean }? = nil

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Grid = require(ReplicatedStorage.Shared.Util.Grid)

local REACH_USE = 0.85 -- stand a bit inside the server's reach, like a real player would

type Site = { id: string, jobType: string, address: string, parts: { BasePart }, target: Vector3 }
local sites: { [string]: Site } = {}
for _, part in Workspace.Map:GetDescendants() do
	local jobType = part:GetAttribute("JobType")
	local address = part:GetAttribute("Address")
	if part:IsA("BasePart") and type(jobType) == "string" and type(address) == "string" then
		if ONLY and not ONLY[jobType] then
			continue
		end
		local lotId = part.Parent and part.Parent:GetAttribute("LotId") or address
		local id = `{lotId}:{jobType}`
		sites[id] = sites[id]
			or { id = id, jobType = jobType, address = address, parts = {}, target = Vector3.zero }
		table.insert(sites[id].parts, part)
	end
end
for _, site in sites do
	table.sort(site.parts, function(a, b)
		return (a:GetAttribute("SitePart") or 1) < (b:GetAttribute("SitePart") or 1)
	end)
	local first = site.parts[1]
	site.target = first.Position + Vector3.new(0, first.Size.Y / 2, 0)
end

local characters = {}
for _, p in Players:GetPlayers() do
	if p.Character then
		table.insert(characters, p.Character)
	end
end

local function cellsOnParts(site: Site, step): { Vector3 }
	local ignore = table.clone(site.parts)
	table.move(characters, 1, #characters, #ignore + 1, ignore)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local cells = {}
	for _, part in site.parts do
		local cols, rows = Grid.layout(part.Size.X, part.Size.Z, step.cellSize)
		local probe = Vector3.new(part.Size.X / cols * 0.7, 0.8, part.Size.Z / rows * 0.7)
		for row = 1, rows do
			for col = 1, cols do
				local x, z = Grid.cellOffset(col, row, cols, rows, part.Size.X, part.Size.Z)
				local top = part.CFrame * CFrame.new(x, part.Size.Y / 2, z)
				local blocked = false
				for _, hit in Workspace:GetPartBoundsInBox(top * CFrame.new(0, 0.45, 0), probe, params) do
					if hit.CanCollide and hit.Transparency < 1 then
						blocked = true
						break
					end
				end
				if not blocked then
					table.insert(cells, top.Position)
				end
			end
		end
	end
	return cells
end

local function carCells(site: Site, step): ({ Vector3 }, Model?)
	local lot = site.parts[1].Parent
	local car = lot and lot:FindFirstChild("Car")
	if not (car and car:IsA("Model")) then
		return {}, nil
	end
	local cf, size = car:GetBoundingBox()
	local body = {}
	for _, p in car:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "Lights" then
			table.insert(body, p)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = body
	local cells = {}
	local gap = step.cellSize
	local function cast(from, direction)
		local hit = Workspace:Raycast(from, direction, params)
		if not hit or hit.Normal.Y < -0.3 then
			return
		end
		for _, other in cells do
			if (other - hit.Position).Magnitude < gap * 0.6 then
				return
			end
		end
		table.insert(cells, hit.Position)
	end
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	for z = -hz + gap * 0.75, hz - gap * 0.5, gap do
		for y = -hy + 1, hy - 0.6, gap * 0.8 do
			for _, side in { -1, 1 } do
				cast(
					cf * Vector3.new(side * (hx + 2), y, z),
					cf:VectorToWorldSpace(Vector3.new(-side * (hx + 2), 0, 0))
				)
			end
		end
	end
	for z = -hz + gap * 0.75, hz - gap * 0.5, gap do
		for x = -hx + 0.8, hx - 0.8, gap do
			cast(cf * Vector3.new(x, hy + 2, z), cf:VectorToWorldSpace(Vector3.new(0, -(size.Y + 2), 0)))
		end
	end
	return cells, car
end

-- Places to stand for a spot: rings around it at the distances where the tool reaches it.
local function standCandidates(spot: Vector3, step): { Vector3 }
	local list = {}
	local near = math.max(0, step.ahead - step.reach * REACH_USE)
	local far = step.ahead + step.reach * REACH_USE
	for _, t in { 0.5, 0, 1 } do
		local r = near + (far - near) * t
		if r < 0.3 then
			table.insert(list, spot)
		else
			for a = 0, 330, 30 do
				local rad = math.rad(a)
				table.insert(list, spot + Vector3.new(math.cos(rad) * r, 0, math.sin(rad) * r))
			end
		end
	end
	return list
end

local pathCache: { [string]: boolean } = {}
local function walkable(from: Vector3, to: Vector3): boolean
	local key = `{math.floor(from.X)},{math.floor(from.Z)}>{math.floor(to.X / 1.5)},{math.floor(to.Z / 1.5)}`
	local known = pathCache[key]
	if known ~= nil then
		return known
	end
	local path = PathfindingService:CreatePath({ AgentRadius = 1.2, AgentHeight = 5, AgentCanJump = true })
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	local result = false
	if ok and path.Status == Enum.PathStatus.Success then
		-- A goal it can't reach is moved to the nearest walkable point, so check where it ends.
		local points = path:GetWaypoints()
		local last = points[#points]
		result = last ~= nil
			and Vector3.new(last.Position.X - to.X, 0, last.Position.Z - to.Z).Magnitude < 1.5
			and math.abs(last.Position.Y - to.Y) < 3
	end
	pathCache[key] = result
	return result
end

local function fits(stand: Vector3, ignore: { Instance }): Vector3?
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = ignore
	local down = Workspace:Raycast(stand + Vector3.new(0, 4, 0), Vector3.new(0, -9, 0), rayParams)
	if not down or down.Normal.Y < 0.6 then
		return nil
	end
	local feet = down.Position
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = characters
	for _, hit in
		Workspace:GetPartBoundsInBox(
			CFrame.new(feet + Vector3.new(0, 2.75, 0)),
			Vector3.new(1.8, 4.5, 1.2),
			overlap
		)
	do
		if hit.CanCollide and hit.Transparency < 1 then
			return nil
		end
	end
	return feet
end

local ids = {}
for id in sites do
	table.insert(ids, id)
end
table.sort(ids)
local lines = {}
local totalSpots, totalBad, siteCount = 0, 0, 0
for _, id in ids do
	local site = sites[id]
	local def = Jobs[site.jobType]
	if not def then
		continue
	end
	siteCount += 1
	local start = fits(site.target, characters) or site.target
	local bad = 0
	for s, step in def.steps do
		if step.sameSpotsAs then
			continue
		end
		local cells, car
		if step.surface == "Car" then
			cells, car = carCells(site, step)
		else
			cells = cellsOnParts(site, step)
		end
		local ignore = table.clone(characters)
		if car then
			table.insert(ignore, car)
		end
		for _, spot in cells do
			totalSpots += 1
			local reached = false
			for _, stand in standCandidates(spot, step) do
				local feet = fits(stand, if car then characters else ignore)
				if feet and walkable(start, feet) then
					reached = true
					break
				end
			end
			if not reached then
				bad += 1
				totalBad += 1
				table.insert(
					lines,
					string.format(
						"  %s step %d (%s): (%.1f, %.1f, %.1f)",
						id,
						s,
						step.label,
						spot.X,
						spot.Y,
						spot.Z
					)
				)
			end
		end
		task.wait()
	end
	table.insert(lines, `{id}: {bad} unreachable`)
end
local summary = `{siteCount} sites, {totalSpots} spots, {totalBad} unreachable`
print("[reach-check] " .. summary)
-- Long runs outlast the tool's wait: read _G.reachCheck afterwards for the full list.
_G.reachCheck = summary .. "\n" .. table.concat(lines, "\n")
return _G.reachCheck
