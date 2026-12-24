--!strict
-- The garden job's finished flowers, seen from far away. Up close nothing changes. From mid-distance each
-- plant is drawn as a lighter copy of itself; farther off that fades out slowly, and then nothing is
-- drawn. Each player's screen decides for itself (WorkController), by the distance to its camera.
--
-- Why both: the engine draws these plants in full detail out to 250 studs (RenderFidelity Automatic), and
-- Willow Crescent's nine houses, 20 plants each, are nearly all closer than that to each other. Hiding far
-- plants alone would leave most of them, or be seen.
--
-- Pure Luau: no Roblox APIs, no requires.

local FarFlowers = {}

-- Distances from the camera, in studs. A plant is about 2 across: on a phone held sideways it's about 20
-- pixels tall at LIGHT and 7 at GONE. (To be tuned in Studio: the swap mustn't be seen.)
FarFlowers.LIGHT = 90 -- farther than this, the lighter copy
FarFlowers.FULL = 80 -- nearer than this, the full plant again (the gap stops it flickering between them)
FarFlowers.FADE = 210 -- from here it fades...
FarFlowers.GONE = 250 -- ...and from here it isn't drawn

FarFlowers.CHECK_SECONDS = 0.25
FarFlowers.REST_SECONDS = 4 -- a bed just finished is left alone until its flowers have stopped growing
FarFlowers.COPIES_A_CHECK = 30 -- lighter copies made at once at most, so a new arrival doesn't stutter

-- The plants WorkController puts in a bed (Config/Props). PropService makes a lighter copy of each in
-- ReplicatedStorage.PropMeshes, named with this ending.
FarFlowers.PLANTS = { "Salvia", "Phlox", "Petunia", "Alyssum", "Pansy", "Catmint", "Marigold" }
FarFlowers.ENDING = "Far"

-- How a plant `distance` from the camera is drawn: the lighter copy or the full plant, and how see-through
-- (0 solid, 1 not drawn). `light`: whether it's the lighter copy that's drawn now.
function FarFlowers.look(distance: number, light: boolean): (boolean, number)
	local wantsLight = if light then distance >= FarFlowers.FULL else distance > FarFlowers.LIGHT
	local fade = (distance - FarFlowers.FADE) / (FarFlowers.GONE - FarFlowers.FADE)
	return wantsLight, math.clamp(fade, 0, 1)
end

return FarFlowers
