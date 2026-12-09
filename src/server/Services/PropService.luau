-- Realistic props (Config/Props): AI-generated meshes, loaded by asset id when the server starts.
--   * Map props: every map part with a "Prop" attribute is a placeholder. The prop is built in its
--     place, scaled to fit its box and facing the way it faces, and the placeholder is hidden. If a
--     mesh won't load, the placeholder stays as it was.
--   * Other scripts build props with PropService.build (the soap bucket at a car wash, the tools).
--   * Props clients need (the mud and foam on a car) are copied into ReplicatedStorage.PropMeshes,
--     one Model per prop, for the clients to clone.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PropConfig = require(ReplicatedStorage.Shared.Config.Props)
local Props = PropConfig.Props
local Choices = PropConfig.Choices

local PropService = {}

local GLOW = Color3.fromRGB(255, 214, 160)

local meshes: { [string]: MeshPart | false } = {} -- "<mesh id>|<fidelity>" -> loaded mesh, or false
local ready = false
local readyEvent = Instance.new("BindableEvent")

local function meshFor(id: string, fidelity: Enum.CollisionFidelity): MeshPart?
	local key = `{id}|{fidelity.Name}`
	local cached = meshes[key]
	if cached == nil then
		local ok, result = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = fidelity })
		end)
		if ok then
			cached = result
		else
			warn(`[PropService] couldn't load mesh {id}: {result}`)
			cached = false
		end
		meshes[key] = cached
	end
	return cached or nil
end

-- Builds a prop as a Model with its middle at `cframe`, `scale` times the size it was generated
-- at. Returns nil if a mesh won't load.
function PropService.build(name: string, cframe: CFrame, scale: number, parent: Instance?): Model?
	local prop = Props[name]
	if not prop then
		warn(`[PropService] no prop called {name}`)
		return nil
	end
	local fidelity = if prop.solid == "Precise"
		then Enum.CollisionFidelity.PreciseConvexDecomposition
		else Enum.CollisionFidelity.Box
	local model = Instance.new("Model")
	model.Name = name
	for _, piece in prop.pieces do
		local template = meshFor(piece.mesh, fidelity)
		if not template then
			model:Destroy()
			return nil
		end
		local part = template:Clone()
		part.Name = piece.name
		part.Anchored = true
		part.Size = piece.size * scale
		part.CFrame = cframe * CFrame.new(piece.offset.Position * scale) * piece.offset.Rotation
		part.CanCollide = prop.solid ~= nil
		part.CanTouch = false
		part.CanQuery = prop.solid ~= nil
		-- A lamp's own frame would block its light, so a lit prop's pieces cast no shadow.
		part.CastShadow = prop.light == nil
		if piece.texture then
			part.TextureID = piece.texture
		end
		if piece.look == "Glass" then
			part.Material = Enum.Material.Glass
			part.Transparency = 0.55
			if prop.light then
				part.Color = prop.light.color -- lit glass looks warm
			end
			part.CastShadow = false
		elseif piece.look == "Glow" then
			part.Material = Enum.Material.Neon
			part.Color = GLOW
			part.TextureID = ""
			part.CastShadow = false
		end
		part.Parent = model
	end
	local light = prop.light
	local holder = light and model:FindFirstChild(light.piece)
	if light and holder then
		local glow = Instance.new("PointLight")
		glow.Color = light.color
		glow.Brightness = light.brightness
		glow.Range = light.range * scale
		glow.Shadows = true
		glow.Parent = holder
	end
	model.WorldPivot = cframe
	model:SetAttribute("Prop", name)
	model:SetAttribute("Scale", scale)
	model.Parent = parent
	return model
end

-- A prop fitted into a placeholder part's box, facing the way the placeholder faces.
function PropService.fit(name: string, placeholder: BasePart, parent: Instance?): Model?
	local prop = Props[name]
	if not prop then
		return nil
	end
	local ratio = placeholder.Size / prop.size
	local scale = math.min(ratio.X, ratio.Y, ratio.Z)
	local model = PropService.build(name, placeholder.CFrame, scale, parent)
	if model then
		placeholder.Transparency = 1
		placeholder.CanCollide = false
		placeholder.CanQuery = false
		placeholder.CastShadow = false
		for _, child in placeholder:GetChildren() do
			if child:IsA("Light") then
				child.Enabled = false
			end
		end
	end
	return model
end

-- Waits until the map props are in and the client props are published.
function PropService.waitUntilReady()
	if not ready then
		readyEvent.Event:Wait()
	end
end

function PropService.Start()
	task.spawn(function()
		-- Clients clone these (ReplicatedStorage.PropMeshes.<name>), built at the origin, full size.
		local shared = Instance.new("Folder")
		shared.Name = "PropMeshes"
		for name, prop in Props do
			if prop.forClients then
				PropService.build(name, CFrame.new(), 1, shared)
			end
		end
		shared.Parent = ReplicatedStorage

		local map = Workspace:WaitForChild("Map", 30)
		if map then
			local turns: { [string]: number } = {} -- how many of each choice have been placed
			for _, placeholder in map:GetDescendants() do
				local name = placeholder:GetAttribute("Prop")
				if placeholder:IsA("BasePart") and type(name) == "string" then
					-- "Car" takes turns between the cars, so the driveways have different ones.
					local list = Choices[name]
					local pick = name
					if list then
						turns[name] = (turns[name] or 0) + 1
						pick = list[(turns[name] - 1) % #list + 1]
					end
					local model = PropService.fit(pick, placeholder, placeholder.Parent)
					if model then
						model.Name = name -- scripts find the car as "Car", whichever one it is
					end
				end
			end
		end
		ready = true
		readyEvent:Fire()
	end)
end

return PropService
