-- (Level 16) Dog Visits: the five dogs at home, their bowls and their ball, on the screen of the player who has the
-- job, and a button for each thing done there. Idle until that job starts.
--   * Where everything is: Config/DogVisits. What may be done when: Util/DogVisitRules, the same as the server's
--     (JobService), which is told each time (JobAction) and has the last word: what it refuses is undone here.
--   * Let out, the dog trots off its porch, sniffs about on the grass and comes back; it eats from its bowl; it runs
--     after the ball and brings it back. Its body and walk are PedestrianDogs'.
--   * The bowls are ReplicatedStorage.DogBowls' FoodBowl and WaterBowl. The empty food bowl is the water bowl without
--     its "Water", for they're one design (Julie, 2026-12-27).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local DogVisits = require(ReplicatedStorage.Shared.Config.DogVisits)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local PedestrianDogs = require(script.Parent.PedestrianDogs)
local Rules = require(ReplicatedStorage.Shared.Util.DogVisitRules)

local player = Players.LocalPlayer

local DogVisitController = {}

local JOB = "DogVisits"
local DRAWN = 260 -- studs: farther off, a dog isn't moved or animated
local TURN = 7 -- how quickly a dog turns (per second)
local CATCH_UP = 14 -- studs a second at most, from where it's drawn to where it should be
local LOOKS = 14 -- a waiting dog looks at a player this near
local EATS_AT = 1.45 -- studs from its bowl
local NOSE_DOWN = 0.3 -- radians, eating
local ARC = 5 -- how high the ball flies
local BALL = 0.36
local STAY = 6 -- seconds the dogs stay once the job is done

type Bowl = { empty: Model, full: Model?, water: BasePart?, seen: number }
type Place = {
	home: number,
	at: DogVisits.Home,
	name: string,
	state: Configuration, -- the dog's looks, for PedestrianDogs.make
	dog: PedestrianDogs.Dog?,
	tried: number,
	x: number,
	z: number,
	y: number,
	yaw: number,
	trip: { kind: Rules.Kind, since: number }?,
	ball: BasePart,
	thrown: { from: Vector3, since: number }?,
	food: Bowl,
	water: Bowl,
	prompts: { [number]: ProximityPrompt },
}

local places: { Place } = {}
local done: Rules.Done = {}
local folder: Folder? = nil
local moving: RBXScriptConnection? = nil
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

-- The ground's height at (x, z), looked for from near `lastY`.
local function groundAt(x: number, z: number, lastY: number): number
	local hit = Workspace:Raycast(Vector3.new(x, lastY + 2.5, z), Vector3.new(0, -9, 0), rayParams)
	return if hit then hit.Position.Y else lastY
end

local function yawTo(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

local function still(part: BasePart)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
end

-- Puts a model down with the middle of its underside at `at`.
local function standOn(model: Model, at: Vector3)
	local box, size = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + (at + Vector3.new(0, size.Y / 2, 0) - box.Position))
end

local function bowlModel(name: string, parent: Instance, at: Vector3): Model?
	local kit = ReplicatedStorage:FindFirstChild("DogBowls")
	local template = kit and kit:FindFirstChild(name)
	if not (template and template:IsA("Model")) then
		return nil
	end
	local model = template:Clone()
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			still(d)
		end
	end
	standOn(model, at)
	model.Parent = parent
	return model
end

-- A bowl on the ground, empty. (Without the kit, a plain steel one: the job can always be done.)
local function makeBowl(kind: "Food" | "Water", parent: Instance, at: Vector3): Bowl
	local empty = bowlModel("WaterBowl", parent, at)
	if not empty then
		local plain = Instance.new("Model")
		for i, wide in { 1, 0.8 } do
			local part = Instance.new("Part")
			part.Name = if i == 1 then "Bowl" else "Water"
			part.Shape = Enum.PartType.Cylinder
			part.Size = Vector3.new(0.3, wide, wide)
			part.CFrame = CFrame.new(at + Vector3.new(0, 0.12 + i * 0.03, 0))
				* CFrame.Angles(0, 0, math.pi / 2)
			part.Color = if i == 1 then Color3.fromRGB(202, 201, 199) else Color3.fromRGB(140, 198, 222)
			part.Material = Enum.Material.SmoothPlastic
			still(part)
			part.Parent = plain
		end
		plain.Parent = parent
		empty = plain
	end
	local model = empty :: Model
	local found = model:FindFirstChild("Water", true)
	local water = if found and found:IsA("BasePart") then found else nil
	local seen = if water then water.Transparency else 0
	if water then
		water.Transparency = 1
	end
	local full = if kind == "Food" then bowlModel("FoodBowl", parent, at) else nil
	if full then
		full.Parent = nil
	elseif kind == "Food" and water then
		water.Color = Color3.fromRGB(122, 84, 52)
	end
	return { empty = model, full = full, water = water, seen = seen }
end

local function fill(bowl: Bowl, on: boolean)
	if bowl.full then
		bowl.full.Parent = if on then folder else nil
		bowl.empty.Parent = if on then nil else folder
	elseif bowl.water then
		TweenService:Create(
			bowl.water,
			TweenInfo.new(if on then 0.6 else 0),
			{ Transparency = if on then bowl.seen else 1 }
		):Play()
	end
end

local function onFoot(): boolean
	return player:GetAttribute("Riding") ~= true and player:GetAttribute("DrivingRole") == nil
end

-- Something done at a dog's home, or (`on` false) undone: the server refused it.
local function show(place: Place, mark: number, on: boolean)
	local _, kind = Rules.of(mark)
	if kind == "Food" then
		fill(place.food, on)
	elseif kind == "Water" then
		fill(place.water, on)
	elseif not on then
		place.trip, place.thrown = nil, nil
	else
		place.trip = { kind = kind, since = os.clock() }
		if kind == "Ball" then
			local character = player.Character
			local hand = character
				and (character:FindFirstChild("RightHand") or character:FindFirstChild("HumanoidRootPart"))
			place.thrown = {
				from = if hand and hand:IsA("BasePart") then hand.Position else place.ball.Position,
				since = os.clock(),
			}
		end
	end
end

-- Something is left to do at a dog's home, this near to the player.
local function workNear(root: BasePart?): boolean
	for _, place in places do
		for mark in place.prompts do
			local at = Rules.place(mark)
			if
				root
				and not done[mark]
				and (root.Position - Vector3.new(at[1], at[2], at[3])).Magnitude <= DogVisits.PROMPT + 2
			then
				return true
			end
		end
	end
	return false
end

-- Roblox shows one button for a key, so a bike parked right by a dog could put its "Ride" in place of the dog's
-- (QA at Skip's, 2027-01-02). `on`: the player's own parked bike keeps its button off; else it has it back, as
-- VehicleController would show it. (Ride at the top of the screen works all the while.)
local aside: ProximityPrompt? = nil

local function bikeAside(on: boolean)
	local parked = Workspace:FindFirstChild("Vehicles")
	local ride: ProximityPrompt? = nil
	if on and parked then
		for _, bike in parked:GetChildren() do
			if bike:GetAttribute("Owner") == player.UserId then
				ride = bike:FindFirstChild("RidePrompt", true) :: ProximityPrompt?
			end
		end
	end
	local before = aside
	if before and before ~= ride then
		before.Enabled = parked ~= nil and before:IsDescendantOf(parked)
	end
	if ride and ride.Enabled then
		ride.Enabled = false
	end
	aside = ride
end

local function refreshPrompts()
	local now, free = os.clock(), onFoot()
	for _, place in places do
		for mark, prompt in place.prompts do
			local on = free and Rules.waits(done, mark, now) == 0
			if prompt.Enabled ~= on then
				prompt.Enabled = on
			end
		end
	end
	local character = player.Character
	bikeAside(free and workNear(character and character:FindFirstChild("HumanoidRootPart") :: BasePart?))
end

local function act(place: Place, mark: number)
	if onFoot() and Rules.waits(done, mark, os.clock()) == 0 then
		done[mark] = os.clock()
		show(place, mark, true)
		refreshPrompts()
		Net.event("JobAction"):FireServer({ mark })
	end
end

local function makePrompt(place: Place, mark: number, holder: BasePart): ProximityPrompt
	local _, kind, throw = Rules.of(mark)
	local at = Rules.place(mark)
	local spot = Instance.new("Attachment")
	spot.Name = `{kind}{throw}`
	spot.Parent = holder
	spot.WorldPosition =
		Vector3.new(at[1], at[2] + (if kind == "Food" or kind == "Water" then 0.6 else 2.4), at[3])
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = place.name
	prompt.ActionText = if kind == "Out"
		then `Let {place.name} out`
		elseif kind == "Food" then "Fill the food bowl"
		elseif kind == "Water" then "Fill the water bowl"
		elseif throw == 1 then "Throw the ball"
		else "Throw it again"
	-- Roblox draws the button 72 high, its middle on the spot: raised, so a phone shows the dog and the bowls under it
	prompt.UIOffset = Vector2.new(0, 42)
	prompt.HoldDuration = 0
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = DogVisits.PROMPT
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = spot
	prompt.Triggered:Connect(function()
		act(place, mark)
	end)
	return prompt
end

local function makePlace(home: number, at: DogVisits.Home, parent: Folder): Place
	local dog = NPCs[at.npcId].dog
	local state = Instance.new("Configuration")
	state.Name = dog.name
	state:SetAttribute("DogBreed", dog.breed)
	state:SetAttribute("DogCoat", dog.coat)
	state.Parent = parent
	local holder = Instance.new("Part")
	holder.Name = `{dog.name}'s place`
	holder.Size = Vector3.one
	holder.Transparency = 1
	holder.Position = Vector3.new(at.dog[1], at.dog[2] + 1, at.dog[3])
	still(holder)
	holder.Parent = parent
	local ball = Instance.new("Part")
	ball.Name = "Ball"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.one * BALL
	ball.Color = Color3.fromRGB(196, 214, 72)
	ball.Material = Enum.Material.Fabric
	still(ball)
	ball.Position =
		Vector3.new(at.dog[1] + at.faces[1] * 1.6, at.dog[2] + BALL / 2, at.dog[3] + at.faces[2] * 1.6)
	ball.Parent = parent
	local place: Place = {
		home = home,
		at = at,
		name = dog.name,
		state = state,
		tried = 0,
		x = at.dog[1],
		z = at.dog[3],
		y = at.dog[2],
		yaw = yawTo(at.faces[1], at.faces[2]),
		ball = ball,
		food = makeBowl("Food", parent, Vector3.new(at.food[1], at.food[2], at.food[3])),
		water = makeBowl("Water", parent, Vector3.new(at.water[1], at.water[2], at.water[3])),
		prompts = {},
	}
	for k = 1, Rules.EACH do
		local mark = Rules.mark(home, k)
		place.prompts[mark] = makePrompt(place, mark, holder)
	end
	return place
end

-- Where a dog should be now, and which way it should look: on its trip, at its bowl, or waiting by the door.
local function wants(place: Place, now: number, root: BasePart?): (number, number, number?, number)
	local at = place.at
	local trip = place.trip
	local on = if trip then Rules.trip(place.home, trip.kind, now - trip.since) else nil
	if trip and not on then
		place.trip, place.thrown = nil, nil
	end
	if on then
		-- sniffing about on the grass, or picking up the ball
		return on.x, on.z, nil, if on.speed == 0 then NOSE_DOWN else 0
	end
	local out, food = done[Rules.mark(place.home, 1)], done[Rules.mark(place.home, 2)]
	local dx, dz = at.food[1] - at.dog[1], at.food[3] - at.dog[3]
	if out and food and not done[Rules.mark(place.home, 4)] then
		local far = math.sqrt(dx * dx + dz * dz)
		local step = math.max(0, far - EATS_AT) / far
		return at.dog[1] + dx * step, at.dog[3] + dz * step, yawTo(dx, dz), NOSE_DOWN
	end
	if root then
		local px, pz = root.Position.X - place.x, root.Position.Z - place.z
		if px * px + pz * pz < LOOKS * LOOKS and px * px + pz * pz > 1 then
			return at.dog[1], at.dog[3], yawTo(px, pz), 0
		end
	end
	return at.dog[1], at.dog[3], yawTo(at.faces[1], at.faces[2]), 0
end

-- The ball: flying, on the grass where it fell, in the dog's mouth on the way back, else where the dog left it.
local function moveBall(place: Place, dog: PedestrianDogs.Dog, now: number)
	local thrown, trip = place.thrown, place.trip
	if not thrown or not trip then
		return
	end
	local on = Rules.trip(place.home, trip.kind, now - trip.since)
	local t = (now - thrown.since) / DogVisits.THROW
	local x, z = place.at.ball[1], place.at.ball[2]
	local ahead = Vector3.new(-math.sin(place.yaw), 0, -math.cos(place.yaw))
	if on and on.back then
		local collar = dog.collar
		local neck = if collar then collar.TransformedWorldCFrame.Position else dog.body.Position
		place.ball.Position = neck + ahead * 0.95 + Vector3.new(0, 0.05, 0)
	elseif t < 1 then
		local down = Vector3.new(x, groundAt(x, z, 0.5) + BALL / 2, z)
		place.ball.Position = thrown.from:Lerp(down, t) + Vector3.new(0, ARC * 4 * t * (1 - t), 0)
	else
		place.ball.Position = Vector3.new(x, groundAt(x, z, 0.5) + BALL / 2, z)
	end
end

local function step(dt: number)
	local now = os.clock()
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	rayParams.FilterDescendantsInstances = if character
		then { folder :: any, character }
		else { folder :: any }
	refreshPrompts()
	for _, place in places do
		if (eye - Vector3.new(place.x, place.y, place.z)).Magnitude > DRAWN then
			continue
		end
		if not place.dog and now - place.tried > 1 then
			place.tried = now
			place.dog = PedestrianDogs.make(place.state, folder :: Folder, nil)
		end
		local dog = place.dog
		if not dog then
			continue
		end
		local carrying = place.thrown ~= nil
		local x, z, look, nose = wants(place, now, root)
		if carrying and not place.thrown then
			-- back with the ball: it lies on the ground in front of the dog
			local ahead = Vector3.new(-math.sin(place.yaw), 0, -math.cos(place.yaw))
			place.ball.Position = Vector3.new(place.x, place.y + BALL / 2, place.z) + ahead * 1.6
		end
		local dx, dz = x - place.x, z - place.z
		local far = math.sqrt(dx * dx + dz * dz)
		local moved = math.min(far, CATCH_UP * dt)
		if far > 0.001 then
			place.x += dx / far * moved
			place.z += dz / far * moved
		end
		local speed = if dt > 0 then moved / dt else 0
		local want = if speed > 0.8 then yawTo(dx, dz) else look or place.yaw
		local turn = (want - place.yaw + math.pi) % (2 * math.pi) - math.pi
		place.yaw += turn * math.min(1, dt * TURN)
		place.y += (groundAt(place.x, place.z, place.y) - place.y) * math.min(1, dt * 14)
		PedestrianDogs.pose(
			dog,
			place.x,
			place.y,
			place.z,
			place.yaw,
			speed,
			dt,
			if speed > 0.8 then 0 else nose
		)
		moveBall(place, dog, now)
	end
end

local function clearAway()
	if moving then
		moving:Disconnect()
		moving = nil
	end
	for _, place in places do
		if place.dog then
			PedestrianDogs.destroy(place.dog)
		end
		for _, bowl in { place.food, place.water } do
			bowl.empty:Destroy()
			if bowl.full then
				bowl.full:Destroy()
			end
		end
	end
	places, done = {}, {}
	bikeAside(false)
	if folder then
		folder:Destroy()
		folder = nil
	end
end

local function begin(cleared: unknown)
	clearAway()
	local parent = Instance.new("Folder")
	parent.Name = "DogVisits"
	parent.Parent = Workspace
	folder = parent
	for home, at in DogVisits.HOMES do
		table.insert(places, makePlace(home, at, parent))
	end
	if type(cleared) == "table" then
		for _, mark in cleared :: { unknown } do
			if type(mark) == "number" then
				done[mark] = os.clock() - DogVisits.BACK
			end
		end
	end
	moving = RunService.PreRender:Connect(step)
end

function DogVisitController.Start()
	Net.event("WorkUpdate").OnClientEvent:Connect(function(owner: unknown, info: unknown, finished: unknown)
		if owner ~= player.UserId then
			return
		elseif type(info) == "table" and (info :: any).jobId == JOB then
			begin((info :: any).cleared)
		elseif folder and finished == true then
			local mine = folder
			task.delay(STAY, function()
				if folder == mine then
					clearAway()
				end
			end)
		else
			clearAway()
		end
	end)

	Net.event("JobProgress").OnClientEvent
		:Connect(function(_step: unknown, _cleared: unknown, _needed: unknown, refused: unknown)
			if #places == 0 or type(refused) ~= "table" then
				return
			end
			for _, mark in refused :: { unknown } do
				if type(mark) == "number" and done[mark] then
					done[mark] = nil
					show(places[(Rules.of(mark))], mark, false)
				end
			end
		end)
end

return DogVisitController
