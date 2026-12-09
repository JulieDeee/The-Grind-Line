--!strict
-- Which house goes on each Maplewood lot, and where its flower beds sit. Plain data with no
-- Roblox calls, read by both the kit (Maplewood.luau, in Studio) and the map generator
-- (tools/build-map.luau, in Lune), so the beds always hug the house that is actually built.
--
-- Lot coordinates: x across the lot from its west edge, z back from the sidewalk (see
-- Maplewood.luau). Every house's front door lines up with the walk at x 22.5.

export type HouseInfo = { design: string, colors: string }
export type Bed = { x0: number, x1: number, z0: number } -- a bed runs z0 to z0 + 4

local MaplewoodLots = {}

-- Pattern along each street: colonial, ranch, Cape Cod, repeating. No two houses share colors.
MaplewoodLots.Houses = {
	OakLn12 = { design = "Colonial", colors = "Cream" },
	OakLn14 = { design = "Ranch", colors = "Sage" },
	OakLn16 = { design = "CapeCod", colors = "Sky" },
	OakLn18 = { design = "Colonial", colors = "Gray" },
	BirchCt3 = { design = "Ranch", colors = "Butter" },
	BirchCt5 = { design = "CapeCod", colors = "White" },
	BirchCt7 = { design = "Colonial", colors = "Rose" },
	BirchCt9 = { design = "Ranch", colors = "Tan" },
} :: { [string]: HouseInfo }

-- Where each design's front wall stands (lot z).
MaplewoodLots.FrontWall = { Colonial = 47.5, Ranch = 46.5, CapeCod = 47.0 } :: { [string]: number }

-- The two flower beds (the gardening job site) for each design: 10 and 13 wide (10 and 14
-- flowers), 4 deep, set 0.3 off the house. They sit either side of the porch; the colonial's porch
-- runs along most of its front, so its west bed lines the front of the porch instead, 0.3 off
-- the porch's brick base like the others are off the wall.
MaplewoodLots.Beds = {
	Colonial = { { x0 = 8.5, x1 = 18.5, z0 = 36.1 }, { x0 = 26.4, x1 = 39.4, z0 = 43.05 } },
	Ranch = { { x0 = 4, x1 = 14, z0 = 42.05 }, { x0 = 29.5, x1 = 42.5, z0 = 42.05 } },
	CapeCod = { { x0 = 8, x1 = 18, z0 = 42.55 }, { x0 = 27, x1 = 40, z0 = 42.55 } },
} :: { [string]: { Bed } }

-- Lots with a picket fence along the front (the fence painting job): the owners who want their
-- fence painted (Config/NPCs). Built by src/kit/Fences.luau.
MaplewoodLots.Fences = { "OakLn12", "OakLn18", "BirchCt5", "BirchCt7" }

-- How far back each design's front lawn reaches (the colonial's stops short of its porch bed).
MaplewoodLots.LawnEnd = { Colonial = 35.8, Ranch = 34, CapeCod = 34 } :: { [string]: number }

return MaplewoodLots
