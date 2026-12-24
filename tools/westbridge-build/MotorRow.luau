--!nocheck
-- (Milestone 12.4) Motor Row: the seven businesses between the Commons, Gateway Drive, Commerce Way
-- and the east side of Westbridge Loop, and the strip east of the Loop. The revised site plan, the
-- truck entrance and the clearance checks were approved 2026-12-17 (docs/world/MOTOR_ROW_PLAN.md,
-- pictures 22 to 24; tools/westbridge-plan/motor-row-plan.luau holds the approved geometry, and the
-- truck checks are tools/westbridge-plan/motor-row-checks.luau, motor-row-commercial.luau and
-- motor-row-entrance.luau). Each business is built and sent for review on its own, as Commerce
-- Park's were.
--
-- Sections, in Workspace.Westbridge.MotorRow, run in this order:
--   Greybox  sets the old greybox sites 11 to 14 aside (ServerStorage.GreyboxReplaced.MotorRow);
--            they were the old four-site concept and don't match the seven lots
--   Streets  the street works the businesses share (after CommercePark Roads and Walks):
--            - new sidewalks on both sides of the Loop's east side (5 wide, like the others)
--            - the Travel Center's corner at Gateway Drive x the Loop: the kerb for cars at radius
--              20, a mountable truck apron (red-brown setts, 0.25 high, a light kerb line along
--              its edge) out to radius 40 for town trucks' trailers turning right onto Gateway
--              Drive, the sidewalk carried round behind the apron, raised as usual
--            - the crossing over the Loop just north of the apron, with curb ramps at both ends
--            - the Loop's southbound stop line moved back behind the crossing (z -499.4), and
--              Gateway Drive's eastbound stop line set back to x 518 (54 from the corner), so a
--              truck turning right has room (approved 2026-12-17)
--            - street-name signs in Maplewood's style at the three corners
--            The signals, the keep-clear box and the connector's stop line come with the Eastgate
--            Connector (approved, later). Each business's Site section cuts its own driveways.
--   CommerceCrossing  the Commerce Way corner and the second crossing over the Loop's east side,
--            after Streets. Rounded 2026-12-18 (approved): the Travel Center's corner kerb at
--            radius 20, Commerce Way's walk, its eastbound bike lane and the line beside it carried
--            round the curve; the crossing (curb ramps at both ends, a level landing behind each)
--            where the curve ends, z -738..-733, with the Travel Center's truck exit just south of
--            it; the stop lines set back for a box truck or the tow truck turning (the Loop's
--            northbound one at z -710, Commerce Way's eastbound one at x 547). Day cabs with pups
--            keep to Gateway Drive. Checks: tools/westbridge-plan/motor-row-cw-corner.luau (the
--            vehicles as built) and motor-row-tc-exit.luau (every truck out of every lane).
--   Boundaries  the greybox's purple district lines taken off beside finished Motor Row sites (the
--            user, 2026-12-18): each line is set aside whole (ServerStorage.GreyboxReplaced.MotorRow)
--            and put back only where the land beside it is still unbuilt. Add a span to CLEARED as
--            each business is finished, and run it again.
--   RoadEnd  the sidewalk carried round Gateway Drive's east end, from the Loop's east walk by the
--            Auto Spa to Gateway Drive's south walk (Julie, 2026-12-24: "fix the sidwalk and purple
--            line next to the autospa"). Taken out when the Eastgate Connector is built.
-- Grind Line Test ONLY (asserts the place id). No JobType anywhere. Run: README.md.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)

local MR = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local Y, WALKY = 0.2, 0.8 -- the road's top; the sidewalks' top
local APRON_Y = 0.45 -- the mountable truck apron's top: 0.25 over the road, 0.35 under the walk
local PAINT = L.paint
local SIDE = 5 -- sidewalks are 5 wide

-- The Travel Center's corner (MOTOR_ROW_PLAN.md section 5): the kerbs meet at (572, -451)
local CX, CZ = 572, -451
local R_CARS, R_APRON = 20, 40
local STOP_GATEWAY_EB = 518 -- Gateway Drive's eastbound stop line (x)
local STOP_LOOP_SB = -499.4 -- the Loop's southbound stop line (its south edge)
local XING = { z0 = -497, z1 = -491 } -- the crossing over the Loop, just north of the apron
-- The Commerce Way corner (rounded 2026-12-18, approved): the kerb at radius 20 round (552, -734), from
-- Commerce Way's south kerb (552, -754) to the Loop's west kerb (572, -734); the crossing over the Loop
-- where the curve ends, the Travel Center's truck exit just south of it (tools/westbridge-plan:
-- motor-row-cw-corner.luau for the turns, motor-row-tc-exit.luau for the exit)
local R_CW = 20
local CWX, CWZ = CX - R_CW, -754 + R_CW -- the curve's centre (552, -734)
local CW_WALK = { z0 = -754, z1 = -749 } -- Commerce Way's south sidewalk
local XING_CW = { z0 = -738, z1 = -733 } -- the crossing over the Loop at Commerce Way
local STOP_LOOP_NB = -710 -- the Loop's northbound stop line at Commerce Way (its south edge)
local STOP_CW_EB = 547 -- Commerce Way's eastbound stop line (its west edge), across the bike lane too

-- looks
local APRON = { color = rgb(140, 84, 66), finish = { material = Enum.Material.Cobblestone } } -- red-brown setts: not the walk's grey, not the road's charcoal, not the plazas' brick
local KERB = { color = rgb(206, 204, 198), finish = { material = Enum.Material.Concrete } } -- the light kerb line along the apron's edge

-- Maplewood's street-sign colours and lettering (as Streets.luau's)
local BLADE = { color = rgb(30, 86, 62), finish = { material = Enum.Material.SmoothPlastic } }
local POST = L.metal
local LETTER = rgb(236, 234, 228)
local SIGNFONT = Font.fromEnum(Enum.Font.BuilderSansBold)

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	return wb:FindFirstChild("MotorRow") or Build.model(wb, "MotorRow", { Area = "Motor Row" })
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(r, name)
end

-- A world box between two corners (in either order).
local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

-- A ramp (a WedgePart) over x0..x1, z0..z1 from y0 up to y1, its tall end towards dir (N, S, E, W).
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, dir, look)
	local w, d = x1 - x0, z1 - z0
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

-- Points on a circle of radius r round (cx, cz), from angle t0 to t1 (radians; 0 is +X, pi/2 +Z).
local function arc(cx, cz, r, t0, t1, steps)
	local pts = {}
	for i = 0, steps do
		local t = t0 + (t1 - t0) * i / steps
		table.insert(pts, { cx + r * math.cos(t), cz + r * math.sin(t) })
	end
	return pts
end

-- A polyline resampled to n + 1 points evenly along its length.
local function resample(pts, n)
	local lens, total = { 0 }, 0
	for i = 2, #pts do
		total += math.sqrt((pts[i][1] - pts[i - 1][1]) ^ 2 + (pts[i][2] - pts[i - 1][2]) ^ 2)
		lens[i] = total
	end
	local out, j = {}, 2
	for k = 0, n do
		local s = total * k / n
		while j < #pts and lens[j] < s do j += 1 end
		local a = (s - lens[j - 1]) / math.max(lens[j] - lens[j - 1], 1e-9)
		a = math.clamp(a, 0, 1)
		table.insert(out, { pts[j - 1][1] + (pts[j][1] - pts[j - 1][1]) * a, pts[j - 1][2] + (pts[j][2] - pts[j - 1][2]) * a })
	end
	return out
end

-- The flat strip between two polylines of the same length (paired point by point), y0..y1.
local function band(parent, name, outer, inner, y0, y1, look)
	local m = WB.model(parent, name)
	local ym = (y0 + y1) / 2
	local function P(p) return V(p[1], ym, p[2]) end
	local function tri(a, b, c)
		if math.abs((b - a):Cross(c - a).Y) > 0.02 then WB.triangle(m, name, a, b, c, y1 - y0, look) end
	end
	for i = 1, #outer - 1 do
		tri(P(outer[i]), P(outer[i + 1]), P(inner[i + 1]))
		tri(P(outer[i]), P(inner[i + 1]), P(inner[i]))
	end
	return m
end

-- A flat fan from a hub point over a list of points, y0..y1.
local function fan(parent, name, hub, pts, y0, y1, look)
	local m = WB.model(parent, name)
	local ym = (y0 + y1) / 2
	local h = V(hub[1], ym, hub[2])
	for i = 1, #pts - 1 do
		local a, b = V(pts[i][1], ym, pts[i][2]), V(pts[i + 1][1], ym, pts[i + 1][2])
		if math.abs((a - h):Cross(b - h).Y) > 0.02 then WB.triangle(m, name, h, a, b, y1 - y0, look) end
	end
	return m
end

-- One street-sign blade (Streets.luau's), and the sign: a post on the walk, two blades.
local function blade(parent, x, z, alongX, len, y, text)
	local h, t = len / 2, 0.1
	local b = alongX and WB.rect(parent, "Blade", x - h, z - t, x + h, z + t, y, y + 1.8, BLADE)
		or WB.rect(parent, "Blade", x - t, z - h, x + t, z + h, y, y + 1.8, BLADE)
	for _, face in alongX and { Enum.NormalId.Front, Enum.NormalId.Back } or { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Sign"
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0
		gui.Parent = b
		local label = Instance.new("TextLabel")
		label.Name = "Text"
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.04, 0.15)
		label.Size = UDim2.fromScale(0.92, 0.7)
		label.FontFace = SIGNFONT
		label.TextScaled = true
		label.TextColor3 = LETTER
		label.Text = text
		label.Parent = gui
	end
	b.CanCollide = false
	return b
end
local function streetSign(parent, x, z, lower, upper)
	local y0 = WALKY
	local s = WB.model(parent, "StreetSign", { Streets = lower[1] .. " / " .. upper[1] })
	WB.disc(s, "Post", V(x, 0, z), 0.25, y0, y0 + 8.6, POST)
	WB.rect(s, "Fitting", x - 0.35, z - 0.35, x + 0.35, z + 0.35, y0 + 8.6, y0 + 8.8, POST)
	blade(s, x, z, lower[2], lower[3], y0 + 8.8, lower[1])
	WB.rect(s, "Fitting", x - 0.28, z - 0.28, x + 0.28, z + 0.28, y0 + 10.6, y0 + 10.8, POST)
	blade(s, x, z, upper[2], upper[3], y0 + 10.8, upper[1])
	WB.rect(s, "Cap", x - 0.22, z - 0.22, x + 0.22, z + 0.22, y0 + 12.6, y0 + 12.75, POST)
	return s
end
local GATEWAY = { "Gateway Dr", true, 8 }
local COMMERCE = { "Commerce Way", true, 9 }
local LOOP = { "Westbridge Loop", false, 10 }

-- A Commerce Park piece (name, near x/z) in a container.
local function find(container, name, x, z)
	if not container then return nil end
	for _, o in container:GetChildren() do
		if o.Name == name then
			local p = o:IsA("Model") and o:GetBoundingBox().Position or o.Position
			if math.abs(p.X - x) < 1 and math.abs(p.Z - z) < 1 then return o end
		end
	end
	return nil
end

-- A piece set aside (ServerStorage.GreyboxReplaced.MotorRow), in place of an earlier copy with the
-- same key, so a rerun doesn't stack copies.
local function setAside(inst, key)
	if not inst then return 0 end
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	local g = keep and keep:FindFirstChild("MotorRow")
	if g then
		for _, o in g:GetChildren() do
			if o:GetAttribute("MotorRowKey") == key then o:Destroy() end
		end
	end
	inst:SetAttribute("MotorRowKey", key)
	WB.setAside(inst, "MotorRow")
	return 1
end

----------------------------------------------------------------------------------------------------
-- Greybox: the old sites 11 to 14 set aside
----------------------------------------------------------------------------------------------------
function MR.greybox()
	local sites = workspace:FindFirstChild("WestbridgeGreybox") and workspace.WestbridgeGreybox:FindFirstChild("Sites")
	local n = 0
	for _, name in { "11 Car dealership", "12 Commercial vehicle dealer", "13 Auto service and detailing", "14 Fuel station and car wash" } do
		n += setAside(sites and sites:FindFirstChild(name), "Site " .. name)
	end
	print(string.format("[MotorRow] Greybox: %d old sites set aside (ServerStorage.GreyboxReplaced.MotorRow)", n))
	return nil
end

----------------------------------------------------------------------------------------------------
-- Streets
----------------------------------------------------------------------------------------------------
function MR.streets()
	local cp = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("CommercePark")
	assert(cp and cp:FindFirstChild("Walks") and cp:FindFirstChild("Roads"), "Streets: build CommercePark Roads and Walks first")
	local m = section("Streets")
	local n = 0

	-- 1. Gateway Drive's north sidewalk stops where the corner's curve starts (x 532); its first size
	-- and place are kept in attributes, so a rerun starts from the sidewalk as Walks built it
	for _, p in cp.Walks:GetChildren() do
		if p.Name == "Sidewalk" and p:IsA("BasePart") then
			local s, c = p:GetAttribute("MotorRowSize") or p.Size, p:GetAttribute("MotorRowPosition") or p.Position
			if math.abs(c.Z - (CZ - SIDE / 2)) < 0.1 and c.X + s.X / 2 > CX - 1 then
				p:SetAttribute("MotorRowSize", s)
				p:SetAttribute("MotorRowPosition", c)
				local a0, a1 = c.X - s.X / 2, CX - R_APRON
				p.Size = V(a1 - a0, s.Y, s.Z)
				p.Position = V((a0 + a1) / 2, c.Y, c.Z)
				n += 1
			end
		end
	end
	assert(n == 1, "Streets: Gateway Drive's north sidewalk not found")

	-- 2. the corner. Its centre lines: the apron's curve round (532, -491), the cars' kerb round
	-- (552, -471). From the road: the corner's asphalt to the cars' kerb (radius 20), the apron from
	-- there to radius 40, the sidewalk from 40 in to 35 (Gateway's walk round to the Loop's)
	local corner = WB.model(m, "Corner", { CarsKerbRadius = R_CARS, TruckApronRadius = R_APRON })
	local ax, az = CX - R_APRON, CZ - R_APRON
	local kx, kz = CX - R_CARS, CZ - R_CARS
	local N = 24
	local outer = arc(ax, az, R_APRON, math.pi / 2, 0, N) -- (532, -451) round to (572, -491)
	local walkIn = arc(ax, az, R_APRON - SIDE, math.pi / 2, 0, N)
	local kerbArc = arc(kx, kz, R_CARS, math.pi / 2, 0, 16) -- (552, -451) round to (572, -471)
	local inner = { { ax, CZ } }
	for _, p in kerbArc do table.insert(inner, p) end
	table.insert(inner, { CX, az })
	inner = resample(inner, N)
	fan(corner, "Asphalt", { CX, CZ }, kerbArc, 0, Y, L.asphalt)
	band(corner, "TruckApron", outer, inner, 0, APRON_Y, APRON)
	-- the light kerb line along the apron's road edge (the cars' kerb), 0.5 wide on the apron, flush with
	-- its top
	local kerbIn = arc(kx, kz, R_CARS - 0.5, math.pi / 2, 0, 16)
	band(corner, "MountableKerb", kerbIn, kerbArc, APRON_Y - 0.01, APRON_Y + 0.02, KERB)
	band(corner, "Sidewalk", outer, walkIn, 0, WALKY, L.walk)
	n = 0

	-- 3. the sidewalks along the Loop's east side, the crossing's ramps let into them
	local walks = WB.model(m, "Sidewalks")
	local WX = { x0 = CX - SIDE, x1 = CX } -- the west walk (the Travel Center's side)
	local EX = { x0 = 594, x1 = 594 + SIDE } -- the east walk (the Spa's and Commercial Motors' side)
	local RAMPD = 2.5
	-- (north of Commerce Way's crossing the west walk is CommerceCrossing's: round the corner's curve)
	R(walks, "Sidewalk", WX.x0, XING_CW.z1, WX.x1, XING.z0, 0, WALKY, L.walk)
	R(walks, "Sidewalk", WX.x0, XING.z0, WX.x1 - RAMPD, XING.z1, 0, WALKY, L.walk)
	R(walks, "RampBase", WX.x1 - RAMPD, XING.z0, WX.x1, XING.z1, 0, Y, L.walk)
	ramp(walks, "CurbRamp", WX.x1 - RAMPD, XING.z0, WX.x1, XING.z1, Y, WALKY, "W", L.walk)
	R(walks, "Sidewalk", EX.x0, CW_WALK.z0, EX.x1, XING_CW.z0, 0, WALKY, L.walk) -- (from Commerce Way's kerb line; CommerceCrossing's ramp between)
	R(walks, "Sidewalk", EX.x0, XING_CW.z1, EX.x1, XING.z0, 0, WALKY, L.walk)
	R(walks, "Sidewalk", EX.x0 + RAMPD, XING.z0, EX.x1, XING.z1, 0, WALKY, L.walk)
	R(walks, "RampBase", EX.x0, XING.z0, EX.x0 + RAMPD, XING.z1, 0, Y, L.walk)
	ramp(walks, "CurbRamp", EX.x0, XING.z0, EX.x0 + RAMPD, XING.z1, Y, WALKY, "E", L.walk)
	R(walks, "Sidewalk", EX.x0, XING.z1, EX.x1, -456, 0, WALKY, L.walk)

	-- 4. the crossing's stripes (2 wide, 4 apart, 2 short of each kerb)
	local xw = WB.model(m, "Crosswalk", { Crossing = "Westbridge Loop at the Travel Center" })
	for x = CX + 3, 594 - 3, 4 do R(xw, "Stripe", x - 1, XING.z0, x + 1, XING.z1, Y, Y + 0.03, PAINT) end

	-- 5. stop lines: the Loop's southbound one moves back behind the crossing; Gateway Drive's
	-- eastbound lane gets one at x 518, 54 back from the corner, across its bike lane too (bikes wait
	-- behind it as well; a hair above the lane lines it crosses)
	local stops = cp.Roads:FindFirstChild("StopLines")
	n += setAside(find(stops, "StopLine", 577.5, -452.4), "StopLineLoopSouthbound")
	local sl = WB.model(m, "StopLines")
	R(sl, "StopLine", CX, STOP_LOOP_SB - 0.8, 583, STOP_LOOP_SB, Y, Y + 0.03, PAINT):SetAttribute("Approach", "Westbridge Loop southbound")
	R(sl, "StopLine", STOP_GATEWAY_EB - 0.4, -434.4, STOP_GATEWAY_EB + 0.4, -419, Y, Y + 0.035, PAINT):SetAttribute("Approach", "Gateway Drive eastbound (set back for trucks)")

	-- 6. street-name signs at the back of each corner's sidewalk
	local signs = WB.model(m, "Signs")
	local t = math.pi / 4
	streetSign(signs, ax + (R_APRON - SIDE + 0.5) * math.cos(t), az + (R_APRON - SIDE + 0.5) * math.sin(t), GATEWAY, LOOP) -- the Travel Center's corner
	streetSign(signs, CWX + (R_CW - SIDE + 0.5) * math.cos(-t), CWZ + (R_CW - SIDE + 0.5) * math.sin(-t), COMMERCE, LOOP) -- Commerce Way x the Loop: the Travel Center's corner (at the back of the curve's walk)
	streetSign(signs, EX.x1 - 0.5, -749 + 0.5, COMMERCE, LOOP) -- and Commercial Motors' corner (the walk's end)

	print(string.format("[MotorRow] Streets: built; %d Commerce Park piece(s) set aside", n))
	return m
end

----------------------------------------------------------------------------------------------------
-- CommerceCrossing: the crossing over the Loop at Commerce Way
----------------------------------------------------------------------------------------------------
function MR.commerceCrossing()
	local cp = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("CommercePark")
	assert(cp and cp:FindFirstChild("Walks") and cp:FindFirstChild("Roads"), "CommerceCrossing: build CommercePark Roads and Walks first")
	assert(root():FindFirstChild("Streets"), "CommerceCrossing: build Streets first")
	local m = section("CommerceCrossing")
	local z0, z1 = XING_CW.z0, XING_CW.z1
	local RAMPD = 2.5
	local EX0 = 594 -- the Loop's east kerb
	local N = 16

	-- 1. Commerce Way's south sidewalk, its eastbound bike lane and the line beside it stop where the
	-- corner's curve starts (x 552); their first sizes and places are kept in attributes (as Gateway
	-- Drive's walk), so a rerun starts from them as Commerce Park built them
	local function trim(container, name, zc, what)
		local n = 0
		for _, p in container:GetChildren() do
			if p.Name == name and p:IsA("BasePart") then
				local s, c = p:GetAttribute("MotorRowSize") or p.Size, p:GetAttribute("MotorRowPosition") or p.Position
				if math.abs(c.Z - zc) < 0.1 and math.abs(c.X + s.X / 2 - CX) < 3 then
					p:SetAttribute("MotorRowSize", s)
					p:SetAttribute("MotorRowPosition", c)
					local a0 = c.X - s.X / 2
					p.Size = V(CWX - a0, s.Y, s.Z)
					p.Position = V((a0 + CWX) / 2, c.Y, c.Z)
					n += 1
				end
			end
		end
		assert(n == 1, "CommerceCrossing: " .. what .. " not found")
	end
	trim(cp.Walks, "Sidewalk", (CW_WALK.z0 + CW_WALK.z1) / 2, "Commerce Way's south sidewalk")
	local cw = cp.Roads:FindFirstChild("CommerceWay")
	assert(cw, "CommerceCrossing: Commerce Way's road not found")
	trim(cw, "BikeLane", -756, "Commerce Way's eastbound bike lane")
	trim(cw, "EdgeLine", -758.2, "the line beside it")
	local function lookOf(name, zc)
		for _, p in cw:GetChildren() do
			if p.Name == name and p:IsA("BasePart") and math.abs(p.Position.Z - zc) < 0.1 then
				return { color = p.Color, finish = { material = p.Material } }, p.Position.Y - p.Size.Y / 2, p.Position.Y + p.Size.Y / 2
			end
		end
		error("CommerceCrossing: " .. name .. " not found")
	end

	-- 2. the corner: asphalt out to the new kerb (radius 20), and the walk round it (radius 15 to 20)
	-- from Commerce Way's walk to the Loop's west walk. The walk's band ends at the crossing (z -738);
	-- a level landing beside the curb ramp takes it on to the Loop's walk at z -733
	local corner = WB.model(m, "Corner", { KerbRadius = R_CW })
	local function arcTo(r, zEnd, n)
		return arc(CWX, CWZ, r, -math.pi / 2, math.asin((zEnd - CWZ) / r), n)
	end
	fan(corner, "Asphalt", { CX, CW_WALK.z0 }, arc(CWX, CWZ, R_CW, -math.pi / 2, 0, N), 0, Y, L.asphalt)
	band(corner, "Sidewalk", arcTo(R_CW, z0, N), arcTo(R_CW - SIDE, z0, N), 0, WALKY, L.walk)
	-- the bike lane and its line carried round the curve to the crossing, so a rider keeps to the
	-- kerb turning right onto the Loop
	local bikeLook, by0, by1 = lookOf("BikeLane", -756)
	local lineLook, ly0, ly1 = lookOf("EdgeLine", -758.2)
	band(corner, "BikeLane", arcTo(R_CW + 4, z0 - 1, N), arcTo(R_CW, z0 - 1, N), by0, by1, bikeLook)
	band(corner, "EdgeLine", arcTo(R_CW + 4.4, z0 - 1, N), arcTo(R_CW + 4, z0 - 1, N), ly0, ly1, lineLook)

	-- 3. the curb ramps, the walk's full depth, their foot on the kerb (as the other crossings'): the
	-- west one with a level landing behind it (the Travel Center's side), the east one let into the
	-- Loop's east walk with a landing beside it
	local walks = WB.model(m, "Sidewalks")
	R(walks, "Sidewalk", CX - SIDE, z0, CX - RAMPD, z1, 0, WALKY, L.walk)
	R(walks, "RampBase", CX - RAMPD, z0, CX, z1, 0, Y, L.walk)
	ramp(walks, "CurbRamp", CX - RAMPD, z0, CX, z1, Y, WALKY, "W", L.walk)
	R(walks, "Sidewalk", EX0 + RAMPD, z0, EX0 + SIDE, z1, 0, WALKY, L.walk)
	R(walks, "RampBase", EX0, z0, EX0 + RAMPD, z1, 0, Y, L.walk)
	ramp(walks, "CurbRamp", EX0, z0, EX0 + RAMPD, z1, Y, WALKY, "E", L.walk)

	-- 4. the stripes (2 wide, 4 apart, 2 short of each kerb)
	local xw = WB.model(m, "Crosswalk", { Crossing = "Westbridge Loop at Commerce Way" })
	for x = CX + 3, EX0 - 3, 4 do R(xw, "Stripe", x - 1, z0, x + 1, z1, Y, Y + 0.03, PAINT) end

	-- 5. stop lines, set back so a box truck or the tow truck turning right off Commerce Way, which
	-- uses the northbound lane as far as z -715.6, passes 3 clear of a car waiting at the Loop's line;
	-- and one turning left out of the Loop, which uses the eastbound lane from x 565.6, passes 4
	-- clear of a car at Commerce Way's (motor-row-cw-corner.luau, the vehicles as built)
	local stops = cp.Roads:FindFirstChild("StopLines")
	local k = setAside(find(stops, "StopLine", 588.5, -752.6), "StopLineLoopNorthboundCW")
	local sl = WB.model(m, "StopLines")
	R(sl, "StopLine", CX + 11, STOP_LOOP_NB - 0.8, EX0, STOP_LOOP_NB, Y, Y + 0.03, PAINT):SetAttribute("Approach", "Westbridge Loop northbound (set back for turns)")
	R(sl, "StopLine", STOP_CW_EB, -769.4, STOP_CW_EB + 0.8, CW_WALK.z0, Y, Y + 0.035, PAINT):SetAttribute("Approach", "Commerce Way eastbound (set back for turns)")

	print(string.format("[MotorRow] CommerceCrossing: the corner rounded (radius %d), the crossing at z %d..%d; Commerce Way's walk and bike lane trimmed; %d stop line set aside", R_CW, z0, z1, k))
	return m
end

----------------------------------------------------------------------------------------------------
-- Boundaries: the purple district lines off the finished sites
----------------------------------------------------------------------------------------------------
-- { key, the whole line's centre (x, z), runs along X, the spans cleared along it }
local CLEARED = {
	{ "Boundary east (x 600)", 599.5, -890, false, { { -754, -566 }, { -566, -414 } } }, -- Commercial Motors' frontage, to the crossing's landing; the Auto Spa's, up to the road's end (2026-12-24)
	{ "Boundary north (z -414)", 400, -413.5, true, { { 200, 285 }, { 285, 361 }, { 361, 600 } } }, -- Premier Automotive's frontage (from the district's west end, x 200) and Economy Motors' (2026-12-18); the Travel Center and its corner
}

function MR.boundaries()
	local gb = workspace:FindFirstChild("WestbridgeGreybox")
	local districts = gb and gb:FindFirstChild("Districts")
	if not districts then return nil end
	local function kept(key)
		local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
		local g = keep and keep:FindFirstChild("MotorRow")
		if not g then return nil end
		for _, o in g:GetChildren() do
			if o:GetAttribute("MotorRowKey") == key then return o end
		end
		return nil
	end
	local lines, pieces = 0, 0
	for _, c in CLEARED do
		local key, alongX, spans = c[1], c[4], c[5]
		-- the whole line: set aside on the first run, found there afterwards
		local whole = kept(key)
		if not whole then
			setAside(find(districts, "Boundary", c[2], c[3]), key)
			whole = kept(key)
		end
		for _, o in districts:GetChildren() do -- the pieces an earlier run put back
			if o:GetAttribute("BoundaryOf") == key then o:Destroy() end
		end
		if whole then
			lines += 1
			local p, s = whole.Position, whole.Size
			local half = (if alongX then s.X else s.Z) / 2
			local mid0 = if alongX then p.X else p.Z
			local rest = { { mid0 - half, mid0 + half } }
			for _, sp in spans do -- what's left once each cleared span is taken out
				local nxt = {}
				for _, r in rest do
					if sp[2] <= r[1] or sp[1] >= r[2] then
						table.insert(nxt, r)
					else
						if sp[1] > r[1] then table.insert(nxt, { r[1], sp[1] }) end
						if sp[2] < r[2] then table.insert(nxt, { sp[2], r[2] }) end
					end
				end
				rest = nxt
			end
			for _, r in rest do
				local piece = whole:Clone()
				piece:SetAttribute("MotorRowKey", nil)
				piece:SetAttribute("BoundaryOf", key)
				local len, mid = r[2] - r[1], (r[1] + r[2]) / 2
				if alongX then
					piece.Size = Vector3.new(len, s.Y, s.Z)
					piece.CFrame = CFrame.new(mid, p.Y, p.Z)
				else
					piece.Size = Vector3.new(s.X, s.Y, len)
					piece.CFrame = CFrame.new(p.X, p.Y, mid)
				end
				piece.Parent = districts
				pieces += 1
			end
		end
	end
	-- the district's plate (the planning film over all of Motor Row), hidden now its seven businesses
	-- are built (2026-12-18), as Entrance hides the Commons', Commerce Park's and the Greenbelt's: the
	-- part stays (its District attribute), its transparency kept in GreyboxTransparency
	local plate = districts:FindFirstChild("Motor Row")
	if plate and plate.Transparency < 1 then
		plate:SetAttribute("GreyboxTransparency", plate.Transparency)
		plate.Transparency = 1
	end
	print(string.format("[MotorRow] Boundaries: %d lines set aside whole, %d pieces put back beside unbuilt land; the district's plate hidden", lines, pieces))
	return nil
end

----------------------------------------------------------------------------------------------------
-- RoadEnd: the sidewalk round Gateway Drive's east end, by the Auto Spa
----------------------------------------------------------------------------------------------------
-- The road stops at x 594 with the Loop's east sidewalk ending at z -456 and Gateway Drive's south one
-- at x 572, bare ground between them. The two walks now meet, level, at the same width.
function MR.roadEnd()
	local m = section("RoadEnd")
	local x0, x1 = 594, 594 + SIDE -- the Loop's east walk, carried on
	local z0, z1 = -419, -419 + SIDE -- Gateway Drive's south walk, carried on
	R(m, "Sidewalk", x0, -456, x1, z1, 0, WALKY, L.walk)
	R(m, "Sidewalk", CX, z0, x0, z1, 0, WALKY, L.walk)
	m:SetAttribute("ReplacedBy", "Eastgate Connector")
	print("[MotorRow] RoadEnd: the sidewalk carried round Gateway Drive's east end")
	return m
end

local SECTIONS = {
	Greybox = MR.greybox,
	Streets = MR.streets,
	CommerceCrossing = MR.commerceCrossing,
	Boundaries = MR.boundaries,
	RoadEnd = MR.roadEnd,
}

function MR.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	local m = f()
	return m, WB.finish(m)
end

return MR
