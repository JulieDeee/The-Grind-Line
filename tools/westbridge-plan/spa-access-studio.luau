--!nocheck
-- (Milestone 12.5) Motor Row Precision Auto Spa: can staff reach every workstation and the tunnel's
-- equipment, and can a wheelchair user reach the reception, its low counter, the restroom and the
-- accessible vacuum station from Loop East's walk (from the north and from the south) and from the
-- accessible vacuum space? Run in Studio (the command bar or execute_luau), Grind Line Test, after
-- AutoSpa.luau's sections. Changes nothing. (As auto-service-access-studio.luau.)
--
-- 1. Staff: a person (a box 1.8 x 4.8 x 1.8, 0.6 clear of the floor, so they step over anything
--    lower) is walked over a 0.5 grid from the reception, the bays, the lot, the tunnel and the
--    service walk, through the doors (open), up and down the steps; every workstation and piece of
--    equipment (the Station and Equipment attributes) and the furniture people use must be within
--    2.2 of a spot reached.
-- 2. The public, in a wheelchair (a box 3 wide and 4.2 high, 0.25 clear of the surface) on paved
--    surfaces only, from one spot to the next only where the surface changes by no more than 0.08
--    (no kerb, step or lip), never through anything solid but doors and ramps: the shortest way from
--    each start to each goal.
-- 3. The workstations, by kind.
local CS = game:GetService("CollectionService")
local spa = workspace.Westbridge.MotorRow.AutoSpa
local function isDoor(p)
	local a = p
	while a and a ~= workspace do
		if CS:HasTag(a, "Door") then return true end
		a = a.Parent
	end
	return false
end
local lines = {}

-- 1. staff
local REG = { -- x0, x1, z0, z1, floor, area (the first match wins)
	{ 638.0, 638.6, -533.9, -529.9, 0.8, "entrance threshold" },
	{ 638.0, 638.6, -522.0, -510.0, 0.25, "bay door sill" },
	{ 638.0, 638.6, -507.0, -495.0, 0.25, "bay door sill" },
	{ 638.0, 638.6, -492.0, -480.0, 0.25, "bay door sill" },
	{ 652.4, 655.6, -523.625, -523.375, 0.8, "reception's bay door" },
	{ 652.4, 655.6, -523.375, -522.6, 0.55, "its step" },
	{ 667.0, 670.4, -523.625, -523.375, 0.8, "staff room's supplies door" },
	{ 667.0, 670.4, -523.375, -522.6, 0.55, "its step" },
	{ 673.4, 674.0, -532.4, -529.0, 0.8, "staff room's side door" },
	{ 674.0, 674.9, -532.4, -529.0, 0.55, "its step" },
	{ 655.875, 656.125, -533.6, -530.0, 0.8, "restroom door" },
	{ 665.875, 666.125, -521.0, -517.6, 0.25, "supplies door" },
	{ 665.875, 666.125, -490.0, -486.6, 0.25, "plant door" },
	{ 673.4, 674.0, -499.8, -496.4, 0.25, "service door" },
	{ 638.6, 655.875, -533.9, -523.625, 0.8, "reception" },
	{ 656.125, 661.875, -533.9, -523.625, 0.8, "restroom" },
	{ 662.125, 673.4, -533.9, -523.625, 0.8, "staff room" },
	{ 638.6, 665.875, -523.375, -479.1, 0.25, "bays" },
	{ 666.125, 673.4, -523.375, -501.125, 0.25, "supplies" },
	{ 666.125, 673.4, -500.875, -479.1, 0.25, "wash plant" },
	{ 674.0, 677.0, -536.0, -478.5, 0.25, "service walk" },
	{ 634.0, 638.0, -536.0, -529.5, 0.8, "landing" },
	{ 634.0, 638.0, -529.5, -522.9, 0.55, "ramp" },
	{ 634.0, 638.0, -522.9, -478.5, 0.25, "front walk" },
	{ 599.0, 634.0, -536.0, -532.5, 0.8, "walk in" },
	{ 630.0, 640.0, -560.0, -558.5, 0.8, "pay island 1" },
	{ 624.0, 648.0, -548.5, -546.5, 0.8, "pay island 2" },
	{ 678.0, 695.0, -536.5, -476.5, 0.2, "tunnel" },
	{ 594.0, 599.0, -560.0, -456.0, 0.8, "Loop walk" },
	{ 599.0, 698.0, -560.0, -456.0, 0.2, "lot" },
}
local GX0, GX1, GZ0, GZ1, STEP = 594.25, 697.75, -559.75, -456.25, 0.5
local function floorAt(x, z)
	for _, r in REG do
		if x >= r[1] and x <= r[2] and z >= r[3] and z <= r[4] then return r[5], r[6] end
	end
	return nil
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { spa }
op.RespectCanCollide = true
local open, q = {}, 0
for i = 0, math.floor((GX1 - GX0) / STEP) do
	local x = GX0 + i * STEP
	for j = 0, math.floor((GZ1 - GZ0) / STEP) do
		local z = GZ0 + j * STEP
		local f = floorAt(x, z)
		if f then
			local blocked = false
			for _, h in workspace:GetPartBoundsInBox(CFrame.new(x, f + 3, z), Vector3.new(1.8, 4.8, 1.8), op) do
				if not isDoor(h) and not h:IsA("WedgePart") then
					blocked = true
					break
				end
			end
			if not blocked then open[i * 1000 + j] = { x, z, f } end
			q += 1
			if q % 2500 == 0 then task.wait() end
		end
	end
end
local seen, list, head = {}, {}, 1
local function push(x, z)
	local k = math.floor((x - GX0) / STEP + 0.5) * 1000 + math.floor((z - GZ0) / STEP + 0.5)
	if open[k] and not seen[k] then
		seen[k] = true
		table.insert(list, k)
	end
	return open[k] ~= nil
end
local function flood()
	while head <= #list do
		local k = list[head]
		head += 1
		local i, j = k // 1000, k % 1000
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local n = (i + d[1]) * 1000 + (j + d[2])
			if open[n] and not seen[n] and math.abs(open[n][3] - open[k][3]) <= 0.6 then
				seen[n] = true
				table.insert(list, n)
			end
		end
	end
end
local starts = {}
for _, s in { { "the reception", 645.25, -531.25 }, { "the bays", 650.25, -500.25 }, { "the lot", 610.25, -540.25 }, { "the tunnel", 680.25, -530.25 }, { "the service walk", 675.75, -505.25 } } do
	local okStart = push(s[2], s[3])
	flood()
	table.insert(starts, s[1] .. (if okStart then "" else " (start NOT open)") .. " " .. #list)
end
local cells, per = {}, {}
for k in seen do
	table.insert(cells, open[k])
	local _, a = floorAt(open[k][1], open[k][2])
	per[a] = (per[a] or 0) + 1
end
-- what staff must reach: the workstations and equipment (not the areas: the lanes, the spaces, the
-- bays, the tunnel, the rooms), and the furniture people use
local AREAS = { PayLane = 1, VacuumSpace = 1, DetailingBay = 1, WashTunnel = 1, TunnelLoading = 1, Restroom = 1, StaffRoom = 1, WaitingArea = 1, Crossing = 1, Ramp = 1 }
local NAMES = { SawyerToilet = 1, SawyerVanity = 1, Sink = 1, Locker = 1, CoffeeStation = 1, CateringMiniFridge = 1, BreakroomTable = 1, TCCoffeeBrewer = 1, Counter = 1, Shelving = 1, UtilitySink = 1, ControlPanel = 1, ReclaimTank = 1, Pump = 1 }
local fixtures, kinds, equipment, nStations, nEquip, nFurniture = {}, {}, {}, 0, 0, 0
for _, d in spa:GetDescendants() do
	local st = d:GetAttribute("Station")
	local eq = d:GetAttribute("Equipment")
	if st then kinds[st] = (kinds[st] or 0) + 1 end
	if eq then equipment[eq] = (equipment[eq] or 0) + 1 end
	if (st and not AREAS[st]) or eq or NAMES[d.Name] then
		local c, s
		if d:IsA("Model") then c, s = d:GetBoundingBox() elseif d:IsA("BasePart") then c, s = d.CFrame, d.Size end
		if c then
			local hx = math.abs(c.RightVector.X) * s.X / 2 + math.abs(c.UpVector.X) * s.Y / 2 + math.abs(c.LookVector.X) * s.Z / 2
			local hz = math.abs(c.RightVector.Z) * s.X / 2 + math.abs(c.UpVector.Z) * s.Y / 2 + math.abs(c.LookVector.Z) * s.Z / 2
			if st then nStations += 1 elseif eq then nEquip += 1 else nFurniture += 1 end
			table.insert(fixtures, { name = if st then st .. tostring(d:GetAttribute("StationNumber") or "") elseif eq then d.Name else d.Name, x0 = c.Position.X - hx, x1 = c.Position.X + hx, z0 = c.Position.Z - hz, z1 = c.Position.Z + hz })
		end
	end
end
local missing, reached = {}, 0
for _, fx in fixtures do
	local ok = false
	for _, c in cells do
		local dx = math.max(fx.x0 - c[1], 0, c[1] - fx.x1)
		local dz = math.max(fx.z0 - c[2], 0, c[2] - fx.z1)
		if dx * dx + dz * dz <= 2.2 * 2.2 then
			ok = true
			break
		end
	end
	if ok then reached += 1 else table.insert(missing, fx.name) end
end
local ps = {}
for a, n in per do table.insert(ps, a .. " " .. n) end
table.sort(ps)
table.insert(lines, string.format("[Auto Spa staff] %d spots reached (running total after each start: %s): %s. Reached %d of %d (%d workstations, %d pieces of wash equipment, %d pieces of furniture and equipment)%s", #cells, table.concat(starts, ", "), table.concat(ps, ", "), reached, #fixtures, nStations, nEquip, nFurniture, if #missing > 0 then "; NOT reached: " .. table.concat(missing, ", ") else ""))

-- 2. the public, in a wheelchair
local X0, X1, Z0, Z1 = 594.25, 698, -566, -456.25
local NX, NZ = math.floor((X1 - X0) / STEP), math.floor((Z1 - Z0) / STEP)
local W, H, LIFT, MAXDH = 3, 4.2, 0.25, 0.08
local UNPAVED = { Ground = true, Lawn = true, Gravel = true, Kerb = true, RiverRock = true, Mulch = true, Soil = true, Grass = true, Turf = true }
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local op2 = OverlapParams.new()
op2.RespectCanCollide = true
local surf, ok = {}, {}
for i = 0, NX do
	for j = 0, NZ do
		local x, z = X0 + i * STEP, Z0 + j * STEP
		local r = workspace:Raycast(Vector3.new(x, 2.5, z), Vector3.new(0, -3, 0), rp)
		local k = i * 1000 + j
		if r and not UNPAVED[r.Instance.Name] and not UNPAVED[r.Instance.Parent.Name] then
			local h = r.Position.Y
			surf[k] = { x, z, h, r.Instance }
			local clear = true
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, h + LIFT + H / 2, z), Vector3.new(W, H, W), op2) do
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
local function idx(x, z) return math.floor((x - X0) / STEP + 0.5) * 1000 + math.floor((z - Z0) / STEP + 0.5) end
local function route(fromName, fx, fz, goals)
	local start = idx(fx, fz)
	if not (surf[start] and ok[start]) then
		table.insert(lines, string.format("%s: the start spot (%.2f, %.2f) isn't open", fromName, fx, fz))
		return
	end
	local prev, dist, lst, hd = { [start] = -1 }, { [start] = 0 }, { start }, 1
	while hd <= #lst do
		local k = lst[hd]
		hd += 1
		local i, j = k // 1000, k % 1000
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local ni, nj = i + d[1], j + d[2]
			if ni >= 0 and ni <= NX and nj >= 0 and nj <= NZ then
				local n = ni * 1000 + nj
				if prev[n] == nil and surf[n] and ok[n] and math.abs(surf[n][3] - surf[k][3]) <= MAXDH then
					prev[n] = k
					dist[n] = dist[k] + STEP
					table.insert(lst, n)
				end
			end
		end
	end
	for _, g in goals do
		local gk = idx(g[2], g[3])
		if prev[gk] == nil then
			table.insert(lines, string.format("%s -> %s: NOT reached", fromName, g[1]))
		else
			local maxdh, areas, sn, k = 0, {}, {}, gk
			while prev[k] ~= -1 do
				local p = prev[k]
				maxdh = math.max(maxdh, math.abs(surf[k][3] - surf[p][3]))
				local a = surf[k][4].Parent.Name .. "/" .. surf[k][4].Name
				if not sn[a] then
					sn[a] = true
					table.insert(areas, 1, a)
				end
				k = p
			end
			table.insert(lines, string.format("%s -> %s: reached, %.1f long, largest rise between spots %.3f; by %s", fromName, g[1], dist[gk], maxdh, table.concat(areas, ", ")))
		end
	end
end
local INSIDE = { "the reception (inside the door)", 640.25, -531.75 }
local COUNTER = { "the service counter's low section", 648.75, -528.75 }
local RESTROOM = { "the restroom (beside the toilet)", 658.25, -526.25 }
local VACUUM = { "the accessible vacuum station (beside it, in its aisle)", 604.25, -507.25 }
local ALL = { INSIDE, COUNTER, RESTROOM, VACUUM }
route("The accessible vacuum space's aisle", 606.25, -505.25, ALL)
route("Loop East's walk, from the north", 596.75, -562.25, ALL)
route("Loop East's walk, from the south", 596.75, -470.25, ALL)

-- 3. the workstations, by kind; the wash equipment, by kind
local ks, es = {}, {}
local total, etotal = 0, 0
for kname, n in kinds do
	table.insert(ks, kname .. " " .. n)
	total += n
end
for kname, n in equipment do
	table.insert(es, kname .. " " .. n)
	etotal += n
end
table.sort(ks)
table.sort(es)
table.insert(lines, string.format("[Auto Spa workstations] %d: %s", total, table.concat(ks, ", ")))
table.insert(lines, string.format("[Auto Spa wash equipment] %d: %s", etotal, table.concat(es, ", ")))
local text = table.concat(lines, "\n")
print(text)
return text
