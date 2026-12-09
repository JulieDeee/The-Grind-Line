-- The player's Contacts: every customer they've met, saved with their history together.
--   * A customer is added on their first call (the introduction) and stays for good.
--   * Each finished job adds to the record: jobs done (in all and by job type), the last job and
--     when, and what that customer has paid in all (pay and tips).
--   * Quitting or a cancel adds nothing.
-- The phone's Contacts app shows them (ContactsUpdate / GetContacts), and a customer's history
-- decides how they talk on a call (Util/Dialogue).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dialogue = require(ReplicatedStorage.Shared.Util.Dialogue)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local PlayerDataService = require(script.Parent.PlayerDataService)

local ContactService = {}

-- What the phone gets: { [npcId]: { jobsDone, byJob, lastJob, lastJobAt, metAt, earned } }.
local function listFor(player: Player): { [string]: any }
	local data = PlayerDataService.get(player)
	local out = {}
	if not data then
		return out
	end
	for npcId, contact in data.Contacts do
		if NPCs[npcId] and contact.unlocked then
			out[npcId] = {
				jobsDone = contact.jobsDone,
				byJob = table.clone(contact.byJob or {}),
				lastJob = contact.lastJob,
				lastJobAt = contact.lastJobAt,
				metAt = contact.metAt,
				earned = contact.earned or 0,
			}
		end
	end
	return out
end

function ContactService.send(player: Player)
	Net.event("ContactsUpdate"):FireClient(player, listFor(player))
end

-- The customer called for the first time: they go into Contacts.
function ContactService.introduce(player: Player, npcId: string)
	local added = false
	PlayerDataService.update(player, function(data)
		if not data.Contacts[npcId] then
			data.Contacts[npcId] = { unlocked = true, jobsDone = 0, byJob = {}, metAt = os.time() }
			added = true
		end
	end)
	if added then
		ContactService.send(player)
	end
end

-- A job for this customer was finished (and paid `earned`, pay plus tip).
function ContactService.recordJob(player: Player, npcId: string, jobId: string, earned: number)
	PlayerDataService.update(player, function(data)
		local contact = data.Contacts[npcId] or { unlocked = true, jobsDone = 0, metAt = os.time() }
		contact.unlocked = true
		contact.jobsDone += 1
		local byJob = contact.byJob or {}
		byJob[jobId] = (byJob[jobId] or 0) + 1
		contact.byJob = byJob
		contact.lastJob = jobId
		contact.lastJobAt = os.time()
		contact.earned = (contact.earned or 0) + earned
		data.Contacts[npcId] = contact
	end)
	ContactService.send(player)
end

-- The player's history with this customer, for what they say on a call.
function ContactService.history(player: Player, npcId: string): Dialogue.History
	local data = PlayerDataService.get(player)
	local contact = data and data.Contacts[npcId]
	if not contact then
		return { jobsDone = 0 }
	end
	local last = contact.lastJob
	return { jobsDone = contact.jobsDone, lastJob = if last and Jobs[last] then last else nil }
end

function ContactService.Start()
	local limiter = RateLimiter.new(3, 0.5)
	Net.func("GetContacts").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return nil
		end
		return listFor(player)
	end
end

return ContactService
