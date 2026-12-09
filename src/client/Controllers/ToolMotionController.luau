-- Moves every working player's arms and tools on this screen (Config/ToolMotion): the right hand's
-- target for a tool held in the hand (digging, scrubbing, wiping, aiming the hose), and the rake's
-- strokes. The server set up the IKControls that make the arms follow (EquipmentService); this
-- only moves their targets, so it costs nothing on the server and looks smooth on every screen.
-- Works the same on phones and computers (no input involved).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ToolMotion = require(ReplicatedStorage.Shared.Config.ToolMotion)

local ToolMotionController = {}

local HAND_TARGET = "JobHandTarget"
-- How fast a player must move for the work motion to ease off (they're walking, not working).
local WALKING = 6

-- Per character: the rake's resting joint, and how strongly the motion plays (eases in and out).
type State = { restC0: CFrame?, weld: Weld?, strength: number }
local states: { [Model]: State } = {}

local function step(dt: number)
	local now = os.clock()
	local seen = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local equipment = character and character:FindFirstChild("JobEquipment")
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not (character and equipment and root) then
			continue
		end
		local motion = ToolMotion.TOOLS[equipment:GetAttribute("Tool") or ""]
		if not motion then
			continue
		end
		seen[character] = true
		local state = states[character]
		if not state then
			state = { strength = 0 }
			states[character] = state
		end
		-- Work while standing or shuffling; while walking the tool is just carried (the mower
		-- and rake keep moving, they're pushed along).
		local speed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
		local want = if motion.hand and speed > WALKING then 0.25 else 1
		state.strength += (want - state.strength) * math.min(1, dt * 6)
		-- Each player's rhythm is a little different.
		local t = now + (player.UserId % 97) * 0.13
		if motion.hand then
			local target = root:FindFirstChild(HAND_TARGET)
			if target and target:IsA("Attachment") then
				target.CFrame = ToolMotion.handAt(motion, t, state.strength)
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
				state.weld.C0 = state.restC0 * CFrame.new(offset)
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
