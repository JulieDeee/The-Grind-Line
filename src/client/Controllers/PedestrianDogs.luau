-- The dogs that dog-walking pedestrians (Config/Pedestrians, role "dog") take out, drawn on this
-- screen with their walker's body (ResidentController). Nothing to do with the dog-walking job:
-- its own copies of the dog models in ReplicatedStorage.Dogs, its own code and folder, and no
-- attributes on anyone's character, so the job's dogs (DogController) never see these.
--   * The dog is where its walker was a moment ago, on their path, out to their right: so it
--     follows the same sidewalks and corners, and catches up beside them when they stop. Every
--     screen works this out from the same plan and clock, so every player sees it in the same place.
--   * Its own walk and idle keyframes are played on its bones from code (no animation assets), the
--     walk at the pace it moves so its paws don't slide. Standing a while, it sniffs about.
--   * A short leash runs from the walker's right hand to its collar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)

local PedestrianDogs = {}

local LAG = 0.55 -- seconds behind its walker along their path
local SIDE = 1.7 -- studs to the walker's right
local SIT_AHEAD = 2 -- while the walker sits: studs out in front of the bench seat
local SIT_SIDE = 1 -- and to the walker's right
local TURN_RATE = 6
local MAX_TURN = 4
local LEASH_COLOR = Color3.fromRGB(40, 64, 120)

type Track = { times: { number }, poses: { CFrame } }
type Clip = { length: number, tracks: { [string]: Track } }

export type Dog = {
	model: Model,
	body: BasePart,
	bones: { [string]: Bone },
	collar: Bone?,
	breed: DogWalks.Breed,
	size: number,
	walk: Clip,
	idle: Clip,
	heading: number?,
	groundY: number?,
	phase: number,
	idleTime: number,
	still: number,
	seed: number,
	leash: Beam,
	leashStart: Attachment,
	leashEnd: Attachment,
}

local clips: { [string]: { walk: Clip, idle: Clip } } = {}

local function readClip(sequence: KeyframeSequence): Clip
	local keys: { [string]: { { time: number, pose: CFrame } } } = {}
	local length = 0
	for _, keyframe in sequence:GetChildren() do
		if keyframe:IsA("Keyframe") then
			length = math.max(length, keyframe.Time)
			for _, pose in keyframe:GetDescendants() do
				if pose:IsA("Pose") and pose.Weight > 0 then
					keys[pose.Name] = keys[pose.Name] or {}
					table.insert(keys[pose.Name], { time = keyframe.Time, pose = pose.CFrame })
				end
			end
		end
	end
	local tracks = {}
	for name, list in keys do
		table.sort(list, function(a, b)
			return a.time < b.time
		end)
		local track: Track = { times = {}, poses = {} }
		for _, key in list do
			table.insert(track.times, key.time)
			table.insert(track.poses, key.pose)
		end
		tracks[name] = track
	end
	return { length = math.max(length, 1e-3), tracks = tracks }
end

local function sample(track: Track, t: number): CFrame
	local times, poses = track.times, track.poses
	if t <= times[1] then
		return poses[1]
	end
	for i = 2, #times do
		if t <= times[i] then
			local a = times[i - 1]
			return poses[i - 1]:Lerp(poses[i], (t - a) / (times[i] - a))
		end
	end
	return poses[#poses]
end

-- A dog for this walker's state (DogBreed, DogCoat, DogSize attributes), parented to `parent`
-- (the walker's body); nil if there's no dog or no model for it.
function PedestrianDogs.make(state: Instance, parent: Instance, hand: BasePart?): Dog?
	local breedName = state:GetAttribute("DogBreed")
	local breed = if type(breedName) == "string" then DogWalks.BREEDS[breedName] else nil
	local folder = ReplicatedStorage:FindFirstChild("Dogs")
	local template = breed and folder and folder:FindFirstChild(breed.model)
	if not (breed and template) then
		return nil
	end
	local anim = clips[breed.model]
	if not anim then
		local walk = template:FindFirstChild(breed.walkName, true)
		local idle = template:FindFirstChild(breed.idleName, true)
		if not (walk and walk:IsA("KeyframeSequence") and idle and idle:IsA("KeyframeSequence")) then
			return nil
		end
		anim = { walk = readClip(walk), idle = readClip(idle) }
		clips[breed.model] = anim
	end
	local model = Instance.new("Model")
	model.Name = "Dog"
	local body: BasePart? = nil
	for _, child in template:GetChildren() do
		if child:IsA("MeshPart") then
			local copy = child:Clone()
			copy.Name = "Body"
			copy.Anchored = true
			copy.CanCollide = false
			copy.CanQuery = false
			copy.CanTouch = false
			copy.Parent = model
			body = copy
		end
	end
	if not body then
		model:Destroy()
		return nil
	end
	local sizeValue = state:GetAttribute("DogSize")
	local size = if type(sizeValue) == "number" then math.clamp(sizeValue, 0.6, 1.4) else 1
	model.PrimaryPart = body
	if size ~= 1 then
		model:ScaleTo(size)
	end
	local coatName = state:GetAttribute("DogCoat")
	local coat = if type(coatName) == "string" then breed.coats[coatName] else nil
	local look = body:FindFirstChildOfClass("SurfaceAppearance")
	if coat and look then
		pcall(function()
			(look :: any).Color = Color3.fromRGB(coat.tint[1], coat.tint[2], coat.tint[3])
		end)
	end
	local bones = {}
	for _, d in body:GetDescendants() do
		if d:IsA("Bone") then
			bones[d.Name] = d
		end
	end
	-- The leash: from the walker's right hand to the collar, sagging a little.
	local leashStart = Instance.new("Attachment")
	leashStart.Name = "LeashStart"
	leashStart.Parent = hand or body
	local leashEnd = Instance.new("Attachment")
	leashEnd.Name = "LeashEnd"
	leashEnd.Parent = body
	local leash = Instance.new("Beam")
	leash.Attachment0 = leashStart
	leash.Attachment1 = leashEnd
	leash.Color = ColorSequence.new(LEASH_COLOR)
	leash.Width0, leash.Width1 = 0.06, 0.06
	leash.FaceCamera = true
	leash.Segments = 10
	leash.Enabled = hand ~= nil
	leash.Parent = body
	model.Parent = parent
	return {
		model = model,
		body = body,
		bones = bones,
		collar = bones[breed.collar],
		breed = breed,
		size = size,
		walk = anim.walk,
		idle = anim.idle,
		heading = nil,
		groundY = nil,
		phase = 0,
		idleTime = math.random() * anim.idle.length,
		still = 0,
		seed = math.random() * 100,
		leash = leash,
		leashStart = leashStart,
		leashEnd = leashEnd,
	}
end

local function angleTo(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

-- Moves and animates the dog: where its walker's plan had them LAG seconds ago, to their right.
-- `ground(x, z, lastY)` finds the ground height.
function PedestrianDogs.step(
	dog: Dog,
	plan: Routine.Plan,
	now: number,
	dt: number,
	ground: (number, number, number?) -> number
)
	local s = Routine.at(plan, now - LAG)
	local walker = Routine.at(plan, now)
	-- Out to the right of the way the walker is facing (or was going), so it stays on their right.
	local yaw = if s.moving then s.yaw else walker.yaw
	local rx, rz = math.cos(yaw), -math.sin(yaw)
	local x, z = s.x + rx * SIDE, s.z + rz * SIDE
	if s.pose == "Sit" or walker.pose == "Sit" then
		-- the walker is on a bench: the dog waits on the ground in front of it, by their feet
		local seated = if s.pose == "Sit" then s else walker
		x = seated.x - math.sin(seated.yaw) * SIT_AHEAD + rx * SIT_SIDE
		z = seated.z - math.cos(seated.yaw) * SIT_AHEAD + rz * SIT_SIDE
	end
	local heading = dog.heading or yaw
	local wantHeading = yaw
	local nowClock = os.clock()
	if s.moving then
		dog.still = 0
	else
		dog.still += dt
		if dog.still > 1.2 then
			wantHeading += math.sin(nowClock * 0.5 + dog.seed) * 0.8 -- looking about
		end
	end
	heading += math.clamp(
		angleTo(heading, wantHeading) * math.min(1, dt * TURN_RATE),
		-MAX_TURN * dt,
		MAX_TURN * dt
	)
	dog.heading = heading
	local y = ground(x, z, dog.groundY)
	dog.groundY = y
	-- standing a while: nose down now and then, sniffing
	local sniff = if dog.still > 2 and math.sin(nowClock * 0.7 + dog.seed) > 0.4 then 0.16 else 0
	PedestrianDogs.pose(dog, x, y, z, heading, s.speed, dt, sniff)
	-- the leash's far end at the collar
	local collar = dog.collar
	if collar then
		dog.leashEnd.WorldPosition = collar.TransformedWorldCFrame.Position
	end
end

-- Puts the dog there, looking that way, its paws keeping pace with `speed` (0: it stands and breathes); `sniff`: how
-- far its nose is down, in radians. (Level 16: DogVisitController's dogs too, which have no walker.)
function PedestrianDogs.pose(
	dog: Dog,
	x: number,
	y: number,
	z: number,
	heading: number,
	speed: number,
	dt: number,
	sniff: number
)
	dog.body.CFrame = CFrame.new(x, y + dog.breed.height * dog.size, z)
		* CFrame.Angles(0, heading, 0)
		* CFrame.Angles(-sniff, 0, 0)
	-- walk at the pace it goes; idle when standing
	local walkRate = speed / (dog.breed.walkSpeed * dog.size)
	dog.phase = (dog.phase + dt * walkRate / dog.walk.length) % 1
	dog.idleTime = (dog.idleTime + dt) % dog.idle.length
	local blend = math.clamp(speed / 1.2, 0, 1)
	local walkT = dog.phase * dog.walk.length
	for name, bone in dog.bones do
		local walkTrack = dog.walk.tracks[name]
		local idleTrack = dog.idle.tracks[name]
		local idlePose = if idleTrack then sample(idleTrack, dog.idleTime) else CFrame.new()
		local walkPose = if walkTrack then sample(walkTrack, walkT) else CFrame.new()
		local pose = idlePose:Lerp(walkPose, blend)
		if dog.size ~= 1 then
			pose = CFrame.new(pose.Position * dog.size) * pose.Rotation
		end
		bone.Transform = pose
	end
end

function PedestrianDogs.destroy(dog: Dog)
	dog.leashStart:Destroy()
	dog.model:Destroy()
end

return PedestrianDogs
