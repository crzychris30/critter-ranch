--!strict
-- Year-round eggs. Season packs add their own limited eggs.
local Types = require(script.Parent.Parent.Types)

local eggs: { Types.EggDef } = {
	{
		id = "Starter",
		displayName = "Starter Egg",
		coinCost = 100,
		pityEvery = 50,
		drops = {
			{ species = "Puffbun", weight = 55 },
			{ species = "Mossnib", weight = 30 },
			{ species = "Pebblepaw", weight = 11 },
			{ species = "Dewdrop Newt", weight = 4 },
		},
	},
	{
		id = "Meadow",
		displayName = "Meadow Egg",
		coinCost = 1000,
		pityEvery = 50,
		drops = {
			{ species = "Clovercalf", weight = 55 },
			{ species = "Hopsprout", weight = 30 },
			{ species = "Buzzlet", weight = 12 },
			{ species = "Sunmane Pony", weight = 3 },
		},
	},
	{
		id = "Grove",
		displayName = "Grove Egg",
		coinCost = 10000,
		pityEvery = 50,
		drops = {
			{ species = "Barkbadger", weight = 60 },
			{ species = "Glimmermoth", weight = 30 },
			{ species = "Thornback Tortle", weight = 9 },
			{ species = "Elder Stag", weight = 1 },
		},
	},
}

return eggs
