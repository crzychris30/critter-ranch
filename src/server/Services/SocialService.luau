--!strict
-- Visiting and liking ranches, in-game leaderstats, and global leaderboards
-- (OrderedDataStore, refreshed every few minutes to stay inside limits).
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Remotes = require(Shared.Remotes)
local DataService = require(script.Parent.DataService)
local StateService = require(script.Parent.StateService)
local WorldService = require(script.Parent.WorldService)
local QuestService = require(script.Parent.QuestService)
local RateLimiter = require(script.Parent.Parent.Util.RateLimiter)
local Validate = require(script.Parent.Parent.Util.Validate)

local SocialService = {}

export type Entry = { rank: number, userId: number, name: string, value: number }

local BOARD_REFRESH = 300 -- seconds
local BOARD_SIZE = 10

local limiter = RateLimiter.new(1, 3)
local boards: { coins: { Entry }, likes: { Entry } } = { coins = {}, likes = {} }
local coinStore: OrderedDataStore? = nil
local likeStore: OrderedDataStore? = nil
local nameCache: { [number]: string } = {}

local function today(): number
	return os.time() // 86400
end

local function setStat(player: Player, name: string, value: number)
	local stats = player:FindFirstChild("leaderstats")
	local v = stats and stats:FindFirstChild(name)
	if v and v:IsA("IntValue") then
		v.Value = math.floor(value)
	end
end

local function makeStats(player: Player, profile: Types.PlayerProfile)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, info in { { "Coins", profile.coins }, { "Likes", profile.likesReceived } } do
		local v = Instance.new("IntValue")
		v.Name = info[1] :: string
		v.Value = math.floor(info[2] :: number)
		v.Parent = stats
	end
	stats.Parent = player
end

local function nameFor(userId: number): string
	local cached = nameCache[userId]
	if cached then
		return cached
	end
	local ok, name = pcall(Players.GetNameFromUserIdAsync, Players, userId)
	local result = if ok and name then name else "Rancher"
	nameCache[userId] = result
	return result
end

local function readBoard(store: OrderedDataStore): { Entry }
	local ok, pages = pcall(function()
		return store:GetSortedAsync(false, BOARD_SIZE)
	end)
	if not ok or not pages then
		return {}
	end
	local list = {}
	for rank, item in (pages :: DataStorePages):GetCurrentPage() do
		local userId = tonumber(string.match(item.key, "%d+")) or 0
		table.insert(
			list,
			{ rank = rank, userId = userId, name = nameFor(userId), value = item.value }
		)
	end
	return list
end

local function writeScores()
	for _, player in Players:GetPlayers() do
		local profile = DataService.get(player)
		if profile then
			local key = "u_" .. player.UserId
			if coinStore then
				pcall(function()
					(coinStore :: OrderedDataStore):SetAsync(
						key,
						math.floor(profile.totalCoinsEarned)
					)
				end)
			end
			if likeStore then
				pcall(function()
					(likeStore :: OrderedDataStore):SetAsync(key, profile.likesReceived)
				end)
			end
		end
	end
end

function SocialService.init()
	local ok1, cs =
		pcall(DataStoreService.GetOrderedDataStore, DataStoreService, "Board_TotalCoins_v1")
	local ok2, ls = pcall(DataStoreService.GetOrderedDataStore, DataStoreService, "Board_Likes_v1")
	coinStore = if ok1 then cs else nil
	likeStore = if ok2 then ls else nil

	Remotes.fn("VisitRanch").OnServerInvoke = function(player: Player, idArg: unknown)
		if not limiter:allow(player) then
			return false
		end
		local userId = Validate.int(idArg, 0, 2 ^ 53)
		local target = if userId == 0
			then player
			elseif userId then Players:GetPlayerByUserId(userId)
			else nil
		local spot = target and WorldService.plotSpawn(target)
		local char = player.Character
		if not spot or not char then
			return false
		end
		char:PivotTo(spot)
		return true
	end

	Remotes.fn("LikeRanch").OnServerInvoke = function(player: Player, idArg: unknown)
		if not limiter:allow(player) then
			return false
		end
		local userId = Validate.int(idArg, 1, 2 ^ 53)
		local target = userId and Players:GetPlayerByUserId(userId)
		local profile = DataService.get(player)
		local targetProfile = target and DataService.get(target)
		if not userId or not target or target == player or not profile or not targetProfile then
			return false
		end
		local key = tostring(userId)
		if profile.likesGiven[key] == today() then
			return false
		end
		profile.likesGiven[key] = today()
		targetProfile.likesReceived += 1
		setStat(target, "Likes", targetProfile.likesReceived)
		QuestService.progress(player, "like", 1)
		Remotes.event("Notify"):FireClient(target, `{player.DisplayName} liked your ranch!`)
		StateService.markDirty(target)
		return true
	end

	Remotes.fn("GetLeaderboards").OnServerInvoke = function(_player: Player)
		return boards
	end
end

function SocialService.start()
	DataService.ProfileLoaded:Connect(function(player, profile)
		-- Forget likes from earlier days so the table never grows.
		local d = today()
		for k, day in profile.likesGiven do
			if day ~= d then
				profile.likesGiven[k] = nil
			end
		end
		makeStats(player, profile)
	end)

	-- Keep the Coins leaderstat in step without touching every coin change.
	task.spawn(function()
		while true do
			task.wait(2)
			for _, player in Players:GetPlayers() do
				local profile = DataService.get(player)
				if profile then
					setStat(player, "Coins", profile.coins)
				end
			end
		end
	end)

	task.spawn(function()
		while true do
			writeScores()
			if coinStore then
				boards.coins = readBoard(coinStore)
			end
			if likeStore then
				boards.likes = readBoard(likeStore)
			end
			task.wait(BOARD_REFRESH)
		end
	end)
end

return SocialService
