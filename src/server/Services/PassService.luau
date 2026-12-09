--!strict
-- Game pass ownership, cached per player and refreshed when a pass is bought
-- in game. Passes with id 0 (not created yet) are treated as not owned.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Products = require(Shared.Config.Products)

local PassService = {}

local owned: { [Player]: { [string]: boolean } } = {}
local changed = Instance.new("BindableEvent")
PassService.Changed = changed.Event -- (player, passKey)

local function keyForId(passId: number): string?
	for key, info in Products.Passes do
		if info.id == passId and passId ~= 0 then
			return key
		end
	end
	return nil
end

function PassService.has(player: Player, key: string): boolean
	local set = owned[player]
	return set ~= nil and set[key] == true
end

local function load(player: Player)
	local set = {}
	owned[player] = set
	for key, info in Products.Passes do
		if info.id ~= 0 then
			local ok, result = pcall(
				MarketplaceService.UserOwnsGamePassAsync,
				MarketplaceService,
				player.UserId,
				info.id
			)
			set[key] = ok and result == true
		end
	end
end

function PassService.init() end

function PassService.start()
	Players.PlayerAdded:Connect(load)
	for _, p in Players:GetPlayers() do
		task.spawn(load, p)
	end
	Players.PlayerRemoving:Connect(function(p)
		owned[p] = nil
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		local key = keyForId(passId)
		if purchased and key and owned[player] then
			owned[player][key] = true
			changed:Fire(player, key)
		end
	end)
end

return PassService
