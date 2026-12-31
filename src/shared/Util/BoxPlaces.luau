--!strict
-- (Julie's playtest, 2026-12-27: "there wasnt anything to stock") Which place the next box goes to in
-- a delivery that puts its boxes away: the nearest one still open, and that same one until its box is
-- there. The server's guide picks it the same way (JobService farDirt), so the outlined box
-- (WorkController) and the guide's pin show one place.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Groceries = require(ReplicatedStorage.Shared.Config.Groceries)

local BoxPlaces = {}

local SAME = 0.05 -- studs: a job's spot is its mark's own point

-- The mark (Config/Groceries.STORES) a job's spot was made from.
function BoxPlaces.markAt(spot: Vector3): Groceries.StoreMark?
	for _, marks in Groceries.STORES do
		for _, mark in marks do
			if
				math.abs(mark.x - spot.X) < SAME
				and math.abs(mark.y - spot.Y) < SAME
				and math.abs(mark.z - spot.Z) < SAME
			then
				return mark
			end
		end
	end
	return nil
end

-- The next place among spots first..last for a player at `from`; `held` is the last answer.
function BoxPlaces.next(
	spots: { Vector3 },
	first: number,
	last: number,
	cleared: { [number]: boolean },
	from: Vector3,
	held: number?
): number?
	if held and held >= first and held <= last and not cleared[held] then
		return held
	end
	local nearest, near = nil, math.huge
	for i = first, last do
		local mark = if cleared[i] or not spots[i] then nil else BoxPlaces.markAt(spots[i])
		if mark then
			local distance = (Vector3.new(mark.stand.x, mark.stand.y, mark.stand.z) - from).Magnitude
			if distance < near then
				nearest, near = i, distance
			end
		end
	end
	return nearest
end

return BoxPlaces
