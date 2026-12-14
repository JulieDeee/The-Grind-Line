# Maplewood roadmap

The aim is to finish Maplewood (Phase 1, levels 1–10) as a real-looking neighborhood and bring the career loop to life: answer calls, do jobs, earn, buy upgrades, see your life improve.

**The long view (2026-12-12):** The Grind Line launches publicly at **Level 30**, not after Maplewood. The three launch districts are Maplewood (1–10), Westbridge (11–20) and Brookhaven (21–30); Belmont and Rosewood Hills are reserved for later. Districts, systems, pacing targets and the launch readiness list are in [MASTER_DEVELOPMENT_ROADMAP.md](MASTER_DEVELOPMENT_ROADMAP.md). Maplewood is the introduction to the game, and its checkpoint marks the first district done, not a public release.

How we work:
- Each district is built with the best methods from [TECHNIQUES.md](TECHNIQUES.md) and the parts in [ASSET_LIBRARY.md](ASSET_LIBRARY.md).
- Anything "good enough for now" goes in [UPGRADE_BACKLOG.md](UPGRADE_BACKLOG.md).
- At the end of each milestone, all tests must pass. Then the place is saved, committed and tagged `checkpoint-<name>`.

## Already working (Days 1–10)

- Saving player data.
- The phone with the Grind Line, Bank, Maps and Contacts apps.
- Job calls from eight neighbors. Who can call depends on reputation stars (0 to 3). Referrals are not built: Priya Shah has a "referred by Mrs. Henderson" field, but nothing reads it.
- Directions to the job.
- Three jobs: lawn mowing, gardening and the car wash.
- Pay, XP and levels.
- Reputation stars: +1 for each finished job; declined, missed and disconnected jobs cost nothing. The -1 star rule for quitting or running out of time is in the config, but players have no quit button (only the Studio dev panel can end a job unfinished) and no job time limit is enforced, so stars only go up.
- Visible job equipment.
- The benchmark house, as the art standard. Checkpoint `checkpoint-benchmark-house`.
- Milestone 1 done (2026-12-09): the 8 Maplewood houses, as three designs in eight colors, with garages and 2 to 5 trees each. Checkpoint `checkpoint-maplewood-houses`.
- Milestone 2 started (2026-12-09): Main Street storefronts (Maple Market, Spoke & Pedal, Threads) with working doors, lit interiors and a purchase point at each counter. Checkpoint `checkpoint-maplewood-storefronts`.
- Main Street dressing and road (2026-12-09): window glow, larger signs, sidewalk joints, streetlights, gardens between shops, textured asphalt, crosswalks, stop lines, double yellow lines and parking bays. Checkpoints `checkpoint-mainstreet-dressing`, `checkpoint-maplewood-road`.
- Apartment exterior (2026-12-09): two-story sage building with a front gable, gabled porch three steps up, sign, window boxes and flower beds, around the existing studio. Checkpoint `checkpoint-maplewood-apartment`.
- Park and skyline (2026-12-09): Maplewood Park rebuilt (paved promenade, stone fountain plaza, loop path, gazebo, natural beds of realistic flowers, benches, black lamps, framed sign) and a new distant city of 89 varied buildings with a signature tower at the end of Maple Ave. Checkpoint `checkpoint-maplewood-park-skyline`.
- Milestone 2 done (2026-12-09): the Community Center (a brick civic building facing Maple Ave with a white columned portico, cupola and clock, a lobby with the City Contracts & Permits desk and a Career Opportunities board, a Training Center and a Certification Office, all with marked spots for those future services) and a small fenced playground in Maplewood Park. Checkpoint `checkpoint-maplewood-world`.

## Planned for Days 1–10 but not built yet

Found in the gameplay audit ([docs/gameplay/AUDIT.md](../gameplay/AUDIT.md), 2026-12-09). These wait for the progression and economy plan:

- **Job time limit:** `Reputation.TIME_LIMIT_MULTIPLIER` (3 times the estimated time) and the 60-second countdown setting exist in the config, but nothing enforces or shows them.
- **Quitting a job:** the phone says quitting costs a star, but there is no quit button or quit confirmation for players.
- **Customer reviews:** not built.
- **Referrals:** `unlockedByReferralFrom` is in the customer data but unused; customers unlock by stars only.

## Before Milestone 3

The owner is writing the full gameplay progression and economy plan: new job types and mechanics, pay and XP, level unlocks, equipment and transport prices, ratings, tips and referrals, the phone apps, clothing and apartment customization, reward frequency, career progression and monetization. No new economic values or progression changes go in until that plan is approved. The prices and bonuses in the milestones below are the old draft values.

The job and economy part of that plan was approved on 2026-12-09 and built as Milestone 3, the job expansion (below). The Milestone 5 shop catalog was approved on 2026-12-11, replacing the old draft prices and bonuses. (Living Maplewood was added as Milestone 4 on 2026-12-10, and the milestones after it moved down one.)

## Milestones

| # | Milestone | Done when | Checkpoint |
|---|---|---|---|
| 1 | **Maplewood houses.** The 8 lots on Oak Ln and Birch Ct rebuilt with the kit, as a repeating pattern of **3 house designs** (the two-story colonial, a one-story ranch with a garage, and a Cape Cod with dormers). A design that repeats gets a different color each time, so no two houses match. Planting: a random 2 to 5 trees per property, front and back yard together, plus one small bed or a few shrubs. Not the benchmark's full garden. They keep the job sites, driveways, mailboxes and house numbers. | Every job still works on every lot, and the street matches the benchmark from a three-quarter view. | `checkpoint-maplewood-houses` |
| 2 | **Streets and public spaces.** Curbs, crosswalks, streetlights and street trees. Real storefronts for the Grocery and Bike Shop. The park (paths, fountain, playground; the fountain is the park's water feature, so no pond). The apartment exterior. The Community Center. A backdrop skyline. | You can walk the whole neighborhood with no greybox in view. | `checkpoint-maplewood-world` |
| 3 | **Job expansion.** Ten jobs instead of three (plus the group dog walk, added after the checkpoint) (dog walking, window cleaning, grocery delivery, leaf blowing, house cleaning, fence painting and pressure washing join garden cleanup, mowing and the car wash), level gates, job-first calls, quality and tips, quitting, reservations, the reward card and job sounds. See [docs/gameplay/JOB_EXPANSION_REVIEW.md](../gameplay/JOB_EXPANSION_REVIEW.md). | Every job can be called, worked, paid and tipped, and the first three still work. | `checkpoint-maplewood-job-expansion` |
| 4 | **Living Maplewood.** The neighborhood feels lived in. 4A: the 16 customers as physical characters, starting with a Mrs. Henderson prototype (proposal: [LIVING_MAPLEWOOD_4A_PROPOSAL.md](LIVING_MAPLEWOOD_4A_PROPOSAL.md); standard: [CHARACTER_STANDARD.md](CHARACTER_STANDARD.md)). The prototype was built and approved on 2026-12-10 ([characters/HENDERSON.md](characters/HENDERSON.md)), followed by a performance test ([NPC_PERFORMANCE_TEST.md](NPC_PERFORMANCE_TEST.md)) and the other 15 the same day ([characters/CUSTOMERS.md](characters/CUSTOMERS.md)): 4A is complete, all 16 living their routines and keeping clear of jobs at their properties. Each screen draws the nearest residents within a distance and count that step down when its frames run slow, builds at most one body a frame, reuses bodies and updates distant ones less often. 4B: neighborhood pedestrians, built 2026-12-10 ([characters/PEDESTRIANS.md](characters/PEDESTRIANS.md)): 11 people at a time (strollers, dog walkers with their own dogs, joggers and window shoppers) from a library of 10 bodies, walking the sidewalks and park paths, crossing only at the crosswalks after looking both ways, and keeping clear of jobs, customers and players. 4C: vehicle traffic, built 2026-12-10 ([TRAFFIC.md](TRAFFIC.md)): 5 vehicles at a time (sedans, SUVs, pickups and delivery vans in seven colors) driving Main St, Maple Ave and Birch Ct on the right, stopping at the all-way stop, giving way at Birch Ct, signaling and turning, stopping for anyone on the five crosswalks and for players in the road (then easing past at walking pace), never colliding with or penalizing anyone and never touching job cars or driveways. The server plans every move and each screen draws it, with no physics. 4D: active businesses and public spaces, built 2026-12-10 ([BUSINESSES.md](BUSINESSES.md)): Mr. Russo, Mr. Cooper and Miss Harper work inside their shops, mostly at the till behind the counter; 3 of the 11 pedestrians are now shoppers who walk in through doors that open for them, browse the displays, now and then step up to the counter, and leave; Mr. Collins greets visitors at reception in the Community Center lobby, where visitors read the boards; and people stop to sit on the park and Community Center benches. No new bodies or people, nothing to buy yet, and no one ever stands on a counter, purchase point, service point or display. 4E: environmental atmosphere, built 2026-12-10 ([ATMOSPHERE.md](ATMOSPHERE.md)): a quiet outdoor sound of the small town with leaves in the wind (more in the park), the fountain heard from where it stands, a few birds singing now and then from a nearby tree, a quiet room sound inside each shop, the Community Center and the homes (with the outdoors muffled), and footsteps that change with the ground; all of it fades between places and dips while the phone rings or the cash sound plays. Water now pours over the fountain's bowls, the lawn grass bends in a light breeze, the nearest trees sway a little, and seven butterflies flutter over the park's flower beds. All on each player's own screen, nothing on the server, lighting unchanged. Adjustments after playtesting (2026-12-10): Maplewood is a quiet suburb now, with 6 pedestrians (was 11) and 3 vehicles (was 5), and long gaps before someone new arrives (25 to 60 s for people, 15 to 40 s for vehicles), so the streets are often empty for a while. A first cut to 9 and 4 still felt too busy. These numbers are now set per district in `Config/Districts.luau`, ready for busier downtown and commercial districts. Customers waiting out a job at their property no longer stand frozen: they watch the player, rest, look around, take small steps and, for mowing and leaf blowing, move between the driveway corner and the driveway, always off the work. Stuck pedestrians and vehicles are told apart from ones waiting on purpose and recover without vanishing in front of a player. 4F: day and night, deferred on 2026-12-10 as a future enhancement ([UPGRADE_BACKLOG.md](UPGRADE_BACKLOG.md), "Day and night"); the fixed afternoon daylight stays. 4G: final testing and optimization, including the world itself: the residential buildings, trees and vegetation, the distant city skyline, and mesh and texture complexity; a StreamingEnabled test in a separate copy of the place (never in the main place without approval); and testing on actual mobile devices, not only emulation. No pay, XP, skill, star or job rules change. Studio part done 2026-12-10 ([PERFORMANCE_4G.md](PERFORMANCE_4G.md)): the main cost is shadows (about 70% of what's drawn), and the visible ones stay. The parked and traffic cars now use automatic detail, porch lights cast no shadow in daylight, all 14 job types pass (pay, tips, XP, skill XP, stars, cancel, quit, disconnect, reservations), and traffic at Main and Maple flows. Waiting on your real-phone, multiplayer, live-save and streaming-copy tests (steps in the report) before the checkpoint tag. | Customers live their routines around the neighborhood, every job still works, and phones run it smoothly. | `checkpoint-living-maplewood` |
| 5 | **Shopping, inventory and equipment.** Approved 2026-12-11 ([MILESTONE_5_PLAN.md](../gameplay/MILESTONE_5_PLAN.md)). The Shopping and Inventory apps (level 2) sell and manage 10 Hartwell Professional items ($3,200 in all) for every applicable job, each with its own benefit (a wider mower deck, a faster multi-dog leash, a turbo pressure-washer nozzle, and so on). Standard equipment stays free. Server-checked purchases, saved ownership, a choice of tool per job, purchases in the Bank. Built for five tiers (Standard, Professional, Commercial, Industrial, Elite); only the first two in Maplewood. The bicycle is in the catalog but goes on sale in Milestone 6. Built in phases 5.1–5.5, each committed. 5.1 to 5.4 done 2026-12-11/12; 5.5 (testing) paused, its tests open in [MASTER_TEST_CHECKLIST.md](../gameplay/MASTER_TEST_CHECKLIST.md). | A first purchase lands around 10–15 minutes in, you can feel each upgrade during its job, and pay, XP and stars are unchanged. | `checkpoint-upgrades` |
| 5A | **Running Club and Fitness.** ([SOCIAL_ROADMAP.md](../gameplay/SOCIAL_ROADMAP.md)) The Community app (level 3), an hourly group run from the park fountain with the two NPC joggers, the same schedule on every server, and permanent Fitness that raises walking speed from 16 to 21. One server system decides every player's speed. Technical plan presented for approval first. Built and tested in Studio 2026-12-12 (5A.1 to 5A.6, with seven Running Club achievements); the published-game, two-player and phone tests are open ([MILESTONE_5A_CLOSEOUT.md](../gameplay/MILESTONE_5A_CLOSEOUT.md)). | A player can join a run, finish it, and walk faster for good; nothing is lost by missing one. | `checkpoint-running-club` |
| 6 | **Garage and transportation.** The Garage app (level 5) for vehicles the player owns. The Cruiser Bicycle ($300, level 5) goes on sale: ride it (idle and pedaling) at about 26 studs/s, park it, and use it to get to jobs faster, through the movement system from 5A. Built so motorcycles, cars, pickups, commercial and luxury vehicles can follow; only the bicycle now. Approved as development complete (2026-12-12), with its verification still open: the bike is 38% quicker than walking to the farthest lot. Two-player, published-game and phone checks still open, so no tag yet: [MILESTONE_6_PLAN.md](../gameplay/MILESTONE_6_PLAN.md). Not built, by decision: resale, customization, damage, maintenance, fuel, insurance, financing, commercial fleets. | The trip to a far lot is clearly quicker by bike. | `checkpoint-bicycle` |
| 7 | **Lifestyle, apartments and clothing.** The apartment's empty furniture spots can be bought and filled; clothing at Threads. A reward about every 10 minutes, with Messages (L5) given something to do. Plan approved 2026-12-12 ([MILESTONE_7_PLAN.md](../gameplay/MILESTONE_7_PLAN.md)): your own home on your own screen in the studio, saved by home for private homes later; fixed spots in three collections to mix (Modern Comfort, Urban Living, Natural Retreat); original clothing that keeps your avatar; Messages' four kinds; a real level 10 (Skills app, Maplewood Professional, Mr. Collins's message, a free cap). Cosmetic only, no Robux. Phase 7.1 (foundation and pacing tests) approved 2026-12-12. Phase 7.2 (Home) complete 2026-12-12: all 36 pieces made and on sale. Phase 7.3 (Threads and the Wardrobe) complete 2026-12-12, for review: all 15 pieces made and on sale ($1,125), the free level 10 cap made (given from Phase 7.5), and an optional "Hide my hair under hats" ([CLOTHING_DESIGNS.md](../gameplay/CLOTHING_DESIGNS.md)). Phase 7.3 approved 2026-12-12. Phase 7.4 (Messages) complete and approved 2026-12-12: the app at level 5 with thank-yous, introductions, shop news and community messages, read-only, giving nothing. Phase 7.5 (Level 10, Maplewood Professional) complete and approved 2026-12-12: the milestone card on the level-up card (after the job, never during a job, a call or the Running Club, shown once), the Skills app (Overview, My Skills, Career), a work history from saved figures only, the free cap in the Wardrobe, the Maplewood Professional achievement and Mr. Collins's message; players already at level 10 get it once. Level 10 stays the cap. Phase 7.6 (testing and closeout) done in Studio 2026-12-12, for review: lifestyle regression, the catalog and $9,110 total confirmed, clothing on four body types (the hi-vis vest refitted for blocky torsos), a dressed Running Club run; two players, the published game, a real phone and real pacing wait for the player testing guide ([PLAYER_TESTING_GUIDE.md](../gameplay/PLAYER_TESTING_GUIDE.md)). **Milestone 7 approved as development complete 2026-12-12** (baseline: commit 7ec9eec, place version 419); the verified checkpoint waits for those checks. Milestone 7A, Westbridge and levels 11 and up stay roadmap only. | A fresh player sees something new they own or unlocked about every 10 minutes. | `checkpoint-lifestyle` |
| 7A | **Bicycle cargo and multi-stop deliveries.** Plan written 2026-12-12, **for your review** ([MILESTONE_7A_PLAN.md](../gameplay/MILESTONE_7A_PLAN.md)); nothing built until it's approved. See "Milestone 7A" below. | The plan approved, then its five phases. | |
| 8 | **Expanded social activities.** More activities on the 5A scheduler: cycling clubs, gym workouts, swimming, marathons, tennis, gatherings, festivals, farmers markets, car meets. | To be planned. | |
| 9 | **Professional skills and career foundation.** Formal skill levels, training, certifications and career guidance (the career stages below, C3 onward). The read-only Skills app came in Milestone 7.5. | To be planned. | |
| 10 | **Economic balancing and retention.** A balance pass on pay, prices and progression, and reasons to come back. | To be planned. | |
| 11 | **Maplewood Internal Readiness** (renamed 2026-12-12; was "Launch preparation"). Exploit tests (remote spam, teleporting, wrong job IDs), save and migration tests, a mobile check and a "first 15 minutes" playtest, so the first district is finished and solid. Not a public release. | The test checklist passes, and the first 15 minutes feel good. | `maplewood-v1` |
| 12 onward | **Westbridge** (levels 11–20). Milestone numbers set when its plan is approved ([MASTER_DEVELOPMENT_ROADMAP.md](MASTER_DEVELOPMENT_ROADMAP.md)). | To be planned. | |
| Later | **Brookhaven** (levels 21–30). Numbers set with its plan. | To be planned. | |
| Final | **Integrated testing, optimization, monetization and public launch preparation** (Level 30). | Launch criteria to be approved. | |

The day and night cycle stays deferred. Development order updated 2026-12-11: the focus now is
gameplay, progression, social play and retention, not more decoration of Maplewood.

After `maplewood-v1` (the first district done, not a public release): Westbridge, once its plan is approved and world streaming, district loading, memory and multiplayer scale have been evaluated; then the upgrade backlog for Maplewood alongside.

## Milestone 7A: bicycle cargo and multi-stop deliveries (documented, not authorized)

Added 2026-12-12 as a future milestone. The plan for review is
[MILESTONE_7A_PLAN.md](../gameplay/MILESTONE_7A_PLAN.md) (2026-12-12); nothing is built until it's
approved. It does not change Milestone 6's bicycle or today's single deliveries.

- **Cargo:** a bicycle cargo basket and a delivery kit, and the cargo visible on the bike.
- **More stops per trip:**
  - double and triple grocery deliveries;
  - several Threads deliveries;
  - several hardware deliveries;
  - later, mixed-store routes.
- **Route navigation:** directions that follow the stops in order.
- **Logistics skill experience** for multi-stop work.
- **Vehicle permissions:** some delivery types need a vehicle (the cargo bike first). The standard
  delivery rules stay as they are for everyone on foot or on a plain bike.

## Westbridge Commercial District (documented, future)

Added 2026-12-12. The next district after Maplewood, levels **11–20** ("Independent Entrepreneur"). Nothing of it is
built or playable, and nothing in the game presents it as available. At level 10, Mr. Collins's
message mentions Westbridge only as news. Its proposed level-by-level plan, the customers who
introduce it (Mr. Russo, Miss Harper, Mr. Cooper, Mr. Wilson, Mr. Collins), the connected-world
plan and the commercial vehicles are in [MASTER_DEVELOPMENT_ROADMAP.md](MASTER_DEVELOPMENT_ROADMAP.md),
along with **Brookhaven** (levels 21–30, the third launch district) and the reserved names
**Belmont** and **Rosewood Hills**.

**How it's introduced:** Maplewood's own businesses start trading with it through supplier pickups
and drop-offs:
- Maple Market;
- Threads;
- Spoke & Pedal;
- Hartwell Hardware;
- the Maplewood Community Center.

**What it brings, over time:**
- commercial courier work;
- cargo vans;
- larger contracts;
- business ownership (the careers stages below).

## After level 10 (roadmap only)

Added 2026-12-12 (Phase 7.5), revised the same day with the Level 30 launch. Level 10 is the cap
for now: there is no Level 11 and no rebirth, and everything in Maplewood stays playable. Jobs
still add regular XP at level 10 (kept in `TotalXP`; the HUD shows "Level 10 · MAX"). A proposed
carry-over (banked XP may count towards the first level of the next district, never further) is to
be decided before Westbridge progression is built.

The proposed level 11–20 (Westbridge) and 21–30 (Brookhaven) progressions, the commercial vehicles,
businesses, employees and managers are in [MASTER_DEVELOPMENT_ROADMAP.md](MASTER_DEVELOPMENT_ROADMAP.md).

## Long term: community activities and fitness

Added 2026-12-11. Details: [SOCIAL_ROADMAP.md](../gameplay/SOCIAL_ROADMAP.md). Now Milestone 5A,
after Milestone 5 and before the Garage and bicycle (Milestone 6).

- **S1, event scheduler:** one shared clock, the same on every server, with a separate schedule for
  each activity, so more activities can be added later.
- **S2, Maplewood Running Club:**
  - unlocks at level 3, with the Community app;
  - once every hour, with an optional phone reminder 5 minutes before (never during a job);
  - meet for 60 seconds at the park fountain, then a 2–3 minute group run (not a race) through
    checkpoints, led by the two existing NPC joggers; it runs with even one player;
  - job calls pause during the run; no fee, no money, and never a penalty for missing or leaving.
- **S3, Fitness:** a permanent skill of its own, earned from completed runs, that raises normal
  walking speed from 16 to 21 (at 150 runs), with seven running achievements. Saved and checked by
  the server, with no decay and no purchasable boosts. One movement system on the server decides
  speed: a job's speed, then a vehicle's, then Fitness, then the base.
- **S4:** the Community app shows all of it.
- **S5 (Milestone 8):** cycling, gym, swimming and other activities on the same scheduler and
  Fitness skill.

## Long term: careers and business ownership

Added 2026-12-09. The direction for after the odd-jobs start: players grow from doing jobs for
neighbors into a profession, and then into owning a business. Only the first step (skill
experience) is designed so far; the rest is the concept, to be planned in detail later.

**Professions.** Landscaping, real estate, logistics, automotive services, animal care, cleaning,
property maintenance and more over time. A player is never locked into one: they can train in
another and switch, and their experience in each stays.

**What opens a career.** A mix of five things:
- player level;
- professional skill experience, earned by doing that kind of work;
- customer relationships (regulars, referrals);
- certifications, earned at the Community Center;
- money to invest (tools, vehicles, licenses, premises).

**Where it happens.**
- **The Skills app** (phone, level 10) shows professional skills, certifications and the career
  opportunities a player qualifies for.
- **The Maplewood Community Center** is the entry point for training and business development:
  the Training Center (courses), the Certification Office (tests), and the City Contracts desk and
  Career Opportunities board in the lobby. The building already has marked spots for each.
- **Opportunities arrive like jobs do:** special phone calls, customer referrals and messages.

**Stages (in order, each planned and approved before it is built):**

| # | Stage | What it adds |
|---|---|---|
| C1 | **Professional skill experience** | Every finished job earns experience in one or more skills (Landscaping, Property Maintenance, Cleaning, Automotive Care, Animal Care, Logistics, Customer Service), separate from player XP and saved. A one-time backfill credits jobs players already finished. Technical review: [PROFESSIONAL_SKILLS_REVIEW.md](../gameplay/PROFESSIONAL_SKILLS_REVIEW.md). **Built 2026-12-09.** |
| C2 | **Skills app** | The phone app shows each skill's experience, history and relative strength. **Built 2026-12-12 (Milestone 7.5)**, read-only, at level 10. Formal skill levels come with Milestone 9. |
| C3 | **Certifications** | Courses and tests at the Community Center, gated by skill experience and paid for. They unlock better-paid work in that field. |
| C4 | **Career opportunities** | Special calls, referrals and messages offer career steps once a player qualifies; the Career Opportunities board lists them. Choosing a career path, and switching later. |
| C5 | **Advanced contracts** | Bigger, longer work (city contracts from the lobby desk, multi-day jobs, commercial customers). |
| C6 | **Business ownership** | Start a business in a profession: name, premises, equipment, customers of its own. |
| C7 | **Employees** | Hire helpers to take jobs, with wages and quality to manage. |

**Quality and standing (planned with C1, waiting for approval):** better work grows skills faster
(1.00× at 85–89% up to 1.50× at 100%, set in the config), and each skill keeps a work record:
jobs finished, lifetime and recent (last 20 jobs) average quality, and perfect jobs. Later stages
may use these records as requirements: premium contracts, customer referrals, luxury clients and
professional opportunities. Those requirements read the recent average, so players can always
improve their standing; no career path is ever closed for good by past work.

Not started: certifications, career choice, businesses, employees and contracts all wait for
their own plan. Skill experience (C1) is the only stage that touches saved data early, so that
players' work counts from the start.

## How the new houses join the game

The neighborhood is generated by `tools/build-map.luau` into `map/*.rbxmx`. Since 2026-12-14 Rojo no longer syncs those into `Workspace.Map`: the saved place is the source of truth, and a regenerated section is brought in by hand (README.md, "Map").

The kit-built houses replace the generated greybox houses at the same lot positions. The roads, lots and job addresses keep coming from the map generator. `JobService` finds job sites in `Workspace.Map` by their `JobType` and `Address` attributes, so the kit's yards keep the same attributes. The house shells are built in Studio from the kit and saved in the place. The greybox house section of the map is then turned off.
