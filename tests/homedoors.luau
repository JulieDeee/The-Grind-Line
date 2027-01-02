-- The owner's doors (Client/Controllers/HomeDoors): whose they are, that they open and shut as built, and that
-- nobody is ever shut in. The module's own code, run on a stand-in building with condos A2 and A3.
return function(t)
	local test, eq = t.test, t.eq
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local rb = require("@lune/roblox")
	local CFrame, Vector3, Instance = rb.CFrame, rb.Vector3, rb.Instance
	local V = Vector3.new
	local BalconyDoor = require("../src/shared/Util/BalconyDoor")

	local function part(parent, name, cf, size)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CFrame, p.Size, p.Parent = name, true, true, cf, size, parent
		return p
	end
	local function model(parent, name)
		local m = Instance.new("Model")
		m.Name, m.Parent = name, parent
		return m
	end

	-- One condo: `dir` 1 for A2 (its front door on the +x side), -1 for A3. Block A's numbers (Residential.luau).
	local function flat(block, id, dir)
		local home = model(block, "LindenApartments" .. id)
		home:SetAttribute("HomeId", home.Name)
		home:AddTag("Home")
		local x0 = if dir == 1 then -388 else -300
		local function P(lx, y, lz)
			return V(x0 + dir * lx, 12.8 + y, -985 - lz)
		end
		local up, front = Vector3.yAxis, V(0, 0, 1)
		part(
			model(home, "Floors"),
			"Floor0",
			CFrame.fromMatrix(P(18.5, -0.05, 18.5), up:Cross(front), up),
			V(37, 0.1, 37)
		)
		local shell = model(home, "Shell")
		local door = model(shell, "Door.Front")
		part(door, "Slab", CFrame.new(P(36.5, 3.9, 18.7)), V(0.3, 7.8, 4.2))
		part(door, "Hinge", CFrame.new(P(36.5, 3.9, 16.6)), V(0.2, 0.2, 0.2))
		local out = model(shell, "Window.Living.2")
		local f = CFrame.fromMatrix(P(14.6, 0, 0), up:Cross(front), up)
		part(out, "Frame", f * CFrame.new(0, 4, -0.325), V(3.6, 8, 0.25))
		part(out, "Glass", f * CFrame.new(0, 4.24, -0.34), V(3.16, 7.08, 0.04))
		part(out, "Threshold", f * CFrame.new(0, -0.04, -0.35), V(3.6, 0.12, 1.3))
		part(out, "Handle", f * CFrame.new(0.4, 3.85, -0.14), V(0.12, 1.1, 0.12))
		part(model(home, "Balcony"), "Slab", CFrame.new(P(19, -0.4, -3)), V(22, 0.6, 6))
		return home
	end

	-- The module in a small world. `w.owned`: ids the player has bought; `w.stand(x, y, z)`: where they are.
	local function world(open)
		local w = { owned = {}, changed = nil }
		local Workspace = Instance.new("Folder")
		local block = model(Workspace, "LindenCourtApartmentsA")
		block:AddTag("ApartmentBlock")
		local core = model(block, "Core")
		local face = CFrame.new(-344, 1.2, -985)
		w.sheet = part(core, "EntranceGlass", face * CFrame.new(0, 4.5, -0.5), V(9.5, 9, 0.04))
		part(core, "EntranceFrame", face * CFrame.new(0, 4.5, -0.5), V(10, 9, 0.24))
		part(core, "PullHandle", face * CFrame.new(0.5, 4.1, -0.3), V(0.14, 3, 0.14))
		local homes = { flat(block, "A2", 1), flat(block, "A3", -1) }
		-- and a townhome, which isn't in an apartment block
		local townhome = model(Workspace, "LindenCourt02")
		townhome:SetAttribute("HomeId", "LindenCourt02")
		table.insert(homes, townhome)
		w.homes, w.block = homes, block

		local character = model(Workspace, "Body")
		local root = part(character, "HumanoidRootPart", CFrame.new(0, 3, 0), V(2, 2, 1))
		w.stand = function(x, y, z)
			root.CFrame = CFrame.new(x, y, z)
		end
		w.player = { Character = character }
		local before = {}
		for _, d in Workspace:GetDescendants() do
			if d:IsA("BasePart") and d ~= root then
				before[d] = { d.CFrame, d.CanCollide, d.Transparency }
			end
		end

		-- a prompt that can be pressed here, hung on its attachment
		local prompts = {}
		local function prompt()
			local own = {}
			own.Triggered = {
				Connect = function(_, fn)
					own.press = fn
				end,
			}
			own.IsDescendantOf = function(_, root)
				return not own.gone and own.Parent ~= nil and own.Parent:IsDescendantOf(root)
			end
			own.Destroy = function()
				own.gone = true
			end
			table.insert(prompts, own)
			return own
		end
		w.prompts = function()
			local out, list = {}, {}
			for _, p in prompts do
				if not p.gone and p.Parent and p.Parent.Parent then
					local anchor = p.Parent.Parent
					local where = anchor.Parent
					local key = if anchor.Name == "EntranceGlass"
						then "entrance"
						else `{if anchor.Name == "Slab" then "front" else "balcony"} {string.sub(
							where.Parent.Parent.Name,
							-2
						)}`
					out[key] = p
					table.insert(list, key)
				end
			end
			table.sort(list)
			return table.concat(list, ", "), out
		end
		-- every built part as it was, and nothing added
		w.untouched = function()
			local count = 0
			for _, d in Workspace:GetDescendants() do
				if d:IsA("BasePart") and d ~= root then
					local b = before[d]
					if
						not b
						or (b[1].Position - d.CFrame.Position).Magnitude > 1e-3
						or b[2] ~= d.CanCollide
						or math.abs(b[3] - d.Transparency) > 1e-4
					then
						return `{d.Name} isn't as built`
					end
					count += 1
				elseif d:IsA("PathfindingModifier") then
					return `the trail still goes through {d.Parent.Name}`
				end
			end
			local all = 0
			for _ in before do
				all += 1
			end
			return if count == all then "as built" else "something is missing"
		end
		w.solid = function(name)
			for _, d in Workspace:GetDescendants() do
				if d.Name == name and d:IsA("BasePart") then
					return d.CanCollide
				end
			end
			return nil
		end

		local services = {
			Workspace = Workspace,
			Players = { LocalPlayer = w.player },
			CollectionService = {
				GetTagged = function()
					return homes
				end,
			},
			ReplicatedStorage = {
				Shared = {
					Util = { BalconyDoor = BalconyDoor },
					Config = {
						Homes = {
							open = function()
								return open
							end,
							get = function(id)
								return {
									name = "Condo " .. string.sub(id, -2),
									address = "Linden Court Apartments",
								}
							end,
						},
					},
				},
			},
		}
		local HomeController = {
			snapshot = function()
				local list = {}
				for _, id in w.owned do
					list[id] = {}
				end
				return { homes = list }
			end,
			onChanged = function(fn)
				w.changed = fn
			end,
		}
		local source, ends = fs.readFile("src/client/Controllers/HomeDoors.luau")
			:gsub("return HomeDoors%s*$", "HomeDoors.update = update\nreturn HomeDoors")
		assert(ends == 1, "HomeDoors's end")
		w.doors = luau.load(source, {
			debugName = "HomeDoors",
			injectGlobals = true,
			environment = {
				game = {
					GetService = function(_, name)
						return services[name]
					end,
				},
				script = { Parent = { HomeController = HomeController } },
				require = function(m)
					return m
				end,
				CFrame = CFrame,
				Vector3 = Vector3,
				Enum = rb.Enum,
				Instance = {
					new = function(class)
						return if class == "ProximityPrompt" then prompt() else Instance.new(class)
					end,
				},
			},
		})()
		return w
	end

	local A2 = "LindenApartmentsA2"

	test(
		"the owner's doors: a player with no condo gets none, and nothing runs while homes aren't for sale",
		function()
			local w = world(true)
			w.stand(-344, 3, -981)
			w.doors.update()
			eq(w.prompts(), "", "no prompt")
			eq(w.untouched(), "as built", "the map")
			local shut = world(false)
			shut.owned = { A2 }
			shut.doors.Start() -- (returns at once: with homes for sale it never would)
			shut.doors.setVisit(A2)
			eq(shut.prompts(), "", "switched off")
			eq(shut.untouched(), "as built", "switched off, the map")
		end
	)

	test("the owner's doors: the entrance, their own front door and balcony, and no neighbour's", function()
		local w = world(true)
		w.owned = { A2, "LindenCourt02" } -- (a townhome's doors get their own yes)
		w.stand(-344, 3, -981)
		w.doors.update()
		local list, p = w.prompts()
		eq(list, "balcony A2, entrance, front A2", "three doors")
		eq(
			p.entrance.ObjectText .. " / " .. p["front A2"].ObjectText,
			"Linden Court Apartments / Condo A2",
			"their names"
		)
		eq(p.entrance.ActionText, "Open", "Open")
		local through = {}
		for _, d in w.block:GetDescendants() do
			if d:IsA("PathfindingModifier") and d.PassThrough and d.Label == "Door" then
				table.insert(through, d.Parent.Name)
				eq(d:IsDescendantOf(w.homes[2]), false, "never through a neighbour's door")
			end
		end
		table.sort(through)
		eq(
			table.concat(through, ", "),
			"EntranceFrame, EntranceGlass, Hinge, PullHandle, Slab",
			"the trail goes in by the shut entrance and front door, never the balcony"
		)
		p.entrance.press()
		eq(p.entrance.ActionText, "Close", "then Close")
		eq(
			w.solid("EntranceGlass") or w.solid("EntranceFrame") or w.solid("PullHandle"),
			false,
			"the way in is clear"
		)
		p["front A2"].press()
		eq(w.homes[1].Shell["Door.Front"].Slab.CanCollide, false, "the front door lets them by")
		p["balcony A2"].press()
		eq(
			w.homes[1].Shell["Window.Living.2"]:FindFirstChild("HomeDoorPane") ~= nil,
			true,
			"the balcony's leaves"
		)
		w.doors.update()
		eq(p.entrance.ActionText, "Close", "still open at the next look")
		p.entrance.press()
		p["front A2"].press()
		p["balcony A2"].press()
		-- (the clear walls on the balcony's rail stay as long as the prompt does)
		eq(w.homes[1].Balcony:FindFirstChild("HomeDoorGuardFront") ~= nil, true, "the rail's clear walls")
		w.owned = {}
		w.doors.update()
		eq(w.prompts(), "", "all gone")
		eq(w.untouched(), "as built", "the map, afterwards")
	end)

	test("the owner's doors: a visit's are theirs until they're out, and never shut them in", function()
		local w = world(true)
		w.stand(-344, 3, -981)
		w.doors.setVisit(A2)
		local list, p = w.prompts()
		eq(list, "balcony A2, entrance, front A2", "from the moment they tap Visit")
		p.entrance.press()
		p["front A2"].press()
		w.stand(-370, 15.8, -1000) -- in the living room
		w.doors.setVisit(nil)
		eq(w.prompts(), "balcony A2, entrance, front A2", "over, but they're inside")
		eq(p["front A2"].ActionText, "Close", "and the door stays open")
		w.stand(-370, 15.8, -981) -- on the balcony
		w.doors.update()
		eq(w.prompts(), "balcony A2, entrance, front A2", "on the balcony too")
		w.stand(-350, 15.8, -1003.7) -- in the front doorway
		w.doors.update()
		eq(p["front A2"].ActionText, "Close", "not shut on them in the doorway")
		w.stand(-344, 15.8, -1003.7) -- out on the landing
		w.doors.update()
		eq(w.prompts(), "entrance", "the condo is shut again, the way out isn't")
		w.stand(-344, 4.2, -985.5) -- in the entrance
		w.doors.update()
		eq(w.prompts(), "entrance", "nor on them there")
		w.stand(-344, 4.2, -979)
		w.doors.update()
		eq(w.prompts(), "", "out: all shut")
		eq(w.untouched(), "as built", "the map, afterwards")
		w.stand(-344, 4.2, -986)
		w.doors.update()
		eq(w.prompts(), "", "and it doesn't come back")
	end)

	test("the owner's doors: from one visit to the next, and buying the one they're in", function()
		local w = world(true)
		w.stand(-370, 15.8, -1000)
		w.doors.setVisit(A2)
		w.doors.setVisit("LindenApartmentsA3") -- See another, from inside
		eq(w.prompts(), "balcony A2, balcony A3, entrance, front A2, front A3", "both, until they're out")
		w.stand(-344, 15.8, -1003.7)
		w.doors.update()
		eq(w.prompts(), "balcony A3, entrance, front A3", "then the next one's")
		w.stand(-330, 15.8, -1003.7)
		local _, p = w.prompts()
		p["front A3"].press()
		w.owned = { "LindenApartmentsA3" }
		w.doors.setVisit(nil)
		w.stand(100, 3, 100)
		w.doors.update()
		eq(w.prompts(), "balcony A3, entrance, front A3", "bought: theirs wherever they are")
		eq(p["front A3"].ActionText, "Close", "and as they left it")
	end)

	test("the owner's doors: a door that streams out and back gets its prompt again, shut", function()
		local w = world(true)
		w.owned = { A2 }
		w.stand(-344, 3, -981)
		w.doors.update()
		local _, p = w.prompts()
		p.entrance.press()
		local place = w.block.Parent
		w.block.Parent = nil
		w.doors.update()
		eq(w.prompts(), "", "gone with the building")
		w.block.Parent = place
		w.doors.update()
		local list, again = w.prompts()
		eq(list, "balcony A2, entrance, front A2", "back with it")
		eq(again.entrance.ActionText, "Open", "shut")
		w.owned = {}
		w.doors.update()
		eq(w.untouched(), "as built", "the map, afterwards")
	end)

	test("condo A2's twelve approved places, and where a player arrives, in every condo", function()
		local HomePlans = require("../src/shared/Config/HomePlans") :: any
		local approved = {} -- (Julie, 2027-01-01: the six marked before, and ideas 1, 2, 3, 4, 8 and 12)
		for _, room in HomePlans.PLANS.AP1.rooms do
			for _, list in { room.spots, room.decor } do
				for _, p in list do
					eq(
						p.proposed == true,
						room.id == "Balcony",
						`{room.id}.{p.id}: only the balcony's still wait`
					)
					approved[`{room.id}.{p.id}`] = true
				end
			end
		end
		for _, id in
			{
				"Living.Picture1",
				"Living.Picture2",
				"Living.Picture3",
				"Hall.Picture1",
				"Bedroom1.Picture1",
				"Bedroom1.Tabletop1",
				"Living.Rug",
				"Living.Armchair",
				"Living.Bookshelf",
				"Living.FloorLamp",
				"Bedroom1.Picture2",
				"Bathroom.Picture1",
			}
		do
			eq(approved[id], true, id)
		end
		-- on the map: the floor part's middle, its back (-z) to the block's back (docs/world/CONDO_BUYING_TO_OPEN.md)
		for id, at in { A2 = { -369.5, -360, -348.5 }, A3 = { -318.5, -328, -339.5 } } do
			local a = HomePlans.forHome("LindenApartments" .. id).arrive
			eq(at[1] + a.inside.x, at[2], id .. ": in the hall")
			eq(at[1] + a.outside.x, at[3], id .. ": on the landing")
			eq(math.abs(-1003.5 + a.inside.z - -1003.7) < 1e-6, true, id .. ": before the front door")
			eq(`{a.inside.faceX} {a.inside.faceZ}`, "0 1", id .. ": looking at the living room")
			eq(a.outside.faceX, if id == "A2" then -1 else 1, id .. ": looking at the door")
		end
	end)

	test(
		"the testers' look in A2 is off while homes are for sale, on the screen and on the server",
		function()
			for path, name in
				{
					["src/client/Controllers/HomeTestInside.luau"] = "HomeTestInside",
					["src/server/Services/HomeTestService.luau"] = "HomeTestService",
				}
			do
				local source = fs.readFile(path)
				local a = source:find(`function {name}.Start()`, 1, true)
				local _, b = source:find("\n\tend\n", a, true) -- Start's first check
				for _, on in { true, false } do
					local went = luau.load(
						`local {name}, went = \{}, false\n{source:sub(a, b)}\twent = true\nend\n{name}.Start()\nreturn went`,
						{
							environment = {
								Levels = { HOMES_FOR_SALE = on },
								draw = { showTest = true, endTest = true },
								game = { PlaceId = 1 },
								TEST_PLACE = 1,
							},
						}
					)()
					eq(went, not on, `{name}, for sale: {on}`)
				end
			end
		end
	)

	test("the testers' entry leaves the apartments alone while homes are for sale", function()
		local source = fs.readFile("src/client/Controllers/HomeTestEntry.luau")
		eq(
			source:find("if not ownersDoor(t) and not alive(t) then", 1, true) ~= nil,
			true,
			"asked for every door"
		)
		local a = source:find("local function ownersDoor", 1, true)
		local _, b = source:find("\nend\n", a, true)
		for _, on in { true, false } do
			local mine = luau.load(source:sub(a, b) .. "return ownersDoor", {
				environment = { Levels = { HOMES_FOR_SALE = on }, string = string },
			})()
			eq(mine({ block = "LindenCourtApartmentsA" }), on, "the entrance")
			eq(mine({ home = A2 }), on, "A2")
			eq(mine({ home = "LindenCourt01" }), false, "the townhome stays the testers'")
			eq(mine({ home = "WillowCrescent1" }), false, "and the house")
		end
	end)
end
