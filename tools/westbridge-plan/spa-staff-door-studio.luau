--!nocheck
-- (World, 2026-12-25) Precision Auto Spa's way in, moved in the map as AutoSpa.luau has it on main
-- (44c1b63): the one WorkEntrance in Workspace.Westbridge.MotorRow.AutoSpa.Building re-pivoted to the
-- staff door on the east face, (673.7, 0.8, -530.7), facing east, its Label "staff door". No rebuild;
-- the kit's AutoSpa copy is left for Executive Development's sync. One Edit run of execute_luau; a
-- second run finds it already there. Prints what it did and how many marks Building holds after.
local AT = Vector3.new(673.7, 0.8, -530.7)
local OUT = Vector3.new(1, 0, 0)
local SITE, LABEL = "Precision Auto Spa", "staff door"
local CS = game:GetService("CollectionService")
local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
local building = mr and mr:FindFirstChild("AutoSpa") and mr.AutoSpa:FindFirstChild("Building")
if not building then return "no MotorRow.AutoSpa.Building: left alone" end
local marks = {}
for _, e in CS:GetTagged("WorkEntrance") do
	if e:IsDescendantOf(building) then table.insert(marks, e) end
end
if #marks ~= 1 then
	return string.format("Building holds %d WorkEntrance marks, not 1: left alone", #marks)
end
local e = marks[1]
local was = e:GetPivot()
local oldLabel = e:GetAttribute("Label")
local target = CFrame.lookAt(AT, AT + OUT)
local out
if (was.Position - AT).Magnitude < 0.01 and was.LookVector:Dot(OUT) > 0.999 and e:GetAttribute("Label") == LABEL then
	out = "already at the staff door"
else
	e:PivotTo(target)
	e:SetAttribute("Label", LABEL)
	out = string.format("moved from %s (Label %s) to %s, facing east, Label %s", tostring(was.Position), tostring(oldLabel), tostring(AT), LABEL)
end
local after = 0
for _, x in CS:GetTagged("WorkEntrance") do
	if x:IsDescendantOf(building) then after += 1 end
end
local others = 0
for _, x in CS:GetTagged("WorkEntrance") do
	if x:GetAttribute("Site") == SITE and not x:IsDescendantOf(building) and x:IsDescendantOf(workspace) then others += 1 end
end
return string.format("%s; Site %s; Building now holds %d mark(s); %d other mark(s) for the Spa elsewhere", out, tostring(e:GetAttribute("Site")), after, others)
