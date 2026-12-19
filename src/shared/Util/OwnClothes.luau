-- (2026-12-19) Whether the player's own clothes, kept on, would hide a Threads piece.
--
-- Threads' 3D pieces are rigid; a player's own layered (3D) clothes wrap over the body and over
-- anything close to its surface. Seen in Studio on Julie's avatar (2026-12-19): the sneakers built
-- into her own outfit swallowed the Threads runners, and the Wardrobe still said "Wearing". Her
-- vest, cap, glasses, watch and backpack showed over her own layered clothes, as they did over a
-- hooded jacket and cargo pants on a Base Body, and the runners showed under ordinary pants.
--
-- Roblox doesn't let a script see the shape a layered piece takes on the body, so this reads the
-- piece as it was made: its mesh against the mannequin it was made on (the WrapLayer's reference
-- origin; every layered piece is made on the same mannequin). A piece reaching its soles covers the
-- feet: shoes built into an outfit, or floor-length legs. Measured in Studio: four of Roblox's own
-- pants end at the ankle, 2.43 to 2.49 below the reference origin; her outfit with sneakers reached
-- 2.58.
--
-- The player's own pieces a Threads piece sets aside while it's worn (COVERS: the Dresser keeps
-- them out of the character, and puts them back after) don't count: they won't be on.
--
-- Used by the server (such a piece isn't put on, tried on or sold: the player's own clothes stay
-- on) and the phone (the words, before anyone pays).

local OwnClothes = {}

local A = Enum.AccessoryType
-- The avatar's own accessory types each Threads slot stands in for while it's worn (set aside, not
-- removed: Dresser).
OwnClothes.COVERS = {
	Head = { A.Hat },
	Face = { A.Face },
	Shirt = { A.TShirt, A.Shirt, A.Sweater, A.Jacket },
	Pants = { A.Pants, A.Shorts, A.DressSkirt },
	Feet = { A.LeftShoe, A.RightShoe },
	Back = { A.Back },
} :: { [string]: { Enum.AccessoryType } }

-- How far below the reference origin a layered piece's mesh reaches when it covers the feet.
OwnClothes.SOLE = -2.53

OwnClothes.MESSAGE = "Your own outfit covers your feet, so these wouldn't show. Your own clothes stay on."
OwnClothes.SHORT = "Your own outfit covers your feet"

-- The own accessory types set aside while `pieces` (Lifestyle items) are worn.
function OwnClothes.setAside(pieces: { any }): { [Enum.AccessoryType]: boolean }
	local aside: { [Enum.AccessoryType]: boolean } = {}
	for _, item in pieces do
		for _, kind in OwnClothes.COVERS[item.wear] or {} do
			aside[kind] = true
		end
	end
	return aside
end

-- Whether an own layered piece reaches the soles of the mannequin it was made on.
local function reachesSoles(accessory: Accessory): boolean
	local handle = accessory:FindFirstChild("Handle")
	if not (handle and handle:IsA("BasePart")) then
		return false
	end
	local wrap = handle:FindFirstChildOfClass("WrapLayer")
	if not (wrap and wrap.Enabled) then
		return false
	end
	return -handle.Size.Y / 2 - wrap.ReferenceOrigin.Position.Y <= OwnClothes.SOLE
end

-- True when the player's own clothes, kept on, would hide `item` on this character. `aside`: own
-- accessory types set aside meanwhile (by default, what this piece itself sets aside). `own`: the
-- avatar's own accessories (by default, the character's; the Dresser adds those it's keeping aside,
-- which come back when the piece that set them aside comes off).
function OwnClothes.hides(
	character: Model?,
	item: any,
	aside: { [Enum.AccessoryType]: boolean }?,
	own: { Instance }?
): boolean
	if not character or type(item) ~= "table" or item.wear ~= "Feet" then
		return false -- only the feet, so far: every other piece showed over layered clothes
	end
	local skip = aside or OwnClothes.setAside({ item })
	for _, accessory in own or character:GetChildren() do
		if
			accessory:IsA("Accessory")
			and not accessory:GetAttribute("ThreadsPiece") -- not a Threads piece (Dresser's PIECE)
			and not skip[accessory.AccessoryType]
			and reachesSoles(accessory)
		then
			return true
		end
	end
	return false
end

return OwnClothes
