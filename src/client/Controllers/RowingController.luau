--!strict
-- (Level 15, off) The Row button's own words on each player's screen (docs/gameplay/ROWING_SERVER.md): when rowing
-- opens, which course is next, when the Fitness reward is back, or why a press did nothing. The rowing itself is
-- BoatController's; the Fitness card and the finish card are the phone's.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Net = require(ReplicatedStorage.Shared.Net)
local RowingRules = require(ReplicatedStorage.Shared.Util.RowingRules)

local player = Players.LocalPlayer
local REFUSED_SECONDS = 4

local RowingController = {}

local view: any = nil
local refused: string? = nil

local function clock(at: number): string
	return DateTime.fromUnixTimestamp(at):FormatLocalTime("LT", "en-us")
end

local function write()
	-- (the reward is back when the hour is over, without asking the server)
	if view and view.againAt and os.time() >= view.againAt then
		view.againAt = nil
	end
	local action, object = RowingRules.button(view, player:GetAttribute("Level") or 1, clock, refused)
	for _, prompt in CollectionService:GetTagged(Rowing.BUTTON.tag) do
		if prompt:IsA("ProximityPrompt") then
			prompt.ActionText = action
			prompt.ObjectText = object
			prompt.Enabled = not (view and view.rowing)
		end
	end
end

function RowingController.Start()
	if not Rowing.open() then
		return
	end
	Net.event("RowingUpdate").OnClientEvent:Connect(function(kind: string, data: any)
		if kind == "State" then
			view = data
			refused = nil
		elseif kind == "Refused" and type(data) == "string" then
			refused = data
			task.delay(REFUSED_SECONDS, function()
				if refused == data then
					refused = nil
					write()
				end
			end)
		end
		write()
	end)
	CollectionService:GetInstanceAddedSignal(Rowing.BUTTON.tag):Connect(function(prompt: Instance)
		if prompt:IsA("ProximityPrompt") then
			prompt.PromptShown:Connect(write) -- (so its words are right as it comes up)
		end
		write()
	end)
	for _, prompt in CollectionService:GetTagged(Rowing.BUTTON.tag) do
		if prompt:IsA("ProximityPrompt") then
			prompt.PromptShown:Connect(write)
		end
	end
	player:GetAttributeChangedSignal("Level"):Connect(write)
	task.spawn(function()
		if view == nil then
			local got = Net.func("GetRowing"):InvokeServer()
			view = view or got
		end
		write()
	end)
end

return RowingController
