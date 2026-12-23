--!strict
-- Shopping's category photos (docs/gameplay/SHOP_PICTURE_PROMPTS.md), one for each block on the
-- landing page. Phone Studio's is also its extra-wide block's at Level 1. `top` and `bottom` fill the
-- block until its photo has loaded. Without a photo ("") a block shows its emoji on those colors.
-- The six go in together, so the page never mixes photos and emoji (a test checks it).

type RGB = { number }
export type Art = { image: string, emoji: string, top: RGB, bottom: RGB }

local ShopArt: { [string]: Art } = {
	Equipment = { image = "", emoji = "🧰", top = { 163, 182, 156 }, bottom = { 86, 105, 79 } },
	Vehicle = { image = "", emoji = "🚲", top = { 174, 189, 204 }, bottom = { 95, 113, 134 } },
	Clothing = { image = "", emoji = "👕", top = { 201, 173, 170 }, bottom = { 127, 98, 99 } },
	Accessory = { image = "", emoji = "🧢", top = { 214, 195, 162 }, bottom = { 141, 118, 86 } },
	Furniture = { image = "", emoji = "🛋️", top = { 203, 163, 142 }, bottom = { 128, 89, 74 } },
	PhoneStudio = { image = "", emoji = "📱", top = { 130, 133, 224 }, bottom = { 47, 48, 128 } },
}

return ShopArt
