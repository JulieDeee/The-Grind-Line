--!nocheck
-- (Milestone 12.4) Motor Row Collision & Recovery: can staff reach every workstation and fixture? Run
-- in Studio (the command bar or execute_luau), Grind Line Test, after CollisionRecovery.luau's
-- sections. As commercial-motors-access-studio.luau: a person (a box 1.8 x 4.8 x 1.8, standing 0.6
-- clear of the floor so they step over anything lower) is walked over a 0.5 grid from the reception,
-- the bays' apron and the yard, through the doors (open), up and down the steps between the wing and
-- the shop; every workstation (the Station attributes) and the furniture people use must be within 2.2
-- of a spot they reach (an arm's length from their middle). Prints the spots reached by area and any
-- fixture not reached. Changes nothing.
local CS = game:GetService("CollectionService")
local cr = workspace.Westbridge.MotorRow.CollisionRecovery
local REG = { -- x0, x1, z0, z1, floor, area (the first match wins)
	{ 301.35, 302.1, -695.4, -692.4, 0.8, "threshold" },
	{ 301.35, 302.1, -683, -680, 0.8, "threshold" },
	{ 301.35, 302.1, -664, -661, 0.8, "threshold" },
	{ 302.1, 302.9, -695.4, -692.4, 0.55, "step" },
	{ 302.1, 302.9, -683, -680, 0.55, "step" },
	{ 302.1, 302.9, -664, -661, 0.55, "step" },
	{ 289.6, 301.35, -699.4, -650.6, 0.8, "wing" },
	{ 297, 301, -650.6, -648.8, 0.5, "staff door step" },
	{ 302.1, 335.4, -697.4, -650.6, 0.25, "shop" },
	{ 301.5, 336, -698, -697.4, 0.25, "sill" },
	{ 301.5, 336, -650.6, -650, 0.25, "sill" },
	{ 301.5, 336, -704, -698, 0.21, "apron" },
	{ 336, 360.3, -704, -650, 0.2, "lane" },
	{ 285.7, 360.3, -650, -605.3, 0.2, "yard" },
}
local GX0, GX1, GZ0, GZ1, STEP = 285, 361, -705, -605, 0.5
local function floorAt(x, z)
	for _, r in REG do
		if x >= r[1] and x <= r[2] and z >= r[3] and z <= r[4] then return r[5], r[6] end
	end
	return nil
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { cr }
op.RespectCanCollide = true
local function isDoor(p)
	local a = p.Parent
	while a and a ~= cr do
		if CS:HasTag(a, "Door") then return true end
		a = a.Parent
	end
	return false
end
local open, q = {}, 0
for i = 0, math.floor((GX1 - GX0) / STEP) do
	local x = GX0 + i * STEP
	for j = 0, math.floor((GZ1 - GZ0) / STEP) do
		local z = GZ0 + j * STEP
		local f = floorAt(x, z)
		if f then
			local blocked = false
			for _, h in workspace:GetPartBoundsInBox(CFrame.new(x, f + 3, z), Vector3.new(1.8, 4.8, 1.8), op) do
				if not isDoor(h) then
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
	local i, j = math.floor((x - GX0) / STEP + 0.5), math.floor((z - GZ0) / STEP + 0.5)
	local k = i * 1000 + j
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
for _, s in { { "the reception", 293.5, -693.5 }, { "the bays' apron", 318.75, -701 }, { "the yard", 320, -640 } } do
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
-- the fixtures: every workstation (not whole rooms) and the furniture people use
local NAMES = { Sofa = 1, BreakTable = 1, CateringMiniFridge = 1, SawyerToilet = 1, SawyerVanity = 1, CMAirCompressor = 1, CMToolChest = 1, Sink = 1, Locker = 1, CoffeeStation = 1, FlammablesCabinet = 1, PanelRack = 1, Cabinet = 1 }
local fixtures, nStations, nFurniture = {}, 0, 0
for _, sec in { cr.Interior, cr.Site } do
	for _, d in sec:GetDescendants() do
		local st = d:GetAttribute("Station")
		if (st and st ~= "Restroom" and st ~= "StaffRoom" and st ~= "AccessibleParking") or NAMES[d.Name] then
			local c, s
			if d:IsA("Model") then
				c, s = d:GetBoundingBox()
			elseif d:IsA("BasePart") then
				c, s = d.CFrame, d.Size
			end
			if c then
				local hx = math.abs(c.RightVector.X) * s.X / 2 + math.abs(c.UpVector.X) * s.Y / 2 + math.abs(c.LookVector.X) * s.Z / 2
				local hz = math.abs(c.RightVector.Z) * s.X / 2 + math.abs(c.UpVector.Z) * s.Y / 2 + math.abs(c.LookVector.Z) * s.Z / 2
				local name = if st then st .. tostring(d:GetAttribute("StationNumber") or "") else d.Name
				if st then nStations += 1 else nFurniture += 1 end
				table.insert(fixtures, { name = name, x0 = c.Position.X - hx, x1 = c.Position.X + hx, z0 = c.Position.Z - hz, z1 = c.Position.Z + hz })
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
	if ok then
		reached += 1
	else
		table.insert(missing, fx.name)
	end
end
local ps = {}
for a, n in per do table.insert(ps, a .. " " .. n) end
table.sort(ps)
local msg = string.format("[C&R access] %d spots reached (running total after each start: %s): %s. Fixtures reached %d of %d (%d workstations, %d pieces of furniture and equipment)%s", #cells, table.concat(starts, ", "), table.concat(ps, ", "), reached, #fixtures, nStations, nFurniture, if #missing > 0 then "; NOT reached: " .. table.concat(missing, ", ") else "")
print(msg)
return msg
