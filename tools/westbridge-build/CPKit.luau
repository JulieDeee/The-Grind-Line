--!nocheck
-- (Milestone 12.3) Commerce Park kit: reusable warehouse equipment for every Commerce Park business.
--   CPKit.forklift(parent, cf, opts)    a counterbalance forklift, built to the player's scale
--   CPKit.palletJack(parent, cf, opts)  a manual pallet jack
--   CPKit.pallet(parent, cf)            a slatted wooden pallet (the standard pallet, below)
--   CPKit.palletStack(parent, cf, n)    n empty pallets stacked
--   CPKit.wall, runs, onFace, cutOut, light, bollard, chair, bikeHoop, bike, rackRun
--                                       the shared building pieces (12.3f), at the end
--   CPKit.settleVehicle(v, facing)      stands a placed library vehicle on sloping ground (a
--                                       truck well's ramp): its rear and front wheels both touch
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
-- The provisional minimum standard measured at the academy (2026-12-17, WAREHOUSE_STANDARD.md)
-- turns pallets the usual way round and widens the aisles: K.PALLET_STANDARD, rackRun's o.slot,
-- the forklift's opts.pallet. Every older warehouse keeps K.PALLET until it's reviewed.
local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)

local K = {}
local V, rgb = WB.V, WB.rgb
local box = Build.box

K.PALLET = { w = 4.0, d = 3.4, h = 0.5 }
-- The same pallet the usual way round (as with real 48 x 40 pallets): its runners and the forks
-- along its 4.0 side, the 3.4 side facing the forklift (2026-12-17, WAREHOUSE_STANDARD.md).
K.PALLET_STANDARD = { w = 3.4, d = 4.0, h = 0.5 }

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
-- width along X, depth along Z (the runners, and the forks, run along Z). size: K.PALLET (the
-- default) or K.PALLET_STANDARD.
function K.pallet(parent, cf, size)
	local m = WB.model(parent, "Pallet")
	local P = size or K.PALLET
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
-- high the forks are raised (0 = on the floor), opts.colour = the body colour, opts.pallet = the
-- pallet's size (K.PALLET, the default, or K.PALLET_STANDARD), against the backrest.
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
		local P = opts.pallet or K.PALLET
		local p = g * CFrame.new(0, 0.25, -2.65 - P.d / 2) -- the runners lie along the forks
		K.pallet(car, p, P)
		box(car, "Load", p, V(0.15 - P.w / 2, P.h, 0.15 - P.d / 2), V(P.w / 2 - 0.15, P.h + 3.4, P.d / 2 - 0.15), opts.load)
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


----------------------------------------------------------------------------------------------------
-- Shared building pieces (12.3f): the helpers WB Produce introduced, for every later Commerce Park
-- builder (WB Produce keeps its own copies, written first). The looks are the builder's own.
----------------------------------------------------------------------------------------------------
local Scene = require(script.Parent.Scene)

-- A wall from a0 to a1 along X (runsX) or Z, between t0 and t1 across, y0 to y1 high, with openings
-- { a0, a1, y0, y1 }: cut into columns at every opening's sides, each column stacked round its openings.
function K.wall(parent, name, runsX, a0, a1, t0, t1, y0, y1, holes, look)
	local function piece(b0, b1, c0, c1)
		if b1 - b0 > 0.01 and c1 - c0 > 0.01 then
			if runsX then
				WB.rect(parent, name, b0, t0, b1, t1, c0, c1, look)
			else
				WB.rect(parent, name, t0, b0, t1, b1, c0, c1, look)
			end
		end
	end
	holes = holes or {}
	local cuts = { a0, a1 }
	for _, h in holes do
		if h[1] > a0 and h[1] < a1 then table.insert(cuts, h[1]) end
		if h[2] > a0 and h[2] < a1 then table.insert(cuts, h[2]) end
	end
	table.sort(cuts)
	for i = 1, #cuts - 1 do
		local b0, b1 = cuts[i], cuts[i + 1]
		if b1 - b0 > 0.01 then
			local mid = (b0 + b1) / 2
			local col = {}
			for _, h in holes do
				if mid > h[1] and mid < h[2] then table.insert(col, { h[3], h[4] }) end
			end
			table.sort(col, function(p, q) return p[1] < q[1] end)
			local y = y0
			for _, c in col do
				piece(b0, b1, y, math.min(c[1], y1))
				y = math.max(y, c[2])
			end
			piece(b0, b1, y, y1)
		end
	end
end

-- The pieces of [a0, a1] at height y clear of the openings (and 0.3 round them).
function K.runs(a0, a1, holes, y)
	local cuts = {}
	for _, h in holes or {} do
		if y > h[3] - 0.3 and y < h[4] + 0.3 then table.insert(cuts, { h[1] - 0.3, h[2] + 0.3 }) end
	end
	table.sort(cuts, function(p, q) return p[1] < q[1] end)
	local out, a = {}, a0
	for _, c in cuts do
		if c[1] > a then table.insert(out, { a, c[1] }) end
		a = math.max(a, c[2])
	end
	if a1 > a then table.insert(out, { a, a1 }) end
	return out
end

-- A strip on one face: f = { runsX, t = the outside plane, out = +1 or -1 }; depth outward from t.
function K.onFace(parent, f, name, b0, b1, y0, y1, d0, d1, look)
	local p0, p1 = f.t + f.out * d0, f.t + f.out * d1
	if f.runsX then
		return WB.rect(parent, name, b0, math.min(p0, p1), b1, math.max(p0, p1), y0, y1, look)
	end
	return WB.rect(parent, name, math.min(p0, p1), b0, math.max(p0, p1), b1, y0, y1, look)
end

-- Splits each axis-aligned block in `container` that reaches into the rectangle (in plan) into the
-- pieces round it (kept as they were, tagged CutFor). Run again, it finds nothing left to cut.
function K.cutOut(container, x0, z0, x1, z1, tag)
	if not container then return 0 end
	local n = 0
	for _, p in container:GetDescendants() do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Orientation == Vector3.zero then
			local b0, b1 = p.Position - p.Size / 2, p.Position + p.Size / 2
			if b0.X < x1 - 0.01 and b1.X > x0 + 0.01 and b0.Z < z1 - 0.01 and b1.Z > z0 + 0.01 then
				local function piece(a0, a1, c0, c1)
					if a1 - a0 > 0.01 and c1 - c0 > 0.01 then
						local q = p:Clone()
						q.Size = V(a1 - a0, p.Size.Y, c1 - c0)
						q.CFrame = CFrame.new((a0 + a1) / 2, p.Position.Y, (c0 + c1) / 2)
						q:SetAttribute("CutFor", tag)
						q.Parent = p.Parent
					end
				end
				local m0, m1 = math.max(b0.X, x0), math.min(b1.X, x1)
				piece(b0.X, m0, b0.Z, b1.Z)
				piece(m1, b1.X, b0.Z, b1.Z)
				piece(m0, m1, b0.Z, math.max(b0.Z, z0))
				piece(m0, m1, math.min(b1.Z, z1), b1.Z)
				p:Destroy()
				n += 1
			end
		end
	end
	return n
end

-- A light on a part: a SpotLight out of `face`, or a PointLight; no shadows.
function K.light(part, face, brightness, range, color)
	local l = Instance.new(face and "SpotLight" or "PointLight")
	if face then
		l.Face = face
		l.Angle = 80
	end
	l.Brightness = brightness
	l.Range = range
	l.Color = color or rgb(255, 240, 220)
	l.Shadows = false
	l.Parent = part
	return l
end

-- A safety bollard (yellow, with a dark band) standing at (x, y, z).
function K.bollard(parent, x, z, y)
	local b = Build.part(parent, "Bollard", V(3.4, 0.9, 0.9), CFrame.new(x, y + 1.7, z) * CFrame.Angles(0, 0, math.pi / 2), { color = YELLOW.color, shape = Enum.PartType.Cylinder })
	Build.part(parent, "BollardBand", V(0.3, 0.95, 0.95), CFrame.new(x, y + 2.9, z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(30, 30, 32), shape = Enum.PartType.Cylinder, shadow = false })
	return b
end

-- A chair facing `dir`: a pedestal, a seat and a back.
function K.chair(parent, at, dir, seat, frame)
	local m = WB.model(parent, "Chair")
	local f = CFrame.lookAt(at, at + dir)
	frame = frame or BLACK
	box(m, "Foot", f, V(-0.8, 0, -0.8), V(0.8, 0.15, 0.8), frame)
	box(m, "Stem", f, V(-0.15, 0.15, -0.15), V(0.15, 1.6, 0.15), frame)
	box(m, "Seat", f, V(-0.9, 1.6, -0.9), V(0.9, 1.95, 0.9), seat or SEAT)
	box(m, "Back", f, V(-0.9, 1.95, 0.65), V(0.9, 4.0, 0.9), seat or SEAT)
	return m
end

-- A bike hoop, its plane along Z.
function K.bikeHoop(parent, at, look)
	local h = WB.model(parent, "BikeHoop")
	look = look or BLACK
	for _, dz in { -1.1, 1.1 } do
		WB.rect(h, "Post", at.X - 0.1, at.Z + dz - 0.1, at.X + 0.1, at.Z + dz + 0.1, at.Y, at.Y + 2.8, look)
	end
	WB.rect(h, "Bar", at.X - 0.1, at.Z - 1.2, at.X + 0.1, at.Z + 1.2, at.Y + 2.8, at.Y + 3.0, look)
	return h
end

-- A bicycle lengthwise along Z (alongZ) or X.
function K.bike(parent, kind, at, alongZ)
	local src = game:GetService("ServerStorage").GrindLineAssets:FindFirstChild(kind)
	local turn = 0
	if src then
		local _, s = src:GetBoundingBox()
		if (s.X > s.Z) == alongZ then turn = math.pi / 2 end
	end
	return Scene.place(parent, kind, CFrame.new(at) * CFrame.Angles(0, turn, 0))
end

-- A pallet-rack run (bays of 9, two pallets to a bay, to the warehouse standard above):
--   o.a0, o.a1  along the run;  o.b0, o.b1  across it (4 deep single, 8 double, back to back)
--   o.alongZ    the run goes along Z (else X)
--   o.levels    the load bottoms, the floor first;  o.top  the uprights' height
--   o.upright, o.beam, o.pallet  looks;  o.loads  a list of load looks
--   o.fill (0.85), o.minH (2.6), o.maxH (5.0), o.seed
--   o.slot      a pallet size (K.PALLET_STANDARD): two separate pallets to a bay, as deep as the
--               rack, evenly spaced (0.6 apart and from the uprights for 3.4-wide pallets), each
--               with its own load; else one pallet slab along the bay with two loads (K.PALLET)
--   o.keep(bay, face, level, slot)  with o.slot: false leaves that place empty
function K.rackRun(parent, o)
	local m = WB.model(parent, "PalletRack")
	local r = Random.new(o.seed or 1)
	local function rect(name, a0, b0, a1, b1, y0, y1, look)
		if o.alongZ then
			return WB.rect(m, name, b0, a0, b1, a1, y0, y1, look)
		end
		return WB.rect(m, name, a0, b0, a1, b1, y0, y1, look)
	end
	local lv = o.levels
	local bays = math.floor((o.a1 - o.a0) / 9 + 0.5)
	local double = o.b1 - o.b0 > 6
	local bm = (o.b0 + o.b1) / 2
	local lines = double and { o.b0 + 0.2, bm, o.b1 - 0.2 } or { o.b0 + 0.2, o.b1 - 0.2 }
	for i = 0, bays do
		local a = o.a0 + i * 9
		for _, b in lines do rect("Upright", a - 0.2, b - 0.2, a + 0.2, b + 0.2, lv[1], o.top, o.upright) end
	end
	for k = 2, #lv do
		for _, b in lines do rect("Beam", o.a0, b - 0.25, o.a1, b + 0.25, lv[k] - 0.6, lv[k], o.beam) end
	end
	local faces = double and { { o.b0, bm }, { bm, o.b1 } } or { { o.b0, o.b1 } }
	local S = o.slot
	for i = 0, bays - 1 do
		local ac = o.a0 + i * 9 + 4.5
		for fi, f in faces do
			for k, y in lv do
				if S then
					local gap = (9 - 0.4 - 2 * S.w) / 3
					local dm = (f[1] + f[2]) / 2
					local d0, d1 = dm - S.d / 2, dm + S.d / 2
					for s = 1, 2 do
						local c0 = o.a0 + i * 9 + 0.2 + gap * s + S.w * (s - 1)
						local fill = r:NextNumber() < (o.fill or 0.85)
						if fill and (not o.keep or o.keep(i + 1, fi, k, s)) then
							rect("Pallet", c0, d0, c0 + S.w, d1, y, y + S.h, o.pallet or WOOD)
							rect("Load", c0 + 0.1, d0 + 0.1, c0 + S.w - 0.1, d1 - 0.1, y + S.h, y + S.h + r:NextNumber(o.minH or 2.6, o.maxH or 5.0), o.loads[r:NextInteger(1, #o.loads)])
						end
					end
				elseif r:NextNumber() < (o.fill or 0.85) then
					local d0, d1 = f[1] + 0.35, f[2] - 0.35
					rect("Pallet", ac - 4.1, d0, ac + 4.1, d1, y, y + 0.5, o.pallet or WOOD)
					for _, s in { { ac - 3.95, ac - 0.15 }, { ac + 0.15, ac + 3.95 } } do -- two pallet loads to a bay
						if r:NextNumber() < 0.9 then
							rect("Load", s[1], d0 + 0.1, s[2], d1 - 0.1, y + 0.5, y + 0.5 + r:NextNumber(o.minH or 2.6, o.maxH or 5.0), o.loads[r:NextInteger(1, #o.loads)])
						end
					end
				end
			end
		end
	end
	return m
end

-- Stands a placed vehicle on the ground under its wheels (docs/world/VEHICLE_LIBRARY.md, 2026-12-17):
-- it turns the vehicle about the ground under its rearmost wheels until its frontmost wheels touch
-- too (on a truck well's ramp, say), level across. Wheels are parts whose names contain "wheel",
-- "tyre" or "tire"; `facing` is the vehicle's front (level). The ground is anything outside the
-- vehicle that collides. Sets PitchDegrees; returns the pitch in degrees.
function K.settleVehicle(v, facing)
	local f = V(facing.X, 0, facing.Z).Unit
	local side = f:Cross(V(0, 1, 0))
	local rearW, frontW
	for _, d in v:GetDescendants() do
		local n = d.Name:lower()
		if d:IsA("BasePart") and (n:find("wheel") or n:find("tyre") or n:find("tire")) then
			if not rearW or d.Position:Dot(f) < rearW.Position:Dot(f) then rearW = d end
			if not frontW or d.Position:Dot(f) > frontW.Position:Dot(f) then frontW = d end
		end
	end
	if not rearW or rearW == frontW then return 0 end
	local function half(p, dir)
		local r = p.CFrame:VectorToObjectSpace(dir)
		return 0.5 * (math.abs(r.X) * p.Size.X + math.abs(r.Y) * p.Size.Y + math.abs(r.Z) * p.Size.Z)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { v }
	params.RespectCanCollide = true
	local function ground(w)
		local across, best = math.max(half(w, side) - 0.4, 0), -math.huge
		for _, s in { -1, 0, 1 } do
			local o = w.Position + side * (s * across) + V(0, half(w, V(0, 1, 0)), 0)
			local hit = workspace:Raycast(o, V(0, -20, 0), params)
			if hit then best = math.max(best, hit.Position.Y) end
		end
		return best > -math.huge and best or nil
	end
	local gR, gF = ground(rearW), ground(frontW)
	if not (gR and gF) then return 0 end
	local bR = rearW.Position.Y - half(rearW, V(0, 1, 0))
	local bF = frontW.Position.Y - half(frontW, V(0, 1, 0))
	local L = (frontW.Position - rearW.Position):Dot(f)
	local a = math.atan2(gF - gR, L) - math.atan2(bF - bR, L)
	local p = V(rearW.Position.X, bR, rearW.Position.Z)
	local c = CFrame.lookAt(p, p + f)
	v:PivotTo(CFrame.new(0, gR - bR, 0) * c * CFrame.Angles(a, 0, 0) * c:Inverse() * v:GetPivot())
	local deg = math.floor(math.deg(a) * 10 + 0.5) / 10
	v:SetAttribute("PitchDegrees", deg)
	return deg
end

return K
