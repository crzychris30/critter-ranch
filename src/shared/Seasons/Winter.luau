--!strict
-- Winter Festival season (launch season). Data only: no code changes are
-- needed elsewhere to run, end, or replace this season.
local Types = require(script.Parent.Parent.Types)

local pack: Types.SeasonPack = {
	id = "Winter2026",
	displayName = "Winter Festival",
	startsAt = { year = 2026, month = 12, day = 19 },
	endsAt = { year = 2027, month = 1, day = 19 }, -- exclusive: last day is Jan 18
	tokenName = "Snowflakes",
	tokenToCoinRate = 100,
	lighting = {
		ambient = Color3.fromRGB(120, 135, 165),
		outdoorAmbient = Color3.fromRGB(150, 170, 210),
		clockTime = 16.5,
		fogColor = Color3.fromRGB(215, 230, 255),
		fogEnd = 900,
		brightness = 1.6,
	},
	skyboxId = nil, -- TODO: upload a winter sky and paste its rbxassetid here
	musicId = nil, -- TODO: upload or pick a licensed winter loop
	weather = "Snow",
	uiAccent = Color3.fromRGB(120, 190, 255),
	uiAccentDark = Color3.fromRGB(40, 90, 160),
	decorFolder = "Winter", -- ServerStorage/SeasonDecor/Winter
	eggs = {
		{
			id = "Frost",
			displayName = "Frost Egg",
			coinCost = 25000,
			tokenCost = 50,
			pityEvery = 40,
			seasonOnly = true,
			drops = {
				{ species = "Snowpuff Owl", weight = 55 },
				{ species = "Cocoa Cub", weight = 33 },
				{ species = "Frostfox", weight = 10 },
				{ species = "Jinglehorn", weight = 1.5 },
				{ species = "Aurora Seal", weight = 0.5 },
			},
		},
		{
			id = "Aurora",
			displayName = "Aurora Egg",
			productKey = "SeasonEgg",
			seasonOnly = true,
			drops = {
				{ species = "Cocoa Cub", weight = 50 },
				{ species = "Frostfox", weight = 35 },
				{ species = "Jinglehorn", weight = 13 },
				{ species = "Aurora Seal", weight = 2 },
			},
		},
	},
	critters = {
		{
			species = "Snowpuff Owl",
			displayName = "Snowpuff Owl",
			rarity = "Rare",
			baseRate = 150,
			color = Color3.fromRGB(240, 245, 255),
			seasonId = "Winter2026",
		},
		{
			species = "Cocoa Cub",
			displayName = "Cocoa Cub",
			rarity = "Epic",
			baseRate = 260,
			color = Color3.fromRGB(130, 90, 60),
			seasonId = "Winter2026",
		},
		{
			species = "Frostfox",
			displayName = "Frostfox",
			rarity = "Legendary",
			baseRate = 500,
			color = Color3.fromRGB(170, 220, 255),
			seasonId = "Winter2026",
		},
		{
			species = "Jinglehorn",
			displayName = "Jinglehorn",
			rarity = "Legendary",
			baseRate = 800,
			color = Color3.fromRGB(200, 60, 60),
			seasonId = "Winter2026",
		},
		{
			species = "Aurora Seal",
			displayName = "Aurora Seal",
			rarity = "Mythic",
			baseRate = 1200,
			color = Color3.fromRGB(120, 255, 200),
			seasonId = "Winter2026",
		},
	},
	mutations = {
		{ id = "Frosted", displayName = "Frosted", multiplier = 2.5, chance = 0.03 },
	},
	shop = {
		{ id = "w_frost_egg", displayName = "Frost Egg", cost = 50, kind = "egg", value = "Frost" },
		{
			id = "w_owl",
			displayName = "Snowpuff Owl",
			cost = 80,
			kind = "critter",
			value = "Snowpuff Owl",
		},
		{
			id = "w_cub",
			displayName = "Cocoa Cub",
			cost = 200,
			kind = "critter",
			value = "Cocoa Cub",
		},
		{
			id = "w_frostfox",
			displayName = "Frostfox",
			cost = 900,
			kind = "critter",
			value = "Frostfox",
		},
		{ id = "w_luck", displayName = "2x Luck (15 min)", cost = 40, kind = "luck", amount = 900 },
		{
			id = "w_coins",
			displayName = "Sack of 25,000 coins",
			cost = 30,
			kind = "coins",
			amount = 25000,
		},
	},
	quests = {
		{ id = "w_hatch5", text = "Hatch 5 eggs", kind = "hatch", goal = 5, reward = 10 },
		{
			id = "w_collect",
			text = "Collect 5,000 coins",
			kind = "collect",
			goal = 5000,
			reward = 10,
		},
		{ id = "w_breed1", text = "Breed 1 critter", kind = "breed", goal = 1, reward = 15 },
	},
}

return pack
