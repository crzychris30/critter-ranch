--!strict
-- Player profiles: load with session locking, autosave, save on leave and on
-- shutdown, and migrate old saves by version. Other services read and change
-- profiles only through DataService.get(player).
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Economy = require(Shared.Config.Economy)

local STORE_NAME = "PlayerData_v1"
local CURRENT_VERSION = 1
local LOCK_EXPIRE = 30 * 60 -- a lock older than this is from a crashed server
local MAX_ATTEMPTS = 5
local LOAD_LOCK_WAIT = 6 -- seconds between tries when another server holds the lock

local DataService = {}

local profiles: { [Player]: Types.PlayerProfile } = {}
local loadedSignal = Instance.new("BindableEvent")
local releasing: { [Player]: boolean } = {}
local store: DataStore? = nil
local useMemory = false

DataService.ProfileLoaded = loadedSignal.Event -- (player, profile)

local function newProfile(): Types.PlayerProfile
	local now = os.time()
	return {
		version = CURRENT_VERSION,
		coins = Economy.STARTING_COINS,
		unbanked = 0,
		totalCoinsEarned = 0,
		critters = {},
		pens = { {} },
		penCount = Economy.STARTING_PENS,
		slotsPerPen = Economy.SLOTS_PER_PEN,
		breeding = {},
		pity = {},
		seasonTokens = {},
		lastSeasonId = nil,
		feedUntil = 0,
		luckUntil = 0,
		lastLogout = 0,
		firstJoin = now,
		playSeconds = 0,
		dailyStreak = 0,
		lastDailyClaim = 0,
		processedReceipts = {},
		likesReceived = 0,
		likesGiven = {},
		tutorialStep = 0,
		questDay = 0,
		questProgress = {},
		questClaimed = {},
	}
end

-- Fill any fields missing from older saves, then bump version step by step.
local function migrate(data: any): Types.PlayerProfile
	local template = newProfile() :: any
	for k, v in template do
		if data[k] == nil then
			data[k] = v
		end
	end
	-- Example for later: if data.version < 2 then ...; data.version = 2 end
	data.version = CURRENT_VERSION
	for i = 1, data.penCount do
		data.pens[i] = data.pens[i] or {}
	end
	return data :: Types.PlayerProfile
end

local function withRetries<T>(label: string, fn: () -> T): (boolean, T?)
	for attempt = 1, MAX_ATTEMPTS do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(`[DataService] {label} failed (attempt {attempt}): {result}`)
		task.wait(2 ^ attempt)
	end
	return false, nil
end

local function keyFor(player: Player): string
	return "u_" .. player.UserId
end

-- Returns the profile, or nil if it could not be loaded safely.
local function loadProfile(player: Player): Types.PlayerProfile?
	if useMemory then
		return newProfile()
	end
	local s = store :: DataStore
	local key = keyFor(player)
	for _ = 1, 10 do
		local lockedByOther = false
		local ok, data = withRetries("load " .. key, function()
			return s:UpdateAsync(key, function(old: any)
				local now = os.time()
				if
					old
					and old.lock
					and old.lock.jobId ~= game.JobId
					and now - old.lock.time < LOCK_EXPIRE
				then
					lockedByOther = true
					return nil -- cancel the write
				end
				local record = old or { data = nil }
				record.lock = { jobId = game.JobId, time = now }
				return record
			end)
		end)
		if not ok then
			return nil
		end
		if not lockedByOther then
			local raw = data and (data :: any).data
			return if raw then migrate(raw) else newProfile()
		end
		if not player.Parent then
			return nil
		end
		task.wait(LOAD_LOCK_WAIT)
	end
	return nil
end

local function saveProfile(player: Player, release: boolean): boolean
	local profile = profiles[player]
	if not profile or useMemory then
		return true
	end
	local s = store :: DataStore
	local key = keyFor(player)
	local ok = withRetries("save " .. key, function()
		return s:UpdateAsync(key, function(old: any)
			if old and old.lock and old.lock.jobId ~= game.JobId then
				return nil -- another server owns this profile now; do not overwrite
			end
			return {
				data = profile,
				lock = if release then nil else { jobId = game.JobId, time = os.time() },
			}
		end)
	end)
	return ok
end

-- Save now without releasing the session lock (used after purchases).
function DataService.save(player: Player): boolean
	return saveProfile(player, false)
end

function DataService.get(player: Player): Types.PlayerProfile?
	return profiles[player]
end

function DataService.newId(): string
	return HttpService:GenerateGUID(false)
end

function DataService.init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		useMemory = true
		warn("[DataService] DataStores unavailable; using temporary memory profiles.", result)
	end
end

local function onPlayerAdded(player: Player)
	local profile = loadProfile(player)
	if not player.Parent then
		return
	end
	if not profile then
		player:Kick("Your ranch could not be loaded. Please rejoin in a minute.")
		return
	end
	profiles[player] = profile
	loadedSignal:Fire(player, profile)
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if not profile or releasing[player] then
		return
	end
	releasing[player] = true
	profile.lastLogout = os.time()
	saveProfile(player, true)
	profiles[player] = nil
	releasing[player] = nil
end

function DataService.start()
	-- In Studio without "Enable Studio Access to API Services", DataStore calls
	-- fail. Detect that once and use temporary profiles instead of kicking.
	if store and RunService:IsStudio() then
		local ok = pcall(function()
			(store :: DataStore):GetAsync("studio_access_check")
		end)
		if not ok then
			useMemory = true
			warn(
				"[DataService] Studio has no DataStore access; progress will NOT save. Turn on Game Settings > Security > Enable Studio Access to API Services."
			)
		end
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, p in Players:GetPlayers() do
		task.spawn(onPlayerAdded, p)
	end
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	task.spawn(function()
		while true do
			task.wait(Economy.AUTOSAVE_INTERVAL)
			for player in profiles do
				task.spawn(saveProfile, player, false)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				onPlayerRemoving(player)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.25)
		end
	end)
end

return DataService
