--!strict
-- Breeding: two owned critters go into the nursery for a while and produce a
-- baby with inherited genes and a chance of mutations.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Economy = require(Shared.Config.Economy)
local Remotes = require(Shared.Remotes)
local Catalog = require(Shared.Catalog)
local Income = require(Shared.Util.Income)
local Breeding = require(Shared.Util.Breeding)
local DataService = require(script.Parent.DataService)
local PassService = require(script.Parent.PassService)
local SeasonService = require(script.Parent.SeasonService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local RanchService = require(script.Parent.RanchService)
local MonetizationService = require(script.Parent.MonetizationService)
local QuestService = require(script.Parent.QuestService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)

local BreedingService = {}

local rng = Random.new()
local limiter = RateLimiter.new(3, 6)

local function maxSlots(player: Player): number
	return if PassService.has(player, "VIPRanch")
		then Economy.BREEDING_SLOTS_VIP
		else Economy.BREEDING_SLOTS_FREE
end

function BreedingService.fee(a: Types.CritterInstance, b: Types.CritterInstance): number
	return math.floor((Income.sellValue(a) + Income.sellValue(b)) * Economy.BREEDING_FEE_FRACTION)
end

local function finish(
	player: Player,
	profile: Types.PlayerProfile,
	index: number
): Types.CritterInstance?
	local slot = profile.breeding[index]
	local a = slot and profile.critters[slot.parentA]
	local b = slot and profile.critters[slot.parentB]
	table.remove(profile.breeding, index)
	if not a or not b then
		return nil
	end
	local luck = if profile.luckUntil > os.time()
		then Economy.GENE_MUTATION_CHANCE_MULT_WITH_LUCK
		else 1
	local species = Breeding.babySpecies(a, b, rng)
	local def = Catalog.critter(species)
	if not def then
		return nil
	end
	local baby: Types.CritterInstance = {
		id = DataService.newId(),
		species = species,
		rarity = def.rarity,
		genes = Breeding.inheritGenes(a.genes, b.genes, rng),
		mutations = Breeding.rollMutations(
			a,
			b,
			Catalog.mutationsFor(SeasonService.active()),
			luck,
			rng
		),
		bornAt = os.time(),
	}
	profile.critters[baby.id] = baby
	RanchService.autoPlace(profile, baby.id)
	RanchService.fireChanged(player)
	return baby
end

function BreedingService.init()
	Remotes.fn("StartBreeding").OnServerInvoke = function(
		player: Player,
		aArg: unknown,
		bArg: unknown
	)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		local aId, bId = Validate.str(aArg, 64), Validate.str(bArg, 64)
		if not profile or not aId or not bId or aId == bId then
			return false
		end
		local a, b = profile.critters[aId], profile.critters[bId]
		if
			not a
			or not b
			or RanchService.isBusy(profile, aId)
			or RanchService.isBusy(profile, bId)
		then
			return false
		end
		if #profile.breeding >= maxSlots(player) then
			return false
		end
		if not EconomyService.spend(player, profile, BreedingService.fee(a, b)) then
			return false
		end
		-- Parents leave their pens while in the nursery.
		for _, id in { aId, bId } do
			local pen, slot = RanchService.findPlacement(profile, id)
			if pen and slot then
				profile.pens[pen][slot] = nil
			end
		end
		local rarer = Breeding.rarerOf(a.rarity, b.rarity)
		table.insert(profile.breeding, {
			parentA = aId,
			parentB = bId,
			readyAt = os.time() + (Economy.BREEDING_TIME[rarer] or 600),
		})
		RanchService.fireChanged(player)
		return true
	end

	Remotes.fn("ClaimBreeding").OnServerInvoke = function(player: Player, indexArg: unknown)
		if not limiter:allow(player) then
			return nil
		end
		local profile = DataService.get(player)
		if not profile then
			return nil
		end
		local index = Validate.int(indexArg, 1, #profile.breeding)
		if not index or profile.breeding[index].readyAt > os.time() then
			return nil
		end
		local baby = finish(player, profile, index)
		if baby then
			QuestService.progress(player, "breed", 1)
		end
		StateService.markDirty(player)
		return baby
	end

	MonetizationService.register("InstantBreed", function(player, profile)
		if #profile.breeding == 0 then
			-- Nothing to speed up (the UI only offers this while breeding), so
			-- refund the value as coins instead of leaving the purchase stuck.
			EconomyService.addCoins(player, profile, 1000)
			Remotes.event("Notify")
				:FireClient(player, "Nothing was breeding, so you got 1,000 coins instead.")
			return true
		end
		-- Finish the slot that has the longest wait left.
		local best = 1
		for i, slot in profile.breeding do
			if slot.readyAt > profile.breeding[best].readyAt then
				best = i
			end
		end
		profile.breeding[best].readyAt = os.time()
		StateService.markDirty(player)
		return true
	end)
end

function BreedingService.start() end

return BreedingService
