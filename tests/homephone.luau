-- A phone with the home buying pages in it, off Studio (Department 12): the real HomeApp and HomesApp and
-- everything they draw with, on Gameplay's real HomeService, HomeBuyingService and HomeSave (the bench in
-- tests/run.luau), and the real InventoryService for furniture. Only the game world is a stand-in: where
-- the player stands, what's on the walls, the way there, and the phone around the app.
--
-- Used by tests/homepages.luau, and by the pictures of the pages.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Achievements = require("../src/shared/Config/Achievements")
local Homes = require("../src/shared/Config/Homes")
local Interiors = require("../src/shared/Config/Interiors")
local Items = require("../src/shared/Config/Items")
local Levels = require("../src/shared/Config/Levels")
local Lifestyle = require("../src/shared/Config/Lifestyle")
local RealKit = require("../src/client/Phone/Kit")
local Inventory = require("../src/server/Data/Inventory")
local HomePlans = require("../src/shared/Config/HomePlans") -- Residential's rooms and places

local E = roblox.Enum

local modules: { [string]: any } = {
	Achievements = Achievements,
	Districts = require("../src/shared/Config/Districts"),
	Homes = Homes,
	HomePlans = HomePlans,
	Interiors = Interiors,
	Items = Items,
	Levels = Levels,
	Lifestyle = Lifestyle,
	Realty = require("../src/shared/Config/Realty"),
	Format = require("../src/shared/Util/Format"),
	HomeBuying = require("../src/shared/Util/HomeBuying"),
	HomeLayout = require("../src/shared/Util/HomeLayout"),
	HomeView = require("../src/shared/Util/HomeView"),
	InteriorRecord = require("../src/shared/Util/InteriorRecord"),
	ActionBar = require("../src/client/Phone/ActionBar"),
	FloorPlan = require("../src/client/Phone/FloorPlan"),
	HomeBars = require("../src/client/Phone/HomeBars"),
	HomesView = require("../src/client/Phone/HomesView"),
	Theme = {
		Colors = setmetatable({}, {
			__index = function(_, name)
				return if name == "White"
					then roblox.Color3.new(1, 1, 1)
					else roblox.Color3.fromRGB(15, 27, 45)
			end,
		}),
		Fonts = {
			Heavy = E.Font.BuilderSansExtraBold,
			Bold = E.Font.BuilderSansBold,
			Medium = E.Font.BuilderSansMedium,
		},
	},
}

-- What a Roblox path is, for `require` and for a module that may not be there yet.
local function path(name: string, absent: { [string]: boolean }): any
	return setmetatable({ name = name }, {
		__index = function(_, key)
			if key == "FindFirstChild" or key == "WaitForChild" then
				return function(_, child)
					return if absent[child] then nil else path(child, absent)
				end
			end
			return path(key, absent)
		end,
	})
end

-- server: Gameplay's `homeServer()`, with the player's save in `server.data`.
-- options: width, height (the page, design px), screen { width, height } and touch (the game's screen),
--   absent (modules that aren't in the game yet), world (what HomesApp.setWorld gets), source (another
--   HomeApp to load), picture (how a product's picture is drawn)
return function(server: any, options: { [string]: any }?): any
	local o = options or {}
	local p: any = {
		server = server,
		data = server.data,
		width = o.width or 248,
		toasts = {},
		sent = {}, -- every request, in short
		header = nil, -- { title, note, money }
		open = true,
		appId = "Home",
		driving = false,
		standing = nil, -- the home the player stands in
		paints = {}, -- what was shown on the walls, in order
		pieces = {}, -- and the pieces previewed
		directions = nil,
		renders = 0,
		medals = 0,
	}
	local taps: { [any]: () -> () } = {}
	local later: { () -> () } = {} -- task.defer
	local delayed: { { seconds: number, fn: () -> () } } = {}
	local waiting: { thread } = {}
	local signals: { [string]: { (...any) -> () } } = {}
	p.taps, p.delayed = taps, delayed

	local task = {
		spawn = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		defer = function(fn)
			table.insert(later, fn)
		end,
		delay = function(seconds, fn)
			table.insert(delayed, { seconds = seconds, fn = fn })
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
	p.fire = fire

	local kitEnv = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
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
	p.env = kitEnv
	local plain = RealKit.new(kitEnv, {})
	local playerGui = roblox.Instance.new("Folder")
	local player = {
		Character = {
			FindFirstChild = function()
				return if p.position then { Position = p.position } else nil
			end,
		},
		GetAttribute = function(_, name)
			return if name == "Cash" then p.data.Cash else nil
		end,
		GetAttributeChangedSignal = function(_, name)
			return signal(`attribute {name}`)
		end,
		WaitForChild = function()
			return playerGui
		end,
	}

	-- furniture is bought from the real InventoryService
	local services: any = {
		Parent = { Data = { Inventory = Inventory } },
		EconomyService = { logTransaction = function() end, sendHistory = function() end },
		HomeService = server.home,
		MetricsService = { cashOut = function() end },
		PlayerDataService = {
			get = function()
				return server.data
			end,
			update = function(_, change)
				change(server.data)
				return true
			end,
		},
	}
	local levelsHere = setmetatable({
		ofData = function(data: any): any
			return { level = data.TestLevel }
		end,
	}, { __index = Levels })
	local selling = luau.load(fs.readFile("src/server/Services/InventoryService.luau"), {
		debugName = "InventoryService",
		environment = {
			game = {
				GetService = function()
					return {
						Shared = {
							Config = { Homes = Homes, Items = Items, Levels = levelsHere },
							Net = {
								event = function()
									return { FireClient = function() end }
								end,
							},
							Util = {
								ClassicFit = { blocks = function() end },
								OwnClothes = { hides = function() end },
								Format = modules.Format,
								RateLimiter = { new = function() end },
							},
						},
					}
				end,
			},
			script = { Parent = services },
			require = function(module)
				return module
			end,
			task = task,
		},
	})()

	local home: any = { listeners = {} }
	local function changed()
		for _, fn in home.listeners do
			fn()
		end
	end
	local previewing: string? = nil
	home.module = {
		snapshot = function()
			return p.snapshot
		end,
		onChanged = function(fn)
			table.insert(home.listeners, fn)
		end,
		homePosition = function(id)
			return if o.noWay then nil else roblox.Vector3.new(1, 0, 0)
		end,
		isHome = function(id)
			return p.standing == id
		end,
		previewing = function()
			return previewing
		end,
		preview = function(itemId, placeId, homeId)
			local id = homeId or p.snapshot.current
			local place = placeId or modules.HomeLayout.placesFor(Homes.get(id), Lifestyle.get(itemId))[1]
			if not place then
				return nil -- (as the real one: this home has no place for it)
			end
			previewing = itemId
			table.insert(p.pieces, `{id} {place} {itemId}`)
			changed()
			return place
		end,
		endPreview = function()
			if previewing then
				previewing = nil
				table.insert(p.pieces, "ended")
				changed()
			end
		end,
		tryInterior = function(homeId, record)
			table.insert(p.paints, { home = homeId, record = record })
			changed()
		end,
	}
	-- the server's answer on its way: the home first, then the page
	local function catchUp()
		if server.sent ~= p.snapshot then
			p.snapshot = server.sent
			fire("attribute Cash")
			changed()
		end
	end
	p.catchUp = catchUp

	local controllers: { [string]: any } = {
		Kit = {
			new = function(_, opts)
				p.kit = RealKit.new(kitEnv, opts)
				return p.kit
			end,
		},
		HomeController = home.module,
		Medal = {
			new = function(place, medal, size, locked)
				p.medals += 1
				local m = plain.make("Frame", {
					Name = "Medal",
					Size = roblox.UDim2.fromOffset(size, math.floor(size * 1.25)),
					BackgroundTransparency = 1,
					Parent = place,
				})
				m:SetAttribute("Medal", medal.id)
				m:SetAttribute("Size", size)
				m:SetAttribute("Locked", locked == true)
				return m
			end,
		},
		NavigationController = {
			setDirections = function(at, name)
				p.directions, p.trail = if at then name else nil, at
			end,
			directionsTo = function()
				return p.directions
			end,
		},
		ShopApps = {
			ownsItem = function(id)
				return Inventory.owns(p.data, Items.get(id) :: any)
			end,
			count = function(id)
				return if Inventory.owns(p.data, Items.get(id) :: any)
					then math.max(Inventory.copies(p.data, id), 1)
					else 0
			end,
			isArranging = function()
				return p.arranging == true
			end,
			setInventory = function() end,
			buttonColor = function() end,
			stopArranging = function() end,
			setHome = function(home)
				p.atHome = home
			end,
			picture = function(place, item, size, props)
				local image = plain.make("ImageLabel", {
					Name = "Picture",
					Size = size,
					LayoutOrder = props.order,
					BackgroundTransparency = 1,
					Image = `item://{item.id}`,
					Parent = place,
				})
				return image
			end,
		},
		Net = {
			func = function(name)
				return {
					InvokeServer = function(_, ...)
						local args = table.pack(...)
						local short = { name }
						for i = 1, args.n do
							local a = args[i]
							if type(a) == "table" then
								local parts = {}
								for k, v in a do
									table.insert(parts, `{k}={v}`)
								end
								table.sort(parts)
								a = `\{{table.concat(parts, " ")}}`
							end
							table.insert(short, tostring(a))
						end
						if name ~= "GetHomeMarket" then
							table.insert(p.sent, table.concat(short, " "))
						end
						if p.slow then -- (the answer is still on its way)
							table.insert(waiting, coroutine.running())
							coroutine.yield()
						end
						if p.broken then
							error("no connection")
						end
						local result
						if name == "BuyItem" then
							result = selling.buy(server.me, args[1], selling.readWant(args[2]))
						else
							result = server.handlers[name].OnServerInvoke(server.me, ...)
						end
						catchUp()
						return result
					end,
				}
			end,
			event = function(name)
				return { OnClientEvent = signal(name), FireServer = function() end }
			end,
		},
	}
	local absent = o.absent or {}
	local function load(name: string, source: string?): any
		return luau.load(source or fs.readFile(`src/client/Controllers/{name}.luau`), {
			debugName = name,
			environment = {
				game = {
					GetService = function(_, service)
						return if service == "Players"
							then { LocalPlayer = player }
							else path(service, absent)
					end,
				},
				script = path(name, absent),
				require = function(at)
					local found = controllers[at.name] or modules[at.name]
					assert(found, `no stand-in for {at.name}`)
					return found
				end,
				Instance = roblox.Instance,
				Vector2 = roblox.Vector2,
				Vector3 = roblox.Vector3,
				CFrame = roblox.CFrame,
				UDim = roblox.UDim,
				UDim2 = roblox.UDim2,
				Color3 = roblox.Color3,
				ColorSequence = roblox.ColorSequence,
				NumberSequence = roblox.NumberSequence,
				Enum = E,
				task = task,
			},
		})()
	end
	local pages = load("HomesApp")
	controllers.HomesApp = pages
	local app = load("HomeApp", o.source)
	p.pages, p.app = pages, app

	-- the phone around it: the app's view, and the page under the header
	local view = roblox.Instance.new("Frame")
	view.Name = "App"
	local body = roblox.Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.Parent = view
	-- `width`: of the page's cards; `height`: what the page shows at once; `left`: the bigger phone's rail
	function p.shape(width: number, height: number, left: number?)
		p.width = width
		local rail = left or 0
		body.Position = roblox.UDim2.fromOffset(rail, if rail > 0 then 6 else 86) -- (PhoneController's)
		body.Size = if rail > 0 then roblox.UDim2.new(1, -rail, 1, -6) else roblox.UDim2.new(1, 0, 1, -112)
		view.Size = roblox.UDim2.fromOffset(width + 28 + rail, height + (if rail > 0 then 6 else 112))
		body.AbsoluteSize = roblox.Vector2.new(width + 28, height)
	end
	p.shape(p.width, o.height or 0, o.left)
	p.view, p.body = view, body
	function p.render()
		p.renders += 1
		for _, child in body:GetChildren() do
			child:Destroy()
		end
		if p.appId == "Home" then
			app.screens.Home(body)
		end
	end
	local context = {
		make = plain.make,
		corner = plain.corner,
		text = function(props)
			local base = { BackgroundTransparency = 1, TextSize = 14, Font = E.Font.BuilderSansBold }
			for k, v in props do
				base[k] = v
			end
			return plain.make("TextLabel", base)
		end,
		card = function(parent, order, title, line)
			return plain.make("TextLabel", {
				Name = "Card",
				Text = if line then `{title}\n{line}` else title,
				LayoutOrder = order,
				Parent = parent,
			})
		end,
		sectionTitle = function(parent, order, title)
			return plain.text("Min", { Text = title, LayoutOrder = order, Parent = parent })
		end,
		showToast = function(text)
			table.insert(p.toasts, text)
		end,
		renderApp = p.render,
		openShop = function() end,
		level = function()
			return p.data.TestLevel
		end,
		appId = function()
			return if p.open then p.appId else nil
		end,
		scrollTop = function() end,
		close = function()
			p.open = false
			app.phoneMoved()
		end,
		width = function()
			return p.width
		end,
		appView = view,
		header = function(title, note, money)
			p.header = { title = title, note = note, money = money }
		end,
		openPhone = function(appId)
			p.open, p.appId = true, appId
			app.phoneMoved()
			app.reset()
			p.render()
		end,
		isOpen = function()
			return p.open
		end,
		touch = function()
			return o.touch ~= false
		end,
		overCall = function(draw, mine, gone)
			if p.busy or p.call or p.driving then
				return nil
			end
			local screen = roblox.Instance.new("Frame")
			local size = o.call or { width = p.width + 28, height = 596 }
			screen.Size = roblox.UDim2.fromOffset(size.width, size.height)
			local call = { screen = screen, mine = mine, gone = gone }
			call.root, call.tick = draw(screen, size)
			p.call = call
			return function(keepUp)
				if p.call == call then
					p.call = nil
					p.keptUp = keepUp == true
				end
			end
		end,
	}
	app.init(context)
	if pages.on() then
		p.gui = playerGui:FindFirstChildOfClass("ScreenGui")
		local screen = o.screen or { width = 852, height = 335 }
		p.gui.AbsoluteSize = roblox.Vector2.new(screen.width, screen.height)
		if o.world then
			local world = {}
			for name, given in o.world do
				world[name] = if given == true
					then (({
						paint = home.module.tryInterior,
						visit = function(id)
							if p.noVisit then
								return false
							end
							p.visiting = id
							return true, p.door
						end,
						leave = function()
							p.visiting = nil
							p.left = (p.left or 0) + 1
						end,
						desk = function()
							return roblox.Vector3.new(5, 0, 5)
						end,
					}) :: any)[name]
					else given
			end
			pages.setWorld(world)
		end
	end
	server.loaded(server.me)
	catchUp()

	------------------------------------------------------------------------------------------------
	-- What a player does and sees
	------------------------------------------------------------------------------------------------

	-- the app tapped on the home screen
	function p.start()
		p.open, p.appId = true, "Home"
		app.reset()
		p.render()
	end
	-- everything put off until later, now
	function p.settle()
		while #later > 0 do
			local fn = table.remove(later, 1) :: any
			fn()
		end
	end
	-- the next step of whatever waits (a second passing, or an answer arriving)
	function p.tick()
		local threads = waiting
		waiting = {}
		for _, thread in threads do
			coroutine.resume(thread)
		end
		p.settle()
	end
	-- the phone put away
	function p.close()
		context.close()
	end
	-- "Visit", and the walk there
	function p.walkIn(id: string)
		p.tap("Visit")
		p.standing = id
		p.tick()
	end
	-- what's on the screen: the phone while it's up, the bars while it's down
	local function onScreen(root: any?): { any }
		if root then
			return { root }
		end
		local out = {}
		if p.call then
			table.insert(out, p.call.screen)
		elseif p.open then
			table.insert(out, view)
		end
		if p.gui and p.gui.Enabled then
			table.insert(out, p.gui)
		end
		return out
	end
	function p.find(name: string, root: any?): any
		for _, at in onScreen(root) do
			local d = at:FindFirstChild(name, true)
			if d then
				return d
			end
		end
		return nil
	end
	function p.need(name: string, root: any?): any
		local d = p.find(name, root)
		assert(d, `no {name} on the screen`)
		return d
	end
	-- what a thing says, or everything on the screen
	function p.words(root: any?): { string }
		local out = {}
		for _, at in onScreen(root) do
			local list = at:GetDescendants()
			if root then
				table.insert(list, 1, root)
			end
			for _, d in list do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and d.Visible then
					table.insert(out, d.Text)
				end
			end
		end
		return out
	end
	function p.says(text: string, root: any?): boolean
		return table.concat(p.words(root), "\n"):find(text, 1, true) ~= nil
	end
	-- taps the button that says `text`, or is named so
	function p.tap(what: any, root: any?)
		local inst = what
		if type(what) == "string" then
			inst = nil
			local fewest = math.huge -- (the innermost: a card or a sheet has its buttons' words in it too)
			for _, at in onScreen(root) do
				for _, d in at:GetDescendants() do
					if d:IsA("TextButton") and taps[d] and #d:GetDescendants() < fewest then
						if d.Name == what or table.find(p.words(d), what) then
							inst, fewest = d, #d:GetDescendants()
						end
					end
				end
			end
		end
		assert(
			inst and taps[inst],
			`nothing to tap called {what}; the screen says: {table.concat(p.words(), " | ")}`
		)
		taps[inst]()
		p.settle()
	end
	-- the phone's Back button
	function p.back(): boolean
		local went = app.back("Home")
		if went then
			p.render()
		end
		return went
	end
	-- getting into a driver's seat, or out of it, as PhoneController sees it
	function p.drive(on: boolean)
		p.driving = on
		if on and p.call then
			local call = p.call
			p.call = nil
			call.gone()
		end
		fire("attribute DrivingRole")
	end
	function p.toast(): string?
		return p.toasts[#p.toasts]
	end
	function p.lastSent(): string?
		return p.sent[#p.sent]
	end
	return p
end
