-- B2 diagnostic v9: the server half. Also in the live game for bug B2, with your approval
-- (2026-12-14); remove it from there once B2 is closed.
-- * Ten times a second it sends each player what the SERVER thinks their character is doing
--   (position, speed, steering, state, the server's frame rate), for the phone half to compare.
-- * It saves everything the phone half records into the experience's own data store
--   ("B2Diag"), a minute at a time, so the logs can be read afterwards through Open Cloud without
--   copying anything off the phone. Keys: "<session>-<part>", session = UTC start time + build.
-- Goes in ServerScriptService (beside Rojo's "Server" folder, which Rojo leaves alone); Rojo
-- never syncs tools/, so it is added and removed by hand.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

-- Test copies carry a "B2Build" letter; anywhere else the log is labelled with the place version.
local BUILD = tostring(Workspace:GetAttribute("B2Build") or ("v" .. game.PlaceVersion))
local joined = 0 -- players this server has logged, so two joining in the same second get separate logs
local buckets: { [Player]: { tokens: number, at: number } } = {}

local stateEvent = Instance.new("UnreliableRemoteEvent")
stateEvent.Name = "B2DiagState"
stateEvent.Parent = ReplicatedStorage

local upload = Instance.new("RemoteEvent")
upload.Name = "B2DiagUpload"
upload.Parent = ReplicatedStorage

local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("B2Diag")
end)

-- Ten times a second: the server's view of each character.
local SEND = 0.1
local elapsed = 0
local frames, frameTime, worstFrame = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	frames += 1
	frameTime += dt
	worstFrame = math.max(worstFrame, dt)
	elapsed += dt
	if elapsed < SEND then
		return
	end
	elapsed = 0
	local serverFps = frames / math.max(frameTime, 1e-3)
	-- (v8) What the server is sending in all (KB/s): with one player on the server, what that phone
	-- receives (a phone can't read its own receive figure). Read in a pcall in case it's refused.
	local okSend, sendKbps = pcall(function()
		return Stats.DataSendKbps
	end)
	local worst = worstFrame
	frames, frameTime, worstFrame = 0, 0, 0
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid then
			stateEvent:FireClient(
				player,
				Workspace:GetServerTimeNow(),
				root.Position,
				root.AssemblyLinearVelocity,
				humanoid.MoveDirection,
				humanoid:GetState().Name,
				serverFps,
				worst,
				Stats:GetTotalMemoryUsageMb(),
				#Players:GetPlayers(),
				time(), -- how long this server has been running
				if okSend then sendKbps else -1
			)
		end
	end
end)

-- Saving what the phone records.
type Session = { key: string, part: number, lines: { string }, size: number, lastSave: number }
local sessions: { [Player]: Session } = {}
local CHUNK = 60 -- seconds
local MAX_CHUNK = 900 * 1024 -- bytes (a data store value can hold 4 MB)

local function save(session: Session)
	if #session.lines == 0 then
		return
	end
	session.part += 1
	local key = string.format("%s-%03d", session.key, session.part)
	local text = table.concat(session.lines, "\n")
	table.clear(session.lines)
	session.size = 0
	session.lastSave = os.clock()
	if store then
		local ok, err = pcall(function()
			store:SetAsync(key, text)
		end)
		if not ok then
			warn("[B2Diag] save failed " .. key .. ": " .. tostring(err))
		end
	end
end

local function sessionFor(player: Player): Session
	local session = sessions[player]
	if not session then
		session = {
			key = (function()
				joined += 1
				return os.date("!%Y%m%d-%H%M%S") .. "-" .. BUILD .. "-p" .. joined
			end)(),
			part = 0,
			lines = {},
			size = 0,
			lastSave = os.clock(),
		}
		sessions[player] = session
		-- (Game scripts may not read the streaming settings or AuthorityMode: each is read
		-- in a pcall and shown as "?" if refused, so the header can never stop the log.)
		local function read(name: string): string
			local ok, value = pcall(function()
				return (Workspace :: any)[name]
			end)
			return if ok then tostring(value) else "?"
		end
		table.insert(
			session.lines,
			string.format(
				"SESSION build %s | place version %d | AuthorityMode %s | StreamingMinRadius %s | StreamingTargetRadius %s | server %s",
				BUILD,
				game.PlaceVersion,
				read("AuthorityMode"),
				read("StreamingMinRadius"),
				read("StreamingTargetRadius"),
				game.JobId
			)
		)
	end
	return session
end

upload.OnServerEvent:Connect(function(player, lines)
	if type(lines) ~= "table" or #lines > 400 then
		return
	end
	-- At most 30 uploads at once, refilling one a second (the phone sends one every 2 s). A
	-- bucket, not a gap between uploads: on a slow connection the phone's uploads arrive bunched
	-- together, and v4's half-second gap threw those away, exactly when they mattered most.
	local now = os.clock()
	local bucket = buckets[player] or { tokens = 30, at = now }
	buckets[player] = bucket
	bucket.tokens = math.min(30, bucket.tokens + (now - bucket.at))
	bucket.at = now
	if bucket.tokens < 1 then
		return
	end
	bucket.tokens -= 1
	local session = sessionFor(player)
	for _, line in lines do
		if type(line) == "string" and #line <= 800 then
			table.insert(session.lines, line)
			session.size += #line + 1
		end
	end
	if session.size > MAX_CHUNK then
		save(session)
	end
end)

task.spawn(function()
	while true do
		task.wait(5)
		for _, session in sessions do
			if os.clock() - session.lastSave >= CHUNK then
				task.spawn(save, session)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	local session = sessions[player]
	sessions[player] = nil
	buckets[player] = nil
	if session then
		save(session)
	end
end)

game:BindToClose(function()
	for player, session in sessions do
		sessions[player] = nil
		save(session)
	end
end)
