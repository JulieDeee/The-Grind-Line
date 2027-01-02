# Level 16: the plan

*(Gameplay Development, 2026-12-31. The eight jobs are approved: seven by Julie on 2026-12-28, `JOB_LIST_BY_LEVEL.md`, all nine questions, and the bike lane on 2026-12-31, APPROVALS_2026-12-31 item 20. They're built on disk behind their own switch,
`Levels.LEVEL_16`, off, like Level 15's. Their first Studio turn was on 2027-01-01, by Executive Development's order; nothing opens without Julie's word.)*

**In short**
- **All eight are played and timed in Studio** (2027-01-01, on a phone view, switched on for the plays only). They're in Edit, switched off and not saved. Times, and what each job would pay by them: section 8.
- **Six of the eight were quicker than their approved pay stood for,** and Julie settled it on 2027-01-01: "level 16 pay by the time" (APPROVALS_2027-01-01, item 9). Their pay, XP, skill points and times are changed on main.
- **8,000 XP from Level 15 to 16** (Julie, 2027-01-01, item 8).
- **Nothing is missing on the map for Level 16.** The field and the dogs' five spots were looked at in Studio on 2026-12-31, and both are as planned.
- **One thing had to move, on paper only:** the wedding stood round a tree (section 2).
- **Julie's list is in section 4.** None of it stops the building.

## 1. The eight jobs

| Job | Who calls | Where | Pay | XP | On disk |
|---|---|---|---|---|---|
| **Classroom and Forecourt** | Mr. Collins | the Community Center's classroom, and the bricks before its front doors | $250 | 150 | written 2026-12-28 |
| **Wedding Setup** | Ms. Parker | the field beside the Community Center, its middle | $250 | 185 | written 2026-12-28, moved 2026-12-31 |
| **Party Linens** | Ms. Vasquez | from Brightwater Linen's counter to the event lawn on the Commons | $220 | 165 | written 2026-12-28 |
| **Trail Grounds** | Ms. Tran | Maple Creek Trail, west of the bridge | $375 | 265 | written 2026-12-28 |
| **The Green** | Mrs. Foster | the green at the end of Main Street | $405 | 230 | written 2026-12-28 |
| **The field beside the Community Center** | Mr. Collins | x 94 to 230, z −226 to −66, in three stops | $375 a stop, $1,125 in all | 215 a stop, 645 in all | written 2026-12-31 |
| **Dog Visits** | Mr. Ellis, Ms. Young, Mr. Langford | five homes on Willow Crescent and Linden Court | $220 | 165 | written 2026-12-31 |
| **Bike lane, Market Street** | Mrs. Bennett | the south bike lane, 140 studs east of the crossing at Bridge Square | $220 | 165 | written 2026-12-31 |

**What each needs from another department**

| Job | World | Interior Design | T&L | Department 12 | Residential |
|---|---|---|---|---|---|
| The five written ones | nothing | nothing | nothing | nothing | nothing |
| The field | nothing: its four trees stay | nothing | nothing | a look at the whole-property page with a fifth property on it | nothing |
| The bike lane | nothing | nothing | its yes to the closed lane (2026-12-31, on paper) | nothing | nothing |
| Dog Visits | nothing | nothing | nothing | a look at the bar with "2 of 5 dogs" and the four buttons on a phone | a yes to the five porches and front lawns (section 3) |

## 2. The field beside the Community Center

- **A whole property of its own** (Julie: "level 16 works"): one call from Mr. Collins, three stops in any order, with "Carry on later" between them. It takes turns with Level 15's four.
- **The stops are strips across the field:** north (z −226 to −172.7), middle (−172.7 to −119.3), south (−119.3 to −66). About 1,800 marks each.
- **The pay follows the time.** A stop took 180 seconds in Studio: **$375 and 215 XP**, $1,125 and 645 XP in all (Julie, 2027-01-01). The XP is held back, as all of Maplewood's.
- **Four trees stand on it,** at (140, −120), (140, −180), (170, −160) and (185, −90). They stay, and the mower goes round their trunks.
- **The wedding moves.** It was drawn at x 113 to 147, z −154 to −115, and the tree at (140, −120) stood among its tables: a chair 1.4 from the trunk. It now stands in the clearing between three of the trees,
  x 123 to 157, z −167 to −133, at least 12 from every trunk. The same pieces in the same order. It's all inside the middle stop, so while a wedding is set up only that stop waits.
- **Seen in Studio, 2026-12-31:** flat grass from the Community Center's wall to past x 230, and up to 2 from the shops' backs on the south side. The four trunks are exactly where the plan has them,
  nothing else stands on it, and the wedding is clear of every tree's branches.

## 3. Dog Visits

**One job, five visits, in any order.** At each home, on the player's own screen only:
1. **The dog waits on the porch,** tail wagging. One tap lets it out onto the grass, where it sniffs about for some six seconds. Nothing messy is ever shown.
2. **Fill the food bowl, then the water bowl.** One tap each, while the dog is out.
3. **It comes back, and wants to play.** One tap throws a ball across the front lawn, and the dog brings it back. Then once more ("Throw it again").

The dog then settles by its bowl, the marker goes, and the bar says "2 of 5 dogs". No door opens. The player may ride between the homes, and gets off to press a button.

| Home | Dog | Owner |
|---|---|---|
| 1 Willow Crescent | Pearl, cream retriever | Mrs. Chen |
| 2 Willow Crescent | Rusty, red retriever | Ms. Vasquez |
| 3 Willow Crescent | Maggie, golden retriever | Mrs. Bennett |
| 7 Linden Court | Duke, black Labrador | Mr. Ellis |
| Linden Court Apartments, block A | Skip, border collie | Ms. Young |

- **The townhomes' front gardens are railed off,** so Duke waits outside the gate and plays on the long lawn across the walk. Skip waits beside block A's entrance and plays on the courtyard's lawn.
- **The two bowls** are the pair made on 2026-12-27, hidden in the place since. Julie sees them in pictures first. On a yes, copies go into `ReplicatedStorage.DogBowls` as `FoodBowl` and `WaterBowl`
  at the Studio turn; until then the job draws two plain bowls. **The ball** is a plain round part, nothing to upload.
- **Residential's yes to the five places (2026-12-31),** with two changes, both in: Duke runs straight along the long lawn (z -969.5, from x -433 to -447), and Skip waits at x -337.6,
  off the ramp's line.
- **Seen in Studio, 2026-12-31:** all five spots are free. Three small things were moved on paper: the bowls clear of the front doors' trim, the ball clear of the maple at 3 Willow Crescent, and Duke's lawn
  between the street lamp and the bench.
- **A medal stays right:** a job that two of the "Known Around Westbridge" customers call about counts for neither, so one visit never counts as helping both Mr. Ellis and Ms. Young. In Studio that
  change goes into Studio's own copy of `AchievementLogic`, never main's, until home buying's turn.
- **Two players at once** is fine: each sees their own dogs. A dog out on a walk with somebody else is no problem either.
- **To see on a phone:** the three dogs in view together on Willow Crescent.

## 3b. The bike lane on Market Street

- **Two steps:** the grime off with the pressure washer, then the green with the roller. No white line: that street has none.
- **The grime** lies over the worn grey paint, so washing leaves the lane pale, and the roller brings the green back. The paint is the map's own, as on Level 14's two lanes.
- **Its time is an estimate,** 105 seconds, from Level 14's rate. If it comes out differently, the pay goes back to Julie.
- **To see in Studio:** the wash and the grime's look on a phone, the cones inside the lane (it's 4 wide, and the road beside it has one lane each way), and a rider going round.

## 4. What Julie decides

| # | Question | My recommendation |
|---|---|---|
| 1 | **The callers' lines for Level 16,** ten in all, on one page with the later bike lanes' and Restaurant Row's (`CALLERS_LINES_FOR_JULIE_2026-12-31.md`). Also Dog Visits' four thank-you messages and its buttons | **Approved 2027-01-01** ("callers lines and dog bowls approved") |
| 2 | **The XP from Level 15 to 16** | **Approved 2027-01-01: 8,000** ("yes to 8,000 xp") |
| 3 | **The two dog bowls** | **Approved 2027-01-01,** in Studio the same day |
| 4 | **Any job whose measured time doesn't fit its approved pay,** with the old and new figures. The field's pay is one of these from the start | **Approved 2027-01-01: by the time** (section 8) |

**The four new lines** (the other five are on that page since 2026-12-28):

| Caller | Job | What they say |
|---|---|---|
| Mr. Collins | The field, in three stops | "The field beside the center has grown up to my knees! It's a big one, so mow it in three parts, whenever suits you." |
| Mr. Ellis | Dog Visits | "Five of us are at work till late, and our dogs are at home. Let each one out, fill the two bowls, and throw the ball." |
| Ms. Young | Dog Visits | "Skip's at home all day, and so are four friends of his! Let each one out, fill the bowls, and throw the ball a bit." |
| Mr. Langford | Dog Visits | "Five of our residents are at work all day, and their dogs are at home. Let them out, fill their bowls, and play a little." |

**No new customer and no new look.** All eight jobs use people the player knows. The dogs and their owners were approved on 2026-12-27 ("9 that works").

**The XP, worked out like the earlier levels.** The game's own calls at Level 15, 120 runs of 50 calls each, with the whole properties ringing one call in ten:

| XP from 15 to 16 | Jobs | Time | Money earned on the way |
|---|---|---|---|
| 7,000 | 34 | 2 h 08 | about $10,000 |
| 7,500 | 37 | 2 h 17 | about $10,700 |
| **8,000** | **39** | **2 h 26** | **about $11,400** |
| 8,500 | 41 | 2 h 35 | about $12,100 |

- **The levels before it:** 4,000 (12 to 13), 5,000 (13 to 14), 6,500 (14 to 15, 33 jobs and 2 h 06). So 8,000 is the same step up of 1,500, and about 20 minutes longer than the last level, as each one has been.
- A slower player takes about 2 h 43.
- **Julie's yes, 2027-01-01:** it stands in the code behind the switch.

**Carried on without asking, as Level 15 has it:** about 9 of 10 calls from Westbridge.

## 5. Home buying opens at Level 16 too

- **Its own switch,** `Levels.HOMES_FOR_SALE`, off. Residential makes that plan. Either can open first or alone, but **homes never before Level 16 is on:** the first condo needs Level 16, and a test fails if the
  switch is on while the top level is under 16.
- **A player earns about $11,400 on the way from 15 to 16,** and the first condo costs $20,000. So most will buy it during Level 16, not on its first day, unless they've saved up.

## 6. The jobs at 17 and 18 that wait for a building

| Waits for | Jobs | Level | Where it stands |
|---|---|---|---|
| **Restaurant Row** (site 17) | Restaurant Row Round, Meals Out | 18 | approved as drawn 2026-12-31, to be built first |
| **The bank and the pet daycare** (site 18) | the daycare's two dog jobs, ideas so far | 17 or 18 | approved as drawn 2026-12-31, after Restaurant Row. The jobs aren't approved |
| **The hotel and the office towers** | Hotel and Office Round | 18 | not started; outside only, a door or a lobby |
| **A painted crossing over Commerce Way** (not a building) | Office Dog Walk | 17 | World adds it. There's a way round without it |

- **Those three deliveries aren't in the count of jobs,** and no pay is approved for them ("about 105 s, $220 and 165 XP each").
- **Everything else at 17 and 18 has its place already.** The park, the corner shop and Bridge Square are built.
- **New customers those levels need:** Ms. Pham (the corner shop, 17).

## 7. The order

1. **Level 16 on disk, switched off,** with tests that prove nothing changes while it's off. Done 2026-12-31.
2. **First Studio turn, still switched off** (done 2027-01-01)**:** the eight jobs' code, the bowls on Julie's yes, and each job played through once on a phone.
   - **Nothing from the phone's own scripts is needed:** the call card's change is in Studio since version 174.
   - **Main is ahead of Studio on purpose** (Department 12, 2026-12-31): PhoneController, HudController, PropertyApp, CallPage, WalletView, Config/Apps and Config/IconPacks have the Level 17
     business pages there. They stay out. If one of the seven is ever needed, take it from commit 547127a8 or ask Department 12.
   - **Take every script of this turn from commit 5412b2ec, not from main** (Gameplay, 2026-12-31). The company's server part is on main since then, switched off (`Levels.COMPANIES`), and it changed
     CallService, EconomyService, JobService, MessageService, PropertyService, `Server` (init), Config/Achievements, Config/Calls, Config/Economy, Config/Levels, Net, AchievementLogic, Dialogue and Metrics.
     It goes into Studio in a turn of its own.
3. **The timings,** each job at least twice with the free tools. Done 2027-01-01 (section 8).
4. **Julie's answers in, then QA with the switch on,** then a save of its own to open it.
5. **Then Levels 17, 18 and 19,** in that order: `LEVEL_17_PLAN.md` and `LEVEL_18_AND_19_PLAN.md`, both written 2026-12-31.


## 8. Timed in Studio, 2027-01-01

Level 16 on in the plays only, an iPhone held sideways, the free tools, along the guide's own path, at 57 to 60 frames a second. Time the test walker lost against furniture is taken out. Every job finished at 100% quality and
paid what was approved then. **Julie, the same day: the pay by the time, the last column.**

| Job | Timed (s) | Counts as | Approved before | **By the time (approved)** |
|---|---|---|---|---|
| Party Linens | 105.8, 106.2 | 105 | $220, 165 XP | the same |
| Bike lane, Market Street | 98.1, 104.7 | 105 | $220, 165 XP | the same |
| **Classroom and Forecourt** | 112, 114, 138, 124 | 120 | $315, 180 XP (150 s) | $250, 150 XP |
| **Wedding Setup** | 120.1, 117.8 | 120 | $315, 225 XP (150 s) | $250, 185 XP |
| **Trail Grounds** | 178.4, 179.7 | 180 | $405, 280 XP (195 s) | $375, 265 XP |
| **The Green** | 195.0, 198.2 | 195 | $530, 290 XP (255 s) | $405, 230 XP |
| **Dog Visits** | 104.6, 105.6 | 105 | $315, 225 XP (150 s) | $220, 165 XP |
| **The field,** each of three stops | 178.5, 175.2; 182.8, 178.0; 182.1, 173.3 | 180 | none yet: $440, 245 XP stand in (210 s) | $375, 215 XP; in all $1,125, 645 XP |

- **The skill points and the shortest times follow** by the framework's own sums: the classroom and the wedding 100 points, Trail Grounds 150, The Green 165, Dog Visits 90, the field 150 a stop, and 10 for Customer Service each.
- **The classroom's four runs differ** because the test walker catches on the desks, so its time is the least certain of the eight.
- **The 8,000 XP from 15 to 16 doesn't depend on these times:** it's earned at Level 15, before any of the eight rings.

**Mended in this turn: the gold trail at the Community Center.** Roblox's route finder takes the open doorway between the classroom and the lobby for a wall, and now and then the shut front door too, so the dots
pointed at the wall. The trail is told both now (`Config/Porches` ROOMS, `Util/GuideRoute`). Checked in Studio with the job on, in and out, and the live Level 15 lobby job is led by the side door as before. The lobby's
other doorway, to the test room, has the same fault and is left alone: the lobby job's time was taken with the way round. It wants the same entry when Level 17's Test Room job goes in.

**Since then, 2027-01-02 (in Studio, still switched off):** at the three Willow Crescent homes the guide stops on the top step, where the dog's button shows (`Config/DogVisits`, QA's finding). At 1 Willow Crescent
the testers' own door button is off while the visits are on, because it took the place of Pearl's; it stays for somebody indoors (`HomeTestEntry`). All five steps were done from the top step at the three homes.

**And the bike at Skip's (2027-01-02, QA's last pass; in Studio and played the same night):** riding in to Skip's, a bike can park right beside him, and its "Ride" button then took the place of "Let Skip out" (Roblox shows one button for a key).
The player's own parked bike now keeps that button off beside a dog with something left to do; the HUD's Ride button works all the while (`DogVisitController`). Six rides in, the bike parked 0.4 to 2.0 studs from him: his button shows each time, and Ride is back after the last throw and after Quit.

**Not checked in Studio:** a rider going round the closed lane's cones, Dog Visits by bike, two players at once, a real phone.

## 9. Opening Level 16 (on Julie's word only)

- **In the game, one line:** `Levels.LEVEL_16 = true` in `Config/Levels`. No other script changes, and `HOMES_FOR_SALE` stays false: homes open later, with their own yes.
- **In the tests, one line:** `OPEN` at the top of `tests/level16.luau`, which is there so that nobody opens it by accident. The rest of the suite passes with the switch off and on (2027-01-02).
- **What a player sees on joining:**
  - Somebody with 8,000 XP or more saved up at Level 15 is Level 16 at once. Anybody else sees the 8,000 to go instead of "MAX".
  - The card says "LEVEL UP! Level 16", "Well done!" and "Keep working to grow your name.", and lists nothing: Level 16 brings only jobs, and jobs are never on the card.
  - Its jobs come in by call, with the same split as Level 15 (about 9 in 10 from Westbridge).
- **Checked for words, 2027-01-02:** no page says "coming soon" or stops at 15 because of Level 16, no shop item waits for it, and every job has its name, callers, lines and pictures.
