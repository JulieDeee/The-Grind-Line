-- Tests for Config/Interiors and Util/InteriorRecord (Interior Design). Pure Luau, no Roblox APIs.
-- Run from the project root:
--   lune run tests/interiors
-- Kept apart from tests/run.luau, which every department edits, so this file is Interior Design's own.

local Interiors = require("../src/shared/Config/Interiors")
local InteriorRecord = require("../src/shared/Util/InteriorRecord")
local InteriorLayout = require("../src/shared/Util/InteriorLayout")
-- Residential's rooms and places
local HomePlans = require("../src/shared/Config/HomePlans")

local passed, failed = 0, 0
local function ok(cond: any, what: string)
	if cond then
		passed += 1
	else
		failed += 1
		print("FAIL: " .. what)
	end
end
local function eq(a: any, b: any, what: string)
	ok(a == b, what .. " (got " .. tostring(a) .. ", wanted " .. tostring(b) .. ")")
end

----------------------------------------------------------------------------------------------------
-- The finishes (Julie, 2026-12-27: 12 paints, 9 floors, $50 and $100 a room)
----------------------------------------------------------------------------------------------------
eq(#Interiors.PAINTS, 12, "12 paints")
eq(#Interiors.FLOORS, 9, "9 floors")
local MATERIALS = { SmoothPlastic = true, WoodPlanks = true, Carpet = true, CeramicTiles = true, Marble = true }
local seen = {}
for _, list in { Interiors.PAINTS, Interiors.FLOORS } do
	for _, f in list do
		ok(not seen[f.id], "ids are unique: " .. f.id)
		seen[f.id] = true
		ok(#f.id <= 50 and #f.name <= 50, "id and name fit an attribute (50): " .. f.id)
		ok(MATERIALS[f.material], "a Roblox material we use: " .. f.id .. " " .. f.material)
		eq(#f.color, 3, "three colour values: " .. f.id)
		for _, c in f.color do
			ok(c >= 0 and c <= 255 and c == math.floor(c), "colour 0-255: " .. f.id)
		end
		eq(Interiors.get(f.id), f, "get finds " .. f.id)
	end
end
for _, f in Interiors.PAINTS do
	eq(f.group, "Walls", "a paint is for walls: " .. f.id)
	eq(f.material, "SmoothPlastic", "paint is smooth (SmoothPlastic), Julie's yes 2026-12-27: " .. f.id)
end
for _, f in Interiors.FLOORS do eq(f.group, "Floor", "a floor is for floors: " .. f.id) end
-- as section 10's tables and Julie's colour sheet
local ww = Interiors.get("PaintWarmWhite") :: any
eq(ww.color[1] .. "," .. ww.color[2] .. "," .. ww.color[3], "242,238,230", "Warm White as approved")
local tt = Interiors.get("FloorTerracottaTile") :: any
eq(tt.color[1] .. "," .. tt.color[2] .. "," .. tt.color[3], "184,126,94", "Terracotta Tile as approved")
eq((Interiors.get("FloorCreamMarble") :: any).material, "Marble", "Cream Marble is Marble")
eq(Interiors.price("Walls"), 50, "paint: $50 a room")
eq(Interiors.price("Floor"), 100, "a floor: $100 a room")
eq(Interiors.price("Ceiling"), nil, "ceilings aren't sold")
eq(Interiors.get("PaintNope"), nil, "an unknown id is nothing")

----------------------------------------------------------------------------------------------------
-- Which floors go in which room
----------------------------------------------------------------------------------------------------
eq(#Interiors.floorsFor({ "Living" }), 5, "a living room: 3 woods and 2 carpets")
eq(#Interiors.floorsFor({ "Living", "Kitchen", "Dining" }), 6, "an open room with its kitchen: 3 woods and 3 tiles")
eq(#Interiors.floorsFor({ "Kitchen" }), 6, "a kitchen: wood or tile")
eq(#Interiors.floorsFor({ "Bedroom1" }), 5, "a bedroom: wood or carpet")
eq(#Interiors.floorsFor({ "Bedroom2" }), 5, "any bedroom: wood or carpet")
eq(#Interiors.floorsFor({ "Bathroom" }), 4, "a bathroom: 3 tiles and marble")
eq(#Interiors.floorsFor({ "Hall" }), 9, "a hall: any floor")
eq(#Interiors.floorsFor({ "Bathroom", "Laundry" }), 4, "a bathroom with laundry: tile or marble")
ok(not Interiors.allows({ "Living", "Kitchen" }, "Floor", "FloorOatmealCarpet"), "no carpet where there's a kitchen")
ok(Interiors.allows({ "Living", "Kitchen" }, "Floor", "FloorWhiteTile"), "tile where there's a kitchen")
ok(not Interiors.allows({ "Bathroom" }, "Floor", "FloorLightOak"), "no wood in a bathroom")
ok(not Interiors.allows({ "Living" }, "Floor", "PaintSage"), "a paint isn't a floor")
ok(not Interiors.allows({ "Living" }, "Walls", "FloorWalnut"), "a floor isn't a paint")
for _, f in Interiors.PAINTS do
	ok(Interiors.allows({ "Bathroom" }, "Walls", f.id), "every paint in every room: " .. f.id)
end

----------------------------------------------------------------------------------------------------
-- The looks
----------------------------------------------------------------------------------------------------
eq(#Interiors.LOOKS, 4, "Keep it plain and the three collections")
local ROOMS = {
	{ "Living" }, { "Living", "Kitchen", "Dining" }, { "Kitchen" }, { "Dining" }, { "Hall" }, { "Landing" },
	{ "Bedroom1" }, { "Bedroom2" }, { "Study" }, { "Bathroom" }, { "WC" }, { "Laundry" }, { "Studio" },
}
for _, look in Interiors.LOOKS do
	ok(#look.name <= 50, "look name fits: " .. look.id)
	for _, uses in ROOMS do
		for _, group in { "Walls", "Floor" } do
			local id = Interiors.lookFinish(look.id, uses, group)
			ok(id ~= nil and Interiors.allows(uses, group, id :: string),
				look.id .. " gives " .. uses[1] .. " " .. group .. " an allowed finish (" .. tostring(id) .. ")")
		end
	end
	ok(Interiors.lookFinish(look.id, { "Balcony" }, "Floor") == nil, "a look doesn't touch the balcony: " .. look.id)
end
-- an open room keeps one floor: the living room's, in every look
local openFloors = {}
for _, look in Interiors.LOOKS do
	table.insert(openFloors, Interiors.lookFinish(look.id, { "Living", "Kitchen", "Dining" }, "Floor") :: string)
end
eq(table.concat(openFloors, " "), "FloorLightOak FloorLightOak FloorWalnut FloorHoneyOak",
	"the open room takes the living room's floor in all four looks")
eq(Interiors.lookFinish("ModernComfort", { "Kitchen" }, "Floor"), "FloorWhiteTile", "a kitchen of its own takes the kitchen floor")
eq(Interiors.lookFinish("ModernComfort", { "Kitchen" }, "Walls"), "PaintCream", "and the living room's walls")
eq(Interiors.lookFinish("UrbanLiving", { "Bedroom1" }, "Walls"), "PaintNavy", "Urban Living's bedroom is Navy")
eq(Interiors.lookFinish("NaturalRetreat", { "Bathroom" }, "Floor"), "FloorTerracottaTile", "Natural Retreat's bathroom floor")
eq(Interiors.lookFinish("Plain", { "Bathroom" }, "Floor"), "FloorWhiteTile", "plain: white tile in the bathroom")
eq(Interiors.lookFinish("Nope", { "Living" }, "Walls"), "PaintWarmWhite", "an unknown look reads as plain")
for _, uses in ROOMS do
	eq(Interiors.lookFinish("Plain", uses, "Walls"), "PaintWarmWhite", "plain walls are Warm White: " .. uses[1])
end
for _, id in { "ModernComfort", "UrbanLiving", "NaturalRetreat" } do
	local look = Interiors.look(id) :: any
	ok(look.fabric ~= nil and #look.fabric.name <= 50, "each collection's board has its fabric: " .. id)
end
eq((Interiors.look("UrbanLiving") :: any).fabric.material, "Leather", "Urban Living's fabric is leather")

----------------------------------------------------------------------------------------------------
-- A home's record, on block A's flat (the rooms as the standard names them; Residential's list
-- gives the real surfaces)
----------------------------------------------------------------------------------------------------
local AP1: InteriorRecord.Plan = {
	id = "AP1",
	rooms = {
		{ id = "Living", uses = { "Living", "Kitchen", "Dining" }, surfaces = {
			{ id = "WallFront", group = "Walls" }, { id = "WallLeft", group = "Walls" }, { id = "WallRight", group = "Walls" },
			{ id = "Floor", group = "Floor" }, { id = "Ceiling", group = "Ceiling" }, { id = "Splashback", group = "Splashback" },
		} },
		{ id = "Hall", uses = { "Hall" }, surfaces = {
			{ id = "WallBack", group = "Walls" }, { id = "Floor", group = "Floor" }, { id = "Ceiling", group = "Ceiling" },
		} },
		{ id = "Bedroom1", uses = { "Bedroom1" }, surfaces = {
			{ id = "WallFront", group = "Walls" }, { id = "WallLeft", group = "Walls" }, { id = "Floor", group = "Floor" },
			{ id = "Ceiling", group = "Ceiling" },
		} },
		{ id = "Bathroom", uses = { "Bathroom" }, surfaces = {
			{ id = "WallBack", group = "Walls" }, { id = "TilesBack", group = "Tiles" }, { id = "Floor", group = "Floor" },
			{ id = "Ceiling", group = "Ceiling" },
		} },
		{ id = "Balcony", uses = { "Balcony" }, surfaces = { { id = "Floor", group = "Floor" } } },
	},
}

local plain = InteriorRecord.resolve(AP1, nil)
eq(plain["Living.WallFront"].finish, "PaintWarmWhite", "no record: plain walls")
eq(plain["Living.Floor"].finish, "FloorLightOak", "no record: the open room in light oak")
eq(plain["Living.Floor"].material, "WoodPlanks", "drawn as wood planks")
eq(plain["Bathroom.Floor"].finish, "FloorWhiteTile", "no record: a white tile bathroom")
eq(plain["Living.Ceiling"].material, "Plaster", "ceilings are the package's plaster")
eq(plain["Living.Ceiling"].finish, nil, "a ceiling isn't a finish anyone bought")
eq(plain["Bathroom.TilesBack"].material, "CeramicTiles", "wall tiles are the package's")
eq(plain["Living.Splashback"].material, "CeramicTiles", "the splashback is the package's")
eq(plain["Balcony.Floor"], nil, "the balcony isn't drawn by a look")

local mc = InteriorRecord.resolve(AP1, { Look = "ModernComfort" })
eq(mc["Living.WallLeft"].finish, "PaintCream", "Modern Comfort: cream living room")
eq(mc["Bedroom1.Floor"].finish, "FloorOatmealCarpet", "Modern Comfort: oatmeal carpet in the bedroom")
eq(mc["Hall.WallBack"].finish, "PaintCream", "the hall follows the living room")

local ul = { Look = "UrbanLiving", Changes = { ["Living.Walls"] = "PaintSage", ["Living.Floor"] = "FloorOatmealCarpet" } }
local r = InteriorRecord.resolve(AP1, ul)
eq(r["Living.WallFront"].finish, "PaintSage", "a bought paint shows")
eq(r["Living.Floor"].finish, "FloorWalnut", "a carpet saved in the open room is ignored: the look's walnut shows")
eq(r["Bedroom1.WallFront"].finish, "PaintNavy", "rooms not changed keep the look")
eq(InteriorRecord.resolve(AP1, { Look = "Nope" })["Living.WallFront"].finish, "PaintWarmWhite", "an unknown look draws plain")
eq(InteriorRecord.resolve(AP1, { Changes = { ["Living.Walls"] = "PaintNope" } })["Living.WallFront"].finish,
	"PaintWarmWhite", "an unknown finish in a save is ignored")

-- checking a change before it's paid
local good, price = InteriorRecord.check(AP1, nil, "Living", "Floor", "FloorWhiteTile")
ok(good, "tile in the open room may be bought")
eq(price, 100, "for $100")
good, price = InteriorRecord.check(AP1, nil, "Bedroom1", "Walls", "PaintBlush")
ok(good and price == 50, "a bedroom's paint: $50")
local refused, why = InteriorRecord.check(AP1, nil, "Living", "Floor", "FloorCharcoalCarpet")
ok(not refused and why == "not for this room", "no carpet in the open room")
refused, why = InteriorRecord.check(AP1, nil, "Living", "Walls", "PaintWarmWhite")
ok(not refused and why == "already there", "nobody pays for what's already there")
refused, why = InteriorRecord.check(AP1, nil, "Living", "Ceiling", "PaintSage")
ok(not refused and why == "not for sale", "ceilings aren't sold")
refused, why = InteriorRecord.check(AP1, nil, "Balcony", "Floor", "FloorWalnut")
ok(not refused and why == "outdoors", "the balcony isn't decorated")
refused, why = InteriorRecord.check(AP1, nil, "Attic", "Walls", "PaintSage")
ok(not refused and why == "no such room", "an unknown room")

-- the record after a change
local living = AP1.rooms[1]
local after = InteriorRecord.withChange({ Look = "UrbanLiving" }, living, "Walls", "PaintSage")
eq((after.Changes :: any)["Living.Walls"], "PaintSage", "the change is saved")
eq(after.Look, "UrbanLiving", "the look stays")
local back = InteriorRecord.withChange(after, living, "Walls", "PaintGreige")
eq((back.Changes :: any)["Living.Walls"], nil, "going back to the look's own paint clears the entry")
ok(#InteriorRecord.key("Bedroom1", "Floor") <= 50, "a change's key fits in 50")

-- what a whole new look costs
local cost, changed = InteriorRecord.lookCost(AP1, nil, "ModernComfort")
-- plain to Modern Comfort: living walls, hall walls, bedroom walls and floor change; the floors of
-- the open room and hall and the whole bathroom are the same in both
eq(cost, 50 + 50 + 50 + 100, "plain to Modern Comfort on this flat")
eq(#changed, 4, "four walls and floors change")
cost = InteriorRecord.lookCost(AP1, nil, "UrbanLiving")
eq(cost, 4 * 50 + 4 * 100, "plain to Urban Living changes every wall and floor")
cost = InteriorRecord.lookCost(AP1, { Look = "UrbanLiving" }, "UrbanLiving")
eq(cost, 0, "the look already shown costs nothing")
cost = InteriorRecord.lookCost(AP1, ul, "UrbanLiving")
eq(cost, 50, "putting back the look's paint in the one changed room: $50")

----------------------------------------------------------------------------------------------------
-- Block A's flat as Residential wrote it (src/shared/Config/HomePlans.luau)
----------------------------------------------------------------------------------------------------
local ap1 = HomePlans.PLANS.AP1 :: any
local function room(plan: any, id: string): any
	for _, r in plan.rooms do
		if r.id == id then return r end
	end
	return nil
end
local hall = room(ap1, "Hall")
eq(hall.paintsWith, "Living", "the hall and laundry closet go with the living room")
local real = InteriorRecord.resolve(ap1, nil)
eq(real["Hall.Floor"].finish, "FloorLightOak", "plain: the hall has the living room's light oak (not a laundry's tile)")
eq(real["Hall.WallBack"].finish, "PaintWarmWhite", "plain: the hall's walls are the living room's")
eq(real["Bedroom1.Floor"].finish, "FloorLightOak", "plain: the bedroom in light oak")
eq(real["Bathroom.Floor"].finish, "FloorWhiteTile", "plain: the bathroom in white tile")
eq(real["Bathroom.TilesBack"].material, "CeramicTiles", "the bath's wall is tiled")
eq(real["Balcony.Floor"], nil, "the balcony is the shell's")
local ul2 = InteriorRecord.resolve(ap1, { Look = "UrbanLiving" })
eq(ul2["Hall.Floor"].finish, "FloorWalnut", "Urban Living: walnut through the living room and hall")
eq(ul2["Bedroom1.WallBack"].finish, "PaintNavy", "Urban Living: a navy bedroom")
local tiled = InteriorRecord.resolve(ap1, { Look = "", Changes = { ["Living.Floor"] = "FloorWarmGrayTile" } })
eq(tiled["Hall.Floor"].finish, "FloorWarmGrayTile", "a new living room floor runs on into the hall")
refused, why = InteriorRecord.check(ap1, nil, "Hall", "Floor", "FloorWalnut")
ok(not refused and why == "goes with Living", "the hall isn't sold on its own")
good, price = InteriorRecord.check(ap1, nil, "Living", "Floor", "FloorWarmGrayTile")
ok(good and price == 100, "the open room's floor: $100 for the whole room, hall included")
eq(#InteriorRecord.soldRooms(ap1), 3, "three rooms to paint: the living room, the bedroom and the bathroom")
-- the plan's own sum: "$450 of walls and floors" in the smaller flat
eq((InteriorRecord.lookCost(ap1, nil, "UrbanLiving")), 450, "plain to Urban Living: $450, as the plan says")
eq((InteriorRecord.lookCost(ap1, nil, "ModernComfort")), 200, "plain to Modern Comfort: living walls, bedroom walls and floor")
eq(InteriorRecord.savedLook("Plain"), "", "Keep it plain is saved as an empty look")
eq(InteriorRecord.lookOf({ Look = "" }), "Plain", "an empty look reads as Keep it plain")
local plainAfter = InteriorRecord.withChange({ Look = "" }, room(ap1, "Bedroom1"), "Walls", "PaintSage")
eq(plainAfter.Look, "", "a change on a plain home keeps the empty look")
local opts = Interiors.options("UrbanLiving", { "Bedroom" }, "Floor")
eq(opts[1], "FloorCharcoalCarpet", "the room page lists the look's own floor first")
eq(#opts, 5, "and the bedroom's other floors after it")
eq(#Interiors.options("Plain", { "Living", "Kitchen", "Dining" }, "Walls"), 12, "all 12 paints on the room page")

----------------------------------------------------------------------------------------------------
-- The layout: what a screen draws in block A's flat
----------------------------------------------------------------------------------------------------
local function inRects(rects: { any }, x: number, z: number, pad: number): boolean
	for _, r in rects do
		if x >= r.x0 - pad and x <= r.x1 + pad and z >= r.z0 - pad and z <= r.z1 + pad then return true end
	end
	return false
end
-- a floor-standing piece's footprint { x0, x1, z0, z1 }
local function footprint(s: any): { number }
	local w, d = s.size[1], s.size[3]
	if s.kind == "Prop" then
		local ex = if s.face[2] ~= 0 then w else d
		local ez = if s.face[2] ~= 0 then d else w
		return { s.pos[1] - ex / 2, s.pos[1] + ex / 2, s.pos[3] - ez / 2, s.pos[3] + ez / 2 }
	end
	return { s.pos[1] - w / 2, s.pos[1] + w / 2, s.pos[3] - d / 2, s.pos[3] + d / 2 }
end
local function overlaps(a: { number }, r: any): boolean
	return a[1] < r.x1 - 0.001 and a[2] > r.x0 + 0.001 and a[3] < r.z1 - 0.001 and a[4] > r.z0 + 0.001
end

local KITCHEN = Interiors.KITCHEN
eq(KITCHEN.style, "Built", "the built kitchen is drawn (option A: Julie, 2026-12-27, \"kitchen a\")")
for _, case in { { "Built", false }, { "Built", true }, { "Models", false }, { "Models", true } } do
	local style, mirrored = case[1], case[2]
	KITCHEN.style = style
	local tag = (if mirrored then " (mirrored)" else "") .. " [" .. style .. "]"
	local plan = if mirrored then HomePlans.mirror(ap1) else ap1
	local built = InteriorLayout.build(ap1, nil, mirrored)
	local c = InteriorLayout.count(built)
	-- 320 since 2026-12-27 (was 300), so the kitchen's handles on posts fit (Executive Development)
	ok(c.parts <= 320, "within the flats' 320 parts" .. tag .. " (" .. c.parts .. ")")
	if style == "Built" then
		eq(c.parts, 318, "the flat with the built kitchen: 318 parts (posts on, plain frames, the towel rail and the mirror's edge)" .. tag)
	end
	ok(c.lights <= 12, "within the flats' 12 lights" .. tag .. " (" .. c.lights .. ")")
	eq(c.lights, 8, "a fitting at each of the 8 light points" .. tag)
	local distinct = 0
	for _ in c.props do distinct += 1 end
	ok(distinct <= 45, "within 45 separate meshes" .. tag .. " (" .. distinct .. ")")
	local names = {}
	for _, s in built do
		ok(not names[s.name], "names are unique: " .. s.name .. tag)
		names[s.name] = true
		local bytes = #s.name
		for k, v in s.attrs do
			ok(type(v) ~= "string" or #v <= 50, "an attribute fits 50: " .. s.name .. "." .. k)
			bytes += #k + (if type(v) == "string" then #v else 8)
		end
		ok(bytes < 1024, "attributes fit an instance: " .. s.name)
		local r = room(plan, s.room)
		ok(inRects(r.rects, s.pos[1], s.pos[3], 0.6), "inside its room: " .. s.name .. tag)
		if s.kind ~= "Light" then
			ok(s.size ~= nil and s.size[1] > 0 and s.size[2] > 0 and s.size[3] > 0, "a size: " .. s.name)
			local top = s.pos[2] + s.size[2] / 2
			ok(s.pos[2] - s.size[2] / 2 >= -0.001 and top <= r.height + 0.001, "between floor and ceiling: " .. s.name .. tag)
		end
		if s.floor then
			-- a set stays inside its place, and so off every way that's kept clear
			local placeId = s.attrs.Place
			local place
			for _, p in r.sets do
				if p.id == placeId then place = p end
			end
			ok(place ~= nil, "a set has its place: " .. s.name)
			if place then
				local fp = footprint(s)
				local px0, px1 = place.x - place.w / 2, place.x + place.w / 2
				local pz0, pz1 = place.z - place.d / 2, place.z + place.d / 2
				ok(fp[1] >= px0 - 0.001 and fp[2] <= px1 + 0.001 and fp[3] >= pz0 - 0.001 and fp[4] <= pz1 + 0.001,
					"inside its place: " .. s.name .. tag)
			end
			for _, clear in r.clear do
				ok(not overlaps(footprint(s), clear), s.name .. " keeps " .. clear.name .. " clear" .. tag)
			end
		end
		if s.attrs.Group == "Tiles" then
			ok(s.pos[2] + s.size[2] / 2 <= 7.6 + 0.001, "tiles no higher than the door heads: " .. s.name)
		end
	end
	-- every wall and floor of every room inside has its layer
	for _, r in plan.rooms do
		if Interiors.lookRow(r.uses) ~= nil then
			for _, s in r.surfaces do
				if s.group == "Walls" or s.group == "Floor" then
					ok(names[r.id .. "." .. s.id .. ".1"], "drawn: " .. r.id .. "." .. s.id .. tag)
				end
			end
		end
	end
	-- the kitchen: four units, then a filler of 1.0, one worktop past the fridge, one splashback
	local kitchenPlace = room(plan, "Living").sets[1]
	local slots, filler = InteriorLayout.kitchenSlots(kitchenPlace, Interiors.PACKAGES.AP1.kitchen)
	eq(#slots, 4, "four kitchen units" .. tag)
	ok(math.abs(filler - 1) < 0.001, "and a filler of 1.0" .. tag)
	if style == "Models" then
		ok(names["Living.Kitchen.Worktop1_1"] and not names["Living.Kitchen.Worktop1_2"] and not names["Living.Kitchen.Worktop2_1"],
			"one worktop over the plain unit, the hob and the filler" .. tag)
	else
		-- one stone top over all four base units, sink included: its pieces round the bowl's hole
		local w = "Living.Kitchen.Worktop1."
		ok(names[w .. "Full1"] and names[w .. "Back1"] and names[w .. "Front1"] and names[w .. "Full2"]
			and not names[w .. "Full3"] and not names["Living.Kitchen.Worktop2.Full1"],
			"one worktop over the sink, the plain unit, the hob and the filler" .. tag)
	end
	ok(names["Living.Kitchen.Splashback1"] and not names["Living.Kitchen.Splashback2"], "one splashback" .. tag)
end
KITCHEN.style = "Built"

-- where things are, in the plan's terms (x = lx - 18.5, z = 18.5 - lz)
local specs = InteriorLayout.build(ap1, nil, false)
local byName = {}
for _, s in specs do byName[s.name] = s end
local fridge = byName["Living.Kitchen.Fridge1.Body"]
ok(math.abs(fridge.pos[3] - 15) < 0.001, "the fridge in the corner by the front wall (lz 2-5)")
eq(byName["Living.Kitchen.Hob4.Knob1"].axis[1], -1, "the kitchen faces into the room")
ok(byName["Living.Kitchen.Fridge1.Door"].pos[1] < fridge.pos[1], "the fridge's doors in front of it")
-- a handle: one flat bar, or with POSTS a round bar (".Bar") on two posts
local function handle(n: string): any
	return byName["Living.Kitchen." .. n] or byName["Living.Kitchen." .. n .. ".Bar"]
end
ok(handle("Fridge1.Door.Handle").pos[3] < 15, "its handles on the sink's side, away from the wall")
ok(math.abs(byName["Living.Kitchen.Filler"].pos[3] - 4) < 0.001, "the filler at the hall end (lz 14-15)")
-- Julie (2026-12-27): "it should be bigger and centered under the stove": the oven fills its 3-wide
-- unit, and the hob, the hood's canopy and its chimney sit on the oven's centre line
local ovenDoor = byName["Living.Kitchen.Hob4.Door"]
local G = KITCHEN.BUILT.GAP
ok(math.abs(ovenDoor.size[3] - (KITCHEN.UNIT - G)) < 0.001, "the oven's door the unit's full width")
for _, n in { "HobTop", "Hob4Above.Canopy", "Hob4Above.Chimney", "Hob4.Controls", "Hob4.Handle", "Hob4.Display" } do
	local s = handle(n)
	ok(s ~= nil and math.abs(s.pos[3] - ovenDoor.pos[3]) < 0.001, "on the oven's centre line: " .. n)
end
ok(math.abs(byName["Living.Kitchen.Hob4.Knob1"].pos[3] + byName["Living.Kitchen.Hob4.Knob4"].pos[3] - 2 * ovenDoor.pos[3]) < 0.001,
	"the knobs evenly either side")
eq(byName["Living.Kitchen.Hob4Above.Chimney"].pos[2] + byName["Living.Kitchen.Hob4Above.Chimney"].size[2] / 2, 11 - 0.02,
	"the hood's chimney to the ceiling")
-- the sink's bowl fills the worktop's hole, under its rim; the unit's body stops under the bowl
local bowl = byName["Living.Kitchen.Sink.Bowl1.Bottom"]
local back1 = byName["Living.Kitchen.Worktop1.Back1"]
local front1 = byName["Living.Kitchen.Worktop1.Front1"]
-- the run faces -x, so the wall (behind) is at high x
ok(math.abs(back1.pos[1] - back1.size[1] / 2 - (bowl.pos[1] + bowl.size[1] / 2)) < 0.001
	and math.abs(front1.pos[1] + front1.size[1] / 2 - (bowl.pos[1] - bowl.size[1] / 2)) < 0.001, "the bowl fills the hole")
local rim = byName["Living.Kitchen.Sink.Bowl1.RimBack"]
ok(rim.size[3] > bowl.size[3], "the rim covers the stone's joints either side of the bowl")
local sinkBody = byName["Living.Kitchen.Sink2.Body"]
ok(sinkBody.pos[2] + sinkBody.size[2] / 2 < bowl.pos[2] - bowl.size[2] / 2, "the sink unit's body under the bowl")
local worktopArea = 0
for _, n in { "Full1", "Back1", "Front1", "Full2" } do
	local s = byName["Living.Kitchen.Worktop1." .. n]
	worktopArea += s.size[1] * s.size[3]
end
ok(math.abs(worktopArea - (3.2 * 10 - bowl.size[1] * bowl.size[3])) < 0.001, "the stone covers the run, less the bowl")
ok(byName["Living.Kitchen.Tap"].plain ~= nil, "the tap's own texture replaced by plain metal")
-- (Executive Development, 2026-12-27) silver that reads stainless on a desktop and a phone alike: not Roblox's
-- Metal (phones draw it with weak reflections: slate blue or charcoal, or brass when tinted warm), a smooth
-- grey, the same on fridge, hood, controls, sink, handles and tap; the oven's glass and the hob a neutral
-- black with no shine
-- (Julie, 2026-12-28) silver and chrome swapped values: "the silver kitchen looks chrome and the chrome kitchen
-- looks silver". Silver is now the paler one, chrome the darker grey (E since 2026-12-28); neither is Metal
local METALS = Interiors.METAL_FINISHES
eq(Interiors.METAL_INCLUDED, "Silver", "every kitchen and bathroom comes with the silver finish")
local silver, chrome = METALS.Silver, METALS.Chrome
for name, fin in { Silver = silver, Chrome = chrome } do
	ok(fin.material ~= "Metal" and (fin.reflectance or 0) <= 0.2, name .. ": a smooth colour with a little shine, not Metal")
	ok(math.abs(fin.color[1] - fin.color[3]) <= 8, name .. ": close to neutral")
end
ok(silver.color[1] > chrome.color[1] + 20, "silver the paler of the two, as Julie read them (her swap)")
eq(table.concat(chrome.color, ","), "154,155,156", "chrome: E, the deeper plain steel grey Julie chose (2026-12-28)")
eq(chrome.reflectance, 0.05, "chrome: a touch of shine")
eq(table.concat(silver.color, ","), "238,236,231", "silver: the pale one")
-- each finish: one look on all the metal (handles, tap, fridge, hood, oven panel and knobs, sink), the same parts
local HANDLE_PARTS = { "Fridge1.Door.Handle", "Hob4.Handle", "Plain3.Drawer1.Handle" }
local METAL_PARTS = { "Fridge1.Door", "Fridge1.Freezer", "Hob4Above.Canopy", "Hob4.Controls", "Hob4.Knob1", "Sink.Bowl1.Bottom", "Sink.Bowl1.RimFront" }
local BATH_PARTS = { "Bath.Mixer", "Bath.Riser", "Bath.ShowerHead" }
local function same(s: any, look: any): boolean
	return s ~= nil and s.material == look.material and s.color[1] == look.color[1] and s.color[2] == look.color[2]
		and s.color[3] == look.color[3] and (s.reflectance or 0) == (look.reflectance or 0)
end
local function metalRecord(kitchen: string?, bathroom: string?): any
	return { Look = "", Changes = { ["Living.Metal"] = kitchen, ["Bathroom.Metal"] = bathroom } }
end
local finishNames = {}
for name in METALS do table.insert(finishNames, name) end
table.sort(finishNames)
eq(table.concat(finishNames, ","), "Chrome,Gold,Silver", "three finishes: silver, chrome, gold (gold is all gold)")
for _, name in finishNames do
	local fin = METALS[name]
	ok(fin.material ~= "Metal" and fin.color ~= nil, name .. ": one look, not Roblox's Metal")
	-- the kitchen in this finish and the bathroom in each, and the other way round: each room its own
	for _, other in finishNames do
		for _, m in { false, true } do
			local built = InteriorLayout.build(ap1, metalRecord(name, other), m)
			local by = {}
			for _, s in built do by[s.name] = s end
			local tag = " [kitchen " .. name .. ", bathroom " .. other .. (if m then ", mirrored" else "") .. "]"
			eq(InteriorLayout.count(built).parts, 318, "the same 318 parts" .. tag)
			for _, n in HANDLE_PARTS do
				ok(same(by["Living.Kitchen." .. n .. ".Bar"], fin) and same(by["Living.Kitchen." .. n .. ".Post1"], fin),
					"the finish on the handle: " .. n .. tag)
			end
			for _, n in METAL_PARTS do
				ok(same(by["Living.Kitchen." .. n], fin), "the finish on: " .. n .. tag)
			end
			local tap = by["Living.Kitchen.Tap"].plain
			ok(same({ material = tap.material, color = tap.color, reflectance = tap.reflectance }, fin), "the finish on the tap" .. tag)
			for _, n in BATH_PARTS do
				ok(same(by["Bathroom." .. n], METALS[other]), "the bathroom's finish on: " .. n .. tag)
			end
		end
	end
end
-- no record, an unknown finish, a stray entry: silver in both rooms
for what, record in { ["no record"] = false, ["an unknown finish"] = metalRecord("Copper", "Copper"),
	["a finish saved in the hall"] = { Changes = { ["Hall.Metal"] = "Gold" } } } do
	local by = {}
	for _, s in InteriorLayout.build(ap1, record or nil, false) do by[s.name] = s end
	ok(same(by["Living.Kitchen.Fridge1.Door"], silver) and same(by["Bathroom.Bath.Mixer"], silver), what .. " draws silver")
end
-- the ceiling lights' rims stay as they are (Interiors.METAL), whatever the finishes
do
	local rims = 0
	for _, s in InteriorLayout.build(ap1, metalRecord("Gold", "Gold"), false) do
		if (string.find(s.name, "%.Rim$") or string.find(s.name, "%.Canopy$")) and s.tag == "InteriorLight" then
			rims += 1
			ok(s.material == Interiors.METAL.material and s.color == Interiors.METAL.color, "a light's rim as before: " .. s.name)
		end
	end
	ok(rims > 0, "the flat has ceiling lights with rims")
end
-- the towel rail and the mirror's edge (Julie's yes, 2026-12-28): on for players, in the bathroom's finish, out
-- of every walk, and the flat under its 320 parts; each can be switched off alone
local X = Interiors.BATH_EXTRAS
ok(X.rail == true and X.mirrorEdge == true, "the towel rail and the mirror's edge are on for players")
X.rail, X.mirrorEdge = false, false
for _, m in { false, true } do
	for _, nm in { "Bathroom.Bath.TowelRail.Bar", "Bathroom.Basin.MirrorEdge" } do
		local found = false
		for _, sp in InteriorLayout.build(ap1, nil, m) do
			if sp.name == nm then found = true end
		end
		ok(not found, "switched off, nothing drawn: " .. nm)
	end
end
X.rail, X.mirrorEdge = true, true
for _, m in { false, true } do
	local plan = if m then HomePlans.mirror(ap1) else ap1
	local bathroom = room(plan, "Bathroom")
	for _, name in finishNames do
		local tag = " [" .. name .. (if m then ", mirrored" else "") .. "]"
		local built = InteriorLayout.build(ap1, metalRecord("Silver", name), m)
		local c = InteriorLayout.count(built)
		eq(c.parts, 318, "both on: 4 parts more, 318" .. tag)
		ok(c.parts <= 320, "within the flats' 320 parts" .. tag)
		local by = {}
		for _, sp in built do by[sp.name] = sp end
		local ledge = by["Bathroom.Bath.Ledge"]
		local lx0, lx1 = ledge.pos[1] - ledge.size[1] / 2, ledge.pos[1] + ledge.size[1] / 2
		local lz0, lz1 = ledge.pos[3] - ledge.size[3] / 2, ledge.pos[3] + ledge.size[3] / 2
		for _, n in { "Bar", "Post1", "Post2" } do
			local sp = by["Bathroom.Bath.TowelRail." .. n]
			ok(sp ~= nil and same(sp, METALS[name]), "the rail in the bathroom's finish: " .. n .. tag)
			if sp then
				-- a rod's length is along its axis
				local hx = (math.abs(sp.axis[1]) * sp.size[1] + (1 - math.abs(sp.axis[1])) * sp.size[2]) / 2
				local hz = (math.abs(sp.axis[3]) * sp.size[1] + (1 - math.abs(sp.axis[3])) * sp.size[3]) / 2
				local fp = { sp.pos[1] - hx, sp.pos[1] + hx, sp.pos[3] - hz, sp.pos[3] + hz }
				ok(fp[1] >= lx0 - 0.11 and fp[2] <= lx1 + 0.11 and fp[3] >= lz0 and fp[4] <= lz1,
					"the rail over the bath's ledge: " .. n .. tag)
				for _, clear in bathroom.clear do
					ok(not overlaps(fp, clear), "the rail keeps " .. clear.name .. " clear: " .. n .. tag)
				end
				ok(sp.pos[2] > ledge.pos[2] + ledge.size[2] / 2 + 1, "the rail well over the ledge: " .. n .. tag)
			end
		end
		local edge, glass = by["Bathroom.Basin.MirrorEdge"], by["Bathroom.Basin.Mirror"]
		ok(edge ~= nil and same(edge, METALS[name]), "the mirror's edge in the bathroom's finish" .. tag)
		if edge then
			-- the glass's thin side is x (on the side wall): the plate behind it, larger by the edge each way
			local thin = if glass.size[1] < glass.size[3] then 1 else 3
			local wide = 4 - thin
			ok(math.abs(edge.size[wide] - glass.size[wide] - 2 * X.EDGE) < 1e-6 and math.abs(edge.size[2] - glass.size[2] - 2 * X.EDGE) < 1e-6,
				"the edge shows " .. X.EDGE .. " round the glass" .. tag)
			-- (the side wall is the far side from the room's middle: its face is the larger distance)
			local gFace = math.abs(glass.pos[thin]) - glass.size[thin] / 2
			local eFace = math.abs(edge.pos[thin]) - edge.size[thin] / 2
			local gBack = math.abs(glass.pos[thin]) + glass.size[thin] / 2
			local eBack = math.abs(edge.pos[thin]) + edge.size[thin] / 2
			ok(math.abs(gBack - eBack) < 1e-6 and math.abs((eFace - gFace) - 0.01) < 1e-6,
				"the edge behind the glass's face, its back on the wall" .. tag)
		end
	end
end
X.rail = true
X.mirrorEdge = false
eq(InteriorLayout.count(InteriorLayout.build(ap1, nil, false)).parts, 317, "the rail alone: 317")
X.rail, X.mirrorEdge = false, true
eq(InteriorLayout.count(InteriorLayout.build(ap1, nil, false)).parts, 315, "the edge alone: 315")
X.rail, X.mirrorEdge = false, false
eq(InteriorLayout.count(InteriorLayout.build(ap1, nil, false)).parts, 314, "both off: 314")
X.rail, X.mirrorEdge = true, true

-- The bathroom's tiles a shade warmer and darker, so the pale silver shows on them (Julie's yes, 2026-12-28,
-- picture 16): its wall tiles and the bath's ledge; the kitchen's splashback stays the white
eq(table.concat(Interiors.FIXED.Tiles.color, ","), "214,210,202", "the bathroom's tiles: 214, 210, 202")
eq(table.concat(Interiors.FIXED.Splashback.color, ","), "230,228,222", "the kitchen's splashback stays the white")
for _, m in { false, true } do
	local by = {}
	for _, s in InteriorLayout.build(ap1, nil, m) do by[s.name] = s end
	local tag = if m then " (mirrored)" else ""
	for _, n in { "Bathroom.TilesBack.2", "Bathroom.TilesLeft.1", "Bathroom.TilesRight.1", "Bathroom.Bath.Ledge" } do
		local s = by[n]
		ok(s ~= nil and s.material == "CeramicTiles" and table.concat(s.color, ",") == "214,210,202", "in the darker tiles: " .. n .. tag)
	end
	local splash = by["Living.Kitchen.Splashback1"]
	ok(splash ~= nil and table.concat(splash.color, ",") == "230,228,222", "the splashback in the white" .. tag)
end

-- The home's door handles follow the metal (Julie's yes, 2026-12-28; Executive Development's ruling): the
-- bathroom's door the bathroom's, every other door inside the flat and the front door's inside the kitchen's.
-- The doorways are the plan's own (the hall's floor runs into them: the bedroom's, the closet's, the bathroom's)
do
	local hallFloor
	for _, s in room(ap1, "Hall").surfaces do
		if s.id == "Floor" then hallFloor = s end
	end
	local function middle(r: any): (number, number)
		return (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2
	end
	local bedX, bedZ = middle(hallFloor.rects[3])
	local closetX, closetZ = middle(hallFloor.rects[4])
	local bathX, bathZ = middle(hallFloor.rects[5])
	ok(math.abs(bathX - (21 - 18.5)) < 1e-6 and math.abs(bathZ - (18.5 - 21.6)) < 1e-6, "the bathroom's doorway at 21, 21.6")
	ok(math.abs(bedX - (14.2 - 18.5)) < 1e-6, "the bedroom's doorway at 14.2")
	for _, k in finishNames do
		for _, b in finishNames do
			local rec = metalRecord(k, b)
			local tag = " [kitchen " .. k .. ", bathroom " .. b .. "]"
			local f, r = InteriorLayout.doorMetal(ap1, rec, bathX, bathZ)
			ok(f == METALS[b] and r == "Bathroom", "the bathroom's door in the bathroom's metal" .. tag)
			f, r = InteriorLayout.doorMetal(ap1, rec, bedX, bedZ)
			ok(f == METALS[k] and r == "Living", "the bedroom's door in the kitchen's metal" .. tag)
			f, r = InteriorLayout.doorMetal(ap1, rec, closetX, closetZ)
			ok(f == METALS[k] and r == "Living", "the closet's opening, beside the bathroom, the kitchen's" .. tag)
			f, r = InteriorLayout.doorMetal(ap1, rec)
			ok(f == METALS[k] and r == "Living", "the front door's inside in the kitchen's metal" .. tag)
		end
	end
	local f = InteriorLayout.doorMetal(ap1, nil, bathX, bathZ)
	ok(f == METALS.Silver, "no record: the bathroom's door in silver")
	f = InteriorLayout.doorMetal(ap1, { Look = "", Changes = { ["Living.Metal"] = "Brass" } } :: any, bedX, bedZ)
	ok(f == METALS.Silver, "a finish the game doesn't know: silver")
	-- within the touch, and past it (the doorway's middle is 0.2 from the bathroom's floor)
	local t = Interiors.DOORS.touch
	local _, r = InteriorLayout.doorMetal(ap1, nil, bathX, bathZ - 0.2 + t - 0.01)
	eq(r, "Bathroom", "a doorway just within the touch of the bathroom's floor is its door")
	_, r = InteriorLayout.doorMetal(ap1, nil, bathX, bathZ - 0.2 + t + 0.01)
	eq(r, "Living", "just past it, the kitchen's")
	local noKitchen = { rooms = { room(ap1, "Bedroom1") } }
	local nf, nr = InteriorLayout.doorMetal(noKitchen, nil, 0, 0)
	ok(nf == METALS.Silver and nr == nil, "a plan with no kitchen: silver")
	eq(table.concat(Interiors.DOORS.room, ","), "Handle,Pull", "a room door's handle parts")
	eq(table.concat(Interiors.DOORS.front, ","), "Knob,Rose,Deadbolt", "the front door's, a pair of each")
end

-- The metal finish's rules (Julie, 2026-12-28: "yes the finishes should cost money and yes they should be able
-- to add it to the bathroom for an upgrade"). Silver is included; one bought stays the home's.
eq(Interiors.metalRow({ "Living", "Kitchen", "Dining" }), "Kitchen", "the open room has the kitchen's finish")
eq(Interiors.metalRow({ "Bathroom" }), "Bathroom", "the bathroom has its own")
eq(Interiors.metalRow({ "Hall", "Laundry" }), nil, "the hall and laundry closet have none")
eq(Interiors.metalRow({ "Bedroom" }), nil, "a bedroom has none")
for row, prices in Interiors.METAL_PRICES do
	eq(prices.Silver, 0, row .. ": silver is included")
	for id, price in prices do
		ok(METALS[id] ~= nil and type(price) == "number" and price >= 0 and price % 1 == 0, row .. ": a whole price for a finish: " .. id)
	end
	for id in METALS do ok(prices[id] ~= nil, row .. ": every finish has a price: " .. id) end
end
ok(Interiors.metalPrice("Kitchen", "Gold") > Interiors.metalPrice("Kitchen", "Chrome"), "gold costs more than chrome")
-- Julie's approved amounts (2026-12-28, "Yes, use them"), game cash only
for _, row in { { "Kitchen", 0, 100, 250 }, { "Bathroom", 0, 50, 100 } } do
	local P = Interiors.METAL_PRICES[row[1]]
	ok(P.Silver == row[2] and P.Chrome == row[3] and P.Gold == row[4], row[1] .. ": silver included, chrome $" .. row[3] .. ", gold $" .. row[4])
end
local function plainKitchen(): any return room(ap1, "Living") end
local okM, priceM = InteriorRecord.checkMetal(ap1, nil, "Living", "Gold")
ok(okM and priceM == Interiors.metalPrice("Kitchen", "Gold"), "gold in the kitchen: the kitchen's gold price")
okM, priceM = InteriorRecord.checkMetal(ap1, nil, "Bathroom", "Chrome")
ok(okM and priceM == Interiors.metalPrice("Bathroom", "Chrome"), "chrome in the bathroom: the bathroom's chrome price")
okM, priceM = InteriorRecord.checkMetal(ap1, nil, "Living", "Silver")
ok(not okM and priceM == "already there", "silver when silver shows: refused, nobody pays for nothing")
okM, priceM = InteriorRecord.checkMetal(ap1, nil, "Hall", "Gold")
ok(not okM and priceM == "no metal finish here", "the hall has no metal finish")
okM, priceM = InteriorRecord.checkMetal(ap1, nil, "Living", "Copper")
ok(not okM and priceM == "not for this room", "an unknown finish isn't sold")
okM, priceM = InteriorRecord.checkMetal(ap1, nil, "Attic", "Gold")
ok(not okM and priceM == "no such room", "an unknown room")
-- bought, then back to silver, then back to gold: free, and still the home's
local gold = InteriorRecord.withMetal(nil, plainKitchen(), "Gold")
eq((gold.Changes :: any)["Living.Metal"], "Gold", "gold shows in the kitchen")
eq((gold.Bought :: any)["Living.Metal.Gold"], true, "and it's the home's")
eq(InteriorRecord.metalFor(room(ap1, "Bathroom"), gold), "Silver", "the bathroom keeps its silver")
okM, priceM = InteriorRecord.checkMetal(ap1, gold, "Living", "Silver")
ok(okM and priceM == 0, "back to silver: free")
local silverAgain = InteriorRecord.withMetal(gold, plainKitchen(), "Silver")
eq((silverAgain.Changes :: any)["Living.Metal"], nil, "silver clears the entry")
eq((silverAgain.Bought :: any)["Living.Metal.Gold"], true, "the gold is still the home's")
okM, priceM = InteriorRecord.checkMetal(ap1, silverAgain, "Living", "Gold")
ok(okM and priceM == 0, "back to gold: free")
okM, priceM = InteriorRecord.checkMetal(ap1, silverAgain, "Living", "Chrome")
ok(okM and priceM == Interiors.metalPrice("Kitchen", "Chrome"), "chrome not bought yet: its price")
okM, priceM = InteriorRecord.checkMetal(ap1, silverAgain, "Bathroom", "Gold")
ok(okM and priceM == Interiors.metalPrice("Bathroom", "Gold"), "the kitchen's gold isn't the bathroom's: its own price")
-- paint and looks leave the metal alone
local painted = InteriorRecord.withChange(gold, plainKitchen(), "Walls", "PaintSage")
eq((painted.Changes :: any)["Living.Metal"], "Gold", "a paint keeps the metal")
eq((painted.Bought :: any)["Living.Metal.Gold"], true, "and what was bought")
local looked = InteriorRecord.withLook(painted, "ModernComfort")
eq(looked.Look, "ModernComfort", "the new look")
eq((looked.Changes :: any)["Living.Walls"], nil, "the walls go back to the look")
eq((looked.Changes :: any)["Living.Metal"], "Gold", "the metal stays")
eq((looked.Bought :: any)["Living.Metal.Gold"], true, "and what was bought")
eq(InteriorRecord.withLook(nil, "Plain").Look, "", "Keep it plain is saved as \"\"")
-- a bad save never draws or sells anything odd
local stray: any = { Bought = { ["Living.Metal.Gold"] = "yes", [3] = true, ["Living.Metal.Chrome"] = true } }
eq(InteriorRecord.boughtOf(stray)["Living.Metal.Gold"], nil, "only true entries count")
eq(InteriorRecord.boughtOf(stray)["Living.Metal.Chrome"], true, "a true entry counts")
eq(next(InteriorRecord.boughtOf({ Bought = "x" } :: any)), nil, "a Bought that isn't a table is none")
ok(#"Bathroom.Metal.Chrome" <= 50 and #"Bedroom1.Metal" <= 50, "the keys are short")
ok(byName["Living.Kitchen.Fridge1.Door.Handle.Post1"] ~= nil, "the handles on posts")
for _, n in { "Hob4.Door", "HobTop" } do
	local s = byName["Living.Kitchen." .. n]
	ok(s ~= nil and (s.reflectance or 0) == 0 and s.color[1] == s.color[2] and s.color[2] == s.color[3],
		"a neutral black with no shine: " .. n)
end
-- the stone's front edge one plain strip along the run, and the fridge's housing closed above it
local edge = byName["Living.Kitchen.Worktop1.Edge"]
ok(edge ~= nil and edge.material == "SmoothPlastic" and math.abs(edge.size[3] - 10) < 0.001,
	"one plain edge along the worktop's 10")
local rail = byName["Living.Kitchen.Fridge1.TopRail"]
local fridgeDoor = byName["Living.Kitchen.Fridge1.Door"]
ok(rail ~= nil and math.abs(rail.pos[2] - rail.size[2] / 2 - (fridgeDoor.pos[2] + fridgeDoor.size[2] / 2)) < 0.001,
	"a white rail from the fridge's top up to its cabinet")
-- the switches: the frames bevelled and the bars on posts, 38 more parts than the flats' 320 allow (with the
-- towel rail and the mirror's edge)
KITCHEN.BUILT.BEVEL, KITCHEN.BUILT.POSTS = true, true
for _, m in { false, true } do
	local extra = InteriorLayout.build(ap1, nil, m)
	eq(InteriorLayout.count(extra).parts, 358, "bevels and posts: 358 parts" .. (if m then " (mirrored)" else ""))
	local seen = {}
	for _, s in extra do
		ok(not seen[s.name], "names are unique with bevels and posts: " .. s.name)
		seen[s.name] = true
		if s.kind == "Wedge" then
			local i, fc = s.inward :: { number }, s.face :: { number }
			ok(math.abs(i[1] * fc[1] + i[3] * fc[2]) < 0.001 and math.abs(i[1] ^ 2 + i[2] ^ 2 + i[3] ^ 2 - 1) < 0.001,
				"a bevel leans across its front: " .. s.name)
		elseif s.kind == "Rod" then
			ok(s.axis ~= nil, "a rod's axis: " .. s.name)
		end
	end
end
KITCHEN.BUILT.BEVEL, KITCHEN.BUILT.POSTS = false, true
-- option B, the generated models: one model a unit, the sink's with its own top
KITCHEN.style = "Models"
local models = {}
for _, s in InteriorLayout.build(ap1, nil, false) do models[s.name] = s end
local mFridge = models["Living.Kitchen.Fridge1"]
ok(math.abs(mFridge.pos[3] - 15) < 0.001, "models: the fridge in the corner by the front wall")
eq(mFridge.face[1], -1, "models: the kitchen faces into the room")
ok(math.abs(models["Living.Kitchen.HobTop"].pos[3] - models["Living.Kitchen.Hob4"].pos[3]) < 0.001,
	"models: the hob over the oven's middle")
local mm = {}
for _, s in InteriorLayout.build(ap1, nil, true) do mm[s.name] = s end
ok(math.abs(mm["Living.Kitchen.Fridge1"].pos[1] + mFridge.pos[1]) < 0.001, "models mirrored: the kitchen on the other side")
eq(mm["Living.Kitchen.Fridge1"].face[1], 1, "models mirrored: and facing the other way")
KITCHEN.style = "Built"
local stack = byName["Hall.Laundry.Stack"]
ok(math.abs(stack.pos[1] - (14.4 + 1.2 - 18.5)) < 0.001, "the washer and dryer at the closet's left")
local tub = byName["Bathroom.Bath.Tub"]
ok(math.abs(tub.pos[1] - (23.0 - 3.3 - 18.5)) < 0.001, "the bath's tap end on the right wall")
ok(byName["Bathroom.Bath.Ledge"] ~= nil, "a tiled ledge at the other end")
eq(byName["Living.CeilingLight4.Shade"].prop, "PendantShade", "a pendant over the table")
eq(byName["Living.CeilingLight4.Shade"].fallback, "FlushLight", "a flush light until the pendant is made")
eq(byName["Living.Window2.Cassette"].attrs.Window, "Window2", "the balcony door has its blind")
-- every opening is lined on both sides and the top, from in front of the paint and tiles back to the
-- frame (0.55 into the wall), so no brick shows beside a frame (Residential, 2026-12-27)
for _, r in ap1.rooms do
	for _, w in r.windows do
		local base = r.id .. "." .. w.id .. "."
		local mid = if w.faceZ ~= 0 then w.x else w.z
		local function along(s: any): (number, number)
			local i = if w.faceZ ~= 0 then 1 else 3
			return s.pos[i] - s.size[i] / 2, s.pos[i] + s.size[i] / 2
		end
		local function depth(s: any): (number, number)
			local i = if w.faceZ ~= 0 then 3 else 1
			local f = if w.faceZ ~= 0 then w.faceZ else w.faceX
			local at = if w.faceZ ~= 0 then w.z else w.x
			local a, b = (s.pos[i] - s.size[i] / 2 - at) * f, (s.pos[i] + s.size[i] / 2 - at) * f
			return math.min(a, b), math.max(a, b)
		end
		for _, n in { "LiningLeft", "LiningRight", "LiningTop" } do
			local s = byName[base .. n]
			ok(s ~= nil, "a lining: " .. base .. n)
			if s then
				local back, front = depth(s)
				ok(math.abs(back + 0.55) < 0.001, "the lining reaches the frame: " .. base .. n)
				ok(front >= 0.06 and front <= 0.15, "the lining covers the paint and tiles: " .. base .. n)
				local a0, a1 = along(s)
				ok(a0 >= mid - w.width / 2 - 0.001 and a1 <= mid + w.width / 2 + 0.001, "inside the opening: " .. base .. n)
				eq(s.color, Interiors.TRIM.color, "trim-coloured: " .. base .. n)
			end
		end
		local top = byName[base .. "LiningTop"]
		if top then ok(math.abs(top.pos[2] + top.size[2] / 2 - w.head) < 0.001, "the top lining at the head: " .. base) end
		local left = byName[base .. "LiningLeft"]
		if left then
			ok(math.abs(left.pos[2] - left.size[2] / 2 - w.sill) < 0.001 and math.abs(left.pos[2] + left.size[2] / 2 - w.head) < 0.001, "the side linings from sill to head: " .. base)
		end
	end
end
local mspecs = InteriorLayout.build(ap1, nil, true)
local mByName = {}
for _, s in mspecs do mByName[s.name] = s end
ok(math.abs(mByName["Living.Kitchen.Fridge1.Body"].pos[1] + fridge.pos[1]) < 0.001, "mirrored: the kitchen on the other side")
eq(mByName["Living.Kitchen.Hob4.Knob1"].axis[1], 1, "mirrored: and facing the other way")
ok(math.abs(mByName["Living.Kitchen.Fridge1.Body"].pos[3] - 15) < 0.001, "mirrored: the fridge still by the front wall")
ok((mByName["Living.Kitchen.Fridge1.Door.Handle"] or mByName["Living.Kitchen.Fridge1.Door.Handle.Bar"]).pos[3] < 15,
	"mirrored: its handles still on the sink's side")
-- a record changes only the finishes
local urban = InteriorLayout.build(ap1, { Look = "UrbanLiving" }, false)
local uByName = {}
for _, s in urban do uByName[s.name] = s end
eq(uByName["Bedroom1.WallBack.1"].attrs.Finish, "PaintNavy", "the record's look is drawn")
eq(uByName["Hall.Floor.1"].attrs.Finish, "FloorWalnut", "the hall's floor goes with the living room's")
eq(#urban, #specs, "a look changes colours, never what's drawn")
local bare = InteriorLayout.build(ap1, nil, false, function(): boolean return false end)
local bByName = {}
for _, s in bare do bByName[s.name] = s end
ok(bByName["Living.CeilingLight4.Shade"] == nil and bByName["Living.CeilingLight4.Diffuser"] ~= nil,
	"no pendant model yet: a flush light over the table")
eq(bByName["Living.CeilingLight4.Light"].pos[2], 10, "its light 1.0 under the ceiling, as the others")
eq(InteriorLayout.count(bare).lights, 8, "still a light at every point")
local fitting = InteriorLayout.fitting("Living", room(ap1, "Living").lights[4], "FlushLight")
eq(#fitting, 3, "a flush light: its rim, its diffuser and its light")
eq(fitting[3].brightness, 1.2, "the shell's own light: brightness 1.2")
eq(fitting[3].range, 16, "and the point's range")

-- The table for four: four chairs, two along each long side, inside its place with room to walk
local T4 = Interiors.TABLE_FOR_FOUR
eq(#T4.chairs, 4, "four chairs")
local front, behind = 0, 0
local x0, x1, z0, z1 = -T4.table.w / 2, T4.table.w / 2, -T4.table.d / 2, T4.table.d / 2
for i, c in T4.chairs do
	if c[2] > 0 then front += 1 else behind += 1 end
	local cz0, cz1 = math.abs(c[2]) - T4.chair.d / 2, math.abs(c[2]) + T4.chair.d / 2
	ok(cz0 < T4.table.d / 2 and cz1 > T4.table.d / 2, "chair " .. i .. ": its seat tucked under the top, its back clear")
	ok(math.abs(c[1]) + T4.chair.w / 2 < T4.table.w / 2 - 0.2, "chair " .. i .. ": between the table's end legs")
	x0, x1 = math.min(x0, c[1] - T4.chair.w / 2), math.max(x1, c[1] + T4.chair.w / 2)
	z0, z1 = math.min(z0, c[2] - T4.chair.d / 2), math.max(z1, c[2] + T4.chair.d / 2)
	for j, o in T4.chairs do
		if j > i and o[2] * c[2] > 0 then
			ok(math.abs(o[1] - c[1]) >= T4.chair.w + 0.3, "chairs " .. i .. " and " .. j .. " apart")
		end
	end
end
ok(front == 2 and behind == 2, "two along each long side")
local dining
for _, p in room(ap1, "Living").spots do
	if p.id == "DiningTable" then dining = p end
end
ok(math.abs(dining.w - T4.place.w) < 0.001 and math.abs(dining.d - T4.place.d) < 0.001, "the place is 6.8 x 5.2")
ok(x1 - x0 <= T4.place.w and z1 - z0 <= T4.place.d, string.format("the set fits its place (%.2f x %.2f)", x1 - x0, z1 - z0))

-- Julie's walk-through of A2: every look's pieces in their places
for _, look in Interiors.LOOKS do
	if look.id ~= Interiors.PLAIN then
		local pieces = Interiors.TEST_FURNISHING[look.id]
		ok(pieces ~= nil, "a walk-through list for " .. look.id)
		if pieces then
			for _, m in { false, true } do
				local specs, missing = InteriorLayout.furnish(ap1, pieces, m)
				eq(#missing, 0, look.id .. ": every piece has its place" .. (if m then " (mirrored)" else ""))
				local count = 0
				for _ in pieces do count += 1 end
				eq(#specs, count, look.id .. ": every piece drawn")
				local seen = {}
				for _, s in specs do
					ok(not seen[s.name], "a piece's name is unique: " .. s.name)
					seen[s.name] = true
					ok(s.fit == "floor" or s.fit == "wall" or s.fit == "on", "drawn as made: " .. s.name)
				end
			end
			eq(pieces["Living.Sofa"], look.id .. "Sofa", look.id .. ": its own sofa")
			eq(pieces["Living.DiningTable"], "SampleTableForFour", look.id .. ": the table for four")
		end
	end
end
ok(Interiors.TEST_FURNISHING.ModernComfort["Living.Picture1"] ~= Interiors.TEST_FURNISHING.UrbanLiving["Living.Picture1"],
	"each look's own print in the living room")
do
	local specs, missing = InteriorLayout.furnish(ap1, Interiors.TEST_FURNISHING.ModernComfort, false)
	local by = {}
	for _, s in specs do by[s.name] = s end
	local sofa = by["Living.Sofa.Piece"]
	ok(math.abs(sofa.pos[1] - ((1.6 + 12.2) / 2 - 18.5)) < 0.001 and math.abs(sofa.pos[3] - (18.5 - (1.2 + 6.4) / 2)) < 0.001
		and sofa.pos[2] == 0, "the sofa in the middle of its place, on the floor")
	eq(sofa.face[2], -1, "the sofa faces the TV")
	eq(sofa.fit, "floor", "the sofa stands on the floor")
	local pic = by["Bedroom1.Picture1.Piece"]
	eq(pic.fit, "wall", "the picture over the bed hangs on the wall")
	eq(pic.pos[2], 8.6, "at 8.6")
	local vase = by["Bedroom1.Tabletop1.Piece"]
	eq(vase.fit, "on", "the vase set stands on the chest")
	eq(vase.pos[2], 4, "on its top, at 4")
	eq(#missing, 0, "nothing missing")
	local mspecs = InteriorLayout.furnish(ap1, Interiors.TEST_FURNISHING.ModernComfort, true)
	local mby = {}
	for _, s in mspecs do mby[s.name] = s end
	ok(math.abs(mby["Living.Sofa.Piece"].pos[1] + sofa.pos[1]) < 0.001, "mirrored: the sofa on the other side")
	eq(mby["Bedroom1.Chest.Piece"].face[1], -by["Bedroom1.Chest.Piece"].face[1], "mirrored: the chest faces the other way")
	local _, unknown = InteriorLayout.furnish(ap1, { ["Living.Nowhere"] = "X", Stray = "Y" }, false)
	eq(#unknown, 2, "a key with no place is reported, not drawn")
end

print(string.format("interiors: %d passed, %d failed", passed, failed))
if failed > 0 then error("interiors tests failed") end
