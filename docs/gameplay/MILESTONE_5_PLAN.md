# Milestone 5: Shopping, inventory and equipment (technical plan)

Status: **approved 2026-12-11. Phase 5.1 (purchasing and inventory foundation), Phase 5.2
(Shopping and Inventory apps) and Phase 5.3 (functional equipment upgrades) done 2026-12-11**; see
the reports below. Phase 5.4 (Hartwell appearance) approved as Studio complete. Phase 5.5 (final
testing) is **paused** while Milestone 5A goes ahead ([MILESTONE_5A_PLAN.md](MILESTONE_5A_PLAN.md)).
Its open tests are in [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md). Neither
`checkpoint-living-maplewood` nor `checkpoint-upgrades` is made until they pass.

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
| 1 | Phone app unlocks | Shopping L2, Inventory L2, Community L3 (icon from 5.1, screen in 5A), Garage L5 (screen in Milestone 6), Skills L10. Messages stays at L5. |
| 2 | Job coverage | Every applicable job, as in the catalog. Grocery Delivery has no item. |
| 3 | The bicycle | Part of the catalog and purchase system now. **Not for sale until Milestone 6**, when riding works. Shown in Shopping as "Coming with the Garage (level 5)". |
| 4 | Prices and levels | The catalog below: $3,200 in all. |
| 5 | How pro gear looks | Reuse the current models, changed in color, size and visible parts so the benefit shows (a wider deck, a wider head, a longer lance), under one fictional brand. No new models per item. |
| 6 | The Garage | For transportation the player owns (the bicycle, later motorcycles and cars). Job equipment lives in Inventory. Business fleets get their own screen later. |

## Catalog

| Item | Price | Level | Jobs | What it does |
|---|---:|---:|---|---|
| Pro Gardening Kit | $150 | 2 | Garden Cleanup, Grounds Gardening, Center Gardening | **The whole kit:** pro gloves, a wide trowel, a wide rake and a big watering can. All four steps cover a wider patch: weeding 2.6 to 3.4, raking 2.4 to 3.1, planting and watering 2.4 to 3.2. *Replaced the Pro Garden Gloves on 2026-12-11* (weeding and planting only, 5% faster); owners of the gloves own the kit. |
| Wide-Deck Mower | $250 | 3 | Lawn Mowing, Grounds Mowing | **Wider cut:** the mowed stripe is about a third wider (reach 1.9 to 2.5), at the same pace, so fewer rows. |
| Car Detailing Kit | $200 | 3 | Car Wash | **Better reach:** the sponge and cloth cover more per wipe (3.2 to 4.0), and the rinse sprays farther (3.6 to 4.6). |
| Multi-Dog Leash | $250 | 4 | Dog Walking, Group Dog Walk | **Faster walks, steadier dogs:** pace 8 to 9 (1–2 dogs), 9.5 (3 dogs) and 10 (4 dogs). The dogs stop to sniff half as often. |
| Cruiser Bicycle | $300 | 5 | Getting around | **Travel:** about 26 studs/s. On sale and ridden from Milestone 6. Off during dog walks, mowing and deliveries. |
| Pro Squeegee | $250 | 5 | Window Cleaning | **Faster panes:** pace 6 to 8 on a wider blade (2.4 to 3.0). |
| Pro Leaf Blower | $350 | 6 | Leaf Blowing | **Stronger air:** a wider stream (2.6 to 3.4) at pace 10 to 13. *Changed in 5.3:* was "pushed from farther ahead (3.4 to 4.8)", which measured no faster. |
| Pro Vacuum | $400 | 7 | House Cleaning, Home Cleaning | **Wider head:** a wider strip (1.5 to 2.1). Trash and dusting unchanged. *Changed in 5.3:* the longer wand (2.6 to 3.4) was dropped; it put the brush through the walls of small rooms. |
| Pro Paintbrush | $450 | 8 | Fence Painting | **Smoother paint:** a wider stroke (1.4 to 1.8), laid faster (pace 2.6 to 3.4). |
| Pro Pressure Washer | $600 | 9 | Pressure Washing | **Turbo nozzle:** a wider jet (1.6 to 2.2), a longer lance (3.2 to 4.2), faster while held (pace 3.2 to 4.0). |
| **Total** | **$3,200** | | | |

- **First purchase:** the gardening kit takes about 3 early jobs (Garden Cleanup $55, a grocery run $50,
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
      the gardening kit's gloves, wider trowel and rake, and bigger can.
- **How:** clone the current prop from `Config/Props`, then rescale or recolor its parts in the
  item's `look` table. No new meshes and no generation, so no extra cost on screen.
- Each look is shown to you in a screenshot before the phase is committed.
- **As built (5.4):** the tools' own textures were recolored rather than banded, so the whole
  painted body takes the tier color, and the Hartwell name sits on a black plate on the four big
  machines. See the Phase 5.4 report.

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
  - Buying asks once to confirm; then a "Purchase complete" card, the cash sound, and the purchase
    in the Bank.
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
Renumbered 2026-12-11: your Phase 5.1 covered the first two planned phases (catalog and
purchases).

| Phase | What | Checks |
|---|---|---|
| 5.1 ✅ | **Purchasing and inventory foundation:** `Config/Items` (all tiers' fields, 10 pro items, standard entries, bicycle not for sale), `Config/Apps` (Shopping and Inventory L2, Community L3, Messages and Garage L5, Skills L10), the save upgrade, `InventoryService`, remotes, Bank entries, dev buttons. | See the report below. |
| 5.2 ✅ | **Shopping and Inventory apps.** | See the report below; published-game tests open. |
| 5.3 ✅ | **Job benefits:** `Util/Gear` tuning used by `JobService`, the leash speed in `EquipmentService`, sniffing in `DogController`, step values in `WorkController`. | See the report below. |
| 5.4 ✅ | **Hartwell equipment appearance:** Standard gray and black, Pro orange and black, Hartwell plates and each pro tool's visible change. | See the report below. |
| 5.5 | **Full test and checkpoint:** all 14 jobs with and without gear, two players, rejoin in the published game. | `checkpoint-upgrades`. |

## Phase 5.1 report (2026-12-11)

**Built:**
- **Catalog** (`src/shared/Config/Items.luau`): the 10 approved items and 9 free Standard tools,
  one per job tool. Each item has id, name, description, brand, category, tier, slot, price,
  requirements (level now; skill, certification and business level ready), jobs, benefits, model,
  picture, and availability. Categories are ready for vehicles, clothing, accessories, furniture
  and business assets. The bicycle is listed, not for sale ("Coming with the Garage (level 5)").
- **Tiers:** all five Hartwell tiers with the approved colors; Standard and Professional active.
- **Purchases** (`InventoryService` and `Data/Inventory.luau`): the client sends only an item id.
  The server checks it exists, is for sale, isn't owned, the requirements and the cash, then takes
  the money, records the item, starts using it and writes the Bank entry, all in one save update.
  Refused purchases change nothing.
- **Choosing tools:** a new item is used straight away on every job it helps. Players can switch
  back to Standard or between owned items, for every job or one job; they can't choose items they
  don't own. Choices are saved.
- **Bank:** "Hartwell Pro Garden Gloves · Equipment Purchase · -$150", with the time, the category
  and the item id saved. Long names wrap onto two lines.
- **Phone:** the 10 apps at the approved levels. Apps without a screen yet (Shopping, Inventory,
  Community, Messages, Garage, Skills) show "Coming soon". On short touch screens the rows are a
  little shorter, so the third row clears the dock.
- **Studio dev actions:** `SetCash`, `GiveItem`, `ClearItems`; "Reset my data" also clears items.

**Save data (version 3 → 4):**

| Field | Before | Now |
|---|---|---|
| `Inventory.Items` | item id → `true` | item id → `{ boughtAt, price }` (free Standard tools aren't listed) |
| `Inventory.Equipped` | none | slot → item id, the tool used on every job |
| `Inventory.JobEquipped` | none | job id → slot → item id, a choice for one job |
| `Bank.Transactions[n]` | `{ amount, reason, time }` | adds `category` and `itemId` for purchases |

The upgrade step only touches `Inventory`. Old draft item ids (`GardenGloves`, `PushMower2`,
`DetailKit`, `Bicycle`) are renamed to the new ones and kept. Live saves had no items, since no
shop existed.

**Remotes:** `BuyItem(itemId)`, `SelectItem(itemId, jobId?)` and `GetInventory()` (all
RemoteFunctions, type-checked and rate limited), and `InventoryUpdate` (server to client).
Attributes `Equip_<slot>` show other players which pro tool someone uses (for Phase 5.4).

**Tests:**
- Lune: 114 passed, 0 failed (18 new):
  - the catalog, prices, levels and the $3,200 total;
  - tiers and colors (gold only for Elite);
  - a free tool for every job;
  - item values beat the standard ones;
  - leash speeds;
  - the first purchase's cost;
  - app levels;
  - requirements;
  - buying, refusals and the double tap;
  - cash never below zero;
  - choosing tools;
  - two players' inventories apart;
  - the save upgrade.

  stylua clean; selene 0 errors (1 old warning).
- Studio, through the real remotes:

  | Check | Result |
  |---|---|
  | Enough cash | Bought; $500 → $350. |
  | Not enough cash | Refused, "Need $50 more"; cash kept. |
  | Below the level | Refused, "Reach level 2"; cash kept. |
  | Already owned | Refused. |
  | Two buys at once | One bought, one refused; charged once. |
  | Bicycle | Refused as not for sale; cash kept. |
  | Bad requests | Refused, nothing changed: a number, a table, an unknown or 200-character id, a Standard item. |
  | Request spam | 12 rapid requests: 8 refused by the rate limit, the rest checked. |
  | Choosing tools | An unowned item refused, back to Standard, a choice for one job, a wrong or unknown job refused. |
  | Bank | Entries correct. |
  | Respawn | Items kept. |
  | Jobs | Garden Cleanup, Lawn Mowing and Fence Painting paid exactly as before ($50 + $5, $75 + $8, $200 + $20), with and without pro gear. |
  | Errors | None in the output. |

**Not testable in Studio:**
- Studio has no data store access here (mock store), so keeping items after rejoining and changing
  servers needs the published game. It uses the same save as cash and XP. Players can only buy once
  the Shopping screen exists, so this check is part of Phase 5.2: buy something in the published
  game, leave, rejoin, and check it's still owned and still chosen.
- A true two-player test needs Test › Clients and Servers (Milestone 4 test 2). By design, each
  player's items live only in their own save; the Lune test covers this.

**Known limits:**
- No Shopping or Inventory screens yet (5.2).
- Items don't change jobs yet (5.3).
- Pro tools look like the standard ones (5.4).
- The Bank keeps the last 25 entries, as before. The owned list keeps every purchase's time and
  price for good.

**Place:** saved as version 282.

## Phase 5.2 report (2026-12-11)

Design approved 2026-12-11 from the check-in screenshots in [docs/shopping](../shopping).

**Built:**
- **Shopping (L2)** (`src/client/Controllers/ShopApps.luau`):
  - Catalog: your cash and level, then tabs for Equipment, Vehicles, Clothing, Accessories and Home.
    Products show two to a row with the item's picture, the Hartwell tier badge and color band, the
    price and the level.
  - Each card's status is Available, ✓ Owned, 🔒 Reach level N, Need $X more, or Coming soon.
  - Locked items stay visible. Empty tabs say "Clothing is coming soon".
  - Product screen: big picture, "Hartwell · Professional", name, description, price, the level
    needed (✓ or 🔒), "Buy for $X" or why not, the jobs it's used on, and what it will do. A note
    says benefits arrive in an upcoming update.
  - Confirmation: price, balance and balance after, with Cancel and Confirm. Confirm shows
    "Buying…" and ignores repeat taps.
  - Purchase complete: ✓, the jobs it's now used on, "Your Bank shows the payment", and View
    Inventory / Done. Taps within 0.6 s of it appearing are ignored, so a double tap on Confirm
    doesn't close it.
  - The cash sound plays; the HUD, catalog, product and Inventory update straight away.
- **Inventory (L2):**
  - Owned items with picture, name, badge, "✓ In use on every job" / "In use on N of M jobs" / "Not
    in use", and the jobs.
  - A Standard | Pro switch for every job, and one per job when an item has more than one.
  - Empty state: "Your gear lives here" and a Browse Shopping button.
  - Standard tools aren't listed as owned; a footnote says the customer provides them free.
- **Pictures:** the shop draws the tool models themselves (`PropMeshes`), preloaded when the game
  starts. These are temporary until the pro looks in 5.4.
- **Robux purchases: partly built.** See "Robux purchases (partly built)" below.
- **Choosing Standard or Pro for every job** now also clears the one-job choices for that tool, so
  "every job" means every job.
- **Touch:** every button in both apps is at least 44 px (tabs 44, switches 44, Buy and sheet
  buttons 46, product cards 119 × 204). The phone's back button tap area went from 34 × 38 to
  44 × 44 after 5.2, centered on the same arrow, so it looks the same.

**Tests:**
- Lune: 122 passed, 0 failed (3 new): the shop's tabs and lists, a Robux item can't be bought with
  cash, and the every-job choice clearing the one-job ones. stylua clean; selene 0 errors (1 old
  warning).
- Studio playtest, through the real screens and remotes:

  | Check | Result |
  |---|---|
  | Level 1 | Shopping and Inventory locked "Lv 2"; tapping says "Shopping unlocks at Level 2". |
  | Locked items | "🔒 Reach level 5", "Reach level 6"; product screen shows the level needed. |
  | Not enough cash | "Need $50 more", "Need $100 more" at $100. |
  | Cancel | Cash $400 kept, nothing owned. |
  | Buy | $400 → $150; mower owned and in use on both jobs; Bank "Hartwell Wide-Deck Mower, Equipment Purchase, -$250"; all screens updated. |
  | Fast double and triple taps on Confirm | Charged once, one Bank entry. |
  | Already owned | "✓ Owned", "Manage in Inventory"; no Buy button. |
  | Bicycle | "Coming soon" on its card; the server refuses it even when asked directly; cash kept. |
  | Per-job switch | Grounds Mowing → Standard: "In use on 1 of 2 jobs". |
  | Choice kept | Center Gardening on Standard, the rest on Pro: still so after a respawn. |
  | Empty Inventory | Empty state; Browse Shopping opens the catalog. |
  | Scrolling | Catalog and Inventory scroll; pictures show on the first open. |
  | Other apps | The Grind Line, Bank, Maps and Contacts open and work. |
  | Errors | None in the output. |

**Still to test in the published game (you):**
1. Buy something, leave, rejoin: still owned, still in use, Bank entry there, cash right.
2. Switch a job to Standard, leave, rejoin: still Standard on that job.
3. Two players at once (or Test › Clients and Servers with 2 players): each buys a different item;
   each sees only their own in Inventory and Bank.
4. On a phone: tabs, cards, switches and the confirmation are easy to tap; the catalog scrolls.

**Known limits:**
- Items don't change jobs yet (5.3), and pro tools look like the standard ones (5.4). Pictures are
  the current models.
- The Garage, the bicycle, Running Club, Fitness, clothing and furniture purchases aren't part of
  5.2.

**Place:** saved as version 314.

## Phase 5.3 report (2026-12-11)

All nine pro tools now change how their jobs play. Standard tools are unchanged and free. Each job
reads the player's own saved choice (per-job Standard/Pro, then the item in use, then Standard)
once, when the call is accepted. The values are kept on that one job, so they can't reach another
player's job, and switching in Inventory takes effect from the next job.

**How it works:**
- **One tuning function:** `Util/Gear.tune(job, items)` turns the job's steps plus the pro item into
  that job's tool values: reach, ahead, pace, the server's rate limit and burst, the minimum-time
  scale, and leash speeds. The server works it out (`JobService.begin`) and checks every cleared
  spot against it. The client gets a copy only to draw the work (`Gear.read` refuses bad values and
  falls back to the standard tool).
- **Server checks (`JobService.clearSpots`):**
  - Each spot must be within the job's own reach + ahead + 6 studs, on the same floor.
  - It must be within the job's own rate limit (`maxPerSecond`, burst 12 × scale).
  - The job can't finish before its own minimum time.
- **Dog walks:** `EquipmentService.setLeash` sets the walk speed by the number of dogs, and the
  `SniffScale` attribute halves sniff stops (`DogController`).
- **Toast:** "🧰 Using your Hartwell …" when a job starts with pro gear.

**What stays the same:**
- Pay, tips, player XP, skill XP and stars: they don't read equipment (Lune test).
- Job difficulty: spots, thresholds and customers are the same with or without gear.
- Pro gear is never required: every job finished with Standard tools in the runs below.
- The bicycle stays not for sale.
- Starter jobs (Floor Sweeping, Grounds Cleanup, deliveries) use no pro gear, even when the player
  owns the Pro Vacuum and Pro Leaf Blower (Lune test and Studio check).
- Work-area reservations are untouched: gear only changes the tool values.

### Each tool: coverage, reach and anti-cheat changes

Coverage is the width cleared on each pass (2 × reach). Reach is how far from the player the tool
works (reach + ahead). The server's distance check is reach + ahead + 6.

| Tool | Step | Coverage (Std → Pro) | Reach (Std → Pro) | Pace | Rate limit / burst | Minimum time |
|---|---|---|---|---|---|---|
| Pro Gardening Kit | Weed | 5.2 → 6.8 | 2.6 → 3.4 | — | 6 → 10.3 / 12 → 20.5 | ×0.75: 30 → 22.5 s; Grounds 60 → 45; Center 100 → 75 |
| | Rake | 4.8 → 6.2 | 5.2 → 5.9 | — | 8 → 13.4 / 12 → 20.0 | |
| | Plant | 4.8 → 6.4 | 2.4 → 3.2 | — | 4 → 7.1 / 12 → 21.3 | |
| | Water | 4.8 → 6.4 | 4.0 → 4.8 | — | 6 → 10.7 / 12 → 21.3 | |
| Wide-Deck Mower | Grass | 3.8 → 5.0 | 4.7 → 5.3 | — | 25 → 43.3 / 12 → 20.8 | ×0.76: 30 → 22.8 s; Grounds 70 → 53.2 |
| Car Detailing Kit | Mud | 6.4 → 8.0 | 4.0 → 4.8 | — | 6 → 9.4 / 12 → 18.75 | ×0.78: 35 → 27.4 s |
| | Rinse | 7.2 → 9.2 | 5.8 → 6.8 | — | 12 → 19.6 / 12 → 19.6 | |
| | Polish | 6.4 → 8.0 | 4.0 → 4.8 | — | 8 → 12.5 / 12 → 18.75 | |
| Multi-Dog Leash | Walk | — | — | walk 8 → 9 (1–2 dogs), 9.5 (3), 10 (4); sniff ×0.5 | — | ×0.89 (1–2 dogs), ×0.84 (3), ×0.80 (4) |
| Pro Squeegee | Wash, squeegee | 4.8 → 6.0 | 5.4 → 6.0 | 6 → 8 | 9 → 12 / 12 → 16 | ×0.75: 45 → 33.75 s |
| Pro Leaf Blower | Blow | 5.2 → 6.8 | 6.0 → 6.8 | 10 → 13 | 14 → 18.2 / 12 → 15.6 | ×0.76: 15 → 11.5 s (each place's own minimum scales the same) |
| Pro Vacuum | Vacuum | 3.0 → 4.2 | 4.1 → 4.7 | — | 12 → 23.5 / 12 → 23.5 | ×0.71: 30 → 21.4 s; Home 45 → 32.1 |
| Pro Paintbrush | Paint | 2.8 → 3.6 | 2.5 → 2.9 | 2.6 → 3.4 | 6 → 7.85 / 12 → 15.7 | ×0.76: 40 → 30.6 s |
| Pro Pressure Washer | Wash | 3.2 → 4.4 | 4.8 → 6.4 | 3.2 → 4.0 | 8 → 10 / 12 → 15 | ×0.73: 45 → 32.7 s |

**How the limits are set:**
- **Rate limit:** paced tools ×(pace ratio); others ×(reach ratio)², because a wider tool clears that
  much more area per stride.
- **Burst:** scaled the same way. The Wide-Deck Mower had 4–8 spots refused on sharp turns with the
  old fixed burst of 12; after this change it was 0–4, the same as Standard.
- **Minimum time:** ×1 / the tool's biggest gain. Walks: ×8 / walk speed.
- **Tests:** a pro limit is never more than twice the standard one, and never below what the pro
  tool can really do (Lune tests).

### Measured in Studio

A test bot played each job as a player would, at the same customer with each tool, alternating
Standard and Pro (L10, off duty). It walks to the nearest unfinished spot, or mows in straight
passes a swath apart, and moves on as soon as the job allows (the 85% mark). Times run from starting
work to the job ending. They vary from run to run with the bot's path, so pairs were repeated.

| Tool | Job (customer) | Standard runs (s) | Pro runs (s) | Std avg | Pro avg | Faster |
|---|---|---|---|---:|---:|---:|
| Wide-Deck Mower | Lawn Mowing (Brooks), passes | 103.8, 106.4, 108.2 | 72.3, 82.6 | 106.1 | 77.5 | **27%** |
| | same, spot to spot | 119.3, 121.7 | 75.4, 67.7 | 120.5 | 71.6 | 41% |
| Pro Leaf Blower | Leaf Blowing (Henderson) | 49.7, 54.5 | 35.1, 39.8 | 52.1 | 37.5 | **28%** |
| Car Detailing Kit | Car Wash (Kim) | 35.1, 35.2 | 27.6, 27.4 | 35.2 | 27.5 | **22%** (both end at their minimum time; the bot's scrubbing took 17.5 and 21.9 s) |
| Pro Paintbrush | Fence Painting (Brooks) | 40.0, 40.5 | 30.7, 30.7 | 40.3 | 30.7 | **24%** (work alone 28.7 → 24.9 s, 13%) |
| Pro Pressure Washer | Pressure Washing (Brooks) | 59.6, 63.7, 63.3, 53.9 | 63.0, 42.5, 51.1, 48.1, 47.5 | 60.1 | 50.4 | **16%** |
| Pro Squeegee | Window Cleaning (Henderson) | 65.0, 68.6 | 54.7, 57.7 | 66.8 | 56.2 | **16%** |
| Multi-Dog Leash | Dog Walking (Rivera), 1 dog | 186.0, 185.1 | 148.6, 165.7 | 185.6 | 157.2 | **15%** |
| | Group Dog Walk (Davis), first stage | 87.1 | 76.3 | | | 12% |
| Pro Vacuum | Home Cleaning (Alvarez), big home | 68.0 | 42.7 | | | **37%** (vacuum step 36.3 → 25.7 s) |
| | Apartment Cleaning (Reed) | 10 runs, median 72.8, avg 80.7 | 65.8, 79.7, 70.1 | 80.7 | 71.9 | 11% (median 4%) |
| Pro Gardening Kit | Garden Cleanup (Brooks) | 41.2, 50.5, 45.8, 45.6 | 38.6, 34.5, 38.4, 36.0 | 45.8 | 36.9 | **19%** |
| | Garden Cleanup (Kim), work itself | 29.8, 27.8 | 23.0, 22.3 | 28.8 | 22.7 | **21%** |
| | Garden Cleanup (Nguyen), work itself | 26.0, 26.4 | 20.4, 20.2 | 26.2 | 20.3 | **23%** |
| | Grounds Gardening (Collins) | 92.1 | 76.8 | | | 17% |

**Same-route check (vacuum):** while the bot cleaned the apartment, the client also worked out
when a Pro head on exactly the same path would have reached 85%:
- Standard runs: 41.3 → 39.4 s, 25.8 → 24.8 s and 59.1 → 47.2 s with the Pro head (12% on
  average). That's a lower bound, because a Pro player can also take fewer passes.
- On a Pro run, the replay said 40.9 s and the game said 41.2 s, so the check matches the game.

**Other checks in Studio:**
- **Leash:** Humanoid speed 9, 9.5 and 10 as dogs joined; `SniffScale` 0.5; back to 16 after the
  walk.
- **Refused spots:** pro runs had 0–4 per job, the same as Standard (0–2), all from the bot's instant
  turns. None stopped a job.
- **The job picks up the gear:** each JobUpdate named the item in use; the toast showed. Standard
  runs named none.
- **Errors:** none in the output.

**Not measured:** Grounds Mowing and Center Gardening. The bot ran past its 5-minute limit on those
big areas (Pro was faster while it ran), so they're left to the Phase 5.5 full test.

### Changes from the approved catalog (approved 2026-12-11)

1. **Pro Leaf Blower:** the approved pace 13 with air from farther ahead (4.8) measured 0–7% faster.
   A player walking a yard never blows 10 leaves a second, so the pace never mattered, and air
   landing farther ahead made nearby leaves harder. **Now:** a wider stream (2.6 → 3.4) at pace 13,
   which measured 28% faster.
2. **Pro Vacuum:** the longer wand (2.6 → 3.4 ahead) put the brush through the walls of small
   rooms; the bot couldn't reach some spots and timed out twice. **Now:** only the wider head
   (1.5 → 2.1).
3. **Pro Gardening Kit replaces the Pro Garden Gloves.** The gloves helped only weeding and
   planting and measured 5% faster (1% on the grounds).
   - **The kit:** pro gloves, a wide trowel, a wide rake and a big watering can, so all four steps
     cover more (table above).
   - **Price and unlock:** the same, $150 at Level 2.
   - **Measured:** the work itself is 19–23% faster at three houses and 17% on the grounds. That's
     the time the last flower is watered, not the shorter minimum.
   - **Saves (version 4 → 5, `Migrations` step 4):** anyone who owns the gloves owns the kit, with
     the same purchase time and price. Wherever the gloves were in use, on every job or one job,
     the kit is. A Standard choice for a garden job stays Standard (Lune test).
   - **Bank:** old entries keep their wording ("Hartwell Pro Garden Gloves").

**Still modest:** the Pro Vacuum in the small apartment (4–12%). Furniture, not the head, sets the
pace there. In the big homes it's 37% faster.

### Tests

- **Lune: 131 passed, 0 failed**, with 9 new tests for Phase 5.3 (the last two for the kit):
  - Standard leaves every job unchanged;
  - each pro tool improves every job it's sold for;
  - the server limits grow with the tool, but never more than twice;
  - a pro tool only helps its own jobs, and the bicycle isn't for sale;
  - the leash speeds;
  - `Gear.read` refuses bad values;
  - pay and XP don't depend on gear;
  - the gloves become the kit in saves, keeping purchases and choices;
  - the kit helps all four gardening steps.
- **Lint:** selene 0 errors (1 old warning); stylua clean.
- **Not tested here, needs the published game or 2 players:** two players on jobs at once, each with
  different gear. Each job keeps its own copy, so this is expected to be fine; it goes with 5.2's
  open test 3.

**Place:** saved as version 322; with the Pro Gardening Kit, version 324.

## Phase 5.4 report (2026-12-11): Hartwell Equipment Appearance

Every tool now shows its tier. Standard tools are gray and black, Professional tools orange and
black, all under the Hartwell name. Screenshots are in `docs/equipment/`: 1–6 are the previews you
were sent, 7–13 are taken in play.

### How the looks are made

- **The same meshes, recolored.** Each tool keeps its realistic mesh. Only its texture changes:
  - The original texture is recolored by `tools/textures/make-hartwell.luau`. Painted areas take
    the tier color at their own brightness, so shading, wear and print survive. Black plastic,
    rubber and metal keep their look.
  - Each texture is cut to 512 × 512 for phones; the originals are 1024.
  - This gives 29 looks (`Config/Hartwell`): Standard and Pro for 14 tools, plus the Standard
    broom.
  - Studio's texture generator failed on every tool, so this recolor replaced it. The source
    PNGs come from Studio's download cache, and the tool's header says how to rerun it.
- **Hartwell plates.** A small black plate reads "HARTWELL" (Standard) or "HARTWELL PRO" (with
  PRO in orange) on the four big machines:
  - the back of the mower's grass bag;
  - the back of the vacuum;
  - the side of the blower;
  - the front of the pressure washer machine.
  Hand tools are too small for readable text, so their color carries the brand.
- **Reused models only.** Nothing new is for sale, no price changed, and there are no Commercial,
  Industrial or Elite looks. The bicycle is untouched (Milestone 6).

### What makes each Pro tool look different

Each Pro difference matches what the tool does better (Phase 5.3):

| Pro item | Visible change | Matches |
|---|---|---|
| Wide-Deck Mower | 30% wider mower | wider cut |
| Pro Leaf Blower | big orange flat nozzle with a black lip; a wider, faster air stream | wider air stream, faster pace |
| Pro Vacuum | wide black floor head with an orange strip, same wand | wider cleaning head |
| Pro Pressure Washer | 30% longer lance (the jet leaves its tip) | longer reach |
| Pro Squeegee kit | 25% wider squeegee blade and washer | wider strokes |
| Pro Paintbrush | 30% wider brush | wider strokes |
| Car Detailing Kit | bigger sponge, cloth and hose nozzle | more coverage per pass |
| Pro Gardening Kit | wider trowel and rake, bigger can, and orange work gloves with black cuffs | all four gardening steps |
| Multi-Dog Leash | padded black handle with an orange band, and an orange leash cord (Standard: black) | more dogs, faster walk |

The Standard pressure washer machine and the Pro one share a shape. The Pro lance is the
difference there.

### Seen by other players

- **Tools:** the server builds each tool on the player's character, so everyone nearby sees that
  player's tier. Its model carries a `Tier` attribute.
- **Leash cord:** each player's own game draws every dog's leash, colored by that `Tier`.
- **Shown during:** the gear is shown only while a job uses it. A Pro look follows the player's
  per-job choice in Inventory, the same choice that changes how the job works.

### Shopping and Inventory pictures

- Each item's picture is now its own tier's look.
- A kit shows all its tools in a row, each turned to its good side:
  - Gardening: trowel, rake and can;
  - Car care: sponge, cloth and nozzle;
  - Windows: squeegee and washer;
  - Pressure washer: gun and machine.
- The Pro cards show the "HARTWELL PRO" badge (13).

### Checked in Studio (play mode)

| Check | Result |
|---|---|
| Studio scripts match disk | All 7 changed scripts identical (checksums). |
| Pro mower in hand | Orange, 30% wider, plate on the bag (7). |
| Pro Gardening Kit | Orange trowel and gloves (8). The gloves were fuzzy at first, so they now use smooth coated plastic and slimmer cuffs. |
| Pro blower, vacuum and pressure washer | Nozzle, floor head and long lance in place; the jet leaves the lance tip (9–11). |
| Pro squeegee, paintbrush and car kit | Built from their Pro looks (checked by texture id). |
| Multi-Dog Leash | Padded handle and band; the cord is orange at width 0.1 (12). The Standard leash has the plain handle. |
| Standard tools | Gray looks, Standard plate on the mower. |
| Shopping | Pro tiles show the orange tools and the kit rows (13). |
| Errors | None from the new code. |

### Phone performance

- **Same shapes:** the meshes are the existing ones, so the triangle count is unchanged.
- **Small extras:**
  - at most 2 extra parts on any tool (plate, nozzle, floor head);
  - 4 for the gloves.
  These pieces don't collide, aren't touchable and cast no shadow.
- **Textures:** each look is one 512 × 512 texture, half the original size. A texture only loads
  when that look is on screen or in a shop picture.

### Tests

- **Lune: 132 passed, 0 failed**, with a new test for 5.4:
  - every look is named after its tool and tier;
  - every item's model and pictures use its own tier's look;
  - every Pro tool has a look, and each Pro look except the washer machine has a visible change.
- **Lint:** selene 0 errors (the same 1 old warning); stylua clean.

### Still open for Phase 5.5

These are kept from 5.2 and 5.3 and joined by the ones 5.4 adds:

1. **Multiplayer:** two players on jobs with different tiers, each seeing the other's tools,
   gloves and leash color correctly; two players buying different items.
2. **Mobile:** on a phone, the frame rate with Pro tools in hand, texture memory with Shopping
   open (all 29 pictures), plates readable at a short distance, tabs and switches easy to tap.
3. **Persistence:** buy, switch a job to Standard, leave and rejoin. The item must still be owned,
   with the same choice and the same look in hand. The gloves-to-kit save change must also hold
   in the published game.
4. **Large-job performance:** Grounds Mowing and Center Gardening, with and without gear (not
   measured in 5.3), and the frame rate with a Pro tool on the big lawns.

**Place:** saved as version 332.

## Robux purchases (partly built)

You plan to sell some Shopping items for Robux only; which ones isn't decided yet. Status:
**partly built. No Robux item can be bought yet.**

**Built in 5.2:**
- **Catalog:** an item can be marked `currency = "Robux"` in `Config/Items`, with its price in
  Robux.
- **Shopping:** such an item shows "R$ N" in place of a cash price (`Items.priceText`).
- **Server:** `BuyItem` refuses Robux items as not for sale, so they can never be bought with cash
  (`Data/Inventory.canBuy`, covered by a Lune test).

**Still to build, once you choose what to sell:**
- **Roblox products:** a developer product or game pass for each item, created on the Creator
  Dashboard. Its id goes in the item's entry.
- **Buying:** the Buy button opens Roblox's own purchase prompt (`MarketplaceService`) in place of
  the cash confirmation.
- **Fulfillment:** the server's `ProcessReceipt` handler grants the item to the save. It must grant
  it exactly once per receipt, even if the player leaves or the server closes mid-purchase, and
  only confirm the receipt after the save is written. Game passes are checked with
  `UserOwnsGamePassAsync` when the player joins.
- **Records:** what a Robux purchase shows in the Bank and Inventory (no cash leaves the Bank).
- **Rules:** paid random items aren't planned. If any are added, they must show their odds and
  respect `PolicyService`.
- **Tests:** a purchase in the published game, a rejoin, and a server shutdown during a purchase.

## Files

- **New:** `src/server/Services/InventoryService.luau`, `src/server/Data/Inventory.luau` (5.1);
  `src/client/Controllers/ShopApps.luau`, `docs/shopping/` screenshots (5.2).
- **New in 5.3:** `src/shared/Util/Gear.luau`.
- **New in 5.4:** `src/shared/Config/Hartwell.luau` (looks, plates, gloves, tiers),
  `tools/textures/make-hartwell.luau` and `png-decode.luau` (the recolor), `docs/equipment/`
  screenshots.
- **Changed in 5.4:**
  - `Config/Props` (a prop for each look);
  - `Config/Items` (each item's model and kit pictures);
  - `EquipmentService` (tier looks, plates, Pro add-ons, gloves, leash handle);
  - `JobService` (passes the gear to the tools; the washer machine's look);
  - `DogController` (leash cord color by tier);
  - `ShopApps` (tier pictures, kit rows);
  - `tests/run.luau`.
- **Changed in 5.3:** `Config/Items` (Pro Leaf Blower and Pro Vacuum values; the Pro Gardening
  Kit), `Data/Migrations` (save version 5: gloves to kit), `Util/Grid` (burst
  parameter), `JobService`, `EquipmentService`, `CallService` and `DevService` (ring a chosen
  customer, for testing), `WorkController`, `DogController`, `HudController` (the gear toast),
  `ShopApps` ("What it does"), `tests/run.luau`.
- **Changed in 5.2:** `Config/Items` (shop tabs, price text, Robux field), `Config/Props` (tool
  models sent to players for the pictures), `Data/Inventory` (Robux refusal, every-job choice),
  `PhoneController` (opens the two apps), `tests/run.luau`.
- **Changed in 5.1:**
  - Config: `Items`, `Apps`, `DogWalks`, `Props`;
  - `Net`, `Data/Template`;
  - Services: `JobService`, `EquipmentService`, `DevService`;
  - Client: `PhoneController`, `WorkController`, `DogController`;
  - `tests/run.luau`;
  - docs.
- **Not touched:** pay, XP, skill XP, stars, customers, the world, lighting, the 6 pedestrians and
  3 vehicles.
