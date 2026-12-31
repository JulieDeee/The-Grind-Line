-- The apartments' balcony door opened on one player's screen, checked off Studio: the game's own code
-- (HomeTestEntry's "balcony" door and the owner's, HomeDoors's, with Util/BalconyDoor) run on copies of the doors and balconies as
-- Residential.luau builds them, west and east, block A and block B. Changes nothing.
--   lune run tools/westbridge-build/BalconyDoorCheck
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rb = require("@lune/roblox")
local CFrame, V, Instance, Color3 = rb.CFrame, rb.Vector3.new, rb.Instance, rb.Color3
local BalconyDoor = require("../../src/shared/Util/BalconyDoor")

local checks, wrong = 0, 0
local function ok(cond, what)
	checks += 1
	if not cond then
		wrong += 1
		print("  WRONG: " .. what)
	end
end

-- The builder's text still says what the copies below are made from
local builder = fs.readFile("tools/westbridge-build/Residential.luau")
for what, line in
	{
		["block A's balcony"] = "BALCONY = { 8, 30, 6 }, -- plan x 8-30",
		["block B's balcony"] = "BALCONY = { 7, 29, 6 }, TERRACE",
		["the door's opening"] = '{ 12.8, 16.4, 0, 8.0, "Living", 2, door = true }',
		["its frame"] = "local b, z0, z1 = 0.22, -0.45, -0.2",
		["its threshold"] = 'Build.box(m, "Threshold", f, V(-w / 2, -0.1, -1.0), V(w / 2, 0.02, 0.3), Look.stone)',
		["its pane"] = 'Build.box(m, "Glass", f, V(-w / 2 + b, 0.7, -0.36), V(w / 2 - b, hh - b, -0.32), Look.glass)',
		["the slab"] = 'hf.rect(m, "Slab", x0, -d, x1, 0, y - 0.7, y - 0.1, APLook.concrete)',
		["the guard's height"] = "local top = y - 0.1 + 3.4",
		["the top rail"] = "k(x0, -d, x1, -d + 0.32, top - 0.16, top)",
	}
do
	ok(builder:find(line, 1, true) ~= nil, "the builder changed " .. what)
end

-- HomeTestEntry's own functions, and HomeDoors's
local Workspace = Instance.new("Folder")
local services = {
	Workspace = Workspace,
	Players = { LocalPlayer = {} },
	ReplicatedStorage = {
		Shared = { Util = { BalconyDoor = BalconyDoor }, Config = { Levels = {}, Homes = {} } },
	},
}
local function load(name)
	local src, found = fs.readFile(`src/client/Controllers/{name}.luau`)
		:gsub(`return {name}%s*$`, "return { FIND = FIND, setOpen = setOpen, clear = clear }")
	assert(found == 1, name .. "'s end")
	return luau.load(src, {
		debugName = name,
		injectGlobals = true,
		environment = {
			script = { Parent = { HomeController = {} } },
			game = {
				GetService = function(_, name)
					return services[name] or {}
				end,
			},
			require = function(m)
				return m
			end,
			CFrame = CFrame,
			Vector3 = rb.Vector3,
			Instance = Instance,
			Enum = rb.Enum,
		},
	})()
end
local testers, owners = load("HomeTestEntry"), load("HomeDoors")

local function box(parent, name, f, a, b)
	local lo, hi = a:Min(b), a:Max(b)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide = name, true, true
	p.Size = hi - lo
	p.CFrame = f * CFrame.new((lo + hi) / 2)
	p.Parent = parent
	return p
end

-- One flat's door and balcony (Residential.luau's glazedDoor and balcony), its frame as frameOf's
local function flat(o)
	local function P(lx, y, lz)
		return V(o.x0 + o.sx * lx, y, o.z0 + o.sz * lz)
	end
	local up, front = rb.Vector3.yAxis, V(0, 0, -o.sz)
	local home, shell, door, balcony =
		Instance.new("Model"), Instance.new("Model"), Instance.new("Model"), Instance.new("Model")
	shell.Name, door.Name, balcony.Name = "Shell", "Window.Living.2", "Balcony"
	home.Parent, shell.Parent, door.Parent, balcony.Parent = Workspace, home, shell, home
	local w, hh, b = 3.6, 8, 0.22
	local f = CFrame.fromMatrix(P(14.6, o.y, 0), up:Cross(front), up)
	box(door, "Frame", f, V(-w / 2, 0, -0.45), V(w / 2, hh, -0.2)).Color = Color3.fromRGB(30, 30, 32)
	box(door, "Glass", f, V(-w / 2 + b, 0.7, -0.36), V(w / 2 - b, hh - b, -0.32)).Transparency = 0.2
	box(door, "Threshold", f, V(-w / 2, -0.1, -1), V(w / 2, 0.02, 0.3))
	for _, x in { -0.4, 0.4 } do
		box(door, "Handle", f, V(x - 0.06, 3.3, -0.2), V(x + 0.06, 4.4, -0.08))
	end
	box(balcony, "Slab", CFrame.new(), P(o.b0, o.y - 0.7, -6), P(o.b1, o.y - 0.1, 0))
	return home, door, balcony, P
end

local TALLEST, WIDEST = 6.8, 2.9 -- the tallest head; wider than any body's middle (arms pass through)
local JUMP = 7.2 -- Roblox's own jump, the highest the game gives

local function check(entry, whose)
	for _, o in
		{
			{ name = "A2", x0 = -388, z0 = -985, sx = 1, sz = -1, y = 12.8, b0 = 8, b1 = 30, over = 24.4 },
			{ name = "A3", x0 = -300, z0 = -985, sx = -1, sz = -1, y = 12.8, b0 = 8, b1 = 30, over = 24.4 },
			{ name = "A4", x0 = -388, z0 = -985, sx = 1, sz = -1, y = 24.4, b0 = 8, b1 = 30 },
			{ name = "B2", x0 = -300, z0 = -956, sx = 1, sz = 1, y = 12.8, b0 = 7, b1 = 29, over = 24.4 },
			{ name = "B3", x0 = -215, z0 = -956, sx = -1, sz = 1, y = 12.8, b0 = 7, b1 = 29, over = 24.4 },
		}
	do
		o.name ..= whose
		local home, door, balcony, P = flat(o)
		local shut = {}
		for _, p in door:GetChildren() do
			shut[p] = { p.CFrame, p.CanCollide, p.Transparency }
		end
		local anchor, _, changes, make, guard = entry.FIND.balcony(home)
		local t = { changes = changes, make = make, guard = guard and guard() }
		if type(anchor) == "table" then -- (HomeDoors gives them in one table)
			local f = anchor
			anchor = f.anchor
			t = { found = f, guard = f.guard() }
		end
		ok(anchor and anchor.Name == "Threshold", o.name .. ": the prompt hangs on the threshold")

		-- how far in from a point the nearest solid part is; `body`: beside it only, not above it
		local function hits(at, reach, body)
			for _, d in home:GetDescendants() do
				if d:IsA("BasePart") and d.CanCollide then
					local q, s = d.CFrame:PointToObjectSpace(at), d.Size / 2
					local dx, dy, dz =
						math.max(math.abs(q.X) - s.X, 0),
						math.max(math.abs(q.Y) - s.Y, 0),
						math.max(math.abs(q.Z) - s.Z, 0)
					if not (body and dy > 0) and math.sqrt(dx * dx + dy * dy + dz * dz) < reach then
						return d
					end
				end
			end
			return nil
		end
		ok(hits(P(14.6, o.y + 3, 0.3), 1, true) ~= nil, o.name .. ": shut, the door holds")

		entry.setOpen(t, true)
		for z = 20, -40, -1 do
			for h = 0.4, TALLEST, 0.4 do
				local d = hits(P(14.6, o.y + h, z / 10), WIDEST / 2, true)
				ok(d == nil, `{o.name}: {d and d.Name} is in the way, {z / 10} from the wall, {h} up`)
			end
		end
		-- no way past the rail: every spot along it, from the slab to the top of the clear walls
		local top = o.y + BalconyDoor.TALL
		ok(top - (o.y - 0.1) > JUMP + 3, o.name .. ": the clear walls are well over a jump")
		ok(
			o.over == nil or (o.over - 0.7 - top >= 0 and o.over - 0.7 - top < 0.5),
			o.name .. ": they reach the balcony above"
		)
		for y = o.y + 0.1, top - 0.1, 0.4 do
			for lx = o.b0 + 0.2, o.b1 - 0.2, 0.25 do
				ok(hits(P(lx, y, -5.9), 0.3) ~= nil, `{o.name}: a gap in the front at {lx}, {y}`)
			end
			for lz = -0.2, -5.9, -0.25 do
				ok(hits(P(o.b0 + 0.1, y, lz), 0.3) ~= nil, `{o.name}: a gap in the left at {lz}, {y}`)
				ok(hits(P(o.b1 - 0.1, y, lz), 0.3) ~= nil, `{o.name}: a gap in the right at {lz}, {y}`)
			end
		end
		-- the open leaves: out over the balcony, inside the way HomePlans keeps clear (12.3 to 16.9), so
		-- never in a piece of furniture; and never in the brick (outside 12.8 to 16.4, 0 to 0.5 deep)
		for _, p in t.made do
			if not p.CanCollide then
				for _, x in { -1, 1 } do
					for _, z in { -1, 1 } do
						local c = p.CFrame * V(x * p.Size.X / 2, 0, z * p.Size.Z / 2)
						local lx, lz = (c.X - o.x0) * o.sx, (c.Z - o.z0) * o.sz
						ok(
							lx > 12.3 and lx < 16.9 and lz > -2 and lz < 0.46,
							`{o.name}: {p.Name} reaches {lx}, {lz}`
						)
						ok(
							lz < 0 or (lx >= 12.8 and lx <= 16.4),
							`{o.name}: {p.Name} is in the brick at {lx}, {lz}`
						)
					end
				end
			end
		end
		-- shut again: exactly as it was
		entry.setOpen(t, false)
		local count = 0
		for _, p in door:GetChildren() do
			count += 1
			local b = shut[p]
			ok(
				b ~= nil
					and (b[1].Position - p.CFrame.Position).Magnitude < 1e-4
					and b[2] == p.CanCollide
					and math.abs(b[3] - p.Transparency) < 1e-4,
				`{o.name}: {p.Name} isn't as it was`
			)
		end
		ok(count == 5, o.name .. ": something is left at the door")
		entry.clear(t.guard)
		ok(#balcony:GetChildren() == 1, o.name .. ": something is left on the balcony")
		home:Destroy()
	end
end
check(testers, ", the testers' door")
check(owners, ", the owner's door")

print(`The balcony door: {checks} checks, {wrong} wrong`)
if wrong > 0 then
	error("the balcony door's checks fail")
end
