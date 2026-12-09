--!strict
-- Idle income, collecting, offline earnings, daily rewards and coin products.
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Economy = require(Shared.Config.Economy)
local Remotes = require(Shared.Remotes)
local Income = require(Shared.Util.Income)
local DataService = require(script.Parent.DataService)
local PassService = require(script.Parent.PassService)
local StateService = require(script.Parent.StateService)
local MonetizationService = require(script.Parent.MonetizationService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local QuestService = require(script.Parent.QuestService)

local EconomyService = {}

local lastOffline: { [Player]: number } = {} -- for the "double offline coins" product
local limiter = RateLimiter.new(4, 8)

local function rateFor(player: Player, profile: Types.PlayerProfile): number
	return Income.perSecond(
		profile,
		{ doubleCoins = PassService.has(player, "DoubleCoins"), now = os.time() }
	)
end

function EconomyService.addCoins(player: Player, profile: Types.PlayerProfile, amount: number)
	profile.coins += amount
	profile.totalCoinsEarned += amount
	StateService.markDirty(player)
end

-- Returns false (and changes nothing) if the player cannot afford it.
function EconomyService.spend(player: Player, profile: Types.PlayerProfile, amount: number): boolean
	if amount < 0 or profile.coins < amount then
		return false
	end
	profile.coins -= amount
	StateService.markDirty(player)
	return true
end

local function grantOffline(player: Player, profile: Types.PlayerProfile)
	if profile.lastLogout <= 0 then
		return
	end
	local gap = os.time() - profile.lastLogout
	-- Offline earnings use the unfed, no-pass base rate.
	local baseRate = Income.perSecond(profile, { doubleCoins = false, now = 0 })
	local amount = Income.offline(baseRate, gap, PassService.has(player, "LongNap"))
	if amount > 0 then
		EconomyService.addCoins(player, profile, amount)
		lastOffline[player] = amount
		Remotes.event("Notify")
			:FireClient(player, `Your critters earned {amount} coins while you were away!`)
	end
end

function EconomyService.init()
	Remotes.fn("Collect").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		if not profile or profile.unbanked <= 0 then
			return false
		end
		local amount = math.floor(profile.unbanked)
		profile.unbanked -= amount
		profile.coins += amount
		QuestService.progress(player, "collect", amount)
		StateService.markDirty(player)
		return true
	end

	Remotes.fn("ClaimDaily").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		if not profile then
			return false
		end
		local today = math.floor(os.time() / 86400)
		local lastDay = math.floor(profile.lastDailyClaim / 86400)
		if today == lastDay then
			return false
		end
		profile.dailyStreak = if today == lastDay + 1 then profile.dailyStreak + 1 else 1
		local index = ((profile.dailyStreak - 1) % #Economy.DAILY_REWARDS) + 1
		profile.lastDailyClaim = os.time()
		EconomyService.addCoins(player, profile, Economy.DAILY_REWARDS[index])
		Remotes.event("Notify"):FireClient(
			player,
			`Day {profile.dailyStreak} reward: {Economy.DAILY_REWARDS[index]} coins`
		)
		return true
	end

	MonetizationService.register("CoinPackSmall", function(player, profile)
		EconomyService.addCoins(
			player,
			profile,
			math.max(500, math.floor(rateFor(player, profile) * 600))
		)
		return true
	end)
	MonetizationService.register("CoinPackLarge", function(player, profile)
		EconomyService.addCoins(
			player,
			profile,
			math.max(5000, math.floor(rateFor(player, profile) * 3600))
		)
		return true
	end)
	MonetizationService.register("DoubleOffline", function(player, profile)
		local amount = lastOffline[player]
		if not amount then
			EconomyService.addCoins(player, profile, 500) -- fallback so the purchase is never lost
			return true
		end
		lastOffline[player] = nil
		EconomyService.addCoins(player, profile, amount)
		return true
	end)
end

function EconomyService.start()
	DataService.ProfileLoaded:Connect(function(player, profile)
		grantOffline(player, profile)
		StateService.pushNow(player)
	end)
	Players.PlayerRemoving:Connect(function(p)
		lastOffline[p] = nil
	end)

	-- Income tick
	task.spawn(function()
		while true do
			local dt = task.wait(Economy.INCOME_TICK)
			for _, player in Players:GetPlayers() do
				local profile = DataService.get(player)
				if profile then
					local earned = rateFor(player, profile) * dt
					if earned > 0 then
						if PassService.has(player, "AutoCollect") then
							profile.coins += earned
							QuestService.progress(player, "collect", earned)
						else
							profile.unbanked += earned
						end
						profile.totalCoinsEarned += earned
						StateService.markDirty(player)
					end
					profile.playSeconds += dt
				end
			end
		end
	end)
end

return EconomyService
