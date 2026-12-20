# Level 11 call variety: investigation and proposal (Gameplay, 2026-12-19, late)

**For:** Julie, through Executive Development, after her Level 11 phone playtest on version 94
(about 50 calls: about 41 from Maplewood, 9 from Westbridge, only 4 different Westbridge jobs).

**State (2026-12-20): approved and built.** Julie approved the rules, her first call, the
document box and leading inside (2026-12-19, late: "approve all"). They're built in commit
4bce8cb (section 11). Sections 1 to 10 are kept as the investigation was written: there, every
rule and figure in sections 4 and 5 was a **proposal** for her decision. Her limits stand: no change to XP, pay, customer availability,
unlock requirements or the save format to compensate, and no publication without her approval.

**How it was checked:**
- the code on main (63eef2d);
- a read-only Play check in Studio (2026-12-19, late; nothing saved). It used a version 5 start at
  Level 10 with 40 stars, set to Level 11, and read the real `CallService.offersFor`;
- a scratch simulation in Lune of today's `Calls.pickOffer` and a prototype of the proposal. It
  isn't committed. QA's simulator gives the measured figures.

## The short answer

1. **Playable Level 11 Westbridge jobs today: 8**, from 7 customers at 7 businesses. Mrs. Bennett
   has two (the documents run and the lawn), the others one each. The "about 180" is mostly the
   expansion inventory, which isn't built (section 1).
2. **Why Maplewood dominates:**
   - Calls pick a **job type** first, every type with the same chance. At Level 11 Maplewood has
     9 to 11 job types in the window and Westbridge 8, so Westbridge can't pass about 47%.
   - Westbridge's customers call only **after their introduction message**. The introductions
     come one at a time, 3 minutes apart, and two wait for a first job. So for the first part of
     Level 11 there are only 1 to 4 Westbridge jobs to pick from.
3. **Why the same 4 repeated:**
   - The pick remembers only the last 2 job types and the last caller.
   - Nothing looks at finished jobs, declined calls, businesses or mechanics.
   - With one job per customer (Mrs. Bennett aside), a returning customer always means the same
     job.
   - On the Maplewood side, **Mr. Collins and Mrs. Foster get about 28% of all Level 11 calls**
     between them. They're the only Maplewood customers left in the window for five job types.
     Her screenshots show it: they're declined again and again within minutes.
4. **Her 30/70 split works as a rule**, and a variety rule needs **no new save field**. But with 8
   jobs, a bigger Westbridge share means the same 8 come round more often. Real variety needs the
   expansion's Wave A first (section 5).
5. **Her first call, Mrs. Bennett's documents run, can ring first** without any new save field:
   her introduction moves first, and her call rings next, once more if declined (4f).
6. **The straight yellow line at Junction is a fault in the building:** the only way in on foot is
   a 3-stud door the route planner can't pass. World can widen it or add route links. The
   Hartwell Hardware case didn't reproduce in Studio. The guide could also lead inside and say what
   the work is before arrival (section 10).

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

**f. The first Level 11 call: Mrs. Bennett's Town Hall Documents (Julie's direction; how, for her
approval).**

Her words: "The first call to get for level 11 should be a courier job from the community center
to the town hall. Its almost like a friendly introduction to WestBridge."

- **The job exists:** `TownHallDocuments` (`Config/Jobs.luau` 1286). Its papers are picked up in
  Maplewood's Community Center lobby and taken over the bridge to Town Hall's reception
  (`Config/Groceries.luau` 171). It's Level 11, $250 and 100 XP. **Pay, XP and the unlock stay as
  they are.**
- **Why it never rang for her:** today it's one of 8 Westbridge jobs, its customer is the third to
  be introduced (at least 9 minutes after the welcome), and it's a delivery, so it shares the 30%
  delivery cap. Nothing puts it first.

The proposal, step by step:
1. **Her introduction comes first.**
   - Mrs. Bennett's introduction (from Mr. Collins: "Mrs. Bennett at Town Hall has papers to
     carry…") moves to the top of `WESTBRIDGE_INTROS`.
   - It follows the welcome 30 seconds later, not after the usual 3 minutes. The others keep the
     3-minute gap, counted from hers.
   - The new order: Mrs. Bennett, Mr. Ortiz, Mr. Sawyer, Mr. Hayes, Mr. Becker (after Mr. Ortiz),
     Mr. Dawson (after Mr. Hayes), Mr. Delgado. None of the "after" links involves her, so nobody
     waits on her call.
   - This changes when a customer becomes available, which Julie ruled out as a compensation. Here
     it's her own direction, so it's hers to approve.
2. **The welcome comes at once on reaching Level 11.**
   - Today the welcome waits for the message check, once a minute, and for the 2-minute quiet
     start after joining. Meanwhile Maplewood calls ring.
   - Proposed: it's sent the moment the player reaches Level 11, and for a player who joins at
     Level 11 without it, with the session's first call.
   - Everything else about messages stays: one at a time, and none during a job, as today.
3. **Her call rings next.**
   - While a Level 11 player has never finished the documents run, the next call is hers,
     in place of the pick. It rings at the normal moment: 5–12 seconds after a job ends, or the
     first call after joining. Never during a job.
   - Until she's introduced (the 30 seconds after the welcome), calls wait, at most 60 seconds.
     After that the normal calls carry on, so nothing ever stalls.
   - If her Town Hall site is taken (another player on it), the normal pick runs and hers comes at
     the next free moment.
   - It's chosen outside the pick, so the split, the ramp, the delivery cap and the customer
     balance start from the call after it. It counts in the recent lists, so it won't ring twice
     in a row (4b rule 1).
4. **If she's declined or missed:**
   - Julie's rule holds: a missed call never blocks a customer. The normal calls carry on straight
     away, with today's gaps (20 seconds after a decline, 45 after a miss).
   - Her call can be called back from Recent calls, like any call.
   - It's offered once more, after two other calls. After a second decline or miss
     it joins the normal rotation, where "never done" (4b rule 4) keeps it twice as likely. It's
     never put first a third time in a session.
5. **Players already partway through Level 11** (Julie's own save at 1,035 XP, anyone on version
   94):
   - The rule is "a Level 11 player who has never finished the documents run". It reads the
     saved `Stats.ByJob`, so it works for existing saves with **no new save field**. "Offered this
     session" is kept only for the play session, as Recent calls are.
   - If Mrs. Bennett is already introduced, her documents run is the first call of their next
     session.
   - If she isn't yet, her introduction is the next one due, ahead of anyone still waiting.
   - **Recommended:** the same rule for everyone, so a player who missed it still gets Westbridge's
     welcome run.
   - **The alternative, for Julie:** only for players with no Westbridge job done yet. Her own
     save would then not get it.
   - A player who declines it every time gets it first in each new session until they do it once.
6. **Level 12: not included.** At Level 12 the new work is Level 12's own. A Level 12 player who
   never did the run gets it through the normal rotation, at twice the chance.
7. **How it fits the ramp and the balance:**
   - For the first 3 minutes Mrs. Bennett is the only Westbridge customer known. The ramp gives
     Westbridge 70% × 2 jobs ÷ 4 = 35% of the calls after her first one.
   - The customer balance can't hold down a district's only customer: the average is herself.
     What stops her ringing back to back is rules 1, 2 and 5: never the same assignment twice
     running, recent offers weighted down, and half the chance for 3 calls after each of hers.
     In practice her lawn comes within the next few calls, and both slow down.
   - Mr. Ortiz arrives 3 minutes later, and the share rises as each customer is introduced.
8. **What it needs:**
   - `Config/MessageTexts` (the order) and `Config/Messages` (the 30-second gap);
     `MessageRules.westbridgeDue` (the first introduction's shorter gap) and `MessageService`
     (sending the welcome on reaching Level 11).
   - In `CallService`, a first-call step before the pick, with its session count. Tests.
   - No pay, XP, unlock or save change.
9. **One prop for Julie to look at:** the papers are carried in a Hartwell Hardware box
   (`Config/Groceries.luau` 173, `carry = "HartwellBox"`). A document box or envelope folder would
   suit Town Hall's papers. It's a small, separate prop change, and hers to decide.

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
| 8 | The first Level 11 call (4f), once Julie approves | Gameplay | About one turn, then one Studio turn; can go with piece 2 |
| 9 | Junction's way in (10b): wider doors or route links | World; Gameplay re-runs the route check | Small |
| 10 | The guide: the work named on the way, an entrance step, arrival on the floor, pointing to the work (10e) | Gameplay (`NavigationController`, `HudController`); Department 12 lays out the card (fix 3) | About one turn, then one Studio turn |
| 11 | The guide's state on the test readout (10c) | T&L's readout, with a line from Gameplay | Small |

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
  - **QA's reproduction** (2,000 sessions played her way, on the real `CallService`): she never
    calls in 0.7% of them, 1.1% with every Maplewood call declined. So her silence is unlikely to
    be chance. Mr. Delgado's is: 12–19%.
  - **The Studio check (2026-12-19 late, read-only Play, at her level and stars, 227):**
    - **Introduced:** both her jobs are on offer, her sites are free, and on a single pick she's
      the second most likely caller (14.9%, after Mr. Collins's 25.2%).
    - **After 39 real calls, all declined:** she rang twice (her lawn). Nothing changed in her
      offers or sites.
    - **After finishing a job for her** (each of her two): the same.
    - Her documents run didn't ring in those 39. It's a delivery, so it shares the 30% delivery
      cap with Maplewood's deliveries. Rung by hand it works.
  - **So the code and the Studio place work.** What's left is outside them:
    - her save: whether Mr. Collins's introduction of Mrs. Bennett is in her Messages (QA asked
      her through Executive Development);
    - or another player on the same server holding Town Hall's property all session (only a
      player can hold one; `JobService.isFree`).
  - The first-call proposal (4f) makes her documents run ring first either way.

## 10. Navigation, from her play (findings and proposals, not approved)

Her words: "a couple of times i got the straight yellow line instead of the dots". And at
Junction: "i was pointed to the direction of what i had to do once i got there but … it did not
bring me inside so i went in and then saw that i had to sweep. I was a little confused."

**a. When the guide falls back to the straight line.**
- The guide runs on the player's own device (`NavigationController`). It asks Roblox's route
  planner for a walking route for a figure 3.5 studs wide and 5 high, preferring paths to grass
  and roads (lines 293–305).
- If there's no route, it tries 4 more times with the start or the end moved 3.5 studs (lines
  312–335). If all of those fail, it shows the straight line, and tries again each time the
  player moves 5 studs (lines 549–560).
- **So the straight line isn't chance or lag.** It means the planner finds no way for a 3.5-stud
  figure to reach the pin. At a given place it happens every time.

Checked in Studio (2026-12-19 late, read-only Play, nothing saved). The routes were planned on
the player's side, with the guide's settings and its 5 tries.

**b. Junction (screenshots 05 and 08): a fault in the building, every time.**
- From Commerce Way, the courier entrance and the drivers' forecourt, there's **no route to Mr.
  Hayes's sweep pin**. That holds even for a figure 2 studs wide, so changing the guide's setting
  wouldn't help.
- The pin itself is fine: from inside the hall the route is found at once.
- **The ways in, one by one:**

  | Way in | What stops the route |
  |---|---|
  | The drivers' door (south front, x −291 to −287.4) | 3.0 studs clear between its frames. A character fits, but the route planner can't pass a gap that narrow. |
  | The check-in room behind it | Its doorway into the hall is also 3.0 studs, with a counter 3.8 studs from the wall. |
  | The office entrance (x −248 to −242) | Open, but the lobby is closed off from the staff side by the parcel counter. |
  | Load-out doors A1 and A2 (east) | Rolled up, but the Junction vans parked at stand A stand in front of them. |
  | Load-out doors B1 and B2 | Closed. |
- So the only way in on foot is a 3-stud door the planner can't use. The straight line is all it
  can show, from anywhere.
- **The fix is World's, one of two:**
  - widen the drivers' door and the check-in room's doorway to about 4.5 studs clear;
  - or keep them, and add route links (Roblox's `PathfindingLink`) through both, from the
    forecourt to the hall.
  - Gameplay re-runs this check after either.
- The same check should run on each indoor work area as it's built, starting with Wave A.

**c. Hartwell Hardware's counter (screenshot 01): not reproduced.**
- From Maple Market's and Threads's counters, the guide draws dots to it.
- So it does from Main Street's sidewalk, 4 to 12 studs from the shopfronts and up to 60 studs
  west of the door, where she was walking.
- East of x 227 Main Street ends in grass beyond the town's edge, and from there there's no route,
  but she wasn't there.
- **What Studio doesn't have:**
  - what was moving on the sidewalk at that moment;
  - what her phone had loaded.
- **Proposed, cheap:** show the guide's state on the test readout that's already on screen in her
  screenshots, for example "route: none (NoPath)". Each time a tester sees the straight line, the
  readout says why. This would be T&L's readout, with a line from `NavigationController`.

**d. The first call's own route: works.**
- From Maple Market's counter to the Community Center's lobby: dots.
- From the lobby to Town Hall's reception, 399 studs: dots.
- In Play her call rang, its guide led to "the Community Center's lobby", and it finished.

**e. Leading into the work area, and saying what the job is.**
- **Today, on the way:**
  - The card says "📍 Head to Junction Freight & Parcel · 121 m": the place, not the work.
  - The pin says "Mr. Hayes · 121 m".
  - The job's own words are in its config (`work = "a floor sweep"`, `done = "the sort floor"`),
    but only the phone call uses them.
- **Today, on arrival:**
  - A floor job counts as arrived within 1.5 studs of its floor area (`JobService.hasArrived`,
    line 1385). Junction's area is the whole hall, so that's at the wall, for example at a
    load-out door.
  - The guide then stops, and the dirt spots appear inside.
- **Proposal:**
  1. **Say the work on the way:** "📍 121 m · Junction Freight & Parcel · a floor sweep, inside".
     This goes on fix 3's card: Department 12's layout, with Gameplay's words. The pin would read
     "Mr. Hayes · floor sweep · 121 m".
  2. **An entrance step for indoor work:**
     - Upstairs apartments already have one (`aim`, `NavigationController` line 110): the guide
       leads to the unit's door, then into the room.
     - The same would go to each indoor work area (`Config/Floors`, and indoor counters): an
       entrance point, which the guide leads to first ("Junction Freight & Parcel · drivers'
       door"), then on inside.
     - It also keeps the dots outdoors when the inside has no route. At Junction that's only half
       the answer: the inside leg needs World's fix (10b) to show dots too.
  3. **Arrive on the floor, not at the wall:** a floor job counts as arrived once the player is
     inside the area, so the guide carries them through the door.
  4. **Then point to the work:** after arrival, if no dirt spot is within about 20 studs, the
     guide points to the nearest one. Window cleaning already does this for missed glass ("Dirty
     glass", `JobService` line 2209).
- **Whose:** `NavigationController` and `HudController` are Gameplay's. Department 12 lays out
  fix 3's card, and Gameplay reviews it. The entrance points come from the buildings: Gameplay
  reads them where a door is tagged, and World places any that aren't.

## 11. Built (Gameplay, slot 9, 2026-12-20, commit 4bce8cb)

Julie's approvals (2026-12-19, late), as Executive Development passed them on: L1, L2, L3 and L6.
Everything is from Level 11, so nothing below Level 11 changes. Pay, XP, prices, unlocks and the
save format are unchanged.

### L1, the call rules (`Config/Calls.pickCall`)

The draw is job first, then customer:
- each job family takes an equal share, split among its jobs, then among their customers;
- a job never done is twice as likely;
- a job finished in the last 8 calls is a quarter as likely;
- the same kind of work as the last call is half as likely;
- an assignment rung in the last calls is less likely: never on the next call, a quarter as likely
  for the two calls after, then half for three more;
- a customer from the last 3 calls is half as likely, and never twice running;
- within each district, no customer gets more than twice the district's average;
- the 30/70 Maplewood/Westbridge split, ramped in over Westbridge's first 4 job families.

If every weight is 0, the softer rules alone decide. There's one random roll.

| Measured | Result |
|---|---|
| Lune, 300 sessions of 50 calls with today's customers | Westbridge 70.0% of calls; all 8 Westbridge assignments in all 300 sessions; never the same assignment twice in a row; the busiest customer Mrs. Bennett at 15.1% of all calls; Mr. Collins 3.5% |
| Lune, a save like Julie's, 40,000 calls, all declined | Westbridge 69.8%; of Westbridge calls Mrs. Bennett 25.7% (cap 28.6%), each other customer 12.1–12.5% |
| Studio Play, the same save, 44 calls, all declined | 33 Westbridge; no repeats in a row; Mrs. Bennett 12 of 32, leaving out her forced first ring. That's about 1.5 sd high for 32 calls, and QA re-checks the cap on this save with the live offers |

### L2, Mrs. Bennett's documents run first (`Calls.FIRST_CALL`, `CallService`, `MessageService`, `MessageRules`)

- **Who gets it:** every Level 11 player whose `Stats.ByJob.TownHallDocuments` is 0, partway
  players included.
- **Her introduction:** if it was never sent, Mr. Collins's introduction of her goes at once, past
  the join quiet and the gap. That covers a save like Julie's, which met Mr. Hayes and later
  customers but never had her introduction. Her introduction now leads the Westbridge
  introductions; for a new arrival it comes 30 s after the welcome.
- **Her call:** it rings once the introduction is 10 s old. If no introduction comes within 60 s,
  normal calls carry on. A missed or declined first call comes back after two other calls, at
  most twice in all. After that she's rung by the normal rules, where a never-done job counts
  double.
- **Studio Play, a save like Julie's:** her introduction came 0.9 s after calls resumed, and her
  call 9.5 s later.

### L3, the document box

- The papers are carried in `Props.DocumentBox`: a lidded cardboard box with a white label,
  generated in Studio (2026-12-20, 1.25 × 0.84 × 0.86).
- The package in hand is now the job's own order (`EquipmentService.give`'s order). Before, it was
  the one the step's tool named, so the Box tool put Hartwell's box in the player's hands.
- No other job looks different: every other delivery's own package (Config/Groceries) is already
  the one its tool picks.
- Studio Play: the documents run carries the DocumentBox.

### L6, leading inside (`JobService`, `NavigationController`, `HudController`)

- **The work named on the way:**
  - the pin reads "Mr. Hayes  ·  floor sweep  ·  10 m";
  - the card reads "📍 20 m  ·  Junction Freight & Parcel  ·  a floor sweep, inside".
- **An entrance step at a `WorkEntrance`-tagged doorway:**
  - Junction's staff entrance (World's slot 8, the model's Site and Label attributes) is the
    only one so far;
  - the pin reads "Junction Freight & Parcel  ·  staff entrance";
  - within 5 studs of the doorway, or once on the floor, the guide moves on to the floor;
  - without a tag the guide goes straight to the floor, as before.
- **Arrival on the floor itself:** an indoor floor site counts as arrived only once the player is
  standing in it.
- **Then the nearest dirt:** once working, if the nearest dust is more than 24 studs away, the
  guide points to it ("Dusty floor"). It lets go within 16 studs.
- **The Junction route re-check (Studio Play, the guide's own planner settings):** the staff
  entrance and Mr. Hayes's sweep are both reached from:
  - Commerce Way, at the door, 120 studs west and 120 studs east;
  - the drivers' forecourt;
  - the office entrance forecourt.

  The doorway to the sweep pin is reached as well.

### Checks and what's next

- **Checks:** 349 tests pass. Studio matches disk for all 12 modules (listed under "Next save" in
  the shared save note).
- **Next:**
  - QA runs R1–R12 on 4bce8cb;
  - Department 12's fix 3 (the card) and fix 7 (the pin-label fade) build on this version, and
    Gameplay reviews them (L8);
  - the phone layout of the longer pin and card words isn't checked yet;
  - Executive Development saves in slot 12.

### QA's R11 and FC3 (Gameplay, 2026-12-20, branch `gameplay/level11-r11-fc3`)

QA's run on 4bce8cb (`docs/gameplay/call-sim/RESULTS_4BCE8CB.md`) passed 16 of 18 checks. These
two fixes make the approved rules do what they say. Pay, XP, unlocks and the save are unchanged.

- **R11, the customer balance (`Calls.balanceLimit`):**
  - **Before:** the biggest customers were cut to twice the average worked out *before* the cut.
    Cutting them lowers the average, so they ended above twice it. In Maplewood, Mr. Collins and
    Mrs. Foster reached 2.72× in one pick.
  - **Now:** they're cut to the exact limit. With the k biggest cut to c, the average is
    (U + k·c) ÷ n, so c = 2U ÷ (n − 2k): the smallest k that leaves the next customer at or under
    c. With two customers, nobody can be over twice the average, so there's no limit.
  - **The delivery cap:** it can lift the other customers back above the limit, so the two are
    taken in turn, at most `Calls.BALANCE_ROUNDS` (8) rounds a district. Where both can't hold
    (one big customer without deliveries beside small delivery customers), the delivery cap comes
    last and holds, as before.
- **FC3, the documents run back early (`Calls.firstCallHeld`, `Calls.withoutFirstCall`):**
  - **Before:** between her two rings, the normal pick could still choose it, which happened in
    2–6% of runs. That ring counted as her second, so the planned return never came.
  - **Now:** while it's held, CallService takes it out of the offers before the focus and the
    pick. Her lawn job stays in. If nothing else is on offer, a call still comes.

| QA's simulator on this branch | 4bce8cb | Now |
|---|---|---|
| One pick, a settled save: Maplewood's biggest customer | 2.72× | 2.00× |
| R11 without a course or Preferred Work, 1,000 calls a profile | 3.25× | 2.47× (Mrs. Foster, P12) |
| The same, 4,000 calls a profile (less sampling noise) | — | 2.19×, within QA's 2.2× |
| R11 with Preferred Work Landscaping (P9), as Julie allows | 6.67× | 6.75× (1,000 calls), 6.64× (4,000) |
| FC3, back after two other calls (FC-B, C, H, I) | 94–98% | 100% |
| The other 16 checks, 1,000 calls a profile | pass | pass |

- **Preferred Work and courses (R11p): Julie, 2026-12-20, "Yes, call more"**
  (docs/world/LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md, d758ff5).
  - With either on, about half the calls are narrowed to that work's jobs before the pick. The
    customers who do it may call more than twice their district's average: Mr. Collins reaches
    about 6.75× Maplewood's with Preferred Work Landscaping.
  - Within those focused picks, they're still balanced among themselves (twice their own
    average), so one customer can't take every focused call. Executive Development confirmed
    that's the question she answered. With neither on, the district limit holds.
- **The 2.47× at 1,000 calls is sampling noise.** P12 has about 270 Maplewood calls among 16
  customers, and R11 takes the highest of them all. The rule allows about 2.04× there, because
  the last caller's chance is 0 for the next pick, leaving 15 customers.
- **Checks:** 353 tests pass, with new ones for the exact limit, two customers cut together, the
  cap with the balance, the cap holding where both can't, and the hold. **QA: 18 of 18**
  (bd8d969, `docs/gameplay/call-sim/RESULTS_8C9C71A.md`), with the balance measured in the picks
  themselves: 2.00× at most (4bce8cb: up to 3.96×).

### Checkpoint 1 live: the session's rotation and "3 in 10" (Gameplay, 2026-12-20, branch `gameplay/12m`)

With checkpoint 1's 8 live (Julie's approval, 2026-12-20), QA's simulator showed two of its checks
failing that passed with today's 8. **R3** (every built Westbridge job rings in a 50-call session,
and the busiest at most twice the average) fell to 51–88%. **3 in 10** (no customer more than 3
times in any 10 calls) fell to 82–84%. Each job on its own still rang in at least 93% of sessions;
all 16 together, in 62%.

- **Why:** the draw is job first, so the 8 went where the jobs are: Mrs. Bennett has 4 of the 16,
  Mrs. Becker and Mr. Ortiz 3 each. And nothing in a session favoured a job that hadn't rung yet:
  CallService kept only the last 6 calls.
- **Two rules, both in `Calls.pickCall`** (pay, XP, unlocks, customers and the save unchanged):
  - **The session's rotation (`Calls.SESSION_RING_WEIGHT`, 0.35):** a job's chance is multiplied
    by 0.35 for each time it has rung this session more than the least-rung job on offer.
    CallService counts each job's rings in the session (a family together, like the draw's
    shares). The jobs that haven't rung come round first, and none rings far more than the rest.
    It's by job, not by customer and job: a first try by assignment gave a Maplewood job three
    customers offer three shares, and over QA's 4,000-call runs the same job came back to back
    six times as often (0.3% → 1.9%).
  - **No customer more than 3 times in any 10 calls (`Calls.CUSTOMER_IN_CALLS`):** a customer who
    has rung 3 times in the last 9 calls waits, unless nobody else can call. CallService keeps the
    last 9 calls (`Calls.SESSION_CALLS_KEPT`).

| QA's simulator (tools/call-sim) | 12m without the rules | With them |
|---|---|---|
| R3, sessions S1, S4, S5 | 84%/88%, 51%/72%, 83%/86% | 98%/100%, 96%/100%, 100%/98% |
| 3 in 10, S1 and S5 | 84%, 82% | 100%, 100% |
| R4, the same job twice in a row (worst profile) | 1.7% | 1.0% |
| R5, every Maplewood job rings | fails (Center Gardening never in P2, P6) | passes |
| R1, every Westbridge job 20+ times in each 1,000-call profile | fails (3) | fails (9; on main before the 8: 13) |
| R7, declining Maplewood moves Westbridge's share | +0.0, −4.7 | +0.7, +3.3 (main before the 8: −1.7, +3.3) |
| R2 and R6, Westbridge within 5 points of 70% in 300 calls | 66–72% | 64–74%: P3 at 193 of 300 |
| Westbridge's share at 4,000 calls a profile (Level 11) | 69.6% | 70.3% (no bike 70.2%) |
| The same job as the call before, 4,000 calls (Level 11) | 0.3% | 0.2% |
| The job seen in the 5 calls before, 4,000 calls | 4.7% | 2.6% |
| The busiest customer, Mrs. Bennett, share of all calls | 14.4% | 16.4% |

- **R2 and R6 at P3 are sampling.** The split is exact on every pick, so Westbridge's share is 70%
  by construction; 193 of 300 is 2.3 standard deviations under it, and at 4,000 calls a profile
  every Level 11 profile without Preferred Work or a course is at 70.2–70.5%.
- **Mrs. Bennett rises** because the rotation evens out jobs, and she has 4 of the 16: about a
  quarter of Westbridge's calls is her share by job. Her calls stay spread out (3 in 10 holds),
  and more customers' Level 11 jobs to come lower it.
- **Tests:** the rules one at a time (the rotation, by job, from the least-rung job; the 3-in-10
  wait and its fallback), and the Level 11 session test now runs the rotation as CallService
  does: all 16 ring in 285 of 300 fifty-call sessions, and each in at least 9 of 10. 373 pass.
