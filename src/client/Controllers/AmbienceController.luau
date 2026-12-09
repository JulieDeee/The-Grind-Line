--!strict
-- Background sounds. Now and then a few seconds of birdsong drift in, quietly, then fade away
-- (a random stretch of one recording, so it doesn't repeat the same bit). The trees used to carry
-- their own non-stop bird loops; those were removed because 30 of them at once was far too much.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)

local AmbienceController = {}

local VOLUME = 0.22
local FIRST_WAIT = { 20, 40 } -- seconds after joining before the first birds
local GAP = { 60, 120 } -- seconds between one burst of birdsong and the next
local LENGTH = { 4, 7 } -- how long each burst lasts
local FADE_IN, FADE_OUT = 0.8, 1.8

local random = Random.new()

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

function AmbienceController.Start()
	if Sounds.Birds == "" then
		return
	end
	local birds = Instance.new("Sound")
	birds.Name = "Birds"
	birds.SoundId = Sounds.Birds
	birds.Volume = 0
	birds.Parent = SoundService
	task.wait(between(FIRST_WAIT))
	while true do
		if birds.IsLoaded then
			local length = between(LENGTH)
			birds.TimePosition = random:NextNumber(0, math.max(0, birds.TimeLength - length - FADE_OUT))
			birds.Volume = 0
			birds:Play()
			TweenService:Create(birds, TweenInfo.new(FADE_IN), { Volume = VOLUME }):Play()
			task.wait(length)
			TweenService:Create(birds, TweenInfo.new(FADE_OUT), { Volume = 0 }):Play()
			task.wait(FADE_OUT)
			birds:Stop()
		end
		task.wait(between(GAP))
	end
end

return AmbienceController
