-- (F07.3) Whether an avatar's body can show a classic (2D) Threads top or pants.
--
-- Classic shirts and pants are a picture drawn onto the body's own texture. Roblox's modern bodies
-- (the 2022 and later base bodies, and many Marketplace bodies) wear a PBR skin instead: a
-- SurfaceAppearance on the body part. Classic clothing never shows on those parts (F07.2: seen on
-- three such bodies, with Threads art and with Marketplace shirts alike). So a classic piece is
-- refused for that body: not tried on, sold or put on, and the player's own clothes stay on.
--
-- (Part R, 2026-12-19) Setting that skin aside while the piece is worn was tried and doesn't work:
-- these bodies' surfaces are laid out for their own skin, not for the classic clothing template, so
-- the Threads tee drew as a band across the chest and the jeans as patches (Base Body Harper, and
-- the Marketplace's Anime Girl). Classic pieces can't be made to fit them; 3D (layered) tops and
-- pants can.
--
-- Used by the server (the rules) and the phone (the words, before anyone pays). 3D pieces fit every
-- body, so only Shirt2D and Pants2D are ever blocked.

local ClassicFit = {}

-- The body parts each kind of classic piece is drawn on (R15 names, then R6).
local PARTS: { [string]: { string } } = {
	Shirt2D = {
		"UpperTorso",
		"LeftUpperArm",
		"LeftLowerArm",
		"RightUpperArm",
		"RightLowerArm",
		"Torso",
		"Left Arm",
		"Right Arm",
	},
	Pants2D = {
		"LowerTorso",
		"LeftUpperLeg",
		"LeftLowerLeg",
		"RightUpperLeg",
		"RightLowerLeg",
		"Left Leg",
		"Right Leg",
	},
}

-- True when `look` is classic clothing and this character's body can't show it.
function ClassicFit.blocked(character: Model?, look: string?): boolean
	local parts = look and PARTS[look]
	if not (character and parts) then
		return false
	end
	for _, name in parts do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") and part:FindFirstChildOfClass("SurfaceAppearance") then
			return true
		end
	end
	return false
end

-- The same for an item (a Lifestyle clothing piece).
function ClassicFit.blocks(character: Model?, item: any): boolean
	return type(item) == "table" and ClassicFit.blocked(character, item.look)
end

ClassicFit.MESSAGE = "Classic tops and pants can't show on your avatar's body. Your own clothes stay on."

return ClassicFit
