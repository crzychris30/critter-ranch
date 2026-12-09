--!strict
-- Pure breeding logic: gene inheritance and mutation rolls.
local Types = require(script.Parent.Parent.Types)
local Catalog = require(script.Parent.Parent.Catalog)
local GenePools = require(script.Parent.Parent.Config.Genes)

local Breeding = {}

local SLOTS = { "color", "pattern", "size", "accessory" }

function Breeding.randomGenes(rng: Random): Types.Genes
	local function pickFrom(list: { string }): string
		return list[rng:NextInteger(1, #list)]
	end
	return {
		color = pickFrom(GenePools.color),
		pattern = pickFrom(GenePools.pattern),
		size = pickFrom(GenePools.size),
		accessory = pickFrom(GenePools.accessory),
	}
end

-- Each slot comes from one parent at random; 5% chance per slot of a fresh
-- random value so new looks keep appearing.
function Breeding.inheritGenes(a: Types.Genes, b: Types.Genes, rng: Random): Types.Genes
	local fresh = Breeding.randomGenes(rng)
	local out = {} :: any
	for _, slot in SLOTS do
		local roll = rng:NextNumber()
		if roll < 0.05 then
			out[slot] = (fresh :: any)[slot]
		elseif roll < 0.525 then
			out[slot] = (a :: any)[slot]
		else
			out[slot] = (b :: any)[slot]
		end
	end
	return out :: Types.Genes
end

-- The baby is the species of one parent (50/50) and inherits the rarer rarity.
function Breeding.babySpecies(
	a: Types.CritterInstance,
	b: Types.CritterInstance,
	rng: Random
): string
	return if rng:NextNumber() < 0.5 then a.species else b.species
end

-- Rolls each available mutation once. Parents' mutations give +1 extra chance
-- multiplier each, so breeding mutated critters pays off.
function Breeding.rollMutations(
	a: Types.CritterInstance,
	b: Types.CritterInstance,
	pool: { Types.MutationDef },
	luckMult: number,
	rng: Random
): { string }
	local result = {}
	for _, m in pool do
		local mult = luckMult
		if table.find(a.mutations, m.id) then
			mult += 1
		end
		if table.find(b.mutations, m.id) then
			mult += 1
		end
		if rng:NextNumber() < math.min(m.chance * mult, 0.5) then
			table.insert(result, m.id)
		end
	end
	return result
end

function Breeding.rarerOf(a: Types.Rarity, b: Types.Rarity): Types.Rarity
	local order = Catalog.RARITY_ORDER
	return if (order[a] or 0) >= (order[b] or 0) then a else b
end

return Breeding
