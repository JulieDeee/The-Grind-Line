--!strict
-- Footsteps that match the ground: soft on grass, firmer on pavement and paths, hollow on wooden
-- floors, sharper on the grocery's hard floor. Roblox plays a walking loop (the "Running" sound in
-- each character); this swaps its recording, speed and volume whenever the ground under that
-- character changes, for every player's character on this screen. A pitch shift puts each
-- recording back at its natural pitch after it's sped up to the walking pace.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ambience = require(ReplicatedStorage.Shared.Config.Ambience)

local Footsteps = {}

local steps = Ambience.Footsteps :: { [string]: Ambience.Step }

local function watch(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not (humanoid and humanoid:IsA("Humanoid") and root) then
		return
	end
	local running = root:WaitForChild("Running", 10)
	if not (running and running:IsA("Sound")) then
		return
	end
	local sound: Sound = running
	local original = { id = sound.SoundId, speed = sound.PlaybackSpeed, volume = sound.Volume }
	local shift = Instance.new("PitchShiftSoundEffect")
	shift.Name = "NaturalPitch"
	shift.Enabled = false
	shift.Parent = sound
	local current = ""
	local function apply()
		local material = humanoid.FloorMaterial
		if material == Enum.Material.Air then
			return -- mid-jump: keep the last ground
		end
		local kind = Ambience.FLOORS[material.Name] or ""
		if kind == current then
			return
		end
		current = kind
		local wasPlaying = sound.Playing
		local step = steps[kind]
		if step then
			sound.SoundId = step.id
			sound.PlaybackSpeed = step.speed
			sound.Volume = step.volume
			shift.Octave = 1 / step.speed
			shift.Enabled = true
		else
			sound.SoundId = original.id
			sound.PlaybackSpeed = original.speed
			sound.Volume = original.volume
			shift.Enabled = false
		end
		if wasPlaying and not sound.Playing then
			sound.Playing = true
		end
	end
	apply()
	humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(apply)
end

local function follow(player: Player)
	if player.Character then
		task.spawn(watch, player.Character)
	end
	player.CharacterAdded:Connect(watch)
end

function Footsteps.Start()
	for _, player in Players:GetPlayers() do
		follow(player)
	end
	Players.PlayerAdded:Connect(follow)
end

return Footsteps
