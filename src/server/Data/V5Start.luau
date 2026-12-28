--!strict
-- Studio's version 5 start (2026-12-19, for QA's SAVE_FORMAT_V6_CHECK.md Part B). No requires and
-- no Roblox APIs (Lune tests).
--
-- Studio's API access is off, so every Studio play opens a new in-memory save, and a new save
-- starts at the current version: the save update from version 5 to 6 never runs. With this, a
-- Studio play can start on a version 5 save instead, and the update runs on it at load, the way it
-- will for every published save:
--   * before Play, in Edit mode: game.ServerStorage:SetAttribute("StudioV5Start", "xp=4000")
--     ("xp=…" is the save's TotalXP; "cash=…" and "stars=…" are optional; "fail" makes the update
--     fail on purpose, to show the save is left exactly as it was; "full" gives it a pro item in
--     every tool slot and XP in every skill, a well-used save for the attribute budget's check);
--   * PlayerDataService fills the new Studio save with a version 5 save (`fill`), runs the update
--     and the template fill as for any save, then prints what changed (`differences`);
--   * clear the attribute afterwards (SetAttribute("StudioV5Start", nil)).
-- Only in Studio, only on a new Studio save, never on a tester's save. The published game never
-- reads the attribute.

local V5Start = {}

V5Start.ATTRIBUTE = "StudioV5Start"

-- What a version 5 save holds besides its XP, cash and stars: a little of everything a player keeps
-- (skills, finished jobs, items owned and equipped, clothing worn, a furnished home, a contact, an
-- achievement), so the comparison after the update covers each kind of thing.
V5Start.SAMPLE = {
	cash = 2500,
	stars = 40,
	jobs = 60,
	skills = { Landscaping = 600, Cleaning = 450, Logistics = 300, CustomerService = 120 },
	items = { "CruiserBicycle", "ProLeafBlower" },
}

export type Spec = { xp: number, cash: number, stars: number, fail: boolean, full: boolean }

-- The attribute's value as a start, or nil for none (or a value it can't read). A bare number is
-- the TotalXP.
function V5Start.parse(value: unknown): Spec?
	if type(value) == "number" then
		value = `xp={value}`
	end
	if type(value) ~= "string" then
		return nil
	end
	local spec =
		{ xp = -1, cash = V5Start.SAMPLE.cash, stars = V5Start.SAMPLE.stars, fail = false, full = false }
	for word in value:lower():gmatch("[^%s,;]+") do
		local key, amount = word:match("^(%a+)=(%d+)$")
		if key == "xp" then
			spec.xp = tonumber(amount) :: number
		elseif key == "cash" then
			spec.cash = tonumber(amount) :: number
		elseif key == "stars" then
			spec.stars = tonumber(amount) :: number
		elseif word == "fail" then
			spec.fail = true
		elseif word == "full" then
			spec.full = true
		elseif tonumber(word) then
			spec.xp = tonumber(word) :: number
		else
			return nil
		end
	end
	return if spec.xp >= 0 then spec else nil
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end
V5Start.deepCopy = deepCopy

export type Context = {
	template: { [any]: any }, -- Data/Template
	slots: { [string]: string }, -- SAMPLE.items' ids -> their slot (Config/Items)
	tools: { [string]: string }?, -- ("full") item id -> slot: owned and equipped, one per tool slot
	skills: { string }?, -- ("full") every skill id (Config/Skills)
	contact: { id: string, job: string }?, -- a Maplewood customer and one of their jobs
	wear: { slot: string, id: string }?, -- a piece of clothing (Config/Lifestyle)
	furniture: { home: string, spot: string, id: string }?, -- a piece of furniture in a home
	achievement: string?, -- an achievement id
}

-- The parts of Homes a version 5 save never had (home buying, 2026-12-27).
V5Start.HOME_PARTS = { "Owned", "Interiors", "Visit", "Calls" }

-- Fills an open Studio save (`target`, the profile's Data) as a version 5 save: everything in it is
-- removed, the template copied in, and then what a version 5 save had. A version 5 save never had
-- UnleveledXP (the update adds it), IconPacks (Reconcile adds it, 2026-12-20) or CurveCreditXP (the
-- curve move adds it, 2026-12-20), nor the parts of Homes that came with buying one (Reconcile adds them,
-- 2026-12-27), so they're left out.
function V5Start.fill(target: { [any]: any }, spec: Spec, ctx: Context, now: number)
	for k in target do
		target[k] = nil
	end
	for k, v in ctx.template do
		target[k] = deepCopy(v)
	end
	local data = target :: any
	data.DataVersion = 5
	data.UnleveledXP = nil
	data.IconPacks = nil
	data.CurveCreditXP = nil
	for _, part in V5Start.HOME_PARTS do
		data.Homes[part] = nil
	end
	data.TotalXP = spec.xp
	data.Cash = spec.cash
	data.Stars = spec.stars
	data.FirstJoinTime = now - 86400
	data.LastJoinTime = now - 3600
	data.Stats.JobsCompleted = V5Start.SAMPLE.jobs
	data.Stats.LifetimeEarnings = spec.cash * 3
	for skill, xp in V5Start.SAMPLE.skills do
		data.SkillXP[skill] = xp
	end
	for _, id in V5Start.SAMPLE.items do
		data.Inventory.Items[id] = { boughtAt = now - 7200, price = 0 }
		local slot = ctx.slots[id]
		if slot then
			data.Inventory.Equipped[slot] = id
		end
	end
	if spec.full then
		for id, slot in ctx.tools or {} do
			data.Inventory.Items[id] = { boughtAt = now - 7000, price = 0 }
			data.Inventory.Equipped[slot] = id
		end
		for _, skill in ctx.skills or {} do
			data.SkillXP[skill] = math.max(data.SkillXP[skill] or 0, 200)
		end
	end
	if ctx.contact then
		data.Contacts[ctx.contact.id] = {
			unlocked = true,
			jobsDone = 3,
			byJob = { [ctx.contact.job] = 3 },
			metAt = now - 86000,
			lastJob = ctx.contact.job,
			lastJobAt = now - 4000,
		}
		data.Stats.ByJob[ctx.contact.job] = 3
	end
	if ctx.wear then
		data.Inventory.Items[ctx.wear.id] = { boughtAt = now - 5000, price = 0 }
		data.Wardrobe.Worn[ctx.wear.slot] = ctx.wear.id
	end
	if ctx.furniture then
		local f = ctx.furniture
		data.Inventory.Items[f.id] = { boughtAt = now - 6000, price = 0 }
		data.Homes.Current = f.home
		data.Homes.Layouts[f.home] = { Spots = { [f.spot] = f.id }, Decor = {} }
	end
	if ctx.achievement then
		data.Achievements[ctx.achievement] = { At = now - 50000 }
	end
end

-- Every place two saves differ: "path: before -> after", sorted. `ignore`: top-level keys left
-- out.
function V5Start.differences(before: any, after: any, ignore: { [string]: boolean }?): { string }
	local out = {}
	local function walk(a: any, b: any, path: string)
		if type(a) == "table" and type(b) == "table" then
			local keys = {}
			for k in a do
				keys[k] = true
			end
			for k in b do
				keys[k] = true
			end
			for k in keys do
				if path == "" and ignore and ignore[tostring(k)] then
					continue
				end
				walk(a[k], b[k], if path == "" then tostring(k) else `{path}.{k}`)
			end
		elseif a ~= b then
			table.insert(
				out,
				`{path}: {if type(a) == "table" then "{…}" else tostring(a)} -> {if type(b) == "table"
					then "{…}"
					else tostring(b)}`
			)
		end
	end
	walk(before, after, "")
	table.sort(out)
	return out
end

-- The update's steps with step 5 -> 6 made to fail half way (it changes the save, then stops), to
-- show a failed update leaves the save as it was.
function V5Start.failingSteps(steps: { [number]: (data: any) -> () }): { [number]: (data: any) -> () }
	local out = table.clone(steps)
	local real = steps[5]
	out[5] = function(data: any)
		if real then
			real(data)
		end
		data.TotalXP = -1
		error('a failure on purpose (StudioV5Start "fail")', 0)
	end
	return out
end

return V5Start
