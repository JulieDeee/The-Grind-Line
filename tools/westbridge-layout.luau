-- (Milestone 12.1, PROPOSED, for approval) The Westbridge master layout as data: zones, roads,
-- water and numbered building sites, in studs (north is −Z). Planning only; nothing reads this in
-- the game. Rendered by tools/render-aerial.luau; described in docs/world/WESTBRIDGE_MASTER_BLUEPRINT.md.

local L = {}

L.areas = {
	{ label = "Maplewood (built)", sub = "Levels 1–10 · 484 × 484", x0 = -242, x1 = 242, z0 = -242, z1 = 242, color = "#ffffff", opacity = 0, stroke = "#1d1d1d", dash = "10 6", top = true, size = 15 },
	{ label = "Westbridge", sub = "Levels 11–20 · 1,200 × 940", x0 = -600, x1 = 600, z0 = -1360, z1 = -420, color = "#ffffff", opacity = 0, stroke = "#7a1fa2", dash = "14 8", top = true, size = 22 },
	{ label = "Westbridge Commons", sub = "civic green · gateway", x0 = -200, x1 = 200, z0 = -680, z1 = -420, color = "#4caf50", opacity = 0.45 },
	{ label = "Commerce Park", sub = "suppliers · warehouses", x0 = -600, x1 = -200, z0 = -880, z1 = -420, color = "#ff9800" },
	{ label = "Motor Row", sub = "dealerships · auto service", x0 = 200, x1 = 600, z0 = -770, z1 = -420, color = "#e53935" },
	{ label = "Downtown Westbridge", sub = "shops · dining · towers", x0 = -200, x1 = 200, z0 = -1360, z1 = -680, color = "#3f51b5" },
	{ label = "Business District", sub = "offices · business premises", x0 = 200, x1 = 600, z0 = -1360, z1 = -770, color = "#00838f" },
	{ label = "Westbridge Residential", sub = "townhomes · apartments", x0 = -600, x1 = -200, z0 = -1360, z1 = -910, color = "#f6c344" },
	{ label = "Linear Park buffer", x0 = -600, x1 = -200, z0 = -910, z1 = -880, color = "#4caf50", opacity = 0.6, size = 11 },
	{ label = "Greenbelt and Maple Creek", sub = "landscaped transition", x0 = -600, x1 = 600, z0 = -420, z1 = -285, color = "#66bb6a", opacity = 0.35, size = 14 },
	{ label = "Reserved: Brookhaven", sub = "Levels 21–30 · about 1,240 × 1,660 · lake, estates, golf", x0 = 760, x1 = 2000, z0 = -1360, z1 = 300, color = "#9575cd", opacity = 0.18, stroke = "#5e35b1", dash = "14 8", size = 24 },
	{ label = "Kept open", sub = "Belmont and Rosewood Hills (beyond Level 30)", x0 = -1300, x1 = -760, z0 = -1360, z1 = 300, color = "#9e9e9e", opacity = 0.12, stroke = "#757575", dash = "6 6", size = 16 },
	{ label = "Distant skyline moves back here (your decision)", x0 = -900, x1 = 900, z0 = -1600, z1 = -1500, color = "#90a4ae", opacity = 0.35, size = 13 },
}

L.water = {
	{ x0 = -900, x1 = 760, z0 = -372, z1 = -342 }, -- Maple Creek, sunk below the flat ground
}

L.roads = {
	{ label = "Westbridge Boulevard", path = { { 0, -242 }, { 0, -1360 } }, width = 48, lx = 24, lz = -1210, rot = -90 },
	{ label = "Gateway Drive", path = { { -580, -500 }, { 580, -500 } }, width = 28, lx = -400, lz = -512 },
	{ label = "Commerce Way", path = { { -580, -770 }, { 580, -770 } }, width = 28, lx = 400, lz = -782 },
	{ label = "Market Street", path = { { -580, -1040 }, { 580, -1040 } }, width = 28, lx = -400, lz = -1052 },
	{ label = "North Avenue", path = { { -580, -1330 }, { 580, -1330 } }, width = 28, lx = 400, lz = -1342 },
	{ label = "Westbridge Loop (trucks)", path = { { -580, -440 }, { -580, -1330 }, { 580, -1330 }, { 580, -440 }, { -580, -440 } }, width = 20, color = "#5d4037", lx = -598, lz = -1110, rot = -90 },
	{ label = "Brookhaven Road (later)", path = { { 242, 0 }, { 760, 0 } }, width = 28, dash = "18 10", lx = 520, lz = -14 },
	{ label = "Eastgate Connector (later)", path = { { 580, -500 }, { 760, -500 }, { 760, 0 } }, width = 24, dash = "18 10", lx = 778, lz = -260, rot = 90 },
	{ label = "Maple Creek Trail (bikes)", path = { { -580, -325 }, { 580, -325 } }, width = 8, color = "#2e7d32", dash = "10 6", lx = -380, lz = -312 },
}

-- Numbered sites (the blueprint's building table has the details). x, z: the site's centre.
L.buildings = {
	{ n = 1, x = 0, z = -357 }, -- Westbridge Bridge and the district sign
	{ n = 2, x = -110, z = -590 }, -- Town Hall and municipal offices
	{ n = 3, x = 110, z = -590 }, -- Commons Green, bandstand and event lawn
	{ n = 4, x = 110, z = -460 }, -- Club plaza: Bicycle Club and Running Club start
	{ n = 5, x = -500, z = -590 }, -- produce distributor
	{ n = 6, x = -300, z = -590 }, -- clothing wholesaler
	{ n = 7, x = -500, z = -700 }, -- bicycle parts supplier
	{ n = 8, x = -300, z = -700 }, -- hardware warehouse
	{ n = 9, x = -500, z = -840 }, -- printer and sign shop
	{ n = 10, x = -300, z = -840 }, -- sporting goods and event rentals
	{ n = 11, x = 300, z = -580 }, -- car dealership
	{ n = 12, x = 500, z = -580 }, -- commercial vehicle dealer
	{ n = 13, x = 300, z = -700 }, -- auto service and detailing
	{ n = 14, x = 500, z = -700 }, -- fuel station and car wash
	{ n = 15, x = 70, z = -1010 }, -- Bridge Square
	{ n = 16, x = -110, z = -960 }, -- Westbridge Enterprise Center
	{ n = 17, x = 110, z = -880 }, -- restaurant row
	{ n = 18, x = -110, z = -760 }, -- shops and the Westbridge bank branch
	{ n = 19, x = -110, z = -1190 }, -- office towers (west)
	{ n = 20, x = 110, z = -1190 }, -- office towers (east)
	{ n = 21, x = 110, z = -1290 }, -- hotel and event venue
	{ n = 22, x = 300, z = -860 }, -- small business premises
	{ n = 23, x = 500, z = -900 }, -- office buildings (cleaning contracts)
	{ n = 24, x = 300, z = -1150 }, -- business park
	{ n = 25, x = 500, z = -1150 }, -- business services: registrar, business bank, co-working
	{ n = 26, x = 400, z = -1290 }, -- corporate campus (recurring contracts)
	{ n = 27, x = -500, z = -990 }, -- townhomes
	{ n = 28, x = -300, z = -990 }, -- apartments
	{ n = 29, x = -500, z = -1230 }, -- small homes
	{ n = 30, x = -300, z = -1230 }, -- neighbourhood park and corner shop
}

return L
