-- A phone with the player's own company on it, off Studio (Department 12): the real BusinessApp and everything it
-- draws with, on the stand-in server of tests/companyserver.luau. The phone's frame, the way there and Roblox's
-- keyboard are stand-ins too.
--
-- Used by tests/companypages.luau, and by the pictures of the pages.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Levels = require("../src/shared/Config/Levels")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")
local RealKit = require("../src/client/Phone/Kit")

local E = roblox.Enum
local V2 = roblox.Vector2

local MODULES: { [string]: any } = {
	Achievements = require("../src/shared/Config/Achievements"),
	NPCs = require("../src/shared/Config/NPCs"),
	CompanyPages = require("../src/shared/Util/CompanyPages"),
	PropertyPages = require("../src/shared/Util/PropertyPages"),
	ActionBar = require("../src/client/Phone/ActionBar"),
	BusinessView = require("../src/client/Phone/BusinessView"),
	CallPage = require("../src/client/Phone/CallPage"),
	PropertyView = require("../src/client/Phone/PropertyView"),
}
local realFormat = require("../src/shared/Util/Format")
-- (Lune has no DateTime: the days are worked out here, as Roblox writes them)
local Format = setmetatable({
	date = function(at: number, long: boolean?): string
		return if at <= 0 then "" else (os.date(if long then "!%B %d, %Y" else "!%b %d", at):gsub(" 0", " "))
	end,
}, { __index = realFormat })
MODULES.Format = Format

-- Roblox's signals on what's drawn. (Lune takes each only once, so they serve whichever phone is in use.)
local using: any = nil
local boxes: { [any]: { [string]: { (...any) -> () } } } = setmetatable({}, { __mode = "k" }) :: any
local function connects(list: { (...any) -> () }): any
	return {
		Connect = function(_, fn)
			table.insert(list, fn)
			return { Disconnect = function() end }
		end,
	}
end
local function ofBox(inst: any, name: string): { (...any) -> () }
	boxes[inst] = boxes[inst] or {}
	boxes[inst][name] = boxes[inst][name] or {}
	return boxes[inst][name]
end
for _, name in { "Focused", "FocusLost" } do
	roblox.implementProperty("TextBox", name, function(box)
		return connects(ofBox(box, name))
	end, function() end)
end
roblox.implementMethod("TextBox", "CaptureFocus", function(box)
	using.focus(box)
end)
for _, class in { "TextBox", "ScrollingFrame", "ScreenGui" } do
	roblox.implementMethod(class, "GetPropertyChangedSignal", function(inst, name)
		return connects(ofBox(inst, name))
	end)
end

-- options: layout (PhoneLayout's), rail, screen (the game's), off (the switch), medal (it has its picture)
return function(server: any, options: { [string]: any }?): any
	local o = options or {}
	local L = o.layout or PhoneLayout.choose(false, 1280, 720, false)
	local rail = o.rail or 0
	local width = L.w - (if L.full then 0 else 24) - rail - 28
	local height = L.h - (if L.full then 0 else 24) - (if rail > 0 then 6 else 112)
	local p: any = {
		server = server,
		open = false,
		appId = nil,
		toasts = {}, -- on the phone
		said = {}, -- under the job card
		calls = {},
		dot = false,
		renders = 0,
		width = width,
		height = height,
		screen = o.screen or { width = 852, height = 335 },
		position = roblox.Vector3.new(0, 5, 0),
	}
	local taps: { [any]: () -> () } = {}
	local delayed: { () -> () } = {}
	local waiting: { thread } = {}
	local signals: { [string]: { (...any) -> () } } = {}
	using = p
	local task = {
		spawn = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		delay = function(_, fn)
			table.insert(delayed, fn)
		end,
		defer = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		wait = function()
			table.insert(waiting, coroutine.running())
			return coroutine.yield()
		end,
	}
	local function signal(name: string): any
		signals[name] = signals[name] or {}
		return connects(signals[name])
	end
	local function fire(name: string, ...)
		for _, fn in table.clone(signals[name] or {}) do
			fn(...)
		end
	end

	local kitEnv = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = V2,
		Enum = E,
		ColorSequence = roblox.ColorSequence,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		NumberSequence = roblox.NumberSequence,
		NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
		connect = function(inst, event, fn)
			if event == "Activated" then
				taps[inst] = fn
			end
		end,
		tween = function(inst, _, props)
			for k, v in props do
				inst[k] = v
			end
		end,
	}
	local plain = RealKit.new(kitEnv, {})
	local playerGui = roblox.Instance.new("Folder")
	local player = {
		DisplayName = "RiverOak22",
		PlayerGui = playerGui,
		Character = {
			FindFirstChild = function()
				return if p.position then { Position = p.position } else nil
			end,
		},
		GetAttributeChangedSignal = function(_, name)
			return signal(`attribute {name}`)
		end,
		WaitForChild = function()
			return playerGui
		end,
	}
	local keyboard = {
		OnScreenKeyboardVisible = false,
		OnScreenKeyboardPosition = V2.new(0, 0),
		GetPropertyChangedSignal = function(_, name)
			return signal(name)
		end,
	}
	local inset = {
		GetGuiInset = function()
			return V2.new(0, 36), V2.new(0, 0)
		end,
	}
	local find: { [string]: any } = {
		Levels = setmetatable({ COMPANIES = if o.off then nil else true }, { __index = Levels }),
		Net = {
			func = function(name)
				return {
					InvokeServer = function(_, ...)
						if p.broken then
							error("no connection")
						end
						if name == "GetCompany" then
							return server.view()
						end
						if p.slow then -- the answer comes when the test says so (p.answer)
							table.insert(waiting, coroutine.running())
							p.slow = coroutine.running()
							coroutine.yield()
						end
						local result = server.act(...)
						if not p.bare then
							return result
						end
						result.view = nil
						return result
					end,
				}
			end,
			event = function(name)
				return { OnClientEvent = signal(name) }
			end,
		},
		Kit = {
			new = function(_, opts)
				return RealKit.new(kitEnv, opts)
			end,
		},
		HudController = {
			Say = function(message)
				table.insert(p.said, message)
			end,
		},
		Medal = {
			new = function(_, medal, size, locked)
				local m = plain.make("Frame", {
					Name = "Medal",
					Size = roblox.UDim2.fromOffset(size, math.floor(size * 1.25)),
					BackgroundTransparency = 1,
				})
				m:SetAttribute("Medal", medal.id)
				m:SetAttribute("Locked", locked == true)
				return m
			end,
		},
		NavigationController = {
			setDirections = function(at, name, radius)
				p.directions = { at = at, name = name, radius = radius }
			end,
		},
	}
	if o.medal then
		find.Achievements = { LIST = { { id = "FirstCompany", name = "Open for Business" } } }
	end
	for name, module in MODULES do
		find[name] = find[name] or module
	end
	local function path(name: string): any
		return setmetatable({ name = name }, {
			__index = function(_, key)
				return path(key)
			end,
		})
	end
	local pages = luau.load(fs.readFile("src/client/Controllers/BusinessApp.luau"), {
		debugName = "BusinessApp",
		environment = {
			game = {
				GetService = function(_, service)
					return if service == "Players"
						then { LocalPlayer = player }
						elseif service == "UserInputService" then keyboard
						elseif service == "GuiService" then inset
						else path(service)
				end,
			},
			script = path("script"),
			require = function(at)
				local found = find[at.name]
				assert(found, `BusinessApp needs {at.name}`)
				return found
			end,
			Instance = roblox.Instance,
			Vector2 = V2,
			Vector3 = roblox.Vector3,
			UDim2 = roblox.UDim2,
			Color3 = roblox.Color3,
			Enum = E,
			task = task,
		},
	})()
	p.pages = pages

	------------------------------------------------------------------------------------------------
	-- The phone around it
	------------------------------------------------------------------------------------------------
	local view = roblox.Instance.new("Frame")
	view.Name = "App"
	view.Size = roblox.UDim2.fromOffset(width + 28 + rail, height + (if rail > 0 then 6 else 112))
	view.Parent = playerGui
	local body = roblox.Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.Position = roblox.UDim2.fromOffset(rail, if rail > 0 then 6 else 86) -- (PhoneController's)
	body.Size = if rail > 0 then roblox.UDim2.new(1, -rail, 1, -6) else roblox.UDim2.new(1, 0, 1, -112)
	body.AbsoluteSize = V2.new(width + 28, height)
	body.Parent = view
	p.view, p.body = view, body
	local function render()
		if p.open and p.appId == "Business" then
			p.renders += 1
			for _, child in body:GetChildren() do
				child:Destroy()
			end
			pages.draw(body)
		end
	end
	function p.start()
		p.open, p.appId = true, "Business"
		pages.reset()
		render()
	end
	pages.init({
		renderApp = render,
		scrollTop = function() end,
		appId = function()
			return p.appId
		end,
		appView = view,
		header = function(title)
			p.header = title
		end,
		card = function(parent, order, title, line)
			local c = plain.make("Frame", { Name = "Card", LayoutOrder = order, Parent = parent })
			for i, words in { title, line } do
				plain.text("Body", { Text = words, LayoutOrder = i, Parent = c })
			end
			return c
		end,
		showToast = function(message)
			table.insert(p.toasts, message)
		end,
		isOpen = function()
			return p.open
		end,
		close = function()
			if p.open then
				p.open, p.appId = false, nil
				pages.hide()
			end
		end,
		openPhone = function()
			p.start()
		end,
		width = function()
			return p.width
		end,
		calls = function()
			return p.calls
		end,
		districtName = function()
			return "Westbridge"
		end,
		setDot = function(on)
			p.dot = on
		end,
		-- PhoneController's overCall: nothing while a customer rings, or driving
		overCall = function(draw, _, gone)
			if p.calls.ringing or p.call or p.role then
				return nil
			end
			local screen = roblox.Instance.new("Frame")
			local size = {
				width = L.w - (if L.full then 0 else 24),
				height = L.h - (if L.full then 0 else 24),
			}
			screen.Size = roblox.UDim2.fromOffset(size.width, size.height)
			local call = { screen = screen, gone = gone }
			draw(screen, size)
			p.call = call
			return function(keepUp)
				if p.call == call then
					p.call = nil
					p.open = keepUp == true
				end
			end
		end,
	})
	p.desk, p.paper = playerGui:FindFirstChild("BusinessDesk"), playerGui:FindFirstChild("BusinessLicense")
	for _, gui in { p.desk, p.paper } do
		gui.AbsoluteSize = V2.new(p.screen.width, p.screen.height)
	end
	function p.back(): boolean
		local went = pages.back()
		if went then
			render()
		end
		return went
	end

	------------------------------------------------------------------------------------------------
	-- What a player does and sees
	------------------------------------------------------------------------------------------------
	local seen = 0
	function p.catchUp()
		while seen < #server.sent do
			seen += 1
			local one = server.sent[seen]
			if one.name == "JobUpdate" then
				local info = one.args[1]
				p.calls.active = if info then { npcId = info.npcId, jobId = info.jobId } else nil
			end
			fire(one.name, table.unpack(one.args, 1, one.args.n))
		end
	end
	function p.pass()
		local threads, later = waiting, delayed
		waiting, delayed = {}, {}
		for _, thread in threads do
			coroutine.resume(thread)
		end
		for _, fn in later do
			fn()
		end
		p.catchUp()
	end
	function p.answer()
		local thread = p.slow
		p.slow = nil
		table.remove(waiting, table.find(waiting, thread) :: number)
		coroutine.resume(thread)
		p.catchUp()
	end
	function p.ring(state: any?)
		p.calls.ringing = state
		if state and p.call then
			local other = p.call
			p.call = nil
			other.gone()
		end
		fire("CallUpdate", { ringing = state, active = p.calls.active })
	end
	function p.onJob(active: any?)
		p.calls.active = active
		fire("CallUpdate", { active = active })
	end
	function p.drive(role: string?)
		p.role = role
		if role and p.call then
			local other = p.call
			p.call = nil
			other.gone()
		end
		fire("attribute DrivingRole")
	end
	local function onScreen(): { any }
		local out = {}
		for _, gui in { p.paper, p.desk } do
			if gui.Enabled then
				table.insert(out, gui)
			end
		end
		if p.call then
			table.insert(out, p.call.screen)
		elseif p.open then
			table.insert(out, view)
		end
		return out
	end
	p.onScreen = onScreen
	function p.words(root: any?): { string }
		local out = {}
		for _, at in if root then { root } else onScreen() do
			for _, d in at:GetDescendants() do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.Visible then
					table.insert(out, d.Text)
				end
			end
		end
		return out
	end
	function p.says(words: string, root: any?): boolean
		return table.concat(p.words(root), "\n"):find(words, 1, true) ~= nil
	end
	local function buttonFor(what: string): any
		local found, fewest = nil, math.huge
		for _, at in onScreen() do
			for _, d in at:GetDescendants() do
				if d:IsA("TextButton") and taps[d] and #d:GetDescendants() < fewest then
					if
						d.Name == what
						or d.Parent.Name == what -- (a call's round button, with its words under it)
						or d.Text == what
						or table.find(p.words(d), what)
					then
						found, fewest = d, #d:GetDescendants()
					end
				end
			end
		end
		return found
	end
	function p.can(what: string): boolean
		return buttonFor(what) ~= nil
	end
	function p.tap(what: string)
		local found = buttonFor(what)
		assert(found, `nothing to tap called {what}; the screen says: {table.concat(p.words(), " | ")}`)
		taps[found]()
		p.catchUp()
	end
	-- the name's box: a tap in it, letters, and a tap beside it (or Enter)
	function p.box(): any
		for _, at in onScreen() do
			local box = at:FindFirstChildWhichIsA("TextBox", true)
			if box then
				return box
			end
		end
		return nil
	end
	local focused: any = nil
	function p.focus(box: any?)
		focused = box or p.box()
		for _, fn in table.clone(ofBox(focused, "Focused")) do
			fn()
		end
	end
	function p.letters(typed: string)
		local box = focused
		box.Text = typed
		local before
		repeat
			before = box.Text
			for _, fn in table.clone(ofBox(box, "Text")) do
				fn()
			end
		until box.Text == before
	end
	function p.done()
		local box = focused
		focused = nil
		for _, fn in table.clone(ofBox(box, "FocusLost")) do
			fn(true)
		end
		p.catchUp()
	end
	function p.type(typed: string)
		p.focus()
		p.letters(typed)
		p.done()
	end
	function p.keyboard(y: number?)
		keyboard.OnScreenKeyboardVisible = y ~= nil
		keyboard.OnScreenKeyboardPosition = V2.new(0, y or 0)
		fire("OnScreenKeyboardVisible")
	end
	function p.toast(): string?
		return p.toasts[#p.toasts]
	end
	function p.notice(): string?
		return p.said[#p.said]
	end
	p.fire = fire
	p.taps = taps
	return p
end
