--!nocheck
-- (Milestone 12.7) Motor Row Premier Automotive, as built: can staff reach every workstation and what
-- they use; can a wheelchair user reach the doors, reception's low counter, a sales desk, the lounge,
-- the coffee bar, the handover bay, both restrooms and a finance office from Gateway Drive's sidewalk,
-- from the accessible space and from the walk's north end; are the vehicles' routes (the lane, the
-- aisle, the ramp lane, the plaza to the turntable and the vehicle door, the handover bay, the plinths)
-- clear of anything solid; and where does the red maple's crown reach (the sign, the walk, the
-- drivers' view)? Run in Studio (the command bar or execute_luau), Grind Line Test, after
-- PremierAutomotive.luau's sections. Changes nothing. (As em-access-studio.luau, with Premier's
-- floors, starts and goals.)
--
-- 1. Staff: a person (a box 1.8 x 4.8 x 1.8, 0.6 clear of the floor, so they step over anything
--    lower) walked over a 0.5 grid from the hall, the lounge, the plaza, the lot and the west walk,
--    through the doors (open); every workstation (the Station attribute, not the areas) and the
--    furniture people use must be within 2.2 of a spot reached.
-- 2. The public, in a wheelchair (a box 3 wide and 4.2 high, 0.25 clear of the surface) on paved
--    surfaces only, from one spot to the next only where the surface changes by no more than 0.08
--    (no kerb, step or lip), never through anything solid but doors and ramps. (The plaza's granite
--    kerb is flush with the setts and the ramps, so it counts as paving.)
-- 3. The vehicles' routes: anything solid (CanCollide) from 0.3 to 6 above each route's surface,
--    apart from the vehicles parked on it.
-- 4. The red maple: its crown's and trunk's extents.
-- 5. The workstations, by kind.
local CS = game:GetService("CollectionService")
local pa = workspace.Westbridge.MotorRow.PremierAutomotive
local function isDoor(p)
	local a = p
	while a and a ~= workspace do
		if CS:HasTag(a, "Door") then return true end
		a = a.Parent
	end
	return false
end
local function under(p, name)
	local a = p
	while a and a ~= workspace do
		if a.Name == name then return true end
		a = a.Parent
	end
	return false
end
local lines = {}

-- 1. staff
local REG = { -- x0, x1, z0, z1, floor, area (the first match wins)
	{ 272.0, 277.0, -553.6, -553.0, 0.8, "main doors' threshold" },
	{ 229.0, 239.0, -553.6, -553.0, 0.8, "vehicle door's sill" },
	{ 212.0, 212.6, -566.0, -562.0, 0.8, "side door's threshold" },
	{ 212.6, 278.4, -596.4, -585.0, 0.8, "back rooms" },
	{ 212.6, 228.0, -585.0, -553.6, 0.8, "lounge" },
	{ 228.0, 278.4, -585.0, -553.6, 0.8, "hall" },
	{ 208.0, 212.0, -597.0, -553.0, 0.8, "side walk" },
	{ 208.0, 285.0, -553.0, -524.0, 0.8, "plaza" },
	{ 204.0, 208.0, -597.0, -451.0, 0.8, "west walk" },
	{ 263.0, 283.0, -456.0, -451.0, 0.8, "driveway crossing" },
	{ 208.0, 285.0, -524.0, -456.0, 0.2, "lot" },
}
local GX0, GX1, GZ0, GZ1, STEP = 204.25, 284.75, -596.75, -451.25, 0.5
local function floorAt(x, z)
	for _, r in REG do
		if x >= r[1] and x <= r[2] and z >= r[3] and z <= r[4] then return r[5], r[6] end
	end
	return nil
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { pa }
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
for _, s in { { "the hall", 250.25, -556.25 }, { "the lounge", 224.25, -560.25 }, { "the plaza", 240.25, -530.25 }, { "the lot", 240.25, -494.25 }, { "the west walk", 206.25, -500.25 } } do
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
-- what staff must reach: the workstations and equipment (not the areas: the spaces, the zones, the
-- rooms, the lounge, the walks), and the furniture people use
local AREAS = { DisplaySpace = 1, CustomerSpace = 1, TestDriveStart = 1, PeoplesWay = 1, HandoverBay = 1, Restroom = 1, StaffRoom = 1, Lounge = 1, FinanceOffice = 1, SalesManager = 1, Crossing = 1, Ramp = 1, PlazaRamp = 1, Walk = 1 }
local NAMES = { SawyerToilet = 1, SawyerVanity = 1, Sink = 1, Locker = 1, CateringMiniFridge = 1, BreakroomTable = 1, TCCoffeeBrewer = 1, Counter = 1, Desk = 1, FilingCabinet = 1, TCPosTerminal = 1, Sofa = 1, Armchair = 1, LowTable = 1 }
local fixtures, kinds, nStations, nFurniture = {}, {}, 0, 0
for _, d in pa:GetDescendants() do
	local st = d:GetAttribute("Station")
	if st then kinds[st] = (kinds[st] or 0) + 1 end
	if (st and not AREAS[st]) or NAMES[d.Name] then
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
table.insert(lines, string.format("[Premier Automotive staff] %d spots reached (running total after each start: %s): %s. Reached %d of %d (%d workstations, %d pieces of furniture and equipment)%s", #cells, table.concat(starts, ", "), table.concat(ps, ", "), reached, #fixtures, nStations, nFurniture, if #missing > 0 then "; NOT reached: " .. table.concat(missing, ", ") else ""))

-- 2. the public, in a wheelchair
local X0, X1, Z0, Z1 = 204.25, 292.75, -597, -451.25
local NX, NZ = math.floor((X1 - X0) / STEP), math.floor((Z1 - Z0) / STEP)
local W, H, LIFT, MAXDH = 3, 4.2, 0.25, 0.08
local UNPAVED = { Ground = true, Lawn = true, Gravel = true, Kerb = true, RiverRock = true, Mulch = true, Soil = true, Grass = true, Turf = true }
local function unpaved(p)
	if under(p, "Plaza") and p.Name == "Kerb" then return false end -- (flush granite edging)
	return UNPAVED[p.Name] or UNPAVED[p.Parent.Name]
end
local rp = RaycastParams.new()
rp.RespectCanCollide = true
local op2 = OverlapParams.new()
op2.RespectCanCollide = true
-- (round pieces standing upright, the turntable and the bollards, by their real shape: the box
-- query sees a square round each, which closes the corners between the turntable and the bollards)
local function blocks(p, x, cy, z, hw, hh)
	if p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and math.abs(p.CFrame.RightVector.Y) > 0.99 then
		local r, c = p.Size.Y / 2, p.Position
		if c.Y + p.Size.X / 2 <= cy - hh or c.Y - p.Size.X / 2 >= cy + hh then return false end
		local dx = math.max(x - hw - c.X, 0, c.X - (x + hw))
		local dz = math.max(z - hw - c.Z, 0, c.Z - (z + hw))
		return dx * dx + dz * dz < r * r
	end
	return true
end
local surf, ok = {}, {}
for i = 0, NX do
	for j = 0, NZ do
		local x, z = X0 + i * STEP, Z0 + j * STEP
		local r = workspace:Raycast(Vector3.new(x, 2.5, z), Vector3.new(0, -3, 0), rp)
		local k = i * 1000 + j
		if r and not unpaved(r.Instance) then
			local h = r.Position.Y
			surf[k] = { x, z, h, r.Instance }
			local clear = true
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, h + LIFT + H / 2, z), Vector3.new(W, H, W), op2) do
				if not isDoor(p) and not p:IsA("WedgePart") and blocks(p, x, h + LIFT + H / 2, z, W / 2, H / 2) then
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
	{ "the plaza at the doors", 274.25, -550.5 },
	{ "inside the doors", 274.25, -556.5 },
	{ "reception's low counter", 266.75, -556.0 },
	{ "a sales desk (the customer's side)", 269.75, -573.5 },
	{ "the handover bay", 234.25, -560.5 },
	{ "the lounge", 224.75, -570.5 },
	{ "the coffee bar", 216.25, -581.0 },
	{ "restroom 1 (inside)", 226.75, -588.5 },
	{ "restroom 2 (inside)", 233.75, -588.5 },
	{ "a finance office (inside its door)", 240.75, -588.5 },
}
route("The accessible space's aisle", 278.75, -510.0, GOALS)
route("Gateway Drive's sidewalk, west of the driveway", 240.25, -453.5, GOALS)
route("Gateway Drive's sidewalk, across the driveway from the east", 290.25, -453.5, GOALS)
route("The west walk's north end", 206.25, -595.0, GOALS)

-- 3. the vehicles' routes: what's solid in each, 0.3 to 6 above its surface (the parked vehicles aside)
local veh = pa:FindFirstChild("Vehicles")
local op3 = OverlapParams.new()
op3.RespectCanCollide = true
op3.FilterType = Enum.RaycastFilterType.Exclude
op3.FilterDescendantsInstances = { veh }
local ROUTES = { -- name, x0, x1, z0, z1, surface
	{ "the lane from Gateway Drive (and the driveway)", 263, 283, -482, -451, 0.2 },
	{ "the aisle", 208, 285, -506, -482, 0.2 },
	{ "the ramp lane up to the plaza", 208, 222, -524, -506, 0.2 },
	{ "the plaza, the ramp to the vehicle door and the turntable", 208, 262, -553, -524, 0.8 },
	{ "the handover bay", 229, 239, -576, -553.6, 0.8 },
	{ "the hall from the vehicle door to the plinths", 239, 263, -582, -553.6, 0.8 },
}
for _, r in ROUTES do
	local cx, cz = (r[2] + r[3]) / 2, (r[4] + r[5]) / 2
	local hits, names = 0, {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(cx, r[6] + 0.3 + 2.85, cz), Vector3.new(r[3] - r[2] - 0.1, 5.7, r[5] - r[4] - 0.1), op3) do
		if p.CanCollide and p.Transparency < 1 then
			hits += 1
			local n = p.Parent.Name .. "/" .. p.Name
			names[n] = (names[n] or 0) + 1
		end
	end
	local ns = {}
	for n, c in names do table.insert(ns, n .. (if c > 1 then " x" .. c else "")) end
	table.sort(ns)
	table.insert(lines, string.format("[Route] %s: %d solid pieces%s", r[1], hits, if hits > 0 then ": " .. table.concat(ns, ", ") else ""))
end

-- 4. the red maple: where its leaves and branches really are (rays cast up from just above the
-- ground every 0.25 across the bed and round it: the first thing hit is the crown's underside; its
-- rotated box overstates the reach)
local mp = pa.Site.Planting.SignBed:FindFirstChild("StoreMaple")
if mp then
	local rp4 = RaycastParams.new()
	rp4.FilterType = Enum.RaycastFilterType.Include
	rp4.FilterDescendantsInstances = { mp }
	local x0, x1, z0, z1, low, top, n = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge, 0
	local over = { walk = 0, display = 0, aisle = 0, sign = 0 }
	for i = 0, 96 do
		local x = 203 + i * 0.25
		for j = 0, 112 do
			local z = -484 + j * 0.25
			local r = workspace:Raycast(Vector3.new(x, 0.9, z), Vector3.new(0, 15, 0), rp4)
			if r then
				n += 1
				x0, x1, z0, z1 = math.min(x0, x), math.max(x1, x), math.min(z0, z), math.max(z1, z)
				low = math.min(low, r.Position.Y)
				if x < 208 then over.walk += 1 end
				if x > 222 then over.display += 1 end
				if z < -482 then over.aisle += 1 end
				if z > -460.2 then over.sign += 1 end
			end
			local d = workspace:Raycast(Vector3.new(x, 16, z), Vector3.new(0, -15, 0), rp4)
			if d then top = math.max(top, d.Position.Y) end
		end
		if i % 12 == 0 then task.wait() end
	end
	local sign = pa.Signs.MonumentSign.Granite
	table.insert(lines, string.format("[Red maple] leaves and branches over x %.2f..%.2f, z %.2f..%.2f (the bed x 208..222, z -482..-456), from %.1f up to %.1f; over the walk (x < 208) %d spots, over display space 1 (x > 222) %d, over the aisle (z < -482) %d, over or in front of the sign (z > %.1f) %d. The sign's top %.1f; the crown starts %.1f behind the sign's back.",
		x0, x1, z0, z1, low, top, over.walk, over.display, over.aisle, sign.Position.Z - sign.Size.Z / 2, over.sign, sign.Position.Y + sign.Size.Y / 2, (sign.Position.Z - sign.Size.Z / 2) - z1))
	local any = {}
	for _, d in mp:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then table.insert(any, d.Name) end
	end
	table.insert(lines, "[Red maple] solid: " .. (if #any > 0 then table.concat(any, ", ") else "nothing") .. "; " .. tostring(mp:GetAttribute("Kind")))
end

-- 5. the workstations, by kind
local ks, total = {}, 0
for kname, n in kinds do
	table.insert(ks, kname .. " " .. n)
	total += n
end
table.sort(ks)
table.insert(lines, string.format("[Premier Automotive workstations and zones] %d: %s", total, table.concat(ks, ", ")))
local text = table.concat(lines, "\n")
print(text)
return text
