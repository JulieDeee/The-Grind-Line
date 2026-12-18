--!strict
-- (Milestone 12.4) Collision & Recovery: which site layouts let the flatbed tow truck (as built) in
-- and out? For each layout, each tow truck space, from Commerce Way both ways in, and out both ways,
-- with the other tow truck parked and the customer spaces full. Planning only.
-- Run (from tools/westbridge-plan): lune run motor-row-cr-layouts [layout name]
local process = require("@lune/process")
local S = require("./motor-row-sim")
local T = require("./tow-planner")
local P = require("./motor-row-plan")
local R = P.R

local tow: any = { w = 9.5, fo = 2.87, wb = 19.94, ro = 7.05, ctr = 36 }
tow.steer = math.asin(tow.wb / tow.ctr)
tow.length = tow.fo + tow.wb + tow.ro
local GAP = 1.5

-- a tow truck standing in a space: its rear axle and heading, from the space's centre and heading
local function parkedPose(cx: number, cz: number, h: number): any
	local mid = (tow.wb + tow.fo - tow.ro) / 2
	local r = math.rad(h)
	return { x = cx - math.cos(r) * mid, z = cz - math.sin(r) * mid, h = h }
end
local function bodyRect(p: any, name: string): any
	local mid = (tow.wb + tow.fo - tow.ro) / 2
	local r = math.rad(p.h)
	return S.rr(p.x + math.cos(r) * mid, p.z + math.sin(r) * mid, p.h, tow.length, tow.w, name)
end

local COMMERCE = R(150, 594, -786, -754, "Commerce Way")
local LAYOUTS = {}

-- A: the approved plan picture (22) as drawn: building 289..343 x -698..-650, east aisle 343..361,
-- yard behind, tow trucks lying E-W in the yard
LAYOUTS.A = function()
	local L: any = { name = "A: the plan as drawn", bounds = R(240, 430, -790, -598) }
	L.paving = {
		COMMERCE,
		R(334, 356, -754, -748, "the driveway"),
		R(286, 360, -749, -698, "the front lot"),
		R(343, 360, -698, -646, "the east aisle"),
		R(286, 360, -646, -606, "the yard"),
	}
	L.obstacles = { R(289, 343, -698, -650, "the building") }
	for i = 0, 4 do
		local cx = 287 + 9 * i + 4.5
		if i > 0 then table.insert(L.obstacles, R(cx - 3.6, cx + 3.6, -743, -727, "a customer's car")) end
	end
	L.forwardOnly = { COMMERCE }
	L.spaces = {
		{ name = "space 1", cx = 306, cz = -617, h = 0 },
		{ name = "space 2", cx = 338, cz = -617, h = 0 },
	}
	return L
end

-- a layout from a few numbers: the building (x0, x1, z0, z1), the yard's south edge, and the spaces
local function make(nm: string, bx0: number, bx1: number, bz0: number, bz1: number, spaces: { any }, extra: { any }?): any
	local L: any = { name = nm, bounds = R(240, 430, -790, -598) }
	L.paving = {
		COMMERCE,
		R(334, 356, -754, -748, "the driveway"),
		R(286, 360, -749, bz0, "the front lot"),
		R(bx1, 360, bz0, bz1, "the east lane"),
		R(286, 360, bz1, -606, "the yard"),
	}
	L.obstacles = { R(bx0, bx1, bz0, bz1, "the building") }
	for i = 1, 3 do
		local cx = 287 + 9 * i + 4.5
		table.insert(L.obstacles, R(cx - 3.6, cx + 3.6, -743, -727, "a customer's car"))
	end
	for _, o in extra or {} do table.insert(L.obstacles, o) end
	L.forwardOnly = { COMMERCE }
	L.spaces = spaces
	return L
end
-- B: a narrower building (48), the two spaces side by side at the south end of the east lane, nose north
LAYOUTS.B = function()
	return make("B: spaces at the yard's east end, nose north", 289, 337, -698, -650, {
		{ name = "space 1", cx = 343.25, cz = -622, h = 270 },
		{ name = "space 2", cx = 354.75, cz = -622, h = 270 },
	})
end
-- C: the same building, the spaces beside it in the east lane, nose north
LAYOUTS.C = function()
	return make("C: spaces beside the building, nose north", 289, 337, -698, -650, {
		{ name = "space 1", cx = 343.25, cz = -675, h = 270 },
		{ name = "space 2", cx = 354.75, cz = -675, h = 270 },
	})
end
-- D: spaces along the yard's south fence, nose east
LAYOUTS.D = function()
	return make("D: spaces along the south fence, nose east", 289, 337, -698, -650, {
		{ name = "space 1", cx = 312, cz = -612, h = 0 },
		{ name = "space 2", cx = 312, cz = -624, h = 0 },
	})
end

local name = process.args[1]
local list = if name then { name } else { "A" }
for _, key in list do
	local L = LAYOUTS[key]()
	print("Layout " .. L.name)
	for si, sp in L.spaces do
		local goal = parkedPose(sp.cx, sp.cz, sp.h)
		goal.len = 40
		local layout = table.clone(L)
		layout.obstacles = table.clone(L.obstacles)
		for sj, other in L.spaces do
			if sj ~= si then table.insert(layout.obstacles, bodyRect(parkedPose(other.cx, other.cz, other.h), "the other tow truck")) end
		end
		local t0 = os.clock()
		local m = T.map(layout, GAP)
		for _, start in { { x = 250, z = -764, h = 0, name = "eastbound" }, { x = 420, z = -776, h = 180, name = "westbound" } } do
			local moves, n = T.find(tow, m, start, goal)
			if moves then
				local poses = T.poses(start, moves, 0.5)
				local c, what, out = S.check(tow, poses, layout.obstacles, layout.paving, nil)
				local sw, f, r = T.summary(moves)
				print(string.format("  %s in from %s: %d changes of direction, %.0f forwards, %.0f backwards; %.1f clear (%s), %d off the paving (%d looked at)",
					sp.name, start.name, sw, f, r, c, what, out, n))
			else
				print(string.format("  %s in from %s: NO way found (%d looked at)", sp.name, start.name, n))
			end
		end
		print(string.format("  (%.1f s)", os.clock() - t0))
	end
end
