--!nocheck
-- (Milestone 12.3) Shared hospitality pieces for Westbridge's restaurants, caterers, hospitality
-- businesses and event venues. Grind Line Test ONLY: it lives in ServerStorage.WestbridgeKit beside
-- WB and runs inside the kit clone (README.md). Nothing here is synced by Rojo or reaches the live
-- game.
--
-- The approved tableware (2026-12-16, first used at The Copper Spoon, the visual quality benchmark
-- for hospitality businesses): five Studio-generated models, stored once in
-- ServerStorage.GrindLineAssets.Tableware and reused everywhere, so every copy shares one mesh:
--   TablewareGoblet  a water goblet: a rounded, slightly tapered bowl with a rim, a short stem and a
--                    round foot (0.30 across, 0.60 tall); one piece, so it can't come apart
--   TablewareFlute   a champagne flute: a tall, narrow, gently tapered bowl with a rim, a slender
--                    stem and a round foot (0.21 across, 0.72 tall); one piece
--   TablewareFork    a dinner fork with four tines (0.62 long), lying flat, tines toward -Z
--   TablewareKnife   a dinner knife with a rounded blade (0.68 long), lying flat, blade toward -Z
--   TablewareSpoon   a dessert spoon (0.55 long), lying flat, bowl toward -Z
-- The glasses carry no image: clear glass, a little frosted so the table's colour doesn't tint them
-- (the look is set on the stored models).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)

local Hospitality = {}
local V, rgb = WB.V, WB.rgb

Hospitality.TABLEWARE = {
	goblet = "TablewareGoblet",
	flute = "TablewareFlute",
	fork = "TablewareFork",
	knife = "TablewareKnife",
	spoon = "TablewareSpoon",
}

local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
local SHARED = ASSETS and ASSETS:FindFirstChild("Tableware")

-- A model from GrindLineAssets (the shared Tableware folder first), its base centred at `at`, its
-- front (-Z) facing `facing`. mode: "solid" (collides), "soft" (walk-through), "tiny" (walk-through,
-- no shadow). `fit`: scale it instead so its widest side is that many studs.
function Hospitality.prop(parent, kind, at, facing, scale, mode, fit)
	local src = (SHARED and SHARED:FindFirstChild(kind)) or (ASSETS and ASSETS:FindFirstChild(kind))
	if not src then
		warn("[Hospitality] missing asset " .. kind)
		return nil
	end
	local m = src:Clone()
	if fit then
		local _, s0 = m:GetBoundingBox()
		scale = fit / math.max(s0.X, s0.Z)
	end
	if scale and scale ~= 1 then m:ScaleTo(m:GetScale() * scale) end
	local boxCF, size = m:GetBoundingBox()
	local off = m:GetPivot():ToObjectSpace(boxCF)
	m:PivotTo(CFrame.lookAt(at, at + facing) * CFrame.new(0, size.Y / 2, 0) * off:Inverse())
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = mode == "solid"
			d.CanTouch = false
			if mode == "tiny" then d.CastShadow = false end
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m
end

local function deco(c)
	return { color = c, finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
end

Hospitality.Look = {
	charger = { color = rgb(212, 172, 92), finish = Build.Finish.Metal, collide = false, shadow = false }, -- gold
	china = deco(rgb(250, 250, 248)), -- white porcelain
	well = deco(rgb(242, 242, 240)), -- the plate's well, a shade deeper so the rim reads
	napkin = rgb(250, 247, 238), -- ivory cloth
}
local LOOK = Hospitality.Look

-- The approved place setting (2026-12-16), laid as at a fine-dining table on a table top at height
-- `y`, centred at `at` (its y ignored), for a guest facing `dir` (toward the table's middle). In the
-- setting's frame -Z points across the table and +X to the guest's right:
--   a charger and a porcelain plate with a rim; `opts.dish`, a plated dish model, in the well;
--   the cloth napkin folded beside the fork, the fork to the left, the knife to the right;
--   the dessert spoon above the plate, its bowl to the left;
--   the water goblet above the knife, the champagne flute to its right and nearer the guest: both
--   above and to the right of the plate (off a runner), standing flush on the table.
-- The setting takes 2.4 by 1.6 of the table (the napkin's outer edge to the flute).
-- opts: charger and china (looks), napkin (a colour), dish (an asset name), dishFit (default 0.56); noFlute (no
-- champagne flute: Piazza Kitchen's trattoria tables) and napkinOnPlate (the napkin folded on the plate, not beside
-- the fork), both added for Restaurant Row (2027-01-01) and changing nothing where they're left out.
function Hospitality.placeSetting(parent, at, y, dir, opts)
	opts = opts or {}
	local m = WB.model(parent, "PlaceSetting")
	local c = V(at.X, y, at.Z)
	local f = CFrame.lookAt(c, c + dir)
	WB.disc(m, "Charger", c, 0.6, y, y + 0.04, opts.charger or LOOK.charger)
	WB.disc(m, "Plate", c, 0.47, y + 0.04, y + 0.08, opts.china or LOOK.china)
	WB.disc(m, "Well", c, 0.3, y + 0.08, y + 0.085, LOOK.well)
	if opts.dish then Hospitality.prop(m, opts.dish, c + V(0, 0.085, 0), -dir, nil, "tiny", opts.dishFit or 0.56) end
	local nap = deco(opts.napkin or LOOK.napkin)
	if opts.napkinOnPlate then
		-- (Restaurant Row, 2027-01-01) folded on the plate, so two settings side by side fit a table for four
		Build.part(m, "Napkin", V(0.62, 0.05, 0.36), f * CFrame.new(0, 0.11, 0.04), nap)
		Build.part(m, "NapkinFold", V(0.62, 0.03, 0.16), f * CFrame.new(0, 0.15, -0.02), deco(nap.color:Lerp(Color3.new(1, 1, 1), 0.25)))
	else
		Build.part(m, "Napkin", V(0.3, 0.04, 0.54), f * CFrame.new(-1.08, 0.02, 0), nap)
		Build.part(m, "NapkinFold", V(0.2, 0.025, 0.54), f * CFrame.new(-1.03, 0.052, 0), deco(nap.color:Lerp(Color3.new(1, 1, 1), 0.25)))
	end
	local T = Hospitality.TABLEWARE
	local function laid(kind, x, z, lift, facing)
		return Hospitality.prop(m, kind, (f * CFrame.new(x, lift or 0, z)).Position, facing or f.LookVector, nil, "tiny")
	end
	laid(T.fork, -0.8, 0.02)
	laid(T.knife, 0.8, 0.02)
	laid(T.spoon, 0, -0.74, 0.021, -f.RightVector)
	laid(T.goblet, 0.86, -0.5)
	if not opts.noFlute then laid(T.flute, 1.12, -0.27) end
	return m
end

return Hospitality
