# Milestone 7: Lifestyle, apartments and clothing (development plan, draft for review)

Status: **draft, not approved** (2026-12-12). Nothing here is built. Prices, levels and the item
lists are proposals for you to change; implementation starts only once you've reviewed the scope
and answered the decisions at the end.

The roadmap row ([MAPLEWOOD_ROADMAP.md](../world/MAPLEWOOD_ROADMAP.md), row 7):
- the apartment's empty furniture spots can be bought and filled;
- clothing at Threads;
- a reward about every 10 minutes, with Messages (level 5) given something to do.

**Success measure:** a fresh player sees something new they own or unlocked about every 10
minutes.

**Tag:** `checkpoint-lifestyle`, once its tests pass.

Milestone 6's open checks (two players, the published game, phones) carry on alongside this.

## What's already in place

| Piece | Where | State |
|---|---|---|
| Your studio | `Workspace.Map.Apartment.StudioUnit` (unit 1A) | 56 × 36 studs. Furnished with a rug, kitchenette, plant, desk, bed and dresser. Two spots marked on the floor for later: `TVSlot` and `SofaSlot`. **Every player shares this one studio and spawns in it** (AUDIT.md). |
| Upstairs and next door | 1B, 2B (furnished), 2A (Mr. Davis) | Job sites (house cleaning). Not homes for players. |
| Threads | `Workspace.MainStreet.Clothing` | A finished storefront with racks and mannequins, and a counter purchase point (`ShopId = Clothing`, `Purpose = Checkout`). Nothing to buy; used for the Threads jobs. |
| Shopping | `ShopApps`, `Config/Items` | Tabs for Clothing, Accessories and Home already exist and say "Coming soon". The catalog already has the `Clothing`, `Accessory` and `Furniture` categories, Bank labels ("Clothing Purchase", "Furniture Purchase") and a `currency` field for Robux items later. |
| Buying and owning | `InventoryService.buy`, `Data/Inventory` | One server purchase: level, cash and "already owned" checks, payment, ownership and the Bank entry in one save update. "In use per slot" already works for any item. Furniture and clothing need no new save format. |
| Level-up card and badges | `Util/Unlocks`, `UnlockController` | Announces anything on sale at its level, with price and "$N more to go", and once to players already past it. New items join it by being on sale. |
| Messages | `Config/Apps` | Level 5, "Coming soon". |
| Customers | `Config/NPCs`, portraits | 16 customers with portraits, plus the shop owners. |

## The pacing today (why Milestone 7 matters)

Levels 1 to 10 take about 90 minutes (`Config/Levels`). What a fresh player gets now:

| Level | About (estimate) | New now |
|---|---|---|
| 2 | 3 min (the first job) | Shopping, Inventory, Car Wash, Lawn Mowing, the Pro Gardening Kit |
| 3 | 8 min | Community and the Running Club, the mower and car kit |
| 4 | 15 min | More jobs, the multi-dog leash |
| 5 | 25 min | The Garage and the bike, the squeegee, Messages "Coming soon" |
| 6 to 9 | 30 to 72 min | One Pro tool each, and a job or two |
| 10 | 90 min | Nothing ("nothing new opens at this level") |

From pay and XP, a player earns roughly **$3,000 by level 10**, and the equipment and bike on sale
already cost $3,200 together. So:
- between level-ups there's often nothing new to own;
- level 10 gives nothing;
- everything cosmetic must be cheap enough not to compete with the tools that raise pay.

Milestone 7 fills the gaps with small, cheap things you can see. A pure, Lune-tested pacing model
(below) checks the 10-minute measure before anything is built.

## The approach (recommended)

**1. Your home looks like yours, on your screen.** Furniture you buy appears in the studio on your
own screen only: each player sees their own furniture where they live. It's simple, it works on a
36-player server with no extra copies of the room, and it needs no world changes. The catch: two
players standing in the studio see different furniture, and each walks through the other's. The
alternative, a private copy of the studio per player behind the front door, is bigger work and
fits better with "move to a bigger home" later (decision 1).

**2. Furniture goes in fixed spots.** Each spot takes one piece. You choose from 2 or 3 styles,
and it appears there at once, already placed. No free dragging, which is hard on phones and easy
to break. The studio gets about 8 spots:
- the two already marked (TV, sofa);
- a coffee table, an armchair, a floor lamp, wall art, a bookshelf and a dining table.

A few spots upgrade pieces you already have (the bed, the rug). Swap or put away a piece from
Inventory.

**3. Clothing at Threads is worn over your own avatar.** Threads sells:
- outfits and pieces: caps and hats, sunglasses, a backpack, a jacket, work wear such as a
  hi-vis vest and a Hartwell work shirt;
- **accessories:** realistic 3D items made with Studio's generator, like the other props;
- **shirts and pants:** these need flat clothing art (decision 2).

You wear them from Inventory (Wear / Take off), or at the dresser in your studio. "My own avatar"
always takes everything off. The server dresses you, so everyone sees it.

**4. Messages gets something to say.** Fixed texts from the people you work for and the shops,
with their portraits:
- a thank-you after a job, with the stars you got;
- "Mrs. Henderson told her neighbor about you" when a new customer opens;
- "New at Threads" and "New at Spoke & Pedal" when something goes on sale at your level;
- the Running Club reminder.

There are no new rewards in them and nothing for players to type, so nothing to filter.

**5. A reward about every 10 minutes, checked by a test.** A pure pacing model
(`Util/Pacing`, Lune-tested) follows a fresh player through the first 90 minutes using the real
job pay, XP and times. It shows where nothing new comes for more than 10 minutes. The item list
and levels are tuned until there's no such gap, and the Lune test then keeps it that way.

## Proposed catalog (draft values: the economy plan decides)

The roadmap says prices wait for your economy plan; these are placeholders to show the shape.
Most are $25 to $150 so they never compete with the Pro tools.

| Home (spot) | Level | Draft price |
|---|---|---|
| Houseplant set (wall shelf) | 2 | $40 |
| Wall art, 3 prints (wall) | 2 | $50 |
| Floor lamp (by the bed) | 3 | $60 |
| Coffee table (living area) | 3 | $80 |
| Armchair (window) | 4 | $120 |
| Sofa, 2 styles (sofa spot) | 5 | $200 |
| Bookshelf (wall) | 6 | $150 |
| Flat-screen TV and stand (TV spot) | 7 | $300 |
| Dining table for two (kitchen) | 8 | $180 |
| Bed upgrade (replaces the bed) | 9 | $250 |
| Area rug upgrade (replaces the rug) | 10 | $120 |

| Threads (wear) | Level | Draft price |
|---|---|---|
| Baseball cap, 3 colors | 2 | $25 |
| Sunglasses | 2 | $30 |
| Hi-vis work vest | 3 | $40 |
| Hartwell work shirt | 4 | $60 |
| Canvas backpack | 4 | $50 |
| Beanie | 5 | $35 |
| Denim jacket | 6 | $90 |
| Running shoes (Running Club look) | 6 | $70 |
| Wristwatch | 8 | $120 |
| Leather jacket | 10 | $200 |

That's about **$1,550 of home** and **$720 of clothing**. Each level from 2 to 10 then brings 1 to 4
cheap things to own, and level 10 is no longer empty. With the tools, that's more than a player
earns by level 10, so they choose what to buy first; the economy plan sets the final balance.

## Phases

| Phase | What |
|---|---|
| 7.1 | **Foundation and pacing:**<br>• The catalog entries in `Config/Items` (Furniture with a `spot`, Clothing and Accessory with where they're worn), all `available = false` at first.<br>• `Util/Pacing`: the fresh-player model and its 10-minute test.<br>• The studio's furniture spots, placed and named.<br>• No new save format: owning and "in use per slot" already work. |
| 7.2 | **Home:**<br>• The furniture models: realistic, Studio's generator, in proportion with the studio.<br>• Your own furniture on your screen, put in its spot as soon as it's bought.<br>• Shopping's Home tab.<br>• Inventory: swap or put away.<br>• The level-up card announces each piece. |
| 7.3 | **Threads:**<br>• The clothing and accessory models.<br>• The Threads counter: the same Shopping purchase, like Spoke & Pedal's.<br>• The Clothing and Accessories tabs.<br>• Wear and Take off in Inventory, and at the studio's dresser.<br>• "My own avatar".<br>• Everyone sees what you wear.<br>• Clothing doesn't change on jobs: tools are still held. |
| 7.4 | **Messages:**<br>• The app (level 5): conversations by person, with portraits and badges.<br>• The texts for thank-yous, new customers, shop news and the Running Club.<br>• Saved, so a missed text is still there after rejoining. |
| 7.5 | **Testing and closeout:**<br>• Lune and Studio tests.<br>• The success measure: a fresh save played for real for 30 minutes, with the pacing model for the rest.<br>• Two players (each sees their own home and the other's clothes).<br>• A phone check.<br>• The master checklist and the docs. |

## What doesn't change

- pay, XP, skill XP, tips, stars and reputation;
- job rules and times;
- customers and portraits (Messages uses the existing portraits);
- the world's layout outside the studio's furniture spots, lighting and shadows;
- StreamingEnabled;
- Fitness and the bicycle;
- no Robux items (the `currency` field stays ready).

Furniture and clothing are cosmetic: they don't raise pay or speed.

## Your decisions

1. **Your home:**
   - **(a)** your furniture on your own screen in the shared studio (recommended now);
   - **(b)** a private copy of the studio per player behind the front door (more work; better
     later for visiting and bigger homes).
2. **Clothing:**
   - **(a)** 3D accessories made with Studio's generator, plus shirts and pants from flat
     clothing art you approve or provide (recommended);
   - **(b)** accessories only for now;
   - **(c)** items from Roblox's catalog. Not recommended: they aren't ours, and they can be
     removed from the catalog.
3. **Furniture placement:**
   - **(a)** fixed spots with 2 or 3 styles each (recommended);
   - **(b)** free placement.
4. **Prices and levels:**
   - **(a)** use the draft table for now and replace it when your economy plan is ready;
   - **(b)** wait for the economy plan before 7.1.
5. **Messages:**
   - the four kinds above (thank-yous, new customers, shop news, the Running Club);
   - should job offers stay on Grind Line only? Recommended: yes.
6. **Cosmetic only:**
   - confirm that furniture and clothing give no bonuses;
   - or name one you want (for example, a comfier bed later).
7. **Robux:**
   - none in Milestone 7 (recommended);
   - or pick items to sell for Robux. That also needs Roblox's purchase flow.
