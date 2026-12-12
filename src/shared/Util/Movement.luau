--!strict
-- Which walking speed a player gets (Milestone 5A.3), in the approved order:
--   1. a job's own movement restriction (the dog walk's pace, a future machine's operating speed);
--   2. a vehicle (the bicycle, later);
--   3. Fitness (Config/Fitness);
--   4. the default, 16.
-- The first that applies wins, so Fitness never changes a dog walk's pace or a vehicle's speed. A job
-- with no restriction of its own gets the player's Fitness speed.
-- The server's MovementService is the only thing that sets a player's speed; this is its decision.
-- Pure Luau (no Roblox APIs, no requires), so Lune can test it.

local Movement = {}

Movement.DEFAULT_SPEED = 16 -- the same as Config/Fitness.DEFAULT_SPEED

export type Source = "Job" | "Vehicle" | "Fitness" | "Default"

export type Layers = {
	job: number?, -- an active job's restriction
	vehicle: number?, -- an active vehicle's speed
}

-- `fitnessSpeed`: Config/Fitness's speed for the player's Fitness XP.
function Movement.decide(layers: Layers?, fitnessSpeed: number?): (number, Source)
	if layers and layers.job then
		return layers.job, "Job"
	elseif layers and layers.vehicle then
		return layers.vehicle, "Vehicle"
	elseif fitnessSpeed and fitnessSpeed > Movement.DEFAULT_SPEED then
		return fitnessSpeed, "Fitness"
	end
	return Movement.DEFAULT_SPEED, "Default"
end

return Movement
