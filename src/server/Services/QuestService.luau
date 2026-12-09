--!strict
-- Daily quests from the active season pack. Progress resets each UTC day.
-- Other services report actions with QuestService.progress(player, kind, amount).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Remotes = require(Shared.Remotes)
local DataService = require(script.Parent.DataService)
local SeasonService = require(script.Parent.SeasonService)
local StateService = require(script.Parent.StateService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)

local QuestService = {}

local CLASSIC_COINS_PER_REWARD = 100
local limiter = RateLimiter.new(3, 6)

local function today(): number
	return os.time() // 86400
end

local function rollover(profile: Types.PlayerProfile)
	local d = today()
	if profile.questDay ~= d then
		profile.questDay = d
		profile.questProgress = {}
		profile.questClaimed = {}
	end
end

function QuestService.statuses(profile: Types.PlayerProfile): { Types.QuestStatus }
	rollover(profile)
	local pack = SeasonService.active()
	local tokens = pack.tokenToCoinRate > 0
	local list = {}
	for _, q in pack.quests do
		table.insert(list, {
			id = q.id,
			text = q.text,
			goal = q.goal,
			progress = math.min(q.goal, math.floor(profile.questProgress[q.id] or 0)),
			claimed = profile.questClaimed[q.id] == true,
			reward = if tokens then q.reward else q.reward * CLASSIC_COINS_PER_REWARD,
			rewardIsTokens = tokens,
		})
	end
	return list
end

function QuestService.progress(player: Player, kind: string, amount: number)
	local profile = DataService.get(player)
	if not profile or amount <= 0 then
		return
	end
	rollover(profile)
	for _, q in SeasonService.active().quests do
		if q.kind == kind and not profile.questClaimed[q.id] then
			profile.questProgress[q.id] =
				math.min(q.goal, (profile.questProgress[q.id] or 0) + amount)
		end
	end
	StateService.markDirty(player)
end

function QuestService.init()
	StateService.setQuestProvider(QuestService.statuses)
	Remotes.fn("ClaimQuest").OnServerInvoke = function(player: Player, idArg: unknown)
		if not limiter:allow(player) then
			return false
		end
		local profile = DataService.get(player)
		local id = Validate.str(idArg, 32)
		if not profile or not id then
			return false
		end
		rollover(profile)
		for _, q in SeasonService.active().quests do
			if q.id == id then
				if profile.questClaimed[id] or (profile.questProgress[id] or 0) < q.goal then
					return false
				end
				profile.questClaimed[id] = true
				if SeasonService.active().tokenToCoinRate > 0 then
					SeasonService.addTokens(profile, q.reward)
				else
					profile.coins += q.reward * CLASSIC_COINS_PER_REWARD
				end
				StateService.markDirty(player)
				return true
			end
		end
		return false
	end
end

function QuestService.start() end

return QuestService
