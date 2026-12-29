-- A screen with the certificate on it, off Studio (Department 12): the real CertificateController, and the real
-- Skills app's page, with stand-ins for the phone, the server and the clock.
--
-- Used by tests/certificate.luau, and by the pictures of the certificate.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Format = require("../src/shared/Util/Format")
local Training = require("../src/shared/Config/Training")
local TrainingRules = require("../src/shared/Util/TrainingRules")

local E = roblox.Enum
local V2 = roblox.Vector2

-- The two faces' own letter widths, " " to "~", in thousandths of the text's size (read from Roblox's
-- Merriweather-Regular.ttf and Fondamento-Regular.ttf: a face's whole line is its text size).
-- stylua: ignore
local WIDTHS: { [string]: string } = {
	Merriweather = "189 282 487 592 524 825 601 281 342 342 512 526 267 500 211 343 512 350 476 446 512 473 528 468 504 525 274 274 532 519 532 387 858 551 545 519 603 518 492 589 659 321 303 578 504 788 636 574 516 578 560 473 551 589 533 796 566 512 520 340 343 340 530 664 265 446 483 408 494 433 318 483 524 265 252 477 265 792 528 484 500 484 364 402 324 503 452 667 473 455 441 404 336 404 551",
	Fondamento = "176 193 247 379 376 685 766 141 331 336 353 363 170 416 166 327 521 266 387 389 480 391 454 346 426 452 195 197 321 431 323 368 536 495 436 491 548 399 381 578 588 259 251 575 396 782 644 620 432 622 506 408 440 608 519 764 582 444 440 251 334 253 235 352 174 328 397 334 414 308 263 343 392 204 191 376 195 552 403 389 399 416 312 294 241 413 377 541 385 402 321 307 187 307 383",
}
local letters: { [string]: { string } } = {}
for face, row in WIDTHS do
	letters[face] = string.split(row, " ")
end

-- (a twentieth to spare: Studio draws Builder Sans that much wider than its file says)
local function measure(words: string, size: number, font: any): number
	local wide = 0
	for _, code in utf8.codes(words) do
		local letter = letters[font.Name] and letters[font.Name][code - 31]
		wide += if letter then tonumber(letter) :: number else 1000
	end
	return math.ceil(wide / 1000 * size * 1.05)
end

local THEME = {
	Colors = {
		Emerald = roblox.Color3.fromRGB(16, 185, 129),
		EmeraldDark = roblox.Color3.fromRGB(5, 150, 105),
		Navy = roblox.Color3.fromRGB(15, 27, 45),
		Gold = roblox.Color3.fromRGB(245, 184, 61),
		White = roblox.Color3.fromRGB(255, 255, 255),
		OffWhite = roblox.Color3.fromRGB(244, 246, 248),
	},
	Fonts = {
		Medium = E.Font.BuilderSansMedium,
		Bold = E.Font.BuilderSansBold,
		Heavy = E.Font.BuilderSansExtraBold,
	},
}

-- What Lune's instances don't have: a button's taps (tests/run.luau may have given them those already: it can
-- be done once).
local taps: { [any]: () -> () } = {}
pcall(function()
	roblox.implementProperty("GuiButton", "Activated", function(button)
		return {
			Connect = function(_, fn)
				taps[button] = fn
			end,
		}
	end, function() end)
end)

-- options: width, height (the screen inside Roblox's top bar and the safe area), touch, name, day, slowPicture
return function(options: { [string]: any }?): any
	local o: { [string]: any } = options or {}
	local s: any = {
		now = 100,
		sent = {},
		chimes = 0,
		entrances = 0,
		asked = {},
		views = {},
		events = {},
		width = o.width or 667,
		height = o.height or 317,
		touch = o.touch ~= false,
		phoneOpen = false,
		phoneFull = false,
		ringing = false,
		role = nil,
		riding = false,
		measure = measure,
	}
	local threads: { { at: number, thread: thread } } = {}
	local listeners: { [string]: { (...any) -> () } } = {}
	local resized: { () -> () } = {}
	local function signal(name: string): any
		listeners[name] = listeners[name] or {}
		return {
			Connect = function(_, fn)
				table.insert(listeners[name], fn)
			end,
		}
	end
	local function fire(name: string, ...)
		for _, fn in listeners[name] or {} do
			fn(...)
		end
	end

	local playerGui = roblox.Instance.new("Folder")
	local levelCard = roblox.Instance.new("ScreenGui")
	levelCard.Name, levelCard.Enabled, levelCard.Parent = "LevelUnlocks", false, playerGui
	s.levelCard = levelCard
	local player = {
		DisplayName = o.name or "Jordan Rivera",
		GetAttribute = function(_, name)
			if name == "DrivingRole" then
				return s.role
			end
			return if name == "Riding" then s.riding else nil
		end,
		WaitForChild = function()
			return playerGui
		end,
	}
	local task = {
		spawn = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		wait = function(seconds)
			table.insert(threads, { at = s.now + (seconds or 0), thread = coroutine.running() })
			return coroutine.yield()
		end,
	}
	function s.pass(seconds: number)
		local till = s.now + seconds
		while s.now < till - 1e-6 do
			s.now += 0.05
			local ready = {}
			for i = #threads, 1, -1 do
				if threads[i].at <= s.now + 1e-6 then
					table.insert(ready, 1, table.remove(threads, i))
				end
			end
			for _, t in ready do
				local ok, err = coroutine.resume((t :: any).thread)
				if not ok then
					error(err)
				end
			end
		end
	end
	local services: { [string]: any } = {
		Players = { LocalPlayer = player },
		UserInputService = setmetatable({}, {
			__index = function(_, key)
				return if key == "PreferredInput"
					then (if s.touch then "Touch" else "KeyboardAndMouse")
					else nil
			end,
		}),
		SoundService = {
			PlayLocalSound = function()
				s.chimes += 1
			end,
		},
		ContentProvider = {
			PreloadAsync = function(_, list)
				table.insert(s.asked, list[1].Image)
				task.wait(o.slowPicture or 0.2)
			end,
		},
		TextService = {
			GetTextSize = function(_, words, size, font)
				return V2.new(measure(words, size, font), size)
			end,
		},
		TweenService = {
			Create = function(_, inst, _, goal)
				return {
					Play = function()
						s.entrances += 1
						for k, v in goal do
							inst[k] = v
						end
					end,
				}
			end,
		},
	}
	local net = {
		event = function(name)
			return {
				OnClientEvent = signal(name),
				FireServer = function(_, ...)
					table.insert(s.sent, table.concat({ name, ... }, " "))
					if name == "TrainingAction" and TrainingRules.seen(s.save, Training.COURSES[1]) then
						s.send()
					end
				end,
			}
		end,
		func = function()
			return {
				InvokeServer = function()
					return s.skills
				end,
			}
		end,
	}
	local dated: any = table.clone(Format)
	dated.date = function(at) -- (Lune has no DateTime)
		return if at > 0 then o.day or "December 26, 2026" else ""
	end
	local modules: { [string]: any } = {
		Net = net,
		Theme = THEME,
		Format = dated,
		Training = Training,
		Sounds = { Achievement = "chime" },
		CertificateLayout = require("../src/shared/Util/CertificateLayout"),
		Districts = require("../src/shared/Config/Districts"),
		Milestones = require("../src/shared/Config/Milestones"),
		Qualifications = require("../src/shared/Config/Qualifications"),
		SkillLevels = require("../src/shared/Util/SkillLevels"),
		SkillsView = require("../src/shared/Util/SkillsView"),
		PhoneController = {
			IsRinging = function()
				return s.ringing
			end,
			IsOpen = function()
				return s.phoneOpen
			end,
			IsFullScreen = function()
				return s.phoneOpen and s.phoneFull
			end,
		},
		EventController = {
			getViews = function()
				return s.events
			end,
		},
		TrainingController = {
			views = function()
				return s.views
			end,
			onChange = function(fn)
				signal("views"):Connect(fn)
			end,
		},
	}
	local function path(name: string): any
		return setmetatable({ name = name }, {
			__index = function(_, key)
				return path(key)
			end,
		})
	end
	local enum = setmetatable({ PreferredInput = { Touch = "Touch" } }, {
		__index = function(_, key)
			return (E :: any)[key]
		end,
	})
	-- (nor a screen's own size: the controller is handed this instead)
	local screenSize = setmetatable({
		Connect = function(_, fn)
			table.insert(resized, fn)
		end,
	}, {
		__index = function(_, axis)
			return if axis == "X" then s.width else s.height
		end,
	})
	local function load(name: string): any
		local source = fs.readFile(`src/client/Controllers/{name}.luau`)
		if name == "CertificateController" then
			local heard, read
			source, heard = source:gsub('gui:GetPropertyChangedSignal%("AbsoluteSize"%)', "screenSize")
			source, read = source:gsub("gui%.AbsoluteSize", "screenSize")
			assert(heard == 1 and read == 2, "the screen's size: width and height, and when it changes")
		end
		return luau.load(source, {
			debugName = name,
			environment = {
				screenSize = screenSize,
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
				UDim = roblox.UDim,
				UDim2 = roblox.UDim2,
				Vector2 = V2,
				Enum = enum,
				TweenInfo = { new = function() end },
				os = {
					clock = function()
						return s.now
					end,
				},
				task = task,
			} :: any,
		})()
	end
	local controller = load("CertificateController")
	modules.CertificateController = controller
	s.controller = controller
	function s.start()
		task.spawn(controller.Start)
		s.gui = playerGui:FindFirstChild("Certificate")
	end

	-- The server's side: the save, and what Util/TrainingRules sends of it. `over` is what's going on now.
	s.save = { Certified = {}, Taught = {}, CertificatesSeen = {} }
	local now: { [string]: any } = { level = 14, onJob = false, atEvent = false, room = true, ready = true }
	function s.send(over: { [string]: any }?)
		for k, v in over or {} do
			now[k] = v
		end
		s.views = { TrainingRules.view(s.save, Training.COURSES[1], now :: any) }
		fire("views")
	end
	-- They pass the last stage (`day` = when, or true: held with no day saved).
	function s.passed()
		s.save.Certified.ForkliftOperator = s.save.Certified.ForkliftOperator or 1798300000
		s.send({ justPassed = true, underway = false })
	end
	-- They passed on an earlier visit, before or after there were certificates.
	function s.earlier(day: any, seen: boolean?)
		s.save.Certified.ForkliftOperator = day or 1798300000
		s.save.CertificatesSeen.ForkliftOperator = seen
		s.send({ justPassed = false })
	end
	function s.onCourse(stage: number)
		s.send({ underway = { stage = stage, done = 0, of = 3 } })
	end
	function s.server(name: string, ...)
		fire(name, ...)
	end
	function s.turn(width: number, height: number)
		s.width, s.height = width, height
		for _, fn in resized do
			fn()
		end
	end
	function s.up(): boolean
		return s.gui.Enabled
	end
	function s.find(name: string): any
		return s.gui:FindFirstChild(name, true)
	end
	function s.words(): string
		local out, count = {}, 0
		for _, name in { "Title", "School", "Name", "Credential", "Day", "Signature", "Office", "XP", "Go" } do
			local label = s.find(name)
			if label then
				table.insert(out, label.Text)
			end
		end
		for _, inst in s.gui.Card:GetDescendants() do
			count += if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and inst.Text ~= "" then 1 else 0
		end
		assert(count == #out, "no other words on it")
		return table.concat(out, " | ")
	end
	function s.tap(button: any)
		local shared = _G.activated or {}
		local fn = taps[button] or shared[button] or error(`{button.Name} does nothing`)
		fn()
	end

	-- The Skills app's Career tab, on a phone page this wide.
	function s.skillsPage(width: number): any
		local app = load("SkillsApp")
		local page
		local function make(class: string, props: any, children: any?): any
			local inst = roblox.Instance.new(class)
			for k, v in props do
				if k ~= "Parent" then
					inst[k] = v
				end
			end
			for _, child in children or {} do
				child.Parent = inst
			end
			inst.Parent = props.Parent
			return inst
		end
		local ctx = {
			make = make,
			corner = function(r)
				return make("UICorner", { CornerRadius = roblox.UDim.new(0, r) })
			end,
			text = function(props)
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
			end,
			appId = function()
				return "Skills"
			end,
			renderApp = function() end,
		}
		s.skills = s.skills or { summary = {}, skills = {}, level = 14, career = {} }
		app.init(ctx)
		app.openOnCareer()
		app.reset("Skills")
		page = make(
			"Frame",
			{ Name = "Page", Size = roblox.UDim2.fromOffset(width, 700), BackgroundTransparency = 1 },
			{
				make(
					"UIListLayout",
					{ Padding = roblox.UDim.new(0, 8), SortOrder = E.SortOrder.LayoutOrder }
				),
			}
		)
		app.screens.Skills(page)
		return page
	end
	return s
end
