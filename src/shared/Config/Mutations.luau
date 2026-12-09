--!strict
-- Year-round mutations. Seasons add their own in their season pack.
local Types = require(script.Parent.Parent.Types)

local mutations: { Types.MutationDef } = {
	{ id = "Shiny", displayName = "Shiny", multiplier = 2, chance = 0.02 },
	{ id = "Giant", displayName = "Giant", multiplier = 3, chance = 0.01 },
	{ id = "Rainbow", displayName = "Rainbow", multiplier = 10, chance = 0.002 },
}

return table.freeze(mutations)
