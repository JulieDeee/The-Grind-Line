--!nocheck
-- (Milestone 12.3) Lettering draw distances for Westbridge (approved 2026-12-16).
-- Roblox draws every sign's lettering (each SurfaceGui) in the UI pass wherever the camera is, so
-- every label in the district cost draw calls in every view. SD.apply(root) gives each SurfaceGui a
-- MaxDistance at which its lettering is already too small to read, so it goes without a visible pop:
--   on a 1080-line screen with Roblox's 70-degree view, 1 stud at distance d is 771 / d pixels tall;
--   outside, lettering stops at 480 x its line height (the line about 1.6 pixels tall, its capitals
--   about 1), and never before 200 studs. A sign that would reach 1,000 keeps no limit: the business
--   names, the monument, the dock and truck-route boards and the STOP sign;
--   inside a building, at 400 x its line height (about 1.9 pixels), and never before 60 studs;
--   a solid GUI panel (a backing drawn by the gui itself) stays until it is about 1 pixel tall.
-- The rule is the lettering's size on screen and nothing else, wherever the camera is: a sign seen
-- through a window or a door is never cut while it is bigger than that. (Two shortcuts were tried
-- and dropped on 2026-12-16: stopping every indoor sign at 250 studs cut some still 3 to 12 pixels
-- tall, and tracing lines of sight out of each room missed narrow doorways and took minutes.)
-- "Inside" is a building section named in SD.INSIDE, or a sign closed in on every side (a wall each
-- way and a ceiling within 60 studs). It runs once, when a section is built: MaxDistance is an
-- engine property, so nothing runs in play.
-- Builders call it through WB.finish, and TradeProducts.writeBoard for a new board. After a hand
-- edit run it on its own: require(kit.SignDistance).apply(workspace.Westbridge).

local SD = {}

SD.OUTSIDE_K, SD.OUTSIDE_MIN = 480, 200
SD.INSIDE_K, SD.INSIDE_MIN = 400, 60
SD.PANEL_K = 770
SD.NO_LIMIT_FROM = 1000
SD.INSIDE = { Interior = true, Showroom = true, Warehouse = true, Kitchen = true, FrontHouse = true, Upstairs = true }
SD.REACH = 60 -- the walls and ceiling that make a sign "inside"

local function faceSize(p, face)
	local s = p.Size
	if face == Enum.NormalId.Front or face == Enum.NormalId.Back then
		return s.X, s.Y
	elseif face == Enum.NormalId.Left or face == Enum.NormalId.Right then
		return s.Z, s.Y
	end
	-- (on the top or the bottom the lettering's lines run along the part's Z and its height along X,
	-- as Studio lays the canvas out: corrected 2026-12-17; it read the height from Z, which put a long
	-- ground word's reach 3 to 6 times too far, and cut a narrow one's early)
	return s.Z, s.X
end

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true

local DIRS = { Vector3.new(0, 1, 0), Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1) }

local function closedIn(p, face)
	-- from just in front of the lettering (the part's centre, moved out past its face)
	local n = Vector3.fromNormalId(face)
	local half = math.abs(n.X) * p.Size.X / 2 + math.abs(n.Y) * p.Size.Y / 2 + math.abs(n.Z) * p.Size.Z / 2
	local origin = p.Position + p.CFrame:VectorToWorldSpace(n) * (half + 0.6)
	rp.FilterDescendantsInstances = { p }
	for _, dir in DIRS do
		local hit = workspace:Raycast(origin, dir * SD.REACH, rp)
		while hit and hit.Instance.Transparency >= 0.9 do
			rp:AddToFilter(hit.Instance)
			hit = workspace:Raycast(origin, dir * SD.REACH, rp)
		end
		if not hit then return false end
	end
	return true
end

local function isInside(g, p)
	local a = g.Parent
	while a and a ~= workspace do
		if SD.INSIDE[a.Name] then return true end
		a = a.Parent
	end
	return closedIn(p, g.Face)
end

-- The distance for one SurfaceGui: MaxDistance (0 = no limit), whether it is inside, and its tallest
-- line of lettering in studs. nil when it has nothing drawn (no part, or no text or panel).
function SD.distanceFor(g)
	local p = g.Adornee or g.Parent
	if not (p and p:IsA("BasePart")) or g.AbsoluteSize.Y <= 0 then return nil end
	local _, fh = faceSize(p, g.Face)
	local spp = fh / g.AbsoluteSize.Y
	local text, panel = 0, 0
	for _, d in g:GetDescendants() do
		if d:IsA("GuiObject") and d.Visible then
			if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Text ~= "" and d.TextTransparency < 1 then
				text = math.max(text, d.TextBounds.Y * spp)
			end
			local solid = d.BackgroundTransparency < 0.5
				or ((d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and d.ImageTransparency < 0.5)
			if solid then panel = math.max(panel, math.min(d.AbsoluteSize.X, d.AbsoluteSize.Y) * spp) end
		end
	end
	if text == 0 and panel == 0 then return nil end
	local inside = isInside(g, p)
	local d
	if inside then
		d = math.max(SD.INSIDE_K * text, SD.PANEL_K * panel, SD.INSIDE_MIN)
	else
		d = math.max(SD.OUTSIDE_K * text, SD.PANEL_K * panel, SD.OUTSIDE_MIN)
		if d >= SD.NO_LIMIT_FROM then return 0, false, text end
	end
	return math.ceil(d / 10) * 10, inside, text
end

-- Set every SurfaceGui under root (or root itself). Returns how many, inside, outside and unlimited.
function SD.apply(root)
	local list = root:IsA("SurfaceGui") and { root } or root:GetDescendants()
	local n, inside, outside, open = 0, 0, 0, 0
	for _, g in list do
		if g:IsA("SurfaceGui") then
			local d, isIn = SD.distanceFor(g)
			if d then
				g.MaxDistance = d
				n += 1
				if d == 0 then
					open += 1
				elseif isIn then
					inside += 1
				else
					outside += 1
				end
			end
		end
	end
	return { n = n, inside = inside, outside = outside, unlimited = open }
end

return SD
