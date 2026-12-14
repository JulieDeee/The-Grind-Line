-- (Milestone 10.1) Measures real play with Roblox's AnalyticsService (dashboards in Creator Hub;
-- nothing leaves Roblox). Names and fields: Util/Metrics.
--
-- Measurement only: it never changes pay, prices, XP, levels or calls, and never shows anything to
-- other players. The findings lead to recommendations for approval, never automatic changes.
--
-- What it logs:
--   * Economy: cash in (job pay, tips, route pay; by job) and out (each purchase; by item and shop).
--   * Levels: a funnel step and a progression event per level, and the minutes of play it took.
--   * New players: Roblox's onboarding funnel (joined, first call, first job, levels 2 and 3).
--   * Jobs: time from accepting to paid, the work's own time, and any wait after the work was done;
--     quits. Calls: accepted, declined or missed, by job (acceptance and popularity).
--   * Courses started, dropped and finished; certificates; community events joined and finished.
--   * Visits: minutes, cash earned and jobs finished; days since the last visit.
--
-- Other services call it; it requires only PlayerDataService, so it never makes a require loop.
-- Every Roblox call is protected: a failed log never breaks the game. In Studio, set the attribute
-- MetricsDebug on ServerScriptService to print each event.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Metrics = require(ReplicatedStorage.Shared.Util.Metrics)
local PlayerDataService = require(script.Parent.PlayerDataService)

type Session = {
	joinedAt: number, -- os.clock()
	tickAt: number, -- os.clock() play time was last added to the save
	cash: number, -- cash earned this visit
	jobs: number, -- jobs finished this visit
	level: number, -- the level last seen
	onboarding: boolean, -- a new player: log the onboarding funnel
	answered: boolean,
}

local MetricsService = {}

local sessions: { [Player]: Session } = {}

local function debugPrint(text: string)
	if RunService:IsStudio() and ServerScriptService:GetAttribute("MetricsDebug") then
		print(`[Metrics] {text}`)
	end
end

-- Studio playtests aren't real players: nothing is sent unless MetricsDebug is on (then it's sent
-- and printed, for checking).
local function safely(what: string, fn: () -> ())
	if RunService:IsStudio() and not ServerScriptService:GetAttribute("MetricsDebug") then
		return
	end
	local ok, err = pcall(fn)
	if not ok then
		debugPrint(`{what} failed: {err}`)
	end
end

local function levelOf(player: Player): number
	local data = PlayerDataService.get(player)
	return if data then Levels.fromTotalXp(data.TotalXP).level else 1
end

local function onboarding(player: Player, step: number)
	local s = sessions[player]
	if not s or not s.onboarding then
		return
	end
	local entry = Metrics.ONBOARDING[step]
	if entry then
		safely("onboarding", function()
			AnalyticsService:LogOnboardingFunnelStepEvent(player, entry.step, entry.name)
		end)
		debugPrint(`onboarding {entry.step} {entry.name}`)
	end
end

-- A custom event (Metrics.EVENTS) with up to three breakdown fields.
function MetricsService.event(
	player: Player,
	name: string,
	value: number?,
	a: string?,
	b: string?,
	c: string?
)
	if not Metrics.validName(name) then
		return
	end
	local fields = Metrics.fields(a, b, c)
	safely(name, function()
		AnalyticsService:LogCustomEvent(player, name, value or 1, fields)
	end)
	debugPrint(`{name} {value or 1} {a or ""} {b or ""} {c or ""}`)
end

-- Cash earned: `kind` is "Pay", "Tip" or "Route"; `id` the job.
function MetricsService.cashIn(player: Player, amount: number, kind: string, id: string)
	local data = PlayerDataService.get(player)
	local balance = if data then data.Cash else 0
	safely("cashIn", function()
		AnalyticsService:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Source,
			Metrics.CURRENCY,
			amount,
			balance,
			Metrics.SOURCE_TYPE,
			"",
			Metrics.fields(id, kind, Metrics.levelField(levelOf(player)))
		)
	end)
	local s = sessions[player]
	if s then
		s.cash += amount
	end
	debugPrint(`cash in {amount} {kind} {id} -> {balance}`)
end

-- Cash spent on an item. The SKU is the shop (the item's category) and the item is a custom field:
-- the shops hold more items than Roblox's 100 SKUs.
function MetricsService.cashOut(player: Player, amount: number, itemId: string, shop: string)
	local data = PlayerDataService.get(player)
	local balance = if data then data.Cash else 0
	safely("cashOut", function()
		AnalyticsService:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Sink,
			Metrics.CURRENCY,
			amount,
			balance,
			Metrics.SINK_TYPE,
			shop,
			Metrics.fields(itemId, Metrics.levelField(levelOf(player)))
		)
	end)
	debugPrint(`cash out {amount} {itemId} ({shop}) -> {balance}`)
end

-- A call ended as "Accepted", "Declined" or "Missed".
function MetricsService.call(player: Player, jobId: string, status: string)
	MetricsService.event(
		player,
		Metrics.EVENTS.CallAnswer,
		1,
		jobId,
		status,
		Metrics.levelField(levelOf(player))
	)
	local s = sessions[player]
	if status == "Accepted" and s and not s.answered then
		s.answered = true
		onboarding(player, 2)
	end
end

-- A finished, paid job: its times (os.clock()) and quality tier.
function MetricsService.jobFinished(
	player: Player,
	jobId: string,
	tier: string?,
	acceptedAt: number,
	startedAt: number?,
	workDoneAt: number?
)
	local total, work, wait = Metrics.jobTimes(acceptedAt, startedAt, workDoneAt, os.clock())
	local level = Metrics.levelField(levelOf(player))
	local band = tier or "Standard" -- below Excellent (Config/Quality)
	MetricsService.event(player, Metrics.EVENTS.JobSeconds, math.floor(total + 0.5), jobId, band, level)
	MetricsService.event(player, Metrics.EVENTS.JobWorkSeconds, math.floor(work + 0.5), jobId, band, level)
	MetricsService.event(player, Metrics.EVENTS.JobWaitSeconds, math.floor(wait * 10 + 0.5) / 10, jobId)
	local s = sessions[player]
	if s then
		s.jobs += 1
		if s.jobs == 1 then
			onboarding(player, 3)
		end
	end
end

-- Adds the play time since the last tick to the save, and records the visit as just now.
local function addPlayTime(player: Player, s: Session)
	local now = os.clock()
	local seconds = math.floor(now - s.tickAt)
	if seconds <= 0 then
		return
	end
	s.tickAt += seconds
	PlayerDataService.update(player, function(data: any)
		data.Stats.PlaySeconds = (tonumber(data.Stats.PlaySeconds) or 0) + seconds
		data.LastSeenTime = os.time()
	end)
end

-- A level reached: the funnel step, the progression event and the minutes of play it took.
local function checkLevel(player: Player, s: Session)
	local data = PlayerDataService.get(player)
	if not data then
		return
	end
	local level = Levels.fromTotalXp(data.TotalXP).level
	if level <= s.level then
		return
	end
	addPlayTime(player, s)
	local minutes = math.floor((tonumber((data :: any).Stats.PlaySeconds) or 0) / 6) / 10
	for reached = s.level + 1, level do
		if reached <= Metrics.MAX_FUNNEL_LEVEL then
			safely("level funnel", function()
				AnalyticsService:LogFunnelStepEvent(
					player,
					Metrics.LEVEL_FUNNEL,
					nil :: any,
					reached,
					`Level {reached}`
				)
			end)
		end
		safely("progression", function()
			AnalyticsService:LogProgressionCompleteEvent(
				player,
				Metrics.PROGRESSION_PATH,
				reached,
				`Level {reached}`
			)
		end)
		MetricsService.event(player, Metrics.EVENTS.LevelMinutes, minutes, Metrics.levelField(reached))
		if reached == 2 then
			onboarding(player, 4)
		elseif reached == 3 then
			onboarding(player, 5)
		end
	end
	s.level = level
end

local function onLoaded(player: Player, data: any)
	if sessions[player] then
		return
	end
	local now = os.clock()
	local level = Levels.fromTotalXp(data.TotalXP).level
	local isNew = (tonumber(data.Stats.JobsCompleted) or 0) == 0 and level == 1
	sessions[player] = {
		joinedAt = now,
		tickAt = now,
		cash = 0,
		jobs = 0,
		level = level,
		onboarding = isNew,
		answered = false,
	}
	if isNew then
		onboarding(player, 1)
	end
	-- the first level step, so the funnel starts with everyone
	safely("level funnel", function()
		AnalyticsService:LogFunnelStepEvent(
			player,
			Metrics.LEVEL_FUNNEL,
			nil :: any,
			math.min(level, 10),
			`Level {math.min(level, 10)}`
		)
	end)
	local lastSeen = tonumber(data.LastSeenTime) or 0
	if lastSeen > 0 then
		local days = (os.time() - lastSeen) / 86400
		MetricsService.event(
			player,
			Metrics.EVENTS.DaysAway,
			math.floor(days * 10) / 10,
			Metrics.awayBand(days)
		)
	end
end

local function onLeaving(player: Player)
	local s = sessions[player]
	if not s then
		return
	end
	sessions[player] = nil
	addPlayTime(player, s)
	local minutes = math.floor((os.clock() - s.joinedAt) / 6) / 10
	local level = Metrics.levelField(levelOf(player))
	MetricsService.event(player, Metrics.EVENTS.SessionMinutes, minutes, level)
	MetricsService.event(player, Metrics.EVENTS.SessionCash, s.cash, level)
	MetricsService.event(player, Metrics.EVENTS.SessionJobs, s.jobs, level)
end

function MetricsService.Start()
	PlayerDataService.onLoaded(onLoaded)
	PlayerDataService.beforeRelease(onLeaving) -- the save is still open here
	Players.PlayerRemoving:Connect(function(player)
		task.defer(function()
			sessions[player] = nil
		end)
	end)
	task.spawn(function()
		while true do
			task.wait(5)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				local now = os.clock()
				for player, s in sessions do
					if player.Parent ~= Players then
						continue
					end
					checkLevel(player, s)
					if now - s.tickAt >= Metrics.PLAY_TICK then
						addPlayTime(player, s)
					end
				end
			end)
			if not ok then
				warn(`[MetricsService] tick: {problem}`)
			end
		end
	end)
end

return MetricsService
