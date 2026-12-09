--!strict
-- Soft shading where surfaces meet: walls and ground, under eaves and porch roofs, inside window
-- recesses. Roblox lights each surface on its own (no bounced light), so these corners come out
-- flat; a faint dark fade gives them the depth real light would. The fade image is
-- tools/textures/make-shade.luau (dark at its top edge, clear at the bottom).

local Shade = {}

Shade.Image = "rbxassetid://85368992150566"

-- A shading strip lying on a surface.
--   center: middle of the strip, on the surface
--   normal: the way the surface faces (the strip is seen from this side)
--   toDark: points from the clear edge toward the dark edge (along the surface)
--   width: size across; length: size from the dark edge to the clear edge
--   strength: 0..1
function Shade.strip(
	parent: Instance,
	center: Vector3,
	normal: Vector3,
	toDark: Vector3,
	width: number,
	length: number,
	strength: number?
): BasePart
	local z = -normal.Unit
	local y = toDark.Unit
	local x = y:Cross(z)
	local p = Instance.new("Part")
	p.Name = "Shade"
	p.Size = Vector3.new(width, length, 0.02)
	p.CFrame = CFrame.fromMatrix(center + normal.Unit * 0.03, x, y, z)
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	local d = Instance.new("Decal")
	d.Texture = Shade.Image
	d.Face = Enum.NormalId.Front
	d.Transparency = 1 - (strength or 0.5)
	d.Parent = p
	p.Parent = parent
	return p
end

-- Shading for a box-shaped house in its own frame (front at -Z): along the ground, up the
-- foundation, under the side eaves and the gable bands.
--   f: the house's frame; hw, hd: half width and depth of the foundation; top: wall top
--   gaps: front-wall x ranges where something else (a porch) meets the ground instead
function Shade.house(parent: Instance, f: CFrame, hw: number, hd: number, top: number, gaps: { { number } }?)
	local up = Vector3.new(0, 1, 0)
	local function strip(c: Vector3, n: Vector3, d: Vector3, w: number, l: number, s: number)
		Shade.strip(parent, f * c, f:VectorToWorldSpace(n), f:VectorToWorldSpace(d), w, l, s)
	end
	-- the four sides as (outward normal, along, half length, distance out)
	local sides = {
		{ Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), hw, hd },
		{ Vector3.new(0, 0, 1), Vector3.new(1, 0, 0), hw, hd },
		{ Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), hd, hw },
		{ Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), hd, hw },
	}
	for i, s in sides do
		local n, along, half, out = s[1], s[2], s[3], s[4]
		local spans = { { -half, half } }
		if i == 1 and gaps then
			-- split the front around the gaps
			spans = {}
			local from = -half
			for _, g in gaps do
				if g[1] > from then
					table.insert(spans, { from, g[1] })
				end
				from = math.max(from, g[2])
			end
			if from < half then
				table.insert(spans, { from, half })
			end
		end
		for _, sp in spans do
			local mid = along * ((sp[1] + sp[2]) / 2) + n * out
			local w = sp[2] - sp[1]
			-- on the ground, fading away from the wall
			strip(mid + n * 1.6 + Vector3.new(0, 0.02, 0), up, -n, w, 3.2, 0.42)
			-- up the foundation, darkest at the ground
			strip(mid + Vector3.new(0, 0.6, 0), n, -up, w, 1.2, 0.35)
		end
		-- under the eaves (sides) and the gable bands (front and back)
		local wallOut = out - 0.1
		local eave = if i >= 3 then top - 1.1 else top - 0.5
		strip(along * 0 + n * wallOut + Vector3.new(0, eave - 1.4, 0), n, up, half * 2, 2.8, 0.4)
	end
end

-- Under a porch roof on the wall behind it: x0..x1 along the front wall, ceiling height y.
function Shade.porch(parent: Instance, f: CFrame, x0: number, x1: number, wallZ: number, y: number)
	Shade.strip(
		parent,
		f * Vector3.new((x0 + x1) / 2, y - 1.6, wallZ),
		f:VectorToWorldSpace(Vector3.new(0, 0, -1)),
		f:VectorToWorldSpace(Vector3.new(0, 1, 0)),
		x1 - x0,
		3.2,
		0.45
	)
end

return Shade
