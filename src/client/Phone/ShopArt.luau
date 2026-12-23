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
		reach = 0.86,
		emoji = "🧰",
		top = { 243, 234, 228 },
		bottom = { 229, 167, 111 },
	},
	Vehicle = {
		image = "",
		size = PHOTO,
		reach = 0.89,
		emoji = "🚲",
		top = { 198, 186, 181 },
		bottom = { 145, 107, 85 },
	},
	Clothing = {
		image = "",
		size = PHOTO,
		reach = 0.94,
		emoji = "👕",
		top = { 214, 205, 197 },
		bottom = { 165, 115, 76 },
	},
	Accessory = {
		image = "",
		size = PHOTO,
		reach = 0.87,
		emoji = "🧢",
		top = { 235, 229, 225 },
		bottom = { 182, 120, 80 },
	},
	Furniture = {
		image = "",
		size = PHOTO,
		reach = 0.82,
		emoji = "🛋️",
		top = { 214, 202, 195 },
		bottom = { 173, 117, 80 },
	},
	PhoneStudio = {
		image = "",
		size = PHOTO,
		reach = 0.88,
		emoji = "📱",
		top = { 243, 240, 236 },
		bottom = { 189, 120, 86 },
	},
}

return ShopArt
