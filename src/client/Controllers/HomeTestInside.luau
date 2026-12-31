--!strict
-- TEMPORARY (2026-12-27, Julie walks through the furnished condo A2 on a phone): inside A2, the
-- game's owner and the listed testers, and nobody else, get a small switch: Keep it plain (no
-- furniture, what a buyer gets) and the three looks, each with its collection's furniture and the
-- decorating places filled. It changes that player's screen only: nothing is saved, sold or charged.
--
-- The door is HomeTestEntry's, and so is the answer to who's allowed (HomeTestEntry.allowed). The
-- models come from HomeTestService (PlayerGui.HomeTestProps). The drawing is Interior Design's:
--   InteriorController.showTest(homeId, record?, pieces, getProp)  returns once the look is showing
--   InteriorController.endTest(homeId)                             the shell as it was
-- and so is the list of what stands where, Interiors.TEST_FURNISHING. Until those two calls exist,
-- this does nothing.
--
-- While homes are for sale (Levels.HOMES_FOR_SALE) this does nothing either (2026-12-31): a tester sees
-- A2 as any buyer does, and no test look can cover their own paint.
--
-- On the pre-launch removal list with HomeTestEntry and HomeTestService: remove this file and its
-- line in init.client.luau.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HudLayout = require(ReplicatedStorage.Shared.Util.HudLayout)
local Interiors = require(ReplicatedStorage.Shared.Config.Interiors)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local InteriorRecord = require(ReplicatedStorage.Shared.Util.InteriorRecord)
local HomeTestEntry = require(script.Parent.HomeTestEntry)
local InteriorController = require(script.Parent.InteriorController)

local HomeTestInside = {}

local TEST_PLACE = 120349618372230 -- Grind Line Test
local HOME = "LindenApartmentsA2"
local STORE = "HomeTestProps"
local FIRST = "ModernComfort" -- the look a visit opens on: Julie comes to see it furnished
local CHECK = 0.5 -- seconds
local AWAY = 60 -- studs from where they were last inside: the visit is over (the balcony and the hall aren't)
local ROW = 44 -- the least a finger needs
local WIDE = 170 -- the switch
local HUD_SCALE = 0.72 -- the HUD's scale on a phone, until the HUD is there to ask
local OTHERS = { "DriveTest", "TesterSaves" } -- the testers' other two lists

local ON, OFF = Color3.fromRGB(30, 70, 110), Color3.fromRGB(48, 52, 60)

local player = Players.LocalPlayer
local draw = InteriorController :: any

-- The switch's rows, in Interior Design's order: { id, name }.
function HomeTestInside.choices(looks: { any }): { { id: string, name: string } }
	local out = {}
	for _, look in looks do
		table.insert(out, { id = look.id, name = look.name })
	end
	return out
end

-- Whether a visit is on: it starts inside the condo, and lasts until they're AWAY from there
-- (`away` nil: no character for the moment, so nothing changes).
function HomeTestInside.visiting(was: boolean, inside: boolean, away: number?): boolean
	if inside then
		return true
	end
	return was and (away == nil or away <= AWAY)
end

-- Whether `point` is over one of the condo's floors. Not InteriorController.current(): that leaves the
-- condo out while a test look is up.
local function insideAt(point: Vector3): boolean
	for _, floor in CollectionService:GetTagged("HomeFloor") do
		if floor:IsA("BasePart") and InteriorController.overFloor(floor.CFrame, floor.Size, point, 0.5) then
			local home = floor:FindFirstAncestorWhichIsA("Model")
			while home and not home:HasTag("Home") do
				home = home:FindFirstAncestorWhichIsA("Model")
			end
			if home and home:GetAttribute("HomeId") == HOME then
				return true
			end
		end
	end
	return false
end

local function store(): Instance?
	local gui = player:FindFirstChildOfClass("PlayerGui")
	return gui and gui:FindFirstChild(STORE)
end

-- Every model has reached this screen.
local function ready(): boolean
	local s = store()
	local count = s and s:GetAttribute("Count")
	return s ~= nil and type(count) == "number" and #s:GetChildren() >= count
end

local function getProp(name: string): Model?
	local s = store()
	local found = s and s:FindFirstChild(name)
	return if found and found:IsA("Model") then found else nil
end

local screen: ScreenGui? = nil
local toggle: TextButton
local panel: Frame
local rows: { [string]: TextButton } = {}
local names: { [string]: string } = {}

local on = false -- a visit is on
local wanted = FIRST -- the look they asked for
local shown: string? = nil -- the look on the screen
local working = false

local function refresh()
	if not screen then
		return
	end
	-- (in a vehicle the corner is Get out's)
	local seated = player:GetAttribute("DrivingRole") ~= nil
	screen.Enabled = on and not seated
	toggle.Text = if shown == wanted then `Look: {names[wanted]}` else `Loading {names[wanted]}…`
	for id, row in rows do
		row.BackgroundColor3 = if id == wanted then ON else OFF
		row.Active = shown == wanted -- one at a time
		row.TextTransparency = if shown == wanted or id == wanted then 0 else 0.5
	end
	if not on or seated then
		panel.Visible = false
	end
end

-- Draws what's wanted, one look at a time, until the screen shows it; or puts the shell back once
-- the visit is over, even if that was while a look was loading.
local function work()
	if working then
		return
	end
	working = true
	while true do
		if on and shown ~= wanted then
			if not ready() then
				task.wait(CHECK)
				continue
			end
			local look = wanted
			local record: any = if look == Interiors.PLAIN
				then nil
				else { Look = InteriorRecord.savedLook(look), Changes = {} }
			local pieces = ((Interiors :: any).TEST_FURNISHING or {})[look] or {}
			local ok, why = pcall(draw.showTest, HOME, record, pieces, getProp)
			if not ok then
				warn(`[HomeTestInside] {look}: {why}`)
			end
			shown = look -- (a look that failed isn't tried again and again)
			refresh()
		elseif not on and shown then
			local ok, why = pcall(draw.endTest, HOME)
			if not ok then
				warn(`[HomeTestInside] {why}`)
			end
			shown = nil
			refresh()
		else
			break
		end
	end
	working = false
end

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function button(parent: Instance, width: number): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(width, ROW)
	b.BackgroundColor3 = OFF
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 14
	b.TextWrapped = true
	b.Parent = parent
	corner(b, 8)
	return b
end

export type Place = { right: number, top: number, wide: number, listRight: number, listTop: number }

-- Where the switch and its list go, from the right and the top, with the HUD at `scale`. Beside the
-- testers' other two buttons (DriveTestController, TesterController) where that clears the job bar and
-- the whole job card. On a phone it doesn't (QA, 2026-12-28: held sideways, the switch lay over the
-- card's Quit), so there it's in the corner above those two buttons, narrower if it must be.
function HomeTestInside.place(width: number, height: number, scale: number): Place
	local clear = (HudLayout.LEFT + HudLayout.COLUMN) * scale -- the pills' right edge
	for _, card in { HudLayout.CARD, HudLayout.BAR_WIDEST } do
		local right, top = HudLayout.card(width / scale, height / scale, HudLayout.TOP + 1, card)
		if top == HudLayout.TOP then -- (else it's under the pills, below the corner)
			clear = math.max(clear, width / 2 + (right + card / 2) * scale)
		end
	end
	clear += HudLayout.GAP
	if width - 130 - WIDE >= clear then
		return { right = -130, top = 58, wide = WIDE, listRight = -130, listTop = 58 + ROW + 4 }
	end
	local wide = math.min(WIDE, math.floor(width - 12 - clear))
	if width > height then
		return { right = -12, top = 8, wide = wide, listRight = -130, listTop = 8 + ROW }
	end
	return { right = -12, top = 8, wide = wide, listRight = -12, listTop = 124 }
end

local function arrange()
	if not screen then
		return
	end
	local hud = (screen.Parent :: Instance):FindFirstChild("Hud")
	local scale = hud and hud:FindFirstChildOfClass("UIScale")
	local size = screen.AbsoluteSize
	if size.X < 1 then
		return -- (not laid out yet)
	end
	local at = HomeTestInside.place(size.X, size.Y, if scale then scale.Scale else HUD_SCALE)
	toggle.Position = UDim2.new(1, at.right, 0, at.top)
	toggle.Size = UDim2.fromOffset(at.wide, ROW)
	panel.Position = UDim2.new(1, at.listRight, 0, at.listTop)
end

-- One list at a time: the testers' other lists open in the same place, and theirs took the taps.
local hooked: { [Instance]: boolean } = {}
local function closeOthers()
	for _, name in OTHERS do
		local gui = (screen :: ScreenGui).Parent :: Instance
		local other = gui:FindFirstChild(name)
		local list = other and other:FindFirstChild("Panel")
		if list and list:IsA("GuiObject") then
			list.Visible = false
			if not hooked[list] then
				hooked[list] = true
				list:GetPropertyChangedSignal("Visible"):Connect(function()
					if list.Visible then
						panel.Visible = false
					end
				end)
			end
		end
	end
end

local function build()
	local s = Instance.new("ScreenGui")
	s.Name = "HomeTestInside"
	s.ResetOnSpawn = false
	s.DisplayOrder = 7 -- over the HUD, under its questions, the level-up card and the phone
	s.Enabled = false
	s.Parent = player:WaitForChild("PlayerGui")
	screen = s

	toggle = button(s, WIDE)
	toggle.Name = "Toggle"
	toggle.AnchorPoint = Vector2.new(1, 0)
	toggle.BackgroundColor3 = ON
	toggle.Activated:Connect(function()
		panel.Visible = not panel.Visible
		if panel.Visible then
			closeOthers()
		end
	end)

	local choices = HomeTestInside.choices(Interiors.LOOKS)
	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Size = UDim2.fromOffset(176, 16 + #choices * ROW + (#choices - 1) * 6)
	panel.BackgroundColor3 = Color3.fromRGB(22, 24, 28)
	panel.BackgroundTransparency = 0.08
	panel.Visible = false
	panel.Parent = s
	corner(panel, 10)
	for i, choice in choices do
		local row = button(panel, 160)
		row.Name = choice.id
		row.Text = choice.name
		row.Position = UDim2.fromOffset(8, 8 + (i - 1) * (ROW + 6))
		rows[choice.id] = row
		names[choice.id] = choice.name
		row.Activated:Connect(function()
			if not on or shown ~= wanted then
				return -- still loading the last one
			end
			panel.Visible = false
			wanted = choice.id
			refresh()
			task.spawn(work)
		end)
	end
	s:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	player:GetAttributeChangedSignal("DrivingRole"):Connect(refresh)
	arrange()
end

function HomeTestInside.Start()
	if (Levels :: any).HOMES_FOR_SALE == true or not (draw.showTest and draw.endTest) then
		return
	end
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	-- the same gate as the door's; a tester's answer can come late, so it keeps asking (Grind Line
	-- Test only: anywhere else it can never be yes)
	while
		not HomeTestEntry.allowed(game.PlaceId, game.CreatorType, game.CreatorId, player.UserId, HomeTestEntry.tester())
	do
		if game.PlaceId ~= 0 and game.PlaceId ~= TEST_PLACE then
			return
		end
		task.wait(2)
	end
	build()
	local last: Vector3? = nil -- where they were last inside
	while true do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local at = if root and root:IsA("BasePart") then root.Position else nil
		local inside = at ~= nil and insideAt(at)
		if inside then
			last = at
		end
		arrange() -- (the HUD's scale settles after the screen's size does)
		local now = HomeTestInside.visiting(on, inside, if at and last then (at - last).Magnitude else nil)
		if now ~= on then
			on = now
			if on then
				wanted = shown or FIRST
			end
			refresh()
			task.spawn(work)
		end
		task.wait(CHECK)
	end
end

return HomeTestInside
