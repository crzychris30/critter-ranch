--!strict
-- The neutral, year-round theme. Used between seasons and as a fallback.
local Types = require(script.Parent.Parent.Types)

local pack: Types.SeasonPack = {
	id = "Classic",
	displayName = "Critter Ranch",
	startsAt = nil,
	endsAt = nil,
	tokenName = "Ranch Ribbons",
	tokenToCoinRate = 0,
	lighting = {
		ambient = Color3.fromRGB(110, 110, 110),
		outdoorAmbient = Color3.fromRGB(140, 140, 140),
		clockTime = 14,
		fogColor = Color3.fromRGB(200, 220, 255),
		fogEnd = 1500,
		brightness = 2,
	},
	skyboxId = nil,
	musicId = nil,
	weather = "None",
	uiAccent = Color3.fromRGB(120, 190, 90),
	uiAccentDark = Color3.fromRGB(60, 110, 50),
	decorFolder = nil,
	eggs = {},
	critters = {},
	mutations = {},
	quests = {},
}

return pack
