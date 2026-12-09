--!strict
-- The whole player HUD, built in code so it syncs with Rojo: currency bar,
-- side buttons, one reusable panel (Eggs / Critters / Ranch / Shop) and toasts.
-- Placeholder styling; swap in final art later. Colors follow the season.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)
local Remotes = require(Shared.Remotes)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Config.Economy)
local Products = require(Shared.Config.Products)
local Income = require(Shared.Util.Income)
local ClientState = require(script.Parent.Parent.ClientState)

local HudController = {}

type Tab = "Eggs" | "Critters" | "Ranch" | "Shop"

local player = Players.LocalPlayer
local gui: ScreenGui
local coinsLabel: TextLabel
local incomeLabel: TextLabel
local tokensLabel: TextLabel
local collectButton: TextButton
local panel: Frame
local panelTitle: TextLabel
local list: ScrollingFrame
local toastHolder: Frame
local currentTab: Tab? = nil
local breedPick: { string } = {}
local accentThings: { GuiObject } = {}
local trackAccent = true -- only the persistent buttons built in init() are tracked

local FONT = Enum.Font.FredokaOne
local RARITY_COLORS = {
	Common = Color3.fromRGB(200, 200, 200),
	Uncommon = Color3.fromRGB(110, 210, 110),
	Rare = Color3.fromRGB(90, 160, 255),
	Epic = Color3.fromRGB(190, 110, 255),
	Legendary = Color3.fromRGB(255, 190, 60),
	Mythic = Color3.fromRGB(255, 90, 120),
}

local function fmt(n: number): string
	n = math.floor(n)
	if n >= 1e9 then
		return string.format("%.1fB", n / 1e9)
	elseif n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e4 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end

local function corner(parent: GuiObject, px: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

local function label(parent: Instance, text: string, size: UDim2, pos: UDim2?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = FONT
	l.TextScaled = true
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.6
	l.Text = text
	l.Size = size
	l.Position = pos or UDim2.new()
	l.Parent = parent
	return l
end

local function button(parent: Instance, text: string, size: UDim2, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Font = FONT
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.Size = size
	b.AutoButtonColor = true
	b.BackgroundColor3 = ClientState.season.uiAccent
	corner(b, 10)
	b.Parent = parent
	b.Activated:Connect(onClick)
	if trackAccent then
		table.insert(accentThings, b)
	end
	return b
end

function HudController.toast(text: string)
	local t = label(toastHolder, text, UDim2.new(1, 0, 0, 34))
	t.BackgroundTransparency = 0.25
	t.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	corner(t, 8)
	task.delay(3.5, function()
		local tween = TweenService:Create(
			t,
			TweenInfo.new(0.4),
			{ TextTransparency = 1, BackgroundTransparency = 1 }
		)
		tween:Play()
		tween.Completed:Wait()
		t:Destroy()
	end)
end

local function row(height: number): Frame
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -8, 0, height)
	f.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
	f.BackgroundTransparency = 0.2
	corner(f, 8)
	f.Parent = list
	return f
end

local function clearList()
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function promptProduct(key: string)
	local info = (Products.Products :: any)[key]
	if info and info.id ~= 0 then
		MarketplaceService:PromptProductPurchase(player, info.id)
	else
		HudController.toast("Not for sale yet (product id not set).")
	end
end

local function promptPass(key: string)
	local info = (Products.Passes :: any)[key]
	if info and info.id ~= 0 then
		MarketplaceService:PromptGamePassPurchase(player, info.id)
	else
		HudController.toast("Not for sale yet (pass id not set).")
	end
end

local renderTab: (Tab) -> ()

local function renderEggs(snap: Types.ProfileSnapshot)
	for _, egg in Catalog.eggsFor(ClientState.season) do
		local r = row(56)
		label(r, egg.displayName, UDim2.new(0.45, 0, 0.6, 0), UDim2.fromScale(0.02, 0.2))
		local cost = if egg.productKey
			then "Robux"
			elseif
				egg.tokenCost and snap.seasonTokens >= egg.tokenCost
			then `{egg.tokenCost} {ClientState.season.tokenName}`
			else `{fmt(egg.coinCost or 0)} coins`
		label(r, cost, UDim2.new(0.25, 0, 0.5, 0), UDim2.fromScale(0.47, 0.25))
		button(r, "Hatch", UDim2.new(0.22, 0, 0.7, 0), function()
			local result = Remotes.fn("HatchEgg"):InvokeServer(egg.id)
			if result and result.ok and result.critter then
				local c = result.critter :: Types.CritterInstance
				HudController.toast(`You hatched a {c.rarity} {c.species}!`)
			elseif result and result.reason then
				HudController.toast(result.reason)
			end
		end).Position =
			UDim2.fromScale(0.76, 0.15)
	end
	label(row(28), "Odds are shown in each egg's info (coming soon).", UDim2.fromScale(1, 1))
end

local function renderCritters(snap: Types.ProfileSnapshot)
	local now = os.time()
	for i, slot in snap.breeding do
		local r = row(48)
		local left = slot.readyAt - now
		local a, b = snap.critters[slot.parentA], snap.critters[slot.parentB]
		local names = `{a and a.species or "?"} + {b and b.species or "?"}`
		label(
			r,
			if left > 0 then `{names}: {left // 60}m {left % 60}s` else `{names}: ready!`,
			UDim2.new(0.6, 0, 0.7, 0),
			UDim2.fromScale(0.02, 0.15)
		)
		if left > 0 then
			button(r, "Speed up", UDim2.new(0.3, 0, 0.7, 0), function()
				promptProduct("InstantBreed")
			end).Position =
				UDim2.fromScale(0.68, 0.15)
		else
			button(r, "Claim", UDim2.new(0.3, 0, 0.7, 0), function()
				local baby = Remotes.fn("ClaimBreeding"):InvokeServer(i)
				if baby then
					local muts = if #baby.mutations > 0
						then " (" .. table.concat(baby.mutations, ", ") .. ")"
						else ""
					HudController.toast(`A baby {baby.species} was born{muts}!`)
				end
			end).Position =
				UDim2.fromScale(0.68, 0.15)
		end
	end

	local critters = {}
	for _, c in snap.critters do
		table.insert(critters, c)
	end
	table.sort(critters, function(x, y)
		local rx, ry = Catalog.RARITY_ORDER[x.rarity] or 0, Catalog.RARITY_ORDER[y.rarity] or 0
		if rx ~= ry then
			return rx > ry
		end
		return Income.critterRate(x) > Income.critterRate(y)
	end)

	if #breedPick == 2 then
		button(row(44), "Breed the two selected critters", UDim2.fromScale(1, 1), function()
			local ok = Remotes.fn("StartBreeding"):InvokeServer(breedPick[1], breedPick[2])
			HudController.toast(
				if ok
					then "Breeding started!"
					else "Could not breed (coins, slots or busy critter)."
			)
			table.clear(breedPick)
			renderTab("Critters")
		end)
	end

	for _, c in critters do
		local r = row(52)
		local muts = if #c.mutations > 0 then " ✦ " .. table.concat(c.mutations, ", ") else ""
		local name =
			label(r, `{c.species}{muts}`, UDim2.new(0.5, 0, 0.5, 0), UDim2.fromScale(0.02, 0.05))
		name.TextXAlignment = Enum.TextXAlignment.Left
		local info = label(
			r,
			`{c.rarity} · {fmt(Income.critterRate(c))}/s · {c.genes.color} {c.genes.pattern}`,
			UDim2.new(0.5, 0, 0.38, 0),
			UDim2.fromScale(0.02, 0.58)
		)
		info.TextXAlignment = Enum.TextXAlignment.Left
		info.TextColor3 = RARITY_COLORS[c.rarity] or Color3.new(1, 1, 1)
		local picked = table.find(breedPick, c.id) ~= nil
		button(r, if picked then "Picked" else "Breed", UDim2.new(0.2, 0, 0.7, 0), function()
			local idx = table.find(breedPick, c.id)
			if idx then
				table.remove(breedPick, idx)
			elseif #breedPick < 2 then
				table.insert(breedPick, c.id)
			end
			renderTab("Critters")
		end).Position =
			UDim2.fromScale(0.54, 0.15)
		button(r, `Sell {fmt(Income.sellValue(c))}`, UDim2.new(0.22, 0, 0.7, 0), function()
			Remotes.fn("SellCritter"):InvokeServer(c.id)
		end).Position =
			UDim2.fromScale(0.76, 0.15)
	end
end

local function renderRanch(snap: Types.ProfileSnapshot)
	local nextCost = Economy.PEN_BASE_COST * 2 ^ (snap.penCount - 1)
	local r1 = row(52)
	label(r1, `Pens: {snap.penCount}`, UDim2.new(0.5, 0, 0.6, 0), UDim2.fromScale(0.02, 0.2))
	button(r1, `Buy pen ({fmt(nextCost)})`, UDim2.new(0.45, 0, 0.7, 0), function()
		if not Remotes.fn("BuyPen"):InvokeServer() then
			HudController.toast("Can't buy a pen (coins or pen limit).")
		end
	end).Position =
		UDim2.fromScale(0.53, 0.15)

	local r2 = row(52)
	local fedLeft = snap.feedUntil - os.time()
	label(
		r2,
		if fedLeft > 0 then `Fed for {fedLeft // 60} min (+50%)` else "Hungry critters",
		UDim2.new(0.5, 0, 0.6, 0),
		UDim2.fromScale(0.02, 0.2)
	)
	button(
		r2,
		`Feed ({Economy.FEED_COST_PER_PEN * snap.penCount})`,
		UDim2.new(0.45, 0, 0.7, 0),
		function()
			Remotes.fn("FeedCritters"):InvokeServer()
		end
	).Position =
		UDim2.fromScale(0.53, 0.15)

	local r3 = row(52)
	label(r3, "Daily reward", UDim2.new(0.5, 0, 0.6, 0), UDim2.fromScale(0.02, 0.2))
	button(r3, "Claim", UDim2.new(0.45, 0, 0.7, 0), function()
		if not Remotes.fn("ClaimDaily"):InvokeServer() then
			HudController.toast("Come back tomorrow!")
		end
	end).Position =
		UDim2.fromScale(0.53, 0.15)
end

local SHOP_PASSES = {
	{ key = "DoubleCoins", text = "2x Coins" },
	{ key = "ExtraPens", text = "+2 Pens" },
	{ key = "LuckyHatcher", text = "Lucky Hatcher" },
	{ key = "LongNap", text = "Long Nap" },
	{ key = "AutoCollect", text = "Auto Collect" },
	{ key = "VIPRanch", text = "VIP Ranch" },
}
local SHOP_PRODUCTS = {
	{ key = "LuckBoost", text = "2x Luck, 15 min" },
	{ key = "CoinPackSmall", text = "Coin Pack" },
	{ key = "CoinPackLarge", text = "Big Coin Pack" },
	{ key = "SeasonEgg3", text = "3 Season Eggs" },
}

local function renderShop(_snap: Types.ProfileSnapshot)
	for _, item in SHOP_PASSES do
		local info = (Products.Passes :: any)[item.key]
		local r = row(48)
		label(r, item.text, UDim2.new(0.55, 0, 0.6, 0), UDim2.fromScale(0.02, 0.2))
		button(r, `R$ {info.price}`, UDim2.new(0.35, 0, 0.7, 0), function()
			promptPass(item.key)
		end).Position =
			UDim2.fromScale(0.62, 0.15)
	end
	for _, item in SHOP_PRODUCTS do
		local info = (Products.Products :: any)[item.key]
		local r = row(48)
		label(r, item.text, UDim2.new(0.55, 0, 0.6, 0), UDim2.fromScale(0.02, 0.2))
		button(r, `R$ {info.price}`, UDim2.new(0.35, 0, 0.7, 0), function()
			promptProduct(item.key)
		end).Position =
			UDim2.fromScale(0.62, 0.15)
	end
end

renderTab = function(tab: Tab)
	currentTab = tab
	panel.Visible = true
	panelTitle.Text = tab
	local scroll = list.CanvasPosition
	clearList()
	local snap = ClientState.snapshot
	if not snap then
		return
	end
	if tab == "Eggs" then
		renderEggs(snap)
	elseif tab == "Critters" then
		renderCritters(snap)
	elseif tab == "Ranch" then
		renderRanch(snap)
	else
		renderShop(snap)
	end
	list.CanvasPosition = scroll
end

local function refreshBar(snap: Types.ProfileSnapshot)
	coinsLabel.Text = `🪙 {fmt(snap.coins)}`
	incomeLabel.Text = `+{fmt(snap.incomePerSecond)}/s`
	tokensLabel.Text = `{ClientState.season.tokenName}: {snap.seasonTokens}`
	tokensLabel.Visible = ClientState.season.tokenToCoinRate > 0
	collectButton.Visible = not snap.autoCollect
	collectButton.Text = `Collect {fmt(snap.unbanked)}`
end

local function applyAccent(pack: Types.SeasonPack)
	for _, thing in accentThings do
		if thing.Parent then
			thing.BackgroundColor3 = pack.uiAccent
		end
	end
	panel.BackgroundColor3 = pack.uiAccentDark
end

function HudController.init()
	gui = Instance.new("ScreenGui")
	gui.Name = "CritterRanchHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0.5, 0, 0.07, 0)
	bar.Position = UDim2.new(0.25, 0, 0.01, 0)
	bar.BackgroundTransparency = 1
	bar.Parent = gui
	coinsLabel = label(bar, "🪙 0", UDim2.fromScale(0.4, 1))
	incomeLabel = label(bar, "+0/s", UDim2.fromScale(0.25, 0.8), UDim2.fromScale(0.4, 0.1))
	tokensLabel = label(bar, "", UDim2.fromScale(0.35, 0.7), UDim2.fromScale(0.65, 0.15))

	local side = Instance.new("Frame")
	side.Size = UDim2.new(0.14, 0, 0.6, 0)
	side.Position = UDim2.new(0.01, 0, 0.2, 0)
	side.BackgroundTransparency = 1
	side.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0.02, 0)
	layout.Parent = side
	collectButton = button(side, "Collect 0", UDim2.fromScale(1, 0.15), function()
		Remotes.fn("Collect"):InvokeServer()
	end)
	for _, tab: Tab in { "Eggs", "Critters", "Ranch", "Shop" } :: { Tab } do
		button(side, tab, UDim2.fromScale(1, 0.15), function()
			if panel.Visible and currentTab == tab then
				panel.Visible = false
				currentTab = nil
			else
				renderTab(tab)
			end
		end)
	end

	panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(0.5, 0.65)
	panel.Position = UDim2.fromScale(0.25, 0.18)
	panel.Visible = false
	panel.Parent = gui
	corner(panel, 14)
	panelTitle = label(panel, "", UDim2.fromScale(0.8, 0.1), UDim2.fromScale(0.1, 0.01))
	local close = button(panel, "X", UDim2.fromScale(0.08, 0.09), function()
		panel.Visible = false
		currentTab = nil
	end)
	close.Position = UDim2.fromScale(0.9, 0.015)
	list = Instance.new("ScrollingFrame")
	list.Size = UDim2.fromScale(0.96, 0.86)
	list.Position = UDim2.fromScale(0.02, 0.12)
	list.BackgroundTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 6
	list.Parent = panel
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.Parent = list

	toastHolder = Instance.new("Frame")
	toastHolder.Size = UDim2.fromScale(0.4, 0.3)
	toastHolder.Position = UDim2.fromScale(0.3, 0.68)
	toastHolder.BackgroundTransparency = 1
	toastHolder.Parent = gui
	local toastLayout = Instance.new("UIListLayout")
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	toastLayout.Padding = UDim.new(0, 4)
	toastLayout.Parent = toastHolder

	trackAccent = false
	gui.Parent = player:WaitForChild("PlayerGui")

	Remotes.event("Notify").OnClientEvent:Connect(function(text: string)
		if typeof(text) == "string" then
			HudController.toast(text)
		end
	end)
	ClientState.Changed:Connect(function(snap: Types.ProfileSnapshot)
		refreshBar(snap)
	end)
	ClientState.SeasonChanged:Connect(applyAccent)
end

function HudController.start()
	applyAccent(ClientState.season)
	-- Re-render the open panel every few seconds (timers, prices) without
	-- rebuilding it on every coin tick.
	while true do
		task.wait(2)
		if panel.Visible and currentTab and currentTab ~= "Shop" then
			renderTab(currentTab)
		end
	end
end

return HudController
