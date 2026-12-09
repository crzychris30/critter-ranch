--!strict
-- Sweetheart Season (Valentine's). Shows how the next season is just a new pack.
local Types = require(script.Parent.Parent.Types)

local pack: Types.SeasonPack = {
	id = "Sweetheart2027",
	displayName = "Sweetheart Season",
	startsAt = { year = 2027, month = 1, day = 29 },
	endsAt = { year = 2027, month = 2, day = 23 },
	tokenName = "Hearts",
	tokenToCoinRate = 120,
	lighting = {
		ambient = Color3.fromRGB(150, 120, 130),
		outdoorAmbient = Color3.fromRGB(190, 160, 170),
		clockTime = 17.5,
		fogColor = Color3.fromRGB(255, 210, 225),
		fogEnd = 1200,
		brightness = 2,
	},
	skyboxId = nil,
	musicId = nil,
	weather = "Petals",
	uiAccent = Color3.fromRGB(255, 120, 160),
	uiAccentDark = Color3.fromRGB(170, 50, 90),
	decorFolder = "Sweetheart",
	eggs = {
		{
			id = "Candy",
			displayName = "Candy Heart Egg",
			coinCost = 40000,
			tokenCost = 50,
			pityEvery = 40,
			seasonOnly = true,
			drops = {
				{ species = "Lovebug", weight = 60 },
				{ species = "Cuddle Koala", weight = 30 },
				{ species = "Rosewing", weight = 9 },
				{ species = "Cupid Lynx", weight = 1 },
			},
		},
	},
	critters = {
		{
			species = "Lovebug",
			displayName = "Lovebug",
			rarity = "Rare",
			baseRate = 220,
			color = Color3.fromRGB(255, 90, 120),
			seasonId = "Sweetheart2027",
		},
		{
			species = "Cuddle Koala",
			displayName = "Cuddle Koala",
			rarity = "Epic",
			baseRate = 380,
			color = Color3.fromRGB(200, 180, 200),
			seasonId = "Sweetheart2027",
		},
		{
			species = "Rosewing",
			displayName = "Rosewing",
			rarity = "Legendary",
			baseRate = 700,
			color = Color3.fromRGB(255, 60, 110),
			seasonId = "Sweetheart2027",
		},
		{
			species = "Cupid Lynx",
			displayName = "Cupid Lynx",
			rarity = "Mythic",
			baseRate = 1600,
			color = Color3.fromRGB(255, 200, 230),
			seasonId = "Sweetheart2027",
		},
	},
	mutations = {
		{ id = "Lovestruck", displayName = "Lovestruck", multiplier = 2.5, chance = 0.03 },
	},
	shop = {
		{
			id = "s_candy_egg",
			displayName = "Candy Heart Egg",
			cost = 50,
			kind = "egg",
			value = "Candy",
		},
		{
			id = "s_lovebug",
			displayName = "Lovebug",
			cost = 80,
			kind = "critter",
			value = "Lovebug",
		},
		{
			id = "s_koala",
			displayName = "Cuddle Koala",
			cost = 200,
			kind = "critter",
			value = "Cuddle Koala",
		},
		{ id = "s_luck", displayName = "2x Luck (15 min)", cost = 40, kind = "luck", amount = 900 },
	},
	quests = {
		{ id = "s_breed2", text = "Breed 2 critters", kind = "breed", goal = 2, reward = 15 },
		{ id = "s_hatch5", text = "Hatch 5 eggs", kind = "hatch", goal = 5, reward = 10 },
		{ id = "s_feed2", text = "Feed your critters twice", kind = "feed", goal = 2, reward = 10 },
	},
}

return pack
