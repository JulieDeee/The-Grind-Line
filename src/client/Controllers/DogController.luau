-- The dogs on walks (Config/DogWalks), drawn on every player's screen for every player walking
-- one or more (a group walk has up to four: "Dog2", "DogName2"... for the second, and so on). The
-- server only says who has which dog (the character's "Dog", "DogName", "DogCoat" and "DogSize"
-- attributes, see EquipmentService); each screen does the rest:
--   * The dog is a rigged model from ReplicatedStorage.Dogs (one skinned MeshPart). Its own walk
--     and idle keyframes are read and played on its bones from code: no animation assets, so
--     nothing to own or upload. Walk and idle blend by how fast the dog is going, and the walk
--     plays at exactly the speed it moves, so its paws stay put on the ground instead of sliding.
--   * It follows the path its walker took, a few studs behind and to one side, so it goes around
--     corners and walls the way they did instead of cutting through. It turns smoothly, stays on
--     the ground, and catches up if it falls behind (after a respawn it simply appears there).
--   * A leash runs from the loop in the walker's hand ("LeashGrip", EquipmentService) to its
--     collar, sagging when there's slack.
--   * When the walk ends the dog fades away at its front door.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)

local DogController = {}

local BEHIND = 2.4 -- studs along the walker's path the dog stays behind them
-- Studs to the walker's right, the leash hand's side, so the leash runs out clear of their legs.
local SIDE = 2.4
local LEASH_LENGTH = 5.4 -- with less distance than this the leash sags
local TRAIL_STEP = 0.4 -- studs between remembered points of the walker's path
local TRAIL_KEEP = 40 -- studs of path remembered
local CATCH_UP = 1.6 -- the dog can go this much faster than its walker to catch up
local SNAP = 30 -- further than this from where it should be, it just appears there
local MAX_LAG = 5 -- a dog stopped to sniff moves on once it's this far from its place
local TURN_RATE = 6 -- how quickly it turns to face where it's going (per second)
local MAX_TURN = 4 -- but never faster than this (radians per second), so it never swings round in a jerk
-- The leash cord in each Hartwell look (EquipmentService puts the tier on the equipment):
-- Standard a plain black cord, Pro a thicker Hartwell-orange one.
local LEASH_COLOR = Color3.fromRGB(36, 37, 40)
local PRO_LEASH_COLOR = Color3.fromRGB(240, 120, 24)
-- Where each dog walks (a group walk has up to four): studs behind along the path and out to the
-- right. Two lanes, 2.3 studs apart: slot 1 (the customer's dog) and the third in the inner lane,
-- the second and fourth in the outer one, a little back. In each lane the two are 4.6 studs apart
-- nose to nose, a clear gap for a dog about 3.7 studs long.
local PLACES = {
	{ behind = BEHIND, side = SIDE },
	{ behind = 3.4, side = 4.7 },
	{ behind = 7.0, side = SIDE },
	{ behind = 8.0, side = 4.7 },
}
-- (Dog walks from Level 10 on) The same places on narrow sidewalks (the character's "DogsClose"): the crescent's
-- are 5 studs wide, so the outer lane is 2.9 studs out instead of 4.7.
local CLOSE_PLACES = {
	{ behind = BEHIND, side = 1.3 },
	{ behind = 3.4, side = 2.9 },
	{ behind = 7.0, side = 1.3 },
	{ behind = 8.0, side = 2.9 },
}
-- A dog that pulls (the character's "DogPull", its slot) runs out in front to the end of its leash, this far.
local PULL_AHEAD = 4.2
-- Other players' dogs: at most this many are drawn, the nearest, none farther than this (DogWalks.drawn).
local OTHERS_DRAWN, OTHERS_WITHIN, OTHERS_SLACK = 8, 150, 25
-- In a group each dog's nature shows less (how far ahead or behind it walks, how much it weaves,
-- and a Sniffer never stops to sniff: it would fall into the dog behind), so it keeps to its own
-- lane and gap.
local PACK_LEAD = 0.4
local PACK_WEAVE = 0.35
local MAX_DOGS = #PLACES

type Track = { times: { number }, poses: { CFrame } }
type Clip = { length: number, tracks: { [string]: Track } }
type Anim = { walk: Clip, idle: Clip }

type Dog = {
	owner: Model,
	slot: number,
	breed: DogWalks.Breed,
	size: number,
	model: Model,
	body: BasePart,
	bones: { [string]: Bone },
	collar: Bone?,
	anim: Anim,
	trail: { Vector3 },
	lastGoal: Vector3?, -- where its place was last frame
	position: Vector3,
	heading: number, -- yaw, radians
	speed: number, -- how fast it's closing any gap to its place (on top of moving with it)
	gait: number, -- how fast it's walking (smoothed): the legs keep time with this
	phase: number, -- 0-1 through the walk loop
	idleTime: number,
	nature: DogWalks.Nature, -- how it walks and idles
	seed: number, -- so its weaving and looking about isn't in step with the others
	nextSniff: number, -- os.clock() of its next stop to sniff (a Sniffer)
	sniffUntil: number,
	tilt: number, -- nose down while sniffing (radians)
	stillFor: number, -- seconds it has been standing
	leash: Beam,
	leashTier: number?, -- the look its cord is drawn in
	leashStart: Attachment,
	leashEnd: Attachment,
	leashEndPart: BasePart,
}

local dogs: { [Model]: { [number]: Dog } } = {} -- by walker, then slot
local tooFar: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- walkers whose dogs aren't drawn
local clips: { [string]: Anim } = {} -- by model name, read once

-- A KeyframeSequence as per-bone lists of (time, pose).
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

local function animFor(breed: DogWalks.Breed, template: Instance): Anim?
	local cached = clips[breed.model]
	if cached then
		return cached
	end
	local walk = template:FindFirstChild(breed.walkName, true)
	local idle = template:FindFirstChild(breed.idleName, true)
	if not (walk and walk:IsA("KeyframeSequence") and idle and idle:IsA("KeyframeSequence")) then
		warn(`[DogController] {breed.model} has no walk or idle keyframes`)
		return nil
	end
	local anim = { walk = readClip(walk), idle = readClip(idle) }
	clips[breed.model] = anim
	return anim
end

-- (2026-12-14) one set of ray settings, reused (it was made new for every ray, several a frame)
local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
groundParams.IgnoreWater = true

local function groundBelow(at: Vector3, ignore: { Instance }): number?
	local params = groundParams
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(at + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), params)
	return if hit then hit.Position.Y else nil
end

-- Bones that make the stride: stretched further at a quick pace.
local function isLeg(name: string): boolean
	return string.find(name, "thigh") ~= nil
		or string.find(name, "shin") ~= nil
		or string.find(name, "shoulder") ~= nil
		or string.find(name, "foot") ~= nil
end

local function remove(owner: Model, slot: number)
	local walking = dogs[owner]
	local dog = walking and walking[slot]
	if not walking or not dog then
		return
	end
	walking[slot] = nil
	if next(walking) == nil then
		dogs[owner] = nil
	end
	dog.leash:Destroy()
	dog.leashStart:Destroy()
	dog.leashEndPart:Destroy()
	-- Fade away (home through the door).
	local body = dog.body
	task.spawn(function()
		for i = 1, 10 do
			body.Transparency = i / 10
			task.wait(0.05)
		end
		dog.model:Destroy()
	end)
end

-- The attribute names for a slot: "Dog", "DogName"... for 1; "Dog2", "DogName2"... for 2.
local function attr(name: string, slot: number): string
	return if slot == 1 then name else `{name}{slot}`
end

local function add(owner: Model, slot: number)
	remove(owner, slot)
	if tooFar[owner] then
		return
	end
	local breedId = owner:GetAttribute(attr("Dog", slot))
	local breed = if type(breedId) == "string" then DogWalks.BREEDS[breedId] else nil
	local folder = ReplicatedStorage:FindFirstChild("Dogs")
	local template = breed and folder and folder:FindFirstChild(breed.model)
	local root = owner:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not breed or not template or not root then
		if breed and not template then
			warn(`[DogController] no ReplicatedStorage.Dogs.{breed.model}`)
		end
		return
	end
	local anim = animFor(breed, template)
	if not anim then
		return
	end
	local model = Instance.new("Model")
	model.Name = `Dog {owner.Name} {slot}`
	local body: BasePart? = nil
	for _, child in template:GetChildren() do
		if child:IsA("MeshPart") then
			local copy = child:Clone()
			copy.Name = "Body"
			copy.Anchored = true
			copy.CanCollide = false
			copy.CanQuery = false
			copy.CanTouch = false
			copy.CastShadow = true
			copy.Parent = model
			body = copy
		end
	end
	if not body then
		model:Destroy()
		return
	end
	local sizeValue = owner:GetAttribute(attr("DogSize", slot))
	local size = if type(sizeValue) == "number" then math.clamp(sizeValue, 0.6, 1.4) else 1
	model.PrimaryPart = body
	if size ~= 1 then
		model:ScaleTo(size)
	end
	-- The coat: the fur's colors tinted.
	local coatName = owner:GetAttribute(attr("DogCoat", slot))
	local coat = if type(coatName) == "string" then breed.coats[coatName] else nil
	local natureName = owner:GetAttribute(attr("DogNature", slot))
	local nature = (if type(natureName) == "string" then DogWalks.NATURES[natureName] else nil)
		or DogWalks.NATURES.Steady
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

	-- The leash: from the hand loop to the collar. Both ends are this screen's own attachments,
	-- turned so the cord can sag (a beam curves along its ends' X axes).
	local endPart = Instance.new("Part")
	endPart.Name = "LeashEnd"
	endPart.Anchored = true
	endPart.CanCollide = false
	endPart.CanQuery = false
	endPart.CanTouch = false
	endPart.Transparency = 1
	endPart.Size = Vector3.new(0.1, 0.1, 0.1)
	endPart.Parent = model
	local leashEnd = Instance.new("Attachment")
	leashEnd.Parent = endPart
	local leashStart = Instance.new("Attachment")
	leashStart.Name = "LeashStart"
	local leash = Instance.new("Beam")
	leash.Attachment0 = leashStart
	leash.Attachment1 = leashEnd
	leash.Color = ColorSequence.new(LEASH_COLOR)
	leash.Width0, leash.Width1 = 0.07, 0.07
	leash.FaceCamera = true
	leash.Segments = 14
	leash.LightInfluence = 1
	leash.Transparency = NumberSequence.new(0)
	leash.Parent = endPart

	-- Start just behind the walker, in its place (at its front door).
	local place = PLACES[slot]
	local start = root.Position - root.CFrame.LookVector * place.behind + root.CFrame.RightVector * place.side
	local ground = groundBelow(start, { owner, model }) or (root.Position.Y - 3)
	local look3 = root.CFrame.LookVector
	model.Parent = Workspace
	dogs[owner] = dogs[owner] or {}
	(dogs[owner] :: { [number]: Dog })[slot] = {
		owner = owner,
		slot = slot,
		breed = breed,
		size = size,
		model = model,
		body = body,
		bones = bones,
		collar = bones[breed.collar],
		anim = anim,
		trail = { root.Position },
		position = Vector3.new(start.X, ground, start.Z),
		heading = math.atan2(-look3.X, -look3.Z),
		speed = 0,
		gait = 0,
		phase = 0,
		idleTime = math.random() * anim.idle.length,
		nature = nature,
		seed = math.random() * 100,
		nextSniff = os.clock() + (nature.sniffEvery or 0) * (0.5 + math.random()),
		sniffUntil = 0,
		tilt = 0,
		stillFor = 0,
		leash = leash,
		leashStart = leashStart,
		leashEnd = leashEnd,
		leashEndPart = endPart,
	}
end

-- The point `back` studs behind the walker along their path. Measured from where they are now, not
-- from the last point remembered, so it slides along smoothly instead of jumping a step forward
-- each time a point is remembered (which made the dog jitter).
local function alongTrail(here: Vector3, trail: { Vector3 }, back: number): Vector3
	local left = back
	local a = here
	for i = #trail, 1, -1 do
		local b = trail[i]
		local d = (a - b).Magnitude
		if d >= left and d > 1e-3 then
			return a:Lerp(b, left / d)
		end
		left -= d
		a = b
	end
	return a
end

local function step(dog: Dog, dt: number)
	local owner = dog.owner
	local root = owner:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or not owner.Parent then
		return
	end
	local here = root.Position
	-- Remember where the walker has been.
	local trail = dog.trail
	if (here - trail[#trail]).Magnitude >= TRAIL_STEP then
		table.insert(trail, here)
		if #trail > TRAIL_KEEP / TRAIL_STEP then
			table.remove(trail, 1)
		end
	end

	-- Where it should be: a little behind on the path, out to the right (the leash hand); in a group,
	-- in its own place.
	local place = (if owner:GetAttribute("DogsClose") then CLOSE_PLACES else PLACES)[dog.slot]
	local nature = dog.nature
	local now = os.clock()
	local pulling = owner:GetAttribute("DogPull") == dog.slot
	local walkerSpeed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
	-- Its nature: a little ahead or behind, weaving side to side as it goes. (Never drifting forward
	-- and back while walking: that reads as rocking.)
	local inPack = dogs[owner] ~= nil and next(dogs[owner], next(dogs[owner])) ~= nil
	local lead = nature.lead * (if inPack then PACK_LEAD else 1)
	local weave = nature.weave * (if inPack then PACK_WEAVE else 1)
	local spot = alongTrail(here, trail, math.max(0.8, place.behind - lead))
	local sideBy = place.side + (if walkerSpeed > 1 then math.sin(now * 1.4 + dog.seed) * weave else 0)
	local ahead = here - spot
	local flatAhead = Vector3.new(ahead.X, 0, ahead.Z)
	local side = if flatAhead.Magnitude > 0.1
		then flatAhead.Unit:Cross(Vector3.yAxis) * sideBy
		else root.CFrame.RightVector * sideBy
	local goal = spot + side
	if pulling then
		-- out in front of its walker, straining this way and that
		local facing = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		local front = if facing.Magnitude > 0.1 then facing.Unit else Vector3.zAxis
		goal = here
			+ front * PULL_AHEAD
			+ front:Cross(Vector3.yAxis) * (0.8 + math.sin(now * 5 + dog.seed) * 0.35)
	end
	local pos = dog.position
	local toGoal = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
	local distance = toGoal.Magnitude
	if distance > SNAP then
		pos = Vector3.new(goal.X, pos.Y, goal.Z)
		distance = 0
	end
	-- A Sniffer walking alone stops now and then to sniff something. Once it's fallen too far behind
	-- it gives up that sniff for good (not just for a frame, or it would stop and go every frame).
	if nature.sniffEvery and not inPack and walkerSpeed > 2 and now >= dog.nextSniff and distance < 3 then
		dog.sniffUntil = now + 1.3
		-- A pro leash (the walker's SniffScale, from EquipmentService): fewer stops (0.5 = half as many).
		local scale = root.Parent and root.Parent:GetAttribute("SniffScale")
		local every = nature.sniffEvery / (if type(scale) == "number" and scale > 0 then scale else 1)
		dog.nextSniff = now + every * (0.7 + math.random() * 0.6)
	end
	if distance >= MAX_LAG then
		dog.sniffUntil = 0
	end
	local sniffing = now < dog.sniffUntil
	-- At a favorite place they sniff about, each in its own time, and look up again; a dog that pulls leans in.
	local about = owner:GetAttribute("DogsSniff") == true and math.sin(now * 1.7 + dog.seed) > -0.35
	dog.tilt += ((if sniffing or about then 0.14 elseif pulling then 0.07 else 0) - dog.tilt) * math.min(
		1,
		dt * 5
	)
	-- It moves exactly as its place moves each frame, so it stays locked beside its walker on screen.
	-- (The walker, and the camera on them, move in uneven steps, about 0.3 studs one frame and 0.05
	-- the next; a dog moving evenly slides forward and back against them, which reads as shaking.)
	-- A sniffing dog stays put.
	local carried = Vector3.zero
	if dog.lastGoal and not sniffing then
		local shift = goal - dog.lastGoal
		carried = Vector3.new(shift.X, 0, shift.Z)
		if carried.Magnitude > 3 then
			carried = Vector3.zero -- a jump (a teleport): it walks over instead
		end
	end
	dog.lastGoal = goal
	pos += carried
	toGoal = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
	distance = toGoal.Magnitude
	-- On top of that it closes any gap at an even pace (after a sniff, say), up to its top speed. It
	-- doesn't creep the last bit once its walker has stopped.
	local maxSpeed = math.max(walkerSpeed, DogWalks.WALK_SPEED) * CATCH_UP * nature.pace
	local wanted = math.min(distance * 3 * nature.pace, math.max(0, maxSpeed - walkerSpeed))
	if pulling then
		wanted = math.min(distance * 3, maxSpeed)
	end
	if sniffing or (walkerSpeed < 0.5 and distance < 0.35) then
		wanted = 0
	end
	dog.speed += (wanted - dog.speed) * math.min(1, dt * 10)
	local closing = if distance > 1e-3 then toGoal.Unit * math.min(dog.speed * dt, distance) else Vector3.zero
	pos += closing
	local move = carried + closing
	-- Its legs keep time with its walker's steady speed (not the uneven steps) plus any closing, so
	-- its paws don't slide and its stride doesn't flicker.
	local pace = (if carried.Magnitude > 1e-4 then walkerSpeed else 0) + dog.speed
	dog.gait += (pace - dog.gait) * math.min(1, dt * 8)
	dog.stillFor = if dog.gait < 0.5 then dog.stillFor + dt else 0

	-- Turn smoothly toward where it's going (or toward its walker when standing).
	local face = if dog.gait > 0.5
			and move.Magnitude > 1e-4
			and not pulling
		then move
		else Vector3.new(ahead.X, 0, ahead.Z)
	if pulling then
		face = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	if face.Magnitude > 0.05 then
		local wantHeading = math.atan2(-face.X, -face.Z)
		if dog.stillFor > 1.2 then
			-- Standing about: it looks around (how much is its nature).
			wantHeading += math.sin(now * 0.55 + dog.seed) * nature.lookAround
		end
		local diff = (wantHeading - dog.heading + math.pi) % (2 * math.pi) - math.pi
		dog.heading += math.clamp(diff * math.min(1, dt * TURN_RATE), -MAX_TURN * dt, MAX_TURN * dt)
	end

	-- Stay on the ground.
	local ground = groundBelow(pos, { owner, dog.model })
	if ground then
		pos = Vector3.new(pos.X, pos.Y + (ground - pos.Y) * math.min(1, dt * 7), pos.Z)
	end
	dog.position = pos
	local height = dog.breed.height * dog.size
	dog.body.CFrame = CFrame.new(pos + Vector3.new(0, height, 0))
		* CFrame.Angles(0, dog.heading, 0)
		* CFrame.Angles(-dog.tilt, 0, 0)

	-- Animate: the walk plays at exactly the pace it's going, so each paw stays put on the ground
	-- while it's down (a bigger stride by nature plays a little slower). It eases into its standing
	-- pose only as it comes to a stop.
	local stride = nature.stride
	local walkRate = dog.gait / (dog.breed.walkSpeed * dog.size * stride)
	dog.phase = (dog.phase + dt * walkRate / dog.anim.walk.length) % 1
	dog.idleTime = (dog.idleTime + dt * nature.idleRate) % dog.anim.idle.length
	local blend = math.clamp(dog.gait / 1.2, 0, 1)
	local walkT = dog.phase * dog.anim.walk.length
	for name, bone in dog.bones do
		local walkTrack = dog.anim.walk.tracks[name]
		local idleTrack = dog.anim.idle.tracks[name]
		local idlePose = if idleTrack then sample(idleTrack, dog.idleTime) else CFrame.new()
		local walkPose = if walkTrack then sample(walkTrack, walkT) else CFrame.new()
		if isLeg(name) and stride ~= 1 then
			local still: CFrame = CFrame.new()
			walkPose = still:Lerp(walkPose, stride)
		end
		local pose = idlePose:Lerp(walkPose, blend)
		if dog.size ~= 1 then
			pose = CFrame.new(pose.Position * dog.size) * pose.Rotation
		end
		bone.Transform = pose
	end

	-- The leash, hand to collar, sagging with slack.
	local equipment = owner:FindFirstChild("JobEquipment")
	local handle = equipment and equipment:FindFirstChild("Handle") :: BasePart?
	local grip = handle and handle:FindFirstChild("LeashGrip") :: Attachment?
	local collar = dog.collar
	if grip and handle and collar then
		if dog.leashStart.Parent ~= handle then
			dog.leashStart.Parent = handle
		end
		local from = grip.WorldPosition
		local to = collar.TransformedWorldCFrame.Position
		-- Both ends turned so their X axis points down: the beam sags between them.
		dog.leashStart.WorldCFrame = CFrame.new(from)
			* CFrame.fromMatrix(Vector3.zero, -Vector3.yAxis, Vector3.xAxis)
		dog.leashEndPart.CFrame = CFrame.new(to)
			* CFrame.fromMatrix(Vector3.zero, -Vector3.yAxis, Vector3.xAxis)
		local slack = math.max(0, LEASH_LENGTH - (to - from).Magnitude)
		local tier = equipment and equipment:GetAttribute("Tier")
		local pro = type(tier) == "number" and tier >= 2
		local look = if pro then 2 else 1
		if dog.leashTier ~= look then
			dog.leashTier = look
			dog.leash.Color = ColorSequence.new(if pro then PRO_LEASH_COLOR else LEASH_COLOR)
			local width = if pro then 0.1 else 0.07
			dog.leash.Width0, dog.leash.Width1 = width, width
		end
		dog.leash.CurveSize0 = slack * 0.55
		dog.leash.CurveSize1 = -slack * 0.35
		dog.leash.Enabled = true
	else
		dog.leash.Enabled = false
	end
end

local watched: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function watch(character: Model)
	if watched[character] then
		return
	end
	watched[character] = true
	local function update(slot: number)
		if character:GetAttribute(attr("Dog", slot)) then
			-- A moment later, so its name, coat, size and nature have all arrived too.
			task.defer(function()
				local walking = dogs[character]
				if character:GetAttribute(attr("Dog", slot)) and not (walking and walking[slot]) then
					add(character, slot)
				end
			end)
		else
			remove(character, slot)
		end
	end
	for slot = 1, MAX_DOGS do
		character:GetAttributeChangedSignal(attr("Dog", slot)):Connect(function()
			update(slot)
		end)
	end
	character.AncestryChanged:Connect(function(_, parent)
		if not parent then
			for slot = 1, MAX_DOGS do
				remove(character, slot)
			end
		end
	end)
	-- A character that just arrived may not have its parts yet (a respawn mid-walk).
	task.spawn(function()
		character:WaitForChild("HumanoidRootPart", 10)
		for slot = 1, MAX_DOGS do
			update(slot)
		end
	end)
end

-- Which other players' dogs this screen draws: the nearest few (DogWalks.drawn). Your own always.
local function chooseDrawn()
	local mine = Players.LocalPlayer.Character
	local camera = Workspace.CurrentCamera
	local root = mine and mine:FindFirstChild("HumanoidRootPart") :: BasePart?
	local eye = if root then root.Position elseif camera then camera.CFrame.Position else Vector3.zero
	local others = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local at = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if character and character ~= mine and at then
			local count = 0
			for slot = 1, MAX_DOGS do
				if character:GetAttribute(attr("Dog", slot)) then
					count += 1
				end
			end
			if count > 0 then
				table.insert(others, {
					id = character,
					dogs = count,
					distance = (at.Position - eye).Magnitude,
					shown = not tooFar[character] and dogs[character] ~= nil,
				})
			end
		end
	end
	local drawn = DogWalks.drawn(others, OTHERS_DRAWN, OTHERS_WITHIN, OTHERS_SLACK)
	for _, other in others do
		local character = other.id :: Model
		if drawn[character] then
			tooFar[character] = nil
		elseif not tooFar[character] then
			tooFar[character] = true
			for slot = 1, MAX_DOGS do
				remove(character, slot)
			end
		end
	end
end

function DogController.Start()
	local function watchPlayer(player: Player)
		if player.Character then
			watch(player.Character)
		end
		player.CharacterAdded:Connect(watch)
	end
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	-- (2026-12-14, streaming) A walker far away can leave this screen and come back (a phone short
	-- of memory lets far parts go); their dogs come back with them. Checked every 2 seconds.
	task.spawn(function()
		while true do
			task.wait(2)
			chooseDrawn()
			for _, player in Players:GetPlayers() do
				local character = player.Character
				if character and character.Parent and character:FindFirstChild("HumanoidRootPart") then
					watch(character)
					for slot = 1, MAX_DOGS do
						local walking = dogs[character]
						if character:GetAttribute(attr("Dog", slot)) and not (walking and walking[slot]) then
							add(character, slot)
						end
					end
				end
			end
		end
	end)
	-- (2026-12-14) Dogs too far away to see aren't moved (another player's walk across town); they
	-- catch up at once when they're near again (step snaps a dog that's fallen far behind).
	local FAR = 300
	RunService.RenderStepped:Connect(function(dt)
		local camera = Workspace.CurrentCamera
		local eye = camera and camera.CFrame.Position
		for owner, walking in dogs do
			local root = owner:FindFirstChild("HumanoidRootPart") :: BasePart?
			if eye and root and (root.Position - eye).Magnitude > FAR then
				continue
			end
			for _, dog in walking do
				step(dog, math.min(dt, 0.1))
			end
		end
	end)
end

return DogController
