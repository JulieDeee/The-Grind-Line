# Milestone 7: Lifestyle, apartments and clothing (development plan, draft for review)

Status: **draft 2, not approved** (2026-12-12). Revised with your additions: a Home app,
permanent ownership, private homes later, purchases from level 2, clothing that keeps your avatar,
a real level 10, and Messages that can grow. Nothing here is built. Implementation starts only
once the decisions, the catalog, the prices and the phases are final.

The roadmap row ([MAPLEWOOD_ROADMAP.md](../world/MAPLEWOOD_ROADMAP.md), row 7):
- the apartment's empty furniture spots can be bought and filled;
- clothing at Threads;
- a reward about every 10 minutes, with Messages (level 5) given something to do.

**Success measure:** a fresh player sees something new they own or unlocked about every 10
minutes.

**Tag:** `checkpoint-lifestyle`, once its tests pass.

Milestone 6 is approved as development complete (2026-12-12). Its open checks (two players, the
published game, phones) carry on alongside this.

## Ground rules (yours, 2026-12-12)

- **Optional:** lifestyle purchases never restrict career progression. No job, level, app,
  event or tool needs a piece of furniture or clothing. A player who buys none of it reaches every
  career unlock at the same time as one who buys all of it, and a Lune test checks that.
- **Permanent:** furniture and clothing are yours for good once bought. They don't wear out, get
  used up, cost upkeep or disappear. Putting a piece away keeps it.
- **Affordable from level 2:** the first pieces cost less than one job pays.
- **Your avatar stays yours:** clothing is worn over your own avatar. Your face, skin, body,
  hair and anything you didn't choose to change stay as they are, and "My own avatar" takes all of
  it off in one tap.
- **Cosmetic:** nothing raises pay, XP, speed or stars (decision 6).

## What's already in place

| Piece | Where | State |
|---|---|---|
| Your studio | `Workspace.Map.Apartment.StudioUnit` (unit 1A) | 56 × 36 studs. Furnished with a rug, kitchenette, plant, desk, bed and dresser. Two spots marked on the floor for later: `TVSlot` and `SofaSlot`. **Every player shares this one studio and spawns in it** (AUDIT.md). |
| Upstairs and next door | 1B, 2B (furnished), 2A (Mr. Davis) | Job sites (house cleaning). Not homes for players. |
| Threads | `Workspace.MainStreet.Clothing` | A finished storefront with racks and mannequins, and a counter purchase point (`ShopId = Clothing`, `Purpose = Checkout`). Nothing to buy; used for the Threads jobs. |
| Shopping | `ShopApps`, `Config/Items` | Tabs for Clothing, Accessories and Home already exist and say "Coming soon". The catalog already has the `Clothing`, `Accessory` and `Furniture` categories, Bank labels ("Clothing Purchase", "Furniture Purchase") and a `currency` field for Robux items later. |
| Buying and owning | `InventoryService.buy`, `Data/Inventory` | One server purchase: level, cash and "already owned" checks, payment, ownership and the Bank entry in one save update. Owned for good, as the bicycle is. "In use per slot" already works for any item. |
| Level-up card and badges | `Util/Unlocks`, `UnlockController` | Announces anything on sale at its level, with price and "$N more to go", and once to players already past it. New items join it by being on sale. |
| Messages | `Config/Apps` | Level 5, "Coming soon". |
| Skills | `Config/Skills`, `Config/Apps` | Since C1, every finished job saves skill experience and a work record per skill (jobs finished, average quality, recent quality, perfect jobs). No skill levels yet. The Skills app is level 10, "Coming soon". |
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

From pay and XP, a player earns roughly **$3,000 by level 10**, and the tools and bike on sale
already cost $3,200 together. So:
- between level-ups there's often nothing new to own;
- level 10 gives nothing;
- lifestyle pieces must be cheap enough never to compete with the tools that raise pay.

## The approach (recommended)

**1. The Home app (new, level 2).** Your place on the phone:
- **My home:** the studio's spots, each showing what's in it, what you own for it and what's on
  sale. Swap a piece, put it away or take it out again.
- **Decorations:** smaller things that don't take a spot (plants, prints, a clock), up to a few
  per wall or shelf.
- **Properties:** your studio now. Later homes (the private home, bigger places) are listed here
  when they exist, and moving between them is done here.
- A link to Shopping's Home tab, and "Directions home".

Inventory keeps the tools. It gains a **Wardrobe** tab for clothing: wear, take off, and "My own
avatar". The Garage keeps vehicles. So each kind of thing you own has one home on the phone.

**2. Your home on your screen now, saved so it can move into a private home later.** Furniture
you buy appears in the studio on your own screen. Each player sees their own home where they live.
This works on a 36-player server with no extra copies of the room. The catch: two players in the
studio see different furniture and walk through each other's.

What you own and where it stands is saved **by home**, for example "studio 1A: sofa spot →
Linen Sofa". A later private home reads the same layout. Nothing you buy now is lost or redone
when private homes come.

**3. Private homes with friends: a later milestone, planned for now.** A private copy of your home
behind the front door, which you can invite friends into, needs the server to build each
player's home so visitors see the owner's furniture. With StreamingEnabled off, every copy is sent
to every player's device. That's a memory cost on phones, to be measured before choosing how
(build a copy only while someone's inside, or revisit streaming). So it gets its own milestone,
with the Home app's Properties tab and the saved layouts already ready for it.

**4. Furniture in fixed spots.** Each spot takes one piece, with 2 or 3 styles to choose from,
and it appears there at once. There's no free dragging, which is hard on phones and easy to
break. The studio gets about 8 spots:
- the two already marked (TV, sofa);
- a coffee table, an armchair, a floor lamp, a bookshelf, a dining table and a side table.

Two upgrades replace pieces you have (the bed, the rug), and a few decoration places hold small
things.

**5. Clothing that keeps your avatar.** Threads sells:
- **3D accessories worn on top:** caps, a beanie, sunglasses, a backpack, a wristwatch, a work
  vest. Realistic, made with Studio's generator like the other props. They add to your look and
  replace nothing.
- **Shirts, jackets and pants (if you choose them, decision 2):** these replace only that piece
  of your avatar while worn, and only when you put them on.

Your face, skin, body shape, hair and your own accessories stay. If a hat would clash with your
own hat, both stay on; it's your choice what to take off. The server dresses you, so everyone sees
it. Tools are still held on jobs.

**6. Messages that can grow.** Each message has a kind, a sender (with their portrait), the text,
and an optional button (Open an app, Directions). Milestone 7 sends four kinds:
- **thank-yous** after a job, with the stars you got;
- **new customers:** "Mrs. Henderson told her neighbor about you";
- **shop news:** "New at Threads" when something goes on sale at your level;
- **community events:** the Running Club, and later events on the same scheduler.

Later milestones add more kinds without changing the app: **career opportunities** (Milestone 9:
certifications, career steps), **business opportunities** (premises, contracts) and **properties**
(a home for sale). Only fixed texts written by the game, nothing players type, so nothing to
filter. Job offers stay on Grind Line.

**7. A real level 10.** Level 10 is the end of Maplewood's first chapter, so it should feel like
one:
- **The Skills app opens.** It shows each skill's experience and work record from every job
  you've done: jobs finished, average quality, perfect jobs. That's your real history, already
  saved. Skill levels and certifications stay Milestone 9's (they need their own curve, for your
  approval), so the app says what's coming.
- **A "Maplewood Professional" card:** your career so far (jobs done, money earned, stars, your
  best skill), then what's next.
- **A message** from the Community Center about the careers to come.
- **The last lifestyle pieces**, and a free commemorative piece, a Maplewood Professional cap,
  given rather than bought (decision 9).

Pay, XP and job rules don't change.

**8. A reward about every 10 minutes, checked by a test.** A pure pacing model (`Util/Pacing`,
Lune-tested) follows a fresh player through the first 90 minutes using the real job pay, XP and
times. It checks two things:
- **no gap:** nothing new comes for more than 10 minutes nowhere in those 90 minutes;
- **optional:** a player who buys no lifestyle pieces reaches every career unlock at the same time.

## Proposed catalog (draft values: the economy plan decides)

Placeholders to show the shape. The first pieces cost less than one job pays ($45 to $75 at levels
1 and 2). Each piece costs less than the Pro tool that opens at the same level, where there is
one.

| Home | Where | Level | Draft price |
|---|---|---|---|
| Potted plant | decoration | 2 | $25 |
| Framed prints, 3 styles | decoration | 2 | $40 |
| Floor lamp | spot | 3 | $60 |
| Coffee table, 2 styles | spot | 3 | $80 |
| Side table and lamp | spot | 4 | $70 |
| Armchair, 2 styles | spot | 4 | $120 |
| Sofa, 3 styles | spot | 5 | $200 |
| Bookshelf | spot | 6 | $150 |
| Wall clock | decoration | 6 | $45 |
| Flat-screen TV and stand | spot | 7 | $300 |
| Dining table for two | spot | 8 | $180 |
| Bed upgrade, 2 styles | replaces the bed | 9 | $250 |
| Area rug upgrade | replaces the rug | 10 | $120 |

| Threads | Kind | Level | Draft price |
|---|---|---|---|
| Baseball cap, 3 colors | accessory | 2 | $25 |
| Sunglasses | accessory | 2 | $30 |
| Hi-vis work vest | accessory | 3 | $40 |
| Canvas backpack | accessory | 4 | $50 |
| Hartwell work shirt | shirt (decision 2) | 4 | $60 |
| Beanie | accessory | 5 | $35 |
| Running shoes look | pants and shoes (decision 2) | 6 | $70 |
| Denim jacket | shirt (decision 2) | 6 | $90 |
| Wristwatch | accessory | 8 | $120 |
| Leather jacket | shirt (decision 2) | 10 | $200 |
| Maplewood Professional cap | accessory, free at level 10 | 10 | given |

That's about **$1,640 of home** and **$720 of clothing**. Each level from 2 to 10 brings 1 to 4
cheap things, and level 10 brings the Skills app and the professional card. With the tools, it's
more than a player earns by level 10, so they choose what comes first; the tools still pay for
themselves and the lifestyle pieces never block anything.

## Phases

| Phase | What |
|---|---|
| 7.1 | **Foundation and pacing:**<br>• The catalog entries in `Config/Items`, all `available = false` at first: Furniture with its spot or decoration place; Clothing and Accessory with where they're worn.<br>• The saved home layout, by home.<br>• `Util/Pacing` and its two tests (no gap over 10 minutes; career unlocks unaffected).<br>• The studio's spots and decoration places, placed and named.<br>• The Messages data: kinds, senders, buttons, saved. |
| 7.2 | **Home:**<br>• The furniture and decoration models: realistic, Studio's generator, in proportion with the studio.<br>• Your own home on your screen, each piece in its spot as soon as it's bought.<br>• The Home app: My home, Decorations, Properties.<br>• Shopping's Home tab.<br>• The level-up card announces each piece. |
| 7.3 | **Threads and the wardrobe:**<br>• The clothing and accessory models.<br>• The Threads counter: the same Shopping purchase, like Spoke & Pedal's.<br>• The Clothing and Accessories tabs.<br>• Inventory's Wardrobe: wear, take off, "My own avatar".<br>• The studio's dresser opens the Wardrobe.<br>• Everyone sees what you wear.<br>• Checked on several avatar shapes (R15 sizes, R6). |
| 7.4 | **Messages:**<br>• The app (level 5): conversations by sender, portraits, badges, buttons.<br>• The four kinds: thank-yous, new customers, shop news, community events.<br>• Saved, so a missed message is still there after rejoining. |
| 7.5 | **Level 10:**<br>• The Skills app: experience and work record per skill.<br>• The Maplewood Professional card and the Community Center message.<br>• The commemorative cap. |
| 7.6 | **Testing and closeout:**<br>• Lune and Studio tests.<br>• The success measure: a fresh save played for real for 30 minutes, with the pacing model for the rest.<br>• Two players: each sees their own home and the other's clothes.<br>• A phone check.<br>• The master checklist and the docs. |

## Later (not in Milestone 7)

- Private homes with friends invited in (approach 3), and more properties in the Home app.
- Skill levels, certifications and career steps (Milestone 9), and their messages.
- Business opportunities and their messages.
- Robux items (the `currency` field stays ready).

## What doesn't change

- pay, XP, skill XP, tips, stars and reputation;
- job rules and times;
- customers and portraits (Messages uses the existing portraits);
- the world's layout outside the studio's spots, lighting and shadows (tree shadows stay on);
- StreamingEnabled;
- Fitness, the bicycle and the Garage;
- the tools' prices and levels.

## Your decisions

1. **Your home now:**
   - **(a)** your own furniture on your own screen in the shared studio, saved by home so it moves
     into a private home later (recommended);
   - **(b)** private homes now. Bigger work, and the phone memory question in approach 3 comes
     first.
2. **Clothing:**
   - **(a)** 3D accessories on top, plus shirts, jackets and pants that replace only that piece
     while worn. Their flat clothing art is made for the game and approved by you (recommended);
   - **(b)** accessories only for now: nothing of your avatar is ever replaced;
   - **(c)** items from Roblox's catalog. Not recommended: they aren't ours, and they can be
     removed from the catalog.
3. **Furniture placement:**
   - **(a)** fixed spots with 2 or 3 styles each, plus small decoration places (recommended);
   - **(b)** free placement.
4. **Prices and levels:**
   - **(a)** use the draft tables for now and replace them when your economy plan is ready;
   - **(b)** finalize them now, before 7.1, with any changes you want;
   - **(c)** wait for the economy plan before 7.1.
5. **Messages:**
   - the four kinds now (thank-yous, new customers, shop news, community events);
   - career, business and property kinds later;
   - job offers stay on Grind Line (recommended).
6. **Cosmetic only:**
   - confirm that furniture and clothing give no bonuses (recommended);
   - or name one you want.
7. **Robux:**
   - none in Milestone 7 (recommended);
   - or pick items to sell for Robux. That also needs Roblox's purchase flow.

**From your additions:**

8. **The Home app:**
   - level 2, with My home, Decorations and Properties;
   - clothing in Inventory's new Wardrobe tab (recommended);
   - or should the Wardrobe be inside the Home app?
9. **Level 10:**
   - the Skills app (experience and work records, no skill levels yet);
   - the Maplewood Professional card and message;
   - a free commemorative cap (recommended);
   - or bring skill levels forward from Milestone 9 (needs a level curve approved first).
10. **The phases:** the six above in that order, each tested, documented, saved and committed, then
    reviewed by you.
