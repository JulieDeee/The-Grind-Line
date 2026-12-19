--!strict
-- Window cleaning (Milestone 3): which buildings' windows get cleaned and which panes. Data and
-- pure helpers only, so it can be tested with Lune. JobService finds the panes in the place.
--
-- A window site is a customer's building: a house in Workspace.Maplewood (by its Address
-- attribute), or a building listed in BUILDINGS. Its panes are the glass parts named in PANES that
-- a player on the ground can reach with the pole (the pane's top at most MAX_TOP above the
-- ground) and stand in front of (nothing solid STAND studs out from the glass). Second-floor
-- windows are left out. The outdoor side of a pane is the back of the glass part (the shutters
-- and trim sit there on every building kit).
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

return Windows
