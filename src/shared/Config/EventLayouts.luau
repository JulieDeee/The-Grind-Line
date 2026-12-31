--!strict
-- The events of Levels 15 to 18 (docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md, section 4): where each piece
-- goes. Pure, so tests can load it; Config/WorkSites gives each one to its job, and JobService sets the pieces
-- down (Services/EventPieces builds them). `step`: the job's step that puts it out, 0 = there from the start;
-- `facing`: degrees from north (-Z) toward +X. `goes`: it's all cleared away a little after the job, so nothing
-- stays on the place's grass or in its people's way (Event Setup's own chairs stay until the next event).
-- Read from the builders' files (Commons, TownHall, PremierAutomotive), still to be seen in Studio.
export type Mark = { x: number, z: number, item: string, facing: number, step: number, y: number? }
export type Layout = { y: number, marks: { Mark }, goes: boolean? }

local EventLayouts = {}

EventLayouts.HIGH_TOP = 3.3 -- a high table's top over its ground (EventCocktailTable)
EventLayouts.TABLE_TOP = 2.5 -- a dinner table's (EventPieces)
local CLOTH = 0.04 -- a cloth's thickness on it

-- The point `r` from (cx, cz) in the direction `facing`.
local function out(cx: number, cz: number, r: number, facing: number): (number, number)
	local a = math.rad(facing)
	return cx + math.sin(a) * r, cz - math.cos(a) * r
end

-- (Level 15) Mrs. Bennett's garden party on Town Hall's lawn (x -97.5..-38, z -506..-457, top 0.12): five high
-- tables round each of its two trees, 8 from the trunk, a centerpiece on each, and eight chairs in the shade by
-- each trunk, in pairs, facing out between the tables. (Timed in Studio 2026-12-29: with four a tree it took 75 s of
-- its 90.)
EventLayouts.TOWN_HALL_TREES = {
	{ x = -76, z = -490, first = 0 }, -- the oak
	{ x = -54, z = -470, first = 36 }, -- the pink blossom
}
function EventLayouts.gardenParty(): Layout
	local marks: { Mark } = {}
	local y = 0.12
	for _, tree in EventLayouts.TOWN_HALL_TREES do
		for k = 0, 4 do
			local facing = tree.first + k * 72
			local x, z = out(tree.x, tree.z, 8, facing)
			table.insert(marks, { x = x, z = z, item = "EventCocktailTable", facing = 0, step = 1 })
			local top = y + EventLayouts.HIGH_TOP
			table.insert(marks, { x = x, y = top, z = z, item = "EventHighTopFlowers", facing = 0, step = 2 })
			if k < 4 then
				-- between two tables, so nobody sits looking at a table's cover
				for _, side in { -12.5, 12.5 } do
					local seat = facing + 36 + side
					local sx, sz = out(tree.x, tree.z, 4.6, seat)
					table.insert(
						marks,
						{ x = sx, z = sz, item = "EventChiavari", facing = seat % 360, step = 3 }
					)
				end
			end
		end
	end
	return { y = y, marks = marks, goes = true }
end

-- (Level 16) Ms. Parker's wedding on the field beside the Community Center (grass at 0): the arch to the north,
-- the bride and groom's table before it, both looking south over six round tables for six. In the clearing between
-- three of the field's trees, 12 and more from every trunk (2026-12-31: drawn 10 west and 17 south of here at first,
-- with a trunk among the chairs), and all of it on the field's middle stop.
EventLayouts.WEDDING = {
	x = 140,
	arch = -167,
	couple = -161.5,
	seats = -163.7,
	columns = { 127, 140, 153 },
	rows = { -149, -136 },
}
EventLayouts.FIELD_TREES = { { 140, -120 }, { 140, -180 }, { 170, -160 }, { 185, -90 } }
function EventLayouts.wedding(): Layout
	local marks: { Mark } = {}
	local W = EventLayouts.WEDDING
	table.insert(marks, { x = W.x, z = W.arch, item = "EventWeddingArch", facing = 180, step = 1 })
	table.insert(marks, { x = W.x, z = W.couple, item = "EventCouplesTable", facing = 180, step = 1 })
	for _, x in { W.x - 1.35, W.x + 1.35 } do
		table.insert(marks, { x = x, z = W.seats, item = "EventChiavari", facing = 180, step = 3 })
	end
	for _, z in W.rows do
		for _, x in W.columns do
			table.insert(marks, { x = x, z = z, item = "EventRoundTable", facing = 0, step = 2 })
			for k = 0, 5 do
				local at = 30 + k * 60
				local cx, cz = out(x, z, 3.95, at)
				table.insert(
					marks,
					{ x = cx, z = cz, item = "EventChiavari", facing = (at + 180) % 360, step = 3 }
				)
			end
			local top = EventLayouts.TABLE_TOP
			table.insert(
				marks,
				{ x = x, y = top, z = z, item = "EventRoundTableFlowers", facing = 0, step = 4 }
			)
		end
	end
	return { y = 0, marks = marks, goes = true }
end

-- (Level 17) Mr. Quinn's New Car Night on the display plaza (top 0.8, x 208..285, z -553..-524), round the west
-- side of the turntable (its middle (253, -538.5), 10.5 round): six high tables with four glasses each, and
-- eight chairs behind them that look at the car. The customers' way to the doors (x 266 on) and the ramp
-- (x 222 and less) stay clear. The car is clean and part of the scene: nobody washes it.
EventLayouts.TURNTABLE = { x = 253, z = -538.5, r = 10.5 }
function EventLayouts.newCarNight(): Layout
	local marks: { Mark } = {}
	local y, T = 0.8, EventLayouts.TURNTABLE
	for k = -2.5, 2.5 do
		local x, z = out(T.x, T.z, 14, 270 + k * 24.8)
		table.insert(marks, { x = x, z = z, item = "EventCocktailTable", facing = 0, step = 1 })
		for g = 0, 3 do
			local at = 45 + g * 90
			local gx, gz = out(x, z, 0.6, at)
			local top = y + EventLayouts.HIGH_TOP
			table.insert(marks, { x = gx, y = top, z = gz, item = "EventFlute", facing = at, step = 2 })
		end
	end
	for k = -3.5, 3.5 do
		local at = 270 + k * 10
		local x, z = out(T.x, T.z, 21, at)
		table.insert(marks, { x = x, z = z, item = "EventChiavari", facing = (at + 180) % 360, step = 3 })
	end
	return { y = y, marks = marks, goes = true }
end

-- (Level 18) Ms. Parker's tent party on the lawn west of the bandstand (top 0.12): the white tent stands from
-- the start (x 50..90, z -657..-627); under it a dance floor of 24 panels, ten high tables at its sides and
-- along the south, and thirty chairs behind them.
EventLayouts.TENT = { x0 = 50, x1 = 90, z0 = -657, z1 = -627 }
EventLayouts.DANCE_FLOOR = { x0 = 61, x1 = 79, z0 = -654, z1 = -642, panel = 3 }
function EventLayouts.tentParty(): Layout
	local marks: { Mark } = {}
	local T, D = EventLayouts.TENT, EventLayouts.DANCE_FLOOR
	table.insert(
		marks,
		{ x = (T.x0 + T.x1) / 2, z = (T.z0 + T.z1) / 2, item = "EventTent", facing = 0, step = 0 }
	)
	for x = D.x0 + D.panel / 2, D.x1, D.panel do
		for z = D.z0 + D.panel / 2, D.z1, D.panel do
			table.insert(marks, { x = x, z = z, item = "EventDancePanel", facing = 0, step = 1 })
		end
	end
	for _, x in { 56.5, 83.5 } do
		for _, z in { -652, -646, -640 } do
			table.insert(marks, { x = x, z = z, item = "EventCocktailTable", facing = 0, step = 2 })
		end
	end
	for x = 61, 79, 6 do
		table.insert(marks, { x = x, z = -635.5, item = "EventCocktailTable", facing = 0, step = 2 })
	end
	for k = 0, 9 do
		table.insert(marks, { x = 52, z = -655 + k * 2, item = "EventChiavari", facing = 90, step = 3 })
		table.insert(marks, { x = 88, z = -655 + k * 2, item = "EventChiavari", facing = 270, step = 3 })
		table.insert(marks, { x = 61 + k * 2, z = -629, item = "EventChiavari", facing = 0, step = 3 })
	end
	return { y = 0.12, marks = marks, goes = true }
end

-- (Level 16) The party Ms. Vasquez's linens go to, on the event lawn (top 0.12): ten bare tables for four, their
-- chairs round them (step 0). A cloth on each (step 2), then a folded napkin at every chair (step 3).
function EventLayouts.partyLinens(): Layout
	local marks: { Mark } = {}
	local y = 0.12
	for _, z in { -604, -594 } do
		for x = 92, 128, 9 do
			table.insert(marks, { x = x, z = z, item = "EventBanquetTableBare", facing = 0, step = 0 })
			-- the cloth's mark is on the bare table's top
			local top = y + EventLayouts.TABLE_TOP
			table.insert(marks, { x = x, y = top, z = z, item = "EventTableCloth", facing = 0, step = 2 })
			for _, dx in { -1.5, 1.5 } do
				for _, side in { -1, 1 } do
					local facing = if side < 0 then 180 else 0
					table.insert(
						marks,
						{ x = x + dx, z = z + side * 2.2, item = "EventChiavari", facing = facing, step = 0 }
					)
					table.insert(marks, {
						x = x + dx,
						y = top + CLOTH,
						z = z + side * 0.8,
						item = "EventNapkin",
						facing = facing,
						step = 3,
					})
				end
			end
		end
	end
	return { y = y, marks = marks, goes = true }
end

return EventLayouts
