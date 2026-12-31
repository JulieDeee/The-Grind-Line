-- The phone's Maps app (P12.2, L1 and L3): every district the player has reached and its places, theirs first
-- (Config/Districts through Phone/Places). A place with a way there (`to`: a Config/Messages PLACES entry) has a
-- Directions button: the guide leads there. The first is the rowing deck (Level 15; docs/gameplay/ROWING_PLAN.md).
--
-- PhoneController draws it inside its app view (MapsApp.screens). Community's Rowing card starts the same directions
-- (MapsApp.toggle).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Messages = require(ReplicatedStorage.Shared.Config.Messages)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local NavigationController = require(script.Parent.NavigationController)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local Places = require(script.Parent.Parent.Phone.Places)

local player = Players.LocalPlayer

local MapsApp = {}

-- Where the boats are, for Maps, Community and Ms. Tran's message alike.
MapsApp.DECK = "LakeDeck"

local ctx: { [string]: any } = {}

local function placeOf(id: string): any
	return (Messages.PLACES :: any)[id]
end

-- Does the guide lead there now?
function MapsApp.leadingTo(id: string): boolean
	return NavigationController.directionsTo() == placeOf(id).name
end

-- A Directions button: on, or off again.
function MapsApp.toggle(id: string)
	local place = placeOf(id)
	if MapsApp.leadingTo(id) then
		NavigationController.setDirections(nil)
		ctx.showToast("Directions off")
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local dx, dz = root.Position.X - place.at[1], root.Position.Z - place.at[3]
		if dx * dx + dz * dz <= place.radius * place.radius then
			ctx.showToast(`You're already at {place.name}`)
			return
		end
	end
	NavigationController.setDirections(
		Vector3.new(place.at[1], place.at[2], place.at[3]),
		place.name,
		place.radius
	)
	if NavigationController.guiding() then
		-- the job's (or the run's) way comes first; these show once it's done
		ctx.showToast("Directions saved for after your job")
	else
		ctx.showToast(`Follow the gold trail to {place.name}`)
		task.delay(0.6, ctx.close)
	end
end

-- The places that come with a feature, by the district they're in.
local function extras(): { [string]: { any } }
	if not Rowing.open() then
		return {}
	end
	local at = placeOf(MapsApp.DECK).at
	return {
		[Places.at(Districts, at[1], at[3])] = {
			{
				name = "Rowing deck",
				detail = `Row a course on {Rowing.BUTTON.name}, any time`,
				level = Rowing.LEVEL,
				to = MapsApp.DECK,
			},
		},
	}
end

local kit: any = nil

MapsApp.screens = {
	Maps = function(body: Instance)
		kit = kit or KitModule.new(nil, { surface = "Light" })
		local order = 1
		for _, section in Places.sections(Districts, ctx.level(), ctx.here(), extras()) do
			ctx.sectionTitle(body, order, section.name)
			for i, place in section.places do
				local card = ctx.card(body, order + i, place.name, place.detail)
				local to = place.to
				if to then
					local on = MapsApp.leadingTo(to)
					card:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 6)
					kit.button(card, {
						name = "Directions",
						text = if on then "Stop" else "Directions",
						variant = if on then "Secondary" else "Primary",
						order = 3,
						onTap = function()
							MapsApp.toggle(to)
						end,
					})
				end
			end
			order += #section.places + 1
		end
		ctx.card(
			body,
			order,
			"Directions",
			"When you take a job, the way there shows up here and on your screen."
		)
	end,
}

function MapsApp.init(context: { [string]: any })
	ctx = context
	NavigationController.onDirectionsChanged(function()
		if ctx.appId() == "Maps" then
			ctx.renderApp()
		end
	end)
end

return MapsApp
