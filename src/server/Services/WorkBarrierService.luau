--!strict
-- Closed work areas (Julie, 2026-12-21): while a taped area is being worked, a ridden bike or a
-- driven vehicle stops at its edge and people on foot walk through. The side of it that stops them:
-- the job (JobService) says when an area closes and opens, and draws the tape, the dots and the sign.
--
-- The barrier is invisible panels in the "WorkBarrier" collision group (CollisionService), which
-- meets only driven vehicles and riders. Nothing about how anything drives or rides changes: it's a
-- wall to them, like any other.
--
-- Nobody is ever shut in: whatever is inside as an area closes, or turns up inside later, passes out
-- freely, and the barrier stops it again once it's out. VehicleService and DrivingService say who is
-- out and about (addSource): they require this, so this requires neither.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local WorkArea = require(ReplicatedStorage.Shared.Util.WorkArea)
local CollisionService = require(script.Parent.CollisionService)

local WorkBarrierService = {}

export type Box = WorkArea.Box
-- Someone riding or a vehicle out: its solid parts, how to let it through, and who to tell.
export type Mover = {
	key: Instance,
	bodies: { WorkArea.Body },
	setPass: (passing: boolean) -> (),
	tell: ((text: string) -> ())?,
}

local TICK = 0.25 -- seconds between looks, only while something is closed
local TELL_EVERY = 8 -- seconds before the same player is told again
local NEAR = 1 -- studs from the edge that counts as stopped at it

WorkBarrierService.STOPPED = "Workers present: no entry until the work is done"
WorkBarrierService.INSIDE = "Workers present: please leave this area"

-- `out`: who this area is letting out now
type Area = {
	boxes: { Box },
	behind: { Box },
	model: Model,
	owner: Player?,
	out: { [Instance]: boolean },
}

local areas: { [string]: Area } = {}
local sources: { () -> { Mover } } = {}
local passing: { [Instance]: (passing: boolean) -> () } = {}
local toldAt: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
local folder: Folder
local running = false

-- A solid part as the sums see it.
function WorkBarrierService.body(cframe: CFrame, size: Vector3): WorkArea.Body
	local corners = {}
	for _, sx in { -0.5, 0.5 } do
		for _, sy in { -0.5, 0.5 } do
			for _, sz in { -0.5, 0.5 } do
				local p = cframe * Vector3.new(size.X * sx, size.Y * sy, size.Z * sz)
				table.insert(corners, { x = p.X, y = p.Y, z = p.Z })
			end
		end
	end
	local axes = {}
	for _, v in { cframe.XVector, cframe.ZVector } do
		local flat = Vector3.new(v.X, 0, v.Z)
		if flat.Magnitude > 0.1 then
			local u = flat.Unit
			table.insert(axes, { x = u.X, z = u.Z })
		end
	end
	return { corners = corners, axes = axes }
end

-- Who is out: each kind's service adds its own.
function WorkBarrierService.addSource(fn: () -> { Mover })
	table.insert(sources, fn)
end

local function movers(): { Mover }
	local list = {}
	for _, fn in sources do
		for _, m in fn() do
			table.insert(list, m)
		end
	end
	return list
end

-- One look at everyone. `closing`: the area closing this moment.
local function look(closing: Area?)
	local now = os.clock()
	local seen: { [Instance]: boolean } = {}
	for _, m in movers() do
		seen[m.key] = true
		local had = passing[m.key] ~= nil
		local pass, near = false, false
		for _, area in areas do
			if
				WorkArea.passes(area.boxes, m.bodies, area.out[m.key] == true, area == closing, area.behind)
			then
				pass = true
				area.out[m.key] = true
			else
				area.out[m.key] = nil
				near = near or WorkArea.anyOver(area.boxes, m.bodies, NEAR)
			end
		end
		if pass then
			passing[m.key] = m.setPass
		else
			passing[m.key] = nil
		end
		if pass ~= had then
			m.setPass(pass)
		end
		if m.tell and (pass or near) and now - (toldAt[m.key] or -math.huge) >= TELL_EVERY then
			toldAt[m.key] = now
			m.tell(if pass then WorkBarrierService.INSIDE else WorkBarrierService.STOPPED)
		end
	end
	-- (off the bike, or the vehicle removed: its own service has already put it back)
	for key in passing do
		if not seen[key] then
			passing[key] = nil
		end
	end
	for _, area in areas do
		for key in area.out do
			if not seen[key] then
				area.out[key] = nil
			end
		end
	end
end

local function run()
	if running then
		return
	end
	running = true
	task.spawn(function()
		while next(areas) do
			task.wait(TICK)
			local ok, problem = pcall(look, nil)
			if not ok then
				warn(`[WorkBarrier] {problem}`)
			end
		end
		running = false
	end)
end

-- Closes an area until open(key). `owner`: whose job it is; the area also opens if they leave the
-- game. `behind`: ground whose only way out is through the area; it stays open, and whoever is on it
-- as the area closes may drive out through. False (and nothing closes) if a box isn't sound.
function WorkBarrierService.close(key: string, boxes: { Box }, owner: Player?, behind: { Box }?): boolean
	if #boxes == 0 then
		return false
	end
	for _, list in { boxes, behind or {} } do
		for _, b in list do
			if not WorkArea.boxOk(b) then
				warn(`[WorkBarrier] {key}: a box isn't sound, so it stays open`)
				return false
			end
		end
	end
	WorkBarrierService.open(key)
	local model = Instance.new("Model")
	model.Name = key
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	for _, b in boxes do
		for _, p in WorkArea.panels(b) do
			local part = Instance.new("Part")
			part.Name = "Panel"
			part.Anchored = true
			part.CanCollide = true
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Transparency = 1
			part.CollisionGroup = CollisionService.BARRIER
			part.CustomPhysicalProperties = PhysicalProperties.new(1, 0, 0, 100, 100) -- no grip, no bounce
			part.Size = Vector3.new(p.sx, p.sy, p.sz)
			part.CFrame = CFrame.new(p.x, p.y, p.z)
			-- people on foot walk through, so their job's trail may too (as through a closed door)
			local through = Instance.new("PathfindingModifier")
			through.PassThrough = true
			through.Parent = part
			part.Parent = model
		end
		-- the ground inside costs the trail more (NavigationController), so anyone else's goes round
		local ground = Instance.new("Part")
		ground.Name = "Ground"
		ground.Anchored = true
		ground.CanCollide = false
		ground.CanQuery = false
		ground.CanTouch = true -- (the path map leaves out a part that is not solid, queried or touched; nothing listens for touches)
		ground.CastShadow = false
		ground.Transparency = 1
		ground.Size = Vector3.new(b.x1 - b.x0, WorkArea.HEIGHT + WorkArea.BELOW, b.z1 - b.z0)
		ground.CFrame =
			CFrame.new((b.x0 + b.x1) / 2, b.y + (WorkArea.HEIGHT - WorkArea.BELOW) / 2, (b.z0 + b.z1) / 2)
		local cost = Instance.new("PathfindingModifier")
		cost.Label = "WorkArea"
		cost.Parent = ground
		ground.Parent = model
	end
	local area: Area = {
		boxes = table.clone(boxes),
		behind = table.clone(behind or {}),
		model = model,
		owner = owner,
		out = {},
	}
	areas[key] = area
	-- whoever is over the line is let out first, then the barrier goes up
	local ok, problem = pcall(look, area)
	if not ok then
		warn(`[WorkBarrier] {problem}`)
	end
	model.Parent = folder
	run()
	return true
end

function WorkBarrierService.open(key: string)
	local area = areas[key]
	if not area then
		return
	end
	areas[key] = nil
	area.model:Destroy()
	if not next(areas) then
		for k, setPass in passing do
			passing[k] = nil
			setPass(false)
		end
	end
end

function WorkBarrierService.isClosed(key: string): boolean
	return areas[key] ~= nil
end

-- Is this point in (or within `margin` of) a closed area?
function WorkBarrierService.contains(at: Vector3, margin: number?): boolean
	for _, area in areas do
		if WorkArea.contains(area.boxes, at.X, at.Y, at.Z, margin or 0) then
			return true
		end
	end
	return false
end

-- Would these solid parts stand in a closed area?
function WorkBarrierService.blocks(bodies: { WorkArea.Body }): boolean
	for _, area in areas do
		if WorkArea.anyOver(area.boxes, bodies, 0) then
			return true
		end
	end
	return false
end

-- Is a ridden bike or any vehicle that's out (parked or driven) in these boxes now? A call whose area
-- is occupied isn't offered. `behind`, as in close: a truck in the well would be shut in.
function WorkBarrierService.occupied(boxes: { Box }, behind: { Box }?): boolean
	for _, m in movers() do
		if WorkArea.anyOver(boxes, m.bodies, 0) or (behind and WorkArea.anyOver(behind, m.bodies, 0)) then
			return true
		end
	end
	return false
end

function WorkBarrierService.Init()
	folder = Instance.new("Folder")
	folder.Name = "WorkBarriers"
	folder.Parent = Workspace
end

function WorkBarrierService.Start()
	Players.PlayerRemoving:Connect(function(player)
		for key, area in areas do
			if area.owner == player then
				WorkBarrierService.open(key)
			end
		end
	end)
end

return WorkBarrierService
