--!strict
-- The phone's notice queue (P12.2 defect 1): every banner ("Messages unlocks at Level 5", a new
-- message, an invitation) goes through one queue.
-- - While the phone rings, notices wait, so none covers Answer and Decline.
-- - The player's own taps (the bell, a button they pressed) answer at once, even while it rings.
-- - Waiting notices keep their order. A repeat of one already waiting isn't added twice, and only
--   the newest few are kept, so a long call doesn't end in a flood.
--
-- Pure Luau with no requires and no Roblox APIs, so Lune can test it.

export type Notice = {
	text: string,
	icon: string?,
	app: string?, -- tapping the banner opens this app
	now: boolean?, -- the player's own action: shown at once, even while the phone rings
}

export type Queue = {
	push: (self: Queue, notice: Notice) -> (),
	hold: (self: Queue, held: boolean) -> (),
	take: (self: Queue) -> Notice?,
	size: (self: Queue) -> number,
}

local Notices = {}

Notices.CAP = 4 -- the most notices kept waiting

local Queue = {}
Queue.__index = Queue

function Notices.new(cap: number?): Queue
	local self = setmetatable({ waiting = {}, urgent = {}, held = false, cap = cap or Notices.CAP }, Queue)
	return (self :: any) :: Queue
end

function Queue.push(self: any, notice: Notice)
	if notice.now then
		table.insert(self.urgent, notice)
		return
	end
	for _, waiting in self.waiting do
		if waiting.text == notice.text then
			return
		end
	end
	table.insert(self.waiting, notice)
	while #self.waiting > self.cap do
		table.remove(self.waiting, 1)
	end
end

-- Holds notices back (true while the phone rings) or lets them go again.
function Queue.hold(self: any, held: boolean)
	self.held = held
end

-- The next notice to show, or nil. The player's own come first and are never held.
function Queue.take(self: any): Notice?
	if #self.urgent > 0 then
		return table.remove(self.urgent, 1)
	end
	if self.held or #self.waiting == 0 then
		return nil
	end
	return table.remove(self.waiting, 1)
end

function Queue.size(self: any): number
	return #self.waiting + #self.urgent
end

return Notices
