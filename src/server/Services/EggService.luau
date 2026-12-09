--!strict
-- Hatching. The server rolls every egg; the client only asks and shows the result.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Economy = require(Shared.Config.Economy)
local Remotes = require(Shared.Remotes)
local Catalog = require(Shared.Catalog)
local WeightedRandom = require(Shared.Util.WeightedRandom)
local Breeding = require(Shared.Util.Breeding)
local DataService = require(script.Parent.DataService)
local PassService = require(script.Parent.PassService)
local SeasonService = require(script.Parent.SeasonService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local RanchService = require(script.Parent.RanchService)
local MonetizationService = require(script.Parent.MonetizationService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)

local EggService = {}

export type HatchResult = {
	ok: boolean,
	reason: string?,
	prompted: boolean?,
	critter: Types.CritterInstance?,
}

local rng = Random.new()
local limiter = RateLimiter.new(3, 6)
local EPIC_PLUS = 4

local function countCritters(profile: Types.PlayerProfile): number
	local n = 0
	for _ in profile.critters do
		n += 1
	end
	return n
end

local function luckMultiplier(player: Player, profile: Types.PlayerProfile): number
	local mult = 1
	if PassService.has(player, "LuckyHatcher") then
		mult += Economy.LUCK_PASS_BONUS
	end
	if profile.luckUntil > os.time() then
		mult *= Economy.LUCK_BOOST_MULT
	end
	return mult
end

-- Pure-ish roll: luck boosts Rare and above; pity forces Epic or better.
local function roll(egg: Types.EggDef, luck: number, forceEpicPlus: boolean): string?
	local entries = {}
	for _, d in egg.drops do
		local def = Catalog.critter(d.species)
		local tier = def and Catalog.RARITY_ORDER[def.rarity] or 1
		local weight = d.weight
		if tier >= 3 then
			weight *= luck
		end
		if forceEpicPlus and tier < EPIC_PLUS then
			weight = 0
		end
		table.insert(entries, { value = d.species, weight = weight })
	end
	local picked = WeightedRandom.pick(entries, rng)
	if not picked and forceEpicPlus then
		return roll(egg, luck, false) -- egg has no Epic+ drops
	end
	return picked
end

-- Creates the critter, adds it to the profile and places it if there is room.
function EggService.hatch(
	player: Player,
	profile: Types.PlayerProfile,
	egg: Types.EggDef
): Types.CritterInstance?
	local pityCount = (profile.pity[egg.id] or 0) + 1
	local force = egg.pityEvery ~= nil and pityCount >= egg.pityEvery
	local species = roll(egg, luckMultiplier(player, profile), force)
	local def = species and Catalog.critter(species)
	if not species or not def then
		warn("[EggService] Bad drop table for egg", egg.id)
		return nil
	end
	local tier = Catalog.RARITY_ORDER[def.rarity] or 1
	profile.pity[egg.id] = if tier >= EPIC_PLUS then 0 else pityCount

	local critter: Types.CritterInstance = {
		id = DataService.newId(),
		species = species,
		rarity = def.rarity,
		genes = Breeding.randomGenes(rng),
		mutations = {},
		bornAt = os.time(),
	}
	profile.critters[critter.id] = critter
	-- Every hatch during a season earns 1 season token (quests will add more).
	if SeasonService.active().tokenToCoinRate > 0 then
		SeasonService.addTokens(profile, 1)
	end
	RanchService.autoPlace(profile, critter.id)
	RanchService.fireChanged(player)
	StateService.markDirty(player)
	return critter
end

local function premiumEgg(): Types.EggDef?
	for _, e in SeasonService.active().eggs do
		if e.productKey then
			return e
		end
	end
	return nil
end

local function grantPremium(count: number)
	return function(player: Player, profile: Types.PlayerProfile): boolean
		local egg = premiumEgg()
		if not egg then
			return false
		end
		for _ = 1, count do
			local c = EggService.hatch(player, profile, egg)
			if c then
				Remotes.event("Notify"):FireClient(player, `You hatched a {c.rarity} {c.species}!`)
			end
		end
		return true
	end
end

function EggService.init()
	MonetizationService.register("SeasonEgg", grantPremium(1))
	MonetizationService.register("SeasonEgg3", grantPremium(3))

	Remotes.fn("HatchEgg").OnServerInvoke = function(player: Player, eggArg: unknown): HatchResult
		if not limiter:allow(player) then
			return { ok = false, reason = "Slow down!" }
		end
		local profile = DataService.get(player)
		local eggId = Validate.str(eggArg, 32)
		if not profile or not eggId then
			return { ok = false, reason = "Not ready" }
		end
		local egg = Catalog.egg(SeasonService.active(), eggId)
		if not egg then
			return { ok = false, reason = "That egg is not available" }
		end
		if countCritters(profile) >= Economy.MAX_CRITTERS then
			return { ok = false, reason = "Your ranch is full. Sell some critters first." }
		end
		if egg.productKey then
			local prompted = MonetizationService.prompt(player, egg.productKey)
			return { ok = false, prompted = prompted }
		end
		-- Season eggs can be paid with tokens first, otherwise coins.
		local tokens = SeasonService.tokens(profile)
		if egg.tokenCost and tokens >= egg.tokenCost then
			SeasonService.addTokens(profile, -egg.tokenCost)
		elseif not (egg.coinCost and EconomyService.spend(player, profile, egg.coinCost)) then
			return { ok = false, reason = "Not enough coins" }
		end
		local critter = EggService.hatch(player, profile, egg)
		return { ok = critter ~= nil, critter = critter }
	end
end

function EggService.start() end

return EggService
