--!strict
-- Shared stores for the phone (P12.2 section 5): one copy of each piece of server data (the wallet,
-- calls, contacts, inventory and so on) that every app reads, instead of each app keeping its own
-- copy or polling. An app draws only while it's shown: a change while it's hidden marks it dirty,
-- and it redraws once when it's shown again.
--
-- Pure Luau with no requires and no Roblox APIs, so Lune can test it.

export type Store<T> = {
	get: (self: Store<T>) -> T,
	set: (self: Store<T>, value: T) -> (),
	update: (self: Store<T>, fn: (T) -> T) -> (),
	subscribe: (self: Store<T>, fn: (T) -> ()) -> () -> (),
}

local StoreModule = {}

local Store = {}
Store.__index = Store

function StoreModule.new<T>(initial: T): Store<T>
	local self = setmetatable({ value = initial, listeners = {} }, Store)
	return (self :: any) :: Store<T>
end

function Store.get(self: any): any
	return self.value
end

-- Sets the value and tells every listener. Listeners added or removed while it's telling them
-- take effect from the next change.
function Store.set(self: any, value: any)
	self.value = value
	local listeners = table.clone(self.listeners)
	for _, fn in listeners do
		fn(value)
	end
end

function Store.update(self: any, fn: (any) -> any)
	self:set(fn(self.value))
end

-- Calls `fn` on every change; returns the function that stops it.
function Store.subscribe(self: any, fn: (any) -> ()): () -> ()
	table.insert(self.listeners, fn)
	return function()
		local i = table.find(self.listeners, fn)
		if i then
			table.remove(self.listeners, i)
		end
	end
end

export type Watch = {
	shown: () -> (), -- the app is shown: redraws once if anything changed while it was hidden
	hidden: () -> (),
	dirty: () -> boolean,
	stop: () -> (),
}

-- Redraws an app when any of `stores` changes: at once while it's shown, once when it's next shown
-- otherwise. `visible`: is the app shown right now.
function StoreModule.watch(stores: { any }, visible: boolean, redraw: () -> ()): Watch
	local state = { visible = visible, dirty = false }
	local stops = {}
	for _, store in stores do
		table.insert(
			stops,
			store:subscribe(function()
				if state.visible then
					redraw()
				else
					state.dirty = true
				end
			end)
		)
	end
	return {
		shown = function()
			state.visible = true
			if state.dirty then
				state.dirty = false
				redraw()
			end
		end,
		hidden = function()
			state.visible = false
		end,
		dirty = function()
			return state.dirty
		end,
		stop = function()
			for _, stop in stops do
				stop()
			end
			table.clear(stops)
		end,
	}
end

return StoreModule
