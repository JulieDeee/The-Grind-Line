--!strict
-- Leaderboards (Milestone 8.3; docs/gameplay/MILESTONE_8_PLAN.md, section 6). The rules are
-- Util/Leaderboards (pure, Lune-tested). This does the server's part:
--   * leaderstats "Level" for the player list's Here tab;
--   * lifetime Professional XP to one OrderedDataStore (Leaderboards.PROFESSIONAL_STORE, key
--     "User_<UserId>"): Roblox's Friends and Global tabs, once it's registered in Creator Hub.
--     Written on joining (every player has a score) and after each finished job;
--   * this week's finished assignments, experience-wide: counted in the save when JobService
--     confirms a finished job (once per job; nothing else counts) and written to the one weekly
--     store (Leaderboards.WEEKLY_STORE; the value carries the week). Every server reads this week's
--     top 100 from it (a value range, so earlier weeks are left out) every 5 minutes and draws the
--     Community Board in the Community Center; offline players are in it because their last write
--     stays. Each player is sent the top 10 and their own place (Community app), worked out from
--     that page with this server's players put in fresh from their saves: no per-player rank
--     queries. Further down than 100 shows "Outside the top 100" with the player's own count;
--   * last week's top 3 ("neighbors of the week"): taken from the final read of the week (one extra
--     read in the last minute) by a server running at the reset, and kept in one small
--     DataStore entry (BOARD_STORE / "LastWeek") so servers started later show the same names.
-- DataStore budget, whatever the player count: each player's scores are written at most once a
-- minute and only when they've changed (and when they leave, and when the server closes); one
-- board read per server every 5 minutes (Roblox allows 2 per player per minute); one small
-- read or write per server a week for last week's top 3. Everything in pcall; a failed read keeps
-- the last board. In Studio without API access the board shows this server's players only
-- ("Studio preview"); the Roblox player list (leaderstats) is always this server only.
-- Recognition only: nothing here gives cash, XP or anything else, and no amounts of money are ever
-- shown (career earnings and the Bank stay private).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserService = game:GetService("UserService")
local Workspace = game:GetService("Workspace")

local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Leaderboards = require(ReplicatedStorage.Shared.Util.Leaderboards)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local PlayerDataService = require(script.Parent.PlayerDataService)
local JobService = require(script.Parent.JobService)

local LeaderboardService = {}

type Pending = { xp: number?, weekValue: number?, at: number }

local BOARD_STORE = "CommunityBoard" -- a standard DataStore: "LastWeek" = { week, top = { { userId, jobs } } }

local pending: { [number]: Pending } = {} -- user id -> scores waiting to be written
local written: { [string]: number } = {} -- "store|key" -> the last value written
local names: { [number]: string } = {} -- user id -> display name (cached)
local board = {
	week = -1, -- the week index the read is from
	read = {} :: { Leaderboards.Entry }, -- the last page read (top 100)
	lastWeek = {} :: { string }, -- last week's top 3, display names
	lastWeekOf = "",
	status = "Updating…",
	preview = false,
}

local function now(): number
	return Workspace:GetServerTimeNow()
end

----------------------------------------------------------------------------------------------------
-- Writing
----------------------------------------------------------------------------------------------------

local function scoresOf(player: Player): (number, number)
	local data = PlayerDataService.get(player)
	if not data then
		return 0, 0
	end
	return Leaderboards.professionalXp(data, Skills.LIST), Leaderboards.weekCount(data, now())
end

-- Remembers this player's current scores for the next write.
local function markDirty(player: Player)
	if not PlayerDataService.isLoaded(player) then
		return
	end
	local xp, jobs = scoresOf(player)
	local p = pending[player.UserId] or { at = 0 }
	p.xp = xp
	-- nothing to write for a week with no jobs yet (last week's entry falls out of range by itself)
	p.weekValue = if jobs > 0 then Leaderboards.encode(now(), jobs) else nil
	pending[player.UserId] = p
end

local function write(storeName: string, userId: number, value: number): boolean
	local key = Leaderboards.keyFor(userId)
	local id = `{storeName}|{key}`
	if written[id] == value then
		return true
	end
	-- only ever upwards: a delayed retry (this server's, after the player has moved to another
	-- server and scored more) leaves the newer value alone. The values are absolute counts from the
	-- save, so a retry can't add a job twice either.
	local ok, err = pcall(function()
		DataStoreService:GetOrderedDataStore(storeName):UpdateAsync(key, function(old)
			return Leaderboards.keepHigher(old, value)
		end)
	end)
	if ok then
		written[id] = value
	elseif not RunService:IsStudio() then
		warn(`[Leaderboards] {storeName}: {err}`)
	end
	return ok
end

-- Writes one player's waiting scores. A week's count of 0 isn't written (nobody needs a 0 there).
-- A failed write stays waiting and is tried again a minute later (also after the player has left);
-- if the server closes first, the player's next join writes their scores from the save again.
local function flush(userId: number)
	local p = pending[userId]
	if not p then
		return
	end
	pending[userId] = nil
	local ok = true
	if p.xp then
		ok = write(Leaderboards.PROFESSIONAL_STORE, userId, p.xp) and ok
	end
	if p.weekValue then
		ok = write(Leaderboards.WEEKLY_STORE, userId, p.weekValue) and ok
	end
	if not ok and not pending[userId] and not RunService:IsStudio() then
		p.at = os.clock() -- try again next minute
		pending[userId] = p
	end
end

----------------------------------------------------------------------------------------------------
-- Reading and the board
----------------------------------------------------------------------------------------------------

local function nameOf(userId: number): string
	local player = Players:GetPlayerByUserId(userId)
	if player then
		return player.DisplayName
	end
	return names[userId] or "A neighbor"
end

-- Display names for these user ids, in one request for the ones not known yet.
local function fetchNames(ids: { number })
	local missing = {}
	for _, id in ids do
		if not names[id] and not Players:GetPlayerByUserId(id) then
			table.insert(missing, id)
		end
	end
	if #missing == 0 then
		return
	end
	local ok, infos = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync(missing)
	end)
	if ok and type(infos) == "table" then
		for _, info in infos :: { any } do
			if type(info) == "table" and type(info.Id) == "number" and type(info.DisplayName) == "string" then
				names[info.Id] = info.DisplayName
			end
		end
	end
end

-- The top `n` of the week holding `t`, from the weekly store (counts decoded), or nil.
local function readWeek(t: number, n: number): { Leaderboards.Entry }?
	local lo, hi = Leaderboards.range(t)
	local ok, result = pcall(function()
		local store = DataStoreService:GetOrderedDataStore(Leaderboards.WEEKLY_STORE)
		return store:GetSortedAsync(false, n, lo, hi):GetCurrentPage()
	end)
	if not ok or type(result) ~= "table" then
		return nil
	end
	local list = {}
	for _, item in result :: { any } do
		local userId = Leaderboards.userIdOf(item.key)
		local jobs = Leaderboards.decode(item.value, t)
		if userId and jobs > 0 then
			table.insert(list, { userId = userId, value = jobs })
		end
	end
	return list
end

-- This server's players' weekly counts, fresh from their saves.
local function liveCounts(): { [number]: number }
	local live = {}
	local t = now()
	for _, player in Players:GetPlayers() do
		local data = PlayerDataService.get(player)
		if data then
			live[player.UserId] = Leaderboards.weekCount(data, t)
		end
	end
	return live
end

local function merged(): { Leaderboards.Entry }
	return Leaderboards.merge(if board.preview then {} else board.read, liveCounts())
end

-- What a player's Community app shows.
local function viewFor(player: Player, list: { Leaderboards.Entry }): { [string]: any }
	local t = now()
	local top = {}
	for i = 1, math.min(Leaderboards.TOP, #list) do
		local e = list[i]
		table.insert(top, {
			rank = Leaderboards.rank(list, e.userId),
			name = nameOf(e.userId),
			jobs = e.value,
			me = e.userId == player.UserId,
		})
	end
	local data = PlayerDataService.get(player)
	local mine = if data then Leaderboards.weekCount(data, t) else 0
	local rank = if mine > 0 then Leaderboards.rank(list, player.UserId) else nil
	-- beyond the page read, a rank can't be known without an expensive query
	local beyond = rank ~= nil and rank > Leaderboards.READ and not board.preview
	return {
		week = Leaderboards.weekKey(t),
		resets = Leaderboards.resetsIn(t),
		resetsAt = Leaderboards.weekEnd(t),
		top = top,
		me = { jobs = mine, rank = if beyond then nil else rank, beyond = beyond },
		lastWeek = board.lastWeek,
		status = board.status,
		preview = board.preview,
	}
end

local function sendTo(player: Player, list: { Leaderboards.Entry }?)
	if PlayerDataService.isLoaded(player) then
		Net.event("LeaderboardUpdate"):FireClient(player, viewFor(player, list or merged()))
	end
end

----------------------------------------------------------------------------------------------------
-- The Community Board in the Community Center
----------------------------------------------------------------------------------------------------

local FOREST = Color3.fromRGB(20, 83, 45)
local GOLD = Color3.fromRGB(176, 141, 66)
local CREAM = Color3.fromRGB(250, 244, 228)
local INK = Color3.fromRGB(28, 40, 34)
local MUTED = Color3.fromRGB(92, 104, 96)
local PPS = 60 -- SurfaceGui pixels per stud: the 9 x 8 face is 540 x 480

type BoardUi = {
	rows: { { rank: TextLabel, name: TextLabel, jobs: TextLabel, frame: Frame } },
	sub: TextLabel,
	foot: TextLabel,
}
local boardUi: BoardUi? = nil

local function label(parent: Instance, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.TextColor3 = INK
	l.Font = Theme.Fonts.Bold
	l.TextScaled = false
	l.TextXAlignment = Enum.TextXAlignment.Left
	for k, v in props do
		(l :: any)[k] = v
	end
	l.Parent = parent
	return l
end

local function buildBoard(): BoardUi?
	local cc = Workspace:FindFirstChild("CommunityCenter")
	local model = cc and cc:FindFirstChild("CommunityBoard", true)
	local face = model and model:FindFirstChild("Face")
	if not face or not face:IsA("BasePart") then
		return nil
	end
	local old = face:FindFirstChild("Board")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Board"
	gui.Face = Enum.NormalId.Back -- the hall side
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PPS
	gui.LightInfluence = 0.15
	gui.Brightness = 1.4
	gui.MaxDistance = 90
	gui.Parent = face
	-- the heading band
	local band = Instance.new("Frame")
	band.Size = UDim2.new(1, 0, 0, 104)
	band.BackgroundColor3 = FOREST
	band.BorderSizePixel = 0
	band.Parent = gui
	local line = Instance.new("Frame")
	line.Position = UDim2.fromOffset(0, 104)
	line.Size = UDim2.new(1, 0, 0, 5)
	line.BackgroundColor3 = GOLD
	line.BorderSizePixel = 0
	line.Parent = gui
	label(band, {
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.new(1, 0, 0, 44),
		Text = "MAPLEWOOD COMMUNITY BOARD",
		TextColor3 = GOLD,
		Font = Theme.Fonts.Heavy,
		TextSize = 34,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local sub = label(band, {
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 0, 32),
		Text = "Top professionals this week",
		TextColor3 = CREAM,
		Font = Theme.Fonts.Medium,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	-- the column heads, then ten rows
	label(gui, {
		Position = UDim2.fromOffset(36, 118),
		Size = UDim2.new(1, -72, 0, 22),
		Text = "JOBS FINISHED",
		TextColor3 = MUTED,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local rows = {}
	for i = 1, Leaderboards.TOP do
		local y = 142 + (i - 1) * 29
		local frame = Instance.new("Frame")
		frame.Position = UDim2.fromOffset(24, y)
		frame.Size = UDim2.new(1, -48, 0, 28)
		frame.BackgroundColor3 = if i % 2 == 0 then Color3.fromRGB(240, 232, 210) else CREAM
		frame.BorderSizePixel = 0
		frame.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = frame
		table.insert(rows, {
			frame = frame,
			rank = label(frame, {
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(0, 44, 1, 0),
				TextColor3 = if i <= 3 then GOLD else FOREST,
				Font = Theme.Fonts.Heavy,
				TextSize = 22,
			}),
			name = label(frame, {
				Position = UDim2.fromOffset(58, 0),
				Size = UDim2.new(1, -150, 1, 0),
				TextSize = 22,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			jobs = label(frame, {
				Position = UDim2.new(1, -90, 0, 0),
				Size = UDim2.new(0, 80, 1, 0),
				TextColor3 = FOREST,
				Font = Theme.Fonts.Heavy,
				TextSize = 22,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
		})
	end
	local foot = label(gui, {
		Position = UDim2.new(0, 24, 1, -42),
		Size = UDim2.new(1, -48, 0, 34),
		TextColor3 = MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 17,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	-- the brass plaque under it
	local plaque = model and model:FindFirstChild("Plaque")
	if plaque and plaque:IsA("BasePart") and not plaque:FindFirstChild("Words") then
		local pg = Instance.new("SurfaceGui")
		pg.Name = "Words"
		pg.Face = Enum.NormalId.Back
		pg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		pg.PixelsPerStud = 60
		pg.LightInfluence = 0.2
		pg.Parent = plaque
		label(pg, {
			Size = UDim2.fromScale(1, 1),
			Text = "Updated every few minutes",
			TextColor3 = Color3.fromRGB(40, 28, 8),
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
	end
	return { rows = rows, sub = sub, foot = foot }
end

local function drawBoard(list: { Leaderboards.Entry })
	local ui = boardUi
	if not ui then
		return
	end
	for i, row in ui.rows do
		local e = list[i]
		if e then
			row.rank.Text = `{Leaderboards.rank(list, e.userId)}`
			row.name.Text = nameOf(e.userId)
			row.jobs.Text = tostring(e.value)
			row.frame.Visible = true
		elseif i == 1 then
			row.rank.Text = ""
			row.name.Text = "Finish a job this week to be the first on the board"
			row.jobs.Text = ""
			row.frame.Visible = true
		else
			row.frame.Visible = false
		end
	end
	local t = now()
	ui.sub.Text = if board.preview
		then "Top professionals this week  ·  Studio preview (this server)"
		else "Top professionals this week"
	local foot = Leaderboards.resetsIn(t) .. " (Monday 00:00 UTC)"
	if #board.lastWeek > 0 then
		foot = `Last week's neighbors of the week: {table.concat(board.lastWeek, ", ")}  ·  {foot}`
	end
	ui.foot.Text = foot
end

-- Everyone's view and the board, from the last read and this server's saves.
local function publish()
	local list = merged()
	local ids = {}
	for i = 1, math.min(Leaderboards.TOP, #list) do
		table.insert(ids, list[i].userId)
	end
	fetchNames(ids)
	drawBoard(list)
	for _, player in Players:GetPlayers() do
		sendTo(player, list)
	end
end

local function showLastWeek(weekKey: string, top: { any })
	local ids = {}
	for i = 1, math.min(3, #top) do
		if type(top[i]) == "table" and type(top[i].userId) == "number" then
			table.insert(ids, top[i].userId)
		end
	end
	fetchNames(ids)
	board.lastWeek = {}
	for _, id in ids do
		table.insert(board.lastWeek, nameOf(id))
	end
	board.lastWeekOf = weekKey
end

-- Keeps last week's top 3 in the shared entry; the first server to save a week's result wins.
local function saveLastWeek(weekKey: string, top: { Leaderboards.Entry }): { any }?
	local mine = {}
	for i = 1, math.min(3, #top) do
		table.insert(mine, { userId = top[i].userId, jobs = top[i].value })
	end
	local ok, saved = pcall(function()
		return DataStoreService:GetDataStore(BOARD_STORE):UpdateAsync("LastWeek", function(old: any)
			if type(old) == "table" and old.week == weekKey then
				return nil -- another server already saved it
			end
			return { week = weekKey, top = mine }
		end)
	end)
	if ok and type(saved) == "table" and saved.week == weekKey then
		return saved.top
	end
	return if ok then mine else nil
end

-- Last week's top 3: from this server's own final read when it was running at the reset,
-- otherwise from the shared entry, and failing that from what's left of last week in the store.
local function updateLastWeek(t: number)
	local before = Leaderboards.weekStart(t) - 1
	local weekKey = Leaderboards.weekKey(before)
	if board.lastWeekOf == weekKey or board.preview then
		return
	end
	if board.week == Leaderboards.weekIndex(before) and #board.read > 0 then
		local top = saveLastWeek(weekKey, board.read)
		if top then
			showLastWeek(weekKey, top)
		end
		return
	end
	local ok, saved = pcall(function()
		return DataStoreService:GetDataStore(BOARD_STORE):GetAsync("LastWeek")
	end)
	if not ok then
		return
	end
	if type(saved) == "table" and saved.week == weekKey and type(saved.top) == "table" then
		showLastWeek(weekKey, saved.top)
		return
	end
	-- nobody was playing at the reset: last week's entries that nobody has overwritten yet
	local last = readWeek(before, 3)
	if last then
		local top = saveLastWeek(weekKey, last)
		if top then
			showLastWeek(weekKey, top)
		end
	end
end

-- Reads this week's top 100 (and sorts out last week's top 3 once a week).
local function refresh()
	local t = now()
	local week = Leaderboards.weekIndex(t)
	if board.week ~= week and not board.preview then
		updateLastWeek(t) -- before the old week's read is dropped
	end
	local page = readWeek(t, Leaderboards.READ)
	if page then
		board.read = page
		board.week = week
		board.status = "ok"
		board.preview = false
		updateLastWeek(t)
	elseif RunService:IsStudio() then
		board.status = "preview"
		board.preview = true
		board.week = week
	else
		board.status = "Updating…"
		if board.week ~= week then
			board.read = {} -- never show last week's counts as this week's
			board.week = week
		end
	end
	publish()
end

----------------------------------------------------------------------------------------------------
-- leaderstats (the Here tab)
----------------------------------------------------------------------------------------------------

local function addLeaderstats(player: Player)
	if player:FindFirstChild("leaderstats") then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Value = player:GetAttribute("Level") or 1
	level.Parent = folder
	folder.Parent = player
	player:GetAttributeChangedSignal("Level"):Connect(function()
		level.Value = player:GetAttribute("Level") or level.Value
	end)
end

----------------------------------------------------------------------------------------------------

-- Studio testing: read and redraw now.
function LeaderboardService.devRefresh()
	task.spawn(refresh)
end

-- Studio testing (DevService, Studio only): n more jobs on this week's board count, nothing else.
function LeaderboardService.devAddJobs(player: Player, n: number)
	local t = now()
	PlayerDataService.update(player, function(data: any)
		for _ = 1, n do
			Leaderboards.addJob(data, t)
		end
	end)
	markDirty(player)
	publish()
end

function LeaderboardService.Start()
	boardUi = buildBoard()
	if not boardUi then
		warn("[Leaderboards] no CommunityCenter.CommunityBoard.Face; the board isn't drawn")
	end
	for _, player in Players:GetPlayers() do
		addLeaderstats(player)
	end
	Players.PlayerAdded:Connect(addLeaderstats)

	-- every player has a Professional XP score from the start (Roblox's Friends and Global tabs)
	PlayerDataService.onLoaded(function(player)
		markDirty(player)
		task.defer(function()
			sendTo(player)
		end)
	end)
	-- a finished job (JobService's confirmed completion, once per job): one more this week
	JobService.onCompleted(function(player)
		local t = now()
		PlayerDataService.update(player, function(data: any)
			Leaderboards.addJob(data, t)
		end)
		markDirty(player)
		publish()
	end)
	Players.PlayerRemoving:Connect(function(player)
		local id = player.UserId
		task.spawn(flush, id)
		task.delay(1, publish)
	end)
	game:BindToClose(function()
		local ids = {}
		for id in pending do
			table.insert(ids, id)
		end
		for _, id in ids do
			task.spawn(flush, id)
		end
		task.wait(2)
	end)

	-- writes: each player at most once a minute, only what changed
	task.spawn(function()
		while true do
			task.wait(5)
			local clock = os.clock()
			local due = {}
			for id, p in pending do
				if clock - p.at >= Leaderboards.WRITE_EVERY then
					table.insert(due, id)
				end
			end
			for _, id in due do
				local p = pending[id]
				if p then
					p.at = clock
				end
				flush(id)
			end
		end
	end)
	-- reads: the board every 5 minutes, once more in the week's last minute (the final standings
	-- for last week's top 3), and at once when a new week starts
	task.spawn(function()
		task.wait(8)
		local lastRead = -math.huge
		local lastWeek = Leaderboards.weekIndex(now())
		local finalOf = -1
		while true do
			local t = now()
			local week = Leaderboards.weekIndex(t)
			local final = Leaderboards.weekEnd(t) - t <= 60 and finalOf ~= week
			if os.clock() - lastRead >= Leaderboards.READ_EVERY or week ~= lastWeek or final then
				lastRead, lastWeek = os.clock(), week
				if final then
					finalOf = week
				end
				local ok, err = pcall(refresh)
				if not ok then
					warn(`[Leaderboards] {err}`)
				end
			end
			task.wait(10)
		end
	end)
end

return LeaderboardService
