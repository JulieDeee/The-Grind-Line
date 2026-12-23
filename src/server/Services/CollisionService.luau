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
-- (Closed work areas, Julie 2026-12-21: WorkBarrierService) The barrier meets driven vehicles and
-- riders, and nothing else: people on foot walk through it. A ridden bike touches nothing itself, so
-- it's the rider's character that stops: "Riders" while riding, and "Players" in every other way.
-- "VehiclesLeaving" is a vehicle let out of an area that closed round it: "Vehicles", less the barrier.
CollisionService.BARRIER = "WorkBarrier"
CollisionService.RIDERS = "Riders"
CollisionService.VEHICLES_LEAVING = "VehiclesLeaving"

local riding: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function join(character: Model, part: Instance)
	if part:IsA("BasePart") then
		part.CollisionGroup = if riding[character] then CollisionService.RIDERS else CollisionService.GROUP
	end
end

-- On a bike (the barrier stops them), or on foot.
function CollisionService.setRiding(character: Model, on: boolean)
	if (riding[character] == true) == on then
		return
	end
	riding[character] = if on then true else nil
	for _, part in character:GetDescendants() do
		join(character, part)
	end
end

local function watch(character: Model)
	for _, part in character:GetDescendants() do
		join(character, part)
	end
	character.DescendantAdded:Connect(function(part)
		join(character, part)
	end)
end

function CollisionService.Init()
	PhysicsService:RegisterCollisionGroup(CollisionService.GROUP)
	PhysicsService:CollisionGroupSetCollidable(CollisionService.GROUP, CollisionService.GROUP, false)
	PhysicsService:RegisterCollisionGroup(CollisionService.VEHICLES)
	PhysicsService:CollisionGroupSetCollidable(CollisionService.VEHICLES, CollisionService.GROUP, false)
	-- riders, and vehicles on their way out: as the two above
	PhysicsService:RegisterCollisionGroup(CollisionService.RIDERS)
	PhysicsService:RegisterCollisionGroup(CollisionService.VEHICLES_LEAVING)
	for _, people in { CollisionService.GROUP, CollisionService.RIDERS } do
		PhysicsService:CollisionGroupSetCollidable(CollisionService.RIDERS, people, false)
		PhysicsService:CollisionGroupSetCollidable(CollisionService.VEHICLES, people, false)
		PhysicsService:CollisionGroupSetCollidable(CollisionService.VEHICLES_LEAVING, people, false)
	end
	-- the barrier: riders and driven vehicles, nothing else
	PhysicsService:RegisterCollisionGroup(CollisionService.BARRIER)
	for _, group in PhysicsService:GetRegisteredCollisionGroups() do
		local meets = group.name == CollisionService.RIDERS or group.name == CollisionService.VEHICLES
		PhysicsService:CollisionGroupSetCollidable(CollisionService.BARRIER, group.name, meets)
	end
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
