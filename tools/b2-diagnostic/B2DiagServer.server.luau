-- B2 diagnostic v3 (TEST COPIES ONLY, never production): the server half.
-- * Ten times a second it sends each player what the SERVER thinks their character is doing
--   (position, speed, steering, state, the server's frame rate), for the phone half to compare.
-- * It saves everything the phone half records into this test experience's own data store
--   ("B2Diag"), a minute at a time, so the logs can be read afterwards through Open Cloud without
--   copying anything off the phone. Keys: "<session>-<part>", session = UTC start time + build.
-- Goes in ServerScriptService of a test copy; Rojo never syncs tools/, so it can't reach the live
-- game.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")

local BUILD = tostring(Workspace:GetAttribute("B2Build") or "?")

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
				time() -- how long this server has been running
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
			key = os.date("!%Y%m%d-%H%M%S") .. "-" .. BUILD,
			part = 0,
			lines = {},
			size = 0,
			lastSave = os.clock(),
		}
		sessions[player] = session
		local header = string.format(
			"SESSION build %s | AuthorityMode %s | StreamingMinRadius %d | StreamingTargetRadius %d | server %s",
			BUILD,
			tostring(Workspace.AuthorityMode),
			Workspace.StreamingMinRadius,
			Workspace.StreamingTargetRadius,
			game.JobId
		)
		table.insert(session.lines, header)
	end
	return session
end

upload.OnServerEvent:Connect(function(player, lines)
	if type(lines) ~= "table" or #lines > 400 then
		return
	end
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
