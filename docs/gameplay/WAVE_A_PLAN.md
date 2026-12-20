# Westbridge Wave A and the groundwork: the build plan (Gameplay, 2026-12-20)

**Approved by Julie** (2026-12-19, late, "approve all", L4): start the groundwork and Wave A with
World. Wave A is 27 assignments at today's 7 businesses, with no new customers. **Each job's pay
and XP go to her as one list once timed.**

**State (2026-12-20):**
- **Checkpoint 1 is built** on `gameplay/wave-a-cp1` (31006c7): the groundwork for floors, leaves
  and washes, and 8 jobs (#1, 3, 5, 7, 11, 16, 17 and 18). 355 tests pass.
  - All 8 are `pending`: no call offers them until Julie approves their pay and XP.
  - It isn't in Studio yet. Next: the timing turn, then QA.
- **The checkpoints** and every job's status are in
  [LEVEL_11_12_JOB_INVENTORY.md](LEVEL_11_12_JOB_INVENTORY.md) §6.

**Sources:**
- the assignments: [WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](WESTBRIDGE_LEVEL11_ASSIGNMENTS.md)
  sections 2, 4 and 5;
- the areas, keep-outs and conflicts: World's audit,
  [../world/LEVEL_11_WORK_AREAS.md](../world/LEVEL_11_WORK_AREAS.md), by its row numbers.

## 1. The groundwork (Gameplay's code, once, before any Wave A job)

Today an address has one floor (`Config/Floors.PLACES`) and one leaf place (`Config/Leaves.PLACES`).
Washing reuses the leaf place (`JobService.addWashSites`), and an address has one lock: every site
there shares `reservedBy[site.property]`, the customer's address. So a second job at the same
business has nowhere of its own to be, and couldn't run beside the first.

1. **An assignment's own area.**
   - **The config:** a by-job table beside each place table:
     - `Floors.BY_JOB[jobId]`, in the floor shape;
     - `Leaves.BY_JOB[jobId]`, with the leaf area's optional `y` (World's Studio check 3);
     - washing's own areas, `Leaves.WASH_BY_JOB[jobId]`, so washing stops borrowing the leaf place;
     - the lot cleanups' and the lawns' own areas, in the same way, in the configs they use today.
   - **The site builders** (`addFloorSites`, `addLeafSites`, `addWashSites` and the others) read
     the job's own area first, then today's place for the address. **Every job playable today
     keeps exactly its area.**
2. **Locks by ground, not by address.**
   - **Each site gets a `lock`.** Today's jobs keep the address, so nothing they do changes.
   - **A Wave A job locks its own area,** so players can work one property side by side.
   - **Jobs on the same ground share one lock,** named in one table, so they still wait for each
     other:
     - Mr. Ortiz's forecourt wash with his FrontageLeaves;
     - Sawyer's two car park washes with the car park cleanup.
   - `JobService.isFree` and `reserve` read `site.lock or site.property`. Everything else keeps
     reading `site.property` as today.
3. **Where the job is:** each call carries its area's name for the call card and the pin (for
   example "Westbridge Produce · the racked half"). The field name is agreed with Department 12
   against its Level 11–30 data contract, which already takes the customer's `district`.
4. **The call lines:** each assignment's call names its area, in the existing style.
5. **Tests:**
   - every site playable today is built exactly as now (same areas, same lock);
   - (built) none of today's jobs has an area of its own, so each keeps its address's place;
   - every Wave A job has its own area;
   - no two areas overlap unless they're in the same-ground table;
   - same-ground jobs never run at once;
   - the L1 call rules give each new job family its share.

## 2. Wave A: the 27 firm assignments

- **Times** are provisional, to the nearest 15 s. Every one is measured in Studio with a character
  before any pay goes to Julie.
- **Targets** come from World's areas by the job's own rules.
- **"Indoor"** marks a sweep that needs a `WorkEntrance`-tagged doorway for L6's entrance step.
  Without the tag the guide still works, but goes straight to the floor.
- Each job is a Jobs entry of its own, with `like` set to its mechanic, so it has its own pay, XP
  and time. Customers are today's.

| # | Customer | Property | Assignment (World's row) | Targets | Time | Notes |
|---|---|---|---|---|---|---|
| 1 | Mr. Ortiz | Westbridge Produce | ① warehouse sweep A, the racked half | ~136 | 105 s | indoor |
| 2 | Mr. Ortiz | Westbridge Produce | ② warehouse sweep B, cross aisle and staging | ~104 | 75 s | indoor; the dock lanes kept clear |
| 3 | Mr. Ortiz | Westbridge Produce | ⑤ forecourt wash | ~216 | 300 s | same ground as his FrontageLeaves |
| 4 | Mr. Ortiz | Westbridge Produce | ⑦ west lot cleanup (the stalls, never the Loop) | ~21 | 90 s | |
| 5 | Mrs. Becker | Harvest Foods | ① warehouse sweep A, the pick aisles | ~97 | 75 s | indoor |
| 6 | Mrs. Becker | Harvest Foods | ② warehouse sweep B | ~117 | 90 s | indoor |
| 7 | Mrs. Becker | Harvest Foods | ④ south strip leaves | ~140 | 120 s | its own `y` 0.8 |
| 8 | Mrs. Becker | Harvest Foods | ⑤ back service strip wash | ~124 | 165 s | |
| 9 | Mrs. Becker | Harvest Foods | ⑦ west lot cleanup | ~18 | 75 s | |
| 10 | Mr. Sawyer | Sawyer Lumber | ①+② warehouse and store sweep | ~118 | 90 s | indoor |
| 11 | Mr. Sawyer | Sawyer Lumber | ④ forecourt leaves | ~202 | 180 s | |
| 12 | Mr. Sawyer | Sawyer Lumber | ⑤ car park wash, north half (z −844..−823) | ~167 | 225 s | same ground as 13 and 14 |
| 13 | Mr. Sawyer | Sawyer Lumber | ⑤ car park wash, south half (z −823..−802) | ~167 | 225 s | same ground as 12 and 14 |
| 14 | Mr. Sawyer | Sawyer Lumber | ⑧ car park cleanup | ~21 | 90 s | same ground as 12 and 13 |
| 15 | Mr. Sawyer | Sawyer Lumber | ⑨ yard and staff lot cleanup | ~21 | 90 s | |
| 16 | Mr. Hayes | Junction Freight & Parcel | ③ forecourt leaves | ~83 | 75 s | clear of the staff entrance's walkway (World); only the open door leaf, which doesn't collide, lies in the area |
| 17 | Mrs. Bennett | Town Hall | ①+② lobby and municipal hall sweep, at y 2.6 | ~139 | 105 s | indoor |
| 18 | Mrs. Bennett | Town Hall | ④ forecourt leaves | ~189 | 165 s | its own `y` 0.8, the portico kept out |
| 19 | Mrs. Bennett | Town Hall | ⑤ portico deck and ramp wash | ~68 | 90 s | apart from 18 |
| 20 | Mr. Dawson | Westbridge Travel Center | the diesel lanes' wash | by count | by count | the largest; split if over 5 minutes |
| 21 | Mr. Dawson | Westbridge Travel Center | the store's sweep | by count | by count | indoor |
| 22 | Mr. Dawson | Westbridge Travel Center | mowing the lot-line and curve lawns | by count | by count | |
| 23 | Mr. Dawson | Westbridge Travel Center | leaves and needles | by count | by count | |
| 24 | Mr. Dawson | Westbridge Travel Center | the truck-parking cleanup | by count | by count | |
| 25 | Mr. Delgado | Precision Auto Spa | the pay lanes and vacuum bays' wash | by count | by count | the pay-lane queue kept clear |
| 26 | Mr. Delgado | Precision Auto Spa | the detailing building's sweep | by count | by count | indoor |
| 27 | Mr. Delgado | Precision Auto Spa | leaves | by count | by count | |

Commerce Park and Town Hall have 19 of these, and World's audit gives every area. Motor Row has 8.
Its audit (Executive Development's) gives sizes, not areas or targets, so those 8 need their areas
and a Studio count.

**The C items:**
- Mr. Ortiz's windows (④) and Junction's south-face windows (②, 6 panes, about 82 spots; the east
  face waits for the courier lane's release) needed the window-side fix. It's in Studio (e5ddc1c),
  and Westbridge matched World's counts. So both may join Wave A at the timing turn, once their
  spot count is read there.
- The Travel Center's store windows wait for the Studio count.
- Their pay and XP join the same list.

**As built in checkpoint 1 (31006c7):**
- **The areas:** `Floors.BY_JOB`, `Leaves.BY_JOB` and `Leaves.WASH_BY_JOB`, read through
  `Floors.placeFor`, `Leaves.placeFor` and `Leaves.washFor`. The leaf minimum and the guide's floor
  check read them too.
- **The locks:** a job with its own area doesn't get a separate `lock` field. Its site's `property`
  (what `reserve` and `isFree` lock) is its `ground` if it names one, or otherwise its own name
  (`{address} · {jobId}`).
  - Its `around` is the address, so the guide and the at-the-customer checks work as for floors.
  - Mr. Ortiz's wash names the ground "Westbridge Produce", which is FrontageLeaves's lock.
- **Where the job is:** the job's own work words name its area, for example "a sweep of the racked
  aisles". The call card and the pin already show them, so no new field is needed.
- **Pending jobs:** a `pending` field. `CallService.offersFor` skips them; RingJob (Studio only)
  still rings them, for timing.
- **Still to come, with checkpoint 2:** the lot cleanups' and the lawns' own areas, and Sawyer's
  shared car park ground.

## 3. World's answers (2026-12-20, commit 0ada81a)

**The entrance tags** are in the builders. They go into the place at World's next Studio turn,
before the timing turn.

| Site (the address, exactly as in Config/NPCs; Gameplay's Floors keys use the same strings) | Label | Pivot, facing out |
|---|---|---|
| Westbridge Produce | main entrance | (−546, 0.8, −468.5), +Z |
| Harvest Foods | main entrance | (−551.5, 0.8, −581), −X (the car park) |
| Sawyer Lumber | store entrance | (−504, 0.8, −810.5), +Z (the porch) |
| Westbridge Town Hall | front door | (−142.5, 2.6, −470.5), +Z (the portico) |

- **Produce and Harvest Foods use their main entrances:** their staff doors are built closed.
- **Town Hall's front door is a working door** (the game's prompt). While it's shut the planner
  can't route through it, so the guide shows its straight line until the player opens it. From
  just inside, both floors route fine.
- **Sawyer:** the planner at the guide's radius (1.75) can't pass the 4-stud doorway between the
  showroom and the warehouse (x −482, z −833.5..−829.5).
  - **The link was tried and taken back out** (World, slot 12b; a0ace1f). The contractor counter
    stands in front of the doorway, leaving about 1.6 behind it, so a player (2 wide) can't pass
    either.
  - So #10 waits for Julie's choice, through Executive Development: shorten the counter, or split
    #10 into two sweeps.
- **Sawyer's car park ⑤** splits at z −823, along the middle of the east–west aisle. The crossing
  at x −532..−528 falls in both halves.
- **The audit is current after slot 8:** no area, keep-out or height changed.

## 4. Who does what

| Step | Who | Needs |
|---|---|---|
| 1. The groundwork on disk, with tests | Gameplay | nothing: starting now |
| 2. The 19 Commerce Park and Town Hall jobs on disk (Jobs, NPCs, areas, call lines) | Gameplay | World's audit (in hand) |
| 3. `WorkEntrance` tags at the indoor sweeps: Produce's warehouse, Harvest Foods' warehouse, Sawyer's warehouse and store, Town Hall's lobby | World | the same as Junction's staff entrance: a model tagged `WorkEntrance`, with `Site` = the address, `Label`, and the pivot the doorway's middle at floor level, facing out |
| 4. The Travel Center's and the Spa's 8 areas (rectangles, heights, keep-outs), and the tags at their store and detailing building | Executive Development (Motor Row) | the builders on disk |
| 5. One Studio turn: sync, read each target count, time each job with a character | Gameplay | steps 1 to 4, and a slot |
| 6. **One list to Julie:** each job's measured time, and pay and XP at Level 11's approved rate (about $125 and 50 XP per estimated minute) | Gameplay, through Executive Development | step 5 |
| 7. Her approved figures into config; QA's checks; the save | Gameplay, QA, Executive Development | her approval |

**Julie's rules stand:**
- no travel allowance and no new-customer bonus: a job pays its own pay and the quality tip, and
  nothing else;
- nothing is offered before its pay and XP are approved;
- no job is over about 5 minutes; a bigger area is split into sections.
