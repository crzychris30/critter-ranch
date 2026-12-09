--!strict
-- Pure income math shared by server (authoritative) and client (display).
local Types = require(script.Parent.Parent.Types)
local Catalog = require(script.Parent.Parent.Catalog)
local Economy = require(script.Parent.Parent.Config.Economy)

local Income = {}

function Income.critterRate(c: Types.CritterInstance): number
	local def = Catalog.critter(c.species)
	if not def then
		return 0
	end
	local rate = def.baseRate
	for _, mutationId in c.mutations do
		local m = Catalog.mutation(mutationId)
		if m then
			rate *= m.multiplier
		end
	end
	return rate
end

export type Modifiers = {
	doubleCoins: boolean,
	now: number,
}

-- Coins per second from every critter placed in a pen.
function Income.perSecond(profile: Types.PlayerProfile, mods: Modifiers): number
	local total = 0
	for penIndex = 1, profile.penCount do
		local pen = profile.pens[penIndex]
		if pen then
			for slot = 1, profile.slotsPerPen do
				local id = pen[slot]
				local c = id and profile.critters[id]
				if c then
					total += Income.critterRate(c)
				end
			end
		end
	end
	if profile.feedUntil > mods.now then
		total *= Economy.FEED_MULTIPLIER
	end
	if mods.doubleCoins then
		total *= 2
	end
	return total
end

-- Offline coins for a gap of `seconds`, using the base (unfed) rate.
function Income.offline(ratePerSecond: number, seconds: number, hasLongNap: boolean): number
	if seconds < Economy.MIN_OFFLINE_SECONDS then
		return 0
	end
	local capHours = if hasLongNap
		then Economy.OFFLINE_CAP_HOURS_WITH_PASS
		else Economy.OFFLINE_CAP_HOURS
	local fraction = if hasLongNap then Economy.OFFLINE_RATE_WITH_PASS else Economy.OFFLINE_RATE
	local capped = math.min(seconds, capHours * 3600)
	return math.floor(ratePerSecond * capped * fraction)
end

function Income.sellValue(c: Types.CritterInstance): number
	local base = Economy.RARITY_SELL_VALUE[c.rarity] or 0
	return math.floor(base * (1 + #c.mutations))
end

return Income
