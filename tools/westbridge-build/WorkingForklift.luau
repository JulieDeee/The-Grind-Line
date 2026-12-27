-- The better-looking working forklift (docs/world/FORKLIFT_DRIVING_PROPOSAL.md section 4; Julie's yes to make
-- and upload it: 2026-12-27, through Executive Development). Made by Studio's generator in its own pieces, then
-- fitted here to the size and the places the driving uses (Util/ForkliftDrive's SIZE), so nothing about how it
-- drives, lifts or fits changes.
--
--   local FK = require(...)
--   FK.PROMPTS, FK.PARTS, FK.SIZE       what the generator is asked for
--   FK.fit(gen, name, forks)            a fitted copy of a generated forklift, at the origin; a report beside it
--   FK.save(model)                      into ServerStorage.GrindLineAssets as WorkingForkliftCandidate<A..B>:
--                                       ForkliftService doesn't look for that name, so nobody drives it
--   FK.use(letter)                      that one becomes WorkingForklift: A, the yellow one, since 2026-12-27 (Julie:
--                                       "yellow"); B, the white one, stays a candidate
--
-- The fitted model is in CPKit's forklift frame (front -Z, the ground at 0, the drive axle at z -0.8), with the
-- names ForkliftService rigs by: Tyre (four), InnerChannel, and Carriage's pieces. The parked ones don't change.
--
-- Made 2026-12-27 (Studio), and what was learned:
--   * The part names have to be plain words after commas, saying what's in each piece (PARTS below). As a JSON
--     list, the mast and the forks came out as one piece, and segment_mesh couldn't part them.
--   * The generator makes fork blades that also stick out behind, which would show once they're up. So the
--     fork carriage is a mesh of its own (CARRIAGE), made from a picture (generate_mesh's hintImage) of the
--     white one's with the back cut off. GeometryService:SubtractAsync does the cutting, but what it returns
--     has no mesh id and comes back as an empty box once saved.
--   * A rear tyre has to be 1.7 or less across: ForkliftService takes a bigger one for a front wheel.
--   * The guard is raised to the driving's full height, so a seated driver's hair clears it.
--   * Tried in Play the same day: the course and the three jobs with A (yellow), a driver sitting in A and B.
--   * A green one was made too and dropped: its blades were part of its body.

local ServerStorage = game:GetService("ServerStorage")

local FK = {}
local V = Vector3.new

FK.SIZE = V(3.9, 7.9, 10.85)
FK.TRIANGLES = 14000
FK.PARTS = "truck body with seat and overhead guard, upright mast channels, fork carriage with backrest and "
	.. "two forks, front left wheel, front right wheel, rear left wheel, rear right wheel"
FK.CARRIAGE = { mesh = "rbxassetid://129060107468132", texture = "rbxassetid://128534066854886" }
local ALL = "Realistic sit-down electric counterbalance forklift as used in a real warehouse, photorealistic, with "
	.. "accurate proportions: overhead guard with four posts and a slatted roof, black driver seat with nobody in "
	.. "it, steering wheel, a tall lowered steel mast with two upright channels, lift chains and hydraulic "
	.. "cylinder, a load backrest and two long flat straight steel forks resting level on the ground in front, big "
	.. "front drive wheels, smaller rear steer wheels, solid black tyres, rounded heavy counterweight at the back. "
	.. "Battery powered, so no gas tank. No people, no pallet, no logos, no letters, no numbers. "
FK.PROMPTS = {
	A = "Yellow electric warehouse forklift. " .. ALL .. "Warm safety yellow painted body, charcoal grey counterweight, black guard, light scuffs from work.",
	B = "White electric warehouse forklift. " .. ALL .. "Clean white painted body, charcoal grey counterweight, black guard, modern smooth panels.",
}

-- Where each piece goes (CPKit's frame).
local AXLE = -0.8
local BACK = 4.75 -- the rear end
local BODY = { half = 1.9, top = 7.9 } -- (over the tyres: the driving's width is 3.9)
local TREAD = { front = { x = 1.5, dia = 1.9, wide = 0.85 }, rear = { x = 1.45, dia = 1.65, wide = 0.75 } }
local WHITE_FRONT = 2.05 -- B's arches are bigger
local MAST = { x = 1.35, y0 = 0.4, y1 = 7.9, z0 = -2.35, z1 = -1.7 }
local FORKS = { x = 1.6, y0 = 0.03, y1 = 3.43, z0 = -6.1, z1 = -1.83 } -- (its face then stands at -2.44 to -2.77)
FK.FACE = -2.62 -- the carriage's face, where a pallet stops

local function find(gen: Instance, word: string): { MeshPart }
	local list = {}
	for _, d in gen:GetDescendants() do
		if d:IsA("MeshPart") and d.Name:lower():find(word, 1, true) then
			table.insert(list, d)
		end
	end
	return list
end

-- The box round some parts in a frame.
local function boxOf(parts: { BasePart }, frame: CFrame): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in parts do
		local rel = frame:ToObjectSpace(p.CFrame)
		local h = p.Size / 2
		local r, u, b = rel.RightVector * h.X, rel.UpVector * h.Y, rel.LookVector * h.Z
		local e = V(math.abs(r.X) + math.abs(u.X) + math.abs(b.X), math.abs(r.Y) + math.abs(u.Y) + math.abs(b.Y), math.abs(r.Z) + math.abs(u.Z) + math.abs(b.Z))
		lo, hi = lo:Min(rel.Position - e), hi:Max(rel.Position + e)
	end
	return lo, hi
end

-- A piece stretched and put somewhere: each axis its own scale (the generator's pieces are square to the model).
local function put(p: MeshPart, frame: CFrame, scale: Vector3, at: Vector3, name: string, parent: Instance): MeshPart
	local rel = frame:ToObjectSpace(p.CFrame)
	local k = rel.Rotation:Inverse():VectorToWorldSpace(scale)
	local c = p:Clone()
	c.Name = name
	c.Size = p.Size * V(math.abs(k.X), math.abs(k.Y), math.abs(k.Z))
	c.CFrame = rel.Rotation + at
	c.Anchored = true
	c.CanCollide = false
	c.Parent = parent
	return c
end

-- A group of parts stretched to fill a box.
local function fill(parts: { MeshPart }, frame: CFrame, lo: Vector3, hi: Vector3, name: string, parent: Instance): Vector3
	local a, b = boxOf(parts, frame)
	local k = (hi - lo) / (b - a)
	for _, p in parts do
		put(p, frame, k, lo + (frame:PointToObjectSpace(p.Position) - a) * k, name, parent)
	end
	return k
end

-- `carriage`: the CARRIAGE mesh, blades to -Z.
function FK.fit(gen: Model, name: string, carriage: MeshPart): (Model, string)
	local forks, mast, wheels, body = find(gen, "fork"), find(gen, "mast"), find(gen, "wheel"), find(gen, "body")
	assert(#forks > 0 and #mast > 0 and #wheels == 4 and #body > 0, `{gen.Name}: {#body} body, {#mast} mast, {#forks} forks, {#wheels} wheels`)
	-- square to the model, the forks to -Z
	local pivot, size = gen:GetBoundingBox()
	local floor = pivot * CFrame.new(0, -size.Y / 2, 0)
	local lo, hi = boxOf(forks, floor)
	local blo, bhi = boxOf(body, floor)
	local ahead = (lo + hi) / 2 - (blo + bhi) / 2
	local turn = if math.abs(ahead.X) > math.abs(ahead.Z)
		then CFrame.Angles(0, if ahead.X > 0 then -math.pi / 2 else math.pi / 2, 0)
		else CFrame.Angles(0, if ahead.Z > 0 then math.pi else 0, 0)
	local frame = floor * turn
	local at = {}
	for _, w in wheels do
		table.insert(at, { p = w, at = frame:PointToObjectSpace(w.Position) })
	end
	table.sort(at, function(a, b)
		return a.at.Z < b.at.Z
	end)
	local axle = (at[1].at.Z + at[2].at.Z) / 2

	local out = Instance.new("Model")
	out.Name = name
	-- the body: its width and height filled, and lengthways from the drive axle to the rear end
	blo, bhi = boxOf(body, frame)
	local all = select(2, boxOf(body, frame))
	local kz = (BACK - AXLE) / (all.Z - axle)
	local mid = (blo.X + bhi.X) / 2
	local k = V(2 * BODY.half / (bhi.X - blo.X), BODY.top / bhi.Y, kz)
	local function where(v: Vector3): Vector3
		return V((v.X - mid) * k.X, v.Y * k.Y, AXLE + (v.Z - axle) * kz)
	end
	for _, p in body do
		put(p, frame, k, where(frame:PointToObjectSpace(p.Position)), "Body", out)
	end
	-- the wheels: round, on the ground, in the body's own arches
	-- (left or right by comparing the two of an axle: the generator put both of B's rear ones on one side)
	for i, w in at do
		local t = if i <= 2 then TREAD.front else TREAD.rear
		local dia = if i <= 2 and name:sub(-1) == "B" then WHITE_FRONT else t.dia
		local other = at[if i % 2 == 1 then i + 1 else i - 1]
		local a, b = boxOf({ w.p }, frame)
		local s = b - a
		local side = if w.at.X < other.at.X then -1 else 1
		local z = if i <= 2 then AXLE else where(w.at).Z
		put(w.p, frame, V(t.wide / s.X, dia / s.Y, dia / s.Z), V(side * t.x, dia / 2, z), "Tyre", out)
	end
	-- the mast, and a narrower one inside it that climbs with the forks
	local m0, m1 = V(-MAST.x, MAST.y0, MAST.z0), V(MAST.x, MAST.y1, MAST.z1)
	fill(mast, frame, V(m0.X, m0.Y, m0.Z + 0.2), V(m1.X, m1.Y - 0.3, m1.Z), "Mast", out)
	fill(mast, frame, V(-MAST.x + 0.35, m0.Y + 0.2, m0.Z), V(MAST.x - 0.35, m1.Y, m1.Z - 0.2), "InnerChannel", out)
	-- the forks: the blades' tips and the floor are the driving's
	local moving = Instance.new("Model")
	moving.Name = "Carriage"
	moving.Parent = out
	local kf = fill({ carriage }, CFrame.new(carriage.Position), V(-FORKS.x, FORKS.y0, FORKS.z0), V(FORKS.x, FORKS.y1, FORKS.z1), "Fork", moving)

	local rear = where(at[3].at).Z - AXLE
	local text = string.format(
		"%s: made %.2f x %.2f x %.2f; stretched body %.2f %.2f %.2f, forks %.2f %.2f %.2f; wheelbase %.2f; body's front at %.2f",
		name, size.X, size.Y, size.Z, k.X, k.Y, k.Z, kf.X, kf.Y, kf.Z, rear, where(blo).Z
	)
	return out, text
end

function FK.save(model: Model)
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	assert(assets and model.Name:find("^WorkingForkliftCandidate"), "a candidate, please")
	assert(not assets:FindFirstChild(model.Name), `{model.Name} is there already`)
	model:SetAttribute("Made", "2026-12-27: Studio mesh generation, in pieces")
	model.Parent = assets
end

function FK.use(letter: string)
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local model = assets and assets:FindFirstChild(`WorkingForkliftCandidate{letter}`)
	assert(model and not assets:FindFirstChild("WorkingForklift"), "no such candidate, or there's a working one already")
	model.Name = "WorkingForklift"
end

return FK
