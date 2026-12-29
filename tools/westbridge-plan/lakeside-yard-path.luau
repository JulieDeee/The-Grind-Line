--!strict
-- (Proposed 2026-12-28, for Julie's yes) Lakeside Event Rentals: the path along the warehouse's north wall to the
-- yard door, and the tent yard's south fence moved 2.4 north (EventRental.luau YARD_SHIFT, ER.yardPath()).
-- Checks the move against everything on that side, from the builder's own numbers. Planning only.
--   lune run tools/westbridge-plan/lakeside-yard-path

local process = require("@lune/process")

local SHIFT = 2.4
local WALL = -728 -- the warehouse's north wall's outer face (WH.z0)
local BASE = 0.12 -- its graphite base stands this far out
local OLD = -730 -- the fence line now (YARD.z1)
local NEW = OLD - SHIFT
local PANEL, POST = 0.08, 0.2 -- half the panel's and the posts' depth
local PALLET = { x = { -316.5, -311.5 }, w = 4.0, d = 3.2, old = -733.2, new = -735.0 } -- EventTentPallet, 4.0 x 2.0 x 3.2
local TENT = { x0 = -344, x1 = -326, z0 = -745, z1 = -735, rail = 0.15 } -- EK.frameTent and its rails
local CANVAS = { x0 = -318, x1 = -300, z0 = -745, z1 = -737.5 }
local STAKES = { { -318, -737.5 }, { -300, -737.5 } } -- the canvas's south stakes, 0.24 square
local GATE = { x0 = -329, x1 = -319 } -- the fence's gap at the yard door (YARDDOOR +- 1)
local PAD = { x0 = -329, x1 = -319, z0 = -736, z1 = -730, top = 0.32 } -- the gate's pad, which stays
local RAMP = { x0 = -328, x1 = -320, z0 = -731, z1 = -728 } -- the yard door's ramp, which stays
local MAPLE = { x = -285.5, z = -737, ring = 1.5 } -- the store maple's ring
local SIDE_X = { -346, -290 } -- the side fences
local LAWN = { x0 = -348, x1 = -284, z0 = -749 } -- the lawn round the yard (WorkSites' first area, both jobs)
local MOWN2 = 8 * 52 -- WorkSites' second area, beside the showroom (unchanged)

local fails = 0
local function check(ok: boolean, what: string)
	print((ok and "   ok   " or "   FAIL ") .. what)
	if not ok then fails += 1 end
end

print("Lakeside Event Rentals: the tent yard's south fence moved " .. SHIFT .. " north (proposed)")
print("1. The path along the warehouse's north wall")
-- (the line's south face is line + PANEL; clear room is from the base's face to it)
local function clear(line: number, half: number): number return (WALL - BASE) - (line + half) end
print(string.format("   now: paving 2.0 wide, %.2f clear at the panels, %.2f at the posts", clear(OLD, PANEL), clear(OLD, POST)))
print(string.format("   moved: paving %.1f wide, %.2f clear at the panels, %.2f at the posts", WALL - NEW, clear(NEW, PANEL), clear(NEW, POST)))
check(clear(NEW, POST) >= 4.0, "at least 4 clear all along, as the walked Play had it")
check(RAMP.z0 > NEW + PANEL and RAMP.x0 >= GATE.x0 and RAMP.x1 <= GATE.x1, "the yard door's ramp stays on the path, in the gate's gap")
print(string.format("   the gate's pad stays, %.2f above the path's 0.2: a small step on the path's middle 10", PAD.top - 0.2))

print("2. Inside the yard, against the moved fence (its north face at z " .. (NEW - PANEL) .. ")")
local face = NEW - PANEL
local tent = face - (TENT.z1 + TENT.rail)
print(string.format("   the frame tent: %.2f from the fence (was %.2f)", tent, (OLD - PANEL) - (TENT.z1 + TENT.rail)))
check(tent >= 2.0, "the tent keeps 2 or more from the fence")
local pOldS = PALLET.old + PALLET.d / 2
check(pOldS > face, string.format("the pallets where they are now would cross the fence (their south side at %.1f)", pOldS))
local pS, pN = PALLET.new + PALLET.d / 2, PALLET.new - PALLET.d / 2
print(string.format("   the two tent pallets moved %.1f north, to z %.1f: %.2f from the fence, %.2f from the canvas, %.2f from its stakes",
	PALLET.old - PALLET.new, PALLET.new, face - pS, pN - CANVAS.z1, pN - (STAKES[1][2] + 0.12)))
check(face - pS >= 0.5 and pN - CANVAS.z1 >= 0.5 and pN - (STAKES[1][2] + 0.12) >= 0.5, "the pallets clear the fence, the canvas and the stakes by 0.5 or more")
local corridor = (PALLET.x[1] - PALLET.w / 2) - (TENT.x1 + TENT.rail)
print(string.format("   from the gate north, between the tent and the pallets: %.2f, as before", corridor))
check(corridor >= 4, "the way in from the gate stays wide")
check(PALLET.x[1] - PALLET.w / 2 >= GATE.x1, "the pallets stand beside the gate, not in it")
for _, x in SIDE_X do
	check(math.abs(MAPLE.x - x) - MAPLE.ring > 2 or MAPLE.z + MAPLE.ring < face, string.format("the maple's ring clear of the fence at x %d", x))
end
print("   the side fences' middle posts stay at z -738.5; their panels end at the new line")

print("3. The lawn and the mowing jobs (Config/WorkSites: LakesideGrounds, LakesideYards)")
local before = (LAWN.x1 - LAWN.x0) * (OLD - LAWN.z0)
local after = (LAWN.x1 - LAWN.x0) * (NEW - LAWN.z0)
print(string.format("   the lawn round the yard: %d to %d square studs; with the showroom's strip, %d to %d (%.1f%% less)",
	before, after, before + MOWN2, after + MOWN2, 100 * (before - after) / (before + MOWN2)))
print("   Gameplay's part: both jobs' first area ends at z " .. NEW .. " instead of " .. OLD .. ", so no grass grows on the new paving")

print(fails == 0 and "All checks pass." or (fails .. " checks fail."))
process.exit(fails == 0 and 0 or 1)
