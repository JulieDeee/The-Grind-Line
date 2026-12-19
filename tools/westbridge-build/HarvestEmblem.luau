--!strict
-- (World Development, 2026-12-19) Harvest Foods' brand mark, in place of the gold keystone it kept
-- from its old name, Keystone Foods (Julie renamed it 2026-12-19 and asked for the branding to
-- follow). Two designs were drawn for her (picture 33, tools/westbridge-plan/harvest-emblem.luau);
-- she chose A, the single ear (2026-12-19). Plain Luau, no Roblox types; Keystone.luau builds
-- DESIGNS[1] from these numbers. It lives in ServerStorage.WestbridgeKit beside Keystone.
--
-- Each design is a list of flat blocks on the wall, in studs for the band's 2.9-tall mark (the
-- keystone's slot, 2.6 wide): u along the wall (to the viewer's right), v up, centred on the slot;
-- w and h the block's size, a its turn in degrees (anticlockwise as seen). Smaller copies scale it.

local E = {}

E.HEIGHT = 2.9 -- the band's mark; the fascia's is 2.0, the reception's 1.6
E.SLOT_W = 2.6 -- the keystone's width

export type Block = { name: string, u: number, v: number, w: number, h: number, a: number }

local BASE = -E.HEIGHT / 2

-- One ear of wheat standing on (0, 0), `pairs` pairs of grains in a herringbone up its stalk and a
-- grain on top: grains lean out 35 degrees, each pair a little above the last, with navy between.
local function ear(pairs: number): { Block }
	local out: { Block } = {}
	local stalk = 1.25
	table.insert(out, { name = "Stalk", u = 0, v = stalk / 2, w = 0.14, h = stalk, a = 0 })
	local step = 0.37
	for k = 1, pairs do
		local v = 1.02 + (k - 1) * step + (4 - pairs) * step
		table.insert(out, { name = "Grain", u = -0.24, v = v, w = 0.30, h = 0.64, a = 35 })
		table.insert(out, { name = "Grain", u = 0.24, v = v, w = 0.30, h = 0.64, a = -35 })
	end
	table.insert(out, { name = "Grain", u = 0, v = 1.02 + 4 * step + 0.08, w = 0.26, h = 0.6, a = 0 })
	return out
end

-- The blocks of `parts`, scaled by s and turned by `deg` about (0, 0), then moved to (du, dv).
local function place(parts: { Block }, s: number, deg: number, du: number, dv: number): { Block }
	local r = math.rad(deg)
	local c, sn = math.cos(r), math.sin(r)
	local out: { Block } = {}
	for _, p in parts do
		local u, v = p.u * s, p.v * s
		table.insert(out, { name = p.name, u = du + u * c - v * sn, v = dv + u * sn + v * c, w = p.w * s, h = p.h * s, a = p.a + deg })
	end
	return out
end

E.DESIGNS = {
	{
		key = "Ear",
		name = "A. A single ear of wheat",
		blocks = place(ear(4), 1, 0, 0, BASE),
		note = "upright and slim, with navy round it",
	},
	{
		key = "Sheaf",
		name = "B. A sheaf: three ears, tied",
		blocks = (function()
			local all: { Block } = {}
			-- the middle ear full height, the side ears smaller and wider apart so the heads don't crowd
			for _, e in { { 32, 0.78 }, { 0, 1.0 }, { -32, 0.78 } } do
				for _, b in place(ear(e[2] < 1 and 3 or 4), e[2], e[1], 0, BASE) do table.insert(all, b) end
			end
			table.insert(all, { name = "Tie", u = 0, v = BASE + 0.42, w = 0.56, h = 0.2, a = 0 })
			return all
		end)(),
		note = "about the keystone's size",
	},
}

-- The keystone it replaces, for the comparison: the core and its two sloping sides.
E.KEYSTONE = { top = 2.6, bottom = 0.64 * 2.6, h = 2.9 }

-- The bounds of a design's blocks (each block's corners): u0, u1, v0, v1.
function E.bounds(blocks: { Block }): (number, number, number, number)
	local u0, u1, v0, v1 = math.huge, -math.huge, math.huge, -math.huge
	for _, b in blocks do
		local r = math.rad(b.a)
		local c, s = math.cos(r), math.sin(r)
		for _, k in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
			local x, y = k[1] * b.w / 2, k[2] * b.h / 2
			local u, v = b.u + x * c - y * s, b.v + x * s + y * c
			u0, u1, v0, v1 = math.min(u0, u), math.max(u1, u), math.min(v0, v), math.max(v1, v)
		end
	end
	return u0, u1, v0, v1
end

return E
