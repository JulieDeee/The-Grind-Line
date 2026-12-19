-- (F07.3) Which Threads clothing a screen loads when the player joins, and what waits until it's
-- needed, so the catalog can grow without every player downloading all of it before they play.
--
-- While the whole catalog fits JOIN_BUDGET (pictures, meshes and textures, each counted once), every
-- screen loads all of it at join: anything anyone puts on is already there (F07.3's first fix for
-- the see-through torso). Past the budget a screen loads, in order:
--   1. first: what the player wears (their saved outfit goes on once this is in);
--   2. soon: the pieces they own, while the budget lasts;
-- and after that only as needed: what other players in the server put on (their character's
-- ThreadsWearing attribute), and a piece the player opens in Shopping or the Wardrobe
-- (ClothingLoader.prefetch). The rest of the catalog is never downloaded.
--
-- Pure: no Roblox services, so the tests run it as it is.

local ClothingPlan = {}

-- Pieces of content (a picture, a mesh or a texture) every screen may load at join. The 16 pieces
-- of December 2026 need about 26.
ClothingPlan.JOIN_BUDGET = 60
-- The most pieces read from one character's ThreadsWearing (one per wear slot, with room to spare).
ClothingPlan.MAX_WORN = 16

export type Content = { [string]: { string } } -- item id -> the content it needs on screen
export type Plan = { mode: "all" | "some", first: { string }, soon: { string } }

-- The content these items need, each id once (also across calls sharing `seen`), in the order
-- given. Unknown items add nothing.
function ClothingPlan.contentOf(itemIds: { string }, content: Content, seen: { [string]: boolean }?): { string }
	local out: { string } = {}
	local done = seen or {}
	for _, itemId in itemIds do
		local ids = content[itemId]
		if ids then
			for _, id in ids do
				if not done[id] then
					done[id] = true
					table.insert(out, id)
				end
			end
		end
	end
	return out
end

-- Every item in the catalog, sorted, so every screen loads in the same order.
local function itemsOf(content: Content): { string }
	local out: { string } = {}
	for itemId in content do
		table.insert(out, itemId)
	end
	table.sort(out)
	return out
end

-- What to load at join. `worn` and `owned` are item ids (only needed when the catalog is past the
-- budget: "all" ignores them).
function ClothingPlan.atJoin(content: Content, worn: { string }?, owned: { string }?, budget: number?): Plan
	local limit = budget or ClothingPlan.JOIN_BUDGET
	local everything = ClothingPlan.contentOf(itemsOf(content), content)
	if #everything <= limit then
		return { mode = "all", first = everything, soon = {} }
	end
	local seen: { [string]: boolean } = {}
	local first = ClothingPlan.contentOf(worn or {}, content, seen)
	local soon: { string } = {}
	for _, id in ClothingPlan.contentOf(owned or {}, content, seen) do
		if #first + #soon >= limit then
			break
		end
		table.insert(soon, id)
	end
	return { mode = "some", first = first, soon = soon }
end

-- (Part R) Lists of pieces kept on characters and players as attributes (ThreadsWearing, ThreadsOn,
-- ThreadsLeftOff) are written two characters per piece: its place in the catalog in base 36. Roblox
-- refuses attribute text over 50 characters, and "id,id,..." passed that at three pieces: the
-- refusal stopped the dressing, so a saved outfit of three or more never went on (Part R, v86).
-- MAX_WORN pieces take 32 characters.
ClothingPlan.ATTRIBUTE_LIMIT = 50
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"

-- The wearable pieces' ids in catalog order (the numbering both ends use; the server and every
-- screen run the same catalog).
function ClothingPlan.order(items: { any }): { string }
	local out: { string } = {}
	for _, item in items do
		if type(item) == "table" and type(item.wear) == "string" and type(item.id) == "string" then
			table.insert(out, item.id)
		end
	end
	return out
end

-- `ids` as an attribute value: two characters each, unknown ones left out, at most MAX_WORN.
function ClothingPlan.encode(ids: { string }, order: { string }): string
	local out: { string } = {}
	for _, id in ids do
		local n = table.find(order, id)
		if n and n <= 36 * 36 and #out < ClothingPlan.MAX_WORN then
			local i = n - 1
			local hi, lo = i // 36 + 1, i % 36 + 1
			table.insert(out, string.sub(DIGITS, hi, hi) .. string.sub(DIGITS, lo, lo))
		end
	end
	return table.concat(out)
end

-- The ids in an attribute value written by `encode`, each once, unknown ones left out.
function ClothingPlan.decode(value: unknown, order: { string }): { string }
	local out: { string } = {}
	if type(value) ~= "string" then
		return out
	end
	for pair in string.gmatch(value, "%w%w") do
		local hi = string.find(DIGITS, string.sub(pair, 1, 1), 1, true)
		local lo = string.find(DIGITS, string.sub(pair, 2, 2), 1, true)
		local id = hi and lo and order[(hi - 1) * 36 + lo]
		if id and not table.find(out, id) and #out < ClothingPlan.MAX_WORN then
			table.insert(out, id)
		end
	end
	return out
end

-- The item ids in a character's ThreadsWearing attribute, unknown ones left out.
function ClothingPlan.wearing(value: unknown, content: Content, order: { string }): { string }
	local out: { string } = {}
	for _, id in ClothingPlan.decode(value, order) do
		if content[id] then
			table.insert(out, id)
		end
	end
	return out
end

return ClothingPlan
