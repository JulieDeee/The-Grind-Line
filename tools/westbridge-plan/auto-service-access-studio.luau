--!nocheck
-- (Milestone 12.4) Motor Row Westbridge Auto Service: can staff reach every workstation, and can a
-- wheelchair user reach the office, its low counter and the restroom from Commerce Way (from the
-- Commons' side and from Collision & Recovery's) and from the accessible space? Run in Studio (the
-- command bar or execute_luau), Grind Line Test, after AutoService.luau's sections. Changes nothing.
--
-- 1. Staff (as collision-recovery-access-studio.luau): a person (a box 1.8 x 4.8 x 1.8, 0.6 clear of
--    the floor, so they step over anything lower) is walked over a 0.5 grid from the reception, the
--    bays' apron, the yard and Commerce Way's walk, through the doors (open), up and down the steps
--    between the office and the shop; every workstation (the Station attributes) and the furniture
--    people use must be within 2.2 of a spot reached.
-- 2. The public (as collision-recovery-public-access-studio.luau): a wheelchair (a box 3 wide and 4.2
--    high, 0.25 clear of the surface) on paved surfaces only, from one spot to the next only where
--    the surface changes by no more than 0.08 (no kerb, step or lip), never through anything solid
--    but doors and ramps: the shortest way from each start to each goal.
-- 3. The workstations, by kind.
local CS = game:GetService("CollectionService")
local as = workspace.Westbridge.MotorRow.AutoService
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
	{ 273.0, 273.6, -688.4, -685.4, 0.8, "threshold" },
	{ 273.0, 273.6, -675.4, -672.4, 0.8, "threshold" },
	{ 273.0, 273.6, -658.2, -655.2, 0.8, "threshold" },
	{ 272.2, 273.0, -688.4, -685.4, 0.55, "step" },
	{ 272.2, 273.0, -675.4, -672.4, 0.55, "step" },
	{ 272.2, 273.0, -658.2, -655.2, 0.55, "step" },
	{ 278.2, 282.2, -692.0, -691.4, 0.8, "office door" },
	{ 273.6, 282.4, -691.4, -647.6, 0.8, "office" },
	{ 274.0, 277.4, -647.6, -647.0, 0.8, "staff room's yard door" },
	{ 274.0, 277.4, -647.0, -645.8, 0.5, "its step" },
	{ 220.0, 223.4, -647.6, -647.0, 0.25, "yard door" },
	{ 266.0, 269.4, -647.6, -647.0, 0.25, "yard door" },
	{ 216.6, 273.0, -691.4, -667.8, 0.25, "shop" },
	{ 216.6, 273.0, -667.8, -647.6, 0.25, "back rooms" },
	{ 217.2, 272.0, -692.0, -691.4, 0.25, "door sills" },
	{ 275, 278, -734, -731, 0.8, "walk" },
	{ 275, 278, -741, -734, 0.5, "kerb ramp" },
	{ 278, 283, -749, -692, 0.8, "walk" },
	{ 205, 278, -745, -692, 0.2, "front lot" },
	{ 205, 225, -749, -745, 0.4, "driveway" },
	{ 196, 292, -752.5, -749, 0.8, "Commerce Way's walk" },
	{ 205.3, 216, -692, -647, 0.2, "yard drive" },
	{ 205.3, 282.7, -647, -605.3, 0.2, "yard" },
}
local GX0, GX1, GZ0, GZ1, STEP = 196.25, 292, -752.25, -605.5, 0.5
local function floorAt(x, z)
	for _, r in REG do
		if x >= r[1] and x <= r[2] and z >= r[3] and z <= r[4] then return r[5], r[6] end
	end
	return nil
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { as, workspace.Westbridge.MotorRow:FindFirstChild("CollisionRecovery") }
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
for _, s in { { "the reception", 280.25, -687.25 }, { "the bays' apron", 245.25, -700.25 }, { "the yard", 245.25, -635.25 }, { "Commerce Way's walk", 200.25, -750.75 } } do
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
local NAMES = { SawyerToilet = 1, SawyerVanity = 1, CMAirCompressor = 1, CMToolChest = 1, Sink = 1, Locker = 1, CoffeeStation = 1, Cabinet = 1, CateringMiniFridge = 1, BreakroomTable = 1, TCCoffeeBrewer = 1, Counter = 1, FireExtinguisher = 1, FirstAid = 1 }
local fixtures, kinds, nStations, nFurniture = {}, {}, 0, 0
for _, sec in { as.Interior, as.Site, as.Building, as.Signs } do
	for _, d in sec:GetDescendants() do
		local st = d:GetAttribute("Station")
		if st then kinds[st] = (kinds[st] or 0) + 1 end
		if (st and st ~= "Restroom" and st ~= "StaffRoom" and st ~= "AccessibleParking") or NAMES[d.Name] then
			local c, s
			if d:IsA("Model") then c, s = d:GetBoundingBox() elseif d:IsA("BasePart") then c, s = d.CFrame, d.Size end
			if c then
				local hx = math.abs(c.RightVector.X) * s.X / 2 + math.abs(c.UpVector.X) * s.Y / 2 + math.abs(c.LookVector.X) * s.Z / 2
				local hz = math.abs(c.RightVector.Z) * s.X / 2 + math.abs(c.UpVector.Z) * s.Y / 2 + math.abs(c.LookVector.Z) * s.Z / 2
				if st then nStations += 1 else nFurniture += 1 end
				table.insert(fixtures, { name = if st then st .. tostring(d:GetAttribute("StationNumber") or "") else d.Name, x0 = c.Position.X - hx, x1 = c.Position.X + hx, z0 = c.Position.Z - hz, z1 = c.Position.Z + hz })
			end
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
table.insert(lines, string.format("[Auto Service staff] %d spots reached (running total after each start: %s): %s. Fixtures reached %d of %d (%d workstations, %d pieces of furniture and equipment)%s", #cells, table.concat(starts, ", "), table.concat(ps, ", "), reached, #fixtures, nStations, nFurniture, if #missing > 0 then "; NOT reached: " .. table.concat(missing, ", ") else ""))

-- 2. the public, in a wheelchair
local X0, X1, Z0, Z1 = 196.25, 292, -755.25, -646.75
local NX, NZ = math.floor((X1 - X0) / STEP), math.floor((Z1 - Z0) / STEP)
local W, H, LIFT, MAXDH = 3, 4.2, 0.25, 0.08
local UNPAVED = { Ground = true, Lawn = true, RiverRock = true, Mulch = true, Soil = true, Grass = true, Turf = true }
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
local INSIDE = { "the reception (inside the doors)", 280.25, -688.75 }
local COUNTER = { "the service counter's low section", 279.25, -689.75 }
local RESTROOM = { "the restroom (beside the toilet)", 278.75, -671.25 }
local ALL = { INSIDE, COUNTER, RESTROOM }
route("The accessible space's aisle (272..278)", 273.75, -738.25, ALL)
route("Commerce Way's south walk, the Commons' side", 200.25, -750.75, ALL)
route("Commerce Way's south walk, Collision & Recovery's side", 290.25, -750.75, { INSIDE })

-- 3. the workstations, by kind
local ks = {}
local total = 0
for kname, n in kinds do
	table.insert(ks, kname .. " " .. n)
	total += n
end
table.sort(ks)
table.insert(lines, string.format("[Auto Service workstations] %d: %s", total, table.concat(ks, ", ")))
local text = table.concat(lines, "\n")
print(text)
return text
