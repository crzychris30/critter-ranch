--!strict
-- Game passes and developer products.
-- IMPORTANT: the ids below are 0 until you create the items on the Creator
-- Dashboard (see docs/SETUP.md, "Monetization"). An id of 0 is ignored.

return table.freeze({
	Passes = table.freeze({
		DoubleCoins = { id = 0, price = 349 },
		ExtraPens = { id = 0, price = 199 },
		LuckyHatcher = { id = 0, price = 249 },
		LongNap = { id = 0, price = 149 },
		AutoCollect = { id = 0, price = 99 },
		VIPRanch = { id = 0, price = 399 },
	}),
	Products = table.freeze({
		SeasonEgg = { id = 0, price = 99 },
		SeasonEgg3 = { id = 0, price = 249 },
		LuckBoost = { id = 0, price = 49 },
		CoinPackSmall = { id = 0, price = 25 },
		CoinPackLarge = { id = 0, price = 199 },
		InstantBreed = { id = 0, price = 29 },
		DoubleOffline = { id = 0, price = 29 },
	}),
})
