-- Puts Threads pieces on a character (Milestone 7.3; WardrobeService). On the server, so everyone
-- sees them. Works on any character: R15 at any body scale (classic or Rthro-shaped) and R6.
--
-- The player's own avatar is never changed for good:
--   * a 3D piece is a new accessory, sized to the wearer's head, torso, wrist or feet;
--   * a 2D top or pants change the avatar's own Shirt or Pants template, remembering the original;
--   * the avatar's own pieces that a worn piece stands in for (a hat under the cap, a layered jacket
--     under the denim jacket, layered shoes under the runners) are hidden, never removed; layered
--     clothing is kept aside, out of the character, and put back (playtest 2026-12-13: Roblox
--     doesn't draw the body under layered clothing, so made invisible it left a see-through hole);
--   * (F07.3) under a Threads hat the player's hair is hidden the same way unless they chose to keep
--     it ("Your hair under hats": Hide, the default, or Keep). F07.2: big hair swallowed the hats.
--   * (F07.3) a classic top or pants never goes on a body that can't show it (Util/ClassicFit: the
--     modern PBR bodies), and never when its picture failed to load on the wearer's screen: the
--     player's own clothes stay on, so nobody is left undressed or see-through.
--   * (2026-12-19) nor does a piece the player's own clothes, kept on, would hide (Util/OwnClothes:
--     shoes built into an outfit swallowed the runners); their own clothes stay on.
-- `undress` puts everything back exactly. Face, skin, body and other accessories are left alone.
-- (Part R) `dress` reports what actually went on: a piece counts only once it's on the body (a 3D
-- piece held to it), so the Wardrobe never says "Wearing" for a piece that isn't there.
-- A whole change (everything off, the new outfit on) happens in one step, with nothing that waits,
-- so no screen ever sees half of one.
--
-- Nothing added can collide, be touched, be hit by a query or weigh anything, so movement, jobs,
-- tools, bikes and animations work as before.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ClassicFit = require(ReplicatedStorage.Shared.Util.ClassicFit)
local OwnClothes = require(ReplicatedStorage.Shared.Util.OwnClothes)

local Dresser = {}

local PIECE = "ThreadsPiece" -- on everything added here
-- (F07.3) on the character while a kept hairstyle covers the Threads hat (the phone says so)
local HAIR_COVERS = "ThreadsHairCoversHat"

-- (2026-12-19) What Threads changed on the avatar's own pieces, to put back, per character: the
-- picture an own Shirt / Pants / ShirtGraphic showed, and an own accessory's transparency. Kept here
-- on the server, not in attributes: a picture's address can pass Roblox's 50 characters, and an
-- instance's attributes share 1,024 bytes, so a refused write stopped the piece; nothing else reads
-- them, so nothing needs them sent to anyone.
local kept: { [Model]: { [Instance]: any } } = {}
local function keptFor(character: Model): { [Instance]: any }
	local record = kept[character]
	if not record then
		local made = {}
		kept[character] = made
		record = made
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(game) and kept[character] == made then
				kept[character] = nil
			end
		end)
	end
	return record
end

-- hair: "Hide" (hidden under a Threads hat, the default) or "Keep". skip: item ids not to put on
-- (their picture failed to load on the wearer's screen).
export type Options = { hideHair: boolean?, hair: string?, skip: { [string]: boolean }? }

local BLOCKY_TORSO = "7430071038" -- the mesh of R15's default blocky UpperTorso (PLACE.Vest)

local A = Enum.AccessoryType
-- The avatar's own accessory types each slot stands in for while it's worn (hidden, not removed;
-- Util/OwnClothes keeps the list, which the phone reads too).
local COVERS = OwnClothes.COVERS

-- How a head piece sits, by item, measured on the head itself (F07.3): from the top of the head
-- down to the eye line (FaceFrontAttachment) is the head's "brow depth". width × the head's width;
-- depth: the hat's height as a share of the brow depth; crown: how far its top rises above the head,
-- as a share of the brow depth; brim: how far its brim sticks out in front, as a share of the extra
-- depth. (7.3's fixed share of the hat's own height sat the caps over the eyes on classic heads and
-- let modern heads' crowns come through: F07.2, tuned on its five bodies 2026-12-18.)
local HATS: { [string]: { width: number, depth: number, crown: number, brim: number } } = {
	ThreadsBaseballCap = { width = 1.1, depth = 0.95, crown = 0.12, brim = 0.95 },
	MaplewoodProfessionalCap = { width = 1.1, depth = 0.95, crown = 0.12, brim = 0.95 },
	-- (a knit beanie rises higher above the head than a cap; its cuff sits just above the brows)
	ThreadsBeanie = { width = 1.12, depth = 1.0, crown = 0.24, brim = 0 },
}
local HAT = HATS.ThreadsBaseballCap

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

-- (Part R) Whether a piece's handle is in the character and held to it (a weld, or the RigidConstraint
-- Roblox uses under the Avatar Joint Upgrade).
local function held(handle: BasePart, character: Model): boolean
	if not handle:IsDescendantOf(character) then
		return false
	end
	for _, d in handle:GetChildren() do
		if d:IsA("JointInstance") and d.Part0 and d.Part1 and d.Enabled then
			return true
		elseif d:IsA("RigidConstraint") and d.Attachment0 and d.Attachment1 and d.Enabled then
			return true
		end
	end
	return false
end

-- A copy of the mesh held at `offset` in `part`'s space. Normally an accessory held by the body's
-- own attachment in that part (`anchorName`: HatAttachment, LeftFootAttachment, ...), the way Roblox
-- attaches every accessory, so it follows the body at any scale. (An accessory without a matching
-- attachment would be pinned to the head by Roblox's old hat rule, so then it's a plain model welded
-- by hand.) Returns the handle.
local function attach(
	character: Model,
	name: string,
	mesh: MeshPart,
	size: Vector3,
	part: BasePart,
	offset: CFrame,
	anchorName: string
): BasePart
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
		-- Held by this part's attachment, even where another part has one of the same name (an R15
		-- hand has a wrist attachment too).
		local weld = handle:FindFirstChild("AccessoryWeld")
		if weld and weld:IsA("Weld") then
			weld.Part0, weld.Part1 = handle, part
			weld.C0, weld.C1 = holdAt, anchor.CFrame
		end
		-- (Part R) Under the Avatar Joint Upgrade (live in December 2026) Roblox holds an accessory
		-- with a RigidConstraint instead of a weld: the same rule, this part's own attachment.
		for _, d in handle:GetChildren() do
			if d:IsA("RigidConstraint") then
				d.Attachment0, d.Attachment1 = hold, anchor
			end
		end
		if not held(handle, character) then
			-- nothing holds it (Roblox's way changed again): welded by hand, so it's never left behind
			local own = Instance.new("Weld")
			own.Name = "ThreadsWeld"
			own.Part0, own.Part1 = handle, part
			own.C0, own.C1 = holdAt, anchor.CFrame
			own.Parent = handle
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
	return handle
end

-- How wide the head looks: a MeshPart head's own size, or an R6 head's mesh scale.
local function headWidth(head: BasePart): number
	if head:IsA("MeshPart") then
		return head.Size.X
	end
	local mesh = head:FindFirstChildOfClass("SpecialMesh")
	return if mesh then mesh.Scale.X * head.Size.Y else head.Size.Y * 1.25
end

local function partOf(character: Model, ...: string): BasePart?
	for _, name in { ... } do
		local p = character:FindFirstChild(name)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return nil
end

local function attachmentY(part: BasePart, name: string, default: number): number
	local a = part:FindFirstChild(name)
	return if a and a:IsA("Attachment") then a.Position.Y else default
end

-- Where a 3D piece goes, by slot. Each returns (body part, size, offset, attachment name) or nil.
type Place = (Model, MeshPart, string) -> (BasePart?, Vector3?, CFrame?, string?)
local PLACE: { [string]: Place } = {}

-- A hat: its crown just over the top of the head, its lower edge above the eyes, any brim forward
-- (-Z). (F07.3) The top is the head's own top: a modern head's HatAttachment can sit well below it.
function PLACE.Head(character, mesh, id)
	local head = partOf(character, "Head")
	if not head then
		return nil
	end
	local fit = HATS[id] or HAT
	local w = headWidth(head)
	local base = mesh.Size
	local s = w * fit.width / base.X
	local top = attachmentY(head, "HatAttachment", head.Size.Y / 2)
	if head:IsA("MeshPart") then
		top = math.max(top, head.Size.Y / 2)
	end
	local eye = attachmentY(head, "FaceFrontAttachment", 0)
	local depth = math.max(top - eye, w * 0.35)
	local size = Vector3.new(base.X * s, depth * fit.depth, base.Z * s)
	local brim = (size.Z - size.X) / 2 -- the brim sticks out in front of the crown
	return head, size, CFrame.new(0, top + depth * fit.crown - size.Y / 2, -brim * fit.brim), "HatAttachment"
end

-- Glasses: as wide as the face, the lenses at the eyes, the frame just in front of the face and the
-- arms back over the ears.
function PLACE.Face(character, mesh)
	local head = partOf(character, "Head")
	if not head then
		return nil
	end
	local w = headWidth(head)
	local base = mesh.Size
	local s = w * 0.98 / base.X
	local size = base * s
	local face = head:FindFirstChild("FaceFrontAttachment")
	local fy = if face and face:IsA("Attachment") then face.Position.Y else 0
	local fz = if face and face:IsA("Attachment") then face.Position.Z else -head.Size.Z / 2
	return head, size, CFrame.new(0, fy + w * 0.1, fz + size.Z * 0.42), "FaceFrontAttachment"
end

-- A vest: round the upper body from the shoulders to the waist, over whatever top is worn.
function PLACE.Vest(character, _mesh)
	local upper = partOf(character, "UpperTorso", "Torso")
	if not upper then
		return nil
	end
	local lower = partOf(character, "LowerTorso")
	local t = upper.Size
	local height = if lower then t.Y + lower.Size.Y * 0.7 else t.Y * 0.96
	-- (7.6) A box-shaped torso (R6, or R15's default blocky torso) has square corners the vest's
	-- rounded shape can't hold at 1.1 x 1.3: they came through at the shoulders and sides. Those get a
	-- roomier fit; rounded torsos keep the approved one.
	local box = not upper:IsA("MeshPart")
		or string.find((upper :: MeshPart).MeshId, BLOCKY_TORSO, 1, true) ~= nil
	local size = if box
		then Vector3.new(t.X * 1.35, height, t.Z * 1.75)
		else Vector3.new(t.X * 1.1, height, t.Z * 1.3)
	local top = t.Y / 2 + 0.04
	return upper, size, CFrame.new(0, top - size.Y / 2, 0), "BodyFrontAttachment"
end

-- A backpack: centred on the upper back, its flap facing out (the model's front turned to +Z).
function PLACE.Back(character, mesh)
	local upper = partOf(character, "UpperTorso", "Torso")
	if not upper then
		return nil
	end
	local t = upper.Size
	local base = mesh.Size
	local s = t.X * 0.62 / base.X
	local size = Vector3.new(base.X * s, base.Y * s, base.Z * s * 0.7)
	return upper,
		size,
		CFrame.new(0, -t.Y * 0.04, t.Z / 2 + size.Z * 0.42) * CFrame.Angles(0, math.pi, 0),
		"BodyBackAttachment"
end

-- A watch on the left wrist, the dial on the outside of the arm. The model's strap loops round its
-- X axis with the dial toward -Z; turned so the loop goes round the arm and the dial faces out (-X).
function PLACE.Wrist(character, mesh)
	local arm = partOf(character, "LeftLowerArm")
	local r6 = false
	if not arm then
		arm = partOf(character, "Left Arm")
		r6 = true
	end
	if not arm then
		return nil
	end
	local a = arm.Size
	local around = math.max(a.X, a.Z) * 1.14
	local band = if r6 then a.Y * 0.13 else a.Y * 0.26
	local base = mesh.Size
	local size = Vector3.new(band, around * base.Y / base.Z, around)
	local y = if r6 then -a.Y / 2 + a.Y * 0.27 else -a.Y / 2 + band / 2 + a.Y * 0.05
	local turn = CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
	return arm,
		size,
		CFrame.new(0, y, 0) * turn,
		if r6 then "LeftGripAttachment" else "LeftWristRigAttachment"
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

-- (playtest 2026-12-13) The avatar's own layered clothing taken off while a Threads piece covers
-- it. Roblox doesn't draw the body under layered clothing, so hiding it (Transparency 1) left a see-
-- through hole where the Threads top should show; it's kept out of the character instead.
local stashes: { [Model]: Folder } = {}

local function stash(character: Model, accessory: Accessory)
	local folder = stashes[character]
	if not folder then
		local made = Instance.new("Folder")
		made.Name = "DresserStash"
		made.Parent = ServerStorage
		folder = made
		stashes[character] = made
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(game) and stashes[character] == made then
				stashes[character] = nil
				made:Destroy()
			end
		end)
	end
	accessory.Parent = folder
end

local function unstash(character: Model)
	local folder = stashes[character]
	if not folder then
		return
	end
	stashes[character] = nil
	for _, accessory in folder:GetChildren() do
		accessory.Parent = character
	end
	folder:Destroy()
end

local function hideOwn(character: Model, covers: { Enum.AccessoryType }?)
	if not covers then
		return
	end
	for _, accessory in character:GetChildren() do
		if accessory:IsA("Accessory") and not accessory:GetAttribute(PIECE) then
			if table.find(covers, accessory.AccessoryType) then
				local handle = accessory:FindFirstChild("Handle")
				if handle and handle:FindFirstChildOfClass("WrapLayer") then
					stash(character, accessory)
				elseif handle and handle:IsA("BasePart") and keptFor(character)[handle] == nil then
					keptFor(character)[handle] = handle.Transparency
					handle.Transparency = 1
				end
			end
		end
	end
end

-- (F07.3) The highest point of a part's box, in the head's own space.
local function topIn(head: BasePart, part: BasePart): number
	local half = part.Size / 2
	local top = -math.huge
	for _, x in { -1, 1 } do
		for _, y in { -1, 1 } do
			for _, z in { -1, 1 } do
				local corner = part.CFrame:PointToWorldSpace(Vector3.new(half.X * x, half.Y * y, half.Z * z))
				top = math.max(top, head.CFrame:PointToObjectSpace(corner).Y)
			end
		end
	end
	return top
end

-- (F07.3) Whether the player's own hair, shown, rises above the Threads hat's crown (it hides the
-- hat: F07.2's beanie vanished in dreads with a built-in beanie).
local function hairCoversHat(character: Model): boolean
	local head = partOf(character, "Head")
	local hat = character:FindFirstChild("Threads_Head")
	local hatHandle = hat and hat:FindFirstChild("Handle")
	if not (head and hatHandle and hatHandle:IsA("BasePart")) then
		return false
	end
	local hatTop = topIn(head, hatHandle)
	for _, accessory in character:GetChildren() do
		if accessory:IsA("Accessory") and accessory.AccessoryType == A.Hair and not accessory:GetAttribute(PIECE) then
			local handle = accessory:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") and handle.Transparency < 1 and topIn(head, handle) > hatTop then
				return true
			end
		end
	end
	return false
end

-- The avatar's own Shirt or Pants, made to show `art` (made new if it had none).
local function flat(character: Model, className: "Shirt" | "Pants", art: string)
	local own = character:FindFirstChildOfClass(className)
	local property = if className == "Shirt" then "ShirtTemplate" else "PantsTemplate"
	if own then
		if keptFor(character)[own] == nil then
			keptFor(character)[own] = (own :: any)[property]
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
		if graphic and keptFor(character)[graphic] == nil then
			keptFor(character)[graphic] = graphic.Graphic
			graphic.Graphic = ""
		end
	end
end

-- Everything from Threads off; the avatar exactly as it was (hair included).
function Dresser.undress(character: Model)
	unstash(character)
	character:SetAttribute(HAIR_COVERS, nil)
	local record = kept[character] or {}
	for _, child in character:GetChildren() do
		if child:GetAttribute(PIECE) then
			child:Destroy()
		elseif record[child] ~= nil then
			local was = record[child]
			if child:IsA("Shirt") then
				child.ShirtTemplate = was
			elseif child:IsA("Pants") then
				child.PantsTemplate = was
			elseif child:IsA("ShirtGraphic") then
				child.Graphic = was
			end
			record[child] = nil
		elseif child:IsA("Accessory") then
			local handle = child:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") and record[handle] ~= nil then
				handle.Transparency = record[handle]
				record[handle] = nil
			end
		end
	end
end

-- (F07.3) Whether a piece can go on this character now: a classic top or pants needs a body that
-- shows classic clothing (Util/ClassicFit). (2026-12-19) And the player's own clothes, kept on,
-- mustn't hide it (Util/OwnClothes): shoes built into their own outfit swallowed the Threads runners.
-- `aside`: the own accessory types the outfit going on sets aside.
function Dresser.canShow(character: Model, item: any, aside: { [Enum.AccessoryType]: boolean }?): boolean
	if ClassicFit.blocks(character, item) then
		return false
	end
	-- the avatar's own pieces: those on the character and those kept aside now (they come back
	-- when the piece that set them aside comes off)
	local own = character:GetChildren()
	local folder = stashes[character]
	if folder then
		for _, accessory in folder:GetChildren() do
			table.insert(own, accessory)
		end
	end
	return not OwnClothes.hides(character, item, aside, own)
end

-- Puts `pieces` (Lifestyle items, one per slot) on the character, after taking off what was there.
-- `template(model)` gives a 3D piece's mesh. Returns how many pieces went on, the ids of those left
-- off (this body can't show them, their picture failed to load, or they couldn't be put on): for
-- those the player's own clothes stay on; and (Part R) the ids of those actually on the body.
function Dresser.dress(
	character: Model,
	pieces: { any },
	template: (string) -> Instance?,
	options: Options?
): (number, { string }, { string })
	-- Everything is worked out before anything comes off, so the change is one step.
	local skip = if options and options.skip then options.skip else {}
	local keepHair = options ~= nil and options.hair == "Keep"
	local hideHair = not keepHair
	local leftOff: { string } = {}
	local ready: { { item: any, mesh: MeshPart? } } = {}
	-- (2026-12-19) the own clothes this outfit sets aside can't hide its other pieces
	local goingOn: { any } = {}
	for _, item in pieces do
		if not skip[item.id] and not ClassicFit.blocks(character, item) then
			table.insert(goingOn, item)
		end
	end
	local aside = OwnClothes.setAside(goingOn)
	for _, item in pieces do
		if skip[item.id] or not Dresser.canShow(character, item, aside) then
			table.insert(leftOff, item.id)
		elseif item.model then
			local ok, mesh = pcall(function()
				return meshOf(template(item.model))
			end)
			if ok and mesh then
				table.insert(ready, { item = item, mesh = mesh })
			else
				table.insert(leftOff, item.id)
			end
		elseif item.art then
			table.insert(ready, { item = item })
		end
	end

	Dresser.undress(character)
	local worn = 0
	local on: { string } = {}
	local hairCovers = false
	for _, entry in ready do
		local item = entry.item
		local ok, result = pcall(function(): boolean
			if item.look == "Shirt2D" and item.art then
				flat(character, "Shirt", item.art)
			elseif item.look == "Pants2D" and item.art then
				flat(character, "Pants", item.art)
			elseif item.model then
				local mesh = entry.mesh :: MeshPart
				if item.look == "Shoes3D" then
					local shoes = feet(character)
					if #shoes == 0 then
						return false
					end
					for i, foot in shoes do
						local handle = attach(
							character,
							`Threads_{item.wear}{i}`,
							mesh,
							foot.size,
							foot.part,
							foot.offset,
							foot.anchor
						)
						if not held(handle, character) then
							return false
						end
					end
				else
					local place = PLACE[item.wear]
					if not place then
						return false
					end
					local part, size, offset, anchor = place(character, mesh, item.id)
					if not (part and size and offset) then
						return false
					end
					local handle =
						attach(character, `Threads_{item.wear}`, mesh, size, part, offset, anchor or "")
					if not held(handle, character) then
						return false
					end
				end
			else
				return false
			end
			hideOwn(character, COVERS[item.wear])
			if item.wear == "Head" and hideHair then
				hideOwn(character, { A.Hair })
			elseif item.wear == "Head" and hairCoversHat(character) then
				hairCovers = true -- kept by choice; the phone says so (told after the change)
			end
			return true
		end)
		if ok and result == true then
			worn += 1
			table.insert(on, item.id)
		else
			if not ok then
				warn(`[Dresser] {item.id}: {result}`)
			end
			-- (Part R) reported, never counted as on, and no half of it left behind (one shoe)
			for _, child in character:GetChildren() do
				if
					child:GetAttribute(PIECE)
					and string.find(child.Name, `Threads_{item.wear}`, 1, true) == 1
				then
					child:Destroy()
				end
			end
			table.insert(leftOff, item.id)
		end
	end
	if hairCovers then
		-- (2026-12-19) written once the change is done, and never able to stop it (a character's
		-- attributes share 1,024 bytes)
		pcall(function()
			character:SetAttribute(HAIR_COVERS, true)
		end)
	end
	return worn, leftOff, on
end

Dresser.PIECE = PIECE
Dresser.HAIR_COVERS = HAIR_COVERS

return Dresser
