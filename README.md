# Critter Ranch

An original Roblox hatch, raise and breed tycoon with swappable seasons.
Written in Luau and synced into Roblox Studio with [Rojo](https://rojo.space).

**New here? Start with [docs/SETUP.md](docs/SETUP.md)** for step-by-step setup in Studio.

## What's in the code

| Area | File(s) |
| --- | --- |
| Player saving (session locks, autosave, migrations) | `src/server/Services/DataService.luau` |
| Coins, idle and offline income, daily reward | `src/server/Services/EconomyService.luau` |
| Pens, placing, selling, feeding | `src/server/Services/RanchService.luau` |
| Eggs and hatching (server rolls, pity, luck) | `src/server/Services/EggService.luau` |
| Breeding, genes and mutations | `src/server/Services/BreedingService.luau`, `src/shared/Util/Breeding.luau` |
| Seasons (what's active, decor, token cleanup) | `src/server/Services/SeasonService.luau`, `src/shared/Seasons/` |
| Game passes and Robux products | `src/server/Services/PassService.luau`, `MonetizationService.luau`, `src/shared/Config/Products.luau` |
| Ranch plots in the world (placeholder parts) | `src/server/Services/WorldService.luau` |
| HUD and season visuals | `src/client/Controllers/` |
| All tunable numbers | `src/shared/Config/` |

## Seasons are data

Each season is one file in `src/shared/Seasons/` holding its dates, colors,
lighting, music id, weather, limited eggs, critters, mutation and quests.
`SeasonService` picks the active one by date. To add a season, copy
`Winter.luau`, change the values, and add it to the `ALL` list in
`Seasons/init.luau`. No other code changes.

In Studio, the season set in `STUDIO_PREVIEW_SEASON` (in `Seasons/init.luau`)
is shown so you can test a season before its start date. Live servers always
go by the dates.

## Rules the code follows

- The server owns every number that matters. The client only asks and shows.
- Every remote is rate limited and checks its inputs.
- Robux purchases are granted only in `ProcessReceipt`, once per receipt.

## Checks

- Format: `stylua src`
- Lint: `selene src`
- Build a place file: `rojo build -o CritterRanch.rbxl`

GitHub Actions runs these on every push.
