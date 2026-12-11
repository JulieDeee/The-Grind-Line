# Milestone 5: Shopping, inventory and equipment (technical plan)

Status: **approved 2026-12-11. Phase 5.1 (purchasing and inventory foundation) and Phase 5.2
(Shopping and Inventory apps) done 2026-12-11**; see the reports below. 5.2's published-game tests
are still open. Next: Phase 5.3, job benefits.
`checkpoint-living-maplewood` still waits for the four Milestone 4 verification tests.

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
| 5.3 | **Job benefits:** tuning in `JobService`, the leash speed in `EquipmentService`, sniffing in `DogController`, step values in `WorkController`. | Time each job with and without its item; no server rejections; unaffected jobs, pay, XP and stars unchanged. |
| 5.4 | **Pro looks:** Hartwell band, PRO plate and each tool's visible change. | Screenshots to you; triangle count about the same as the standard tool. |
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
