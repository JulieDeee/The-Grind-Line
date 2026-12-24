--!strict
-- Which tool a job uses, when a player owns more than one for the same work (the Pro and the Commercial
-- Pressure Washer, 2026-12-24): how Inventory groups them, what its switches offer, and the words about
-- them in Shopping and Inventory. One choice counts for every job (Julie, 2026-12-24: no more switches
-- by job).
-- Pure Luau: everything comes in, so Lune tests it. The server decides what's in use
-- (InventoryService); this only shows it.

export type Tool = { id: string, name: string, slot: string, tier: number, jobs: { string } }
export type Choice = { id: string, label: string }
export type Cell = { index: number, share: number } -- its share of the row's width
export type Row = { Cell }

local ToolChoice = {}

-- Items.TIERS as a switch says them.
ToolChoice.SHORT = { "Standard", "Pro", "Commercial", "Industrial", "Elite" }

local LETTER = 7 -- about one letter's width in a switch (13 px, bold)
local SIDES = 10 -- the room beside a switch's word, both sides together
local TAP = 44 -- the narrowest a choice can be
local CAPITAL = 8.2 -- one letter's width in the maker's badge (12 px capitals)

-- The owned tools, one group per kind of work in the order they come, the plainest tool first.
function ToolChoice.groups(tools: { any }): { { any } }
	local groups: { { any } }, bySlot: { [string]: { any } } = {}, {}
	for _, tool in tools do
		if not bySlot[tool.slot] then
			bySlot[tool.slot] = {}
			table.insert(groups, bySlot[tool.slot])
		end
		table.insert(bySlot[tool.slot], tool)
	end
	for _, group in groups do
		table.sort(group, function(a, b)
			if a.tier ~= b.tier then
				return a.tier < b.tier
			end
			return a.id < b.id
		end)
	end
	return groups
end

-- What a switch offers: the free Standard tool, then the owned ones. Two of the same tier go by their
-- own names.
function ToolChoice.choices(standard: any?, tools: { any }): { Choice }
	local all = table.clone(tools)
	if standard then
		table.insert(all, 1, standard)
	end
	local perTier: { [number]: number } = {}
	for _, tool in all do
		perTier[tool.tier] = (perTier[tool.tier] or 0) + 1
	end
	local out = {}
	for _, tool in all do
		local short = ToolChoice.SHORT[tool.tier]
		table.insert(
			out,
			{ id = tool.id, label = if short and perTier[tool.tier] == 1 then short else tool.name }
		)
	end
	return out
end

-- The choice a switch shows as on: what every job uses. None while an old save still has a job with its
-- own choice (`byJob`: job -> slot -> tool id), so any tap sets every job alike.
function ToolChoice.chosen(
	slot: string,
	equipped: string?,
	standardId: string?,
	byJob: { [string]: { [string]: string } }
): string?
	local id = equipped or standardId
	for _, choice in byJob do
		if choice[slot] ~= nil and choice[slot] ~= id then
			return nil
		end
	end
	return id
end

-- How a switch's choices stand in `width` px: two are halves; more share a row by their words'
-- lengths, on as many rows as they need.
function ToolChoice.rows(choices: { Choice }, width: number): { Row }
	if #choices <= 2 then
		local row = {}
		for i in choices do
			table.insert(row, { index = i, share = 1 / #choices })
		end
		return { row }
	end
	local rows: { Row }, row: Row, used = {}, {}, 0
	local function close()
		local spare = math.max(0, width - used) / #row
		for _, cell in row do
			cell.share = (cell.share + spare) / math.max(width, used)
		end
		table.insert(rows, row)
		row, used = {}, 0
	end
	for i, choice in choices do
		local need = math.max(TAP, #choice.label * LETTER + SIDES)
		if #row > 0 and used + need > width then
			close()
		end
		table.insert(row, { index = i, share = need })
		used += need
	end
	close()
	return rows
end

-- The jobs' names. Two customers' jobs can share one ("Dock Apron Wash: North Half"): those say whose.
function ToolChoice.jobNames(
	jobIds: { string },
	nameOf: (jobId: string) -> string,
	customerOf: (jobId: string) -> string?
): { string }
	local times: { [string]: number } = {}
	for _, jobId in jobIds do
		local name = nameOf(jobId)
		times[name] = (times[name] or 0) + 1
	end
	local out = {}
	for _, jobId in jobIds do
		local name = nameOf(jobId)
		local customer = if times[name] > 1 then customerOf(jobId) else nil
		table.insert(out, if customer then `{name} ({customer})` else name)
	end
	return out
end

-- "Garden Cleanup, Grounds Gardening and Center Gardening"
function ToolChoice.join(names: { string }): string
	if #names <= 1 then
		return names[1] or ""
	end
	return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

-- A tool's jobs in a sentence, a long list by its number.
local MOST = 4

function ToolChoice.usedOn(names: { string }): string
	return if #names > MOST
		then `Used on {#names} jobs. Shopping lists them on the tool's page.`
		else `Used on {ToolChoice.join(names)}.`
end

-- What a finished purchase says about using the tool. `better`: the better tool of the same kind
-- that stays in use (nil: the new one is used at once).
function ToolChoice.bought(fullName: string, names: { string }, better: string?): string
	if better then
		return `{fullName} is yours. Your {better} stays in use. Switch any time in Inventory.`
	end
	local jobs = if #names > MOST then `all {#names} jobs it fits` else ToolChoice.join(names)
	return `{fullName} is yours. It's now selected for {jobs}.`
end

-- What a product's page says when no job uses the tool; `inUse`: the bought tools used instead.
function ToolChoice.notInUse(inUse: { any }): string
	if #inUse == 0 then
		return "Not in use: you chose Standard tools."
	elseif #inUse == 1 then
		return `Not in use: you chose your {inUse[1].name}.`
	end
	return "Not in use: you chose your other tools."
end

-- Does "HARTWELL COMMERCIAL" fit in `width` px, or only the tier? (`sides`: the badge's own room.)
function ToolChoice.badgeFits(brand: string, tier: string, width: number, sides: number): boolean
	return (#brand + #tier) * CAPITAL + 4 + sides <= width
end

return ToolChoice
