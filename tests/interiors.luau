-- Tests for Config/Interiors and Util/InteriorRecord (Interior Design). Pure Luau, except the last part:
-- InteriorService and InteriorController's bought homes, run from their source on lune's Roblox stand-ins.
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

----------------------------------------------------------------------------------------------------
-- A bought home's inside (home buying, 2026-12-27): the models, the record's signature, the server's
-- store (InteriorService) and the screen's drawing and tryInterior (InteriorController), on stand-ins
----------------------------------------------------------------------------------------------------
do
	-- every model a plan can draw, in any look and either way round
	local styleWas = Interiors.KITCHEN.style
	for _, style in { "Built", "Models" } do
		Interiors.KITCHEN.style = style
		local names = InteriorLayout.models(ap1)
		local set = {}
		for i, n in names do
			ok(not set[n], style .. ": each model once: " .. n)
			set[n] = true
			if i > 1 then ok(names[i - 1] < n, style .. ": sorted") end
		end
		local every = true
		for _, look in Interiors.LOOKS do
			for _, m in { false, true } do
				local rec = if look.id == Interiors.PLAIN then nil else { Look = look.id, Changes = {} }
				for _, s in InteriorLayout.build(ap1, rec, m) do
					ok(s.fallback == nil or (Interiors.FITTINGS[s.fallback] ~= nil and Interiors.FITTINGS[s.fallback].prop == nil and not set[s.fallback]),
						style .. ": a stand-in is a fitting drawn from parts, not a model to send: " .. tostring(s.fallback))
					for _, n in { s.prop } do
						if n and not set[n] then
							every = false
							print("  missing from models(): " .. n)
						end
					end
				end
			end
		end
		ok(every, style .. ": every model any look draws is in it")
		eq(#names, if style == "Built" then 6 else 12, style .. ": how many")
	end
	Interiors.KITCHEN.style = styleWas
	eq(table.concat(InteriorLayout.models(ap1), " "),
		"BathTub LaundryStack PendantShade SawyerToilet SawyerVanity TradeFaucet", "the condo's six, today (the flush light is drawn from parts)")

	-- one line a record
	local S = InteriorRecord.signature
	eq(S({ Look = "UrbanLiving", Changes = { ["Living.Walls"] = "PaintSage", ["Kitchen.Floor"] = "FloorLightOak" } }),
		S({ Look = "UrbanLiving", Changes = { ["Kitchen.Floor"] = "FloorLightOak", ["Living.Walls"] = "PaintSage" } }),
		"the same in any order")
	eq(S(nil), S({ Look = "", Changes = {} }), "none is plain")
	eq(S({ Look = "NoSuchLook" }), S({ Look = "Plain" }), "an unknown look is plain")
	ok(S({ Look = "UrbanLiving", Changes = {} }) ~= S({ Look = "ModernComfort", Changes = {} }), "two looks differ")
	ok(S({ Changes = { ["Living.Walls"] = "PaintSage" } }) ~= S({ Changes = { ["Living.Walls"] = "PaintCream" } }),
		"two paints differ")
	eq(S({ Look = "UrbanLiving", Changes = { [1] = "x", ["Living.Walls"] = 5, Stray = {} } }),
		S({ Look = "UrbanLiving", Changes = {} }), "a save's strays are left out")
	eq(S("odd" :: any), S(nil), "not a record: plain, and no error")
	local mine = { Look = "UrbanLiving", Changes = { ["Living.Walls"] = "PaintSage", [2] = "x" } }
	local copy = InteriorRecord.copy(mine) :: any
	mine.Look, mine.Changes["Living.Walls"] = "ModernComfort", "PaintCream"
	eq(copy.Look, "UrbanLiving", "a copy keeps its look when the caller's changes")
	eq(copy.Changes["Living.Walls"], "PaintSage", "and its paint")
	eq(copy.Changes[2], nil, "a copy leaves strays out")
	eq(InteriorRecord.copy(nil), nil, "a copy of none is none")
	eq((InteriorRecord.copy({}) :: any).Look, "", "a copy without a look is plain")
end

-- stand-ins shared by the server's and the screen's tests
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Instance, Vector3, CFrame, Enum = roblox.Instance, roblox.Vector3, roblox.CFrame, roblox.Enum
local A2, A3 = "LindenApartmentsA2", "LindenApartmentsA3"

local function newWorld()
	local game = roblox.Instance.new("DataModel")
	local ws = game:GetService("Workspace")
	local floors = {}
	for i, id in { A2, A3 } do
		local home = Instance.new("Model")
		home.Name = id
		home:AddTag("Home")
		home:SetAttribute("HomeId", id)
		home.Parent = ws
		local fl = Instance.new("Model")
		fl.Name = "Floors"
		fl.Parent = home
		local floor = Instance.new("Part")
		floor.Name = "Floor0"
		floor.Size = Vector3.new(37, 1, 37)
		floor.CFrame = CFrame.new(i * 1000, 0, 0)
		floor.Position = Vector3.new(i * 1000, 0, 0)
		floor:AddTag("HomeFloor")
		floor:SetAttribute("Storey", 0)
		floor.Parent = fl
		floors[id] = floor
		local blind = Instance.new("Part")
		blind.Name = "Blind"
		blind:AddTag("HomeBlind")
		blind.Parent = home
	end
	local tags = {
		GetTagged = function(_, tag)
			local out = {}
			for _, d in game:GetDescendants() do
				if d:HasTag(tag) then table.insert(out, d) end
			end
			return out
		end,
		GetInstanceAddedSignal = function()
			return { Connect = function() return { Disconnect = function() end } end }
		end,
	}
	tags.GetInstanceRemovedSignal = tags.GetInstanceAddedSignal
	return game, ws, floors, tags
end

-- a clock that moves only when told, and the threads waiting on it
local function newClock()
	local c = { now = 0, queue = {} }
	local function run(co, ...)
		local fine, why = coroutine.resume(co, ...)
		if not fine then error(why) end
	end
	c.task = {
		spawn = function(fn, ...)
			local co = coroutine.create(fn)
			run(co, ...)
			return co
		end,
		defer = function(fn, ...)
			table.insert(c.queue, { co = coroutine.create(fn), at = c.now, args = { ... } })
		end,
		wait = function(t)
			table.insert(c.queue, { co = coroutine.running(), at = c.now + (t or 0), args = {} })
			return coroutine.yield()
		end,
	}
	function c.advance(dt)
		local target = c.now + dt
		while true do
			local best
			for i, q in c.queue do
				if q.at <= target and (not best or q.at < c.queue[best].at) then best = i end
			end
			if not best then break end
			local q = table.remove(c.queue, best)
			c.now = math.max(c.now, q.at)
			run(q.co, table.unpack(q.args))
		end
		c.now = target
	end
	return c
end

local function load(path: string, env: { [string]: any }): any
	env.Instance, env.Vector3, env.CFrame, env.Enum = Instance, Vector3, CFrame, Enum
	return luau.load(fs.readFile(path), { debugName = path, environment = env })()
end

----------------------------------------------------------------------------------------------------
-- The server: InteriorService
----------------------------------------------------------------------------------------------------
do
	local game, ws, floors, tags = newWorld()
	local storage = game:GetService("ServerStorage")
	local names = InteriorLayout.models(ap1)
	local props = Instance.new("Folder")
	props.Name = "InteriorProps"
	props.Parent = storage
	for i, n in names do
		if i <= 4 then
			local m = Instance.new("Model")
			m.Name = n
			Instance.new("Part").Parent = m
			m.Parent = props
		end
	end
	local library = Instance.new("Folder")
	library.Name = "GrindLineAssets"
	library.Parent = storage
	local shelf = Instance.new("Folder")
	shelf.Parent = library
	for i, n in names do
		if i > 4 and i < #names then -- a bare mesh, deep in the library; the last isn't kept anywhere
			local p = Instance.new("MeshPart")
			p.Name = n
			p.Parent = shelf
		end
	end
	local gui = Instance.new("PlayerGui")
	local root = Instance.new("Part")
	root.Position = Vector3.new(0, 0, 0)
	local hasCharacter = true
	local player = {
		FindFirstChildOfClass = function(_, class)
			return if class == "PlayerGui" then gui else nil
		end,
	}
	setmetatable(player, {
		__index = function(_, k)
			if k == "Character" then
				return if hasCharacter then { FindFirstChild = function() return root end } else nil
			end
			return nil
		end,
	})
	local bought = { A2 }
	local open = true
	local warnings = {}
	local service = load("src/server/Services/InteriorService.luau", {
		game = {
			GetService = function(_, name)
				if name == "CollectionService" then return tags end
				if name == "Players" then
					return { GetPlayers = function() return { player } end, PlayerRemoving = { Connect = function() end } }
				end
				if name == "ReplicatedStorage" then
					return { Shared = { Config = { HomePlans = "HomePlans", Homes = "Homes" }, Util = { InteriorLayout = "InteriorLayout" } } }
				end
				return game:GetService(name)
			end,
		},
		script = { Parent = { HomeService = "HomeService" } },
		require = function(what)
			return ({
				HomePlans = HomePlans,
				InteriorLayout = InteriorLayout,
				Homes = { open = function() return open end },
				HomeService = { homesOf = function() return table.clone(bought) end },
			})[what]
		end,
		warn = function(m)
			table.insert(warnings, m)
		end,
	})
	local function at(studs: number)
		root.Position = floors[A2].Position + Vector3.new(studs, 0, 0)
		service.step(player)
		return gui:FindFirstChild("InteriorModels")
	end
	local function plans(list, held)
		local out = {}
		for p in service.plansFor(list, held) do table.insert(out, p) end
		table.sort(out)
		return table.concat(out, " ")
	end

	eq(plans({ { plan = "AP1", distance = 199 } }, {}), "AP1", "wanted within 200")
	eq(plans({ { plan = "AP1", distance = 210 } }, {}), "", "not from 210 before it's held")
	eq(plans({ { plan = "AP1", distance = 239 } }, { AP1 = true }), "AP1", "kept to 240 once held")
	eq(plans({ { plan = "AP1", distance = 241 } }, { AP1 = true }), "", "gone past 240")
	eq(plans({ { plan = "AP1", distance = 900 }, { plan = "AP1", distance = 150 } }, {}), "AP1",
		"two homes of one plan: the nearer counts")
	eq(plans({}, { AP1 = true }), "", "no homes: nothing")
	eq(table.concat(service.namesFor({ AP1 = true }), " "), table.concat(names, " "), "a plan's models are its models()")
	eq(#service.namesFor({ NoSuchPlan = true }), 0, "a plan that isn't written: none")
	eq(service.SEND, 200, "sent from 200 (drawn from 140)")

	eq(at(300), nil, "far off: nothing sent")
	local store = at(190)
	ok(store ~= nil, "within 200: the store comes")
	eq(store and store.Enabled, false, "a store that's never drawn")
	eq(store and store:GetAttribute("Count"), #names - 1, "every model that's kept, counted")
	eq(store and #store:GetChildren(), #names - 1, "and held")
	local bare = store and store:FindFirstChild(names[5])
	ok(bare and bare:IsA("Model") and bare.PrimaryPart and bare.PrimaryPart:IsA("MeshPart"),
		"a bare library mesh comes as a model")
	ok(storage:FindFirstChild("InteriorProps"):FindFirstChild(names[1]) ~= nil, "the kept ones stay kept (copies are sent)")
	eq(#warnings, 1, "the one not kept anywhere is named")
	ok(warnings[1] and string.find(warnings[1], names[#names], 1, true) ~= nil, "by its name")
	eq(at(220), store, "kept at 220, the same store")
	at(225)
	eq(#warnings, 1, "named once only")
	eq(at(250), nil, "gone past 240")
	eq(at(210), nil, "not again from 210")
	ok(at(150) ~= nil, "back within 200")
	gui:FindFirstChild("InteriorModels"):Destroy()
	ok(at(150) ~= nil, "a store that went is made again")
	hasCharacter = false
	service.step(player)
	ok(gui:FindFirstChild("InteriorModels") ~= nil, "no character: what they hold stays")
	hasCharacter = true
	bought = {}
	eq(at(150), nil, "a home they no longer have: gone")
	bought = { A2, "NoPlanHome" }
	ok(at(150) ~= nil, "a home with no plan is left out, not an error")
	open = false
	service.Start() -- (it would never return if it ran)
	ok(true, "Start returns at once while homes aren't for sale")
end

----------------------------------------------------------------------------------------------------
-- The screen: InteriorController's bought homes and tryInterior
----------------------------------------------------------------------------------------------------
local function newScreen(opts: { oldHomeController: boolean?, closed: boolean?, noHomes: boolean? }?)
	local game, ws, floors, tags = newWorld()
	local clock = newClock()
	local gui = Instance.new("PlayerGui")
	local root = Instance.new("Part")
	root.Position = Vector3.new(0, 500, 0)
	root.CFrame = CFrame.new(0, 500, 0)
	local draws, setWorld, warnings = {}, {}, {}
	local hc = { near = {}, saved = {}, onNear = {}, onChanged = {} }
	local HomeController: any = {
		onChanged = function(fn) table.insert(hc.onChanged, fn) end,
	}
	if not (opts and opts.oldHomeController) then
		HomeController.near = function() return table.clone(hc.near) end
		HomeController.interiorOf = function(id)
			local s = hc.saved[id]
			return { Look = s and s.Look or "", Changes = s and s.Changes or {} }
		end
		HomeController.onNear = function(fn) table.insert(hc.onNear, fn) end
	end
	local folderRoot = Instance.new("Folder")
	folderRoot.Name = "Interiors"
	folderRoot.Parent = ws
	local Draw = {}
	function Draw.clear(homeId)
		local f = folderRoot:FindFirstChild(homeId)
		if f then f:Destroy() end
	end
	function Draw.draw(homeId, _, floor, _, record, mirrored, getProp)
		Draw.clear(homeId)
		local f = Instance.new("Folder")
		f.Name = homeId
		local light = Instance.new("PointLight")
		light.Enabled = false
		local fitting = Instance.new("Part")
		fitting:SetAttribute("Glows", true)
		fitting.Material = Enum.Material.SmoothPlastic
		light.Parent = fitting
		fitting.Parent = f
		f.Parent = folderRoot
		table.insert(draws, {
			home = homeId,
			sig = InteriorRecord.signature(record),
			mirrored = mirrored,
			floor = floor,
			toilet = getProp("SawyerToilet") ~= nil,
		})
		return f
	end
	local player = {
		UserId = 1,
		FindFirstChildOfClass = function(_, class)
			return if class == "PlayerGui" then gui else nil
		end,
		Character = { FindFirstChild = function() return root end },
	}
	local controller = load("src/client/Controllers/InteriorController.luau", {
		game = {
			GetService = function(_, name)
				if name == "CollectionService" then return tags end
				if name == "Players" then return { LocalPlayer = player } end
				if name == "ContentProvider" then return { PreloadAsync = function() end } end
				if name == "ReplicatedStorage" then
					return {
						Shared = {
							Config = {
								HomePlans = "HomePlans",
								FindFirstChild = function(_, name)
									return if name == "Homes" and not (opts and opts.noHomes) then "Homes" else nil
								end,
							},
							Util = { InteriorLayout = "InteriorLayout", InteriorRecord = "InteriorRecord" },
						},
					}
				end
				return game:GetService(name)
			end,
		},
		workspace = ws,
		script = {
			Parent = {
				InteriorDraw = "InteriorDraw",
				HomeController = "HomeController",
				FindFirstChild = function(_, name)
					return if name == "HomesApp" then "HomesApp" else nil
				end,
			},
		},
		require = function(what)
			return ({
				HomePlans = HomePlans,
				InteriorLayout = InteriorLayout,
				InteriorRecord = InteriorRecord,
				InteriorDraw = Draw,
				HomeController = HomeController,
				Homes = { open = function() return not (opts and opts.closed) end },
				HomesApp = {
					setWorld = function(parts)
						for k, v in parts do setWorld[k] = v end
					end,
				},
			})[what]
		end,
		task = clock.task,
		os = { clock = function() return clock.now end },
		warn = function(m) table.insert(warnings, m) end,
	})
	local s = {
		controller = controller, clock = clock, gui = gui, root = root, floors = floors, ws = ws,
		draws = draws, setWorld = setWorld, warnings = warnings, hc = hc,
	}
	-- InteriorService's store, with every model or all but `without`
	function s.store(without: string?)
		local old = gui:FindFirstChild("InteriorModels")
		if old then old:Destroy() end
		local st = Instance.new("ScreenGui")
		st.Name = "InteriorModels"
		local count = 0
		for _, n in InteriorLayout.models(ap1) do
			if n ~= without then
				local m = Instance.new("Model")
				m.Name = n
				m.Parent = st
				count += 1
			end
		end
		st:SetAttribute("Count", count)
		st.Parent = gui
		return st
	end
	function s.near(list)
		hc.near = list
		for _, fn in hc.onNear do clock.task.spawn(fn) end
	end
	function s.saved(id, record)
		hc.saved[id] = record
		for _, fn in hc.onChanged do clock.task.spawn(fn) end
	end
	function s.last(id)
		for i = #draws, 1, -1 do
			if draws[i].home == id then return draws[i] end
		end
		return nil
	end
	function s.drawn(id)
		return folderRoot:FindFirstChild(id) ~= nil
	end
	function s.blind(id)
		return ws:FindFirstChild(id):FindFirstChild("Blind").Transparency
	end
	clock.task.spawn(controller.Start)
	return s
end

do
	local SAGE = { Look = "ModernComfort", Changes = { ["Living.Walls"] = "PaintSage" } }
	local URBAN = { Look = "UrbanLiving", Changes = {} }
	local NATURAL = { Look = "NaturalRetreat", Changes = {} }
	local SIG = InteriorRecord.signature
	local sc = newScreen()
	local IC = sc.controller
	eq(sc.setWorld.paint, IC.tryInterior, "the phone's paint is tryInterior")
	sc.store()
	sc.saved(A2, SAGE)
	sc.clock.advance(2)
	eq(#sc.draws, 0, "no home near: nothing drawn")

	sc.near({ A2 })
	sc.clock.advance(0.1)
	eq(#sc.draws, 1, "near a home of theirs: drawn")
	eq(sc.last(A2) and sc.last(A2).sig, SIG(SAGE), "in its saved look and paint")
	eq(sc.last(A2) and sc.last(A2).mirrored, false, "A2 the way it's drawn")
	eq(sc.last(A2) and sc.last(A2).floor, sc.floors[A2], "on its own floor")
	ok(sc.last(A2) and sc.last(A2).toilet, "with the models from the store")
	eq(sc.blind(A2), 1, "the shell's blind hidden")
	eq(sc.blind(A3), 0, "another home's isn't")
	eq(IC.drawnOwned(A2), SIG(SAGE), "what a check in a Play sees")
	sc.saved(A2, SAGE) -- (a piece of furniture bought: the same look)
	sc.clock.advance(3)
	eq(#sc.draws, 1, "furniture, or a second's check, doesn't draw it again")

	-- trying a look on the phone
	local mine = { Look = "UrbanLiving", Changes = {} }
	local co = coroutine.create(function() IC.tryInterior(A2, mine) end)
	coroutine.resume(co)
	eq(coroutine.status(co), "dead", "tryInterior returns at once")
	eq(#sc.draws, 1, "and draws in its own time")
	mine.Look = "NaturalRetreat"
	sc.clock.advance(0.1)
	eq(#sc.draws, 2, "the tried look drawn")
	eq(sc.last(A2).sig, SIG(URBAN), "as it was passed, whatever the caller does to theirs after")
	sc.saved(A2, SAGE) -- (the home's news while trying: the try stays)
	sc.clock.advance(2)
	eq(#sc.draws, 2, "the try stays through the home's news")
	IC.tryInterior(A2, { Look = "UrbanLiving", Changes = {} })
	sc.clock.advance(0.1)
	eq(#sc.draws, 2, "the same try again: nothing new")
	IC.tryInterior(A2, nil)
	sc.clock.advance(0.1)
	eq(sc.last(A2).sig, SIG(SAGE), "nil: the saved look again")
	eq(#sc.draws, 3, "once")

	-- walking out, and back within a second
	IC.tryInterior(A2, URBAN)
	sc.clock.advance(0.1)
	sc.near({})
	sc.clock.advance(0.1)
	ok(not sc.drawn(A2), "walked away: taken off the screen")
	eq(sc.blind(A2), 0, "the shell's blind back")
	eq(IC.drawnOwned(A2), nil, "nothing drawn there")
	local before = #sc.draws
	sc.near({ A2 })
	sc.clock.advance(0.1)
	eq(sc.last(A2).sig, SIG(URBAN), "back before the phone ended it: the try again, not the saved look")
	eq(#sc.draws, before + 1, "drawn once")
	sc.near({})
	sc.clock.advance(0.1)
	local co2 = coroutine.create(function() IC.tryInterior(A2, nil) end)
	coroutine.resume(co2)
	eq(coroutine.status(co2), "dead", "a nil after they've gone returns at once")
	sc.clock.advance(1)
	ok(not sc.drawn(A2), "and draws nothing")
	sc.near({ A2 })
	sc.clock.advance(0.1)
	eq(sc.last(A2).sig, SIG(SAGE), "that nil ended the try even though they'd gone")

	-- the newest wins in each home, not across them
	sc.saved(A3, NATURAL)
	sc.near({ A2, A3 })
	sc.clock.advance(0.1)
	eq(sc.last(A3).sig, SIG(NATURAL), "the second home in its own look")
	eq(sc.last(A3).mirrored, true, "A3 mirrored")
	IC.tryInterior(A2, URBAN)
	sc.clock.advance(0.1)
	IC.tryInterior(A2, nil)
	IC.tryInterior(A3, URBAN)
	sc.clock.advance(0.1)
	eq(sc.last(A2).sig, SIG(SAGE), "A's nil isn't lost to B's try in the same moment")
	eq(sc.last(A3).sig, SIG(URBAN), "and B's try is drawn")
	IC.tryInterior(A2, NATURAL)
	IC.tryInterior(A3, SAGE)
	sc.clock.advance(0.1)
	eq(sc.last(A2).sig, SIG(NATURAL), "two homes trying at once: the first keeps its try")
	eq(sc.last(A3).sig, SIG(SAGE), "and the second has its own")
	IC.tryInterior(A2, nil)
	IC.tryInterior(A3, URBAN)
	sc.clock.advance(0.1)

	-- keep: the server saves the try, then the phone sends nil
	local n0 = #sc.draws
	sc.saved(A3, URBAN)
	sc.clock.advance(0.1)
	IC.tryInterior(A3, nil)
	sc.clock.advance(0.1)
	eq(#sc.draws, n0, "kept: nothing drawn again (it's what's there)")
	eq(sc.last(A3).sig, SIG(URBAN), "the kept look stays")

	-- lights: on while the player is inside a drawn home, off when they step out
	local light = sc.ws.Interiors:FindFirstChild(A2):FindFirstChildWhichIsA("Part")
	sc.root.Position = sc.floors[A2].Position + Vector3.new(0, 3, 0)
	sc.clock.advance(0.5)
	eq(light:FindFirstChildWhichIsA("PointLight").Enabled, true, "inside: its lights on")
	eq(light.Material, Enum.Material.Neon, "and the diffuser glows")
	IC.tryInterior(A2, NATURAL)
	sc.clock.advance(0.5)
	local light2 = sc.ws.Interiors:FindFirstChild(A2):FindFirstChildWhichIsA("Part")
	eq(light2:FindFirstChildWhichIsA("PointLight").Enabled, true, "a look drawn while inside: lights on at once")
	sc.root.Position = Vector3.new(0, 500, 0)
	sc.clock.advance(0.5)
	eq(light2:FindFirstChildWhichIsA("PointLight").Enabled, false, "stepped out: off")
	eq(light2.Material, Enum.Material.SmoothPlastic, "and the diffuser as it was drawn")
	IC.tryInterior(A2, nil)
	sc.clock.advance(0.5)
	local glowsRight = true
	for round = 1, 3 do -- in and out, with a look drawn again each time while inside
		sc.root.Position = sc.floors[A2].Position + Vector3.new(0, 3, 0)
		sc.clock.advance(0.5)
		IC.tryInterior(A2, if round % 2 == 1 then URBAN else nil)
		sc.clock.advance(0.5)
		sc.root.Position = Vector3.new(0, 500, 0)
		sc.clock.advance(0.5)
		local part = sc.ws.Interiors:FindFirstChild(A2):FindFirstChildWhichIsA("Part")
		glowsRight = glowsRight and part.Material == Enum.Material.SmoothPlastic
			and part:FindFirstChildWhichIsA("PointLight").Enabled == false
	end
	ok(glowsRight, "in and out three times, redrawn inside: off and as drawn each time they step out")
	IC.tryInterior(A2, nil)
	sc.clock.advance(0.5)

	-- the balcony counts as part of the home (HOME_BUYING_PLAN.md section 3): out through the balcony door,
	-- a step at a time, the lights stay on; past the balcony's front, off. (AP1's balcony: plan x 8.32 to
	-- 29.68, 5.68 deep, so z 18.5 to 24.18 from the floor's middle, x -10.18 to 11.18 in A2)
	local function outdoorsOf(id: string): { any }
		local out = {}
		for _, room in (HomePlans.forHome(id) :: any).rooms do
			if table.find(room.uses, "Outdoor") then
				for _, r in room.rects do table.insert(out, r) end
			end
		end
		return out
	end
	local flCf, flSize = CFrame.new(0, 0, 0), Vector3.new(37, 1, 37)
	local bA2, bA3 = outdoorsOf(A2), outdoorsOf(A3)
	local function on(rects, x: number, z: number, margin: number, y: number?): boolean
		return IC.onStorey(flCf, flSize, rects, Vector3.new(x, 0.5 + (y or 2.5), z), margin)
	end
	eq(#bA2, 1, "AP1 has one outdoor room on its storey: the balcony")
	ok(on(bA2, 3, 18.5, 0.5), "in the balcony doorway, 0.5 in from the edge: on (the room and its balcony are one area)")
	ok(not on({}, 3, 18.5, 0.5), "the same spot without the balcony is the floor's very edge: off")
	ok(on(bA2, 3, 23.6, 0.5) and not on(bA2, 3, 23.8, 0.5), "the balcony's front: on 0.58 in, off 0.38 in")
	ok(on(bA2, 3, 25.1, -1) and not on(bA2, 3, 25.3, -1), "once on it, a stud past its front: on to 25.18, then off")
	ok(not on(bA2, 11, 18.7, 0.5), "beside the balcony's end, within 0.5 of it: off")
	ok(on(bA2, 10.5, 21, 0.5) and not on(bA3, 10.5, 21, 0.5), "A3's balcony is A2's mirrored: x -11.18 to 10.18")
	ok(on(bA3, -10.5, 21, 0.5) and not on(bA2, -10.5, 21, 0.5), "and the other way round")
	ok(not on(bA2, 3, 21, 0.5, 11) and not on(bA2, 3, 21, 0.5, -2), "the height as on the floor: 1.5 under to 10 over")
	local turned = CFrame.new(100, 4, 50) * CFrame.Angles(0, math.rad(90), 0)
	ok(IC.onStorey(turned, flSize, bA2, turned:PointToWorldSpace(Vector3.new(3, 3, 21)), 0.5)
		and not IC.onStorey(turned, flSize, bA2, turned:PointToWorldSpace(Vector3.new(3, 3, 26)), 0.5),
		"on a floor part turned in the world, the balcony follows it")
	local same = true
	for _, m in { 0.5, -1, 0 } do
		for x = -20, 20, 0.7 do
			for z = -20, 20, 0.7 do
				for _, y in { -2, 0, 5, 11 } do
					local p = Vector3.new(x, 0.5 + y, z)
					same = same and IC.onStorey(flCf, flSize, {}, p, m) == IC.overFloor(flCf, flSize, p, m)
				end
			end
		end
	end
	ok(same, "with no outdoor rooms it's exactly overFloor (a grid of points, three margins, four heights)")

	local function lit(): boolean
		local part = sc.ws.Interiors:FindFirstChild(A2):FindFirstChildWhichIsA("Part")
		return part:FindFirstChildWhichIsA("PointLight").Enabled == true and part.Material == Enum.Material.Neon
	end
	local walkedOut = true
	for z = 14, 23.5, 0.25 do
		sc.root.Position = sc.floors[A2].Position + Vector3.new(3, 3, z)
		sc.clock.advance(0.3)
		walkedOut = walkedOut and lit()
	end
	ok(walkedOut, "from the living room out onto the balcony, a quarter stud at a time: lit at every step")
	sc.root.Position = sc.floors[A2].Position + Vector3.new(3, 3, 24.9)
	sc.clock.advance(0.5)
	ok(lit(), "against the balcony's glass guard (within a stud of its edge): still lit")
	sc.root.Position = sc.floors[A2].Position + Vector3.new(3, 3, 26)
	sc.clock.advance(0.5)
	ok(not lit(), "beyond the balcony: off")
	sc.root.Position = sc.floors[A2].Position + Vector3.new(14, 3, 21)
	sc.clock.advance(0.5)
	ok(not lit(), "beside the balcony, where there's no floor and no balcony: off")
	sc.root.Position = sc.floors[A2].Position + Vector3.new(3, 3, 21)
	sc.clock.advance(0.5)
	ok(lit(), "straight onto the balcony from outside it: on")
	sc.root.Position = Vector3.new(0, 500, 0)
	sc.clock.advance(0.5)

	-- Julie's test look takes a home over, and gives it back
	IC.showTest(A2, nil, {}, function() return nil end)
	sc.clock.advance(0.1)
	eq(IC.drawnOwned(A2), nil, "a test look: the owner's drawing is off")
	local n1 = #sc.draws
	sc.clock.advance(3)
	eq(#sc.draws, n1, "and stays off under the test look")
	IC.endTest(A2)
	sc.clock.advance(1.5)
	eq(sc.last(A2).sig, SIG(SAGE), "after the test: theirs again")
	eq(#sc.warnings, 0, "no warnings")
end

do
	-- the models arrive late, or one never comes
	local sc = newScreen()
	sc.saved(A2, { Look = "", Changes = {} })
	sc.near({ A2 })
	sc.clock.advance(2)
	eq(#sc.draws, 0, "no store yet: waits")
	sc.store()
	sc.clock.advance(0.5)
	eq(#sc.draws, 1, "the store came: drawn")
	ok(sc.last(A2).toilet, "with its models")
	local sc2 = newScreen()
	sc2.store("SawyerToilet")
	sc2.saved(A2, { Look = "", Changes = {} })
	sc2.near({ A2 })
	sc2.clock.advance(0.5)
	eq(#sc2.draws, 1, "a complete store without one: drawn without it")
	ok(not sc2.last(A2).toilet, "(no toilet)")
	sc2.clock.advance(5)
	eq(#sc2.draws, 1, "and not again while it isn't there")
	local m = Instance.new("Model")
	m.Name = "SawyerToilet"
	m.Parent = sc2.gui:FindFirstChild("InteriorModels")
	sc2.clock.advance(1.5)
	eq(#sc2.draws, 2, "it came: drawn again")
	ok(sc2.last(A2).toilet, "with it")
	-- a server whose HomeController has no home buying yet (Studio before home buying's turn)
	local old = newScreen({ oldHomeController = true })
	eq(old.setWorld.paint, nil, "no home buying: the phone's paint isn't given")
	old.store()
	old.controller.tryInterior(A2, { Look = "UrbanLiving" })
	old.clock.advance(3)
	eq(#old.draws, 0, "and nothing is drawn")
	eq(#old.warnings, 0, "or warned")
	-- homes not for sale (today), or a Studio without Config/Homes: nothing of the owners' part runs
	for _, case in { { closed = true }, { noHomes = true } } do
		local what = if case.closed then "homes not for sale" else "no Config/Homes"
		local sc3 = newScreen(case)
		eq(sc3.setWorld.paint, nil, what .. ": the phone's paint isn't given")
		eq(#sc3.hc.onNear + #sc3.hc.onChanged, 0, what .. ": no listeners")
		sc3.store()
		sc3.saved(A2, { Look = "UrbanLiving", Changes = {} })
		sc3.near({ A2 })
		sc3.controller.tryInterior(A2, { Look = "UrbanLiving" })
		sc3.clock.advance(3)
		eq(#sc3.draws, 0, what .. ": nothing drawn")
		eq(#sc3.warnings, 0, what .. ": nothing warned")
		sc3.root.Position = sc3.floors[A2].Position + Vector3.new(0, 3, 0)
		sc3.clock.advance(0.5)
		eq(sc3.blind(A2), 1, what .. ": the shell's own blinds still go up inside")
	end
end

print(string.format("interiors: %d passed, %d failed", passed, failed))
if failed > 0 then error("interiors tests failed") end
