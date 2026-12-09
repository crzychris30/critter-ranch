--!strict
-- Test commands for playtesting in Roblox Studio ONLY. On live servers every
-- command is refused, so these can never be abused by players.
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local Income = require(Shared.Util.Income)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local SeasonService = require(script.Parent.SeasonService)
local RanchService = require(script.Parent.RanchService)

local DevService = {}

local COMMANDS: { [string]: (Player, any) -> string } = {
	coins = function(player, profile)
		profile.coins += 1_000_000
		StateService.markDirty(player)
		return "Added 1,000,000 coins"
	end,
	tokens = function(player, profile)
		SeasonService.addTokens(profile, 500)
		StateService.markDirty(player)
		return "Added 500 season tokens"
	end,
	breed = function(player, profile)
		for _, slot in profile.breeding do
			slot.readyAt = os.time()
		end
		StateService.markDirty(player)
		return "All breeding is ready"
	end,
	quests = function(player, profile)
		for _, q in SeasonService.active().quests do
			profile.questProgress[q.id] = q.goal
		end
		StateService.markDirty(player)
		return "All quests complete"
	end,
	tutorial = function(player, profile)
		profile.tutorialStep = 0
		StateService.markDirty(player)
		return "Tutorial reset"
	end,
	offline = function(player, profile)
		-- Pays what 3 hours offline would pay (no Long Nap pass).
		local base = Income.perSecond(profile, { doubleCoins = false, now = 0 })
		local amount = Income.offline(base, 3 * 3600, false)
		profile.coins += amount
		StateService.markDirty(player)
		return `3 hours offline would pay {amount} coins (added)`
	end,
	wipe = function(player, profile)
		table.clear(profile.critters)
		for i = 1, profile.penCount do
			profile.pens[i] = {}
		end
		table.clear(profile.breeding)
		RanchService.fireChanged(player)
		return "Critters wiped"
	end,
}

function DevService.init()
	Remotes.fn("DevCommand").OnServerInvoke = function(player: Player, cmd: unknown)
		if not RunService:IsStudio() then
			return "Dev commands only work in Studio"
		end
		local profile = DataService.get(player)
		local fn = typeof(cmd) == "string" and COMMANDS[cmd]
		if not profile or not fn then
			return "Unknown command"
		end
		return fn(player, profile)
	end
end

function DevService.start() end

return DevService
