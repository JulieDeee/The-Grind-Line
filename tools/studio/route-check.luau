-- Dog walk route check (Config/DogWalks). Paste into a Server execute during a playtest:
--   task.spawn(function() <this file> end), then read _G.routeCheck once it ends with "done".
-- For every pickup and each of its routes: a character-sized walking path must exist from the
-- pickup through every stop and home again, with and without the extra stops. Reports each
-- walk's real path length and time at the leash pace (must be at least the job's minimum).

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)

_G.routeCheck = "running"
local lines = {}
local problems = 0

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function ground(x: number, z: number): Vector3
	local hit = Workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -40, 0), params)
	return Vector3.new(x, (if hit then hit.Position.Y else 0) + 3, z)
end

local cache: { [string]: number | false } = {}
-- Walking distance from a to b, or false if there's no path that gets there.
local function leg(a: { x: number, z: number }, b: { x: number, z: number }): number | false
	local key = `{a.x},{a.z}>{b.x},{b.z}`
	if cache[key] ~= nil then
		return cache[key] :: number | false
	end
	local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
	local from, to = ground(a.x, a.z), ground(b.x, b.z)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	local result: number | false = false
	if ok and path.Status == Enum.PathStatus.Success then
		local points = path:GetWaypoints()
		local last = points[#points].Position
		-- Pathfinding snaps a goal it can't reach to the nearest spot it can: check it got there.
		if Vector3.new(last.X - to.X, 0, last.Z - to.Z).Magnitude < 4 then
			local total = 0
			for i = 2, #points do
				total += (points[i].Position - points[i - 1].Position).Magnitude
			end
			result = total
		end
	end
	cache[key] = result
	return result
end

local function walk(stops: { { x: number, z: number, name: string? } }): (number, string?)
	local total = 0
	for i = 2, #stops do
		local d = leg(stops[i - 1], stops[i])
		if not d then
			return total, `{stops[i - 1].name or "start"} -> {stops[i].name or "?"}`
		end
		total += d
	end
	return total, nil
end

for address, pickup in DogWalks.PICKUPS do
	for _, routeId in pickup.routes do
		local route = DogWalks.ROUTES[routeId]
		local out, extras, back = DogWalks.legs(route, pickup)
		local start = { x = pickup.x, z = pickup.z, name = "Pickup" }
		for _, withExtras in { false, true } do
			local list = { start }
			for _, part in { out, if withExtras then extras else {}, back } do
				for _, stop in part do
					table.insert(list, stop)
				end
			end
			local length, broken = walk(list)
			local seconds = length / DogWalks.WALK_SPEED
			local label = `{address} {routeId}{if withExtras then " +extras" else ""}`
			if broken then
				problems += 1
				table.insert(lines, `NO PATH  {label}: {broken}`)
			elseif not withExtras and seconds < DogWalks.MIN_SECONDS then
				problems += 1
				table.insert(lines, `TOO SHORT {label}: {math.floor(length)} studs, {math.floor(seconds)} s`)
			else
				table.insert(lines, `ok  {label}: {math.floor(length)} studs, {math.floor(seconds)} s`)
			end
			task.wait()
		end
	end
end

table.sort(lines)
table.insert(lines, `done: {problems} problem(s)`)
_G.routeCheck = table.concat(lines, "\n")
