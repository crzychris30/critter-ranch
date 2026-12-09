--!strict
-- Year-round critter species. Names and designs are original to Critter Ranch.
-- Seasonal species live in their season pack (src/shared/Seasons).
local Types = require(script.Parent.Parent.Types)

local critters: { Types.CritterDef } = {
	-- Starter Egg
	{
		species = "Puffbun",
		displayName = "Puffbun",
		rarity = "Common",
		baseRate = 1,
		color = Color3.fromRGB(245, 230, 210),
	},
	{
		species = "Mossnib",
		displayName = "Mossnib",
		rarity = "Common",
		baseRate = 1.5,
		color = Color3.fromRGB(140, 180, 110),
	},
	{
		species = "Pebblepaw",
		displayName = "Pebblepaw",
		rarity = "Uncommon",
		baseRate = 2,
		color = Color3.fromRGB(150, 150, 160),
	},
	{
		species = "Dewdrop Newt",
		displayName = "Dewdrop Newt",
		rarity = "Rare",
		baseRate = 3,
		color = Color3.fromRGB(110, 190, 230),
	},
	-- Meadow Egg
	{
		species = "Clovercalf",
		displayName = "Clovercalf",
		rarity = "Common",
		baseRate = 8,
		color = Color3.fromRGB(120, 200, 120),
	},
	{
		species = "Hopsprout",
		displayName = "Hopsprout",
		rarity = "Uncommon",
		baseRate = 12,
		color = Color3.fromRGB(190, 220, 100),
	},
	{
		species = "Buzzlet",
		displayName = "Buzzlet",
		rarity = "Rare",
		baseRate = 18,
		color = Color3.fromRGB(250, 200, 60),
	},
	{
		species = "Sunmane Pony",
		displayName = "Sunmane Pony",
		rarity = "Epic",
		baseRate = 25,
		color = Color3.fromRGB(255, 170, 70),
	},
	-- Grove Egg
	{
		species = "Barkbadger",
		displayName = "Barkbadger",
		rarity = "Uncommon",
		baseRate = 60,
		color = Color3.fromRGB(120, 85, 60),
	},
	{
		species = "Glimmermoth",
		displayName = "Glimmermoth",
		rarity = "Rare",
		baseRate = 90,
		color = Color3.fromRGB(200, 170, 240),
	},
	{
		species = "Thornback Tortle",
		displayName = "Thornback Tortle",
		rarity = "Epic",
		baseRate = 140,
		color = Color3.fromRGB(80, 130, 90),
	},
	{
		species = "Elder Stag",
		displayName = "Elder Stag",
		rarity = "Legendary",
		baseRate = 200,
		color = Color3.fromRGB(230, 220, 190),
	},
}

return critters
