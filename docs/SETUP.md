# Setting up Critter Ranch in Roblox Studio

This guide assumes you have never used Rojo before. It takes about 20 minutes
the first time. You only do steps 1 to 4 once.

## 1. Install the tools

You need three things on your computer: **Git**, **Rokit** (it installs the
other tools for you), and **Roblox Studio**.

1. **Git:** download from <https://git-scm.com/downloads> and install with the
   default options.
2. **Rokit:** follow the install steps at <https://github.com/rojo-rbx/rokit>
   (on Windows, download the installer from the Releases page and run it; on
   Mac, paste the one-line install command into Terminal). Close and reopen
   your terminal afterwards.
3. **Roblox Studio:** you already have it.

## 2. Get the code

Open a terminal (Windows: "Terminal" or "PowerShell"; Mac: "Terminal") and run:

```
git clone https://github.com/crzychris30/critter-ranch.git
cd critter-ranch
rokit install
```

`rokit install` downloads Rojo, Selene, StyLua and Wally at the versions the
project uses. If it asks to trust the tools, answer yes.

## 3. Install the Rojo plugin in Studio

In the terminal, still inside the `critter-ranch` folder, run:

```
rojo plugin install
```

Restart Studio. You should now see a **Rojo** button in the **Plugins** tab.

## 4. Make the place

1. In Studio, create a new **Baseplate** place.
2. **File > Publish to Roblox**, name it "Critter Ranch".
3. **Home > Game Settings > Security**: turn on
   **Enable Studio Access to API Services** (needed so saving works in Studio).
   Save.
4. **Game Settings > Places** (or on the Creator Dashboard): set
   **Max Players to 8**, because the map has 8 ranch plots.
5. Delete the default **Baseplate** part in Workspace if you like; the game
   builds its own plots.

## 5. Sync the code (every time you work)

1. In the terminal, inside the `critter-ranch` folder, run:

   ```
   rojo serve
   ```

   Leave this window open. It says it is listening on port 34872.
2. In Studio, click **Plugins > Rojo**, then **Connect**.
3. The scripts appear in ServerScriptService, ReplicatedStorage and
   StarterPlayerScripts. **Edit the code in the files, not in Studio**; Rojo
   copies your file changes into Studio within a second.
4. Press **Play**. You should see your ranch sign, falling snow (Winter
   preview), the coin bar at the top and buttons on the left.

To stop, click **Disconnect** in the Rojo panel and press Ctrl+C in the
terminal. Publish from Studio as usual when you want to update the live game.

## 6. Try the loop

1. Click **Eggs**, then **Hatch** on the Starter Egg. A critter appears in a pen.
2. Watch **Collect** count up and click it to bank coins.
3. Hatch a few more, then open **Critters**, pick two with **Breed**, and press
   **Breed the two selected critters**. Claim the baby when the timer ends.
4. Open **Ranch** to buy pens, feed critters (+50% for 30 minutes) and claim
   the daily reward.

Useful Output window messages start with `[CritterRanch]`, `[DataService]` or
`[SeasonService]`.

## 7. Monetization setup (before launch)

The shop shows "Not for sale yet" until real ids are filled in.

1. Go to <https://create.roblox.com/dashboard/creations>, open Critter Ranch,
   then **Monetization > Passes** and create each pass listed in
   `src/shared/Config/Products.luau` (2x Coins, Extra Pens, Lucky Hatcher,
   Long Nap, Auto Collect, VIP Ranch) with the prices shown there.
2. Under **Monetization > Developer Products**, create each product in the same
   file (Season Egg, 3 Season Eggs, Luck Boost, Coin Packs, Instant Breed,
   Double Offline).
3. Copy each id into `Products.luau` in place of the `0`.
4. Test purchases in Studio: Studio purchases are free test purchases.

## 8. Seasons

- In Studio, the season in `STUDIO_PREVIEW_SEASON` (file
  `src/shared/Seasons/init.luau`) is shown. It is set to Winter now.
- Live servers use each season's dates. Winter Festival runs Dec 19 to Jan 18.
- To show seasonal decorations, put a folder named `SeasonDecor` in
  **ServerStorage**, and inside it a folder named `Winter` with your snowmen,
  lights and trees. The game copies it into the world while Winter is active.
- To use real critter models instead of colored balls, put a folder
  `CritterModels` in ServerStorage with one Model per species, named with its
  asset key (for example `snowpuff_owl`). See [ASSETS.md](ASSETS.md).

## If something goes wrong

| Problem | Fix |
| --- | --- |
| `rojo` is "not recognized" | Close and reopen the terminal after installing Rokit, then run `rokit install` again in the project folder |
| Rojo plugin can't connect | Make sure `rojo serve` is still running and you clicked Connect in the same place |
| Output says "progress will NOT save" | Turn on Enable Studio Access to API Services (step 4.3) |
| Shop says "Not for sale yet" | Fill in the ids in `Products.luau` (step 7) |
