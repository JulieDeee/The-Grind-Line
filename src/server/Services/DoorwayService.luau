-- Opens the shop and Community Center front doors for the residents and pedestrians walking
-- through them (Milestone 4D, Config/Pedestrians DOORWAYS). Their bodies are drawn on each screen
-- and never touch anything, so without this they'd walk through a closed glass door.
--
-- A few times a second it looks where everyone is now and a moment ahead (from their plans, as
-- every screen does), and holds open any door someone is about to pass; it closes again shortly
-- after they're through (DoorService.hold). The door is the server's, so every player sees it
-- open and close at the same moment. Players still open and close doors as before.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Pedestrians = require(ReplicatedStorage.Shared.Config.Pedestrians)
local DoorService = require(script.Parent.DoorService)
local PedestrianService = require(script.Parent.PedestrianService)
local ResidentService = require(script.Parent.ResidentService)

local DoorwayService = {}

local CHECK_SECONDS = 0.2
local HOLD_SECONDS = 1.5 -- kept open this long after the last time someone was near

type Watched = { door: Instance, x: number, z: number }

local function find(path: { string }): Instance?
	local at: Instance? = Workspace
	for _, name in path do
		at = at and at:FindFirstChild(name)
	end
	return at
end

-- Whether anyone is within reach of (x, z) now or a moment ahead.
local function someoneNear(x: number, z: number, people: { (t: number) -> any }, t: number): boolean
	local reach = Pedestrians.DOOR_REACH
	for _, where in people do
		for _, when in { t, t + Pedestrians.DOOR_AHEAD } do
			local s = where(when)
			if s and (s.x - x) ^ 2 + (s.z - z) ^ 2 < reach * reach then
				return true
			end
		end
	end
	return false
end

function DoorwayService.Start()
	local doors: { Watched } = {}
	for _, d in Pedestrians.DOORWAYS do
		local door = find(d.door)
		if door then
			table.insert(doors, { door = door, x = d.x, z = d.z })
		else
			warn(`[DoorwayService] no door at {table.concat(d.door, ".")}`)
		end
	end
	if #doors == 0 then
		return
	end
	task.spawn(function()
		while true do
			task.wait(CHECK_SECONDS)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				local t = Workspace:GetServerTimeNow()
				local people: { (t: number) -> any } = {}
				for _, id in PedestrianService.ids() do
					table.insert(people, function(at: number)
						return PedestrianService.where(id, at)
					end)
				end
				for _, id in ResidentService.ids() do
					table.insert(people, function(at: number)
						return ResidentService.where(id, at)
					end)
				end
				for _, w in doors do
					if someoneNear(w.x, w.z, people, t) then
						DoorService.hold(w.door, HOLD_SECONDS)
					end
				end
			end)
			if not ok then
				warn(`[DoorwayService] tick: {problem}`)
			end
		end
	end)
end

return DoorwayService
