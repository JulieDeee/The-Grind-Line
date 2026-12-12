-- Puts Threads pieces on a character (Milestone 7.3; WardrobeService). On the server, so everyone
-- sees them. Works on any character: R15 at any body scale (classic or Rthro-shaped) and R6.
--
-- The player's own avatar is never changed for good:
--   * a 3D piece is a new accessory, sized to the wearer's head or feet;
--   * a 2D top or pants change the avatar's own Shirt or Pants template, remembering the original;
--   * the avatar's own pieces that a worn piece stands in for (a hat under the cap, a layered jacket
--     under the denim jacket, layered shoes under the runners) are only hidden, never removed.
-- `undress` puts everything back exactly. Face, skin, body, hair and other accessories are left alone.
--
-- Nothing added can collide, be touched, be hit by a query or weigh anything, so movement, jobs,
-- tools, bikes and animations work as before.

local Dresser = {}

local PIECE = "ThreadsPiece" -- on everything added here
local ORIGINAL = "ThreadsOriginal" -- on the avatar's own Shirt / Pants / ShirtGraphic: what it had
local HIDDEN = "ThreadsHidden" -- on the avatar's own accessory handles: their transparency

local A = Enum.AccessoryType
-- The avatar's own accessory types each slot stands in for while it's worn (hidden, not removed).
local COVERS: { [string]: { Enum.AccessoryType } } = {
	Head = { A.Hat },
	Face = { A.Face },
	Shirt = { A.TShirt, A.Shirt, A.Sweater, A.Jacket },
	Pants = { A.Pants, A.Shorts, A.DressSkirt },
	Feet = { A.LeftShoe, A.RightShoe },
	Back = { A.Back },
}

local function quiet(part: BasePart)
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
end

-- The template's MeshPart (a Props model with one piece).
local function meshOf(template: Instance?): MeshPart?
	if not template then
		return nil
	end
	if template:IsA("MeshPart") then
		return template
	end
	return template:FindFirstChildWhichIsA("MeshPart", true)
end

-- A copy of the mesh held at `offset` in `part`'s space. Normally an accessory held by the body's
-- own attachment (`anchorName`: HatAttachment, LeftFootAttachment, ...), the way Roblox attaches
-- every accessory, so it follows the body at any scale. (An accessory without a matching attachment
-- would be pinned to the head by Roblox's old hat rule, so then it's a plain model welded by hand.)
local function attach(
	character: Model,
	name: string,
	mesh: MeshPart,
	size: Vector3,
	part: BasePart,
	offset: CFrame,
	anchorName: string
)
	local handle = mesh:Clone()
	handle.Name = "Handle"
	for _, d in handle:GetChildren() do
		if not d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end
	handle.Size = size
	quiet(handle)
	handle.CFrame = part.CFrame * offset
	local anchor = part:FindFirstChild(anchorName)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if anchor and anchor:IsA("Attachment") and humanoid then
		local accessory = Instance.new("Accessory")
		accessory.Name = name
		accessory:SetAttribute(PIECE, true)
		local hold = Instance.new("Attachment")
		hold.Name = anchorName
		local holdAt = offset:Inverse() * anchor.CFrame
		hold.CFrame = holdAt
		hold.Parent = handle
		-- Already sized to this body: tell Roblox's accessory scaling so it doesn't scale it again
		-- (it shrank a cap inside an Rthro-shaped head), and hold the size and place after attaching.
		local original = Instance.new("Vector3Value")
		original.Name = "OriginalSize"
		original.Value = size
		original.Parent = handle
		local scaleType = part:FindFirstChild("AvatarPartScaleType")
		if scaleType and scaleType:IsA("StringValue") then
			scaleType:Clone().Parent = handle
		end
		handle.Parent = accessory
		humanoid:AddAccessory(accessory)
		handle.Size = size
		hold.CFrame = holdAt
		local weld = handle:FindFirstChild("AccessoryWeld")
		if weld and weld:IsA("Weld") then
			if weld.Part0 == handle then
				weld.C0, weld.C1 = holdAt, anchor.CFrame
			else
				weld.C0, weld.C1 = anchor.CFrame, holdAt
			end
		end
	else
		local holder = Instance.new("Model")
		holder.Name = name
		holder:SetAttribute(PIECE, true)
		handle.Parent = holder
		local weld = Instance.new("Weld")
		weld.Part0 = part
		weld.Part1 = handle
		weld.C0 = offset
		weld.Parent = handle
		holder.Parent = character
	end
end

-- How wide the head looks: a MeshPart head's own size, or an R6 head's mesh scale.
local function headWidth(head: BasePart): number
	if head:IsA("MeshPart") then
		return head.Size.X
	end
	local mesh = head:FindFirstChildOfClass("SpecialMesh")
	return if mesh then mesh.Scale.X * head.Size.Y else head.Size.Y * 1.25
end

-- Where a 3D piece goes, by slot. Each returns (body part, size, offset) or nil.
local PLACE = {}
-- The body attachment that holds each slot's piece.
local ANCHOR: { [string]: string } = {
	Head = "HatAttachment",
	Face = "FaceFrontAttachment",
	Back = "BodyBackAttachment",
	Vest = "BodyFrontAttachment",
	Wrist = "LeftWristRigAttachment",
}

-- A cap: its crown over the head, the brim forward (-Z), its top just above the head's top.
function PLACE.Head(character: Model, mesh: MeshPart)
	local head = character:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then
		return nil
	end
	local w = headWidth(head)
	local base = mesh.Size
	local s = w * 1.1 / base.X
	local size = Vector3.new(base.X * s, base.Y * s * 0.78, base.Z * s)
	local hat = head:FindFirstChild("HatAttachment")
	local top = if hat and hat:IsA("Attachment") then hat.Position.Y else head.Size.Y / 2
	local brim = (size.Z - size.X) / 2 -- the brim sticks out in front of the crown
	return head, size, CFrame.new(0, top - size.Y * 0.38, -brim * 0.95)
end

-- One shoe on each foot (R15 feet, or the bottom of R6 legs), sized to the foot.
local function feet(character: Model): { { part: BasePart, size: Vector3, offset: CFrame, anchor: string } }
	local out = {}
	for _, side in { "Left", "Right" } do
		local foot = character:FindFirstChild(`{side}Foot`)
		if foot and foot:IsA("BasePart") then
			local f = foot.Size
			local size = Vector3.new(f.X * 1.12, math.max(f.Y * 1.9, f.X * 0.62), f.Z * 1.16)
			table.insert(out, {
				part = foot,
				size = size,
				offset = CFrame.new(0, -f.Y / 2 + size.Y / 2 - 0.03, -f.Z * 0.06),
				anchor = `{side}FootAttachment`,
			})
		else
			local leg = character:FindFirstChild(`{side} Leg`)
			if leg and leg:IsA("BasePart") then
				local l = leg.Size
				local size = Vector3.new(l.X * 1.08, l.Y * 0.27, l.Z * 1.32)
				table.insert(out, {
					part = leg,
					size = size,
					offset = CFrame.new(0, -l.Y / 2 + size.Y / 2 - 0.03, -l.Z * 0.14),
					anchor = `{side}FootAttachment`,
				})
			end
		end
	end
	return out
end

local function hideOwn(character: Model, slot: string)
	local covers = COVERS[slot]
	if not covers then
		return
	end
	for _, accessory in character:GetChildren() do
		if accessory:IsA("Accessory") and not accessory:GetAttribute(PIECE) then
			if table.find(covers, accessory.AccessoryType) then
				local handle = accessory:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") and handle:GetAttribute(HIDDEN) == nil then
					handle:SetAttribute(HIDDEN, handle.Transparency)
					handle.Transparency = 1
				end
			end
		end
	end
end

-- The avatar's own Shirt or Pants, made to show `art` (made new if it had none).
local function flat(character: Model, className: "Shirt" | "Pants", art: string)
	local own = character:FindFirstChildOfClass(className)
	local property = if className == "Shirt" then "ShirtTemplate" else "PantsTemplate"
	if own then
		if own:GetAttribute(ORIGINAL) == nil then
			own:SetAttribute(ORIGINAL, (own :: any)[property])
		end
		(own :: any)[property] = art
	else
		local made = Instance.new(className)
		made.Name = `Threads{className}`
		made:SetAttribute(PIECE, true);
		(made :: any)[property] = art
		made.Parent = character
	end
	if className == "Shirt" then
		-- an avatar's own T-shirt picture would sit on top of the new top
		local graphic = character:FindFirstChildOfClass("ShirtGraphic")
		if graphic and graphic:GetAttribute(ORIGINAL) == nil then
			graphic:SetAttribute(ORIGINAL, graphic.Graphic)
			graphic.Graphic = ""
		end
	end
end

-- Everything from Threads off; the avatar exactly as it was.
function Dresser.undress(character: Model)
	for _, child in character:GetChildren() do
		if child:GetAttribute(PIECE) then
			child:Destroy()
		elseif child:GetAttribute(ORIGINAL) ~= nil then
			local was = child:GetAttribute(ORIGINAL)
			if child:IsA("Shirt") then
				child.ShirtTemplate = was
			elseif child:IsA("Pants") then
				child.PantsTemplate = was
			elseif child:IsA("ShirtGraphic") then
				child.Graphic = was
			end
			child:SetAttribute(ORIGINAL, nil)
		elseif child:IsA("Accessory") then
			local handle = child:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") and handle:GetAttribute(HIDDEN) ~= nil then
				handle.Transparency = handle:GetAttribute(HIDDEN)
				handle:SetAttribute(HIDDEN, nil)
			end
		end
	end
end

-- Puts `pieces` (Lifestyle items, one per slot) on the character, after taking off what was there.
-- `template(model)` gives a 3D piece's mesh. Returns how many pieces went on.
function Dresser.dress(character: Model, pieces: { any }, template: (string) -> Instance?): number
	Dresser.undress(character)
	local worn = 0
	for _, item in pieces do
		local ok, err = pcall(function()
			if item.look == "Shirt2D" and item.art then
				flat(character, "Shirt", item.art)
			elseif item.look == "Pants2D" and item.art then
				flat(character, "Pants", item.art)
			elseif item.model then
				local mesh = meshOf(template(item.model))
				if not mesh then
					return
				end
				if item.look == "Shoes3D" then
					for i, foot in feet(character) do
						attach(
							character,
							`Threads_{item.wear}{i}`,
							mesh,
							foot.size,
							foot.part,
							foot.offset,
							foot.anchor
						)
					end
				else
					local place = PLACE[item.wear]
					if not place then
						return
					end
					local part, size, offset = place(character, mesh)
					if not part then
						return
					end
					attach(
						character,
						`Threads_{item.wear}`,
						mesh,
						size,
						part,
						offset,
						ANCHOR[item.wear] or ""
					)
				end
			else
				return
			end
			hideOwn(character, item.wear)
			worn += 1
		end)
		if not ok then
			warn(`[Dresser] {item.id}: {err}`)
		end
	end
	return worn
end

Dresser.PIECE = PIECE

return Dresser
