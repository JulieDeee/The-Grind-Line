--!strict
-- Every player's walking speed (Milestone 5A.3). The only thing that sets a player's
-- Humanoid.WalkSpeed, so nothing else can leave a wrong speed behind. The order (Util/Movement):
-- an active job's restriction, then an active vehicle, then Fitness (Config/Fitness, from the saved
-- Fitness XP), then the default 16.
--
-- Jobs and vehicles say when their restriction starts and ends (EquipmentService for the dog walk's
-- pace). The speed is put on again on every spawn and whenever Fitness XP changes, so a new Fitness
-- level is felt at once, and a job, respawn or vehicle ending always lands back on the right speed.
--
-- The player's "WalkSpeed" and "WalkSpeedFrom" attributes say what it is and why (the Studio panel
-- and later the Community app show them).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Movement = require(ReplicatedStorage.Shared.Util.Movement)
local PlayerAttributes = require(ReplicatedStorage.Shared.Util.PlayerAttributes)
local VehicleRules = require(ReplicatedStorage.Shared.Util.VehicleRules)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local PlayerDataService = require(script.Parent.PlayerDataService)

local MovementService = {}

local layers: { [Player]: Movement.Layers } = {}

-- The speed this player should have now, and why.
function MovementService.speedOf(player: Player): (number, Movement.Source)
	local data = PlayerDataService.get(player)
	local fitnessXp = if data and data.Fitness then data.Fitness.XP else 0
	return Movement.decide(layers[player], Fitness.speedFor(fitnessXp))
end

-- Puts the right speed on the player's character (if it has one).
function MovementService.refresh(player: Player)
	local speed, from = MovementService.speedOf(player)
	-- (2026-12-19) through PlayerAttributes.set, so a full Player can't stop the speed being applied
	PlayerAttributes.set(player, "WalkSpeed", speed)
	PlayerAttributes.set(player, "WalkSpeedFrom", from)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end
end

local function setLayer(player: Player, key: "job" | "vehicle", speed: number?)
	if speed ~= nil and (type(speed) ~= "number" or speed ~= speed or speed < 0) then
		return
	end
	if player.Parent ~= Players then
		return -- (11.6) left: never make their entry again after the leave cleanup
	end
	local l = layers[player] or {}
	l[key] = speed
	layers[player] = l
	MovementService.refresh(player)
end

-- An active job's movement restriction (studs a second), or nil when it ends. Only for jobs that
-- set a pace of their own; any other job walks at the player's Fitness speed.
function MovementService.setJobSpeed(player: Player, speed: number?)
	setLayer(player, "job", speed)
end

-- An active vehicle's speed and its anti-cheat limit (Config/Vehicles), or nil when the player gets
-- off. Only VehicleService calls this, when the server itself mounts or dismounts the player.
local vehicleLimits: { [Player]: number } = {}
function MovementService.setVehicleSpeed(player: Player, speed: number?, limit: number?)
	vehicleLimits[player] = if speed ~= nil and player.Parent == Players then limit or speed else nil
	setLayer(player, "vehicle", speed)
end

-- The top speed any anti-cheat check should allow this player now, by the movement mode the server
-- authorized: walking (Fitness or not), or the vehicle they're on. Never raised for everyone. (The
-- Running Club and deliveries are on foot, and keep walking's limit in their own checks.)
function MovementService.limitFor(player: Player): number
	return VehicleRules.limitFor(vehicleLimits[player], Vehicles.WALK_LIMIT)
end

-- The movement mode the server has put the player in ("Job", "Vehicle", "Fitness" or "Default").
function MovementService.modeOf(player: Player): Movement.Source
	local _, from = MovementService.speedOf(player)
	return from
end

function MovementService.Start()
	local function watch(player: Player)
		local function onCharacter(character: Model)
			local humanoid = character:FindFirstChildOfClass("Humanoid")
				or character:WaitForChild("Humanoid", 10) :: Humanoid?
			if humanoid and player.Character == character then
				MovementService.refresh(player)
			end
		end
		player.CharacterAdded:Connect(onCharacter)
		-- (the avatar's look arrives after the spawn; make sure nothing in it changed the speed)
		player.CharacterAppearanceLoaded:Connect(function()
			MovementService.refresh(player)
		end)
		-- A new Fitness level is felt at once (the save's Fitness XP is published as this attribute).
		player:GetAttributeChangedSignal("FitnessXP"):Connect(function()
			MovementService.refresh(player)
		end)
		if player.Character then
			task.spawn(onCharacter, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		layers[player] = nil
		vehicleLimits[player] = nil
	end)
end

return MovementService
