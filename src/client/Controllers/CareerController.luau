--!strict
-- Careers on the client (Milestone 9; docs/gameplay/MILESTONE_9_PLAN.md). CareerService sends:
--   ("Toast", text): a skill level-up and similar short news, shown as the phone's toast.
-- The server decides everything; nothing here changes the save.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local CareerController = {}

local phone: any = nil
local function toast(text: string)
	-- PhoneController requires a lot; loaded on first use
	if not phone then
		local ok, mod = pcall(function()
			return require(script.Parent.PhoneController) :: any
		end)
		phone = if ok then mod else nil
	end
	if phone and phone.Toast then
		phone.Toast(text)
	end
end

function CareerController.Start()
	Net.event("CareerUpdate").OnClientEvent:Connect(function(kind: unknown, data: unknown)
		if kind == "Toast" and type(data) == "string" then
			toast(data)
		end
	end)
end

return CareerController
