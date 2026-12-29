--!strict
-- The private driving test panel (Vehicle Gameplay M0; docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md,
-- section 6). Testers spawn, switch, reset and remove driveable vehicles, go to the test sites and
-- put parked vehicles down as obstacles. The client's panel is DriveTestController.
--
--   * Who: in Studio, everyone in the test (the local test players). In Grind Line Test, only the
--     accounts in the server-only setting ServerStorage's "DriveTesters" attribute: user ids,
--     separated by commas. It's never in the code, the docs or anything sent to players. Anywhere
--     else (the live game) this does nothing at all.
--   * Others never get the panel's state, and the server refuses their requests.
--   * Kept apart from real play: test vehicles never touch the inventory, the Garage, saved
--     vehicles, money, XP or jobs (nothing here requires those services). They're never saved, go
--     when the tester leaves, and every action is logged in the output.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Boats = require(ReplicatedStorage.Shared.Config.Boats)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local Net = require(ReplicatedStorage.Shared.Net)
local ForkliftTasks = require(ReplicatedStorage.Shared.Util.ForkliftTasks)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local BoatService = require(script.Parent.BoatService)
local DrivingService = require(script.Parent.DrivingService)
local ForkliftService = require(script.Parent.ForkliftService)
local WorkBarrierService = require(script.Parent.WorkBarrierService)

local DriveTestService = {}

local TEST_PLACE_ID = 120349618372230 -- Grind Line Test
local MAX_OBSTACLES = 3

-- The test sites: on the road, facing along it (yaw: 0 faces north, -90 east, 90 west, 180 south).
-- Each was checked clear for a 9 x 24 vehicle on 2026-12-18.
local SITES = {
	{ id = "Maplewood", name = "Maplewood: Main Street", x = 60, z = 4.5, yaw = -90 },
	{ id = "Boulevard", name = "Westbridge: the Boulevard from the town line", x = -12, z = -300, yaw = 180 },
	{ id = "BoulevardGateway", name = "The Boulevard at Gateway Drive", x = -12, z = -400, yaw = 180 },
	{ id = "BikeLane", name = "Gateway Drive: bike lane and crosswalks", x = 60, z = -427, yaw = -90 },
	{ id = "CornerB", name = "Gateway Drive at the Service Road (corner B)", x = -330, z = -443, yaw = 90 },
	{ id = "Docks", name = "Commerce Park docks (the Service Road)", x = -406, z = -540, yaw = 180 },
	{ id = "CornerA", name = "Commerce Way at the Service Road (corner A)", x = -470, z = -762, yaw = -90 },
	{ id = "LoopWest", name = "The Loop (west)", x = -578, z = -700, yaw = 0 },
	{ id = "AcademyYard", name = "Commercial Driving Academy: the yard", x = -635, z = -700, yaw = 0 },
	{ id = "SkillsPad", name = "Commercial Driving Academy: the skills pad", x = -678, z = -648, yaw = 0 },
	{ id = "TravelCenter", name = "Motor Row: the Travel Center", x = 438, z = -520, yaw = -90 },
	{ id = "TruckLot", name = "Motor Row: the truck parking", x = 459, z = -706, yaw = -90 },
	{ id = "LoopEast", name = "Motor Row: the Loop (east)", x = 588, z = -650, yaw = 0 },
	{ id = "CommercialMotors", name = "Commercial Motors: the service bays", x = 640, z = -690, yaw = 0 },
}
local siteById: { [string]: typeof(SITES[1]) } = {}
for _, s in SITES do
	siteById[s.id] = s
end

-- (Level 14) The forklift tests: the course's stages and the forklift jobs, with their own pallets and tasks
-- (Config/Training, Config/Jobs), switched on or not. Only the driving: no pay, no XP, no credential.
type ForkliftTest = { id: string, name: string, building: string, stages: { any } }
local FORKLIFT_TESTS: { ForkliftTest } = {}
for _, course in Training.COURSES do
	table.insert(FORKLIFT_TESTS, { id = course.id, name = "The whole course", building = course.building, stages = course.stages })
	for i, stage in course.stages do
		table.insert(FORKLIFT_TESTS, { id = `{course.id} {i}`, name = `Stage {i}: {stage.name}`, building = course.building, stages = { stage } })
	end
end
do
	local jobs = {}
	for _, def in Jobs :: any do
		if type(def) == "table" and type(def.pallets) == "table" and type(def.id) == "string" then
			table.insert(jobs, def)
		end
	end
	table.sort(jobs, function(a, b)
		return a.order < b.order
	end)
	for _, def in jobs do
		local p = def.pallets
		table.insert(FORKLIFT_TESTS, { id = def.id, name = `{def.displayName} ({p.building})`, building = p.building, stages = { { name = def.displayName, load = p.load, tasks = p.tasks } } })
	end
end

-- (Level 15) The rowing tests: each course in the lake boat, and the club boat to row about in.
local ROWING_TESTS: { { id: string, name: string, boat: string, course: string? } } = {}
for _, course in Boats.COURSES do
	table.insert(ROWING_TESTS, { id = course.id, name = `{course.name}, lake boat`, boat = "Lake", course = course.id })
end
table.insert(ROWING_TESTS, { id = "TwoLapsClub", name = "Two Laps, club boat", boat = "Club", course = "TwoLaps" })
table.insert(ROWING_TESTS, { id = "About", name = "Just row about, lake boat", boat = "Lake", course = nil })

type Tester = {
	current: DrivingService.Ride?,
	obstacles: { DrivingService.Ride },
	forklift: { test: ForkliftTest, stage: number, run: ForkliftTasks.Run }?,
	rowing: string?, -- the rowing test's name
}
local testers: { [Player]: Tester } = {}

local function enabled(): boolean
	return RunService:IsStudio() or game.PlaceId == TEST_PLACE_ID
end

local function isTester(player: Player): boolean
	if RunService:IsStudio() then
		return true
	end
	if game.PlaceId ~= TEST_PLACE_ID then
		return false
	end
	local list = ServerStorage:GetAttribute("DriveTesters")
	if type(list) ~= "string" then
		return false
	end
	for id in list:gmatch("%d+") do
		if tonumber(id) == player.UserId then
			return true
		end
	end
	return false
end

local function log(player: Player, text: string)
	print(`[DriveTest] {player.Name}: {text}`)
end

local function send(player: Player, message: string?)
	local t = testers[player]
	if not t then
		return
	end
	local list = {}
	for id, d in Vehicles.DRIVEN do
		table.insert(list, { id = id, name = d.name })
	end
	table.sort(list, function(a, b)
		return a.name < b.name
	end)
	local sites = {}
	for _, s in SITES do
		table.insert(sites, { id = s.id, name = s.name })
	end
	local forklifts = {}
	for _, f in FORKLIFT_TESTS do
		table.insert(forklifts, { id = f.id, name = f.name })
	end
	local task: string? = nil
	if t.forklift then
		local run = t.forklift.run
		local i = ForkliftTasks.next(run)
		task = if not ForkliftService.isDriving(player)
			-- (not while they have a test vehicle: it lay across the job card, QA, 2026-12-28)
			then if t.current then nil else "Go to the forklift and press Drive"
			elseif i then run.tasks[i].say
			else "Done. Drive on, or pick another test"
	end
	local rowing = {}
	for _, r in ROWING_TESTS do
		table.insert(rowing, { id = r.id, name = r.name })
	end
	local current = t.current
	Net.event("DriveTestUpdate"):FireClient(player, {
		rowings = rowing,
		rowing = t.rowing,
		forklifts = forklifts,
		forklift = if t.forklift then t.forklift.test.name else nil,
		task = task,
		vehicles = list,
		sites = sites,
		current = if current then current.id else nil,
		model = if current then current.model else nil,
		obstacles = #t.obstacles,
		message = message,
	})
end

local function characterAt(player: Player): CFrame?
	local character = player.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	return if hrp and hrp:IsA("BasePart") then hrp.CFrame else nil
end

local function flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else Vector3.new(0, 0, -1)
end

-- Puts a new test vehicle down beside the player (to their right, left, ahead or behind), parked.
local function spawnBeside(player: Player, id: string): DrivingService.Ride?
	local at = characterAt(player)
	if not at then
		return nil
	end
	local look = flat(at.LookVector)
	local right = Vector3.new(-look.Z, 0, look.X)
	local ground = at.Position - Vector3.new(0, 3, 0)
	local ride = DrivingService.spawn(player, id, CFrame.lookAt(ground + right * 9, ground + right * 9 + look), true)
	if not ride then
		return nil
	end
	for _, off in { right * 9, -right * 9, look * 16, -look * 16, right * 14, -right * 14 } do
		local cf = DrivingService.poseAt(ride, ground + off, look)
		if cf then
			DrivingService.moveTo(ride, cf)
			return ride
		end
	end
	DrivingService.remove(ride)
	return nil
end

-- One stage of a forklift test: its pallets out, and what to do first.
local function startStage(player: Player, t: Tester, test: ForkliftTest, stage: number): boolean
	local s = test.stages[stage]
	if not ForkliftService.test(player, test.building, s.load) then
		return false
	end
	local run = ForkliftTasks.new(s.tasks)
	t.forklift = { test = test, stage = stage, run = run }
	ForkliftService.aim(player, ForkliftTasks.aim(run))
	ForkliftService.accepts(player, ForkliftTasks.accepts(run))
	return true
end

local function onForklift(player: Player, event: ForkliftTasks.Event)
	local t = testers[player]
	local f = t and t.forklift
	if not t or not f then
		return
	elseif event.kind == "Gone" then
		t.forklift = nil
		send(player, "The forklift was put away")
		return
	elseif not ForkliftTasks.hear(f.run, event) then
		if event.kind == "GotIn" or event.kind == "GotOut" then
			send(player)
		end
		return
	end
	if ForkliftTasks.finished(f.run) and f.test.stages[f.stage + 1] then
		log(player, `forklift: finished {f.test.stages[f.stage].name}`)
		if startStage(player, t, f.test, f.stage + 1) then
			send(player, `Next: {f.test.stages[f.stage + 1].name}`)
		end
		return
	end
	ForkliftService.aim(player, ForkliftTasks.aim(f.run))
	send(player)
end

local function onBoat(player: Player, event: BoatService.Event)
	local t = testers[player]
	if not t or not t.rowing then
		return
	elseif event.kind == "Finished" then
		local name = t.rowing
		t.rowing = nil
		BoatService.finish(player)
		log(player, string.format("rowed %s in %.1f s", name, event.seconds or 0))
		send(player, string.format("%s: %.0f seconds", name, event.seconds or 0))
	elseif event.kind == "Out" then
		t.rowing = nil
		log(player, `stopped rowing ({event.why})`)
		send(player, "Back on the deck")
	end
end

local ACTIONS: { [string]: (player: Player, t: Tester, arg: unknown) -> string? } = {
	-- (Level 15) into a boat by the deck, from wherever they are
	Row = function(player, t, arg)
		if t.rowing then
			return "Stop rowing first"
		elseif t.forklift then
			return "End the forklift test first"
		end
		for _, r in ROWING_TESTS do
			if r.id == arg then
				local start = Boats.LAKE.start
				pcall(function()
					player:RequestStreamAroundAsync(Vector3.new(start.x, 2, start.z), 5)
				end)
				if not BoatService.test(player, r.boat, r.course) then
					return "No boat just now: get out of any vehicle first"
				end
				t.rowing = r.name
				log(player, `rowing test {r.id}`)
				return r.name
			end
		end
		return "No such test"
	end,
	-- (Level 14) a forklift of their own, beside it in its bay
	Forklift = function(player, t, arg)
		local test: ForkliftTest? = nil
		for _, f in FORKLIFT_TESTS do
			if f.id == arg then
				test = f
			end
		end
		if not test then
			return "No such test"
		elseif DrivingService.isSeated(player) then
			return "Get out first"
		elseif not startStage(player, t, test, 1) then
			return "No forklift free there now"
		end
		local spot = ForkliftService.beside(player)
		if spot and player.Character then
			pcall(function()
				player:RequestStreamAroundAsync(spot.Position, 5)
			end)
			if player.Character then
				player.Character:PivotTo(spot)
			end
		end
		log(player, `forklift test {test.id}`)
		return "Press Drive at the forklift"
	end,
	EndForklift = function(player, t)
		if not t.forklift then
			return "No forklift test"
		end
		t.forklift = nil
		ForkliftService.finish(player)
		log(player, "ended the forklift test")
		return "Put away"
	end,
	Hello = function()
		return nil
	end,
	-- a vehicle to drive (switching removes the one they had)
	Spawn = function(player, t, arg)
		if type(arg) ~= "string" or not Vehicles.driven(arg) then
			return "No such vehicle"
		end
		if t.current then
			DrivingService.remove(t.current)
			t.current = nil
		end
		local ride = spawnBeside(player, arg)
		if not ride then
			return "No clear spot beside you: try somewhere more open"
		end
		t.current = ride
		log(player, `spawned {arg} at {math.floor(ride.root.Position.X)}, {math.floor(ride.root.Position.Z)}`)
		return `{(Vehicles.driven(arg) :: Vehicles.Driven).name} is beside you`
	end,
	Reset = function(player, t)
		if not t.current then
			return "No test vehicle"
		end
		local ok = DrivingService.reset(t.current, "test panel")
		log(player, `reset {t.current.id}: {ok}`)
		return if ok then "Reset" else "No clear spot nearby"
	end,
	Remove = function(player, t)
		if not t.current then
			return "No test vehicle"
		end
		log(player, `removed {t.current.id}`)
		DrivingService.remove(t.current)
		t.current = nil
		return "Removed"
	end,
	Site = function(player, t, arg)
		local site = if type(arg) == "string" then siteById[arg] else nil
		if not site then
			return "No such site"
		end
		local yaw = math.rad(site.yaw)
		local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local at = Vector3.new(site.x, 0.2, site.z)
		if WorkBarrierService.contains(at) then
			return `Workers present at {site.name}: pick another site`
		end
		pcall(function()
			player:RequestStreamAroundAsync(at, 5)
		end)
		local ride = t.current
		if ride and ride.model.Parent then
			local cf = DrivingService.poseAt(ride, at, look)
			if not cf then
				return "The site is blocked right now"
			end
			DrivingService.moveTo(ride, cf)
			if DrivingService.rideOf(player) ~= ride and player.Character then
				local right = Vector3.new(-look.Z, 0, look.X)
				player.Character:PivotTo(CFrame.lookAt(at - right * (ride.driven.sides + 3) + Vector3.new(0, 3, 0), at + look * 10))
			end
		elseif player.Character then
			player.Character:PivotTo(CFrame.lookAt(at + Vector3.new(0, 3, 0), at + Vector3.new(0, 3, 0) + look))
		end
		log(player, `went to {site.id}`)
		return site.name
	end,
	-- a parked vehicle to drive around or into (up to 3)
	Obstacle = function(player, t, arg)
		if type(arg) ~= "string" or not Vehicles.driven(arg) then
			return "No such vehicle"
		end
		if #t.obstacles >= MAX_OBSTACLES then
			return `At most {MAX_OBSTACLES} parked test vehicles`
		end
		local ride = spawnBeside(player, arg)
		if not ride then
			return "No clear spot beside you"
		end
		ride.model:SetAttribute("Obstacle", true)
		table.insert(t.obstacles, ride)
		log(player, `parked an obstacle {arg}`)
		return "Parked beside you"
	end,
	ClearObstacles = function(player, t)
		for _, ride in t.obstacles do
			if ride.model.Parent then
				DrivingService.remove(ride)
			end
		end
		t.obstacles = {}
		log(player, "cleared obstacles")
		return "Cleared"
	end,
}

function DriveTestService.Start()
	if not enabled() then
		return
	end
	ForkliftService.onEvent(onForklift)
	BoatService.onEvent(onBoat)
	local limiter = RateLimiter.new(6, 2)
	Net.event("DriveTest").OnServerEvent:Connect(function(player: Player, action: unknown, arg: unknown)
		if type(action) ~= "string" or not limiter:allow(player) or not isTester(player) then
			return
		end
		local t = testers[player]
		if not t then
			t = { current = nil, obstacles = {}, forklift = nil, rowing = nil }
			testers[player] = t
		end
		local fn = ACTIONS[action]
		if not fn then
			return
		end
		-- (the list makes way while they row; anything it still sends waits, so nothing lands on the lake)
		if t.rowing and action ~= "Hello" then
			send(player, "Stop rowing first")
			return
		end
		-- a vehicle removed some other way is forgotten
		if t.current and not t.current.model.Parent then
			t.current = nil
		end
		send(player, fn(player, t, arg))
	end)
	local function join(player: Player)
		if isTester(player) then
			testers[player] = { current = nil, obstacles = {}, forklift = nil, rowing = nil }
			send(player)
		end
	end
	for _, player in Players:GetPlayers() do
		task.spawn(join, player)
	end
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(function(player)
		testers[player] = nil -- DrivingService removes their vehicles
	end)
end

return DriveTestService
