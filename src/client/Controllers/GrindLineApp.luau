-- The Grind Line app (P12.2 step 1: the first app moved out of PhoneController onto the app
-- contract, Phone/Shell). The duty switch, the preferred work and the current job are as they were
-- in PhoneController; the call history is the Level 11 playtest fix 4 (Phone/CallHistory), built
-- with the phone kit.
--
-- PhoneController keeps the calls (the call screen, the driving strip and the ring) and hands this
-- app what it reads through `init`.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Theme = require(ReplicatedStorage.Shared.Theme)
local CallHistory = require(script.Parent.Parent.Phone.CallHistory)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local Places = require(script.Parent.Parent.Phone.Places)
local PropertyApp = require(script.Parent.PropertyApp)

local C = Theme.Colors
local INK_MUTED = Color3.fromRGB(81, 98, 122)

local GrindLineApp = {}

local ctx: { [string]: any } = {}
local kit: any = nil
-- The history's own place: the tab (1 All, 2 Missed) and the customer whose calls are open.
local view = { tab = 1, selected = nil :: string? }

local function calls(): any
	return ctx.calls()
end

-- On duty / off duty: a card with a switch at the top of the Grind Line app. Off duty, no calls
-- ring (CallService); a job already taken carries on.
local function dutyCard(parent: Instance, order: number)
	local make, corner = ctx.make, ctx.corner
	local state = calls()
	local off = state.offDuty == true
	local c = ctx.card(
		parent,
		order,
		if off then "Off duty" else "On duty",
		if state.paused
			then `Calls paused while you're at the {state.paused}. They come back when it ends or you leave.`
			elseif off then "No new calls until you switch back on. A job you have taken carries on."
			else "Customers can call you with jobs. Switch off to take a break."
	)
	for _, child in c:GetChildren() do
		if child:IsA("TextLabel") then
			child.Size = UDim2.new(1, -58, child.Size.Y.Scale, child.Size.Y.Offset)
		end
		if child:IsA("TextLabel") and child.LayoutOrder == 1 then
			child.TextColor3 = if off then INK_MUTED else C.EmeraldDark
		end
	end
	-- The card stacks its text in a list; the switch rides on a zero-height row at the top, so it
	-- sits on the right beside the text.
	local row = make("Frame", {
		Name = "SwitchRow",
		LayoutOrder = 0,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		Parent = c,
	})
	local switch = make("TextButton", {
		Name = "DutySwitch",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 6),
		Size = UDim2.fromOffset(56, 32),
		BackgroundColor3 = if off then Color3.fromRGB(196, 204, 216) else C.Emerald,
		AutoButtonColor = false,
		Text = "",
		Parent = row,
	}, { corner(16) })
	make("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(if off then 0 else 1, if off then 16 else -16, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = C.White,
		Parent = switch,
	}, { corner(13) })
	switch.Activated:Connect(function()
		local live = calls()
		local goingOff = not (live.offDuty == true)
		live.offDuty = goingOff
		Net.event("CallAction"):FireServer("Duty", if goingOff then "Off" else "On")
		ctx.showToast(if goingOff then "Off duty: no new calls" else "On duty: customers can call you")
		ctx.renderApp()
	end)
end

-- (Preferred Work, approved 2026-12-13) an optional card under the duty switch: any available
-- work (the default) or one of the seven skills. About half of calls then lean to that skill
-- (CallService, Calls.focusFor); a training course comes first. Free to change at any time; saved.
local function preferredCard(parent: Instance, order: number)
	local make, corner = ctx.make, ctx.corner
	local state = calls()
	local chosen: any = nil
	for _, skill in Skills.LIST do
		if skill.id == state.preferred then
			chosen = skill
		end
	end
	local c = ctx.card(
		parent,
		order,
		if chosen then `Preferred work: {chosen.icon} {chosen.name}` else "Preferred work: any",
		if chosen and chosen.id == "CustomerService"
			then "Every job builds Customer Service, so calls stay as they are. A training course comes first."
			elseif
				chosen
			then "About half of your calls lean to this work when it's available. A training course comes first. Change it any time."
			else "Optional. Pick a skill and about half of your calls lean to it. Pay and XP don't change."
	)
	local grid = make("Frame", {
		Name = "PreferredChoices",
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = c,
	}, {
		make("UIPadding", { PaddingTop = UDim.new(0, 6) }),
		make("UIGridLayout", {
			CellSize = UDim2.new(0.5, -3, 0, 30),
			CellPadding = UDim2.fromOffset(6, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local choices = { { id = "Any", label = "Any work" } }
	for _, skill in Skills.LIST do
		-- ("Property Maintenance" doesn't fit a half-width button)
		local name = if skill.id == "PropertyMaintenance" then "Maintenance" else skill.name
		table.insert(choices, { id = skill.id, label = `{skill.icon} {name}` })
	end
	for i, choice in choices do
		local on = (state.preferred or "Any") == choice.id
		local button = make("TextButton", {
			Name = choice.id,
			LayoutOrder = i,
			BackgroundColor3 = if on then C.Emerald else Color3.fromRGB(232, 237, 244),
			AutoButtonColor = not on,
			Text = choice.label,
			TextColor3 = if on then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = grid,
		}, { corner(15) })
		button.Activated:Connect(function()
			if on then
				return
			end
			calls().preferred = if choice.id == "Any" then nil else choice.id
			Net.event("CallAction"):FireServer("Prefer", choice.id)
			ctx.showToast(
				if choice.id == "Any" then "Preferred work: any" else `Preferred work: {choice.label}`
			)
			ctx.renderApp()
		end)
	end
end

-- The job's pay before the tip, as the old rows showed it (a delivery by its packages, a group
-- walk by its dogs).
local function basePay(call: any): number
	local job = Jobs[call.jobId]
	if not job then
		return 0
	end
	return (DogWalks.terms(job, if call.pack then #call.pack else call.packages or call.cars))
end

local LOOK: CallHistory.Look = {
	name = function(npcId: string): string
		local npc = NPCs[npcId]
		return if npc then npc.displayName else "A customer"
	end,
	place = function(npcId: string, jobId: string): string?
		local npc, job = NPCs[npcId], Jobs[jobId]
		return job and job.place or npc and npc.place or nil
	end,
	portrait = function(npcId: string): string?
		local npc = NPCs[npcId]
		local id = npc and npc.portrait
		return if id and id ~= "" then id else nil
	end,
	job = function(jobId: string): string
		local job = Jobs[jobId]
		return if job then job.displayName else "A job"
	end,
	basePay = basePay,
	ago = Format.ago,
	cash = Format.cash,
	underWay = PropertyApp.isOpen,
}

local function draw(body: Instance)
	local state = calls()
	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end
	if not view.selected then
		order = PropertyApp.top(body, order) -- (Level 15) a whole property that's waiting
		dutyCard(body, nextOrder())
		preferredCard(body, nextOrder())
		local active = state.active
		local activeNpc, activeJob = active and NPCs[active.npcId], active and Jobs[active.jobId]
		if activeNpc and activeJob then
			ctx.sectionTitle(body, nextOrder(), "Current job")
			local at = nextOrder()
			-- (Level 15) a stop of a whole property has its own card, with "Carry on later"
			if not PropertyApp.current(body, at, active.npcId) then
				ctx.darkCard(
					body,
					at,
					`{activeJob.displayName}  ·  {Format.cash(basePay(active))}`,
					`{activeNpc.displayName} is expecting you at {activeJob.place or activeNpc.place}.`
				)
			end
		end
	end
	-- Calls the phone no longer knows the customer or job of (an old save) are left out, as before.
	local recent = {}
	for _, call in state.recent do
		if NPCs[call.npcId] and Jobs[call.jobId] then
			table.insert(recent, call)
		end
	end
	order = CallHistory.draw(
		kit,
		body,
		order,
		{
			tab = view.tab,
			selected = view.selected,
			recent = recent,
			paid = CallHistory.paid(recent, ctx.payments(), function(jobId)
				local job = Jobs[jobId]
				return job and job.displayName
			end, function(npcId)
				local npc = NPCs[npcId]
				return npc and npc.displayName
			end),
			busy = state.ringing ~= nil or state.active ~= nil,
			now = Workspace:GetServerTimeNow(),
			emptyLine = Places.waiting(ctx.districtName(), ctx.level(), Calls.inWindow, state.fallback),
		},
		LOOK,
		{
			onTab = function(tab: number)
				view.tab = tab
				ctx.renderApp()
			end,
			onOpen = function(npcId: string)
				view.selected = npcId
				ctx.renderApp()
				ctx.scrollTop()
			end,
			onCallBack = function(callId: string)
				Net.event("CallAction"):FireServer("CallBack", callId)
			end,
		}
	)
	if not view.selected then
		ctx.darkCard(
			body,
			nextOrder(),
			`Reputation  {Format.count(ctx.stars())} ★`,
			"Finish jobs to earn stars. Quitting a job costs one."
		)
	end
end

-- The app, in the contract's shape (Phone/Shell).
GrindLineApp.app = {
	id = "GrindLine",
	-- Opening the app starts on All, at the top, and counts its missed calls as looked at.
	show = function()
		view.tab = 1
		view.selected = nil
		ctx.markCallsSeen()
	end,
	-- Back from a customer's calls returns to the list.
	back = function(): boolean
		if view.selected then
			view.selected = nil
			return true
		end
		return false
	end,
	draw = draw,
	hide = PropertyApp.hide, -- (its "Give it up?" goes with the app)
}

-- ctx: make, text, corner, card, sectionTitle, darkCard, showToast, renderApp, scrollTop, stars,
-- calls (the CallState), payments (the Wallet's), markCallsSeen, level, districtName (where the
-- player is).
function GrindLineApp.init(context: { [string]: any })
	ctx = context
	local app = Apps.get("GrindLine")
	kit = KitModule.new(nil, { accent = if app then app.color else nil })
end

return GrindLineApp
