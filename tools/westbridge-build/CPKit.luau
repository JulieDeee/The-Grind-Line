--!nocheck
-- (Milestone 12.3) Commerce Park kit: reusable warehouse equipment for every Commerce Park business.
--   CPKit.forklift(parent, cf, opts)    a counterbalance forklift, built to the player's scale
--   CPKit.palletJack(parent, cf, opts)  a manual pallet jack
--   CPKit.pallet(parent, cf)            a slatted wooden pallet (the standard pallet, below)
--   CPKit.palletStack(parent, cf, n)    n empty pallets stacked
-- `cf` is the equipment's floor point, facing its forks' direction (-Z, as CFrame.lookAt gives).
--
-- Built for future gameplay (12.3 review: the forklift is to become drivable): each forklift is a
-- Model with Body, Mast and Carriage sub-models, so a later milestone can move the Carriage (forks)
-- up the Mast and tilt the Mast, and drive the whole model. They're decorative for now
-- (Operational = false): anchored, no scripts, no seats.
--
-- The Commerce Park warehouse standard these are sized to (MILESTONE_12_3_PLAN.md):
--   forklift   3.8 wide (with tyres), 7.6 long without the forks, 11.4 with them; the overhead
--              guard 7.1 high; forks 3.5 long, 0.9 apart (inside), rising to the top beam level
--   pallet     4.0 wide x 3.4 deep x 0.5 high, two to a 9-stud rack bay
--   aisles     11 or more between racks (a right-angle turn with a pallet needs about 10);
--              12 to 13 in new buildings, for phone controls
--   staging    a 9-wide lane, 13 or more deep, in front of every dock door
local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)

local K = {}
local V, rgb = WB.V, WB.rgb
local box = Build.box

K.PALLET = { w = 4.0, d = 3.4, h = 0.5 }

local YELLOW = { color = rgb(234, 178, 28) }
local IRON = { color = rgb(52, 54, 58), finish = Build.Finish.Metal } -- counterweight, mast
local BLACK = { color = rgb(26, 26, 28) } -- overhead guard, frame
local TYRE = { color = rgb(24, 24, 26), finish = { material = Enum.Material.Rubber } }
local HUB = { color = rgb(170, 172, 176), finish = Build.Finish.Metal }
local SEAT = { color = rgb(30, 30, 32), finish = { material = Enum.Material.Fabric } }
local STEEL = { color = rgb(120, 124, 130), finish = Build.Finish.Metal }
local TANK = { color = rgb(222, 224, 226), finish = Build.Finish.Metal }
local LAMP = { color = rgb(255, 246, 224), finish = { material = Enum.Material.Neon }, shadow = false }
local BEACON = { color = rgb(255, 150, 30), finish = { material = Enum.Material.Neon }, shadow = false }
local WOOD = { color = rgb(178, 140, 94), finish = Build.Finish.Wood }
local RED = { color = rgb(196, 38, 34), finish = Build.Finish.Metal }

local function cyl(parent, name, f, len, dia, at, turn, look)
	local p = Build.part(parent, name, V(len, dia, dia), f * CFrame.new(at) * (turn or CFrame.new()), look)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- a rod from a to b (local points), square section s
local function rod(parent, name, f, a, b, s, look)
	local wa, wb = f * a, f * b
	local len = (wb - wa).Magnitude
	return Build.part(parent, name, V(s, s, len), CFrame.lookAt(wa, wb) * CFrame.new(0, 0, -len / 2), look)
end

-- A slatted pallet: three runners and five deck boards. cf at the pallet's bottom centre; its
-- width along X, depth along Z.
function K.pallet(parent, cf)
	local m = WB.model(parent, "Pallet")
	local P = K.PALLET
	for _, x in { -P.w / 2 + 0.25, 0, P.w / 2 - 0.25 } do
		box(m, "Runner", cf, V(x - 0.25, 0, -P.d / 2), V(x + 0.25, P.h - 0.12, P.d / 2), WOOD)
	end
	for k = 0, 4 do
		local z = -P.d / 2 + 0.3 + k * (P.d - 0.6) / 4
		box(m, "Deck", cf, V(-P.w / 2, P.h - 0.12, z - 0.3), V(P.w / 2, P.h, z + 0.3), WOOD)
	end
	return m
end

function K.palletStack(parent, cf, n)
	local m = WB.model(parent, "PalletStack")
	for i = 0, n - 1 do
		K.pallet(m, cf * CFrame.new(0, i * K.PALLET.h, 0) * CFrame.Angles(0, (i % 2) * 0.03, 0))
	end
	return m
end

-- The forklift. opts.load = a look for a carton load on the forks (on a pallet), opts.lift = how
-- high the forks are raised (0 = on the floor), opts.colour = the body colour.
function K.forklift(parent, f, opts)
	opts = opts or {}
	local fl = WB.model(parent, "Forklift", { Asset = "Forklift", Operational = false })
	local body = WB.model(fl, "Body")
	local paint = opts.colour and { color = opts.colour } or YELLOW
	-- chassis, fenders, the step and the cowl in front of the driver
	box(body, "Chassis", f, V(-1.5, 0.55, -1.7), V(1.5, 2.0, 3.1), paint)
	for _, x in { -1, 1 } do
		box(body, "Fender", f, V(x * 1.5 - (x < 0 and 0.45 or 0), 1.95, -1.75), V(x * 1.5 + (x > 0 and 0.45 or 0), 2.25, -0.05), paint)
	end
	box(body, "Step", f, V(-1.3, 2.0, -0.4), V(1.3, 2.08, 1.0), BLACK)
	box(body, "Cowl", f, V(-1.45, 2.0, -1.7), V(1.45, 3.3, -0.9), paint)
	box(body, "Dash", f, V(-1.2, 3.3, -1.55), V(1.2, 3.5, -0.95), BLACK)
	-- the hood over the engine, sloping down to the seat, and the rounded counterweight at the back
	box(body, "Hood", f, V(-1.45, 2.0, 1.0), V(1.45, 3.05, 3.1), paint)
	box(body, "Counterweight", f, V(-1.7, 0.5, 3.1), V(1.7, 2.9, 4.5), IRON)
	Build.part(body, "CounterweightTop", V(3.4, 0.4, 1.4), f * CFrame.new(0, 3.1, 3.8) * CFrame.Angles(0, math.pi, 0), { class = "WedgePart", color = IRON.color, finish = IRON.finish })
	box(body, "TowPin", f, V(-0.3, 1.1, 4.5), V(0.3, 1.5, 4.75), BLACK)
	box(body, "Seat", f, V(-0.8, 3.05, 1.1), V(0.8, 3.55, 2.3), SEAT)
	Build.part(body, "SeatBack", V(1.6, 1.7, 0.35), f * CFrame.new(0, 4.35, 2.35) * CFrame.Angles(math.rad(12), 0, 0), SEAT)
	-- the propane tank on its cradle behind the seat
	cyl(body, "PropaneTank", f, 2.2, 0.9, V(0, 3.85, 3.7), nil, TANK)
	box(body, "TankCradle", f, V(-1.0, 3.3, 3.45), V(1.0, 3.42, 3.95), BLACK)
	-- the steering column and wheel
	rod(body, "SteeringColumn", f, V(0, 3.4, -1.2), V(0, 4.6, -0.55), 0.22, BLACK)
	cyl(body, "SteeringWheel", f, 0.14, 1.3, V(0, 4.68, -0.45), CFrame.Angles(math.rad(30), 0, 0) * CFrame.Angles(0, 0, math.pi / 2), BLACK)
	-- the overhead guard: slanted front posts, upright rear posts, a slatted canopy
	for _, x in { -1.55, 1.55 } do
		rod(body, "GuardPost", f, V(x, 3.3, -1.45), V(x, 7.0, -0.75), 0.24, BLACK)
		rod(body, "GuardPost", f, V(x, 3.3, 3.0), V(x, 7.0, 3.0), 0.24, BLACK)
		box(body, "GuardRail", f, V(x - 0.14, 7.0, -0.9), V(x + 0.14, 7.2, 3.15), BLACK)
		box(body, "Headlight", f, V(x - 0.2, 5.4, -1.25), V(x + 0.2, 5.75, -1.05), LAMP)
	end
	for z = -0.75, 3.0, 0.75 do
		box(body, "GuardSlat", f, V(-1.55, 7.02, z - 0.1), V(1.55, 7.16, z + 0.1), BLACK)
	end
	box(body, "Beacon", f, V(-0.22, 7.2, 2.6), V(0.22, 7.55, 3.0), BEACON)
	-- tyres: big drive wheels at the front, smaller steer wheels at the back
	for _, x in { -1, 1 } do
		cyl(body, "Tyre", f, 0.85, 1.9, V(x * 1.5, 0.95, -0.8), nil, TYRE)
		cyl(body, "Hub", f, 0.87, 0.9, V(x * 1.5, 0.95, -0.8), nil, HUB)
		cyl(body, "Tyre", f, 0.75, 1.5, V(x * 1.45, 0.75, 3.55), nil, TYRE)
		cyl(body, "Hub", f, 0.77, 0.7, V(x * 1.45, 0.75, 3.55), nil, HUB)
	end
	-- the mast: outer and inner channels, cross-members, the lift cylinder and chains, tilt rams
	local mast = WB.model(fl, "Mast")
	for _, x in { -1, 1 } do
		box(mast, "OuterChannel", f, V(x * 1.15 - 0.2, 0.4, -2.15), V(x * 1.15 + 0.2, 7.6, -1.8), IRON)
		box(mast, "InnerChannel", f, V(x * 0.82 - 0.16, 0.6, -2.35), V(x * 0.82 + 0.16, 7.9, -2.12), IRON)
		box(mast, "Chain", f, V(x * 0.45 - 0.07, 2.2, -2.0), V(x * 0.45 + 0.07, 7.4, -1.86), BLACK)
		rod(mast, "TiltRam", f, V(x * 0.95, 2.4, -1.5), V(x * 0.95, 3.4, -1.95), 0.22, STEEL)
	end
	box(mast, "CrossMember", f, V(-1.35, 7.55, -2.2), V(1.35, 7.9, -1.8), IRON)
	box(mast, "CrossMember", f, V(-1.35, 0.4, -2.2), V(1.35, 0.8, -1.8), IRON)
	cyl(mast, "LiftCylinder", f, 6.0, 0.4, V(0, 4.2, -1.9), CFrame.Angles(0, 0, math.pi / 2), STEEL)
	-- the carriage: plate, load backrest and forks (moves up the mast later)
	local car = WB.model(fl, "Carriage")
	local lift = opts.lift or 0
	local g = f * CFrame.new(0, lift, 0)
	box(car, "Plate", g, V(-1.6, 0.9, -2.62), V(1.6, 2.5, -2.38), IRON)
	box(car, "Backrest", g, V(-1.6, 5.0, -2.6), V(1.6, 5.2, -2.45), IRON)
	for _, x in { -1.5, -0.5, 0.5, 1.5 } do
		box(car, "BackrestBar", g, V(x - 0.08, 2.5, -2.6), V(x + 0.08, 5.0, -2.45), IRON)
	end
	for _, x in { -0.75, 0.75 } do
		box(car, "ForkShank", g, V(x - 0.25, 0.25, -2.82), V(x + 0.25, 2.4, -2.62), BLACK)
		box(car, "ForkBlade", g, V(x - 0.25, 0.05, -6.1), V(x + 0.25, 0.25, -2.62), BLACK)
	end
	if opts.load then
		local p = g * CFrame.new(0, 0.25, -4.35) -- the runners lie along the forks
		K.pallet(car, p)
		box(car, "Load", p, V(-1.85, K.PALLET.h, -1.55), V(1.85, K.PALLET.h + 3.4, 1.55), opts.load)
	end
	return fl
end

-- A manual pallet jack: two forks on load wheels, the pump housing on its steer wheels, the
-- handle with its loop grip. opts.colour for the brand.
function K.palletJack(parent, f, opts)
	opts = opts or {}
	local m = WB.model(parent, "PalletJack", { Asset = "PalletJack", Operational = false })
	local paint = opts.colour and { color = opts.colour, finish = Build.Finish.Metal } or RED
	for _, x in { -0.85, 0.85 } do
		box(m, "Fork", f, V(x - 0.32, 0.12, -4.2), V(x + 0.32, 0.42, 0), paint)
		cyl(m, "LoadWheel", f, 0.5, 0.3, V(x, 0.15, -3.8), nil, TYRE)
	end
	box(m, "Frame", f, V(-1.2, 0.12, -0.1), V(1.2, 0.9, 0.7), paint)
	cyl(m, "PumpHousing", f, 1.4, 0.7, V(0, 1.45, 0.35), CFrame.Angles(0, 0, math.pi / 2), paint)
	for _, x in { -0.5, 0.5 } do cyl(m, "SteerWheel", f, 0.4, 0.7, V(x, 0.35, 0.4), nil, TYRE) end
	local a, b = V(0, 2.1, 0.5), V(0, 4.6, 1.6)
	rod(m, "Handle", f, a, b, 0.22, paint)
	box(m, "Grip", f * CFrame.new(b) * CFrame.Angles(math.rad(-24), 0, 0), V(-0.55, -0.1, -0.1), V(0.55, 0.12, 0.12), BLACK)
	for _, x in { -0.5, 0.5 } do
		box(m, "GripSide", f * CFrame.new(b) * CFrame.Angles(math.rad(-24), 0, 0), V(x - 0.08, -0.6, -0.08), V(x + 0.08, 0, 0.08), BLACK)
	end
	return m
end

return K
