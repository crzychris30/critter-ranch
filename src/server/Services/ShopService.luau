--!strict
-- Season token shop. Prices and items come from the active season pack.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Remotes = require(Shared.Remotes)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Config.Economy)
local Breeding = require(Shared.Util.Breeding)
local DataService = require(script.Parent.DataService)
local SeasonService = require(script.Parent.SeasonService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local RanchService = require(script.Parent.RanchService)
local EggService = require(script.Parent.EggService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)

local ShopService = {}

local rng = Random.new()
local limiter = RateLimiter.new(2, 4)

-- Applies the item. Returns the hatched/bought critter if there is one, and
-- false if the item could not be granted (tokens are then refunded).
local function grant(
	player: Player,
	profile: Types.PlayerProfile,
	item: Types.ShopItem
): (boolean, Types.CritterInstance?)
	if item.kind == "critter" then
		local def = item.value and Catalog.critter(item.value)
		if not def then
			return false, nil
		end
		local c: Types.CritterInstance = {
			id = DataService.newId(),
			species = def.species,
			rarity = def.rarity,
			genes = Breeding.randomGenes(rng),
			mutations = {},
			bornAt = os.time(),
		}
		profile.critters[c.id] = c
		RanchService.autoPlace(profile, c.id)
		RanchService.fireChanged(player)
		return true, c
	elseif item.kind == "egg" then
		local egg = item.value and Catalog.egg(SeasonService.active(), item.value)
		if not egg then
			return false, nil
		end
		local c = EggService.hatch(player, profile, egg)
		return c ~= nil, c
	elseif item.kind == "luck" then
		profile.luckUntil = math.max(profile.luckUntil, os.time()) + (item.amount or 900)
		return true, nil
	elseif item.kind == "coins" then
		EconomyService.addCoins(player, profile, item.amount or 0)
		return true, nil
	end
	return false, nil
end

function ShopService.init()
	Remotes.fn("BuyShopItem").OnServerInvoke = function(player: Player, idArg: unknown)
		if not limiter:allow(player) then
			return { ok = false, reason = "Slow down!" }
		end
		local profile = DataService.get(player)
		local id = Validate.str(idArg, 32)
		if not profile or not id then
			return { ok = false }
		end
		for _, item in SeasonService.active().shop do
			if item.id == id then
				local owned = 0
				for _ in profile.critters do
					owned += 1
				end
				if
					(item.kind == "critter" or item.kind == "egg")
					and owned >= Economy.MAX_CRITTERS
				then
					return { ok = false, reason = "Your ranch is full. Sell some critters first." }
				end
				if SeasonService.tokens(profile) < item.cost then
					return { ok = false, reason = `Not enough {SeasonService.active().tokenName}` }
				end
				SeasonService.addTokens(profile, -item.cost)
				local ok, critter = grant(player, profile, item)
				if not ok then
					SeasonService.addTokens(profile, item.cost)
				end
				StateService.markDirty(player)
				return { ok = ok, critter = critter }
			end
		end
		return { ok = false, reason = "That item is gone" }
	end
end

function ShopService.start() end

return ShopService
