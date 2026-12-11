# Milestone 5: Shopping, inventory and equipment upgrades (technical plan)

Status: **plan only, waiting for approval.** Nothing below has been built.

Goal (roadmap): the phone's Shopping app sells the garden gloves, the better mower and the detail
kit. Each upgrade makes its job about 20% faster, and the Garage app shows what you own. A first
purchase lands around 10–15 minutes in, and you can feel the upgrade during the job. Checkpoint:
`checkpoint-upgrades`.

## What already exists

- **Saved data** has `Inventory.Items` (item id → owned), unused so far
  (`src/server/Data/Template.luau`). Old saves get new fields filled in automatically, so no
  migration step is needed.
- **Spending:** `EconomyService.trySpend(player, amount, reason)` checks the balance, takes the
  cash and writes a bank record.
- **Items:** `Config/Items.luau` lists 4 items:
  - Cruiser Bicycle: $300, level 3;
  - Pro Garden Gloves: $150, level 2, +20% Gardening;
  - Wide-Deck Mower: $250, level 3, +20% Lawn Mowing;
  - Detailing Kit: $200, level 4, +20% Car Wash.

  The roadmap calls these draft values.
- **Phone apps:** Shopping (unlocks at level 6) and Garage (level 8) are in `Config/Apps.luau` with
  no screens yet. Screens are added to `APP_SCREENS` in `PhoneController`, like the Bank screen.
- **Job speed:** each work step has `reach` (how wide the tool clears), `maxPerSecond` (the
  server's rate check) and the job's `minSeconds` (the earliest it can finish). The server already
  allows a per-job `minSeconds` override.
- **Shops:** Spoke & Pedal's counter has a `PurchasePoint` marked "BuyBike". It's unused, saved for
  the bicycle.

## Decisions needed from you before building

1. **When Shopping unlocks.** It unlocks at level 6 (445 XP, roughly 30+ minutes), but the gloves
   need only level 2, and the goal is a first purchase at 10–15 minutes. Proposal: Shopping at level
   2, Garage at level 3.
2. **Which jobs each upgrade helps.** Each item helps one job today. Proposal:
   - gloves: Garden Cleanup, Grounds Gardening and Center Gardening;
   - mower: Lawn Mowing and Grounds Mowing;
   - detail kit: Car Wash.
3. **The bicycle in this milestone.** Milestone 6 is buying it at the Bike Shop and riding it.
   Proposal: Shopping shows it as "Coming soon at Spoke & Pedal" and doesn't sell it until
   Milestone 6.
4. **Prices and levels:** keep the draft prices ($150, $250, $200) and levels (2, 3, 4)? Early jobs
   pay $45–$110 with tip, so the gloves take about 3 jobs.
5. **How it looks in the world.** Should owned gear show on the player? For example, gloves on the
   hands during gardening, and a wider, different-colored mower (a new realistic model, shown to you
   first). Or should the speed alone be the upgrade for now?

## Build steps

### 1. Config (shared)

- `Config/Items.luau`:
  - `forJob` becomes `forJobs: { string }`;
  - add `description`, `icon` (an image id) and `comingSoon` (the bicycle);
  - add a `Items.speedFor(owned, jobId)` helper that returns the multiplier (1.0, or 1.2).
- `Config/Apps.luau`: new unlock levels (decision 1).
- `tests/run.luau`, new tests:
  - every item has a price above 0, a level and real job ids;
  - the 20% bonus;
  - first purchase reachable: the cheapest item is affordable after about 3 early jobs;
  - the unlock level of Shopping is at most the lowest item level.

### 2. Server: `InventoryService` (new)

- `owns(player, itemId)` and `ownedList(player)`.
- `buy(player, itemId)`:
  - checks that the item exists, isn't coming soon and isn't owned yet, and the player's level;
  - then `EconomyService.trySpend(player, price, "Bought " .. name)`;
  - then sets `Inventory.Items[itemId] = true`.
  - Returns ok, or the reason it failed ("Not enough cash", "Reach level 3").
- Publishes the owned items as a player attribute (`Owned`, a comma list), so the phone redraws
  like it does for Cash.
- Remotes in `Net.luau`:
  - `BuyItem` (a function: itemId → ok, message), rate limited like the other functions;
  - the client sends only the item id, and the server decides everything.
- `DevService`: "Give item" and "Clear items" buttons for Studio testing. Reset also clears the
  inventory.

### 3. Server: faster jobs

When work starts (`JobService` at work start), work out `speed = Items.speedFor(owned, jobId)` and
store it on the job. Then:

- **Minimum time:** `job.minSeconds = def.minSeconds / speed` (the existing override).
- **Rate check:** the rate check in `clearSpots` uses `maxPerSecond * speed`.
- **Tool reach:** `reach * speed` for mower and trowel steps (wider cut), within the existing reach
  slack.
- **Client:** send `speed` in `workInfo(job)`. `WorkController` multiplies `reach` and `pace` by it.
- The mower's cut width and the job card's estimated time both show the gain, so it feels faster.
- Pay, XP, tips, skill XP and stars don't change: only the time.

### 4. Phone: Shopping app

- **Item cards:** each item's picture, name, price, which jobs it speeds up ("Garden Cleanup 20%
  faster"), and its state:
  - Buy;
  - "Reach level N";
  - "Need $X more";
  - Owned;
  - Coming soon.
- **Buying:** Buy asks once ("Buy Pro Garden Gloves for $150?"), then calls `BuyItem`. It shows a
  toast, plays the cash sound, and the Bank app shows the purchase.
- Uses the existing card, section and toast helpers. The text size follows the phone UI standard
  for reading on mobile.

### 5. Phone: Garage app

- **Owned items:** each with its picture, name and what it does.
- **Empty state:** "Nothing yet. Shopping has gear that makes jobs faster."
- **Job card:** shows "Gloves: 20% faster" when an owned item applies.

### 6. Testing

- **Lune tests:** the config, and the buy rules as plain functions (level, cash, owned, coming
  soon).
- **Studio playtests:**
  - buy each item;
  - check the cash and the bank record, and that it shows in the Garage;
  - a second buy is refused, too-low level and too little cash are refused;
  - time each upgraded job before and after: about 20% faster;
  - the server accepts the faster clearing with no rejected actions;
  - unaffected jobs aren't faster;
  - Quit and Cancel still work.
- **Saving:** items survive leaving and rejoining. Needs the published game or live data, like 4G.
- **Phone:** readable cards and a tappable Buy button on a phone-sized screen.

## Files

- **New:** `src/server/Services/InventoryService.luau`.
- **Changed:**
  - Config: `Items`, `Apps`;
  - `Net.luau`;
  - Services: `JobService` (speed at work start, rate check), `DevService`;
  - Client: `PhoneController` (2 screens, job card), `WorkController` (reach and pace);
  - `tests/run.luau`;
  - docs (roadmap, a gameplay note).
- **Not touched:** job pay, XP, skill XP, stars, customers, the world, lighting.
