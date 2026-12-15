--!nocheck
-- (Milestone 12.2) Times the greybox routes in a Studio playtest of Grind Line Test (Server context
-- via execute_luau). It walks (or, after the bicycle is ridden, rides) the player's character along
-- the streets with Humanoid:MoveTo and records GAME time (workspace.DistributedGameTime), so a slow
-- Studio frame rate doesn't stretch the result. Results land in _G.WBT.rows. For the bicycle: ride it first
-- (VehicleAction "Ride"), set _G.WBMODE = "bike", then run this again.
local MODE = _G.WBMODE or "walk"
local p = game.Players:GetPlayers()[1]
local ch = p.Character
local hum, hrp = ch:WaitForChild("Humanoid"), ch:WaitForChild("HumanoidRootPart")
local ROUTES = {
	{ "Crossroads → Westbridge Bridge", { { 0, -357 } } },
	{ "Crossroads → Commons (Town Hall)", { { 0, -482 }, { -100, -482 } } },
	{ "Crossroads → Commerce Park (service road)", { { 0, -440 }, { -400, -440 }, { -400, -660 } } },
	{ "Crossroads → Motor Row", { { 0, -440 }, { 400, -440 } } },
	{ "Crossroads → Bridge Square", { { 0, -966 }, { 96, -966 } } }, -- stops at the fountain's edge
	{ "Crossroads → Enterprise Center", { { 0, -1222 } } },
	{ "Crossroads → Business District", { { 0, -1040 }, { 400, -1040 } } },
	{ "Crossroads → Residential park", { { 0, -1040 }, { -310, -1045 }, { -370, -1160 } } },
	{ "Maple Market → Commerce Park", { { 0, -24 }, { 0, -440 }, { -400, -440 }, { -400, -660 } }, { 49, -24 } },
	{ "Westbridge corner to corner", { { -580, -1330 }, { 580, -1330 } }, { -580, -440 } },
}
_G.WBT = _G.WBT or { rows = {} }
_G.WBT.done = false
_G.WBT.thread = task.spawn(function()
	for _, r in ROUTES do
		local s = r[3] or { 0, 0 }
		hrp.CFrame = CFrame.new(s[1], 4, s[2])
		hrp.AssemblyLinearVelocity = Vector3.zero
		task.wait(2)
		local g0, t0, dist, last, stuck = workspace.DistributedGameTime, os.clock(), 0, hrp.Position, 0
		for _, w in r[2] do
			local target = Vector3.new(w[1], 0, w[2])
			while true do
				hum:MoveTo(target)
				task.wait(0.25)
				local pos = hrp.Position
				local step = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(last.X, 0, last.Z)).Magnitude
				dist += step
				stuck = if step < 0.5 then stuck + 1 else 0
				last = pos
				if (Vector3.new(pos.X, 0, pos.Z) - target).Magnitude < 3 or stuck > 12 then break end
			end
			if stuck > 12 then break end
		end
		local g = workspace.DistributedGameTime - g0
		table.insert(_G.WBT.rows, string.format("%s | %s | %.0f studs | %.1f s game | %.1f s real | %.1f st/s%s", MODE, r[1], dist, g, os.clock() - t0, dist / g, stuck > 12 and (" | STUCK at " .. tostring(hrp.Position)) or ""))
	end
	_G.WBT.done = true
end)
return "timing " .. MODE .. " at WalkSpeed " .. hum.WalkSpeed
