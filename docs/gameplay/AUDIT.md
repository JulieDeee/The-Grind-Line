# Gameplay audit (2026-12-09)

What The Grind Line's gameplay code does today, before the progression and economy design.
Nothing was changed for this audit. Ratings:

- **Working**: built, connected end to end, and used in play.
- **Partial**: some of it exists (data, UI or world art) but it doesn't work yet as a feature.
- **Not built**: no code for it.

## Summary

| System | Status | In one line |
|---|---|---|
| Starting cash | Working | $0 |
| Jobs and payouts | Working | 3 jobs: Garden Cleanup $50, Lawn Mowing $75, Car Wash $100 |
| XP per job | Working | 25 / 35 / 45 |
| Level curve | Working | 1,345 XP total to reach level 10 |
| Maximum level | Working | 10 (XP keeps counting after that, but nothing uses it) |
| Reputation stars | Partial | +1 per finished job works; there's no way for a player to lose a star |
| Incoming calls | Working | Timed calls from 8 customers, gated by stars |
| Job completion | Working | Clear 85–100% of each step's spots, and at least 30–35 s of work |
| Job time limit | Not built | In the config (3× estimated time), never enforced |
| Quitting a job | Not built | The phone says "Quitting a job costs one" star, but there's no quit button (Studio dev panel only) |
| Tools during jobs | Working | Mower, trowel, rake, watering can, hose, sponge, cloth: handed out and visible to everyone |
| Equipment upgrades | Partial | 3 items with prices in config; no shop, no buying, no speed effect |
| Bicycle | Partial | Priced in config ($300, level 3, 1.6× speed); no buying, no riding. Bikes in Spoke & Pedal are decoration |
| Clothing | Not built | Threads storefront is decoration; no items, prices or wardrobe |
| Apartment | Partial | You spawn in your studio (unit 1A); empty furniture slots marked on the floor, nothing to buy |
| Inventory | Partial | A saved list of owned items exists, but nothing ever adds to it or reads it |
| Saving | Working | ProfileStore with session locking, versioned data and migrations |
| Multiplayer | Working | Site reservation, everyone sees everyone's work and tools |
| Level-based unlocks | Partial | Only phone app icons are locked by level, and the 4 locked apps have no screens |

## Economy

### Starting cash
$0 (`src/server/Data/Template.luau`). A new player earns their first $50 from Mrs. Henderson's garden.

### Jobs (`src/shared/Config/Jobs.luau`)

| Job | Pay | XP | Steps | Est. time (shown on call) | Minimum time | Must clear |
|---|---|---|---|---|---|---|
| Garden Cleanup | $50 | 25 | pull weeds, rake leaves, plant flowers, water flowers | 90 s | 30 s | 85% of weeds and leaves; 100% of planting and watering |
| Lawn Mowing | $75 | 35 | mow the lawn | 90 s | 30 s | 85% |
| Car Wash | $100 | 45 | scrub the mud, rinse the soap, polish dry | 120 s | 35 s | 85% of each |

- Pay and XP are fixed per job type. Nothing changes them: no tips, no bonuses, no house size, no star rating, no level.
- Every job pays to the Bank app (last 25 payments are saved) and counts toward lifetime earnings.
- Per minute of work, assuming the estimated times: gardening $33/min, mowing $50/min, car wash $50/min. Walking to the job and back adds roughly a minute (the map keeps every site within 25 s of the spawn).

### Spending
`EconomyService.trySpend` exists and works (takes cash only if the player has enough, and logs it in the Bank). **Nothing calls it.** There is nothing to spend money on in the game yet.

## Progression

### XP and levels (`src/shared/Config/Levels.luau`)

| Level | XP for this level | Total XP to reach it | Jobs at ~35 XP (mixed) |
|---|---|---|---|
| 1 → 2 | 25 | 25 | 1 |
| 2 → 3 | 60 | 85 | 3 |
| 3 → 4 | 90 | 175 | 5 |
| 4 → 5 | 120 | 295 | 9 |
| 5 → 6 | 150 | 445 | 13 |
| 6 → 7 | 180 | 625 | 18 |
| 7 → 8 | 210 | 835 | 24 |
| 8 → 9 | 240 | 1,075 | 31 |
| 9 → 10 | 270 | 1,345 | 39 |

- **Max level: 10.** At 10, XP still adds up, but the bar shows "max" and nothing uses the extra XP.
- Only total XP is saved; the level is always worked out from it, so the curve can be changed later without fixing anyone's save.
- Level-up: the HUD shows a level-up banner on the job-finished card. Nothing else happens on a level-up.

### Reputation stars (`src/shared/Config/Reputation.luau`, `ReputationService`)

| Event | Stars | Built? |
|---|---|---|
| Job finished | +1 | Yes |
| Accepted, then quit | −1 | Rule exists; **no quit button** for players |
| Accepted, then out of time | −1 | Rule exists; **no time limit** is enforced |
| Declined or missed call | 0 | Yes |
| Left the game mid-job | 0 | Yes (on purpose) |

- Stars never go below 0 and have no upper limit. In practice they equal "jobs finished".
- What stars do: they decide which customers call you (below). Nothing else.
- Planned in the design brief but not built: customer reviews, a time-out countdown (the config has a 60 s warning setting), a quit confirmation.

### Level-based unlocks (`src/shared/Config/Apps.luau`)

| Level | Unlocks | Works? |
|---|---|---|
| 1 | Grind Line (calls), Bank, Maps, Contacts apps | Yes |
| 5 | Messages app | Locked icon only; no screen |
| 6 | Shopping app | Locked icon only; no screen |
| 8 | Garage app | Locked icon only; no screen |
| 10 | Skills app | Locked icon only; no screen |

Items also list a required level (gloves 2, bicycle and wide-deck mower 3, detailing kit 4), but nothing checks it because there's no shop yet. Jobs and customers aren't level-gated, only star-gated.

## Calls and jobs

### Customers (`src/shared/Config/NPCs.luau`): one per house

| Customer | House | Jobs | Stars needed |
|---|---|---|---|
| Mrs. Henderson | 16 Oak Ln | Gardening | 0 |
| Mr. Brooks | 18 Oak Ln | Gardening | 0 |
| Ms. Rivera | 3 Birch Ct | Gardening | 0 |
| Mr. Alvarez | 12 Oak Ln | Lawn Mowing | 1 |
| Mr. Nguyen | 5 Birch Ct | Lawn Mowing | 1 |
| Mrs. Grant | 7 Birch Ct | Lawn Mowing or Gardening | 2 |
| Priya Shah | 14 Oak Ln | Car Wash | 3 |
| Ms. Kim | 9 Birch Ct | Car Wash | 3 |

So a new player gardens first, can be offered mowing after 1 finished job, and car washes after 3.
Priya has a "referred by Henderson" field that nothing reads; she unlocks by stars like everyone else.

### How calls come in (`CallService`, `src/shared/Config/Calls.luau`): Working

- First call 10 s after joining. Since 2026-12-11 even a brand-new player's first call is picked like any other, from whoever has starter work free (it used to always be Mrs. Henderson's garden).
- A call rings for 12 s. Accept → the job starts. Decline → next call in 20 s, no penalty. Missed → next call in 45 s.
- After a job ends (finished or not), the next call comes 5–12 s later.
- Who calls: a random customer whose star requirement you meet and whose job site is free, never the same caller twice in a row if anyone else can call. If a customer offers two jobs (Mrs. Grant), one is picked at random.
- One job at a time; no calls ring during a job.
- A missed or declined call can be called back once from Recent calls. Recent calls last for the session only.
- There's no choice of job: you take or decline whatever rings. There's no job board.

### Doing a job (`JobService`, `WorkController`): Working

1. Accept → the site is reserved for you. A gold trail and pin lead you there (`NavigationController`).
2. Arrive within 6 studs of the site → work starts and you're handed the first step's tool.
3. Walk over spots to clear them (weeds, leaves, grass, mud...). The client clears them instantly; the server checks each one: right step, not already done, you're near it, and not faster than the step allows (anti-cheat).
4. When a step has enough, its leftovers tidy away and the next step's tool is handed over.
5. After the last step, and once the job's minimum time has passed, the job completes: pay, XP, +1 star, the reward card with flying coins.
- Finished gardens stay planted until the next gardening job at that house (not saved between servers).
- Grass, mud and suds reset 8 s after a job.

### Tools during jobs (`EquipmentService`): Working
Mower (pushed, engine sound matches speed), trowel, rake, watering can, hose (spraying), sponge and cloth. Built on the server and welded to the character, so other players see them. They're taken away when the job ends. They don't change walking speed. Every player gets the same tools; there are no tool tiers.

### Equipment upgrades (`src/shared/Config/Items.luau`): Partial (data only)

| Item | Price | Level | Effect (planned) |
|---|---|---|---|
| Pro Garden Gloves | $150 | 2 | 20% faster gardening |
| Wide-Deck Mower | $250 | 3 | 20% faster mowing |
| Detailing Kit | $200 | 4 | 20% faster car wash |

No shop, no buying, and the speed bonus isn't applied anywhere. Jobs have a "required item" field (the call card shows "No gear" for all three), but no job uses it.

## Transport

- **Walking: Working.** Roblox's default walk speed (16); nothing changes it. The map is built so every job is within 25 s on foot from the apartment.
- **Bicycle: Partial (data and decoration).** Cruiser Bicycle, $300, level 3, 1.6× speed in `Items`. Spoke & Pedal on Main Street has bikes in the window and a rack outside, but there's no purchase, no riding, no bike in the world for the player, and the Garage app (level 8) has no screen.
- No other vehicles.

## Clothing: Not built
Threads (the clothing store on Main Street) is a finished storefront with nothing behind it: no clothing items, prices, purchase flow or wardrobe. Players wear their own Roblox avatar.

## Apartment: Partial
- **Working:** every player spawns in the ground-floor studio (unit 1A) of Maplewood Apartments, beside the bed and facing the door. The doors open and close (`DoorService`). The Maps app lists it as "Your studio, unit 1A".
- **Partial:** the studio has furniture and a set of empty "furniture slots" marked on the floor for future purchases (the TV stand among them).
- **Not built:** buying or placing furniture, upgrading to a bigger home, a home per player (everyone shares the same studio and spawn), anything to do at home (rest, storage, wardrobe).

## Inventory: Partial
The save has `Inventory.Items` (owned item ids), but nothing ever adds to it or reads it, and there's no inventory screen. The save also has a `Contacts` table (customer unlocked and jobs done per customer) that nothing writes to; the Contacts app works it out from stars instead.

## Saving and persistence: Working
- ProfileStore with session locking (one server at a time owns a save) and auto-save. Save on leave.
- If a save can't load, the player is kicked rather than playing on blank data (protects real saves). Data saved by a newer server version is never touched by an older one.
- Versioned data with a migration system (`src/server/Data/Migrations.luau`, version 1 now, tested with Lune).
- **Saved:** cash, total XP, stars, stats (jobs finished, jobs not finished, lifetime earnings), the last 25 Bank payments, the Vibrate setting, first and last join time, the (unused) inventory and contacts.
- **Not saved:** recent calls, the active job (leaving mid-job ends it with no penalty), finished gardens.
- In Studio, without API access turned on, saves go to a temporary store that resets after each test (the console warning about DataStore is this).

## Multiplayer: Working
- Any number of players on the server; each has their own calls, cash, level and stars.
- A job site is reserved from the moment its customer calls until the job ends, so two players never get the same lawn. Calls skip customers whose sites are taken (3 gardening customers at 0 stars, so several new players can work at once).
- Everyone sees everyone's work as it happens (grass going down, weeds pulled, flowers planted, the car getting clean) and their tools. Players who join late see work in progress and kept gardens.
- The server checks every cleared spot (distance, speed, step), and pay and XP only come from server config.
- Not built: anything players do together: co-op jobs, trading, chat features, a leaderboard, parties.

## Studio-only test tools
A dev panel (Studio only, does nothing live) with: Ring now, Finish job (pay, XP, +1 star), Job not finished (−1 star), Reset my data.

## Gaps worth deciding first
1. **Nothing to spend money on.** Cash only goes up. The shop, bicycle, equipment, furniture and clothing all need a purchase flow (`trySpend` is ready).
2. **Stars only go up.** No quit button and no time limit means there's no way to lose a star, so stars and "jobs finished" are the same number.
3. **Levels unlock nothing playable.** Level 10 comes at about 39 jobs (~90 minutes) and only opens phone icons with no screens.
4. **Pay is flat.** No tips, ratings, bonuses or bigger houses paying more; car wash and mowing pay the same per minute.
5. **Unused saved fields** (`Inventory`, `Contacts`) and config fields (`requiredItem`, `jobSpeedBonus`, `speedMultiplier`, `unlockedByReferralFrom`, `TIME_LIMIT_MULTIPLIER`) are already there to build on.
