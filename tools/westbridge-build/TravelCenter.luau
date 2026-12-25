--!nocheck
-- (Milestone 12.4) The Westbridge Travel Center: Motor Row's first business (lot 7, x 364..567,
-- z -749..-456), a roadside lodge where trucks and cars are kept apart. Approved 2026-12-17:
-- docs/world/MOTOR_ROW_PLAN.md sections 4, 9 and 12 (pictures 22 to 24). The layout is
-- tools/westbridge-plan/motor-row-plan.luau's, checked by motor-row-checks.luau (every truck into
-- every lane and out) and motor-row-entrance.luau (the divided entrance).
--
-- Sections, in Workspace.Westbridge.MotorRow.TravelCenter, run in this order (after MotorRow Streets
-- and CommerceCrossing):
--   Site      the ground: the truck apron, lanes and exit court; the car side (5 store spaces, the
--             pumps' forecourt, one-way in at the north driveway and out at the south one); the
--             drivers' walk and the walks round the building; the divided truck entrance (the
--             asphalt opening, the red-brown mountable apron, the raised planted island); the
--             sidewalks carried across every driveway at sidewalk level (the truck crossings
--             marked), Gateway Drive's bike lane dashed across the entrance; kerbs and planting
--             between trucks and cars; the planted corner, the hedge beside the neighbours, the stone wall along
--             Commerce Way; the lane lines and numbers, TRUCKS ONLY, arrows and walkways.
--             It trims Gateway Drive's north sidewalk to x 366 and its westbound bike lane, and cuts
--             the Loop's west sidewalk (MotorRow Streets) at the three driveways, the first sizes
--             kept in attributes: run it again after either of those is rebuilt.
--   Fuel      the diesel canopy (17 clear) over lanes D1 and D2 and the car canopy (14.5 clear)
--             over the two car islands; the dispensers.
--   Store     the lodge: fieldstone, timber and a green roof, the porch, the doors and windows.
--   Interior  the store, the drivers' lounge and laundry, three showers, the restrooms, the office
--             and the stock room, all fitted out; the porch furniture.
--   Lights    the flood poles (six lit, one glowing only).
--   Signs     the monument, the price sign (--.--), the lane board, the route and lot signs.
--   Vehicles  parked sleeper rigs in lanes P1, P2 and P6 and a customer's pickup at a car pump
--             (library models; the other lanes stay free for players).
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere (PlannedJobType only). No prices,
-- pay or gameplay: the workstations only name themselves. Lights: at most 16, none casting shadows.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local EK = require(script.Parent.EventKit)
local VK = require(script.Parent.VehicleKit)

local TC = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the road's top; the sidewalks' top (and the building's floor)
local APRON_Y = 0.45 -- the mountable apron's top (as the Travel Center's corner)
local LIGHTS = 0 -- lights added this run (the budget is 16, none casting shadows)

----------------------------------------------------------------------------------------------------
-- The approved layout (motor-row-plan.luau)
----------------------------------------------------------------------------------------------------
local function box(x0, x1, z0, z1) return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local LANE_W, LANE_Z0, LANE_Z1 = 14, -664, -580 -- the lanes: 14 wide, 84 long, pointing north
local LANES, ISLANDS = {}, {}
do
	local x = 368
	for n = 1, 7 do
		table.insert(LANES, { n = n, kind = "park", name = "P" .. n, x0 = x, x1 = x + LANE_W, x = x + LANE_W / 2 })
		x += LANE_W
	end
	x += 3 -- the first pump island
	for n = 1, 2 do
		table.insert(LANES, { n = n, kind = "diesel", name = "D" .. n, x0 = x, x1 = x + LANE_W, x = x + LANE_W / 2 })
		x += LANE_W + 3
	end
	for _, l in LANES do -- the pump islands beside the cab of a rig drawn up to a diesel lane's front
		if l.kind == "diesel" then
			table.insert(ISLANDS, box(l.x0 - 3, l.x0, LANE_Z0 + 4, LANE_Z0 + 44))
			if l.n == 2 then table.insert(ISLANDS, box(l.x1, l.x1 + 3, LANE_Z0 + 4, LANE_Z0 + 44)) end
		end
	end
end
local LANES_X1 = ISLANDS[#ISLANDS].x1 -- 503: the lanes' east end, the last island included
local MEDIAN = box(LANES[7].x1, LANES[8].x0, LANE_Z0, LANE_Z1) -- the low kerb between parking and diesel

local APRON = box(366, 510, LANE_Z1, -456) -- the truck apron (trucks line up with their lane here)
local ENTRY_APRON = box(512, 538, -472, -456) -- the mountable apron: trailers' wheels only
local ENTRY_ISLAND = box(522, 540, -510, -472) -- raised and planted, the monument sign
local GATE = box(366, 532, -456, -451) -- the truck entrance across Gateway Drive's sidewalk (the
-- corner's curved sidewalk carries on from x 532)
local COURT = box(366, 567, -747, LANE_Z0) -- the exit court: trucks turn round and leave by the Loop
local EXIT_GATE = box(567, 572, -732, -655) -- where leaving trucks cross the Loop's sidewalk (from z -732
-- since 2026-12-18, just south of the crossing at the rounded Commerce Way corner: every truck still
-- leaves every lane, motor-row-tc-exit.luau)
local CW_CORNER = { x = 552, z = -734, r = 15 } -- the corner's curved walk (MotorRow CommerceCrossing): the
-- court stops at x 552 north of z -734, planted inside the walk's curve
local DIESEL_CANOPY = box(LANES[8].x0 - 3, LANES_X1, LANE_Z0, LANE_Z0 + 48)
local DRIVERS_WALK = box(LANES_X1, 512, LANE_Z0, LANE_Z1) -- from the lanes to the drivers' door
local BUILDING = box(514, 565, -654, -600) -- the store (a porch along its front, z -605..-600)
local PORCH_Z = -605 -- the store's front wall; the porch in front of it, under the roof
local CAR_LOT = box(512, 567, -600, -514) -- the car side's asphalt
local STALL_X = { 516, 524.75, 533.5, 542.5, 547.5, 556.25, 565 } -- 4 spaces, the accessible one
-- (533.5..542.5, in front of the door) and its aisle (542.5..547.5)
local STALL_Z = { -600, -582 }
local CAR_IN = box(567, 572, -582, -564) -- in (and out for the store spaces), from the Loop
local CANOPY = box(516, 563, -556, -530) -- the car pumps' canopy
local CAR_ISLANDS = { box(527, 530, -552, -534), box(549, 552, -552, -534) }
local CAR_OUT = box(567, 572, -530, -514) -- out, onto the Loop southbound
local KERB_STRIP = box(510, 512, LANE_Z1, -510) -- kerb and planting between trucks and cars
local BUFFER = box(361, 366, -749, -456) -- beside Economy Motors and Collision & Recovery
local WALL_Z = { -748.8, -747.6 } -- the stone wall along Commerce Way
local CORNER_C, CORNER_R = V(532, 0, -491), 35 -- the corner sidewalk's back edge (MotorRow Streets)

----------------------------------------------------------------------------------------------------
-- Looks: stone, timber and forest green, yellow for the commercial accents
----------------------------------------------------------------------------------------------------
local GREEN_C = rgb(47, 90, 60) -- #2F5A3C
local TIMBER_C = rgb(138, 106, 72) -- #8A6A48
local STONE_C = rgb(154, 150, 140) -- #9A968C
local YELLOW_C = rgb(242, 194, 48) -- #F2C230
local WHITE_T = rgb(250, 250, 246)
local CONC = { color = rgb(150, 154, 160), finish = { material = Enum.Material.Concrete } } -- the lanes' concrete (Commerce Park's aprons)
local JOINT = { color = rgb(124, 122, 118), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local PAVERS = { color = rgb(140, 84, 66), finish = { material = Enum.Material.Cobblestone } } -- red-brown setts (the corner's apron)
local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } }
local STONE = { color = STONE_C, finish = { material = Enum.Material.Cobblestone } } -- fieldstone
local CAPSTONE = { color = rgb(176, 170, 158), finish = { material = Enum.Material.Slate } }
local ROCK = { color = rgb(128, 124, 116), finish = { material = Enum.Material.Rock } }
local BIKE_GREEN = { color = rgb(70, 140, 92), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local WALKWAY = { color = rgb(46, 140, 84), finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false } -- walkway paint
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local YPAINT = { color = YELLOW_C, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
local PAINT = L.paint
local GHOST = { transparency = 1, collide = false, shadow = false }
local BRAND = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local SIGNF = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local mr = wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
	return mr:FindFirstChild("TravelCenter") or Build.model(mr, "TravelCenter", {
		Business = "Westbridge Travel Center",
		Lot = 7,
		PlannedJobType = "TravelCenter", -- inert until a later milestone (never JobType)
		PlannedAddress = "Gateway Drive and Westbridge Loop",
		Ownable = false,
	})
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(r, name)
end

-- A world box between two corners (in either order).
local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

-- A wedge ramp from height y0 up to y1 over (x0..x1, z0..z1), rising towards `dir` ("E","W","N","S").
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, dir, look)
	local w, d = x1 - x0, z1 - z0
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

-- A sidewalk ramp for vehicles: its base from the ground to the road's top, the wedge on it.
local function driveRamp(parent, x0, z0, x1, z1, dir, y0, y1)
	R(parent, "RampBase", x0, z0, x1, z1, 0, y0 or Y, L.walk)
	return ramp(parent, "DriveRamp", x0, z0, x1, z1, y0 or Y, y1 or WALKY, dir, L.walk)
end

local function words(part, face, rows, pps, font) return EK.words(part, face, rows, pps, font or SIGNF) end

-- A painted strip on the paving from a to b.
local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- A painted arrow at `at` pointing along `dir` (horizontal), `len` long.
local function arrow(parent, at, dir, look, y, len)
	y = y or Y
	len = len or 9
	local m = WB.model(parent, "Arrow")
	dir = V(dir.X, 0, dir.Z).Unit
	local p = V(at.X, 0, at.Z)
	paint(m, p, p + dir * (len - 3), 1.0, look, y)
	local side = V(-dir.Z, 0, dir.X)
	local up = V(0, y + 0.02, 0)
	WB.triangle(m, "Head", p + dir * len + up, p + dir * (len - 3) + side * 2 + up, p + dir * (len - 3) - side * 2 + up, 0.03, look or PAINT)
	return m
end

-- Painted words on the paving that read the same way (`up`, horizontal) on one clear plate with one
-- lettering panel (the academy's method). items: { at =, w =, h =, text =, colour = }.
local function floorWords(parent, up, items, y)
	local right = V(-up.Z, 0, up.X)
	local r0, r1, u0, u1 = math.huge, -math.huge, math.huge, -math.huge
	for _, it in items do
		local r, u = it.at:Dot(right), it.at:Dot(up)
		r0, r1 = math.min(r0, r - it.w / 2), math.max(r1, r + it.w / 2)
		u0, u1 = math.min(u0, u - it.h / 2), math.max(u1, u + it.h / 2)
	end
	local W, H, rc, uc = r1 - r0, u1 - u0, (r0 + r1) / 2, (u0 + u1) / 2
	local c = right * rc + up * uc
	local p0 = V(c.X, (y or Y) + 0.04, c.Z)
	local p = Build.part(parent, "FloorWords", V(H, 0.02, W), CFrame.lookAt(p0, p0 + right), GHOST)
	p.CanQuery = false
	p.CanTouch = false
	local rows = {}
	for _, it in items do
		local r, u = it.at:Dot(right) - rc, it.at:Dot(up) - uc
		table.insert(rows, { it.text, it.colour or rgb(240, 240, 234), 0.5 - (u + it.h / 2) / H, 0.5 - (u - it.h / 2) / H, x0 = 0.5 + (r - it.w / 2) / W, x1 = 0.5 + (r + it.w / 2) / W, font = BRAND })
	end
	words(p, Enum.NormalId.Top, rows, 24)
	return p
end

-- A raised planter: a concrete kerb 0.65 high, lawn on top (Commerce Park's islands).
local PLANT_Y = 0.72
local function planter(parent, name, x0, z0, x1, z1)
	local m = WB.model(parent, name)
	R(m, "Kerb", x0, z0, x1, z1, 0, 0.65, KERB)
	R(m, "Lawn", x0 + 0.4, z0 + 0.4, x1 - 0.4, z1 - 0.4, 0.65, PLANT_Y, L.lawn)
	return m
end

-- Meadow planting: grass clumps (the lighter look-alike since 2026-12-18) and the odd boulder, seeded.
local function grass(parent, r, x, z, y)
	return Scene.place(parent, "ParkGrassLow", CFrame.new(x, y or 0.1, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.35))
end
local function boulder(parent, r, x, z, s, y)
	return Build.part(parent, "Boulder", V(s * 1.35, s * 0.75, s), CFrame.new(x, (y or 0) + s * 0.25, z) * CFrame.Angles(r:NextNumber(-0.25, 0.25), r:NextNumber(0, 6.28), r:NextNumber(-0.2, 0.2)), ROCK)
end

-- A flat polygon (convex, in plan) from y0 to y1, as a fan of wedge triangles.
local function flat(parent, name, pts, y0, y1, look)
	local m = WB.model(parent, name)
	local ym = (y0 + y1) / 2
	local h = V(pts[1].X, ym, pts[1].Z)
	for i = 2, #pts - 1 do
		local a, b = V(pts[i].X, ym, pts[i].Z), V(pts[i + 1].X, ym, pts[i + 1].Z)
		if math.abs((a - h):Cross(b - h).Y) > 0.02 then WB.triangle(m, name, h, a, b, y1 - y0, look) end
	end
	return m
end

-- Resizes `p` to the box (x0..x1 along X, z0..z1 along Z), keeping its height; its first size and
-- place are kept in attributes (`key`Size, `key`Position), so a rerun starts from the original.
local function original(p, key)
	local s, c = p:GetAttribute(key .. "Size") or p.Size, p:GetAttribute(key .. "Position") or p.Position
	p:SetAttribute(key .. "Size", s)
	p:SetAttribute(key .. "Position", c)
	return s, c
end
local function reshape(p, x0, x1, z0, z1, c)
	p.Size = V(x1 - x0, p.Size.Y, z1 - z0)
	p.Position = V((x0 + x1) / 2, c.Y, (z0 + z1) / 2)
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function TC.site()
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	local streets = wb and wb:FindFirstChild("MotorRow") and wb.MotorRow:FindFirstChild("Streets")
	assert(cp and cp:FindFirstChild("Walks") and cp:FindFirstChild("Roads") and streets, "Site: build CommercePark Roads and Walks and MotorRow Streets first")
	local m = section("Site")
	local trimmed = 0

	-- 1. Gateway Drive's north sidewalk stops at the truck entrance (x 366); the entrance carries it on
	for _, p in cp.Walks:GetChildren() do
		if p.Name == "Sidewalk" and p:IsA("BasePart") then
			-- (as MotorRow Streets left it: x 30..532, the corner's curved sidewalk beyond)
			local s, c = p:GetAttribute("TravelCenterSize") or p.Size, p:GetAttribute("TravelCenterPosition") or p.Position
			if math.abs(c.Z + 453.5) < 0.1 and c.X - s.X / 2 < GATE.x0 and c.X + s.X / 2 > GATE.x0 then
				original(p, "TravelCenter")
				reshape(p, c.X - s.X / 2, GATE.x0, -456, -451, c)
				trimmed += 1
			end
		end
	end
	assert(trimmed == 1, "Site: Gateway Drive's north sidewalk not found")

	-- 2. Gateway Drive's westbound bike lane: dashed across the entrance (drivers turning in cross it)
	local lane
	for _, p in cp.Roads:GetDescendants() do
		if p:IsA("BasePart") and p.Name == "BikeLane" then
			local s, c = p:GetAttribute("TravelCenterSize") or p.Size, p:GetAttribute("TravelCenterPosition") or p.Position
			if math.abs(c.Z + 449) < 0.1 and c.X - s.X / 2 < GATE.x0 and c.X + s.X / 2 > 538 then lane = p end
		end
	end
	assert(lane, "Site: Gateway Drive's westbound bike lane not found")
	local ls, lc = original(lane, "TravelCenter")
	local lx1 = lc.X + ls.X / 2
	reshape(lane, lc.X - ls.X / 2, GATE.x0, -451, -447, lc)
	local bl = WB.model(m, "BikeLane")
	R(bl, "BikeLane", 538, -451, lx1, -447, Y, Y + 0.02, BIKE_GREEN)
	for x = GATE.x0, 534, 8 do R(bl, "BikeLaneDash", x, -451, x + 4, -447, Y, Y + 0.02, BIKE_GREEN) end

	-- 3. the Loop's west sidewalk (MotorRow Streets) cut at the three driveways; the pieces cut off
	-- are clones tagged TravelCenterCut, removed again on a rerun
	for _, d in streets:GetDescendants() do
		if d:GetAttribute("TravelCenterCut") then d:Destroy() end
	end
	local walk
	for _, p in streets.Sidewalks:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Sidewalk" then
			local s, c = p:GetAttribute("TravelCenterSize") or p.Size, p:GetAttribute("TravelCenterPosition") or p.Position
			if math.abs(c.X - 569.5) < 0.1 and c.Z - s.Z / 2 < EXIT_GATE.z0 and c.Z + s.Z / 2 > CAR_OUT.z1 then walk = p end
		end
	end
	assert(walk, "Site: the Loop's west sidewalk not found")
	local ws, wc = original(walk, "TravelCenter")
	local w0, w1 = wc.Z - ws.Z / 2, wc.Z + ws.Z / 2
	local pieces = { { w0, EXIT_GATE.z0 }, { EXIT_GATE.z1, CAR_IN.z0 }, { CAR_IN.z1, CAR_OUT.z0 }, { CAR_OUT.z1, w1 } }
	for k, pc in pieces do
		local p = walk
		if k > 1 then
			p = walk:Clone()
			for _, a in { "TravelCenterSize", "TravelCenterPosition" } do p:SetAttribute(a, nil) end
			p:SetAttribute("TravelCenterCut", true)
			p.Parent = walk.Parent
		end
		reshape(p, 567, 572, pc[1], pc[2], wc)
	end

	-- 4. the sidewalks carried across the driveways at sidewalk level: a level walk 3.5 wide, ramps
	-- for the vehicles either side; the truck crossings marked (people on foot have the right of way)
	local dw = WB.model(m, "Driveways")
	do -- the truck entrance (Gateway Drive): the ramp up from the road in the sidewalk's outer 1.5,
		-- down into the lot behind it (onto the mountable apron at its east end)
		local g = WB.model(dw, "TruckEntrance", { Crossing = "Gateway Drive sidewalk at the truck entrance" })
		R(g, "Sidewalk", GATE.x0, -456, GATE.x1, -452.5, 0, WALKY, L.walk)
		driveRamp(g, GATE.x0, -452.5, GATE.x1, -451, "N")
		driveRamp(g, GATE.x0, -459, ENTRY_APRON.x0, -456, "S")
		R(g, "RampBase", ENTRY_APRON.x0, -457.5, GATE.x1, -456, 0, APRON_Y, PAVERS)
		ramp(g, "DriveRamp", ENTRY_APRON.x0, -457.5, GATE.x1, -456, APRON_Y, WALKY, "S", L.walk)
		for x = GATE.x0 + 1, GATE.x1 - 2.5, 4 do R(g, "Stripe", x, -455.7, x + 2, -452.8, WALKY, WALKY + 0.03, PAINT) end
	end
	for _, d in { { CAR_IN, "the car entrance", false }, { CAR_OUT, "the car exit", false }, { EXIT_GATE, "the truck exit", true } } do
		local b, label, marked = d[1], d[2], d[3]
		local g = WB.model(dw, "Driveway", { Crossing = "Westbridge Loop sidewalk at " .. label })
		R(g, "Sidewalk", 567, b.z0, 570.5, b.z1, 0, WALKY, L.walk)
		driveRamp(g, 570.5, b.z0, 572, b.z1, "W")
		local lz1 = math.min(b.z1, b == EXIT_GATE and LANE_Z0 or b.z1) -- (behind the building the walk is already level)
		driveRamp(g, 565, b.z0, 567, lz1, "E")
		if marked then
			for z = b.z0 + 1, b.z1 - 2.5, 4 do R(g, "Stripe", 567.3, z, 570.2, z + 2, WALKY, WALKY + 0.03, PAINT) end
		end
	end

	-- 5. the paving: asphalt where trucks turn and cars drive, concrete in the lanes (a joint on every
	-- lane line), red-brown setts on the mountable apron
	local pv = WB.model(m, "Paving")
	R(pv, "Asphalt", APRON.x0, LANE_Z1, APRON.x1, -459, 0, Y, L.asphalt) -- the truck apron
	R(pv, "Asphalt", APRON.x1, -510, ENTRY_ISLAND.x0, -472, 0, Y, L.asphalt) -- the apron's flare
	R(pv, "Asphalt", APRON.x1, -472, ENTRY_APRON.x0, -459, 0, Y, L.asphalt)
	R(pv, "Asphalt", COURT.x0, COURT.z0, CW_CORNER.x, COURT.z1, 0, Y, L.asphalt) -- the exit court
	R(pv, "Asphalt", CW_CORNER.x, CW_CORNER.z, COURT.x1 - 2, COURT.z1, 0, Y, L.asphalt)
	R(pv, "Asphalt", COURT.x1 - 2, CW_CORNER.z, COURT.x1, EXIT_GATE.z0, 0, Y, L.asphalt)
	R(pv, "Concrete", APRON.x0, LANE_Z0, MEDIAN.x0, LANE_Z1, 0, Y, CONC) -- the parking lanes
	R(pv, "Concrete", MEDIAN.x1, LANE_Z0, LANES_X1, LANE_Z1, 0, Y, CONC) -- the diesel lanes
	for _, l in LANES do
		if l.kind == "park" and l.n > 1 then R(pv, "Joint", l.x0 - 0.08, LANE_Z0, l.x0 + 0.08, LANE_Z1, Y, Y + 0.012, JOINT) end
	end
	for z = LANE_Z0 + 21, LANE_Z1 - 4, 21 do R(pv, "Joint", APRON.x0, z - 0.08, LANES_X1, z + 0.08, Y, Y + 0.012, JOINT) end
	R(pv, "Asphalt", CAR_LOT.x0, CAR_LOT.z0, CAR_LOT.x1 - 2, CAR_LOT.z1, 0, Y, L.asphalt) -- the car side
	R(pv, "Asphalt", CAR_LOT.x1 - 2, CAR_IN.z1, CAR_LOT.x1, CAR_OUT.z0, 0, Y, L.asphalt)
	R(pv, "Asphalt", CAR_LOT.x1 - 2, CAR_LOT.z0, CAR_LOT.x1, CAR_IN.z0, 0, Y, L.asphalt)
	R(pv, "ForecourtSlab", CANOPY.x0, CANOPY.z0, CANOPY.x1, CANOPY.z1, Y, Y + 0.01, CONC) -- concrete under the pumps
	local ap = WB.model(pv, "MountableApron", { Note = "trailers' wheels only; cabs keep west of x 512" })
	R(ap, "Setts", ENTRY_APRON.x0, ENTRY_APRON.z0, ENTRY_APRON.x1, -457.5, 0, APRON_Y, PAVERS)
	R(ap, "Setts", GATE.x1, -457.5, ENTRY_APRON.x1, -456, 0, APRON_Y, PAVERS) -- (under the corner sidewalk's curved back edge)
	R(ap, "EdgeKerb", ENTRY_APRON.x0, ENTRY_APRON.z0, ENTRY_APRON.x0 + 0.5, -457.5, APRON_Y - 0.01, APRON_Y + 0.02, KERB)
	R(ap, "EdgeKerb", ENTRY_APRON.x0 + 0.5, ENTRY_APRON.z0, ENTRY_ISLAND.x0, ENTRY_APRON.z0 + 0.5, APRON_Y - 0.01, APRON_Y + 0.02, KERB)

	-- 6. walks (0.8, as the sidewalks): the drivers' walk from the lanes, round the building to the
	-- store's porch and the Loop's sidewalk; a curb ramp down to the lanes' walkway
	local wk = WB.model(m, "Walks")
	R(wk, "DriversWalk", DRIVERS_WALK.x0, DRIVERS_WALK.z0, DRIVERS_WALK.x1, DRIVERS_WALK.z1, 0, WALKY, L.walk)
	R(wk, "Walk", DRIVERS_WALK.x1, BUILDING.z0, BUILDING.x0, BUILDING.z1, 0, WALKY, L.walk)
	R(wk, "ServiceWalk", DRIVERS_WALK.x1, LANE_Z0, CAR_LOT.x1, BUILDING.z0, 0, WALKY, L.walk)
	R(wk, "Walk", BUILDING.x1, BUILDING.z0, CAR_LOT.x1, BUILDING.z1, 0, WALKY, L.walk)
	R(wk, "RampBase", DRIVERS_WALK.x0 + 0.5, LANE_Z1, KERB_STRIP.x0, LANE_Z1 + 2.5, 0, Y, L.walk)
	ramp(wk, "CurbRamp", DRIVERS_WALK.x0 + 0.5, LANE_Z1, KERB_STRIP.x0, LANE_Z1 + 2.5, Y, WALKY, "N", L.walk)
	-- the accessible space's aisle: a curb ramp up onto the store's porch
	R(wk, "RampBase", 542.5, STALL_Z[1], 547.5, STALL_Z[1] + 2.5, 0, Y, L.walk)
	ramp(wk, "CurbRamp", 542.5, STALL_Z[1], 547.5, STALL_Z[1] + 2.5, Y, WALKY, "N", L.walk)

	-- 7. kerbs and planting: the median between the parking and diesel lanes (the first pump island
	-- in it), the planted kerb between trucks and cars, the lawn along the car exit, the entrance
	-- island, the corner, the hedge beside the neighbours, the stone wall on Commerce Way
	local pl = WB.model(m, "Planting")
	local r = Random.new(712)
	R(pl, "Median", MEDIAN.x0, MEDIAN.z0, MEDIAN.x1, ISLANDS[1].z0, 0, 0.5, KERB)
	R(pl, "Median", MEDIAN.x0, ISLANDS[1].z1, MEDIAN.x1, MEDIAN.z1, 0, 0.5, KERB)
	for _, z in { MEDIAN.z0, MEDIAN.z1 - 0.6 } do R(pl, "MedianNose", MEDIAN.x0, z, MEDIAN.x1, z + 0.6, 0.5, 0.53, YPAINT) end
	local ks = planter(pl, "KerbStrip", KERB_STRIP.x0, KERB_STRIP.z0, KERB_STRIP.x1, KERB_STRIP.z1)
	for z = KERB_STRIP.z0 + 4, KERB_STRIP.z1 - 3, 7 do
		Scene.place(ks, r:NextNumber() < 0.5 and "Boxwood" or "ParkGrassLow", CFrame.new(511, PLANT_Y, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.8, 1.0))
	end
	R(pl, "Lawn", CAR_LOT.x0, CAR_LOT.z1, CAR_LOT.x1, -510, 0, 0.1, L.lawn)
	for x = 516, 563, 6 do grass(pl, r, x + r:NextNumber(-1, 1), -512, 0.1) end
	local isl = planter(pl, "EntranceIsland", ENTRY_ISLAND.x0, ENTRY_ISLAND.z0, ENTRY_ISLAND.x1, ENTRY_ISLAND.z1)
	for _, q in { { 525, -506 }, { 529, -500 }, { 525, -494 }, { 528, -488 }, { 525, -482 }, { 533, -505 }, { 537, -497 }, { 536, -488 }, { 530, -479 } } do grass(isl, r, q[1], q[2], PLANT_Y) end
	boulder(isl, r, 534.5, -492, 2.2, PLANT_Y)
	boulder(isl, r, 526.5, -476.5, 1.6, PLANT_Y)
	-- the corner: lawn inside the corner sidewalk's curve (radius 35 round (532, -491)), meadow
	-- grasses, boulders and two pines kept back from drivers' view of the crossing and the Loop
	local cn = {}
	table.insert(cn, V(540, 0, -510))
	table.insert(cn, V(567, 0, -510))
	table.insert(cn, V(567, 0, -491))
	local tEnd = math.acos((540 - CORNER_C.X) / CORNER_R)
	for i = 1, 12 do
		local t = tEnd * i / 12
		table.insert(cn, V(CORNER_C.X + CORNER_R * math.cos(t), 0, CORNER_C.Z + CORNER_R * math.sin(t)))
	end
	local corner = flat(pl, "Corner", cn, 0, 0.1, L.lawn)
	R(corner, "Lawn", ENTRY_APRON.x1, ENTRY_APRON.z0, ENTRY_ISLAND.x1, -456.5, 0, 0.1, L.lawn)
	for _, q in { { 543, -507 }, { 547, -503 }, { 552, -507 }, { 557, -504 }, { 562, -507 }, { 564, -500 }, { 544, -494 }, { 560, -493 }, { 565, -495 }, { 544, -472 }, { 548, -466 }, { 555, -470 }, { 545, -462 } } do grass(corner, r, q[1], q[2]) end
	boulder(corner, r, 556, -494, 2.6)
	boulder(corner, r, 545.5, -499, 1.8)
	boulder(corner, r, 559.5, -478.5, 1.5)
	WB.tree(corner, "StorePine", 548, -497, 0.9, 7101)
	WB.tree(corner, "StorePine", 562, -483, 0.8, 7102)
	-- the buffer beside the neighbouring lots: a lawn strip and a clipped hedge (low: nothing that a
	-- trailer in parking lane 1 or turning on the apron could brush)
	R(pl, "Lawn", BUFFER.x0, BUFFER.z0, BUFFER.x1, BUFFER.z1, 0, 0.1, L.lawn)
	WB.hedge(pl, V(363.5, 0, BUFFER.z0 + 3), V(363.5, 0, BUFFER.z1 - 3), 7103, 0.1)
	-- the stone wall along Commerce Way (fieldstone, a slate cap), lawn either side of it
	local sw = WB.model(pl, "StoneWall")
	R(sw, "Lawn", COURT.x0, -749, CW_CORNER.x, COURT.z0, 0, 0.1, L.lawn)
	R(sw, "Wall", COURT.x0 + 1, WALL_Z[1], CW_CORNER.x - 1, WALL_Z[2], 0, 2.4, STONE)
	R(sw, "Cap", COURT.x0 + 0.8, WALL_Z[1] - 0.15, CW_CORNER.x - 0.8, WALL_Z[2] + 0.15, 2.4, 2.7, CAPSTONE)
	-- the Commerce Way corner (rounded 2026-12-18): lawn inside the curved walk, grasses and a
	-- boulder kept to its west side, clear of drivers' view of the crossing and the truck exit
	local cc = { V(CW_CORNER.x, 0, CW_CORNER.z) }
	for i = 0, 12 do
		local t = -math.pi / 2 + (math.pi / 2) * i / 12
		table.insert(cc, V(CW_CORNER.x + CW_CORNER.r * math.cos(t), 0, CW_CORNER.z + CW_CORNER.r * math.sin(t)))
	end
	local cwc = flat(pl, "CommerceCorner", cc, 0, 0.1, L.lawn)
	local rc = Random.new(7104) -- (its own seed: the planting after it keeps its look)
	for _, q in { { 554, -746 }, { 557.5, -744 }, { 554.5, -742 }, { 556.5, -739.5 }, { 553.5, -737.5 } } do grass(cwc, rc, q[1], q[2]) end
	boulder(cwc, rc, 559.5, -741, 1.8)

	-- 8. markings: lane lines and numbers, the walkway along the lane mouths, TRUCKS ONLY and the
	-- arrows on the apron, EXIT in the court; the car side's spaces (the accessible one in front of
	-- the door), arrows one way through the pumps
	local mk = WB.model(m, "Markings")
	for _, l in LANES do
		if l.kind == "park" then paint(mk, V(l.x0, 0, LANE_Z0 + 1), V(l.x0, 0, LANE_Z1), 0.4) end
	end
	local items = {}
	for _, l in LANES do table.insert(items, { at = V(l.x, 0, LANE_Z1 + 7), w = 7, h = 4.2, text = l.name }) end -- (on the apron, read on the way in)
	floorWords(mk, V(0, 0, -1), items)
	local ww = WB.model(mk, "Walkway", { Route = "From the truck lanes to the drivers' door" })
	R(ww, "Walkway", APRON.x0 + 2, LANE_Z1 + 0.3, DRIVERS_WALK.x0 + 1, LANE_Z1 + 2.9, Y, Y + 0.03, WALKWAY)
	for _, z in { LANE_Z1 + 0.3, LANE_Z1 + 2.6 } do R(ww, "WalkwayEdge", APRON.x0 + 2, z, DRIVERS_WALK.x0 + 1, z + 0.3, Y, Y + 0.035, PAINT) end
	floorWords(mk, V(0, 0, -1), { { at = V(430, 0, -490), w = 34, h = 6, text = "TRUCKS ONLY" } })
	for _, x in { 400, 470 } do arrow(mk, V(x, 0, -505), V(0, 0, -1), PAINT, Y, 12) end
	arrow(mk, V(520, 0, -705), V(1, 0, 0), PAINT, Y, 12)
	floorWords(mk, V(1, 0, 0), { { at = V(545, 0, -705), w = 14, h = 4.5, text = "EXIT" } })
	local st = WB.model(mk, "StoreSpaces")
	for _, x in STALL_X do
		if x ~= 542.5 and x ~= 547.5 then paint(st, V(x, 0, STALL_Z[1]), V(x, 0, STALL_Z[2] - 0.3), 0.35) end
	end
	paint(st, V(542.5, 0, STALL_Z[1]), V(542.5, 0, STALL_Z[2] - 0.3), 0.35, BLUE)
	paint(st, V(547.5, 0, STALL_Z[1]), V(547.5, 0, STALL_Z[2] - 0.3), 0.35, BLUE)
	for z = STALL_Z[1] + 2, STALL_Z[2] - 2, 3 do paint(st, V(542.6, 0, z), V(547.4, 0, z + 2.6), 0.3, BLUE) end -- the aisle hatched
	for k = 1, #STALL_X - 1 do
		local x0, x1 = STALL_X[k], STALL_X[k + 1]
		if x0 ~= 542.5 then R(st, "WheelStop", (x0 + x1) / 2 - 2.6, -598.2, (x0 + x1) / 2 + 2.6, -597.6, Y, Y + 0.45, KERB) end
	end
	local acc = WB.model(st, "AccessibleSpace")
	R(acc, "Blue", 533.7, -596, 542.3, -583, Y, Y + 0.02, BLUE)
	do -- the white wheelchair symbol (Commerce Park's), its top away from a driver pulling in
		local s, up, right = 1.2, V(0, 0, -1), V(1, 0, 0)
		local function at(u, v) return V(538, 0, -589.5) + up * (u * s) + right * (v * s) end
		WB.disc(acc, "Wheel", at(-0.9, -0.1), 1.75 * s, Y, Y + 0.04, PAINT)
		WB.disc(acc, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y, Y + 0.06, BLUE)
		WB.disc(acc, "Head", at(2.6, -0.5), 0.5 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, Y, Y + 0.08, PAINT)
		WB.strip(acc, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, Y, Y + 0.08, PAINT)
	end
	for _, x in { 521.5, 539.5, 557.5 } do arrow(mk, V(x, 0, -566), V(0, 0, 1), PAINT, Y, 9) end -- one way through the pumps
	arrow(mk, V(548, 0, -522), V(1, 0, 0), PAINT, Y, 10)
	arrow(mk, V(560, 0, -573), V(-1, 0, 0), PAINT, Y, 9)

	print(string.format("[TravelCenter] Site: built; Gateway Drive's sidewalk and bike lane trimmed, the Loop's sidewalk cut at %d driveways", 3))
	return m
end

----------------------------------------------------------------------------------------------------
-- Fuel: the diesel canopy over lanes D1 and D2 (17 clear) with its three pump islands; the car
-- canopy (fascia 14.5 to 16.8) over two islands of two pumps each. Stone-based timber columns, a
-- forest green deck with a yellow band, glowing panels underneath (2 lights each canopy).
----------------------------------------------------------------------------------------------------
local ISLAND_Y = 0.8 -- the pump islands' top
local GREEN = { color = GREEN_C, finish = Build.Finish.Metal }
local SOFFIT = { color = rgb(226, 226, 220), finish = Build.Finish.Metal }
local TIMBER = { color = TIMBER_C, finish = Build.Finish.Wood }
local YMETAL = { color = YELLOW_C, finish = Build.Finish.Metal }
local DARK = { color = rgb(46, 50, 54), finish = Build.Finish.Metal }
local DISP = { color = rgb(184, 188, 192), finish = Build.Finish.Metal } -- brushed steel
local BEZEL = { color = rgb(36, 40, 44), finish = Build.Finish.Metal }
local SCREEN = { color = rgb(24, 28, 34), finish = Build.Finish.Glass }
local HOSE = { color = rgb(24, 24, 26), finish = { material = Enum.Material.SmoothPlastic }, collide = false }
local DEF_BLUE = { color = rgb(36, 96, 170), finish = Build.Finish.Metal }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local FACE = { N = Enum.NormalId.Front, S = Enum.NormalId.Back, E = Enum.NormalId.Right, W = Enum.NormalId.Left }
local NOZZLE = { car = rgb(46, 140, 84), diesel = rgb(242, 194, 48), def = rgb(36, 96, 170) }

local function lamp(part, face, brightness, range)
	LIGHTS += 1
	return K.light(part, face, brightness, range)
end

-- A rod from a to b, square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- (gameplay-ready) a workstation names itself for the jobs to come
local function station(inst, kind, n, area, extra)
	if not inst then return nil end
	inst:SetAttribute("Station", kind)
	if n then inst:SetAttribute("StationNumber", n) end
	inst:SetAttribute("Area", area)
	for k, v in extra or {} do inst:SetAttribute(k, v) end
	return inst
end

-- A raised pump island (along Z): concrete, yellow edges and noses, a bollard at each end.
local function island(parent, b, name)
	local m = WB.model(parent, name or "PumpIsland")
	local cx = (b.x0 + b.x1) / 2
	R(m, "Island", b.x0, b.z0, b.x1, b.z1, 0, ISLAND_Y, KERB)
	for _, x in { b.x0, b.x1 - 0.25 } do R(m, "Edge", x, b.z0, x + 0.25, b.z1, ISLAND_Y - 0.3, ISLAND_Y + 0.02, YPAINT) end
	for _, z in { b.z0, b.z1 - 0.6 } do R(m, "Nose", b.x0, z, b.x1, z + 0.6, 0, ISLAND_Y + 0.02, YPAINT) end
	K.bollard(m, cx, b.z0 + 1.2, ISLAND_Y)
	K.bollard(m, cx, b.z1 - 1.2, ISLAND_Y)
	return m
end

-- A fuel dispenser on an island along Z, centred (x, zc), with a face to each side (east and west):
-- kind "car" (three grades), "diesel" (high flow) or "def" (diesel exhaust fluid).
local function dispenser(parent, x, zc, kind, n, area)
	local m = WB.model(parent, kind == "def" and "DEFDispenser" or "Dispenser", { Fuel = kind })
	local len, w, h = 3.2, 1.8, 6.6
	if kind == "def" then len, w, h = 1.6, 1.2, 5.2 end
	local y = ISLAND_Y
	local z0, z1 = zc - len / 2, zc + len / 2
	R(m, "Plinth", x - w / 2 - 0.15, z0 - 0.15, x + w / 2 + 0.15, z1 + 0.15, y, y + 0.35, KERB)
	R(m, "Body", x - w / 2, z0, x + w / 2, z1, y + 0.35, y + h - 1.4, DISP)
	local head = R(m, "Header", x - w / 2 - 0.05, z0 - 0.05, x + w / 2 + 0.05, z1 + 0.05, y + h - 1.4, y + h, kind == "def" and DEF_BLUE or GREEN)
	R(m, "HeaderBand", x - w / 2 - 0.08, z0 - 0.08, x + w / 2 + 0.08, z1 + 0.08, y + h - 1.4, y + h - 1.15, YMETAL)
	local label = ({ car = "FUEL", diesel = "DIESEL", def = "DEF" })[kind]
	for _, s in { -1, 1 } do
		local f = s > 0 and FACE.E or FACE.W
		local fx = x + s * w / 2
		words(head, f, { { label, kind == "def" and WHITE_T or YELLOW_C, 0.18, 0.86 } }, 40, BRAND)
		if kind ~= "def" then
			R(m, "Bezel", fx, z0 + 0.15, fx + s * 0.06, z1 - 0.15, y + 2.45, y + h - 1.55, BEZEL)
			local fo = fx + s * 0.06 -- (the bezel's face)
			local d = R(m, "Display", fo, zc - 0.9, fo + s * 0.04, zc + 0.9, y + 3.5, y + 4.7, SCREEN)
			words(d, f, { { "--.--", rgb(120, 230, 140), 0.1, 0.55 }, { kind == "diesel" and "GALLONS" or "SALE", rgb(170, 176, 182), 0.6, 0.9 } }, 60)
			local g = R(m, "Grades", fo, zc - 1.25, fo + s * 0.04, zc + 1.25, y + 2.65, y + 3.3, { color = rgb(78, 84, 90), finish = Build.Finish.Metal })
			words(g, f, { { kind == "diesel" and "ULTRA LOW SULFUR DIESEL" or "UNLEADED · PREMIUM · DIESEL", WHITE_T, 0.15, 0.85 } }, 60)
		end
		-- the nozzle in its holster, the hose hanging in a loop below it
		local hz = z1 - 0.45
		R(m, "Holster", fx, hz - 0.3, fx + s * 0.3, hz + 0.3, y + 2.0, y + 2.6, DARK)
		R(m, "Nozzle", fx + s * 0.08, hz - 0.18, fx + s * 0.42, hz + 0.18, y + 1.7, y + 2.3, { color = NOZZLE[kind], finish = Build.Finish.Metal, collide = false })
		local top = V(fx + s * 0.12, y + h - 1.7, z0 + 0.35)
		local low = V(fx + s * 0.35, y + 0.9, (z0 + hz) / 2)
		rod(m, "Hose", top, low, 0.16, HOSE)
		rod(m, "Hose", low, V(fx + s * 0.3, y + 1.8, hz), 0.16, HOSE)
	end
	station(m, "FuelPump", n, area)
	return m
end

-- A canopy column on an island: a fieldstone base, a timber post to the deck.
local function column(parent, x, z, top)
	local m = WB.model(parent, "Column")
	local y = ISLAND_Y
	R(m, "StoneBase", x - 0.9, z - 0.9, x + 0.9, z + 0.9, y, y + 3.6, STONE)
	R(m, "BaseCap", x - 1.0, z - 1.0, x + 1.0, z + 1.0, y + 3.6, y + 3.85, CAPSTONE)
	R(m, "Post", x - 0.55, z - 0.55, x + 0.55, z + 0.55, y + 3.85, top, TIMBER)
	return m
end

-- A canopy deck over b, its underside at h, `thick` deep: a green fascia with a yellow band, a pale
-- soffit with glowing panels (`panels`: { x, z } centres, 6 x 1.4); a light on two of them.
local function deck(parent, b, h, thick, panels, lit)
	local m = WB.model(parent, "Deck")
	R(m, "Deck", b.x0, b.z0, b.x1, b.z1, h, h + thick, GREEN)
	R(m, "Band", b.x0 - 0.06, b.z0 - 0.06, b.x1 + 0.06, b.z1 + 0.06, h + 0.35, h + 0.75, YMETAL)
	R(m, "Soffit", b.x0 + 0.3, b.z0 + 0.3, b.x1 - 0.3, b.z1 - 0.3, h - 0.06, h, SOFFIT)
	for k, p in panels do
		local lens = R(m, "LightPanel", p[1] - 3, p[2] - 0.7, p[1] + 3, p[2] + 0.7, h - 0.14, h - 0.06, NEON)
		lens:AddTag("WestbridgeNightLight")
		if lit[k] then lamp(lens, Enum.NormalId.Bottom, 1.6, 34) end
	end
	return m
end

-- A fascia sign on the deck's `side` ("S" or "E"): rows of words on a panel just proud of it.
local function fascia(parent, b, h, thick, side, rows)
	local p
	if side == "S" then
		p = R(parent, "FasciaSign", b.x0 + 3, b.z1, b.x1 - 3, b.z1 + 0.1, h + 0.95, h + thick - 0.25, GREEN)
	else
		p = R(parent, "FasciaSign", b.x1, b.z0 + 3, b.x1 + 0.1, b.z1 - 3, h + 0.95, h + thick - 0.25, GREEN)
	end
	words(p, FACE[side], rows, 30, BRAND)
	return p
end

function TC.fuel()
	local m = section("Fuel")
	-- the diesel lanes: three islands (the first in the median), a dispenser by each rig's tanks
	-- and a DEF pump behind it, the canopy 17 clear
	local dz = WB.model(m, "DieselCanopy", { Clearance = 17 })
	local DH, DT = 17, 3.5
	for i, b in ISLANDS do
		local cx = (b.x0 + b.x1) / 2
		island(dz, b)
		dispenser(dz, cx, LANE_Z0 + 12, "diesel", i, "Diesel lanes")
		dispenser(dz, cx, LANE_Z0 + 17, "def", i, "Diesel lanes")
		column(dz, cx, LANE_Z0 + 7, DH)
		column(dz, cx, LANE_Z0 + 37, DH)
	end
	local dp = {}
	for _, x in { LANES[8].x, LANES[9].x } do
		for _, z in { LANE_Z0 + 10, LANE_Z0 + 24, LANE_Z0 + 38 } do table.insert(dp, { x, z }) end
	end
	deck(dz, DIESEL_CANOPY, DH, DT, dp, { [2] = true, [5] = true })
	fascia(dz, DIESEL_CANOPY, DH, DT, "S", { { "COMMERCIAL DIESEL", YELLOW_C, 0.12, 0.88 } })

	-- the car pumps: two islands, two dispensers on each (four pumps a side), one column each
	local cz = WB.model(m, "CarCanopy", { Clearance = 14.5 })
	local CH, CT = 14.5, 2.3
	for i, b in CAR_ISLANDS do
		local cx = (b.x0 + b.x1) / 2
		island(cz, b)
		dispenser(cz, cx, b.z0 + 4, "car", i * 2 - 1, "Car fuel")
		dispenser(cz, cx, b.z1 - 4, "car", i * 2, "Car fuel")
		column(cz, cx, (b.z0 + b.z1) / 2, CH)
	end
	local cp = {}
	for _, x in { 521.5, 539.5, 557.5 } do
		for _, z in { -549, -537 } do table.insert(cp, { x, z }) end
	end
	deck(cz, CANOPY, CH, CT, cp, { [3] = true, [4] = true })
	fascia(cz, CANOPY, CH, CT, "S", { { "WESTBRIDGE TRAVEL CENTER", WHITE_T, 0.1, 0.9 } })
	fascia(cz, CANOPY, CH, CT, "E", { { "WESTBRIDGE TRAVEL CENTER", WHITE_T, 0.1, 0.9 } })
	print(string.format("[TravelCenter] Fuel: %d diesel and %d DEF pumps, %d car pumps", #ISLANDS, #ISLANDS, 2 * #CAR_ISLANDS))
	return m
end

----------------------------------------------------------------------------------------------------
-- Store: the lodge (x 514..565, z -654..-605) under one green gable roof (the ridge north-south at
-- x 539.5), its tall timber porch along the front (z -605..-600) with a small entrance gable over
-- the doors; fieldstone to 4 above the floor, horizontal timber boarding to the eaves; the store's
-- windows, the drivers' door on the truck side, the stock room's back door; the store open to the
-- roof (timber trusses), the back rooms under a ceiling (Interior fits them out).
----------------------------------------------------------------------------------------------------
local FLOOR, BASE, EAVE, RIDGE, CEIL = WALKY, 4.8, 16.8, 25.8, 11.8
local RIDGE_X = (BUILDING.x0 + BUILDING.x1) / 2 -- 539.5
local HALF = (BUILDING.x1 - BUILDING.x0) / 2 -- 25.5
local BACK = -629 -- the wall between the store and the back rooms
local RZ0, RZ1 = BUILDING.z0 - 1, BUILDING.z1 + 0.5 -- the roof's ends (over the porch at the front)
local SIDING = { color = TIMBER_C, finish = Build.Finish.Siding } -- horizontal timber boarding
local GABLEW = { color = rgb(150, 116, 80), finish = Build.Finish.Hardwood } -- the gables' boards
local TIMBERD = { color = rgb(112, 84, 56), finish = Build.Finish.Wood } -- posts, beams, trusses
local LININGW = { color = rgb(214, 186, 146), finish = Build.Finish.Hardwood } -- timber lining inside
local LINING = { color = rgb(240, 236, 228), finish = Build.Finish.Plaster }
local ROOF = { color = GREEN_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local GLASS = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(150, 178, 194), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local FROST = { color = rgb(226, 232, 236), finish = Build.Finish.Glass, transparency = 0.2, reflectance = 0.05 }
local FRAME = { color = GREEN_C, finish = Build.Finish.Metal } -- window and door frames
local FLAGS = { color = rgb(186, 176, 160), finish = { material = Enum.Material.Pavement } } -- the porch's stone
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal, collide = false }
local OAK = { color = rgb(170, 128, 84), finish = Build.Finish.Wood }
local MAT = { color = rgb(48, 50, 52), finish = { material = Enum.Material.Fabric }, collide = false }
local STOREFLOOR = { color = rgb(196, 190, 180), finish = { material = Enum.Material.Concrete }, reflectance = 0.05 }
local FS = { runsX = true, t = PORCH_Z, out = 1 } -- the front (the porch)
local FN = { runsX = true, t = BUILDING.z0, out = -1 } -- the back (the service walk)
local FW = { runsX = false, t = BUILDING.x0, out = -1 } -- the truck side
local FE = { runsX = false, t = BUILDING.x1, out = 1 } -- the Loop side

local ENTRY = { 536.5, 542.5, 9.6, 12.6 } -- the front doors: x0, x1, the doors' top, the transom's top
local DRIVERS = { -644, -640, 9.6 } -- the drivers' door (west wall, in line with the corridor): z0, z1, top
local BACKDOOR = { 558, 562, 9.6 } -- the stock room's door (north wall): x0, x1, top
local SHOWER_X = { 536, 542, 548, 554 } -- the three shower rooms' walls (the lounge's east wall first)
-- the back wall's doorways: the lounge, the men's, the women's, the office
local DOORWAYS = { { 518, 523, FLOOR, 9.6 }, { 537.5, 541, FLOOR, 8.8 }, { 550, 553.5, FLOOR, 8.8 }, { 558, 561.5, FLOOR, 8.8 } }
local HOLES = {
	S = { { ENTRY[1], ENTRY[2], FLOOR, ENTRY[4] }, { 516.5, 534, BASE, 12.6 }, { 545, 562.5, BASE, 12.6 } },
	N = { { BACKDOOR[1], BACKDOOR[2], FLOOR, BACKDOOR[3] } },
	W = { { DRIVERS[1], DRIVERS[2], FLOOR, DRIVERS[3] }, { -652, -647, BASE, 10.8 }, { -637, -631, BASE, 10.8 }, { -627, -609, BASE, 12.6 } },
	E = { { -638, -632, BASE + 0.5, 10.8 }, { -627, -609, 9.4, 12.6 } }, -- (high windows over the coolers)
}
local WIN = {
	S = { { 516.5, 534, BASE, 12.6, 4 }, { 545, 562.5, BASE, 12.6, 4 } },
	W = { { -652, -647, BASE, 10.8, 1 }, { -637, -631, BASE, 10.8, 1 }, { -627, -609, BASE, 12.6, 4 } },
	E = { { -638, -632, BASE + 0.5, 10.8, 1 }, { -627, -609, 9.4, 12.6, 4 } },
}
for k = 1, #SHOWER_X - 1 do -- the showers' small frosted windows, high in the north wall
	local x = (SHOWER_X[k] + SHOWER_X[k + 1]) / 2
	table.insert(HOLES.N, { x - 0.8, x + 0.8, 8.8, 10.8 })
end

-- the roof's top surface at x
local function roofY(x)
	return EAVE + 0.45 + (HALF - math.abs(x - RIDGE_X)) * (RIDGE - EAVE - 0.45) / HALF
end

-- A slab sloping across X (a roof plane): its top on the line from (xa, ya) to (xb, yb), z0..z1 long.
local function slabX(parent, name, z0, z1, xa, ya, xb, yb, thick, look)
	local zc = (z0 + z1) / 2
	local a, b = V(xa, ya, zc), V(xb, yb, zc)
	return Build.part(parent, name, V(z1 - z0, thick, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -thick / 2, 0), look)
end

-- Glazing in a wall opening on face f: the pane set back, a green frame, `bars` mullions, a stone
-- sill; tall windows get a transom bar.
local function glazing(parent, f, a0, a1, y0, y1, bars, glass)
	K.onFace(parent, f, "Glass", a0, a1, y0, y1, -0.55, -0.45, glass or GLASS)
	K.onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.75, -0.2, FRAME)
	K.onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.75, -0.2, FRAME)
	K.onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.75, -0.2, FRAME)
	K.onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.2, y0 + 0.1, -0.75, 0.25, CAPSTONE)
	for k = 1, bars or 0 do
		local a = a0 + (a1 - a0) * k / (bars + 1)
		K.onFace(parent, f, "Mullion", a - 0.12, a + 0.12, y0, y1, -0.7, -0.25, FRAME)
	end
	if y1 - y0 > 6 then K.onFace(parent, f, "TransomBar", a0, a1, y1 - 2.9, y1 - 2.65, -0.7, -0.25, FRAME) end
end

-- Glass doors (walk-through leaves) in an opening on face f: frame, header, transom glass above.
local function glassDoors(parent, f, a0, a1, top, transom)
	local m = WB.model(parent, "GlassDoors")
	K.onFace(m, f, "Frame", a0, a0 + 0.35, FLOOR, transom or top, -0.75, -0.2, FRAME)
	K.onFace(m, f, "Frame", a1 - 0.35, a1, FLOOR, transom or top, -0.75, -0.2, FRAME)
	K.onFace(m, f, "Header", a0, a1, top - 0.25, top + 0.15, -0.75, -0.2, FRAME)
	if transom then
		K.onFace(m, f, "Frame", a0, a1, transom - 0.3, transom, -0.75, -0.2, FRAME)
		K.onFace(m, f, "Transom", a0, a1, top + 0.15, transom - 0.3, -0.55, -0.45, GLASS)
	end
	local mid = (a0 + a1) / 2
	K.onFace(m, f, "Leaf", a0 + 0.35, mid - 0.04, FLOOR, top - 0.25, -0.5, -0.45, LEAF)
	K.onFace(m, f, "Leaf", mid + 0.04, a1 - 0.35, FLOOR, top - 0.25, -0.5, -0.45, LEAF)
	for _, s in { -1, 1 } do K.onFace(m, f, "Handle", mid + s * 0.35 - 0.06, mid + s * 0.35 + 0.06, FLOOR + 3, FLOOR + 5.4, -0.45, -0.3, STEEL) end
	K.onFace(m, f, "Mat", a0 - 0.4, a1 + 0.4, FLOOR, FLOOR + 0.04, 0, 3, MAT)
	return m
end

-- A working door (DoorService swings it: a Hinge and a Slab) in a wall along X at z = `at`
-- (alongX) or along Z at x = `at`, across a0..a1, hinged at a0; it opens towards -z (along X) or +x
-- (along Z).
local function door(parent, alongX, a0, a1, at, y0, y1, look, name)
	local d = Build.model(parent, name or "Door", { OpenAngle = 95 })
	d:AddTag("Door")
	local function bx(n, b0, b1, t0, t1, c0, c1, lk)
		if alongX then return R(d, n, b0, at + t0, b1, at + t1, c0, c1, lk) end
		return R(d, n, at + t0, b0, at + t1, b1, c0, c1, lk)
	end
	local hinge = bx("Hinge", a0 + 0.03, a0 + 0.13, -0.05, 0.05, y0 + 0.05, y1 - 0.1, GHOST)
	local slab = bx("Slab", a0 + 0.08, a1 - 0.06, -0.08, 0.08, y0 + 0.05, y1 - 0.08, look)
	local parts = { slab }
	for _, s in { -1, 1 } do table.insert(parts, bx("Lever", a1 - 0.9, a1 - 0.3, s * 0.08, s * 0.2, y0 + 3.3, y0 + 3.45, STEEL)) end
	d.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	return d
end

function TC.store()
	local m = section("Store")
	local b = BUILDING
	-- the floor: a slab, the porch's flagstones, the store's polished floor (Interior lays the rest)
	local fl = WB.model(m, "Floor")
	R(fl, "Slab", b.x0, b.z0, b.x1, b.z1, 0, FLOOR - 0.05, KERB)
	R(fl, "Porch", b.x0, PORCH_Z, b.x1, b.z1, FLOOR - 0.05, FLOOR, FLAGS)
	R(fl, "Store", b.x0 + 1, BACK, b.x1 - 1, PORCH_Z - 1, FLOOR - 0.05, FLOOR, STOREFLOOR)
	for _, d in { { ENTRY[1], ENTRY[2], true }, { DRIVERS[1], DRIVERS[2], false }, { BACKDOOR[1], BACKDOOR[2], true } } do
		if d[3] then
			local z = d[1] == ENTRY[1] and PORCH_Z - 1 or b.z0
			R(fl, "Threshold", d[1], z, d[2], z + 1, FLOOR - 0.05, FLOOR, STEEL)
		else
			R(fl, "Threshold", b.x0, d[1], b.x0 + 1, d[2], FLOOR - 0.05, FLOOR, STEEL)
		end
	end

	-- walls: fieldstone to 4 above the floor, timber boarding to the eaves (outside 0.7), a timber
	-- lining inside (0.3); a stone cap on the base, a timber eaves board
	local wl = WB.model(m, "Walls")
	local SPEC = { -- face, runs along X, a0, a1, outside t0..t1, lining t0..t1, holes
		{ FS, true, b.x0, b.x1, PORCH_Z - 0.7, PORCH_Z, PORCH_Z - 1, PORCH_Z - 0.7, HOLES.S },
		{ FN, true, b.x0, b.x1, b.z0, b.z0 + 0.7, b.z0 + 0.7, b.z0 + 1, HOLES.N },
		{ FW, false, b.z0 + 0.7, PORCH_Z - 0.7, b.x0, b.x0 + 0.7, b.x0 + 0.7, b.x0 + 1, HOLES.W },
		{ FE, false, b.z0 + 0.7, PORCH_Z - 0.7, b.x1 - 0.7, b.x1, b.x1 - 1, b.x1 - 0.7, HOLES.E },
	}
	for _, s in SPEC do
		local f, alongX, a0, a1, holes = s[1], s[2], s[3], s[4], s[9]
		K.wall(wl, "Stone", alongX, a0, a1, s[5], s[6], 0, BASE, holes, STONE)
		K.wall(wl, "Boards", alongX, a0, a1, s[5], s[6], BASE, EAVE, holes, SIDING)
		local l0, l1 = a0, a1
		if alongX then l0, l1 = b.x0 + 0.7, b.x1 - 0.7 else l0, l1 = b.z0 + 1, PORCH_Z - 1 end
		K.wall(wl, "Lining", alongX, l0, l1, s[7], s[8], FLOOR, EAVE, holes, LININGW)
		local c0, c1 = a0, a1
		if not alongX then c0, c1 = b.z0, PORCH_Z end
		for _, p in K.runs(c0, c1, holes, BASE) do K.onFace(wl, f, "StoneCap", p[1], p[2], BASE - 0.1, BASE + 0.15, 0, 0.18, CAPSTONE) end
		K.onFace(wl, f, "EavesBoard", c0 - 0.2, c1 + 0.2, EAVE - 0.7, EAVE, 0, 0.2, TIMBERD)
	end
	-- the gables: the back (north), the front wall's above the eaves, the porch's timber gable at
	-- the front; the wall between the store and the back rooms (to the roof, timber on the store side)
	WB.triangle(wl, "Gable", V(b.x0, EAVE, b.z0 + 0.35), V(b.x1, EAVE, b.z0 + 0.35), V(RIDGE_X, RIDGE - 0.5, b.z0 + 0.35), 0.7, SIDING)
	WB.triangle(wl, "Gable", V(b.x0, EAVE, PORCH_Z - 0.35), V(b.x1, EAVE, PORCH_Z - 0.35), V(RIDGE_X, RIDGE - 0.5, PORCH_Z - 0.35), 0.7, SIDING)
	WB.triangle(wl, "FrontGable", V(b.x0, EAVE, b.z1 - 0.4), V(b.x1, EAVE, b.z1 - 0.4), V(RIDGE_X, RIDGE - 0.5, b.z1 - 0.4), 0.8, GABLEW)
	K.wall(wl, "BackWall", true, b.x0 + 1, b.x1 - 1, BACK - 0.25, BACK + 0.25, FLOOR, EAVE, DOORWAYS, LININGW)
	WB.triangle(wl, "BackWall", V(b.x0 + 1, EAVE, BACK), V(b.x1 - 1, EAVE, BACK), V(RIDGE_X, RIDGE - 0.9, BACK), 0.5, LININGW)
	-- the back rooms' ceiling
	R(wl, "Ceiling", b.x0 + 1, b.z0 + 1, b.x1 - 1, BACK - 0.25, CEIL, CEIL + 0.2, LINING)

	-- windows and doors
	local wn = WB.model(m, "Windows")
	for k, f in { S = FS, W = FW, E = FE } do
		for _, w in WIN[k] do glazing(wn, f, w[1], w[2], w[3], w[4], w[5]) end
	end
	for k = 1, #SHOWER_X - 1 do
		local x = (SHOWER_X[k] + SHOWER_X[k + 1]) / 2
		glazing(wn, FN, x - 0.8, x + 0.8, 8.8, 10.8, 0, FROST)
	end
	glassDoors(wn, FS, ENTRY[1], ENTRY[2], ENTRY[3], ENTRY[4])
	-- Wave A (Level 11): the store sweep's entrance, just inside the front doors, facing out (the
	-- WorkEntrance tag Gameplay's route guide leads to first; an empty model, nothing visible)
	WB.workEntrance(wn, V((ENTRY[1] + ENTRY[2]) / 2, FLOOR, PORCH_Z - 0.5), V(0, 0, 1), "Westbridge Travel Center", "front doors")
	glassDoors(wn, FW, DRIVERS[1], DRIVERS[2], DRIVERS[3])
	door(wn, true, BACKDOOR[1], BACKDOOR[2], b.z0 + 0.5, FLOOR, BACKDOOR[3], { color = rgb(92, 100, 94), finish = Build.Finish.Metal }, "BackDoor")
	local staff = R(wn, "StaffSign", BACKDOOR[2] + 0.4, b.z0 - 0.05, BACKDOOR[2] + 2.4, b.z0, 6.0, 7.0, { color = rgb(250, 250, 246) })
	words(staff, FACE.N, { { "STAFF ONLY", rgb(40, 44, 48), 0.1, 0.9 } }, 60)

	-- the roof: green standing seam on a timber lining, a ridge cap, green barge boards, gutters;
	-- three timber trusses over the store
	local rf = WB.model(m, "Roof")
	for _, s in { -1, 1 } do
		local xe = RIDGE_X + s * (HALF + 1)
		slabX(rf, "Roof", RZ0, RZ1, xe, roofY(xe), RIDGE_X, RIDGE, 0.45, ROOF)
		local xi = RIDGE_X + s * (HALF - 1)
		slabX(rf, "Lining", b.z0 + 1, b.z1, xi, roofY(xi) - 0.45, RIDGE_X, RIDGE - 0.45, 0.12, LININGW)
		for _, z in { RZ0 + 0.15, RZ1 - 0.15 } do
			slabX(rf, "BargeBoard", z - 0.15, z + 0.15, xe, roofY(xe) + 0.25, RIDGE_X, RIDGE + 0.25, 1.0, GREEN)
		end
		R(rf, "Gutter", xe - s * 0.1, RZ0, xe + s * 0.45, RZ1, roofY(xe) - 0.6, roofY(xe), GREEN)
	end
	R(rf, "RidgeCap", RIDGE_X - 0.9, RZ0, RIDGE_X + 0.9, RZ1, RIDGE - 0.45, RIDGE + 0.2, GREEN)
	for _, z in { -624, -616.5, -609 } do
		R(rf, "TieBeam", b.x0 + 1, z - 0.4, b.x1 - 1, z + 0.4, EAVE - 1.0, EAVE - 0.2, TIMBERD)
		R(rf, "KingPost", RIDGE_X - 0.4, z - 0.4, RIDGE_X + 0.4, z + 0.4, EAVE - 0.2, RIDGE - 0.75, TIMBERD)
		for _, s in { -1, 1 } do
			local x = RIDGE_X + s * 12
			rod(rf, "Strut", V(RIDGE_X + s * 0.4, EAVE + 0.6, z), V(x, roofY(x) - 0.75, z), 0.5, TIMBERD)
		end
	end

	-- the porch: timber posts on fieldstone piers (at the parking spaces' lines), braces, a beam
	-- under the gable; the entrance gable over the doors with the name on a board below the beam
	local po = WB.model(m, "Porch")
	for _, x in { b.x0 + 0.8, 524.75, 531.5, 547.5, 556.25, b.x1 - 0.8 } do
		R(po, "Pier", x - 0.8, b.z1 - 1.5, x + 0.8, b.z1, FLOOR, FLOOR + 2.6, STONE)
		R(po, "PierCap", x - 0.9, b.z1 - 1.6, x + 0.9, b.z1 + 0.05, FLOOR + 2.6, FLOOR + 2.85, CAPSTONE)
		R(po, "Post", x - 0.6, b.z1 - 1.35, x + 0.6, b.z1 - 0.15, FLOOR + 2.85, EAVE - 1.2, TIMBERD)
		for _, s in { -1, 1 } do
			if (s < 0 and x > b.x0 + 1) or (s > 0 and x < b.x1 - 1) then
				rod(po, "Brace", V(x + s * 0.5, EAVE - 3.6, b.z1 - 0.75), V(x + s * 2.6, EAVE - 1.3, b.z1 - 0.75), 0.4, TIMBERD)
			end
		end
	end
	R(po, "Beam", b.x0, b.z1 - 1.35, b.x1, b.z1 - 0.15, EAVE - 1.2, EAVE, TIMBERD)
	local gx0, gx1, gtop = 531.5, 547.5, EAVE + 5
	WB.triangle(po, "EntranceGable", V(gx0, EAVE, b.z1 + 0.3), V(gx1, EAVE, b.z1 + 0.3), V(RIDGE_X, gtop, b.z1 + 0.3), 0.6, GABLEW)
	for _, s in { -1, 1 } do
		local xe = RIDGE_X + s * ((gx1 - gx0) / 2 + 0.7)
		local slope = (gtop - EAVE) / ((gx1 - gx0) / 2)
		local ye = EAVE + 0.35 - 0.7 * slope
		slabX(po, "EntranceRoof", b.z1 - 1.2, b.z1 + 1.6, xe, ye, RIDGE_X, gtop + 0.45, 0.35, ROOF)
		slabX(po, "BargeBoard", b.z1 + 1.45, b.z1 + 1.75, xe, ye + 0.2, RIDGE_X, gtop + 0.65, 0.8, GREEN)
	end
	local sign = R(po, "NameBoard", 532.6, b.z1 - 0.95, 546.4, b.z1 - 0.65, EAVE - 3.9, EAVE - 1.3, GREEN)
	R(po, "NameBoardEdge", 532.4, b.z1 - 1.0, 546.6, b.z1 - 0.95, EAVE - 4.1, EAVE - 1.1, YMETAL)
	words(sign, FACE.S, { { "WESTBRIDGE", WHITE_T, 0.06, 0.48 }, { "TRAVEL CENTER", YELLOW_C, 0.52, 0.94 } }, 30, BRAND)
	-- the porch's lights: a lantern each side of the doors, glowing panels in the porch's ceiling, a
	-- downlight over the doors
	for _, x in { ENTRY[1] - 1.3, ENTRY[2] + 1.3 } do
		R(po, "LanternBracket", x - 0.1, PORCH_Z, x + 0.1, PORCH_Z + 0.6, 9.9, 10.1, TIMBERD)
		R(po, "LanternCap", x - 0.45, PORCH_Z + 0.2, x + 0.45, PORCH_Z + 1.1, 10.1, 10.35, DARK)
		local lt = R(po, "Lantern", x - 0.35, PORCH_Z + 0.3, x + 0.35, PORCH_Z + 1.0, 8.9, 10.1, NEON)
		lt:AddTag("WestbridgeNightLight")
	end
	for _, x in { 521, 539.5, 558 } do
		local p = R(po, "PorchLight", x - 1.5, PORCH_Z + 1.8, x + 1.5, PORCH_Z + 3.0, roofY(x) - 0.75, roofY(x) - 0.6, NEON)
		p:AddTag("WestbridgeNightLight")
		if x == 539.5 then lamp(p, Enum.NormalId.Bottom, 1.2, 22) end
	end
	-- the drivers' door: a small timber hood over it and its sign
	local dh = WB.model(m, "DriversDoor")
	local dz0, dz1 = DRIVERS[1] - 1.5, DRIVERS[2] + 1.5
	R(dh, "Hood", b.x0 - 3.2, dz0, b.x0, dz1, 11.2, 11.6, ROOF)
	R(dh, "HoodFascia", b.x0 - 3.3, dz0 - 0.05, b.x0 - 3.0, dz1 + 0.05, 10.7, 11.6, GREEN)
	for _, z in { dz0 + 0.3, dz1 - 0.3 } do rod(dh, "Bracket", V(b.x0, 9.4, z), V(b.x0 - 2.9, 11.2, z), 0.35, TIMBERD) end
	local ds = R(dh, "Sign", b.x0 - 0.2, DRIVERS[1] - 3.5, b.x0, DRIVERS[2] + 3.5, 12.2, 14.6, GREEN)
	words(ds, FACE.W, { { "PROFESSIONAL DRIVERS", YELLOW_C, 0.08, 0.5 }, { "LOUNGE · SHOWERS · LAUNDRY", WHITE_T, 0.56, 0.92 } }, 30, BRAND)
	local dl = R(dh, "DoorLight", b.x0 - 2.0, (DRIVERS[1] + DRIVERS[2]) / 2 - 0.6, b.x0 - 1.2, (DRIVERS[1] + DRIVERS[2]) / 2 + 0.6, 11.1, 11.2, NEON)
	dl:AddTag("WestbridgeNightLight")
	local bl = R(m, "BackDoorLight", BACKDOOR[1] + 1.4, b.z0 - 0.8, BACKDOOR[2] - 1.4, b.z0, 10.4, 10.7, NEON)
	bl:AddTag("WestbridgeNightLight")
	print("[TravelCenter] Store: the lodge built")
	return m
end

----------------------------------------------------------------------------------------------------
-- Interior: the shop (the coffee bar, gondolas, drinks coolers, the checkout), the drivers' lounge
-- (laundry, TV, a table, the drivers' board), three private shower rooms off a short corridor, the
-- two restrooms (an accessible stall in each), the office and the stock room; benches and an ice
-- chest on the porch. Workstations carry Station attributes for gameplay to come (nothing works yet).
----------------------------------------------------------------------------------------------------
local IX0, IX1, IZN = BUILDING.x0 + 1, BUILDING.x1 - 1, BUILDING.z0 + 1 -- the inside faces: west, east, north
local BK, BS = BACK - 0.25, BACK + 0.25 -- the back wall's faces: the back rooms' side, the store's side
local LX, SX, RX = SHOWER_X[1], SHOWER_X[#SHOWER_X], 545 -- the lounge's east wall, the block's east wall, between the restrooms
local CZ0, CZ1 = -644, -640 -- the corridor's walls
local TILE = { color = rgb(236, 236, 230), finish = { material = Enum.Material.CeramicTiles } }
local TILEF = { color = rgb(118, 122, 126), finish = { material = Enum.Material.CeramicTiles } }
local LVP = { color = rgb(156, 116, 80), finish = Build.Finish.Hardwood }
local VINYL = { color = rgb(178, 180, 176), finish = { material = Enum.Material.SmoothPlastic } }
local CARPET = { color = rgb(72, 80, 86), finish = { material = Enum.Material.Fabric } }
local SEALED = { color = rgb(164, 164, 160), finish = { material = Enum.Material.Concrete } }
local STALL = { color = rgb(104, 128, 114), finish = { material = Enum.Material.SmoothPlastic } }
local DOORW = { color = rgb(150, 112, 72), finish = Build.Finish.Wood }
local MIRROR = { color = rgb(214, 222, 228), finish = Build.Finish.Glass, reflectance = 0.45 }
local KRAFT = { color = rgb(184, 148, 104), finish = { material = Enum.Material.Cardboard } }
local SLATE = { color = rgb(58, 62, 64), finish = { material = Enum.Material.Slate } }
local SIGNBLUE = { color = rgb(40, 92, 168), finish = Build.Finish.Metal }
local WHITEB = { color = rgb(244, 244, 240), finish = Build.Finish.Metal }
local GOODS = { rgb(196, 48, 40), rgb(242, 194, 48), rgb(40, 104, 176), rgb(64, 150, 84), rgb(232, 120, 40), rgb(130, 60, 140) }

local function goodsLook(i) return { color = GOODS[(i - 1) % #GOODS + 1], finish = { material = Enum.Material.SmoothPlastic } } end

-- A partition from the floor to the back rooms' ceiling, 0.25 thick, centred on `c`.
local function partition(parent, alongX, a0, a1, c, holes, look)
	K.wall(parent, "Partition", alongX, a0, a1, c - 0.125, c + 0.125, FLOOR, CEIL, holes or {}, look or LINING)
end

-- A glowing ceiling panel (no light of its own) centred at (x, z).
local function panel(parent, x, z, w, d, y)
	return R(parent, "CeilingLight", x - w / 2, z - d / 2, x + w / 2, z + d / 2, (y or CEIL) - 0.08, y or CEIL, NEON)
end

-- A sign board lettered on face `face`.
local function board(parent, name, x0, z0, x1, z1, y0, y1, face, rows, look, pps)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, look or GREEN)
	words(s, FACE[face], rows, pps or 40, BRAND)
	return s
end

-- A screen (dark glass, lettering) in a thin bezel on face `face`.
local function tv(parent, name, x0, z0, x1, z1, y0, y1, face, rows)
	local s = R(parent, name, x0, z0, x1, z1, y0, y1, SCREEN)
	words(s, FACE[face], rows, 40, BRAND)
	return s
end

local function servicePoint(parent, x0, z0, x1, z1, service)
	local p = R(parent, "ServicePoint", x0, z0, x1, z1, FLOOR, FLOOR + 6, GHOST)
	p.CanQuery = false
	p:SetAttribute("PlaceId", "TravelCenter")
	p:SetAttribute("Service", service)
	return p
end

-- A counter: a dark kick, a timber body, a slate top (h high).
local function counter(parent, name, x0, z0, x1, z1, h)
	local m = WB.model(parent, name)
	R(m, "Kick", x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15, FLOOR, FLOOR + 0.4, DARK)
	R(m, "Body", x0, z0, x1, z1, FLOOR + 0.4, FLOOR + h - 0.25, TIMBERD)
	R(m, "Top", x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1, FLOOR + h - 0.25, FLOOR + h, SLATE)
	return m
end

-- Goods on a shelf: k packs along a0..a1 (along X or Z), t0..t1 deep, up to hmax high, set apart.
local function goods(parent, alongX, a0, a1, t0, t1, y, hmax, k, seed, look)
	local seg = (a1 - a0) / k
	for i = 1, k do
		local s0, s1 = a0 + (i - 1) * seg + 0.08, a0 + i * seg - 0.08
		local h = hmax * (0.7 + 0.3 * ((seed * 7 + i * 3) % 4) / 3)
		local lk = look or goodsLook(seed + i)
		if alongX then R(parent, "Goods", s0, t0, s1, t1, y, y + h, lk) else R(parent, "Goods", t0, s0, t1, s1, y, y + h, lk) end
	end
end

-- Open shelving (its length along X or Z) with n shelves of goods (cartons if `look`).
local function shelving(parent, name, x0, z0, x1, z1, h, n, seed, frame, look)
	local m = WB.model(parent, name)
	local alongX = (x1 - x0) >= (z1 - z0)
	if alongX then
		R(m, "End", x0, z0, x0 + 0.15, z1, FLOOR, FLOOR + h, frame)
		R(m, "End", x1 - 0.15, z0, x1, z1, FLOOR, FLOOR + h, frame)
	else
		R(m, "End", x0, z0, x1, z0 + 0.15, FLOOR, FLOOR + h, frame)
		R(m, "End", x0, z1 - 0.15, x1, z1, FLOOR, FLOOR + h, frame)
	end
	local step = (h - 0.3) / n
	for i = 0, n - 1 do
		local y = FLOOR + 0.25 + i * step
		R(m, "Shelf", x0, z0, x1, z1, y, y + 0.1, frame)
		if alongX then
			goods(m, true, x0 + 0.2, x1 - 0.2, z0 + 0.15, z1 - 0.15, y + 0.1, math.min(1.4, step - 0.35), 4, seed + i, look)
		else
			goods(m, false, z0 + 0.2, z1 - 0.2, x0 + 0.15, x1 - 0.15, y + 0.1, math.min(1.4, step - 0.35), 4, seed + i, look)
		end
	end
	return m
end

-- A desk: a top on two panel ends (the ends across the shorter side).
local function desk(parent, x0, z0, x1, z1, h)
	local m = WB.model(parent, "Desk")
	R(m, "Top", x0, z0, x1, z1, FLOOR + h - 0.2, FLOOR + h, OAK)
	if (z1 - z0) > (x1 - x0) then
		for _, z in { z0 + 0.2, z1 - 0.4 } do R(m, "End", x0 + 0.2, z, x1 - 0.2, z + 0.2, FLOOR, FLOOR + h - 0.2, DARK) end
	else
		for _, x in { x0 + 0.2, x1 - 0.4 } do R(m, "End", x, z0 + 0.2, x + 0.2, z1 - 0.2, FLOOR, FLOOR + h - 0.2, DARK) end
	end
	return m
end

-- The shop: the coffee bar, gondolas, drinks coolers, the checkout, wall shelving, signs, pendants.
local function shop(m)
	local sh = WB.model(m, "Shop")
	-- the coffee bar on the back wall, its menu board above
	local cb = WB.model(sh, "CoffeeBar")
	counter(cb, "Counter", 524, BS, 535.5, BS + 2.35, 3.3)
	R(cb, "Backsplash", 524, BS, 535.5, BS + 0.12, FLOOR + 3.3, FLOOR + 6.6, TILE)
	R(cb, "UpperShelf", 524, BS, 535.5, BS + 0.9, FLOOR + 6.6, FLOOR + 6.8, TIMBERD)
	board(cb, "MenuBoard", 525.5, BS, 534, BS + 0.12, FLOOR + 7.3, FLOOR + 10.1, "S", {
		{ "FRESH COFFEE", YELLOW_C, 0.08, 0.42 },
		{ "Coffee · Tea · Hot chocolate", WHITE_T, 0.5, 0.7 },
		{ "Brewed fresh all day", WHITE_T, 0.74, 0.92 },
	})
	for _, x in { 525.3, 527.4, 529.5 } do EK.prop(cb, "TCCoffeeBrewer", V(x, FLOOR + 3.3, BS + 1.15), V(0, 0, 1), nil, "solid") end
	EK.prop(cb, "TCSodaFountain", V(533.6, FLOOR + 3.3, BS + 0.95), V(0, 0, 1), nil, "solid")
	R(cb, "Cups", 531.0, BS + 0.6, 531.7, BS + 1.3, FLOOR + 3.3, FLOOR + 4.8, WHITEB)
	station(cb, "CoffeeBar", 1, "Store")
	-- gondolas: two double runs along Z (shelves back to back), an end cap at each end
	local names = { { "SNACKS", "ROAD MAPS" }, { "CANDY", "TRAVEL ESSENTIALS" } }
	for i, x in { 522, 530 } do
		local g = WB.model(sh, "Gondola")
		for k = 1, 2 do
			local z = -621.5 + (k - 0.5) * 4.6
			EK.prop(g, "GroceryShelf", V(x - 1, FLOOR, z), V(-1, 0, 0), nil, "solid")
			EK.prop(g, "GroceryShelf", V(x + 1, FLOOR, z), V(1, 0, 0), nil, "solid")
		end
		for e, z in { -621.5, -612.3 } do
			local s = e == 1 and -1 or 1
			EK.prop(g, "TCSnackEndCap", V(x, FLOOR, z + s * 0.75), V(0, 0, s), nil, "solid")
			board(g, "Topper", x - 1.6, z + s * 0.65, x + 1.6, z + s * 0.85, FLOOR + 4.8, FLOOR + 5.9, e == 1 and "N" or "S", { { names[i][e], WHITE_T, 0.12, 0.88 } })
			R(g, "TopperPost", x - 0.08, z + s * 0.7, x + 0.08, z + s * 0.8, FLOOR + 4.15, FLOOR + 4.8, DARK)
		end
		station(g, "Shelf", i, "Store")
	end
	-- a wall shelf between the restrooms, three more along the west wall under the windows
	EK.prop(sh, "GroceryShelf", V(545.5, FLOOR, BS + 1), V(0, 0, 1), nil, "solid")
	local ws = WB.model(sh, "WallShelves")
	for _, z in { -623.1, -618.5, -613.9 } do EK.prop(ws, "GroceryShelf", V(IX0 + 1, FLOOR, z), V(1, 0, 0), nil, "solid") end
	station(ws, "Shelf", 3, "Store")
	-- the drinks coolers along the east wall (three generated three-door coolers) and their sign
	local cl = WB.model(sh, "Coolers")
	for _, z in { -624.5, -618.5, -612.5 } do EK.prop(cl, "TCCooler", V(IX1 - 1.36, FLOOR, z), V(-1, 0, 0), nil, "solid") end
	board(cl, "Sign", IX1 - 0.12, -625.5, IX1, -611.5, FLOOR + 7.4, FLOOR + 8.5, "W", { { "COLD DRINKS", WHITE_T, 0.14, 0.86 } })
	station(cl, "Cooler", 1, "Store")
	-- the checkout: the counter facing the doors, the cashier behind it, a back counter with the hot
	-- food and a microwave; a sign hung from the truss
	local co = WB.model(sh, "Checkout")
	counter(co, "Counter", 545, -615, 556, -613, 3.6)
	counter(co, "BackCounter", 545, -620, 556, -618.5, 3.4)
	for i, x in { 547.6, 553.4 } do station(EK.prop(co, "TCPosTerminal", V(x, FLOOR + 3.6, -614.2), V(0, 0, -1), nil, "solid"), "Checkout", i, "Store") end
	EK.prop(co, "TCHotDogRoller", V(547.8, FLOOR + 3.4, -619.25), V(0, 0, 1), nil, "solid")
	EK.prop(co, "CateringMicrowave", V(552, FLOOR + 3.4, -619.3), V(0, 0, 1), nil, "tiny")
	local hs = board(co, "CheckoutSign", 547.5, -616.6, 553.5, -616.4, 11.4, 12.8, "S", { { "CHECKOUT", YELLOW_C, 0.06, 0.52 }, { "Fuel · Hot food · Showers", WHITE_T, 0.58, 0.92 } })
	words(hs, FACE.N, { { "CHECKOUT", YELLOW_C, 0.06, 0.52 }, { "Fuel · Hot food · Showers", WHITE_T, 0.58, 0.92 } }, 40, BRAND)
	for _, x in { 548.3, 552.7 } do R(co, "Hanger", x - 0.05, -616.55, x + 0.05, -616.45, 12.8, EAVE - 1.0, DARK) end
	servicePoint(co, 545, -613, 556, -609, "Checkout")
	-- signs over the back doorways (store side)
	board(sh, "LoungeSign", DOORWAYS[1][1] - 0.5, BS, DOORWAYS[1][2] + 0.5, BS + 0.1, 10.2, 11.4, "S", { { "DRIVERS' LOUNGE", WHITE_T, 0.12, 0.88 } })
	board(sh, "MenSign", DOORWAYS[2][1] + 0.2, BS, DOORWAYS[2][2] - 0.2, BS + 0.1, 9.2, 10.3, "S", { { "MEN", WHITE_T, 0.12, 0.88 } }, SIGNBLUE)
	board(sh, "WomenSign", DOORWAYS[3][1] + 0.2, BS, DOORWAYS[3][2] - 0.2, BS + 0.1, 9.2, 10.3, "S", { { "WOMEN", WHITE_T, 0.12, 0.88 } }, SIGNBLUE)
	board(sh, "StaffSign", DOORWAYS[4][1] + 0.2, BS, DOORWAYS[4][2] - 0.2, BS + 0.1, 9.2, 10.3, "S", { { "STAFF ONLY", rgb(40, 44, 48), 0.12, 0.88 } }, WHITEB)
	-- pendant lights hung from the trusses (two with a light each)
	for _, p in { { 520, -616.5 }, { 530, -616.5, true }, { 543, -616.5 }, { 558, -616.5, true }, { 525, -624 }, { 552, -624 }, { 525, -609 }, { 552, -609 } } do
		local x, z = p[1], p[2]
		R(sh, "PendantCord", x - 0.05, z - 0.05, x + 0.05, z + 0.05, 12.6, EAVE - 1.0, DARK)
		R(sh, "PendantShade", x - 0.9, z - 0.9, x + 0.9, z + 0.9, 12.1, 12.6, GREEN)
		local bulb = R(sh, "PendantGlow", x - 0.65, z - 0.65, x + 0.65, z + 0.65, 12.0, 12.1, NEON)
		if p[3] then lamp(bulb, nil, 1.1, 30) end
	end
	servicePoint(sh, ENTRY[1], PORCH_Z - 4, ENTRY[2], PORCH_Z - 1, "Store")
end

-- The drivers' lounge: laundry along the north wall, the walkway from the drivers' door to the
-- showers, a TV and sofa, a table by the window, the drivers' board, a vending machine.
local function lounge(m)
	local lo = WB.model(m, "Lounge")
	R(lo, "Floor", IX0, IZN, LX - 0.125, BK, FLOOR - 0.05, FLOOR, LVP)
	for i, x in { 518, 521.2, 524.4, 527.6 } do
		local kind = i <= 2 and "LaundryWasher" or "LaundryDryer"
		station(EK.prop(lo, kind, V(x, FLOOR, IZN + 1.5), V(0, 0, 1), nil, "solid", 3.0), i <= 2 and "Washer" or "Dryer", i, "Lounge")
	end
	counter(lo, "FoldingCounter", 530.5, IZN, LX - 0.125, IZN + 2.2, 3.2)
	board(lo, "LaundrySign", 516.5, IZN, 529, IZN + 0.1, 7.4, 8.6, "S", { { "DRIVERS' LAUNDRY", WHITE_T, 0.12, 0.88 } })
	station(EK.prop(lo, "TCVendingMachine", V(LX - 1.85, FLOOR, -647.6), V(-1, 0, 0), nil, "solid"), "Vending", 1, "Lounge")
	-- the TV on the east wall, its console, the sofa and an armchair facing it
	R(lo, "TVConsole", LX - 1.4, -638.6, LX - 0.125, -632.9, FLOOR, FLOOR + 2.0, TIMBERD)
	R(lo, "TVBezel", LX - 0.25, -638.2, LX - 0.125, -633.3, FLOOR + 3.7, FLOOR + 6.5, BEZEL)
	tv(lo, "TV", LX - 0.3, -638.0, LX - 0.25, -633.5, FLOOR + 3.85, FLOOR + 6.35, "W", {
		{ "WESTBRIDGE TODAY", YELLOW_C, 0.08, 0.32 },
		{ "Clear skies · light wind", WHITE_T, 0.4, 0.6 },
		{ "All Westbridge routes open", WHITE_T, 0.66, 0.86 },
	})
	EK.prop(lo, "Sofa", V(529.4, FLOOR, -635.7), V(1, 0, 0), nil, "solid")
	EK.prop(lo, "Armchair", V(532.6, FLOOR, -631.1), V(0.45, 0, -1).Unit, nil, "solid")
	EK.prop(lo, "DiningSet", V(518.6, FLOOR, -636.2), V(0, 0, 1), nil, "solid")
	EK.prop(lo, "HousePlant", V(516.4, FLOOR, -630.6), V(0, 0, 1), nil, "soft")
	local db = tv(lo, "DriversBoard", 523.6, BK - 0.1, 530.6, BK, FLOOR + 3.8, FLOOR + 7.8, "N", {
		{ "DRIVERS' BOARD", YELLOW_C, 0.06, 0.24 },
		{ "Road report: all Westbridge routes open", WHITE_T, 0.32, 0.46 },
		{ "Trucks over 40 ft: use Gateway Drive", WHITE_T, 0.52, 0.66 },
		{ "Showers and laundry: open 24 hours", WHITE_T, 0.72, 0.86 },
	})
	station(db, "DriversBoard", 1, "Lounge")
	board(lo, "ShowerSign", LX - 0.2, CZ0 + 0.6, LX - 0.125, CZ1 - 0.6, 9.2, 10.2, "W", { { "SHOWERS", WHITE_T, 0.12, 0.88 } })
	lamp(panel(lo, 522, -642, 3, 1.4), nil, 1.0, 20)
	panel(lo, 524, -633, 3, 1.4)
	panel(lo, 524, -650, 3, 1.4)
	servicePoint(lo, IX0 + 1, CZ0, LX - 1, CZ1, "DriversLounge")
end

-- A toilet paper holder on a wall face at x, standing out along `dir` (1 east, -1 west): a steel
-- plate, two arms, the roll on its spindle and a loose sheet (Level 12's Truck Stop Cleaning,
-- 2026-12-24: one in each of the four stalls, always there; the job's own mess is Gameplay's).
local PAPER = { color = rgb(246, 245, 240), finish = { material = Enum.Material.SmoothPlastic }, collide = false } -- (Fabric turned it dark)
local HOLDER_Z, HOLDER_Y = -636.9, 3.0
local function paperHolder(rm, x, dir)
	local h = WB.model(rm, "PaperHolder")
	local z, y = HOLDER_Z, HOLDER_Y
	R(h, "Plate", x, z - 0.32, x + dir * 0.05, z + 0.32, y - 0.12, y + 0.12, STEEL)
	for _, s in { -1, 1 } do R(h, "Arm", x, z + s * 0.27 - 0.03, x + dir * 0.36, z + s * 0.27 + 0.03, y - 0.04, y + 0.04, STEEL) end
	local axis = CFrame.new(x + dir * 0.32, y, z) * CFrame.Angles(0, math.pi / 2, 0) -- a cylinder's length is its X
	local steel, paper = table.clone(STEEL), table.clone(PAPER)
	steel.shape, paper.shape = Enum.PartType.Cylinder, Enum.PartType.Cylinder
	Build.part(h, "Spindle", V(0.52, 0.1, 0.1), axis, steel)
	Build.part(h, "Roll", V(0.4, 0.42, 0.42), axis, paper)
	R(h, "Sheet", x + dir * 0.51, z - 0.19, x + dir * 0.53, z + 0.19, y - 0.55, y, PAPER)
	return h
end

-- Both holders of a restroom, if it has none yet: on the wall in the accessible stall, and on the
-- partition in the second.
local function paperHolders(rm, men)
	if rm:FindFirstChild("PaperHolder") then return end
	local wall, dir = if men then LX + 0.125 else SX - 0.125, if men then 1 else -1
	paperHolder(rm, wall, dir)
	paperHolder(rm, wall + dir * 5.425, dir)
end

-- Adds the holders to the restrooms already standing in Studio, without fitting out the inside again.
function TC.paperHolders()
	local wr = root():FindFirstChild("Interior") and root().Interior:FindFirstChild("Washrooms")
	assert(wr, "paperHolders: build the Interior first")
	paperHolders(wr.MenRestroom, true)
	paperHolders(wr.WomenRestroom, false)
	return wr
end

-- Room to work in a restroom (Julie, 2026-12-25: "it was so tight getting in there ... i kept getting stuck
-- in ceiling"). The stall doors swung in and shut again after 12 seconds, onto whoever was cleaning, and
-- the stalls' tops could be climbed onto, under the ceiling. Now the stall doors swing out and nobody is
-- pushed by them, unseen walls close the gap over the stalls' own walls, and the camera stays near
-- (Gameplay's CameraZoneController). Nothing is taken out.
local ZN_R, STALL_Z1 = CZ1 + 0.125, -634.15 -- the restrooms' back wall, the stalls' fronts
local function restroomRoom(rm, men)
	for _, d in ipairs(rm:GetChildren()) do
		if d.Name == "StallDoor" then
			d:SetAttribute("OpenAngle", -95)
			for _, p in ipairs(d:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end
	if rm:FindFirstChild("CameraZone") then return end
	local x0, x1 = if men then LX + 0.125 else RX + 0.125, if men then RX - 0.125 else SX - 0.125
	local px = if men then x0 + 5.35 else x1 - 5.35 -- the partition's middle
	local over = { transparency = 1, collide = true, shadow = false }
	for _, w in ipairs({
		R(rm, "OverStalls", x0, STALL_Z1 - 0.15, x1, STALL_Z1, FLOOR + 6.55, CEIL, over),
		R(rm, "OverStalls", px - 0.075, ZN_R, px + 0.075, STALL_Z1 - 0.15, FLOOR + 6.4, CEIL, over),
	}) do
		w.CanQuery, w.CanTouch = false, false
	end
	local zone = R(rm, "CameraZone", x0, ZN_R, x1, BK, FLOOR, CEIL, GHOST)
	zone.CanQuery, zone.CanTouch = false, false
	zone:SetAttribute("MaxZoom", 5)
	zone:AddTag("CameraZone")
end

-- The same for the restrooms already standing in Studio, without fitting out the inside again.
function TC.restroomRoom()
	local wr = root():FindFirstChild("Interior") and root().Interior:FindFirstChild("Washrooms")
	assert(wr, "restroomRoom: build the Interior first")
	restroomRoom(wr.MenRestroom, true)
	restroomRoom(wr.WomenRestroom, false)
	return wr
end

-- The corridor, the three private shower rooms (a shower, a toilet, a vanity, a working door each)
-- and the two restrooms (an accessible stall and a second stall in each, a vanity).
local function washrooms(m)
	local wr = WB.model(m, "Washrooms")
	R(wr, "CorridorFloor", LX + 0.125, CZ0 + 0.125, SX - 0.125, CZ1 - 0.125, FLOOR - 0.05, FLOOR, VINYL)
	R(wr, "Bench", LX + 2, CZ1 - 1.4, LX + 7, CZ1 - 0.125, FLOOR + 1.45, FLOOR + 1.65, OAK)
	R(wr, "BenchBase", LX + 2.3, CZ1 - 1.2, LX + 6.7, CZ1 - 0.125, FLOOR, FLOOR + 1.45, DARK)
	panel(wr, 541, -642, 2.4, 1.2)
	lamp(panel(wr, 549, -642, 2.4, 1.2), nil, 0.9, 20)
	for k = 1, #SHOWER_X - 1 do
		local wx0, wx1 = SHOWER_X[k] + 0.125, SHOWER_X[k + 1] - 0.125
		local c = (wx0 + wx1) / 2
		local sr = WB.model(wr, "ShowerRoom")
		R(sr, "Floor", wx0, IZN, wx1, CZ0 - 0.125, FLOOR - 0.05, FLOOR, TILEF)
		R(sr, "Tray", wx0, IZN, wx1, -649.8, FLOOR, FLOOR + 0.12, TILE)
		R(sr, "Tiles", wx0, IZN, wx1, IZN + 0.06, FLOOR, 8.6, TILE)
		R(sr, "Screen", wx0 + 2.2, -649.95, wx1, -649.8, FLOOR + 0.12, FLOOR + 6.6, GLASS)
		R(sr, "ShowerArm", c - 0.08, IZN, c + 0.08, IZN + 0.9, 7.1, 7.26, STEEL)
		R(sr, "ShowerHead", c - 0.35, IZN + 0.55, c + 0.35, IZN + 1.25, 6.92, 7.1, STEEL)
		R(sr, "Valve", c - 0.25, IZN, c + 0.25, IZN + 0.15, 4.2, 4.8, STEEL)
		EK.prop(sr, "SawyerToilet", V(wx1 - 1.45, FLOOR, -648.4), V(-1, 0, 0), nil, "solid")
		EK.prop(sr, "SawyerVanity", V(wx1 - 1.05, FLOOR, -645.7), V(-1, 0, 0), nil, "solid")
		R(sr, "Mirror", wx1 - 0.06, -647.0, wx1, -644.5, 5.0, 7.6, MIRROR)
		R(sr, "Towel", wx0, -647.6, wx0 + 0.25, -646.2, 4.2, 6.1, { color = rgb(240, 240, 236), finish = { material = Enum.Material.SmoothPlastic }, collide = false })
		panel(sr, c, -647, 2, 1.2)
		door(sr, true, wx0 + 0.3, wx0 + 3.1, CZ0, FLOOR, 8.8, DOORW, "ShowerDoor")
		board(sr, "Sign", wx0 + 3.4, CZ0 + 0.125, wx0 + 4.8, CZ0 + 0.2, 6.6, 7.8, "S", { { "SHOWER " .. k, WHITE_T, 0.12, 0.88 } })
		station(sr, "Shower", k, "Showers")
	end
	-- the restrooms: u runs from the accessible stall's side (west in the men's, east in the women's)
	for i, rr in { { "Men", LX + 0.125, RX - 0.125, 1, DOORWAYS[2] }, { "Women", RX + 0.125, SX - 0.125, -1, DOORWAYS[3] } } do
		local x0, x1, s, dw = rr[2], rr[3], rr[4], rr[5]
		local ZN = CZ1 + 0.125
		local function ux(u) return s > 0 and x0 + u or x1 - u end
		local function U(parent, name, u0, z0, u1, z1, y0, y1, look) return R(parent, name, ux(u0), z0, ux(u1), z1, y0, y1, look) end
		local rm = WB.model(wr, rr[1] .. "Restroom")
		R(rm, "Floor", x0, ZN, x1, BK, FLOOR - 0.05, FLOOR, TILEF)
		U(rm, "Partition", 5.275, ZN, 5.425, -634.3, FLOOR + 0.6, FLOOR + 6.4, STALL)
		for _, p in { { 0, 2.425 }, { 5.125, 5.775 }, { 8.475, 8.75 } } do U(rm, "StallFront", p[1], -634.3, p[2], -634.15, FLOOR + 0.6, FLOOR + 6.4, STALL) end
		U(rm, "HeaderRail", 0, -634.3, 8.75, -634.15, FLOOR + 6.4, FLOOR + 6.55, STEEL)
		for _, p in { { 2.425, 5.125 }, { 5.775, 8.475 } } do
			local a0, a1 = math.min(ux(p[1]), ux(p[2])), math.max(ux(p[1]), ux(p[2]))
			door(rm, true, a0, a1, -634.225, FLOOR + 0.6, FLOOR + 6.3, STALL, "StallDoor")
		end
		for _, u in { 1.475, 7.0875 } do EK.prop(rm, "SawyerToilet", V(ux(u), FLOOR, ZN + 1.45), V(0, 0, 1), nil, "solid") end
		U(rm, "GrabBar", 0, -639.2, 0.15, -635.8, FLOOR + 2.8, FLOOR + 3.0, STEEL)
		U(rm, "GrabBar", 0.4, ZN, 3.4, ZN + 0.15, FLOOR + 2.8, FLOOR + 3.0, STEEL)
		paperHolders(rm, s > 0)
		EK.prop(rm, "SawyerVanity", V(ux(7.3), FLOOR, BK - 1.05), V(0, 0, -1), nil, "solid")
		U(rm, "Mirror", 5.95, BK - 0.06, 8.65, BK, 5.0, 8.0, MIRROR)
		U(rm, "HandDryer", 8.55, -633.4, 8.75, -632.7, 4.4, 5.4, STEEL)
		panel(rm, (x0 + x1) / 2, -632, 2.4, 1.2)
		door(rm, true, dw[1], dw[2], BACK, FLOOR, dw[4], DOORW, "Door")
		station(rm, "Restroom", i, "Restrooms")
		restroomRoom(rm, s > 0)
	end
end

-- The office (the desk under the window, a safe, the cameras) and the stock room (shelving, a
-- pallet of cartons, the back door).
local function backOffice(m)
	local bo = WB.model(m, "BackOffice")
	local ox0 = SX + 0.125
	R(bo, "OfficeFloor", ox0, CZ1 + 0.125, IX1, BK, FLOOR - 0.05, FLOOR, CARPET)
	door(bo, true, DOORWAYS[4][1], DOORWAYS[4][2], BACK, FLOOR, DOORWAYS[4][4], DOORW, "OfficeDoor")
	local dk = desk(bo, IX1 - 2.4, -638, IX1, -632.6, 3.2)
	R(dk, "Monitor", IX1 - 0.9, -636.2, IX1 - 0.74, -634.2, FLOOR + 3.8, FLOOR + 5.1, DARK)
	R(dk, "Stand", IX1 - 0.95, -635.35, IX1 - 0.65, -635.05, FLOOR + 3.2, FLOOR + 3.8, DARK)
	R(dk, "Keyboard", IX1 - 1.9, -636.0, IX1 - 1.3, -634.4, FLOOR + 3.2, FLOOR + 3.28, DARK)
	station(dk, "Office", 1, "Office")
	EK.prop(bo, "CateringConferenceChair", V(IX1 - 3.4, FLOOR, -635.3), V(1, 0, 0), nil, "soft")
	local sf = R(bo, "Safe", IX1 - 2.2, -639.75, IX1, -638.1, FLOOR, FLOOR + 3.2, DARK)
	R(bo, "SafeDial", IX1 - 2.28, -639.1, IX1 - 2.2, -638.7, FLOOR + 2.0, FLOOR + 2.4, STEEL)
	station(sf, "Safe", 1, "Office")
	R(bo, "FilingCabinet", ox0 + 0.1, -636.6, ox0 + 1.8, -634.6, FLOOR, FLOOR + 4.4, { color = rgb(120, 126, 130), finish = Build.Finish.Metal })
	tv(bo, "Cameras", ox0, -634.2, ox0 + 0.08, -630.4, FLOOR + 4.4, FLOOR + 6.8, "E", {
		{ "CAMERAS", YELLOW_C, 0.08, 0.34 },
		{ "Forecourt · Diesel · Store · Lounge", WHITE_T, 0.44, 0.66 },
	})
	panel(bo, 559, -634.5, 2.4, 1.4)
	-- the stock room
	R(bo, "StockFloor", ox0, IZN, IX1, CZ1 - 0.125, FLOOR - 0.05, FLOOR, SEALED)
	partition(bo, true, ox0, IX1, CZ1, { { 555.5, 558.5, FLOOR, 8.8 } })
	door(bo, true, 555.5, 558.5, CZ1, FLOOR, 8.8, DOORW, "StockDoor")
	local frame = { color = rgb(70, 76, 82), finish = Build.Finish.Metal }
	station(shelving(bo, "StockShelving", ox0, -652.6, ox0 + 2, -643.4, 7.0, 4, 1, frame, KRAFT), "Stock", 1, "StockRoom")
	station(shelving(bo, "StockShelving", IX1 - 2, -652.6, IX1, -647, 7.0, 4, 3, frame, KRAFT), "Stock", 2, "StockRoom")
	R(bo, "Pallet", IX1 - 3.6, -645.6, IX1 - 0.2, -641.6, FLOOR, FLOOR + 0.5, { color = rgb(170, 140, 100), finish = Build.Finish.Wood })
	R(bo, "Cartons", IX1 - 3.4, -645.4, IX1 - 0.4, -641.8, FLOOR + 0.5, FLOOR + 2.4, KRAFT)
	R(bo, "Cartons", IX1 - 3.2, -645.2, IX1 - 1.6, -643.4, FLOOR + 2.4, FLOOR + 3.8, KRAFT)
	panel(bo, 559, -647, 2.4, 1.4)
	servicePoint(bo, BACKDOOR[1], IZN, BACKDOOR[2], IZN + 3, "Receiving")
end

function TC.interior()
	local m = section("Interior")
	-- the back rooms' walls (to the ceiling): the lounge's, the block's, the corridor's, the shower
	-- rooms' and the restrooms' dividers
	local wa = WB.model(m, "Partitions")
	partition(wa, false, IZN, BK, LX, { { CZ0 + 0.6, CZ1 - 0.6, FLOOR, 8.8 } })
	partition(wa, false, IZN, BK, SX)
	local sh = {}
	for k = 1, #SHOWER_X - 1 do table.insert(sh, { SHOWER_X[k] + 0.425, SHOWER_X[k] + 3.225, FLOOR, 8.8 }) end
	partition(wa, true, LX + 0.125, SX - 0.125, CZ0, sh)
	partition(wa, true, LX + 0.125, SX - 0.125, CZ1)
	for k = 2, #SHOWER_X - 1 do partition(wa, false, IZN, CZ0 - 0.125, SHOWER_X[k], nil, TILE) end
	partition(wa, false, CZ1 + 0.125, BK, RX, nil, TILE)
	shop(m)
	lounge(m)
	washrooms(m)
	backOffice(m)
	-- the porch: two benches, an ice chest, a bin by the doors
	local pf = WB.model(m, "PorchFurniture")
	for _, x in { 527.5, 551.5 } do EK.prop(pf, "Bench", V(x, FLOOR, PORCH_Z + 1.1), V(0, 0, 1), nil, "solid") end
	EK.prop(pf, "TCIceMerchandiser", V(519.4, FLOOR, PORCH_Z + 1.65), V(0, 0, 1), nil, "solid")
	local ice = R(pf, "IceSign", 517.6, PORCH_Z + 3.22, 521.2, PORCH_Z + 3.26, FLOOR + 3.2, FLOOR + 3.85, GHOST)
	words(ice, FACE.S, { { "ICE", rgb(40, 104, 176), 0, 1 } }, 40, BRAND)
	R(pf, "Bin", ENTRY[2] + 2.4, PORCH_Z + 0.3, ENTRY[2] + 3.6, PORCH_Z + 1.5, FLOOR, FLOOR + 3.0, GREEN)
	print("[TravelCenter] Interior: fitted out")
	return m
end

----------------------------------------------------------------------------------------------------
-- Lights: tall LED flood poles on the lot line behind the hedge, on stone piers in the wall along
-- Commerce Way, at the drivers' walk and on the entrance island; none in a truck's way (the
-- canopies are lit underneath already). Six give light; the seventh only glows.
----------------------------------------------------------------------------------------------------
local POLE = { color = rgb(58, 62, 66), finish = Build.Finish.Metal }

-- A flood pole at (x, z) standing on `y`: a concrete footing, a round pole, an arm out along `arm`
-- and an LED head shining down (its lens glows at night; `lit` gives it a light).
local function floodPole(parent, x, z, y, arm, lit)
	local m = WB.model(parent, "FloodPole", { Lit = lit == true })
	WB.disc(m, "Footing", V(x, 0, z), 0.6, y - 0.05, y + 1.2, KERB)
	WB.disc(m, "Pole", V(x, 0, z), 0.26, y + 1.2, 24, POLE)
	WB.disc(m, "PoleCap", V(x, 0, z), 0.3, 24, 24.15, POLE)
	local tip = V(x, 23.5, z) + arm * 3.4
	rod(m, "Arm", V(x, 23.5, z), tip, 0.22, POLE)
	R(m, "Head", tip.X - 0.85, tip.Z - 0.85, tip.X + 0.85, tip.Z + 0.85, 23.2, 23.6, POLE)
	local lens = R(m, "Lens", tip.X - 0.72, tip.Z - 0.72, tip.X + 0.72, tip.Z + 0.72, 23.14, 23.2, NEON)
	lens:AddTag("WestbridgeNightLight")
	if lit then lamp(lens, Enum.NormalId.Bottom, 1.4, 44) end
	return m
end

function TC.lights()
	local m = section("Lights")
	local E, W, S = V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1)
	-- the lot line beside the neighbours, behind the hedge: the court, the lanes, the apron
	floodPole(m, 361.7, -700, 0.1, E, false)
	floodPole(m, 361.7, -622, 0.1, E, true)
	floodPole(m, 361.7, -520, 0.1, E, true)
	-- on stone piers in the wall along Commerce Way, over the exit court
	for _, x in { 410, 500 } do
		local p = WB.model(m, "WallPier")
		R(p, "Pier", x - 0.9, WALL_Z[1] - 0.2, x + 0.9, WALL_Z[2], 0, 3.0, STONE) -- (flush with the wall: no further into the court)
		R(p, "PierCap", x - 1.05, WALL_Z[1] - 0.2, x + 1.05, WALL_Z[2] + 0.15, 3.0, 3.3, CAPSTONE)
		floodPole(p, x, (WALL_Z[1] + WALL_Z[2]) / 2, 3.3, S, true)
	end
	-- the drivers' walk (on its east edge) and the entrance island
	floodPole(m, 510.9, -600, WALKY, W, true)
	floodPole(m, 531, -506.5, PLANT_Y, W, true)
	print("[TravelCenter] Lights: 7 flood poles")
	return m
end

----------------------------------------------------------------------------------------------------
-- Signs: the monument on the entrance island, the price sign on the corner (no prices yet: --.--),
-- the lane board over the lane mouths, NO TRUCKS OVER 40 FT on Gateway Drive west of the entrance
-- and on the Loop north of the exit, a TRUCKS ENTERING warning for westbound traffic, CARS ONLY at
-- the north driveway, DO NOT ENTER / TRUCK EXIT at the truck exit, and the accessible space's sign.
----------------------------------------------------------------------------------------------------
local BLACK_T = rgb(24, 24, 24)
local AMBER = rgb(255, 176, 48)
local ROADF = Font.fromEnum(Enum.Font.BuilderSansBold)
local SIGNW = { color = rgb(246, 246, 242), finish = { material = Enum.Material.SmoothPlastic } }
local SIGNY = { color = YELLOW_C, finish = { material = Enum.Material.SmoothPlastic } }
local SIGNBL = { color = rgb(32, 84, 160), finish = { material = Enum.Material.SmoothPlastic } }
local SIGNR = { color = rgb(196, 32, 36), finish = { material = Enum.Material.SmoothPlastic } }
local SIGNG = { color = GREEN_C, finish = { material = Enum.Material.SmoothPlastic } }

-- The first point from `from` along `step` (n steps at most) where the street stands at sidewalk
-- height: the kerb's edge.
local function kerbAt(from, step, n)
	for i = 0, n do
		local p = from + step * i
		local r = workspace:Raycast(p + V(0, 30, 0), V(0, -40, 0))
		if r and r.Position.Y > 0.6 and r.Position.Y < 1.0 then return p end
	end
	return nil
end

-- A sign on a round post at (x, z) standing on `y`: a panel w x h, its bottom at `bottom`, facing
-- `facing` (along X or Z), `rows` on its face and `back` (if any) on its back.
local function postSign(parent, name, x, z, y, w, h, bottom, facing, look, rows, back)
	local m = WB.model(parent, name)
	WB.disc(m, "Post", V(x, 0, z), 0.1, y - 0.1, bottom + h - 0.1, POLE)
	local c = V(x, bottom + h / 2, z) + facing * 0.16
	local p = Build.part(m, "Panel", V(w, h, 0.08), CFrame.lookAt(c, c + facing), look)
	words(p, Enum.NormalId.Front, rows, 80, ROADF)
	if back then words(p, Enum.NormalId.Back, back, 80, ROADF) end
	return m, p
end

-- The monument on the entrance island: fieldstone base, timber frame, the green panel read from
-- Gateway Drive's westbound lanes (east face) and from the apron (west face).
local function monument(parent)
	local m = WB.model(parent, "MonumentSign")
	local x, z0, z1, y = 531, -499, -485, PLANT_Y
	R(m, "Base", x - 1.4, z0 - 0.5, x + 1.4, z1 + 0.5, y - 0.1, 2.4, STONE)
	R(m, "BaseCap", x - 1.6, z0 - 0.7, x + 1.6, z1 + 0.7, 2.4, 2.65, CAPSTONE)
	for _, z in { z0, z1 } do R(m, "Post", x - 0.45, z - 0.45, x + 0.45, z + 0.45, 2.65, 8.4, TIMBERD) end
	local p = R(m, "Panel", x - 0.3, z0 + 0.45, x + 0.3, z1 - 0.45, 2.85, 7.7, SIGNG)
	R(m, "Beam", x - 0.6, z0 - 0.8, x + 0.6, z1 + 0.8, 7.7, 8.4, TIMBERD)
	R(m, "Cap", x - 0.9, z0 - 1.1, x + 0.9, z1 + 1.1, 8.4, 8.6, GREEN)
	local rows = {
		{ "WESTBRIDGE", WHITE_T, 0.05, 0.27 },
		{ "TRAVEL CENTER", YELLOW_C, 0.28, 0.46 },
		{ "TRUCK ENTRANCE", WHITE_T, 0.56, 0.74 },
		{ "Parking P1–P7  ·  Diesel D1–D2", WHITE_T, 0.78, 0.93 },
	}
	words(p, FACE.E, rows, 40, BRAND)
	words(p, FACE.W, rows, 40, BRAND)
	return m
end

-- The price sign on the corner, turned to the junction (south-east) and back (north-west): two
-- timber posts on stone footings, the green cabinet high enough to see the corner under it, the
-- brand above and the price boards below (no prices yet: they read --.--).
local function priceSign(parent)
	local m = WB.model(parent, "PriceSign", { Prices = "Not set yet (they read --.--)" })
	local at = V(562, 0.1, -495)
	local cf = CFrame.lookAt(at, at + V(1, 0, 1).Unit)
	local function piece(name, size, off, look) return Build.part(m, name, size, cf * CFrame.new(off), look) end
	for _, s in { -1, 1 } do
		piece("Footing", V(1.6, 1.4, 1.6), V(s * 3.2, 0.6, 0), STONE)
		piece("Post", V(0.7, 15.9, 0.7), V(s * 3.2, 1.3 + 7.95, 0), TIMBERD)
	end
	local cab = piece("Cabinet", V(8.6, 9.6, 1.1), V(0, 12.2, 0), SIGNG)
	piece("Cap", V(9.2, 0.35, 1.5), V(0, 17.18, 0), GREEN)
	local brand = { { "WESTBRIDGE", WHITE_T, 0.03, 0.15 }, { "TRAVEL CENTER", YELLOW_C, 0.15, 0.27 } }
	words(cab, Enum.NormalId.Front, brand, 40, BRAND)
	words(cab, Enum.NormalId.Back, brand, 40, BRAND)
	local L0, R0 = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	local prices = {}
	for i, fuel in { "REGULAR", "PREMIUM", "DIESEL" } do
		local y0 = 0.05 + (i - 1) * 0.31
		table.insert(prices, { fuel, WHITE_T, y0, y0 + 0.25, x0 = 0.05, x1 = 0.55, align = L0 })
		table.insert(prices, { "--.--", AMBER, y0, y0 + 0.25, x0 = 0.58, x1 = 0.95, align = R0, font = ROADF })
	end
	for _, side in { -1, 1 } do
		local b = piece("PriceBoard", V(7.8, 6.2, 0.06), V(0, 10.75, side * 0.58), SCREEN)
		words(b, side < 0 and Enum.NormalId.Front or Enum.NormalId.Back, prices, 40, BRAND)
	end
	return m
end

-- The lane board: a box truss over the lane mouths from the lawn just west of the yard to the
-- drivers' walk (no column where a truck may drive), 16 clear, a sign over each lane facing the
-- trucks coming up the apron.
local function laneBoard(parent)
	local m = WB.model(parent, "LaneBoard", { Clearance = 16 })
	local gz, top, bot = LANE_Z1 - 3, 19.6, 16.4
	local legs = { { 365.2, 0.1 }, { 507, WALKY } }
	for _, l in legs do
		R(m, "Footing", l[1] - 0.8, gz - 0.8, l[1] + 0.8, gz + 0.8, l[2] - 0.05, l[2] + 1.0, KERB)
		R(m, "Column", l[1] - 0.45, gz - 0.45, l[1] + 0.45, gz + 0.45, l[2] + 1.0, top, POLE)
	end
	local x0, x1 = legs[1][1] - 0.45, legs[2][1] + 0.45
	for _, zz in { gz - 0.7, gz + 0.7 } do
		R(m, "Chord", x0, zz - 0.2, x1, zz + 0.2, top - 0.4, top, POLE)
		R(m, "Chord", x0, zz - 0.2, x1, zz + 0.2, bot, bot + 0.4, POLE)
	end
	local n = 16
	local step = (x1 - x0) / n
	for i = 0, n do
		local x = x0 + i * step
		R(m, "Vertical", x - 0.14, gz - 0.85, x + 0.14, gz + 0.85, bot + 0.4, top - 0.4, POLE)
	end
	for i = 0, n - 1 do
		local a, b = x0 + i * step, x0 + (i + 1) * step
		local ya, yb = bot + 0.4, top - 0.4
		if i % 2 == 1 then ya, yb = yb, ya end
		for _, zz in { gz - 0.7, gz + 0.7 } do rod(m, "Diagonal", V(a, ya, zz), V(b, yb, zz), 0.16, POLE) end
	end
	for _, l in LANES do
		local diesel = l.kind == "diesel"
		local ink = diesel and BLACK_T or WHITE_T
		local s = R(m, "LaneSign", l.x - 3.4, gz + 0.92, l.x + 3.4, gz + 1.04, bot + 0.2, top - 0.2, diesel and SIGNY or SIGNG)
		words(s, FACE.S, { { diesel and "DIESEL" or "TRUCK PARKING", ink, 0.08, 0.34 }, { l.name, ink, 0.38, 0.94 } }, 40, BRAND)
	end
	return m
end

-- TRUCKS ENTERING: the yellow diamond and its plaque on a post at (x, z), facing `facing`.
local function trucksEntering(parent, x, z, y, facing)
	local m = WB.model(parent, "TrucksEnteringSign", { For = "Gateway Drive, westbound" })
	WB.disc(m, "Post", V(x, 0, z), 0.1, y - 0.1, y + 9.0, POLE)
	local c = V(x, y + 7.4, z) + facing * 0.16
	local look = CFrame.lookAt(c, c + facing)
	Build.part(m, "Diamond", V(2.5, 2.5, 0.06), look * CFrame.Angles(0, 0, math.rad(45)), SIGNY)
	local card = Build.part(m, "Legend", V(3.0, 1.1, 0.02), look * CFrame.new(0, 0, -0.05), GHOST)
	words(card, Enum.NormalId.Front, { { "TRUCKS", BLACK_T, 0.05, 0.95 } }, 80, ROADF)
	local pl = Build.part(m, "Plaque", V(3.0, 1.0, 0.06), look * CFrame.new(0, -2.55, 0), SIGNY)
	words(pl, Enum.NormalId.Front, { { "ENTERING", BLACK_T, 0.1, 0.9 } }, 80, ROADF)
	return m
end

function TC.signs()
	local m = section("Signs")
	local E, W, S = V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1)
	monument(m)
	priceSign(m)
	laneBoard(m)
	trucksEntering(m, 547, -461, 0.1, E)
	-- the truck route: NO TRUCKS OVER 40 FT on Gateway Drive west of the entrance (for westbound
	-- traffic, on the north kerb) and on the Loop north of the exit (for northbound, on the east kerb)
	local route = { { "NO TRUCKS", BLACK_T, 0.07, 0.36 }, { "OVER", BLACK_T, 0.38, 0.6 }, { "40 FT", BLACK_T, 0.62, 0.93 } }
	local gk = kerbAt(V(358, 0, -445), V(0, 0, -0.25), 60)
	if gk then
		local s = postSign(m, "TruckRouteSign", gk.X, gk.Z - 0.6, WALKY, 2.4, 3.0, WALKY + 5.4, E, SIGNW, route)
		s:SetAttribute("For", "Gateway Drive, westbound")
	end
	local lk = kerbAt(V(586, 0, -742.5), V(0.25, 0, 0), 60)
	if lk then
		local s = postSign(m, "TruckRouteSign", lk.X + 0.6, lk.Z, WALKY, 2.4, 3.0, WALKY + 5.4, S, SIGNW, route)
		s:SetAttribute("For", "Westbridge Loop, northbound")
	end
	if not (gk and lk) then warn("[TravelCenter] Signs: a kerb was not found for a truck-route sign") end
	-- CARS ONLY at the north driveway (read from the Loop)
	postSign(m, "CarsOnlySign", CAR_IN.x0 + 0.6, CAR_IN.z0 - 2.2, WALKY, 2.8, 1.8, WALKY + 5.2, E, SIGNW, {
		{ "CARS ONLY", BLACK_T, 0.06, 0.48 },
		{ "Trucks: enter from Gateway Dr", BLACK_T, 0.56, 0.9 },
	})
	-- the truck exit: DO NOT ENTER to the Loop, TRUCK EXIT to the court
	local ex, ez = EXIT_GATE.x0 - 0.8, EXIT_GATE.z0 - 3.5 -- (in the planted corner, off the crossing's landing)
	local xs = postSign(m, "TruckExitSign", ex, ez, WALKY, 2.4, 2.4, WALKY + 5.4, E, SIGNR, {
		{ "DO NOT", WHITE_T, 0.16, 0.44 },
		{ "ENTER", WHITE_T, 0.5, 0.8 },
	})
	local c = V(ex, WALKY + 3.9, ez) + W * 0.16
	local xp = Build.part(xs, "ExitPanel", V(2.8, 1.6, 0.08), CFrame.lookAt(c, c + W), SIGNG)
	words(xp, Enum.NormalId.Front, { { "TRUCK EXIT", WHITE_T, 0.08, 0.52 }, { "to Gateway Drive", WHITE_T, 0.58, 0.9 } }, 80, ROADF)
	-- the accessible space's sign, at the head of the space beside the doors
	postSign(m, "AccessibleSign", STALL_X[3] + 0.5, STALL_Z[1] - 0.4, WALKY, 1.6, 2.0, WALKY + 4.4, S, SIGNBL, {
		{ "ACCESSIBLE", WHITE_T, 0.08, 0.34 },
		{ "PARKING", WHITE_T, 0.36, 0.6 },
		{ "Van accessible", WHITE_T, 0.68, 0.9 },
	})
	print("[TravelCenter] Signs: monument, price sign, lane board, route and lot signs")
	return m
end

----------------------------------------------------------------------------------------------------
-- Vehicles (from the master library only, VehicleKit.luau): three parked sleeper rigs (the sleeper
-- tractor and 53-ft dry van, approved 2026-12-17) drawn up to the front of lanes P1, P2 and P6, and
-- a customer's pickup (the standard pickup) at a car pump. P3, P4, P5, P7 and both diesel lanes stay
-- free for players: the lanes a rig can reach from either direction. Parked props: anchored, no seats
-- or scripts, Operational false.
----------------------------------------------------------------------------------------------------
-- A sleeper rig (VehicleKit: the sleeper tractor in `colour`, the 53-ft dry van with `livery` or
-- plain) drawn up to the front of lane `lane`, 3 short of its end, facing north.
local function sleeperRig(parent, lane, colour, livery)
	local r = VK.rig(VK.sleeperTractor({ paint = colour }), VK.dryVan53({ livery = livery }), "SleeperRig" .. lane)
	r:PivotTo(CFrame.new(LANES[lane].x, Y, LANE_Z0 + 3 + r:GetAttribute("Length") / 2))
	r:SetAttribute("Vehicle", "Sleeper tractor and 53-ft dry van")
	r:SetAttribute("Lane", LANES[lane].name)
	if not livery then r:SetAttribute("Livery", "None (a visiting driver's)") end
	r.Parent = parent
	return r
end

-- The standard pickup (ReplicatedStorage.Vehicles.Pickup, 20.15 long) in its own paint, its rear
-- bumper at `rearAt`, its front facing `facing`; one invisible box collides (as Sawyer's).
local function pickup(parent, rearAt, facing)
	local vs = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	local src = vs and vs:FindFirstChild("Pickup")
	if not src then
		warn("[TravelCenter] missing the game's pickup")
		return nil
	end
	local v = src:Clone()
	for _, d in v:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
		elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") or d:IsA("Seat") then
			d:Destroy()
		end
	end
	v:PivotTo(CFrame.lookAt(rearAt, rearAt + facing))
	local cf, size = v:GetBoundingBox()
	local back = (cf.Position - rearAt):Dot(facing) - size.Z / 2
	v:PivotTo(v:GetPivot() - facing * back)
	v.Name = "Pickup"
	v:SetAttribute("Vehicle", "Standard pickup")
	v:SetAttribute("Livery", "None (a customer's)")
	v:SetAttribute("Operational", false)
	v.Parent = parent
	cf, size = v:GetBoundingBox()
	local col = Build.part(v, "PickupCollider", V(size.X - 1.3, size.Y - 1.0, size.Z - 0.6), cf * CFrame.new(0, 0.2, 0), { transparency = 1, collide = true, shadow = false })
	col.CanQuery = false
	return v
end

function TC.vehicles()
	local m = section("Vehicles")
	-- three sleeper rigs drawn up to the front of their lanes (in from the apron, facing north)
	sleeperRig(m, 1, "White")
	sleeperRig(m, 2, "Blue")
	sleeperRig(m, 6, "Red", "Keystone")
	-- a pickup at the east pump of the second car island (cars run south through the pumps)
	local b = CAR_ISLANDS[2]
	pickup(m, V((b.x1 + CANOPY.x1) / 2, Y, b.z0 - 0.5), V(0, 0, 1))
	print("[TravelCenter] Vehicles: sleeper rigs in lanes P1, P2 and P6, a pickup at a car pump")
	return m
end

----------------------------------------------------------------------------------------------------
-- The library (approved 2026-12-18): the Travel Center's reusable fixtures, signs and fuel pieces,
-- copied from the built site into the asset store for later stores, gas stations and truck stops.
--   require(kit.TravelCenter).saveLibrary(game.ServerStorage.GrindLineAssets)
-- Each copy: its pivot at the base centre, moved to the origin; the station attributes taken off
-- (a new site gives its own); `Source`, `LibraryKind`, `About`, `Uses` and `FirstUsed` set.
----------------------------------------------------------------------------------------------------
local LIBRARY = {
	{ "TCCarCanopy", { "Fuel", "CarCanopy" }, "Fuel", "Car fuel canopy, 14.5 clear, 2 islands, 4 pumps" },
	{ "TCDieselCanopy", { "Fuel", "DieselCanopy" }, "Fuel", "Truck diesel canopy, 17 clear, 3 islands, DEF" },
	{ "TCCarDispenser", { "Fuel", "CarCanopy", "Dispenser" }, "Fuel", "Car fuel dispenser" },
	{ "TCDieselDispenser", { "Fuel", "DieselCanopy", "Dispenser" }, "Fuel", "Truck diesel dispenser, set by a rig's tanks" },
	{ "TCDEFDispenser", { "Fuel", "DieselCanopy", "DEFDispenser" }, "Fuel", "DEF (diesel exhaust fluid) dispenser for trucks" },
	{ "TCPriceSign", { "Signs", "PriceSign" }, "Sign", "Fuel price sign on timber posts, no prices yet" },
	{ "TCMonumentSign", { "Signs", "MonumentSign" }, "Sign", "Stone-and-timber entrance sign (re-letter it)" },
	{ "TCLaneBoard", { "Signs", "LaneBoard" }, "Sign", "Truss board over nine truck lanes, 16.2 clear" },
	{ "TCSignNoTrucks40", { "Signs", "TruckRouteSign" }, "Sign", "Road sign on a post: NO TRUCKS OVER 40 FT" },
	{ "TCSignTrucksEntering", { "Signs", "TrucksEnteringSign" }, "Sign", "Road sign: truck diamond over an ENTERING plaque" },
	{ "TCSignCarsOnly", { "Signs", "CarsOnlySign" }, "Sign", "Lot sign: CARS ONLY (re-letter for another site)" },
	{ "TCSignTruckExit", { "Signs", "TruckExitSign" }, "Sign", "Lot sign: DO NOT ENTER one way, TRUCK EXIT" },
	{ "TCSignAccessibleParking", { "Signs", "AccessibleSign" }, "Sign", "Blue sign: ACCESSIBLE PARKING, van accessible" },
	{ "TCFloodPole", { "Lights", "FloodPole" }, "Light", "LED flood pole, 24 high, one light, no shadows" },
	{ "TCGondola", { "Interior", "Shop", "Gondola" }, "Store", "Store gondola run, 12.2 long, stocked, end caps" },
	{ "TCCheckout", { "Interior", "Shop", "Checkout" }, "Store", "Checkout: counter, two tills, back counter" },
	{ "TCCoffeeBar", { "Interior", "Shop", "CoffeeBar" }, "Store", "Coffee bar: brewers, soda fountain, menu, 11.7" },
	{ "TCCoolerWall", { "Interior", "Shop", "Coolers" }, "Store", "Drinks cooler wall: three coolers, 18 long" },
	{ "TCShowerRoom", { "Interior", "Washrooms", "ShowerRoom" }, "Washroom", "Shower room: shower, toilet, vanity, working door" },
	{ "TCRestroomTwoStall", { "Interior", "Washrooms", "MenRestroom" }, "Washroom", "Two-stall restroom, vanity, dryer, working doors" },
	{ "TCStockShelving", { "Interior", "BackOffice", "StockShelving" }, "Storage", "Stock room shelving with boxed goods" },
	{ "TCOfficeDesk", { "Interior", "BackOffice", "Desk" }, "Office", "Office desk" },
	{ "TCFoldingCounter", { "Interior", "Lounge", "FoldingCounter" }, "Laundry", "Laundry folding counter" },
}

function TC.saveLibrary(lib)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local mr = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("MotorRow")
	local tc = mr and mr:FindFirstChild("TravelCenter")
	assert(tc and lib, "saveLibrary: build the Travel Center first, and pass the library folder")
	local saved = {}
	for _, e in LIBRARY do
		local src = tc
		for _, n in e[2] do src = src and src:FindFirstChild(n) end
		if src then
			local old = lib:FindFirstChild(e[1])
			if old then old:Destroy() end
			local c = src:Clone()
			c.Name = e[1]
			for _, d in { c, table.unpack(c:GetDescendants()) } do
				for _, a in { "Station", "StationNumber", "Area", "PlannedJobType" } do
					if d:GetAttribute(a) ~= nil then d:SetAttribute(a, nil) end
				end
			end
			c:SetAttribute("Source", "WestbridgeTravelCenter")
			c:SetAttribute("LibraryKind", e[3])
			c:SetAttribute("About", e[4])
			c:SetAttribute("Uses", "Travel centers, gas stations, stores")
			c:SetAttribute("FirstUsed", "Westbridge Travel Center")
			-- the pivot from the world box (a model's own pivot may be tilted, as the diamond sign's)
			local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") then
					local cf, s = d.CFrame, d.Size / 2
					local r, u, k = cf.RightVector, cf.UpVector, cf.LookVector
					local ext = V(
						math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(k.X) * s.Z,
						math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(k.Y) * s.Z,
						math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(k.Z) * s.Z
					)
					lo, hi = lo:Min(cf.Position - ext), hi:Max(cf.Position + ext)
				end
			end
			c.WorldPivot = CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
			c:PivotTo(CFrame.new())
			c.Parent = lib
			table.insert(saved, e[1])
		else
			warn("[TravelCenter] library: missing " .. table.concat(e[2], "."))
		end
	end
	return saved
end

local SECTIONS = {
	Site = TC.site,
	Fuel = TC.fuel,
	Store = TC.store,
	Interior = TC.interior,
	Lights = TC.lights,
	Signs = TC.signs,
	Vehicles = TC.vehicles,
}

function TC.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	if LIGHTS > 0 then print(string.format("[TravelCenter] %s: %d light(s)", name, LIGHTS)) end
	return m, WB.finish(m)
end

return TC
