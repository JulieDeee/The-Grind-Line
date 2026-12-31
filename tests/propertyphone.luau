-- A phone with the whole properties' pages on it, off Studio (Department 12): the real PropertyApp, Grind Line
-- app and call history, and the real call screen and driving strip cut out of PhoneController, on Gameplay's
-- real server code (the town in tests/run.luau). Only the phone's frame and the way there are stand-ins.
--
-- Used by tests/propertypages.luau, and by the pictures of the pages.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local RealKit = require("../src/client/Phone/Kit")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")

local E = roblox.Enum
local V2 = roblox.Vector2

-- Phone modules that need nothing of Roblox's; everything in src/shared comes from the server's own world, so
-- both sides read the same config with Level 15 open.
local PHONE: { [string]: any } = {
	CallHistory = require("../src/client/Phone/CallHistory"),
	CallPage = require("../src/client/Phone/CallPage"),
	Places = require("../src/client/Phone/Places"),
	PropertyView = require("../src/client/Phone/PropertyView"),
}
local THEME = {
	Colors = {
		Emerald = roblox.Color3.fromRGB(16, 185, 129),
		EmeraldDark = roblox.Color3.fromRGB(5, 150, 105),
		Navy = roblox.Color3.fromRGB(15, 27, 45),
		Gold = roblox.Color3.fromRGB(245, 184, 61),
		White = roblox.Color3.fromRGB(255, 255, 255),
		OffWhite = roblox.Color3.fromRGB(244, 246, 248),
		Danger = roblox.Color3.fromRGB(239, 68, 68),
	},
	Fonts = {
		Medium = E.Font.BuilderSansMedium,
		Bold = E.Font.BuilderSansBold,
		Heavy = E.Font.BuilderSansExtraBold,
	},
}

-- world: Gameplay's town (propertyWorld), me: the player in it.
-- options: layout (PhoneLayout's), width, height (a page's), left (the bigger phone's rail), screen (the
--   game's, for the desk and the strip), measure (tests/run.luau's widths of Builder Sans)
return function(world: any, me: any, options: { [string]: any }): any
	local o = options
	local L = o.layout or PhoneLayout.choose(false, 1280, 720, false)
	local bezel = if L.full then 0 else 24
	local p: any = {
		toasts = {},
		sent = {},
		open = false,
		appId = nil,
		layout = L,
		calls = { recent = {} },
		screen = o.screen or { width = 852, height = 335 },
	}
	local taps: { [any]: () -> () } = {}
	local delayed: { () -> () } = {}
	local waiting: { thread } = {}
	local signals: { [string]: { (...any) -> () } } = {}
	local task = {
		spawn = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		delay = function(_, fn)
			table.insert(delayed, fn)
		end,
		wait = function()
			table.insert(waiting, coroutine.running())
			return coroutine.yield()
		end,
	}
	local function signal(name: string): any
		signals[name] = signals[name] or {}
		return {
			Connect = function(_, fn)
				table.insert(signals[name], fn)
				return { Disconnect = function() end }
			end,
		}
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
	-- PhoneController's own `make`, `corner` and `text`; a button there connects its own Activated
	local function make(class: string, props: any, children: any?): any
		return plain.make(class, props, children)
	end
	local function corner(radius: number): any
		return plain.corner(radius)
	end
	local function text(props: any): any
		local base = {
			BackgroundTransparency = 1,
			TextColor3 = THEME.Colors.White,
			Font = THEME.Fonts.Bold,
			TextSize = 14,
		}
		for k, v in props do
			base[k] = v
		end
		return make("TextLabel", base)
	end
	local function measured(words: string, size: number, font: any, bounds: any): any
		local heavy = string.find(font.Name, "Extra") ~= nil
		local lines, widest = 0, 0
		for _, paragraph in string.split(words, "\n") do
			local now = ""
			for _, word in string.split(paragraph, " ") do
				local longer = if now == "" then word else `{now} {word}`
				if now ~= "" and o.measure(longer, size, heavy) > bounds.X then
					widest = math.max(widest, o.measure(now, size, heavy))
					lines += 1
					now = word
				else
					now = longer
				end
			end
			widest = math.max(widest, o.measure(now, size, heavy))
			lines += 1
		end
		return V2.new(widest, lines * math.ceil(size * 1.2))
	end
	p.measured = measured
	local TextService = {
		GetTextSize = function(_, words, size, font, bounds)
			return measured(words, size, font, bounds)
		end,
	}

	local playerGui = roblox.Instance.new("Folder")
	local player = {
		GetAttribute = function(_, name)
			return if name == "DrivingRole" then p.role else nil
		end,
		GetAttributeChangedSignal = function(_, name)
			return signal(`attribute {name}`)
		end,
		WaitForChild = function()
			return playerGui
		end,
	}
	setmetatable(player :: any, {
		__index = function(_, key)
			return if key == "Character" then me.Character else nil
		end,
	})
	local net = {
		func = function(name)
			return {
				InvokeServer = function(_, ...)
					table.insert(p.sent, table.concat({ name, ... }, " "))
					if p.broken then
						error("no connection")
					end
					local result = world.ask(me, name, ...)
					p.catchUp()
					return result
				end,
			}
		end,
		event = function(name)
			return {
				OnClientEvent = signal(name),
				FireServer = function(_, ...)
					table.insert(p.sent, table.concat({ name, ... }, " "))
					world.send(me, name, ...)
				end,
			}
		end,
	}
	local controllers: { [string]: any } = {
		Kit = {
			new = function(_, opts)
				return RealKit.new(kitEnv, opts)
			end,
		},
		Theme = THEME,
		Net = net,
		BusinessApp = {
			stopCard = function(_, _, npcId) -- (a stop of the player's own company: tests/companypages.luau)
				p.companyStop = npcId
			end,
		},
		NavigationController = {
			setDirections = function(at, name)
				p.directions = { at = at, name = name }
			end,
		},
	}
	local function path(name: string, folder: string?): any
		return setmetatable({ name = name, folder = folder }, {
			__index = function(_, key)
				return path(key, name)
			end,
		})
	end
	local function find(at: any): any
		local found = controllers[at.name] or PHONE[at.name]
		return found or world.require(`src/Shared/{at.folder}/{at.name}`)
	end
	local environment = {
		game = {
			GetService = function(_, service)
				if service == "Players" then
					return { LocalPlayer = player }
				elseif service == "Workspace" then
					return {
						GetServerTimeNow = function()
							return os.time()
						end,
					}
				end
				return path(service)
			end,
		},
		script = path("script"),
		require = find,
		Instance = roblox.Instance,
		Vector2 = V2,
		Vector3 = roblox.Vector3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Color3 = roblox.Color3,
		ColorSequence = roblox.ColorSequence,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		Enum = E,
		task = task,
	}
	local function load(name: string): any
		return luau.load(
			fs.readFile(`src/client/Controllers/{name}.luau`),
			{ debugName = name, environment = environment }
		)()
	end
	local pages = load("PropertyApp")
	controllers.PropertyApp = pages
	local grindLine = load("GrindLineApp")
	p.pages, p.grindLine = pages, grindLine

	------------------------------------------------------------------------------------------------
	-- PhoneController's call screen and driving strip, as they are in the file
	------------------------------------------------------------------------------------------------
	local source = fs.readFile("src/client/Controllers/PhoneController.luau"):gsub("\r\n", "\n")
	local function part(from: string, to: string): string
		local a = source:find(from, 1, true)
		local b = a and source:find(to, a :: number, true)
		assert(a and b, `PhoneController has "{from}"`)
		return source:sub(a, b - 1)
	end
	local ui: { [string]: any } = { ringtone = { SoundId = "" } }
	ui.gui = { AbsoluteSize = V2.new(p.screen.width, p.screen.height) }
	local strip = roblox.Instance.new("Frame")
	strip.Name = "Strip"
	local state = { open = false, h = L.h, layout = L }
	local ring: any = { id = nil }
	local shared: any = {
		ui = ui,
		state = state,
		ring = ring,
		text = text,
		corner = corner,
		make = function(class, props, children)
			if props.Parent == ui.gui then
				props.Parent = strip -- (the screen itself)
			end
			return make(class, props, children)
		end,
		C = THEME.Colors,
		Theme = THEME,
		TextService = TextService,
		task = {
			spawn = function() end, -- (the ringing itself: nothing here looks at it)
		},
		BODY = roblox.Color3.fromRGB(11, 19, 32),
		BEZEL = 12,
		vibrate = false,
		PropertyView = PHONE.PropertyView,
		PropertyPages = world.require("src/Shared/Util/PropertyPages"),
		callKit = plain,
		Format = world.require("src/Shared/Util/Format"),
		DogWalks = world.config("DogWalks"),
		Districts = world.config("Districts"),
		Places = PHONE.Places,
		NPCs = world.config("NPCs"),
		Jobs = world.config("Jobs"),
		Items = world.config("Items"),
		player = player,
		statusBar = function() end,
		holdToasts = function() end,
		setOpen = function(open)
			state.open = open
		end,
		respond = function(action)
			p.answered = action
		end,
		initials = function(name)
			return name:sub(1, 1)
		end,
		portraitColor = function()
			return THEME.Colors.OffWhite
		end,
	}
	for name, value in environment do
		shared[name] = shared[name] or value
	end
	local show, build = luau.load(
		"local layoutCall: (wide: boolean) -> ()\n"
			.. part("local function jobTime(seconds: number)", "local function hideCall()")
			.. part("local function driving(): boolean", "-- New call state from the server.")
			.. part("local function buildCallView(screen: Instance)", "\n----------------")
			.. "\nreturn showCall, buildCallView\n",
		{ debugName = "the call screen", environment = shared }
	)()
	local callScreen = roblox.Instance.new("Frame")
	callScreen.Name = "Screen"
	callScreen.Size = roblox.UDim2.fromOffset(L.w - bezel, L.h - bezel)
	build(callScreen)
	-- (and its notice, on the same screen: p.say shows one)
	local buildToast, fitToast = luau.load(
		"local function buildToast(screen: Instance)\n"
			.. part("ui.toast = make(", "-- Drag the top edge down")
			.. "\nend\n"
			.. part("local function fitToast()", "-- Shows the next notice from the queue")
			.. "\nreturn buildToast, fitToast\n",
		{ debugName = "the notice", environment = shared }
	)()
	local noticeScreen = roblox.Instance.new("Frame")
	noticeScreen.Size = callScreen.Size
	buildToast(noticeScreen)
	function p.say(words: string): (any, boolean)
		ui.toastText.Text = words
		ui.toast.Visible = true
		return ui.toast, fitToast()
	end
	p.ui, p.callScreen, p.strip = ui, callScreen, strip
	p.showCall = show

	------------------------------------------------------------------------------------------------
	-- The phone around them
	------------------------------------------------------------------------------------------------
	local view = roblox.Instance.new("Frame")
	view.Name = "App"
	local body = roblox.Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.Parent = view
	local rail = o.left or 0
	local width, height = o.width or 248, o.height or 334
	body.Position = roblox.UDim2.fromOffset(rail, if rail > 0 then 6 else 86) -- (PhoneController's)
	body.Size = if rail > 0 then roblox.UDim2.new(1, -rail, 1, -6) else roblox.UDim2.new(1, 0, 1, -112)
	view.Size = roblox.UDim2.fromOffset(width + 28 + rail, height + (if rail > 0 then 6 else 112))
	p.view, p.body, p.header = view, body, { title = "Grind Line" }
	function p.render()
		for _, child in body:GetChildren() do
			child:Destroy()
		end
		grindLine.app.draw(body)
	end
	local function card(parent, order, title, line, dark: boolean?)
		local C = THEME.Colors
		local c = make("Frame", {
			Name = if dark then "DarkCard" else "Card",
			LayoutOrder = order,
			Size = roblox.UDim2.fromScale(1, 0),
			AutomaticSize = E.AutomaticSize.Y,
			BackgroundColor3 = if dark then C.Navy else C.White,
			Parent = parent,
		}, { corner(14), plain.padding(10, 12), plain.list(2) })
		for i, words in { title, line } do
			text({
				LayoutOrder = i,
				Size = roblox.UDim2.new(1, 0, 0, if i == 1 then 20 else 16),
				AutomaticSize = E.AutomaticSize.Y,
				Text = words,
				Font = if i == 1 then THEME.Fonts.Bold else THEME.Fonts.Medium,
				TextSize = if i == 1 then 15 else 13,
				TextColor3 = if dark
					then (if i == 1 then C.Gold else C.OffWhite)
					else (if i == 1 then C.Navy else roblox.Color3.fromRGB(81, 98, 122)),
				TextWrapped = true,
				TextXAlignment = E.TextXAlignment.Left,
				Parent = c,
			})
		end
		return c
	end
	local context = {
		make = make,
		corner = corner,
		text = text,
		card = card,
		darkCard = function(parent, order, title, line)
			return card(parent, order, title, line, true)
		end,
		sectionTitle = function(parent, order, title)
			return text({
				Name = "Section",
				LayoutOrder = order,
				Size = roblox.UDim2.new(1, 0, 0, 18),
				Text = string.upper(title),
				TextColor3 = roblox.Color3.fromRGB(81, 98, 122),
				TextSize = 12,
				TextXAlignment = E.TextXAlignment.Left,
				Parent = parent,
			})
		end,
		showToast = function(words)
			table.insert(p.toasts, words)
		end,
		renderApp = function()
			if p.open and p.appId == "GrindLine" then
				p.render()
			end
		end,
		appId = function()
			return p.appId
		end,
		calls = function()
			return p.calls
		end,
		payments = function()
			return p.payments or {}
		end,
		stars = function()
			return 214
		end,
		level = function()
			return 15
		end,
		districtName = function()
			return "Westbridge"
		end,
		markCallsSeen = function() end,
		scrollTop = function() end,
		appView = view,
		rail = function()
			return rail
		end,
		close = function()
			p.open = false
		end,
		-- PhoneController's overCall: nothing while a customer rings, or driving
		overCall = function(draw, _, gone)
			if p.calls.ringing or p.call or p.role == "Driver" then
				return nil
			end
			local screen = roblox.Instance.new("Frame")
			local size = { width = L.w - bezel, height = L.h - bezel }
			screen.Size = roblox.UDim2.fromOffset(size.width, size.height)
			local call = { screen = screen, gone = gone }
			call.root, call.tick = draw(screen, size)
			p.call, p.open = call, true
			return function()
				if p.call == call then
					p.call = nil
				end
			end
		end,
	}

	-- What the server has sent since: to the pages, and the call screen when it rings.
	local seen = 0
	function p.catchUp()
		while seen < #world.sent do
			seen += 1
			local one = world.sent[seen]
			if one.player == nil or one.player == me then
				if one.name == "CallUpdate" then
					p.calls = table.clone(one.args[1]) -- (a copy, as over the network)
					local call = p.calls.ringing
					if call and ring.id ~= call.id then
						if p.call then -- (theirs comes first)
							local other = p.call
							p.call = nil
							other.gone()
						end
						ring.id, state.open = call.id, p.open
						show(call)
					elseif not call then
						ring.id = nil
						ui.callView.Visible = false
					end
				end
				fire(one.name, table.unpack(one.args, 1, one.args.n))
			end
		end
	end
	grindLine.init(context)
	pages.init(context)
	p.gui = playerGui:FindFirstChildOfClass("ScreenGui")
	if p.gui then
		p.gui.AbsoluteSize = V2.new(p.screen.width, p.screen.height)
	end
	p.catchUp()

	------------------------------------------------------------------------------------------------
	-- What a player does and sees
	------------------------------------------------------------------------------------------------

	-- time passes, on the server and here
	function p.pass(seconds: number)
		world.advance(seconds)
		p.catchUp()
		local threads, later = waiting, delayed
		waiting, delayed = {}, {}
		for _, thread in threads do
			coroutine.resume(thread)
		end
		for _, fn in later do
			fn()
		end
	end
	function p.start()
		p.open, p.appId = true, "GrindLine"
		grindLine.app.show()
		p.render()
	end
	local function onScreen(): { any }
		local out = {}
		if p.gui and p.gui.Enabled then
			table.insert(out, p.gui)
		end
		if p.call then
			table.insert(out, p.call.screen)
		elseif p.open then
			table.insert(out, view)
		end
		return out
	end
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
	function p.tap(what: string)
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
		assert(found, `nothing to tap called {what}; the screen says: {table.concat(p.words(), " | ")}`)
		taps[found]()
		p.catchUp()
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
	function p.toast(): string?
		return p.toasts[#p.toasts]
	end
	return p
end
