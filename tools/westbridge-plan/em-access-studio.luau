--!nocheck
-- (Milestone 12.6) Motor Row Economy Motors: can staff reach every workstation and what they use,
-- and can a wheelchair user reach the pavilion, its low counter, a sales desk, the waiting area, the
-- finance office and the restroom from Gateway Drive's sidewalk and from the accessible space? Run in
-- Studio (the command bar or execute_luau), Grind Line Test, after EconomyMotors.luau's sections.
-- Changes nothing. (As spa-access-studio.luau, with Economy Motors' floors, starts and goals.)
--
-- 1. Staff: a person (a box 1.8 x 4.8 x 1.8, 0.6 clear of the floor, so they step over anything
--    lower) is walked over a 0.5 grid from the sales floor, the lot, the garage's two bays and the
--    gap's walk, through the doors (open), up and down the steps; every workstation (the Station
--    attribute, not the areas) and the furniture people use must be within 2.2 of a spot reached.
-- 2. The public, in a wheelchair (a box 3 wide and 4.2 high, 0.25 clear of the surface) on paved
--    surfaces only, from one spot to the next only where the surface changes by no more than 0.08
--    (no kerb, step or lip), never through anything solid but doors and ramps.
-- 3. The workstations, by kind.
local CS = game:GetService("CollectionService")
local spa = workspace.Westbridge.MotorRow.EconomyMotors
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
	{ 346.0, 350.0, -573.6, -573.0, 0.8, "entrance threshold" },
	{ 318.5, 319.0, -578.4, -575.0, 0.8, "garage side door" },
	{ 317.6, 318.5, -578.4, -575.0, 0.55, "its step" },
	{ 290.0, 300.0, -573.5, -573.0, 0.25, "bay door sill" },
	{ 306.0, 316.0, -573.5, -573.0, 0.25, "bay door sill" },
	{ 325.6, 334.0, -596.4, -588.0, 0.8, "staff room" },
	{ 334.0, 341.0, -596.4, -588.0, 0.8, "restroom" },
	{ 341.0, 349.0, -596.4, -588.0, 0.8, "finance office" },
	{ 349.0, 356.4, -596.4, -588.0, 0.8, "manager's office" },
	{ 325.6, 356.4, -588.0, -573.6, 0.8, "sales floor" },
	{ 287.5, 302.5, -596.5, -573.5, 0.25, "bay 1" },
	{ 303.5, 318.5, -596.5, -573.5, 0.25, "bay 2" },
	{ 319.0, 325.0, -581.0, -573.0, 0.8, "gap walk" },
	{ 325.0, 357.0, -573.0, -569.0, 0.8, "porch" },
	{ 316.0, 325.0, -573.0, -569.0, 0.8, "kerb walk" },
	{ 357.0, 361.0, -597.0, -456.0, 0.8, "east walk" },
	{ 311.0, 331.0, -456.0, -451.0, 0.8, "driveway crossing" },
	{ 287.0, 357.0, -573.0, -456.0, 0.2, "lot" },
}
local GX0, GX1, GZ0, GZ1, STEP = 287.25, 360.75, -596.75, -451.25, 0.5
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
for _, s in { { "the sales floor", 340.25, -576.25 }, { "the lot", 321.25, -540.25 }, { "bay 1", 295.25, -575.25 }, { "bay 2", 311.25, -576.25 }, { "the gap's walk", 322.25, -575.25 } } do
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
local AREAS = { DisplaySpace = 1, CustomerSpace = 1, TurningArea = 1, TestDriveStart = 1, PrepBay = 1, Restroom = 1, StaffRoom = 1, WaitingArea = 1, FinanceOffice = 1, SalesManager = 1, Crossing = 1, Ramp = 1, Walk = 1 }
local NAMES = { SawyerToilet = 1, SawyerVanity = 1, Sink = 1, Locker = 1, CoffeeStation = 1, CateringMiniFridge = 1, BreakroomTable = 1, TCCoffeeBrewer = 1, Counter = 1, Desk = 1, FilingCabinet = 1, TCPosTerminal = 1, CMToolChest = 1, OilDrainCart = 1, DetailingCart = 1, CMAirCompressor = 1, Supplies = 1, TyreShelf = 1, ControlBox = 1 }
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
table.insert(lines, string.format("[Economy Motors staff] %d spots reached (running total after each start: %s): %s. Reached %d of %d (%d workstations, %d pieces of equipment, %d pieces of furniture and equipment)%s", #cells, table.concat(starts, ", "), table.concat(ps, ", "), reached, #fixtures, nStations, nEquip, nFurniture, if #missing > 0 then "; NOT reached: " .. table.concat(missing, ", ") else ""))

-- 2. the public, in a wheelchair
local X0, X1, Z0, Z1 = 287.25, 361.75, -597, -451.25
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
local GOALS = {
	{ "the porch at the doors", 348.25, -571.25 },
	{ "inside the doors", 348.25, -575.75 },
	{ "the welcome desk's low counter", 346.25, -575.75 },
	{ "a sales desk (the customer's side)", 335.25, -578.25 },
	{ "the waiting area", 351.25, -582.25 },
	{ "the finance office (inside its door)", 346.75, -589.75 },
	{ "the restroom (inside)", 337.75, -590.25 },
}
route("The accessible space's aisle", 354.75, -556.25, GOALS)
route("Gateway Drive's sidewalk, east of the driveway", 359.25, -453.75, GOALS)
route("Gateway Drive's sidewalk, across the driveway from the west", 305.25, -453.75, GOALS)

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
table.insert(lines, string.format("[Economy Motors workstations] %d: %s", total, table.concat(ks, ", ")))
table.insert(lines, string.format("[Economy Motors equipment] %d: %s", etotal, table.concat(es, ", ")))
local text = table.concat(lines, "\n")
print(text)
return text
