--!strict
-- One place to look up critters, eggs and mutations, merging the year-round
-- config with EVERY season pack's critters (owned seasonal critters must keep
-- loading after their season ends) and the ACTIVE season's eggs.
local Types = require(script.Parent.Types)
local Critters = require(script.Parent.Config.Critters)
local Eggs = require(script.Parent.Config.Eggs)
local Mutations = require(script.Parent.Config.Mutations)
local Seasons = require(script.Parent.Seasons)

local Catalog = {}

local critterById: { [string]: Types.CritterDef } = {}
for _, c in Critters do
	critterById[c.species] = c
end
for _, pack in Seasons.All do
	for _, c in pack.critters do
		critterById[c.species] = c
	end
end

local mutationById: { [string]: Types.MutationDef } = {}
for _, m in Mutations do
	mutationById[m.id] = m
end
for _, pack in Seasons.All do
	for _, m in pack.mutations do
		mutationById[m.id] = m
	end
end

Catalog.RARITY_ORDER = table.freeze({
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Mythic = 6,
} :: { [string]: number })

function Catalog.critter(species: string): Types.CritterDef?
	return critterById[species]
end

function Catalog.mutation(id: string): Types.MutationDef?
	return mutationById[id]
end

-- Eggs available right now: year-round eggs + the active season's eggs.
function Catalog.eggsFor(season: Types.SeasonPack): { Types.EggDef }
	local list = table.clone(Eggs)
	for _, e in season.eggs do
		table.insert(list, e)
	end
	return list
end

function Catalog.egg(season: Types.SeasonPack, id: string): Types.EggDef?
	for _, e in Catalog.eggsFor(season) do
		if e.id == id then
			return e
		end
	end
	return nil
end

-- Mutations that can roll right now: year-round + active season.
function Catalog.mutationsFor(season: Types.SeasonPack): { Types.MutationDef }
	local list = table.clone(Mutations)
	for _, m in season.mutations do
		table.insert(list, m)
	end
	return list
end

return Catalog
