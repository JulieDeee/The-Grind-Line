-- Guides the player to their accepted job (mockups/index.html section 9):
--   * a dotted gold trail on the ground along the walking route (PathfindingService), redrawn as
--     the player moves. Where no route reaches the job, the dots go to the closest place that can be
--     walked to, then straight on to it (Util/GuideRoute): always dots, never a solid line (Julie,
--     2026-12-24). A door too tight for the usual search gets a second, tighter one;
--   * a gold pin over the job site with the customer's name and the distance, and a ring on the
--     ground where the job is.
-- Everything here is local to this player. The server decides when they have arrived.
--
-- Community events (Milestone 5A.2, EventController) use the same guide for a run's next
-- checkpoint. A job always comes first: the two never happen together, but a job's guide wins.
-- Directions (Milestone 5A.4, the Community app's Get Directions) lead to a place the player
-- picked; they come last (a job, then a run, then directions) and stop on arrival.
-- (Level 11, Julie 2026-12-19 late, L6) Work inside a building: the guide leads to the building's
-- way in first (the server's `entrance`, World's "WorkEntrance" tag), then on to the floor, and the
-- pin names the work on the way ("Mr. Hayes · floor sweep · 121 m").

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Floors = require(ReplicatedStorage.Shared.Config.Floors)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Porches = require(ReplicatedStorage.Shared.Config.Porches)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local GuideRoute = require(ReplicatedStorage.Shared.Util.GuideRoute)
local Theme = require(ReplicatedStorage.Shared.Theme)

local player = Players.LocalPlayer
local C = Theme.Colors

local NavigationController = {}

local DOT_SPACING = 3 -- studs between trail dots
local MAX_DOTS = 70 -- trail shown at most this far ahead (~210 studs)
local REPATH_SECONDS = 0.6 -- how often to check whether the route needs redrawing
local OFF_ROUTE = 8 -- redraw when the player is this far from the trail
local LANDING = 20 -- studs below a jumping player: how far down the ground is looked for
local PIN_HEIGHT = 9
local LABEL_FADE = 8 -- (Level 11 fix 7) how fast the pin's label fades out over the HUD, and back
local TAG_TEXT = 15 -- the pin label's text size at the HUD's full scale (shrinks with it on phones)
-- PathfindingService costs per material (1 = normal): see computeRoute.
-- `WorkArea`: a closed work area's ground (WorkBarrierService): the trail goes round, never through
-- where a rider would be stopped, unless the job itself is in there. `Jump`: round a parked car, a tow
-- truck's deck or a conveyor, not over it.
local PATH_COSTS =
	{ Grass = 4, LeafyGrass = 4, Ground = 4, Mud = 4, Asphalt = 2.5, WorkArea = 100, Jump = 40 }
-- (dog walks from Level 10 on) With the dogs the trail never goes through a door (DoorService labels them):
-- from the club plaza to Maggie's place behind Town Hall it led in at the front and out at the back.
local OUTDOOR_COSTS = table.clone(PATH_COSTS)
OUTDOOR_COSTS.Door = math.huge

-- `leading`: on a dog walk the guide leads from stop to stop (`target`, named `stopName`).
type JobInfo = {
	npcId: string,
	jobId: string,
	address: string,
	target: Vector3,
	phase: string,
	leading: boolean?,
	area: boolean?, -- (2026-12-31) leading to work that's far off, not to one piece: the trail, with no pin or ring
	piece: boolean?, -- or to one of the last two pieces: a ring small enough to see it in
	stopName: string?,
	-- (playtest 2026-12-13) an apartment: "Apt 2B" on the pin; for an upstairs unit, a spot just
	-- inside its door (the guide leads there first) and the door, highlighted when close
	callId: string?,
	unitLabel: string?,
	door: Vector3?,
	doorModel: Instance?,
	atDoor: boolean?, -- this guide leads to the door, not yet the room
	-- (Level 11, L6) the work ("a floor sweep"), whether it's inside, and the building's way in
	work: string?,
	inside: boolean?,
	entrance: Vector3?,
	entranceName: string?,
	atEntrance: boolean?, -- this guide leads to the way in, not yet the floor
}

local job: JobInfo? = nil -- what the guide shows: the job's, or else the event's
local jobInfo: JobInfo? = nil
local eventInfo: JobInfo? = nil
local placeInfo: JobInfo? = nil -- directions to a place (setDirections)
local placeRadius = 0 -- arrived within this many studs
local directionsListeners: { () -> () } = {}
local guide: { [string]: any }? = nil -- the trail, pin and ring while heading to a job
local route: { Vector3 } = {}
local routeFrom: Vector3? = nil
local routeStart = 1 -- first route point still ahead of the player
local routeVia: any = nil -- the place near the job the route walks to, when the job itself can't be
local routeWhole = false -- it's walked all the way
local routeStraight = false -- no walking route at all: the dots point straight at the job
local routeTries = 0 -- how many times in a row that came out
local offRoute = 0 -- how far the player is from the nearest trail point

local function rootPart(): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function localPart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Parent = parent
	return p
end

local function flat(pos: Vector3): CFrame
	return CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
end

local function clearGuide()
	if guide then
		guide.folder:Destroy()
		guide = nil
	end
	route = {}
	routeFrom = nil
	routeVia = nil
	routeWhole = false
	routeStraight = false
	routeTries = 0
end

local doorPassed: string? = nil -- the job (its call id) whose unit door the player has reached
local DOOR_REACHED = 7 -- studs from the spot inside the unit's door
local DOOR_GLOW = 22 -- studs: the door is highlighted this close

local entrancePassed: string? = nil -- the job (its call id) whose way in the player has reached
local ENTRANCE_REACHED = 5 -- studs from the spot just outside the way in

-- (Level 11, L6) Is the player on the floor of this job's place (Config/Floors) already?
local function onFloor(info: JobInfo): boolean
	local place = Floors.placeFor(info.jobId, info.address) -- (Wave A) the job's own floor first
	local root = rootPart()
	if not place or not root then
		return false
	end
	local at = root.Position
	return math.abs(at.Y - 3 - place.y) <= 4 and Floors.within(place.areas, at.X, at.Z)
end

-- The pin's words for the work: "a floor sweep" -> "floor sweep".
local function shortWork(work: unknown): string?
	if type(work) ~= "string" or work == "" then
		return nil
	end
	return (string.gsub(work, "^an? ", ""))
end

-- Heading to an upstairs apartment, the guide leads to the unit's door first, then the room.
-- (Level 11, L6) Heading to work inside a building, it leads to the way in first, then the floor
-- (not if the player is on the floor already).
local function aim(info: JobInfo?): JobInfo?
	if
		info
		and info.phase == "Travel"
		and typeof(info.entrance) == "Vector3"
		and (info.callId or "") ~= entrancePassed
		and not onFloor(info)
	then
		local copy = table.clone(info)
		copy.target = info.entrance :: Vector3
		copy.atEntrance = true
		copy.stopName = `{info.address}  ·  {info.entranceName or "entrance"}`
		return copy
	end
	if
		info
		and info.phase == "Travel"
		and typeof(info.door) == "Vector3"
		and (info.callId or "") ~= doorPassed
	then
		local copy = table.clone(info)
		copy.target = info.door :: Vector3
		copy.atDoor = true
		return copy
	end
	return info
end

-- The HUD's ScreenGui (HudController builds it once data has loaded), found once and kept.
local hudGui: ScreenGui? = nil
local function findHud(): ScreenGui?
	if not hudGui or not hudGui.Parent then
		local playerGui = player:FindFirstChildOfClass("PlayerGui")
		hudGui = if playerGui then playerGui:FindFirstChild("Hud") :: ScreenGui? else nil
	end
	return hudGui
end

-- (Level 11, Department 12, Gameplay's call 2026-12-20) The pin label's text size: smaller with the
-- HUD on phones (Hud's UIScale, 0.72 at the smallest: 11 pt), never larger than on desktop. Only the
-- text changes; the billboard and the label's place and height stay, so fix 7's box stays right.
local function tagTextSize(): number
	local gui = findHud()
	local uiScale = if gui then gui:FindFirstChildOfClass("UIScale") else nil
	local scale = if uiScale then uiScale.Scale else 1
	return math.round(TAG_TEXT * math.min(scale, 1))
end

local PIECE_RING = 3.6 -- (Julie, 2026-12-31) studs across: ten covered a whole flower bed, the weed in it too

local function buildGuide(info: JobInfo)
	clearGuide()
	local folder = Instance.new("Folder")
	folder.Name = "JobGuide"
	local target = info.target

	-- the unit's door, outlined in gold once the player is close (update)
	local highlight: Highlight? = nil
	if typeof(info.doorModel) == "Instance" and (info.doorModel :: Instance):IsA("Model") then
		local h = Instance.new("Highlight")
		h.Name = "DoorHighlight"
		h.Adornee = info.doorModel
		h.FillColor = C.Gold
		h.FillTransparency = 0.75
		h.OutlineColor = C.Gold
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Enabled = false
		h.Parent = folder
		highlight = h
	end

	-- Ring on the ground where the job is
	local wide = if info.piece then PIECE_RING else 10
	local ring = localPart(
		folder,
		"Ring",
		Vector3.new(0.2, wide, wide),
		flat(target + Vector3.new(0, 0.15, 0)),
		C.Gold
	)
	ring.Shape = Enum.PartType.Cylinder
	ring.Transparency = 0.55

	-- Pin above it: a gold circle with a point, and a label with the customer and distance
	local anchor = localPart(
		folder,
		"PinAnchor",
		Vector3.one,
		CFrame.new(target + Vector3.new(0, PIN_HEIGHT, 0)),
		C.Gold
	)
	anchor.Transparency = 1
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Pin"
	billboard.Size = UDim2.fromOffset(220, 90)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.MaxDistance = 5000
	billboard.Adornee = anchor
	billboard.Parent = anchor

	local point = Instance.new("Frame")
	point.AnchorPoint = Vector2.new(0.5, 0.5)
	point.Position = UDim2.fromOffset(110, 34)
	point.Size = UDim2.fromOffset(18, 18)
	point.Rotation = 45
	point.BackgroundColor3 = C.Gold
	point.BorderSizePixel = 0
	point.Parent = billboard
	local head = Instance.new("Frame")
	head.AnchorPoint = Vector2.new(0.5, 0)
	head.Position = UDim2.fromOffset(110, 0)
	head.Size = UDim2.fromOffset(36, 36)
	head.BackgroundColor3 = C.Gold
	head.Parent = billboard
	local headCorner = Instance.new("UICorner")
	headCorner.CornerRadius = UDim.new(0.5, 0)
	headCorner.Parent = head
	local stroke = Instance.new("UIStroke")
	stroke.Color = C.White
	stroke.Thickness = 3
	stroke.Parent = head
	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(12, 12)
	dot.BackgroundColor3 = C.White
	dot.Parent = head
	local dotCorner = headCorner:Clone()
	dotCorner.Parent = dot

	local tag = Instance.new("TextLabel")
	tag.Name = "Label"
	tag.AnchorPoint = Vector2.new(0.5, 0)
	tag.Position = UDim2.fromOffset(110, 50)
	tag.Size = UDim2.fromOffset(0, 26)
	tag.AutomaticSize = Enum.AutomaticSize.X
	tag.BackgroundColor3 = C.Navy
	tag.BackgroundTransparency = 0.15
	tag.TextColor3 = C.White
	tag.Font = Theme.Fonts.Bold
	tag.TextSize = tagTextSize()
	tag.Text = ""
	tag.Parent = billboard
	local tagCorner = Instance.new("UICorner")
	tagCorner.CornerRadius = UDim.new(0.5, 0)
	tagCorner.Parent = tag
	local tagPad = Instance.new("UIPadding")
	tagPad.PaddingLeft = UDim.new(0, 10)
	tagPad.PaddingRight = UDim.new(0, 10)
	tagPad.Parent = tag

	-- Trail dots (reused every frame; hidden until placed)
	local dots = {}
	for i = 1, MAX_DOTS do
		local d = localPart(folder, "TrailDot", Vector3.new(0.12, 0.9, 0.9), flat(target), C.Gold)
		d.Shape = Enum.PartType.Cylinder
		d.Transparency = 1
		dots[i] = d
	end

	-- (Julie, 2026-12-31: "the yellow spot was too much") to where the work is: the trail alone
	if info.area then
		ring.Transparency = 1
		billboard.Enabled = false
	end

	folder.Parent = Workspace
	guide = {
		folder = folder,
		ring = ring,
		wide = wide,
		anchor = anchor,
		label = tag,
		labelFade = 0, -- 0 shown, 1 faded out (fix 7)
		dots = dots,
		at = {}, -- where each shown dot is (nil: hidden)
		highlight = highlight,
	}
end

-- The route's points are coarse on slopes (a few studs above the apartment's back stair), so each
-- one is dropped onto what's under it: the ground, a floor or a stair tread (treads don't collide,
-- so anything visible counts; invisible parts count only if they're solid, like the stair's ramp).
local DROP_UP, DROP_DOWN = 2.5, 6
local function onGround(p: Vector3, ignore: { Instance }): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = false
	local skip = table.clone(ignore)
	for _ = 1, 4 do
		params.FilterDescendantsInstances = skip
		local hit = Workspace:Raycast(
			p + Vector3.new(0, DROP_UP, 0),
			Vector3.new(0, -(DROP_UP + DROP_DOWN), 0),
			params
		)
		if not hit then
			return p
		end
		local part = hit.Instance
		if not part:IsA("BasePart") or part.CanCollide or part.Transparency < 0.95 then
			return hit.Position
		end
		table.insert(skip, part)
	end
	return p
end

-- Works out the walking route from the player to the job and turns it into trail points.
local function computeRoute(from: Vector3, target: Vector3)
	local agent = {
		-- 1.75, not 2: the apartment's back stair is 3.7 studs wide, and a 4-stud figure only
		-- squeezes up it on short searches (routes from the street to 1B and 2B failed)
		AgentRadius = 1.75,
		AgentHeight = 5,
		AgentCanJump = true,
		WaypointSpacing = DOT_SPACING,
		-- Stay on sidewalks and paths: grass and roads cost more, so the trail only crosses a lawn
		-- or a street where it has to (the job is on the lawn, the crossing at a corner), the way a
		-- person walks, not a straight line through the flower beds and past tree trunks.
		Costs = PATH_COSTS,
	}
	local tightAgent = table.clone(agent)
	local dogs = false
	if job and job.leading and DogWalks.WALKS[job.jobId] then
		agent.Costs = OUTDOOR_COSTS -- (the tight search keeps the doors: the way out, if the player is indoors)
		dogs = true
	end
	local path = PathfindingService:CreatePath(agent)
	tightAgent.AgentRadius = 1 -- a person's own width: doors under 3.5 studs, a gap beside a car
	local tightPath = PathfindingService:CreatePath(tightAgent)
	local mine = guide
	local ignore: { Instance } = { mine and mine.folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = ignore
	overlap.RespectCanCollide = true
	overlap.MaxParts = 1
	local down = RaycastParams.new()
	down.FilterType = Enum.RaycastFilterType.Exclude
	down.FilterDescendantsInstances = ignore
	down.RespectCanCollide = true

	local world: GuideRoute.World = {
		path = function(a, b, tight)
			local search = if tight then tightPath else path
			local ok = pcall(function()
				search:ComputeAsync(Vector3.new(a.x, a.y, a.z), Vector3.new(b.x, b.y, b.z))
			end)
			if not ok or search.Status ~= Enum.PathStatus.Success then
				return nil
			end
			local points = {}
			for i, waypoint in search:GetWaypoints() do
				if i > 1 then -- the first waypoint is where the search began
					local p = waypoint.Position
					local hop = waypoint.Action == Enum.PathWaypointAction.Jump
					table.insert(points, { x = p.X, y = p.Y, z = p.Z, hop = hop })
				end
			end
			return points
		end,
		stand = function(at, tight)
			local hit = Workspace:Raycast(Vector3.new(at.x, at.y + 3, at.z), Vector3.new(0, -9, 0), down)
			if not hit then
				return nil
			end
			-- room for a person above the ground (a step or a kerb is fine)
			local body = CFrame.new(hit.Position + Vector3.new(0, 3.2, 0))
			local room = if tight then Vector3.new(2, 3.6, 2) else Vector3.new(3, 3.6, 3)
			if #Workspace:GetPartBoundsInBox(body, room, overlap) > 0 then
				return nil
			end
			return { x = hit.Position.X, y = hit.Position.Y + 1, z = hit.Position.Z }
		end,
		clear = function(a, b)
			local start = Vector3.new(a.x, a.y, a.z)
			return Workspace:Raycast(start, Vector3.new(b.x, b.y + 2, b.z) - start, down) == nil
		end,
		wanted = function()
			return guide ~= nil and guide == mine and job ~= nil
		end,
		roomy = dogs,
		porch = Porches.way,
		round = Porches.round,
		doorway = Porches.doorway,
	}
	-- on foot, from the ground, never from the height of a jump
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local below = if humanoid and not humanoid.Sit
		then Workspace:Raycast(from, Vector3.new(0, -LANDING, 0), down)
		else nil
	local plan = GuideRoute.plan(
		world,
		{ x = from.X, y = GuideRoute.footing(from.Y, below and below.Position.Y), z = from.Z },
		{ x = target.X, y = target.Y, z = target.Z },
		routeVia
	)
	if not plan or not guide or guide ~= mine or not job then
		return
	end
	routeFrom = from
	routeStart = 1
	routeVia = plan.via
	routeWhole = plan.whole
	routeStraight = plan.straight
	routeTries = if plan.straight then routeTries + 1 else 0
	route = {}
	for _, p in plan.points do
		table.insert(route, onGround(Vector3.new(p.x, p.y, p.z), ignore))
	end
end

local function show(nextJob: JobInfo?)
	nextJob = aim(nextJob)
	local previous = job
	local wasHeading = previous ~= nil and (previous.phase == "Travel" or previous.leading == true)
	job = nextJob
	if nextJob and (nextJob.phase == "Travel" or nextJob.leading == true) then
		local moved = previous ~= nil
			and ((previous.target - nextJob.target).Magnitude > 0.5 or previous.area ~= nextJob.area)
		if not wasHeading or not guide or moved then
			buildGuide(nextJob)
		end
	else
		clearGuide()
	end
end

local function setJob(info: unknown, message: unknown)
	local nextJob = if type(info) == "table" then info :: any else nil
	if nextJob and (typeof(nextJob.target) ~= "Vector3" or type(nextJob.npcId) ~= "string") then
		nextJob = nil
	end
	local hadDirections = placeInfo ~= nil
	if nextJob and not jobInfo then
		-- A job starting replaces directions (they don't come back after it). Directions asked for
		-- during a job are kept and show once it's done.
		placeInfo = nil
	end
	jobInfo = nextJob
	show(jobInfo or eventInfo or placeInfo)
	if hadDirections and placeInfo == nil then
		for _, listener in directionsListeners do
			task.spawn(listener)
		end
	end
	local _ = message -- shown by the HUD
end

-- A community event's next spot (`name` on the pin), or nil to stop guiding.
function NavigationController.setEventTarget(target: Vector3?, name: string?)
	if target then
		local same = eventInfo ~= nil and (eventInfo.target - target).Magnitude < 0.5
		if same then
			eventInfo.stopName = name
			return
		end
		eventInfo = {
			npcId = "",
			jobId = "Event",
			address = name or "",
			target = target,
			phase = "Travel",
			leading = true,
			stopName = name,
		}
	elseif eventInfo then
		eventInfo = nil
	else
		return -- nothing changed
	end
	show(jobInfo or eventInfo or placeInfo)
end

local function directionsChanged()
	for _, listener in directionsListeners do
		task.spawn(listener)
	end
end

-- Directions to a place (`name` on the pin), until the player is within `radius` studs of it; nil
-- stops them. A job's or a run's guide shows instead while there is one.
function NavigationController.setDirections(target: Vector3?, name: string?, radius: number?)
	if target then
		placeInfo = {
			npcId = "",
			jobId = "Directions",
			address = name or "",
			target = target,
			phase = "Travel",
			leading = true,
			stopName = name,
		}
		placeRadius = radius or 12
	elseif placeInfo then
		placeInfo = nil
	else
		return
	end
	show(jobInfo or eventInfo or placeInfo)
	directionsChanged()
end

-- Where directions are leading now (the name given), or nil.
-- True while a job's or an event's guide is showing (it comes before any directions).
function NavigationController.guiding(): boolean
	return jobInfo ~= nil or eventInfo ~= nil
end

function NavigationController.directionsTo(): string?
	return if placeInfo then placeInfo.stopName else nil
end

-- Called whenever directions start or stop (arriving stops them).
function NavigationController.onDirectionsChanged(listener: () -> ())
	table.insert(directionsListeners, listener)
end

-- (Level 11 fix 7, Department 12) Whether the pin's label lies over the HUD's left column (cash,
-- level, bike) or the assignment card. Both are in screen pixels: WorldToScreenPoint and the HUD's
-- AbsolutePosition leave out the same top-bar inset.
local function overHud(g: { [string]: any }): boolean
	local camera = Workspace.CurrentCamera
	if not camera then
		return false
	end
	local gui = findHud()
	if not gui or not gui.Enabled then
		return false
	end
	local p, onScreen = camera:WorldToScreenPoint(g.anchor.Position)
	if not onScreen then
		return false
	end
	-- the billboard (220 x 90) is centred on the pin; its label starts 50 px down, 26 tall
	local tag = g.label :: TextLabel
	local w = if tag.AbsoluteSize.X > 0 then tag.AbsoluteSize.X else 220
	local left, top = p.X - w / 2, p.Y + 5
	local right, bottom = left + w, top + 26
	local function hits(o: Instance?): boolean
		if not o or not o:IsA("GuiObject") or not o.Visible then
			return false
		end
		local a, s = o.AbsolutePosition, o.AbsoluteSize
		return left < a.X + s.X and right > a.X and top < a.Y + s.Y and bottom > a.Y
	end
	local column = gui:FindFirstChild("TopLeft")
	if column then
		for _, child in column:GetChildren() do
			if hits(child) then
				return true
			end
		end
	end
	return hits(gui:FindFirstChild("JobTracker"))
end

local function update(dt: number)
	local g = guide
	local current = job
	if not g or not current then
		return
	end
	local root = rootPart()
	if not root then
		return
	end
	local pos = root.Position
	local t = os.clock()

	-- Pin label and ring pulse
	local flatDistance = Vector3.new(current.target.X - pos.X, 0, current.target.Z - pos.Z).Magnitude
	if current == placeInfo and flatDistance <= placeRadius then
		NavigationController.setDirections(nil) -- arrived
		return
	end
	-- (Level 11, L6) at the way in, the guide moves on to the floor
	if current.atEntrance and (flatDistance <= ENTRANCE_REACHED or onFloor(current)) then
		entrancePassed = current.callId or ""
		show(jobInfo or eventInfo or placeInfo)
		return
	end
	local npc = NPCs[current.npcId]
	local name = current.stopName or (if npc then npc.displayName else current.address)
	if type(current.unitLabel) == "string" and not current.stopName then
		name = `{name}  ·  {current.unitLabel}`
	end
	-- (Level 11, L6) on the way to a job, the pin names the work: "Mr. Hayes · floor sweep · 121 m"
	local work = if current.phase == "Travel" and not current.atEntrance then shortWork(current.work) else nil
	if work then
		name = `{name}  ·  {work}`
	end
	g.label.Text = `{name}  ·  {Format.distance(flatDistance)}`
	-- the text follows the HUD's scale, so a rotated or resized screen follows too
	local textSize = tagTextSize()
	if g.label.TextSize ~= textSize then
		g.label.TextSize = textSize
	end
	-- (Level 11 fix 7) the label fades while it lies over the HUD; the pin, ring and trail stay
	local fade = if overHud(g) then 1 else 0
	if g.labelFade ~= fade then
		local step = math.min(1, (tonumber(dt) or 0) * LABEL_FADE)
		g.labelFade = if math.abs(fade - g.labelFade) <= step
			then fade
			else g.labelFade + math.sign(fade - g.labelFade) * step
		g.label.TextTransparency = g.labelFade
		g.label.BackgroundTransparency = 0.15 + 0.85 * g.labelFade
	end
	-- an upstairs apartment: at its door, the guide moves on to the room; the door glows when close
	local door = current.door
	if typeof(door) == "Vector3" then
		local toDoor = (door - pos).Magnitude
		if g.highlight then
			g.highlight.Enabled = toDoor <= DOOR_GLOW
		end
		if current.atDoor and toDoor <= DOOR_REACHED then
			doorPassed = current.callId or ""
			show(jobInfo or eventInfo or placeInfo)
			return
		end
	end
	local pulse = g.wide * (1 + math.sin(t * 3) * 0.08)
	g.ring.Size = Vector3.new(0.2, pulse, pulse)

	-- Skip route points the player has already passed, then lay the dots on the rest. The dots
	-- shimmer in a wave that runs toward the job.
	local best, bestDist = routeStart, math.huge
	for i = routeStart, math.min(#route, routeStart + 12) do
		local d = (route[i] - pos).Magnitude
		if d < bestDist then
			best, bestDist = i, d
		end
	end
	routeStart = best
	offRoute = if #route > 0 then bestDist else 0
	-- (2026-12-14) a dot is moved only when its point changes, and a hidden one is left alone, so
	-- with no route (or a short one) most dots cost nothing each frame
	local at = g.at
	for i, d in g.dots do
		local p = route[routeStart + i - 1]
		if p then
			if at[i] ~= p then
				at[i] = p
				d.CFrame = flat(p + Vector3.new(0, 0.12, 0))
			end
			d.Transparency = 0.15 + 0.45 * (0.5 + 0.5 * math.sin(t * 6 - i * 0.7))
		elseif at[i] ~= nil then
			at[i] = nil
			d.Transparency = 1
		end
	end
end

function NavigationController.Start()
	Net.event("JobUpdate").OnClientEvent:Connect(setJob)
	RunService.Heartbeat:Connect(update)

	-- Redraw the route when the player has moved away from where it was drawn (or it failed).
	-- (2026-12-14) Also every 150 studs along the way: on a phone that has let far streets go, the
	-- route is planned through what's loaded, and the streets ahead load as the player goes.
	local REPLAN_TRAVELLED = 150
	-- A route that ends well short of the job (its streets weren't loaded) is planned afresh each time,
	-- and once on getting to its end.
	local VIA_FAR, VIA_REACHED = 20, 10
	local viaTried: any = nil
	-- And at once when a work area closes or opens (WorkBarrierService): a trail drawn before would
	-- lead a rider into the barrier.
	local areasChanged = false
	task.spawn(function()
		local areas = Workspace:WaitForChild("WorkBarriers")
		local function changed()
			areasChanged = true
		end
		areas.ChildAdded:Connect(changed)
		areas.ChildRemoved:Connect(changed)
	end)
	task.spawn(function()
		while true do
			task.wait(REPATH_SECONDS)
			local current = job
			local root = rootPart()
			if guide and current and (current.phase == "Travel" or current.leading == true) and root then
				local pos = root.Position
				local moved = if routeFrom then (pos - routeFrom).Magnitude else math.huge
				local via = routeVia
				local short = via ~= nil
					and not routeWhole
					and Vector3.new(via.x - current.target.X, 0, via.z - current.target.Z).Magnitude
						> VIA_FAR
				local atVia = short
					and viaTried ~= via
					and Vector3.new(via.x - pos.X, 0, via.z - pos.Z).Magnitude < VIA_REACHED
				if
					areasChanged
					or atVia
					or routeFrom == nil
					or (routeStraight and GuideRoute.again(
						moved,
						(current.target - pos).Magnitude,
						routeTries
					))
					or (not routeStraight and offRoute > OFF_ROUTE)
					or moved > REPLAN_TRAVELLED
				then
					if areasChanged or short then
						routeVia = nil -- the way in may have opened, closed or loaded: look afresh
					end
					areasChanged = false
					computeRoute(pos, current.target)
					if atVia then
						viaTried = routeVia -- (the same end again: not every time round)
					end
				end
			end
		end
	end)
end

return NavigationController
