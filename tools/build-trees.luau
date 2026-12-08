-- Grows realistic tree meshes from code and writes them as OBJ files for Roblox Studio's 3D Importer.
--
--   lune run tools/build-trees          -- writes assets/trees/<Species>.obj
--
-- Each tree is a branching skeleton (trunk -> limbs -> branches -> twigs) turned into tapered bark
-- tubes, plus thousands of individual leaves (needle sprays for the pine). Every OBJ has separate
-- objects so each imports as its own MeshPart and can get its own color and material in Roblox:
--   Bark, LeavesSun (outer, lit), LeavesShade (inner), and BarkMarks on the birch.
-- Units are studs, Y up, trunk base at the origin. Seeds are fixed, so output is identical each run.

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local MAX_TRIS = 20000 -- Roblox's per-mesh triangle limit

----------------------------------------------------------------------------------------------------
-- Vector math on {x, y, z} tables
----------------------------------------------------------------------------------------------------
type Vec = { number }

local function vec(x: number, y: number, z: number): Vec
	return { x, y, z }
end
local function add(a: Vec, b: Vec): Vec
	return { a[1] + b[1], a[2] + b[2], a[3] + b[3] }
end
local function sub(a: Vec, b: Vec): Vec
	return { a[1] - b[1], a[2] - b[2], a[3] - b[3] }
end
local function mul(a: Vec, s: number): Vec
	return { a[1] * s, a[2] * s, a[3] * s }
end
local function dot(a: Vec, b: Vec): number
	return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end
local function cross(a: Vec, b: Vec): Vec
	return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] }
end
local function len(a: Vec): number
	return math.sqrt(dot(a, a))
end
local function norm(a: Vec): Vec
	local l = len(a)
	return if l > 1e-9 then mul(a, 1 / l) else vec(0, 1, 0)
end
local function lerp(a: Vec, b: Vec, t: number): Vec
	return add(a, mul(sub(b, a), t))
end
-- Rotate v around unit axis k by angle (Rodrigues).
local function rotate(v: Vec, k: Vec, angle: number): Vec
	local c, s = math.cos(angle), math.sin(angle)
	return add(add(mul(v, c), mul(cross(k, v), s)), mul(k, dot(k, v) * (1 - c)))
end
local function perpendicular(d: Vec): Vec
	if math.abs(d[2]) < 0.9 then
		return norm(cross(d, vec(0, 1, 0)))
	end
	return norm(cross(d, vec(1, 0, 0)))
end

local UP = vec(0, 1, 0)

local function rng(seed: number): (lo: number, hi: number) -> number
	local state = seed % 2147483646 + 1
	return function(lo: number, hi: number): number
		state = (state * 16807) % 2147483647
		return lo + (state / 2147483647) * (hi - lo)
	end
end

local function randomUnit(r): Vec
	local z = r(-1, 1)
	local a = r(0, math.pi * 2)
	local s = math.sqrt(1 - z * z)
	return vec(s * math.cos(a), z, s * math.sin(a))
end

----------------------------------------------------------------------------------------------------
-- Mesh groups: parallel arrays of position / normal / uv, and triangles indexing them.
----------------------------------------------------------------------------------------------------
type Group = { name: string, pos: { Vec }, nrm: { Vec }, uv: { { number } }, tris: { { number } } }

local function newGroup(name: string): Group
	return { name = name, pos = {}, nrm = {}, uv = {}, tris = {} }
end

local function addVertex(g: Group, p: Vec, n: Vec, u: number, v: number): number
	table.insert(g.pos, p)
	table.insert(g.nrm, n)
	table.insert(g.uv, { u, v })
	return #g.pos
end

local function addTri(g: Group, a: number, b: number, c: number)
	table.insert(g.tris, { a, b, c })
end

-- Tapered tube along a polyline. Rings use parallel-transported frames so the tube doesn't twist.
-- UVs are in units of 4 studs so Roblox's bark material tiles at a sensible size.
local function tube(g: Group, pts: { Vec }, radii: { number }, sides: number)
	local n = #pts
	local frameN: Vec = perpendicular(norm(sub(pts[2], pts[1])))
	local rings = {}
	local dist = 0
	for i = 1, n do
		local t: Vec
		if i == 1 then
			t = norm(sub(pts[2], pts[1]))
		elseif i == n then
			t = norm(sub(pts[n], pts[n - 1]))
		else
			t = norm(sub(pts[i + 1], pts[i - 1]))
		end
		if i > 1 then
			dist += len(sub(pts[i], pts[i - 1]))
		end
		frameN = norm(sub(frameN, mul(t, dot(frameN, t))))
		local b = cross(t, frameN)
		local circumference = 2 * math.pi * radii[i]
		local ring = {}
		for s = 0, sides do
			local a = s / sides * math.pi * 2
			local dir = add(mul(frameN, math.cos(a)), mul(b, math.sin(a)))
			ring[s] = addVertex(
				g,
				add(pts[i], mul(dir, radii[i])),
				dir,
				s / sides * math.max(circumference, 0.5) / 4,
				dist / 4
			)
		end
		rings[i] = ring
	end
	-- Counter-clockwise seen from outside.
	for i = 1, n - 1 do
		for s = 0, sides - 1 do
			local a, b2 = rings[i][s], rings[i][s + 1]
			local c, d = rings[i + 1][s + 1], rings[i + 1][s]
			addTri(g, a, b2, c)
			addTri(g, a, c, d)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Tree growth
----------------------------------------------------------------------------------------------------
type Level = {
	children: number, -- child branches spawned along this branch
	childStart: number, -- 0..1, how far along before children start
	angle: { number }, -- min/max angle of children from this branch's direction (degrees)
	lengthRatio: number, -- child length relative to this branch
	radiusRatio: number,
	sides: number,
	segLen: number,
	wobble: number, -- random bend per segment
	tropism: number, -- + bends toward the sky, - droops
	leader: boolean?, -- one child continues the branch upward from its tip
}

type Species = {
	name: string,
	seed: number,
	trunkLength: number,
	trunkRadius: number,
	flare: number, -- root flare multiplier at ground level
	levels: { Level },
	shape: ((t: number) -> number)?, -- multiplier on trunk-child length by height along the trunk
	leafFromDepth: number, -- branches at this depth and deeper carry leaves
	leafDensity: number, -- leaves per stud of branch
	leafSize: { number }, -- length, width
	leafSpread: number,
	needles: boolean?,
	maxLeaves: number,
	birchMarks: boolean?,
	topTuft: number?, -- top fraction of the trunk that also carries leaves (conifer tip)
}

type Leaf = { base: Vec, along: Vec, side: Vec, l: number, w: number }

local function growTree(sp: Species)
	local r = rng(sp.seed)
	local bark = newGroup("Bark")
	local leaves: { Leaf } = {}
	local trunkPts: { Vec } = {}
	local trunkRadii: { number } = {}

	local function pointAt(pts: { Vec }, radii: { number }, t: number): (Vec, Vec, number)
		local f = t * (#pts - 1)
		local i = math.clamp(math.floor(f) + 1, 1, #pts - 1)
		local frac = f - (i - 1)
		return lerp(pts[i], pts[i + 1], frac),
			norm(sub(pts[i + 1], pts[i])),
			radii[i] + (radii[i + 1] - radii[i]) * frac
	end

	local function addLeaf(p: Vec, branchDir: Vec)
		local l = sp.leafSize[1] * r(0.75, 1.25)
		local w = sp.leafSize[2] * r(0.75, 1.25)
		local along
		if sp.needles then
			-- Needles splay out from the twig, slightly forward
			along = norm(add(add(mul(randomUnit(r), 0.55), mul(branchDir, 1)), vec(0, -0.3, 0)))
		else
			-- Leaves hang outward and a little down from the twig
			along = norm(add(add(randomUnit(r), mul(branchDir, 0.4)), vec(0, -0.35, 0)))
		end
		-- Blade faces mostly toward the sky, rotated randomly around its own axis
		local faceUp = norm(sub(UP, mul(along, dot(UP, along))))
		local bladeN = rotate(faceUp, along, r(-1.1, 1.1))
		local side = norm(cross(bladeN, along))
		table.insert(leaves, { base = p, along = along, side = side, l = l, w = w })
	end

	local function branch(start: Vec, dir: Vec, length: number, r0: number, depth: number)
		local lv = sp.levels[depth]
		local segs = math.max(2, math.ceil(length / lv.segLen))
		local pts, radii = { start }, { r0 }
		local p, d = start, dir
		local rEnd = if depth == #sp.levels then 0.03 else r0 * 0.55
		for i = 1, segs do
			d = norm(add(add(d, mul(randomUnit(r), lv.wobble)), mul(UP, lv.tropism)))
			p = add(p, mul(d, length / segs))
			table.insert(pts, p)
			table.insert(radii, r0 + (rEnd - r0) * (i / segs))
		end
		-- Close the end with a short point so no open tube end shows
		if rEnd > 0.04 then
			table.insert(pts, add(p, mul(d, math.min(rEnd * 1.5, 0.6))))
			table.insert(radii, 0.02)
		end
		if depth == 1 then
			-- Root flare: widen the bottom of the trunk (easing in over two rings) and sink it below ground
			radii[1] = r0 * sp.flare
			radii[2] = r0 * (1 + (sp.flare - 1) * 0.3)
			table.insert(pts, 1, sub(start, vec(0, 0.6, 0)))
			table.insert(radii, 1, r0 * sp.flare * 1.05)
			trunkPts, trunkRadii = pts, radii
		end
		tube(bark, pts, radii, lv.sides)

		if depth < #sp.levels then
			for k = 1, lv.children do
				local t = lv.childStart + (1 - lv.childStart) * ((k - 0.5) / lv.children + r(-0.04, 0.04))
				t = math.clamp(t, 0.05, 0.98)
				local at, pd, rad = pointAt(pts, radii, t)
				local around = k * 2.39996 + r(-0.3, 0.3) -- golden angle around the parent
				local axis = rotate(perpendicular(pd), pd, around)
				local childDir = rotate(pd, axis, math.rad(r(lv.angle[1], lv.angle[2])))
				local childLen = length * lv.lengthRatio * r(0.8, 1.15)
				if depth == 1 and sp.shape then
					childLen *= sp.shape(t)
				end
				branch(at, childDir, childLen, math.max(rad * lv.radiusRatio, 0.04), depth + 1)
			end
			if lv.leader then
				local tip, tipDir, rad = pointAt(pts, radii, 1)
				local leadDir = rotate(tipDir, perpendicular(tipDir), math.rad(r(5, 15)))
				branch(
					sub(tip, mul(tipDir, 0.1)),
					leadDir,
					length * lv.lengthRatio * 1.1,
					math.max(rad * 1.3, 0.05),
					depth + 1
				)
			end
		end

		local from = if depth >= sp.leafFromDepth
			then 0.2
			elseif depth == 1 and sp.topTuft then 1 - sp.topTuft
			else nil
		if from then
			local count = math.floor(length * (1 - from) / 0.8 * sp.leafDensity)
			for _ = 1, count do
				local at, pd = pointAt(pts, radii, r(from, 1))
				addLeaf(add(at, mul(randomUnit(r), sp.leafSpread * r(0.2, 1))), pd)
			end
		end
	end

	branch(vec(0, 0, 0), norm(vec(r(-0.05, 0.05), 1, r(-0.05, 0.05))), sp.trunkLength, sp.trunkRadius, 1)

	-- Keep within the triangle budget by thinning evenly.
	if #leaves > sp.maxLeaves then
		local kept = {}
		local step = #leaves / sp.maxLeaves
		for i = 1, sp.maxLeaves do
			table.insert(kept, leaves[math.floor((i - 1) * step) + 1])
		end
		leaves = kept
	end

	-- Canopy center and radius, for soft "volume" normals and the sun/shade split.
	local minV, maxV = vec(math.huge, math.huge, math.huge), vec(-math.huge, -math.huge, -math.huge)
	for _, lf in leaves do
		for a = 1, 3 do
			minV[a] = math.min(minV[a], lf.base[a])
			maxV[a] = math.max(maxV[a], lf.base[a])
		end
	end
	local center = lerp(minV, maxV, 0.5)
	local radius = math.max(maxV[1] - minV[1], maxV[3] - minV[3], maxV[2] - minV[2]) / 2

	-- Outer and higher leaves are "sun" leaves (lighter green in Roblox), the rest "shade". Ranked so
	-- the split is about even whatever the crown shape.
	local scores = {}
	for i, lf in leaves do
		local rel = sub(lf.base, center)
		scores[i] = len(rel) / radius * 0.6 + rel[2] / radius * 0.4 + r(-0.15, 0.15)
	end
	local sorted = table.clone(scores)
	table.sort(sorted)
	local cutoff = sorted[math.max(1, math.floor(#sorted * 0.5))]

	local sun, shade = newGroup("LeavesSun"), newGroup("LeavesShade")
	for i, lf in leaves do
		local rel = sub(lf.base, center)
		local out = norm(rel)
		-- Foliage normals point out of the canopy (and up), so the crown shades like a soft volume
		-- instead of thousands of flat cards.
		local n = norm(add(mul(out, 0.75), mul(UP, 0.45)))
		local g = if scores[i] > cutoff then sun else shade
		local b, a, s = lf.base, lf.along, lf.side
		if sp.needles then
			-- Thin triangle, both sides
			local v1 = addVertex(g, add(b, mul(s, lf.w / 2)), n, 0, 0)
			local v2 = addVertex(g, sub(b, mul(s, lf.w / 2)), n, 1, 0)
			local v3 = addVertex(g, add(b, mul(a, lf.l)), n, 0.5, 1)
			addTri(g, v1, v2, v3)
			addTri(g, v1, v3, v2)
		else
			-- Diamond leaf: stem end, two sides at 40%, tip. Both sides.
			local mid = add(b, mul(a, lf.l * 0.4))
			local v1 = addVertex(g, b, n, 0.5, 0)
			local v2 = addVertex(g, add(mid, mul(s, lf.w / 2)), n, 0, 0.4)
			local v3 = addVertex(g, add(b, mul(a, lf.l)), n, 0.5, 1)
			local v4 = addVertex(g, sub(mid, mul(s, lf.w / 2)), n, 1, 0.4)
			addTri(g, v1, v2, v3)
			addTri(g, v1, v3, v4)
			addTri(g, v1, v3, v2)
			addTri(g, v1, v4, v3)
		end
	end

	local groups = { bark, sun, shade }

	if sp.birchMarks then
		-- Dark horizontal lenticels and patches on the white bark, sitting just off the surface.
		local marks = newGroup("BarkMarks")
		local trunkTop = trunkPts[#trunkPts][2]
		for _ = 1, 140 do
			local h = r(0.3, trunkTop * 0.95)
			local ti = 1
			while ti < #trunkPts - 1 and trunkPts[ti + 1][2] < h do
				ti += 1
			end
			local p0, p1 = trunkPts[ti], trunkPts[ti + 1]
			local frac = math.clamp((h - p0[2]) / math.max(p1[2] - p0[2], 1e-6), 0, 1)
			local c = lerp(p0, p1, frac)
			local rad = trunkRadii[ti] + (trunkRadii[ti + 1] - trunkRadii[ti]) * frac
			local ang = r(0, math.pi * 2)
			local halfW = r(0.08, 0.35) -- half-angle around the trunk
			local hgt = if r(0, 1) < 0.8 then r(0.05, 0.14) else r(0.3, 0.7)
			local steps = 4
			local lo, hi = {}, {}
			for k = 0, steps do
				local a2 = ang - halfW + (2 * halfW) * k / steps
				local dir = vec(math.cos(a2), 0, math.sin(a2))
				lo[k] = addVertex(marks, add(c, mul(dir, rad * 1.03)), dir, 0, 0)
				hi[k] = addVertex(marks, add(add(c, mul(dir, rad * 1.03)), vec(0, hgt, 0)), dir, 0, 1)
			end
			for k = 0, steps - 1 do
				-- Angle increases counter-clockwise seen from above; this winding faces outward.
				addTri(marks, lo[k], hi[k + 1], lo[k + 1])
				addTri(marks, lo[k], hi[k], hi[k + 1])
			end
		end
		table.insert(groups, marks)
	end

	return groups, #leaves
end

----------------------------------------------------------------------------------------------------
-- Species
----------------------------------------------------------------------------------------------------
local SPECIES: { Species } = {
	{
		-- Rounded street/yard tree
		name = "Maple",
		seed = 4242,
		trunkLength = 11,
		trunkRadius = 0.85,
		flare = 1.4,
		levels = {
			{
				children = 7,
				childStart = 0.5,
				angle = { 35, 60 },
				lengthRatio = 0.75,
				radiusRatio = 0.6,
				sides = 10,
				segLen = 1.4,
				wobble = 0.06,
				tropism = 0.04,
				leader = true,
			},
			{
				children = 6,
				childStart = 0.25,
				angle = { 30, 55 },
				lengthRatio = 0.55,
				radiusRatio = 0.6,
				sides = 7,
				segLen = 1.2,
				wobble = 0.15,
				tropism = 0.06,
			},
			{
				children = 4,
				childStart = 0.25,
				angle = { 30, 60 },
				lengthRatio = 0.6,
				radiusRatio = 0.6,
				sides = 5,
				segLen = 1,
				wobble = 0.2,
				tropism = 0.02,
			},
			{
				children = 0,
				childStart = 1,
				angle = { 0, 0 },
				lengthRatio = 0,
				radiusRatio = 0,
				sides = 4,
				segLen = 0.8,
				wobble = 0.25,
				tropism = -0.02,
			},
		},
		shape = function(t)
			return 0.75 + 0.35 * math.sin(math.pi * math.clamp((t - 0.4) / 0.6, 0, 1))
		end,
		leafFromDepth = 3,
		leafDensity = 9,
		leafSize = { 1.3, 1 },
		leafSpread = 1,
		maxLeaves = 4200,
	},
	{
		-- Broad, spreading, gnarled
		name = "Oak",
		seed = 777,
		trunkLength = 10,
		trunkRadius = 1,
		flare = 1.4,
		levels = {
			{
				children = 6,
				childStart = 0.62,
				angle = { 45, 70 },
				lengthRatio = 0.9,
				radiusRatio = 0.62,
				sides = 10,
				segLen = 1.3,
				wobble = 0.12,
				tropism = 0.06,
				leader = true,
			},
			{
				children = 6,
				childStart = 0.2,
				angle = { 30, 55 },
				lengthRatio = 0.5,
				radiusRatio = 0.6,
				sides = 7,
				segLen = 1.1,
				wobble = 0.25,
				tropism = 0.09,
			},
			{
				children = 4,
				childStart = 0.25,
				angle = { 30, 65 },
				lengthRatio = 0.6,
				radiusRatio = 0.6,
				sides = 5,
				segLen = 0.9,
				wobble = 0.3,
				tropism = 0.03,
			},
			{
				children = 0,
				childStart = 1,
				angle = { 0, 0 },
				lengthRatio = 0,
				radiusRatio = 0,
				sides = 4,
				segLen = 0.8,
				wobble = 0.3,
				tropism = -0.02,
			},
		},
		leafFromDepth = 3,
		leafDensity = 9,
		leafSize = { 1.2, 1 },
		leafSpread = 1,
		maxLeaves = 4200,
	},
	{
		-- Slender white trunk, upward branches, fine drooping twigs, small airy leaves
		name = "Birch",
		seed = 9001,
		trunkLength = 20,
		trunkRadius = 0.5,
		flare = 1.35,
		levels = {
			{
				children = 9,
				childStart = 0.4,
				angle = { 25, 40 },
				lengthRatio = 0.4,
				radiusRatio = 0.55,
				sides = 9,
				segLen = 1.4,
				wobble = 0.05,
				tropism = 0.03,
				leader = true,
			},
			{
				children = 5,
				childStart = 0.2,
				angle = { 30, 50 },
				lengthRatio = 0.6,
				radiusRatio = 0.6,
				sides = 6,
				segLen = 1,
				wobble = 0.15,
				tropism = 0.02,
			},
			{
				children = 0,
				childStart = 1,
				angle = { 0, 0 },
				lengthRatio = 0,
				radiusRatio = 0,
				sides = 4,
				segLen = 0.7,
				wobble = 0.2,
				tropism = -0.12,
			},
		},
		shape = function(t)
			return 1.2 - 0.6 * t
		end,
		leafFromDepth = 2,
		leafDensity = 13,
		leafSize = { 0.9, 0.7 },
		leafSpread = 0.8,
		maxLeaves = 4000,
		birchMarks = true,
	},
	{
		-- Conical evergreen: straight trunk, whorls of drooping branches, needle sprays
		name = "Pine",
		seed = 31337,
		trunkLength = 30,
		trunkRadius = 0.75,
		flare = 1.5,
		levels = {
			{
				children = 34,
				childStart = 0.18,
				angle = { 78, 100 },
				lengthRatio = 0.3,
				radiusRatio = 0.45,
				sides = 10,
				segLen = 1.5,
				wobble = 0.01,
				tropism = 0.005,
			},
			{
				children = 9,
				childStart = 0.1,
				angle = { 35, 65 },
				lengthRatio = 0.45,
				radiusRatio = 0.6,
				sides = 5,
				segLen = 0.9,
				wobble = 0.1,
				tropism = -0.04,
			},
			{
				children = 0,
				childStart = 1,
				angle = { 0, 0 },
				lengthRatio = 0,
				radiusRatio = 0,
				sides = 4,
				segLen = 0.7,
				wobble = 0.1,
				tropism = -0.04,
			},
		},
		shape = function(t)
			return math.max(1.35 * (1 - t), 0.15) + 0.1
		end,
		leafFromDepth = 2,
		leafDensity = 40,
		leafSize = { 1.05, 0.3 },
		leafSpread = 0.6,
		needles = true,
		maxLeaves = 16000,
		topTuft = 0.22,
	},
}

----------------------------------------------------------------------------------------------------
-- OBJ output
----------------------------------------------------------------------------------------------------
local function writeObj(path: string, groups: { Group })
	local out = { "# Generated by tools/build-trees.luau. Units: studs, Y up." }
	local base = 0
	for _, g in groups do
		table.insert(out, `o {g.name}`)
		table.insert(out, `g {g.name}`)
		for i = 1, #g.pos do
			local p, n, uv = g.pos[i], g.nrm[i], g.uv[i]
			table.insert(out, string.format("v %.3f %.3f %.3f", p[1], p[2], p[3]))
			table.insert(out, string.format("vn %.3f %.3f %.3f", n[1], n[2], n[3]))
			table.insert(out, string.format("vt %.3f %.3f", uv[1], uv[2]))
		end
		for _, t in g.tris do
			local a, b, c = t[1] + base, t[2] + base, t[3] + base
			table.insert(out, `f {a}/{a}/{a} {b}/{b}/{b} {c}/{c}/{c}`)
		end
		base += #g.pos
	end
	fs.writeFile(path, table.concat(out, "\n") .. "\n")
end

if not fs.isDir("assets/trees") then
	fs.writeDir("assets/trees")
end
-- Bounding box of each mesh object, in OBJ units. Roblox re-centers an uploaded mesh on its bounding
-- box, so tools/build-map needs these to put each piece back in place around the trunk base.
local bounds = {}
for _, sp in SPECIES do
	local groups, leafCount = growTree(sp)
	local summary = {}
	local entry = { trunkRadius = sp.trunkRadius, groups = {} }
	bounds[sp.name] = entry
	local minY, maxY, maxR = math.huge, -math.huge, 0
	for _, g in groups do
		assert(#g.tris <= MAX_TRIS, `{sp.name}.{g.name} has {#g.tris} triangles (limit {MAX_TRIS})`)
		if g.name == "Bark" or g.name == "BarkMarks" then
			-- Single-sided surfaces must wind counter-clockwise seen from outside (Roblox culls back faces).
			local flipped = 0
			for _, t in g.tris do
				local a, b, c = g.pos[t[1]], g.pos[t[2]], g.pos[t[3]]
				local n = add(add(g.nrm[t[1]], g.nrm[t[2]]), g.nrm[t[3]])
				if dot(cross(sub(b, a), sub(c, a)), n) < 0 then
					flipped += 1
				end
			end
			assert(flipped <= #g.tris * 0.01, `{sp.name}.{g.name}: {flipped} of {#g.tris} faces point inward`)
		end
		table.insert(summary, `{g.name} {#g.tris}`)
		local lo, hi = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
		for _, p in g.pos do
			minY, maxY = math.min(minY, p[2]), math.max(maxY, p[2])
			maxR = math.max(maxR, math.sqrt(p[1] * p[1] + p[3] * p[3]))
			for a = 1, 3 do
				lo[a], hi[a] = math.min(lo[a], p[a]), math.max(hi[a], p[a])
			end
		end
		local function round(n: number): number
			return math.floor(n * 1000 + 0.5) / 1000
		end
		entry.groups[g.name] = {
			center = { round((lo[1] + hi[1]) / 2), round((lo[2] + hi[2]) / 2), round((lo[3] + hi[3]) / 2) },
			size = { round(hi[1] - lo[1]), round(hi[2] - lo[2]), round(hi[3] - lo[3]) },
		}
	end
	local path = `assets/trees/{sp.name}.obj`
	writeObj(path, groups)
	print(
		string.format(
			"wrote %s  height %.1f  crown width %.1f  leaves %d  tris: %s",
			path,
			maxY - minY,
			maxR * 2,
			leafCount,
			table.concat(summary, ", ")
		)
	)
end
fs.writeFile("assets/trees/bounds.json", serde.encode("json", bounds, true))
print("wrote assets/trees/bounds.json")
