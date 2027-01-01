-- Cash in and cash out. Amounts always come from server config, never from the client.
-- Every change is logged to the player's Bank transaction history, which is sent to their
-- phone's Bank app after each change (and once on join, when the phone asks).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local PlayerDataService = require(script.Parent.PlayerDataService)
local MetricsService = require(script.Parent.MetricsService)

local MAX_TRANSACTIONS = 25

local EconomyService = {}

local function isValidAmount(amount: number): boolean
	return type(amount) == "number" and amount > 0 and amount == math.floor(amount) and amount < 1e12
end

local function logTransaction(data, amount: number, reason: string, category: string?, itemId: string?)
	local list = data.Bank.Transactions
	table.insert(
		list,
		1,
		{ amount = amount, reason = reason, time = os.time(), category = category, itemId = itemId }
	)
	while #list > MAX_TRANSACTIONS do
		table.remove(list)
	end
end

-- For a change made inside another service's PlayerDataService.update (a purchase: the payment,
-- the item and this entry together). Call sendHistory afterwards.
EconomyService.logTransaction = logTransaction

-- (Level 17) The payments as their phone shows them: `wording` may put other words in a line's reason (a company's
-- name, as it is today: CompanyService). What's saved stays as it was.
local wording: ((player: Player) -> ((reason: string) -> string)?)? = nil
function EconomyService.setWording(fn: (player: Player) -> ((reason: string) -> string)?)
	wording = fn
end
local function historyOf(player: Player): { any }?
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local words = if wording then wording(player) else nil
	if not words then
		return data.Bank.Transactions
	end
	local out = {}
	for i, line in data.Bank.Transactions do
		local shown = table.clone(line)
		shown.reason = words(line.reason)
		out[i] = shown
	end
	return out
end

-- Sends the player's payment list to their phone's Bank app.
function EconomyService.sendHistory(player: Player)
	local history = historyOf(player)
	if history then
		Net.event("BankHistory"):FireClient(player, history)
	end
end

-- (Milestone 10.1) `metric`: what the cash is for analytics (MetricsService.cashIn), e.g. a job's
-- pay { kind = "Pay", id = "CarWash" }.
function EconomyService.addCash(
	player: Player,
	amount: number,
	reason: string,
	metric: { kind: string, id: string }?
): boolean
	assert(isValidAmount(amount), `EconomyService.addCash: bad amount {amount}`)
	local ok = PlayerDataService.update(player, function(data)
		data.Cash += amount
		data.Stats.LifetimeEarnings += amount
		logTransaction(data, amount, reason)
	end)
	if ok then
		EconomyService.sendHistory(player)
		if metric then
			MetricsService.cashIn(player, amount, metric.kind, metric.id)
		end
	end
	return ok
end

-- Returns true only if the player had enough cash and it was taken.
function EconomyService.trySpend(player: Player, amount: number, reason: string): boolean
	assert(isValidAmount(amount), `EconomyService.trySpend: bad amount {amount}`)
	local spent = false
	PlayerDataService.update(player, function(data)
		if data.Cash >= amount then
			data.Cash -= amount
			logTransaction(data, -amount, reason)
			spent = true
		end
	end)
	if spent then
		EconomyService.sendHistory(player)
	end
	return spent
end

function EconomyService.getCash(player: Player): number
	local data = PlayerDataService.get(player)
	return data and data.Cash or 0
end

function EconomyService.Start()
	local limiter = RateLimiter.new(3, 0.5)
	Net.func("GetBankHistory").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return nil
		end
		return historyOf(player)
	end
end

return EconomyService
