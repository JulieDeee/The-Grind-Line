-- (Milestone 12.2) Labels for the Westbridge GREYBOX aerials: site numbers at the greybox's own
-- positions, street names and area names. The parts themselves come from the saved test place.
--   lune run tools/render-aerial <test-place.rbxl> <out.svg> -720 -1450 720 260 0.8 layout ./westbridge-greybox/layout
local function at(label, x, z, sub, size)
	return { label = label, sub = sub, x0 = x, x1 = x, z0 = z, z1 = z, color = "#ffffff", opacity = 0, stroke = "none", size = size or 16 }
end
local L = {}
L.areas = {
	{ label = "Westbridge (greybox)", sub = "1,200 × 940 · 30 numbered sites", x0 = -600, x1 = 600, z0 = -1360, z1 = -420, color = "#ffffff", opacity = 0, stroke = "#7a1fa2", dash = "14 8", top = true, size = 22 },
	at("Maplewood (unchanged)", 0, 120, "Levels 1–10", 15),
	at("Westbridge Commons", 70, -697, nil, 15),
	at("Commerce Park", -300, -458, nil, 15),
	at("Motor Row", 400, -540, nil, 15),
	at("Downtown", -120, -965, nil, 15),
	at("Business District", 400, -965, nil, 15),
	at("Westbridge Residential", -370, -1205, nil, 15),
	at("Greenbelt", -480, -300, nil, 14),
	at("Commons Lake", -110, -600, nil, 12),
	at("Linear Park", -480, -897, nil, 10),
}
L.water = {}
L.roads = {
	{ label = "Westbridge Boulevard", path = {}, width = 0, lx = 36, lz = -900, rot = -90 },
	{ label = "Gateway Drive", path = {}, width = 0, lx = -110, lz = -428 },
	{ label = "Commerce Way", path = {}, width = 0, lx = 470, lz = -757 },
	{ label = "Market Street", path = {}, width = 0, lx = 470, lz = -1027 },
	{ label = "North Avenue", path = {}, width = 0, lx = 470, lz = -1317 },
	{ label = "Westbridge Loop", path = {}, width = 0, lx = -598, lz = -760, rot = -90 },
	{ label = "Westbridge Loop", path = {}, width = 0, lx = 598, lz = -760, rot = 90 },
	{ label = "Service Road (loading)", path = {}, width = 0, lx = -416, lz = -760, rot = -90 },
	{ label = "Willow Crescent", path = {}, width = 0, lx = -510, lz = -1150, rot = -90 },
	{ label = "Linden Court", path = {}, width = 0, lx = -414, lz = -975, rot = -90 },
	{ label = "Maple Creek", path = {}, width = 0, lx = 380, lz = -353 },
	{ label = "Maple Creek Trail", path = {}, width = 0, lx = -380, lz = -312 },
	{ label = "Commons Loop (cycling)", path = {}, width = 0, lx = -100, lz = -680 },
}
local B = {
	{ 1, 0, -357 }, { 2, -142, -482 }, { 3, 117, -592 }, { 4, 85, -480 }, { 5, -487, -530 }, { 6, -307, -530 },
	{ 7, -487, -684 }, { 8, -307, -684 }, { 9, -487, -829 }, { 10, -307, -829 }, { 11, 257, -485 }, { 12, 455, -487 },
	{ 13, 267, -647 }, { 14, 495, -655 }, { 15, 150, -990 }, { 16, 0, -1272 }, { 17, 115, -883 }, { 18, -117, -723 },
	{ 19, -122, -1140 }, { 20, 122, -1140 }, { 21, 122, -1275 }, { 22, 305, -810 }, { 23, 487, -835 }, { 24, 305, -1090 },
	{ 25, 487, -1095 }, { 26, 390, -1272 }, { 27, -492, -1011 }, { 27, -492, -929 }, { 28, -344, -1003 }, { 28, -257, -939 },
	{ 29, -550, -1095 }, { 29, -420, -1298 }, { 30, -230, -1072 }, { 30, -370, -1160 },
}
L.buildings = {}
for _, b in B do table.insert(L.buildings, { n = b[1], x = b[2], z = b[3] }) end
return L
