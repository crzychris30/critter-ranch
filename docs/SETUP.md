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

5. Open **Quests** to see today's three quests. Finished ones have a
   **Claim** button.
6. In the **Eggs** tab, **Odds** shows the exact chances for every egg.
   Roblox requires odds to be shown for anything bought with Robux.

7. Open **Ranches** to visit or like other players' ranches and see the
   top 10 leaderboards. To test with two players in Studio, use
   **Test > Clients and Servers**, pick 2 players, and press **Start**.
   Leaderboards fill in within 5 minutes and need API access turned on.

### Studio test buttons

When you press Play in Studio, a grey **DEV (Studio)** column appears on the
right. These buttons do nothing on the live game.

| Button | What it does |
| --- | --- |
| coins | +1,000,000 coins |
| tokens | +500 season tokens |
| breed | finishes all breeding timers |
| quests | completes today's quests |
| offline | pays what 3 hours offline would pay |
| tutorial | restarts the new-player tutorial |
| wipe | removes all your critters |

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

## 9. Adding icons and sounds (no code needed)

### Step by step: the Snowpuff Owl icon

1. Download `snowpuff_owl_icon_v002.png` from Drive (Critters > Transparent
   Icons). It is the trimmed 512x512 version of v001.
2. In Studio, open **View > Asset Manager**, click **Import** (the
   up-arrow button), and pick the file. Wait for it to finish moderation.
3. In the Asset Manager, open **Images**, right-click the new image and choose
   **Copy Asset ID**.
4. In `src/shared/Config/Icons.luau`, replace the Snowpuff Owl comment line
   with `snowpuff_owl = "rbxassetid://PASTE_THE_NUMBER",` and save. Rojo
   syncs it.
5. Press Play, use the DEV **tokens** button, and buy Snowpuff Owl in the
   season shop. The icon shows in the pop-up and in the Critters list.

### Any other icon or sound


- **Icons:** upload a picture named like `snowpuff_owl_icon_v001.png` in
  Studio (**View > Asset Manager > Import**), right-click it, choose
  **Copy Asset ID**, and add a line to `src/shared/Config/Icons.luau`:
  `snowpuff_owl = "rbxassetid://123456789",`. The icon then shows in the egg
  shop and the hatch pop-up. Egg icons use the egg's key, such as `frost_egg`.
- **Sounds:** paste a sound id into `src/shared/Config/Sounds.luau` next to
  the event it belongs to (Hatch, Collect, QuestDone and so on). Use only
  sounds you own or that are free to use.

## If something goes wrong

| Problem | Fix |
| --- | --- |
| `rojo` is "not recognized" | Close and reopen the terminal after installing Rokit, then run `rokit install` again in the project folder |
| Rojo plugin can't connect | Make sure `rojo serve` is still running and you clicked Connect in the same place |
| Output says "progress will NOT save" | Turn on Enable Studio Access to API Services (step 4.3) |
| Shop says "Not for sale yet" | Fill in the ids in `Products.luau` (step 7) |

## 10. Importing a critter model

1. In Studio, **File > Import 3D** (or Home > Import 3D) and pick, for example,
   `snowpuff_owl_model_v001.fbx`. Keep the default options and click Import.
2. The model lands in Workspace. Rename it to its asset key (`snowpuff_owl`).
3. Create a folder named **CritterModels** in **ServerStorage** and drag the
   model into it.
4. Press Play. Every Snowpuff Owl in a pen now uses the model; the game scales
   it to about 3.5 studs tall automatically.
