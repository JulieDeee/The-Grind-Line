--!nocheck
-- Vehicle library measurements, playtest part (docs/world/VEHICLE_LIBRARY.md section 14, "Before-
-- and-after measurements"). The same script gives the "before" and the "after" sets, so they
-- compare like with like. Everything it makes lives only in the playtest; nothing is saved.
--
-- How to run it, in a playtest of Grind Line Test (Studio otherwise free: no one else's playtest):
--   1. SERVER: put this file's text into a ModuleScript `ReplicatedStorage.VehiclePerf` (the MCP's
--      execute_luau can set .Source), then `require(...).templates()`: copies every library vehicle
--      into ReplicatedStorage.VehiclePerfTemplates, so the client can make local copies.
--   2. CLIENT, one call each: `return require(game.ReplicatedStorage.VehiclePerf).vehicle("BoxTruck")`
--      for each vehicle; `.views(1, 5)`, `.views(6, 10)` ... for Motor Row's views; `.memory()`.
--   3. Stop the playtest.
-- Counts that need no playtest are in counts.luau (Edit).
--
-- Each vehicle: one copy, then a row of 20 copies, against the same view empty. Triangles and draw
-- calls from SceneAnalysisService (shadows apart); CPU and GPU frame times averaged over 64 frames
-- from the MicroProfiler (LibMP); memory by category. One vehicle's own frame time is too small to
-- read alone, so the frame times are for 20 copies, divided by 20.

local VP = {}

local RS = game:GetService("ReplicatedStorage")
local FRAMES = 64
local SETTLE = 2 -- seconds for a view to draw before reading it
local SPOT = Vector3.new(0, 1500, 0) -- empty sky: the camera looks up at it, so little else is in view
local MEMORY_TAGS = { "Instances", "PhysicsParts", "GraphicsMeshParts", "GraphicsParts", "GraphicsTexture" }

-- Motor Row's fixed views, the same as tools/westbridge-build/PerfViews.luau's (copied 2026-12-18).
VP.VIEWS = {
	{ "Town line from Maplewood", Vector3.new(10, 7, -215), Vector3.new(14, 4, -300) },
	{ "Travel Center store front", Vector3.new(539, 7, -568), Vector3.new(539, 6, -610) },
	{ "Travel Center store", Vector3.new(561, 8, -606), Vector3.new(520, 3, -640) },
	{ "Commercial Motors from the Loop", Vector3.new(583, 7, -590), Vector3.new(640, 6, -700) },
	{ "Commercial Motors truck shop", Vector3.new(651, 9, -704), Vector3.new(690, 4, -738) },
	{ "Collision & Recovery from Commerce Way", Vector3.new(312, 7, -768), Vector3.new(318, 6, -690) },
	{ "Collision & Recovery repair bays", Vector3.new(304, 8, -696), Vector3.new(330, 3, -660) },
	{ "Collision & Recovery yard", Vector3.new(290, 12, -612), Vector3.new(350, 2, -640) },
	{ "Auto Service from Commerce Way", Vector3.new(244, 7, -768), Vector3.new(250, 6, -690) },
	{ "Auto Service repair bays", Vector3.new(271, 8.5, -670), Vector3.new(236, 3, -686) },
	{ "Auto Service yard", Vector3.new(280, 12, -608), Vector3.new(215, 2, -635) },
	{ "Auto Spa from the Loop", Vector3.new(584, 7, -560), Vector3.new(650, 6, -515) },
	{ "Auto Spa wash tunnel", Vector3.new(684, 13, -530), Vector3.new(686, 4, -497) },
	{ "Auto Spa detailing bays", Vector3.new(640, 9, -480), Vector3.new(660, 3, -505) },
	{ "Economy Motors from Gateway", Vector3.new(362, 7, -440), Vector3.new(318, 5, -520) },
	{ "Economy Motors sales floor", Vector3.new(327.5, 8, -575), Vector3.new(350, 3.5, -586) },
	{ "Economy Motors prep bay", Vector3.new(296, 8, -566), Vector3.new(295, 3.5, -590) },
}

-- SERVER --------------------------------------------------------------------------------------

local function isVehicle(m: Instance): boolean
	if not m:IsA("Model") then
		return false
	end
	local wheels, paint = 0, false
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			paint = paint or d:GetAttribute("Paint") ~= nil
			local n = string.lower(d.Name)
			if string.find(n, "wheel") or string.find(n, "tyre") then
				wheels += 1
			end
		end
	end
	return paint and wheels >= 3
end

function VP.templates(): string
	local folder = RS:FindFirstChild("VehiclePerfTemplates") or Instance.new("Folder")
	folder.Name = "VehiclePerfTemplates"
	folder:ClearAllChildren()
	local names = {}
	local A = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local sources = {}
	for _, m in if A then A:GetChildren() else {} do
		if isVehicle(m) then
			table.insert(sources, { m, m.Name })
		end
	end
	for _, m in if RS:FindFirstChild("Vehicles") then RS.Vehicles:GetChildren() else {} do
		if m:IsA("Model") then
			table.insert(sources, { m, "Traffic" .. m.Name })
		end
	end
	for _, s in sources do
		local c = s[1]:Clone()
		c.Name = s[2]
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
			elseif d:IsA("Script") or d:IsA("LocalScript") then
				d:Destroy()
			end
		end
		c:PivotTo(CFrame.new(0, -5000, 0)) -- out of sight; only the client's copies are seen
		c.Parent = folder
		table.insert(names, s[2])
	end
	folder.Parent = RS
	table.sort(names)
	return #names .. " vehicles: " .. table.concat(names, ", ")
end

-- CLIENT --------------------------------------------------------------------------------------

local sas = game:GetService("SceneAnalysisService")
local Stats = game:GetService("Stats")

local LibMP
local function frameTimes(): (number, number, number)
	LibMP = LibMP or require("@rbx/LibMP")
	LibMP.Control:SetFrameLimit(256)
	LibMP.Control:EnableProfiler(true)
	LibMP.Control:EnableCapture(true)
	local n = 0
	local c = game:GetService("RunService").RenderStepped:Connect(function()
		n += 1
	end)
	while n < FRAMES + 6 do
		task.wait()
	end
	c:Disconnect()
	local s = LibMP.Session.OpenFromBuffer(LibMP.Control:CaptureToBufferSync())
	local g = s:FetchGlobalDesc()
	local hi = s:GetFrameIdMax() - 1 -- the last frame may still be open
	local lo = math.max(s:GetFrameIdMin(), hi - FRAMES + 1)
	local cpu = 0
	for id = lo, hi do
		local f = s:FetchFrameDesc(id)
		cpu += (f.TickEndCpu - f.TickStartCpu) * g.TickToMsCpu
	end
	local frames = hi - lo + 1
	-- the GPU's own work: its top-level scopes, summed (the frames' GPU bounds can be too broad)
	local gpu = -1
	pcall(function()
		local it = s:CreateLogIterator()
		it:Configure({ SkipEvents = true, ThreadIds = { s:GetThreadIdGpu() }, StartFrameId = lo, EndFrameId = hi })
		local st = it:GetState()
		local total = 0
		while it:Step() do
			if st:IsExit() and not st:ThreadStackWasOverflowed() and not st:ThreadStackIsUnderflowed() and st:ThreadStackDepth() == 0 then
				total += st:Timestamp() - it:GetCurrentThreadStackElement(0):EnterTimestamp()
			end
		end
		gpu = total * g.TickToMsGpu / frames
	end)
	return cpu / frames, gpu, frames
end

local function memory(): { [string]: number }
	local m = { Total = Stats:GetTotalMemoryUsageMb() }
	for _, tag in MEMORY_TAGS do
		m[tag] = Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag])
	end
	return m
end

-- one reading of the current view
local function read(withTimes: boolean)
	task.wait(SETTLE)
	local r = { tri = -1, dc = -1, stri = -1, sdc = -1, cpu = -1, gpu = -1, frames = 0 }
	local ok, t = pcall(function()
		return sas:GetTriangleCompositionAsync()
	end)
	if ok then
		local st, sd = 0, 0
		for _, c in t.Children do
			if c.Name == "Shadows" then
				st, sd = c.Sizes.Triangles, c.Sizes.Drawcalls
			end
		end
		r.tri, r.dc, r.stri, r.sdc = t.Sizes.Triangles - st, t.Sizes.Drawcalls - sd, st, sd
	end
	if withTimes then
		r.cpu, r.gpu, r.frames = frameTimes()
	end
	r.mem = memory()
	return r
end

local function lookUpAt(target: Vector3, dist: number): CFrame
	local from = target + Vector3.new(0.7, -0.36, 0.7).Unit * dist -- below and to the side, looking up
	return CFrame.lookAt(from, target)
end

function VP.vehicle(name: string): string
	local T = RS:WaitForChild("VehiclePerfTemplates", 10)
	local template = T and T:WaitForChild(name, 10)
	if not template then
		return name .. " | no template (run templates() on the server first)"
	end
	local camera = workspace.CurrentCamera
	local oldType, oldCF = camera.CameraType, camera.CFrame
	camera.CameraType = Enum.CameraType.Scriptable
	local run = Instance.new("Folder")
	run.Name = "VehiclePerfRun"
	run.Parent = workspace
	local size = template:GetExtentsSize()
	local big = math.max(size.X, size.Y, size.Z)

	-- one copy
	local cam1 = lookUpAt(SPOT, big * 1.6 + 10)
	camera.CFrame = cam1
	local e1 = read(false)
	local one = template:Clone()
	one:PivotTo(CFrame.new(SPOT))
	one.Parent = run
	camera.CFrame = cam1
	local r1 = read(false)
	one:Destroy()

	-- a row of 20: five across, four deep
	local gx, gz = size.X + 4, size.Z + 4
	local centre = SPOT
	local spread = math.max(gx * 5, gz * 4)
	local cam20 = lookUpAt(centre, spread * 1.1 + 20)
	camera.CFrame = cam20
	local e20 = read(true)
	for i = 0, 19 do
		local c = template:Clone()
		local col, rowN = i % 5, i // 5
		c:PivotTo(CFrame.new(centre + Vector3.new((col - 2) * gx, 0, (rowN - 1.5) * gz)))
		c.Parent = run
	end
	camera.CFrame = cam20
	local r20 = read(true)
	run:Destroy()
	camera.CameraType, camera.CFrame = oldType, oldCF

	local function d(a, b, k, per)
		if a[k] < 0 or b[k] < 0 then
			return "?"
		end
		local v = (b[k] - a[k]) / per
		return if math.abs(v) >= 100 then string.format("%.0f", v) else string.format("%.2f", v)
	end
	local mem = {}
	for _, tag in { "Instances", "PhysicsParts", "GraphicsMeshParts", "GraphicsParts", "GraphicsTexture", "Total" } do
		table.insert(mem, string.format("%s %.2f", tag, (r20.mem[tag] - e20.mem[tag]) / 20))
	end
	return string.format(
		"%s | one copy: %s triangles, %s draw calls; shadows %s / %s | 20 copies, each: %s triangles, %s draw calls; shadows %s / %s; CPU %s ms, GPU %s ms (%d and %d frames; empty view CPU %.1f, GPU %.1f) | memory each (MB): %s",
		name,
		d(e1, r1, "tri", 1), d(e1, r1, "dc", 1), d(e1, r1, "stri", 1), d(e1, r1, "sdc", 1),
		d(e20, r20, "tri", 20), d(e20, r20, "dc", 20), d(e20, r20, "stri", 20), d(e20, r20, "sdc", 20),
		d(e20, r20, "cpu", 20), d(e20, r20, "gpu", 20), e20.frames, r20.frames, e20.cpu, e20.gpu,
		table.concat(mem, ", ")
	)
end

function VP.views(from: number, to: number): string
	local camera = workspace.CurrentCamera
	local oldType, oldCF = camera.CameraType, camera.CFrame
	camera.CameraType = Enum.CameraType.Scriptable
	local out = {}
	for i = from, math.min(to, #VP.VIEWS) do
		local v = VP.VIEWS[i]
		camera.CFrame = CFrame.lookAt(v[2], v[3])
		local r = read(true)
		table.insert(out, string.format("%d %s | %d triangles, %d draw calls | shadows %d / %d | CPU %.1f ms, GPU %.1f ms (%d frames)", i, v[1], r.tri, r.dc, r.stri, r.sdc, r.cpu, r.gpu, r.frames))
	end
	camera.CameraType, camera.CFrame = oldType, oldCF
	return table.concat(out, "\n")
end

function VP.memory(): string
	local m = memory()
	local parts = {}
	for _, tag in MEMORY_TAGS do
		table.insert(parts, string.format("%s %.0f", tag, m[tag]))
	end
	local graphics = m.GraphicsMeshParts + m.GraphicsParts + m.GraphicsTexture
	local inst = -1
	pcall(function()
		inst = sas:GetInstanceCompositionAsync().Size
	end)
	return string.format("Client memory (MB; Studio's includes the editor): total %.0f, graphics %.0f (%s); instances on the client %d", m.Total, graphics, table.concat(parts, ", "), inst)
end

return VP
