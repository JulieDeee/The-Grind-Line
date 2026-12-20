--!strict
-- The phone's app contract (P12.2 section 5): every app is registered with the shell in the same
-- shape, and PhoneController asks the shell, not each app by name, what to do when an app opens,
-- redraws, goes Back or closes. A new app (the Grind Line app now; Phone Studio and the Wallet in
-- later steps) is one more `add`, with no new lines in PhoneController's open, Back or home code.
--
--   App = { id, build(ctx, root), show(route, params), hide(), back(): boolean, onLayout(layout),
--           draw(body) }
--   - build: once, when the phone is built (optional).
--   - show: each time the app opens. `route` holds the screens below the app's first, from a
--     route such as "Shopping/PhoneStudio/Ringtones" (see Nav); `params` go with the last one.
--   - hide: when another app opens or the phone goes home (optional).
--   - back: true if the app went back a screen; false at its first screen, so the shell goes home.
--   - onLayout: the phone changed layout (upright, sideways, bigger) while the app is open.
--   - draw: (re)draws the app's screen into the shell's body. An app draws only while it's shown.
--
-- The apps written before the contract (Shopping and Inventory, Community, Contacts' People tab,
-- the Garage, Home, Messages, Skills, Wallpapers) join through `Shell.legacy`, unchanged: their
-- `screens`, `reset` and `back` keep doing what PhoneController called them for.
--
-- Pure Luau with no requires and no Roblox APIs, so Lune can test it.

export type App = {
	id: string,
	build: ((ctx: any, root: any) -> ())?,
	show: ((route: { string }, params: { [string]: any }?) -> ())?,
	hide: (() -> ())?,
	back: (() -> boolean)?,
	onLayout: ((layout: any) -> ())?,
	draw: ((body: any) -> ())?,
}

export type Shell = {
	open: string?, -- the open app's id, nil on the home screen
	add: (self: Shell, app: App) -> (),
	everyOpen: (self: Shell, fn: (appId: string) -> ()) -> (),
	get: (self: Shell, id: string) -> App?,
	build: (self: Shell, ctx: any, root: any) -> (),
	show: (self: Shell, id: string, route: { string }?, params: { [string]: any }?) -> boolean,
	draw: (self: Shell, body: any) -> boolean,
	back: (self: Shell) -> boolean,
	home: (self: Shell) -> (),
	layout: (self: Shell, layout: any) -> (),
}

-- A module written before the contract: `screens` maps app ids to draw functions, and it may
-- have `reset` and `back(appId)`.
export type Legacy = {
	screens: { [string]: (body: any) -> () }?,
	reset: ((appId: string?) -> ())?,
	back: ((appId: string?) -> boolean)?,
}

export type LegacyOptions = {
	-- reset when this app opens (the Garage, Home and Wallpapers reset only for themselves)
	resetOnShow: boolean?,
	-- reset when the phone goes home from this app (Shopping's sheet and product page)
	resetOnHide: boolean?,
}

local ShellModule = {}

local Shell = {}
Shell.__index = Shell

function ShellModule.new(): Shell
	local self = setmetatable({ open = nil, apps = {}, order = {}, hooks = {} }, Shell)
	return (self :: any) :: Shell
end

-- Registers an app. A second app with the same id replaces the first.
function Shell.add(self: any, app: App)
	if not self.apps[app.id] then
		table.insert(self.order, app.id)
	end
	self.apps[app.id] = app
end

-- Runs `fn(appId)` whenever any app opens, before the app's own show: the modules that start
-- over each time the player opens an app, whichever app it is (today's Shopping, Community,
-- People, Messages and Skills resets).
function Shell.everyOpen(self: any, fn: (appId: string) -> ())
	table.insert(self.hooks, fn)
end

function Shell.get(self: any, id: string): App?
	return self.apps[id]
end

-- Builds every app that has a build step, in the order they were added.
function Shell.build(self: any, ctx: any, root: any)
	for _, id in self.order do
		local app = self.apps[id]
		if app.build then
			app.build(ctx, root)
		end
	end
end

-- Opens an app: hides the one open before it, runs the every-open hooks, then the app's own show.
-- An app with no screen yet ("Coming soon") still opens, and the hooks still run, as before the
-- contract; show returns false for it.
function Shell.show(self: any, id: string, route: { string }?, params: { [string]: any }?): boolean
	local app = self.apps[id]
	local before = self.open and self.apps[self.open]
	if before and before ~= app and before.hide then
		before.hide()
	end
	self.open = id
	for _, hook in self.hooks do
		hook(id)
	end
	if app and app.show then
		app.show(route or {}, params)
	end
	return app ~= nil
end

-- Draws the open app into `body`. False when no app is open or it has nothing to draw (the shell
-- then shows "Coming soon").
function Shell.draw(self: any, body: any): boolean
	local app = self.open and self.apps[self.open]
	if app and app.draw then
		app.draw(body)
		return true
	end
	return false
end

-- Back inside the open app: true if it went back a screen (redraw it), false to go home.
function Shell.back(self: any): boolean
	local app = self.open and self.apps[self.open]
	if app and app.back then
		return app.back()
	end
	return false
end

-- The phone went home: the open app is hidden.
function Shell.home(self: any)
	local app = self.open and self.apps[self.open]
	self.open = nil
	if app and app.hide then
		app.hide()
	end
end

-- The phone's layout changed: the open app hears of it.
function Shell.layout(self: any, layout: any)
	local app = self.open and self.apps[self.open]
	if app and app.onLayout then
		app.onLayout(layout)
	end
end

-- One app of a module written before the contract, in the contract's shape.
function ShellModule.legacy(id: string, module: Legacy, options: LegacyOptions?): App
	local o: LegacyOptions = options or {}
	local app: App = { id = id }
	local screen = module.screens and module.screens[id]
	if screen then
		app.draw = screen
	end
	local reset = module.reset
	if reset and o.resetOnShow then
		app.show = function()
			reset(id)
		end
	end
	if reset and o.resetOnHide then
		app.hide = function()
			reset(id)
		end
	end
	local back = module.back
	if back then
		app.back = function(): boolean
			return back(id)
		end
	end
	return app
end

return ShellModule
