-- A call that ends just before the tap (Department 12, 2026-12-31; found by QA). On a phone a call's Decline and
-- Answer stand where the level-up card's Continue does, so the tap closed the card unread. The real
-- UnlockController and CertificateController, with real buttons and a clock of our own. Run by tests/run.luau.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Format = require("../src/shared/Util/Format")
local Milestones = require("../src/shared/Config/Milestones")
local certificateScreen = require("./certificatescreen")

local E = roblox.Enum

-- What Lune's instances don't have (tests/run.luau may have done it already: it can be done once). The buttons'
-- taps are tests/certificatescreen.luau's.
pcall(function()
	roblox.implementMethod("Instance", "GetPropertyChangedSignal", function()
		return { Connect = function() end }
	end)
end)

local finger = certificateScreen()

-- The level-up card on a phone held sideways, 667 by 317. `file` takes another copy of UnlockController.
local function screen(file: string?): any
	local s: any = { now = 100, sent = {}, opened = {}, ringing = false, open = false, certificate = false }
	local threads: { { at: number, thread: thread } } = {}
	local heard: { [string]: (...any) -> () } = {}
	local cash: (() -> ())? = nil
	local function later(seconds: number, fn: any)
		table.insert(threads, { at = s.now + seconds, thread = coroutine.create(fn) })
	end
	function s.pass(seconds: number)
		local till = s.now + seconds
		while s.now < till - 1e-6 do
			s.now += 0.01
			for i = #threads, 1, -1 do
				if threads[i].at <= s.now + 1e-6 then
					assert(coroutine.resume(table.remove(threads, i).thread))
				end
			end
		end
	end

	local playerGui = roblox.Instance.new("Folder")
	local function path(name: string): any
		return setmetatable({ name = name }, {
			__index = function(_, key)
				return path(key)
			end,
		})
	end
	local services: { [string]: any } = {
		Players = {
			LocalPlayer = {
				GetAttribute = function(_, name)
					return if name == "Cash" then 900 elseif name == "Level" then 14 else nil
				end,
				WaitForChild = function()
					return playerGui
				end,
				GetAttributeChangedSignal = function()
					return {
						Connect = function(_, fn)
							cash = fn
						end,
					}
				end,
			},
		},
		UserInputService = { PreferredInput = "Touch" },
		SoundService = { PlayLocalSound = function() end },
		TweenService = {
			Create = function()
				return {
					Play = function() end,
					Completed = { Once = function() end, Connect = function() end },
				}
			end,
		},
		Workspace = {},
	}
	local function opens(app: string)
		return function(id: any, item: any)
			table.insert(s.opened, `{app}{if id then ` {id}` else ""}{if item then ` {item}` else ""}`)
		end
	end
	local modules: { [string]: any } = {
		Apps = require("../src/shared/Config/Apps"),
		Milestones = Milestones,
		Format = Format,
		Rowing = {
			open = function()
				return false
			end,
		},
		Sounds = { Achievement = "" },
		Unlocks = require("../src/shared/Util/Unlocks"),
		Net = {
			event = function(name)
				return {
					OnClientEvent = {
						Connect = function(_, fn)
							heard[name] = fn
						end,
					},
					FireServer = function(_, ...)
						table.insert(s.sent, table.concat({ ... }, " "))
					end,
				}
			end,
			func = function()
				return {
					InvokeServer = function()
						return { badges = {} }
					end,
				}
			end,
		},
		Theme = {
			Colors = setmetatable({}, {
				__index = function()
					return roblox.Color3.new(1, 1, 1)
				end,
			}),
			Fonts = {
				Medium = E.Font.BuilderSansMedium,
				Bold = E.Font.BuilderSansBold,
				Heavy = E.Font.BuilderSansExtraBold,
			},
		},
		CertificateController = {
			IsDue = function()
				return s.certificate
			end,
			IsUp = function()
				return s.certificate
			end,
		},
		CommunityApp = setmetatable({}, {
			__index = function()
				return function() end
			end,
		}),
		SkillsApp = { openOnCareer = function() end },
		PhoneController = {
			IsRinging = function()
				return s.ringing
			end,
			IsOpen = function()
				return s.open
			end,
			IsFullScreen = function()
				return false
			end,
			SetUnlockBadges = function() end,
			Open = opens("Open"),
			OpenShop = opens("Shop"),
		},
	}
	local source, sized, watched = fs.readFile(file or "src/client/Controllers/UnlockController.luau"), 0, 0
	source, watched = source:gsub('gui:GetPropertyChangedSignal%("AbsoluteSize"%)', "turned")
	source, sized = source:gsub("gui%.AbsoluteSize", "size")
	assert(watched == 1 and sized == 1, "the screen's size, and when it changes")
	local enum = setmetatable({ PreferredInput = { Touch = "Touch" } }, {
		__index = function(_, key)
			return (E :: any)[key]
		end,
	})
	local controller = luau.load(source, {
		debugName = "UnlockController",
		environment = {
			size = roblox.Vector2.new(667, 317),
			turned = { Connect = function() end },
			game = {
				GetService = function(_, service)
					return services[service] or path(service)
				end,
			},
			script = path("script"),
			require = function(at)
				return modules[at.name] or error(`no {at.name}`)
			end,
			Instance = roblox.Instance,
			Color3 = roblox.Color3,
			ColorSequence = roblox.ColorSequence,
			ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
			NumberSequence = roblox.NumberSequence,
			NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			Vector2 = roblox.Vector2,
			Enum = enum,
			TweenInfo = { new = function() end },
			os = {
				clock = function()
					return s.now
				end,
			},
			task = {
				spawn = function(fn, ...)
					assert(coroutine.resume(coroutine.create(fn), ...))
				end,
				defer = function() end, -- (the list's height: only Roblox can measure it)
				delay = later,
				wait = function(seconds)
					table.insert(threads, { at = s.now + (seconds or 0), thread = coroutine.running() })
					return coroutine.yield()
				end,
			},
		} :: any,
	})()
	controller.Start()
	local gui = playerGui:FindFirstChild("LevelUnlocks") :: any

	function s.level(to: number, entries: { any }?, milestone: any)
		heard.UnlockUpdate("Card", {
			from = to - 1,
			to = to,
			count = to,
			entries = entries or {},
			nextLevel = to + 1,
			nextName = "Rowing",
			milestone = milestone,
		})
	end
	function s.paid()
		(cash :: any)()
	end
	function s.up(): boolean
		return gui.Enabled
	end
	-- a tap on a button of the card, when it's there to be tapped
	function s.tap(name: string)
		local button = gui.Enabled and gui:FindFirstChild(name, true)
		if button then
			finger.tap(button)
		end
	end
	-- a call raises the phone over the card, and goes: declined, answered or rung out
	function s.call(seconds: number)
		s.ringing, s.open = true, true
		s.pass(seconds)
		s.ringing, s.open = false, false
	end
	return s
end

return function(T: { test: any, eq: any })
	local test, eq = T.test, T.eq
	local SHOP = {
		kind = "Equipment",
		key = "Item:PaintSprayer",
		name = "Paint Sprayer",
		app = "Shopping",
		level = 14,
		price = 1000,
	}

	test("level-up card: a tap meant for a call that has just gone never closes it", function()
		-- however long after the call the finger comes down, up to half a second
		for late = 0, 0.5, 0.05 do
			local s = screen()
			s.level(14)
			s.pass(5)
			s.call(3)
			s.pass(late)
			s.tap("Continue")
			s.pass(1)
			eq(s.up(), true, `{late} s after the call: the card's still there`)
			eq(#s.sent, 0, `{late} s after the call: not seen`)
			s.tap("Continue")
			eq(s.up(), false, "then Continue closes it")
			eq(s.sent[1], "Shown 14 14", "and it's seen")
		end
	end)

	test("level-up card: nor does a tap on a card that has only just come up", function()
		-- it waited for the call, so it's new under the finger
		local s = screen()
		s.ringing, s.open = true, true
		s.level(14)
		s.pass(2)
		eq(s.up(), false, "it waits for the call")
		s.ringing, s.open = false, false
		s.pass(0.3)
		eq(s.up(), true, "the call's gone: it comes")
		s.tap("Continue")
		eq(#s.sent, 0, "a late tap doesn't close it")
		s.pass(0.8)
		s.tap("Continue")
		eq(s.sent[1], "Shown 14 14", "the next one does")
		-- one that nothing kept waiting: no longer than a second, and money coming in doesn't start it again
		s = screen()
		s.level(14)
		s.tap("Continue")
		eq(s.up(), true, "too soon to have been read")
		s.pass(0.75)
		s.paid()
		s.pass(0.1)
		s.tap("Continue")
		eq(s.up(), false, "a moment later")
		-- after the certificate, whose own Continue is as low on the screen
		s = screen()
		s.certificate = true
		s.level(14)
		s.pass(3)
		s.certificate = false
		s.pass(0.3)
		s.tap("Continue")
		eq(#s.sent, 0, "a second tap on the certificate's")
	end)

	test(
		"level-up card: its Open buttons wait the same moment, and so does a career milestone's card",
		function()
			local s = screen()
			s.level(14, { SHOP })
			s.pass(5)
			s.call(3)
			s.pass(0.2)
			s.tap("Open")
			eq(#s.opened + #s.sent, 0, "nothing opened")
			s.pass(1)
			s.tap("Open")
			eq(s.opened[1], "Shop PaintSprayer", "then its page in Shopping")
			eq(s.sent[1], "Shown 14 14", "and the card's seen")
			for _, milestone in Milestones.LIST do
				local level = milestone.level
				s = screen()
				s.level(level, {}, milestone)
				s.pass(5)
				for _, name in { "Open", "Continue" } do
					s.call(3)
					s.pass(0.2)
					s.tap(name)
					eq(s.up() and #s.sent, 0, `Level {level}'s {name}`)
					s.pass(1)
				end
				s.tap("Continue")
				eq(s.sent[1], `Shown {level} {level}`, `Level {level}: Continue closes it`)
			end
			-- every button on it, those to come too
			local source = fs.readFile("src/client/Controllers/UnlockController.luau")
			local _, buttons = source:gsub("Activated:Connect", "")
			eq(buttons, 1, "one place hears a tap")
		end
	)

	test("certificate: a tap meant for a call that has just gone never closes it", function()
		for late = 0, 0.5, 0.05 do
			local s = certificateScreen()
			s.start()
			s.passed()
			s.pass(3)
			eq(s.up(), true, "it's up")
			s.ringing, s.phoneOpen = true, true
			s.pass(3)
			eq(s.up(), false, "a call: it steps aside")
			s.ringing, s.phoneOpen = false, false
			s.pass(late)
			if s.up() then
				s.tap(s.find("Go"))
			end
			s.pass(1)
			eq(s.up(), true, `{late} s after the call: it's still there`)
			eq(#s.sent, 0, `{late} s after the call: not seen`)
			s.tap(s.find("Go"))
			eq(s.up(), false, "then Continue closes it")
			eq(#s.sent, 1, "and it's seen")
		end
	end)
end
