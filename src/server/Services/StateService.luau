--!strict
-- Builds the client-visible snapshot of a profile and pushes it after changes.
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Remotes = require(Shared.Remotes)
local Income = require(Shared.Util.Income)
local DataService = require(script.Parent.DataService)
local SeasonService = require(script.Parent.SeasonService)
local Passes = require(script.Parent.PassService)

local StateService = {}

local dirty: { [Player]: boolean } = {}
local questProvider: ((Types.PlayerProfile) -> { Types.QuestStatus })? = nil

-- QuestService registers itself here (it depends on StateService, so StateService
-- cannot require it directly).
function StateService.setQuestProvider(fn: (Types.PlayerProfile) -> { Types.QuestStatus })
	questProvider = fn
end

function StateService.snapshot(player: Player, profile: Types.PlayerProfile): Types.ProfileSnapshot
	return {
		coins = profile.coins,
		unbanked = profile.unbanked,
		autoCollect = Passes.has(player, "AutoCollect"),
		critters = profile.critters,
		pens = profile.pens,
		penCount = profile.penCount,
		slotsPerPen = profile.slotsPerPen,
		breeding = profile.breeding,
		seasonTokens = SeasonService.tokens(profile),
		incomePerSecond = Income.perSecond(profile, {
			doubleCoins = Passes.has(player, "DoubleCoins"),
			now = os.time(),
		}),
		feedUntil = profile.feedUntil,
		luckUntil = profile.luckUntil,
		tutorialStep = profile.tutorialStep,
		quests = if questProvider then questProvider(profile) else {},
	}
end

-- Mark a player's state as changed; it is sent at most 4 times a second.
function StateService.markDirty(player: Player)
	dirty[player] = true
end

function StateService.pushNow(player: Player)
	local profile = DataService.get(player)
	if profile then
		dirty[player] = nil
		Remotes.event("ProfileUpdated"):FireClient(player, StateService.snapshot(player, profile))
	end
end

function StateService.init()
	Remotes.fn("GetState").OnServerInvoke = function(player: Player)
		local profile = DataService.get(player)
		if not profile then
			return nil, SeasonService.active().id
		end
		return StateService.snapshot(player, profile), SeasonService.active().id
	end
end

function StateService.start()
	Players.PlayerRemoving:Connect(function(p)
		dirty[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			for player in dirty do
				StateService.pushNow(player)
			end
		end
	end)
end

return StateService
