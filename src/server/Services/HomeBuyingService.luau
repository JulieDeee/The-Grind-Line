-- Buying a home, and what's done with it (2026-12-27; the phone's side of it is agreed in
-- docs/gameplay/HOME_BUYING_SERVER.md). The rules are Data/HomeSave's; this service takes the phone's
-- request, runs one step inside one save update, writes the Wallet's lines and tells the phone.
--
-- All of it is behind Levels.HOMES_FOR_SALE: while that's off, GetHomeMarket answers "not open", every
-- request is refused, and nothing here reads or changes a save.
--
-- The client sends ids and the numbers it showed. Every price, the trade-in, the level and who owns what
-- are worked out here; a number that no longer matches is refused and nothing is paid. Homes are bought
-- with the game's cash only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Homes = require(ReplicatedStorage.Shared.Config.Homes)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local HomeSave = require(script.Parent.Parent.Data.HomeSave)
local AchievementService = require(script.Parent.AchievementService)
local CallService = require(script.Parent.CallService)
local DrivingService = require(script.Parent.DrivingService)
local EconomyService = require(script.Parent.EconomyService)
local HomeService = require(script.Parent.HomeService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local VehicleService = require(script.Parent.VehicleService)

local HomeBuyingService = {}

export type Result = { ok: boolean, reason: string?, message: string?, [string]: any }

local WORLD = HomeService.WORLD
local MEDAL = "FirstHome"
local ringing: { [Player]: { group: string, heard: boolean } } = {} -- Mr. Lockwood's call, being made now
local passed: { [Player]: boolean } = {} -- his last call never got through: the next job call goes first

local MESSAGES = {
	Closed = "Homes aren't for sale yet",
	Busy = "One moment",
	NotLoaded = "Your save is still loading",
	Unknown = "That didn't work. Please try again",
	NotForSale = "This home isn't for sale",
	Owned = "This home is already yours",
	Changed = "The price has changed. Please have another look",
	NotYours = "That isn't your home",
	WorthMore = "That home is worth as much as this one",
	NoTrade = "Homes can't be traded in yet",
	Same = "It looks like that already",
	NotHere = "That doesn't suit this room",
}

local function refuse(reason: string, message: string?): Result
	return { ok = false, reason = reason, message = message or MESSAGES[reason] or MESSAGES.Unknown }
end

local function standing(data: any): HomeSave.Standing
	return { level = Levels.ofData(data).level }
end

-- The addresses the players here other than `me` own. Only the ids: a page says "quiet" or not, never who.
local function takenByOthers(me: Player): { [string]: boolean }
	local taken = {}
	for _, other in Players:GetPlayers() do
		local data = if other ~= me then PlayerDataService.get(other) else nil
		for id in if data and type(data.Homes.Owned) == "table" then data.Homes.Owned else {} do
			taken[id] = true
		end
	end
	return taken
end

function HomeBuyingService.market(player: Player): any
	if not Homes.open() then
		return { open = false }
	end
	local out = nil
	PlayerDataService.update(player, function(data)
		HomeSave.settle(data, WORLD)
		out = HomeSave.market(data, WORLD, standing(data), takenByOthers(player))
	end)
	return out
end

local function endCall(player: Player)
	if ringing[player] then
		ringing[player] = nil
		Net.event("HomeCall"):FireClient(player, nil)
	end
end

-- Mr. Lockwood calls, if there's a home this player could buy now (HomeSave.callDue). CallService asks when a
-- job call is about to ring; returns how long job calls wait for his. Someone at the wheel or on a bike isn't called: he
-- waits for the next free moment. The call counts as rung only once the phone says it's on the screen ("Heard",
-- Executive Development, 2026-12-27): one the player never heard uses up nothing, and he tries again after the
-- next job call. A game closed after that is a call missed, not one refused.
function HomeBuyingService.callIfDue(player: Player): number?
	if not Homes.open() then
		return nil
	end
	local data: any = PlayerDataService.get(player)
	if not data or ringing[player] or (type(data.Unlocks) == "table" and data.Unlocks.Pending) then
		return nil -- (a level-up card is waiting: that first)
	end
	if DrivingService.isSeated(player) or VehicleService.isRiding(player) then
		return nil
	end
	local group = HomeSave.callDue(data, WORLD, standing(data), os.time())
	if not group then
		return nil
	end
	if passed[player] then
		passed[player] = nil
		return nil
	end
	local from = math.huge
	for _, sale in Homes.forSale() do
		if sale.group == group then
			from = math.min(from, sale.price)
		end
	end
	local call = { group = group, heard = false }
	ringing[player] = call
	Net.event("HomeCall"):FireClient(player, { group = group, from = from, seconds = Calls.RING_SECONDS })
	task.delay(Calls.RING_SECONDS, function()
		if ringing[player] == call then
			passed[player] = if call.heard then nil else true
			endCall(player)
		end
	end)
	return Calls.RING_SECONDS + Calls.AFTER_JOB_MIN_SECONDS
end

local STEPS: { [string]: (player: Player, request: any) -> Result } = {}

function STEPS.Buy(player: Player, request: any): Result
	local sale = Homes.sale(request.home) :: any
	local traded = request.trade and Homes.get(request.trade)
	local ok, reason, bought = false, "NotLoaded" :: string?, nil :: HomeSave.Bought?
	local short, fits, pieces = 0, 0, 0
	PlayerDataService.update(player, function(data)
		local me = standing(data)
		ok, reason, bought = HomeSave.buy(data, WORLD, me, request, os.time())
		if ok and bought then
			-- the home at its full price, and the trade-in as a line of its own: never earnings
			EconomyService.logTransaction(data, -sale.price, `Home: {sale.name}`, "Home", sale.id)
			if bought.value > 0 then
				EconomyService.logTransaction(
					data,
					bought.value,
					`Trade-in: {traded.name}`,
					"Home",
					traded.id
				)
			end
			fits, pieces = HomeSave.fits(data, WORLD, sale.id, bought.from)
		elseif reason == "Funds" then
			local _, _, value = HomeSave.canBuy(data, WORLD, me, request)
			short = sale.price - value - data.Cash
		end
	end)
	if not ok or not bought then
		if reason == "Funds" then
			return refuse("Funds", `Need {Format.cash(short)} more`)
		elseif reason == "Level" then
			return refuse("Level", `Opens at Level {sale.level}`)
		end
		return refuse(reason or "Unknown")
	end
	EconomyService.sendHistory(player)
	HomeService.send(player)
	MetricsService.cashOut(player, bought.paid, sale.id, "Home")
	return {
		ok = true,
		paid = bought.paid,
		value = bought.value,
		from = bought.from,
		fits = fits,
		pieces = pieces,
		medal = table.find(AchievementService.check(player), MEDAL) ~= nil,
	}
end

function STEPS.Bring(player: Player, request: any): Result
	local ok, reason, moved, pieces = false, "NotLoaded" :: string?, 0, 0
	PlayerDataService.update(player, function(data)
		ok, reason, moved, pieces = HomeSave.bring(data, WORLD, request.home, request.from)
	end)
	if not ok then
		return refuse(reason or "Unknown")
	end
	HomeService.send(player)
	return { ok = true, moved = moved, pieces = pieces }
end

-- The steps that change the home and nothing else.
local function simple(change: (data: any, request: any) -> (boolean, string?)): (Player, any) -> Result
	return function(player: Player, request: any): Result
		local ok, reason = false, "NotLoaded" :: string?
		PlayerDataService.update(player, function(data)
			ok, reason = change(data, request)
		end)
		if not ok then
			return refuse(reason or "Unknown")
		end
		HomeService.send(player)
		return { ok = true }
	end
end

STEPS.Live = simple(function(data, request)
	return HomeSave.live(data, WORLD, request.home)
end)
STEPS.Visit = simple(function(data, request)
	return HomeSave.visit(data, WORLD, request.home, request.room)
end)
local answered = simple(function(data, request)
	return HomeSave.answer(data, WORLD, request.group, request.answer)
end)
function STEPS.Answer(player: Player, request: any): Result
	if request.answer == "Heard" then
		local call = ringing[player]
		if not call or call.heard or call.group ~= request.group then
			return refuse("Unknown")
		end
		call.heard = PlayerDataService.update(player, function(data)
			HomeSave.rang(data, call.group, os.time())
		end)
		return if call.heard then { ok = true } else refuse("NotLoaded")
	end
	local result = answered(player, request)
	if result.ok then
		endCall(player)
	end
	return result
end

-- Paint, a floor, a metal finish or a look: paid like anything else at home, with one line in the Wallet.
local function painting(
	change: (data: any, request: any) -> (boolean, string?, number),
	line: (home: any, request: any) -> string,
	what: (request: any) -> string
): (Player, any) -> Result
	return function(player: Player, request: any): Result
		local ok, reason, paid, short = false, "NotLoaded" :: string?, 0, 0
		PlayerDataService.update(player, function(data)
			ok, reason, paid = change(data, request)
			if ok and paid > 0 then
				EconomyService.logTransaction(
					data,
					-paid,
					line(Homes.get(request.home), request),
					"Home",
					request.home
				)
			elseif reason == "Funds" then
				short = request.price - data.Cash -- (checked against the real price first)
			end
		end)
		if not ok then
			return refuse(
				reason or "Unknown",
				if reason == "Funds" then `Need {Format.cash(short)} more` else nil
			)
		end
		EconomyService.sendHistory(player)
		HomeService.send(player)
		if paid > 0 then
			MetricsService.cashOut(player, paid, what(request), "Home")
		end
		return { ok = true, paid = paid }
	end
end

STEPS.Finish = painting(function(data, request)
	return HomeSave.finish(data, WORLD, request)
end, function(home, request)
	return `{if request.group == "Floor" then "New floor" else "Paint"}: {home.name}`
end, function(request)
	return request.finish
end)
-- (a finish the home has already costs 0: no line, and nothing counted as spent)
STEPS.Metal = painting(function(data, request)
	return HomeSave.metal(data, WORLD, request)
end, function(home)
	return `Metal finish: {home.name}`
end, function(request)
	return `{request.finish}Metal`
end)
STEPS.Look = painting(function(data, request)
	return HomeSave.look(data, WORLD, request)
end, function(home)
	return `New look: {home.name}`
end, function(request)
	return request.look
end)

-- What each request may carry: words (ids) and numbers (what the page showed). Anything else is dropped, so
-- the steps never see a value of the wrong kind.
local FIELDS = {
	home = "string",
	from = "string",
	trade = "string",
	room = "string",
	group = "string",
	finish = "string",
	look = "string",
	answer = "string",
	price = "number",
	value = "number",
}

-- The request as the steps may read it, or nil if it's broken.
function HomeBuyingService.read(raw: unknown): any
	if type(raw) ~= "table" then
		return nil
	end
	local out: any = {}
	for name, kind in FIELDS do
		local v = (raw :: any)[name]
		if v ~= nil then
			if type(v) ~= kind or (kind == "string" and #v > 64) then
				return nil
			end
			out[name] = v
		end
	end
	return out
end

function HomeBuyingService.act(player: Player, action: unknown, raw: unknown): Result
	if not Homes.open() then
		return refuse("Closed")
	end
	local step = if type(action) == "string" then STEPS[action] else nil
	local request = HomeBuyingService.read(raw)
	if not step or not request then
		return refuse("Unknown")
	end
	return step(player, request)
end

function HomeBuyingService.Start()
	local getLimiter = RateLimiter.new(4, 1)
	local actionLimiter = RateLimiter.new(4, 1.5)

	Net.func("GetHomeMarket").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		return HomeBuyingService.market(player)
	end

	Net.func("HomeDeal").OnServerInvoke = function(player: Player, action: unknown, request: unknown)
		if not actionLimiter:allow(player) then
			return refuse("Busy")
		end
		return HomeBuyingService.act(player, action, request)
	end

	CallService.setVisitor(HomeBuyingService.callIfDue)

	Players.PlayerRemoving:Connect(function(player)
		ringing[player] = nil
		passed[player] = nil
		getLimiter:forget(player)
		actionLimiter:forget(player)
	end)
end

return HomeBuyingService
