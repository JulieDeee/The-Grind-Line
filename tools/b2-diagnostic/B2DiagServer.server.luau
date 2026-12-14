-- B2 diagnostic (TEST COPIES ONLY, never production): the server half.
-- Ten times a second it sends each player what the SERVER thinks their character is doing:
-- position, speed, requested move direction, and how fast the server is running. The phone half
-- (B2DiagClient) compares that with what the phone shows. Goes in ServerScriptService of a test
-- copy; Rojo never syncs tools/, so it can't reach the live game.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local event = Instance.new("UnreliableRemoteEvent")
event.Name = "B2DiagState"
event.Parent = ReplicatedStorage

local SEND = 0.1
local elapsed = 0
local frames, frameTime, worstFrame = 0, 0, 0

RunService.Heartbeat:Connect(function(dt)
	frames += 1
	frameTime += dt
	worstFrame = math.max(worstFrame, dt)
	elapsed += dt
	if elapsed < SEND then
		return
	end
	elapsed = 0
	local serverFps = frames / math.max(frameTime, 1e-3)
	local worst = worstFrame
	frames, frameTime, worstFrame = 0, 0, 0
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid then
			event:FireClient(
				player,
				workspace:GetServerTimeNow(),
				root.Position,
				root.AssemblyLinearVelocity,
				humanoid.MoveDirection,
				humanoid:GetState().Name,
				serverFps,
				worst
			)
		end
	end
end)
