--!strict
-- The saved message list (Milestone 7.1; Config/Messages): adding, reading and cleaning. The server
-- adds messages; the Messages app (7.4) shows them by sender.
--
-- Pure Luau with no requires: Config/Messages comes in as an argument, so Lune can test it.

export type Button = { Label: string, Kind: string, Target: string }

export type Message = {
	Id: number,
	Kind: string,
	From: string,
	Text: string,
	At: number,
	Read: boolean,
	Button: Button?,
}

export type Box = { List: { Message }, NextId: number }

export type Config = {
	KINDS: { [string]: { enabled: boolean, keep: boolean? } },
	BUTTONS: { [string]: boolean },
	CAP: number,
	TEXT_MAX: number,
}

local Inbox = {}

function Inbox.empty(): Box
	return { List = {}, NextId = 1 }
end

local function cleanButton(raw: unknown, config: Config): Button?
	if type(raw) ~= "table" then
		return nil
	end
	local b = raw :: any
	if type(b.Label) ~= "string" or type(b.Kind) ~= "string" or type(b.Target) ~= "string" then
		return nil
	end
	if not config.BUTTONS[b.Kind] then
		return nil
	end
	return { Label = b.Label, Kind = b.Kind, Target = b.Target }
end

-- Adds a message, newest first, and drops the oldest past the cap. Refuses kinds that are unknown or
-- switched off (job offers are never a kind). Returns the message as saved, or nil and why.
function Inbox.add(
	box: Box,
	config: Config,
	kind: string,
	from: string,
	text: string,
	at: number,
	button: unknown?
): (Message?, string?)
	local k = config.KINDS[kind]
	if not k then
		return nil, "UnknownKind"
	elseif not k.enabled then
		return nil, "KindOff"
	elseif from == "" or text == "" then
		return nil, "Empty"
	end
	local msg: Message = {
		Id = box.NextId,
		Kind = kind,
		From = from,
		Text = string.sub(text, 1, config.TEXT_MAX),
		At = at,
		Read = false,
		Button = cleanButton(button, config),
	}
	box.NextId += 1
	table.insert(box.List, 1, msg)
	Inbox.trim(box, config)
	return msg, nil
end

-- Keeps the box within CAP: the oldest routine message goes first; a kind marked `keep` (an
-- introduction) goes only when nothing else is left to remove.
function Inbox.trim(box: Box, config: Config)
	while #box.List > config.CAP do
		local drop = #box.List
		for i = #box.List, 1, -1 do
			local k = config.KINDS[box.List[i].Kind]
			if not (k and k.keep) then
				drop = i
				break
			end
		end
		table.remove(box.List, drop)
	end
end

-- Marks every message read; returns how many changed.
function Inbox.markAllRead(box: Box): number
	local n = 0
	for _, m in box.List do
		if not m.Read then
			m.Read = true
			n += 1
		end
	end
	return n
end

function Inbox.unread(box: Box): number
	local n = 0
	for _, m in box.List do
		if not m.Read then
			n += 1
		end
	end
	return n
end

-- Unread count by sender.
function Inbox.unreadBy(box: Box): { [string]: number }
	local out: { [string]: number } = {}
	for _, m in box.List do
		if not m.Read then
			out[m.From] = (out[m.From] or 0) + 1
		end
	end
	return out
end

-- Marks a sender's messages read; returns how many changed.
function Inbox.markRead(box: Box, from: string): number
	local n = 0
	for _, m in box.List do
		if m.From == from and not m.Read then
			m.Read = true
			n += 1
		end
	end
	return n
end

-- Senders, the most recent first, each once: the app's conversation list.
function Inbox.threads(box: Box): { string }
	local out, seen = {}, {}
	for _, m in box.List do
		if not seen[m.From] then
			seen[m.From] = true
			table.insert(out, m.From)
		end
	end
	return out
end

-- A saved box as it should be: bad entries dropped, ids kept, the cap applied, NextId past them all.
-- Messages of a kind switched off later are kept (they were sent when it was on).
function Inbox.clean(raw: unknown, config: Config): Box
	local box = Inbox.empty()
	if type(raw) ~= "table" then
		return box
	end
	local r = raw :: any
	local highest = 0
	if type(r.List) == "table" then
		for _, m in r.List do
			if
				type(m) == "table"
				and type(m.Id) == "number"
				and type(m.Kind) == "string"
				and config.KINDS[m.Kind] ~= nil
				and type(m.From) == "string"
				and type(m.Text) == "string"
				and type(m.At) == "number"
			then
				table.insert(box.List, {
					Id = m.Id,
					Kind = m.Kind,
					From = m.From,
					Text = string.sub(m.Text, 1, config.TEXT_MAX),
					At = m.At,
					Read = m.Read == true,
					Button = cleanButton(m.Button, config),
				})
				highest = math.max(highest, m.Id)
				if #box.List >= config.CAP then
					break
				end
			end
		end
	end
	local nextId = if type(r.NextId) == "number" then math.floor(r.NextId) else 1
	box.NextId = math.max(nextId, highest + 1)
	return box
end

return Inbox
