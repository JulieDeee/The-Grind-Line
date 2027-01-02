--!nocheck
-- (World Development, 2027-01-02) Site 18, First Westbridge Bank and Doggie Daycare
-- (tools/westbridge-build/BankAndDaycare.luau), built outside Roblox on a copy of Gameplay's loader (tests/built-map)
-- in a small world holding what the builder meets on site 18: the greybox's site, Commerce Way's south walk and its
-- lamps, the boulevard's street trees. Checked against the drawing (picture 49, tools/westbridge-plan/downtown-sites.luau),
-- Transportation & Logistics' plan A (docs/world/BANK_AND_DAYCARE_VANS.md) and Interior Design's plan of the insides
-- (tools/westbridge-plan/bank-daycare-interiors.luau). The library's pieces are boxes at the size they stand at (Lune
-- can't scale a model). Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local BuiltMap = require("./built-map")
	local V, CF, Instance = roblox.Vector3, roblox.CFrame, roblox.Instance
	local GREYBOX = "18 Shops and the bank branch"

	-- Gameplay's engine methods (GetPivot, PivotTo, GetBoundingBox, ScaleTo...) are implemented once for the whole run,
	-- by built-map; if no test has had it do so yet, Restaurant Row's build does (a second implementation would fail)
	if not pcall(function() return Instance.new("Model"):GetPivot() end) then
		BuiltMap.restaurantRow()
	end

	-- built-map's loader: the builder's modules as the kit clone has them in Studio
	local BUILD, KIT = "tools/westbridge-build/", "src/kit/"
	local function loader(game)
		local env = {
			game = game,
			workspace = game:GetService("Workspace"),
			task = { wait = function() end },
			print = function() end,
			warn = function() end,
			OverlapParams = { new = function() return {} end },
			RaycastParams = { new = function() return {} end },
			Random = {
				new = function(seed)
					local r = { s = (seed or 1) % 2147483646 + 1 }
					function r:NextNumber(a, b)
						self.s = self.s * 48271 % 2147483647
						local u = self.s / 2147483647
						return if a then a + (b - a) * u else u
					end
					function r:NextInteger(a, b)
						return a + math.floor(self:NextNumber() * (b - a + 1))
					end
					return r
				end,
			},
		}
		for key, value in roblox do env[key] = env[key] or value end
		-- (as Roblox's: WB.setAside makes its folders with Instance.new(class, parent); Lune's takes no parent)
		env.Instance = {
			new = function(class, parent)
				local made = Instance.new(class)
				if parent then made.Parent = parent end
				return made
			end,
		}
		local loaded = { SignDistance = { apply = function() end } }
		local function need(module)
			if not loaded[module] then
				local file = `{BUILD}{module}.luau`
				local here = table.clone(env)
				here.script = { Name = module, Parent = setmetatable({}, { __index = function(_, other) return { module = other } end }) }
				here.require = function(at) return need(at.module) end
				local source = fs.readFile(if fs.isFile(file) then file else `{KIT}{module}.luau`)
				loaded[module] = luau.load(source, { debugName = module, environment = here, injectGlobals = true })()
			end
			return loaded[module]
		end
		return need
	end

	-- a turned box's reach along the world's axes (built-map's)
	local function extent(cf, size)
		local h, r, u, l = size / 2, cf.RightVector, cf.UpVector, cf.LookVector
		return V.new(
			math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(l.X) * h.Z,
			math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(l.Y) * h.Z,
			math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(l.Z) * h.Z
		)
	end
	local function boundsOf(p)
		local e = extent(p.CFrame, p.Size)
		return p.CFrame.Position - e, p.CFrame.Position + e
	end
	-- Roblox's box query, for the builder's `BD.overlap`: every part whose bounds meet the box, less the excluded
	local function query(ws)
		return function(cf, size, params)
			local lo, hi = cf.Position - size / 2, cf.Position + size / 2
			local skip = params and params.FilterDescendantsInstances or {}
			local out = {}
			for _, p in ws:GetDescendants() do
				if p:IsA("BasePart") then
					local a, b = boundsOf(p)
					if a.X < hi.X and b.X > lo.X and a.Y < hi.Y and b.Y > lo.Y and a.Z < hi.Z and b.Z > lo.Z then
						local out_ = false
						for _, s in skip do
							if p == s or p:IsDescendantOf(s) then
								out_ = true
								break
							end
						end
						if not out_ then table.insert(out, p) end
					end
				end
			end
			return out
		end
	end
	-- what collides in a world box (x0, y0, z0)..(x1, y1, z1)
	local function solidIn(ws, x0, y0, z0, x1, y1, z1, allowed)
		local hits = {}
		for _, p in query(ws)(CF.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), V.new(x1 - x0, y1 - y0, z1 - z0)) do
			if p.CanCollide and not (allowed and allowed(p)) then table.insert(hits, p:GetFullName()) end
		end
		return hits
	end

	-- The small world ----------------------------------------------------------------------------------------------
	local function model(parent, name)
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = parent
		return m
	end
	local function folder(parent, name)
		local f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
		return f
	end
	local function part(parent, name, x0, y0, z0, x1, y1, z1, props)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = V.new(x1 - x0, y1 - y0, z1 - z0)
		p.CFrame = CF.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
		for k, v in props or {} do p[k] = v end
		p.Parent = parent
		return p
	end
	local function lamp(parent, x, z)
		local m = model(parent, "StreetLamp")
		part(m, "Post", x - 0.4, 0.8, z - 0.4, x + 0.4, 13.8, z + 0.4)
		m.WorldPivot = CF.new(x, 0.8, z)
		return m
	end
	local function tree(parent, kind, x, z)
		local m = model(parent, kind)
		part(m, "Trunk", x - 0.6, 0, z - 0.6, x + 0.6, 9, z + 0.6, { CanCollide = false })
		part(m, "Crown", x - 6, 8, z - 6, x + 6, 18, z + 6, { CanCollide = false })
		local t = part(m, "TrunkCollider", x - 4, 2.8, z - 1.2, x + 4, 5.2, z + 1.2, { Shape = roblox.Enum.PartType.Cylinder, Transparency = 1 })
		t.CFrame = CF.new(x, 4, z) * CF.Angles(0, 0, math.rad(90))
		m.WorldPivot = CF.new(x, 0, z)
		return m
	end
	-- the library's pieces: a box each, at the size it stands at
	local STANDS = {
		{ "StreetLamp", 0.8, 13, 0.8 }, { "Bench", 4.4, 2.6, 1.8 }, { "Boxwood", 2.4, 2.4, 2.4 },
		{ "ParkAlyssum", 0.9, 0.8, 0.9 }, { "ParkCatmint", 1.2, 1.5, 1.2 }, { "ParkPhlox", 1.2, 1.8, 1.2 },
		{ "CashMachineCandidate", 2.60, 3.63, 2.25 }, { "AgilityTunnelCandidate", 3.26, 2.40, 7.42 },
		{ "ParkDogBagStation", 1.4, 4.6, 1.4 }, { "TradeFaucet", 1.0, 0.6, 0.2 },
	}
	local function world()
		local game = Instance.new("DataModel")
		local ws, ss = game:GetService("Workspace"), game:GetService("ServerStorage")
		local lib = folder(ss, "GrindLineAssets")
		for _, s in STANDS do
			local m = model(lib, s[1])
			part(m, s[1], -s[2] / 2, 0, -s[4] / 2, s[2] / 2, s[3], s[4] / 2)
		end
		local site = folder(folder(folder(ws, "WestbridgeGreybox"), "Sites"), GREYBOX)
		local vol = part(site, "Volume", -190, 0, -752, -45, 22, -695, { Transparency = 0.5 })
		Instance.new("SurfaceGui").Parent = vol
		part(site, "Roof", -190, 22, -752, -45, 23, -695)
		local wb = model(ws, "Westbridge")
		local cp = model(wb, "CommercePark")
		part(model(cp, "Walks"), "Sidewalk", -205, 0, -754, -30, 0.8, -749, { Material = roblox.Enum.Material.Concrete })
		local lamps = model(model(cp, "Streetscape"), "Lamps")
		for _, x in { -212, -132, -52 } do lamp(lamps, x, -753.3) end
		local trees = model(model(wb, "Entrance"), "StreetTrees")
		tree(trees, "StoreMaple", -37, -735)
		tree(trees, "StoreOak", -37, -705)
		return game, ws, ss
	end
	local function builder(game, ws)
		local BD = loader(game)("BankAndDaycare")
		BD.overlap = query(ws)
		return BD
	end
	local function partsOutside(ws, root)
		local n = 0
		for _, d in ws:GetDescendants() do
			if d:IsA("BasePart") and not (root and d:IsDescendantOf(root)) then n += 1 end
		end
		return n
	end
	local function partsOf(line, name)
		return tonumber(line:match(name .. ": [^|]-%((%d+) parts%)"))
	end

	-- one build for the checks below
	local game, ws, ss = world()
	local before = partsOutside(ws) -- (everything)
	local BD = builder(game, ws)
	local line = BD.build("All")
	local root = ws.Westbridge:FindFirstChild("BankAndDaycare")
	local bank = root and root:FindFirstChild("FirstWestbridgeBank")
	local care = root and root:FindFirstChild("DoggieDaycare")
	local kept = ss:FindFirstChild("GreyboxReplaced") and ss.GreyboxReplaced:FindFirstChild("BankAndDaycare")

	test("Site 18: every section builds, nothing in its way, nothing missing from the library", function()
		assert(bank and care, "no bank or daycare: " .. line)
		for _, s in { "Shell", "Site", "CarPark", "Yard" } do
			assert((partsOf(line, s) or 0) > 0, s .. " wasn't built: " .. line)
		end
		assert(not line:find("NOT", 1, true), line)
		assert(not line:find("wasn't found", 1, true), line)
		assert(line:find("2 of Commerce Way's lamps moved", 1, true), line)
		assert(line:find("1 sidewalk piece cut", 1, true), line)
		assert(line:find("the corner (1 tree pit)", 1, true), line)
		assert(line:find("the path to the Loop", 1, true), line)
	end)

	test("Site 18: the greybox's site, the two lamps and the walk where the drive crosses are set aside, not deleted", function()
		local site = ws.WestbridgeGreybox.Sites[GREYBOX]
		eq(#site:GetChildren(), 0, "pieces left in the greybox's site 18")
		assert(kept, "nothing set aside")
		local names = {}
		for _, c in kept:GetChildren() do
			names[c.Name] = (names[c.Name] or 0) + 1
			local from = c:GetAttribute("BD_From")
			assert(from and #from <= 50, c.Name .. "'s BD_From: " .. tostring(from))
			local link = c:FindFirstChild("BD_FromParent")
			assert(link and link.Value, c.Name .. " has no link to its old parent")
		end
		eq(names.Volume, 1, "the greybox's volume")
		eq(names.Roof, 1, "the greybox's roof")
		eq(names.StreetLamp, 2, "Commerce Way's lamps")
		eq(names.Sidewalk, 1, "Commerce Way's walk")
		-- the third lamp stays; the walk's pieces outside the sloped kerb stand in its place
		eq(#ws.Westbridge.CommercePark.Streetscape.Lamps:GetChildren(), 1, "lamps left on Commerce Way's south walk")
		local area = 0
		for _, p in ws.Westbridge.CommercePark.Walks:GetChildren() do
			assert(p:GetAttribute("BD_Cut"), p.Name .. " isn't one of the cut pieces")
			area += p.Size.X * p.Size.Z
		end
		assert(math.abs(area - (175 * 5 - 24 * 2)) < 0.01, string.format("the walk's pieces cover %.2f", area))
		-- nothing else in the world was touched
		eq(partsOutside(ws, root), before - 2 - 2 - 1 + 3, "parts outside the site (less what was set aside, plus the 3 cut pieces)")
	end)

	test("Site 18: the bank's arched windows: the panes below Gameplay's bar are washed, the arch above is its own", function()
		local glass, washed, arches = 0, 0, 0
		for _, d in bank:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "Glass" then
				glass += 1
				local lo, hi = boundsOf(d)
				if hi.Y <= 12.01 then
					washed += 1
					assert(math.abs(hi.Y - 11.45) < 0.01 and math.abs(lo.Y - 4.9) < 0.01, "a lower pane at " .. lo.Y .. " to " .. hi.Y)
				elseif d.Parent.Name == "Window" then
					arches += 1
					assert(math.abs(lo.Y - 11.85) < 0.01, "an arch pane starts at " .. lo.Y)
				end
			end
		end
		eq(washed, 8, "lower panes (two in each of the four windows)")
		eq(arches, 4, "arch panes")
		eq(glass, 13, "Glass in the bank (with the doors' fanlight)")
		local bars = 0
		for _, d in bank:GetDescendants() do
			if d.Name == "Bar" and d.Parent.Name == "Window" then
				bars += 1
				local lo, hi = boundsOf(d)
				assert(lo.Y <= 11.6 and hi.Y >= 11.6, "a window's bar isn't at 11.6")
			end
		end
		eq(bars, 4, "the windows' bronze bars")
		local daycare = 0
		for _, d in care:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "Glass" then
				local _, hi = boundsOf(d)
				assert(hi.Y <= 12.01, "a daycare pane's top is over 12")
				daycare += 1
			end
		end
		eq(daycare, 4, "Glass in the daycare (two windows, two transom lights)")
	end)

	test("Site 18: every door is open at Interior Design's spans and walk-through", function()
		local doors = {
			{ "the bank's front doors", -73.4, 1.7, -742, -65.6, 11.8, -741 },
			{ "the courier's door", -94.2, 1.7, -705.7, -93, 8.7, -703.3 },
			{ "the daycare's front door", -149.3, 0.9, -743, -144.7, 6.9, -741 },
			{ "the daycare's staff door", -141, 0.9, -726.7, -140, 8.1, -723.3 },
			{ "the daycare's yard door", -182.7, 0.9, -719, -177.3, 6.9, -718 },
		}
		for _, d in doors do
			local hits = solidIn(ws, d[2], d[3], d[4], d[5], d[6], d[7])
			assert(#hits == 0, d[1] .. " is blocked by " .. table.concat(hits, ", "))
		end
		local widths = {}
		for _, d in root:GetDescendants() do
			if d:IsA("Model") and d:GetAttribute("Width") and d.Name ~= "Gate" and not d.Name:find("Gate") then
				table.insert(widths, string.format("%s %.1f", d.Name, d:GetAttribute("Width")))
			end
		end
		table.sort(widths)
		eq(table.concat(widths, ", "), "CourierDoor 3.0, Door 5.2, Door 8.4, StaffDoor 4.0, YardDoor 6.0", "the doors' widths")
		-- the step up to the bank: the walk (0.8), the porch's step, its landing at the hall's floor (1.6)
		local porch = bank.Shell:FindFirstChild("Porch")
		local lo, hi = boundsOf(porch.Landing)
		assert(math.abs(hi.Y - 1.6) < 0.01 and math.abs(lo.Y - 0.8) < 0.01, "the porch's landing")
		local _, stepTop = boundsOf(porch.Step)
		assert(math.abs(stepTop.Y - 1.2) < 0.01, "the porch's step")
	end)

	test("Site 18: the walls stand outside Interior Design's inside faces; the cash machine's back in its cupboard", function()
		local function cash(p) return p:IsDescendantOf(bank.Shell.CashMachine) end
		local hits = solidIn(ws, -92.99, 1.61, -740.99, -46.01, 21.99, -703.01, cash)
		assert(#hits == 0, "in the bank's hall: " .. table.concat(hits, ", "))
		hits = solidIn(ws, -184.99, 0.81, -740.99, -141.01, 11.99, -719.01)
		assert(#hits == 0, "in the daycare: " .. table.concat(hits, ", "))
		local unit = bank.Shell.CashMachine:FindFirstChild("CashMachineUnit")
		assert(unit, "no cash machine")
		local box, size = unit:GetBoundingBox()
		local x0, x1 = box.Position.X - size.Z / 2, box.Position.X + size.Z / 2
		assert(math.abs(x1 - (-44.65)) < 0.01, string.format("its front at %.2f", x1))
		assert(x0 > -48.5 and box.Position.Z - size.X / 2 > -741 and box.Position.Z + size.X / 2 < -735.25, "its back isn't in Interior Design's cupboard (B11)")
		assert(math.abs(box.Position.Y - size.Y / 2 - 0.8) < 0.01, "it doesn't stand on the walk")
		-- the floors: the hall up at the porch's 1.6, the daycare at the walk's 0.8
		local _, bankFloor = boundsOf(bank.Shell.Floor)
		local _, careFloor = boundsOf(care.Shell.Floor)
		assert(math.abs(bankFloor.Y - 1.6) < 1e-3, "the hall's floor at " .. bankFloor.Y)
		assert(math.abs(careFloor.Y - 0.8) < 1e-3, "the daycare's floor at " .. careFloor.Y)
	end)

	test("Site 18: the car park's drivable ground and the drive are clear, the sidewalk runs across with a sloped kerb", function()
		local function bins(p) return p:IsDescendantOf(root.CarPark.BinStore) end
		local hits = solidIn(ws, -136.9, 1.05, -741.9, -95.3, 8, -696.1, bins)
		assert(#hits == 0, "in the car park: " .. table.concat(hits, ", "))
		hits = solidIn(ws, -124.9, 0.85, -753.9, -109.1, 8, -742.1)
		assert(#hits == 0, "on the drive or the walk across it: " .. table.concat(hits, ", "))
		local ramp = root.CarPark.Sidewalk:FindFirstChild("SlopedKerb")
		assert(ramp and ramp:IsA("WedgePart"), "no sloped kerb")
		local lo, hi = boundsOf(ramp)
		assert(math.abs(lo.X + 129) < 0.01 and math.abs(hi.X + 105) < 0.01, "the kerb isn't 4 wider than the drive each side")
		assert(math.abs(lo.Y - 0.2) < 0.01 and math.abs(hi.Y - 0.8) < 0.01 and math.abs(lo.Z + 754) < 0.01 and math.abs(hi.Z + 752) < 0.01, "the kerb's place")
		assert(ramp.CFrame.LookVector.Z < -0.99, "the kerb doesn't rise towards the buildings")
		eq(ramp.Material, roblox.Enum.Material.Concrete, "the kerb's material (the walk's own)")
		-- the stalls: four in the east row, the first accessible; the drop-off; the bay open to the drive's end
		local lines, blue = 0, nil
		for _, d in root.CarPark.Markings:GetChildren() do
			if d.Name == "StallLine" then lines += 1 end
			if d.Name == "AccessibleStall" then blue = d end
		end
		eq(lines, 4, "stall lines")
		assert(blue and blue.CFrame.Position.Z < -733, "the accessible stall isn't the first")
		assert(root.CarPark.Markings:FindFirstChild("WheelchairSymbol"), "no wheelchair symbol")
	end)

	test("Site 18: Commerce Way's two lamps stand in the strip behind, the bank's before a pier", function()
		local at = {}
		for _, l in root.Site.Lamps:GetChildren() do
			if l.Name == "StreetLamp" then
				local box = l:GetBoundingBox()
				table.insert(at, string.format("%.2f, %.1f", box.Position.X, box.Position.Z))
				for _, d in l:GetDescendants() do
					if d:IsA("Light") then assert(not d.Shadows, "a lamp's light casts shadows") end
				end
			end
		end
		table.sort(at)
		eq(table.concat(at, " | "), "-132.00, -745.5 | -54.25, -745.5", "the lamps' spots")
	end)

	test("Site 18: each place under 2,000 parts and 16 lights, no shadows, no Metal or Fabric", function()
		for _, m in { bank, care, root.Site, root.CarPark } do
			local parts, lights = 0, 0
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
					local mat = d.Material
					assert(mat ~= roblox.Enum.Material.Metal and mat ~= roblox.Enum.Material.Fabric and mat ~= roblox.Enum.Material.DiamondPlate
						and mat ~= roblox.Enum.Material.CorrodedMetal, d:GetFullName() .. " is " .. tostring(mat))
				elseif d:IsA("Light") then
					lights += 1
					assert(not d.Shadows, d:GetFullName() .. " casts shadows")
				end
			end
			assert(parts < 2000, m.Name .. " has " .. parts .. " parts")
			assert(lights < 16, m.Name .. " has " .. lights .. " lights")
		end
		local report = BD.report()
		assert(report:find("First Westbridge Bank %d+ parts, 0 lights %(0 shadows%), 13 Glass %(8 to 12%)"), report)
		assert(report:find("Doggie Daycare %d+ parts, 0 lights %(0 shadows%), 4 Glass %(4 to 12%)"), report)
	end)

	-- (no WorkEntrance until the places have customers: every way in names a customer's address, Gameplay's Level 11
	-- test; the spots are kept for then)
	test("Site 18: the front doors' ways in kept for the customers to come (no WorkEntrance yet), the names on the signs", function()
		for _, d in root:GetDescendants() do
			assert(d.Name ~= "WorkEntrance" and not d:HasTag("WorkEntrance"), "a WorkEntrance with no customer: " .. d:GetFullName())
		end
		local sites = {}
		for _, e in BD.ENTRANCES do
			table.insert(sites, string.format("%s (%.1f, %.1f, %.1f)", e.site, e.at.X, e.at.Y, e.at.Z))
			assert(e.out.Z < -0.99, e.site .. "'s way in doesn't face the street")
		end
		table.sort(sites)
		eq(table.concat(sites, " | "), "Doggie Daycare (-147.0, 0.8, -742.0) | First Westbridge Bank (-69.5, 1.6, -741.5)", "the ways in")
		local words = {}
		for _, d in root:GetDescendants() do
			if d:IsA("TextLabel") then words[d.Text] = true end
		end
		for _, w in { "FIRST WESTBRIDGE BANK", "DOGGIE DAYCARE", "CASH MACHINE", "DELIVERIES", "P", "ACCESSIBLE\nPARKING", "DROP-OFF" } do
			assert(words[w], "no sign says " .. w)
		end
		assert(bank.Shell.Porch:FindFirstChild("Clock"), "no clock in the pediment")
		assert(care.Shell.Gable:FindFirstChild("Paw"), "no paw in the gable")
	end)

	test("Site 18: the corner is paved round the street tree, which keeps its place", function()
		local maple = ws.Westbridge.Entrance.StreetTrees:FindFirstChild("StoreMaple")
		assert(maple and maple.TrunkCollider.CFrame.Position.X == -37 and maple.TrunkCollider.CFrame.Position.Z == -735, "the tree moved")
		local pit = root.Site.Corner:FindFirstChild("TreePit")
		assert(pit and pit:GetAttribute("Tree") == "StoreMaple", "no pit for the maple")
		for _, p in root.Site.Corner:GetChildren() do
			if p.Name == "Pavers" then
				local lo, hi = boundsOf(p)
				assert(not (lo.X < -35 and hi.X > -39 and lo.Z < -733 and hi.Z > -737), "paving over the tree's pit")
			end
		end
		eq(#root.Site.Corner:GetChildren() > 2, true, "the corner's paving")
	end)

	test("Site 18: the yard: fenced, two gates in a row from the yard door, the walk-out gate, the path to the Loop", function()
		local yard = care.Yard
		local fence, pen = yard.Fence, yard.Pen
		local runs = 0
		for _, c in fence:GetChildren() do
			if c.Name == "Railing" then runs += 1 end
		end
		eq(runs, 6, "the fence's runs")
		for _, g in { fence:FindFirstChild("WalkOutGate"), pen:FindFirstChild("PenGate") } do
			assert(g, "a gate is missing")
			for _, d in g:GetDescendants() do
				if d:IsA("BasePart") then assert(d.CanCollide, g.Name .. " isn't closed") end
			end
		end
		local box, size = fence.WalkOutGate:GetBoundingBox()
		assert(math.abs(box.Position.X + 143) < 0.2 and math.abs(box.Position.Z + 696) < 0.3 and size.X > 5.5, "the walk-out gate's place")
		box, size = pen.PenGate:GetBoundingBox()
		assert(math.abs(box.Position.X + 180) < 0.2 and math.abs(box.Position.Z + 715) < 0.3 and size.X > 5.5, "the pen's gate")
		-- the path: 6 wide, from the gate's 0.8 down to the Loop's top (0.3)
		local path = yard.DogPath.Path
		local function topAt(along) -- (the path's own +Z runs towards the Loop)
			return (path.CFrame * CF.new(0, path.Size.Y / 2, along * path.Size.Z / 2)).Position
		end
		local a, b = topAt(-1), topAt(1)
		assert(math.abs(a.Z + 696) < 0.02 and math.abs(a.Y - 0.8) < 0.02, string.format("the path's top at the gate: %.2f, %.2f", a.Z, a.Y))
		assert(math.abs(b.Z + 673) < 0.02 and math.abs(b.Y - 0.3) < 0.02, string.format("the path's top at the Loop: %.2f, %.2f", b.Z, b.Y))
		eq(path.Size.X, 6, "the path's width")
		-- the pieces: the tunnel (the library's), three jumps, the pool, the sail, the tap, the bowls' places, the bag station
		assert(yard.Agility:FindFirstChild("Tunnel"), "no tunnel")
		local jumps, bowls = 0, 0
		for _, c in yard.Agility:GetChildren() do
			if c.Name == "Jump" then jumps += 1 end
		end
		for _, c in yard:GetChildren() do
			if c.Name == "PiecePlace" and c:GetAttribute("Piece") == "DogWaterBowl" then bowls += 1 end
		end
		eq(jumps, 3, "jumps")
		eq(bowls, 2, "the bowls' places")
		for _, n in { "SplashPool", "ShadeSail", "Tap", "BagStation", "YardBench" } do
			assert(yard:FindFirstChild(n), "no " .. n)
		end
		-- the 6 x 6 where two dogs wait is left clear
		local hits = solidIn(ws, -145.9, 0.85, -701.9, -140.1, 6, -696.2)
		assert(#hits == 0, "in the dogs' waiting place: " .. table.concat(hits, ", "))
	end)

	test("Site 18: awnings and canopies are walk-through and 6 deep at most; the sail too", function()
		local n = 0
		for _, d in root:GetDescendants() do
			if d:IsA("Model") and d.Name == "Awning" then
				n += 1
				assert(d:GetAttribute("Depth") <= 6, "an awning is " .. d:GetAttribute("Depth") .. " deep")
				for _, p in d:GetDescendants() do
					if p:IsA("BasePart") then assert(not p.CanCollide, "an awning's " .. p.Name .. " is solid") end
				end
			elseif d:IsA("BasePart") and (d.Name == "Canopy" or d.Name == "Sail") then
				assert(not d.CanCollide, d:GetFullName() .. " is solid")
				if d.Name == "Canopy" then assert(math.min(d.Size.X, d.Size.Z) <= 6, d:GetFullName() .. " is too deep") end
			end
		end
		eq(n, 1, "awnings")
	end)

	test("Site 18: every attribute under 50 characters and 1,024 bytes an instance", function()
		for _, top in { root, kept } do
			for _, d in top:GetDescendants() do
				local bytes = 0
				for k, v in d:GetAttributes() do
					bytes += #k + (if type(v) == "string" then #v else 8)
					if type(v) == "string" then assert(#v <= 50, d:GetFullName() .. "." .. k .. " is " .. #v .. " long") end
				end
				assert(bytes < 1024, d:GetFullName() .. "'s attributes are " .. bytes .. " bytes")
			end
		end
	end)

	test("Site 18: built again, the same; removed, everything back where it was", function()
		local again = BD.build("All")
		for _, s in { "Shell", "Site", "CarPark", "Yard" } do
			eq(partsOf(again, s), partsOf(line, s), s .. "'s parts built again")
		end
		eq(#root.Site.Lamps:GetChildren() >= 2, true, "the lamps built again")
		local cut = 0
		for _, p in ws.Westbridge.CommercePark.Walks:GetChildren() do
			if p:GetAttribute("BD_Cut") then cut += 1 end
		end
		eq(cut, 3, "the walk's cut pieces after a second build")
		eq(#kept:GetChildren(), 5, "pieces set aside after a second build")
		local out = BD.remove()
		assert(out:find("5 pieces put back", 1, true), out)
		assert(not ws.Westbridge:FindFirstChild("BankAndDaycare"), "the site is still there")
		eq(#ws.WestbridgeGreybox.Sites[GREYBOX]:GetChildren(), 2, "the greybox's pieces back")
		local walks = ws.Westbridge.CommercePark.Walks:GetChildren()
		eq(#walks, 1, "the walk's pieces")
		eq(walks[1]:GetAttribute("BD_Cut"), nil, "the walk's piece is the original")
		eq(walks[1]:GetAttribute("BD_From"), nil, "the walk's piece still carries its old place")
		local lamps = {}
		for _, l in ws.Westbridge.CommercePark.Streetscape.Lamps:GetChildren() do
			table.insert(lamps, string.format("%.0f", l:GetBoundingBox().Position.X))
		end
		table.sort(lamps)
		eq(table.concat(lamps, " "), "-132 -212 -52", "Commerce Way's lamps back")
		eq(ss.GreyboxReplaced:FindFirstChild("BankAndDaycare"), nil, "the folder of pieces set aside")
		eq(partsOutside(ws), before, "parts in the world after remove()")
	end)

	test("Site 18: what stands in the way stops a section and is named; a tree in the dog path's place stops only the path", function()
		local g2, ws2 = world()
		local bench = model(ws2.Westbridge, "Bench")
		part(bench, "Seat", -117, 0.8, -721, -113, 2.4, -719)
		local oak = tree(ws2.Westbridge.Entrance.StreetTrees, "StoreOak", -143, -685)
		local sign = model(ws2.Westbridge, "StreetSign")
		part(sign, "Post", -40.2, 0.8, -740.2, -39.8, 8, -739.8)
		local B2 = builder(g2, ws2)
		local out = B2.build("All")
		assert(out:find("CarPark: NOT BUILT, nothing touched: in the way: [^|]*Westbridge%.Bench %(%-115, %-720%) in the car park"), out)
		assert(out:find("the dog path NOT BUILT, in the way: [^|]*StoreOak %(%-143, %-685%)"), out)
		assert(out:find("the corner NOT PAVED, in the way: [^|]*StreetSign"), out)
		local r2 = ws2.Westbridge.BankAndDaycare
		eq(r2:FindFirstChild("CarPark"), nil, "the car park")
		eq(r2.DoggieDaycare.Yard:FindFirstChild("DogPath"), nil, "the dog path")
		assert(r2.DoggieDaycare.Yard:FindFirstChild("Fence"), "the rest of the yard")
		eq(#r2.Site.Corner:GetChildren(), 0, "the corner's paving")
		-- the walk wasn't cut, nothing was moved
		eq(#ws2.Westbridge.CommercePark.Walks:GetChildren(), 1, "the walk")
		eq(bench.Parent, ws2.Westbridge, "the bench")
		eq(oak.Parent, ws2.Westbridge.Entrance.StreetTrees, "the oak")
		B2.remove()
	end)
end
