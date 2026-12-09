--!strict
-- Picks the active season at server start (and re-checks hourly), clones the
-- season's decor into the world, converts last season's leftover tokens to
-- coins, and tells clients which season to show.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Seasons = require(Shared.Seasons)
local Remotes = require(Shared.Remotes)
local DataService = require(script.Parent.DataService)

local SeasonService = {}

local active: Types.SeasonPack = Seasons.Classic
local decorInstance: Instance? = nil
local changed = Instance.new("BindableEvent")
SeasonService.Changed = changed.Event -- (pack)

function SeasonService.active(): Types.SeasonPack
	return active
end

local function applyDecor(pack: Types.SeasonPack)
	if decorInstance then
		decorInstance:Destroy()
		decorInstance = nil
	end
	local root = ServerStorage:FindFirstChild("SeasonDecor")
	local source = pack.decorFolder and root and root:FindFirstChild(pack.decorFolder)
	if source then
		local copy = source:Clone()
		copy.Name = "ActiveSeasonDecor"
		copy.Parent = Workspace
		decorInstance = copy
	end
end

-- When a player joins in a new season, turn the old season's tokens into coins.
local function settleTokens(profile: Types.PlayerProfile)
	local last = profile.lastSeasonId
	if last and last ~= active.id then
		local oldPack = Seasons.byId(last)
		local leftover = profile.seasonTokens[last] or 0
		if oldPack and leftover > 0 then
			profile.coins += leftover * oldPack.tokenToCoinRate
		end
		profile.seasonTokens[last] = nil
	end
	profile.lastSeasonId = active.id
end

local function setActive(pack: Types.SeasonPack)
	if pack.id == active.id then
		return
	end
	active = pack
	applyDecor(pack)
	Workspace:SetAttribute("SeasonId", pack.id)
	for _, p in Players:GetPlayers() do
		local profile = DataService.get(p)
		if profile then
			settleTokens(profile)
		end
	end
	Remotes.event("SeasonChanged"):FireAllClients(pack.id)
	changed:Fire(pack)
	print(`[SeasonService] Active season: {pack.displayName} ({pack.id})`)
end

function SeasonService.tokens(profile: Types.PlayerProfile): number
	return profile.seasonTokens[active.id] or 0
end

function SeasonService.addTokens(profile: Types.PlayerProfile, amount: number)
	profile.seasonTokens[active.id] = (profile.seasonTokens[active.id] or 0) + amount
end

function SeasonService.init()
	active =
		Seasons.activeAt(os.time(), if RunService:IsStudio() then Seasons.STUDIO_PREVIEW else nil)
	Workspace:SetAttribute("SeasonId", active.id)
end

function SeasonService.start()
	applyDecor(active)
	print(`[SeasonService] Active season: {active.displayName} ({active.id})`)
	DataService.ProfileLoaded:Connect(function(_player, profile)
		settleTokens(profile)
	end)
	task.spawn(function()
		while true do
			task.wait(3600)
			if not RunService:IsStudio() then
				setActive(Seasons.activeAt(os.time()))
			end
		end
	end)
end

return SeasonService
