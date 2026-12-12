-- Home furniture on demand (Milestone 7.2; Config/Props onDemand, HomeService).
--
-- The furniture catalog isn't sent to everyone at the start. This screen asks the server for the
-- pieces it needs (the pieces in your home, a preview, the product pictures you scroll to) and the
-- server copies them into PlayerGui.HomePieces, which only you receive. Pieces your home uses are
-- kept; of the rest, the KEEP_RECENT used most recently are kept and older ones are given back, so
-- browsing the whole catalog never holds it all in memory at once. (At most 10 spots, 3 decoration
-- places and a preview are in use, plus KEEP_RECENT: well under the server's cap per player.)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local player = Players.LocalPlayer

local Pieces = {}

Pieces.KEEP_RECENT = 8
local WAIT = 30 -- seconds to wait for a piece (the server builds the furniture just after it starts)

local pinned: { [string]: boolean } = {} -- in your home (or being previewed): always kept
local recent: { string } = {} -- other pieces, oldest first
local queued: { string } = {}
local refused: { [string]: boolean } = {} -- not sent (not furniture on sale): don't wait for it
local waiting: { [string]: number } = {} -- asked for and not yet handed over: never given back
local flushing = false

local function holder(): Instance?
	local gui = player:FindFirstChildOfClass("PlayerGui")
	return gui and gui:FindFirstChild("HomePieces")
end

-- The piece's model if this screen has it now.
function Pieces.cached(name: string): Model?
	local h = holder()
	local found = h and h:FindFirstChild(name)
	return if found and found:IsA("Model") then found else nil
end

local function touch(name: string)
	local at = table.find(recent, name)
	if at then
		table.remove(recent, at)
	end
	if not pinned[name] then
		table.insert(recent, name)
	end
end

-- Gives back the oldest pieces beyond `keep` (never one your home uses). Anything held that this
-- screen lost track of counts as oldest, so a give-back that went missing is put right here.
local function trim(keep: number)
	local h = holder()
	if h then
		for _, piece in h:GetChildren() do
			if not pinned[piece.Name] and not waiting[piece.Name] and not table.find(recent, piece.Name) then
				table.insert(recent, 1, piece.Name)
			end
		end
	end
	local release = {}
	while #recent > keep do
		table.insert(release, table.remove(recent, 1) :: string)
	end
	if #release > 0 then
		Net.event("ReleasePieces"):FireServer(release)
	end
end

local function flush()
	if flushing then
		return
	end
	flushing = true
	task.defer(function()
		local retried: { [string]: boolean } = {}
		while #queued > 0 do
			local batch = {}
			while #queued > 0 and #batch < 12 do
				table.insert(batch, table.remove(queued, 1) :: string)
			end
			local ok, sent = pcall(function()
				return Net.func("RequestPieces"):InvokeServer(batch)
			end)
			if ok and sent == nil then
				-- the server was busy: ask again for the same pieces shortly
				task.wait(0.5)
				for i = #batch, 1, -1 do
					table.insert(queued, 1, batch[i])
				end
				continue
			end
			local got: { [string]: boolean } = {}
			if ok and type(sent) == "table" then
				for _, name in sent do
					got[name] = true
				end
			end
			for _, name in batch do
				if not got[name] then
					if ok and not retried[name] and #recent > 0 then
						-- the screen held all it may: give back the older ones and ask again
						retried[name] = true
						trim(0)
						table.insert(queued, name)
					else
						refused[name] = true
					end
				end
			end
		end
		flushing = false
	end)
end

-- The piece's model, asking the server for it if needed (yields up to WAIT seconds). nil if it
-- doesn't come (not furniture on sale, or no room for it).
function Pieces.get(name: string): Model?
	local have = Pieces.cached(name)
	if not have then
		refused[name] = nil
		waiting[name] = (waiting[name] or 0) + 1
		if not table.find(queued, name) then
			table.insert(queued, name)
		end
		flush()
		local waited = 0
		while not Pieces.cached(name) and not refused[name] and waited < WAIT do
			waited += task.wait(0.1)
		end
		have = Pieces.cached(name)
		waiting[name] = if (waiting[name] or 0) > 1 then (waiting[name] :: number) - 1 else nil
	end
	if have then
		touch(name)
		trim(Pieces.KEEP_RECENT)
	end
	return have
end

-- The pieces your home shows now (and a preview): kept while they're in use.
function Pieces.pin(names: { [string]: boolean })
	local before = pinned
	pinned = table.clone(names)
	-- a piece taken out of your home becomes an ordinary recent one
	for name in before do
		if not pinned[name] and Pieces.cached(name) then
			touch(name)
		end
	end
	for name in pinned do
		local at = table.find(recent, name)
		if at then
			table.remove(recent, at)
		end
	end
	trim(Pieces.KEEP_RECENT)
end

-- How many pieces this screen holds now (for the checks).
function Pieces.count(): number
	local h = holder()
	return if h then #h:GetChildren() else 0
end

return Pieces
