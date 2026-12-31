-- (Off; docs/gameplay/LEVEL_15_IDEAS.md section 2) The helper: a person in work clothes who does a third of the work on
-- a whole property's stops. Who has one, hiring one with cash, and what they do on the job. The terms are
-- Config/Helper, their share and their way round Util/HelperWork; JobService counts their spots as the player's own,
-- and HelperController walks them on every screen.
--
--   * They come when the work at a stop begins and leave when it ends, however it ends: finished, quit, or the player
--     gone. A stop put aside on the way there never had one. Nothing of theirs is saved but that they were hired.
--   * They only do what they're owed (one spot for two of the player's), so they stop when the player does.
--   * Two players at neighboring stops have a helper each, on their own job's spots.
--
-- All of it waits for Helper.open(). A tester's trial helper needs only Level 15's switch: it's this visit's, costs
-- nothing and never touches a save.

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Helper = require(ReplicatedStorage.Shared.Config.Helper)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Pedestrians = require(ReplicatedStorage.Shared.Config.Pedestrians)
local Properties = require(ReplicatedStorage.Shared.Config.Properties)
local Windows = require(ReplicatedStorage.Shared.Config.Windows)
local Net = require(ReplicatedStorage.Shared.Net)
local HelperWork = require(ReplicatedStorage.Shared.Util.HelperWork)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local EconomyService = require(script.Parent.EconomyService)
local EquipmentService = require(script.Parent.EquipmentService)
local JobService = require(script.Parent.JobService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local TesterSaveService = require(script.Parent.TesterSaveService)

export type Result = { ok: boolean, reason: string?, message: string? }

local HelperService = {}

local TICK = 0.15
local ACTIVE = 4 -- seconds after the player's last spot that the helper still walks on to the next place
local NEAR = 0.35 -- studs: they're there
local STRAIGHT = 6 -- a longer way than this is looked up, round what's in between
local COME = { { 5, 2 }, { -5, 2 }, { 0, 5 } } -- they step in here beside the player: right, left or behind, where it's open
local LAWN = { Grass = true, Leaves = true } -- worked by walking over all of it, in lanes

-- on foot: clear of posts and cars, or, where there's no such way, close by them
local function foot(radius: number)
	return {
		AgentRadius = radius,
		AgentHeight = 5,
		AgentCanJump = false,
		Costs = { Grass = 1.5, LeafyGrass = 1.5, Ground = 1.5, Mud = 1.5, Asphalt = 2.5 },
	}
end
local FEET = { foot(1.5), foot(1) }

type Worker = {
	job: any,
	step: number,
	model: Model?,
	x: number,
	z: number,
	yaw: number,
	stands: { HelperWork.Stand },
	at: number, -- which stand they're on, or on the way to
	way: { { x: number, y: number, z: number } }?, -- the rest of a longer way there
	asking: boolean?, -- that way is being looked up
	looked: number?, -- the stand whose way was looked at for something in between
	mine: number, -- the player's own spots in this step, and when the last one was
	mineAt: number,
	busy: boolean?, -- a tool is being handed over
}
local workers: { [Player]: Worker } = {}
local trial: { [Player]: boolean } = {}
local folder: Folder

-- Who has one ----------------------------------------------------------------------------------

local function hired(player: Player): boolean
	local data = PlayerDataService.get(player) :: any
	local saved = data and data.Helper
	return type(saved) == "table" and type(saved.HiredAt) == "number"
end

function HelperService.has(player: Player): boolean
	return (Helper.open() and hired(player)) or (Properties.open() and trial[player] == true)
end

local function view(player: Player)
	if not Helper.open() then
		return {
			open = false,
			trial = if Properties.open() and TesterSaveService.isTester(player)
				then trial[player] == true
				else nil,
		}
	end
	local offer = Helper.offer(ProgressionService.getLevel(player), hired(player))
	return {
		open = true,
		have = hired(player),
		offer = offer,
		robux = Helper.ROBUX,
		cash = Helper.CASH,
		trial = if TesterSaveService.isTester(player) then trial[player] == true else nil,
	}
end

local function send(player: Player)
	Net.event("HelperUpdate"):FireClient(player, view(player))
end

-- Once and for good: a second hire changes nothing.
local function keep(player: Player): boolean
	if hired(player) then
		return true
	end
	local kept = PlayerDataService.update(player, function(data: any)
		data.Helper = { HiredAt = os.time() }
	end)
	send(player)
	return kept ~= false and hired(player)
end

-- THE ONE PLACE FOR THE PRODUCT. There is none: no product, no product id and no purchase prompt, until Julie says
-- yes to them (docs/gameplay/HELPER_ROBUX_EXCEPTION_PROPOSAL.md, sections 4 to 6). When there is one, the game's only
-- ProcessReceipt (WallpaperService) calls this for its receipts, and answers PurchaseGranted only on true. It's
-- granted whatever the player's level is by then. Nobody is ever told which way a helper was hired.
function HelperService.bought(player: Player): boolean
	return Helper.OPEN and keep(player)
end

local function hire(player: Player): Result
	if not Helper.open() then
		return { ok = false, reason = "Closed", message = "That isn't open yet" }
	elseif not PlayerDataService.get(player) then
		return { ok = false, reason = "Unknown", message = "One moment" }
	elseif hired(player) then
		return { ok = false, reason = "Have", message = "Your helper is already with you" }
	elseif Helper.offer(ProgressionService.getLevel(player), false) ~= "Cash" then
		return { ok = false, reason = "Level", message = "That isn't open yet" }
	elseif EconomyService.getCash(player) < Helper.CASH then
		return { ok = false, reason = "Cash", message = "You don't have enough cash" }
	elseif not EconomyService.trySpend(player, Helper.CASH, "Helper") then
		return { ok = false, reason = "Cash", message = "You don't have enough cash" }
	end
	keep(player)
	return { ok = true }
end

-- The work -------------------------------------------------------------------------------------

local function show(worker: Worker, doing: string)
	local model = worker.model
	if model then
		model:SetAttribute("At", Vector3.new(worker.x, worker.yaw, worker.z))
		model:SetAttribute("Doing", doing)
	end
end

local function body(player: Player): Model?
	local library = ReplicatedStorage:FindFirstChild("Pedestrians")
	local template = library and library:FindFirstChild(Helper.LOOK)
	local look = Pedestrians.look(Helper.LOOK)
	if not template or not template:IsA("Model") or not look then
		return nil
	end
	local model = template:Clone()
	model.Name = tostring(player.UserId)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			d.CollisionGroup = "Residents"
		end
	end
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		model:Destroy()
		return nil
	end
	root.Anchored = true
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false
	humanoid.BreakJointsOnDeath = false
	model:SetAttribute("Look", Helper.LOOK)
	return model
end

local function leave(player: Player)
	local worker = workers[player]
	workers[player] = nil
	if worker then
		worker.job.theirs = nil
		local model = worker.model
		if model then
			model:SetAttribute("Doing", "Leave") -- (each screen fades them out)
			task.delay(1.5, model.Destroy, model)
		end
	end
end

-- Those who move out of the way themselves: the players, and the helpers.
local function everyone(): { Instance }
	local people: { Instance } = { folder }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(people, player.Character)
		end
	end
	return people
end

-- Which home, bed or lawn each spot of this step is at: the lot it stands on for a street's yards, its bed for the
-- gardens, and one place for anything else.
local function marksOf(job: any, only: ((number) -> boolean)?): { HelperWork.Mark }
	local range = job.steps[job.step]
	local places = JobService.placesOf(job)
	local marks = {}
	for i = range.first, range.last do
		if not job.cleared[i] and (not only or only(i)) then
			local spot = job.spots[i]
			local stand = (job.standAt and job.standAt[i]) or JobService.bedside(job, i)
			table.insert(marks, {
				i = i,
				x = spot.X,
				z = spot.Z,
				y = spot.Y,
				place = places[i] or 1,
				unit = job.windowOf and job.windowOf[i],
				stand = if stand then { stand.X, stand.Z } else nil,
			})
		end
	end
	return marks
end

local function solid(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = everyone()
	params.RespectCanCollide = true
	return params
end

-- Room to stand for a mark: no tree, post or wall there, or in between.
local function room(marks: { HelperWork.Mark }): HelperWork.Open
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = everyone()
	params.RespectCanCollide = true
	params.MaxParts = 1
	local up = (if marks[1] then marks[1].y or 0 else 0) + 3
	local line = solid()
	return function(x: number, z: number, m: HelperWork.Mark): boolean
		local at, mark = Vector3.new(x, up, z), Vector3.new(m.x, up, m.z)
		return #Workspace:GetPartBoundsInRadius(at, 0.8, params) == 0
			and not Workspace:Raycast(mark, at - mark, line)
	end
end

local function lay(worker: Worker, marks: { HelperWork.Mark })
	local job = worker.job
	local step = Jobs[job.jobId].steps[job.step]
	local tool = job.gear.steps[job.step]
	local from = { worker.x, worker.z }
	local theirs = {}
	for _, mark in marks do
		theirs[mark.i] = true
	end
	job.theirs = theirs
	worker.at, worker.way, worker.looked = 1, nil, nil
	worker.stands = {}
	if not LAWN[step.kind] then
		worker.stands = HelperWork.rounds(marks, step.ahead + step.reach * 0.5, from, room(marks))
		return
	end
	local open = room(marks)
	-- a lawn at a time, the nearest first
	local lawns: { [number]: { HelperWork.Mark } } = {}
	local left = {}
	for _, mark in marks do
		if not lawns[mark.place] then
			lawns[mark.place] = {}
			table.insert(left, mark.place)
		end
		table.insert(lawns[mark.place], mark)
	end
	while #left > 0 do
		local best, near = 1, math.huge
		for k, place in left do
			local m = lawns[place][1]
			local d = (m.x - from[1]) ^ 2 + (m.z - from[2]) ^ 2
			if d < near then
				best, near = k, d
			end
		end
		local lanes = HelperWork.lanes(
			lawns[table.remove(left, best) :: number],
			(tool.reach or step.reach) * 1.6,
			step.ahead,
			from,
			open
		)
		table.move(lanes, 1, #lanes, #worker.stands + 1, worker.stands)
		from = { lanes[#lanes].x, lanes[#lanes].z }
	end
end

-- The step's work, shared out. `more`: theirs are all done (the player did some of them): others, the farthest from
-- the player first, as many as they still have to do.
local function share(player: Player, worker: Worker, more: boolean?)
	local job = worker.job
	local range = job.steps[job.step]
	if not more then
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local here = { worker.x, worker.z }
		local mine = HelperWork.mine(
			marksOf(job),
			range.needed,
			if root then { root.Position.X, root.Position.Z } else here,
			here
		)
		lay(
			worker,
			marksOf(job, function(i)
				return mine[i] == true
			end)
		)
		return
	end
	local left = marksOf(job)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local at = root.Position
		table.sort(left, function(a, b)
			return (a.x - at.X) ^ 2 + (a.z - at.Z) ^ 2 > (b.x - at.X) ^ 2 + (b.z - at.Z) ^ 2
		end)
	end
	local want = range.needed // Helper.SHARE - (job.helped and job.helped[job.step] or 0)
	for k = #left, math.max(0, want) + 1, -1 do
		left[k] = nil
	end
	lay(worker, left)
end

local function hand(worker: Worker)
	local job, model = worker.job, worker.model
	local step = Jobs[job.jobId].steps[job.step]
	if not model or not step or model:GetAttribute("Holding") == step.tool then
		return
	end
	model:SetAttribute("Holding", step.tool)
	worker.busy = true
	task.spawn(function()
		local longer = if step.surface == "Window" then Windows.longer(step.from or job.jobId) else 0
		local ok, err = pcall(EquipmentService.equip, model, step.tool, step.ahead, longer)
		if not ok then
			warn(`The helper's {step.tool}: {err}`)
		end
		worker.busy = nil
	end)
end

local function turn(worker: Worker, x: number, z: number)
	local dx, dz = x - worker.x, z - worker.z
	if math.abs(dx) + math.abs(dz) > 0.05 then
		worker.yaw = math.atan2(-dx, -dz)
	end
end

-- Walks up to `far` studs toward (x, z). Once there: what's left of it; nil on the way.
local function walk(worker: Worker, x: number, z: number, far: number): number?
	local dx, dz = x - worker.x, z - worker.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d <= NEAR then
		return far
	end
	turn(worker, x, z)
	if d <= far then
		worker.x, worker.z = x, z
		return far - d
	end
	worker.x += dx / d * far
	worker.z += dz / d * far
	return nil
end

local function groundAt(x: number, z: number, near: number, params: RaycastParams): number
	local hit = Workspace:Raycast(Vector3.new(x, near + 4, z), Vector3.new(0, -10, 0), params)
	return if hit then hit.Position.Y else near
end

-- Something in between, such as a tree on the lawn: they go round it.
local function between(worker: Worker, x: number, z: number, near: number): boolean
	local params = solid()
	local from = Vector3.new(worker.x, groundAt(worker.x, worker.z, near, params) + 2.2, worker.z)
	local to = Vector3.new(x, groundAt(x, z, near, params) + 2.2, z)
	return Workspace:Spherecast(from, 0.7, to - from, params) ~= nil
end

local function askWay(worker: Worker, x: number, z: number, near: number)
	worker.asking = true
	task.spawn(function()
		local params = solid()
		local y0, y1 = groundAt(worker.x, worker.z, near, params), groundAt(x, z, near, params)
		worker.way = HelperWork.way(function(from, to)
			for _, feet in FEET do
				local path = PathfindingService:CreatePath(feet)
				local ok = pcall(function()
					path:ComputeAsync(Vector3.new(from.x, from.y, from.z), Vector3.new(to.x, to.y, to.z))
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					local points = {}
					for k, point in path:GetWaypoints() do
						if k > 1 then
							local at = point.Position
							table.insert(points, { x = at.X, y = at.Y, z = at.Z })
						end
					end
					return points
				end
			end
			return nil
		end, { x = worker.x, y = y0 + 1, z = worker.z }, { x = x, y = y1 + 1, z = z })
		worker.asking = nil
	end)
end

local function tick(player: Player, dt: number)
	local job = JobService.getJob(player) :: any
	local worker = workers[player]
	local wants = job ~= nil
		and job.phase == "Working"
		and Jobs[job.jobId].stopOf ~= nil
		and job.step <= #job.steps
		and HelperService.has(player)
	if worker and (not wants or worker.job ~= job) then
		leave(player)
		worker = nil :: any
	end
	if not wants then
		return
	end
	local now = os.clock()
	if not worker then
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		local at, open = root.CFrame, solid()
		for _, beside in COME do
			local there = root.CFrame * CFrame.new(beside[1], 0, beside[2])
			if not Workspace:Spherecast(root.Position, 0.7, there.Position - root.Position, open) then
				at = there
				break
			end
		end
		local model = body(player)
		worker = {
			job = job,
			step = 0,
			model = model,
			x = at.X,
			z = at.Z,
			yaw = math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z),
			stands = {},
			at = 1,
			mine = 0,
			mineAt = now,
		}
		workers[player] = worker
		if model then
			local body0 = model:FindFirstChild("HumanoidRootPart") :: BasePart
			body0.CFrame = CFrame.new(at.X, root.Position.Y, at.Z) * CFrame.Angles(0, worker.yaw, 0)
			model:SetAttribute("Owner", player.UserId)
			show(worker, "Idle")
			model.Parent = folder
		end
	end
	local s = job.step
	local range = job.steps[s]
	if worker.step ~= s then
		worker.step, worker.mine, worker.mineAt = s, 0, now
		share(player, worker)
		hand(worker)
	end
	local helped = job.helped and job.helped[s] or 0
	local mine = job.counts[s] - helped
	if mine > worker.mine then
		worker.mine, worker.mineAt = mine, now
	end
	local owed = HelperWork.owed(range.needed, mine, helped)
	local active = now - worker.mineAt < ACTIVE
	if worker.busy or worker.asking or not (owed > 0 or active) then
		show(worker, "Idle")
		return
	end
	-- on past what's done already
	local stand = worker.stands[worker.at]
	while stand do
		local left = false
		for _, i in stand.marks do
			left = left or not job.cleared[i]
		end
		if left then
			break
		end
		worker.at += 1
		stand = worker.stands[worker.at]
	end
	if not stand then
		if owed > 0 then
			share(player, worker, true)
		end
		show(worker, "Idle")
		return
	end
	local kind = Jobs[job.jobId].steps[s].kind
	local far = math.sqrt((stand.x - worker.x) ^ 2 + (stand.z - worker.z) ^ 2)
	local way = worker.way
	if not way and worker.looked ~= worker.at then
		worker.looked = worker.at
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local near = if root then root.Position.Y - 3 else 0 -- (the ground they both work on)
		if far > STRAIGHT or (far > 1 and between(worker, stand.x, stand.z, near)) then
			askWay(worker, stand.x, stand.z, near)
			return
		end
	end
	if way then
		local pace: number? = (
			if far > Helper.RUN_FROM then Helper.RUN_SPEED else HelperWork.pace(owed, false)
		) * dt
		while pace and way[1] do
			pace = walk(worker, way[1].x, way[1].z, pace)
			if pace then
				table.remove(way, 1)
			end
		end
		if #way == 0 then
			worker.way = nil
		end
		show(worker, "Walk")
		return
	end
	if not walk(worker, stand.x, stand.z, HelperWork.pace(owed, LAWN[kind] == true) * dt) then
		show(worker, "Work")
		return
	end
	turn(worker, stand.fx, stand.fz)
	if owed > 0 then
		local due = {}
		for _, i in stand.marks do
			if not job.cleared[i] and #due < owed then
				table.insert(due, i)
			end
		end
		JobService.help(player, due)
	end
	show(worker, "Work")
end

function HelperService.Start()
	folder = Instance.new("Folder")
	folder.Name = "Helpers"
	folder.Parent = Workspace

	local limiter = RateLimiter.new(4, 1)
	Net.func("GetHelper").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return nil
		end
		return view(player)
	end
	Net.func("HelperAct").OnServerInvoke = function(player: Player, action: unknown, value: unknown): Result
		if type(action) ~= "string" or not limiter:allow(player) then
			return { ok = false, reason = "Busy", message = "One moment" }
		elseif action == "Hire" then
			return hire(player)
		elseif action == "Trial" and Properties.open() and TesterSaveService.isTester(player) then
			trial[player] = if value == true then true else nil
			send(player)
			return { ok = true }
		end
		return { ok = false, reason = "Closed", message = "That isn't open yet" }
	end
	Players.PlayerRemoving:Connect(function(player)
		leave(player)
		trial[player] = nil
	end)
	if not Properties.open() then
		return -- (no whole properties: no work for a helper)
	end
	JobService.onCompleted(function(player: Player)
		if Helper.open() then
			send(player) -- (a new level may change what's offered)
		end
	end)
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(TICK)
			local now = os.clock()
			local dt = math.min(now - last, 0.5)
			last = now
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(tick, player, dt)
				if not ok then
					warn(`HelperService: {err}`)
					leave(player)
				end
			end
		end
	end)
end

return HelperService
