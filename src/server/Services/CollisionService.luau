--!strict
-- Players pass through each other (2026-12-12, your call): no blocking in doorways, no crowding at
-- a shop counter or the start of a run, and no pushing someone off their work. Everything else
-- still collides with players as before: walls, doors, furniture, fences, the ground, parked cars
-- and the job props.
--
-- Every part of every character goes in the "Players" collision group, which doesn't collide with
-- itself. That includes what a player carries (job tools, a bag, later a bicycle), since those are
-- in the character too. Parts added later (an accessory loading, a tool given) join the group as
-- they arrive.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

local CollisionService = {}

CollisionService.GROUP = "Players"
-- (Vehicle Gameplay M1, 2026-12-18, your decision) Driven vehicles' collision boxes: they meet the
-- world and each other, and pass through people and riders, so a vehicle never pushes, traps or
-- flings anyone.
CollisionService.VEHICLES = "Vehicles"

local function join(part: Instance)
	if part:IsA("BasePart") then
		part.CollisionGroup = CollisionService.GROUP
	end
end

local function watch(character: Model)
	for _, part in character:GetDescendants() do
		join(part)
	end
	character.DescendantAdded:Connect(join)
end

function CollisionService.Init()
	PhysicsService:RegisterCollisionGroup(CollisionService.GROUP)
	PhysicsService:CollisionGroupSetCollidable(CollisionService.GROUP, CollisionService.GROUP, false)
	PhysicsService:RegisterCollisionGroup(CollisionService.VEHICLES)
	PhysicsService:CollisionGroupSetCollidable(CollisionService.VEHICLES, CollisionService.GROUP, false)
end

function CollisionService.Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(watch)
		if player.Character then
			watch(player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
end

return CollisionService
