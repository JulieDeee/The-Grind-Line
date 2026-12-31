-- Moves every working player's arms and tools on this screen (Config/ToolMotion): the right hand's
-- target for a tool held in the hand (digging, scrubbing, wiping, aiming the hose), and the rake's
-- strokes. The server set up the IKControls that make the arms follow (EquipmentService); this
-- only moves their targets, so it costs nothing on the server and looks smooth on every screen.
-- Works the same on phones and computers (no input involved).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local ToolMotion = require(ReplicatedStorage.Shared.Config.ToolMotion)
local CleanerMotion = require(script.Parent.CleanerMotion)

local ToolMotionController = {}

local HAND_TARGET = "JobHandTarget"
-- How fast a player must move for the work motion to ease off (they're walking, not working).
local WALKING = 6
-- A long tool stays this far off a wall (studs), and slides back at most this far.
local WALL_GAP = 0.15
local MAX_PULL = 1.7
local MAX_HAND_PULL = 0.75 -- a tool in one hand: the elbow bends, the hand stays in front of the body

-- Per character: the rake's resting joint, and how strongly the motion plays (eases in and out).
type State = {
	restC0: CFrame?,
	weld: Weld?,
	strength: number,
	pull: number,
	cleaner: CleanerMotion.State?,
}
local states: { [Model]: State } = {}

-- The wall check's ray settings, shared (its list of characters is refreshed once a frame).
local wallParams = RaycastParams.new()
wallParams.FilterType = Enum.RaycastFilterType.Exclude
wallParams.RespectCanCollide = true
local wallListAt = -1

local function wallSettings(now: number): RaycastParams
	-- (2026-12-14) one set of ray settings, its list of characters made once a frame
	if wallListAt ~= now then
		wallListAt = now
		local ignore = {}
		for _, other in Players:GetPlayers() do
			if other.Character then
				table.insert(ignore, other.Character)
			end
		end
		wallParams.FilterDescendantsInstances = ignore
	end
	return wallParams
end

-- Everyone with a tool: the players, and their helpers (Config/Helper), whose bodies each screen walks itself.
local function workers(): { { character: Model, seed: number, still: boolean? } }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, { character = player.Character, seed = player.UserId })
		end
	end
	local helpers = Workspace:FindFirstChild("Helpers")
	for _, helper in if helpers then helpers:GetChildren() else {} do
		if helper:IsA("Model") then
			table.insert(
				list,
				{ character = helper, seed = 41, still = helper:GetAttribute("Doing") ~= "Walk" }
			)
		end
	end
	return list :: any
end

local function step(dt: number)
	local now = os.clock()
	local seen = {}
	for _, worker in workers() do
		local character = worker.character
		local equipment = character:FindFirstChild("JobEquipment")
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not (equipment and root) then
			continue
		end
		-- ("Motion": a tool of its own kind in that tool's place: the surface cleaner, the sprayer)
		local motion =
			ToolMotion.TOOLS[equipment:GetAttribute("Motion") or equipment:GetAttribute("Tool") or ""]
		if not motion then
			continue
		end
		seen[character] = true
		local state = states[character]
		if not state then
			state = { strength = 0, pull = 0 }
			states[character] = state
		end
		-- Work while standing or shuffling; while walking the tool is just carried (the mower
		-- and rake keep moving, they're pushed along).
		local speed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
		local want = if motion.hand and (speed > WALKING or worker.still == false) then 0.25 else 1
		state.strength += (want - state.strength) * math.min(1, dt * 6)
		-- Each player's rhythm is a little different.
		local t = now + (worker.seed % 97) * 0.13
		-- (2026-12-24) the Commercial washer's floor head: only the head and its wand move
		if equipment:GetAttribute("Motion") == "SurfaceCleaner" then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			state.cleaner = if humanoid
				then CleanerMotion.step(equipment, root, humanoid, wallSettings(now), state.cleaner, t, dt)
				else nil
			continue
		end
		state.cleaner = nil
		-- Slide a long tool back from a wall in front, so it rests on it instead of going in.
		local pullTo = 0
		if motion.wall then
			local params = wallSettings(now)
			local ahead = root.CFrame.LookVector
			for _, point in motion.wall do
				local from = root.Position + Vector3.new(0, point[1], 0)
				local hit = Workspace:Raycast(from, ahead * (point[2] + WALL_GAP + 0.5), params)
				if hit then
					pullTo = math.max(pullTo, point[2] + WALL_GAP - (hit.Position - from).Magnitude)
				end
			end
			pullTo = math.clamp(pullTo, 0, if motion.hand then MAX_HAND_PULL else MAX_PULL)
		end
		state.pull += (pullTo - state.pull) * math.min(1, dt * 12)
		if motion.hand then
			local target = root:FindFirstChild(HAND_TARGET)
			if target and target:IsA("Attachment") then
				target.CFrame = CFrame.new(0, 0, state.pull) * ToolMotion.handAt(motion, t, state.strength)
			end
		else
			local offset = ToolMotion.offsetVector(motion, t, state.strength)
			-- Two-handed: move the whole tool on its joint; the hands follow their grips.
			if not state.weld or state.weld.Parent == nil then
				local weld = equipment:FindFirstChild("Attach", true)
				state.weld = if weld and weld:IsA("Weld") then weld else nil
				state.restC0 = state.weld and state.weld.C0
			end
			if state.weld and state.restC0 then
				state.weld.C0 = state.restC0 * CFrame.new(offset + Vector3.new(0, 0, state.pull))
			end
		end
	end
	for character in states do
		if not seen[character] then
			states[character] = nil
		end
	end
end

function ToolMotionController.Start()
	RunService.RenderStepped:Connect(step)
end

return ToolMotionController
