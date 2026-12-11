# Milestone 5: Shopping, inventory and equipment (technical plan)

Status: **approved 2026-12-11. Not started:** building begins once the four Milestone 4
verification tests pass and `checkpoint-living-maplewood` is tagged.

Goal: the phone's Shopping app sells professional equipment for every applicable Maplewood job, and
the Inventory app shows what you own and which gear each job uses. Each item gives its own benefit,
matched to how that job is played. A first purchase lands around 10–15 minutes in. Standard
equipment stays free for every job, so nothing has to be bought to play. Checkpoint:
`checkpoint-upgrades`.

Next: Milestone 5A, the Running Club and Fitness ([SOCIAL_ROADMAP.md](SOCIAL_ROADMAP.md)), then
Milestone 6, the Garage and the bicycle.

## Decisions (approved 2026-12-11)

| # | Decision | Approved |
|---|---|---|
| 1 | Phone app unlocks | Shopping L2, Inventory L2, Community L3 (added in 5A), Garage L5 (built in Milestone 6), Skills L10. Messages stays at L5. |
| 2 | Job coverage | Every applicable job, as in the catalog. Grocery Delivery has no item. |
| 3 | The bicycle | Part of the catalog and purchase system now. **Not for sale until Milestone 6**, when riding works. Shown in Shopping as "Coming with the Garage (level 5)". |
| 4 | Prices and levels | The catalog below: $3,200 in all. |
| 5 | How pro gear looks | Reuse the current models, changed in color, size and visible parts so the benefit shows (a wider deck, a wider head, a longer lance), under one fictional brand. No new models per item. |
| 6 | The Garage | For transportation the player owns (the bicycle, later motorcycles and cars). Job equipment lives in Inventory. Business fleets get their own screen later. |

## Catalog

| Item | Price | Level | Jobs | What it does |
|---|---:|---:|---|---|
| Pro Garden Gloves | $150 | 2 | Garden Cleanup, Grounds Gardening, Center Gardening | **Hand work:** weeding and planting (trowel steps) clear a wider patch, from 2.6/2.4 to 3.2/3.0. Raking and watering are unchanged. |
| Wide-Deck Mower | $250 | 3 | Lawn Mowing, Grounds Mowing | **Wider cut:** the mowed stripe is about a third wider (reach 1.9 to 2.5), at the same pace, so fewer rows. |
| Car Detailing Kit | $200 | 3 | Car Wash | **Better reach:** the sponge and cloth cover more per wipe (3.2 to 4.0), and the rinse sprays farther (3.6 to 4.6). |
| Multi-Dog Leash | $250 | 4 | Dog Walking, Group Dog Walk | **Faster walks, steadier dogs:** pace 8 to 9 (1–2 dogs), 9.5 (3 dogs) and 10 (4 dogs). The dogs stop to sniff half as often. |
| Cruiser Bicycle | $300 | 5 | Getting around | **Travel:** about 26 studs/s. On sale and ridden from Milestone 6. Off during dog walks, mowing and deliveries. |
| Pro Squeegee | $250 | 5 | Window Cleaning | **Faster panes:** pace 6 to 8 on a wider blade (2.4 to 3.0). |
| Pro Leaf Blower | $350 | 6 | Leaf Blowing | **Stronger air:** pace 10 to 13, and leaves are pushed from farther ahead (3.4 to 4.8). |
| Pro Vacuum | $400 | 7 | House Cleaning | **Wider head:** a wider strip (1.5 to 2.1) with a longer reach (2.6 to 3.4). Trash and dusting unchanged. |
| Pro Paintbrush | $450 | 8 | Fence Painting | **Smoother paint:** a wider stroke (1.4 to 1.8), laid faster (pace 2.6 to 3.4). |
| Pro Pressure Washer | $600 | 9 | Pressure Washing | **Turbo nozzle:** a wider jet (1.6 to 2.2), a longer lance (3.2 to 4.2), faster while held (pace 3.2 to 4.0). |
| **Total** | **$3,200** | | | |

- **First purchase:** the gloves take about 3 early jobs (Garden Cleanup $55, a grocery run $50,
  each with a 10% tip), around 10 minutes.
- **Unchanged:** pay, tips, player XP, skill XP, reputation stars and how fast beginners level.

## Dog walking speeds (approved)

| Dogs | Standard leash | Multi-Dog Leash |
|---|---:|---:|
| 1–2 | 8 | 9 |
| 3 | 8 | 9.5 |
| 4 | 8 | 10 |

- At 10, the slowest dog can catch up at about 14 (1.6 × 10 × 0.9), so the pack keeps up. Leg speed
  is checked in Studio for foot sliding.
- Sniff stops happen half as often with the leash.
- The walk's minimum time is scaled by 8 ÷ the leash speed, so owners can finish as soon as they're
  back.

## Equipment tiers

The catalog and save data are built for five tiers from the start. **Only Standard and Professional
are built in Maplewood.**

| Tier | Name | Hartwell colors | Requirements (future) |
|---|---|---|---|
| 1 | Standard | gray and black | free, always owned |
| 2 | Professional | orange and black | player level |
| 3 | Commercial | royal blue and black | level plus professional skill |
| 4 | Industrial | industrial green and black | plus a certification |
| 5 | Elite | metallic gold and matte black | plus business level |

Colors revised 2026-12-11. Every tier pairs its color with black. **Gold is reserved for Elite:** no
other tier, item, badge or trim uses gold.

- **Requirements are a list,** checked by one function: `level` now; `skill`, `certification` and
  `businessLevel` later. The Shopping card lists every requirement and which are met.
- **Slots:** each job tool belongs to a slot (Mower, Leash, Squeegee, ...). A slot can hold one item
  of each tier, and the player uses one per slot.

## Branding and looks

- **One fictional brand: Hartwell.** Every tool carries the Hartwell name and its tier's colors (the
  table above), so the tier can be read at a glance in every district later.
  - **Standard tools** keep their models. Only the band changes: gray and black with the Hartwell
    name.
  - **Professional tools** get:
    - an orange-and-black band and a small black "PRO" plate with orange lettering;
    - a visible change matching the benefit: a wider mower deck, a wider squeegee blade, a wider
      vacuum head, a longer lance, a bigger blower nozzle, a wider brush, a padded double leash,
      gloves on the hands.
- **How:** clone the current prop from `Config/Props`, then rescale or recolor its parts in the
  item's `look` table. No new meshes and no generation, so no extra cost on screen.
- Each look is shown to you in a screenshot before the phase is committed.

## How it works

- **Config (`Config/Items.luau`).** Each item has:
  - `id`, `name`, `brand`, `tier`, `slot` and `category` (`Equipment`, later `Vehicle`, `Clothing`,
    `Furniture`, `BusinessEquipment`);
  - `price` and `requires` (a list of requirements);
  - `jobs` and `tune` (per job step: `reach`, `ahead`, `pace`, `walkSpeed`, `sniffScale`);
  - `look`, `picture` and `description`;
  - `forSale` (the bicycle is `false` until Milestone 6).

  Standard items are entries too, with price 0 and owned by everyone, so a job always has a tool.
- **Save data.** `Inventory.Items` already exists (item id → owned). Added: `Inventory.Selected`
  (slot → item id). An empty `Selected` means "best owned", which is the default.
- **`InventoryService` (server, new).**
  - `owns`, `ownedList`, `selected(player, slot)`, `buy`, `select`.
  - `buy` checks, in order:
    - the item exists and is for sale;
    - it isn't already owned (no double purchase, even with two taps or two windows);
    - every requirement is met;
    - the cash, through `EconomyService.trySpend`, which logs it in the Bank app as
      "Bought Pro Squeegee".

    The check and the spend happen inside one `PlayerDataService.update`, so the purchase can't land
    twice.
  - Publishes owned and selected items as attributes, which other players' screens use to draw the
    right tool.
  - Remotes `BuyItem(itemId)` and `SelectItem(slot, itemId)`, rate limited. The client only sends
    ids.
- **Using the gear.** When a job starts, `JobService` asks `InventoryService` for the selected item
  in each slot the job uses. It applies that item's `tune`, and scales the server checks
  (`maxPerSecond`, `minSeconds`) by the same amount, so faster work is never refused. It's checked
  at the fastest walking speed planned for Fitness (21). The tuned values go to the player's screen
  with the job (`workInfo`). A purchase or a change of tool takes effect at the next job.
- **Reconnecting** loads `Inventory` with the rest of the save. Multiplayer: everything is per
  player and decided on the server.

## Phone apps

- **Shopping (L2).**
  - Every item is visible, even locked ones: picture, name, tier band, price, the jobs it helps and
    what it does.
  - States: Buy, "Reach level N", "Need $X more", Owned, and "Coming with the Garage" (the bicycle).
  - Buying asks once to confirm; then a toast, the cash sound, and the purchase in the Bank.
- **Inventory (L2).** Grouped by slot. Each slot shows the standard tool and any pro one, the one in
  use, and a switch to use the other. It's "best owned" by default, so a new purchase is used right
  away.
- **Garage (L5):** its app icon moves to level 5 now. The screen is built in Milestone 6.
- **Job card:** shows the gear in use, for example "Hartwell Pro Leash: walking at 10".
- **Phone screens:** one column of cards, 44-pixel tap targets, readable at the phone's smallest
  size.

## Phases

Each phase is tested in Studio, documented, saved, committed and pushed before the next.

| Phase | What | Checks |
|---|---|---|
| 5.1 | **Catalog and unlocks:** `Config/Items` (all tiers' fields, 10 pro items, standard entries, bicycle not for sale), `Config/Apps` (Shopping L2, Inventory L2, Garage L5), the save field. | Lune: items name real jobs and steps; tuned values beat the originals; leash speeds within the dogs' catch-up; first item ≤ 3 early payouts; every job has a free standard tool. |
| 5.2 | **Purchases:** `InventoryService`, remotes, Bank log, dev buttons (give item, clear items). | Buy every item; refusals (level, cash, owned, not for sale); a double tap buys once; rejoin keeps everything. |
| 5.3 | **Shopping and Inventory apps.** | Every state shows right, on a phone-sized screen. |
| 5.4 | **Job benefits:** tuning in `JobService`, the leash speed in `EquipmentService`, sniffing in `DogController`, step values in `WorkController`. | Time each job with and without its item; no server rejections; unaffected jobs, pay, XP and stars unchanged. |
| 5.5 | **Pro looks:** Hartwell band, PRO plate and each tool's visible change. | Screenshots to you; triangle count about the same as the standard tool. |
| 5.6 | **Full test and checkpoint:** all 14 jobs with and without gear, two players, rejoin in the published game. | `checkpoint-upgrades`. |

## Files

- **New:** `src/server/Services/InventoryService.luau`.
- **Changed:**
  - Config: `Items`, `Apps`, `DogWalks`, `Props`;
  - `Net`, `Data/Template`;
  - Services: `JobService`, `EquipmentService`, `DevService`;
  - Client: `PhoneController`, `WorkController`, `DogController`;
  - `tests/run.luau`;
  - docs.
- **Not touched:** pay, XP, skill XP, stars, customers, the world, lighting, the 6 pedestrians and
  3 vehicles.
