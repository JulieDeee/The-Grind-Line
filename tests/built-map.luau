--!nocheck
-- (Gameplay, 2027-01-01) A place of World's, built outside Roblox by its own builder (tools/westbridge-build), and put
-- into the server sandbox (tests/server-sandbox) with rays and boxes that really hit it. So a job's places are checked
-- against what stands there, before it's in Studio: which panes, tables and chairs the game finds, where a player can
-- stand for them, and that the job can be played to its end.
--
--   local built = BuiltMap.restaurantRow()          -- a Lune Workspace with Westbridge.RestaurantRow in it
--   local world = Sandbox.new({ real = { "JobService" }, engine = BuiltMap.engine(), prepare = function(world)
--       BuiltMap.into(world, built) end })
--
-- Lune's instances have no WorldPivot, boxes or rays: those are here, over plain boxes (a part's own, turned as it is).

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local V, CF = roblox.Vector3, roblox.CFrame

local BuiltMap = {}

-- The engine's missing methods, on Lune's instances ---------------------------------------------------
local function extent(cf, size)
	local h, r, u, l = size / 2, cf.RightVector, cf.UpVector, cf.LookVector
	return V.new(
		math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z,
		math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z,
		math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z
	)
end
-- the box round a model's parts, square to `frame`: its middle and its size
local function boxOf(model, frame)
	local low, high = V.one * math.huge, V.one * -math.huge
	local back = frame:Inverse()
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local cf = back * part.CFrame
			local e = extent(cf, part.Size)
			low, high = low:Min(cf.Position - e), high:Max(cf.Position + e)
		end
	end
	if low.X == math.huge then
		return frame, V.zero
	end
	return frame * CF.new((low + high) / 2), high - low
end
local function pivotOf(item)
	if item:IsA("BasePart") then
		return item.CFrame
	end
	local ok, at = pcall(function()
		return item.WorldPivot
	end)
	return if ok and at then at else (boxOf(item, CF.new()))
end
local function pivotTo(item, to)
	local by = to * pivotOf(item):Inverse()
	local pivots = {}
	for _, d in item:GetDescendants() do
		if d:IsA("BasePart") then
			d.CFrame = by * d.CFrame
		elseif d:IsA("Model") then
			local ok, at = pcall(function()
				return d.WorldPivot
			end)
			pivots[d] = if ok then at else nil
		end
	end
	for d, at in pivots do
		d.WorldPivot = by * at
	end
	if item:IsA("BasePart") then
		item.CFrame = to
	else
		item.WorldPivot = to
	end
end
local ready = false
local function engineMethods()
	if ready then
		return
	end
	ready = true
	for _, class in { "Model", "BasePart" } do
		roblox.implementMethod(class, "GetPivot", pivotOf)
		roblox.implementMethod(class, "PivotTo", pivotTo)
	end
	roblox.implementMethod("Model", "GetBoundingBox", function(model)
		return boxOf(model, pivotOf(model).Rotation)
	end)
	roblox.implementMethod("Model", "GetScale", function()
		return 1
	end)
	-- (the stand-in pieces below are made at the size they're stood at)
	roblox.implementMethod("Model", "ScaleTo", function() end)
	-- (the builders only ask what's in their way, and nothing is)
	roblox.implementMethod("Workspace", "GetPartBoundsInBox", function()
		return {}
	end)
	roblox.implementMethod("Workspace", "Raycast", function()
		return nil
	end)
end

-- A builder's own modules, loaded as its kit clone in Studio is (each other module by script.Parent.Name).
local BUILD, KIT = "tools/westbridge-build/", "src/kit/"
local function load(name, game)
	engineMethods()
	local env = {
		game = game,
		workspace = game:GetService("Workspace"),
		task = { wait = function() end },
		print = function() end,
		warn = function() end,
		OverlapParams = {
			new = function()
				return {}
			end,
		},
		RaycastParams = {
			new = function()
				return {}
			end,
		},
		Random = {
			new = function(seed)
				local r = { s = (seed or 1) % 2147483646 + 1 }
				function r:NextNumber(a, b)
					self.s = self.s * 48271 % 2147483647
					local u = self.s / 2147483647
					return if a then a + (b - a) * u else u
				end
				function r:NextInteger(a, b)
					return a + math.floor(self:NextNumber() * (b - a + 1))
				end
				return r
			end,
		},
	}
	for key, value in roblox do
		env[key] = env[key] or value
	end
	-- (signs are shown nearer or farther by it: nothing to do with the work)
	local loaded = { SignDistance = { apply = function() end } }
	local function need(module)
		if not loaded[module] then
			local file = `{BUILD}{module}.luau`
			local here = table.clone(env)
			here.script = {
				Name = module,
				Parent = setmetatable({}, {
					__index = function(_, other)
						return { module = other }
					end,
				}),
			}
			here.require = function(at)
				return need(at.module)
			end
			local source = fs.readFile(if fs.isFile(file) then file else `{KIT}{module}.luau`)
			loaded[module] =
				luau.load(source, { debugName = module, environment = here, injectGlobals = true })()
		end
		return loaded[module]
	end
	return need(name)
end

-- One box for a generated piece of the library, at the size it's stood at.
local function piece(library, name, x, y, z)
	local model = roblox.Instance.new("Model")
	model.Name = name
	local part = roblox.Instance.new("Part")
	part.Name = name
	part.Size = V.new(x, y, z)
	part.CFrame = CF.new(0, y / 2, 0)
	part.Parent = model
	model.Parent = library
end

-- Restaurant Row (tools/westbridge-build/RestaurantRow.luau). With `inside`, its four insides too, as World builds them
-- (RestaurantRowInside.luau), the library's pieces as boxes at the sizes World's own test stands them at (`STANDS` in
-- tests/restaurantrow-inside.luau; Lune can't scale a model). Returns Workspace and the builder.
function BuiltMap.restaurantRow(inside)
	local game = roblox.Instance.new("DataModel")
	local library = roblox.Instance.new("Folder")
	library.Name = "GrindLineAssets"
	library.Parent = game:GetService("ServerStorage")
	-- (docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md: 2.40 x 2.07 and 1.44 x 3.10 x 1.64, the table then stood 2.6 tall)
	piece(library, "CafeTable", 3.01, 2.6, 3.01)
	piece(library, "CafeChair", 1.44, 3.1, 1.64)
	piece(library, "Bench", 4, 2.6, 2)
	if inside then
		local list = fs.readFile("tests/restaurantrow-inside.luau"):match("\n\tlocal STANDS = (%b{})")
		for name, size in luau.load("return " .. list)() do
			piece(library, name, table.unpack(size))
		end
	end
	local builder = load("RestaurantRow", game)
	for _, section in { "Shell", "Site", "Terraces", "Lane" } do
		builder.build(section)
	end
	if inside then
		local line = builder.build("Inside")
		for _, wrong in { "NOT IN THE LIBRARY", "scaled down to fit" } do
			assert(not tostring(line):find(wrong, 1, true), line)
		end
	end
	return game:GetService("Workspace"), builder
end

-- Into the server sandbox -----------------------------------------------------------------------------
local CELL = 8

-- CollectionService over what `into` put there.
function BuiltMap.engine()
	local tagged = {}
	return {
		CollectionService = {
			tagged = tagged,
			GetTagged = function(_, tag)
				return table.clone(tagged[tag] or {})
			end,
			AddTag = function() end,
		},
	}
end

-- How a box and a ray meet: how far along (0 to 1) and the face's normal, or nil.
local function meet(box, from, along)
	local o, d = box.back * from, box.cf:VectorToObjectSpace(along)
	local enter, leave, axis, side = -math.huge, math.huge, nil, 1
	for _, a in { "X", "Y", "Z" } do
		local at, by, half = o[a], d[a], box.half[a]
		if math.abs(by) < 1e-9 then
			if math.abs(at) > half then
				return nil
			end
		else
			local near, far = (-half - at) / by, (half - at) / by
			if near > far then
				near, far = far, near
			end
			if near > enter then
				enter, axis, side = near, a, if by > 0 then -1 else 1
			end
			leave = math.min(leave, far)
		end
	end
	if not axis or enter < 0 or enter > leave or enter > 1 then
		return nil -- (nor from inside it, as in the game)
	end
	local out = V.new(
		if axis == "X" then side else 0,
		if axis == "Y" then side else 0,
		if axis == "Z" then side else 0
	)
	return enter, box.cf:VectorToWorldSpace(out)
end
-- Whether two turned boxes overlap (separating axes).
local function overlap(acf, ah, bcf, bh)
	local a = { acf.RightVector, acf.UpVector, acf.LookVector }
	local b = { bcf.RightVector, bcf.UpVector, bcf.LookVector }
	local between = bcf.Position - acf.Position
	local function apart(axis)
		if axis.Magnitude < 1e-4 then
			return false
		end
		local function reach(axes, half)
			return math.abs(axes[1]:Dot(axis)) * half.X
				+ math.abs(axes[2]:Dot(axis)) * half.Y
				+ math.abs(axes[3]:Dot(axis)) * half.Z
		end
		return math.abs(between:Dot(axis)) > reach(a, ah) + reach(b, bh) - 1e-4
	end
	for i = 1, 3 do
		if apart(a[i]) or apart(b[i]) then
			return false
		end
		for j = 1, 3 do
			if apart(a[i]:Cross(b[j])) then
				return false
			end
		end
	end
	return true
end

-- Copies what's under `from` (a Lune Workspace) into the sandbox's Workspace, and gives that its rays and boxes.
function BuiltMap.into(world, from, engine)
	local tagged = engine.CollectionService.tagged
	local cells = {}
	local function enter(part)
		local cf, size = part.CFrame, part.Size
		local box = { part = part, cf = cf, back = cf:Inverse(), half = size / 2 }
		local e, at = extent(cf, size), cf.Position
		for i = math.floor((at.X - e.X) / CELL), math.floor((at.X + e.X) / CELL) do
			for k = math.floor((at.Z - e.Z) / CELL), math.floor((at.Z + e.Z) / CELL) do
				local key = i * 65536 + k
				cells[key] = cells[key] or {}
				table.insert(cells[key], box)
			end
		end
	end
	local function copy(item, parent)
		local made = nil
		if item:IsA("BasePart") then
			made = world.new("Part")
			made.Size, made.CFrame = item.Size, item.CFrame
			made.CanCollide, made.CanQuery = item.CanCollide, item.CanQuery
			made.Transparency, made.Material = item.Transparency, item.Material
		elseif item:IsA("Model") or item:IsA("Folder") then
			made = world.new(item.ClassName)
			if item:IsA("Model") then
				made.WorldPivot = pivotOf(item)
			end
		else
			return -- (signs and lights)
		end
		made.Name = item.Name
		for name, value in item:GetAttributes() do
			made:SetAttribute(name, value)
		end
		local tags = item:GetTags()
		rawset(made, "HasTag", function(_, tag)
			return table.find(tags, tag) ~= nil
		end)
		for _, tag in tags do
			tagged[tag] = tagged[tag] or {}
			table.insert(tagged[tag], made)
		end
		made.Parent = parent
		if made.ClassName == "Part" then
			enter(made)
		end
		for _, child in item:GetChildren() do
			copy(child, made)
		end
	end
	for _, child in from:GetChildren() do
		copy(child, world.workspace)
	end

	local function counts(params, ray)
		local listed = {}
		for _, item in params and params.FilterDescendantsInstances or {} do
			listed[item] = true
			for _, d in item:GetDescendants() do
				listed[d] = true
			end
		end
		local only = params ~= nil and params.FilterType == roblox.Enum.RaycastFilterType.Include
		return function(part)
			if params and params.RespectCanCollide then
				if not part.CanCollide then
					return false
				end
			elseif ray and not part.CanQuery then
				return false
			end
			return (listed[part] == true) == only
		end
	end
	local function near(x0, x1, z0, z1, try)
		local seen = {}
		for i = math.floor(x0 / CELL), math.floor(x1 / CELL) do
			for k = math.floor(z0 / CELL), math.floor(z1 / CELL) do
				for _, box in cells[i * 65536 + k] or {} do
					if not seen[box] then
						seen[box] = true
						try(box)
					end
				end
			end
		end
	end
	rawset(world.workspace, "Raycast", function(_, at, along, params)
		local ok = counts(params, true)
		local best, far, normal = nil, math.huge, nil
		local to = at + along
		near(
			math.min(at.X, to.X),
			math.max(at.X, to.X),
			math.min(at.Z, to.Z),
			math.max(at.Z, to.Z),
			function(box)
				local t, n = meet(box, at, along)
				if t and t < far and ok(box.part) then
					best, far, normal = box.part, t, n
				end
			end
		)
		return if best
			then {
				Instance = best,
				Position = at + along * far,
				Distance = along.Magnitude * far,
				Normal = normal,
				Material = best.Material,
			}
			else nil
	end)
	rawset(world.workspace, "GetPartBoundsInBox", function(_, cf, size, params)
		local ok = counts(params, false)
		local out, e, at = {}, extent(cf, size), cf.Position
		near(at.X - e.X, at.X + e.X, at.Z - e.Z, at.Z + e.Z, function(box)
			if ok(box.part) and overlap(cf, size / 2, box.cf, box.half) then
				table.insert(out, box.part)
			end
		end)
		return out
	end)
end

return BuiltMap
