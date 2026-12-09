--!strict
-- Pens and slots: placing, removing and selling critters, buying pens, feeding.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Economy = require(Shared.Config.Economy)
local Remotes = require(Shared.Remotes)
local Income = require(Shared.Util.Income)
local DataService = require(script.Parent.DataService)
local PassService = require(script.Parent.PassService)
local StateService = require(script.Parent.StateService)
local EconomyService = require(script.Parent.EconomyService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)
local QuestService = require(script.Parent.QuestService)

local RanchService = {}

local limiter = RateLimiter.new(6, 12)
local changed = Instance.new("BindableEvent")
RanchService.Changed = changed.Event -- (player) pens changed; the world rebuilds

local function findPlacement(profile: Types.PlayerProfile, critterId: string): (number?, number?)
	for penIndex = 1, profile.penCount do
		local pen = profile.pens[penIndex]
		for slot = 1, profile.slotsPerPen do
			if pen and pen[slot] == critterId then
				return penIndex, slot
			end
		end
	end
	return nil, nil
end
RanchService.findPlacement = findPlacement

function RanchService.isBusy(profile: Types.PlayerProfile, critterId: string): boolean
	for _, b in profile.breeding do
		if b.parentA == critterId or b.parentB == critterId then
			return true
		end
	end
	return false
end

function RanchService.nextPenCost(profile: Types.PlayerProfile): number
	return Economy.PEN_BASE_COST * 2 ^ (profile.penCount - 1)
end

function RanchService.maxPens(player: Player): number
	return if PassService.has(player, "ExtraPens")
		then Economy.MAX_PENS_WITH_PASS
		else Economy.MAX_PENS_FREE
end

-- Put a critter in the first free slot (used after hatching). Returns true if placed.
function RanchService.autoPlace(profile: Types.PlayerProfile, critterId: string): boolean
	for penIndex = 1, profile.penCount do
		local pen = profile.pens[penIndex]
		for slot = 1, profile.slotsPerPen do
			if pen[slot] == nil then
				pen[slot] = critterId
				return true
			end
		end
	end
	return false
end

function RanchService.fireChanged(player: Player)
	changed:Fire(player)
	StateService.markDirty(player)
end

function RanchService.init()
	Remotes.fn("PlaceCritter").OnServerInvoke = function(
		player: Player,
		critterId: unknown,
		penArg: unknown,
		slotArg: unknown
	)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		local id = Validate.str(critterId, 64)
		if
			not profile
			or not id
			or not profile.critters[id]
			or RanchService.isBusy(profile, id)
		then
			return false
		end
		local pen = Validate.int(penArg, 1, profile.penCount)
		local slot = Validate.int(slotArg, 1, profile.slotsPerPen)
		if not pen or not slot or profile.pens[pen][slot] ~= nil then
			return false
		end
		local oldPen, oldSlot = findPlacement(profile, id)
		if oldPen and oldSlot then
			profile.pens[oldPen][oldSlot] = nil
		end
		profile.pens[pen][slot] = id
		RanchService.fireChanged(player)
		return true
	end

	Remotes.fn("RemoveCritter").OnServerInvoke = function(
		player: Player,
		penArg: unknown,
		slotArg: unknown
	)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		if not profile then
			return false
		end
		local pen = Validate.int(penArg, 1, profile.penCount)
		local slot = Validate.int(slotArg, 1, profile.slotsPerPen)
		if not pen or not slot or profile.pens[pen][slot] == nil then
			return false
		end
		profile.pens[pen][slot] = nil
		RanchService.fireChanged(player)
		return true
	end

	Remotes.fn("SellCritter").OnServerInvoke = function(player: Player, critterId: unknown)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		local id = Validate.str(critterId, 64)
		local critter = profile and id and profile.critters[id]
		if
			not profile
			or not id
			or not critter
			or critter.favorite
			or RanchService.isBusy(profile, id)
		then
			return false
		end
		local pen, slot = findPlacement(profile, id)
		if pen and slot then
			profile.pens[pen][slot] = nil
		end
		profile.critters[id] = nil
		EconomyService.addCoins(player, profile, Income.sellValue(critter))
		QuestService.progress(player, "sell", 1)
		RanchService.fireChanged(player)
		return true
	end

	Remotes.fn("BuyPen").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		if not profile or profile.penCount >= RanchService.maxPens(player) then
			return false
		end
		if not EconomyService.spend(player, profile, RanchService.nextPenCost(profile)) then
			return false
		end
		profile.penCount += 1
		profile.pens[profile.penCount] = profile.pens[profile.penCount] or {}
		RanchService.fireChanged(player)
		return true
	end

	Remotes.fn("FeedCritters").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		if not profile then
			return false
		end
		local cost = Economy.FEED_COST_PER_PEN * profile.penCount
		local now = os.time()
		if profile.feedUntil - now > 3 * Economy.FEED_DURATION then
			return false -- already well fed; avoid wasting coins
		end
		if not EconomyService.spend(player, profile, cost) then
			return false
		end
		profile.feedUntil = math.max(profile.feedUntil, now) + Economy.FEED_DURATION
		QuestService.progress(player, "feed", 1)
		StateService.markDirty(player)
		return true
	end
end

function RanchService.start() end

return RanchService
