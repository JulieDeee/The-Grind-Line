--!nocheck
-- (Landscaping standard, 2026-12-18) A lighter copy of today's boxwood (GrindLineAssets.Boxwood:
-- 2,996 triangles, one texture) for your approval. Run in Studio (the command bar or execute_luau),
-- Grind Line Test. It only makes a preview: an unsaved, in-memory mesh shown in a temporary model
-- (workspace.BoxwoodPreview, removed before any save). Nothing is uploaded; keeping the copy needs
-- a new mesh asset on your account, which is asked first (LANDSCAPING_STANDARD.md).
--
-- How: quadric edge collapse (Garland and Heckbert). The shrub's corners are welded by position (its
-- 5,074 vertices are 964 points: the texture is cut into many small pieces), then the edge whose
-- removal changes the shape least is collapsed, again and again, until TARGET triangles are left.
-- A collapse is refused if it would turn any face more than about 78 degrees. When a corner moves,
-- its texture position moves with it along its own face, so the leaf pattern stays continuous. The
-- texture, size and colour are today's.
--   1,500 triangles: as today's at a normal distance (the pictures in captures/landscaping/)
--   1,200: the texture starts to smear on some faces
local TARGET = 1500
local AS = game:GetService("AssetService")
local mp = game.ServerStorage.GrindLineAssets.Boxwood:FindFirstChildWhichIsA("MeshPart", true)
local em0 = AS:CreateEditableMeshAsync(Content.fromUri(mp.MeshId))

-- today's mesh: faces with welded vertices, per-corner texture positions and normals
local P, key2v, faces = {}, {}, {}
for _, f in em0:GetFaces() do
	local vs, us, ns = em0:GetFaceVertices(f), em0:GetFaceUVs(f), em0:GetFaceNormals(f)
	local face = { v = {}, uv = {}, n = {} }
	for k = 1, 3 do
		local p = em0:GetPosition(vs[k])
		local kk = string.format("%.5f,%.5f,%.5f", p.X, p.Y, p.Z)
		local v = key2v[kk]
		if not v then
			table.insert(P, p)
			v = #P
			key2v[kk] = v
		end
		face.v[k] = v
		face.uv[k] = us[k] and em0:GetUV(us[k]) or Vector2.zero
		face.n[k] = ns[k] and em0:GetNormal(ns[k]) or Vector3.yAxis
	end
	table.insert(faces, face)
end
em0:Destroy()

local function bary(p, a, b, c)
	local v0, v1, v2 = b - a, c - a, p - a
	local d00, d01, d11 = v0:Dot(v0), v0:Dot(v1), v1:Dot(v1)
	local d20, d21 = v2:Dot(v0), v2:Dot(v1)
	local den = d00 * d11 - d01 * d01
	if math.abs(den) < 1e-14 then return 1, 0, 0 end
	local v = (d11 * d20 - d01 * d21) / den
	local w = (d00 * d21 - d01 * d20) / den
	return 1 - v - w, v, w
end

local function reduce(target, minDot)
	local NV = #P
	local pos = table.clone(P)
	local vf, fs = {}, {}
	for i = 1, NV do vf[i] = {} end
	for fi, f in faces do
		fs[fi] = { v = table.clone(f.v), uv = table.clone(f.uv), n = table.clone(f.n) }
		for k = 1, 3 do vf[f.v[k]][fi] = true end
	end
	-- each point's quadric: the squared distances to its faces' planes, weighted by area
	local Q = {}
	for i = 1, NV do Q[i] = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 } end
	for _, f in fs do
		local p1, p2, p3 = pos[f.v[1]], pos[f.v[2]], pos[f.v[3]]
		local n = (p2 - p1):Cross(p3 - p1)
		local w = n.Magnitude
		if w > 1e-9 then
			n /= w
			local a, b, c, d = n.X, n.Y, n.Z, -n:Dot(p1)
			for k = 1, 3 do
				local q = Q[f.v[k]]
				q[1] += w * a * a
				q[2] += w * a * b
				q[3] += w * a * c
				q[4] += w * a * d
				q[5] += w * b * b
				q[6] += w * b * c
				q[7] += w * b * d
				q[8] += w * c * c
				q[9] += w * c * d
				q[10] += w * d * d
			end
		end
	end
	local function cost(u, v)
		local q = {}
		for i = 1, 10 do q[i] = Q[u][i] + Q[v][i] end
		local x, y, z = pos[v].X, pos[v].Y, pos[v].Z
		return q[1] * x * x + 2 * q[2] * x * y + 2 * q[3] * x * z + 2 * q[4] * x + q[5] * y * y + 2 * q[6] * y * z + 2 * q[7] * y + q[8] * z * z + 2 * q[9] * z + q[10]
	end
	local count = #faces
	local heap, stamp = {}, {}
	for i = 1, NV do stamp[i] = 0 end
	local function push(c, u, v)
		table.insert(heap, { c, u, v, stamp[u], stamp[v] })
		local i = #heap
		while i > 1 do
			local p = i // 2
			if heap[p][1] <= heap[i][1] then break end
			heap[p], heap[i] = heap[i], heap[p]
			i = p
		end
	end
	local function pop()
		local top = heap[1]
		local last = table.remove(heap)
		if #heap > 0 then
			heap[1] = last
			local i = 1
			while true do
				local l, r, s = 2 * i, 2 * i + 1, i
				if l <= #heap and heap[l][1] < heap[s][1] then s = l end
				if r <= #heap and heap[r][1] < heap[s][1] then s = r end
				if s == i then break end
				heap[s], heap[i] = heap[i], heap[s]
				i = s
			end
		end
		return top
	end
	local function neighbours(u)
		local nb = {}
		for fi in vf[u] do
			for k = 1, 3 do
				local w = fs[fi].v[k]
				if w ~= u then nb[w] = true end
			end
		end
		return nb
	end
	local function queue(u)
		for w in neighbours(u) do push(cost(u, w), u, w) end
	end
	for i = 1, NV do queue(i) end
	local guard = 0
	while count > target and #heap > 0 and guard < 400000 do
		guard += 1
		if guard % 5000 == 0 then task.wait() end
		local h = pop()
		local u, v = h[2], h[3]
		if h[4] == stamp[u] and h[5] == stamp[v] and next(vf[u]) and next(vf[v]) then
			local ok = true
			for fi in vf[u] do
				local f = fs[fi]
				if not (f.v[1] == v or f.v[2] == v or f.v[3] == v) then
					local a, b, c = pos[f.v[1]], pos[f.v[2]], pos[f.v[3]]
					local q = {}
					for k = 1, 3 do q[k] = f.v[k] == u and pos[v] or pos[f.v[k]] end
					local n0, n1 = (b - a):Cross(c - a), (q[2] - q[1]):Cross(q[3] - q[1])
					if n1.Magnitude < 1e-10 or n0.Magnitude < 1e-12 or n0.Unit:Dot(n1.Unit) < minDot then
						ok = false
						break
					end
				end
			end
			if ok then
				for fi in vf[u] do
					local f = fs[fi]
					if f.v[1] == v or f.v[2] == v or f.v[3] == v then
						for k = 1, 3 do vf[f.v[k]][fi] = nil end
						fs[fi] = nil
						count -= 1
					else
						local al, be, ga = bary(pos[v], pos[f.v[1]], pos[f.v[2]], pos[f.v[3]])
						local uvn = f.uv[1] * al + f.uv[2] * be + f.uv[3] * ga
						for k = 1, 3 do
							if f.v[k] == u then
								f.v[k] = v
								f.uv[k] = uvn
							end
						end
						vf[v][fi] = true
					end
				end
				vf[u] = {}
				for i = 1, 10 do Q[v][i] += Q[u][i] end
				stamp[u] += 1
				stamp[v] += 1
				queue(v)
				for w in neighbours(v) do
					stamp[w] += 1
					queue(w)
				end
			end
		end
	end
	local em = AS:CreateEditableMesh()
	local vid, n = {}, 0
	for _, f in fs do
		local ids, uvs, ns = {}, {}, {}
		for k = 1, 3 do
			local v = f.v[k]
			if not vid[v] then vid[v] = em:AddVertex(pos[v]) end
			ids[k] = vid[v]
			uvs[k] = em:AddUV(f.uv[k])
			ns[k] = em:AddNormal(f.n[k])
		end
		local t = em:AddTriangle(ids[1], ids[2], ids[3])
		em:SetFaceUVs(t, uvs)
		em:SetFaceNormals(t, ns)
		n += 1
	end
	return em, n
end

-- the preview: six of today's beside six of the copy
local em, n = reduce(TARGET, 0.2)
local copy = AS:CreateMeshPartAsync(Content.fromObject(em))
copy.TextureContent = Content.fromUri(mp.TextureID)
copy.Anchored, copy.CanCollide = true, false
copy.Material, copy.Color, copy.CastShadow = mp.Material, mp.Color, mp.CastShadow
copy.Size = mp.Size
local old = workspace:FindFirstChild("BoxwoodPreview")
if old then old:Destroy() end
local m = Instance.new("Model")
m.Name = "BoxwoodPreview"
for g, proto in { mp, copy } do
	for i = 0, 5 do
		local p = proto:Clone()
		p.Name = g == 1 and "Today" or ("Copy" .. n)
		p.CFrame = CFrame.new(292 + (g - 1) * 20 + (i % 3) * 2.3, p.Size.Y / 2, -712 - (i // 3) * 2.4) * CFrame.Angles(0, i * 1.1, 0)
		p.Parent = m
	end
end
copy:Destroy()
m.Parent = workspace
print(string.format("[Boxwood] a copy at %d triangles (today's: %d), shown in workspace.BoxwoodPreview", n, #faces))
return n
