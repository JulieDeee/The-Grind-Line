--!strict
-- Window cleaning (Milestone 3): which buildings' windows get cleaned and which panes. Data and
-- pure helpers only, so it can be tested with Lune. JobService finds the panes in the place.
--
-- A window site is a customer's building: a house in Workspace.Maplewood (by its Address
-- attribute), or a building listed in BUILDINGS. Its panes are the glass parts named in PANES that
-- a player on the ground can reach with the pole (the pane's top at most MAX_TOP above the
-- ground) and stand in front of (nothing solid STAND studs out from the glass). Second-floor
-- windows are left out.
-- (Level 11) The pane is the glass part's thinnest way through, however the part is turned, and
-- JobService finds its outdoor side (Windows.outdoor): the side with open sky above its looks out
-- (just past an awning or a canopy counts); where both have it, a level look that goes clearly
-- farther. Maplewood's buildings turn each pane so its back faces out; where the looks can't
-- tell, that rule still holds there (outside Workspace.Westbridge) for a pane thin along its own
-- z. Any other pane it can't tell about is left out (a booth or partition with a ceiling on both
-- sides, a cabinet, glass under a very deep canopy), and so are a vehicle's glass and glass marked
-- NOT_WINDOW, so no window is cleaned from inside. Westbridge's and Motor Row's builders leave
-- their panes unturned, which the back-faces-out rule read the wrong way round (World's Studio
-- check, 2026-12-19).
-- A job cleans up to MAX_SPOTS spots: whole panes, the front ones first (nearest the customer's
-- door or front garden), so a big building gets its front windows done, not a scatter.

local Windows = {}

-- Buildings that aren't houses, by the customer's address: the path under Workspace.
Windows.BUILDINGS = {
	["Maple Market"] = { "MainStreet", "Grocery" },
	["Spoke & Pedal"] = { "MainStreet", "BikeShop" },
	["Threads"] = { "MainStreet", "Clothing" },
	["Hartwell Hardware"] = { "MainStreet", "Hardware" },
	["Community Center"] = { "CommunityCenter" },
	-- (Level 11) Harvest Foods' brick office front (Mrs. Becker): only the office block's glass. The
	-- model keeps its old name, KeystoneFoods (World, 2026-12-19).
	["Harvest Foods"] = { "Westbridge", "CommercePark", "KeystoneFoods", "Shell", "OfficeBlock" },
} :: { [string]: { string } }

-- Glass parts that are windows (not mirrors, door slabs, garage lites or the thin side lights).
Windows.PANES = { Glass = true, TransomGlass = true } :: { [string]: boolean }

-- (Level 11) A builder sets this attribute to true on glass that isn't a window, or on a model or
-- folder holding it: a key cabinet, a door on a stand (Premier Automotive's, Executive
-- Development, 2026-12-19). The window job leaves it all out.
Windows.NOT_WINDOW = "NotWindow"

-- Studs from the ground: a pane's top may be this high (the pole reaches it), its middle at least
-- this low above the ground (not a basement light).
Windows.MAX_TOP = 12
Windows.MIN_MIDDLE = 2

-- Where the player stands to clean a pane: this far out from the glass (tried in order). The far
-- ones reach over a shop's produce stand or bench with the pole (Config/Jobs WindowCleaning
-- `ahead` + `reach` covers up to 5.4 studs out).
Windows.STAND = { 2.5, 3.5, 4.5, 5 }

-- Most spots one job cleans.
Windows.MAX_SPOTS = 90

-- (Level 11) Finding a pane's outdoor side: the looks start PROBE_OUT studs out from the glass on
-- each side. Three go level, out across the ground, to at most REACH, at the pane's height, and
-- three more at CHEST above the ground (under an awning that hangs right in front of a transom).
-- They stop at anything solid, glass too, so a look can't leave a room through its windows.
-- Along each, every SKY_STEP studs up to SKY_SEARCH out, a look goes up to SKY_UP: open sky if
-- nothing solid is in the way (glass is seen through). A side wins on reach only by REACH_MARGIN.
-- SKY_SEARCH was measured on the place (2026-12-19): 4.5 misses Brightwater's canopy, and at 10.5
-- an Enterprise Center booth saw out through the lobby's glass wall.
Windows.PROBE_OUT = 3
Windows.SKY_UP = 80
Windows.SKY_SEARCH = 7.5
Windows.SKY_STEP = 1.5
Windows.CHEST = 3
Windows.REACH = 60
Windows.REACH_MARGIN = 10

-- A part's axes, 1 to 3 for its X, Y and Z: the thin one through the glass, the one that stands
-- up, and the one across. `sizes` are the part's size along each; `ups` how upright each is
-- (|the axis's Y|, 0 to 1). nil if the thin one isn't level or none stands up. On a tie the
-- thin one is Z first (the house kit's way), then X, then Y.
function Windows.axes(sizes: { number }, ups: { number }): (number?, number?, number?)
	local thin = 3
	for _, i in { 1, 2 } do
		if sizes[i] < sizes[thin] then
			thin = i
		end
	end
	if ups[thin] > 0.44 then
		return nil, nil, nil -- lying down or tilted
	end
	local a, b = (thin % 3) + 1, ((thin + 1) % 3) + 1
	if ups[a] < ups[b] then
		a, b = b, a
	end
	if ups[a] < 0.9 then
		return nil, nil, nil
	end
	return thin, a, b
end

export type Look = { sky: boolean, reach: number }

-- Which side of a pane is outdoors, from the looks out of each: 1 for the first side, -1 for the
-- other, nil if it can't tell. Open sky on one side only decides it. With sky on both, the side
-- that looks clearly farther; with sky on neither, nil, however far either looks (a booth in a
-- long lobby looks far one way and near the other).
function Windows.outdoor(first: Look, other: Look): number?
	if first.sky ~= other.sky then
		return if first.sky then 1 else -1
	end
	if not first.sky then
		return nil
	end
	if first.reach >= other.reach + Windows.REACH_MARGIN then
		return 1
	elseif other.reach >= first.reach + Windows.REACH_MARGIN then
		return -1
	end
	return nil
end

-- The spots on a pane width by height: offsets (across, up) from its middle.
function Windows.cells(width: number, height: number, cellSize: number): { { number } }
	local cols = math.max(1, math.floor(width / cellSize + 0.5))
	local rows = math.max(1, math.floor(height / cellSize + 0.5))
	local cells = {}
	for row = 1, rows do
		for col = 1, cols do
			table.insert(cells, {
				(col - 0.5) / cols * width - width / 2,
				(row - 0.5) / rows * height - height / 2,
			})
		end
	end
	return cells
end

-- Which panes a job cleans: given each pane's spot count and distance from the front, the nearest
-- panes whose spots fit in maxSpots (always at least the nearest one). Returns pane numbers, nearest
-- first.
function Windows.choose(spots: { number }, distances: { number }, maxSpots: number): { number }
	local order = {}
	for i = 1, #spots do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return distances[a] < distances[b]
	end)
	local chosen, total = {}, 0
	for _, i in order do
		if #chosen == 0 or total + spots[i] <= maxSpots then
			table.insert(chosen, i)
			total += spots[i]
		end
	end
	return chosen
end

-- (Julie's Level 11 and 12 playtest, 2026-12-20, section 3: "the same physical target selected
-- repeatedly") A building with more glass than one job cleans: its panes in groups of neighbours,
-- each up to maxSpots, the one at the front first. Jobs there take the groups in turn (JobService),
-- so the same windows aren't the ones cleaned every time. `apart(a, b)`: how far pane a is from
-- pane b. A last group under 60% of the first's spots is left out, so no job is much shorter;
-- with glass for only one job, the one group is today's choice.
function Windows.groups(
	spots: { number },
	distances: { number },
	apart: (a: number, b: number) -> number,
	maxSpots: number
): { { number } }
	local left: { number } = {}
	for i = 1, #spots do
		if spots[i] > 0 then
			table.insert(left, i)
		end
	end
	local groups = {}
	while #left > 0 do
		local anchor = left[1]
		for _, i in left do
			if distances[i] < distances[anchor] then
				anchor = i
			end
		end
		local near = {}
		for k, i in left do
			near[k] = apart(anchor, i)
		end
		local counts = {}
		for k, i in left do
			counts[k] = spots[i]
		end
		local group = {}
		for _, k in Windows.choose(counts, near, maxSpots) do
			table.insert(group, left[k])
		end
		table.insert(groups, group)
		local taken = {}
		for _, i in group do
			taken[i] = true
		end
		local rest = {}
		for _, i in left do
			if not taken[i] then
				table.insert(rest, i)
			end
		end
		left = rest
	end
	local function total(group: { number }): number
		local n = 0
		for _, i in group do
			n += spots[i]
		end
		return n
	end
	local kept = { groups[1] }
	for g = 2, #groups do
		if total(groups[g]) >= 0.6 * total(groups[1]) then
			table.insert(kept, groups[g])
		end
	end
	return if groups[1] then kept else {}
end

return Windows
