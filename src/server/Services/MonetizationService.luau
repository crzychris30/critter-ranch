--!strict
-- Developer product receipts. Grants happen ONLY here, never from a client
-- request. Each receipt id is stored in the profile so a retry is never
-- granted twice.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Products = require(Shared.Config.Products)
local Economy = require(Shared.Config.Economy)
local Remotes = require(Shared.Remotes)
local DataService = require(script.Parent.DataService)

local MonetizationService = {}

local MAX_RECEIPTS_KEPT = 200

-- productKey -> grant function. Returns true when granted.
local handlers: { [string]: (Player, Types.PlayerProfile) -> boolean } = {}

function MonetizationService.register(
	productKey: string,
	handler: (Player, Types.PlayerProfile) -> boolean
)
	handlers[productKey] = handler
end

-- Ask the client to show the purchase prompt for a product (server-initiated).
function MonetizationService.prompt(player: Player, productKey: string): boolean
	local info = (Products.Products :: any)[productKey]
	if not info or info.id == 0 then
		Remotes.event("Notify"):FireClient(player, "This item is not for sale yet.")
		return false
	end
	MarketplaceService:PromptProductPurchase(player, info.id)
	return true
end

local function keyForProductId(productId: number): string?
	for key, info in Products.Products do
		if info.id == productId and productId ~= 0 then
			return key
		end
	end
	return nil
end

local function processReceipt(receipt: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = player and DataService.get(player)
	if not player or not profile then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- Roblox retries later
	end
	local receiptId = tostring(receipt.PurchaseId)
	if table.find(profile.processedReceipts, receiptId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local key = keyForProductId(receipt.ProductId)
	local handler = key and handlers[key]
	if not handler then
		warn("[Monetization] No handler for product", receipt.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local ok, granted = pcall(handler, player, profile)
	if not ok or not granted then
		warn("[Monetization] Grant failed", key, granted)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	table.insert(profile.processedReceipts, receiptId)
	while #profile.processedReceipts > MAX_RECEIPTS_KEPT do
		table.remove(profile.processedReceipts, 1)
	end
	if not DataService.save(player) then
		-- Keep the receipt in memory so a retry is ignored; the autosave will persist it.
		warn("[Monetization] Save after grant failed; autosave will retry")
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function MonetizationService.init()
	MonetizationService.register("LuckBoost", function(_player, profile)
		local now = os.time()
		profile.luckUntil = math.max(profile.luckUntil, now) + Economy.LUCK_BOOST_DURATION
		return true
	end)
end

function MonetizationService.start()
	MarketplaceService.ProcessReceipt = processReceipt
end

return MonetizationService
