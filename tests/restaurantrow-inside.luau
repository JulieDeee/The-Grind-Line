--!nocheck
-- (World Development, 2027-01-01) Restaurant Row's insides (tools/westbridge-build/RestaurantRowInside.luau), built
-- outside Roblox on Gameplay's loader (tests/built-map) and checked against Interior Design's plan
-- (tools/westbridge-plan/restaurant-row-interiors.luau) and Gameplay's names for the wiping jobs
-- (docs/gameplay/RESTAURANT_ROW_NAMES.md, src/shared/Config/Floors.luau). The library's pieces are boxes at the size
-- they stand at (Lune can't scale a model). Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local BuiltMap = require("./built-map")
	local Floors = require("../src/shared/Config/Floors")
	local V, CF = roblox.Vector3, roblox.CFrame
	local FLOOR, DOOR_TOP = 0.8, 8.4
	local JOB = { coffee = "CoffeeInside", bakery = "BakeryInside", trattoria = "PiazzaInside", grill = "GrillInside" }

	-- Interior Design's plan, as Gameplay's test reads it
	local source = fs.readFile("tools/westbridge-plan/restaurant-row-interiors.luau")
	local cut = source:find("local function hit(a, b)", 1, true)
	local PLAN = luau.load(source:sub(1, cut - 1) .. "\nreturn PLACES\n", { injectGlobals = true })()
	-- each piece by the builder's key (a piece with no id: the id before it and "+")
	local byId, placeOf = {}, {}
	for _, p in PLAN do
		local prev
		for _, pc in p.pieces do
			local key = if pc.id ~= "" then pc.id else prev .. "+"
			if pc.id ~= "" then prev = pc.id end
			byId[key], placeOf[key] = pc, p.key
		end
	end

	-- the builder's own tables (its top level needs only its looks)
	local function builderTables()
		local env = {}
		for k, v in roblox do env[k] = v end
		env.script = { Parent = setmetatable({}, { __index = function(_, k) return k end }) }
		env.require = function() return { V = V.new, rgb = roblox.Color3.fromRGB } end
		local text = fs.readFile("tools/westbridge-build/RestaurantRowInside.luau")
		return luau.load(text, { debugName = "RestaurantRowInside", environment = env, injectGlobals = true })()
	end

	-- the library's pieces it takes: width, height, depth in their own frames, as they stand (or as the library keeps
	-- them, for a piece the builder scales down to fit a place: see below)
	local STANDS = {
		BarStoolCandidate = { 1.31, 2.5, 1.32 },
		EspressoMachineCandidate = { 1.55, 1.8, 2.24 },
		TCPosTerminal = { 0.8, 1.0, 0.7 },
		TCCoffeeBrewer = { 1.0, 1.8, 1.2 }, -- (as it stands, at its 0.75)
		CateringMiniFridge = { 1.8, 2.8, 1.7 },
		SawyerToilet = { 1.6, 2.7, 2.9 }, -- (Interior Design's 1.6 x 2.9, from the Academy's plan)
		SawyerVanity = { 2.9, 3.0, 2.1 }, -- (Interior Design's 2.9 x 2.1, as at the Travel Center)
		CateringCombi = { 2.8, 3.2, 2.2 },
		CateringRange = { 3.6, 3.2, 2.8 },
		CateringDeckOven = { 5.5, 5.5, 2.9 },
		CateringDisplay = { 4.4, 4.4, 2.4 },
		CateringMixer = { 2.0, 4.2, 2.2 },
		CateringDecorating = { 2.6, 1.2, 1.8 },
		CateringCake = { 1.0, 0.9, 1.0 },
		CateringCupcakes = { 0.8, 0.5, 0.7 },
		CateringMacarons = { 0.8, 0.5, 0.7 },
		CateringCakeSmall = { 0.8, 0.55, 0.7 },
		BakeryRollTray = { 1.6, 0.4, 0.75 },
		BakeryLoafRow = { 2.0, 0.7, 1.0 },
		BakeryBaguettes = { 2.0, 0.6, 1.0 },
		TablewareGoblet = { 0.3, 0.6, 0.3 },
		TablewareFlute = { 0.21, 0.72, 0.21 },
		TablewareFork = { 0.1, 0.02, 0.62 },
		TablewareKnife = { 0.1, 0.02, 0.68 },
		TablewareSpoon = { 0.12, 0.03, 0.55 },
		HousePlant = { 0.54, 0.65, 0.54 }, -- (the herbs on the trattoria's pass, at 0.65 of its 2.65)
		-- the trattoria's dry store: the library's rows of tins and jars at 0.55 high
		GroceryTinRow = { 0.93, 0.55, 0.75 },
		GroceryJarRow = { 0.78, 0.55, 0.56 },
		-- the bakery's window boxes (the Shell's): the light phlox and catmint at 0.6 of their bed heights
		ParkPhloxLow = { 1.17, 1.08, 1.15 },
		ParkCatmintLow = { 1.16, 0.9, 1.16 },
		-- Piazza Kitchen's oven, Julie's A (APPROVALS_2027-01-01 item 12), at its own size
		PizzaOvenSmoothPartsCandidate = { 6.0, 7.5, 6.15 },
	}

	local workspace, builder = BuiltMap.restaurantRow()
	local library = workspace.Parent:GetService("ServerStorage").GrindLineAssets
	for name, s in STANDS do
		local model = roblox.Instance.new("Model")
		model.Name = name
		local part = roblox.Instance.new("Part")
		part.Name = name
		part.Size = V.new(s[1], s[2], s[3])
		part.CFrame = CF.new(0, s[2] / 2, 0)
		part.Parent = model
		model.Parent = library
	end
	-- (the oven's flue is Metal in the library, as it was made: the builder paints it)
	do
		local flue = roblox.Instance.new("Part")
		flue.Name, flue.Material = "Flue", roblox.Enum.Material.Metal
		flue.Size, flue.CFrame = V.new(1.3, 0.6, 0.6), CF.new(0, 6.7, -1.2)
		flue.Parent = library.PizzaOvenSmoothPartsCandidate
	end
	-- (the Shell again, with the window boxes' flowers in the library now)
	local shelled, shellLine = pcall(builder.build, "Shell")
	local built, line = pcall(builder.build, "Inside")
	local row = workspace.Westbridge.RestaurantRow
	-- Lune can't scale a model (the loader's ScaleTo does nothing), so a piece the builder's note says it scaled down
	-- to fit its place is scaled here as Studio scales it, about its pivot (its base's middle)
	local shrunk = 0
	for kind, id, k in ((built and line:match("scaled down to fit: ([^|;]+)")) or ""):gmatch("(%w+) %(([%w+]*)%) x([%d.]+)") do
		for _, d in row:GetDescendants() do
			if d:IsA("Model") and d.Name == kind and d:GetAttribute("PlanId") == id then
				local pivot = d:GetPivot()
				for _, p in d:GetDescendants() do
					if p:IsA("BasePart") then
						local rel = pivot:ToObjectSpace(p.CFrame)
						p.Size = p.Size * tonumber(k)
						p.CFrame = pivot * (rel.Rotation + rel.Position * tonumber(k))
					end
				end
				shrunk += 1
			end
		end
	end

	-- boxes, square to the world
	local function extent(cf, size)
		local h, r, u, l = size / 2, cf.RightVector, cf.UpVector, cf.LookVector
		return V.new(
			math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z,
			math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z,
			math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z
		)
	end
	local function boxOf(item)
		local lo, hi = V.one * math.huge, V.one * -math.huge
		local parts = if item:IsA("BasePart") then { item } else item:GetDescendants()
		for _, p in parts do
			if p:IsA("BasePart") then
				local e = extent(p.CFrame, p.Size)
				lo, hi = lo:Min(p.CFrame.Position - e), hi:Max(p.CFrame.Position + e)
			end
		end
		return if lo.X == math.huge then nil else lo, hi
	end
	local function within(lo, hi, r, by)
		return lo.X >= r[1] - by and hi.X <= r[3] + by and lo.Z >= r[2] - by and hi.Z <= r[4] + by
	end
	-- whether a part's plan meets r (touching isn't meeting)
	local function meets(lo, hi, r)
		return lo.X < r[3] - 1e-3 and hi.X > r[1] + 1e-3 and lo.Z < r[4] - 1e-3 and hi.Z > r[2] + 1e-3
	end
	local function insideOf(key)
		for _, p in builder.PLACES do
			if p.key == key then return row[p.model]:FindFirstChild("Inside"), row[p.model], p end
		end
	end
	local function inDoor(part)
		local a = part.Parent
		while a and not a:IsA("Workspace") do
			if a.Name == "Door" and a:HasTag("Door") then return true end
			a = a.Parent
		end
		return false
	end

	test("Restaurant Row's insides: they build, in each of the four places", function()
		assert(built, tostring(line))
		for _, p in PLAN do
			local m = insideOf(p.key)
			assert(m, p.name .. " has no Inside")
			for _, part in { "Walls", "Floors", "Guests", "Front", "Kitchen", "Washroom" } do
				assert(m:FindFirstChild(part), `{p.name}'s Inside has no {part}`)
			end
		end
		assert(not line:find("NOT IN THE LIBRARY", 1, true), line)
		-- (every piece the note says was scaled down is found, and scaled here as in Studio)
		local listed = 0
		for _ in (line:match("scaled down to fit: ([^|;]+)") or ""):gmatch("(%w+) %(([%w+]*)%) x([%d.]+)") do listed += 1 end
		eq(shrunk, listed, "the pieces scaled down to fit, found and scaled: " .. line)
	end)

	test("Restaurant Row's insides: the builder's places and walls are Interior Design's plan", function()
		local T = builderTables()
		for key, pc in byId do
			local at = T.AT[key]
			assert(at, key .. " has no place in the builder")
			for i = 1, 4 do eq(at[i], pc.r[i], `{key}'s place ({i})`) end
		end
		for key in T.AT do assert(byId[key], key .. " isn't in the plan") end
		for _, p in PLAN do
			local walls = T.WALLS[p.key]
			eq(#walls, #p.walls, p.name .. "'s inside walls")
			for i, w in p.walls do
				for j = 1, 4 do eq(walls[i][j], w[j], `{p.name}'s wall {i} ({j})`) end
			end
		end
	end)

	test("Restaurant Row's insides: every piece of the plan is there, in its place", function()
		local found = {}
		for _, p in PLAN do
			for _, d in insideOf(p.key):GetDescendants() do
				local id = d:GetAttribute("PlanId")
				if id then
					assert(byId[id], `{d:GetFullName()}'s PlanId {id} isn't in the plan`)
					eq(placeOf[id], p.key, `{id}'s place`)
					found[id] = true
					local pc = byId[id]
					local r = pc.r
					local lo, hi = boxOf(d)
					-- (the plan's markers for the chairs and the place settings are points: those are placed by their tables)
					if lo and r[3] - r[1] > 0.2 then
						local guest = d.Parent and d.Parent.Name == "Guests"
						assert(within(lo, hi, r, if guest then 1e-3 else 0.15),
							string.format("%s (%s) runs out of its place: %.2f,%.2f to %.2f,%.2f in %s,%s to %s,%s", id, d.Name, lo.X, lo.Z, hi.X, hi.Z, r[1], r[2], r[3], r[4]))
					end
				end
			end
		end
		for key in byId do
			if key ~= "P9" then assert(found[key], key .. " (" .. byId[key].name .. ") isn't built") end
		end
	end)

	test("Restaurant Row's insides: what's wiped is in Guests, by Gameplay's names, each as high as planned", function()
		local WANT = {
			coffee = { Table = 3, Chair = 14, Counter = 1 },
			bakery = { Display = 2, Counter = 2 },
			trattoria = { Counter = 2, Chair = 12, Stool = 8 },
			grill = { Table = 4, Bar = 1, Counter = 1, Stool = 18 },
		}
		for _, p in PLAN do
			local names = Floors.BY_JOB[JOB[p.key]].fixtures.names
			local g = insideOf(p.key).Guests
			local n = {}
			for _, c in g:GetChildren() do
				assert(names[c.Name], `{p.name}: Guests.{c.Name} isn't a name Gameplay's job finds`)
				n[c.Name] = (n[c.Name] or 0) + 1
				local id = c:GetAttribute("PlanId")
				assert(id, `{p.name}: Guests.{c.Name} has no PlanId`)
				local pc = byId[id]
				if pc.high and c.Name ~= "Chair" and c.Name ~= "Stool" then
					local _, hi = boxOf(c)
					assert(math.abs(hi.Y - (FLOOR + pc.high)) < 1e-3, string.format("%s %s's top: %.3f, not %.3f", p.name, id, hi.Y, FLOOR + pc.high))
				end
				for _, d in c:GetDescendants() do
					assert(not (d:IsA("Model") and names[d.Name]), `{p.name}: {c.Name} holds another {d.Name}`)
				end
				if c.Name == "Chair" or c.Name == "Stool" then
					for _, d in c:GetDescendants() do
						if d:IsA("BasePart") then assert(not d.CanCollide, `{p.name}: {id}'s {c.Name} isn't walk-through ({d.Name})`) end
					end
				end
			end
			for name, count in WANT[p.key] do eq(n[name] or 0, count, `{p.name}'s {name}s`) end
			for name in n do assert(WANT[p.key][name], `{p.name}: an unplanned {name}`) end
		end
	end)

	test("Restaurant Row's insides: nothing solid within 5 over a seat or a table", function()
		for _, p in PLAN do
			local m, place = insideOf(p.key)
			local solid = {}
			for _, d in place:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide then table.insert(solid, d) end
			end
			for _, c in m.Guests:GetChildren() do
				if c.Name == "Table" or c.Name == "Chair" or c.Name == "Stool" then
					local lo, hi = boxOf(c)
					local r = { lo.X, lo.Z, hi.X, hi.Z }
					for _, d in solid do
						if not d:IsDescendantOf(c) then
							local a, b = boxOf(d)
							if a.Y >= hi.Y - 1e-3 and a.Y < hi.Y + 5 and meets(a, b, r) then
								error(string.format("%s: %s over %s's %s, %.2f up", p.name, d:GetFullName(), c:GetAttribute("PlanId"), c.Name, a.Y - hi.Y))
							end
						end
					end
				end
			end
		end
	end)

	test("Restaurant Row's insides: the doors' clear areas are clear", function()
		for _, p in PLAN do
			local m = insideOf(p.key)
			local areas = { { "the front door", p.front.clear }, { "the back door", p.back.clear } }
			for _, c in p.clears do table.insert(areas, c) end
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide and not inDoor(d) then
					local lo, hi = boxOf(d)
					if lo.Y < DOOR_TOP - 1e-3 and hi.Y > FLOOR + 0.05 then -- (the floors' tiles aren't in the way)
						for _, a in areas do
							assert(not meets(lo, hi, a[2]), `{p.name}: {d:GetFullName()} stands in {a[1]}'s clear area`)
						end
					end
				end
			end
		end
	end)

	test("Restaurant Row's insides: the wiping jobs' free ends and Meals Out's end of the pass stay bare", function()
		local BARE = {
			bakery = { { "the west window display's end by the door", { 83.5, -904, 86.0, -902.5 }, FLOOR + 2.6 }, { "the east window display's end by the door", { 94.0, -904, 96.5, -902.5 }, FLOOR + 2.6 } },
			trattoria = { { "Meals Out's end of the pass", { 112.5, -886.0, 115.0, -883.5 }, FLOOR + 3.6 } },
		}
		for key, list in BARE do
			local m = insideOf(key)
			for _, b in list do
				for _, d in m:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 0.99 then
						local lo, hi = boxOf(d)
						if hi.Y > b[3] + 1e-3 and lo.Y < b[3] + 4 and meets(lo, hi, b[2]) then
							error(`{key}: {d:GetFullName()} stands on {b[1]}`)
						end
					end
				end
			end
		end
	end)

	test("Restaurant Row's insides: lights within the plan and casting no shadows; parts under 2,000 a place", function()
		for _, p in PLAN do
			local m, place = insideOf(p.key)
			local planned = 0
			for _, l in p.lights do planned += l[2] end
			local lights, all, parts = 0, 0, 0
			for _, d in m:GetDescendants() do
				if d:IsA("Light") then
					lights += 1
					assert(not d.Shadows, `{p.name}: {d.Parent:GetFullName()}'s light casts shadows`)
				end
			end
			for _, d in place:GetDescendants() do
				if d:IsA("Light") then all += 1 end
				if d:IsA("BasePart") then parts += 1 end
			end
			assert(lights <= planned, `{p.name}: {lights} lights inside, the plan's {planned}`)
			assert(all <= 16, `{p.name}: {all} lights in all`)
			-- (the library's pieces are one box each here; their meshes in Studio are a few parts more)
			assert(parts < 1800, `{p.name}: {parts} parts`)
		end
	end)

	test("Restaurant Row's insides: no Metal or Fabric, and no glass the window job would wash", function()
		local BANNED = { Metal = true, CorrodedMetal = true, DiamondPlate = true, Foil = true, Fabric = true }
		for _, p in PLAN do
			for _, d in insideOf(p.key):GetDescendants() do
				if d:IsA("BasePart") then
					assert(not BANNED[d.Material.Name], `{p.name}: {d:GetFullName()} is {d.Material.Name}`)
					assert(d.Name ~= "Glass" and d.Name ~= "TransomGlass", `{p.name}: {d:GetFullName()} is named for the window job`)
				end
			end
		end
	end)

	test("Restaurant Row's insides: the washroom doors work and swing out; the climbing guards are unseen", function()
		for _, p in PLAN do
			local m = insideOf(p.key)
			local doors = 0
			for _, d in m:GetDescendants() do
				if d:IsA("Model") and d.Name == "Door" and d:HasTag("Door") then
					doors += 1
					assert(d:FindFirstChild("Hinge") and d:FindFirstChild("Slab"), `{p.name}: a door without its Hinge and Slab`)
					eq(d:GetAttribute("OpenAngle"), 95, `{p.name}'s washroom door's swing (out, to the north)`)
					-- it swings toward -z: its slab runs east from its hinge, in a wall along x with the washroom south
					assert(d.Slab.CFrame.Position.X > d.Hinge.CFrame.Position.X and d.Slab.Size.X > d.Slab.Size.Z, `{p.name}: the door's slab doesn't run east from its hinge`)
				elseif d:IsA("BasePart") and (d.Name == "ClimbGuard" or d.Name:sub(1, 4) == "Over") then
					eq(d.Transparency, 1, d:GetFullName() .. "'s look")
					assert(d.CanCollide and not d.CanQuery and not d.CanTouch, d:GetFullName() .. " isn't an unseen guard")
				end
			end
			eq(doors, 1, p.name .. "'s working doors")
		end
	end)

	-- (Julie's A, APPROVALS_2027-01-01 item 12)
	test("Restaurant Row's insides: the pizza oven stands in its place, its mouth to the room, guarded, lit", function()
		local k = insideOf("trattoria").Kitchen
		assert(not k:FindFirstChild("PiecePlace"), "the oven's empty place is still there")
		local oven = k:FindFirstChild("PizzaOven")
		assert(oven, "no oven")
		eq(oven:GetAttribute("PlanId"), "P16", "the oven's place")
		assert(oven:GetPivot().LookVector.Z < -0.99, "the oven's mouth doesn't face the room")
		local lo, hi = V.one * math.huge, V.one * -math.huge -- (what's seen: its guard runs to the ceiling)
		for _, d in oven:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				local a, b = boxOf(d)
				lo, hi = lo:Min(a), hi:Max(b)
			end
		end
		assert(hi.Z <= -873 + 0.1, string.format("the oven stands into the back wall: %.2f", hi.Z))
		-- (its place 6.15 deep, -879.15 to -873, Interior Design's dc2ca6c6: its back on the back wall)
		assert(lo.Z >= -879.15 - 1e-3 and hi.Z >= -873 - 1e-3 and math.abs(hi.Y - (FLOOR + 7.5)) < 0.01, string.format("the oven's size: %.2f, %.2f", lo.Z, hi.Y))
		local lights, guarded = 0, false
		for _, d in oven:GetDescendants() do
			if d:IsA("Light") then lights += 1 end
			if d.Name == "ClimbGuard" then
				guarded = true
				local glo, ghi = boxOf(d)
				assert(glo.Y <= FLOOR + 3.36 and ghi.Y >= 12 - 1e-3, "the guard doesn't run from the hearth to the ceiling")
			end
		end
		eq(lights, 1, "the light in the oven's mouth")
		assert(guarded, "nothing stops a player climbing the oven")
	end)

	-- (Executive Development, 2027-01-01: real flowers, light on triangles, in place of the balls)
	test("Restaurant Row: the bakery's window boxes hold the light phlox and catmint, walk-through", function()
		assert(shelled, tostring(shellLine))
		local _, model = insideOf("bakery")
		local shell = model.Shell
		local boxes, clumps = {}, {}
		for _, d in shell:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "WindowBox" then table.insert(boxes, d) end
			assert(d.Name ~= "Flowers", "a ball of flowers is still there: " .. d:GetFullName())
			if d:IsA("Model") and (d.Name == "ParkPhloxLow" or d.Name == "ParkCatmintLow") then table.insert(clumps, d) end
		end
		eq(#boxes, 4, "the window boxes")
		eq(#clumps, 12, "the clumps (three a box)")
		local phlox = 0
		for _, c in clumps do
			if c.Name == "ParkPhloxLow" then phlox += 1 end
			for _, p in c:GetDescendants() do
				if p:IsA("BasePart") then
					assert(not p.CanCollide and not p.CanTouch, p:GetFullName() .. " isn't walk-through")
					assert(p:HasTag("FarPlant"), p:GetFullName() .. " isn't tagged FarPlant")
				end
			end
			-- in its box, on its top, spilling a little over its front, clear of the window's frame (0.32 in)
			local part = c:FindFirstChildWhichIsA("BasePart")
			local at, size = part.CFrame.Position, part.Size
			local reach = math.max(size.X, size.Z) / 2 -- (a round clump)
			local home
			for _, b in boxes do
				local lo, hi = boxOf(b)
				if at.X > lo.X and at.X < hi.X then home = { lo, hi } end
			end
			assert(home, c:GetFullName() .. " isn't over a box")
			local lo, hi = home[1], home[2]
			assert(at.X - reach >= lo.X - 1e-3 and at.X + reach <= hi.X + 1e-3, c:GetFullName() .. " runs past its box's ends")
			assert(math.abs(at.Y - size.Y / 2 - hi.Y) <= 0.05, c:GetFullName() .. " isn't on its box's top")
			assert(at.Z > lo.Z and at.Z < hi.Z, c:GetFullName() .. "'s middle isn't over its box")
			assert(at.Z + reach < hi.Z + 0.32, c:GetFullName() .. " reaches the window's frame")
			assert(at.Z - reach - lo.Z <= 0, c:GetFullName() .. " doesn't come to its box's front")
		end
		eq(phlox, 4, "the phlox (one in the middle of each box)")
	end)
end
