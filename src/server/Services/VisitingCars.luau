--!strict
-- (Levels 17 to 19) The cars that come with a car care job (Config/CarSpots): they stand in their spaces from
-- the moment the job's accepted, and they're gone when it's over. JobService asks for them; nothing here runs
-- by itself.
--
-- Transportation & Logistics' rules (2026-12-28): copies of today's traffic Sedan and SUV
-- (ReplicatedStorage.Vehicles), stood by the model's pivot, which is on the ground (by its bounding box it
-- would float half a stud); everything anchored; no seats, prompts or scripts; the Default collision group;
-- `Operational` false, so nothing takes one for a vehicle to drive. Before one appears, its space has to be
-- free of people, players' vehicles and bikes, and of anything else solid. Nobody's vehicle is ever moved.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CarSpots = require(ReplicatedStorage.Shared.Config.CarSpots)
local Traffic = require(ReplicatedStorage.Shared.Config.Traffic)

local VisitingCars = {}
VisitingCars.Spots = CarSpots

local FOLDER = "VisitingCars"
-- the bigger of the two, the SUV, which every spot was measured with
local WIDE, LONG, TALL = 7.4, 15.8, 6.5
-- How far round it nobody may stand and no vehicle be. World measured 2 clear of everything that's built, so
-- what's solid there counts a little closer than that.
local CLEAR_OF_PEOPLE, CLEAR_OF_SOLID = 3, 1.5

local random = Random.new()

local function frameOf(spot: CarSpots.Spot): CFrame
	return CFrame.new(spot.x, spot.y, spot.z) * CFrame.Angles(0, -math.rad(spot.front), 0)
end

-- Is this within `room` of the space, whatever its height? `size`: how far it reaches itself.
local function within(at: CFrame, place: Vector3, room: number, size: number): boolean
	local from = at:PointToObjectSpace(place)
	return math.abs(from.X) < WIDE / 2 + room + size
		and math.abs(from.Z) < LONG / 2 + room + size
		and math.abs(from.Y) < 14
end

-- Can a car come to this spot now?
function VisitingCars.isClear(name: string): boolean
	local at = frameOf(CarSpots.SPOTS[name])
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if character then
			table.insert(ignore, character)
		end
		if root and root:IsA("BasePart") and within(at, root.Position, CLEAR_OF_PEOPLE, 0) then
			return false
		end
	end
	for _, folder in { "Vehicles", "DrivenVehicles" } do
		local out = Workspace:FindFirstChild(folder)
		for _, vehicle in if out then out:GetChildren() else {} do
			if vehicle:IsA("Model") then
				local middle, size = vehicle:GetBoundingBox()
				if within(at, middle.Position, CLEAR_OF_PEOPLE, math.max(size.X, size.Z) / 2) then
					return false
				end
			end
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	-- (from a stud up: over the ground, the curbs and a wheel stop in front of it)
	local box = Vector3.new(WIDE + 2 * CLEAR_OF_SOLID, TALL - 1, LONG + 2 * CLEAR_OF_SOLID)
	return #Workspace:GetPartBoundsInBox(at * CFrame.new(0, 1 + box.Y / 2, 0), box, params) == 0
end

-- Is there a motor vehicle on this ground (a model with the library's `Operational` or `Wheelbase`, or one
-- somebody's driving)? By what's solid of it: a library body takes no queries.
local function vehicleOn(ground: { x0: number, x1: number, z0: number, z1: number }): boolean
	local params = OverlapParams.new()
	params.RespectCanCollide = true
	local size = Vector3.new(ground.x1 - ground.x0, 8, ground.z1 - ground.z0)
	local at = CFrame.new((ground.x0 + ground.x1) / 2, 0.2 + size.Y / 2, (ground.z0 + ground.z1) / 2)
	for _, part in Workspace:GetPartBoundsInBox(at, size, params) do
		local model = part:FindFirstAncestorWhichIsA("Model")
		while model do
			if
				model:GetAttribute("Operational") ~= nil
				or model:GetAttribute("Wheelbase") ~= nil
				or (model.Parent ~= nil and model.Parent.Name == "DrivenVehicles")
			then
				return true
			end
			model = model:FindFirstAncestorWhichIsA("Model")
		end
	end
	return false
end

local function roundClear(round: { string }): boolean
	for _, name in round do
		local shutsIn = CarSpots.SPOTS[name].shutsIn
		if not VisitingCars.isClear(name) or (shutsIn and vehicleOn(shutsIn)) then
			return false
		end
	end
	return true
end
VisitingCars.roundClear = roundClear

local function template(kind: string): Model?
	local library = ReplicatedStorage:FindFirstChild("Vehicles")
	local source = library and library:FindFirstChild(kind)
	return if source and source:IsA("Model") then source else nil
end

local function stand(spot: CarSpots.Spot, kind: string, color: { number }, parent: Instance): Model?
	local source = template(kind)
	if not source then
		return nil
	end
	local car = source:Clone()
	for _, d in car:GetDescendants() do
		if
			d:IsA("Seat")
			or d:IsA("VehicleSeat")
			or d:IsA("ProximityPrompt")
			or d:IsA("LuaSourceContainer")
		then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanTouch = false
			d.CanCollide = false
			d.CollisionGroup = "Default"
			if d:GetAttribute("Paint") then
				d.Color = Color3.fromRGB(color[1], color[2], color[3])
			end
		end
	end
	car.Name = kind
	car:SetAttribute("Vehicle", kind)
	car:SetAttribute("Operational", false)
	car:PivotTo(frameOf(spot))
	-- one invisible box is what players bump into, as on every parked car the builders make
	local middle, size = car:GetBoundingBox()
	local box = Instance.new("Part")
	box.Name = "Collider"
	box.Size = Vector3.new(size.X - 1.3, size.Y - 1, size.Z - 0.6)
	box.CFrame = middle * CFrame.new(0, 0.2, 0)
	box.Transparency = 1
	box.Anchored = true
	box.CanTouch = false
	box.CanQuery = false
	box.CastShadow = false
	box.CollisionGroup = "Default"
	box.Parent = car
	car.Parent = parent
	return car
end

-- A round's cars, in its order, each in a color of its own; nil if any of its spaces is taken (no car comes).
function VisitingCars.bring(round: { string }): { Model }?
	if not template("Sedan") or not template("SUV") or not roundClear(round) then
		return nil
	end
	local folder = Workspace:FindFirstChild(FOLDER)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = FOLDER
		folder.Parent = Workspace
	end
	local colors = {}
	for name in Traffic.COLORS do
		table.insert(colors, name)
	end
	table.sort(colors)
	for i = #colors, 2, -1 do
		local other = random:NextInteger(1, i)
		colors[i], colors[other] = colors[other], colors[i]
	end
	local cars = {}
	for i, name in round do
		local spot = CarSpots.SPOTS[name]
		local kind = if random:NextInteger(1, 2) == 1 then "Sedan" else "SUV"
		local car = stand(spot, kind, Traffic.COLORS[colors[(i - 1) % #colors + 1]], folder :: Instance)
		if car then
			table.insert(cars, car)
		end
	end
	return cars
end

-- They go: now, or once they've been looked at for a while.
function VisitingCars.sendAway(cars: { Model }, after: number)
	local function gone()
		for _, car in cars do
			car:Destroy()
		end
	end
	if after > 0 then
		task.delay(after, gone)
	else
		gone()
	end
end

return VisitingCars
