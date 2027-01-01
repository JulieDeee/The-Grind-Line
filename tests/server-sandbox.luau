--!nocheck
-- (Gameplay, 2026-12-26) Runs the game's own server services outside Roblox, for tests that need more than a
-- pure module: the real source of each service asked for, with every other service a stand-in, small stand-ins
-- for the engine, one save table a player, and a clock that only moves when the test says so.
--
--   local world = Sandbox.new({
--       real = { "JobService", "TrainingService" },     -- loaded from src/server/Services
--       services = { ForkliftService = myStandIn },     -- the test's own; any other is an empty one
--       patch = { Levels = function(source) return source end }, -- (optional) a config changed as it loads
--       engine = { TextService = myStandIn }, -- (optional) the engine's own services this one doesn't have
--       prepare = function(world) end, -- (optional) puts things on the map first: world.part(name, x, y, z, attributes)
--   })
--   local player = world.join({ TotalXP = 100000 }); world.advance(1); world.sent -- what clients were sent
--
-- Nothing here is in the game (the Rojo project only has src/).

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Sandbox = {}

-- Signals and instances ------------------------------------------------------------------------------
local function newSignal(world)
	local list = {}
	return {
		Connect = function(_, fn)
			table.insert(list, fn)
			return { Disconnect = function() end }
		end,
		Once = function(self, fn)
			local heard = false
			return self:Connect(function(...)
				if not heard then
					heard = true
					fn(...)
				end
			end)
		end,
		Fire = function(_, ...)
			for _, fn in list do
				world.spawn(fn, ...)
			end
		end,
	}
end

local CLASSES = { Part = "BasePart", WedgePart = "BasePart", MeshPart = "BasePart", Seat = "BasePart" }
local METHODS = {}
function METHODS.IsA(self, class)
	local base = CLASSES[self.ClassName]
	return self.ClassName == class or base == class or (class == "PVInstance" and (base == "BasePart" or self.ClassName == "Model"))
end
function METHODS.GetAttribute(self, name)
	return rawget(self, "_attributes")[name]
end
function METHODS.SetAttribute(self, name, value)
	local was = rawget(self, "_attributes")[name]
	rawget(self, "_attributes")[name] = value
	local changed = rawget(self, "_changed")
	if changed and changed[name] and was ~= value then
		changed[name]:Fire()
	end
end
function METHODS.GetChildren(self)
	return table.clone(rawget(self, "_children"))
end
function METHODS.GetDescendants(self)
	local out = {}
	local function add(at)
		for _, child in rawget(at, "_children") do
			table.insert(out, child)
			add(child)
		end
	end
	add(self)
	return out
end
function METHODS.FindFirstChild(self, name, deep)
	for _, child in if deep then self:GetDescendants() else rawget(self, "_children") do
		if child.Name == name then
			return child
		end
	end
	return nil
end
METHODS.WaitForChild = METHODS.FindFirstChild
function METHODS.FindFirstChildOfClass(self, class)
	for _, child in rawget(self, "_children") do
		if child.ClassName == class then
			return child
		end
	end
	return nil
end
function METHODS.Clone(self)
	local copy = rawget(self, "_new")(self.ClassName)
	for key, value in rawget(self, "_props") do
		if key ~= "Parent" and key ~= "Triggered" then
			copy[key] = value
		end
	end
	for name, value in rawget(self, "_attributes") do
		copy:SetAttribute(name, value)
	end
	for _, child in rawget(self, "_children") do
		child:Clone().Parent = copy
	end
	return copy
end
-- (a model goes by its PrimaryPart or HumanoidRootPart, else its WorldPivot, and all of it moves)
function METHODS.PivotTo(self, to)
	local main = self.PrimaryPart or self:FindFirstChild("HumanoidRootPart")
	local by = to * (if main then main.CFrame else self:GetPivot()):Inverse()
	for _, part in self:GetDescendants() do
		if part:IsA("BasePart") then
			rawget(part, "_props").CFrame = by * part.CFrame
		end
	end
	rawget(self, "_props").WorldPivot = to
end
function METHODS.GetPivot(self)
	local main = if self.ClassName == "Model" then self.PrimaryPart else self
	return if main then main.CFrame else self.WorldPivot or roblox.CFrame.new()
end
-- the box round all of a model's parts, square to its pivot: its middle, and its size
function METHODS.GetBoundingBox(self)
	local frame = self:GetPivot()
	local low, high = roblox.Vector3.one * math.huge, roblox.Vector3.one * -math.huge
	for _, part in self:GetDescendants() do
		if part:IsA("BasePart") then
			local at, half = frame:ToObjectSpace(part.CFrame), (part.Size or roblox.Vector3.one) / 2
			for corner = 0, 7 do
				local p = at
					* roblox.Vector3.new(
						if corner % 2 == 0 then half.X else -half.X,
						if corner // 2 % 2 == 0 then half.Y else -half.Y,
						if corner // 4 == 0 then half.Z else -half.Z
					)
				low, high = low:Min(p), high:Max(p)
			end
		end
	end
	if low.X > high.X then
		return frame, roblox.Vector3.zero
	end
	return frame * roblox.CFrame.new((low + high) / 2), high - low
end
function METHODS.GetExtentsSize(self)
	return (select(2, self:GetBoundingBox()))
end
function METHODS.GetScale(self)
	return rawget(self, "_props").Scale or 1
end
function METHODS.ScaleTo(self, scale)
	local by, frame = scale / self:GetScale(), self:GetPivot()
	for _, part in self:GetDescendants() do
		if part:IsA("BasePart") then
			local at = frame:ToObjectSpace(part.CFrame)
			part.Size = (part.Size or roblox.Vector3.one) * by
			rawget(part, "_props").CFrame = frame * (at.Rotation + at.Position * by)
		end
	end
	rawget(self, "_props").Scale = scale
end
function METHODS.AddPersistentPlayer() end
function METHODS.SetNetworkOwner(self, player)
	rawget(self, "_props").Owner = player
end
function METHODS.GetNetworkOwner(self)
	return self.Owner
end
-- a seat takes a humanoid at once
local function sit(self, humanoid)
	self.Occupant = humanoid
	humanoid.Sit = true
end
function METHODS.FindFirstChildWhichIsA()
	return nil
end
function METHODS.IsDescendantOf()
	return true
end
function METHODS.Destroy(self)
	self.Parent = nil
end
function METHODS.Raycast()
	return nil
end
function METHODS.GetPartBoundsInBox()
	return {}
end

local META = {}
function META.__index(self, key)
	local method = METHODS[key]
	if method then
		return method
	end
	local props = rawget(self, "_props")
	if key == "CFrame" and props.CFrame == nil then
		return roblox.CFrame.new(props.Position or roblox.Vector3.zero)
	elseif key == "Sit" and props.ClassName == "Seat" then
		return sit
	elseif key == "Position" and props.CFrame ~= nil then
		return props.CFrame.Position
	elseif key == "Occupant" and props.Occupant ~= nil and not props.Occupant.Sit then
		return nil -- (they've stood up)
	end
	return props[key]
end
function META.__newindex(self, key, value)
	local props = rawget(self, "_props")
	if key == "Parent" then
		local was = props.Parent
		if was then
			local list = rawget(was, "_children")
			table.remove(list, table.find(list, self) or #list + 1)
		end
		if value then
			table.insert(rawget(value, "_children"), self)
		end
	elseif key == "CFrame" and props.CFrame ~= nil and rawget(self, "_welded") then
		-- what's welded to it goes with it
		local by = value * props.CFrame:Inverse()
		for _, part in rawget(self, "_welded") do
			part.CFrame = by * part.CFrame
		end
	elseif key == "Position" and props.CFrame ~= nil then
		props.CFrame = roblox.CFrame.new(value) * props.CFrame.Rotation
	elseif key == "Part1" and props.ClassName == "WeldConstraint" then
		local list = rawget(props.Part0, "_welded") or {}
		rawset(props.Part0, "_welded", list)
		table.insert(list, value)
	end
	props[key] = value
end
local newInstance
function newInstance(world, class)
	local self = setmetatable({
		_props = { ClassName = class, Name = class },
		_children = {},
		_attributes = {},
		_new = function(of)
			return newInstance(world, of)
		end,
	}, META)
	if class == "ProximityPrompt" then
		self.Triggered = newSignal(world)
	end
	return self
end

-- The world ------------------------------------------------------------------------------------------
function Sandbox.new(options)
	local world = { clock = 1000, sent = {}, warnings = {}, data = {} }

	-- threads: task.wait parks one until the clock gets there
	local parked = {}
	local function run(thread, ...)
		local ok, problem = coroutine.resume(thread, ...)
		if not ok then
			error(`{problem}\n{debug.traceback(thread)}`, 0)
		end
	end
	function world.spawn(fn, ...)
		local thread = if type(fn) == "thread" then fn else coroutine.create(fn)
		run(thread, ...)
		return thread
	end
	local fakeTask = {
		spawn = world.spawn,
		defer = world.spawn,
		delay = function(seconds, fn, ...)
			local given = table.pack(...)
			table.insert(parked, {
				at = world.clock + (seconds or 0),
				thread = coroutine.create(function()
					fn(table.unpack(given, 1, given.n))
				end),
			})
		end,
		wait = function(seconds)
			table.insert(parked, { at = world.clock + (seconds or 0), thread = coroutine.running() })
			return coroutine.yield()
		end,
		cancel = function() end,
	}
	-- Moves the clock on, a tenth of a second at a time, and runs whatever was waiting.
	function world.advance(seconds)
		local finish = world.clock + seconds
		while world.clock < finish - 1e-6 do
			world.clock = math.min(finish, world.clock + 0.1)
			local due = {}
			for i = #parked, 1, -1 do
				if parked[i].at <= world.clock + 1e-6 then
					table.insert(due, 1, table.remove(parked, i))
				end
			end
			for _, one in due do
				run(one.thread, 0.1)
			end
			world.heartbeat:Fire(0.1)
		end
	end

	-- the engine's services
	world.heartbeat = newSignal(world)
	world.workspace = newInstance(world, "Workspace")
	world.workspace.GetServerTimeNow = function()
		return world.clock
	end
	local map = newInstance(world, "Folder")
	map.Name = "Map"
	map.Parent = world.workspace
	local players = newInstance(world, "Players")
	players.PlayerAdded, players.PlayerRemoving = newSignal(world), newSignal(world)
	world.removing = players.PlayerRemoving
	world.players = {}
	world.storage = newInstance(world, "ServerStorage")
	function world.new(class)
		return newInstance(world, class)
	end
	players.GetPlayers = function()
		return table.clone(world.players)
	end
	local function pathOf(path)
		return setmetatable({}, {
			__index = function(_, key)
				if key == "Parent" then
					return pathOf(string.match(path, "^(.*)/[^/]*$") or "")
				elseif key == "FindFirstChild" then
					return function(_, name)
						if path == "src" and name == "Vehicles" then
							return world.library -- the game's own vehicles, if the test gives any
						end
						local own = options.services and options.services[name] or table.find(options.real, name)
						return if own
							then setmetatable({ _path = `{path}/{name}` }, {
								__index = { IsA = function() return true end },
							})
							else nil
					end
				elseif key == "WaitForChild" then
					return function(_, name)
						return pathOf(`{path}/{name}`)
					end
				elseif key == "_path" then
					return path
				end
				return pathOf(`{path}/{key}`)
			end,
		})
	end
	local services = {
		Workspace = world.workspace,
		Players = players,
		ReplicatedStorage = pathOf("src"),
		ServerStorage = world.storage,
		CollectionService = {
			GetTagged = function()
				return {}
			end,
			AddTag = function() end,
		},
		RunService = {
			Heartbeat = world.heartbeat,
			IsStudio = function()
				return true
			end,
			IsServer = function()
				return true
			end,
		},
		PathfindingService = {
			CreatePath = function()
				-- `options.path(from, to)`: the places walked by, or nil for no way
				local path
				path = {
					ComputeAsync = function(_, from, to)
						path.points = options.path and options.path(from, to)
						path.Status = if path.points then roblox.Enum.PathStatus.Success else nil
					end,
					GetWaypoints = function()
						local out = {}
						for i, at in path.points or {} do
							out[i] = { Position = at }
						end
						return out
					end,
				}
				return path
			end,
		},
	}

	for name, given in options.engine or {} do
		services[name] = given
	end

	-- remotes: what each player was sent (world.sent), and a way to send what a client would
	local remotes = {}
	local function remote(name)
		remotes[name] = remotes[name]
			or {
				OnServerEvent = newSignal(world),
				FireClient = function(_, player, ...)
					table.insert(world.sent, { name = name, player = player, args = table.pack(...) })
				end,
				FireAllClients = function(_, ...)
					table.insert(world.sent, { name = name, args = table.pack(...) })
				end,
			}
		return remotes[name]
	end
	function world.send(player, name, ...)
		remote(name).OnServerEvent:Fire(player, ...)
	end
	-- what a client asks for (a RemoteFunction)
	function world.ask(player, name, ...)
		return remote(name).OnServerInvoke(player, ...)
	end
	-- the last thing sent on this remote
	function world.last(name)
		for i = #world.sent, 1, -1 do
			if world.sent[i].name == name then
				return table.unpack(world.sent[i].args, 1, world.sent[i].args.n)
			end
		end
		return nil
	end

	-- stand-in services: any function of theirs does nothing, unless it's given here or by the test
	local removed, loaded = {}, {}
	local given = {
		PlayerDataService = {
			get = function(player)
				return world.data[player]
			end,
			update = function(player, change)
				if not world.data[player] then
					return false
				end
				change(world.data[player])
				return true
			end,
			beforeRelease = function(fn)
				table.insert(removed, fn)
			end,
			onLoaded = function(fn)
				table.insert(loaded, fn)
			end,
		},
		ProgressionService = {
			getLevel = function(player)
				return world.require("src/Shared/Config/Levels").ofData(world.data[player]).level
			end,
			addXp = function(player, amount)
				world.data[player].TotalXP += amount
			end,
		},
		EconomyService = {
			addCash = function(player, amount)
				world.data[player].Bank += amount
				return true
			end,
		},
		InventoryService = {
			equippedFor = function()
				return {}
			end,
		},
	}
	local function standIn(name)
		local own = (options.services and options.services[name]) or given[name] or {}
		return setmetatable(own, {
			__index = function()
				return function()
					return nil
				end
			end,
		})
	end

	local FOLDERS = { Shared = "shared", Server = "server" }
	local modules = {}
	local env
	function world.require(path)
		if modules[path] then
			return modules[path]
		end
		local name = string.match(path, "[^/]*$")
		if name == "Net" then
			modules[path] = { event = remote, func = remote, createAll = function() end }
			return modules[path]
		end
		local folder, rest = string.match(path, "^src/(%a+)/(.*)$")
		local file = `src/{FOLDERS[folder]}/{rest}.luau`
		-- (EventPieces is only what an event's furniture is made of, and VisitingCars the cars that come with a
		-- wash: always the real ones)
		if
			string.find(path, "Server/Services/", 1, true)
			and name ~= "EventPieces"
			and name ~= "VisitingCars"
			and not table.find(options.real, name)
		then
			modules[path] = standIn(name)
			return modules[path]
		end
		local source = fs.readFile(file)
		if options.patch and options.patch[name] then
			source = options.patch[name](source)
		end
		local here = table.clone(env)
		here.script = pathOf(path)
		here.require = function(at)
			if type(at) == "string" then
				local dir = string.match(path, "^(.*)/[^/]*$")
				for step in string.gmatch(at, "[^/]+") do
					dir = if step == "." then dir
						elseif step == ".." then string.match(dir, "^(.*)/[^/]*$")
						else `{dir}/{step}`
				end
				return world.require(dir)
			end
			return world.require(at._path)
		end
		local result = luau.load(source, { debugName = name, environment = here, injectGlobals = true })()
		modules[path] = result
		return result
	end
	env = {
		game = {
			GetService = function(_, name)
				return services[name] or error(`sandbox: no {name}`)
			end,
		},
		workspace = world.workspace,
		task = fakeTask,
		os = setmetatable({
			clock = function()
				return world.clock
			end,
			-- the date and time: the real ones, or `world.epoch` moving with the clock
			time = function(at)
				return if at == nil and world.epoch then math.floor(world.epoch + world.clock) else os.time(at)
			end,
		}, { __index = os }),
		Instance = {
			new = function(class)
				return newInstance(world, class)
			end,
		},
		Random = {
			new = function()
				return {
					NextInteger = function(_, a)
						return a
					end,
					NextNumber = function(_, a)
						return a or 0
					end,
				}
			end,
		},
		OverlapParams = { new = function() return {} end },
		RaycastParams = { new = function() return {} end },
		TweenInfo = { new = function() return {} end },
		warn = function(...)
			table.insert(world.warnings, table.concat({ ... }, " "))
		end,
		print = function() end,
	}
	for _, name in { "Vector3", "Vector2", "CFrame", "Color3", "UDim", "UDim2", "Enum", "NumberRange", "NumberSequence", "ColorSequence" } do
		env[name] = roblox[name]
	end

	function world.service(name)
		return world.require(`src/Server/Services/{name}`)
	end
	function world.config(name)
		return world.require(`src/Shared/Config/{name}`)
	end

	-- players
	function world.join(data, at)
		local player = newInstance(world, "Player")
		player.Name = `Player{#world.players + 1}`
		player.UserId = #world.players + 1
		player.CharacterAdded, player.CharacterRemoving = newSignal(world), newSignal(world)
		local changed = {}
		rawset(player, "_changed", changed)
		rawset(player, "GetAttributeChangedSignal", function(_, name)
			changed[name] = changed[name] or newSignal(world)
			return changed[name]
		end)
		player.Character = newInstance(world, "Model")
		local root = newInstance(world, "Part")
		root.Name = "HumanoidRootPart"
		root.Size = roblox.Vector3.new(2, 2, 1)
		root.Position = at or roblox.Vector3.zero
		root.Parent = player.Character
		local humanoid = newInstance(world, "Humanoid")
		humanoid.Health, humanoid.HipHeight, humanoid.JumpPower, humanoid.JumpHeight, humanoid.WalkSpeed = 100, 2, 50, 7.2, 16
		humanoid.Died = newSignal(world)
		humanoid.Parent = player.Character
		player.Parent = players
		world.data[player] = data
		table.insert(world.players, player)
		players.PlayerAdded:Fire(player)
		for _, fn in loaded do
			world.spawn(fn, player, data)
		end
		return player
	end
	function world.moveTo(player, x, y, z)
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		root.Position = roblox.Vector3.new(x, y, z)
	end
	function world.leave(player)
		for _, fn in removed do
			fn(player)
		end
		players.PlayerRemoving:Fire(player)
		table.remove(world.players, table.find(world.players, player))
		player.Parent = nil
		world.data[player] = nil
	end

	function world.part(name, x, y, z, attributes)
		local part = newInstance(world, "Part")
		part.Name, part.Position, part.Size = name, roblox.Vector3.new(x, y, z), roblox.Vector3.one
		for key, value in attributes or {} do
			part:SetAttribute(key, value)
		end
		part.Parent = map
		return part
	end
	if options.prepare then
		options.prepare(world)
	end

	-- the services, started as init.server does
	for _, name in options.real do
		local service = world.service(name)
		if rawget(service, "Init") then
			service.Init()
		end
	end
	for _, name in options.real do
		local service = world.service(name)
		if rawget(service, "Start") then
			world.spawn(service.Start)
		end
	end
	return world
end

return Sandbox
