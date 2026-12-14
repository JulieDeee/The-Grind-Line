--!strict
-- Background sound (levels and recordings in Config/Ambience):
--   * outdoors, a quiet bed of the small town around you and leaves in the wind, with more wind
--     in the park;
--   * the park fountain, heard from where it stands as you walk up to it;
--   * every so often a few seconds of birds singing from a tree near you;
--   * inside a shop, the hall or a home, that room's own quiet sound, with the outdoors carrying
--     on behind it, quieter and muffled;
--   * footsteps that change with the ground (Footsteps).
-- Everything fades from one place to the next rather than switching, and dips while the ringtone
-- or the cash sound plays (anything tagged KeepAudible), so those stay clear. This replaces the
-- earlier birdsong-only ambience; the trees' own non-stop bird loops were removed long ago because
-- 30 of them at once was far too much.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ambience = require(ReplicatedStorage.Shared.Config.Ambience)
local Footsteps = require(script.Parent.Footsteps)
local Trees = require(script.Parent.Trees)

local AmbienceController = {}

local UPDATE = 0.1 -- seconds between level updates

local random = Random.new()

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

-- A sound whose level glides toward `target`.
type Level = { player: AudioPlayer, base: number, level: number, target: number }

type Room = { box: CFrame, half: Vector3, kind: string }

local function connect(from: Instance, to: Instance)
	local wire = Instance.new("Wire")
	wire.SourceInstance = from
	wire.TargetInstance = to
	wire.Parent = from
end

local function newPlayer(name: string, id: string, parent: Instance, looping: boolean): AudioPlayer
	local player = Instance.new("AudioPlayer")
	player.Name = name
	player.Asset = id
	player.Looping = looping
	player.Volume = 0
	player.Parent = parent
	return player
end

local function newLevel(player: AudioPlayer, base: number): Level
	return { player = player, base = base, level = 0, target = 0 }
end

-- A spot in the world sounds can come from.
local function spot(name: string, position: Vector3, fade: { [number]: number }): (Attachment, AudioEmitter)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Parent = Workspace.Terrain
	attachment.WorldPosition = position
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation(fade)
	emitter.Parent = attachment
	return attachment, emitter
end

local function skipped(model: Instance): boolean
	for _, name in Ambience.SKIP do
		if model:FindFirstAncestor(name) then
			return true
		end
	end
	return false
end

-- Every model named Interior (and each apartment unit) is a room; the building it's in decides
-- what it sounds like.
local function findRooms(): { Room }
	local rooms = {}
	local isRoom: { [string]: boolean } = {}
	for _, name in Ambience.ROOM_MODELS do
		isRoom[name] = true
	end
	for _, d in Workspace:GetDescendants() do
		if isRoom[d.Name] and d:IsA("Model") and not skipped(d) then
			local kind = "Home"
			local up: Instance? = d.Parent
			while up and up ~= Workspace do
				local named = Ambience.ROOMS[up.Name]
				if named then
					kind = named
					break
				end
				up = up.Parent
			end
			-- (11.2, streaming) the room's box is saved on the model ("RoomBox", "RoomSize", set in
			-- Studio), since its parts may not be on this screen yet; else measured from the parts
			local box, size = d:GetAttribute("RoomBox"), d:GetAttribute("RoomSize")
			if typeof(box) ~= "CFrame" or typeof(size) ~= "Vector3" then
				box, size = d:GetBoundingBox()
			end
			if (size :: Vector3).Magnitude > 0 then
				table.insert(rooms, { box = box :: CFrame, half = (size :: Vector3) / 2, kind = kind })
			end
		end
	end
	return rooms
end

local function roomAt(rooms: { Room }, position: Vector3): Room?
	for _, room in rooms do
		local p = room.box:PointToObjectSpace(position)
		if math.abs(p.X) <= room.half.X and math.abs(p.Y) <= room.half.Y and math.abs(p.Z) <= room.half.Z then
			return room
		end
	end
	return nil
end

local function inPark(position: Vector3): boolean
	local park = Ambience.PARK
	return math.abs(position.X - park.x) <= park.width / 2 and math.abs(position.Z - park.z) <= park.depth / 2
end

-- Where the player is listening from: their character, or the camera when there isn't one.
local function listenerPosition(): Vector3
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return Workspace.CurrentCamera.Focus.Position
end

-- True while something that must stay clear is playing (the ringtone, the cash sound).
local function somethingImportant(): boolean
	for _, s in CollectionService:GetTagged(Ambience.KEEP_AUDIBLE_TAG) do
		if s:IsA("Sound") and s.IsPlaying then
			return true
		end
		local playedAt = s:GetAttribute("PlayedAt")
		if type(playedAt) == "number" and os.clock() - playedAt < 2.5 then
			return true
		end
	end
	return false
end

function AmbienceController.Start()
	task.spawn(Footsteps.Start)

	local holder = Instance.new("Folder")
	holder.Name = "Ambience"
	holder.Parent = script

	-- Outdoors: the town and the wind go to the speakers through an equalizer that muffles them
	-- while you're indoors.
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = holder
	local muffle = Instance.new("AudioEqualizer")
	muffle.Parent = holder
	connect(muffle, output)
	local town = newLevel(newPlayer("Town", Ambience.Town.id, holder, true), Ambience.Town.volume)
	local wind = newLevel(newPlayer("Wind", Ambience.Wind.id, holder, true), Ambience.Wind.volume)
	connect(town.player, muffle)
	connect(wind.player, muffle)

	-- Rooms: one quiet loop per kind of room, straight to the speakers.
	local roomLevels: { [string]: Level } = {}
	for kind, layer in Ambience.RoomSounds :: { [string]: Ambience.Layer } do
		local level = newLevel(newPlayer(kind, layer.id, holder, true), layer.volume)
		connect(level.player, output)
		roomLevels[kind] = level
	end

	-- The fountain, heard from where it stands.
	local f = Ambience.Fountain
	local fountainSpot, fountainEmitter = spot("FountainSound", Vector3.new(f.x, f.y, f.z), f.fade)
	local fountain = newLevel(newPlayer("Fountain", f.id, fountainSpot, true), f.volume)
	connect(fountain.player, fountainEmitter)

	-- Birds: two recordings, sung from whichever tree is picked.
	local b = Ambience.Birds
	local birdSpot, birdEmitter = spot("BirdSong", Vector3.zero, b.fade)
	local birdPlayers: { AudioPlayer } = {}
	for i, id in b.ids do
		local player = newPlayer("Birds" .. i, id, birdSpot, false)
		connect(player, birdEmitter)
		table.insert(birdPlayers, player)
	end
	local birds = newLevel(birdPlayers[1], b.volume)
	local singing = false

	local rooms = findRooms()
	local indoors: Room? = nil
	local all = { town, wind, fountain, birds }
	for _, level in roomLevels do
		table.insert(all, level)
	end

	local function startLoop(level: Level)
		if not level.player.IsPlaying then
			-- start somewhere new in the recording each time, so it doesn't sound the same
			local length = level.player.TimeLength
			if length > 0 then
				level.player.TimePosition = random:NextNumber(0, length)
			end
			level.player:Play()
		end
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < UPDATE then
			return
		end
		local step = elapsed
		elapsed = 0

		local position = listenerPosition()
		indoors = roomAt(rooms, position)
		local outside = if indoors then Ambience.INDOOR_OUTSIDE else 1
		local duck = if somethingImportant() then Ambience.DUCK else 1

		town.target = outside
		wind.target = outside * (if inPark(position) then Ambience.PARK_WIND / Ambience.Wind.volume else 1)
		fountain.target = outside
		birds.target = if singing then outside else 0
		for kind, level in roomLevels do
			level.target = if indoors and indoors.kind == kind then 1 else 0
		end
		-- Home and Shop share a recording: the one not in use simply stays silent.

		local blend = math.min(1, step * Ambience.FADE_RATE)
		for _, level in all do
			level.level += (level.target - level.level) * blend
			local volume = level.base * level.level * duck
			level.player.Volume = volume
			if level.player.Looping then
				if level.target > 0 then
					startLoop(level)
				elseif level.level < 0.01 and level.player.IsPlaying then
					level.player:Stop()
				end
			end
		end
		local muffled = if indoors then 1 else 0
		muffle.HighGain += (muffled * Ambience.INDOOR_HIGH_GAIN - muffle.HighGain) * blend
		muffle.MidGain += (muffled * Ambience.INDOOR_MID_GAIN - muffle.MidGain) * blend
	end)

	-- Now and then, a few birds in a tree near you (not while you're indoors).
	task.wait(between(b.FIRST_WAIT))
	while true do
		local position = listenerPosition()
		local tree = if indoors then nil else Trees.around(position, b.NEAR, b.FAR, random)
		if tree then
			local player = birdPlayers[random:NextInteger(1, #birdPlayers)]
			if player.IsReady then
				local length = between(b.LENGTH)
				birdSpot.WorldPosition = tree.base + Vector3.new(0, math.min(b.HEIGHT, tree.height * 0.7), 0)
				player.PlaybackSpeed = between(b.SPEED)
				player.TimePosition = random:NextNumber(0, math.max(0, player.TimeLength - length - 3))
				birds.player = player
				birds.level = 0
				player:Play()
				singing = true
				task.wait(length)
				singing = false
				task.wait(2.5) -- fades out
				player:Stop()
			end
		end
		task.wait(between(b.GAP))
	end
end

return AmbienceController
