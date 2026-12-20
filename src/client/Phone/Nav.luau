--!strict
-- The phone's navigation (P12.2 section 5): which app is open and the stack of screens inside it,
-- so Back always does the same thing. Back pops a sub-view; at an app's first screen it goes home.
-- A route is a path such as "Shopping/PhoneStudio/Ringtones": the app id, then its screens.
--
-- Pure Luau with no requires and no Roblox APIs, so Lune can test it.

export type Screen = { name: string, params: { [string]: any }? }

export type Nav = {
	app: string?, -- the open app, nil on the home screen
	stack: { Screen }, -- the open app's screens below its first; empty at the first
	open: (self: Nav, route: string, params: { [string]: any }?) -> (),
	push: (self: Nav, name: string, params: { [string]: any }?) -> (),
	back: (self: Nav) -> boolean,
	home: (self: Nav) -> (),
	top: (self: Nav) -> Screen?,
	route: (self: Nav) -> string?,
}

local NavModule = {}

-- "Shopping/PhoneStudio/Ringtones" -> "Shopping", { "PhoneStudio", "Ringtones" }
function NavModule.parse(route: string): (string, { string })
	local parts = {}
	for part in string.gmatch(route, "[^/]+") do
		table.insert(parts, part)
	end
	local app = table.remove(parts, 1) or ""
	return app, parts
end

local Nav = {}
Nav.__index = Nav

function NavModule.new(): Nav
	return (setmetatable({ app = nil, stack = {} }, Nav) :: any) :: Nav
end

-- Opens an app at a route; the last screen gets `params`. Opening replaces the app's stack.
function Nav.open(self: Nav, route: string, params: { [string]: any }?)
	local app, screens = NavModule.parse(route)
	self.app = if app ~= "" then app else nil
	self.stack = {}
	for i, name in screens do
		table.insert(self.stack, { name = name, params = if i == #screens then params else nil })
	end
end

-- Opens a screen on top of the current one, inside the open app.
function Nav.push(self: Nav, name: string, params: { [string]: any }?)
	if self.app then
		table.insert(self.stack, { name = name, params = params })
	end
end

-- Back: pops a screen and returns true; at the app's first screen returns false (the shell then
-- goes home).
function Nav.back(self: Nav): boolean
	if #self.stack > 0 then
		table.remove(self.stack)
		return true
	end
	return false
end

function Nav.home(self: Nav)
	self.app = nil
	self.stack = {}
end

function Nav.top(self: Nav): Screen?
	return self.stack[#self.stack]
end

-- The current route ("Shopping/PhoneStudio"), or nil on the home screen.
function Nav.route(self: Nav): string?
	if not self.app then
		return nil
	end
	local parts = { self.app :: string }
	for _, screen in self.stack do
		table.insert(parts, screen.name)
	end
	return table.concat(parts, "/")
end

return NavModule
