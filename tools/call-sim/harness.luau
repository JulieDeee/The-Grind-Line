--!nocheck
-- QA's call-selection simulator: the harness (Julie's Level 11 playtest, 2026-12-19).
--
-- It runs the game's own CallService.luau, not a copy of it. CallService's source is loaded into a
-- sandbox where Roblox's services are small stand-ins, so its own offersFor, offerNext, pickOffer,
-- focusOffers, widen, ring, answer and endAssignment choose every call:
--   * real, loaded from source: CallService, ContactService and CargoService (server), and every
--     shared module they require (Config/Calls, Jobs, NPCs, Districts, Deliveries, DogWalks,
--     Dialogue, Qualifications, Skills, RateLimiter, Cargo...). Westbridge's introductions come
--     from the real MessageRules.westbridgeDue with Config/Messages and MessageTexts, as
--     MessageService's tick does.
--   * stand-ins (no Roblox here): JobService's sites and reservations, the job itself (it lasts its
--     estimated time), PlayerDataService (one save table), ProgressionService (a fixed level),
--     ReputationService (fixed stars), MetricsService, Net, Players, RunService, Workspace, task,
--     os.clock/os.time (a simulated clock) and Random (seeded, so a run can be repeated).
--
-- JobService's sites come from the map in the real game. Here every customer's job has a site
-- unless the run lists it in `noSite`, so a run can test "this job has no site".
--
-- The source can come from the working tree or from a git revision (`rev`), so the same runs can be
-- repeated on Gameplay's proposed rules. Nothing here edits the game's files.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local Harness = {}

-- The world whose clock the loaded modules see (one run at a time).
local current: any = nil

-- os for every loaded module: the simulated clock while a run is on.
local simOs = setmetatable({
	clock = function(): number
		return if current then current.clock else os.clock()
	end,
	time = function(t: any?): number
		if t ~= nil then
			return os.time(t)
		end
		return if current then math.floor(current.epoch + current.clock) else os.time()
	end,
}, { __index = os })

-- A small seeded generator (xorshift32, two draws per number), for Random and the player's choices.
local function xorshift(seed: number): () -> number
	local x = bit32.band(math.floor(seed), 0xFFFFFFFF)
	if x == 0 then
		x = 0x9E3779B9
	end
	local function step(): number
		x = bit32.bxor(x, bit32.lshift(x, 13))
		x = bit32.bxor(x, bit32.rshift(x, 17))
		x = bit32.bxor(x, bit32.lshift(x, 5))
		return x
	end
	for _ = 1, 8 do
		step()
	end
	return function(): number
		local hi = step()
		local lo = step()
		return (hi * 2 ^ 21 + bit32.rshift(lo, 11)) / 2 ^ 53
	end
end
Harness.xorshift = xorshift

local function newRandom(seed: number)
	local nextFloat = xorshift(seed)
	local r = {}
	function r:NextNumber(min: number?, max: number?): number
		local f = nextFloat()
		if min and max then
			return min + f * (max - min)
		end
		return f
	end
	function r:NextInteger(min: number, max: number): number
		return min + math.floor(nextFloat() * (max - min + 1))
	end
	return r
end

-- Reads a file of the game, from the working tree or from a git revision.
local function reader(rev: string?): (path: string) -> string
	local cache: { [string]: string } = {}
	return function(path: string): string
		local got = cache[path]
		if got then
			return got
		end
		if rev then
			local r = process.exec("git", { "show", `{rev}:{path}` })
			if not r.ok then
				error(`[call-sim] no {path} at {rev}`)
			end
			got = r.stdout
		else
			got = fs.readFile(path)
		end
		cache[path] = got
		return got
	end
end

local function dirOf(path: string): string
	return string.match(path, "^(.*)/[^/]*$") or "."
end

local function normalise(path: string): string
	local out = {}
	for part in string.gmatch(path, "[^/]+") do
		if part == ".." then
			table.remove(out)
		elseif part ~= "." then
			table.insert(out, part)
		end
	end
	return table.concat(out, "/")
end

-- A stand-in for an Instance path (ReplicatedStorage.Shared.Config.Calls): it only remembers its path.
local function node(path: string)
	return setmetatable({ __path = path }, {
		__index = function(_, key)
			return node(`{path}/{key}`)
		end,
	})
end

-- One loader per source (working tree or revision). Shared modules are kept between runs (they're
-- data and pure rules); server modules are loaded fresh for every run.
function Harness.loader(rev: string?)
	local read = reader(rev)
	local shared: { [string]: any } = {}
	local L = {}

	local function loadShared(path: string): any
		local got = shared[path]
		if got ~= nil then
			return got
		end
		local dir = dirOf(path)
		local function req(target: any): any
			if type(target) == "string" then
				local file = normalise(`{dir}/{target}`)
				if not string.find(file, "%.luau$") then
					file ..= ".luau"
				end
				return loadShared(file)
			end
			error(`[call-sim] {path} requires an instance path: {tostring(target and target.__path)}`)
		end
		local chunk = luau.load(read(path), {
			debugName = path,
			environment = { require = req, script = nil, os = simOs },
		})
		got = chunk()
		shared[path] = got
		return got
	end
	L.shared = loadShared

	-- An instance path under ReplicatedStorage.Shared -> its file in src/shared.
	function L.sharedAt(path: string): any
		local rest = string.match(path, "^RS/Shared/(.+)$")
		if not rest then
			error(`[call-sim] not a shared module: {path}`)
		end
		return loadShared(`src/shared/{rest}.luau`)
	end

	-- A server service's source, loaded with this run's stand-ins. `services` has the stand-ins by
	-- name (and the real modules once loaded); `globals` has game, task, Random, warn and print.
	-- The source is compiled once and run fresh for every run.
	local compiled: { [string]: any } = {}
	function L.server(name: string, services: { [string]: any }, globals: { [string]: any }): any
		local path = `src/server/Services/{name}.luau`
		if not compiled[path] then
			compiled[path] = luau.compile(read(path))
		end
		local function req(target: any): any
			local p = type(target) == "table" and rawget(target, "__path")
			if not p then
				error(`[call-sim] {name} requires {tostring(target)}`)
			end
			if p == "RS/Shared/Net" then
				return services.Net
			end
			local svc = string.match(p, "^Server/(.+)$")
			if svc then
				local got = services[svc]
				if got == nil then
					error(`[call-sim] {name} needs a stand-in for {svc}`)
				end
				return got
			end
			return L.sharedAt(p)
		end
		local env = {
			require = req,
			script = { Name = name, Parent = node("Server") },
			game = globals.game,
			task = globals.task,
			Random = globals.Random,
			warn = globals.warn,
			print = globals.print,
			os = simOs,
		}
		local chunk = luau.load(compiled[path], { debugName = path, environment = env })
		return chunk()
	end

	return L
end

-- A signal stand-in that keeps its handlers.
local function signal()
	local s = { handlers = {} }
	function s:Connect(fn)
		table.insert(self.handlers, fn)
		return { Disconnect = function() end }
	end
	function s:Once(fn)
		return self:Connect(fn)
	end
	return s
end

--[[
Harness.newWorld(L, opts) builds one run:
  opts.seed: number                 -- CallService's Random and nothing else
  opts.level: number                -- the player's level (fixed for the run)
  opts.stars: number                -- their stars (fixed)
  opts.data: table                  -- the save (Contacts, MessageState, Stats, Inventory, Settings, Training)
  opts.noSite: { [string]: true }?  -- "<npcId>|<jobId>" with no job site
  opts.onRing(world, call)          -- a call rang (CallInfo, as the phone gets it)
  opts.messageTickAt: number?       -- first MessageService tick (seconds), then every 60
Returns the world: world.CallService (the real one), world.advance(dt), world.answer(action, id), ...
]]
function Harness.newWorld(L, opts)
	local world: any = {
		clock = 0,
		epoch = 1_800_000_000,
		level = opts.level,
		stars = opts.stars,
		data = opts.data,
		noSite = opts.noSite or {},
		job = nil,
		warnings = {},
		handlers = {},
		lastRingId = nil,
	}
	local NPCs = L.shared("src/shared/Config/NPCs.luau")
	local DogWalks = L.shared("src/shared/Config/DogWalks.luau")

	-- The player's character stands where the run says (world.at: a district's name), in case a
	-- proposed rule reads the position. Today's CallService never does.
	local SPOTS = { Maplewood = { X = 0, Y = 3, Z = 0 }, Westbridge = { X = -300, Y = 3, Z = -700 } }
	local root = {}
	setmetatable(root, {
		__index = function(_, key)
			if key == "Position" then
				return SPOTS[world.at or "Maplewood"] or SPOTS.Maplewood
			end
			return nil
		end,
	})
	local character = { HumanoidRootPart = root, PrimaryPart = root }
	function character:FindFirstChild(childName: string)
		return self[childName]
	end
	function character:GetPivot()
		return { Position = root.Position }
	end
	local player = {
		Name = "QA",
		UserId = 1,
		Character = character,
		CharacterAdded = signal(),
	}
	world.player = player

	-- Net: what the server sends the phone, and the phone's actions.
	local events, funcs = {}, {}
	local Net = {}
	function Net.event(name: string)
		local e = events[name]
		if not e then
			e = {
				OnServerEvent = {
					Connect = function(_, fn)
						world.handlers[name] = fn
					end,
				},
			}
			function e:FireClient(_p, payload)
				if name == "CallUpdate" and payload and payload.ringing and payload.ringing.id ~= world.lastRingId then
					world.lastRingId = payload.ringing.id
					world.fallbackShown = payload.fallback == true
					if opts.onRing then
						opts.onRing(world, payload.ringing)
					end
				end
			end
			function e:FireAllClients() end
			events[name] = e
		end
		return e
	end
	function Net.func(name: string)
		local f = funcs[name]
		if not f then
			f = {}
			funcs[name] = f
		end
		return f
	end

	-- Roblox services
	local Players = { PlayerAdded = signal(), PlayerRemoving = signal() }
	function Players:GetPlayers()
		return { player }
	end
	local RunService = {}
	function RunService:IsStudio()
		return false
	end
	function RunService:IsServer()
		return true
	end
	local Workspace = {}
	function Workspace:GetServerTimeNow()
		return world.epoch + world.clock
	end
	local services = {
		Players = Players,
		RunService = RunService,
		ReplicatedStorage = node("RS"),
		Workspace = Workspace,
	}
	local game = {}
	function game:GetService(name: string)
		local s = services[name]
		if not s then
			error(`[call-sim] no stand-in for the {name} service`)
		end
		return s
	end

	-- task: CallService's loop runs as a coroutine that the run resumes every 0.25 s.
	local loops = {}
	local task = {
		spawn = function(fn, ...)
			local co = coroutine.create(fn)
			table.insert(loops, co)
			local ok, problem = coroutine.resume(co, ...)
			if not ok then
				error(problem)
			end
			return co
		end,
		wait = function(t: number?)
			coroutine.yield()
			return t or 0
		end,
		delay = function() end,
		defer = function() end,
	}
	local globals = {
		game = game,
		task = task,
		Random = {
			new = function(seed: number?)
				return newRandom(seed or opts.seed)
			end,
		},
		warn = function(...)
			table.insert(world.warnings, table.concat({ ... }, " "))
		end,
		print = function() end,
	}

	-- Stand-ins for the server services CallService uses
	local reservedBy: { [string]: any } = {}
	local PlayerDataService = {}
	function PlayerDataService.get(_p)
		return world.data
	end
	function PlayerDataService.onLoaded(cb)
		world.onLoaded = cb
	end
	function PlayerDataService.update(_p, fn)
		fn(world.data)
		return true
	end
	local function siteKey(npcId: string, jobId: string): string
		return `{npcId}|{jobId}`
	end
	local JobService = {}
	function JobService.onEnded(cb)
		world.onEnded = cb
	end
	-- Every customer's job has a site (the map's, in the game) unless the run says otherwise. The
	-- property is the customer's address: one job there at a time.
	function JobService.siteFor(npcId: string, jobId: string, _p): string?
		local npc = NPCs[npcId]
		if not npc or not table.find(npc.jobs, jobId) or world.noSite[siteKey(npcId, jobId)] then
			return nil
		end
		return `{npc.address}:{jobId}`
	end
	local function propertyOf(siteId: string): string
		return string.match(siteId, "^(.*):[^:]*$") or siteId
	end
	function JobService.isFree(siteId: string, p): boolean
		local holder = reservedBy[propertyOf(siteId)]
		return holder == nil or holder == p
	end
	function JobService.reserve(p, siteId: string, alsoHold): boolean
		if not JobService.isFree(siteId, p) then
			return false
		end
		reservedBy[propertyOf(siteId)] = p
		for _, other in alsoHold or {} do
			reservedBy[other] = p
		end
		return true
	end
	function JobService.release(p, siteId: string?)
		if siteId and reservedBy[propertyOf(siteId)] == p then
			reservedBy[propertyOf(siteId)] = nil
		end
	end
	-- As JobService.packFor: the caller, then the nearest other dogs nobody else holds.
	function JobService.packFor(p, npcId: string, count: number)
		local caller = NPCs[npcId]
		if not caller or not caller.dog then
			return {}
		end
		local others = {}
		for _, npc in NPCs do
			local holder = reservedBy[npc.address]
			if npc.dog and npc.address ~= caller.address and (holder == nil or holder == p) then
				table.insert(others, npc.address)
			end
		end
		local ids = {}
		for _, address in DogWalks.choosePack(caller.address, others, count) do
			for id, npc in NPCs do
				if npc.address == address and npc.dog then
					table.insert(ids, id)
					break
				end
			end
		end
		return ids
	end
	function JobService.packHomes(pack)
		if not pack or #pack < 2 then
			return nil
		end
		local homes = {}
		for i = 2, #pack do
			local npc = NPCs[pack[i]]
			if npc then
				table.insert(homes, npc.address)
			end
		end
		return homes
	end
	function JobService.begin(_p, call)
		world.job = { call = call, startedAt = world.clock }
		if world.onJobStart then
			world.onJobStart(world, call)
		end
	end
	function JobService.getJob(_p)
		return world.job
	end
	function JobService.tell() end
	local stand = {
		Net = Net,
		PlayerDataService = PlayerDataService,
		JobService = JobService,
		MetricsService = { call = function() end },
		ProgressionService = {
			getLevel = function()
				return world.level
			end,
		},
		ReputationService = {
			getStars = function()
				return world.stars
			end,
		},
		InventoryService = { onBought = function() end },
	}
	current = world
	stand.ContactService = L.server("ContactService", stand, globals)
	stand.CargoService = L.server("CargoService", stand, globals)
	world.ContactService = stand.ContactService
	world.CargoService = stand.CargoService
	world.JobService = JobService
	local CallService = L.server("CallService", stand, globals)
	world.CallService = CallService
	CallService.Start()
	world.onLoaded(player, world.data)
	world.loops = loops

	-- Westbridge's welcome and introductions, as MessageService's tick sends them (every 60 s).
	local MessageRules = L.shared("src/shared/Util/MessageRules.luau")
	local Messages = L.shared("src/shared/Config/Messages.luau")
	local MessageTexts = L.shared("src/shared/Config/MessageTexts.luau")
	local Districts = L.shared("src/shared/Config/Districts.luau")
	world.data.MessageState = MessageRules.cleanState(world.data.MessageState)
	world.joinedAt = world.epoch + (opts.joinedAgo and -opts.joinedAgo or 0)
	world.nextMessageTick = opts.messageTickAt or 30
	world.intros = {}
	local function messageTick()
		local data = world.data
		local state = data.MessageState
		if not state.Started then
			return
		end
		local contacts = data.Contacts
		local now = math.floor(world.epoch + world.clock)
		local wb = Districts.Westbridge
		local m = MessageRules.westbridgeDue({
			config = Messages,
			texts = MessageTexts,
			level = world.level,
			unlockLevel = if wb then wb.unlockLevel else math.huge,
			known = function(npcId: string): boolean
				return contacts[npcId] ~= nil or state.Intros[npcId] ~= nil
			end,
			jobsDone = function(npcId: string): number
				local c = contacts[npcId]
				return if type(c) == "table" and type(c.jobsDone) == "number" then c.jobsDone else 0
			end,
			levelOf = function(npcId: string): number
				local npc = NPCs[npcId]
				return if npc then npc.levelRequired else math.huge
			end,
			joinedAt = world.joinedAt,
			now = now,
			state = state,
		})
		if m then
			MessageRules.remember(state, m, now)
			if m.about then
				for _, id in m.about do
					table.insert(world.intros, { npcId = id, at = world.clock })
				end
			end
		end
	end

	-- Moves the clock on by `dt`, 0.25 s at a time (CallService's tick), doing what's due.
	function world.advance(dt: number)
		local stop = world.clock + dt
		while world.clock < stop - 1e-9 do
			current = world
			world.clock += 0.25
			if world.clock >= world.nextMessageTick then
				messageTick()
				world.nextMessageTick += 60
			end
			if world.job and world.job.endsAt and world.clock >= world.job.endsAt then
				world.finishJob()
			end
			if world.pending and world.clock >= world.pending.at then
				local p = world.pending
				world.pending = nil
				if p.action ~= "Miss" then
					world.handlers.CallAction(player, p.action, p.id)
				end
			end
			for _, co in loops do
				if coroutine.status(co) == "suspended" then
					local ok, problem = coroutine.resume(co)
					if not ok then
						error(problem)
					end
				end
			end
		end
	end

	-- The player's answer to the ringing call, `delay` seconds from now: "Accept", "Decline" or
	-- "Miss" (let it ring out).
	function world.answer(action: string, id: string, delay: number)
		world.pending = { action = action, id = id, at = world.clock + delay }
	end

	-- The accepted job finishes now: what JobService does at the end that the calls see (the
	-- customer's record and the player's job counts), then CallService hears it ended.
	function world.finishJob()
		local job = world.job
		if not job then
			return
		end
		local call = job.call
		world.job = nil
		current = world
		stand.ContactService.recordJob(player, call.npcId, call.jobId, 0)
		local stats = world.data.Stats
		stats.ByJob[call.jobId] = (stats.ByJob[call.jobId] or 0) + 1
		if call.packages then
			stats.LargestRoute = math.max(stats.LargestRoute or 0, call.packages)
		end
		JobService.release(player, call.siteId)
		if world.onJobEnd then
			world.onJobEnd(world, call)
		end
		world.onEnded(player, true, "Finished")
	end

	return world
end

return Harness
