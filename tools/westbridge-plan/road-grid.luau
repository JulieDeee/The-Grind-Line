--!strict
-- A drivable-ground grid for checking truck turns on real street shapes (planning only).
-- The ground is sampled every `cell` studs: each cell is drivable or not (kerbs, plots, lamps,
-- signs), and an exact distance transform gives every cell its distance to the nearest
-- non-drivable cell and that cell's name. A truck's clearance is the smallest distance found
-- under its outline, so rounded kerbs, flares and islands are checked exactly as drawn.
--
-- Coordinates: world studs, x east, z south (north is -z), as in truck-sim.luau.

local sim = require("./truck-sim")

local G = {}

local INF = 1e12

export type Grid = {
	x0: number, z0: number, cell: number, nx: number, nz: number,
	d2: { number }, -- squared distance (cells) to the nearest blocked cell centre
	near: { number }, -- index of that cell
	label: { string? }, -- name of a blocked cell
	dist: (self: Grid, x: number, z: number) -> (number, string),
}

-- 1-D squared distance transform (Felzenszwalb & Huttenlocher), with the index of the source.
local function dt1(f: { number }, n: number, d: { number }, src: { number }, v: { number }, zz: { number })
	local k = 1
	v[1] = 1
	zz[1] = -INF
	zz[2] = INF
	for q = 2, n do
		local s
		while true do
			local p = v[k]
			s = ((f[q] + q * q) - (f[p] + p * p)) / (2 * q - 2 * p)
			if s <= zz[k] then
				k -= 1
				if k == 0 then
					break
				end
			else
				break
			end
		end
		k += 1
		v[k] = q
		zz[k] = if k == 1 then -INF else s
		zz[k + 1] = INF
	end
	k = 1
	for q = 1, n do
		while zz[k + 1] < q do
			k += 1
		end
		local p = v[k]
		d[q] = (q - p) * (q - p) + f[p]
		src[q] = p
	end
end

-- Builds a grid over x0..x1, z0..z1. `ground(x, z)` returns nil for drivable ground, or the name
-- of what is there (a kerb, a plot, a lamp...).
function G.new(x0: number, z0: number, x1: number, z1: number, cell: number, ground: (number, number) -> string?): Grid
	local nx = math.ceil((x1 - x0) / cell)
	local nz = math.ceil((z1 - z0) / cell)
	local label: { string? } = table.create(nx * nz)
	local rowD = table.create(nx * nz, INF)
	local rowSrc = table.create(nx * nz, 0)
	-- pass 1: along each row (x)
	local f, d, src, v, zz = table.create(math.max(nx, nz) + 2, INF), table.create(math.max(nx, nz) + 2, 0), table.create(math.max(nx, nz) + 2, 0), table.create(math.max(nx, nz) + 2, 0), table.create(math.max(nx, nz) + 3, 0)
	for j = 1, nz do
		local z = z0 + (j - 0.5) * cell
		for i = 1, nx do
			local x = x0 + (i - 0.5) * cell
			local what = ground(x, z)
			local idx = (j - 1) * nx + i
			if what then
				label[idx] = what
				f[i] = 0
			else
				f[i] = INF
			end
		end
		dt1(f, nx, d, src, v, zz)
		for i = 1, nx do
			local idx = (j - 1) * nx + i
			rowD[idx] = d[i]
			rowSrc[idx] = src[i]
		end
	end
	-- pass 2: down each column (z)
	local d2 = table.create(nx * nz, INF)
	local near = table.create(nx * nz, 0)
	for i = 1, nx do
		for j = 1, nz do
			f[j] = math.min(rowD[(j - 1) * nx + i], INF)
		end
		dt1(f, nz, d, src, v, zz)
		for j = 1, nz do
			local idx = (j - 1) * nx + i
			d2[idx] = d[j]
			local r = src[j]
			near[idx] = (r - 1) * nx + rowSrc[(r - 1) * nx + i]
		end
	end
	local grid = { x0 = x0, z0 = z0, cell = cell, nx = nx, nz = nz, d2 = d2, near = near, label = label } :: any
	-- Distance from (x, z) to the nearest non-drivable ground (<= 0 when on it), and its name.
	function grid.dist(self: Grid, x: number, z: number): (number, string)
		local i = math.floor((x - self.x0) / self.cell) + 1
		local j = math.floor((z - self.z0) / self.cell) + 1
		if i < 1 or j < 1 or i > self.nx or j > self.nz then
			return -1, "the edge of the checked area"
		end
		local idx = (j - 1) * self.nx + i
		local dd = self.d2[idx]
		if dd >= INF then
			return 999, ""
		end
		local n = self.near[idx]
		if dd == 0 then
			return -self.cell * 0.5, self.label[n] or "?"
		end
		-- the gap from the point itself to that cell's square
		local ni = (n - 1) % self.nx
		local nj = (n - 1 - ni) // self.nx
		local cx, cz = self.x0 + (ni + 0.5) * self.cell, self.z0 + (nj + 0.5) * self.cell
		local h = self.cell * 0.5
		local gx, gz = math.max(math.abs(x - cx) - h, 0), math.max(math.abs(z - cz) - h, 0)
		return math.sqrt(gx * gx + gz * gz), self.label[n] or "?"
	end
	return grid :: Grid
end

-- Points along a polygon's edges about every `gap` studs, plus its centre line.
local function samples(poly: { { number } }, gap: number): { { number } }
	local pts = {}
	for i = 1, #poly do
		local a, b = poly[i], poly[i % #poly + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local n = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz) / gap))
		for k = 0, n - 1 do
			table.insert(pts, { a[1] + dx * k / n, a[2] + dz * k / n })
		end
	end
	-- the centre line (front middle to back middle), so a small post under the body is found
	local fm = { (poly[1][1] + poly[2][1]) / 2, (poly[1][2] + poly[2][2]) / 2 }
	local bm = { (poly[3][1] + poly[4][1]) / 2, (poly[3][2] + poly[4][2]) / 2 }
	local dx, dz = bm[1] - fm[1], bm[2] - fm[2]
	local n = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz) / gap))
	for k = 1, n - 1 do
		table.insert(pts, { fm[1] + dx * k / n, fm[2] + dz * k / n })
	end
	return pts
end

-- The smallest clearance along a run, and what it was. Stops early once below `stop`.
function G.clearance(grid: Grid, v: sim.Vehicle, poses: { sim.State }, stop: number?): (number, string)
	local best, what = math.huge, ""
	for _, s in poses do
		for _, poly in sim.bodies(v, s) do
			for _, p in samples(poly, 1.25) do
				local c, w = grid:dist(p[1], p[2])
				if c < best then
					best, what = c, w
					if stop and best < stop then
						return best, what
					end
				end
			end
		end
	end
	return best, what
end

-- Three grids for one place, by what is there (`ground` returns its name and a level):
--   level 2: things that stand up (lamps, signs, posts, fences, walls), kept 1.5 from;
--   level 1: kerbs and grass edges (a sidewalk or verge), never run over;
--   level 0: flush ground a truck only stays off (private aprons, car parks, the oncoming lane).
-- The clearance that counts is the smallest of (gap - its margin), plus 1.5, so 1.5 means clear.
G.MARGINS = { [0] = -0.3, [1] = 0, [2] = 1.5 } -- flush: touching the line is fine (half a cell of grid tolerance)
export type Layers = { grids: { Grid } }

function G.layers(x0: number, z0: number, x1: number, z1: number, cell: number, ground: (number, number) -> (string?, number)): Layers
	local grids = {}
	for lvl = 0, 2 do
		grids[lvl + 1] = G.new(x0, z0, x1, z1, cell, function(x, z)
			local what, level = ground(x, z)
			return if what and level >= lvl then what else nil
		end)
	end
	return { grids = grids }
end

function G.clearance2(L: Layers, v: sim.Vehicle, poses: { sim.State }, stop: number?): (number, string)
	local best, what = math.huge, ""
	for _, s in poses do
		for _, poly in sim.bodies(v, s) do
			for _, p in samples(poly, 1.25) do
				for lvl = 0, 2 do
					local c, w = L.grids[lvl + 1]:dist(p[1], p[2])
					c = c - G.MARGINS[lvl] + 1.5
					if c < best then
						best, what = c, w
					end
				end
				if stop and best < stop then
					return best, what
				end
			end
		end
	end
	return best, what
end

-- A steady turn through `deg` degrees at `frac` of full lock ("L" or "R").
function G.arc(v: sim.Vehicle, dir: string, deg: number, frac: number)
	local kmax = math.tan(v.steer) / v.wb
	local k = kmax * frac
	local delta = math.atan(k * v.wb)
	return { d = math.rad(deg) / k, steer = (if dir == "R" then 1 else -1) * math.deg(delta) }
end

return G
