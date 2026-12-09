--!strict
-- Tunable economy values. Replicated to clients for display only: the server
-- never trusts a value the client reports from this file.

return table.freeze({
	STARTING_COINS = 150,

	-- Ranch
	STARTING_PENS = 1,
	MAX_PENS_FREE = 6,
	MAX_PENS_WITH_PASS = 8,
	SLOTS_PER_PEN = 4,
	PEN_BASE_COST = 500, -- cost of pen #2; each next pen doubles
	FEED_COST_PER_PEN = 50,
	FEED_DURATION = 30 * 60, -- seconds
	FEED_MULTIPLIER = 1.5,

	-- Idle and offline income
	INCOME_TICK = 1, -- seconds between server income ticks
	OFFLINE_RATE = 0.25,
	OFFLINE_RATE_WITH_PASS = 0.5,
	OFFLINE_CAP_HOURS = 8,
	OFFLINE_CAP_HOURS_WITH_PASS = 12,
	MIN_OFFLINE_SECONDS = 60, -- ignore very short gaps (rejoins)

	-- Rarity multipliers applied on top of a species' base rate
	RARITY_SELL_VALUE = table.freeze({
		Common = 20,
		Uncommon = 60,
		Rare = 250,
		Epic = 1200,
		Legendary = 8000,
		Mythic = 50000,
	}),

	-- Breeding
	BREEDING_SLOTS_FREE = 1,
	BREEDING_SLOTS_VIP = 2,
	BREEDING_FEE_FRACTION = 0.1, -- of the parents' combined sell value
	BREEDING_TIME = table.freeze({ -- seconds, by the rarer parent
		Common = 5 * 60,
		Uncommon = 10 * 60,
		Rare = 20 * 60,
		Epic = 30 * 60,
		Legendary = 45 * 60,
		Mythic = 60 * 60,
	}),
	GENE_MUTATION_CHANCE_MULT_WITH_LUCK = 2,

	-- Luck
	LUCK_PASS_BONUS = 0.25, -- +25% weight to Rare and above
	LUCK_BOOST_MULT = 2, -- paid 15 minute boost
	LUCK_BOOST_DURATION = 15 * 60,

	-- Daily login streak rewards (coins), day 1..7
	DAILY_REWARDS = table.freeze({ 100, 200, 400, 700, 1000, 1500, 3000 }),

	-- Limits
	MAX_CRITTERS = 300,
	AUTOSAVE_INTERVAL = 120,
})
