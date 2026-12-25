--!nocheck
-- (World, 2026-12-25) Level 13's six ways in, put into Studio in one Edit run (execute_luau), for
-- the turn that times Level 13's jobs. Each is a WorkEntrance mark as WB.workEntrance makes it (the
-- tag, Site, Label; the pivot at the doorway's middle at floor level, facing out), put in the
-- section its builder builds the doors in, so a later rebuild of that section replaces it instead of
-- doubling it; a mark already there for the same Site is replaced. The five dealers' builders are
-- Executive Development's (the same five lines are with them); the Academy's is World's, so this
-- also gives the kit's copy of Academy.luau the line main adds, checked by length and Adler-32
-- against the disk, and left alone if it doesn't match. Nothing is deleted. Prints what it did.
local V = Vector3.new
local MARKS = {
	{ "Westbridge.MotorRow.CommercialMotors.Showroom", V(613.5, 0.8, -725.5), V(0, 0, 1), "Westbridge Commercial Motors", "front doors" },
	{ "Westbridge.MotorRow.CollisionRecovery.Building", V(318.75, 0.25, -697.5), V(0, 0, -1), "Motor Row Collision & Recovery", "body shop door" },
	{ "Westbridge.MotorRow.AutoService.Building", V(244.6, 0.25, -691.5), V(0, 0, -1), "Westbridge Auto Service", "service bay door" },
	{ "Westbridge.MotorRow.EconomyMotors.Building", V(348, 0.8, -573.5), V(0, 0, 1), "Economy Motors", "front doors" },
	{ "Westbridge.MotorRow.PremierAutomotive.Building", V(274.5, 0.8, -553.5), V(0, 0, 1), "Premier Automotive", "front doors" },
	{ "Westbridge.CommercePark.TransportAcademy.Shell.Entrance", V(-647.5, 0.8, -855), V(1, 0, 0), "T&L Academy", "main entrance" },
}
local CS = game:GetService("CollectionService")
local out = {}
local function find(path)
	local at = workspace
	for name in string.gmatch(path, "[^%.]+") do
		at = at:FindFirstChild(name)
		if not at then return nil end
	end
	return at
end
for _, mk in MARKS do
	local parent = find(mk[1])
	if not parent then
		table.insert(out, "MISSING " .. mk[1] .. ": " .. mk[4] .. " not placed")
		continue
	end
	local replaced = 0
	for _, e in CS:GetTagged("WorkEntrance") do
		if e:GetAttribute("Site") == mk[4] and e:IsDescendantOf(parent) then
			e.Parent = nil
			replaced += 1
		end
	end
	local m = Instance.new("Model")
	m.Name = "WorkEntrance"
	m.WorldPivot = CFrame.lookAt(mk[2], mk[2] + mk[3])
	m:SetAttribute("Site", mk[4])
	m:SetAttribute("Label", mk[5])
	m:AddTag("WorkEntrance")
	m.Parent = parent
	local others = 0
	for _, e in CS:GetTagged("WorkEntrance") do
		if e ~= m and e:GetAttribute("Site") == mk[4] and e:IsDescendantOf(workspace) then others += 1 end
	end
	table.insert(out, string.format("%s: %s at %s%s%s", mk[4], mk[5], tostring(mk[2]), replaced > 0 and " (replaced the one there)" or "", others > 0 and string.format(" (NOTE: %d other mark(s) for this site elsewhere)", others) or ""))
end

-- the kit's Academy.luau: the line main adds after the entrance mat
local function adler(s)
	local a, b = 1, 0
	for i = 1, #s do
		a = (a + string.byte(s, i)) % 65521
		b = (b + a) % 65521
	end
	return b * 65536 + a
end
local WANT_LEN, WANT_SUM = 137161, 1636111462
local ac = game.ServerStorage:FindFirstChild("WestbridgeKit") and game.ServerStorage.WestbridgeKit:FindFirstChild("Academy")
if not ac then
	table.insert(out, "kit: no WestbridgeKit.Academy, left alone")
else
	local src = ac.Source
	local MAT = [==[	onFace(en, FE, "Mat", ENTRY[1] - 0.5, ENTRY[2] + 0.5, FLOOR, FLOOR + 0.04, -4, 0, { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false })
]==]
	local ADD = [==[	-- (Level 13) the jobs' way in: the guide leads to the main entrance before the floor inside
	WB.workEntrance(en, V(B.x1 - 0.5, FLOOR, mid), V(1, 0, 0), "T&L Academy", "main entrance")
]==]
	if #src == WANT_LEN and adler(src) == WANT_SUM then
		table.insert(out, "kit: Academy already equal to the disk")
	else
		local a, b = string.find(src, MAT, 1, true)
		if not a or string.find(src, MAT, b + 1, true) then
			table.insert(out, "kit: Academy's entrance mat line not found once; left alone")
		else
			local new = string.sub(src, 1, b) .. ADD .. string.sub(src, b + 1)
			if #new == WANT_LEN and adler(new) == WANT_SUM then
				ac.Source = new
				table.insert(out, string.format("kit: Academy given the line, now %d / %d (equal to the disk)", WANT_LEN, WANT_SUM))
			else
				table.insert(out, string.format("kit: Academy would be %d / %d, not %d / %d (it differs from main elsewhere); left alone", #new, adler(new), WANT_LEN, WANT_SUM))
			end
		end
	end
end
return table.concat(out, "\n")
