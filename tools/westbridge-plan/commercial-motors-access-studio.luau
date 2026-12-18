--!nocheck
-- (Milestone 12.4) Westbridge Commercial Motors: can staff reach every workstation and fixture? Run in
-- Studio (the command bar or execute_luau), Grind Line Test, after CommercialMotors.luau's sections.
-- A person (a box 1.8 x 4.8 x 1.8, standing 0.6 clear of the floor so they step over anything lower) is
-- walked over a 0.5 grid from the showroom's doors and from the bays' apron, through the doors (open);
-- every desk, counter, shelf, bench, tool chest, lift, the restroom's and staff room's fixtures and the
-- lounge must be within 2.2 of a spot they reach (an arm's length from their middle). Prints the spots
-- reached by area and any fixture not reached. Changes nothing.
local CS = game:GetService("CollectionService")
local cm = workspace.Westbridge.MotorRow.CommercialMotors
local REG = { -- x0, x1, z0, z1, floor, area (the first match wins)
	{ 648, 648.6, -735, -731.5, 0.5, "threshold" },
	{ 601.7, 644.3, -745.3, -725.7, 0.8, "showroom" },
	{ 644.3, 648, -746, -725, 0.8, "link" },
	{ 648.6, 696.4, -745.4, -700, 0.25, "shop" },
	{ 599, 648, -725, -721, 0.8, "walk" },
	{ 648, 697, -700, -690, 0.2, "apron" },
}
local function floorAt(x, z)
	for _, r in REG do
		if x >= r[1] and x <= r[2] and z >= r[3] and z <= r[4] then return r[5], r[6] end
	end
	return nil
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { cm }
op.RespectCanCollide = true
local function isDoor(p)
	local a = p.Parent
	while a and a ~= cm do
		if CS:HasTag(a, "Door") then return true end
		a = a.Parent
	end
	return false
end
local STEP = 0.5
local open, q = {}, 0
for i = 0, math.floor((698 - 599) / STEP) do
	local x = 599 + i * STEP
	for j = 0, math.floor((746 - 690) / STEP) do
		local z = -746 + j * STEP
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
local function push(i, j)
	local k = i * 1000 + j
	if open[k] and not seen[k] then
		seen[k] = true
		table.insert(list, k)
	end
end
local function flood()
	while head <= #list do
		local k = list[head]
		head += 1
		local i, j = k // 1000, k % 1000
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local n = (i + d[1]) * 1000 + (j + d[2])
			if open[n] and math.abs(open[n][3] - open[k][3]) <= 0.6 then push(i + d[1], j + d[2]) end
		end
	end
end
push(math.floor((613.5 - 599) / STEP), math.floor((-723 + 746) / STEP)) -- the showroom's doors
flood()
local fromDoors = #list
push(math.floor((672.5 - 599) / STEP), math.floor((-695 + 746) / STEP)) -- the bays' apron
flood()
local cells, per = {}, {}
for k in seen do
	table.insert(cells, open[k])
	local _, a = floorAt(open[k][1], open[k][2])
	per[a] = (per[a] or 0) + 1
end
-- the fixtures: every workstation (not whole rooms) and the furniture people use
local NAMES = { Sofa = 1, Armchair = 1, DiningSet = 1, CateringMiniFridge = 1, SawyerToilet = 1, SawyerVanity = 1, CMAirCompressor = 1, CMOilDrum = 1, TyreRack = 1, FilingCabinet = 1, Sink = 1, HandDryer = 1, BrochureStand = 1, TwoPostLift = 1, SpillPallet = 1 }
local fixtures = {}
for _, d in cm.Interior:GetDescendants() do
	local st = d:GetAttribute("Station")
	if (st and st ~= "Restroom" and st ~= "StaffRoom") or NAMES[d.Name] then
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
			table.insert(fixtures, { name = name, x0 = c.Position.X - hx, x1 = c.Position.X + hx, z0 = c.Position.Z - hz, z1 = c.Position.Z + hz })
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
local msg = string.format("[CM access] %d spots reached (%d from the showroom's doors): %s. Fixtures reached %d of %d%s", #cells, fromDoors, table.concat(ps, ", "), reached, #fixtures, if #missing > 0 then "; NOT reached: " .. table.concat(missing, ", ") else "")
print(msg)
return msg
