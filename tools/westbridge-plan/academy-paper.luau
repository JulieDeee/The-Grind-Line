-- (FOR PLANNING, 2026-12-30) Runs the T&L Academy's real builder (tools/westbridge-build/Academy.luau: Shell and
-- Academy) outside Studio, so a plan, a picture or a measurement is of what would be built.
-- academy-rooms.luau uses it. Nothing in the game reads this.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local serde = require("@lune/serde")
local rbx = require("@lune/roblox") :: any
local V = rbx.Vector3.new
local CF = rbx.CFrame.new
local rgb = rbx.Color3.fromRGB

----------------------------------------------------------------------------------------------------
-- Stand-ins for the generated props, at the sizes measured in Studio (2026-12-17 and 2026-12-18): the first
-- part, Bounds, is the prop's whole box, its front toward -Z.
local function piece(m: any, name: string, c: any, s: any, colour: any, shape: string?, turn: any?)
	local p = rbx.Instance.new("Part")
	p.Name = name
	p.Size = s
	p.CFrame = CF(c.X, c.Y, c.Z) * (turn or CF(0, 0, 0))
	p.Color = colour
	if shape then
		p.Shape = rbx.Enum.PartType[shape]
	end
	p.Parent = m
	return p
end
local function template(name: string, w: number, h: number, d: number, draw: (any) -> ())
	local m = rbx.Instance.new("Model")
	m.Name = name
	local b = piece(m, "Bounds", V(0, 0, 0), V(w, h, d), rgb(255, 0, 255))
	b.Transparency = 1
	draw(m)
	return m
end
local TAUPE, CHROME, NAVY = rgb(142, 130, 116), rgb(226, 228, 230), rgb(38, 52, 112)
local function chairAt(m: any, x: number, z: number, turn: number, y0: number)
	-- a dining chair: four legs, a seat and a back
	local f = CF(x, y0, z) * rbx.CFrame.Angles(0, turn, 0)
	local function b(name, c, s, colour)
		local p = piece(m, name, V(0, 0, 0), s, colour)
		p.CFrame = f * CF(c.X, c.Y, c.Z)
	end
	for _, lx in { -0.5, 0.5 } do
		for _, lz in { -0.5, 0.5 } do b("Leg", V(lx, 0.75, lz), V(0.14, 1.5, 0.14), rgb(120, 84, 54)) end
	end
	b("Seat", V(0, 1.6, 0), V(1.3, 0.2, 1.3), rgb(150, 108, 70))
	b("Back", V(0, 2.5, 0.58), V(1.3, 1.6, 0.14), rgb(150, 108, 70))
end
local ASSETS = {
	template("CateringConferenceChair", 1.75, 2.66, 1.84, function(m)
		for k = 0, 4 do
			local a = k * math.pi * 2 / 5
			piece(m, "Foot", V(math.sin(a) * 0.4, -1.2, math.cos(a) * 0.4), V(0.12, 0.12, 0.8), CHROME, nil, rbx.CFrame.Angles(0, a, 0))
		end
		piece(m, "Stem", V(0, -0.75, 0), V(0.9, 0.16, 0.16), CHROME, "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2))
		piece(m, "Seat", V(0, -0.2, -0.08), V(1.4, 0.32, 1.4), TAUPE)
		piece(m, "Back", V(0, 0.62, 0.62), V(1.36, 1.4, 0.26), TAUPE, nil, rbx.CFrame.Angles(math.rad(8), 0, 0))
		for _, x in { -0.78, 0.78 } do
			piece(m, "Arm", V(x, 0.28, -0.02), V(0.14, 0.14, 1.1), TAUPE)
			piece(m, "ArmPost", V(x, 0.02, 0.2), V(0.1, 0.44, 0.12), CHROME)
		end
	end),
	template("DiningSet", 5.2, 3.4, 5.2, function(m)
		piece(m, "Top", V(0, 0.72, 0), V(0.18, 3.0, 3.0), rgb(166, 120, 78), "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2))
		piece(m, "Stem", V(0, -0.5, 0), V(2.3, 0.4, 0.4), rgb(120, 84, 54), "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2))
		piece(m, "Base", V(0, -1.62, 0), V(0.16, 1.6, 1.6), rgb(120, 84, 54), "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2))
		chairAt(m, 0, 1.9, 0, -1.7)
		chairAt(m, 0, -1.9, math.pi, -1.7)
		chairAt(m, 1.9, 0, math.pi / 2, -1.7)
		chairAt(m, -1.9, 0, -math.pi / 2, -1.7)
	end),
	template("Sofa", 5.9, 2.8, 2.8, function(m)
		piece(m, "Seat", V(0, -0.65, -0.1), V(5.9, 1.3, 2.6), rgb(176, 166, 152))
		piece(m, "Back", V(0, 0.4, 1.05), V(5.9, 2.0, 0.7), rgb(176, 166, 152))
		for _, x in { -2.65, 2.65 } do piece(m, "Arm", V(x, -0.2, -0.1), V(0.6, 2.0, 2.6), rgb(166, 156, 142)) end
	end),
	template("Armchair", 2.7, 3.1, 3.2, function(m)
		piece(m, "Seat", V(0, -0.7, -0.1), V(2.7, 1.2, 2.9), NAVY)
		piece(m, "Back", V(0, 0.4, 1.2), V(2.4, 2.3, 0.7), NAVY)
		for _, x in { -1.05, 1.05 } do piece(m, "Arm", V(x, -0.2, -0.1), V(0.6, 1.8, 2.9), NAVY) end
	end),
	template("HousePlant", 2.2, 2.7, 2.2, function(m)
		piece(m, "Pot", V(0, -0.95, 0), V(0.8, 1.2, 1.2), rgb(236, 232, 224), "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2))
		for k = 0, 9 do
			local a = k * 2.4
			local r = 0.35 + (k % 3) * 0.22
			piece(m, "Leaf", V(math.sin(a) * r, 0.05 + (k % 4) * 0.28, math.cos(a) * r), V(0.9, 0.9, 0.9), rgb(70 + k * 4, 140 + k * 3, 62), "Ball")
		end
	end),
	template("CateringMicrowave", 1.6, 1.0, 1.1, function(m)
		piece(m, "Body", V(0, 0, 0), V(1.6, 1.0, 1.1), rgb(190, 192, 196))
		piece(m, "Door", V(-0.2, 0, -0.54), V(1.0, 0.7, 0.06), rgb(24, 26, 30))
	end),
	-- (the brewer's and the machine's depths and the faucet's size are assumed; the library lists width and height)
	template("TCCoffeeBrewer", 1.7, 2.0, 1.4, function(m)
		piece(m, "Body", V(0, 0.55, 0.2), V(1.7, 0.9, 1.0), rgb(60, 62, 66))
		piece(m, "Tower", V(0, 0, 0.5), V(1.7, 2.0, 0.4), rgb(60, 62, 66))
		piece(m, "Plate", V(0, -0.92, 0), V(1.7, 0.16, 1.4), rgb(60, 62, 66))
		for _, x in { -0.42, 0.42 } do piece(m, "Carafe", V(x, -0.45, -0.15), V(0.8, 0.62, 0.62), rgb(58, 34, 22), "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2)) end
	end),
	template("TradeFaucet", 0.5, 1.2, 0.9, function(m)
		piece(m, "Post", V(0, 0, 0.3), V(1.2, 0.14, 0.14), CHROME, "Cylinder", rbx.CFrame.Angles(0, 0, math.pi / 2))
		piece(m, "Spout", V(0, 0.55, -0.05), V(0.12, 0.12, 0.8), CHROME)
	end),
	template("TCVendingMachine", 3.4, 6.1, 2.8, function(m)
		piece(m, "Body", V(0, 0, 0), V(3.4, 6.1, 2.8), rgb(28, 110, 78))
		piece(m, "Window", V(-0.45, 0.5, -1.42), V(2.1, 4.2, 0.06), rgb(24, 30, 36))
		for r = 0, 3 do
			for k = 0, 3 do piece(m, "Item", V(-1.2 + k * 0.5, 2.0 - r * 1.0, -1.47), V(0.34, 0.6, 0.05), ({ rgb(214, 60, 50), rgb(240, 190, 60), rgb(70, 130, 200), rgb(236, 236, 230) })[(k + r) % 4 + 1]) end
		end
		piece(m, "Panel", V(1.15, 0.6, -1.42), V(0.7, 1.6, 0.06), rgb(206, 208, 212))
		piece(m, "Tray", V(-0.45, -2.2, -1.42), V(2.1, 0.7, 0.06), rgb(24, 26, 30))
	end),
	template("CateringMiniFridge", 1.8, 2.8, 1.7, function(m)
		piece(m, "Body", V(0, 0, 0), V(1.8, 2.8, 1.7), rgb(206, 208, 212))
		piece(m, "Handle", V(0.7, 0.4, -0.88), V(0.08, 1.0, 0.08), rgb(90, 92, 96))
	end),
	template("SawyerToilet", 1.6, 3.2, 2.9, function(m)
		piece(m, "Bowl", V(0, -0.8, -0.3), V(1.4, 1.6, 2.2), rgb(246, 246, 244))
		piece(m, "Tank", V(0, 0.5, 1.05), V(1.6, 2.0, 0.8), rgb(246, 246, 244))
	end),
	template("SawyerVanity", 2.9, 3.6, 2.1, function(m)
		piece(m, "Cabinet", V(0, -0.3, 0), V(2.9, 3.0, 2.1), rgb(150, 112, 78))
		piece(m, "Basin", V(0, 1.3, 0), V(2.9, 0.2, 2.1), rgb(246, 246, 244))
	end),
}
local SOLID = { TCVendingMachine = true, DiningSet = true, Sofa = true, Armchair = true, CateringMiniFridge = true, SawyerToilet = true, SawyerVanity = true }

----------------------------------------------------------------------------------------------------
-- Studio's own calls the builder makes and this doesn't have
local function bounds(m: any): any
	return m:FindFirstChild("Bounds")
end
rbx.implementMethod("Model", "GetBoundingBox", function(m) return bounds(m).CFrame, bounds(m).Size end)
rbx.implementMethod("Model", "GetPivot", function(m) return bounds(m).CFrame end)
rbx.implementMethod("Model", "GetScale", function() return 1 end)
rbx.implementMethod("Model", "ScaleTo", function(m, k)
	local from = bounds(m).CFrame
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local at = from:Inverse() * p.CFrame
			p.Size = p.Size * k
			p.CFrame = from * (CF(at.X * k, at.Y * k, at.Z * k) * (CF(at.X, at.Y, at.Z):Inverse() * at))
		end
	end
end)
rbx.implementMethod("Model", "PivotTo", function(m, to)
	local from = bounds(m).CFrame:Inverse()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then p.CFrame = to * (from * p.CFrame) end
	end
end)

local function build(source: string, floor: string?): (any, any)
	local workspace = rbx.Instance.new("Folder")
	local storage = rbx.Instance.new("Folder")
	local assets = rbx.Instance.new("Folder")
	assets.Name = "GrindLineAssets"
	assets.Parent = storage
	for _, a in ASSETS do a:Clone().Parent = assets end
	local env: any = setmetatable({
		workspace = workspace, Vector3 = rbx.Vector3, CFrame = rbx.CFrame, Color3 = rbx.Color3, UDim = rbx.UDim, UDim2 = rbx.UDim2,
		Enum = rbx.Enum, Font = rbx.Font, Instance = rbx.Instance,
		script = { Parent = { WB = "WB", Build = "Build", Scene = "Scene", CPKit = "CPKit" } },
		game = { GetService = function(_, name) return if name == "ServerStorage" then storage else rbx.Instance.new("Folder") end },
		warn = function(...) error(table.concat({ ... }, " ")) end,
	}, { __index = getfenv() })
	local loaded: any = { Scene = setmetatable({}, { __index = function() return function() end end }) }
	local files = { Build = "src/kit/Build.luau", WB = "tools/westbridge-build/WB.luau", CPKit = "tools/westbridge-build/CPKit.luau", Academy = source }
	env.require = function(name)
		if not loaded[name] then
			loaded[name] = luau.load(fs.readFile(files[name]), { debugName = name, environment = env })()
		end
		return loaded[name]
	end
	local AC = env.require("Academy")
	if floor then AC.ROOM_FLOOR = floor end
	AC.shell()
	AC.academy()
	local academy = workspace.Westbridge.CommercePark.TransportAcademy
	return academy, AC
end

local function parts(of: any): { any }
	local out = {}
	for _, p in of:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "Bounds" then table.insert(out, p) end
	end
	return out
end
-- a part's box in the world: x0, x1, y0, y1, z0, z1
local function box(p: any)
	local c, s = p.CFrame, p.Size
	local r, u, b = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(b.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(b.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(b.Z) * s.Z) / 2
	return { x0 = c.X - hx, x1 = c.X + hx, y0 = c.Y - hy, y1 = c.Y + hy, z0 = c.Z - hz, z1 = c.Z + hz }
end

return { build = build, parts = parts, box = box, fs = fs, serde = serde, process = process, rbx = rbx, SOLID = SOLID }
