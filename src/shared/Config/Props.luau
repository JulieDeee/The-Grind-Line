--!strict
-- Realistic props (data only): meshes made with Roblox Studio's AI mesh generator, loaded by asset
-- id when the server starts (PropService). Each prop is one or more mesh pieces placed relative to
-- the middle of the prop, at the size they were generated.
--
-- On the map, a prop goes where a placeholder part with a "Prop" attribute is (tools/build-map):
-- it's scaled to fit the placeholder's box and turned the way the placeholder faces. Some props
-- are also made by scripts (the car-wash tools, the mud on a car).

local Hartwell = require(script.Parent.Hartwell)

export type Piece = {
	name: string,
	mesh: string,
	texture: string?,
	size: Vector3, -- as generated
	offset: CFrame, -- from the middle of the prop
	look: ("Glass" | "Glow")?, -- see-through glass, or a glowing bulb
	-- Painted one plain color instead of its generated picture (a black TV, a black trash bag).
	color: Color3?,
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
export type Images = {
	MudSplatter: string,
	WindowGrime: string,
	WindowSoap: string,
	FloorDust: string,
	SurfaceDust: string,
	DriveGrime: string,
	Hose: string,
}
local Images: Images = {
	MudSplatter = "rbxassetid://96077765093233",
	-- Window cleaning (tools/textures/make-window-dirt.luau): see-through patches on the glass.
	WindowGrime = "rbxassetid://105790346779063",
	WindowSoap = "rbxassetid://72251260995685",
	-- Ground dirt (tools/textures/make-ground-dirt.luau): soft patches laid flat that blend together.
	FloorDust = "rbxassetid://70457139445851", -- an apartment floor, vacuumed up
	SurfaceDust = "rbxassetid://97217143765972", -- furniture tops, wiped off
	DriveGrime = "rbxassetid://134290733566072", -- driveways and sidewalks, pressure washed
	-- The pressure washer's hose (tools/textures/make-hose.luau): black rubber, round, drawn along a Beam.
	Hose = "rbxassetid://75803606568511",
}

-- A prop that is one mesh. `turn` turns it from how it was generated to how it's used (a leaf
-- generated standing up is laid flat).
local function single(name: string, mesh: number, texture: number, size: Vector3, turn: CFrame?): Prop
	return {
		size = size,
		forClients = true,
		pieces = {
			{
				name = name,
				mesh = `rbxassetid://{mesh}`,
				texture = `rbxassetid://{texture}`,
				size = size,
				offset = turn or CFrame.new(),
			},
		},
	}
end

local FLAT = CFrame.Angles(-math.pi / 2, 0, 0) -- generated standing up (in X and Y): lay it down

local Props: { [string]: Prop } = {
	-- Garden job (WorkController clones these): a dandelion weed, flowers to plant (one of each kind
	-- per spot), a potted seedling waiting by each hole, and fallen leaves (generated standing up).
	Weed = single("Weed", 94368704938662, 94564824671096, Vector3.new(1.171, 1, 1.066)),
	-- Lawn job: a tuft of tall uncut grass on each mowing spot (shrunk into the ground when cut).
	GrassTuft = single("GrassTuft", 92194967443786, 122174539430901, Vector3.new(1.236, 1.1, 1.195)),
	Petunia = single("Petunia", 135890248997149, 88536361198935, Vector3.new(0.992, 0.602, 1)),
	Marigold = single("Marigold", 102694295765799, 99626620241579, Vector3.new(0.929, 1.1, 0.905)),
	Pansy = single("Pansy", 110987910445922, 112703901516150, Vector3.new(0.995, 0.812, 1)),
	-- realistic cottage-bed clumps (the same as Maplewood Park's): tall salvia and phlox for the back of a
	-- bed, low catmint and alyssum for the front
	Salvia = single("Salvia", 101656223458119, 127605967343018, Vector3.new(1, 0.646, 0.992)),
	Phlox = single("Phlox", 95114310321972, 110077220461153, Vector3.new(0.978, 0.981, 1)),
	Catmint = single("Catmint", 105375706435107, 76936880916735, Vector3.new(0.997, 0.707, 1)),
	Alyssum = single("Alyssum", 80248309788312, 94782559637073, Vector3.new(0.967, 0.586, 1)),
	Seedling = single("Seedling", 125755020455289, 134162723240655, Vector3.new(0.643, 1, 0.646)),
	MapleLeaf = single("MapleLeaf", 135338627393578, 97587744667331, Vector3.new(0.0698, 0.08, 0.0104), FLAT),
	OakLeaf = single("OakLeaf", 134293911062689, 85266245797042, Vector3.new(0.0424, 0.06, 0.00715), FLAT),
	-- Garden tools, held in the hand (EquipmentService). Turned so they point forward (-Z): the
	-- trowel was generated standing up, blade on top; the watering can with its spout to -X.
	Trowel = single(
		"Trowel",
		125090551232734,
		133581815063769,
		Vector3.new(0.0456, 0.2, 0.02),
		CFrame.Angles(-math.pi / 2, 0, 0)
	),
	WateringCan = single(
		"WateringCan",
		135506746974017,
		93052423565625,
		Vector3.new(0.8, 0.657, 0.392),
		CFrame.Angles(0, -math.pi / 2, 0)
	),
	-- A steel rake on a wooden handle: head forward and down (-Z), handle rising back (+Z).
	Rake = single("Rake", 131307081452462, 73619639211034, Vector3.new(0.1663, 0.3, 0.5216)),
	-- A shop push broom (2026-12-11, floor sweeping), standing up: the block head and its black
	-- bristles at the bottom, the wooden handle straight up the middle (+Y).
	Broom = single("Broom", 134363068506362, 87387429912233, Vector3.new(1.5, 2.972, 0.328)),
	-- Shop deliveries (2026-12-11): a taped cardboard box for Hartwell Hardware's orders and a
	-- boutique shopping bag (handles up, +Y) for Threads'. Carried in both hands, left on the doorstep.
	HartwellBox = single("HartwellBox", 118764021968948, 75279987229671, Vector3.new(1.2017, 0.8089, 1.2)),
	ThreadsBag = single("ThreadsBag", 135291844760033, 96048140766583, Vector3.new(0.8142, 1.0777, 0.5)),
	-- A red push mower: engine and deck forward (-Z), grass bag and handle at the back (+Z).
	Mower = single("Mower", 84357864586700, 125853617160084, Vector3.new(2.067, 3, 3.569)),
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
	-- A dark blue family sedan, nose to -Z. Parked only if none of the StoreCars below will load.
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
		forClients = true, -- the Shopping app's product picture (PhoneController)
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
	-- Window cleaning tools, on a pole (EquipmentService): the head across the top, its handle socket
	-- pointing down (-Y) to the pole, facing forward (-Z).
	Squeegee = {
		size = Vector3.new(0.512, 0.45, 0.073),
		forClients = true, -- the Shopping app's product picture (PhoneController)
		pieces = {
			{
				name = "Squeegee",
				mesh = "rbxassetid://117999745804723",
				texture = "rbxassetid://123544937223412",
				size = Vector3.new(0.512, 0.45, 0.073),
				offset = CFrame.new(),
			},
		},
	},
	-- Grocery delivery: a brown paper bag full of groceries (a baguette, celery, fruit), carried
	-- hugged in front (EquipmentService) and waiting on the Maple Market counter (JobService).
	GroceryBag = {
		size = Vector3.new(0.774, 1.237, 0.6),
		forClients = true, -- left on the doorstep when an order is delivered (WorkController)
		pieces = {
			{
				name = "GroceryBag",
				mesh = "rbxassetid://130260343191988",
				texture = "rbxassetid://87257505407105",
				size = Vector3.new(0.774, 1.237, 0.6),
				offset = CFrame.new(),
			},
		},
	},
	-- A paper lawn bag full of leaves, left where a leaf pile was when a leaf job is done
	-- (JobService).
	LeafBag = {
		size = Vector3.new(1.415, 1.943, 1.2),
		pieces = {
			{
				name = "LeafBag",
				mesh = "rbxassetid://134042583881180",
				texture = "rbxassetid://81954048322994",
				size = Vector3.new(1.415, 1.943, 1.2),
				offset = CFrame.new(),
			},
		},
	},
	-- A handheld leaf blower (EquipmentService): top handle in the right hand, the tube pointing
	-- forward and down (+Z as generated).
	Blower = {
		size = Vector3.new(0.571, 1.4, 1.945),
		forClients = true, -- the Shopping app's product picture (PhoneController)
		pieces = {
			{
				name = "Blower",
				mesh = "rbxassetid://99681124387311",
				texture = "rbxassetid://130956357106602",
				size = Vector3.new(0.571, 1.4, 1.945),
				offset = CFrame.new(),
			},
		},
	},
	-- A strip washer: a microfiber sleeve on a T-bar.
	Washer = {
		size = Vector3.new(0.497, 0.5, 0.179),
		pieces = {
			{
				name = "Washer",
				mesh = "rbxassetid://83042803524463",
				texture = "rbxassetid://131547677321395",
				size = Vector3.new(0.497, 0.5, 0.179),
				offset = CFrame.new(),
			},
		},
	},
	-- House cleaning (Milestone 3): the living room kit in the upstairs apartments (the kit places
	-- placeholders, src/kit/Apartment.luau), fronts facing -Z as generated.
	Sofa = {
		size = Vector3.new(7, 2.462, 2.613),
		pieces = {
			{
				name = "Sofa",
				mesh = "rbxassetid://71203710916872",
				texture = "rbxassetid://71373363127004",
				size = Vector3.new(7, 2.462, 2.613),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	CoffeeTable = {
		size = Vector3.new(3.602, 1.182, 2.2),
		pieces = {
			{
				name = "CoffeeTable",
				mesh = "rbxassetid://82092635034891",
				texture = "rbxassetid://111170112287347",
				size = Vector3.new(3.602, 1.182, 2.2),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	TVStand = {
		size = Vector3.new(5, 1.792, 1.511),
		pieces = {
			{
				name = "TVStand",
				mesh = "rbxassetid://126903436446361",
				texture = "rbxassetid://135224256480501",
				size = Vector3.new(5, 1.792, 1.511),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	Television = {
		size = Vector3.new(3.595, 2.6, 0.775),
		pieces = {
			{
				name = "Television",
				mesh = "rbxassetid://85778222240574",
				texture = "rbxassetid://71302720937233",
				size = Vector3.new(3.595, 2.6, 0.775),
				offset = CFrame.new(),
				color = Color3.fromRGB(22, 22, 24), -- generated pale grey all over
			},
		},
		solid = "Box",
	},
	Armchair = {
		size = Vector3.new(2.571, 2.771, 3),
		pieces = {
			{
				name = "Armchair",
				mesh = "rbxassetid://124318739788110",
				texture = "rbxassetid://100088923847943",
				size = Vector3.new(2.571, 2.771, 3),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	SideTable = {
		size = Vector3.new(1.6, 2.414, 1.596),
		pieces = {
			{
				name = "SideTable",
				mesh = "rbxassetid://125935919715564",
				texture = "rbxassetid://107857899346285",
				size = Vector3.new(1.6, 2.414, 1.596),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	Bookshelf = {
		size = Vector3.new(3.444, 4.885, 1.3),
		pieces = {
			{
				name = "Bookshelf",
				mesh = "rbxassetid://130389077773301",
				texture = "rbxassetid://110896258037380",
				size = Vector3.new(3.444, 4.885, 1.3),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	-- The rest of each upstairs apartment (2026-12-09): a bed, a dining table with four chairs and a
	-- lounge chair with its footrest (the kitchenette is the downstairs one, copied by the kit).
	-- Fronts facing -Z as generated. The bed is stretched from 5.6 by 5.5 to a full length.
	Bed = {
		size = Vector3.new(5.2, 3.386, 7),
		pieces = {
			{
				name = "Bed",
				mesh = "rbxassetid://106748151490413",
				texture = "rbxassetid://71875660598080",
				size = Vector3.new(5.2, 3.386, 7),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	DiningSet = {
		size = Vector3.new(5.224, 3.2, 4.949),
		pieces = {
			{
				name = "DiningSet",
				mesh = "rbxassetid://136735859190051",
				texture = "rbxassetid://73417789074364",
				size = Vector3.new(5.224, 3.2, 4.949),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	LoungeChair = {
		size = Vector3.new(2.644, 3.2, 3.983),
		pieces = {
			{
				name = "LoungeChair",
				mesh = "rbxassetid://93167568664004",
				texture = "rbxassetid://138324670751365",
				size = Vector3.new(2.644, 3.2, 3.983),
				offset = CFrame.new(),
			},
		},
		solid = "Box",
	},
	-- Your home's furniture (Milestone 7.2, Config/Lifestyle): one prop per piece, named as its
	-- catalog id. Shared with clients (forClients): each player's own screen builds their home from
	-- these, with no collision (HomeController). Fronts face -Z as generated. Samples first, for
	-- visual approval (2026-12-12): the sofa in each collection. Sizes match the studio's own
	-- furniture, about 5 studs a metre (the desk top 3.6 high, the bed 13.2 long): the generated
	-- sofas were enlarged 1.4 times at your request (2026-12-12), to about 10.4 by 4.2 studs.
	ModernComfortSofa = single(
		"ModernComfortSofa",
		80165256677212,
		107888601042015,
		Vector3.new(10.419, 4.2, 5.02)
	),
	UrbanLivingSofa = single(
		"UrbanLivingSofa",
		76205116460542,
		91773698653130,
		Vector3.new(10.387, 4.2, 4.866)
	),
	NaturalRetreatSofa = single(
		"NaturalRetreatSofa",
		85650493733829,
		86619593214023,
		Vector3.new(10.503, 4.2, 3.881)
	),
	-- An upright vacuum cleaner (EquipmentService): handle up, the floor head at the bottom.
	Vacuum = {
		size = Vector3.new(0.674, 1.827, 1.2),
		forClients = true, -- the Shopping app's product picture (PhoneController)
		pieces = {
			{
				name = "Vacuum",
				mesh = "rbxassetid://85833803867743",
				texture = "rbxassetid://84218882315090",
				size = Vector3.new(0.674, 1.827, 1.2),
				offset = CFrame.new(),
			},
		},
	},
	-- Trash on an apartment floor, picked up during house cleaning (WorkController), and the bag
	-- it goes in.
	PizzaBox = {
		size = Vector3.new(1.174, 0.25, 1.194),
		pieces = {
			{
				name = "PizzaBox",
				mesh = "rbxassetid://139470558923637",
				texture = "rbxassetid://78455788457137",
				size = Vector3.new(1.174, 0.25, 1.194),
				offset = CFrame.new(),
			},
		},
		forClients = true,
	},
	SodaCan = {
		size = Vector3.new(0.228, 0.223, 0.3),
		pieces = {
			{
				name = "SodaCan",
				mesh = "rbxassetid://82202905723560",
				texture = "rbxassetid://110637063014025",
				size = Vector3.new(0.228, 0.223, 0.3),
				offset = CFrame.new(),
			},
		},
		forClients = true,
	},
	PaperBall = {
		size = Vector3.new(0.436, 0.45, 0.441),
		pieces = {
			{
				name = "PaperBall",
				mesh = "rbxassetid://132719930989345",
				texture = "rbxassetid://123868368642054",
				size = Vector3.new(0.436, 0.45, 0.441),
				offset = CFrame.new(),
			},
		},
		forClients = true,
	},
	TrashBag = {
		size = Vector3.new(1.2, 1.261, 0.835),
		pieces = {
			{
				name = "TrashBag",
				mesh = "rbxassetid://87281970058755",
				texture = "rbxassetid://131346278166748",
				size = Vector3.new(1.2, 1.261, 0.835),
				offset = CFrame.new(),
				color = Color3.fromRGB(28, 28, 30), -- generated white
			},
		},
		forClients = true,
	},
	-- Fence painting (EquipmentService): a paintbrush (bristles up as generated) and an open can of
	-- white paint with a wire handle.
	PaintBrush = {
		size = Vector3.new(0.34, 0.932, 0.12),
		forClients = true, -- the Shopping app's product picture (PhoneController)
		pieces = {
			{
				name = "PaintBrush",
				mesh = "rbxassetid://106937203807982",
				texture = "rbxassetid://85948651236612",
				size = Vector3.new(0.34, 0.932, 0.12),
				offset = CFrame.new(),
			},
		},
	},
	PaintCan = {
		size = Vector3.new(0.8, 1.014, 0.738),
		pieces = {
			{
				name = "PaintCan",
				mesh = "rbxassetid://76406941198950",
				texture = "rbxassetid://112213050799891",
				size = Vector3.new(0.8, 1.014, 0.738),
				offset = CFrame.new(),
			},
		},
	},
	-- Pressure washing (EquipmentService, JobService): the spray gun with its lance, and the
	-- machine on wheels set down beside the work.
	WasherGun = {
		size = Vector3.new(0.184, 0.7, 1.049),
		forClients = true, -- the Shopping app's product picture (PhoneController)
		pieces = {
			{
				name = "WasherGun",
				mesh = "rbxassetid://104856193046780",
				texture = "rbxassetid://78243409050584",
				size = Vector3.new(0.184, 0.7, 1.049),
				offset = CFrame.new(),
			},
		},
	},
	WasherMachine = {
		size = Vector3.new(0.891, 2.4, 1),
		pieces = {
			{
				name = "WasherMachine",
				mesh = "rbxassetid://118431840877208",
				texture = "rbxassetid://93123694826068",
				size = Vector3.new(0.891, 2.4, 1),
				offset = CFrame.new(),
			},
		},
	},
}

-- Hartwell equipment looks (Config/Hartwell): a tool's own mesh again with its Standard or
-- Professional texture ("MowerStd", "MowerPro"...). Clients get them too, for Shopping and
-- Inventory.
for name, look in Hartwell.LOOKS do
	local base = Props[look.base]
	if base then
		local pieces = {}
		for _, piece in base.pieces do
			local copy = table.clone(piece)
			copy.texture = look.texture
			copy.color = nil
			table.insert(pieces, copy)
		end
		Props[name] = { size = base.size, pieces = pieces, forClients = true }
	end
end

-- Parked cars: real-looking free cars from the Roblox Creator Store, loaded when the server starts
-- (PropService). Their scripts, lights, seats and effects are taken out, and the driveways take
-- turns between the paint colors (and the cars, if there are more), so neighbors' cars differ. Only
-- some store cars can be loaded by a running game; these can.
export type StoreCar = {
	asset: number,
	rear: string, -- a part at the back of the car (its tail lights), to tell which way it faces
	paint: string, -- the parts painted the car's color
}
local StoreCars: { StoreCar } = {
	{ asset = 77713543355518, rear = "Tail", paint = "Color" }, -- a four-door family sedan
}

local CarColors: { Color3 } = {
	Color3.fromRGB(236, 236, 232), -- white
	Color3.fromRGB(28, 44, 82), -- dark blue
	Color3.fromRGB(160, 163, 168), -- silver
	Color3.fromRGB(80, 10, 16), -- dark red
	Color3.fromRGB(24, 24, 27), -- black
	Color3.fromRGB(86, 90, 92), -- gray
}

return {
	Props = Props,
	Images = Images,
	StoreCars = StoreCars,
	CarColors = CarColors,
}
