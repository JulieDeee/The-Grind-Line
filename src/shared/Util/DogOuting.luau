--!strict
-- (docs/gameplay/DOG_WALKING_PLAN.md, sections 2 and 3; Julie, 2026-12-27) The favorite places of a dog walk
-- from Level 10 on: the player goes to them in any order and stands still at each while the dogs sniff
-- about, and once or twice on the way a dog pulls, until the player stands still for it to settle.
-- Nothing here can fail a walk, and there's no clock.
--
-- Pure Luau, so it's tested with Lune. JobService asks it a few times a second (`step`) and does what it
-- says: a place visited, a dog that pulls or settles.

local DogOuting = {}

DogOuting.STAND = 3 -- seconds of standing still at a place before it counts
DogOuting.SETTLE = 2 -- seconds of standing still before a dog that pulls settles
DogOuting.STILL = 1.5 -- studs a second: slower than this is standing still
-- A dog pulls after this many seconds of walking on from a place: 2, and up to 3 more.
DogOuting.PULL_AFTER = 2
DogOuting.PULL_WITHIN = 3

export type Outing = {
	dogs: number,
	visited: number,
	at: number?, -- the place the player is at
	stood: number, -- seconds stood still there
	pulls: { [number]: boolean }, -- after how many places a dog pulls on the way on
	pullIn: number?, -- seconds of walking until it does
	pulling: number?, -- the dog that pulls (its slot)
	calm: number, -- seconds stood still for it
	random: (n: number) -> number, -- 1 to n
}

export type Event =
	{ kind: "Arrived", place: number }
	| { kind: "Visited", place: number }
	| { kind: "Pull", dog: number }
	| { kind: "Settled", dog: number }

-- `dogs` on the leash and `places` to visit. A dog always pulls on the way from the first place; half the
-- time another does on the way from a later one.
function DogOuting.new(dogs: number, places: number, random: (n: number) -> number): Outing
	local pulls = {}
	if places >= 2 then
		pulls[1] = true
	end
	if places >= 3 and random(2) == 1 then
		pulls[1 + random(places - 2)] = true
	end
	return {
		dogs = dogs,
		visited = 0,
		at = nil,
		stood = 0,
		pulls = pulls,
		pullIn = nil,
		pulling = nil,
		calm = 0,
		random = random,
	}
end

-- `dt` seconds later: is the player standing still, and at which place not visited yet (nil: at none)?
-- What happened, if anything did.
function DogOuting.step(o: Outing, dt: number, still: boolean, at: number?): Event?
	if o.pulling then
		o.calm = if still then o.calm + dt else 0
		if o.calm < DogOuting.SETTLE then
			return nil
		end
		local dog = o.pulling :: number
		o.pulling, o.calm = nil, 0
		return { kind = "Settled", dog = dog }
	end
	if o.pullIn and not at then
		local left = (o.pullIn :: number) - (if still then 0 else dt)
		o.pullIn = left
		if left <= 0 then
			o.pullIn = nil
			local dog = o.random(o.dogs)
			o.pulling, o.calm = dog, 0
			return { kind = "Pull", dog = dog }
		end
	end
	if at ~= o.at then
		o.at, o.stood = at, 0
		return if at then { kind = "Arrived", place = at } else nil
	end
	if at and still then
		o.stood += dt
		if o.stood >= DogOuting.STAND then
			o.at, o.stood = nil, 0
			o.visited += 1
			if o.pulls[o.visited] then
				o.pullIn = DogOuting.PULL_AFTER + o.random(DogOuting.PULL_WITHIN + 1) - 1
			end
			return { kind = "Visited", place = at }
		end
	end
	return nil
end

return DogOuting
