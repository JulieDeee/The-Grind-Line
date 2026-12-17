--!nocheck
-- (Milestone 12.3, 2026-12-17) The shared stair builder. Every Westbridge building, and the towns
-- after it, builds its stairs with this, so each stair is built the way a real one is. Grind Line
-- Test ONLY: it lives in ServerStorage.WestbridgeKit beside WB and runs inside the kit clone
-- (README.md). Nothing here is synced by Rojo or reaches the live game.
--
-- Why it exists: until now each building drew its own stair, and the usual way was a solid step
-- block for every step, stacked from the floor (Lakeside's first stair, the Copper Spoon's back
-- stair). From the side that reads as one wooden mass with a handrail floating beside it, and the
-- open sides had no guard. Lakeside's review found it (2026-12-17); the academy's feature stair had
-- its own problems the same week.
--
-- A flight (Stairs.flight) is built like a real one:
--   oak treads, each with a nosing over the riser below, and painted risers, between two stringers;
--   underneath, either a sloping plastered soffit (under = "open": the space below stays open; close
--   off any part of it lower than STD.headroom, a stair cupboard, with Stairs.spandrel) or a filled
--   base (under = "closed": over a space that is walled in anyway);
--   each side either "wall" (the stringer against the wall and a handrail on brackets), "guard" (the
--   stringer, a glass guard and the handrail on top: every open side) or "plain" (the stringer only,
--   where something else guards it);
--   newel posts where a guard starts and ends (spec.posts).
-- Stairs.landing is the half landing, Stairs.spandrel a wall up to the underside of a flight (a
-- spine wall between two flights, a cupboard's side), and Stairs.check measures a built flight in
-- the place: the rise, the going and the clear height above every tread.
--
-- The proportions (STD) suit the avatars: a rise of at most 0.6 and a going of at least 1.0, the
-- handrail 2.9 above the nosings, 7 studs clear above every tread (a doorway is 7.6).

local Build = require(script.Parent.Build)
local WB = require(script.Parent.WB)

local Stairs = {}
local V, rgb = WB.V, WB.rgb

Stairs.STD = {
	maxRise = 0.6, -- a step's height, at most
	minGoing = 1.0, -- a step's depth, at least
	tread = 0.2, -- the treads' thickness
	nosing = 0.1, -- how far a tread overhangs the riser below
	riser = 0.08, -- the risers' thickness
	stringer = 0.2, -- the stringers' thickness
	above = 0.35, -- how far the stringers stand above the nosing line
	waist = 0.5, -- the soffit's thickness, square to the slope
	rail = 2.9, -- the handrail's height above the nosing line
	railSize = 0.18,
	glass = 0.08, -- the guard's glass
	post = 0.3, -- newel posts, square
	headroom = 7, -- clear height above every tread, and under an open flight where people walk
}

Stairs.Look = {
	tread = { color = rgb(200, 164, 116), finish = Build.Finish.Wood }, -- oak
	riser = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster }, -- painted
	stringer = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster },
	soffit = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster },
	rail = { color = rgb(214, 190, 140), finish = Build.Finish.Metal },
	post = { color = rgb(214, 190, 140), finish = Build.Finish.Metal },
	glass = { color = rgb(200, 220, 228), finish = Build.Finish.Glass, transparency = 0.55 },
}

local function looks(given)
	local out = table.clone(Stairs.Look)
	for k, v in given or {} do out[k] = v end
	return out
end

-- A flight's frame: u runs along its axis (world X or Z), w across it; P maps (u, y, w) to the world.
local function frame(axis)
	if axis == "Z" then
		return function(u, y, w) return V(w, y, u) end, V(1, 0, 0)
	end
	return function(u, y, w) return V(u, y, w) end, V(0, 0, 1)
end

-- A box from (u0, w0) to (u1, w1), y0 to y1, in a flight's frame.
local function boxIn(P, parent, name, u0, u1, w0, w1, y0, y1, look)
	local a, b = P(u0, y0, w0), P(u1, y1, w1)
	return WB.rect(parent, name, a.X, a.Z, b.X, b.Z, y0, y1, look)
end

-- A board whose top edge runs from (uA, yA) to (uB, yB), spanning w0..w1 across and reaching `depth`
-- below that edge, square to it.
-- plumb: the end at the higher of uA, uB stands upright, a box to where it would start leaning out
-- and a triangle (two wedges) to the upright end. Without it the board is one tilted box with ends
-- square to the slope, so at the top of a flight its lower corner leans out past the last step
-- (2026-12-17: Lakeside's glass guards reached 0.9 onto the upper floor, knee to handrail high; the
-- academy found the same). The lower end stays square: it leans back under the flight, as a real
-- stringer's foot does, and an upright one would hang below a landing's slab. Use it for anything
-- seen or walked past at the top (stringers, guards); a box is fine where the ends are buried.
local function board(P, across, parent, name, uA, yA, uB, yB, w0, w1, depth, look, plumb)
	local wm = (w0 + w1) / 2
	local a, b = P(uA, yA, wm), P(uB, yB, wm)
	if yA > yB then a, b = b, a end -- b is the higher end
	local up = across:Cross((b - a).Unit)
	if up.Y < 0 then up = -up end
	local thick = math.abs(w1 - w0)
	if plumb then
		local t = (b - a).Unit
		local cos = V(t.X, 0, t.Z).Magnitude
		local b2 = b - V(0, depth / cos, 0) -- under b, the board's thickness square to the slope
		local c = a + t * (b2 - a):Dot(t) -- where the square end through b2 meets the top edge
		if (c - a):Dot(t) > 0.05 then
			Build.part(parent, name, V(thick, depth, (c - a).Magnitude), CFrame.fromMatrix((a + c) / 2 - up * depth / 2, across, up), look)
			WB.triangle(parent, name, c, b, b2, thick, look)
			return
		end
	end
	local cf = CFrame.fromMatrix((a + b) / 2 - up * depth / 2, across, up)
	return Build.part(parent, name, V(thick, depth, (b - a).Magnitude), cf, look)
end

local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- One straight flight. spec:
--   axis "X" or "Z", dir 1 or -1 (going up moves this way along the axis);
--   at: where the first riser stands (along the axis); from, to: the flight's width across it,
--     outer faces (from < to);
--   y: the floor at the foot; risers (n), rise, going: the top riser arrives at y + n * rise, at
--     at + dir * (n - 1) * going, where the landing or the floor above begins;
--   sides = { the `from` side, the `to` side }: "wall", "guard" or "plain";
--   under = "open" (a plastered soffit) or "closed" (filled to the floor);
--   posts = { foot = true, head = true } (newels on the guard sides; both by default);
--   guardInset = { a, b }: from each side's outer face to its guard's glass (default the stringer's
--     middle), to clear a balustrade that meets the flight;
--   look: any of Stairs.Look's keys.
-- Returns the flight's model and its geometry: underside(u) (the soffit's underside at u),
-- nosing(u) (the nosing line at u), top (the height it arrives at), head (where its top riser
-- stands).
function Stairs.flight(parent, name, spec)
	local S, L = Stairs.STD, looks(spec.look)
	local P, across = frame(spec.axis)
	local n, r, g, d = spec.risers, spec.rise, spec.going, spec.dir
	local y, w0, w1 = spec.y, spec.from, spec.to
	assert(r <= S.maxRise + 1e-6 and g >= S.minGoing - 1e-6, "Stairs: a rise over 0.6 or a going under 1.0")
	local m = WB.model(parent, name, { Rise = r, Going = g, Risers = n })
	local sides = spec.sides or { "plain", "plain" }
	local st = S.stringer
	local t0, t1 = w0 + st, w1 - st -- the treads between the stringers
	local slope = r / g
	local cos = g / math.sqrt(g * g + r * r)
	local function u(k) return spec.at + d * (k - 1) * g end -- riser k's face
	local function along(uq) return (uq - spec.at) * d end -- distance up the flight from the first riser
	local function nosing(uq) return y + r + along(uq) * slope end

	-- the steps: a tread on each, a riser in front of each
	for k = 1, n do
		local top = y + k * r
		if k < n then
			boxIn(P, m, "Tread", u(k) - d * S.nosing, u(k + 1) + d * S.riser, t0, t1, top - S.tread, top, L.tread)
		end
		if spec.under == "closed" and k < n then
			boxIn(P, m, "Step", u(k), u(k + 1), t0, t1, y, top - S.tread, L.riser)
		else
			boxIn(P, m, "Riser", u(k), u(k) + d * S.riser, t0, t1, y + (k - 1) * r, top - S.tread, L.riser)
		end
	end

	-- the soffit: its top along the risers' feet, so it meets every step and shows under the flight
	local foot, head = u(1) + d * S.riser, u(n) + d * S.riser
	if spec.under ~= "closed" then
		board(P, across, m, "Soffit", foot, y, head, y + (n - 1) * r, t0, t1, S.waist, L.soffit)
	end
	local function underside(uq)
		if spec.under == "closed" then return y end
		return y + (along(uq) - S.riser) * slope - S.waist / cos
	end

	-- the stringers: from half a going before the first riser to the top riser, standing `above` over
	-- the nosing line and reaching below the soffit
	local drop = (S.above + r + S.waist / cos + 0.05) * cos
	local sA, sB = u(1) - d * g * 0.5, u(n)
	for i, kind in sides do
		local a = if i == 1 then w0 else w1 - st
		board(P, across, m, "Stringer", sA, nosing(sA) + S.above, sB, nosing(sB) + S.above, a, a + st, drop, L.stringer, true)
		local hA, hB = u(1), u(n) -- the handrail runs from the first nosing to the top one
		if kind == "wall" then
			-- on brackets, 0.3 off the wall (the side's outer face)
			local wr = if i == 1 then w0 + 0.3 else w1 - 0.3
			rod(m, "Handrail", P(hA, nosing(hA) + S.rail, wr), P(hB, nosing(hB) + S.rail, wr), S.railSize, L.rail)
			local nb = math.max(2, math.floor((n - 1) * g / 3.3) + 1)
			for j = 0, nb - 1 do
				local ub = hA + (hB - hA) * (j + 0.5) / nb
				local yb = nosing(ub) + S.rail - 0.14
				local wa = if i == 1 then w0 else w1
				boxIn(P, m, "Bracket", ub - 0.04, ub + 0.04, math.min(wa, wr), math.max(wa, wr), yb - 0.05, yb + 0.05, L.rail)
			end
		elseif kind == "guard" then
			local inset = spec.guardInset and spec.guardInset[i] or st / 2
			local wg = if i == 1 then w0 + inset else w1 - inset
			local gTop = S.rail - 0.1
			board(P, across, m, "Guard", hA, nosing(hA) + gTop, hB, nosing(hB) + gTop, wg - S.glass / 2, wg + S.glass / 2, (gTop - S.above) * cos, L.glass, true)
			rod(m, "Handrail", P(hA, nosing(hA) + S.rail, wg), P(hB, nosing(hB) + S.rail, wg), S.railSize, L.rail)
			local posts = spec.posts or {}
			local h = S.post / 2
			if posts.foot ~= false then
				local up = u(1) - d * 0.15
				boxIn(P, m, "Newel", up - h, up + h, wg - h, wg + h, y, nosing(u(1)) + S.rail + 0.15, L.post)
			end
			if posts.head ~= false then
				local up = u(n) + d * 0.15
				boxIn(P, m, "Newel", up - h, up + h, wg - h, wg + h, y + n * r, y + n * r + S.rail + 0.15, L.post)
			end
		end
	end
	return m, { underside = underside, nosing = nosing, top = y + n * r, head = u(n), foot = u(1) }
end

-- A half landing: an oak floor over a plastered slab, its top at `top`, from (x0, z0) to (x1, z1).
function Stairs.landing(parent, name, x0, z0, x1, z1, top, look, depth)
	local L = looks(look)
	local m = WB.model(parent, name)
	WB.rect(m, "Floor", x0, z0, x1, z1, top - Stairs.STD.tread, top, L.tread)
	WB.rect(m, "Slab", x0, z0, x1, z1, top - (depth or 0.6), top - Stairs.STD.tread, L.soffit)
	return m
end

-- A wall from the floor `y0` up to a sloping line (a flight's underside): from (uA, yA) to (uB, yB)
-- along `axis`, w0..w1 across (its thickness). A box to the lower end's height and a triangle above.
function Stairs.spandrel(parent, name, axis, uA, yA, uB, yB, w0, w1, y0, look)
	local P = frame(axis)
	local L = look or Stairs.Look.soffit
	local m = WB.model(parent, name)
	local lo, hi = math.min(yA, yB), math.max(yA, yB)
	boxIn(P, m, "Wall", uA, uB, w0, w1, y0, lo, L)
	if hi - lo > 0.01 then
		local wm = (w0 + w1) / 2
		local uHi, uLo = if yA > yB then uA else uB, if yA > yB then uB else uA
		WB.triangle(m, "Wall", P(uHi, lo, wm), P(uHi, hi, wm), P(uLo, lo, wm), math.abs(w1 - w0), L)
	end
	return m
end

-- Measures a built flight in the place: its rise and going against STD, and the clear height above
-- each tread (rays straight up from six points on it, ignoring the flight and `ignore`). Returns ok
-- and a one-line report.
function Stairs.check(flight, ignore)
	local S = Stairs.STD
	local rise, going = flight:GetAttribute("Rise"), flight:GetAttribute("Going")
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local skip = { flight }
	for _, x in ignore or {} do table.insert(skip, x) end
	rp.FilterDescendantsInstances = skip
	local low, lowAt, treads = math.huge, nil, 0
	for _, t in flight:GetChildren() do
		if t.Name == "Tread" then
			treads += 1
			for _, fx in { -0.4, 0, 0.4 } do
				for _, fz in { -0.3, 0.3 } do
					local o = t.Position + V(fx * t.Size.X, t.Size.Y / 2 + 0.02, fz * t.Size.Z)
					local hit = workspace:Raycast(o, V(0, 30, 0), rp)
					local clear = if hit then hit.Distance else 30
					if clear < low then low, lowAt = clear, (hit and hit.Instance:GetFullName() or "") end
				end
			end
		end
	end
	local ok = rise <= S.maxRise + 1e-6 and going >= S.minGoing - 1e-6 and low >= S.headroom
	return ok, string.format("%s: %d treads, rise %.2f (at most %.1f), going %.2f (at least %.1f), headroom %.1f (at least %d)%s",
		flight.Name, treads, rise, S.maxRise, going, S.minGoing, low, S.headroom, if low < S.headroom then " under " .. lowAt else "")
end

return Stairs
