--!strict
-- (Level 14) The working forklift's figures (docs/world/FORKLIFT_DRIVING_PROPOSAL.md). Who may drive
-- one is Gameplay's (the credential, or the course under way); how it moves is Util/ForkliftDrive.
-- The speeds are starting figures: Julie sets them on a phone before it opens.
--
-- No requires and no Roblox APIs (Lune tests).

local Forklifts = {}

Forklifts.HANDLING = {
	wheelbase = 4.35, -- as built (VEHICLE_LIBRARY.md 1.3)
	tightest = 0.9, -- as every aisle and yard was checked
	topSpeed = 8, -- about 5 mph, as the Academy's sign says
	slowSpeed = 3,
	accel = 8, -- a second to full speed
	brake = 16, -- 2 studs to stop from full speed
	turnRate = 1.2, -- a quarter turn in about 1.3 s, however sharp
	steerTime = 0.5,
	touchSteerTime = 0.6,
	steerCurve = 1.2,
	liftSpeed = 2.4, -- the first shelf in about 3 s
}

-- Every pallet, the usual way round (CPKit.PALLET_STANDARD): the 3.4 side faces the forks. The height
-- is the pallet's and its load's, the most a rack level is spaced for.
Forklifts.LOAD = { width = 3.4, depth = 4.0, height = 4.4 }

-- How many may be out at once in one building.
Forklifts.AT_ONCE = 4

-- The forks' stops where a building's first shelf is `shelf` over its floor. The upper shelves wait
-- for Level 15.
function Forklifts.stops(shelf: number)
	return {
		{ name = "Floor", y = 0, floor = true },
		{ name = "Carry", y = 0.6 },
		{ name = "Shelf1", y = shelf },
	}
end

return Forklifts
