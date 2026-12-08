-- Incoming job calls (docs/DESIGN_BRIEF_RESPONSE.md section 2.6).
--
--   * First call ~10 s after the player's data loads (Mrs. Henderson for a brand-new player).
--   * A call rings for 12 s; unanswered it becomes a missed call (next call ~45 s later).
--   * Decline: no penalty, next call ~20 s later.
--   * Accept: the job becomes the player's one active assignment; no calls ring until it ends.
--     JobService (Day 5) calls CallService.endAssignment when the job is finished or not.
--   * A missed or declined call can be called back once from Recent calls.
--
-- Recent calls last for the session only. Timings and caller choice live in Config/Calls.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ReputationService = require(script.Parent.ReputationService)

type CallInfo = Calls.CallInfo

type State = {
	ringing: CallInfo?,
	ringEnds: number, -- os.clock() when the ringing call is missed
	active: CallInfo?,
	recent: { CallInfo },
	nextAt: number, -- os.clock() when the next call may ring
	lastCaller: string?,
	firstCall: boolean,
}

local CallService = {}

local states: { [Player]: State } = {}
local nextId = 0
local rng = Random.new()

local function stateOf(s: State): Calls.CallState
	return { ringing = s.ringing, active = s.active, recent = s.recent }
end

local function send(player: Player)
	local s = states[player]
	if s then
		Net.event("CallUpdate"):FireClient(player, stateOf(s))
	end
end

local function addRecent(s: State, call: CallInfo)
	table.insert(s.recent, 1, call)
	while #s.recent > Calls.MAX_RECENT do
		table.remove(s.recent)
	end
end

local function ring(player: Player, s: State, npcId: string, jobId: string, isCallBack: boolean)
	nextId += 1
	s.ringing = {
		id = tostring(nextId),
		npcId = npcId,
		jobId = jobId,
		status = "Ringing",
		time = os.time(),
		ringEndsAt = Workspace:GetServerTimeNow() + Calls.RING_SECONDS,
		isCallBack = if isCallBack then true else nil,
	}
	s.ringEnds = os.clock() + Calls.RING_SECONDS
	s.lastCaller = npcId
	send(player)
end

local function offerNext(player: Player, s: State)
	local npcId: string? = nil
	if s.firstCall then
		s.firstCall = false
		local data = PlayerDataService.get(player)
		if data and data.Stats.JobsCompleted == 0 then
			npcId = Calls.FIRST_CALLER
		end
	end
	npcId = npcId
		or Calls.pickCaller(NPCs, ReputationService.getStars(player), s.lastCaller, function(n)
			return rng:NextInteger(1, n)
		end)
	if not npcId then
		s.nextAt = os.clock() + Calls.IDLE_GAP_SECONDS
		return
	end
	local npc = NPCs[npcId]
	ring(player, s, npcId, npc.jobs[rng:NextInteger(1, #npc.jobs)], false)
end

-- Ends the ringing call as "Accepted", "Declined" or "Missed".
local function answer(player: Player, s: State, status: Calls.Status, gapSeconds: number)
	local call = s.ringing
	if not call then
		return
	end
	s.ringing = nil
	call.status = status
	call.ringEndsAt = nil
	if status == "Accepted" then
		s.active = call
	else
		s.nextAt = os.clock() + gapSeconds
	end
	addRecent(s, call)
	send(player)
end

local function callBack(player: Player, s: State, callId: string)
	if s.ringing or s.active then
		return
	end
	for _, call in s.recent do
		if call.id == callId then
			local npc = NPCs[call.npcId]
			if
				Calls.canCallBack(call)
				and npc
				and ReputationService.getStars(player) >= npc.starsRequired
			then
				call.calledBack = true
				ring(player, s, call.npcId, call.jobId, true)
			end
			return
		end
	end
end

-- The accepted job, if any (for JobService and the Dev panel).
function CallService.getActive(player: Player): CallInfo?
	local s = states[player]
	return s and s.active
end

-- Called when the active job ends. The next call rings a few seconds later.
function CallService.endAssignment(player: Player, finished: boolean)
	local s = states[player]
	if not s or not s.active then
		return
	end
	s.active.status = if finished then "Finished" else "NotFinished"
	s.active = nil
	s.nextAt = os.clock() + rng:NextNumber(Calls.AFTER_JOB_MIN_SECONDS, Calls.AFTER_JOB_MAX_SECONDS)
	send(player)
end

-- Studio testing: ring as soon as nothing else is going on.
function CallService.ringSoon(player: Player)
	local s = states[player]
	if s then
		s.nextAt = 0
	end
end

function CallService.Start()
	PlayerDataService.onLoaded(function(player)
		if states[player] then
			return
		end
		states[player] = {
			ringEnds = 0,
			recent = {},
			nextAt = os.clock() + Calls.FIRST_CALL_SECONDS,
			firstCall = true,
		}
		send(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)

	local getLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetCalls").OnServerInvoke = function(player: Player)
		local s = states[player]
		if not s or not getLimiter:allow(player) then
			return nil
		end
		return stateOf(s)
	end

	local actionLimiter = RateLimiter.new(6, 2)
	Net.event("CallAction").OnServerEvent:Connect(function(player: Player, action: unknown, callId: unknown)
		if type(action) ~= "string" or type(callId) ~= "string" or #callId > 16 then
			return
		end
		if not actionLimiter:allow(player) then
			return
		end
		local s = states[player]
		if not s then
			return
		end
		if action == "Accept" or action == "Decline" then
			if s.ringing and s.ringing.id == callId and not s.active then
				answer(
					player,
					s,
					if action == "Accept" then "Accepted" else "Declined",
					Calls.DECLINE_GAP_SECONDS
				)
			end
		elseif action == "CallBack" then
			callBack(player, s, callId)
		end
	end)

	-- One loop for everyone: miss calls that rang out, and ring players who are due a call.
	task.spawn(function()
		while true do
			task.wait(0.25)
			local clock = os.clock()
			for player, s in states do
				if s.ringing then
					if clock >= s.ringEnds then
						answer(player, s, "Missed", Calls.IDLE_GAP_SECONDS)
					end
				elseif not s.active and clock >= s.nextAt then
					offerNext(player, s)
				end
			end
		end
	end)
end

return CallService
