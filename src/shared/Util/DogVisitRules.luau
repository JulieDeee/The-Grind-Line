--!strict
-- (Level 16) Dog Visits: what's done at a home, in which order, and when (Config/DogVisits). The server asks this before
-- it takes a mark, and the player's screen before it shows a button, so the two never disagree.
--
-- The job's marks are numbered home by home: letting the dog out, the food, the water, then each throw of the ball.
-- `done` is when each was done (any clock, as long as `now` is the same one).
--
-- Pure, so it can be unit-tested with Lune.

local DogVisits = require("../Config/DogVisits")

export type Kind = "Out" | "Food" | "Water" | "Ball"
export type Done = { [number]: number }

local DogVisitRules = {}

local EACH = 3 + DogVisits.THROWS
DogVisitRules.EACH = EACH -- marks at a home
DogVisitRules.MARKS = EACH * #DogVisits.HOMES

-- The home a mark is at, what it is, and, for the ball, which throw.
function DogVisitRules.of(mark: number): (number, Kind, number)
	local home = (mark - 1) // EACH + 1
	local k = (mark - 1) % EACH + 1
	if k == 1 then
		return home, "Out", 1
	elseif k == 2 then
		return home, "Food", 1
	elseif k == 3 then
		return home, "Water", 1
	end
	return home, "Ball", k - 3
end

-- The mark of the first thing at a home, or of the one `k` places on.
function DogVisitRules.mark(home: number, k: number): number
	return (home - 1) * EACH + k
end

-- Where a mark is: the dog, or the bowl { x, y, z }. (The ball is thrown from beside the dog.)
function DogVisitRules.place(mark: number): { number }
	local home, kind = DogVisitRules.of(mark)
	local at = DogVisits.HOMES[home]
	return if kind == "Food" then at.food elseif kind == "Water" then at.water else at.dog
end

-- The seconds until this may be done; 0: now. nil: not before something else is (or it's done already).
function DogVisitRules.waits(done: Done, mark: number, now: number): number?
	if done[mark] or mark < 1 or mark > DogVisitRules.MARKS then
		return nil
	end
	local home, kind, throw = DogVisitRules.of(mark)
	local first = DogVisitRules.mark(home, 1)
	if kind == "Out" then
		return 0
	elseif not done[first] then
		return nil -- the dog is let out first
	elseif kind ~= "Ball" then
		return 0
	elseif not (done[first + 1] and done[first + 2]) then
		return nil -- both bowls before the ball
	elseif throw == 1 then
		return math.max(0, done[first] + DogVisits.BACK - now)
	end
	local before = done[mark - 1]
	return if before then math.max(0, before + DogVisits.FETCH - now) else nil
end

-- The way a dog goes out from its place, and back the same way: off the porch, then to the grass, or after the ball.
function DogVisitRules.way(home: number, kind: Kind): { { number } }
	local at = DogVisits.HOMES[home]
	local way = { { at.dog[1], at.dog[3] } }
	if at.by then
		table.insert(way, at.by)
	end
	table.insert(way, if kind == "Ball" then at.ball else at.grass)
	return way
end

function DogVisitRules.length(way: { { number } }): number
	local sum = 0
	for i = 2, #way do
		sum += math.sqrt((way[i][1] - way[i - 1][1]) ^ 2 + (way[i][2] - way[i - 1][2]) ^ 2)
	end
	return sum
end

-- So far along a way: x, z, and the way it goes there (dx, dz, one stud long).
function DogVisitRules.along(way: { { number } }, distance: number): (number, number, number, number)
	local left = math.max(0, distance)
	for i = 2, #way do
		local a, b = way[i - 1], way[i]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local long = math.sqrt(dx * dx + dz * dz)
		if long > 0 and (left <= long or i == #way) then
			local t = math.min(1, left / long)
			return a[1] + dx * t, a[2] + dz * t, dx / long, dz / long
		end
		left -= long
	end
	return way[1][1], way[1][2], 0, 0
end

export type Trip =
	{ out: boolean, back: boolean, x: number, z: number, dx: number, dz: number, speed: number }

-- Where a dog is `t` seconds into its trip: out, a moment there, and back. nil once it's home.
function DogVisitRules.trip(home: number, kind: Kind, t: number): Trip?
	local way = DogVisitRules.way(home, kind)
	local long = DogVisitRules.length(way)
	local speed = if kind == "Ball" then DogVisits.RUN else DogVisits.TROT
	local stay = if kind == "Ball" then 0.2 else DogVisits.SNIFF
	local takes = long / speed
	if t >= takes * 2 + stay then
		return nil
	end
	local out, back = t < takes, t >= takes + stay
	local x, z, dx, dz = DogVisitRules.along(
		way,
		if out then t * speed elseif back then long - (t - takes - stay) * speed else long
	)
	return {
		out = out,
		back = back,
		x = x,
		z = z,
		dx = if back then -dx else dx,
		dz = if back then -dz else dz,
		speed = if out or back then speed else 0,
	}
end

-- How long that trip takes.
function DogVisitRules.takes(home: number, kind: Kind): number
	local speed = if kind == "Ball" then DogVisits.RUN else DogVisits.TROT
	return DogVisitRules.length(DogVisitRules.way(home, kind)) / speed * 2
		+ (if kind == "Ball" then 0.2 else DogVisits.SNIFF)
end

-- Everything at this home is done.
function DogVisitRules.finished(done: { [number]: any }, home: number): boolean
	for k = 1, EACH do
		if not done[DogVisitRules.mark(home, k)] then
			return false
		end
	end
	return true
end

-- How many of the dogs have had their visit.
function DogVisitRules.count(done: { [number]: any }): number
	local n = 0
	for home in DogVisits.HOMES do
		n += if DogVisitRules.finished(done, home) then 1 else 0
	end
	return n
end

-- The home the guide leads to from here: the nearest that isn't finished, and the one it was on (`on`) while that isn't
-- farther than another by DogVisits.NEARER. nil: they're all done. Then how far off it is.
function DogVisitRules.lead(done: { [number]: any }, x: number, z: number, on: number?): (number?, number)
	local best, near = nil :: number?, math.huge
	for home, at in DogVisits.HOMES do
		if not DogVisitRules.finished(done, home) then
			local away = math.sqrt((at.stand[1] - x) ^ 2 + (at.stand[3] - z) ^ 2)
			if away - (if home == on then DogVisits.NEARER else 0) < near then
				best, near = home, away - (if home == on then DogVisits.NEARER else 0)
			end
		end
	end
	if best and best == on then
		near += DogVisits.NEARER
	end
	return best, near
end

return DogVisitRules
