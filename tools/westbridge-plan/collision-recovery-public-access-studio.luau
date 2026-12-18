--!nocheck
-- (Milestone 12.4) Motor Row Collision & Recovery: the accessible routes to the reception, its low
-- counter and the restroom. Run in Studio (the command bar or execute_luau), Grind Line Test, after
-- CollisionRecovery.luau's sections and MotorRow's Streets and CommerceCrossing. Changes nothing.
--
-- As commercial-motors-public-access-studio.luau: a wheelchair (a box 3 wide, the clear width an
-- accessible route needs, and 4.2 high, riding 0.25 clear of the surface) is moved over a 0.5 grid of
-- paved surfaces only (no lawn, beds or bare ground). It may cross from one spot to the next only if
-- the surface changes by no more than 0.08 (a curb ramp's slope over half a stud: no kerb, step or
-- lip), and never through anything solid except doors and ramps. From each start it finds the
-- shortest way to each goal and prints its length, the largest change in height along it, and where
-- it runs.
local CS = game:GetService("CollectionService")
local X0, X1, Z0, Z1, STEP = 280, 365, -758, -600, 0.5
local NX, NZ = math.floor((X1 - X0) / STEP), math.floor((Z1 - Z0) / STEP)
local W, H, LIFT, MAXDH = 3, 4.2, 0.25, 0.08

local UNPAVED = { Ground = true, Lawn = true, RiverRock = true, Mulch = true, Soil = true, Grass = true, Turf = true }
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local op = OverlapParams.new()
op.RespectCanCollide = true

local function isDoor(p)
	local a = p
	while a and a ~= workspace do
		if CS:HasTag(a, "Door") then return true end
		a = a.Parent
	end
	return false
end

-- the surface under each spot, and whether the chair fits there
local surf, ok, q = {}, {}, 0
for i = 0, NX do
	for j = 0, NZ do
		local x, z = X0 + i * STEP, Z0 + j * STEP
		local r = workspace:Raycast(Vector3.new(x, 2.5, z), Vector3.new(0, -3, 0), rp)
		local k = i * 1000 + j
		if r and not UNPAVED[r.Instance.Name] and not UNPAVED[r.Instance.Parent.Name] then
			local h = r.Position.Y
			surf[k] = { x, z, h, r.Instance }
			local clear = true
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, h + LIFT + H / 2, z), Vector3.new(W, H, W), op) do
				if not isDoor(p) and not p:IsA("WedgePart") then
					clear = false
					break
				end
			end
			ok[k] = clear
		end
		q += 1
		if q % 2000 == 0 then task.wait() end
	end
end

local function idx(x, z)
	return math.floor((x - X0) / STEP + 0.5) * 1000 + math.floor((z - Z0) / STEP + 0.5)
end

local function area(s)
	local inst = s[4]
	return inst.Parent.Name .. "/" .. inst.Name
end

local function route(fromName, fx, fz, goals)
	local start = idx(fx, fz)
	local out = {}
	if not (surf[start] and ok[start]) then
		table.insert(out, string.format("%s: the start spot (%.1f, %.1f) isn't open", fromName, fx, fz))
		return out
	end
	local prev, dist, list, head = { [start] = -1 }, { [start] = 0 }, { start }, 1
	while head <= #list do
		local k = list[head]
		head += 1
		local i, j = k // 1000, k % 1000
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local ni, nj = i + d[1], j + d[2]
			if ni >= 0 and ni <= NX and nj >= 0 and nj <= NZ then
				local n = ni * 1000 + nj
				if prev[n] == nil and surf[n] and ok[n] and math.abs(surf[n][3] - surf[k][3]) <= MAXDH then
					prev[n] = k
					dist[n] = dist[k] + STEP
					table.insert(list, n)
				end
			end
		end
	end
	for _, g in goals do
		local gk = idx(g[2], g[3])
		if prev[gk] == nil then
			table.insert(out, string.format("%s -> %s: NOT reached", fromName, g[1]))
		else
			local maxdh, areas, seen, k = 0, {}, {}, gk
			while prev[k] ~= -1 do
				local p = prev[k]
				maxdh = math.max(maxdh, math.abs(surf[k][3] - surf[p][3]))
				local a = area(surf[k])
				if not seen[a] then
					seen[a] = true
					table.insert(areas, 1, a)
				end
				k = p
			end
			table.insert(out, string.format("%s -> %s: reached, %.1f long, largest rise between spots %.3f; by %s", fromName, g[1], dist[gk], maxdh, table.concat(areas, ", ")))
		end
	end
	return out
end

local INSIDE = { "the reception (inside the doors)", 293.5, -693.5 }
local COUNTER = { "the estimating desk's low counter", 294.5, -697.5 }
local RESTROOM = { "the restroom (beside the toilet)", 294.5, -675 }
local ALL = { INSIDE, COUNTER, RESTROOM }

local lines = {}
for _, l in route("The accessible space's aisle (289..294)", 291.5, -742, ALL) do table.insert(lines, l) end
for _, l in route("Commerce Way's south walk, west", 300, -751.5, ALL) do table.insert(lines, l) end
for _, l in route("Commerce Way's south walk, east of the driveway", 358, -751.5, { INSIDE }) do table.insert(lines, l) end
local text = table.concat(lines, "\n")
print(text)
return text
