--!nocheck
-- Westbridge performance measurement (docs/world/WESTBRIDGE_PERFORMANCE_GUIDE.md).
-- Paste into Studio's command bar or the MCP's execute_luau, in a playtest, on the CLIENT. It moves
-- the camera through the fixed views and returns, for each, the triangles and draw calls per
-- render pass (shadows shown apart), then client memory by category, the instance composition and
-- the lights. Read-only: it changes nothing in the place and puts the camera back afterwards.
-- Add each new building's two views (its entrance and inside its warehouse) to VIEWS.

local sas = game:GetService("SceneAnalysisService")
local Stats = game:GetService("Stats")
local camera = workspace.CurrentCamera

local VIEWS = {
	-- { name, camera position, look at }
	{ "Service Road, the docks", Vector3.new(-400, 8, -665), Vector3.new(-400, 6, -540) },
	{ "Commerce Park from above", Vector3.new(-250, 80, -520), Vector3.new(-400, 0, -640) },
	{ "Keystone warehouse", Vector3.new(-462, 7, -600), Vector3.new(-530, 6, -606) },
	{ "Brightwater entrance", Vector3.new(-224, 7, -603), Vector3.new(-290, 6, -603) },
	{ "Brightwater warehouse", Vector3.new(-279, 7, -600), Vector3.new(-330, 6, -606) },
	{ "Star Laundry entrance", Vector3.new(-262, 7, -446), Vector3.new(-262, 6, -480) },
	{ "Star Laundry wash floor", Vector3.new(-299, 8, -503.5), Vector3.new(-322, 4, -506) },
	{ "Copper Spoon entrance", Vector3.new(-578, 7, -704), Vector3.new(-532, 6, -704) },
	{ "Copper Spoon kitchen hall", Vector3.new(-466, 8, -711), Vector3.new(-500, 4, -708) },
	{ "Copper Spoon tasting room", Vector3.new(-510.5, 7.6, -716.6), Vector3.new(-521, 3, -723) },
	{ "Copper Spoon event studio", Vector3.new(-521.2, 7.8, -694.2), Vector3.new(-527, 3.2, -684) },
	{ "Sawyer entrance", Vector3.new(-504, 7, -772), Vector3.new(-504, 6, -810) },
	{ "Sawyer warehouse", Vector3.new(-456, 8, -812), Vector3.new(-476, 4, -840) },
	{ "Sawyer timber shed", Vector3.new(-518, 8, -866), Vector3.new(-560, 4, -862) },
	{ "Lakeside entrance", Vector3.new(-266, 7, -768), Vector3.new(-266, 6, -730) },
	{ "Lakeside warehouse", Vector3.new(-289, 9, -721), Vector3.new(-335, 4, -690) },
	{ "Lakeside showroom", Vector3.new(-264, 7.5, -726), Vector3.new(-277, 3, -714) },
	{ "Lakeside planning studio", Vector3.new(-262, 17, -715), Vector3.new(-276, 13, -722) },
	{ "Academy entrance", Vector3.new(-612, 7, -855), Vector3.new(-647, 6, -855) },
	{ "Academy warehouse", Vector3.new(-652, 9, -786), Vector3.new(-684, 4, -822) },
	{ "Academy yard", Vector3.new(-600, 16, -745), Vector3.new(-660, 2, -560) },
	{ "Junction entrance", Vector3.new(-252, 7, -772), Vector3.new(-252, 6, -800) },
	{ "Junction warehouse", Vector3.new(-284, 9, -809), Vector3.new(-245, 4, -842) },
	{ "Junction truck court", Vector3.new(-385, 10, -828), Vector3.new(-300, 4, -830) },
	{ "Junction control room", Vector3.new(-227.6, 19.3, -813.4), Vector3.new(-237, 12.5, -820.5) },
	{ "Town line from Maplewood", Vector3.new(10, 7, -215), Vector3.new(14, 4, -300) }, -- since the 2026-12-17 corrections
	{ "Gateway Drive's west end", Vector3.new(-540, 7, -432), Vector3.new(-610, 2, -438) }, -- since the 2026-12-17 corrections
	{ "Travel Center store front", Vector3.new(539, 7, -568), Vector3.new(539, 6, -610) }, -- Motor Row, since version 58
	{ "Travel Center store", Vector3.new(561, 8, -606), Vector3.new(520, 3, -640) },
	{ "Commercial Motors from the Loop", Vector3.new(583, 7, -590), Vector3.new(640, 6, -700) },
	{ "Commercial Motors truck shop", Vector3.new(651, 9, -704), Vector3.new(690, 4, -738) },
	{ "Collision & Recovery from Commerce Way", Vector3.new(312, 7, -768), Vector3.new(318, 6, -690) }, -- since version 61
	{ "Collision & Recovery repair bays", Vector3.new(304, 8, -696), Vector3.new(330, 3, -660) },
	{ "Collision & Recovery yard", Vector3.new(290, 12, -612), Vector3.new(350, 2, -640) },
	{ "Auto Service from Commerce Way", Vector3.new(244, 7, -768), Vector3.new(250, 6, -690) }, -- since version 63
	{ "Auto Service repair bays", Vector3.new(271, 8.5, -670), Vector3.new(236, 3, -686) },
	{ "Auto Service yard", Vector3.new(280, 12, -608), Vector3.new(215, 2, -635) },
	{ "Auto Spa from the Loop", Vector3.new(584, 7, -560), Vector3.new(650, 6, -515) }, -- since the spa's build
	{ "Auto Spa wash tunnel", Vector3.new(684, 13, -530), Vector3.new(686, 4, -497) },
	{ "Auto Spa detailing bays", Vector3.new(640, 9, -480), Vector3.new(660, 3, -505) },
	{ "Economy Motors from Gateway", Vector3.new(362, 7, -440), Vector3.new(318, 5, -520) }, -- since its build
	{ "Economy Motors sales floor", Vector3.new(327.5, 8, -575), Vector3.new(350, 3.5, -586) },
	{ "Economy Motors prep bay", Vector3.new(296, 8, -566), Vector3.new(295, 3.5, -590) },
	{ "Premier Automotive from Gateway", Vector3.new(200, 7, -438), Vector3.new(250, 6, -540) }, -- since its build
	{ "Premier Automotive showroom", Vector3.new(276, 8, -556), Vector3.new(240, 3.5, -575) },
	{ "Premier Automotive lounge", Vector3.new(226.5, 7.5, -556), Vector3.new(214, 3, -576) },
	-- the Enterprise Center (Downtown, since its build): the tallest building, seen down the boulevard
	{ "Enterprise Center from the bridge", Vector3.new(0, 9, -362), Vector3.new(0, 80, -1272) },
	{ "Enterprise Center from the town line", Vector3.new(10, 7, -250), Vector3.new(0, 90, -1272) },
	{ "Enterprise Center from Market Street", Vector3.new(0, 7, -1040), Vector3.new(0, 40, -1272) },
	{ "Enterprise Center forecourt", Vector3.new(0, 7, -1205), Vector3.new(0, 9, -1250) },
}
local SETTLE = 1.5 -- seconds for each view to draw before reading it
local MEMORY_TAGS = { "Instances", "PhysicsParts", "GraphicsMeshParts", "GraphicsParts", "GraphicsTexture", "GraphicsTerrain", "LuaHeap", "Gui" }

local out = {}
local function add(s) table.insert(out, s) end

task.wait(4) -- let the client load and stream in first
local oldType, oldCFrame = camera.CameraType, camera.CFrame
camera.CameraType = Enum.CameraType.Scriptable
add("View | triangles | draw calls | shadow triangles | shadow draw calls | passes")
for _, v in VIEWS do
	camera.CFrame = CFrame.lookAt(v[2], v[3])
	task.wait(SETTLE)
	local ok, tri = pcall(function() return sas:GetTriangleCompositionAsync() end)
	if ok then
		local st, sd, passes = 0, 0, {}
		for _, c in tri.Children do
			if c.Name == "Shadows" then
				st, sd = c.Sizes.Triangles, c.Sizes.Drawcalls
			else
				table.insert(passes, string.format("%s %d/%d", c.Name, c.Sizes.Triangles, c.Sizes.Drawcalls))
			end
		end
		add(string.format("%s | %d | %d | %d | %d | %s", v[1], tri.Sizes.Triangles - st, tri.Sizes.Drawcalls - sd, st, sd, table.concat(passes, ", ")))
	else
		add(v[1] .. " | failed: " .. tostring(tri))
	end
end
camera.CameraType, camera.CFrame = oldType, oldCFrame

local mem = {}
for _, tag in MEMORY_TAGS do
	local ok, mb = pcall(function() return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag]) end)
	table.insert(mem, string.format("%s %.0f", tag, ok and mb or -1))
end
add(string.format("Client memory (MB; in Studio this includes the editor): total %.0f; %s", Stats:GetTotalMemoryUsageMb(), table.concat(mem, ", ")))

local ok, inst = pcall(function() return sas:GetInstanceCompositionAsync() end)
if ok then
	local cats = {}
	for _, c in inst.Children or {} do
		local big = {}
		for _, k in c.Children or {} do
			if (k.Size or 0) >= 500 then table.insert(big, k.Name .. " " .. k.Size) end
		end
		table.insert(cats, string.format("%s %d%s", c.Name, c.Size or 0, #big > 0 and " (" .. table.concat(big, ", ") .. ")" or ""))
	end
	add("Instances on the client: " .. tostring(inst.Size) .. "; " .. table.concat(cats, "; "))
end

local lights, shadowed = 0, 0
for _, d in workspace:GetDescendants() do
	if d:IsA("Light") then
		lights += 1
		if d.Shadows then shadowed += 1 end
	end
end
add(string.format("Lights streamed in: %d, of which %d cast shadows", lights, shadowed))
return table.concat(out, "\n")
