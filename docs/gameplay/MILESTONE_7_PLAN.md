# Milestone 7: Lifestyle, apartments and clothing (development plan)

Status: **approved** (draft 2, 2026-12-12), with your additions below.
- **Phase 7.1 (foundation and pacing):** approved as development complete.
- **Phase 7.2 (Home):** complete. All 36 pieces are made and on sale (2026-12-12); the catalog is
  in [HOME_CATALOG.md](HOME_CATALOG.md).
- **Phase 7.3 (Threads and the Wardrobe):** complete and approved (2026-12-12). The samples
  were approved; all 15 pieces are made and on sale, the Maplewood Professional Cap is made (given
  from Phase 7.5), and "Hide my hair under hats" is in the Wardrobe
  ([CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)).
- **Phase 7.4 (Messages):** complete and approved (2026-12-12): the app at level 5 with
  thank-yous, introductions, shop news and community messages (Phase 7.4 report and approval
  below).
- **Phase 7.5 (Level 10, Maplewood Professional):** built and tested in Studio (2026-12-12),
  **for your review**: the milestone card, the Skills app, the free cap, the achievement and
  Mr. Collins's message (Phase 7.5 report below).
- Phase 7.6 (closeout) not started; it waits for your review of 7.5. Milestone 7A, Westbridge and
  levels 11 to 15 are roadmap only.

The roadmap row ([MAPLEWOOD_ROADMAP.md](../world/MAPLEWOOD_ROADMAP.md), row 7):
- the apartment's empty furniture spots can be bought and filled;
- clothing at Threads;
- a reward about every 10 minutes, with Messages (level 5) given something to do.

**Success measure:** a fresh player sees something new they own or unlocked about every 10
minutes.

**Tag:** `checkpoint-lifestyle`, once its tests pass.

Milestone 6 is approved as development complete (2026-12-12). Its open checks (two players, the
published game, phones) carry on alongside this ([MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md)).

## Ground rules (yours, 2026-12-12)

- **Optional:** lifestyle purchases never restrict career progression.
  - No job, level, app, event or tool needs a piece of furniture or clothing.
  - A player who buys none of it reaches every career unlock at the same time as one who buys all
    of it. A Lune test checks this (Phase 7.1).
- **Permanent:** furniture and clothing are yours for good once bought.
  - They don't wear out, get used up, cost upkeep or disappear.
  - Putting a piece away keeps it.
- **Affordable from level 2:** the first pieces cost less than one job pays.
- **Your avatar stays yours:**
  - clothing is worn over your own avatar;
  - your face, skin, body, hair and anything you didn't choose to change stay as they are;
  - "My own avatar" takes all of it off in one tap.
- **Cosmetic:** nothing raises pay, XP, skill XP, speed, stars or career progress (decision 6).

## Approved decisions (2026-12-12)

1. **Home: option A.**
   - Your own furniture on your own screen, in the shared studio.
   - Layouts are saved by home, so ownership and layouts carry into private properties later.
2. **Clothing: option A.**
   - Original game clothing and 3D accessories.
   - Your avatar's identity is kept.
3. **Furniture: option A.** Fixed spots, with interchangeable styles.
4. **Prices: option A.** Configurable draft prices until the economy plan balances them.
5. **Messages:**
   - All four kinds: thank-yous, new customers, shop news, community events.
   - Job offers stay on Grind Line.
6. **Cosmetic only.** Furniture and clothing give no gameplay, money, XP or career bonus.
7. **Robux:**
   - No paid products in Milestone 7.
   - The `currency` field keeps the door open.
8. **The Home app:**
   - Level 2, with My home, Decorations and Properties.
   - The Wardrobe stays in Inventory.
9. **Level 10:**
   - The Skills app, with your real work history.
   - The Maplewood Professional career summary.
   - A Community Center message.
   - A free commemorative cap.
   - Skill levels stay in Milestone 9.
10. **All six phases**, in order, each tested, documented, saved and committed, then reviewed by you.

**Your additions:**
- **Furniture:**
  - Three collections that work together, Modern Comfort, Urban Living and Natural Retreat. You can
    mix pieces from any of them.
  - The studio's layout stays as it is.
  - Furniture on your screen never gets in anyone else's way, and never affects shared movement,
    jobs or the server's collisions.
  - A clear path into private homes later.
- **Clothing:**
  - A manageable first catalog.
  - The designs come to you for approval before the collection is made
    ([CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)).
  - You can always go back to your own avatar.
- **Level 10:**
  - Maplewood Professional should feel like finishing the first chapter of a career.
  - Mr. Collins mentions future opportunities in Westbridge, without presenting anything that
    isn't playable yet as if it were.
- **Documented only, not built in Milestone 7:**
  - Milestone 7A (bicycle cargo and multi-stop deliveries);
  - the Westbridge Commercial District at level 11.

  Both are in the roadmap.

## What's already in place

| Piece | Where | State |
|---|---|---|
| Your studio | `Workspace.Map.Apartment.StudioUnit` (unit 1A) | Furnished with a rug, kitchenette, plant, desk, bed and dresser. Two spots marked on the floor for later: `TVSlot` and `SofaSlot`. **Every player shares this one studio and spawns in it** (AUDIT.md). |
| Upstairs and next door | 1B, 2B (furnished), 2A (Mr. Davis) | Job sites (house cleaning). Not homes for players. |
| Threads | `Workspace.MainStreet.Clothing` | A finished storefront with a counter purchase point (`ShopId = Clothing`, `Purpose = Checkout`). |
| Shopping | `ShopApps`, `Config/Items` | Tabs for Clothing, Accessories and Home already exist and say "Coming soon". |
| Buying and owning | `InventoryService.buy`, `Data/Inventory` | One server purchase: level, cash and "already owned" checks, payment, ownership and the Bank entry in one save update. |
| Level-up card and badges | `Util/Unlocks`, `UnlockController` | Announces anything on sale at its level. |
| Messages | `Config/Apps` | Level 5, "Coming soon". |
| Skills | `Config/Skills`, `Config/Apps` | Every finished job saves skill experience and a work record per skill. No skill levels yet. Level 10, "Coming soon". |

## The approach

**1. The Home app (level 2, Phase 7.2).** Your place on the phone:
- **My home:** the studio's spots, each showing what's in it, what you own for it and what's on
  sale. Swap a piece, put it away or take it out again.
- **Decorations:** prints for the walls and small pieces for the desk.
- **Properties:** your studio now; later homes are listed here when they exist.
- A link to Shopping's Home tab, and "Directions home".

Inventory gains a **Wardrobe** tab for clothing (Phase 7.3). The Garage keeps vehicles.

**2. Your home on your screen, saved by home.**
- Furniture you buy appears in the studio on your own screen.
- Each piece is built only on your device, with no collision, touch or raycast hits
  (`CanCollide`, `CanTouch` and `CanQuery` off). So it never blocks another player, a job's tools
  or the server's movement checks.
- Two players in the studio see different furniture and walk through each other's.
- What you own and where it stands is saved by home (`Homes.Layouts.Studio1A`). A later private
  home reads the same layout (`HomeLayout.carry`):
  - pieces move to the spot with the same name, decorations to a free place of their kind;
  - anything that doesn't fit stays owned, in storage.

**3. Private homes with friends: a later milestone.**
- A private copy of your home needs the server to build each player's home. With StreamingEnabled
  off, every copy is sent to every device, a memory cost on phones to measure first.
- The Properties tab and the saved layouts are ready for it.

**4. Furniture in fixed spots, in three collections.**

The studio has 10 spots and 3 decoration places, measured in Studio (Phase 7.1). Every collection
has one piece for each spot, at the same price, so you can mix freely.

| Collection | Look |
|---|---|
| **Modern Comfort** | Soft fabrics in warm grey and cream, rounded shapes, light oak legs. |
| **Urban Living** | Charcoal and black metal, cognac leather, walnut and concrete: a city loft. |
| **Natural Retreat** | Natural wood, rattan and linen in sage and sand, with plants. |

**5. Clothing that keeps your avatar** ([CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)):
- 3D accessories add to your look and replace nothing;
- shirts and jackets replace only your shirt, only while worn;
- the server dresses you, so everyone sees it.

**6. Messages that can grow.**
- Each message has a kind, a sender, the text and an optional button (open an app, or
  directions).
- Milestone 7 sends thank-yous, new customers, shop news and community events.
- Career, business and property kinds are reserved, switched off until their milestones.
- Only fixed texts written by the game. Job offers are never messages.

**7. Level 10: the end of Maplewood's first career chapter.**
- **The Skills app opens** with your real history from every job: experience, jobs finished,
  average quality, perfect jobs. It says skill levels come later.
- **The Maplewood Professional summary:** jobs done, money earned, stars, your best skill.
- **A message from Mr. Collins** at the Community Center:
  - he thanks you for your work around Maplewood;
  - he says businesses in Westbridge, the next district over, have started asking about people
    like you.

  It's worded as news, not as something to go and do now. Nothing in Westbridge is playable until
  its milestone.
- **The commemorative Maplewood Professional cap**, given, never sold.

Pay, XP and job rules don't change.

**8. A reward about every 10 minutes, checked by a test** (`Util/Pacing`, Phase 7.1, results
below).

## Catalog (draft values, configurable: `Config/Lifestyle`)

**Home: each piece comes in all three collections, at the same price.**

| Spot | Level | Draft price |
|---|---|---|
| Floor lamp | 3 | $60 |
| Coffee table | 3 | $80 |
| Side table and lamp | 4 | $70 |
| Armchair | 4 | $120 |
| Sofa (the `SofaSlot` marker) | 5 | $200 |
| Bookshelf | 6 | $150 |
| TV and stand (the `TVSlot` marker) | 7 | $300 |
| Dining table for two | 8 | $180 |
| Bed (replaces the studio's bed) | 9 | $250 |
| Area rug (replaces the studio's rug) | 10 | $120 |

**Decorations, level 2: each collection has a wall print ($40) and a desk piece ($25).**

| Collection | Wall print | Desk piece |
|---|---|---|
| Modern Comfort | Soft Abstract Print | Ceramic Vase Set |
| Urban Living | City Skyline Print | Industrial Table Clock |
| Natural Retreat | Botanical Print | Potted Fern |

What things cost:
- One collection's ten spots: **$1,530**; with its two decorations, **$1,595**.
- All 36 pieces: **$4,785**. All six decorations: $195.
- Mixing costs the same as buying one collection.

The whole catalog, with sizes: [HOME_CATALOG.md](HOME_CATALOG.md).

**Changes from draft 2's table:**
- the potted plant became Natural Retreat's fern;
- the framed prints became one print per collection;
- the wall clock is now Urban Living's table clock.

**Threads (approved 2026-12-12):** 15 pieces to buy for **$1,125**, plus the free Maplewood
Professional Cap at level 10. This includes three pairs of running shoes, cosmetic only. The
catalog, how each piece is worn and Roblox's limits are in
[CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md).

## Phases

| Phase | What | State |
|---|---|---|
| 7.1 | **Foundation and pacing:** the catalog, the studio's spots, saved homes and messages, `Util/Pacing` and its tests. | ✅ Approved as development complete (2026-12-12) |
| 7.2 | **Home:**<br>• The furniture and decoration models for the three collections: realistic, Studio's generator, in proportion with the studio.<br>• Your home on your screen, each piece in its spot as soon as it's bought (no collision, touch or query).<br>• The Home app: My home, Decorations, Properties.<br>• Shopping's Home tab.<br>• The level-up card, with one line per level for its new pieces. | ✅ Complete (2026-12-12): the samples approved, all 36 pieces made, tested and on sale |
| 7.3 | **Threads and the wardrobe:**<br>• Three samples first for your approval (cap, jacket, runners), then the approved designs.<br>• The Clothing and Accessories tabs.<br>• Inventory's Wardrobe, including "My own avatar".<br>• Everyone sees what you wear.<br>• Checked on R15 sizes and R6. | ✅ Complete (2026-12-12), **for your review**: the samples approved, all 15 pieces and the cap made, the hair switch added |
| 7.4 | **Messages:**<br>• The app (level 5): conversations by sender, portraits, badges, buttons.<br>• The four kinds.<br>• Saved across rejoining. | ✅ Complete and approved (2026-12-12) |
| 7.5 | **Level 10:**<br>• The Skills app.<br>• The Maplewood Professional summary.<br>• Mr. Collins's message.<br>• The cap. | ✅ Approved (2026-12-12) |
| 7.6 | **Testing and closeout:**<br>• Lune and Studio tests.<br>• A fresh save played for real for 30 minutes.<br>• Two players.<br>• A phone check.<br>• The checklist and the docs. | ✅ Approved as development complete (2026-12-12). Two players, the published game, a real phone and real pacing wait for you ([PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md)). |

## Phase 7.1 report (2026-12-12)

### What was built

None of this is visible to players. Nothing is on sale, listed, announced or shown.

| File | What |
|---|---|
| `src/shared/Config/Lifestyle.luau` (new) | **The studio (`Studio1A`):** its 10 spots and 3 decoration places, with what's kept (bed, desk, dresser, plant, kitchenette) and kept clear (spawn pad, front door).<br>**The catalog:** the three collections (36 pieces: 10 spots and 2 decorations each), 9 proposed Threads pieces and the given cap.<br>**Every entry:** `available = false`, `listed = false`, no `jobs`, one line of `benefits` text, `currency = "Cash"`.<br>**The Home app** is entered as a planned app for the pacing model only. |
| `src/shared/Config/Messages.luau` (new) | **Kinds:** Thanks, NewCustomer, ShopNews, Community on; Career, Business, Property reserved and off. There's no job-offer kind.<br>**Shop senders**, with Mr. Collins for the Community Center.<br>**Two buttons:** OpenApp, Directions.<br>**Limits:** 100 saved messages, 400 characters each. |
| `src/shared/Util/HomeLayout.luau` (new) | Place, swap, put away, clean a saved layout, and carry a layout into another home. Only owned pieces, the right spot or decoration kind, one place per piece. |
| `src/shared/Util/Inbox.luau` (new) | Add (refuses unknown and switched-off kinds and unknown buttons), unread counts, by sender, mark read, conversation order, clean a saved list. Ids are never reused. |
| `src/shared/Util/Pacing.luau` (new) | The pacing model (below). |
| `src/server/Data/Template.luau` | New save fields `Homes = { Current = "Studio1A", Layouts = {} }` and `Messages = { List = {}, NextId = 1 }`. New fields only: ProfileStore's Reconcile adds them to existing saves, with no migration. |
| `tests/run.luau` | 9 new tests (182 → 191). |

### The studio's spots (measured in Studio)

All positions are in studs from the centre of the studio floor (`StudioUnit.Floor`), so nothing in
the map was edited.
- The room inside the baseboard caps runs x −26.65 to −0.6, z −16.65 to 16.65. The walls' faces
  are at x −27 (side wall) and −0.25 (party wall), and z ±17.
- Each spot was checked in Studio with an overlap query, from the floor to 6 studs up:
  - 7 are clear of walls, trim, windows, the door and furniture;
  - the coffee table stands on the rug;
  - the bed and rug spots are the existing bed and rug they replace.
- Two spots were first set too close to the walls and were moved off the baseboard caps: the
  bookshelf (against the side wall) and the TV (against the party wall).
- Decoration places:
  - the front wall between the window and the door (x −9), which is solid wall;
  - over the bed (x −22, above the headboard);
  - the free left end of the desk top (3.6 studs up; the laptop sits on the right).
- The two markers already in the map, `TVSlot` and `SofaSlot`, are the TV and sofa spots.

### The pacing model

`Util/Pacing` follows a fresh player job by job using the real pay, XP and `estimatedSeconds` of
every job.
- Each job's customer is picked evenly from the job types open at the player's level.
- Each job adds time between jobs: the next call, answering, getting there and the reward card.
- No tips, Running Club or Pro-tool speed (pay and XP never depend on tools).
- It counts as "something new":
  - everything the level-up card would announce once Milestone 7 is in: the Home, Messages and
    Skills apps, jobs, the Running Club, tools, the bike and lifestyle pieces;
  - every purchase;
  - the given cap.

It's a model, not a playtest. Phase 7.6 plays a fresh save for real for 30 minutes.

**Three buyers, 60 s between jobs:**

| Buyer | Level 10 at | Longest wait for something new (to level 10) | Lifestyle pieces bought by 100 min | Last tool bought |
|---|---|---|---|---|
| Buys no lifestyle pieces | 81:27 | 8:15 (from 73:12) | 0 | 86:57 |
| Balanced: tools first, then at most one piece a job while half the next tool is kept | 81:27 | 7:43 (from 60:10) | 13 | 97:57 |
| Lifestyle first: every piece before any tool | 81:27 | 7:47 (from 47:13) | 22 | 4 of the 10 still unbought at 100 min (leaf blower, vacuum, paintbrush, pressure washer) |

With 90 s between jobs (a slower player), level 10 comes at 97:57 and the longest wait is 9:13 to
9:17.

**The balanced buyer, 60 s between jobs (purchases only):**

| Time | What |
|---|---|
| 4:05 | Level 2 |
| 6:18 | Pro Gardening Kit |
| 13:07 | Ceramic Vase Set (first lifestyle piece) |
| 15:25 | Level 4, Car Detailing Kit |
| 20:14 / 22:38 | Baseball Cap, Sunglasses |
| 25:03 | Level 5, Wide-Deck Mower |
| 32:18 | Soft Abstract Print |
| 34:43 | Level 6, Multi-Dog Leash |
| 39:43 / 42:13 | Botanical Print, Pro Squeegee |
| 47:13 | Level 7, Hi-Vis Work Vest |
| 49:48 / 52:24 | Floor lamp, Cruiser Bicycle |
| 60:10 / 67:53 | Pro Leaf Blower, coffee table |
| 70:27 | Level 9, Canvas Backpack |
| 73:12 / 78:42 | Pro Vacuum, Hartwell Work Shirt |
| 81:27 | Level 10, the Maplewood Professional Cap (given), side table |

**What the numbers say:**
- **The success measure holds:** no wait over 10 minutes up to level 10, at 60 or 90 s between
  jobs.
- The game today already nearly meets it through level-ups and tools (8:15). Lifestyle pieces
  mainly fill the stretches between level-ups and give level 10 its own moment.
- **Career progress never changes:** every level comes at the same moment and after the same jobs
  for all three buyers.
- A player who spends everything on decorating first buys their last Pro tools later (or not by
  100 minutes). In the model that costs them nothing in levels, because tools never change pay or
  XP. Real play differs: see "Simulated and actual progression" below.
- Draft prices are cheap enough that a balanced buyer still owns every tool by 100 minutes.

### Simulated and actual progression (added 2026-12-12, at your request)

The figures above are **simulated progression**, not measured play. The model gives every job its
fixed `estimatedSeconds`, whatever tools the player owns. In **actual gameplay**, professional tools
and the bike don't change pay or XP, but they do shorten jobs, so the same session fits more jobs:

| What | Measured in earlier phases |
|---|---|
| Pro Gardening Kit | the garden work 19–23% faster at houses, 17% on the grounds |
| Pro tools in general | from 0–7% (Pro Leaf Blower) to 37% (big homes) faster on their jobs |
| Cruiser Bicycle | trips 38% quicker than a new player walking, 18% at top Fitness |

So in real play:
- "Every level at the same moment" holds only in the model. A player who buys tools first finishes
  tool jobs sooner and reaches each level somewhat earlier than one who decorates first.
- The decorating-first player still never loses money, XP or access: only some time per tool job.
- The 10-minute measure was met with every job at its full, Standard-tool length, so faster real
  jobs only shorten the waits.

Phase 7.6 plays a fresh save for real for 30 minutes to measure actual progression.

### Tests (Lune, 191 passed)

1. **Optional, cosmetic, for keeps, nothing shown:**
   - every lifestyle entry is unique, not in the shop's catalog, not on sale, not listed;
   - no `jobs`, one benefit line, cash only;
   - no tool, job or event requires one;
   - Shopping's Home, Clothing and Accessories tabs are still empty, and there's no Home app yet.
2. **Collections and draft prices:**
   - three collections, each with a piece for every spot at the same price, plus a wall and a desk
     decoration;
   - levels 2 to 10;
   - level 2 pieces cost less than one job pays;
   - every piece is cheaper than the Pro tool at its level.
3. **Threads designs:**
   - all proposed;
   - flat art replaces only the shirt, 3D pieces are worn on top;
   - at most 10 sold, and one given cap at level 10.
4. **The studio's spots:** inside the room; clear of the spawn pad, the front door, the kept
   furniture and each other; both map markers kept; decoration places in the room.
5. **Home layout:**
   - place, wrong spot, not owned, not furniture, no such place;
   - swap, a decoration on its kind of place, one place per piece, put away;
   - carry into a smaller private home (what doesn't fit stays owned);
   - clean a bad save.
6. **Messages:**
   - exactly the four kinds on, careers and business off, no job-offer kind;
   - Mr. Collins as the Community Center's sender;
   - buttons checked, unread counts, by sender, mark read;
   - the 100-message cap, the text limit, a bad save cleaned, ids not reused.
7. **Pacing: something new about every 10 minutes:**
   - longest wait at most 10 minutes at 60 and 90 s between jobs;
   - level 10 in 70 to 100 minutes;
   - something of your own within 15 minutes;
   - the cap given at level 10.
8. **Pacing: lifestyle never changes career progress:**
   - every level at the same moment, after the same jobs, for all three buyers;
   - a balanced buyer owns every tool by 100 minutes.
9. **Saved for new players:** the two template fields, and the first home exists.

### Checks

- `stylua --check src tests`: clean.
- `selene`: 0 errors, 1 old warning (`Apartment.luau:319`).
- **Rojo:** Studio and disk match for all 123 scripts served (aggregate 1314402129). The package's
  own `ProfileStoreTest` isn't served, as before.
- **Studio (Luau):** all six changed modules load. A message was added, a sofa was placed, and the
  template has `Homes` and `Messages`.
- **Studio (play):**
  - server ready, save loaded (the mock ProfileStore), the player spawns on the studio's pad;
  - no script errors;
  - nothing from Milestone 7 among the unlocks.

  The only console lines are old ones: the ProfileStore "won't save in Studio" notice and a sound
  asset id that isn't a sound.
- No temporary assets: the Studio checks were read-only queries and module copies, which were
  deleted.

### Open for you

1. **Review Phase 7.1.**
2. **Approve or change the clothing designs** ([CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)) before
   Phase 7.3 makes samples.
3. **Draft prices** are in `Config/Lifestyle` (one table per spot, decoration and clothing piece)
   for the economy plan.

## Phase 7.2 report (2026-12-12)

**What you asked for:** the three collections' looks; mix and match; previews before buying; free
switching; restore the original furniture; kept for good, saved by home; no bonuses or upkeep; no
effect on anyone else. The Home app at level 2, with My Home, Decorations and Properties, all
through the existing purchase system and the Bank. One sample piece per style before the rest.

**The gate:** the whole system is built and tested, but only the three sample sofas are made. The
other 33 pieces (furniture and decorations) are listed in the Home app as **Coming soon** and are
not on sale until you approve the samples. Then each one is generated, added to `Config/Props`
and switched on in `Lifestyle.MADE`, with no other code changes.

### The three samples (screenshots in the report)

| Collection | Sample | Look | Note |
|---|---|---|---|
| Modern Comfort | Sofa | cream fabric, rounded cushions, light wood legs | as asked |
| Urban Living | Sofa | leather with tufted back, slim black metal legs | **The leather reads lighter and warmer (orange-tan) than true cognac** in all three tries. A script can't tint a generated texture without blanking it. Say if you'd like more tries. |
| Natural Retreat | Sofa | dusty sage fabric, natural wood frame, woven-look cushions | the first try was too bright a green; regenerated muted |

All three are Studio's AI-generated meshes. **Your feedback (2026-12-12): they look very good but
need to be bigger.** They were generated at about 3.5 studs a metre (7.4 studs long, 3 high), smaller
than the studio's own furniture, which is about 5 studs a metre (the desk top 3.6 high, the bed 13.2
long). All three are now **1.4 times larger: about 10.4 studs long and 4.2 high**. The Sofa spot grew
to 5.2 × 10.6 studs to fit, with the same centre. It was checked clear of the walls, trim and kept
furniture in Studio, and the Lune spot tests still pass. Rechecked in play: the sofa stands at full
size, in proportion with the bed, the dresser and an avatar.

**The scale for the other 33 pieces:** the same, about 5 studs a metre, so every piece matches the
studio's own furniture and the sofas.

### What was built

- **Catalog:** a lifestyle piece joins `Config/Items` once its model is made (`Lifestyle.MADE`).
  Shopping's Home tab lists the made pieces with their collection tag; the product page says
  "Your home", "For your home only: no effect on jobs", "Preview in your home" and "Arrange in Home".
- **Buying:** the same server-checked `BuyItem` as tools: level, price, cash, a Bank line. A
  cosmetic piece never becomes a tool: no tool slot, no job choice, no `Equip_` attribute. A new piece
  goes straight into its spot, in the same save update.
- **`HomeService` (server):** the layout per home, cleaned on join (only owned pieces, in places
  that fit them). `HomeAction`: Place, Clear (put away) and Restore; the server checks the place,
  the piece and ownership. Rate-limited. It creates no parts.
- **`HomeController` (each player's screen):** builds the home from the shared props in a local
  folder: anchored, with collision, touch and query off. A piece faces its spot's way, shrinks to
  fit if needed and stands on the floor; wall decorations go against the wall and desk pieces on
  the desk. A piece that replaces the bed or rug hides the original on that screen only, and the
  floor markers hide while something stands on them. Other players never see or bump into it, and
  the server's world is unchanged.
- **Previews:** any made piece shows in its place for a minute, outlined in gold, on your screen
  only. The saved layout doesn't change. If you're home the phone closes so you can look.
- **The Home app (level 2):**
  - **My home:** the residence card (Your studio · Maplewood Apts 1A · Current residence, "You're
    home" or Directions home), a floor plan (the studio's own furniture in grey, the door in gold,
    every spot tappable, brown when furnished), the ten spots with what's in each, and Restore
    original (tap twice).
  - **A spot's page:** the original or "Empty", then each collection's piece with its state:
    **✓ In your home**, **Owned** (in storage), a **price** (available, or how much more you need),
    **🔒 Level N**, or **Coming soon**. Buttons: Place here, Put away, Preview, Buy.
  - **Decorations:** the same for the front wall, over the bed and the desk.
  - **Properties:** the studio (current residence, its spots and places) and a "More homes" card,
    ready for private homes later.
- **Level-up card:** a new "For your home" section names each piece in full ("Urban Living Sofa")
  and its Open button opens the Home app.
- **No bonuses, no upkeep:** furniture has no jobs or benefits, no wear and no cost after buying.

### Tests (Lune, 195 passed)

The 7.1 tests now expect the made pieces on sale (and only those), the Home app at level 2, and
pacing that counts each piece once. Four new tests:
1. Furniture bought like any item: paid, kept, never a tool; the three sofas cost the same.
2. Place, refuse when not owned or in the wrong spot, switch, put away.
3. Level-up entries: their own section, the full name, the Home app.
4. Drawn on each screen only (no collision, touch or query; no server parts), placed on purchase,
   no tool slot, service order, every made piece has its prop.

### Checks

- `stylua --check src tests`: clean. `selene`: 0 errors, 1 old warning (`Apartment.luau:319`).
- **Rojo:** Studio matches disk for all 126 scripts. Place saved (version 384).
- **Studio (play), at level 5 with $1,000:**
  - Bought the Urban Living sofa: $200 charged, in the Sofa spot against the back wall, facing
    into the room, bottom on the floor. Collision, touch and query off. The marker hidden.
  - Bought the Natural Retreat sofa: it replaced the Urban one, which stayed owned.
  - Refused: an unowned sofa, a sofa in the TV spot, an unknown action.
  - Switched, put away (marker back), restored the original; both sofas still owned.
  - Previewed the Modern Comfort sofa: outlined, then gone after a minute; the server's layout
    unchanged.
  - The server's world has no furniture parts.
  - The Home app's tabs, floor plan, Sofa page, Shopping's Home tab and product page, and the
    level-up card's "For your home" section all show as described.
  - No script errors. Only the old console lines.
- Fixed during the checks: the floor plan had no height (an aspect constraint can't size inside
  an automatically sized card), and the decoration markers were too small and clipped at the wall.
- No temporary assets left in the place.

### Open for you

1. **Approve the three samples at their new size** (or ask for changes, e.g. more Urban Living
   tries for a darker cognac). Then the other 33 pieces are made the same way, at the same scale.
2. **Review Phase 7.2.**
3. **Two players and a phone** (Parts B and D): each sees only their own furniture; the Home app is
   easy to tap on a phone.

## Phase 7.2 completion (2026-12-12)

**Your decision (2026-12-12):** the three sofas approved at their new size, the collection looks
updated (above and in [HOME_CATALOG.md](HOME_CATALOG.md)), and the other 33 pieces made. The
prices, levels and all the Phase 7.2 behaviour are unchanged.

### The 33 pieces

- Made with Studio's AI generator in the approved style for each collection, at the studio's
  scale (about 5 studs a metre).
- Each was looked at on a test stage and again in the studio.
- **Regenerated when wrong**, 11 times in all:
  - a TV with no screen;
  - a square bed with no headboard;
  - a squat floor lamp;
  - a bright green armchair;
  - a low bookcase;
  - two dining sets with three or four chairs (the name says "for two");
  - three flat pieces (two rugs and a print) that came out broken;
  - a print with a dark blotch in the art.
- **How the trickier pieces were made:**
  - **The TV:** generated as a whole, it never had a screen. Each TV set is now the collection's
    own console with the same flat-screen standing on it, 6.1 studs high in all, under the 6.2
    clear at the TV wall.
  - **Rugs:** a flat rug always came out broken. The Urban Living and Natural Retreat rugs were
    generated standing up, like a tapestry, and laid face up.
  - **Proportions:** the generator keeps its own proportions. Where a piece came out too short
    or long for real furniture, it was stretched one way only, at most about 1.4 times. Most
    pieces are within 1.2. The worst case is the Urban Living bed, made longer.
- **Three spots grew**, each measured clear first:
  - armchair 5.2 square, its centre 0.5 toward the room;
  - side table 2.6 square;
  - floor lamp 2.4 square.
  The armchair stays 2.2 studs from the open front door. The beds are 8.2 wide, clear of the
  baseboard cap that the 8.7 spot touches.

### Loading only what's needed (new)

Before this, every made piece was copied to every player's screen when they joined (the shared
`PropMeshes` folder). With 36 pieces that would load the whole catalog on every phone.

- **Furniture is kept on the server** (`ServerStorage.HomePieceMeshes`, built once the world is
  ready, so it never delays the map).
- **Each screen asks for the pieces it needs:**
  - the pieces in that player's home;
  - a preview;
  - the product pictures they scroll to.
- **Delivery:** the server copies them into that player's own `PlayerGui.HomePieces`. Only that
  player receives it, and it is never drawn.
- **Giving back:** the screen keeps the pieces in its home plus the 8 it used most recently, and
  gives back the rest.
- **Server checks:** only furniture on sale is sent; at most 12 per request and 32 per player;
  requests are rate-limited (busy means "ask again", not "no").
- **Pictures load when they scroll into view.** Shopping's Home tab drew all 36 pictures while
  scrolling, but this screen never held more than 10 pieces.
- **Late pieces:** a piece the home is waiting for redraws the home when it arrives.

**Found and fixed while testing:**
- Buying all 36 in a burst filled the server's cap before the screen gave older pieces back,
  and the rate limiter dropped some give-backs. Now:
  - the screen checks what it really holds;
  - give-backs have their own limit;
  - a refused piece makes room and asks again.
- A busy server reply was taken as a refusal, so the home missed pieces until the next change.
  Now the screen asks again, and late pieces redraw the home.
- Building the furniture first delayed the world's props by about 15 seconds. It now comes
  after them.

### Tests (Lune, 197 passed)

Two new tests:
1. All 36 made and on sale, none Coming soon; 36 in Shopping.
2. Loading only what's needed:
   - not copied to every player; kept on the server and built after the world;
   - the per-player cap; only furniture sent; into the player's own store, never drawn;
   - requests checked;
   - older pieces given back, and lost give-backs put right;
   - busy is not refused; late pieces redraw the home;
   - pictures load when scrolled to.

Updated:
- level 2's decorations open the Home app;
- HomeService makes no furniture parts (the player's store is a hidden container, not a part);
- every made piece has its on-demand prop.

### Checks

- **Format and lint:** `stylua`: clean. `selene`: 0 errors, the 1 old warning.
- **Rojo:** Studio matches disk for all 127 scripts.
- **Studio (play), level 10, $10,000:**
  - **Purchases:** bought all 36 through the real purchase path. $4,785 charged (3 × $1,595),
    each with a Bank line ("Furniture Purchase: …"). A second purchase was refused ("You
    already own this").
  - **Placement:** every piece went into its spot. The full Natural Retreat, Modern Comfort and
    Urban Living rooms were placed through the server and photographed (screenshots in the
    report). Every piece stood at full size on the floor, the prints on the walls and the desk
    pieces on the desk. No clipping through walls, windows or furniture. Collision, touch and
    query off everywhere.
  - **Restore:** emptied the home, brought back the studio's own bed and rug, and kept
    ownership. The screen gave back all but 8 pieces.
  - **Server:** no furniture in its world; only the player's hidden store.
  - **At level 2:** the level-up card's "For your home" lists the six decorations with price and
    how much more is needed.
  - **At level 4 with $150:** Shopping showed 18 pieces available and 18 locked, each with its
    level.
  - **Preview:** an unowned armchair not yet on the screen was fetched and shown outlined in its
    spot. The saved layout and the cash were unchanged.
  - **Console:** no script errors. Roblox was still processing the newest textures for a few
    minutes after they were made ("Asset content representation is being generated"); they
    show normally. The old `203785492` line is unchanged.
- **Memory:** Studio's figures can't stand in for a phone (they include Studio itself, and GPU
  memory isn't freed straight away). The design keeps at most 14 pieces in use plus 8 recent on a
  screen, against the 36 a shared folder would have loaded. Measuring on a phone is in the
  checklist (Part D).
- **Temporary assets:** the generation stage and its 48 test models were deleted. Place saved (version 392).

### Open for you (Phase 7.2)

- **Two players** (Part B): each sees only their own furniture and walks through the other's.
- **The published game** (Part C): a layout comes back after rejoining.
- **A phone** (Part D): the Home app and Shopping's Home tab are easy to use; memory with a
  furnished home.

## Phase 7.3 report (2026-12-12)

Built with the three samples, for your review. The other 12 pieces aren't made; they show as
Coming soon until you approve the samples.

### The three samples

| Sample | Kind | Level | Price |
|---|---|---|---|
| Navy Baseball Cap | 3D, Head, generated in Studio | 2 | $25 |
| Denim Jacket | flat shirt art drawn in code (with its own white tee) | 6 | $90 |
| Everyday Runners | 3D, Feet, generated in Studio (white with navy) | 2 | $45 |

Screenshots are in the notes folder, `phase73-samples/`:
- `bodies-front`, `bodies-side`, `bodies-back`: five bodies standing;
- `running-back`: running;
- `bike-front`, `bike-back`: riding the bike;
- `wardrobe-top`, `wardrobe-groups`: the Wardrobe;
- `shopping-clothing`: Shopping's Clothing tab.

How each kind is worn, the body types, and Roblox's limits (outerwear layering, mirrored shoes,
R6 feet, big hair) are in [CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md).

### What was built

- **The approved catalog** in `Config/Lifestyle`:
  - 15 pieces with their groups, slots, levels, prices and designs, plus the cap;
  - only made pieces are sold (`MADE_CLOTHING`); the rest show as Coming soon.
- **`Util/Outfit`** (pure, tested) holds the outfit rules:
  - one piece per slot, and wearing replaces;
  - take off, restore ("My own avatar");
  - a preview copy that's never saved;
  - cleaning a saved outfit of pieces no longer owned or wearable;
  - which gifts are due at a level.
- **`Dresser`** (server) dresses a character:
  - 3D pieces become accessories, sized to the body and held by the body's own attachments;
  - flat pieces set the shirt or pants, keeping the original to restore;
  - the player's own hat, top or shoes are hidden only while covered;
  - every piece has no collision, touch, query or weight.
- **`WardrobeService`** (server):
  - the `WardrobeAction` remote: Wear, Remove, Restore, Preview and EndPreview, with a rate limit
    and checks on every argument;
  - dresses on every spawn and after a clothing purchase;
  - Preview lasts 60 s and isn't saved;
  - gives the level 10 cap.
- **Saved:** `Wardrobe.Worn` (slot → piece). Old saves get an empty one.
- **Shopping:**
  - Clothing and Accessories tabs, showing Available, Locked, Owned, ✓ Wearing and Coming soon;
  - the product page has Wear / Take off, "Try on for a minute" for pieces you don't own, and
    Open Wardrobe;
  - buying goes through the same `BuyItem` as everything else (funds, level, valid product, owned
    for good, no duplicates, the busy guard, a Bank line), and a new piece is worn at once.
- **Inventory:**
  - an Equipment | Wardrobe switch;
  - the Wardrobe lists each group, with what you own first and then what's on sale, each row
    saying "Replaces your …" when it would;
  - "My own avatar" is at the top;
  - a "Stop trying on" card shows while previewing;
  - every button is at least 44 px tall.
- **The level 10 cap:**
  - given once at level 10, and to players already at 10 when they join, once it's made;
  - never sold, listed or shown as Coming soon.
  - Not made yet: the full level 10 milestone is Phase 7.5.
- **The level-up card** has an "AT THREADS" section for clothing.

### Fixed during testing

- **The runners floated** about 4.5 studs above the feet after the character moved. They were
  held by a hand-made weld. Now every piece is held by the body's own attachment, like any Roblox
  accessory.
- **The cap shrank inside an Rthro-shaped head.** Roblox's own accessory scaling resized it a
  second time. It is now marked as already sized.
- **Clothes didn't come back after respawning.** The appearance event can fire before the new body
  is the player's character. It now dresses the body the event names: back in 0.25 s.
- **The Wardrobe counted the gift cap as "coming soon to Threads".** It never will be sold, so
  it's no longer counted.

### Tests (Lune, 200 passed)

New:
- the approved catalog: 15 pieces, $1,125, groups, slots, the samples and their models;
- the outfit rules;
- the level 10 cap: given once, only at 10, only once made, never sold or owned for free;
- clothing bought like any item and worn at once;
- no collision, touch or query in the Dresser;
- XP, reputation, Fitness and cash never touched by the wardrobe;
- the save template, the service order and the level-up kind.

Updated:
- the catalog and Shopping counts;
- "lifestyle optional";
- the pacing checks (below).

Lint clean (one old warning); formatting clean.

### Checks in Studio (one player, play)

- **Buying:** bought the three samples: $160 charged, with Bank lines "Accessory Purchase: Threads
  Baseball Cap −25", "Clothing Purchase: Threads Denim Jacket −90" and "Clothing Purchase: Threads
  Everyday Runners −45".
  - A second purchase was refused ("You already own this").
  - An unmade piece and the cap were refused ("Unknown item").
- **Five bodies:**
  - checked standing (front, side, back), running and on the bike;
  - every cap's centre is 0.24–0.27 studs above its head's centre;
  - every shoe's sole is at the bottom of its foot (shoe centres 0.24–0.31 studs above the ground);
  - nothing floats, and nothing clips the bike;
  - the cap is buried in the test avatar's full hair and built-in beanie (limit 5 in
    CLOTHING_DESIGNS).
- **Wearing:**
  - Take off, "My own avatar", which brought back the original shirt and shoes, and wearing all
    three again all worked;
  - wearing an unmade piece and bad arguments were refused;
  - Try on showed the runners, ended on "Stop trying on", and the saved outfit was unchanged.
- **Respawn:** dressed again within 0.25 s.
- **No effect on movement:** walk speed 16 while dressed; every worn part had no collision, touch,
  query or weight. Got on and off the bike while dressed.
- **The level 10 cap:** at level 10 it isn't given, because it isn't made yet; it can't be bought
  or worn.
- **Phone:** the Wardrobe tab and Shopping's Clothing tab, with ✓ Wearing on the worn pieces.
- **Console:** no script errors. The old `203785492` line comes from an avatar item.
- **Rojo:** Studio matches disk (130 scripts).
- **Temporary assets:** the generation stage and the test bodies were deleted. Place saved (version
  399).

**Not checked by Claude this phase** (in the checklist): holding a tool on every job while
dressed, the Running Club, jumping and swimming animations.

### Pacing (model, not a playtest)

Re-run with the approved Threads prices ($1,125 instead of $650). Nothing was rebalanced.

| Buyer, 60 s between jobs | Level 10 | Longest wait to level 10 | Lifestyle pieces by 100 min (clothing) | Every tool owned |
|---|---|---|---|---|
| Buys no lifestyle pieces | 81:27 | 8:15 (from 73:12) | 0 | 86:57 |
| Balanced | 81:27 | 7:43 (from 62:44) | 23 (8) | **100:42** (7.1: under 100 min) |
| Lifestyle first | 81:27 | 5:30 (from 70:27) | 48 (15) | 139:12 |

At 90 s between jobs, level 10 is at 97:57, the longest wait is 6:11 to 9:17, and a balanced buyer
owns every tool at 120:42.

- **The success measure still holds:** no wait over 10 minutes to level 10.
- **Career progress is unchanged:** every level comes at the same moment for all three buyers.
- **What changed:** a balanced buyer now owns every tool at 100:42 instead of within 100 minutes.
  The test now requires it within two hours.

The model is simulated progression: real jobs are shorter with Pro tools and the bike (see
"Simulated and actual progression" above).

### The economy figures

Your table gave each home collection 12 pieces for **$1,530** and **$5,715** in total. The actual
figures are:
- **$1,530** is the ten furniture spots; with its two decorations a collection is **$1,595**.
- All 36 home pieces: **$4,785**.
- Threads: **$1,125**.
- Everything for sale in Milestone 7 (home and clothing): **$5,910**.

Nothing was changed.

### Open for you

1. **Approve the three samples** (or ask for changes) before the other 12 pieces are made.
2. **Big hair and caps:** keep as is, or add an optional "Hide my hair under hats" switch (off by
   default)?
3. **Two players** (Part B): the other player sees your clothes; "My own avatar" seen by both.
4. **The published game** (Part C): your outfit comes back after rejoining.
5. **A phone** (Part D): the Wardrobe and the Clothing tab are easy to tap and scroll.

Phase 7.4, Milestone 7A and Westbridge are not started.

## Phase 7.3 completion (2026-12-12)

You approved Phase 7.3 and the three samples, asked for the remaining catalog and an optional "Hide
my hair under hats", and accepted the economy totals and the clothing limits (flat textures, one
shirt slot, jackets with their own undershirt, the footwear approach, R6 feet). The designs, prices,
colors and levels are the approved ones; pay, XP, equipment prices, Fitness and transport are
unchanged.

### What was made

- **The other 12 pieces**, all on sale (details and assets in
  [CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)):
  - 3D, from Studio's mesh generator: Sunglasses, Hi-Vis Work Vest, Canvas Backpack, Knit Beanie,
    Performance Runners, Wristwatch, Maplewood Elite Runners;
  - flat art drawn in code: Classic T-Shirt, Hartwell Work Shirt, Casual Hoodie, Classic Denim
    Jeans, Leather Jacket.
- **The Maplewood Professional Cap** (forest green, gold maple leaf). It isn't given yet:
  `Lifestyle.GRANTS_ON` is off until Phase 7.5, which adds the award and the milestone
  presentation. It is never sold; buying it is refused with "Given free at level 10, never sold".
- **"Hide my hair under hats"** in the Wardrobe: off by default, saved, and hair always comes back
  (see CLOTHING_DESIGNS).

### What changed in code

- `Config/Lifestyle`: every piece made; `GRANTS_ON`; the cap's `availableNote`.
- `Config/Props`: the 8 new 3D pieces; a piece can name a saved look (`surface`, for the beanie).
- `PropService`: copies a saved look from `ServerStorage.PropLooks` onto the part.
- `Dresser`: new fits for the face, vest, back and wrist; the beanie's fit; hides hair under a
  hat when asked; restores everything on undress.
- `WardrobeService`: the `HideHair` action; the save's `Wardrobe.HideHair`; no gift while
  `GRANTS_ON` is off.
- `Data/Inventory`: a given piece can't be bought (`NotForSale`).
- `InventoryService`, `Data/Template`, `ShopApps`: the hair switch in the snapshot, the save and
  the Wardrobe.

### Tests (Lune, 201 passed)

- All 16 pieces made: flat ones have art and no model; 3D ones have a Props entry.
- 15 on sale, $1,125.
- The cap: never on sale, refused as not for sale, not given while `GRANTS_ON` is off.
- The hair switch: off by default, saved, the player's own choice.
- Updated: the outfit test, the save template, the bicycle test and the Shopping tab counts.

Lint clean (one old warning); formatting clean.

### Checks in Studio (one player, play)

Each check below was done by Claude in Studio; screenshots are in the notes folder,
`phase73-catalog/`.

- **Buying:** at level 10 with $2,000, bought all 15 through the real purchase path:
  - $1,125 charged, with 15 Bank lines (10 "Clothing Purchase", 5 "Accessory Purchase") totalling
    −$1,125;
  - a level 10 piece at level 1 was refused ("Reach level 10");
  - a second purchase was refused ("You already own this");
  - the cap was refused ("Given free at level 10, never sold").
- **Level-up card:** lists the new Threads pieces at their levels; the cap isn't listed.
- **Eight pieces at once:** beanie, sunglasses, leather jacket, vest, jeans, Elite Runners,
  backpack and watch, all on together. Front and back photographed: glasses at the eyes, vest over
  the jacket, backpack on the back, watch on the left wrist, runners on the feet. The player's own
  shades and shoes were hidden; the chain stayed.
- **Conflicting slots:** the cap replaced the beanie (one head piece); the hoodie, work shirt, tee
  and denim jacket each replaced the shirt; the Performance Runners replaced the Elite Runners.
  Taking off the head piece worked; taking it off again said "Nothing to take off there".
- **Hair switch:**
  - on, with the beanie and with the Professional Cap: the player's hair (thick, with a built-in
    hat) was hidden and the hat sat on the head;
  - off the head piece: hair back at once, with the switch still on;
  - the switch from the Wardrobe screen: "Turn off" and "Turn on" both work, with their text;
  - a bad value was refused.
- **Respawn** (with the switch on): all 7 worn pieces, the jacket and the hidden hair came back.
- **"My own avatar":** no Threads part or marker left; the player's hair, glasses and shoes visible
  again; their own shirt and pants back. The hair switch stayed on for next time.
- **Try on:** one try-on at a time (a second replaced the first), ending by itself at 60 s.
- **Job tools,** while dressed: all 20 tools were handed out in turn and built normally. The leaf
  blower, grocery bags and window pole (the ones nearest the vest, backpack and watch) were
  photographed: nothing clips.
- **Bike:** bought, got on, rode at 26, got off back at 16. Seated with everything on, the
  backpack clears the seat.
- **Jumping:** a normal 7.2-stud jump, landing normally.
- **Swimming:** in a small temporary pool made in the playtest (Maplewood has no swimmable water):
  the swimming state, 12 studs swum, every piece still on.
- **Running Club:** joined at the fountain, signed in at the start, and the first checkpoints
  counted at the normal speed while dressed. The two-minute run ended during the check (the
  event's own timer), so a full run wasn't finished.
- **Shopping:** Clothing 10, Accessories 5, Home 36. Every card has its picture (3D pieces load as
  they scroll into view), with price, level and ✓ Owned. The product page shows Wear and Open
  Wardrobe.
- **Restarting the server:** the 3D pieces were ready 14.6 s after the server started (limit 8 in
  CLOTHING_DESIGNS).
- **Console:** no script errors. The old `203785492` line comes from an avatar item.
- **Rojo:** Studio matches disk (130 scripts).
- **Temporary things:** the review folder, the test pool and the test models were removed. Place
  saved (version 407), with the beanie's look in `ServerStorage.PropLooks`.

**Fixed during testing:**
- The beanie's model is tall for its width: it first covered the eyes, then sat inside the head.
  Its fit now puts the cuff on the forehead and the crown above the head (photographed).
- Buying the cap said "You already own this"; it now says it's given free and never sold.

**Not checked by Claude** (in the checklist):
- the 12 new pieces on the other four body types (R15 classic, Rthro, slim, R6);
- a complete Running Club run while dressed;
- two players, the published game and a phone (below).

### Phase 7.2: all 36 pieces

Confirmed before closing 7.3: all 36 home pieces are made, on sale and tested (Phase 7.2
completion above). The tests check that all 36 are made and on sale; Shopping showed Home 36 in
this playtest.

### The economy (accepted, 2026-12-12)

$1,595 per home collection, $4,785 for the furniture, $1,125 for clothing, **$5,910** in total.
Nothing was rebalanced.

### Open for you

1. **Review Phase 7.3.** Phase 7.4 isn't started until you have.
2. **Two players** (Part B): the other player sees your clothes, the hair switch and "My own
   avatar".
3. **The published game** (Part C): your outfit and the hair switch come back after rejoining.
4. **A phone** (Part D): the Wardrobe, the hair switch and Shopping's Clothing and Accessories tabs
   are easy to tap and scroll.

## Phase 7.4 report: Messages (2026-12-12)

Status: **built and tested in Studio, for your review.** Phase 7.5 isn't started until you have.

### What was built

- **The Messages app opens at level 5** (it was "Coming soon"). The level-up card announces it, and
  players already at level 5 or above get it on their next join.
- **The inbox:** one row per sender, the latest conversation first. Each row has the portrait, name,
  a preview of the latest message, when it came ("Just now", "3 min ago") and an unread count. The
  header shows how many are unread and has **Mark all as read**. With nothing yet, an empty screen
  says who writes there.
- **A conversation:** the sender's portrait and place, then their messages, newest first. Each
  message shows its kind ("Thank-you", "Introduction", "Shop news", "Community"), when, the words
  and at most one button. Opening a conversation marks only that sender's messages read. Back goes
  to the inbox. Every button is at least 44 points tall.
- **Badges:** the app's badge and the phone button's total show unread messages (the existing badge
  system). Nothing pops up over the game and nothing plays a sound. A message that arrives while the
  phone is open shows a short note on the phone's screen ("💬 New message from Mr. Cooper").
- **Read-only:** no replies, no typing, no player-to-player messages. Every message is fixed text
  from `Config/MessageTexts`. Job offers stay on Grind Line.
- **Server-authoritative:** `MessageService` decides and saves everything; the app only reads the
  inbox and marks messages read (rate-limited remotes `GetMessages`, `MessagesUpdate`,
  `MessageAction`).
- **Messages give nothing:** no cash, XP, skill XP, stars or reputation (a test reads the service
  to make sure).

### The four kinds

| Kind | From | When | Templates |
|---|---|---|---|
| **Thank-you** | The customer | Sometimes, 20 to 45 s after a **finished** job. Never for a cancelled, quit or abandoned job: only `JobService.complete` calls it (`JobService.onCompleted`). | 13 kinds of work covering all 19 jobs, 2 to 3 "great" lines (95% or better) and 2 "good" lines each (53 in all); 7 endings by relationship (new, returning, regular); 8 customers' own lines (the brief's Mrs. Henderson, Mr. Alvarez, Mr. Davis and Mr. Russo, plus Miss Harper, Mr. Wilson, Mrs. Foster and Mr. Collins). A "View in Contacts" button. |
| **Introduction** | A customer the player can now work for | Once per customer, ever, when their real `levelRequired` and `starsRequired` are met and the player hasn't met them on a call. Customers met first on a call never get one. Not a job offer. | 17 (one per customer, with the brief's Miss Harper and Mr. Wilson lines). Shop owners' have directions to their shop; Mr. Collins's opens Community; Mrs. Foster's gives directions to the park. |
| **Shop news** | The shop owner | A real product the player can buy now: on sale, a cash price, their level, not owned, not a lower tool than one they own, never advertised before. Only from an owner the player knows. No discounts, sales or deadlines. | Hartwell (2 lines and "Our Professional equipment range…"), Spoke & Pedal (the brief's Cruiser Bicycle line), Threads (2 lines and the brief's running shoes line). Maple Market sells nothing in the game, so it has 2 store-news lines, each sent once. A "View in Shopping" button opens the product's page. |
| **Community** | Mr. Collins, Mrs. Foster | Only about what's really on. The Running Club invitation goes only to players who can join (level 3) and never have; after a first finished run, a "see you again" note instead. Mrs. Foster's park message may repeat every 4 hours. | 3 messages, 5 lines. New events: add an entry to `MessageTexts.COMMUNITY` with its `event` id. |

The Running Club's own reminder (at :55, `EventService`) is unchanged. The messages never repeat
it.

### Proposed defaults (Config/Messages, `FREQUENCY`): for your review

| Setting | Default |
|---|---|
| Thank-you chance after a finished job | 60% a new customer (first job), 30% returning (2 to 4 jobs), 20% regular (5 or more) |
| Thank-you quality | none below 60% |
| Thank-you cooldowns | the same customer once in 30 min; anyone once in 7 min |
| Thank-you delay | 20 to 45 s after the job |
| Routine messages (introductions, shop news, community) | checked every 60 s; none in the first 2 min after joining; at least 4 min apart; none while a job or a run is on |
| Introductions | at least 5 min apart |
| Shop news | at most one every 30 min; the same shop at most once an hour; each product once |
| Community | at most one an hour; each once (the park every 4 hours) |
| First inbox, when Messages opens | at most 3: up to 2 introductions, then a community message or shop news |
| Notifications | the badge always; a note on the phone's screen only while it's open (`NOTIFY.phoneToast`); no sound, no pop-up |

**What a player sees:** about one thank-you for every three or four jobs, and one or two other
messages an hour while there's something new.

### Retention and saving

- **60 messages saved** (`CAP`; was 100 in Phase 7.1), up to 400 characters each. Past 60, the
  oldest routine message goes first (thank-yous, shop news, community). Introductions are kept
  unless nothing else is left (`keep`).
- **`MessageState` (new save field)** holds the history apart from the list: who has introduced
  themselves, which products and store news were sent, each community message's last time, each
  customer's last thank-you, each shop's last message and the last time of each kind. Trimming the
  list never brings a message back. New field only: ProfileStore's Reconcile adds it to existing
  saves, and `MessageRules.cleanState` makes old or bad values safe.
- **Below level 5** nothing is sent and nothing builds up. Customers who became ready meanwhile
  introduce themselves once Messages opens (2 in the first inbox, the rest one at a time).
- **No duplicates** from respawning, rejoining or repeated events: the first inbox is sent once
  (`MessageState.Started`); every one-time message is remembered before it's saved.

### Buttons

| Button | Does |
|---|---|
| Directions to a shop or the park | Sets directions (`NavigationController.setDirections`), closes the phone. During a job or a run, the job's guide stays; the phone says "Directions saved for after your job" and they show when it ends. |
| View in Shopping | Opens Shopping on that product. |
| Open Community | Opens the Community app. |
| View in Contacts | Opens Contacts. |

No button accepts a job; nothing interrupts a call, a job or a run.

### Later kinds (documentation only, switched off)

`Config/Messages.KINDS` lists them with `enabled = false`, so the app and the save need no change
when they come: career opportunities, professional certifications, commercial contracts, business,
your team (employees), suppliers, property, a new district, recognition (achievements) and
investment. Mr. Collins's level 10 Westbridge message stays in Phase 7.5. Milestone 7A and
Westbridge remain roadmap only.

### What changed in code

| File | Change |
|---|---|
| `src/shared/Config/Messages.luau` | Kinds (4 on, 10 later), shops, `PLACES` for directions, 4 button kinds, `FREQUENCY`, `NOTIFY`, `CAP` 60. |
| `src/shared/Config/MessageTexts.luau` (new) | Every line. |
| `src/shared/Util/MessageRules.luau` (new) | The rules, pure Luau (Lune-tested): thanks, introsDue, shopNews, community, nextDue, firstInbox, remember, cleanState. |
| `src/shared/Util/Inbox.luau` | `trim` keeps introductions; `markAllRead`. |
| `src/server/Services/MessageService.luau` (new) | Sends, saves, remotes, the 60 s tick, the first inbox, the thank-you hook; a Studio-only dev command. |
| `src/server/Services/JobService.luau` | `onCompleted`, called only from `complete`. Pay, XP and stars unchanged. |
| `src/client/Controllers/MessagesApp.luau` (new) | The app. |
| `PhoneController`, `NavigationController` (`guiding()`), `Net`, `Template` (`MessageState`), `Apps` (Messages available), `DevService` ("Messages" Tick/Reset/Thanks) | Wiring. |

### Tests (Lune, 209 passed)

Eight new: every job can be thanked and every customer introduces themselves; the words promise
nothing (no "$", XP, sale, discount, "limited", "free", no "can you"); thank-yous by quality,
relationship, chance and cooldowns; introductions once and only when ready; shop news only about
real, open, unowned products, each once, a shop at most hourly, nothing from strangers; community
only about real events; one message at a time, the quiet after joining, a small first inbox;
retention keeps introductions, old saves are safe, the service never pays.

### Checks in Studio (one player, play, 2026-12-12)

Screenshots: `phase74-messages/` in the shared notes folder. The place was saved as version 413.

- **Level 5 unlock:** levels 1 and 4 got nothing; at level 5 the level-up card announced Messages
  and the first inbox came 3 s later (Mr. Cooper's and Mrs. Grant's introductions, Mr. Collins's
  Running Club invitation). The app's badge showed them.
- **Portraits and names** right in the inbox and conversations.
- **Thank-yous:** after a finished dog walk, Mr. Davis's own line came 37 s later with "View in
  Contacts"; cash, XP and stars didn't change when it came. After a finished garden job for Priya
  Shah, one of the "great" lines. One finished leaf-blowing job for Mrs. Henderson brought none
  (the 60% chance).
- **None for unfinished jobs:** two cancelled jobs and one quit (−1 star) brought no thank-you.
- **Introductions** came once each, only from customers the player could work for and hadn't met.
- **Shop news** with the bike owned: no bike message; the running shoes line, the Professional
  range line, then single Threads and Hartwell products, all on sale at level 5.
- **Community:** the Running Club invitation, then Mrs. Foster's park message.
- **Read state:** opening Mr. Cooper's conversation marked only his message read on the server;
  Mark all as read left 0 unread and cleared the badge.
- **Order:** the newest conversation first; Miss Harper's six messages in one conversation.
- **Respawn:** all messages kept, nothing sent again.
- **Buttons:** directions to Spoke & Pedal drew the gold trail and closed the phone; during a
  grocery delivery, the park directions left the job's card and trail alone and showed after the
  job was cancelled; "View in Shopping" opened Performance Runners; "Open Community" opened the
  Running Club; "View in Contacts" opened Contacts.
- **No interference:** a call rang over the Messages app as usual; nothing came during the job.
- **The empty inbox** screen.
- **Console:** no script errors.

### Changed from the brief

- **Mr. Davis's line** is "Thanks for taking care of Pepper. **She** certainly enjoyed **her**
  walk!" The brief had "He … his", but Mr. Davis's call already says "My dog Pepper … **She** needs
  a good walk", and customer records weren't to change. Say if you'd rather Pepper be "he"
  everywhere.
- **Mr. Russo's messages** are store news, not products: Maple Market sells nothing in the game.

### Limitations

- "View in Contacts" opens Contacts at the top of the list, not at that customer.
- Thank-yous are decided when the job ends; if the player leaves within the 20 to 45 s delay, that
  thank-you is lost (it was never saved). The cooldown is still counted.
- A player who jumps several levels at once (Studio's dev buttons) gets the later introductions
  one at a time, about 5 min apart.

### Open for you

1. **Review Phase 7.4** and the defaults above. Phase 7.5 isn't started until you have.
2. **The published game:** messages, read state and the one-time history kept after rejoining
   (Studio doesn't save).
3. **Two players:** each sees only their own messages.
4. **A phone:** the inbox, conversations and buttons easy to tap and scroll.

## Phase 7.4 approval (2026-12-12)

Phase 7.4 is approved. Your decisions:
- Pepper stays female.
- Mr. Russo's store news is approved.
- "View in Contacts" stays as it is; opening Contacts at that customer is in the backlog
  ([UPGRADE_BACKLOG.md](../world/UPGRADE_BACKLOG.md)).
- A routine thank-you lost when the player leaves during its delay is accepted. No delivery queue
  is built for routine thank-yous. One-time progression messages (introductions, Mr. Collins's
  level 10 message) are saved at once and never lost.
- The ~8 s outfit load on a new server is accepted; the beanie backup stays.
- Carried to Phase 7.6: messages kept in the published game, two players each seeing only their
  own messages, and a real phone.
- Messages is not expanded further in Milestone 7.

## Phase 7.5 report: Level 10, Maplewood Professional (2026-12-12)

Status: **built and tested in Studio (one player), for your review.** Phase 7.6 isn't started
until you have. Screenshots: notes folder, `phase75-level10/` (17 pictures).

### What was built

- **The milestone card.** It uses the existing level-up card (no second system), with its own
  look:
  - forest green with a gold border, and a gold "10" emblem with a star;
  - the emblem pops in (0.45 s) and a light sweeps across once (1.1 s);
  - "LEVEL 10 · LEVEL UP" (or "LEVEL 10 · NEW IN MAPLEWOOD" for players already there), then
    "Maplewood Professional" and "You arrived with nothing. You've earned the trust of an entire
    community.";
  - **YOUR WORK IN MAPLEWOOD:** ten tiles from the work history below;
  - **NOW YOURS:** the Skills app, the cap, Mr. Collins's message and the achievement, each with
    an Open button (Skills, the Wardrobe, the conversation, the Community app);
  - anything else new at level 10 (Threads pieces, home items), then a gold Continue.

  On a phone held sideways (under 560 px tall) the header is shorter and the card uses 95% of the
  height; the list scrolls. It's dismissed with Continue.
- **When it shows.** Only after the job and its reward are finished. It waits while a job is on,
  while a call is ringing or accepted, and while the player is in the Running Club (gathered or
  running). It's kept in the save until seen, so it shows once and comes back on the next visit
  if the player left first.
- **The rewards are given before the card is sent** (`ProfessionalService.award`), so the card
  lists only what the player really has. Each is given once and is server-only:
  - **the Maplewood Professional Cap** goes into the Wardrobe, free and never put on for the
    player;
  - **the achievement Maplewood Professional** (Career, 🎓, gold) has a timestamp and no rewards.
    Its own toast is skipped because the level card announces it, so there is one celebration;
  - **Mr. Collins's message** uses your text word for word, with an "Open Skills" button. It's a
    new Milestone kind that's kept forever (never trimmed). It's saved together with a "sent"
    mark, so it can't be lost or sent twice. It shows as unread with the app's badge. It mentions
    Westbridge only as something to come.
- **The Skills app** (now open at level 10):
  - **Overview:** the recognition card (Maplewood Professional, Level 10), professional experience
    (total skill XP), the three strongest skills, and the work history;
  - **My Skills:** all seven skills, including those with 0 XP. Each shows its icon, name, XP and
    a bar. Tapping one opens its description, its job types, jobs finished, average quality and
    perfect jobs. A note says the bars only compare your skills with each other and aren't
    levels;
  - **Career:** "Your career so far" and "Career development", where skill levels, professional
    training, certifications and career opportunities are all marked "Coming later". It's
    information only, with no thresholds.

### The work history (from saved figures only)

| Line | Where it comes from |
|---|---|
| Jobs finished | `Stats.JobsCompleted` |
| Career earnings | `Stats.LifetimeEarnings` (pay and tips from jobs). The Bank balance is shown beside it, separately. |
| Tips earned | `Stats.LifetimeTips` |
| Average quality | Customer Service's quality record (every job gives Customer Service XP, so it covers every rated job). Shows "Not recorded yet" when there's none, and says how many jobs it covers when older jobs weren't rated (rated since 2026-12-10). |
| Perfect jobs | `Stats.PerfectJobs` |
| Customers served | Contacts with at least one finished job |
| Reputation | stars |
| Skill experience | the seven skills' XP added up |
| Strongest skill | the skill with the most XP |
| Most finished job | the job type done most (ties go alphabetically) |

Nothing is estimated. A missing figure shows as unavailable.

### Players already at level 10

On their next visit the server gives the cap, the achievement and the message once. The card then
shows as "LEVEL 10 · NEW IN MAPLEWOOD", with the milestone and the Skills app. No reset is needed.
Tested by clearing a level 10 save's milestone with the dev action `Professional Reset`:
- one card came within 4 s;
- the cap, the achievement and one Collins message came back;
- cash was unchanged.

### Regular XP at level 10 (how it works now; unchanged)

- `Levels.MAX_LEVEL` is 10, and reaching it takes 1,345 XP in total.
- Jobs still add their XP to `TotalXP` at level 10. It was seen going 1,375 → 1,420 after a Car
  Wash.
- The level stays 10, and the HUD shows "Level 10 · MAX" with a full bar.
- Skill XP, pay, tips and reputation are unaffected.
- **For Level 11 later:** if it's added by extending `XP_TO_NEXT`, XP already earned past level 10
  will count towards it straight away, and some players could jump to 11 at once. That needs your
  decision before Level 11 is built. Nothing is changed now.

### Roadmap after level 10 (documentation only)

| Level | What |
|---|---|
| 11 | Westbridge Commercial District |
| 12 | Expanded commercial work |
| 13 | Larger deliveries and the cargo van |
| 14 | Career guidance and training |
| 15 | Business ownership |

There's no Level 11 and no rebirth. Everything in Maplewood stays playable at level 10.

### What changed in code

- New:
  - `Config/Milestones`;
  - `Util/WorkHistory` (pure: the summary and per-skill figures);
  - `Services/ProfessionalService` (the award, `GetSkills`, live `SkillsUpdate`);
  - `Controllers/SkillsApp`.
- `Config/Skills`: an icon and a description for each skill. XP and the job mappings are
  unchanged.
- `Config/Achievements` and `Util/AchievementLogic`:
  - the one Career achievement, with a `PlayerLevel` figure;
  - `announcedBy = "LevelCard"`, which skips its toast.
- Messages:
  - `Config/Messages` and `Config/MessageTexts`: the Milestone kind and the Collins text;
  - `Util/MessageRules` and `Data/Template`: `MessageState.Milestones`;
  - `MessageService.milestone`.
- `Util/Unlocks` and `UnlockService`:
  - a Milestone entry that's always announced;
  - the card waits during calls;
  - the rewards are given before the card;
  - a later card that matches an earlier one is still sent.
- `UnlockController`: the milestone look. `PhoneController`: the Skills app and an "open Wardrobe"
  link.
- `Config/Apps`: Skills is open.
- `Config/Lifestyle`: `GRANTS_ON` is on, so the cap is given.
- `DevService`: `Professional Reset` (Studio only).
- Not changed: pay, XP, skill XP, quality multipliers, tips, reputation, Fitness, equipment
  bonuses, customers, portraits, the world, lighting, StreamingEnabled.

### Tests (Lune, 214 passed)

Five new tests:
- the milestone and its card entries;
- the achievement (earned at level 10, no rewards, no toast);
- the Collins message (once, kept, protected from trimming, no reserved kinds turned on);
- the work history (every figure, missing data, ties, unknown jobs);
- the cap and rewards (never sold, no bonuses, XP at the cap).

Eleven older tests were updated for what's now switched on (Skills open, `GRANTS_ON`, the
Milestone kind, eight achievements).

### Checks in Studio (one player, play, 2026-12-12)

- **Level 9 to 10 through real jobs** (Car Wash 92%, Dog Walking 97%, Lawn Mowing 100%). The card
  came only after the last job's reward, with the right figures: 3 jobs, $300, Bank $300, tips
  $25, 96%, 1 perfect, 3 customers, ★3, 179 XP, Animal Care strongest, Car Wash most.
- **Waiting:**
  - a milestone due during a job came 0.5 s after the job's reward;
  - during a ringing call it waited and came 1.5 s after the call was declined;
  - while gathered for the Running Club it waited and came 2.4 s after walking away.
- **Shown once:**
  - not dismissed: a new visit (asking the server again) sent it once more;
  - dismissed: nothing more came after asking again or respawning;
  - after respawning: one cap, one Collins message, one achievement, and cash unchanged.
- **The cap:**
  - Open → the Wardrobe, "In your wardrobe", not worn, cash unchanged;
  - Wear → on;
  - Remove → off.
- **The achievement:** owned with a timestamp. The console logged it; no toast appeared.
- **Mr. Collins's message:**
  - unread, with the Messages badge;
  - the text with its paragraphs;
  - Open Skills opens the Skills app.
- **The Skills app:** all three tabs, a skill opened, and zero-XP skills listed. A job at level 10
  updated it live (179 → 255 XP, jobs 3 → 4).
- **An existing level 10 save:** as above.
- **A phone screen (Studio's Device Simulator, iPhone 17 Pro sideways, 750 × 381):**
  - the card fits;
  - the Open buttons and the text no longer overlap;
  - the list scrolls.

  Taps can't be sent inside the simulator, so tapping on a phone is still to do.
- **Fixed during testing:**
  - the gift text ran under the Open buttons;
  - "1 times" now reads "Once";
  - long skill names were cut off and now wrap;
  - the phone card's list window was small;
  - a milestone card identical to one already seen wasn't sent again.
- The console has no script errors. Rojo: Studio matches disk (138 scripts).

### Limitations

- If a call rings while the card is already open, the call shows over it as usual. The card waits
  only before it opens.
- Average quality covers only jobs since quality was recorded (2026-12-10). The app says so.
- Studio doesn't save, so "next visit" was tested by asking the server again within one session.
  Rejoining in the published game is for Phase 7.6.

### Open for you

1. **Review Phase 7.5.** Phase 7.6 isn't started until you have.
2. **Before Level 11:** whether XP earned past level 10 should count towards it.
3. **Carried to Phase 7.6** (in MASTER_TEST_CHECKLIST.md):
   - the published game: the milestone, cap, achievement and message kept after rejoining;
   - two players: each gets only their own;
   - a real phone: the card, the Skills app and the Wardrobe.

## Phase 7.5 approval (2026-12-12)

Phase 7.5 is approved. Your decisions, with the strategic update the same day:
- **No public launch at Level 10.** The minimum public launch is **Level 30**, across Maplewood
  (1–10), Westbridge (11–20) and Brookhaven (21–30). Belmont and Rosewood Hills are reserved
  names. All of it is in [MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md).
- **XP past Level 10:** nothing changes in Milestone 7. A carry-over to the first level of the
  next district only is documented as a proposal, to be decided before Westbridge progression.
- **Milestone 11** is renamed "Maplewood Internal Readiness". The Maplewood checkpoint is the
  first district done, not a release.
- **Milestone 7A** (bicycle cargo and multi-stop deliveries) is documented and not started until
  this report is reviewed.

## Phase 7.6 report: testing and closeout (2026-12-12)

Built and tested in Studio by Claude. **Development of Milestone 7 is complete.** The
**verified** Milestone 7 checkpoint is not made: two players, the published game, a real phone and
real pacing are still to do. No `checkpoint-lifestyle` tag.

Screenshots are in the notes folder, `phase76-closeout/`. The one guide for you and your son is
[PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md). Every open check is listed once in
[MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md), "Consolidated status".

### Milestone 7, all six phases

| Phase | What's in the game | State |
|---|---|---|
| 7.1 | The lifestyle catalog, the studio's spots, saved homes and messages, the pacing model and its tests | ✅ Approved |
| 7.2 | Home: 36 realistic pieces in three collections, placed on your own screen, loaded only when needed | ✅ Approved |
| 7.3 | Threads and the Wardrobe: 15 pieces, the free cap, "Hide my hair under hats" | ✅ Approved |
| 7.4 | Messages (level 5): thank-yous, introductions, shop news, community | ✅ Approved |
| 7.5 | Level 10: the milestone card, the Skills app, the work history, the cap, the achievement, Mr. Collins's message | ✅ Approved |
| 7.6 | Testing and closeout; one fix (the hi-vis vest on blocky bodies) | ✅ Approved (development complete) |

### What changed in the game

**One fix: the hi-vis vest on blocky bodies** (`Dresser.luau`).
- **The problem:** on R6 and on R15's default blocky torso, the square corners came through the
  vest at the shoulders and sides.
- **The fix:** those torsos now get a roomier fit (1.35 × 1.75 instead of 1.1 × 1.3). Rounded
  avatars, including yours, keep the approved fit.
- **Checked:** seen on all four body types after the fix.

Nothing else in the game changed. No pay, tip, XP, skill XP, reputation, Fitness, price or level
was touched.

### Verification results

**Automated (Lune):** 214 tests pass.
- **The catalog and prices, checked from the configs:**

  | What | Total |
  |---|---:|
  | Equipment (9 items) | $2,900 |
  | Bicycle | $300 |
  | Each of the three collections (12 pieces each, levels 2 to 10) | $1,595 |
  | Threads (15 pieces) | $1,125 |
  | The cap | Free, never sold |
  | **All 61 purchasable items** | **$9,110** |

**Studio, one player (Claude): lifestyle regression.** A fresh save, raised to level 10 with
$20,000.
- **Purchases:**
  - all 51 lifestyle pieces bought, each charged exactly its price ($5,910), plus the bike;
  - the cap refused ("Given free at level 10, never sold");
  - a second hoodie refused ("You already own this").
- **Nothing else moved.** Before and after buying everything and wearing 7 pieces, these were
  identical:
  - level and total XP;
  - stars and Fitness;
  - walking speed (attribute, source and Humanoid);
  - all seven skills' XP;
  - achievements and job offers.

  The same Car Wash at 100% paid the same before and after: $100, tip $20, 45 XP, Automotive Care
  +68, Customer Service +8.
- **Home** placed 10 spots and 3 decorations. The Skills app's career earnings counted job income
  only.
- **All 11 phone apps** opened and closed: Bank, Community, Contacts, Garage, Grind Line, Home,
  Inventory, Maps, Messages, Shopping, Skills.
- **The console** had no script errors.

**Studio: clothing on four body types.**
- **Bodies:** R15 classic, Rthro-proportioned, slim and R6.
- **Four outfits** covered all 15 pieces and the cap.
- **Results:**
  - everything sat correctly except the hi-vis vest (fixed above);
  - the wristwatch is small but present.
- **Limitation:** these were Roblox's default blocky bodies at those proportions, not real Rthro
  mesh bodies.

**Studio: a dressed Running Club run.** Wearing 8 pieces: beanie, sunglasses, hi-vis vest, hoodie,
jeans, Performance Runners, backpack, watch.
- **Results:**
  - all 35 checkpoints, and the run completed;
  - Fitness +100 (to Fitness level 2);
  - XP +25 (1,345 to 1,370 at level 10);
  - cash unchanged;
  - walking speed 16 to 16.5 from Fitness;
  - the clothing still worn afterwards.
- **Clothing has no effect on movement.** Mass and walking speed were the same with and without
  the 8 pieces.
- **How it was finished:** by moving between checkpoints. Studio on this PC was running at 7 FPS
  with the test bodies out, too slow to walk the route inside 2:00. The walking speed in the real
  game is checked on the phone (checklist row 5.5).

**Multiplayer:** not tested. Studio's two-player test needs you to press Start, and the guide
covers it with two real players (session 1). No single-player result is counted for it.

**Published persistence:** not tested (Studio doesn't save). Guide session 2.

**Mobile:** not tested on a real phone. Guide session 3, with the route and the FPS and memory to
record.

**Performance and assets (Studio on this PC; not a phone):**
- **Only what's needed is sent to players.**
  - Furniture and clothing meshes are built on the server when first bought and kept in
    ServerStorage (46 after buying everything). They're never replicated.
  - Each player's home is drawn only on their own screen.
  - ReplicatedStorage holds only the 61 job tools and props.
- **Memory:** about 1.5 GB in all. Studio runs the client and server in one process, so they can't
  be told apart. Textures 314 MB; Lua heap about 1 GB; 24,098 workspace instances.
- **Frame rate:** 7 FPS with four extra test bodies and every piece bought. These are Studio
  figures, not a measure of a phone.
- **Loading:**
  - the first call came 10.3 s after spawning;
  - the outfit loads in about 8 s on a new server (accepted).
- **Texture warnings:** the console notes "Asset content representation is being generated" for
  11 of the newer furniture and clothing textures. Roblox is still preparing them; checked on the
  phone (row 5.7).
- **Left alone:** lighting, shadows, pedestrians, traffic, NPCs and jobs were not touched.
- **StreamingEnabled** stays off. It's evaluated before Westbridge.

### Pacing

**Measured in Studio (2026-12-12):**
- the first call 10.3 s after spawning;
- a Car Wash at 100%: $100 + $20 tip, 45 XP, 76 skill XP;
- a Running Club run: Fitness +100, XP +25.

**Simulated (the Phase 7.1 model, updated in 7.3), not measured:**
- level 10 at 81:27, every job at its full Standard length;
- no wait over 10 minutes;
- a balanced buyer owns every tool at 100:42.

**Not measured:** a real session to level 10, and the three player styles.
- The Studio test bot can't finish indoor jobs, and a full run with it isn't practical.
- It's session 4 of the guide.

**Recommendation (no change made):**
- The new target is about 1 hour to Level 10. The model says 81 minutes, but it assumes full-length
  jobs.
- Decide nothing until session 4's real times are in.
- If real play is well over 70 minutes, the gentlest lever is the XP for levels 7 to 10. That would
  be a separate proposal for your approval in Milestone 10.

### Outstanding

- **Defects:** none open.
- **Untested:**
  - two players;
  - the published game;
  - a real phone;
  - real pacing;
  - four jobs the bot couldn't finish;
  - message frequency over a real hour.

  The consolidated checklist lists them, and the guide gives the steps.
- **Accepted limitations:**
  - the ~8 s outfit load;
  - default blocky test bodies in place of real Rthro;
  - the Bank keeping 25 entries;
  - the simulator not taking taps;
  - the bot not finishing indoor jobs.
- **Future:** StreamingEnabled (before Westbridge), Robux items, sounds.
- **Blocks development:** nothing. Milestone 7A can be planned once this report is reviewed.
- **Blocks the verified Milestone 7 checkpoint:**
  - two players;
  - the published game;
  - a real phone;
  - real pacing.
- **Blocks the public launch** (Level 30, much later): everything above, plus the Milestone 11
  readiness checks and the server size setting.

### Development status

- **Place:** saved as version 419 (not published).
- **Checks:**
  - Lune: 214 tests pass;
  - stylua: clean;
  - selene: the one old warning.
- **Studio sync:** matches disk (138 scripts).
- **Warnings:** no script errors; the texture "being generated" notes and the old 203785492 type
  warning remain.
- **Commit:** the commit "Phase 7.6" on main, with `Dresser.luau` and the docs.
- **Ready for 7A:** development can go ahead once this report is reviewed. The verified Milestone 7
  checkpoint waits for the player testing guide.

## Milestone 7 approval (2026-12-12)

Milestone 7 is **approved as development complete**. Commit 7ec9eec and place version 419 are the
development baseline. The **verified** Milestone 7 checkpoint is not made until the outstanding
checks are done.

**Approved:**
- the hi-vis vest fix;
- the lifestyle regression results;
- the $9,110 catalog total;
- the clothing results for the default bodies and proportions tested;
- server-side storage and on-demand delivery of furniture and clothing;
- the consolidated checklist, the player testing guide and the master development roadmap;
- the Level 30 public launch, with Maplewood, Westbridge and Brookhaven as the launch districts and
  Belmont and Rosewood Hills reserved.

**Still outstanding** (none blocks Milestone 7A planning):
- two players;
- the published game;
- a real phone's performance;
- real pacing;
- the Running Club finished by normal movement inside 2:00;
- the 11 newer textures showing;
- the rest of the consolidated checklist.

The run's checkpoints and rewards passed. The timed route on foot is not verified, because the
Studio run moved between checkpoints.

**Also decided:**
- **No economy rebalancing.**
- **Performance:** a reliable baseline is needed before Westbridge, covering:
  - streaming and district loading;
  - client memory and asset replication;
  - NPCs, traffic and rendering;
  - multiplayer scale.

  No streaming experiments during 7A planning. Shadows and visual quality stay.

The Milestone 7A plan is [MILESTONE_7A_PLAN.md](MILESTONE_7A_PLAN.md), for review.

## Phase 7.3 carried items (2026-12-12)

- **The ~15 s outfit delay on a new server: fixed.** The outfit waited for all 46 on-demand pieces
  (36 furniture, 10 worn pieces including the cap). `PropService` now builds the worn pieces first
  (`waitForWearPieces`), and `WardrobeService.dress` waits only for those. Measured on a new server:
  the beanie on at 8.2 s (game time), all 46 pieces at 14.8 s. Before, the outfit came at about 15 s.
  Furniture is unchanged (`waitForHomePieces`).
- **The charcoal beanie look** is backed up: a copy in `ServerStorage.PropLooksBackup.ThreadsBeanie`
  (saved in the place), which `PropService` uses if `PropLooks.ThreadsBeanie` is ever missing, and
  a command-bar recipe in [CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md). Not regenerated.
- **Carried to Phase 7.6** (in MASTER_TEST_CHECKLIST.md): two players seeing clothing, the outfit
  kept in the published game, a phone check, the 12 newer pieces on the other four body types, a
  complete Running Club run while dressed, and the actual level 10 cap award.

## Later (not in Milestone 7)

- Private homes with friends invited in, and more properties in the Home app.
- Skill levels, certifications and career steps (Milestone 9), and their messages.
- Business opportunities and their messages.
- Robux items (the `currency` field stays ready).
- Advanced clothing: layered 3D clothing, a jacket over a chosen top, mirrored shoes, R6 footwear
  ([CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)).
- Milestone 7A: bicycle cargo and multi-stop deliveries (roadmap).
- The Westbridge Commercial District at level 11 (roadmap).

## What doesn't change

- pay, XP, skill XP, tips, stars and reputation;
- job rules and times;
- customers and portraits (Messages uses the existing portraits);
- the world's layout, lighting and shadows (tree shadows stay on);
- StreamingEnabled;
- Fitness, the bicycle and the Garage;
- the tools' prices and levels.
