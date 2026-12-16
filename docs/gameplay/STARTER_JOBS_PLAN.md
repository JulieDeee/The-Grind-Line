# Starter jobs plan: more work for new players

Status: **built** (2026-12-11): the first call from whoever is free, Floor Sweeping, the Hartwell
and Threads deliveries, and Grounds Cleanup. The capacity plan's Parts B and C are still proposals.

## Today: what a player with zero stars can do

A brand-new player (level 1, 0 stars) gets two kinds of job:

| Job | Who calls | Pay, XP |
|---|---|---|
| Garden Cleanup | Mrs. Henderson, Mr. Brooks, Ms. Rivera | $50, 25 XP |
| Grocery Delivery (a starter job: everyone who wants it calls from the start) | those three, plus Ms. Kim, Mrs. Morgan, Mr. Davis, Miss Reed, and Mr. Russo's market orders | $45, 20 XP |

That's 11 possible calls at **8 properties**. Each property holds one job at a time, so at most
**8 new players work at once**. The very first call is always Mrs. Henderson's garden.

(The job capacity plan said 3 at level 1. That was wrong: it missed that groceries are a starter
job. It's corrected there too.)

## The proposal

### 1. The first call from whoever is free

**Now:** a new player's first call is Mrs. Henderson's garden. If someone else is already working
there, the first call is just whatever comes up.

**Proposed:** the first call comes from any customer with a zero-star job free right now (a
garden, a delivery, a sweep), picked at random. Nothing else about calls changes.

### 2. Floor Sweeping (new job, level 1, 0 stars)

**Built 2026-12-11** as proposed. What it ended up as:

- **Dust:** 44 to 46 patches on a shop floor, 58 in the lobby, laid on open floor only: not under
  the shelves, displays and counters, and none behind a counter (where the owner works) or round
  Mr. Collins' reception spot (Config/Floors `keepOut`).
- **The work area** is reserved as `<address> floor` ("Threads floor"). The owner still counts it
  as a job at their place, so they wait at the till (Mr. Collins at reception) while it's swept.
- **The broom:** a generated push broom (Props `Broom`), its head on the floor 3.2 studs out and the
  handle in both hands, pushed out and drawn back as the player works.
- **Checked in play:** all five floors ring at level 1 with 0 stars; a sweep at Hartwell Hardware
  finished at 86% and paid $45; the first call for a new player came from Mr. Russo.
- **Not yet:** nobody has swept a whole floor by hand to check the 45-second estimate, and the
  broom makes no sound yet.

Sweep the floor inside a shop with a broom: dust and dirt on the floor, swept the way house
cleaning vacuums.

- **Where:** Maple Market, Spoke & Pedal, Threads, Hartwell Hardware, and the Community Center
  lobby. **Who calls:** Mr. Russo, Mr. Cooper, Miss Harper, Mr. Wilson, Mr. Collins.
- **A starter job:** they call about it from level 1 and 0 stars, before they'd call about their
  other jobs.
- **The floor is its own work area:** sweeping inside doesn't stop someone cleaning the windows or
  the sidewalk outside, and the other way round. The owner stays at the till, out of the way.
- **Proposed pay:** $45 and 20 XP (like a grocery delivery), Cleaning skill. About 45 seconds;
  minimum 20 s.
- **New prop:** a broom (made with Studio's mesh generator, like the other tools).

### 3. Hardware Delivery and Threads Delivery (new jobs, level 1, 0 stars)

The same as Mr. Russo's market orders: pick the order up at the counter, carry it to a house in
Maplewood, and hand it over at the front door.

- **Hardware Delivery:** Mr. Wilson's order, a Hartwell box, picked up at his counter.
- **Threads Delivery:** Miss Harper's order, a Threads shopping bag, picked up at her counter.
- **Starter jobs**, timed like groceries: on time earns the tip.
- **Each order holds only itself:** up to 3 deliveries from each shop can be out at once, to
  different houses, and they don't block the shop's other jobs.
- **Proposed pay:** $45 and 20 XP each (like a grocery delivery), Logistics skill.
- **New props:** a cardboard box with the Hartwell logo, and a Threads shopping bag.

**Built 2026-12-11** as proposed. What it ended up as:

- **How it works:** grocery delivery was generalized (Config/Groceries `ORDERS`): each kind of
  delivery names its counter, what it's carried in, and how many orders can be out at once. The
  orders go to the same eight houses as Mr. Russo's, picking one no other delivery is heading to.
  Groceries are unchanged (one order per customer at a time).
- **Work areas:** a shop order holds only its own slot ("Threads order 1" to "order 3"), so the
  shop's floor, windows and sidewalk stay open. Shoppers keep off the Threads counter while an
  order waits there, as they do at the market.
- **Props:** a taped cardboard box with an orange-and-black stripe (`HartwellBox`) and a purple
  Threads shopping bag with pink handles and tissue (`ThreadsBag`), both carried in both arms and
  left on the doorstep when delivered.
- **Checked in play:** both ring at level 1 with 0 stars; a Hartwell box went to 5 Birch Ct and a
  Threads bag to 12 Oak Ln, each paying $54 ($45 and the on-time tip) with the shop owner's
  thanks; a grocery order still works the same.
- **Not yet:** three players taking orders from one shop at once (only one player was tested).

### 4. Grounds Cleanup (new job, level 1, 0 stars)

House cleaning's "pick up the trash", outdoors: soda cans, paper, pizza boxes and bags of litter
around a public place, into a trash bag.

- **Where (3 areas):** Maplewood Park's paths and benches, the playground, and the Community
  Center grounds (the forecourt and its lawn). **Who calls:** Mrs. Foster (the park, the
  playground) and Mr. Collins (the Community Center).
- **Each area is its own work area,** separate from the park's and center's other jobs. Litter on
  a path someone is leaf blowing is fine: each player picks up their own (like the shop
  sidewalks).
- **A starter job.** Proposed pay: $50 and 25 XP, Cleaning skill. About 60 seconds; minimum
  25 s. **Changed 2026-12-16 (approved):** each place has its own minimum, since players finished
  well inside 25 s: the playground 10 s, the park's paths 15 s, the Community Center 18 s. Spoke &
  Pedal's leaf blowing went from 15 s to 10 s at the same time. Pay and XP unchanged. Approved for
  playtesting in Grind Line Test (2026-12-16).
- **Props:** the house-cleaning trash that's already made (cans, paper, pizza boxes, trash bags).

**Built 2026-12-11** as proposed. What it ended up as:

- **The places** (Config/Grounds): the park's promenade and the fountain plaza; the playground
  inside its fence and the path to its gate; the Community Center's front lawn, forecourt and
  the side lawn past the north wing (the front lawn is mostly flower beds and the portico, so the
  side lawn was added to give it room). Nothing lands under the benches, the fountain, the play
  equipment or in the beds.
- **About a dozen pieces each** (11 to 13 in play): each place sets how much of it gets litter.
- **Mrs. Foster's two places:** she offers the park's paths first and the playground when the
  paths are taken, so two players can work for her at once.
- **Finishing:** 85% of the litter picked up, like sweeping. A trash bag is a free Standard tool.
- **Bigger outdoors:** the litter is 35% bigger than the trash on an apartment floor, so it can
  be seen down a path or across a lawn (the step's `itemScale`; house cleaning is unchanged).
- **Checked in play:** all three places, each done in about 30 seconds and paying $60 ($50 and
  the full-quality bonus). The playground was tried by putting it first for one test.

## New players working at once (level 1)

| | Level 1 | Level 2 |
|---|---:|---:|
| Today | 8 | 10 |
| + sweeping (5 floors) | 13 | 15 |
| + hardware and Threads deliveries (3 each) | 19 | 21 |
| + grounds cleanup (3 areas) | 22 | 24 |
| + the capacity plan's Parts B and C (groceries hold the order; 4 market orders) | **28** | **30** |

With all of it, a server could hold about **40 to 45 players** (one and a half times the level 2
number, since players walk, shop and check the phone between jobs). That's close to Roblox's 50.

## What doesn't change

Existing jobs' pay, XP, rules and minimum times; customers' portraits; the world layout (only
invisible work-area markers are added inside the shops, the lobby and the park).

## Order and size

1. **The first call** and **Floor Sweeping**: one session (broom prop, floor areas in 5
   buildings, the job, tests, Studio checks).
2. **Hardware and Threads deliveries**: one session (two props, the counters, the job copies,
   tests).
3. **Grounds Cleanup**: one session (three areas, litter placement, tests).
4. The capacity plan's Parts B, C and E fit well with step 2 (orders holding only themselves is
   the same change).

All of it can come before or after Phase 5.2 (the Shopping and Inventory apps).
