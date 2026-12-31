--!strict
-- The apartments' balcony door, opened on one player's own screen (Executive Development, 2026-12-27:
-- "an owner will expect to" get onto the balcony). The builder makes it as one fixed glazed frame
-- (Residential.luau's glazedDoor), so opening it hides that and stands these in its place: the frame
-- round the opening, and two glazed leaves swung out over the balcony. The map never changes, and
-- everybody else still sees the door shut.
--
-- And the guard: the balcony's glass is 3.4 high, which holds anybody who walks into it, but a jump
-- is about twice that (and on a phone Roblox jumps by itself at a low wall). So on the same screen
-- three clear walls stand on the rail, up to the balcony overhead: nobody gets down from there into
-- the garden or onto another balcony.
--
-- Numbers only (no Roblox calls), so tests/run checks them. Everything is in the door's face frame, as
-- the builder's: x along the wall, 0 in the opening's middle; y up from the room's floor; z out of the
-- wall, 0 at the brick's outer face. HomeTestEntry uses it for condo A2; the owners' doors will too.
local BalconyDoor = {}

export type Vec = { number } -- { x, y, z }
export type Box = {
	name: string,
	a: Vec, -- its low corner, shut
	b: Vec, -- its high corner, shut
	glass: boolean?,
	brass: boolean?, -- a handle
	solid: boolean?, -- it stops a player
	hinge: number?, -- a leaf's: the x it swings round, at z HINGE_Z
	turn: number?, -- degrees round y, open
}

-- The builder's own numbers (glazedDoor and balcony)
BalconyDoor.BAR = 0.22 -- the frame round the opening
BalconyDoor.BACK, BalconyDoor.FACE = -0.45, -0.2 -- the frame's two faces (z)
BalconyDoor.RAIL = 0.32 -- the guard's rail and channel, in from the balcony's edge
-- The threshold: z -1.0 to 0.3 and y -0.1 to 0.02 in the face frame, so its middle is here
BalconyDoor.THRESHOLD = { 0, -0.04, -0.35 }

BalconyDoor.HINGE_Z = -0.2 -- the frame's outer face, so the leaves clear the brick as they swing out
BalconyDoor.ANGLE = 95 -- degrees, as every other door
BalconyDoor.STILE = 0.18 -- a leaf's own frame
BalconyDoor.KICK = 0.7 -- and its bottom rail (the shut door's)
BalconyDoor.LIFT = 0.04 -- clear of the threshold

BalconyDoor.TALL = 10.7 -- the clear walls, over the room's floor: just under the balcony above
BalconyDoor.THICK = 1 -- how thick they are, so nobody slips through at speed

-- The open door: `w` and `h` are the opening's.
function BalconyDoor.open(w: number, h: number): { Box }
	local bar, z0, z1 = BalconyDoor.BAR, BalconyDoor.BACK, BalconyDoor.FACE
	local out: { Box } = {
		{ name = "JambLeft", a = { -w / 2, 0, z0 }, b = { -w / 2 + bar, h, z1 }, solid = true },
		{ name = "JambRight", a = { w / 2 - bar, 0, z0 }, b = { w / 2, h, z1 }, solid = true },
		{ name = "Head", a = { -w / 2 + bar, h - bar, z0 }, b = { w / 2 - bar, h, z1 }, solid = true },
	}
	local s, y0, y1 = BalconyDoor.STILE, BalconyDoor.LIFT, h - bar
	for _, side in { -1, 1 } do
		local hinge = side * (w / 2 - bar)
		-- u: how far from the hinge towards the middle of the opening
		local function add(
			name: string,
			u0: number,
			u1: number,
			ya: number,
			yb: number,
			za: number,
			zb: number,
			look: string?
		)
			local xa, xb = hinge - side * u0, hinge - side * u1
			table.insert(out, {
				name = name,
				a = { math.min(xa, xb), ya, za },
				b = { math.max(xa, xb), yb, zb },
				glass = look == "glass",
				brass = look == "brass",
				hinge = hinge,
				turn = side * BalconyDoor.ANGLE,
			})
		end
		local wide = w / 2 - bar
		add("HingeStile", 0, s, y0, y1, z0, z1)
		add("MeetingStile", wide - s, wide, y0, y1, z0, z1)
		add("BottomRail", s, wide - s, y0, BalconyDoor.KICK, z0, z1)
		add("TopRail", s, wide - s, y1 - s, y1, z0, z1)
		add("Pane", s, wide - s, BalconyDoor.KICK, y1 - s, -0.36, -0.32, "glass")
		add("Handle", wide - 0.15, wide - 0.03, 3.3, 4.4, z1, z1 + 0.12, "brass")
	end
	return out
end

-- Where a point of a leaf goes once it's open (x and z; y stays).
function BalconyDoor.swung(hinge: number, turn: number, x: number, z: number): (number, number)
	local r = math.rad(turn)
	local dx, dz = x - hinge, z - BalconyDoor.HINGE_Z
	return hinge + dx * math.cos(r) + dz * math.sin(r),
		BalconyDoor.HINGE_Z - dx * math.sin(r) + dz * math.cos(r)
end

-- The clear walls on the rail of a balcony from `x0` to `x1`, `deep` out from the wall, its slab's top
-- at `top`. Their inner faces are the rail's own, so there's no ledge to stand on.
function BalconyDoor.guard(x0: number, x1: number, deep: number, top: number): { Box }
	local rail, thick, y1 = BalconyDoor.RAIL, BalconyDoor.THICK, BalconyDoor.TALL
	return {
		{
			name = "GuardFront",
			a = { x0 + rail - thick, top, deep - rail },
			b = { x1 - rail + thick, y1, deep - rail + thick },
			solid = true,
		},
		{
			name = "GuardLeft",
			a = { x0 + rail - thick, top, 0 },
			b = { x0 + rail, y1, deep - rail },
			solid = true,
		},
		{
			name = "GuardRight",
			a = { x1 - rail, top, 0 },
			b = { x1 - rail + thick, y1, deep - rail },
			solid = true,
		},
	}
end

return BalconyDoor
