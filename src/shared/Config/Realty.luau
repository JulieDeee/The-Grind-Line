--!strict
-- Lakewalk Realty, as the phone's home buying pages show it (Department 12; the pages Julie approved
-- on 2026-12-27, docs/gameplay/HOME_BUYING_PAGES.md): who works there, what they say, the kinds of
-- homes, and what comes with every home.
--
-- Homes for sale, their prices, levels and addresses are Gameplay's (Config/Homes); their
-- rooms are Residential's (Config/HomePlans); paint, floors and looks are Interior Design's
-- (Config/Interiors). No phone file has a level, a price, a street or a district typed in.
--
-- No requires and no Roblox APIs, so Lune can test it.

local Realty = {}

export type Person = { id: string, name: string, portrait: string, says: { [string]: string } }
export type Kind = {
	id: string, -- Config/Homes calls it a home's group
	name: string, -- one of them ("Condo"; Julie's own word)
	plural: string,
	about: string?, -- a short line under "Coming later"
	call: string, -- what Mr. Lockwood says when he rings about them
}

Realty.COMPANY = "Lakewalk Realty"
Realty.STREET = "Commerce Way"
Realty.DEPARTMENT = "Interior design"

Realty.AGENT = {
	id = "Lockwood",
	name = "Mr. Lockwood",
	portrait = "rbxassetid://74012689022922",
	says = {
		find = "Pick any you like, and we'll go and look.",
		key = "Here's your key. It's all yours now. Enjoy it!",
	},
} :: Person

Realty.DESIGNER = {
	id = "Costa",
	name = "Ms. Costa",
	portrait = "rbxassetid://97240490811114",
	says = {
		hello = "Welcome! Shall we make it yours? We'll do it one room at a time.",
		look = "This is %s. Take a walk through every room.",
		done = "It's all yours. Come and see me any time.",
	},
} :: Person

Realty.KINDS = {
	{
		id = "Condo",
		name = "Condo",
		plural = "Condos",
		call = "I hear you've been saving. I have a lovely starter condo I'd like to show you.",
	},
	{
		id = "Townhome",
		name = "Townhome",
		plural = "Townhomes",
		about = "3 floors",
		call = "I hear you've been saving. I have a lovely townhome I'd like to show you.",
	},
	{
		id = "House",
		name = "House",
		plural = "Houses",
		about = "Own garden",
		call = "I hear you've been saving. I have a lovely house I'd like to show you.",
	},
} :: { Kind }

-- What comes with every home, free (docs/world/HOME_BUYING_PLAN.md, "Day one").
Realty.COMES = { "Kitchen and bathroom", "Washer and dryer", "Plain walls and floors", "Lights and blinds" }

function Realty.kind(id: string?): Kind?
	for _, k in Realty.KINDS do
		if k.id == id then
			return k
		end
	end
	return nil
end

return Realty
