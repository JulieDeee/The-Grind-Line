--!nocheck
-- (Milestone 12.4) The Commerce Way corner (rounded 2026-12-18): can people on foot and in a wheelchair
-- keep going round it? Run in Studio (the command bar or execute_luau), Grind Line Test, after MotorRow's
-- Streets and CommerceCrossing and the Travel Center's and Commercial Motors' Site sections. Changes
-- nothing.
--
-- As commercial-motors-public-access-studio.luau: a wheelchair (3 wide, 4.2 high, 0.4 clear of the
-- surface) moves over a 0.5 grid, from one spot to the next only where the surface changes little (below)
-- (no kerb, step or lip) and never through anything solid. Here it may use the sidewalks, the curb
-- ramps and the road only inside the crossing's markings (z -738..-733): no stepping off a kerb, no
-- crossing the road anywhere else, no going down a driveway ramp into the road. It prints each route's
-- length, its largest change in height and what it runs on.
local X0, X1, Z0, Z1, STEP = 530, 604, -758, -690, 0.5
local NX, NZ = math.floor((X1 - X0) / STEP), math.floor((Z1 - Z0) / STEP)
-- The crossing's curb ramps are Westbridge's standard ones (2.5 deep for the 0.6 kerb, as 32 of the 51 in town):
-- 0.12 over half a stud, and a 3-wide box on that slope needs 0.4 of lift to clear the walk behind it.
-- So this check allows 0.125 between spots and rides 0.4 clear: no kerb, step or lip still gets through.
local W, H, LIFT, MAXDH = 3, 4.2, 0.4, 0.125
local XING = { z0 = -738, z1 = -733 }

local UNPAVED = { Ground = true, Lawn = true, CommerceCorner = true, Grass = true, Mulch = true, Soil = true }
local ROAD = { Asphalt = true, BikeLane = true, EdgeLine = true, CenterLine = true, CenterDash = true, StopLine = true }
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local op = OverlapParams.new()
op.RespectCanCollide = true

local surf, ok, q = {}, {}, 0
for i = 0, NX do
	for j = 0, NZ do
		local x, z = X0 + i * STEP, Z0 + j * STEP
		local r = workspace:Raycast(Vector3.new(x, 2.5, z), Vector3.new(0, -3, 0), rp)
		local k = i * 1000 + j
		if r and not UNPAVED[r.Instance.Name] and not UNPAVED[r.Instance.Parent.Name] then
			local road = ROAD[r.Instance.Name] or ROAD[r.Instance.Parent.Name] or r.Instance.Parent.Name == "Driveway" and r.Instance.Name == "DriveRamp" and x > 570
			local inXing = z >= XING.z0 + 0.25 and z <= XING.z1 - 0.25 and x > 569 and x < 597
			if not road or inXing then
				local h = r.Position.Y
				surf[k] = { x, z, h, r.Instance }
				local clear = true
				for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, h + LIFT + H / 2, z), Vector3.new(W, H, W), op) do
					if not p:IsA("WedgePart") then
						clear = false
						break
					end
				end
				ok[k] = clear
			end
		end
		q += 1
		if q % 2000 == 0 then task.wait() end
	end
end

local function idx(x, z)
	return math.floor((x - X0) / STEP + 0.5) * 1000 + math.floor((z - Z0) / STEP + 0.5)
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
				local a = surf[k][4].Parent.Name .. "/" .. surf[k][4].Name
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

local WEST = { "the Loop's west walk, south of the truck exit", 569.5, -700 }
local EAST = { "the Loop's east walk", 596.5, -700 }
local CWEAST = { "the Loop's east walk at Commerce Way", 596.5, -752 }
local lines = {}
for _, l in route("Commerce Way's south walk (x 540)", 540, -751.5, { WEST, EAST, CWEAST }) do table.insert(lines, l) end
for _, l in route("The Loop's west walk (z -700)", 569.5, -700, { EAST }) do table.insert(lines, l) end
local text = table.concat(lines, "\n")
print(text)
return text
