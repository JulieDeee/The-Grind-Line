# Level 11–12 job inventory (2026-12-20)

**What this is:** one count of every Level 11 and 12 job, for Julie's brief of 2026-12-20. Gameplay
Development wrote it with World Development, Transportation & Logistics (T&L) and QA.
- **No figures are changed here.** It changes no pay, XP, customer record, unlock or save, and
  approves nothing.
- **"Built":** in `Config/Jobs` on main (98891fd), or on Wave A's branch, `gameplay/wave-a-cp1`
  (31006c7).

**Where it stands (2026-12-22):** counted from `Config/Jobs` and `Config/NPCs` on main (e539a85;
Level 12 on 0af431d).
It's a count only: this block changes no figures.

**Level 11: 34 jobs are built and offered.** A customer offers every one, and none is pending.
- The first 8.
- Checkpoint 1's 8.
- Motor Row's 6 details (slots 12u and 12v).
- **Checkpoint 2's 10** (2026-12-22, e539a85): measured in Studio and priced by the framework.
  QA passed them and they're saved in version 119, for Julie's publication. The other 22 are live
  in version 118.
- **Checkpoint 2's 2 window jobs:** Mr. Ortiz's warehouse front windows (60 s, $125, 110 XP) and
  Mr. Hayes's office windows (30 s, $65, 70 XP). All the glass in reach is under the framework's
  70 s; Julie approved both (2026-12-22: "approve the two short window jobs"). They're on main, not
  in Studio yet. Junction's keeps to the panes outside the courier lane and is measured again
  when the lane is released.

**The rows the six details cover:**
- **Ms. Young's `LotDetail`** replaces Economy MR①'s 7 rows: pairs 1 to 6 and the single.
- **Mr. Quinn's `ShowroomDetail`** replaces Premier MR④'s 3 rows: pairs A and B and the plinth
  pair.
- Those 10 C rows are now 2 jobs. Each details its lot's cars in turn: 2 at Level 11, 3 at
  Level 12.
- **Four have no row here.** Mr. Ellis's `ServiceDetail`, Ms. Jensen's `CollectionDetail`,
  Mr. Turner's `FleetDetail` and Mr. Delgado's `ContractDetail` are 4 jobs on top of the 162.

**Level 11: 124 of the 162 aren't built and offered yet.** By what each waits on:

| Waits on | Jobs |
|---|---:|
| Wave A, checkpoint 3: 8, plus the Travel Center's store windows | 9 |
| Wave A #10, Sawyer's sweep: in no checkpoint yet. Julie's decision 3 shortened the counter (in the place since version 99). Its Floors area keeps the pickup cage out (x −481.5..−477.6, z −846..−834): its gate is solid since main 842ef48, so the inside can't be reached (World, 2026-12-22) | 1 |
| Wave B: the seven new customers' 51, and the four Level 12 customers' 20 (decision 1 brought them in at Level 11) | 71 |
| A Studio check (C): Trail ⑤, Academy ⑧ and Academy ⑯ | 3 |
| The vehicle rule (V) | 40 |
| **In all** | **124** |

- **Decision 5 holds the five Motor Row washes** until the vehicle safety system is built and
  tested. They're still counted where they were:
  - 4 of Wave B's 71: Commercial Motors MR④, Collision MR③, Auto Service MR③ and Economy MR④;
  - the Spa's #25, A and B, in checkpoint 3.
- **Not in the 162** (17 more, so 141 Level 11 jobs aren't built and offered yet):
  - the 15 bicycle deliveries (section 9). They're built, all pending, on
    `gameplay/bike-deliveries` (f5b3670), not on main;
  - decision 8's 2 window jobs, Town Hall's and the Spa's. Not built.
- **The Enterprise Center's 6 (A4):** Julie deferred them until the building opens (decision 2).
  They're not counted.

**Level 12: 15 jobs are built and offered.**
- The 8 deliveries and Event Setup, live in version 118.
- **The six of 2026-12-22 (5c3bca0, 0af431d):** measured in Studio and priced by the framework.
  - Decision 6's 4: the produce, parcel and linen rounds, and the event tear-down.
  - 2 of section 4's ideas, which Julie approved on 2026-12-21: serving at an event, and Star
    Laundry's collection route.
  - They're on main, not in Studio yet. They go live after the sync, QA's check and Executive
    Development's save.
- **Approved, not built: 1, car-trunk orders.** It's held until Julie answers Executive
  Development's A-or-B question.
- **The 4 indoor tasks** still have no level.
- **To evaluate** (her directive, sections 4 and 5): 15 courier rounds and 32 commercial operations
  jobs. Duplicates are still to be removed. Her planning total for Level 12 is 60.

**Sections 1 and 5 still read as they did before her directive** of 2026-12-20 (ece9a17). It
settled A1 and A4, Sawyer's counter, the five washes, the Level 12 ideas and the window candidates.

**Sources:**
- **Gameplay:**
  - LEVEL_11_JOB_INVENTORY.md and WAVE_A_PLAN.md;
  - WESTBRIDGE_LEVEL11_ASSIGNMENTS.md (now, and 8f88dd8, 4bc946d and 97f134b);
  - VEHICLE_SAFETY_RULE.md, WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md and LEVEL_11_CALL_VARIETY.md.
- **World:** LEVEL_11_WORK_AREAS.md, with its Studio checks, and World's inventory part
  (2026-12-20).
- **T&L:** ACADEMY_LEVEL11_WORK_AREAS.md, and T&L's inventory part (2026-12-20).
- **Executive Development:**
  - MOTOR_ROW_LEVEL11_JOB_AUDIT.md, with its Wave A areas (c4a7960);
  - ENTERPRISE_CENTER_PLAN.md and MILESTONE_12_3_PLAN.md.
- **Julie's records:**
  - LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md and APPROVAL_REQUEST_2026-12-19.md;
  - MASTER_DEVELOPMENT_ROADMAP.md and MASTER_TEST_CHECKLIST.md (Q-F).
- **QA:** the call simulator's 18 of 18 (bd8d969), and QA's part of this inventory
  (inventory-qa-2026-12-20.md, in Executive Development's shared notes): the 17 jobs' testing
  record, checkpoint 1's test plan, and the simulator for each checkpoint.

---

## 1. The five answers

**1. Level 11 can support 162 unique jobs, or 168 with the Enterprise Center.**
- *How it's counted:* the 8 jobs built and playable, plus 154 unbuilt.
- *The 154:* the 151 assignments in WESTBRIDGE_LEVEL11_ASSIGNMENTS.md, changed by today's checks:
  - **Premier's showroom glass drops out (−1).** World's Studio check found no window glass in
    reach, only the vehicle door's and a key cabinet's.
  - **Four Motor Row rows become eight jobs (+4).** Executive Development's areas (c4a7960) split
    them:
    - the Travel Center's two diesel lanes;
    - its two truck-parking halves;
    - its pines' corner and its drivers' walk;
    - the Spa's pay lanes and its vacuum bays.
- *Already inside these numbers, so not added again:* the 103, the 27 Wave A jobs and the 24
  vehicle-safety jobs.
- *The Enterprise Center's 6* count only if Julie says yes to A4. The recommendation is "Not now".
- *The range: 109 to 162.*
  - **145** if every Studio check (C) fails but every vehicle-held job (V) is released. That loses the
    13 C jobs, plus the 4 V jobs that also need a reach check: the academy's fleet (3) and
    Lakeside's box truck.
  - **109** if, on top of that, no V job is ever released.
- *It could grow:*
  - A detailing pair over 5 minutes becomes two single-car jobs. Economy Motors could go from 7 to 13,
    and Premier from 3 to 6.
  - Junction's 4 east panes join the job once the courier lane is released.
  - Candidates that aren't counted: Town Hall's 3 reachable panes (54 spots), the Spa's 13 panes
    (171), Economy Motors' prep garage sweep, the Spa's reception sweep, and the lawn between the
    Spa and Commercial Motors.

**2. Level 12 has 9 unique jobs, all built. It could reach 16 if Julie approves the 7 older Level 12 ideas.**
- *How it's counted:* the 9 jobs with unlock 12 in `Config/Jobs`, which are the directive's
  supplier, catering, event and business delivery work. No source adds a firm Level 12 job beyond
  them.
- *The 7 ideas (none approved):*
  - the produce, parcel and linen rounds, and event tear-down (the 2026-12-18 record, §6);
  - car-trunk orders, serving at an event, and Star Laundry's small collections route (the 12.3
    plan). Car-trunk orders need a car players can buy.
- *Counted at neither level:* 4 deferred indoor tasks with no level: cold-room sort, parcel sort,
  fold and sort, and yard tidy.
- **Level 12 is thin:** 9 jobs, against Level 11's 162. Every Level 12 addition is an idea that
  needs Julie's approval.

**3. 17 jobs are playable now: 8 at Level 11 and 9 at Level 12.**
- They're built, offered by 11 customers, and in Grind Line Test (version 97).
- **8 more are built but not playable yet:** Wave A's checkpoint 1 (31006c7, on its branch).
  - No call offers them until Julie approves their pay and XP.
  - They're next timed in Studio, then QA-tested.

**4. 101 jobs can be built straight away with existing mechanics, or 107 with the Enterprise Center.**
- *How it's counted:* each uses an existing mechanic, and waits on neither a Studio check nor the
  vehicle rule.
- *In order of readiness:*
  - **27 are Wave A**, at today's 7 businesses (Julie approved building them, L4):
    - **8 are built** (checkpoint 1);
    - **#10, Sawyer's sweep, waits for Julie's choice** on the contractor counter.
  - **3 are window jobs at today's customers.** They passed World's pane check: Mr. Ortiz's
    windows, Junction's south face and the Travel Center's store.
  - **51 are Wave B, at customers Julie has approved** but who aren't in `Config/NPCs` yet: Ms. Tran
    27, Motor Row's five managers 20, and Mrs. Ingram 4.
  - **20 are at the four Level 12 businesses**, which also wait for her A1.
- *Every one still needs:*
  - its own area and markers (Wave A's groundwork, built in 31006c7);
  - a timed run in Studio;
  - **Julie's approval of its pay and XP.** Nothing is offered before that.

**5. These jobs need more development or approval:**
- **Julie's approval of pay and XP:** every job that isn't playable yet: the 154, and the Enterprise
  Center's 6 if they're included.
- **Julie's other decisions:**
  - **A1:** the four Level 12 customers at Level 11. That covers 20 confirmed jobs, 0 C and 15 V at
    their businesses.
  - **A4:** the Enterprise Center's 6.
  - **The vehicle rule's long-pause rule.** After 2 minutes paused, may the worker hand the job back
    without losing a star, and is the work done so far paid?
  - **Sawyer's contractor counter**, for Wave A #10: shorten the counter, or split #10 into two
    sweeps.
  - **Whether to hold five Motor Row apron and drive washes** under the vehicle rule (T&L's optional
    recommendation; they're counted as confirmed here).
- **A Studio check (13 C):**
  - detailing: 10 (Economy Motors' 7 and Premier's 3), for each pair's time and reach;
  - the academy's front glass (T&L's pane check): 1;
  - the trail's leaves under the willows, re-run at y 0.3: 1;
  - the academy's south frontage walk, measured against the 70-second rule: 1.
- **New development: the vehicle rule (40 V).**
  - Done: the zones, the service and `DrivingService.rides()`.
  - Still to build: the call check, the pause in each job and the releases (Gameplay), with
    `rides()` into Studio (T&L).
  - The 40 are:
    - the 35 in the 151;
    - Lakeside's box truck, which stands in a dock well;
    - the Travel Center's diesel lanes (2) and truck parking (2), where testers drive today.
- **New design, not started:**
  - the 4 indoor tasks;
  - the reserve items that need a new step;
  - the 7 Level 12 ideas.
  - Motor Row's trades, and forklift, van and truck work, are Level 13 and later.

---

## 2. Reconciliation

Each source's jobs are counted once, at the first source in this table that holds them. The two
"new" columns add up to answers 1 and 2. Ideas and tasks with no level are counted apart.

| Source | Its count | New: L11 | New: L12 | Ideas / no level (not in the totals) | Duplicates (of which) | Reserve, dropped or later (why) |
|---|---|---|---|---|---|---|
| **A. The 17 approved** (LEVEL_11_JOB_INVENTORY "Current"; `Config/Jobs`, `Config/NPCs`) | 17 | **8** | **9** | — | — | — |
| **B. The Level 12 directive** (same doc, top) | 9 at Level 12 | 0 | 0 | — | 9 = A's Level 12 jobs | — |
| **C. The 2026-12-18 record** (same doc, §2, §3, §6) | §2: 15 types; §3: 8 deferred; §6: 4 rounds | 0 | 0 | 4 L12 ideas (§6); 4 with no level (§3: cold-room sort, parcel sort, yard tidy, fold and sort) | §2's 15 = A, less Yard cleanup and the lawn; §3's Commons lawn care = E's Commons mowing | §3: the Spa's interior detail → E's reserve; Motor Row's trades and forklift, van or truck work → Level 13 and later |
| **D. The 12.3 plan** (MILESTONE_12_3_PLAN §3, §5) | 15 L11 jobs + 5 "Later: 12" | 0 | 0 | 3 L12 ideas: car-trunk orders, serve at an event, Star's small collections route | 10 = A; 4 = C's deferred tasks; Commons lawn care = E; tear-down and parcel rounds = C §6 | Its "Later: 13+" ideas aren't counted |
| **E. The 151** (WESTBRIDGE_LEVEL11_ASSIGNMENTS, now) | 151: 89 confirmed, 27 C, 35 V | **151** | 0 | — | — | Its reserve list (section 4 below) isn't counted |
| **F. The 103** (8f88dd8; 85 firm + 18 C; 21 more held) | 103 (+21) | 0 | 0 | — | All in E (see the mapping below) | None dropped |
| **G. Wave A** (WAVE_A_PLAN #1–27) | 27 | 0 | 0 | — | 27 = E's confirmed, at today's 7 businesses | — |
| **H. The 24 vehicle-safety jobs** | 24 | 0 | 0 | — | 23 in E's V; the medians are now E's confirmed (see note) | — |
| **I. The 35 V** (VEHICLE_SAFETY_RULE) | 35 | 0 | 0 | — | = E's V: Commerce Park's 24 and the academy's 11 | — |
| **J. The property audit** | 0 (it's the method) | 0 | 0 | — | — | — |
| **K. World's audit** (LEVEL_11_WORK_AREAS) | 106 numbered rows, + 2 event-lawn sections; 6 existing | 0 | 0 | — | 85 rows (+2) → 93 of E's jobs; 7 rows → L's 6; 6 existing = A | 14 rows → reserve: Produce ③, Harvest ③, Copper Spoon ③, Sawyer ③ ⑦, Junction ① ⑥, Star ③, Lakeside ③, Town Hall ③ ⑥, Commons ⑦ ⑪, Enterprise Center ⑧ |
| **L. The Enterprise Center's 6** (World's rows; ENTERPRISE_CENTER_PLAN) | 6 | **6, only with A4** | 0 | — | — | ⑧ the circle walk → reserve. The plan itself has no jobs: no gameplay on January 8, and it opens for Levels 14–20 |
| **M. Motor Row's audit** (Executive Development) | 41 (2 existing) | 0 | 0 | — | 2 = A (ForecourtWash, ExteriorDetail); 33 → E's 41 (Economy ① → 7 jobs, Premier ④ → 3) | 5 → reserve (Travel Center ⑧ restrooms, Commercial Motors ⑥ display-row wash, Collision ⑥ handover wash, Auto Service ⑤ ready line, Spa ② interior). Economy ⑤, the prep garage sweep (2 bays), was left out of the 151 with no note: Gameplay holds it in the reserve until it's measured |
| **N. The academy's audit** (T&L) | 21 rows | 0 | 0 | — | 19 rows → E's 17 (4 merges of 3 rows; ⑳ → 5 jobs; ㉑ → 3) | ④ restrooms and ⑨ north windows → reserve. The 151's third reserve item is the glazed corner with the warehouse's high windows (over the 12 limit), which has no row of its own (T&L) |
| **R. Today's checks and areas** (World's Studio checks, T&L's part, Executive Development's c4a7960) | changes to E | **+3** | 0 | — | — | **Premier MR① → reserve (−1):** no window glass in reach. **Four Motor Row rows split (+4):** #20 into D1 and D2, #23 into A and B, #24 into A and B, #25 into A and B |
| **O. T&L's driving or delivery work at 11–12** | 0 found | 0 | 0 | — | — | None built or proposed (T&L): Level 11–12 deliveries are on foot or by bike; vans, trucks and the academy's courses are Level 13 and later |
| **P. Residential** | 0 found | 0 | 0 | — | — | WESTBRIDGE_RESIDENTIAL_PLAN has no gameplay, pay or XP |
| **Q. The roadmap's lists** (MASTER_DEVELOPMENT_ROADMAP; checklist Q-F) | kinds of work, not jobs | 0 | 0 | — | — | Level 12's "warehouse" work; sorting, order picking and the rest are "to be reviewed"; forklift and pallet jack work (Q-F) waits until it's built |
| **Totals** | | **162 (+6)** | **9** | **7 L12 ideas; 4 with no level** | | |

**How today's checks move the 151's statuses** (no job is added or removed except by row R):

| | Confirmed | C | V | Total |
|---|---|---|---|---|
| The 151 as written | 89 | 27 | 35 | 151 |
| World's window check passes 11 C (Produce ④, Copper Spoon ④, Junction ② south, Star ④, Brightwater ③, Lakeside ④, Travel Center MR④, Commercial Motors MR①, Collision MR①, Auto Service MR②, Economy MR②) | +11 | −11 | | |
| Premier MR①: no glass in reach, to the reserve | | −1 | | −1 |
| Commons ⑰: World's check finds the leaves land on the path, not in the trees | +1 | −1 | | |
| Lakeside ⑪, the box truck: it stands in Lakeside's dock well, so it's V as well as C (T&L) | | −1 | +1 | |
| The Travel Center's diesel lanes (#20) and truck parking (#24): testers drive there today, so they're held (T&L; Executive Development, c4a7960) | −2 | | +2 | |
| The four splits (row R): #20 and #24 among the held, #23 and #25 among the confirmed | +2 | | +2 | +4 |
| **Today** | **101** | **13** | **40** | **154** |

**The 24, and why it isn't double-counted:**
- **The brief's 24 (4bc946d):**
  - the seven dock aprons, as 12 halves;
  - the Copper Spoon's van court;
  - Brightwater's van lane (2) and Lakeside's van apron (2);
  - Junction's rear lane and truck court;
  - Sawyer's pickup;
  - the boulevard medians;
  - the 3 delivery vans' detailing.
- **Today's 24 at Commerce Park:** the same, less the medians (released: T&L found nothing drives on
  them) and plus Star Laundry's transfer yard wash (moved to held, 8166abb).
- **So:** 23 jobs are in both. Both 24s sit inside the 151, and neither adds a job.

**How the 103 maps onto the 151:**
- **Kept one for one: 99.**
  - Junction's ② windows were trimmed from 10 panes (90 spots, 150 s) to 6 panes (about 82 spots,
    135 s).
  - The other 4 panes stand in the courier lane, so they wait for its release.
- **Split:**
  - Economy Motors' 2 row-detailing jobs became 7 pair jobs (+5).
  - Premier's 1 display-detailing job became 3 pairs (+2).
- **Moved from firm to V:** Star Laundry ⑥, the transfer yard wash. It's the vans' ground too (T&L).
- **From the 103's 21 held jobs (outside the 103):** 20 stay V in the 151. The medians were released
  to confirmed.
- **From the 103's reserve:** the 3 delivery vans' detailing moved to V.
- **New:** the academy's 17 (4 confirmed, 2 C, 11 V).
- **Dropped:** none.
- **The check:**
  - Jobs: 99 + 7 + 3 + 1 + 1 + 20 + 3 + 17 = 151.
  - Confirmed: 85 − 1 + 1 + 4 = 89.
  - C: 18 − 3 + 10 + 2 = 27.
  - V: 20 + 1 + 3 + 11 = 35.
- *Earlier still:* 682c439 counted 94 (76 firm, 18 C). The 103 replaced it.

---

## 3. One row per unique job

**Legend:**
- **Equipment:** every job uses a free Standard tool that everyone owns (`Config/Items`). None needs a
  vehicle or a qualification: the worker is on foot or on a bike.
  - **Broom:** sweeping.
  - **Window tools:** squeegee and washer.
  - **Blower:** leaves.
  - **Pressure washer:** washing.
  - **Mower:** mowing.
  - **Trash bag:** cleanup.
  - **Car wash kit:** sponge, hose and cloth, for detailing.
  - **Box or bag:** deliveries.
  - **Hands:** event setup.
- **Existing:** the job reuses an existing mechanic (`like`). Every unbuilt row also needs Wave A's
  groundwork: its own area, and locks by ground.
- **Pay and XP:**
  - Built jobs show their figures from `Config/Jobs`. They're provisional, and the playtest measures
    them.
  - Every job also has the quality tip: 10% at 95%, 20% at 100%, on the work pay.
  - Unbuilt jobs show "Not set (Julie)" and the doc's provisional time.
- **Status:**
  - **Playable:** in `Config/Jobs`, offered by a customer, and in version 97.
  - **Built, CP1:** on main (40eaec1) and in Grind Line Test (slot 12h), with its own area and lock.
    - It's pending: no call offers it until its pay and XP are in config by Julie's framework
      (her directive of 2026-12-20, item 4).
    - **Measured in slot 12h** (Play, in the place): its targets as the server lays them out, that
      each is reachable on foot, and a steady player's route through them (round racks and walls
      by the pathfinder). The time is the route at walking speed (16 a second), plus a handling
      time per stop, plus the tool's pace. The handling time comes from today's approved job of the
      same kind, measured the same way: Junction's sweep (116 targets, 120 s), Mr. Ortiz's leaves
      (136, 150 s), the Travel Center wash (122, 180 s). The figure beside it is at today's Level 11
      rate, to the nearest 15 s.
    - Next: QA's 12j (each run end to end, with its real time), then the framework.
  - **WA-CP2, WA-CP3:** Wave A checkpoints 2 and 3, confirmed, not built.
  - **Conf. B:** confirmed, Wave B, not built.
  - **C:** waits on a Studio check.
  - **V:** waits on the vehicle rule.
  - **Prop. (A4):** a proposal, if Julie includes it.
- **Testing of the 17 playable jobs:**
  - The Studio Play check found a site for all 17 (LEVEL_11_CALL_VARIETY §1).
  - A Level 11 session with today's customers rang and paid each one's card (Gameplay, slot 7, in
    version 94).
  - QA's call simulator passes 18 of 18 on the call rules (bd8d969, on 8c9c71a, now in main
    6b222da).
  - Julie is playing them in Grind Line Test (version 97).
  - **QA's record of each (each row's status):**
    - **End to end somewhere** (accepted, worked, finished, paid): 11 of the 17.
    - **On Julie's phone:** 5, all on version 94. She stayed at Level 11, so no Level 12 job was
      offered to her.
    - **No end-to-end run is recorded for 6 Level 12 deliveries:** DryGoodsRun, KitchenSupply,
      HartwellRestock, GarmentCollection, LinenDelivery and ShopParcels.
    - **On version 97's code, no job has a recorded end-to-end run.** Version 97 changes every
      Level 11 job's calls and how its work is shown, and the Level 12 deliveries' package code.
    - **QA recommends:** Julie's version 97 playtest, and one Studio pass of all 17 end to end on
      version 97's code (a Studio turn: Executive Development's call).
- **Testing of checkpoint 1's 8:** 355 tests pass on 31006c7. One new test checks:
  - each job has its own area and its own lock;
  - jobs on different grounds never overlap;
  - today's places and locks are unchanged;
  - nothing pending is offered.
  - Studio timing and QA follow. QA's plan for it: each job rung, guided, worked to the end and
    quit partway; two players side by side at one address; the shared-ground lock; each indoor
    way in; today's areas unchanged in the place; vehicle ground; performance on the phone
    emulator.
- **IDs:** each is the property plus World's row number. "MR" numbers are from Executive Development's
  Motor Row audit. Academy numbers are T&L's.

### Level 11: built and playable (8)

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| `StorefrontWindows` | Mrs. Becker, Harvest Foods | ground-floor windows of `KeystoneFoods/Shell/OfficeBlock`; outdoor | Windows · 11 | Window tools | Existing | $315 · 125 (150 s) | Playable · end to end: Studio (v91, slot 2a); Julie's phone, v94, 2×. Not re-run since the window-side fix | The window-side fix (e5ddc1c, version 92): 5 panes, 80 spots (south 3, west 2), all laid out from outside in Play |
| `FrontageLeaves` | Mr. Ortiz, Westbridge Produce | forecourt pavers, x −552..−452, z −468..−456, y 0.8 (World's ⑤ area); outdoor | Leaves · 11 | Blower | Existing | $315 · 125 (150 s) | Playable · end to end: Studio (slot 2a); Julie's phone, v94, 2× | Same ground as Produce ⑤'s wash (WA#3): its work area stays the address, which the wash shares, so never both at once (31006c7). Gateway Drive's sidewalk is beyond |
| `WarehouseSweep` | Mr. Hayes, Junction Freight & Parcel | sort floor, x −291..−227, z −859..−822; indoor | Sweep · 11 | Broom | Existing | $250 · 100 (120 s) | Playable · end to end: Studio (slot 7); Julie's phone, v94, 3×. Version 97's new guide not run to the finish | The way in: Junction's staff entrance (World, slot 8, saved in version 96), walked in Play |
| `ForecourtWash` | Mr. Dawson, Westbridge Travel Center | the car fuel forecourt: x 516.5..526.5 and 530.5..548.5, z −556..−530 (`Config/Leaves`), clear of the pump islands; outdoor | Wash · 11 | Pressure washer | Existing | $375 · 150 (180 s) | Playable · end to end: Studio (slot 2a, slot 7); Julie's phone, v94, 1× | Motor Row's rule: keep off the drive aisles, or pause while a car moves. No vehicle zone yet (T&L hasn't asked for one: only bikes pass) |
| `ExteriorDetail` | Mr. Delgado, Precision Auto Spa | the SUV backed into detailing bay 1, pin (654, 0.25, −516) (`Config/WorkSites`); indoor | Detail · 11 | Car wash kit | Existing | $315 · 125 (150 s) | Playable · end to end: Studio (v91). Never offered to Julie on v94 | Detailing takes the nearest model carrying `Vehicle` within 12 studs of its point (`JobService.workCar`). Wave A #26's sweep keeps bay 1's work zone out |
| `YardCleanup` | Mr. Sawyer, Sawyer Lumber | the drive-through lane, x −572..−417, z −870..−854; outdoor | Cleanup · 11 | Trash bag | Existing | $250 · 100 (120 s) | Playable · end to end: Julie's phone, v94, 3×. No Studio run recorded | **Vehicle ground.** Under the rule it pauses while a ridden bike or driven vehicle is in the lane (zone CP_Sawyer_Lane, checked by T&L). The pause isn't built yet |
| `TownHallLawn` | Mrs. Bennett, Westbridge Town Hall | x −97.5..−38, z −506..−457, y 0.12; outdoor | Mow · 11 | Mower | Existing | $440 · 175 (210 s) | Playable · end to end: Studio (5c5b9ae), pay not recorded. Never rang for Julie on v94 | Town Hall ⑥'s cleanup (in the reserve) would have to keep off the lawn while it's mowed |
| `TownHallDocuments` | Mrs. Bennett, Westbridge Town Hall | papers from the Community Center's lobby (Maplewood) to Town Hall | Delivery · 11 | Box (document box) | Existing | $250 · 100 (120 s) | Playable · end to end: Studio (5c5b9ae), pay not recorded. Never offered to Julie on v94 | The first Level 11 call for anyone who hasn't done it (L2, 4bce8cb). It stays out of the normal pick between its two rings (6b222da). **Wording:** Mrs. Bennett's introduction reads "speaks highly of your a document run" (her line's "your {work}" with this job's work words): a customer-record fix for Julie |

### Level 11: Commerce Park (63 jobs in 58 rows; the 12 dock-apron jobs are in 7 rows, one per well)

**Westbridge Produce: Mr. Ortiz (today's customer)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Produce ① (WA#1) `ProduceRackSweep` | Mr. Ortiz, Westbridge Produce | warehouse, racked half, x −544..−481, z −544..−490, y 0.8; indoor | Sweep · 11 | Broom | Existing | Measured 135 s, 137 targets · $280 · 115 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Keep out the 3 rack runs. Way in: the main entrance's `WorkEntrance` (−546, 0.8, −468.5), in the place since World's slot 12b, saved at Executive Development's next save |
| Produce ② (WA#2) | Mr. Ortiz, Westbridge Produce | cross aisle and staging, x −481..−453, z −544..−490; indoor | Sweep · 11 | Broom | Existing | Not set · 75 s (~104) | **WA-CP2** | Keep out the forklift, pallet jack, sorting tables, conveyor and scale. **The dock lanes:** the invisible Deliveries `ServicePoint` (x −466..−454, z −541..−492) lies inside the area. Kept out, about 875 sq studs are left: about 45 s, under the 70-second rule. Measured in checkpoint 2, then merged with ③ (the front hall, in the reserve) or held |
| Produce ④ | Mr. Ortiz, Westbridge Produce | south windows and the corner curtain wall; the west return; outdoor | Windows · 11 | Window tools | Existing | Not set · 150 s (90, the cap) | **WA-CP2** | Passed World's pane check: 8 panes, 161 spots (south 6/104, west 2/57). Keep out the door leaves and the walkway on the west |
| Produce ⑤ (WA#3) `ProduceForecourtWash` | Mr. Ortiz, Westbridge Produce | forecourt pavers, x −552..−452, z −468..−456, y 0.8; outdoor | Wash · 11 | Pressure washer | Existing | Measured 195 s, 183 targets · $405 · 165 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | **Same ground as FrontageLeaves:** its `ground` is the address, FrontageLeaves's work area, so one lock. The planter and bed curbs are solid, so no spot lands on them |
| Produce ⑦ (WA#4) | Mr. Ortiz, Westbridge Produce | west lot stalls, x −572..−556, z −550..−456, and the walkway; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 90 s (~21) | **WA-CP2** | **Never the Loop** (the trucks' road). Keep out the accessible stall's sign |
| Produce ⑥ | Mr. Ortiz, Westbridge Produce | dock apron, truck well, x −452..−412, z −544..−489; outdoor | Wash · 11 | Pressure washer | Existing | Not set · time not given (~2,200 sq) | **V** | Trucks at the 4 docks. Bike deliveries come down to the dock face. 1 or 2 jobs (12 across the 7 wells) |

**Harvest Foods: Mrs. Becker (today's customer)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Harvest ① (WA#5) `HarvestAisleSweep` | Mrs. Becker, Harvest Foods | pick aisles, x −516..−480, z −637..−582, y 0.8; indoor | Sweep · 11 | Broom | Existing | Measured 90 s, 94 targets · $190 · 75 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Keep out the rack runs. The three PickAisle `ServicePoint`s stay in: the aisles are what's swept (QA asked to confirm). Way in: the main entrance's `WorkEntrance` (−551.5, 0.8, −581), in the place since 12b |
| Harvest ② (WA#6) | Mrs. Becker, Harvest Foods | cross aisle, x −480..−453, z −642..−566; indoor | Sweep · 11 | Broom | Existing | Not set · 90 s (~117) | **WA-CP2** | Keep out the forklift bay, fleet bay and order assembly. **The dock lanes** (x −466..−453, the Deliveries `ServicePoint`) take half its width: measured in checkpoint 2, then merged with ③ (the front of house, in the reserve) or held, as Produce ② |
| Harvest ④ (WA#7) `HarvestStripLeaves` | Mrs. Becker, Harvest Foods | south strip, x −552..−452, z −566..−556, y 0.8; outdoor | Leaves · 11 | Blower | Existing | Measured 150 s, 132 targets · $315 · 125 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Its own `y` 0.8 (World's check: without it, 184 of 250 leaves float). Piles at x −549 and −455. Keep out the bike racks |
| Harvest ⑤ (WA#8) | Mrs. Becker, Harvest Foods | back service strip: walk, bin pad, refrigeration yard (z −653..−642); outdoor | Wash · 11 | Pressure washer | Existing | Not set · 165 s (~124) | **WA-CP2** | Keep out the 2 condensers and the dumpster |
| Harvest ⑦ (WA#9) | Mrs. Becker, Harvest Foods | west lot stalls, x −572..−556, z −656..−556; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 75 s (~18) | **WA-CP2** | **Never the Loop** |
| Harvest ⑥ | Mrs. Becker, Harvest Foods | dock apron, x −452..−412, z −642..−587; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~2,200 sq) | **V** | Trucks at the 4 docks. 1 or 2 jobs |

**The Copper Spoon: Ms. Moretti (a Level 12 customer; waits for A1)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Copper Spoon ①+② | Ms. Moretti, The Copper Spoon | main kitchen (x −507.6..−464.2, z −715.9..−696.2), storage, receiving and dispatch; indoor | Sweep · 11 | Broom | Existing | Not set · 90 s (~122) | **Conf. B (A1)** | Keep out the ranges, prep tables, hoods, every `Station`, the shelving and the cooler and freezer. Watch the 4 east service doors |
| Copper Spoon ④ | Ms. Moretti, The Copper Spoon | west 4 windows and north 2; outdoor | Windows · 11 | Window tools | Existing | Not set · 135 s (~128 spots) | **Conf. B (A1)** | Passed World's pane check: 9 panes, 128 spots (north 5/80, west 4/48). Keep out the walkway on the west |
| Copper Spoon ⑤ | Ms. Moretti, The Copper Spoon | terrace (x −536..−500, z −747.5..−732), entry walk, staff path; outdoor | Leaves · 11 | Blower | Existing | Not set · 105 s (~125) | **Conf. B (A1)** | Needs its own `y` 0.8: the marker landed on a dining set. Keep out the pergola posts, the 3 dining sets and the pots |
| Copper Spoon ⑥ | Ms. Moretti, The Copper Spoon | service yard, x −476..−452, z −678..−660, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 105 s (~77) | **Conf. B (A1)** | Keep out the bin enclosure and bins. Watch the service doors |
| Copper Spoon ⑧ | Ms. Moretti, The Copper Spoon | west lot stalls, x −572..−556, z −749..−656, and the bike pad; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 75 s (~18) | **Conf. B (A1)** | **Never the Loop** |
| Copper Spoon ⑦ | Ms. Moretti, The Copper Spoon | covered van court, x −452..−430, z −740..−696 (roof at 12); outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~970 sq) | **V (A1)** | The vans' 3 stalls. Keep out the van in stall 1 |
| Copper Spoon ⑨ | Ms. Moretti, The Copper Spoon | `CateringVan`, stall 1, (−441, −733.2); outdoor | Detail · 11 | Car wash kit | Existing | Not set · not given | **V (A1)** | It stands where the vans drive. It needs `Vehicle` put back (World, 35826da took it out). Under the court's roof |

**Sawyer Lumber: Mr. Sawyer (today's customer)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Sawyer ①+② (WA#10) | Mr. Sawyer, Sawyer Lumber | warehouse (x −481.5..−453, z −853..−811) and showroom (x −515..−482.5, z −848..−811); indoor | Sweep · 11 | Broom | Existing | Not set · 90 s (~118) | **WA, waits for Julie** | **The route:** the contractor counter blocks the showroom-to-warehouse doorway, so the doorway link was taken back out (a0ace1f). The guide goes round outside (183 studs). Julie's choice: (a) shorten the counter, or (b) split #10 into two sweeps with their own doors (each may fall under the 70-second rule). Keep the staging lanes clear |
| Sawyer ④ (WA#11) `SawyerForecourtLeaves` | Mr. Sawyer, Sawyer Lumber | forecourt pavers, x −528..−452, z −810..−791, y 0.8; outdoor | Leaves · 11 | Blower | Existing | Measured 240 s, 197 targets · $500 · 200 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Keep out the 2 porch planters |
| Sawyer ⑤ north (WA#12) | Mr. Sawyer, Sawyer Lumber | car park, x −572..−528, z −844..−823, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 225 s (~167) | **WA-CP2** | Same ground as ⑤ south and ⑧ (one lock). Watch where cars turn into the stalls. The crossing at x −532..−528 falls in both halves |
| Sawyer ⑤ south (WA#13) | Mr. Sawyer, Sawyer Lumber | car park, x −572..−528, z −823..−802; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 225 s (~167) | **WA-CP2** | As ⑤ north |
| Sawyer ⑧ (WA#14) | Mr. Sawyer, Sawyer Lumber | car park, as ⑤; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 90 s (~21) | **WA-CP2** | Same ground as the two washes |
| Sawyer ⑨ (WA#15) | Mr. Sawyer, Sawyer Lumber | outdoor yard (x −520..−432, z −880..−870) and staff lot (x −452..−412, z −816..−791); outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 90 s (~21) | **WA-CP2** | Watch the yard forklift. Keep out the yard stock and the cedar screen |
| Sawyer ⑥ | Mr. Sawyer, Sawyer Lumber | dock apron, x −452..−412, z −844..−816; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~1,120 sq) | **V** | Trucks at docks z −823 and −837. Keep out the box truck at dock 2. 1 or 2 jobs |
| Sawyer ⑩ | Mr. Sawyer, Sawyer Lumber | the Sawyer pickup in the lane, pivot (−526.4, 0.2, −859.0), with its trailer; outdoor | Detail · 11 | Car wash kit | Existing | Not set · not given | **V** | It's in the lane. It already carries `Vehicle` ("Standard pickup"). It needs a reach check |

**Junction Freight & Parcel: Mr. Hayes (today's customer)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Junction ② | Mr. Hayes, Junction Freight & Parcel | the office's south curtain wall and the drivers' window, 6 panes; outdoor | Windows · 11 | Window tools | Existing | Not set (the 151 proposes about $280 · 115 XP, measured first) · 135 s | **WA-CP2** | Passed World's pane check: the south face 6 panes, 68 spots. The east face's 6 (78 spots) stand in the courier lane (V) and join it at the lane's release |
| Junction ③ (WA#16) `JunctionForecourtLeaves` | Mr. Hayes, Junction Freight & Parcel | forecourt pavers, x −292..−226, z −800..−791, y 0.8; outdoor | Leaves · 11 | Blower | Existing | Measured 75 s, 69 targets · $155 · 65 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Clear of the staff entrance's walkway. Keep out the parcel lockers and the bike hoops. The entrance's open leaf (non-colliding) stands in the area: no keep-out needed (World) |
| Junction ④ | Mr. Hayes, Junction Freight & Parcel | dock apron, x −332..−292, z −860..−795; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~2,600 sq) | **V** | Keep out the day cab and pup at dock 1 and the box truck at dock 3. The marker's centre is in the well at −3, so 242 cells drop. 1 or 2 jobs |
| Junction ⑤ | Mr. Hayes, Junction Freight & Parcel | rear lane, x −388..−207, z −878..−860, y 0.2; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · not given (~3,260 sq) | **V** | The rear lane carries vans and trucks. Keep out the hedge and its 6 trees |
| Junction ⑦ | Mr. Hayes, Junction Freight & Parcel | truck court, x −388..−332, z −860..−806; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · not given (~3,020 sq) | **V** | Trucks turning |
| Junction ⑧ | Mr. Hayes, Junction Freight & Parcel | `Van1` at courier stand A, (−221.2, −850.0); outdoor | Detail · 11 | Car wash kit | Existing | Not set · not given | **V** | It needs `Vehicle` put back (World). It's under the courier canopy (13 high), so the top may be out of reach |

**Star Laundry: Mrs. Chen (a Level 12 customer; waits for A1)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Star ①+② | Mrs. Chen, Star Laundry | plant, clean side (x −347..−268, z −510..−479) and soiled side (x −347..−290, z −530..−510); indoor | Sweep · 11 | Broom | Existing | Not set · 90 s (~131) | **Conf. B (A1)** | Keep out the machines, tables, carts and forklift. The boiler room is staff-only. Watch the transfer doors |
| Star ④ | Mrs. Chen, Star Laundry | south, north and east windows (6); outdoor | Windows · 11 | Window tools | Existing | Not set · 150 s (90) | **Conf. B (A1)** | Passed World's pane check: 6 panes, 104 spots |
| Star ⑤ west half | Mrs. Chen, Star Laundry | front garden, x −348..−246, z −478..−456 (where it's split isn't given); outdoor | Leaves · 11 | Blower | Existing | Not set · 135 s (~157) | **Conf. B (A1)** | Same ground as ⑤ east and ⑧ mowing. Keep out the bench, bike hoops and monument. Gateway Drive's sidewalk is beyond |
| Star ⑤ east half | Mrs. Chen, Star Laundry | as above; outdoor | Leaves · 11 | Blower | Existing | Not set · 135 s (~157) | **Conf. B (A1)** | As the west half. It needs `y` 0 (ground): the marker landed on a birch |
| Star ⑧ | Mrs. Chen, Star Laundry | front lawn, x −342..−270, z −473.6..−456 (ground grass, y 0); outdoor | Mow · 11 | Mower | Existing | Not set · 120 s (~318; 324 cells clear in Studio) | **Conf. B (A1)** | Same ground as the leaves. Keep out the 3 birches and the staff walk |
| Star ⑨ | Mrs. Chen, Star Laundry | east lot stalls, x −234..−218, z −550..−456; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 75 s (~17) | **Conf. B (A1)** | **Never the east aisle** |
| Star ⑥ | Mrs. Chen, Star Laundry | transfer yard (x −348..−300, z −544..−530) and bin pad, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 195 s (~144) | **V (A1)** | One zone with Brightwater's van lane (the linen shuttle's path, z −572.5..−533.5). It pauses while a vehicle is in it |
| Star ⑦ | Mrs. Chen, Star Laundry | dock apron, x −387..−348, z −527..−481; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~1,790 sq) | **V (A1)** | Trucks at the 3 docks. 1 or 2 jobs |

**Brightwater Linen: Ms. Vasquez (a Level 12 customer; waits for A1)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Brightwater ①+② | Ms. Vasquez, Brightwater Linen | rack aisles (x −309..−282, z −630..−576), the cross aisle and the dispatch lanes; indoor | Sweep · 11 | Broom | Existing | Not set · 75 s (~110) | **Conf. B (A1)** | Keep out the soiled room, pack tables and forklift. Watch the loading court (x −348..−337) |
| Brightwater ③ | Ms. Vasquez, Brightwater Linen | east curtain wall and 2 ribbon windows; outdoor | Windows · 11 | Window tools | Existing | Not set · 150 s (90) | **Conf. B (A1)** | Passed World's pane check: 5 panes, 119 spots |
| Brightwater ④ | Ms. Vasquez, Brightwater Linen | plaza (x −256..−238, z −612..−594) and the south mulch strip; outdoor | Leaves · 11 | Blower | Existing | Not set · 75 s (~91) | **Conf. B (A1)** | Keep out the beds |
| Brightwater ⑦ | Ms. Vasquez, Brightwater Linen | east lot stalls (x −234..−218, z −656..−556), the rear walk and the bin pad; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 90 s (~23) | **Conf. B (A1)** | **Never the east aisle** |
| Brightwater ⑤ half 1 | Ms. Vasquez, Brightwater Linen | van lane, x −348..−300, z −576..−544, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given | **V (A1)** | The fleet vans. One half at a time. One zone with Star ⑥ |
| Brightwater ⑤ half 2 | Ms. Vasquez, Brightwater Linen | as above; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given | **V (A1)** | As half 1 |
| Brightwater ⑥ | Ms. Vasquez, Brightwater Linen | dock apron, x −376..−337, at docks z −616, −603 and −590; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~1,800 sq) | **V (A1)** | Trucks. 1 or 2 jobs |

**Lakeside Event Rentals: Ms. Parker (a Level 12 customer; waits for A1)**

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Lakeside ①+② | Ms. Parker, Lakeside Event Rentals | main aisle (x −330..−317, z −727..−665), staging lanes and van bay (x −347..−335); indoor | Sweep · 11 | Broom | Existing | Not set · 90 s (~113) | **Conf. B (A1)** | Keep out the wash bay, tent care, repairs and forklift bay. Watch the van door and the staging lanes |
| Lakeside ④ | Ms. Parker, Lakeside Event Rentals | north storefront, east and south windows; outdoor | Windows · 11 | Window tools | Existing | Not set · 150 s (90) | **Conf. B (A1)** | Passed World's pane check: 9 panes, 128 spots (the pane under the 26-stud marquee has no open sky in reach, so it's left out) |
| Lakeside ⑤ | Ms. Parker, Lakeside Event Rentals | forecourt pavers, x −284..−238, z −749..−728, y 0.8; outdoor | Leaves · 11 | Blower | Existing | Not set · 120 s (~136) | **Conf. B (A1)** | Keep out the bed |
| Lakeside ⑧ | Ms. Parker, Lakeside Event Rentals | tent-yard lawn (x −348..−284, z −749..−730) and side lawn (x −246..−238, z −728..−676), y **0.30**; outdoor | Mow · 11 | Mower | Existing | Not set · 150 s (~408) | **Conf. B (A1)** | At y 0.1 every cell drops, so it needs y 0.3. Keep out the tents on show and the hedge |
| Lakeside ⑨+⑩ | Ms. Parker, Lakeside Event Rentals | staff yard (x −284..−240, z −676..−656), rear strip, east lot stalls (x −234..−218, z −749..−656); outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 135 s (~33) | **Conf. B (A1)** | A player can pass the screen at its south end (World's check 5), so the merged job works. **Never the east aisle** |
| Lakeside ⑪ | Ms. Parker, Lakeside Event Rentals | the box truck at dock 3, pivot (−364.6, 2.9, −699.0), 12.5 tall; outdoor | Detail · 11 | Car wash kit | Existing | Not set · to measure | **V + C (A1)** | It stands in Lakeside's dock well, so it's under CP_Lakeside_Well (T&L). It carries `Vehicle` ("26-ft box truck"). C: whether a player reaches its top |
| Lakeside ⑥ half 1 | Ms. Parker, Lakeside Event Rentals | van apron, x −388..−348, z −749..−709, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given | **V (A1)** | The van to and from its door. Keep out `LakesideVan` |
| Lakeside ⑥ half 2 | Ms. Parker, Lakeside Event Rentals | as above; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given | **V (A1)** | As half 1 |
| Lakeside ⑦ | Ms. Parker, Lakeside Event Rentals | dock apron, x −388..−348, z −709..−663; outdoor | Wash · 11 | Pressure washer | Existing | Not set · not given (~1,840 sq) | **V (A1)** | Trucks at the 3 docks. Keep out the box truck at dock 3. 1 or 2 jobs |
| Lakeside van | Ms. Parker, Lakeside Event Rentals | `LakesideVan`, about (−359.5, −718), on the van apron; outdoor | Detail · 11 | Car wash kit | Existing | Not set · not given | **V (A1)** | It needs `Vehicle` put back (World) |

*Dock aprons:* 7 wells and 12 jobs (T&L):
- Junction's is one job, the north half (z −860..−828);
- Sawyer's is one job;
- the other five are in halves: Produce, Harvest Foods, Star Laundry, Brightwater and Lakeside.

*Their height:* World's rows give the aprons at y 0.2, but the wells are sunk, with their pads at
−3.0. At Junction the marker's centre falls in the well and the ramps drop 242 cells. Each apron's
marker height is set at its release, in the rule's Studio walk.

### Level 11: Town Hall, the Commons, the trail, the medians and Motor Row's walk (31)

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Town Hall ①+② (WA#17) `TownHallSweep` | Mrs. Bennett, Westbridge Town Hall | lobby (x −160..−125) and municipal hall (x −125..−101), z −505..−471, y 2.6; indoor | Sweep · 11 | Broom | Existing | Measured 75 s, 86 targets · $155 · 65 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Kept out: behind each counter (staff) and the two `ServicePoint`s in front of them (World's rule 3). The front door's `WorkEntrance` (−142.5, 2.6, −470.5) is in the place since 12b. It's a working door, so while it's shut the guide shows a straight line; from just inside, both rooms route |
| Town Hall ④ (WA#18) `TownHallForecourtLeaves` | Mrs. Bennett, Westbridge Town Hall | brick forecourt, x −186.5..−98.5, z −470..−456, y 0.8; outdoor | Leaves · 11 | Blower | Existing | Measured 75 s, 61 targets · $155 · 65 at today's rate (the framework's first data) | **Built, CP1** (main 40eaec1; in Studio, slot 12h) | Its own `y` 0.8 keeps the portico deck (2.6) out. The flagpole base and lamps block spots themselves. Gateway Drive's sidewalk is beyond |
| Town Hall ⑤ (WA#19) | Mrs. Bennett, Westbridge Town Hall | portico deck (30.8 × 7, y 2.6), ramp and landing; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 90 s (~68) | **WA-CP2** | Kept apart from ④. Keep out the columns and ramp rails. Watch the doors |
| Commons mow W, z −658..−625 | Ms. Tran, Westbridge Commons | event lawn, x 42..110, top 0.12; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (~560; 501 clear in Studio) | **Conf. B** | Keep out the bandstand, its steps and beds. One of World's ①–⑥ (which number isn't stated) |
| Commons mow E, z −658..−625 | Ms. Tran, Westbridge Commons | x 110..178; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (501 clear) | **Conf. B** | As above |
| Commons mow W, z −592..−559 | Ms. Tran, Westbridge Commons | x 42..110; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (578 clear) | **Conf. B** | — |
| Commons mow E, z −592..−559 | Ms. Tran, Westbridge Commons | x 110..178; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (578 clear) | **Conf. B** | — |
| Commons mow W, z −559..−526 | Ms. Tran, Westbridge Commons | x 42..110; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (578 clear) | **Conf. B** | — |
| Commons mow E, z −559..−526 | Ms. Tran, Westbridge Commons | x 110..178; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (578 clear) | **Conf. B** | — |
| Commons mow W, z −625..−592 (event) | Ms. Tran, Westbridge Commons | x 42..110; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (547 clear) | **Conf. B** | **Under the event layout.** It uses EventSetup's property, so it's never mowed during an event |
| Commons mow E, z −625..−592 (event) | Ms. Tran, Westbridge Commons | x 110..178; outdoor | Mow · 11 | Mower | Existing | Not set · 195 s (547 clear) | **Conf. B** | As above |
| Commons ⑧ | Ms. Tran, Westbridge Commons | the gravel ring (4 wide, about 570 long, y 0.2); outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 105 s (~26) | **Conf. B** | Held during an event. Keep out the bandstand |
| Commons ⑨ section 1 | Ms. Tran, Westbridge Commons | club plaza, east half, x 110..190, z −505..−456, y 0.8 (the split isn't given); outdoor | Leaves · 11 | Blower | Existing | Not set · 240 s (~274) | **Conf. B** | Same ground as ⑬. Keep out the planters, benches, fountain, notice board, bike racks and power posts |
| Commons ⑨ section 2 | Ms. Tran, Westbridge Commons | as above; outdoor | Leaves · 11 | Blower | Existing | Not set · 240 s (~274) | **Conf. B** | As above |
| Commons ⑩ section 1 | Ms. Tran, Westbridge Commons | club plaza, west half, x 30..110, in sections of 30 × 30; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 240 s (~176) | **Conf. B** | Same ground as ⑫. It needs `y` 0.8 (at x 30..60 the marker landed on catmint). Keep out the pavilion and the arch. Watch the PlazaWalk |
| Commons ⑩ section 2 | Ms. Tran, Westbridge Commons | as above; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 240 s (~176) | **Conf. B** | As above |
| Commons ⑩ section 3 | Ms. Tran, Westbridge Commons | as above; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 240 s (~176) | **Conf. B** | As above |
| Commons ⑩ section 4 | Ms. Tran, Westbridge Commons | as above; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 240 s (~176) | **Conf. B** | As above |
| Commons ⑫ | Ms. Tran, Westbridge Commons | plaza, west half, x 30..110; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 195 s (~44) | **Conf. B** | Same ground as the ⑩ washes |
| Commons ⑬ | Ms. Tran, Westbridge Commons | plaza, east half, x 110..190; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 195 s (~44) | **Conf. B** | Same ground as the ⑨ leaves |
| Commons ⑭+⑮ | Ms. Tran, Westbridge Commons | south green, x −175..−145 and −140..−45, z −533..−519; outdoor | Mow · 11 | Mower | Existing | Not set · 165 s (~438; 380 clear in Studio) | **Conf. B** | The cycling loop is just south. Keep out the 5 trees and the benches |
| Commons ⑯ | Ms. Tran, Westbridge Commons | lake path ring, 6 out from the lake, y 0.35; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 135 s (~33) | **Conf. B** | Keep out the 4 benches, the deck and the bollards |
| Commons ⑰ | Ms. Tran, Westbridge Commons | lake path, south and east sides, y 0.35; outdoor | Leaves · 11 | Blower | Existing | Not set · 150 s (~168) | **Conf. B** | Passed World's check: on the south side 178 of 204 rays land on the path, none in the trees; on the east side 4 land on a tree's base |
| Trail ① | Ms. Tran, the Entrance and Maple Creek Trail | trail, x −580..−306, z −335..−327, y 0.3; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 105 s (~25) | **Conf. B** | **Cyclists share the trail.** Keep out the benches, flowers and bollards |
| Trail ② | Ms. Tran, the Entrance and Maple Creek Trail | x −306..−32; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 105 s (~25) | **Conf. B** | As ① |
| Trail ③ | Ms. Tran, the Entrance and Maple Creek Trail | x 32..306; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 105 s (~25) | **Conf. B** | As ① |
| Trail ④ | Ms. Tran, the Entrance and Maple Creek Trail | x 306..580; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 105 s (~25) | **Conf. B** | As ① |
| Trail ⑤ | Ms. Tran, the Entrance and Maple Creek Trail | under the creek willows and grove, for example x 32..180; outdoor | Leaves · 11 | Blower | Existing | Not set · 150 s (~165) | **C** | Leaves under the trees. It needs `y` 0.3: the marker landed in the creek gap at x 106. Cyclists |
| Trail ⑥ | Ms. Tran, the Entrance and Maple Creek Trail | bridge sidewalks, x ±24..±30, z −374..−340, y 0.8; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 105 s (~74) | **Conf. B** | **The boulevard's traffic lane runs beside it.** Keep out the lamps and plaques |
| Medians ⑦ | Ms. Tran, Westbridge (boulevard medians) | the 5 planted medians, 5 wide, about 340 long in all; outdoor | Mow · 11 | Mower | Existing | Not set · 135 s (~388) | **Conf. B** | Kept 3 studs back from each end, where people cross and vehicles turn. T&L checks again if traffic comes. Keep out the 13 oaks and their beds |
| Motor Row walk | Ms. Tran, Motor Row's public walk | the tree-lined walk from the Commons; outdoor. The area isn't laid out yet (Executive Development's Motor Row audit) | Leaves · 11 | Blower | Existing | Not set · by Studio count | **Conf. B** | — |

### Level 11: Motor Row (43)

**Areas:**
- **Wave A's 8 rows (#20–#27)** have their areas from the builders, in Executive Development's
  MOTOR_ROW_LEVEL11_JOB_AUDIT.md (c4a7960). Four of them split, so they make 12 jobs.
- **The others** have no areas yet. Their targets and times come from a Studio count.
- **Premier's showroom glass** is out: no window glass in reach (see the reserve).

**Vehicle ground:**
- **#20 and #24 are held** under the vehicle rule (T&L; Executive Development). Testers drive the
  pickup over the Travel Center's lanes today.
- **Five apron and drive washes** have no zone in `Config/VehicleZones`: Commercial Motors MR④,
  Collision MR③, Auto Service MR③, the Spa's #25 and Economy MR④.
  - Today only bikes pass, and their rule is to keep off the drive aisles or pause while a car
    moves.
  - T&L recommends zones now, so they never need a redesign once cars drive.
  - Holding them is Julie's call. They're counted as confirmed here.

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Travel Center #20 A | Mr. Dawson, Westbridge Travel Center | diesel lane D1, x 469..483, z −664..−580, y 0.2 (the north 48 under the canopy); outdoor | Wash · 11 | Pressure washer | Existing | Not set · about 4.8 min (Executive Development's estimate) | **V (held)** | Testers drive the pickup over the lanes today (T&L). Keep out the pump islands either side. Later, rigs fuel here: pause while one moves |
| Travel Center #20 B | Mr. Dawson, Westbridge Travel Center | diesel lane D2, x 486..500, z −664..−580, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · about 4.8 min | **V (held)** | As #20 A. One lane stays open for fuel |
| Travel Center #21 | Mr. Dawson, Westbridge Travel Center | the shop, x 515..564, z −628.75..−607, y 0.8; indoor | Sweep · 11 | Broom | Existing | Not set · by count (about 720 sq after the fixtures) | **WA-CP3** | Keep out the coffee bar, 2 gondolas and the shelves. Way in: a `WorkEntrance` at the front doors (539.5, 0.8, −605.5), in TravelCenter.luau, not yet in the place. Check the 70-second rule; if short, add the drivers' lounge |
| Travel Center MR④ | Mr. Dawson, Westbridge Travel Center | the store's front windows (the coolers' glass is inside and doesn't count); outdoor | Windows · 11 | Window tools | Existing | Not set · by count | **WA-CP3** | Passed World's pane check: the building has 10 panes, 251 spots in reach |
| Travel Center #22 | Mr. Dawson, Westbridge Travel Center | mowing the Gateway corner lawn (x 540..567, z −510..−461 in three steps) and the car-exit lawn; outdoor | Mow · 11 | Mower | Existing | Not set · by count | **WA-CP3** | The lawn as first listed was too small (Executive Development). **Gameplay's choice:** mow the corner and share its ground with #23 A's leaves, one lock, as Star Laundry's lawn and leaves do |
| Travel Center #23 A | Mr. Dawson, Westbridge Travel Center | leaves and needles in the pines' corner: the Gateway corner and the car-exit lawn; outdoor | Leaves · 11 | Blower | Existing | Not set · about 3 min | **WA-CP3** | Same ground as #22 (one lock). Keeps south of z −514, where cars leave east |
| Travel Center #23 B | Mr. Dawson, Westbridge Travel Center | the drivers' walk (x 503..512, z −664..−580, y 0.8), the walk to the drivers' door, and the kerb strip (x 510..512, z −580..−510, top 0.72); outdoor | Leaves · 11 | Blower | Existing | Not set · about 2 min | **WA-CP3** | Each piece at its own `y`. Keep out the flood pole and the lane board's legs |
| Travel Center #24 A | Mr. Dawson, Westbridge Travel Center | truck parking P1–P4, x 366..424, z −664..−580, y 0.2; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · by count (about 3,570 sq) | **V (held)** | Testers drive here today (T&L). Keep out the parked sleeper rigs 1 and 2 |
| Travel Center #24 B | Mr. Dawson, Westbridge Travel Center | truck parking P5–P7, x 424..466, z −664..−580, y 0.2; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · by count (about 2,880 sq) | **V (held)** | As #24 A; keep out sleeper rig 6 |
| Spa #25 A | Mr. Delgado, Precision Auto Spa | the pay lanes, x 602..652, z −560..−536.5, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · about 4 min | **WA-CP3** | Keep out the 2 islands, pay stations, columns and bollards, and the sedan at the pay station. Cars queue here: T&L suggests a zone (Julie's call on the five Motor Row washes) |
| Spa #25 B | Mr. Delgado, Precision Auto Spa | the vacuum bays, x 599..619.5, z −519..−471, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · about 3.5 min | **WA-CP3** | Keep out the sedan at vacuum 2, the 3 vacuum pads and the sign's post. Pause while a car moves in or out |
| Spa #26 | Mr. Delgado, Precision Auto Spa | the three detailing bays, x 639.6..665.875, z −523.375..−479.1, y 0.25; indoor | Sweep · 11 | Broom | Existing | Not set · by count (about 720 sq) | **WA-CP3** | Keep out bay 1's work zone (ExteriorDetail's) and bay 3's sedan. Way in: a `WorkEntrance` at the reception door (638.3, 0.8, −531.9), in AutoSpa.luau, not yet in the place. Check the 70-second rule |
| Spa #27 | Mr. Delgado, Precision Auto Spa | the birch grove's gravel bed, x 599..619.5, z −471..−456, y 0.65; outdoor | Leaves · 11 | Blower | Existing | Not set · by count (about 300 sq) | **WA-CP3** | 5 birches. Keep clear of the exit lane and of vacuum space 3. **Small:** check the 70-second rule |
| Commercial Motors MR① | Mr. Turner, Westbridge Commercial Motors | the showroom's glazed corner on the Loop; outdoor | Windows · 11 | Window tools | Existing | Not set · by count | **Conf. B** | Passed World's pane check: 6 panes, 185 spots |
| Commercial Motors MR② | Mr. Turner, Westbridge Commercial Motors | the showroom; indoor | Sweep · 11 | Broom | Existing | Not set · by count | **Conf. B** | — |
| Commercial Motors MR③ | Mr. Turner, Westbridge Commercial Motors | the truck shop (49 × 46, 3 bays); indoor | Sweep · 11 | Broom | Existing | Not set · by count | **Conf. B** | — |
| Commercial Motors MR④ | Mr. Turner, Westbridge Commercial Motors | the service apron; outdoor | Wash · 11 | Pressure washer | Existing | Not set · by count | **Conf. B** | Trucks in and out of the bays. One of the five washes T&L would give a zone (Julie's call) |
| Commercial Motors MR⑤ | Mr. Turner, Westbridge Commercial Motors | 3 birches and river-rock beds; outdoor | Leaves · 11 | Blower | Existing | Not set · by count | **Conf. B** | — |
| Collision MR① | Ms. Jensen, Motor Row Collision & Recovery | the reception's glass on two faces; outdoor | Windows · 11 | Window tools | Existing | Not set · by count | **Conf. B** | Passed World's pane check: 5 panes, 84 spots |
| Collision MR② | Ms. Jensen, Motor Row Collision & Recovery | the body shop (54 × 48, 3 bays); indoor | Sweep · 11 | Broom | Existing | Not set · by count | **Conf. B** | **Never inside the paint booth** |
| Collision MR③ | Ms. Jensen, Motor Row Collision & Recovery | the bay apron and lane; outdoor | Wash · 11 | Pressure washer | Existing | Not set · by count | **Conf. B** | Tow trucks and cars. One of the five washes T&L would give a zone (Julie's call) |
| Collision MR④ | Ms. Jensen, Motor Row Collision & Recovery | the fenced recovery yard (5 yard spaces, 2 tow-truck spaces); outdoor | Cleanup · 11 | Trash bag | Existing | Not set · by count | **Conf. B** | Two flatbed tow trucks are parked there (props): keep them out |
| Collision MR⑤ | Ms. Jensen, Motor Row Collision & Recovery | 3 birches on the yard's south strip, and the planted strip; outdoor | Leaves · 11 | Blower | Existing | Not set · by count | **Conf. B** | — |
| Auto Service MR① | Mr. Ellis, Westbridge Auto Service | the service hall (54 × 53, 5 bays); indoor | Sweep · 11 | Broom | Existing | Not set · by count | **Conf. B** | — |
| Auto Service MR② | Mr. Ellis, Westbridge Auto Service | the bay doors' glazed panels and the office windows; outdoor | Windows · 11 | Window tools | Existing | Not set · by count | **Conf. B** | Passed World's pane check: 5 panes, 50 spots. Close to the 70-second rule: measure it |
| Auto Service MR③ | Mr. Ellis, Westbridge Auto Service | the yard and drive; outdoor | Wash · 11 | Pressure washer | Existing | Not set · by count | **Conf. B** | A drive. One of the five washes T&L would give a zone (Julie's call) |
| Auto Service MR④ | Mr. Ellis, Westbridge Auto Service | the yard (7 yard spaces); outdoor | Cleanup · 11 | Trash bag | Existing | Not set · by count | **Conf. B** | — |
| Economy MR① pair 1 | Ms. Young, Economy Motors | 2 neighbouring cars on show (13 in two rows); outdoor | Detail · 11 | Car wash kit | Existing | Not set · ~300 s for 2 cars (150 s each) | **C** | If a pair measures over 5 minutes, it becomes two single-car jobs. Each point is set nearer its own car |
| Economy MR① pair 2 | Ms. Young, Economy Motors | as above | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | As pair 1 |
| Economy MR① pair 3 | Ms. Young, Economy Motors | as above | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | As pair 1 |
| Economy MR① pair 4 | Ms. Young, Economy Motors | as above | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | As pair 1 |
| Economy MR① pair 5 | Ms. Young, Economy Motors | as above | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | As pair 1 |
| Economy MR① pair 6 | Ms. Young, Economy Motors | as above | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | As pair 1 |
| Economy MR① single | Ms. Young, Economy Motors | the 13th car | Detail · 11 | Car wash kit | Existing | Not set · ~150 s | **C** | World's Studio read counts 15 cars (8 sedans, 7 SUVs) against the audit's 13 on show: World to say which 13 |
| Economy MR② | Ms. Young, Economy Motors | the pavilion windows; outdoor | Windows · 11 | Window tools | Existing | Not set · by count | **Conf. B** | Passed World's pane check: 5 panes, 144 spots |
| Economy MR③ | Ms. Young, Economy Motors | the sales floor; indoor | Sweep · 11 | Broom | Existing | Not set · by count | **Conf. B** | — |
| Economy MR④ | Ms. Young, Economy Motors | the lot; outdoor | Wash · 11 | Pressure washer | Existing | Not set · by count | **Conf. B** | **The turning area is never blocked.** One of the five washes T&L would give a zone (Julie's call) |
| Premier MR② | Mr. Quinn, Premier Automotive | the showroom floor; indoor | Sweep · 11 | Broom | Existing | Not set · by count | **Conf. B** | — |
| Premier MR③ | Mr. Quinn, Premier Automotive | the display plaza; outdoor | Wash · 11 | Pressure washer | Existing | Not set · by count | **Conf. B** | Keep round the people's way and the turntable |
| Premier MR④ pair A | Mr. Quinn, Premier Automotive | 2 of the 4 cars on show | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | The pair's measured time |
| Premier MR④ pair B | Mr. Quinn, Premier Automotive | the other 2 on show | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | As pair A |
| Premier MR④ plinth pair | Mr. Quinn, Premier Automotive | the 2 plinth cars | Detail · 11 | Car wash kit | Existing | Not set · ~300 s | **C** | A reach check on the plinths. The plaza, plinths and vehicle door are staff-only for cars |
| Premier MR⑤ | Mr. Quinn, Premier Automotive | the red maple and the frontage bed; outdoor | Leaves · 11 | Blower | Existing | Not set · by count | **Conf. B** | — |

### Level 11: the T&L Academy (17): Mrs. Ingram, facilities manager

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Academy ①+②+③ | Mrs. Ingram, the T&L Academy | ground floor: the lobby, the briefing room, the break room and corridor, y 0.8; indoor | Sweep · 11 | Broom | Existing | Not set · 75 s (~106) | **Conf. B** | Keep out the counter, stair, lift, chairs, lectern and kitchenette. Later it pauses while a class runs there |
| Academy ⑤+⑥+⑦ | Mrs. Ingram, the T&L Academy | first floor at 15.8: both classrooms, the offices, the corridor and the lounge; indoor | Sweep · 11 | Broom | Existing | Not set · 90 s (~117) | **Conf. B** | Keep out the stair well and its guard. Reached by the stair (T&L's audit) |
| Academy ⑬ | Mrs. Ingram, the T&L Academy | covered walk, x −647..−641, z −876..−790, y 0.8; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 120 s (~90) | **Conf. B** | Keep out the canopy posts and the curb ramp. People use the entrance |
| Academy ⑲ | Mrs. Ingram, the T&L Academy | securement station, x −623..−599, z −668..−608, y 0.2; outdoor | Wash · 11 | Pressure washer | Existing | Not set · 270 s (~198) | **Conf. B** | **Kept to x −623 and east,** clear of the drive-through inspection lane |
| Academy ⑧ | Mrs. Ingram, the T&L Academy | front glass, east face, either side of the entrance, the transom, 1 window; outdoor | Windows · 11 | Window tools | Existing | Not set · 135 s (~84) | **C** | The pane test (about 190 of glass) |
| Academy ⑯ | Mrs. Ingram, the T&L Academy | frontage walk, south part, x −598..−594, z −741.5..−460, y 0.8; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · ~55 s by targets | **C** | Measure it: under 70 s, it goes to the reserve |
| Academy ⑩+⑪+⑫ | Mrs. Ingram, the T&L Academy | warehouse: the racks and staging lanes (y 4.0) and the van bay (y 0.8); indoor | Sweep · 11 | Broom | Existing | Not set · 75 s (~104) | **V** | The docks' staging lanes, and the van bay's door once courses run. One job on two floor heights: `Config/Floors` needs a height per area first (a small config change) |
| Academy ⑭+⑮+⑰ | Mrs. Ingram, the T&L Academy | car park, both rows and the north walk; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 120 s (~29) | **V** | Crosses the car park aisle and gate 1's mouth |
| Academy ⑱ | Mrs. Ingram, the T&L Academy | under the 24 pines, x −695..−690, z −775..−520, y 0.2; outdoor | Leaves · 11 | Blower | Existing | Not set · 165 s (~179) | **V** | The skills pad's west edge: testers drive here today |
| Academy ⑳ section 1 | Mrs. Ingram, the T&L Academy | truck court, x −695..−598, z −780..−734, and by gate 2 (sections not given); outdoor | Wash · 11 | Pressure washer | Existing | Not set · 240 s (~178) | **V** | Gate 2's turns and the docks' approach. Testers' "yard" site is just south |
| Academy ⑳ section 2 | Mrs. Ingram, the T&L Academy | as above | Wash · 11 | Pressure washer | Existing | Not set · 240 s | **V** | As above |
| Academy ⑳ section 3 | Mrs. Ingram, the T&L Academy | as above | Wash · 11 | Pressure washer | Existing | Not set · 240 s | **V** | As above |
| Academy ⑳ section 4 | Mrs. Ingram, the T&L Academy | as above | Wash · 11 | Pressure washer | Existing | Not set · 240 s | **V** | As above |
| Academy ⑳ section 5 | Mrs. Ingram, the T&L Academy | as above | Wash · 11 | Pressure washer | Existing | Not set · 240 s | **V** | As above |
| Academy ㉑ vans | Mrs. Ingram, the T&L Academy | the 2 vans in the fleet shed's bays; outdoor | Detail · 11 | Car wash kit | Existing | Not set · to measure | **V + C** | They need `Vehicle`: T&L adds it (one line in Academy.luau's `van()` and a Studio set) at the fleet's release. The box trucks and rigs already carry it |
| Academy ㉑ box trucks | Mrs. Ingram, the T&L Academy | the 2 box trucks | Detail · 11 | Car wash kit | Existing | Not set · to measure | **V + C** | As vans, plus a reach check on the tops |
| Academy ㉑ day cabs | Mrs. Ingram, the T&L Academy | the 2 day cabs with pups | Detail · 11 | Car wash kit | Existing | Not set · to measure | **V + C** | As box trucks |

### Level 11, only if Julie says yes to A4: the Enterprise Center (6): a building manager (not named)

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| Enterprise ① | Building manager, Westbridge Enterprise Center | atrium (x −24..24, z −1290..−1248), vestibule, lift lobby, y 0.8; indoor | Sweep · 11 | Broom | Existing | Not set · 120 s (~166) | **Prop. (A4)** | The Center stays Planned through January 8. Keep out the welcome desk, lounges and plants |
| Enterprise ②+③ | Building manager, Westbridge Enterprise Center | the two carpeted wings, x −54..−24 and 24..54; indoor | Sweep · 11 | Broom | Existing | Not set · 120 s (~166) | **Prop. (A4)** | Keep out the desks, counters, booths and staff stations |
| Enterprise ④ | Building manager, Westbridge Enterprise Center | forecourt, west half, x −60..−2.5, z −1240..−1215; outdoor | Leaves · 11 | Blower | Existing | Not set · 180 s (~202) | **Prop. (A4)** | Beside the kerb ramp and the drop-off bays; no vehicle drives there today |
| Enterprise ⑤ | Building manager, Westbridge Enterprise Center | a side walk, x −72..−55 or 55..72, z −1314..−1240; outdoor | Wash · 11 | Pressure washer | Existing | Not set · ~300 s (trimmed) | **Prop. (A4)** | North Avenue's sidewalk at the end |
| Enterprise ⑥ | Building manager, Westbridge Enterprise Center | forecourt, x −60..60, z −1240..−1215; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 150 s (~34) | **Prop. (A4)** | Beside the drop-off bays |
| Enterprise ⑦ | Building manager, Westbridge Enterprise Center | both side walks and the back walks; outdoor | Cleanup · 11 | Trash bag | Existing | Not set · 150 s (~34) | **Prop. (A4)** | The back doors |

### Level 12: built and playable (15)

The 8 deliveries are on foot or by bike. Each is one Standard package (`Config/Jobs`: "one
Standard package from a counter to another counter"). The four rounds take three packages on a
cargo bike, to business counters. Event setup, tear-down and serving are worked by hand on the
Commons event lawn. Mrs. Chen, Ms. Vasquez, Ms. Parker and Ms. Moretti call only from Level 12.
The six added on 2026-12-22 show pay · main skill XP (time; XP).

| ID | Customer, business | Work location | Mechanic · level | Equip. | Existing / new | Pay · XP | Status | Dependencies, safety |
|---|---|---|---|---|---|---|---|---|
| `MarketRestock` | Mr. Ortiz, Westbridge Produce | Westbridge Produce's counter → Maple Market's counter | Delivery · 12 | Box | Existing | $315 · 125 (150 s) | Playable at 12 · end to end: Studio (v91, before the reconciliation); none since | — |
| `DryGoodsRun` | Mrs. Becker, Harvest Foods | Harvest Foods' counter → Maple Market | Delivery · 12 | Box | Existing | $315 · 125 (150 s) | Playable at 12 · no end-to-end run recorded | — |
| `KitchenSupply` | Mrs. Becker, Harvest Foods | Harvest Foods' counter → The Copper Spoon, next door | Delivery · 12 | Box | Existing | $190 · 75 (90 s) | Playable at 12 · no end-to-end run recorded | — |
| `CateringDrop` | Ms. Moretti, The Copper Spoon | The Copper Spoon's kitchen → Town Hall or the bandstand | Delivery · 12 | Box | Existing | $315 · 125 (150 s) | Playable at 12 · end to end: Studio (slot 7, at Level 12) | — |
| `HartwellRestock` | Mr. Sawyer, Sawyer Lumber | Sawyer Lumber's checkout → Hartwell Hardware | Delivery · 12 | Box | Existing | $315 · 125 (150 s) | Playable at 12 · no end-to-end run recorded | — |
| `GarmentCollection` | Mrs. Chen, Star Laundry | Threads' counter (Maplewood) → Star Laundry | Delivery · 12 | Bag | Existing | $315 · 125 (150 s) | Playable at 12 · no end-to-end run recorded | — |
| `LinenDelivery` | Ms. Vasquez, Brightwater Linen | Brightwater Linen's counter → the Community Center (or Town Hall) | Delivery · 12 | Bag | Existing | $315 · 125 (150 s) | Playable at 12 · no end-to-end run recorded | — |
| `ShopParcels` | Mr. Hayes, Junction Freight & Parcel | Junction Freight's pickup window → Spoke & Pedal | Delivery · 12 | Box | Existing | $315 · 125 (150 s) | Playable at 12 · no end-to-end run recorded | — |
| `EventSetup` | Ms. Parker, Lakeside Event Rentals | chairs and tables set out on marks on the Commons event lawn (chairs x 97..123, z −612..−599; tables at z −594); outdoor | Setup · 12 | Hands | Existing (its own Setup steps) | $500 · 200 (240 s) | Playable at 12 · end to end: Studio (v91, before the reconciliation); none since | During an event, its layout holds the 2 event-lawn mowing sections and the gravel ring |
| `ProduceRound` | Mr. Ortiz, Westbridge Produce | Westbridge Produce's counter → The Copper Spoon's receiving door, Maple Market's counter and the Community Center's lobby, in the best order | Delivery route · 12 | Box, 3 on a cargo bike | Existing (a route; drops at business counters) | $155 · 65 (75 s; 140 XP) | Playable at 12 · measured end to end in Studio, 77.0 s (2026-12-22); QA's check to come | Needs a basket or panniers |
| `ParcelRound` | Mr. Hayes, Junction Freight & Parcel | Junction's pickup window → Spoke & Pedal's, Threads' and Hartwell Hardware's counters | Delivery route · 12 | Box, 3 on a cargo bike | Existing (as above) | $155 · 65 (75 s; 140 XP) | Playable at 12 · measured end to end in Studio, 68.3 s; QA's check to come | As above |
| `LinenRound` | Ms. Vasquez, Brightwater Linen | Brightwater Linen's counter → The Copper Spoon's receiving door, Town Hall's reception and the Community Center's lobby | Delivery route · 12 | Bag, 3 on a cargo bike | Existing (as above) | $155 · 65 (75 s; 140 XP) | Playable at 12 · measured end to end in Studio, 69.4 s; QA's check to come | As above |
| `CollectionRoute` | Mrs. Chen, Star Laundry | Threads' garments, the Community Center's towels and Brightwater's linen → Star Laundry's counter | Delivery route · 12 (three pickups, one drop) | Bag, 3 on a cargo bike | Existing (the route's several pickups) | $155 · 65 (75 s; 140 XP) | Playable at 12 · measured end to end in Studio, 69.3 s; QA's check to come | As above |
| `EventTearDown` | Ms. Parker, Lakeside Event Rentals | Event Setup's 40 chairs, then its 5 tables, folded and stacked on the Commons event lawn; outdoor | Stack · 12 | Hands | Existing (Event Setup's marks and pace) | $220 · 90 (105 s; 165 XP) | Playable at 12 · measured in Studio, 100.0 s; QA's check to come | Holds the event lawn: one of setup, tear-down and serving at a time |
| `EventServing` | Ms. Moretti, The Copper Spoon | the trays from The Copper Spoon's kitchen door to the event's serving table, then 20 plates set on the 5 cocktail tables and cleared; outdoor | Route stop, Setup, Stack · 12 | Box, Hands | Existing | $190 · 75 (90 s; 150 XP) | Playable at 12 · measured in Studio, 85.1 s (a 32 s ride, then the plates); QA's check to come | Holds the event lawn; its chairs and tables are out while it's on |

---

## 4. Not counted at either level

### Proposals (5)

The produce, parcel and linen rounds, the event tear-down, serving at an event and Star Laundry's
route of small collections were built on 2026-12-22. They're in Level 12's built table (section 3).

| Proposal | Customer (as written) | Source | Level | Mechanic | Pay · XP | Status, dependencies |
|---|---|---|---|---|---|---|
| Car-trunk orders | Westbridge Produce | the 12.3 plan, site 5 | 12 (approved 2026-12-21) | needs a car | Not set | Needs cars players can buy (`Config/Economy` lists a compact car opening at 12, Proposed). Held until Julie answers Executive Development's A-or-B question |
| Cold-room sort (stack incoming crates by type) | Westbridge Produce | the 12.3 plan; record §3 | none (was 11) | **new:** a sorting task (about 1–2 days) | Not set (the old $375 is superseded) | Deferred |
| Parcel sort (parcels into the right zone lanes) | Junction Freight & Parcel | as above | none (was 11) | **new:** the same sorting task | Not set | Deferred |
| Fold and sort (towels and linens at the tables) | Star Laundry | as above | none (was 11) | **new:** the machine cycles, a bigger design | Not set | Deferred, for its own approval |
| Yard tidy (stack lumber in the shed's yard racks) | Sawyer Lumber | as above | none (was 11) | like event setup | Not set | Deferred; no area set |

### The reserve (not jobs today)

- **Too small alone, or not measured:**
  - Economy Motors' prep garage sweep (2 bays): left out of the 151 with no note, so held here
    until it's measured;
  - Produce's front hall;
  - Harvest Foods' front of house;
  - the Copper Spoon's front of house;
  - Sawyer's timber shed and its lawn;
  - Junction's south hub and courier lane;
  - Star Laundry's office;
  - Lakeside's showroom;
  - Town Hall's records room and its forecourt cleanup (about 69 s);
  - the bandstand and pavilion sweeps;
  - the Enterprise Center's circle walk;
  - the academy's south frontage walk, if it measures under 70 s.
- **The academy:**
  - the restrooms, if house cleaning's targets fit;
  - the north windows, until the Linear Park is built;
  - the glazed corner and the warehouse's high windows, which are over the 12-stud limit.
- **Not with today's vehicles:**
  - Harvest Foods' truck;
  - Commercial Motors' display-row wash;
  - Collision's handover wash and Auto Service's ready line;
  - the Spa's interior detail;
  - the Travel Center's restrooms.
- **Over the 12-stud window limit:** Town Hall, Sawyer's south windows, and the Copper Spoon's kitchen.
  - **But Town Hall has 3 south panes in reach** (54 spots, World's check). That would make a
    short job for Mrs. Bennett: a candidate for Julie, not counted.
- **No window glass in reach:** Premier's showroom (Premier MR①).
  - The job would find only the vehicle door's glass and a key cabinet's.
  - Executive Development marked those `NotWindow` (version 91).
- **Candidates, not counted:**
  - the Spa's 13 panes (171 spots), which no list has yet;
  - the Spa's reception sweep, once `Config/Floors` has a height per area;
  - the lawn between the Spa and Commercial Motors (about 590);
  - Junction ⑥, the courier lane's cleanup (V if it's ever promoted).
- **Later levels:** Motor Row's trades (fuel, sales, repairs, towing, training) and forklift, van or
  truck work are Level 13 and up. That includes checklist Q-F's forklift and pallet jack work.
- **Level 13 and 14 details: cars from a second place (Julie's answer, roadmap dd8e71b and 8d27bf1).**
  - The sizes stand: 4 cars at Level 13 and 5 at Level 14 (`Config/Detailing`).
  - Precision Auto Spa and Westbridge Collision have only 3 cars a detail on their own lots, and
    Commercial Motors has 4 (QA, SECTION9_AUDIT section 12). So a bigger detail takes its other cars
    from a second place. Her words: "it could be 2 here and 3 there", and "it could be the auto spas
    job they were hired by the companies".
  - Build this when Level 13 opens (MAX_LEVEL is 12 today). The second place needs cars with room,
    the job panel's car count across both places, and the trail from the first place to the second.

---

## 5. What's still open

**Answered while this was written** (no longer open):
- **The window checks:**
  - World's pane list holds on 16 of 17 buildings. Lakeside has 9 panes, not 10.
  - Premier has no glass in reach.
  - The academy's front glass is T&L's to check.
- **Marker heights:** done. Each area that needs one has its own `y`, which the jobs accept since
  e5ddc1c.
- **The leaves under the trees:** Commons ⑰ passes. The trail's ⑤ is re-run at y 0.3.
- **The dock aprons' halves:** T&L's list, under the Commerce Park tables.
- **Lakeside ⑪** is V as well as C.
- **Motor Row's Wave A areas:** Executive Development, c4a7960. #20 and #24 are held.
- **The academy's third reserve item:** the glazed corner with the high windows.
- **Detailing targets:** `JobService.workCar` takes any model carrying `Vehicle` within 12 studs, as
  the 151 says. The older "Sedan and SUV only" lines are out of date.
- **Junction's WarehouseSweep route:** fixed by the staff entrance (slot 8).

**For Julie** (through Executive Development):
1. Pay and XP for each job, starting with checkpoint 1's 8 once they're timed. They come as one
   short list.
2. **A1:** the four Level 12 customers at Level 11, with 20 confirmed jobs and 15 V.
3. **A4:** the Enterprise Center's 6.
4. **Sawyer's contractor counter**, for Wave A #10: shorten it, or split #10 into two sweeps.
5. **The vehicle rule's long-pause rule.**
6. **Whether to hold five Motor Row apron and drive washes** under the vehicle rule.
7. **Level 12 is thin:** 9 jobs. Do any of the 7 ideas go ahead?
8. **Mrs. Bennett's introduction** read "speaks highly of your a document run". **Fixed** (her
   decision 7; section 8 below).
9. **The candidates:** Town Hall's 3 reachable panes and the Spa's 13 panes. Should either be a job?

**For World:**
1. The trail's leaves under the willows, re-run at y 0.3 (Trail ⑤).
2. Economy Motors' cars: 15 in Studio against the 13 on show in the audit. Which 13 are the
   detailing jobs?
3. Where the halves and sections split: Star Laundry ⑤, the Commons ⑨ and ⑩, and the academy ⑳.

**For T&L:**
1. `rides()` into Studio, before or with VehicleSafetyService.
2. The academy's front glass pane check (⑧), and the reach checks on the fleet's tops (㉑).
3. The zones for the Travel Center's held jobs (#20, #24), and for the five Motor Row washes if
   Julie holds them.

**For QA:**
1. Checkpoint 1 (31006c7), by QA's plan: after Gameplay's timing turn and before the pay list.
2. The call simulator on each checkpoint's commit. R3 (every built Westbridge job in 9 of 10
   fifty-call sessions) was set when Westbridge had 8 jobs: if it fails only for the count, QA
   proposes a new figure to Executive Development.
3. The documents run's way in (Gameplay's answer to QA): the entrance step is for floor sites
   only. The drop, Town Hall's reception (−142.5, 2.6, −478.15), is 7.7 studs behind the front
   door, on its centre line, so the guide's line points through the door. QA checks it in play;
   if it fails, deliveries with an indoor drop get the entrance step too (the guide only).

**For Gameplay:**
1. Academy ⑩+⑪+⑫ and the Spa's reception need a height per area in `Config/Floors`.
2. Measure against the 70-second rule:
   - Produce ② and Harvest ②, once their dock lanes are kept out;
   - the Spa's #26 and #27;
   - the Travel Center's #21;
   - Auto Service's windows.
3. The roadmap's Level 11 list includes dog walking, house cleaning, fence painting and gardening.
   No Westbridge job uses them. They're Maplewood's, in the six-level call window.
4. The portraits: the 2026-12-20 briefing lists the seven new customers' files as "not yet in the
   register or uploaded", but the register (48b61fd) says they're uploaded. Executive Development
   to check.

---

## 6. Wave A's checkpoints

| Checkpoint | Jobs | Where it stands |
|---|---|---|
| **1** | #1, 3, 5, 7, 11, 16, 17, 18 (8): Mr. Ortiz's racked aisles and forecourt wash; Mrs. Becker's pick aisles and side strip; Mr. Sawyer's, Mr. Hayes's and Mrs. Bennett's forecourt leaves; Mrs. Bennett's lobby and hall | On main (40eaec1) and in Grind Line Test (slot 12h), with the groundwork: each job its own area and lock. Measured in slot 12h; 355 tests pass. Next: QA's 12j, then priced by the framework (section 7) once Julie approves it |
| **2** | #2, 4, 6, 8, 9, 12, 13, 14, 15, 19 (10), and Mr. Ortiz's windows and Junction's south windows (2) | Not built. #2 and #6 are measured first, then merged or held |
| **3** | #21, 22, 23 A, 23 B, 25 A, 25 B, 26, 27 (8), and the Travel Center's store windows (1) | Not built. Areas: c4a7960. The two `WorkEntrance` tags go into the place first |
| **Waiting** | #10 (Julie: the counter); #20 A and B, #24 A and B (the vehicle rule) | — |

---

## 7. The pay and XP framework (the report's item 7)

**Proposed, for Julie's one approval:** [PAY_XP_FRAMEWORK.md](PAY_XP_FRAMEWORK.md), with its
tool, `tools/pay-xp/framework`.
- **Pay** stays $125 a measured minute. The 17 playable jobs keep their pay.
- **XP** becomes 70 a minute of the job, counting 25 s for its call and handover, plus 10% for
  each factor (steps, gear, a qualification).
- **The check:** every Westbridge job beats the best Maplewood job a Level 11 player is offered
  (home cleaning, 61 XP a minute all in) by at least 10%. Today's 50 a minute doesn't, and doesn't
  even beat Maplewood's average.
- **Her one decision:** Level 11 to 12 takes about 46 minutes of play instead of about 69. If it
  should last as long as today, raise 11 → 12, rather than give Westbridge less XP than Maplewood.
- **Decision 4's partial XP:** the recommendation is in the framework's rule 7. A returned job
  gives no XP until she decides.

---

## 8. Customer wording (Julie's decisions 1 and 7)

**Built on branch `gameplay/wording`** (384542a, 86943c4), with 368 tests passing. It goes into
Grind Line Test at Gameplay's next Studio turn.

**Decision 7 and her standing grammar rule:**
- Mrs. Bennett's introduction is fixed.
- So is every other line that broke with some job's words. `{work}` and `{last}` are filled with
  each job's words. "Your a document run", and "was" or "looks" after plural words ("the papers
  was handled"), read wrongly.
- Personality and story are unchanged.
- A new test checks every customer's lines with every one of their jobs.

| Customer | Before | After |
|---|---|---|
| Mrs. Bennett | Mr. Collins speaks highly of your {work}. | Mr. Collins speaks highly of your work. |
| Mrs. Bennett | {last} was handled beautifully. | You handled {last} beautifully. |
| Ms. Harper | I'm told your {work} is excellent. | I'm told you're excellent at {work}. |
| Ms. Harper | {last} was just right. | You got {last} just right. |
| Ms. Rivera | {last} still looks lovely. | {last} came out lovely. |
| Ms. Kim | {last} still looks great. | You did great with {last}. |
| Mr. Cooper | {last} still looks great. | You did great with {last}. |
| Mr. Ortiz | {last} was right on time. | You were right on time with {last}. |
| Mrs. Becker | {last} was well done. | You did a fine job on {last}. |
| Mrs. Chen | {last} was handled with care. | You handled {last} with care. |
| Mr. Hayes | {last} was on the minute. | You were on the minute with {last}. |

**Decision 1, the four customers at Level 11:** the new words fit both their Level 11 upkeep
and their Level 12 deliveries, so nothing changes again when they move. Who refers whom is
unchanged, and so is each one's personality.

| Customer | Before | After |
|---|---|---|
| Mrs. Chen (Ms. Harper's referral) | Mrs. Chen needs someone to collect it from the shop. | Mrs. Chen could use a reliable hand at the plant. |
| Ms. Parker (Mr. Collins's referral) | Ms. Parker at Lakeside Event Rentals needs help setting up. | Ms. Parker at Lakeside Event Rentals could use a hand getting ready. |
| Ms. Vasquez (Mrs. Chen's referral) | Ms. Vasquez needs deliveries done. | Ms. Vasquez could use a hand there. |
| Ms. Moretti (Ms. Parker's referral) | Ms. Moretti needs trays carried. | Ms. Moretti could use a hand in the kitchen. |
| Ms. Moretti | After {last}, I wouldn't trust anyone else with my trays. | After {last}, you're the only one I trust around my kitchen. |
| Ms. Moretti | My favourite courier! | My favourite pair of hands! |
| Mrs. Chen | I know my garments are safe with you. | I know the plant is in good hands with you. |
| Mrs. Chen | Another collection, if you have time. | Another job for you, if you have time. |
| Ms. Parker | Ms. Parker here, with another event! | Ms. Parker here, with another idea! |

- **Their move to Level 11 (`levelRequired` 11) comes with their first maintenance job.** Until
  then they have only Level 12 work, and an introduction at 11 would lead to no call.
- Ms. Vasquez's lines needed no change.


## 9. Level 11's bicycle deliveries (Julie's directive, section 3)

**Built on disk, all pending** (branch `gameplay/bike-deliveries`, f5b3670; not on main or in
Studio yet). Nothing rings until each route is measured in Studio and priced by the framework
(section 7) once Julie approves it.

- **The mechanic:** the existing single delivery (one Drop step, like Mr. Wilson's and today's
  Westbridge deliveries). Nothing new to build or learn.
- **The size:** one Standard package each, carried as a box, a bag, a lunch bag or a document box.
  No cargo or item is needed. T&L's limit is one Standard package a stop and at most 4 units on a
  bike.
- **The places:** World's spots (expansion section A). T&L checked every ride against the vehicle
  zones: all clear, nothing in the place moves.
- **Customers:** the business that sends it.
  - Ms. Moretti, Mrs. Chen and Ms. Vasquez stay at Level 12 until their deliveries are approved.
    Until then they have no Level 11 work that rings, and an introduction would lead to no call.
- **Also done:** ShopParcels and Junction's Directions move to the parcel counter's COLLECT
  station (T&L: the old pickup window is inside the courier lane's vehicle zone).

| # | Job | Customer | Pickup → destination | Carried as | Estimate · price by the framework |
|---|---|---|---|---|---|
| 1 | `ProduceOrder`, Fresh Produce Order | Mr. Ortiz | Westbridge Produce → Maple Market | Box | 150 s · $315 · 205 |
| 2 | `KitchenIngredients` | Mrs. Becker | Harvest Foods → The Copper Spoon's lobby desk | Box | 45 s · $95 · 80 |
| 3 | `LunchAutoService`, Staff Lunch | Ms. Moretti | The Copper Spoon → Westbridge Auto Service | Lunch bag | 75 s · $155 · 115 |
| 4 | `LunchTownHall`, Staff Lunch | Ms. Moretti | The Copper Spoon → Town Hall | Lunch bag | 60 s · $125 · 100 |
| 5 | `UniformsPremier`, Staff Uniforms | Mrs. Chen | Star Laundry → Premier Automotive | Bag | 60 s · $125 · 100 |
| 6 | `ApronsCopperSpoon`, Clean Aprons | Mrs. Chen | Star Laundry → The Copper Spoon | Bag | 60 s · $125 · 100 |
| 7 | `TowelOrder` | Ms. Vasquez | Brightwater Linen → the Travel Center | Bag | 75 s · $155 · 115 |
| 8 | `HardwareAutoService`, Hardware Order | Mr. Sawyer | Sawyer Lumber → Westbridge Auto Service | Box | 75 s · $155 · 115 |
| 9 | `AcademySupplies`, Maintenance Supplies | Mr. Sawyer | Sawyer Lumber → the T&L Academy | Box | 45 s · $95 · 80 |
| 10 | `ParcelEconomy` | Mr. Hayes | Junction Freight → Economy Motors | Box | 75 s · $155 · 115 |
| 11 | `ParcelPremier` | Mr. Hayes | Junction Freight → Premier Automotive | Box | 75 s · $155 · 115 |
| 12 | `OfficeParcel` | Mr. Hayes | Junction Freight → Town Hall | Box | 60 s · $125 · 100 |
| 13 | `EventSupplies` | Mr. Hayes | Junction Freight → Lakeside Event Rentals | Box | 45 s · $95 · 80 |
| 14 | `AcademyDocuments` | Mrs. Bennett | Town Hall → the T&L Academy | Document box | 75 s · $155 · 115 |
| 15 | `CommunityNotices` | Mrs. Bennett | Town Hall → the Community Center | Document box | 120 s · $250 · 170 |

The estimates come from the distances: the ride at the bicycle's 26 studs a second, plus the walk
at each counter. **They are not measurements.** Gameplay measures each route in Studio the way
the game times a delivery (pathfinding) at its next Play turn, then prices it.

**For Julie, once they're measured:**
1. **Short rides.** Westbridge's businesses are close together, so by bike three of these come to
   about 45 s: Harvest Foods → The Copper Spoon, Sawyer → the academy, and Junction → Lakeside.
   The framework's floor is 70 s. Gameplay will give her the measured times and the options.
2. **Two of her 15 are on the same routes as Level 12 jobs:** Produce → Maple Market is
   `MarketRestock`, and Harvest Foods → The Copper Spoon is `KitchenSupply`. Nothing live has
   changed. Gameplay's recommendation is to replace those two Level 12 jobs with her Level 12
   rounds (section 4's produce round and kitchen supply round), so no route is offered at two
   levels.
3. **What the calls do with all 15** (QA's simulator, with the 15 switched on and the three
   customers at Level 11, as they would be once approved):
   - Westbridge keeps its 70% of Level 11 calls.
   - Deliveries go from 11.8% to 25.5% of Level 11 calls, under her 30% cap. Level 12 is
     unchanged at 24.5%.
   - Each new delivery rings about 9–18 times in 1,000 calls.
   - Preferred Work Logistics gets Westbridge work: 70% of its calls instead of 42.5%.
   - No job or customer repeats more than before.
   - **QA's checks are sized for today's 19 jobs and 8 customers**, so four of them can't hold with
     34 and 11:
     - a 50-call session can't ring all 34 jobs (R3);
     - every customer is met by 38 minutes, not 35 (R9);
     - every customer in 9 of 10 fifty-call sessions (R12);
     - 20 calls per 1,000 for every job (R1).

     Gameplay has asked QA for figures that fit the larger inventory, for Julie to approve.
