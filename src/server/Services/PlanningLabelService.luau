-- (Q-T10, Julie's phone playtest 2026-12-19; World Development's item W15) The floating planning
-- labels over Westbridge's greybox (Workspace.WestbridgeGreybox: the districts, roads and sites, made
-- by tools/westbridge-greybox) are for building the town, not for players. Scripts don't run in
-- Studio's edit view, so they stay visible there; when the game runs, this switches every one of
-- them off, and any label a later greybox build adds. Nothing is deleted: the labels stay in the
-- place, and the greybox's blocks themselves are untouched.

local Workspace = game:GetService("Workspace")

local PlanningLabelService = {}

local FOLDER = "WestbridgeGreybox"

local function hide(inst: Instance)
	if inst:IsA("BillboardGui") then
		inst.Enabled = false
	end
end

function PlanningLabelService.Start()
	local folder = Workspace:FindFirstChild(FOLDER)
	if not folder then
		return
	end
	for _, d in folder:GetDescendants() do
		hide(d)
	end
	folder.DescendantAdded:Connect(hide)
end

return PlanningLabelService
