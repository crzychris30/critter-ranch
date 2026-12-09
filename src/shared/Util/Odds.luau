--!strict
-- Egg odds, used by the server to roll AND by the client to show odds, so the
-- numbers players see are exactly the numbers used.
local Types = require(script.Parent.Parent.Types)
local Catalog = require(script.Parent.Parent.Catalog)

local Odds = {}

export type Line = {
	species: string,
	rarity: Types.Rarity,
	weight: number,
	percent: number,
}

local EPIC_PLUS = 4
Odds.EPIC_PLUS = EPIC_PLUS

-- luck multiplies the weight of Rare and above; forceEpicPlus zeroes the rest (pity).
function Odds.lines(egg: Types.EggDef, luck: number, forceEpicPlus: boolean?): { Line }
	local lines: { Line } = {}
	local total = 0
	for _, d in egg.drops do
		local def = Catalog.critter(d.species)
		local rarity: Types.Rarity = if def then def.rarity else "Common"
		local tier = Catalog.RARITY_ORDER[rarity] or 1
		local weight = d.weight
		if tier >= 3 then
			weight *= luck
		end
		if forceEpicPlus and tier < EPIC_PLUS then
			weight = 0
		end
		total += weight
		table.insert(lines, { species = d.species, rarity = rarity, weight = weight, percent = 0 })
	end
	if forceEpicPlus and total <= 0 then
		return Odds.lines(egg, luck, false) -- egg has no Epic+ drops
	end
	for _, line in lines do
		line.percent = if total > 0 then line.weight / total * 100 else 0
	end
	return lines
end

-- "2.5%" style text with sensible precision for tiny odds.
function Odds.format(percent: number): string
	if percent >= 10 then
		return string.format("%.0f%%", percent)
	elseif percent >= 1 then
		return string.format("%.1f%%", percent)
	end
	return string.format("%.2f%%", percent)
end

return Odds
