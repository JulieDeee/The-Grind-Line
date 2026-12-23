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

export type Rect = { x: number, y: number, w: number, h: number }

-- Whether two boxes on the screen overlap.
function Notices.meets(a: Rect, b: Rect): boolean
	return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

-- Where a new medal's notice goes: under the HUD's top-left column (its pills). Driving on a small
-- phone, the steering control is there (its top is `steerTop`), so the notice goes beside the lowest
-- pills, above the control. Everything in screen pixels; the notice is `tall` high.
function Notices.medalSpot(
	left: number,
	top: number,
	pills: { Rect },
	tall: number,
	steerTop: number?
): (number, number)
	local bottom = top
	for _, p in pills do
		bottom = math.max(bottom, p.y + p.h)
	end
	if not steerTop or bottom + 12 + tall <= steerTop then
		return left, bottom + 12
	end
	local y = math.min(bottom, steerTop - 8) - tall
	local x = left
	for _, p in pills do
		if p.y < y + tall and p.y + p.h > y then
			x = math.max(x, p.x + p.w + 8)
		end
	end
	return x, y
end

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
