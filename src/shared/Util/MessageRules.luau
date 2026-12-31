--!strict
-- Which message is due, and its words (Milestone 7.4). The server (MessageService) asks; this module
-- decides from the player's state and the configs, with no Roblox APIs, so Lune can test it.
--
--   * thanks: after a finished job, maybe (chance by relationship, cooldowns, quality).
--   * introsDue: customers the player can work for now, hasn't met and hasn't had an introduction
--     from. Each introduces themselves once, ever.
--   * shopNews: one real product the player can buy now and doesn't own (or a store's news), never
--     the same product twice, from a shop owner the player knows.
--   * community: a message about something really on, once (or after its repeat time).
--   * nextDue: the one routine message due now, if any (introductions first).
--   * firstInbox: the few messages that greet the player when Messages opens.
--
-- MessageState (saved) holds the delivery history and the last times, so nothing repeats after
-- respawning or rejoining, and trimming the inbox never brings a message back.

export type Button = { Label: string, Kind: string, Target: string }

export type State = {
	Started: number?, -- when Messages first opened for this player (the first inbox was sent)
	Intros: { [string]: number }, -- customer -> when introduced (0: met before an introduction was due)
	Advertised: { [string]: number }, -- item id, "range:<tier>", "runners" or "info:<id>" -> when
	Community: { [string]: number }, -- community message id -> when last sent
	ThanksBy: { [string]: number }, -- customer -> when they last thanked
	ShopBy: { [string]: number }, -- shop -> when it last wrote
	LastThanks: number?,
	LastIntro: number?,
	LastShop: number?,
	LastCommunity: number?,
	LastAny: number?, -- the last routine message (not thank-yous)
	-- (Milestone 7.5) milestone id -> when its message was sent (Config/Milestones); once ever
	Milestones: { [string]: number },
}

export type Outgoing = {
	kind: string, -- Config/Messages KINDS id
	from: string, -- the sender: a Config/NPCs id
	text: string,
	button: Button?,
	key: string, -- what to remember it by in MessageState
	shop: string?, -- shop news: the Config/Messages SHOPS id (for its own spacing)
	-- (Level 11) a Westbridge introduction: the customers it introduces (its sender is whoever
	-- introduces them). Nil: the sender introduces themself, as in Maplewood.
	about: { string }?,
}

local MessageRules = {}

local function numberMap(raw: unknown): { [string]: number }
	local out: { [string]: number } = {}
	if type(raw) == "table" then
		for k, v in raw :: { [any]: any } do
			if type(k) == "string" and type(v) == "number" then
				out[k] = v
			end
		end
	end
	return out
end

local function num(v: unknown): number?
	return if type(v) == "number" then v else nil
end

function MessageRules.emptyState(): State
	return { Intros = {}, Advertised = {}, Community = {}, ThanksBy = {}, ShopBy = {}, Milestones = {} }
end

-- A saved state as it should be (old saves and bad values made safe).
function MessageRules.cleanState(raw: unknown): State
	local r: any = if type(raw) == "table" then raw else {}
	return {
		Started = num(r.Started),
		Intros = numberMap(r.Intros),
		Advertised = numberMap(r.Advertised),
		Community = numberMap(r.Community),
		ThanksBy = numberMap(r.ThanksBy),
		ShopBy = numberMap(r.ShopBy),
		LastThanks = num(r.LastThanks),
		LastIntro = num(r.LastIntro),
		LastShop = num(r.LastShop),
		LastCommunity = num(r.LastCommunity),
		LastAny = num(r.LastAny),
		Milestones = numberMap(r.Milestones),
	}
end

-- Fills {blanks}; a blank with no value is left out (with the space before it).
function MessageRules.fill(text: string, vars: { [string]: string }): string
	local out = string.gsub(text, " ?{(%w+)}", function(name: string)
		local v = vars[name]
		if v == nil then
			return ""
		end
		return nil :: any -- keep it; filled below
	end)
	out = string.gsub(out, "{(%w+)}", function(name: string)
		return vars[name] or ""
	end)
	return out
end

local function since(at: number?, now: number): number
	return if at then now - at else math.huge
end

-- How well a customer knows the player, from their jobs done (this one included).
function MessageRules.relationship(jobsDone: number): "New" | "Returning" | "Regular"
	if jobsDone <= 1 then
		return "New"
	elseif jobsDone < 5 then
		return "Returning"
	end
	return "Regular"
end

export type ThanksArgs = {
	config: any, -- Config/Messages
	texts: any, -- Config/MessageTexts
	npc: any, -- Config/NPCs entry
	jobId: string,
	job: any?, -- Config/Jobs entry
	quality: number, -- 0..1
	jobsDone: number, -- with this customer, this job included
	now: number,
	state: State,
	roll: number, -- 0..1, for the chance
	pick: (n: number) -> number, -- 1..n
}

-- A thank-you for a finished job, or nil and why not. Doesn't change the state.
function MessageRules.thanks(a: ThanksArgs): (Outgoing?, string?)
	local f = a.config.FREQUENCY.thanks
	local family = a.texts.FAMILY[a.jobId]
	local set = family and a.texts.THANKS[family]
	if not set or not a.npc then
		return nil, "NoText"
	elseif a.quality < f.minQuality then
		return nil, "Quality"
	elseif since(a.state.ThanksBy[a.npc.id], a.now) < f.perCustomerSeconds then
		return nil, "CustomerCooldown"
	elseif since(a.state.LastThanks, a.now) < f.anySeconds then
		return nil, "Cooldown"
	end
	local relation = MessageRules.relationship(a.jobsDone)
	if a.roll >= (f.chance[relation] or 0) then
		return nil, "Chance"
	end
	local text: string
	local special = a.texts.SPECIAL[a.npc.id] and a.texts.SPECIAL[a.npc.id][a.jobId]
	if special and a.pick(2) == 1 then
		text = special[a.pick(#special)]
	else
		local lines = if a.quality >= 0.95 then set.great else set.good
		text = lines[a.pick(#lines)]
		local extra = a.texts.RELATION[relation]
		if extra and #extra > 0 and a.pick(2) == 1 then
			text ..= " " .. extra[a.pick(#extra)]
		end
	end
	local vars = {
		done = if a.job and a.job.done then a.job.done else "the job",
		dog = if a.npc.dog then a.npc.dog.name else "your dog",
	}
	return {
		kind = "Thanks",
		from = a.npc.id,
		text = MessageRules.fill(text, vars),
		key = `thanks:{a.npc.id}`,
	},
		nil
end

-- Customers due an introduction now, the most recently opened first (highest level, then stars).
-- `met`: customers already in Contacts (they need none).
function MessageRules.introsDue(
	npcs: { [string]: any },
	texts: any,
	level: number,
	stars: number,
	met: { [string]: boolean },
	state: State
): { string }
	local out = {}
	for id, npc in npcs do
		if
			texts.INTROS[id]
			and npc.district == nil -- (Level 11) Westbridge's come through its own chain (westbridgeDue)
			and not met[id]
			and state.Intros[id] == nil
			and level >= npc.levelRequired
			and stars >= npc.starsRequired
		then
			table.insert(out, id)
		end
	end
	table.sort(out, function(a, b)
		local na, nb = npcs[a], npcs[b]
		if na.levelRequired ~= nb.levelRequired then
			return na.levelRequired > nb.levelRequired
		elseif na.starsRequired ~= nb.starsRequired then
			return na.starsRequired > nb.starsRequired
		end
		return a < b
	end)
	return out
end

function MessageRules.intro(texts: any, npcId: string): Outgoing
	local b = texts.INTRO_BUTTONS[npcId]
	return {
		kind = "NewCustomer",
		from = npcId,
		text = texts.INTROS[npcId],
		button = if b then table.clone(b) else nil,
		key = `intro:{npcId}`,
	}
end

export type ShopArgs = {
	config: any, -- Config/Messages
	texts: any, -- Config/MessageTexts
	items: { any }, -- Config/Items LIST
	tierName: (item: any) -> string?, -- an equipment tier's name ("Professional")
	level: number,
	owns: (itemId: string) -> boolean,
	bestTier: (slot: string) -> number, -- the highest tier owned in an equipment slot (0: none)
	knows: (npcId: string) -> boolean, -- met or introduced
	wearSlot: (item: any) -> string?, -- a clothing piece's slot ("Feet")
	now: number,
	state: State,
	pick: (n: number) -> number,
}

local function shopOf(texts: any, item: any): string?
	for shopId, s in texts.SHOP_LINES do
		for _, c in s.categories do
			if item.category == c then
				return shopId
			end
		end
	end
	return nil
end

-- Can this item be advertised to this player now?
local function advertisable(a: ShopArgs, item: any): boolean
	if not item.available or item.price <= 0 or (item.currency and item.currency ~= "Cash") then
		return false
	elseif item.grant ~= nil or item.listed == false then
		return false
	elseif a.owns(item.id) or a.state.Advertised[item.id] ~= nil then
		return false
	end
	if item.needs and not a.owns(item.needs) then
		local other = false -- (2026-12-25) the basket goes on either bicycle
		for _, id in item.orNeeds or {} do
			other = other or a.owns(id)
		end
		if not other then
			return false -- (Milestone 7A) a basket for a bike they don't have yet: not yet
		end
	end
	local need = (item.requires and item.requires.level) or item.level or 1
	if a.level < need then
		return false
	end
	local req = item.requires or {}
	if req.skill or req.certification or req.businessLevel then
		return false -- not reachable on level alone: not now
	end
	if item.category == "Equipment" and a.bestTier(item.slot) >= (item.tier or 1) then
		return false -- already has this tool or a better one
	end
	return true
end

local function itemLevel(item: any): number
	return (item.requires and item.requires.level) or item.level or 1
end

-- One piece of shop news due now (ignoring the time between messages), or nil.
function MessageRules.shopNews(a: ShopArgs): Outgoing?
	local f = a.config.FREQUENCY.shop
	local best: any = nil
	local bestShop: string? = nil
	for _, item in a.items do
		local shopId = shopOf(a.texts, item)
		local shop = shopId and a.config.SHOPS[shopId]
		if
			shop
			and shop.npc
			and a.knows(shop.npc)
			and since(a.state.ShopBy[shopId :: string], a.now) >= f.perShopSeconds
			and advertisable(a, item)
		then
			-- the newest unlocked first (most relevant), then the cheapest
			if
				not best
				or itemLevel(item) > itemLevel(best)
				or (itemLevel(item) == itemLevel(best) and item.price < best.price)
				or (itemLevel(item) == itemLevel(best) and item.price == best.price and item.id < best.id)
			then
				best, bestShop = item, shopId
			end
		end
	end
	if best and bestShop then
		local shop = a.config.SHOPS[bestShop]
		local lines = a.texts.SHOP_LINES[bestShop]
		local text: string
		local key = best.id
		local slot = a.wearSlot(best)
		local tier = if best.category == "Equipment" then a.tierName(best) else nil
		if a.texts.PRODUCT_LINES[best.id] then
			text = a.texts.PRODUCT_LINES[best.id]
		elseif slot and a.texts.PRODUCT_LINES[slot] and a.state.Advertised[`wear:{slot}`] == nil then
			text = a.texts.PRODUCT_LINES[slot]
			key = `wear:{slot}`
		elseif tier and lines.range and a.state.Advertised[`range:{tier}`] == nil then
			text = lines.range
			key = `range:{tier}`
		else
			text = lines.lines[a.pick(#lines.lines)]
		end
		local summary = if best.category == "Equipment" or best.category == "Vehicle"
			then best.benefits and best.benefits.summary
			else nil
		return {
			kind = "ShopNews",
			from = shop.npc,
			text = MessageRules.fill(text, { item = best.name, summary = summary, tier = tier } :: any),
			button = { Label = "View in Shopping", Kind = "Product", Target = best.id },
			-- the item itself is always remembered too (MessageService marks both)
			key = if key == best.id then key else `{key}|{best.id}`,
			shop = bestShop,
		}
	end
	-- No product: a store's own news, once each.
	for _, info in a.texts.STORE_INFO do
		local shop = a.config.SHOPS[info.shop]
		if
			shop
			and shop.npc
			and a.knows(shop.npc)
			and a.state.Advertised[`info:{info.id}`] == nil
			and since(a.state.ShopBy[info.shop], a.now) >= f.perShopSeconds
		then
			return {
				kind = "ShopNews",
				from = shop.npc,
				text = info.text,
				button = { Label = `Directions to {shop.name}`, Kind = "Directions", Target = info.shop },
				key = `info:{info.id}`,
				shop = info.shop,
			}
		end
	end
	return nil
end

export type CommunityArgs = {
	texts: any, -- Config/MessageTexts
	events: { [string]: any }, -- Config/Events byId
	level: number,
	eventStats: { [string]: { Joined: number?, Completed: number? } },
	now: number,
	state: State,
	pick: (n: number) -> number,
}

-- One community message due now (ignoring the time between messages), or nil.
function MessageRules.community(a: CommunityArgs): Outgoing?
	for _, m in a.texts.COMMUNITY do
		local last = a.state.Community[m.id]
		local again = last == nil or (m.repeatSeconds ~= nil and a.now - last >= m.repeatSeconds)
		local ok = again and a.level >= (m.level or 1)
		if ok and m.event then
			local event = a.events[m.event]
			local need = event and event.requires and event.requires.level or 1
			ok = event ~= nil and a.level >= need
			local s = a.eventStats[m.event] or {}
			if ok and m.when == "NotJoined" then
				ok = (s.Joined or 0) == 0
			elseif ok and m.when == "Completed" then
				ok = (s.Completed or 0) >= 1
			end
		end
		if ok then
			return {
				kind = "Community",
				from = m.from,
				text = m.texts[a.pick(#m.texts)],
				button = if m.button then table.clone(m.button) else nil,
				key = `community:{m.id}`,
			}
		end
	end
	return nil
end

export type DueArgs = {
	config: any,
	texts: any,
	npcs: { [string]: any },
	level: number,
	stars: number,
	met: { [string]: boolean },
	joinedAt: number, -- when the player joined this session
	shop: ShopArgs,
	community: CommunityArgs,
	now: number,
	state: State,
}

-- The routine message due now, if any: one at a time, introductions first, then community, then
-- shop news, each with its own spacing.
function MessageRules.nextDue(a: DueArgs): Outgoing?
	local f = a.config.FREQUENCY
	if a.state.Started == nil or a.now - a.joinedAt < f.joinQuietSeconds then
		return nil
	elseif since(a.state.LastAny, a.now) < f.minGapSeconds then
		return nil
	end
	if since(a.state.LastIntro, a.now) >= f.intro.gapSeconds then
		local due = MessageRules.introsDue(a.npcs, a.texts, a.level, a.stars, a.met, a.state)
		if due[1] then
			return MessageRules.intro(a.texts, due[1])
		end
	end
	if since(a.state.LastCommunity, a.now) >= f.community.gapSeconds then
		local c = MessageRules.community(a.community)
		if c then
			return c
		end
	end
	if since(a.state.LastShop, a.now) >= f.shop.gapSeconds then
		local s = MessageRules.shopNews(a.shop)
		if s then
			return s
		end
	end
	return nil
end

-- (Level 11) What Westbridge's welcome and introductions need to know about the player now.
export type WestbridgeArgs = {
	config: any, -- Config/Messages (FREQUENCY)
	texts: any, -- Config/MessageTexts (WESTBRIDGE_WELCOME, WESTBRIDGE_INTROS)
	level: number,
	unlockLevel: number, -- Westbridge's (Config/Districts)
	known: (npcId: string) -> boolean, -- in Contacts, or introduced
	jobsDone: (npcId: string) -> number, -- jobs finished for this customer (Contacts)
	levelOf: ((npcId: string) -> number)?, -- a customer's level (Config/NPCs levelRequired)
	joinedAt: number,
	now: number,
	state: State,
	-- (Level 11, L2) the customer of the first Level 11 call (Config/Calls FIRST_CALL), while that
	-- call is still to come: their introduction comes FREQUENCY.westbridge.firstGapSeconds after
	-- the welcome, and neither waits for the quiet after joining
	firstCall: string?,
}

-- (Level 11, the system approved 2026-12-19) The Westbridge message due now, if any: Mr. Collins's
-- welcome once the player reaches Westbridge's level, then one introduction at a time
-- (FREQUENCY.westbridge.gapSeconds apart), in WESTBRIDGE_INTROS order. One that waits on the
-- player's first finished job for a customer (`after`) is also due once that customer has been
-- introduced for fallbackSeconds, so missed or declined calls never stop a player meeting anyone;
-- while it waits, the ones after it still come. Westbridge's customers call only once introduced
-- (CallService), and MessageService doesn't hold these during a job.
-- (Level 11, Julie 2026-12-19 late, L2) While the first Level 11 call is still to come
-- (`firstCall`), the welcome and that customer's introduction don't wait for the quiet after
-- joining, and the introduction comes firstGapSeconds after the welcome. A save that met later
-- customers but never had hers gets it at once.
function MessageRules.westbridgeDue(a: WestbridgeArgs): Outgoing?
	local f = a.config.FREQUENCY
	if a.level < a.unlockLevel or a.state.Started == nil then
		return nil
	end
	-- (L2) the first call's customer, if they still need introducing
	local first = if a.firstCall and not a.known(a.firstCall) then a.firstCall else nil
	local quiet = a.now - a.joinedAt < f.joinQuietSeconds
	if quiet and not first then
		return nil
	end
	local welcome = a.texts.WESTBRIDGE_WELCOME
	local welcomedAt = a.state.Milestones[welcome.id]
	if welcomedAt == nil then
		return {
			kind = "District",
			from = welcome.from,
			text = welcome.text,
			button = if welcome.button then table.clone(welcome.button) else nil,
			key = `milestone:{welcome.id}`,
		}
	end
	local w = f.westbridge
	local waited = since(math.max(a.state.LastIntro or 0, welcomedAt), a.now)
	for _, entry in a.texts.WESTBRIDGE_INTROS do
		local pending, ready = false, true
		for _, id in entry.about do
			if not a.known(id) then
				pending = true
			end
			if a.levelOf and a.levelOf(id) > a.level then
				ready = false -- (2026-12-19) a Level 12 customer waits for Level 12
			end
		end
		if not pending or not ready then
			continue
		end
		if entry.after and a.jobsDone(entry.after) < 1 then
			local introduced = a.state.Intros[entry.after]
			if since(if introduced ~= nil then introduced else welcomedAt, a.now) < w.fallbackSeconds then
				continue -- not yet: the next one may be due
			end
		end
		local isFirst = first ~= nil and table.find(entry.about, first) ~= nil
		if (quiet and not isFirst) or waited < (if isFirst then w.firstGapSeconds else w.gapSeconds) then
			return nil -- one at a time, a gap apart
		end
		return {
			kind = "NewCustomer",
			from = entry.from,
			text = entry.text,
			button = if entry.button then table.clone(entry.button) else nil,
			key = `intro:{entry.about[1]}`,
			about = table.clone(entry.about),
		}
	end
	return nil
end

-- The first inbox when Messages opens: up to two introductions, then a community message or shop
-- news, at most FREQUENCY.firstInbox in all. Customers already met are marked so they never get an
-- introduction (MessageService saves `metIntros`).
function MessageRules.firstInbox(a: DueArgs): ({ Outgoing }, { string })
	local out: { Outgoing } = {}
	local limit = a.config.FREQUENCY.firstInbox
	local metIntros = {}
	for id in a.met do
		if a.texts.INTROS[id] and a.state.Intros[id] == nil then
			table.insert(metIntros, id)
		end
	end
	table.sort(metIntros)
	local due = MessageRules.introsDue(a.npcs, a.texts, a.level, a.stars, a.met, a.state)
	for i = 1, math.min(2, #due) do
		table.insert(out, MessageRules.intro(a.texts, due[i]))
	end
	if #out < limit then
		local c = MessageRules.community(a.community)
		if c then
			table.insert(out, c)
		end
	end
	if #out < limit then
		local s = MessageRules.shopNews(a.shop)
		if s then
			table.insert(out, s)
		end
	end
	while #out > limit do
		table.remove(out)
	end
	return out, metIntros
end

-- Records a sent message in the state (the caller saves it).
function MessageRules.remember(state: State, m: Outgoing, now: number)
	if m.kind == "Thanks" then
		state.ThanksBy[m.from] = now
		state.LastThanks = now
		return
	end
	state.LastAny = now
	if m.kind == "NewCustomer" then
		for _, id in m.about or { m.from } do
			state.Intros[id] = now
		end
		state.LastIntro = now
	elseif m.kind == "District" then
		state.Milestones[string.sub(m.key, #"milestone:" + 1)] = now -- (Level 11) once ever
	elseif m.kind == "Community" then
		state.Community[string.sub(m.key, #"community:" + 1)] = now
		state.LastCommunity = now
	elseif m.kind == "ShopNews" then
		for part in string.gmatch(m.key, "[^|]+") do
			state.Advertised[part] = now
		end
		state.LastShop = now
		if m.shop then
			state.ShopBy[m.shop] = now
		end
	end
end

return MessageRules
