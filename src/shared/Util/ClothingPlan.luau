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

-- The item ids in a character's ThreadsWearing attribute ("id,id,..."), unknown ones left out.
function ClothingPlan.wearing(value: unknown, content: Content): { string }
	local out: { string } = {}
	if type(value) ~= "string" then
		return out
	end
	for id in string.gmatch(value, "[^,]+") do
		if content[id] and not table.find(out, id) and #out < ClothingPlan.MAX_WORN then
			table.insert(out, id)
		end
	end
	return out
end

return ClothingPlan
