-- (Level 15, off; Department 12) Whole properties on the player's screen: one customer wants all of a place
-- done, in stops. The plan Julie approved is docs/gameplay/LEVEL_15_IDEAS.md, section 1; what the server sends
-- and takes is WHOLE_PROPERTIES_SERVER.md. The server decides everything, and every amount is its own.
--
--   * at the top of the Grind Line app: the property that waits, with "Carry on", or the stop that's under
--     way, with "Carry on later" while that's free (`top`);
--   * Mr. Langford's call, asking the player over, on the page Mr. Lockwood's call has (Phone/CallPage);
--   * his card, at his desk.
-- The property's own call is a customer's, so it's on the call screen and the driving strip (PhoneController);
-- "Stop 2 of 3" and the reward are on the job card (HudController).
--
-- Nothing here does anything while Level 15 is off (Config/Properties `open`).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Messages = require(ReplicatedStorage.Shared.Config.Messages)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Properties = require(ReplicatedStorage.Shared.Config.Properties)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local PropertyPages = require(ReplicatedStorage.Shared.Util.PropertyPages)
local CallPage = require(script.Parent.Parent.Phone.CallPage)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local PropertyView = require(script.Parent.Parent.Phone.PropertyView)
local BusinessApp = require(script.Parent.BusinessApp)
local NavigationController = require(script.Parent.NavigationController)

local PropertyApp = {}

local player = Players.LocalPlayer
local FAILED = "That didn't work. Please try again"

local ctx: { [string]: any } = {}
local kit: any = nil
local view: any = nil -- how things stand (PropertyService.view)
local stop: PropertyPages.At? = nil -- the stop under way
local ofCompany = false -- it's on a visit for the player's own company (Level 17, off): BusinessApp has its card
local asking = false -- a tap is with the server
local sheet: any = nil -- "Give it up?"

function PropertyApp.on(): boolean
	return Properties.open()
end

local function face(npcId: string): { name: string, id: string, portrait: string? }
	local npc = NPCs[npcId]
	return {
		id = npcId,
		name = if npc then npc.displayName else "A customer",
		portrait = npc and npc.portrait or nil,
	}
end

local function tell(action: string, value: any?): any
	local ok, result = pcall(function()
		return Net.func("PropertyAct"):InvokeServer(action, value)
	end)
	return if ok and type(result) == "table" then result else { ok = false, message = FAILED }
end

local desk: { [string]: any }? = nil -- what he has for them (PropertyService's deskCard); `answered`: his question is
local drawDesk: () -> ()

-- Why something couldn't be done: on his card while that's open, as the phone is put away then.
local function sayWhyNot(message: string)
	local card = desk
	if card then
		card.offer, card.carryOn, card.ask, card.message = nil, nil, nil, message
		drawDesk()
	else
		ctx.showToast(message)
	end
end

-- A tap that needs the server's answer, one at a time: why not, if it won't; else `done`.
local function ask(action: string, value: any?, done: (() -> ())?)
	if asking then
		return
	end
	asking = true
	task.spawn(function()
		local result = tell(action, value)
		asking = false
		if result.ok ~= true then
			sayWhyNot(if type(result.message) == "string" then result.message else FAILED)
		elseif done then
			done()
		end
	end)
end

----------------------------------------------------------------------------------------------------
-- The Grind Line app
----------------------------------------------------------------------------------------------------

function PropertyApp.hide()
	if sheet then
		sheet.close()
		sheet = nil
	end
end

local function giveUp(property: PropertyPages.Property)
	PropertyApp.hide()
	local says = PropertyPages.giveUp(property)
	sheet = kit.sheet(ctx.appView, {
		title = says.title,
		body = says.body,
		cancelText = "Keep it",
		confirm = {
			text = "Give it up",
			variant = "Danger",
			onTap = function()
				ask("GiveUp")
			end,
		},
		left = ctx.rail(),
	})
end

local function laterButton(): PropertyView.Button
	return {
		name = "Later",
		text = PropertyPages.LATER,
		onTap = function()
			ask("Later")
		end,
	}
end

-- The stop under way, with the others under it, in place of the "Current job" of an ordinary one.
local function stopCard(body: Instance, order: number, now: PropertyPages.At, npcId: string)
	local property = view and view.open
	PropertyView.card(kit, body, order, {
		face = face(npcId),
		title = now.name,
		line = `{PropertyPages.at(now)}  ·  {now.stop}`,
		rows = if property and property.id == now.id then PropertyPages.rows(property, Format.cash) else nil,
		buttons = if now.free then { laterButton() } else {},
	})
end
-- Is the job under way a stop? (`top` has it.)
function PropertyApp.atStop(): boolean
	return stop ~= nil
end

-- At the top of the app: the stop under way, the property whose next stop is about to follow, or the one that
-- waits. Returns the last order it used.
function PropertyApp.top(body: Instance, order: number): number
	local property: PropertyPages.Property? = view and view.open
	local active = ctx.calls().active
	if not PropertyApp.on() then
		return order
	elseif active and stop then
		if ofCompany then
			BusinessApp.stopCard(body, order + 1, active.npcId)
		else
			stopCard(body, order + 1, stop, active.npcId)
		end
		return order + 1
	elseif not property or (active and not view.waiting) then
		return order
	end
	local model: any = {
		face = face(property.npcId),
		title = property.name,
		line = PropertyPages.left(property, Format.cash),
		rows = PropertyPages.rows(property, Format.cash),
		buttons = {},
	}
	if not view.waiting then
		model.note = "The next stop comes up in a moment."
		model.buttons = { laterButton() }
	elseif active then
		model.note = "Carry on once this job is done."
	else
		model.buttons = {
			{
				name = "GiveUp",
				text = "Give up",
				onTap = function()
					giveUp(property)
				end,
			},
			{
				name = "CarryOn",
				text = "Carry on",
				main = true,
				onTap = function()
					ask("CarryOn", nil, function()
						ctx.close() -- (the trail to the stop is in view)
					end)
				end,
			},
		}
	end
	PropertyView.card(kit, body, order + 1, model)
	return order + 1
end

-- Is this the property being done? (Its call says "Active" in the history until the last stop.)
function PropertyApp.isOpen(id: string): boolean
	return view ~= nil and view.open ~= nil and view.open.id == id
end

----------------------------------------------------------------------------------------------------
-- Mr. Langford calls, to ask the player over
----------------------------------------------------------------------------------------------------

type Call = { npcId: string, line: string, heard: boolean }
local offered: Call? = nil -- for as long as it rings, also while the phone can't show it
local ringing: ((keepUp: boolean?) -> ())? = nil -- takes his call off the screen

local function hangUp(keepUp: boolean?)
	local close = ringing
	ringing = nil
	if close then
		close(keepUp)
	end
end

local function goThere()
	local place = (Messages.PLACES :: any)[Properties.DESK.place]
	NavigationController.setDirections(
		Vector3.new(place.at[1], place.at[2], place.at[3]),
		place.name,
		place.radius
	)
	ctx.showToast(`Follow the gold trail to {place.name}`)
	task.delay(0.6, ctx.close)
end

-- Shows his call, if the phone can: at once, and again when the player gets off the bike or out of the vehicle
-- while he's still ringing. He has asked only once it's on the screen, so the server is told that, once.
local function showOffered()
	local call = offered
	if not call or ringing then
		return
	end
	local npc = NPCs[call.npcId]
	local function answer(coming: boolean)
		offered = nil
		hangUp(coming)
		task.spawn(tell, if coming then "Come" else "NotNow")
		if coming then
			goThere()
		end
	end
	ringing = ctx.overCall(
		function(screen: any, size: any)
			return CallPage.draw(kit, screen, size, {
				title = "INCOMING CALL",
				agent = face(call.npcId),
				place = npc.place,
				line = call.line,
				big = "Upstairs in his office",
				small = "New calls wait while you're on your way",
				yes = "Visit him",
			}, {
				notNow = function()
					answer(false)
				end,
				visit = function()
					answer(true)
				end,
			})
		end,
		false,
		function()
			ringing = nil -- (the phone needed the screen)
		end
	)
	if ringing and not call.heard then
		call.heard = true
		task.spawn(tell, "Heard")
	end
end

local function heardCall(raw: any)
	if type(raw) == "table" and type(raw.line) == "string" and NPCs[raw.npcId] then
		offered = { npcId = raw.npcId, line = raw.line, heard = false }
		showOffered()
	else
		offered = nil
		hangUp()
	end
end

----------------------------------------------------------------------------------------------------
-- His card, at his desk
----------------------------------------------------------------------------------------------------

local gui: ScreenGui? = nil

local function closeDesk(say: boolean)
	if not desk then
		return
	end
	desk = nil
	drawDesk()
	if say then
		task.spawn(tell, "Close")
	end
end

local function regularly(yes: boolean)
	ask("Regular", if yes then "Yes" else "No", function()
		if desk then
			desk.answered = true
		end
		if view and view.desk then
			view.desk.regular = if yes then "Yes" else "No" -- (the server's own word follows)
		end
		drawDesk()
	end)
end

local OFTEN = { Yes = Properties.GAP_REGULAR, No = Properties.GAP }

local function deskModel(card: { [string]: any }): any
	local function close()
		closeDesk(true)
	end
	local npc = NPCs[card.npcId]
	local m: any = {
		place = string.upper(if npc then npc.place else ""),
		face = face(card.npcId),
		onClose = close,
	}
	local function button(name: string, text: string, main: boolean, onTap: () -> ()): PropertyView.Button
		return { name = name, text = text, main = main, onTap = onTap }
	end
	if card.ask and not card.answered then
		m.quote = card.ask
		m.lines = {
			`Yes: {PropertyPages.often(OFTEN.Yes)} is for a whole property.`,
			`No: {PropertyPages.often(OFTEN.No)} is. You can change it here any time.`,
		}
		m.buttons = {
			button("No", "No", false, function()
				regularly(false)
			end),
			button("Yes", "Yes", true, function()
				regularly(true)
			end),
		}
		return m
	end
	local standing = view and view.desk
	if standing and standing.mayAsk and standing.regular ~= "" then
		local on = standing.regular == "Yes"
		local often = PropertyPages.often(OFTEN[if on then "Yes" else "No"])
		m.regular = {
			on = on,
			text = "Regular work",
			line = string.upper(string.sub(often, 1, 1)) .. string.sub(often, 2),
			onTap = function()
				regularly(not on)
			end,
		}
	end
	local property: PropertyPages.Property? = card.offer or (if card.carryOn then view and view.open else nil)
	if property then
		m.property = {
			name = property.name,
			rows = PropertyPages.rows(property, Format.cash),
			allName = if property.done > 0
				then `{PropertyPages.stops(property.of - property.done)} left`
				else PropertyPages.every(property.of),
			allPay = Format.cash(property.left),
		}
	end
	if card.offer then
		m.quote = card.line
		m.buttons = {
			button("NotNow", "Not now", false, close),
			button("Take", "Take it", true, function()
				ask("Take", nil, function()
					closeDesk(false)
				end)
			end),
		}
	elseif property then
		m.says = `You can carry on with {property.name}`
		m.buttons = {
			button("NotNow", "Not now", false, close),
			button("CarryOn", "Carry on", true, function()
				ask("CarryOn", nil, function()
					closeDesk(true)
				end)
			end),
		}
	else
		m.says = card.message or "You have a job under way. Come back when it's done" -- (no full stop: as the server's)
		m.buttons = { button("OK", "OK", true, close) }
	end
	return m
end

function drawDesk()
	local g = gui :: ScreenGui
	for _, child in g:GetChildren() do
		child:Destroy()
	end
	g.Enabled = desk ~= nil
	if desk then
		local size = g.AbsoluteSize
		PropertyView.desk(kit, g, { width = size.X, height = size.Y }, deskModel(desk))
	end
end

-- Is the player still at his desk? (The server takes the card's answers no further away.)
local function nearDesk(): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local at = Properties.DESK.button
	return root ~= nil
		and (root.Position - Vector3.new(at[1], at[2], at[3])).Magnitude <= Properties.DESK.near
end

local function openDesk(card: any)
	if type(card) ~= "table" then
		return
	end
	local mine: { [string]: any } = table.clone(card)
	desk = mine
	ctx.close()
	drawDesk()
	task.spawn(function()
		while desk == mine do
			task.wait(0.5)
			if desk == mine and not nearDesk() then
				closeDesk(true)
			end
		end
	end)
end

----------------------------------------------------------------------------------------------------

local function redraw()
	if ctx.appId() == "GrindLine" then
		ctx.renderApp()
	end
end

-- ctx: renderApp, appId, showToast, close (puts the phone down), calls (the CallState), appView, rail (px kept
-- free at its left for the bigger phone's buttons), overCall (PhoneController's).
function PropertyApp.init(context: { [string]: any })
	ctx = context
	kit = KitModule.new(nil, {})
	if not PropertyApp.on() then
		return
	end
	local g = Instance.new("ScreenGui")
	gui = g
	g.Name = "PropertyDesk"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	g.DisplayOrder = 45 -- (with the Academy's counter and the Community Center's desks)
	g.Enabled = false
	g.Parent = player:WaitForChild("PlayerGui")
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(drawDesk)

	Net.event("PropertyUpdate").OnClientEvent:Connect(function(why: unknown, now: unknown, extra: unknown)
		if type(now) ~= "table" then
			return
		end
		view = now
		if why == "Call" then
			heardCall(extra)
		elseif why == "Desk" then
			openDesk(extra)
		elseif desk then
			drawDesk()
		end
		redraw()
	end)
	Net.event("JobUpdate").OnClientEvent:Connect(function(info: any)
		local before = stop
		stop = if type(info) == "table" and type(info.stop) == "table" then info.stop else nil
		ofCompany = stop ~= nil and info.company ~= nil
		if stop or before then
			redraw()
		end
	end)
	-- a customer rings: his card makes room for the phone
	Net.event("CallUpdate").OnClientEvent:Connect(function(state: any)
		if type(state) == "table" and state.ringing then
			closeDesk(true)
		end
	end)
	for _, name in { "DrivingRole", "Riding" } do
		player:GetAttributeChangedSignal(name):Connect(showOffered)
	end
	task.spawn(function()
		local ok, now = pcall(function()
			return Net.func("GetProperty"):InvokeServer()
		end)
		if ok and type(now) == "table" and not view then
			view = now
			redraw()
		end
	end)
end

return PropertyApp
