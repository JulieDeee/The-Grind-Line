--!strict
-- Picket fence colors (data only), shared by the fence kit (src/kit/Fences.luau, which builds the
-- fences weathered) and the fence painting job's screens (WorkController, which paints them).

local Fences = {
	WEATHERED = Color3.fromRGB(146, 139, 126), -- grey, unpainted wood
	PAINTED = Color3.fromRGB(244, 242, 236), -- a fresh coat of white
}

return Fences
