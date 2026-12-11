# Milestone 5: Shopping, inventory and equipment upgrades (technical plan)

Status: **plan only, waiting for approval of the catalog below.** Nothing has been built.

Goal: the phone's Shopping app sells equipment for every Maplewood job, and the Garage app shows
what you own. Each item gives its own benefit, matched to how that job is played, rather than a flat
20% off the time. A first purchase lands around 10–15 minutes in. The bicycle can be bought now,
and riding it comes in Milestone 6. Checkpoint: `checkpoint-upgrades`.

## The five decisions

| # | Decision | Status |
|---|---|---|
| 1 | Shopping unlock level | **Approved: level 2** (was 6). Garage proposed at level 2 too, so a first purchase can be seen right away (was 8). |
| 2 | Which jobs each item helps | **Direction approved:** every applicable Maplewood job. The mapping is in the catalog below, to confirm. |
| 3 | The bicycle | **Approved:** sold in Milestone 5, ridden in Milestone 6. Until then the Garage shows it as owned, "Ready to ride soon". |
| 4 | Prices and unlock levels | **To approve:** the catalog below. |
| 5 | How owned gear looks | **To approve:** proposed: each pro item has its own look in the player's hands (a new realistic model per item, shown to you before it goes in). Until a model is approved, the item uses the current tool with a color accent. |

## Proposed catalog

Prices are about 2–3 of that job's payouts at the level the item unlocks, so each item takes a few
jobs to earn. The item's level is at or just after its job's unlock level.

| Item | Price | Level | Jobs | What it does |
|---|---|---|---|---|
| Pro Garden Gloves | $150 | 2 | Garden Cleanup, Grounds Gardening, Center Gardening | **Hand work:** weeding and planting (trowel steps) clear a wider patch, from 2.6/2.4 to 3.2/3.0. Raking and watering are unchanged. |
| Wide-Deck Mower | $250 | 3 | Lawn Mowing, Grounds Mowing | **Wider cut:** the mowed stripe is about a third wider (reach 1.9 to 2.5), at the same walking pace, so fewer rows. |
| Car Detailing Kit | $200 | 3 | Car Wash | **Better reach:** the sponge and drying cloth cover more per wipe (3.2 to 4.0), and the rinse sprays farther (3.6 to 4.6), so less walking around the car. |
| Cruiser Bicycle | $300 | 3 | Getting around | **Travel:** about 26 studs a second (1.6 × walking) on the way to jobs, from Milestone 6. Off during dog walks, mowing and deliveries (carrying bags). |
| Multi-Dog Leash | $250 | 4 | Dog Walking, Group Dog Walk | **Faster walks, steadier dogs:** walking pace rises from 8 to 9 (1–2 dogs), 9.5 (3 dogs) and 10 (4 dogs). The dogs stop to sniff half as often. |
| Pro Squeegee | $250 | 5 | Window Cleaning | **Faster panes:** washing and squeegeeing clear faster while held (pace 6 to 8) on a wider blade (2.4 to 3.0). |
| Pro Leaf Blower | $350 | 6 | Leaf Blowing | **Stronger air:** leaves clear faster (pace 10 to 13) and are pushed from farther ahead (3.4 to 4.8), so less walking up to each pile. |
| Pro Vacuum | $400 | 7 | House Cleaning | **Wider head:** each pass cleans a wider strip (1.5 to 2.1) with a longer reach (2.6 to 3.4). Trash pickup and dusting are unchanged. |
| Pro Paintbrush | $450 | 8 | Fence Painting | **Smoother paint:** a wider stroke (1.4 to 1.8) that lays paint faster (pace 2.6 to 3.4). |
| Pro Pressure Washer | $600 | 9 | Pressure Washing | **Turbo nozzle:** a wider jet (1.6 to 2.2) with a longer lance (3.2 to 4.2), cleaning faster while held (pace 3.2 to 4.0). |

- **Not covered:** Grocery Delivery (bags in hand). It's helped later by Fitness, and the bike stays
  off while carrying bags.
- **First purchase:** the gloves need about 3 early jobs: Garden Cleanup pays $55 and a grocery run
  $50, each with a 10% tip. That's around 10 minutes, on target.
- **Unchanged:** pay, tips, XP, skill XP and stars, for every job. Only how the work feels changes.

## Dog walking speeds

**Now:** players walk at 16. While the leash is on, every dog walk, with 1 to 4 dogs, holds the
player to 8 (`DogWalks.WALK_SPEED`). That's a pace the dogs' walk animation keeps up with. A dog can
go up to 1.6× its walker's speed to catch up.

**Proposed with the Multi-Dog Leash:**

| Dogs | Now | With the leash |
|---|---|---|
| 1 | 8 | 9 |
| 2 | 8 | 9 |
| 3 | 8 | 9.5 |
| 4 | 8 | 10 |

- **The dogs keep up:** at 10, the slowest dog's catch-up speed is about 14, so they stay with you.
  Their legs speed up to match: a brisk walk, checked in Studio for foot sliding before it's
  finalized.
- **Without the leash:** speed stays 8 for any pack, as today.
- **Minimum time:** the walk's minimum time is set at speed 8. Leash owners' minimum is scaled by
  8 ÷ their speed, so they can finish as soon as they're back.

## How the benefits work (server-checked)

- **When work starts,** the server looks up which owned items apply to the job. It sets that job's
  values from the item's numbers:
  - each step's `reach`, `ahead` and `pace`;
  - the dog walk speed.
- **Server checks match:** the rate check (`maxPerSecond`) and the job's minimum time
  (`minSeconds`) are scaled by the same amount. A faster player is never refused or held back.
  `minSeconds` already has a per-job override.
- **Fitness proof:** limits are checked at the fastest walking speed planned for Fitness (21, see
  [SOCIAL_ROADMAP.md](SOCIAL_ROADMAP.md)).
- **The player's screen** gets the tuned values with the job (`workInfo`), so tools clear what the
  server expects. The client never sends a speed or reach. It only sends which item to buy, by id.
- **Owning only:** nothing is equipped or switched. Owning the item is enough.

## Build steps

1. **Config.**
   - `Config/Items.luau`: the 10 items, each with price, level, jobs, a picture, a description and
     a `tune` table per job step. The bicycle gets `ridesFrom = 6`.
   - `Config/Apps.luau`: Shopping and Garage at level 2.
   - Lune tests:
     - each item names real jobs and steps;
     - every tuned value is higher than the original;
     - the leash speeds stay within the dogs' catch-up speed;
     - the first item costs at most 3 early payouts;
     - Shopping unlocks no later than the cheapest item.
2. **`InventoryService` (server, new):**
   - `owns`, `ownedList` and `buy`. `buy` checks:
     - the item exists;
     - it isn't owned already;
     - the player's level;
     - their cash, through `EconomyService.trySpend`, which logs the purchase in the Bank app.
   - Saves to `Inventory.Items`, which already exists in the save.
   - Publishes an `Owned` attribute.
   - Adds a `BuyItem` remote, rate limited.
   - Adds Studio dev buttons: give item, clear items.
3. **Job tuning:**
   - `JobService` applies item tuning when work starts, and scales the server checks to match;
   - `EquipmentService` uses the leash speed;
   - `DogController` sniffs less with the leash;
   - `WorkController` reads the tuned step values.
4. **Shopping app:**
   - **Item cards:** picture, name, price, the jobs it helps and what it does.
   - **States:** Buy, "Reach level N", "Need $X more", Owned. The bicycle says "Ride it from
     Milestone 6".
   - **Buying:** confirm once, then a toast, the cash sound, and the purchase in the Bank.
5. **Garage app:**
   - **Owned items:** what each does.
   - **Empty state:** an empty-state message.
   - **Job card:** shows the item that's helping ("Multi-Dog Leash: walking at 10").
6. **Item looks** (decision 5): each pro item's model is generated or found, shown to you, then
   added.
7. **Testing:**
   - **Purchases:** buy every item. Refusals (level, cash, already owned) work.
   - **Job timing:** time each job with and without its item, and confirm no server rejections.
   - **No side effects:** unaffected jobs are unchanged, and pay, XP and stars are unchanged.
   - **Saving:** items survive rejoining, tested in the published game.
   - **Phone:** the Shopping and Garage apps on a phone-sized screen.

## Files

- **New:** `src/server/Services/InventoryService.luau`.
- **Changed:**
  - Config: `Items`, `Apps`, `DogWalks`;
  - `Net`;
  - Services: `JobService`, `EquipmentService`, `DevService`;
  - Client: `PhoneController`, `WorkController`, `DogController`;
  - `tests/run.luau`;
  - docs.
- **Not touched:** pay, XP, skill XP, stars, customers, the world, lighting, population.
