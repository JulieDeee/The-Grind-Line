--!strict
-- Realistic props (data only): meshes made with Roblox Studio's AI mesh generator, loaded by asset
-- id when the server starts (PropService). Each prop is one or more mesh pieces placed relative to
-- the middle of the prop, at the size they were generated.
--
-- On the map, a prop goes where a placeholder part with a "Prop" attribute is (tools/build-map):
-- it's scaled to fit the placeholder's box and turned the way the placeholder faces. Some props
-- are also made by scripts (the car-wash tools, the mud on a car).

export type Piece = {
	name: string,
	mesh: string,
	texture: string?,
	size: Vector3, -- as generated
	offset: CFrame, -- from the middle of the prop
	look: ("Glass" | "Glow")?, -- see-through glass, or a glowing bulb
}

export type Light = {
	piece: string, -- the light comes from this piece
	color: Color3,
	brightness: number,
	range: number,
}

export type Prop = {
	size: Vector3, -- the whole prop, as generated
	pieces: { Piece },
	light: Light?,
	-- Players bump into it: "Box" (its outline) or "Precise" (its real shape; car-wash spots are
	-- found on it). Not solid if nil.
	solid: ("Box" | "Precise")?,
	forClients: boolean?, -- copied to ReplicatedStorage.PropMeshes for client scripts
}

-- Pictures (not meshes): mud splashed on a car, laid on the paint as a decal.
export type Images = { MudSplatter: string }
local Images: Images = {
	MudSplatter = "rbxassetid://96077765093233",
}

local Props: { [string]: Prop } = {
	-- A black metal wall lantern with glass panes and a bulb. Its wall plate is on its back (-Z).
	PorchLantern = {
		size = Vector3.new(1, 1.377, 0.995),
		pieces = {
			{
				name = "Frame",
				mesh = "rbxassetid://101577581759206",
				texture = "rbxassetid://115207791281730",
				size = Vector3.new(1, 1.377, 0.995),
				offset = CFrame.new(),
			},
			{
				name = "Glass",
				mesh = "rbxassetid://119159474095165",
				texture = "rbxassetid://139707883418147",
				size = Vector3.new(0.642, 0.629, 0.07),
				offset = CFrame.new(-0.002, 0.045, -0.43),
				look = "Glass",
			},
			{
				name = "Bulb",
				mesh = "rbxassetid://111002289353548",
				size = Vector3.new(0.292, 0.519, 0.299),
				offset = CFrame.new(0, -0.042, 0),
				look = "Glow",
			},
		},
		light = { piece = "Bulb", color = Color3.fromRGB(255, 204, 140), brightness = 2.2, range = 12 },
	},
	-- A dark blue family sedan. Its nose points -Z.
	Car = {
		size = Vector3.new(7, 4.848, 12.88),
		solid = "Precise",
		pieces = {
			{
				name = "Body",
				mesh = "rbxassetid://123124167540735",
				texture = "rbxassetid://109676025693957",
				size = Vector3.new(7, 4.335, 12.88),
				offset = CFrame.new(0, 0.257, 0),
			},
			{
				name = "Windows",
				mesh = "rbxassetid://125868718508347",
				texture = "rbxassetid://90874834834078",
				size = Vector3.new(5.331, 1.589, 6.52),
				offset = CFrame.new(0.005, 1.403, 0.866),
			},
			{
				name = "Wheels",
				mesh = "rbxassetid://98524457448210",
				texture = "rbxassetid://136626195483287",
				size = Vector3.new(6.591, 2.457, 10.664),
				offset = CFrame.new(0.01, -1.196, -0.078),
			},
			{
				name = "Lights",
				mesh = "rbxassetid://140495449199210",
				texture = "rbxassetid://76701013830020",
				size = Vector3.new(1.197, 1.031, 0.425),
				offset = CFrame.new(2.334, -0.087, 6.129),
			},
		},
	},
	-- A blue bucket of soapy water, set down beside the car during a car wash.
	Bucket = {
		size = Vector3.new(1.4, 1.431, 1.02),
		solid = "Box",
		pieces = {
			{
				name = "Bucket",
				mesh = "rbxassetid://107405605992439",
				texture = "rbxassetid://131633104672264",
				size = Vector3.new(1.4, 1.431, 1.02),
				offset = CFrame.new(),
			},
		},
	},
	-- A puffy patch of soap suds, left on the car where the mud was scrubbed (clients clone it).
	Foam = {
		size = Vector3.new(0.338, 0.25, 0.374),
		forClients = true,
		pieces = {
			{
				name = "Foam",
				mesh = "rbxassetid://100997413850093",
				texture = "rbxassetid://76706614217844",
				size = Vector3.new(0.338, 0.25, 0.374),
				offset = CFrame.new(),
			},
		},
	},
	-- Car-wash tools, held in the hand (EquipmentService).
	Sponge = {
		size = Vector3.new(0.719, 0.252, 0.55),
		pieces = {
			{
				name = "Sponge",
				mesh = "rbxassetid://138905610645045",
				texture = "rbxassetid://97993162140350",
				size = Vector3.new(0.719, 0.252, 0.55),
				offset = CFrame.new(),
			},
		},
	},
	-- A pistol-grip hose nozzle: grip down (-Y), spraying forward (-Z).
	Nozzle = {
		size = Vector3.new(0.272, 0.8, 0.613),
		pieces = {
			{
				name = "Nozzle",
				mesh = "rbxassetid://83815323006351",
				texture = "rbxassetid://91502243358687",
				size = Vector3.new(0.272, 0.8, 0.613),
				offset = CFrame.new(),
			},
		},
	},
	Cloth = {
		size = Vector3.new(0.782, 0.132, 0.8),
		pieces = {
			{
				name = "Cloth",
				mesh = "rbxassetid://77656966282388",
				texture = "rbxassetid://125703462239739",
				size = Vector3.new(0.782, 0.132, 0.8),
				offset = CFrame.new(),
			},
		},
	},
}

return {
	Props = Props,
	Images = Images,
}
