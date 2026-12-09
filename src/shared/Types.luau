--!strict
-- Shared type definitions. Anything that crosses the client/server boundary
-- (profile schema, remote payloads, config shapes) lives here so both sides agree.

export type Rarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic"

-- Genes are small string ids. Each critter has one value per slot.
export type Genes = {
	color: string,
	pattern: string,
	size: string,
	accessory: string,
}

-- A critter the player owns. Stored in the profile; keep it small.
export type CritterInstance = {
	id: string, -- unique per player (GUID)
	species: string, -- key into Config/Critters or a season pack's critters
	rarity: Rarity,
	genes: Genes,
	mutations: { string }, -- e.g. { "Shiny", "Frosted" }
	nickname: string?,
	favorite: boolean?,
	bornAt: number, -- os.time()
}

export type BreedingSlot = {
	parentA: string, -- critter ids
	parentB: string,
	readyAt: number, -- os.time() when the egg is ready
}

export type PlayerProfile = {
	version: number,
	coins: number,
	unbanked: number, -- coins earned by critters, waiting to be collected
	totalCoinsEarned: number,
	critters: { [string]: CritterInstance },
	-- pens[penIndex][slotIndex] = critter id, or nil when empty
	pens: { { [number]: string } },
	penCount: number,
	slotsPerPen: number,
	breeding: { BreedingSlot },
	pity: { [string]: number }, -- egg id -> hatches since last Epic+
	seasonTokens: { [string]: number }, -- season id -> tokens
	lastSeasonId: string?,
	feedUntil: number, -- os.time() until critters are fed (+50%)
	luckUntil: number, -- os.time() until paid 2x luck ends
	lastLogout: number,
	firstJoin: number,
	playSeconds: number,
	dailyStreak: number,
	lastDailyClaim: number,
	processedReceipts: { string }, -- last 200 purchase ids already granted
	likesReceived: number,
	likesGiven: { [string]: number }, -- target userId -> day number liked (pruned daily)
	tutorialStep: number,
	questDay: number, -- day number (os.time() // 86400) the quest progress belongs to
	questProgress: { [string]: number },
	questClaimed: { [string]: boolean },
}

-- What the client is allowed to see about its own profile.
export type ProfileSnapshot = {
	coins: number,
	unbanked: number,
	autoCollect: boolean,
	critters: { [string]: CritterInstance },
	pens: { { [number]: string } },
	penCount: number,
	slotsPerPen: number,
	breeding: { BreedingSlot },
	seasonTokens: number,
	incomePerSecond: number,
	feedUntil: number,
	luckUntil: number,
	tutorialStep: number,
	quests: { QuestStatus },
}

export type ShopItem = {
	id: string,
	displayName: string,
	cost: number, -- season tokens
	kind: "critter" | "egg" | "luck" | "coins",
	value: string?, -- species for "critter", egg id for "egg"
	amount: number?, -- seconds for "luck", coins for "coins"
}

export type QuestDef = { id: string, text: string, goal: number, kind: string, reward: number }

export type QuestStatus = {
	id: string,
	text: string,
	goal: number,
	progress: number,
	claimed: boolean,
	reward: number,
	rewardIsTokens: boolean,
}

export type EggDef = {
	id: string,
	displayName: string,
	coinCost: number?, -- nil = not buyable with coins
	tokenCost: number?, -- season tokens
	productKey: string?, -- key into Config/Products for Robux eggs
	-- weighted table: species id -> weight
	drops: { { species: string, weight: number } },
	pityEvery: number?, -- guarantee Epic+ every N hatches
	seasonOnly: boolean?,
}

export type CritterDef = {
	species: string,
	displayName: string,
	rarity: Rarity,
	baseRate: number, -- coins per second before modifiers
	color: Color3, -- placeholder body color until real models exist
	seasonId: string?, -- set for seasonal critters (they stay forever once owned)
}

export type MutationDef = {
	id: string,
	displayName: string,
	multiplier: number, -- income multiplier when present
	chance: number, -- base chance per breeding (0..1)
}

export type SeasonPack = {
	id: string,
	displayName: string,
	-- UTC dates, inclusive start / exclusive end. nil = never auto-selected.
	startsAt: { year: number, month: number, day: number }?,
	endsAt: { year: number, month: number, day: number }?,
	tokenName: string,
	tokenToCoinRate: number, -- leftover tokens convert to coins at season end
	lighting: {
		ambient: Color3,
		outdoorAmbient: Color3,
		clockTime: number,
		fogColor: Color3,
		fogEnd: number,
		brightness: number,
	},
	skyboxId: string?, -- rbxassetid for all six faces, or nil for the default sky
	musicId: string?, -- rbxassetid://...
	weather: "None" | "Snow" | "Petals" | "Rain",
	uiAccent: Color3,
	uiAccentDark: Color3,
	decorFolder: string?, -- name of a folder in ServerStorage.SeasonDecor
	eggs: { EggDef },
	critters: { CritterDef },
	mutations: { MutationDef },
	shop: { ShopItem }, -- season token shop
	quests: { QuestDef }, -- daily quests; kinds: hatch, collect, breed, sell, feed
}

return {}
