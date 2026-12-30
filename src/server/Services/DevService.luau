-- Studio-only test buttons (see client DevPanelController). Does nothing in a live server: the
-- handler is only connected when RunService:IsStudio(), so ordinary players can't reach it.
-- Lets us test each job, level and star gates, quality and tips, quitting, disconnects, which
-- customers can call and property reservations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local IconPacks = require(ReplicatedStorage.Shared.Config.IconPacks)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local RowingRules = require(ReplicatedStorage.Shared.Util.RowingRules)
local Wallpapers = require(ReplicatedStorage.Shared.Config.Wallpapers)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local StudioReceipt = require(script.Parent.Parent.Data.StudioReceipt)
local WallpaperSave = require(script.Parent.Parent.Data.WallpaperSave)
local AchievementService = require(script.Parent.AchievementService)
local CallService = require(script.Parent.CallService)
local CareerService = require(script.Parent.CareerService)
local ContactService = require(script.Parent.ContactService)
local EconomyService = require(script.Parent.EconomyService)
local EventService = require(script.Parent.EventService)
local IconPackService = require(script.Parent.IconPackService)
local InventoryService = require(script.Parent.InventoryService)
local JobService = require(script.Parent.JobService)
local LeaderboardService = require(script.Parent.LeaderboardService)
local MessageService = require(script.Parent.MessageService)
local MovementService = require(script.Parent.MovementService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProfessionalService = require(script.Parent.ProfessionalService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)
local UnlockService = require(script.Parent.UnlockService)
local WallpaperService = require(script.Parent.WallpaperService)

local DevService = {}

local function report(player: Player, text: string)
	Net.event("DevReport"):FireClient(player, text)
	print(`[Dev] {player.Name}: {text}`)
end

-- (2026-12-19) Studio's made-up Robux receipts, for QA's purchase checks (Data/StudioReceipt).
-- Receipts still waiting, per player and purchase id: how many sends of it are still waiting.
local receiptsWaiting: { [Player]: { [string]: number } } = {}
local receiptCount = 0
-- What each purchase id was first sent for, so sending an id again is a true resend: Roblox
-- resends a receipt unchanged, for the same player and product.
local receiptsSent: { [string]: { user: number, product: number } } = {}

local function sendReceipt(value: unknown)
	local spec, problem = StudioReceipt.parse(value)
	if not spec then
		warn(`[StudioReceipt] can't read "{tostring(value)}": {problem}`)
		return
	end
	local earlier = if spec.id then receiptsSent[spec.id] else nil
	local first = Players:GetPlayers()[1]
	local userId = spec.user
		or (if earlier then earlier.user else nil)
		or (if first then first.UserId else nil)
	if not userId then
		warn("[StudioReceipt] nobody is in the game to send it for (try user=<number>)")
		return
	end
	local target = Players:GetPlayerByUserId(userId)
	local product: number?, name = spec.product, "neither a wallpaper nor an icon pack"
	local spent = Wallpapers.ROBUX_PRICE
	if spec.wallpaper then
		local w = Wallpapers.get(spec.wallpaper)
		if not w or not w.productId then
			warn(`[StudioReceipt] "{spec.wallpaper}" isn't a Robux wallpaper`)
			return
		end
		product, name = w.productId, w.name
	elseif spec.pack then
		local p = IconPacks.get(spec.pack)
		if not p or p.kind ~= "Robux" then
			warn(`[StudioReceipt] "{spec.pack}" isn't a Robux icon pack`)
			return
		elseif not p.productId then
			warn(`[StudioReceipt] {p.name} has no developer product yet (Config/IconPacks)`)
			return
		end
		product, name, spent = p.productId, p.name, p.price
	elseif product or earlier then
		product = product or (earlier :: any).product
		local w = Wallpapers.forProduct(product :: number)
		local p = IconPacks.forProduct(product :: number)
		if w then
			name = w.name
		elseif p then
			name, spent = p.name, p.price
		end
	else
		local data = if target then PlayerDataService.get(target) else nil
		for _, w in Wallpapers.ofKind("Robux") do
			if w.productId and not (data and WallpaperSave.owns(data, w)) then
				product, name = w.productId, w.name
				break
			end
		end
		if not product then
			warn("[StudioReceipt] the player owns every Robux wallpaper (try wallpaper=<id>)")
			return
		end
	end
	receiptCount += 1
	local id = spec.id or `studio-{os.time()}-{receiptCount}`
	if not receiptsSent[id] then
		receiptsSent[id] = { user = userId, product = product :: number }
	end
	local receipt = {
		PlayerId = userId,
		ProductId = product,
		PurchaseId = id,
		CurrencySpent = spent,
		CurrencyType = Enum.CurrencyType.Robux,
		PlaceIdWherePurchased = game.PlaceId,
	}
	local sends = if spec.twice then 2 else 1
	print(
		`[StudioReceipt] {id} ({name}, product {product}) {if earlier then "sent again" else "sent"}{if spec.twice
			then " twice at once"
			else ""}{if target then "" else ", for a player who isn't in the server"}`
	)
	local waiting = if target then receiptsWaiting[target] or {} else nil
	if target and waiting then
		receiptsWaiting[target] = waiting
		waiting[id] = (waiting[id] or 0) + sends
	end
	local function one()
		local started = os.clock()
		local ok, decision = pcall(WallpaperService.processReceipt, receipt)
		local text = if ok then (decision :: EnumItem).Name else `error: {decision}`
		local seconds = os.clock() - started
		print(`[StudioReceipt] {id} ({name}): {text} after {string.format("%.1f", seconds)} s`)
		ServerStorage:SetAttribute(StudioReceipt.LAST, StudioReceipt.summary(id, text, seconds))
		if waiting and waiting[id] then
			waiting[id] -= 1
			if waiting[id] <= 0 then
				waiting[id] = nil
			end
		end
	end
	for _ = 1, sends do
		task.spawn(one)
	end
	if spec.leave and target then
		task.delay(StudioReceipt.LEAVE_AFTER, function()
			if target.Parent == Players then
				target:Kick("Studio test: left during a receipt (StudioReceipt leave)")
			end
		end)
	end
end

-- A player leaving with a receipt still waiting: does the save released now hold it?
local function receiptsOnLeaving(player: Player)
	local waiting = receiptsWaiting[player]
	receiptsWaiting[player] = nil
	if not waiting then
		return
	end
	local data = PlayerDataService.get(player)
	for id in waiting do
		local held = data ~= nil
			and (WallpaperSave.receiptSeen(data, id) or IconPackService.SAVE.receiptSeen(data, id))
		print(
			`[StudioReceipt] {id}: still waiting when {player.Name} left; the save released now {if held
				then "holds the grant"
				else "doesn't hold it"}`
		)
	end
end

-- Total XP at the start of a level.
local function xpForLevel(level: number): number
	local total = 0
	for n = 1, math.clamp(level, 1, Levels.MAX_LEVEL) - 1 do
		total += Levels.XP_TO_NEXT[n]
	end
	return total
end

local ACTIONS: { [string]: (player: Player, arg: unknown) -> () } = {
	RingNow = function(player)
		CallService.ringSoon(player)
	end,
	-- Ring now with one job type (any customer who wants it; level and stars not checked).
	-- A table { jobId, npcId } rings that customer only (timing a job at the same site).
	RingJob = function(player, arg)
		local jobId, npcId = arg, nil
		if type(arg) == "table" then
			jobId, npcId = (arg :: any)[1], (arg :: any)[2]
		end
		if type(npcId) ~= "string" then
			npcId = nil
		end
		if type(jobId) ~= "string" or not Jobs[jobId] then
			return
		end
		if not CallService.ringJob(player, jobId, npcId) then
			report(player, `Can't ring {jobId}: a call or job is on, or no free property offers it`)
		end
	end,
	-- Finishes the accepted job at a set quality (0.85, 0.95 or 1), or at the real quality (no arg).
	FinishJob = function(player, quality)
		if not JobService.getJob(player) then
			report(player, "No job to finish")
			return
		end
		local q = if type(quality) == "number" then math.clamp(quality, 0, 1) else nil
		JobService.complete(player, q)
	end,
	-- The same as the player confirming Quit (−1 star once).
	Quit = function(player)
		JobService.abandon(player)
	end,
	-- The game cancels the job: no penalty.
	Cancel = function(player)
		JobService.cancel(player, "Job cancelled (dev)  ·  no penalty")
	end,
	-- What a disconnect does to the job, without leaving: no penalty, property freed.
	Disconnect = function(player)
		local stars = ReputationService.getStars(player)
		JobService.dropFor(player)
		report(
			player,
			`Disconnect cleanup ran. Stars before {stars}, after {ReputationService.getStars(player)}`
		)
	end,
	-- (Level 11) Studio plays on a copy of the real save (PlayerDataService, Data/SaveKeys). This
	-- makes the next play copy the real save again, so Studio matches the published game.
	RecopySave = function(player)
		if PlayerDataService.studioRecopy(player) then
			report(player, "Fresh copy: stop and play again to start from the real save")
		end
	end,
	SetLevel = function(player, level)
		if type(level) ~= "number" then
			return
		end
		PlayerDataService.update(player, function(data)
			data.TotalXP = xpForLevel(math.floor(level))
			data.UnleveledXP = 0 -- (Level 11) so the level is exactly the one asked for
			data.CurveCreditXP = 0 -- (2026-12-20) on today's curve
		end)
	end,
	-- Sets cash directly (no Bank entry), for testing purchases.
	SetCash = function(player, cash)
		if type(cash) ~= "number" then
			return
		end
		PlayerDataService.update(player, function(data)
			data.Cash = math.max(0, math.floor(cash))
		end)
	end,
	-- Own an item without paying (a Config/Items id), or own none again.
	GiveItem = function(player, itemId)
		if not InventoryService.devGive(player, itemId) then
			report(player, `Can't give {tostring(itemId)}`)
		end
	end,
	ClearItems = function(player)
		InventoryService.devClear(player)
	end,
	-- The Messages app (7.4): { "Tick" } the due message now, { "Reset" } an empty inbox and history,
	-- { "Thanks", { npcId, jobId, quality, jobsDone } } a thank-you as if that job had just finished.
	Messages = function(player, arg)
		if type(arg) ~= "table" or type(arg[1]) ~= "string" then
			return
		end
		report(player, `Messages {arg[1]}: {tostring(MessageService.dev(player, arg[1], arg[2]))}`)
	end,
	-- Level 10 (7.5): { "Reset" } takes back the milestone's cap, achievement, message and card, as
	-- for a save already at level 10 before Phase 7.5.
	Professional = function(player, arg)
		if type(arg) ~= "table" or type(arg[1]) ~= "string" then
			return
		end
		report(player, `Professional {arg[1]}: {tostring(ProfessionalService.dev(player, arg[1]))}`)
	end,
	SetStars = function(player, stars)
		if type(stars) ~= "number" then
			return
		end
		PlayerDataService.update(player, function(data)
			data.Stars = math.max(0, math.floor(stars))
		end)
	end,
	-- Which calls the player could get right now, and who holds which property.
	Offers = function(player)
		local lines = {}
		local level, stars = ProgressionService.getLevel(player), ReputationService.getStars(player)
		local offers, fallback = CallService.offersFor(player)
		table.insert(
			lines,
			`Level {level}, {stars} ★. Calls possible now{if fallback
				then " (too few in the six-level window: older work added)"
				else ""}:`
		)
		table.sort(offers, function(a, b)
			return if a.jobId == b.jobId then a.npcId < b.npcId else a.jobId < b.jobId
		end)
		for _, offer in offers do
			local npc = NPCs[offer.npcId]
			table.insert(lines, `  {Jobs[offer.jobId].displayName} · {npc.displayName} ({npc.address})`)
		end
		if #offers == 0 then
			table.insert(lines, "  none")
		end
		table.insert(lines, "Reserved properties:")
		local any = false
		for property, holder in JobService.reservations() do
			any = true
			table.insert(lines, `  {property} · {holder.Name}`)
		end
		if not any then
			table.insert(lines, "  none")
		end
		report(player, table.concat(lines, "\n"))
	end,
	-- (8.3) Adds n finished jobs to this week's board count only (nothing paid, no stats), and
	-- redraws the board: for checking the Community Board and the Community app's card.
	BoardJobs = function(player, arg)
		LeaderboardService.devAddJobs(
			player,
			if type(arg) == "number" then math.clamp(math.floor(arg), 1, 50) else 1
		)
	end,
	BoardRefresh = function()
		LeaderboardService.devRefresh()
	end,
	-- Community events (Milestone 5A): start an event's gathering now on this server, or skip the
	-- rest of the gathering ("skip"), instead of waiting for the schedule.
	-- Modes: "now" (the gathering starts now), "run" (skip the rest of the gathering) and "soon"
	-- (a run in 5 minutes and 5 seconds, so its reminder comes in 5 seconds).
	StartEvent = function(player, arg)
		local eventId, mode, route = arg, "now", nil
		if type(arg) == "table" then
			eventId, mode, route = (arg :: any)[1], (arg :: any)[2], (arg :: any)[3]
		end
		if mode ~= "now" and mode ~= "run" and mode ~= "soon" then
			mode = "now"
		end
		-- (12ad) an optional route number (1 to the club's number of routes)
		if type(route) ~= "number" or route ~= math.floor(route) then
			route = nil
		end
		if type(eventId) ~= "string" or not EventService.devStart(eventId, mode :: any, route) then
			report(player, `Can't start event {tostring(eventId)}`)
		end
	end,
	-- (Milestone 9) Sets one professional skill's saved XP ({ skill, xp }, 0 to 100,000), to test
	-- skill levels, training and certifications. Sends the Skills app the new view.
	SetSkillXp = function(player, arg)
		if type(arg) ~= "table" then
			return
		end
		local skill, xp = (arg :: any).skill, (arg :: any).xp
		if type(skill) ~= "string" or type(xp) ~= "number" or xp ~= xp or xp < 0 or xp > 100000 then
			return
		end
		PlayerDataService.update(player, function(data)
			if Skills.isSkill(skill) then
				data.SkillXP = data.SkillXP or {}
				data.SkillXP[skill] = math.floor(xp)
			end
		end)
		ProfessionalService.send(player)
		AchievementService.check(player)
		report(player, `{skill} skill XP set to {math.floor(xp)}`)
	end,
	-- (Milestone 9) Takes the player to a Community Center desk and opens it ("Training" or
	-- "Certification"), as its prompt does.
	OpenDesk = function(player, kind)
		if kind ~= "Training" and kind ~= "Certification" then
			return
		end
		if not CareerService.devOpen(player, kind) then
			report(player, `No {kind} desk in this place`)
		end
	end,
	-- Fitness (Milestone 5A.3): sets Fitness XP directly (0 to 100,000), or to the start of a Fitness
	-- level (1 to 10). Walking speed follows at once (MovementService). The report says the result.
	SetFitnessXp = function(player, xp)
		if type(xp) ~= "number" or xp ~= xp or xp < 0 or xp > 100000 then
			return
		end
		PlayerDataService.update(player, function(data)
			data.Fitness = data.Fitness or { XP = 0 }
			data.Fitness.XP = math.floor(xp)
		end)
		local info = Fitness.fromXp(math.floor(xp))
		report(
			player,
			`Fitness {info.level} · {math.floor(xp)} Fitness XP · speed {MovementService.speedOf(player)}`
		)
	end,
	SetFitnessLevel = function(player, level)
		if type(level) ~= "number" or level ~= level then
			return
		end
		local xp = Fitness.xpForLevel(level)
		PlayerDataService.update(player, function(data)
			data.Fitness = data.Fitness or { XP = 0 }
			data.Fitness.XP = xp
		end)
		report(
			player,
			`Fitness {Fitness.fromXp(xp).level} · {xp} Fitness XP · speed {MovementService.speedOf(player)}`
		)
	end,
	-- Adds player XP (whole number, 1 to 1000), for testing level-ups from events.
	AddXp = function(player, amount)
		if type(amount) ~= "number" or amount < 1 or amount > 1000 then
			return
		end
		ProgressionService.addXp(player, math.floor(amount))
	end,
	-- Achievements (Milestone 5A.5).
	-- SetRuns: the saved count of finished Running Club runs (0 to 1000), with no achievement check,
	-- like a save from before achievements existed. JoinCheck then runs the check a player gets on
	-- joining (credits past progress quietly).
	SetRuns = function(player, runs)
		if type(runs) ~= "number" or runs ~= runs or runs < 0 or runs > 1000 then
			return
		end
		PlayerDataService.update(player, function(data: any)
			data.Events = data.Events or {}
			local s = data.Events.RunningClub or { Joined = 0, Completed = 0, Distance = 0 }
			s.Completed = math.floor(runs)
			s.Joined = math.max(s.Joined or 0, s.Completed)
			data.Events.RunningClub = s
		end)
		EventService.devResend(player)
		AchievementService.send(player)
		report(player, `Running Club runs set to {math.floor(runs)} (no achievement check)`)
	end,
	-- AddRun: one more finished run in the save, then the same check a confirmed completion gets
	-- (no Fitness XP or XP: the event's own rewards are tested with real runs).
	AddRun = function(player)
		PlayerDataService.update(player, function(data: any)
			data.Events = data.Events or {}
			local s = data.Events.RunningClub or { Joined = 0, Completed = 0, Distance = 0 }
			s.Completed = (s.Completed or 0) + 1
			s.Joined = math.max(s.Joined or 0, s.Completed)
			data.Events.RunningClub = s
		end)
		EventService.devResend(player)
		local new = AchievementService.check(player)
		local data = PlayerDataService.get(player) :: any
		local runs = data and data.Events.RunningClub.Completed or 0
		report(player, `Run {runs} added · new: {if #new > 0 then table.concat(new, ", ") else "none"}`)
	end,
	-- (Level 15) SetRows: the saved count of finished rows (0 to 1000) with its points, and the hour's two rewards back;
	-- no achievement check, like SetRuns.
	SetRows = function(player, rows)
		if type(rows) ~= "number" or rows ~= rows or rows < 0 or rows > 1000 then
			return
		end
		PlayerDataService.update(player, function(data: any)
			local saved = RowingRules.of(data)
			saved.Rows = math.floor(rows)
			saved.Points = saved.Rows * Rowing.POINTS
			saved.Hour, saved.Rewarded = 0, 0
		end)
		AchievementService.send(player)
		report(player, `Rows set to {math.floor(rows)} (no achievement check)`)
	end,
	JoinCheck = function(player)
		local new = AchievementService.devJoinCheck(player)
		report(player, `Join check · credited: {if #new > 0 then table.concat(new, ", ") else "none"}`)
	end,
	-- Removes every achievement from this Studio save (only for testing; players never lose one).
	-- Forget the level unlocks told so far (the next level-up announces again). No button.
	ClearUnlocks = function(player)
		UnlockService.devReset(player)
		report(player, "Unlocks cleared (Studio test save)")
	end,
	ClearAchievements = function(player)
		PlayerDataService.update(player, function(data: any)
			data.Achievements = {}
		end)
		AchievementService.send(player)
		report(player, "Achievements cleared (Studio test save)")
	end,
	Reset = function(player)
		JobService.cancel(player)
		PlayerDataService.update(player, function(data)
			data.Cash = 0
			data.TotalXP = 0
			data.UnleveledXP = 0
			data.CurveCreditXP = 0
			data.Stars = 0
			for key, value in data.Stats do
				if type(value) == "number" then
					data.Stats[key] = 0
				end
			end
			data.Stats.ByJob = {}
			data.SkillXP = {}
			data.SkillStats = {}
			data.Contacts = {}
			table.clear(data.Bank.Transactions)
			data.Events = {}
			data.Fitness = { XP = 0 }
			data.Achievements = {} -- a brand-new player (Studio only)
		end)
		AchievementService.send(player)
		UnlockService.devReset(player)
		InventoryService.devClear(player)
		EconomyService.sendHistory(player)
		ContactService.send(player)
	end,
}

function DevService.Start()
	if not RunService:IsStudio() then
		return
	end

	local limiter = RateLimiter.new(6, 2)
	Net.event("DevAction").OnServerEvent:Connect(function(player: Player, action: unknown, arg: unknown)
		if type(action) ~= "string" or not limiter:allow(player) or not RunService:IsStudio() then
			return
		end
		local handler = ACTIONS[action]
		if handler then
			handler(player, arg)
		end
	end)

	-- (2026-12-19) Studio's made-up Robux receipts and a refused save (Data/StudioReceipt)
	ServerStorage:GetAttributeChangedSignal(StudioReceipt.ATTRIBUTE):Connect(function()
		local value = ServerStorage:GetAttribute(StudioReceipt.ATTRIBUTE)
		if value == nil then
			return
		end
		ServerStorage:SetAttribute(StudioReceipt.ATTRIBUTE, nil)
		sendReceipt(value)
	end)
	ServerStorage:GetAttributeChangedSignal(StudioReceipt.SAVE_FAIL):Connect(function()
		local on = ServerStorage:GetAttribute(StudioReceipt.SAVE_FAIL) == true
		print(
			`[StudioReceipt] StudioSaveFail {if on
				then "on: every save counts as refused, and a receipt waits"
				else "off: saves count again"}`
		)
	end)
	PlayerDataService.beforeRelease(receiptsOnLeaving)
end

return DevService
