-- (Level 15) The phone's rowing pieces off Studio (Department 12): the real RowFinishController and MapsApp, with
-- stand-ins for the server, the guide and the clock. Used by tests/rowingphone.luau, and by the pictures.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local E = roblox.Enum
local THEME = {
	Colors = {
		Emerald = roblox.Color3.fromRGB(16, 185, 129),
		EmeraldDark = roblox.Color3.fromRGB(5, 150, 105),
		Navy = roblox.Color3.fromRGB(15, 27, 45),
		Navy3 = roblox.Color3.fromRGB(34, 57, 92),
		Gold = roblox.Color3.fromRGB(245, 184, 61),
		White = roblox.Color3.fromRGB(255, 255, 255),
		OffWhite = roblox.Color3.fromRGB(244, 246, 248),
	},
	Fonts = { Medium = E.Font.BuilderSansMedium, Bold = E.Font.BuilderSansBold },
	CornerPill = roblox.UDim.new(1, 0),
	CornerCard = roblox.UDim.new(0, 14),
}

-- What Lune's instances don't have: a button's taps (it can be done once: tests/run.luau may have).
local own: { [any]: () -> () } = {}
pcall(function()
	roblox.implementProperty("GuiButton", "Activated", function(button)
		return {
			Connect = function(_, fn)
				own[button] = fn
			end,
		}
	end, function() end)
end)

-- `a.b.c` in a require is just the last name here
local function path(name: string): any
	return setmetatable({ name = name }, {
		__index = function(_, key)
			return path(key)
		end,
	})
end

-- options: open (rowing is open), tall (the finish card, px at full size), high (the screen), level, here, at (where
-- they stand), job, activated (tests/run.luau's own taps, when it has given buttons those)
return function(options: { [string]: any }?): any
	local o: { [string]: any } = options or {}
	local taps = o.activated or own
	local s: any = { now = 100, level = o.level or 15, here = o.here, toasts = {}, draws = 0, app = "Maps" }
	local listeners: { (...any) -> () } = {}
	local later: { { at: number, fn: () -> () } } = {}
	local playerGui = roblox.Instance.new("Folder")
	local player = {
		WaitForChild = function()
			return playerGui
		end,
		Character = if o.at
			then {
				FindFirstChild = function()
					return { Position = o.at }
				end,
			}
			else nil,
	}
	local modules: { [string]: any } = {
		Rowing = setmetatable({
			open = function()
				return o.open ~= false
			end,
		}, { __index = require("../src/shared/Config/Rowing") }),
		RowingCard = require("../src/shared/Util/RowingCard"),
		Format = require("../src/shared/Util/Format"),
		Districts = require("../src/shared/Config/Districts"),
		Messages = require("../src/shared/Config/Messages"),
		Places = require("../src/client/Phone/Places"),
		Theme = THEME,
		Net = {
			event = function(name)
				assert(name == "RowingUpdate", name)
				return {
					OnClientEvent = {
						Connect = function(_, fn)
							table.insert(listeners, fn)
						end,
					},
				}
			end,
		},
		NavigationController = {
			directionsTo = function()
				return s.to
			end,
			setDirections = function(at, name, radius)
				s.at, s.to, s.radius = at, name, radius
				if s.turned then
					s.turned()
				end
			end,
			guiding = function()
				return o.job == true
			end,
			onDirectionsChanged = function(fn)
				s.turned = fn
			end,
		},
		Kit = {
			new = function(_, kitOptions)
				return require("../src/client/Phone/Kit").new({
					Instance = roblox.Instance,
					Color3 = roblox.Color3,
					UDim = roblox.UDim,
					UDim2 = roblox.UDim2,
					Vector2 = roblox.Vector2,
					Enum = E,
					connect = function(inst, event, fn)
						if event == "Activated" then
							taps[inst] = fn
						end
					end,
				}, kitOptions)
			end,
		},
	}
	local function load(name: string): any
		local source = fs.readFile(`src/client/Controllers/{name}.luau`):gsub("\r\n", "\n")
		if name == "RowFinishController" then
			-- (Lune's instances have no layout: the card's height and the screen's are handed over)
			local n, m
			source, n = source:gsub("%w+:GetPropertyChangedSignal%b():Connect%(fit%)", "")
			source, m = source
				:gsub("list%.AbsoluteContentSize%.Y", "size.tall")
				:gsub("gui%.AbsoluteSize%.Y", "size.high")
			assert(n == 2 and m == 1, "the card is fitted when it or the screen changes")
		end
		return luau.load(source, {
			debugName = name,
			environment = {
				size = { tall = (o.tall or 240) - 30, high = o.high or 720 },
				game = {
					GetService = function(_, service)
						return if service == "Players" then { LocalPlayer = player } else path(service)
					end,
				},
				script = path("script"),
				require = function(at)
					return modules[at.name] or error(`no {at.name}`)
				end,
				Instance = roblox.Instance,
				Color3 = roblox.Color3,
				UDim = roblox.UDim,
				UDim2 = roblox.UDim2,
				Vector2 = roblox.Vector2,
				Vector3 = roblox.Vector3,
				Enum = E,
				task = {
					delay = function(seconds, fn)
						table.insert(later, { at = s.now + seconds, fn = fn })
					end,
				},
			} :: any,
		})()
	end

	s.finish = load("RowFinishController")
	s.finish.Start()
	s.gui = playerGui:FindFirstChild("RowFinish")
	s.card = s.gui and s.gui:FindFirstChild("Card")
	function s.fire(...)
		for _, fn in listeners do
			fn(...)
		end
	end
	function s.pass(seconds: number)
		s.now += seconds
		for i = #later, 1, -1 do
			if later[i].at <= s.now then
				table.remove(later, i).fn()
			end
		end
	end
	function s.tap(button)
		assert(taps[button], `{button.Name} isn't tappable`)
		taps[button]()
	end

	-- Maps, with the phone's own cards (PhoneController's)
	s.maps = load("MapsApp")
	s.body = roblox.Instance.new("Frame")
	local function label(parent, order, words, size)
		local l = roblox.Instance.new("TextLabel")
		l.Name, l.LayoutOrder, l.Text, l.TextSize, l.Parent = "Label", order, words, size, parent
		return l
	end
	function s.draw()
		s.draws += 1
		for _, child in s.body:GetChildren() do
			child:Destroy()
		end
		s.maps.screens.Maps(s.body)
	end
	s.maps.init({
		card = o.card or function(parent, order, title, subtitle)
			local f = roblox.Instance.new("Frame")
			f.Name, f.LayoutOrder, f.Parent = title, order, parent
			roblox.Instance.new("UIListLayout").Parent = f
			label(f, 1, title, 15)
			label(f, 2, subtitle, 12)
			return f
		end,
		sectionTitle = o.sectionTitle or function(parent, order, title)
			label(parent, order, title, 12)
		end,
		showToast = function(words)
			table.insert(s.toasts, words)
		end,
		renderApp = s.draw,
		level = function()
			return s.level
		end,
		here = function()
			return s.here
		end,
		appId = function()
			return s.app
		end,
		close = function()
			s.closed = true
		end,
	})
	return s
end
