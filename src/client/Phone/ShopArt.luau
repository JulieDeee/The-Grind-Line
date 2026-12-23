--!strict
-- Shopping's category photos, made by Julie (2026-12-23; docs/gameplay/SHOP_PICTURE_PROMPTS.md), one
-- for each block on the landing page. Phone Studio's is also its extra-wide block's at Level 1.
-- The six go in together, so the page never mixes photos and emoji (a test checks it).
--   size: the uploaded copy's, in pixels.
--   reach: how far down the photo its products go (0 to 1). A wide block shows the middle of the
--     photo, or lower when it would cut them off.
--   top, bottom: the photo's wall and wood, which fill the block until it has loaded.
-- Without a photo ("") a block shows its emoji on those colors.

type RGB = { number }
export type Art = { image: string, size: { number }, reach: number, emoji: string, top: RGB, bottom: RGB }

local PHOTO = { 1024, 683 }

local ShopArt: { [string]: Art } = {
	Equipment = {
		image = "",
		size = PHOTO,
		reach = 0.91,
		emoji = "🧰",
		top = { 228, 222, 219 },
		bottom = { 207, 161, 111 },
	},
	Vehicle = {
		image = "",
		size = PHOTO,
		reach = 0.88,
		emoji = "🚲",
		top = { 227, 220, 216 },
		bottom = { 205, 166, 137 },
	},
	Clothing = {
		image = "",
		size = PHOTO,
		reach = 0.94,
		emoji = "👕",
		top = { 230, 226, 224 },
		bottom = { 205, 156, 119 },
	},
	Accessory = {
		image = "",
		size = PHOTO,
		reach = 0.87,
		emoji = "🧢",
		top = { 235, 229, 226 },
		bottom = { 195, 136, 97 },
	},
	Furniture = {
		image = "",
		size = PHOTO,
		reach = 0.8,
		emoji = "🛋️",
		top = { 229, 222, 217 },
		bottom = { 205, 151, 113 },
	},
	PhoneStudio = {
		image = "",
		size = { 1536, 1024 },
		reach = 0.88,
		emoji = "📱",
		top = { 233, 230, 231 },
		bottom = { 200, 149, 131 },
	},
}

return ShopArt
