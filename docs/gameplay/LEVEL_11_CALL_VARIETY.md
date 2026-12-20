# Level 11 call variety: investigation and proposal (Gameplay, 2026-12-19, late)

**For:** Julie, through Executive Development, after her Level 11 phone playtest on version 94
(about 50 calls: about 41 from Maplewood, 9 from Westbridge, only 4 different Westbridge jobs).

**State: investigation only. Nothing is changed.** Every rule and figure in sections 4 and 5 is
a **proposal** for her decision. Her limits stand: no change to XP, pay, customer availability,
unlock requirements or the save format to compensate, and no publication without her approval.

**How it was checked:**
- the code on main (63eef2d);
- a read-only Play check in Studio (2026-12-19, late; nothing saved). It used a version 5 start at
  Level 10 with 40 stars, set to Level 11, and read the real `CallService.offersFor`;
- a scratch simulation in Lune of today's `Calls.pickOffer` and a prototype of the proposal. It
  isn't committed. QA's simulator gives the measured figures.

## The short answer

1. **Playable Level 11 Westbridge jobs today: 8**, from 7 customers at 7 businesses. Each customer
   has exactly one Level 11 job. The "about 180" is mostly the expansion inventory, which isn't
   built (section 1).
2. **Why Maplewood dominates:**
   - Calls pick a **job type** first, every type with the same chance. At Level 11 Maplewood has
     9 to 11 job types in the window and Westbridge 8, so Westbridge can't pass about 47%.
   - Westbridge's customers call only **after their introduction message**. The introductions
     come one at a time, 3 minutes apart, and two wait for a first job. So for the first part of
     Level 11 there are only 1 to 4 Westbridge jobs to pick from.
3. **Why the same 4 repeated:**
   - The pick remembers only the last 2 job types and the last caller.
   - Nothing looks at finished jobs, declined calls, businesses or mechanics.
   - With one job per customer, a returning customer always means the same job.
   - On the Maplewood side, **Mr. Collins and Mrs. Foster get about 28% of all Level 11 calls**
     between them. They're the only Maplewood customers left in the window for five job types.
     Her screenshots show it: they're declined again and again within minutes.
4. **Her 30/70 split works as a rule**, and a variety rule needs **no new save field**. But with 8
   jobs, a bigger Westbridge share means the same 8 come round more often. Real variety needs the
   expansion's Wave A first (section 5).

## 1. The real catalogue

**Built and connected to calls: 17 Westbridge jobs.** 8 are Level 11 and 9 are Level 12. Every
one has a job site in Studio (the Play check: `JobService.siteFor` gives a site for all 17).

| Customer | Business | Level 11 job | Level 12 jobs |
|---|---|---|---|
| Mr. Ortiz | Westbridge Produce | Frontage leaf clearing (`FrontageLeaves`) | Market restock |
| Mrs. Becker | Harvest Foods | Storefront windows (`StorefrontWindows`) | Dry goods run, Kitchen supply |
| Mr. Sawyer | Sawyer Lumber | Yard cleanup (`YardCleanup`) | Hartwell restock |
| Mr. Hayes | Junction Freight & Parcel | Warehouse floor sweep (`WarehouseSweep`) | Shop parcels |
| Mrs. Bennett | Westbridge Town Hall | Town Hall lawn (`TownHallLawn`), Town Hall documents (`TownHallDocuments`, a delivery) | — |
| Mr. Dawson | Westbridge Travel Center | Forecourt pressure wash (`ForecourtWash`) | — |
| Mr. Delgado | Precision Auto Spa | Exterior detail (`ExteriorDetail`) | — |
| Ms. Moretti, Mrs. Chen, Ms. Vasquez, Ms. Parker | The Copper Spoon, Star Laundry, Brightwater Linen, Lakeside | — | One each (catering drop, garment collection, linen delivery, event setup) |

- **Enabled and reachable at Level 11: all 8.** That counts Mrs. Bennett's two jobs separately:
  7 customers, 8 jobs, one call each.
- **No equipment, vehicle or qualification needed:**
  - None of the 17 has a `requiredItem` or a `cargoRoute` (`Config/Jobs`). Nothing in the call
    code reads `requiredItem` at all.
  - The only vehicle-dependent calls at Level 11 are Maplewood's delivery routes (`HardwareRoute`,
    `MixedRoute`). They need cargo room (`packagesFor`, `CallService.luau` 123). In the Play check
    neither was offered to a player without enough cargo. Julie's session had them (screenshot 01:
    a 6-stop route with a stop at the Hartwell Hardware counter, $225), so for her Maplewood had
    11 job types, the two routes sharing one chance.
- **Held back:**
  - **by level:** the 9 Level 12 jobs, and the 4 Level 12 customers' introductions, which wait for
    Level 12 (`MessageRules.westbridgeDue`: "a Level 12 customer waits for Level 12");
  - **by introduction:** every Westbridge customer calls only once introduced
    (`CallService.luau` 228). This holds them back in time, not for good. Section 2 has the timing.
- **Built but not connected to calls: none.** All 40 job types in `Config/Jobs` are offered by
  some customer.
- **What the "about 180" is made of:**

| Part | Assignments | Built? |
|---|---|---|
| Today's Level 11 jobs | 8 | **Yes, playable** |
| The expansion inventory, [WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](WESTBRIDGE_LEVEL11_ASSIGNMENTS.md): 89 confirmed, 27 waiting on a Studio check, 35 waiting on the vehicle rule | 151 | **No, none of it** |
| The Enterprise Center, if Julie includes it (her A4) | 6 | No |
| **Level 11 in all** | **165** | 8 of them |
| Today's Level 12 jobs (built, playable at 12) | 9 | Yes |

  So the "about 180" is today's 17 built Westbridge jobs plus the planned 151 and the Enterprise
  Center's 6 (174), rounded. Only 8 of them can ring at Level 11 today.

## 2. Why Maplewood dominates

**a. Every job type has the same chance.** `Calls.pickOffer` (`Calls.luau` 244) picks a job type
first, each with weight 1 (`Calls.luau` 294), then a customer who wants it.
- **At Level 11:**
  - The window is Levels 6–11 (`Calls.LEVELS_BELOW = 5`, line 109; `Calls.inWindow`, line 120).
    In it, Maplewood has 9 job types: centre gardening, fence painting, grounds gardening,
    grounds mowing, home cleaning, house cleaning, leaf blowing, pressure washing and window
    cleaning.
  - Two more Maplewood types come with cargo room: the delivery routes, sharing one job's chance.
  - Westbridge has 8 job types.
- **The ceiling:** with all 7 Westbridge customers introduced and every site free, Westbridge
  gets about **47–48%** of calls (5,000 picks on the real offers in the Play check: 47.0%).
- **At Level 12** it's already about **72%**. Westbridge has 17 types and Maplewood 6, and the
  30% delivery cap (`Calls.DELIVERY_SHARE_MAX`, line 81) holds deliveries down.

**b. Introductions come slowly.** A Westbridge customer calls only once introduced
(`CallService.luau` 228, `knows`, line 203).
- **The pace** (`MessageRules.westbridgeDue`, line 460; `Config/Messages` 152 and 169):
  - Mr. Collins's welcome comes once the player is at Level 11 and at least 2 minutes after
    joining;
  - then one introduction every 3 minutes, in this order (`MessageTexts.luau` 321): Mr. Ortiz,
    Mr. Sawyer, Mrs. Bennett, Mr. Hayes, Mrs. Becker, Mr. Dawson, Mr. Delgado;
  - Mrs. Becker waits for a first job for Mr. Ortiz, and Mr. Dawson for one for Mr. Hayes. Either
    comes anyway 20 minutes after that customer's own introduction.
- **The effect:** the first Westbridge call can't come before about 5 minutes. All 7 are known
  only after about 20–40 minutes.
- **The figures** (the Play check, steady picks):
  - nobody introduced yet: **0%** Westbridge;
  - Julie's four (Mr. Hayes, Mr. Sawyer, Mrs. Becker, Mr. Dawson): **31%**;
  - all 7: **47%**.
- **In a simulated 50-call session played her way** (Westbridge taken, Maplewood declined):
  about **28%** Westbridge on average, with about 6.7 different Westbridge jobs.
- **Her 18% is at the low end.** Likely reasons: some of her 50 calls came before she reached
  Level 11, and the routes were on for her, which takes Westbridge's ceiling from about 47% to
  about 45%.
- **Her screenshots** (captures/level-11-playtest-2026-12-19/, not in git) add to her list:
  - **Mr. Ortiz rang and she did his frontage leaves twice** ($315 each, 13 and 2 minutes before
    screenshots 02–04). With him, she had 5 different Westbridge jobs.
  - In the 13 minutes those screenshots cover, about 16 calls came. 2 were Westbridge's (both
    Mr. Ortiz) and about 14 Maplewood's, of which about 9 were declined.
  - Only Mrs. Bennett and Mr. Delgado never appear.

**e. Two Maplewood customers take over a quarter of the calls.**
- In the Level 11 window (6–11), most Maplewood customers are Levels 2–5. So their work counts
  only where the job itself is Level 6 or more, such as pressure washing (14 customers want it).
- Mr. Collins and Mrs. Foster are Level 6, so all their work is in the window:
  - Mr. Collins has 6 job types: grounds gardening, leaves, windows, pressure washing, mowing
    and centre gardening;
  - Mrs. Foster has 4.
- For five of those job types they're the only Maplewood callers. Each job type has the same
  chance, so they collect them.
- **Today, all 7 Westbridge customers known, routes on** (20,000 calls simulated on
  `Calls.pickOffer`): Mr. Collins **17.7%** of all calls, Mrs. Foster **9.8%**.
- Declining them doesn't help (2d): the last caller is skipped only for the very next call.

**c. Where the player stands doesn't matter.** Nothing in `offersFor` or `offerNext`
(`CallService.luau` 267, 293) reads the player's position or district.

**d. Declining Maplewood calls doesn't change the odds.**
- A declined call counts like any other call. Its job type is "recently offered" for the next 2
  calls (weights 0.25 then 0.5, `Calls.RECENT_JOB_WEIGHTS`, line 18; recorded at ring,
  `CallService.luau` 183), and its customer is skipped next time when someone else has that work.
- The next call comes 20 seconds later (`Calls.DECLINE_GAP_SECONDS`).
- So declining moves the next two calls very slightly towards other work, Westbridge included.
  The overall share is unchanged.

## 3. Why the same jobs repeat

What today's pick takes into account:

| | Today | Where |
|---|---|---|
| Completed jobs | **No** | (`Stats.ByJob` and each contact's `byJob` are saved, but calls never read them) |
| Recently offered | **Only the last 2 job types** (0.25×, 0.5×) | `Calls.luau` 18, 295–301 |
| Recently declined | Same as offered, no more | `CallService.luau` 183 |
| Customer variety | **Only the last caller** is skipped, when another customer has that job type | `Calls.luau` 264–285, 345–355 |
| Business variety | No | |
| Job type | Yes: the pick is by job type | `Calls.luau` 294 |
| Mechanic (sweeping, washing…) | No | |
| Player location | No | |
| Equipment and vehicles | Only as a yes/no for delivery routes (cargo room) | `CallService.luau` 123 |

**So the same 4 came back because:**
1. for much of her session only a few Westbridge customers were known;
2. each has exactly one Level 11 job, so any repeat customer is a repeat job;
2a. on the Maplewood side, Mr. Collins and Mrs. Foster come back so often because of 2e;
3. after two other calls, a job has its full chance again, however often it was just done;
4. having done a job already never makes it less likely.

## 4. Her proposal, evaluated (proposals, not approved)

**a. A 30% Maplewood / 70% Westbridge split at Levels 11–12: workable, with two conditions.**
- **How:** pick the district first, then the job type and customer within it, as today. If one
  district has nothing free right now, the other gets the call, so a call is never lost.
  Maplewood is never shut out.
- **Condition 1, a ramp:** until at least 4 different Westbridge jobs can ring, Westbridge's share
  is 70% × (jobs ÷ 4). One Westbridge job: 17.5%. Two: 35%. Four or more: 70%. Without it, the
  first introduced customer would get 70% of all calls, the opposite of variety.
- **Condition 2, rotation (below):** otherwise 70% over 8 jobs brings each one back every 11 or so
  calls.
- **Level 12** is already about 72% today, so the rule changes little there.
- **Measured on the prototype:**

  | | Steady state (all known) | A 50-call session played her way |
  |---|---|---|
  | Today | 48% | 28%, 6.7 different Westbridge jobs |
  | The prototype | 70% | 47%, all 8 Westbridge jobs |

  In the session the slow introductions hold the share down for the first half.
- **The trade-off to be honest about:** in that session she'd do about 23 Westbridge jobs instead
  of 14. With only 8 to choose from, each comes round about 3 times. **More Westbridge with 8 jobs
  is still repetitive.** It becomes varied only as the expansion's jobs are added.

**b. Rotation. Recommended rules (proposal):**
1. **Never twice in a row:** the assignment just offered doesn't ring next while anything else
   can. An assignment is a job at a customer.
2. **Recently offered,** for the last 6 calls: the assignment's weight is 0 for the last call,
   0.25 for 2–3 calls back and 0.5 for 4–6. Today only the last 2 job types count.
3. **Cooldown after finishing:** a job finished this session has a quarter of its chance for the
   next 8 calls. It can still come when little else can.
4. **Never done:** a job the player has never finished gets twice the chance. This reads the
   existing saved `Stats.ByJob` and the contact's `byJob`.
5. **Customers and businesses:** the last caller is skipped (as today), and a customer who called
   in the last 3 calls has half the chance. A business is one customer today, and the rule
   carries over when businesses have several.
6. **Mechanics** (sweeping, washing, windows, leaves, mowing, cleanup, detailing): the mechanic of
   the last call has half the chance. This matters once the expansion gives a business several
   jobs of the same kind.
7. **District-aware, not exclusive:** 4a's split.
7a. **Customer balance:** within a district, no customer gets more than twice the average
    customer's chance. Their own offers are scaled down to that. Prototype, all 7 known:

    | | Mr. Collins | Mrs. Foster | Mrs. Bennett |
    |---|---|---|---|
    | Today | 17.7% | 9.8% | 10.7% |
    | The proposal | 9.5% | 4.7% | 16.4% |
    | The proposal with this balance | 5.0% | 4.7% | 15.7% |

    - Mrs. Bennett is the only Westbridge customer with two Level 11 jobs. With 70% shared by 7
      customers she stays near 16% until the expansion gives the others more work, or a
      stricter balance makes customers equal.
    - The balance matters more as the expansion lands: Wave A gives today's customers several jobs
      each.
8. **Callbacks kept:** a missed or declined call can still be called back once from Recent calls.
   It isn't affected by any weight.
9. **Declining isn't punished:** a declined call counts as "offered" (rule 2), never as "finished"
   (rule 3).
10. **Kept as they are:** Preferred Work and course focus, the six-level window and its fallback,
    the delivery cap, and the introductions.

**c. One rule in the expansion plan must change.** Section 4.2 of the expansion inventory planned
"a mechanic's Westbridge assignments together come up about as often as one other job". That
would hold Westbridge down, the opposite of Julie's direction. The proposal replaces it with 4a
and 4b.

**d. Not recommended now: weighting by where the player stands.**
- It would trap a player in whichever district they're in, and make tests depend on the route.
- It could come later, as a small travel-time weight, if QA's "changing districts" results ask
  for it.

**e. Her decision, not a compensation:** the introduction pace.
- The 3-minute gap and the two "after a first job" links are part of when customers become
  available, and she ruled that out as a fix. So they stay unless she decides otherwise.
- With the ramp (4a), they mostly set how fast the 70% arrives.

## 5. The real fix for variety: building the expansion

Rules spread calls over what exists. With 8 jobs that's 7 customers and 7 businesses, whatever the
rules. **"New Westbridge customers, businesses and assignments" needs the expansion built**, in
the waves of [WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](WESTBRIDGE_LEVEL11_ASSIGNMENTS.md) section 5.

| Wave | Adds | Waits on |
|---|---|---|
| **The groundwork** (once, first) | Several work areas per address (several floors, leaf places and wash places, each assignment holding only its own area). Today an address has one of each. | Nothing: Gameplay can start on Julie's go-ahead |
| **Wave A** | **27 firm assignments** (plus their Studio-check items once checked) at today's 7 businesses: Produce, Harvest Foods, Sawyer, Junction, Town Hall, the Travel Center and the Spa. No new customers. | The groundwork; each job's measured time; **each job's pay and XP to Julie** (about $125 and 50 XP per estimated minute) |
| **Wave B** | The 7 approved new customers' work: Ms. Tran's Commons, trail, walk and medians (28); Motor Row's five managers; Mrs. Ingram's 6 academy jobs. Plus, if she says yes, Level 12's four properties at Level 11 (her **A1**) and the Enterprise Center (her **A4**, 6). | Her **A1** and **A4** answers; the 7 records in `Config/NPCs` (their portraits are uploaded and verified, so no initials are shown); their call lines and introductions; pay and XP to Julie |
| **Wave C** | **35** on drives, docks and the academy's yard | **The vehicle rule** ([VEHICLE_SAFETY_RULE.md](VEHICLE_SAFETY_RULE.md), with T&L); each area checked as safe |

**Recommended order:**
1. the selection rules (section 4), so new jobs are rung fairly from the day they're added;
2. the groundwork;
3. Wave A. It roughly quadruples Level 11 Westbridge work at the businesses players already
   know, and needs no new customers;
4. Wave B, as her A1 and A4 answers come;
5. Wave C, when the vehicle rule is in.

Each wave can be published on its own, with her approval.

## 6. Impact

- **Performance:**
  - The pick runs once per call, at most every 20 seconds per player.
  - Today it looks at about 40 offers; with all 151 built, about 200. The rules add a few
    multiplications per offer: no measurable cost.
  - The session memory is a few short lists per player.
- **Saves: no new field.**
  - "Never done" reads what the save already keeps: `Stats.ByJob` (`JobService.luau` 2780) and
    each contact's `byJob`.
  - "Recently offered" and "finished this session" are kept only for the play session, as
    today's `recentJobs` and Recent calls are.
  - What a session-only history gives up: right after rejoining, recently done jobs aren't
    remembered. "Never done" still is. A history that lasts across sessions would need a new
    save field, and that would be her decision. **Recommended: not needed.**
- **Existing customers:**
  - Nobody loses a call or a job.
  - Maplewood's customers keep calling, about 30% of Level 11–12 calls instead of about 50–70%.
  - Callbacks, Preferred Work, course focus and contacts are unchanged.
- **Progression:** no XP, pay, unlock or level changes.
  - A player who takes more Westbridge work earns Westbridge's job rates more often. Those are the
    existing, provisional figures.
  - QA's simulator can show what that does to the time from Level 11 to 12. It's a side effect,
    not a change of rates.

## 7. Ownership, order and size

| # | Piece | Owner | Size |
|---|---|---|---|
| 1 | QA's simulator, today's system then the proposal | QA | (QA's) |
| 2 | The selection rules (4a, 4b) in `Config/Calls`, the session memory in `CallService`, tests | Gameplay | About one turn, then one Studio turn |
| 3 | Julie's decision on the rules and figures, after QA's results | Julie | — |
| 4 | The groundwork (several work areas per address) | Gameplay, with World for placing areas | Several turns |
| 5 | Wave A: 27 assignments, measured, pay and XP to Julie | Gameplay, World | Several turns |
| 6 | Wave B: the new customers' records, lines and work | Gameplay; ED for anything portrait-related; T&L for the academy | Several turns, after A1 and A4 |
| 7 | Wave C: the vehicle rule, then its 35 | Gameplay with T&L | Several turns |

No dates: each piece starts when the one before it, or its approval, is done.

## 8. For QA: the functions to drive (the real code, not a copy)

- **The pick:** `Calls.pickOffer(offers, recentJobs, lastCallerId, random, cap)`
  (`src/shared/Config/Calls.luau` 244). It's pure and loads in Lune, as `tests/run.luau` does.
  - Give `cap = { share = Calls.DELIVERY_SHARE_MAX, isDelivery = function(j) return
    Calls.isDelivery(Jobs[j]) end }` at Level 11 and up (`Calls.deliveryShareFor`).
  - Keep `recentJobs` (newest first, 2 long) and `lastCallerId` as `CallService` does at ring
    (lines 182–186). Every rung call counts, whether it's accepted, declined or missed.
- **Course focus and Preferred Work:** `Calls.focusOffers` and `Calls.focusFor`.
- **The window:** `Calls.offerLevel`, `Calls.inWindow`, `Calls.belowWindow` and `Calls.widen`.
- **Who can call:**
  - `Districts.calls(npc.district, level)` decides whether a district's customers may call.
  - Outside Maplewood, the customer must also be introduced (`CallService.luau` 228). Drive the
    introduction timing with `MessageRules.westbridgeDue` (`src/shared/Util/MessageRules.luau` 460)
    and `Config/Messages.FREQUENCY` (`joinQuietSeconds`, `westbridge.gapSeconds`,
    `westbridge.fallbackSeconds`).
- **The offers list:** `CallService.offersFor` (line 267) needs the server. For Lune, build it
  the same way from `Config/NPCs` and `Config/Jobs`: each customer's jobs, `level >= job.unlockLevel`,
  the customer's `levelRequired` and `starsRequired`, the window, and introduced if outside
  Maplewood.
  - Two things need the place, so take them as given: every Westbridge job has a site (checked
    in Studio), and sites are free in a one-player session.
  - Delivery routes need cargo room: leave `HardwareRoute` and `MixedRoute` out for a player
    without it.
- **The timing:** the ring is 12 s (missed after), a decline 20 s, a miss 45 s, and 5–12 s after a
  job ends (`Calls.luau` 9–14).
- **Profiles worth running:**
  - at the moment of reaching Level 11 (nobody introduced);
  - 20 minutes in;
  - all 7 introduced;
  - with and without cargo room;
  - Preferred Work set to a Westbridge skill;
  - accepting everything;
  - declining Maplewood again and again (her way, as her screenshots show), routes on, a
    bicycle for part of it.
- **When the proposal is built:** QA drives the new pick function the same way. It will be one
  pure function in `Config/Calls`, with the session memory passed in, like `recentJobs` today.

## 9. Open question

- **Mr. Ortiz is answered:** he rang, and she did his job twice (screenshots 02–04).
- **Mrs. Bennett and Mr. Delgado** never appear.
  - Mrs. Bennett is introduced before Mr. Hayes, whose sweep she did 3 times. With all 7 known,
    she'd get about 1 in 4 Westbridge calls, so 11 Westbridge calls without her happens about 4%
    of the time.
  - Mr. Delgado is introduced last, so he may simply have come late.
  - QA's 50-call reproduction, with her timing, settles whether Mrs. Bennett's absence is chance
    or a fault. If it looks like a fault, a read-only Studio check of her lawn and documents
    calls comes next.
