-- The game's own job card, slim bar and reward card off Studio (Department 12): the real HudController, sent
-- what the server sends. Only the engine around it is a stand-in: tweens are over at once, and nothing measures
-- the screen but the test's own widths of Builder Sans.
--
-- Used by tests/propertypages.luau, and by the pictures of the pages.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local V2 = roblox.Vector2
local E = roblox.Enum

-- options: screen { width, height }, touch, measure, config (a shared module by name: the server world's)
return function(o: { [string]: any }): any
	local p: any = { sent = {} }
	local signals: { [string]: { (...any) -> () } } = {}
	local function signal(name: string): any
		signals[name] = signals[name] or {}
		return {
			Connect = function(_, fn)
				table.insert(signals[name], fn)
				return { Disconnect = function() end }
			end,
		}
	end
	function p.fire(name: string, ...)
		for _, fn in table.clone(signals[name] or {}) do
			fn(...)
		end
	end
	local size = V2.new(o.screen.width, o.screen.height)
	local playerGui = roblox.Instance.new("Folder")
	local attributes: { [string]: any } = { DataLoaded = true, Cash = 24300, TotalXP = 0, Stars = 214 }
	local player = {
		GetAttribute = function(_, name)
			return attributes[name]
		end,
		SetAttribute = function(_, name, value)
			attributes[name] = value
		end,
		GetAttributeChangedSignal = function(_, name)
			return signal(`attribute {name}`)
		end,
		WaitForChild = function()
			return playerGui
		end,
	}
	local clock = 100
	local later: { { at: number, thread: thread } } = {}
	local task = {
		spawn = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		defer = function(fn, ...)
			coroutine.wrap(fn)(...)
		end,
		delay = function(seconds, fn)
			table.insert(later, { at = clock + seconds, thread = coroutine.create(fn) })
		end,
		wait = function(seconds)
			table.insert(later, { at = clock + (seconds or 0), thread = coroutine.running() })
			return coroutine.yield()
		end,
		cancel = function() end,
	}
	-- the server tells the player's client something about them: their level, say
	function p.set(name: string, value: any)
		attributes[name] = value
		p.fire(`attribute {name}`)
	end
	-- time passes: whatever waited, and the frames
	function p.pass(seconds: number)
		local finish = clock + seconds
		while clock < finish - 1e-6 do
			clock += 0.1
			local due = {}
			for i = #later, 1, -1 do
				if later[i].at <= clock + 1e-6 then
					table.insert(due, 1, table.remove(later, i) :: any)
				end
			end
			for _, one in due do
				local ok, problem = coroutine.resume(one.thread)
				assert(ok, problem)
			end
			p.fire("Heartbeat", 0.1)
		end
	end
	local services: { [string]: any } = {
		Players = { LocalPlayer = player },
		RunService = { Heartbeat = signal("Heartbeat"), RenderStepped = signal("Heartbeat") },
		SoundService = { PlayLocalSound = function() end },
		TweenService = {
			Create = function(_, inst, _, props)
				return {
					Play = function()
						for k, v in props do
							inst[k] = v
						end
					end,
					Cancel = function() end,
					Completed = {
						Wait = function() end,
						Once = function(_, fn)
							fn()
						end,
						Connect = function(_, fn)
							fn()
						end,
					},
				}
			end,
		},
		TextService = {
			GetTextSize = function(_, text, textSize, font, bounds)
				local wide = o.measure(text, textSize, font.Name:find("Extra") ~= nil, font.Name)
				return V2.new(
					math.min(wide, bounds.X),
					math.ceil(wide / bounds.X) * math.ceil(textSize * 1.2)
				)
			end,
		},
		UserInputService = {
			PreferredInput = if o.touch == false
				then E.PreferredInput.KeyboardAndMouse
				else E.PreferredInput.Touch,
			TouchEnabled = o.touch ~= false,
			GetPropertyChangedSignal = function()
				return signal("input")
			end,
		},
		Workspace = {
			CurrentCamera = {
				ViewportSize = size,
				GetPropertyChangedSignal = function()
					return signal("camera")
				end,
			},
			GetServerTimeNow = function()
				return clock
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
	local net = {
		event = function(name)
			return {
				OnClientEvent = signal(name),
				FireServer = function(_, ...)
					table.insert(p.sent, table.concat({ name, ... }, " "))
				end,
			}
		end,
		func = function()
			return { InvokeServer = function() end }
		end,
	}
	local theme = luau.load(fs.readFile("src/shared/Theme.luau"), {
		debugName = "Theme",
		environment = {
			script = path("script"),
			require = function(at)
				return o.config(at.folder, at.name)
			end,
			Color3 = roblox.Color3,
			UDim = roblox.UDim,
			Enum = E,
		},
	})()
	local module = luau.load(fs.readFile("src/client/Controllers/HudController.luau"), {
		debugName = "HudController",
		environment = {
			game = {
				GetService = function(_, name)
					return services[name] or path(name)
				end,
			},
			script = path("script"),
			require = function(at)
				return if at.name == "Net"
					then net
					elseif at.name == "Theme" then theme
					else o.config(at.folder, at.name)
			end,
			Instance = {
				new = function(class, parent)
					if class == "NumberValue" then -- (the cash as it counts)
						local value, changed = 0, nil :: any
						return setmetatable({
							Changed = {
								Connect = function(_, fn)
									changed = fn
								end,
							},
						}, {
							__index = function()
								return value
							end,
							__newindex = function(_, _, to)
								value = to
								if changed then
									changed(to)
								end
							end,
						}) :: any
					end
					if class == "Sound" then
						return { AddTag = function() end, SetAttribute = function() end } :: any
					end
					local inst = roblox.Instance.new(class)
					if inst:IsA("GuiBase2d") then
						inst.AbsoluteSize = if inst:IsA("ScreenGui") then size else V2.new(0, 0)
						inst.AbsolutePosition = V2.new(0, 0)
					end
					if parent then
						inst.Parent = parent
					end
					return inst
				end,
			},
			os = setmetatable({
				clock = function()
					return clock
				end,
			}, { __index = os }),
			task = task,
			TweenInfo = { new = function() end },
			Vector2 = V2,
			Vector3 = roblox.Vector3,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			Color3 = roblox.Color3,
			ColorSequence = roblox.ColorSequence,
			ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
			NumberSequence = roblox.NumberSequence,
			NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
			Rect = roblox.Rect,
			Font = roblox.Font,
			Enum = E,
		},
	})()
	module.Start()
	p.playerGui = playerGui
	p.say = module.Say
	function p.words(root: any?): { string }
		local out = {}
		local function look(at: any)
			for _, d in at:GetChildren() do
				if d:IsA("GuiObject") and not d.Visible then
					continue
				elseif
					(d:IsA("TextLabel") or d:IsA("TextButton"))
					and d.Text ~= ""
					and d.TextTransparency < 1
				then
					table.insert(out, d.Text)
				end
				look(d)
			end
		end
		look(root or playerGui)
		return out
	end
	function p.find(name: string): any
		return playerGui:FindFirstChild(name, true)
	end
	return p
end
