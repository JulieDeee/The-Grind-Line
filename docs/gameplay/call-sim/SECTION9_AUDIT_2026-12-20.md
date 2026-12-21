# Section 9: the call-selection simulations and the comparison with Julie's playtest (QA, 2026-12-20)

This is QA's part of section 9 of Julie's report
([PLAYTEST_2026-12-20_LEVEL_11_12_LIVE.md](../../world/PLAYTEST_2026-12-20_LEVEL_11_12_LIVE.md)): the
simulations, compared with what she saw.

Gameplay's part of the audit is separate: counts, eligibility, weights, history, cooldowns, targets
and call-backs.

**How it was run.**
- **Tool:** QA's call simulator (tools/call-sim). It runs the game's own CallService, Calls,
  MessageService and configs on a simulated clock, with one player and fixed seeds.
- **Rules simulated:** today's main (7e859a1) and version 94's (62c722a), the build of her Level 11
  playtest of 2026-12-19.
- **Studio:** nothing was run or changed there, and there was no Play.

**What's verified and what isn't.**
- **Verified in the simulator:** the figures in sections 1 to 5 below.
- **Verified by reading the code:** section 6's physical targets.
- **Needs Julie's live play:** anything about her own save and settings, which the simulator can't see.

**The raw results:**
- [AUDIT_7E859A1.md](AUDIT_7E859A1.md): today's main, nine profiles, each as one run of 4,000 calls and
  300 sessions of 50 calls.
- [AUDIT_V94.md](AUDIT_V94.md): the same profiles on version 94's rules.
- [VARIETY_7E859A1.md](VARIETY_7E859A1.md): today's main, 29 profiles of 4,000 calls each (every
  Preferred Work skill and course at Levels 11 and 12), by district, customer, job and unlock level.

Re-run them with:
- `lune run tools/call-sim/run -- --rev <rev> --audit`
- `lune run tools/call-sim/run -- --rev <rev> --variety`

## The profiles

All the saves are well used. Every Maplewood customer is a contact. The player has the bike with the
basket and panniers, and stands in Maplewood at the start.

| | Profile |
|---|---|
| A1 | Level 11, **just reached**: Westbridge's welcome and introductions start now. Accepts every call. |
| A2 | Level 11, just reached, **answered as Julie did**: Westbridge taken, 9 in 10 Maplewood calls declined. |
| A3 | Level 11, just reached, **Preferred Work Animal Care**, a skill with no Westbridge work. |
| A4 | Level 11, **settled**: every Level 11 customer met. Accepts every call. |
| A5 | Level 11, settled, Preferred Work Animal Care. |
| A6 | Level 12, **just reached**: Level 11's customers met, Level 12's introductions start now. |
| A7 | Level 12, settled: everyone met. |
| A8 | Level 12, settled, answered as Julie did. |
| A9 | Level 12, settled, **Preferred Work Automotive Care**. |

## 1. District distribution

Westbridge's share of all calls, over 4,000 calls:

| Profile | Today (7e859a1) | Version 94 |
|---|---|---|
| A1 Level 11, just reached | 69.9% | 44.1% |
| A2 Level 11, just reached, her way | 70.7% | 43.8% |
| A3 Level 11, just reached, Animal Care | 35.5% | 22.1% |
| A4 Level 11, settled | 70.5% | 45.2% |
| A5 Level 11, settled, Animal Care | 35.7% | 22.2% |
| A6 Level 12, just reached | 69.9% | 69.6% |
| A7 Level 12, settled | 68.8% | 68.8% |
| A8 Level 12, settled, her way | 69.9% | 69.3% |
| A9 Level 12, Automotive Care | 80.8% | 83.9% |

**What these show.**
- **Today:** Julie's approved 70% for Westbridge holds at both levels, from the moment Level 11 is
  reached.
- **Version 94:** gave Westbridge about 44% at Level 11. It reached 70% only at Level 12.
- **With Preferred Work or a course on Animal Care:** Westbridge falls to about 35%. Half the calls
  then go to that skill, and its only work is Maplewood's dog walks from below the six-level window
  (50% of all calls).
- **The Preferred Work skills, settled saves (VARIETY_7E859A1.md):**

  | Skill | Westbridge at Level 11 | At Level 12 |
  |---|---|---|
  | Animal Care | 34–36% | 34–36% |
  | Logistics | 51% | 72% |
  | Property Maintenance | 58% | 67–69% |
  | Cleaning and Landscaping | 68–71% | 69–71% |
  | Automotive Care | 80% | 80% |

## 2. Unique assignments offered

**Today, over 4,000 calls:**

| | Jobs that rang (of eligible) | Assignments that rang (of eligible) |
|---|---|---|
| Level 11 | every job, 27 of 27 (16 of them Westbridge's) | 46 of 48 |
| Level 12 | every job, 31 of 31 (25 of them Westbridge's) | 46–47 of 49 |

The few assignments that never rang are in section 5.

**In one sitting of 50 calls:**

| | Today | Version 94 |
|---|---|---|
| Level 11, different Westbridge jobs | 15.9–16.0 of 16 | 7.3–7.6 of 8 |
| Level 12, different Westbridge jobs | 22.4 of 25 | 14.6 of 17 |
| With Preferred Work Animal Care, Level 11 | 13–14 | – |

## 3. Assignment and customer frequency (today, 4,000 calls)

**Westbridge jobs are even:**
- At Level 11 (A1, A4), the most-offered job has 6.3–6.4% of Westbridge's calls and the least-offered
  5.9–6.2%. The average is 6.25%.
- At Level 12 (A7), the range is 2.6% (Kitchen Supply) to 4.8% (Event Setup).

**Busiest customers:**
- At Level 11, Mrs. Bennett has 17% of all calls, with four jobs. Mrs. Becker and Mr. Ortiz have 13%.
- At Level 12, Mr. Ortiz, Mrs. Becker and Mrs. Bennett each have about 11%.
- Without a focus skill, no customer is above twice their district's average (R11, checked in the pick
  itself by the standard run, last on f8a93d8).

**Mr. Delgado:**
- 3.3–4.5% of all calls without a focus.
- **32.6% with Automotive Care** (A9): he is the only Westbridge customer with that skill's work.
  Julie's decision of 2026-12-20 lets a focus skill's customers call more.

## 4. Repeats

**Today, over 4,000 calls:**

| Profile | The same job as the call before | The same customer as the call before | The same job with one call between | The job in the 5 calls before |
|---|---|---|---|---|
| A1 Level 11, just reached | 0.4% | 0% | 0.8% | 4.2% |
| A4 Level 11, settled | 0.2% | 0% | 0.7% | 3.3% |
| A7 Level 12, settled | 0.6% | 0% | 1.2% | 6.4% |
| A3 Animal Care, just reached | 7.4% | 0% | 14.1% | 39.4% |
| A9 Automotive Care | 0.1% | 0% | 16.4% | 32.2% |
| Version 94, A1 and A4 (for comparison) | 0.8% | 0% | 3.0–3.3% | 19–20% |

**In one sitting (300 sessions of 50 calls):**

| Profile | A customer 3 times in 5 calls in a row | A job 3 times in 5 calls in a row | **Mr. Delgado** 3 times in 5 calls in a row |
|---|---|---|---|
| A1 Level 11, just reached | 12% | 1% | **0%** |
| A4 Level 11, settled | 11% | 1% | **0%** |
| A6 Level 12, just reached | 8% | 5% | **0%** |
| A7 Level 12, settled | 9% | 3% | **0%** |
| A8 Level 12, her way | 11% | 6% | **0%** |
| A9 Automotive Care | 97% | 97% | **97%** |
| A3 and A5, Animal Care | 24–28% | 98–99% | 0% |

- **With Animal Care,** the dog walks from below the window ring 3 times in 5 calls in nearly every
  sitting.
- **No customer** rings twice in a row in any profile.
- **Mr. Delgado with one call between:** 0–0.8% of his calls without a focus, 49% with Automotive Care.

## 5. Eligible but never offered (today)

Three Maplewood pressure washes almost never ring, although CallService offers them. The profiles
counted are the 38 runs of 4,000 calls: the variety run's 29 and this audit's 9.

| Assignment | Never rang | In the base profiles (calls in 1,000) | At 7367ced, before f71d286 and 2bb13d8 |
|---|---|---|---|
| **Mr. Collins's PressureWashing** (Community Center) | 30 of 38 profiles | 0.0–0.2 | 0.8–3.5 |
| **Mrs. Foster's PressureWashing** (Maplewood Park) | 23 of 38 | 0.0 | 1.2–6.8 |
| **Mr. Russo's PressureWashing** (Maple Market) | 6 of 38, all at Level 12 | about 4 at Level 11, 0.2 at Level 12 | – |

- **Other pressure washes:** the same job at other customers rings 2–9 times in 1,000.
- **These customers' other jobs** ring normally. Mr. Collins's leaf blowing at the same Community
  Center rings 3 times in 1,000.
- **What the three have in common:** they're the pressure washes whose wash place is a public
  property's shared place (Config/Leaves `PLACES[address]`, via Leaves.washFor). The others wash a
  house's or a shop's own.
- QA hasn't found the rule that leaves them out. That's for Gameplay's audit: "jobs excluded by other
  eligibility conditions".
- **Version 94:** nothing eligible was never offered.

## 6. Physical targets (by reading the code, main 7e859a1)

CallService offers one work site per customer and job (JobService.siteFor: the first free slot). So in
the simulator, a repeated assignment is a repeated target: today about 2–3% of calls have the same
site as one of the 5 calls before. What varies inside a site comes from JobService.

| Kind of work | What the job works on | The same every time? |
|---|---|---|
| **Exterior Detail, Precision Auto Spa** | One Vehicle model: the nearest to (654, −516) under Westbridge.MotorRow.AutoSpa.Vehicles, within 12 studs. It's chosen once, when the server starts (JobService.addWorkSites → workCar), and kept for every job. | **Yes. The Spa's other vehicles are never used.** This is section 3's "same vehicle". |
| **Grounds cleanup, Mrs. Foster (Maplewood Park)** | Two places, the park paths and the playground (Config/Grounds). siteFor offers the first free one. | **Yes, for a player alone: always the paths.** The playground is used only while another player holds the paths. |
| **Window cleaning** (Harvest Foods' storefront and the Maplewood shops) | The panes nearest the front, up to the step's most spots (Windows.choose, by distance). | **Yes, the same panes every time.** |
| Car wash at a Maplewood house | The lot's one model named Car. | Yes, one car per house, by design. |
| Leaves, lawns, litter and yard, sweeps, washes on the ground | The customer's one area. The spots are a new random pick of its open cells each job (Grid.pick at the step's coverage). | The area is the same; the layout changes. |
| Event setup, fence painting, delivery routes | Fixed marks, boards and stops. | Yes, by design. |
| Grocery orders with slots | The first free slot. | Yes, for a player alone; slots exist for several players at once. |

**A note for section 4 (World, with Gameplay).**
- **How a spot is kept clear today:** the yard and area layouts (layoutSpots) leave a cell out only if
  a part that collides and isn't invisible fills a box 0.05 to 0.85 studs above the ground there. They
  use Workspace:GetPartBoundsInBox, which skips parts with CanQuery off.
- **Why a vehicle may not count:** a parked vehicle whose body is non-queryable, doesn't collide, or
  sits higher than 0.85 studs doesn't block the cells under it. Litter can then be placed beneath it.
- **The Spa's cars:** they're non-queryable outside the car steps (the 12p fix).
- **This is a likely cause of Sawyer's litter under a vehicle, not yet confirmed.** Confirm it in
  Studio on Sawyer's parked vehicle.

## 7. Compared with Julie's observations

### Section 2: about 50 Level 11 calls, about 9 Westbridge, four jobs, none from Mrs. Bennett or Mr. Delgado

**Westbridge calls in 50, over 300 sessions:**

| Profile | Today | Version 94 |
|---|---|---|
| A1 Level 11, just reached | 35.1 (lowest session 28) | 20.1 (16–24; lowest 11) |
| A2 Level 11, her way | 35.0 (lowest 27) | 17.2 (13–22; lowest 8) |
| A3 Level 11, Animal Care, just reached | 18.1 (14–22; lowest 9) | 10.1 (7–13) |
| A4 Level 11, settled | 35.2 (lowest 25) | 22.0 (18–27; lowest 13) |
| A5 Level 11, Animal Care, settled | 17.8 (13–22; lowest 6) | 11.1 (8–14) |

**Her pattern, sitting by sitting:**

| | Today | Version 94 |
|---|---|---|
| At most 4 different Westbridge jobs | **0 of 1,500 Level 11 sittings**, the Animal Care ones included (they average 13–14 different jobs) | 0% without a focus, 8–13% with Animal Care |
| No call from Mrs. Bennett | **0% of sittings, except 1% with Animal Care.** Her Town Hall Documents is the first Level 11 call (Calls.FIRST_CALL). | 0–8% |
| All her Westbridge jobs (Junction's sweep, Sawyer's yard, Harvest Foods' windows, the Travel Center's wash) | 4 of today's 16 Level 11 Westbridge jobs | 4 of version 94's 8: StorefrontWindows, TownHallDocuments, TownHallLawn, ForecourtWash, ExteriorDetail, WarehouseSweep, FrontageLeaves, YardCleanup |

- **QA's earlier version 94 run** (RESULTS_V94.md, S7) explains the rest: if Mrs. Bennett's two jobs
  and Mr. Delgado's had no work site, the sittings average 12.4 Westbridge calls (8–16) from 4.6
  different jobs. That's her report.
- **Answer: section 2 matches version 94's build, not today's.**
  - Today, no profile reproduces it: not a fresh Level 11, not her answering, and not Preferred Work on
    a skill with no Westbridge work (the most Maplewood-heavy setting, still 18 Westbridge calls in
    50 from 13–14 jobs, with Mrs. Bennett always calling).
  - The fixes that answered her version 94 report went live from version 97: the 70% split from
    Level 11, the rotation and the customer balance. Checkpoint 1's 8 jobs came in version 100.

### Section 3: her Level 12 list and Mr. Delgado three times in about 10 minutes

**Her Level 12 list matches today's build.**
- Three of its Westbridge jobs are checkpoint 1's, from version 100, and so newer than version 94:
  Produce Forecourt Wash, Forecourt Leaf Clearing (Mr. Hayes) and Lobby and Hall Sweep.
- Its nine Westbridge assignments are 9 of today's 25 at Level 12.
- A Level 12 sitting today offers 22.4 different Westbridge jobs in 50 calls, so nine different jobs in
  her first dozen or so Westbridge calls is what today's rules give.

**Mr. Delgado three times in about 10 minutes, two of them with one other job between:**

| Today's rules | Mr. Delgado's calls in 50 | 3 times in 5 calls in a row | With one call between |
|---|---|---|---|
| No focus (A6–A8) | 1.9–2.0 | **0 of 900 sittings** | 0–0.8% of his calls. Another customer always comes between, and usually more. |
| **Automotive Care, Preferred Work or a course** (A9) | 16.9 | **97% of sittings** | 49% of his calls |

- **Answer: today's rules give what she saw only if she had Automotive Care as Preferred Work or a
  course.** If she didn't, something outside the simulator caused it, such as a call-back or rejoins.
  That needs her setting, and if it was off, a Studio Play on her kind of save.
- **The same car each time is in the code** (section 6), whatever her settings.

**The question for Julie:** was Preferred Work or a course set during section 3, and on which skill?

## 8. What the simulator doesn't see

- **Call-backs:** the player chooses these outside the pick.
- **Several short sessions:** each join waits 2 minutes before an introduction.
- **Real job times:** it uses each call's time. Real jobs end sooner, see
  gameplay-job-times-2026-12-20.
- **Another player holding a property.**
- **Anything in the map:** sites, cars and blocked spots.

Those need Studio or her live play.

## 9. How QA checks the section 2, 3 and 9 fixes before they're saved

Against her acceptance criteria (section 10):

1. **Westbridge's frequency and variety:**
   - this audit on the fix's commit;
   - each profile's Westbridge share within 2 points of today's;
   - every eligible job and assignment rings in 4,000 calls (section 5's three pressure washes
     included);
   - nothing above twice the district's average without a focus.
2. **Repeats:**
   - "Mr. Delgado 3 times in 5 calls" and "a job 3 times in 5 calls" no higher than today without a
     focus;
   - with a focus, whatever Julie decides for a focus skill's customers (today 97% for Mr. Delgado
     with Automotive Care, under her 2026-12-20 rule).
3. **Vehicles at Precision Auto Spa:** in a Studio Play, three Exterior Details in a row use different
   Spa vehicles when several are free. Each vehicle used lays out its spots and the job reaches 100%.
   The same check goes for any other multi-target site the fix covers: Mrs. Foster's playground, and
   window panes if rotated.
4. **Rewards unchanged:**
   - the tests;
   - one Play per changed job type: pay, tip, XP and the star as approved.

Each result is marked "verified in Studio", or "needs Julie's live playtest" for her own save, her
settings, and how it feels over a long session.

## 10. Her answer on section 3: Automotive Care set partway through (added 2026-12-20)

**Her answer**, verbatim: "automotive care but i did half way thorugh". So she switched Preferred Work to
Automotive Care partway through her Level 12 play.

**The profile.** The simulator's `--switch` mode
([SWITCH_0AEB314.md](SWITCH_0AEB314.md), main 0aeb314; the same run with two more measures on
494d71c, [SWITCH_494D71C.md](SWITCH_494D71C.md), the baseline for Gameplay's commit) plays her way:
- a settled Level 12 save, accepting every call;
- 300 sittings of 50 calls for each profile;
- Automotive Care switched on with CallService's own "Prefer" action, once call 25 is answered and its
  job is over;
- timing at the calls' own times, and at a quick player's pace: 35% of the call's time, about what
  Gameplay measured, since most Westbridge jobs end at their minimum;
- each half of the sitting counted apart.

**Today's rules, quick pace** (about 47 minutes for 25 calls):

| | No Preferred Work | Before the switch (calls 1–25) | **After the switch (calls 26–50)** |
|---|---|---|---|
| Mr. Delgado's calls (mean) | 1.0 | 1.0 | **8.4** |
| His most in any 10 minutes (mean) | 0.8 | 1.0 | **3.0** |
| Sittings with 3 or more of his calls in 10 minutes | 0% | 4%* | **91%** |
| Sittings with 3 of his in 5 calls in a row | 0% | 2%* | **73%** |
| Same job in the 3 calls before | 2–3% | 2% | **25%** |
| Same customer in the 3 calls before | 7–8% | 7% | **27%** |
| Automotive Care's share of calls | 4% | 4% | **34%** |

\* These are windows that start before the switch and run past it.

**Today's rules, at the calls' own times** (about 90 minutes for 25 calls):
- the same picture, but 10 minutes holds fewer calls;
- his most in 10 minutes is 2.0, and 3 in 5 calls in a row happens in 75% of sittings.

**What it shows.**
- **Her section 3 is what today's rules give** once Automotive Care is on: three Exterior Details within
  about 10 minutes, two of them with one job between.
- **Her "Yes, call more" works as built.** Automotive Care rises from 4% to 34% of calls straight after
  the switch.
- **At Level 12, Automotive Care's work in the six-level window is Mr. Delgado's Exterior Detail alone.**
  - The skill's other job, the Maplewood car wash (Priya's and Kim's, Level 2), is below the window.
  - So every Automotive Care call is his, and "call more" for the skill means calling him more.
  - A repeat fix that limits him lowers the skill's share, unless other Automotive Care work comes in,
    for example the car washes from below the window, as Animal Care's focus already does with the
    dog walks.
  - **Julie's answer** (roadmap 494d71c), verbatim: "ok so that just means we need different jobs for
    automotive care. there are alot of car companies im sure we can fit it quick."
  - **What's planned:** Gameplay builds one detailing job at each Motor Row car business, offered by
    its manager and rotating through that business's own cars, together with the repeat fix.

**QA's pass lines for that commit.** On this profile, at the quick pace, after the switch:
- **Mr. Delgado:** 3 or more of his calls in 10 minutes, and 3 in 5 calls in a row, well below
  today's 91% and 73%.
- **Any one customer, Motor Row's new managers included:** 3 or more times in 10 minutes, well below
  today's 91% after the switch. It's 11–12% of sittings with no focus.
- **Repeats:** the same customer and the same job in the 3 calls before, close to the no-focus
  figures (7–8% and 2–3%).
- **Automotive Care's share:** at least today's 34%.
- **Every new job rings:**
  - each Motor Row detailing job is in the switch report's Automotive Care table, with calls after
    the switch;
  - it rings in the audit's 4,000-call runs (nothing new on the never-offered list);
  - it isn't `pending`, unless Julie hasn't yet approved its pay and XP under the framework.
- **Elsewhere:** the audit's other figures unchanged (sections 1 to 5), apart from the new jobs.
- **The cars, in a Studio Play:**
  - at each business, three details in a row use different vehicles;
  - each vehicle used lays out its spots on the paint, and the job reaches 100%;
  - the cars aren't queryable outside their step (as 12p checked for the Spa).
- **Pay, XP and rewards:** the tests, and one Play per new job: the pay, tip, XP and star as set.

**Julie's car-count rule** (roadmap d291fdf), verbatim: "they should really be cleaning about 3 to 4
cars so we can make this a level thing 2 cars lower pay lower xp level 11, 3 cars level 12, 4 cars
level 13 and so on probably cap at 5 cars".
- So a detailing job cleans 2 cars at Level 11, 3 at Level 12, 4 at Level 13, and 5 from Level 14 on.
- Fewer cars pay less, with less XP.
- This replaces Exterior Detail's $315 for one car. Maplewood's Level 2 car wash is unchanged.

**Pass lines it adds to that commit:**
- **The count, in a Studio Play:**
  - each detailing call at Level 11 has 2 different cars, and at Level 12 has 3;
  - the count follows the player's level when the call rings;
  - the call, the job panel and the result all say the same number.
- **The cars:**
  - within one job, no car comes twice;
  - across calls, they rotate through the business's own cars;
  - each business has enough eligible vehicles for its highest count in the game. Today that's 3,
    and 5 once Level 14 opens. They don't have to stand in one place (Julie, below).

**Julie's answer on where the cars stand** (roadmap dd8e71b), verbatim: "maplewood stays the same.
each place does not have to have 5 cars in it. it could be 2 here and 3 there."
- So a job's cars can be split across spots, for example 2 in one place and 3 in another.
- No lot needs 5 cars, and none are added for it.
- Maplewood's car wash is unchanged.

**Pass lines it adds,** in a Studio Play at each business:
- **The cars of one job:** all different, wherever they stand. No car comes twice, including across
  its spots.
- **The trail:** each spot's trail leads to the next. When the cars at one spot are done, the
  marker and trail move on to the next spot's first car, and the last car's leads to the finish.
  There's no stop with nothing to show where to go, and no trail pointing back at a spot already
  done.
- **Progress:** it counts every car across all the spots, so 100% comes only with the last car at
  the last spot.
- **The panel:** whatever count it shows, it agrees with the cars done and left across all the spots.
- **Riding between spots:** it's part of the measured game time that the pay and XP table is built
  from.
- **Pay and XP:**
  - each count's pay and XP match Gameplay's framework table for that count, which comes from each
    count's measured game time;
  - fewer cars never pay more;
  - the call, the panel and the reward show the same figures;
  - a Maplewood car wash's pay and XP are unchanged.
- **Completion:**
  - the job reaches 100% only when every car is done;
  - Finish at 85% works as on other jobs, at the lower quality;
  - no car can be skipped by finishing early;
  - the server's minimum covers all the cars.
- **The title with the count:** it fits the active job panel in full on the iPhone 7 and the iPhone 17
  Pro emulators, along with the customer, the business, the distance, the progress and the pay.
- **Levels 13 and 14:** these levels aren't open yet, so their counts (4 and 5), pay and XP are
  checked in tests only, which must show them.
- **The simulator:** a detailing job now takes longer the more cars it has. So "3 or more in 10
  minutes" partly falls by itself. The calls-based measures (3 in 5 calls, the same customer or job
  within 3 calls) decide the repeat fix.

**Julie's answer on cars at other businesses** (roadmap 8d27bf1), verbatim: "it could be the auto
spas job they were hired by the companies".
- So a job whose cars are at other companies' lots can be Precision Auto Spa's (Mr. Delgado's): the
  Spa is hired by those companies.
- **The proposal:** each manager's own-lot detailing stays as planned. Mr. Delgado also offers
  contract details across the companies, kept apart by the repeat rule so he doesn't take most
  Automotive Care calls.

**How the pass lines take it:**
- **Mr. Delgado's measures count every call of his:** Exterior Detail and each contract job. The
  same holds for "3 or more in 10 minutes", "3 in 5 calls" and the same customer in the 3 calls
  before, with the same targets.
- **The switch report** lists each contract job as an Automotive Care assignment of its own, with
  its calls after the switch. It also gives Mr. Delgado's share of Automotive Care calls after the
  switch, against the managers' together. Under half would match the proposal's "doesn't take most
  Automotive Care calls". That's a figure for Julie's decision, not a pass line, until she confirms
  the proposal.
- **The cars:**
  - a contract job's cars are all different, at whichever lots they stand;
  - the same car doesn't come up in two detailing jobs in a row, whoever offers them. That covers a
    contract and that lot's manager's own job.
- **In Studio:** one contract detail, as well as the managers' own. Its trail leads from lot to lot
  and its pay and XP follow the framework for its car count. The ride between lots is in the
  measured game time.

## 11. QA's check of Gameplay's playtest fixes (branch 8740651, 2026-12-21): the call side PASSES

**What was checked:** Gameplay's branch `gameplay/playtest-fixes` at 8740651 (made from main d54ff89).
It has the repeat rule, the pressure-wash balance (`Calls.trimTo`), targets taking turns, the litter
rule, and the six detailing jobs at 2–5 cars. QA checked it as it is, and merged with today's main.
- **The merge:** it merges onto main with no conflicts (merge tree c14d092 on be389a1). Main's later
  1af4d4f changes only the roadmap. QA's runs used scratch copies; nothing was checked out here.
- **Not checked here:** everything on the map. Cars, panes, litter cells, markers and the guide are
  Gameplay's Studio turn 12u + 12v. The Studio pass lines above (sections 9 and 10) are checked
  there.

**The tests:** 394 of 394 pass on the branch, and 397 of 397 merged with main.

**QA's file:** the harness gets two stand-ins, `JobService.carsReady` (true) and `chooseCars` (nil),
because the simulator has no cars. run.luau is unchanged. Accepted. The simulator times every detail
at the 2-car 70 s.

**The switch profile** ([SWITCH_8740651.md](SWITCH_8740651.md), 300 sittings of 50 calls, merged
with main). Every pass line in section 10 is met:

| QA's pass line (after the switch, quick pace unless said) | Main (494d71c's baseline) | 8740651 + main |
|---|---|---|
| Mr. Delgado 3 or more in 10 minutes, sittings | 91% | 0% (all 12 rows) |
| 3 of his in 5 calls in a row, sittings | 73% | 0% quick; 1.7–2.7% at the calls' own times |
| Any one customer 3 or more in 10 minutes | 91% | 0% (all 12 rows) |
| Same job in the 3 calls before (no-focus line: 2–3%) | 25% | 0.6–0.9% |
| Same customer in the 3 calls before (no-focus line: 7–8%) | 27% | 6.1–7.0% |
| Automotive Care's share of calls (at least 34%) | 34% | 48–50% |

- **Every new detailing job rings after the switch.** Each of the seven is 13–17% of Automotive
  Care's calls. None of that work comes from below the six-level window.
- **A figure for Julie, not a pass line:** after the switch, Mr. Delgado's two jobs take 32–34% of
  Automotive Care's calls, and the five managers 66–68%. That's under half, as the contract proposal
  said.
- **The quick run, 40 sittings,** gives exactly Gameplay's figures (same seeds).

**The audit** ([AUDIT_8740651.md](AUDIT_8740651.md), against [AUDIT_7E859A1.md](AUDIT_7E859A1.md)'s
rules as on main now):
- **Westbridge's share, within 2 points of today's:**
  - met in the 6 profiles with no focus (69.8–70.3%);
  - A9 (Automotive Care) is +3.9: 7 new Automotive Care jobs are in Westbridge, so that's the new
    jobs;
  - **A3 and A5 (Animal Care) are +3.1 and +4.2, outside the line.** In sittings, Westbridge goes
    from 18 to 20 calls of 50.
  - Why: Animal Care's only work is the two dog walks, from below the window, with few customers.
    The repeat rule holds them back more often, and then the focus gives way to all the work, as
    the fix intends. So Animal Care's focus brings about 44% of calls instead of 50%.
  - Variety improves: a job 3 times in 5 calls goes from 98% to 85% of sittings.
  - **For Gameplay to confirm it's the intended trade.** It's not a failure.
- **Repeats in sittings, with no focus:** "a job 3 times in 5 calls" and "Mr. Delgado 3 times in 5"
  are no higher than today. A7's 3.0% → 7.0% in 300 sittings was noise: over 2,000 sittings it's
  4.7% on main and 5.0% on the branch. "A customer 3 times in 5" falls in every profile.
- **The three pressure washes (section 5):**
  - **The audit's one long run of 4,000 calls** still never offers Mr. Collins's wash, or Mrs.
    Foster's at Level 11. Mr. Russo's now rings.
  - **In sittings, all three ring.** Calls per 30,000 calls in 600 sittings of 50:

    | Level | Mr. Collins: main → branch | Mrs. Foster: main → branch | Mr. Russo: main → branch | The other 11 washes on the branch |
    |---|---|---|---|---|
    | 11 (A4) | 14 → 65 | 42 → 101 | 114 → 94 | 101–136 each |
    | 12 (A7) | 34 → 135 | 124 → 167 | 73 → 156 | 129–216 each |

  - So the trim works as Gameplay says. Mr. Collins's is still the rarest, but in the same range.
- **A caveat about the long run (QA's tool):**
  - **What happens:** one session of 4,000 calls is about 200 hours without leaving. Over that, the
    rotation's weight for a family rung far more often (0.35 to the power of how many more times it
    rang) drops to zero.
  - **The effect:** when every offer's weight is zero, the pick falls back to the soft weights, and
    the last caller can ring again. That's A9's 3.6% "same customer as the call before" (main 0.0%).
    It's all Mr. Delgado, and all after call 2,000 of the run.
  - **In sittings it never happens:** there were 0 repeats of the last caller and 0 fallbacks in
    the switch profile's 1,800 sittings of 50 calls (1,200 of them with Automotive Care). There
    were also 0 in single sessions of 200 to 2,000 calls.
  - **From now on,** QA reads "never offered" and repeats from sittings, and treats the long run
    only as a guide.
- **One small change, not a failure:** "no call from Mrs. Bennett" in a Level 12 sitting is 0.7% of
  2,000 sittings (main 0.0%). There are 6 more jobs to share the calls.

**Pay and XP, framework (tools/pay-xp/framework, merged):**
- All seven detailing jobs are "playable", not `pending`, at $145 and 120 XP for 2 cars. That's 77.0
  XP a minute, above the Maplewood check.
- **By hand from Config/Detailing:**
  - 3 cars: $190, 150 XP;
  - 4 cars: $250, 185 XP;
  - 5 cars: $315, 225 XP, the approved Exterior Detail.
  - Fewer cars never pay more.
- The tests check each count for every job, including Levels 13 and 14.

**By reading the code:**
- **The repeat rule** (`Calls.heldBack`, from Level 11) is the same check in the focus and the pick.
- **The trim** (`Calls.trimTo`) keeps each customer's total limit.
- **A ringing detail's cars** are held with its property, and the pay goes by the cars taken.
- **One small thing for Gameplay:** `pendingCars[player]` isn't cleared when a player leaves
  (`dropFor`). It's a small leftover table entry, not a gameplay fault.

**Still to come:** Gameplay's Studio turn 12u + 12v, with the Studio pass lines in sections 9 and 10.
None of this goes in a save before QA has checked that turn.

## 12. QA's check of Gameplay's Studio turn 12u + 12v (branch 1a3827f, 2026-12-21)

**What was checked:** Gameplay's results from its Studio turn: three short Plays at Level 12 on a test save, nothing saved, written up in gameplay-playtest-fixes-2026-12-21.md, "Results". The branch is now 1a3827f: 8740651, then main merged in (a412255), then two fixes found in the Plays.
- **9681a57:**
  - on a library vehicle, the spots skip anything that can't be seen (Transparency 0.99 or more, or a name ending in "Collider");
  - a detail starts on, and prefers, cars that no detail had in the last 10 minutes.
- **1a3827f:** a library vehicle's roof cell is kept only if a player on the ground can reach it from the nearest side or end.

QA read both fixes, ran the tests and checked Studio afterwards. QA didn't Play the branch itself: it isn't in Studio.

**The code (QA read it):** both fixes do what they say.
- The hidden-part test only applies to library vehicles. Maplewood's car wash car is as before.
- The roof filter uses the job's own reach. A pro tool gets the same spots.
- `detailedAt` is set when the job starts, not when it rings, so a declined call takes nothing.
- When every free car was detailed lately (the Spa's three), the rotation goes on as before.
- The call side is unchanged since 8740651 (Calls, CallService and the configs). Section 11's figures stand.
- **Tests:** 397 of 397 on 1a3827f. The four new checks read the code's text, so the Plays are what show the fixes work.

**Studio afterwards: PASS.** QA's read-only check in Edit, changing nothing:
- all 14 synced modules equal main's in bytes and Adler-32;
- Detailing isn't there.

**The Studio pass lines (sections 9 and 10), from Gameplay's Plays:**

| Pass line | Result |
|---|---|
| Three details in a row use different vehicles | PASS where the lot allows. Two Exterior Details at the Spa start on different cars. Ms. Young's lot detail, then Mr. Delgado's contract, take different cars (9681a57 fixed it). |
| Within one job, no car comes twice | PASS: 3 different cars in each of the 7 details. |
| Each car's spots on the paint, and the job reaches 100% | PASS: every spot reachable, and each detail Perfect. The Fleet detail has 309 spots, all on visible paint (9681a57 and 1a3827f fixed it). |
| The cars aren't queryable outside their step | PASS by reading. A car takes queries only while its spots are laid out, in one go with no wait, and goes back even on an error. Colliders are never changed. |
| Level 12's count: 3 cars on the call and in the reward | PASS: "$190 · <name> · 3 cars"; paid $190, 150 XP, Perfect, for the 6 jobs that rang. That's the framework's 3-car terms. |
| The server's minimum covers all the cars | PASS by reading: 15 s a car, and pay goes by the cars taken. |
| Mrs. Foster's places take turns | PASS: 1, 2, 1. |
| Litter not under vehicles or up on things | Sampled only: Sawyer's yard, 2 jobs of 24 spots, all within the bag's reach. |
| **Each business has enough eligible cars for today's highest count (3)** | **FAIL at Westbridge Auto Service: 0 cars with room, so Mr. Ellis's Service Detail never rings.** It's a map fix for World. Gameplay measured the 3 yard cars' ends 1.2 to 1.3 from the fence. |

**Mr. Ellis on the call side.** QA ran the switch profile with his lot's cars not ready, as in the game now ([SWITCH_1A3827F_NO_ELLIS.md](SWITCH_1A3827F_NO_ELLIS.md)). After the switch, at the quick pace:
- Mr. Delgado 3+ in 10 minutes: 0%. 3 of his in 5 calls: 0%. Any customer 3+ in 10 minutes: 0%.
- Same job in the 3 calls before: 0.7%.
- Same customer in the 3 calls before: 7.0–8.0%, the top of the 7–8% line (7.1–9.0% over both halves and paces).
- Automotive Care: 48–49% of calls.
- Mr. Delgado's two jobs: 38–40% of Automotive Care's calls (32–34% with Mr. Ellis).

So the pass lines still hold. The code meets the empty lot safely, with no call and no broken job. **It doesn't hold the branch back from main.** World's fix comes before Julie plays Level 12 with Automotive Care.

**Not checked in Studio yet (pass lines of section 10):**
1. **The trail:** the marker and trail moving from car to car, and from the last car to the finish. Also Mr. Delgado's guide to the lots (Lune tests only so far).
2. **The job panel:** its car count agrees with the call and the result. The title with "· 3 cars" fits the active job panel in full on the iPhone 7 and iPhone 17 Pro emulators.
3. **Finish at 85%:** it works at the lower quality, and no car can be skipped by finishing early.
4. **Level 11:** 2 cars in a Play (tests only so far).
5. **Window panes:** the groups take turns at a building with several groups. Harvest Foods has one group, so it shows the same panes, as designed.
6. **The litter cells at each site,** against World's table (only Sawyer was sampled).

These are short checks in one Play once the branch is in Studio. QA can do it as its pre-save Play, as for 12t, after Gameplay puts the branch on main and syncs it.

**Notes, not failures:**
- **The Spa has exactly 3 free cars,** so each 3-car Spa detail takes the same 3, starting on a different one. The repeat rule keeps Exterior Details 10 minutes apart. Two details in a row at the Spa still clean the same cars.
- **Levels 13 and 14 (not open):** the Spa and Collision & Recovery have 3 cars with room, and Commercial Motors has 4. They can't give 4 or 5 cars from their own lot. Gameplay says Spa details stay at 3 from Level 13. Julie's rule is 4 cars at Level 13 and 5 at 14, and she said a job's cars can stand "2 here and 3 there". So those jobs need cars from a second spot, or her decision, before Level 13 opens. Pay follows the cars taken, so nothing pays too much.
- **Two small tidy-ups for Gameplay:** `detailedAt` and `pendingCars` keep entries for cars and players that are gone (a weak-keyed table, and clearing on leave).

**Branch head dc45752 (Gameplay, 2026-12-21): PASS.** It adds one line to 1a3827f: `dropFor` clears `pendingCars[player]`.
- `dropFor` runs on PlayerRemoving and before the save is released, so a leaving player's held cars are let go. DevService's own `dropFor` call is a developer tool only.
- One more check in tests/run.luau. Tests: 397 of 397 at dc45752.
- It merges onto main with no conflicts.
- Sections 11 and 12 stand at dc45752. Only the `detailedAt` tidy-up is left, and it's optional.

**Animal Care's focus (section 11), Gameplay's answer:** it's intended. The repeat rules come before the focus's share, and the two dog walks have few customers. So the focus gives up some share (about 50% down to 44% of calls) for variety (a job 3 times in 5 calls goes from 98% to 85% of sittings). Pay, XP and unlocks don't change.
- Because it's past QA's 2-point line, Gameplay hands it to Executive Development as the one trade-off, to decide whether it goes to Julie.
- QA records it as **Gameplay's intended behaviour, pending Executive Development's decision.** It isn't a QA failure.
- **Decided (2026-12-21, roadmap f56903a):** Executive Development accepts it, with no question to Julie. It goes in her playtest response as a variety note.

## 13. QA's pre-save Play for 12u + 12v (main 476da3a, 2026-12-21): the six Studio checks PASS

**What was checked:** section 12's six open Studio checks, on main 476da3a. That's Gameplay's dc45752 committed by path, with Studio synced by Gameplay.

**The Play:**
- Play only, nothing saved, no Edit change. Every Studio Play is a new in-memory save.
- **The player:**
  - Level 12, then Level 11, with $3,000;
  - every customer up to the level met, with their introductions;
  - the Studio account's own avatar.
- **How the work was done:**
  - calls rung with the dev panel's RingJob and answered with the call's own Accept;
  - spots cleared through the game's own JobAction, at the tool's pace, standing at each car;
  - the guide and the job panel read on the screen.
- **A probe Script read the server's job.** A Play-only copy of JobService counted every cell and pane group. It's the same code, with one switch to keep all cells instead of a pick, and a second switch for be389a1's old litter rule.
- **Before and after:** Studio = main 476da3a in all 188 scripts, by QA's digest of each script's bytes and Adler-32. After the Play nothing of QA's was left, and no device was emulated.
- The console showed nothing from JobService or CallService. The only line of note was one "Can't ring" when QA rang while a call was still ringing.

| # | Check | Result |
|---|---|---|
| 1 | **The trail to the next car** | **PASS.** Ms. Jensen's Collection Detail, 3 cars at x 320, 311 and 293. Once only the far car's spots were left and none within 16 studs, the guide led to it: the pin read "Next car", with a trail of 9 dots from the first car and 24 from 18 studs further. It went off once the player was within reach of the car. A detail finishes itself at its last spot, so there is no separate finish to lead to. |
| 2 | **The job panel, on both phones** | **PASS.** The panel shows the pay, not a count. Its $190 (3 cars) or $145 (2 cars) agrees with the call's "$190 · Collection Detail · 3 cars" and the reward's base pay. The longest title, "Collection Detail · Ms. Jensen", fits on one line on the iPhone 7 and the iPhone 17 Pro (130 of 210 px), with the pay, the distance or progress line, and Quit. The phone's call card "Collection Detail · 2 cars" fits on both. The driving strip's "$145 · Collection Detail · 2 cars" fits on one line on the 17 Pro and wraps to two on the iPhone 7, as 0e6e775 designed. |
| 3 | **Finish at 85%, and no car skipped** | **PASS.** With 2 of the 3 cars done (33 of 48 spots, 68%), Move on was refused and its button wasn't shown. With the third car half done (87%), "Next step ▸" showed and moved the step on. The job paid $190 + $19 tip (10%) at 95%, "Excellent" not "Perfect", with 150 XP. **In every detail's layout, the smallest car has 29% of a step's spots.** Finishing at 85% leaves at most 15%, so no car can be left out. |
| 4 | **Level 11's 2 cars** | **PASS.** Ms. Young's Lot Detail rang with 2 cars ("$145 · Lot Detail · 2 cars"), an SUV and a Sedan, with a 30 s minimum. Done in full, it paid $145 + $29 tip (20%) at 100% Perfect, with 120 XP: the framework's 2-car terms. |
| 5 | **The window groups take turns** | **PASS.** Four jobs in a row at each window building: **Maple Market** alternates between 2 groups (60 and 40 spots). **The Community Center** goes through 3 (88, 88, 56), then starts again. The other 7 buildings (Harvest's storefront included) have glass for one job, so they show the same panes, as designed. |
| 6 | **The litter cells at each site, against World's table** | **PASS, with a correction to what was expected (below).** With be389a1's rule, the copy gives World's 12 counts exactly. With 476da3a's rule, every removed cell is under something solid within 4.5 studs. None was a fault before, or is now. |

**The litter cells (check 6):**

| Site | World's count (be389a1's rule) | 476da3a | Removed, and what's over them |
|---|---|---|---|
| YardCleanup, Sawyer Lumber | 151 | **133** | 18, all under the pickup (10), the utility trailer (7, its deck included) and the forklift's raised fork (1): the vehicles that World's 14 sat under, its 7 that could never be cleared among them. |
| SawyerForecourtLeaves | 358 | 348 | 10 along the store's wall, under its trim band (from 2.7 up) |
| ForecourtWash, Travel Center | 272 | 272 | — |
| TownHallSweep | 215 | 211 | 4 under the lobby counter's top (from 3.4) |
| TownHallForecourtLeaves | 111 | 111 | — |
| WarehouseSweep, Junction | 287 | 278 | 9 under the sort conveyors, belts and a dock control (from 2.1 to 2.8) |
| JunctionForecourtLeaves | 126 | 121 | 3 under the hub's sill (2.5), 2 under a maple's trunk collider (3.4) |
| FrontageLeaves, Westbridge Produce | 248 | 248 | — |
| ProduceRackSweep | 342 | 342 | — |
| ProduceForecourtWash | 407 | 399 | 8 against the front block, under its window sill (1.7) |
| HarvestAisleSweep | 234 | 234 | — |
| HarvestStripLeaves | 216 | 210 | 1 under the bike hoop's bar (expected), and 5 inside the maple's invisible trunk collider |

- **The write-up's expectation was** "every other site is unchanged", with 15 cells removed in all. **The rule actually removes 60**, because it looks 4.5 studs up, not 0.85.
- The extra 45 sit under conveyors, a counter top, sills, a trim band and trunk colliders. Some, like the conveyors and the trunks, couldn't be reached or looked wrong. The ones by walls under a sill or band could be reached, so leaving them out is cautious but harmless.
- The jobs keep their pay. Their spot counts fall by at most 4% (12% in Sawyer's yard).
- **Nothing to fix.** For Gameplay's write-up and World's record.

**One new finding, for Gameplay: the Fleet Detail is about twice the work for the same pay.**
- **The cell counts:**
  - Mr. Turner's vehicles have about 34 to 38 spots a step each (the courier van, the work pickup, the heavy-duty pickup and the utility truck). A sedan has 14 and an SUV 20.
  - A 3-car Fleet Detail has 107 to 109 spots a step (Gameplay's Play: 309 in all), against 48 to 60 for the other 3-car details.
  - So it is about 1.8 to 2.2 times the work, at the same $190 and 150 XP.
- **The framework:** it sets pay by each count's measured game time (Gameplay: 25 s for the first car and 31 s each after, on cars and SUVs). The Fleet Detail would take about twice that, and pay about half the framework's rate.
- **For Gameplay to measure and propose:** fewer spots a vehicle on the big ones, or pay by the work and not the count. Under the approved framework, it doesn't need Julie unless the pay changes.
- **It isn't a failure of section 10's pass lines.** The Fleet Detail pays the 3-car terms as set. It doesn't hold the save back.

**Also seen, not failures:**
- **Mr. Ellis:** his Service Detail shows among the Level 11 unlocks ("Service Detail"), but it never rings until World moves his yard cars (section 12).
- **The phone's call card on the iPhone 7:** "Lot Detail · 2 cars" draws at 9 px, small but whole. It's UI/UX & Phone's sizing, and the same on every job.
- **The job's own tools** clear a few spots by themselves when a step starts with the player at a car (the hose and the cloth). That's the client's normal behaviour.

**Section 10's Studio pass lines are all checked now** (sections 12 and 13). **From QA, 12u + 12v can go in the next save.** Still to come, none of it holding the save:
- World's move of the Auto Service yard cars, so Mr. Ellis rings;
- Julie's live playtest of Level 11 and 12, for how it feels over a long session;
- Executive Development's decision on Animal Care's focus share;
- Gameplay's look at the Fleet Detail's work;
- Julie's question about 4 and 5 cars before Level 13 opens.

## 14. Gameplay's Fleet fix (branch gameplay/fleet-spots, aa09ec8, from main e5a3b1c): the code side PASSES; Studio waits for 12x

**What it does:** a library vehicle that would get more than an SUV's 20 spots a step has its places cast further apart over the whole vehicle. The spacing grows by √(spots ÷ 20), up to 3 passes (`Detailing.MAX_SPOTS_PER_CAR` and `Detailing.widerGap`). Pay and XP don't change.

**QA's reading:**
- `widerGap` counts spots exactly as `Grid.pick` does (round of places × coverage, at least 1). So an SUV's 65–67 places (20 spots) and a sedan's 45–47 (14) come back nil and are laid out as before.
- The wider spacing reaches everything that uses it:
  - the side and top loops;
  - the de-duplication distance (`gap × 0.6`), since the cast function shares the same `gap`;
  - the roof-reach filter, which works from the vehicle's own size.
- The re-cast happens inside the same `pcall`, while the body takes queries, so the vehicle still goes back to no queries on an error.
- Maplewood's car wash car (no `site.car`) is unchanged. Steps 2 and 3 use step 1's spots, so all three steps get the same number.
- The call side is unchanged (no change to Calls, CallService or Config/Jobs). Section 11's figures stand.

**Tests and checks:**
- 397 of 397 at aa09ec8. The new lines check widerGap's nil and wider results and the JobService call.
- selene finds nothing in JobService or Detailing.
- It merges onto main with no conflicts.

**What 12x must show (the Studio pass lines):**
1. Each Fleet vehicle (the courier van, both pickups, the utility truck) has about 20 spots a step, and no more than 20. A 3-vehicle Fleet Detail has at most about 60, like the other details.
2. Every spot is on visible paint and reachable, with the job reaching 100%.
3. Every car in any detail keeps more than 15% of a step's spots, so Finish at 85% still can't skip one.
4. Sedans (14) and SUVs (20) are unchanged at the other lots and the Spa.
5. The pay and XP are still the 3-car terms ($190, 150 XP at Level 12).
6. Studio is back to main after.

**Not in the next save** until 12x passes and the branch is on main.

## 15. Executive Development's yard-car fix (main d310a98, for 12y), and the combined check of 12x + 12y

**The fix:** in `tools/westbridge-build/AutoService.luau`, the three backed-in yard cars stand 2 further from the fence. Their backs are now 3.5 in from the yard's end, where they were 1.5. It's not in Studio yet: that's Executive Development's 12y, after Gameplay's 12x.

**QA's pre-check (read only in Edit, 2026-12-21, during 12x, nothing changed):** JobService's `hasRoom` rule, run on Westbridge Auto Service's six vehicles as they stand, and on the three yard cars with the 2-stud move added.

| Vehicle | Now | After d310a98 |
|---|---|---|
| SUV, yard stall 2 (x 220.5) | **No room:** behind it, the fence's post and slats | **Room all round** |
| Sedan, yard stall 3 (x 229.5) | **No room:** behind it, the fence's slats | **Room all round** |
| SUV, yard stall 7 (x 265.5) | **No room:** behind it, the fence's slats | **Room all round** |
| Sedan, bay 1 | No room: the shop wall, the fluid reels, the lift post, the back-room partition | Not moved: stays out, as designed |
| Work pickup, on the lift in bay 3 | No room: the diagnostics cart, the partition | Not moved: stays out, as designed |
| Sedan, on the alignment rack | No room: up on the rack, 1.6 above the floor | Not moved: stays out, as designed |

- **The two cars side by side** (stalls 2 and 3) leave each other room. The rule's places between them are clear, as they are now: the move doesn't change how they stand to each other.
- **In front of the noses and behind the backs,** the moved spots are clear, on a level floor.
- **So the Service Detail will have 3 cars:** enough for Level 11's 2 and Level 12's 3. Mr. Ellis can ring.
- **One look item:** the noses stand 1.2 to 1.4 past the stall line, and so over the top edge of the painted WAITING / READY words. The words are 3 deep, starting 0.9 past the line. Executive Development should glance at it in 12y; only the tops of the letters can be under a nose.

**QA's combined Play of 12x + 12y (after both, before the next save), pass lines:**
1. **Studio = main,** with aa09ec8 (if 12x passed and it's on main) and d310a98's cars in place, by QA's digest.
2. **The yard has 3 cars with room:** the Service Detail's free cars = the 3 yard cars, and its calls can ring.
3. **Mr. Ellis's Service Detail rings:**
   - with 2 yard cars at Level 11 ($145, 120 XP);
   - with all 3 at Level 12 ($190, 150 XP);
   - its call card, the driving strip and the job panel show the count and the pay.
4. **The work:**
   - the spots behind each car, now 3.3 from the fence, can be reached and cleared;
   - the guide leads to the next car (stall 7 is 36 from stall 3) and goes off at the car;
   - the job reaches 100%, and Finish at 85% can't skip a car.
5. **The Fleet Detail (12x),** in the same Play: each of Mr. Turner's vehicles ≤ 20 spots a step, a 3-vehicle Fleet ≤ about 60, the pay as before (section 14).
6. **On the call side:** with Mr. Ellis back, the switch figures are those QA ran with his lot ready (section 12: same customer in the 3 calls before 7.0–8.0% without him; Delgado 32–34% of Automotive Care's calls with him). No new run is needed unless 12x or 12y changes Calls or CallService.
7. **Studio after:** back in Edit, nothing saved, no probe left.

When it passes, section 12's one FAIL is closed.

## 16. Gameplay's 12x (the Fleet fix, main 97e1a35): its Play passes section 14's lines; Studio = main

**Gameplay's Play** (Level 12, a test save, nothing saved; Studio's JobService and Detailing matching the branch):

| Section 14's line | Gameplay's result |
|---|---|
| 1. Each Fleet vehicle ≤ 20 spots a step, a 3-vehicle Fleet ≤ about 60 | **59 a step**: the courier van 19, the work pickup 20, the heavy-duty pickup 20. 177 over the 3 steps, minSeconds 45 |
| 2. Every spot on visible paint and reachable, the job to 100% | All 59 reachable in each step (reach 4.0 / 5.8 / 4.0) and on paint; finished at 100%, Perfect |
| 3. Every car > 15% of a step | The smallest has 32% |
| 4. Sedans and SUVs unchanged | Ms. Young's Lot Detail (SUV, Sedan, Sedan): 48 a step, 20 / 14 / 14, as in 12u |
| 5. The pay | Both jobs: "$190 · … · 3 cars"; $190 + $38 tip and 150 XP each |
| 6. Studio back to main | JobService and Detailing = main 97e1a35; no probe; Edit |

**QA's checks:**
- **The code:** 97e1a35's src and tests are aa09ec8's exactly (no difference). Their sha1s, f990637ac876… and e4649066ceeb…, agree with Gameplay's.
- **Studio, read only in Edit after 12x:** Studio = main 97e1a35 in all 188 src scripts, by QA's digest (188 rows, 12334 bytes, Adler-32 1976307536).
  - JobService is 143,109 bytes, Adler-32 2077011357; Detailing is 6,710 bytes, Adler-32 1905030978.
  - Gameplay's "sums" for the same files use another checksum. The byte counts and sha1s match.
- **Not yet QA's own Play:** QA re-counts the Fleet in its combined Play of 12x + 12y (section 15, line 5), after Executive Development's 12y.

## 17. QA's combined Play of 12x + 12y (main e98e2a5, 2026-12-21): all 7 pass lines PASS; section 12's FAIL is closed

**The Play:**
- Play only, nothing saved, no Edit change.
- **The player:** a new Studio save at Level 11, then Level 12, with $3,000, on duty off so no other call rang.
- **The work:**
  - calls rung with the dev panel's RingJob and answered with the call's own Accept;
  - spots cleared through the game's own JobAction at the tools' pace;
  - the guide and the job panel read on the screen.
- **A probe Script read the live job.** It assigned each spot to its nearest car. For each spot it looked for a place a player can stand within the step's reach + ahead: the game's own 1.6 × 4.4 × 1.6 box, on the car's floor, outside every car.
- **Before and after:** Studio = main e98e2a5. That covers all 188 src scripts (QA's digest 188 / 12334 / 1976307536, as 97e1a35) and the Auto Service kit builder (84,700 bytes, Adler-32 422803476). The yard cars' backs were at z −608.50.
- **After:** no probe left, Edit, nothing saved. The console showed nothing from JobService or CallService.

| # | Section 15's pass line | Result |
|---|---|---|
| 1 | Studio = main | **PASS** (above) |
| 2 | The yard has 3 cars with room | **PASS.** On the live server, `JobService.carsReady` for "Westbridge Auto Service:ServiceDetail" is true. Level 12's call took all 3 yard cars, so all 3 are free with room. |
| 3 | Mr. Ellis's Service Detail rings, with its count and pay shown | **PASS.** **Level 11:** "Service Detail · 2 cars" on the call card, "$145 · Service Detail · 2 cars" on the driving strip, "$145" and "Service Detail · Mr. Ellis" on the job panel, all fitting. It took the stall 2 SUV and the stall 3 Sedan. **Level 12:** "Service Detail · 3 cars" and "$190 · Service Detail · 3 cars", with all 3 yard cars. It started on the stall 7 SUV, a different first car, as section 3 of the rotation designs. |
| 4 | The work | **PASS.** **Spots:** the SUVs have 20 a step and the Sedan 14 (34 a step at Level 11, 54 at Level 12). **Reach:** every spot can be reached from a standing place, within 3.3 studs against the sponge's and cloth's 4.0 and the hose's 5.8. **The backs:** a detail puts no spots on a car's ends, only its sides and top, so the 3.3 between each back and the fence is room to walk round, as hasRoom wants. **The guide:** with the stall 7 SUV done, a "Next car · 8 m" pin and 11 trail dots led to the Sedan 32 away, and went off beside it. **Finish at 85%:** refused at 62% with the stall 2 SUV untouched (no Move on button). The smallest car, the Sedan, has 26% of a step, over 15%. **Both jobs reached 100%, Perfect:** Level 11 paid $145 + $29 tip and 120 XP, Level 12 paid $190 + $38 and 150 XP. |
| 5 | The Fleet Detail (12x) | **PASS.** Mr. Turner's call: "$190 · … · 3 cars", 3 vehicles. **59 spots a step:** the courier van 19, the work pickup 20, the heavy-duty pickup 20, so none is over 20. 177 in all, minimum 51 a step. Every spot is reachable within 3.3. **The pay**, through the dev panel's finish at 100%: $190 + $38 and 150 XP. That's the same as Gameplay's Play. |
| 6 | The call side | **PASS, no new run.** 12x and 12y change no Calls, CallService or call settings. The figures with Mr. Ellis's yard ready (section 12) stand. |
| 7 | Studio after | **PASS** (above) |

**Section 12's FAIL (Westbridge Auto Service had no cars with room) is closed.** From QA, 12x (97e1a35) and 12y (d310a98, e98e2a5) can go in the next save.

**Still to come, none of it holding the save:**
- Julie's live playtest of Levels 11 and 12;
- Executive Development's decision on Animal Care's focus share;
- Julie's question about 4 and 5 cars before Level 13 opens.

## 18. Saved: version 109 (2026-12-21)

- **Executive Development saved version 109** on QA's combined PASS (section 17). Studio = main 8fcec89 in all 241 scripts.
- **What it holds:** version 108, plus Gameplay's 12x (97e1a35) and Executive Development's 12y (d310a98, e98e2a5).
- **Animal Care's focus share is accepted** (section 12's record). That leaves nothing open from this audit.
- **After Julie publishes,** her readings come to QA:
  - the phone check, parts A and B;
  - the icon pack check across a rejoin.
