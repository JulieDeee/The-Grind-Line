--!nocheck
-- Gameplay's cash-economy monitor (Julie's approvals of 2026-12-20, section 1, "Cash economy
-- monitoring"): what a Level 11 and a Level 12 player earn an hour all in, with standard and
-- upgraded gear, from bicycle deliveries and from maintenance, with and without quality tips, and
-- what that buys. It reads the configs and, for which jobs actually ring, QA's call report; it
-- changes nothing.
--
--   lune run tools/economy/monitor -- --mix <QA's call-sim --variety report> [--real | --new]
--
-- With --real, each job's time is its measured one (tools/economy/real-times, game time from
-- arrival to the reward, 2026-12-20) instead of the time on its call: the longer of the work and
-- the job's minimum, the work scaled by each player's speed. With --new, a new player's first
-- attempt instead (tools/economy/new-player-times, an estimate built on the measured times).
--
-- Without --mix every live job a level offers counts the same (Westbridge 70%, Julie's share).
-- It's a model of steady play, not a measurement: MetricsService measures real play.
local Jobs = require("../../src/shared/Config/Jobs")
local Items = require("../../src/shared/Config/Items")
local Lifestyle = require("../../src/shared/Config/Lifestyle")
local NPCs = require("../../src/shared/Config/NPCs")
local Quality = require("../../src/shared/Config/Quality")
local Calls = require("../../src/shared/Config/Calls")
local Gear = require("../../src/shared/Util/Gear")
local EconomyModel = require("../../src/shared/Util/EconomyModel")
local fs = require("@lune/fs")
local process = require("@lune/process")

local MIX, REAL, NEW
for i, a in process.args do
	if a == "--mix" then
		MIX = process.args[i + 1]
	elseif a == "--real" then
		REAL = require("./real-times")
	elseif a == "--new" then
		NEW = true
		REAL = require("./new-player-times")
	end
end

-- The time around each call (WESTBRIDGE_EARNINGS_COMPARISON.md, as the framework uses it): wait
-- 8.5 s, answer 4 s, the reward card 5 s, and getting there by bike (Maplewood 10 s, Westbridge 6 s;
-- on foot at 16 studs a second instead of the bike's 26).
local AROUND = { Maplewood = 27.5, Westbridge = 23.5 }
local TRAVEL = { Maplewood = 10, Westbridge = 6 }
local BIKE, WALK = 26, 16

-- Which jobs ring, and how often: QA's report, section 5 (calls per 1,000), columns L11 and L12.
local function mixFrom(path)
	local s = fs.readFile(path)
	local sec = s:match("## 5%. By customer and job.-\n(.-)\n## 6")
	assert(sec, "no section 5 in " .. path)
	local mix = { [11] = {}, [12] = {} }
	for line in sec:gmatch("[^\n]+") do
		local cells = {}
		for c in line:gmatch("|([^|]*)") do
			table.insert(cells, (c:gsub("^%s+", ""):gsub("%s+$", "")))
		end
		local npc = cells[1] and cells[1]:match("^(%a+)")
		local job = cells[2]
		if npc and NPCs[npc] and Jobs[job] then
			for level, col in { [11] = 5, [12] = 8 } do
				local w = tonumber(cells[col])
				if w and w > 0 then
					table.insert(mix[level], { job = job, npc = npc, w = w })
				end
			end
		end
	end
	return mix
end

local function evenMix(level)
	local wb, mw = {}, {}
	for npcId, npc in NPCs do
		if type(npc) == "table" and npc.id == npcId and npc.levelRequired <= level then
			for _, jobId in npc.jobs do
				local job = Jobs[jobId]
				if job and not job.pending and job.unlockLevel <= level and job.unlockLevel > level - 6 then
					table.insert(if npc.district then wb else mw, { job = jobId, npc = npcId })
				end
			end
		end
	end
	local out = {}
	for _, e in wb do
		e.w = 0.7 / #wb
		table.insert(out, e)
	end
	for _, e in mw do
		e.w = 0.3 / #mw
		table.insert(out, e)
	end
	return out
end

local mix = if MIX then mixFrom(MIX) else { [11] = evenMix(11), [12] = evenMix(12) }

-- Every pro tool and cargo accessory, for "upgraded"
local pro = {}
for _, item in Items.LIST do
	if item.benefits and item.price and item.price > 0 and (item.category == "Equipment") then
		pro[item.id] = item
	end
end

local function districtOf(npcId)
	return if NPCs[npcId].district then "Westbridge" else "Maplewood"
end

-- One player's rates over a mix: cash and XP an hour, all in.
local function rates(list, profile, opts)
	local cash, base, xp, seconds = 0, 0, 0, 0
	for _, e in list do
		local job = Jobs[e.job]
		local keep = opts.only == nil or (opts.only == "delivery") == (Calls.isDelivery(job) == true)
		if keep then
			local d = districtOf(e.npc)
			local scale = if opts.upgraded then Gear.tune(job, pro).minScale else 1
			local real = REAL and REAL[e.job]
			local work = if real
				then math.max(real.work * profile.work, real.min) * scale
				else job.estimatedSeconds * profile.work * scale
			local around = AROUND[d]
			if opts.onFoot then
				around += TRAVEL[d] * (BIKE / WALK - 1)
				if Calls.isDelivery(job) then
					work *= BIKE / WALK -- the ride, walked (an upper bound: some of it is walking anyway)
				end
			end
			local tip = Quality.tip(job.pay, profile.quality)
			cash += e.w * (job.pay + tip)
			base += e.w * job.pay
			xp += e.w * job.xp
			seconds += e.w * (work + around)
		end
	end
	if seconds == 0 then
		return nil
	end
	return { cash = cash / seconds * 3600, base = base / seconds * 3600, xp = xp / seconds * 3600 }
end

local function money(n)
	local s = tostring(math.floor(n + 0.5))
	return "$" .. s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local out = {}
local function say(line)
	table.insert(out, line or "")
end
say("# Cash economy monitor (Gameplay)")
say()
say(`Mix: {if MIX then "QA's call report " .. MIX else "every live job the same (no --mix)"}. Times are each`)
say(
	if NEW
		then "job's new-player time (new-player-times: an estimate of a first attempt); the time around each call is the framework's (wait, answer,"
		elseif
			REAL
		then "job's measured time (real-times, game time, arrival to reward); the time around each call is the framework's (wait, answer,"
		else "job's time on its call; the time around each call is the framework's (wait, answer,"
)
say("travel by bike, reward card). Players: the economy model's three (work speed 1.25, 1.0, 0.8;")
say("quality 88%, 95%, 100%).")
say()
for _, level in { 11, 12 } do
	say(`## Level {level}`)
	say()
	say(
		"| Player | All in, standard gear | With every pro tool | On foot | Base pay only | Tips' share | XP an hour |"
	)
	say("|---|---|---|---|---|---|---|")
	for _, p in EconomyModel.PROFILES do
		local std = rates(mix[level], p, {})
		local up = rates(mix[level], p, { upgraded = true })
		local foot = rates(mix[level], p, { onFoot = true })
		say(
			`| {p.name} | {money(std.cash)} | {money(up.cash)} (+{math.floor(
				(up.cash / std.cash - 1) * 100 + 0.5
			)}%) | {money(foot.cash)} | {money(std.base)} | {math.floor(
				(1 - std.base / std.cash) * 100 + 0.5
			)}% | {math.floor(std.xp + 0.5)} |`
		)
	end
	say()
	local p = EconomyModel.PROFILES[2]
	local del = rates(mix[level], p, { only = "delivery" })
	local work = rates(mix[level], p, { only = "work" })
	if del and work then
		say(
			`Intermediate, deliveries only: {money(del.cash)} an hour; maintenance and other work only: {money(
				work.cash
			)} ({math.floor((del.cash / work.cash - 1) * 100 + 0.5)}% for deliveries).`
		)
		say()
	end
end

-- What it buys, at an intermediate Level 11 player's all-in rate with standard gear
local rate = rates(mix[11], EconomyModel.PROFILES[2], {}).cash
say("## What it buys (an intermediate Level 11 player, standard gear)")
say()
say("| Purchase | Price | Play to earn it |")
say("|---|---|---|")
local function row(name, price)
	say(`| {name} | {money(price)} | {math.floor(price / rate * 60 + 0.5)} min |`)
end
local allPro, cargo = 0, 0
for _, item in Items.LIST do
	if item.price and item.price > 0 and (item.currency == nil or item.currency == "Cash") then
		if item.category == "Equipment" then
			allPro += item.price
		elseif item.category == "VehicleAccessory" then
			cargo += item.price
		elseif item.category == "Vehicle" then
			row(item.name, item.price)
		end
	end
end
row("The bike's cargo (basket and panniers)", cargo)
row("Every pro tool", allPro)
local furniture, dearest, n = 0, 0, 0
for _, item in Lifestyle.ITEMS do
	if type(item.price) == "number" then
		furniture += item.price
		dearest = math.max(dearest, item.price)
		n += 1
	end
end
row(`The dearest home piece (of {n})`, dearest)
row(`Every home piece in every collection ({n})`, furniture)
say()
say("Not priced in config yet: cars and the other vehicles (T&L's release plan), Westbridge's homes")
say("(Residential). They join this table when they are.")
print(table.concat(out, "\n"))
