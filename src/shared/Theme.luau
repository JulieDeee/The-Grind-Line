--!strict
-- Brand palette and UI constants (emerald / navy / gold).

local PhoneLayout = require(script.Parent.Util.PhoneLayout)

local Theme = {}

Theme.Colors = {
	Emerald = Color3.fromRGB(16, 185, 129),
	EmeraldDark = Color3.fromRGB(5, 150, 105),
	EmeraldLight = Color3.fromRGB(209, 250, 229),
	Navy = Color3.fromRGB(15, 27, 45),
	Navy2 = Color3.fromRGB(23, 42, 69),
	Navy3 = Color3.fromRGB(34, 57, 92),
	Gold = Color3.fromRGB(245, 184, 61),
	GoldDark = Color3.fromRGB(217, 154, 28),
	White = Color3.fromRGB(255, 255, 255),
	OffWhite = Color3.fromRGB(244, 246, 248),
	Muted = Color3.fromRGB(138, 153, 173),
	Danger = Color3.fromRGB(239, 68, 68),
}

Theme.Fonts = {
	Regular = Enum.Font.BuilderSans,
	Medium = Enum.Font.BuilderSansMedium,
	Bold = Enum.Font.BuilderSansBold,
	Heavy = Enum.Font.BuilderSansExtraBold,
}

-- (Milestone 7B) The phone's text sizes (PhoneLayout.TEXT): nothing in the phone goes below Min.
Theme.PhoneText = PhoneLayout.TEXT

Theme.PanelTransparency = 0.12 -- dark HUD pills
Theme.CornerPill = UDim.new(1, 0)
Theme.CornerCard = UDim.new(0, 14)

return Theme
