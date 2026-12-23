--!strict
-- Shopping's category drawings (P12.2, approved by Julie 2026-12-19): studio still lifes made for the
-- game, one for each block on the landing page, and a wide one for Phone Studio while it's the only
-- block. `top` and `bottom` are the drawing's own backdrop: they fill the block until it has loaded.
-- A drawing not uploaded yet ("") shows its emoji on that backdrop.

type RGB = { number }
export type Art = { image: string, emoji: string, top: RGB, bottom: RGB }

local ShopArt: { [string]: Art } = {
	Equipment = { image = "", emoji = "🧰", top = { 163, 182, 156 }, bottom = { 86, 105, 79 } },
	Vehicle = { image = "", emoji = "🚲", top = { 174, 189, 204 }, bottom = { 95, 113, 134 } },
	Clothing = { image = "", emoji = "👕", top = { 201, 173, 170 }, bottom = { 127, 98, 99 } },
	Accessory = { image = "", emoji = "🧢", top = { 214, 195, 162 }, bottom = { 141, 118, 86 } },
	Furniture = { image = "", emoji = "🛋️", top = { 203, 163, 142 }, bottom = { 128, 89, 74 } },
	PhoneStudio = { image = "", emoji = "📱", top = { 130, 133, 224 }, bottom = { 47, 48, 128 } },
	PhoneStudioWide = { image = "", emoji = "📱", top = { 130, 133, 224 }, bottom = { 47, 48, 128 } },
}

return ShopArt
